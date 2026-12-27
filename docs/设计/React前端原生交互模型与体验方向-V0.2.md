# React 前端原生交互模型与体验方向 V0.2

- 日期：2026-12-26（2026-12-27 同步 Owner AI Chat Scope 澄清）
- 状态：**PAUSED（[DEV-决策-031](../开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27：React 前端线暂停，ai-pm-frontend 回归唯一主线前端）**/ 原 DESIGN CANDIDATE · OWNER 授权下的主设计方向 · 待独立 UX 评审与 Owner 验收（评审随暂停令冻结；恢复须 Owner 明确决定）
- 任务：DEV-TASK-166
- Owner 澄清来源：[Issue #55 评论（2026-12-27 AI Chat Scope）](https://github.com/Idevance/dev-ai-om/issues/55#issuecomment-8106362634)
- 目标仓库：[Idevance/frontend](https://github.com/Idevance/frontend)
- 取代：[交互设计候选 V0.1](React前端交互设计候选-V0.1.md) 与 [核心页面线框 V0.1](React前端核心页面线框-V0.1.md) 的旧 Shell / 页面布局建议；V0.1 的源码事实审计与安全边界继续有效。
- 正式 IA 决策：[DEV-决策-020](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)
- 后端能力审计：[API Capability Map](../../result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md)

> 本设计从用户任务与 AI-PM 领域模型重新出发，不以旧 Vue 页面、组件、导航布局或固定列宽为原型。它重做的是 React 的工作体验，不擅自重开已经正式接受的产品 IA、安全规则或领域权威。

## 1. 核心设计决定

**React 采用“意图驱动的 Product 工作台”，并置于 Owner 已确认的 V1 四区 Shell 中。**

用户进入系统不是为了管理页面，而是为了两类主要工作：
1. 与 LLM 团队围绕 Product 目标讨论、澄清、形成可复用成果；
2. 在 Harness 执行被中断时及时响应，解除阻塞或完成必要的人类决策。

其他能力围绕这两类工作提供可追溯的观察和材料支持。

### 明确决定

- 不复制 Vue 版的 Shell、页面排列、组件或交互细节。
- 保留 V1 Shell 的持久独立 AI Chat 入口；不得将其删除或改为可选入口。**AI Chat 不是 Goal-chat Discussion**：两者是不同的入口与会话体验，不得互相伪装、合并或迁移。AI Chat 会话 Scope 遵循 Owner 2026-12-27 确认的规则（见 §3.1）。Goal-chat 保持独立领域与既有交互规则（Subject Workspace、Domain Context / 正式领域对象、Output、讨论记录等，见 §5），其 Product / Project OwnerScope 语义不变。
- 不将 Agent / LLM Team 作为用户需要管理的对象。用户面对统一的 Goal-chat 团队体验。
- 不把 Subject、OwnerScope、Project ID、Execution ID 等内部概念变成用户必须填写的表单。
- 不建立通用命令中心、通用 Agent 控制台或全局知识库，除非真实产品能力与后续决策明确需要。
- 不为了展示“AI 正在工作”而制造未经服务端/运行时确认的流式状态。
- 产品 IA 保持 DEV-决策-020 已接受的四区：Goal-chat、Harness Inbox、Execution、Resources；Product Overview 为默认入口；管理能力归 Settings。
- Product 是 Product 工作区的默认上下文。Project 不作为 Product 工作的必选步骤；但进入 V1 Project-bound AI Chat 时，必须先选择一个有权访问的 Project。不得自动选择第一个 Project，也不得创建无 OwnerScope 的会话。

## 2. 用户心智模型

用户只需理解四件事：

| 用户问题 | 产品提供的概念 | 用户不需要理解 |
|---|---|---|
| 我现在要和团队讨论什么？ | Goal-chat | LLM Agent 编排、OwnerScope |
| 现在有什么事情需要我处理？ | Harness Inbox | interaction.required 事件协议、审批队列内部实现 |
| 系统正在执行什么、结果如何？ | Execution | Task/Run/Worker 的内部状态机实现 |
| 有哪些可引用的资料和认知？ | Resources | Provider、索引引擎、知识服务部署拓扑 |

Product 是默认上下文。用户可以在有权限的 Product 之间切换；Project 仅在来源、归属或筛选确有帮助时出现。

## 3. 全局结构：V1 四区 Shell + 意图驱动的主画布

### V1 Shell 区域结构

```text
┌────────────────────────────────────────────────────────────────────────────┐
│ TopBar: Idevance / Product selector / Account                              │
├──────────┬───────────────────────┬──────────────────────┬───────────────────┤
│ Navigation│ Main Area            │ AI Chat (independent)│ Context Panel     │
│           │ Product pages /      │ Scope = Product or   │ Context           │
│ Overview  │ Product Goal-chat /  │ independent Project  │ Sources           │
│ Goal-chat │ Inbox / Execution /  │ (mutually exclusive) │ Results           │
│ Inbox     │ Resources / Settings │ Scope selector first │ Actions           │
│ Execution │                       │                      │ History Drawer    │
│ Resources │                       │                      │                   │
└──────────┴───────────────────────┴──────────────────────┴───────────────────┘
```

Shell 区域不是产品 IA 导航项。以下桌面页面示意仅描述 Main Area 内部内容。

### 3.1 AI Chat Scope 与 Shell 区域映射（Owner 2026-12-27 澄清）

V1 Shell 第三区是持久、独立的 AI Chat 入口。**AI Chat 不是 Goal-chat Discussion**；AI Chat 会话与 Goal-chat 会话分属不同入口，不得互相伪装、合并、转移或迁移。

每个 AI Chat 会话在创建时确定唯一 Scope，且永久不可变。Scope 二选一、互斥：

| AI Chat Scope | 可选范围 | 会话能力边界 |
|---|---|---|
| Product | 当前用户可访问的 Product | 可讨论该 Product 及其下属全部 Project；讨论某个 Project 不改变会话 Scope，也不把会话变成该 Project 的会话 |
| Independent Project | 仅限与任何 Product 均无关联（Product-free）的 Project | 仅限于所选独立 Project；有 Product 关联的 Project 不得作为独立 Project Scope 提供给用户选择 |

交互规则：
- Scope 在创建会话时确定，之后不可变；切换当前 Scope 选择只影响新建会话或历史恢复的目标，不得重新指派或迁移既有会话。
- Scope 选择器必须分组呈现 Product 与符合条件的独立 Project，且不得列出有 Product 关联的 Project。
- 当前与历史会话必须可见标识其原始 Scope；从历史恢复的会话继续使用原始 Scope 与上下文。
- AI Chat 会话的领域归属与后端读面不在本次 UX 同步授权范围内；相关契约确认前，UI 不得虚构已接通的会话能力。

Goal-chat 不受本澄清影响：其 HCI-01 Conversation + Subject Workspace（Overview / Domain Context / Outputs）、正式领域对象引用、Output 保留/采纳与讨论记录等既有交互规则不变（§5）。Goal-chat 自身的 `Product` / `Project` OwnerScope 是 Goal-chat 领域契约的一部分，按服务端校验执行；本节的 AI Chat Scope 规则不改变、不取代 Goal-chat OwnerScope。

### 桌面布局

```text
┌──────────────────────────────────────────────────────────────────────┐
│ Idevance   Product: [当前 Product ▾]              Search*   Account  │
├──────────┬───────────────────────────────────────────────────────────┤
│          │                                                           │
│ Overview │                    主工作画布                             │
│          │                                                           │
│ Goal-chat│  当前区域的完整内容；详情使用独立 URL                       │
│          │  不预留固定宽度给 Chat / Context / Inspector                │
│ Inbox    │                                                           │
│          │                                                           │
│ Execution│                                                           │
│          │                                                           │
│ Resources│                                                           │
│          │                                                           │
│ Settings │                                                           │
└──────────┴───────────────────────────────────────────────────────────┘
```

- 左侧是轻量 Product 区域导航；当前区域突出显示。
- 主画布根据用户任务自适应，不强制三栏/四栏。
- 详情、来源、上下文、证据使用页内展开、抽屉或独立路由；仅在确实需要对照时才并排。
- AI Chat 是 V1 Shell 的持久、独立入口，承载 Product / 独立 Project 两种互斥 Scope 的 AI Chat 会话（§3.1）；未选 Scope 时先显示 Scope 选择器，不创建无 Scope 的会话。AI Chat 不是 Goal-chat Discussion，不承载 Goal-chat 会话。
- Context Panel 是 V1 Shell 的持久区域，恰好包含 Context、Sources、Results、Actions 四个主要标签；History 使用 Drawer，不是第五个标签。它对应 AI Chat 当前 Scope 的会话。Product Goal-chat 的 Subject Workspace 是其内部区域，不替代全局 Context Panel。
- 顶部 Product 切换器只列出当前用户可访问 Product；无有效上下文时先完成 Product 选择。
- 全局 Search 标记为候选，只有后端存在可用的统一搜索读面后才启用。

### 响应式

- 桌面：保留 V1 四区语义；1440px 为参考基准，宽度可随视口调整，不把固定像素值当作所有尺寸的强制值。
- 1280px：压缩留白；1024px：允许折叠 Context Panel 并扩大 AI Chat；不得水平溢出。
- 平板/手机：Navigation、Context Panel、AI Chat 和 Goal-chat Subject Workspace 可按需折叠为抽屉、Tab 或独立页面，但必须保留各自身份、原始 Scope 和上下文；不得把不同 Scope（AI Chat 的 Product / 独立 Project）或不同入口（AI Chat / Goal-chat）的会话混成一个单列时间线。Focus Mode 可临时扩大 Main Area，退出后恢复四区布局，且不丢失 Scope 选择、Conversation、Context 或未保存工作。

## 4. Product Overview：行动摘要，不是指标仪表盘

首页只回答：
1. 哪些事情需要我处理？
2. 我上次和团队讨论到哪里？
3. 当前 Product 有哪些正在进行的工作？
4. 我如何继续？

推荐顺序：
1. **Needs your attention**：真实 Human Attention 项目；是最重要的首屏区域。
2. **Continue Goal-chat**：最近讨论/明确的继续入口；不把所有 Subject 展开成复杂管理树。
3. **Active work**：Product 范围内有权读取的 Task / WorkPackage 摘要；Task 与 Run 状态分开。
4. **Recent outcomes**：有来源的已完成结果或交付。
5. **Resources availability**：只呈现当前可用性和资源入口，不将缺失 Provider 伪装为已连接。

不做大屏 KPI、无业务意义的统计卡片、虚构趋势图或 Agent 数量看板。首页每一块都必须能回答“这帮助用户做什么决定/继续什么工作”。

## 5. Goal-chat：主协作工作空间

> 本节为 Goal-chat 既有交互规则。2026-12-27 Owner AI Chat Scope 澄清不改变本节任何内容：Goal-chat 与 AI Chat 是分离入口，Goal-chat 的 Subject Workspace、Domain Context / 正式领域对象、Output、讨论记录等规则原样保留。

### 5.1 主画布

```text
┌──────────────────────────────────────────────────────────────────────┐
│ Goal-chat  ·  Product context                       [Complete] [⋯]  │
├──────────────────────────────────────────────────────────────────────┤
│ Subject / 当前讨论标题                         [切换讨论 ▾] [Fork]  │
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│                         讨论时间线                                   │
│                                                                      │
│  User message                                                        │
│                                                                      │
│  Team response                                                      │
│  - 结论 / 分歧 / 依据 / 不确定性                                     │
│  - 结构化结果（Recommendation / Proposal / Question / ...）          │
│                                                                      │
│  已保留的 Discussion Output（如有）                                  │
│                                                                      │
├──────────────────────────────────────────────────────────────────────┤
│ 用自然语言继续讨论…                                                  │
│                                                        [Send]        │
└──────────────────────────────────────────────────────────────────────┘
```

- 对话是主要交互方式；自然语言优先，不要求用户选择 Agent、填写复杂表单或预先定义完整 Goal。
- 用户只看到统一团队回复。角色分歧、专业依据和不确定性由团队回复组织呈现；不让用户管理多个 Agent。
- Subject 是讨论分支/上下文边界；用户通过自然语言表达切换或派生意图，必要时提供轻量树形 Subject 导航，不把内部 ID 暴露给用户。ParentSubject 表达待解决的问题/决策主题；ChildSubject 表达一种独立解决手段或候选方案方向，不是子任务。当前处于 Child 时，Conversation 导航区域只显示可点击的直接 ParentSubject 入口，不重复显示当前 Child 标题；多层派生时 Parent 入口必须指向直接父 Subject。
- Subject fork 的历史可见边界必须准确；不能把 fork 后的消息混入源 Subject。创建新 Subject 必须经用户确认；创建成功后询问是否立即切换，不得自动切换。多个 Subject 共用 MainConversation，不建立独立 Conversation 或 Branch 实体。
- Goal 由 LLM 整理为候选，用户明确确认后才成为 Confirmed。
- Discussion Output 只在用户明确保留后持久化；它不是每条消息副本，也不是正式 CUT、Task 或已批准决策。
- Subject 确认后，Goal-chat 内部采用已接受 HCI-01 交互规范的 Conversation + Subject Workspace 双区域：桌面端以 Conversation 为主画布、Subject Workspace 为辅助并列区域，含 Overview、Domain Context、Outputs 三个 Tab，并与当前 Subject 同步。Subject 导航采用轻量树/弹出导航，不强制占据第三个固定栏。初始空讨论阶段只显示 Conversation；不把 Workspace 固定扩展成全应用常驻侧栏。
- 已保留 Output 在当前 Subject Workspace 的 Outputs Tab 中呈现，不另造独立知识库导航；跨 Subject / Goal-chat 的发现、读取和引用遵守现有可见性规则。
- Goal-chat Completed 后才进入候选材料 handoff；Cancelled 不触发正式交接；选择 Output 不等于确认 CUT。

#### 5.1.1 Subject Workspace 与 Goal Header

- Goal-chat 初始状态只显示 Conversation，不要求用户填写 Goal / Subject / Project 表单。
- 第一个 Subject 经用户确认后，显示简洁 Goal Header 和 Subject Workspace。点击 Goal Header 返回 Root Subject 的 Goal 主讨论上下文。
- Subject Workspace 包含 Overview（工作认知摘要）、Domain Context（正式领域对象引用）和 Outputs（当前 Subject 可用的已保留成果）。
- 切换 Subject 时，Conversation 历史、输入上下文和 Workspace 三者同步切换；查看 Output / Domain Object 详情不改变当前 Subject。
- Workspace 只显示当前 Subject 自身形成的 Outputs，以及通过授权流程明确提供给当前 Subject 的 Outputs；不得因为同属一个 Goal-chat 自动共享。桌面端可在 Conversation 旁并列显示；窄屏改为独立 Tab/抽屉/页面，始终保持当前 Subject 一致。

### 5.2 结构化响应

八类 Response Envelope 在同一对话时间线中呈现为语义明确的响应块，而不是八种互不相干的页面：
- informational：团队说明；
- recommendation：建议及利弊；
- proposal：候选方案及影响；
- question：等待用户补充的问题；
- decision：决策内容与来源；不得将模型生成的文字伪装为 Owner 决策；
- artifact：可打开的成果、版本与来源；
- action-request：动作、影响、权限和人类确认要求；
- execution-result：执行事实、状态和证据。

Envelope 是展示契约，不是命令/权限。未知或无效 payload fail-closed，降级普通文本；未知写操作不显示。

### 5.3 运行状态

- 用户消息与 Execution 接受结果分开表达。
- 提交成功由服务端确认；乐观 UI 只能标记“正在发送”，不能提前说“已开始执行”。
- 仅在实际传输契约支持时展示 token streaming / tool progress；不以动画代替事实。
- 一条用户消息对应一个 Execution；同一 Subject 内多个 Execution 的消息关联与顺序清楚。
- 用户切换 Subject 不改变已开始 Execution 的源上下文。
- Generation 的取消与 Goal-chat 生命周期 complete/cancel 不混淆。
- 刷新后以服务端/运行时可恢复状态为准；不可恢复时标为状态未知，不伪造“仍在运行”。

## 6. Harness Inbox：优先级明确的人工工作队列

Inbox 是用户第二个核心入口。它只回答“为什么需要我、我能做什么、提交后发生了什么”。

### 列表
- 默认聚焦需要当前用户处理的事项；不做普通通知瀑布流。
- 每项显示原因、来源、所需动作、服务端状态和真实期限（如有）。
- Needs info / needs decision / needs approval / external dependency / no executor / waiting 等原因以可理解语言展示。
- deadline_at 存在时展示截止时间；对适用的默认人工介入规则，按服务端权威期限展示。没有 deadline 的审批项不显示倒计时；waiting since 不等于 deadline。
- 卡片可见与当前用户有权回复/审批是两件事；无权时可查看的项目清楚标识“当前账号不可处理”，不能提供假操作。
- 列表刷新不能覆盖尚未提交的用户输入。

### 详情与动作
- 详情显示请求全文、必要上下文、来源 Task/Run/Project、历史和权限状态。
- 回复 / 补充信息优先采用自然语言；结构化字段只在真实协议要求时出现。
- 审批是明确的人类决策动作，显示影响和不可逆性；不把 AI 建议当作默认选项。
- 提交时使用幂等语义；服务端确认前显示 submitting，收到 403 / 409 / 5xx 分别解释。
- 并发冲突后保留草稿，重新加载权威状态；不自动重放可能产生副作用的请求。
- 不设计批量批准/拒绝；除非未来明确证明批量语义与授权边界安全。

## 7. Execution：只读观察与追溯

Execution 不是第二个项目管理系统，也不是控制 Agent 的后台。

- 列表展示有权读取的 Product Task / WorkPackage 关联；Project 作为来源信息或筛选器。
- 详情以 Task 为入口，Run 是 Task 下的独立执行实例。
- 分开展示 Task state、Run state、Agent 状态、waiting、delivery、review、acceptance；不合并为一个“总状态”。
- Timeline 只聚合同一权威读面可保证一致性的事件；不同 Project 的事件流不拼成虚假的全局事务时间线。
- Logs、Artifacts、Commits、Collaboration 和 authorization 作为按需展开的证据，而非默认全部展开。
- 重试、取消、继续等控件只有在服务端契约和授权明确存在时才显示；请求已发出不等于状态已改变。
- 目标是让用户看懂执行结果、阻塞点与证据，不要求用户操作 Agent 内部细节。

## 8. Resources：产品目标与当前可用能力分离

正式产品决策 DEV-决策-020 D20-3 的目标范围为 KB / PC / ProjC 只读资源目录和状态；当前 AI-PM main 可核实的后端读面则是 Project Knowledge、Cognition 和 Project Goal。二者不完全一致。

本设计采用两层表达：
1. **产品信息架构层**：保留 Resources 区域及 KB / PC / ProjC 作为正式目标资源概念，不自行修改 Owner 决策。
2. **当前能力层**：只呈现已经接通并经服务端验证的资源；Project Knowledge / Cognition 可作为当前可用的项目知识能力展示，但必须明确其与正式 KB / PC / ProjC 资源定义的映射尚待中央架构确认。未核实或未接通的资源显示 Status not verified / Not connected / Not available，并说明状态依据，不伪造数据。

Resources 初期保持只读。禁止在此区域提供知识提案、红线确认、veto、索引重建、Cognition run-start 或 item decision 等写操作。搜索只在 Project 上下文与真实读取端点明确时开放。

## 9. 核心跨区旅程

### A. 从目标讨论到可追溯执行
1. 用户在 Product Overview 进入 Goal-chat，自然语言开始讨论。
2. 团队澄清问题、整理 Goal 候选；用户决定是否确认。
4. 团队提出 Recommendation / Proposal / Artifact 等；用户明确选择需要保留的 Discussion Output。
5. 用户确认 Goal-chat 完成后，按规则选择候选材料交接。
6. AI-PM 建立正式 CUT 草案；用户在权威 CUT 工作流中逐项审查。
7. 后续 Task / Run 出现后，用户从来源链接进入 Execution 查看事实和证据。
8. 返回 Goal-chat 时保留原 Subject 与 Output 来源，不把 CUT/Task 状态镜像成聊天状态。

### B. Harness 中断 → 人类响应
1. 用户从 Overview 或 Inbox 看到需要自己处理的事项。
2. 打开详情，理解原因、上下文、期限与当前权限。
3. 以自然语言回复或执行有权的人类决策。
4. 等待服务端确认；冲突/无权/失败时保留输入并解释。
5. 返回 Execution 查看被解除的阻塞及后续 Run 状态。

### C. 从执行结果查看资源
1. 用户从 Task / Run 结果打开引用的 Artifact / Resource。
2. Resources 显示其来源、Product/Project 归属、版本和可用性。
3. 无权或未接通时如实说明，不泄露资源存在性。

## 10. 页面状态与文案规则

所有区域统一区分：
- Loading：正在读取；
- Empty：服务端成功返回空；
- Unavailable：服务或资源不可用；
- Not connected：目标资源/provider 尚未接通；
- Degraded：部分能力可用并说明缺口；
- Stale：数据可能过期；
- Submitting：动作正在提交；
- Accepted：服务端已接受请求；
- Running：权威运行时确认执行中；
- Completed / Failed / Cancelled：权威终态；
- Forbidden：当前用户不可访问或不可执行；
- Conflict：服务端状态已变化；
- Unknown：无法确定真实状态。

不使用一个绿色“成功”状态覆盖请求接受、执行完成和人工审批完成三种不同事实。

## 11. 视觉方向

视觉方向由 React 独立建立，不复刻旧 Vue 页面或组件：
- 安静、清晰、内容优先；减少重卡片、仪表盘装饰和重复边框。
- 主要层级靠排版、留白和明确的内容分组建立；颜色只承担状态语义。
- 对话与长文本阅读优先；结构化响应在时间线中保持一致节奏。
- Inbox 需要明确的紧急度与行动状态，但不使用未经服务端支持的假倒计时。
- Execution 以证据层级、状态差异和可追溯性为主，不做复杂运营大屏。
- 支持浅色/深色、键盘操作、屏幕阅读器、减少动态效果和中英文术语一致性。
- 可评估既有设计系统的 tokens / 原则，但不继承 Vue 组件的结构和限制；是否复用具体 token 由设计系统审计和架构任务给出证据。

## 12. 仍需联合确认的事项

1. DEV-TASK-165 的 React 架构能否自然支持 Subject / Execution 生命周期、多个并发 Execution、状态恢复与结构化响应渲染。
2. DEV-决策-020 D20-3 的 KB / PC / ProjC 目标资源与当前 Project Knowledge / Cognition 后端能力如何映射；由中央架构给出事实与决策，交互设计不擅自等同。
3. 当前 Human Attention API 的 deadline_at、默认人工介入超时与 approval / waiting 类型的映射必须逐项对照当前后端源码。
4. 当前 Product-owned Task / WorkPackage 能力与 Execution 页面数据来源需与最新实现基线复核。
5. Design System V1.0 的 tokens、组件规则与 React 独立视觉方向的继承范围需独立评估。
6. 独立 UX reviewer 对主要旅程、认知负担、可访问性和状态诚实性进行评审。
7. AI Chat 会话的领域归属与后端读面（Goal-chat 领域之外还是复用既有能力）需由后端/架构给出事实；未确认前 UI 按契约缺口诚实呈现，不虚构会话能力。

## 13. 授权与边界

本设计在 Owner 2026-12-26 授权下属于交互设计工作。它不授权修改 Idevance/frontend 源码、依赖、配置、API、协议、后端或 Vue 生产入口；不创建实现分支/PR，不部署，不改变既有正式决策。独立评审与 Owner 验收完成后，仍须另行获得实现授权。

## 14. 本轮设计决策记录

- **D166-RD-01**：不复制旧 Vue 的页面和 Shell；React 使用轻导航 + 单一主画布。
- **D166-RD-02**：不采用常驻 AI Chat 侧栏；Goal-chat 是独立完整工作空间。（**已被取代**：OD-03=A 与 Owner 2026-12-27 澄清确认 V1 Shell 保留持久独立 AI Chat 入口；Goal-chat 仍是独立完整工作空间，与 AI Chat 分离，见 §3.1。）
- **D166-RD-03**：用户面向自然语言和产品任务，不面向 Agent 管理、内部 ID 或复杂表单。
- **D166-RD-04**：保持已接受 Product-centric 四区 IA 与 Product Overview 默认入口。
- **D166-RD-05**：Resources 正式目标和当前后端能力分层呈现；不自行改写 D20-3。
- **D166-RD-06**：Human Attention 的期限按服务端真实 deadline 展示；区分 intervention、approval、waiting。
- **D166-RD-07**：Execution 以只读追溯为主，不建设第二套任务管理或 Agent 控制台。
- **D166-RD-08**：不建立常驻上下文面板、全局 Agent 控制台或无真实读面的通用搜索。（**部分已被取代**：常驻上下文面板由 OD-03=A 确认的 V1 Context Panel 保留；全局 Agent 控制台与无真实读面的通用搜索禁令仍有效。）
- **D166-RD-09**（2026-12-27 Owner 澄清同步）：V1 Shell 保留持久独立 AI Chat 入口；AI Chat 不是 Goal-chat Discussion；每个 AI Chat 会话的 Scope 为 Product 或独立 Project，二者互斥且创建后永久不可变；有 Product 关联的 Project 不得作为独立 Project Scope 供选择；Product-bound 会话可讨论所属 Product 及其下属 Project 而不改变 Scope；历史会话永久保留原始 Scope，切换当前选择不重新指派或迁移既有会话；当前与历史会话必须可见标识原始 Scope。Goal-chat 既有交互规则不变。


## 15. 导航、深链接与恢复

- Product 是全局工作上下文；跨 Product 切换必须明确反馈，并清理不属于新 Product 的局部选择/筛选状态。
- Product Overview、Goal-chat Subject、Inbox item、Task / Run detail、Resource detail 均应有稳定可寻址路由；是否可直达仍以服务端授权为准。
- URL 只放恢复页面所需的稳定标识符和视图定位，不放 access token、凭据或授权秘密。
- 深链接打开先恢复身份与 Product 上下文；不可访问时采用不泄露资源存在性的错误状态。
- 从 Inbox / Goal-chat 打开的 Task、Run、Artifact 或 Resource，提供明确的返回来源路径。
- 浏览器后退/前进应恢复合理的区域、详情和筛选状态；刷新后以服务端数据为准，不把过期本地缓存显示为权威状态。
- AI Chat 从历史恢复会话时，恢复其创建时的原始 Scope 与上下文并可见标识；当前 Scope 选择不得重写历史会话的归属。
- 用户无需在 URL、表单或输入框中编辑 OwnerScope、Project ID、Task ID 等内部身份字段。

## 16. 可访问性与多语言

- 所有导航、Subject tree、列表项、菜单、详情展开和受保护确认均可键盘访问；焦点顺序跟随视觉和任务顺序。
- 打开 Dialog / Drawer 后将焦点移入；关闭后返回触发控件；避免焦点丢失。
- 新消息、执行状态和服务端确认通过适当的 ARIA live 区域播报；不要逐 token 播报，也不要把滚动时间线变成持续噪声。
- 状态不能只靠颜色表达；同时使用明确文本、图标/语义和可访问名称。
- 支持系统减少动态效果设置；重要状态变化不依赖动画完成。
- 中英文界面术语保持一致；内部协议枚举映射为用户语言，不直接把原始 reason_class 或错误码作为主文案。
- 浅色/深色主题下保持对比度、焦点可见性、长文本可读性和图表/状态区分。

## 17. 核心验收门

V0.2 进入 Owner 验收前，必须满足：
1. 独立 UX 评审对主导航、Overview、Goal-chat、Inbox、Execution、Resources 给出 PASS 或 PASS WITH CONDITIONS；BLOCKER / MAJOR 关闭。
2. 与 DEV-TASK-165 的 Shell、Router、AI Interaction Runtime 和状态恢复设计完成联合一致性审查。
3. HCI-01 Goal-chat UI V1.0 的 Conversation / Subject Workspace / Goal Header / Subject fork 与 Output 语义逐项对齐。
4. D20-3 Resources 目标与当前 Project Knowledge / Cognition 后端读面映射得到中央架构澄清；未澄清时必须保留 Status not verified / Mapping pending 状态。
5. Human Attention deadline 规则与 D20-6 及真实 DTO 一致；任何缺失的服务端 deadline 不得由客户端伪造。
6. 所有交互只显示真实可用的操作；未实现、无权、失败、冲突、状态未知均有明确表达。
7. AI Chat Scope 规则（Product / 独立 Project 互斥且不可变、Scope 选择器排除有 Product 关联的 Project、历史会话保留原始 Scope、未连接状态诚实呈现）在主要旅程、线框与状态矩阵中逐项覆盖。



## 18. 页面线框与交互状态

- [核心页面线框与交互说明 V0.2](React前端核心页面线框与交互说明-V0.2.md) 是本版本配套的页面级信息结构与响应式行为说明。
- [交互状态矩阵 V0.1](../../result/DEV-TASK-166/INTERACTION-STATE-MATRIX-V0.1.md) 是页面状态、失败路径、权限和服务端确认点的配套规格。
- 两份文档与本文共同构成当前交互候选；它们仍待独立 UX 评审和 Owner 验收。
