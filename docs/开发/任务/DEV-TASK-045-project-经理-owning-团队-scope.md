# DEV-TASK-045 — Scope Project Manager Authority to the Owning Team

- Task ID: `DEV-TASK-045`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Accepted**
- Authorization: **Design accepted by Owner** — remediation may proceed only through separately registered and activated child Tasks
- Last Updated: `2026-12-09`
- Priority: **P2** (authorization model consistency / future multi-Team boundary; no current V1 cross-Team exploit established)
- Related: DEV-TASK-038, DEV-TASK-043, DEV-TASK-044
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Exact baseline: `413d2fffcf568a8e51d43f077c7b198f08b134cc`

## Finding

The TEAM-COLLAB model assigns each Project to exactly one owning Team. Project-specific administration should be scoped to that Project's owning Team.

At HEAD `413d2fff`, `pm_application::project_member::is_project_manager(tenant_id, project_id, actor_id)` queries `core.team_member` joined to `core.team` by Tenant only. It does not join the target Project or constrain `tm.team_id = project.team_id`. The transaction-local `is_manager` helper used by `apply_member_change` has the same Tenant-wide Team Owner lookup.

**V1 qualification:** `crates/pm-application/src/team_onboarding.rs::create_team` currently locks the Tenant and rejects creation when any Team row already exists (`team_already_exists`); the module describes the current V1 model as one Team per Tenant. Thus a second Team is not reachable through the supported V1 onboarding flow, and a current cross-Team exploit is not established. However, the database schema does not enforce `UNIQUE(core.team.tenant_id)`, so the helper is not safe for a future multi-Team Tenant or any alternate Team provisioning path.

Separately, both manager helpers still treat a Project Member role for which `ProjectMemberRole::is_manager()` is true as a manager authority source. The TEAM-COLLAB narrative says Project Member rows are responsibility/assignment/reporting records, not ordinary visibility grants; whether a Project Member Owner retains narrow project-administration powers must be explicitly reconciled.

## Confirmed call paths

1. `crates/pm-application/src/project_member.rs:243` — `is_project_manager` queries Team membership by Tenant and actor, not target Project's owning Team.
2. `crates/pm-application/src/project_member.rs:279` — transaction-local `is_manager` repeats the same broad Team Owner query before Project Member role fallback.
3. `apps/pm-api/src/ai_roles.rs:91` — `guard_role_manager` calls `is_project_manager`; it also returns early when `principal.is_admin`.
4. `apps/pm-api/src/ai_team_policies.rs:103` — `guard_policy_manager` calls `is_project_manager`; it also returns early when `principal.is_admin`.
5. `apps/pm-api/src/team_llm.rs:74` — `guard_project_manager` calls `is_project_manager`.
6. `apps/pm-api/src/auth.rs:529` and `crates/pm-infrastructure/src/repo_identity.rs:175` — `AuthedPrincipal.is_admin` is derived from `tenant_role`, while `tenant_role` currently reads a Team Member role for the principal within the Tenant without a target Project Team context. Verify whether this bypass makes Team Owner authority Tenant-wide in the above handlers.
7. The `is_manager` helper is used inside `project_member::apply_member_change`; enumerate every externally reachable handler/service call and its owning-Team scope.

## Objective

Ensure Project-specific administrative authority is derived from the owning Team of the target Project, not from arbitrary Team membership elsewhere in the same Tenant, and ensure responsibility records do not silently become authorization grants.

## Required investigation

1. Confirm exact `ProjectMemberRole::is_manager()` values and all callsites of `is_project_manager`, `is_manager`, `apply_member_change`, and `principal.is_admin` in Project-scoped handlers.
2. Verify the V1 one-Team-per-Tenant onboarding constraint, all alternate Team creation paths and whether the schema's lack of a unique constraint is intentional.\n3. Build a matrix across:
   - Team Owner of the target Project's owning Team;
   - Team Owner of another Team in the same Tenant;
   - ordinary Member of the target Team;
   - Project Member Owner / Member responsibility rows;
   - Tenant membership without Team membership;
   - API-key/service/unknown token resolving to the same human principal.
4. Determine whether Project Member Owner retains any narrow project-administration powers (AI Role management, project execution policy, Project Member administration), or whether these powers belong only to the owning Team Owner.
5. Identify every handler that performs a tenant-only precheck before manager authorization; preserve 404 for cross-tenant/non-visible resources.
6. Evaluate the `principal.is_admin` shortcut. It must not turn ownership of one Team into authority over every Project in the Tenant. Decide whether it should be removed from Project-scoped handlers or replaced with a target-Project owning-Team check.
7. Define transaction/locking and membership-revocation behavior for manager decisions; do not silently combine concurrency redesign with scope correction.
8. If multi-Team Tenants are in scope, specify negative tests proving Team A Owner cannot manage Team B Project in the same Tenant, while Team B Owner can.

## Design proposal V1

**Status: coordinator proposal; ready for Owner review; not Owner-approved.**

1. V1 currently enforces one Team per Tenant in `team_onboarding::create_team`; the Tenant-wide Team Owner lookup is therefore equivalent to the owning Team under the supported V1 onboarding path. Keep this as a documented V1 invariant, but do not rely on it silently.
2. Prefer target-Project scoping in `is_project_manager` / `is_manager` by joining `core.project.team_id` to `core.team_member.team_id`. This is future-safe and prevents a later multi-Team implementation from inheriting Tenant-wide manager authority.
3. Do not use a Tenant-level or any-Team `is_admin` flag as a Project-specific authorization bypass once multi-Team Tenants are supported; use a target-Project owning-Team Owner check.
4. The Project Member Owner fallback remains the unresolved business rule. Existing P4-PA decisions say human Project Member roles are deprecated and responsibility-only; the current helper still treats `ProjectMemberRole::is_manager()` as an authorization source. Recommendation: remove Project Member Owner as a general manager grant for AI Role / execution-policy / Team LLM project settings; owning-Team Owner should administer those Project settings. Keep Project Member rows as responsibility/assignment records and explicit machine Project grants only where separately intended.
5. The same channel distinction as DEV-TASK-044 applies: API-key/service/unknown tokens must not inherit owning-Team Owner or Project Manager authority solely through the resolved human principal.
6. No source or test changes until the design and Project Member authority rule are accepted.

## Owner decision — accepted 2026-12-09

The human `project_member.role='owner'` row is **responsibility-only**. It does not grant AI Role, execution-policy, Team LLM project-policy or Project Member administration rights. Those project settings are administered by the owning-Team Owner. This is consistent with the P4-PA decision and the approved Team-owned Project model.

## Acceptance criteria

- [x] Current V1 onboarding enforces one Team per Tenant; SQL helper is not future-safe if this constraint changes.
- [x] Manager helper and principal.is_admin callsites identified in AI Role / AI Policy / Team LLM handlers.
- [x] Project Member Owner authority accepted by Owner.
- [ ] `principal.is_admin` scope and Team membership derivation reconciled for future multi-Team support.
- [x] Design independently reviewed as part of DEV-TASK-044 role-boundary review.
- [x] Owner accepted the role boundary and design direction; child Fix/Test/Review Tasks must be separately activated before execution.

## Boundaries

No source/test/migration changes, PR approval, merge, deployment or release. PR #55 remains open and unmerged.

## Status log

- 2026-12-09: Tenant-wide manager lookup identified during DEV-TASK-043 review; downgraded from P1 to P2 after confirming the supported V1 onboarding flow permits only one Team per Tenant. Schema still permits multiple Teams and the helper remains future-unsafe.
- 2026-12-09: Owner instruction “推进” interpreted narrowly as authorization for read-only investigation/design. No Fix authorized.\n- 2026-12-09: Design Proposal V1 completed. Current V1 single-Team constraint is documented; recommended Project Member Owner becomes responsibility-only and project administration uses owning-Team Owner. Awaiting Owner decision.
