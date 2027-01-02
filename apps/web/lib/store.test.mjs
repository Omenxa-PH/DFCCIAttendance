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
    now += 7_200_000;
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
    now += 7_199_999;
    assert.ok(store.kioskInfo().service);
    now++;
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

test('weekly service batches use Manila dates, skip existing occurrences, and leave kiosks closed', () => {
  const store = createStore(':memory:');
  try {
    const first = { name:'Synthetic early service', startsAt:'2027-01-31T00:15:00+08:00' };
    store.schedule(first);
    const existingId = store.snapshot().services[0].id;
    assert.deepEqual(store.scheduleMonth(first), { scheduled:4, skipped:1 });
    assert.deepEqual(store.scheduleMonth({ ...first, name:'synthetic early service' }), { scheduled:0, skipped:5 });
    const services = store.snapshot().services.reverse();
    assert.equal(services[0].id, existingId);
    assert.deepEqual(services.map((row) => new Date(row.starts_at).toISOString()), [
      '2027-01-30T16:15:00.000Z', '2027-02-06T16:15:00.000Z', '2027-02-13T16:15:00.000Z',
      '2027-02-20T16:15:00.000Z', '2027-02-27T16:15:00.000Z',
    ]);
    assert.ok(services.every((row) => row.state === 'Scheduled'));
    assert.equal(store.kioskInfo().service, null);
    assert.throws(() => store.scheduleMonth({ ...first, startsAt:'2027-02-30T09:00:00+08:00' }), /valid service date/);
    assert.equal(store.snapshot().services.length, 5);
  } finally {
    store.close();
  }
});

test('automatic kiosk windows start and end at scheduled times and yield to a staff assignment', () => {
  const starts = Date.parse('2027-01-03T01:00:00Z');
  let now = starts - 60_000;
  const store = createStore(':memory:', () => now);
  try {
    store.scheduleMonth({ name:'Weekly auto service', startsAt:'2027-01-03T09:00:00+08:00', autoOpen:true });
    store.schedule({ name:'Manual service', startsAt:new Date(starts).toISOString() });
    const manual = store.snapshot().services.find(({ name }) => name === 'Manual service').id;
    store.register({ name:'Synthetic attendee', code:'AUTO-1', kind:'Member', agreed:true });
    assert.equal(store.kioskInfo().service, null);
    assert.throws(() => store.kioskSearchCheckIn(1, 'AUTO-1'), /window has ended/);

    now = starts;
    assert.equal(store.kioskInfo().service.id, 1);
    assert.equal(store.snapshot().services.find(({ id }) => id === 1).state, 'Open');
    assert.equal(store.kioskSearchCheckIn(1, 'AUTO-1'), 'Attendance recorded.');
    store.setState(manual, 'Open');
    assert.equal(store.kioskInfo().service.id, manual);
    store.setState(manual, 'Closed');
    assert.equal(store.kioskInfo().service.id, 1);
    store.setState(1, 'Closed');
    assert.equal(store.kioskInfo().service, null);

    now = starts + 7 * 24 * 3_600_000;
    assert.equal(store.kioskInfo().service.id, 2);
    now += 7_199_999;
    assert.ok(store.kioskInfo().service);
    now++;
    assert.equal(store.kioskInfo().service, null);
    store.setAutoOpen(3, false);
    now = starts + 14 * 24 * 3_600_000;
    assert.equal(store.kioskInfo().service, null);
    assert.equal(store.snapshot().services.find(({ id }) => id === 3).state, 'Scheduled');
  } finally {
    store.close();
  }
});

test('service deletion prevents active or historical removal and never reuses deleted IDs', () => {
  const now = Date.parse('2027-01-03T01:00:00Z');
  const store = createStore(':memory:', () => now);
  try {
    const startsAt = '2027-01-03T09:00:00+08:00';
    store.schedule({ name:'Automatic fixture', startsAt, autoOpen:true });
    assert.throws(() => store.deleteService(1), /Close check-in/);
    store.setState(1, 'Closed');
    store.deleteService(1);
    assert.deepEqual(store.snapshot().services, []);
    assert.throws(() => store.deleteService(1), /already been removed/);
    assert.equal(store.scheduleMonth({ name:'Automatic fixture', startsAt }).skipped, 0);
    assert.ok(store.snapshot().services.every((service) => service.id > 1));
    const service = store.snapshot().services.at(-1);
    store.register({ name:'Synthetic attendee', code:'DEL-1', kind:'Member', agreed:true });
    store.setState(service.id, 'Open');
    store.checkIn(service.id, 1);
    store.reverse(service.id, 1, 'Synthetic correction');
    store.setState(service.id, 'Closed');
    assert.equal(store.snapshot().services.at(-1).present, 0);
    assert.throws(() => store.deleteService(service.id), /attendance history/);
  } finally {
    store.close();
  }
});
