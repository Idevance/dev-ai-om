# DEV-TASK-050 — Enforce ExplicitGrant Boundary on Project Member Roster Reads

- Task ID: `DEV-TASK-050`
- Parent: DEV-TASK-044
- Type: IMPLEMENTATION + TEST + VALIDATION
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only; no source change or execution is authorized
- Last Updated: `2026-12-10`
- Owner: AI-PM Owner / designated implementation executor
- Execution Links: [ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55); finding recorded in [DEV-TASK-043](DEV-TASK-043-pr55-independent-final-review.md)
- Result Directory: `result/DEV-TASK-050/` — create only when activated and durable evidence is produced
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-TASK-044; DEV-TASK-043 P1 finding
- Source baseline: `Idevance/ai-pm`, PR #55, branch `feat/team-wide-collaboration-greenfield`, exact HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580` (2026-12-10)

## 1. Objective

Close the remaining Team-wide machine-channel confidentiality bypass on `GET /v1/pm/projects/{project_id}/members`. The same human principal must not gain Project Member roster visibility through an API-key, service or unknown token merely because its principal has owning-Team membership or `is_admin=true`.

## 2. Scope

- Pass a required, server-derived typed `CallerScope` from the REST authentication boundary into the Project Member roster visibility decision.
- Remove the channel-blind `is_admin` bypass from `caller_can_see_members`; tenant/Team administrative status must not override ExplicitGrant.
- Define the ExplicitGrant roster rule explicitly. At minimum, it must require an explicit `core.project_member` row for the target Project; do not infer Team-wide visibility from principal kind, Team membership or `is_admin`.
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
  - `apps/pm-api/tests/team_authority_matrix.rs` and/or a dedicated roster-channel test.
- Current behavior is not accepted as safe: the helper receives principal ID and `is_admin`, not `CallerScope`; the admin branch can expose any Project roster in the Tenant, while the non-admin branch uses owning-Team membership without channel discrimination.

## 5. Deliverables

1. Source fix on the existing PR #55 feature branch, with a non-optional typed caller-scope contract.
2. Regression tests proving TrustedHuman Team-wide roster read and ExplicitGrant-only explicit-Project behavior.
3. Exact-head test/CI evidence and a concise implementation report.
4. Updated DEV-TASK-050 status/evidence and Task Status Board after activation.

## 6. Acceptance criteria

- [ ] Same human Team Owner with `interactive` can read the Project Member roster.
- [ ] Same human Team Owner with `api_key`, `service` and `unknown` cannot read a roster unless the explicit Project-grant rule intentionally permits that exact Project.
- [ ] `is_admin=true` does not bypass the ExplicitGrant boundary.
- [ ] TrustedHuman active Team Member behavior remains intact.
- [ ] ExplicitGrant behavior is grounded in a target-Project `project_member` row, not Team membership or Tenant admin status.
- [ ] Cross-tenant and hidden Projects preserve 404 behavior.
- [ ] Tests assert returned roster fields are not disclosed on denied requests.
- [ ] No unrelated authorization surface, schema or API contract is changed.
- [ ] Evidence is linked to exact commit and test runs; residual limitations are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-044 accepted policy; DEV-TASK-043 exact-head finding; explicit Owner activation.
- Risks / blockers: Existing machine callers may rely on the current roster behavior. Preserve only the documented explicit Project-grant behavior; do not widen it to Team-wide access.

## 8. Authorization boundary

- Authorized actions: None yet. This Task is registered only.
- Prohibited actions: All source edits, tests, branch pushes, PR updates, review submission, merge, deployment, release, production/shared database operations and credential changes until explicit Owner activation.
- Authorization source: None; activation required.
- Stop conditions: Any need to broaden ExplicitGrant roster access beyond an explicit target-Project grant requires Owner decision.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-10 | Coordinator | Registered a P1 follow-up from DEV-TASK-043 exact-head review; no implementation performed | ai-pm PR #55 HEAD `dde41297`; DEV-TASK-043 finding |

## 10. Status log

Append-only.

- 2026-12-10: Created as **Proposed / Not Authorized**. Registration records the exact-head Project Member roster read bypass; no implementation authorization is implied.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and the required human acceptance is recorded.