'use client';

import { useEffect, useState } from 'react';

function Brand() {
  return <header className="masthead"><div className="brand">
    <img src="/door-mark.png" alt="" width="42" height="42" />
    <strong>DFCCI</strong>
  </div><span className="scope">Private web preview</span></header>;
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
        {!state.configured && <p>Use synthetic profiles and services for this preview.</p>}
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

export default function StaffSignIn() {
  const [data, setData] = useState(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    const controller = new AbortController();
    fetch('/api/attendance', { signal:controller.signal, cache:'no-store' })
      .then(async (response) => {
        if (!response.ok) throw new Error('Staff sign-in is unavailable.');
        const result = await response.json();
        if (result.authenticated) window.location.replace('/');
        else setData(result);
      })
      .catch((cause) => { if (cause.name !== 'AbortError') setError(cause.message); });
    return () => controller.abort();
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
      window.location.replace('/');
    } catch (cause) {
      setError(cause.message);
    } finally {
      setBusy(false);
    }
  }

  return <div className="shell"><Brand />
    {error && <p className="notice error" role="alert">{error}</p>}
    {data ? authentication(data,busy,signIn) : !error && <p role="status">Opening staff sign-in…</p>}
  </div>;
}
