# OneFlock web workspace

This loopback review build implements a browser workspace with server-side persistence for an administrator, member and visitor profiles, worship services, manual attendance, service totals and reversals. Use synthetic records. The SQLite file lives in `.local/`. This build is a thin vertical slice for reviewing the web workflow before integrating the managed authority.

From this directory, with Node 26:

```sh
npm ci
npm run dev
```

Open http://127.0.0.1:3000 and create a local review administrator. Schedule a service under **Services**, start check-in, then select a registered person under **Attendance**. Staff directory registration and confirmed attendance are separate actions. Service times use Asia/Manila. Start check-in opens a 60-minute window.

Run `npm test` and `npm run build`. Use `npm start` to serve the production-compiled build on loopback for review. No shared device, public deployment or data migration is enabled. The [managed-sync protocol](../../contracts/sync-protocol.md) and D09 approval still govern the production authority and Android integration.

## Public kiosk

Open http://127.0.0.1:3040/kiosk when running on port 3040. Start check-in under **Services** to assign the occurrence, then select **Open kiosk**. **Open service kiosk** can switch to another already-open service. Opening through the workspace ends the current browser's staff session.

**People → Issue QR card** creates a web QR card for a registered profile and replaces any previous card. The kiosk accepts a camera scan or pasted web card code after confirmation. At the kiosk, **Find my name** shows limited, masked name suggestions after at least three characters. Select your suggestion or enter an exact name or person code, then confirm check-in without staff sign-in. A new visitor or member who explicitly chooses **Register and check in** receives a QR card and a check-in for the assigned open service. Web cards are specific to this review database. Android-issued cards and Android sync are outside this build.

## Private server preview

The preview runs on a Linux Docker host with Docker Engine 28 or later and Compose. Use a fresh review volume and synthetic records. The server listens on its loopback interface. Visit it through an SSH tunnel.

On the server, from the extracted web bundle:

```sh
docker compose -f compose.preview.yaml up -d --build --wait
docker compose -f compose.preview.yaml ps
curl -fsS 'http://127.0.0.1:3040/api/attendance?kiosk=1'
```

From the computer used to review the app:

```sh
ssh -N -L 127.0.0.1:3042:127.0.0.1:3040 user@server
```

Open http://127.0.0.1:3042/ for staff setup or http://127.0.0.1:3042/kiosk for the kiosk. The named `review-data` volume preserves only the server preview's records when the container restarts. Adjust `DFCCI_PREVIEW_PORT` and the tunnel destination together if 3040 is already in use.

The bundle contains no existing SQLite database or credentials. Keep the port on loopback and do not attach a public proxy. Public hosting and use with church records require the managed authority and D09 review.
