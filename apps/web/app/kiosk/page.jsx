'use client';

import { ChurchBrand } from '../church-brand.jsx';
import { useEffect, useRef, useState } from 'react';

import { FormDialog } from '../form-dialog.jsx';

const endpoint = '/api/attendance';
const serviceDate = new Intl.DateTimeFormat('en-PH', {
  timeZone: 'Asia/Manila', dateStyle: 'long', timeStyle: 'short',
});

async function request(action, fields = {}) {
  const response = await fetch(action ? endpoint : endpoint + '?kiosk=1', action ? {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ action, ...fields }),
  } : { cache: 'no-store' });
  const data = await response.json();
  if (!response.ok) throw new Error(data.error ?? 'Check-in is unavailable.');
  return data;
}

export default function Kiosk() {
  const [service, setService] = useState(undefined);
  const [step, setStep] = useState('welcome');
  const [token, setToken] = useState('');
  const [query, setQuery] = useState('');
  const [matches, setMatches] = useState([]);
  const [searchPage, setSearchPage] = useState(0);
  const [hasMore, setHasMore] = useState(false);
  const [searchComplete, setSearchComplete] = useState(false);
  const [selection, setSelection] = useState(null);
  const [card, setCard] = useState(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const [receipt, setReceipt] = useState(null);
  const [confirmation, setConfirmation] = useState(null);
  const [error, setError] = useState('');
  const video = useRef(null);
  const lastService = useRef(null);
  const interaction = useRef(0);

  function reset() {
    interaction.current += 1;
    setStep('welcome');
    setToken('');
    setQuery('');
    setMatches([]);
    setSearchPage(0);
    setHasMore(false);
    setSearchComplete(false);
    setSelection(null);
    setCard(null);
    setMessage('');
    setReceipt(null);
    setConfirmation(null);
    setError('');
  }

  useEffect(() => {
    let disposed = false;
    async function refresh() {
      try {
        const data = await request();
        if (disposed) return;
        if (lastService.current !== data.service?.id) {
          lastService.current = data.service?.id;
          reset();
        }
        setService(data.service);
      } catch {
        if (!disposed) {
          setService(null);
          reset();
          setError('Check-in is unavailable. Ask a volunteer for help.');
        }
      }
    }
    refresh();
    const interval = setInterval(refresh, 5000);
    const hidden = () => { if (document.hidden) reset(); };
    document.addEventListener('visibilitychange', hidden);
    return () => {
      disposed = true;
      clearInterval(interval);
      document.removeEventListener('visibilitychange', hidden);
    };
  }, []);

  useEffect(() => {
    if (step === 'welcome' && !message) return;
    const timer = setTimeout(reset, step === 'welcome' ? 12_000 : 60_000);
    return () => clearTimeout(timer);
  }, [step, message]);

  useEffect(() => {
    if (step !== 'search' || !service || Array.from(query.trim()).length < 3) return;
    let active = true;
    const timer = setTimeout(async () => {
      try {
        const result = await request('kiosk.suggest', { serviceId: service.id, query: query.trim(), page: searchPage });
        if (active) {
          setMatches(result.suggestions);
          setHasMore(result.hasMore);
          setSearchComplete(true);
        }
      } catch {
        if (active) setMatches([]);
      }
    }, 220);
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, [step, service?.id, query, searchPage]);

  useEffect(() => {
    if (!service || (step !== 'confirm' && step !== 'confirmSearch')) return;
    let active = true;
    const fields = step === 'confirm' ? { token } : { query: query.trim(), selection: selection?.key };
    request('kiosk.preview', { serviceId: service.id, ...fields })
      .then(({ profile }) => { if (active) setConfirmation(profile); })
      .catch((cause) => { if (active) setError(cause.message); });
    return () => { active = false; };
  }, [step, service?.id, token, query, selection]);

  useEffect(() => {
    if (step !== 'camera' || !service || !video.current) return;
    let active = true;
    let controls;
    const preview = video.current;
    function stop() {
      controls?.stop();
      preview.srcObject?.getTracks?.().forEach((track) => track.stop());
      preview.srcObject = null;
    }
    async function scan() {
      try {
        const { BrowserQRCodeReader } = await import('@zxing/browser');
        if (!active) return;
        controls = await new BrowserQRCodeReader().decodeFromConstraints(
          { video: { facingMode: { ideal: 'environment' } }, audio: false },
          preview,
          (result, _, scanner) => {
            if (!active || !result) return;
            active = false;
            scanner.stop();
            setToken(result.getText());
            setStep('confirm');
          },
        );
        if (!active) stop();
      } catch {
        if (active) {
          setError('The camera isn’t available. Enter the card code or ask a volunteer.');
          setStep('card');
        }
      }
    }
    scan();
    return () => { active = false; stop(); };
  }, [step, service?.id]);

  async function perform(action, fields) {
    if (busy) return;
    const current = interaction.current;
    setBusy(true);
    setError('');
    try {
      const result = await request(action, fields);
      if (action === 'kiosk.staffSignIn') {
        window.location.assign('/');
        return;
      }
      if (current !== interaction.current) return;
      if (action === 'kiosk.find') {
        setStep('confirmSearch');
        return;
      }
      reset();
      if (result.card) {
        setCard(result.card);
        setStep('registered');
      }
      setReceipt(result.receipt ?? null);
      setMessage(result.message);
    } catch (cause) {
      if (current === interaction.current) setError(cause.message);
    } finally {
      setBusy(false);
    }
  }

  const canCheckIn = Boolean(service);
  const registering = step === 'register' && canCheckIn;
  const registered = step === 'registered' && Boolean(card);
  const registrationOpen = registering || registered;
  return <div className="shell">
    <header className="masthead">
      <ChurchBrand />
      <button onClick={() => perform('kiosk.staffSignIn')} disabled={busy}>Staff sign-in</button>
    </header>
    <main className="public-kiosk" aria-busy={busy}>
      <div className="kiosk-hero">
        <header className="heading">
          <p className="marker">{service?.name ?? 'Church check-in'}</p>
          <h1>Welcome to <em>DFCCI</em></h1>
          {service && <p className="kiosk-time">{serviceDate.format(service.starts_at)} · Asia/Manila</p>}
          {service === null && <p>No service is open for kiosk check-in.</p>}
          {service === undefined && <p role="status">Checking for an open service…</p>}
        </header>
        <img className="church-visual" src="/dfcci-church.jpg" alt="Front of the DFCCI church" width="476" height="360" />
      </div>

      {error && !registrationOpen && <p className="notice error" role="alert">{error}</p>}
      {message && !registrationOpen && !receipt && <p className="notice" role="status">{message}{!card && <> <button onClick={reset}>Done</button></>}</p>}

      {receipt && <section className="panel kiosk-task" aria-label="Check-in receipt">
        <h2 role="status">{message}</h2>
        <div className="member-photo-field">
          {receipt.photo && <img src={receipt.photo} width="96" height="96" alt="Member profile photo" />}
          <div>
            <strong>{receipt.name}</strong>
            <p>{receipt.kind} · {receipt.serviceName}</p>
            <time dateTime={new Date(receipt.recordedAt).toISOString()}>{serviceDate.format(receipt.recordedAt)}</time>
          </div>
        </div>
        <div className="actions"><button type="button" className="primary" onClick={reset}>Done</button></div>
      </section>}

      {(step === 'welcome' || registrationOpen) && canCheckIn && !receipt && <>
        <h2>How would you like to <em>check in?</em></h2>
        <div className="kiosk-choices">
          <button className="kiosk-choice" onClick={() => { reset(); setStep('card'); }} disabled={busy}>
            <span className="choice-icon qr-icon" aria-hidden="true">▦</span>
            <span><strong>Scan QR code</strong><small>Use a card or phone</small></span>
            <span className="choice-arrow" aria-hidden="true">›</span>
          </button>
          <button className="kiosk-choice" onClick={() => { reset(); setStep('search'); }} disabled={busy}>
            <span className="choice-icon help-icon" aria-hidden="true">✋</span>
            <span><strong>Find my name</strong><small>Check in by name or code</small></span>
            <span className="choice-arrow" aria-hidden="true">›</span>
          </button>
        </div>
        <button className="kiosk-register" aria-haspopup="dialog" disabled={busy} onClick={() => { reset(); setStep('register'); }}>Register as a member or visitor</button>
      </>}

      {step === 'search' && service && <section className="panel kiosk-task"><h2>Find my name</h2>
        <form className="form" onSubmit={(event) => {
          event.preventDefault();
          perform('kiosk.find', { serviceId: service.id, query: query.trim() });
        }}>
          <label>Full name or person code<input value={query} onChange={(event) => {
            setMatches([]);
            setSearchPage(0);
            setHasMore(false);
            setSearchComplete(false);
            setSelection(null);
            setQuery(event.target.value);
          }}
            autoComplete="off" maxLength={120} required /></label>
          {matches.length > 0 && <ul className="suggestions" aria-label="Name suggestions">
            {matches.map((match, index) => <li key={match.key ?? index}>
              <button type="button" disabled={busy || !searchComplete || !match.key} onClick={() => {
                setSelection(match);
                setStep('confirmSearch');
              }}>{match.label}{!match.key && ' · Use QR or ask a volunteer'}<span aria-hidden="true">›</span></button>
            </li>)}
          </ul>}
          {searchComplete && matches.length === 0 && <p role="status">No matching names.</p>}
          {(hasMore || searchPage > 0) && <div className="actions" aria-label="Name search pages">
            <button type="button" disabled={busy || !searchComplete || searchPage === 0} onClick={() => {
              setSearchComplete(false);
              setSearchPage(searchPage - 1);
            }}>Previous</button>
            <span aria-live="polite">Page {searchPage + 1}</span>
            <button type="button" disabled={busy || !searchComplete || !hasMore} onClick={() => {
              setSearchComplete(false);
              setSearchPage(searchPage + 1);
            }}>Next</button>
          </div>}
          <div className="actions"><button className="primary" disabled={busy}>{busy ? 'Searching…' : 'Find my check-in'}</button>
            <button type="button" disabled={busy} onClick={reset}>Cancel</button></div>
        </form>
      </section>}

      {step === 'card' && <section className="panel kiosk-task"><h2>Scan a web QR card</h2>
        <p>The camera reads the card after you choose to open it.</p>
        <div className="actions"><button className="primary" onClick={() => { setError(''); setStep('camera'); }}>Open camera</button>
          <button onClick={reset}>Cancel</button></div>
        <form className="form" onSubmit={(event) => { event.preventDefault(); setError(''); setStep('confirm'); }}>
          <label>Card code<input value={token} onChange={(event) => setToken(event.target.value.trim())}
            required maxLength={64} autoComplete="off" /></label>
          <button>Continue with card code</button>
        </form>
      </section>}

      {step === 'camera' && <section className="panel kiosk-task"><h2>Hold your QR card in view</h2>
        <video ref={video} autoPlay muted playsInline aria-label="QR camera preview" />
        <div className="actions"><button onClick={() => setStep('card')}>Enter card code</button><button onClick={reset}>Cancel</button></div>
      </section>}

      {(step === 'confirm' || step === 'confirmSearch') && service && <section className="panel kiosk-task">
        <h2>Confirm check-in</h2>
        {confirmation ? <div className="member-photo-field">
          {confirmation.photo && <img src={confirmation.photo} width="96" height="96" alt="Member profile photo" />}
          <strong>{confirmation.name}</strong>
        </div> : !error && <p role="status">Loading profile…</p>}
        <p>{service.name}</p>
        <div className="actions">
          <button className="primary" disabled={busy || !confirmation} onClick={() => {
            if (step === 'confirm') perform('kiosk.checkIn', { serviceId: service.id, token });
            else perform('kiosk.searchCheckIn', { serviceId: service.id, query: query.trim(), selection: selection?.key });
          }}>{busy ? 'Saving…' : 'Confirm check-in'}</button>
          <button disabled={busy} onClick={reset}>Cancel</button>
        </div>
      </section>}

      {registrationOpen && <FormDialog title={registered ? 'Your QR check-in card' : 'Register as a member or visitor'}
        dismiss={reset} busy={busy} error={error}>
        {registering && <form className="form" onSubmit={(event) => {
          event.preventDefault();
          const fields = new FormData(event.currentTarget);
          perform('kiosk.register', { serviceId: service.id, name: fields.get('name'), code: fields.get('code'), kind: fields.get('kind'), agreed: fields.has('agreed') });
        }}>
          <label>Display name<input name="name" required maxLength={120} /></label>
          <label>Person code<input name="code" required maxLength={24} /></label>
          <label>Profile type<select name="kind" aria-label="Profile type" defaultValue="Visitor"><option>Visitor</option><option>Member</option></select></label>
          <label className="checkbox"><input name="agreed" type="checkbox" required />I agree to register and check in for {service.name}</label>
          <div className="actions"><button className="primary" disabled={busy}>{busy ? 'Saving…' : 'Register and check in'}</button>
            <button type="button" disabled={busy} onClick={reset}>Cancel</button></div>
        </form>}
        {registered && <>
          {message && <p className="notice" role="status">{message}</p>}
          <img className="card-image" src={card.image} width="220" height="220" alt="Your web QR check-in card" />
          <p className="card-code">{card.code}</p>
          <div className="actions">
            <a className="button-link" href={card.image} download="dfcci-qr-card.png">Download QR card</a>
            <button className="primary" onClick={reset}>Done</button>
          </div>
        </>}
      </FormDialog>}
      <p className="kiosk-note">You’re welcome to attend without checking in.</p>
    </main>
  </div>;
}
