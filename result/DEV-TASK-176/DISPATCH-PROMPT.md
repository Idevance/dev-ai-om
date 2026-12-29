# DEV-TASK-176 — Executor Handoff Prompt

**Governance:** DEV-TASK-176 / [dev-ai-om Issue #72](https://github.com/Idevance/dev-ai-om/issues/72)  
**Implementation repository:** `Idevance/ai-pm`  
**Active branch:** `feat/dev-task-176-v04-greenfield-20261229`  
**Base:** `master@99134509afce69afc7e01bebadf0f25c8b4d8500`  
**Authorization:** Owner 2026-12-27 “go”; implementation and isolated-test work only. No merge/deploy/production authority.

## Assignment

Implement HCI-01 V0.4 Goal-chat Backend exactly as defined by the canonical Task and accepted design baseline. Read the full DEV-TASK-176 Task record, DEV-TASK-174 Owner acceptance record, HCI-01 V0.4 semantic baseline and ODR before editing.

Authoritative design artifacts in `Idevance/dev-ai-om`:
- `result/DEV-TASK-174/BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md`
- `result/DEV-TASK-174/MIGRATION-0084-0085-EXECUTABLE-SQL.md`
- `result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md`
- `result/DEV-TASK-174/TRACEABILITY-MATRIX-OQ-I-AC.md`
- `result/DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md`

Read `AGENTS.md`, `docs/architecture/engineering-lifecycle-policy.md`, and the local testing instructions first. Owner clarification 2026-12-29: AI-PM is pre-production, has no users and has no historical data. Greenfield policy applies without a legacy-data exception. Build the target V0.4 schema directly from an empty database. Do not access production or Alpha databases.

## Required execution order

1. **Preflight:** re-fetch master and branch; verify the branch base remains the pinned SHA; inspect migrations, PRs and worktree. If master moved, do not rebase/force-push blindly; report and reconcile.
2. **T-B0:** implement only runtime capabilities needed by V0.4 timeline append and normal tenant/OwnerScope authorization; no triage verifier/authorizer or ODR subsystem.
3. **T-B1:** implement one migration `0087_goal_chat_v04_discussion_model.sql` for a fresh empty database. No legacy triage, snapshot ledger, backup/restore, root archive/mapping, or migration-wide lock protocol. Preserve DEV-TASK-181 migration 0086 unchanged.
4. **T-B2/T-B3:** implement unified timeline, append-only sequence allocation, opaque `{v,g,d,s,k}` cursor, message/reference APIs, Subject/pointer/abolish/naming behavior.
5. **T-B4:** integrate worker final replies and existing Execution/Output/member anchors without widening non-Goal-chat scope.
6. **T-B5:** implement and run the greenfield BT/CT set: empty-database initialization, schema/catalog/ACL, timeline, rollback, pagination, runtime concurrency and DEV-TASK-168 regression coverage.
7. Run local focused tests, required full workspace commands (respect Q10 exclusion/special-run instructions in AGENTS), tiered CI and PA-08. Record exact tested SHA and actual test evidence.
8. Produce implementation report and evidence archive, request independent exact-head review. If the required exact-head CI is only triggered by pull_request and workflow_dispatch cannot be invoked through the available execution interface, a validation-only Draft PR may be opened to trigger CI before the evidence package is complete. Keep it Draft / unmerged; this does not satisfy independent review, Owner Acceptance or merge authorization.

## Runtime queue decision — Owner clarification (2026-12-29)

- Do **not** use RabbitMQ for GoalChat at this stage.
- Keep GoalChat Execution on the existing PostgreSQL-backed queue/claim/lease/fencing/Worker path.
- Do not add a second queue, outbox, event bus or dual-dispatch path for GoalChat.
- Revisit RabbitMQ only if a concrete measured requirement cannot be met by the current PostgreSQL worker path and the Owner accepts that change.

## Frozen semantics / hard stops

- Greenfield: no users or historical data; no data migration or legacy compatibility.
- U-6: references persist once created; there is no context-reference removal endpoint or semantic.
- GoalChat/Subject/Discussion use the accepted independent HCI-01 model; do not reuse legacy MainConversation/Root Subject/fork persistence.
- Vue 3 `Idevance/ai-pm-frontend` is the only active frontend direction; do not edit frontend repos.
- Application services must use `append_discussion_timeline_entry` for normal timeline allocation; do not add an alternate application write path or legacy GUC credential. **This is currently an application convention, not a database ACL guarantee**: migration 0087 does not yet prevent the configured runtime DB role from directly inserting timeline rows. Do not claim otherwise. The exact runtime/migration role topology must be established before adding `SECURITY DEFINER`, dedicated function ownership or GRANT/REVOKE changes; track this as an open AC-176-02 / AC-176-05 gap.
- No production DB, Alpha deployment, production data, release, merge, or protocol-file changes.
- Do not touch PR #82 or `feat/goal-chat-alpha-subject-adjustments`.
- No non-Goal-chat domains, `pm-domain`, or `pm-infrastructure` changes.
- Stop and report any conflict with HCI-01 V0.4, ODR, Owner decisions, or accepted contract. Do not silently resolve semantic ambiguity.

## Delivery

- Keep all implementation changes on `feat/dev-task-176-v04-greenfield-20261229`.
- Provide exact commits, changed-file inventory, migration rehearsal logs, actual PostgreSQL version/roles/fixtures, all test commands/results, CI run IDs, and known limitations.
- Distinguish PASS / FAIL / NOT RUN / BLOCKED. A script existing is not evidence that it ran.
- Open a PR to `master` only after the exact-head evidence package is complete and independent review is requested. PR merge remains separately unauthorized.


## Owner correction — greenfield scope (2026-12-29)

The Owner explicitly clarified that the system has no users and no historical data. This supersedes the U-5 Alpha data preservation/triage path for DEV-TASK-176. Use one 0087 greenfield schema migration; 0086 remains owned by DEV-TASK-181. Remove historical triage, ODR verification, backup/restore, root archival/mapping and migration-wide locks from implementation. Preserve runtime invariants and test from an empty database. Active branch: `feat/dev-task-176-v04-greenfield-20261229` from `master@99134509afce69afc7e01bebadf0f25c8b4d8500`.


## Owner clarification — GoalChat messaging infrastructure (2026-12-29)

RabbitMQ is available in the wider platform, but **GoalChat does not use RabbitMQ at this stage**. Do not add RabbitMQ consumers/producers, queues, routing keys, or a parallel dispatch path merely because the infrastructure exists. Keep GoalChat Execution on its existing PostgreSQL-backed claim/lease/fencing worker. Continue using the existing transactional outbox only where the established integration contract requires it. Reconsider RabbitMQ only if a concrete GoalChat integration requirement makes it necessary and the Owner approves the change.


## Verified database ACL limitation — Owner follow-up (2026-12-29)

Source inspection of migration 0087 confirmed that the append function and immutable-history triggers exist, but the migration does not create/assign a dedicated function-owner role, revoke direct timeline INSERT from the runtime role, or grant EXECUTE on a privileged append function. Current source inspection confirms both `apps/pm-api/src/main.rs` and `apps/pm-worker/src/main.rs` read `DATABASE_URL`; additionally, `pm-api` runs SQLx migrations through the same pool immediately after connecting. The API therefore has no separate migration credential/runtime credential split in its current startup path, and the Worker uses the same configuration key. A dedicated function owner or GRANT/REVOKE statements alone would not create a valid boundary while API startup still needs migration privileges.

Therefore:
- Treat unified append as the required **application write path**, not as a database-enforced capability boundary.
- AC-176-02 and the ACL part of AC-176-05 remain open; do not mark them passed.
- Do not introduce role provisioning or SECURITY DEFINER changes by assumption. First establish the actual deployment role topology, then implement and test the smallest valid ACL boundary under those roles.
- The immutable triggers and relational constraints remain useful, but they do not block a role with INSERT privilege from creating a timeline row directly.

The finding is source-level only; no PostgreSQL connection or privilege test was run.


## Validation transport update — 2026-12-29

A validation-only Draft PR [#95](https://github.com/Idevance/ai-pm/pull/95) was opened at exact branch HEAD `268665068fc32bc9ed68ebac6df12457628b3fcb` because the repository CI entrypoint supports `pull_request` and `workflow_dispatch`, while the available GitHub execution interface exposes no workflow-dispatch action. PR #95 remains OPEN / Draft / Unmerged. Exact-head Tiered CI Run [#52445111318](https://github.com/Idevance/ai-pm/actions/runs/52445111318), run number 98, has started; the latest job check showed Change impact triage in progress. CI is IN PROGRESS, not PASS. Do not interpret PR creation as validation or merge approval.
