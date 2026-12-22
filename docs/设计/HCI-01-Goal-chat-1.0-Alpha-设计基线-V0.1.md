# HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1

- 日期：2026-12-20
- 状态：**AI-APPROVED WITH CONDITIONS — DELEGATED DESIGN-REVIEW AUTHORITY; IMPLEMENTATION NOT AUTHORIZED**
- 任务：DEV-TASK-093（In Progress；bounded design/documentation authorized）
- 适用范围：HCI-01 Goal-chat 1.0 Alpha
- 设计原则：自然语言优先、LLM 主动结构化、用户掌握重要决定、最小闭环、独立领域建模
- 本文作用：统一当前 Goal-chat 设计的规范性结论、文档优先级、Alpha 范围和验收场景。本文不是 schema/API 规格，不代表实现完成或实现授权。

## 1. 设计结论摘要

Goal-chat 是用户与固定 LLM 软件团队围绕 Idea / 问题 / 目标开展自然语言讨论的独立工作空间。用户不需要预先填写 Goal、Subject、Project 归属或执行参数；LLM 根据讨论逐步理解和结构化，并在需要用户作出重要决定时提出清晰建议。

1.0 Alpha 采用以下最小模型：

- 一个 Goal-chat 聚合根；
- 一个且仅一个 MainConversation；
- 一份唯一、追加式的原始 Message 历史；
- 多个 Subject，使用 ParentSubjectId / ForkMessageId 表达派生，不建立 Branch 实体；
- 零个或多个 Goal；
- 一个 CurrentSubjectId；
- 一条用户消息触发一个 Execution；Execution 由 Team Lead 组织，最终最多追加一条团队回复；
- 每次实际模型调用有独立、不可变的 Context Manifest；
- Goal-chat Completed 后，用户选择成果，Goal-chat 交接认知变更候选材料给 AI-PM；AI-PM 创建并拥有正式 CUT。
- 讨论过程中可逐步形成并保留 Discussion Outputs；其保留独立于 Goal-chat 最终状态，且不自动代表采纳或交接。

Goal-chat **独立建模，不采用 AI-PM 既有 Conversation 业务实现作为领域或运行时基础**。不迁移旧 Conversation 状态机、消息上下文假设、History Loader、Response Envelope 或旧交互业务流程。通用技术能力是否可复用，必须另行独立评估；本基线不以复用旧实现为前提，也不把复用作为 Alpha 的必要条件。

## 2. 规范性决策

### 2.1 Goal-chat 与生命周期

- Goal-chat 是讨论空间，不是正式 Goal、Task、Requirement 或 CUT。
- Goal-chat 状态只有 Active / Completed / Cancelled。
- 只有用户可以确认 Completed 或 Cancelled；LLM 只能建议。
- Completed / Cancelled 是终态，不重新打开；继续探索应创建新 Goal-chat，可选择引用旧成果或历史。
- Cancelled 保留历史及此前已明确保留的 Discussion Outputs；不要求整理最终交接包、不提交候选材料、不创建后继开发对象。
- Completed 后可以继续整理成果；用户可以选择零项或多项 Outputs 用于交接。Completed 不强制创建 Goal、CUT 或正式认知变更。

### 2.2 Goal

Goal 是 Goal-chat 内部逐步识别的目标，不是正式 Product Goal / Project Goal。

固定五字段：Title、Description、Background、Expected Outcome、Status。字段可空；Status 为 Pending / Confirmed。

- LLM 可以识别、整理和提出修改建议；只有用户明确确认才成为 Confirmed。
- 用户修改已确认 Goal 后回到 Pending。
- 普通对话认可不等于 Goal 确认。
- Goal 确认不结束 Goal-chat，不触发 CUT 或开发 Task。
- 不增加 Scope、Acceptance Criteria、Requirements、Tasks 等字段。

### 2.3 Subject 与上下文

Subject 是围绕一个问题或决策主题展开探索的上下文及其边界，不是任务、Conversation、独立 Branch，也不是最终解决方案或可发布成果。

**Subject 派生表达的是解决方案探索方向，而不是任务拆分。** ParentSubject 承载待解决的问题/决策主题；从 ParentSubject 派生的每个 ChildSubject，代表针对同一问题的一种独立解决手段、候选方案或探索方向。一个 ParentSubject 可以派生多个 ChildSubject；ChildSubject 也可以继续派生，形成多层方案探索。

- 不同 ChildSubject 相互隔离：一个 ChildSubject 的后续消息、结论、工作认知、Outputs 或能力不会自动传播到另一个 ChildSubject，也不会反向改变 ParentSubject。
- 派生只继承 ForkMessageId（含）之前按 lineage 可见的讨论上下文；派生之后各方向独立演进。
- 方案之间的比较、借鉴或组合必须由用户主动发起。若用户希望组合 Subject A 与 Subject B 的部分能力，用户可以自行复制所需内容，或在当前上下文重新描述组合方案并创建新的 Subject；系统不得自动合并、同步或让来源 Subject 相互影响。
- ParentSubject 不承担汇总、合并或收敛所有 ChildSubject 的职责。用户最终可以选择一个方向作为采用方案；通常一个问题最终只有一个方向胜出，但不设置自动胜出机制，也不要求在 Subject 上维护胜出状态。
- Subject 创建确认只确认创建这个探索上下文，不确认其中方案正确、成熟、完成或获批。Subject 不存在 Confirmed、Approved、Published 等生命周期状态；Subject 也不是发布单位。
- ParentSubject 即使派生出多个 ChildSubject，仍可保留为问题及探索来源上下文；不要求 ParentSubject 形成最终 Output。任何 Subject 均可形成值得保留的讨论材料，但 Output 保留不等于方案胜出、正式采纳或发布。

- 最小业务字段：Title、Description、Status（Active / Inactive）；派生关系使用 ParentSubjectId 与 ForkMessageId。
- 根 Subject 的 ParentSubjectId / ForkMessageId 均为空；派生 Subject 两者同时存在。
- 初始 Root Subject 由系统在自然语言讨论开始时自动建立，不要求用户填写或确认内部字段。
- 用户提出新的探索方向时，LLM 识别并提出 Subject 派生建议；Subject 的创建、派生和切换由用户决定。不同方案方向不通过系统拆分或合并 Subject 来处理；组合方向由用户主动整理内容并创建新的 Subject。
- Current Subject 与 Subject.Status 分离；切换不自动改变 Active / Inactive。
- Subject 总数超过 20 时，Team Lead 提议拆分 Goal-chat；20 是提醒阈值，不是硬限制。
- Subject.Parent 表达派生关系；不建立 Branch 实体。

### 2.4 Message 与派生可见性

- MainConversation 是 Goal-chat 唯一主要消息流。
- 原始 Message 只保存一份，追加时固定 MessageId、Sequence、MainConversationId 和 SubjectId。
- Sequence 在 MainConversation 内严格递增、唯一、不可重用；时间戳和随机 ID 不承担因果排序。
- 子 Subject 继承 Parent 在 ForkMessageId（含）之前的可见历史，并递归遵循祖先 Fork 边界；子 Subject 不可见 Parent 在 Fork 之后的消息。
- 派生后各 Subject 独立演进；不复制消息正文，不自动传播后续消息。
- ForkMessageId 必须属于 Parent 当时可见历史，且有可靠顺序依据。
- 所有读取、分页、LLM 上下文、工具上下文和执行恢复必须遵守同一服务端可见性规则；不能只靠 UI 过滤。

### 2.5 跨 Subject 引用与采用

- 切换 Subject 对 LLM 是真正的上下文切换；默认只使用当前 Subject 的可见历史。
- 跨 Subject 默认只通过来源 Subject 的 Public Outputs 发现、读取和引用；不默认扫描或读取其 Private Cognition。只有 Public Output 明确要求进一步调查，或影响分析确实需要深入核查时，才进入受权限和用户确认约束的显式调查流程。
- 其他 Subject 的内容按需引用，不自动把其全部历史并入当前上下文。
- 引用不复制正文、不改变来源、不代表当前 Subject 已接受该观点。
- 不要求每次内部查阅都创建正式引用；只有实际影响判断、结论或用户要求保留时才建立来源引用。
- 发现、读取、深入调查或引用都不等于采用。将来源观点作为当前 Subject 的已接受结论或决定，必须遵守 Explicit Adoption 并由用户明确确认。
- 每次跨 Subject 使用前是否都需要用户确认，或是否允许预先授权某类使用，仍是明确的后续决策；Alpha 不得假设已存在 blanket approval。只允许使用当前主体有权读取的材料。

### 2.6 Subject Workspace 与工作认知

1.0 Alpha 的交互工作区采用 Chat + Subject Workspace 的双区域方向：

- Chat 是用户与统一 LLM 团队的自然语言讨论界面。
- Subject Workspace 展示当前 Subject 的持续工作认知和相关领域对象；它不是第二条 Conversation。
- DDD 对象默认展示摘要；用户点击对象可查看完整 Domain Object 详情。
- Subject 不拥有 Domain Object，也不成为正式 Domain Object 的第二权威。正式 Domain Object 仍由其权威领域维护。
- LLM 在讨论过程中持续、增量地维护当前 Subject 的领域工作认知；工作认知可保留理解当前问题所需的完整对象内容，而不只是对象 ID/引用，但不得冒充权威定义。
- 讨论历史是来源与追溯记录，不要求每轮把全部历史加载进模型上下文。当前执行按任务相关性组装必要、相关和可发现上下文。
- 用户可以主动刷新当前 DDD 设计。刷新比较权威对象版本与 Subject 工作认知，更新工作认知并定位受影响的认知项供复核；Refresh 不等于正式 Domain Change，也不授权修改权威对象。
- 本阶段只固定上述交互和权威边界，不定义 Subject cognition 的物理 schema、完整 DDD 编辑器或自动同步算法。

### 2.6 团队协作

固定八个职责角色：Team Lead、Product Manager、Business Analyst、UX Designer、UI / Visual Designer、Software Architect、Technical Lead、QA Engineer。

- 角色是职责契约，不代表八个独立运行时 Agent。
- Team Lead 统一协调、控制节奏、按需选择专业角色并形成一条团队回复。
- 专业角色可以主动提出问题、挑战判断和表达分歧；不要求每轮全部发言。
- 用户拥有最终方向和取舍权；团队不得迎合错误事实，也不得代替用户决定。
- 回复区分事实、推测、假设、未知、建议和用户决定。
- 用户只面对统一团队界面，不需要管理 Agent 或工作流。

### 2.7 Execution 与模型/工具

- 一条需要团队处理的用户 Message 对应一个 Execution；一个 Execution 绑定唯一源用户消息和源 Subject。
- 用户消息与 Execution 建立具有原子接受语义；重试不产生重复消息或执行。
- Execution 状态：Queued / Running / Completed / Failed / Cancelled。
- Completed 表示唯一最终团队回复已成功追加；一个 Execution 最多一条最终团队回复。
- 执行开始时固定 SourceSubjectId 和可见历史边界；Subject 切换不得改变已开始执行的上下文。
- 每次实际模型调用创建独立 Model Execution 和不可变 Context Manifest；Manifest 记录实际输入来源、顺序和必要转换。
- LLM 提出的工具调用意图不是授权。服务端必须独立验证工具能力、资源授权、操作授权和必要用户确认。
- Goal-chat Completed / Cancelled 后，异步 Worker 不得再写入讨论历史；终态 fencing 与最终写入必须有权威一致性边界。

### 2.8 Product / Project 归属与授权

- 每个 Goal-chat 只有一个 Owner Scope：默认 Product；只有主要目标明确属于唯一 Project 时才归属 Project。
- Owner Scope、Work Scope 和 Authorization 是三个不同概念。
- Product-scoped Goal-chat 可以涉及多个 Project；关联 Project 不自动可读或可写。
- Product / Project 身份与权限由各自权威领域提供；授权不可验证时 fail closed，不伪造身份或静默降级。
- V1 是单一用户与固定 LLM 团队的交互模型；不引入通用多人 ACL。

### 2.9 Cognition 候选材料与 CUT

- Goal-chat Completed 且用户选择成果后，Goal-chat 整理认知变更候选材料和来源关系。
- 候选材料不是 CUT，不拥有 CUT ID、状态或生命周期。
- 一个交接包可含零项或多项候选材料；候选材料与正式 CUT 不要求一对一。
- AI-PM 接收并持久化候选材料后，负责创建零条、一条或多条正式 CUT 草案，并拥有 CUT 身份、生命周期、用户逐条确认、冻结、digest、分发和结果跟踪。
- Cognition 定义 CUT DTO 结构与语义；KB / PC / ProjC 独立消费。
- 用户在 Goal-chat 选择成果，不等于用户确认 CUT。CUT 的权威确认必须由 AI-PM 记录。
- 1.0 Alpha 不设计自动拆分/合并算法、通用规则引擎或第二套 CUT workflow；不确定时优先少拆，由用户在正式 CUT Review 中判断。
- Goal-chat 不等待 CUT 消费完成，也不镜像 CUT 状态。


### 2.10 Discussion Outputs（讨论成果）

- Discussion Output 是用户与 LLM 在讨论过程中有意整理并保留的、可独立理解和复用的认知成果；它不是每条 Message 的副本，也不是正式 Domain Object、Goal、CUT 或 Task。
- LLM 可以在讨论过程中识别并起草有价值的 Output；用户可以修改、要求保留或确认。无需等到 Goal-chat Completed 才能形成。
- Alpha 只要求最小语义：标题、内容/摘要、来源 Subject 和相关源 Message 引用。物理 schema 不在本基线冻结。
- Output 可以记录整理成熟度（例如草稿/已确认），但成熟度不等于正式采纳或决策批准。
- 已明确保留的 Outputs 不因 Goal-chat Completed 或 Cancelled 而删除。Cancelled 不触发最终交接；此前未保留的临时草稿不要求转成独立成果。
- 被否定的方案、反例和否定原因也可以保留；保留只代表有参考价值，不代表认可。
- 保留、跨 Subject/Goal-chat 引用、Explicit Adoption 和 Candidate Handoff 是四种独立行为。引用不等于采纳；采纳不等于授权交接。
- 跨 Subject/Goal-chat 发现和引用仍遵守既有可见性及授权规则。Candidate Intake / CUT / Task 权威边界不变。
- Alpha 不引入通用知识库、复杂版本管理、自动分类或额外审批工作流。


### 2.11 Discussion Output 的 Workspace 交互

- Discussion Outputs 使用既有 Chat + Subject Workspace 双区域，不增加独立知识库页面或第二条 Conversation。
- Chat 是形成和修改 Output 的主要交互面。LLM 发现潜在有价值内容时，可以说明保留理由并提出简洁草稿；用户可自然语言要求修改、保留、暂不保留或继续讨论。
- LLM 提出草稿不等于持久保留；只有用户明确要求保留或明确确认后，才形成持久 Output。未保留草稿无需出现在 Workspace。
- Subject Workspace 提供轻量“讨论成果”区域，只列出当前 Subject 可见/可用的已保留 Outputs；列表项显示标题、简短摘要、来源 Subject 和必要的成熟度提示。完整内容及相关 Message 来源按需查看。
- 用户可在 Chat 中自然语言修改 Output。修改后的内容仍保留原始来源关系；Alpha 不要求完整版本历史 UI。
- 用户可要求 LLM 在当前讨论中引用 Output；不得默认把所有 Outputs 注入每次上下文，且跨 Subject / Goal-chat 使用仍受现有可见性和授权规则约束。
- 将 Output 作为当前 Subject 已接受结论或决定，必须是用户明确意图；意图不明确时 LLM 应说明采纳对象并请求确认。查看、保留、修改或引用都不代表采纳。
- Candidate Handoff 的 Output 选择只出现在用户主动确认 Goal-chat Completed 后的交接流程中；用户可选择零项或多项。Active / Cancelled 不呈现或触发正式交接；选择材料不等于确认 CUT。
- 空状态保持低干扰，不要求用户创建 Output。Alpha 不增加文件夹、标签、评分、强制分类、复杂筛选、批量管理或独立知识库导航。


### 2.12 Discussion Output 归属与生命周期

- 每个已保留 Discussion Output 归属于且仅归属于一个 Goal-chat；不建立全局独立所有权。
- 来源 Subject 记录 Output 形成时的讨论上下文及来源，不是 Output owner，也不决定 Output 生命周期。
- Subject Active/Inactive、切换、派生、拆分或合并不转移、复制或删除既有 Outputs。
- Goal-chat Completed / Cancelled 后，已明确保留的 Outputs 继续存在；Cancelled 仍不允许 Candidate Handoff。
- 跨 Subject / Goal-chat 复用采用受权限约束的引用；引用不复制正文、不转移所有权、不自动授予访问权限，也不代表采纳。
- 若当前讨论形成实质不同的新综合成果，且用户明确要求保留，则创建当前 Goal-chat 所有、当前 Subject 为来源的新 Output，并记录来源 Output 引用；不覆盖或修改原 Output。
- Subject fork 只按既有规则继承可见 Message 历史，不自动复制 Outputs。
- 不增加全局知识库、Output 转移/归档状态、级联删除或自动同步机制。

### 2.13 跨 Goal-chat 成果发现与复用

- 用户以自然语言提出发现、回忆、比较或复用旧成果的意图；不要求用户知道 Output / Goal-chat / Subject 内部 ID，也不要求结构化搜索表单。
- LLM 只在当前用户有权发现的 retained Outputs 范围内按需发现；不默认扫描全部历史 Goal-chat，也不把全部 Outputs 注入每次模型上下文。
- “找一下”授权本次发现；用户明确要求“参考/使用”时，授权为该目的本次读取和引用；任何一次请求都不产生 blanket 或未来访问许可。
- 匹配结果说明标题、摘要、来源 Goal-chat/Subject 和匹配理由；多个实质候选且歧义会影响判断时，只提出一个聚焦澄清问题。
- 引用不等于采纳；Explicit Adoption 仍需用户明确确认。新综合成果只有用户明确要求保留才创建新 Output，并保留来源 Output 引用。
- 发现和读取均须由权威权限边界验证；无法验证或无权访问时 fail closed，不泄露受限内容或其存在性。
- Alpha 不建立全局知识库、独立搜索页面、后台订阅、自动推荐、复杂筛选或物理索引设计。


### 2.14 Discussion Output 可见范围与发现/读取边界（DEV-TASK-110）

- Output 的 Goal-chat ownership 不代表该 Goal-chat 内所有 Subject 自动拥有可见权。Subject Workspace 只列出当前 Subject 自身形成的 retained Outputs，以及通过既有授权流程明确引用/提供给当前 Subject 的 Outputs；不得因为 Subject 属于同一 Goal-chat 就自动列出、读取或注入其他 Subject 的全部 Outputs。
- 跨 Subject 默认发现范围仍受 §2.5 的 Public Output 规则约束；跨 Goal-chat 发现还必须通过权威权限系统的 discover/read 检查。“当前用户有权发现”必须同时满足适用的可见性规则和权威授权检查。用户请求只限定本次操作目的，不覆盖可见性或权限。
- “找一下/有没有”只授权本次发现，并只展示完成匹配所需的最小必要信息（例如标题、简短摘要、来源和匹配理由）；不得据此读取完整正文、采纳或交接。
- 用户明确要求“查看详情”时，才在权限允许范围内读取完整详情；明确要求“参考/使用/比较/分析”时，可为该目的在本次请求中读取并引用所需内容。每次发现和读取均须通过权威权限检查；无法验证或无权访问时 fail closed，不泄露受限内容或其存在性。
- 发现、读取和引用不创建持久访问授权，不改变 Output owner，不自动创建当前 Subject 的本地 Output，也不代表 Explicit Adoption。新综合成果仍须由用户明确要求保留，方可创建新的本地 Output 并保留来源引用。
- 本节仅澄清既有逻辑语义；不新增可见性层级、授权机制、索引、实体、状态或 UI 页面。

### AC-35 Workspace 可见范围不等于 Goal-chat 全量范围

**Given** 同一 Goal-chat 中 Subject A 与 Subject B 各自拥有来源于自身讨论的 Outputs，**When** 用户查看 Subject B 的 Workspace，**Then** 默认只列出 B 自身形成的 Outputs；A 的 Output 只有在按授权流程明确引用/提供给 B 后才属于 B 的可用范围，不因 Goal-chat owner 相同而自动展示或注入。

### AC-36 发现与完整读取分离

**Given** 用户只说“找一下/有没有”某项旧成果，**When** LLM 执行发现，**Then** 只使用授权范围内完成匹配所需的最小信息并呈现匹配摘要；不自动读取完整正文、采纳或交接。用户明确要求查看详情或参考/使用/比较/分析后，才按相应目的和权限读取所需内容。

### AC-37 跨上下文发现同时受可见性与授权约束

**Given** 用户请求发现另一 Subject 或 Goal-chat 的 Output，**When** LLM 执行发现或读取，**Then** 跨 Subject 默认遵守 Public Output 规则，跨 Goal-chat 还须通过权威权限检查；用户请求不覆盖可见性或权限，无法验证或无权访问时 fail closed 且不泄露受限内容或其存在性。

## 3. 1.0 Alpha 最小用户旅程

1. 用户用自然语言开始讨论，不填写创建表单。
2. 系统建立 Goal-chat、MainConversation 和初始 Root Subject；默认 Owner Scope 为 Product，只有证据明确时才归属 Project。
3. Team Lead 理解输入并按需组织专业角色；LLM 逐步整理 Goal / Subject 候选。
4. 用户继续讨论、改变想法、切换 Subject 或派生新 Subject；重要 Subject 变更由用户决定。
5. 每条用户消息在当前 Subject 上形成一个 Execution；团队以统一回复回应。
6. 用户可以继续探索，也可以主动取消或完成 Goal-chat。
7. Cancelled：保留历史并结束，不交接正式候选材料。
8. Completed：整理讨论成果，用户选择需要采用的成果；可以不选择任何成果。
9. Goal-chat 将用户选定成果形成候选材料交接包，提交给 AI-PM。
10. AI-PM 受理后创建正式 CUT 草案；用户在 AI-PM CUT workflow 中逐条 Review / 确认。Goal-chat 不管理后续 CUT 生命周期。

## 4. 验收场景（Alpha）

### AC-01 自然语言启动
**Given** 用户只有模糊 Idea，没有完整 Goal 或 Subject 信息。
**When** 用户直接发送自然语言消息。
**Then** Goal-chat 开始讨论；系统自动建立初始 Root Subject；用户无需填写结构化表单。

### AC-02 专业团队统一回复
**Given** 用户提出一个需要多专业判断的问题。
**When** Team Lead 组织按需专业分析。
**Then** 用户收到一条统一团队回复；必要的分歧、依据和不确定性被说明；不强制八个角色逐一发言。

### AC-03 Goal 识别与确认
**Given** 讨论中出现一个可能的目标。
**When** LLM 整理 Goal 候选并向用户呈现。
**Then** Goal 可保留 Pending；只有用户明确确认后成为 Confirmed；Goal 确认不触发 CUT 或结束 Goal-chat。

### AC-04 Subject 派生隔离
**Given** Subject A 有 M1…M4，用户从 M2 派生 Subject B。
**When** A 与 B 分别继续讨论。
**Then** B 可见 M1、M2 及 B 自身消息，不可见 A 在 M2 之后的 M3、M4；消息正文不复制。

### AC-05 Subject 切换与执行固定
**Given** 用户在 Subject A 提交消息并开始 Execution。
**When** 用户切换到 Subject B。
**Then** 已开始的 Execution 仍绑定 A 的 SourceSubjectId 和历史边界；最终回复归属 A；B 的后续消息不会进入该 Execution。

### AC-06 并发追加与幂等
**Given** 用户提交消息时发生网络重试或 Subject 切换竞态。
**When** 服务端处理提交。
**Then** 同一提交最多产生一条 Message 和一个 Execution；过期 Subject 提交被拒绝，不静默写入另一个 Subject。

### AC-07 Goal-chat 取消
**Given** 用户主动取消 Active Goal-chat。
**When** 取消生效。
**Then** Goal-chat 进入 Cancelled 终态，保留历史，不整理正式成果、不提交候选材料、不创建 CUT；迟到 Worker 不得追加讨论消息。

### AC-08 Goal-chat 完成但不交接
**Given** 用户主动完成 Goal-chat。
**When** 用户选择不将任何讨论成果交接。
**Then** Goal-chat 进入 Completed；不创建 CUT，不触发正式 Cognition 变更。

### AC-09 候选材料交接与 CUT 权威
**Given** Goal-chat 已 Completed，用户选择一项或多项成果。
**When** Goal-chat 向 AI-PM 提交候选材料。
**Then** AI-PM 持久化受理材料并返回受理凭据；AI-PM 自行创建零到多条正式 CUT 草案；Goal-chat 不分配 CUT ID 或镜像 CUT 状态。

### AC-10 CUT 确认边界
**Given** AI-PM 已创建正式 CUT 草案。
**When** 用户审阅并确认 CUT。
**Then** AI-PM 保存权威确认记录并冻结内容；Goal-chat 中此前的成果选择不能替代该确认。

### AC-11 跨 Subject 引用
**Given** 当前 Subject 需要参考另一 Subject 的相关成果。
**When** LLM 按需引用该来源。
**Then** 来源身份和必要背景可追溯；不复制原始消息、不自动采用来源观点；需要把来源观点作为当前 Subject 的已接受决定时必须由用户确认。

### AC-13 Subject Workspace 与权威领域对象

**Given** 当前 Subject 正在讨论一个相关 Domain Object，且该对象由外部权威领域维护。
**When** 用户查看 Subject Workspace 或主动刷新 DDD 设计。
**Then** Workspace 默认展示摘要，点击可查看完整对象详情；刷新比较权威版本与 Subject 工作认知并提示受影响内容；不复制出第二份权威对象，也不直接修改正式 Domain Object。

### AC-12 外部资源授权
**Given** Goal-chat 归属 Product，但需要读取某 Project 的资料。
**When** 服务端构建上下文或调用工具。
**Then** 独立验证该 Project 的访问授权；Product 归属不授予隐式访问权；授权不确定时拒绝访问。


### AC-14 讨论中逐步形成成果

**Given** Goal-chat 仍处于 Active，**When** 用户与 LLM 识别并整理一项有价值的认知，**Then** 可以形成独立 Discussion Output，不必等待 Goal-chat Completed。

### AC-15 取消不否决已保留成果

**Given** Active Goal-chat 已有用户明确保留的 Discussion Outputs，**When** 用户取消 Goal-chat，**Then** Goal-chat 进入 Cancelled 且不触发 Candidate Intake，但此前保留的 Outputs 继续存在并可在授权范围内引用。

### AC-16 保留与采纳分离

**Given** 当前 Subject 引用一个 Discussion Output，**When** 用户尚未明确采纳，**Then** 该 Output 不得被表述或写入为当前 Subject 的已接受决定。

### AC-17 完成但不交接

**Given** Goal-chat Completed 且存在多个 Discussion Outputs，**When** 用户选择不交接任何 Output，**Then** Outputs 仍然保留，且不创建 CUT 或正式认知变更。


### AC-18 LLM 建议不自动保存

**Given** LLM 在讨论中识别到有价值内容，**When** LLM 只提出 Output 草稿而用户尚未要求保留，**Then** 不创建持久 Output。

### AC-19 自然语言保留

**Given** Chat 中展示了 Output 草稿，**When** 用户说“保留这个”或表达同等明确意图，**Then** LLM 整理并保留 Output，无需用户填写结构化表单。

### AC-20 Workspace 轻量查看

**Given** 当前 Subject 有已保留 Outputs，**When** 用户查看 Subject Workspace，**Then** 列表展示标题、摘要、来源 Subject 和必要成熟度；完整内容及 Message 来源按需查看。

### AC-21 引用不等于采纳

**Given** 用户要求在当前讨论中参考某 Output，**When** LLM 使用该 Output，**Then** 保留来源身份且不将其自动写为当前 Subject 的已接受结论。

### AC-22 交接只发生在完成流程

**Given** Goal-chat 仍为 Active 或已 Cancelled，**When** 用户查看 Discussion Outputs，**Then** 不提供或触发正式 Candidate Handoff；只有用户主动完成后才进入成果选择。

## 5. 明确不属于 1.0 Alpha

- 复用或迁移 AI-PM 旧 Conversation 业务实现作为 Goal-chat 基础；
- per-Subject Conversation、消息复制或独立 Branch 实体；
- 八个独立运行时 Agent、动态角色扩展或复杂 Agent 编排平台；
- 通用工作流、审批、规则或自动 CUT 拆分/合并引擎；
- 多人类共同编辑和通用 ACL；
- 完整 HTTP / RPC / MCP schema、数据库 schema、迁移、ORM、队列和部署规格；
- Goal-chat 对正式 Product Goal / Project Goal 的自动同步；
- Goal-chat 自己拥有 CUT、Task 或正式认知状态。

## 6. 依赖、未决事项与停止条件

### 6.1 真实外部依赖

- Product Owner Scope 需要正式 Product 身份与可验证授权接口；未就绪时 Product-scoped Goal-chat 不得伪造身份或降级。此依赖不阻止领域语义设计，但阻止相关工程创建/访问路径启用。
- AI-PM 候选材料 Intake 的 wire contract / 实现尚未证实可用；CUT Protocol V1 的行为基线存在，但不能声称端到端已实现。
- Goal-chat 自身的 schema、API、消息存储、执行器和部署均未在本任务范围实现或验证。

### 6.2 保留的设计问题

1. 跨 Subject 内容作为上下文使用时，用户逐次确认与预先授权策略的精确边界；Alpha 默认不自动采用来源观点。
2. Product Domain 与 Goal-chat Owner Scope 的正式身份/授权接口。
3. AI-PM Candidate Intake 的最小 wire contract 和可用性验证（后续独立接口/实现设计）。
4. Goal-chat 对用户可见的取消当前 Execution 与取消整个 Goal-chat 的交互差异。
5. Inactive Subject 与当前执行完成、当前 Subject 切换之间的边界体验。

### 6.3 停止条件

如设计需要改变已确认的 AI-PM/Cognition CUT 或 Task 权威、引入旧 Conversation 业务实现作为依赖、扩展为通用平台，或突破 DEV-TASK-093 授权边界，必须停止并单独提交决策/授权，不得自行推进。

## 7. 文档优先级与冲突处置

本基线在 HCI-01 Goal-chat 1.0 Alpha 范围内是规范性汇总文件。它不删除来源文件；来源文件继续保留其细节和证据。

- 产品行为、Goal-chat / Goal / Subject 决策：以本基线为准，并回溯用户确认的讨论记录。
- 领域不变量与对象关系：以《独立领域模型 V0.1》及本基线为准。
- Message 追加、Sequence、Subject lineage / visibility：以《消息追加与 Subject 可见性契约 V0.1》为详细行为依据。
- Execution、Context Manifest、团队处理：以《独立交互执行模型 V0.1》为详细行为依据。
- 持久化、恢复、WriteEpoch fencing：以《执行持久化与上下文清单技术契约 V0.1》为详细行为依据。
- Product / Project、模型、工具和外部授权边界：以《外部系统集成边界契约 V0.1》为详细行为依据。
- 候选材料交接：以《AI-PM 认知变更候选材料接收契约 V0.1》为详细行为依据。
- CUT 身份、用户确认、冻结、分发和 Task 权威：以《CUT Protocol Baseline V1》为准。
- 团队职责：以《软件团队定义 V0.1》为详细依据。
- 旧《AI-PM / Cognition 兼容性审查 V0.1》中关于复用现有 Conversation / Message 实现的建议，已被 Owner 后续“独立建模、不采用之前实现”的明确决定取代；该审查的代码事实仍可作为历史证据，不再作为当前架构推荐。

若细节文件与本基线冲突，先记录冲突并修订细节文件；不得默默以旧建议覆盖本基线。用户明确确认的决定高于团队推断或历史技术建议。

## 8. 源文件基线与证据

以下为 2026-12-20 在 `Idevance/dev-ai-om@main` 实际读取的 blob SHA：

| 文件 | Blob SHA |
|---|---|
| 独立领域模型 V0.1 | `e85b448538df0165faaf1039ad592774dc051778` |
| 消息追加与 Subject 可见性契约 V0.1 | `dca93f2879e7c4c0d31c7abe640c548fc8667718` |
| 独立交互执行模型 V0.1 | `80da2cf8ea414e3ff11171f71efd64e072f04940` |
| 执行持久化与上下文清单技术契约 V0.1 | `eaafd8e3c0109858ed2fd208982229d5f5cc4267` |
| 外部系统集成边界契约 V0.1 | `561d517a06132d4ef06f781e92747c1bdb778fe7` |
| AI-PM / Cognition 兼容性审查 V0.1 | `8045983434af148ebed77d75a62f910d37e3a74f` |
| 总架构协调修订 V0.1 | `406de7e2e8122adbce6f2deb1f97e16458cac399` |
| 软件团队定义 V0.1 | `b540c52e2afc0143de701a1c89b924a78cb5f4f7` |
| 决策登记册 V0.3（含 HCI-D24） | `13648fc2267ea59172b464dedcc4510462add9eb` |
| Goal-chat 设计整合基线 V0.1 | `b7a75fa5b04049338a520f76aa771eb0a4b9ef13` |
| 技术设计基线总审查报告 V0.1 | `cd461479f6c83137760408055c894bcbbaff10f9` |
| 候选材料接收契约 V0.1 | `fad3e335565af9cfd2a8c8c6a2d8787ba75f3656` |
| CUT Protocol Baseline V1 | `8ad09c7ef54455652bf5aab6e584f4e1d362e4e4` |

SHA 只证明本次读取到的文件版本；不表示这些文档已经全部 Owner-approved 或实现验证通过。

## 9. 审查状态与授权边界

本文件已依据 Owner 对后续设计审查与文档审批的委托，在 DEV-TASK-093 范围内获 **AI design approval with conditions**。跨文档一致性审查结论为 PASS WITH CONDITIONS；本次审查不是独立 reviewer review，也不冒充 Owner 逐项签字。条件与开放事项见《HCI-01 Goal-chat 1.0 Alpha 跨文档一致性审查 V0.1》。

允许：分析、设计协调、文档修订、记录验收场景和设计审查。

不允许：代码实现、测试源码修改、数据库/schema/API/MCP 实施、创建实现 Task、PR、合并、发布、部署或对共享/生产环境执行操作。

## 10. 修订记录

- 2026-12-20：建立 Goal-chat 1.0 Alpha 汇总基线；明确独立建模，不采用旧 AI-PM Conversation 业务实现；汇总已确认领域/交互/CUT 边界并建立 12 个 Alpha 验收场景；保留尚未确认的跨 Subject 采用策略和外部依赖。
- 2026-12-20：修订兼容性审查、总架构协调文件和决策登记册，新增 HCI-D24，明确旧 Conversation 复用建议已被 Owner 后续决定取代；关闭 Technical Lead Role Contract 的陈旧未决项；更新源文件 blob SHA。
- 2026-12-20：补入 Chat + Subject Workspace、Subject 工作认知、DDD 摘要/详情、用户主动刷新和 Public Output 默认跨 Subject 协作边界；新增 AC-13，并同步修订原设计整合基线的 UI 交互说明。
- 2026-12-20：依据 DEV-TASK-093 跨文档一致性审查 PASS WITH CONDITIONS，在 Owner 委托的设计审查权限内接受本基线；不产生实现授权。

## 11. Owner-confirmed deployment boundary — DEV-TASK-101 (2026-12-21)

Owner confirmed that Goal-chat 1.0 Alpha is an **independent domain module inside the AI-PM system**, not an independently deployed microservice.

- Goal-chat and AI-PM Core share the AI-PM system/deployment boundary but retain separate domain responsibilities and collaborate through explicit internal application interfaces.
- Goal-chat does not require a separate service owner, bootstrap credential, service-JWT, or Goal-chat→AI-PM audience grant for Alpha.
- AI-PM retains Candidate Intake, Handoff Receipt, CUT and formal Task authority.
- Explicit human handoff authorization, trusted human identity, exact OwnerScope eligibility, handoff/content binding, replay protection, idempotency and audit remain required. The exact in-process authorization mechanism is to be minimized in the physical-contract design; process locality is not a substitute for user consent.
- DEV-TASK-096/099/100 remain historical evidence. Their independent workload/service-JWT assumptions are superseded for the Alpha deployment model by DEV-TASK-101; DEV-TASK-100 remains useful evidence if a future service split is considered.

See [Goal-chat internal-module deployment decision addendum V0.1](HCI-01-Goal-chat内部模块部署边界决策补遗-V0.1.md) and [Candidate Intake Protocol Draft 0.2.5](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md). This is a design decision only and does not authorize implementation.


## 12. Candidate Intake in-process contract — DEV-TASK-102 (2026-12-21)

Following the Owner-confirmed deployment boundary in §11, DEV-TASK-102 defines the minimal Candidate Intake contract candidate:

- Goal-chat calls AI-PM Candidate Intake through a controlled in-process application interface; no separate service identity, service-JWT, audience grant, public endpoint or opaque delegation-grant service is introduced.
- AI-PM derives trusted human context from its authenticated request/application adapter, independently checks interactive-human channel and exact OwnerScope eligibility, and binds explicit user submit consent to the Goal-chat instance, handoff_id, package fingerprint and submit operation.
- AI-PM computes the package fingerprint and atomically persists the recoverable candidate package, immutable Handoff Receipt and audit evidence. Success is returned only after commit.
- Same identity/content retries return the prior receipt; changed content or actor/scope/operation binding conflicts. CUT/Task authority remains with AI-PM.
- Product-scoped intake remains fail-closed until Product identity and authorization are evidenced. Fingerprint does not prove UI/source semantic correspondence.

The detailed candidate is recorded in [DEV-TASK-102 design evidence](../../result/DEV-TASK-102/Candidate-Intake-进程内物理契约设计记录-2026-12-21.md) and [Candidate Intake Protocol Draft 0.2.5](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md). The contract received AI design approval with conditions and consistency PASS WITH CONDITIONS in DEV-TASK-102; this was not an independent reviewer review. It is not an API/schema freeze or implementation authorization.


## 13. Candidate Intake implementation preconditions — DEV-TASK-103 (2026-12-21)

Read-only AI-PM source audit confirms the existing application and authorization capabilities:

- Authentication adapter must first call the existing `require_human_decision_context`: `auth_mode ∈ {interactive, off}` and DB-verified `core.principal.kind='human'`; inactive principal is rejected by existing middleware. `AuthedPrincipal` / `HumanActor` alone are not credentials because they do not carry principal kind and CPK may produce a personal actor with a non-interactive auth_mode.
- Project and Product OwnerScope are both supported by existing owning-Team active human membership rules. Product identity is `core.product.id`; Product authorization is not based on `product_member.role='owner'`.
- Candidate Intake should be a focused `pm-application::candidate_intake` module; no new crate or generic repository abstraction is required by current patterns.
- Project audit uses `governance.audit_log`; Product audit uses `governance.tenant_audit_log`. Both must be atomic with package and receipt persistence; do not invent a Project anchor for Product.
- Candidate package/receipt/idempotency remains new capability. Existing transaction/replay/audit patterns can be reused; acceptance does not need Outbox.

The detailed source evidence and blob SHAs are in [DEV-TASK-103 result](../../result/DEV-TASK-103/Candidate-Intake实现前置条件源码核验-2026-12-21.md) and [Candidate Intake Protocol Draft 0.2.6](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md). The previous Product authorization-unproven condition in DEV-TASK-102 is superseded by this source evidence. Implementation remains unauthorized.

### AC-23 Discussion Output 归属与来源分离

**Given** 一个 Output 在 Subject A 中形成并被保留，**When** Subject A 状态变化或被派生，**Then** Output 仍归原 Goal-chat 所有，来源仍指向 Subject A，不自动复制或转移。

### AC-24 Goal-chat 终态后的成果存续

**Given** Goal-chat 有已保留 Outputs，**When** Goal-chat 进入 Completed 或 Cancelled，**Then** Outputs 继续存在；Cancelled 不触发 Candidate Handoff。

### AC-25 跨 Goal-chat 引用保持原归属

**Given** 当前 Goal-chat 获准引用另一 Goal-chat 的 Output，**When** LLM 在当前讨论中使用它，**Then** 原 Output 的 owner/source 不变，引用不隐式扩大访问权限或代表采纳。

### AC-26 派生新成果

**Given** 当前讨论基于来源 Output 形成实质不同的新认识，**When** 用户明确要求保留，**Then** 创建当前 Goal-chat/Subject 的新 Output 并记录来源 Output 引用，原 Output 不变。

### AC-27 Subject fork 不复制 Outputs

**Given** Subject B 从 Subject A 派生并继承部分 Message 历史，**When** B 建立后，**Then** A 的 Outputs 不被自动复制；B 只能按授权规则引用来源成果。

### AC-28 自然语言发现
**Given** 用户知道过去讨论过某主题但不知道 Output ID，**When** 用户用自然语言请求查找，**Then** LLM 在授权范围内发现并呈现匹配结果，不要求结构化表单或内部 ID。

### AC-29 发现范围受限
**Given** 用户请求寻找旧成果，**When** LLM 执行发现，**Then** 只搜索用户有权发现的 Outputs；不默认扫描不可访问的 Goal-chat 或泄露其内容/存在性。

### AC-30 本次请求授权本次使用
**Given** 用户明确要求参考某个旧成果，**When** LLM 匹配并读取该成果，**Then** 可为本次请求使用它，但不产生 blanket 或未来访问许可。

### AC-31 引用不等于采纳
**Given** 用户要求比较或参考旧 Output，**When** LLM 使用其内容，**Then** 明确来源且不自动将其变为当前已接受结论。

### AC-32 歧义最小澄清
**Given** 存在多个实质不同的可能匹配，**When** 选择会改变分析结果，**Then** LLM 只提出一个聚焦澄清问题；若匹配明确则直接继续并说明来源。

### AC-33 权限无法验证时拒绝读取
**Given** 旧 Output 的访问权限无法验证或已被拒绝，**When** 用户请求引用，**Then** 不读取或泄露受限内容，说明无法访问并请求用户提供授权内容或选择其他来源。

### AC-34 新成果保留来源
**Given** 当前讨论基于旧 Output 形成实质不同的新综合成果，**When** 用户明确要求保留，**Then** 创建新 Output 并记录来源 Output 引用，原 Output 保持不变。


- 2026-12-21：依据 DEV-TASK-110 整体一致性评审，新增 §2.14 与 AC-35–37，明确 Workspace 可见范围、Public Output/权威授权约束及发现与完整读取分层；仅澄清既有语义，不新增机制；实现仍未授权。


- 2026-12-22：明确 Subject 派生是针对同一问题的独立解决方案探索方向，不是任务拆分；ChildSubject 相互隔离，方案组合由用户主动复制或重新描述，不自动合并/同步；用户选择方案与 Subject 生命周期分离。实现授权状态不变。
