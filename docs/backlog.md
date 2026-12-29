# Prioritized backlog

**Phase 00 proposal.** Sorted by release dependency within priority. P0-B keeps the charter's priority for face while allowing an independently reviewed S launch. W01 has requester approval. W02 has Phase 01 acceptance and Phase 02 design authorization. Subsequent work remains unstarted. [Milestones](milestone-plan.md) define order and [tests](test-matrix.md) define exit evidence.

| Item | Priority / phase | Outcome and requirement scope | Accountable role | Dependency or exit |
| --- | --- | --- | --- | --- |
| W01 | Accepted · 00 | Review assumptions, approval owners, release split and coverage, G01–G04 | Product owner | D00 and T44–T47 review |
| W02 | P0 · 01–02 | Resolve design, privacy, recovery and access decisions across S01–S24, B01–B07 and M01–M09. Prioritize S journeys. | Technical lead | Approved phase entry, then architecture and accessibility reviews |
| W03 | P0 · 03–04 | Offline setup, protection, identity, authorization and audit, S01–S03, S20–S21 | Mobile lead | Reviewed design and device encryption evidence |
| W04 | P0 · 04 | Member and visitor lifecycle, QR issue, manual lookup and consent choices, S04–S07, B02 | Registration lead | W03, synthetic scenarios T04–T07 and T26 |
| W05 | P0-B · 05–06 | Agree on evaluation safeguards with church reviewers, test feasibility, opt-in, 1:1, fallback and purge, B01–B07 | Privacy and mobile leads | W04, D07 before real samples, T25–T31 and D08 before live use |
| W06 | P0 · 07 | Service calendar, occurrence selection, intentional check-in, corrections and history, S08–S14, S18 | Domain lead | W04, W05 for face paths only, T08–T14 and T18 |
| W07 | P0 · 08 | Staff and kiosk flows, clear recovery and accessible alternatives, S15–S17 | UX lead | W06 and physical T15–T17 |
| W08 | P0 · 07–08, 12 | Restricted CSV, retention, deletion, local backup and restore, S19–S24 | Security lead and custodian | W03, W06, T19–T24, D02–D05 |
| W09 | P0 · S gates 12–15 | Rehearse, qualify and review the standalone pilot, S01–S24 | Release lead | W07–W08, D01–D06, pilot scorecard and D10 |
| W10 | P0-B · B gates 12–15 | Review measured biometric readiness and decide whether to activate B01–B07 | Church owner | W05, accepted W09, D08 then separate D10 |
| W11 | P1 · 09–10 | Pair, authorize, reconcile and propagate withdrawals, M01–M07 | Managed service lead | Accepted applicable local gates, T32–T38 against real service |
| W12 | P1 · 11–15 | Accessible browser administration, server recovery and managed pilot, M08–M09 plus inherited controls | Web and operations leads | W11, T39–T40 and rerun applicable suites, D09 and D10 |
| W13 | P2 · after pilot | Consider ministries, family links, multi-campus reports, extra exports and communications, F01 | Product owner | New church priorities and scope review |
| W14 | Excluded | Maintain exclusions and privacy boundaries, F02–F03 | Product and privacy leads | T42–T43. No implementation queued |
