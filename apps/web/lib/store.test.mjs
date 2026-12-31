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
    assert.equal(options[0].label, 'Second visitor');
    assert.notEqual(options[0].key, '2');
    assert.equal(store.kioskSearchCheckIn(1, 'sec', options[0].key), 'Attendance recorded.');
    assert.equal(store.kioskSearchCheckIn(1, 'second visitor'), 'This attendance record already exists.');
    assert.equal(store.kioskSearchCheckIn(1, 'K-02'), 'This attendance record already exists.');
    assert.throws(() => store.kioskFind(1, 'second'), /exact full name/);
    for (let i = 0; i < 12; i++) {
      store.register({ ...person, name: `Sample Match ${String(i).padStart(2,'0')}`, code: `MATCH-${i}` });
    }
    assert.equal(store.kioskSuggestions(1, 'match sample').length, 11);
    const lastPage = store.kioskSuggestions(1, 'match sample', 1);
    assert.deepEqual(lastPage.map(({ label }) => label), ['Sample Match 10', 'Sample Match 11']);
    assert.equal(store.kioskSearchCheckIn(1, 'match sample', lastPage[1].key), 'Attendance recorded.');
    store.register({ ...person, name:'Sample Match 11', code:'MATCH-DUP' });
    assert.deepEqual(store.kioskSuggestions(1, 'match 11').map(({ key }) => key), [null, null]);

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

test('staff recovery codes rotate, reveal the username once, and reset passphrases without retaining sessions', () => {
  const store = createStore(':memory:');
  try {
    const session = store.setup('recovery-demo', 'synthetic original passphrase');
    assert.throws(() => store.createRecoveryCode('incorrect passphrase'), /current passphrase/);
    const oldCode = store.createRecoveryCode('synthetic original passphrase').code;
    const usernameCode = store.createRecoveryCode('synthetic original passphrase').code;
    assert.throws(() => store.recoverStaff(oldCode), /invalid, expired, or already used/);
    assert.equal(store.recoverStaff(usernameCode), 'recovery-demo');
    assert.throws(() => store.recoverStaff(usernameCode), /already used/);
    assert.equal(store.authenticated(session), true);
    const resetCode = store.createRecoveryCode('synthetic original passphrase').code;
    const office = store.office();
    assert.throws(() => store.recoverStaff(resetCode, 'short'), /8 to 256/);
    assert.equal(store.recoverStaff(resetCode, 'synthetic replacement passphrase'), 'recovery-demo');
    assert.equal(store.authenticated(session), false);
    assert.throws(() => store.login('recovery-demo', 'synthetic original passphrase'), /Check your username/);
    assert.equal(store.authenticated(store.login('recovery-demo', 'synthetic replacement passphrase')), true);
    assert.throws(() => store.recoverStaff(resetCode), /already used/);
    assert.deepEqual(store.office(), office);
  } finally {
    store.close();
  }
});

test('email recovery links expire, are scoped to the configured address, and work once', () => {
  let now = Date.parse('2026-12-30T01:00:00Z');
  const store = createStore(':memory:', () => now);
  const address = 'staff@example.test';
  try {
    const session = store.setup('email-demo', 'synthetic initial passphrase');
    const initial = store.issueEmailRecovery(address);
    assert.equal(store.issueEmailRecovery(address), null);
    assert.throws(() => store.recoverStaff(initial, undefined, 'other@example.test'), /invalid/);
    now += 30 * 60_000;
    assert.throws(() => store.recoverStaff(initial, undefined, address), /expired/);
    const emailCode = store.issueEmailRecovery(address);
    const offlineCode = store.createRecoveryCode('synthetic initial passphrase').code;
    assert.equal(store.recoverStaff(emailCode, 'synthetic updated passphrase', address), 'email-demo');
    assert.equal(store.authenticated(session), false);
    assert.throws(() => store.recoverStaff(emailCode, undefined, address), /already used/);
    assert.throws(() => store.recoverStaff(offlineCode), /already used/);
  } finally {
    store.close();
  }
});
