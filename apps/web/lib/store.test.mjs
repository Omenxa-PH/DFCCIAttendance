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

test('public kiosk is scoped to an assigned open service and an opaque card', () => {
  let now = Date.parse('2026-12-29T02:00:00Z');
  const store = createStore(':memory:', () => now);
  try {
    assert.equal(store.kioskInfo().service, null);
    store.schedule({ name: 'First worship', startsAt: new Date(now).toISOString() });
    store.schedule({ name: 'Second worship', startsAt: new Date(now).toISOString() });
    store.setState(1, 'Open');
    assert.equal(store.kioskInfo().service.id, 1);
    const person = { name: 'Synthetic Visitor', code: 'K-01', kind: 'Visitor', agreed: true };
    assert.throws(() => store.kioskRegister(2, person), /window has ended/);
    const initialCard = store.kioskRegister(1, person);
    assert.match(initialCard, /^ofw1\./);
    assert.throws(() => store.kioskRegister(1, person), /Ask a volunteer/);
    assert.equal(store.snapshot().services.find((row) => row.id === 1).present, 1);
    assert.equal(store.kioskCheckIn(1, initialCard), 'This attendance record already exists.');
    store.register({ name: 'Second visitor', code: 'K-02', kind: 'Visitor', agreed: true });
    assert.equal(store.kioskFind(1, 'second visitor'), undefined);
    assert.deepEqual(store.kioskSuggestions(1, 'se'), []);
    const options = store.kioskSuggestions(1, 'sec');
    assert.equal(options.length, 1);
    assert.equal(options[0].label, 'Sec… · v.');
    assert.notEqual(options[0].key, '2');
    assert.equal(store.kioskSearchCheckIn(1, 'sec', options[0].key), 'Attendance recorded.');
    assert.equal(store.kioskSearchCheckIn(1, 'second visitor'), 'This attendance record already exists.');
    assert.equal(store.kioskSearchCheckIn(1, 'K-02'), 'This attendance record already exists.');
    assert.throws(() => store.kioskFind(1, 'second'), /exact full name/);
    const old = store.issueCard(1);
    const current = store.issueCard(1);
    assert.throws(() => store.kioskCheckIn(1, old), /QR card/);
    assert.equal(store.kioskCheckIn(1, current), 'This attendance record already exists.');
    store.setState(2, 'Open');
    assert.throws(() => store.kioskCheckIn(1, current), /window has ended/);
    store.assignKiosk(1);
    assert.equal(store.kioskInfo().service.id, 1);
    now += 3_600_000;
    assert.equal(store.kioskInfo().service, null);
    assert.throws(() => store.kioskCheckIn(1, current), /window has ended/);
  } finally {
    store.close();
  }
});
