import assert from 'node:assert/strict';
import test from 'node:test';
import { canAdvance, graduated, leadLevels, matchesLead, moveLead, normalizeLead, progress, setLeadEnrollment, setLeadItem } from './lead.mjs';

test('LEAD imports preserve source IDs, dates, history, and additional items', () => {
  const original = { lead:'LEAD 2 - Engage', leadItems:{ l2_lce:'ongoing', Custom:'Completed' },
    leadDates:{ Custom:'2026-01-01' }, leadHistory:[{from:'LEAD 1',to:'LEAD 2',date:'2026-01-01'}] };
  const lead = normalizeLead(original);
  assert.equal(lead.leadLevel, 2);
  assert.equal(lead.leadItems.l2_lce, 'In Progress');
  assert.deepEqual(progress(lead, 1), { completed:3, total:3 });
  assert.equal(lead.leadItems.Custom, 'Completed');
  assert.deepEqual(lead.leadDates, original.leadDates);
  assert.deepEqual(lead.leadHistory, original.leadHistory);
  assert.equal(original.leadItems.l2_lce, 'ongoing');
});

test('LEAD advances only after completing the current level, graduates, and can roll back', () => {
  const date = '2026-12-29';
  let lead = setLeadEnrollment(normalizeLead({}), true, date);
  assert.equal(canAdvance(lead), false);
  assert.equal(moveLead(lead, 2, date), lead);
  for (const { level, items } of leadLevels) {
    for (const [key] of items) lead = setLeadItem(lead, key, 'Completed', date);
    lead = moveLead(lead, level + 1, date);
  }
  assert.equal(lead.leadLevel, graduated);
  assert.equal(matchesLead(lead, 'grad'), true);
  assert.deepEqual(progress(lead), { completed:12, total:12 });
  lead = moveLead(lead, 2, date);
  assert.equal(lead.leadLevel, 2);
  assert.equal(lead.leadItems.l3_som1, 'Not Started');
  assert.equal(lead.leadDates.l3_som1, undefined);
  assert.equal(lead.leadDates.l1_bcl, date);
  lead = setLeadEnrollment(lead, false, date);
  assert.equal(matchesLead(lead, 'none'), true);
  assert.equal(matchesLead(lead, '2'), false);
  assert.equal(lead.leadItems.l2_lce, 'Completed');
});
