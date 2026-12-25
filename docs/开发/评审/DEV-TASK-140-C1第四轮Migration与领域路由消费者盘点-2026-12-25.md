# DEV-TASK-140 — C-1 第四轮：Migration 全量与领域路由/消费者盘点（2026-12-25）

## 1. 范围、方法与基线

本轮承接第三轮 Product Acceptance / Task Revision 纵向审计，重点核对完整 migration 序列、Task / WorkPackage / Requirement / Milestone / Product / Issue 的持久化边界，以及相关 REST 路由和应用消费者。

- 仓库：`Idevance/ai-pm`
- pinned source HEAD：`277ff0b1922eb575d683e40dbe50e9477ebc1f26`（通过 GitHub commit 查询复核）
- migration tree：该 commit 的递归 Git tree；共 **75 个 migration SQL 文件，0001–0075 连续编号**，tree 未截断。
- `migrations/0001_baseline.sql` blob：`6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`。
- 关键 migration blobs：0042 `024ad98e84e77540c31d4a52554d6c9ddf64f228`；0045 `af81384aafefc535100a2af85184b13d2adba40c`；0068 `3366d72c485e7e1bf4960cff69f20b70c35a2d63`；0069 `821b631246df8609d28712fc77db1a89e691e9db`；0070 `452286a06d59cbc639045ee091ee1d271114e8c1`；0071 `04f4fe2e4b8ed236c87c22f0d81df71895b55d11`；0072 `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529`；0073 `8ab2b718f787096e1198de2cc6a1433c5944e2d8`；0074 `46e2fc05d12160227eb127f5ae5e94fae322db36`。
- 本轮只读源码核验；仅在治理仓库增加本报告与索引，不触碰 ai-pm。

## 2. Migration 0001–0075 的结构性结果

### 2.1 领域演进主线

| Migration 区间 | 对 DEV-TASK-140 相关的持久化事实 |
|---|---|
| 0001 | 基线已建立 Project-scoped Task / Requirement / Milestone / TaskRun / Task 关联表族；`delivery.task.project_id`、`requirement.project_id`、`milestone.project_id` 均 NOT NULL。Task 下游大量表把 Project/Task/Run 作为复合键或独立 FK。 |
| 0010–0011 | Design/ADR/Implementation Baseline、Task Plan 及 Task→Plan Revision 追溯列；Task Plan 物化仍复用既有 `delivery.task`。存在不可变 Revision 触发器，但不是 Task Revision exact-current gate。 |
| 0013–0016 | Task Run Event、Document Processing 等；Run Event 有 append-only trigger。 |
| 0038–0041 | Product 与 Product↔Project Link、Product Membership、Agent Registry。Product 与 Project 是独立实体，Link 为关联表；Product Membership 是独立权限事实。 |
| 0042–0047 | Task Revision、Task Dependency Conditions、Run Start Gates、Task Product Acceptance、Human Consultation、Product Link soft-withdraw。 |
| 0048–0050 | Project lifecycle、Product key、Task code。Task code 唯一索引按 `(project_id, lower(code))`；BEFORE INSERT trigger 自动填充 code。 |
| 0051–0057 | Work Item / Issue-Risk-Blocker / Run cleanup 等；Issue 先以 Project 为范围。 |
| 0063–0067 | Team ownership、tenant-safe Product/Project 复合约束、旧 KB/PC/ProjC 从 ai-pm 退役。 |
| 0068–0074 | WorkPackage 聚合族、evidence/evaluation、Milestone Acceptance、traceability、defect triage、Milestone Acceptance signing 扩展。 |
| 0075 | Team Device Credential；不改变 Task/WP 聚合边界。 |

### 2.2 基线 Task 结构与 Project 强耦合

`0001_baseline.sql` 定义 `delivery.task`：

- `project_id uuid NOT NULL`；Tenant、Project、Task 是现有持久化定位方式。
- `task_project_id_id_key UNIQUE(project_id,id)`，供多个下游复合 FK 使用。
- Task code 由 0050 增加，`uq_task_code_project UNIQUE(project_id, lower(code))`；触发器 `tg_task_fill_code` 调用 `delivery.fill_task_code()`。
- Task 子表和消费者表包括 `task_acceptance_criterion`、`task_checkpoint`、`task_dependency`、`task_interaction`、`task_knowledge_ref`、`task_policy_override`、`task_repository`、`task_repository_commit`、`task_requirement`、`task_run`、`task_run_cleanup`、`task_run_execution_authorization`、`task_run_failure`、`task_run_repository`、`task_supersession`、`task_waiting` 等。
- 这些表存在不同的 Project+Task、Project+Run、Tenant+Run、单列 Task/Run FK 组合；不能把 Task.project_id 改成 nullable 当作单表改动。至少要逐项处理 Task 身份复合键、所有 FK、索引/唯一键、业务编号、Run 及授权/事件/continuation、仓库绑定和历史数据。
- Requirement 与 Milestone 也以 Project 为必填归属；Requirement Revision、Acceptance Criteria、Requirement Confirmation/Source/Finding、Milestone 子表通过 Project/Requirement/Milestone 复合关系维持范围。

### 2.3 WorkPackage 表族与 0070–0074 增量

已核对 0068–0074 的 SQL 内容。它们不是单一表，而是多个 Project-scoped 聚合与追溯表：

- 0068 创建 WorkPackage 聚合根、Revision、Requirement pin、Task Primary assignment、Outcome Criterion 等基础关系；关键 FK 使用 `(tenant_id, project_id, ...)` 复合身份并大量 `ON DELETE RESTRICT`。
- 0070 增加 Evidence、Evidence Invalidation、Outcome Evaluation、Evaluation Criterion、Evaluation Evidence 等评估与证据载体；根表增加当前评估指针。应用层 evaluation 仍承担 preflight、行锁、评估写入和状态更新。
- 0071 增加 Milestone Acceptance Revision、Criterion、Acceptance、Evidence 四表；Milestone 新增当前验收 Revision 指针，并以复合 FK 约束指针目标。验收决定是不可变记录；人工 SignAcceptance 红线由应用服务承载。
- 0072 增加三类标准级追溯：WP outcome criterion → Requirement Revision/AC key；子 WP criterion → 父 WP criterion；Task acceptance criterion → WP outcome criterion；并给 Task Acceptance Criterion 增加 supportive 标记。
- 0073 增加 `delivery.defect_ref` 与 `delivery.defect_triage`，把 Issue、Requirement Revision、WP Revision、Task Criterion 等确切引用钉在 Project scope。
- 0074 给 Milestone Acceptance Evidence 增加 `criterion_key`，给 Acceptance 增加 `command_payload_hash`，支持 SignAcceptance 命令幂等载荷绑定。

WorkPackage 相关持久化 census 沿用既有第二轮已核对的 **23 张对象/表清单**；本轮重点补足 migration 0070–0074 的字段与 FK 变化。其边界仍是 Project-scoped，不是 Product-root schema。

### 2.4 Task Revision / Product Acceptance

- 0042 增加 `delivery.task_revision`、Task current Revision pointer、Run Revision pointer；Revision 表目前只有 `UNIQUE(task_id, revision_no)`，缺 `UNIQUE(tenant_id, task_id, id)` 目标锚。Task current pointer 是单列 FK。
- 0045 新建 `delivery.task_product_acceptance`；`task_revision_id` 可空且没有 Revision FK；Task/Product/Tenant 由各自独立约束表达，未复合约束证明同 Tenant、同 Task、同 Revision。
- 0044 的 `task_product` 与 Product Run Gate 是独立机制；0045 Acceptance 是追加历史；两者均不自动转成 WorkPackage Membership 或 Product Owner。
- 0070 Evidence 的 opaque-source / receipt 契约与早期字段仍需 Evidence Contract Drift 专项 reconciliation；本轮不宣称已解决。

## 3. 触发器、函数、RLS 与数据库隔离

### 3.1 RLS

对 migration 文件的代码搜索没有命中任何 migration 中的 `CREATE POLICY` 或 `ENABLE ROW LEVEL SECURITY`。本仓的隔离模式不是 PostgreSQL RLS，而是 tenant/project 列、复合 FK/唯一锚及应用读写谓词。此前仓库审计文档也明确记录此约定。

因此 C-1 的正确盘点项不是“逐表 RLS policy 是否完整”，而是：
- Tenant/Project 列是否存在且 NOT NULL；
- FK 是否将 Tenant 与 Project/父实体身份绑定；
- 读写 SQL 是否带 tenant/project scope；
- handler 是否先过正确可见性/人类/产品成员授权闸；
- 跨域读面是否会通过不受控 join 或 ID-only 查询泄露数据。

### 3.2 Trigger/function

本轮搜索命中的 migration trigger/function 族包含：
- 0010 Design Revision / ADR Revision / Implementation Baseline immutable guards；
- 0011 Task Plan Revision immutable guard；
- 0013 Task Run Event append-only guard；
- 0016 Document Processing guards；
- 0025/0026/0030 ProjC lifecycle/immutability/member endpoint guards（该域后来在 0067 退役）；
- 0034 PC/ProjC proposal transition guards；
- 0050 `delivery.fill_task_code()` / `tg_task_fill_code`。

其中与 Task 本身直接相关的 DB trigger 是 0050 Task code fill；Task Revision / Product Acceptance / WorkPackage 关键业务不变量主要由应用服务负责，不能假设存在 DB trigger 自动补足。0068–0074 的 WP/Milestone/Defect DDL 未发现对应新增 trigger。

## 4. REST 路由与授权边界盘点

### 4.1 WorkPackage

`apps/pm-api/src/pm_work_packages.rs` blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`：
- `POST /v1/pm/work-packages`
- `GET /v1/pm/work-packages/{work_package_id}`
- `POST /v1/pm/work-packages/{work_package_id}/revisions`
- `POST /v1/pm/work-packages/{work_package_id}/realizes`
- `POST /v1/pm/work-packages/{work_package_id}/tasks/{task_id}`
- `POST /v1/pm/work-packages/{work_package_id}/evidence`
- `POST /v1/pm/work-packages/{work_package_id}/evaluations`
- `POST /v1/pm/work-packages/{work_package_id}/reopen`

handler 先解析 WorkPackage Project，再调用 `require_project_visible`；Primary Task assignment 额外读取 Task.project_id 并拒绝跨 Project。REST 面仍以 Project scope 定位 WorkPackage，未支持 Product-native / cross-Project WP。

### 4.2 WorkPackage traceability

`apps/pm-api/src/pm_traceability.rs` blob `5a07c707007c8dec92f25270f759caec1d4f6980`：
- WP Criterion upstream refs、decomposition refs；
- Task Criterion delivery refs、supportive；
- Project TR1/TR2、Requirement revision impact、deliverer lookup、Task delivery-ref mismatch 查询。
WP/Task 可见性分别解析 Project，再在服务层校验具体 Criterion 归属。

### 4.3 Product / Task Product / Product Acceptance

- `apps/pm-api/src/products.rs` blob `e753e621533439f924fd00594b0cca0cf7f0323d`：Product 创建、列表、详情、Project Products、Product Tasks、Product Member list/add/remove/appoint/demote、Product lifecycle、Product↔Project link list/create/end。
- `apps/pm-api/src/task_products.rs` blob `31f8a5dba9ee795b29ed3c631ea685fe5cf38328`：Task Product link list/add/withdraw；Product Acceptance list/record；Task traceability。
- Task Product / Acceptance handler 通过 `require_task_project` 定位 Project 并执行 Project visible gate；当前 REST API 不能处理无 Project 的 Product-native Task。
- Product handler 的成员操作由 Product 域应用服务实施 Membership/Owner 规则；Product Membership 并非 Project Membership。

### 4.4 Requirement / Milestone / Defect

- `apps/pm-api/src/pm_requirements.rs` blob `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6`：Requirement create/read/revision submit/confirm/reject/lifecycle/source/criteria 等；handler 使用 Project visible + human decision context。
- `apps/pm-api/src/pm_milestone_acceptance.rs` blob `bee51d6a32435fa52822263ece4a4f29a9147d82`：Milestone Acceptance baseline propose/approve/list、Milestone reopen、Acceptance list；读取 Milestone Project 并要求 Project visible。
- `apps/pm-api/src/pm_defect_triage.rs` blob `b691df2fac1f8f6584677bbc4e28872950b27b1d`：Issue defect refs list/register、triage list/record、defect ref materials。
- `apps/pm-api/src/pm_lists.rs` blob `25009bfd6664659e581812a7dcfa28e90be40ce3`：Project-scoped Requirements/Tasks/Milestones lists。
- `apps/pm-api/src/routes.rs` blob `99cbf06cde11b4eb772091bd502597ce42ac6e84` 汇总 merge 这些 router；外层 bearer auth，具体 Project visibility / human decision 由各 handler/service 承担。

### 4.5 MCP / non-REST callers

- `crates/pm-mcp/src/server.rs` blob `71763a8e27996a7a8ce056fae340878a85669f2a` 已检索；本轮未发现 WorkPackage/Product Acceptance/WorkPackage traceability 的 MCP 工具路由。MCP Task/Run 执行通道仍是独立 Project/Run 边界。
- Command Executor、Run Dispatch、Review、Outbox Worker 与内部应用服务不是 REST handler 的子集，必须作为独立调用面纳入 C-1；本轮已识别其部分 Task/Revision/Acceptance consumers，未声称全量 caller census 完成。

## 5. 应用消费者与锁边界

本轮直接核对应用服务文件：
- `crates/pm-application/src/work_package.rs` blob `143f7e13620d4843dfa0f279854f0b9f61182e5d`：WP create/revision/Requirement pin/Primary Task assignment/view；membership 与唯一性仍按 Project/Task。
- `work_package_evaluation.rs` blob `573cb83e601387375599c96c53e6f86696daa7c9`：Evidence record/invalidate、Evaluation、WP 行锁与状态推进。
- `work_package_milestone_acceptance.rs` blob `d0f98842415748c3f8522cec708dab578f2adea2`：Milestone row lock、Acceptance Revision/Criteria/Acceptance/Evidence 读写。
- `defect_triage.rs` blob `6cadd6df88ea972a54c01cd11ca460f5bccc29f7`：Issue/Requirement/WP/Task references 的存在性与修订核验、Defect Triage append 与关闭。
- `task_products.rs` blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`：Task Product links、Run Gate、Acceptance writer/gate。

已确认的关键应用约束：
- WP Evaluation 会锁 WP 根行；Milestone Acceptance baseline/approve/reopen 会锁 Milestone 根行。
- Task Primary assignment 依赖现有 Project-scoped Task；WP service 与 REST handler 均检查同 Project。
- Task Product membership 写入会锁 Product；Product gate 在 Run 领取路径读取/锁 Product，但不等同于 Task owner scope。
- Acceptance 与 Completed gate 的 Task lock 不对称、exact Revision 忽略、accepted_by actor mismatch 等第三轮差距继续成立。
- Requirement/Milestone/WP/Issue 的复合 FK 提供 Project 归属完整性，但多处仍以 Project 而非 Tenant+Project+Object 作为部分 FK 目标；必须在 C-2 authorization / C-4 migration 中明确处理历史与跨租户风险，不可只依赖 UUID 全局唯一作为业务授权。

## 6. 影响 DEV-TASK-140 的确定性结论

1. Product-owned WorkPackage 不能通过仅修改 `work_package.project_id` 或给它增加 Product FK 来完成；其 23 张关联对象、Project-scoped FK、Requirement/Milestone/Task 引用、REST 可见性、文档投影和应用消费者都要协同迁移。
2. Product-native Task 不是单表 nullable：Task.project_id 当前 NOT NULL，Task code unique 按 Project，且 Run、Task Criteria、Dependency、Repository、Policy Override、Waiting、Review、Continuation、Authorization、Outbox 等多个表和代码路径假设 Project 存在。
3. Product Owner 与 Task Product beneficiary 必须分开：现有 Run gate / Completed Acceptance gate 的依据是 `task_product`，不是 Product Task owner 字段。
4. Requirement、Milestone、Issue、WorkPackage 都是 Project-scoped 根；Product-wide 读写不能绕过现有 Project access boundary，必须由新的 Product authorization + explicit linked Project / effective association contract 取代，而不能把 Product Membership 当成 Project Membership。
5. 本轮检索到的 migration 无 PostgreSQL RLS policy；实际 tenant isolation 依赖复合 FK 和应用 SQL/handler predicate。未来 schema 设计要明确复合 FK 锚与读写过滤策略。
6. Evidence Contract Drift 不在本轮关闭：0070 Evidence 的持久化形状、runtime writer 和 DEV-PLAN-004 opaque source key / receipt 目标仍需逐字段矩阵对照。

## 7. C-1 状态与剩余工作

本轮完成：
- 75 个 migration 文件序列和关键领域 migration 的 schema evolution 核验；
- Task / Run / Requirement / Milestone / Product / WP / Defect 的主要 FK、索引与 Project scope 假设识别；
- 关键 REST 路由与 handler 授权入口；
- WP / Milestone / Defect / Task Product 的应用服务与锁入口抽样核验；
- RLS/trigger/function 的迁移层搜索结果整理。

仍未完成，因此 **C-1 继续 OPEN**：
- 将所有 75 migrations 的每一张 Task/WP/Requirement/Milestone/Run 关联表做规范化字段/FK/delete action/unique/index 机器可读矩阵，并逐列核对 schema evolution；
- 全部 425 个 pm-api / pm-application Rust 文件中所有读写者、动态 SQL、trait implementations、internal service callsites 的完整 census；
- 完整 REST method/path/handler/guard 矩阵（本轮覆盖主要领域路由，不等同全路由清单）；
- MCP tools 全集与调用者、Outbox/Scheduler/Worker/Review/cleanup/import/admin 所有消费者的逐项闭环；
- 所有跨租户读 SQL、ID-only 查询、Project fallback、错误 404/403 语义和负向测试矩阵；
- Evidence Contract Drift 独立字段矩阵与消费端回归。

C-2…C-5、Evidence Contract Drift、O-02：维持 OPEN。O-01 Option A：保持 Owner 已决定，不重开。

## 8. 授权边界

本轮未修改 `Idevance/ai-pm` 的源代码、DDL、migration、API、测试或运行数据；没有创建 ai-pm PR、backfill、merge、release、deployment。治理文档记录不代表 Owner Acceptance 或实现授权。
