# DEV-TASK-176 — Product, Project Info, Execution and WorkPackage route extraction, Phase 2N

- Status: **PARTIAL — SOURCE-PINNED ROUTE / AUTHORIZATION / SIDE-EFFECT EXTRACTION**
- Provider: `Idevance/ai-pm`
- Pinned provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Source tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Central IVP observed blob: `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`
- No central IVP or Backend implementation changes are made by this report.

## 1. Evidence and limits

This phase deepens Product CRUD/membership/lifecycle/links, Project Info, Execution read routes, and WorkPackage routes. Evidence is handler/router source at the pinned provider HEAD. It does not claim runtime behavior beyond the inspected source. Application service internals are only described where the handler/source explicitly exposes them; lock order, transaction isolation and complete DTO schemas remain open where not inspected.

No Backend source, schema, migration, database, frontend, protocol or deployment artifact changed. No tests, SQL execution, runtime API probes, OpenAPI, CI or deployment were run.

## 2. Pinned source files

| File | Blob |
|---|---|
| `apps/pm-api/src/products.rs` | `8843abdf731c587807d7ed54aa0f20555ef05a33` |
| `apps/pm-api/src/project_info.rs` | `f97d02512bd475d6d5a775f0cf8b7c010fc2cace` |
| `apps/pm-api/src/pm_execution.rs` | `9362a362492341b16f87d8fe81d67431eea4bf60` |
| `apps/pm-api/src/pm_work_packages.rs` | `2ff6a1b6dd463ca84822c7f7af1465a349138f8a` |

## 3. Product routes

### Route census

- `GET, POST /v1/pm/teams/{team_id}/products`
- `GET /v1/pm/products/{product_id}`
- `GET, POST /v1/pm/products/{product_id}/members`
- `DELETE /v1/pm/products/{product_id}/members/{principal_id}`
- `POST /v1/pm/products/{product_id}/members/{principal_id}/appoint-owner`
- `POST /v1/pm/products/{product_id}/members/{principal_id}/demote-owner`
- `POST /v1/pm/products/{product_id}/lifecycle`
- `GET, POST /v1/pm/products/{product_id}/links`
- `POST /v1/pm/product-links/{link_id}/end`
- `GET /v1/pm/projects/{project_id}/products`
- `GET, POST /v1/pm/products/{product_id}/tasks`
- `POST /v1/pm/products/{product_id}/tasks/{task_id}/execution-binding`
- `GET, POST /v1/pm/products/{product_id}/work-packages`

### Request / response facts visible in handlers

- Product create body: `{name:string, description?:string}`; returns 201 Product profile.
- Product list returns `{items:[...]}`; Product profile returns Product object.
- Member add body: `{principal_id:UUID}`; returns `{added:true}`. Remove returns `{removed:true}`; appoint/demote return their corresponding boolean result objects.
- Lifecycle body contains `action`; full accepted action enum and transition matrix are delegated to `product::set_product_lifecycle` and remain to be extracted.
- Product↔Project link create body: `{project_id:UUID}`; returns 201 `{id}`. End returns `{ended:true}`.
- Product task listing accepts shared `page/size` paging query and returns the common paged response. Product task create accepts `CreateProductTaskRequest` and returns 201 `ProductTaskRow`.
- Execution binding body: `{project_id:UUID}`; success returns `{project_id}`.

### Authorization boundary

- Module-level contract comments define Team membership as the Product-wide read/create boundary, and Product membership as the Owner/lifecycle/appointment authority. Product membership rows are not interchangeable with Team membership.
- Team-scoped create/list first invokes `guard_team`; product operations derive `CallerScope` from server-authenticated `auth_mode`.
- Product task list/create requires Product membership.
- Product Task execution binding has two independent visibility gates: Product membership and Project membership. Either missing/invisible side is normalized to 404, preventing cross-side existence disclosure.
- Project Product list requires Project visibility, then queries Product links/profile/task counts.
- Product↔Project link operations pass server-derived audit actor and caller scope into the application service. Exact owner/role matrix and DB atomicity require service-level extraction.

### Error/status behavior

Product errors are mapped by `api_err`: validation → 400 `{message}`; conflict → 409 `{message}`; selected stable rule rejections → 403 `{message}`; product-member-not-found → 404; other rule rejections → 409 `{code,message}`; DB error → 500 `{message:"internal error"}`. Execution binding maps missing Task/Project/inactive link to 404, already bound and not Product-owned to 409, DB failure to internal error. Several simple membership/link operations return 200 rather than 204.

## 4. Project Info

### Routes

- `GET /v1/pm/projects/{project_id}`
- `PATCH /v1/pm/projects/{project_id}`

PATCH body is `UpdateProjectInfoRequest`; exact fields are defined outside this handler and remain open in this phase. Both operations first call `project_visible`; invisible/missing is 404. The source comment explicitly distinguishes ordinary metadata edit from protected lifecycle operations: metadata update is allowed to an owning-Team effective member under the current visibility/channel model; close/delete/reopen remain Team Owner-gated in `project_lifecycle`.

Success returns Project Info with 200. Domain errors map NotFound→404, Validation→400, DB→500 using `{message,error:"project_info_failed"}`. Visibility lookup failure returns 500 with a visibility-check message. Update passes server-derived audit actor to `update_project_info`; transaction and audit atomicity require service extraction.

## 5. Execution read routes

All routes are GET-only in this module:

- `GET /v1/pm/projects/{project_id}/waiting`
- `GET /v1/pm/projects/{project_id}/execution-overview`
- `GET /v1/pm/projects/{project_id}/run-events?limit=`
- `GET /v1/pm/projects/{project_id}/agents`
- `GET /v1/pm/tasks/{task_id}/collaboration`
- `GET /v1/pm/task-runs/{run_id}/execution-authorization`
- `GET /v1/pm/task-runs/{run_id}/commands`
- `GET /v1/pm/task-runs/{run_id}/continuation`
- `GET /v1/pm/task-runs/{run_id}/commits`

Project routes require Project visibility. Task collaboration requires Task→Project visibility. Run routes first resolve tenant-scoped Run→Project, then require Project visibility; missing Run/cross-tenant/invisible are 404. This is a read projection surface, not an execution command or authorization-grant endpoint.

Response shapes are mostly JSON projections: waiting/overview/collaboration are returned as serialized application values; events, agents, authorizations, commands, continuations and commits are wrapped as `{items}`. Run events accepts `limit`, parses integer and defaults to 100 when absent or invalid; handler does not show an explicit maximum clamp. Other collections have no handler-level pagination in this module. Errors use shared `ApiResult/ApiError` mapping. Exact DTO schemas, SQL ordering, pagination ceilings and query cost are delegated to `execution_read` and remain open.

## 6. WorkPackage routes

### Route census

- `GET /v1/pm/work-packages/{work_package_id}`
- `POST /v1/pm/work-packages/{work_package_id}/revisions`
- `POST /v1/pm/work-packages/{work_package_id}/realizes`
- `POST /v1/pm/work-packages/{work_package_id}/tasks/{task_id}`
- `DELETE /v1/pm/work-packages/{work_package_id}/tasks/{task_id}`
- `POST /v1/pm/work-packages/{work_package_id}/evidence`
- `POST /v1/pm/work-packages/{work_package_id}/evaluations`
- `POST /v1/pm/work-packages/{work_package_id}/reopen`

WP create/list additionally live under Product:
- `POST /v1/pm/products/{product_id}/work-packages`
- `GET /v1/pm/products/{product_id}/work-packages`

### Root scope and lifecycle

The WorkPackage root anchor is Product, not Project. The module resolves WP→Product and then requires Product membership; missing, cross-tenant and invisible WP are normalized to 404. Old Project-scoped create route is explicitly retired. Product list is paginated `page/size`, ordered by created_at descending; create returns 201 `{work_package:view}`.

### Request and response facts

- Revision create accepts a JSON object containing `markdown`, optional `change_reason`, required integer `expected_aggregate_revision`, and `criteria` deserialized as `OutcomeCriterionInput[]`; success returns `{revision:{id,revision_no}}`.
- Realizes pin accepts typed `RealizesPin`; success 200.
- Task assign accepts JSON (handler reads optional `reason`), prechecks Task existence within caller tenant, then delegates to primary-task assignment; success 200.
- Task unassign directly deletes the association in a DB transaction, inserts `governance.audit_log` in the same transaction, and returns 204. Zero deleted rows returns 404; audit failure prevents commit.
- Evidence accepts JSON deserialized to `RecordEvidenceRequest` after server overwrites `work_package_id`; success `{evidence_id}`.
- Evaluation requires integer `expected_aggregate_revision`, optional `operation_id` defaulting to `"evaluation"`; success `{evaluation:view}`.
- Reopen requires integer `expected_aggregate_revision`, optional reason defaulting to empty string; success 200.
- WP detail returns `{work_package:view,criteria:[...]}`.

### Important implementation observations

- Revision, evaluation and reopen use optimistic aggregate revision input; conflict/state semantics are delegated to application services and require exact error mapping extraction.
- Evaluation's `operation_id` is an explicit operation identity but this handler alone does not establish idempotency guarantees.
- Task assignment prechecks Task existence at the API layer because the service path does not do that check; missing Task becomes 404 rather than an FK-derived 500.
- Task unassignment is one explicit example where relation deletion and audit insertion are in the same transaction.
- WorkPackage evaluation/reopen are deterministic/controlled conversions according to module comments; formal milestone acceptance/SignAcceptance is explicitly outside this module and must not be inferred from these routes.

## 7. Cross-domain conclusions

1. Product is a distinct ownership root and the WorkPackage aggregate anchor; it is not a synonym for Project.
2. Product↔Project link does not by itself collapse their authorization boundaries. Execution binding explicitly requires both Product and Project visibility.
3. Project metadata edit and Project lifecycle are intentionally different authority levels.
4. Execution endpoints in this module are read projections; Run commands/continuations/commits listed here are read ledgers, not commands.
5. WorkPackage's aggregate revision checks and evaluation operation ID are visible at the REST boundary, but exact concurrency/idempotency guarantees require service/database extraction.
6. Error response shapes remain heterogeneous across modules: Product has its own mapper; Project Info has `{message,error}`; Execution/WorkPackage use shared `ApiError`.

## 8. Remaining work

- Extract Product service functions for exact membership/owner role matrix, lifecycle transitions, Product↔Project link invariants, lock ordering, audit transaction and status/error details.
- Extract Project Info DTO fields and service transaction/audit semantics.
- Extract `execution_read` DTOs, query pagination/order/limits and exact SQL.
- Extract WorkPackage service/evaluation concurrency, idempotency, transition guards, evidence provenance and transaction behavior.
- Continue remaining REST modules, then consolidate all route registrations into one method/path/handler/request/response/status/error/auth/paging/idempotency/transaction matrix.
- Reconcile MCP independently against `IVP-AI-PM-MCP-001`.
- Reconcile findings with central IVP only as implementation inventory; this report is not protocol acceptance.

## 9. Verification / change boundary

- Provider HEAD inspected: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- Central IVP was not modified; observed blob `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`.
- Documentation-only change in `Idevance/dev-ai-om`.
- No Backend source/schema/migration/database/frontend/protocol/deployment change.
- No tests, SQL, runtime API probes, OpenAPI, CI or deployment run.

**Conclusion:** Phase 2N adds a source-pinned partial extraction for Product, Project Info, Execution read projections and WorkPackage routes. It is not runtime validation, not an IVP protocol update, and not DEV-TASK-176 completion.
