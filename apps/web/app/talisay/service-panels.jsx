'use client';

import { useState } from 'react';

const zone = 'Asia/Manila';
const dateTime = new Intl.DateTimeFormat('en-PH', { timeZone: zone, dateStyle: 'medium', timeStyle: 'short' });
const serviceState = (service) => service.state === 'Open' && Date.now() >= service.closes_at ? 'Window ended' : service.state;
const defaultDate = () => new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date());

export function ServicesPanel({ services, send, busy, selectService }) {
  return <>
    <section className="panel"><h2>Schedule a service</h2>
      <form className="form inline-form" onSubmit={async (event) => {
        event.preventDefault();
        const form = event.currentTarget;
        const values = new FormData(form);
        if (await send({ action: 'schedule', name: values.get('name'), startsAt: `${values.get('date')}T${values.get('time')}:00+08:00` })) form.reset();
      }}>
        <label>Service name<input name="name" required maxLength={100} /></label>
        <label>Date<input name="date" type="date" defaultValue={defaultDate()} required /></label>
        <label>Time<input name="time" type="time" defaultValue="09:00" required /></label>
        <button className="primary" disabled={busy}>{busy ? 'Working…' : 'Schedule'}</button>
      </form>
    </section>
    <section className="panel"><h2>Service register</h2>
      {services.length === 0 && <p>No services scheduled yet.</p>}
      <ul className="rows">{services.map((item) => <li key={item.id}>
        <div><strong>{item.name}</strong><small>{dateTime.format(item.starts_at)}</small></div>
        <span className="state">{serviceState(item)}</span>
        <div className="actions">
          {item.state === 'Scheduled' && <button className="primary" disabled={busy}
            onClick={async () => { if (await send({ action: 'open', serviceId: item.id })) selectService(item.id); }}>Start check-in · 60 min</button>}
          {serviceState(item) === 'Open' && <button disabled={busy} onClick={async () => { if (await send({ action:'assignKiosk', serviceId:item.id })) window.open('/kiosk','_blank','noopener'); }}>Open service kiosk</button>}
          {item.state === 'Open' && <button disabled={busy} onClick={() => send({ action: 'close', serviceId: item.id })}>Close check-in</button>}
          <button disabled={busy} onClick={() => selectService(item.id)}>View attendance</button>
        </div>
      </li>)}</ul>
    </section>
  </>;
}

export function AttendancePanel({ services, people, attendance, send, busy, selected, setSelected, openServices, displayName }) {
  const [reversing, setReversing] = useState(null);
  const service = services.find((item) => item.id === selected) ?? services[0];
  const records = attendance.filter((record) => record.service_id === service?.id);
  return <>
    {service ? <section className="panel">
      <div className="panel-heading"><label>Service<select aria-label="Attendance service" value={service.id} onChange={(event) => { setSelected(Number(event.target.value)); setReversing(null); }}>
        {services.map((item) => <option key={item.id} value={item.id}>{item.name} · {dateTime.format(item.starts_at)}</option>)}
      </select></label><span className="state">{serviceState(service)}</span></div>
      {serviceState(service) === 'Open' && <form className="form inline-form" key={service.id} onSubmit={(event) => {
        event.preventDefault();
        const values = new FormData(event.currentTarget);
        send({ action: 'checkIn', serviceId: service.id, personId: Number(values.get('person')) });
      }}>
        <label>Person<select name="person" aria-label="Person" defaultValue="" required><option value="" disabled>Choose a registered person</option>
          {people.map((person) => <option key={person.id} value={person.id}>{person.name} · {person.code}</option>)}
        </select></label>
        <button className="primary" disabled={busy || people.length === 0}>{busy ? 'Saving…' : 'Confirm check-in'}</button>
      </form>}
      <h2>Confirmed attendance <span className="count">{service.present}</span></h2>
      {records.length ? <ul className="rows">{records.map((record) => <li key={record.person_id}>
        <div><strong>{displayName(record)}</strong><small>{record.code} · {dateTime.format(record.recorded_at)}</small>
          {record.reason && <small>Reversed · {record.reason}</small>}</div>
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
      </li>)}</ul> : <p>No attendance recorded for this service.</p>}
    </section> : <section className="panel"><p>No services are available.</p><button className="primary" onClick={() => openServices()}>Schedule a service</button></section>}
  </>;
}
