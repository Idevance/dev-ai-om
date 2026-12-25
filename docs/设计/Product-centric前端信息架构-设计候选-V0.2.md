# Product-centric 前端信息架构设计候选 V0.2

- 日期：2026-12-24
- 更新：2026-12-24 V0.2 —— 按 [DEV-REVIEW-144 独立评审报告](../开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)（PASS WITH CONDITIONS）§9 修订条件完成 MINOR-1/2/3 整改（变更摘要见 §0）；同日按报告 §11 定向复核（NEEDS REVISION）修法落地 MINOR-1 单句微整改（变更摘要见 §0 第 4 条）；状态不变
- 状态：**已接受（Owner 2026-12-25「go」，[DEV-决策-020](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-1）——Product-centric 前端 IA 设计基线；设计接受 ≠ 实现授权**
- 任务：[DEV-TASK-139](../开发/任务/DEV-TASK-139-Product-centric前端信息架构与人机协作入口设计.md)
- 治理 Issue：[dev-ai-om#50](https://github.com/Idevance/dev-ai-om/issues/50)
- 适用实现仓库：`Idevance/ai-pm-frontend`、`Idevance/ai-pm`
- 本候选不构成实现授权、API 冻结或协议变更。

## 0. V0.1 → V0.2 变更摘要

本版仅按独立评审 [DEV-REVIEW-144](../开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)（PASS WITH CONDITIONS，2026-12-24）§9 的三项修订条件做文档精度修订；不改任何设计结论、能力缺口登记、§13 Owner 方向输入的实质内容或实现授权边界。[V0.1 原文件](Product-centric前端信息架构-设计候选-V0.1.md)保留不动，作为历史版本。

1. **MINOR-1（§11）**：对 DEV-TASK-140 的状态引用已陈旧（评审期间该任务被并发推进）——按其当前 main 实态改写：已有多轮源码审计与 V0.1–V0.7 多轮定向独立评审（V0.7 结论 NEEDS REVISION，0 Critical / 2 Major / 1 Minor / 2 Observation）；当前候选 V0.8（V0.7 整改轮）已交付、定向独立评审待执行；Owner 接受尚未发生。引用改指当前最新候选 V0.8。依据：报告 §4 MINOR-1。
2. **MINOR-2（§6）**：「Product-scoped Goal-chat」行补充后端 provenance 披露——`OwnerScope::Product` 后端能力位于未合入 master 的 goal-chat 分支栈（ai-pm 本地 HEAD `7aa72993` / `feat/goal-chat-alpha-*`），非 master 现状，避免读者据「现状核验」误以为后端 master 已具备该 API。依据：报告 §4 MINOR-2。
3. **MINOR-3（§13.2 / §13.3-3）**：Team 全域基线引用处标注其版本状态（V1.2，Owner 方向已接受；目标架构基线；Team-scoped Project 可见性未实现）；§13.3-3 聚合队列范围谓词的并集口径明确为「目标态设计输入」——不得把 Team 全域基线当作现行授权来源，现行授权仅 IV-ACCESS-001（已批准生效）。依据：报告 §4 MINOR-3。
4. **MINOR-1（§11，2026-12-24 定向复核微整改）**：[DEV-REVIEW-144 §11 定向复核](../开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)（NEEDS REVISION，复核基线 main `286bee1a`）认定上文第 1 条整改中「V0.8 已交付、定向独立评审待执行」的进度句已被 DEV-TASK-140 并发推进超越；本次微整改按复核修法将 §11 进度句刷新为落笔时核实的 main 实态（V0.8/V0.9 均已定向独立评审、结论 NEEDS REVISION，V0.10 文档整改待执行），保留时间钉与「最新状态以其任务文档为准」委托句，其余不动。

按报告 §9：本整改完成后无需整轮重审，做定向复验即可。报告 NOTE-1（`ProductOverviewView.vue` 钉值仅 `@digua/http`→`@idevance/http` import 级漂移）不属修订条件，V0.2 不刷新 §10 基线；该钉值的论断经评审核验不受漂移影响。

## 1. 设计结论摘要

前端应从 Project-centric 迁移到 **Product-centric**：用户先选择 Product，再围绕该 Product 的目标协作、人工介入、执行观察和资源查看。

这不是从 Project 改名为 Product。**WorkPackage 属于 Product**，承载 Product-level outcome、交付责任、结果标准与证据；一个 WorkPackage 可以组织来自多个 Project 的 Tasks。**Project 仍是 Task 的执行上下文**，WorkPackage 关联不改变 Task 的 `project_id`。现有 Task 创建契约要求 `project_id`，现有 Product Task 读面使用 `task_product` 显式关联；该关联与 WorkPackage ownership / WorkPackage–Task primary assignment 不是同一关系。其长期权威语义由 DEV-TASK-140 进行独立审计和修订设计。

Product 主工作区的四个一级区域：

1. **Goal-chat** — 人与 LLM 围绕 Product 目标和工作进行讨论、分析与决策。
2. **Harness Inbox** — 汇总执行中需要人提供信息、作出决定或确认的事项。
3. **Execution** — 查看 Product 关联的全部 Task，并区分 Task、Run、Agent、Delivery、Review 等执行事实。
4. **Resources** — 查看 Product 可用的 KB、PC、ProjC 资源及状态。

Product 的成员、关联 Project、Repository、SSH Keys 等管理能力保留，但不再与四个协作区域混为一体；放在 Product Settings / 管理入口。

## 2. 现状核验（前端 main 当前源码）

### 2.1 已存在的 Product 一级入口，但 Product 工作区尚未形成

- `src/router/navigation.ts` 的 Global group 已有 `/products`，与 `/projects` 同级；Product list 页面已实现。
- `/products/:productId` 已有 Product Overview；ProductTabs 当前可用页签为 Overview、Members、Projects、Repositories、SSH Keys。
- ProductTabs 中 Requirements / Planning、Knowledge、Activity 明确是 planned disabled tabs。
- Product Overview 展示 Product profile、成员、关联 Project 和 Product Feed Activity；它还不是以四个人机协作区域为中心的 Product 工作台。
- Project switcher 仍然是现有工程导航的重要上下文；产品选择后尚无覆盖四区域的 Product-scoped 工作导航。

### 2.2 Goal-chat 已支持 Product OwnerScope，但列表交互仍偏工程实现

- `src/views/goalchat/GoalChatListView.vue` 使用 Project/Product 两种 OwnerScope。
- 当前列表要求选择 scope kind 并手工输入 scope ID；进入页面时默认取当前 Project。
- Goal-chat 全局入口仍在 administration navigation group，而不是 Product 工作区。
- Goal-chat 的独立领域模型、Subject、Output、完成/取消与 Candidate Handoff 边界保持不变；本候选只调整入口和默认上下文。

### 2.3 Execution 当前是 Project-scoped

- `src/views/project/execution/ExecutionCenterView.vue` 通过当前 Project 加载人工处理队列、Task Runs 和项目执行事件。
- 前端接口 `getHumanAttentionQueue(projectId)` 对应 `GET /v1/pm/projects/{project_id}/waiting`。
- Run list 可按 `project_id` 查询；执行事件、execution overview 及 Agent roster 也都是 Project-scoped。
- 页面明确区分 Task 状态、Run 状态、Agent，并保留 waiting reason 的五值语义；这些状态区分必须延续到 Product 页面。

### 2.4 Product Task 读面已存在，但语义不是“关联 Project 的所有 Task”

- 前端 `listProductTasks(productId)` 对应 `GET /v1/pm/products/{product_id}/tasks`。
- 后端查询基于活跃 `delivery.task_product` 关联，返回 Task 与 Project ID、状态、优先级、依赖计数等字段。
- 因此它表达的是**显式关联到 Product 的 Task 集合**，不是自动把该 Product 关联的每个 Project 中所有 Task 都纳入。
- 当前 Task 创建接口要求 `project_id`；Task 保留 Project execution context。Product–Task `task_product` 是现有显式关联，不代表 WorkPackage 的 Product ownership，也不替代 Task 的 Project context。
- Product Execution 应以 Product Task 关联集合为准，并按 Project 分组；不能用“关联 Project × 项目全部 Task”自行推导 Product 任务集合。

### 2.5 Harness Inbox 的数据基础存在，但目前 Project-scoped

- 当前等待/人工介入队列包含 waiting、pending interactions、pending approvals。
- Interaction 有专门的回复端点，回复会触发 continuation command。
- 目前队列读取入口是 `/projects/{project_id}/waiting`，没有在已核验前端客户端中发现 Product-wide 队列读取方法。
- Harness Inbox 应成为独立的人类工作入口，但 Product-wide 聚合读取与对应授权需要后端契约支撑；不能仅在前端枚举项目后拼接多个队列并声称完整、原子或实时。
- DEV-TASK-138 的 Harness 盘点、MCP 注册检测和安装引导是机器准备/运维面，不是执行中人工介入队列。

## 3. 建议的信息架构

### 3.1 全局层

- **Products**：主入口，列出当前用户有权访问的 Product。
- **Projects**：保留独立全局入口，用于跨 Product 的 Project 发现和工程管理；不再作为 Product 全局工作的必经入口。
- Personal / Notifications / Administration 等既有全局功能按现有壳规则保留。
- 选定 Product 后进入持久 Product context；切换 Product 应明确更新当前上下文，不应依赖用户复制/输入 Product ID。

### 3.2 Product 层

建议 Product context 下的主导航：

| 区域 | 核心问题 | 页面职责 |
|---|---|---|
| Goal-chat | 我们要做什么、为什么、如何理解问题？ | Product OwnerScope 的 Goal-chat 列表与自然语言新建入口 |
| Harness Inbox | 哪些事情需要我现在处理？ | 汇总 waiting / interactions / approvals，并可跳回原 Task / Run 上下文 |
| Execution | Product 下所有关联 Task 执行到哪里？ | Product Task 总览、状态分布、Project 分组、Task/Run 详情下钻 |
| Resources | Product 当前有哪些可用资源？ | KB / PC / ProjC 资源目录、可用状态、来源与关联信息 |

Product Overview 可以作为进入 Product 的默认落地页，简洁展示四区域的待处理数/状态摘要和 Product 基本信息；不应成为第五套独立业务工作流。

### 3.3 Product Settings / 管理

将当前 Product 资产与管理页归为次级设置入口：

- Members
- Associated Projects
- Repositories
- SSH Keys
- Lifecycle

现有页面和深链保留；是否把它们改为 Settings 子导航，属于 UI 迁移设计，不改变既有后端生命周期和权限。

### 3.4 Project 角色

- Project 是 Task 的当前工程归属和执行上下文；WorkPackage 不属于 Project，而属于 Product。一个 WorkPackage 可以跨多个 Project 组织 Tasks。
- 在 Product Execution 中，Project 是分组、筛选和下钻维度。
- 用户可从 Task 进入所属 Project；从 Product 的关联 Project 列表进入 Project 页面。
- 只有显式 Product–Project association 的 Project 才能作为该 Product 的关联 Project 展示。
- Product context 中访问关联 Project 资源必须遵循 IV-ACCESS-001；Product membership + 有效关联为充分授权，不叠加独立 Project membership/ACL。未关联 Project 不可由 Product membership 推导访问。

## 4. 四区域交互约束

### 4.1 Goal-chat

- 从 Product context 启动时默认使用 `owner_scope={kind: product, id: currentProductId}`。
- 不再要求用户手工选择 Scope Kind 或填写 ID。
- 若用户从 Project 页面明确发起 Project-scoped Goal-chat，仍可使用 Project OwnerScope；上下文必须显式可见，不能静默变更既有 Goal-chat 的 OwnerScope。
- Goal-chat 仍独立管理自己的 Conversation/Goal/Subject/Output 领域；完成后只有用户明确选择成果并确认交接才提交 Candidate Intake。
- CUT、正式 Task 生命周期由 AI-PM 管理；Goal-chat 不创建或确认 CUT。

### 4.2 Harness Inbox

- 以“需要人处理”为排序核心，而不是以 Runner 设备/安装状态为核心。
- 至少区分：需要补充信息、需要决策、需要审批、外部依赖、无可用执行器，以及具体交互/审批事项。
- 每项必须显示来源 Task、Project、Run（若存在）、等待原因、创建/等待时间和截止时间（若契约提供）。
- 只有存在有效响应契约的事项才展示操作控件；回复后显示服务端结果和 continuation 状态，不乐观伪报“已恢复”。
- 当前 Project queue 可作为数据语义参考，但 Product-wide queue endpoint/aggregation 是待审计缺口。

### 4.3 Execution

- 默认展示 Product 显式关联的 Task 集合（`task_product` active links），并按 Project 分组；可过滤 Project、Task status、priority、Run status。
- Task status 与 Run status 分开呈现；Agent、Delivery、Review、人工验收不能合并成单一状态。
- Task 无 Run、多个 Run/attempt、旧 Revision 上的活跃 Run 等边界继续按现有执行设计表达。
- 列表总数、分页、排序、筛选应来自可验证的后端读契约；不得仅加载固定前 100/200 项后声称“全部任务”。
- Task 详情仍通过现有 Task/Run 路由下钻；跨 Product 或无关联 Project 不得混入。

### 4.4 Resources

- 资源首页先回答“有什么、从哪里来、是否可用、谁有权查看”。
- KB、PC、ProjC 分区展示；每项区分 Available、Not configured、Unavailable、No access、Loading/Error 等可验证状态。
- 资源摘要应能标识权威服务和版本/来源；资源正文仍由各自服务权威提供。
- 不把 pc-catalog library 等同于 PC Service；不把协议 Draft 等同于已部署可读 API；不把 ProjC 设计候选等同于 ProjC 服务已可用。
- 在 provider read contract 和真实读取能力未核实前，Resources 页面只能展示已证实的资源类型/状态，不得填充虚构列表或 mock 数据。

## 5. 关键领域关系（当前已知）

```
Product
 ├─ WorkPackages (Product-owned outcome aggregates)
 │   ├─ outcome / criteria / evidence / delivery owner
 │   └─ Primary Tasks (may span Projects)
 │       ├─ Task A (project_id = Frontend Project)
 │       ├─ Task B (project_id = User Service Project)
 │       └─ Task C (project_id = Token Service Project)
 ├─ Product Members
 ├─ Product–Project Associations
 ├─ Product–Task links (existing task_product; semantics under reconciliation)
 ├─ Goal-chat (OwnerScope = Product)
 ├─ Harness Inbox (Product-wide aggregation; contract gap)
 ├─ Execution (Product work, grouped by execution Project)
 └─ Resources (KB / PC / ProjC; provider-read capability audit required)

Project
 └─ Tasks (Task execution context; task.project_id)
     └─ Runs / Interactions / Waiting / Approvals
```

此图区分 Owner 已确认的目标领域关系与现有实现关系；WorkPackage Product scope 的持久化/API 修订及 `task_product` 的最终定位由 DEV-TASK-140 审计。它不声称当前系统已实现跨 Project WorkPackage.

## 5.1 WorkPackage / Task 的 Product-level 领域边界（Owner 已确认；实现待修订）

- WorkPackage belongs to Product；不能继续把 WorkPackage 的归属主体描述为 Project。
- 一个 WorkPackage 可包含来自多个 Project 的 Tasks；密码修改场景可由 Frontend、User Service、Token Service 三个 Project 的 Tasks 共同交付。
- Task 仍有自己的 `project_id`，Project 是执行上下文；WorkPackage–Task 关系不得迁移或重写 Task 的 Project 归属。
- WorkPackage outcome、delivery owner、revision、outcome criteria、evidence 和派生状态属于 Product-level aggregate；Project 只用于 Task 分组、筛选和执行下钻。
- 当前已批准的 DEV-PLAN-002 V1.1 与已合并 DEV-TASK-075 实现仍是历史 Project-scoped 物理形态。不得在前端设计中暗示这些表/API 已经 Product-scoped，也不得直接将 `project_id` 字段做概念替换。
- 当前 `task_product`、WorkPackage–Task primary assignment 和 Product–Project association 是三种不同关系。Product Execution 的规范任务集合及兼容读取策略尚待 DEV-TASK-140 结论；不得直接把所有关联 Project 的 Tasks 纳入。

## 6. 能力缺口登记（初步）

| 能力 | 当前证据 | 设计结论 |
|---|---|---|
| Product 选择/详情 | 已有 /products、Product Overview、ProductTabs | 可作为 Product context 起点；需增加协作导航 |
| Product-scoped Goal-chat | API OwnerScope 支持 Product——**后端 provenance（MINOR-2 披露）**：该后端能力位于未合入 master 的 goal-chat 分支栈（ai-pm 本地 HEAD `7aa72993` / 分支栈 `feat/goal-chat-alpha-*`，`apps/pm-api/src/pm_goal_chat.rs` 中 `OwnerScope::Product`），`origin/master@277ff0b1` 全树尚无 `/v1/pm/goal-chats` 后端代码；master 合入前属「已实现未合入默认分支」。前端侧已成立：frontend main `src/api/goalchat.ts`（blob `b8f3fdb0`）与 `GoalChatListView.vue` 均支持 Product scope。当前 UI 仍手工输入 scope | 前端上下文接线/交互改造；分支栈合入与一致性由 HCI-01 / DEV-TASK-126 治理 |
| Product Task 清单 | `GET /products/{id}/tasks`，按 active task_product 查询 | 可作为 Product Execution 的 Task 集合基础；需核对分页/权限/完整性 |
| Product-wide Run/Execution | 当前 Run/overview/events 接口按 Project | 缺 Product 聚合读模型/或经审查认可的等价查询 |
| Product-wide Human Attention | 当前 waiting queue 按 Project | 缺 Product 聚合队列及统一响应上下文 |
| KB / PC / ProjC inventory | 需对照 DEV-TASK-122 与各服务当前精确状态重新审计 | 不可提前设计成已接通的资源浏览器 |
| Product member 读取 Product Task | 前端注释称 Product Member；后端当前查询注释/谓词称 Team member | 权限谓词与 UI 预期需专项对账，不能由前端自行处理 |
| Product–Project 访问 | IV-ACCESS-001 已批准；DEV-TASK-126 负责 Goal-chat 路径一致性 | UI 入口遵循 Product context；不新增 Project ACL 门槛 |

## 7. 状态与证据展示原则

- “未配置”“无权限”“尚未实现”“空集合”“请求失败”必须是不同状态。
- 数据缺失不能解释成零任务或零资源。
- Product 级聚合要显示数据覆盖范围、分页/截断和最后更新时间（若 API 提供）。
- 对于跨 Project 的聚合数据，明确标识所属 Project，保留原始对象 ID 的内部路由能力，但不要求用户理解内部 ID。
- Harness Inbox 的待办数量不等同于 Task blocked 数量；同一 Task 可有多个需要处理项。

## 8. Figma 交付建议

只在现有 Figma 文件中新增/补充 Product-centric 页面，不新建文件，不改动已交付的 Goal-chat 画板：

1. Product context / Product overview（四区域摘要）。
2. Goal-chat entry（Product Scope 默认值与列表入口；复用现有 Goal-chat 设计，不重画聊天工作台）。
3. Harness Inbox（空态、待处理列表、详情/响应状态、权限/失败状态）。
4. Product Execution（全局摘要、Project 分组、Task 行、Run 状态、筛选/分页、截断提示）。
5. Resources（KB/PC/ProjC 分类、资源状态、空态、不可用/无权限状态）。
6. Product Settings 入口（Members / Projects / Repositories / SSH Keys / Lifecycle 的归组表达）。

所有 Figma 页面应以现有 API/协议能力矩阵为依据；缺失能力用设计注释标识“依赖后端契约”，不可通过视觉稿暗示已实现。

## 9. Owner decisions still required

> 裁决注记（2026-12-25，DEV-决策-020）：本节 ②③ 已按推荐项确认（D20-2/D20-3）；① 已确认并落地为 DEV-TASK-141（D20-4）；④ 维持开放，待 DEV-TASK-140 Owner 接受后另行裁决（D20-5）。下文原始问题文本保留作历史。

1. **Product Task 的规范集合**：Owner 已确认 WorkPackage 属于 Product，且可跨 Project 组织 Tasks。仍需 DEV-TASK-140 审计后确定 Product Execution 的规范集合如何同时处理 Product-owned WorkPackages、WorkPackage primary Tasks、现有 `task_product` 显式关联和历史/administrative Tasks；不能把它们混为同一关系。
2. **Product-wide aggregation**：是否接受为 Harness Inbox 和 Execution 建立 Product-scoped read model/API 的独立后续任务，而不是由前端逐 Project 拉取并合并？本候选推荐服务端聚合，以保证权限、分页和一致性。Owner 方向输入（§13，2026-12-24）将全局聚合入口定位为两大核心参与方式的前提，进一步强化本推荐；本决策仍待正式确认。
3. **Product 首页**：是否接受 Product Overview 作为默认首页，四区域作为主导航；现有 Members/Projects/Repositories/SSH Keys/Lifecycle 下沉为 Settings/管理入口？
4. **Resources 初期范围**：是否先做 KB/PC/ProjC 的只读资源清单与状态，不在 Alpha 加入资源写入/治理操作？

## 10. Source baseline (exact file blobs)

### Frontend `Idevance/ai-pm-frontend` (main)

- `src/router/navigation.ts` — blob `eb1f4fdda6758a512998cf529699df7919291596`：Global group 同级 Products/Projects；Product context 导航尚未建立；Goal-chat 在 Administration。
- `src/router/index.ts` — blob `89be21955b833ccb0124ab6a0ef468b13f34a5b1`：/products/:productId 与成员/项目/仓库/SSH Keys 路由；旧路径转发。
- `src/views/products/ProductTabs.vue` — blob `30eeab497a945290364a13cfb621887539c11d97`：5 个已实现页签 + 3 个 planned 页签。
- `src/views/products/ProductOverviewView.vue` — blob `d59fbfc91d096b178212c917637104a0cbe2cab1`：Product overview / associations / feed。
- `src/views/goalchat/GoalChatListView.vue` — blob `bc86b0c6842929129b879c31434356387c22ba4b`：OwnerScope 手工选择/输入，默认 Project。
- `src/views/project/execution/ExecutionCenterView.vue` — blob `f8b8b1814c0004f93429bb85880bceb085980a5f`：Project-scoped queue/runs/events。
- `src/views/project/tasks/overview/TasksOverviewView.vue` — blob `1bdc73533cc700da751b25a8365a5d1a72b1ad58`：Task overview 基于 Project filter。
- `src/api/products.ts` — blob `6fc826416f6c292df15bf66f019493b2ee2b00ef`：Product Task list endpoint adapter。
- `src/api/execution-plans.ts` — blob `70b547a13ca5388b7e71433798269f84e99288d5`：Run/waiting/overview/events adapters 均为 Project-scoped。
- `src/api/pm.ts` — blob `a73ca57210b5a0e1c3703a4bc1ae9a63135e6d27`：Task create 要求 `project_id`，listTasks 可选 project_id。

### Backend `Idevance/ai-pm`

- `apps/pm-api/src/products.rs` — blob `e753e621533439f924fd00594b0cca0cf7f0323d`：Product Task 路由。
- `crates/pm-application/src/product.rs` — blob `a52a749c68914810737f39af366c625cf2eab757`：ProductTaskRow 查询 active `task_product` links；当前函数注释和 predicate 标示 Team human member。
- `apps/pm-api/src/pm_execution.rs` — blob `107152b3d249f06875881165867e7a67ce7718e5`：waiting / overview / run-events endpoints 使用 Project ID。
- `crates/pm-application/src/execution_read.rs` — blob `a929d605e872b042646d4f9333603431a80b984e`：HumanAttentionQueue 当前按 Project 查询 waiting / interactions / approvals。

## 11. WorkPackage domain clarification and dependency

本候选受 Owner 2026-12-24 明确确认的 WorkPackage Product ownership 原则约束。跨 Project WorkPackage 的持久化、权限、API 与兼容策略由 [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md) 独立设计。其进度（本候选 V0.2 于 2026-12-24 定向复核微整改时核实的 main 实态）：已有多轮源码审计（候选 §13 记录精确源钉，ai-pm 默认分支基线重查 `277ff0b1`）与 V0.1–V0.9 多轮定向独立评审——V0.7 评审结论 **NEEDS REVISION**（0 Critical / 2 Major / 1 Minor / 2 Observation；[评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md)）；V0.8（V0.7 整改轮，文档提交 `32ab3604`）已交付并经定向独立评审，结论 **NEEDS REVISION**（0 Critical / 2 Major / 1 Minor / 2 Observation；[评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.8.md)）；其当前候选 [V0.9](Product-owned-WorkPackage领域与持久化修订候选-V0.9.md)（V0.8 整改轮）已交付并经定向独立评审，结论 **NEEDS REVISION**（0 Critical / 1 Major / 1 Minor / 2 Observation；[评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.9.md)）；V0.10 文档整改待执行；**Owner 接受尚未发生**。DEV-TASK-139 所依赖的「待 DEV-TASK-140 结论」等待逻辑（§5.1 / §9-1）不变；DEV-TASK-140 的最新状态以其任务文档为准。DEV-TASK-139 不修改 DEV-PLAN-002、ai-pm API 或数据库，也不授权 WorkPackage 实现。

## 12. Review requirements

独立评审必须检查：

- Product Task 语义是否与 `task_product`、`task.project_id`、Product–Project association 准确区分；
- IV-ACCESS-001 是否被正确表达，Product membership 与 Team membership 是否混淆；
- Product-wide queue/Run 聚合是否被误称为现有能力；
- Goal-chat 与 CUT/Task 权威边界是否完整保留；
- Resources 是否将 catalog、service、provider read API、运行时可用性错误等同；
- Figma 范围是否只补充 Product-centric 页面，不修改现有 Goal-chat 画板；
- Owner 方向输入（§13，2026-12-24）与候选结论的一致性：全局可见性是否被正确表达为现行授权模型的 UI 推论而非新增 ACL；两大参与方式是否对应一级区域；聚合能力是否如实登记为后端读契约缺口而非现有能力。

## 13. Owner 方向输入（2026-12-24，会话记录）

本节登记 Owner 于 2026-12-24 会话中给出的产品方向输入。状态：**方向输入，已登记；尚未形成独立正式决策记录（DEV-决策），不改变本候选 DRAFT 状态**。独立评审（[DEV-REVIEW-144](../开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-评审-请求.md)；原编号 DEV-REVIEW-139，因撞号改号，处置见其评审请求）应对照本节检查候选结论（见 §12）；若 Owner 后续以正式决策确认本输入，应以 DEV-决策登记并被本节引用。

### 13.1 输入要点（Owner，2026-12-24 会话）

1. **用户不需要在前端区分 Project**：只要用户对 Project 拥有权限（直接授予，或经 Product 关联获得），相关内容就应出现在前端全局视图/聚合入口中，而不要求用户先进入某个 Project 上下文。
2. **用户在本系统中最重要的两个参与方式**：
   - **Goal-chat**——与 LLM 围绕 Product 目标的协作；
   - **协助 Harness 处理 Task 中断**——即执行期 `interaction.required` 人工介入的响应。

### 13.2 与现有权威基线的一致性核对（登记时核验）

- 「权限驱动全局可见性」与已批准访问基线同向，不是新授权模型：[IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（dev-ai-om AGENTS.md §1.5）规定 Product membership + 有效关联 = 充分授权、禁止额外 Project ACL 检查，为**现行授权**；[Team 全域基线](Idevance-AI-知识-与-访问-基线-V1.md)（**版本状态标注（MINOR-3）：V1.2，Owner 方向已接受；目标架构基线——Team-scoped Project 可见性未实现**）描述的是目标方向（活跃 Team 成员跨所属 Product/Project 协作），**不是现行强制授权规则**。第 13.1-1 条是现行授权模型（IV-ACCESS-001）在 UI 层的推论；对 Team 全域基线仅为「与 Owner 方向同向」。
- 「协助 Harness 处理中断」的写入链已实现且对全局入口零改造：Harness 经 `pm_report_interaction` 上报（[IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md) Draft，工具清单 B 组）；人类经 `POST /v1/pm/interactions/{interaction_id}/responses` 回复（ai-pm `apps/pm-api/src/pm_interactions.rs`，blob `0d4e7ac2b405b45e01f83997b822398db9bdf312`）——该端点仅做交互所属 Project 的可见性门 + 人类主体门，不要求调用方先处于任何 Project UI 上下文；介入链领域服务见 `crates/pm-application/src/interaction.rs`（blob `baec99495d5b52a94489a5103b3117cd6618b1bb`，与 DEV-TASK-027 审计钉值一致）。
- 两个参与方式与本候选 §1 四区的前两区（Goal-chat、Harness Inbox）一一对应；区域次序与本输入一致。

### 13.3 设计含义（强化候选结论，不改数据归属）

1. **Project 维度降级**：Project 从「用户必须选择的容器」降级为聚合卡片上的筛选器与下钻链接（与 §7「不要求用户理解内部 ID」、§8 Product Execution 分组一致）。
2. **聚合读面是唯一硬缺口**：全局 Inbox 需要新的可见性枚举与跨 Project 聚合读端点——现读面全部按 Project 收口（`GET /v1/pm/projects/{project_id}/waiting`、`/v1/pm/projects/{project_id}/delivery` 等，blob 见 §10 backend 组）；回复动作走既有 REST，无需改造。这强化 §9 决策 2（服务端聚合）的必要性。
3. **聚合队列范围谓词需在后续读契约设计中明确**：直接 Project 授权 ∪ IV-ACCESS-001 Product 关联 ∪ Team 全域基线的并集口径是**目标态设计输入（MINOR-3 标注）**，不是现行授权——Team 全域基线（V1.2，Owner 方向已接受；目标架构基线，Team-scoped Project 可见性未实现）**不得被聚合队列范围谓词当作现行授权来源**；现行授权仅 [IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（已批准生效）。实际范围谓词以后续读契约审计核验时的现行授权为准，且不得引入额外 Project ACL 门。
   - **增注（2026-12-25，[DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) MINOR-2 移交订正）**：本条注记中「Team-scoped Project 可见性未实现」为陈述性陈旧（已经 DEV-REVIEW-145 确认）——现行 `project_visibility_predicate` 已含 TrustedHuman owning-Team 支（TEAM-COLLAB 迁移 0063 经 PR #55 / 提交 `44bd2be6` 于 2026-12-13 合入 ai-pm master）；本条设计约束本体（并集口径是目标态输入、不得当现行授权来源、不得引入额外 Project ACL）不变；详见 [DEV-决策-020 增注](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)。
4. **deadline 显性化**：人工介入默认 120s 超时（`AI_PM_HUMAN_INTERVENTION_TIMEOUT_SECS`，持久化后不重算、不顺延；超时 sweep 位于 ai-pm worker，`apps/ai-pm-worker/src/main.rs` blob `fc679dd80336b28590115113f4d51bd91df02c7b`）。全局入口的产品价值取决于用户能否在窗口期内看到介入：deadline 与超时/重试状态必须是 Harness Inbox 卡片的一级元素（并入 §8 第 3 项 Figma 约束）。

### 13.4 边界

- 本节不改变本候选 DRAFT 状态，不授权任何前端/后端实现、API 冻结或协议变更。
- 数据归属边界不变（§5.1）：执行事实（Run/Interaction/交付评审）仍属 Project；WorkPackage 交付责任属 Product。
- 本节引用 blob 钉自 ai-pm 本地检出 HEAD `7aa72993`（2026-12-24；`interaction.rs` blob 与 DEV-TASK-027 审计钉值一致）。
