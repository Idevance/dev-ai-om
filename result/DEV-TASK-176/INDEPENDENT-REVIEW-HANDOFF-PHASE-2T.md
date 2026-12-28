# DEV-TASK-176 — Independent Review Handoff (Phase 2T)

- Review target: [Idevance/ai-pm PR #89](https://github.com/Idevance/ai-pm/pull/89)
- Required review baseline: `64c12bddd1ae406a72ead3274dae0ce43232939d`
- Base commit: `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`
- Branch: `feat/dev-task-176-hci01-v04-backend`
- Handoff status: `READY FOR INDEPENDENT REVIEW — REVIEWER NOT YET RECORDED`
- PR state at handoff check: OPEN / Draft; no merge.
- Last review-record check: no GitHub review submissions and no inline review threads were returned.

## 1. Purpose and independence requirement

This package enables a reviewer who did not implement the change and did not author the Phase 2S AI technical review to perform an independent exact-HEAD review. The Phase 2S result is supporting evidence only; it is not a substitute for this review.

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
3. **Terminal-state race:** both orderings are safe: activation obtains the lock first, or terminalization commits first and activation is rejected after acquiring the lock.
4. **Authorization and tenancy:** OwnerScope/current-principal authorization is preserved; Subject membership validation is tenant- and GoalChat-scoped and cannot be bypassed by a race.
5. **Transaction behavior:** Subject validation and upsert are atomic; all error paths avoid partial writes; idempotency and inactive-row history are preserved.
6. **Lifecycle semantics:** completed and cancelled GoalChats reject both activation and deactivation; reads and existing terminal lifecycle behavior remain correct.
7. **Regression quality:** tests exercise the required states and concurrency behavior; identify any meaningful gap in the test harness.
8. **Compatibility and scope:** no unintended API, schema, protocol, frontend, or unrelated behavior changes.

## 4. Known observation to assess independently

The deterministic lock-race test holds the GoalChat row and performs the terminal status update directly in its test transaction. It does not invoke the public `complete_goal_chat` or `cancel_goal_chat` service function during that exact interleaving. Separate regression coverage invokes both public lifecycle functions sequentially, and the unchanged lifecycle source uses GoalChat-first lock ordering.

The reviewer should decide whether this is sufficient evidence or whether a public-service-path concurrency test is required. The prior AI review classified it as non-blocking; that classification is not binding on the independent reviewer.

## 5. CI evidence (supporting, not a substitute for code review)

Latest reported Tier 2 CI run: [#52208437338](https://github.com/Idevance/ai-pm/actions/runs/52208437338).

Reported successful required jobs include:
- Change impact triage
- Public-registry build / Clippy / formatting checks
- Windows mirror lock checks
- Linux workspace doctests
- Linux full-test archive
- Linux full-test shards 1/4 through 4/4

Three affected-closure jobs were skipped by the Tier 2 selector; they must not be described as passed. The independent reviewer should verify the run and its association with the exact required HEAD before relying on it.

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

No independent reviewer identity has been assigned or recorded in this handoff.