#!/usr/bin/env bash
set +x
set -euo pipefail

if [[ ! -t 0 ]]; then
  printf '%s\n' 'Run this script from an interactive VPS terminal.' >&2
  exit 1
fi

IFS= read -r -p 'New staff username: ' username
IFS= read -r -s -p 'New staff passphrase: ' passphrase
printf '\n'
IFS= read -r -s -p 'Confirm new staff passphrase: ' confirmation
printf '\n'

if [[ "$passphrase" != "$confirmation" ]]; then
  printf '%s\n' 'The passphrases do not match.' >&2
  exit 1
fi
unset confirmation

reset_program=$(cat <<'JS'
import { DatabaseSync } from 'node:sqlite';
import { randomBytes, scryptSync } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const [enteredUsername, passphrase] = readFileSync(0, 'utf8').split('\0');
const username = enteredUsername.trim().toLowerCase();
if (!username || username.length > 64 || /[\x00-\x1f\x7f]/.test(username)) {
  console.error('Enter a staff username of 1 to 64 characters without control characters.');
  process.exit(1);
}
if (typeof passphrase !== 'string' || passphrase.length < 8 || passphrase.length > 256) {
  console.error('Enter a staff passphrase of 8 to 256 characters.');
  process.exit(1);
}

const path = join(process.env.ONEFLOCK_REVIEW_DATA ?? '/var/lib/dfcci', 'attendance.sqlite');
const salt = randomBytes(32).toString('hex');
const verifier = scryptSync(passphrase, salt, 64).toString('hex');
let db;
try {
  db = new DatabaseSync(path, { timeout:5000 });
  db.exec('PRAGMA busy_timeout=5000; BEGIN IMMEDIATE');
  const account = db.prepare('UPDATE administrator SET username=?, salt=?, verifier=? WHERE id=1');
  if (account.run(username, salt, verifier).changes !== 1) {
    throw new Error('No existing staff account found. Use the app setup page first.');
  }
  db.exec('DELETE FROM sessions');
  const hasTable = db.prepare("SELECT 1 FROM sqlite_schema WHERE type='table' AND name=?");
  if (hasTable.get('staff_recovery')) db.exec('DELETE FROM staff_recovery');
  if (hasTable.get('staff_email_recovery')) db.exec('DELETE FROM staff_email_recovery');
  db.exec('COMMIT');
  console.log('Staff account updated. Sign in with the new credentials.');
} catch (error) {
  if (db?.isTransaction) db.exec('ROLLBACK');
  console.error('Staff reset failed. ' + error.message);
  process.exitCode = 1;
} finally {
  db?.close();
}
JS
)

printf '%s\0%s\0' "$username" "$passphrase" |
  docker compose exec -T web node --input-type=module -e "$reset_program"
