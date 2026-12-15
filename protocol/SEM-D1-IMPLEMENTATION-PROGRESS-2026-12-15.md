# SEM D-1 Implementation Progress — 2026-12-15

- Task: [SEM-D1-IMPLEMENT-001](SEM-D1-IMPLEMENTATION-TASK-001.md)
- Architecture: [SEM-D1-ADR-001](SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md)
- Status: **In Progress — implementation authorized; PR/merge/deployment not yet complete**
- Repository: Idevance/sem
- Base: 949bbc8be52f3fa682556af019ea30eaa7ec01c5
- Branch: feat/sem-d1-delivery-allocation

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
| Tests | Added API idempotency/outbox/release assertions and allocator tests for provisional allocation, no candidate retry, pre-claim reallocation, concurrent workers and expired-lease recovery | crates/sem-infrastructure/tests/execution_api.rs; crates/sem-infrastructure/tests/execution_allocation.rs |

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

- Commit 9b03e7b3943495fe7d23640353ab446406178ba0 passed GitHub Actions CI: Format, cargo test --workspace, and cargo clippy --workspace --all-targets -- -D warnings.
- Expanded concurrency and lease-recovery tests were added in commit 4efc428f0d88ce66253b74abeaf9e2a52501c385. Its GitHub Actions run was pending at report creation; do not treat the expanded test suite as passed until that run completes successfully.
- An earlier compile failure in http.rs (RunnerChannelState Arc moved into router before allocator startup) was fixed by cloning the Arc; the subsequent 9b03e7b run passed.

## 4. Remaining before completion

- [ ] Expanded CI run for commit 4efc428f0d88ce66253b74abeaf9e2a52501c385 passes Format, full workspace tests and Clippy.
- [ ] Review concurrency semantics and every execution/delivery/outbox writer against global lock order.
- [ ] Add or explicitly split any remaining acceptance cases (release-vs-allocation race, C3 two-execution slot race, outbox crash/restart, 4 MiB boundary).
- [ ] Confirm operator recovery procedure for dead outbox items and stale queued deliveries.
- [ ] Review migration 0009 upgrade/backfill and runtime-role permissions.
- [ ] Create PR with migration, rollback and CI evidence; obtain review before merge.
- [ ] Re-fetch remote main and PR head before any merge.
- [ ] No deployment or production DB migration has been performed.

## 5. Authorization boundary

Owner's go authorized the bounded SEM implementation task. It does not authorize deployment or production database migration. No Runner repositories, AI-PM repository, production secrets, deployment configuration or production database were changed.
