# Product-wide 人工介入聚合读契约设计候选 V0.2

- 日期：2026-12-25
- 状态：**DRAFT — V0.1 评审条件整改版；待定向复核与 Owner 确认（OD-1…6）；不构成实现授权、API 冻结或协议变更**
- 任务：[DEV-TASK-141](../开发/任务/DEV-TASK-141-Product-wide人工介入聚合读契约设计.md)（授权依据 [DEV-决策-020](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4，design-only）
- 上游设计基线：[Product-centric 前端信息架构设计候选 V0.2（已验收）](Product-centric前端信息架构-设计候选-V0.2.md)（blob `dfef1739`，验收依据 DEV-决策-020 D20-1）——本候选落实其 §13.3-2「聚合读面是唯一硬缺口」、§13.3-3「范围谓词」与 §13.3-4「deadline 一级元素」三项设计约束
- 评审与整改依据：[DEV-REVIEW-145 独立评审报告](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md)（2026-12-25，verdict **PASS WITH CONDITIONS**：0 BLOCKER / 0 MAJOR / 2 MINOR / 3 NOTE；评审对象 [V0.1](Product-wide人工介入聚合读契约-设计候选-V0.1.md) blob `26044f22205a985b6921a35a1c13455dff0c834f`，报告 blob `32c5c3817ec2ba6a1fef4fa3f96c4188d4ba92b6`）——本版按报告 §8 修订条件整改：MINOR-1（强制）命题收窄与拒绝路径披露，NOTE-1/2/3 顺带落实；MINOR-2 为上游陈旧陈述移交项，不在本候选处理
- 审计方法：`git fetch origin` 后以远端默认分支为准做 `git ls-tree` / `git cat-file -p` / `git grep` 逐 blob 取证；MSYS 环境未使用 `git show <rev>:<path>`；未写入任何实现仓库；mock 不作能力证据
- 每项结论标注：**已实现且有证据 / 已定义未实现 / 仅设计候选 / 不支持或未知**

## 源基线（开工钉时，2026-12-25）

| 仓库 | 基线 | 说明 |
|---|---|---|
| `Idevance/ai-pm` | `origin/master` = `277ff0b1922eb575d683e40dbe50e9477ebc1f26`（2026-12-23 14:57 +0800） | 全部后端钉值取自该 ref；本地检出 `7aa72993`（fix 分支，已分叉）不采用为基线 |
| `Idevance/ai-pm-frontend` | `origin/main` = `9ce399b05291d66b3281a7ecc4f4c9f8fff66037` | 全部前端钉值取自该 ref；本地检出 `ce72b5bb`（goal-chat 分支，已分叉）不采用为基线 |
| `Idevance/dev-ai-om` | main = `3d599a35cc917ae1279031b4cff29c80882e1753`（2026-12-25 09:14 +0800，含 DEV-TASK-140 V0.11 评审随迁提交） | 治理文档引用以此钉时为准；DEV-TASK-140 高频推进中，本文引用其状态一律用「钉时 + 委托其任务文档」表述 |

后端 blob 清单（ai-pm @ origin/master `277ff0b1`）：

| 文件 | blob | 用途 |
|---|---|---|
| `apps/pm-api/src/pm_execution.rs` | `107152b3d249f06875881165867e7a67ce7718e5` | waiting / execution-overview / run-events / agents 路由与可见性门 |
| `apps/pm-api/src/pm_delivery.rs` | `d6da48f8b9d568f69ee945165c9e04f9a4625b9c` | `/projects/{project_id}/delivery` 路由与可见性门 |
| `apps/pm-api/src/pm_interactions.rs` | `0d4e7ac2b405b45e01f83997b822398db9bdf312` | 回复端点门链 |
| `apps/pm-api/src/support.rs` | `e37d4d83c0b9f748cf3c786456dca9daddf931e0` | `project_visible` / `require_project_visible` / `require_task_project` |
| `apps/pm-api/src/products.rs` | `e753e621533439f924fd00594b0cca0cf7f0323d` | Product 路由（profile/members/lifecycle/links/tasks） |
| `apps/pm-api/src/feeds.rs` | `7c22ac35744515a95f440a97772d1f6722302287` | Product Feed 读面（Team 谓词先例） |
| `apps/pm-api/src/routes.rs` | `99cbf06cde11b4eb772091bd502597ce42ac6e84` | router merge 注册（products L318 / task_products L356 / feeds L358） |
| `crates/pm-application/src/execution_read.rs` | `a929d605e872b042646d4f9333603431a80b984e` | `project_waiting` 三腿队列投影 |
| `crates/pm-application/src/authz.rs` | `db90d6852dd5529547ba144fd6d02acd3d58cc8b` | `CallerScope` / `project_visibility_predicate` / Team 凭据谓词 |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | `list_product_tasks`（TrustedHuman + owning Team 谓词） |
| `crates/pm-application/src/interaction.rs` | `baec99495d5b52a94489a5103b3117cd6618b1bb` | 介入链领域服务：deadline / 超时清扫 / 重试挂链 / waiting 结行 |
| `apps/ai-pm-worker/src/main.rs` | `dddde6f067455766bbc69ca8d871ad19ea56afa7` | worker 循环调用 `interaction_timeout_sweep`（L243） |
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` | `core.project`(L1251) / `core.project_member`(L1287) / `delivery.task_interaction`(L1770) / `delivery.task_waiting`(L2114) / `governance.review_approval`(L2550) |
| `migrations/0010_design_domain.sql` | `6345eb367ef317da333754f1dba8fd5c268383a9` | `design.design_approval`(L259) |
| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` | `core.team` / `core.team_member` / `core.product` / `core.product_project_link` |
| `migrations/0040_product_membership.sql` | `9c35fe4d1f5e99d3e2ac4752e567792c4beadc19` | `core.product_member` |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` | `product_project_link.withdrawn_at` + 有效关联唯一索引 |
| `migrations/0063_team_project_ownership.sql` | `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c` | `core.project.team_id NOT NULL` + 同租户复合外键 + Team/Product 复合唯一锚 |

前端 blob 清单（ai-pm-frontend @ origin/main `9ce399b0`）：

| 文件 | blob | 用途 |
|---|---|---|
| `src/api/execution-plans.ts` | `70b547a13ca5388b7e71433798269f84e99288d5` | `getHumanAttentionQueue(projectId)` / `submitInteractionResponse(interactionId, …)` |
| `src/views/project/execution/ExecutionCenterView.vue` | `f8b8b1814c0004f93429bb85880bceb085980a5f` | Project-scoped 执行中心入口 |
| `src/views/project/execution/HumanInterventionView.vue` | `e459dccb2e2f8b459c3fe6730f1ab0ab817f4603` | 人工介入页：`useDesignProject()` + per-project 加载与回复提交 |
| `src/router/navigation.ts` | `eb1f4fdda6758a512998cf529699df7919291596` | 全局导航现状（与 V0.2 §10 钉值一致） |

V0.2 落笔注记：本版整改（2026-12-25，dev-ai-om main `62c0ee3d`）**未复检、也未改动任何上表钉值**——DEV-REVIEW-145 §2 已在 `origin/master@277ff0b1` / `origin/main@9ce399b0` 逐一比对全部一致；本会话落笔前复核两实现仓库远端默认分支 ref 未变，钉值未漂移。

---

## 0. 摘要

### 0.1 V0.1→V0.2 变更摘要（逐条对应 DEV-REVIEW-145）

本版为 [DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md)（PASS WITH CONDITIONS）**条件整改版**，整改对象为 V0.1 blob `26044f22`。逐条变更：

| # | 变更 | 对应评审条目 |
|---|---|---|
| 1 | **§0 摘要句与 §4 命题收窄（强制）**：撤销「卡片可见 ⇒ 回复授权必然通过其门链」普适命题（按字面为假），收窄为「可见性门（`require_project_visible`）与人工决策通道门（`require_human_decision_context`）按构造必然通过」；如实披露两条**继承的拒绝路径**——① needs_approval 交互的应用服务检查③治理级回复门（非 Project Lead/已授权 Approver 一律 403，`crates/pm-application/src/interaction.rs` blob `baec9949` L1015-1026）；② 检查⑤清扫间隙瞬态 Conflict——两者均为现行 per-project 面继承行为，「零改造复用既有 REST」结论不变；登记 Inbox UI 呈现含义（呈现设计留前端任务，不属本契约） | [DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) **MINOR-1**（§4 / §8-1，唯一强制整改条件） |
| 2 | §3.4 补一句：键集游标对可空首键的 NULL 编码为实现期定义项，实现授权前须明确 | **NOTE-2**（§4；随 V0.2 落实） |
| 3 | §3.2 `limit` 行注明：clamp 风格引用成立，1..200/50 为本候选自选参数（实态 `clamp(1, 500)`） | **NOTE-1**（§4；随 V0.2 落实，非强制） |
| 4 | §4 门链表述并入 TrustedHuman（auth_mode 推导）与查库 `principal.kind='human'` 的理论分化点 | **NOTE-3**（§4；随收窄自然并入，非强制） |
| 5 | §8-4 评审要求加已知答案注记（两条继承性路径已在 §4 披露） | MINOR-1 的连带登记 |

**未变更项**：§源基线全部钉值、§1 现状核验、§2 可见性谓词设计、§3 对象模型/端点/payload、§5 deadline 事实契约、§6 GAP-1…6、§7 OD-1…6——**零新增字段、零新增端点、零新增授权分支**；本版仅为命题收窄与如实披露，不构成实现授权。

### 0.2 设计结论（一段话）

**设计结论（一段话）**：在 ai-pm 新增一个**服务端聚合只读端点**（首选 Product-scoped：`GET /v1/pm/products/{product_id}/human-attention`），把「需要人处理」事项（pending interaction / 活跃 waiting / pending approval 三类）从其**现有权威表**（`delivery.task_interaction` / `delivery.task_waiting` / `governance.review_approval` + `design.design_approval`）做**纯派生投影**（不新建任何状态、不建第二权威），数据集 = 该 Product 有效关联 Project ∩ 调用者可见 Project（可见性**逐字复用**现行 `project_visibility_predicate` 原语，同一判定点），排序 deadline 升序（NULLS LAST）、带分页与覆盖披露；回复动作**零改造**复用既有 `POST /v1/pm/interactions/{interaction_id}/responses`——聚合端点复用与回复端点**同一个**可见性原语，**可见性门（`require_project_visible`）与人工决策通道门（`require_human_decision_context`）对聚合卡片按构造必然通过**；但回复端点的应用服务检查照常执行，其中检查③治理级回复门（`needs_approval` 交互非 Project Lead/已授权 Approver 一律 403）与检查⑤清扫间隙瞬态 Conflict 是**继承自现行 per-project 面的既有拒绝路径**——V0.1 的「卡片可见 ⇒ 回复授权必然通过」普适命题**不成立**，V0.2 已收窄并披露（§4）。审计同时发现一项**比上游文档更新的实现事实**：TEAM-COLLAB Greenfield（`core.project.team_id`、TrustedHuman owning-Team 可见性）已于 2026-12-13 经 PR #55 合入 master——现行交互人类可见性已实现为 Team-wide，IV-ACCESS-001 的 Product 成员方向尚未落为谓词分支（登记为缺口与演进路径，不在本候选授权实现）。

**核心数字**：三类入队事项、四个权威来源表、1 个复用判定原语、0 个新状态存储、0 个新 ACL。

## 1. 现状核验（全部结论带 blob 实证）

### 1.1 读面全部按 Project 收口；master 无任何 Product-wide 队列端点【已实现且有证据】

- 路由面（`pm_execution.rs` blob `107152b3`）：`GET /v1/pm/projects/{project_id}/waiting`、`/execution-overview`、`/run-events`、`/agents`；`pm_delivery.rs` blob `d6da48f8`：`GET /v1/pm/projects/{project_id}/delivery`。每个 handler 第一步都是 `require_project_visible(&state.pool, project_id, &caller)`（waiting 在 L70）。
- Product 域全部路由（`products.rs` blob `e753e621`）：profile / members / lifecycle / links / **tasks**（`GET /v1/pm/products/{product_id}/tasks`，L75-76）；`feeds.rs` blob `7c22ac35`：`/v1/pm/feeds/my`、read-state、mark-all-read 等。`git grep` 核验：**master 全树无任何 Product-wide waiting / queue / attention / inbox 路由**。
- 前端（`execution-plans.ts` blob `70b547a1`）：`getHumanAttentionQueue(projectId)` → `GET /v1/pm/projects/${projectId}/waiting`（L332-334）；`HumanInterventionView.vue` blob `e459dccb`：`useDesignProject()` 取当前 Project，`onMounted`/`watch(projectId)` 加载，回复走 `submitInteractionResponse(item.id, …)`（L149）。**前端无任何 Product-wide 队列读取方法**（与 V0.2 §2.5 一致）。

### 1.2 「需要人处理」队列 = 三腿投影，逐腿权威表【已实现且有证据】

`execution_read.rs::project_waiting`（blob `a929d605`）按 `tenant_id + project_id` 三腿查询、**无分页**、各腿独立排序：

| 腿 | 权威表 | 过滤谓词 | 排序 | 关键字段 |
|---|---|---|---|---|
| waiting | `delivery.task_waiting` | `ended_at IS NULL`（活跃） | `ORDER BY w.since` | `reason`（五值 CHECK）、`questions jsonb`、`requested_from`、`since`、`deadline`（**可空**） |
| interactions | `delivery.task_interaction` | `status = 'pending'` | `ORDER BY i.created_at` | `reason`（四值 CHECK）、`title/question/options`、`required_response`、`deadline_at`（**NOT NULL**）、`run_id`、`retry_of`、`chain_open` |
| approvals | `governance.review_approval` UNION `design.design_approval` | `status = 'pending'` | `ORDER BY created_at` | review：`task_id NOT NULL`、`kind`（auto_accept_gate/manual_review/review_degraded）；design：**无 task 列**（target = design_id/adr_id/baseline_id）、`kind`（design_revision/adr_acceptance/baseline_freeze）；两者**均无 deadline 列** |

表 DDL 证据（blob `6f1e9e59` L1770/L1796-1797/L2114/L2127、blob `6345eb36` L259）：`task_interaction.reason` CHECK 四值（needs_info/needs_decision/needs_approval/external_dependency）、`status` CHECK 五值（pending/responded/consumed/timed_out/cancelled）；`task_waiting.reason` CHECK 五值（多 no_executor_available）。

### 1.3 可见性判定原语：单一判定点、按调用通道分流【已实现且有证据】

`support.rs` blob `e37d4d83` L240-263：`require_project_visible` → `project_visible` → `pm_application::authz::project_visibility_predicate(scope, …)`，不可见一律 404（不泄露存在性）。

`authz.rs` blob `db90d685`：

- `CallerScope::from_auth_mode`：`interactive | off` → `TrustedHuman`；其余（api_key / client_credential / service / unknown）→ `ExplicitGrant`。
- `TrustedHuman` SQL 谓词：`core.project p JOIN core.team_member tm ON tm.team_id = p.team_id AND tm.tenant_id = p.tenant_id JOIN core.principal … kind='human' AND is_active`，且 `p.status <> 'deleted'`——**依赖 `core.project.team_id`**。
- `ExplicitGrant` SQL 谓词：显式 `core.project_member` 行 + 未软删。
- 另有 `require_project_member_for_team`（团队凭据专用，仅 `/mcp` 工具层，不进 REST 谓词——DEV-TASK-084 §4.4 / OD-02 口径，迁移 0075 blob `5efc6520`）。

### 1.4 【重大发现】TEAM-COLLAB Greenfield 已合入 master；`core.project.team_id` 已存在【已实现且有证据】

- 迁移 `0063_team_project_ownership.sql`（blob `9aa154f7`）**存在于 origin/master 树**：`ALTER TABLE core.project ADD COLUMN team_id uuid NOT NULL` + `(tenant_id, team_id)` 复合外键 + Team/Product 复合唯一锚 + `product_project_link` 双端同租户配对。
- 合入证据：`git log origin/master` 显示提交 `44bd2be64838032f409708d817d80c7959c0ded3`（`feat(team-collab): Greenfield Project-Team Ownership & Team-wide Collaboration (TEAM-COLLAB-GREENFIELD-001) (#55)`，2026-12-13 19:13 +0800，PR #55）。
- **与既有文档的陈旧漂移（如实登记，本文不代改）**：[Team 全域基线 V1.2](Idevance-AI-知识-与-访问-基线-V1.md)（blob `2bcf7f1b`，状态「Owner 方向已接受；目标架构基线」）§7/§8/§10 写「源码无 project.team_id」「分支级 IMPLEMENTED 未合并」——该表述相对 master 实态已陈旧：§8 的目标策略中「交互人类 Team-wide 读」一支**已在 master 强制执行**（§1.3 谓词）。基线文档的授权语义（V1.2 是目标架构基线、非现行授权文书）不受影响；本文引用它时保留「目标态输入」标注，但实现事实以本节钉值为准。（V0.2 注：该基线文档已于 2026-12-25 由 MINOR-2 移交路径追加实现状态增注，见其文内增注。）
- DEV-REVIEW-144（2026-12-24）§2.2/§3.7 已核验 `list_product_tasks` 的 TrustedHuman + owning-Team 谓词与 `project.team_id` 的存在（其 §6 「Product member 读取 Product Task 需专项对账」行、NOTE-3 feeds 推广）——与本节一致；其 MINOR-3 转述的「源码无 project.team_id」系基线文档原文的陈旧陈述（评审报告如实转述，未独立核到迁移 0063），本文以迁移 blob 更正。

### 1.5 IV-ACCESS-001 的 Product 成员方向：已批准生效，谓词分支未实现【已定义未实现】

- [IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（Approved，2026-12-23）：Product membership + 有效关联 = 充分授权；禁止额外 Project ACL；不授权未关联 Project。
- 现行谓词（§1.3）**不含** `core.product_member` 分支：交互人类可见性 = owning Team 成员。因此：
  - owning Team 成员访问关联 Project：**已实现**（Team-wide 覆盖，且比 IV-ACCESS-001 更宽——不要求 Product 成员身份，符合其规则 7「非 Product 上下文遵循自身契约」与 Team-wide 现行强制）；
  - **Product 成员但非关联 Project owning Team 成员**：IV-ACCESS-001 授予访问，现行谓词**拒绝**——这是现行授权与现行实现之间的**唯一方向性缺口**（与 DEV-REVIEW-144 §6 对账行同源，本文 §6 登记为 GAP-2）。
- 关联关系数据基础【已实现且有证据】：`core.product_project_link`（blob `2c02b885` L49-62：`UNIQUE(product_id, project_id)`）；`withdrawn_at`（blob `0307fc96`：`ADD COLUMN withdrawn_at` + `WHERE withdrawn_at IS NULL` 部分唯一索引——「有效关联」= `withdrawn_at IS NULL`）；`core.product_member`（blob `9c35fe4d`：`PRIMARY KEY (product_id, principal_id)`，role owner|member）。

### 1.6 回复端点门链与 Project UI 上下文无关【已实现且有证据】

`pm_interactions.rs` blob `0d4e7ac2`（POST `/v1/pm/interactions/{interaction_id}/responses`）：

1. `interaction_project`：租户内 interaction → project 解析，不存在 404（不泄露）；
2. `require_project_visible(project_id)`——与一切 per-project 读面**同一个**原语（§1.3）；
3. `require_human_decision_context`——统一人工决策通道门（机器通道 Default Deny）；
4. 应用服务 `interaction::submit_interaction_response` 内 §8.3 六项检查 fail-closed 二次断言。

请求体 `{response_payload, idempotency_key}`；前端结果接口含 `replayed` / `continue_command_id`（blob `70b547a1` L338-355）。**调用方不需要处于任何 Project UI 上下文**（V0.2 §13.2 论断成立）。

### 1.7 deadline / 超时 / 重试事实【已实现且有证据】

- 默认 120s：`interaction.rs`（blob `baec9949`）`human_intervention_timeout_secs()` 读 `AI_PM_HUMAN_INTERVENTION_TIMEOUT_SECS`，缺省 120（L36-41）。
- **创建时一次性持久化**：`report_interaction` 同事务写 `deadline_at = now() + N`（L222-246 ④），并同事务建活跃 `task_waiting` 行（deadline 同值，⑦）+ terminate 命令（⑧）；**持久化后不重算、不顺延**。
- 超时清扫在 ai-pm worker：`interaction_timeout_sweep`（L616-648）`UPDATE … SET status='timed_out' WHERE status='pending' AND deadline_at < now()`，同步把 Run 调度保护 `human_wait → timed_out`、写审计 `interaction.timed_out`；**链保持开放**（未处置不关闭）；由 worker 循环调度（blob `dddde6f0` L243）。
- **清扫不改 `task_waiting`**：超时后 interaction 离开 pending 队列，但其活跃 waiting 行仍在（`ended_at` 仍 NULL）且 `deadline` 已过——「超时未处置」在数据上表现为**活跃 waiting 行 + 过期 deadline + 无 pending interaction**。waiting 行由回复消费（`interaction.rs` L908-909）、人工咨询结行（`human_consultation.rs` L444-445）或交付评审裁决（`review/decide.rs` L733）等路径结行（`ended_at/ended_by/resolution_note`）。
- 重试挂链：`retry_interaction`（L768+）仅允许对 `timed_out | cancelled` 前驱创建新行（`retry_of` 挂链、`event_id = retry:{前id}`、`chain_open` 让渡、**新 deadline = now + N 重置**）——重试 = 新 pending 卡片，不是旧卡片顺延。

### 1.8 前端回复链与聚合读无关【已实现且有证据】

`submitInteractionResponse(interactionId, payload, idempotencyKey)`（blob `70b547a1`）只需要 `interactionId`；`HumanInterventionView.vue`（blob `e459dccb`）的加载与提交都以 Project 上下文为入口，但端点本身不依赖它（§1.6）——聚合卡片场景只需换「数据从哪个队列来」，回复调用零改造。

## 2. 可见性枚举谓词设计

### 2.1 层次声明：授权决策层 vs 实现谓词层 vs 目标态

| 层 | 内容 | 状态 |
|---|---|---|
| **现行授权决策层** | [IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（Approved）：Product 成员 + 有效关联 = 充分；禁止额外 Project ACL；未关联不授权 | **已批准生效**（现行权威） |
| **现行实现谓词层** | `project_visibility_predicate`（blob `db90d685`）：TrustedHuman = owning Team 有效人类成员；ExplicitGrant = 显式 `core.project_member` 行 | **已实现且有证据**（master `277ff0b1`，§1.3/§1.4） |
| **目标态设计输入** | [Team 全域基线 V1.2](Idevance-AI-知识-与-访问-基线-V1.md) §8 Team-wide 协作策略 | **目标态输入，非现行授权文书**；注意 §1.4 漂移：其人类读目标在 master 已实质落地，文档表述陈旧 |

### 2.2 目标读面的数据集定义（规范形式）

Product-scoped 聚合队列的数据集（记 `Q(caller, P)`，P = 目标 Product）：

```
Q(caller, P) = { p ∈ Links(P) ∩ Visible(caller) }
```

- `Links(P) = { p : core.product_project_link(p, P) ∧ withdrawn_at IS NULL ∧ 同租户 }`——Product 维度边界（blob `2c02b885` / `0307fc96`）。
- `Visible(caller)` = 现行 `require_project_visible` 对该 caller 判定可见的 Project 全集，**逐字复用** `project_visibility_predicate`（blob `db90d685`）：
  - 交互人类（TrustedHuman）：owning Team 有效人类成员（`team_id` JOIN `team_member` JOIN `principal kind='human' AND is_active`，未软删）；
  - 非交互通道（ExplicitGrant）：显式 `core.project_member` 行（未软删）。
- **IV-ACCESS-001 并集支（已批准、谓词分支未实现）**：`ProductMember(caller, P) ∧ p ∈ Links(P)` 也应 ∈ Visible——现行谓词尚未包含该支（§1.5）；落法见 §2.4。

### 2.3 硬性规则（承接任务契约与 D20-4）

1. **不引入额外 Project ACL**：聚合端点对人类调用者不得新增 `project_member` 门槛；TrustedHuman 口径与现行 per-project 面完全一致（这同时满足 IV-ACCESS-001 规则 4「不得额外要求 Project membership」）。
2. **不弱化现行强制**：聚合端点可见集 ⊆ 现行 per-project 可见集——同一 caller 用同一原语逐 Project 判定的并集，不得多出一个 Project。
3. **单一判定点**：谓词真源只有 `project_visibility_predicate` 一处；聚合 SQL 以 EXISTS 内嵌该谓词（同 `require_project_visible` 的组装方式，blob `e37d4d83`），不复制第二份谓词文本语义。
4. **通道口径**：Harness Inbox 是人类 UI。端点入口按 `list_product_tasks` 先例（blob `a52a749c`：非 TrustedHuman 一律 `NotFound`）：**仅 TrustedHuman 通道可用**；机器/凭据通道 404（不泄露）。跨租户一律按不存在。
5. 「直接 Project 授权」的现行位置：在现行实现中，显式 `project_member` 行只对**非交互通道**生效（ExplicitGrant 口径）；对交互人类，单独的 project_member 行**不产生**可见性（谓词只认 owning Team）。聚合端点面向交互人类，故其现行有效谓词就是 owning-Team 成员——这一点与任务契约「直接 Project 授权为现行第三来源」的表述并存不冲突：第三来源作用于机器通道，而机器通道不是本读面的受众。

### 2.4 IV-ACCESS-001 缺口的演进路径（单独列出，不在本候选授权实现）

- **目标谓词**（TrustedHuman 分支扩为并集）：

  ```
  owning-Team 成员（现行）
  ∪ ProductMember(caller) ∧ 有效关联（IV-ACCESS-001 新支）：
    EXISTS (core.product_member pm JOIN core.product_project_link l
            ON l.product_id = pm.product_id AND l.withdrawn_at IS NULL
            JOIN core.project p ON p.id = l.project_id AND p.status <> 'deleted'
            WHERE pm.principal_id = caller AND p.id = project_ref [AND 同租户配对])
  ```

- **唯一改点**：只改 `project_visibility_predicate`（authz.rs）一处——per-project 读面、回复端点门、聚合端点**同时**获得该支，天然满足「禁止额外 Project ACL」与「同一判定点」。禁止只在聚合端点内私加 product_member JOIN（那会破坏 §2.3-3 与 §4 的闭合论证）。
- **授权边界**：该谓词扩展是 API/权限行为变更，需独立实现任务 + Owner 授权；本候选只登记缺口（GAP-2）与改点建议。届时须同步对账既有 Product-scoped 读面（tasks / feeds，DEV-REVIEW-144 NOTE-3）与测试。
- **取舍待 Owner（OD-3）**：聚合端点首发即带该支（与谓词扩展同任务），或首发先用现行谓词、谓词扩展另行授权。本候选推荐**同任务落地**（否则 Product-only 成员在聚合面看不到其 IV-ACCESS-001 已授权的卡片，与已批准授权冲突）；但若谓词扩展排期在前，聚合端点首发用现行谓词也不构成违规（它不弱化任何现行面）。

### 2.5 Team 基线 V1.2 的地位

Team 全域基线 V1.2 保持「目标架构基线」标注（引用须带），不是聚合谓词的授权来源。其 §8 人类 Team-wide 读目标经 PR #55 已在 master 实现一支（交互人类 owning-Team 可见）；其 §7/§10 关于「无 team_id / 分支未合并」的实现状态陈述相对 master 已陈旧（§1.4 漂移登记；2026-12-25 已由移交路径在该基线文内追加带日期增注）。聚合谓词设计**不需要**等待 Team 基线的进一步落地：现行谓词已覆盖其人类读目标；剩余差异（Product 成员支）来自 IV-ACCESS-001 而非 Team 基线。

## 3. 聚合读端点候选契约

### 3.1 对象模型：哪些「需要人处理」事项入队（逐类给源表与派生关系——不新建第二权威）

| item_type | 源表（唯一权威） | 行筛选 | Task/Project 出处 | reason 域 | deadline |
|---|---|---|---|---|---|
| `interaction_required` | `delivery.task_interaction` | `status='pending'`（现行队列同谓词；pending 行恒为开放链行，`uq_task_interaction_open_chain` 保证每 Task 至多一条） | `task_id` + `run_id` + `project_id`（列均 NOT NULL，blob `6f1e9e59`） | 四值：needs_info / needs_decision / needs_approval / external_dependency | `deadline_at NOT NULL`（持久化，§5） |
| `waiting` | `delivery.task_waiting` | `ended_at IS NULL` | `task_id` + `project_id` | 五值：上述四值 + no_executor_available | `deadline` 可空；interaction 介入写入的 waiting 行 deadline=interaction.deadline_at（blob `baec9949` ⑦） |
| `approval` | `governance.review_approval` | `status='pending'` | `task_id NOT NULL` + `project_id` | kind：auto_accept_gate / manual_review / review_degraded | 无列 → 恒 null |
| `approval`（design） | `design.design_approval` | `status='pending'` | **无 task 列** → `task_id = null`；出处仅 `project_id` + `target`（design_id/adr_id/baseline_id + `target_hash`） | kind：design_revision / adr_acceptance / baseline_freeze | 无列 → 恒 null |

派生关系规则：

1. **每行入队 = 源表一行投影**；聚合层不合并、不 Materialize、不派生新状态（AC-02「不新建第二权威」）。
2. **waiting↔interaction 链接派生字段**：interaction 介入会在同事务写一条活跃 waiting 行（`questions[0].interaction_id` 承载 interaction_id，blob `baec9949` ⑦）——聚合投影为 waiting 行增加派生字段 `backed_by_interaction_id`（jsonb 提取，非介入来源的 waiting 行为 null）。**服务端不做语义去重**（不隐藏被 interaction 支撑的 waiting 行）：V0.2 §7 已确立「待办数量 ≠ Task blocked 数量」，双重呈现是现行数据的事实；卡片归并属前端 UI 职责（用该链接字段），不在本契约定义（OD-5）。
3. **approval 无 deadline 是事实不是疏漏**：两个 approval 表无 deadline 列，payload `deadline_at=null`，且 §5 要求客户端把 null 与「未超时」区分呈现。
4. reason 四分类口径：契约层保留各源表原生 reason/kind 值（不翻译、不归并），另提供统一展示字段 `reason_class` ∈ {needs_info, needs_decision, needs_approval, external_dependency, no_executor_available, approval}（approval 两表 kind → `reason_class='approval'`，kind 原值随行携带）——仅为 V0.2 §4.2 的五分呈现 + 审批事项提供稳定筛选维度。

### 3.2 端点形状（REST 路径候选）

**首选（本期）**：`GET /v1/pm/products/{product_id}/human-attention`

- 命名与先例一致：`/v1/pm/products/{product_id}/tasks`（blob `e753e621` L75-76）；「human-attention」沿用现有队列语义名 HumanAttentionQueue（blob `a929d605`）。
- 授权：Product 上下文锚 + §2 谓词。Product 本身不可见/不存在/跨租户 → 404（沿 `list_product_tasks` 的 `NotFound` 口径，blob `a52a749c`）；caller 非 TrustedHuman → 404。
- 数据集 = `Q(caller, P)`（§2.2）。

**可选（演进，OD-1）**：`GET /v1/pm/human-attention`（租户级，跨 Product「我的全部待处理」）。数据集 = Visible(caller) 全集（无 Links 边界）。本候选建议**不随本期交付**（四区 IA 的 Inbox 在 Product 上下文内；租户级聚合的排序/覆盖语义与授权面更大，值得独立契约轮）。

**查询参数（线协议）**：

| 参数 | 类型 | 语义 |
|---|---|---|
| `project_id` | uuid，可选 | Project 维度筛选器（V0.2 §13.3-1「Project 降级为筛选器」的线协议表达）。必须是 `Q` 内成员；`Q` 外或不可见 → 404（不可见即不存在）。多 Project 筛选暂不提供（前端可逐个调用，每调用本身已受权） |
| `reason_class` | 枚举 CSV，可选 | 按 §3.1 `reason_class` 过滤 |
| `item_type` | 枚举 CSV，可选 | `interaction_required` / `waiting` / `approval` |
| `limit` | int，可选 | clamp 1..200，默认 50——沿 `project_run_events` 的 clamp **风格**（blob `a929d605` 实态为 `limit.clamp(1, 500)`，默认值在 handler 侧）；**1..200/50 为本候选自选参数，非现有口径**（DEV-REVIEW-145 NOTE-1） |
| `cursor` | string，可选 | 键集分页游标（§3.4） |

### 3.3 payload 字段契约（统一信封 + 分型字段）

```jsonc
{
  "product_id": "uuid",
  "items": [
    {
      // 出处（V0.2 §4.2：每项必须显示来源 Task、Project、Run）
      "item_id": "uuid 源表行 id",
      "item_type": "interaction_required | waiting | approval",
      "source_table": "delivery.task_interaction | delivery.task_waiting | governance.review_approval | design.design_approval",
      "project_id": "uuid", "project_name": "text（JOIN core.project 派生）",
      "task_id": "uuid | null（design approval 恒 null）",
      "task_title": "text | null",
      "task_status": "text | null",
      "run_id": "uuid | null（仅 interaction 必有）",
      // 分类与时效（V0.2 §13.3-4：deadline 一级元素）
      "reason_class": "needs_info | needs_decision | needs_approval | external_dependency | no_executor_available | approval",
      "reason": "源表原生值", "kind": "approval 原生 kind | null",
      "deadline_at": "timestamptz | null",
      "created_at": "timestamptz（waiting 行取 since）",
      "status": "源表 status 原值（入队行恒 pending / active 语义，见 §3.5）",
      // 分型扩展
      "interaction": { "title", "question", "options", "required_response", "chain_open", "retry_of" } | null,
      "waiting": { "questions", "requested_from", "backed_by_interaction_id" } | null,
      "approval": { "source": "review | design", "target": {…design approval 携 target_id/hash} } | null
    }
  ],
  "total": "int（Q 内符合当前过滤的行总数，独立于本页计算）",
  "next_cursor": "string | null",
  "generated_at": "timestamptz（服务端生成时刻，V0.2 §7 覆盖披露）",
  "project_count": "int（本次扫描的可见关联 Project 数——覆盖范围披露，V0.2 §7）",
  "truncated": "bool（total > 已返回行数时 true）"
}
```

约束：字段均为派生只读；`project_name` 等展示性 JOIN 不改变权威归属；response 契约字段（`options/required_response`）只对 `interaction_required` 非空——V0.2 §4.2「只有存在有效响应契约的事项才展示操作控件」的线协议支撑。（呈现含义的边界登记见 §4「Inbox UI 呈现含义」。）

### 3.4 分页 / 排序（deadline 升序优先）

- **排序**：主键 `deadline_at ASC NULLS LAST`（approvals 与无 deadline waiting 沉底）；次键 `created_at ASC`；三级键 `item_id ASC`（跨类型 UNION 的稳定 tie-break）。过期 deadline（§1.7 超时未处置的 waiting 行）自然排最前——与「deadline 一级元素」的紧迫度语义一致。
- **分页**：键集游标（cursor = 末行 `(deadline_at, created_at, item_id)` 三元组编码），避免 OFFSET 在行被消费/超时后翻页漂移或漏行；`total` 每页独立返回（行会流转，客户端不得把 total 当稳态）。备选 OFFSET 方案见 OD-2。**游标 NULL 编码为实现期定义项，实现授权前须明确**（DEV-REVIEW-145 NOTE-2）：首键 `deadline_at ASC NULLS LAST` 可空，cursor 编码须含 NULL 标记语义（区分 NULL 行，否则 NULLS LAST 段的续页定位不唯一）；`item_id` 为源表 uuid、跨类型唯一，三元组全序在契约层自洽。
- **一致性口径（幂等/一致性）**：
  - 端点为纯只读、无副作用，无幂等键需求；重复请求安全。
  - **单请求快照一致性**：三类投影在同一 SQL 语句/事务内完成（单库单事务，无跨服务聚合）。
  - **读己之写**：回复事务提交后（interaction → responded + waiting 结行同事务，blob `baec9949` / `interaction.rs` L908-909），同一连接后续队列读即不再含该卡片——无最终一致性窗口。
  - **翻页间不保证快照稳定**：游标翻页期间行流转（新介入入队、旧行被消费）属预期；客户端以 `generated_at` 标示数据时点，不得假设跨页全序。

### 3.5 租户级 vs Product 级分层取舍建议

| 维度 | Product-scoped（首选） | 租户级（演进） |
|---|---|---|
| IA 对齐 | 四区 IA 的 Harness Inbox 在 Product 上下文内（D20-2） | V0.2 §13.3-1 全局可见的完全体 |
| 授权边界 | `Links(P) ∩ Visible`，Product 锚天然限界（IV-ACCESS-001 规则 5「未关联不授权」由 Links 直接保证） | Visible 全集；无 Product 边界，覆盖 = 用户全部可见 Project |
| 排序语义 | Product 内 deadline 序 | 跨 Product deadline 序（同构） |
| 性能 | 关联集合先行过滤，代价小 | 全可见 Project 扫描，需谓词下推优化 |
| 建议 | **本期交付** | 登记为演进项（OD-1），待 Owner 确认是否立独立任务 |

两读面共享同一对象模型、谓词原语与排序规则；租户级不是 Product 级的简单拼接，而是去掉 Links 边界的同构查询。

## 4. 回复上下文复用论证（聚合卡片 → 既有 POST responses 的授权闭合）

**命题（V0.2 收窄，DEV-REVIEW-145 MINOR-1）**：对聚合数据集 `Q(caller, P)` 中的任何 `interaction_required` 卡片，caller 调 `POST /v1/pm/interactions/{interaction_id}/responses` 时，**可见性门（`require_project_visible`）与人工决策通道门（`require_human_decision_context`）按构造必然通过**，回复链无需任何改造；**V0.1 的「必然通过其门链」普适命题不成立**——应用服务检查对卡片 reason 与 deadline 的既有语义照常生效，存在两条继承的拒绝路径（见下方披露）。

**论证（按门链逐门，blob `0d4e7ac2`）**：

1. **interaction → project 解析**：卡片的 `interaction_id` 来自 `delivery.task_interaction` 行（租户内），解析必成功。
2. **`require_project_visible(project)`**：聚合端点把卡片收入 `Q` 的条件就是 `project ∈ Visible(caller)`，而 Visible 由**同一个** `project_visibility_predicate` 判定（§2.3-3 单一判定点）→ 同一 caller 同一 project 两次判定同真。**这是构造性闭合，不依赖两处实现的巧合一致**。
   - 推论（反证排除）：若聚合端点使用任何更宽的谓词（例如私加 Product 成员支而不改共享原语），就会出现「卡片可见但回复 404」的破窗——§2.4 的谓词扩展必须落在共享原语上，正是为了堵死这条缝。
3. **`require_human_decision_context`**：聚合端点仅 TrustedHuman 通道可用（§2.3-4），人工决策通道放行；机器通道既进不了聚合面，也过不了此门——两侧一致。（DEV-REVIEW-145 NOTE-3：此门在 auth_mode 推导之外**另查库** `principal.kind='human'`；现行鉴权下 interactive/off 仅人类会话持有，两判定不分化。若未来出现非 human 主体持 interactive 会话，「聚合面可见而回复 403」的分化将出现——属「门链 ≠ 可见性」的一般情形，非本契约新增风险面；实现任务如愿意可在聚合入口复用同一查库校验以对齐，非必需。）
4. **应用服务六项检查**：与读取路径无关，照常执行（fail-closed 二次断言）——**其中检查③与检查⑤构成两条继承性拒绝路径，见下方披露；这正是 V0.1 普适命题被 MINOR-1 证伪的具体位置**。
5. **幂等重试**：卡片回复携带 `idempotency_key`，重放返回 `replayed=true`（blob `70b547a1`）——聚合卡片上的重试安全。
6. **跨 Project 卡片回复语义**：调用方无需处于该 Project 的 UI 上下文（§1.6）；可见性门按卡片所属 project 独立判定。聚合卡片上的 `project_id` 只是展示与下钻信息，不参与授权（授权真源是服务端按 interaction 解析出的 project）。
7. **waiting / approval 卡片**：无响应契约 → 聚合契约不为其提供操作控件字段（§3.3），不存在回复闭合问题。approval 的裁决走其既有审批端点（不在本契约范围，仅登记衔接事实：其可见性同样由 per-project 面的 `require_project_visible` 门控）。

**继承的拒绝路径披露（V0.2 新增；不新增字段/端点/授权分支，仅如实披露既有行为）**：

1. **检查③治理级回复门（reason 级授权）**：`reason == "needs_approval"` 的交互卡片在应用服务 `submit_interaction_response` 中强制 `ensure_governance_authorized`（Project Lead 或已授权 Approver），其余调用者一律 `403 Forbidden`（"this interaction requires Project Lead or an authorized Approver"；`crates/pm-application/src/interaction.rs` blob `baec9949` L1015-1026，R-ACP-10 已裁 a 分级）。`needs_approval` 是 `task_interaction.reason` 的四值之一（blob `6f1e9e59` CHECK），此类卡片 `required_response` 恒真、`options/required_response` 非空（§3.3 会展示操作控件）——即存在**数据集内可见、但回复被既有门 403 拒绝**的卡片子集。R-ACP-10 的治理分级本身是既裁行为，本契约不质疑其正当性，也不改变它。
2. **检查⑤清扫间隙瞬态 Conflict**：已过 `deadline_at` 但尚未被 worker sweep 置 `timed_out` 的 pending 行，回复触发检查⑤ `Conflict("human intervention deadline has passed")`（blob `baec9949` L1059-1064，源码注释自认「§8.2 清扫间隙竞态兜底」）——**瞬态既有行为**，随 sweep 收敛消失。

两条路径均为**现行 per-project 面的既有行为**（Project 页同样向无治理角色的可见成员展示 needs_approval 卡片并可能在回复时 403；过期未清扫行在 per-project 面同样可能 Conflict），聚合设计未引入新风险面。

**Inbox UI 呈现含义（登记，不属本契约）**：上游 IA 基线 V0.2 §4.2「只有存在有效响应契约的事项才展示操作控件」在 needs_approval 子集上不足以防止无效操作控件——**有响应契约 ≠ 该 caller 可提交**。needs_approval 卡片的操作控件需容错 403（拒绝时如实转达治理级原因）或按 reason/角色预判隐藏/降权；具体呈现设计留给前端任务。

**结论**：回复链**零改造复用既有 REST** 成立（AC-03）——可见性门与人工决策通道门按构造闭合，两条继承性拒绝路径（检查③/⑤）是现行 per-project 面既有行为、非本契约引入，本契约不改变也不绕过它们；本契约不需要也不得为聚合卡片引入任何新回复端点或新授权分支（含绕过检查③治理门的任何分支）。

## 5. deadline / 超时 / 重试事实契约（进入 payload 的字段与语义）

| 事实 | 字段 | 语义（服务端承诺） |
|---|---|---|
| 默认 120s 窗口 | （配置事实，不入 payload） | `AI_PM_HUMAN_INTERVENTION_TIMEOUT_SECS` 缺省 120（blob `baec9949` L36-41） |
| 绝对截止 | `deadline_at` | interaction 行：创建事务一次性持久化 `now()+N`，**不重算、不顺延**；waiting 行：介入写入时同值、其他来源可空；approval：无此事实 → null |
| 服务端时钟权威 | `generated_at` | 服务端生成时刻；**服务端不下发剩余时长**，客户端以 `deadline_at − generated_at`（结合自身时钟偏差处理）渲染倒计时 |
| 已超时判定 | `status` + `deadline_at` | `status='pending' ∧ deadline_at < generated_at` 即「已过期待清扫」（sweep 周期性执行，worker 循环 blob `dddde6f0` L243）；payload **不新增** derived 「expired」字段（避免与 sweep 后的 `timed_out` 状态形成两套真值），过期判定规则写入本契约由客户端按规则呈现 |
| 超时后果 | （不在队列） | sweep 后 interaction `status='timed_out'` → 离开 pending 队列；调度保护 human_wait→timed_out；链保持开放（ACP-439）；**数据上仍表现为活跃 waiting 行 + 过期 deadline + 无 pending interaction**（§1.7）——该形态随 waiting 腿入队，是 Inbox 感知「超时未处置」的唯一途径 |
| 重试 | 新卡片 | `retry_interaction` 仅对 timed_out/cancelled 前驱挂 `retry_of` 新行、**新 deadline = now+N**（blob `baec9949` L768+）——payload 携带 `interaction.retry_of` 供链上归并展示；旧 waiting 行在链未结行前仍在 |
| 结行 | （离队） | waiting 行被回复消费 / 咨询结行 / 评审裁决结行（`ended_at` 置值，§1.7）→ 下一读不再出现 |

**对 V0.2 §13.3-4 设计约束的落实**：deadline、状态与重试事实全部进 payload 一级字段（`deadline_at` / `status` / `interaction.retry_of` / `generated_at`），120s 窗口的紧迫呈现由前端按本契约字段渲染；本契约不改任何超时行为（Non-goal）。

## 6. 能力缺口登记

| # | 缺口 | 现状证据 | 本契约补什么 | 实现还缺什么（另行授权） |
|---|---|---|---|---|
| GAP-1 | 无 Product-wide/跨 Project 聚合队列端点 | master 全树无路由（§1.1）；前端无 Product-wide 读取方法 | 端点形状、对象模型、payload、分页、一致性（§3） | 后端实现 + 前端 Inbox 接线；实现任务另行授权 |
| GAP-2 | IV-ACCESS-001 Product 成员方向未落谓词 | 现行谓词无 `product_member` 支（§1.5）；DEV-REVIEW-144 §6 对账行 + NOTE-3 同源 | 目标谓词 SQL、唯一改点（`project_visibility_predicate`）、对账清单（tasks/feeds 一并对账，§2.4） | 谓词扩展实现 + 测试 + Owner 授权（与 OD-3 排序决策联动） |
| GAP-3 | 现行 per-project 队列无分页 | `project_waiting` 三腿全量返回（blob `a929d605`） | 聚合面带键集分页 + total/truncated（§3.4）；per-project 面保持不动（本契约不改既有端点） | 无（聚合面实现自带） |
| GAP-4 | 「超时未处置」无显式状态行 | sweep 不结 waiting 行，过期形态仅由数据组合表达（§1.7/§5） | 契约明确过期判定规则（status+deadline_at）与等待行语义，使客户端可正确呈现；不新增服务端状态 | 无（若 Owner 要求显式 derived 字段或服务端清扫 waiting，另行任务） |
| GAP-5 | design approval 无 Task 出处 | `design.design_approval` 无 task 列（blob `6345eb36`） | payload `task_id=null` + target 字段如实披露出处边界（§3.1） | 若 Owner 要求 design approval 入 Task 维度，属领域建模变更，另行任务 |
| GAP-6 | MCP 工具面无对应读工具 | IVP-AI-PM-MCP-001（**Draft 0.1.0**）26 工具清单无跨 Project 枚举类工具（F-34 口径） | 本契约为 REST 人类读面，不触碰 MCP 面 | 若未来 Harness 需要聚合读，须按协议流程新增工具并修订协议（现 Draft 不构成依据） |

## 7. 开放决策清单（留给 Owner，不代决）

| # | 决策 | 选项与建议 |
|---|---|---|
| OD-1 | 租户级读面是否立项 | 建议：本期仅 Product-scoped（§3.5）；租户级 `GET /v1/pm/human-attention` 待四区 IA 落地后按需另立契约 |
| OD-2 | 分页风格 | 建议：键集游标（稳定性优先；游标 NULL 编码为实现期定义项，§3.4）；OFFSET 实现更简单但翻页漂移。实现任务可在两案间复核成本后终定 |
| OD-3 | GAP-2（IV-ACCESS-001 谓词支）与聚合端点的交付排序 | 建议：同任务落地（§2.4）；若谓词扩展先期独立授权，聚合端点首发用现行谓词亦合规 |
| OD-4 | design approval 是否随 v1 入队 | 建议：入队（`item_type='approval'`，`task_id=null` 如实披露）；若 Owner 认为设计审批不属 Harness Inbox，可裁减为仅 review approval |
| OD-5 | waiting↔interaction 双重呈现的归并层 | 建议：服务端只提供 `backed_by_interaction_id` 链接字段、不做语义去重；卡片归并归前端 UI 设计 |
| OD-6 | 端点命名 | 建议 `human-attention`（沿 HumanAttentionQueue 语义）；备选 `waiting-queue` / `inbox`——命名不影响契约语义 |

## 8. 评审要求

独立评审必须核验：

1. **blob 钉值逐条复核**：§源基线全部 blob 在 `origin/master@277ff0b1` / `origin/main@9ce399b0` 实存且内容与本文论断一致；§1.4 的 PR #55 合入事实（提交 `44bd2be6`、迁移 0063 在 master 树）独立取证。
2. **谓词合规**：§2 是否逐字满足 IV-ACCESS-001（无额外 Project ACL、未关联不授权）与「单一判定点」规则；§2.4 演进路径是否被误读为本候选的实现授权。
3. **无第二权威**：§3 对象模型是否全部派生自四张源表；`backed_by_interaction_id` / `reason_class` / `project_name` 等派生字段是否被误读为新状态存储。
4. **回复闭合论证**：§4 收窄后的命题与两条继承性拒绝路径披露（检查③/⑤）是否与源码实态一致；是否存在披露之外的第四条「聚合可见但回复被拒」路径。（V0.2 已知答案：两条继承性路径已披露于 §4——定向复核以 DEV-REVIEW-145 §8 修订条件为准。）
5. **deadline 语义**：§5 是否如实反映「持久化不重算不顺延」「sweep 不结 waiting」「重试 = 新行新 deadline」；是否把目标行为写成已实现。
6. **实现授权无泄漏**：本文不得含任何被读作实现授权、API 冻结或协议变更的表述；GAP-2 演进路径与 OD 清单必须保持「待 Owner / 待授权」。
7. **状态一致性**：对 DEV-TASK-140 等并发推进任务的引用采用钉时 + 委托表述，评审时以各任务文档当时内容为准。

## 变更历史

| 版本 | 日期 | 变更 |
|---|---|---|
| V0.1 | 2026-12-25 | 初稿：现状核验（含 Greenfield 已合入 master 重大发现）、可见性枚举谓词、聚合读端点候选契约、回复复用论证、deadline 事实契约、缺口登记、开放决策、评审要求；经 DEV-REVIEW-145 评审 PASS WITH CONDITIONS（0 BLOCKER / 0 MAJOR / 2 MINOR / 3 NOTE） |
| V0.2 | 2026-12-25 | 评审条件整改版（对象 V0.1 blob `26044f22`；依据 DEV-REVIEW-145 §8）：**MINOR-1（强制）**——§0/§4 命题收窄为「可见性门 + 人工决策通道门按构造必然通过」，如实披露检查③治理级回复门（needs_approval 非 Lead/Approver 403，blob `baec9949` L1015-1026）与检查⑤清扫间隙瞬态 Conflict 两条继承性拒绝路径，「零改造复用既有 REST」结论不变；登记 Inbox UI 呈现含义（留前端任务）；NOTE-2 游标 NULL 编码实现期定义声明（§3.4）；NOTE-1 clamp 数值归属澄清（§3.2）；NOTE-3 TrustedHuman/kind 分化点并入门链表述（§4-3）；§8-4 已知答案注记。零新增字段/端点/授权分支；不构成实现授权 |
