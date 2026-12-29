import assert from 'node:assert/strict';
import test from 'node:test';
import { createStore } from './store.mjs';
import { emptyOffice, monthlySummary, validateBackup } from './talisay.mjs';

const backup = {
  ...emptyOffice(),
  members: [{ id: 'm-demo', name: 'Synthetic Member', leadItems: { Orientation: 'Completed' } }],
  attend: [{ id: 'a-demo', date: '2026-12-06', service: 'Sample Worship', presentIds: ['m-demo', 'm-archive'] }],
  giving: [{ id: 'g-demo', date: '2026-12-06', memberId: 'm-demo', amount: 125, category: 'TITHES' }],
};

test('Talisay version 4 preserves historical references and reports monthly totals', () => {
  assert.deepEqual(validateBackup(backup), { members: 1, attendance: 1, giving: 1, unresolved: 1 });
  assert.deepEqual(monthlySummary(backup, '2026-12'), { services: 1, visits: 2, giving: 125 });
  assert.throws(() => validateBackup({ ...backup, members: [...backup.members, ...backup.members] }), /duplicate/);
  assert.throws(() => validateBackup({ ...backup, attend: [{ ...backup.attend[0], date: '2026-02-31' }] }), /invalid date/);
});

test('Talisay imports are atomic, revision checked and separate from kiosk data', () => {
  const store = createStore(':memory:');
  try {
    store.register({ name: 'Sample Kiosk Visitor', code: 'V-01', kind: 'Visitor', agreed: true });
    const before = store.snapshot();
    assert.deepEqual(store.office(), { revision: 0, backup: emptyOffice() });
    assert.deepEqual(store.saveOffice(0, backup), { revision: 1, backup });
    assert.throws(() => store.saveOffice(0, emptyOffice()), /workspace changed/i);
    assert.throws(() => store.saveOffice(1, { ...backup, version: 3 }), /version 4/);
    assert.deepEqual(store.office(), { revision: 1, backup });
    assert.deepEqual(store.snapshot(), before);
  } finally {
    store.close();
  }
});

test('office members link to canonical kiosk check-ins without duplicate attendance', () => {
  const now = Date.parse('2026-12-29T02:00:00Z');
  const store = createStore(':memory:', () => now);
  try {
    store.saveOffice(0, backup);
    const person = store.register({ name: 'Synthetic Member', code: 'M-01', kind: 'Member', agreed: true });
    assert.throws(() => store.linkOfficeMember('m-demo', null), /already uses this name/);
    store.linkOfficeMember('m-demo', Number(person));
    assert.throws(() => store.linkOfficeMember('m-demo', Number(person)), /already connected/);
    assert.throws(() => store.saveOffice(1, emptyOffice()), /kiosk history/);
    store.schedule({ name: 'Sample service', startsAt: new Date(now).toISOString() });
    store.setState(1, 'Open');
    assert.equal(store.kioskSearchCheckIn(1, 'Synthetic Member'), 'Attendance recorded.');
    assert.match(store.kioskSearchCheckIn(1, 'Synthetic Member'), /already exists/);
    const records = store.officeAttendance();
    assert.equal(records.attendance.length, 1);
    assert.equal(records.attendance[0].person_id, records.links[0].person_id);
    assert.equal(records.links[0].member_id, 'm-demo');
    assert.deepEqual(store.office().backup.attend, backup.attend);
  } finally {
    store.close();
  }
});

test('adding a consenting office member can register them for kiosk attendance in one save', () => {
  const store = createStore(':memory:');
  try {
    store.saveOffice(0, backup, 'm-demo');
    const { people, links } = store.officeAttendance();
    assert.equal(people.length, 1);
    assert.equal(links[0].person_id, people[0].id);
    const renamed = { ...backup, members: [{ ...backup.members[0], name:'Updated Synthetic Member' }] };
    store.saveOffice(1, renamed);
    assert.equal(store.officeAttendance().people[0].name, renamed.members[0].name);
    assert.throws(() => store.saveOffice(2, renamed, 'm-demo'), /new active member/);
    assert.equal(store.office().revision, 2);
  } finally {
    store.close();
  }
});
