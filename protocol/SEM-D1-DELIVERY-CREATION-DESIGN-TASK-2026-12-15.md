# SEM D-1 — Delivery Creation Bridge Design Task

- Task ID: `SEM-D1-DESIGN-2026-12-15`
- Status: **Proposed — design/review only; implementation not authorized**
- Provider: `Idevance/sem`
- Related protocols: `IVP-SEM-RUNNER-DATA-001` (Draft), `IVP-SEM-RUNNER-IDENTITY-001` (Draft), `IVP-SEM-PLATFORM-001` (Draft)
- Decision dependency: `SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md` — Scheme A HTTP long-poll is fixed for V1.
- Baseline reported by the 2026-12-15 survey: `Idevance/sem @ 949bbc8`; central protocol consolidation: `Idevance/dev-ai-om @ bab2d3b`.
- Scope: inspect current source, produce a reviewed D-1 design, and prepare a separately authorizable implementation task. Do not modify SEM or Runner implementation code in this task.
- D-1 proposed architecture: [SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING](SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md). It recommends transactional outbox + allocator; allocation is provisional, and Runner claim remains the binding linearization point.
- Owner scope clarification: capability matching (`runner_requirements.capabilities` and `supervision_mode`) is deferred and MUST NOT block D-1. Retain only coding/runtime identity and claim-admission checks.
- Initial source findings: [SEM-D1-SOURCE-REVALIDATION-2026-12-15](SEM-D1-SOURCE-REVALIDATION-2026-12-15.md) (partial; remaining evidence gaps are listed there).

## 1. Problem statement

SEM already accepts platform executions and has a Runner data channel with six endpoints. The Runner poll path can claim a queued `execution_delivery`, atomically bind the associated `execution`, and return the delivery. However, the production path that creates the queued delivery is absent at the surveyed SEM baseline. Without that first-mile bridge, the poll endpoint has no production-created work to return.

D-1 must define and close the gap:

`Platform accepts execution → select eligible Computer/Runner → allocate binding epoch → persist queued delivery → Runner poll claims it → receipt/observations proceed under the existing protocol`.

The task must distinguish facts verified against the current default branch from design proposals. Revalidate the baseline before designing; do not assume the reported commit is still HEAD.

## 2. Non-goals and hard boundaries

1. Do not implement or merge code in SEM, Windows Runner, or Linux Runner.
2. Do not change database migrations, schemas, OpenAPI, JSON Schema, endpoints, or deployed configuration.
3. Do not implement Runner clients, TLS ingress, WSS, log streaming, stdout/stderr, progress streaming, uncertain reconciliation, multi-slot execution, or business Task lifecycle.
4. Do not move business authorization or completion ownership from AI-PM to SEM.
5. Do not allow Runner clients to choose their own Computer, Runner, execution, or binding epoch.
6. Do not weaken the existing session gate, claim eligibility predicate, C3 single-active-delivery constraint, uncertainty principle, release fencing, or first-bind-wins behavior.
7. Do not mark either Runner protocol Approved/Active. D-1 design completion does not itself wire-freeze the protocol.
8. Any discovered defect outside D-1 must be recorded as a separate follow-up, not silently absorbed into this task.

## 3. Required source revalidation

Inspect and cite exact paths, symbols, and line ranges from the current default branch. At minimum:

- Platform-facing execution acceptance route, request DTO, validation, authorization, idempotency/inbox behavior, response semantics, and execution insert transaction.
- Execution domain/application ports and repository adapters; identify the actual point at which an execution becomes durably accepted.
- Current execution schema and all migrations affecting `execution`, `execution_delivery`, Computer/Runner ownership, unique indexes, and status constraints.
- Runner enrollment/identity ownership: how `computer_id` maps to an active `runner_id`, whether one-to-one is enforced, and what happens on revoke/retire/re-enrollment.
- Heartbeat/resource state and the exact dispatch-eligibility predicate used by `claim_once`.
- `request_release` and all code paths touching both `execution` and `execution_delivery`; preserve the global row-lock order (execution first, delivery second) established by R3-01.
- Poll/claim, receipt, observation, and release handover handlers.
- Existing idempotency keys, payload hashes, audit events, error envelopes, tracing/correlation propagation, and tests.
- Current SEM ↔ AI-PM platform protocol and any caller assumptions about synchronous acceptance versus dispatch completion.

The survey's reported evidence is a starting hypothesis, not a substitute for current-source verification. The previous survey identified `crates/sem-infrastructure/src/identity/data_api.rs` for the data channel and migration `0006_runner_data_channel.sql` for the delivery table. Resolve the exact current source location of the platform execution API rather than assuming a path.

## 4. Design questions that must be answered

### D1-A — Trigger and transaction boundary

- Is delivery creation performed inside the existing platform execution-acceptance transaction, by an application service called from it, or by a durable outbox/worker?
- Compare the options against the existing execution inbox/idempotency semantics, failure atomicity, operational complexity, and recovery.
- State exactly what a successful platform response guarantees: execution accepted only, or execution plus durable queued delivery.
- A transient failure must not leave an accepted execution permanently undispatchable without a durable, observable retry/recovery path.
- Do not introduce a second source of truth for whether the platform request was accepted.

### D1-B — Computer and Runner selection

- Define the candidate set and deterministic selection policy.
- Identify whether selection is over Computer, Runner, or a Computer→active Runner binding. The persisted delivery must target the `runner_id` used by the existing poll query and retain the matching `computer_id`.
- Define eligibility at enqueue time separately from eligibility at claim time. Claim-time checks remain authoritative and must be re-evaluated inside the existing claim transaction.
- Consider identity active/revoked/retired state, latest heartbeat, `accepting_work`, `draining`, supervisor state, active execution count, resource report freshness, unresolved `uncertain`, single-slot constraints, and prompt size.
- Do not duplicate the entire claim predicate in a way that can drift. Prefer a shared deterministic eligibility component or clearly define enqueue as best-effort candidate selection with claim as final admission.
- Define behavior when no candidate exists: reject, retain an unassigned accepted execution, or persist a separately modeled pending-allocation record. Evaluate each against the current schema and platform contract; do not invent a new state without explicit approval.

### D1-C — Binding epoch authority and generation

- Define the single authority that allocates `binding_epoch`.
- Reconcile the current schema: `execution.binding_epoch` is nullable until claim; `execution_delivery.binding_epoch` is non-null and is returned to Runner; claim copies the delivery epoch into the execution binding.
- Specify initial epoch, monotonicity scope, overflow behavior, retry behavior, and whether V1 ever rebinds. The existing V1 policy says rebind requires operator reconciliation; do not add automatic rebind.
- Explain how concurrent delivery creation, duplicate platform submissions, release, and claim races cannot allocate conflicting epochs.
- The epoch must be allocated once and persisted before the delivery becomes claimable. It must never be regenerated on retry.

### D1-D — Persistence, constraints, and atomicity

- Define the transaction and lock sequence. Preserve the established global order for transactions touching both execution and delivery: lock execution first, then delivery.
- Show the exact proposed insert/update order and all predicates.
- Preserve the partial unique constraint allowing at most one non-terminal delivery per Computer (`queued`, `delivered`, `receipt_accepted`).
- Add or recommend constraints/indexes only when supported by a demonstrated race or query need; identify migration/backfill implications.
- Ensure no partial state can expose a delivery without its execution binding metadata, or vice versa, unless the design explicitly explains why the current claim transaction remains the sole binding linearization point.
- Define transaction rollback behavior for unique conflicts, stale candidate selection, release races, and storage failures.

### D1-E — Idempotency, concurrency, and recovery

- Define the idempotency anchor for delivery creation and its relationship to the existing platform execution idempotency/inbox key.
- Same key + same semantic payload must return/recover the same accepted execution/delivery; same key + different payload must conflict.
- Define concurrent duplicate submissions, concurrent allocator workers, two executions targeting one Computer, and races with claim/release/revoke.
- Define durable retry/reconciliation for accepted executions with no delivery. Include bounded retry/backoff, maximum age/attempt policy, metrics, and operator-visible terminal diagnosis. Do not turn elapsed time or lost connectivity into process-exit evidence.
- No automatic reassignment after a delivery has bound a Runner or after an unresolved `uncertain` observation.

### D1-F — API, errors, and observability

- Prefer preserving the existing Platform↔SEM wire contract unless evidence shows it cannot express the required acceptance semantics.
- If an externally observable change is necessary, list exact request/response/error changes and update `IVP-SEM-PLATFORM-001` plus provider-owned OpenAPI/schema in a coordinated proposal.
- Define errors for no eligible Computer, capacity conflict, duplicate/conflicting request, unavailable allocator, and durable persistence failure. Reuse existing error conventions where possible.
- Define structured log/trace fields: platform request/inbox id, execution_id, delivery_id, computer_id, runner_id, binding_epoch, allocation attempt, correlation_id, decision reason, and transaction outcome. Never log prompt body or credentials.
- Define metrics for accepted-without-delivery backlog, allocation latency, no-candidate outcomes, retries, conflicts, and per-Computer active-delivery saturation.

## 5. Required design alternatives and recommendation

Compare at least these approaches:

1. **Synchronous transactional allocation** as part of execution acceptance.
2. **Transactional outbox + allocator worker** with durable asynchronous delivery creation.
3. **Accepted execution + durable pending-allocation state** with a separately modeled allocator lifecycle.

For each, assess atomicity, API latency/semantics, failure recovery, idempotency, lock contention, migration cost, operability, and compatibility with existing schema. Select one recommendation and state rejected alternatives and reasons. If none can be selected from verified evidence, mark the decision TBD and list the exact evidence/owner decision needed.

## 6. Required deliverables

Create a D-1 design package in the central `Idevance/dev-ai-om` repository:

1. Source-revalidation report with exact current commit SHA, paths, symbols, and line evidence.
2. D-1 architecture decision record with options, recommendation, transaction boundary, selection policy, epoch authority, and rationale.
3. Sequence diagram for successful allocation, no eligible Computer, duplicate submission, allocator retry, claim race, and release race.
4. Transaction/locking diagram and concurrency table.
5. Proposed schema/index/migration delta, or explicit statement that no schema change is required.
6. Idempotency and recovery specification.
7. Error/metrics/audit specification.
8. Test plan with executable scenarios and expected database/API outcomes.
9. A separate implementation Task draft with bounded SEM-only file scope, migration/API/schema impact, rollout/rollback, and acceptance criteria.
10. Update the protocol catalog/register to link the D-1 design and track its status. Keep `IVP-SEM-RUNNER-DATA-001` Draft and mark delivery creation Proposed until implementation is merged and conformance evidence exists.

## 7. Minimum conformance and race scenarios

The design must include expected outcomes for at least:

1. One accepted execution, one eligible Computer, one queued delivery.
2. No eligible Computer at acceptance.
3. Two eligible Computers and deterministic selection.
4. Duplicate platform request, same payload.
5. Duplicate platform request, changed payload.
6. Two concurrent identical requests.
7. Two distinct executions competing for one Computer.
8. Two allocator workers racing on the same execution.
9. Allocation racing with Runner heartbeat becoming draining.
10. Allocation racing with Runner revoke or key/session invalidation.
11. Claim racing with allocation commit.
12. Claim racing with platform release.
13. Allocation racing with platform release.
14. Unique-index conflict and safe recovery.
15. Database failure before commit.
16. Database/network failure after commit but before response.
17. Accepted execution with a missing delivery detected and recovered.
18. Delivery row created with epoch but execution binding still NULL before claim (verify this is intended and safe under current first-bind-wins semantics).
19. Stale/incorrect epoch cannot be claimed or observed.
20. Unresolved `uncertain` blocks new dispatch and does not trigger reassignment.
21. Computer has a non-terminal delivery; a second delivery cannot be created.
22. Release of queued delivery retracts it without poll handout.
23. Release after claim is handed over exactly once.
24. Prompt over the existing 4 MiB limit never becomes claimable.

## 8. Acceptance criteria for this design task

- [ ] Current SEM main and relevant migration history revalidated; baseline SHA recorded.
- [ ] Every implementation claim supported by exact path/symbol/line evidence.
- [ ] Existing claim eligibility and R3-01 lock ordering accurately represented.
- [ ] All three allocation approaches compared; one recommendation or explicit TBD.
- [ ] Computer→Runner identity mapping proven from schema/code.
- [ ] Epoch generation authority and V1 no-rebind semantics unambiguous.
- [ ] Transaction atomicity, idempotency, race handling, retry and recovery fully specified.
- [ ] Existing C3 single-active-delivery, uncertainty and release invariants preserved.
- [ ] Platform API acceptance semantics and compatibility addressed.
- [ ] At least 24 scenarios specified with expected durable state and caller response.
- [ ] Separate implementation Task draft produced; no code changes made.
- [ ] Central register/catalog links updated; protocol remains Draft.
- [ ] Central documentation commit pushed and re-fetched from remote.

## 9. Implementation authorization gate

This document authorizes **design and task preparation only**. A separate explicit authorization is required before:
- modifying SEM source, tests, migrations, OpenAPI or JSON Schema;
- changing AI-PM↔SEM API behavior;
- deploying allocator workers or background jobs;
- changing production configuration or database state;
- modifying either Runner repository.

The implementation Task must be reviewed against the final design and explicitly authorized before code work begins.
