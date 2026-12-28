# DEV-TASK-176 — Domain Object Activation Terminal Guard Implementation — Phase 2R

- Task: DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend
- Status: `IMPLEMENTATION COMMITTED — TESTS NOT YET EXECUTED`
- Provider: `Idevance/ai-pm`
- Branch: `feat/dev-task-176-hci01-v04-backend`
- Final branch HEAD: `8f110ce3f847435b3f3b45d4e09a9a5a40a6ec85`
- Scope: Domain Object Activation terminal-state guard and regression tests only.

## 1. Fresh baseline and branch reconciliation

At the start of this increment:
- Current `ai-pm/master`: `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` (includes DEV-TASK-179 / PR #88).
- DEV-TASK-176 branch was still at historical base `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- The DEV-TASK-176 branch was fast-forwarded to the current master using a non-force ref update with expected old SHA `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- Final compare: base `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` → head `8f110ce3f847435b3f3b45d4e09a9a5a40a6ec85`: 3 commits ahead, 0 behind.
- PR #82 was inspected read-only and not modified. No DEV-TASK-176 PR was opened.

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
- `activation_writes_are_rejected_after_completed_and_cancelled`: against migrated PostgreSQL test fixtures, covers both terminal states and both activate/deactivate operations; verifies the pre-existing activation row remains unchanged and terminal reads remain available.
- `activation_waiting_behind_terminal_transition_is_rejected`: uses a separate pool connection and an explicit PostgreSQL row lock; waits until PostgreSQL reports the application activation query blocked on that lock; commits the GoalChat terminal state; asserts the waiting application write returns `goal_chat_not_active` and inserts no activation row.

The concurrency test uses PostgreSQL lock-wait observation rather than an arbitrary sleep to establish the race ordering.

## 4. Commits and exact source evidence

On `feat/dev-task-176-hci01-v04-backend`:
1. `1be515c781d084b59b7a0b5ab1475a57cb425f18` — `fix(goal-chat): fence domain object activation after terminal state`
   - activation.rs blob: `700f0ca4759f9c2333909efac7038e7cd4500c5c`
2. `829dc4d523acd43c17efd588edc7bffb87e59528` — `test(goal-chat): reject activation writes after terminalization`
   - domain_context test blob at that commit: `5ed7eb2d58e308cef0dd4baf0348527a090faccb`
3. `8f110ce3f847435b3f3b45d4e09a9a5a40a6ec85` — `test(goal-chat): cover activation terminalization lock race`
   - final domain_context test blob: `a152e511a2dc6fd01165cad1a85fa063bcf3b2a4`

Final compare against current master reports exactly two changed files:
- `crates/pm-application/src/goal_chat/activation.rs` (+61 / -26)
- `crates/pm-application/tests/goal_chat_domain_context.rs` (+164 / -0)

No other provider files changed in this increment.

## 5. Verification status

Verified:
- branch HEAD and commit ancestry via GitHub;
- branch is exactly 3 commits ahead of current master and 0 behind;
- diff contains only the two files above;
- final blobs re-fetched from the branch;
- PR #82 remains untouched;
- no push-triggered GitHub Actions runs were returned for final HEAD.

**Not executed / not claimed:**
- `cargo fmt`;
- `cargo test -p pm-application --test goal_chat_domain_context`;
- broader Goal-chat regression tests;
- real PostgreSQL execution of the new concurrency test;
- full Cargo suite, CI, OpenAPI, deployment or runtime verification.

This session had GitHub repository read/write access but no checked-out provider worktree or PostgreSQL test environment. The tests are committed test definitions, not passed evidence. Compile/runtime validation remains the next required gate.

## 6. Boundaries

- No migration/schema changes.
- No production/Alpha database access or mutation.
- No frontend changes.
- No central IVP protocol edit; central IVP remains unchanged.
- No PR #82 action, no merge, no deployment or release.
- DEV-TASK-177 remains Proposed / Not Authorized.

**Phase 2R result:** `IMPLEMENTATION COMMITTED — TESTS NOT YET EXECUTED`.
