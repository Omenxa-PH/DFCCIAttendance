# Decisions and required church approvals

**D00 approved for project scope and Phase 01 design on 27 December 2026. D01–D10 remain pending.** These are proposed review responsibilities and assumptions, not evidence of consent, legal conclusions or permission to use live data. The church should appoint named accountable people in its private records. [Current state](PROJECT_STATE.md) · [Pilot measures](pilot-plan.md) · [Release decision](decisions/ADR-0001-release-scope.md)

## Recorded decision

The requester approved the Phase 00 handoff in this conversation on 27 December 2026 in response to the D00 request. This accepts the scope and ADR-0001 for planning and authorizes Phase 01 architecture documentation only. Revisit D00 on a material scope change. No individual church signature, technical validation, live enrollment, data collection, operational rollout or implementation permission is inferred.

**Phase 01 review · Accepted for design on 27 December 2026.** The requester approved the Phase 01 handoff in this conversation following the explicit request to proceed to Phase 02. ADR-0002 through ADR-0004 are accepted as design direction. Their feasibility tests, licenses, production policy values and church approvals remain outstanding. This authorizes Phase 02 interface design and review prototypes only.

**Phase 02 face preview · 28 December 2026.** The requester approved the proposed three-choice kiosk layout for design review. This replaces no operational gate. D07 evaluation, D08 live use, D09 managed use and each adult’s opt-in remain separate. No real biometric collection or Phase 03 implementation was authorized.

**Phase 03 implementation · 28 December 2026.** The requester explicitly approved proceeding with the Flutter foundation, including local storage and Android verification. Phase 02 provides the design baseline. Church operating decisions D01–D10 remain pending.

**Phase 04 implementation.** The requester accepted the Phase 03 handoff and explicitly authorized offline setup, local staff authorization and profile registration. Church operating decisions remain pending.

**Phase 05 feasibility.** The requester accepted Phase 04 and approved engineering feasibility. D07–D09 remain pending.

**Phase 05 checks.** The requester approved proceeding with the license and device checks. The [review checklist](phase05-evaluation-checklist.md) tracks the evidence still needed for D07 and D08.

**Attendance development.** The requester asked to proceed with development and include face enrollment and face check-in in scope. The independent standalone attendance work may proceed. Live face activation remains subject to the evidence and church review in D07 and D08. D09 governs any managed expansion.

**Online version development.** The requester authorized creating the online version. A loopback browser build may be reviewed with synthetic records. D09 still requires an approved authority, operating topology and measured evidence before live managed pairing or hosting.

## Decision register

| ID | Assumption or question to resolve | Required reviewers and evidence | Until resolved |
| --- | --- | --- | --- |
| D00 | Approved for planning · S / B / M / F split, local recovery in S, role boundaries, test coverage and privacy exclusions. | Requester approval of Phase 00 handoff and ADR-0001, recorded above. Operational assumptions remain subject to D01–D10. | Phase 01 accepted. Phase 02 is the design baseline. Phase 03 authorized. |
| D01 | Pilot one church, one campus, one worship occurrence and one supervised Android tablet. Staff only, no attendee app. Confirm local language, access needs, assistance, queue expectations and volunteer training. | Church sponsor and service lead sign the pilot scope, device list, accessibility and non-biometric rehearsal criteria. | Synthetic rehearsals only |
| D02 | Confirm registration purpose, minimum fields, optional contact use, notices, adult eligibility procedure, treatment of minors without biometrics, visitor conversion and request handling. Set retention and deletion rules. | Church owner and qualified privacy reviewer document impact assessment, applicable local obligations including Philippine requirements where relevant, notice version, lawful handling and approved retention schedule. | No real registrations or evaluation samples |
| D03 | Set role appointments, admin recovery, lockout, session and kiosk timeouts, export fields/recipients, audit readers, private handling and incident contacts. | Church administrator, data custodian and privacy reviewer sign a permission matrix, access review interval, export and incident procedure. | No operational access or live exports |
| D04 | Confirm editable Asia/Manila default, opening/closing offsets, authorized service operators, cancellation after check-ins, duplicate resolutions, suspect clocks and correction approval. Propose one intentional check-in, no absence labels or automatic checkout. | Worship lead and church administrator approve examples including midnight, late arrivals, wrong service, reversal and reference counting. | No live service configuration |
| D05 | Confirm local backup after each service and before upgrades, approved destination, separate key custody, replacement device, loss tolerance, recovery time, expiry and deletion reconciliation. | Church custodian and security lead approve recovery plan and witness restore, lost-device and key-loss drills. | No reliance on a live register |
| D06 | Authorize a limited QR/manual service only. Confirm measured device readiness, accessible participation, trained coverage, continuity and stop conditions. | Church owner, service lead, privacy and security reviewers accept D01–D05 and pre-service evidence in the pilot plan for a specific build and service. | No live S pilot |
| D07 | Authorize a private, time-limited adult evaluation only. Establish eligibility, withdrawal, sample protection and destruction, licensed model, test population, attack cases, subgroup handling, thresholds and uncertainty rules in advance. | Church owner, privacy reviewer, technical and security leads approve D02, protocol and license evidence. Obtain separate individual evaluation consent before collection. | Synthetic non-biometric simulations only |
| D08 | Permit live B only for opted-in adult members on named configurations. Approve purpose, notice, expiry, withdrawal, device-local enrollment, liveness, fallback, stop and re-evaluation rules. | Church owner, privacy and security leads review D06, accepted S results, D07, independent measured B evidence, data disposal and demonstrated fallback. Record an explicit enable or decline decision. Require a separately approved operating window for the limited face pilot. | Face stays off, including after an inconclusive result |
| D09 | Choose LAN or hosted authority, hosting location, operators, pairing, campus scope, staff offline validity, outage procedure, stale conflicts, server backups and recovery. Consider a separate maximum face freshness window of 24 hours or shorter. Before testing, set the maximum acceptable backlog recovery time. | Church owner, IT custodian, privacy and security reviewers approve topology, measured M cases and residual disconnected risk. Explicitly extend D08 for managed B or keep face off. | No live pairing or hosting. Template transfer remains excluded even after D09. |
| D10 | Decide whether to expand, repeat or stop each approved pilot and which build/device combinations qualify. | Church owner and release lead review the scorecard, incidents, open defects, recovery and follow-up owners. Require fresh scope approval before adding devices, publishing or submitting to stores. | No expansion or public release |

## Policy details needed before use

- For each of profiles, contacts, attendance, corrections, consent evidence, templates, audit, sync deletion markers, exports and backups, record purpose, custodian, access, retention start, duration, purge trigger, verification and exception handling. No indefinite default. Reconcile outstanding withdrawals and deletions against a separately protected current record before restoring access.
- Proposed pilot policy limits face to adults confirmed under the approved local procedure. Avoid retaining identity documents. Unknown age, children and visitors take the non-biometric route. No enrollment when authority, consent or eligibility is unclear. Staff can receive withdrawal privately without asking for another scan.
- Specify a responsible person and contact route for a lost tablet, unauthorized disclosure, delayed withdrawal, disputed attendance, failed backup or inaccessible check-in. Stop the affected operation, secure records, alert the designated lead and document the resolution privately.
- Use the [risk register](risk-register.md) to assess residual risks. A refusal to enable B or M does not block an independently approved S release.

## Decision record format

For each ID record **pending / approved / declined / superseded**, decision date, accountable role, exact scope and versions, rationale, restrictions, review or expiry date, evidence reference, and superseding ID if applicable. Keep named signatures, notices, participant consent and sensitive evidence in the church's controlled records. Link only non-sensitive references here. A meeting, an unchecked form or silence is never approval.
