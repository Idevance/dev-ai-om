# DEV-TASK-176 — Minimum Implementation Readiness

**Date:** 2026-12-28  
**Status:** Working execution direction; does not amend accepted V0.4 domain decisions or authorize migration/deployment.

## 1. Scope reduction

The purpose of Gate 0 is to prevent implementation against a contradictory contract or an unsafe migration. It is not to prove every theoretical lock interleaving or to produce a complete database architecture specification.

The following are the only remaining pre-implementation requirements:

1. Pin the exact V0.4 physical-model and migration inputs that are actually accepted. Where an R6 file differs only in revision wording, record the Owner-approved blob or obtain the narrow confirmation needed; do not reopen the whole design.
2. Confirm the minimum schema facts used by the new migration: affected tables, relevant unique/FK/check constraints, and the exact columns read or written by the migration. Do not inventory unrelated columns or every index in the database.
3. Confirm the new/changed HTTP routes against the accepted HTTP contract: request/response DTOs, status/error mapping, route authorization, and message/reference idempotency. Do this for changed routes only.
4. Make the migration safe against concurrent writes using a bounded maintenance procedure and a small PostgreSQL concurrency test. Do not introduce a permanent database-wide write-gate subsystem unless the simpler procedure is shown insufficient.
5. Preserve existing Execution lease/fencing and member-assignment behavior. Do not redesign the worker or queue as part of this task.

## 2. RabbitMQ and existing asynchronous infrastructure

Repository evidence at `ai-pm/master@601d820522e7efffe94eda345f06b07d75a44882` confirms:

- RabbitMQ is already configured in the infrastructure compose/configuration.
- The repository has a PostgreSQL transactional outbox implementation (`integration.outbox_event`) and an Outbox Worker. The outbox event is written in the business transaction and later claimed from PostgreSQL.
- GoalChat Execution currently has its own PostgreSQL-backed claim/lease/fencing path in `crates/pm-application/src/goal_chat/execution.rs`.

The presence of RabbitMQ does not establish that GoalChat Execution currently publishes or consumes RabbitMQ messages. No new RabbitMQ integration is required for DEV-TASK-176 on the evidence currently available.

**Decision for this task:** retain the existing GoalChat PostgreSQL worker/lease model. Do not add another queue, duplicate the outbox, or move database consistency responsibilities into RabbitMQ. Revisit RabbitMQ only if a concrete cross-service delivery requirement appears.

## 3. Replace the proposed permanent maintenance gate with a bounded migration window

The earlier singleton gate + triggers proposal in Gate 0 §27 is withdrawn as the default solution. It is too large for the current need.

For the one-time V0.4 migration, use this simpler approach:

1. Stop pm-api instances, GoalChat/refresh workers, and the trusted triage verifier/authorizer process that can write the affected data. Prevent new traffic from reaching them.
2. Allow in-flight requests and transactions to finish; verify those processes are stopped before migration.
3. At the start of the formal migration transaction, acquire write-blocking locks on the G-1/G-2 state tables before running either check. The exact table list must be derived from the accepted migration SQL and its actual writer paths; do not copy an unverified list from an earlier draft. Use one deterministic order and hold the complete lock set through commit.
4. Run G-1 and G-2 only after the complete lock set has been acquired. If any lock cannot be acquired within the bounded maintenance window, abort and retry; never proceed with a partial lock set.
5. Commit, deploy/start the compatible backend, then restore traffic.

This is a one-time operational maintenance window, not a permanent runtime gate. PostgreSQL table locks provide the final database-level exclusion during the migration; RabbitMQ is not the lock mechanism.

Before adopting this procedure, verify the exact table set against the actual formal migration SQL and all stage-A triage functions. If a relevant writer can modify state without touching a locked table, add that table to the lock set. Do not add triggers or a singleton gate by default.

## 4. Minimum PostgreSQL tests

Only the following focused tests are required for this migration protocol:

- **Writer first:** a test session holds a write transaction on a protected table; migration lock acquisition waits; after writer commit, migration acquires the lock and G-1/G-2 observe the committed state.
- **Migration first:** migration session acquires the complete lock set; a second session attempts a relevant write and is blocked until migration commits.
- **Fail-closed:** migration cannot continue to G-1/G-2 if any required lock is missing or times out.

These tests validate the actual PostgreSQL lock behavior. Do not build a large synthetic matrix for every application method if the table-lock boundary covers those methods.

## 5. Remaining implementation-ready checklist

| Area | Required before coding | Not required now |
|---|---|---|
| Accepted design | Pin accepted physical model + migration inputs | Re-review unchanged domain design |
| Schema | Exact affected-table/constraint facts for the new migration | Full 0076–0083 column catalogue |
| HTTP | Changed-route DTO/auth/error/idempotency matrix | Re-document unchanged routes |
| Concurrency | Bounded migration lock protocol + focused PostgreSQL tests | Permanent singleton trigger gate; proof of global deadlock freedom |
| Async execution | Preserve current DB claim, lease and fencing | RabbitMQ migration or new queue abstraction |
| Evidence | Update concise implementation checklist and test evidence | Continue expanding the Gate 0 report indefinitely |

## 6. Boundaries

- Do not change accepted domain semantics.
- Do not modify PR #89 or treat its Phase 2U acceptance as overall DEV-TASK-176 acceptance.
- Do not execute migrations against Alpha/production or deploy.
- Do not start DEV-TASK-177.
- Implementation may proceed only after the exact accepted input versions and the focused migration protocol above are confirmed.

## 7. Current repository baseline refresh (2026-12-28)

A fresh GitHub read found that the earlier baseline in the Gate 0 report is stale:

- Current `Idevance/ai-pm` default branch is still `master`, now at `586e039db2fed653898d7d491255f636a40ec1d2`.
- That commit is the merge of PR #93, DEV-TASK-181 WP-C Project Cognition. It has parent `601d820522e7efffe94eda345f06b07d75a44882`.
- Migration `0084_project_cognition_role.sql` is now occupied by DEV-TASK-181 WP-C (commit `045255bee34a0c4bfc19b058bb3ac2e2015bbaaa`; blob `3ed3376abc94cf5678b3b004a8fbd4578431e028`).
- Migration `0085_cognition_cut.sql` is now occupied by DEV-TASK-181 WP-B (commit `14830e8957f398a3c12e32782e8ad3d21359fb76`; blob `d6395d0b9fcb3601e5f7007fcdbf49d1cb7e8ccd`).
- These migrations are unrelated to DEV-TASK-176. Do not overwrite, rename, or repurpose them.
- Owner has authorized the numbering-only update: **0086** for inactive Subject triage preparation and **0087** for the formal V0.4 migration. The DEV-TASK-174 candidate identifiers and target-migration checks are being aligned; DEV-TASK-181's existing 0084/0085 files remain untouched.
- PR #89 remains OPEN / Draft / Unmerged at `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`. Compared with current master `586e039d`, its branch is diverged: 9 commits ahead and 17 behind, with merge-base `601d8205`. The PR's previously reported mergeable flag is not evidence that it is synchronized to current master. Do not stack new work on this stale PR branch without an explicit sync and fresh review.

**Current disposition:** Gate 0 remains narrowly PARTIAL. The only newly surfaced blocker is migration-number collision plus stale PR branch baseline. No migration SQL or application code was changed by this refresh. RabbitMQ and existing Execution behavior remain unchanged.


## 8. Owner-authorized numbering resolution (2026-12-28)

Owner approved the DEV-TASK-176 migration sequence: **0086 = inactive Subject triage preparation; 0087 = formal V0.4 migration**. The accepted DEV-TASK-174 candidate's SQL migration identifiers and references are aligned to this numbering-only change. The original repository documentation filename is retained for link stability. No SQL has been copied into `ai-pm/migrations`, no database migration has been run, and no application code or PR #89 has been changed by this numbering decision. Existing DEV-TASK-181 migrations 0084/0085 are untouched.

The next practical step is to reconcile PR #89 against current master and proceed with the minimum backend implementation in a fresh/synchronized branch. Do not expand Gate 0 into another architecture exercise.


## 9. PR #89 replacement on latest master (2026-12-28)

A further refresh found that `ai-pm/master` advanced again after the prior baseline check:

- Current master HEAD: `99134509afce69afc7e01bebadf0f25c8b4d8500` (merge PR #91).
- PR #89 old head `fc1ec7dd1b2970739e7f140dce8102bd31d875b9` is 9 commits ahead / 20 behind current master, with merge base `601d8205`.
- The activation implementation and regression test files had not changed on master since the merge base. Their exact reviewed candidate blobs were `700f0ca4759f9c2333909efac7038e7cd4500c5c` and `70e8c8b72d39bea22c38aca54b34375745ac5022`.

To avoid carrying unrelated branch history, the two-file patch was replayed onto a fresh branch created directly from current master:

- Branch: `feat/dev-task-176-hci01-v04-backend-sync-20261228`
- Head: `07cfa5b244222bbc27ab29cd882e281bf7b847ef`
- Base: `99134509afce69afc7e01bebadf0f25c8b4d8500`
- Compare: 2 commits ahead / 0 behind; exactly the two intended files differ.
- New Draft PR: [#94](https://github.com/Idevance/ai-pm/pull/94), OPEN / Draft / Unmerged.
- Old PR #89 was closed as superseded, not merged.
- At the time of this update, PR #94 had no check runs yet. No test result is claimed for its exact HEAD.

This refresh changes no migration, HTTP, frontend, RabbitMQ, production database, or deployment behavior. The next step is to wait for and inspect exact-HEAD CI for PR #94. T-B0/T-B1 coding has not started.


## 10. Migration sequence collision recheck (2026-12-29)

A fresh migration-directory inventory on `ai-pm` PR #94's exact base/head found that the previously Owner-authorized DEV-TASK-176 sequence `0086/0087` is no longer available:

- DEV-TASK-181 PR #91 merged into master at `99134509afce69afc7e01bebadf0f25c8b4d8500`.
- Its migration `migrations/0086_remove_legacy_llm_roles.sql` is present at blob `b869cde5bb622d3f51d743400f3870a02fd075aa`.
- This is a real occupied migration version, not a branch-local artifact. It must remain untouched.
- The current migration directory ends at 0086; 0087 and 0088 were not present in the checked master tree.

**Required Owner confirmation:** the previously approved 0086/0087 sequence must not be silently reused or shifted. Proposed collision-free replacement is **0087 = inactive Subject triage preparation; 0088 = formal HCI-01 V0.4 migration**. This is a numbering-only change, preserving the approved SQL/semantics, but requires Owner authorization before candidate files or migration code are renumbered.

PR #94 itself is unaffected: exact HEAD `07cfa5b244222bbc27ab29cd882e281bf7b847ef` completed Tiered CI Run `52330776059` with overall success. Linux full-test shards 1–4, workspace doctests, public-registry build/Clippy/migration-version uniqueness/format checks, and Windows mirror-lock checks succeeded. Three affected-closure quick checks were skipped; they are not counted as passed. PR #94 remains OPEN / Draft / Unmerged.

Until the numbering is confirmed, do not create DEV-TASK-176 migration files in `ai-pm/migrations`. No production/Alpha database operation, deployment, or merge was performed.
