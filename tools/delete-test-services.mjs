import { existsSync, mkdtempSync } from 'node:fs';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

const targets = [
  { name:'Sunday Thanksgiving Service', start:'2026-12-31T11:50:00+08:00' },
  { name:'Sunday Service', start:'2026-12-29T22:08:00+08:00' },
];
const args = process.argv.slice(2);
if (args.length > 1 || (args.length === 1 && args[0] !== '--apply')) {
  console.error('Use no arguments to preview, or --apply to delete.');
  process.exit(1);
}
const apply = args[0] === '--apply';
const directory = process.env.ONEFLOCK_REVIEW_DATA ?? '/var/lib/dfcci';
const path = join(directory, 'attendance.sqlite');
let db;
let transaction = false;

function findTargets() {
  const find = db.prepare(`
    SELECT s.id, s.state,
      (SELECT count(*) FROM attendance a WHERE a.service_id=s.id) AS checkIns,
      (SELECT count(*) FROM reversals r WHERE r.service_id=s.id) AS reversals
    FROM services s WHERE s.name=? COLLATE BINARY AND s.starts_at>=? AND s.starts_at<?
      AND NOT EXISTS (SELECT 1 FROM deleted_services d WHERE d.service_id=s.id)
  `);
  return targets.map(({ name, start }) => {
    const minute = Date.parse(start);
    const matches = find.all(name, minute, minute + 60_000);
    if (matches.length !== 1 || matches[0].state !== 'Closed') {
      throw new Error(`Expected exactly one closed match for "${name}" at ${start}. Found ${matches.length} matching row(s).`);
    }
    return { name, start, ...matches[0] };
  });
}

try {
  if (!existsSync(path)) throw new Error('Attendance database not found in the configured data directory.');
  db = new DatabaseSync(path, { readOnly: !apply });
  db.exec('PRAGMA busy_timeout=5000; PRAGMA foreign_keys=ON;');
  const preview = findTargets();
  for (const { id, name, start, checkIns, reversals } of preview) {
    console.log(`#${id} ${name} | ${start} | ${checkIns} check-ins | ${reversals} reversals`);
  }
  if (!apply) {
    console.log('Preview only. Run with --apply to remove both services and their attendance records.');
  } else {
    const backup = join(mkdtempSync(join(directory, 'before-test-service-delete-')), 'attendance.sqlite');
    db.prepare('VACUUM INTO ?').run(backup);
    console.log(`Private backup created at ${backup}`);
    db.exec('BEGIN IMMEDIATE');
    transaction = true;
    const current = findTargets();
    if (JSON.stringify(preview) !== JSON.stringify(current)) {
      throw new Error('The matched records changed during backup. Run the preview again.');
    }
    const removeReversals = db.prepare('DELETE FROM reversals WHERE service_id=?');
    const removeAttendance = db.prepare('DELETE FROM attendance WHERE service_id=?');
    const removeAssignment = db.prepare('DELETE FROM kiosk_assignment WHERE service_id=?');
    const markDeleted = db.prepare('INSERT INTO deleted_services(service_id) VALUES (?)');
    for (const { id } of current) {
      removeReversals.run(id);
      removeAttendance.run(id);
      removeAssignment.run(id);
      markDeleted.run(id);
    }
    db.exec('COMMIT');
    transaction = false;
    console.log('Both services and their attendance records were removed from the app. Member profiles were preserved.');
  }
} catch (error) {
  if (transaction) db.exec('ROLLBACK');
  console.error(error.message);
  process.exitCode = 1;
} finally {
  db?.close();
}
