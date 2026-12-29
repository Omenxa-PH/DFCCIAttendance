# Requirement-to-test matrix

**Planned only. No case has been executed.** Use each [requirement's acceptance scenario](requirements.md) as the expected outcome. Each case below adds a specific stimulus and observation. Verify S again for every enabled B or M configuration. F and G are review cases. [Pilot gates](pilot-plan.md) specify measured release criteria.

**Layers** · U domain unit · I persistence or service integration · UI interface and assistive technology · D physical device · R release, security or human review. A listed layer is planned coverage, never a pass. QA owns traceability, engineers own automated checks, security and privacy leads witness control tests, and the church service lead owns operational acceptance.

## Standalone

| Requirement | Case | Layers | Exercise and inspect |
| --- | --- | --- | --- |
| S01 | T01 | I UI D | Clean install without network, provision, reboot and compare church, campus, device and admin identity. |
| S02 | T02 | U I UI D | Advance a controlled clock through retry and idle limits. Exercise failed and authorized recovery, then try the former credential. |
| S03 | T03 | U I UI R | Sweep each role against allowed and forbidden operations, including direct invocation after grant removal. Check for side effects. |
| S04 | T04 | I UI D | Register a minimal member and visitor offline, skip contact and face, abandon another intake and reopen the directory. |
| S05 | T05 | U I UI | Try a duplicate code, distinct namesakes, edits, conversion and deactivation. Compare historical identity and new eligibility. |
| S06 | T06 | I UI D | Decode a synthetic QR, rotate its token, scan stale and foreign codes, cancel confirmation, then confirm a valid scan. |
| S07 | T07 | UI D R | Deny camera access before launch. Complete one namesake lookup and abandon another using staff help without a card or phone. |
| S08 | T08 | U I UI | Regenerate weekly dates twice, edit future times, add a one-off and compare prior IDs and snapshots. |
| S09 | T09 | U I D | Cross midnight, change device time zone, move the clock backward, then compare UTC, local date, warnings and history. |
| S10 | T10 | U I UI | Exercise just before, at and after each window boundary, two simultaneous services and cancellation between selection and save. |
| S11 | T11 | U UI D R | Mix voluntary, abandoned and idle sessions. Verify only explicit check-ins and inspect the resulting roster for inferred statuses. |
| S12 | T12 | U I D | Race manual and QR saves, double-tap, restart and repeat at another gathering. Compare unique keys and duplicate messages. |
| S13 | T13 | I D | Interrupt before, during and immediately after commit, including full storage and low power. Compare feedback, audit and persisted rows after restart. |
| S14 | T14 | U I UI | Reject missing reason and wrong role. Correct time, reverse wrong occurrence, record correct occurrence and replay original operation. |
| S15 | T15 | UI D R | Try back navigation, rotation, background, resume, timeout and operator exit. Inspect preview release and next-session disclosure. |
| S16 | T16 | I UI D | Run the whole airplane-mode rehearsal in the pilot plan, including empty/error states, restart, offline CSV and recovery. |
| S17 | T17 | UI D R | Complete both alternatives with screen reader, enlarged text, keyboard, reduced motion and rotation. Measure targets, contrast and error announcements. |
| S18 | T18 | U I UI | Seed known member/visitor totals, reversals and another campus. Reconcile reader aggregates and authorized history for each filter. |
| S19 | T19 | I UI R | Export adversarial synthetic values and parse with the intended reader. Compare scoped rows/columns, formula safety, denial, cancellation and audit. |
| S20 | T20 | I D R | Inspect protected storage, locked-device behavior, key separation, caches and diagnostics with unique synthetic markers. Include upgrade from each supported prior version. |
| S21 | T21 | I R | Enumerate sensitive successes and denials, inspect minimum audit fields, try unauthorized reads/edits and review safe failure handling. |
| S22 | T22 | U I D R | Advance retention clock by category, delete a synthetic profile, restore an older archive with and without current deletion evidence, verify expiry and quarantine. |
| S23 | T23 | I D R | Create offline package, verify scope/version and authorized contents, test interrupted backup, confirm prior usable copy and key separation. |
| S24 | T24 | I D R | Attempt wrong tenant, key, damaged and incompatible restores. Compare originals. Restore valid archive to replacement hardware, reconcile, restart and check in. |

## Adult verification

| Requirement | Case | Layers | Exercise and inspect |
| --- | --- | --- | --- |
| B01 | T25 | U I UI R | Try absent, evaluation-only, approved and superseded permissions, including a changed model. Verify both live entry points stay closed outside scope. |
| B02 | T26 | U UI D R | Simulate ineligible, unknown, declined, expired and untrained paths without collecting faces. Assert zero camera calls. Verify versioned opt-in before authorized capture. |
| B03 | T27 | I UI D R | Inject low quality, multiple faces, failed liveness and process death. Inspect residue, then witness approved private enrollment on actual hardware. |
| B04 | T28 | U I D R | Verify only the selected identity is consulted. Exercise authorized genuine and impostor trials offline, including a service closed during comparison. |
| B05 | T29 | UI D R | Exercise permission, model, timeout, uncertain and presentation-attack failures. Observe cleanup and immediate manual or QR completion. |
| B06 | T30 | U I D R | Withdraw mid-match, restart, expire consent, attempt replay and re-enroll under fresh permission. Inspect purge and independent attendance history. |
| B07 | T31 | I D R | Observe camera invocation, idle/background behavior, QR path, network traffic, logs, export and backup with face enabled and disabled. |

## Managed release

| Requirement | Case | Layers | Exercise and inspect |
| --- | --- | --- | --- |
| M01 | T32 | I UI D | Interrupt pairing/import, mix two churches, retry an approved import. Compare IDs, scope and activation point. |
| M02 | T33 | I D R | Disconnect WAN only, then LAN. Reject untrusted connection, revoked device and cross-church reads, writes, exports and restores against the real service. |
| M03 | T34 | U UI D | Advance face and staff validity independently during outage, then refresh. Observe warnings, manual availability, lock and pending preservation. |
| M04 | T35 | I D | Inject lost acknowledgement, concurrent retries, interrupted page, invalid version and stale cursor with a 500-operation queue. Reconcile IDs and pending counts. |
| M05 | T36 | U I D | Reverse upload order across two or three devices, with equal times, skew and a prior correction. Compare canonical results after repeated replay. |
| M06 | T37 | I UI D | Edit the same visitor twice, cancel remotely and deactivate during outage. Inspect review queue, adjudication and final totals. |
| M07 | T38 | U I D R | Isolate one device, withdraw elsewhere, test receipt first and expiry first. Inspect stale attempts, purge, replay and sync payloads. |
| M08 | T39 | I UI R | Use keyboard and screen reader on the portal. Exercise stale, empty, forbidden, error and reconciled states. Compare filtered CSV and authorized corrections with server totals. |
| M09 | T40 | I D R | Force backup failure, restore a prior checkpoint, apply upgrade/repair and reconnect pending devices. Verify alerts, deletion reconciliation and final counts. |

## Scope and governance

| Requirement | Case | Layers | Exercise and inspect |
| --- | --- | --- | --- |
| F01 | T41 | R | Review the backlog and release inventory for P2 dependencies. |
| F02 | T42 | R | Walk an excluded feature request through triage and verify no reuse of attendance data. |
| F03 | T43 | R | Inspect proposed verification scope, configuration and data flows for gallery or transfer paths. |
| G01 | T44 | R | Compare tree and source with handoff. Confirm phase authorization and prerequisite evidence before proceeding. |
| G02 | T45 | R | Sample a proposed change for authoritative compatibility, license, ADR, dependent tests and migration or rollback evidence before adoption. |
| G03 | T46 | R | Inspect pending changes, evidence references, fixtures and authorized operations for sensitive data or unauthorized effects. |
| G04 | T47 | R | Trace every in-scope ID through the phase report. Review missing results, risks, decision status and human sign-off. |

## Testability and evidence

1. Freeze synthetic fixtures with expected identities, occurrences, effective counts and correction history. Include two churches sharing display names and codes, namesakes, inactive members and a midnight service. Use controllable IDs, time, storage faults, permissions, connectivity and verification outcomes. Do not put real records in test fixtures.
2. Test domain rules deterministically. Repeat transaction tests against real storage and managed tests against a real server before release. Emulators, simulated matches and mock sync help exercise failures. They cannot establish device compatibility, accuracy, liveness or actual convergence.
3. Keep expected results independent of the report being tested. Compare a prepared reference ledger to local state after restart, filtered CSV, restored state and, for M, reconciled server and device views. Check counts and identity keys, since a missing person and a duplicate can cancel in totals.
4. Record each run by case and variant, build, device/OS, configuration, data-set revision, date, operator role, steps, expected and actual result, measured values, safe evidence reference, defect, owner and retest. Use **not run / blocked / failed / passed / out of scope** with rationale. Split conditional variants explicitly, e.g. B branches of T03, T15 and T21 stay deferred on S-only runs.
5. At each gate reconcile failed and unrun cases against the [milestone plan](milestone-plan.md). Repeat affected cases after a change and the full critical path before release. Keep sensitive evaluation records outside this repository.

## Phase 01 design review additions

These extensions inherit the parent case status. The [seven architecture walkthroughs](architecture.md) establish expected outcomes only.

| Cases | Additional evidence required before implementation acceptance |
| --- | --- |
| T08–T10, T32 | Reproduce the [occurrence reference](decisions/ADR-0002-authority.md) on mobile and server. Test nonexistent wall times, both folds, edited slots, and a snapshot interrupted at cutover. |
| T13, T20–T24, T40 | Inspect actual encryption linkage and journals, interrupted key rotation, authenticated archive rejection, missing deletion ledger, restore epoch change and retained queue recovery. |
| T25–T31, T38 | Prove no capture before authorization, no cross-session proof reuse, no late callback after withdrawal and no freshness extension from partial sync. |
| T33–T37, T39 | Exercise [HTTP](../contracts/openapi.yaml) scope, field rejection and grant enforcement on the real service. Replay identical and changed bodies under a repeated operation ID. Exercise every [sync error](../contracts/sync-protocol.md) and repair path. |

## Phase 02 design review additions

The [prototype evidence](design/review.md) covers linked sample screens only. Preserve all product cases as unexecuted until their real implementations are tested.

| Cases | Additional acceptance checks |
| --- | --- |
| T01–T07, T10–T11 | Navigate setup, duplicate review, voluntary registration, private namesake selection and QR denial without requiring personal devices or face. Check that cancellation creates no attendance. |
| T12–T17 | Interrupt saving, rotate, background, lock, time out and reset. Verify focus and spoken results in both orientations, with 200% text, reduced motion and keyboard-only access. |
| T18–T24, T39–T40 | Test accessible filter and table labels, freshness warnings, restricted corrections, export cancellation and restore quarantine. Confirm stale information never appears final. |
| T25–T31, T34, T38 | Confirm no default capture. Distinguish enrollment from check-in, exercise voluntary refusal, withdrawal and stale authority, then finish by QR/manual. |
