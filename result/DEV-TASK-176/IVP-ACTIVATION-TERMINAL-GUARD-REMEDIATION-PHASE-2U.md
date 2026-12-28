# DEV-TASK-176 — Phase 2T 独立复审条件补强（Phase 2U）

**Status:** TIER 2 CI PASS ON EXACT HEAD — PENDING TARGETED INDEPENDENT RE-REVIEW  
**Date:** 2026-12-28 (GMT+8)  
**Implementation PR:** [Idevance/ai-pm #89](https://github.com/Idevance/ai-pm/pull/89)  
**Branch:** `feat/dev-task-176-hci01-v04-backend`  
**Base before remediation:** `64c12bddd1ae406a72ead3274dae0ce43232939d`  
**Current HEAD:** `1388778ae50e1bfb07814a708e17380c863cf15a`  
**Base branch SHA:** `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`

## 1. Input and decision

Phase 2T independent technical review returned **PASS WITH CONDITIONS**:
- F-01 (MAJOR): lock-race regression test simulated terminalization with direct SQL instead of invoking public lifecycle services.
- F-02 (MINOR): `pg_stat_activity` lock-wait detection was instance-wide and did not prove the exact blocker relationship.

This phase addresses both findings in tests only. No Owner waiver was used.

## 2. Changes delivered

### F-01 — public lifecycle service race coverage

File: `crates/pm-application/tests/goal_chat_domain_context.rs`

1. Replaced the direct-SQL terminal-race simulation with a deterministic PostgreSQL interleaving through the public application services:
   - Create a queued Execution through `append_user_message`.
   - Hold that Execution row lock from a separate transaction.
   - Start `complete_goal_chat` or `cancel_goal_chat`; observe that the lifecycle service is blocked on the Execution row after it has acquired the GoalChat lock.
   - Start `activate_domain_object`; observe it blocked by the lifecycle service's GoalChat lock.
   - Release the Execution gate; assert terminalization commits and activation returns `GoalChatError::Conflict("goal_chat_not_active")`.
   - Verify both completed and cancelled outcomes and that no activation row was written.
2. Added the reverse interleaving:
   - Seed an activation row and hold that row lock.
   - Start a second public `activate_domain_object`; it obtains the GoalChat lock and blocks on the activation upsert.
   - Start public `complete_goal_chat`; verify it waits behind the activation transaction on the GoalChat row.
   - Release the activation-row gate; assert activation commits first and completion then commits the terminal state. The active activation history remains readable.

The tests use PostgreSQL lock observation rather than fixed sleeps to establish the interleaving.

### F-02 — exact blocker detection

Added shared `wait_for_lock_waiter` helper:
- Restricts `pg_stat_activity` to `datname = current_database()`.
- Excludes the observer backend via `pid <> pg_backend_pid()`.
- Requires `wait_event_type = 'Lock'`.
- Requires the exact blocker PID to be present in `pg_blocking_pids(pid)`.

Lifecycle and activation backend PIDs are separately identified from the specific blocked SQL statements.

## 3. Commit record

| Commit | Change |
|---|---|
| `fbaa3f63a1107e4ec4dc79ad02809a597458f56d` | Replace simulated SQL race with public lifecycle service interleaving for completed and cancelled |
| `9a0c9002fa0c0ea9a62634f238e0beec00a1681e` | Add activation-first / lifecycle-waits reverse interleaving |
| `83cf3c50a7d3d9fb39028e668dcd68757ca8c4b3` | Apply rustfmt correction identified by exact-HEAD Tier 2 CI |
| `1388778ae50e1bfb07814a708e17380c863cf15a` | Fix SQL string line continuations exposed by the new lock-interleaving tests |

Only `crates/pm-application/tests/goal_chat_domain_context.rs` changed in this remediation. The production implementation in `activation.rs` was not modified.

## 4. CI status

- Initial Tier 2 run: [#52225655879](https://github.com/Idevance/ai-pm/actions/runs/52225655879), on `9a0c9002fa0c0ea9a62634f238e0beec00a1681e`.
- Initial run found one rustfmt-only formatting difference in the newly added reverse-interleaving test; the Linux doctests, full test archive, and Windows mirror-lock jobs succeeded. The public-registry-build job failed only at the changed-file rustfmt check.
- Corrected the formatting in commit `83cf3c50a7d3d9fb39028e668dcd68757ca8c4b3`.
- The exact-HEAD run [#52226364428](https://github.com/Idevance/ai-pm/actions/runs/52226364428) passed change-impact triage, public-registry build (including rustfmt), Linux workspace doctests, Linux full test archive, Windows mirror-lock, and Linux full-test shards 1/4, 3/4, and 4/4.
- Linux full-test shard 2/4 failed in the two newly added lock-interleaving tests. Both failures were PostgreSQL syntax errors caused by doubled backslashes in Rust SQL string line continuations; they occurred at the lock-observation queries (test source lines 927 and 1055), not in production code.
- Corrected the 15 affected line continuations in test-only commit `1388778ae50e1bfb07814a708e17380c863cf15a`. No production file was changed.
- Exact-current-HEAD Tier 2 run [#52229984362](https://github.com/Idevance/ai-pm/actions/runs/52229984362) completed successfully on `1388778ae50e1bfb07814a708e17380c863cf15a`: change-impact triage, public-registry build (including formatting and Clippy), Linux workspace doctests, Linux full test archive, Windows mirror-lock, and all four Linux full-test shards (1/4 through 4/4) are SUCCESS.
- The previously failing shard 2/4 now passes, validating both new lock-interleaving tests on the exact current HEAD.
- Affected-closure Tier 1 jobs were skipped by the selector; skipped is not passed and are not represented as successes.
- **Tier 2 CI is PASS for this exact HEAD. Targeted independent re-review and Owner acceptance remain outstanding.**

## 5. Scope and governance

- PR #89 remains OPEN / Draft / unmerged.
- No schema/migration, HTTP API, frontend, central IVP protocol, PR #82, production/Alpha database, or deployment changes.
- No GitHub review approval was submitted.
- DEV-TASK-177 remains Proposed / Not Authorized.
- No merge, release, deployment, or production/Alpha operation is authorized.

## 6. Required next gate

1. Obtain a targeted independent re-review of F-01/F-02 remediation at exact HEAD `1388778ae50e1bfb07814a708e17380c863cf15a`.
2. Owner performs final acceptance and separately authorizes any merge.

Until these gates are complete, PR #89 must remain OPEN / Draft.
