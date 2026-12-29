# ADR-0008 · Standalone attendance reversals

**Implemented for development review · S12–S14, S18, S20–S21**

An administrator can review a scoped occurrence's attendance and reverse an individual record with a reason. A reversal retains the original attendance and stores the administrator, reason and time in a separate row. The correction and its minimal audit entry commit together. Canonical attendance remains keyed by occurrence and person. Repeated confirmation cannot make a reversed record count again. Reversal is idempotent, and attendance for another service remains independent.

Schema 5 adds the reversal table. Upgrading from schema 4 leaves service and attendance rows in place. Upgrades from schema 1–3 first apply the existing migrations. Prior app versions cannot open schema 5. Preserve an approved pre-upgrade copy when a downgrade is required.

Correction of recorded times and administrative backfill are pending. Church review is required before broader deployment. The live face gate is unchanged.
