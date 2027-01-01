export const memberAgeCategories = [
  { id:'children', label:'Children 0–12', max:12 },
  { id:'youth', label:'Youth 13–19', max:19 },
  { id:'young-adults', label:'Young Adults 20–35', max:35 },
  { id:'adults', label:'Adults 36–59', max:59 },
  { id:'seniors', label:'Senior Adults 60+', max:Infinity },
  { id:'unknown', label:'No Birthday / Unknown Age' },
];

export function memberAgeCategory(birthday, today) {
  if (typeof birthday !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(birthday) || birthday > today) return 'unknown';
  const birth = new Date(birthday);
  if (!Number.isFinite(birth.getTime()) || birth.toISOString().slice(0, 10) !== birthday) return 'unknown';
  const age = Number(today.slice(0, 4)) - birth.getUTCFullYear() - Number(today.slice(5) < birthday.slice(5));
  return memberAgeCategories.find((category) => age <= category.max).id;
}
