# Optional local face verification · contract 1

**Proposed, disabled by default.** B01–B07, M07 and T25–T31/T38. [Approval gates](../docs/approvals.md) · [Evaluation measures](../docs/pilot-plan.md) · [Decision](../docs/decisions/ADR-0004-face-gates.md)

## Authority before capture

The host controls scope, permission and attendance. The adapter handles private capture, quality, liveness and 1:1 comparison only. No network, gallery API, background detection, externally supplied worship footage or export interface. A QR scan never starts this adapter.

- With no D07, allow synthetic non-biometric outcome simulation only. With D07, use a segregated evaluation environment with separate adult consent and no live writes. Real worship use requires D08 and individual enrollment. M also requires a D09 extension.
- Require approved build, device, purpose, current notice, trained operator for enrollment, active adult member, grant generation, trusted validity and intentional action. No visitor, minor or uncertain eligibility. Any missing prerequisite returns a fallback before camera access.
- Load a verified manifest containing artifact IDs and digests, provenance and license references, device/runtime allow-list, detector, preprocessing and alignment versions, input layout, embedding dimensions, normalization, comparison metric, threshold policy, quality and liveness policy, compatibility version and expiry. Missing or incompatible fields disable the route. Model-specific values await Phase 05 evidence.

## Host and adapter boundary

| Operation | Request | Response and lifetime |
| --- | --- | --- |
| readiness | Approved policy reference, device and manifest identifiers | Available or safe reason. No camera side effect. |
| begin enrollment | Single-use interaction ID, one scoped subject, active enrollment permission and expiry | After deliberate action, one private capture session. On success return a staged vault reference, model compatibility ID and expiry. Persist consent binding and activate atomically, otherwise destroy staged material. |
| verify selected | Fresh interaction ID, person, device, occurrence, consent generation, selected local vault reference and transient policy grant | One bounded session and a single-use decision bound to that full tuple. No candidate list, similarity score or raw vector returned to UI. |
| cancel | Interaction ID or app lifecycle interruption | Stop camera, invalidate pending decision and release transient buffers. Repeated cancel is safe. |
| purge | Scoped subject, purpose and withdrawn generation | Invalidate sessions and vault access immediately. Report purge complete or cleanup pending. Never require another scan. |

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Check: Explicit choice
    Check --> Fallback: Gate denied or expired
    Check --> Capture: Authorized single identity
    Capture --> Fallback: Timeout, interruption or quality failure
    Capture --> Decide: Single suitable face and liveness
    Decide --> Fallback: Mismatch or uncertainty
    Decide --> Recheck: Enroll candidate or match
    Recheck --> Fallback: Changed scope or withdrawn consent
    Recheck --> Complete: Atomic enrollment or attendance commit
    Complete --> Idle: Cleanup and reset
    Fallback --> Idle: Offer staffed manual or QR
```

Quality requires one face, sufficient light, framing, sharpness and an approved liveness result. Unsupported liveness fails closed. Reject an uncertain score, model mismatch, missing template, suspected spoof, camera denial, hardware fault or timeout. Offer private assistance immediately without revealing which identity failed or forcing a retry. Keep camera lifetimes bounded by an approved timeout. Staff-only reason codes must avoid sensitive detail.

**Race rule.** Host checks person, service, expiry, policy, device, consent generation and interaction nonce in the final write. A withdrawn or replayed proof cannot authorize another operation. A successful comparison alone never writes attendance. After any outcome close camera, discard frames, release buffers and invalidate the interaction. A failed commit requires fresh authorization.

**Withdrawal and change.** Disable first, remove encrypted template and key reference, clean caches and issue the managed priority event where applicable. Quarantine any failed purge. Model changes fail closed until compatibility and approval are established. Replacement hardware requires fresh consent and enrollment. No reusable material enters ordinary sync, diagnostics, CSV or archives.

**Evidence.** Simulate every denial and race without samples in CI. Separately require approved physical-device results for held-out genuine/impostor trials, liveness attacks, failure to acquire, uncertainty, lighting, latency, accessibility, camera cleanup and withdrawal. The church reviews pre-agreed limits and actual evidence before live enablement.
