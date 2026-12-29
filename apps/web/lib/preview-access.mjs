import { createHash, timingSafeEqual } from 'node:crypto';

const loopback = /^(127\.0\.0\.1|localhost)(:\d+)?$/;

function sameCredentials(provided, expected) {
  const hash = (value) => createHash('sha256').update(value).digest();
  return timingSafeEqual(hash(provided), hash(expected));
}

export function previewAccess(headers, env = process.env) {
  const host = headers.get('host') ?? '';
  const forwardedHost = headers.get('x-forwarded-host');
  const forwardedProto = headers.get('x-forwarded-proto');
  if (loopback.test(host) && (!forwardedHost || forwardedHost === host)) {
    return { origin: `${forwardedProto === 'https' ? 'https' : 'http'}://${host}` };
  }

  const configured = env.DFCCI_PREVIEW_ORIGIN;
  const username = env.DFCCI_PREVIEW_USER || 'preview';
  const password = env.DFCCI_PREVIEW_PASSWORD ?? '';
  if (!configured || !/^[A-Za-z0-9._-]{1,64}$/.test(username) || password.length < 16) {
    return { status: 403 };
  }
  let origin;
  try { origin = new URL(configured); } catch { return { status: 403 }; }
  if (configured !== origin.origin || origin.protocol !== 'https:' ||
      host !== origin.host || forwardedHost !== origin.host || forwardedProto !== 'https') {
    return { status: 403 };
  }

  const authorization = headers.get('authorization') ?? '';
  const expected = 'Basic ' + Buffer.from(`${username}:${password}`, 'utf8').toString('base64');
  if (!sameCredentials(authorization, expected)) return { status: 401 };
  return { origin: origin.origin };
}

export function previewRejection(status) {
  const headers = { 'Cache-Control': 'no-store' };
  if (status === 401) headers['WWW-Authenticate'] = 'Basic realm="DFCCI private preview", charset="UTF-8"';
  return Response.json(
    { error: status === 401 ? 'Preview sign-in required.' : 'This host is unavailable for the review workspace.' },
    { status, headers },
  );
}


export function officePreviewAllowed(access, env = process.env) {
  if (access.status || !access.origin) return false;
  return access.origin.startsWith('http://') ||
    (env.DFCCI_OFFICE_HTTPS_PREVIEW === '1' && access.origin === env.DFCCI_PREVIEW_ORIGIN);
}
