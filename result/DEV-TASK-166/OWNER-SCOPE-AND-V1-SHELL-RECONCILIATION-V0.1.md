# DEV-TASK-166 — V1 Shell 与 Goal-chat OwnerScope 协调方案 V0.1

- 日期：2026-12-26
- 状态：**COORDINATOR DESIGN PROPOSAL / NOT OWNER-ACCEPTED**
- 适用任务：DEV-TASK-166、DEV-TASK-169
- 目的：在不改变既有 Owner Decision Record 的前提下，消除 V1 Shell 与 Product/Project Goal-chat OwnerScope 之间的表面冲突。

## 1. 权威边界（不得改写）

1. OD-03=A 继续有效：React 采用 Owner 确认的 V1 Shell，包括持久化、Project-bound AI Chat。
2. V1 Shell 的 Global AI 仍只是 Project 选择入口；选择 Project 后创建或恢复该 Project 的 Conversation。Project 间不得转移或混合 Conversation、Context、Sources、Results、Actions 或 History。
3. DEV-TASK-169 的 Goal-chat 是独立领域契约；其结构化响应位于 `metadata.goal_chat_envelope`，不得与旧 AI Conversation 的 `metadata.envelope` 混同。
4. DEV-TASK-169 当前设计候选保留 Product 与 Project 两种 Goal-chat OwnerScope；本方案不更改 Owner Decision Record，也不把设计候选描述为 Owner 已接受。

## 2. 已核实的后端事实

在 `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`：

- `OwnerScope` 明确定义为 `Project(Uuid) | Product(Uuid)`。
- Goal-chat 创建请求显式携带 `owner_scope`。
- 数据库以 XOR 约束保证单个 Goal-chat 恰好属于 Project 或 Product 之一。
- Goal-chat 列表按一个明确的 OwnerScope 查询。
- Project scope 与 Product scope 使用各自的服务端成员资格/授权检查；Product scope 仅允许交互式人类通道。
- 读取 Goal-chat 时，服务端从持久化 owner 列恢复 OwnerScope 并重新验证访问权限。

证据：
- [Goal-chat OwnerScope 与创建/列表服务](https://github.com/Idevance/ai-pm/blob/a226774d64a5c0af5de09beeec98c89343aa85c7/crates/pm-application/src/goal_chat/mod.rs)
- [Goal-chat OwnerScope XOR 数据库约束](https://github.com/Idevance/ai-pm/blob/a226774d64a5c0af5de09beeec98c89343aa85c7/migrations/0076_goal_chat.sql)
- [Goal-chat API 授权矩阵测试](https://github.com/Idevance/ai-pm/blob/a226774d64a5c0af5de09beeec98c89343aa85c7/apps/pm-api/tests/pm_goal_chat.rs)

## 3. 推荐的 UI 映射

### 3.1 Project-owned Goal-chat → V1 持久 AI Chat

- V1 持久 Chat 区域只呈现当前明确选定 Project 的 Project-owned Goal-chat。
- Global AI 入口先展示 Project 选择；用户选择后，才创建或恢复该 Project scope 下的会话。
- 未选择 Project 时显示 Project 选择/空状态，不创建无 OwnerScope 的会话。
- Project 切换只切换该区域的 Project-owned 会话；不得将旧 Project 的 Context、Sources、Results、Actions 或 History 带入新 Project。
- Context Panel 继续对应此 Project-bound Chat。

### 3.2 Product-owned Goal-chat → Product 主工作区

- `/products/:productId/goal-chat` 只呈现该 Product scope 的 Goal-chat 列表/工作区。
- Product-owned Goal-chat 在 Product 主画布中打开，沿用 HCI-01 Conversation + Subject Workspace 交互。
- Product-owned Goal-chat 不进入 V1 Project Chat 区域，不伪造 Project 归属。
- Product 页面上的 Product Goal-chat 与 V1 Project Chat 是两个独立的 OwnerScope/会话上下文；UI 必须通过位置、标题和上下文标识清楚区分。
- 不因 Product 与 Project 在路由中同时出现，就推断二者的成员资格、归属或授权关系。

### 3.3 共通规则

- 两种 OwnerScope 使用同一个 Goal-chat 领域契约和现有服务端 API；单个 Goal-chat 不能同时属于 Product 与 Project。
- Subject、消息历史、Execution、Outputs 和权限始终归属于其原 Goal-chat。
- 不跨 OwnerScope 自动迁移、合并、复制或共享会话内容。
- 所有 OwnerScope 和权限均以服务端返回/验证为准；URL 仅提供导航上下文。
- 保留 DEV-TASK-169 已记录的 REST-first Alpha、未知状态、幂等、审计前置条件等约束。

## 4. 对 DEV-TASK-166 V0.2 的必要修订

1. 删除“不是传统后台 + 永驻聊天侧栏”“不采用永久占据屏幕宽度的 AI Chat 侧栏”“不设置常驻 AI Chat 侧栏”等与 OD-03=A 冲突的绝对表述。
2. 将全局 Shell 改为 V1 四个持久区域：Navigation、Main Area、Project-bound AI Chat、Context Panel；1440px 宽度仅作为基准，不作为所有屏幕强制固定值。
3. 将 Product 的四区 IA（Overview、Goal-chat、Harness Inbox、Execution、Resources；Settings 独立）与 Shell 空间布局分开描述。
4. 明确 Product-owned Goal-chat 位于 Product 主工作区；Project-owned Goal-chat 位于 V1 持久 Chat 区域。
5. 保留 Goal-chat 内部 HCI-01 Conversation + Subject Workspace；它不等于全局 Context Panel。
6. 在桌面、平板、手机和 Focus Mode 线框中，分别标明 Project Chat、Product Goal-chat 和 Context Panel 的身份及折叠/恢复行为。
7. 更新状态矩阵，覆盖：未选 Project、Project Chat loading/empty/forbidden/unknown、Product Goal-chat loading/empty/forbidden/unknown、Product 与 Project 同时存在时的独立状态，以及切换后上下文隔离。

## 5. 不在本方案授权范围内

- 不修改 OD-01 至 OD-04 或 Owner Decision Record。
- 不修改后端 API、schema、OwnerScope 或权限逻辑。
- 不新增旧 AI Conversation 的 `metadata.envelope` 功能，也不把它混入 Goal-chat。
- 不实现、发布、部署、切流或退役 Vue。
- 不合并 PR #7；PR #7 在 Shell、路由与设计基线对齐并完成独立验收前继续保持 Draft。
- 本文只是协调者设计提案；不得标记为 Owner Accepted、Independent UX Passed 或 Implementation Authorized。

## 6. 待验收条件

- [ ] V1 四区 Shell 与 OD-03=A 完全一致。
- [ ] Product IA 与 Shell 区域明确分离。
- [ ] Project-owned 与 Product-owned Goal-chat 映射符合本方案，且不虚构归属。
- [ ] Project Chat 与 Product Goal-chat 的上下文、历史、权限和状态不会串用。
- [ ] HCI-01 Subject Workspace 与 V1 Context Panel 职责清晰且不混同。
- [ ] 响应式与 Focus Mode 保留四区语义，不发生水平溢出或状态丢失。
- [ ] DEV-TASK-166 独立 UX 评审通过并由 Owner 验收。
- [ ] PR #7 另行完成实现验收；本方案不构成合并授权。
