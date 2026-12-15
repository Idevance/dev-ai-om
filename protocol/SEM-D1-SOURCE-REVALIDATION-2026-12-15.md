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


## 5. Second-pass findings — requirements, allocation semantics, and release fencing

### 5.1 Exact `runner_requirements` wire shape

Source: `Idevance/sem/docs/protocol/openapi/platform-sem-v1-draft.yaml`, `ExecutionRequest` schema (lines 334–366); behavioral contract `docs/protocol/PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md` (lines 85–110).

- `runner_requirements` is a required object with exactly two required fields:
  - `capabilities`: unique array of strings.
  - `supervision_mode`: enum `unattended | supervised`.
- Unknown properties are rejected by `additionalProperties: false`.
- The behavioral draft explicitly limits these to infrastructure capability constraints; they are not business priority or Task eligibility.
- The acceptance handler serializes the DTO to JSONB in `execution.runner_requirements` (execution_api.rs, `submit_execution`).
- In the production claim SQL inspected in `identity/data_api.rs::claim_once`, the predicate does not reference `execution.runner_requirements` or `harness_profile`; it selects already-created deliveries by `runner_id`, then rechecks heartbeat/admission/supervisor/resource/prompt/uncertainty/unbound predicates.
- Therefore the wire shape is known, but the matching semantics for `capabilities` and `supervision_mode` are not demonstrated by the inspected production code. Do not infer that these constraints are currently enforced. D-1 must define exact matching semantics and prove the implementation path, or record a separate enforcement gap.

### 5.2 Current identity ownership constraints

Source: `migrations/0002_computer_identity.sql`.

- `computer.status` is `active | retired`; retirement is terminal by the check constraint.
- `runner.computer_id` references Computer; Runner status is `active | revoked`.
- Partial unique index `uq_runner_active_per_computer` enforces at most one active Runner registration per Computer.
- A Runner may be revoked; a Computer may be retired. A selection query must join both tables and require `computer.status='active'` and `runner.status='active'`.
- The active registration is one-to-one in the Computer→active Runner direction; a Computer can retain historical revoked Runner rows. The selected delivery must persist the exact Runner and Computer tuple, and claim must still validate the session-bound Runner identity.

### 5.3 Claim-time dispatch admission is concrete and authoritative

Source: `crates/sem-infrastructure/src/identity/data_api.rs::claim_once` (source lines 869–1075).

The current claim transaction:
1. Revalidates session, Runner active state, revoked state, expiry, and current key version under `FOR SHARE` locks.
2. Selects the oldest queued delivery for the session Runner.
3. Requires no release request; `accepting_work=true`; `draining=false); heartbeat newer than configured liveness floor; supervisor `healthy | degraded); a resource report newer than configured resource floor; prompt bytes within configured maximum; execution still unbound; and no unresolved `uncertain` observation for that Runner.
4. Locks `execution` first, then updates `execution_delivery` while re-running admission predicates.
5. In the same transaction, copies the delivery's pre-existing epoch into `execution.runner_id/binding_epoch` and commits.
6. Release handover uses the same execution-before-delivery lock order and is intentionally not blocked by new-dispatch admission predicates.

Enqueue-time selection must not claim to be final admission. It may choose a candidate using a documented snapshot, but claim-time checks remain authoritative. If a candidate becomes ineligible after allocation, the design must define whether the queued delivery remains pinned, is safely retracted/reallocated before any binding, or is held for operator action. Automatic rebind after a binding or unresolved uncertainty is out of scope.

### 5.4 Critical contract/implementation discrepancy: when is a binding established?

Evidence from current source and existing draft contracts is not fully aligned:

- `migrations/0006_runner_data_channel.sql` requires `execution_delivery.binding_epoch BIGINT NOT NULL CHECK (binding_epoch >= 1)`. Therefore the epoch is persisted when a delivery row is created, before Runner poll claim.
- `identity/data_api.rs::claim_once` treats claim as the binding linearization point: it locks the execution, changes delivery `queued→delivered`, and only then writes `execution.runner_id/binding_epoch` on the execution row.
- The SEM Platform behavioral draft says the epoch is assigned when a Runner binding is established, not at initial acceptance; it describes `execution.binding_established` emitted after selecting a Runner and durably reserving capacity (lines 127–129 and 363–395).
- The current platform acceptance/snapshot/release implementation inspected does not show that binding event/outbox path.
- The central Runner Data Protocol describes `binding_epoch` as fixed at delivery creation, while the claim code describes first-bind-wins at claim.

This is not a wording-only issue. It determines when the platform is told the execution is bound, whether release must use the bound or unbound branch while a delivery is queued, and whether a queued delivery may be safely moved to a different eligible Runner before claim. D-1 must explicitly choose and reconcile one lifecycle model across:
  (a) the Platform protocol and event contract,
  (b) `execution_delivery.binding_epoch`,
  (c) `execution.runner_id/binding_epoch`,
  (d) release linearization and unbound-release tombstones,
  (e) claim-time first-bind-wins.

No final epoch recommendation is made in this report.

### 5.5 Release currently serializes on execution then mutates queued delivery

Source: `crates/sem-infrastructure/src/execution_api.rs::request_release` (source lines 299–455).

- It locks the `execution` row `FOR UPDATE` before checking the binding and release state.
- For an unbound release (`execution.binding_epoch IS NULL`), it marks queued deliveries for the execution as `retracted`; for delivered/receipt_accepted deliveries it sets `release_requested_at`.
- It then inserts `release_log`, updates execution release state and commits.
- This is consistent with the documented execution-first global lock order.
- The implementation does not show a separate immutable dispatch-fence table or an event outbox for `execution.unbound_release_applied`. The current code's unbound release outcome is represented by execution state + release_log. The behavioral draft's P0-07 companion says the dedicated sequencer/persistence and runtime tests do not exist yet. Treat full P0-07 as a contract/runtime gap, not as an already completed tombstone/event implementation.

### 5.6 Allocation options — updated preliminary assessment

**Synchronous transactional allocation** is attractive only if the API's 202 meaning is changed to imply that a concrete Computer/Runner reservation and delivery are committed, or if acceptance and reservation are deliberately made the same operation. This conflicts with the current Platform behavioral draft, which explicitly says 202 means durable acceptance only and does not mean a Runner has been selected. It also requires deciding what happens when no candidate is eligible.

**Transactional outbox + allocator worker** preserves the current acceptance semantics: commit Inbox + accepted execution + allocation-request outbox atomically; return 202; allocator selects a candidate and creates the delivery. It naturally supports retry/recovery and delayed candidate availability. However, current migrations/source inspected do not evidence an allocation outbox/worker, and it requires a new durable state/schema, worker ownership, retry policy, and a defined point for binding event/epoch allocation. It also does not by itself resolve the pre-claim binding ambiguity above.

**Explicit pending-allocation state** can make no-candidate and backlog semantics visible, but requires an additional lifecycle model/state and reconciliation behavior. The current execution state decoder only supports `accepted` and `release_requested`; adding states requires coordinated code, DB constraints, snapshots, protocol schemas and AI-PM projection changes. It is therefore not a minimal D-1 change.

**Provisional recommendation: do not freeze the architecture yet.** The current Platform protocol strongly favors durable asynchronous acceptance, which points toward an outbox-backed allocator, but the missing binding-established event/sequencer and pre-claim epoch semantics are upstream design decisions. Before selecting the outbox implementation, reconcile those lifecycle contracts and confirm whether a reservation is a binding or only a tentative allocation. No code change is authorized.

## 6. Remaining evidence and owner decisions

1. Locate and verify the exact initial migration defining `execution`, `inbox`, and `release_log`, including request-id uniqueness, payload-hash availability, and execution state constraints.
2. Search the complete SEM source tree for all readers of `runner_requirements`, `harness_profile`, and all execution/delivery writers. The current search connector returned no code-search matches; this report only asserts the inspected production call sites.
3. Confirm whether the Platform event outbox/callback code exists outside the inspected execution API and migrations. The behavioral draft references an event channel, while the current router excerpt only mounts execution API and Runner identity router.
4. Owner decision: is Runner selection + durable capacity reservation the binding event, or does binding occur only when poll claim commits? Align Platform and Runner Data Protocols.
5. Owner decision: if no eligible Runner exists, should SEM keep a durable accepted request pending allocation (preferred if 202 remains acceptance-only), or reject before durable acceptance? The current API contract points to pending acceptance.
6. Owner decision: can a queued, unclaimed delivery be reallocated to another Computer/Runner? If yes, define how old delivery is retracted, how the new epoch advances, and how platform binding events remain ordered. If no, define how stale queued deliveries recover without stranding accepted executions.
7. Owner decision: define the contract for `capabilities` and `supervision_mode` matching. The wire schema is known, but runtime enforcement was not found in the claim predicate inspected.



## 7. Owner scope clarification — capability matching deferred

Owner instruction received after the second-pass review:

- Do not consider Runner capability matching for the current D-1 implementation.
- Defer matching of `runner_requirements.capabilities` and `supervision_mode`.
- Focus this phase on the coding/runtime path required to create and claim deliveries.
- Continue enforcing active Computer/Runner identity, valid session/key, heartbeat/admission, supervisor/resource freshness, single-slot, release fencing, uncertainty quarantine and prompt-size constraints.
- Do not claim that capability requirements are enforced by D-1.

This scope decision is incorporated into [SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING](SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md) and [SEM-D1-IMPLEMENTATION-TASK-001](SEM-D1-IMPLEMENTATION-TASK-001.md).
