import assert from 'node:assert/strict';
import test from 'node:test';
import { officePreviewAllowed, previewAccess, previewRejection } from './preview-access.mjs';

test('review access fails closed for external requests without configured HTTPS and credentials', () => {
  const env = { DFCCI_PREVIEW_ORIGIN: 'https://dfcci.example.test', DFCCI_PREVIEW_PASSWORD: 'synthetic-preview-password' };
  const headers = new Headers({
    host: 'dfcci.example.test',
    'x-forwarded-host': 'dfcci.example.test',
    'x-forwarded-proto': 'https',
  });
  assert.equal(previewAccess(headers, {}).status, 403);
  assert.equal(previewAccess(headers, env).status, 401);
  assert.match(previewRejection(401).headers.get('www-authenticate'), /^Basic /);
  headers.set('authorization', 'Basic ' + Buffer.from('preview:wrong').toString('base64'));
  assert.equal(previewAccess(headers, env).status, 401);
  headers.set('authorization', 'Basic ' + Buffer.from('preview:synthetic-preview-password').toString('base64'));
  assert.equal(previewAccess(headers, env).origin, 'https://dfcci.example.test');
  headers.set('x-forwarded-proto', 'http');
  assert.equal(previewAccess(headers, env).status, 403);
  headers.set('x-forwarded-proto', 'https');
  headers.set('x-forwarded-host', 'another.example.test');
  assert.equal(previewAccess(headers, env).status, 403);
});

test('the localhost tunnel continues to work with no preview configuration', () => {
  assert.equal(previewAccess(new Headers({ host:'127.0.0.1:3042' }), {}).origin, 'http://127.0.0.1:3042');
});

test('Office enables the authenticated HTTPS preview only on the configured origin', () => {
  const origin = 'https://dfcci.example.test';
  const env = { DFCCI_PREVIEW_ORIGIN: origin, DFCCI_OFFICE_HTTPS_PREVIEW: '1' };
  assert.equal(officePreviewAllowed({ origin }, {}), false);
  assert.equal(officePreviewAllowed({ origin }, env), true);
  assert.equal(officePreviewAllowed({ status: 401 }, env), false);
  assert.equal(officePreviewAllowed({ origin: 'https://localhost:3040' }, env), false);
  assert.equal(officePreviewAllowed({ origin: 'http://localhost:3040' }, {}), true);
});
