# OneFlock — Offline-First Church Attendance
## Architecture, UI/UX, implementation, testing and deployment blueprint

**Working product name:** OneFlock by Omnexa  
**Audience:** Software engineers and AI coding agents (Codex)  
**Revision:** 1.0 — 27 December 2026  
**Status:** Proposed design; not yet implemented or validated on physical devices.

---

## 1. Product charter

OneFlock helps churches register consenting members and visitors, manage worship services, and record check-ins using mobile phones and tablets, even without an internet connection. It is a church attendance product first, not a general ERP or surveillance platform.

### 1.1 MVP outcomes

- A church can initialize a standalone device, register members and create worship service schedules offline.
- A trained volunteer can enroll consenting adults' faces privately, perform an intentional camera check-in, or use a QR code or manual lookup instead.
- A dedicated tablet can operate in kiosk mode; a phone can operate in staff/registration mode.
- A check-in is saved durably before a success message is shown; repeated check-in attempts produce one canonical attendance record.
- An administrator can see attendance by service, campus and date, export CSV and create a recoverable encrypted backup.
- A church with multiple devices can optionally sync via a local-network server or hosted backend. Losing internet access never blocks an already provisioned device's basic attendance operations.
- A member can decline or withdraw biometric enrollment without losing the ability to attend church or check in.

### 1.2 MVP scope and priorities

| Priority | Features |
| --- | --- |
| P0 | Church setup, staff authorization, member and visitor registration, QR/manual check-in, worship services, encrypted local storage, attendance history and CSV |
| P0 | Consent-based offline facial enrollment and intentional face verification, tablet kiosk, offline operation, audit and deletion workflows |
| P1 | Optional paired devices, secure local-network/cloud sync, browser admin dashboard, reports and encrypted backup/restore |
| P2 (after pilot) | Ministries, family relationships, multi-campus reporting, PDF/Excel exports and optional communications |
| Future, excluded from MVP | Tithes/payments, public member social network, prayer requests, children's check-in/pickup, app-store monetization and AI pastoral analytics |

**Deliberate privacy boundary:** Do not perform passive crowd recognition, continuous tracking, identification from worship footage, or attendance enforcement. Start with member-selected 1:1 verification (e.g., scan membership QR/enter member code, confirm camera). If the church later requests optional walk-up 1:N recognition, require a separate privacy/security review, explicit consent, gallery scoping, real-world testing and a signed ADR; never silently enable it. Do not collect children's biometric data in the MVP. QR/manual check-in must be equally usable.

### 1.3 Proposed decisions to confirm

- Android tablets and phones are the first physical-device pilot; iPad/iPhone support follows the same Flutter codebase but must pass its own release gate.
- Mobile/tablet app carries the complete standalone MVP. Next.js is for optional synchronized browser administration, not a requirement to check in.
- Single church and campus on initial pilot, with tenant/campus identifiers from day one; no cross-church matching.
- An intentional check-in is recorded once per person per service occurrence. No time-out or absence labeling by default.
- Default timezone: Asia/Manila, editable per church. Store UTC instants plus service timezone and explicit local date.
- Staff-only operation initially; members need not install an app. Visitor intake can be manual/QR and should not require facial enrollment.
- All thresholds, retention periods, hardware specs and rollout dates in this document are proposals to validate; do not treat them as proven performance, legal requirements or vendor endorsements.

## 2. How to use this blueprint with Codex

### 2.1 Execution protocol

1. Place this file at the repository root as `docs/OneFlock-Development-Blueprint.md`. Open the repository in Codex.
2. Start with Phase 00. Paste only that phase's prompt and the global instructions below. Do not request the full product in a single implementation turn.
3. Complete each phase in order; review its actual code, tests, documentation and acceptance evidence before starting the next phase.
4. Commit working changes to a feature branch (or leave them staged for human review, following repository policy). Never force-push, deploy publicly, alter production data or use credentials without authorization.
5. If the agent detects a blocking assumption, dependency/version conflict, unavailable license or missing platform capability, record it and stop at the affected gate. Implement safe isolated work only.
6. For subsequent prompts, ask Codex to read the latest project artifacts, especially `AGENTS.md`, `docs/PROJECT_STATE.md`, `docs/decisions/` and the relevant contracts; the repository is the source of truth.

**AI effort guidance:** Use your strongest available coding/reasoning model for architecture, biometric pipeline review, sync conflict rules, threat modeling, release and final code reviews. Use a faster coding model for scoped UI components, fixtures, CRUD and straightforward tests. Select the model available in your Codex account; no unverified model name or availability is assumed.

### 2.2 Global prompt (prepend to every phase prompt)

> Act as the assigned senior engineer for OneFlock. Read this blueprint, AGENTS.md, PROJECT_STATE.md and relevant ADRs/contracts before modifying anything. Inspect the real repository; do not invent files, APIs, database columns, dependencies, build outputs or test results. Follow agreed privacy, offline-first, accessibility, security and tenancy boundaries. Prefer small, testable changes and platform-appropriate native capabilities. Verify frameworks, package versions, licenses, build prerequisites and API behavior against authoritative documentation when access is available; otherwise identify unverified facts and do not claim compatibility. Pin versions only after a real compatibility check. Do not insert production secrets, real biometric samples, personal member information, or mock results presented as real. Avoid generic AI-looking UI, giant unreviewable rewrites, unnecessary microservices, hidden network dependencies and speculative features. Preserve backwards compatibility where possible. If a contract changes, update dependent code, tests and documentation together and create an ADR. Run the relevant commands and record the exact outcomes. Never mark a phase complete if a required gate failed or was not run. End by updating PROJECT_STATE.md and providing the phase evidence report: changed files, decisions, commands and results, remaining risks, acceptance criteria status and next phase.

### 2.3 Required handoff artifacts

Create and maintain these documents; phase IDs refer to this blueprint.

| Artifact | Owner | Purpose |
| --- | --- | --- |
| AGENTS.md | Phase 00 | Short repository-wide agent instructions and links |
| docs/PROJECT_STATE.md | Every phase | Current phase, completed gates, blockers, commands, next task |
| docs/requirements.md | 00 | Numbered functional/non-functional requirements and privacy boundaries |
| docs/architecture.md | 01 | Context, deployment, components, sequences, trust boundaries |
| docs/decisions/ADR-*.md | Every phase as needed | Proposed/accepted/superseded decisions with rationale |
| docs/design-system.md | 02 | Tokens, layouts, screen states, interaction specs |
| docs/data-model.md | 01/03 | Data dictionary, lifecycle, indexes and constraints |
| contracts/openapi.yaml | 01/10 | Authoritative optional server HTTP interface |
| contracts/sync-protocol.md | 01/09 | Versioned operations, cursors, conflict rules, revocation |
| contracts/biometric-engine.md | 01/05/06 | Enrollment, verification, model metadata and test contracts |
| docs/security-privacy.md | 01/12 | Threat model, access matrix, privacy and operational controls |
| docs/test-matrix.md | 00/13 | Requirement ID to unit/integration/UI/device/release test mapping |
| docs/runbook.md | 14 | Build, provision, backup, recovery, update and rollback |
| docs/releases/ | 14/15 | Release checklist, pilot evidence and known issues |

**Definition of done (every phase):** requirements linked; code compiles; applicable automated tests pass; security/privacy implications documented; migration/rollback considered; no unresolved critical defects; human reviewer accepts relevant gate. "Not run" is not "passed".

## 3. Architecture baseline

### 3.1 Selected stack (proposed)

| Layer | Choice | Reason/verification |
| --- | --- | --- |
| Mobile/tablet | Flutter + Dart | Shared Android/iOS UI, responsive layouts, camera permission support |
| App state/navigation | Riverpod + go_router | Predictable dependency injection/session routing; confirm compatible package versions |
| Local persistence | SQLite via Drift | Typed migrations, transactions, durable outbox and local queries |
| Native security | Android Keystore / Apple Keychain, platform-backed secure storage | Device-bound credentials and keys; validate backup behavior |
| Camera/inference | Flutter camera adapter + native detector + on-device embedding runtime (e.g. ONNX Runtime or LiteRT) | Select ONE runtime and licensed bundled detector/embedding model after Phase 05 device POC |
| Admin web | Next.js + TypeScript + Tailwind + accessible component primitives | Responsive browser portal; no offline web guarantee |
| Server | Java 21 + compatible supported Spring Boot release; Spring Security, REST, OpenAPI | Modular monolith, simpler operations for pilot |
| Server persistence | PostgreSQL + Flyway | Constraints, tenant isolation, repeatable migrations |
| Build/release | Gradle, Flutter SDK, Node/pnpm, Docker Compose, CI | Version-lock after POC; iOS builds require supported macOS/Xcode |
| Tests | flutter_test/integration_test, JUnit/Testcontainers, Vitest, Playwright | Unit → integration → real-device end-to-end |

Do not rely on an external AI API, a Python service, pgvector, or a microservice for check-in. The biometric inference pipeline runs on the app device. Keep model artifacts offline-bundled and verify licenses, model provenance, hashes, preprocessing and native platform support before distribution. Do not download random weights from repositories.

### 3.2 Deployment and trust boundaries

```mermaid
flowchart TD
  A[Staff phone or tablet: Flutter] --> B[Local application services]
  K[Intentional kiosk check-in] --> B
  B --> C[Camera + on-device verification]
  B --> D[(Encrypted local SQLite)]
  D --> E[Durable outbox / sync coordinator]
  E <-->|Optional authenticated TLS| F[Local LAN or hosted Spring Boot]
  W[Next.js admin portal] <-->|Authenticated HTTPS| F
  F --> G[(PostgreSQL)]
  F --> H[Encrypted backup storage]
```

- Standalone: app + local database; first-run setup works entirely offline; no cloud account needed.
- Local-network: install backend and database on church-owned machine; paired devices communicate through secured LAN even if WAN is down. Local server address is configured/pinned during pairing, not blindly discovered.
- Hosted: optional secured public backend, Next.js web portal, PostgreSQL. Device may sync upon reconnect and while foregrounded; mobile background execution is best-effort, not guaranteed.
- Do not make standalone setup and login depend on remote JWT validation; create a local administrator credential and device-bound identity. Server-managed mode uses time-limited cached permissions and device authorization.
- Two independently initialized churches must not be merged automatically. A standalone installation is paired/imported using a reviewed, identity-preserving workflow; one authority owns church/campus/service/master records in managed mode.
- Store attendance events independently of biometric data. By default, biometric templates are enrolled separately on each kiosk or device. Any cross-device template transfer requires a separately approved encrypted distribution design, consent, narrow scope and revocation strategy. Do not upload images or embed biometric data in telemetry.

### 3.3 Module boundaries

| Module | Owns |
| --- | --- |
| Identity & Tenancy | Church, campus, roles, staff identity, device pairing |
| Membership | Member/visitor profile, status, duplicate review, minimal contact data |
| Consent | Consent version, opt-in/revocation, retention and alternatives |
| Biometric Verification | Enrollment and match interfaces, encrypted templates and quality decisions |
| Services | Recurrence, service occurrence snapshot, time windows |
| Attendance | Idempotent check-in, correction/reversal, attendance history |
| Sync | Outbox, inbox/deduplication, cursor, conflicts and acknowledgement |
| Reporting | Local/server aggregate projections, scoped export |
| Operations | Audit, device health, backups and recovery |

Flutter organized by feature with UI/application/domain/data boundaries. Server uses package-by-feature, explicit public interfaces and transactional application services. Do not let UI directly query SQLite, camera or HTTP services. Enforce no direct access to another server module's repositories except via an approved boundary; where a cross-module query is necessary, use a defined projection.

### 3.4 Proposed repository layout

```text
oneflock/
  AGENTS.md
  README.md
  apps/
    mobile/                 # Flutter Android/iOS, phone/tablet
    admin-web/              # Next.js browser portal
  services/
    api/                    # Spring Boot modular monolith
  contracts/
    openapi.yaml
    sync-protocol.md
    biometric-engine.md
    test-fixtures/          # Synthetic, non-biometric fixtures only
  docs/
    OneFlock-Development-Blueprint.md
    PROJECT_STATE.md
    decisions/
    releases/
  infra/
    compose/
    scripts/
    ci/
  .github/workflows/
```

Only scaffold directories as their phase needs them. Choose exact package names in ADRs; do not create placeholder services.

## 4. Domain data model

All managed rows are tenant-scoped by church_id; include campus where relevant. Use client-generated globally unique UUIDs for offline creation and deterministic canonical service occurrence identity. Device and local database must share a single authoritative church identifier after pairing. Use revisions on mutable records. Store UTC with timezone-aware conversions.

| Entity | Key fields/constraints |
| --- | --- |
| church | id, name, timezone, status, revision |
| campus | id, church_id, name, status, revision |
| staff_user | id, church_id, role, status, auth source; local credential hash stored separately |
| device | id, church_id, campus_id, public key or scoped credential, status, last_sync, policy expiry |
| member | id, church_id, member_code (church-unique), display_name, type MEMBER/VISITOR, active status, optional scoped contact, revision |
| consent | id, church_id, member_id, purpose, policy_version, granted_at, revoked_at, source, recorded_by |
| biometric_template | id, church_id, member_id, device scope, consent_id, encrypted embedding, model_id/version/hash, quality, created_at, expires_at, key version |
| service_schedule | id, church_id, campus_id, name, timezone, recurrence rule, start/end, revision |
| service_occurrence | id, church_id, campus_id, schedule_id nullable, scheduled_start/end UTC, local_date, status, open/close window; immutable identity |
| attendance_attempt | id, church_id, occurrence_id, member_id, method FACE/QR/MANUAL, observed_at, device_id, policy result (minimal) |
| attendance | id, church_id, occurrence_id, member_id, effective check-in time, method, status, revision; unique (church_id, occurrence_id, member_id) |
| attendance_correction | id, church_id, attendance_id, actor, reason, recorded_at, previous/new status or time |
| sync_outbox | operation_id, church_id, device_id, entity type/id, operation, version, base_revision, payload, retry state |
| sync_inbox / applied_operation | operation_id, scoped device/church, applied result, checkpoint; unique idempotency scope |
| audit_event | id, church_id, actor, action, entity_id, time, policy version, safe metadata |

Database constraints: tenant-scoped composite references, unique canonical attendance constraint, append-only correction/audit semantics, foreign keys and transaction boundaries. Use indexes for church/campus/occurrence/time and member lookup. Do not persist rejected camera frames, camera video, face similarity scores in audit, or unnecessary attendance attempt detail. Define expiration and deletion jobs in requirements. Face templates are sensitive personal data even without photos: encryption and access minimization apply. Use logical revocation/tombstones to propagate deletes; purge contents when retention and reconciliation permit. Test tenant isolation separately in API, query paths, exports and backups.

## 5. Key user journeys and interfaces

### Registration (staff only)

1. Unlock staff session; choose existing member or create profile.
2. Capture minimum information, verify possible duplicates, choose voluntary QR/manual or face option.
3. Show purpose, local storage/optional transfer, retention/removal, alternative, and explicit consent; record policy version.
4. If consented adult: private camera, quality checks (one face, adequate lighting, framing, blur), authorized enrollment samples; validate on-device, encrypt template, discard frames.
5. Confirm member code/QR, local save and pending sync indicator. Failed enrollment leaves profile usable.

### Kiosk check-in (phone/tablet landscape or portrait)

1. Authorized volunteer selects active service occurrence and enters restricted kiosk view.
2. Member deliberately starts check-in; scan a member QR/enter code or choose manual route with staff.
3. For face verification, capture camera only during the active interaction; enforce supported liveness/quality checks, verify selected identity locally, reject uncertain or inconsistent match.
4. Transactionally save attendance and outbox if managed; display brief confirmation, then reset to a neutral welcome screen. No full member list or public attendance history on kiosk.
5. If already checked in, show neutral duplicate confirmation. If unavailable, low-confidence, inaccessible or permission denied, offer staffed manual/QR alternative without penalizing the person.

A QR code should encode an opaque random lookup token, not name/contact details. Static QR alone is not strong proof of identity; use supervised check-in and document policy.

### Visual design and screen inventory

Modern church-friendly design: warm neutral background, calm forest green accent, readable typography, clear hierarchy, restrained shadows, purposeful transitions, accessible contrast, large touch targets and reduced-motion support. Avoid generic gradients, decorative dashboards and invented metrics. Use consistent spacing and real labels. Show clear Wi-Fi/online/offline state without blocking actions.

| Surface | Screens / states |
| --- | --- |
| First-run | Welcome, standalone setup, pair managed device, first admin, permission explanation, recovery instructions |
| Staff phone/tablet | Unlock/sign-in, overview, member list/detail/create/edit, consent, face enrollment, QR/manual attendance, service schedules/occurrences, attendance list, export/backup, device/sync settings |
| Tablet kiosk | Service selection, welcome, deliberate scan/verify state, camera alignment, success/duplicate/retry, offline status, staff-only exit |
| Web admin | Sign-in, overview, services, attendance records/filters/correction, members, devices, reports, settings/audit |
| Required states | Empty, loading, offline, pending, conflict, validation, permission denied, expired permission, low quality, camera unavailable, sync error, recovery |

Responsive layout: mobile bottom navigation or compact navigation; tablet adaptive navigation rail and split panes, kiosk fullscreen; web sidebar and accessible data tables. Test phone small/large widths, tablet portrait/landscape, keyboard navigation and font scaling. Use research from relevant church/software workflows when available, then produce an original design.

## 6. Offline and synchronization contract

1. **Local write first.** In one SQLite transaction, validate active consent for face route, service rules and identity, upsert canonical attendance, append minimal operation/outbox and audit. Render success only after durable commit. Crash before commit = no success.
2. **Standalone mode.** Local records are authoritative; outbox is unnecessary until managed mode is activated. Pairing first imports reviewed canonical data while preserving IDs; a church admin resolves duplicates before enabling multi-device enrollment.
3. **Managed initial state.** Authenticated pairing enrolls device identity, scope, policy expiry and authorized master records; snapshots are staged, validated and atomically installed. Cache only records needed for the device.
4. **Push/pull.** Push ordered batches with opaque stable operation IDs, authenticated device context, protocol version, entity IDs, original observed time and base revision. Apply server mutation and applied-operation record atomically. Acknowledge only committed results. Pull ordered, paginated changes via server-issued opaque cursors; apply page and advance cursor in one transaction.
5. **Deduplication.** Retries use the same operation ID. A unique (church, occurrence, member) constraint converges simultaneous check-ins. Keep the earliest plausible observed check-in (tie-break stable operation ID), preserve audit for corrections and never override a manual correction silently.
6. **Master data conflicts.** Server is authority for members/services in managed mode. Compare base revision; stale edits return structured conflict payload and enter review queue, not silent last-write-wins. Disable check-in for deleted/inactive members and canceled services after receiving valid updates; flag stale offline attempts for review. Bootstrap/repair if cursor expired.
7. **Consent/revocation.** Local revocation immediately disables match and deletes local template material. It queues a high-priority revocation operation. Managed devices receiving revocation purge template/cache and reject future verification; disconnected devices cannot know a remote withdrawal immediately. Use a proposed short biometric-policy validity window (e.g. 24h; approve in ADR), show refresh warning, disable biometric check-in on expiry and retain QR/manual path. Standalone policy and revocation are administered on that device; no pretend remote control.
8. **Clock integrity.** Client time can be wrong: retain observed_at, server_received_at, clock offset estimate and flagged outlier status; never mutate past records based solely on device clock. Use service occurrence ID rather than date alone. Warn on suspicious clock jumps; allow staff correction with audit.
9. **Resilience.** Exponential backoff with jitter, bounded batch/timeouts, transient vs permanent failure classification, no data deletion on network error, no duplicate record creation on retries. Protect sync from concurrent workers. Foreground sync on launch/resume/manual action; best-effort background jobs; clearly surface last success and pending count.
10. **Versioning.** Version event schemas; server accepts documented compatibility window, responds to unsupported versions without destructive retries; migration plans include rollback/forward repair. Never sync sensitive template payloads under general member or attendance events.
11. **Recovery.** Encrypted backup includes appropriate database data and schema version; restore to approved device/tenant, validate integrity before import. Key material is handled separately; test restore/rotation and define when re-enrollment is required. Do not promise that OS backups automatically protect or restore templates.

### Proposed API endpoints (online/managed mode only)

All paths prefix `/api/v1`; scope from authenticated claims/device registration, never trust caller-supplied church ID alone. Final request/response shapes and error codes live in OpenAPI. Use stable IDs, pagination, validation and request correlation IDs.

| Method/path | Purpose |
| --- | --- |
| POST /auth/session, POST /auth/refresh | Staff authentication and token refresh |
| POST /devices/pair, POST /devices/{id}/revoke | Controlled pairing and device access revocation |
| GET /devices | Device inventory/status |
| GET/POST /members, GET/PATCH /members/{id} | Staff-scoped member management; optimistic revision |
| POST /members/{id}/consents, POST /members/{id}/consents/revoke | Consent event and withdrawal (no template payload) |
| GET/POST /service-schedules | Recurring schedules |
| GET/POST /service-occurrences | Occurrence query/create |
| GET /attendance, POST /attendance/{id}/corrections | Report query and authorized corrections |
| POST /sync/push, GET /sync/pull, GET /sync/bootstrap | Durable sync with per-operation status and cursor |
| GET /reports/attendance, GET /reports/attendance.csv | Scoped reports with export authorization |
| GET /health (minimal), private /metrics | Liveness/readiness and operations telemetry |

## 7. Security, privacy and operational baseline

**Before enrolling real people, obtain church approval, conduct privacy impact review, confirm Philippine privacy obligations and applicable consent/retention policies with qualified personnel. This blueprint is engineering guidance, not legal advice.** Treat religious participation and biometric data as highly sensitive.

- Roles: local admin, church admin, pastor/reports (read only as approved), volunteer/registrar, kiosk device. Least privilege; server/admin authorization cannot be inferred from UI visibility.
- Permissions: volunteers create minimal members/visitors and check-ins; enrollment requires assigned permission and explicit consent. Reports and exports restricted; pastors only see necessary authorized reports, not templates.
- Strong local credentials, rate limiting, screen auto-lock and staff-only kiosk exit. Use vetted password-hashing library and platform key storage, no plaintext passwords or shared hardcoded PIN. Prevent kiosk escape through app navigation; use managed-device tools if required.
- Evaluate whole-database encryption compatible with Drift/SQLite on Android/iOS; where necessary use additionally authenticated encryption for biometric blobs. Do not treat ordinary SQLite as encrypted. Keys generated securely and protected by Keystore/Keychain; no secret in source or default backups.
- Device enrollment/revocation, bounded offline authorization, scoped credentials, encrypted TLS (including LAN), no cleartext fallback, strict CORS/CSRF as applicable, validated payloads, output encoding and dependency scanning.
- No camera captures in logs, analytics, crash reports or backup unless reviewed and explicitly necessary; default no raw face photos retained. No cross-tenant gallery matching. Separate biometric data from standard reporting.
- Retention setting approved during church onboarding; support deletion and consent withdrawal including encrypted backups' expiry and offline limitations. Plan lost-device response and key rotation; don't claim remote wipe of disconnected hardware.
- Audit sensitive actions (role changes, enrollment/revocation, export, correction, pairing, restore). Avoid logging religious attendance details or personal data unnecessarily; limit audit access.
- Face verification metrics must include false accept/reject rates, liveness spoof testing, lighting/device variation and uncertainty. Never equate match confidence with identity proof. No production biometric rollout without a reviewed measured evaluation and a reliable alternative.
- Document applicable privacy notice, opt-in and alternative attendance methods; make opt-out easy; no children biometrics during MVP.

## 8. Phase-by-phase Codex prompts and delivery gates

The global prompt in Section 2.2 applies to every prompt below. Each phase requires actual implementation evidence or explicitly identifies that it is a design-only phase. Stop at failed gates.

### Phase 00 — Product discovery and repository governance
**Role:** Senior Product Architect + Technical Lead.  
**Depends on:** None.  
**Deliver:** AGENTS.md, requirements, PROJECT_STATE, test-matrix skeleton, milestone plan, risk register, supported-device proposal and backlog.

**Codex prompt:**
> Act as a Senior Product Architect and Technical Lead. Translate Sections 1–2 into numbered requirements with acceptance scenarios. Separate standalone MVP, managed multi-device release, and future modules. Define church roles, adult opt-in face check-in, membership/visitor registration, worship services, attendance rules, offline semantics, accessibility, export and backup. Inspect existing repository and preserve its structure if compatible. Create the governance artifacts and clearly mark assumptions plus required church approvals. Do not implement application code yet. Define pilot success measures and a testability plan, including non-biometric check-in and approval of biometric rollout.

**Gate:** Every MVP capability maps to a requirement ID and an acceptance test; privacy boundaries and open decisions are documented and reviewed.

### Phase 01 — System, data and security architecture
**Role:** Senior Software Architect / Security Architect.  
**Depends on:** 00.  
**Deliver:** Architecture diagrams, ADRs, module interfaces, data dictionary, schema/index plan, initial OpenAPI, sync and biometric contracts, threat model.

**Codex prompt:**
> Act as a Senior Software Architect with expertise in distributed offline-first systems, Flutter and Java. Design the standalone architecture first, then optional LAN/cloud topology, using Sections 3–7 as constraints. Document module ownership, trust boundaries, local authority vs server authority, encryption and keys, device lifecycle, outbox/inbox transactions, ID strategy, deterministic occurrence IDs, tenant isolation, conflict matrix, deletion/revocation and schema versioning. Specify data contracts and interface error/state diagrams before code. Assess actual supported tooling and license constraints, and propose ADRs for uncertain choices. Avoid microservices and unnecessary cloud dependencies.

**Gate:** Walk through a live service, airplane mode, simultaneous check-in, crash before commit, stale consent, lost device and restore; all have documented correct behavior, not vague success claims.

### Phase 02 — UI/UX and accessible design
**Role:** Senior UX Researcher, Product Designer and Accessibility Engineer.  
**Depends on:** 00–01.  
**Deliver:** Design system, screen map/wireframes, flows, component states, content guide and responsive prototypes or approved visuals.

**Codex prompt:**
> Act as a Senior UI/UX Designer experienced in church operations and tablet kiosks. Research contemporary accessible attendance and membership workflows using approved sources when available, then design an original interface. Make it warm, professional and human-designed: clear typography, consistent hierarchy, purposeful whitespace, restrained color, useful labels. Map every screen in Section 5 including offline, conflict, camera denied and manual alternatives. Design mobile portrait, tablet portrait/landscape, kiosk fullscreen and administrative web. Make private enrollment and deliberate verification distinct. Define tokens, layout rules, touch targets, focus/keyboard and screen-reader behavior. Produce reusable components/wireframes and record design decisions; no fake production data.

**Gate:** Reviewed flow from offline setup to QR/manual check-in and face opt-in; screen states and navigation defined; layouts meet target sizes and accessibility review.

### Phase 03 — Flutter foundation, local database and configuration
**Role:** Senior Flutter Engineer + Database Engineer.  
**Depends on:** 01–02.  
**Deliver:** Runnable phone/tablet shell, routing, dependency injection, typed migrations, repositories, local transaction and encryption proof, CI smoke check.

**Codex prompt:**
> Act as a Senior Flutter Engineer and Database Engineer. Build the app foundation according to accepted ADRs. Use feature boundaries, configured environment adapters, typed Drift schema/migrations, platform-secured keys and an actually supported database encryption implementation or stop on encryption feasibility. Create camera/recognition interfaces with a clearly labeled fake for tests, local audit/outbox abstractions and deterministic clocks/IDs for unit tests. Provide adaptive navigation and design tokens. Prove clean install, offline launch, data persistence, migration and crash-safe transaction behavior; add automated tests and documented build commands.

**Gate:** App runs on Android phone/tablet emulator without network; encryption verified using implementation-level and device tests; database migration/rollback strategy tested. No real biometric data yet.

### Phase 04 — Offline onboarding, authorization and registration
**Role:** Senior Flutter Engineer + Application Security Engineer.  
**Depends on:** 03.  
**Deliver:** Offline setup, staff unlock, role permissions, membership/visitor CRUD, consent management, QR and manual member lookup.

**Codex prompt:**
> Act as a Senior Flutter Engineer specializing in secure local-first apps. Implement standalone setup, unique church identity, admin setup/recovery workflow, strong local authentication, lockout, session timeout and restricted staff routes. Implement minimal member/visitor registration, stable local IDs, duplicate candidate review, search, status changes, opaque QR and consent policy/version record. Keep QR/manual available without biometric enrollment. Use repositories and transactional writes. Protect screens, exports and enrollment by role; no plaintext credentials. Test first launch and registration in airplane mode, duplicate IDs, admin recovery, wrong credentials and consent withdrawal.

**Gate:** Staff can set up and register an adult offline, can decline biometrics, and cannot access privileged actions when unauthorized.

### Phase 05 — On-device recognition feasibility (real hardware POC)
**Role:** Senior Computer Vision / Mobile ML Engineer.  
**Depends on:** 03–04.  
**Deliver:** Model card, license/provenance evidence, platform adapter selection, pinned preprocessing and evaluation plan; isolated POC only.

**Codex prompt:**
> Act as a Senior Computer Vision Engineer. Evaluate licensed mobile detector and face embedding models and a compatible offline runtime on the target Android device; separately assess iOS compatibility. Verify distribution rights for every model/runtime, provenance, hashes and platform support. Demonstrate in an isolated POC that model files are bundled, inference does not require network, camera resources are released, embeddings match stable preprocessing conventions, and memory/latency is measured. Define input alignment, normalization, embedding dimension, distance metric, model version and incompatible-template behavior. Design liveness and quality gates and an uncertainty outcome. Use synthetic fixtures and explicitly consented adult pilot samples only through approved private procedures; never commit actual biometric data. Report measured results and limitations, not guessed percentages. If no safe supported option, leave face disabled and continue QR/manual MVP.

**Gate:** License approved, POC measured on representative physical Android hardware, offline inference confirmed, liveness feasibility documented. No production facial feature if gate fails; iOS has independent verification.

### Phase 06 — Enrollment and intentional offline face verification
**Role:** Senior Mobile ML Engineer + Privacy Engineer.  
**Depends on:** 04–05 (approved POC).  
**Deliver:** Consent-controlled face enrollment, versioned encrypted templates, camera quality/liveness handling, 1:1 verification, revocation and fallback.

**Codex prompt:**
> Act as a Senior Mobile ML and Privacy Engineer. Implement the accepted biometric-engine contract. Start capture only after intentional enrollment or verification. Reject multiple faces, low quality, expired consent, unsupported liveness, unknown model and ambiguous results. Enroll authorized consenting adults with appropriate sample quality, encrypted device-scoped templates and no retained frames; ensure camera cleanup and temporary buffers minimized. Support member-selected 1:1 verification and calibrated decision thresholds based on approved evaluation, not online examples or arbitrary confidence numbers. Enforce consent revocation and template version incompatibility, tests for denied camera permission and spoof attempts, and safe QR/manual alternative. Never add passive or crowd recognition.

**Gate:** Complete enrollment and verification without network on physical device; no retained raw imagery; withdrawn/expired/incompatible templates rejected; measured false accept/reject and spoof results reviewed before enabling real use.

### Phase 07 — Worship service scheduling and attendance
**Role:** Senior Domain-Driven Design Engineer.  
**Depends on:** 04, 06 for optional face route.  
**Deliver:** Schedules, concrete occurrences, transactional check-ins, corrections, local attendance report.

**Codex prompt:**
> Act as a Senior Domain-Driven Design Engineer. Implement worship service templates, recurring occurrence generation with stable identities and timezone-aware display, service selection/open/close/cancel rules. Implement check-in use case shared by face, QR and manual paths, canonical uniqueness, durable transaction/outbox and minimal audit. Handle duplicate attempts, overnight services, wrong service/date, device restart, role-gated corrections with reasons and exportable local history. Build tests with deterministic clocks, simultaneous requests, duplicate taps and transaction failure. Do not report success until commit and do not automatically mark non-attendees absent.

**Gate:** Attendance survives airplane mode, app crash/restart and repeated taps; one canonical record per member/occurrence; service/clock edge cases tested; corrections auditable.

### Phase 08 — Tablet kiosk and staff mobile experience
**Role:** Senior Flutter UI Engineer / Interaction Designer.  
**Depends on:** 02, 04, 06–07.  
**Deliver:** Responsive kiosk, staff/registration experience, kiosk guard, accessible alternatives, operational status.

**Codex prompt:**
> Act as a Senior Flutter UI Engineer and Interaction Designer. Implement the approved responsive tablet and phone flows. Allow a volunteer to select a service and enter restricted kiosk mode, then show neutral welcome, intentional QR/manual/face sequence, short success/duplicate feedback and automatic UI reset. Protect staff-only exit and avoid member lists, biometric scores, unsolicited camera capture or sensitive logs. Keep offline status and error recovery obvious without blocking valid local attendance. Implement permission denied, poor lighting, multiple faces, timeout and camera recovery states. Verify layouts at target sizes and font scales, touch targets, screen-reader labels and long names. Keep animations unobtrusive.

**Gate:** Real tablet can operate without internet, kiosk exits require staff authorization, camera stops on background/navigation, QR/manual route remains usable.

### Phase 09 — Durable offline sync and conflict resolution
**Role:** Senior Distributed Systems Engineer.  
**Depends on:** 01, 03–08.  
**Deliver:** Protocol version, client sync state machine, mock server/contracts, pairing client, retry/conflict/revocation/repair tests.

**Codex prompt:**
> Act as a Senior Distributed Systems Engineer. Implement local outbox/inbox and foreground-first synchronization against contracts/sync-protocol.md, using a deterministic in-process/fake server until Phase 10. Implement authenticated device pairing flow, scoped staged bootstrap, stable operation IDs, atomic acknowledgement and cursor advancement, conflict review, retries/backoff and protocol version negotiation. Apply explicit deduplication and clock rules; no silent last-write-wins for master data or correction. Enforce priority consent withdrawal and offline biometric policy expiry; never transmit templates in ordinary events. Test network flapping, lost acknowledgement, duplicate/reordered delivery, process death, expired cursor, two-device duplicate check-ins, clock skew and stale authorization. Document any simulated parts.

**Gate:** Contract tests show no lost canonical records or duplicate attendance across replayed scenarios; pending/conflict/error states visible; fake integration explicitly labeled.

### Phase 10 — Spring Boot managed backend and PostgreSQL
**Role:** Senior Java/Spring Boot Architect + Backend Engineer.  
**Depends on:** 01, 09.  
**Deliver:** Real REST API, PostgreSQL migrations, module security, sync server, service management, integration tests and local container setup.

**Codex prompt:**
> Act as a Senior Java 21 and Spring Boot Backend Engineer. Build a feature-oriented modular monolith, supported dependency pins, Flyway schema, transaction boundaries, scope-checked repositories and role/device authorization. Implement OpenAPI contracts, credential/token rotation, controlled pairing, bootstrap/push/pull, atomic applied-operation idempotency, canonical attendance uniqueness, conflict objects, revocation events, cursor pagination and reports. Validate tenant IDs from trusted context, refuse cross-church IDs, enforce server authorization and rate limits. Keep model inference and face templates out of the server by default. Use Testcontainers with PostgreSQL for real migration, concurrency, sync replay and tenant-isolation tests. Provide Docker Compose for development; no hardcoded secrets.

**Gate:** Mobile against real API (not mocks) syncs offline attendance, handles duplicate/retry/conflict, and rejects cross-tenant/device-revoked requests. Document compatibility and observed test results.

### Phase 11 — Next.js dashboard, church administration and reports
**Role:** Senior Full-Stack Engineer + UX Engineer.  
**Depends on:** 02, 10.  
**Deliver:** Responsive authorized web portal, member/service administration, attendance filters and corrections, scoped exports and device status.

**Codex prompt:**
> Act as a Senior Full-Stack Engineer specializing in Next.js, TypeScript and Spring Boot integrations. Build dashboard screens using accepted design tokens and the actual OpenAPI client. Show real service counts, attendance trends, first-time visitors only if supported by data, last synchronization and pending/stale-device caveats. Implement scoped member/service management, attendance filtering/correction, export authorization and accessible table states. Use server-backed session security, content validation and least privilege. Do not show raw biometric data or automatically identify members for pastoral action. Add Vitest and Playwright tests including empty/forbidden/error states and real API integration. Keep standalone mobile operation independent.

**Gate:** Dashboard data aligns with synchronized transactions, all reports are tenant scoped, UI is responsive, and correction/export access is verified end to end.

### Phase 12 — Privacy, security and backup hardening
**Role:** Senior Security Architect + Privacy Engineer + SRE.  
**Depends on:** 04–11.  
**Deliver:** Threat model closure, encryption/key review, permission tests, audit policies, retention/revocation workflow, encrypted backup and restore drill.

**Codex prompt:**
> Act as a Senior Security Architect, Privacy Engineer and SRE. Audit the actual app, server, browser portal and deployment design against Section 7. Verify encryption at rest and key accessibility on device, token lifecycle, offline authorization expiration, kiosk escape controls, consent withdrawal, deletion and backup retention, TLS, tenant isolation, secure logs, dependency/model licenses and app permission disclosures. Implement backup/restore with versioning and integrity validation; explicitly document re-enrollment need when keys cannot be restored. Simulate stolen device, compromised volunteer, network outage, revoked consent, accidental export and corrupt restore. Add security tests, fix critical/high issues, and list unresolved findings with owners. Obtain relevant church/privacy review before use with real data.

**Gate:** No known unresolved critical/high release-blocking issue; restore tested; privacy approval and biometric evaluation review recorded. Otherwise disable affected feature or block release.

### Phase 13 — Full quality assurance and performance validation
**Role:** Senior QA Automation Architect / Mobile Performance Engineer.  
**Depends on:** 03–12.  
**Deliver:** Traceable automated suites, physical-device test report, load/latency measurements, regression evidence, pilot acceptance scenarios.

**Codex prompt:**
> Act as a Senior QA Automation Architect and Mobile Performance Engineer. Convert requirements into reproducible tests for domain, SQLite, Postgres, API, Flutter widgets/integration, Playwright and physical-device camera workflows. Run real CI commands and report actual pass/fail/skip. Use synthetic member data and non-biometric fixtures; approved consenting adult biometric evaluation stays outside repository. Exercise airplane mode for an entire service, app termination before/after commit, device clock changes, restart, low battery, storage full, denied permissions, model missing, offline backup, 2–3 device conflicts and re-pairing. Measure actual camera verification latency, local check-in latency, memory, database size, sync backlog recovery and accessibility on representative hardware. Verify iPad/iPhone independently if in release scope. Fix blockers; do not fabricate performance or claim iOS success from Android builds.

**Gate:** Critical paths pass, no data loss/duplicate defects in tested scenarios, approved biometric evaluation passes its separately defined limits, known issues and hardware coverage documented.

### Phase 14 — CI/CD, deployment and operations
**Role:** Senior DevOps Engineer / Site Reliability Engineer.  
**Depends on:** 10–13; standalone app package may be prepared earlier once local security gates pass.  
**Deliver:** CI, signed build process, environments, Docker deployment, TLS, backups/restore, observability and runbook.

**Codex prompt:**
> Act as a Senior DevOps Engineer and SRE. Create reproducible builds, GitHub Actions CI (or existing approved system), lint/test gates, dependency/secret scans and artifact manifests. Package signed Android builds and document approved iOS signing/distribution process with macOS/Xcode; do not publish or handle real credentials without authorization. Build a staging Docker Compose stack for Spring Boot, PostgreSQL, Next.js and TLS reverse proxy; use internal DB networking, persistent volumes, health checks, least privilege, secret injection, backups, restore validation and safe Flyway migration strategy. Provide separate standalone install, LAN deployment and hosted VPS runbooks. Include environment templates, configuration validation, update/rollback, log rotation and metrics with no sensitive telemetry. Dry-run staging deployment, migrations and rollback; require manual approval before production or store submission.

**Gate:** Repeatable release artifact built and validated; setup from clean device documented; staging smoke test/restore/rollback proven; production approval and signing requirements explicit.

### Phase 15 — Church pilot, release and iteration
**Role:** Senior Technical Product Lead + Release Manager.  
**Depends on:** 12–14.  
**Deliver:** Limited pilot, training, release checklist, incident/feedback process, go/no-go evidence and next backlog.

**Codex prompt:**
> Act as a Senior Technical Product Lead and Release Manager. Prepare a pilot for one consenting church, ideally one service/campus and one supervised Android tablet plus a staff phone. Confirm device compatibility, church privacy approval, opt-in notices, QR/manual option, backup and incident procedure. Start with QR/manual; enroll opted-in adults only after biometric gate approval. Train volunteers on setup, service selection, failed recognition, duplicate attendance, withdrawal and offline recovery. Compare pilot attendance against authorized reference counts and collect non-sensitive usability/latency/accuracy data. Document actual findings, go/no-go status, support runbook, known limitations, escalation path and prioritized improvements. Do not auto-deploy or claim church acceptance without evidence.

**Gate:** Church owner approves; privacy and security gates passed; volunteer can complete offline workflow; backup/recovery demonstrated; measured acceptance targets satisfied. If face verification does not pass, ship a QR/manual-only MVP rather than forcing biometric use.

## 9. Test strategy and proposed acceptance targets

Targets are pilot proposals and must be tuned and measured in Phase 13; face matching thresholds must be calibrated separately from performance targets.

| Area | Proposed target / test |
| --- | --- |
| Offline | Full service in airplane mode (registration, check-in, reports, restart), zero dependency on WAN |
| Persistence | 0 lost committed check-ins; terminate at transaction boundaries |
| Duplicates | One canonical row per church + member + occurrence even after retries, multi-device concurrency |
| Local save | p95 under 500 ms after verification decision on representative device (exclude camera/inference) |
| Face experience | Proposed p95 end-to-end verification under 3 seconds on chosen device, measured not guaranteed |
| Scale fixture | 1,000 synthetic members; 10,000 attendance records; 500-record reconnect backlog; profile and tune on hardware |
| Accuracy | Document false accept/false reject rates, uncertainty and spoof outcomes with approved evaluation sample; agree release criteria BEFORE evaluation |
| Encryption | Inspect physical DB files/backup for unauthorized plaintext; review key protection and restore process |
| Revocation | Local immediate; managed receive-and-apply priority; expired policy disables face; manual/QR still works |
| Security | Cross-tenant read/write/export rejected; unauthorized corrections/role change rejected; no critical/high release blockers |
| Accessibility | Keyboard/screen-reader web, tablet/phone orientation/font scale, touch target and high-contrast checks |
| Migration | Upgrade from prior supported version; validate data and restore/forward repair |
| Reporting | Reconcile service counts against canonical rows and explicit correction status, indicate sync staleness |

Real-device matrix: budget/midrange Android phone, Android tablet, target iPhone/iPad before their release, varied lighting, camera orientations and screens. Do not rely exclusively on emulators. CI test fixtures cannot establish biometric accuracy.

## 10. Release and deployment checklist

### Standalone app (first release)
- [ ] Obtain church approval and approved notices/retention/alternative process.
- [ ] Select/test supported Android devices; bundle verified model and licenses only if biometric feature enabled.
- [ ] Produce signed release build with documented install/update method; keep signing material outside Git.
- [ ] Test offline first launch, local setup, member registration, QR/manual check-in, reporting, backup and recovery.
- [ ] Test face workflow on approved devices; keep disabled if model/evaluation/privacy gate fails.
- [ ] Restrict kiosk and secure device physically (screen lock, managed settings as appropriate).
- [ ] Document encrypted local backup and key recovery/re-enrollment process.
- [ ] Pilot on one service before adding devices.

### LAN or hosted managed release (after standalone)
- [ ] Choose authorized host, configurable DNS/address and trusted TLS. LAN-only installation must work without WAN.
- [ ] Docker Compose production profile: reverse proxy, API, admin web, internal PostgreSQL network, persistent volumes.
- [ ] Provision secrets through secure environment/secret storage. Never expose PostgreSQL publicly.
- [ ] Configure certificate renewal (including trusted LAN certificates), firewall, restricted admin/maintenance access and readiness.
- [ ] Apply reviewed migrations on staging; create verified encrypted pre-migration backup.
- [ ] Pair devices with short-lived enrollment grants; verify offline and reconnect behavior.
- [ ] Configure backup schedule/retention, restore drill, alerts on service health, disk, backup success and sync backlog without personal payloads.
- [ ] Document release versions, migration compatibility, rollback/forward repair, and incident owners.
- [ ] Obtain approval before public deployment or app store submission. Confirm store/privacy disclosures and device-specific signing.

**Proposed configuration inventory:** CHURCH_DEFAULT_TIMEZONE, API_BASE_URL, APP_ENV, DATABASE_URL, server auth signing/rotation secret references, certificate paths, backup destination, sync protocol version, offline policy expiry, feature flags. Names are illustrative; define actual configuration in the implementation and avoid secrets in example files. The standalone app needs no API_BASE_URL to operate.

## 11. Suggested delivery schedule

Indicative 10–16 weeks for a focused small team, with hardware and consent-based evaluation availability affecting the schedule; not a commitment.

| Milestone | Phases | Suggested order |
| --- | --- | --- |
| Discovery and design | 00–02 | Weeks 1–2 |
| Offline app foundation and registration | 03–04 | Weeks 3–4 |
| Camera POC and face verification | 05–06 | Weeks 5–7 |
| Attendance and kiosk | 07–08 | Weeks 7–8 |
| Standalone hardening/pilot preparation | relevant 12–15 gates | Weeks 8–10 |
| Optional managed sync/backend | 09–10 | Weeks 9–12 |
| Browser administration | 11 | Weeks 11–13 |
| Integrated security, QA and deployment | 12–14 | Weeks 13–15 |
| Limited pilot and release | 15 | Week 16+ |

QR/manual standalone can be released before managed sync and before biometrics if the relevant standalone security/QA/deployment gates are met; never mark all integration gates complete prematurely. A solo engineer may need longer, particularly for mobile native integrations, real-device testing and compliance review.

## 12. First prompt to paste into Codex

> Act as a Senior Software Architect and Technical Lead responsible for the end-to-end development of OneFlock, an offline-first church attendance application for mobile phones and tablets with optional managed sync and a web admin portal. Read docs/OneFlock-Development-Blueprint.md completely, including the scope, architecture, privacy boundaries and global execution protocol. Inspect the repository before making changes. Execute Phase 00 only. Create or update AGENTS.md, docs/requirements.md, docs/PROJECT_STATE.md, docs/test-matrix.md, the risk register and a prioritized backlog. Assign requirement IDs and map acceptance tests. Do not write application code, invent dependencies, claim tests were run, or start Phase 01. Document assumptions and blockers. Present the proposed decisions for my review and wait for approval before architecture implementation.

### Phase continuation prompt template

> Act as the senior engineer assigned to Phase [NN] in docs/OneFlock-Development-Blueprint.md. Read AGENTS.md, the blueprint, PROJECT_STATE.md, the latest ADRs, relevant contracts, and existing source/tests. Confirm prerequisite gates using actual evidence. Execute only Phase [NN] according to its prompt and global execution protocol. Run the required tests and report actual evidence; update dependent documents/contracts and PROJECT_STATE.md. Stop if blocked or if a required gate is not met. Prepare the next phase handoff for my review, but do not start it without approval.

---

**Build principle:** start with a trustworthy offline attendance flow, then add a carefully evaluated face verification option, followed by multi-device synchronization. Every added feature must preserve the ability to check in without internet and without sharing biometric data.

