'use client';

import { useEffect, useState } from 'react';

function Brand() {
  return <header className="masthead"><div className="brand">
    <img src="/dfcci-logo.jpg" alt="" width="56" height="56" />
    <strong>DFCCI</strong>
  </div><span className="scope">Private web preview</span></header>;
}

function Heading({ section, title, children }) {
  return <header className="heading">
    <p className="marker">{section}</p><h1>{title}</h1>{children}
  </header>;
}

function authentication(state, busy, submit, recovery, openRecovery, username, emailToken) {
  const wording = state.configured ? 'Staff sign-in' : 'Set up this web workspace';
  return <main className="signin" id="workspace">
    <div>
      <Heading section="Church attendance" title={wording}>
        <a href="/kiosk">Open public kiosk</a>
        {!state.configured && <p>Use synthetic profiles and services for this preview.</p>}
      </Heading>
      {recovery ? <RecoveryForm key={emailToken ? "email-link" : "recovery"} busy={busy} submit={submit} back={openRecovery} emailEnabled={state.emailRecoveryEnabled} emailToken={emailToken} /> :
      <form className="panel form" onSubmit={(event) => {
        event.preventDefault();
        const values = new FormData(event.currentTarget);
        submit({ action: state.configured ? 'login' : 'setup', username: values.get('username'), passphrase: values.get('passphrase') });
        event.currentTarget.elements.passphrase.value = '';
      }}>
        <label>Username<input name="username" defaultValue={username} autoComplete="username" required maxLength={64} /></label>
        <label>Passphrase<input name="passphrase" type="password" required minLength={state.configured ? undefined : 8} maxLength={256}
          autoComplete={state.configured ? 'current-password' : 'new-password'} /></label>
        <button className="primary" disabled={busy}>{busy ? 'Working…' : state.configured ? 'Sign in' : 'Create administrator'}</button>
        {state.configured && <button type="button" onClick={openRecovery}>Forgot username or passphrase?</button>}
      </form>}
    </div>
    <img className="church-visual" src="/dfcci-church.jpg" alt="Front of the DFCCI church" width="476" height="360" />
  </main>;
}

function RecoveryForm({ busy, submit, back, emailEnabled, emailToken }) {
  const [useEmail, setUseEmail] = useState(Boolean(emailEnabled && !emailToken));
  const [reset, setReset] = useState(true);
  const [mismatch, setMismatch] = useState(false);
  return <form className="panel form" onSubmit={(event) => {
    event.preventDefault();
    const values = new FormData(event.currentTarget);
    if (useEmail) {
      submit({ action:'requestRecoveryEmail', email:values.get('email') });
      return;
    }
    const newPassphrase = reset ? values.get('passphrase') : undefined;
    if (reset && newPassphrase !== values.get('confirmation')) {
      setMismatch(true);
      return;
    }
    setMismatch(false);
    submit({ action:'recoverStaff', code:emailToken || values.get('code'), newPassphrase });
  }}>
    <h2>Recover staff access</h2>
    {useEmail ? <>
      <p>Enter the recovery email address configured for this workspace.</p>
      <label>Recovery email<input name="email" type="email" autoComplete="email" maxLength={254} required /></label>
      <button className="primary" disabled={busy}>{busy ? 'Working…' : 'Send recovery link'}</button>
      <button type="button" disabled={busy} onClick={() => setUseEmail(false)}>Use a recovery code</button>
    </> : <>
    <p>{emailToken ? 'Choose what you want to recover. This link works once.' :
      'Enter your saved recovery code. If you do not have one, contact the system administrator.'}</p>
    <label>Recovery task<select value={reset ? 'reset' : 'username'} onChange={(event) => {
      setReset(event.target.value === 'reset');
      setMismatch(false);
    }}>
      <option value="reset">Reset passphrase and show username</option>
      <option value="username">Show username only</option>
    </select></label>
    {!emailToken && <label>Recovery code<input name="code" type="password" autoComplete="off" required maxLength={50} /></label>}
    {reset && <>
      <label>New passphrase<input name="passphrase" type="password" autoComplete="new-password" required minLength={8} maxLength={256} /></label>
      <label>Confirm new passphrase<input name="confirmation" type="password" autoComplete="new-password" required minLength={8} maxLength={256} /></label>
    </>}
    {mismatch && <p role="alert">The new passphrases do not match.</p>}
    {!emailToken && <p>Using this code consumes it. After signing in, generate a new code for next time.</p>}
    <button className="primary" disabled={busy}>{busy ? 'Working…' : 'Recover staff access'}</button>
    {emailEnabled && !emailToken && <button type="button" disabled={busy} onClick={() => setUseEmail(true)}>Send an email instead</button>}
    </>}
    <button type="button" disabled={busy} onClick={back}>Back to sign-in</button>
  </form>;
}

export default function StaffSignIn() {
  const [data, setData] = useState(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [recovery, setRecovery] = useState(false);
  const [username, setUsername] = useState('');
  const [notice, setNotice] = useState('');
  const [emailToken, setEmailToken] = useState('');

  useEffect(() => {
    const controller = new AbortController();
    function readEmailLink() {
      const token = new URLSearchParams(window.location.hash.slice(1)).get('recovery');
      if (!/^dfcci-email-[A-Za-z0-9_-]{32}$/.test(token ?? '')) return false;
      setEmailToken(token);
      setRecovery(true);
      setError('');
      setNotice('');
      window.history.replaceState(window.history.state, '', window.location.pathname + window.location.search);
      return true;
    }
    const hasEmailToken = readEmailLink();
    window.addEventListener('hashchange', readEmailLink);
    fetch('/api/attendance', { signal:controller.signal, cache:'no-store' })
      .then(async (response) => {
        if (!response.ok) throw new Error('Staff sign-in is unavailable.');
        const result = await response.json();
        if (result.authenticated && !hasEmailToken) window.location.replace('/');
        else setData(result);
      })
      .catch((cause) => { if (cause.name !== 'AbortError') setError(cause.message); });
    return () => {
      controller.abort();
      window.removeEventListener('hashchange', readEmailLink);
    };
  }, []);

  async function signIn(payload) {
    setBusy(true);
    setError('');
    try {
      const response = await fetch('/api/attendance', {
        method:'POST', headers:{ 'Content-Type':'application/json' }, body:JSON.stringify(payload),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      if (payload.action === 'requestRecoveryEmail') {
        setNotice(result.message);
        return;
      }
      if (payload.action === 'recoverStaff') {
        setEmailToken('');
        setUsername(result.username);
        setNotice(payload.newPassphrase === undefined
          ? 'Username recovered. Sign in with your current passphrase.'
          : 'Passphrase reset. Sign in with your new passphrase.');
        setRecovery(false);
        return;
      }
      window.location.replace('/');
    } catch (cause) {
      setError(cause.message);
    } finally {
      setBusy(false);
    }
  }

  return <div className="shell"><Brand />
    {error && <p className="notice error" role="alert">{error}</p>}
    {notice && <p className="notice" role="status">{notice}</p>}
    {data ? authentication(data,busy,signIn,recovery,() => {
      setError('');
      setNotice('');
      setRecovery(!recovery);
      setEmailToken('');
    },username,emailToken) : !error && <p role="status">Opening staff sign-in…</p>}
  </div>;
}
