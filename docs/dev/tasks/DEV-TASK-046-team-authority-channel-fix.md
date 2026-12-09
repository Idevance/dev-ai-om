# DEV-TASK-046 — Enforce TrustedHuman / ExplicitGrant at Team-wide Application Boundaries

- Task ID: `DEV-TASK-046`
- Parent: DEV-TASK-044
- Type: IMPLEMENTATION
- Status: **Proposed**
- Authorization: **Not Activated** — Owner approved the parent design; this child still requires explicit activation before source changes
- Priority: P1
- Baseline: ai-pm PR #55 HEAD `413d2fffcf568a8e51d43f077c7b198f08b134cc`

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

## Acceptance

- [ ] Required typed caller scope reaches every in-scope service method.
- [ ] No in-scope service method infers TrustedHuman from principal kind or bare principal ID.
- [ ] Product Owner retains approved narrow human-only authority.
- [ ] Error/anti-enumeration behavior preserved.
- [ ] No unintended database or API contract migration.
- [ ] CI and focused tests pass.

## Dependencies

DEV-TASK-044 Owner-approved design; DEV-TASK-047 regression tests; explicit child activation.

## Execution boundaries

No work until Owner activates this child Task. No PR approval/merge/deployment authorization.
