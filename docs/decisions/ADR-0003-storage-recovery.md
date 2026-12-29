# ADR-0003 · Encrypted local storage and recoverable archives

**Accepted as Phase 01 design direction · 27 December 2026 · S13, S20–S24, M09**

**Recommendation.** Evaluate one encrypted SQLite build behind Drift, platform-protected local keys and a separate, authenticated logical archive. Use an allow-list for archive fields and a separately held recovery secret. Exclude templates, device keys, credentials and sessions. Use current independent deletion evidence when restoring. Never depend on automatic OS backup for recovery.

**Trade-off.** A raw database copy is simpler but can include prohibited material, inconsistent journal state and device-bound keys. An encrypted logical archive needs explicit format evolution, custody and replacement drills. A separately protected withdrawal/deletion register must be updated at each relevant event. If no trusted current record survives device loss, quarantine the archive until the custodian can reconcile it.

**Open decision.** Phase 03 must compare the [documented encryption options](../tooling.md), binary linkage, platform support, license terms, failure safety, performance and migration on actual devices. Require authenticated protection for sensitive payloads and independent integrity verification for archives. Reject any silent plaintext fallback. No package or key format selected.

**Gate.** Security lead and custodian review T13 and T20–T24 before D05. Test key invalidation, interrupted rotation, unauthorized access, rollback and restoration to different hardware. Require independent managed T40 evidence.
