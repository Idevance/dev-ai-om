# DEV-TASK-047 — Regression Tests for Team-wide Machine-channel Authority

- Task ID: `DEV-TASK-047`
- Parent: DEV-TASK-044
- Type: TEST + VALIDATION
- Status: **Ready**
- Authorization: **Authorized** — Owner explicitly activated DEV-TASK-046/047/049 on 2026-12-09; execution remains dependency-gated by DEV-TASK-046
- Last Updated: 2026-12-09
- Execution Links: ai-pm PR #55; baseline must be refreshed before test changes
- Priority: P1
- Baseline: ai-pm PR #55 HEAD `413d2fffcf568a8e51d43f077c7b198f08b134cc` (historical; refresh required)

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

## Acceptance

- [ ] Focused REST integration tests cover each in-scope operation family.
- [ ] Application-service tests prove typed scope is mandatory.
- [ ] Zero-side-effect assertions for denied writes.
- [ ] Existing interactive regression suite remains green.
- [ ] Coverage report lists exact tested combinations; do not claim a full Cartesian matrix unless actually executed.

## Dependencies

DEV-TASK-044 design; DEV-TASK-046 implementation; explicit child activation (satisfied 2026-12-09). Begin test implementation after the corresponding DEV-TASK-046 service boundaries are finalized.

## Execution boundaries

Authorized for bounded test implementation and validation under this Task only. No PR approval/merge/deployment authorization.

## Status log

- 2026-12-09 — Proposed / Not Activated → Ready / Authorized. Owner explicitly instructed activation. Execution is authorized but sequenced after DEV-TASK-046 establishes the required caller-scope boundaries.
