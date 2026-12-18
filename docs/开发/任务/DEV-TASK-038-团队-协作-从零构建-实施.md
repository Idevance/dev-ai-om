# DEV-TASK-038 — TEAM-COLLAB-GREENFIELD-001 Project-Team Ownership & Team-wide Collaboration

- Task ID: `DEV-TASK-038`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **In Review**
- Authorization: **Owner-authorized implementation/validation/documentation; PR #55 merge subsequently performed by Owner on 2026-12-13**. Deployment, release and shared/production database operations remain outside this Task's authorization.
- Last Updated: `2026-12-14`
- Goal: implement Greenfield Project-Team ownership and Team-wide human collaboration in `Idevance/ai-pm`.
- Execution Links:
  - Implementation PR: [`Idevance/ai-pm#55`](https://github.com/Idevance/ai-pm/pull/55) — **Merged 2026-12-13**
  - Branch: `feat/team-wide-collaboration-greenfield`
  - Final PR head before merge: `9be9817075ac57f0dc27deaf0efbf8928d2175fb`
  - Base: `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - PR metadata snapshot (2026-12-10): 44 commits; GitHub diff endpoint exceeds its 300-file response limit; PR remains OPEN, non-Draft, unmerged and mergeable. Mergeability is not acceptance. Current exact-head CI: PA-07 SUCCESS (run 349); PA-08 SUCCESS (run 415, including Linux shards 1–4); Frontend CI run 87 queued at last observation and explicitly non-blocking by Owner instruction.
- Related security follow-up: [DEV-TASK-030](DEV-TASK-030-team-collab-security-boundary-closure.md), [ai-pm#56](https://github.com/Idevance/ai-pm/issues/56). DEV-TASK-030 is a separate Task and remains **Ready / Authorized** until its own security-fix implementation starts.
- Parent design / authority: Owner instruction for `TEAM-COLLAB-GREENFIELD-001`; PR #55 implementation contract and existing execution evidence.

## Objective

Implement the approved Greenfield model:

1. Every Project belongs to exactly one owning Team.
2. Active human members of the owning Team can read, discover and ordinarily collaborate across that Team's Products and Projects.
3. Product/Project member rows represent responsibility, assignment and reporting, not ordinary visibility grants.
4. Product/Project links express business relationships, not authorization.
5. Agent, Runner, API-key, client-credential and Service channels do not inherit human Team-wide access; they use explicit grants.
6. Tenant isolation remains strict.
7. Avoid legacy compatibility layers, object ACLs and unnecessary role matrices.

## Scope and evidence

The PR body records implementation across migrations 0063–0065, authorization primitives, Project creation/lifecycle, governance gates, Product/Link behavior, MCP/retrieval/visualization boundaries, REST and frontend.

The PR body reports:
- pm-api 505/505 targeted/full-suite results excluding three network-dependent `e2e_flow` cases;
- pm-application 670+ targeted tests and separate q10 18/18;
- pm-infrastructure / pm-mcp 13+ tests;
- frontend typecheck, Vitest 1440/1440, lint and production build/release-guard success.
These are implementer-reported evidence, not independent acceptance. Revalidate exact-head CI and review before acceptance. The PR reports three `e2e_flow` cases blocked by unavailable internal GitLab SSH; do not classify them as passing.

## Acceptance gates

- [ ] DEV-TASK-043 exact-head independent review completed; all P0/P1 findings resolved.
- [ ] DEV-TASK-030 security closure accepted before merge recommendation.
- [x] Migration 0063 existing-database operational precondition documented; no implicit reset/backfill.
- [x] Current PA-07/PA-08 CI and local test evidence reconciled against exact PR head; Frontend queued is recorded as non-blocking by Owner instruction, not as a pass.
- [ ] API, migration, authorization and frontend contracts match the approved model.
- [x] Owner merge action recorded by GitHub on 2026-12-13 (merge authorization evidenced by the actual merge; no separate written waiver is inferred).
- [x] Verify GitHub merged PR #55 into `master` as `44bd2be64838032f409708d817d80c7959c0ded3`.
- [ ] Owner Task acceptance; merge does not itself complete this Task.

## Authorization boundaries

Allowed: source implementation, tests, isolated disposable local test databases, task-scoped documentation, commits and PR updates.

Not authorized: merge, production access, shared database DDL/DML, reset/recreation of existing databases, deployment, release, or changing credentials/secrets. Any such action requires separate explicit Owner authorization.

## Status log

- 2026-12-09: Registered the active implementation as DEV-TASK-038. PR #55 is Open, non-Draft and unmerged at exact head `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`. Status set to **In Progress** because the implementation is actively executing. Security follow-up is tracked separately by DEV-TASK-030; no merge authority is implied.


## 2026-12-09 current-head CI reconciliation

- PR #55 current head was refreshed after DEV-TASK-030 PR #57 merged into the feature branch: `196100922dfbe89a06860218aeec00b6457a0699`; base remains `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- GitHub PR snapshot: Open, non-Draft, mergeable=true; 30 commits; 315 changed files; no submitted PR reviews or review threads were returned.
- Workflow runs at this exact head:
  - PA-07 Blast Radius Regression: success (`48165942490`).
  - PA-08 Registry Portability: failure (`48165942573`).
  - Frontend CI: cancelled (`48165942586`).
- PA-08 job logs identify:
  - `public-registry-build`: `rustfmt --check` failure across the changed-file set.
  - Linux full-test shards: four failing tests in `pm-ai` suites (`plan_decomposition` and `discovery_writeback`), each failing at a human Requirement confirmation with `Forbidden("this action requires an active human member of the project's owning team")`.
  - The affected fixture helpers bootstrap a project with `FIXTURE_TEAM` but do not visibly seed the human as an active `core.team_member`; the new authorization rule now requires that membership. Confirm the common fixture contract and repair the smallest shared fixture path rather than weakening the production authorization gate.
  - A separate known network-dependent `e2e_flow` GitLab limitation remains distinct from these fixture failures.
- The PA-08 result is a real exact-head failing check, not a green CI result. Do not attribute the four failures to environment-only behavior without a base/head comparison.
- No merge, release, deployment, production/shared database operation or source change was performed during this refresh. DEV-TASK-038 remains In Progress / Authorized; merge still requires independent review and explicit Owner authorization.


### Exact-head CI failure triage — 2026-12-09

At PR #55 HEAD `196100922dfbe89a06860218aeec00b6457a0699`, PA-08 run `48165942573` has 9 failing integration tests in addition to the independent rustfmt check failure:

- `pm-ai::plan_decomposition`: 4 tests fail when Requirement confirmation receives `Forbidden("this action requires an active human member of the project's owning team")`.
- `pm-ai::discovery_writeback`: 4 tests fail for the same reason.
- `pm-infrastructure::kb_pc_repo_flows::confirmation_loop_publishes_versions_across_commits`: 1 test fails for the same reason. (The PA-08 run reports this test once; count the exact failed-test list from the run output, not inferred from historical nextest totals.)
- The common cause is test-fixture identity, not a production authorization defect: the affected fixtures create/use a synthetic human and a Project Member row, but do not add that principal as an active `core.team_member` of the Project's owning Team. The new governance rule correctly requires an active human Team Member. Fix the fixtures; do not weaken `ensure_governance_authorized`.
- Relevant fixture locations: `crates/pm-ai/tests/plan_decomposition.rs::fixture`; `crates/pm-ai/tests/discovery_writeback.rs::fixture`; `crates/pm-infrastructure/tests/kb_pc_repo_flows.rs::seed_project` / confirmation-loop setup. The latter currently inserts only `core.project_member` for `SEED_PRINCIPAL`.
- `migrations/0038_org_model_phase1.sql` defines `core.team_member(team_id, principal_id, tenant_id, role)`; valid role is `owner` or `member`. Use `member` for these synthetic test principals unless a test specifically exercises Team Owner behavior.
- `public-registry-build` also fails the changed-file `rustfmt --check`; format only the reported changed Rust files and rerun the exact check.
- PA-07 succeeds. Frontend CI run `48165942586` was cancelled, not passed.
- This triage is source/log analysis only; no production authorization logic or source code was modified.


### Fixture repair implementation — 2026-12-09

- Applied on the existing `feat/team-wide-collaboration-greenfield` branch; no new PR.
- Commits:
  - `f2d6c6fe9fd9ae26f52ef3fa539a06845f61c6ec` — seed owning-Team membership in `pm-ai::plan_decomposition` fixtures.
  - `fa24f0c08369493694d7267f91cf2c8678f8690c` — seed owning-Team membership in `pm-ai::discovery_writeback` fixtures.
  - `dd51e4b8e7b52e56f8c297e6e386b820ec143fa3` — seed owning-Team membership in `pm-infrastructure::kb_pc_repo_flows` confirmation fixture.
- Each fixture inserts `core.team_member` by selecting the Project's owning `team_id` and `tenant_id`, assigning role `member`, and using `ON CONFLICT (team_id, principal_id) DO NOTHING`. Existing Project Member responsibility rows remain unchanged.
- No production authorization code was changed; `ensure_governance_authorized` and owning-Team membership requirements remain intact.
- New exact-head CI started at HEAD `dd51e4b8e7b52e56f8c297e6e386b820ec143fa3`:
  - PA-07 run `48215066636`
  - PA-08 run `48215066553`
  - Frontend CI run `48215066656`
- At documentation update time all three workflows were still running; no test/CI pass is claimed yet.
- The prior PA-08 rustfmt failure covered formatting differences across the PR's changed-file set (18 reported diff locations across existing changed Rust files). This environment has no Rust toolchain and cannot clone the repository, so rustfmt repair remains pending a capable Rust execution environment. Do not claim formatting is fixed.


### CI results update — 2026-12-09 (HEAD dd51e4b8e7b52e56f8c297e6e386b820ec143fa3)

- PA-07 run `48215066636`: unit SUCCESS; integration SUCCESS.
- PA-08 run `48215066553`: Linux workspace doctests SUCCESS; Windows mirror lock SUCCESS; public-registry build job FAILED only at `Check Rust formatting for changed files` (build, Clippy, migration uniqueness, and Prometheus alert validation steps all SUCCESS); Linux test archive job still running at observation time.
- Frontend CI run `48215066656`: frontend job queued at observation time.
- The original nine Team-membership fixture failures are no longer present in the PA-07 integration job; final PA-08 Linux test archive result remains pending.
- Formatting differences currently reported in: `apps/pm-api/tests/docproc_boundary.rs`, `intake.rs`, `pa07_reads.rs`, `pc_proposals.rs`, `pm_lists.rs`, `pm_traceability.rs`, `pm_writes.rs`, `product_domain.rs`, `project_delivery.rs`, `team_project_ownership.rs`; and `crates/pm-application/tests/bootstrap_fixture_lockdown.rs`. This list comes from the exact-head rustfmt job log.
- No Rust toolchain is available in the current coordinator runtime and repository clone is blocked by network DNS. Formatting must be applied by an execution environment with the Rust toolchain; do not manually approximate rustfmt output.


### Exact-head reconciliation — 2026-12-09 (HEAD `413d2fffcf568a8e51d43f077c7b198f08b134cc`)

- PR #55 remains Open, non-Draft, unmerged; GitHub reports mergeable=true. This is not Owner acceptance or merge authorization.
- Exact-head CI:
  - PA-07 Blast Radius Regression: SUCCESS.
  - PA-08 Registry Portability: SUCCESS; Linux full-test shards 1–4 all SUCCESS; Linux doctests, Windows mirror lock, public-registry build and linux-test-archive SUCCESS.
  - Frontend CI: QUEUED because of the known runner infrastructure issue. It is neither a pass nor a code failure. The two latest commits contain no frontend files; historical local frontend validation is evidence, not a substitute for this queued workflow.
- DEV-TASK-038-SECURITY-05: independent exact-head review PASS at this PR head; five channel-boundary test groups and production gate wiring reviewed. It may be closed as a subtask after its task record is reconciled; this does not complete DEV-TASK-038.
- Project Goal test-fixture mismatch is recorded as DEV-TASK-040 (the prior attempted DEV-TASK-039 identifier conflicted with the existing Task Lifecycle Normalization task and was corrected). The fix commit `413d2fff` changes only `apps/pm-api/tests/project_goal.rs` and `apps/pm-api/tests/project_goal_archive.rs`; independent exact-head review PASS.
- Two non-blocking design questions are separately registered, with no implementation authorized:
  - DEV-TASK-041: MCP protected-decision permission mapping vs normative comment/A* contract.
  - DEV-TASK-042: knowledge confirmation owning-Team authority consistency across application service, REST and MCP.
- Current acceptance gates still open: whole-PR independent exact-head review; Owner acceptance of DEV-TASK-030; final DEV-TASK-038 acceptance; explicit Owner authorization to merge PR #55.
- No source changes, PR approval, merge, deployment, release or shared/production database operation was performed during this reconciliation.



### Additional exact-head review gate — 2026-12-09

- DEV-TASK-044 (P1) identified REST API-key/service/unknown channel paths that may inherit Team-wide authority because handlers rely on `AuthedPrincipal.is_admin` or pass only `principal_id` into Team/Product/Project services. Design Proposal V1 is ready for Owner review; no Fix authorized.
- DEV-TASK-045 (P2) records the Tenant-wide Team Owner lookup in Project manager helpers. V1 onboarding currently enforces one Team per Tenant, so no current cross-Team exploit is established; future multi-Team scope and Project Member Owner authority require design clarification.
- PR #55 final acceptance is blocked pending DEV-TASK-044 disposition and completion of DEV-TASK-043. DEV-TASK-041/042 remain proposed, separate design questions.


### Migration rollout preconditions — exact-head review note

- Migration 0063 adds `core.project.team_id NOT NULL` without a default or backfill. Any database with existing Project rows cannot apply it as-is; it requires an explicitly Owner-authorized rebuild/reset or a separately designed data migration.
- Migration 0064 drops `core.approver_grant`. Any existing rows in that table would be permanently discarded. Before applying 0064 to a populated environment, verify the table is empty or obtain explicit Owner authorization for the data disposition.
- No database was inspected, modified, reset or migrated during this review. CI's fresh temporary databases do not establish that a user's existing environment is empty.
- These are deployment/migration authorization gates, not a request to add compatibility code under this review. The Greenfield assumption must be confirmed for each target environment before deployment.



### Authority remediation and exact-head refresh — 2026-12-10

- PR #55 exact head is now `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`, following:
  - DEV-TASK-046 service-boundary enforcement: [`e8cf431b`](https://github.com/Idevance/ai-pm/commit/e8cf431badbeafc464eca886e7c0fc3cc245043d).
  - DEV-TASK-047 regression matrix: [`2b2af6dd`](https://github.com/Idevance/ai-pm/commit/2b2af6dd26d2fd24040dd4b49771438e4ba2653a).
  - DEV-TASK-049 target-Project owning-Team manager fix: [`dde41297`](https://github.com/Idevance/ai-pm/commit/dde41297dbf7a2dae4e69a80bdc6e9a910e8d580).
- Local results recorded for these child Tasks: 124/124 DEV-TASK-046 regression checks; DEV-TASK-047 130 API + 10 service/repository tests; DEV-TASK-049 154 API + 12 service/repository + 333 workspace library tests.
- Exact-head CI: PA-07 SUCCESS (run 349); PA-08 SUCCESS (run 415); Frontend CI run 87 queued at last observation. Per Owner instruction, do not wait for Frontend CI; queued is not success.
- DEV-TASK-046/047/049 have been moved to In Review in their canonical Task records. DEV-TASK-043 remains the authorized read-only final review and has been re-baselined to this exact head.
- PR #55 remains unmerged. No merge, release, deployment or production/shared database operation was performed.


### DEV-TASK-050 remediation and exact-head refresh — 2026-12-10

- PR #55 remains OPEN / unmerged at exact HEAD `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`; GitHub mergeability is not acceptance or merge authorization.
- DEV-TASK-050 is Owner-authorized and In Progress. Its scope covers Project Member roster visibility, Product Feed, Product-only Activity Detail / Work Item Detail expansion, My Feed rows/counts/Mark All Read, and deleted-Project exclusion.
- PA-08 #424 exposed two regressions in the DEV-TASK-050 candidate: lowercase Product-key test data and a machine-write 403 ordering regression caused by running the new read-scope guard before the DEV-TASK-049 write guard. The first was corrected at `daa3dfa7`; the second at `ce4625ad` by adding a TrustedHuman preflight before read visibility checks on Project Member grant/revoke/owner-transfer.
- PA-08 #426 found one rustfmt-only difference in the Product-key fixture; corrected at `ac9bb36a`. PA-07 #360 succeeded on preceding logic head `ce4625ad` (unit + integration).
- Current exact-head validation on `ac9bb36a`: PA-07 #361 and PA-08 #427 are running. Frontend CI #99 remains queued and non-blocking per Owner instruction; it is not claimed as passed.
- Local substitute verification at `ac9bb36a` (reports dated 2026-12-10) later confirmed the remaining shard-1/4 failure root cause: the matrix fixture `status='active'` violated migration 0044's rebuilt `ck_product_status`; unblocking seeding also exposed an internally contradictory denied-principal side-effect assertion in the same test. Both were corrected test-only at `611964426b494ec9d560cc19372320f8df14d3ab`; local Windows + Linux-container matrix runs are 9/9 and the pm-api crate is 586/589 (only the three known e2e_flow environment failures). These are local verification results, not GitHub CI passes.
- After the `61196442` fix push, PA-07 run `48560397745`, PA-08 run `48560397750` and Frontend run `48560397807` were triggered on the new exact head. Results (same day): PA-07 SUCCESS; PA-08 SUCCESS on all 8 jobs including the previously failing `Linux full tests (shard 1/4)`; Frontend remains QUEUED and non-blocking. This supersedes the `ac9bb36a` validation bullet above, and DEV-TASK-043 is correspondingly re-baselined to `61196442` (read-only, no approval or merge).
- DEV-TASK-043 is re-baselined to `ac9bb36a` and remains an authorized read-only independent review. DEV-TASK-050 remains In Progress pending exact-head PA-08 and final independent review.
- No PR approval, merge, deployment, release, schema migration, credential change or production/shared database operation is authorized by this status update.


## Merge reconciliation — 2026-12-14

- GitHub PR metadata independently re-fetched: PR #55 is **CLOSED / MERGED**, merged at 2026-12-13 11:13:59 UTC by `luqizheng`; final PR head `9be9817075ac57f0dc27deaf0efbf8928d2175fb`; merge commit `44bd2be64838032f409708d817d80c7959c0ded3`; base at merge `20262a91111a89c6c7c2f8f6662885944a0fedfa`.
- The final review comment on PR #55 reports **PASS**, no unresolved P0/P1/P2, and seven P3 follow-ups. GitHub records that review as `COMMENTED` under the PR author's account; the comment text says the review was independent, but the GitHub identity alone does not establish separate reviewer provenance. DEV-TASK-043 records this limitation; its independent-review acceptance checkbox therefore remains pending until provenance/Owner acceptance is resolved.
- DEV-TASK-038 moves **In Progress → In Review** because implementation has merged and the deliverable is awaiting Task acceptance. No deployment, release, or production/shared-database operation is inferred or authorized by this reconciliation.
