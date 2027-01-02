# ADR-0017 Automatic kiosk windows

Staff can opt in when creating a one-off or weekly batch, or enable or disable auto-open on an upcoming service. A Scheduled row with populated opening and closing times has an automatic window from the scheduled start to sixty minutes later. Existing Scheduled rows with empty times continue to require a manual start. No migration or background job is required. The server evaluates the window on each request, and the public kiosk polls for changes.

One service is visible per kiosk. An active staff assignment takes priority. Otherwise the earliest active automatic window wins, with the service ID breaking ties. Staff can close an automatic window early. Attendance requests still validate service scope and the effective window before saving. Backup compatibility is unchanged. Rolling back the app stops automatic activation, and older builds can still start these services manually.

The staff window is now 120 minutes for manual starts and automatic windows. On startup the store upgrades existing 60-minute automatic windows that have not started. The update is idempotent and preserves active, elapsed and manually disabled windows. No schema change is required. An older build honors already-stored deadlines even though its buttons and new windows use its prior duration.
