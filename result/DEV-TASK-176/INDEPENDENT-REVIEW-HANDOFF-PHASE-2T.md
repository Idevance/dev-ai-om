# DEV-TASK-176 — Targeted Independent Re-Review Handoff (Phase 2U)

- Review target: [Idevance/ai-pm PR #89](https://github.com/Idevance/ai-pm/pull/89)
- Required review HEAD: `1388778ae50e1bfb07814a708e17380c863cf15a`
- Prior implementation baseline: `64c12bddd1ae406a72ead3274dae0ce43232939d`
- Base commit: `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`
- Branch: `feat/dev-task-176-hci01-v04-backend`
- Handoff status: `READY FOR TARGETED INDEPENDENT RE-REVIEW — REVIEWER NOT YET RECORDED`
- PR state at handoff check: OPEN / Draft; no merge.
- Last review-record check: no GitHub review submissions and no inline review threads were returned.

## 1. Purpose and independence requirement

This package enables a reviewer who did not implement the change and did not author the Phase 2S AI technical review to perform a targeted independent review of Phase 2T findings F-01/F-02 remediation at the exact current HEAD. Prior AI reviews and implementer-authored explanations are supporting context only.

The reviewer should record their identity, review date, exact HEAD, scope, findings, and disposition. They should independently inspect the diff and relevant surrounding source rather than relying solely on the prior AI review.

## 2. Change scope

Exactly two files are in scope:

- `crates/pm-application/src/goal_chat/activation.rs`
- `crates/pm-application/tests/goal_chat_domain_context.rs`

The implementation serializes Domain Object activate/deactivate against GoalChat terminalization by taking the GoalChat row lock first, requiring GoalChat status = active, checking Subject membership and writing the activation row in one transaction. Non-active GoalChat writes return the established conflict category with `goal_chat_not_active`.

No schema/migration, HTTP route, frontend, central IVP protocol, unrelated task, deployment, or production/Alpha database change is included.

## 3. Required independent review checklist

The reviewer should independently verify:

1. **Exact diff and scope:** PR head equals the required baseline; only the two listed files changed; no hidden or subsequent commits are included.
2. **Lock ordering:** activation/deactivation and terminalization both acquire GoalChat before any subordinate row locks; inspect all relevant call paths for inversion or deadlock risk.
3. **Terminal-state race:** both orderings are exercised through public application services: activation obtains the GoalChat lock first and public completion waits behind it; public completion/cancellation obtains it first and activation waits, then is rejected.
4. **Authorization and tenancy:** OwnerScope/current-principal authorization is preserved; Subject membership validation is tenant- and GoalChat-scoped and cannot be bypassed by a race.
5. **Transaction behavior:** Subject validation and upsert are atomic; all error paths avoid partial writes; idempotency and inactive-row history are preserved.
6. **Lifecycle semantics:** completed and cancelled GoalChats reject both activation and deactivation; reads and existing terminal lifecycle behavior remain correct.
7. **Regression quality:** inspect exact PostgreSQL lock-observation SQL, database scoping, observer exclusion, blocker PID verification via `pg_blocking_pids(pid)`, timeout, task cleanup and assertions. Ensure tests cannot pass due to an unrelated waiting session.
8. **Compatibility and scope:** no unintended API, schema, protocol, frontend, or unrelated behavior changes.

## 4. Phase 2T findings and remediation to independently verify

F-01 (MAJOR): the prior test simulated terminalization with direct SQL. Remediation replaces it with real `complete_goal_chat` / `cancel_goal_chat` calls and adds the reverse activation-first interleaving. Verify completed and cancelled paths, activation history and absence of writes.

F-02 (MINOR): prior `pg_stat_activity` observation was broad and did not prove the exact blocker. Remediation scopes to `current_database()`, excludes the observer backend, requires `wait_event_type = 'Lock'`, and checks the exact blocker PID through `pg_blocking_pids(pid)`. Inspect the queries identifying lifecycle and activation backend PIDs.

The first exact-HEAD CI attempt exposed SQL string escaping errors in the new tests. These were corrected in test-only commit `1388778ae50e1bfb07814a708e17380c863cf15a`; inspect the final SQL literal representation directly.

## 5. CI evidence (supporting, not a substitute for code review)

Exact-current-HEAD Tier 2 CI run: [#52229984362](https://github.com/Idevance/ai-pm/actions/runs/52229984362), on `1388778ae50e1bfb07814a708e17380c863cf15a`.

Reported successful required jobs include:
- Change impact triage
- Public-registry build / Clippy / formatting checks
- Windows mirror lock checks
- Linux workspace doctests
- Linux full-test archive
- Linux full-test shards 1/4 through 4/4

Three affected-closure Tier 1 jobs were skipped by the Tier 2 selector; skipped is not passed. All four Linux full-test shards, including shard 2/4 containing the new concurrency tests, succeeded. Reviewer should verify exact HEAD/run association and inspect the relevant test execution.

## 6. Prior AI technical review (reference only)

[Phase 2S AI Technical Review](IVP-ACTIVATION-TERMINAL-GUARD-REVIEW-PHASE-2S.md)

- Exact reviewed HEAD: `64c12bddd1ae406a72ead3274dae0ce43232939d`
- Result: `PASS — NO BLOCKING FINDINGS`
- Explicit limitation: AI technical second-pass only; not independent human/second-party sign-off and not Owner acceptance.

## 7. Required reviewer output

The independent reviewer should publish a review record containing:

- Reviewer identity and review date.
- Exact PR head SHA and base SHA.
- Confirmation of the files and scope reviewed.
- Method/evidence (diff, source paths, tests/CI actually inspected or executed).
- Findings classified by severity, with file/line references where applicable.
- Explicit decision: `PASS`, `PASS WITH CONDITIONS`, or `REQUEST CHANGES`.
- Any residual risk and required follow-up.
- Confirmation that the review is independent of implementation and the Phase 2S AI review.

A GitHub review may be submitted by the reviewer under their own account. Do not manufacture a second-party review or submit a review on another person's behalf.

## 8. Governance boundary

This handoff does not grant merge, deployment, release, production/Alpha database, or DEV-TASK-177 authorization. PR #89 must remain OPEN / Draft until the independent review and applicable Owner/project acceptance gates are complete.

No independent reviewer identity has been assigned or recorded in this handoff. PR #89 remains OPEN / Draft; no merge or deployment is authorized.