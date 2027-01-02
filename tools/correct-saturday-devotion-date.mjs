import { existsSync, mkdtempSync } from 'node:fs';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

const name = 'Saturday Devotion';
const oldDate = '2027-01-30T04:30:00+08:00';
const newDate = '2027-01-02T04:30:00+08:00';
const oldMinute = Date.parse(oldDate);
const newMinute = Date.parse(newDate);
const args = process.argv.slice(2);
if (args.length > 1 || (args.length === 1 && args[0] !== '--apply')) {
  console.error('Use no arguments to preview, or --apply to correct the date.');
  process.exit(1);
}
const apply = args[0] === '--apply';
const directory = process.env.ONEFLOCK_REVIEW_DATA ?? '/var/lib/dfcci';
const path = join(directory, 'attendance.sqlite');
let db;
let transaction = false;

function inspect() {
  const find = db.prepare(`
    SELECT s.id, s.starts_at, s.opens_at, s.closes_at, s.state,
      (SELECT count(*) FROM attendance a WHERE a.service_id=s.id) AS checkIns,
      (SELECT count(*) FROM reversals r WHERE r.service_id=s.id) AS reversals
    FROM services s WHERE s.name=? COLLATE BINARY AND s.starts_at>=? AND s.starts_at<?
      AND NOT EXISTS (SELECT 1 FROM deleted_services d WHERE d.service_id=s.id)
  `);
  const matches = find.all(name, oldMinute, oldMinute + 60_000);
  if (matches.length !== 1) throw new Error(`Expected one service at ${oldDate}; found ${matches.length}.`);
  const service = matches[0];
  if (service.state !== 'Closed' && !(service.state === 'Open' && Number.isFinite(service.closes_at) && service.closes_at <= Date.now())) {
    throw new Error('The service must be closed or its check-in window must have ended.');
  }
  if (find.all(name, newMinute, newMinute + 60_000).length) {
    throw new Error('A Saturday Devotion already exists at the destination time.');
  }
  return service;
}

try {
  if (!existsSync(path)) throw new Error('Attendance database not found in the configured data directory.');
  db = new DatabaseSync(path, { readOnly: !apply });
  db.exec('PRAGMA busy_timeout=5000; PRAGMA foreign_keys=ON;');
  const preview = inspect();
  console.log(`#${preview.id} ${name} | Jan 30, 2027, 4:30 AM → Jan 2, 2027, 4:30 AM (Manila)`);
  console.log(`Check-ins preserved: ${preview.checkIns}. Reversals preserved: ${preview.reversals}.`);
  if (!apply) {
    console.log('Preview only. Run with --apply to correct this service date.');
  } else {
    const backup = join(mkdtempSync(join(directory, 'before-saturday-devotion-date-')), 'attendance.sqlite');
    db.prepare('VACUUM INTO ?').run(backup);
    console.log(`Private backup created at ${backup}`);
    db.exec('BEGIN IMMEDIATE');
    transaction = true;
    const current = inspect();
    if (JSON.stringify(preview) !== JSON.stringify(current)) throw new Error('The service changed during backup. Run the preview again.');
    db.prepare('UPDATE services SET starts_at=? WHERE id=?')
      .run(newMinute + current.starts_at - oldMinute, current.id);
    db.exec('COMMIT');
    transaction = false;
    console.log('Service date corrected. The service ID, check-ins and reversals were preserved.');
  }
} catch (error) {
  if (transaction) db.exec('ROLLBACK');
  console.error(error.message);
  process.exitCode = 1;
} finally {
  db?.close();
}
