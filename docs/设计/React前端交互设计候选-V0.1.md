# React 前端产品交互设计候选 V0.1

- 日期：2026-12-26
- 状态：**SUPERSEDED FOR LAYOUT / 保留为第一轮领域与 API 审计记录；不得作为当前 Shell 或页面布局基线**
- 任务：[DEV-TASK-166](../开发/任务/DEV-TASK-166-React前端交互设计.md)
- 治理：[Issue #55](https://github.com/Idevance/dev-ai-om/issues/55)
- 产品 IA 基线：[Product-centric 前端信息架构 V0.2](Product-centric前端信息架构-设计候选-V0.2.md)，已由 DEV-决策-020 接受
- 并行架构任务：[DEV-TASK-165](../开发/任务/DEV-TASK-165-React前端架构与迁移设计.md)
- 适用仓库：[Idevance/frontend](https://github.com/Idevance/frontend)（React + TypeScript，当前为空仓库）

 > 本文已由 [React 前端原生交互模型与体验方向 V0.2](React前端原生交互模型与体验方向-V0.2.md) 取代其 Shell、页面布局和空间组织建议。本文中经源码核实的领域事实、API 能力与安全边界仍可引用；旧四列/常驻 Chat 布局不再是当前方案。\n\n> 本文是第一轮产品交互候选，用于把已接受的四区 IA 落到用户旅程和页面行为。它不是实现规范，不冻结组件/路由/状态库，不授权源码、API、协议或部署变更。

## 1. 设计目标

把 AI-PM 从“按项目找页面、按功能找工具”的操作方式，转成以 Product 为中心的协作工作区：

- 用户先进入 Product，先理解目标、当前进展和需要自己处理的事项。
- Goal-chat 是围绕 Product 目标开展讨论、分析、澄清和准备工作的主要入口。
- Harness Inbox 聚合真正需要人介入的事项；不是普通通知列表。
- Execution 用来观察 Task、Run、Agent、Delivery、Review 等执行事实，不制造第二套状态权威。
- Resources 提供当前后端实际存在的 Project knowledge / Cognition / Project Goal 只读视图；不将已退役的独立 PC / KB / ProjC 服务模型作为现行 provider。

设计优先级：**清楚知道当前上下文 → 知道系统真实状态 → 知道下一步可做什么 → 明白操作结果是否已被服务端确认。**

## 2. 不可变产品约束

1. Product Overview 是默认工作区入口。
2. 一级区域固定为 Goal-chat、Harness Inbox、Execution、Resources。
3. Project 是筛选、分组和下钻维度，不要求用户先选择 Project 才能开始工作。
4. Product Settings / 管理入口承载 Members、Projects、Repositories、SSH Keys、Lifecycle 等管理能力，不与四个协作区域混杂。
5. Resources 初期以当前 AI-PM 已有的 Project knowledge、Project Cognition 和 Project Goal 读取视图为准；不将已退役的独立 PC / KB / ProjC 服务模型作为当前 provider。
6. Goal-chat 使用自身独立领域模型；Product 上下文派生 OwnerScope，不提供手工输入/切换 OwnerScope 的控件。
7. 执行事实仍属于 Project；WorkPackage 的交付责任属于 Product。前端展示关联关系，不重新定义 Task、Run 或 WorkPackage 的归属。
8. Harness Inbox 的可见性与可执行性服从服务端授权。前端聚合只呈现服务端返回的范围，不推导额外 ACL。
9. deadline 只使用服务端真实返回的 deadline_at；NULL 时不展示倒计时。waiting 的 since/created_at 是等待起点，不是 deadline。客户端不得套用 120 秒默认值生成权威期限。
10. AI 可提出、解释、整理和准备候选；受保护动作的正式确认由有权人类完成。未知写操作默认拒绝。

## 3. 全局工作区框架（候选）

### 3.1 导航结构

Product-centric IA 与 Shell Layout 是两个不同维度：前者决定用户进入哪个产品工作区域，后者决定同一时刻哪些工作空间可见。桌面端候选结构：

- **全局顶栏**：产品/工作区身份、当前 Product 上下文、全局搜索入口（若能力已存在）、用户身份与账户菜单。
- **一级导航**：Product Overview、Goal-chat、Harness Inbox、Execution、Resources。
- **内容区**：随当前一级区域变化；详情可独立寻址。
- **上下文提示**：当前 Product 始终可见；当某条记录属于特定 Project 时，展示 Project 标签作为来源/筛选维度，而不是要求用户切换到 Project 工作区。

初次进入且尚无 Product 上下文时，先显示有权限访问的 Product 选择/发现页；选择后进入该 Product 的 Overview。已有有效 Product 上下文时，直接恢复该 Product 的 Overview。

旧 AI Collaboration Workspace DR-C8 的 Navigation / Main / AI Chat / Context Panel 四列，是旧 Shell 的空间布局决策；React 只继承“AI Chat 可持续参与工作”的交互原则。188/518/446/288 不作为本轮 React 固定尺寸，需结合新 IA、页面密度和响应式断点重新验证。

### 3.2 Product 上下文

- Product 是工作区上下文，不是每个请求都由用户手动填写的参数。
- 从 Product Overview 进入 Goal-chat 时，OwnerScope 从 Product 上下文派生。
- 从 Harness Inbox / Execution / Resources 进入详情时，沿用当前 Product 上下文，并显示实体自身的来源关系。
- 跨 Product 跳转必须有明确的上下文切换反馈，不能悄悄把当前 Product 改掉。
- 深链接只使用稳定标识符；刷新后恢复详情及其 Product 归属。不得把凭据、临时 token 或授权秘密放入 URL。

## 4. Product Overview（默认入口）

### 4.1 页面目标

进入 Product 后，用户在一个屏幕内回答四个问题：

1. 我现在在哪个 Product？
2. 当前目标/工作处于什么状态？
3. 有什么需要我现在处理？
4. 我可以从哪里继续工作？

### 4.2 页面分区候选

1. **Product Header**：名称、简短说明、状态；Project 数量或筛选入口仅在数据可信时展示。
2. **主要行动**：进入 Goal-chat / 继续最近一次讨论。避免在 Overview 中塞入多种互相竞争的 CTA。
3. **Needs your attention**：来自服务端 Human Attention 聚合读面的待处理项，展示类型、来源、截止时间、所需动作和当前处理状态。无数据时显示明确空态；接口不可用时显示“暂不可用”，不能伪装为空。
4. **Active work**：Product 关联的活动 Task / Execution 摘要，显示当前状态和所属 Project；点击进入详情。
5. **Recent outcomes**：近期已完成的结果/交付/评审入口；只展示后端真实可读取的数据。
6. **Resources status**：Project knowledge / Cognition 可用性摘要，只读，点击进入 Resources。

### 4.3 首屏排序

默认排序建议：Product Header → Needs your attention → 主要行动/最近 Goal-chat → Active work → Recent outcomes → Resources status。

理由：服务端提供的真实 deadline 应优先于一般活动摘要；没有 deadline 的事项按服务端排序与类型展示，不自行推算期限。Goal-chat 是核心参与方式，不能被统计卡片淹没。

## 5. Goal-chat

### 5.1 页面目标

让用户围绕当前 Product 的目标与 LLM 协作，同时始终知道当前讨论上下文、AI 正在做什么、哪些内容只是建议、哪些动作需要人工确认。

### 5.2 布局候选

- **会话导航区**：当前 Product 下可访问的 Goal-chat Subject / 讨论列表；显示标题、最近活动和状态。不得将旧 `ai_conversations` 直接当作 Goal-chat 的领域存储。
- **主对话区**：按时间呈现用户消息、Assistant 消息、结构化响应、工具调用进度和结果引用；仅在运行时真实支持时呈现流式增量。
- **上下文区（可折叠）**：当前 Product、Goal/Subject、关联 Task/Execution、引用的 Resources；仅显示有权读取且真实存在的关联。
- **输入区**：文本输入、发送/取消；附件能力未被真实支持时不显示可用上传控件。

### 5.3 消息与结构化响应

对话消息与结构化响应采用不同视觉层级：

- Informational：信息说明/回答正文，标记为信息内容，不暗示有待执行动作。
- Recommendation：建议卡片，明确标记为建议，不提供“已执行”语气。
- Proposal：候选方案卡片，展示依据、影响和待确认事项。
- Question：待回答问题，允许用户补充信息。
- Decision：显示决策记录及其来源；不能把模型生成的“Decision”文字当作 Owner 已批准。
- Artifact：可打开的产物引用，显示版本/来源/状态。
- Action Request：明确说明动作、影响范围、权限要求和确认人；受保护动作进入 Human Gate。
- Execution Result：显示后端执行结果、状态和证据入口；只有服务端确认后才能显示完成。

八类类型是现有 Response Envelope 的展示契约，不是前端命令类型系统。Artifact 是八类正式类型，必须有独立呈现。未知类型或无效 payload 按后端 fail-closed 语义降级为普通文本，不生成卡片并隐藏未知写操作。

### 5.4 流式与工具调用

- 消息提交后先显示“已提交/等待执行确认”。当前已核验的 Goal-chat REST Router 未发现独立 SSE/WebSocket 订阅端点，不承诺实时 token stream。仅在 DEV-TASK-165 核实真实传输能力后才设计增量呈现。GoalChat 级 complete/cancel 不等同于取消单次模型生成；未核实单次生成取消能力前不显示取消按钮。
- Tool Call 作为可展开的执行过程展示：工具名称、请求摘要、执行状态、结果摘要和错误；不默认暴露敏感参数。
- Tool Call 请求出现不代表工具已经执行；执行中、成功、失败、超时分别展示。消息提交返回 message + execution 引用；DEV-TASK-165 核实实际传输/轮询/恢复契约前，不承诺实时 token stream。
- 部分结果保留并标记“未完成/部分结果”，不能用最终成功样式。
- 页面切换后重新进入，应从服务端/运行时恢复真实状态；无法恢复时标记状态未知，不伪造持续运行。

### 5.5 Goal-chat 主流程

1. 用户从 Product Overview 点击“进入 Goal-chat / 继续讨论”。
2. 系统根据当前 Product 上下文定位或创建合适的 Goal-chat Subject；不要求用户手工填写 OwnerScope。
3. 用户发送目标、问题或补充信息。
4. 页面显示消息已提交状态；只有服务端接受后才显示已送达/已记录。
5. Assistant 响应按已核实的执行读取/刷新契约呈现；只有运行时确认提供流式订阅时才启用增量流。工具调用与结构化结果在同一时间线中呈现。
6. 如生成 Proposal / Action Request，用户查看内容、影响、来源和权限要求。
7. 若需要受保护确认，跳转或展开 Human Gate；确认/拒绝必须由服务端授权并返回结果。
8. 如产生 Task / Execution，展示可追溯引用；点击进入 Execution 详情。
9. 用户可从 Execution 详情返回原 Goal-chat Subject，保持 Product 上下文和来源关系。

## 6. Harness Inbox

### 6.1 页面目标

Inbox 是“现在需要人做什么”的工作队列，而不是所有事件、所有通知的堆积列表。

### 6.2 列表卡片必须回答

- **为什么找我**：需要澄清、确认、审批、审查或其他具体人工动作。
- **来自哪里**：Product、关联 Project、Goal-chat / Task / Execution 来源。
- **什么时候到期**：仅显示服务端提供的真实 `deadline_at`；NULL 时不展示倒计时。waiting 的 since/created_at 单独表示等待起点。
- **我能做什么**：当前用户可执行的动作及其权限状态。
- **处理结果**：待处理、已回复、已批准/拒绝、已超时、已撤销或服务端定义的其他状态。

### 6.3 页面布局候选

- 顶部摘要：待处理数量；即将到期/已超时仅在服务端明确提供对应 deadline 与状态语义时显示。
- 主列表：按服务端返回的顺序和真实类型展示；只有存在真实 deadline_at 时才可按截止时间辅助排序，不得推算紧急程度。
- 过滤：待处理、已处理、事项类型；只有后端提供明确 deadline 语义时才提供“即将到期”筛选。筛选不改变授权范围。
- 详情面板：完整上下文、请求内容、历史、权限说明和允许的动作。
- 高风险/受保护动作逐项确认；第一版不设计批量审批，以避免误操作与语义不清。

### 6.4 关键交互

- 打开事项时先重新读取/验证当前状态；过期或已被他人处理的事项进入只读终态说明。
- 回复/补充信息使用既有后端 REST 行为；审批门（如 `needs_approval`）必须原样披露。
- 提交后显示“正在提交”；只有服务端返回成功才更新为已处理。
- 发生并发冲突时显示最新服务端状态和冲突原因，保留用户输入以便复制/重试，但不得重复提交副作用。
- 仅在服务端明确标记终态/超时后禁用操作；deadline_at 为空时不推断超时。卡片可见但回复被角色门拒绝时，显示“可查看，当前账号不可处理”及服务端 403 反馈。

## 7. Execution

### 7.1 页面目标

回答“工作正在怎样执行、当前卡在哪里、结果在哪里”，而不是再实现一套 Task/Run 状态机。

### 7.2 列表视图

- 展示 Product 关联的 Task；每项显示标题、权威状态、所属 Project、最近活动和相关 Goal-chat。
- 可按状态和 Project 筛选；Project 是筛选/下钻，不是用户必须理解的主容器。
- 区分 Task 与 Run：一个 Task 可以有不同 Run；不要把 Run 的瞬时状态覆盖 Task 的领域状态。
- 只有后端提供的 Agent、Delivery、Review 数据才展示对应字段；未接入时不使用假数据卡片。

### 7.3 详情视图

- Header：Task 身份、状态、所属 Product/Project、可访问来源。
- Timeline：Run/Agent/Delivery/Review 等事件按权威时间排序，并标注来源。
- Current execution：当前 Run、执行器/Agent 状态、最后更新时间。
- Outputs：Artifact / 结果引用、版本和审查状态。
- Diagnostics：失败原因、错误分类、可重试/取消能力（只按后端契约展示）。
- Navigation：返回来源 Goal-chat / Inbox / Product Overview。

### 7.4 状态原则

- Task 状态和 Run 状态并列显示，不合并成一个颜色徽标。
- 取消是请求动作与最终取消事实两步；仅在后端契约支持时展示取消入口，发出取消请求不等于已取消。
- 重试创建/启动新 Run 时保留旧 Run 事实，不覆盖历史。
- 迟到事件不能让状态倒退；前端依赖版本/时间戳/服务端快照规则，不自行推断权威顺序。

## 8. Resources（初期只读）

当前 AI-PM main 可核实的资源读取能力为 Project knowledge / Cognition / Project Goal，而不是三个独立的 PC / KB / ProjC provider：
- Project knowledge：文档列表、Markdown 正文、树/章节搜索、references、index state。
- Cognition：项目认知 overview、runs、items、knowledge 统计；Resources 仅展示读取视图，不暴露启动 Run 或逐项 decision 控件。
- Project Goal：读取正式项目 Goal。

交互约束：
- Resources 页面以 Project knowledge 为主，Cognition 作为独立只读分区；文档显示 Project scope、revision、来源和 references。
- 只有服务端成功返回空集才显示 Empty；Git knowledge root / index unavailable 显示 Unavailable，不伪装为空。
- 只读页面不显示文档提案、红线确认、否决、索引重建、Cognition start-run 或 item decision 等写操作。
- 旧的独立 PC / KB / ProjC 服务化/检索设计已随旧领域退役删除（见 AI-PM main docs/README.md）；不得在 React 中复活为三个已连接 provider。
- 如 Owner 仍希望保留 PC / KB / ProjC 三个产品概念，需由中央架构/协议基线明确它们当前的产品定义和服务提供方；本交互稿不自行推定。

## 9. 跨区导航与深链接

- 每个重要详情都有稳定 URL，可刷新、复制、直接打开。
- URL 只承载稳定实体标识符与必要的视图定位信息，不承载权限、密钥或临时会话 token。
- 深链接打开时先恢复授权上下文；无权访问时显示不泄露资源存在性的拒绝页面。
- 从 Inbox 打开 Task/Execution，或从 Goal-chat 打开 Artifact，保留“返回来源”导航。
- 用户切换 Product 时清理不属于新 Product 的局部筛选/选择状态，避免跨 Product 数据串扰。
- 浏览器后退/前进应恢复视图位置和筛选；不能恢复时给出可理解的默认状态。

## 10. 全局状态与反馈语言

| 状态 | 用户看到什么 | 交互约束 |
|---|---|---|
| Loading | 明确的加载骨架/进度 | 不显示旧数据为最新；可标记正在刷新 |
| Empty | 当前范围确实无数据 | 仅在服务端成功返回空集时使用 |
| Unavailable | 服务/端点不可用 | 不伪装为空 |
| Degraded | 部分数据可用并说明缺失部分 | 禁止把局部成功说成整体成功 |
| Streaming | 仅在真实流式传输能力可用时显示 | 仅在运行时支持时提供取消；取消需服务端确认 |
| Submitting | 正在提交动作 | 禁止重复点击造成重复副作用 |
| Failed | 明确错误和可行恢复方式 | 保留输入；不显示成功 |
| Cancel requested | 已发出取消请求 | 不等于 Cancelled |
| Cancelled | 服务端/运行时确认取消 | 保留已产生的部分结果 |
| Needs approval | 等待有权人类确认 | AI 和无权用户不可批准 |
| Permission denied | 当前用户无权执行/查看 | 不泄露不可见资源详情 |
| Stale | 数据可能过期 | 标注最后更新时间并提供刷新 |
| Unknown event/type | 通用安全展示 | 隐藏未知写操作，保留可诊断信息 |

## 11. 可访问性与响应式

- 所有主要导航、列表项、菜单和确认动作可键盘访问。
- 对话流新增消息、真实流式状态（若运行时支持）和执行状态变化使用适当的 ARIA live 区域；避免每个 token 都触发屏幕阅读器播报。
- 打开对话框/确认面板时管理焦点；关闭后返回触发控件。
- 颜色不是状态唯一编码；状态同时使用文字/图标/语义。
- 仅对服务端返回的真实 deadline_at 提供截止时间提示；不得由客户端推算统一超时。
- 桌面端优先采用多栏工作区；窄屏下将上下文区、详情侧栏变为可切换面板，保留主任务内容和明确返回路径。
- 减少动态动画；尊重系统减少动态效果设置。

## 12. 待验证与开放问题

1. 当前后端 Human Attention 聚合端点、分页字段、deadline 和状态枚举在最新 main 的实际可用性；交互设计只消费真实契约。
2. Goal-chat Subject / Message / Output / Execution 的最新前端可读写能力、流式传输和刷新恢复边界。
3. Task、Run、Agent、Delivery、Review 当前有哪些稳定详情 API 和可访问的深链接。
4. 当前 Project knowledge / Cognition 的读取字段、分页和 freshness 语义；PC / KB / ProjC 是否仍作为独立产品资源的中央架构裁决。
5. 全局搜索是否已有可复用服务；未验证前仅保留为候选入口，不作为 MVP 必需能力。
6. 现有 High-Fidelity Design System V1.0 的最新权威文件与 token 资产；React 侧只继承设计原则，不直接复制 Vue 组件。

## 13. 与架构设计的对齐要求

DEV-TASK-165 需确认下列设计能由推荐架构承载：
- 对话时间线的流式增量、取消、断线重连和迟到事件处理；
- Envelope 类型化呈现与未知类型安全降级；
- 跨区深链接与服务端状态恢复；
- Inbox / Execution 服务端状态刷新、过期和并发冲突处理；
- 可访问性和多栏布局的组件/路由组织。

若架构候选与本文交互行为冲突，记录差异并提交联合设计修订；不得通过削弱 Human Gate 或伪造状态来“适配”技术实现。

## 14. 本版结论

V0.1 建立了产品交互骨架，并配套 [核心页面线框 V0.1](React前端核心页面线框-V0.1.md) 与 [API 能力映射审计](../../result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md)。Resources 已按当前代码基线修订为 Project knowledge / Cognition / Project Goal；旧 PC / KB / ProjC 独立服务模型不再作为现行 provider 假设。尚未完成独立 UX 评审或 Owner 验收。当前仅作为后续设计工作的可讨论候选。
