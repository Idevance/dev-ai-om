# DEV-TASK-046 / 047 / 049 — Team Authority Remediation Execution Report (2026-12-10)

- Status: **Delivered / submitted for independent review** — implementation complete; independent review (DEV-TASK-048) and Owner acceptance remain separate gates
- Execution baseline: ai-pm PR #55 verified OPEN / unmerged / MERGEABLE at `413d2fffcf568a8e51d43f077c7b198f08b134cc`, clean workspace, before the first edit (baseline re-check performed 2026-12-10 as required)
- Delivery branch: `feat/team-wide-collaboration-greenfield` (the PR #55 delivery entry was reused as instructed; no PR history rewritten)
- Commits (in execution order):
  - DEV-TASK-046: `e8cf431badbeafc464eca886e7c0fc3cc245043d`
  - DEV-TASK-047: `2b2af6dd26d2fd24040dd4b49771438e4ba2653a`
  - DEV-TASK-049: `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580` (= PR #55 head at report time)
- Cognition loading: `docs/cognition/README.md` + `docs/cognition/loading-policy.md` loaded; KB / PC / ProjC domain indexes loaded; Team-wide access governance docs (`IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md`, `IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08.md`, `PROJECT-TEAM-OWNERSHIP-MODEL-V1.md` references) and DEV-TASK-044/045 Owner-approved designs consulted. Authoritative task files read at dev-ai-om main `e07de55` (2026-12-10).

## Overall Result: PASS (implementation complete; review/acceptance pending)

- DEV-TASK-046: **Completed** (implementation + narrow tests; In Review)
- DEV-TASK-047: **Completed** (regression matrix executed; In Review)
- DEV-TASK-049: **Completed** (fix + positive/negative/multi-team-fixture tests; In Review)
- DEV-TASK-048: **Not Activated — not executed** (per authorization boundary)
- PR #55: OPEN, unmerged; head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`; no approval/merge performed

---

## 1. DEV-TASK-046 — implementation scope and call-site coverage

### Transitive call-site inventory (pre-edit gate, completed before first source edit)

Production callers verified by repository-wide search at `413d2fff…` — every in-scope service function has exactly the following callers; no omitted REST route was discovered beyond the DEV-TASK-044 inventory:

| Service function family | Production callers | Other callers (fixtures) |
|---|---|---|
| `product::*` (14 public functions) | `apps/pm-api/src/products.rs` only | `team_project_ownership.rs`, `task_traceability.rs` (direct-service fixtures, adapted) |
| `bootstrap_project_owned` / `bootstrap_project_for_customer_owned` | `apps/pm-api/src/pm_lists.rs::create_project_handler` only | `team_project_ownership.rs` fixtures |
| `authz::is_project_team_owner` | `apps/pm-api/src/project_lifecycle.rs` (close/reopen/delete) | `project_archive.rs` (assertion helper, adapted) |
| `team_onboarding::*` (11 functions) | `apps/pm-api/src/team_onboarding.rs` handlers only | — |
| `team_llm::*` team-provider functions (7) | `apps/pm-api/src/team_llm.rs` handlers only | — |
| `MemberRepo::apply_change` | `apps/pm-api/src/team_members.rs::run_change` | — |

Routes found during re-search but assigned to DEV-TASK-049 per the cross-task boundary: `ai_roles.rs`, `ai_team_policies.rs`, `team_llm.rs::project_policy_*`, `project_members.rs` (Project administration). Out-of-scope domains untouched: MCP/CPK transport, protected-knowledge confirmation, Tenant administration, unrelated Task APIs.

### Implementation shape

- Non-optional typed `CallerScope` parameter added to every in-scope service method (compile-enforced; no `Option`, no default, no inference from principal kind/ID). Derived once at the REST boundary from server-authenticated `AuthedPrincipal.auth_mode` via `CallerScope::from_auth_mode`; no client-supplied scope path exists (body/query/header are never consulted).
- Denial ordering: resource/tenant resolution (404 for hidden) → channel denial → role checks — rejections occur before any mutation, relationship write, or audit row; rule-rejection paths roll the whole transaction back.
- Error-contract mapping: product `trusted_human_required` → 403; `TeamLlmError::Forbidden` (new variant) → 403; `BootstrapError::ExplicitGrantDenied` (new variant) → 403; `MemberRepo` `TRUSTED_HUMAN_REQUIRED` → 403; team onboarding `Forbidden` → 403; reads and Project lifecycle keep the existing hidden-resource 404 semantics (`is_project_team_owner` returns false for ExplicitGrant).
- Preserved by design: active-human + owning-Team membership + Team Owner / Product Owner role checks (scope does not replace roles); Product Owner's narrow TrustedHuman-only administration; `project_products_handler` Project-scoped ExplicitGrant reference behavior (upgraded from `trusted_human: bool` to typed `CallerScope` with identical semantics); identity-bound invitation **accept** now TrustedHuman-only while token-only **previews** remain unchanged (not identity-bound); CPK `client_credential` remains MCP-only and untouched.

### Files changed (commit `e8cf431b…`, 18 files, +983/−70)

`apps/pm-api/src/`: `team_llm_guard.rs` (+`caller_scope` helper), `team_onboarding.rs`, `team_members.rs`, `team_llm.rs`, `products.rs`, `pm_lists.rs`, `project_lifecycle.rs`; `apps/pm-api/tests/`: new `team_authority_channels.rs` (3), adapted `team_project_ownership.rs`, `project_archive.rs`; `crates/pm-application/src/`: `authz.rs`, `product.rs`, `bootstrap.rs`, `team_onboarding.rs`, `team_llm.rs`, `repo/team_members.rs` (trait); `crates/pm-infrastructure/src/repo_team_members.rs` (impl); `crates/pm-application/tests/task_traceability.rs` (fixture adaptation).

### Narrow tests and results (at `e8cf431b…`, local dedicated test Postgres `aipm-teamwide-test-pg:16437`)

`team_authority_channels.rs` (3 tests): Team creation claim (interactive 201 + activation; machine channels 403 with zero team rows and zero principal activation), Product creation (interactive 201; machine 403; zero product/member row delta), Project creation (interactive 201; machine 403; zero project row delta). Plus existing-suite regression: `human_decision_channel` 7, `team_project_ownership` 10, `team_members` 12, `team_onboarding` 16, `onboarding` 8, `team_llm` 11, `product_domain` 12, `project_archive` 8, `project_members` 15, `pm_lists` 10, `security_p0_regression` 5, `security_r4_regression` 5, `task_traceability` 2 — **124 passed / 0 failed**.

## 2. DEV-TASK-047 — executed test matrix and results

### REST matrix (`apps/pm-api/tests/team_authority_matrix.rs`, 8 tests; commit `2b2af6dd…`)

Actor model: same human principal (usr-lead, Team Owner) + second Member principal; channels `interactive` / `api_key` / `service` / `unknown-purpose` / `legacy-unknown` (signed-JWT channel construction identical to `human_decision_channel.rs`). Executed combinations per family:

| Operation family | interactive | machine channels (api_key/service/unknown/legacy) | Zero-side-effect assertions |
|---|---|---|---|
| Team profile read | Member 200 | 404 (hidden) | — |
| Team PATCH / invitation create / member add / roster read | Owner/Member pass (200/201) | 403 | name unchanged; 1 invitation; membership count; audit count unchanged |
| Invitation + link acceptance | (path covered by `onboarding` suite) | 403 (channel gate precedes token resolution) | membership count unchanged |
| Team LLM provider create/credential/status | Owner 201 | 403 | zero provider delta; machine list = empty catalogue, interactive = 1 row |
| Product reads list/profile/roster/links/tasks | Member 200 | 404 | — |
| Product member admin add/remove/appoint/demote + lifecycle abandon | Owner add 200; suspend 200 | 403 | member count; status `normal`; audit count unchanged |
| Product↔Project link create/end/list | create 201; end 200 | 403/403/404 | link not withdrawn by machine end |
| Project creation (046 narrow file) | 201 | 403 | zero project rows |
| Project close/reopen/delete | close 200 → reopen 200 | 404 (existing contract) | status stays `planning`; cross-tenant project 404 |
| Cross-tenant team / project | 404 | 404 | — |

Not constructed as REST cases: CPK `client_credential` (MCP-only). No full-Cartesian claim is made; the table above is the executed set. Channel coverage of Project AI Role / execution-policy / project-policy administration is delivered with DEV-TASK-049's tests (dependency on the manager-semantics fix), recorded in the DEV-TASK-047 task file.

### Application-service and repository suites

- `crates/pm-application/tests/team_authority_scope.rs` (6): create_team / team_profile / invitation administration / product surface (reads NotFound, writes Forbidden, member ops rule-rejected `trusted_human_required`) / project-scoped product reference behavior / owned bootstrap `ExplicitGrantDenied` + `is_project_team_owner` false-for-ExplicitGrant.
- `crates/pm-infrastructure/tests/member_repo_channel_scope.rs` (2): `apply_change` rejects ExplicitGrant with `TRUSTED_HUMAN_REQUIRED` before any lock/write/audit (plan closure must not run); TrustedHuman Owner add path unchanged.

### Results

At `2b2af6dd…`: pm-api affected suites 130/130; service+repo 10/10. Combined after `dde41297…`: pm-api 154/154, service+repo 12/12, workspace lib unit tests 333/333. All runs executed locally against the dedicated test container `aipm-teamwide-test-pg` (`DATABASE_URL=postgres://…:16437/postgres`); no shared or production database was touched.

## 3. DEV-TASK-049 — Project Manager authority change and tests

### Authorization change

- `is_project_manager` / transaction-local `is_manager` (`pm-application::project_member`): manager resolution now joins the **target Project's owning Team** (`core.project.team_id` → `core.team_member` role='owner', human, active). Removed: (a) the Project Member Owner role fallback (`ProjectMemberRole::is_manager()` no longer an authorization source), (b) the Tenant-wide any-Team Owner lookup (`WHERE t.tenant_id = $1`) that would promote another Team's Owner under multi-Team tenancy. V1 one-Team-per-Tenant remains documented as an onboarding invariant (`team_onboarding::create_team`); the helper no longer silently depends on it.
- `principal.is_admin` bypass removed from `ai_roles::guard_role_manager` and `ai_team_policies::guard_policy_manager`; TrustedHuman channel gates added to those two guards, `team_llm::guard_project_manager`, and `project_members.rs` write endpoints (grant/revoke/owner-transfer) per the DEV-TASK-044 channel boundary. Order everywhere: project-tenant 404 → channel 403 → manager 403. Read guards (project member roster visibility, catalog reads) untouched.
- Not changed: Product Owner authority (DEV-TASK-044), responsibility records, ordinary membership assignment/reporting, schema (no migration).

### Tests (`ai_role_policy_authority.rs` 5 + `project_manager_scope.rs` 2)

- Owning-Team Owner **without any project_member row** administers AI Role enable / execution policy / AI model policy / member grant (no 403).
- Project Member Owner responsibility row alone (Team Member) → 403 on all four write families + revoke/owner-transfer denied, responsibility row untouched, zero member-row delta.
- Machine channels (api_key/service/unknown) as Team Owner → 403 on all write families.
- Plain Project Member: catalog read 200 (non-administrative behavior preserved), writes 403.
- Multi-Team same-Tenant helper scoping (controlled two-team SQL fixture, explicitly NOT a production multi-Team onboarding claim): Team A owner ✗ / Team B owner ✓ on Team B's project; responsibility-row holder cannot grant members while Team B owner can.
- 8 existing test cases that relied on the removed fallbacks were re-anchored to owning-Team Owner fixtures (`ai_roles`, `ai_team_policies` seed team role now follows the actor role; `team_llm`/`team_llm_catalog` projects anchored to the owner's claimed Team instead of the fixture Team). These are semantic fixture corrections, not coverage loss — the removed fallback behavior is now covered as the negative case.

## 4. Shared-helper conflict handling across the three tasks

- Execution was strictly sequential 046 → 047 → 049 on one branch; no parallel writes.
- 046 owned the shared `CallerScope` plumbing (`authz::CallerScope`, `team_llm_guard::caller_scope`, service signatures). 047 only consumed the boundaries (test-only commit). 049 intentionally avoided re-touching 046's helper set: `team_llm.rs` was the only overlapping file, edited by 049 after 047 landed, confined to `guard_project_manager` (the Project-administration guard that 046 had explicitly excluded). No revert, no rework, no conflict occurred; each commit compiles and its suites pass standalone.

## 5. Paths still not covered (for independent review attention)

- MCP-exposed equivalents of the Team-wide operations remain out of scope (DEV-TASK-044/046 boundary); only REST was remediated and tested.
- CPK `client_credential` REST denial is enforced by `require_bearer` (pre-existing `/mcp` restriction) and was not regression-tested here (per instruction not to construct REST CPK cases).
- `project_members.rs` **read** visibility still passes `caller.is_admin` to `caller_can_see_members` (tenant-admin read branch). This is a read-visibility path, not an administration grant; it retains pre-049 behavior and is flagged for the independent review to confirm it stays out of theadministration boundary.
- `project_member` grant/revoke ordering quirk (pre-existing): `apply_member_change` validates target principal existence/agent-kind before the manager check, so unauthorized callers with a non-existent target see 404 rather than 403 (both are rejections; no side effects).
- Revocation/concurrency race semantics (DEV-TASK-044 required-investigation item 8) remain explicitly out of scope for this remediation round.
- The multi-Team helper-scoping proof uses a controlled SQL fixture; production multi-Team onboarding remains unsupported (V1 invariant).

## 6. CI status

- Local validation (all commits): workspace `cargo check --all-targets` clean; `cargo fmt` applied to changed crates (an unrelated pre-existing fmt drift in `crates/pm-ai/src/lib.rs` was reverted to keep commits scoped); clippy shows no new warnings in changed files (pre-existing warnings unchanged vs baseline).
- Pushed-head CI (PR #55 head `dde41297…`): recorded at report time as **in progress** — `unit` PASS, `integration` PASS, `Linux workspace doctests` PASS at first sampling, remaining checks (Linux full-test shards, windows-mirror-lock, public-registry-build, linux-test-archive, frontend) pending/queued at sampling time; final statuses to be read from [PR #55 checks](https://github.com/Idevance/ai-pm/pull/55/checks) before review acceptance. Per governance, queued/pending checks are not claimed as passed. (Final per-check statuses observed after settlement are recorded in the DEV-TASK-046/047/049 task files' status logs if material to the review.)

## 7. Evidence index

- Commits: `e8cf431b…` (046), `2b2af6dd…` (047), `dde41297…` (049); PR #55 head `dde41297…`; branch `feat/team-wide-collaboration-greenfield`; base PR state OPEN/MERGEABLE/unmerged.
- Local test infrastructure: Docker Desktop (local, previously Owner-approved for local test startup) + dedicated container `aipm-teamwide-test-pg` (port 16437); no shared/production database accessed.
- Task files (canonical status): `docs/dev/tasks/DEV-TASK-046-team-authority-channel-fix.md`, `DEV-TASK-047-team-authority-channel-tests.md`, `DEV-TASK-049-project-member-owner-authority-fix.md` (each updated 2026-12-10 with status In Review, evidence and dated status log).
- Board/register: `docs/dev/tasks/STATUS-BOARD.md`, `docs/dev/tasks/README.md` (synced 2026-12-10).

## 8. Items requiring independent review (DEV-TASK-048 entry package — not activated)

When DEV-TASK-048 is explicitly activated, the exact-head review should enter at PR #55 head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580` with:

1. The three delivery commits above (046 scope enforcement; 047 regression matrix; 049 manager scoping) and the DEV-TASK-044/045 Owner-approved designs as the normative reference.
2. Verification targets from the DEV-TASK-048 checklist: mandatory server-derived scope on all inventoried service paths; same-principal machine-channel denial; interactive Team Member/Team Owner/Product Owner behavior preserved; Project Member Owner responsibility-only semantics; 404/403 ordering; no hidden default-to-TrustedHuman path, client-supplied scope path, migration or unrelated API change.
3. §5 "Paths still not covered" above as declared review scope boundaries.
4. Executed-test evidence vs CI evidence distinction: local suite results are reproducible per the commands in the task files; pushed-head CI must be independently confirmed from the PR checks page at review time (queued ≠ passed).
