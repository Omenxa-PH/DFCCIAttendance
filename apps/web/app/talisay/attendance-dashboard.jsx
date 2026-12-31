'use client';

import { churchName } from '../../lib/church-name.mjs';
import { attendanceReport, attendanceReportCsv } from '../../lib/attendance-report.mjs';
import { isMemberPhoto } from '../../lib/talisay.mjs';
import { SearchPage } from './search-page.jsx';

function ReportTable({ rows, peak, onService }) {
  return <table className="attendance-report-table">
    <thead><tr><th scope="col">Date</th><th scope="col">Service</th><th scope="col">Check-ins</th></tr></thead>
    <tbody>{rows.map((row) => <tr key={row.id}>
      <td><time dateTime={row.date}>{row.date}</time></td>
      <th scope="row">{onService ? <button type="button" onClick={() => onService(row.id)}>{row.name}</button> : row.name}</th>
      <td><div className="attendance-report-count">
        <meter aria-hidden="true" min={0} max={peak} value={row.checkIns} />
        <strong>{row.checkIns}</strong>
      </div></td>
    </tr>)}</tbody>
  </table>;
}

const checkInTime = new Intl.DateTimeFormat('en-PH', {
  timeZone: 'Asia/Manila', dateStyle: 'medium', timeStyle: 'short',
});

function AttendanceDetails({ rows }) {
  return <table className="attendance-report-table">
    <thead><tr><th scope="col">Attendee</th><th scope="col">Service</th><th scope="col">Checked in</th></tr></thead>
    <tbody>{rows.map((row) => <tr key={`${row.service_id}-${row.person_id}`}>
      <th scope="row"><div className="member-photo-field">
        {isMemberPhoto(row.photo) && <img src={row.photo} width="44" height="44" alt="" />}
        {row.displayName}
      </div></th>
      <td>{row.serviceName}</td>
      <td><time dateTime={new Date(row.recorded_at).toISOString()}>{checkInTime.format(row.recorded_at)}</time></td>
    </tr>)}</tbody>
  </table>;
}

export function AttendanceDashboard({ services, attendance, month, setMonth, refresh, onService, exportDisabled, displayName, displayPhoto }) {
  const report = attendanceReport(services, attendance, month);
  const serviceNames = new Map(report.rows.map((service) => [service.id, service.name]));
  const details = attendance.filter((record) => record.reason == null && serviceNames.has(record.service_id))
    .map((record) => ({ ...record, displayName: displayName(record), photo: displayPhoto(record), serviceName: serviceNames.get(record.service_id) }));
  const peak = Math.max(1, ...report.rows.map((row) => row.checkIns));

  function downloadCsv() {
    const blob = new Blob([attendanceReportCsv(report, month)], { type:'text/csv;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = `dfcci-attendance-${month}.csv`;
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 500);
  }

  return <section className="attendance-report" aria-label="Monthly attendance report">
    <div className="attendance-print-only">
      <p>{churchName}</p><h1>Attendance report</h1><p>{month} · Asia/Manila</p>
    </div>
    <div className="panel-heading attendance-screen-only">
      <label>Month<input type="month" value={month} onChange={(event) => setMonth(event.target.value)} /></label>
      <div className="actions">
        <button type="button" onClick={refresh}>Refresh check-ins</button>
        <button type="button" disabled={!month || exportDisabled} onClick={downloadCsv}>Download CSV</button>
        <button type="button" disabled={!month || exportDisabled} onClick={() => window.print()}>Print or save PDF</button>
      </div>
    </div>
    <dl className="stats" aria-label="Attendance totals">
      <div><dt>Services</dt><dd>{report.rows.length}</dd></div>
      <div><dt>Confirmed check-ins</dt><dd>{report.checkIns}</dd></div>
      <div><dt>Unique attendees</dt><dd>{report.uniqueAttendees}</dd></div>
    </dl>
    <section className="panel">
      <h2>Attendance by service</h2>
      <p>Counts exclude reversed check-ins and imported archive records. Unique attendees are counted once per month.</p>
      <div className="attendance-screen-only">
        <SearchPage key={month} items={report.rows} label="Search reported services" empty="No services to report for this month."
          searchText={(row) => `${row.name} ${row.date}`}>
          {(rows) => <ReportTable rows={rows} peak={peak} onService={onService} />}
        </SearchPage>
      </div>
      <div className="attendance-print-only">
        {report.rows.length ? <ReportTable rows={report.rows} peak={peak} /> : <p>No services to report for this month.</p>}
      </div>
    </section>
    <section className="panel">
      <h2>Check-in details</h2>
      <div className="attendance-screen-only">
        <SearchPage key={month} items={details} label="Search attendance details" empty="No confirmed check-ins for this month."
          searchText={(row) => `${row.displayName} ${row.serviceName} ${checkInTime.format(row.recorded_at)}`}>
          {(rows) => <AttendanceDetails rows={rows} />}
        </SearchPage>
      </div>
      <div className="attendance-print-only">
        {details.length ? <AttendanceDetails rows={details} /> : <p>No confirmed check-ins for this month.</p>}
      </div>
    </section>
  </section>;
}
