# DEV-TASK-176 — Goal-chat transaction, concurrency and Worker fencing extraction, Phase 2O

- Status: **PARTIAL — SOURCE-PINNED GOAL-CHAT SERVICE-LEVEL EXTRACTION**
- Provider: `Idevance/ai-pm`
- Pinned provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Provider tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Central IVP observed blob: `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`
- Scope: Goal-chat only. This report does not extend DEV-TASK-176 into Product, Project, WorkPackage or other Backend domains.
- No central IVP, Backend source, schema, migration, database, frontend or deployment artifact changed.

## 1. Evidence boundary

This phase reads the existing Alpha Goal-chat service implementation at the pinned provider HEAD. It extracts transaction boundaries, lock order, idempotency, Worker leases/fencing, lifecycle terminalization and selected Output/Handoff write paths.

This is an implementation inventory, not HCI-01 V0.4 conformance evidence. The pinned code is the legacy GoalChat/MainConversation/Subject model; it is not the accepted GoalDiscussion/SubjectDiscussion model. No behavior is inferred from the accepted design where source evidence is absent.

No tests, SQL execution, runtime API probes, PostgreSQL concurrency sessions, OpenAPI generation, CI or deployment were run. No test result is claimed.

## 2. Pinned Goal-chat source files

| File | Blob |
|---|---|
| `apps/pm-api/src/pm_goal_chat.rs` | `7c58d8caa647868274a1624c0dc352f38dbc77f5` |
| `crates/pm-application/src/goal_chat/mod.rs` | `6ae242b71e0ddd7b4b956d977de44cf728f15e28` |
| `crates/pm-application/src/goal_chat/execution.rs` | `cfcc105f7461bf75596c2ea35f977e5c4b6b8426` |
| `crates/pm-application/src/goal_chat/lifecycle.rs` | `90e3b6941925f845929673e1e0f50f630d369e16` |
| `crates/pm-application/src/goal_chat/ops.rs` | `fe40a540efca4544bab71e6df904c426122c5ac5` |
| `crates/pm-application/src/goal_chat/workspace.rs` | `4074e95bd4992f1eedb49cf0c24c99db35031ce8` |

## 3. Global Goal-chat transaction and authorization rules

The service module documents a stable write lock order: **GoalChat row → MainConversation row → Execution / child rows**. The source explicitly states that Owner decisions excluded authorization-lock / authorization-TOCTOU fencing. Consequently:

- Each entry point re-evaluates the current principal and OwnerScope through `load_goal_chat` / `ensure_scope_access`.
- The service verifies active-human status from the database; token claims alone do not establish human identity.
- Project OwnerScope uses the current channel-specific Project membership predicate.
- Product OwnerScope is restricted to interactive active humans who are Product Owner/Member and whose Product status is `normal`.
- Resource/tenant/membership/lifecycle failures collapse to Goal-chat 404; the principal/channel gate is 403.
- The initial authorization check is not held under a database lock through the subsequent write. This is consistent with the documented Alpha decision to exclude authorization TOCTOU fencing; it must not be represented as stronger serialization than the source implements.

## 4. User message append — atomic idempotency and sequence

Source: `goal_chat/mod.rs`.

The append path performs request-shape validation, reads GoalChat and current Subject, resolves MainConversation, and computes the canonical submission fingerprint before opening the write transaction. The write transaction then:

1. Locks GoalChat `FOR UPDATE`; rechecks active status and current Subject.
2. Locks MainConversation `FOR UPDATE`.
3. Looks up the partial-unique idempotency key `(tenant, conversation, client_submission_id)` for user messages.
4. For a replay, explicitly compares actor principal, Subject, speaker/kind and payload fingerprint. Exact match returns the original Message and Execution without allocating another sequence; any mismatch is Conflict. A Message without its paired Execution fails closed as an integrity violation.
5. Rejects a new non-replay submission if that Subject already has a queued/running Execution.
6. Atomically increments `main_conversation.next_sequence`, inserts the user Message and inserts its queued Execution in the same transaction.

The transaction therefore serializes user appends on the GoalChat/MainConversation locks and prevents a sequence allocation from surviving a failed Message/Execution insert. The pre-transaction current-Subject check is repeated under lock, so a concurrent Subject selection cannot silently redirect the append.

## 5. Worker claim, lease and fencing

Source: `goal_chat/execution.rs`.

### Claim

- A no-lock scan finds due queued or expired-running candidates. The scan is explicitly not a claim.
- Each candidate is processed in its own transaction; the implementation does not hold several GoalChat locks across a batch.
- Lock order is GoalChat `FOR UPDATE` first, then Execution `FOR UPDATE SKIP LOCKED`.
- Under lock it rechecks GoalChat active status, Execution state and due/lease-expiry using PostgreSQL `now()`.
- It checks the execution deadline and a maximum of five attempts before issuing a lease. Exhausted work is terminalized as failed without a new lease.
- A successful claim increments `claim_generation` and `attempt_count`, stores only the SHA-256 token hash, assigns lease owner/expiry, and returns the plaintext token only in the in-memory claim result.
- The source constants are a 300-second lease, 60-second heartbeat period and 300-second maximum retry backoff.

### Heartbeat and worker writes

Heartbeat is a conditional update requiring running status, matching generation, matching token hash and an unexpired lease according to database time. Zero rows means StaleClaim.

Context Manifest writes also carry the generation/token/lease predicate. The source provides:
- an ungated append using an INSERT…SELECT fence predicate and `MAX(call_no)+1`;
- a gated variant that first locks the Execution row, revalidates the fence, serializes concurrent manifest appends, and enforces the budget in the insert statement.

The gated variant addresses a documented check-then-act race in concurrent member waves: without the Execution row lock, concurrent `MAX(call_no)+1` calculations can collide and a separate preflight budget check can overshoot. Do not assume every call site uses the gated variant without auditing the orchestration call graph.

### Failure and retry

Failure handling is a conditional fenced update. Retryable failures return the Execution to queued with bounded backoff and clear the old lease; non-retryable failures set failed and clear the lease. A stale generation/token/expired lease updates zero rows and returns StaleClaim, so an old Worker cannot persist failure state after losing its claim.

## 6. Final reply and terminalization atomicity

### Worker finalization

`finalize_completed` uses one transaction and the same global lock order:

1. Lock GoalChat and require it still be active.
2. Lock Execution and revalidate running status, generation, token hash and unexpired lease.
3. Increment MainConversation sequence.
4. Create/retain any accepted Output requests and update the non-authoritative cognition digest when supplied.
5. Insert the final assistant `team_reply`.
6. Mark Execution completed and clear lease fields.
7. Commit all effects together.

Thus the source enforces **at-most-one persisted final team reply** through the database uniqueness invariant and makes the final reply and completed state atomic. It does not claim exactly-once external provider invocation; a provider call may have happened before a worker loses its lease or crashes.

### User complete/cancel

`complete_goal_chat` and `cancel_goal_chat` share `transition_to_terminal`:
- Precheck active GoalChat.
- Begin one transaction and lock GoalChat.
- Call `terminalize_for_goal_chat`, which changes queued/running Executions to cancelled and clears lease credentials, and changes pending/running member assignments to cancelled with terminal timestamps.
- Change GoalChat to completed/cancelled, set finished time and increment revision.
- Commit once.

A concurrent terminal transition is resolved by the first successful transaction; the later transition receives Conflict. Because terminalization clears the lease while holding the GoalChat lock, a late Worker finalizer cannot pass the subsequent active/fencing checks.

Execution-level cancel separately locks GoalChat first, changes only queued/running Execution to cancelled, clears lease fields, cancels pending/running assignments and writes the audit in the same transaction. Terminal GoalChat blocks this operation.

## 7. Output, Goal and Handoff transaction observations

Source: `goal_chat/workspace.rs` and `goal_chat/lifecycle.rs`.

- Output creation and retention expose transaction-internal helpers. REST creation/retention lock GoalChat first and reuse those helpers; Worker finalization reuses them inside its fenced finalization transaction.
- Output source Subject and source Messages are checked against the same GoalChat and visible Subject lineage. Source Message IDs are deduplicated while preserving input order. Provenance is recorded at creation; the update request does not accept provenance fields.
- Output retention is idempotent: an already-retained Output returns success; missing Output is 404.
- Output content update checks GoalChat active before issuing a standalone UPDATE; in the inspected implementation it does not take the GoalChat row lock or include an active-status predicate in the UPDATE. This is a **concurrency review candidate**, not a proven runtime defect; a deterministic test would be needed to establish whether it can race terminalization in practice.
- Goal update and confirmation both lock GoalChat before changing Goal rows. Updating a confirmed Goal resets it to pending and increments Goal revision; confirmation does not accept a client-supplied authority field.
- Handoff creation requires completed GoalChat, locks GoalChat while assembling and inserting the immutable sender-side snapshot, and uses unique `(tenant_id, handoff_id)` arbitration. Same actor/contract/fingerprint replay returns the existing record; changed binding/content conflicts.
- Mark-submitted is a sender-side state update. It does not prove receiver receipt, receiver acceptance, ownership transfer or CUT acceptance.

## 8. Reconciliation and open questions

1. The current service's GoalChat/MainConversation/Subject schema and lock model are legacy Alpha implementation facts, not V0.4 Discussion contract implementation.
2. Accepted HCI-01 V0.4 requires a Discussion-wide append-only timeline, message/reference 1:1 anchoring, keyset cursor semantics and a privileged append function. None of those are established by the inspected legacy append path.
3. Existing Alpha append idempotency is based on client_submission_id plus actor/Subject/kind/fingerprint; it is not proof of the accepted V0.4 idempotency contract.
4. Worker claim_generation + token-hash + DB-time lease fencing is a useful existing mechanism, but its migration to the V0.4 Discussion model must be explicitly designed and tested; do not copy old row/lock assumptions blindly.
5. The source-level concurrency review candidate in Output update needs a targeted race test if that path remains in scope for legacy regression.
6. Authorization TOCTOU locking was explicitly excluded by the historical Alpha design; do not claim it is protected by these row locks.
7. This report does not settle central IVP route registration, protocol acceptance, V0.4 implementation completeness, real PostgreSQL evidence or independent review.

## 9. Verification and change boundary

- Provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- Goal-chat source blobs: pinned in §2.
- Central IVP observed blob: `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`; not modified.
- No Backend source/schema/migration/database/frontend/protocol/deployment changes.
- No tests, SQL execution, runtime API probes, real PostgreSQL concurrency tests, OpenAPI, CI or deployment.

**Conclusion:** Phase 2O adds a Goal-chat-only, source-pinned service-level account of message append atomicity, Worker claim/fencing, finalization, cancellation and selected Output/Goal/Handoff transaction semantics. It remains a partial legacy implementation inventory and does not implement or accept the HCI-01 V0.4 Backend contract.
