# ADR-0004 · Device-only verification and bounded freshness

**Accepted as Phase 01 design direction · 27 December 2026 · B01–B07, M03, M07**

**Recommendation.** Isolate verification behind the [local adapter](../../contracts/biometric-engine.md). Require per-device enrollment, a bundled licensed model and a supported liveness check. The default capability is unavailable. Keep comparative scores inside the adapter. Separate the evaluation environment, live authorization, individual grant and managed freshness.

**Alternatives.** A remote service introduces a check-in dependency and disclosure risk. Gallery search changes purpose and is excluded. Copying templates increases withdrawal and recovery exposure. Local enrollment adds effort at every device and makes revocation latency a real risk when devices disconnect.

**Approval boundary.** D07 permits evaluation only. D08 governs named live configurations. D09 must additionally accept a finite freshness duration and clock assurance before managed face use. The blueprint's 24 hours is a discussion value only. If no delay is acceptable, require online freshness for managed face or leave it off. QR/manual remain independent.

**Gate.** Phase 05 must establish redistribution rights and measured capability. Any review failure or missing liveness, validity or accuracy evidence keeps the option unavailable. Church privacy, security and service owners review T25–T31 and T38 before activation.
