'use client';

import { useEffect, useState } from 'react';

const zone = 'Asia/Manila';
const day = new Intl.DateTimeFormat('en-PH', { timeZone: zone, dateStyle: 'full' });
const dateTime = new Intl.DateTimeFormat('en-PH', { timeZone: zone, dateStyle: 'medium', timeStyle: 'short' });
const serviceState = (service) => service.state === 'Open' && Date.now() >= service.closes_at ? 'Window ended' : service.state;
const defaultDate = () => new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date());

function Brand() {
  return <header className="masthead"><div className="brand">
    <img src="/door-mark.png" alt="" width="42" height="42" />
    <strong>DFCCI</strong>
  </div><span className="scope">Local web review</span></header>;
}

function Heading({ section, title, children }) {
  return <header className="heading">
    <p className="marker">{section}</p><h1>{title}</h1>{children}
  </header>;
}

function authentication(state, busy, submit) {
  const wording = state.configured ? 'Staff sign-in' : 'Set up this web workspace';
  return <main className="signin" id="workspace">
    <div>
      <Heading section="Church attendance" title={wording}>
        <a href="/kiosk">Open public kiosk</a>
        {!state.configured && <p>Use synthetic profiles and services for this local review.</p>}
      </Heading>
      <form className="panel form" onSubmit={(event) => {
        event.preventDefault();
        const values = new FormData(event.currentTarget);
        submit({ action: state.configured ? 'login' : 'setup', username: values.get('username'), passphrase: values.get('passphrase') });
        event.currentTarget.elements.passphrase.value = '';
      }}>
        <label>Username<input name="username" autoComplete="username" required maxLength={64} /></label>
        <label>Passphrase<input name="passphrase" type="password" required minLength={state.configured ? undefined : 8} maxLength={256}
          autoComplete={state.configured ? 'current-password' : 'new-password'} /></label>
        <button className="primary" disabled={busy}>{busy ? 'Working…' : state.configured ? 'Sign in' : 'Create administrator'}</button>
      </form>
    </div>
    <img className="sunrise" src="/welcome-scene.png" alt="" width="1200" height="700" />
  </main>;
}

export default function OneFlock() {
  const [data, setData] = useState(null);
  const [tab, setTab] = useState('Overview');
  const [selected, setSelected] = useState(null);
  const [query, setQuery] = useState('');
  const [registration, setRegistration] = useState(false);
  const [reversing, setReversing] = useState(null);
  const [card, setCard] = useState(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  async function refresh(signal) {
    const response = await fetch('/api/attendance', { signal, cache: 'no-store' });
    const result = await response.json();
    if (!response.ok) throw new Error(result.error ?? 'The attendance workspace is unavailable.');
    setData(result);
  }

  useEffect(() => {
    const controller = new AbortController();
    refresh(controller.signal).catch((cause) => {
      if (cause.name !== 'AbortError') setError(cause.message);
    });
    return () => controller.abort();
  }, []);

  async function send(payload) {
    if (busy) return false;
    setBusy(true);
    setMessage('');
    setError('');
    try {
      const response = await fetch('/api/attendance', {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload),
      });
      const result = await response.json();
      if (!response.ok) {
        if (response.status === 401 && data?.authenticated) await refresh();
        throw new Error(result.error ?? 'The request could not finish.');
      }
      setData(result);
      if (result.card) setCard(result.card);
      setMessage(result.message ?? '');
      if (payload.action === 'logout') {
        setTab('Overview');
        setSelected(null);
        setQuery('');
        setRegistration(false);
        setReversing(null);
        setCard(null);
      }
      return true;
    } catch (cause) {
      setError(cause.message);
      return false;
    } finally {
      setBusy(false);
    }
  }

  function navigate(name, serviceId) {
    setTab(name);
    setError('');
    setMessage('');
    setReversing(null);
    setCard(null);
    if (serviceId) setSelected(serviceId);
  }

  async function openKiosk(serviceId) {
    if (serviceId && !await send({ action: 'assignKiosk', serviceId })) return;
    if (await send({ action: 'logout' })) window.location.assign('/kiosk');
  }

  const feedback = <>
    {error && <p className="notice error" role="alert">{error}</p>}
    {message && <p className="notice" role="status">{message}</p>}
  </>;
  if (!data) return <div className="shell"><Brand /><main>{feedback}
    {error
      ? <button onClick={() => { setError(''); refresh().catch((cause) => setError(cause.message)); }}>Try again</button>
      : <p role="status">Opening the workspace…</p>}
  </main></div>;
  if (!data.authenticated) return <div className="shell"><Brand />{feedback}{authentication(data, busy, send)}</div>;

  const { people, services, attendance } = data;
  const service = services.find((item) => item.id === selected) ?? services[0];
  const opened = services.find((item) => serviceState(item) === 'Open');
  const present = services.reduce((total, item) => total + item.present, 0);
  const peopleFiltered = people.filter((person) => `${person.name} ${person.code}`.toLowerCase().includes(query.trim().toLowerCase()));
  const records = attendance.filter((record) => record.service_id === service?.id);

  return <div className="shell">
    <a className="skip" href="#workspace">Skip to content</a>
    <Brand />
    <div className="layout">
      <aside className="sidebar" aria-label="Staff navigation">
        <nav>{['Overview','Services','People','Attendance'].map((label) =>
          <button key={label} aria-current={tab === label ? 'page' : undefined} onClick={() => navigate(label)}>
            {label}<span aria-hidden="true">›</span>
          </button>)}</nav>
        <button onClick={() => openKiosk()} disabled={busy}>Open kiosk <span aria-hidden="true">›</span></button>
        <button className="logout" disabled={busy} onClick={() => send({ action: 'logout' })}>Sign out</button>
      </aside>
      <main id="workspace" aria-busy={busy}>
        {tab === 'Overview' && <>
          <Heading section="Staff workspace" title={day.format(new Date())}><p>{zone}</p></Heading>
          {feedback}
          <dl className="stats">
            <div><dt>Registered people</dt><dd>{people.length}</dd></div>
            <div><dt>Worship services</dt><dd>{services.length}</dd></div>
            <div><dt>Confirmed check-ins</dt><dd>{present}</dd></div>
          </dl>
          <div className="overview">
            <article className="panel"><h2>{opened ? 'Open service' : 'Worship services'}</h2>
              {opened ? <><p className="service-name">{opened.name}</p><p>Check-in closes {dateTime.format(opened.closes_at)}</p>
                <div className="actions"><button className="primary" onClick={() => navigate('Attendance', opened.id)}>Go to check-in</button>
                  <button disabled={busy} onClick={() => openKiosk(opened.id)}>Open service kiosk</button></div></>
                : <><p>No service is open for check-in.</p><button className="primary" onClick={() => navigate('Services')}>View services</button></>}
            </article>
            <img className="sunrise" src="/welcome-scene.png" alt="" width="1200" height="700" />
          </div>
        </>}
        {tab === 'Services' && <>
          <Heading section="Worship" title="Services"><p>Service times use Asia/Manila.</p></Heading>
          {feedback}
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
                  onClick={async () => { if (await send({ action: 'open', serviceId: item.id })) navigate('Attendance', item.id); }}>Start check-in · 60 min</button>}
                {serviceState(item) === 'Open' && <button disabled={busy} onClick={() => openKiosk(item.id)}>Open service kiosk</button>}
                {item.state === 'Open' && <button disabled={busy} onClick={() => send({ action: 'close', serviceId: item.id })}>Close check-in</button>}
                <button disabled={busy} onClick={() => navigate('Attendance', item.id)}>View attendance</button>
              </div>
            </li>)}</ul>
          </section>
        </>}
        {tab === 'People' && <>
          <Heading section="Directory" title="Members and visitors" />
          {feedback}
          <section className="panel">
            <div className="panel-heading"><h2>People</h2><button className="primary" onClick={() => setRegistration(!registration)} aria-expanded={registration}>
              {registration ? 'Close registration' : 'Register a person'}
            </button></div>
            {registration && <form className="form registration" onSubmit={async (event) => {
              event.preventDefault();
              const values = new FormData(event.currentTarget);
              if (await send({ action: 'register', name: values.get('name'), code: values.get('code'), kind: values.get('kind'), agreed: values.has('agreed') })) setRegistration(false);
            }}>
              <label>Display name<input name="name" required maxLength={120} /></label>
              <label>Person code<input name="code" required maxLength={24} pattern="[A-Za-z0-9][A-Za-z0-9\-]{1,23}" /></label>
              <label>Profile type<select name="kind" aria-label="Profile type" defaultValue="Visitor"><option>Member</option><option>Visitor</option></select></label>
              <label className="checkbox"><input type="checkbox" name="agreed" required />The person agreed to register</label>
              <button className="primary" disabled={busy}>{busy ? 'Saving…' : 'Save profile'}</button>
            </form>}
            {card && <div className="panel"><h2>Web QR card</h2>
              <img className="card-image" src={card.image} width="220" height="220" alt="QR check-in card" />
              <p className="card-code">{card.code}</p>
              <button onClick={() => setCard(null)}>Close card</button>
            </div>}
            <label className="search">Search by name or code<input value={query} onChange={(event) => setQuery(event.target.value)} /></label>
            <ul className="rows">{peopleFiltered.map((person) => <li key={person.id}><strong>{person.name}</strong><span>{person.code}</span><span className="state">{person.kind}</span><button disabled={busy} onClick={() => send({ action: 'issueCard', personId: person.id })}>Issue QR card</button></li>)}</ul>
            {peopleFiltered.length === 0 && <p>{query ? 'No matching people.' : 'No people registered yet.'}</p>}
          </section>
        </>}
        {tab === 'Attendance' && <>
          <Heading section="Service register" title="Attendance" />
          {feedback}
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
              <div><strong>{record.name}</strong><small>{record.code} · {dateTime.format(record.recorded_at)}</small>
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
          </section> : <section className="panel"><p>No services are available.</p><button className="primary" onClick={() => navigate('Services')}>Schedule a service</button></section>}
        </>}
      </main>
    </div>
  </div>;
}
