# SEM D-1 — Initial Source Revalidation Findings

- Task: [SEM-D1-DELIVERY-CREATION-DESIGN-TASK-2026-12-15](SEM-D1-DELIVERY-CREATION-DESIGN-TASK-2026-12-15.md)
- Date: 2026-12-15
- SEM default-branch HEAD verified via recent commit listing: `949bbc8be52f3fa682556af019ea30eaa7ec01c5` (`docs: link central Idevance protocol registry`).
- Scope: initial source pass only; not a completed architecture decision and not implementation authorization.
- Central protocol status remains Draft.

## 1. Verified facts

### 1.1 Platform execution acceptance

Source: `Idevance/sem/crates/sem-infrastructure/src/execution_api.rs`, function `submit_execution`.

- Route: `POST /internal/sem/v1/executions`.
- The handler parses `PlatformRequestEnvelope<ExecutionRequest>`, validates schema version and message type, then begins one Postgres transaction.
- It inserts `inbox(request_id, message_id, execution_id)` with `ON CONFLICT (request_id) DO NOTHING`.
- On a newly inserted inbox row, it checks whether the execution exists; if absent, it inserts `execution` with `infrastructure_state='accepted'`, prompt content type/body, Harness profile, serialized `runner_requirements`, and correlation ID.
- It commits the transaction before returning HTTP 202 with `ExecutionAcceptanceEnvelope`.
- There is no delivery-row creation in this handler. The acceptance transaction currently creates the inbox and accepted execution only.
- The route is registered by `execution_api::router` and mounted by `http::serve`.

### 1.2 Existing idempotency behavior requires explicit review

The current `submit_execution` code uses `request_id` as the unique inbox conflict key but does not compare the existing row's `message_id`, `execution_id`, or a semantic payload hash when the insert conflicts. The duplicate response is constructed using the incoming request's `message_id` and `execution_id`.

This is a verified code observation, not yet a declared defect or an authorized behavior change. D-1 design must determine the intended compatibility contract and whether a separate bounded fix is required. In particular, it must not assume the current inbox mechanism already guarantees “same request ID + same payload returns the original result; changed payload conflicts.”

### 1.3 Platform snapshot

Source: same `execution_api.rs`, function `get_execution`.

- Snapshot reads `infrastructure_state`, `binding_epoch`, `runner_id`, `observed_at`, and `version`.
- The response currently sets `delivery_id: None`.
- This is evidence that delivery identity is not currently surfaced through this snapshot response; any change must be assessed against `IVP-SEM-PLATFORM-001` and the SDK/client contract.

### 1.4 Release transaction and lock order

Source: same `execution_api.rs`, function `request_release`.

- The handler starts a transaction and selects the `execution` row `FOR UPDATE` before making the release disposition decision.
- The existing design therefore establishes execution-first locking at the start of the release path. D-1 must inspect the remainder of this function and all other cross-table writers before proposing any allocator lock sequence.
- Preserve the R3-01 global order documented by the data-channel implementation: execution row before delivery row.

### 1.5 Data-channel claim

Source: `Idevance/sem/crates/sem-infrastructure/src/identity/data_api.rs`, functions `poll_endpoint` and `claim_once`.

- Poll is Runner-initiated HTTP long-poll; it repeatedly calls `claim_once` until a delivery/release is returned or the wait deadline elapses.
- Claim revalidates the data session inside the transaction, checks the current Runner/key/session state, and applies the dispatch eligibility predicate.
- The candidate query selects a queued delivery for the session's `runner_id`; it requires a fresh heartbeat, accepting/not draining state, healthy/degraded supervisor, a fresh resource report, prompt-size compliance, an unbound execution, and no unresolved uncertain execution.
- Claim locks the `execution` row before updating the `execution_delivery` row, then writes `execution.runner_id` and `execution.binding_epoch` in the same transaction.
- Claim is the current binding linearization point; the delivery already carries a non-null `binding_epoch`.
- Release handover is processed separately from new-dispatch eligibility and must remain available to draining/unhealthy Runners as required by the protocol.

### 1.6 Existing delivery persistence

Source: `Idevance/sem/migrations/0006_runner_data_channel.sql`.

- `execution_delivery` stores `delivery_id`, `execution_id`, `runner_id`, `computer_id`, non-null `binding_epoch`, Harness profile, opaque prompt, correlation ID, lifecycle state, and release timestamps.
- The partial unique index `uq_delivery_active_per_computer` permits at most one non-terminal delivery per Computer across `queued`, `delivered`, and `receipt_accepted`.
- No delivery-creation worker/outbox is evidenced by the files inspected in this pass.
- The migration's FK and uniqueness constraints must be incorporated into the allocator concurrency design; do not rely on application-only checks.

### 1.7 Computer↔Runner ownership evidence

Source: `Idevance/sem/crates/sem-infrastructure/src/identity/store.rs` and identity schema/migrations.

- The identity store maps an active Runner to a Computer and handles `uq_runner_active_per_computer` as `ComputerOccupied`.
- This pass has not yet fully revalidated all migration constraints and re-enrollment/revocation cases. The exact selection query and authoritative candidate set remain open.

## 2. Preliminary design implications (not final decisions)

1. The current acceptance handler already has a durable transaction boundary. Synchronous transactional allocation is therefore a plausible low-component-count option, but it may increase acceptance latency and introduce contention while candidate selection runs.
2. A transactional outbox is a plausible alternative if acceptance should remain fast and allocation must recover asynchronously. It requires a durable outbox schema, worker lifecycle, idempotent consumption, and observability not evidenced in the current files inspected.
3. The current `execution_delivery` schema requires a concrete `runner_id` and `computer_id`; it does not directly represent an unassigned accepted execution. “No eligible Computer” therefore cannot be handled by silently inserting a partial delivery.
4. `execution.binding_epoch` is NULL until claim, while `execution_delivery.binding_epoch` is non-null before claim. D-1 must define how the delivery epoch is minted and how it is related to the execution binding; do not assume that claim should mint or increment it.
5. The current inbox duplicate path is not payload-hash protected. D-1 must either establish a compatible correction or split the concern into a separately authorized idempotency fix before claiming robust duplicate/retry semantics.
6. Claim-time eligibility remains authoritative. Enqueue-time candidate selection can be a routing hint, but must not bypass or weaken the claim transaction's full predicate.

## 3. Evidence gaps still open

- Complete current migration inventory and exact schema constraints for `execution`, `inbox`, `computer`, and `runner`.
- Full `request_release` cross-table mutation and every code path that touches both execution and delivery.
- Exact `ExecutionRequest.runner_requirements` schema and current matching semantics (the acceptance handler stores it as JSONB but this pass has not established a consumer).
- Current test coverage for platform acceptance, duplicate inbox requests, release races, and claim races.
- Whether there is already a scheduler/outbox/worker abstraction elsewhere in SEM.
- Current operational deployment model and whether a background allocator worker can be safely run as part of sem-server or a separate process.

## 4. Next design-review actions

1. Complete the above evidence gaps against the same verified SEM HEAD.
2. Compare synchronous transactional allocation, transactional outbox, and explicit pending-allocation state against the actual schema and operational model.
3. Make an explicit recommendation for no-candidate behavior and epoch allocation.
4. Produce the D-1 architecture decision record and implementation Task draft only after these questions are resolved.
