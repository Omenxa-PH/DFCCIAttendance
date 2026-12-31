import { churchName } from '../../../lib/church-name.mjs';
import { officePreviewAllowed, previewAccess, previewRejection } from '../../../lib/preview-access.mjs';
import { reviewStore, sessionName } from '../../../lib/review-store.mjs';
import { InputError } from '../../../lib/store.mjs';
import { maxBackupSize } from '../../../lib/talisay.mjs';

export const runtime = 'nodejs';
const reply = (body, status = 200) => Response.json(body, { status, headers: { 'Cache-Control': 'no-store' } });

async function handle(request, write) {
  try {
    const access = previewAccess(request.headers);
    if (access.status) return previewRejection(access.status);
    if (!officePreviewAllowed(access)) return reply({ error: `${churchName} is unavailable on this preview host.` }, 403);
    const store = reviewStore();
    if (!store.authenticated(request.cookies.get(sessionName)?.value)) {
      return reply({ error: 'Sign in to open the office workspace.' }, 401);
    }
    if (!write) return reply({ ...store.office(), kiosk: store.officeAttendance() });
    if (request.headers.get('origin') !== access.origin) return reply({ error: `Open ${churchName} on this host before saving.` }, 403);
    if (Number(request.headers.get('content-length')) > maxBackupSize + 128) {
      return reply({ error: 'Backup exceeds the review size limit.' }, 413);
    }
    const raw = await request.text();
    if (raw.length > maxBackupSize + 128) return reply({ error: 'Backup exceeds the review size limit.' }, 413);
    let data;
    try { data = JSON.parse(raw); } catch { return reply({ error: 'Invalid JSON.' }, 400); }
    if (data?.action === 'link') {
      if (typeof data.memberId !== 'string' || (data.personId !== null &&
          (!Number.isSafeInteger(data.personId) || data.personId <= 0))) {
        return reply({ error: 'Choose a member and kiosk profile.' }, 400);
      }
      store.linkOfficeMember(data.memberId, data.personId);
      return reply({ ...store.office(), kiosk: store.officeAttendance() });
    }
    if (!Number.isSafeInteger(data?.revision) || data.revision < 0) return reply({ error: 'Invalid workspace revision.' }, 400);
    if (data.registerMemberId !== undefined && typeof data.registerMemberId !== 'string') {
      return reply({ error: 'Choose a valid member for kiosk registration.' }, 400);
    }
    return reply({ ...store.saveOffice(data.revision, data.backup, data.registerMemberId), kiosk: store.officeAttendance() });
  } catch (error) {
    return error instanceof InputError
      ? reply({ error: error.message }, error.status)
      : reply({ error: 'The office workspace could not complete the request.' }, 500);
  }
}

export const GET = (request) => handle(request, false);
export const PUT = (request) => handle(request, true);
