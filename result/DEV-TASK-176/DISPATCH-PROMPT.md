# DEV-TASK-176 — Executor Handoff Prompt

**Governance:** DEV-TASK-176 / [dev-ai-om Issue #72](https://github.com/Idevance/dev-ai-om/issues/72)  
**Implementation repository:** `Idevance/ai-pm`  
**Branch:** `feat/dev-task-176-hci01-v04-backend`  
**Base:** `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`  
**Authorization:** Owner 2026-12-27 “go”; implementation and isolated-test work only. No merge/deploy/production authority.

## Assignment

Implement HCI-01 V0.4 Goal-chat Backend exactly as defined by the canonical Task and accepted design baseline. Read the full DEV-TASK-176 Task record, DEV-TASK-174 Owner acceptance record, HCI-01 V0.4 semantic baseline and ODR before editing.

Authoritative design artifacts in `Idevance/dev-ai-om`:
- `result/DEV-TASK-174/BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md`
- `result/DEV-TASK-174/MIGRATION-0084-0085-EXECUTABLE-SQL.md`
- `result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md`
- `result/DEV-TASK-174/TRACEABILITY-MATRIX-OQ-I-AC.md`
- `result/DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md`

Read `AGENTS.md`, `docs/architecture/engineering-lifecycle-policy.md`, and the local testing instructions first. The Task contains the narrow Owner-approved U-5 exception to the Greenfield default. Do not generalize it. Do not access production or Alpha databases. No Alpha/local data inventory or migration is permitted until the exact Owner-approved environment and dataset boundary are identified and explicitly available.

## Required execution order

1. **Preflight:** re-fetch master and branch; verify the branch base remains the pinned SHA; inspect migrations, PRs and worktree. If master moved, do not rebase/force-push blindly; report and reconcile.
2. **T-B0:** implement capability roles, separated connections and trusted ODR verification. Prove ordinary REST/app callers cannot impersonate verifier, authorizer or timeline function roles.
3. **T-B1:** implement migration 0084 additive preparation and Owner-operated per-row triage runbook; then implement atomic 0085. Build isolated, seeded PostgreSQL fixtures from the real 0076–0083 schema. Do not make up Owner outcomes.
4. **T-B2/T-B3:** implement unified timeline, append-only sequence allocation, opaque `{v,g,d,s,k}` cursor, message/reference APIs, Subject/pointer/abolish/naming behavior.
5. **T-B4:** integrate worker final replies and existing Execution/Output/member anchors without widening non-Goal-chat scope.
6. **T-B5:** implement and run every BT/CT obligation in the accepted traceability matrix. Use real independent PostgreSQL sessions for concurrency. Execute migrations, rollback/retry, catalog/ACL and restore/rehearsal tests. Preserve DEV-TASK-168 regression coverage.
7. Run local focused tests, required full workspace commands (respect Q10 exclusion/special-run instructions in AGENTS), tiered CI and PA-08. Record exact tested SHA and actual test evidence.
8. Produce implementation report and evidence archive, request independent exact-head review. Do not merge the PR.

## Frozen semantics / hard stops

- U-5 Option A: preserve/map only the explicitly identified Alpha/local GoalChat data, with inventory and backup. Each legacy inactive row requires explicit per-row Owner authorization and outcome. Never infer abolished/legacy_inactive or fabricate principal/time/rationale/ODR provenance.
- U-6: references persist once created; there is no context-reference removal endpoint or semantic.
- GoalChat/Subject/Discussion use the accepted independent HCI-01 model; do not opportunistically reuse legacy Conversation persistence.
- Vue 3 `Idevance/ai-pm-frontend` is the only active frontend direction; do not edit frontend repos.
- No direct timeline writes; all writes go through `append_discussion_timeline_entry`. No legacy GUC credential.
- No production DB, Alpha deployment, production data, release, merge, or protocol-file changes.
- Do not touch PR #82 or `feat/goal-chat-alpha-subject-adjustments`.
- No non-Goal-chat domains, `pm-domain`, or `pm-infrastructure` changes.
- Stop and report any conflict with HCI-01 V0.4, ODR, Owner decisions, or accepted contract. Do not silently resolve semantic ambiguity.

## Delivery

- Keep all implementation changes on the assigned branch.
- Provide exact commits, changed-file inventory, migration rehearsal logs, actual PostgreSQL version/roles/fixtures, all test commands/results, CI run IDs, and known limitations.
- Distinguish PASS / FAIL / NOT RUN / BLOCKED. A script existing is not evidence that it ran.
- Open a PR to `master` only after the exact-head evidence package is complete and independent review is requested. PR merge remains separately unauthorized.
