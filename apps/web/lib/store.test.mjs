import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import assert from 'node:assert/strict';
import test from 'node:test';
import { createStore } from './store.mjs';

test('authority preserves canonical attendance and reversal across restart', () => {
  const directory = mkdtempSync(join(tmpdir(), 'oneflock-web-'));
  let now = Date.parse('2026-12-29T02:00:00Z');
  const file = join(directory, 'attendance.sqlite');
  let store = createStore(file, () => now);
  try {
    assert.equal(store.configured(), false);
    const session = store.setup('review-admin', 'synthetic test passphrase');
    assert.equal(store.authenticated(session), true);
    assert.throws(() => store.setup('another', 'synthetic test passphrase'), /already complete/);
    assert.throws(() => store.login('review-admin', 'wrong'), /Check your username/);
    assert.throws(() => store.register({ name: 'Sample Visitor', code: 'V-01', kind: 'Visitor' }), /agreement/);
    store.register({ name: 'Sample Visitor', code: 'V-01', kind: 'Visitor', agreed: true });
    assert.throws(() => store.register({ name: 'Duplicate Visitor', code: 'v-01', kind: 'Visitor', agreed: true }), /already registered/);
    store.schedule({ name: 'Sample worship', startsAt: '2026-12-29T10:00:00+08:00' });
    const [service] = store.snapshot().services;
    assert.throws(() => store.checkIn(service.id, 1), /outside its open/);
    store.setState(service.id, 'Open');
    assert.equal(store.checkIn(service.id, 1), 'Attendance recorded.');
    assert.equal(store.checkIn(service.id, 1), 'This attendance record already exists.');
    assert.equal(store.snapshot().services[0].present, 1);
    store.reverse(service.id, 1, 'Wrong service');
    assert.equal(store.checkIn(service.id, 1), 'This attendance record already exists.');
    store.close();
    store = createStore(file, () => now);
    assert.equal(store.snapshot().services[0].present, 0);
    assert.equal(store.snapshot().attendance[0].reason, 'Wrong service');
    now += 3_600_000;
    assert.throws(() => store.checkIn(service.id, 1), /outside its open/);
    assert.equal(store.authenticated(session), false);
  } finally {
    store.close();
    rmSync(directory, { recursive: true, force: true });
  }
});
