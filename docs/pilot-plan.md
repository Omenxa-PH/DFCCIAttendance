# Pilot plan and go/no-go measures

**Proposal only. No device, church, rollout or measurement is approved.** Agree targets and observation methods before rehearsing. The [approvals register](approvals.md) controls live use. Record results against the [test matrix](test-matrix.md) by build and device.

## 1. Rehearse without biometrics

The service lead runs one complete, supervised service in airplane mode on the proposed standalone tablet. Repeat on each proposed standalone hardware class separately. Keep face disabled for the entire rehearsal. Use a synthetic roster of 1,000 people and 10,000 historical attendance records. Reserve new occurrences for the following small control ledger.

| Step | Operator action | Expected result |
| --- | --- | --- |
| 1 | Provision offline, unlock, create a recurring service A and a second gathering B on the same local day. | Two distinct occurrences, both initially empty. Select A explicitly. |
| 2 | Check in member 1 by QR. Repeat by manual lookup. Register visitor 2 without contact or face, deny camera access and check them in manually. | A has two present. Duplicate changes nothing. The visitor needs no phone. |
| 3 | Abandon member 3's lookup. Interrupt their next save before commit, restart, then interrupt the next attempt after commit but before feedback. Retry once more. | Exactly one effective entry for 3. A has three present. No pre-commit success. |
| 4 | Correct 3's wrong service with an authorized reversal and reason, then confirm 3 for B. Replay the old attempt. Close both services. | A has 1 and 2. B has 3. The reversal is visible only to authorized staff. Closed services reject new attempts. |
| 5 | Filter history, export, back up, restore on an approved replacement, restart and compare against the ledger. | Three effective entries across both services, matching identities, service dates and correction trail. A new manual check-in works at a new open occurrence. |

After the ledger, test storage failure, denied export, lost key and deletion reconciliation separately. Keep the primary register intact. Train volunteers on duplicate handling, refusal, accessibility, withdrawal, failed save, wrong occurrence, incident reporting and the approved continuity procedure.

## 2. Decide on a limited QR/manual pilot

**Before a real service** require D01–D06, signed build and recovery evidence, all applicable S cases passed and a staffed alternative. Run one service at one campus. Record voluntary confirmed check-ins only. A second authorized observer keeps an approved minimal reference tally of intended unique check-ins, corrections and retries. Never compare against everyone in the room. Resolve differences privately and dispose of the reference per D02.

| Measure and cases | Proposed pass criteria | Evidence owner and timing |
| --- | --- | --- |
| Offline completion · T01, T04, T06–T07, T15–T16 | 100% of scripted tasks complete in airplane mode, including restart, CSV and backup. Zero remote prerequisites. | QA records task outcomes and connectivity in rehearsal. |
| Independent access · T06–T07, T17 | Every assigned operator completes both routes unaided after training. At least 10 scripted attempts per route per candidate device, including 10 manual attempts with camera denied. All 10 per route must succeed. Test cancellations separately. No forced face or smartphone use. | Service and accessibility leads record attempts, assistance and errors before pilot. During service record blocked check-ins and reasons without identifying people. Zero blocked solely by declining face or lacking a phone. |
| Correct counts · T10–T14, T18–T19 | Zero lost committed entries, extra effective duplicates, premature successes or unresolved differences across ledger, history, CSV and restored data. Live totals match the authorized corrected reference for the same occurrence. | QA compares keys in rehearsal. Church administrator reconciles the reference after the service before expansion. |
| Local save · T12–T13, T16 | p95 below 500 ms per device from accepted decision to durable commit, excluding lookup, camera and inference. Use at least 100 successful timed synthetic saves per device per route. Report failures separately. | QA records run size, failures, p50, p95 and worst time on the release build. Use sorted observation at rank rounded up from 0.95 × count. |
| Accessibility · T15, T17 | Complete core tasks at 200% text where supported, in both orientations and with screen reader. Proposed minimum touch size 48 × 48 logical units and normal text contrast 4.5:1. Zero blocking focus, clipping, motion or color-only failures. | Accessibility lead records measurements, supported scaling limits and assisted walkthrough findings per device before sign-off. |
| Privacy and recovery · T02–T03, T19–T24 | Zero unauthorized successes or exposed sensitive payloads. Every invalid restore fails safely. One successful replacement restore per approved configuration within D05 time and loss limits. No unresolved critical/high release findings. | Security lead and church custodian witness pre-service drills and verify a protected post-service backup. |
| Managed extension only · T32–T40 | Two or three paired devices drain 500 queued operations after forced outages, with zero unexplained loss or duplicates. Resolve every conflict. Test one LAN run without WAN if LAN is in scope. | IT lead records elapsed recovery time, outage length, unresolved counts, authority expiry and convergence before D09. Set acceptable recovery time before the run. |

For the live service, record actual volumes, wait times, abandoned attempts and staff feedback separately from scripted tests. Do not infer performance from a small congregation or report an absent denominator as a pass. Record participant feedback only by approved, voluntary means.

## 3. Evaluate adult face verification separately

1. **Before evaluation (D07).** Freeze a private adult-only protocol, license and provenance evidence, hardware, model version, decision threshold, liveness policy, trial design and retention deadline. Predefine minimum sample sizes, genuine/impostor pair selection, repeat limits, lighting, presentation attacks, acceptable error rates, uncertainty bounds and stop rules. No numerical accuracy limit is presumed. Missing criteria block real-sample evaluation.
2. **Measure in isolation (T25–T31).** Use specifically consented adults and separate calibration from held-out evaluation by participant. Record false accepts over eligible impostor trials and false rejects over eligible genuine trials. Predeclare how abstentions count. Separately report inability to enroll, acquisition failures, uncertain outcomes, fallbacks and accepted attacks over attempts per attack type. Report counts, denominators and uncertainty intervals accounting for repeat trials. Review device and lighting variation and approved subgroup coverage without exposing individuals.
3. **Verify usability and safety.** Proposed p95 under 3 seconds from deliberate verification start to displayed outcome, including capture and inference, on each candidate. Include timeouts and report retries. Repeat local save measurement separately. Require zero unauthorized captures, retained frames or post-withdrawal local verifications, and successful non-biometric fallback for every scripted failure. Test M07 separately before managed face use.
4. **Decide on live use (D08).** Review measured results against the frozen limits, including uncertainty, evidence of disposal, licensing, privacy review, withdrawal drill and accepted S scorecard. Insufficient evidence, failed limits or missing signatures keep face disabled. Evaluation permission never authorizes worship-service use. After written approval offer a fresh, private opt-in to each eligible adult. No inherited enrollment from evaluation. Reassess any relevant device, model, threshold, notice or scope change.

## 4. Stop, recover and review

Stop the affected operation on data loss, unauthorized exposure, unsafe access, withdrawal failure, unexpected capture or loss of an accessible alternative. Disable face immediately for a face-specific failure. Continue supervised QR/manual only if independently safe and authorized. For register failure use the church-approved minimal temporary process or suspend recording while worship remains open. Protect pending records, alert the designated lead, reconcile once under supervision and retest before resuming.

For D10, the release lead records scope, measurement period, numerators, denominators, failed or missing evidence, incidents, corrective owners, retests and the church owner's decision to **stop, repeat, continue QR/manual only, or expand within named approvals**. Approval for one service never authorizes a general rollout.
