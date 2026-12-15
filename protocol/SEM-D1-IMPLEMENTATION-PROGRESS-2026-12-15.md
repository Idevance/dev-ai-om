# SEM D-1 Implementation Progress — 2026-12-15

- Task: [SEM-D1-IMPLEMENT-001](SEM-D1-IMPLEMENTATION-TASK-001.md)
- Architecture: [SEM-D1-ADR-001](SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md)
- Status: **Implementation complete and merged; post-merge main verified. Production migration/deployment remain pending separate authorization**
- Repository: Idevance/sem
- Base: 949bbc8be52f3fa682556af019ea30eaa7ec01c5
- Branch: feat/sem-d1-delivery-allocation
- Final feature-branch head: `5225d9667a88589fa40eab9a06ffb3ab75a0fc88`
- Squash merge commit on main: `89cb8d0beff937d55977da7e83818dfdd466ee04`
- PR #39: https://github.com/Idevance/sem/pull/39 (**merged 2026-12-15**)

## 1. Implemented on the isolated branch

| Area | Change | Evidence |
|---|---|---|
| Durable schema | Migration 0009 adds Inbox canonical payload hash and execution allocation outbox, pending/retry/lease indexes, state constraints, runtime-role grants and accepted-unbound backfill | migrations/0009_execution_allocation_outbox.sql |
| Acceptance | Platform acceptance now commits Inbox + execution + outbox atomically; duplicate request_id with same canonical semantic payload returns original acceptance; changed payload returns signed 409 | crates/sem-infrastructure/src/execution_api.rs |
| Legacy idempotency | Pre-0009 Inbox rows with NULL hash reconstruct the immutable semantic payload from execution storage on first duplicate retry, then persist the canonical hash | crates/sem-infrastructure/src/execution_api.rs |
| Allocator | Process-local worker leases durable outbox work, applies bounded exponential retry, selects active Computer/Runner using existing admission facts, creates queued delivery, and atomically completes outbox | crates/sem-infrastructure/src/allocator.rs |
| Claim boundary | execution.runner_id / execution.binding_epoch remain NULL at allocation; existing Runner claim transaction remains the binding linearization point | crates/sem-infrastructure/src/allocator.rs; crates/sem-infrastructure/src/identity/data_api.rs |
| Pre-claim recovery | If queued candidate Computer/Runner becomes ineligible before claim, execution-first reconciliation retracts the old delivery and requeues the outbox item; replacement uses new delivery_id and provisional epoch 1 | crates/sem-infrastructure/src/allocator.rs |
| Release race | Release transaction cancels the outbox before retracting queued delivery, using execution → outbox → delivery lock order | crates/sem-infrastructure/src/execution_api.rs |
| Computer eligibility | Session validation and claim transaction now reject retired Computers, in addition to Runner/session/key checks | crates/sem-infrastructure/src/identity/data_api.rs |
| Runtime lifecycle | Allocator worker starts only after HTTP listener binds and only when Runner channel mode is enabled | crates/sem-infrastructure/src/http.rs |
| Tests | Added API idempotency/outbox/release assertions and allocator tests for provisional allocation, no-candidate retry, pre-claim reallocation, concurrent workers, C3 slot contention, expired-lease recovery, concurrent acceptance and legacy outbox/hash repair | crates/sem-infrastructure/tests/execution_api.rs; crates/sem-infrastructure/tests/execution_allocation.rs |
| Review/runbook | Recorded source-wide production writer inventory and global lock-order reasoning; added operator read-only inspection, safe dead-item retry and rollback procedure | docs/reviews/SEM-D1-IMPLEMENTATION-REVIEW.md; docs/operations/SEM-D1-ALLOCATION-OUTBOX-RUNBOOK.md |

## 2. Contract decisions preserved

- Runner Data V1 remains HTTP long-poll; no WSS.
- No Windows Runner or Linux Runner source changes.
- No capability or supervision-mode matching in D-1, per Owner instruction.
- runner_requirements remains stored but is not used by allocator selection.
- execution_delivery.binding_epoch carries provisional first-binding token 1 to satisfy the existing non-null delivery schema. It becomes the actual execution binding only at claim commit.
- A safe pre-claim replacement also uses epoch 1 because no binding committed; delivery_id distinguishes the retracted allocation attempt. No post-claim automatic rebind is introduced.
- Platform acceptance remains acceptance-only (202); no synchronous Runner selection and no binding-established event is emitted during allocation.
- Protocol documents remain Draft/Proposed; this implementation does not ratify bilateral callbacks or the broader P0-07 sequencer/tombstone design.

## 3. CI evidence

GitHub Actions passed on the final feature-branch head `5225d9667a88589fa40eab9a06ffb3ab75a0fc88`:
- Format — success
- cargo test --workspace — success
- cargo clippy --workspace --all-targets -- -D warnings — success

The run includes the expanded acceptance tests for concurrent duplicate submissions, legacy Inbox hash backfill, outbox repair, release no-resurrection, same-execution worker races, Computer slot contention, provisional epoch semantics and expired lease recovery.

## 4. Final review, merge and remaining gates

- [x] Isolated feature branch created from main `949bbc8be52f3fa682556af019ea30eaa7ec01c5`.
- [x] Migration 0009, allocator worker, idempotent acceptance, release fencing, claim-time Computer revalidation and tests implemented.
- [x] Source-wide production writer inventory and lock-order review recorded.
- [x] Operator runbook added.
- [x] Final branch CI passed: push `49523934314`, PR `49523944722`, protocol validation `49523944715`.
- [x] Real endpoint concurrency tests completed for Claim-first, Reconciliation-first and Release-first orderings; workspace 212/212, Format and Clippy pass.
- [x] Independent technical review completed; no merge-blocking production defect identified.
- [x] PR #39 marked Ready for Review, review conclusion recorded, then squash-merged.
- [x] Merge commit `89cb8d0beff937d55977da7e83818dfdd466ee04` verified as `Idevance/sem` main HEAD.
- [x] No Runner, AI-PM, production database, deployment configuration or secrets changed.
- [ ] Production migration 0009 and deployment — separate authorization and rollout window required.

Known follow-ups explicitly excluded from this bounded PR:
- Dedicated metrics/exporter and authenticated operator retry command; current observability is structured tracing plus the outbox runbook.
- GET execution snapshot currently returns delivery_id as NULL; binding callback/snapshot projection should be handled in the bilateral integration follow-up.
- Binding-established callback delivery remains outside D-1; no event is emitted during provisional allocation.
- Broader P0-07 immutable release-fence/sequencer design remains separate and is not claimed complete.
## 5. Authorization boundary

Owner's go authorized the bounded SEM implementation task. It does not authorize deployment or production database migration. No Runner repositories, AI-PM repository, production secrets, deployment configuration or production database were changed.


## 6. Post-merge verification — 2026-12-15

- PR #39 state: closed / merged; merge method: squash.
- Feature head: `5225d9667a88589fa40eab9a06ffb3ab75a0fc88`.
- Main merge commit and fetched main HEAD: `89cb8d0beff937d55977da7e83818dfdd466ee04`.
- Merge commit title: `feat(sem): add durable asynchronous execution allocation (D-1)`.
- Final feature-head CI: push `49523934314` success; PR CI `49523944722` success; SEM Protocol Contract Validation `49523944715` success.
- The merge action did not execute migration 0009, deploy SEM, alter Runner repositories, or change the deferred capability/supervision-mode decision.

## 7. Explicit follow-ups

- Dedicated metrics/exporter and authenticated operator retry command remain follow-up work; current observability is structured tracing plus the runbook.
- GET execution snapshot delivery_id projection and binding-established callback remain bilateral integration follow-ups.
- Capability and supervision-mode matching remain deferred.
- Production migration 0009 and deployment require separate authorization.
