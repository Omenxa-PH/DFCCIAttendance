'use client';

import { checkInWindowMinutes } from '../../lib/check-in-window.mjs';

import { isMemberPhoto } from '../../lib/talisay.mjs';

import { useState } from 'react';
import { FormDialog } from '../form-dialog.jsx';
import { SearchPage, SearchSelect } from './search-page.jsx';

const zone = 'Asia/Manila';
const dateTime = new Intl.DateTimeFormat('en-PH', { timeZone: zone, dateStyle: 'medium', timeStyle: 'short' });
const serviceState = (service) => service.state === 'Open' && Date.now() >= service.closes_at ? 'Window ended' : service.state;
const defaultDate = () => new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date());

export function ServicesPanel({ services, attendance, send, busy, selectService }) {
  const [deleting, setDeleting] = useState(null);
  const [deleteError, setDeleteError] = useState('');
  const history = new Set(attendance.map((record) => record.service_id));
  return <>
    <section className="panel"><h2>Schedule a service</h2>
      <form className="form inline-form" onSubmit={async (event) => {
        event.preventDefault();
        const form = event.currentTarget;
        const values = new FormData(form);
        const action = values.get('repeat') === 'monthly-window' ? 'scheduleMonth' : 'schedule';
        if (await send({ action, autoOpen: values.has('autoOpen'), name: values.get('name'), startsAt: `${values.get('date')}T${values.get('time')}:00+08:00` })) form.reset();
      }}>
        <label>Service name<input name="name" required maxLength={100} /></label>
        <label>Date<input name="date" type="date" defaultValue={defaultDate()} required /></label>
        <label>Time<input name="time" type="time" defaultValue="09:00" required /></label>
        <label>Repeat<select name="repeat" defaultValue="once">
          <option value="once">One time</option>
          <option value="monthly-window">Weekly for one month</option>
        </select></label>
        <label className="checkbox"><input type="checkbox" name="autoOpen" defaultChecked /> Open kiosk automatically for {checkInWindowMinutes} minutes</label>
        <button className="primary" disabled={busy}>{busy ? 'Working…' : 'Schedule'}</button>
      </form>
    </section>
    <section className="panel"><h2>Service register</h2>
      <SearchPage items={services} label="Search services" empty="No services scheduled yet."
        searchText={(item) => [item.name,dateTime.format(item.starts_at),serviceState(item)].join(' ')}>
      {(rows) => <ul className="rows service-register">{rows.map((item) => {
        const status = serviceState(item);
        const deleteBlocked = history.has(item.id) ? 'Attendance history exists.' :
          status === 'Open' ? 'Close check-in first.' : '';
        const reasonId = `service-delete-reason-${item.id}`;
        return <li key={item.id}>
          <div><strong>{item.name}</strong><small>{dateTime.format(item.starts_at)}</small></div>
          <span className="state">{status}</span>
          <div className="service-actions">
            <button type="button" disabled={busy} onClick={() => selectService(item.id)}>View attendance</button>
            <button type="button" className="delete-service" disabled={busy || Boolean(deleteBlocked)}
              aria-describedby={deleteBlocked ? reasonId : undefined} aria-haspopup="dialog"
              onClick={() => { setDeleteError(''); setDeleting(item); }}>Delete service</button>
            {deleteBlocked && <small className="service-action-note" id={reasonId}>{deleteBlocked}</small>}
            {item.state === 'Scheduled' && <button type="button" className="primary" disabled={busy}
              onClick={async () => { if (await send({ action: 'open', serviceId: item.id })) selectService(item.id); }}>Start check-in · {checkInWindowMinutes} min</button>}
            {item.state === 'Scheduled' && item.starts_at > Date.now() && <button type="button" disabled={busy}
              aria-pressed={item.opens_at != null} onClick={() => send({ action:'setAutoOpen', serviceId:item.id, enabled:item.opens_at == null })}>
              {item.opens_at == null ? 'Enable auto-open' : 'Disable auto-open'}
            </button>}
            {status === 'Open' && <button type="button" disabled={busy}
              onClick={async () => { if (await send({ action:'assignKiosk', serviceId:item.id })) window.open('/kiosk','_blank','noopener'); }}>Open service kiosk</button>}
            {item.state === 'Open' && <button type="button" disabled={busy}
              onClick={() => send({ action:'close', serviceId:item.id })}>Close check-in</button>}
          </div>
        </li>;
      })}</ul>}
      </SearchPage>
    </section>
    {deleting && <FormDialog title="Delete service" busy={busy} error={deleteError} dismiss={() => setDeleting(null)}>
      <p>Delete <strong>{deleting.name}</strong> on {dateTime.format(deleting.starts_at)}?</p>
      <div className="actions">
        <button type="button" className="delete-service" disabled={busy} onClick={async () => {
          setDeleteError('');
          const deleted = await send({ action:'deleteService', serviceId:deleting.id }, setDeleteError);
          if (deleted) setDeleting(null);
        }}>{busy ? 'Deleting…' : 'Delete service'}</button>
        <button type="button" disabled={busy} onClick={() => setDeleting(null)}>Cancel</button>
      </div>
    </FormDialog>}
  </>;
}

export function AttendancePanel({ services, people, attendance, send, busy, selected, setSelected, openServices, displayName, displayPhoto }) {
  const [reversing, setReversing] = useState(null);
  const service = services.find((item) => item.id === selected) ?? services[0];
  const records = attendance.filter((record) => record.service_id === service?.id);
  return <>
    {service ? <section className="panel">
      <div className="panel-heading">
        <SearchSelect label="Attendance service" value={service.id}
          items={services.map((item) => ({ value:item.id, label:`${item.name} · ${dateTime.format(item.starts_at)}` }))}
          onChange={(id) => { setSelected(Number(id)); setReversing(null); }} />
        <span className="state">{serviceState(service)}</span>
      </div>
      {serviceState(service) === 'Open' && <form className="form inline-form" key={service.id} onSubmit={(event) => {
        event.preventDefault();
        const values = new FormData(event.currentTarget);
        send({ action: 'checkIn', serviceId: service.id, personId: Number(values.get('person')) });
      }}>
        <SearchSelect label="Person" name="person" required placeholder="Choose a registered person"
          items={people.map((person) => ({ value:person.id, label:`${person.name} · ${person.code}` }))} />
        <button className="primary" disabled={busy || people.length === 0}>{busy ? 'Saving…' : 'Confirm check-in'}</button>
      </form>}
      <h2>Confirmed attendance <span className="count">{service.present}</span></h2>
      <SearchPage key={service.id} items={records} label="Search check-ins" empty="No attendance recorded for this service."
        searchText={(record) => [displayName(record),record.code,dateTime.format(record.recorded_at),record.reason].join(' ')}>
      {(rows) => <ul className="rows">{rows.map((record) => <li key={record.person_id}>
        <div className="member-photo-field">
          {isMemberPhoto(displayPhoto(record)) && <img src={displayPhoto(record)} width="44" height="44" alt="" loading="lazy" />}
          <div><strong>{displayName(record)}</strong><small>{record.code} · {dateTime.format(record.recorded_at)}</small>
          {record.reason && <small>Reversed · {record.reason}</small>}</div></div>
        {!record.reason && <button disabled={busy} onClick={() => setReversing(record.person_id)}>Reverse</button>}
        {reversing === record.person_id && <form className="form inline-form full" onSubmit={async (event) => {
          event.preventDefault();
          const values = new FormData(event.currentTarget);
          if (await send({ action: 'reverse', serviceId: service.id, personId: record.person_id, reason: values.get('reason') })) setReversing(null);
        }}>
          <label>Reason<input required name="reason" maxLength={240} /></label>
          <button className="primary" disabled={busy}>Confirm reversal</button>
          <button type="button" onClick={() => setReversing(null)}>Cancel</button>
        </form>}
      </li>)}</ul>}
      </SearchPage>
    </section> : <section className="panel"><p>No services are available.</p><button className="primary" onClick={() => openServices()}>Schedule a service</button></section>}
  </>;
}
