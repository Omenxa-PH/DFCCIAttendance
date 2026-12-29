import { randomBytes } from 'node:crypto';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

const apply = process.argv.includes('--apply');
const databasePath = join(process.env.ONEFLOCK_REVIEW_DATA ?? '/var/lib/dfcci', 'attendance.sqlite');
const db = new DatabaseSync(databasePath, { readOnly: !apply });
const normalizedName = (name) => name.trim().normalize('NFC').toLowerCase();

try {
  db.exec('PRAGMA foreign_keys=ON; PRAGMA busy_timeout=5000;');
  db.exec(apply ? 'BEGIN IMMEDIATE' : 'BEGIN');
  const office = db.prepare('SELECT payload FROM office_review WHERE slot=1').get();
  if (!office) throw new Error('Import the office roster before running this script.');
  const { members } = JSON.parse(office.payload);
  const ids = new Set(db.prepare('SELECT member_id FROM office_member_links').all().map((row) => row.member_id));
  const people = db.prepare('SELECT name FROM people').all();
  const kioskNames = new Set(people.map((person) => normalizedName(person.name)));
  const rosterNameCounts = new Map();
  for (const member of members) {
    if (typeof member.name !== 'string' || !member.name.trim()) continue;
    const key = normalizedName(member.name);
    rosterNameCounts.set(key, (rosterNameCounts.get(key) ?? 0) + 1);
  }
  const counts = { inactive: 0, alreadyConnected: 0, skippedForReview: 0, [apply ? 'connected' : 'wouldConnect']: 0 };
  const insertPerson = apply && db.prepare("INSERT INTO people(name,code,kind) VALUES (?,?,'Member')");
  const linkPerson = apply && db.prepare('INSERT INTO office_member_links(member_id,person_id) VALUES (?,?)');
  for (const member of members) {
    if (member.active === false) {
      counts.inactive++;
      continue;
    }
    if (ids.has(member.id)) {
      counts.alreadyConnected++;
      continue;
    }
    const name = typeof member.name === 'string' ? member.name.trim() : '';
    const key = normalizedName(name);
    if (!name || name.length > 120 || !member.id || kioskNames.has(key) || rosterNameCounts.get(key) !== 1) {
      counts.skippedForReview++;
      continue;
    }
    if (apply) {
      const code = 'M-' + randomBytes(8).toString('hex').toUpperCase();
      const { lastInsertRowid } = insertPerson.run(name, code);
      linkPerson.run(member.id, lastInsertRowid);
    }
    counts[apply ? 'connected' : 'wouldConnect']++;
  }
  db.exec('COMMIT');
  console.log(JSON.stringify({ mode: apply ? 'applied' : 'dry run', ...counts }, null, 2));
} catch (error) {
  if (db.isTransaction) db.exec('ROLLBACK');
  console.error('Bulk kiosk linking failed. ' + error.message);
  process.exitCode = 1;
} finally {
  db.close();
}
