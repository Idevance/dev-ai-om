# DEV-TASK-140 — Alpha 实现规划 V0.1

- Date: 2026-12-25
- 状态：**Proposed（实现规划候选；待 Owner 审查；实现未授权）**
- Parent: [DEV-TASK-140](../任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- 权威设计基线：[Product-owned WorkPackage — Alpha 收敛设计候选 V0.15](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md)，精确 blob `d4489ad061da89bac3bccd18d1827322f0705107`（已在本仓库 HEAD 逐字校验一致）
- Owner Acceptance：[DEV-DECISION-140 — V0.15 Alpha 设计基线 Owner Acceptance（2026-12-25）](../../治理/DEV-DECISION-140-V0.15-Alpha设计基线Owner-Acceptance-2026-12-25.md)（blob `09e3d511…`）— **ACCEPTED WITH CONDITIONS**；本规划即该决策 §2 条件 3 所指的 focused implementation design
- 上游评审：[DEV-REVIEW-140 V0.15 Alpha 有界复审报告（2026-12-25）](../评审/DEV-REVIEW-140-V0.15-Alpha有界复审报告-2026-12-25.md) — PASS WITH CONDITIONS（0C/0M/2 Minor/2 Observation）；同助手一致性复审，**非独立评审**
- 实现仓库基线：`Idevance/ai-pm` `origin/master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26`（2026-12-25 fetch 实取；与 V0.15 pin 及 C-1 四轮盘点锚完全一致）
- 授权边界：本文档仅为实现规划。**Implementation Authorization: NOT GRANTED**（见 §13）
- **时点差增注（2026-12-25，控制会话；实现激活前必读）**：本规划落笔后，`ai-pm master` 已由 `277ff0b1` 前进至 **`5be8ccd8`**（同日并入：human-attention 聚合读面 `f94c6227` + goal-chat 后端栈 #81/#82/#83 `825e2f32`/`4dd73646`/`86b72450` + 测试对齐 `58954890`）。对本规划的直接影响：① **迁移编号**——master 已占用 0076/0077/0078（goal_chat schema），本规划「新迁移 0076+」一律顺延为 **0079+**（T-01/T-02/T-03 编号相应平移）；② **变更面追加**——`authz.rs` 谓词已被 GAP-2 Product 支扩展、`human_attention.rs` 与 goal_chat REST 为新增面，T-07 REST/谓词任务须基于当前 HEAD 重新对账；③ 其余结论（Owner XOR、Fresh bootstrap、8 任务拆分、评审门禁）不受影响。实现激活时的 HEAD 重复核（本规划自带要求）以此增注为起点。

---

## 0. 认知上下文加载记录（AGENTS.md §1.1 合规）

实际查阅来源（均为 2026-12-25 实读，版本已核对）：

| 来源 | 版本/提交 | 用途 |
|---|---|---|
| `docs/认知/README.md`、`docs/认知/加载-策略.md` | dev-ai-om main `e866b3a9` | §1.1 强制入口 |
| V0.15 设计基线（blob 逐字校验） | blob `d4489ad0…` | 权威领域/持久化目标 |
| DEV-DECISION-140（blob `09e3d511…`） | 同上 | Acceptance 条件与授权边界 |
| DEV-TASK-140 任务契约（blob `cb9a8b6b…`） | 同上 | 目标/非目标/AC |
| result/DEV-TASK-140/README.md（blob `ff5c3a23…`） | 同上 | V0.1–V0.15 评审史、C-1 四轮盘点、O-01 裁决 |
| DEV-REVIEW-140 V0.15 复审报告 | dev-ai-om main `e866b3a9` | 2 Minor + 2 Observation 原文 |
| `protocol/catalog/README.md` | dev-ai-om main `e866b3a9` | §1.3 协议命中（见 §0.2） |
| `docs/治理/技术-决策-基线-登记册.md` | dev-ai-om main `e866b3a9` | §1.4 强制项命中（见 §0.3） |
| ai-pm 只读快照 `D:/projects/ai-pm-ref-140` | `origin/master @ 277ff0b1` detached worktree | §3 全部源码证据 |

**认知领域披露：** KB/PC/ProjC 独立服务尚未实现（协议目录登记：遗留实现 2026-12-17 退役，congition 仅落地 cognition-fs / pc-catalog 组件库）。本任务的三个认知领域上下文以 dev-ai-om 治理文档索引（已读）与 ai-pm 源码证据（已读）承载，无缺失领域被假装加载。

### 0.1 评审条件承接（dispatch §6 / V0.15 复审 m-01/m-02/O-01/O-02）

| 条件 | 本规划承接位置 |
|---|---|
| Minor m-01：Product–Project link 撤回四行为测试 | §6.4 授权设计 + §10 测试计划 TC-05（显式四断言） |
| Minor m-02：排除「平台级通用 Migration Program」≠ 豁免 Alpha 有界切换方案 | §9 即该有界方案；§9.0 显式声明 |
| Observation O-01：同助手复审非独立评审 | §12 列为独立门禁：本文档与 V0.15 基线的独立评审均为实现授权前置 |
| Observation O-02：基线已 pin 但本轮须自行盘点源码 | §3 为本轮实盘点证据（3 路并行有界盘点） |

### 0.2 协议命中（AGENTS.md §1.3）

- `IVP-AI-PM-HTTP-001`（AI-PM HTTP API 清单，状态「现有 API；待提取到路由级别」）：Alpha 新增/变更 REST 路由属对外可观察契约变更，实现变更集必须随迁该清单（登记于 §11 T-07）。
- `IVP-AI-PM-MCP-001`（内嵌 `/mcp` 26 工具）：Alpha 不新增 MCP 工具；须提供「unbound Product-owned Task 在 MCP 面不可达」的负向证明（§6.5、§10 TC-03）。
- 无新增跨仓库协议；本 Alpha 为 ai-pm 单仓库内变更。

### 0.3 技术决策基线登记册命中（AGENTS.md §1.4）

- TB-006（跨程序通信协议优先）→ §0.2；TB-008（idevance 命名）→ 新路由/新迁移命名遵循；TB-012（部署与镜像来源）→ §9 切换包镜像须来自已批准管道；TB-014（事件发布：RabbitMQ + 事务性 outbox 方向）→ Alpha 不改 outbox 传输，仅防御性 guard（§4 Worker 行）；TB-015（前端列表-详情分离）→ 新增 detail 路由保持可独立寻址（§7）；TB-016（先查共享能力目录再实现）→ 实现任务开工前对新增能力执行目录命中检查（列入 T-04/T-06 验收）。

---

## 1. 目标与范围重申

按 V0.15 §1/§8：Alpha 交付 Product-owned WorkPackage 与 Product-native Task——Task Owner XOR（`owner_project_id` XOR `owner_product_id`）、可空 Project 执行上下文、WP 跨 Project 组织 Task、四边界授权隔离、exact-Revision Product Acceptance、有界 Evidence 最小契约、Product 文档稳定身份；明确不做：全仓普查、跨 Project 执行图、跨 Project Task 依赖、Requirement/Milestone/Issue/Repository/Run 的 Product 化、历史回填、平台级 Evidence 统一、未触及路径的 MCP/worker/admin 全量矩阵、旧 API 删除、平台级迁移程序。

本规划解决 V0.15 §11 全部六项 design-freeze 交付：触面矩阵（§4）、Product/WP 投影身份（§5.7）、Evidence 最小字段与来源授权（§5.6）、切换模式选择与精确边界（§9）、IV-ACCESS-001 角色/动作映射（§6）、全部执行入口拒绝 unbound Task 的证明（§6.5 + §10 TC-03）。

## 2. 最新源码 HEAD

- `Idevance/ai-pm` 默认分支 `master` HEAD = **`277ff0b1922eb575d683e40dbe50e9477ebc1f26`**（2026-12-25 经 SSH fetch 实取；提交信息 `docs: define Product membership access to associated Projects`）。该提交为 docs-only（仅 `AGENTS.md` 9 行，git show --stat 核验），即**代码基线与 C-1 四轮盘点、V0.2 独立评审所用 blob 完全一致**，既往 pinned 证据（各评审报告 §12 blob 表）经 HEAD 一致性核验后可直接引用。
- 治理仓库基线：dev-ai-om `main @ e866b3a9`（本地 = origin/main 实测）。
- 只读快照：`D:/projects/ai-pm-ref-140`（detached worktree @ 277ff0b1），本规划全部源码引用以该快照为准。
- **实现激活时必须重新 fetch 并复核 HEAD**（V0.15 §11 / DEV-DECISION-140 条件 3）；若 HEAD 前进，增量面按 §4 矩阵逐行补核，不重开全仓普查。

## 3. 源码盘点证据（有界）

盘点方式：3 路并行只读盘点（Task 核心链 / WP+API+投影+Worker / 组织+授权+Evidence）于快照执行，覆盖 V0.15 §8 边界内全部可能创建、读取、绑定、验收、执行 Product-native Task / Product WorkPackage 的路径；与既有 C-1 四轮盘点报告（同 HEAD，pinned blob）交叉印证。关键证据（`文件:行号` 均指快照）：

### 3.1 Task 根表与创建链

| 事实 | 证据 |
|---|---|
| `delivery.task.project_id NOT NULL`；无任何 owner 列（`owner_project_id`/`owner_product_id` 全 migrations grep 零命中） | `migrations/0001_baseline.sql:1680-1706`；0042/0044/0045/0050 alter 清单 |
| Task 13 值状态机 `draft…superseded`（CHECK） | `0001_baseline.sql:1705` |
| PK `(id)`；`UNIQUE (tenant_id, id)`（tenant-safe 锚已存在）；复合 FK `(tenant_id, project_id) → core.project(tenant_id, id)`；`UNIQUE (project_id, id)` | `0001_baseline.sql:4497/4681/8181/4513` |
| Task code：`UNIQUE (project_id, lower(code))`（不含 tenant）；格式 CHECK `^(PM|P)-[A-Z0-9]{3,32}$`；触发器 `tg_task_fill_code → delivery.fill_task_code()` 按 `(tenant_id, project_id)` 生成 `PM-NNN` 连续号，撞号回退 `P-<id前8位>` | `migrations/0050_task_code.sql:14-57` |
| 创建写路径共 4 条：① `pm_write::create_task`（缺省/未知 Project → 404）`crates/pm-application/src/pm_write/task.rs:6,12-19,91-109`；② 命令执行器批量红线 `create_tasks` `crates/pm-application/src/command_executor/executor.rs:720,815-822`；③ CreateTask 命令 `executor.rs:981,997-1003`；④ TaskPlan materialize `crates/pm-application/src/task_plan.rs:1085,1161-1177`；另 AI 域 `crates/pm-ai/src/discovery_context.rs:1374` 一处 INSERT（project-scoped AI 特性） | 本轮实盘点 |
| `core.project` / `core.principal` / `core.product` PK 均为单列 `(id)`；`(tenant_id, id)` 仅作复合 FK/UNIQUE 使用 | `0001_baseline.sql:4066/4026`；`0038_org_model_phase1.sql:35-47` |

### 3.2 状态机 / 执行入口 / Revision / Acceptance

| 事实 | 证据 |
|---|---|
| Task 状态变更唯一受守卫入口 `apply_task_transition`（终态取项目级图锁 → `FOR UPDATE` + 乐观锁 → 域校验 → E2 门（迁入 Ready 仅 Human/Service）→ TR3 ready 门（`work_package_traceability::tr3_ready_gate`）→ Completed 验收门 → UPDATE） | `crates/pm-application/src/command_executor/transition.rs:47,61-165`；域规则 `crates/pm-domain/src/task_transition.rs:32-179` |
| PATCH 直写路径走同一 `validate_transition` 但 facts 全 false（无法完成 Ready/Reviewing→Completed），且不调用 `acceptance_gate`；manual completion 强制 human 且仍过验收门 | `pm_write/task.rs:173,241-276`；`transition.rs:267-313` |
| Run 链门禁：claim 依赖门（`task_dependency.rs:132`）+ Product 门（`product_gate_denied`，锁全部有效 `task_product` 行）+ 门禁快照；调度落点锁序 `run → task` 且按 `project_id` 绑定复核 | `run_dispatch/claim.rs:323,409,722,755,1027`；`run_dispatch/sem_dispatch.rs:105-138` |
| `TaskReady` outbox 事件 → `TaskReadyHandler` 为可调度任务创建待执行 Run（同事务 `blocked→ready` 解锁） | `pm-application/src/outbox.rs:107-147`；`pm-infrastructure/src/outbox_handlers.rs:29-47`；`task_dependency.rs:618-626` |
| `delivery.task_revision`：UNIQUE `(task_id, revision_no)`；无 `(tenant_id, task_id, id)` 复合锚；`task.current_task_revision_id` 单列 FK；唯一写者 `snapshot_and_insert`（5 个调用点：task 创建/实质更新/两条 executor 路径/materialize） | `migrations/0042_task_revision.sql:12-42`；`pm_write/task_revision.rs:23-97` |
| `delivery.task_product_acceptance`（0045）：`task_revision_id` **可空**、无 Revision FK/复合约束；`accepted_by` **可空且无 principal FK**；追加式历史（无唯一锚）；服务 `record_product_acceptance` 接受独立 `accepted_by` 参数（`accepted_by.unwrap_or(actor.principal_id)` 作 membership 校验主体）→ actor 可不等；REST 固定传 `Some(principal.principal_id)` | `migrations/0045_task_product_acceptance.sql:11-45`；`task_products.rs:376-474`；`apps/pm-api/src/task_products.rs:68,182-211` |
| Completed 门禁 `acceptance_gate`：仅取每个有效关联 Product 最新一条按 `created_at`，**不比较 task_revision** | `task_products.rs:562-584` |
| `delivery.task_product`：`project_id NOT NULL`；active 唯一锚 `(task_id, product_id) WHERE withdrawn_at IS NULL`；消费点 = Run claim Product 门 + Completed 门 | `migrations/0044_run_start_gates.sql:19-38`；`task_products.rs:119-207,254-289` |

### 3.3 WorkPackage 族 / API / 投影 / Worker

| 事实 | 证据 |
|---|---|
| WP 相关 23 表（0068×9 + 0070×5 + 0071×4 + 0072×3 + 0073×2）全部 `tenant_id + project_id NOT NULL` 双列覆盖、复合 FK 锚定 `core.project(tenant_id, id)`；0074 仅 ALTER 两列 | 逐表清单见 result/DEV-TASK-140/README.md 16 节 + 本轮逐 migration 核验 |
| `work_package_task` PK `(tenant_id, project_id, task_id)`，双侧复合 FK 使 Task 与 WP 必然同 Project（DB 层强制，跨 Project membership 不可表示） | `migrations/0068_work_package_domain.sql:203-217` |
| WP 根 code 唯一锚 `(tenant_id, project_id, code)` | `0068:38` |
| WP REST 8 路由全部 Project 嵌套或 `require_project_visible`；`assign_task` handler 显式比较 `task.project_id ≠ wp.project_id → 404`（REST 层拒绝分支存在但无直接测试） | `apps/pm-api/src/pm_work_packages.rs:27-308`（拒绝分支 `:170-179`） |
| WP 服务全签名带 `project_id`（create/revision/pin/assign/view）；Primary 每 Task 至多一个（幂等冲突语义） | `crates/pm-application/src/work_package.rs:78-84,177-188,225-231,300-307,462-467` |
| Git 投影：doc key `wp-{work_package_id}`（全局 uuid，稳定）；写锁 `pg_try_advisory_lock(hashtextextended(lock_key(project_id)))` **project-keyed**；`ai.project_document.project_id NOT NULL`（0001），tenant 由 project 反查；0069 仅扩 doc_type/命令白名单 | `work_package_projection.rs:22-23,67-71,151-170`；`knowledge_write_coordinator.rs:74-90`；`0001_baseline.sql:1083-1095`；`0069_wp_doc_type.sql:9-20` |
| Evidence：`work_package_evidence` 直存 `evidence_id/evidence_revision_id/evidence_uri/content_hash/authority_status`；`record_evidence` 直接 bind 调用方输入，**无任何来源授权校验**；Milestone acceptance evidence 由 sign_acceptance 命令载荷直存；全仓无来源授权检查代码与测试 | `0070:20-41`；`work_package_evaluation.rs:46-123`；`executor.rs:460-519`；负例仅 DB 约束（`i6b_db_constraints.rs:186`） |
| MCP 26 工具全部强制 `project_id`（claim/progress/submit 另需 run id + lease）；**不存在任何 WP 或 Product Acceptance MCP 工具** | `crates/pm-mcp/src/server.rs:74-581`；`tools.rs` Args 结构 |
| Worker/事件：outbox `SKIP LOCKED` 租约派发；与 Task 状态联动仅 `TaskReady`（→建 pending Run）；无其他按 Project 轮询 `delivery.task` 的 worker | `pm-infrastructure/src/outbox_worker.rs:64-113`；`outbox.rs:117-145` |

### 3.4 组织模型 / 授权 / Evidence 授权

| 事实 | 证据 |
|---|---|
| `core.principal.kind ∈ {human, dev_agent, ai_pm, service}`；`core.project_member.role` 六值；`core.product_member.role` 双值 `owner/member`（PK `(product_id, principal_id)`；Team Member 不自动成为 Product 成员）；Product 管理面授权事实源 = `core.team_member` | `0001_baseline.sql:1222-1246,1287-1293`；`0038:6-32`；`0040_product_membership.sql:2-22`；`apps/pm-api/src/products.rs:6-7` |
| `core.product_project_link`：active 唯一锚 `(product_id, project_id) WHERE withdrawn_at IS NULL` + 软撤回列（`withdrawn_by/at`）；REST 已有 `POST /v1/pm/products/{id}/links`、`POST /v1/pm/product-links/{link_id}/end`；`GET /v1/pm/products/{product_id}/tasks` 已存在 | `0038:49-61`；`0047_product_link_withdraw.sql:5-12`；`apps/pm-api/src/products.rs:36-78` |
| 授权谓词：`CallerScope {TrustedHuman, ExplicitGrant}`（`auth_mode` 分流）；`project_visibility_predicate`（TrustedHuman → owning Team 人类有效成员；ExplicitGrant → `core.project_member` 行存在）；`require_project_visible` 不可见即 404 | `crates/pm-application/src/authz.rs:34-88,251-283`；`apps/pm-api/src/support.rs:225-252` |
| **`require_product_visible` 不存在**；唯一 Product 上下文谓词是 feeds.rs 私有函数（TrustedHuman → product JOIN team_member；ExplicitGrant → false fail-closed） | `apps/pm-api/src/feeds.rs:208-239` |
| **IV-ACCESS-001 未实现**：277ff0b1 为 docs-only；全仓 grep `product_access`/`associated_project` 零命中；`project_visibility_predicate` 两分支均不含 product 表；相关测试不存在 | 本轮实盘点 + result/DEV-TASK-140/README.md V0.2 评审 R7-F01 |
| Human/Agent 区分：DB `kind` 列 + REST `auth_mode` + 红线闸（`sign_acceptance → required_role: authorized_acceptor`，非 Human 被 `RedLineBlocked`）+ `require_human_conn`（查库 kind）；团队凭据 Actor 结构性不携带个人 principal；**个人 cpk_ 凭据注入 HumanActor，kind 区分只发生在查库谓词层** | `executor.rs:57-62`；`policy_engine.rs:51-53`；`requirement.rs:218-233`；`auth.rs:130-148,246-249,276-306,375-381`；`caller.rs:139-158` |
| Tenant 隔离：**无 RLS**（migrations grep 零命中）；应用层谓词统一带 tenant 配对；0063 复合外键兜底；`ct` claim 为真即 403 | `authz.rs:20`；`auth.rs:379-381`；测试 `principal_identity.rs:130` 等 |
| 测试面缺口（本规划须补）：task_product 写端点与 manual completion 无 REST 直接测试；跨 Project Task 拒绝分支无直接测试；Evidence 来源授权无测试 | `pm_writes.rs`/`acceptance.rs`/`pa07_reads.rs` 覆盖面核查 |

---

## 4. Change Surface Matrix

图例：P0=新迁移，S=服务层，R=REST 层，T=测试。「影响范围」含直接改动文件与必须保持不变的邻接面。

| 层级 | 当前实现（证据） | 需要变化 | 影响范围 | 证据 |
|---|---|---|---|---|
| **Database** | `delivery.task`：`project_id NOT NULL`、无 owner 列、code 唯一 `(project_id, lower(code))` | +`owner_project_id`/`owner_product_id` 可空列 + XOR CHECK + Project-owned 上下文 CHECK + tenant-safe owner 锚 + product code 唯一索引 + `project_id DROP NOT NULL` | `delivery.task` 及全部引用其 `(project_id, id)` 复合 FK 的下游表（task_revision/task_run/task_criterion_delivery_ref/defect_ref/…）——FK 目标不变，仅允许 NULL 源列的表不受影响；含 NOT NULL `project_id` 语义的下游在 §5.2 逐表处置 | §3.1；`0001:1680-1706`；`0050:31` |
| **Database** | WP 23 表全 Project-scoped；`work_package_task` DB 层强制同 Project | WP 根及 9 张 WP 域子表换 Product 锚（§5.2）；`work_package_task` 改 tenant-safe task FK；Requirement/Milestone/defect 侧保持 Project 域、WP 侧改跨域显式引用 | 0068×9、0070×5、0072×3、0073 内 WP 侧列；0071 Milestone 族**不动** | §3.3；`0068:203-217` |
| **Database** | 0045 acceptance Revision 可空无 FK；accepted_by 无 principal FK；task_product.project_id NOT NULL；evidence 无来源列 | acceptance：Revision NOT NULL + 复合 FK + accepted_by principal FK + 每 Revision 每 Product 唯一；task_product.project_id 可空；evidence +`source_project_id`（可空）+ authority_status CHECK | `delivery.task_product_acceptance`、`delivery.task_product`、`delivery.work_package_evidence`、`delivery.task_revision`（+tenant 复合锚） | §3.2；§5.4–5.6 |
| **Migration** | 0001–0075 已应用，不可改写 | 新增 0076+ 前向迁移（编号以合并时点顺延）；**以空表为前提**（§9 切换顺序门禁：先 reset 后部署） | `migrations/` 新文件；`_sqlx_migrations` 仅追加 | V0.15 §5.7 |
| **Domain** | `task_transition.rs` 30 条边 + 守卫；无 owner 概念 | 新增 unbound guard：`owner_product_id IS NOT NULL AND project_id IS NULL` 时拒绝一切进入执行态（ready/claimed/running/…）的边；owner 归属不随 transition/binding/WP membership 改变（领域不变式成文） | `crates/pm-domain/src/task_transition.rs`；不变式单测 | §3.2；`task_transition.rs:32-179` |
| **Repository** | `list_tasks(tenant, principal, project, …)` 按 project 过滤；各 repo 以 `(project_id, id)` 复合键读 Task | Task 读写仓库支持 owner 分面（product-owned 列表/详情）；跨域 membership 读写（`(tenant, wp_id, task_id)`）；查询谓词含 owner/execution 拆分 | `pm_lists.rs:269-290` 对应 repo；`work_package*` repo 查询 | §3.3；§5.2 |
| **Service** | 4 条创建路径全部 project 前置（§3.1）；acceptance writer 不锁不校验 Revision；WP 服务全 project 参数 | ① product-native 创建入口（统一 owner 规则，4 条路径逐一处置：REST/product 路由新增；executor 两条红线命令维持 Project 域并加 owner 断言；materialize 维持 Project 域；discovery 维持 Project 域）；② binding 服务（active link 锁内校验 + 双侧授权）；③ acceptance writer 重写（Task 根锁 + current Revision 校验 + actor 强制）；④ `acceptance_gate` 重写（exact-Revision）；⑤ WP 服务 Product 化 + membership 跨 Project；⑥ evidence 登记/评估来源授权 | `pm_write/task.rs`、`command_executor/*`、`task_plan.rs`、`transition.rs`、`run_dispatch/claim.rs`、`task_products.rs`、`work_package.rs`、`work_package_evaluation.rs`、`work_package_traceability.rs`（读面授权）、`work_package_projection.rs` | §3.1–3.3；§5；§6 |
| **API** | WP 8 路由 Project 授权；Task REST 面 `require_task_project` 只信 `task.project_id`；无 product 任务路由；acceptance DTO 的 `task_revision_id` 可省略 | 新增：`POST/GET /v1/pm/products/{product_id}/tasks`、`POST /v1/pm/products/{product_id}/tasks/{task_id}/execution-binding`、`POST/GET /v1/pm/products/{product_id}/work-packages`、`DELETE /v1/pm/work-packages/{id}/tasks/{task_id}`；改造：WP 路由授权换 Product 谓词、Task 详情/修订/PATCH/acceptance 按 owner 分支授权、`task_revision_id` 必填 422；不变：全部 Project 执行路由（mark-ready/transitions/repositories/dependencies/runs） | `apps/pm-api/src/pm_lists.rs`、`pm_tasks.rs`、`pm_writes.rs`、`pm_work_packages.rs`、`task_products.rs`、`products.rs`、`support.rs`、`routes.rs`；`IVP-AI-PM-HTTP-001` 随迁 | §3.3；§7 |
| **Authorization** | 无 Product 谓词；IV-ACCESS-001 未实现；acceptance actor 可不等；红线闸已有 | 新增 `require_product_member` 谓词（§6.2）；acceptance 双闸强制（auth_mode + DB kind + actor≡accepted_by）；binding 双侧授权；WP 读面 Product 上下文授权（IV-ACCESS-001 分层，§6.1） | `authz.rs`、`support.rs`、各 handler；`IVP-AI-PM-MCP-001` 负向证明 | §3.4；§6 |
| **Projection** | `ai.project_document` project-keyed；锁 project-keyed；doc key `wp-{id}` | `ai.project_document` +`owner_product_id` 可空 + scope CHECK（work-package 文档 Product 化）；白名单 +`bind_product_work_package_projection`；`knowledge_write_coordinator` 增加 product 锁键；doc key 不变 | `0001:1083-1095`、`0069`、`work_package_projection.rs`、`knowledge_write_coordinator.rs` | §3.3；§5.7 |
| **Worker** | `TaskReadyHandler` 为 ready 任务建 Run；dispatch 按 project 绑定；claim Product 门/依赖门 | 防御性 guard：`TaskReadyHandler` 建 Run 前断言 `task.project_id IS NOT NULL`（unbound 不可达的纵深防御）；dispatch/claim 不需要语义变化 | `pm-infrastructure/src/outbox_handlers.rs:29-47`；`run_dispatch/sem_dispatch.rs:122-138` | §3.3；§6.5 |
| **Tests** | 现有 WP/task/acceptance 测试（§3.4 缺口清单）；`#[sqlx::test(migrations)]` 模式 | §10 全套新测试（13 族）；既有测试随 schema/service 演化修订（同 Project 语义测试保持通过） | `crates/pm-application/tests/*`、`apps/pm-api/tests/*`、template1 重 stamp 流程 | §10 |

**不做的事**（矩阵显式排除，防蔓延）：`crates/pm-ai`（discovery AI 域）、SEM/Runner 仓库、`pm-mcp` 工具集、0011/0015 schedule 域、milestone acceptance 族 schema、requirement/milestone 聚合本身、旧 API 删除。

## 5. 目标领域与持久化设计

### 5.1 Task Owner XOR 与可空执行上下文（delivery.task）

目标形态（DDL 级意图，逐列细节由实现任务 T-01 出可执行迁移）：

- 新增 `owner_project_id uuid NULL`、`owner_product_id uuid NULL`：
  - `owner_project_id` 复合 FK `(tenant_id, owner_project_id) → core.project(tenant_id, id)`（锚已存在，`0001:8181` 同款）；
  - `owner_product_id` 复合 FK `(tenant_id, owner_product_id) → core.product(tenant_id, id)`——**前提：迁移先补 `core.product UNIQUE (tenant_id, id)` 锚**（现仅单列 PK，`0038:35-47`，实现时核验）。
- XOR：`CHECK ((owner_project_id IS NOT NULL) <> (owner_product_id IS NOT NULL))`。
- Project-owned 不变量：`CHECK (owner_project_id IS NULL OR project_id = owner_project_id)`（Project-owned Task 的执行上下文恒等于其 Owner Project）。
- `ALTER COLUMN project_id DROP NOT NULL`（现有复合 FK `(tenant_id, project_id)` 对 NULL 行自动不约束）。
- 锚与索引：
  - 保留既有 `uq_task_tenant_id (tenant_id, id)`（跨域复合 FK 的统一锚）；
  - 新增 `uq_task_tenant_owner_project (tenant_id, owner_project_id, id)`（Project-owned 复合 FK 消费者沿用）、`uq_task_tenant_owner_product (tenant_id, owner_product_id, id)`（Product-owned 锚；NULL 自动互异，无需 partial）；
  - 既有 `idx_task_project_status (project_id, status)` 保留（NULL 行自然不命中）。
- Task code 命名空间：project-owned 沿用 `uq_task_code_project (project_id, lower(code))`；product-owned 新增 `uq_task_code_product (tenant_id, owner_product_id, lower(code)) WHERE owner_product_id IS NOT NULL`；格式 CHECK 放宽为 `^(PM|P|PT)-[A-Z0-9]{3,32}$`，`fill_task_code` 触发器增加 product 分支（按 `(tenant_id, owner_product_id)` 生成 `PT-NNN`，撞号回退规则沿用）。`PT-` 前缀为候选命名（V0.5 提案遗留的具体化），实现评审可改常量。
- **不变式**：Owner 由创建时的路由上下文决定，之后任何操作（binding、WP membership、transition、assignee 变更）不得改变 `owner_project_id`/`owner_product_id`（应用层断言 + 测试）。
- Tenant 隔离：沿用无 RLS 现状，靠 tenant 列配对谓词 + 复合 FK（`authz.rs:20` 约定）；新增列全部参与 tenant 复合锚。

### 5.2 WorkPackage Product 化（表族处置矩阵）

原则：WP 根与 WP 域内子表跟随根换锚；跨聚合引用（Requirement/Milestone/Task criterion/defect）保持对端 Project 域不动，WP 侧改为 tenant-safe 显式引用；Milestone acceptance 族整族不动。

| 表 | 目标 scope | 处置 |
|---|---|---|
| `work_package`（根） | Product | +`owner` 用 `product_id`（复合 FK `(tenant_id, product_id) → core.product(tenant_id, id)`）；`project_id` 列删除其 NOT NULL/复合 FK 语义 → 改为可空历史上下文列或直接移除（fresh bootstrap 允许；**推荐移除**，避免双权威列）；唯一锚 `(tenant_id, product_id, code)` 替代 `(tenant_id, project_id, code)`；新增 `UNIQUE (tenant_id, id)` 供跨域引用 |
| `work_package_revision` | Product | 复合锚 `(tenant_id, product_id, id)`；FK 跟根 |
| `work_package_outcome_criterion` | Product | 按 WP 修订投影；锚跟根 |
| `work_package_task`（membership） | Product × Task 跨域 | PK 改 `(tenant_id, work_package_id, task_id)`；Task 侧 FK 改 `(tenant_id, task_id) → delivery.task(tenant_id, id)`（**同 Project 强制解除，跨 Project membership 合法**）；WP 侧 FK `(tenant_id, work_package_id)`；Primary 每 Task 全局唯一语义：primary 标记的唯一性从 Project 内提升为 tenant 全局（现 partial unique 实现细节在 T-02 迁移中逐字核验后平移） |
| `work_package_decomposition` | Product | parent/child FK 跟根 |
| `work_package_responsibility` | Product | 跟根 |
| `work_package_requirement` | 跨域引用 | WP 侧改 tenant-safe；requirement 侧复合 FK `delivery.requirement(project_id, id)` **不动**（显式跨域：行内同时携带 requirement 的 project_id 作来源上下文） |
| `work_package_milestone` | 跨域引用 | 同上（Milestone 保持 Project 域） |
| `requirement_responsibility` | Project（不动） | Requirement 域责任表，非 WP 子表 |
| `work_package_evidence` / `_invalidation` | Product | 跟根 + §5.6 来源列 |
| `work_package_outcome_evaluation` / `_criterion` / `_evidence` | Product | 跟根 |
| `wp_criterion_upstream_ref` / `wp_criterion_decomposition_ref` | Product | WP 侧跟根；requirement 上游侧保持 Project 域引用 |
| `task_criterion_delivery_ref` | 跨域引用 | criterion 侧（WP/Product）tenant-safe；task 侧 `delivery.task(project_id, id)` 不动（Project 执行域事实） |
| `milestone_acceptance` 族 4 表（0071/0074） | **Project（不动）** | Alpha 不转换 Milestone（V0.15 §2.3） |
| `defect_ref` / `defect_triage`（0073） | Project 域 + 跨域引用 | triage 保持 Project；`defect_ref` 的 WP 侧引用改 tenant-safe |

事务边界：上述锚替换全部为纯 DDL（fresh bootstrap 后空库），无数据重写；迁移按「先补锚 → 再换 FK → 最后放宽列」顺序，单迁移内不可拆分的 FK 组保持同一事务（PostgreSQL DDL 事务性）。

### 5.3 WorkPackage membership（跨 Project 组织）

- `work_package_task` 目标形态见 §5.2；membership 为组织关系，不转移 Owner、不改执行上下文（V0.15 §2.3）、不授任何权限（§3）。
- 加入/移出为显式 API（§7）；移除仅删 membership 行，不影响 Task 本体（`ON DELETE RESTRICT` 语义保留防级联误删）。
- Product-owned 未绑定 Task 可入 WP（该 WP 工作流不发起执行时合法，V0.15 §2.3）；bound Task 入 WP 与其 Project 无关。
- 并发：membership 写与 WP 生命周期/修订更新并发 → 锁序 `work_package 行（FOR UPDATE） → membership 写`；与 Task 侧操作无共享锁（Task 行不被 membership 写触碰），无死锁环（§10 TC-12 验证）。

### 5.4 Task Revision 与 exact-Revision Product Acceptance

- `delivery.task_revision` 新增 tenant-safe 锚 `uq_task_revision_tenant_task UNIQUE (tenant_id, task_id, id)`（现仅 `(task_id, revision_no)`，`0042:33`）。
- `delivery.task_product_acceptance` 目标：
  - `task_revision_id SET NOT NULL` + 复合 FK `(tenant_id, task_id, task_revision_id) → delivery.task_revision(tenant_id, task_id, id)`——DB 层强制同租户、同 Task、Revision 存在（V0.15 §4 的 tenant-safe composite anchor）；
  - `accepted_by SET NOT NULL` + FK `→ core.principal(id)`；
  - 唯一锚 `uq_tpa_revision_product UNIQUE (tenant_id, task_id, product_id, task_revision_id)`（每 Revision 每 Product 一票；追加式历史语义不变，跨 Revision 可多票）；
  - 迁移以空表为前提（§9 顺序门禁），不产生回填。
- 应用层（重写 `record_product_acceptance`，`task_products.rs:376-474`）：
  1. `BEGIN → SELECT ... FROM delivery.task WHERE id=$1 AND tenant_id=$2 FOR UPDATE`（**Task 根锁，先于一切校验**）；
  2. 校验 actor：`auth_mode ∈ {interactive, off}` + DB `kind='human'` + `accepted_by := actor.principal_id`（**删除独立 accepted_by 参数**；调用方传入即编译错误）；
  3. 校验 Product 参与资格：actor 为 owner Product 或该 Task 某 active beneficiary Product 的 member（§6.2 谓词）；
  4. 校验 `input.task_revision_id == task.current_task_revision_id`（不等 → 409 stale_revision；DTO 缺省 → 422）；
  5. INSERT acceptance；
  6. `COMMIT`。
- 锁序成文：**Task 根 → task_revision → acceptance**；Revision 推进（`snapshot_and_insert` 首读 task 行）与 Completed 迁移（`apply_task_transition` 行锁）天然串行于同一 Task 根行；`apply_task_transition` 内 Completed 门禁改为调用新 gate。
- Completed 门禁（重写 `acceptance_gate`，`task_products.rs:562-584`）：required Product 集合 = `owner_product_id`（intrinsic）∪ active `task_product` beneficiaries（无合成行，V0.15 §2.4/§4）；对每个 required Product 取 **current Revision 内** 其最新 decision（按 `created_at DESC, id DESC` 且 `task_revision_id = current`），全部 `approved` 才通过；缺/拒/旧 Revision 一律不满足。Project-owned Task 的 required 集合仅含 active beneficiaries（无 owner Product），行为与现网一致（`task_product` 门语义保持），回归测试锁定（§10 TC-13）。

### 5.5 beneficiary（task_product）独立语义

- `ALTER COLUMN project_id DROP NOT NULL`：Product-owned 未绑定 Task 登记 beneficiary 时 provenance 为 NULL；绑定后新登记行携带 provenance（历史行不改写——Alpha 空库前提下仅对新行生效）。
- 其余不动：active 唯一锚、软撤回、Run claim Product 门（`product_gate_denied`）继续按 status 门禁；**不因 `owner_product_id` 自动创建 beneficiary 行**（应用层无此调用 + 测试断言）。
- owner Product 与 beneficiary 重叠时的去重：required 集合按 Product 去重（集合语义，非行数语义）。

### 5.6 Evidence 最小契约（Alpha 限定）

- 字段（在 §5.2 Product 锚基础上）：保留现有 `evidence_domain/evidence_type/evidence_id/evidence_revision_id/evidence_uri/content_hash/authority_status`；新增 `source_project_id uuid NULL`（可空 FK `(tenant_id, source_project_id) → core.project(tenant_id, id)`）——source identity/type = 既有 domain+type+id；source tenant = 行 tenant；source Project = 新列；snapshot = `content_hash`（NOT NULL 已有）。
- `authority_status` 加 CHECK 枚举 `active/revoked/unavailable`（现值域无校验，`work_package_evaluation.rs:101` 直接落库——本规划一并收紧）。
- 授权检查（来源授权最小实现）：
  - 登记时（`record_evidence`）：`source_project_id` 非空 → 调用方须通过该 Project 的可见性谓词（`require_project_member` 同款，**Product membership 不充当**）；
  - 使用时（`run_evaluation` 消费证据）：逐条重验 `source_project_id` 授权 + `authority_status='active'`；revoked/unavailable 证据不满足判据且不阻断其他证据（行为与 invalidation 语义对齐）。
- 显式调和声明：本节是 V0.15 §6 最小契约，**不实现** DEV-PLAN-004 V0.4 的 typed opaque key/validation receipt 契约（Evidence Contract Drift 保持 OPEN，登记于 §12 风险）；Milestone acceptance evidence 不在本节范围（0071 族不动）。

### 5.7 Product 文档 / Git 投影（V0.15 §7 最小适配器扩展）

- 稳定身份：doc key `wp-{work_package_id}` 不变（WP id 为全局 uuid，天然稳定）；新增 Product 维度路由键。
- `ai.project_document`：新增 `owner_product_id uuid NULL` + 复合 FK `(tenant_id, owner_product_id)`；scope CHECK：`doc_type='work-package'` 行要求 `owner_product_id IS NOT NULL AND project_id IS NULL`，其余 doc_type 维持 `project_id NOT NULL`（`0001:1083-1095` 的 project 语义对既有文档类型零破坏）。
- 写协调：`knowledge_write_coordinator` 增加 `acquire_for_product(pool, product_id, timeout)`（advisory lock 键 `product:{id}` 同构 `hashtextextended`）；`work_package_projection.rs` 按 WP 的 product 解析锁与 `claim_operation`（白名单新增 `bind_product_work_package_projection`，0069 模式平移）。
- 并发/冲突：锁粒度 Product 级（同 WP 串行、跨 WP 同 Product 串行——Alpha 接受，避免新锁原语）；canonical_path 携带 product 段保证 tenant-safe 存储位置。
- 若实现中发现现有适配器无法满足上述条件（如 `ai.project_document` 存在隐含 project 假设的读路径），按 V0.15 §7 记录最小扩展再动工，不得静默回退 Project 身份。

### 5.8 事务与并发总表

| 事务 | 锁序 | 冲突处理 |
|---|---|---|
| Product-owned Task 创建 | 无根锁（INSERT）；code 唯一索引兜底 | 23505 → 409 code_conflict |
| Execution binding | `core.product_project_link (FOR UPDATE, 锁 product 行集) → delivery.task (FOR UPDATE)` | link 非 active → 409；Task 非 product-owned → 409；Project 授权失败 → 404 |
| Acceptance 写入 | `delivery.task (FOR UPDATE) → INSERT acceptance` | stale revision → 409；非 human/member → 403 |
| Revision 推进（snapshot_and_insert） | `delivery.task 读行（现实现乐观锁 revision 列）`——与 acceptance/Completed 串行于 Task 根 | CAS 冲突沿用现语义（`task_revision.rs` 测试 :182） |
| Completed 迁移 | 项目图锁（终态）→ `delivery.task (FOR UPDATE)` → gate 读 acceptance | gate 不满足 → 422 + unsatisfied 列表 |
| WP membership 写 | `delivery.work_package (FOR UPDATE) → membership 写` | 幂等重入沿用 `assign_primary_task` 语义 |
| Run claim/dispatch | 现锁序不变（`run → task`，SKIP LOCKED） | unbound 不可达（纵深防御 guard） |

不做全系统锁序证明（V0.15 §10 C-3 有界豁免）；以上锁序写入实现 PR 说明并由 TC-12 双会话测试验证。

## 6. API 与 Authorization 设计

### 6.1 与 IV-ACCESS-001 的分层调和（重要）

AGENTS.md §1.5（IV-ACCESS-001，Owner 已批准）与 V0.15 §3 在字面上存在张力，本规划按如下分层执行，二者兼容：

- **读面（Product 上下文聚合读）**：Product Member + active Product–Project link ⇒ 可在该 Product 上下文中读取关联 Project 的聚合数据（WP 视图内的跨 Project Task 摘要、traceability 读面、delivery reads）。**不要求 Project ACL**——IV-ACCESS-001 适用（Product-scoped list/detail/aggregate read）。
- **写面/执行面（Project 执行域）**：Run、claim、dispatch、Project 侧写操作（repositories、dependencies、schedule、policy-override、交付提交）保留各 Project 现有授权谓词，Product membership / WP membership 不注入——V0.15 §3 与 dispatch §3.3 第 4 条（撤回后 Project 操作仍独立授权）约束。
- **binding（跨边界写）**：双侧授权（Product 侧 Task authority + Project 侧操作授权），见 §6.4。
- 该分层为本规划的设计决策，与既有 `feeds.rs` Product 谓词形态一致；若 Owner 对读面边界另有裁决，以 Owner 裁决为准（登记 §12 未决问题 R-02）。

### 6.2 新增谓词：`require_product_member`

- 形态对齐 `project_visibility_predicate`（`authz.rs:62-88`）：
  - `TrustedHuman`：`core.product_member` 行存在（role `owner`/`member` 均可，Alpha 不再细分动作级 role；role 细分留后续）**或** owning Team 的有效人类 Team Member（与 `feeds.rs:208-239` 及 products.rs 管理面事实源一致）；
  - `ExplicitGrant`（机器通道）：**fail-closed false**（Alpha 无机器通道操作 Product Task/WP 的需求；`feeds.rs` 同款注释语义）；
  - 一律带 `tenant_id` 配对与 `p.status` 检查；失败映射 404（沿用 `require_project_visible` 的 not-found 语义）。
- 动作映射表（V0.15 §3 四边界 × 谓词）：

| 操作 | 要求 | 明确不充分 |
|---|---|---|
| 创建/管理 Product-owned Task、WP 管理、membership 增删、WP 修订/判据/评估/evidence 登记 | `require_product_member(owning product)`（TrustedHuman）+ tenant | 无关 Project membership；WP membership；机器通道 |
| 读取 Project 资源 / 执行（run、claim、交付、依赖、repository、schedule） | 该 Project 现有谓词原样（`require_project_visible` / `require_task_project` / run lease） | Product membership；WP membership |
| Execution binding | Product 侧 Task authority（owner product member）**且** active `product_project_link`（锁内校验）**且** Project 侧授权（`require_project_member`，门槛对齐「在该 Project 创建 Task」） | 仅 Product membership；仅 link 存在 |
| Formal Product Acceptance | 认证人类（`auth_mode` interactive/off）+ DB `kind='human'` + owner/beneficiary Product member + `accepted_by ≡ actor.principal_id` | Agent/service principal；Project membership；caller 传入 accepted_by |

- Task Owner 与 Assignee 不混淆：`assignee_id` 语义不变（`core.principal` 既有 FK）；owner 列不参与 assignee 校验；测试断言 owner ≠ assignee 语义（§10 TC-07）。
- Agent/service 不绕过人类 Acceptance：四层防线——REST handler 固定 principal（现已有）+ service 层删除独立 accepted_by 入口（编译级）+ `require_human` 查库 kind 闸 + 既有红线闸（`sign_acceptance`，`executor.rs:57-62`）+ MCP 无 acceptance 工具（盘点证实）。非人类 Actor 拒绝测试 TC-08。

### 6.3 REST 入口清单（§5.C）

**新增：**

| Method & Path | 授权 | 验证规则 |
|---|---|---|
| `POST /v1/pm/products/{product_id}/tasks` | `require_product_member` | body 无 `project_id` → 纯 unbound 创建（status draft）；body 带 `project_id` → 等价创建+binding 全校验（active link + Project 侧授权）；owner_product_id 由路由推导，DTO 不接受 owner 字段 |
| `GET /v1/pm/products/{product_id}/tasks` | `require_product_member` | 列出 owner=该 Product 的 Task（分页沿用 `pm_lists.rs` 模式）；区分 unbound/bound 过滤参数 |
| `POST /v1/pm/products/{product_id}/tasks/{task_id}/execution-binding` | Product 侧 + Project 侧 + active link（§6.2） | body `{project_id}`；Task 必须owner=该 Product 且当前 unbound；幂等：重复绑定同 Project → 幂等成功 |
| `POST /v1/pm/products/{product_id}/work-packages` | `require_product_member` | code 在 `(tenant, product)` 内唯一；判据沿用现校验 |
| `GET /v1/pm/products/{product_id}/work-packages` | `require_product_member` | 分页列表 |
| `DELETE /v1/pm/work-packages/{work_package_id}/tasks/{task_id}` | `require_product_member`（WP 侧） | 仅删 membership 行；Task 本体不动 |

**改造（路由不变，授权/语义演进）：**

| 路由 | 变化 |
|---|---|
| `GET /v1/pm/work-packages/{id}` 及 revisions/realizes/evidence/evaluations/reopen/assign（现 8 路由） | 授权 `require_project_visible` → `require_product_member`（解析 WP 的 product）；assign（POST tasks/{task_id}）解除同 Project 拒绝，允许跨 Project 与 unbound Task |
| `GET /v1/pm/tasks/{task_id}`、`.../revisions`、`PATCH .../schedule`、`PATCH /v1/pm/tasks/{task_id}` | 授权分支：Project-owned → `require_task_project`（不变）；Product-owned → `require_product_member`（读）+ 成员写权限（PATCH） |
| `POST /v1/pm/tasks/{task_id}/transitions`（含 manual completion） | 新增 unbound guard（§5.1/§6.5）；其余不变 |
| `POST /v1/pm/tasks/{task_id}/product-acceptances` | DTO `task_revision_id` 必填（缺省 422）；source 字段仅接受 `human`（service 已校验，DTO 收紧）；owner Product 亦可作为验收主体（现 gate 语义扩展） |
| `POST /v1/pm/tasks/{task_id}/products`（登记 beneficiary） | project-owned 不变；product-owned unbound 允许（provenance NULL） |
| `GET /v1/pm/tasks`（列表） | owner 分面参数（product 维度），供 Product 视图；Project 过滤路径行为不变 |
| `POST /v1/pm/tasks`（全局创建，`pm_lists.rs:48`） | **保持 Project-owned 唯一入口**（body.project_id 必填，现语义不变）——Product-owned 创建只走 product 路由，避免单入口双语义 |

**明确不变**：全部 `/v1/pm/projects/{project_id}/tasks/mark-ready`、repositories、dependencies、policy-override、delivery、execution（runs/collaboration）、acceptance-overview 只读面、MCP 全部 26 工具。

### 6.4 Product–Project link 撤回（m-01 四行为落地）

既有机制（`0047` 软撤回 + `POST /v1/pm/product-links/{link_id}/end`）**无需 schema 变化**；四行为全部为实现语义 + 测试：

1. **新绑定被拒**：binding 事务内 `FOR UPDATE` 锁 link 后校验 `withdrawn_at IS NULL`，非 active → 409（§6.2 binding 行）；
2. **既有 Task 保留 Project**：撤回不触碰 `delivery.task`（无任何级联/触发器——盘点证实 link 表与 task 无 FK 关联）；
3. **不自动解绑/暂停**：撤回端点仅 `SET withdrawn_*`（现有实现即如此，TC-05 断言 task 状态与 binding 不变）；
4. **后续 Project 操作独立授权**：bound Task 的执行/读路径全部仍走该 Project 谓词（§6.1 写面），TC-05 第 4 断言 + TC-06 覆盖。

### 6.5 执行入口拒绝 unbound Product-owned Task（V0.15 §11 最后一项证明）

全部 Alpha Task 执行入口逐点证明（实现 PR 必须附此表核验记录）：

| 入口 | 拒绝机制 | 层级 |
|---|---|---|
| `POST /v1/pm/projects/{project_id}/tasks/mark-ready` | 路由按 project 寻址；unbound Task 不在该 project 集合；service 批量内 owner 断言 | REST+S |
| `POST /v1/pm/tasks/{task_id}/transitions`（→ready 系边） | 域层 unbound guard（§5.1）先行拒绝 | Domain |
| `PATCH /v1/pm/tasks/{task_id}`（状态直写） | 同一 `validate_transition` 路径，guard 生效 | S |
| `POST .../repositories`、`.../dependencies`、`.../delivery-refs`、`.../policy-override` | Project 执行域资源：service 以 `task.project_id` 寻址，NULL → 404（现有 NOT NULL 假设转为显式拒绝） | S |
| Run claim / dispatch / RunContext / Progress / Submit | `task_run` 仅由 `TaskReadyHandler` 从 ready Task 创建；unbound 永不 ready（上游 guard）+ handler 建 Run 前断言 `project_id IS NOT NULL`（纵深防御）+ 全部 MCP 工具强制 `project_id` 入参（盘点证实） | W+MCP |
| TaskPlan materialize / executor 红线命令 | 维持 Project 域入口（Project-owned 专用），不新增 Product 路径 | S |
| 依赖解锁 `blocked→ready` + TaskReady 事件 | unbound Task 无 Project 域依赖边（dependencies 表以 project 复合 FK 寻址），不可达 | S |

## 7. Database Reset / Cutover 设计

### 7.0 m-02 显式声明

V0.15 §8「Removal of legacy API/columns or a full cutover program」out-of-scope 指**平台级通用迁移程序**；本节即 Alpha 自己的有界、可执行、可恢复切换方案，不被该排除条款豁免（复审 m-02）。

### 7.1 模式比较与推荐

| 维度 | (a) Fresh bootstrap | (b) 受控破坏性 reset（逐表 truncate） |
|---|---|---|
| 数据丢弃范围 | 全库（与 b 相同） | 指定业务表（易漏 outbox/审计类表） |
| 原子性 | DROP DATABASE + 链重放，单一路径 | 多表多事务，部分失败留脏状态 |
| 迁移历史 | 链重放自然重建 `_sqlx_migrations`（含 0076+），历史完整可校验 | 保留计数但新旧混合，校验复杂 |
| 验证 | 迁移链重放本身即强验证 | 需逐表核对 |
| 回滚 | restore 备份 | restore 备份 |

**推荐：(a) Fresh bootstrap（受控全库重建）**。理由：两者丢弃范围完全相同（Owner 已裁定全部业务数据无需保留），fresh bootstrap 事务路径唯一、验证最强、操作步骤最少。

### 7.2 精确边界

- **丢弃**（ai-pm 应用数据库全部 schema，以 `DATABASE_URL` 指向库为准）：`core.*`（含 tenant/project/product/principal/membership/link）、`delivery.*` 全部、`ai.*` 全部、outbox 及派生表——即**全部业务数据与派生投影**；V0.15 §13 分类下的 WorkPackage/Task/Acceptance/beneficiary/Evidence/evaluation/projection/operational rows 全部落此。
- **保留（不在本库或不受影响）**：
  - `_sqlx_migrations` 由链重放重建（0001–0075 原样 + 0076+ 追加）——**不篡改任何已应用迁移文件**；
  - 治理记录：dev-ai-om 仓库（决策/评审/任务/Git 历史）——不在数据库；
  - SEM 库（10.1.1.20 `idevance` compose 项目中 sem-server 独立库）——**不触碰**；
  - 部署/操作审计：宿主机部署目录与镜像 provenance 记录（`infrastructure/alpha-single-node`）——保留；
  - 备份文件本身（7.4）。
- **禁止**：改写 0001–0075 任何文件；删除或压缩 `_sqlx_migrations` 历史；静默部分删除（要么全库重建，要么不动）。

### 7.3 前提与操作者确认

- 前提（runbook checklist 逐项勾选）：① 实现已合并且镜像经已批准管道构建（TB-012）；② Owner 已单独授权本次切换执行；③ 指定操作者与时间窗（10.1.1.20 为 Owner 宣告的测试环境）；④ 备份成功且校验和记录。
- 操作者确认步骤：runbook 要求显式二次确认（打印目标库 DSN、当前镜像 tag、备份校验和后输入确认短语）；任何一项不满足即中止。

### 7.4 备份与失败恢复

- 备份：停写后 `pg_dump` 全库（custom format）→ 宿主时间戳目录 + sha256 记录进 runbook。备份仅用于运维恢复，不构成业务数据保留。
- 失败恢复：新镜像启动/迁移失败 → 停新容器 → restore 备份 → 回滚至前一镜像 tag → 验证登录；两阶段皆失败 → 按 runbook 升级 Owner。

### 7.5 部署顺序与切换后验证

1. 构建并推送新镜像（实现分支合并后）；
2. 停 ai-pm 应用容器（SEM/前端容器不动）；
3. 备份（7.4）；
4. DROP + CREATE database（空库）；
5. 启动新镜像：启动时自动跑迁移 0001→00NN；**bootstrap/seed 机制核验**（现网初始 admin/tenant 创建方式须在 runbook 固化——`infrastructure/alpha-single-node` 编排为事实来源，T-08 交付时逐字核验并写入）；
6. 冒烟验证：`_sqlx_migrations` 计数与校验和 == 仓库迁移链；admin 登录 200；XOR 负例 SQL（双 owner 列同插被 CHECK 拒）；创建 Product/Project/link → Product-owned Task（unbound）→ 执行入口负例（transitions 拒绝）→ binding → mark-ready → WP 建链 → membership 跨 Project → acceptance（stale revision 负例 + current revision 正例）→ Completed；
7. 验证记录归档 `result/DEV-TASK-140/`。

**测试库同步**：本地 dev/test 库（wp6-pg16、aipm-dev-postgres）与 sqlx template1 模板随迁移合并重 stamp（既有流程），不属生产切换。

## 8. 实施任务拆分

原则：小而可审、模块有界、每任务独立可验收。所有任务共享同一前置：**Owner 实现授权（当前 NOT GRANTED）**；任务级「单独授权」列标注额外门禁。

### T-01 迁移包 A：Task Owner 与执行上下文
- 目标：§5.1 全部 DDL（owner 列/XOR/CHECK/锚/product code 命名空间/触发器分支）+ `core.product (tenant_id, id)` 锚。
- 范围：新迁移文件（编号顺延）；`delivery.task`、`core.product`、`delivery.task_revision`（+tenant 复合锚）。
- 前置：实现授权。
- 产物：迁移 + schema 自检 SQL（约束清单查询）。
- 测试：sqlx::test 迁移链全量；XOR/上下文 CHECK 负例；code 双命名空间唯一性；既有 suite 全绿。
- 验收：迁移在空库与「0001 重放库」均幂等通过；`_sqlx_migrations` 校验和入 PR。
- 授权：实现授权（NOT GRANTED）。

### T-02 迁移包 B：WP 族 Product 锚转换
- 目标：§5.2 处置矩阵全部 DDL（含 `work_package_task` 跨域 FK、跨域引用列、Primary 全局唯一语义平移）。
- 范围：0068/0070/0072/0073 族表的新迁移；0071 族**零改动**。
- 前置：T-01（task 锚先行，`work_package_task` 的 task FK 依赖 `uq_task_tenant_id` 已有，实际仅顺序约束宽松；仍按 T-01→T-02 排序便于评审）。
- 产物：迁移 + 逐表 before/after 锚清单。
- 测试：跨 Project membership 插入正例；同 Project 既有语义回归；Milestone 族 untouched 断言（schema diff）。
- 验收：23 表 scope 处置矩阵逐行核对入 PR；0071/0074 零 diff 证明。
- 授权：实现授权（NOT GRANTED）。

### T-03 迁移包 C：Acceptance / beneficiary / Evidence / 投影
- 目标：§5.4 acceptance 三约束 + §5.5 task_product provenance + §5.6 evidence 来源列/枚举 + §5.7 `ai.project_document` scope/白名单。
- 范围：`task_product_acceptance`、`task_product`、`work_package_evidence`、`ai.project_document`、`ai.knowledge_write_operation` CHECK。
- 前置：T-01（task_revision 锚）、T-02（WP 锚，evidence 跟根）。
- 产物：迁移。
- 测试：复合 FK 负例（跨 Task/跨租户 Revision 拒绝）；accepted_by FK；scope CHECK 负例。
- 验收：V0.15 §4 DB 级约束逐条映射表入 PR。
- 授权：实现授权（NOT GRANTED）。

### T-04 域层与应用服务：Task 生命周期 owner 感知
- 目标：unbound guard（域层）、4 条创建路径 owner 规则统一、binding 服务、product-owned 创建/列表服务、`TaskReadyHandler` 纵深防御。
- 范围：`crates/pm-domain/src/task_transition.rs`、`pm_write/task.rs`、`command_executor/{executor,transition}.rs`、`task_plan.rs`（owner 断言）、`run_dispatch/*`、`pm-infrastructure/src/outbox_handlers.rs`、新增 binding 服务模块。
- 前置：T-01；TB-016 共享能力目录命中检查。
- 产物：服务代码 + 锁序注释（§5.8）。
- 测试：TC-01/02/03/07（§10）。
- 验收：4 条创建路径各有 owner 断言测试；执行入口拒绝表（§6.5）逐行附测试引用。
- 授权：实现授权（NOT GRANTED）。

### T-05 应用服务：exact-Revision Acceptance
- 目标：§5.4 writer/gate 重写 + human 强制 + actor≡accepted_by（删除独立参数）。
- 范围：`crates/pm-application/src/task_products.rs`、`command_executor/transition.rs`（gate 接线）、`review/decide.rs`（回归接线确认）。
- 前置：T-03；T-04（guard 合入后避免冲突）。
- 产物：重写后的 gate/writer + 锁序说明。
- 测试：TC-08/09/12/13。
- 验收：stale revision / 缺 Revision / 非 human / actor 不等 / 双 Product 一拒全拒用例全绿；Project-owned 门语义回归不变。
- 授权：实现授权（NOT GRANTED）。

### T-06 应用服务：WP Product 化 + membership + Evidence 授权
- 目标：WP 服务 Product 上下文化、跨 Project membership、evidence 登记/评估来源授权（§5.6）、投影适配器扩展（§5.7）。
- 范围：`work_package.rs`、`work_package_evaluation.rs`、`work_package_projection.rs`、`knowledge_write_coordinator.rs`、`work_package_traceability.rs`（读面授权）、`work_package_milestone_acceptance.rs`（仅授权面适配，schema 不动）。
- 前置：T-02、T-03。
- 产物：服务改造 + 投影扩展记录（若适配器不足，按 §5.7 披露后再动工）。
- 测试：TC-04/10/11/14。
- 验收：跨 Project membership 正例 + 授权负例（无关 Project 成员 404）；evidence 来源授权两条路径（登记/使用）测试。
- 授权：实现授权（NOT GRANTED）。

### T-07 REST / DTO / 授权谓词 + 协议随迁
- 目标：§6.2 谓词、§6.3 全部路由改造/新增、DTO 校验收紧、`IVP-AI-PM-HTTP-001` 清单随迁、MCP 无变化负向证明成文。
- 范围：`apps/pm-api/src/{support,routes,pm_lists,pm_tasks,pm_writes,pm_work_packages,task_products,products}.rs`、`crates/pm-application/src/authz.rs`、`protocol/IVP-AI-PM-HTTP-001.md`（dev-ai-om 随迁提交）。
- 前置：T-04/05/06。
- 产物：路由 + 协议清单更新（同一变更集，AGENTS.md §1.3）。
- 测试：TC-05/06/08 REST 层 + 既有 REST 回归。
- 验收：四边界授权矩阵（§6.2）逐格有测试；协议清单 diff 与路由 diff 一致。
- 授权：实现授权（NOT GRANTED）。

### T-08 Cutover runbook 包 + 切换执行
- 目标：§9 全流程可执行化（脚本 + checklist + seed 固化）。
- 范围：`infrastructure/alpha-single-node`（或其指定替代位）新增 runbook/脚本；**不改业务代码**。
- 前置：T-01..T-07 全部合并。
- 产物：runbook + 备份/恢复脚本 + 验证脚本。
- 测试：在**非生产测试库**演练一轮全流程（演练本身不含生产数据）。
- 验收：演练记录 + checklist 全勾。
- 授权：**双重**——实现授权 + 切换执行当日 Owner 单独确认（操作者确认步骤）。

依赖关系：T-01 → {T-02, T-04}；T-02+T-03 → T-06；T-03+T-04 → T-05；{T-04,T-05,T-06} → T-07 → T-08。T-02 与 T-04 可并行；T-06 与 T-05 可并行。

## 9. Test Plan（dispatch §5.F 13 族逐项）

命名约定：`crates/pm-application/tests/` 与 `apps/pm-api/tests/` 下新增文件；沿用 `#[sqlx::test(migrations = "../../migrations")]`；本地跑法遵循既有约定（`--test-threads 2`；迁移改动后重 stamp template1）。

| # | 测试族 | 落点与关键用例 |
|---|---|---|
| TC-01 | Owner XOR 约束 | `task_owner_xor.rs`：双 owner 插入 CHECK 拒；零 owner 拒；Project-owned `project_id ≠ owner_project_id` 拒；DB 层 + 服务层双层 |
| TC-02 | Product-native 创建 | `product_task_lifecycle.rs`：product 路由创建 unbound draft + 初始 Revision 冻结；4 条既有创建路径 owner 断言（executor 两条红线、materialize、discovery 维持 Project 域负例） |
| TC-03 | 未绑定禁执行 | `unbound_execution_guard.rs`：§6.5 表逐行——transitions→ready 拒、PATCH 状态直写拒、repositories/dependencies 拒、mark-ready 不寻址、TaskReadyHandler guard、MCP `pm_claim_task` 对 unbound id 404 |
| TC-04 | WP 跨 Project 组织 | `work_package_product.rs`：两 Project Task + 1 unbound 入同一 WP；移除 membership 不动 Task；Primary 每 Task 全局唯一；无关 Project 成员 404 |
| TC-05 | link 撤回四行为（m-01） | `link_withdrawal.rs`：①撤回后 binding 409；②已绑 Task `project_id` 不变；③Task status/binding/membership 全不变；④撤回后对该 Project 的读/执行仍按 Project 谓词（Product member 无 Project membership 访问执行面被拒） |
| TC-06 | Project 独立授权 | `project_authorization_independence.rs`：bound product-owned Task 的 Project 执行面仍要求 Project 授权；Product membership 不注入（对照 `team_authority_channels.rs` 模式） |
| TC-07 | Owner/Assignee 不混淆 | owner 列与 `assignee_id` 独立变更互不影响；assignee 校验不查 owner |
| TC-08 | Revision↔Acceptance 精确绑定 | `acceptance_exact_revision.rs`：缺 revision 422；stale revision 409；跨 Task/跨租户 revision FK 拒（DB 层）；同 Revision 重复投票唯一锚拒；每 required Product current-revision 最新 decision 门（缺/拒/旧一律不满足）；owner Product intrinsic 参与 + beneficiary 去重 |
| TC-09 | 非人类 Actor 拒绝 | dev_agent/service principal + auth_mode=api_key/service → 403；`accepted_by` 参数编译级移除证明（API 签名 diff）；MCP 无 acceptance 工具静态断言 |
| TC-10 | Tenant 隔离 | 跨租户 product task/WP/acceptance/evidence 全 404（对照 `security_p0_regression.rs` 模式）；复合 FK 跨租户负例 |
| TC-11 | Evidence 授权 | 登记时 source Project 无授权 → 403/404；`authority_status` 枚举外值拒；evaluation 时 revoked/unavailable 不满足判据；Product membership 无法借 WP 读 source Project 原始资源 |
| TC-12 | 事务与并发 | 双会话：acceptance 写 vs Revision 推进（Task 根锁串行）；acceptance vs Completed（stale 败者 409）；membership 写 vs WP 修订；锁序记录入 PR |
| TC-13 | Projection 一致性 | product 文档身份稳定（同 key 重放幂等）；tenant 分离；并发写 advisory 锁互斥；`bind_product_work_package_projection` 白名单 |
| TC-14 | Migration/reset/bootstrap 验证 | 迁移链空库重放；`_sqlx_migrations` 校验和断言；XOR/CHECK/schema 负例 SQL（TC-01 子集 DB 层）；0071 族 untouched schema diff；TC-05 复跑于 reset 后库 |

既有回归保障：现 WP/task/acceptance/claim suite（§3.2/3.3 清单）全绿；`cross_project_work_package_is_404` 语义按新模型改写（同 Project 双 WP 边界保留，跨 Project 拒绝断言删除并注释指向新语义）。

## 10. 风险与未决问题

| # | 风险/未决 | 影响 | 处置 |
|---|---|---|---|
| R-01 | `fill_task_code` 触发器分支与 `PT-` 前缀为候选设计 | 低 | T-01 评审时定稿；不改不影响目标语义 |
| R-02 | 读面授权分层（§6.1）与 IV-ACCESS-001 的边界为规划决策，未单独 Owner 追认 | 中 | 本文档评审时请 Owner 显式确认或改判 |
| R-03 | Evidence Contract Drift（DEV-PLAN-004 V0.4 receipt 契约）仅做 Alpha 最小调和 | 中 | 登记保持 OPEN；平台级统一按 V0.15 §10 触发条件重开 |
| R-04 | DEV-TASK-141（Product-wide 人工介入聚合读契约，V0.3 已并入）与本 Alpha 的租户级读面为独立线 | 低 | 互不阻塞；T-07 路由设计预留 owner 分面参数 |
| R-05 | ai-pm-frontend 对新路由/授权变化的适配不在本计划 | 中 | 后端保证既有 Project 路由行为不变；前端适配另立任务 |
| R-06 | bootstrap/seed 机制（初始 admin/tenant）在 runbook 固化前未经逐字核验 | 中 | T-08 交付时核验 `infrastructure/alpha-single-node` 并固化 |
| R-07 | 实现激活时 HEAD 可能已前进 | 低 | §2 复核程序；增量补核不重开普查 |
| R-08 | `work_package_task` Primary 标记的现物理实现（partial unique 具体形态）未逐字核验 | 低 | T-02 迁移编写时核验并平移 |
| R-09 | 本规划与 V0.15 均未经独立评审 | 高（门禁） | §12 |

## 11. 独立评审要求（O-01 Observation 承接）

1. **本文档（V0.1）的独立评审**：实现授权请求前，须由独立于本规划起草者的评审人对本文档 blob 做独立评审（建议命名 DEV-REVIEW-140-Alpha实现规划-V0.1）。
2. **V0.15 基线独立评审**：复审报告 §6.1 明确要求对 blob `d4489ad0…` 的外部独立评审；该门禁如治理流程要求，须在实现授权前完成。
3. 实现期门禁：每个实现 PR 附 V0.15 §9 六项证据（touched-surface matrix、四边界授权测试、并发测试、cutover 验证、Evidence 测试、Projection 测试）；T-07 合并前 `IVP-AI-PM-HTTP-001` 随迁 diff 复核。
4. 同助手复审在任何环节都不得被表述为独立评审完成。

## 12. 实施授权边界

依据 DEV-DECISION-140 §3/§5：

- **已授权**：本实现规划的编制与提交（治理仓库文档）。
- **未授权（逐项）**：
  1. 修改 `Idevance/ai-pm` 源码/SQL/DDL/Schema/迁移/API/测试（T-01..T-07 全部）；
  2. 执行数据库清理/重建/初始化/破坏性 reset（T-08 执行部分）；
  3. 部署或发布；
  4. 创建实现 PR 或合并实现代码；
  5. 将本规划任何章节当作已批准实现规范执行。

**Implementation Authorization: NOT GRANTED.** 实现需 Product Owner 在本规划（及 §11 评审门禁）完成后单独明示授权。

## 13. 阅读清单（实现派发时必须随附）

派发任何实现任务时，上下文包必须包含：V0.15 blob（权威基线）、本规划、DEV-DECISION-140、DEV-TASK-140 任务契约、§4 矩阵中该任务涉及的行、既有 pinned 审计报告中相关轮次（C-1 二/三/四轮）、TB-016 目录检查要求；仅给链接不构成加载证明（AGENTS.md §1.1）。
