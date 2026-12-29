# Logical data model and lifecycle

**Proposed v1 · No migration or database created.** [Architecture](architecture.md) · [Identity rules](decisions/ADR-0002-authority.md) · [Sync](../contracts/sync-protocol.md) · [Security](security-privacy.md)

## Shared conventions

Use opaque UUIDs, bounded text, explicit enums, boolean flags, integer revisions and UTC instants serialized as RFC 3339 with milliseconds and Z. Preserve service zone as an IANA name and local date as YYYY-MM-DD. Never compare formatted local strings to decide windows. IDs are immutable. A question mark means optional. Every mutable master has a revision and status. Revision 0 denotes an unaccepted local creation. The authority increments revisions on accepted changes only.

Every table except church includes church_id. Every entity has a composite key (church_id, id) unless a natural key is stated. Prefix **every** unique key, index and reference below with church_id. Campus-bound data also references the assigned campus. A child must match its parent's church and applicable campus. Validate that an occurrence belongs to the selected campus and the actor has access to it. Use scoped constraints as well as application authorization. Reject unknown scopes without revealing existence.

```mermaid
erDiagram
    CHURCH ||--|{ CAMPUS : contains
    CAMPUS ||--o{ DEVICE : assigns
    CAMPUS ||--o{ SCHEDULE : plans
    SCHEDULE o|--o{ OCCURRENCE : creates
    CAMPUS ||--o{ OCCURRENCE : hosts
    CHURCH ||--o{ PERSON : registers
    PERSON ||--o{ CONSENT : grants
    CONSENT ||--o{ TEMPLATE : permits
    DEVICE ||--o{ TEMPLATE : protects
    PERSON ||--o{ ATTENDANCE : participates
    OCCURRENCE ||--o{ ATTENDANCE : records
    ATTENDANCE ||--o{ CORRECTION : amends
    STAFF ||--o{ CORRECTION : authorizes
```

## Dictionary and access paths

| Entity | Required information and constraints | Key or query index beyond tenant prefix |
| --- | --- | --- |
| church, campus | Name, active status, default zone on church. Stable campus ID even for one site. | Campus status and ID |
| staff, grant | Staff status, role, allowed campus, actions, granted/revoked times, expiry and policy version. Credential verifier isolated from profile data. | Staff, campus, action, expiry |
| device | Campus, mode, authority ID, scoped credential reference, lifecycle state, staff policy expiry, face deadline, last sync time and snapshot epoch. No private key in a profile. | Status, campus, last sync |
| person | Member or visitor, display name, unique normalized code, status, home campus, optional approved contact, registration notice version and recorded agreement time. Conversion preserves ID. | Unique code, search by campus/status/normalized name. Names are nonunique. |
| qr_token | Person, token verifier, issuance and revocation time. Issue a random opaque value and store only its lookup verifier. | Unique verifier, at most one active per person |
| consent | Person, purpose, device scope, notice version, adult eligibility confirmation, recorded_by, grant time, expiry, withdrawal time?, state and generation. No identity documents. | Person, purpose, generation. One active grant per scope. |
| template · local only | Consent, person, device, encrypted material, model and preprocessing identifiers, approved artifact digest, key version, created and expiry times. | Unique active person/device/model. Expiry scan. No cloud copy. |
| schedule | Campus, name, zone, original wall start, duration, recurrence, validity range and check-in offsets. | Campus, status and next slot |
| occurrence | Campus, schedule?, immutable original slot?, service name snapshot, zone, offset, local start date, UTC start/end and open/close timestamps, status. End after start and close after open. | Unique schedule/slot when applicable, campus/local date/start, status/window |
| attendance | Person, occurrence, effective time, method, state, winning operation ID, original observation time, device, revision. Campus derived from occurrence. | Unique occurrence/person across all states. Index occurrence/state/time and person/time. |
| observation | Minimal accepted or disputed attempt, operation ID, device, person, occurrence, method, observed time, received time?, clock estimate?, flag and consent generation? for approved face use. | Unique operation ID per device, occurrence/person/time. No retained rejected camera data. |
| correction | Canonical key, actor, reason code, prior/new status and time, operation ID, base revision and recorded time. Append only. | Occurrence/person/revision, unique operation ID |
| audit | Actor or device, action, scoped reference, outcome, policy version, timestamp, correlation ID. Append only within approved lifetime. | Timestamp, action and scoped reference |
| tombstone | Entity type, ID, deletion generation, effective time and expiry eligibility. No original payload. | Unique type/ID/generation |
| retention_policy | Data class, trigger, duration, action, policy version and approval reference. No assumed retention term. | Unique class/version |
| backup_manifest | Archive ID, schema, church, source authority epoch, snapshot time, deletion watermark, key reference, integrity metadata and outcome. | Epoch and creation time |
| outbox · paired client | Operation ID, kind, subject, version, base revision, dependency IDs, observed time, minimized payload, retry state and next attempt. | Unique device/operation, priority/state/next attempt |
| applied_operation · server | Device, operation ID, request fingerprint, result, entity revision and committed time. | Unique device/operation |
| change_log, checkpoint | Ordered changes by authority epoch and scope, client cursor and last applied generation. | Unique epoch/sequence, checkpoint by device/scope |
| review_case | Subject, submitted and current revisions, restricted references, reason, status, assignee?, adjudication time? and audit link. | Status/type/created time and subject |

## Invariants and lifecycle

- **Attendance.** A supervised confirmation writes the observation, effective record, audit and, only in M, outbox in one transaction. Reject inactive people, unassigned services, canceled occurrences or observations outside [open, close). Record uncertain clock cases for staff review. Count only effective present rows. Never add per-attempt totals.
- **Corrections.** Append an amendment and update the projection with a revision check in one transaction. Reversed rows keep their unique key. Reinstatement requires an explicit authorized correction. Wrong-service moves link a reversal to a confirmed target entry. Stage the pair together or flag unresolved work. Never silently backdate a new entry into a closed occurrence.
- **Deletion.** Disable access immediately, then purge eligible contact, token, consent and profile material under D02. When independent history must remain, replace the person record with a restricted opaque stub without lookup fields and prevent new check-ins. Treat this link as sensitive. Remove dependent historical rows and stubs when their own terms expire. Delete template keys and material on withdrawal. Suppress superseded queued content and propagate the minimum deletion marker. Expire archives and stale replicas under policy.
- **Cleanup.** Evaluate deadlines on launch, before use, after policy refresh and during scheduled maintenance. Block expired access even when physical cleanup is delayed. Retry failed purges and alert the custodian. Retire tombstones and replay receipts only after every eligible replica acknowledges or is retired and all older restorable snapshots are expired or forced through reconciliation. Require fresh bootstrap outside that horizon.
- **Evolution.** Version local schema, server schema, backup format, sync envelope, event body and biometric compatibility independently. Maintain an explicit reader/writer compatibility table per release. Start at design version 1 only. Disable unsupported writers. Back up before migration, stage changes, verify scoped counts, references, corrections, pending IDs and deletion generation, then activate atomically. Use additive server changes before client rollout. On failure keep the original authoritative store or perform reviewed forward repair. Never downgrade past newer writes or discard an outbox. Test T13, T20–T24 and T35–T40 before release.
