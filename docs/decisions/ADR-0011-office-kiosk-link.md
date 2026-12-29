# ADR-0011 DFCCI Office and kiosk attendance

The local office becomes the staff landing page. Staff manage services, cards and corrections through the existing attendance controls. The public kiosk remains on its existing URL and uses the same authoritative check-in records.

An additive table links one office member ID to one kiosk person ID. Staff confirm the link, selecting an existing profile to preserve its QR card and attendance history or creating a profile when no match exists. Existing records are never linked by name alone. A backup replacement must retain linked member IDs. The version 4 import and export still use the source format, so they carry the old attendance archive and omit the kiosk ledger and links. Recover the integrated review workspace using the persistent database as a whole. Production backup, retention and reconciliation gates still apply.

Office attendance and monthly counts use the kiosk service ledger and exclude reversed check-ins. The imported attendance remains available as a separate archive to avoid counting the same visit twice. Replacing the local web build with the prior build preserves both data sets but hides the integrated view.
