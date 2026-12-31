const manilaDate = new Intl.DateTimeFormat('en-CA', {
  timeZone: 'Asia/Manila', year: 'numeric', month: '2-digit', day: '2-digit',
});

export function attendanceReport(services, attendance, month) {
  const byService = new Map();
  for (const record of attendance) {
    if (record.reason != null) continue;
    if (!byService.has(record.service_id)) byService.set(record.service_id, new Set());
    byService.get(record.service_id).add(record.person_id);
  }
  const attendees = new Set();
  const rows = [];
  for (const service of services) {
    const date = manilaDate.format(service.starts_at);
    const people = byService.get(service.id);
    if (date.slice(0, 7) !== month || (service.state === 'Scheduled' && !people?.size)) continue;
    for (const person of people ?? []) attendees.add(person);
    rows.push({ id: service.id, name: service.name, date, startsAt: service.starts_at, checkIns: people?.size ?? 0 });
  }
  rows.sort((a, b) => a.startsAt - b.startsAt || a.id - b.id);
  return {
    rows,
    checkIns: rows.reduce((sum, row) => sum + row.checkIns, 0),
    uniqueAttendees: attendees.size,
  };
}

function csvCell(value) {
  const text = String(value);
  const safe = typeof value === 'string' && /^[\s\uFEFF]*[=+\-@]|^[\t\r\n]/u.test(text) ? "'" + text : text;
  return '"' + safe.replaceAll('"', '""') + '"';
}

export function attendanceReportCsv(report, month) {
  const lines = [
    ['Row type', 'Month', 'Service date (Asia/Manila)', 'Service', 'Services', 'Confirmed check-ins', 'Unique attendees'],
    ['Monthly total', month, '', '', report.rows.length, report.checkIns, report.uniqueAttendees],
    ...report.rows.map((row) => ['Service', month, row.date, row.name, 1, row.checkIns, row.checkIns]),
  ];
  return '\uFEFF' + lines.map((row) => row.map(csvCell).join(',')).join('\r\n') + '\r\n';
}
