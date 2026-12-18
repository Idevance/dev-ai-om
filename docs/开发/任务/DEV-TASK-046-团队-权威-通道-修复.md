# DEV-TASK-046 — Enforce TrustedHuman / ExplicitGrant at Team-wide Application Boundaries

- Task ID: `DEV-TASK-046`
- Parent: DEV-TASK-044
- Type: IMPLEMENTATION
- Status: **In Review**
- Authorization: **Authorized** — Owner explicitly activated DEV-TASK-046/047/049 on 2026-12-09; scope limited to this Task's implementation and validation contract
- Last Updated: 2026-12-09
- Execution Links: [ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55); implementation commit [`e8cf431b`](https://github.com/Idevance/ai-pm/commit/e8cf431badbeafc464eca886e7c0fc3cc245043d); final PR head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`
- Priority: P1
- Baseline: ai-pm PR #55 final remediation head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`

## Objective

Carry the server-derived `CallerScope` (or an equivalent non-optional typed caller context) from REST authentication through Team, Team Onboarding, Team LLM, Product and Project application-service authorization. ExplicitGrant callers must not inherit Team-wide roles merely because their token resolves to a human principal.

## Required implementation

- Complete the handler/service inventory from DEV-TASK-044 before editing; add omitted routes to this task scope or register separate tasks.
- Thread a required, server-derived caller scope through Team roster/onboarding/member administration, Team LLM administration, Product operations and Project create/lifecycle operations identified in DEV-TASK-044.
- Preserve narrow Product Owner lifecycle/member administration for TrustedHuman only.
- Deny REST `api_key`, `service`, and `unknown` channels from Team-wide inherited authority. CPK `client_credential` remains MCP-only; do not change MCP transport behavior here.
- Never accept scope from request body/query/header supplied by the client. Never default missing scope to TrustedHuman.
- Preserve active-human and owning-Team membership/role checks in addition to scope checks.
- Preserve 404 hidden-resource behavior for cross-tenant/hidden resources; determine 403/404 per existing endpoint contract.
- Reject unauthorized create/write requests before any mutation or audit side effect.
- No database migration unless a separately reviewed design proves one is necessary.

## Non-goals

No protected knowledge confirmation changes, MCP permission mapping changes, project_member Owner semantics (DEV-TASK-049), merge, deployment or release.

## Completed handler/service inventory — PR #55 HEAD 413d2ff (2026-12-09 refresh)

The linked PR was refreshed before source edits: PR #55 is still OPEN, unmerged, mergeable, and its head remains exactly `413d2fffcf568a8e51d43f077c7b198f08b134cc`. The inventory below is grounded in that branch's current source. Any subsequent PR-head change requires a new inventory/baseline check before edits.

| Surface | REST handler / route family | Service boundary / disposition |
|---|---|---|
| Team bootstrap | `team_onboarding.rs::create_team_handler` — `POST /v1/pm/teams` | Calls Team creation with principal/tenant only; require TrustedHuman scope before any create side effect and propagate typed scope into the application service. |
| Team profile | `team_profile_handler` — `GET /v1/pm/teams/{team_id}` | `guard_team` currently checks tenant only; Team-wide profile read must require TrustedHuman + active Team membership. |
| Team profile mutation | `update_team_handler` — `PATCH /v1/pm/teams/{team_id}` | `guard_team` + `caller.is_admin`; add TrustedHuman gate before update/audit. |
| Team onboarding administration | `create_invitation_handler`, `list_invitations_handler`, `revoke_invitation_handler`; `create_link_handler`, `list_links_handler`, `revoke_link_handler` | All currently use `guard_team` + `caller.is_admin`; require TrustedHuman, active Team membership, and existing Owner role policy. |
| Invitation self-service | `preview_invitation_handler`, `accept_invitation_handler`, `preview_link_handler`, `accept_link_handler` | Preview/accept endpoints are bearer-authenticated but not all use Team-scoped guard; inspect their token/resource resolution and enforce TrustedHuman on accept (and on any identity-bound preview that reveals Team data). Preserve invalid/expired/hidden token response semantics. |
| Team roster | `team_members.rs::list_handler`, `detail_handler` — `GET /teams/{team_id}/members[/{principal_id}]` | Current active-membership / tenant guards do not inspect `auth_mode`; require TrustedHuman. Keep roster read membership rules; detail retains Owner-only policy. |
| Team membership writes | `add_handler`, `set_role_handler`, `remove_handler`, `leave_handler` | Mutation runs through `MemberRepo::apply_change` and `authorize`; `MemberAuditActor` already carries auth-mode text. Replace/augment with non-optional typed scope and reject ExplicitGrant before repository writes/audit. Preserve self-leave and Owner invariants for TrustedHuman. |
| Team LLM administration | `team_llm.rs::list_handler`, `create_handler`, `update_handler`, `delete_handler`, `test_handler`, `credential_handler`, `status_handler` — `/teams/{team_id}/llm-providers...` | Each currently uses `guard_team` + `caller.is_admin`; require TrustedHuman before provider/credential/status side effects. Team Owner role remains required. |
| Product create/list | `products.rs::create_product_handler`, `list_products_handler` — `/teams/{team_id}/products` | Calls `product::create_product` / `list_products` with bare principal ID. Add required `CallerScope`; Team-wide create/list are TrustedHuman-only. |
| Product profile / roster / links / tasks | `product_profile_handler`, `list_members_handler`, `list_links_handler`, `product_tasks_handler` | Service methods currently receive principal ID only. Add required scope. Product-wide reads have no explicit Product grant; ExplicitGrant must not infer Team visibility or aggregate linked-project tasks. |
| Product membership administration | `add_member_handler`, `remove_member_handler`, `appoint_owner_handler`, `demote_owner_handler` | Add required scope to corresponding application methods. Preserve the Owner-approved narrow Product Owner / Team Owner human-only administration rules; Product Owner is not a read grant. |
| Product lifecycle | `lifecycle_handler` | Add required scope to `set_product_lifecycle`; only TrustedHuman may exercise existing Product Owner/Team Owner policy. |
| Product links | `create_link_handler`, `end_link_handler` | Add required scope to create/end service methods. Link is a business association, never an ExplicitGrant. |
| Project creation | `pm_lists.rs::create_project_handler` — `POST /v1/pm/projects` | Pass required scope through `bootstrap_project_owned` and customer-owned bootstrap path; ExplicitGrant rejected before project/team-member/agent rows are created. |
| Project lifecycle | `project_lifecycle.rs::close_handler`, `reopen_handler`, `delete_project_handler` | Add required scope to project Team Owner authorization; keep hidden-resource 404 behavior and reject ExplicitGrant before archive/cancel/audit side effects. |
| Existing project-scoped Product read | `project_products_handler` | Already derives `CallerScope` from server-side `auth_mode` and constrains ExplicitGrant to the Project Member grant. Keep as reference behavior; do not regress. |

### Cross-task boundary / excluded handlers

- Project AI Role routes (`ai_roles.rs`) and Project execution-policy routes (`ai_team_policies.rs`), plus `team_llm.rs::project_policy_handler/project_policy_put_handler`, are Project administration paths. Their manager fallback and target-Project owning-Team resolution are assigned to DEV-TASK-049; DEV-TASK-046 must coordinate shared helper changes but must not duplicate or weaken that work.
- MCP CPK `client_credential` routes are not REST cases and remain out of scope. Do not change MCP transport or protected knowledge confirmation behavior.
- Customer/Tenant administration, unrelated Task APIs, and project-scoped execution grants remain out of scope unless the completed call-graph review discovers a direct Team-wide authority bypass; register a separate Task rather than broadening silently.

### Inventory completeness gate

This is the complete route-family inventory for the named modules, not yet a proof that every transitive application call-site has been updated. Before the first source edit, finish the call-site inventory for every listed service function (including direct tests/fixtures and other callers), identify all side effects/audit ordering, and record any omitted REST route discovered by repository-wide search. The service API must make `CallerScope` non-optional; no `Option`, default, or inference from principal kind/ID is acceptable.

## Execution closeout — 2026-12-10

- Implemented in ai-pm commit [`e8cf431badbeafc464eca886e7c0fc3cc245043d`](https://github.com/Idevance/ai-pm/commit/e8cf431badbeafc464eca886e7c0fc3cc245043d), parented on the PR #55 feature branch.
- Required non-optional `CallerScope` is now passed from REST handlers into Team onboarding/profile/invitation/link, Team membership repository, Team LLM, Product, Project bootstrap and lifecycle service boundaries. Scope is derived from server-authenticated `auth_mode`; no client-supplied scope, optional scope or principal-ID inference is used.
- ExplicitGrant is rejected before mutation/audit for Team-wide write paths; Team-wide Product reads are hidden from machine channels; Project-scoped Product reads retain the explicit `project_member` reference behavior.
- Product Owner administration remains human-channel-only under the existing narrow role policy. MCP CPK behavior and protected knowledge confirmation were not changed.
- Local validation reported by execution: 124/124 regression checks passed. The implementation commit also records 119 passing affected suites at its commit-time validation.
- Final PR #55 head after DEV-TASK-049: `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`.
- Exact-head GitHub CI: PA-07 SUCCESS (run 349); PA-08 SUCCESS (run 415, including Linux shards 1–4, doctests, Windows mirror and public-registry build); Frontend CI run 87 remained queued at last observation. Per Owner instruction, Frontend CI is not a blocking wait gate and is not represented as passed.

## Acceptance

- [x] Required typed caller scope reaches the in-scope service boundaries listed above.
- [x] No in-scope service method infers TrustedHuman from principal kind or bare principal ID.
- [x] Product Owner retains approved narrow human-only authority.
- [x] Error/anti-enumeration behavior preserved in the tested paths.
- [x] No unintended database or API contract migration.
- [x] Focused tests and the required PA-07/PA-08 workflows pass; Frontend CI queued status is disclosed and is non-blocking by Owner instruction.

## Dependencies

DEV-TASK-044 Owner-approved design; DEV-TASK-047 regression tests; explicit child activation (satisfied 2026-12-09).

## Execution boundaries

Authorized for bounded implementation, tests, and documentation updates under this Task only. No PR approval/merge/deployment authorization.

## Status log

- 2026-12-09 — Proposed / Not Activated → In Progress / Authorized. Owner explicitly activated DEV-TASK-046/047/049. Initial route-family inventory recorded; source edits had not yet started.
- 2026-12-10 — In Progress → In Review. Implementation committed as `e8cf431b`; final PR #55 head refreshed to `dde41297`. Typed service-boundary propagation and focused regression validation completed. PA-07/PA-08 pass; Frontend queued is non-blocking by Owner instruction. Awaiting Task acceptance and independent final review under DEV-TASK-043; no PR approval/merge authority implied.
