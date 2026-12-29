# Security and privacy design

**Phase 01 threat model · Proposed controls, no implementation assurance.** Apply the [role baseline](requirements.md), [approval register](approvals.md) and [risks](risk-register.md). Treat religious participation, membership, contact data, consent, templates, exports, credentials and recovery material as sensitive. D02 requires a qualified local privacy assessment before real data. This design cannot establish legal compliance.

## Authorization boundary

Default deny. Each action checks authenticated principal, device, church, campus, current grant, policy and subject state. Never derive authority from a submitted church ID, visible UI or network location. Grant changes and high-risk actions require fresh staff authentication and audit. Managed staff actions require both staff and device authorization. A kiosk delegates a single selected interaction under an authorized supervisor.

| Operation | Allowed scope | Denial behavior |
| --- | --- | --- |
| Setup, staff grants and recovery | Local admin on S, scoped church admin on M. Custodian must hold relevant grant. | Lock, rate-limit and audit. No built-in shared reset. |
| Register, issue QR, open assigned service and assist | Trained registrar or scoped administrator with matching operating grants | No public lookup or unassigned campus |
| Check in | Supervised kiosk or authorized operator, active person, eligible occurrence | Return generic denial or safe help, no record |
| Enroll or revoke | Trained enrollment grant and adult opt-in for enrollment. Staff receive verified withdrawal without requiring face. | Deny capture. Preserve access to withdrawal and alternatives. |
| Review and correct | Scoped administrator. Reporting reader sees permitted aggregates only. | Reject raw records, role escalation and unreasoned edits |
| Export, restore or pair | Explicit export grant to scoped administrator, separately authorized recovery or pairing administrator | No output, no activation and no scope disclosure |
| Review audit | Authorized restricted reviewer only | No volunteer access or edits |

## Threats and containment

| Boundary and event | Required controls | Residual exposure and test |
| --- | --- | --- |
| Public kiosk, stolen QR or mistaken identity | Opaque replaceable QR, supervision, confirmation, staff-only lookup, neutral reset and locked exit | QR possession alone is weak evidence. T06–T07, T15 |
| Compromised volunteer or unattended session | Individual sign-in, throttling, timeout, scoped grants, reauthentication and audit | Authorized users can still observe permitted data. Train and review access. T02–T03, T21 |
| Lost device or copied files | Encrypted database and protected keys, no sensitive notifications or logs, OS backup exclusions, revoke managed credential | Unlocked device exposure persists until lock. No assured disconnected wipe. T20, T33–T34 |
| Capture misuse or stale consent | Gate before capture and at commit, hardware-scoped authorization, priority withdrawal, purge and expiry | Remote withdrawal cannot be instantaneous offline. Explicitly accept delay or disable managed B. T25–T31, T38 |
| Tenant confusion or compromised endpoint | Authenticated TLS even on LAN, trusted endpoint configuration, scope checked before every read, write, cursor and receipt, composite references | Isolate suspect endpoint and deny stale credentials. T32–T35 |
| Browser session misuse | Short-lived sessions, secure HTTP-only cookies where used, request forgery protection, narrow origins, output encoding, reauthentication for sensitive actions and no public caching | Shared workstation risk requires explicit logout and lock. T39 |
| Replay, clock drift or conflicting edits | Stable operation IDs, transaction receipts, revision checks, audit and quarantine | Pending records may be disputed. Label partial totals. T35–T37 |
| CSV disclosure or spreadsheet interpretation | Allow-list fields and recipients, sanitize formula-like values including leading whitespace, quote correctly, protect temporary files and remove on cancellation | Exported files can escape controls. Record custody and expiry. T19 |
| Corrupt archive, missing key or stale restore | Separate recovery custody, authenticated archive, current deletion ledger and staged restore | Missing recovery evidence can prevent safe access. T22–T24, T40 |

## Keys, loss and recovery

1. Generate device-local data keys using vetted platform facilities. Protect the wrapping key with [Android Keystore](https://developer.android.com/privacy-and-security/keystore) or separately verified Apple platform protection. Separate database, per-template, credential and recovery purposes. Never hardcode or log secrets. Protect local credential verifiers using a reviewed [password storage library](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html) and measured parameters. Do not use a shared PIN as the database key.
2. Keep sensitive files, journals, caches and keys outside default backup and transfer paths. Verify [Android backup rules](https://developer.android.com/identity/data/autobackup) on devices. Test locked state, crash diagnostics and app switching. Require explicit encryption verification on open. Failure blocks access and triggers recovery, never an empty replacement database.
3. Rotate under new versioned key references. Stage, verify readability and atomically select the new generation before retiring old material. On interruption retain the last intact generation. Retain archive recovery access only within approved retention. Template destruction must include any usable wrapped copy under device control.
4. For loss, suspend local authority in church records, revoke reachable managed access, preserve safe incident references and identify the last trusted backup and possible unsaved interval. Escalate under D03. Disconnected devices cannot receive revocation immediately. Quarantine any recovered device before reuse.
5. For a standalone replacement, verify custody and archive authenticity, church, epoch, schema, current deletion and withdrawal evidence in isolated storage. Reapply restrictions before exposing records. Reconcile effective counts and corrections, record gaps, issue fresh staff and device credentials, witness the switch and retire the prior authority. Start face disabled. Wrong key, old incompatible version or missing ledger leaves live data intact and restore quarantined.
6. For managed recovery reconcile server epochs, outstanding receipts, revocations, pending operations and client checkpoints per [sync protocol](../contracts/sync-protocol.md). Test a real outage and restore before D09. Restrict recovery files and delete staging copies under D02.

**Audit and response.** Retain only scoped IDs, times, action, result and policy version where required. Keep private reasons in the restricted correction record. Never put contact details, roster payloads, tokens, frames, scores or raw requests in logs, metrics or crash reports. On exposure stop the affected route, contain access, preserve minimal evidence, alert the appointed lead, assess affected records with the privacy reviewer and document remediation and retest before restart.
