'use client';

import { churchName } from '../../lib/church-name.mjs';
import { ChurchBrand } from '../church-brand.jsx';
import { useEffect, useState } from 'react';
import { FormDialog } from '../form-dialog.jsx';
import { SearchPage, SearchSelect } from './search-page.jsx';
import { AttendanceDashboard } from './attendance-dashboard.jsx';
import { AttendancePanel, ServicesPanel } from './service-panels.jsx';
import { StaffRecovery } from './staff-recovery.jsx';
import { LeadPanel } from './lead-panel.jsx';
import { memberAgeCategories, memberAgeCategory } from '../../lib/member-age.mjs';
import { matchesLead, normalizeLead } from '../../lib/lead.mjs';
import { isMemberPhoto, validateBackup } from '../../lib/talisay.mjs';

const tabs = ['Members', 'LEAD', 'Services', 'Attendance', 'Attendance dashboard', 'Giving', 'Monthly summary', 'Celebrations', 'Categories', 'Backup'];
const categoryNames = { groups: 'Member groups', statuses: 'Church roles', ministries: 'Ministries', offeringTypes: 'Offering categories' };
const today = () => new Date().toLocaleDateString('en-CA', { timeZone: 'Asia/Manila' });
const money = new Intl.NumberFormat('en-PH', { style: 'currency', currency: 'PHP' });
const id = () => crypto.randomUUID();
const replace = (rows, row) => rows.some((item) => item.id === row.id)
  ? rows.map((item) => item.id === row.id ? row : item)
  : [...rows, row];

function submit(callback) {
  return (event) => {
    event.preventDefault();
    callback(new FormData(event.currentTarget));
  };
}

function Submit({ busy, children }) {
  return <button className="primary" disabled={busy}>{busy ? 'Saving…' : children}</button>;
}

function MemberPicker({ members, name = 'memberId', value = '', required = false }) {
  return <SearchSelect label="Member" name={name} required={required} defaultValue={value}
    placeholder={required ? 'Choose a member' : 'Anonymous or unassigned'}
    items={members.map((member) => ({ value:member.id, label:member.name }))} />;
}

async function prepareMemberPhoto(file) {
  if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.type) || file.size > 10_000_000) {
    throw new Error('Choose a JPEG, PNG, or WebP photo under 10 MB.');
  }
  const bitmap = await createImageBitmap(file);
  try {
    const canvas = document.createElement('canvas');
    const context = canvas.getContext('2d', { alpha:false });
    for (const size of [160, 120, 80]) {
      const scale = Math.min(1, size / Math.max(bitmap.width, bitmap.height));
      canvas.width = Math.max(1, Math.round(bitmap.width * scale));
      canvas.height = Math.max(1, Math.round(bitmap.height * scale));
      context.fillStyle = '#fff';
      context.fillRect(0, 0, canvas.width, canvas.height);
      context.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
      const encoded = canvas.toDataURL('image/jpeg', 0.65);
      if (isMemberPhoto(encoded)) return encoded;
    }
    throw new Error('This photo could not be reduced to the profile size limit.');
  } finally {
    bitmap.close();
  }
}

function MemberForm({ row, cats, save, cancel, busy }) {
  const [photo, setPhoto] = useState(row?.profilePhoto);
  const [loadingPhoto, setLoadingPhoto] = useState(false);
  const [photoError, setPhotoError] = useState('');
  const names = {
    name:'Full name', phone:'Phone', address:'Address', gender:'Gender', spouseName:'Spouse name',
  };
  const dates = { birthday:'Birthday', anniversaryDate:'Anniversary', waterBaptismDate:'Water baptism' };
  const fields = { group:'groups', status:'statuses', ministry:'ministries' };
  return <form className="form office-form" onSubmit={submit((form) => {
    if (loadingPhoto) return;
    save({
      ...row, ...Object.fromEntries([...form].filter(([key]) => key !== 'kioskAgreement')),
      id: row?.id ?? id(), active: form.get('active') === 'yes', profilePhoto: photo,
    }, form.has('kioskAgreement'));
  })}>
    <div className="full member-photo-field">
      {photo && <img src={photo} width="80" height="80" alt="Profile photo preview" />}
      <label>Profile photo<input type="file" accept="image/jpeg,image/png,image/webp" disabled={busy || loadingPhoto}
        onChange={async (event) => {
          const file = event.currentTarget.files[0];
          event.currentTarget.value = '';
          if (!file) return;
          setLoadingPhoto(true);
          setPhotoError('');
          try {
            setPhoto(await prepareMemberPhoto(file));
          } catch (error) {
            setPhotoError(error instanceof DOMException ? 'The selected photo could not be opened.' : error.message);
          } finally {
            setLoadingPhoto(false);
          }
        }} /></label>
      {photo && <button type="button" disabled={busy || loadingPhoto} onClick={() => { setPhoto(undefined); setPhotoError(''); }}>Remove photo</button>}
      {photoError && <p role="alert" className="notice error">{photoError}</p>}
    </div>
    {Object.entries(names).map(([key, label]) => <label key={key}>{label}
      <input name={key} required={key === 'name'} maxLength={key === 'address' ? 240 : 120} defaultValue={row?.[key] ?? ''} />
    </label>)}
    {Object.entries(dates).map(([key, label]) => <label key={key}>{label}<input name={key} type="date" defaultValue={row?.[key] ?? ''} /></label>)}
    {Object.entries(fields).map(([key, category]) => <label key={key}>{categoryNames[category]}
      <input name={key} defaultValue={row?.[key] ?? ''} list={category} />
      <datalist id={category}>{cats[category].map((value) => <option key={value} value={value} />)}</datalist>
    </label>)}
    <label>Status<select name="active" defaultValue={row?.active === false ? 'no' : 'yes'}><option value="yes">Active</option><option value="no">Inactive</option></select></label>
    {!row && <label className="checkbox full"><input type="checkbox" name="kioskAgreement" /> The member agrees to kiosk registration</label>}
    <div className="actions full"><Submit busy={busy || loadingPhoto}>Save member</Submit><button type="button" disabled={busy} onClick={cancel}>Cancel</button></div>
  </form>;
}

export default function TalisayOffice() {
  const [state, setState] = useState(null);
  const [tab, setTab] = useState('Members');
  const [ageFilter, setAgeFilter] = useState('all');
  const [editing, setEditing] = useState(null);
  const [linking, setLinking] = useState(null);
  const [selectedService, setSelectedService] = useState(null);
  const [registerVisitor, setRegisterVisitor] = useState(false);
  const [card, setCard] = useState(null);
  const [month, setMonth] = useState('');
  const [period, setPeriod] = useState('month');
  const [celebrationKind, setCelebrationKind] = useState('birthday');
  const [celebrationWindow, setCelebrationWindow] = useState('all');
  const [file, setFile] = useState(null);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    const controller = new AbortController();
    fetch('/api/talisay', { cache: 'no-store', signal: controller.signal })
      .then(async (response) => {
        const result = await response.json();
        if (!response.ok) throw new Error(result.error);
        setState(result);
        setMonth(today().slice(0,7));
      })
      .catch((cause) => { if (cause.name !== 'AbortError') setError(cause.message); });
    return () => controller.abort();
  }, []);

  async function refreshAttendance() {
    setError('');
    try {
      const response = await fetch('/api/talisay', { cache:'no-store' });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      setState(result);
    } catch (cause) {
      setError(cause.message);
    }
  }

  async function save(backup, success = 'Saved.', link = null, registerMemberId) {
    if (busy) return;
    setBusy(true);
    setError('');
    setMessage('');
    try {
      const response = await fetch('/api/talisay', {
        method: 'PUT', headers: { 'Content-Type':'application/json' },
        body: JSON.stringify(link ?? { revision:state.revision, backup, registerMemberId }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      setState(result);
      setLinking(null);
      setEditing(null);
      setFile(null);
      setMessage(success);
      return true;
    } catch (cause) {
      setError(cause.message);
      return false;
    } finally {
      setBusy(false);
    }
  }

  async function attendanceAction(payload, showError = setError) {
    if (busy) return false;
    setBusy(true);
    setError('');
    setMessage('');
    try {
      const response = await fetch('/api/attendance', {
        method:'POST', headers:{ 'Content-Type':'application/json' }, body:JSON.stringify(payload),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      if (payload.action === 'logout') {
        window.location.assign('/staff');
        return true;
      }
      setState((previous) => ({ ...previous, kiosk:{
        ...previous.kiosk, people:result.people, services:result.services, attendance:result.attendance,
      } }));
      setMessage(result.message ?? '');
      if (result.card) setCard(result.card);
      return true;
    } catch (cause) {
      showError(cause.message);
      return false;
    } finally {
      setBusy(false);
    }
  }

  function choose(label) {
    setTab(label);
    setLinking(null);
    setRegisterVisitor(false);
    setCard(null);
    setEditing(null);
    setError('');
    setMessage('');
    if (['Attendance', 'Attendance dashboard', 'Monthly summary'].includes(label)) refreshAttendance();
  }

  async function previewFile(event) {
    const selected = event.target.files[0];
    event.target.value = '';
    if (!selected) return;
    setFile(null);
    setError('');
    try {
      if (selected.size > 2_000_000) throw new Error('Backup exceeds the review size limit.');
      const backup = JSON.parse(await selected.text());
      setFile({ backup, stats:validateBackup(backup) });
    } catch (cause) {
      setError(cause instanceof SyntaxError ? 'Choose a valid JSON backup.' : cause.message);
    }
  }

  function exportBackup() {
    const blob = new Blob([JSON.stringify({ ...state.backup, exportedAt:new Date().toISOString() }, null, 2)], { type:'application/json' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = 'dfcci-talisay-office-backup.json';
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 500);
  }

  if (!state) return <div className="shell">
    <header className="masthead"><ChurchBrand /></header>
    <main className="public-kiosk">
      <div className="kiosk-hero">
        <header className="heading">
          <h1>Church <em>office</em></h1>
          <p role={error ? 'alert' : 'status'}>{error || 'Opening workspace…'}</p>
          {error && <a className="button-link primary" href="/staff?office=1">Open staff sign-in</a>}
        </header>
        <img className="church-visual" src="/dfcci-church.jpg" alt="Front of the DFCCI church" width="476" height="360" />
      </div>
    </main>
  </div>;

  const office = state.backup;
  const members = [...office.members].sort((a,b) => a.name.localeCompare(b.name));
  const lookup = new Map(members.map((member) => [member.id, member]));
  const memberTotals = [
    ['Total', members.length],
    ['Active', members.filter((member) => member.active !== false).length],
    ['Male', members.filter((member) => String(member.gender ?? '').trim().toLowerCase() === 'male').length],
    ['Female', members.filter((member) => String(member.gender ?? '').trim().toLowerCase() === 'female').length],
    ['Graduated LEAD', members.filter((member) => matchesLead(normalizeLead(member), 'grad')).length],
  ];
  const selectedMonth = month || today().slice(0,7);
  const weekStart = new Date(today()+'T00:00:00Z');
  weekStart.setUTCDate(weekStart.getUTCDate() - (weekStart.getUTCDay() + 6) % 7);
  const start = weekStart.toISOString().slice(0,10);
  const periodFilter = (row) => period === 'week' ? row.date >= start && row.date <= today() : row.date.startsWith(selectedMonth);
  const { people, services, attendance, links } = state.kiosk;
  const linkByPerson = new Map(links.map((link) => [link.person_id, link.member_id]));
  const personByMember = new Map(links.map((link) => [link.member_id, link.person_id]));
  const linkedMembers = new Set(personByMember.keys());
  const standalonePeople = people.filter((person) => !linkByPerson.has(person.id));
  const directory = [...members.map((member) => ({ member })), ...standalonePeople.map((person) => ({ person }))];
  const directoryDate = today();
  const ageCounts = { all:directory.length };
  const filteredDirectory = directory.filter(({ member }) => {
    const category = memberAgeCategory(member?.birthday, directoryDate);
    ageCounts[category] = (ageCounts[category] ?? 0) + 1;
    return ageFilter === 'all' || ageFilter === category;
  });
  const linkedMember = (record) => lookup.get(linkByPerson.get(record.person_id));
  const displayName = (record) => linkedMember(record)?.name ?? record.name;
  const displayPhoto = (record) => linkedMember(record)?.profilePhoto;
  const attendanceByService = services.map((service) => ({
    ...service,
    date: new Date(service.starts_at).toLocaleDateString('en-CA', { timeZone: 'Asia/Manila' }),
    records: attendance.filter((record) => record.service_id === service.id && record.reason == null),
  }));
  const monthlyServices = attendanceByService.filter((service) => service.date.startsWith(selectedMonth) &&
    (service.state !== 'Scheduled' || service.records.length));
  const giving = office.giving.filter(periodFilter).sort((a,b) => b.date.localeCompare(a.date));
  const summary = {
    services: monthlyServices.length,
    visits: monthlyServices.reduce((total, service) => total + service.records.length, 0),
    giving: office.giving.filter((row) => row.date.startsWith(selectedMonth)).reduce((total, row) => total + row.amount, 0),
  };
  const celebrations = members.filter((member) => {
    const value = member[celebrationKind];
    if (!value) return false;
    if (celebrationWindow === 'all') return true;
    if (celebrationWindow === 'month') return value.slice(5,7) === today().slice(5,7);
    const base = new Date(today()+'T00:00:00Z');
    const next = new Date(base.getUTCFullYear()+value.slice(4)+'T00:00:00Z');
    if (next < base) next.setUTCFullYear(next.getUTCFullYear()+1);
    return (next - base) / 86_400_000 <= 30;
  }).sort((a,b) => a[celebrationKind].slice(5).localeCompare(b[celebrationKind].slice(5)));

  function saveRow(key, row) { return save({ ...office, [key]:replace(office[key], row) }); }
  function removeRow(key, row) {
    if (window.confirm('Remove this record from the review workspace?')) save({ ...office, [key]:office[key].filter((entry) => entry.id !== row.id) }, 'Record removed.');
  }

  const memberDialogOpen = tab === 'Members' && (editing || registerVisitor || linking);
  function dismissMemberDialog() {
    if (busy) return;
    setEditing(null);
    setRegisterVisitor(false);
    setLinking(null);
    setError('');
  }

  const memberForm = <MemberForm key={editing} row={lookup.get(editing)} cats={office.cats} busy={busy}
    save={(row, useKiosk) => save({ ...office, members:replace(office.members,row) },
      useKiosk ? 'Member saved and ready for kiosk check-in.' : 'Member saved.', null, useKiosk ? row.id : undefined)}
    cancel={dismissMemberDialog} />;

  const controls = <div className="inline-form">
    <label>Period<select aria-label="Period" value={period} onChange={(event) => setPeriod(event.target.value)}>
      <option value="month">Monthly</option><option value="week">This week</option>
    </select></label>
    {period === 'month' && <label>Month<input type="month" value={selectedMonth} onChange={(event) => setMonth(event.target.value)} /></label>}
  </div>;

  return <div className="shell office">
    <header className="masthead"><ChurchBrand />
      <div className="actions"><a className="button-link" href="/kiosk">Open kiosk</a><StaffRecovery /><button disabled={busy} onClick={() => attendanceAction({ action:'logout' })}>Sign out</button></div>
    </header>
    <div className="layout">
      <aside className="sidebar"><nav aria-label={churchName}>
        {tabs.map((label) => <button key={label} aria-current={tab === label ? 'page' : undefined} onClick={() => choose(label)}>{label}</button>)}
      </nav></aside>
      <main>
        <header className="heading"><p className="marker">Church office review</p><h1>{tab}</h1></header>
        {error && !memberDialogOpen && <p className="notice error" role="alert">{error}</p>}
        {message && <p className="notice" role="status">{message}</p>}
        {tab === 'Members' && <section className="panel">
          <div className="panel-heading"><h2>Members and visitors</h2><div className="actions">
            <button className="primary" onClick={() => { setError(''); setEditing('new'); }} aria-haspopup="dialog">Add member</button>
            <button onClick={() => { setError(''); setRegisterVisitor(true); }} aria-haspopup="dialog">Register visitor</button>
          </div></div>
          <dl className="member-totals" aria-label="Member totals">
            {memberTotals.map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value}</dd></div>)}
          </dl>
          <fieldset className="member-age-filter">
            <legend>Age category <span>(from birthday)</span></legend>
            <div className="actions">
              {[{ id:'all', label:'All Ages' }, ...memberAgeCategories].map(({ id, label }) =>
                <button key={id} type="button" aria-pressed={ageFilter === id} onClick={() => setAgeFilter(id)}>
                  {label} <span>{ageCounts[id] ?? 0}</span>
                </button>)}
            </div>
          </fieldset>
          {editing && <FormDialog title={editing === 'new' ? 'Add member' : 'Edit member'}
            dismiss={dismissMemberDialog} busy={busy} error={error}>
            {memberForm}
          </FormDialog>}
          {registerVisitor && <FormDialog title="Register visitor" dismiss={dismissMemberDialog} busy={busy} error={error}>
            <form className="form" onSubmit={async (event) => {
              event.preventDefault();
              const form = new FormData(event.currentTarget);
              if (await attendanceAction({ action:'register', kind:'Visitor', name:form.get('name'), code:form.get('code'), agreed:form.has('agreed') })) setRegisterVisitor(false);
            }}>
              <label>Display name<input name="name" maxLength={120} required /></label>
              <label>Person code<input name="code" maxLength={24} required /></label>
              <label className="checkbox"><input name="agreed" type="checkbox" required /> The visitor agreed to register</label>
              <Submit busy={busy}>Save visitor</Submit>
            </form>
          </FormDialog>}
          {card && <div className="panel"><h3>QR check-in card</h3>
            <img className="card-image" src={card.image} width="220" height="220" alt="QR check-in card" />
            <a className="button-link" href={card.image} download="dfcci-qr-card.png">Download QR card</a>
            <button onClick={() => setCard(null)}>Close card</button>
          </div>}
          {linking && <FormDialog title="Connect to kiosk" dismiss={dismissMemberDialog} busy={busy} error={error}>
            <form className="form" onSubmit={submit((form) => {
              const selected = form.get('person');
              save(null, 'Member connected to the kiosk.', { action:'link', memberId:linking, personId:selected === 'new' ? null : Number(selected) });
            })}>
              <SearchSelect label={`Connect ${lookup.get(linking)?.name}`} name="person" required
                placeholder="Choose a kiosk profile" items={[
                  ...people.filter((person) => !linkByPerson.has(person.id)).map((person) =>
                    ({ value:person.id, label:`${person.name} · ${person.code}` })),
                  { value:'new', label:'Create a kiosk profile' },
                ]} />
              <label className="checkbox"><input type="checkbox" required /> I confirm this member can use the selected kiosk profile.</label>
              <div className="actions"><Submit busy={busy}>Connect member</Submit><button type="button" disabled={busy} onClick={dismissMemberDialog}>Cancel</button></div>
            </form>
          </FormDialog>}
          <SearchPage key={ageFilter} items={filteredDirectory} label="Search members and visitors"
            empty={ageFilter === 'all' ? 'No members or visitors yet.' : 'No members or visitors in this age category.'}
            searchText={({ member, person }) => member
              ? `${member.name} ${member.group ?? ''} ${member.status ?? ''} ${member.active === false ? 'inactive' : 'active'}`
              : `${person.name} ${person.kind} ${person.code}`}>
            {(rows) => <ul className="rows">{rows.map(({ member, person }) => member ? <li key={member.id}>
            <div className="member-photo-field">
              {isMemberPhoto(member.profilePhoto) && <img src={member.profilePhoto} width="44" height="44" alt="" loading="lazy" />}
              <div><strong>{member.name}</strong><small>{member.group || 'Unassigned'} · {member.active === false ? 'Inactive' : 'Active'}</small></div></div>
            <div className="actions"><button aria-haspopup="dialog" onClick={() => { setError(''); setEditing(member.id); }}>Edit</button>
              {linkedMembers.has(member.id) ? <button disabled={busy} onClick={() => attendanceAction({ action:'issueCard',personId:personByMember.get(member.id) })}>Issue QR card</button> : member.active !== false &&
                <button aria-haspopup="dialog" onClick={() => { setError(''); setLinking(member.id); }}>Connect to kiosk</button>}
              <button disabled={busy} onClick={() => saveRow('members',{ ...member, active:member.active === false })}>{member.active === false ? 'Activate' : 'Set inactive'}</button>
              <button disabled={busy} onClick={() => {
                if (linkedMembers.has(member.id) || office.attend.some((row) => row.presentIds.includes(member.id)) || office.giving.some((row) => row.memberId === member.id)) {
                  setError('This member has history. Set the profile inactive to retain it.');
                  return;
                }
                removeRow('members',member);
              }}>Remove</button></div>
          </li> : <li key={'person-' + person.id}>
            <div><strong>{person.name}</strong><small>{person.kind} · {person.code}</small></div>
            <button disabled={busy} onClick={() => attendanceAction({ action:'issueCard',personId:person.id })}>Issue QR card</button>
          </li>)}</ul>}
          </SearchPage>
        </section>}
        {tab === 'LEAD' && <LeadPanel members={members} busy={busy} commit={(row) => saveRow('members',row)} />}
        {tab === 'Services' && <ServicesPanel services={services} attendance={attendance} busy={busy} send={attendanceAction}
          selectService={(serviceId) => { setSelectedService(serviceId); choose('Attendance'); }} />}
        {tab === 'Attendance dashboard' && <AttendanceDashboard services={services} attendance={attendance}
          month={selectedMonth} setMonth={setMonth} refresh={refreshAttendance} exportDisabled={Boolean(error)}
          displayName={displayName} displayPhoto={displayPhoto}
          onService={(serviceId) => { setSelectedService(serviceId); choose('Attendance'); }} />}
        {tab === 'Attendance' && <>
          <div className="actions"><button onClick={refreshAttendance}>Refresh check-ins</button></div>
          <AttendancePanel services={services} people={people} attendance={attendance} busy={busy}
            send={attendanceAction} selected={selectedService} setSelected={setSelectedService}
            openServices={() => choose('Services')} displayName={displayName} displayPhoto={displayPhoto} />
          {office.attend.length > 0 && <section className="panel"><details><summary>Imported attendance archive</summary>
            <SearchPage items={office.attend} label="Search archived attendance" searchText={(row) => row.service + ' ' + row.date}>
              {(rows) => <ul className="rows">{rows.map((row) => <li key={row.id}>{row.service} · {row.date} · {row.presentIds.length} present</li>)}</ul>}
            </SearchPage>
          </details></section>}
        </>}
        {tab === 'Giving' && <section className="panel">
          <div className="panel-heading"><h2>Giving records</h2><button className="primary" onClick={() => setEditing('new')}>Add giving</button></div>
          {editing && (() => {
            const row = office.giving.find((item) => item.id === editing);
            return <form className="form office-form" key={editing} onSubmit={submit((form) => {
              const entry = Object.fromEntries(form);
              const memberName = lookup.get(entry.memberId)?.name ?? (entry.memberId === row?.memberId ? row.memberName : '') ?? '';
              if (entry.category === 'TITHES' && !entry.memberId) { setError('Choose a member for tithes.'); return; }
              if (entry.category === 'OFFERING' && !office.cats.offeringTypes.includes(entry.subCategory)) { setError('Choose an offering category.'); return; }
              const subCategory = entry.category === 'OFFERING' ? entry.subCategory : '';
              const type = entry.category === 'TITHES' ? 'Tithes' : 'Offering - ' + subCategory;
              saveRow('giving', { ...row, ...entry, subCategory, type, memberName, id:row?.id ?? id(), amount:Number(entry.amount) });
            })}>
              <label>Date<input name="date" type="date" required defaultValue={row?.date ?? today()} /></label>
              <MemberPicker members={row?.memberId && !lookup.has(row.memberId)
                ? [...members, { id: row.memberId, name: row.memberName || 'Historical member' }]
                : members} value={row?.memberId ?? ''} />
              <label>Giving type<select name="category" defaultValue={row?.category ?? 'OFFERING'}><option value="OFFERING">Offering</option><option value="TITHES">Tithes</option></select></label>
              <SearchSelect label="Offering category" name="subCategory" defaultValue={row?.subCategory ?? ''}
                placeholder="Choose a category" items={office.cats.offeringTypes.map((category) => ({ value:category, label:category }))} />
              <label>Amount (₱)<input name="amount" type="number" min="0.01" step="0.01" required defaultValue={row?.amount} /></label>
              <div className="actions full"><Submit busy={busy}>Save giving</Submit><button type="button" onClick={() => setEditing(null)}>Cancel</button></div>
            </form>;
          })()}
          {controls}
          <SearchPage key={period + selectedMonth} items={giving} label="Search giving" empty="No giving recorded in this period."
            searchText={(row) => [lookup.get(row.memberId)?.name ?? row.memberName ?? 'Anonymous',row.date,row.category,row.type,row.subCategory,row.amount].join(' ')}>
          {(rows) => <ul className="rows">{rows.map((row) => <li key={row.id}><div><strong>{lookup.get(row.memberId)?.name ?? (row.memberName || 'Anonymous')}</strong>
            <small>{row.date} · {row.category ?? row.type}{row.subCategory ? ' · '+row.subCategory : ''}</small></div><strong>{money.format(row.amount)}</strong>
            <div className="actions"><button onClick={() => setEditing(row.id)}>Edit</button><button disabled={busy} onClick={() => removeRow('giving',row)}>Remove</button></div></li>)}</ul>}
          </SearchPage>
        </section>}
        {tab === 'Monthly summary' && <section>
          <label className="search">Month<input type="month" value={selectedMonth} onChange={(event) => setMonth(event.target.value)} /></label>
          <dl className="stats">
            <div><dt>Services</dt><dd>{summary.services}</dd></div>
            <div><dt>Check-ins</dt><dd>{summary.visits}</dd></div>
            <div><dt>Giving</dt><dd>{money.format(summary.giving)}</dd></div>
          </dl>
          <section className="panel"><h2>Giving by type</h2><ul className="rows">{['TITHES','OFFERING'].map((kind) =>
            <li key={kind}><span>{kind === 'TITHES' ? 'Tithes' : 'Offering'}</span><strong>{money.format(office.giving.filter((row) => row.date.startsWith(selectedMonth) && row.category === kind).reduce((sum,row) => sum+row.amount,0))}</strong></li>
          )}</ul></section>
        </section>}
        {tab === 'Celebrations' && <section className="panel">
          <div className="inline-form">
            <label>Celebration<select aria-label="Celebration" value={celebrationKind} onChange={(event) => setCelebrationKind(event.target.value)}><option value="birthday">Birthdays</option><option value="anniversaryDate">Anniversaries</option></select></label>
            <label>Show<select aria-label="Show celebrations" value={celebrationWindow} onChange={(event) => setCelebrationWindow(event.target.value)}><option value="all">All</option><option value="month">This month</option><option value="next">Upcoming 30 days</option></select></label>
          </div>
          <SearchPage key={celebrationKind + celebrationWindow} items={celebrations} label="Search celebrations"
            empty="No celebrations in this view." searchText={(member) => member.name + ' ' + member[celebrationKind]}>
            {(rows) => <ul className="rows">{rows.map((member) => <li key={member.id}><strong>{member.name}</strong>
              <span>{member[celebrationKind].slice(5)}</span></li>)}</ul>}
          </SearchPage>
        </section>}
        {tab === 'Categories' && <div className="office-grid">{Object.entries(categoryNames).map(([key,label]) => <section className="panel" key={key}>
          <h2>{label}</h2>
          <form className="form inline-form" onSubmit={submit((form) => {
            const value = form.get('category').trim();
            if (!value || office.cats[key].includes(value)) { setError('Choose a new category name.'); return; }
            save({ ...office, cats:{ ...office.cats, [key]:[...office.cats[key],value] } });
          })}>
            <label>New category<input name="category" required maxLength={90} /></label><Submit busy={busy}>Add</Submit>
          </form>
          <SearchPage items={office.cats[key]} label={`Search ${label.toLowerCase()}`} empty="No categories yet." pageSize={6}>
            {(rows) => <ul className="rows">{rows.map((value) => <li key={value}>{value}
            <button disabled={busy} onClick={() => save({ ...office, cats:{ ...office.cats, [key]:office.cats[key].filter((entry) => entry !== value) } })}>Remove</button></li>)}</ul>}
          </SearchPage>
        </section>)}</div>}
        {tab === 'Backup' && <section className="panel form">
          <h2>Backup review</h2><p>Use a synthetic or redacted version 4 JSON export for testing.</p>
          <div className="actions"><button onClick={exportBackup}>Export review backup</button></div>
          <label>Preview a source backup<input type="file" accept=".json,application/json" onChange={previewFile} /></label>
          {file && <div className="form"><p>{file.stats.members} members · {file.stats.attendance} attendance records · {file.stats.giving} giving records</p>
            <p>{file.stats.unresolved} unresolved member links</p>
            <button className="primary" disabled={busy} onClick={() => {
              if (window.confirm(`Replace the review records for ${churchName} with this backup?`)) save(file.backup,'Review backup imported.');
            }}>Import into review workspace</button>
            <button onClick={() => setFile(null)}>Cancel import</button>
          </div>}
        </section>}
      </main>
    </div>
  </div>;
}
