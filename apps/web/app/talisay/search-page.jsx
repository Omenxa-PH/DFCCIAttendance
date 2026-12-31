'use client';

import { useState } from 'react';

function searchable(value) {
  return String(value ?? '').normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
}

function useSearchPage(items, searchText, pageSize) {
  const [query, setQuery] = useState('');
  const [index, setIndex] = useState(0);
  const words = searchable(query).trim().split(/\s+/).filter(Boolean);
  const matches = words.length ? items.filter((item) => {
    const text = searchable(searchText(item));
    return words.every((word) => text.includes(word));
  }) : items;
  const last = Math.max(0, Math.ceil(matches.length / pageSize) - 1);
  const current = Math.min(index, last);
  const start = current * pageSize;
  return {
    query, current, last, start, total:matches.length, rows:matches.slice(start, start + pageSize),
    search(value) { setQuery(value); setIndex(0); },
    selectPage:setIndex,
  };
}

function SearchControls({ label, page }) {
  return <div className="list-controls">
    <label>{label}<input type="search" value={page.query} onChange={(event) => page.search(event.target.value)}
      onKeyDown={(event) => { if (event.key === 'Enter') event.preventDefault(); }} /></label>
    <div className="list-navigation" aria-label={label + ' pages'}>
      <small role="status">{page.total ? `${page.start+1}–${page.start+page.rows.length} of ${page.total}` : '0 results'}</small>
      {page.last > 0 && <>
        <button type="button" aria-label={label + ' previous page'} disabled={page.current === 0}
          onClick={() => page.selectPage(page.current-1)}>Previous</button>
        <button type="button" aria-label={label + ' next page'} disabled={page.current === page.last}
          onClick={() => page.selectPage(page.current+1)}>Next</button>
      </>}
    </div>
  </div>;
}

export function SearchPage({ items, label, searchText = String, pageSize = 10, empty, children }) {
  const page = useSearchPage(items, searchText, pageSize);
  return <>
    {items.length > 0 && <SearchControls label={label} page={page} />}
    {page.rows.length > 0 ? children(page.rows, page.start) :
      <p>{page.query.trim() ? 'No matching results.' : empty}</p>}
  </>;
}

export function SearchSelect({ label, name, items, placeholder, required = false, defaultValue = '', value, onChange }) {
  const [selected, setSelected] = useState(String(defaultValue));
  const selectedValue = value === undefined ? selected : String(value);
  const page = useSearchPage(items, (item) => item.label, 10);
  const selection = items.find((item) => String(item.value) === selectedValue);
  const options = selection && !page.rows.includes(selection) ? [selection, ...page.rows] : page.rows;
  return <div className="search-select">
    {items.length > 10 && <SearchControls label={'Search ' + label.toLowerCase()} page={page} />}
    <label>{label}<select aria-label={label} name={name} required={required} value={selectedValue} onChange={(event) => {
      const next = event.target.value;
      setSelected(next);
      onChange?.(next);
    }}>
      {placeholder && <option value="">{placeholder}</option>}
      {options.map((item) => <option key={item.value} value={item.value}>{item.label}</option>)}
    </select></label>
  </div>;
}
