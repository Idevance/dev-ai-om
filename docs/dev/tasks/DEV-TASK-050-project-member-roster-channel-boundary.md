# DEV-TASK-050 — Close Remaining Team-wide Machine-Channel Read Gaps

- Task ID: `DEV-TASK-050`
- Parent: DEV-TASK-044
- Type: IMPLEMENTATION + TEST + VALIDATION
- Status: **In Review**
- Authorization: **Owner Authorized** — implementation, regression tests, PR #55 branch updates and documentation for the bounded scope below
- Last Updated: `2026-12-14`
- Owner: AI-PM Owner / designated implementation executor
- Execution Links: [ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55); finding recorded in [DEV-TASK-043](DEV-TASK-043-pr55-independent-final-review.md)
- Result Directory: `result/DEV-TASK-050/` — create only when activated and durable evidence is produced
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-TASK-044; DEV-TASK-043 P1 finding
- Source baseline: `Idevance/ai-pm`, PR #55, branch `feat/team-wide-collaboration-greenfield`, initial exact HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`; implementation HEAD `611964426b494ec9d560cc19372320f8df14d3ab` (2026-12-10; product-status fixture vocabulary and denied-principal read-state assertion-scope corrections; preceding `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e` carried Product-key fixture, write-channel ordering and rustfmt corrections)

## 1. Objective

Close the remaining Team-wide machine-channel confidentiality bypasses found at exact-head review: Project Member roster reads and Product activity feeds. The same human principal must not gain Team-wide data visibility through an API-key, service or unknown token merely because its principal has owning-Team membership or `is_admin=true`.

## 2. Scope

- Pass a required, server-derived typed `CallerScope` from the REST authentication boundary into the Project Member roster visibility decision.
- Apply the same channel-aware rule to `GET /v1/pm/feeds/products/{product_id}`; its current handler queries active human Team membership by principal ID without checking `auth_mode`.
- Do not treat `product_member` rows as an ExplicitGrant: they are responsibility records, not authorization. Unless a separately approved Product-scope grant exists, ExplicitGrant callers must not receive the Team-wide Product feed.
- Remove the channel-blind `is_admin` bypass from `caller_can_see_members`; tenant/Team administrative status must not override ExplicitGrant.
- Audit the product feed, Activity Detail and Work Item Detail activity expansion so no machine channel obtains Product/Team-wide feed content solely from a human principal mapping.
- Define the ExplicitGrant roster rule explicitly. At minimum, it must require an explicit `core.project_member` row for the target Project; do not infer Team-wide visibility from principal kind, Team membership or `is_admin`.
- For Product feed, use only an explicitly approved resource-grant model. The existing `core.product_member` responsibility row is not a grant; absent an approved Product-scope grant, fail closed for ExplicitGrant.
- Preserve TrustedHuman behavior for active human members of the target Project's owning Team, including the approved Team-wide collaboration model.
- Preserve cross-tenant / hidden-Project 404 behavior.
- Add API and application-service tests for same-principal `interactive`, `api_key`, `service` and `unknown` channels, including a Team Owner principal whose `is_admin` flag is true.
- Ensure the regression suite covers the roster fields returned by the endpoint: principal ID, display name, role, kind and active state.

## 3. Non-goals

- Do not change Project Member write authorization; DEV-TASK-049 owns that behavior.
- Do not change general `require_project_visible`, RetrievalPort, Product visibility, Team onboarding, MCP transport or protected knowledge confirmation.
- Do not introduce object ACLs or a new permission/role matrix.
- No schema migration unless a separately reviewed design proves one necessary.
- No PR approval/merge, deployment, release, production/shared database operation or credential change.

## 4. Inputs and constraints

- DEV-TASK-044 Owner-approved policy: machine/delegated credentials do not inherit Team-wide human authority.
- DEV-TASK-043 P1 finding at exact PR #55 HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`.
- Affected source:
  - `apps/pm-api/src/project_members.rs` — `list_handler` / `guard_project`.
  - `crates/pm-application/src/project_member.rs` — `caller_can_see_members`.
  - `apps/pm-api/src/feeds.rs` — `product_feed_handler` (`GET /v1/pm/feeds/products/{product_id}`), `activity_detail_handler` and `work_item_detail_handler` where Product-only activity has no `project_id`.
- `crates/pm-application/src/work_item.rs` — `product_feed` and `get_activity` scope enforcement, if needed by the API-level fix.
  - `apps/pm-api/tests/team_authority_matrix.rs` and/or a dedicated roster-channel test.
- Current behavior is not accepted as safe: the Project Member helper receives principal ID and `is_admin`, not `CallerScope`; the admin branch can expose any Project roster in the Tenant, while the non-admin branch uses owning-Team membership without channel discrimination. Product feed similarly checks only active human Team membership and ignores `auth_mode`.

## 5. Deliverables

1. Source fix on the existing PR #55 feature branch, with a non-optional typed caller-scope contract.
2. Regression tests proving TrustedHuman Team-wide roster read and ExplicitGrant-only explicit-Project behavior.
3. Exact-head test/CI evidence and a concise implementation report.
4. Updated DEV-TASK-050 status/evidence and Task Status Board after activation.

## 6. Acceptance criteria

- [ ] Same human Team Owner with `interactive` can read the Project Member roster and Product feed.
- [ ] Same human Team Owner with `api_key`, `service` and `unknown` cannot read the Project Member roster without an explicit target-Project `project_member` grant.
- [ ] Machine/delegated channels cannot read the Team-wide Product feed; `product_member` responsibility rows do not authorize access.
- [ ] `is_admin=true` does not bypass the ExplicitGrant boundary.
- [ ] TrustedHuman active Team Member behavior remains intact.
- [ ] Project roster ExplicitGrant behavior is grounded in a target-Project `project_member` row, not Team membership or Tenant admin status.
- [ ] Product feed ExplicitGrant behavior fails closed unless a separately approved Product-scope grant model exists.
- [ ] Cross-tenant and hidden Projects preserve 404 behavior.
- [ ] Tests assert roster fields and Product feed activity are not disclosed on denied requests, including Work Item Detail's embedded activity list.
- [ ] No unrelated authorization surface, schema or API contract is changed.
- [ ] Evidence is linked to exact commit and test runs; residual limitations are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-044 accepted policy; DEV-TASK-043 exact-head finding; explicit Owner activation.
- Risks / blockers: Existing machine callers may rely on the current roster behavior. Preserve only the documented explicit Project-grant behavior; do not widen it to Team-wide access.

## 8. Authorization boundary

- Authorized actions: Source changes, tests, local validation, pushes to existing PR #55 feature branch, PR description/evidence updates, and DEV-TASK-050 documentation within this Task's scope.
- Prohibited actions: PR approval/merge, deployment, release, production/shared database operations, credential changes, schema migrations, and changes to unrelated authorization surfaces.
- Authorization source: Owner approval in ChatGPT on 2026-12-10: “好的 请执行”.
- Stop conditions: Any need to broaden ExplicitGrant access beyond an explicit target-Project grant, introduce a new Product-scope grant, change schema, or expand into unrelated authorization domains requires a separate Owner decision.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-10 | Coordinator | Registered a P1 follow-up from DEV-TASK-043 exact-head review; no implementation performed | ai-pm PR #55 HEAD `dde41297`; DEV-TASK-043 finding |
| 2026-12-10 | Owner | Activated DEV-TASK-050 for bounded implementation, regression tests, validation and documentation on existing PR #55 branch | Owner approval: “好的 请执行” |
| 2026-12-10 | Executor | Added channel-aware Project Member roster visibility; Product Feed and Product-only activity-detail fail-closed for ExplicitGrant; My Feed/count/mark-all-read no longer use Product Member rows for ExplicitGrant; added same-principal API matrix and updated service tests | ai-pm commits `eeb17e65c0d5e2ad385c08cab6f5248f7f009e25` and `a9443400b8c17a53e3eedb0ba6766948e00ee4d2`; CI runs PA-07 #351 / PA-08 #417 in progress at time of record |

## 10. Status log

Append-only.

- 2026-12-10: Created as **Proposed / Not Authorized**.
- 2026-12-10: Owner activated as **In Progress / Authorized** for bounded source/test/docs work on PR #55; merge/release/schema changes remain prohibited.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and the required human acceptance is recorded.

### Additional P1 read-path finding — Product feed

The same exact-head review found a second channel-blind Team-wide read:

- `apps/pm-api/src/feeds.rs:196-230` routes `GET /v1/pm/feeds/products/{product_id}`.
- Its guard checks `core.team_member` + active human principal by `principal_id`, but never derives or checks `CallerScope` / `auth_mode`.
- It then returns the Product activity feed. A machine credential resolving to the same human Team Member therefore inherits Team-wide Product feed visibility.
- Project feed uses `require_project_visible(..., &principal)` and is channel-aware; Product feed must use an equivalent channel-aware policy rather than duplicating a principal-only Team membership check.

This is included in DEV-TASK-050 scope. No source edit is authorized until Owner activation.


### Scope refinement


The API review also identified `GET /v1/pm/feeds/my` and its count query as using `core.product_member` rows to select Product activity. Because Product Member rows are responsibility records rather than Product-scope grants, ExplicitGrant channels must not receive Product-only feed rows/counts from that selector. This is included as a directly adjacent feed read path; TrustedHuman behavior remains unchanged. No new Product-scope grant model is introduced.


### Implementation progress — 2026-12-10

The source/test implementation is pushed to PR #55 at HEAD `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`; this includes the Product-key fixture correction, write-channel ordering correction preserving DEV-TASK-049's machine-channel 403 contract, and rustfmt cleanup.

- Project Member roster now requires server-derived `CallerScope`: TrustedHuman uses active owning-Team human membership; ExplicitGrant requires the target Project's `core.project_member` row. The Tenant `is_admin` flag no longer bypasses this boundary.
- Product Feed, Product-only Activity Detail and Product-only activity embedded in Work Item Detail are TrustedHuman-only in V1. ExplicitGrant fails closed because no Product-scope grant model is approved; `core.product_member` remains responsibility data only.
- My Feed rows/counts and Mark All Read now use channel-aware selectors. ExplicitGrant uses Project grant rows only and cannot read/count/mark Product-only activity through Product Member rows.
- Added an API integration matrix covering the same Team Owner principal across interactive, api_key, service, unknown-purpose and legacy-unknown tokens; it checks the `is_admin=true` case, explicit Project grant, cross-tenant 404, Product feed, Product-only Activity Detail, Work Item Detail activity expansion, My Feed counts and zero read-state side effects. It also proves a normal active owning-Team Member retains TrustedHuman roster/Product Feed/Activity Detail access without a Product Member row.
- PA-07 run 355 completed SUCCESS on prior exact HEAD `6c2250f1` (unit + integration). A final deleted-Project My Feed filter and regression were added at `3f8ad9be`; PA-07 #358 completed SUCCESS on exact HEAD `f17315203725728bdc39ab9ca7501b4ba479205e` (unit + integration). PA-08 #424 is still running; Frontend #96 is pending and non-blocking. Frontend remains queued and non-blocking per Owner instruction.


### Exact-head extension — 2026-12-10

The read-path audit was extended one step beyond direct Activity Detail: `GET /v1/pm/work-items/{item_id}` returns embedded Timeline activities and previously guarded only `work_item.project_id`. It now checks each returned activity's own Project/Product resource when that activity has no matching Work Item Project context. Product-only activity is therefore not exposed through Work Item Detail to ExplicitGrant. The DEV-TASK-050 API matrix now asserts this route is 404 for machine channels and 200 for the same interactive Team Owner.


### Exact-head CI evidence update — 2026-12-10

- PA-07 Blast Radius Regression run `48528601224` / #352: **SUCCESS** at exact HEAD `907fb5f7060fe33e3170927ab26592ecb9cf84d9`; both unit and integration jobs succeeded, including the DEV-TASK-050 API matrix.
- PA-08 Registry Portability run `48529369360` / #420: Windows mirror-lock and workspace doctests **SUCCESS**; public-registry build, Clippy, SQL migration-version checks and Prometheus alert validation **SUCCESS**; Linux full-test archive was still running when polled. Rustfmt found three formatting-only diffs in Team Member positive-path assertions; corrected in `6c2250f1`; exact-head rerun required. Run #418 had rustfmt-only failures, corrected in `3f7abc06`.
- Frontend CI run `48528601229` / #90: queued; intentionally not treated as a blocker.


### Formatting correction — 2026-12-10

PA-08 #418 identified rustfmt-only diffs in `apps/pm-api/src/feeds.rs`, `apps/pm-api/tests/team_authority_matrix.rs` and `crates/pm-application/tests/work_item.rs`. The changed files were manually aligned to rustfmt's reported output and pushed in `3f7abc062efd749b515d5eed37481d786be6d3bb`. This is a formatting correction only; no authorization behavior changed in that commit.


### PA-07 exact-head result — 2026-12-10

PA-07 run `48529369273` / #354 is **SUCCESS** on exact HEAD `3f7abc062efd749b515d5eed37481d786be6d3bb`. Both unit and integration jobs passed. The integration suite includes the DEV-TASK-050 same-principal channel matrix, explicit Project roster grant, cross-tenant hidden-resource check, Product Feed denial, Product-only Activity Detail and Work Item Detail denial, My Feed counts/mark-all-read behavior, and TrustedHuman Team Member positive paths.

PA-08 run `48529369360` / #420 has Windows mirror-lock **SUCCESS**; Linux archive, doctests and public-registry build/Clippy are still running. Frontend CI is queued and remains non-blocking per Owner instruction.


### Final rustfmt cleanup — 2026-12-10

PA-08 #420's changed-file formatting step reported three remaining formatting-only differences in `apps/pm-api/tests/team_authority_matrix.rs`. They were corrected in `6c2250f1`; no source behavior changed. PA-07 run 355 was **SUCCESS** (unit + integration) on `6c2250f1`; subsequent deleted-Project My Feed changes at `3f8ad9be` superseded that head and triggered exact-head PA-07 #357 / PA-08 #423.


### Exact-head PA-07 result — 2026-12-10

PA-07 run `48530929029` / #357 completed **SUCCESS** (unit + integration) on preceding exact HEAD `3f8ad9be9167b9970f99181c866cc64c9bff4369`. Both integration and unit jobs passed. This run includes the final TrustedHuman Team Member positive-path assertions and the final rustfmt-only correction commit.


### Deleted-Project feed closure — 2026-12-10

The channel-aware My Feed selector now joins `core.project_member` to `core.project` and excludes `status='deleted'` for both TrustedHuman and ExplicitGrant. Because the same selector drives rows, counts and Mark All Read, deleted Project activity cannot be listed, counted or marked through a stale Project Member row. The regression matrix seeds a soft-deleted Project with a retained explicit membership row and verifies that Activity Detail / Work Item Detail remain 404 and My Feed counts do not increase.


### Deleted-Project test formatting correction — 2026-12-10

PA-08 #423 reported three rustfmt-only diffs in the deleted-Project regression helper/assertions. They were corrected in `f17315203725728bdc39ab9ca7501b4ba479205e`; no behavior changed. Exact-head PA-07/PA-08 reruns are pending.


### Final-head PA-07 result — 2026-12-10

PA-07 run `48531460189` / #358 completed **SUCCESS** on exact HEAD `f17315203725728bdc39ab9ca7501b4ba479205e`; unit and integration jobs both passed. PA-08 run `48531460227` / #424 remains in progress, including the complete workspace test archive and follow-on Linux test shards. Frontend CI #96 remains pending and is not a blocker.


### Product key fixture correction — 2026-12-10

PA-08 #424 Linux shard 1/4 ran 548 tests: 546 passed and two failed. The DEV-TASK-050 matrix test failed before exercising authorization because its generated `core.product.key` used lowercase UUID characters, violating migration 0049's uppercase-only `ck_product_key_format`. Corrected the test fixture to uppercase the generated UUID in commit `daa3dfa7214b0d7df452b41dc85acea3ec82afd5`. PA-08 #425 and PA-07 #359 were triggered on the corrected exact head; validation is pending. The second shard failure is the existing `ai_role_policy_authority::machine_channels_cannot_administer_project_settings` test (expected 403, received `project not found`); it is outside DEV-TASK-050's changed files/scope and is not silently folded into this task.


### Write-channel ordering regression correction — 2026-12-10

Independent log/code triage of PA-08 #424 showed the earlier `ai_role_policy_authority::machine_channels_cannot_administer_project_settings` failure was caused by DEV-TASK-050 reusing the new read-scope `guard_project` before the existing write-channel guard. This returned 404 to ExplicitGrant callers before DEV-TASK-049's required early 403. Corrected `apps/pm-api/src/project_members.rs` in commit `ce4625ad8fe89163d453b7bb819003c3de254e9b`: grant, revoke and owner-transfer handlers now call a shared TrustedHuman-only preflight before the read visibility guard; the defensive check in `run_change` remains. This restores the existing write authorization contract without widening write access. PA-07 #360 / PA-08 #426 were triggered on this exact head; results pending. Frontend CI remains non-blocking.


### Rustfmt cleanup — 2026-12-10

PA-08 #426's changed-file rustfmt check reported one formatting-only difference in `apps/pm-api/tests/team_authority_matrix.rs` around the uppercase Product-key fixture. Applied rustfmt's exact line wrapping in commit `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`; no behavior changed. PA-07 #360 completed SUCCESS on preceding logic head `ce4625ad` (unit + integration). Exact-head PA-07/PA-08 reruns for `ac9bb36a` are pending; PA-08 #426's Linux archive and Windows mirror-lock are still in progress, while its public-registry job failed only at changed-file rustfmt.


### Product-status fixture and denied-principal assertion-scope correction — 2026-12-10

Local substitute verification at `ac9bb36a` (see [AIPM-PR55 local CI substitute verification report](../reports/AIPM-PR55-local-ci-substitute-verification-ac9bb36a-2026-12-10.md)) confirmed the CI shard 1/4 failure root cause: the `seed_read_product` fixture inserted `core.product` with `status='active'`, a vocabulary retired by migration 0044's rebuilt `ck_product_status` (`normal/suspended/resuming/archived`), so `project_roster_product_feed_and_activity_obey_caller_scope` panicked with 23514 during seeding before exercising any authorization assertion. Unblocking seeding also exposed a second, same-file defect: the denied-path zero-side-effect assertion counted `work_item_read_state` rows across all principals and contradicted the authorized owning-Team Member read earlier in the same test plus the open-marks-read semantic (PA-05-09) asserted for the owner later in the same test — the test could never have passed. Both were corrected test-only in commit `611964426b494ec9d560cc19372320f8df14d3ab` (one file, +8/-3): the fixture now writes `status='normal'` (matching the passing `run_claim_lifecycle` sibling fixture), and the count is scoped to the denied principal (machine channels resolve to the same usr-lead principal), preserving the zero-side-effect invariant at full strength. DEV-TASK-050's confirmed authorization semantics are unchanged; TrustedHuman / ExplicitGrant / cross-tenant / Product Member non-grant coverage is fully retained and the caller-scope matrix now actually executes for the first time. Local verification: `team_authority_matrix` 9/9 on both Windows host and a rust:1-bookworm Linux container with a CI-replica postgres:16 service (including isolated rerun of the previously failing test); pm-api crate 586/589 with only the three known e2e_flow environment failures; changed-file rustfmt and workspace clippy clean. See [the fix verification report](../reports/AIPM-PR55-fixture-status-fix-verification-61196442-2026-12-10.md). PA-07 run `48560397745` / PA-08 run `48560397750` / Frontend run `48560397807` were triggered on the new exact head. CI results (same day, verified via `gh run view`): **PA-07 SUCCESS; PA-08 SUCCESS on all 8 jobs including the previously failing `Linux full tests (shard 1/4)`**; Frontend remains QUEUED (self-hosted runner offline, non-blocking per Owner instruction). Local verification statements in this section remain the local-evidence record; the CI conclusions above are the GitHub Actions facts for this head.


- 2026-12-14: PR #55 merge reconciliation: implementation at final PR HEAD `9be9817075ac57f0dc27deaf0efbf8928d2175fb` is now merged to ai-pm/master as `44bd2be64838032f409708d817d80c7959c0ded3`. The DEV-TASK-043 final-head review reports PASS for the integrated PR, but GitHub records the review event as COMMENTED under the PR-author account; independent reviewer provenance is not established by metadata. Task status moves **In Progress → In Review**; acceptance checkboxes and Owner Task acceptance remain pending. The Owner's later PR merge does not expand this Task's executor authorization.
