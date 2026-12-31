'use client';

import { useEffect, useRef, useState } from 'react';
import { SearchPage } from './search-page.jsx';
import { canAdvance, graduated, leadFilters, leadLabel, leadLevels, leadStatuses, levelLabel,
  matchesLead, moveLead, normalizeLead, progress, setLeadEnrollment, setLeadItem } from '../../lib/lead.mjs';

const date = () => new Date().toLocaleDateString('en-CA', { timeZone: 'Asia/Manila' });

function Progress({ lead, level }) {
  const { completed, total } = progress(lead, level);
  const label = level ? 'LEAD ' + level : 'Overall LEAD';
  return <div className="lead-progress">
    <progress aria-label={label + ' progress'} value={completed} max={total} />
    <small>{completed} / {total} complete</small>
  </div>;
}

function Track({ member, initial, onClose, save, busy }) {
  const dialog = useRef(null);
  const [lead, setLead] = useState(initial);
  const [back, setBack] = useState(Math.max(initial.leadLevel - 1, 1));
  const [saved, setSaved] = useState(initial);
  const [additionalItem, setAdditionalItem] = useState('');
  const [saveError, setSaveError] = useState(false);
  const dirty = lead !== saved;
  const engaged = lead.leadEnrolled;
  const extraItems = Object.entries(lead.leadItems).filter(([key]) =>
    !leadLevels.some(({ items }) => items.some(([itemKey]) => key === itemKey)));

  useEffect(() => { dialog.current.showModal(); }, []);

  function close() {
    if (!busy && (!dirty || window.confirm('Discard unsaved LEAD changes?'))) onClose();
  }

  function advance() {
    const level = lead.leadLevel + 1;
    if (canAdvance(lead) && window.confirm('Move to ' + levelLabel(level) + '?')) {
      setBack(level - 1);
      setLead(moveLead(lead, level, date()));
    }
  }

  function goBack(level) {
    if (window.confirm('Move back to ' + levelLabel(level) + '? Higher-level items and their completion dates will be reset.')) {
      setLead(moveLead(lead, level, date()));
      setBack(Math.max(level - 1, 1));
    }
  }

  function changeItem(key, status, level) {
    if (status === 'Completed' && lead.leadItems[key] !== 'Completed' && level > 1) {
      const previous = progress(lead, level - 1);
      if (previous.completed !== previous.total && !window.confirm('The previous level is incomplete. Mark this item complete anyway?')) return;
    }
    setLead(setLeadItem(lead, key, status, date()));
  }

  return <dialog ref={dialog} className="lead-dialog" aria-labelledby="lead-track-title"
    onCancel={(event) => { event.preventDefault(); close(); }}>
    <header className="lead-dialog-head">
      <div><h2 id="lead-track-title">{member.name}</h2><p>{leadLabel(lead)}</p></div>
      <button onClick={close} disabled={busy}>Close tracker</button>
    </header>
    {engaged ? <>
      <Progress lead={lead} />
      {lead.leadEnrolledDate && <p>Enrolled on {lead.leadEnrolledDate}</p>}
      {leadLevels.map(({ level, name, purpose, items }) => <section className="lead-level" key={level}>
        <h3>LEAD {level} · {name}</h3>
        <p>{purpose} · {level === lead.leadLevel ? 'Current level' : level < lead.leadLevel ? 'Passed level' : 'Upcoming level'}</p>
        <Progress lead={lead} level={level} />
        {items.map(([key, label]) => <fieldset key={key} className="lead-item" disabled={busy}>
          <legend>{label}{lead.leadDates[key] && lead.leadItems[key] === 'Completed' ? ' · ' + lead.leadDates[key] : ''}</legend>
          {leadStatuses.map((status) => <label key={status}><input type="radio" name={key}
            checked={lead.leadItems[key] === status} onChange={() => changeItem(key, status, level)} />{status}</label>)}
        </fieldset>)}
      </section>)}
      {extraItems.length > 0 && <section className="lead-level"><h3>Additional tracked items</h3>
        <SearchPage label="Search tracked items" pageSize={6} items={extraItems}
          searchText={([key,status]) => key + ' ' + status}>
          {(rows) => rows.map(([key, status]) =>
            <label key={key}>{key}<select value={status} disabled={busy} onChange={(event) => changeItem(key, event.target.value, 0)}>
              {[...new Set([...leadStatuses, status])].map((option) => <option key={option}>{option}</option>)}
            </select></label>)}
        </SearchPage>
      </section>}
      <div className="lead-add-item"><label>Add a progress item<input value={additionalItem} maxLength={90}
        onChange={(event) => setAdditionalItem(event.target.value)} /></label>
        <button disabled={busy || !additionalItem.trim() || Object.hasOwn(lead.leadItems, additionalItem.trim())} onClick={() => {
          setLead({ ...lead, leadItems:{ ...lead.leadItems, [additionalItem.trim()]: 'Not Started' } });
          setAdditionalItem('');
        }}>Add item</button>
      </div>
      {lead.leadLevel > 1 && <section className="lead-level">
        <h3>Move back</h3><p>Higher levels reset. Levels below the destination stay completed.</p>
        <div className="actions">
          <button disabled={busy} onClick={() => goBack(lead.leadLevel - 1)}>Move to previous level</button>
          <label>Earlier level<select value={back} onChange={(event) => setBack(Number(event.target.value))}>
            {leadLevels.filter(({ level }) => level < lead.leadLevel).map(({ level }) => <option value={level} key={level}>{levelLabel(level)}</option>)}
          </select></label>
          <button disabled={busy} onClick={() => goBack(back)}>Move back</button>
        </div>
      </section>}
      <div className="lead-enrollment-action"><button disabled={busy} onClick={() => {
        if (window.confirm('Remove from LEAD? Saved item progress is kept for re-enrollment.')) setLead(setLeadEnrollment(lead, false, date()));
      }}>Remove from LEAD</button></div>
    </> : <p><button disabled={busy} onClick={() => setLead(setLeadEnrollment(lead, true, date()))}>Enroll in LEAD</button></p>}
    {lead.leadHistory.length > 0 && <section className="lead-level"><h3>Progress history</h3>
      <SearchPage items={lead.leadHistory.filter(Boolean)} label="Search progress history" pageSize={6}
        searchText={(entry) => [entry.from,entry.to,entry.date].join(' ')}>
      {(rows,start) => <ol start={start+1}>{rows.map((entry, index) => <li key={index}>
        {String(entry.from ?? '')} → {String(entry.to ?? '')} · {String(entry.date ?? '')}
      </li>)}</ol>}
      </SearchPage></section>}
    <footer className="lead-dialog-foot">
      {engaged && lead.leadLevel < graduated && <button disabled={busy || !canAdvance(lead)} onClick={advance}>Move to Next Level</button>}
      <button className="primary" disabled={busy || !dirty} onClick={async () => {
        setSaveError(false);
        if (await save(member, lead)) setSaved(lead);
        else setSaveError(true);
      }}>{busy ? 'Saving…' : 'Save LEAD Progress'}</button>
      <small role="status">{saveError ? 'Save failed. Progress is still unsaved.' : dirty ? 'Unsaved changes' : 'Progress is up to date'}</small>
    </footer>
  </dialog>;
}

export function LeadPanel({ members, commit, busy }) {
  const [filter, setFilter] = useState('enrolled');
  const [tracking, setTracking] = useState(null);
  const roster = members.map((member) => ({ member, lead: normalizeLead(member) }));
  const visible = roster.filter(({ lead }) => matchesLead(lead, filter));
  const save = (member, lead) => commit({ ...member, ...lead, lead: leadLabel(lead) });
  return <section className="lead-workspace">
    <div className="lead-filters" aria-label="LEAD filters">{leadFilters.map(([key, label]) =>
      <button key={key} aria-pressed={filter === key} onClick={() => setFilter(key)}>
        <span>{label}</span><strong>{roster.filter(({ lead }) => matchesLead(lead, key)).length}</strong>
      </button>)}</div>
    <details className="panel"><summary>LEAD Structure</summary><div className="office-grid">
      {leadLevels.map(({ level, name, purpose, items }) => <section key={level} className="lead-level">
        <h3>LEAD {level} · {name}</h3><p>{purpose}</p><ul>{items.map(([key, label]) => <li key={key}>{label}</li>)}</ul>
      </section>)}
    </div></details>
    <SearchPage key={filter} items={visible} label="Search LEAD members" pageSize={5}
      empty="No members in this filter. Use Not Enrolled to find people to enroll."
      searchText={({ member }) => [member.name,member.status].join(' ')}>
    {(rows) => rows.map(({ member, lead }) => <article className="panel lead-card" key={member.id}>
      <div className="panel-heading"><div><h2>{member.name}</h2><small>{member.status || 'No role'}</small></div><span className="state">{leadLabel(lead)}</span></div>
      {lead.leadEnrolled && <>
        <div className="actions">{leadLevels.map(({ level }) => {
          const { completed, total } = progress(lead, level);
          return <span className="state" key={level}>L{level} {completed}/{total}</span>;
        })}</div>
        <Progress lead={lead} level={lead.leadLevel < graduated ? lead.leadLevel : undefined} />
        {lead.leadLevel < graduated && <ul className="lead-item-summary">
          {leadLevels[lead.leadLevel - 1].items.map(([key, label]) =>
            <li key={key}><strong>{label}</strong> · {lead.leadItems[key]}</li>)}
        </ul>}
      </>}
      <div className="actions"><button onClick={() => setTracking(member.id)} disabled={busy}>Track</button>
        {!lead.leadEnrolled && <button className="primary" disabled={busy} onClick={() =>
          save(member, setLeadEnrollment(lead, true, date()))}>Enroll in LEAD</button>}
        {lead.leadEnrolled && lead.leadLevel < graduated && <button disabled={busy || !canAdvance(lead)} onClick={() => {
          const next = lead.leadLevel + 1;
          if (window.confirm('Move to ' + levelLabel(next) + '?')) save(member, moveLead(lead, next, date()));
        }}>Move to Next Level</button>}
      </div>
    </article>)}
    </SearchPage>
    {tracking && roster.filter(({ member }) => member.id === tracking).map(({ member, lead }) =>
      <Track key={member.id} member={member} initial={lead} busy={busy} onClose={() => setTracking(null)} save={save} />)}
  </section>;
}
