# DEV-TASK-047 — Regression Tests for Team-wide Machine-channel Authority

- Task ID: `DEV-TASK-047`
- Parent: DEV-TASK-044
- Type: TEST + VALIDATION
- Status: **In Review**
- Authorization: **Authorized** — Owner explicitly activated DEV-TASK-046/047/049 on 2026-12-09; execution remains dependency-gated by DEV-TASK-046
- Last Updated: 2026-12-09
- Execution Links: [ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55); test commit [`2b2af6dd`](https://github.com/Idevance/ai-pm/commit/2b2af6dd26d2fd24040dd4b49771438e4ba2653a); final PR head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`
- Priority: P1
- Baseline: ai-pm PR #55 final remediation head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`

## Objective

Prove that the same human principal cannot inherit Team-wide authority through REST machine channels, while preserving approved interactive-human behavior.

## Required coverage

- Same principal and same Team role across `interactive`, `api_key`, `service`, and `unknown`.
- Team creation/profile/invitation acceptance and Team roster/member administration.
- Team LLM provider/credential administration.
- Product create/list/profile/member roster; Product Owner add/remove/appoint/demote and lifecycle; Product↔Project link operations; Product task aggregation.
- Project creation and close/reopen/delete.
- Project AI Role and execution-policy management: owning-Team Owner allowed; Project Member Owner responsibility row alone denied.
- Cross-tenant/hidden resources preserve 404 behavior.
- Every denied write asserts no domain row, state, link, membership or audit side effect.
- Missing caller scope is rejected; no service/API defaults to TrustedHuman.
- Existing interactive Team Member / Team Owner / Product Owner behavior remains unchanged.

Do not construct REST CPK `client_credential` tests; that credential is MCP-only. MCP tests remain unchanged in this child.

## Execution closeout — 2026-12-10

- Implemented in ai-pm commit [`2b2af6dd26d2fd24040dd4b49771438e4ba2653a`](https://github.com/Idevance/ai-pm/commit/2b2af6dd26d2fd24040dd4b49771438e4ba2653a), directly after DEV-TASK-046.
- Added REST matrix suites for same-principal channel comparisons across interactive, api_key, service, unknown-purpose and legacy-unknown; coverage includes Team profile/admin/acceptance/roster, Team LLM, Product read/admin/lifecycle/links/tasks, Project lifecycle and cross-tenant hidden-resource behavior.
- Added application-service tests proving typed `CallerScope` is mandatory and infrastructure repository tests proving ExplicitGrant is rejected before lock/write/audit.
- Denied writes assert zero domain-row/state/link/membership/audit side effects. Cross-tenant and hidden Team/Project resources retain 404 behavior. No full Cartesian matrix is claimed.
- Project AI Role and execution-policy management was intentionally delegated to DEV-TASK-049 and is covered by its separate REST/application tests.
- Local validation: pm-api affected suites 130/130; service + repository 10/10. Final PR #55 head: `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`.
- Exact-head GitHub CI: PA-07 SUCCESS (run 349); PA-08 SUCCESS (run 415); Frontend CI run 87 queued at last observation and non-blocking by Owner instruction.

## Acceptance

- [x] Focused REST integration tests cover the in-scope operation families listed above.
- [x] Application-service tests prove typed scope is mandatory.
- [x] Zero-side-effect assertions exist for denied writes.
- [x] Existing interactive regression paths remain green in the recorded local suite.
- [x] Actual tested combinations are documented; no full Cartesian claim is made.

## Dependencies

DEV-TASK-044 design; DEV-TASK-046 implementation; explicit child activation (satisfied 2026-12-09). Begin test implementation after the corresponding DEV-TASK-046 service boundaries are finalized.

## Execution boundaries

Authorized for bounded test implementation and validation under this Task only. No PR approval/merge/deployment authorization.

## Status log

- 2026-12-09 — Proposed / Not Activated → Ready / Authorized. Owner explicitly activated this Task; execution was sequenced after DEV-TASK-046.
- 2026-12-10 — Ready → In Review. Test matrix committed as `2b2af6dd`; 130 API + 10 service/repository tests passed locally. Project AI Role/policy coverage is delivered by DEV-TASK-049. PA-07/PA-08 pass at final PR head; Frontend queued is non-blocking by Owner instruction.
