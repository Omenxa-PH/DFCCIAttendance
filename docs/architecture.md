# OneFlock system architecture

**Phase 01 · Accepted design direction · 27 December 2026**  
D00 accepts release boundaries. This document proposes engineering decisions. No service, schema or runtime exists. [Requirements](requirements.md) · [Data model](data-model.md) · [Threat model](security-privacy.md) · [Tooling evidence](tooling.md)

## One device first

The operator selects a concrete occurrence and supervises check-in. The attendee chooses a route. The same local attendance operation serves all routes. A manual check-in needs no camera, model, second device, server, network clock, cloud identity or remote configuration. A successful save means durable local acceptance. The church can finish an entire service in airplane mode.

```mermaid
flowchart LR
    Person[Attendee] --> Kiosk[Restricted kiosk]
    Staff[Authorized staff] --> StaffUI[Staff workspace]
    subgraph Device[One authorized mobile device]
      Kiosk --> Use[Scoped application operations]
      StaffUI --> Use
      Use --> Policy[Identity, consent and service rules]
      Use --> Attend[Attendance and correction]
      Use --> Report[Reports, CSV and recovery]
      Use --> Camera[Deliberate QR or gated 1 to 1]
      Camera --> Vault[Device-only template vault]
      Attend --> Local[(Encrypted local records)]
      Policy --> Local
      Report --> Local
      Keys[Platform key store] --> Vault
      Keys --> Local
    end
    Report -->|Protected archive| Custodian[Church backup custodian]
    Report -->|Approved CSV| Recipient[Authorized recipient]
```

The public kiosk is an untrusted input boundary. It gets short-lived results for the current interaction and a staff-help action. Directory, history, enrollment and export are staff operations. Any route transition, lock or timeout drops sensitive state. QR scanning and face verification own the camera exclusively and separately. Device storage, export destinations and backup custody are distinct trust boundaries.

## Ownership and interfaces

The proposed Flutter client has UI, application, domain and adapter layers within features. UI never accesses storage, camera or HTTP directly. The optional server is one modular application with module-owned repositories. Cross-module queries use scoped interfaces or read projections. Names below describe contracts, not installed packages.

| Owner | Input → result | Rule and test link |
| --- | --- | --- |
| Identity and tenancy | Unlock or grant plus device context → scoped actor or denial | Derive church, campus, expiry and permissions internally. Recheck at mutation. T01–T03 |
| Membership | Minimal profile or supervised lookup → stable person reference, duplicate review or no selection | No directory response to kiosk. Staff confirm namesakes. T04–T07 |
| Services | Schedule and period → occurrence snapshots. Selection → eligible occurrence or reason | Church-local time and stable IDs follow [ADR-0002](decisions/ADR-0002-authority.md). T08–T10 |
| Consent | Eligibility, current grant and intended use → short-lived permission or denial | Versioned, scoped, revocable, checked again at commit. T25–T26, T30 |
| Biometric adapter | One authorized subject and interaction → single-use proof or fallback | No attendance authority. [Engine contract](../contracts/biometric-engine.md). T27–T31 |
| Attendance | Scoped actor, person, occurrence, method, confirmation and optional proof → saved, duplicate, blocked, review or retry | Owns canonical uniqueness, correction and atomic write. T11–T14 |
| Reporting | Scoped filters and grant → effective rows, totals or sanitized export | No biometric joins. Report freshness and unresolved counts separately. T18–T19, T39 |
| Operations | Authorized retention, audit, backup or restore request → protected evidence or quarantine | Maintain custody outside the kiosk. T20–T24, T40 |
| Sync | Committed operations and cursor → receipts, projected changes or disputes | Only on paired devices. No camera or template access. T32–T38 |

Provide substitutable time, ID, transaction, connectivity, storage fault and verification interfaces for testing. A simulated adapter cannot qualify a release. Use semantic status text, focus restoration and staff assistance for every outcome including duplicate, expiry and storage errors (T15–T17).

## Local commit and failure boundaries

```mermaid
sequenceDiagram
    actor Staff as Supervised participant
    participant UI as Restricted flow
    participant A as Attendance
    participant DB as Local store
    Staff->>UI: Select person and confirm occurrence
    opt Approved face route only
        UI->>A: Present short-lived proof for selected person
    end
    UI->>A: Confirm intentional check-in
    A->>DB: Begin write and revalidate scope, person, service and consent
    alt Invalid, changed or withdrawn
        DB-->>A: Reject without attendance
        A-->>UI: Explain safe alternative or return to staff
    else Existing key
        DB-->>A: Preserve effective state and corrections
        A-->>UI: Neutral duplicate or staff review
    else New valid check-in
        A->>DB: Attendance, minimal audit, managed outbox if paired
        alt Commit acknowledged
            DB-->>A: Durable result
            A-->>UI: Saved locally and pending if paired
        else Failure or interrupted acknowledgement
            A-->>UI: No success, reread key after recovery
        end
    end
```

Serialize local mutations. Never hold a transaction open for camera, human input or network calls. A crash before commit rolls everything back. After an ambiguous commit, look up the same canonical key. A committed record returns duplicate on retry. An absent record needs renewed confirmation and fresh face permission if relevant. Never regenerate a withdrawn proof.

## Optional managed deployment

```mermaid
flowchart LR
    subgraph Devices[Separate device trust domains]
      A[Tablet plus local outbox]
      B[Phone plus local outbox]
    end
    A -->|Authenticated TLS| Edge
    B -->|Authenticated TLS| Edge
    Admin[Online browser] -->|HTTPS| Web[Admin portal]
    Web -->|Scoped staff session| Edge
    subgraph Authority[One selected LAN or hosted authority]
      Edge[Trusted endpoint] --> API[Modular API]
      API --> DB[(Private PostgreSQL)]
      DB --> Backup[Encrypted server backups]
    end
```

- **LAN** uses a configured trusted local endpoint and certificate policy. Local DNS, auth and database must function during WAN loss. Unknown endpoints and certificate failures leave the client offline. Never discover and trust an arbitrary server.
- **Hosted** uses the same versioned [HTTP contract](../contracts/openapi.yaml). An unreachable host leaves authorized work local. No offline browser guarantee. The browser has no database credentials. Server policy applies to every operation.
- **Authority** shifts only at reviewed cutover. One server owns master revisions. The local device owns durable offline observations pending reconciliation. A device never switches between two independent authorities automatically. [Sync protocol](../contracts/sync-protocol.md) defines repair and conflicts.

## Device lifecycle

```mermaid
stateDiagram-v2
    [*] --> Unprovisioned
    Unprovisioned --> Standalone: Offline setup
    Unprovisioned --> Staging: Approved pairing
    Standalone --> Staging: Backup and freeze reviewed import
    Staging --> Active: Valid snapshot and confirmed cutover
    Staging --> Quarantine: Ambiguous authority or failed validation
    Active --> Offline: Network lost
    Offline --> Active: Authorized refresh
    Offline --> Locked: Staff authority expires
    Locked --> Active: Reauthorize and reconcile
    Active --> Quarantine: Device revoked or invalid scope
    Standalone --> Quarantine: Recovery required
    Quarantine --> Staging: Approved managed repair
    Quarantine --> Standalone: Verified local recovery
    Quarantine --> Retired: Custodian decommissions
```

Only the custodian can recover a standalone authority. Managed repair always requires its server. A revoked device cannot convert its cached data into a standalone authority. Loss of face permission alone never locks the staff session. Cutover freeze, revocation and recovery details are in the linked contracts.

## Phase 01 decision walkthroughs

These are expected state transitions for review, not device test results.

| Situation | Decision and observable result | Evidence still required |
| --- | --- | --- |
| Live worship service | Staff open A. A visitor declines face and uses manual registration. One confirmed save counts once. A QR retry is neutral. Closing A stops fresh saves. Filtered CSV counts one. | T04, T06–T07, T10–T12, T18–T19 |
| Airplane mode | S starts cold and completes registration through backup. M with valid staff authority queues changes. Face expiry removes only face. Staff expiry locks restricted work and preserves the queue. | T16, T23, T34 |
| Simultaneous devices | Both may show local acceptance. Server serializes the same canonical key, preserves both receipts and returns one effective record to each device. A reversal remains authoritative. | T35–T36 |
| Crash before commit | Neither attendance, audit nor queued mutation survives. No success. After restart a new confirmation can save once. A crash after commit yields a duplicate on retry. | T13 |
| Stale consent | A revokes locally. B cannot know while disconnected. B blocks at freshness expiry or receipt, purges on receipt and flags contested observations for review. Manual remains available under valid staff authority. | T30, T34, T38 |
| Lost device | Custodian records loss, protects backups and starts incident review. Server rejects a revoked managed device. No remote wipe is assumed. Recover S only after designating one replacement authority. | T20, T24, T33 |
| Restore | Stage authenticated archive, verify scope and reconcile current deletion evidence. On failure quarantine without touching live data. On success rotate device credentials, verify effective totals and reopen with face off. | T22–T24, T40 |
