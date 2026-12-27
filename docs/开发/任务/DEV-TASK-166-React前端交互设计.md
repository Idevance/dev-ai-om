# DEV-TASK-166 — Idevance React 前端产品交互设计

- Task ID: `DEV-TASK-166`
- Goal: `DEV-GOAL-001`
- Type: **DISCOVERY + UX DESIGN + ANALYSIS + DOCUMENTATION**
- Status: **Paused — Blocked（Owner 前端线暂停令，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27）**
- Authorization: **Suspended — Owner 暂停令（DEV-决策-031，2026-12-27）**；原授权 2026-12-26 明确确认「可以开始交互设计」仅限产品交互设计、只读核查、设计文档与评审。恢复须 Owner 明确决定
- Last Updated: `2026-12-27`
- Owner: Idevance Product Owner；协调角色：项目控制会话
- Execution Links: [Governance issue](https://github.com/Idevance/dev-ai-om/issues/55)；[React project profile](../项目/frontend-react.md)；[Interaction Design Candidate V0.1](../../设计/React前端交互设计候选-V0.1.md)；[React-native interaction model V0.2](../../设计/React前端原生交互模型与体验方向-V0.2.md)；[Core Screen Wireframes V0.2](../../设计/React前端核心页面线框与交互说明-V0.2.md)；[Interaction State Matrix V0.1](../../../result/DEV-TASK-166/INTERACTION-STATE-MATRIX-V0.1.md)；[Coordinator Preflight Review V0.1](../../../result/DEV-TASK-166/COORDINATOR-PREFLIGHT-REVIEW-V0.1.md)；[Historical Core Page Wireframes V0.1](../../设计/React前端核心页面线框-V0.1.md)；[API Capability Map V0.1](../../../result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md)；[Core Page Wireframes V0.1](../../设计/React前端核心页面线框-V0.1.md)；[DEV-TASK-165 architecture design](DEV-TASK-165-React前端架构与迁移设计.md)
- Result Directory: `result/DEV-TASK-166/`
- Target repository: [Idevance/frontend](https://github.com/Idevance/frontend)（React + TypeScript，当前空仓库）
- Existing application: [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend)（Vue 3，**唯一主线开发前端**——Owner 2026-12-27 [DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 主线回归）

## 1. Objective

为 Idevance 新 React 前端设计可落地的产品交互体验。重点不是先画一套孤立页面，而是把已验收的 Product-centric IA 转化为完整、连贯、可理解的人机协作流程：用户如何提出目标、与 Goal-chat 协作、处理 Harness 请求、观察执行、查看资源，并在需要时做出受保护的人类决策。

本任务与 DEV-TASK-165（React 技术架构与迁移设计）并行。交互设计以产品行为和用户心智为主，不预设 Router、状态管理、组件库或 AI SDK；对技术实现有依赖的地方明确标记假设，后续与架构设计对齐。

## 2. Accepted product boundaries (do not reopen)

- 四区 IA：**Goal-chat / Harness Inbox / Execution / Resources**。
- **Product Overview** 是默认入口。
- **Project** 是筛选、分组和下钻维度，不取代 Product 主入口。
- **Resources** 初期只读。
- Goal-chat 是独立领域模型；不能仅因 Conversation 名称相似就复用旧 `ai_conversations` 语义。
- Human Gate、Product-wide Human Attention 与服务端授权权威必须保留。
- 旧 Vue 前端在 React 达到 Owner 验收并完成迁移门禁前继续运行。

## 3. Scope

### 3.1 End-to-end journeys

至少设计并串联以下用户旅程：
1. 进入 Product Overview，理解当前目标、活动、风险与待处理事项。
2. 创建/选择 Goal，进入 Goal-chat，建立正确的 Product/Project/Subject 上下文。
3. 在 Goal-chat 中发送消息、接收流式响应、查看结构化结果和历史记录。
4. 面对 proposal / question / decision / artifact / action-request / execution-result 等不同响应时，理解其含义和下一步。
5. 对需要 Human Gate 的动作进行查看、确认、拒绝或补充信息；明确谁有权操作、操作结果何时生效。
6. 从 Goal-chat 或 Harness Inbox 进入 Task / Run / Execution，追踪执行进度、失败、取消、重试和交付。
7. 在 Harness Inbox 中识别需要用户处理的请求，区分待确认、待审查、已完成、已失效和无权限状态。
8. 在 Execution 中查看运行详情、事件时间线、输出和失败诊断，并返回其来源 Goal/Task。
9. 在 Resources 中查找只读资源，并能回溯其 Product/Project 归属和引用来源。
10. 在页面刷新、深链接直达、跨区导航、断网/重连和会话恢复后保持上下文一致。

### 3.2 Interaction specifications

设计并记录：
- 全局导航、Product Overview 布局、四区信息层级和跨区跳转；
- 页面级布局、关键区域、信息优先级与主要/次要操作；
- Goal-chat 对话区、上下文区、结构化响应卡片、工具调用与执行状态呈现；
- Harness Inbox 列表/详情、优先级、筛选、批量与单项处理的边界；
- Execution 列表/详情、时间线、状态、日志/产物入口；
- Resources 只读列表/详情与引用导航；
- 全局通知/人工介入提示、空态、加载态、错误态、部分可用态、无权限态、未实现能力态；
- URL/deep-link 行为、返回路径和刷新恢复；
- 桌面优先的响应式布局；键盘操作、焦点顺序、ARIA 和可访问性；
- 亮/暗主题、中文/英文文案与术语一致性。

### 3.3 State and affordance truthfulness

所有交互状态必须区分：
- 真实服务端状态与本地临时 UI 状态；
- 已实现能力、设计目标、未实现能力、未知能力；
- 可查看、可提出、可执行、需审批、无权限；
- LLM 已生成内容、后端已接受请求、执行中、执行完成、执行失败。

禁止以按钮可点击、动画结束、LLM 输出或本地乐观状态伪装服务端成功。未知写操作默认拒绝；AI 不得批准自己的受保护提议；Tool Call 展示不等于执行授权。

### 3.4 Design system and prototypes

- 评估并承接现有 AI R&D Workspace High-Fidelity Design System V1.0 的已确认视觉原则；不得把旧 Vue 组件实现视为必须复用。
- 交付页面信息架构图、关键用户流程、关键页面线框/布局规格、交互状态表和必要的关键组件行为说明。
- 可使用低保真线框或静态原型表达，不要求创建或修改实现仓库代码；如使用 Figma，必须保持设计稿为候选，除非 Owner 另行接受。
- 不需要为了形式而覆盖每个次要页面；优先完成从 Goal-chat 到 Human Gate 再到 Execution/结果的核心垂直旅程。

## 4. Deliverables

1. **Interaction Design Brief**：目标用户任务、核心心智模型、设计原则、范围与非目标。
2. **Information Architecture & Navigation**：四区导航、Product Overview、跨区关联和 deep-link 规则。
3. **End-to-end User Flows**：至少包含 Goal-chat → Human Gate → Task/Execution → Result 的主链路，以及 Harness Inbox 和 Resources 的关联路径。
4. **Key Screen Wireframes**：Product Overview、Goal-chat、Harness Inbox、Execution、Resources 的关键布局与内容优先级。
5. **Interaction State Matrix**：空/加载/流式/成功/失败/取消/重连/部分可用/无权限/需审批/未实现/未知状态。
6. **Response Presentation Specification**：八类 AI Response Envelope 的用户可理解呈现、动作边界和回写反馈；不修改后端语义。
7. **Accessibility & Responsive Rules**：键盘、焦点、屏幕阅读器、窄屏降级规则。
8. **Open Questions & Decision Log**：把需要 Owner 决策的问题单独列出；不擅自更改已验收 IA。
9. **Independent UX review package**：可复核的设计候选与逐项验收映射。

## 5. Acceptance criteria

- [ ] AC-166-01：四区 IA、Product Overview 默认入口、Project 下钻维度和 Resources 只读得到完整遵守。
- [ ] AC-166-02：核心旅程端到端连贯，Goal-chat、Human Gate、Harness Inbox、Execution 和结果之间可追溯。
- [ ] AC-166-03：关键页面线框表达清晰的信息层级、上下文和主次操作。
- [ ] AC-166-04：八类 Response Envelope 的呈现语义准确，不将展示类型误作业务命令或权限。
- [ ] AC-166-05：真实服务端状态、本地 UI 状态、AI 生成内容、执行结果和审批结果明确区分。
- [ ] AC-166-06：失败、取消、重连、迟到事件、空态、部分可用、无权限和未实现能力均有明确交互。
- [ ] AC-166-07：Human Gate 和默认拒绝原则在所有相关流程中可见且不可绕过。
- [ ] AC-166-08：深链接、刷新恢复、跨区导航和来源回溯规则明确。
- [ ] AC-166-09：可访问性、键盘焦点和响应式降级规则有可验证说明。
- [ ] AC-166-10：与 DEV-TASK-165 的架构候选进行一致性核对；未决技术假设被明确记录。
- [ ] AC-166-11：完成独立 UX 评审，BLOCKER/MAJOR 关闭后提交 Owner 验收。

## 6. Non-goals

- 不实现 React 页面、组件、路由、状态管理、API client 或 AI Interaction Runtime。
- 不修改 `Idevance/frontend`、旧 Vue 前端、AI-PM 后端或任何共享服务的源码/依赖/配置/API/schema/protocol。
- 不改变已验收 Product-centric IA、Goal-chat 领域模型、Human Gate 或后端授权语义。
- 不停用、删除或替换现有 Vue 前端，不切换生产路由或部署。
- 不创建/激活实现 Task；后续实现切片只作为建议，须另行授权。

## 7. Authorization boundary

**Authorized**
- 只读核查现有治理设计、前端页面/行为、后端 API/Response Envelope 和共享设计系统；
- 在 `dev-ai-om` 创建/修改本任务、交互设计候选、评审材料和 `result/DEV-TASK-166/` 归档；
- 创建本任务治理 Issue 与独立 UX 评审请求；
- 在设计工具中创建候选交互设计稿（如确有需要），不视为批准或实现。

**Prohibited**
- 任何实现仓库源码、依赖、配置、测试、API、schema、protocol 或部署修改；
- 创建 React 实现分支/PR、合并、发布或部署；
- 更改 Vue 生产入口；
- 将设计候选视为已批准产品行为，或将设计验收视为实现授权。

Authorization source: Owner 2026-12-26 当前会话明确指示「可以开始交互设计」。

## 8. Dependencies

- DEV-TASK-139 / DEV-决策-020：已验收 Product-centric IA。
- DEV-TASK-141 / DEV-决策-023：Product-wide Human Attention。
- HCI-01 Goal-chat 1.0 Alpha：Goal-chat 领域与交互约束。
- DEV-TASK-165：React 技术架构与迁移设计（并行，需一致性复核）。
- AI-PM 后端 Response Envelope、API 和 Human Gate 实际能力：以当前源码/协议为准。

## 9. Status log

- 2026-12-26: Created as **Ready / Authorized** — Owner 明确授权开始 React 产品交互设计；范围限于只读核查、交互设计、文档与独立评审，不含实现。
- 2026-12-26: Transitioned to **In Progress / Authorized** — 第一版《React 前端交互设计候选 V0.1》已交付。
- 2026-12-26: Added **API Capability Map V0.1** after direct source audit of AI-PM main. Confirmed Goal-chat REST domain, Product/Tenant Human Attention read surfaces, Product-owned Task/WorkPackage read surfaces, Execution read APIs and eight-type Envelope contract. Corrected draft assumptions: no blanket 120s deadline; no unverified SSE/token stream or per-generation cancel; visible Inbox item may still be non-replyable; old DR-C8 column widths are not React fixed dimensions.
- 2026-12-26: Completed follow-up Resources audit and added **Core Page Wireframes V0.1**. Current backend Resources read surfaces are Project Knowledge documents/search/references/index-state, Project Goal and Cognition overview/knowledge. This is current implementation evidence, not a replacement for DEV-决策-020 D20-3 (formal target: KB / PC / ProjC read-only); mapping is an architecture/governance gap. Resources remains read-only; Cognition run/decision and Knowledge proposal/redline/reindex write controls are excluded. Independent UX review remains open.
- 2026-12-26: Owner delegated interaction design decisions and explicitly clarified that React need not copy the Vue frontend. Added **React Native Interaction Model V0.2**: light navigation + single main canvas, no persistent AI Chat rail, Goal-chat as a full workspace, intent-driven user flows. V0.1 layout and wireframes are marked superseded; accepted four-area IA and formal product decisions remain intact. Independent UX review must use V0.2 as its primary subject.
- 2026-12-26: Reconciled V0.2 with the Owner-confirmed HCI-01 Goal-chat UI spec: initial Conversation-only state; after Root Subject confirmation, Goal Header + Conversation + Subject Workspace (Overview / Domain Context / Outputs); Subject tree, explicit create confirmation and post-create switch choice; Workspace and Conversation remain synchronized. Corrected API map to preserve D20-3 KB / PC / ProjC as the accepted Resources product target while distinguishing current Project Knowledge / Cognition / Goal implementation. Clarified D20-6 120-second intervention rule: show server deadline for applicable interaction items; do not apply it to approvals or waiting entries.

## 10. Completion

完成全部 AC、独立 UX 评审和 Owner 验收后方可标记 Completed。交互设计接受不自动授权任何代码实现。


## 2026-12-26 继续进展
- 已完成 Resources API 映射：Project knowledge、Project Cognition 和 Project Goal 的只读接口均已在 AI-PM main 核实；新 KB/PC/ProjC clean rewrite 与当前 AI-PM 资源读面分开，不作为现行 UI provider。
- 已交付 [核心页面线框 V0.1](../../设计/React前端核心页面线框-V0.1.md)，覆盖 Product Overview、Goal-chat、Harness Inbox、Execution、Resources 及关键旅程。
- 已修订交互候选中遗留的 120 秒默认 deadline、未经证实 streaming、Artifact 类型遗漏等不一致。
- 当前仍是设计候选；待 DEV-TASK-165 架构对齐、Product Overview 字段核验、现行 Design System 核验和独立 UX 评审；不含实现授权。


- 2026-12-26: **Resources audit correction recorded.** The first follow-up initially over-read the new cognition repository README/manifests as proof of absent user-facing resources. A subsequent direct inspection of the current AI-PM source corrected that inference: Project Knowledge (documents/search/body/references/index-state), Project Cognition (overview/knowledge GET), and Project Goal GET are present. The canonical Resources UI is documented in [Core Page Wireframes V0.1](../../设计/React前端核心页面线框-V0.1.md); the capability map records exact routes and source blobs. The new KB/PC/ProjC clean rewrite remains a separate architecture track and must not be conflated with current AI-PM Resources.


- 2026-12-26: Added Core Screen Wireframes V0.2 covering Overview, Goal-chat initial/Root/Child, Subject creation, Workspace tabs, Inbox, Execution, Resources and mobile behavior. Added Interaction State Matrix V0.1 covering loading/empty/unavailable/forbidden/conflict/unknown, Goal/Subject lifecycle, message submission, Output, Human Attention, Execution and Envelope rendering. Updated independent UX review brief to assess these detailed artifacts.


- 2026-12-26: Refined Goal-chat desktop layout to HCI-01's internal two-region model: Conversation main area + Subject Workspace auxiliary area; Subject tree is lightweight/on-demand, not a third fixed rail. This is scoped inside Goal-chat and does not reintroduce an application-wide persistent Chat rail. Coordinator preflight recorded; it is explicitly not an independent UX review.

## Status log — 2026-12-27（暂停登记）

- **Paused by Owner decision**（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) D31-1）：React 前端线暂停，ai-pm-frontend 回归唯一主线开发前端。Status In Progress → **Paused / Blocked**；Authorization → **Suspended**；恢复须 Owner 明确决定。
- 冻结内容：独立 UX 评审（尚未开始）、DEV-TASK-165 架构对齐与联合一致性核对，全部随暂停令冻结；已交付候选（原生交互模型 V0.2、核心页面线框 V0.2、状态矩阵 V0.1、API Capability Map）保留为证据；两份 V0.2 设计候选随同批次加暂停注记。
- Actor: 项目控制会话（治理登记；本条不产生实现授权）。
