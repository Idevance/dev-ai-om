# DEV-TASK-176 — Identity, Team, Project and Task route contract extraction, Phase 2M

- Status: **PARTIAL — SOURCE-PINNED ROUTE / AUTHORIZATION / ERROR EXTRACTION**
- Provider: `Idevance/ai-pm`
- Pinned provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Source tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Source files are pinned by blob SHA in §2.
- Central IVP current blob at inspection: `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`
- HCI-01 accepted Backend HTTP design baseline is unrelated to these existing domain surfaces; this phase does not amend or approve the central IVP.

## 1. Scope and evidence boundary

This phase starts the provider-wide per-route extraction outside Goal-chat. It covers principal self/admin operations, Team membership, Project membership and lifecycle, Task reads/schedule/manual completion, Task↔Repository binding, Task dependencies, and Task↔Product association/acceptance. Product CRUD and Project info are included in the census but not deep-extracted in this phase.

Evidence is source inspection at the pinned provider HEAD. It is not runtime evidence. No Backend source, schema, migration, database, frontend, central protocol, or deployment artifact was changed. No tests, SQL execution, API probes, OpenAPI generation, CI or deployment were run.

## 2. Pinned source inventory

| Source | Blob |
|---|---|
| `apps/pm-api/src/principals.rs` | `6ece325f661c2f5dcd67bf4346d64dcfb3a4dcd1` |
| `apps/pm-api/src/team_members.rs` | `7612507b72785d6ea59fe803083d9d8f2714a136` |
| `apps/pm-api/src/products.rs` | `8843abdf731c587807d7ed54aa0f20555ef05a33` |
| `apps/pm-api/src/project_members.rs` | `53d6a60759d62e6d0152d96ae52966e1b0ec722c` |
| `apps/pm-api/src/project_lifecycle.rs` | `5c0fcd9fbf484bb7e52ac9d7333a964f2a3dae4a` |
| `apps/pm-api/src/project_info.rs` | `f97d02512bd475d6d5a775f0cf8b7c010fc2cace` |
| `apps/pm-api/src/pm_tasks.rs` | `7630d2181f168b858b6034905ba1ad931f8cd6c2` |
| `apps/pm-api/src/pm_execution.rs` | `9362a362492341b16f87d8fe81d67431eea4bf60` |
| `apps/pm-api/src/task_repositories.rs` | `9f0a6fffcd5295fbebf7e97de872822728574ae7` |
| `apps/pm-api/src/task_dependencies.rs` | `3dd64c310dd1763549d4ca8ce6e834d8e8f57281` |
| `apps/pm-api/src/task_products.rs` | `e618c72715a3ce3b7bdcc571e00e1da7463357ba` |
| `apps/pm-api/src/pm_work_packages.rs` | `2ff6a1b6dd463ca84822c7f7af1465a349138f8a` |

## 3. Principal identity surface

### Routes and DTO

- `GET /v1/pm/me`: returns server-authenticated principal identity, activation/admin flags, tenant/team role, provider/subject/auth_mode, team profile, membership list and derived `onboarding_required`.
- `PATCH /v1/pm/principals/{principal_id}`: body `{is_active:boolean}`; returns `{id,is_active}`.

### Authorization and side effects

- `GET /me` is deliberately the self-service path available to an inactive principal; it does not call the active-principal gate again.
- PATCH requires `TrustedHuman` auth mode and `caller.is_admin`; then updates only a target principal in caller's tenant. Cross-tenant or missing target is returned as 404.
- Deactivation is soft: principal row remains because audit history references it.
- `/me` derives team and onboarding state from active membership rows, not merely the principal's tenant anchor. Membership read failure is currently defaulted to an empty list in this handler, which can make the response appear as onboarding-required; this is an observed fail-open-to-onboarding presentation behavior, not a grant of access.

### Status/error

PATCH: 403 `interactive human session required` or `tenant admin required`; 404 `principal not found`; 500 `internal error`. The response is a small endpoint-specific JSON envelope.

## 4. Team membership

### Route inventory

- `GET /v1/pm/teams/{team_id}/members`
- `POST /v1/pm/teams/{team_id}/members`, body `{principal_id,role}`
- `GET /v1/pm/teams/{team_id}/members/{principal_id}`
- `DELETE /v1/pm/teams/{team_id}/members/{principal_id}`
- `PATCH /v1/pm/teams/{team_id}/members/{principal_id}/role`, body `{role}`
- `POST /v1/pm/teams/{team_id}/leave`

### Authorization

- List requires active Team membership and TrustedHuman; all active members can read roster.
- Member detail requires TrustedHuman plus Team Owner.
- Add/role/remove require Team Owner; leave targets the caller and does not require Owner.
- Role authority is the live `core.team_member.role` row, not JWT role claims. `caller.is_admin` is resolved per request from DB and is documented as Team Owner.
- Last Owner cannot be demoted, removed or leave. Add only accepts role `member`; Owner appointment is via role PATCH. Role values are `owner|member`.

### Transaction / audit

All writes use a common repository `apply_change` transaction. Source comments specify: lock `core.team` first to serialize Team membership changes; then snapshot/authorize actor and target; then apply membership writes and `governance.tenant_audit_log` rows. Audit failure rolls back the transaction. Exact SQL statement ordering and DB isolation still require application repository extraction/runtime verification.

### Error envelope

- 403 for `TEAM_OWNER_REQUIRED`, `OWNER_REMOVE_OWNER`, `TRUSTED_HUMAN_REQUIRED` (message envelope).
- 404 `MEMBER_NOT_FOUND`.
- 400 `ROLE_MUST_BE_MEMBER`.
- 409 for other rule rejections such as duplicate membership / last-owner protection; response includes `{code,message}`.
- Project ownership dependency can return 409 `PROJECT_OWNER_DEPENDENCY`.
- DB failure returns 500 `{message:"internal error"}`.

## 5. Project membership

### Routes and DTO

- `GET /v1/pm/projects/{project_id}/members`
- `POST /v1/pm/projects/{project_id}/members`, body `{principal_id}`
- `DELETE /v1/pm/projects/{project_id}/members/{principal_id}`
- `POST /v1/pm/projects/{project_id}/owner-transfer`, body `{new_owner_principal_id}`

### Authorization semantics

- Authoritative grants are `core.project_member` rows; JWT claims do not grant membership.
- Project visibility differs by server-side CallerScope: TrustedHuman uses owning-Team membership; ExplicitGrant uses explicit Project membership.
- Invisible/cross-tenant Project is normalized to 404.
- All administrative writes require TrustedHuman before mutation. Agent functional rows are bootstrap-owned and cannot be granted/revoked through this API.
- Target human must be a tenant member. Project Owner is obtained through explicit ownership transfer, not ordinary member grant.
- Revocation takes effect on the next request because membership is re-read.

### Error / audit

Read and write errors are mapped to 403, 404, 409 or 500; conflict response uses `{code,message}`, forbidden/not-found use `{message}`. The application operation `apply_member_change` receives a server-derived audit actor and performs grant/revoke/transfer. Exact transaction lock order and audit rollback semantics require deeper application service extraction; not inferred from handler.

## 6. Project lifecycle and Run cancellation

### Routes and DTO

- `POST /v1/pm/projects/{project_id}/close`, optional body `{reason?}`; default reason `project_closed`.
- `POST /v1/pm/projects/{project_id}/reopen`, no body.
- `DELETE /v1/pm/projects/{project_id}`, optional body `{reason?}`; default `project_deleted`.
- `POST /v1/pm/task-runs/{run_id}/cancel`, optional body `{reason?}` (handler tail not included in this phase's deep extraction).

### Authorization / transitions

Close, delete and reopen require owning-Team Owner under server-derived CallerScope; non-owner/invisible is 404. Product Owner or Product↔Project business link is not an authorization edge. Close finalizes queued Runs and in-flight Imports, releases capacity, and invokes active Run cancellation according to the cross-process cancellation protocol. Delete is soft terminal `status=deleted`, excluded from normal visibility/listing and non-recoverable. Reopen is closed → active; deleted is not reopenable.

### Response / errors

Close returns project ID/status and counts for queued Runs cancelled, Imports finalized and active Runs cancelled. Delete returns status deleted plus the same counts. Reopen returns active. Repeated close returns 409 `ALREADY_CLOSED`; repeated delete returns 409 `ALREADY_DELETED`; reopen of a non-closed project returns 409 `NOT_CLOSED`; missing/invisible returns 404; DB failure 500.

The close/delete aggregate operation delegates to application archive services. The exact DB transaction and external worker side-effect boundary are not fully extracted here; source comments distinguish DB terminalization from worker-side release.

## 7. Task read, schedule and manual completion

### Routes

- `GET /v1/pm/tasks/{task_id}`
- `GET /v1/pm/tasks/{task_id}/revisions`
- `PATCH /v1/pm/tasks/{task_id}/schedule`
- `POST /v1/pm/tasks/{task_id}/transitions`
- `GET /v1/pm/projects/{project_id}/dependency-graph`
- `GET /v1/pm/projects/{project_id}/execution-readiness`

### Ownership split and visibility

Task ownership is resolved from `delivery.task.owner_product_id XOR project_id`:
- Product-owned Task (including unbound Product Task) requires Product membership.
- Project-owned Task requires Project visibility.
- Missing/cross-tenant/invisible is 404.
The API handler is documented as the unique app-layer owner-resolution point reused by task write and Task↔Product routes.

### Read/schedule semantics

Task detail returns different read models for Product-owned and Project-owned Tasks. Project-owned details include traceability, dependencies, repositories, acceptance criteria, approvals and audit history; Product-owned uses ProductTaskRow. Revision history returns `{items,stale_active_runs}`.

Schedule accepts `TaskScheduleRequest`, delegates to task_read service and returns `{task}`. Product-owned Task without Project execution context is rejected with 409 rather than treated as an internal error.

### Manual completion

Body `{to,reason,expected_revision?}`; only `to="completed"` is accepted and nonblank reason is mandatory. Handler resolves Task visibility and calls `manual_complete_task` with server-derived audit actor. Success returns `{task_id,status:"completed",revision}`. Revision mismatch returns 409 `revision_conflict` with expected/actual revisions. Rejected state transition returns 409 `transition_rejected` and detail. The application command is the authority for state-machine and human-only completion enforcement; this handler's source alone does not prove the exact DB lock/isolation sequence.

## 8. Task ↔ Repository binding

- `GET /v1/pm/tasks/{task_id}/repositories`
- `POST /v1/pm/tasks/{task_id}/repositories`, body `{entries:[{repository_id,write_access?,base_ref?,role?,path_scope?}]}`
- `DELETE /v1/pm/tasks/{task_id}/repositories/{repository_id}`

Task must be Project-owned and visible through the Project boundary in this route family. Cross-tenant/non-member/missing Task is 404. POST returns the complete binding list; DELETE returns 204, including idempotent missing binding. Application service validates repository is in Project and verified; unverified status is 409 `REPOSITORY_NOT_VERIFIED:<status>`; invalid role/validation is 400; task/repository missing is 404; DB failure 500. Write calls carry server-derived audit actor. Source comments identify this API as the sole repository-binding write path and execution denies unbound repositories.

## 9. Task dependencies

- `GET /v1/pm/tasks/{task_id}/dependencies`
- `POST /v1/pm/tasks/{task_id}/dependencies`, body `{depends_on_task_id,required_condition?,required_deliverable_ref?}`
- `DELETE /v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id}?reason=...`

Task must be visible through its Project; missing/cross-tenant/non-member is 404. POST returns 201 and the dependency graph. DELETE requires nonblank `reason`, returns 204. Conditions/deliverable references are validated by application service. Errors include 400 invalid condition; 404 Task missing; 409 `SELF_DEPENDENCY`, `TASK_NOT_PENDING`, `DUPLICATE_DEPENDENCY`, `CROSS_PROJECT_DEPENDENCY`, `DEPENDENCY_CYCLE`. Removal is reasoned/audited, not a silent toggle. Exact cycle-check transaction and lock ordering remain to be extracted from service implementation.

## 10. Task ↔ Product, acceptance and traceability

- `GET/POST /v1/pm/tasks/{task_id}/products`
- `DELETE /v1/pm/tasks/{task_id}/products/{product_id}?reason=...`
- `GET/POST /v1/pm/tasks/{task_id}/product-acceptances`
- `GET /v1/pm/tasks/{task_id}/traceability`

Task visibility is ownership-aware: Product-owned Task uses Product member access; Project-owned Task uses Project visibility. Product must be in normal/active state for new association; inactive/abandoned status is 409. Withdrawal requires nonblank reason and is soft/history-preserving. Product acceptance request requires `product_id,task_revision_id,result`, optional `condition_scope,evidence_ref,source,note`; defaults are `product_specific` and `human`. Accepted-by identity is derived from authenticated actor, not caller input. Stale/non-current Task revision is 409; missing Task/Product is 404; nonhuman or nonmember acceptance is 403. Acceptance creates a 201 response with ID. Traceability is a read projection.

## 11. Cross-domain observations

1. **Authorization is domain-specific and server-derived.** Team membership, Project membership, Product membership, and owning-Team Project lifecycle are distinct. Product↔Project links do not grant Project administration.
2. **Visibility is not write authority.** A visible Project/Task may still require TrustedHuman for administration or explicit Owner role.
3. **Task owner split is material.** Product-owned Task routes cannot assume Project membership; Product-owned unbound Task has no Project execution context.
4. **Error envelopes are not globally uniform.** Some modules return `{message}`; others `{code,message}`; ApiError-backed modules use the shared support mapping. Clients must follow per-surface contracts, not assume one global envelope.
5. **Destructive-looking operations have different semantics.** Team member remove deletes membership row; Project member revoke removes a grant; Task-Product withdrawal preserves a withdrawn row; Project delete is soft terminal; Task-Repository unbind returns idempotent 204.
6. **Audit is part of authorization-governed mutation.** Team membership explicitly rolls back on audit failure; several other handlers pass audit actor into application services, but exact atomicity must be verified in those services.

## 12. Remaining work

- Deep-extract Product CRUD/member/owner/link routes and Project info/visibility route.
- Extract exact application transaction, lock, audit and SQL behavior for Project membership, lifecycle, Task transition, Task dependency and repository binding.
- Deep-extract Task Execution/Run and WorkPackage routes, including pagination, DTO/error/status, side effects and idempotency.
- Extract Team onboarding, Customers, AI principal and other identity-adjacent modules.
- Continue the remaining provider REST modules and then build a single normalized cross-domain contract matrix.
- Reconcile implementation inventory against central IVP without treating this report as protocol approval.
- Reconcile MCP separately against `IVP-AI-PM-MCP-001`.

## 13. Verification and change record

- Documentation only in `Idevance/dev-ai-om`.
- No provider source/schema/migration/database changes.
- No frontend or central protocol changes.
- No tests, SQL, runtime route probes, OpenAPI, CI or deployment run.
- Provider HEAD remains `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- Central IVP was not modified; current inspected blob remains `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`.

**Conclusion:** Phase 2M adds a source-pinned, partial route/auth/error extraction for identity, Team, Project and Task surfaces. It is implementation inventory only; it is not runtime validation, a protocol update, or DEV-TASK-176 completion.
