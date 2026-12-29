# Managed synchronization · proposed protocol 1

Applies to M01–M09, T32–T40. [Transport contract](openapi.yaml) · [Model](../docs/data-model.md) · [Security](../docs/security-privacy.md). S has no remote dependency, outbox drain or remote revocation.

## Pairing and ownership

1. A church administrator issues a short-lived, single-use grant for an approved device, endpoint, church and campus. Authenticate the endpoint before presenting the grant. Bind the issued device credential to that scope. No shared bootstrap password.
2. For S conversion, back up, freeze local writes and review an ID-preserving local import into the intended authority. Never send the archive, templates or device credentials through normal sync. Resolve duplicate churches, people, codes and services before cutover. The import tooling and custody ceremony require separate review before M.
3. Stage a scoped snapshot with fixed epoch, consistent high-water mark, revisions, current restrictions and policy expiries. Validate references, counts and authority. Replace the active snapshot and checkpoint together. The server records the cutover decision. Resume S only on proof that authority did not change. An ambiguous outcome stays quarantined until adjudicated.
4. On launch, resume, manual refresh or connectivity return, run one worker per device. Authenticate and apply current restrictions first. Prioritize outgoing withdrawals even when routine operations wait. Exchange pending work and pull through the latest known checkpoint. Background execution is best effort. Never mark an unreachable device as current.

## Operation semantics

Identifiers are UUIDs. The authenticated device and server determine scope. The initial [OpenAPI](openapi.yaml) specifies the attendance, withdrawal and correction event subset. Logical payloads below define additional managed operations needed before the full v1 freeze. A client may send only negotiated types. Hold unnegotiated work safely.

| Kind | Payload and precondition | Durable effect |
| --- | --- | --- |
| attendance.confirm | Person, occurrence, method, observed time, consent generation for face. Depend on any pending person and occurrence creation. | Canonical present row, duplicate receipt or review. |
| consent.withdraw | Person, purpose, grant generation and effective time. Privileged priority independent of routine queue order. | Advance withdrawal barrier, invalidate matching grants, fan out purge and flag disputed uses. |
| attendance.correct | Person, occurrence, base revision, reason, action and corrected time if needed. | Authorized append plus effective change or conflict. |
| person.change, schedule.change, occurrence.change | Entity ID, approved changed fields and base revision. Zero only for create. | Increment revision or enqueue review. |
| entity.delete | Entity type and ID, authorized reason, base revision. | Invalidate use and publish a tombstone before eligible purge. |
| consent.grant | Device-scoped evidence reference, person, purpose, notice version, generation, expiry and authorized recorder. | Record approved fresh grant after current withdrawal barrier. No template. |

For a face event use a previously authorized grant for that device. Never infer a grant from an attendance event. No binary data, images, embeddings, access credentials, free-form logs or scores in operations. Minimize contact fields to scope. Authenticate and authorize the acting staff grant as well as the device. Store submission and receipt times separately.

```mermaid
stateDiagram-v2
    [*] --> Pending: Local atomic commit
    Pending --> Sending: Dependencies committed
    Sending --> Pending: Timeout or lost reply
    Sending --> Accepted: Committed receipt or duplicate
    Sending --> Review: Conflict or invalid business state
    Sending --> Paused: Incompatible version or expired authority
    Paused --> Pending: Reauthorized or repaired
    Review --> Pending: New authorized resolution operation
    Accepted --> [*]: Receipt checkpointed
```

## Transaction and error rules

- Client saves business state, audit and outbox together. A queued body is immutable. Submit stable operation IDs in dependency order in bounded batches. Retry timeouts, rate limits and temporary failures with capped exponential backoff and jitter. Honor retry hints. Keep manual retry and safe queue status. No destructive retry loops.
- Server authenticates, derives scope and checks permission before any idempotency lookup. Process each item in a separate transaction. Serialize by scoped operation key and affected canonical key. A repeated device/operation with the same request returns its stored result. A different body under that key yields an integrity conflict without mutation. Store mutation or dispute, change entry, audit and receipt atomically. A crash before commit produces no acknowledgement. Never acknowledge a whole batch on partial success.
- Client checkpoints each receipt and queue transition together. A committed review receipt means delivery, not attendance approval. A missing receipt leaves the original queued. A resolution carries a new ID and cites the dispute. Show pending, conflicts, failures and last success separately.
- Pull ordered changes after the opaque cursor. Bind cursors to tenant, device, scope and epoch. Apply a whole page, deletion barriers and checkpoint together. Replaying an equal or older revision has no business effect. Do not overwrite unsent edits. Route concurrent master revisions to review. On expired cursor or restored epoch, preserve unsent work, stage a fresh snapshot, rebase or review outstanding operations, then resume. Never skip a gap.
- A server restore must reconcile post-backup withdrawal evidence and committed operation history from protected recovery records before reopening. Reconcile retained device receipts and pending operations. If the interval cannot be reconstructed, quarantine disputed data and report potential loss. Never assert a zero-loss restore from an old snapshot alone.

## Conflict matrix

| Concurrent evidence | Decision |
| --- | --- |
| Same request after a lost acknowledgement | Return stored receipt for the same authorized scope. No second effect. |
| Two confirmations for the same church/occurrence/person | Keep earliest plausible observed UTC instant, tie-break by lowercase operation UUID in ascending lexical order. Preserve both accepted observation references. Publish one canonical record. |
| Wrong clock, canceled service or inactive person discovered late | Use trusted receive time and clock evidence to flag uncertainty. Quarantine the disputed observation. Keep any independent valid record. Staff adjudicate without rewriting observation time. |
| Correction versus delayed check-in | Approved correction wins. Never automatically revive a reversal. Concurrent corrections require matching base revision or review. |
| Stale profile, duplicated code/name or edited schedule | Preserve local proposal and authoritative revision for review. No automatic person merge or last-write-wins. Dependent observations await resolution. |
| Withdrawal versus stale grant or offline face use | Withdrawal dominates that generation. Deny delayed grants at or below the barrier. Review affected face uses since effective withdrawal. Never erase independent attendance automatically. |
| Deletion versus old edit or new pairing | Tombstone prevents resurrection. Current restrictions precede any restored use. Only reviewed new registration can establish a new identity. |
| Revoked device with pending writes | Reject access including replay. Preserve local pending data under lock. Custodian handles authorized recovery separately. |

## Disconnection bounds

Use independently expiring staff authority and biometric freshness. D09 must approve both durations and the clock tolerance. No approved biometric window means no managed face use. Compare against trusted refresh time and monotonic elapsed time. Clock rollback, restart without reliable elapsed time or stale evidence disables face until refreshed. Staff authority also fails closed if its validity cannot be established. A valid staff grant retains QR/manual access when only face has expired. Local withdrawal is immediate even offline. Queue it ahead of routine changes. Receiving devices atomically revoke access and destroy local template material, with failed cleanup quarantined and retried. Refresh face authority only after current restrictions are applied.

**Release evidence.** Run a 500-operation backlog with interrupted acknowledgements, duplicate pages, simultaneous confirmations, withdrawal during isolation, denial after revocation and restored server epoch. Compare canonical keys, corrections, purges and per-device checkpoints. Contract simulations alone cannot satisfy M.

## HTTP draft boundaries

The six paths in the initial specification describe grant redemption, bootstrap, push, pull, aggregate reporting and CSV. The default device credential is replaced by staff authorization for reports. Pairing has no prior bearer token and requires a single-use body grant checked by the authority. Do not place grants or personal data in URLs. The client operation envelope carries version, operation ID, actor grant reference, observed time and a typed payload. An actor reference is never proof of authorization. Bind the approved grant to the authenticated device, scope, validity interval and permitted action. The server must verify the binding. Unknown or ambiguous authority goes to denial or review.

On 400 retain and diagnose invalid input. On 401 pause for reauthorization. On 403 deny and investigate scope or revocation. On 409 resolve the conflict without overwriting. On 410 stage a replacement checkpoint. On 422 preserve work for compatible software. On 429 or 503 use bounded retry. A committed REJECTED receipt ends retries for that operation and leaves the issue visible for remediation. Never refresh face validity from an incomplete snapshot or a partial set of restrictions.

Before the Phase 09 protocol freeze, specify staff session issuance, device proof and key rotation, grant issuance/revocation, master writes, QR verifier provisioning, scope changes, conflict resolution, correction linking, consent grants, deletion acknowledgements, repair and administrative endpoints. Define signed grant evidence and anti-replay requirements with security review. Until those interfaces are agreed, the draft cannot authorize production pairing, synchronization or administration.
