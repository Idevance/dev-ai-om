# AI 协作工作区交互基线 V1

- 状态：**由 Owner 确认的产品/UI 决策基线，已从 AI-PM 迁移**
- 日期：2026-12-16
- 来源仓库：`Idevance/ai-pm`
- 来源基线：`master@a439adda81641dc140eee01c7d8e6cc9c559676e`
- 主要来源：`docs/product/ai-pm-ai-collaboration-workspace-v1.md`（blob `571f4b1288aff4f36b1022b80361fb52e4b4c829`）
- 决策来源：`docs/ui/ai-collab/smark-pm-aic-95-decision-record-v1.md`（blob `9bec50f7d08398912b9f2373757d9b639682063f`），DR-C1 至 DR-C8
- 相关架构：[Idevance AI-PM 产品与系统架构基线 V1](../architecture/IDEVANCE-AI-PM-PRODUCT-AND-SYSTEM-ARCHITECTURE-BASELINE-V1.md)
- 范围：仅定义产品/UI 交互基线；不是后端 API、数据库或实现规范。

## 1. 工作区目的

AI 协作工作区将当前 Project 的业务工作区、AI 对话和受管理的上下文整合到一个持久化交互环境中。AI 对话始终绑定到某个 Project。Context Panel 使 AI 实际使用的信息可见且可追溯。

本文档迁移已确认的交互决策，但不声称完整 UI 或后端工作流已经实现。

## 2. 全局布局

V1 桌面工作区采用四个持久区域：

| 区域 | 1440px 时的宽度 | 职责 |
|---|---:|---|
| Navigation | 188px | 全局导航 |
| Main Area | 518px | 当前 Project 业务页面 |
| AI Chat | 446px | 持久化且绑定 Project 的 AI 对话 |
| Context Panel | 288px | Context、Sources、Results 和 Actions |
| **总计** | **1440px** | |

52px 高的 TopBar 位于四栏内容区上方。不得增加第五个主要区域。Context Panel 可以折叠；用户可以进入 Focus Mode，临时扩大 Main Area，之后恢复四栏布局，且不得丢失 Project、Conversation、Context 或未保存的工作。

518px 的 Main Area 不得强制采用 Original/Proposed 并排差异视图。应使用行内/统一差异视图、单列切换，或单独展开的比较视图。

响应式意图：在 1440px 时保留四个区域；在 1280px 时压缩留白；在 1024px 时允许折叠 Context Panel 并扩大 AI Chat；任何情况下都不得产生水平溢出。

## 3. Context Panel 与历史记录

Context Panel 恰好包含四个主要标签页：

| 标签页 | 职责 |
|---|---|
| Context | 当前 Project、可用对象和已附加上下文 |
| Sources | AI 实际使用的信息来源及其版本 |
| Results | AI 输出及其生命周期/状态 |
| Actions | 待授权事项、执行任务和操作结果 |

History 不是第五个标签页，而是以 History Drawer 的形式打开，并归类展示 Conversation History、AI Action History、Context Change History、Approval History 和 Execution History。历史记录必须保留事件发生时的状态；当前 Context 不得覆盖历史状态。

Context 使用两个相互正交的状态维度：

- 附加状态（Attachment）：`attached` 或 `detached`。Available 等候选搜索结果不会持久化为已附加上下文。
- 生命周期（Lifecycle）：`Active`、`Inactive`、`Pending` 或 `Unavailable`。
- `read_only` 是可写性属性，不是生命周期状态。

只有同时满足以下条件时，AI 才能使用某个条目：该条目已附加且处于 active 状态、对象仍然存在、版本有效，并且当前授权允许访问。Pending 不会自动激活。Unavailable 必须说明原因。Disable 会将条目变为 Inactive；Remove 会将其从列表中移除，并要求确认。

## 4. 审批与权限安全（DR-C2）

已确认的规则是：**默认拒绝（Default Deny）+ 权限交集（Permission Intersection）+ 强制人工审批（Mandatory Human Approval）**。

- 未明确配置权限策略时，结果为 DENY。
- 有效权限是 Team Policy、Project Policy 和 Action Policy 的交集。任意一项拒绝，最终结果即为拒绝。
- 正式 Requirement 审批、正式 Requirement Revision 确认、正式 Knowledge 确认、正式 Decision 审批，以及其他受保护的正式审批/发布操作，都必须由获授权的人类执行。
- 受保护操作的人工审批要求不得通过 `auto_accept`、重试、恢复执行、替代 UI 或更低层级的策略绕过。
- AI 不得批准自己的 Proposal，也不得将非正式 Draft 转变为正式已批准/已发布对象。
- 将建议采纳到非正式 Draft 中，与正式审批是两回事。
- 执行授权不等同于正式业务审批。
- UI 控件不能替代后端授权和事务保护机制。

UI 必须区分 Approval Pending、Human Approval Required、Permission Denied、Approved 和 Rejected。Approval Pending 是硬阻断状态：在完成所需人工审批之前，不得产生任何正式结果。

来源决策记录将 DEF-P0-01（默认允许的策略行为）和 DEF-P0-02（`confirm_baseline` 缺少人工审批保护）列为需要服务端修复和自动化测试的缺陷。列出这些缺陷不代表它们已经修复。必须根据源代码/测试重新核验当前实现状态。

## 5. Response Envelope 与卡片映射（DR-C4）

必须恰好保留现有八种 Response Envelope 类型。UI 卡片只是展示层映射，不是新的后端契约类型。

| UI 卡片 | Envelope 映射 | 规则 |
|---|---|---|
| Analysis | informational | 展示分析、结论和证据 |
| Proposal | proposal | 展示拟议变更及比较结果 |
| Risk | recommendation | 只有具备结构化风险字段时才按 Risk 展示 |
| Question | question | 展示问题、选项和答复 |
| Decision | decision | 展示决策及备选方案 |
| Execution | action-request | 仅表示请求，不代表授权 |
| Progress | execution-result | 展示实际执行状态 |

Risk 展示要求具备结构化字段 `severity`、`impact`、`likelihood`、`affected_objects`、`mitigation` 和 `status`。缺少这些字段时，应按普通 Recommendation 展示。Progress 状态必须来自实际执行状态（Running、Partially Completed、Failed、Completed 或 Cancelled），绝不能从 AI 自然语言描述中推断。Artifacts 是嵌入式业务输出，不是新的主要卡片类型。Frontend 必须使用统一的响应渲染契约，不得自行扩展 Envelope 允许列表。

## 6. 绑定 Project 的对话（DR-C6）

V1 不支持未绑定 Project 的 Conversation。

Global AI 仍作为导航入口保留，但它仅是一个 Project 选择器：

1. 显示 Project 选择界面。
2. 用户选择一个 Project。
3. 创建或恢复该 Project 的 Conversation。
4. 进入该 Project 的 AI Workspace。

切换 Project 时，不得转移或混合 Conversation、Context、Sources、Results、Actions 或 History。团队级对话、多 Project 上下文和跨 Project 知识搜索均不属于 V1 范围，需要单独进行数据模型和权限审查。

## 7. 视觉方向（DR-C1）

采用已确认的 V2 “Slate & Muted Teal” 深色设计方向。深色是默认目标，浅色主题是一个变体。不得引入紫色或渐变。设计令牌源文件在其设计系统资产被单独迁移并建立链接之前，仍是 AI-PM 实现仓库中的视觉令牌权威来源。

## 8. 实现边界与验收

本基线仅定义交互和产品行为，不代表后端授权、Conversation 隔离、Context 快照、响应渲染或执行集成已经完成。

验收必须分别核验：

- 四栏布局及响应式行为。
- 四个主要 Context 标签页和 History Drawer。
- 绑定 Project 的 Conversation 及跨 Project 隔离。
- Context 附加/生命周期行为和权限重新验证。
- 与八种 Response Envelope 类型的精确兼容性。
- 服务端的默认拒绝策略和权限交集。
- 通过后端保护机制和自动化测试强制执行人工审批。
- Execution Action Request 与授权、业务审批保持区分。

## 9. 迁移处置

来源 UI 设计的状态为“已评审并有条件批准”；DR-C1 至 DR-C8 均已明确确认。本次改写延续这些决策。Figma 提示词包、页面级交互规范、后端 DTO、代码事实、验收截图和设计令牌 CSS 不会被整体复制；它们仍作为独立迁移事项和实现证据处理。
