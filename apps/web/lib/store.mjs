import { checkInWindowMs } from './check-in-window.mjs';
import { DatabaseSync } from 'node:sqlite';
import { emptyOffice, isMemberPhoto, validateBackup } from './talisay.mjs';
import { createHash, randomBytes, scryptSync, timingSafeEqual } from 'node:crypto';

const hour = 3_600_000;
export const createCardToken = () => 'ofw1.' + randomBytes(32).toString('base64url');
const digest = (value) => createHash('sha256').update(value).digest('hex');

export class InputError extends Error {
  constructor(message, status = 400) {
    super(message);
    this.status = status;
  }
}

function text(value, label, max = 100) {
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max) {
    throw new InputError(`Enter ${label} up to ${max} characters.`);
  }
  return value.trim();
}

export function createStore(path, clock = Date.now) {
  const db = new DatabaseSync(path);
  const suggestions = new Map();
  db.exec(`
    PRAGMA foreign_keys=ON;
    PRAGMA journal_mode=WAL;
    PRAGMA busy_timeout=5000;
    CREATE TABLE IF NOT EXISTS administrator (
      id INTEGER PRIMARY KEY CHECK(id=1), username TEXT NOT NULL,
      salt TEXT NOT NULL, verifier TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS staff_recovery (
      id INTEGER PRIMARY KEY CHECK(id=1), digest TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS staff_email_recovery (
      id INTEGER PRIMARY KEY CHECK(id=1), digest TEXT NOT NULL, address TEXT NOT NULL,
      sent_at INTEGER NOT NULL, expires_at INTEGER NOT NULL
    );
    CREATE TABLE IF NOT EXISTS sessions (
      digest TEXT PRIMARY KEY, expires_at INTEGER NOT NULL
    );
    CREATE TABLE IF NOT EXISTS people (
      id INTEGER PRIMARY KEY, name TEXT NOT NULL, code TEXT NOT NULL UNIQUE,
      kind TEXT NOT NULL CHECK(kind IN ('Member', 'Visitor'))
    );
    CREATE TABLE IF NOT EXISTS services (
      id INTEGER PRIMARY KEY, name TEXT NOT NULL, starts_at INTEGER NOT NULL,
      opens_at INTEGER, closes_at INTEGER, state TEXT NOT NULL DEFAULT 'Scheduled'
        CHECK(state IN ('Scheduled','Open','Closed'))
    );
    CREATE TABLE IF NOT EXISTS deleted_services (
      service_id INTEGER PRIMARY KEY REFERENCES services(id)
    );
    CREATE TABLE IF NOT EXISTS office_review (
      slot INTEGER PRIMARY KEY CHECK(slot=1),
      revision INTEGER NOT NULL,
      payload TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS kiosk_assignment (
      slot INTEGER PRIMARY KEY CHECK(slot=1),
      service_id INTEGER NOT NULL REFERENCES services(id)
    );
    CREATE TABLE IF NOT EXISTS qr_cards (
      person_id INTEGER PRIMARY KEY REFERENCES people(id),
      digest TEXT NOT NULL UNIQUE
    );
    CREATE TABLE IF NOT EXISTS office_member_links (
      member_id TEXT PRIMARY KEY,
      person_id INTEGER NOT NULL UNIQUE REFERENCES people(id)
    );
    CREATE TABLE IF NOT EXISTS attendance (
      service_id INTEGER NOT NULL REFERENCES services(id),
      person_id INTEGER NOT NULL REFERENCES people(id),
      recorded_at INTEGER NOT NULL,
      PRIMARY KEY(service_id, person_id)
    );
    CREATE TABLE IF NOT EXISTS reversals (
      service_id INTEGER NOT NULL, person_id INTEGER NOT NULL,
      reason TEXT NOT NULL, reversed_at INTEGER NOT NULL,
      PRIMARY KEY(service_id, person_id),
      FOREIGN KEY(service_id, person_id) REFERENCES attendance(service_id, person_id)
    );
  `);

  db.prepare(`
    UPDATE services SET closes_at=starts_at+?
    WHERE state='Scheduled' AND opens_at=starts_at AND closes_at=starts_at+? AND starts_at>?
  `).run(checkInWindowMs, hour, clock());

  function atomic(action) {
    db.exec('BEGIN IMMEDIATE');
    try {
      const result = action();
      db.exec('COMMIT');
      return result;
    } catch (error) {
      db.exec('ROLLBACK');
      throw error;
    }
  }

  const account = db.prepare('SELECT * FROM administrator WHERE id=1');
  const configured = () => Boolean(account.get());
  function passwordVerifier(passphrase) {
    if (typeof passphrase !== 'string' || passphrase.length < 8 || passphrase.length > 256) {
      throw new InputError('Use a passphrase of 8 to 256 characters.');
    }
    const salt = randomBytes(32).toString('hex');
    return { salt, verifier:scryptSync(passphrase, salt, 64).toString('hex') };
  }

  function setup(username, passphrase) {
    const login = text(username, 'a username', 64).toLowerCase();
    const { salt, verifier } = passwordVerifier(passphrase);
    return atomic(() => {
      if (configured()) throw new InputError('Setup is already complete.', 409);
      db.prepare('INSERT INTO administrator VALUES (1, ?, ?, ?)').run(login, salt, verifier);
      return issueSession();
    });
  }

  function issueSession() {
    const token = randomBytes(32).toString('base64url');
    db.prepare('DELETE FROM sessions WHERE expires_at <= ?').run(clock());
    db.prepare('INSERT INTO sessions VALUES (?, ?)').run(digest(token), clock() + hour);
    return token;
  }

  function verifyPassphrase(row, passphrase) {
    if (typeof passphrase !== 'string' || passphrase.length > 256) return false;
    const presented = scryptSync(passphrase, row?.salt ?? 'oneflock-local', 64);
    return Boolean(row && timingSafeEqual(presented, Buffer.from(row.verifier, 'hex')));
  }

  function login(username, passphrase) {
    const row = account.get();
    if (!verifyPassphrase(row, passphrase) ||
        typeof username !== 'string' || row.username !== username.trim().toLowerCase()) {
      throw new InputError('Check your username and passphrase.', 401);
    }
    return issueSession();
  }

  function createRecoveryCode(passphrase) {
    return atomic(() => {
      const row = account.get();
      if (!verifyPassphrase(row, passphrase)) throw new InputError('Check your current passphrase.', 401);
      const code = 'dfcci-' + randomBytes(24).toString('base64url');
      db.prepare('INSERT INTO staff_recovery VALUES (1, ?) ON CONFLICT(id) DO UPDATE SET digest=excluded.digest')
        .run(digest(code));
      return { code, username:row.username };
    });
  }

  function issueEmailRecovery(address) {
    return atomic(() => {
      const now = clock();
      const existing = db.prepare('SELECT sent_at FROM staff_email_recovery WHERE id=1').get();
      if (!configured() || (existing && now - existing.sent_at < 60_000)) return null;
      const code = 'dfcci-email-' + randomBytes(24).toString('base64url');
      db.prepare(`
        INSERT INTO staff_email_recovery VALUES (1, ?, ?, ?, ?)
        ON CONFLICT(id) DO UPDATE SET digest=excluded.digest, address=excluded.address,
          sent_at=excluded.sent_at, expires_at=excluded.expires_at
      `).run(digest(code), address, now, now + 30 * 60_000);
      return code;
    });
  }

  function recoverStaff(code, newPassphrase, recoveryAddress) {
    return atomic(() => {
      const value = typeof code === 'string' ? code.trim() : '';
      const fromEmail = /^dfcci-email-[A-Za-z0-9_-]{32}$/.test(value);
      const fromCode = /^dfcci-[A-Za-z0-9_-]{32}$/.test(value);
      const recovery = fromEmail
        ? db.prepare('SELECT digest,address,expires_at FROM staff_email_recovery WHERE id=1').get()
        : db.prepare('SELECT digest FROM staff_recovery WHERE id=1').get();
      const accepted = (fromCode || fromEmail) &&
        timingSafeEqual(Buffer.from(digest(value), 'hex'), Buffer.from(recovery?.digest ?? '0'.repeat(64), 'hex'));
      const row = account.get();
      if (!recovery || !accepted || !row ||
          (fromEmail && (recovery.address !== recoveryAddress || recovery.expires_at <= clock()))) {
        throw new InputError('The recovery code or email link is invalid, expired, or already used.', 401);
      }
      if (newPassphrase !== undefined) {
        const { salt, verifier } = passwordVerifier(newPassphrase);
        db.prepare('UPDATE administrator SET salt=?, verifier=? WHERE id=1').run(salt, verifier);
        db.exec('DELETE FROM sessions; DELETE FROM staff_recovery; DELETE FROM staff_email_recovery');
      } else if (fromEmail) {
        db.exec('DELETE FROM staff_email_recovery WHERE id=1');
      } else {
        db.exec('DELETE FROM staff_recovery WHERE id=1');
      }
      return row.username;
    });
  }

  function authenticated(token) {
    return Boolean(token && db.prepare(
      'SELECT 1 FROM sessions WHERE digest=? AND expires_at>?',
    ).get(digest(token), clock()));
  }

  function logout(token) {
    if (token) db.prepare('DELETE FROM sessions WHERE digest=?').run(digest(token));
  }

  function register(input) {
    const name = text(input.name, 'a display name', 120);
    const code = text(input.code, 'a person code', 24).toUpperCase();
    if (!/^[A-Z0-9][A-Z0-9-]{1,23}$/.test(code)) {
      throw new InputError('Use 2 to 24 letters, numbers or dashes for the code.');
    }
    if (!['Member','Visitor'].includes(input.kind) || input.agreed !== true) {
      throw new InputError('Choose a profile type and confirm registration agreement.');
    }
    const result = db.prepare('INSERT INTO people(name,code,kind) VALUES(?,?,?) ON CONFLICT(code) DO NOTHING')
      .run(name, code, input.kind);
    if (result.changes === 0) throw new InputError('That code is already registered.', 409);
    return result.lastInsertRowid;
  }

  function insertService(name, starts, autoOpen) {
    db.prepare('INSERT INTO services(name,starts_at,opens_at,closes_at) VALUES(?,?,?,?)')
      .run(name, starts, autoOpen ? starts : null, autoOpen ? starts + checkInWindowMs : null);
  }

  function schedule(input) {
    const name = text(input.name, 'a service name');
    const starts = Date.parse(input.startsAt);
    if (!Number.isFinite(starts)) throw new InputError('Choose a service date and time.');
    insertService(name, starts, input.autoOpen === true);
  }

  function scheduleMonth(input) {
    const name = text(input.name, 'a service name');
    if (typeof input.startsAt !== 'string' || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:00\+08:00$/.test(input.startsAt)) {
      throw new InputError('Choose a service date and time in Asia/Manila.');
    }
    const starts = Date.parse(input.startsAt);
    const offset = 8 * hour;
    const local = new Date(starts + offset);
    if (!Number.isFinite(starts) || local.toISOString().slice(0, 19) !== input.startsAt.slice(0, 19)) {
      throw new InputError('Choose a valid service date and time.');
    }
    const end = new Date(local);
    end.setUTCMonth(end.getUTCMonth() + 2, 0);
    end.setUTCDate(Math.min(local.getUTCDate(), end.getUTCDate()));
    const week = 7 * 24 * hour;

    return atomic(() => {
      const find = db.prepare('SELECT id FROM services WHERE name=? COLLATE NOCASE AND starts_at=? AND id NOT IN (SELECT service_id FROM deleted_services)');
      let scheduled = 0;
      let skipped = 0;
      for (let start = starts; start <= end.getTime() - offset; start += week) {
        if (find.get(name, start)) skipped++;
        else {
          insertService(name, start, input.autoOpen === true);
          scheduled++;
        }
      }
      return { scheduled, skipped };
    });
  }

  function setAutoOpen(id, enabled) {
    if (typeof enabled !== 'boolean') throw new InputError('Choose an automatic check-in setting.');
    const change = db.prepare(`
      UPDATE services SET opens_at=CASE WHEN ? THEN starts_at ELSE NULL END,
        closes_at=CASE WHEN ? THEN starts_at+? ELSE NULL END
      WHERE id=? AND state='Scheduled' AND starts_at>?
    `).run(Number(enabled), Number(enabled), checkInWindowMs, id, clock());
    if (!change.changes) throw new InputError('Automatic check-in can be changed for upcoming scheduled services.', 409);
  }

  function kioskInfo() {
    const now = clock();
    const active = db.prepare(`
      SELECT s.id, s.name, s.starts_at, s.closes_at
      FROM services s LEFT JOIN kiosk_assignment k ON k.slot=1 AND k.service_id=s.id
      WHERE s.opens_at<=? AND s.closes_at>?
        AND ((s.state='Open' AND k.slot=1) OR s.state='Scheduled')
      ORDER BY (k.slot IS NOT NULL) DESC, s.opens_at, s.id
      LIMIT 1
    `).get(now, now);
    return { service: active ?? null };
  }

  function requireKiosk(serviceId) {
    if (kioskInfo().service?.id !== serviceId) {
      throw new InputError('This kiosk check-in window has ended. Ask a volunteer.', 409);
    }
  }

  function setState(id, state) {
    return atomic(() => {
      const now = clock();
      const changed = state === 'Open'
        ? db.prepare("UPDATE services SET state='Open', opens_at=?, closes_at=? WHERE id=? AND state='Scheduled'")
            .run(now, now + checkInWindowMs, id).changes
        : db.prepare(`UPDATE services SET state='Closed' WHERE id=? AND
            (state='Open' OR (state='Scheduled' AND opens_at<=? AND closes_at>?))`).run(id, now, now).changes;
      if (!changed) throw new InputError('The service status changed. Refresh and try again.', 409);
      if (state === 'Open') {
        db.prepare('INSERT INTO kiosk_assignment VALUES (1, ?) ON CONFLICT(slot) DO UPDATE SET service_id=excluded.service_id').run(id);
      } else {
        db.prepare('DELETE FROM kiosk_assignment WHERE service_id=?').run(id);
      }
    });
  }

  function deleteService(id) {
    atomic(() => {
      const service = db.prepare(`
        SELECT * FROM services WHERE id=? AND id NOT IN (SELECT service_id FROM deleted_services)
      `).get(id);
      if (!service) throw new InputError('This service has already been removed or is unavailable.', 404);
      const now = clock();
      if (service.state !== 'Closed' && service.opens_at != null &&
          service.opens_at <= now && now < service.closes_at) {
        throw new InputError('Close check-in before deleting this service.', 409);
      }
      if (db.prepare('SELECT 1 FROM attendance WHERE service_id=?').get(id)) {
        throw new InputError('This service has attendance history and cannot be deleted.', 409);
      }
      db.prepare("UPDATE services SET state='Closed' WHERE id=?").run(id);
      db.prepare('DELETE FROM kiosk_assignment WHERE service_id=?').run(id);
      db.prepare('INSERT INTO deleted_services(service_id) VALUES(?)').run(id);
    });
  }

  function assignKiosk(serviceId) {
    atomic(() => {
      activeService(serviceId);
      db.prepare('INSERT INTO kiosk_assignment VALUES (1, ?) ON CONFLICT(slot) DO UPDATE SET service_id=excluded.service_id').run(serviceId);
    });
  }

  function activeService(serviceId) {
    const now = clock();
    const service = db.prepare('SELECT * FROM services WHERE id=?').get(serviceId);
    if (!service || service.state === 'Closed' || service.opens_at == null || now < service.opens_at || now >= service.closes_at) {
      throw new InputError('This service is outside its open check-in window.', 409);
    }
    return now;
  }

  function saveAttendance(serviceId, personId) {
    const now = activeService(serviceId);
    if (!db.prepare('SELECT id FROM people WHERE id=?').get(personId)) {
      throw new InputError('Choose a registered person.', 404);
    }
    const result = db.prepare(
      'INSERT INTO attendance VALUES(?,?,?) ON CONFLICT(service_id,person_id) DO NOTHING',
    ).run(serviceId, personId, now);
    return result.changes ? 'Attendance recorded.' : 'This attendance record already exists.';
  }

  function kioskAttendanceResult(serviceId, personId, includeReceipt) {
    const message = saveAttendance(serviceId, personId);
    if (!includeReceipt) return message;
    const record = db.prepare(`
      SELECT p.name, p.kind, a.recorded_at, s.name AS serviceName, l.member_id
      FROM attendance a JOIN people p ON p.id=a.person_id JOIN services s ON s.id=a.service_id
      LEFT JOIN office_member_links l ON l.person_id=a.person_id
      LEFT JOIN reversals r ON r.person_id=a.person_id AND r.service_id=a.service_id
      WHERE a.service_id=? AND a.person_id=? AND r.person_id IS NULL
    `).get(serviceId, personId);
    if (!record) return { message };
    const member = record.member_id && office().backup.members.find((entry) => entry.id === record.member_id);
    return { message, receipt: {
      name: member?.name ?? record.name,
      kind: record.kind,
      serviceName: record.serviceName,
      recordedAt: record.recorded_at,
      photo: isMemberPhoto(member?.profilePhoto) ? member.profilePhoto : undefined,
    } };
  }

  const checkIn = (serviceId, personId) => atomic(() => saveAttendance(serviceId, personId));

  function issueCard(personId, token = createCardToken()) {
    if (!db.prepare('SELECT id FROM people WHERE id=?').get(personId)) {
      throw new InputError('Choose a registered person.', 404);
    }
    db.prepare('INSERT INTO qr_cards VALUES(?,?) ON CONFLICT(person_id) DO UPDATE SET digest=excluded.digest')
      .run(personId, digest(token));
    return token;
  }

  function kioskCardPerson(token) {
    const card = typeof token === 'string' && /^ofw1\.[A-Za-z0-9_-]{43}$/.test(token)
      ? db.prepare('SELECT person_id FROM qr_cards WHERE digest=?').get(digest(token))
      : null;
    if (!card) throw new InputError('We couldn’t use that QR card. Ask a volunteer.');
    return card.person_id;
  }

  function kioskCheckIn(serviceId, token, includeReceipt = false) {
    return atomic(() => {
      requireKiosk(serviceId);
      return kioskAttendanceResult(serviceId, kioskCardPerson(token), includeReceipt);
    });
  }

  function kioskPerson(query) {
    const value = text(query, 'your full name or person code', 120);
    const code = db.prepare('SELECT id FROM people WHERE code=?').get(value.toUpperCase());
    if (code) return code.id;
    const matches = db.prepare('SELECT id FROM people WHERE name=? COLLATE NOCASE LIMIT 2').all(value);
    if (matches.length !== 1) {
      throw new InputError('Use your exact full name or person code. If you need help, ask a volunteer.');
    }
    return matches[0].id;
  }

  function kioskFind(serviceId, query) {
    requireKiosk(serviceId);
    kioskPerson(query);
  }

  function kioskSuggestions(serviceId, query, page = 0) {
    requireKiosk(serviceId);
    const search = typeof query === 'string' ? query.trim() : '';
    if (Array.from(search).length < 3 || search.length > 120) return [];
    if (!Number.isSafeInteger(page) || page < 0 || page > Math.floor(Number.MAX_SAFE_INTEGER / 10)) {
      throw new InputError('Invalid search page.');
    }
    const terms = search.split(/\s+/).map((term) => term.replace(/[!%_]/g, (character) => '!' + character));
    const items = db.prepare(`
      SELECT p.id, p.name AS label, EXISTS (
        SELECT 1 FROM people AS other WHERE other.id <> p.id AND other.name = p.name COLLATE NOCASE
      ) AS ambiguous
      FROM people AS p WHERE ${terms.map(() => "p.name LIKE ? ESCAPE '!'").join(' AND ')}
      ORDER BY p.name COLLATE NOCASE, p.id LIMIT 11 OFFSET ?
    `).all(...terms.map((term) => '%' + term + '%'), page * 10);
    const now = clock();
    for (const [key, entry] of suggestions) {
      if (entry.expires <= now) suggestions.delete(key);
    }
    return items.map(({ id, label, ambiguous }) => {
      if (ambiguous) return { key:null, label };
      while (suggestions.size >= 512) suggestions.delete(suggestions.keys().next().value);
      const key = randomBytes(18).toString('base64url');
      suggestions.set(key, { serviceId, personId: id, expires: now + 60_000 });
      return { key, label };
    });
  }

  function kioskSelectedPerson(serviceId, query, selection) {
    if (selection == null) return kioskPerson(query);
    const candidate = suggestions.get(selection);
    if (!candidate || candidate.serviceId !== serviceId || candidate.expires <= clock()) {
      throw new InputError('That suggestion expired. Search for your name again.', 409);
    }
    return candidate.personId;
  }

  function kioskPreview(serviceId, { token, query, selection }) {
    requireKiosk(serviceId);
    const personId = token === undefined
      ? kioskSelectedPerson(serviceId, query, selection)
      : kioskCardPerson(token);
    const person = db.prepare(`
      SELECT p.name, l.member_id FROM people p
      LEFT JOIN office_member_links l ON l.person_id=p.id WHERE p.id=?
    `).get(personId);
    if (!person) throw new InputError('Choose a registered person.', 404);
    const member = person.member_id && office().backup.members.find((entry) => entry.id === person.member_id);
    return {
      name: member?.name ?? person.name,
      photo: isMemberPhoto(member?.profilePhoto) ? member.profilePhoto : undefined,
    };
  }

  function kioskSearchCheckIn(serviceId, query, selection, includeReceipt = false) {
    return atomic(() => {
      requireKiosk(serviceId);
      return kioskAttendanceResult(serviceId, kioskSelectedPerson(serviceId, query, selection), includeReceipt);
    });
  }

  function kioskRegister(serviceId, input, token = createCardToken()) {
    return atomic(() => {
      requireKiosk(serviceId);
      const name = text(input.name, 'a display name', 120);
      if (db.prepare('SELECT 1 FROM people WHERE name=? COLLATE NOCASE').get(name)) {
        throw new InputError('Ask a volunteer to complete registration.', 409);
      }
      let personId;
      try {
        personId = register(input);
      } catch (error) {
        if (error instanceof InputError && error.status === 409) {
          throw new InputError('Ask a volunteer to complete registration.', 409);
        }
        throw error;
      }
      saveAttendance(serviceId, personId);
      return issueCard(personId, token);
    });
  }

  function reverse(serviceId, personId, reason) {
    const explanation = text(reason, 'a reason', 240);
    const record = db.prepare('SELECT 1 FROM attendance WHERE service_id=? AND person_id=?')
      .get(serviceId, personId);
    if (!record) throw new InputError('Attendance record unavailable.', 404);
    db.prepare('INSERT INTO reversals VALUES(?,?,?,?) ON CONFLICT DO NOTHING')
      .run(serviceId, personId, explanation, clock());
  }

  function office() {
    const row = db.prepare('SELECT revision,payload FROM office_review WHERE slot=1').get();
    return row ? { revision: row.revision, backup: JSON.parse(row.payload) } : { revision: 0, backup: emptyOffice() };
  }

  function saveOffice(revision, backup, registerMemberId) {
    try { validateBackup(backup); } catch (error) { throw new InputError(error.message); }
    return atomic(() => {
      const current = office();
      if (current.revision !== revision) throw new InputError('The workspace changed. Reload before saving.', 409);
      const memberIds = new Set(backup.members.map((member) => member.id));
      if (db.prepare('SELECT member_id FROM office_member_links').all().some(({ member_id }) => !memberIds.has(member_id))) {
        throw new InputError('Keep members connected to kiosk history in the office roster.', 409);
      }
      if (registerMemberId !== undefined) {
        const member = backup.members.find((entry) => entry.id === registerMemberId);
        if (!member || member.active === false || current.backup.members.some((entry) => entry.id === registerMemberId)) {
          throw new InputError('Choose a new active member for kiosk registration.');
        }
        connectNewKioskMember(member);
      }
      const membersById = new Map(backup.members.map((member) => [member.id, member]));
      const previousMembersById = new Map(current.backup.members.map((member) => [member.id, member]));
      for (const { member_id, person_id } of db.prepare('SELECT * FROM office_member_links').all()) {
        const name = membersById.get(member_id).name;
        const previous = previousMembersById.get(member_id);
        if (previous && name !== previous.name) {
          db.prepare('UPDATE people SET name=? WHERE id=?').run(text(name, 'a display name', 120), person_id);
        }
      }
      db.prepare(`
        INSERT INTO office_review VALUES (1, ?, ?)
        ON CONFLICT(slot) DO UPDATE SET revision=excluded.revision,payload=excluded.payload
      `).run(revision + 1, JSON.stringify(backup));
      return { revision: revision + 1, backup };
    });
  }

  function connectNewKioskMember(member) {
    const name = text(member.name, 'a display name', 120);
    const sameName = db.prepare('SELECT 1 FROM people WHERE name=? COLLATE NOCASE').get(name);
    if (sameName) throw new InputError('A kiosk profile already uses this name. Save the member record and connect the existing profile.', 409);
    const personId = register({ name, code: 'M-' + randomBytes(8).toString('hex'), kind: 'Member', agreed: true });
    db.prepare('INSERT INTO office_member_links VALUES (?, ?)').run(member.id, personId);
  }

  function linkOfficeMember(memberId, personId) {
    return atomic(() => {
      const member = office().backup.members.find((entry) => entry.id === memberId);
      if (!member || member.active === false) throw new InputError('Choose an active office member.');
      if (db.prepare('SELECT 1 FROM office_member_links WHERE member_id=?').get(memberId)) {
        throw new InputError('This member is already connected.', 409);
      }
      if (personId === null) return connectNewKioskMember(member);
      if (!db.prepare('SELECT 1 FROM people WHERE id=?').get(personId)) throw new InputError('Choose an existing kiosk profile.');
      if (db.prepare('SELECT 1 FROM office_member_links WHERE person_id=?').get(personId)) {
        throw new InputError('This kiosk profile is already connected.', 409);
      }
      db.prepare('INSERT INTO office_member_links VALUES (?, ?)').run(memberId, personId);
    });
  }

  function officeAttendance() {
    const { people, services, attendance } = snapshot();
    const links = db.prepare('SELECT member_id, person_id FROM office_member_links').all();
    return { people, services, attendance, links };
  }

  function snapshot() {
    const now = clock();
    return {
      people: db.prepare('SELECT * FROM people ORDER BY name, code').all(),
      services: db.prepare(`
        SELECT s.*, COUNT(a.person_id) - COUNT(r.person_id) AS present
        FROM services s LEFT JOIN attendance a ON a.service_id=s.id
        LEFT JOIN reversals r ON r.service_id=a.service_id AND r.person_id=a.person_id
        WHERE s.id NOT IN (SELECT service_id FROM deleted_services)
        GROUP BY s.id ORDER BY s.starts_at DESC, s.id DESC
      `).all().map((service) => {
        if (service.state !== 'Scheduled' || service.opens_at == null || now < service.opens_at) return service;
        return { ...service, state: now < service.closes_at ? 'Open' : 'Closed' };
      }),
      attendance: db.prepare(`
        SELECT a.*, p.name, p.code, r.reason FROM attendance a
        JOIN people p ON p.id=a.person_id
        LEFT JOIN reversals r ON r.service_id=a.service_id AND r.person_id=a.person_id
        ORDER BY a.recorded_at DESC
      `).all(),
    };
  }

  return { configured, setup, login, authenticated, logout, createRecoveryCode, issueEmailRecovery, recoverStaff, register, schedule, scheduleMonth, setAutoOpen, setState, deleteService, checkIn, reverse, snapshot, office, saveOffice, linkOfficeMember, officeAttendance, kioskInfo, kioskCheckIn, kioskPreview, kioskFind, kioskSuggestions, kioskSearchCheckIn, kioskRegister, assignKiosk, issueCard, close: () => db.close() };
}
