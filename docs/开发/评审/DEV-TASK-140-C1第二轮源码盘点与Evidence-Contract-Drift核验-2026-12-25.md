# DEV-TASK-140 — C-1 第二轮源码盘点与 Evidence Contract Drift 核验（2026-12-25）

## 1. 结论摘要

本报告是 C-1 的第二轮、精确 HEAD 源码盘点；不是完整 C-1 census，也不是独立评审。

实现基线经 GitHub 最新提交重新核验：`Idevance/ai-pm/master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`。本轮只读，没有对 ai-pm 写入。

本轮确认五个影响设计的事实：

1. 当前 `delivery.task.project_id` 是必填；`owner_project_id` / `owner_product_id` 尚未进入当前实现。REST DTO 虽允许 project_id 缺省，但应用服务会拒绝缺省值。
2. 当前 WorkPackage 是 Project-rooted：根表、成员关系、Requirement/Milestone 链接、结果判据、证据、评估、Milestone Acceptance、追溯和 Defect 引用均携带 Project 身份。当前 `work_package_task` 通过复合 FK 强制 Task 与 WorkPackage 同 Project，因此跨 Project Task 组合目前在数据库层不可表示。
3. 当前至少有三类正式 Task 创建路径：REST/Discovery 共用 `pm_write::create_task`；命令执行器批量创建直接 INSERT；已批准 TaskPlan 的 `materialize_plan` 直接 INSERT。后两者不会自动经过同一应用服务，未来 Owner/Project 规则必须统一覆盖。
4. 当前 Task Product beneficiary 关联不仅是展示关系：它参与 Run Claim 的 Product 生命周期门禁，也参与 Task Completed 的 Product Acceptance 门禁。若 `task_product` 目标语义只保留 beneficiary，是否继续承担这两种门禁必须显式裁决。
5. Evidence Contract Drift 不止是字段命名差异：证据登记接受调用方传入的 evidence ID/hash/authority status；评估阶段仅以“存在未失效证据”作为支持条件；评估映射的 receipt 字段虽存在于 DDL，但当前 writer 没有写入。Milestone Acceptance 证据写入也直接保存调用方输入，没有 adapter receipt 验证。

## 2. Task 物理模型与创建写入者

### 2.1 物理根表

- `migrations/0001_baseline.sql`（blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`）定义 Project-scoped Task 根表，`project_id NOT NULL`。
- `migrations/0050_task_code.sql`（本轮 search 命中；待 C-1 最终 DDL 表逐约束核验）给 Task 增加 code，并按 Project 生成存量 code/新 code。
- 当前 `crates/pm-application/src/pm_write/task.rs`（blob `d8b5a91117a3b9140b919295e22bb67264d6e17a`）的 `create_task` 首先将 `req.project_id: Option<Uuid>` 解包；缺省即返回 `NotFound("unknown project")`。因此 DTO optional 不是 Product-native Task 能力。
- 当前 `crates/pm-application/src/task_read.rs`（blob `eb9543832497a5601a581cb8c332390311f27bc9`）的 Task Detail Row 把 `project_id` 建模为非空 `Uuid`，SQL 直接读取 `delivery.task.project_id`。
- 在当前 pinned HEAD 的代码搜索中未找到 `owner_project_id` 或 `owner_product_id` 实现字段/迁移。

### 2.2 已确认的正式创建路径

| 路径 | 代码事实 | 兼容影响 |
|---|---|---|
| REST `POST /v1/pm/tasks` | `pm_lists.rs` 注册；handler 检查 Project 可见性，再调 `pm_write::create_task`；服务要求 Project 存在 | 只能创建 Project-scoped Task |
| Discovery 写回 | `crates/pm-ai/src/discovery_writeback.rs` 调用 `pm_write::create_task`，并创建 draft Task | 需确认输入 Project 来源及 Product-native 任务是否允许由该流程生成 |
| 命令 `CreateTasks` | `command_executor/executor.rs` 内部直接 INSERT `delivery.task`，同时创建 Task Revision、Requirement/依赖等 | 绕过 `pm_write::create_task`；必须统一 Owner XOR / tenant / Project 绑定规则 |
| TaskPlan `materialize_plan` | `task_plan.rs` 在批准 Plan Revision 后直接 INSERT `delivery.task`，并写验收标准、仓库和依赖 | 这是独立正式化写路径；TaskPlan 当前是 Project-rooted，不能把它误当 Product-native 创建 |
| 测试/脚本/种子 | 多处 SQL 直接种子 Task | 需要与生产写入者区分；保留兼容夹具并补充新 Owner 夹具 |

本轮未完成全仓 INSERT/UPDATE 的逐调用方分类。Run、Review、Interaction、Checkpoint、Outbox、Archive、Cleanup 等命中的 `INSERT/UPDATE delivery.task*` 多为执行状态、快照或历史记录写入，不应与 Task 根对象创建混为一类。

## 3. WorkPackage 当前物理模型：跨 Project 不可表示

### 3.1 迁移表族

以下是本轮直接读取的 migration DDL；所有列出的表均由对应 migration 定义 Project 作用域。计数为当前 WorkPackage 领域相关新增表，不含 Task 原有表。

| Migration | 新建表 | 数量 |
|---|---|---:|
| 0068 `work_package_domain` | `work_package`, `work_package_revision`, `work_package_outcome_criterion`, `work_package_requirement`, `work_package_decomposition`, `work_package_milestone`, `work_package_task`, `requirement_responsibility`, `work_package_responsibility` | 9 |
| 0070 `work_package_evidence_evaluation` | `work_package_evidence`, `work_package_evidence_invalidation`, `work_package_outcome_evaluation`, `work_package_outcome_evaluation_criterion`, `work_package_outcome_evaluation_evidence` | 5 |
| 0071 `work_package_milestone_acceptance` | `milestone_acceptance_revision`, `milestone_acceptance_criterion`, `milestone_acceptance`, `milestone_acceptance_evidence` | 4 |
| 0072 `work_package_traceability` | `wp_criterion_upstream_ref`, `wp_criterion_decomposition_ref`, `task_criterion_delivery_ref` | 3 |
| 0073 `defect_triage` | `defect_ref`, `defect_triage` | 2 |
| **合计** |  | **23** |

0074 `milestone_acceptance_signing` 不新增表；它给 `milestone_acceptance_evidence` 增加 `criterion_key`，给 `milestone_acceptance` 增加 `command_payload_hash`。

### 3.2 关键复合约束

- 0068 `delivery.work_package.project_id NOT NULL`，WorkPackage 根唯一键、Revision、Outcome Criterion 和关联表均以 `tenant_id + project_id` 为范围。
- 0068 `delivery.work_package_task` 的 Task FK 为 `(project_id, task_id) → delivery.task(project_id, id)`，并对 WorkPackage 使用 `(tenant_id, project_id, work_package_id)` FK；这在 DB 层强制同 Project。
- 0068 `work_package_requirement` 指向同 Project Requirement；`work_package_milestone` 指向同 Project Milestone；`work_package_decomposition` 的父子包均在同 Project。
- 0070 Evidence / Invalidation / Evaluation / Criterion Result / Evaluation Evidence 全部含 `project_id NOT NULL`，其 FK 与唯一键继续使用 Tenant+Project。
- 0071 Milestone Acceptance 四表全部 Project-scoped；Acceptance Evidence 也要求 Project。
- 0072 的 `task_criterion_delivery_ref` 用 `(project_id, task_id)` 指向 Task；其 Task Criterion、WorkPackage 和 Outcome Criterion 同样受 Project 约束。
- 0073 `defect_ref.task_id` 虽可空，但 Task FK 仍为 `(project_id, task_id) → delivery.task(project_id, id)`；`task_criterion_id` 也 Project-scoped。

因此，当前 WorkPackage 不仅根表 Project-scoped，整条成员、追溯、结果、验收和缺陷引用链都不能表达“一个 Product-owned WorkPackage 汇集多个 Project 的 Task”。目标设计需要对 23 张表逐张定义 Owner Product、来源 Project、执行 Project、跨 Project 复合键和历史 provenance，不能只把根表 `project_id` 改成 nullable。

### 3.3 WorkPackage API 当前授权

- `pm_work_packages.rs`（blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`）的创建、读取、修订、realizes、Task assignment、Evidence、Evaluation、Reopen 都按 Project 可见性处理。
- Task assignment handler 先读取 Task 的 `project_id`，不等于 WorkPackage Project 即返回 not found。
- `pm_traceability.rs`（blob `5a07c707007c8dec92f25270f759caec1d4f6980`）的三种保存入口通过 Task/WorkPackage Project 解析与 Project 可见性校验。
- `pm_milestone_acceptance.rs`（blob `bee51d6a32435fa52822263ece4a4f29a9147d82`）通过 Milestone Project 解析与 Project 可见性校验。

## 4. Task REST / MCP 路由盘点（已核验子集）

### 4.1 Task REST

| Method | Path | Handler / guard | 当前分类 |
|---|---|---|---|
| GET | `/v1/pm/tasks` | `pm_lists::tasks` | Project 过滤列表 |
| POST | `/v1/pm/tasks` | `pm_writes::create_task_handler` | Project-owned 创建；人类入口 |
| PATCH | `/v1/pm/tasks/{task_id}` | `pm_writes::update_task_handler` | `require_task_project`；Project-scoped 编辑 |
| GET | `/v1/pm/tasks/{task_id}` | `pm_tasks::task_detail` | `require_task_project` |
| GET | `/v1/pm/tasks/{task_id}/revisions` | `pm_tasks::task_revisions` | `require_task_project` |
| PATCH | `/v1/pm/tasks/{task_id}/schedule` | `pm_tasks::set_task_schedule` | `require_task_project` |
| POST | `/v1/pm/tasks/{task_id}/transitions` | `pm_tasks::task_transition` | `require_task_project`；状态机 |
| GET/POST | `/v1/pm/tasks/{task_id}/dependencies` | `task_dependencies` | Project graph / same-Project |
| DELETE | `/v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id}` | `task_dependencies` | Project graph / same-Project |
| GET/POST | `/v1/pm/tasks/{task_id}/products` | `task_products` | 当前 Task 必须可解析 Project |
| DELETE | `/v1/pm/tasks/{task_id}/products/{product_id}` | `task_products` | 当前 Task 必须可解析 Project |
| GET/POST | `/v1/pm/tasks/{task_id}/product-acceptances` | `task_products` | 当前 Task 必须可解析 Project；Product Member + Human service guard |
| GET | `/v1/pm/tasks/{task_id}/traceability` | `task_products` | Project-scoped Task traceability |
| GET/POST | `/v1/pm/tasks/{task_id}/repositories` | `task_repositories` | Project repository binding |
| DELETE | `/v1/pm/tasks/{task_id}/repositories/{repository_id}` | `task_repositories` | Project repository binding |
| PUT/DELETE | `/v1/pm/tasks/{task_id}/policy-override` | `ai_team_policies` | Project manager guard |
| GET | `/v1/pm/tasks/{task_id}/delivery` | `pm_delivery` | Project execution delivery |
| GET | `/v1/pm/tasks/{task_id}/review-findings` | `pm_acceptance` | Project review/Run provenance |
| GET | `/v1/pm/tasks/{task_id}/criterion-verdicts` | `pm_acceptance` | Project criterion + review Run |
| GET | `/v1/pm/tasks/{task_id}/review-approvals` | `pm_acceptance` | Project review authority |
| GET | `/v1/pm/tasks/{task_id}/collaboration` | `pm_execution` | Project execution collaboration |
| POST | `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs` | `pm_traceability` | Task criterion / WP Project traceability |
| POST | `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/supportive` | `pm_traceability` | Project traceability |
| GET | `/v1/pm/tasks/{task_id}/delivery-ref-mismatches` | `pm_traceability` | Project traceability |

Task execution list/detail/event/authorization routes also remain Project-bound:
- `GET /v1/pm/task-runs`
- `GET /v1/pm/task-runs/summary`
- `GET /v1/pm/task-runs/{run_id}`
- `GET /v1/pm/task-runs/{run_id}/events`
- `GET /v1/pm/task-run-cleanups/needs-human`
- `POST/DELETE /v1/pm/task-runs/{run_id}/execution-authorization`

### 4.2 MCP execution contract

- `pm_list_tasks` requires `ListTasksArgs.project_id`; it ensures Project membership and returns only Project `ready` Tasks with latest queued Run hint.
- `pm_claim_task` requires both `project_id` and `task_id`; `claim_task_run_as_client` passes explicit Project and Task filters to claim core.
- `pm_get_run_context`, `pm_report_progress`, `pm_submit_result` require a Run plus lease token/generation; they are execution surfaces, not unbound Task owner operations.
- TaskReady consumer `TaskReadyHandler` locks Project activity first, then selects Task by `id + project_id`, and only then creates queued Run.

No Product-native Task MCP discovery, claim or Run-context contract was found in the inspected current code. Keep these APIs execution-only and inaccessible before a valid Project binding.

## 5. Product beneficiary / acceptance compatibility

### 5.1 `task_product` has runtime gate semantics

- `add_task_product` reads Task Project and writes `delivery.task_product.project_id`; it also writes Project audit and Product activity.
- `product_gate_denied` is called by delivery claim and SEM dispatch. It locks all active linked Product rows and blocks Run claim for suspended/archived Products.
- `acceptance_gate` checks the latest Product Acceptance for every active `task_product` Product; Task completion is blocked unless each is approved.
- Thus current `task_product` is both a Product beneficiary relation and an input to Run/Completed gates. The target rule “task_product remains beneficiary, not Owner” does not by itself answer whether those gate semantics remain for beneficiary Products. This is a required explicit compatibility decision; no behavior is silently changed here.

### 5.2 Product Acceptance actor identity mismatch remains possible internally

`record_product_acceptance` receives both `accepted_by: Option<Uuid>` and `actor: &AuditActor`. It verifies Product membership against `accepted_by.unwrap_or(actor.principal_id)`, calls `require_human(actor)`, then persists the caller-supplied `accepted_by`. A non-REST internal caller could pass a different Product Member than the authenticated/audited actor. The current REST handler supplies the authenticated principal as both, but the application service does not enforce equality. This remains an implementation conformance gate, not a claim that the REST endpoint currently permits impersonation.

## 6. Evidence Contract Drift — code-path verification

### 6.1 Evidence registration

- Migration 0070 `delivery.work_package_evidence` uses `evidence_domain`, `evidence_type`, `evidence_id`, nullable `evidence_revision_id/evidence_uri`, `content_hash`, `authority_status`.
- `RecordEvidenceRequest` exposes the same fields; `authority_status` is documented as a pass-through string in the skeleton.
- REST `POST /v1/pm/work-packages/{work_package_id}/evidence` deserializes caller JSON and calls `record_evidence` with caller principal. The service writes those fields directly. No adapter resolution, canonical opaque source-key normalization, source authority lookup, or validation receipt is performed in this path.
- Existing API test uses illustrative caller values such as `evidence_id="ci-run-9"`, `content_hash="abc"`, `authority_status="published"`; this confirms the current API contract is caller-supplied data, not a trusted adapter receipt.

### 6.2 Evaluation

- Migration 0070 `work_package_outcome_evaluation_evidence` has columns for `observed_source_revision_key`, `observed_content_hash`, `observed_authority_state`, `adapter_contract_version`, `validated_at`, and `validation_receipt_hash`.
- Current `run_evaluation` Phase A selects evidence IDs for the current revision if no invalidation row exists. Its skeleton criterion rule is `passed = !evidence.is_empty() || !criterion.required`. It does not query source adapters, revalidate source revision/hash/authority, or check receipt freshness.
- Current mapping writer inserts only `tenant_id, project_id, evaluation_id, evaluation_criterion_id, outcome_criterion_id, evidence_id, disposition`; it leaves all observed-source and receipt fields NULL.
- Therefore the DDL contains receipt-shaped columns, but the current production writer does not populate them and evaluation does not consume them. This is stronger than a naming-only drift: the approved preflight/receipt behavior is not implemented in the inspected path.

### 6.3 Milestone Acceptance evidence

- Migration 0071 `milestone_acceptance_evidence` stores `evidence_domain/type/id`, optional revision/URI, content hash and recorder; it has no source authority snapshot or validation receipt columns.
- Migration 0074 adds only `criterion_key` and `command_payload_hash`.
- `AcceptanceEvidenceInput` exposes caller-provided evidence ID/revision/URI/hash. `command_executor::sign_acceptance` writes these values directly into the evidence table; the inspected code does not resolve a source adapter or verify a referenced WorkPackage evaluation snapshot before persisting it.
- DEV-PLAN-006 V0.2 and DEV-PLAN-004 V0.4 require typed opaque source object/revision keys, adapter contract identity, authority state and trusted validation receipt/freshness. Current evidence and Milestone Acceptance write/read paths do not yet satisfy that contract.

## 7. Confirmed findings and remaining work

| ID | Finding | Status |
|---|---|---|
| C1-P2-01 | Task root Project is NOT NULL; no Owner XOR fields in current implementation | VERIFIED |
| C1-P2-02 | WorkPackage domain has 23 Project-scoped tables across 0068/0070/0071/0072/0073; 0074 extends two; same-Project Task FK blocks cross-Project membership | VERIFIED |
| C1-P2-03 | Three formal Task creation paths have distinct write implementations (shared service, command direct insert, TaskPlan direct insert) | VERIFIED MINIMUM; full writer census OPEN |
| C1-P2-04 | REST Task and WP endpoints, plus MCP Task execution tools, are Project-scoped; MCP Run tools require Project + Run/lease | VERIFIED SUBSET |
| C1-P2-05 | `task_product` participates in Run claim and Task Completed gates, beyond beneficiary projection | VERIFIED |
| C1-P2-06 | Product Acceptance service can persist `accepted_by` different from actor | VERIFIED SERVICE-LEVEL CONFORMANCE GAP |
| ECD-P2-01 | Evidence registration is pass-through caller input; no adapter/receipt validation in inspected path | VERIFIED |
| ECD-P2-02 | Evaluation uses existence-of-non-invalidated-evidence as skeleton support rule; receipt columns not written | VERIFIED |
| ECD-P2-03 | Milestone Acceptance evidence is caller-supplied and lacks receipt fields in schema/writer | VERIFIED |

C-1 remains OPEN. This round did not complete all migration files 0001–0075, every direct/indirect Task reference, all REST/MCP routes, all writers/readers, all outbox consumers, every RLS/trigger/function and all test coverage. The V0.11 inventory needs reconciliation with the 23-table WorkPackage family and the runtime gate behavior above.

## 8. Next required work (no implementation)

1. Finish 0001–0075 migration-by-migration inventory for all direct Task FKs, non-FK IDs, JSON/event references, indirect Task Criterion/Run links, FK actions, indexes, triggers/functions and RLS.
2. Enumerate all Task writers/readers and projections from search results into a caller matrix, including REST, Discovery, command executor, TaskPlan, MCP, Outbox, scheduler/claim, Review, continuation, cleanup, audit/activity and administrative paths.
3. Reconcile the full route table, including exact method/path/handler/guard for Task, Product, WorkPackage, Run, Delivery, Review, policy and traceability surfaces.
4. Trace Product–Project association removal and Task Product gate semantics; identify whether beneficiary Product lifecycle continues to gate Run/Completed after Task Owner separation. Do not decide by inference.
5. Produce Evidence Contract Drift compatibility matrix: source-domain adapters, receipt generation/verification, canonical key migration, existing evaluation mapping, Milestone Acceptance snapshot migration, invalidation/retraction, replay/idempotency, access denial and rollback.
6. Add exact source evidence for all negative authorization paths and existing tests; do not mark C-1/C-2/C-3/C-4/C-5 or Evidence Contract Drift closed until reviewed.

## 9. Authorization boundary

No ai-pm source/schema/migration/API/test changes. No backfill, PR, merge, release or deployment. No Owner Acceptance. O-01 remains undecided. This report is a source-audit artifact only.
