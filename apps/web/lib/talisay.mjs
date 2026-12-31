import { churchName } from './church-name.mjs';
export const backupVersion = 4;
export const backupApp = 'dfccitalisay-database';
export const maxBackupSize = 2_000_000;
export const maxMemberPhotoLength = 8192;

export function isMemberPhoto(value) {
  return typeof value === 'string' && value.length <= maxMemberPhotoLength &&
    /^data:image\/jpeg;base64,\/9j\/[A-Za-z0-9+/]*={0,2}$/.test(value);
}

export function emptyOffice() {
  return {
    app: backupApp, version: backupVersion, dateFormat: 'YYYY-MM-DD',
    members: [], attend: [], giving: [],
    cats: { groups: [], statuses: [], ministries: [], offeringTypes: [] },
  };
}

export function validateBackup(backup) {
  if (!backup || backup.app !== backupApp || backup.version !== backupVersion ||
      backup.dateFormat !== 'YYYY-MM-DD') {
    throw new Error(`Choose a ${churchName} version 4 JSON backup.`);
  }
  if (JSON.stringify(backup).length > maxBackupSize) throw new Error('Backup exceeds the review size limit.');
  for (const key of ['members', 'attend', 'giving']) {
    if (!Array.isArray(backup[key])) throw new Error(`Backup is missing the ${key} list.`);
    const ids = new Set();
    for (const row of backup[key]) {
      if (!row || typeof row.id !== 'string' || !row.id || ids.has(row.id)) {
        throw new Error(`Backup contains a missing or duplicate ${key} ID.`);
      }
      ids.add(row.id);
    }
  }
  if (backup.members.some((row) => typeof row.name !== 'string' || !row.name.trim())) {
    throw new Error('Every member needs a name.');
  }
  if (backup.members.some((row) => row.profilePhoto !== undefined && !isMemberPhoto(row.profilePhoto))) {
    throw new Error('A member profile photo is invalid or too large.');
  }
  const isDate = (value) => typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) &&
    Number.isFinite(Date.parse(value)) && new Date(value).toISOString().startsWith(value);
  if (backup.attend.some((row) => !isDate(row.date) || typeof row.service !== 'string' ||
    !row.service.trim() || !Array.isArray(row.presentIds) ||
    row.presentIds.some((id) => typeof id !== 'string') ||
    new Set(row.presentIds).size !== row.presentIds.length)) {
    throw new Error('An attendance record has an invalid date, service, or member list.');
  }
  if (backup.giving.some((row) => !isDate(row.date) || !Number.isFinite(row.amount) || row.amount <= 0)) {
    throw new Error('A giving record has an invalid date or amount.');
  }
  const cats = backup.cats;
  if (!cats || ['groups', 'statuses', 'ministries', 'offeringTypes'].some((key) =>
    !Array.isArray(cats[key]) || cats[key].some((value) => typeof value !== 'string'))) {
    throw new Error('Backup categories are incomplete.');
  }
  const ids = new Set(backup.members.map((member) => member.id));
  return {
    members: backup.members.length,
    attendance: backup.attend.length,
    giving: backup.giving.length,
    unresolved: backup.attend.reduce((total, row) => total + row.presentIds.filter((id) => !ids.has(id)).length, 0) +
      backup.giving.filter((row) => row.memberId && !ids.has(row.memberId)).length,
  };
}

export function monthlySummary(office, month) {
  const attendance = office.attend.filter(({ date }) => date.startsWith(month));
  const giving = office.giving.filter(({ date }) => date.startsWith(month));
  return {
    services: attendance.length,
    visits: attendance.reduce((total, row) => total + row.presentIds.length, 0),
    giving: giving.reduce((total, row) => total + row.amount, 0),
  };
}
