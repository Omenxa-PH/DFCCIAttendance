'use client';

import { useEffect, useId, useRef } from 'react';

export function FormDialog({ title, dismiss, busy, error, children }) {
  const dialog = useRef(null);
  const titleId = useId();

  useEffect(() => {
    const element = dialog.current;
    element.showModal();
    return () => element.close();
  }, []);

  return <dialog ref={dialog} className="lead-dialog form-dialog" aria-labelledby={titleId}
    onCancel={(event) => {
      event.preventDefault();
      if (!busy) dismiss();
    }}>
    <header className="lead-dialog-head">
      <h2 id={titleId}>{title}</h2>
      <button type="button" disabled={busy} onClick={dismiss}>Close</button>
    </header>
    <div className="form-dialog-body">
      {error && <p className="notice error" role="alert">{error}</p>}
      {children}
    </div>
  </dialog>;
}
