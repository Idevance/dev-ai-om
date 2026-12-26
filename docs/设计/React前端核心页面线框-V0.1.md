# React 前端核心页面线框 V0.1

- 日期：2026-12-26
- 状态：**SUPERSEDED FOR LAYOUT / 历史线框，不作为当前 React 页面结构基线**
- 任务：DEV-TASK-166
- 依赖：[交互设计候选 V0.1](React前端交互设计候选-V0.1.md)、[API Capability Map V0.1](../../result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md)
- 目标仓库：[Idevance/frontend](https://github.com/Idevance/frontend)

 > 本文已由 [React 前端原生交互模型与体验方向 V0.2](React前端原生交互模型与体验方向-V0.2.md) 取代。保留作第一轮信息结构审计记录，不要求实现其中的三栏/常驻 Chat 结构。\n\n> 这是信息层级和交互关系线框，不是视觉稿或像素规格。页面只表达已核实的能力；未核实能力以明确的 unavailable / not connected 状态呈现。

## 1. 全局 Shell

```text
┌──────────────────────────────────────────────────────────────────────────┐
│ Idevance   Product: [当前 Product ▾]                Search*   User ▾      │
├───────────────┬───────────────────────────────────────────┬──────────────┤
│ Product       │ 当前工作区标题 / 面包屑 / 范围说明         │ AI Chat      │
│ Overview      ├───────────────────────────────────────────┤ (可折叠/展开) │
│ Goal-chat     │                                           │              │
│ Harness Inbox │               主内容区                    │ Goal-chat    │
│ Execution     │                                           │ Subject      │
│ Resources     │                                           │ 上下文/引用  │
│               │                                           │              │
│ Settings      │                                           │              │
└───────────────┴───────────────────────────────────────────┴──────────────┘
```

- 左侧是 Product 一级导航；AI Chat 是跨工作区协作面板/模式，不是第五个一级导航。
- AI Chat 面板仅在架构任务确认 Goal-chat identity / subject continuity 后启用；若暂时没有可靠持续会话上下文，显示明确的“打开 Goal-chat”入口，不伪造另一套会话。
- Context / Sources / Results / Actions 与 History 属于 Goal-chat 辅助视图，不是所有页面永久占据固定列。
- 窄屏：左导航变为抽屉/底部导航；AI Chat 与详情面板变为独立页面或 Sheet；主内容优先。

## 2. Product Overview

```text
┌─────────────────────────────────────────────────────────────────────┐
│ Product Name                                      [Product Settings] │
│ Description · Lifecycle · Product identity                           │
├─────────────────────────────────────────────────────────────────────┤
│ NEEDS YOUR ATTENTION                                                  │
│ [Needs info] Subject A · Project X · deadline only if supplied        │
│ [Approval]   Review B · Project Y · visible / reply permission state  │
│ [Waiting]    Task C · since timestamp (not a deadline)                │
├───────────────────────────────────┬─────────────────────────────────┤
│ CONTINUE COLLABORATION             │ ACTIVE WORK                     │
│ Recent Goal-chat Subjects          │ Product-owned Tasks             │
│ [Open Goal-chat]                   │ Task · state · Project · Run    │
├───────────────────────────────────┴─────────────────────────────────┤
│ RECENT OUTCOMES / DELIVERIES                                          │
│ Verified result rows; empty/unavailable distinguished                 │
├─────────────────────────────────────────────────────────────────────┤
│ KNOWLEDGE STATUS                                                      │
│ Project knowledge · Cognition · Git knowledge source                  │
└─────────────────────────────────────────────────────────────────────┘
```

数据规则：
- Human Attention 从 Product 级聚合端点读取；只呈现真实返回的事项。
- 不生成统一 120 秒倒计时；只有真实 deadline_at 才显示 deadline。waiting since 单独标注。
- Active Work 以 Product-owned Task 读面为主，不枚举 Projects 后在客户端合并成假全量。
- Overview 任何一块加载失败，保留其他成功块并标记 degraded；接口错误不能显示为空。

## 3. Goal-chat

```text
┌──────────────────────┬───────────────────────────────────┬───────────┐
│ SUBJECTS             │ Conversation                      │ CONTEXT   │
│ Search / New*        │ Subject title · Product scope     │ Goal      │
│                      │                                   │ Domain    │
│ Subject A            │ User message                      │ Objects   │
│ Subject B            │ Assistant response                 │ Sources   │
│                      │ [Envelope renderer]                │ Outputs   │
│                      │ [Execution reference/status]      │ Actions   │
│                      ├───────────────────────────────────┤           │
│                      │ Message composer                  │           │
│                      │ [Attach*]                 [Send]  │           │
└──────────────────────┴───────────────────────────────────┴───────────┘
```

- Subject 列表、消息历史使用真实 Goal-chat REST 领域；OwnerScope 由当前 Product 派生。
- New / Attach / streaming / cancel 仅在真实端点与运行时契约确认后启用；当前线框中的带星号入口不是已确认能力。
- 消息发送后区分 composing → submitting → accepted / failed；提交返回的 execution 引用可用于下钻。
- 八类 Envelope 采用不同 Renderer；未知或不合法 Envelope 降级普通文本，绝不创建猜测的卡片或动作。
- 上下文栏只显示有权读取且确实关联的 Goal、Domain Object activation、Outputs 和引用。

## 4. Harness Inbox

```text
┌─────────────────────────────────────────────────────────────────────┐
│ Harness Inbox       [Open] [All] [Handled]     [Project filter ▾]    │
├──────────────────────────────────┬──────────────────────────────────┤
│ ATTENTION QUEUE                  │ DETAIL                           │
│                                  │ Reason / request                 │
│ Needs info · Subject A           │ Source Product / Project         │
│ deadline: server timestamp       │ Full context / history           │
│                                  │                                  │
│ Approval · Review B              │ Permission: visible / actionable │
│ no deadline supplied             │ Role gate / server state         │
│                                  │                                  │
│ Waiting · Task C                 │ [Allowed response controls only]  │
│ since: timestamp                 │ [Submit]                          │
└──────────────────────────────────┴──────────────────────────────────┘
```

- 列表使用 Product Human Attention 聚合投影；不创造第二套 Inbox 状态机。
- 每项分别表达 visible、actionable、submitting、accepted、conflict、forbidden 等事实。
- needs_approval 的权限门可能导致 403；卡片可见不意味着可回复。
- 回复复用既有 interaction response 端点和幂等键；只有服务端回执成功后才标记处理成功。
- 不支持批量审批；deadline 缺失不显示倒计时或“即将超时”排序。

## 5. Execution

```text
┌─────────────────────────────────────────────────────────────────────┐
│ Execution     [Status ▾] [Project ▾] [Search]                         │
├─────────────────────────────────────────────────────────────────────┤
│ TASK                         TASK STATE      PROJECT     LAST UPDATE  │
│ Work Package / Task A        authoritative   Project X   timestamp    │
│ Task B                       authoritative   Project Y   timestamp    │
├─────────────────────────────────────────────────────────────────────┤
│ Task detail: Task identity · Product / Project ownership             │
│ Tabs: Overview | Runs | Collaboration | Delivery | Outputs            │
│                                                                       │
│ Task state (separate)        Current Run state (separate)              │
│ Timeline (source-tagged)     Agent / authorization / commands         │
│ Delivery / Review facts      Artifacts / commits / evidence            │
└─────────────────────────────────────────────────────────────────────┘
```

- Product-owned Task 列表与 WorkPackage 关系使用 Product 级读面。
- Run、Agent、waiting、delivery、review 是不同事实，分别呈现。
- Project-scoped Run Events 不合并成 Product-wide 一致性时间线。
- 只有服务端提供的动作和授权才显示可执行控件；取消/重试必须有对应真实能力。

## 6. Resources（修订：当前代码能力）

```text
┌─────────────────────────────────────────────────────────────────────┐
│ Resources · Read-only                                                 │
├─────────────────────────────────────────────────────────────────────┤
│ PROJECT KNOWLEDGE                                                     │
│ [Project ▾]  Search documents                                         │
│ Document list · type · revision · updated_at                         │
│                                                                       │
│ Selected document                                                    │
│ Markdown content · revision / source · references                    │
├─────────────────────────────────────────────────────────────────────┤
│ COGNITION                                                             │
│ Recent cognition runs · run state · derived items                     │
│ Knowledge counts · proposed items                                     │
└─────────────────────────────────────────────────────────────────────┘
```

当前后端可核实的是：
- Project knowledge documents：列表、正文、搜索、references、index state。
- Project cognition：overview、runs、items 和逐项 decision；该域包含写操作，Resources 仅展示读取视图，不暴露 start-run / decision controls。
- 项目正式 Goal：读取接口。

重要更正：
- 当前 AI-PM main 的文档与路由说明显示，旧的独立 PC/KB/ProjC 服务化/检索设计已随旧领域退役删除；知识空间已收敛为 AI-PM 的 Project knowledge + cognition 读面。
- 因此不能在 React Resources 中继续把 KB / PC / ProjC 画成三个已连接的独立 provider。若 Owner 希望保留这三个概念名称，必须先由中央架构/协议基线明确它们当前的产品定义和提供方；本线框不自行复活旧架构。
- 文档写提案、红线确认、否决、重建索引等写操作不属于只读 Resources，不显示入口。
- Search 必须显式选择 Project 或由有效 Product 上下文解析到受支持的 Project；不得将 project_id 输入框暴露给普通用户。

## 7. 关键交互旅程

### A. Product → Goal-chat → Execution
1. 进入 Product Overview。
2. 打开当前 Product 下的 Goal-chat Subject。
3. 发送消息，显示 submitting，等待服务端 accepted。
4. 根据返回的 execution / task 引用进入 Execution。
5. Execution 显示 Task 与 Run 分离的权威状态。
6. 返回原 Subject，保持来源关系。

### B. Inbox → Human Gate
1. 打开真实 Human Attention item。
2. 显示来源、原因、deadline（如有）和当前用户权限状态。
3. 读取最新 item / 交互状态。
4. 仅在允许时显示响应控件。
5. 提交时带幂等键；冲突/403/失败保留用户输入并显示服务端结果。

### C. Execution → Resources
1. 从 Task / Run 的 evidence / artifact 引用打开资源。
2. Resources 展示其 Project scope、文档版本和来源引用。
3. 无权或资源缺失时采用不泄露存在性的错误状态。

## 8. 必须覆盖的页面状态

| 页面 | Loading | Empty | Unavailable | Degraded | Forbidden / Conflict |
|---|---|---|---|---|---|
| Overview | 分区骨架 | 服务端空集 | 分区不可用 | 成功分区保留 | 不泄露无权 Product |
| Goal-chat | Subject/Message 加载 | 无 Subject / 无消息 | API 不可用 | 历史可用但执行读取失败 | OwnerScope 授权拒绝 |
| Inbox | 列表/详情加载 | 无 attention items | 聚合源不可用 | 部分源缺失明确标识 | 403 / 409 分开 |
| Execution | Task/Run 加载 | 无 Product Task | 端点不可用 | Task 可用但 Run 子区失败 | scope 隐藏 / conflict |
| Resources | 文档/索引加载 | 成功空集 | Git root/index unavailable | 文档可读但索引 stale | 项目不可见 |

## 9. 待联合评审

1. DEV-TASK-165 的 React Shell、Router、AI Interaction Runtime 能否支持常驻 Chat 面板及 Subject continuity。
2. Goal-chat 具体创建/选择 Subject、Outputs 和 execution 状态刷新行为。
3. Resources 产品术语是否需要调整，以符合当前 Project knowledge / Cognition 代码事实。
4. 响应式断点、键盘操作、焦点管理、ARIA 语义和视觉密度。
5. Product Overview 多个后端读面之间的加载、刷新和 degraded 聚合策略。

