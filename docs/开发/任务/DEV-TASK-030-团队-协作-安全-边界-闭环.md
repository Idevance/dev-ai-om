# DEV-TASK-030 — TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure

- Status: **Completed — Owner accepted 2026-12-11; PR #57 merged into the authorized feature base; independent exact-head review PASS**
- Authorization: **Authorized** — bounded implementation, validation and task-scoped documentation; **PR #57 merge separately authorized by Owner on 2026-12-09**; deploy/shared-database operations remain excluded
- Last Updated: `2026-12-11`
- Execution Links:
  - Parent implementation PR [`Idevance/ai-pm#55`](https://github.com/Idevance/ai-pm/pull/55): **In Progress** (separate parent implementation; not the completion status of this security-closure Task)
  - Follow-up security-closure PR: [`Idevance/ai-pm#57`](https://github.com/Idevance/ai-pm/pull/57) (`fix/team-collab-security-boundary-closure` → `feat/team-wide-collaboration-greenfield`, exact reviewed HEAD `55bc74783afd0b83216860ce86623d8f46313900`, merged by squash as `196100922dfbe89a06860218aeec00b6457a0699`)
  - Implementation report: [TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure Report](../../reviews/TEAM-COLLAB-GREENFIELD-002-SECURITY-BOUNDARY-CLOSURE-REPORT-2026-12-09.md)
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Goal: close the security findings discovered during independent review of `Idevance/ai-pm#55` before either the implementation or companion documentation PR is merged.
- Parent work: TEAM-COLLAB-GREENFIELD-001; `Idevance/ai-pm#55`; `Idevance/dev-ai-om#30`.
- Implementation authority: `Idevance/ai-pm`.
- Documentation authority: `Idevance/dev-ai-om` (mainline-only; update this Task/report directly on `main`).
- Authorized source base: exact current head of `feat/team-wide-collaboration-greenfield` (at activation: `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`).
- Suggested implementation branch: `fix/team-collab-security-boundary-closure`, created from the current PR #55 head. Do not rebase the existing 29-commit feature branch or rewrite its history.

## 1. Objective

Close the three independently confirmed authorization defects and verify two adjacent Greenfield safety assumptions:

1. Audit SSE must never disclose audit events across Tenant boundaries and must respect the same Team visibility model as other audit reads.
2. Task update must authorize against the Task's owning Project and Team, not merely the Tenant.
3. Document-processing reads and derived artifacts must be scoped to the caller's authorized Team/Project set, not merely the Tenant.
4. The migration-0065 fixture helper and synthetic/implicit bootstrap paths must not create or expose fixture identities/Teams for arbitrary production Tenants.
5. Greenfield migration operational documentation must explicitly explain that existing development/test databases containing Project rows cannot apply migration 0063 without an explicitly authorized reset/recreation.

## 2. Confirmed findings

### F1 — P0: cross-Tenant audit SSE disclosure

Location: `apps/pm-api/src/audit_stream.rs` (`stream_handler`, `AuditFeed`, listener/broadcast path).

Current reviewed behavior: the stream handler does not bind the authenticated principal; one process-wide broadcast distributes audit notifications; the event payload does not carry a Tenant discriminator. An authenticated subscriber can therefore receive other Tenants' audit frames.

Required:
- Authenticate every SSE subscription and derive Tenant/Team scope from the server-side principal; never accept scope identifiers from query/body as authority.
- Carry authoritative Tenant and relevant Team/Project scope in the event envelope, or use isolated per-Tenant/per-scope channels.
- Filter before serializing/sending an event to a subscriber. Frontend filtering is not a mitigation.
- Preserve reconnect/keepalive behavior and avoid leaking identifiers or payload fragments through error frames.
- Align event visibility with the ordinary audit-read policy. At minimum, no cross-Tenant event; for Project-scoped audit events, enforce owning-Team visibility.
- Add negative tests with two Tenants and two Teams in one Tenant, plus positive same-Team delivery and unauthorized/machine-channel cases.

### F2 — P1: Task update is Tenant-only

Locations: `apps/pm-api/src/pm_writes.rs::update_task_handler`; `crates/pm-application/src/pm_write/task.rs::update_task`.

Current reviewed behavior: update authorization checks that the Task is in the caller's Tenant but does not establish owning Project/Team membership or the explicit machine-grant channel.

Required:
- Resolve Task → Project → owning Team using server-side identifiers inside the write transaction.
- For trusted interactive humans, require active human membership in the owning Team.
- For API key/client credential/service/Agent channels, preserve the explicit-grant policy; never inherit Team-wide human visibility.
- Keep Tenant isolation and transaction/concurrency semantics. Do not trust caller-supplied project/team identifiers.
- Add tests: same-Team human allowed; same-Tenant different-Team human denied; cross-Tenant denied; machine identity with explicit project grant allowed only where current policy permits; machine identity without grant denied.

### F3 — P1: docproc read surfaces are Tenant-wide

Location: `apps/pm-api/src/docproc.rs` and the underlying document-processing service/repository queries.

Current reviewed behavior: optional Project filtering can fall back to Tenant-wide listing; related versions/jobs/reports/artifacts use Tenant as the primary boundary.

Required:
- Inventory every docproc read endpoint and every related object/query: documents, versions, jobs, reports, artifacts and any download/resolve route.
- Establish the authoritative owning Project and Team for each object. If a record has no direct Team field, derive through its authoritative parent; do not infer from filenames or caller input.
- Scope list and detail reads to all and only the caller's authorized Team/Project set. An omitted `project_id` must not mean unrestricted Tenant-wide access.
- Ensure child records cannot be fetched by guessing IDs if the parent document/job is outside scope.
- Keep existing data ownership semantics; do not introduce a new Team-owned KB schema/storage migration in this Task.
- Add tests for same-Team cross-Project reads, same-Tenant cross-Team denial, cross-Tenant denial, child-object ID guessing, and multi-Team callers if supported.

## 3. Adjacent safety verification

### V1 — migration 0065 fixture helper

Inspect `core.fixture_team_id(tenant)`, function owner, SECURITY DEFINER/INVOKER behavior, EXECUTE grants, search_path, and all call sites.
- Normal application principals must not be able to invoke it to create fixture Teams for arbitrary Tenants.
- Restrict it to an explicit test/seed-only path or a narrowly validated SYSTEM_TENANT fixture context.
- Add a database-level negative test for arbitrary Tenant IDs and privilege checks.
- Do not silently make it a general Tenant bootstrap API.

### V2 — synthetic/implicit bootstrap paths

Inspect `bootstrap.rs` and all Synthetic/Implicit Customer/Owner fixture helpers.
- Prove these paths are test/seed-only or otherwise unreachable from production user-facing routes.
- If reachable, close the production route and add regression tests.
- Do not remove legitimate production bootstrap behavior without documenting the contract.

## 4. Migration and environment safety

- Migration 0063 adds `core.project.team_id NOT NULL` without backfill. The DRY-RUN-001/002 databases contain development/test Project rows and cannot apply it as-is.
- Update the implementation report/runbook with this explicit precondition: those disposable development/test databases require an explicitly authorized reset/recreation before applying 0063; no automatic reset, destructive DDL/DML, hidden backfill, or data clearing is allowed.
- Fresh empty-database migration tests are necessary but do not prove an existing database can upgrade.
- Do not connect to production, deploy, run migrations against existing shared databases, reset any database, publish, or merge PRs.

## 5. Scope boundaries

In scope: the three security fixes, fixture/bootstrap safety verification, focused/full regression tests, CI, source implementation report, and this Task's evidence/status updates.

Out of scope:
- Project Team transfer API or dual-Owner protocol.
- KB Team-owned storage migration.
- PC Product-scoped persistence migration.
- General redesign of the authorization model or introduction of object ACLs/document-level grants.
- Unrelated refactors or new product features.
- Rewriting/rebasing the 29 commits already in PR #55.

Preserve the approved model: ordinary active human Team members collaborate across their Team; Tenant isolation is absolute; machine/Agent/service channels do not inherit human Team-wide access; protected actions retain their existing hard gates.

## 6. Deliverables

1. Source branch with focused commits based on the exact current PR #55 head.
2. Tests covering the matrices in F1–F3 and V1–V2.
3. Full backend regression results and relevant CI checks, with environment-dependent failures separated from regressions.
4. Updated implementation report with exact commit SHAs, commands, pass/fail counts, and remaining limitations.
5. Updated Greenfield operational runbook documenting the 0063 precondition and explicit no-reset rule.
6. Follow-up PR targeting the existing feature branch (or an equivalent clearly documented integration strategy) without changing PR #55 history.
7. Independent exact-head review after implementation; findings must be resolved before recommending merge.

## 7. Acceptance criteria

- No audit SSE subscriber receives an event outside its authorized Tenant/Team scope; tests prove this at the server boundary.
- Task update cannot be performed by an unrelated same-Tenant Team member; all identity channels follow the common authorization policy.
- No docproc list/detail/version/job/report/artifact/download path can read an object outside the caller's Team/Project scope, including by omitting filters or guessing child IDs.
- Fixture helper cannot be invoked by ordinary runtime principals to create fixture data for arbitrary Tenants.
- Synthetic/implicit bootstrap fixtures are not reachable through production routes unless explicitly designed and protected.
- No unrelated migration/data reset/deploy/release/merge occurred.
- All relevant targeted tests pass; full regression and CI evidence is recorded; exact-head independent review has no unresolved P0/P1 findings.

## 8. Execution and authorization boundary

Owner instruction “继续推进” authorizes this bounded implementation/validation task. The implementer may inspect and modify source code, tests and task-scoped documentation; create branches/commits/PRs; and run isolated local/CI tests.

This authorization does **not** include PR merge, production access, shared database DDL/DML, database reset/recreation, deployment, release, secret/credential changes, or expansion into the out-of-scope migrations. Stop and request Owner judgment if a fix requires any of those actions or materially changes the approved permission model.

## 9. Agent assignment

- Implementer: external coding Agent (Codex or equivalent) working in `Idevance/ai-pm`.
- Integrator: AI-PM project lead; coordinate file ownership and consolidate commits.
- Reviewer: independent reviewer on the final exact head, not the implementation agent.
- Owner: final merge authorization and acceptance.

## 10. Status log

- 2026-12-09: Task activated and authorized for the bounded security-closure scope. Lifecycle status is **Ready** because the follow-up security implementation has not yet begun. Parent implementation PR #55 is separately **In Progress**; its state must not be copied onto this Task. Follow-up branch exists from the then-current #55 head. No merge/deploy/database mutation authorized.



## 11. 2026-12-09 session closeout and documentation workflow

- Owner confirmed the documentation-repository workflow: **all existing `dev-ai-om` PRs should be merged after content/CI checks; future documentation work is committed directly to `main`, without documentation branches or PRs.** This is a `dev-ai-om`-specific rule; it does not silently change the separate `ai-pm` source-code workflow.
- Companion documentation PR [`dev-ai-om#30`](https://github.com/Idevance/dev-ai-om/pull/30) was squash-merged into `main` at `a63c9a48ef126489bb3a7be1226b8646770000e2`. The repository had **zero open PRs** immediately after the merge.
- The merge records TEAM-COLLAB-GREENFIELD-001 design/implementation facts, but does not merge or authorize `ai-pm#55`. The source implementation remains unmerged pending completion and independent review of this security-closure task.
- Independent review findings F1–F3 and V1–V2 are already specified in §§2–3 above; the migration-0063 disposable-database precondition and no-reset/no-shared-DB-mutation boundary are specified in §4. These are the authoritative task scope; do not create duplicate competing task documents.
- **Historical state snapshot (superseded):** At the time this session note was written, the Owner had reported that `ai-pm` modifications were underway. This was a historical observation and is not the canonical state of this separate security-closure Task. The later Status log below supersedes this snapshot: implementation has begun and is now **In Review / Authorized**. Keep this Task distinct from parent PR #55 status.
- Documentation changes for this Task must be committed directly to `dev-ai-om/main`. Update the task and implementation report in place as evidence arrives; do not open a documentation PR.


## Status log

- 2026-12-09: Status reconciled to **Ready / Authorized**. Follow-up branch exists at the authorized #55 base, but no security-fix implementation commit is recorded; #55 remains the active parent implementation and is not evidence that this security-closure Task has started.


- 2026-12-09: Clarification: the earlier §11 `In Progress` sentence is retained as a historical snapshot only. The canonical Task state remains **Ready / Authorized** because no security-fix implementation commit is recorded; parent PR #55 progress is not inherited by this Task.


- 2026-12-09: **Implementation submitted for independent review**. The Task transitions **In Progress → In Review** because the bounded implementation and local validation are complete and PR #57 is open at exact HEAD `55bc74783afd0b83216860ce86623d8f46313900`. GitHub snapshot: PR #57 Open/unmerged; zero formal reviews and zero inline review threads at intake. The implementation report records focused tests and the 2039-test nextest baseline comparison. CI does not trigger for this feature-branch target. No merge, deployment, shared-database mutation or reset was performed. Next gate: independent exact-head review by a reviewer other than the implementer; no unresolved P0/P1 findings; then Owner acceptance/merge authorization. Authorization remains limited to implementation/validation/docs and does not include merge/deploy/shared DB operations.

- 2026-12-09: **Historical implementation evidence** (5 commits from `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`, pushed as PR #57, HEAD `55bc74783afd0b83216860ce86623d8f46313900`, not merged): F1 audit SSE server-side tenant/team filtering (`78887408`), F2 task-update owning-team authorization (`bd333988`), F3 docproc caller-scope read boundary (`312f7515`), V1/V2 fixture/bootstrap lockdown incl. migration 0066 (`d163525c`), 0063 precondition runbook section (`55bc7478`). Targeted tests: F1 7/7, F2 17/17, F3 10/10 (new), V2 route regression 10/10, V1/V2 lockdown 2/2. Full backend regression (nextest): **2039 run, 2027 passed, 12 failed (all pre-existing at base f4c566b5 or environment-dependent — plan_decomposition 4, discovery_writeback 4, kb_pc_repo_flows 1, e2e_flow 3 GitLab-unreachable), 1 skipped**; 0 regressions (base-run comparison evidence in the implementation report). Red lines respected: no production/shared-DB DDL/DML, no resets, no deploy/merge. Follow-up PR #57 does not trigger ai-pm CI (workflows pin `master`); local full regression is the recorded evidence. (At the time of writing this entry, the remaining gates were the independent exact-head review and Owner merge authorization.)

- 2026-12-09: **Independent exact-head review complete — PASS, no unresolved P0/P1 findings** (separate reviewer session per §9; report: [DEV-TASK-030 Independent Security Review](../../reviews/DEV-TASK-030-INDEPENDENT-SECURITY-REVIEW-2026-12-09.md)). Preflight SHAs verified via GitHub API + local checkout; all five targeted suites re-run independently at exact HEAD `55bc7478` — 46/46 green (7+17+10+10+2). Route inventory complete (docproc 11/11 gated, sibling task routes already gated), production call sites of `core.fixture_team_id` confirmed zero outside `#[cfg(test)]`, Synthetic bootstrap reachable only from tests/eval tooling, 0066 semantics verified including the disclosed owner-role nuance. Five non-blocking observations recorded in the review report (docproc.document FK, sqlx error echo, SSE per-event query cost, decide_handler tenant-only scope, project-create channel gate). **Remaining: Owner merge authorization only.**


## 12. Owner merge authorization (2026-12-09)

- Following the independent exact-head security review PASS, the Owner authorized merging `Idevance/ai-pm#57` on 2026-12-09.
- This is a separate, explicit authorization for the PR merge only; it does not authorize deployment, release, production/shared-database access or mutation, database reset, or scope expansion.
- At the time of this update, PR #57 remains **OPEN / unmerged** at exact HEAD `55bc74783afd0b83216860ce86623d8f46313900`. The Task therefore remains **In Review / Authorized**, not Completed. Complete the merge and verify the resulting target-branch state before recording final acceptance and closure.
- The execution client is not authorized to edit this Markdown file. Runtime Task status and execution evidence are updated through the AI-PM Task interface; the project coordinator maintains this document as a milestone/acceptance snapshot.


- 2026-12-09: Owner-confirmed merge authorization was revalidated against the Task's top-level authorization metadata and Status Board. PR #57 was merged by squash into its intended feature-branch base (not into master) using expected head `55bc74783afd0b83216860ce86623d8f46313900`. GitHub confirms PR state **closed/merged**, merge commit `196100922dfbe89a06860218aeec00b6457a0699`; compare confirms it is exactly one commit ahead of base `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`. No Actions workflow run or combined status check was returned for the merge commit; the independent exact-head targeted test evidence remains 46/46 PASS. PR #55 remains separate and unmerged.


## 13. Owner acceptance and closure (2026-12-11)

- Owner accepts DEV-TASK-030 as **Completed**. Acceptance basis: all three authorization findings (P0 audit SSE, P1 Task update, P1 docproc) and fixture/bootstrap safety findings V1/V2 were implemented in PR #57, merged into the authorized feature-branch base at `196100922dfbe89a06860218aeec00b6457a0699`, and independently reviewed PASS at exact implementation HEAD `55bc74783afd0b83216860ce86623d8f46313900` with **46/46 targeted tests** and no unresolved P0/P1 findings.
- The migration 0063 operational precondition/no-reset rule is documented in the migration-window runbook. No production/shared database mutation, reset, deployment or release was performed.
- Five non-blocking observations remain documented in the independent review; they do not reopen this bounded security-closure Task. Any further remediation requires separately scoped follow-up work.
- This acceptance closes DEV-TASK-030 and its tracking Issue #56 only. It does not approve or authorize merge of parent PR #55; that PR remains a separate Owner decision.
