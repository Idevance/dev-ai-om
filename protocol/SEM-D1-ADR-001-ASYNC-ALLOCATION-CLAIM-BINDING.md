# SEM D-1 Architecture Decision — Durable Asynchronous Allocation and Claim-Time Binding

- Decision ID: `SEM-D1-ADR-001`
- Date: 2026-12-15
- Status: **Proposed — owner direction incorporated; SEM implementation not authorized**
- Provider: `Idevance/sem`
- Related task: [SEM-D1-DELIVERY-CREATION-DESIGN-TASK-2026-12-15](SEM-D1-DELIVERY-CREATION-DESIGN-TASK-2026-12-15.md)
- Evidence: [SEM-D1-SOURCE-REVALIDATION-2026-12-15](SEM-D1-SOURCE-REVALIDATION-2026-12-15.md)
- Protocols: [IVP-SEM-PLATFORM-001](IVP-SEM-PLATFORM-001.md), [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)
- Scope clarification from Owner: capability matching is excluded for this phase. D-1 considers only the coding/runtime prerequisites needed to create and claim a delivery: active Computer/Runner identity, session validity, heartbeat/admission, supervisor/resource freshness, single-slot, release and uncertainty fences. `runner_requirements.capabilities` and `supervision_mode` matching are explicitly deferred and MUST NOT block this implementation.

## 1. Decision summary

Select **transactional outbox + asynchronous allocator**.

Separate three concepts that were previously conflated:

1. **Execution acceptance** — AI-PM's request is durably accepted by SEM. The existing platform endpoint may return 202 after the Inbox + accepted execution + allocation-request outbox commit.
2. **Delivery allocation / reservation** — SEM chooses one currently eligible Computer/active Runner tuple and creates a durable queued `execution_delivery` carrying the provisional first-binding token (`binding_epoch=1`). This is a *provisional dispatch assignment*, not an execution binding and not proof that the Runner has received or accepted work.
3. **Execution binding** — occurs only when the Runner's authenticated long-poll claim transaction atomically changes delivery `queued→delivered` and writes `execution.runner_id` + `execution.binding_epoch`. This existing claim transaction remains the **first-bind-wins linearization point**.

A queued delivery is therefore **not a binding**. No `binding-established` Platform event may be emitted at allocation time. If the Platform needs an allocation visibility event later, it must be named and specified as a distinct provisional allocation fact, not reuse binding-established.

The decision preserves the current implementation's unbound release behavior and the existing Runner claim semantics. It also preserves the Platform contract that HTTP 202 means durable acceptance, not Runner selection or process start.

## 2. Explicit exclusions

- No `capabilities` or `supervision_mode` matching in D-1.
- No business priority, Task semantics, queue ordering policy beyond deterministic FIFO/tie-breaker, or AI-PM business retry.
- No WSS, server push, multi-slot execution, log/stdout/progress forwarding, uncertain reconciliation, automatic post-bind reassignment, or TLS deployment.
- No Runner client implementation.
- No code, migration, API or production changes are authorized by this ADR.

## 3. Lifecycle and state ownership

### 3.1 State model

| Object | State / fact | Meaning |
|---|---|---|
| `execution` | `accepted`, `binding_epoch=NULL`, `runner_id=NULL` | Accepted by SEM; not yet bound |
| allocation outbox item | `pending` / `leased` / `completed` / `retry_wait` / `cancelled` / `dead` | Durable request to find a Computer and create a delivery |
| `execution_delivery` | `queued` | Provisional allocation exists; not yet bound |
| `execution_delivery` | `delivered` | Runner poll claim committed; execution binding is committed in same transaction |
| `execution_delivery` | `receipt_accepted` | Runner durably accepted the delivery |
| `execution_delivery` | `retracted` / `failed` | Terminal delivery state |

The outbox lifecycle is proposed and requires schema design. It must not be represented by overloading `execution.infrastructure_state` with new business-like states unless a separate reviewed migration decision establishes that need.

### 3.2 Successful sequence

1. AI-PM submits an execution with `request_id`.
2. SEM validates/authenticates the envelope and, in one DB transaction, persists the Inbox idempotency record, `execution(state=accepted)`, and an allocation outbox item.
3. SEM commits and returns the existing 202 acceptance response. The response does not promise a selected Runner.
4. Allocator claims the outbox item using a bounded lease / `FOR UPDATE SKIP LOCKED` pattern (exact SQL to be validated in implementation design).
5. Allocator locks the execution row first, checks that it remains accepted/unreleased/unbound, then selects a currently active Computer with one active Runner. It applies only coding/runtime admission checks; capability matching is skipped.
6. If a candidate is available, allocator inserts one queued delivery carrying the provisional first-binding token `binding_epoch=1` with the exact `computer_id` + `runner_id`, and marks the outbox item completed in the same transaction.
7. Runner long-polls. Existing `claim_once` revalidates session and all claim-time gates, locks execution first, claims the queued delivery, and copies its epoch and Runner ID onto execution in the same transaction.
8. Only after step 7 does the binding exist. Existing receipt/observation/release fencing continues unchanged.

### 3.3 No eligible Computer

No candidate is **not** a failure of platform acceptance and must not discard the accepted execution.

- Keep the allocation request durable in `retry_wait` (or equivalent pending state).
- Retry with bounded exponential backoff + jitter and a maximum operational age/attempt threshold.
- After the threshold, move to `dead` with a machine-readable reason and operator-visible alert; do not silently mark the execution failed or completed.
- A later operator retry may requeue the same allocation request if the execution remains accepted and unreleased. It must not create a new platform execution or new business attempt.
- A permanent execution release cancels pending allocation and prevents future delivery creation.

## 4. Epoch and fencing decision

### 4.1 Authority

SEM is the only issuer of binding epochs. Runner and AI-PM never mint or select them. V1 permits only the first binding; its epoch is `1`.

### 4.2 Proposed persistence

The current schema has:
- nullable `execution.binding_epoch` until claim;
- non-null `execution_delivery.binding_epoch` at row creation.

No execution-scoped epoch counter is added in D-1. The existing `execution_delivery.binding_epoch` column carries the provisional first-binding token `1`; `execution.binding_epoch` remains NULL until claim commits. This preserves the Platform contract that the first actual binding MUST use epoch 1.

Under the execution row lock:
- verify the execution is accepted, unreleased and unbound;
- insert the queued delivery carrying provisional epoch 1;
- commit the delivery and outbox completion atomically.

A retry of the same allocator operation returns/reuses the existing delivery. A replacement delivery after safe pre-claim retraction also carries epoch `1`: no binding ever committed, so no later binding epoch exists. The new `delivery_id` distinguishes it from the immutable retracted delivery.

### 4.3 Binding and reassignment

- The execution is bound only when claim commits.
- A queued delivery can be reallocated only before any claim has committed and only after the old queued delivery has been atomically retracted under the execution-first lock order.
- Reallocation creates a new delivery ID with the same provisional epoch `1`. The old delivery remains as an immutable terminal/retracted record. Because only one delivery can be claimable under the execution lock and the old row is terminal first, the shared provisional epoch cannot authorize a stale receipt or observation.
- The unique non-terminal-per-Computer constraint remains authoritative. Allocator must treat a uniqueness conflict as a concurrency outcome and retry candidate selection, not as a fatal execution failure.
- Once claim commits, no automatic rebind or reassignment is permitted in V1.
- If execution is in unresolved `uncertain` state, retain quarantine; no automatic reassignment.

### 4.4 Claim race

Allocation and claim serialize through the execution row lock. A claim can only see a committed queued delivery. A reallocator must lock execution first, then delivery, and retract the old row before inserting the replacement. If claim wins first, execution is bound and reallocation is prohibited. If reallocation wins first, the old row is terminal before claim can proceed, and only the new queued row can be claimed.

## 5. Release semantics

Preserve the current `request_release` linearization:

- Every transaction touching both execution and delivery locks execution first, then delivery.
- If release locks the execution before claim, it records the unbound-release disposition and retracts queued delivery rows; the allocator sees the release fence and cannot create another delivery.
- If claim locks execution first and commits binding, release subsequently follows the bound-release path using the exact `runner_id` + `binding_epoch`.
- If allocator locks execution first but has not committed, release waits; after allocator commit, release retracts the still-queued delivery. Allocation does not bind.
- If release commits first, allocator must observe the release state and cancel/complete the outbox item without inserting a delivery.
- Outbox cancellation and delivery retraction must be in the same transaction as the release fence update where they are touched. No background worker may resurrect a released execution.

This preserves execution-first lock ordering and avoids a separate lock order involving the outbox. If the outbox row is also locked, define a single global order (execution → delivery → outbox, or execution → outbox → delivery) and prove all writers use it. The final order must be established by source-wide lock audit before implementation.

## 6. Allocation candidate policy (capability-free)

Candidate selection is routing, not final admission.

Required checks at allocation:
- Computer is `active`.
- Runner is `active` and is the currently active Runner registration for that Computer.
- No existing non-terminal delivery occupies that Computer.
- No known release fence exists for the execution.
- No unresolved `uncertain` condition blocks dispatch for the selected Runner.
- Candidate order is deterministic (e.g. least-recently-assigned / stable ID tie-break); exact policy must be selected from available persisted facts and must not rely on non-existent load-balancing fields.

Claim remains authoritative and rechecks:
- session active, not expired/revoked, Runner still active and key version current;
- heartbeat fresh, accepting work, not draining;
- supervisor state healthy/degraded;
- resource report fresh;
- prompt size ≤ existing 4 MiB limit;
- execution still unbound;
- no unresolved uncertain observation;
- delivery still queued, unreleased and owned by the session Runner.

No `capabilities` or `supervision_mode` matching is performed in either phase under this D-1 decision. The existing JSON field may remain stored for forward compatibility, but D-1 does not claim it is enforced.

If an allocated Runner becomes ineligible before claim, the queued delivery must not be handed out. The allocator may retract and retry allocation only after it proves no claim/binding occurred and while holding execution first. It must not reassign merely because a heartbeat is stale if there is an unresolved/unknown process outcome; follow the uncertainty quarantine rule.

## 7. Idempotency and durable recovery

### 7.1 Platform request idempotency

The inspected current handler uses `request_id` uniqueness but does not compare duplicate payload identity. D-1 implementation must not assume this is sufficient.

Required behavior:
- same `request_id` + same canonical semantic payload → return the original accepted execution identity and stable acceptance result;
- same `request_id` + different semantic payload → 409 conflict;
- concurrent same-key requests → one transaction creates execution + outbox; losers read and return the committed original result;
- lost response after commit → retry with same key recovers the original result.

Store a canonical payload hash or equivalent immutable request fingerprint in the Inbox. Define canonicalization over the signed/validated semantic request, not incidental JSON whitespace. If this requires a migration, include it in the D-1 implementation Task.

### 7.2 Allocator idempotency

- One durable allocation request per accepted execution (unique execution_id).
- Worker lease expiry allows retry after worker crash.
- Outbox completion and delivery insertion commit atomically.
- A worker that crashes before commit leaves no delivery; retry proceeds.
- A worker that crashes after commit but before acknowledging the lease sees completed state on retry and does not create another delivery.
- Use the delivery uniqueness constraints as final race protection, not as the only idempotency mechanism.

### 7.3 Backlog repair

Provide a bounded reconciliation query/job that detects accepted, unreleased, unbound executions with no non-terminal delivery and a missing/incomplete allocation request. It may recreate/requeue the allocation request idempotently. It must never recreate work for released, bound, uncertain/quarantined, or terminal executions.

## 8. Alternatives considered

| Option | Result | Reason |
|---|---|---|
| Synchronous allocation inside platform acceptance | Rejected | Contradicts the current 202 acceptance-only contract; makes temporary lack of eligible Computer block acceptance; couples API latency to candidate selection and slot contention |
| Transactional outbox + asynchronous allocator | **Selected** | Preserves durable acceptance semantics, survives no-capacity windows, gives a durable retry/backlog, and separates platform request latency from dispatch |
| Explicit new pending-allocation execution state | Rejected for D-1 | Adds a second lifecycle to the execution state machine and requires coordinated schema, API, snapshot and consumer changes. Outbox status already represents allocation pending without redefining execution state |

## 9. Schema and implementation impact (proposed)

Expected additions, subject to migration/source review:
1. Allocation outbox table with unique `execution_id`, state, attempt count, next-attempt time, lease owner/expiry, last error code, created/updated timestamps.
2. Immutable Inbox payload hash (if no equivalent column exists).
3. No epoch counter is required for V1; allocation attempts are distinguished by delivery_id, while the first actual binding always uses epoch 1.
4. Indexes for pending/lease-expired outbox rows and candidate delivery lookup.
5. Audit/metrics for allocation attempts and decisions.

Do not add a new `execution.infrastructure_state` enum-like value just to mean pending allocation. The existing accepted state remains valid while outbox work is pending.

## 10. Error handling and observability

Machine-readable outcomes include:
- `NO_ELIGIBLE_COMPUTER` — retryable allocation outcome, not platform acceptance failure.
- `COMPUTER_SLOT_OCCUPIED` — candidate conflict; retry selection.
- `RUNNER_NOT_ACTIVE` / `COMPUTER_RETIRED` — candidate invalidated; retry selection.
- `EXECUTION_RELEASED` — terminal allocator cancellation.
- `EXECUTION_ALREADY_BOUND` — do not reallocate.
- `ALLOCATION_LEASE_LOST` — worker must stop and reload state.
- `REQUEST_ID_PAYLOAD_CONFLICT` — platform request conflict (HTTP 409).
- `ALLOCATION_RETRY_EXHAUSTED` — operator intervention; execution remains non-completed and quarantined from silent dispatch.

Required metrics:
- accepted unbound executions pending allocation;
- oldest pending allocation age;
- allocation attempt count/latency;
- no-candidate count by reason;
- Computer slot conflict count;
- allocation retries/dead items;
- queued delivery age and stale queued delivery count;
- accepted execution missing allocation item count;
- claim success/denial reason;
- release-vs-allocation and claim-vs-reallocation race outcomes.

Never log prompt contents, signatures, tokens, private keys or raw credentials.

## 11. Required tests

In addition to the 24 scenarios in the D-1 task charter, add:
- 202 response remains acceptance-only when no Computer is available.
- Allocation creates queued delivery but leaves execution binding fields NULL.
- Binding event is not emitted at allocation.
- Claim atomically writes execution binding and transitions delivery.
- Pre-claim reallocation retracts old delivery and preserves provisional first-binding epoch 1.
- Claim winning a race prevents reallocation.
- Release winning a race prevents allocator resurrection.
- Worker crash before/after commit is idempotently recovered.
- Same request key with changed payload conflicts.
- Capability and supervision-mode mismatch does not block D-1 allocation (explicit deferred behavior).
- Candidate stale before claim is denied/reallocated only under the execution lock and only if not bound/uncertain.

## 12. Platform event contract consequence

The current Platform draft's `binding-established` description must be reconciled:
- It MUST NOT be emitted when the allocator merely creates a queued delivery.
- It MAY be emitted only after the Runner poll claim commits the execution binding.
- The event must carry the actual `delivery_id`, `runner_id`, `computer_id`, and committed `binding_epoch`, with an event ID and execution version/sequence suitable for idempotent projection.
- If the product needs earlier visibility, define a distinct `delivery-allocated` provisional event in a bilateral protocol change. It must not imply Runner receipt, execution binding, or process start.
- The implementation Task must update Platform behavioral draft, OpenAPI/callback schema and AI-PM consumer expectations together, or document why the existing snapshot is sufficient.

## 13. Open implementation prerequisites

1. Source-wide inventory of every writer touching execution, delivery and the proposed outbox; prove the global lock order.
2. Verify exact current migration set and existing inbox columns before specifying migration SQL.
3. Verify how binding-established events are currently emitted or prove the path is absent; source revalidation so far has not found the event/outbox path.
4. Finalize candidate fairness using fields that actually exist.
5. Define outbox lease and retry limits from operational constraints.
6. V1 permits queued delivery reallocation only before claim and under strict execution-first fencing; post-claim rebind remains unsupported.

## 14. Status and authorization

This ADR is **Proposed**. It is a design recommendation incorporating the Owner's explicit instruction to defer capability matching. It is not an implementation approval.

No SEM code, migration, API, OpenAPI, Runner code, production database or deployment was modified. A separate explicit authorization is required before implementation.
