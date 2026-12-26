# DEV-TASK-166 — React 前端真实能力与 API 映射审计 V0.1

- 日期：2026-12-26
- 状态：**SOURCE AUDIT / DRAFT；只读核查；未完成独立评审**
- Task：[DEV-TASK-166](../任务/DEV-TASK-166-React前端交互设计.md)
- 项目：[Idevance/frontend](https://github.com/Idevance/frontend)
- 后端核查基线：`Idevance/ai-pm` main，commit `0c4157dfd75345ffd0945e98ca2953529497b68d`
- 旧前端核查：`Idevance/ai-pm-frontend` package.json blob `88015a8aa3b397adbdb0ee4442a93df9980337f2`
- 说明：本报告只记录本次直接读取到的源码事实；未读到的实现不推断为存在或不存在。

## 1. Executive findings

1. **Goal-chat 有独立领域和 REST 入口**，并非待从旧 `ai_conversations` 改名而来。API 支持 Product / Project OwnerScope、GoalChat、Subject、Message、Goal、Output、Workspace、DomainObject activation、Cognition refresh、Handoff、Discovery、Complete / Cancel 等能力。
2. **Human Attention 聚合读面已经存在**：Product 级与租户级 GET；只允许 TrustedHuman 通道。它是三类权威源行的只读投影，不产生新状态。
3. **Inbox 卡片可见不等于可回复**。特别是 needs_approval 交互还存在应用服务治理角色门（Project Lead / 授权 Approver）与瞬态 Conflict；UI 必须把“可见”“可回复”“提交成功”分开表达。
4. **Execution 读面有多种 Project-scoped 端点**，包括 waiting、overview、run-events、agents、Task collaboration、Run authorization / commands / continuation / commits。Product-wide Execution 还需核验 Product Task 读面和 Product-owned Task 新语义；不得枚举项目后拼接成“全量 Product 执行态势”。
5. **Product Task 语义已演进**：当前 backend 的 Product Task 面注释明确为 `owner_product_id` / Product-owned Task；WorkPackage 根锚为 Product。不要沿用旧 V0.2 文档中所有 task_product 关系都是当前主集合的过时描述。
6. **Response Envelope 八类契约有真实类型白名单、payload 必填字段和 11 个状态词**；校验失败按纯文本降级，不伪造卡片。Envelope 展示本身与交互写回是两个不同机制。
7. **不能把旧 AI Collaboration Workspace 四栏布局直接当作 React 页面结构**。已接受的 Product-centric IA 定义四个产品一级区域；旧 DR-C8 的 Navigation / Main / AI Chat / Context Panel 是 Shell 布局裁决。React 需要明确组合关系，不能混淆导航分类与空间布局。
8. Resources 已核实当前 AI-PM Project Knowledge、Project Cognition、Project Goal 的只读 API；旧独立 PC/KB/ProjC provider 不是当前 UI 读面。详见 §7 和 §10。

## 2. Goal-chat API 能力

来源：`apps/pm-api/src/pm_goal_chat.rs` blob `5fb714c51b4a559aa7e5278d955b15c645934888`。

已直接核验的路由/处理器：

| 能力 | REST 路径/动作 | 交互含义 |
|---|---|---|
| Goal-chat 创建 | `POST /v1/pm/goal-chats` | 创建独立 GoalChat；返回 201 |
| 按 OwnerScope 列表 | `GET /v1/pm/goal-chats?owner_scope_kind=&owner_scope_id=` | Scope 必填；支持 product / project；缺失/非法 400 |
| 详情 | `GET /v1/pm/goal-chats/{goal_chat_id}` | 恢复 GoalChat |
| Subject 列表/分叉/选择 | `GET .../subjects`、`POST .../subjects/fork`、选择 Subject 路由 | Subject 是对话分支组织实体；不是普通 tab |
| 消息历史 | `GET .../subjects/{subject_id}/messages?after_sequence=&limit=` | sequence 游标分页 |
| 用户消息提交 | `POST /v1/pm/goal-chats/{goal_chat_id}/messages` | 201 新接受；幂等重放 200；返回 message + execution |
| Goals | `GET/POST .../{goal_chat_id}/goals`、`PUT .../goals/{goal_id}`、确认 | Goal 有独立工作区行为 |
| Outputs | `POST .../{goal_chat_id}/outputs`、`GET/PUT .../outputs/{output_id}`、retain | 产出物是 Goal-chat 领域实体 |
| Workspace | `GET .../{goal_chat_id}/workspace` | 工作区投影 |
| Domain Objects | Subject 下列表/详情/activate/deactivate/activations | 只有显式 activation 是相关领域对象来源；不可从摘要推断 |
| Cognition | Subject cognition 读取、refresh 请求、refresh 历史/详情 | 刷新有独立记录和状态 |
| Handoff | 创建/列表/mark-submitted | 交接不是自动创建正式 Task 的同义词 |
| Output Discovery | `GET /v1/pm/goal-chat-outputs/discover?q=&limit=` | 搜索可访问 retained Outputs |
| 生命周期 | `POST .../{goal_chat_id}/complete`、`/cancel` | GoalChat 级生命周期动作 |

授权：每个端点从服务端鉴权结果取得 principal / tenant / auth_mode，并在服务层按当前 principal + exact OwnerScope 重新授权；不可访问统一 404，不泄露存在性。OwnerScope 由当前 Product / Project 上下文派生并显示，不让用户手工输入 UUID。

**本轮未在该 Router 中发现独立 SSE/WebSocket 流式订阅路由。** 消息提交返回 execution 引用；流式呈现、Execution 状态更新/恢复所依赖的实际传输与读取契约仍需从 worker、execution API 和前端协议继续核验。交互稿不得先承诺实时 token stream 或取消当前生成。

## 3. Human Attention / Inbox API 能力

来源：
- `apps/pm-api/src/human_attention.rs` blob `e8ed3c82da8af95b9558df1ebc971eceec28abbe`
- `crates/pm-application/src/human_attention.rs` blob `1f1139692c489f3399ff013ee3f2470f93d73f30`
- Product-wide 读契约：`Product-wide人工介入聚合读契约-设计候选-V0.3.md`（dev-ai-om 当前候选）

| 读面 | 路径 | 事实 |
|---|---|---|
| Product Inbox | `GET /v1/pm/products/{product_id}/human-attention` | Product 级投影 |
| Tenant Inbox | `GET /v1/pm/human-attention` | 租户级可见集投影 |

过滤参数：`project_id`、`reason_class` CSV、`item_type` CSV、`limit`（默认 50，clamp 1..200）、`cursor`。返回包含 `items`、`total`、`next_cursor`、`generated_at`、`project_count`、`truncated`；Product 级另含 `product_id`。

事项类型：
- `interaction_required` ← `delivery.task_interaction` pending；
- `waiting` ← `delivery.task_waiting` 活跃行；
- `approval` ← `governance.review_approval` + `design.design_approval` pending。

reason_class 白名单：`needs_info`、`needs_decision`、`needs_approval`、`external_dependency`、`no_executor_available`、`approval`。

**安全/交互硬约束**
- 只有 TrustedHuman（interactive/off）通道可读；机器/凭据通道统一 404。
- 聚合读面是纯派生投影：不新增状态，不把多张源表合成新的业务状态机。
- 卡片显示不代表当前用户有权回复。needs_approval 回复还需通过应用服务的治理级角色门；非 Project Lead / 已授权 Approver 会 403。
- 回复动作复用 `POST /v1/pm/interactions/{interaction_id}/responses`，body 包含 `response_payload` 和必需 `idempotency_key`；不要在前端实现第二套 Inbox reply endpoint。
- DEV-决策-020 D20-6 已接受默认人工介入 120 秒超时设计约束；Human Attention DTO 的 deadline_at 可空，approval 来源没有 deadline 列，waiting 的时间来自 since/created_at。UI 应对服务端实际返回的 interaction deadline 显著展示；不得在前端自行生成权威 deadline，也不得把 120 秒套给 approval / waiting。若适用的 interaction_required 项缺少 deadline_at，应记录后端读模型与已接受产品规则之间的契约缺口。

## 4. Execution / Product Task

来源：
- `apps/pm-api/src/pm_execution.rs` blob `9362a362492341b16f87d8fe81d67431eea4bf60`
- `apps/pm-api/src/pm_delivery.rs` blob `d6da48f8b9d568f69ee945165c9e04f9a4625b9c`
- `apps/pm-api/src/products.rs` blob `8843abdf731c587807d7ed54aa0f20555ef05a33`
- `apps/pm-api/src/task_products.rs` blob `e618c72715a3ce3b7bdcc571e00e1da7463357ba`

已核验的 Project-scoped GET：
- `/v1/pm/projects/{project_id}/waiting`
- `/v1/pm/projects/{project_id}/execution-overview`
- `/v1/pm/projects/{project_id}/run-events`
- `/v1/pm/projects/{project_id}/agents`
- `/v1/pm/tasks/{task_id}/collaboration`
- `/v1/pm/task-runs/{run_id}/execution-authorization`
- `/v1/pm/task-runs/{run_id}/commands`
- `/v1/pm/task-runs/{run_id}/continuation`
- `/v1/pm/task-runs/{run_id}/commits`
- Task delivery：`GET /v1/pm/tasks/{task_id}/delivery`；Project delivery：`GET /v1/pm/projects/{project_id}/delivery`

Product 级读面：
- `GET /v1/pm/products/{product_id}/tasks`：Product-owned Task 面，读取 `delivery.task.owner_product_id`；不要将它与 Project-scoped Task 或历史 task_product link 混为一谈。
- `GET /v1/pm/products/{product_id}/work-packages`：WorkPackage 根锚为 Product。
- Task 仍保留 Project 执行上下文；一个 Product WorkPackage 可组织跨 Project Tasks（以实际领域关联为准）。

**交互规则**
- Product Execution 主列表以 Product Task 读面/契约为准，不枚举 Product 关联 Project 后拼接项目任务。
- 点击 Task 后，按 Task 详情返回的真实 Project / Product 关联决定可用下钻；Run 详情沿 Run ID 读取对应附属事实。
- Task 状态、Run 状态、waiting、Agent、delivery_state、review/acceptance 是不同事实，不压成一个“进度状态”。
- delivery_state=delivered 表示仓库交付契约完备，不等于 Task 已验收/完成。
- Run events 当前是 Project-scoped；Product-wide timeline 是否可用需单独核实，不能把多个项目事件在客户端排序后冒充一致性快照。

## 5. Response Envelope 契约

来源：`crates/pm-application/src/ai_interaction_envelope.rs` blob `416ad8ab9b881b736000b014deb6b8bf6850dc90`。

八类白名单：
- informational：payload 必需 `contentMarkdown`
- recommendation：`summary`、`explanationMarkdown`、`benefits`、`risks`
- proposal：`proposalType`、`changes`、`impact`、`related`、`version`
- question：`groupTitle`、`questions`（非空数组）
- decision：`background`、`impact`、`options`（非空数组）
- artifact：`artifactType`、`contentMarkdown`、`version`
- action-request：`action`、`target`、`impact`、`permission`、`riskLevel`、`statement`
- execution-result：`agentName`、`taskRef`、`executionState`、`summary`、`changedFiles`、`logs`

状态词：created / presented / in-progress / submitted / validating / processing / accepted / rejected / deferred / resolved / failed。

规则：
- Envelope 位于 message metadata.envelope；消息级，不是线程级。
- 白名单外、payload 缺字段/形态错误时 fail-closed，不生成假卡片；调用方应回退普通文本。
- Envelope 仅负责展示；交互写回与终态生命周期属于独立机制。
- 旧 DR-C4 的七张 UI 卡映射仍可作为视觉呈现参考；Artifact 是八类之一，不能误删为仅嵌入内容。新 React Renderer 必须以八类后端契约为准。

## 6. Product / Shell / Navigation 冲突消解

权威输入：
- Product-centric IA V0.2 已接受（DEV-决策-020）：Product Overview 默认入口，四个产品一级区域为 Goal-chat / Harness Inbox / Execution / Resources；Product Settings 独立承载管理功能。
- AI Collaboration Workspace DR-C8（已确认）：旧产品 Shell 目标为 Navigation / Main Area / 常驻 AI Chat / Context Panel 四个空间列，另有 History Drawer；其目标尺寸 188/518/446/288 是 1440px 下的旧 Shell 设计基线。

两者是不同维度：
- Product IA 定义**用户去哪一个工作区域**；
- Shell 定义**同一时刻屏幕上哪些工作空间可见**。

React 设计候选应采用：
- 四区作为 Product 一级导航/工作区；
- AI Chat 是可跨工作区持续存在的协作面板/工作模式，不再另增第五个产品一级导航；
- Context / Sources / Results / Actions 及 History Drawer 的适用范围需与 Goal-chat 领域及 React Runtime 对齐；不能把旧 Project-bound Conversation 直接套到 Product-scoped Goal-chat。
- 不冻结 188/518/446/288 为 React 必须尺寸；先做可用性与断点设计，结合 React 架构和实际页面密度验证后再裁定。
- Product Overview 是默认 landing page；Goal-chat 作为明确一级区域和默认协作入口，不因常驻 Chat 面板而重复创建两套会话身份。

这是一项设计层的整合解释，最终由独立 UX 评审确认；如与 Owner 已接受决策冲突，必须提交 Owner 裁决，不能由设计团队静默覆盖。


## 7. Resources / Knowledge / Cognition — follow-up source audit

本节基于同一后端 main 基线的补充源码读取，修正本报告第 7 节原先“KB / PC / ProjC provider 尚未逐项核验”的表述。

来源：
- `apps/pm-api/src/documents.rs` blob `97ed3cf90d95e720069dcbfb1377b89fc3ea6796`
- `apps/pm-api/src/pm_cognition.rs` blob `5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d`
- `apps/pm-api/src/routes.rs` blob `203e93d58580f45d9a195cfa796fc9deab1bcf98`
- `docs/README.md` blob `794dbee5bc9ae4c8daaf4a7ce6d882f6686f53c6`（明确记载旧 PC/KB/ProjC 服务化与检索设计已随旧领域退役删除）

### 7.1 Current Project Knowledge read surface

| 能力 | 路径 | 方法 | 说明 |
|---|---|---|---|
| 文档列表 | `/v1/pm/documents?project_id=` | GET | Project-scoped documents + latest revision |
| 文档正文 | `/v1/pm/documents/{document_id}?project_id=` | GET | 从 Git knowledge root 读取 Markdown，并校验记录 revision hash |
| 文档搜索 | `/v1/pm/documents/search?project_id=&q=&limit=&offset=` | GET | Markdown tree section search；offset 分页 |
| Project Goal | `/v1/pm/projects/{project_id}/goal` | GET | 正式 Goal；未建立时明确返回 missing=true / goal=null |
| 引用 | `/v1/pm/documents/{document_id}/references?project_id=` | GET | 文档引用列表 |
| Index state | `/v1/pm/documents/{document_id}/index-state?project_id=` | GET | 索引状态 |

权限边界：
- 文档读取通过 Project 可见性检查；跨租户或不可见 Project 按 NOT_FOUND 处理，避免泄露存在性。
- Knowledge root / index 不可用返回 SERVICE_UNAVAILABLE（例如 KNOWLEDGE_INDEX_UNAVAILABLE），不能解释成“没有资源”。
- 搜索、文档正文、列表均需 Project 上下文；Product UI 应从已选 Product 和其 Project 关联中选择有效 Project，不向用户暴露自由填写 UUID 的输入框。
- 正文权威来自 Git knowledge root；响应带 revision/hash 一致性检查。

写操作（提案、红线确认、veto、reindex、add reference、requirement migration）存在于后端，但不属于 Resources 的只读展示范围，React Resources 不得显示这些控件。

### 7.2 Cognition read surface

| 能力 | 路径 | 方法 | 说明 |
|---|---|---|---|
| Cognition overview | `/v1/pm/projects/{project_id}/cognition` | GET | 最近 runs、最新 run items、active knowledge count、proposed count |
| Cognition knowledge | `/v1/pm/projects/{project_id}/cognition/knowledge` | GET | 项目知识读取视图 |

同模块另有：
- `POST /v1/pm/projects/{project_id}/cognition/runs`：启动 run；
- `POST /v1/pm/projects/{project_id}/cognition/items/{item_id}/decision`：逐项确认/拒绝/暂缓等决策。

Resources 只能展示 GET 读取结果；不得把 Run 启动或 item decision 操作放入只读资源页面。Cognition 写操作如未来要暴露，需在明确的工作流/权限设计中单独处理。

Cognition 源码注释明确：V1 由人工启动 Run；当前只基于既有结构化事实同步派生认知条目，不虚构 LLM 输出；逐项确认是独立人类决策，AI 无确认入口。

### 7.3 Product semantics correction

本轮源码和仓库文档核查发现，当前 AI-PM main 实际可用的资源读取实现为 AI-PM Project Knowledge + Cognition + Project Goal；当前源码中未发现旧独立 PC / KB / ProjC 服务化/检索 provider 的可用读取路由。此结论只描述当前仓库实现现状，**不改变 DEV-决策-020 D20-3 已接受的产品目标（KB / PC / ProjC 只读资源目录与状态）**。

React Resources 必须同时呈现产品目标与实际接通状态：不得把缺失的 KB / PC / ProjC provider 伪装为已连接，也不得未经中央架构映射就把 Project Knowledge / Cognition 直接等同于 KB / PC / ProjC。后续需由中央架构明确目标资源与现有读取实现之间的 owner/provider/协议映射，或提出正式决策变更。

### 7.4 Required interaction changes

1. Resources 保留 D20-3 定义的 KB / PC / ProjC 产品资源分类；当前后端 Project Knowledge / Cognition / Project Goal 仅以“当前实现能力/映射待确认”状态呈现，不自行重命名成正式资源类别。
2. Project Goal 可作为当前已实现的 Project 上下文信息入口；缺失时显示“尚未建立正式 Goal”，不由前端编造。
3. 区分 Empty（服务端成功返回空集合）与 Unavailable（Git knowledge root / index 不可用）。
4. 文档搜索必须明确 Project scope；Product 上下文可提供 Project picker，但 Project UUID 不作为手工输入字段。
5. 所有知识写入/审批/重建索引操作均不进入只读 Resources。


## 8. 其余能力缺口

本轮已完成 Resources 当前 AI-PM Project Knowledge / Cognition / Project Goal 的读取接口映射。仍需核验：
- Goal-chat 消息提交后 execution 查询/恢复、轮询/订阅和迟到事件处理机制；
- Product Overview 可用的 Product profile、Product Task、Human Attention、WorkPackage 与 feed 字段及一致性语义；
- Review approval 详情读面与决策写回端点的实际角色约束；
- Resources 文档列表/搜索/详情的完整 DTO 字段、分页边界、revision freshness 与 Git root/index degraded 错误矩阵；
- 新 KB / PC / ProjC clean rewrite 与现有 AI-PM Project Knowledge/Cognition 的后续迁移/共存边界，须由中央架构决策，不由 React UI 自行裁决。

## 9. 设计候选修订要求（本次审计结论）

DEV-TASK-166 V0.1 必须修订：
1. 将“默认 120 秒 deadline”改为“仅显示服务端 deadline_at；NULL 不展示倒计时；waiting 的 since 单独呈现”。
2. 将 Goal-chat 即时流式 / 取消行为改为能力门控；本轮未在 Goal-chat router 发现 SSE/WebSocket 订阅端点，不显示未经证实的实时 token stream 或取消按钮。
3. 把 Product-owned Task、WorkPackage Product 锚纳入 Product Overview / Execution 关系模型。
4. Inbox 卡片必须呈现“可见但不可回复”、403、冲突、幂等提交与服务端回执状态。
5. 重新定义四个一级区域与常驻 AI Chat / Context 面板的关系；不冻结旧四栏像素尺寸。
6. 八类 Envelope 全部逐项映射；Artifact 不能遗漏。
7. Resources 以 Project Knowledge（documents/search/references/index-state）、Cognition（overview/knowledge）和 Project Goal 的已核实 GET 读面为准；隐藏 proposal/redline/veto/reindex、run-start 和 item-decision 写操作。

## 10. Source inventory

| Source | Blob |
|---|---|
| `pm_goal_chat.rs` | `5fb714c51b4a559aa7e5278d955b15c645934888` |
| `human_attention.rs` API | `e8ed3c82da8af95b9558df1ebc971eceec28abbe` |
| `human_attention.rs` application | `1f1139692c489f3399ff013ee3f2470f93d73f30` |
| `ai_interaction_envelope.rs` | `416ad8ab9b881b736000b014deb6b8bf6850dc90` |
| `pm_execution.rs` | `9362a362492341b16f87d8fe81d67431eea4bf60` |
| `pm_delivery.rs` | `d6da48f8b9d568f69ee945165c9e04f9a4625b9c` |
| `products.rs` | `8843abdf731c587807d7ed54aa0f20555ef05a33` |
| `task_products.rs` | `e618c72715a3ce3b7bdcc571e00e1da7463357ba` |
| `documents.rs` | `97ed3cf90d95e720069dcbfb1377b89fc3ea6796` |
| `pm_cognition.rs` | `5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d` |
| `routes.rs` | `203e93d58580f45d9a195cfa796fc9deab1bcf98` |
| old Vue `package.json` | `88015a8aa3b397adbdb0ee4442a93df9980337f2` |
| Product-centric IA V0.2 | `23bbce150cb7617e16231e6ca7d8d9883fb1bf9a` |
| Envelope decision DR-C1..C8 | `9bec50f7d08398912b9f2373757d9b639682063f` |

本文件是源码映射初稿；未完成 Resources provider、Goal-chat streaming、完整前端页面逐项映射与独立评审，不得标记本审计为全部完成。


## 10. Resources / Project Knowledge / Cognition / Project Goal

本节修正此前把新 `Idevance/congition` clean rewrite 的状态误当成当前 AI-PM Resources 能力的结论。React V1 的当前资源页面应以 `Idevance/ai-pm` main 中已存在的 Project-scoped 读取接口为准；新 KB / PC / ProjC 服务是独立架构演进方向，不得直接等同于当前 UI provider。

源码：
- `apps/pm-api/src/documents.rs` blob `97ed3cf90d95e720069dcbfb1377b89fc3ea6796`
- `apps/pm-api/src/pm_cognition.rs` blob `5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d`
- `apps/pm-api/src/routes.rs` blob `203e93d58580f45d9a195cfa796fc9deab1bcf98`

### 10.1 Project Knowledge（只读呈现子集）

已核实路由：
- `GET /v1/pm/documents?project_id=` — 文档列表及最新 revision。
- `GET /v1/pm/documents/{document_id}?project_id=` — 从 Git knowledge root 读取 Markdown 正文，并校验记录 revision hash。
- `GET /v1/pm/documents/search?project_id=&q=` — Markdown tree / section search。
- `GET /v1/pm/documents/{document_id}/references?project_id=` — 引用关系读取。
- `GET /v1/pm/documents/{document_id}/index-state?project_id=` — 索引状态读取。

所有读取按 Project scope 做成员/租户可见性检查。Search 必须从当前 Product context 解析一个有权访问的 Project；不得把裸 project_id 输入框作为普通用户的交互入口。

知识域同时存在 proposal / redline confirm / veto / reindex / reference-add 等写路由，但 Resources V1 是只读区域，不展示这些写操作。

### 10.2 Project Cognition（只读呈现子集）

已核实路由：
- `GET /v1/pm/projects/{project_id}/cognition` — runs（近序）、latest run items、knowledge_active / proposed 统计。
- `GET /v1/pm/projects/{project_id}/cognition/knowledge` — 已确认 Active 项目知识。

另有写路由：
- `POST /v1/pm/projects/{project_id}/cognition/runs` — 启动认知 Run。
- `POST /v1/pm/projects/{project_id}/cognition/items/{item_id}/decision` — 对单条认知做 confirm / reject / defer / investigate；正式决策要求交互式真人主体。

Resources 仅呈现 GET 读面，不显示 start-run 或 decision 控件。Run / item 状态按原字段呈现，不把认知条目与正式知识混为一体。

### 10.3 Project Goal

已核实：
- `GET /v1/pm/projects/{project_id}/goal` — 返回正式 Project Goal；未建立时明确返回 `missing: true`、`goal: null` 和 doc_key，不得臆测 Goal 内容。
- 路由注册位于 `apps/pm-api/src/routes.rs`，处理器位于 `apps/pm-api/src/documents.rs`。

### 10.4 与 KB / PC / ProjC clean rewrite 的边界

另行核查了：
- `Idevance/congition` README / AGENTS / workspace manifest；
- `pc-service`、`projc-service` crate manifest 与 service lib；
- `Idevance/pc-platform` README / INDEX。

这些新服务是独立认知权威的 clean rewrite；`pc-platform` 是平台共享能力目录，不是 Product PC 资源 API。当前 React V1 不应把 KB / PC / ProjC 三个名称直接画成已经上线的三个用户态 provider，也不应将新服务的未完成读契约替代当前 AI-PM 的 Project Knowledge / Cognition / Project Goal 读取能力。

**设计结论：** Resources 页面以 Project Knowledge 为主，Cognition 为独立只读分区，Project Goal 提供正式目标读取。写操作不出现在 Resources。Project scope 由 Product context 中用户可访问的 Project 集合驱动；资源详情显示 revision、来源、references 和索引状态。成功空集、Git root/index unavailable、stale index、forbidden 必须区分。

