# Risk register

**All open.** Initial severity is a planning judgment about potential impact. Likelihood and residual risk await evidence. Role owners are proposals. At each handoff record a named accountable owner privately, review mitigation evidence, reassess severity and document disposition. An unresolved critical/high release issue blocks the affected scope.

| ID / impact | Failure or trigger | Proposed owner | Prevention, response and closure evidence |
| --- | --- | --- | --- |
| R01 · Critical | Sensitive attendance or contact information exposed by a lost tablet, shared credential or export | Security lead | Restrict grants, encrypt, lock, minimize CSV, protect destination and rehearse isolation and incident escalation. No promise of remote wipe. T02–T03, T19–T21, D03. |
| R02 · High | A participant feels compelled to enroll or cannot use camera, QR or touchscreen | Service lead | Staff private manual assistance throughout, offer alternatives equally and permit attendance without recording. Stop inaccessible workflow. T04, T07, T17, D01. |
| R03 · Critical | Capture of an ineligible person, invalid consent, retained imagery or undeleted template | Privacy lead | Default off, verify eligibility and opt-in, block and purge on withdrawal, inspect residue. Disable B and escalate on failure. T25–T31, D02, D07–D08. |
| R04 · High | False accept, uneven rejection, spoof success, unavailable runtime or unclear distribution rights | Biometric evaluation lead | Verify provenance and rights, freeze criteria, measure uncertainty and liveness on actual devices. Reject an unsupported configuration and retain S. T27–T29, D07–D08. |
| R05 · Critical | Storage exhaustion, crash, replay or update loses a confirmed entry or creates duplicates | Mobile lead | Fault-inject writes, restart and reconcile keys, test upgrade and repair. Stop unreliable saves and use approved continuity. T12–T13, T16, T20. |
| R06 · High | Wrong service, wrong namesake, time skew or unauthorized reversal distorts totals | Worship lead | Disambiguate privately, select occurrence explicitly, flag skew and require reasoned corrections. Reconcile against approved reference. T05, T07–T10, T14, T18, D04. |
| R07 · Critical | Lost recovery key, corrupt archive, old backup revives deletion or two devices become authorities | Church custodian | Separate custody, rehearse replacement and quarantine stale restore. Retire former authority. Verify deletion ledger and fallback. T22–T24, D05. |
| R08 · High | Kiosk escape or lingering session exposes the prior person's identity | Device custodian | Guard exit, test navigation and lifecycle, reset after each user. Remove unsafe kiosk from service. T15, T17, T31. |
| R09 · Critical | Wrong church import, stale permissions or revoked device reaches another scope | Managed service lead | Validate pairing, bound authority, deny foreign requests, isolate suspect device and review access logs. T32–T34, D09. |
| R10 · Critical | Offline kiosk misses withdrawal and accepts a stale match | Privacy lead | Explain offline delay, cap policy validity, prioritize purge and review affected attempts. Keep managed B disabled if residual delay is unacceptable. T30, T34, T38, D09. |
| R11 · High | Conflicting offline writes, sync failure or server restore silently changes reports | Operations lead | Replay fault cases, flag partial totals, reconcile pending IDs, review disputes and prove server restore. T35–T40, D09. |
| R12 · High | Unsupported device or staff shortage disrupts service | Pilot coordinator | Qualify hardware, train backup operator and rehearse outage procedure. Suspend recording if necessary. T16–T17, T24, D01, D06. |
| R13 · High | Approval is inferred from a design document or evaluation result | Product owner | Check decision record, evidence, versions and human sign-off before advancing. Hold affected scope when absent. T25, T41–T47, D00, D10. |

Review this register with the [approval owners](approvals.md) before a church pilot and after incidents, material changes or a failed [pilot measure](pilot-plan.md). Record closure evidence and decision date without member details.
