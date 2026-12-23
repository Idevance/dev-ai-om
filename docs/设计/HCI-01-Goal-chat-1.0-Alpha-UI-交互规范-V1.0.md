# HCI-01 Goal-chat 1.0 Alpha — UI 交互规范 V1.0

- 日期：2026-12-22
- 状态：**OWNER-CONFIRMED UI INTERACTION SPECIFICATION — IMPLEMENTATION AUTHORIZATION NOT INCLUDED**
- 适用范围：HCI-01 Goal-chat 1.0 Alpha 的 Goal-chat 内部 UI
- 上位基线：[HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)
- 开发验收依据：[HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)
- 文档性质：产品交互规范；不定义数据库、API 或代码实现

## 1. 文档目的

本文定义 Goal-chat 1.0 Alpha 的用户界面结构、主要交互方式、状态切换和 UI 验收标准。

目标是让用户能够：

1. 通过自然语言开始讨论，不需要预先填写结构化表单。
2. 在讨论中逐步明确 Goal。
3. 根据讨论内容创建和管理多个 Subject。
4. 在不同 Subject 之间切换讨论上下文。
5. 查看当前 Subject 的工作认知、相关领域对象和讨论成果。
6. 由 LLM 协助整理信息，同时保留用户对重要决定的控制权。

本文是上位设计基线和开发交付要求的 UI 交互补充，不取代它们。若涉及 Goal-chat 生命周期、权限、Execution、跨 Subject 发现/采用、Output 交接等本文未完整展开的行为，继续遵循上位基线和开发交付要求。

## 2. 整体 UI 结构

Goal-chat 采用两个主要区域。

### 2.1 Conversation

Conversation 是主要交互区域。

用户通过自然语言与统一 LLM 团队讨论。主要操作优先通过自然语言完成，包括：

- 探索和确认 Goal。
- 讨论 Subject。
- 提出创建 Subject。
- 切换 Subject。
- 修改和保留 Output。
- 查询和引用已有成果。

不要求用户理解内部领域模型或填写复杂表单。

### 2.2 Subject Workspace

Subject Workspace 是辅助信息区域，展示当前 Subject 的结构化工作信息。它不是第二条 Conversation。

Workspace 包含三个 Tab：

1. Overview
2. Domain Context
3. Outputs

三个 Tab 均对应当前 Subject。切换 Subject 时，Workspace 同步切换。

### 2.3 本文范围之外

本文不定义应用主菜单、应用全局 Header、全局页面布局、登录与账号管理、CUT 管理界面、通用任务看板或完整 DDD 编辑器。

## 3. Goal-chat 初始状态

### 3.1 进入方式

用户进入 Goal-chat 时，只展示 Goal-chat 对话区域。此时不要求用户填写 Goal、Subject、Project、执行参数或其他结构化信息。

允许对话内容为空。

### 3.2 初始交互

用户可以直接输入想法、问题或目标。LLM 通过自然语言讨论逐步理解用户意图。

LLM 可以提出澄清问题、整理用户表达、识别可能的 Goal，并识别可能需要独立讨论的 Subject。

### 3.3 Goal 展示与确认

Goal 是讨论中逐步形成的目标。

LLM 可以展示 Goal 草稿，但不得将普通对话认可直接视为正式确认。用户明确确认后，Goal 才进入 Confirmed 状态。用户修改已确认 Goal 后，按照领域规则重新进入 Pending。

Goal 可以随时在对话中继续讨论和修改。Goal 确认不结束 Goal-chat，也不自动触发开发任务或 CUT。

## 4. Goal Header

当第一个 Subject 被用户确认后，界面进入 Subject 工作区。Goal 信息从初始讨论区域收缩到顶部 Header。

### 4.1 展示内容

顶部展示简洁的 Goal 信息：

- Goal 标题。
- 必要的简短描述。
- 返回 Goal 主讨论上下文的交互入口。

不在顶部重复展示完整 Goal 内容。

### 4.2 返回行为

用户点击 Goal Header 后，返回 Root Subject 对应的 Goal 主讨论上下文。

返回后：

- Conversation 显示 Root Subject 的可见历史。
- Workspace 显示 Root Subject 的信息。
- 输入框使用 Root Subject 上下文。
- 不创建新的 Conversation。

用户可以随时返回 Goal 主讨论。

## 5. Subject 交互

### 5.1 Subject 的基本定义

Subject 表示围绕一个问题或决策主题展开的独立探索上下文及其边界，不是任务、最终方案或可发布成果。

**ParentSubject 表达待解决的问题/决策主题；ChildSubject 表达针对该问题的一种独立解决手段或候选方案方向。** 同一个 ParentSubject 可以派生多个 ChildSubject，代表不同解法，而不是把问题拆成多个子任务。ChildSubject 也可以继续派生新的候选方向。

不同 ChildSubject 派生后相互隔离：各自的后续讨论、结论、工作认知和 Outputs 不会自动共享或影响彼此，也不会自动回写 ParentSubject。派生只继承 ForkMessageId（含）之前按 lineage 可见的讨论上下文。

如果用户希望组合两个方向的部分能力，必须由用户主动完成：自行复制需要的内容，或重新描述组合方案并创建一个新的 Subject。系统不得自动合并、同步或推断组合方案。

最终通常由用户从候选方向中选择一个采用；不要求 ParentSubject 汇总所有方向，也不设置自动评分、自动胜出或 Subject 胜出状态。其他方向保留为探索记录。

Subject 创建确认只代表用户同意创建该探索上下文，不代表确认方案正确、完成、批准或发布。Subject 没有 Confirmed / Approved / Published 生命周期。ParentSubject 不要求形成最终 Output；Output 保留也不等于方案胜出或正式采纳。

Subject 不是独立 Conversation，也不需要独立消息存储。多个 Subject 共用同一个 MainConversation。

Subject 之间通过 ParentSubjectId 和 ForkMessageId 表达派生关系。不建立独立 Branch 实体。

### 5.2 第一个 Subject

后台在自然语言讨论开始时建立 Root Subject。UI 不要求用户看到或操作这个内部创建过程。

当讨论逐渐形成明确主题时，LLM 可以提出第一个 Subject 的标题和描述。用户确认后：

- 确定 Root Subject 的可见标题和描述。
- 进入 Subject 工作区。
- 显示 Goal Header。
- 显示 Subject Workspace。

第一个可见 Subject 就是 Root Subject，不额外创建第二个 Subject。

Root Subject 的内部初始化与用户确认其可见主题是两个不同阶段。

### 5.3 创建其他 Subject

用户讨论过程中可能出现新的独立主题。LLM 可以主动建议创建 Subject。

示例：

> 这个问题与当前讨论相关，但似乎值得单独讨论。我建议创建一个新的 Subject：数据权限模型。是否创建？

用户可以确认创建、暂不创建、继续讨论，或修改建议的标题和描述。

创建 Subject 必须得到用户明确确认。LLM 不得仅凭自己判断自动创建新的 Subject。

### 5.4 创建后的行为

用户确认创建后：

1. 系统创建新的 Subject，并保存 ParentSubjectId 和 ForkMessageId。
2. 创建成功后，系统明确询问用户是否现在切换到新 Subject。
3. 用户选择切换时，Conversation、输入框和 Subject Workspace 同步切换到新 Subject。
4. 用户选择暂不切换时，继续留在原 Subject；新 Subject 仍然保留，可之后从导航进入。

系统不得在用户作出切换选择前自动切换。创建 Subject 只确认创建新的探索上下文，不代表方案正确、成熟、完成、获批或用户决定立即转移讨论。

### 5.5 Subject 导航

Subject 导航应表达 Subject 之间的父子层级，推荐采用轻量级树形列表。

每个 Subject 至少显示标题。当前 Subject 应有清晰的选中状态。

不需要独立 Branch 管理器、复杂关系图编辑器、拖拽式分支管理或强制性的 Subject 分类系统。

## 6. Subject 上下文切换

### 6.1 切换行为

用户选择另一个 Subject 后，系统切换当前讨论上下文。切换时同步更新：

1. Conversation 消息列表。
2. 输入框上下文。
3. Subject Workspace。
4. 当前 Subject 标识。

### 6.2 消息历史

Subject 之间共用一个 MainConversation。切换 Subject 不是切换独立数据库 Conversation。

消息可见性遵守 Subject lineage 和 ForkMessageId 规则。

例如，Subject A 有消息 M1 → M2 → M3 → M4；Subject B 从 M2 派生。则 B 可见 M1、M2 以及 B 自己的后续消息，不可见 A 在 M2 后的 M3、M4。

消息正文不复制。

所有可见性由服务端保证，不能只依靠前端过滤。

### 6.3 已开始的 Execution

Subject 切换不得改变已经开始的 Execution 上下文。

Execution 继续使用开始时绑定的 SourceSubjectId 和可见历史边界。最终回复仍归属于原始 Subject。

### 6.4 Subject 状态

当前 Subject 与 Subject 的 Active / Inactive 状态是不同概念。

切换 Subject 不自动改变其 Active / Inactive 状态。

## 7. Subject Workspace

Workspace 只展示当前 Subject 的信息。

### 7.1 Overview

展示当前 Subject 的基本工作信息：

- 讨论目的。
- 讨论范围。
- 当前状态。
- 已形成的主要结论。
- 尚未解决的问题。

保持简洁。不重复展示 Domain Context 和 Outputs 的详细内容。

### 7.2 Domain Context

Domain Context 是独立 Tab，包含两个主要信息区域。

#### A. Subject 工作认知

展示当前 Subject 的持续工作认知。

数据来源为 Subject cognition_digest 及其后续工作认知内容。

展示规则：

- 默认展示摘要。
- 用户可以展开查看完整内容。
- 允许用户主动刷新。
- 明确标识这是 LLM 维护的工作认知。
- 不得将其表述为正式领域权威对象。

#### B. 相关领域对象

展示当前 Subject 讨论涉及的正式领域对象。正式对象由外部权威领域维护。

展示规则：

- 默认展示对象摘要。
- 用户点击后可以查看完整对象详情。
- 标明对象所属权威领域，例如 KB、PC 或 ProjC。
- 保持对象来源和身份可追溯。
- 不在 Goal-chat 中创建第二份正式领域对象。
- 不通过此界面直接修改正式领域对象。

没有相关对象时，明确显示暂无相关领域对象。

不得根据 cognition_digest 自行猜测或生成正式对象关联。

#### C. 刷新与比较

用户可以主动刷新当前 Subject 的领域工作认知。

刷新行为：

1. 获取相关权威对象的当前信息。
2. 比较权威对象版本与 Subject 工作认知。
3. 更新 Subject 工作认知。
4. 提示受到影响的认知内容。
5. 供用户查看刷新结果。

刷新不等于正式 Domain Change。刷新不得直接修改权威领域对象。

如果后端无法提供对象引用、权威版本或比较结果，前端不得自行推断并伪造刷新结果。

### 7.3 Outputs

Outputs Tab 展示当前 Subject 可用的已保留 Discussion Outputs。

列表显示标题、简短摘要、来源 Subject 和必要的成熟度提示。

用户可以点击查看完整内容及相关 Message 来源。

交互规则：

- LLM 可以主动提出 Output 草稿。
- 用户明确要求保留或确认后才持久化。
- 用户可以在 Conversation 中自然语言修改 Output。
- 修改后保留原始来源关系。
- 查看和引用 Output 不代表采纳。
- 用户明确采纳后，才可以作为当前 Subject 的已接受结论或决定。

只显示当前 Subject 自身形成的 Outputs，以及通过既有授权流程明确提供给当前 Subject 的 Outputs。

不得因为两个 Subject 属于同一个 Goal-chat 就自动展示彼此的所有 Outputs。Subject 派生不自动复制 Outputs。

Alpha 不建立独立知识库页面。

## 8. Conversation 与 Workspace 的关系

Conversation 是主要交互入口。Workspace 是当前 Subject 的信息展示区域。

两者必须保持一致：

- Conversation 当前上下文为哪个 Subject，Workspace 就展示哪个 Subject。
- 用户切换 Subject 后，两个区域同步更新。
- 用户返回 Root Subject 后，Workspace 同步返回 Root Subject。
- 查看 Output 详情不改变当前 Subject。
- 查看 Domain Object 详情不改变当前 Subject。
- 在讨论中提出创建 Subject 不改变当前 Subject。

Workspace 不应独立维护另一套 Subject 上下文。

## 9. 主要用户旅程

### Journey A：开始 Goal-chat

1. 用户进入 Goal-chat。
2. 界面只展示 Conversation。
3. 用户自然语言开始讨论。
4. LLM 逐步理解用户意图。
5. LLM 提出 Goal 草稿。
6. 用户确认或继续修改 Goal。

验收：不要求用户预先填写结构化表单。

### Journey B：进入第一个 Subject

1. 讨论逐步形成明确主题。
2. LLM 提出第一个 Subject 建议。
3. 用户确认。
4. Root Subject 的可见标题和描述得到确定。
5. Goal 信息收缩到顶部 Header。
6. Subject Workspace 出现。
7. Conversation 继续使用 Root Subject 上下文。

验收：不额外创建第二个 Root Subject 或独立 Conversation。

### Journey C：创建其他 Subject

1. 用户在当前 Subject 中讨论。
2. LLM 识别到另一个值得独立讨论的主题。
3. LLM 提出创建 Subject 建议。
4. 用户确认。
5. 新 Subject 创建成功。
6. 系统询问用户是否现在切换到新 Subject。
7. 用户选择切换时，Conversation、输入框和 Workspace 同步切换；选择暂不切换时，留在原 Subject，新 Subject 仍然保留。

验收：未经用户确认不得创建；创建成功后必须询问是否切换，不得自动切换；两种选择结果均正确执行。

### Journey D：切换 Subject

1. 用户打开 Subject 导航。
2. 用户选择另一个 Subject。
3. Conversation 加载目标 Subject 可见历史。
4. 输入框切换上下文。
5. Workspace 同步切换。
6. 用户继续讨论。

验收：不得加载不可见的祖先后续消息，不得复制原始消息。

### Journey E：查看 Domain Context

1. 用户打开 Domain Context。
2. 查看 Subject 工作认知。
3. 查看相关正式领域对象。
4. 点击对象查看详情。
5. 用户主动要求刷新。
6. 系统比较权威对象和工作认知。
7. 展示受影响内容。

验收：正式领域对象和 Subject 工作认知的权威边界始终明确。

### Journey F：形成 Output

1. LLM 识别可能值得保留的讨论成果。
2. LLM 提出 Output 草稿。
3. 用户修改或确认。
4. 用户明确要求保留。
5. Output 出现在当前 Subject Workspace。
6. 用户可以之后引用或查看。

验收：LLM 提出草稿不自动产生持久 Output。

## 10. UI 状态与信息一致性

| 信息 | 归属或上下文 |
|---|---|
| Goal | Goal-chat |
| MainConversation | Goal-chat |
| Message | MainConversation，并关联 Subject |
| CurrentSubject | Goal-chat 当前上下文 |
| Overview | 当前 Subject |
| Subject 工作认知 | 当前 Subject |
| 相关正式领域对象 | 当前 Subject 的讨论关联 |
| Outputs | Goal-chat 所有，记录来源 Subject；Workspace 按可见范围展示 |

不得混淆：

- Goal-chat 状态与 Subject 状态。
- Subject 当前选中状态与 Subject Active / Inactive。
- Subject 工作认知与正式领域对象。
- Output 保留与 Output 采纳。
- Subject 切换与 Conversation 切换。

## 11. Alpha 明确不做

1. 多条独立 Subject Conversation。
2. 独立 Branch 实体。
3. 完整 DDD 编辑器。
4. 自动修改正式领域对象。
5. CUT 生命周期管理。
6. 独立知识库页面。
7. 通用任务看板。
8. 复杂关系图编辑器。
9. 通用 Agent 管理界面。
10. 复杂表单驱动的 Goal-chat。
11. 自动创建 Subject。
12. 自动采纳 Output。
13. 将所有 Subject Outputs 自动注入当前上下文。

Goal-chat 生命周期、Completed / Cancelled、跨 Subject / Goal-chat 发现与采用、交接等其他 Alpha 约束仍由上位设计基线和开发交付要求约束，不因本节未重复列出而被排除。

## 12. UI 验收标准

### AC-UI-01 初始进入

Given 用户第一次进入 Goal-chat，

When 页面加载，

Then 只显示主要 Conversation 交互，不要求填写 Goal 或 Subject 表单。

### AC-UI-02 Goal 逐步确认

Given 用户正在讨论目标，

When LLM 提出 Goal，

Then 用户可以查看、修改和明确确认，不将普通认可视为确认。

### AC-UI-03 第一个 Subject

Given 用户尚未进入 Subject 工作区，

When 用户确认第一个 Subject，

Then 确认 Root Subject 的可见主题，并进入 Subject 工作区，不额外创建第二个 Subject。

### AC-UI-04 Goal 返回

Given 用户正在其他 Subject 中讨论，

When 用户点击 Goal Header，

Then 返回 Root Subject 的可见讨论历史和 Workspace 上下文。

### AC-UI-05 Subject 创建

Given 用户正在讨论一个 Subject，

When LLM 提出创建另一个 Subject，

Then 必须经过用户明确确认才创建。

### AC-UI-06 创建成功后询问是否切换

Given 用户确认创建新 Subject，

When 创建成功，

Then 系统询问用户是否现在切换到新 Subject；用户选择切换时 Conversation、输入框和 Workspace 同步切换，用户选择暂不切换时保持原 Subject；新 Subject 在两种情况下均保留。

### AC-UI-07 Subject 切换

Given 用户选择另一个 Subject，

When 上下文切换完成，

Then Conversation、输入框和 Workspace 同步更新。

### AC-UI-08 Subject 历史隔离

Given Subject B 从 Subject A 的某条消息派生，

When 用户进入 B，

Then 只显示 B 按 Fork 规则可见的历史，不展示 A 在 Fork 之后的消息。

### AC-UI-09 Domain Context 权威区分

Given 用户打开 Domain Context，

When 查看 Subject 工作认知和正式领域对象，

Then 两者权威属性清楚区分。

### AC-UI-10 正式对象详情

Given 当前 Subject 存在相关正式领域对象，

When 用户点击对象，

Then 查看对象完整详情及权威来源，不修改正式对象。

### AC-UI-11 刷新比较

Given 用户主动刷新 Domain Context，

When 刷新完成，

Then 显示权威版本与 Subject 工作认知的比较结果及受影响内容，不修改正式领域对象。

### AC-UI-12 Outputs 范围

Given 当前 Subject 有已保留 Outputs，

When 用户打开 Outputs，

Then 只展示当前 Subject 自身形成或通过授权流程明确提供给当前 Subject 的 Outputs。

### AC-UI-13 Output 保留

Given LLM 提出 Output 草稿，

When 用户没有明确要求保留，

Then 不创建持久 Output。

### AC-UI-14 Output 采纳

Given 用户查看或引用一个 Output，

When 用户尚未明确采纳，

Then 不将其表述为当前 Subject 已接受的决定。

### AC-UI-15 Workspace 上下文一致

Given 用户在不同 Subject 之间切换，

When Workspace 更新，

Then 不得残留上一个 Subject 的信息。

## 13. 后端与前端依赖边界

本规范不要求前端自行推断领域数据。以下信息必须由后端提供相应的数据和行为支持：

1. 当前 Subject 身份及可见历史。
2. Subject 父子关系和 Fork 边界。
3. Subject 工作认知。
4. 当前 Subject 相关正式领域对象及权威来源。
5. 正式对象详情和版本信息。
6. 刷新比较结果及受影响内容。
7. 当前 Subject 可见的 Outputs。
8. Subject 创建和切换结果。

特别说明：现有 Workspace API 已能提供部分 Workspace 信息，但正式领域对象引用、详情和刷新比较结果仍需要明确的数据契约。

前端不得通过解析 cognition_digest 猜测正式领域对象关系。

如果某项能力尚未由后端提供，必须标记为依赖或未实现状态，不得伪造成功结果。

## 14. 设计与实施约束

### 设计团队

Figma 设计只针对 Goal-chat 内部 UI。

应优先覆盖：

- 初始 Goal-chat。
- 第一个 Subject 确认后的工作区。
- Subject 创建确认。
- Subject 导航和切换。
- 三个 Workspace Tab。
- Domain Context 详情和刷新结果。
- Outputs 列表及详情。

不重新设计应用全局布局。

### 开发团队

开发团队依据本规范和正式领域/API 契约实现。

不得擅自改变已确认的产品交互；不得重新建立 per-Subject Conversation 或 Branch 实体；不得通过前端猜测消息可见性；不得将 Subject 工作认知当作正式领域对象；不得将 LLM 建议直接变成用户确认行为。

如实现需要改变上述产品行为，应先提交产品设计变更。

## 15. 文档状态与后续工作

本文已由 Owner 确认，作为 HCI-01 Goal-chat 1.0 Alpha 的 UI 交互规范。

后续设计和开发工作仍须遵循仓库治理规则、上位设计基线和开发交付要求。本文确认不自动授权 Figma 设计任务、API/数据库变更、代码实施或部署；相关工作按各自任务和授权流程推进。



## 16. Subject 方案探索语义补充（2026-12-22）

- ParentSubject 是待解决的问题/决策主题；ChildSubject 是针对同一问题的一种独立解决方案探索方向，不是任务拆分。
- 同一 ParentSubject 可有多个候选 ChildSubject。各 ChildSubject 派生后相互隔离，不自动共享或影响彼此。
- 用户组合不同方向时，必须主动复制内容或重新描述方案并创建新 Subject；系统不自动合并、同步或综合。
- 最终方案由用户选择，通常一个方向胜出；不建立自动评分/胜出机制，也不增加 Subject 胜出状态。
- Subject 创建确认不是方案确认；Subject 不存在确认、批准、完成或发布生命周期。ParentSubject 不要求形成最终 Output。
- UI 应突出当前 Subject 的标题；在 Child 状态下，Conversation 导航区域只显示可点击的实际 ParentSubject 入口，不重复显示当前 Child 标题。多层派生时 Parent 入口必须指向直接父 Subject。
