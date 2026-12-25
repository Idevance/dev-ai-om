# DEV-TASK-140 — C-1 / Evidence Contract Drift 只读预盘点（2026-12-25）

## 1. 状态与边界

- 类型：第一轮只读 source preflight；不是完整 C-1 census，也不是独立评审。
- 治理基线：`Idevance/dev-ai-om/main`；直接提交治理文档，不创建 PR。
- 实现基线：`Idevance/ai-pm/master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`。通过 GitHub 最新提交查询复核，该提交仍为 master 最新提交（2026-12-25 检查）。
- 本轮未对 ai-pm 写入任何文件；未运行/修改迁移、数据库、API、测试、PR、合并、发布或部署。
- 结论仅用于确定下一轮盘点范围；C-1、Evidence Contract Drift 均保持 OPEN。

## 2. 已确认的关键事实

### 2.1 Task / Task Product 仍是 Project-rooted 的现行实现

1. `apps/pm-api/src/task_products.rs`（blob `31f8a5dba9ee795b29ed3c631ea685fe5cf38328`）：
   - 注册 `GET/POST /v1/pm/tasks/{task_id}/products`、`DELETE /v1/pm/tasks/{task_id}/products/{product_id}`、`GET/POST /v1/pm/tasks/{task_id}/product-acceptances`、`GET /v1/pm/tasks/{task_id}/traceability`。
   - 所有这些 handler 先调用本文件的 `require_task_project`；该函数通过 `GuardQueryRepo::task_project_id` 解析 Project，再执行 `require_project_visible`。
   - Product Acceptance REST handler 将 `Some(principal.principal_id)` 传入应用服务；但这不能证明所有内部调用都无法传入不一致 actor，应用服务签名仍需独立核查。
2. `crates/pm-application/src/task_products.rs`（blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`）：
   - `add_task_product` / `withdraw_task_product` 从 Task 读取 `project_id` 并将其写入 `delivery.task_product`，同时向 Project 审计/活动面写入。
   - 这说明当前 beneficiary 关系的写路径仍要求 Project provenance；不是 Owner Product 关系，也不支持无 Project 的 Product-native Task。
3. `apps/pm-api/src/task_repositories.rs`（blob `d71bc7d07e476d78381fbbd4882e3ab62bcfa77c`）：
   - GET/POST/DELETE repository binding 均先解析 Task Project 并检查 Project 可见性。
   - 应归类为 Project execution/resource binding，不应随 Product Owner 权限开放给未绑定 Task。
4. `apps/pm-api/src/pm_writes.rs`（blob `d4621c011e431d8cd61702d9430e9937ae58cc6f`）：
   - REST create handler 对可选 `body.project_id` 做 Project 可见性检查；update handler 则调用 `require_task_project`。
   - 因此 create DTO 的可选 Project 字段本身不能证明 Product-native 创建契约已存在；还需追到 `pm_write::create_task`、持久化约束和其他入口。
5. `apps/pm-api/src/pm_runs.rs`（blob `351468f869b745f0fc45e71699e07357eb16e1f6`）：
   - Run list/detail/events/cleanup/execution-authorization 是 Project execution surfaces；不应被误列为无 Project Task 的普通 Owner 操作。

### 2.2 Evidence Contract Drift 已有可复现的物理字段差异

对照实现仓库 `migrations/0070_work_package_evidence_evaluation.sql`（blob `452286a06d59cbc639045ee091ee1d271114e8c1`）与治理仓库已批准的证据模型：

- Migration 0070 的 `delivery.work_package_evidence` 使用：
  - `evidence_domain`, `evidence_type`, `evidence_id`；
  - 可空 `evidence_revision_id`, `evidence_uri`；
  - `content_hash`, `authority_status`；
  - `recorded_by`, `recorded_at`, `rationale`。
- Owner-approved `DEV-PLAN-006 V0.2`（blob `c3764e4fecc04f0d1b8b8746b0968d571ae8af9f`）要求规范化外部身份为 typed opaque keys；模型使用 `source_object_key`、`source_revision_key`、`source_locator`、`source_content_hash`、`source_authority_state`、`source_authority_ref`、`adapter_contract_version`、`validated_at`、`receipt_expires_at`、`validation_receipt_hash` 等字段。
- `DEV-PLAN-004 V0.4`（blob `31a08b071c73bd7959c132743f527e99b0110c4e`）中的证据/验收蓝图同样以 opaque source identity 和可信验证 receipt 为核心，而不是直接将通用 `evidence_id` / URL 作为源身份。
- 0070 当前表定义没有上述 canonical source key + adapter receipt 的完整字段组合。两边在身份稳定性、版本钉定、来源权威状态、adapter 版本、receipt freshness/hash 和失效事件关联方面存在物理契约不一致。
- 这是可由 pinned DDL 直接确认的 schema-level drift；但本轮尚未读取所有 0070 writer/reader/adapter/intake 路径，不能据此推断实际数据均已失效或具体调用方已违规。

## 3. 对 C-1 完整盘点的范围修正

V0.11 §3/§4 已列出一组 Task physical references 与 verified route subset，但还不能称为完整 census。本轮新增确认至少需要纳入以下代码面：

- Task beneficiary / acceptance：`task_products.rs` REST + application service + all direct callers + tests。
- Task repository binding：`task_repositories.rs` + `task_repository_binding.rs` + repository access/claim snapshot consumers。
- Task creation/update: `pm_writes.rs` + `pm_write::create_task/update_task` + REST/MCP/decomposition/intake/internal writers。
- Run and execution: `pm_runs.rs` plus Run dispatch/claim/scheduler/event consumers; strictly classify as execution-only.
- WorkPackage evidence: migration 0070 plus all evidence/evaluation/invalidation writers, readers, source adapters, intake trust checks and receipt verification.
- Route census must come from all router registration modules and nested merges, not only Task-named source files. Include exact method/path/handler and middleware/auth guards.
- Persistence census must reconcile all migrations through 0075 with every direct Task FK, textual Task ID, JSON/event payload reference, indirect criterion/Run reference, view, trigger, function and consumer.

## 4. 本轮发现与处理状态

| ID | 发现 | 状态 |
|---|---|---|
| C1-PF-01 | Task Product beneficiary REST + application writer still require Project and persist Project provenance | VERIFIED CURRENT GAP; C-1/C-2 remain OPEN |
| C1-PF-02 | Task repository binding is explicitly Project-scoped | VERIFIED CURRENT CLASSIFICATION |
| C1-PF-03 | Task create DTO optional Project is not proof of Product-native create; application service and other writers remain to inspect | OPEN |
| ECD-01 | Migration 0070 evidence identity/receipt columns differ from DEV-PLAN-006 V0.2 / DEV-PLAN-004 V0.4 opaque-key receipt contract | VERIFIED SCHEMA DRIFT; remediation/cutover not designed |
| C1-PF-04 | Run API surfaces are Project execution-context surfaces | VERIFIED CURRENT CLASSIFICATION; complete route/consumer inventory OPEN |

## 5. 下一轮必须完成的工作

1. Extract all migration files 0001–0075 and build machine-checkable inventory of every Task reference, including direct FK, non-FK ID, JSON payload and indirect dependency.
2. Extract all router registrations from `routes.rs` and every merged router module; emit exact method/path/handler and auth precondition matrix.
3. Search and inspect all direct Task creation/status/acceptance writes and Task reads/projections across application, REST, MCP, scheduler, outbox/event, intake and admin code.
4. For each physical table, record exact migration/blob, columns/nullability/defaults, PK/unique/partial indexes, CHECK, FK actions, triggers/functions/RLS, tenant anchor, writer/reader and pre-bind classification.
5. For Evidence Contract Drift, trace migration 0070 fields into every application DTO, database writer/reader, source adapter, intake/trust path, hash canonicalization, invalidation event and test. Compare each mapping to DEV-PLAN-004 V0.4 / DEV-PLAN-006 V0.2, then produce a compatibility and migration decision record without inventing a conversion.
6. Re-run source HEAD and exact blob verification before issuing any closure recommendation.

## 6. Explicit non-decisions

- No O-01 choice (Option A/B) is made.
- No Owner Acceptance is claimed.
- No C-1/C-2/C-3/C-4/C-5 or Evidence Contract Drift condition is closed.
- No implementation, migration, backfill, API, test, PR, merge, release or deployment is authorized.
