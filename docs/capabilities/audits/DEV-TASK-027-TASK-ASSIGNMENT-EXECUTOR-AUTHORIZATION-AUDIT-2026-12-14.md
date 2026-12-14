# DEV-TASK-027 — Task Assignment / Executor Authorization Audit

- Date: 2026-12-14
- Audit type: **Read-only source and test-source trace**
- AI-PM baseline: `Idevance/ai-pm` master @ `44bd2be64838032f409708d817d80c7959c0ded3`
- Runtime / tests: **NOT EXECUTED**. Test source only.
- Authorization: Existing DEV-TASK-027 read-only audit; documentation writes in `dev-ai-om` only.
- Scope: Task assignee write paths, TaskReady dispatch preconditions, executor eligibility checks and project Agent registry semantics. This is distinct from the earlier Task creator/assignee responsibility identity audit, which distinguished attribution from assignment but did not trace target eligibility end-to-end.

## 1. Executive result

**Finding TA-01 — candidate source-level assignment/eligibility contract gap; independent review required.**

The ordinary Task create/update service accepts `assignee_id` and persists it without validating that a `dev_agent` assignee is active, has a project Agent authorization row, or is eligible for the Task's Project. The DB FK only establishes that the referenced `core.principal` exists.

The later TaskReady worker has two materially different paths:

- If `assignee_id` is already non-NULL, it trusts that value and skips `resolve_role_assignee`.
- If `assignee_id` is NULL and an `ai_role_version_id` exists, it calls `resolve_role_assignee`, which enforces the role version's Project/enabled state and selects only active `dev_agent` principals with a current-project `ai.project_agent_member` row and non-revoked tenant capability.

The Run claimability check then verifies only that the assigned principal's `kind = 'dev_agent'`; it does not repeat the active-principal, project Agent membership, capability, or role-version checks.

Thus the auto-resolution path is qualified, while a manually preassigned `dev_agent` bypasses those same qualification predicates. The source establishes that such a Task can pass the assignee-specific claimability gate if the principal row exists and has kind `dev_agent`; whether it can reach a production executor under every Runner/SEM deployment path requires separate end-to-end/runtime evidence and is **NOT VERIFIED**.

This report does not assume that human assignees are invalid for all business purposes. Existing contract evidence says a human assignee is not an executable assignee and is denied by the Run claimability gate. The precise policy question is whether every executable `dev_agent` assignee must also be active and authorized in the Task's Project.

## 2. Assignment write paths

### 2.1 REST Task creation

At the pinned baseline, `CreateTaskRequest` exposes optional `assignee_id` (`crates/pm-application/src/pm_write/mod.rs`, blob `14b9800e11350b8ae908c8bf9ed50ddf34bc55f3`, lines 128–155).

`pm_write::create_task` (`crates/pm-application/src/pm_write/task.rs`, blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a`, lines 6–53 and 79–110) validates the target Project and validates optional AI Role version / Implementation Baseline anchors. It binds `req.assignee_id` directly into the `delivery.task` INSERT. No principal kind, active-state, tenant, `ai.project_agent_member`, or capability validation is performed for the assignee.

The REST adapter (`apps/pm-api/src/pm_writes.rs`, blob `d4621c011e431d8cd61702d9430e9937ae58cc6f`, lines 182–201) requires a human decision context and Project visibility for the Task's Project. These checks authorize the **caller and target Project**; they do not validate the separate principal named by `assignee_id`.

### 2.2 REST Task update

`UpdateTaskRequest` also exposes optional `assignee_id` (same `pm_write/mod.rs` blob, lines 180–211). `pm_write::update_task` (`task.rs` blob above, lines 173–226 and 258 onward) writes `req.assignee_id` in the Task UPDATE under a Task row lock and revision CAS. It does not validate the target principal's kind, active status, tenant, Project Agent membership or capability.

The REST adapter (`apps/pm-api/src/pm_writes.rs`, blob `d4621c011e431d8cd61702d9430e9937ae58cc6f`, lines 204–223) calls `require_task_project` to authorize the caller against the Task's existing Project before calling the service. It does not validate the newly supplied assignee against that Project.

The inspected public REST write paths therefore protect the caller's authority over the Task, but do not establish the eligibility of the assignment target.

## 3. Database constraint boundary

The squashed baseline `migrations/0001_baseline.sql` (blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`) defines:

- `core.principal`: `id`, `kind`, `display_name`, `is_active`; no tenant column (around lines 1222–1229).
- `delivery.task.assignee_id`: nullable UUID (around lines 1680–1705).
- `task_assignee_id_fkey`: `assignee_id → core.principal(id)` only (around lines 8434–8438).

Migration `0041_agent_registry.sql` (blob `7b13d0e128acacdf41f4fd06e2ffce251554c05e`) defines `ai.project_agent_member` with independent FKs to tenant, Project and principal, and primary key `(project_id, principal_id)`. It is the Project-level Agent authorization relation. The Task assignee FK is not composite with this relation and does not require membership in it.

The schema therefore guarantees principal existence only. It does not guarantee that an executable assignee is active or authorized for the Task's Project.

## 4. TaskReady / automatic assignment contrast

`TaskReadyHandler` in `crates/pm-infrastructure/src/outbox_handlers.rs` (blob `d6f5c0b2379d078c3a8b4ab42333cdc21c4a2477`) reads `status`, `assignee_id`, `ai_role_version_id` and `tenant_id` under the Task row lock (around lines 72–87).

At lines 103–120:

- `Some(assignee_id)` is accepted directly; the handler does not call the resolver.
- Only `None + Some(ai_role_version_id)` invokes `ai_roles::resolve_role_assignee`.

The resolver (`crates/pm-application/src/ai_roles.rs`, blob `80aa8fc4dc50cee4096c61f651ca066e2b26aa6b`, lines 374–424) is substantially stricter. Its SQL requires:

1. the Role Version belongs to the specified tenant and Project;
2. the Project Role is enabled;
3. a non-revoked `ai.ai_executor_capability` row for the tenant and role key;
4. `core.principal.kind = 'dev_agent'` and `is_active = true`;
5. a matching `ai.project_agent_member` row for the same Project and principal.

This is a positive control showing that the system already has an explicit predicate for qualified executable assignees, but that predicate is applied only when resolving a previously unassigned Task.

## 5. Run claimability boundary

`claimability_assessment` in `crates/pm-application/src/run_dispatch/policy.rs` (blob `4bf0423408051eb6e79f92202a8ef2d3c5d1bc85`, around lines 179–190) implements the `no_executor_assignee` gate with:

`SELECT (p.kind = 'dev_agent') FROM delivery.task t JOIN core.principal p ON p.id = t.assignee_id WHERE t.id = $1`

It does not include `p.is_active`, `ai.project_agent_member`, `ai.ai_executor_capability`, or an AI Role version/project-enabled predicate.

The MCP execution adapter resolves a Project executor principal via `authz::resolve_project_executor` after caller membership authorization, then calls the Run claim path. The inspected claim entry points pass project/task scope and an audit actor to `claim_core`; the assignee-specific claimability check does not compare the selected Project executor principal ID to `delivery.task.assignee_id`. The execution identity relationship between the Project executor, Task assignee and actual Runner/SEM client is therefore not fully bound by this predicate. Exact production execution consequences remain **NOT VERIFIED**; this is a source-level identity-binding question for independent review, not a claim that cross-Project code execution has been reproduced.

## 6. Intended semantics and existing test evidence

The source and design evidence distinguishes:

- Human Task assignment can exist as a business assignment, but a human principal is not an executable assignee; the Run claimability gate rejects it because its kind is not `dev_agent`.
- The AI Role auto-resolution path intentionally selects only qualified Project Agent members with active principal and capability.
- The REST Task update/create authorization is about the caller's right to modify the Project Task, not the eligibility of the target assignee.

Relevant test-source evidence (not executed):

- `apps/pm-api/tests/pm_writes.rs` (blob `015e35b1e37763f32bfbec16d944046d735a25b5`) has positive Task create/update cases, including assignment to the bootstrap Project developer; it has no inspected negative case for an inactive, non-member or cross-Project `dev_agent` assignee.
- `crates/pm-application/tests/ai_role_dispatch.rs` (blob `acd092ea813d589d6b94d5b26f01c7c15857dafa`) tests resolver qualification: only human members → no executor; disabled role → no executor; cross-Project Role Version → no resolution; capability revoked → no resolution; and registry/project Agent membership positive cases.
- `crates/pm-infrastructure/tests/outbox_handlers.rs` (blob `5e00695cfea5ef13cbc28962b096cae13b3726d6`) tests unassigned/no-role and successful auto-resolution. It does not test a preassigned but inactive/non-member `dev_agent` bypassing the resolver.
- `crates/pm-mcp/tests/caller_ctx.rs` (blob `47f30db8404b29574f8be64cc2e04bf8c3d002c3`) verifies caller membership and Project executor resolution, but the inspected assertions do not establish equality between the Task's assignee and the resolved Project executor.

No tests were executed.

## 7. Candidate finding and bounded impact

**TA-01 — Executable Task assignee eligibility is not enforced consistently across assignment producers.**

Confirmed source facts:

1. REST create/update persist an arbitrary existing principal ID as `assignee_id`, without target eligibility validation.
2. TaskReady accepts any preexisting non-NULL assignee without invoking the qualified Role resolver.
3. The Run claimability predicate checks only `principal.kind='dev_agent'`, not active state or Project Agent authorization.
4. The automatic resolver applies all those qualification predicates, demonstrating a stricter policy on one producer path.
5. DDL only enforces principal existence.

Not established:

- That an inactive/non-member assignee has successfully received a production Run.
- That a client from another Project can claim or execute the Task.
- That the current Worker/Runner/SEM identity chain has no independent restriction outside the inspected AI-PM paths.
- Whether product policy intentionally treats `assignee_id` as a display/organizational assignment distinct from the actual executor principal.

Severity is **not assigned** pending independent review of the intended assignment contract and the actual execution identity chain. Do not classify this as a confirmed cross-tenant access or arbitrary code-execution vulnerability.

## 8. Required independent review

Independently determine:

1. Whether all executable Task assignees must satisfy the same active + Project Agent membership predicate as `resolve_role_assignee`, or whether manual assignment intentionally permits other principal kinds / external identities.
2. Whether TaskReady's preassigned-assignee fast path is intentionally trusted, and what authorization invariant is supposed to validate it.
3. Whether the Run claim / MCP / Runner / SEM path binds the actual executor to the Task assignee, and whether that identity is the Project's resolved Agent or any authorized Project executor.
4. Whether the absence of `is_active` and `project_agent_member` in `claimability_assessment` is deliberate defense-in-depth layering or a missing eligibility check.
5. Whether REST create/update, Discovery writeback, TaskPlan materialization, RepoImport and other Task producers share the same assignment semantics.
6. Inspect tests for inactive, non-member, cross-Project and human assignee cases; do not execute tests.
7. Pin exact source blobs and line ranges; separate source reachability from runtime/deployment claims.

No remediation is authorized by this report.

## 9. Boundary

This is a bounded source/test-source audit at AI-PM `44bd2be6`. No implementation source, API, schema, migration, tests, CI, branch or PR was modified. No tests, services, database queries or runtime reproductions were executed. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation only.
