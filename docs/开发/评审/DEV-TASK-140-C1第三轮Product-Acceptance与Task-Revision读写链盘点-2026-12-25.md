# DEV-TASK-140 — C-1 第三轮源码盘点：Product Acceptance / Task Revision 读写链（2026-12-25）

## 1. 结论与范围

本轮是 C-1 第三轮、围绕 Task Revision 与正式 Product Acceptance 的窄范围源码核验。它补充第二轮对 Task 创建者、WorkPackage 表族、REST/MCP 子集和 Evidence Contract Drift 的盘点；**不宣称 C-1 完成，也不是独立评审**。

- 实现仓库：`Idevance/ai-pm`
- 经 GitHub recent-commit 查询重新确认的 master HEAD：`277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- 本轮只读；没有修改 ai-pm。
- 治理仓库基线：`Idevance/dev-ai-om@62c0ee3d1518fa3eb87322a3f334c0ff948a9f0d`

本轮确认：正式 Product Acceptance 在当前实现中只有一个生产写入 SQL 路径（应用服务），由一个 REST POST handler 调用；一个 Completed gate 消费者；一个 Task traceability 历史读面。Task Revision 快照写入集中在一个 helper，但由多个正式创建/更新路径调用。当前实现与 V0.13 的 exact-revision 契约仍有多处可验证差距。

## 2. Product Acceptance 物理模型核验

### 2.1 Migration 0045

`migrations/0045_task_product_acceptance.sql` — blob `af81384aafefc535100a2af85184b13d2adba40c`：

- `task_product_acceptance.task_revision_id` 可空；没有指向 `task_revision` 的 FK。
- `task_id` 仅 FK 到 `delivery.task(id)`；`product_id` 仅 FK 到 `core.product(id)`；`tenant_id` 仅 FK 到 `core.tenant(id)`。没有 tenant+Task+Revision 复合 FK，也没有证明 Revision 属于同一 Task/tenant 的复合唯一锚。
- `accepted_by` 没有 `core.principal` FK。
- DDL 未定义 legacy 标记、legacy CHECK、normal-app-role 写入限制、RLS policy 或本表专用 trigger。
- 索引只有 task_id 与 product_id 两个普通索引；没有为“当前 Task Revision + Product + 最新决定”建立的专门索引。

### 2.2 Task Revision Migration 0042

`migrations/0042_task_revision.sql` — blob `024ad98e84e77540c31d4a52554d6c9ddf64f228`：

- `task_revision` 有 `UNIQUE(task_id, revision_no)`，但没有 `UNIQUE(tenant_id, task_id, id)`。
- Revision 的 `task_id` FK 单列指向 Task；`tenant_id` 与 `project_id` 是独立列，未由同一复合 FK 证明与 Task 一致。
- Task 当前指针 `current_task_revision_id` 仅单列 FK 指向 Revision，不能在数据库层证明被指向 Revision 属于同一 Task。
- 因此 V0.13 目标复合 FK 所需的 Revision 侧 tenant-safe anchor 当前不存在。

## 3. 正式 Product Acceptance 写入链

### 3.1 路由与 handler

`apps/pm-api/src/task_products.rs` — blob `31f8a5dba9ee795b29ed3c631ea685fe5cf38328`：

- Router 注册 `POST /v1/pm/tasks/{task_id}/product-acceptances`，handler 为 `record_acceptance_handler`。
- handler 先调用 `require_task_project`，要求 Task 可解析出 Project 并通过 `require_project_visible`。
- DTO 的 `task_revision_id` 是 `Option<Uuid>` 且 `serde(default)`；缺省可被接受并传入应用层。
- handler 把 `principal.principal_id` 同时作为 `accepted_by` 与 `AuditActor.principal_id` 传入，因此当前 REST 路径没有观察到 body 伪造 accepted_by 的入口；但 DTO 不包含 accepted_by。

### 3.2 唯一生产写入应用服务

`crates/pm-application/src/task_products.rs` — blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`：

- GitHub code search 对 `INSERT INTO delivery.task_product_acceptance` 的结果只有此应用服务生产写点；其余命中为测试查询/夹具。
- `record_product_acceptance` 先校验 result/scope/source，再调用 `requirement::require_human(pool, actor)`，并检查 Product Membership。
- Membership 查询使用 `accepted_by.unwrap_or(actor.principal_id)`；随后 INSERT 持久化原始 `accepted_by`。服务没有强制 `accepted_by == actor.principal_id`。内部调用方可用另一位 Product Member 通过 membership 检查并把该身份写成 accepted_by，而审计 actor 仍是调用者。
- 若 accepted_by 为 NULL，Membership 检查会回退 actor，但 INSERT 仍保存 NULL；因此数据库历史记录不保证记录实际验收人。
- `source` 接受 `human` 与 `platform_flow`，但服务无论 source 值如何都要求 human actor；当前唯一 REST caller 默认 human。故 platform_flow 在现有 service contract 中没有对应的非人类受信调用路径，字段值不能作为可信来源证明。
- Task 查询只取 `project_id`，没有 `FOR UPDATE`；Task-Product link 查询也不锁行。随后 INSERT acceptance。
- 写入事务与 audit/activity 同事务，但没有先锁 Task，也没有检查输入 Revision 是否存在、属于该 Task、属于同 tenant，或仍是 current Revision。

### 3.3 当前正式写入者矩阵

| Writer | 路径 | 身份来源 | Revision 行为 | 锁行为 |
|---|---|---|---|---|
| REST | `POST /v1/pm/tasks/{task_id}/product-acceptances` → `record_acceptance_handler` | Authenticated `AuthedPrincipal` | DTO 可空；不强制 current Revision | Project 可见性检查后进入 service；service 不锁 Task |
| 内部应用调用 | `record_product_acceptance` | `AuditActor` + 独立可选 `accepted_by` | 可传 NULL 或任意 UUID；无 same-Task/current 检查 | service 不锁 Task |
| 测试 | `crates/pm-application/tests/task_product_acceptance.rs`、`task_traceability.rs` | fixture actor | 多数验收夹具明确传 `None` | 测试直接验证旧语义 |

本轮未发现第二个生产 acceptance INSERT 路径；该结论限于当前 GitHub code search 命中与已读取文件，尚未用本地全仓 SQL AST/动态 SQL 扫描证明不存在拼接 SQL 或外部直连写入。

## 4. Product Acceptance 消费者

### 4.1 Completed gate：唯一业务门禁消费者

`crates/pm-application/src/command_executor/transition.rs` — blob `8f425c6a962e60d41fcbcc9695ba250a31e107b6`：

- `apply_task_transition` 先对目标 Task 执行 `SELECT ... FOR UPDATE`。
- 迁入 Completed 时调用 `task_products::acceptance_gate`；该入口之后再更新 Task status/revision。
- 因此 Completed gate 已持有 Task 行锁；Revision/状态迁移可与之通过 Task 行锁形成串行化前提。

`crates/pm-application/src/task_products.rs` 的 `acceptance_gate`：

- 查询当前有效 `task_product` Products。
- 对每个 Product，从该 Task 的全部 acceptance 中按 `created_at DESC, id DESC` 选最新一条。
- 只检查 result 是否 approved；没有按 `task_revision_id` 过滤，也没有与 `task.current_task_revision_id` 比较。
- 不检查 legacy/null Revision；历史记录可空且会被选作当前 Product 最新决定。
- acceptance writer 不锁 Task，因此与 Completed gate 的 Task-first lock 协议并不对称。即便 gate 本身持锁，也无法阻止未取得 Task 锁的 acceptance writer 并发插入。

### 4.2 历史读消费者

`crates/pm-application/src/task_traceability.rs` — blob `a9e630a3b45b4841ed4223448afab8780e778037`：

- `task_traceability` 查询 acceptance 历史，字段只包括 id/product/result/scope/accepted_by/created_at。
- 读模型未返回 `task_revision_id`、`source`、`evidence_ref`、`note`，因此当前 traceability API 无法展示验收所绑定的 Revision（即使历史行有值）。
- REST GET `/v1/pm/tasks/{task_id}/product-acceptances` 使用 `list_product_acceptances`，该列表 row 包含 task_revision_id；但这只是 Task-scoped REST 读面，不改变 traceability 聚合的缺列事实。

### 4.3 搜索范围内的消费者汇总

| Consumer | 用途 | 当前 Revision 语义 |
|---|---|---|
| `acceptance_gate` → `apply_task_transition` | Completed 前置门禁 | 忽略 Revision |
| `list_product_acceptances` → REST GET | 验收历史列表 | 返回可空 Revision，不校验归属 |
| `task_traceability` | 全链追溯投影 | 查询 acceptance，但投影丢弃 Revision |
| 测试 | 历史行为断言 | 多用 NULL Revision，未覆盖 exact-current gate |

没有发现其他生产服务按 acceptance Revision 做决策或筛选的命中；这仍是搜索索引范围内的结论。

## 5. Task Revision 写入与消费链

### 5.1 Revision 快照 writer

`migrations/0042_task_revision.sql` 定义表与当前指针。快照写入 helper：

- `crates/pm-application/src/pm_write/task_revision.rs` — blob `ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f`。
- 唯一 INSERT helper 为 `snapshot_and_insert`：读取 Task 契约与验收标准，INSERT Revision，再 UPDATE Task.current_task_revision_id。
- helper 本身不执行 Task `FOR UPDATE`；并发正确性依赖调用方事务此前已锁 Task 或创建 Task 尚未并发可见。

已搜索到的正式调用位置：

| Caller | 路径 | 调用场景 |
|---|---|---|
| `pm_write::create_task` | `crates/pm-application/src/pm_write/task.rs` — blob `d8b5a91117a3b9140b919295e22bb67264d6e17a` | 新建 Task 初始 Revision；同模块更新路径为实质执行契约变更生成新 Revision |
| Command executor | `crates/pm-application/src/command_executor/executor.rs` — blob `3e73c8bc2628a5ba661658772e85a0fde3dd1969` | 命令通道建 Task；另有 Task 执行契约更新路径 |
| TaskPlan | `crates/pm-application/src/task_plan.rs` — blob `f63c16450477d815aa3fe05a5c364fdd6fc3d8d0` | 已批准 Plan Revision materialize Task 时创建初始 Revision |

### 5.2 Revision 消费者（当前已命中）

- Run 创建：`run_dispatch/port.rs` 从 Task.current_task_revision_id 固定写入 `task_run.task_revision_id`；Run context 以固定 Revision 解释执行依据。
- Review：`review/queue.rs` 与 `review/worker.rs` 创建 Review Run 时读取当前指针写入 Run Revision。
- Revision 历史读面：`task_revisions.rs` 查询 Revision timeline、active 指针、Run count 和 stale active Runs。
- Task traceability：`task_traceability.rs` 读取当前指针和 Revision 历史。
- Dependency/read projections：`task_dependency.rs`、`rows.rs`、`task_products.rs::write_run_gate_snapshots` 使用当前 Revision 作为前置交付物/依赖快照输入。
- Product Acceptance 当前没有遵循同样的 exact-current Revision 消费语义。

本轮没有把所有 Run/Review/Outbox/cleanup 的 Revision 消费者逐个展开到完整调用图；这些仍纳入 C-1 全量读写者 census。

## 6. 并发与身份差距（证据事实，不是实现方案）

1. **Acceptance write freshness：** 当前 writer 不锁 Task、不比较 current pointer；旧 Revision 或任意 Revision ID 可写入，NULL 也可写入。
2. **Acceptance vs Completed race：** Completed transition 锁 Task 后读 acceptance；acceptance writer 不取同一 Task 锁，因此不能用现有锁协议证明写入与 Completed gate 串行。
3. **Revision referential integrity：** acceptance 的 Task、Revision、Tenant 是三个独立 FK/列，没有复合约束证明它们属于同一 Task/tenant。
4. **Actor identity：** `accepted_by` 的 membership subject 与审计 actor 可不同；REST 当前传相同值，service contract 未封口。
5. **Traceability projection：** 聚合追溯读面丢弃 Revision identity，无法从该面验证验收针对哪一版执行契约。
6. **Source semantics：** `platform_flow` 可写入但同样强制 human actor；未发现可信 platform caller。

以上与 V0.13 目标中的 exact Revision、Task-first lock、trusted human identity 和 legacy handling 直接相关；属于源实现现状，不应写成已实现或已验证通过。

## 7. 证据文件清单

| 文件 | Blob SHA |
|---|---|
| `migrations/0042_task_revision.sql` | `024ad98e84e77540c31d4a52554d6c9ddf64f228` |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` |
| `crates/pm-application/src/command_executor/transition.rs` | `8f425c6a962e60d41fcbcc9695ba250a31e107b6` |
| `crates/pm-application/src/pm_write/task_revision.rs` | `ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f` |
| `crates/pm-application/src/pm_write/task.rs` | `d8b5a91117a3b9140b919295e22bb67264d6e17a` |
| `crates/pm-application/src/command_executor/executor.rs` | `3e73c8bc2628a5ba661658772e85a0fde3dd1969` |
| `crates/pm-application/src/task_plan.rs` | `f63c16450477d815aa3fe05a5c364fdd6fc3d8d0` |
| `crates/pm-application/src/task_traceability.rs` | `a9e630a3b45b4841ed4223448afab8780e778037` |

## 8. C-1 disposition

本轮把 Product Acceptance / Task Revision 的一个关键纵向切片补齐为可追溯的 schema → route/handler → application writer → gate/reader → revision writer/caller/consumer 证据链。它**不关闭 C-1**。

仍需完成：
- 0001–0075 全部 migration 的直接/间接 Task 引用、FK actions、unique anchors、indexes、triggers/functions、RLS 与动态 SQL 核验；
- 所有 Task root writers 的完整 caller census，以及所有 Project/Task/Product/WorkPackage/Run/Requirement/Milestone/evidence readers/writers/projections；
- REST/MCP 完整 method/path/handler/authorization matrix；
- Outbox、scheduler、claim、Review、continuation、cleanup、audit/activity、admin/import 的完整消费者图；
- 测试矩阵与负向授权/并发覆盖核验。

C-1：**OPEN**。Evidence Contract Drift：**OPEN**（本轮仅确认 Product Acceptance 与 Revision 的交叉消费，不替代 Evidence 专项矩阵）。C-2…C-5、O-02 维持 OPEN。O-01 Option A 仍是 Owner 已决定事项，不重开。

## 9. 授权边界

本轮仅只读源码审计与 dev-ai-om 治理文档记录。没有 ai-pm source/schema/migration/API/test 变更；没有 backfill、PR、merge、release、deployment；没有 Owner Acceptance，也没有实现授权。
