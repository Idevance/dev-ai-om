# DEV-TASK-044 — Prevent Machine Credentials from Inheriting Team-wide Product/Project Authority

- Task ID: `DEV-TASK-044`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration and read-only finding only; no source Fix authorized
- Last Updated: `2026-12-09`
- Priority: **P1** (potential privilege-boundary violation; blocks PR #55 acceptance until disposition)
- Related: DEV-TASK-038, DEV-TASK-030, DEV-TASK-043
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Exact baseline: `413d2fffcf568a8e51d43f077c7b198f08b134cc`

## Finding

TEAM-COLLAB defines `interactive` / `off` as TrustedHuman (Team-wide) and `api_key` / `client_credential` / `service` / `unknown` as ExplicitGrant (no inherited Team-wide access). The shared `CallerScope::from_auth_mode` implements that distinction for project visibility, but several Product / Project operations pass only `principal_id` into service functions that check Team membership or Team Owner role without receiving or checking the caller's channel.

The CPK authentication path resolves `owner_principal_id` and creates an `AuthedPrincipal` / `HumanActor` with that principal ID and `auth_mode="client_credential"`. A handler/service that discards `auth_mode` can therefore mistake the credential owner for an interactive human.

## Confirmed source paths at HEAD 413d2fff

1. **Product create/list** — `apps/pm-api/src/products.rs::create_product_handler` and `list_products_handler` call `guard_team`, which only checks Team existence and tenant equality. They then call `product::create_product` / `product::list_products` with `caller.principal_id`; those service methods check active human Team membership but have no `auth_mode` / `CallerScope` input.
2. **Product detail and related operations** — `product_profile_handler`, `list_members_handler`, `product_tasks_handler`, Product link/member mutation handlers call Product service functions with principal ID only. Their authorization must be classified individually; do not assume every endpoint has the same exposure.
3. **Project lifecycle** — `apps/pm-api/src/project_lifecycle.rs::{close_handler,delete_project_handler,reopen_handler}` call `authz::is_project_team_owner(tenant_id, project_id, principal_id)`; this helper checks active human Team Owner status but does not check that the request is an interactive human channel.
4. **Project creation** — `apps/pm-api/src/pm_lists.rs::create_project_handler` passes the authenticated principal into `bootstrap_project_owned`; `crates/pm-application/src/bootstrap.rs` checks human kind / active state and owning-Team membership for the real-owner path but has no channel parameter.
5. **Identity provenance** — `apps/pm-api/src/auth.rs` CPK branch resolves `resolved.owner_principal_id`, sets `auth_mode="client_credential"`, and injects `principal.human_actor()`; `crates/pm-mcp/src/caller.rs` already demonstrates that channel and principal are separate facts.

These paths establish a likely contract violation, but an exploitability matrix and full endpoint inventory are still required before prescribing the smallest fix.

## Objective

Ensure only trusted interactive human sessions inherit Team-wide Product/Project authority. Machine credentials may act only within their explicit grant scope and must not inherit authority merely because their credential owner is a Team Member or Team Owner.

## Required investigation

1. Inventory every Product and Project create/read/write/lifecycle handler that receives `AuthedPrincipal` and passes only `principal_id` into authorization/service functions.
2. Trace all service methods and distinguish:
   - ordinary Team-wide human collaboration;
   - explicit Product/Project responsibility records;
   - Team Owner administrative/lifecycle authority;
   - explicit machine grant semantics.
3. Build a channel × principal-role × operation matrix for `interactive`, `off`, `api_key`, `client_credential`, `service`, and `unknown`; include Team Member, Team Owner, Product Owner, Project Member, Agent and Service principals.
4. Confirm whether API-key / CPK credentials whose owner is a Team Member or Team Owner can currently create Projects/Products, list Team-wide Products, read Product details, mutate Product members/links, or close/reopen/delete Projects.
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

## Acceptance criteria

- [ ] Full Product/Project endpoint inventory completed.
- [ ] Machine credential owner impersonation paths reproduced or conclusively ruled out with source-level reasoning and tests.
- [ ] Design preserves TrustedHuman vs ExplicitGrant semantics.
- [ ] Independent design review completed.
- [ ] Owner accepts the design before any Fix task is created/activated.
- [ ] No production code changes under this Task.

## Boundaries

No source/test/migration changes, permission changes, PR review submission, approval, merge, deployment or release. Any remediation must be separately registered after design acceptance. PR #55 remains open and unmerged.

## Status log

- 2026-12-09: P1 finding identified during DEV-TASK-043 exact-head review. Registration only; no Fix authorized.
