# HCI-01 Goal-chat 桌面端交互讨论收敛补充 V0.1

- 日期：2026-12-27
- 状态：**OWNER-CONFIRMED DISCUSSION DECISIONS / DESIGN RECONCILIATION REQUIRED**
- 范围：Goal-chat 的 Goal-level Discussion、Subject Discussion、职责分工、桌面端双栏布局及 Chat 交互
- 所属组件：AI-PM / HCI-01 Goal-chat
- 上位文档：[HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)、[HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)、[Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)
- 关联前端基线：[AI 协作工作区交互基线 V1](AI-协作-工作区-交互-基线-V1.md)
- 文档性质：记录 2026-12-26 至 2026-12-27 连续产品讨论中已由 Owner 确认的交互决定；不是 API、数据库、后端或代码实现规范。

## 1. 目的与状态说明

本文将 Goal-chat 近期讨论形成的产品交互决定集中记录，供后续产品设计协调、架构一致性检查和开发交付使用。

本文中的决定均来自 Owner 在讨论中明确确认（包括逐项回复“是”“同意”“go”及明确排除项）。但本文**不代表**相关设计与现有架构、数据模型、API 或已接受交付规范之间的冲突已经解决，也不构成实现授权。

尤其是本文提出的 Goal-level Discussion 与各 Subject Discussion 独立、桌面端 Chat + Context Panel 双栏模式，与 2026-12-22 已确认的 UI 交互规范 V1.0 中“多个 Subject 共用 MainConversation / Subject Workspace”的部分定义存在语义差异。不得静默覆盖 V1.0，也不得据此推断后端已经支持独立 Discussion。后续应在设计协调中明确差异的影响与权威修订路径。

## 2. 产品协作原则

### 2.1 用户与 LLM 的职责

- 用户是 Customer：提出目标和要求，提供业务事实，表达意见，澄清和纠正，并对正式业务定义变更作最终决定。
- LLM 是 Owner：负责理解用户意图、分析问题、发现遗漏/矛盾/不确定性、主动提问、根据用户澄清修正理解、维护工作上下文、提出正式变更并记录重要工作事实。
- 用户只需自然语言表达要求；LLM 负责整理、纠正、追问和记录。不得要求用户承担内部领域模型维护工作。
- LLM 不是全知全能的决策者。它必须揭示自身不确定性和发现的问题，不得把推测伪装成事实。
- 用户必须清楚自己正在做什么，以及某项操作会产生什么后果。

### 2.2 权威与确认

- 结构化业务状态是当前业务状态的权威来源；历史对话是理解来源和追溯材料，不自动覆盖当前结构化状态。
- 对话中的意见、认可、讨论或 LLM 的总结，不自动构成正式业务确认。
- LLM 生成结构化变更提议，不等于已经应用。
- 涉及正式业务定义的变更，必须清楚展示变更内容并由用户明确确认后生效。
- 不自动合并、覆盖或解决不同 Subject 的提议。
- Owner Decision Record 记录用户正式决定；LLM 不得自行改写用户决定。

## 3. Goal 与 Subject 的工作方式

### 3.1 Goal-level Discussion

- 新建 Goal-chat 后，首先进入 Goal-level Discussion。
- Goal-level Discussion 用于通过自然语言讨论逐步明确 Goal，不要求用户先填写 Goal 或 Subject 表单。
- Goal 尚未明确时，右侧 Context Panel 仍显示 Goal 区域，并标明“正在明确目标”等状态；Subjects 区域继续显示空状态。
- LLM 可以在讨论中识别潜在 Subject，但在 Goal 正式确认前，只能作为待确认提议展示；用户接受后才正式创建。
- Goal 的正式定义由 LLM 根据讨论整理为结构化提议，用户明确确认后生效。

### 3.2 Goal 确认后的 Subject

- Goal 正式确认后，LLM 可以根据后续讨论直接创建 Subject，不需要逐个执行提议接受流程。
- Subject 创建后，用户仍停留在当前 Discussion，不因创建动作自动跳转到新 Subject。
- 用户通过右侧 Context Panel 选择 Subject 后，才进入对应 Subject Discussion。
- Subject 不必在创建时完全明确；它可以先作为工作主题，再通过后续 Discussion 逐步完善。
- Subject 创建的最小信息：
  - Name：必需。
  - Purpose：建议提供，但允许暂时不完整。
  - Context：可选，可以为空。
  - 创建时不要求 Domain Objects、Output 或 Records 已存在。

### 3.3 Goal 与 Subject 的持续修改

- Goal 可以在正式确认后继续修改；仍由 Discussion 产生正式变更提议，用户确认后更新正式 Goal。
- Goal 正式修改生效后，LLM 检查现有 Subjects 受影响情况，逐项向用户说明。
- Goal 修改不得自动修改、删除或废除任何 Subject。对受影响的 Subject，用户可以决定废除，或选择进一步澄清；选择澄清时 Subject 保持原状。
- LLM 负责维护 Goal / Subject 的 Name、Purpose、Context，但三者的用户控制规则不同：
  - Name：LLM 可创建和修改；用户也可修改。
  - 用户手动修改 Subject Name 后，该名称转为用户控制；LLM 不得再自动改名，除非用户再次主动要求修改。
  - Purpose / Context：由 LLM 根据 Discussion 维护。用户通过自然语言提出要求、纠正和澄清；LLM 理解后直接更新工作内容，不要求用户直接编辑结构化字段。
- Purpose / Context 的工作上下文维护，不等同于正式业务定义变更。Domain Objects、Business Rules、Output 等正式业务定义的结构化变更，仍须用户确认。

## 4. Subject 提议与生命周期

### 4.1 Goal 未确认阶段的提议

- LLM 识别潜在 Subject 后，以“待确认提议”呈现。
- 用户接受后，正式创建 Subject，并保留提议来源及接受记录；用户继续留在 Goal-level Discussion。
- 用户拒绝后，从待确认列表移除，保留拒绝记录；不创建 Subject，也不得自动重复提出相同提议。
- 后续出现新证据或新讨论时，LLM 可以说明此前被拒绝的提议及新情况，但不得擅自恢复原提议。

### 4.2 废除 Subject

- 用户所说的废除与删除在产品语义上相同：从当前有效 Subjects 列表移除，不再参与当前 Goal 的后续工作。
- “删除”不表示物理销毁历史。历史 Discussion、Records 和决策依据必须保留，以支持追溯。
- LLM 不得自行废除 Subject，必须由用户决定。
- 废除 Subject 前，系统分析它对其他 Subject 的潜在影响，并提示用户进一步澄清。
- 影响分析不得自动修改其他 Subject、删除依赖关系或判定依赖失效；最终决定由用户作出。

## 5. Discussion 上下文与导航

- Goal-level Discussion 与每个 Subject Discussion 分别拥有独立的对话上下文。
- 每个 Goal 和每个 Subject 都有自己的 Discussion 历史。
- 在 Goal 与 Subject 之间切换时，左侧 Chat 切换到对应 Discussion，右侧 Context Panel 同步展示对应上下文。
- 切换 Discussion 对象不丢失其他 Discussion 的历史。
- 切换 Goal / Subject 不等于离开 Goal-chat，不触发离开检查或关闭检查。
- 右侧 Context Panel 始终展示当前 Goal 和 Subjects；当前讨论对象明确高亮。
- 右侧 Panel 始终显示待用户处理事项，不因当前处于 Goal-level 或 Subject-level Discussion 而隐藏。
- 点击待处理事项可以查看详情，并进入其所属的对应 Discussion 处理。
- Context Panel 是当前对话对象的上下文视图，不是第二套独立编辑工作流；不在其中直接编辑正式业务定义。

## 6. 桌面端布局

### 6.1 主体结构

Goal-chat 在桌面端采用左右双栏：

| 区域 | 职责 |
|---|---|
| 左侧 Chat | 当前 Goal 或 Subject 的 Discussion，是主要交互区域 |
| 右侧 Context Panel | 当前 Goal、Subjects、结构化工作上下文及待用户处理事项 |

右侧 Context Panel 内部顺序固定为：
1. Goal：始终位于顶部，显示名称、状态和简短 Purpose。
2. Subjects：位于 Goal 下方，显示有效 Subjects 和当前选中状态。
3. 待用户处理事项：始终可见，可查看详情并跳转到相关 Discussion。

### 6.2 可调整与收起

- 用户可以拖动两栏之间的分隔线调整左右宽度。
- 两侧均有合理最小宽度；内容随宽度自适应。
- 调整宽度不得重置当前 Discussion、滚动位置或选中 Subject。
- 支持键盘调整分隔线及无障碍操作。
- 双击分隔线恢复默认宽度。
- Context Panel 提供收起入口；收起后 Chat 占满可用宽度。
- 再次打开 Context Panel 后，恢复当前上下文，不影响 Discussion 和滚动位置。

### 6.3 移动端范围

- 本轮明确**不考虑移动端**。
- 本文不定义移动端断点、响应式折叠、抽屉或覆盖层行为。
- 移动端适配不属于本轮设计和验收范围，不得为了移动端布局改变桌面端已确认的交互。

## 7. Chat 交互方式

左侧 Chat 优先采用主流聊天产品的成熟交互模式，以 ChatGPT 等主流 Chat 产品作为交互参考，不重新发明基础聊天行为。

- 用户与 AI 消息按时间顺序连续呈现。
- 输入框固定在 Chat 底部，支持多轮连续对话。
- AI 回复采用逐步呈现的用户体验；具体传输/流式实现仍受已批准技术契约约束，本文不改变 REST-first 等架构决定。
- 提供常见消息操作，如复制、重新生成。
- 新消息到达时自动滚动到底部；用户向上查看历史时暂停自动滚动；用户回到底部后恢复。
- 支持 Markdown、代码块和结构化内容展示。
- 普通问题直接以自然语言回答。
- 需要澄清时，在对话回复中明确提出聚焦问题。
- 需要用户作正式决定时，在对话回复中展示清楚的决策内容、影响和操作入口。
- 不要求每条 AI 回复都变成卡片或表单；只有确实需要结构化确认或操作时才使用相应业务组件。
- 右侧 Context Panel 不替代 Chat；用户仍以自然语言对话推进工作。

## 8. Chat 顶部标题栏

- Chat 顶部显示当前 Discussion 的标题层级，确保用户始终知道自己正在讨论什么。
- Goal-level Discussion：显示 Goal 名称，并明确标识当前为 Goal Discussion。
- Subject Discussion：显示“Goal 名称 / Subject 名称”，明确 Subject 所属 Goal。
- 标题栏仅承担当前上下文识别，不作为另一套对象切换菜单。
- Goal / Subject 的切换仍通过右侧 Context Panel 完成。
- 切换后标题、Chat 历史和右侧 Context Panel 必须同步更新。

## 9. 不属于本文的事项

本文不重新定义：
- Goal-chat 生命周期及 Completed / Cancelled 语义。
- Execution、后台任务、Provider 调用和任务恢复机制。
- API、DTO、数据库 Schema、Migration、协议或权限实现。
- 正式 Domain Object 的权威归属和其领域内治理流程。
- Output 的保留、采纳、跨 Subject 发现与引用的完整契约。
- DEV-TASK-168 多 LLM 成员协作的后台编排契约。
以上事项继续遵循其各自已批准的权威设计和任务契约。若本文交互需要它们提供新能力，应另行记录缺口并通过治理流程处理，不得由前端推断或虚构。

## 10. 与现有文档的差异与协调要求

下列差异必须在后续设计协调中明确处理；本文只记录 Owner 确认的产品交互方向，不擅自改写其他权威文档：

| 主题 | 既有文档表达 | 本次确认方向 | 后续协调要求 |
|---|---|---|---|
| Discussion 模型 | UI 交互规范 V1.0 描述多个 Subject 共用 MainConversation，并以 Subject lineage 控制可见消息 | Goal-level Discussion 与每个 Subject Discussion 独立 | 核对 DEV-TASK-168 / DEV-TASK-169 的 Goal-chat contract、后端持久化与消息可见性设计；不得仅做前端假分离 |
| Goal 与首个 Subject | UI 交互规范 V1.0 以 Root Subject 为主，首个 Subject 确认后进入 Subject Workspace | Goal-level Discussion 是创建后的初始工作区；Goal 正式确认后 LLM 可直接创建 Subjects | 明确 Root Subject 历史模型是否保留、如何映射至 Goal Discussion；不得静默删除历史兼容语义 |
| Subject 创建门槛 | UI 交互规范 V1.0 要求 LLM 提议每个新 Subject 并经用户确认 | Goal 确认前需用户接受提议；Goal 确认后 LLM 可直接创建 | 更新用户可见状态、审计与创建记录语义；不改变正式决策门禁 |
| 桌面布局 | 既有规范以 Conversation + Subject Workspace 为主要 UI 结构；V1 Shell 有独立全局布局 | Goal-chat Main Area 内采用 Chat + Context Panel 双栏 | 与 React V1 Shell、全局持久 AI Chat、Context Panel 及 Main Area 边界协调，避免重复或出现第五个主区域 |
| 移动端 | 既有全局基线包含一定响应式意图 | 本轮 Goal-chat 不考虑移动端 | 本范围不新增移动端验收；不等于修改整个产品的全局响应式基线 |

## 11. 验收方向

后续正式 UI 规范修订至少应覆盖以下可观察场景：

1. 新建 Goal-chat 后首先进入 Goal-level Discussion。
2. Goal 未确认时，Goal 区域显示“正在明确目标”，Subjects 区域显示空状态。
3. Goal 确认前，潜在 Subject 只能以待确认提议展示；接受后创建，拒绝后不创建且不自动重提。
4. Goal 确认后，LLM 可以直接创建 Subject；创建后用户仍留在原 Discussion。
5. 从右侧 Panel 选择 Subject 后，Chat 与 Panel 同步切换到该 Subject 的独立 Discussion。
6. 在 Goal 与 Subject 之间来回切换，各自历史均保留。
7. 用户手动修改 Subject Name 后，LLM 不再自动改写该名称。
8. Goal 修改后逐项说明受影响 Subjects，不自动修改或废除它们。
9. 用户废除 Subject 后，它从有效列表移除，历史和决策依据仍可追溯。
10. 废除 Subject 的影响分析只提示，不自动改变其他 Subjects 或依赖关系。
11. 左右分隔线可拖动、键盘调整、双击复位；收起和恢复 Panel 不丢失上下文及滚动位置。
12. Chat 普通回答、澄清问题和正式决策按需采用自然语言或结构化业务组件，不将每条回复卡片化。
13. Chat 标题栏准确显示 Goal Discussion 或 Goal / Subject 层级。
14. 用户向上阅读历史时自动滚动暂停，回到底部后恢复。
15. 移动端不属于本轮验收范围。

## 12. 授权边界

- 本文记录产品交互决定，不授权修改任何实现仓库。
- 本文不授权 API、DTO、Schema、Migration、协议、认证/授权、后台编排或测试实现。
- 本文不自动修改 DEV-TASK-115、DEV-TASK-168、DEV-TASK-169 的任务状态或授权范围。
- 后续设计协调、正式规范修订、独立评审和实现派发，分别遵循 dev-ai-om 的 Owner 决策与任务门禁。
- 文档提交到 main 只代表记录已入库，不代表本文与既有设计的冲突已全部解决，也不代表实现获批。

## 13. 讨论确认记录

- 2026-12-26 至 2026-12-27：Owner 在连续产品讨论中确认 Goal / Subject 职责分工、Goal 确认前后 Subject 创建规则、Subject 名称用户控制、Goal 修改影响处理、Subject 废除与依赖影响提示、独立 Discussion 上下文、桌面端 Chat + Context Panel 双栏、可调整/收起 Panel、主流 Chat 交互参考，以及不考虑移动端。
- 2026-12-27：Owner 确认 Chat 顶部标题栏采用 Goal 名称 / Goal 与 Subject 层级展示；对象切换仍由右侧 Context Panel 负责。
