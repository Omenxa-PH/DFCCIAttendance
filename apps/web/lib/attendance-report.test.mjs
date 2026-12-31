import assert from 'node:assert/strict';
import test from 'node:test';
import { attendanceReport, attendanceReportCsv } from './attendance-report.mjs';

test('monthly attendance uses Manila dates, counts people once, and excludes reversals', () => {
  const service = (id, name, startsAt, state = 'Closed') => ({ id, name, starts_at: Date.parse(startsAt), state });
  const services = [
    service(1, '=Sample, "Mañana"', '2026-01-31T16:00:00Z'),
    service(2, 'Second service', '2026-02-07T02:00:00Z'),
    service(3, 'Prior month', '2026-01-31T15:59:59Z'),
    service(4, 'Scheduled service', '2026-02-10T02:00:00Z', 'Scheduled'),
    service(5, 'Empty service', '2026-02-14T02:00:00Z'),
  ];
  const record = (service_id, person_id, reason = null) => ({ service_id, person_id, reason });
  const report = attendanceReport(services, [
    record(1, 21), record(1, 22), record(2, 21),
    record(2, 23, 'Reversed'), record(3, 24),
  ], '2026-02');
  assert.deepEqual(report.rows.map(({ id, date, checkIns }) => [id, date, checkIns]), [
    [1, '2026-02-01', 2], [2, '2026-02-07', 1], [5, '2026-02-14', 0],
  ]);
  assert.equal(report.checkIns, 3);
  assert.equal(report.uniqueAttendees, 2);
  const csv = attendanceReportCsv(report, '2026-02');
  assert.ok(csv.includes('"Monthly total","2026-02","","","3","3","2"'));
  assert.ok(csv.includes('"\'=Sample, ""Mañana"""'));
  assert.doesNotMatch(csv, /Reversed|Prior month|Scheduled service/);
});
