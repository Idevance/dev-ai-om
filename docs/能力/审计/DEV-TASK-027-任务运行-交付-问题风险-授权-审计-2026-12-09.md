# DEV-TASK-027 — TaskRun / Delivery / Issue-Risk Authorization Audit

- Observed: 2026-12-09
- Source: `Idevance/ai-pm`
- Exact source baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Evidence: `migrations/0001_baseline.sql` (squashed schema baseline), `migrations/0013_task_run_event.sql`, `migrations/0054_task_run_cleanup_claim_fencing.sql`, `migrations/0058_external_commit_adoption.sql`; selected Rust application/API modules and tests.
- Method: read-only static source audit. No runtime tests executed in this tranche. No source, schema, database, PR or release changes.
- Status: bounded tranche, not a complete Delivery schema/API reconciliation.

## 1. TaskRun aggregate integrity

The baseline schema provides several meaningful DB-level protections:
- `delivery.task_run` has PK `id`, tenant/project FK `(tenant_id, project_id) -> core.project(tenant_id,id)`, and project/task FK `(project_id,task_id) -> delivery.task(project_id,id)`.
- Partial unique indexes enforce one active delivery Run per Task, one active review Run per Task, and unique attempt numbering per Task/run_kind.
- `lease_client_id` is tenant-bound to `devenv.device(tenant_id,id)`.
- `task_run_failure` has immutable UPDATE/DELETE trigger and composite `(tenant_id,run_id) -> task_run(tenant_id,id)`.

Thus TaskRun itself is more strongly scoped than a simple-FK-only model. The audit must not carry forward a generic claim that TaskRun lacks project/tenant ownership constraints.

## 2. Run repository snapshot gap

`delivery.task_run_repository` has PK `(run_id,repository_id)`, simple FK `run_id -> task_run(id)`, composite FK `(project_id,repository_id) -> project_repository(project_id,id)`, and composite FK `(tenant_id,project_id) -> core.project(tenant_id,id)`.

The constraints do not bind `(run_id,project_id)` to the Run's own `(id,project_id)`. Therefore a row can be internally split between a Run from Project A and a repository from Project B, while satisfying the two separate references (subject to project/tenant constraints). Normal Run dispatch snapshots the Task's repositories for the Run's project, but the DB does not independently encode that equality.

This is a schema-level integrity gap, not evidence that the production dispatcher currently writes inconsistent snapshots.

## 3. TaskRepositoryCommit integrity

`delivery.task_repository_commit` has:
- PK `id`;
- UNIQUE `(task_run_id,repository_id)`;
- composite FK `(project_id,task_run_id) -> task_run(project_id,id)` with ON DELETE RESTRICT;
- composite FK `(project_id,repository_id) -> project_repository(project_id,id)`;
- composite FK `(tenant_id,project_id) -> core.project(tenant_id,id)`;
- CHECK constraints for nonblank/bounded commit SHA, nonnegative changed_files, branch/author lengths, and JSON object/test-array shape.

This is comparatively strong: a Commit row cannot pair a Run and repository from different Projects, and delivery history is protected from Run deletion. However, there is no FK from `(task_run_id,repository_id)` to the corresponding `task_run_repository(run_id,repository_id)` snapshot. The application `submit_delivery` path compensates by expanding the Task's full repository contract, loading Run baselines, rejecting uncontracted repositories and validating each submitted repository against its baseline and Git state. A direct SQL writer could bypass that application pipeline; no such production bypass was established in this tranche.

The manifest view is a derived read model, not a state owner. It derives the latest delivery Run, latest submitted Run, expected writable repository count, actual submitted count and per-repository delivery state. The API layer adds project visibility and tenant predicates through the task join where needed.

## 4. Other Run-associated records

- `task_run_failure`: tenant/run composite FK and DB immutability trigger; `project_id` is not separately bound to the Run's project by a composite FK. The tenant/run pair plus the Run's tenant/project FK provides indirect tenant consistency, but project_id can still be a mismatched same-tenant value at the DB layer.
- `task_run_cleanup`: one row per Run, simple Run FK with ON DELETE CASCADE; cleanup status CHECKs and retry-claim fencing fields. The cleanup record intentionally carries no tenant/project columns.
- `task_run_execution_authorization`: simple FKs for Run, Project, Tenant, principal and optional Interaction; no composite FK binds the authorization's project/tenant to the referenced Run/Interaction. Application authorization and writer checks therefore remain important.
- `task_run_event`: migration 0013 explicitly documents no database FKs as a deliberate cross-aggregate choice; it does have a unique dedupe key and an UPDATE-forbidden trigger. This is an intentional weaker-reference design, not an overlooked missing FK finding.

## 5. Issue / Risk / Blocker API authorization — confirmed guard asymmetry

The Issue/Risk/Blocker API route module applies `require_project_visible(tenant_id, project_id, principal_id)` on project-scoped create and list handlers.

The four ID-scoped mutation handlers do not perform the equivalent project-visibility check:
- `POST /v1/pm/issues/{id}/resolve`
- `POST /v1/pm/issues/{id}/cancel`
- `POST /v1/pm/risks/{id}/mitigate` and `/close`
- `POST /v1/pm/blockers/{id}/clear`

They call application transitions with only the caller's `tenant_id`, object ID and actor. The application service enforces a human-principal gate and queries/locks the object by `id + tenant_id`; it does not receive a project ID or principal membership context. Consequently, a human principal in the same Tenant who is not a member of the target Project is not rejected by a project-membership check on these mutation paths if they possess the object UUID.

This is a concrete authorization guard gap at the REST/application boundary. It is not a cross-Tenant data access path: tenant filtering remains present. Existing application tests prove Agent principals are rejected, but do not test a same-Tenant non-member human. No API-level adversarial test was found in the bounded test inventory.

Create operations have a different, stronger gate: REST project visibility plus the service human-principal gate. They do not show a separate Lead/Approver role gate; whether ordinary Project membership is sufficient for these operational objects is a policy question, but the mutation-path membership omission is not equivalent to that product policy choice.

## 6. Delivery API authorization and read path

- Project delivery aggregation calls `require_project_visible` before reading.
- Task delivery detail calls `require_task_project` before reading.
- Run commit listing in `pm_execution` calls `require_run_project` before querying the tenant-scoped execution read model.
- Project-level aggregation joins the manifest view back to `delivery.task` and applies the tenant predicate; this compensates for the view itself not carrying a tenant column.

These read routes have explicit visibility checks in the inspected handlers. No read-side authorization defect was established in this tranche.

## 7. Findings

| ID | Finding | Priority signal | Confidence / limitation |
|---|---|---|---|
| TRD-01 | TaskRun ownership is DB-enforced with tenant/project and project/task composite FKs; active-run and attempt uniqueness are DB-enforced. | Positive control | High; corrects any broad claim of absent TaskRun scope guards. |
| TRD-02 | TaskRunRepository does not bind its Run ID to its Project ID with a composite FK. | Integrity gap | High for DDL; normal dispatch writer supplies consistent values. |
| TRD-03 | TaskRepositoryCommit has strong project/run/repository/tenant composite constraints and immutable history retention, but no FK to the matching Run repository snapshot. | Positive control + residual gap | High for DDL; submit_delivery validates the snapshot in the normal path. |
| TRD-04 | TaskRun execution authorization has independent Run/Project/Tenant references, not a composite ownership binding. | Integrity gap | High for DDL; complete writer/caller enumeration remains open. |
| IRBA-01 | Issue/Risk/Blocker ID-scoped mutation routes omit project-membership visibility checks; service enforces human principal and tenant-scoped object lookup only. | **High-priority authorization gap** | High for inspected route/service code; no hostile API request was executed. |
| IRBA-02 | Existing Issue/Risk/Blocker tests cover Agent rejection and domain transitions, but not same-Tenant non-member human mutation. | Test coverage gap | High for inspected tests; complete test-tree inventory remains open. |

## 8. Required follow-up

1. Independently review IRBA-01 as a fail-closed authorization defect. Reproduce with two Projects in one Tenant and a human principal who belongs only to the first Project; test resolve/cancel/mitigate/close/clear across the second Project.
2. After separate implementation authorization, enforce the Project visibility/authorization guard for every ID-scoped transition and add route-level regression tests. Do not make this correction under DEV-TASK-027's audit-only scope.
3. Enumerate all writers for TaskRunRepository, TaskRunExecutionAuthorization and TaskRunFailure; compare each with the DB invariants.
4. Inspect TaskRun lifecycle writers, dispatch/recovery/SEM synchronization, run deletion/retention and event-to-Run idempotency as one end-to-end state transition matrix.
5. Complete remaining API-wide DTO parity and full 16-schema reconciliation; obtain independent review before final extraction decisions.

## 9. Conclusion

TaskRun and TaskRepositoryCommit have stronger integrity constraints than a superficial column inventory suggests. TaskRunRepository and execution-authorization records retain composite-binding gaps. More importantly, Issue/Risk/Blocker transition endpoints appear to omit Project membership checks while their create/list counterparts enforce them. This should be prioritized for independent confirmation and then a separately authorized fix.

DEV-TASK-027 remains **In Progress**. This is static evidence only, not a runtime reproduction, independent review, implementation authorization or task closeout.
