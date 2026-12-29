# ADR-0007 · Scoped local attendance

**Implemented for development review · S06–S13, S18, S21, B01–B07**

The standalone build uses the existing encrypted Drift store. Schema 4 adds one-time service occurrences and canonical attendance. Upgrade from schema 3 adds the two tables. Upgrade from schema 1 or 2 first runs the existing setup and registration migrations. Prior records remain in place. A failed migration aborts opening the store. Review a device upgrade with synthetic data before distributing the build. A schema 3 app cannot open a schema 4 store. Preserve an approved pre-upgrade copy if a downgrade is needed.

A service belongs to the installation church and campus and retains its zone and local start date. The development default uses the installation zone and the scheduled start and end as the inclusive opening and exclusive closing boundaries. Staff must explicitly open and select the service. Administrators schedule and cancel services, and administrators and registrars may open and close local services. Administrators can view the selected occurrence count. The church must review the authority and window assumptions before the pilot.

QR lookup resolves an opaque token for private confirmation. At save the repository validates the current session, scoped occurrence, open window and active person and rechecks QR ownership. The composite occurrence/person key and the transaction protect the attendance and append-only audit write. The occurrence identifier binds the row to its scope. Repeated confirmation returns the same neutral message across methods and status changes.

The biometric route follows ADR-0004. People exposes enrollment availability and its existing decline/withdrawal preferences. Today exposes face check-in availability; the write path rejects face as a method. Live enrollment for eligible, opted-in adult members and intentional 1:1 verification require admissible model provenance, named-device liveness and accuracy evidence, an accepted standalone gate and explicit D08 activation. Face templates, scores and captures are absent from this schema. The existing biometric contract continues to govern future enrollment, withdrawal, expiry and fallback.

Recurring schedules, clock anomaly review, attendance corrections, full history and accessibility/device verification remain open. Export and recovery remain separate phase deliverables. Managed synchronization and managed face require their own approvals.
