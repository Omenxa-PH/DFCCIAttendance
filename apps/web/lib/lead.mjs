export const leadLevels = [
  { level: 1, name: 'Evangelize', purpose: 'Lead people to Christ', items: [
    ['l1_opjohn', 'Operation John 15:16'], ['l1_bcl', 'Basic Christian Lifestyle (BCL)'], ['l1_ehc', 'Every Home for Christ'],
  ] },
  { level: 2, name: 'Engage', purpose: 'Lead people to Christ', items: [
    ['l2_lce', 'Life Changing Experience (LCE)'], ['l2_mb', 'Membership Class (MB)'],
    ['l2_mi', 'Ministry Involvement (MI)'], ['l2_hcg', 'Home Cell Group (HCG)'],
  ] },
  { level: 3, name: 'Equip', purpose: 'Lead people to care', items: [
    ['l3_som1', 'School of Ministry 1 (SOM1) - Family'], ['l3_som2', 'School of Ministry 2 (SOM2) - Home Cell Group'],
    ['l3_som3', 'School of Ministry 3 (SOM3) - Personal Discipleship'],
  ] },
  { level: 4, name: 'Empower', purpose: 'Lead people to care', items: [
    ['l4_leadership', 'Leadership'], ['l4_planting', 'Church Planting'],
  ] },
];

export const leadStatuses = ['Not Started', 'In Progress', 'Completed'];
export const leadFilters = [['enrolled', 'All Enrolled'], ...leadLevels.map(({ level }) => [String(level), 'LEAD ' + level]),
  ['none', 'Not Enrolled'], ['grad', 'Graduated']];
export const graduated = leadLevels.length + 1;
const items = leadLevels.flatMap(({ level, items }) => items.map(([key, label]) => ({ key, label, level })));
const record = (value) => value && typeof value === 'object' && !Array.isArray(value) ? value : {};

export function levelLabel(level) {
  return level === graduated ? 'Graduated / Commissioned' : 'LEAD ' + level + ' - ' + leadLevels[level - 1].name;
}

export function normalizeLead(member) {
  const legacy = typeof member.lead === 'string' ? member.lead : '';
  const legacyLevel = /grad|commission/i.test(legacy) ? graduated : Number(/LEAD\s*([1-4])/i.exec(legacy)?.[1] ?? 1);
  const level = Number(member.leadLevel);
  const knownLevel = Number.isInteger(level) && level >= 1 && level <= graduated;
  const leadLevel = knownLevel ? level : legacyLevel;
  const leadItems = { ...record(member.leadItems) };
  for (const { key, level } of items) {
    const value = String(leadItems[key] ?? '').trim().toLowerCase();
    if (['completed','complete','done'].includes(value)) leadItems[key] = 'Completed';
    else if (['in progress','inprogress','ongoing'].includes(value)) leadItems[key] = 'In Progress';
    else leadItems[key] = !value && !knownLevel && level < leadLevel ? 'Completed' : 'Not Started';
  }
  return {
    leadLevel,
    leadEnrolled: typeof member.leadEnrolled === 'boolean' ? member.leadEnrolled :
      leadLevel > 1 || legacy.startsWith('LEAD') || items.some(({ key }) => leadItems[key] !== 'Not Started'),
    leadItems,
    leadDates: { ...record(member.leadDates) },
    leadHistory: Array.isArray(member.leadHistory) ? [...member.leadHistory] : [],
    leadEnrolledDate: member.leadEnrolledDate ?? '',
    leadDate: member.leadDate ?? '',
  };
}

export function progress(lead, level) {
  const checklist = level ? leadLevels[level - 1].items : items.map(({ key, label }) => [key, label]);
  return { completed: checklist.filter(([key]) => lead.leadItems[key] === 'Completed').length, total: checklist.length };
}

export function canAdvance(lead) {
  if (!lead.leadEnrolled || lead.leadLevel >= graduated) return false;
  const { completed, total } = progress(lead, lead.leadLevel);
  return completed === total;
}

export function matchesLead(lead, filter) {
  if (filter === 'none') return !lead.leadEnrolled;
  return lead.leadEnrolled && (filter === 'enrolled' || (filter === 'grad' ? lead.leadLevel === graduated : String(lead.leadLevel) === filter));
}

export function leadLabel(lead) {
  return lead.leadEnrolled ? levelLabel(lead.leadLevel) : 'Not Enrolled';
}

function transition(lead, next, date) {
  return { ...next, leadHistory: [...lead.leadHistory, { from: leadLabel(lead), to: leadLabel(next), date }] };
}

export function setLeadEnrollment(lead, enrolled, date) {
  if (lead.leadEnrolled === enrolled) return lead;
  return transition(lead, {
    ...lead, leadEnrolled: enrolled, leadEnrolledDate: enrolled ? date : lead.leadEnrolledDate,
  }, date);
}

export function setLeadItem(lead, key, status, date) {
  if (!lead.leadEnrolled || !leadStatuses.includes(status) || lead.leadItems[key] === status) return lead;
  const leadDates = { ...lead.leadDates };
  if (status === 'Completed') leadDates[key] ||= date;
  else delete leadDates[key];
  return { ...lead, leadItems: { ...lead.leadItems, [key]: status }, leadDates };
}

export function moveLead(lead, level, date) {
  if (!lead.leadEnrolled || !Number.isInteger(level) || level < 1 || level > graduated) return lead;
  if (level === lead.leadLevel + 1 && canAdvance(lead)) {
    return transition(lead, { ...lead, leadLevel: level, leadDate: date }, date);
  }
  if (level >= lead.leadLevel) return lead;
  let next = lead;
  for (const item of items) {
    if (item.level > level) next = setLeadItem(next, item.key, 'Not Started', date);
    if (item.level < level) next = setLeadItem(next, item.key, 'Completed', date);
  }
  return transition(lead, { ...next, leadLevel: level, leadDate: date }, date);
}
