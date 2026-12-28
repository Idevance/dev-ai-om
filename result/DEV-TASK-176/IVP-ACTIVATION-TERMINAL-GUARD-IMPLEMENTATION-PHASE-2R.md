# DEV-TASK-176 — Domain Object Activation Terminal Guard Implementation — Phase 2R

- Task: DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend
- Status: `IMPLEMENTATION COMMITTED — TIER 2 CI PASS — PENDING INDEPENDENT REVIEW`
- Provider: `Idevance/ai-pm`
- Branch: `feat/dev-task-176-hci01-v04-backend`
- Final branch HEAD: `64c12bddd1ae406a72ead3274dae0ce43232939d`
- PR: [#89](https://github.com/Idevance/ai-pm/pull/89) — OPEN / Draft / not merged
- CI: [Run #52208437338](https://github.com/Idevance/ai-pm/actions/runs/52208437338) — all Tier 2 jobs successful
- Scope: Domain Object Activation terminal-state guard and PostgreSQL regression tests only.

## 1. Fresh baseline and branch reconciliation

At the start of this increment:
- Current `ai-pm/master`: `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` (includes DEV-TASK-179 / PR #88).
- DEV-TASK-176 branch was fast-forwarded from historical base `05cbe10f7d5f5ba563361345653bb682d8cdc5db` to current master using a non-force ref update.
- PR #89 targets `master`, base SHA `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`.
- PR #82 was inspected read-only and not modified.

## 2. Implementation

File: `crates/pm-application/src/goal_chat/activation.rs`

Changes:
1. Converted activation upsert to accept the caller's SQL transaction.
2. Added one shared `write_activation` path for activate and deactivate.
3. Retained the existing OwnerScope/tenant authorization call.
4. Starts a DB transaction and locks the GoalChat row with `SELECT ... FOR UPDATE` before any Subject check or activation write.
5. Rejects missing GoalChat as `404 goal_chat_not_found`; rejects any non-active GoalChat as `409 goal_chat_not_active`.
6. Checks Subject membership inside the same transaction.
7. Performs the idempotent active/inactive upsert and commits in that transaction.

The GoalChat row is now the first lock for activation/deactivation, matching the existing `lifecycle::transition_to_terminal` lock order. Therefore:
- terminalization commits first → waiting activation/deactivation sees terminal status and returns 409 without writing;
- activation/deactivation locks first → its write commits before the terminal transition can acquire the same GoalChat row lock.

Inactive rows remain explicit history; no delete/removal behavior was introduced. This is Domain Object Activation only and does not change U-6 Context Reference persistence.

## 3. Regression tests added

File: `crates/pm-application/tests/goal_chat_domain_context.rs`

Added:
- `activation_writes_are_rejected_after_completed_and_cancelled`: covers both terminal states and both activate/deactivate operations; verifies the pre-existing activation row remains unchanged and terminal reads remain available.
- `activation_waiting_behind_terminal_transition_is_rejected`: uses a separate pool connection and an explicit PostgreSQL row lock; waits until PostgreSQL reports the application activation query blocked on that lock; commits the GoalChat terminal state; asserts the waiting application write returns `goal_chat_not_active` and inserts no activation row.

The concurrency test uses PostgreSQL lock-wait observation rather than an arbitrary sleep to establish the race ordering.

## 4. Commits and exact source evidence

On `feat/dev-task-176-hci01-v04-backend`:
1. `1be515c781d084b59b7a0b5ab1475a57cb425f18` — `fix(goal-chat): fence domain object activation after terminal state`
2. `829dc4d523acd43c17efd588edc7bffb87e59528` — `test(goal-chat): reject activation writes after terminalization`
3. `8f110ce3f847435b3f3b45d4e09a9a5a40a6ec85` — `test(goal-chat): cover activation terminalization lock race`
4. `64c12bddd1ae406a72ead3274dae0ce43232939d` — `style(goal-chat): format activation lifecycle tests` (format-only import ordering and line wrapping).

Final PR diff contains exactly two files:
- `crates/pm-application/src/goal_chat/activation.rs`
- `crates/pm-application/tests/goal_chat_domain_context.rs`

No other provider files changed in this increment.

## 5. Verification

### Latest CI — Run #52208437338

All completed Tier 2 jobs passed:
- Change impact triage — success.
- Public registry build — success, including locked dependency metadata, crates.io resolution, workspace build, workspace Clippy, SQLx migration version uniqueness, PA08-06 Prometheus alert rules, and changed-files rustfmt.
- Windows mirror lock — success, including pm-infrastructure unit tests and Runner/Worker Windows compilation checks.
- Linux workspace doctests — success.
- Linux full workspace test archive — success; artifact upload completed.
- Linux full tests shards 1/4, 2/4, 3/4, 4/4 — all success.

The affected-closure jobs were skipped by the Tier 2 selector; they are not failures. The Tier 2 complete-workspace test shards and archive did execute and passed.

### Earlier run

The preceding CI run `#52205020412` exposed a changed-files formatting failure. The follow-up commit `64c12bddd1ae406a72ead3274dae0ce43232939d` corrected formatting only. The latest run above validates the corrected HEAD.

### PR and review state at final verification

- PR #89: OPEN / Draft / not merged.
- Latest HEAD: `64c12bddd1ae406a72ead3274dae0ce43232939d`.
- Review submissions: none recorded.
- Inline review threads: none recorded.
- GitHub's fetched PR metadata reported `mergeable=false`; this is not being treated as a merge authorization or a completed review.
- Independent review remains pending.

## 6. Boundaries

- No migration/schema changes.
- No production/Alpha database access or mutation.
- No frontend changes.
- No central IVP protocol edit; central IVP remains unchanged.
- No PR #82 action, no merge, no deployment or release.
- DEV-TASK-177 remains Proposed / Not Authorized.

**Phase 2R result:** `IMPLEMENTATION COMMITTED — TIER 2 CI PASS — PENDING INDEPENDENT REVIEW`.