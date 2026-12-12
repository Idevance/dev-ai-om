# DEV-TASK-054 — Reconcile ACP-07 Run Re-Authorization Approver Authority

- Task ID: `DEV-TASK-054`
- Parent: DEV-TASK-045 / DEV-TASK-049 / DEV-TASK-051
- Type: DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION
- Status: **In Review**
- Authorization: **Authorized — read-only source/document analysis and proposal only** under Owner instruction “推进” on 2026-12-12; no authorization-policy code changes
- Last Updated: `2026-12-12`
- Owner: AI-PM Owner / Project Control Session
- Execution Links: [Idevance/ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55), HEAD `6f6614853118ff3a4880804742595385aaf342d9`
- Result Directory: `result/DEV-TASK-054/` — create only when durable analysis evidence is produced and archived
- Related Requirements / Work Items / Milestones / WorkPackages: ACP-07; DEV-TASK-045; DEV-TASK-049; DEV-TASK-051; DEV-DECISION-005
- Source baseline: `Idevance/ai-pm` PR #55 HEAD `6f6614853118ff3a4880804742595385aaf342d9`; dev-ai-om main `570fa7bb5d6b18fdc2b2bd6af80b84a39de75e5f`

## 1. Objective

Resolve the recorded authority ambiguity for `POST/DELETE /v1/pm/task-runs/{run_id}/execution-authorization`: determine whether the per-Run ACP-07 deadline re-authorization may be granted by an owning-Team Owner only, or whether any distinct Project Member Owner / Lead / Approver authority is intentionally retained.

## 2. Scope

- Reconcile the Owner-approved DEV-TASK-045/049 rule that Project Member Owner rows are responsibility-only and do not grant Project administration / execution-policy authority.
- Reconcile DEV-TASK-051's positive TrustedHuman test/acceptance path described as “tenant owner / project owner”.
- Inspect the ACP-07 product/design contract, including the original “Lead/Approver” language, the REST handler, application service, repository authorization query and tests.
- Produce a precise role/channel matrix and a recommendation for the Owner to confirm.
- Identify whether the operation is a protected Project execution-policy decision, a per-Run operational decision, or a separately delegated authority; do not infer the answer from legacy code.
- Record any required follow-up implementation/test scope only after the Owner decision.

## 3. Non-goals

- No source-code, test, migration or workflow changes.
- No grant/revoke operation, PR approval/merge, deployment or release.
- No CallerScope redesign; DEV-DECISION-005 remains frozen.
- No expansion of roles or creation of a new Lead/Approver RBAC model.

## 4. Inputs and constraints

- Cognition loaded: KB `docs/cognition/kb.md`, PC `docs/cognition/product-cognition.md`, ProjC `docs/cognition/project-cognition.md`, loading policy `docs/cognition/loading-policy.md`; repository policy `AGENTS.md`.
- DEV-TASK-045 Owner decision: `project_member.role='owner'` is responsibility-only; AI Role, execution-policy, Team LLM project-policy and Project Member administration belong to the owning-Team Owner.
- DEV-TASK-049 implementation removes Project Member Owner as a general Project administration grant.
- DEV-TASK-051 currently accepts a TrustedHuman positive path for “tenant owner / project owner” in ACP-07 grant/revoke.
- ACP-07 design describes the endpoint as “Lead/Approver” but does not, in the inspected excerpt, define the role source precisely.
- DEV-DECISION-005 freezes channel discrimination and TrustedHuman/ExplicitGrant semantics; this Task does not reopen it.

## 4.1 Source findings — verified 2026-12-12

- Historical ACP-07 design `docs/scenarios/s03/ui/acp/smark-pm-s03-acp-slice-design-acp06-07-joint-v1.md` §3.3 says the authorizer is the Project Lead or a specifically authorized Approver.
- The later V1.3.1 continuation design §9.3 repeats “Project Lead; or project explicitly authorized Approver”. Its older A3 implementation model used `project_member.role='owner'` as Lead plus `core.approver_grant` as Approver.
- The Greenfield implementation no longer has that old A3 model: `crates/pm-application/src/approver.rs` now documents that the old Lead/Approver dual track and `core.approver_grant` were removed with migration 0064; the current knowledge-governance helper is active human owning-Team membership.
- Current ACP-07 REST guard in `apps/pm-api/src/pm_runs.rs::ensure_authorization_manager` allows either `ctx.team_role == Some("owner")` (resolved from the target run's Project owning Team) or `core.project_member.role='owner'` via `RunRepo::is_project_owner`. It does not resolve an explicit Approver grant. Its local variable `is_admin` is actually the owning-Team role, not a Tenant Admin.
- DEV-TASK-045/049 Owner-approved rule says Project Member Owner is responsibility-only and does not grant Project administration, including execution-policy administration. Whether a per-Run ACP-07 deadline re-authorization is the same protected administration category has not been explicitly stated.
- DEV-TASK-051's test/acceptance path preserves “interactive tenant owner / project owner”. That implementation contract conflicts with the later Team-wide ownership boundary unless “project owner” is deliberately defined as a narrow ACP-07 Lead exception. No such explicit exception was located in the consulted records.

**Coordinator assessment:** this is a real policy/contract reconciliation item, not proof that the current implementation is automatically wrong. The legacy “Lead/Approver” language cannot be copied literally because the old `approver_grant` source was removed. A narrow owning-Team Owner-only rule is the least expansive fit for a protected Run deadline extension and DEV-TASK-045/049; Project Member Owner should not be treated as a general admin. Owner confirmation is still required before code changes.

### Candidate decision matrix

| Caller | Current PR #55 behavior | Coordinator recommendation (pending Owner) |
|---|---|---|
| TrustedHuman, owning-Team Owner | Allow | Allow |
| TrustedHuman, ordinary owning-Team Member | Deny | Deny for protected deadline re-authorization |
| TrustedHuman, Project Member Owner but not owning-Team Owner | Allow | Deny; responsibility row alone is not authority |
| TrustedHuman, legacy explicit Approver | No current active grant source found | Do not recreate legacy grant/RBAC without a separate design decision |
| ExplicitGrant / API key / service / unknown | Deny (handler + service CallerScope) | Deny |
| Cross-tenant / hidden Run | 404 | 404 |

## 5. Deliverables

1. Source-backed comparison of the four governing records and current implementation.
2. Role × channel × target-resource matrix for ACP-07 grant and revoke.
3. Explicit alternatives and a recommended rule, with exact consequences for existing tests and PR #55.
4. A narrow Owner decision request. Any implementation child Task must be separately activated after the decision.

## 6. Acceptance criteria

- [ ] Distinguish Team Owner from Project Member Owner precisely; no ambiguous “Project Owner” label remains in the recommendation.
- [ ] Determine whether ACP-07 is covered by the existing DEV-TASK-045 decision or requires a specific exception.
- [ ] Confirm channel rules remain DEV-DECISION-005: TrustedHuman only for protected human decisions; ExplicitGrant cannot inherit human authority.
- [ ] Enumerate the minimum tests required for each allowed and denied actor.
- [ ] No code or authorization behavior is changed by this Task.
- [ ] Owner decision is requested and the unresolved implementation gate is explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-045/049 and DEV-TASK-051; ACP-07 design source.
- Risk: incorrectly treating a Project Member responsibility row as an authorization grant would contradict the Owner-approved TEAM-COLLAB boundary; incorrectly removing an explicitly intended per-Run approver would regress ACP-07. This Task exists to avoid either assumption.

## 8. Authorization boundary

- Authorized actions: read-only inspection of authoritative design/code/tests; write this analysis and its evidence to dev-ai-om Task documentation; prepare an Owner decision request.
- Prohibited actions: all ai-pm source/test/migration changes; role/permission changes; PR approval/merge; deployment/release; production/shared DB access.
- Authorization source: Owner instruction “推进” on 2026-12-12, limited to investigation/design and documentation.
- Stop conditions: the final role rule requires Owner confirmation; no implementation is authorized by this Task.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Project Control Session | Registered read-only reconciliation after discovering tension between DEV-TASK-045/049 and DEV-TASK-051; no code changes | ai-pm PR #55 HEAD `6f6614853118ff3a4880804742595385aaf342d9`; ACP-07 design `docs/scenarios/s03/ui/acp/smark-pm-s03-acp-slice-design-acp06-07-joint-v1.md` |

## 10. Status log

Append-only.

- 2026-12-12: Created as **In Progress / Authorized (read-only)** under the Owner's “推进” instruction. Role decision remains an explicit Owner gate.
- 2026-12-12: Source reconciliation completed; Task moved to **In Review / Authorized (read-only)**. Recommendation: limit ACP-07 grant/revoke to an active human owning-Team Owner; do not let a Project Member Owner responsibility row alone grant the protected Run deadline extension. Await the Owner's explicit decision before any code change.

## 11. Completion / closure

This Task may be completed when the analysis and recommendation are delivered; implementation remains prohibited until the Owner confirms the role rule and activates a separate child Task if needed.
