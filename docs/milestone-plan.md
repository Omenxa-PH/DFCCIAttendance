# Milestones and review gates

**Planning only.** Follow the [blueprint](OneFlock-Development-Blueprint.md) phase numbers. No dates are committed. This plan identifies dependencies and evidence, without starting any later phase. [Prioritized work](backlog.md) · [Decisions](approvals.md) · [Cases](test-matrix.md)

| Milestone | Blueprint phases and prerequisites | Required output and exit evidence |
| --- | --- | --- |
| Discovery | 00 · D00 accepted | Requirements, scenarios, matrix, approvals, risks, device proposal, backlog, plan and project state reviewed. D00 disposition and explicit authorization before 01. |
| Architecture and design | 01 accepted · 02 design baseline | Architecture, model, privacy/security review, decisions and scoped contracts. Walk through offline service, clock, crash, revocation, recovery and conflict cases. Then review accessible flows, design system and states with service staff. |
| Local foundation | 03 accepted · 04 verified on emulator | Evidence for encrypted persistence, migration, offline setup, staff controls, registration, consent choices and manual/QR lookup. Synthetic fixtures only. |
| Conditional face feasibility | 05 then 06 · Foundation, separate B review | Prove licensing and feasibility on hardware first. D07 before real evaluation data. Require measured 05 evidence before 06. Demonstrate intentional verification, purge and fallback. Defer B explicitly if blocked. |
| Worship and kiosk | 07 then 08 · Foundation, plus 06 only for enabled face paths | Complete schedule, corrections, history, durability, staff and kiosk cases. Exercise offline phone and tablet tasks. Record any deferred B cases. |
| Standalone readiness | S portions of 12 → 13 → 14 → 15 after 08 | Threat and privacy closure, recovery drill, physical QA, signed installation and rollback runbook, D01–D06 and one limited QR/manual pilot. Record actual S results and D10. |
| Conditional biometric activation | B portions of 12–15 · Accepted S results and 05–06 | Rerun S with B enabled in an approved evaluation setting. Require measured T25–T31, D07 and D08 before any live enrollment. Record a separate D10 decision. |
| Managed integration | 09 → 10 → 11 after applicable local gates | Exercise sync contract with labeled simulation, repeat against real service, then verify authorized browser workflows. No simulated result substitutes for T32–T40 on the integrated release. |
| Managed readiness | Full applicable 12 → 13 → 14 → 15 after 11 | Repeat security, device, integration and recovery gates. Verify staging upgrade, sync, restore, incident response, D09 and new limited pilot before D10. Require separate managed B authorization. |
| Future consideration | Post-pilot only | Review feedback and new scope. F01–F03 remain outside both releases. |

**Sequencing accepted for planning at D00.** Use the standalone exception described in §§10–11 to apply local hardening and pilot gates early. If 05–06 or 09–11 are deferred, record their status and authorize the narrowed scope explicitly. Never mark deferred phases complete. Without that decision, keep the blueprint's normal prerequisite order.

Every handoff includes changed files, requirement IDs, actual checks and outcomes, privacy and security impact, migration and rollback implications, defect severity and owners, skipped checks, residual risks, human decision and next authorized task. Keep evidence under the §2.3 artifact owners. Do not advance a failed gate.
