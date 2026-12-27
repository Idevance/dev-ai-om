# DEV-TASK-176 — Project, Task, Execution, Run and Delivery extraction (Phase 2D)

- Date: 2026-12-27
- Status: **PARTIAL — CORE EXECUTION ROUTE INVENTORY AND SELECTED HANDLER CONTRACTS**
- Provider source HEAD: 05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Source tree: d921bcd3d26a71cc758bd1e843af254c222acc13

## 1. Scope and source evidence

Inspected these provider modules at the pinned source commit:

| Module | Blob |
|---|---|
| pm_lists.rs | c7f5203ce1a97dc962105434c5680376b0063a9f |
| project_lifecycle.rs | 5c0fcd9fbf484bb7e52ac9d7333a964f2a3dae4a |
| project_info.rs | f97d02512bd475d6d5a775f0cf8b7c010fc2cace |
| pm_tasks.rs | 7630d2181f168b858b6034905ba1ad931f8cd6c2 |
| pm_execution.rs | 9362a362492341b16f87d8fe81d67431eea4bf60 |
| pm_runs.rs | 351468f869b745f0fc45e71699e07357eb16e1f6 |
| pm_delivery.rs | d6da48f8b9d568f69ee945165c9e04f9a4625b9c |
| task_dependencies.rs | 3dd64c310dd1763549d4ca8ce6e834d8e8f57281 |
| task_products.rs | e618c72715a3ce3b7bdcc571e00e1da7463357ba |
| pm_work_packages.rs | 2ff6a1b6dd463ca84822c7f7af1465a349138f8a |
| task_repositories.rs | 9f0a6fffcd5295fbebf7e97de872822728574ae7 |

This phase does not claim complete DTO/error/state extraction for every listed route. It records exact route registrations and selected handler-level semantics; remaining details are explicitly marked below.

## 2. Route inventory

### 2.1 Project and general PM lists / writes

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/projects | projects |
| POST | /v1/pm/projects | create_project_handler |
| GET | /v1/pm/principals | principals |
| GET | /v1/pm/requirements | requirements |
| GET | /v1/pm/tasks | tasks |
| POST | /v1/pm/tasks | pm_writes::create_task_handler |
| PATCH | /v1/pm/tasks/{task_id} | pm_writes::update_task_handler |
| GET | /v1/pm/milestones | milestones |
| GET | /v1/pm/approvals | approvals |
| POST | /v1/pm/approvals/{approval_id}/decide | pm_writes::decide_handler |
| GET | /v1/pm/decisions | decisions |
| GET | /v1/pm/audit-logs | audit_logs |
| GET | /v1/pm/requirements/{requirement_id}/revisions | revisions |
| POST | /v1/pm/projects/{project_id}/tasks/mark-ready | pm_writes::mark_tasks_ready_handler |
| GET | /v1/pm/projects/{project_id} | project_info::get_handler |
| PATCH | /v1/pm/projects/{project_id} | project_info::update_handler |
| POST | /v1/pm/projects/{project_id}/close | close_handler |
| POST | /v1/pm/projects/{project_id}/reopen | reopen_handler |
| DELETE | /v1/pm/projects/{project_id} | delete_project_handler |

### 2.2 Task read, schedule, transitions and readiness

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/tasks/{task_id} | task_detail |
| GET | /v1/pm/tasks/{task_id}/revisions | task_revisions |
| PATCH | /v1/pm/tasks/{task_id}/schedule | set_task_schedule |
| POST | /v1/pm/tasks/{task_id}/transitions | task_transition |
| GET | /v1/pm/projects/{project_id}/dependency-graph | dependency_graph |
| GET | /v1/pm/projects/{project_id}/execution-readiness | execution_readiness |
| GET, POST | /v1/pm/tasks/{task_id}/dependencies | list_handler, add_handler |
| DELETE | /v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id} | remove_handler |

### 2.3 Task–Product, acceptance, traceability and repository bindings

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/tasks/{task_id}/products | list_handler, add_handler |
| DELETE | /v1/pm/tasks/{task_id}/products/{product_id} | withdraw_handler |
| GET, POST | /v1/pm/tasks/{task_id}/product-acceptances | list_acceptances_handler, record_acceptance_handler |
| GET | /v1/pm/tasks/{task_id}/traceability | traceability_handler |
| GET, POST | /v1/pm/tasks/{task_id}/repositories | list_handler, bind_handler |
| DELETE | /v1/pm/tasks/{task_id}/repositories/{repository_id} | unbind_handler |

### 2.4 Task Runs and execution monitoring

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/task-runs | task_runs |
| GET | /v1/pm/task-run-cleanups/needs-human | cleanup_needs_human |
| GET | /v1/pm/task-runs/summary | task_runs_summary |
| GET | /v1/pm/task-runs/{run_id} | task_run_detail |
| GET | /v1/pm/task-runs/{run_id}/events | task_run_events |
| POST, DELETE | /v1/pm/task-runs/{run_id}/execution-authorization | grant_authorization_handler, revoke_authorization_handler |
| GET | /v1/pm/projects/{project_id}/waiting | project_waiting |
| GET | /v1/pm/projects/{project_id}/execution-overview | project_execution_overview |
| GET | /v1/pm/projects/{project_id}/run-events | project_run_events |
| GET | /v1/pm/projects/{project_id}/agents | project_agents |
| GET | /v1/pm/tasks/{task_id}/collaboration | task_collaboration |
| GET | /v1/pm/task-runs/{run_id}/execution-authorization | list_run_authorizations |
| GET | /v1/pm/task-runs/{run_id}/commands | list_run_commands |
| GET | /v1/pm/task-runs/{run_id}/continuation | list_run_continuations |
| GET | /v1/pm/task-runs/{run_id}/commits | list_run_commits |
| POST | /v1/pm/task-runs/{run_id}/cancel | cancel_run_handler |

### 2.5 Delivery and WorkPackage

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/tasks/{task_id}/delivery | list_handler |
| GET | /v1/pm/projects/{project_id}/delivery | project_handler |
| GET | /v1/pm/work-packages/{work_package_id} | get_work_package |
| POST | /v1/pm/work-packages/{work_package_id}/revisions | create_wp_revision |
| POST | /v1/pm/work-packages/{work_package_id}/realizes | pin_realizes |
| POST, DELETE | /v1/pm/work-packages/{work_package_id}/tasks/{task_id} | assign_task, unassign_task |
| POST | /v1/pm/work-packages/{work_package_id}/evidence | record_evidence |
| POST | /v1/pm/work-packages/{work_package_id}/evaluations | run_evaluation |
| POST | /v1/pm/work-packages/{work_package_id}/reopen | reopen_work_package |

The former Project-scoped WorkPackage create route is explicitly retired in source comments; creation now belongs to Product scope and is registered in products.rs as POST /v1/pm/products/{product_id}/work-packages. This is an important stale-route check for central IVP historical entries.

## 3. Handler-level contract findings

### 3.1 Owner-scope and visibility rules

- Project visibility is server-derived and rechecked for project/task/run reads; inaccessible or cross-tenant project/task/run identifiers commonly collapse to 404.
- Task visibility is no longer uniformly Project-scoped. The current pm_tasks::require_task_visible resolves the Task owner: Product-owned (including unbound Product Tasks) uses Product membership; Project-owned uses Project visibility. The schema invariant described by source is owner_product_id XOR owner_project_id.
- WorkPackage is Product-owned; its read/write handlers resolve the Product and require Product membership. Historical Project ownership semantics must not be carried forward.
- Task–Product and Task–Repository routes share the task owner/project visibility boundary before application operations.

### 3.2 Dependency contract

- GET dependencies returns the dependency graph.
- POST body includes depends_on_task_id, optional required_condition, and optional required_deliverable_ref.
- POST success is 201.
- Self-dependency, non-pending Task, duplicate edge, cross-project edge and cycle map to 409 conflicts; invalid condition maps to 400; missing Task maps to 404.
- DELETE requires a non-empty reason query parameter; missing reason is 400. Successful removal returns 204. This is a reasoned/audited removal, not an unqualified unlink.

### 3.3 Task–Product and acceptance

- Task–Product POST accepts product_id and optional scope; create returns 201.
- DELETE withdrawal requires ?reason= and returns 204. Historical link rows are retained as withdrawn records.
- Product must be in a normal/active business state for a new link; duplicate link is 409.
- Product acceptance POST requires product_id, task_revision_id, and result; optional fields include condition_scope, evidence_ref, source and note. Defaults are product_specific and human.
- accepted_by is derived from authenticated audit actor, not accepted from request body. Revision mismatch is 409; successful acceptance returns 201 with acceptance id. Missing required revision is rejected by DTO extraction.
- Traceability is a separate read projection.

### 3.4 Task–Repository binding

- POST body {entries:[{repository_id,write_access?,base_ref?,role?,path_scope?}]}.
- Binding is idempotent; when optional values are omitted, existing values are retained (per module contract comment).
- Only verified repository records are eligible for execution snapshot; unverified repository conflict is surfaced as 409.
- DELETE unbind is idempotent and returns 204.
- Missing Task/Repository returns 404; repository not in Project is 409; invalid role/validation is 400.

### 3.5 Execution and Run

- Project waiting, overview, run-events and agent endpoints require Project visibility.
- Run-level read endpoints resolve Run → Project and apply Project visibility; missing, cross-tenant or inaccessible Run is 404.
- Cleanup escalation list requires project filter and Project visibility; default limit is 50.
- Project run-events default limit is 100 (additional query fields and bounds still need extraction).
- Execution authorization is a protected human decision: the handler requires a human decision context before disclosing run/role details; manager is tenant admin or Project Owner. The source documents independent audit and expiry semantics for reauthorization; it does not mutate the original deadline.
- Run cancellation is a separate Project lifecycle handler and needs its own complete transition/state extraction.

### 3.6 Project lifecycle

- Close and delete require owning-Team Owner; unauthorized/invisible Project is returned as 404.
- Close accepts optional {reason} and defaults to project_closed; delete accepts optional {reason} and defaults to project_deleted.
- Close response includes project_id, status and counts of queued/active runs cancelled and imports finalized.
- Already-closed and already-deleted map to 409; missing Project 404; DB error 500.
- Project close is not a simple status flip: source calls the archive application service, which coordinates run cancellation, credential revocation and import finalization.
- Project info PATCH has 404 NotFound, 400 Validation and 500 DB error mapping; exact patch DTO fields remain to be extracted.

### 3.7 Delivery

- Task delivery requires Task → Project resolution and Project visibility; returns manifest rows and total.
- Project delivery returns items, total and summary counts for delivered, partial, missing and no_contract.

## 4. IVP reconciliation implications

- The current provider surface includes many execution routes not represented in the central IVP's short §2 family summary. Add them only after the consolidated exact route table is complete and reviewed.
- DEV-TASK-140 history must be reconciled with current owner split: Product-owned Task may be unbound from an execution Project; Project-owned Task remains Project-scoped. One generic Task visibility rule would be inaccurate.
- Project lifecycle, Task lifecycle, Run cancellation and execution authorization are distinct commands with different guards; do not collapse them into a generic task update.
- WorkPackage creation is Product-scoped; old Project-scoped create route is retired.
- Dependency removal and Task–Product withdrawal require reasons and retain audit/history; Task–Repository unbind is documented as idempotent 204. Do not infer all DELETE routes have identical semantics.
- Route registrations and handler behavior are source inventory only, not approved interface contract. No central IVP change is proposed in this phase.

## 5. Remaining extraction work

- Complete exact DTO fields, status/error branches and query bounds for all routes in the 11 modules.
- Follow pm_writes handlers for project/task create/update/mark-ready/approval decisions and extract event/command transaction behavior.
- Follow application services and repositories for locking, idempotency, concurrency, audit and state transition details.
- Extract TaskRun list/detail/event pagination and project agent/collaboration response DTOs.
- Reconcile every current route with IVP §§2/7/8 and identify historical-only, retired and unimplemented rows.
- Extract frontend generated contract and actual consumer call sites independently.
- Runtime probes, database tests and CI remain unrun.

## 6. Verification and boundaries

- All listed source files were fetched at the pinned source HEAD; blob SHAs are recorded in §1.
- No Backend source, schema, migration, database, central protocol, PR, deployment or release was modified.
- No tests, runtime probes or CI were run.
