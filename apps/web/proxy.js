import { NextResponse } from 'next/server';
import { previewAccess, previewRejection } from './lib/preview-access.mjs';

export function proxy(request) {
  const access = previewAccess(request.headers);
  if (access.status) return previewRejection(access.status);
  const response = NextResponse.next();
  response.headers.set('Cache-Control', 'no-store');
  return response;
}
