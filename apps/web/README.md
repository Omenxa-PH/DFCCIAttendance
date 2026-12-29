# OneFlock web workspace

This loopback review build implements a browser workspace with server-side persistence for an administrator, member and visitor profiles, worship services, manual attendance, service totals and reversals. Use synthetic records. The SQLite file lives in `.local/`. This build is a thin vertical slice for reviewing the web workflow before integrating the managed authority.

From this directory, with Node 26:

```sh
npm ci
npm run dev
```

Open http://127.0.0.1:3000 and create a local review administrator. Schedule a service under **Services**, start check-in, then select a registered person under **Attendance**. Registration and confirmed attendance are separate actions. Service times use Asia/Manila. Start check-in opens a 60-minute window.

Run `npm test` and `npm run build`. Use `npm start` to serve the production-compiled build on loopback for review. No shared device, public deployment or data migration is enabled. The [managed-sync protocol](../../contracts/sync-protocol.md) and D09 approval still govern the production authority and Android integration.
