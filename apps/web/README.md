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

**Members → Issue QR card** creates a web QR card for a registered profile and replaces any previous card. The kiosk accepts a camera scan or pasted web card code after confirmation. At the kiosk, **Find my name** shows limited, masked name suggestions after at least three characters. Select your suggestion or enter an exact name or person code, then confirm check-in without staff sign-in. A new visitor or member who explicitly chooses **Register and check in** receives a QR card and a check-in for the assigned open service. Web cards are specific to this review database. Android-issued cards and Android sync are outside this build.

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

## Private HTTPS preview behind Caddy

A single HTTPS hostname can serve the preview when access is limited by a separate browser password. Set these values in an untracked `.env` beside the repository-root Compose file on the VPS.

```dotenv
DFCCI_PREVIEW_ORIGIN=https://dfcci-church-attendance.omnexaph.com
DFCCI_PREVIEW_USER=preview
DFCCI_OFFICE_HTTPS_PREVIEW=1
DFCCI_PREVIEW_PASSWORD=REPLACE_WITH_A_RANDOM_PASSWORD
```

Use `openssl rand -hex 24` to generate the password and keep the file private. The HTTPS origin has no trailing slash. The Caddy site can use `reverse_proxy 127.0.0.1:3001` with Caddy's normal forwarded headers. Keep the Compose binding on loopback. Rebuild with `docker compose up -d --build --wait`. The browser prompt uses the preview credentials, and the in-app staff passphrase continues to protect staff tools. The SSH tunnel still works. Use synthetic records for this preview. Public production access remains subject to D09.

### Update the existing VPS preview

From `/var/www/dfcci-attendance`, keep the existing private `.env` and persistent Compose volume. Add or update `DFCCI_OFFICE_HTTPS_PREVIEW=1` in `.env` to allow the office on the password-protected HTTPS origin. Use an approved preview release commit. The deployment does not transfer the local SQLite database or its credentials.

```sh
cd /var/www/dfcci-attendance
git pull --ff-only origin main
docker compose config --quiet
docker compose up -d --build --wait
docker compose ps
curl -fsS 'http://127.0.0.1:3001/api/attendance?kiosk=1'
```

Open the HTTPS domain, enter the browser preview credentials, and sign in with the VPS staff account. Staff can schedule and open a service, then test member registration and kiosk check-in with synthetic records. Check that a request with no preview credentials receives HTTP 401 and that the Office API also requires a staff session. Public and live use still require D02 and D09.

### Deploy from GitHub Actions

Create the GitHub Actions environment `MYVPS` and set its secrets `VPS_HOST`, `VPS_USER`, and `VPS_SSH_KEY`. The SSH user needs access to the existing checkout at `/var/www/dfcci-attendance`, permission to run Docker commands, and an authenticated way to fetch `origin/main` if the repository is private. Set `VPS_HOST_FINGERPRINT` to the verified SHA256 SSH host-key fingerprint for host verification. Keep the private key and the server's `.env` out of Git.

The workflow runs on pushes to `main` that change the web app, Compose file, or workflow. It fast-forwards the checkout, waits for the rebuilt container to become healthy, then prunes dangling images. Make sure any previous patch applied directly on the VPS is reconciled before the first workflow run so Git can update the checkout cleanly.

### Staff account recovery

While signed in, open **Staff recovery**, confirm your current passphrase, and save the generated code in an approved password manager. Each new code replaces the previous one. From the staff sign-in screen, choose **Forgot username or passphrase?** and select the recovery task. The code works once. A passphrase reset signs existing staff sessions out. Sign in again and generate a fresh code. If a code was never saved or is unavailable, use authorized operator recovery.

### Optional Gmail recovery links

Set these server-side values in the private Compose `.env` and rebuild the web service.

```dotenv
DFCCI_GMAIL_USER=church-sender@gmail.com
DFCCI_GMAIL_APP_PASSWORD=REPLACE_WITH_GOOGLE_APP_PASSWORD
DFCCI_STAFF_RECOVERY_EMAIL=staff-inbox@example.com
```

Use a Gmail account with [2-Step Verification and an app password](https://support.google.com/accounts/answer/185833). The recovery inbox is the address staff enter on the sign-in page. It may differ from the sender. Confirm that the authorized staff administrator controls it. Use the intended browser address to request a link so it points back to the same workspace. The service sends through Gmail SMTP with TLS on port 465. The code-based flow is available without email configuration.
