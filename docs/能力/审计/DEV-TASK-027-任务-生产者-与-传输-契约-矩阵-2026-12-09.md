# DEV-TASK-027 Task Producer and Transport Contract Matrix

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- AI-PM source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: bounded trace of Requirement / Milestone / Task / proposed WorkPackage transport and Task creation surfaces. Read-only source inspection.
- Status: **Task producer inventory completed; public REST/MCP contract comparison completed for the bounded surfaces below; exhaustive API-wide compatibility remains open.**

## 1. Executive findings

1. The source baseline has **four physical Task-row creation implementations**:
   - shared application writer `pm_write::create_task`;
   - `ProjectCommand::CreateTask` executor;
   - `ProjectCommand::CreateTasks` executor;
   - approved TaskPlan `materialize_plan`.
2. These implement five business producer paths because `pm_ai::discovery_writeback` and human REST both use the shared application writer, while repository import produces the batch command rather than writing Task rows itself.
3. No production MCP Task-creation tool is registered. MCP exposes Task context/list/claim/execution/reporting, not Task planning or creation.
4. No explicit administrative Task creation producer or `is_administrative` / exception discriminator was found in the inspected Task DTOs and creation paths. Existing production creation paths are delivery-oriented; administrative exceptions in the future WorkPackage model therefore require an explicit new classification/authority design, not inference from actor type or missing links.
5. Task creation is **not funnelled through one shared write service**: the two command executor paths and TaskPlan materializer directly insert `delivery.task`. This is a concrete bypass risk for any future Primary WorkPackage assignment invariant.
6. AI-PM workspace dependencies contain SEM and Artifact SDK clients, but no separately packaged AI-PM public Domain SDK. `kb-pc-contracts` is an internal workspace contract crate for KB/PC/ProjC events and service ports; it is not a general Task/Requirement/WorkPackage SDK.
7. AI-PM does not expose a repository-wide generated OpenAPI contract in the inspected workspace. REST request/response contracts are defined by Axum handlers and serde application structs; frontend API types are separately maintained. Do not claim generated SDK parity.

## 2. Task creation producer inventory

| Producer path | Entry / DTO | Physical writer | Current fields and behavior | Classification |
|---|---|---|---|---|
| Human REST | `POST /v1/pm/tasks`; body is `CreateTaskRequest` | `pm_write::create_task` | Human-principal gate in REST adapter; creates `draft`, revision 1; optional milestone, assignee, role-version, implementation baseline, goal, deliverables and acceptance criteria | Delivery Task |
| AI Discovery decomposition | Approved Discovery writeback; constructs `CreateTaskRequest` | Same `pm_write::create_task` | Creates `draft`; supplies title/description/priority/role version/acceptance criteria; later links approved Requirement revision and dependencies through dedicated services | Delivery Task |
| AI single-command planner | `ProjectCommand::CreateTask` | `PgCommandExecutor::create_task` direct INSERT | Command fields: `project_id/title/description/assignee_id`; creates `draft`, revision 1, initial Task revision and audit/compensation | Delivery Task |
| Cold-start / import batch | `ProjectCommand::CreateTasks` with `TaskDraft[]` | `PgCommandExecutor::create_tasks` direct INSERT | Draft fields: `key/title/description/priority/milestone_key/requirement_key/assignee_role/confidence/evidence`; resolves milestone/Requirement/Agent assignee; unresolved references become findings; pins approved Requirement revision when available | Delivery Task |
| Repository import | `ProjectDraft.tasks[]` → `project_import::propose_import` → `CreateTasks` proposal | Batch command executor above | Import proposal resolves stable milestone key and Requirement key to names/codes before serializing approved command; does not itself insert Task rows | Delivery Task producer / proposal adapter |
| Approved TaskPlan | `POST /v1/pm/task-plans/{id}/materialize`; `MaterializeRequest` | `task_plan::materialize_plan` direct INSERT | Requires approved Plan and approved revision; `PlanTaskDraft` includes key/title/description/acceptance criteria/dependencies/repository IDs/priority/change; creates draft Task with plan revision/key, criteria, verified repository links and dependency edges | Delivery Task |

### 2.1 Shared-writer boundary

`pm_write::create_task` is shared by human REST and Discovery writeback, but it is not the universal Task writer. The command executor's single and batch command handlers issue their own SQL INSERT statements. TaskPlan materialization also inserts directly inside its own transaction.

Therefore, a future WorkPackage Primary assignment check implemented only in `pm_write::create_task` would be bypassed by at least three production write paths (single command, batch command and TaskPlan). The target architecture should converge all delivery Task creation onto a transaction-safe shared application service, or provide an equally strong common transactional port that every writer must call. REST-only validation is insufficient.

### 2.2 Administrative Task classification

The inspected production writer DTOs do not carry an administrative-purpose field, and no dedicated administrative Task creation route/service was found. Existing direct writers create ordinary draft Tasks in delivery planning/execution flows. Tests, fixtures, seed scripts and maintenance SQL that insert Task rows are not production Task producers.

Consequences:

- Do not infer “administrative” from human vs AI actor, absent assignee, absent Requirement, absent Milestone or absent repository.
- Do not silently grandfather new Tasks without a Primary WorkPackage.
- If administrative Tasks are a real product requirement, add a typed purpose/exception with an explicit authorized creation path and audit reason. Until that design exists, the current production Task creation paths should be treated as delivery producers for rollout planning.

## 3. REST contract matrix

### 3.1 Task creation and reads

| Route | Request / response source | Contract fields | Authority / behavior |
|---|---|---|---|
| `POST /v1/pm/tasks` | `pm_writes::create_task_handler` → `CreateTaskRequest` | Request: `project_id?`, `milestone_id?`, `title?`, `description?`, `priority?`, `assignee_id?`, `ai_role_version_id?`, `implementation_baseline_id?`, `acceptance_criteria?`, `goal?`, `deliverables?`. Response: serialized `TaskRow` | Human principal required at REST edge; service creates draft |
| `GET /v1/pm/tasks` | `pm_lists::tasks` → `TaskRow` | `id/code/project_id/milestone_id/title/description/status/priority/assignee_id/revision/ai_role_version_id/planned_end_at/products/latest_run/deps_total/deps_met/product_blocked/created_at/updated_at` | Project/tenant-scoped read projection; includes derived products/run/dependency fields |
| `GET /v1/pm/milestones` | `MilestoneRow` | `id/project_id/name/planned_at/status/revision` | Read projection only |
| `GET /v1/pm/projects/{project_id}/requirements` | `RequirementEntry[]` | Requirement identity/type/priority/lifecycle/timestamps/row revision/current revision and latest revision summary | Project-scoped |
| `GET /v1/pm/requirements/{requirement_id}` | `RequirementDetail` | `requirement: RequirementEntry`, `revisions: RevisionView[]`, `confirmations: ConfirmationView[]` | Project visibility gate |

The Task create request does not carry a WorkPackage ID, a Primary/secondary role, or an administrative exception. The Task response/read DTO likewise does not expose a WorkPackage relation in this baseline.

### 3.2 Requirement lifecycle routes

Routes registered by `pm_requirements::router`:

- `GET/POST /v1/pm/projects/{project_id}/requirements`
- `GET /v1/pm/requirements/{requirement_id}`
- `POST /v1/pm/requirements/{requirement_id}/revisions`
- `PATCH /v1/pm/requirements/{requirement_id}/revisions/{revision_id}`
- `POST /v1/pm/requirements/{requirement_id}/revisions/{revision_id}/submit`
- `POST /v1/pm/requirements/{requirement_id}/revisions/{revision_id}/confirm`
- `POST /v1/pm/requirements/{requirement_id}/revisions/{revision_id}/reject`
- Requirement lifecycle and acceptance-criterion operations are also registered in the same router.

Key serialized shapes:

- `CreateRequirementRequest`: `code/title/description?/requirement_type?/priority?/markdown?/basis_finding_ids?`.
- `RequirementEntry`: `id/project_id/code/title/requirement_type/priority/lifecycle_status/created_at/updated_at/row_revision/current_revision_id/current_version/current_content_hash/latest_revision_id/latest_version/latest_state/latest_submitted_at`.
- `RevisionView`: `id/requirement_id/version/state/content/markdown/summary/content_hash/markdown_version_ref/base_current_revision_id/base_row_revision/submitted_at/basis_finding_ids/created_by/created_by_name/approved_by/approved_by_name/created_at`.
- `ConfirmationView`: immutable decision actor and confirmation facts: `human_principal_id/identity_id/action/reason/source/content_hash/markdown_version_ref/confirmed_at` plus identifiers/display name.

None of these request or response DTOs contains a first-class Accountable Owner or responsibility-assignment history. `created_by`, `approved_by` and `human_principal_id` retain their distinct attribution/decision semantics.

### 3.3 TaskPlan routes and DTOs

The TaskPlan API exposes plan CRUD/revision/approval/materialization/handoff operations under `/v1/pm/projects/{project_id}/task-plans` and `/v1/pm/task-plans/{plan_id}`. Materialization accepts:

- `plan_revision_id?: UUID`
- `task_keys?: string[]`

The approved revision contains `PlanTaskDraft[]` with `key/title/description?/acceptance_criteria[]/depends_on[]/repository_ids[]/priority?/change?`. There is no WorkPackage key, package ID, or Requirement revision binding in this DTO. Materialization uses `plan_revision_id` and `plan_task_key` as traceability anchors, not a WorkPackage assignment.

### 3.4 Frontend TypeScript parity for the bounded domain surfaces

The frontend API types are maintained separately from the Rust serde DTOs. A pinned-source comparison found:

| Surface | Backend contract | Frontend contract | Assessment |
|---|---|---|---|
| Task create | `CreateTaskRequest` supports `project_id/milestone_id/title/description/priority/assignee_id/ai_role_version_id/implementation_baseline_id/acceptance_criteria/goal/deliverables` | `ai-frontend/src/api/pm.ts::createTask` only types `project_id/milestone_id/title/description/priority/assignee_id` | Frontend request type does not expose five backend-supported fields: AI Role version, implementation baseline, acceptance criteria, goal and deliverables |
| Task read | `TaskRow` includes `ai_role_version_id` in addition to Task identity/status/assignment and derived aggregates | `ai-frontend/src/api/types.ts::Task` omits `ai_role_version_id` | Response type is a strict subset of serialized backend DTO |
| Task read documentation | Backend creates new Task with `status='draft'` | `pm.ts::createTask` comment says status fixed `backlog` | Stale frontend comment; code contract should say draft |
| Requirement core entry | `RequirementEntry` identity/lifecycle/CAS/current+latest revision summary | `RequirementCoreEntry` same field family | Bounded fields align |
| Requirement revision | Backend `RevisionView` includes `content` and `basis_finding_ids` in addition to markdown/summary/hash/revision attribution | `RequirementCoreRevision` omits `content` and `basis_finding_ids` | Frontend intentionally models the rendered projection, but it is not a lossless response DTO |
| Requirement confirmation | Backend `ConfirmationView` includes optional `identity_id` | `RequirementCoreConfirmation` omits `identity_id` | Frontend omits an optional audit identity field |
| Milestone read | `MilestoneRow`: `id/project_id/name/planned_at/status/revision` | `workspace-view.ts::Milestone`: same six fields | Match |
| TaskPlan draft | `PlanTaskDraft`: `key/title/description?/acceptance_criteria/depends_on/repository_ids/priority/change` | `task-plans.ts::PlanTaskDraft`: same field family | Match for inspected draft fields; neither side carries WorkPackage identity |

The Task frontend create helper currently omits optional backend capabilities from its compile-time request contract. This is not a server rejection defect because the backend fields are optional; it is a parity/feature-surface gap. The stale `backlog` comment is especially misleading because the backend hardcodes `draft`.

## 4. MCP contract matrix

The registered MCP surface was inspected in `crates/pm-mcp/src/server.rs` and `tools.rs`.

| Tool | Input DTO | Task / domain effect |
|---|---|---|
| `pm_get_task_context` | `project_id, task_ref` | Read Task fields, latest linked Requirement revision content and Milestone JSON; cross-project Task → NotFound |
| `pm_list_tasks` | `project_id` plus filters/paging as defined by tool args | Read ready Tasks and latest queued Run |
| `pm_claim_task` | project/task/client arguments and lease context | Claims an existing Task for execution; does not create it |
| `pm_get_run_context` | project/run/lease token/generation | Read execution contract |
| `pm_report_progress`, `pm_submit_result` and related execution tools | Run-bound progress/result payloads | Update execution/delivery lifecycle, not Task planning creation |
| `pm_submit_technical_design` | `project_id/task_ref/idempotency_key/fixture/summary` | Creates an inbound event and analysis work; not a Task create |
| `pm_get_submission_status` | `event_id` | Read submission processing/proposals |

No `pm_create_task`, `pm_create_tasks`, `pm_create_work_package` or Requirement-owner mutation tool is registered in the inspected server. MCP therefore is not a current independent Task creation producer. The Task context response is a read projection, not a complete serialization of all Task relations: it returns one latest linked Requirement revision and the optional Milestone; it does not return every pinned Requirement revision, TaskPlan revision, responsibility assignment or WorkPackage because the latter does not exist in the baseline.

## 5. Event and SDK contracts

### 5.1 Outbox

The field-level KB/PC/ProjC wire event matrix is already recorded in [IDEVANCE Outbox Contract and Delivery Readiness Audit](IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md). It covers all 16 event types, declared payload fields, real producer evidence, registered handler and mismatch findings. This report does not duplicate that matrix.

The important cross-check for WorkPackage readiness is that no WorkPackage event contract or producer exists at this baseline. Existing event registration must not be interpreted as WorkPackage support. Known mismatches (undeclared `task_ref`, `source_ref`, `error_detail`), missing first-party producers, stub consumers and persisted-version enforcement gap remain unchanged and must be fixed under a separately authorized implementation task.

### 5.2 SDK boundary

The AI-PM Cargo workspace includes internal application/domain crates and external service SDK clients:

- `idevance-sem-sdk` — SEM execution client.
- `idevance-sem-protocol` — SEM-owned protocol DTO dependency.
- `idevance-artifact-client` / `idevance-artifact-contract` — Artifact Service client and API contract.
- `kb-pc-contracts` — internal KB/PC/ProjC service/event contract crate.

No dedicated public AI-PM SDK crate for Task, Requirement, Milestone or WorkPackage is present in the inspected workspace manifest. Therefore there is no published AI-PM SDK DTO surface to compare for these objects at this baseline. The relevant compatibility surfaces are REST serde DTOs, MCP tool JSON Schemas, internal `ProjectCommand` serde payloads, event contracts and separately maintained frontend TypeScript API types.

This is an explicit absence finding, not a recommendation to create a shared Domain SDK. Any future public client package requires a separate API/versioning decision and must not take domain ownership away from AI-PM.

## 6. Target-model compatibility gaps

| Target capability | Current transport / writer support | Gap |
|---|---|---|
| Requirement Accountable Owner | No field in Requirement create/read/revision/confirmation DTOs; no assignment API | Requires typed responsibility assignment contract and history |
| WorkPackage aggregate | No REST/MCP DTO, route, table or event | Entirely target-only |
| Requirement `realizes` WorkPackage relation with pinned revision | Task can link Requirement revision; WorkPackage does not exist | Do not repurpose Task→Requirement relation |
| WorkPackage decomposition DAG | No WorkPackage relation DTO/API | Target-only; cycle prevention must be transactional |
| Milestone `contributes_to` WorkPackage | Milestone currently read/list/adjust/sign only | Add typed relation without changing Milestone identity |
| Task Primary WorkPackage | No field in REST CreateTaskRequest, TaskRow, TaskDraft, ProjectCommand or PlanTaskDraft | Additive compatibility required across every writer |
| Explicit administrative Task exception | No purpose/exception field or dedicated producer found | Requires explicit authorization and audit semantics |
| MCP Task context expansion | Task + latest Requirement content + Milestone only | Optional read-only WorkPackage/Owner summary later; no new MCP mutation authority implied |
| Outbox | No WorkPackage event family | Only add after complete producer/consumer/schema/version/replay gates |

## 7. Implementation-readiness sequence

This is a compatibility and rollout recommendation, not implementation authorization.

1. **Contract design first:** define typed WorkPackage and responsibility DTOs, relation identifiers, revision references, error semantics and versioning. Preserve existing REST response shapes additively.
2. **Shared transaction boundary:** introduce one application-level delivery Task creation service accepting a typed creation context and enforcing Primary WorkPackage assignment; route human REST, Discovery, command single/batch, repository import and TaskPlan through it.
3. **Additive transport evolution:** add optional WorkPackage assignment to REST create/update/read, ProjectCommand single/batch payloads, TaskDraft/import proposal, PlanTaskDraft/materialization and TaskRow/read projections. Keep legacy rows nullable during rollout.
4. **Administrative exception decision:** if required, add a dedicated purpose/exception type and authorized path; do not use nullable WorkPackage as implicit exception.
5. **MCP remains read-only for this domain:** if execution context needs more information, extend `pm_get_task_context` with bounded read-only package/responsibility summaries only after privacy/authorization and payload budget review.
6. **Events later:** define WorkPackage event contracts only after producer/consumer ownership, field schema, event version, validation and replay tests exist.
7. **Observe then enforce:** upgrade all producers, measure unassigned new delivery Tasks, then enable the Primary invariant. No guessed backfill.

## 8. Evidence index

All source links are pinned to AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`:

- [Workspace manifest](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/Cargo.toml)
- [REST route and handler for Task create](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_writes.rs)
- [Task REST route registration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_lists.rs)
- [CreateTaskRequest and application DTOs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/mod.rs)
- [Shared Task creation writer](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task.rs)
- [ProjectCommand payload](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-domain/src/command.rs)
- [TaskDraft import contract](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-domain/src/import.rs)
- [Command executor Task writers](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/executor.rs)
- [TaskPlan DTO and materializer](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/task_plan.rs)
- [Repository import proposal adapter](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_import/proposal.rs)
- [Discovery writeback adapter](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-ai/src/discovery_writeback.rs)
- [Task read DTO](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/rows.rs)
- [MCP server tool surface](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-mcp/src/server.rs)
- [MCP tool argument schemas](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-mcp/src/tools.rs)
- [Requirement API routes and DTOs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_requirements.rs)
- [Requirement domain/application DTOs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/requirement.rs)
- [Internal KB/PC/ProjC event contracts](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/kb-pc-contracts/src/events.rs)

No source, database, migration, runtime configuration, API, MCP, frontend or PR was modified by this audit.


## 9. Additional source anchors for frontend parity

- [Frontend Task and Requirement types](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/ai-frontend/src/api/types.ts)
- [Frontend Task create/read API](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/ai-frontend/src/api/pm.ts)
- [Frontend Requirement REST contract types](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/ai-frontend/src/api/requirements.ts)
- [Frontend Milestone DTO](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/ai-frontend/src/api/workspace-view.ts)
- [Frontend TaskPlan DTOs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/ai-frontend/src/api/task-plans.ts)
