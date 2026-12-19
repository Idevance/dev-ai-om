# DEV-TASK-044 — Prevent Machine Credentials from Inheriting Team-wide Authority

- Task ID: `DEV-TASK-044`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Accepted**
- Authorization: **Design accepted by Owner** — DEV-TASK-044 remediation may proceed only through separately registered and activated child Tasks; this parent remains analysis/design/review/documentation
- Last Updated: `2026-12-09`
- Priority: **P1** (potential privilege-boundary violation; blocks PR #55 acceptance until disposition)
- Related: DEV-TASK-038, DEV-TASK-030, DEV-TASK-043
- **处置指针（2026-12-19，[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-3/D14-5）**：本任务确立的「机器凭据不继承团队权威」原则经 Owner 裁决获得有日期的例外与延续——团队级 Harness 凭据以团队归属为授权记录、限于 `/mcp` 工具层（OD-02，权威表述见[团队级 Harness 凭据设计 V1](../../设计/团队级-Harness-凭据-设计-V1-2026-12-19.md) §4.4）；个人 `cpk_` 凭据保留并冻结（OD-07）。`CallerScope` 冻结（[DEV-决策-005](../决策/DEV-决策-005-调用方范围-授权-冻结.md)）不变。
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Exact baseline: `413d2fffcf568a8e51d43f077c7b198f08b134cc`

## Finding

TEAM-COLLAB defines `interactive` / `off` as TrustedHuman (Team-wide) and `api_key` / `client_credential` / `service` / `unknown` as ExplicitGrant (no inherited Team-wide access). The shared `CallerScope::from_auth_mode` implements that distinction for project visibility, but several Team, Product and Project operations rely on `AuthedPrincipal.is_admin` or pass only `principal_id` into service functions that check Team membership / Team Owner / Product Owner roles without checking the caller's channel.

The JWT authentication path derives `auth_mode` from the signed `purpose` claim (or legacy token inference) and resolves the identity to a principal. The existing `apps/pm-api/tests/human_decision_channel.rs` explicitly uses the same human principal (`usr-lead`) with `interactive`, `api_key`, `service` and `unknown` tokens. A handler/service that discards `auth_mode` can therefore mistake a machine/service token carrying a human principal for an interactive human. Note: CPK `client_credential` tokens are restricted to `/mcp` by `require_bearer`; they are not the direct REST vector for these Product/Project handlers and must be analyzed separately from REST JWT channels.

## Confirmed source paths at HEAD 413d2fff

1. **Team creation/profile/onboarding** — `apps/pm-api/src/team_onboarding.rs::create_team_handler` passes only `principal_id` and `tenant_id` to `create_team`; `team_profile_handler` uses `guard_team` (tenant equality only); `accept_invitation_handler` and `accept_link_handler` pass principal/tenant but no channel context. A machine JWT resolving to the same human can create the initial Team, read its profile, or accept an invitation unless the service enforces a channel gate (no channel parameter is currently passed).
2. **Team membership read/write** — `apps/pm-api/src/team_members.rs:63,95,99,134,160,180,199` uses `verify_active_team_member`, `guard_team` and `caller.is_admin`; these helpers validate membership/tenant/role but do not reject an `api_key` / `service` / `unknown` channel. A machine JWT resolving to the same Team Owner can therefore read the roster or invoke Team member administration unless a channel gate exists elsewhere.
3. **Team onboarding administration** — `apps/pm-api/src/team_onboarding.rs:123,139,142,159,162,176,179,193,196,217,220,234,237,251,254` uses `guard_team` and `caller.is_admin` for invitation / member operations; no channel gate is present in these handlers.
4. **Team LLM administration** — `apps/pm-api/src/team_llm.rs:229,256,276,303,322,342,370` uses `guard_team` plus `caller.is_admin`; this includes provider/credential management and must be part of the scope.
5. **Product create/list** — `apps/pm-api/src/products.rs:135,160` call `guard_team`, which only checks Team existence and tenant equality. They then call `product::create_product` / `product::list_products` with `caller.principal_id`; `crates/pm-application/src/product.rs:210,332` check active human Team membership but have no `auth_mode` / `CallerScope` input.
6. **Product detail and related operations** — `apps/pm-api/src/products.rs:176,227,243,327,365` and the related link/task handlers call Product service functions with principal ID only. Service methods at `product.rs:362,385,602,807,946,1033,1094,1215` do not accept `CallerScope`; membership/role checks therefore discard the JWT channel. Classify each operation individually; do not assume every endpoint has the same exposure.
7. **Project lifecycle** — `apps/pm-api/src/project_lifecycle.rs:53,123,184` call `authz::is_project_team_owner(tenant_id, project_id, principal_id)`; `crates/pm-application/src/authz.rs:124` checks active human Team Owner status but does not check that the request is an interactive human channel.
8. **Project creation** — `apps/pm-api/src/pm_lists.rs:129` passes the authenticated principal into `bootstrap_project_owned`; `crates/pm-application/src/bootstrap.rs:190,281` checks human kind / active state and owning-Team membership for the real-owner path but has no channel parameter.
9. **Project AI administration** — `apps/pm-api/src/ai_roles.rs:91` and `apps/pm-api/src/ai_team_policies.rs:103` accept `principal.is_admin` as a bypass before calling `is_project_manager`; `apps/pm-api/src/team_llm.rs:74` uses the manager helper. These paths need channel-aware and target-scope review (cross-Team scope is tracked separately in DEV-TASK-045).
10. **Identity provenance** — `apps/pm-api/src/auth.rs:136` derives `api_key` / `service` / `unknown` from signed purpose claims or legacy inference; `resolve_or_provision` resolves provider/tenant/subject to a principal independently of channel. `apps/pm-api/tests/human_decision_channel.rs:84,93` defines API-key and service tokens, and its test matrix uses the same human principal across channels. CPK `client_credential` is explicitly restricted to `/mcp` at `auth.rs:226`, so do not claim it can call these REST handlers.

These paths establish a likely contract violation. Existing tests `apps/pm-api/tests/team_project_ownership.rs:450` cover Product creation/listing through direct service calls, but no Product REST test currently appears to exercise the same human principal through `api_key` / `service` / `unknown` channels. The protected-decision tests prove channel identity separation but do not cover Product/Project operations. An endpoint-specific exploitability matrix and complete inventory are still required before prescribing the smallest fix.

## Objective

Ensure only trusted interactive human sessions inherit Team-wide Team/Product/Project authority. Machine credentials may act only within their explicit grant scope and must not inherit authority merely because the token resolves to a human Team Member, Team Owner or Product Owner.

## Required investigation

1. Inventory every Team, Team Onboarding, Team LLM, Product and Project create/read/write/lifecycle handler that receives `AuthedPrincipal` and relies on `is_admin` or passes only `principal_id` into authorization/service functions.
2. Trace all service methods and distinguish:
   - ordinary Team-wide human collaboration;
   - explicit Product/Project responsibility records;
   - Team Owner administrative/lifecycle authority;
   - explicit machine grant semantics.
3. Build a channel × principal-role × operation matrix for REST-reachable `interactive`, `off`, `api_key`, `service`, and `unknown` across Team membership/onboarding/LLM, Product and Project endpoints; analyze `client_credential` separately on MCP only. Include Team Member, Team Owner, Product Owner, Project Member, Agent and Service principals.
4. Confirm whether API-key / service / unknown JWTs resolving to the same human Team Member / Team Owner / Product Owner can currently read or mutate Team members/invitations/LLM providers, create Projects/Products, list Team-wide Products, read Product details, mutate Product members/links, or close/reopen/delete Projects. Confirm CPK cannot reach these REST routes and separately inventory any MCP-exposed equivalent.
5. Determine whether each boundary should accept a typed caller scope/context rather than a bare principal ID; avoid broadening the fix to unrelated domains.
6. Preserve existing interactive Team Member collaboration and Team Owner-only lifecycle semantics.
7. Specify negative tests proving that the same principal succeeds through interactive auth but is denied through machine credentials, even when the machine credential resolves to that principal.
8. Assess concurrency/revocation semantics separately; do not silently combine race remediation with channel separation.

## Design deliverable

A reviewed design must specify:

- canonical authorization context passed from REST authentication to application services;
- per-operation channel/role/grant matrix;
- exact handler/service call sites in scope;
- 404 vs 403 ordering and information-disclosure semantics;
- regression tests and expected no-side-effect assertions;
- compatibility/API impact and non-goals.

Do not assume adding `require_human_decision_context` to every handler is correct: ordinary human collaboration and protected human decisions are distinct categories. The design must distinguish them.

## Preliminary design direction (not yet Owner-approved)

The current evidence supports a typed caller-scope boundary rather than passing a bare `principal_id`:

- Derive `CallerScope` from server-authenticated `auth_mode` once at the REST boundary; never accept a client-supplied scope.
- Pass that scope into Product and Project application operations. Do not let a service infer TrustedHuman merely because the principal row is `kind='human'`.
- TrustedHuman (`interactive` and the guarded dev/test `off` mode) may use Team-wide human rules.
- ExplicitGrant (`api_key`, `client_credential`, `service`, `unknown`) must not use Team membership or Product/Project responsibility roles as an authorization grant. Product-wide operations should default-deny machine channels unless a separately approved explicit Product-scope grant exists. Project-scoped Product reads may follow the existing `project_member` grant only where the query can be constrained to that Project; do not expose an entire Team Product or all linked Project tasks from one Project grant.
- Project creation and Product creation are Team-wide operations and should require TrustedHuman plus active owning-Team membership.
- Project close/reopen/delete should require TrustedHuman plus active owning-Team Owner.
- Product membership/lifecycle/link operations should preserve the approved human role policy but additionally require TrustedHuman. Whether a Product Owner responsibility row continues to confer lifecycle/member-management authority remains a design point to reconcile with the Owner-approved responsibility-vs-authority model.
- Preserve hidden-resource 404 behavior for read/visibility failures. Define 403 vs 404 for writes and creation separately; do not apply the protected-decision gate indiscriminately to ordinary collaboration operations.
- Add negative tests where the exact same active Team Owner / Product Owner principal succeeds through interactive auth but is denied through a CPK/client_credential request.

This is a design direction for review, not authorization to implement. It must be validated against every endpoint below and the existing Owner governance decisions.

## Endpoint inventory (confirmed at HEAD 413d2fff)

| Surface | Current service authorization input | Current issue |
|---|---|---|
| Product create/list/profile/member roster | principal ID only | Team member lookup does not distinguish interactive human from machine credential owner |
| Product member add/remove/appoint/demote | principal ID + Product Member / Team Owner roles | role checks discard caller channel |
| Product lifecycle | principal ID + Product Member Owner role | role check discards caller channel |
| Product link create/end/list | principal ID + Team membership | membership check discards caller channel |
| Product task list | principal ID + Team membership | can expose tasks across linked projects without checking machine Project grant scope |
| Project create | principal ID passed to bootstrap | bootstrap checks human kind/active Team membership but not auth_mode |
| Project close/reopen/delete | principal ID + Team Owner role | owner check discards caller channel |
| Project → Product list | explicit `trusted_human` boolean | already branches to Team membership vs Project Member grant; use as a consistency reference |



## Design proposal V1 — channel-aware Team authority

**Status: Owner-approved on 2026-12-09.** The proposal deliberately separates ordinary collaboration from formal human decisions. It does not prescribe calling `require_human_decision_context` for every endpoint.

### 1. Normative rule

Only `TrustedHuman` callers (`interactive`, plus guarded dev/test `off`) inherit owning-Team collaboration and role-based Team/Product authority.

`ExplicitGrant` callers (`api_key`, `client_credential`, `service`, `unknown`) do not inherit Team membership, Product Member, Product Owner or Team Owner authority merely because their resolved `principal_id` is a human principal. The channel is an independent authorization fact and must survive into the application-service decision.

For the REST endpoints in this Task, the concrete machine-token case is `api_key` / `service` / `unknown`; CPK `client_credential` remains MCP-only under the current bearer middleware.

### 2. Proposed operation matrix

| Operation | TrustedHuman | ExplicitGrant |
|---|---|---|
| Team roster / onboarding / member administration | Allow active owning-Team human member; mutation requires Team Owner | Deny; no Team-wide Team grant exists |
| Team LLM provider/credential management | Allow active owning-Team Team Owner | Deny |
| Create Project in Team | Allow active owning-Team human member | Deny; no Team-wide create grant exists |
| Create Product in Team | Allow active owning-Team human member | Deny; no Product-create grant exists |
| List Team Products | Allow active owning-Team human member | Not Found / empty according to existing hidden-resource contract; do not reveal Team-wide catalogue |
| Read Product profile / member roster / links | Allow active owning-Team human member | Deny by default; no Product-scope grant exists |
| Read Product tasks | Allow active owning-Team human member | Deny Product-wide aggregation; a Project-scoped endpoint may expose only tasks in explicitly granted Projects |
| Add/remove/appoint/demote Product members | Apply existing Product Owner / Team Owner role policy, but only for TrustedHuman | Deny |
| Product lifecycle | Apply existing Product Owner role policy, but only for TrustedHuman | Deny |
| Create/end Product↔Project Link | Allow active owning-Team human member | Deny; Link is not an authorization grant |
| Close/reopen/delete Project | Allow active owning-Team Team Owner | Deny |
| Project-scoped reads already using `CallerScope` (e.g. project→products) | Team-wide owning-Team visibility | Explicit Project Member grant, constrained to that Project |

`off` remains a TrustedHuman scope only because startup is already restricted to explicit `AI_PM_ENV=dev|test`.

### 3. Application/API design

- Reuse the server-derived `pm_application::authz::CallerScope` (or a small typed `CallerContext` that contains tenant, principal and scope) rather than passing only `principal_id`.
- Derive it from `AuthedPrincipal.auth_mode` at the REST boundary; never accept a caller-supplied value.
- Thread the scope through Project bootstrap, Product create/read/member/lifecycle/link methods, and `is_project_team_owner`.
- Keep database checks for active human principal and active Team membership. A scope check does not replace those checks; both are required for TrustedHuman.
- For Product-wide read endpoints there is currently no explicit Product grant model. Default-deny ExplicitGrant rather than treating `product_member` rows as machine grants. Keep the existing project-scoped `list_project_products(..., trusted_human)` behavior as the reference for Project-grant-limited reads.
- For writes to existing resources, perform tenant/resource resolution and hidden-resource visibility checks before role/channel details where needed to preserve 404 anti-enumeration. For new Team-scoped creates, validate Team tenant, then reject ExplicitGrant before creating any rows; response code should follow the existing create contract and must not leak cross-tenant Team existence.
- Do not alter protected decision semantics. This Task concerns Team-wide collaboration/administrative operations, not the separate human-confirmation gate.

### 4. Product Owner semantics — Owner decision

The current Product service uses `product_member.role='owner'` to authorize Product lifecycle and certain membership operations. The PR narrative describes Product/Project Member rows as responsibility/assignment records rather than ordinary visibility grants. These statements can coexist if Product Owner remains a narrowly defined human lifecycle/administrative authority, but that must be explicit.

**Owner decision (2026-12-09):** retain Product Owner's narrow authority for Product lifecycle and Product membership administration, but only for TrustedHuman callers. Product Owner is not a read grant and does not authorize machine channels.

### 5. Regression strategy

Use the same active human principal and owning-Team membership with separate signed tokens:

- `interactive`: expected allowed under the existing role policy.
- `api_key`, `service`, `unknown`: expected denied on Team-wide Product/Project operations even though the resolved principal is identical.
- Cross-tenant / other-Team callers: remain hidden as 404.
- Machine Project Member: may continue to use only Project-scoped explicit-grant endpoints; must not see Team-wide Product lists, Product roster, all Product-linked tasks, or Project lifecycle.
- For every denied write, assert zero Project/Product/member/link/lifecycle/audit side effects.
- Add both REST end-to-end tests and application-service tests proving scope cannot be omitted or defaulted to TrustedHuman. Use REST `api_key`, `service` and `unknown` tokens for the Team/Product/Project cases; CPK `client_credential` is MCP-only and is not a REST test case.

### 6. Migration and compatibility

- No database migration is expected for channel propagation.
- No change to CPK's MCP-only transport restriction.
- Existing REST API-key tokens may lose access to Team-wide Product/Project administration and catalogue reads; this is intentional under the ExplicitGrant contract. Confirm any documented API-key use cases before implementation.
- No changes to ordinary interactive Team Member collaboration or Team Owner lifecycle authority are proposed.

### 7. Non-goals

- No redesign of unrelated Tenant administration APIs; Team membership, Team onboarding and Team LLM endpoints are in scope because they rely on Team-wide authority.
- No new Product-scope grant schema.
- No change to protected knowledge confirmation, MCP permission mapping, or application-service knowledge confirmation; those remain DEV-TASK-041/042.
- No concurrency/revocation race remediation unless the full endpoint review proves it is inseparable from this channel boundary.

## Acceptance criteria

- [x] Initial Team/Team Onboarding/Team LLM/Product/Project endpoint inventory completed for the confirmed call sites; final review must reconcile remaining handlers.
- [ ] Machine credential owner impersonation paths reproduced or conclusively ruled out with source-level reasoning and tests.
- [x] Design proposal preserves TrustedHuman vs ExplicitGrant semantics.\n- [x] Owner confirmed Product Owner retains narrow Product lifecycle/member administration, restricted to TrustedHuman.\n- [x] Owner confirmed Project Member Owner is responsibility-only; project administration belongs to owning-Team Owner (see DEV-TASK-045).
- [ ] Independent design review completed.
- [ ] Owner accepts the design before any Fix task is created/activated.
- [ ] No production code changes under this Task.

## Independent design review — 2026-12-09

**Result: PASS WITH IMPLEMENTATION GATES.** The typed caller-scope design matches the existing `CallerScope` model and preserves the distinction between ordinary collaboration and protected human decisions. The Owner's Product Owner decision resolves the role-policy ambiguity without turning Product Owner into a visibility grant. The regression matrix correctly compares the same human principal across signed REST channels and requires zero side effects on denied writes.

Implementation gates:
- Complete a handler-by-handler inventory and distinguish read, write, create, and lifecycle behavior; the current inventory is a confirmed-path baseline, not proof every route has been enumerated.
- Preserve 404 anti-enumeration for cross-tenant/hidden resources; do not indiscriminately convert every ExplicitGrant denial to 403.
- Ensure application-service signatures require a typed scope/context; do not make it optional or default to TrustedHuman.
- Preserve Product Owner's narrow lifecycle/member authority for interactive callers; do not let Product Owner grant Product reads or machine access.
- Do not test REST CPK `client_credential`; use `api_key`, `service`, and `unknown`. Keep MCP CPK behavior unchanged.
- Validate every create/write path before side effects and assert zero mutation/audit rows on denial.

## Boundaries

No source/test changes are included in this parent design Task. Implementation is split into child Tasks and must not begin until those child Tasks are explicitly activated. PR #55 remains open and unmerged.

## Status log

- 2026-12-09: P1 finding identified during DEV-TASK-043 exact-head review.\n- 2026-12-09: Owner approved the role boundary: Product Owner retains narrow Product lifecycle/member administration for TrustedHuman only; Project Member Owner is responsibility-only.\n- 2026-12-09: Design Proposal V1 independently reviewed PASS WITH IMPLEMENTATION GATES. Child Fix/Test/Review Tasks to be registered separately; no source changes made.
- 2026-12-10: Owner froze this design's CallerScope / TrustedHuman-ExplicitGrant model as [DEV-DECISION-005](../decisions/DEV-DECISION-005-callerscope-authorization-freeze.md); the remaining channel-blind surfaces (DEV-TASK-043 F-1 family) are assigned to [DEV-TASK-051](DEV-TASK-051-run-execution-authorization-channel-fix.md) under the frozen design.
