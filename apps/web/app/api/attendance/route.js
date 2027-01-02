import { checkInWindowMinutes } from '../../../lib/check-in-window.mjs';
import { after } from 'next/server';
import QRCode from 'qrcode';
import { previewAccess, previewRejection } from '../../../lib/preview-access.mjs';
import { createCardToken, InputError } from '../../../lib/store.mjs';

import { recoveryMailConfig, sendRecoveryEmail } from '../../../lib/recovery-mail.mjs';
import { reviewStore, sessionName } from '../../../lib/review-store.mjs';

export const runtime = 'nodejs';
const attempts = new Map();

function reply(data, status = 200) {
  return Response.json(data, { status, headers: { 'Cache-Control': 'no-store' } });
}

function setSession(response, name, value, maxAge, origin) {
  const secure = origin.startsWith('https:') ? '; Secure' : '';
  response.headers.append('Set-Cookie', `${name}=${value}; HttpOnly; SameSite=Strict; Path=/; Max-Age=${maxAge}${secure}`);
}

function token(request) {
  return request.cookies.get(sessionName)?.value;
}

function state(db, session) {
  return db.authenticated(session)
    ? { configured: true, authenticated: true, ...db.snapshot() }
    : { configured: db.configured(), authenticated: false };
}

function failure(error) {
  return error instanceof InputError
    ? reply({ error: error.message }, error.status)
    : reply({ error: 'The local server could not complete the request.' }, 500);
}

function id(value) {
  if (!Number.isSafeInteger(value) || value <= 0) throw new InputError('Choose a valid record.');
  return value;
}

export function GET(request) {
  try {
    const access = previewAccess(request.headers);
    if (access.status) return previewRejection(access.status);
    const db = reviewStore();
    if (request.nextUrl.searchParams.get('kiosk') === '1') return reply(db.kioskInfo());
    return reply({ ...state(db, token(request)), emailRecoveryEnabled: Boolean(recoveryMailConfig()) });
  } catch (error) {
    return failure(error);
  }
}

export async function POST(request) {
  try {
    const access = previewAccess(request.headers);
    if (access.status) return previewRejection(access.status);
    if (request.headers.get('origin') !== access.origin) {
      throw new InputError('Open the attendance workspace before saving.', 403);
    }
    const raw = await request.text();
    if (raw.length > 4096) throw new InputError('The request is too large.', 413);
    let input;
    try { input = JSON.parse(raw); } catch { throw new InputError('Invalid request.'); }
    if (!input || typeof input !== 'object' || Array.isArray(input)) throw new InputError('Invalid request.');
    const db = reviewStore();
    const current = token(request);
    if (input.action === 'requestRecoveryEmail') {
      const mail = recoveryMailConfig();
      const address = typeof input.email === 'string' ? input.email.trim().toLowerCase() : '';
      if (mail && address === mail.address) {
        after(async () => {
          try {
            const code = db.issueEmailRecovery(address);
            if (code) await sendRecoveryEmail(mail, access.origin, code);
          } catch {
            console.warn('Staff recovery email delivery failed.');
          }
        });
      }
      return reply({ message:'If that is the configured recovery address, a link will be sent.' });
    }
    if (['setup','login','recoverStaff','createRecoveryCode'].includes(input.action)) {
      const minute = Math.floor(Date.now() / 60_000);
      const count = (attempts.get(minute) ?? 0) + 1;
      attempts.clear();
      attempts.set(minute, count);
      if (count > 12) throw new InputError('Wait a minute before trying again.', 429);
      if (input.action === 'createRecoveryCode') {
        if (!db.authenticated(current)) throw new InputError('Sign in to continue.', 401);
        return reply(db.createRecoveryCode(input.passphrase));
      }
      if (input.action === 'recoverStaff') {
        const username = db.recoverStaff(input.code, input.newPassphrase, recoveryMailConfig()?.address);
        const response = reply({ username });
        if (input.newPassphrase !== undefined) setSession(response, sessionName, '', 0, access.origin);
        return response;
      }
      const session = db[input.action](input.username, input.passphrase);
      const response = reply(state(db, session));
      setSession(response, sessionName, session, 3600, access.origin);
      return response;
    }
    if (input.action === 'kiosk.checkIn') {
      return reply(db.kioskCheckIn(id(input.serviceId), input.token, true));
    }
    if (input.action === 'kiosk.preview') {
      return reply({ profile: db.kioskPreview(id(input.serviceId), input) });
    }
    if (input.action === 'kiosk.find') {
      db.kioskFind(id(input.serviceId), input.query);
      return reply({ matched: true });
    }
    if (input.action === 'kiosk.suggest') {
      const matches = db.kioskSuggestions(id(input.serviceId), input.query, input.page);
      return reply({ suggestions: matches.slice(0, 10), hasMore: matches.length > 10 });
    }
    if (input.action === 'kiosk.searchCheckIn') {
      return reply(db.kioskSearchCheckIn(id(input.serviceId), input.query, input.selection, true));
    }
    if (input.action === 'kiosk.register') {
      const code = createCardToken();
      const image = await QRCode.toDataURL(code, { width: 320 });
      db.kioskRegister(id(input.serviceId), input, code);
      return reply({ message: 'Registration and attendance saved.', card: { code, image } });
    }
    if (input.action === 'kiosk.staffSignIn') {
      db.logout(current);
      const response = reply({ message: 'Staff sign-in required.' });
      setSession(response, sessionName, '', 0, access.origin);
      return response;
    }
    if (!db.authenticated(current)) throw new InputError('Sign in to continue.', 401);
    let message;
    switch (input.action) {
      case 'logout': {
        db.logout(current);
        const response = reply(state(db));
        setSession(response, sessionName, '', 0, access.origin);
        return response;
      }
      case 'issueCard': {
        const code = db.issueCard(id(input.personId));
        return reply({ ...state(db, current), card: { code, image: await QRCode.toDataURL(code, { width: 320 }) } });
      }
      case 'assignKiosk': db.assignKiosk(id(input.serviceId)); message = 'Service assigned to kiosk.'; break;
      case 'register': db.register(input); message = 'Profile registered.'; break;
      case 'schedule': db.schedule(input); message = 'Service scheduled.'; break;
      case 'scheduleMonth': {
        const { scheduled, skipped } = db.scheduleMonth(input);
        message = `${scheduled} new service dates scheduled. ${skipped} existing dates skipped.`;
        break;
      }
      case 'setAutoOpen':
        db.setAutoOpen(id(input.serviceId), input.enabled);
        message = input.enabled ? 'Automatic kiosk check-in enabled.' : 'Automatic kiosk check-in disabled.';
        break;
      case 'open': db.setState(id(input.serviceId), 'Open'); message = `Check-in is open for ${checkInWindowMinutes} minutes.`; break;
      case 'close': db.setState(id(input.serviceId), 'Closed'); message = 'Check-in closed.'; break;
      case 'deleteService': db.deleteService(id(input.serviceId)); message = 'Service deleted.'; break;
      case 'checkIn': message = db.checkIn(id(input.serviceId), id(input.personId)); break;
      case 'reverse': db.reverse(id(input.serviceId), id(input.personId), input.reason); message = 'Attendance reversed.'; break;
      default: throw new InputError('Unknown action.');
    }
    return reply({ ...state(db, current), message });
  } catch (error) {
    return failure(error);
  }
}
