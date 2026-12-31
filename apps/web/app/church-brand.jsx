import { churchName } from '../lib/church-name.mjs';

export function ChurchBrand() {
  return <div className="brand">
    <img src="/dfcci-logo.jpg" alt="" width="56" height="56" />
    <strong>{churchName}</strong>
  </div>;
}
