# DEV-TASK-027 — 现存 Project 的 PC / ProjC / KB 只读盘点报告

- 报告日期：2026-12-08
- Task：[DEV-TASK-027 — Define Project Cognition and Knowledge Bootstrap Contract](../tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md)
- Work Item：[DEV-WI-003 — Project Cognition and Knowledge Bootstrap](../work-items/DEV-WI-003-project-cognition-knowledge-bootstrap.md)
- Status：**Discovery complete；只读盘点，不含任何修复/初始化授权**
- 数据库观察时间：2026-12-08 09:36 UTC
- 实现仓库代码基线：审计基线 [`3354921c`](https://github.com/Idevance/ai-pm/commit/3354921c992171343e7c285043942ee856327588)；运行部署镜像对应 commit [`7fc02cc7`](https://github.com/Idevance/ai-pm/commit/7fc02cc7)（3354921c 的祖先，相差 161 commit，主要为文档/PR 合并提交）
- 方法：只读源码/Migration 检查 + 运行库只读 SQL 查询。未执行任何 INSERT/UPDATE/DELETE/DDL，未触发 Verify/Analyze/发布，未创建任何 PC/ProjC/KB 对象。

## 1. Executive Summary

当前 AI-PM 运行环境中真实存在的 Project 共 **1 个**（`R10AUD` — "R10 审计项目"）。

| 盘点面 | 结果 |
|---|---|
| PC（Product Cognition） | `skeleton_only` — 2 个 identity 骨架对象（product_profile / product_vision），与 project 创建同一事务时间戳（微秒级一致），无 Revision / Version / Proposal / Evidence |
| Repository | `none` — 项目未绑定任何仓库 |
| ProjC（Project Cognition） | `no_repository` — 全域 0 行（无 Repository 是合法前置缺失，不算初始化失败） |
| KB（Document / Memory） | `no_source` — Document / Revision / Memory / Source / Index 全为 0 |
| Legacy Cognition（ai.cognition_run / item / project_knowledge） | `none` — 全库 3 张表均为 0 行；代码路径仍活跃但从未产生数据 |
| 数据质量 / 隔离 | 无孤儿行、无跨租户错配、无重复 Singleton、无悬空 Evidence |
| Overall | `partially_initialized` |

核心结论：

1. Project 创建引导路径按设计工作：PC identity 骨架在同一事务内创建（时间戳证据），`pc::ensure_product_singletons` 幂等回填 helper 在运行 commit 中可用但本项目无需回填。
2. ProjC / KB / Legacy 三个域在运行库中**完全没有数据行**（全局 count=0，不仅限于本项目）。不存在跨 Project 数据关联错误、重复数据或状态不一致；也不存在需要修复的存量数据。
3. 唯一有意义的"补齐"决策是业务性的：R10AUD 是否应绑定仓库并触发 ProjC 分析、是否需要 KB 来源整理。这属于 Owner 决策，本报告不授权任何写操作。
4. 代码与运行库存在 3 个未应用的 Migration（0060/0061/0062），属于部署版本滞后而非缺陷；部署升级时需正常迁移。

## 2. Audit Environment and Read-only Guarantee

| 项 | 值 |
|---|---|
| 数据库环境 | 本地 Docker 部署栈 `ai-pm-uiux-r1-0`（AI-PM 前后端 + worker + IAM/LMMS 等完整栈的开发/验收环境，非生产） |
| 数据库实例 | 栈内 PostgreSQL 16.16 容器 `ai-pm-uiux-r1-0-postgres-1` |
| 数据库名称 | `aipm` |
| 连接用户 | `postgres`（容器内 `docker exec` 访问；凭据来自部署配置，本报告不输出密码/连接串秘密） |
| 运行服务确认 | `ai-pm-uiux-r1-0-pm-api-1` 的 `DATABASE_URL` 指向 `postgres:5432/aipm`（栈内该实例），确认审计目标即运行库 |
| 查询时间 | 2026-12-08 09:36 UTC 起 |
| 只读保护 1 | 会话级 `PGOPTIONS="-c default_transaction_read_only=on"`（每个 psql 会话强制只读事务） |
| 只读保护 2 | 每批查询显式 `BEGIN TRANSACTION READ ONLY; ... ROLLBACK;` |
| 只读验证 | 写探针 `CREATE TABLE _dev_task_027_ro_probe` 在只读事务中被拒绝：`ERROR: cannot execute CREATE TABLE in a read-only transaction`（exit 1），验证成功 |
| 其他候选库排查 | `aipm-dev-postgres`（16433，dev 库，`core.project` 0 行）、`postgres` 系统库（无 `core` schema）、`sem-test-postgres` / `sem-ci-postgres` / `pr31r2-pg16`（测试容器）均无运行 Project 数据；运行 Project 只存在于上述 `aipm` 库 |

所有查询均为 `SELECT` / `information_schema` 读取。无 API 写调用；未调用任何 verify / analyze / publish 类操作。

## 3. Source Code / Schema Baseline

### 3.1 代码基线

| 基线 | Commit | 关系 |
|---|---|---|
| DEV-TASK-027 审计基线 | `3354921c`（master） | 文档化行为基线 |
| 运行镜像 commit | `7fc02cc7`（"chore(deploy): ai-pm 四服务镜像引用固化…"） | 3354921c 的**祖先**（161 commit 之前）；关键行为文件（`bootstrap.rs`、`pc/object.rs`、`repo_cognition.rs`、`pm_cognition.rs`、`ai_context_items.rs`）在该 commit 均已存在 |
| 本地检查分支 | `feat/dev-task-024-025-sdk-consolidation` @ `0ba99d41` | 与 master 无 migration 差异 |

### 3.2 Migration / Schema 基线

- 运行库已应用 migration：`0001_baseline` … `0059_discovery_round_error`（`_sqlx_migrations` 共 59 条）。
- 运行镜像 commit `7fc02cc7` 的 `migrations/` 恰好到 0059 —— **代码与数据库 schema 基线一致**。
- 审计基线 `3354921c` / master 已包含 `0060_sem_dispatch`、`0061_viz_artifact_service_ref`、`0062_project_lifecycle_deleted`，运行库尚未应用（部署滞后，非数据缺陷）。
- 审计涉及表已逐一通过 `information_schema.tables` 确认存在（清单见 §14 前置查询），字段名以 `information_schema.columns` 实查为准（例如 `pc.cognition_version` 无 `published_at`、`pc.proposal` 无 `command`、`kb.document_revision` 通过 `document_id` 关联而非 `project_id`，均按实际结构查询）。

### 3.3 关键域结构（以实查为准）

- `core.project`：`id, customer_id, code, name, description, status, revision, created_at, updated_at, tenant_id`（无 archived 列；lifecycle 由 status 承载）。
- PC / ProjC：对称的 `cognition_object / cognition_revision / cognition_version / proposal / approval / source / evidence / version_member / relationship*` 结构；`pc.object_type` 活跃字典 14 类（`product_profile`、`product_vision` 为 singleton identity；snapshot 四类已于 migration 0027 废弃）。
- KB：`kb.document`（project 绑定）→ `kb.document_revision`（经 `document_id` 关联，含 `status / published_at / confirmed_by`）；`kb.memory`（project 绑定）→ `kb.memory_revision`（含 `review_status / version_status`）；`kb.source` / `kb.source_project`；索引状态在 `ai.document_index_state`。
- Legacy：`ai.cognition_run`（status / item_count / confirmed_count）、`ai.cognition_item`（state ∈ proposed/confirmed/rejected/investigation/deferred/superseded）、`ai.project_knowledge`（status ∈ active/superseded/retired）。
- Repository：`integration.project_repository`（`status ∈ pending/verified/unreachable/archived`，`head_commit_sha`、`last_verified_at`、`selected_commit`）；分析报告 `integration.repo_analysis_report`（`status ∈ analyzing/analyzed/closed/failed/cancelled`，`commit_sha`、`intake_id`、`kb_revision_id`、`pc_source_id`）。

## 4. Project Inventory

Project 总数：**1**（`core.project` 全表 count=1；`postgres` 系统库无 `core` schema；其他候选实例均为 0 或测试库）。

| 字段 | 值 |
|---|---|
| Project ID | `e66bea60-ca25-4a15-b16d-1b6e1b4b2d2c` |
| Code | `R10AUD` |
| Name | R10 审计项目 |
| Status | `planning` |
| Revision | 1 |
| Tenant | `7532bf89-43f8-4b06-8e55-d3aafa366ba7`（display_name "R10 审计团队"，active） |
| Customer | `a66fc5de-3e2a-4483-a1b4-f62e2d9ad562`（name "R10AUD"，status `placeholder`） |
| Owner | principal `952967f1-0eea-4cf2-9e64-a81a99f77e79`（human，display_name `uixr10admin`，role=owner） |
| 创建时间 | 2026-11-30 06:17:42.384357+00 |
| 归档 | 无独立归档标志；status 非 closed/deleted |

上下文（非认知域，仅作分类参考）：`delivery.task` 8 行、`delivery.requirement` 5 行、`delivery.milestone` 0、`ai.project_ai_config` 1、`ai.project_skill_binding` 5、`ai.project_ai_role` 5、`integration.repo_import` 0、`ai.conversation` 0。

边界声明：`Idevance/dev-ai-om` 文档仓库与 GitHub 上各实现仓库**不是** runtime `core.project`，未计入盘点（遵循任务文档 Runtime inventory boundary）。

## 5. PC Inventory（R10AUD）

| 项 | 结果 |
|---|---|
| `pc.cognition_object` | 2 行 |
| product_profile | `ce29e5bf-5fe1-437f-bc86-601d9dcc19c2`，object_key=`product-profile`，lifecycle_status=`identity`，`current_revision_id` 为空 |
| product_vision | `9072cad5-52f3-481b-ad9e-246660c90b35`，object_key=`product-vision`，lifecycle_status=`identity`，`current_revision_id` 为空 |
| Revision | 0（`pc.cognition_revision` 0 行） |
| Version（发布） | 0（`pc.cognition_version` 0 行） |
| Proposal / Approval | 0 / 0 |
| Source / Evidence | 0 / 0 |
| Relationship / Document / write_operation | 0 / 0 / 0 |

**Bootstrap 同事务证据**：`core.project.created_at` = product_profile.created_at = product_vision.created_at = `2026-11-30 06:17:42.384357+00`（微秒级一致），与源码 `bootstrap_inner` 内调用 `pc::ensure_product_singletons_in` 的设计一致。运行 commit 中 `pc::ensure_product_singletons`（`crates/pm-application/src/pc/object.rs:435`）存在。

结论：**Identity Skeleton 状态**。两对象均为占位身份，无内容 Revision，不构成已完成的 Product Cognition。不视为初始化失败——这是当前产品创建路径的标准产物。

## 6. Repository and ProjC Inventory（R10AUD）

### 6.1 Repository

| 项 | 结果 |
|---|---|
| `integration.project_repository` | 0 行（全局 0 行） |
| 已验证 / 未验证 | 无 |
| 冷启动导入 `integration.repo_import` | 0 |

### 6.2 分析报告 / Snapshot

| 项 | 结果 |
|---|---|
| `integration.repo_analysis_report` | 0 行（全局 0 行）——无进行中或待处理的报告 |

### 6.3 ProjC

| 项 | 结果 |
|---|---|
| Object | 0（`projc.cognition_object` 全局 0 行） |
| Revision / Version | 0 / 0 |
| Proposal / Approval | 0 / 0 |
| Source / Evidence | 0 / 0 |

结论：`no_repository` 是合法状态（任务规则："没有 Repository 的 Project 可以合理地没有技术类 ProjC 对象"）。不存在"分析结果已产生但未形成发布知识"的中间态，也不存在多仓库覆盖性误判问题（无仓库）。"最近分析 Commit 与已验证 Commit 一致性"检查项：无可比较对象，标记 not_applicable。

## 7. KB Inventory（R10AUD）

| 项 | 结果 |
|---|---|
| `kb.document` | 0（全局 0 行） |
| `kb.document_revision`（经 document join） | 0 |
| `kb.memory` / `kb.memory_revision` | 0 / 0 |
| `kb.source` / `kb.source_project` | 0 / 0（全局 source 亦为 0） |
| `ai.document_index_state` | 0 |
| `ai.document_revision`（legacy AI 文档域） | 0 |

结论：`no_source`。项目中不存在空白占位 Document / Memory（也没有需要警惕的"伪初始化"内容）。项目有 5 个 requirement 与 8 个 task 可作为未来 KB 的真实来源候选，但按任务边界本次不做任何来源整理动作。

## 8. Legacy Cognition Inventory（R10AUD + 全局）

| 表 | 本项目 | 全库 |
|---|---|---|
| `ai.cognition_run` | 0 | 0 |
| `ai.cognition_item` | 0 | 0 |
| `ai.project_knowledge` | 0 | 0 |

代码消费路径（运行 commit `7fc02cc7` 实查存在；与审计基线 3354921c 的记录一致）：

- 写入：`crates/pm-infrastructure/src/repo_cognition.rs`（cognition run → item，人工确认后写 `ai.project_knowledge`）。
- REST：`apps/pm-api/src/pm_cognition.rs`（`POST .../cognition/runs`、knowledge 读取、人工决策门 `require_human_decision_context`）。
- AI 上下文注入：`crates/pm-application/src/ai_context_items.rs`；相关测试 `apps/pm-api/tests/context_reads.rs`、`v1_cognition_gate.rs`、`v2_tenant_isolation.rs`、`pm_cognition.rs`。
- UI：CognitionPage（见审计文档 §2.4）。

结论：Legacy 路径**代码活跃、数据为零**。`active_dependency` 的准确表述是"代码依赖活跃"而非"数据依赖存在"——当前没有任何项目依赖 legacy 数据，也不存在 legacy 与新域数据冲突/重复的问题。未来若有人对 R10AUD 触发 cognition run，将首次产生 legacy 数据；这一写入路径与新域的衔接是 DEV-TASK-027 设计工作要回答的问题。

## 9. Data Quality Findings

全局检查（非仅本项目），全部通过，无异常行：

| 检查 | 结果 |
|---|---|
| 孤儿行（project_id 不存在于 core.project） | pc/projc cognition_object、kb.document、kb.memory、project_repository、project_knowledge、cognition_run、cognition_item、cognition_revision：均 0 |
| 已发布对象缺有效 Revision | cognition_version 全局 0 行，不适用 |
| Evidence 指向不存在的 Snapshot/Commit | evidence 全局 0 行，不适用 |
| 重复 Revision / Publication | 0 行，不适用 |
| Legacy 与新域数据冲突/重复 | 双方均 0 行，不适用 |
| 状态矛盾 | 无 cognition 领域状态行可矛盾 |

`needs_manual_review` 项：**无**。

## 10. Cross-Project / Tenant Isolation Findings

- `pc.cognition_object` 行级 `tenant_id` 与所属 project 的 `tenant_id` 全部一致（唯一有数据的认知域表，2/2 一致）。
- Tenant 体系：2 个 tenant（`00000000-…-0010` system、`7532bf89-…` R10 审计团队）；仅 R10 审计团队持有 project 与业务数据；system tenant 无 project。
- 跨 Project 外键/逻辑关联：无其他 project 存在，全库认知域仅 2 行且归属清晰——无跨 Project 关联错误。
- 无跨 Tenant 关联、无孤立对象、无重复 Singleton identity。

## 11. Project-by-Project Classification

| Project | PC | Repository | ProjC | KB | Legacy | Overall |
|---|---|---|---|---|---|---|
| R10AUD（e66bea60…） | skeleton_only | none | no_repository | no_source | none | partially_initialized |

判定依据：

- PC `skeleton_only`：存在 2 个 identity 对象但 0 Revision——不把 Skeleton 记为完整 PC（任务规则）。
- Repository `none` / ProjC `no_repository`：从未绑定仓库；未触发分析属合法前置缺失，不算失败。
- KB `no_source`：无任何 Document/Memory/Source。
- Legacy `none`：三表全库 0 行（比 `exists` 更干净的 `none`）。
- Overall `partially_initialized`：PC 身份骨架具备、真实业务内容（tasks/requirements）已在其他域展开，但认知域整体处于引导起点；`needs_manual_review` 无；"complete" 不适用（无 PC 发布、无 ProjC、无 KB，且按规则 complete 不能只数对象）。

## 12. Recommended Reconciliation Actions（仅建议，不执行）

| # | 目标 | 当前证据 | 建议操作 | 风险 | 需人工批准 |
|---|---|---|---|---|---|
| 1 | R10AUD PC | 2 个 identity 骨架、时间戳与建项目同事务 | **保持现状**。无需回填（`ensure_product_singletons` 幂等 helper 仅在未来出现缺骨架项目时使用） | 无 | 否（保持现状无操作） |
| 2 | R10AUD Repository | 0 绑定 | Owner 决策是否为该项目绑定审计对象仓库。**不要臆断"审计项目必有代码仓库"**；若项目本质是管理/审计活动，无仓库是终态而非缺口 | 绑定错误仓库会产生错误 ProjC 事实 | 是 |
| 3 | R10AUD ProjC | 全域 0 行 | 仅在第 2 项绑定并 verify 仓库后才考虑触发 snapshot 分析；不绑定则保持 `no_repository` 终态 | 未验证仓库就分析会产生失真知识 | 是 |
| 4 | R10AUD KB | 0 来源 | 若 Owner 需要 KB，从真实来源（已确认需求、任务交付记录）整理后走正常 ingest→confirm→publish 链；禁止空文档/空 Memory | 空占位会污染知识面 | 是 |
| 5 | Legacy Cognition | 数据 0、代码路径活跃 | 无数据迁移需求。衔接决策（legacy 写入路径与新域的关系）归入 DEV-TASK-027 DESIGN-01 目标契约 | 若未来在衔接设计前使用 legacy run，会开始积累待迁移数据 | 是（使用时机） |
| 6 | Reconciliation Task | 无异常数据 | **不需要**独立数据修复任务；不需要调整新项目创建初始化流程（现有路径工作正常） | — | — |
| 7 | 部署基线 | migration 59/62 已应用 | 部署栈升级时正常应用 0060–0062；属于常规发布流程而非本任务范围 | — | 是（发布授权） |

## 13. Follow-up Task Proposal

1. **DEV-TASK-027 内的 DESIGN-01 / VALIDATION-01 / REVIEW-01**（既有任务范围）：基于本次盘点结果完成目标 bootstrap 契约、E2E 验收矩阵与独立评审。本次运行库证据（单项目、skeleton_only、legacy 零数据）应作为设计输入：当前环境下无历史包袱，契约设计的重点在未来路径而非存量修复。
2. **可选的后续实现 Task（需 Owner 另行授权）**：Project Cognition Bootstrap 实现——把"创建后初始化状态可观测（S01 read model）、repository verify→snapshot intake 失败可恢复暴露、`ensure_product_singletons` 的授权化批量回填入口"等契约点落到实现与测试。本报告不构成其授权。
3. **不建议**创建：存量数据修复/迁移任务、Legacy 数据搬迁任务（无数据可迁）、跨租户隔离修复任务（无问题）。

## 14. SQL Query Appendix

所有查询均在 `BEGIN TRANSACTION READ ONLY ... ROLLBACK;` 中执行（会话级 `default_transaction_read_only=on`）。关键查询摘录：

```sql
-- 只读会话验证
SELECT current_setting('transaction_read_only'), current_setting('default_transaction_read_only');

-- 审计表存在性确认（示例，其余同型）
SELECT table_schema || '.' || table_name FROM information_schema.tables
WHERE table_schema IN ('core','pc','projc','kb','ai','integration')
  AND table_name IN ('project','cognition_object','cognition_revision','cognition_version',
    'proposal','approval','evidence','source','document','document_revision','memory',
    'memory_revision','source_project','project_repository','repo_analysis_report',
    'cognition_run','cognition_item','project_knowledge','project_initialization_operation');

-- 已应用 migration
SELECT version, description FROM _sqlx_migrations ORDER BY version;

-- Project 总数与清单
SELECT count(*) FROM core.project;
SELECT id, code, name, status, revision, tenant_id, customer_id, created_at, updated_at
FROM core.project ORDER BY created_at;

-- PC 盘点
SELECT id, object_type, object_key, display_name, lifecycle_status, created_at,
       (current_revision_id IS NOT NULL) AS has_current_rev
FROM pc.cognition_object WHERE project_id = :'pid';
SELECT count(*) FROM pc.cognition_revision WHERE project_id = :'pid';
SELECT count(*) FROM pc.cognition_version  WHERE project_id = :'pid';
SELECT count(*) FROM pc.proposal           WHERE project_id = :'pid';
SELECT count(*) FROM pc.evidence           WHERE project_id = :'pid';

-- Bootstrap 同事务证据
SELECT (SELECT created_at FROM core.project WHERE id = :'pid') AS project_ts,
       (SELECT created_at FROM pc.cognition_object
         WHERE project_id = :'pid' AND object_type = 'product_profile') AS profile_ts,
       (SELECT created_at FROM pc.cognition_object
         WHERE project_id = :'pid' AND object_type = 'product_vision') AS vision_ts;

-- Repository / 分析报告 / ProjC / KB / Legacy 盘点（计数型，join 按 information_schema 实查结构）
SELECT count(*) FROM integration.project_repository WHERE project_id = :'pid';
SELECT count(*) FROM integration.repo_analysis_report WHERE project_id = :'pid';
SELECT count(*) FROM projc.cognition_object WHERE project_id = :'pid';
SELECT count(*) FROM kb.document WHERE project_id = :'pid';
SELECT count(*) FROM kb.document_revision r JOIN kb.document d ON d.id = r.document_id
 WHERE d.project_id = :'pid';
SELECT count(*) FROM kb.memory WHERE project_id = :'pid';
SELECT count(*) FROM ai.cognition_run      WHERE project_id = :'pid';
SELECT count(*) FROM ai.cognition_item     WHERE project_id = :'pid';
SELECT count(*) FROM ai.project_knowledge  WHERE project_id = :'pid';

-- 质量与隔离检查
SELECT count(*) FROM pc.cognition_object o
 WHERE NOT EXISTS (SELECT 1 FROM core.project p WHERE p.id = o.project_id);          -- 孤儿
SELECT count(*) FROM pc.cognition_object o JOIN core.project p ON p.id = o.project_id
 WHERE o.tenant_id <> p.tenant_id;                                                   -- 跨租户
SELECT object_type, project_id, count(*) FROM pc.cognition_object
 WHERE object_type IN ('product_profile','product_vision')
 GROUP BY object_type, project_id HAVING count(*) > 1;                                -- 重复 Singleton
```

（`:pid` = `e66bea60-ca25-4a15-b16d-1b6e1b4b2d2c`。）

## 15. Limitations and Unverified Findings

1. **环境代表性**：审计对象是本地单机 Docker 部署栈（uiux-r1-0 验收环境），仅 1 个项目、2026-11-30 创建。结论不能外推到任何其他部署或生产环境；其他环境需各自重跑本盘点。
2. **运行服务连接为旁证**：`DATABASE_URL` 取自 pm-api 容器环境变量（已脱敏），未追踪运行时连接池实况；判断为高置信但属于配置级证据。
3. **代码行为基线与运行版本相差 161 commit**：行为结论（bootstrap 同事务、幂等回填、legacy 消费路径）在运行 commit `7fc02cc7` 逐文件验证存在；但 7fc02cc7 之后到 3354921c 之间的行为演进未逐一 diff。引用行为时以运行 commit 为准。
4. **未覆盖的字段级内容审查**：PC 骨架对象的 `display_name` 为项目名占位（"R10 审计项目"），其身份内容是否需人工补充属于 PC 内容治理，不在本次盘点深度内。
5. **非认知域上下文**（tasks=8、requirements=5）仅作为分类参考，未做来源追溯——这些数据的产生路径（导入/手动/计划物化）未审计。
6. **无 CI 证据**：本报告为运行库观察报告，不涉及任何构建/测试运行，不声明 CI 状态。
7. **写探针说明**：只读验证使用了一次被拒绝的 `CREATE TABLE` 尝试；该语句在事务层被拒绝，未产生任何对象（探针表不存在，已由拒绝错误保证）。

---

**本报告不含任何修复、初始化或发布授权。后续动作等待 Owner 决策。**
