# DEV-TASK-051 — F-1 Run Execution-Authorization Channel-Boundary Remediation

- Task ID: `DEV-TASK-051`
- Parent: DEV-TASK-044 (policy) / DEV-DECISION-005 (frozen design)
- Source finding: [DEV-TASK-043 Final Independent Review](DEV-TASK-043-pr55-independent-final-review.md) **F-1** (P1-class, pre-existing relative to base `1e85c77d`, not a PR #55 regression)
- Type: IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION
- Status: **Completed**
- Authorization: **Owner Authorized** — Owner directive 2026-12-10: freeze the CallerScope design (DEV-DECISION-005), register this remediation Task, implement F-1 per the frozen design including the F-2/F-3 items, push to PR #55, run local tests and GitHub CI, and request independent review
- Last Updated: `2026-12-11`
- Owner: AI-PM Owner / Project Control Session
- Execution Links: [ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55) (merged 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3`); finding baseline `611964426b494ec9d560cc19372320f8df14d3ab`; implementation commits `b92bf09d` (F-1 core) → `0eabfd4d` (F-1 family) → `b0e20767` (F-3) → `6f661485` (F-2); final implementation HEAD `6f6614853118ff3a4880804742595385aaf342d9`; independent review request: [DEV-REVIEW-016](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-request-2026-12-11.md); independent review result: **PASS** at HEAD `6f661485` — [DEV-REVIEW-016 result](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-result-2026-12-11.md) (independent review result; Owner Task acceptance recorded 2026-12-11; not PR approval or merge authorization)
- Result Directory: `result/DEV-TASK-051/` — create only when activated work produces durable evidence and the handoff explicitly authorizes that path
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-TASK-043 F-1/F-2/F-3; DEV-TASK-044 policy; DEV-DECISION-005
- Source baseline: `Idevance/ai-pm`, PR #55, branch `feat/team-wide-collaboration-greenfield`, exact HEAD `611964426b494ec9d560cc19372320f8df14d3ab` (verified 2026-12-10 via `gh pr view`; local clone clean at the same SHA)

## 1. Objective

Repair the P1 channel-blind write guard on run execution authorization and the same-family channel-blind `is_admin` surfaces confirmed by the full-chain sweep, so that machine/delegated credentials (`api_key`, `service`, unknown, legacy-unknown) can no longer inherit human role authority on protected operations. Also close the DEV-TASK-043 F-2 (vacuous `windows-mirror-lock` CI pass) and F-3 (`my_feed` SQL parameter interpolation) findings so PR #55's remaining CHANGES_REQUIRED conditions can be re-evaluated.

This Task repairs存量 (pre-existing) authorization enforcement. It does not redesign the authorization model — that is frozen by [DEV-DECISION-005](../decisions/DEV-DECISION-005-callerscope-authorization-freeze.md).

## 2. Scope — confirmed affected surfaces (sweep at `61196442`)

### F-1 core instance (confirmed by DEV-TASK-043 and re-verified by this Task)

- `apps/pm-api/src/pm_runs.rs:49-51,80-123` — `POST/DELETE /v1/pm/task-runs/{run_id}/execution-authorization` guarded only by `ensure_authorization_manager`, which accepts on `ctx.team_role == Some("owner")` (from `core.tenant_member.role`) or an explicit `core.project_member` owner row, with no `CallerScope`/`auth_mode` discrimination and no active-human verification. The service writes `delivery.task_run_execution_authorization` + audit with no channel check.
- `crates/pm-infrastructure/src/repo_runs.rs:29-56` — additional defect found during this Task's sweep: `run_authorization_ctx` binds only `run_id` and `tenant_id` (`$2`), leaving `_principal_id` unused, so `tm.principal_id = $2` compares the principal column to the tenant ID. The tenant-owner branch of the guard is currently vacuous; the fix must bind the principal correctly **and** gate the branch behind TrustedHuman, never relying on the bug for safety.
- `crates/pm-application/src/acp06_07.rs:154+` — `grant_execution_authorization` / `revoke_execution_authorization` accept no scope; per DEV-DECISION-005 layer constraints the service boundary must reject non-TrustedHuman callers itself, not rely on the Handler alone. Only REST callers are `pm_runs.rs` (verified by repository-wide search; `interaction_id` is passed `None` from REST).

### Same-family surfaces found by the full-chain sweep (must fix in this Task)

| Surface | Entry | Defect |
|---|---|---|
| System embedding config | `apps/pm-api/src/admin_config.rs:42` `require_system_admin` — GET/PUT `/v1/admin/embedding-config`, POST `/v1/admin/embedding-config/test` | Channel-blind `caller.is_admin`; machine token resolving to the tenant admin can read/write system embedding config and trigger the outbound test connection |
| Device credential & permission administration | `apps/pm-api/src/pm_devices.rs:218` `ensure_credential_manager` — issue credential / revoke credential / set permissions | Channel-blind `is_admin \|\| owner == caller`; the `is_admin` branch lets a machine token inherit tenant-admin device administration incl. credential issuance (V-05-1 protected surface). The device-owner branch is an explicit resource-scoped grant (device row bound to that principal) and stays valid for ExplicitGrant under DEV-DECISION-005 |
| Principal activation | `apps/pm-api/src/principals.rs:89` `update_handler` — PATCH `/v1/pm/principals/{principal_id}` | Channel-blind `caller.is_admin`; machine token of a tenant admin can activate/deactivate principals |
| Team LLM model catalog / authorizations / policies | `apps/pm-api/src/team_llm_catalog.rs:62` `require_admin` — 7 handlers on `/llm-model-*` routes | Channel-blind `guard_team + is_admin`; downstream catalog/authorization/policy services receive tenant only. Same family as `team_llm.rs`, which DEV-TASK-046 already gates at the service boundary |

### Sweep method and properly-gated families (no action)

Sweep performed 2026-12-10 at `61196442`: repository-wide search for `is_admin` consumption (12 handler files, all classified), authorization predicates comparing `role='owner'` / `team_role == Some("owner")` across `apps/pm-api`, `pm-application`, `pm-infrastructure`, plus handler review of the DEV-TASK-043 F-1 named candidates and their service chains. Classified as already channel-gated: `team_members` / `team_llm` / `team_onboarding` (DEV-TASK-046 service-layer TrustedHuman), `ai_roles` / `ai_team_policies` (DEV-TASK-049), `pm_writes::decide_handler` + review/consultation decision handlers (`require_human_decision_context`), `project_members` / `feeds` / `work_item` My-Feed family (DEV-TASK-049/050), `products` / `project_lifecycle` / `bootstrap` (DEV-TASK-046), task-run reads (`require_project_visible`). `files.rs` `is_admin` is a test fixture. The DEV-TASK-043 review-plan item "Full endpoint/call-site inventory" is completed for the channel-blind-write family by this sweep; any additional route discovered later is registered separately, not silently absorbed.

## 3. Non-goals

- No new Bot user type, bot lifecycle, bot membership or bot RBAC (frozen, DEV-DECISION-005).
- No change to the CallerScope model, `auth_mode` derivation, JWT channel claims, TrustedHuman/ExplicitGrant semantics, or any approved DEV-TASK-046/047/049/050 behavior.
- No new RBAC, no new authorization taxonomy, no schema migration.
- No redesign of the user system; no weakening of protected human decision channels.
- No PR approval/merge, deployment, release, production/shared database operation, or credential change.
- DEV-TASK-048 stays Proposed / Not Activated; independent review is requested per the Owner directive but the review Task's activation decision remains with the Owner.

## 4. F-2 and F-3 disposition (included; rationale recorded per Owner instruction)

### F-2 — `windows-mirror-lock` vacuous pass (P2, CI configuration drift)

- Verified at `61196442`: `.github/workflows/pa08-registry-portability.yml:44` runs `cargo test -p pm-infrastructure --lib active_mirror_lock_cannot_be_stolen_even_when_lockfile_mtime_is_stale --locked`; the symbol exists nowhere in the workspace (repository-wide grep: workflow only). Commit `9018b816` (2026-12-02, pre-PR-base) removed the entire worker git-mirror lock subsystem together with its test, so there is no test to restore — restoring it would resurrect deleted production code, which is out of scope.
- Disposition: keep the job id (check-name stability) and replace the vacuous filtered step with an unfiltered `cargo test -p pm-infrastructure --lib --locked` execution plus a non-empty result assertion (fail when zero tests ran). This makes the job execute real tests on Windows and makes an empty-match SUCCESS impossible. PA-08 green may thereafter be cited as "mirror-lock job executes real tests".
- Rationale for inclusion: it is a CI-evidence integrity defect called out by the final review; the fix is small and cannot dilute F-1.

### F-3 — `my_feed` SQL parameter interpolation (P2, injection-class risk)

- Verified at `61196442`: `crates/pm-application/src/work_item.rs` (`my_feed`, rows selector; same pattern in counts/mark-all-read selectors if present) interpolates client-controlled `actor_type` / `activity_type` / `project_id` / paging values directly into SQL text. Static analysis indicates a crafted `actor_type` can alter the statement; an apostrophe yields a 500.
- Disposition: parameterize all client-controlled values with bound placeholders across the shared feed selectors; reuse the existing feed test fixtures; add negative cases proving a quote/injection payload filters as a literal (no 500, no widened result set).
- Rationale for inclusion: it is a security-hygiene defect on a REST-reachable path inside this PR's review scope, bounded to one selector family, and required for a clean re-evaluation of PR #55; it does not change authorization semantics.

F-2/F-3 are capped: any discovered expansion (e.g. additional interpolated queries elsewhere) is registered as follow-up, not silently absorbed.

## 5. Test matrix (minimum)

Same-principal channel discrimination on every in-scope surface (integration tests via the existing `team_authority_matrix`-style token helpers; `interactive`, `api_key`, `service`, unknown-purpose, legacy-unknown):

| Principal | Channel | Expected |
|---|---|---|
| Tenant Owner | interactive | Allowed when TrustedHuman conditions hold (valid active human membership) |
| Tenant Owner | api_key | 403 on protected operations; no human Owner inheritance |
| Tenant Owner | service | 403; no inheritance |
| Tenant Owner | unknown | 403 (fail closed) |
| Ordinary active Team Member | interactive | Judged by resource authorization rules (unchanged) |
| Ordinary Team Member | api_key | ExplicitGrant only; no Team-wide authority |
| Ordinary Team Member | service | ExplicitGrant only |
| Invalid / deactivated member | any | Denied (middleware `require_active` for inactive principals; per-endpoint negative tests where reachable) |
| Cross-tenant user | any | 404 hidden-resource behavior preserved |

Additionally:

1. execution-authorization POST and DELETE positive (interactive tenant owner / project owner) and negative (machine channels) cases, with **zero side-effect assertions**: no `delivery.task_run_execution_authorization` rows, no audit rows, no state change on denial.
2. ACP-06/07 Application/Service layer: service functions reject ExplicitGrant scope directly (no Handler-only enforcement), with no-row/no-audit assertions.
3. `admin_config` management endpoints: interactive admin allowed; machine channels 403 with config unchanged.
4. `pm_devices` administration and credential issuance: tenant-admin machine token on another principal's device denied (hidden-resource semantics preserved); device-owner machine token on its own device allowed as an explicit resource grant; interactive admin allowed.
5. `principals` PATCH: interactive admin allowed; machine channels 403.
6. `team_llm_catalog` handlers: interactive Team Owner allowed; same principal via machine channels 403.
7. No bypass: denial enforced at the service boundary is proven not circumventable via alternate handler/service entries in scope; unauthorized requests produce no database write side effects.
8. DEV-TASK-050's passing behavior is retained: `team_authority_matrix` and the feed suites pass unmodified in their asserted semantics.
9. F-3 negative tests: injection-shaped and apostrophe-containing filter values behave as literals.

Tests must include real REST integration coverage, not unit tests only.

## 6. Deliverables

1. Source fix commits on the existing PR #55 feature branch (minimal diffs, no unrelated refactors).
2. Integration + service-layer regression tests per the matrix above.
3. F-2 workflow correction and F-3 parameterization with tests.
4. Local validation evidence and exact-head GitHub CI results (PA-07/PA-08 at minimum; Frontend remains non-blocking per Owner instruction).
5. Updated DEV-TASK-051 status/evidence, STATUS-BOARD and Task Register entries.
6. Independent review request submitted (review acceptance is a separate gate).

## 7. Acceptance criteria

- [x] Machine credentials cannot obtain execution-authorization grant/revoke on any channel; TrustedHuman path preserved for tenant owner and project owner. (Review criterion A: PASS — dual-layer enforcement, zero-side-effect denials, positives preserved)
- [x] `run_authorization_ctx` binds the principal correctly; the tenant-owner branch requires TrustedHuman. (Review criterion B: PASS — `$3` binding confirmed against `b92bf09d` diff)
- [x] All four same-family surfaces (`admin_config`, `pm_devices` admin/credential branch, `principals` PATCH, `team_llm_catalog`) enforce TrustedHuman before role authority, per the owner-branch classification above. (Review criterion C: PASS; device-owner explicit resource grant preserved and test-proven)
- [x] Service-layer enforcement exists for the execution-authorization write path (no Handler-only guard). (Review criterion A: required non-optional `CallerScope`, `Forbidden` before `pool.begin()`)
- [x] Full test matrix passes locally and on GitHub CI at the exact fix HEAD, including zero-side-effect assertions and cross-tenant 404 preservation. (Executor full regression 2026-12-11 + PA-07 `48588938491` / PA-08 `48588938695` exact-head SUCCESS + reviewer-targeted reruns, Review criteria G/H)
- [x] F-2: the mirror-lock job provably executes real tests; empty-match SUCCESS is impossible in its steps. (Review criterion F: PASS — unfiltered run + `[1-9][0-9]* passed` grep, CI log `8 passed`)
- [x] F-3: feed selectors are fully parameterized; injection-shaped filters behave as literals. (Review criterion E: PASS — `next_param` counter, bind order cannot desynchronize)
- [x] DEV-TASK-050 regression suites pass unchanged. (Review criterion G: `team_authority_matrix` / `human_decision_channel` byte-identical to `61196442`, 9/9 green)
- [x] Evidence linked to exact commits and CI runs; residual limitations explicit. (Review result §2/§3/§10; limitations recorded)

## 8. Dependencies and risks

- Dependencies: DEV-TASK-044 accepted policy; DEV-DECISION-005 frozen design; DEV-TASK-043 F-1/F-2/F-3 findings; PR #55 branch (implementation continues on it, no history rewrite).
- Risks / blockers: existing machine integrations may rely on the old channel-blind behavior of the swept surfaces — the ExplicitGrant contract already declares this loss intentional; device-owner ExplicitGrant semantics must be preserved to avoid breaking documented automation. PA-08's Windows job must be verified to pass the replacement unit-suite step (pure unit tests; no DB dependency expected — verify locally before push).

## 9. Authorization boundary

- Authorized actions (Owner directive 2026-12-10): record the design freeze (DEV-DECISION-005) and governance updates; register and execute this Task; implement F-1 per the frozen design including the same-family sweep results; include F-2/F-3 remediation; commit and push to the existing PR #55 feature branch; run local tests and GitHub CI; request independent review.
- Prohibited actions: merge/approve PR #55; modify the frozen CallerScope design; add Bot user types; large-scale user/RBAC refactoring; activate DEV-TASK-048; waive F-1; alter other Tasks' statuses or conclusions; rewrite PR #55 history; touch production/shared databases.
- Authorization source: Owner instruction to the Project Control Session, 2026-12-10 ("冻结 CallerScope 设计并启动 F-1 授权整改").
- Stop conditions: any need to change the frozen design, widen ExplicitGrant beyond explicit grants, introduce schema changes, or expand beyond the swept surfaces requires a separate Owner decision.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-10 | Coordinator | Verified remote state (dev-ai-om main `12f0bb1`; PR #55 OPEN @ `61196442`, MERGEABLE); loaded cognition/governance context; re-verified F-1 code paths and completed the same-family sweep; found the `run_authorization_ctx` principal-binding defect and the `principals`/`team_llm_catalog` family members | ai-pm `61196442` working tree; DEV-TASK-043 F-1 |
| 2026-12-10 | Coordinator | Recorded DEV-DECISION-005 design freeze on dev-ai-om main | dev-ai-om commit `387d5cc` |
| 2026-12-10 | Coordinator | Registered DEV-TASK-051 as In Progress / Owner Authorized; registered F-2/F-3 disposition and test matrix | this file; STATUS-BOARD / Task Register sync |
| 2026-12-11 | Executor | F-1 core implemented and pushed: TrustedHuman (`require_human_decision_context`) preflight + service-layer `CallerScope` enforcement with `Forbidden` fail-closed + `run_authorization_ctx` principal-binding fix (`$3`); service-level ExplicitGrant rejection test with zero-row/zero-audit assertions | ai-pm commits `b92bf09d7…`; suite `acp06_07` 6/6 |
| 2026-12-11 | Executor | Same-family gates implemented: `admin_config`, `pm_devices` (admin branch TrustedHuman; device-owner row kept as explicit resource grant), `principals` PATCH, `team_llm_catalog` `require_admin`; REST same-principal channel matrix added | ai-pm commit `0eabfd4d…`; `execution_authorization_channel` 6/6 |
| 2026-12-11 | Executor | F-3: `my_feed` filters/paging fully parameterized; injection/apostrophe literal-filter tests added | ai-pm commit `b0e20767…`; `work_item` 12/12 |
| 2026-12-11 | Executor | F-2: vacuous `windows-mirror-lock` filter replaced by unfiltered pm-infrastructure unit suite + non-zero-passed grep assertion | ai-pm commit `6f661485…`; local step replica 8/8 with grep match |
| 2026-12-11 | Executor | Local verification on dedicated test postgres (`aipm-teamwide-test-pg :16437`): targeted suites green (`execution_authorization_channel` 6/6, `acp06_07` 6/6 incl. new ExplicitGrant rejection, `work_item` 12/12 incl. F-3 literals, `execution_read` 4/4); full regression green except the 3 known pre-existing `e2e_flow` environment failures (GitLab `192.168.2.16:22` unreachable — identical to the `61196442` baseline; pm-api remainder, pm-application and pm-infrastructure all pass); changed-file rustfmt clean; clippy adds no warnings beyond pre-existing baseline | local run logs, this record |
| 2026-12-11 | Executor | Exact-head GitHub CI on implementation HEAD `6f6614853118ff3a4880804742595385aaf342d9`: **PA-07 run `48588938491` SUCCESS** (unit + integration); **PA-08 run `48588938695` SUCCESS on all 8 jobs** — the reworked `windows-mirror-lock` job log shows the new step executed `running 8 tests / test result: ok. 8 passed`, proving real Windows test execution (F-2 closure evidence); Frontend CI run `48588938533` pending/queued and non-blocking per Owner instruction | `gh run view` records at the exact head |
| 2026-12-11 | Coordinator | In Progress → **In Review**: deliverable submitted for independent review via [DEV-REVIEW-016](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-request-2026-12-11.md) request package; no PR approval/merge performed | DEV-REVIEW-016; PR #55 remains OPEN/unmerged |
| 2026-12-11 | Independent reviewer (dispatched session, not an implementation author) | Independent exact-HEAD review executed at `6f661485` per DEV-REVIEW-016: criteria A–I all **PASS**; no P1/P2 findings; 3 new P3 findings registered — R-F-1 (frontend run `48588938533` failed at install-stage pnpm registry timeout `192.168.2.12:14873` ETIMEDOUT, not the previously narrated "prism lint"; non-blocking status unchanged, diff range contains zero frontend files), R-F-2 (test-coverage nuances: handler-vs-service denial attribution, machine-channel 403-before-404 case, branch isolation), R-F-3 (DEV-DECISION-005 §2 wording vs retained legacy `aud`→interactive inference; pre-existing, out of range); reviewer re-ran 5 targeted suites green (`execution_authorization_channel` 6/6, `acp06_07` 6/6, `work_item` 12/12, `team_authority_matrix` 9/9, pm-infrastructure lib 8/8) and verified PA-07/PA-08 headSha match; review modified nothing and performed no PR lifecycle action | [DEV-REVIEW-016 result](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-result-2026-12-11.md) |

## 11. Status log

Append-only.

- 2026-12-10: Created as **In Progress / Owner Authorized** directly (activation and scope granted by the same Owner directive that froze the design; mirrors the DEV-TASK-050 registration pattern). No implementation committed yet at registration time.
- 2026-12-11: In Progress / Authorized → **In Review / Authorized**. Implementation, tests, F-2/F-3 remediation, local verification and exact-head GitHub CI completed (see execution table); deliverable submitted to independent review via DEV-REVIEW-016. Review outcome is a separate gate; a return to In Progress must record the findings.
- 2026-12-11: Independent review verdict recorded: **PASS** at exact HEAD `6f6614853118ff3a4880804742595385aaf342d9` ([DEV-REVIEW-016 result](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-result-2026-12-11.md)). Owner accepts DEV-TASK-051 based on the exact-head PASS and recorded acceptance evidence. P3 disposition: R-F-1 factual CI characterization correction is accepted in the review record; R-F-2 test-hardening nuances and R-F-3 DEV-DECISION-005 wording precision remain non-blocking follow-up candidates and are not absorbed into this Task. PR #55 merge re-evaluation remains a separate gate and is not authorized by this acceptance.

## 12. Completion / closure

**Completed — Owner accepted 2026-12-11.** Acceptance basis: all criteria 1–9 checked with exact-head evidence; DEV-REVIEW-016 PASS at `6f6614853118ff3a4880804742595385aaf342d9`; no P1/P2 review findings. R-F-1 is corrected in the review record; R-F-2/R-F-3 remain non-blocking follow-up candidates outside this Task. This closure accepts DEV-TASK-051 only and does not approve or authorize merge of PR #55.

- 2026-12-11: Owner acceptance: **In Review → Completed**. Accepted the implementation, validation and DEV-REVIEW-016 PASS at exact HEAD `6f6614853118ff3a4880804742595385aaf342d9`; accepted R-F-1 correction; retained R-F-2/R-F-3 as non-blocking follow-up candidates. PR #55 remains OPEN/unmerged and requires separate merge re-evaluation/authorization.


- 2026-12-14: PR #55 merge fact reconciled. The Task's own acceptance remains Completed / Owner Accepted (2026-12-11); this later merge changes only the linked PR lifecycle fact and does not expand DEV-TASK-051's scope or acceptance.
