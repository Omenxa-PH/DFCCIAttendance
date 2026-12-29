# ADR-0002 · Authority and identity across disconnection

**Accepted as Phase 01 design direction · 27 December 2026 · S08–S14, M01–M06**

**Decision.** Keep one writer authority for master records per deployment. Use locally generated random UUIDv4 IDs for churches, devices, people, schedules, one-off occurrences, operations and corrections. Never use names, contact data, row numbers or QR tokens as identity. All references also carry church scope. Preserve IDs through reviewed import.

**Recurring occurrences.** Use [RFC 9562 UUIDv5](https://www.rfc-editor.org/rfc/rfc9562.html#section-5.5) through a standard library for deterministic naming only. The namespace is the schedule UUID. The UTF-8 name is the exact ASCII string `occ/v1/YYYY-MM-DDTHH:mm:ss/fold` using the original scheduled wall time in the immutable schedule zone. Fold 0 means the first or only occurrence of a local instant, 1 the second. Disallow nonexistent times until staff explicitly reschedule. An ambiguous time needs an explicit fold. Never infer it from the device zone.

**Synthetic reference.** Namespace `11111111-1111-4111-8111-111111111111`, name `occ/v1/2026-12-27T09:00:00/0` → `ac25884a-cf6b-5dfe-9313-01222f1603fc`. Cross-check on both target platforms before implementation acceptance.

**Edits.** Keep the original slot key on an individually moved occurrence. Editing a series retires replaced future slots and creates new slots only where needed. Zone changes start a new series. Never replace a slot carrying attendance without adjudication. Managed devices use server-materialized snapshots, including resolved offsets, for shared services. New offline schedules are provisional until accepted. A disputed slot remains under review.

**Rationale and cost.** Date alone conflates multiple gatherings. Random per-device recurrence IDs split the same gathering. Deterministic naming needs common slot semantics and revision checks. Independent churches cannot be auto-merged. Canonical attendance uses the natural triple in the [model](../data-model.md), so independently minted local row IDs never control counting.

**Gate.** T08–T10, T12, T32 and T36–T37 must include regeneration, repeated and nonexistent local times, mixed schedule revisions and replay. Review with domain and managed service owners before freezing the contract.
