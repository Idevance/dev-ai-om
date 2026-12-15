# SEM D-1 Implementation Task — Durable Allocation Bridge

- Task ID: SEM-D1-IMPLEMENT-001
- Status: **Completed — merged to Idevance/sem main on 2026-12-15; production migration and deployment remain separately unauthorized**
- Provider repository: Idevance/sem
- Design authority: [SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING](SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md)
- Source evidence: [SEM-D1-SOURCE-REVALIDATION-2026-12-15](SEM-D1-SOURCE-REVALIDATION-2026-12-15.md)
- Protocols: IVP-SEM-PLATFORM-001, IVP-SEM-RUNNER-DATA-001
- Scope clarification: runner_requirements.capabilities and supervision_mode matching are deferred. Do not implement or test capability-based routing.

## 1. Goal

Implement the missing production path that converts a durably accepted SEM execution into a durable queued Runner delivery, without changing the existing Runner HTTP long-poll wire contract.

Target flow:

POST /internal/sem/v1/executions
→ atomic Inbox + accepted execution + allocation outbox
→ asynchronous allocator selects active Computer/Runner
→ durable queued execution_delivery carrying provisional first-binding epoch 1
→ existing Runner long-poll claim
→ existing receipt / observation / release fencing.

The platform 202 response continues to mean durable acceptance only. It does not promise a selected Computer, Runner receipt, Harness start, or business completion.

## 2. Normative design rules

1. Use transactional outbox + allocator worker. No synchronous Computer allocation in the platform request handler.
2. A queued delivery is a provisional allocation, not an execution binding.
3. Formal binding occurs only in the existing claim_once transaction when it atomically changes delivery queued→delivered and writes execution runner_id/binding_epoch.
4. Keep execution.binding_epoch and execution.runner_id NULL until claim commits.
5. SEM alone issues binding epochs. D-1 V1 uses provisional epoch 1 for every unbound queued delivery; no execution-scoped epoch counter is added. Actual execution binding fields remain NULL until claim.
6. Same allocator operation retry reuses the same delivery. A replacement after safe pre-claim retraction also carries epoch 1 because no binding has committed; delivery_id distinguishes attempts.
7. Reallocation is permitted only before claim, under execution-first locking, after atomically retracting the old queued delivery. No automatic rebind after claim or unresolved uncertain.
8. Every transaction touching execution and delivery locks execution first, then delivery. If outbox rows are locked in the same transaction, establish and document one global order and apply it consistently to every writer.
9. Preserve the C3 partial unique constraint: at most one non-terminal delivery per Computer.
10. Preserve current claim-time gates: session/Runner/key validity, heartbeat freshness, accepting_work, not draining, supervisor healthy/degraded, resource report freshness, 4 MiB prompt ceiling, execution unbound, no unresolved uncertain.
11. Do not implement capabilities or supervision_mode matching. Do not claim these request fields are enforced.
12. No automatic uncertain reconciliation, no WSS, no Runner-side code, no TLS rollout, no log/stdout/progress streaming.

## 3. Bounded file scope

The implementer must first revalidate current SEM main and map exact paths. Expected scope is limited to:
- Existing platform execution acceptance handler and its application/service boundary.
- New allocator/outbox application service and worker lifecycle, hosted by the existing SEM server process unless source/operational evidence requires a separate binary.
- PostgreSQL repository code for allocation outbox and delivery creation.
- New forward-only SQL migration(s).
- Existing execution and delivery domain types only where required.
- Unit, repository integration, API and concurrency tests.
- SEM-local OpenAPI/schema/behavioral protocol drafts only if externally observable contract behavior changes.

Do not edit unrelated Runner, MCP, AI-PM, frontend or infrastructure repositories. Do not change deployment manifests or production configuration unless a separate deployment subtask is authorized.

## 4. Required implementation components

### 4.1 Acceptance transaction

Within one transaction:
- Validate the authenticated request.
- Insert Inbox idempotency record with immutable canonical semantic payload hash.
- Same request_id + same hash returns the original execution ID and stable acceptance result.
- Same request_id + different hash returns HTTP 409 conflict.
- Insert accepted execution if new.
- Insert exactly one allocation outbox row keyed uniquely by execution ID.
- Commit before returning 202.

Concurrent duplicate requests must converge on the same execution and outbox row. A lost HTTP response after commit must be recoverable by retrying the same request key.

### 4.2 Outbox and worker

Implement a durable allocation outbox with:
- Unique execution ID.
- Explicit state: pending, leased, retry_wait, completed, cancelled, dead.
- Attempt count, next-attempt timestamp, lease owner/expiry, last structured error, timestamps.
- Indexed pending/lease-expired scan.
- Bounded lease and retry policy.
- Atomic completion with delivery insertion.
- Graceful worker shutdown and restart recovery.

Correctness must not depend on in-memory queues or timers. The database outbox is authoritative.

### 4.3 Candidate selection

Candidate routing must:
- Join active Computer to its currently active Runner registration.
- Exclude Computer with any non-terminal delivery.
- Exclude candidates blocked by existing uncertainty/slot/release invariants.
- Use only persisted facts and deterministic ordering.
- Omit capability and supervision-mode matching entirely.

Allocator selection is provisional. Existing claim-time admission remains authoritative. If the candidate becomes ineligible before claim, the delivery must not be handed out; safely retract/reallocate only while execution is unbound and under execution-first locking.

### 4.4 Epoch and delivery creation

Under the execution row lock:
- Verify execution is accepted, not released, unbound and eligible for allocation.
- Use provisional binding_epoch = 1. Do not add an execution epoch counter in V1.
- Insert queued delivery with exact execution/computer/runner tuple, epoch, opaque prompt, Harness profile and correlation ID.
- Mark outbox completed in the same transaction.

Unique-index conflict is a normal concurrency result: rollback/reload and try another candidate or retry later. Never leave an outbox item completed without a committed delivery unless it is explicitly cancelled/dead with a durable reason.

### 4.5 Release interaction

Integrate allocation outbox cancellation with existing request_release:
- Release and allocator serialize on execution-first locking.
- Release before allocation prevents delivery creation.
- Allocation before release may create queued delivery, which release retracts in the same release transaction.
- No allocator retry may resurrect a released execution.
- Bound release behavior remains unchanged and uses the committed binding epoch.

### 4.6 Recovery and observability

Provide a bounded reconciliation path for accepted, unreleased, unbound executions whose allocation item is missing or incomplete. Recovery must be idempotent and must not resurrect released, bound, uncertain or terminal work.

Emit structured logs/metrics for allocation backlog, oldest age, attempt count, latency, no-candidate reason, slot conflicts, lease expiry, dead items, stale queued deliveries, and release/claim/allocation races. Never log prompt body, signatures, tokens, private keys or credentials.

## 5. Required acceptance tests

At minimum, automate:

1. New platform request atomically creates Inbox + accepted execution + outbox, but no delivery inline.
2. 202 returned after durable commit; no candidate still returns accepted 202.
3. Same request ID + same semantic payload returns original execution.
4. Same request ID + changed semantic payload returns 409.
5. Concurrent identical submissions create one execution and one outbox row.
6. Allocator creates exactly one queued delivery for one eligible Computer/Runner.
7. Queued allocation leaves execution binding fields NULL.
8. No active Computer/Runner results in durable retry, not lost work.
9. Capability and supervision-mode differences do not block allocation.
10. Computer retired or Runner revoked between scan and transaction is rejected.
11. Two allocator workers racing on one execution create at most one active delivery.
12. Two executions racing for one Computer respect C3 uniqueness.
13. Allocator crash before commit safely retries.
14. Allocator crash after commit does not duplicate delivery or epoch.
15. Claim atomically binds execution and changes delivery to delivered.
16. Claim racing with reallocation has exactly one winner.
17. Reallocation retracts old queued delivery and keeps provisional epoch 1.
18. Release before allocator commit prevents delivery creation.
19. Release after allocator commit retracts queued delivery.
20. Claim before release causes existing bound-release path.
21. Unresolved uncertain blocks reallocation/new dispatch.
22. Stale epoch is rejected by receipt/observation paths.
23. Prompt above 4 MiB is never claimable.
24. Outbox lease expiry and worker restart recover pending work.
25. Reconciliation repairs missing outbox idempotently.
26. All cross-table writers comply with the documented global lock order; deterministic race tests prove it.

Every test must assert both API result and durable database state.

## 6. Migration, rollout and rollback

- Add forward-only migrations; do not rewrite applied migrations.
- Include constraints and indexes for unique execution allocation item, pending outbox scan, lease state, and existing C3 semantics.
- Backfill strategy must be explicit. Existing accepted/unbound executions at migration time must be reconciled idempotently; do not blindly enqueue released, bound, uncertain or terminal executions.
- Rollout: schema first; deploy allocator disabled or in dry-run mode if existing runtime supports it; verify backlog/candidate metrics; enable allocator; observe no duplicate active delivery and no release resurrection.
- Rollback: stop allocator worker first; retain outbox and delivery rows; do not delete committed deliveries or alter historical binding epochs. Reverting application code must leave schema backward-compatible. Destructive cleanup requires separate approval.

## 7. Protocol and event alignment

- Keep Runner Data V1 HTTP long-poll and all six endpoint schemas unchanged.
- Do not emit binding-established at allocation time.
- If a binding-established callback is implemented, emit only after claim transaction commits and include actual delivery/Runner/Computer/epoch identity. Update Platform behavioral draft, OpenAPI, callback schema and AI-PM consumer contract together.
- If callback delivery is outside this bounded SEM implementation, document it as a separate bilateral integration task; do not fake an event or claim the platform has observed binding.
- Keep central protocol status Draft/Proposed until implementation and conformance evidence are reviewed.

## 8. Definition of done

- [x] Current SEM HEAD and exact files revalidated.
- [x] Source-wide inventory of execution/delivery/outbox writers completed.
- [x] Global lock order documented and race-tested, including real Runner poll/claim and signed Release endpoints in both lock-winning orders.
- [x] Forward-only migration and safe backfill reviewed.
- [x] Platform request idempotency fixed and tested.
- [x] Outbox acceptance and worker lifecycle durable across crashes.
- [x] Candidate selection ignores capability matching as instructed.
- [x] Provisional queued deliveries carry epoch 1; actual execution binding fields remain NULL until claim.
- [x] Queued delivery remains provisional; claim remains binding linearization point.
- [x] Release, claim, allocation and reallocation races pass.
- [x] C3, uncertainty and 4 MiB constraints remain intact.
- [x] Workspace tests pass (212/212); Format and Clippy pass; final-head CI and protocol validation pass.
- [x] No Runner repository changes.
- [x] PR #39 merged to main via squash commit `89cb8d0beff937d55977da7e83818dfdd466ee04`.
- [x] Central protocol/register updated with implementation commit and conformance status.

## 8.1 Explicit follow-ups / rollout boundary

- Dedicated metrics/exporter and authenticated operator retry command remain follow-up work; current observability is structured tracing plus the operator runbook.
- GET execution snapshot delivery_id projection and binding-established callback remain bilateral integration follow-ups.
- Capability and supervision-mode matching remain deferred.
- Migration 0009 has **not** been run against production; production rollout requires a separate migration window and authorization.
- SEM/Runner production deployment has **not** occurred.

## 9. Authorization

This task document defines a bounded implementation proposal. It does not itself authorize source changes, migrations, deployment or production data changes. Implementation begins only after the Owner explicitly approves SEM-D1-IMPLEMENT-001.
