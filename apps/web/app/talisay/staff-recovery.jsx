'use client';

import { useRef, useState } from 'react';

export function StaffRecovery() {
  const dialog = useRef(null);
  const [busy, setBusy] = useState(false);
  const [details, setDetails] = useState(null);
  const [error, setError] = useState('');

  async function generate(event) {
    event.preventDefault();
    const form = event.currentTarget;
    const passphrase = new FormData(form).get('passphrase');
    form.reset();
    setBusy(true);
    setError('');
    try {
      const response = await fetch('/api/attendance', {
        method:'POST', headers:{ 'Content-Type':'application/json' },
        body:JSON.stringify({ action:'createRecoveryCode', passphrase }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      setDetails(result);
    } catch (cause) {
      setError(cause.message);
    } finally {
      setBusy(false);
    }
  }

  return <>
    <button onClick={() => dialog.current.showModal()}>Staff recovery</button>
    <dialog ref={dialog} className="staff-recovery panel" aria-labelledby="staff-recovery-title"
      onCancel={(event) => { if (busy) event.preventDefault(); }}
      onClose={() => { setDetails(null); setError(''); }}>
      <div className="panel-heading"><h2 id="staff-recovery-title">Staff recovery</h2>
        <button disabled={busy} onClick={() => dialog.current.close()}>Close</button>
      </div>
      {error && <p role="alert">{error}</p>}
      {details ? <>
        <p>Save this one-time code somewhere private. This is the only time it will be shown.</p>
        <dl><dt>Staff username</dt><dd>{details.username}</dd><dt>Recovery code</dt><dd><code>{details.code}</code></dd></dl>
      </> : <form className="form" onSubmit={generate}>
        <p>Generate a code to recover the staff username or reset the passphrase. Generating a code replaces any earlier recovery code.</p>
        <label>Current passphrase<input type="password" name="passphrase" autoComplete="current-password"
          maxLength={256} required /></label>
        <button className="primary" disabled={busy}>{busy ? 'Generating…' : 'Generate recovery code'}</button>
      </form>}
    </dialog>
  </>;
}
