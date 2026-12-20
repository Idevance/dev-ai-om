# HCI-01 人机交互与目标驱动协作架构 V0.3

- 日期：2026-12-20
- 版本：V0.3
- 状态：**Proposed — consolidated discussion baseline；待独立设计评审与 Owner 最终确认**
- 范围：HCI-01 P0 Architecture & Contract 的持续设计输入
- 讨论来源：ChatGPT 连续讨论《改进人机交互方式》《改进人机交互方式 (1)》《改进人机交互方式 (2)》《改进人机交互方式 (3)》
- 上一轮草案：HCI-01 P0 V0.1 / V0.2（此前在讨论中形成；本版本为整合修订，不代表已通过独立审查）
- 关联实现仓库：`Idevance/ai-pm`、`Idevance/ai-pm-frontend`
- 实现核对基线：`Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c`
- 中央文档仓库基线：`Idevance/dev-ai-om@2e3697ca9e760da035cfeea7227b6daf684aaeb3`

> 本文记录讨论形成的架构方向、已确认原则和仍待确认的设计。它不是实现事实报告，不是 API/数据库契约，也不授权实现、迁移、发布或部署。

## 1. 目标与协作立场

HCI-01 的目标是让 AI-PM 支持人和 AI 作为平等认知协作者，共同理解问题、形成目标、组织研究与讨论、管理证据和分歧，并在适当的人类授权下推进决策与执行。

**平等协作者（Equal Collaborators）**：
- 认知层面平等：人和 AI 都可以提出问题、挑战观点、发现错误、提出方案、形成独立判断。
- 协作层面平等：双方可在当前交互中积极推进讨论，而不是人只派任务、AI 只被动回答。
- 权力层面不对等：AI 不拥有人的最终授权权；受保护操作、正式决定和业务审批仍由有权的人控制。

核心原则：

> The Human Controls Access. The AI Can Request and Use Authorized Capabilities.

人控制访问权限；AI 可以提出能力请求，并在获得授权后使用相应能力。

## 2. 交互发起与 AI 主动性边界

用户发起交互。AI 不得主动联系用户、创建 unsolicited interaction、后台主动 outreach 或自行制造新的用户待办。

在用户已经发起的当前交互内，AI 可以：
- 主动分析、质疑、提出替代方案和风险；
- 判断需要哪些上下文或能力；
- 请求用户提供额外信息或授权；
- 在已授权任务范围内连续推进，不必每个内部步骤都重新询问。

边界：
- 用户发起一次交互不等于授予无限任务范围或权限。
- AI 可提出 Goal 范围扩张，但必须由用户明确确认。
- 沉默不等于同意、认可或授权。
- 新 Goal、新权限、新业务目标不能自动包含在既有授权中。
- 读取 PC / ProjC / KB 不需要额外的 HCI per-read approval prompt，但只限当前 AI 执行上下文在既有后端策略下可访问的数据；不因此产生新权限。
- 用户直接要求代码评审是明确的任务指令，不绕过 Provider 认证、连接、用户可见性或后端权限。

## 3. Interaction Intensity

参与积极程度是交互风格配置，不是权限配置。

| 模式 | 行为 |
|---|---|
| Conservative | 回答明确问题，不主动扩展非必要讨论 |
| Balanced（默认） | 提出必要问题、建议和明显风险 |
| Collaborative | 深入讨论、主动质疑、比较替代方案 |
| Expert | 独立形成判断，系统论证并主动寻找反例 |

所有模式遵守相同的交互发起、授权、安全和 Human Gate 规则。

## 4. Goal-Centric Multi-Subject Architecture

架构采用 **Goal-Centric, Multi-Subject, Federated Cognition**（目标驱动、多主体、联邦式认知）。

核心结构：

`Conversation → Goal → Multiple Subjects → Deliberation → Goal Synthesis → Goal Assessment`

### 4.1 Conversation

Conversation 是连续交流容器，保存不可变 Message 历史。一个 Conversation 可以包含多个 Goal；Conversation 不等于单一 Goal、单一主题或单一 Subject。

### 4.2 Goal

Goal 定义需要完成的目标、范围、预期成果和验收条件。LLM 根据用户初始提示形成 Goal proposal：
- 目标清楚、低风险时，可以暂定 Goal 并继续，不要求每次都中断用户确认。
- 目标歧义会实质改变目标、范围或验收时，提出针对性澄清。
- 必须区分 User Intent、Goal Interpretation、Acceptance Criteria。
- AI 形成 Goal Interpretation 不等于用户批准所有范围，更不等于访问或执行授权。

建议记录：
- goal_id、conversation_id、origin_message_id；
- title、user_intent、interpreted_intent；
- in_scope、out_of_scope；
- expected_outcomes、acceptance_criteria；
- status、revision、created/recorded time；
- 用户确认及历史。

Goal 生命周期：`Proposed`、`Active`、`Paused`、`Achieved`、`Abandoned`、`Superseded`。

Goal 变更类型：
- Clarification：澄清既有含义；
- Refinement：提高精度，不改变根本范围；
- Expansion：扩展目标范围，必须向用户明确提议并确认；
- Replacement：以新 Goal 替代旧 Goal，保留旧记录并建立 supersedes 关系。

一个 Conversation 可以有多个独立 Goal。明显不同的新想法默认建立新 Goal；只有确属旧 Goal 的必要组成部分时，AI 才提出 Expansion。Goal 之间可通过 Supports、Depends on、Derived from、Supersedes 关联。可以引用其他 Goal 的 Subject、证据和结论，但不自动共享或覆盖可变认知状态。

### 4.3 Subject

Subject 是为完成 Goal 而建立的独立认知空间，围绕相对独立、需要持续演进的问题组织讨论。它不是人、不是一条消息，也不是简单 topic 标签。

一个 Goal 可以动态拥有多个 Subject；无需一开始列全。Subject 的存在必须服务于 Goal，而不是 Goal 迁就 Subject。

Subject 生命周期：`Proposed`、`Active`、`Paused`、`Concluded`、`Abandoned`、`Superseded`。

LLM 管理 Subject 生命周期：
- 当前问题属于当前 Subject，就继续；
- 出现相对独立且需要持续研究的问题，可创建新 Subject；
- 普通小细节、临时提问不必新建；
- 可提出拆分、合并、暂停、恢复、废弃和重新审议；
- 普通认知组织行为可自动执行并记录理由，但不能借此扩张 Goal、改变用户决定或获得新权限；
- 废弃不等于删除，历史、原因和消息关联必须保留。

### 4.4 Subject 拆分与合并

**拆分：Preserve-and-Derive**
1. 保留原 Subject 的全部认知内容、消息关联和历史。
2. 原 Subject 标记 Superseded，记录原因。
3. 创建两个或多个派生 Subject，记录 derivation 关系。
4. 原 Subject 结论不会自动变成新 Subject 自己的结论；需要时通过带来源版本的引用继承。
5. 原 Subject 不再作为活跃焦点，但仍可查询和审议。

**合并：Preserve-and-Integrate**
1. 保留原 Subject 的认知内容、历史和观点归属。
2. 原 Subject 标记 Superseded。
3. 创建新的整合 Subject。
4. 保留来源、独立观点、冲突和原本明确形成的共同结论。
5. 新结论在整合 Subject 中重新形成；合并不代表共识。

部分重叠通常建立关系或共享引用，不直接合并。只有原 Subject 已不再具有独立问题边界时才整合。

### 4.5 Discussion Graph

Subject 之间使用显式关系图，不强制树形：
- Decomposes
- Constrains
- Depends on
- Informs
- Conflicts with
- Integrates
- References
- Supports
- Derived from
- Supersedes

## 5. Subject 独立认知空间

采用 **Independent Perspectives + Shared Deliberation State**。

每个 Subject 包含三部分：

**User Perspective**
- 用户表达的事实判断、假设、立场、论证和结论；
- 用户对自己观点的纠正、撤回和修订。

**AI Perspective**
- AI 独立形成的分析、假设、立场、论证、质疑和建议；
- AI 对自身观点的修订历史。

**Shared Deliberation State**
- 双方共同讨论的工作空间：问题、证据、分歧、选项、暂定结论、未解决事项和阶段性共识。

规则：
- 保留分歧，不强制统一。
- Shared Deliberation State 不是双方共同信念。
- 只有双方明确 endorse，才能形成 Joint Conclusion。
- AI 可以改变自己的观点，但不能更改用户观点；用户可以纠正自己的观点。
- 不建立两套完全隔离的全量数据库；以有归属的认知项和共享协调层实现。
- 观点、事实、结论和人工决定必须分开建模。
- 用户表达不等于用户认可 AI 的解释；用户明确表达、明确认可、没有反对、AI 推断认可，是不同状态。
- 沉默不是认可。

## 6. 认知内容、来源和认可

认知项至少有三个独立维度：

### 6.1 Provenance：来源是谁/什么

候选类型：`User`、`AI`、`Joint`、`External`、`Conversation`、`RepositoryEvidence`、`SystemObservation`、`Derived`。

Derived 必须保留完整输入来源链。

### 6.2 Epistemic Status：内容的认知性质

`Question`、`Fact`、`Assumption`、`Position`、`Argument`、`Conclusion`。

### 6.3 Endorsement：双方认可关系

`Unendorsed`、`UserEndorsed`、`AIEndorsed`、`JointlyEndorsed`、`Contested`。

三者不能合并。例如用户提出的 Position 后来得到 AI 认可，来源仍是 User，性质仍是 Position，认可关系才变为 Jointly Endorsed。

状态规则：
- User Position：用户表达即可记录，不需 AI 批准；AI 可质疑；用户可修订或撤回。
- AI Position：AI 可独立提出；用户可质疑；AI 可自行修订。
- Provisional Conclusion：可由用户或 AI 提出，保留证据和论证，可挑战、修订或推翻。
- Joint Conclusion：双方明确认可，保留认可依据和版本；后续可重新审议；不等于业务审批。
- Human Decision：由有权的人明确作出，记录决策者、时间、依据和历史；AI 不能代替。
- Business Approval、Capability Authorization 与 Joint Conclusion 不可互相替代。## 7. Cognitive Events、Snapshots 与版本采用 **不可变 Cognitive Events + 可重建 Cognitive Snapshots**。
- Message 是原始交流记录，不可变。
- Cognitive Event 是重要认知变化的结构化记录，不是聊天记录副本。
- 只有实质影响 Goal/Subject 的变化才需要事件，不要求每条消息产生事件。
- LLM 负责自动维护认知结构；用户可纠正、补充、反对、撤回、修订结论和恢复历史版本。
- AI 推断不等于已确认事实；AI 建议不等于人工决定。
- Snapshot 是读取和展示优化的投影，可从事件重建，不是事实来源。

事件例子：
`GoalProposed`、`GoalConfirmed`、`GoalRevised`、`GoalExpanded`、`SubjectCreated`、`SubjectSplit`、`SubjectMerged`、`SubjectPaused`、`SubjectAbandoned`、`PositionExpressed`、`PositionChallenged`、`ArgumentAdded`、`EvidenceReferenced`、`ConclusionProposed`、`ConclusionEndorsed`、`ConclusionRevised`、`ReviewRequired`、`GoalSynthesisCreated`、`GoalAssessmentCreated`、`HumanAcceptanceRecorded`。

### 7.1 时间语义

区分：
- Valid Time：内容在现实或被建模讨论中何时有效；
- Recorded Time：系统何时收到、记录或知道该内容，由可信服务端生成，不由 LLM 伪造。

发现错误的时间不等于错误开始存在的时间。用户修订过去观点与外部事实发生变化是不同事件。修订追加事件，不覆盖历史。

### 7.2 版本维度

至少区分：
- Item Version
- Subject Revision
- Goal Revision

Goal Synthesis 固定引用其使用的 Goal Revision、Subject Outcome revisions 和 Evidence versions。Goal Assessment 固定引用被评估的 Goal、Synthesis、验收标准及证据版本。

事件顺序不能只依赖墙上时钟；并发追加需要可信的序列号/expected revision 或等价机制。Snapshot 必须标记其所投影到的事件序列/修订版，并可检测陈旧状态。

**时间模型 TM-01 至 TM-05 的完整规范化状态见决策登记册；尚未获得用户对五项技术规则逐项的最终确认。**

## 8. Evidence & Provenance

Provenance、Evidence、Verification、Endorsement 分开管理。

Evidence 是独立对象，Claim/Argument 通过显式关系引用，不把证据直接嵌入认知内容中。

Evidence 关系：
`Supports`、`Contradicts`、`Qualifies`、`DerivedFrom`、`Contextualizes`、`Supersedes`。

Verification 状态：
`Unverified`、`PartiallyVerified`、`Verified`、`Contradicted`、`Invalidated`、`Inconclusive`。

Verified 只表示在指定范围和方法下完成验证，不等于绝对真实。

证据定位建议：
- Repository：commit/ref、path、line range、content hash；
- CI：source commit、workflow/run、环境、测试结果；
- Web/External：来源身份、捕获/观察时间、版本或 hash（可用时）；
- User Statement：source Message 和相关摘录。

来源可靠性依场景判断：
- 用户陈述是用户意图、观点、个人报告的直接来源；不能仅因缺少外部证据否定用户对自身意图/决定的表达权。
- AI 推理可支持分析和推导，不是独立外部事实验证。
- 官方文档证明公开规范，不必然证明部署行为。
- 源代码证明实现文本，不证明运行时必然正确。
- CI 证明指定版本、环境和测试集下的结果，不证明所有场景。

证据变化链：
`EvidenceInvalidated → 识别依赖 Claim → 检查 Conclusion → 标记受影响 Subject Review Required → 检查 Goal Synthesis/Assessment`。

证据失效不自动证明原结论错误，也不自动改变既有结论、用户观点或人工决定。

## 9. Reasoning & Argument Model

采用 **Adaptive Argument Structuring**：
- LLM 维护 Argument Graph；
- 按重要性结构化，不是逐条消息形式化；
- 普通交流不强制建立 Argument；
- 明确立场可形成 Claim；
- 存在实质理由时形成 Argument / Premise；
- 出现反对意见时形成 Counterargument；
- 重要结论保留完整推理链；
- 用户可纠正、补充或要求展开。

基础对象：Claim、Argument、Premise、Inference、Evidence、Counterargument、Rebuttal、Qualification。

分歧类型：
- Factual
- Interpretive
- Assumption
- Logical
- Value
- Scope

AI 可检查前提支持、证据相关性、推理有效性、循环论证、隐藏假设、推理跳跃、反例、替代解释、适用范围和不确定性，但不能因为认为用户论证较弱而自动改变用户立场。

不使用单一 0–100 总分。按 Premise Support、Inference Validity、Evidence Relevance、Counterargument Coverage、Scope Adequacy、Uncertainty 分维度定性评价，并给出理由和证据。

## 10. Context Orchestration

采用 **Automatic Discovery, Explicit Adoption**。

上下文分层：
- L1 Conversation Context：相关 Message、最新用户意图、当前交互状态；
- L2 Goal Context：Goal 定义、范围、预期成果、验收条件、历史；
- L3 Subject Context：当前 Subject 的 User Perspective、AI Perspective、Shared Deliberation State 和未解决问题；
- L4 Referenced Context：其他 Subject/Goal 中被引用并采用的事实、证据、观点和结论，保留来源及版本；
- L5 External Context：PC、ProjC、KB、项目对象、代码仓库等当前有权访问的外部资源。

Active Focus 标识当前工作的 Goal / Subject：
- 是导航状态，不是认知内容或生命周期变化；
- 切换时保存原状态、加载新状态；
- 不因切换自动暂停/结束原 Goal 或 Subject；
- 不把 Subject B 的观点自动写入 Subject A。

自动发现与明确采用：
- LLM 可自动发现其他 Subject/Goal 中相关信息；
- 发现不等于采用；
- LLM 应说明拟采用内容和理由，形成带来源版本的引用；
- 来源变化触发 Review Required，不自动覆盖使用方的解释或结论。

Context Manifest 内部记录：
- Active Goal / Active Subject；
- Included Items / Referenced Items / Excluded Context；
- Source Versions / hashes；
- Context Reason；
- assembly time、builder/policy version；
- truncation/omission metadata。

上下文选择不等于权限授权。外部资源读取继续遵守现有后端权限、租户、项目和对象可见性策略。

### 10.1 Context Manifest 的执行粒度（已确认）

Context Manifest 以**每一次实际 AI Model Execution** 为基本单位，而不是以用户消息、Conversation、Goal 或 Subject 为唯一单位。

- 一条用户消息可以触发多个 AI Model Execution；每次实际模型调用均有独立 Manifest。
- Manifest 固定该次执行实际使用的上下文输入、来源版本、排除/截断情况及构建策略版本。
- 不可变的是该次执行的上下文事实与引用关系；不要求每次都复制全部外部对象正文。
- 为支持历史审计和必要的复现，Manifest 必须保留精确对象版本/hash，并按保留策略保存足以重建或检查实际模型输入的材料。
- 后续模型调用不得静默修改先前 Execution 的 Manifest。

多个 Execution 之间的父子关系、共享上下文的物理复用方式，以及共享时如何保证各自 Manifest 完整，仍为 Open design questions；不得因共享缓存或输入片段而合并不同 Execution 的历史记录。


### 10.2 Execution Group 与 Execution Graph（已确认）

采用 **Interaction → Execution Group → Execution Graph → Per-Execution Manifest**。

- 一次用户发起的 Interaction 可以产生一个 Execution Group；它是执行组织单位，不是 Goal、Subject 或 Conversation 的替代品。
- 一个 Execution Group 可以包含多个 Model Execution 与 Tool Execution。
- Execution Graph 是有向执行关系图，允许串行、并行分支和多路汇合，不限制为树。
- Model Execution 与 Tool Execution 是不同类型的执行节点；每次 Model Execution 各自拥有独立 Context Manifest。
- Execution Group 记录一次交互触发的执行集合；一个 Goal 可以跨多次 Interaction，一次 Interaction 也可能涉及多个 Goal。
- Execution Graph 表达执行因果和数据依赖，不表达认知认可、立场赞同或结论继承。

仍待设计：执行节点标识与状态、重试/取消语义、工具结果如何被模型消费、跨 Execution Group 的后台/恢复执行，以及结果版本引用规则。

### 10.3 Manifest 内容、Artifact 与最终输入可验证性（已确认）

采用 **Immutable Execution Context Manifest + Immutable Context Artifacts + Verifiable Final Payload**。Manifest 是一次 Model Execution 实际使用上下文的不可变清单，不是上下文正文的重复存储，也不能退化为无法恢复的对象 ID 列表。

Manifest 至少记录以下信息：
- **Execution identity**：`execution_id`、所属 `execution_group_id`、执行时间及可关联的模型调用标识。
- **Context scope**：关联的 Conversation、Active Goal / Goal Revision、Active Subject / Subject Revision，以及当前任务/交互范围。
- **Resolved inputs**：实际解析的 Message、认知项、Evidence、文件、代码和其他上下文项的稳定身份。
- **Provenance and version**：每项来源身份、精确版本/revision、可用时的 content hash、定位信息和捕获时间。
- **Selection and transformation**：Selected、Included in Final Payload、Referenced、Excluded、Truncated、Failed to Resolve 等状态及选择/排除原因、排序和处理记录。
- **Build metadata**：Context Builder 版本、组装策略/policy 版本、预算、截断和 omission accounting。
- **Execution configuration**：与解释该次输入必要相关的模型标识、system/developer prompt 版本或指纹、输出约束及执行参数。敏感凭据不得写入 Manifest。
- **Final payload verification**：最终实际提交给模型的输入 payload hash，以及能够解释最终 payload 如何由上下文项和提示模板组装而成的精确记录。

Manifest 中的每个输入引用必须能够定位到不可变历史版本，或对应的不可变 Context Artifact。**Hash 只能验证内容一致性，不能恢复内容**；如果历史版本不能保证长期可读取，就必须按数据分类和保留策略保存足以检查/恢复的 Artifact 快照。

Context Artifact 与 Manifest 分离：Artifact 保存实际使用的必要内容快照或可恢复的不可变内容；Manifest 保存执行清单、来源、版本、选择过程及 Artifact 引用。普通内部对象优先引用其不可变版本；无法保证长期可访问的外部来源，在需要审计/复现时保存快照。不得为每次执行无条件复制所有外部对象正文。

最终模型输入至少保存 payload hash 和精确组装记录。完整 payload 原文是否持久化，按数据分类、隐私、安全和保留策略决定；不得因有 hash 就声称能够完整复现。由此区分：**审计可验证是基本要求，完整执行复现是有条件能力**。

Manifest、Artifact 和原始 Execution Result 的历史内容不可覆盖；来源当前状态、过期标记和下游 Review Required 属于可追加的后续状态/事件，不得改写历史执行事实。

## 11. Goal Synthesis & Assessment

三层：
1. Subject Outcomes：Findings、Conclusions、Evidence、Disagreements、Unresolved Issues、Dependencies、Limitations、Outcome Status。
2. Goal Synthesis：跨 Subject 整合，识别依赖、冲突、缺口和共同成果，不强制统一结论。
3. Goal Assessment：对照验收条件，评估完成程度、阻塞和剩余工作。

验收条件状态：
`Met`、`Partially Met`、`Not Met`、`Blocked`、`Not Applicable`。Not Applicable 必须说明原因，AI 不得单方面降低验收标准。

Goal 整体评估：
`Achieved`、`Partially Achieved`、`Not Achieved`、`Blocked`。

AI Assessment 与 Human Acceptance 分开：
- 普通探索 Goal 可由 AI 在验收条件满足时标记 Achieved；
- 正式项目成果、架构基线和重要交付物必须人工验收；
- Assessment 必须展示证据、缺口、不确定性和使用的精确版本；
- Subject Outcome 变化时，标记 Synthesis Review Required，保留旧版本并重新综合；
- Goal 完成后保留历史；重新打开追加新事件，不覆盖原完成记录。

## 12. Clarification & Inquiry Policy

复用 AI-PM 已有的 Discovery / Interview 问题执行机制；HCI 定义跨 Goal、Subject 和一般协作的统一决策语义，不另建竞争性的 Question/Answer 子系统。

四种结果：- `Proceed`：信息足够，继续；
- `Proceed with Assumption`：采用可逆、明确标记的暂定假设继续；- `Record Uncertainty`：记录未知及其影响，不打断；
- `Ask User`：必须澄清后才能负责任地继续。
当不确定性实质影响 Goal/范围/验收、权限或资源边界、人工/业务决定、重要结论/正式交付、安全或不可逆操作，或会造成重大返工时，优先询问。低影响未知项应记录或采用明确假设，不应频繁打断。
提问要求：- 聚焦最重要的未知；
- 说明 why_blocking，即不澄清会造成什么问题；
- 简短、可回答；
- 不重复询问上下文已有信息；
- 已回答、延期或拒绝的问题，除非情况实质变化，不重复轰炸；
- 优先一次一个关键问题；只有多个独立信息都确实阻塞时才紧凑合并提问；
- 用户可 defer 或 decline；若非阻塞则带不确定性继续，若阻塞则暂停受影响步骤或标记 Blocked；
- 沉默不能当作答案、同意或授权。

## 13. Capability Request & Authorization

能力请求至少说明：
- 为什么需要；
- 资源身份与精确范围；
- 请求的操作；
- 目的和预期结果；
- 生命周期/过期时间；
- 限制与副作用。

授权结果：Grant、Deny、Narrow、Revoke。无响应不构成授权。

能力至少区分：
`read_code`、`read_history`、`read_metadata`、`static_analysis`、`build`、`run_tests`、`run_shell`、`write_files`、`create_commit`、`open_pull_request`、`merge_pull_request`。

只读代码授权不隐含测试、Shell、写文件、提交、PR 或合并授权。后端/执行层必须在执行时验证授权主体、AI execution identity、资源、ref/path、操作、目的、期限和约束；过期/撤销必须生效。UI 确认不是权限执行机制；审计记录是证据，不是授权本身。

## 14. AI-PM 现有能力复用原则

对 AI-PM 做了只读源码核对。现有系统已有若干上下文与澄清能力，但它们各自服务不同执行范围，不应混为一个通用认知模型：

- Conversation Context Anchor：会话级 Project/Repository locator。
- Conversation Context Items：对象级引用/附件，保存对象身份与版本/hash，不是 Subject cognition。
- InterviewContextBuilder：Discovery Interview 的只读上下文投影。
- AnalysisContext / analysis_run.context_snapshot：特定分析执行的输入快照。
- RunContract / GoalSnapshot：Task/Run 绑定的执行契约，不是一般 Conversation Goal/Subject。
- 前端 Context Management / Conversation Continuity 设计：要求历史结果保留其原始上下文快照，不被当前上下文静默替换。
- Discovery orchestration：结构化 findings/questions、blocking rationale、deferred、slot completeness 和人工介入流程；复用现有机制，HCI 增加通用策略层。

当前源码核对和具体差距见配套文档《HCI-01 AI-PM 上下文能力映射与差距分析 V0.1》。

## 15. 兼容性、安全和治理约束

- 保留现有八类 Response Envelope，不新增第九类。
- Conversation / Message 继续作为交流历史。
- 复用现有 Context Item，不另造第二套 Context Item / Context Set。
- 不把 Interaction write-back 当成 Capability Authorization。
- 不将 PC/ProjC/KB 视为无条件读取；只在当前执行上下文已获权限时无需额外 HCI per-read prompt。
- Backend owns HTTP/API contract；Frontend consumes approved/generated contract。
- Discussion Agreement、Human Decision、Capability Authorization、Business Approval、Human Acceptance 分开管理。
- 设计文档进主线不等于设计获批；Proposed/Draft 不授权实现。

## 16. 明确非目标

- 不替换 Conversation/Message。
- 不把每条消息都持久化为认知事件。
- 不强迫 User 与 AI 统一观点。
- 不建立第二套通用 Discovery / Question-Answer 系统。
- 不增加第九种 Response Envelope。
- 不建立平行权限系统。
- 不将 Context Anchor、Context Item、Task RunContract 或 Analysis Snapshot 误认为完整 HCI Context Orchestration。
- 不在完成现状映射和差距审查前预先决定新表、新服务、API 或物理 schema。
- 不允许 AI 主动 outreach 或创建用户未发起的新交互。

## 17. 待完成事项与当前状态

1. 完成 TM-01 至 TM-05 的明确裁决。
2. 评审 Context Manifest、Active Focus、跨 Subject adoption 和依赖失效规则。
3. 对 Cognition Service 当前接口进行专项核验，确认已退役的旧 PC/KB prompt sections 的替代供给路径。
4. 完成 AI-PM route-by-route API/权限契约盘点。
5. 定义 Cognitive Event 的并发追加、序列和 Snapshot 重建保证。
6. 决定哪些认知项需要规范化持久化，哪些可以作为投影派生。
7. 对 V0.3 进行独立设计评审。
8. Owner 最终确认后，才可将相关内容提升为正式架构基线；实施仍需单独授权。

## 18. 变更记录

- 2026-12-20：整合四个连续 HCI 讨论串的实质决策，形成 V0.3。加入 Goal-Centric Multi-Subject、独立认知视角、事件/时间/版本、Evidence/Argument、Goal Synthesis/Assessment、Clarification Policy，以及 AI-PM 复用原则。状态保持 Proposed，待独立评审与 Owner 确认。\n- 2026-12-20：补充用户已确认的 Execution Group / Execution Graph：一次 Interaction 对应执行组，执行图允许并行和多路汇合；每次 Model Execution 独立 Manifest。

## 12. Outcome-Centric Retention 与讨论上下文选择（用户已确认原则）

系统的首要目标是维护完成 Goal 所需的有效认知状态，而不是维护完整讨论历史。信息保留应以成果价值为中心，而不是以讨论过程完整性为中心（**Outcome-Centric Retention**）。

### 12.1 两类信息：工作认知与形成记录

**A. 后续工作需要的认知成果（默认进入有效上下文）**
- 当前有效的 Facts、Assumptions、Positions、Arguments、Conclusions；
- 对 Goal/Subject 有影响的 Evidence 引用及其必要定位信息；
- 未解决问题、分歧、约束、依赖、风险和不确定性；
- 继续完成 Goal 所需的决定、验收条件和下一步基础。

这些内容构成 Subject 当前有效认知状态。下一次讨论应优先加载与 Active Goal / Subject 相关的当前状态，而不是重新加载产生它们的全部历史讨论。

**B. 成果形成过程的归纳记录（默认不进入工作上下文）**
- 重要内容最初由谁/何处提出；
- 关键结论形成时的主要理由和依据；
- 对重要替代方案的取舍及必要的否决原因；
- 重要修订、争议和决策形成的简要脉络。

这类信息用于来源追溯、解释、审查、争议处理和重新审议。通常应归纳为精简的 Formation Record / Decision Rationale，而不是保留并反复注入完整对话过程。

### 12.2 上下文加载原则

- 默认加载当前有效认知状态，以及完成当前任务必需的引用和证据。
- 不默认加载完整 Message 历史、全部 Cognitive Events、所有历史版本或完整 Formation Records。
- 仅当需要解释“为什么形成这个结论”、核验来源、处理分歧、审查决策、检查历史变化或重新打开旧问题时，才按需检索相关形成记录和历史证据。
- 可追溯性不等于每次都把追溯材料注入模型上下文；保存、索引和按需读取，与默认上下文选择是不同机制。
- Context Manifest 仍须准确记录该次执行实际使用了哪些材料；它是执行审计记录，不意味着其引用的全部材料都要永久常驻或在下一次执行中再次加载。

### 12.3 认知更新与记录压缩

LLM 应从讨论中识别值得保留的认知成果，并更新 Subject 当前状态；对重要形成过程生成精简记录和来源链接。普通消息、重复表达、临时推演和未影响当前认知状态的过程内容，不应仅因发生过就提升为长期认知内容。

重要认知项必须保留足以理解其含义和核验其来源的 provenance / evidence references。形成记录应足以解释关键取舍，但不要求逐字复刻全部讨论。若证据、来源版本或重要推理链是结论成立的必要条件，应保留可定位的引用或必要快照，而不能只留下孤立结论。

### 12.4 保留策略边界（尚待细化）

Outcome-Centric Retention 是已确认的目标原则；具体信息分类、保留期限、删除/匿名化规则、法律合规例外和原始 Message / Event 的最终生命周期尚未确定。

特别区分：
- **不可覆盖**是记录在保留期间不得被静默改写；
- **长期保留**是保留期限策略；
- **默认上下文加载**是某次执行的选择策略。

三者不是同一属性。Message 和 Cognitive Event 的历史不可覆盖原则，不应被解释为所有原始记录必须永久保存；反之，不默认加载历史也不代表历史已删除。后续必须结合数据分类、隐私、安全和适用合规要求确定保留与删除策略。

## 13. 认知价值与共识状态分离（用户已确认）

**决策原则：认知项是否值得保留，与用户和 AI 是否达成共识，是两个独立维度。**

只要某项认知内容对 Goal 具有持续价值，即使双方存在分歧、尚未解决，或最终没有形成共同结论，也应保留在其来源主体的独立认知视角中。

具体约束：
- 用户表达的有效观点保留在 User Perspective；AI 可以质疑，但不得因反对而删除或改写用户观点。
- AI 独立形成且具有持续价值的观点保留在 AI Perspective；用户尚未认可，不代表该观点不存在。
- 分歧及其类型、双方立场和未解决状态可以成为后续讨论基础。
- 认知项的保留不代表其已被验证，也不代表另一方认可。
- 只有双方明确认可，才形成 Joint Conclusion；不能从沉默、未反对或单方认可推断共同结论。
- 观点后来被修订、撤回或取代时，按相应来源和历史规则处理，不得把原有分歧静默抹除。

因此，Cognitive Extraction 必须同时判断认知价值、来源归属和认可状态；不能把“是否达成共识”作为是否保留认知项的唯一门槛。

## 14. 持续增量认知维护与否定性成果记录（用户已确认）

### 14.1 持续、增量式维护

LLM 应在讨论进行过程中持续识别有实质价值的认知变化，并增量更新相关 Subject 的认知状态，而不是等到讨论结束才统一总结。更新应由认知变化驱动，不意味着每条消息都必须生成认知项。

当出现新的重要观点、事实或证据、假设变化、论证进展、分歧、结论变化、方案评估结果或未解决问题时，LLM 应及时维护相应认知状态，并保留来源归属、认可关系和必要的形成记录。切换 Subject 或 Conversation、暂停讨论或中断会话时，不应依赖一次最终总结来避免成果丢失。

### 14.2 否定性认知成果必须记录

**否定结论（Negative Findings）与正面发现同样属于认知成果。** 只记录成功方案、正面发现或最终采纳结论是不完整的。只要对 Goal 有持续价值，否定结果、失败验证、排除理由和未发现结果都必须进入相应 Subject 的当前认知状态，并保留必要证据或形成记录。

至少应区分以下语义，不能混为一个笼统的“失败”：
- **Disconfirmed（已证伪）**：现有证据与原主张冲突，足以否定该主张；应记录被否定的具体主张、证据和适用范围。
- **Rejected（已排除 / 不采用）**：经过评估后决定不采用某方案；这是方案选择或决策结果，不自动表示该方案客观错误或不可行。应记录评估依据、约束和排除原因。
- **Not Found（未发现）**：在明确的调查范围、方法和条件下未找到预期证据或对象；不得将“未发现”扩大解释为“不存在”。
- **Failed Validation（验证未通过）**：某项验证或测试未满足预期条件；应记录验证目标、条件、结果和已知限制，不能在缺少依据时推断失败根因。

记录否定性成果时，必须保留足以防止误读的范围、条件、不确定性和证据引用。若后续条件变化、新证据出现或验证方法改变，应触发重新审议，而不是静默沿用旧的否定结论。

否定性成果的保留同样遵守来源与认可分离原则：用户或 AI 提出的否定判断保留在其来源视角；经评估作出的不采用决定应与客观事实判断区分；只有双方明确认可时才成为 Joint Conclusion，只有有权的人明确作出时才成为 Human Decision。

## 15. 否定结论的适用边界与重新审议（用户已确认）

否定结论是有边界、有依据、可重新审议的认知成果，不是脱离条件永久有效的禁令。对 Goal 有持续价值的否定结果必须保留在当前认知状态中，同时明确其适用边界。

每项重要否定结论应尽可能记录：
- **Scope（适用范围）**：得出结论时的环境、版本、配置、输入、约束和适用条件；
- **Evidence（依据）**：支持该结论的证据、测试、观察或推理及其来源；
- **Boundary（否定边界）**：实际否定了什么、覆盖了哪些情况、哪些情况尚未验证；不得超出证据范围泛化；
- **Reassessment Trigger（重新评估条件）**：哪些环境、版本、依赖、约束、输入、方法或新证据的变化会触发重新审议。

重新评估触发后：
1. 将原否定结论标记为需要复核（Review Required），但不静默删除或改写原结论；
2. 在变化后的条件下重新收集证据并评估；
3. 形成新的认知版本，并明确它与旧结论的关系；
4. 更新当前有效认知状态，同时保留必要的历史形成记录和来源链接。

重新审议不等于自动撤销旧结论。新证据可能确认、缩小、推翻或维持原结论；在新评估完成前，应明确显示旧结论的适用条件和复核状态，避免将其无条件应用于新环境。

示例：“方案 A 在运行环境 X、依赖版本 Y 和性能约束 Z 下未通过验证；更换运行环境或依赖版本后需要重新评估。”这不等于“方案 A 在所有环境下均不可行”。

### 15.1 重新评估触发条件

以下变化可触发相关否定结论进入 Review Required：
- **环境变化**：运行环境、操作系统、部署环境或其他适用环境发生实质变化；
- **版本变化**：软件、依赖、模型、配置或相关组件版本发生变化；
- **约束变化**：性能要求、预算、资源限制、验收标准或其他关键约束发生变化；
- **证据变化**：出现新证据、反证，或原证据失效、被修订；
- **方法变化**：测试方法、调查范围、验证能力或测量方式发生实质变化；
- **时间敏感性**：认知项本身具有时效性，达到其明确设定的复核时间或有效期。
触发条件只表示旧结论需要复核，不表示旧结论已经错误，也不自动撤销旧结论。系统应定位受影响的认知项及其依赖关系，标记 Review Required，并根据当前 Goal、任务紧迫性和影响程度安排复核。未完成复核前，Context Builder 必须同时呈现旧结论的适用范围与复核状态，不得将其无条件应用于变化后的条件。
对具有时效性的认知项，可定义有效期或复核周期；不得将统一的固定期限机械应用于所有认知项。

## 16. 软件开发场景示例库与设计/测试追溯（新增原则，已确认方向）
HCI-01 以软件开发协作为主要应用场景。认知模型不能只停留在抽象定义；必须用具体、可追溯的软件开发场景说明用户与 LLM 如何表达、理解、质疑、形成认知、使用证据、修订结论及处理授权。后续领域设计、交互设计、接口/数据设计和测试用例都应从这些场景推导，并反向检查设计是否完整覆盖场景。
### 16.1 示例的地位

示例是正式的设计输入和验证资产，不是装饰性说明，也不自动等同于需求或已确认决策。
每个示例必须标明：
- **来源**：User-provided、AI-authored、Observed-from-repository、Observed-from-execution 或 Derived；
- **状态**：Candidate、Reviewed、Accepted、Rejected、Superseded；
- **性质**：Typical、Boundary、Negative、Failure、Disagreement、Recovery 或 Regression；
- **适用范围与前提**：项目、仓库、分支/版本、环境、权限和任务条件（适用时）；
- **关联认知规则/决策**：说明示例用于解释或挑战哪些概念；
- **预期系统行为**：LLM 应识别、记录、询问、引用、拒绝推断或触发何种动作；
- **可验证结果**：可观察的状态变化、输出、权限边界或审计记录；
- **来源证据与限制**：真实证据链接或明确标注为假设性示例。

用户提供的例子应保留用户原意；LLM 补充的例子必须标记为 AI-authored / Derived，不得伪装成用户经历、真实项目事实或已获认可需求。AI 示例可用于发现设计缺口，但只有经审阅/确认后才能成为稳定验收基准。

### 16.2 示例到设计和测试的追溯链

采用以下追溯关系：

`User/LLM Scenario → Cognitive Items & Evidence → Design Rule / Decision → Expected System Behavior → Acceptance Criteria → Test Cases`

要求：
1. 每项重要设计规则至少关联一个正向示例；涉及边界、权限、否定结论或状态转换时，还应有关联反例/边界示例。
2. 每个测试用例必须能追溯到一个或多个已审阅场景、设计规则和验收条件；不能只因实现方便而凭空定义预期行为。
3. 同一场景可以导出多个测试：正常路径、边界条件、异常路径、权限拒绝、并发/版本变化及回归测试。
4. 测试失败应反馈到场景、规则或实现假设；不得只修改测试以迁就实现。
5. 场景或规则变化时，检查其派生设计和测试依赖，标记需要复核的项目；不得静默使旧测试失去适用边界。
6. 示例库不是把所有聊天记录永久搬入上下文。保留经筛选、有持续设计/验证价值的场景及其必要来源引用；讨论形成过程按 Outcome-Centric Retention 归纳保存并按需检索。

### 16.3 初始软件开发示例（AI-authored，待逐项审阅）

以下是依据已讨论原则整理的**初始示例草案**，用于检验认知模型是否能表达真实的软件开发协作；它们不是新增的用户事实，也不代表实现已具备相应能力。

**SD-EX-01：用户要求只读代码评审，LLM 识别权限边界**
- 场景：用户要求评审指定仓库和分支的代码。LLM 判断需要读取代码，并明确本次操作是只读评审。
- 用户视角：希望 LLM 直接检查代码级证据，不希望把阅读 PC/ProjC/KB 或明确要求的只读评审变成重复、无意义的逐次确认。
- LLM 视角：先确认目标仓库/ref 与评审范围；使用现有连接和后端可见性。若当前权限覆盖目标，可只读执行；若需要扩大资源范围，提出最小化授权请求。
- 认知/授权边界：用户任务指令、Capability Request、Capability Authorization 是不同对象；read_code 不包含 run_tests、write_files、commit、PR 或 merge。
- 预期行为：记录任务范围与实际读取来源；缺少权限时请求授权；不得将只读授权扩展为写入或执行权限。
- 可导出测试：范围内只读成功；范围外资源拒绝；授权被拒绝/撤销；尝试写入或执行时权限校验失败。

**SD-EX-02：测试失败形成有边界的否定性认知**
- 场景：某分支在特定 Windows 环境和依赖版本下，一项测试失败。
- 用户视角：希望失败原因和适用范围被保留，避免后续重复踩坑；但不能把一次失败泛化为该方案在所有环境都不可行。
- LLM 视角：记录 Failed Validation，关联 commit、测试名称、运行环境、依赖版本、日志/CI run 和已知限制；区分观察到的失败与推测原因。
- 认知/证据边界：测试失败证明指定条件下未通过，不自动证明代码设计错误；若根因尚未确认，应保留为假设。
- 预期行为：当前认知投影保留失败经验和范围；环境、版本、约束、证据或方法变化时触发 Review Required；新验证形成新版本，不覆盖旧记录。
- 可导出测试：失败结果被正确分类；缺失环境信息时标记不完整；环境变化触发复核；复核前仍显示旧范围；新结果可确认、缩小或推翻旧结论。

**SD-EX-03：跨 Subject 发现代码证据，但不自动采用**
- 场景：当前 Subject 讨论某项架构设计时，LLM 在另一个 Subject 中发现相关实现证据或历史结论。
- 用户视角：希望系统能利用已有知识，避免重复调查。
- LLM 视角：发现相关项后，说明来源 Subject、版本、证据和相关性；建议采用为引用，而不是直接写入当前 Subject 的事实或结论。
- 认知边界：Automatic Discovery 不等于 Adoption；引用保留来源归属和版本；当前 Subject 需要形成自己的解释。
- 预期行为：用户/当前讨论明确采用后建立引用；来源版本变化时触发 Review Required，不自动改写当前结论。
- 可导出测试：发现但未采用时当前认知不变；采用后出现有来源版本的引用；来源变化后引用标记过期/待复核；源 Subject 的修订不覆盖当前 Subject 结论。

**SD-EX-04：用户与 LLM 对方案可行性存在分歧**
- 场景：用户认为某实现方案值得保留；LLM 根据当前证据认为它存在严重风险。
- 用户视角：保留自己的 Position，不因 AI 反对而被覆盖。
- LLM 视角：独立保留 AI Position，给出前提、证据、反例和不确定性；可以建议验证，不得将自身判断写成双方共识。
- 认知边界：双方观点分别归属 User Perspective / AI Perspective；分歧本身有持续价值；Joint Conclusion 只有双方明确认可才形成。
- 预期行为：两种立场及其证据并存；新增证据可促使任一方修订自己的立场；沉默不构成认可。
- 可导出测试：AI 反对不删除用户观点；用户未回应不产生 Joint Conclusion；双方明确认可后才形成共同结论；AI 修订自身立场不改写用户立场。

### 16.4 示例库的后续维护

初始示例应随 HCI 设计讨论逐步扩展，优先覆盖 Goal/Subject 生命周期、认知提取、证据与来源、分歧、否定结论、上下文采用、授权、执行快照、人工验收和恢复/复核。每次讨论形成新规则时，检查是否需要新增或修订示例；示例变化同时检查对应设计与测试追溯。

本节确认的是“以软件开发场景示例驱动设计与测试”的方法原则。示例的具体内容仍按各自状态逐项审阅；本节不批准任何实现、数据库、API 或测试执行。

## 17. Candidate → Active：认知项纳入当前认知状态（用户已确认原则）

**决策：Candidate → Active 可以由 LLM 自动完成，但必须明确认知项进入哪个认知空间、属于哪个来源主体/视角、依据是什么，以及其认知性质和不确定性。** 自动晋升不代表事实已验证、另一方已认可或双方已达成共识。

### 17.1 三个独立维度

认知项的 Lifecycle、Epistemic Status、Endorsement/Verification 必须分开表达：

- **Lifecycle**：Candidate、Active、Archived、Superseded（具体完整生命周期及状态转换仍需后续规范化）。
- **Epistemic Status**：Question、Fact、Assumption、Position、Argument、Conclusion 等。
- **Endorsement / Verification**：认可关系与证据验证状态分别记录，不得合并为一个可信度状态。

因此，以下组合均可能成立：
- Active + Assumption + Unendorsed；
- Active + Fact + Verified；
- Active + Position + Contested。

Active 仅表示该认知项已纳入对应认知空间的当前有效状态，后续 Context Builder 可按任务相关性选取；不表示它必然进入每次执行上下文。

### 17.2 自动晋升规则

LLM 可在讨论过程中持续评估 Candidate。满足以下条件时，可以自动晋升为对应认知空间中的 Active：
1. 与当前 Goal / Subject 有明确关联；
2. 对后续讨论、设计、决策或验证具有持续价值；
3. 来源、归属和必要的来源链可以识别；
4. 能正确表达认知性质、证据状态和不确定性；
5. 不违反独立认知视角、跨 Subject 明确采用、权限或人工决策边界。

晋升记录至少说明目标认知空间、所属视角、来源、晋升理由、依据和状态。不能满足条件时可继续保持 Candidate；没有持续价值的临时信息不必进入长期认知状态。

### 17.3 按来源区分的纳入规则

- **用户明确表达且有持续价值的内容**：进入 User Perspective 的 Active，不需要 AI 批准；AI 可以质疑，但不能阻止用户观点被如实记录。
- **LLM 独立形成且有持续价值的内容**：可以进入 AI Perspective 的 Active；必须标明 AI 来源、推理依据和不确定性，不得伪装为事实或用户观点。
- **双方讨论中的问题、证据、分歧和工作结论**：可进入 Shared Deliberation State 的 Active；这不自动表示双方共同认可。
- **跨 Subject / Goal 发现的内容**：发现时保持 Candidate；说明来源、版本和相关性。经当前 Subject 明确采用后，才能作为 Active Reference 纳入；引用保留来源归属和版本。
- **External Evidence / Repository Evidence**：可以在与当前 Goal/Subject 相关且来源可定位时纳入 Active Evidence；Verification 状态独立记录。纳入不等于 Verified。
- **Derived 内容**：必须保留来源链、推导关系和不确定性，不能把推导结果提升为未经验证的事实。

### 17.4 软件开发场景验证

以下示例对应第 16 节 SD-EX-01 至 SD-EX-04，作为 Candidate → Active 规则的初始验证场景：

- **SD-EX-01 只读代码评审**：用户明确要求的评审目标进入 User Perspective Active；LLM 发现的额外目录/范围先作为 Candidate 或能力请求，不因认知晋升扩大代码访问权限。
- **SD-EX-02 测试失败**：与当前 Goal 相关的失败记录可进入 Active Evidence / Negative Finding；推测根因仍标记 Assumption；一次失败不得推导为所有环境均不可行。
- **SD-EX-03 跨 Subject 证据**：检索发现先是 Candidate；明确采用后建立带来源版本的 Active Reference；源版本变化触发 Review Required。
- **SD-EX-04 双方分歧**：用户 Position 与 AI Position 分别进入各自 Perspective 的 Active；分歧进入 Shared Deliberation State；未获双方明确认可不得生成 Joint Conclusion。

### 17.5 状态使用边界

Candidate 可以在当前讨论中被提及、评估或作为待核实线索，但必须标明其候选状态；不得作为当前有效认知前提静默使用。Active 可以按任务相关性被 Context Builder 选取；Archived / Superseded 不作为当前默认认知，但可按需追溯。具体状态转换、归档条件、冲突合并、撤回和重新激活规则仍需后续讨论。

本决策确认认知项自动纳入当前认知状态的原则与边界，不批准任何数据库 schema、API、实现或测试执行。

## 18. Active 退出与认知项失效处理（用户已确认方向）

认知项不再适用于当前工作时，不应通过删除或静默覆盖处理。系统必须区分“是否仍属于当前有效认知状态”与“认知内容本身是否仍然有效”。

### 18.1 生命周期退出状态

- **Archived**：认知项不再属于当前 Active 状态，但仍有历史、解释或未来参考价值。归档不表示该项错误或失效。
- **Superseded**：认知项已被明确的新认知项替代。必须建立 superseded-by / supersedes 关系，保留旧项及其适用范围、来源和历史。
- 从 Active 转出时，应记录触发原因、时间/版本、执行者或触发机制，以及必要的关联对象。不能仅因不常用或暂时未加载就自动归档。

### 18.2 失效是独立维度

**Invalidated 不作为与 Archived、Superseded 并列的生命周期状态。** 它表达认知项或其依据的有效性状态，必须与 Lifecycle 分开记录。

例如：
- Active + Invalidated：该项仍需出现在当前认知状态中，以明确提示其已失效、不可再作为有效前提使用，等待复核或替代。
- Archived + Invalidated：该项已退出当前状态，且其有效性已被否定或失效。
- Superseded + Verified：旧项在其原适用条件下可能仍然成立，但当前工作已采用新项；被替代不代表旧项错误。
- Archived + Valid：该项不再当前使用，但在原范围内仍有效。

失效必须记录具体失效对象、依据/证据、适用边界和影响范围。失效不自动删除认知项，也不自动证明其历史上从未成立。

### 18.3 转换与依赖处理

- **Active → Archived**：当前工作不再需要该项，但没有明确的新认知项取代它；保留检索与恢复能力。
- **Active → Superseded**：存在明确替代项；记录替代关系和新旧适用范围。替代项应独立评估并形成，不得仅靠覆盖旧项产生。
- **Active + Invalidated**：发现证据、条件或版本变化使该项失效时，先标记失效及其边界；评估依赖该项的论证、结论、Subject Outcome 和 Goal Synthesis，必要时标记 Review Required。不能因失效就自动将其归档，因为失效信息本身可能是当前工作必须看到的认知。
- 失效项后续经复核恢复有效，应记录新的验证/复核结果及依据；不得抹除此前失效记录。
- 归档项可在相关工作重新出现时恢复为 Active，但须检查其原适用范围、证据和版本是否仍成立。

### 18.4 软件开发场景示例

- 测试失败仍是有效的历史证据，但当前迭代不再依赖：可 Archived；不能把它描述成失败从未发生。
- 某实现方案已由新方案替代：旧方案 Superseded，保留替代关系；不推断旧方案在所有条件下都错误。
- 某依赖版本升级后，原兼容性结论不再成立：原结论标记 Invalidated 或 Review Required（视证据是否足以确认失效），检查依赖该结论的设计和验收条件。
- 某用户观点被用户修订：保留原观点的历史版本及修订关系；新观点进入对应 User Perspective，不能静默改写旧记录。

本节确认 Archived / Superseded 属于生命周期退出状态，Invalidated 属于独立有效性维度。具体字段、事件类型、转换守卫和自动化策略仍需后续设计，不构成实现授权。

## 19. Subject DDD 认知、权威领域对象与讨论工作区（用户已确认方向）

### 19.1 单一权威领域对象

- Domain Object 只有一份权威定义；PC 可以引用 ProjC 中的 Domain Object，不代表 PC 和 ProjC 各自复制或维护一份领域对象。
- 不将 PC / ProjC 描述为两套可能互相冲突的 Domain Model。它们之间的引用关系不产生第二份领域对象所有权。
- Subject 不拥有 Domain Object，也不建立另一份权威定义；Subject 维护的是围绕领域对象形成的工作认知。
- 本节描述概念上的权威关系，不推断当前实现已完全满足该目标契约。

### 19.2 Subject 持续维护完整领域对象认知

**决策：讨论过程中，LLM 应持续、增量地更新当前 Subject 的领域认知；Subject 工作认知需要保留讨论所需的完整 Domain Object 内容，而不只是对象 ID 或引用。**

完整领域对象认知应足以支持当前讨论，例如对象含义、属性及语义、业务规则、生命周期/状态转换、约束及与其他领域对象的关系。具体内容按对象实际定义而定。

需要区分：
- 权威 Domain Object：唯一正式定义及其权威版本。
- Subject 的领域工作认知：当前讨论所理解和维护的完整对象内容及其来源/版本关联；不是第二份权威定义。
- Per-Execution Context Manifest：记录某次模型执行实际使用了哪些对象内容、来源版本和快照/Artifact。Subject 保留完整工作认知，不意味着每次模型调用都无条件注入所有领域对象；具体执行上下文仍按任务相关性组装，并可验证实际输入。

讨论中形成对对象的不同理解或拟议变化时，应保留在 Subject 工作认知中并标明其认知性质、来源和状态，不得静默写回权威 Domain Object。

### 19.3 领域对象变更分类推迟到开发规划阶段

**决策：讨论阶段不要求 LLM 将领域认知变化提前分类为 Domain Object 的新增、修改或删除。** 讨论阶段重点是持续形成和维护目标领域认知，而不是提前决定最终变更操作。
当 Goal 达到可进入开发规划的状态，并生成 Development Task、WorkPackage 等开发管理对象时，LLM 才结合当前权威领域模型与讨论形成的目标领域认知，分析实际需要：
- 新增、修改或删除 Domain Object；
- 修改对象之间的关系、业务规则或其他领域定义；
- 或者无需修改领域模型，只需调整代码实现、测试或其他工程资产。
因此，讨论中形成新的领域认知不等于权威领域对象已经发生变化；讨论成果也不必然要求 Domain Model 发生 CRUD 变更。正式领域变更仍须遵循相应的授权、评审和执行边界。

### 19.4 讨论工作区 UI：Chat + Subject
**决策：讨论界面采用左右两个职责分离的工作区域。**

- 左侧 Chat：用户与 LLM 的交流入口，用于提问、讨论、质疑、推理和推进当前 Goal。- 右侧 Subject Workspace：持续呈现当前 Subject 的认知状态，尤其是当前讨论涉及的 DDD 对象；它不是 Chat 的附属摘要，而是独立、持续维护的认知工作界面。

右侧可提供至少以下能力：
- 浏览当前 Subject 涉及的领域对象；- 查看对象之间的关系、版本和必要的同步/复核状态；
- 主动刷新当前 DDD 设计；
- 检查 Subject 当前形成的领域认知；
- 查看领域模型变化可能影响的认知项，并进行纠正或复核。

### 19.5 DDD 对象摘要列表与详情交互

**决策：右侧 DDD 对象默认显示摘要；用户单击对象后查看完整详情。**

- 列表默认展示对象名称、类型、简短摘要，以及必要的版本和状态信息。
- 单击对象后展示完整 Domain Object 定义，包括其实际具有的属性、业务规则、生命周期/状态转换、约束和关系。
- 详情视图应清楚区分权威领域定义与当前 Subject 的工作认知/讨论中形成的拟议理解，避免将工作认知误认为已正式生效的领域定义。
- 完整对象内容仍须保留在 Subject 认知工作状态中；UI 默认摘要只是呈现策略，不是缩减认知内容。

### 19.6 主动刷新与认知复核

用户可以主动触发“刷新 DDD 当前设计”。刷新不只是替换界面数据，而应：
1. 从唯一权威来源获取当前 Subject 涉及的最新 Domain Object 定义及精确版本；
2. 与 Subject 当前持有的领域工作认知比较；
3. 识别新增、修改、删除及关系变化；
4. 更新 Subject 的领域认知上下文，同时保留来源和版本；
5. 定位可能受影响的 Claim、Assumption、Argument、Conclusion、Decision 等认知项；
6. 对确有影响或尚待确认的认知项标记 Review Required，并检查 Subject Outcome / Goal Synthesis；
7. 保留旧版本、旧认知及其适用范围，不静默覆盖。

必须区分：
- **Refresh**：从权威来源取得最新领域定义；
- **Cognitive Update**：LLM 根据最新定义更新当前 Subject 的领域理解，并复核相关认知；
- **Formal Domain Change**：通过开发规划及授权流程正式改变权威领域定义。

三者不是同一个操作。刷新本身不授权修改权威 Domain Object，也不自动证明旧认知错误。

本节记录用户已确认的概念方向和交互决策；具体数据结构、刷新冲突处理、对象版本协议、UI 组件和实现策略仍待后续设计，不构成实现授权。


## 20. Subject 认知封装、Public Outputs 与跨 Subject 影响分析（用户已确认方向）

### 20.1 Goal Domain Context 的范围

**决策：Goal Domain Context 只包含完成当前 Goal 所涉及的 Domain Object，不要求包含整个 Domain Model。**

- Goal Domain Context 记录目标相关的权威领域对象、关系、来源及精确版本。
- 对象是否纳入以完成 Goal 的必要性和相关性为准；不因对象存在于权威 Domain Model 中就自动纳入。
- Goal Domain Context 是目标范围内的领域参照与协调上下文，不是第二份权威 Domain Model。
- 多个 Subject 可以分别引用 Goal Domain Context 中的同一权威对象，但各自维护独立的工作认知。

### 20.2 Subject Cognitive Boundary：认知封装与成果接口

**决策方向：Subject 是具有独立认知封装、对外成果接口和独立生命周期的协作单元。**

借用 class 的 public/private 封装思想，但这是认知与协作边界，不是编程语言访问控制的直接映射。

每个 Subject 包含：

- **Private Cognition**：Subject 内部持续维护的认知状态，包括 User Perspective、AI Perspective、Shared Deliberation State、Claims、Assumptions、Arguments、Evidence、分歧、探索过程，以及有持续价值的形成依据和历史引用。它们默认不全部进入 Goal 的常规上下文。
- **Public Outputs**：Subject 主动向所属 Goal 发布的成果接口。Goal 可消费这些成果，而不需要读取 Subject 的全部内部认知。
- **Lifecycle**：Subject 独立创建、拆分、合并、暂停、恢复、结束或废弃；生命周期变化不得抹除已发布成果的来源和历史。

Private 不等于不可访问或永不共享。Goal/其他 Subject 可以在需要时请求或发现相关内部信息，但发现不等于采用；跨边界采用仍须保留来源和版本，并遵守既有明确采用原则。

### 20.3 Public Outputs 的候选类型

Public Outputs 是 Subject 的对外成果，不只是最终结论。候选类型包括：

- **Conclusion**：当前形成的结论；
- **Decision Proposal**：提交 Goal 考虑的决策建议；
- **Constraint**：对 Goal 或其他成果构成的约束；
- **Open Issue**：尚未解决且影响 Goal 的问题；
- **Dependency**：对其他 Subject 成果的依赖或请求；
- **Outcome**：Subject 对 Goal 的阶段性或最终贡献。

每个 Output 至少应有稳定身份、所属 Subject、版本、内容、来源/依据、状态和适用范围。具体类型与字段仍待后续规范化。

### 20.4 Public Output 生命周期与 Goal 消费

候选状态：

- **Draft**：Subject 内部形成，尚未发布给 Goal；
- **Published**：已发布，Goal 可以评估和消费；
- **Updated**：已发布成果发生实质更新，原消费方需要重新评估；
- **Withdrawn**：Subject 撤回该成果，保留撤回原因和历史；
- **Superseded**：已有新成果取代，保留新旧关系。

**Published 不等于 Accepted。** Subject 发布成果不代表 Goal 已认可；Goal 的采纳、综合和验收仍由 Goal Synthesis / Goal Assessment 处理。Goal 不得把一个 Subject 的成果自动描述为其他 Subject 的共同结论。

### 20.5 跨 Subject 成果依赖

**决策：Subject 之间必须能够表达成果级依赖，以支持变更影响分析；不能仅依赖粗粒度 Subject 之间的关系。**

候选关系：

- **Depends On**：某 Public Output 的成立或适用依赖另一个 Output；
- **Constrains**：一个 Output 对另一个 Output 形成约束；
- **Derived From**：一个 Output 从另一个 Output 推导而来；
- **References**：仅引用来源，不表示存在实质依赖。

关系应定位到具体 Output 及其版本，并保留来源。仅有 References 不应自动推断为实质依赖。

### 20.6 Public Output 更新后的跨 Subject 影响分析

**决策：Subject 更新、撤回或替代已发布成果时，Goal 不仅重新评估 Goal Synthesis，还必须分析其他 Subject 是否依赖该成果并受到影响。**

建议流程：

1. 记录 Public Output 的新版本、更新/撤回/替代状态及变化内容。
2. 沿成果级依赖关系查找直接和间接受影响的 Public Outputs、Subject Outcomes 及 Goal Synthesis。
3. 对每个候选影响进行语义分析，区分确定影响、待复核影响、未知影响和无影响。
4. 检查影响是否破坏既有成果的前提、约束、推导或适用范围。
5. 对受影响 Subject 标记 Review Required；若旧成果已不再兼容当前更新，则标记 Breaking Change，并明确需要继续修复的事项。
6. 通知用户：哪些 Subject 受影响、影响依据、哪些成果需要复核或修复、修复依赖及当前阻塞。
7. 受影响 Subject 在自己的认知边界内继续修复，并发布更新后的 Public Outputs。
8. Goal 根据更新后的成果重新进行 Synthesis / Assessment；修复完成前，不得把受影响成果继续显示为无条件有效。

影响判断候选状态：

- **No Impact**：有依据地确认不受影响；
- **Review Required**：需要受影响 Subject 复核，尚不能确定是否需要修改；
- **Breaking Change**：原成果与更新后的依赖不兼容，需要修复或重新设计；
- **Unknown Impact**：证据或依赖信息不足，无法可靠判断。

Breaking Change 不等于系统自动完成修复。LLM 应提出修复目标、受影响成果和依赖关系，并在对应 Subject 中继续推进；不得静默改写其他 Subject 的认知或伪称修复完成。

### 20.7 Goal 通知与人工可见性

- 已发布成果发生实质更新、撤回或替代时，Goal 应收到状态变化并启动影响分析。
- 有受影响 Subject 时，必须向用户明确报告受影响主体、影响等级、依据及待办修复。
- 仅引用但无实质依赖的 Subject 不应被无差别标记为 Breaking Change。
- 通知是当前交互内的协作反馈，不授权 AI 在后台主动联系用户或创建 unsolicited interaction。
- 具体通知呈现、修复任务拆分、阻塞传播和自动重新评估策略仍待设计。

本节记录用户已确认的架构方向；Public Output 类型/状态 schema、依赖图数据结构、影响分析算法、修复工作流和 API 仍待设计，不构成实现授权。

## 23. Conversation 处置、Subject 成果与 CUT 应用边界（用户已确认）

### 23.1 Conversation 生命周期

Conversation 是一次持续进行的讨论与认知形成过程。在最终处置前保持 Active：
- 用户与 LLM 可以持续讨论；Goal 可以重新讨论、修改、拆分、替换或废弃。
- Subject 可以动态创建、更新、拆分、合并、暂停、恢复或废弃。
- Subject 的 Private Cognition 与当前 Public Outputs 持续演进。
- 讨论形成的结论不因形成或发布就自动成为正式领域定义、正式项目认知或已授权开发工作。

Conversation 最终处置有两条路径：
- **Applied**：本次讨论成果经授权正式应用。
- **Discarded**：本次讨论不再推进应用，保留历史。

在最终处置前，Goal 可以被重新讨论甚至改写。Applied 后，原 Conversation 不再是当前可变工作空间，而成为历史参考；Discarded 后同样保留历史，不将其讨论成果写成正式认知。

### 23.2 Subject 是应用成果的直接来源，不引入 Application Package

**不建立 Application Package。** Subject 已经包含应用所需的成果和上下文：
- Public Outputs：向 Goal 暴露的当前成果；
- Private Cognition：Subject 内部认知、依据、未解决问题和必要来源；
- Conversation History：成果形成过程及历史记录。

正式应用时，直接以相关 Subject 作为 CUT 的输入和来源依据。不得为了传递成果而再创建一份重复的 Application Package。

### 23.3 CUT 与正式认知变更

PC / ProjC / KB 的正式更改由 CUT 发起。CUT 负责根据相关 Subject 的成果确定和执行获授权的正式认知变更，并记录本次变更来源于哪个 Subject。

- Subject 是讨论成果的来源，不是正式认知库的写入机制。
- CUT 是发起 PC / ProjC / KB 正式变更的机制。
- 正式变更记录应能追溯到来源 Subject；通过 Subject 可进一步追溯所属 Conversation 及相关讨论历史。
- 只有经相应授权并实际完成的正式变更，才能被描述为已应用；讨论同意或 Subject 发布本身不构成写入授权。

### 23.4 Development Task 与 WorkPackage 的来源追溯

Development Task 与 WorkPackage 直接记录其来源 Subject。由此可沿 Subject 追溯 Conversation，不需要 Application Package 作为中间来源对象。

并非每个 Subject 或 Conversation 都必须产生 PC / ProjC / KB 变更，也不要求每次讨论都产生 Development Task / WorkPackage；按实际成果和开发需要决定。

### 23.5 Applied 后的权威边界

Conversation Applied 后：
- PC / ProjC / KB 中已正式应用的内容成为相应范围内的权威认知。
- CUT 及正式变更记录保存变更来源 Subject。
- Development Task / WorkPackage 保存来源 Subject，承载后续开发管理。
- Conversation 保留为历史参考，用于追溯当时的讨论、依据和未采纳内容；它不再是正式认知的权威来源。
- 后续发现需要重新讨论的问题，应在新的工作交互中处理，不回写或改写原 Conversation 的历史。

Conversation 历史记录不可被后续讨论改写；这不限制未来新 Conversation 重新讨论 Goal 或对既有成果形成不同判断。

### 23.6 修订与版本原则
Subject 和 Public Outputs 不建立独立版本库。Subject 维护当前有效的内部认知和对外成果；其变化通过所属 Conversation 的历史记录及必要的变更通知追溯。该原则不取消正式 PC / ProjC / KB 对象自身既有的版本、修订或变更记录机制。

本节不定义 CUT 的内部算法、事务模型或具体接口，也不构成实现授权。
## 24. Context Manifest 持久化边界（用户已确认）

Context Builder 为每一次实际 LLM Model Execution 生成独立、不可变的 Context Manifest。Manifest 记录该次执行实际使用的上下文选择与来源关系，但不要求持久化完整 Context Package 正文。

已确认原则：
1. 每次实际 Model Execution 均有独立 Manifest；后续执行产生新 Manifest，不回写旧记录。
2. Manifest 至少保留实际加载内容的来源身份、精确版本/revision 或可用的 content hash、选择结果及必要摘要。
3. Manifest 可记录哪些内容被纳入、引用、排除、截断或未能解析，以及必要的构建策略/版本信息。
4. 完整认知正文仍由 PC、ProjC、KB、Conversation、Goal、Subject 等原有权威来源维护；Manifest 不成为第二套认知存储。5. 不要求每次执行都复制或长期保存完整 Context Package。是否需要保存特定 Context Artifact、最终模型输入的可验证材料及其保留期限，仍须结合审计、复现和数据保留要求另行设计。
6. Manifest 的不可变性针对已经完成的执行记录；来源对象后续变化时，不修改历史 Manifest，而是由新执行引用新版本。

本决策确认 Manifest 与完整 Context Package 的持久化边界，不代表已经确定具体 schema、存储策略、保留期限或实现方案。
## 25. 上下文分类、选择与预算不足处理（用户已确认）

Context Builder 按当前 Model Execution 的任务需要，将候选上下文分为三类：

1. **Necessary Context（必要上下文）**：完成当前任务所必需的信息，必须纳入本次执行上下文。必要上下文不能仅因 Token Budget 不足而被静默裁剪。
2. **Relevant Context（相关上下文）**：与当前 Goal、Subject 或具体任务相关，但并非完成本次执行的绝对前提。Context Builder 根据相关性、重要性及可用预算选择和排序。
3. **Discoverable Context（可发现上下文）**：可能有帮助、值得提示或进一步检索的信息。发现本身不意味着自动加载，更不意味着当前 Subject 已采用其观点或结论。

### 25.1 选择优先级与认知边界

- 上下文选择首先保证任务正确性、必要约束、适用范围、关键证据和认知边界，其次才优化 Token 成本。
- 不得为了节省 Token，静默丢弃重要的否定结论、未解决分歧、Review Required、Breaking Change 或其他会改变结论适用性的内容。
- 跨 Subject 内容遵守 Automatic Discovery, Explicit Adoption：可发现并提示，但不得把发现结果自动写入当前 Subject 的认知或当作已采用结论。
- Relevant Context 可因预算限制而排序、摘要或省略，但必须在 Manifest 中保留相应选择/转换/省略信息；摘要不得改变原意、来源归属或不确定性。
- Discoverable Context 可只记录发现结果或引用，不必进入最终模型输入。

### 25.2 必要上下文无法完整加载

如果必要上下文无法解析、访问或在当前执行约束下完整纳入，Context Builder 必须显式报告缺失、失败或预算冲突，不得伪装成上下文完整。

后续行为按影响决定：
- 不影响当前任务可靠性：记录不确定性或限制后继续；
- 可以在明确假设下安全推进：标注假设和适用边界后继续；
- 会实质影响结论、目标范围或验收可靠性：请求澄清，或暂停受影响步骤并标记 Blocked；
- 涉及权限或访问边界：遵守既有授权规则，不得通过裁剪或替代来源绕过权限。

Token Budget 是上下文编排约束，不是降低认知正确性、越过认知边界或静默丢失关键约束的理由。

本节确认上下文分类与预算不足时的处理原则；相关性算法、优先级计算、压缩策略、Token 预算分配及具体 schema 仍待设计，不构成实现授权。

## 26. Subject Public Outputs 作为跨 Subject 默认协作接口（用户已确认）

**决策：Context Builder 在跨 Subject 获取认知信息时，默认以其他 Subject 的 Public Outputs 为边界；不直接读取其他 Subject 的 Private Cognition。**

- 当前 Active Subject 的上下文可以使用该 Subject 自己的 Private Cognition 与 Public Outputs，并仍按当前 Execution 的任务相关性进行选择。
- 对其他 Subject，Context Builder 默认只发现、读取和引用其已发布的 Public Outputs。Public Outputs 是 Subject 之间默认的认知协作接口。
- 其他 Subject 的 Private Cognition 保持内部认知边界，不作为跨 Subject 的常规上下文来源；不因语义相似、共享 Domain Object 或一般相关性而自动读取。
- 只有在 Public Output 明确提出进一步调查需求，或跨 Subject 影响分析确实需要深入核查时，才进入显式的跨 Subject 深入调查流程。该流程须遵守既有访问权限、任务范围和来源追溯规则；不能把例外变成默认扫描。
- 深入读取、发现或引用其他 Subject 的 Private Cognition，均不等于当前 Subject 已采纳其中观点或结论。跨 Subject 认知仍遵守 Automatic Discovery, Explicit Adoption。
- Public Output 的 Published 只表示成果已由来源 Subject 对外发布，不代表 Goal 已接受，也不代表其他 Subject 已采纳；Goal Acceptance 仍由 Goal 独立评估。
- Context Builder 可基于 Public Output 识别潜在依赖、冲突或影响并产生 Warning / Review Required 线索，但不得直接修改来源 Subject 的 Private Cognition 或替其完成修复。

这项边界进一步明确：Subject 通过 Public Outputs 协作，而不是通过共享或自动合并彼此的内部认知空间。

### 26.1 尚待设计

- Public Output 生效状态与跨 Subject 可见性的具体实现；
- 尚未生效内容的定向预览共享权限、接收范围和撤销机制；
- Public Output 检索、相关性判定和失效引用处理；
- 何种情形构成需要深入调查的充分条件、请求/授权方式和审计记录；
- 深入调查时可访问的 Private Cognition 范围、最小披露原则及结果如何返回当前 Subject；
- Public Output 与 Necessary / Relevant / Discoverable、Required Input / Constraint / Evidence / Warning 等上下文分类和角色的映射规则。

本节确认跨 Subject 的默认认知边界与协作接口，不批准具体算法、schema、API 或实现。

## 27. Public Output 的简化状态与透明影响处理（用户已确认）

**核心决策：Public Output 只保留两个状态：生效（Effective）与失效（Ineffective）。** 不再使用 Published、Withdrawn、Superseded 等多个生命周期状态，也不引入 Revision 或独立版本管理。

| ID | 决策 | 状态 |
|---|---|---|
| CTX-18 | 生效的 Public Output 默认可被其他 Subject 发现和引用；发现或引用不等于采纳、认可或 Goal Accepted | User-confirmed |
| CTX-19 | Public Output 不建立 Revision，也不采用独立版本管理；引用指向稳定的 Output 身份，内容可持续更新 | User-confirmed |
| CTX-20 | Public Output 更新或生效状态改变时，系统检查依赖该 Output 的其他 Subject，判断其认知和成果是否仍适用 | User-confirmed |
| CTX-21 | 影响结果按实际语义影响区分无实质影响、Review Required、Breaking Change、Unknown Impact；不得仅因存在引用就自动认定为 Breaking Change | User-confirmed |
| CTX-22 | Public Output 的历史变化通过所属 Conversation 的历史和必要通知追溯，不另建 Output 版本历史 | User-confirmed |
| CTX-23 | 尚未对外生效的工作内容默认仅在来源 Subject 内可见；如需提前让其他 Subject 参与，可显式定向共享，并清楚说明其尚未生效；共享不等于正式生效或接收方采纳 | User-confirmed |
| CTX-24 | 生效的 Public Output 修改内容后仍保持生效，不要求重新发布或额外审批；系统自动检查依赖并在适用性可能变化或不确定时标记 Review Required | User-confirmed |
| CTX-25 | Public Output 只允许在生效与失效之间切换；不再区分 Published、Withdrawn、Superseded 等多个生命周期状态 | User-confirmed |
| CTX-26 | 失效的 Public Output 不再作为当前有效成果被其他 Subject 自动发现；既有引用保留并参与影响检查，历史仍可追溯；失效不等于删除 | User-confirmed |
| CTX-27 | 状态切换和内容修改的影响必须向用户透明说明：会改变什么、影响哪些 Subject、系统将采取什么动作，以及系统不会自动修改或修复什么 | User-confirmed |

### 27.1 简化状态与行为规则

1. **生效（Effective）**：Output 对外可见，其他 Subject 可以发现和引用；这不表示其他 Subject 已采纳，也不表示 Goal 已接受。
2. **失效（Ineffective）**：Output 不再作为当前有效成果对外自动发现，但保留 Output 本身、历史引用和 Conversation 追溯关系；不删除既有引用。
3. **内容修改**：生效 Output 修改后仍保持生效，不需要重新发布；系统检查依赖影响。
4. **状态切换**：用户可在生效与失效之间切换。失效后可以再次生效；重新生效仍须检查既有依赖和适用性。
5. **尚未生效的工作内容**：默认属于来源 Subject 的内部工作内容，不作为对外生效的 Public Output。若需要提前共享，只向指定 Subject 定向提供，并明确标注“尚未生效/预览”；这是可见性安排，不增加第三种 Output 生命周期状态。
6. **影响检查**：按实际语义判断 No Material Impact、Review Required、Breaking Change 或 Unknown Impact。引用存在本身不代表发生 Breaking Change。
7. **认知边界**：系统不得自动改写其他 Subject 的 Private Cognition，不得替其完成修复，也不得把未完成的修复报告为完成。

### 27.2 操作透明度（用户已确认）

用户执行“生效 / 失效”切换或修改 Output 时，系统不得只改变状态而隐藏后果。应以用户可理解的方式说明：

- **会改变什么**：例如该 Output 是否继续作为当前有效成果供其他 Subject 发现。
- **会影响谁**：列出实际依赖该 Output 的 Subject，并说明依赖关系和影响依据。
- **系统准备做什么**：例如执行影响分析、提示相关 Subject 复核、标记 Review Required，或报告 Breaking Change。
- **系统不会做什么**：不会静默修改其他 Subject 的认知，不会自动替受影响 Subject 修复，也不会把“已提示/待复核”说成“已修复”。

影响分析的结果和后续动作应可见、可解释；不得把内部状态机或自动化行为作为用户必须猜测的黑盒。具体界面形式、影响分级算法、schema、API 和执行策略仍待设计。

本节确认 Public Output 的最小状态模型与操作透明度原则，不批准具体 schema、API、算法或实现。


## 28. Subject 边界管理与跨 Subject 分析的双重确认门槛（用户已确认）

### 28.1 LLM 负责维护当前 Subject 的讨论边界

LLM 必须主动判断当前讨论是否仍属于当前 Subject，而不是被动等待用户发现主题偏移：

- 讨论仍属于当前 Subject 的问题，应继续在当前 Subject 内推进。
- 出现相对独立、需要持续研究的问题时，LLM 应提出创建新 Subject，并说明边界理由。
- 讨论焦点转向一个已有 Subject 时，LLM 应提出切换到该 Subject，并说明目标 Subject 和切换理由。
- 普通细节、临时问题或当前问题的必要组成部分，不应仅因主题有所扩展就机械拆分。
- LLM 对边界判断负责，但创建新 Subject 或切换当前 Subject 必须由用户确认；LLM 不得自行执行，也不得从沉默推断同意。

### 28.2 当前 Subject 调整期间只显示浅层潜在影响提示

在当前 Subject 的调整尚未由用户确认完成之前，LLM 可以识别可能涉及的其他 Subject，并以轻量 Tag 提示“可能影响其他 Subject”，必要时列出可能涉及的 Subject。

该 Tag 只表达潜在影响，不启动跨 Subject 深入影响分析，不读取其他 Subject 的 Private Cognition，也不要求用户立即处理。此阶段不得把初步猜测包装成已确认的 Breaking Change 或最终影响结论。

### 28.3 本 Subject 完成与跨 Subject 分析分为两次明确确认

采用两个互不替代的用户确认门槛：

1. **本 Subject 调整完成确认**：LLM 判断当前 Subject 的调整已达到可整理、可供用户确认的程度，主动整理本 Subject 的调整结果，并向用户提出是否确认本 Subject 调整完成。LLM 不得自行宣布完成。用户未确认或暂缓时，继续留在当前 Subject，不启动跨 Subject 分析。
2. **跨 Subject 分析授权**：用户确认本 Subject 调整完成后，系统向用户呈现明确的【分析】操作，并说明可能涉及的 Subject。只有用户明确执行【分析】，才启动跨 Subject 影响分析。确认本 Subject 调整完成本身不构成跨 Subject 分析授权。

跨 Subject 分析应依据 Public Outputs 和显式成果依赖关系开展；确需深入调查时，仍遵守既有权限、最小披露、来源追溯和认知边界规则。分析结果应说明受影响 Subject、影响依据、影响分类及建议后续动作；不得静默修改其他 Subject 的 Private Cognition，也不得替其完成修复。

本节确认 Subject 边界管理责任及两道用户确认门槛，不批准具体 UI、事件、schema、API、算法或实现。

### 28.4 Subject 创建与切换必须逐项确认

**决策：Subject 创建和切换按单个动作逐项确认，不提供一次性批量确认。**

- LLM 每次只提出一个明确的 Subject 动作：创建一个新 Subject，或切换到一个已有 Subject。
- 每项建议须说明具体目标（新 Subject 的拟定主题，或已有 Subject 的身份）及提出该动作的原因。
- 用户必须针对该项动作单独确认；确认只授权该项，不延伸授权其他创建或切换动作。
- 即使 LLM 同时识别出多个可能需要创建或切换的 Subject，也必须逐项提出，完成一项确认后再提出下一项。
- 用户拒绝某项动作时，保持当前 Subject 和讨论焦点；不得将拒绝解释为拒绝其他尚未提出的动作。

该规则适用于新建 Subject 和切换到已有 Subject，确保每次用户确认对应唯一、明确的上下文变化。

## 29. 跨 Subject 影响分析结果的呈现与后续处理入口（用户已确认）

**决策：跨 Subject 影响分析完成后，必须先向用户呈现完整的整体影响分析报告；不得直接将用户带入第一个待处理 Subject。**

- 报告应先呈现全貌，使用户了解本次分析涉及哪些 Subject、各自的影响及其依据。
- 影响结果至少区分 No Material Impact、Review Required、Breaking Change、Unknown Impact。
- 对每个受影响 Subject，说明相关 Public Output 或显式依赖关系、影响理由、可能不再成立的成果，以及建议的后续动作。
- 完整报告呈现后，再组织需要继续 Review、Fix 或调查的 Subject；可分析它们之间的依赖关系并建议处理顺序。
- 报告呈现和处理顺序建议本身不授权切换 Subject、修改其 Private Cognition 或执行 Fix。后续进入某个已有 Subject，仍须遵守逐项提出、用户逐项确认的切换规则。

本节确认结果呈现顺序和用户决策边界，不批准具体报告 UI、排序算法、schema、API 或实现。

### 29.1 待处理 Subject 的优先级建议与进入方式（用户已确认）

- 完整影响报告呈现后，LLM 应结合影响程度、依赖关系和处理顺序，分析并推荐优先处理的 Subject，说明推荐依据。
- 用户可以接受该推荐，也可以自行指定其他待处理 Subject；LLM 不得把推荐顺序当作强制顺序。
- 无论用户接受推荐还是指定其他 Subject，进入该已有 Subject 前都必须单独提出切换并取得用户确认。
- 一次只处理一个切换动作；用户对某次切换的确认不授权后续切换，也不授权对目标 Subject 自动执行 Fix。
- 该推荐是协助用户决策的建议，不改变各 Subject 的独立认知边界和用户授权要求。

本小节确认推荐责任与进入方式，不批准具体优先级算法、UI、schema、API 或实现。


### 29.2 进入待处理 Subject 后的恢复与 Fix 讨论

| ID | 决策 | 状态 |
|---|---|---|
| SUB-24 | 用户确认切换进入待处理 Subject 后，LLM 应先恢复该 Subject 的工作上下文，再讨论修复；不得直接跳到修改或执行 | User-confirmed |
| SUB-25 | 恢复上下文时，应说明该 Subject 原本的目标与问题范围、本次跨 Subject 变化及影响来源，以及需要重新检查的结论、假设或 Public Outputs | User-confirmed |
| SUB-26 | LLM 在上下文恢复和影响定位后提出具体 Fix 目标，与用户继续讨论；提出 Fix 不等于获准修改或执行 | User-confirmed |

进入 Subject 后的顺序为：恢复工作上下文 → 解释本次影响 → 定位待复核成果 → 提出 Fix 目标 → 与用户讨论。任何认知修改或工程执行仍受相应授权边界约束。本决策不批准具体 UI、schema、API 或实现。


### 29.3 Subject 调整期间的持续涟漪影响反馈循环（用户已确认）

Subject 的调整可能持续产生新的跨 Subject 影响。跨 Subject 影响不是一次性检查，也不应成为阻止当前 Subject 合理演进的门槛。

1. **调整期间持续识别**：每次当前 Subject 的实质调整，都可能改变其他 Subject 对其 Public Outputs 或成果依赖的适用性。LLM 应持续识别潜在影响，并及时提醒用户。
2. **轻量 Tag，不打断当前讨论**：当前 Subject 尚未完成时，潜在影响只通过轻量 Tag 提示，可标明可能受影响的 Subject 和简短原因。Tag 更新不打断当前 Fix 讨论，不要求立即切换或处理，也不启动跨 Subject 深入分析。
3. **当前 Fix 方案受到影响时例外提醒**：如果新发现的潜在影响会实质改变当前 Fix 方案、其必要约束或正确性，LLM 必须在当前讨论中明确指出并与用户讨论；不能为了维持讨论连续性而隐瞒。
4. **不阻止涟漪效应**：存在其他 Subject 的潜在影响，不构成阻止当前 Subject 合理调整、更新或形成新成果的理由。系统应记录并提示影响，而不是冻结当前 Subject。
5. **完成后重新分析**：用户确认当前 Subject 调整完成后，系统应基于本轮最终成果重新整理潜在影响，并呈现【分析】操作。只有用户明确点击【分析】，才启动新一轮跨 Subject 深入影响分析；完成确认本身仍不构成分析授权。
6. **循环继续**：新一轮分析若发现其他 Subject 需要 Review、Fix 或进一步调查，则按既定流程先呈现完整报告，再由用户逐项选择并确认切换；进入目标 Subject 后先恢复上下文，再讨论 Fix。该 Subject 后续调整又可能产生新的涟漪影响，继续遵循本节反馈循环。

因此，流程是持续反馈循环：当前 Subject 调整 → 轻量提示潜在影响 → 当前讨论继续 → 用户确认本 Subject 完成 → 用户明确点击【分析】 → 跨 Subject 影响分析与报告 → 用户逐项确认进入待处理 Subject → 讨论并调整该 Subject → 再次识别潜在影响。

本节确认持续影响识别、非阻断提示及完成后的重新分析授权边界，不批准具体 UI、Tag schema、算法、事件、API 或实现。


### 29.4 潜在影响 Tag 的维护与失效（用户已确认）

**决策：潜在影响 Tag 由 LLM 持续维护；Tag 表示当前仍值得关注的潜在影响，不是永久累积的提醒记录。** LLM 可根据讨论和证据变化新增、更新或使 Tag 失效，不要求用户逐个确认这些维护动作。

- **新增**：发现新的、尚未经过正式跨 Subject 影响分析的潜在影响时，增加轻量 Tag；说明可能受影响的 Subject 和简短原因。
- **保留与更新**：原有潜在影响仍成立时保留 Tag；若依据、范围或说明发生变化，应更新其内容，避免继续展示过时描述。
- **失效**：有明确依据表明原潜在影响已不成立时，使对应 Tag 失效，不再作为当前待关注提示。例如相关变化已撤销、对应依赖关系已不再成立，或后续讨论已解决原先的问题。
- **不得仅因暂时没有新证据或当前未观察到影响，就推断潜在影响已经消失。** Tag 失效必须有可说明的依据；不确定时继续保留，并可更新为更准确的不确定性描述。
- **转入正式分析结果**：当用户明确授权【分析】并完成跨 Subject 影响分析后，相关事项不再仅作为潜在 Tag 展示，而应纳入正式分析报告及其影响分类和后续处理流程。Tag 的变化不替代正式分析，也不自动授权切换或 Fix。

Tag 的新增、更新和失效均不得打断当前 Subject 的 Fix 讨论；但若潜在影响会实质改变当前 Fix 方案、必要约束或正确性，仍须按 29.3 的规则及时提出并讨论。

本节确认 Tag 的语义、LLM 维护责任和失效依据，不批准具体 UI、Tag schema、算法、事件、API 或实现。


### 29.5 潜在影响 Tag 按影响事项独立呈现（用户已确认）

**决策：每个潜在影响事项使用独立 Tag 呈现，不将多个影响合并为一个 Tag。**

- 一个 Tag 对应一个潜在影响事项，并明确指出可能受影响的目标 Subject。
- 每个 Tag 附带简短原因，说明当前 Subject 的哪项变化可能影响目标 Subject。
- 不同影响事项分别维护；一个 Tag 的新增、更新或失效不应隐式改变其他 Tag。
- 同一目标 Subject 若存在多个彼此独立的潜在影响，应分别呈现；若多个线索实际描述同一个影响事项，可由 LLM 整理为一个准确的 Tag，避免重复。
- 每个 Tag 遵守 29.4 的维护与失效规则。Tag 只提示潜在影响，不代表正式影响结论，也不授权切换或 Fix。

本节确认 Tag 的呈现粒度和独立维护原则，不批准具体 UI、Tag schema、算法、事件、API 或实现。


### 29.6 潜在影响 Tag 不显示影响程度（用户已确认）

**决策：潜在影响 Tag 只提示可能受影响的 Subject 和简短原因，不显示影响程度或正式影响分类。**

Tag 阶段尚未经过用户授权的正式跨 Subject 影响分析。此时展示高、中、低等程度，容易使用户误以为系统已经完成影响评估。因此：
- Tag 说明可能受影响的目标 Subject。
- Tag 提供简短原因，说明当前 Subject 的哪项变化可能影响目标 Subject。
- Tag 不显示高、中、低等影响程度，也不提前使用正式分析报告中的影响分类。
- 用户明确授权【分析】并完成正式跨 Subject 影响分析后，才在正式报告中使用 No Material Impact、Review Required、Breaking Change、Unknown Impact 等分类。

本节确认潜在提示与正式影响评估的呈现边界，不批准具体 UI、Tag schema、算法、事件、API 或实现。


### 29.7 潜在影响 Tag 在当前 Subject 讨论界面持续可见（用户已确认）

**决策：当前 Subject 存在有效的潜在影响 Tag 时，应在当前 Subject 的讨论界面持续显示。**

- Tag 在当前 Subject 讨论期间持续可见，不要求用户主动打开 Subject 列表或其他页面才能发现。
- Tag 的持续显示不构成讨论中断，不自动触发跨 Subject 深入分析、Subject 切换或 Fix。
- Tag 仍遵守既定维护规则：LLM 根据明确依据新增、更新或使其失效。
- 当 Tag 失效后，不再显示该 Tag。

本节确认 Tag 在当前 Subject 讨论界面中的可见性与非打断性质，不规定具体 UI 布局、位置、样式或实现。


### 29.8 潜在影响 Tag 按最近变化时间排序（用户已确认）

**决策：当前 Subject 的有效潜在影响 Tag 按最近发生变化的时间排序，最近变化的 Tag 排在最前面。**

- 新增 Tag 时，按其新增时间参与排序。
- 已有 Tag 的内容发生实质更新时，按本次更新时点参与排序。
- 未发生变化的 Tag 不因重复观察或无实质变化的刷新而改变排序位置。
- Tag 失效后从当前有效 Tag 列表中移除。

本节确认排序依据与方向，不规定具体时间精度、UI 布局或实现。



### 29.9 【分析】启动专用变更分析 Conversation（用户已确认）

**决策：用户在确认当前 Subject 调整完成后点击【分析】，应启动一个新的、专门针对本次 Subject 变更的 Conversation。** 该 Conversation 以一次已确认完成的 Subject 变更为分析单位，而不是以每个受影响 Subject 为单位。

- **独立上下文**：新 Conversation 的工作上下文围绕本次变更构建，明确变更来源 Subject、变更前后的相关成果，以及本次分析所需的 Public Outputs 和显式依赖关系。不得把其他 Subject 的全部历史讨论无差别混入本次分析上下文。
- **一次变更，一次分析 Conversation**：一次分析可以识别并处理多个受影响 Subject；这些 Subject 的影响报告、优先级建议和后续处理都属于同一次变更分析 Conversation，不为每个受影响 Subject 分别创建一个分析 Conversation。
- **按需恢复目标 Subject 上下文**：用户逐项确认切换到受影响 Subject 时，按既定规则恢复该 Subject 自身的工作上下文，并将本次变更及其影响作为复核依据；恢复上下文不意味着把其全部历史都预先装入分析 Conversation。
- **涟漪效应开启新一轮**：在本次分析 Conversation 中讨论并完成某个受影响 Subject 的调整后，该调整可能产生新的潜在影响。用户确认该 Subject 调整完成并再次明确点击【分析】时，应针对这次新的 Subject 变更启动下一轮独立分析 Conversation，而不是把新的变更混作上一轮的原始分析起点。
- **授权边界不变**：点击【分析】只授权对本次变更开展跨 Subject 影响分析；不授权自动切换 Subject、修改 Private Cognition、自动 Fix 或工程执行。整体报告和逐项确认规则继续适用。

本节确认分析 Conversation 的创建时机、变更粒度和上下文边界，不批准具体 UI、Conversation schema、事件、API、上下文装配算法或实现。



### 29.10 MainConversation 与 Goal 的关系及 Goal 变更入口（用户已确认）

**决策：MainConversation 专门用于讨论、定义和维护所属 Goal；Subject Conversation 与 Change Analysis Conversation 则承担各自独立的具体工作职责，均归属于同一个 Goal。**

- **MainConversation**：围绕 Goal 本身开展讨论，包括 Goal 的提出、定义、目标、范围、约束，以及 Goal 的调整、拆分、替换或废弃；也负责讨论各 Subject 与整体 Goal 方向之间的关系。
- **Subject Conversation**：围绕某个 Subject 的具体领域问题展开工作，形成和调整该 Subject 的认知及 Public Outputs。
- **Change Analysis Conversation**：针对一次已确认完成的 Subject 变更开展专用跨 Subject 影响分析；一次分析可涉及多个受影响 Subject，但上下文只围绕该次变更及必要依赖构建。
- **共同归属**：上述 Conversation 类型均归属于同一个 Goal，不因启动 Subject 讨论或变更分析而自动创建新的 Goal。
- **Goal 变更必须回到 MainConversation**：如果 Subject Conversation 或 Change Analysis Conversation 中发现 Goal 的目标、范围、约束或整体方向可能需要改变，应将发现作为议题带回 MainConversation，与用户讨论；不得在这些专用 Conversation 中直接修改 Goal。
- **授权边界**：在 MainConversation 中讨论 Goal 变化，也不意味着 LLM 可自行应用变更；Goal 的正式调整仍遵循既定用户确认与 Conversation 成果处置规则。

本节确认 Conversation 职责分工、共同 Goal 归属及 Goal 变更入口，不批准具体 UI、Conversation schema、事件、API 或实现。



### 29.11 每个 Goal 唯一的 MainConversation（用户已确认）

**决策：一个 Goal 始终只有一个 MainConversation。** Goal 的讨论与维护历史集中在该 MainConversation 中，不因 Goal 暂停、恢复或调整而创建第二个 MainConversation。

- Goal 暂停或恢复时，继续使用原 MainConversation。
- Goal 的目标、范围、约束发生调整时，仍在原 MainConversation 中讨论和维护。
- Goal 的拆分、替换或废弃等生命周期变化，也不因这些动作自动创建第二个 MainConversation；后续 Goal 关系及承接方式应遵循相应的 Goal 生命周期规则。
- 唯一 MainConversation 是该 Goal 的权威讨论入口，不意味着其中的讨论内容自动成为已生效决策；仍须遵循用户确认及 Conversation 成果处置规则。

本节确认每个 Goal 的 MainConversation 唯一性，不规定 Goal 拆分/替换后的关联模型、具体 UI、Conversation schema 或实现。



### 29.12 Goal 拆分后各新 Goal 建立自己的 MainConversation（用户已确认）

**决策：当一个 Goal 拆分为多个新 Goal 时，每个新 Goal 都应拥有自己的 MainConversation。** 原 Goal 的 MainConversation 保留原 Goal 的拆分讨论、决策及历史；各新 Goal 的讨论和维护则分别在其自己的唯一 MainConversation 中进行。

- 每个新 Goal 分别建立一个 MainConversation，并遵循“一个 Goal 始终只有一个 MainConversation”的规则。
- 原 Goal 的 MainConversation 不转移为任一新 Goal 的 MainConversation，也不因拆分而丢失原有讨论历史。
- 新 Goal 的 MainConversation 应能追溯其来源 Goal 及相关拆分决策。
- 新 Goal 之间的讨论保持分离；不得因为它们来自同一原 Goal 而合并到同一个 MainConversation。

本节确认 Goal 拆分后的 MainConversation 归属原则，不规定新旧 Goal 的生命周期状态、领域对象迁移、成果继承或具体实现。



### 29.13 Goal 被替换时新 Goal 建立自己的 MainConversation（用户已确认）

**决策：一个 Goal 被新的 Goal 替换时，被替换的原 Goal 保留自己的 MainConversation；新 Goal 建立自己的 MainConversation。** 原 MainConversation 保留替换讨论、决策及历史，并记录新旧 Goal 的替代关系。

- 新 Goal 的 MainConversation 负责新 Goal 后续的讨论与维护，并遵循每个 Goal 唯一 MainConversation 的规则。
- 原 Goal 的 MainConversation 不转移为新 Goal 的 MainConversation；原 Goal 的替换讨论、决策和历史继续保留。
- 新旧 Goal 之间应能追溯替代关系及相关决策。
- 替代关系不意味着新 Goal 自动继承原 Goal 的全部讨论、成果或领域对象；继承与迁移规则另行讨论。

本节确认 Goal 替换后的 MainConversation 归属和关系追溯原则，不定义 Goal 状态迁移、成果继承、领域对象迁移或具体实现。



### 29.14 Goal 完成后保留 MainConversation；后续工作创建新 Goal（用户已确认）

**决策：Goal 标记为 Completed 后，保留其原有 MainConversation 及完整讨论历史，不重新开启该 Goal。** 如果之后需要基于已完成 Goal 的成果继续开展新工作，应创建新的 Goal，并为新 Goal 建立自己的 MainConversation。

- 已完成 Goal 的 MainConversation 保留该 Goal 的目标讨论、调整、决策及完成过程，作为完整历史。
- 后续工作通过新 Goal 承载，不将已完成 Goal 重新打开为持续工作的入口。
- 新 Goal 可以明确追溯其来源 Goal 及所复用的成果，但不因此自动继承原 Goal 的全部讨论、成果或领域对象。
- 本节确认完成后的 MainConversation 保留和后续工作入口原则，不定义 Goal 完成判定、归档策略、成果复用或领域对象迁移规则。

本节不批准具体 UI、Conversation schema 或实现。



### 29.15 Goal 只有待确认与已确认两种状态（用户已确认）

**决策：Goal 只有两种状态：待确认（Pending Confirmation）和已确认（Confirmed）。** Goal 不设置 Paused 状态，也不把讨论推进状态建模为 Goal 生命周期状态。

- **待确认（Pending Confirmation）**：Goal 仍处于 MainConversation 的多轮讨论与澄清过程中。用户可能随着讨论加深而调整对问题、目标、范围或约束的认知；MainConversation 持续维护这些变化。
- **已确认（Confirmed）**：用户确认 Goal 后，才可以进入后续正式产出与执行阶段，包括产生 KB、PC、ProjC 等正式认知，以及安排开发任务。
- Goal 从待确认转为已确认，必须由用户明确确认；LLM 不得因讨论看似成熟而自行确认。
- Goal 的讨论与认知调整不等同于暂停或恢复；Subject 的工作推进状态也不改变 Goal 的这两种状态。

本节确认 Goal 的状态集合及确认后的阶段门槛；KB、PC、ProjC 的具体生成/更新规则、Conversation 成果转化机制和开发任务组织方式另行讨论，不在此处预设。


### 29.16 已确认 Goal 的调整采用新的 Goal 调整对话与重新评估流程（用户已确认）

**决策：已确认的 Goal 不因后续调整讨论而退回待确认状态。用户提出对已确认 Goal 的调整时，应新增一次独立的 Goal 调整对话，围绕用户提出的调整范围开展讨论；在该调整对话中重新运行 Goal 澄清与确认流程。**

- **原 Goal 状态保持**：原 Goal 仍保持已确认状态。提出调整、开始讨论或形成调整方案，都不自动撤销原 Goal 的确认，也不把原 Goal 改为待确认。
- **独立调整对话**：每次调整都建立新的 Goal 调整对话，明确记录用户提出的调整范围及其讨论过程。该对话归属于原 Goal，并处于原 Goal 唯一 MainConversation 的管理边界内；它不是第二个 MainConversation，也不改变每个 Goal 只有一个 MainConversation 的规则。
- **重新确认调整结果**：调整对话像初次 Goal 一样，经过多轮澄清、分析和用户确认。只有用户确认本次调整结果后，才将其作为新的已确认 Goal 定义用于后续正式产出与执行。
- **重新评估正式认知**：确认调整结果后，重新检查并处理相关 KB、PC、ProjC 等正式认知，判断哪些需要保留、更新、取消或新增；不得假定所有既有认知都应整体推倒重建，也不得未经评估直接沿用。
- **重新评估开发工作**：同时检查当前开发进度、已有任务及 WorkPackage，判断哪些应取消、哪些应新增、哪些仍然有效但需要调整或重新安排。应基于调整后的 Goal 和实际进度作出判断，不得简单清空既有开发安排或默认原安排全部继续。
- **历史与追溯**：保留原 Goal 定义、此前正式认知及开发安排的历史，并记录本次调整的来源、范围、确认结果，以及认知和 WorkPackage 的重新评估结果。

本节确认已确认 Goal 的调整入口、原确认状态保持，以及调整后正式认知和开发工作的重新评估原则；KB、PC、ProjC 的具体更新/取消规则、开发进度核验方式、WorkPackage 变更策略及具体实现另行讨论。
