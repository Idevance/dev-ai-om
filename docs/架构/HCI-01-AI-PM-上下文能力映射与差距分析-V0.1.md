# HCI-01 AI-PM 上下文能力映射与差距分析 V0.1

- 日期：2026-12-20
- 状态：**Read-only source inspection；architecture mapping proposal；待 Owner 讨论**
- 上级设计：[HCI-01 人机交互与目标驱动协作架构 V0.3](../设计/HCI-01-人机交互与目标驱动协作架构-V0.3.md)
- 实现仓库：`Idevance/ai-pm`
- 固定源码基线：`82529535f1356e0e9e5e7954f738a1336a89ca5c`
- 中央仓库基线：`Idevance/dev-ai-om@2e3697ca9e760da035cfeea7227b6daf684aaeb3`
- 核查类型：定向静态源码/文档读取；非完整 repository audit，非运行时验证，非授权审计。

## 1. 结论摘要

AI-PM 已经具备多种上下文组装、对象引用和执行快照机制。它们不是同一个 Context Builder，也不服务于同一生命周期。

最重要的结论：

1. **已有可复用的上下文构建与快照基础设施，不应重新创建第二套 Context Item 或通用 Context Store。**
2. 已有 Context Anchor、Context Items、InterviewContextBuilder、AnalysisContext snapshot、Task RunContract 和前端历史快照要求，各自职责不同。
3. HCI 的 L1–L5 Context Orchestration 不是把这些机制改名后就完成了。当前核查未发现完整的 Goal + Subject cognition-aware context orchestration。
4. HCI 应新增的是逻辑编排和认知语义：Active Focus、Goal/Subject context composition、cross-Subject discovery/adoption、Context Manifest 和依赖变更的 Review Required。
5. 现有 Discovery 访谈机制可承载澄清问题执行；HCI 应定义跨场景的提问决策策略，而不是另造一套 Question/Answer engine。

## 2. 已核对的实现来源

以下源码均在 `Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c` 读取。Blob SHA 是该基线下实际读取的文件对象标识。

| 文件 | Blob SHA | 核查重点 |
|---|---|---|
| `migrations/0003_conversation_context_anchor.sql` | `27aa70d3faddb97227159d77beeb36ba8b215415` | Conversation-level context anchor |
| `migrations/0019_conversation_context_item.sql` | `110f3237a3bc075f26b40f1ce820b230174a5a91` | Context Item identity/lifecycle/version model |
| `crates/pm-application/src/ai_context_items.rs` | `0a4bc4a64764ad215b12d296a169e7bf425a5f86` | Context Item application behavior |
| `crates/pm-ai/src/discovery_context.rs` | `04620630c4bb090337232c09344112ae7a0f4ba7` | InterviewContextBuilder and prompt projection |
| `crates/pm-ai/src/context.rs` | `7ac03f8079e89015ee379bb618a2639fb347fcd5` | AnalysisContext and run snapshot persistence |
| `crates/pm-ai/src/model.rs` | `be927e3cd663f701cbf967d3b5aaf54bd3b14068` | Analysis context data model |
| `crates/pm-application/src/run_context.rs` | `1e4779059884bfad4eb76e183d3f7648d55c8694` | Task/Run execution contract |
| `crates/pm-application/src/conversation_router.rs` | `5270bb4417c5354e34901ebee7de8a9df2769dc4` | Conversation routing and Discovery handoff boundaries |
| `docs/ui/ai-collab/smark-pm-aic-ui-02-context-management-v1-3.md` | `98f9e180d0d30909fb31cf37a8fc883c92bed62d` | Context management UX requirements |
| `docs/ui/ai-collab/smark-pm-aic-ui-07-conversation-continuity-v1-1.md` | `2748baeae8f86899043c275e8b4deb4f591008d9` | Historical result and conversation continuity |
| `docs/product/ai-pm-dk-c-injection-acceptance-v1.md` | `76792c13d715f49966b11b8b04adc392cf76b316` | Historical design/acceptance evidence for discovery injection |

注意：本报告只覆盖上表定向检查范围。没有完成所有 context injection call sites、Cognition Service interface、all route contracts、provider identity、authorization path 或 end-to-end runtime 的全仓盘点。不得将“本次未发现”表述成“系统绝对不存在”。

## 3. 现有能力分解

### 3.1 Conversation Context Anchor — 会话级定位

来源：`migrations/0003_conversation_context_anchor.sql`

- 存储在 `ai.conversation` 上的 nullable JSONB。
- 用于记录 Conversation 的 Project/Repository 默认上下文定位信息。
- 受结构/key whitelist 和 Project 一致性约束。
- 表示线程级上下文范围提示，不是认知记忆、Subject 状态或每轮实际注入内容的完整记录。

HCI 处置：复用为 L1/L5 的 scope locator，不将它扩展解释成 Subject memory 或 Context Manifest。

### 3.2 Conversation Context Items — 对象级引用

来源：`migrations/0019_conversation_context_item.sql`、`crates/pm-application/src/ai_context_items.rs`

已核对语义：
- 保存对象身份、版本/hash 引用，不复制对象正文作为另一份权威对象。
- 对象类型覆盖 Requirement、Design、ADR、Knowledge、Document、Task 等。
- Attachment 轴：`attached` / `detached`。
- Lifecycle 轴：`active` / `inactive` / `pending` / `unavailable`。
- `read_only` 是独立可写性属性。
- Available 是候选查询结果，不是持久化状态。
- 移除使用 soft detach，保留源对象和历史引用。
- Pending → Active 需要人工动作。
- 后端校验对象归属和版本/hash；注入时重新读取内容并验证版本/hash（SQL-07 契约）。

HCI 处置：这是 L5 外部对象引用的重要基础。它不是 HCI Subject 的认知状态，也不能直接承担 cross-Subject cognitive adoption。

### 3.3 InterviewContextBuilder — Discovery Interview 专用上下文投影

来源：`crates/pm-ai/src/discovery_context.rs`，由 Discovery orchestration 注入/调用；生产 worker wiring 需结合对应 worker source 继续做完整路径审计。

当前文件中可直接确认：
- `InterviewContextBuilder` 是注入式 port。
- 上下文是特定 tenant/project/session/interview kind 的只读投影。
- 提示词分节和顺序由实现定义，当前源码注释声称 11 个 section，但 SECTION_ORDER 常量列出 9 个稳定 section keys：
  - `role_boundary`
  - `security_boundary`
  - `project_profile`
  - `requirements`
  - `tasks`
  - `interview_state`
  - `slot_state`
  - `turn_task`
  - `output_contract`。
- 当前实际 `SECTION_ORDER` 为 9 个稳定键；固定脚手架由 role/security/slot/turn/output 等 section 构成，数据投影 section 为 project profile、requirements、tasks 和 interview state。模块注释声称 11 节，需后续修正文档注释或确认是否存在未进入 `SECTION_ORDER` 的隐含结构。
- 当前硬预算为 16,000 characters；分节具有固定 cap，scaffold 不裁剪，并记录 drop/truncation。
- 当前注释明确指出旧的 S2 Product Cognition / S3 Knowledge Digest 章节已随旧 PC/KB 领域路径退役；新的 cognition context 由独立 cognition service 提供。**不能假定旧 S2/S3 仍在此路径注入。**
- Builder 提供只读上下文投影，不是认知状态权威来源，也不建立新的业务对象副本。

历史设计文档 `ai-pm-dk-c-injection-acceptance-v1.md` 中存在较早预算/章节叙述。对当前实现判断以固定源码基线中的代码为准；不能直接把历史验收稿中的旧预算或章节结构当成当前行为。

HCI 处置：复用只读 projection builder、分节预算和 omission accounting 的模式；不要把 Discovery 专用 Builder 直接等同于 HCI 全局 Context Orchestrator。

### 3.4 AnalysisContext / analysis_run.context_snapshot — 分析执行输入快照

来源：`crates/pm-ai/src/context.rs`、`crates/pm-ai/src/model.rs`

- `AnalysisContext` 从入站事件、Project-scoped task/milestone/requirement references、project model configuration/policy version 组装。
- `save_snapshot` 将序列化后的上下文保存到 `ai.analysis_run.context_snapshot` JSONB。
- 该 snapshot 绑定特定 Analysis Run，保留该次分析的实际输入。
- 对引用对象做 Project scope 校验；不合法或跨 Project 引用不会被当成可用上下文。

HCI 处置：这是 per-execution Context Manifest 的重要实现先例。它不能直接代表 Conversation 下 Goal/Subject 的一般上下文模型。

### 3.5 Task RunContract / GoalSnapshot — 执行契约快照

来源：`crates/pm-application/src/run_context.rs`

- `RunContract` 绑定 Run、Task、Acceptance Criteria、Repository scope、Knowledge references 和 Policy。
- 可带正式 Project Goal 的 `GoalSnapshot` 身份/修订锚点。
- 该契约受 Run/lease/generation 等执行生命周期约束。
- 它描述一次受控 Task execution 的合同，不是一般对话中的 Goal/Subject cognitive state。

HCI 处置：复用其精确版本锚定、scope 和 execution binding 思路；不把 Task GoalSnapshot 与 HCI Goal 视为同一个领域对象。

### 3.6 Frontend Context Management / Conversation Continuity

来源：
- `docs/ui/ai-collab/smark-pm-aic-ui-02-context-management-v1-3.md`
- `docs/ui/ai-collab/smark-pm-aic-ui-07-conversation-continuity-v1-1.md`

已有 UI 设计要求包括：
- Available ≠ Attached。
- Attached + Active 才是 AI context 候选，仍受权限控制。
- Pending 不得静默转为 Active。
- 每次 AI execution 保留实际使用的 context snapshot。
- 历史结果展示当时输入快照、对象修订版和来源引用。
- 历史结果不能被当前 Context 静默替换。
- Context sources、results、actions 和 history 要可区分。

HCI 处置：这些语义与 Context Manifest、Evidence Provenance 和历史可追溯要求高度一致，应作为兼容性约束保留。

## 4. HCI L1–L5 对照

| HCI 层 | 现有 AI-PM 机制 | 复用程度 | 主要缺口 |
|---|---|---|---|
| L1 Conversation Context | Conversation/Message、router、history | 高 | 需要按 Active Goal/Subject 选择相关 Message 范围 |
| L2 Goal Context | Task Run GoalSnapshot、Project Goal reads | 部分 | Conversation 可含多个独立 Goal；生命周期和修订语义不同于 Task Run |
| L3 Subject Context | 本次检查文件未发现完整等价对象 | 未证实 | User/AI perspectives、Shared Deliberation State、Subject lifecycle/revision |
| L4 Referenced Context | Context Items、对象 version/hash、Discovery projections | 部分 | cross-Subject/Goal reference、explicit adoption、dependency/review semantics |
| L5 External Context | Context Anchor、Context Items、Discovery projection、Run snapshots | 强 | 需要按当前 Goal/Subject 统一组合不同来源 |
| Context Manifest | Analysis Run snapshot、UI 历史快照要求 | 模式可复用 | 需要 Goal/Subject-aware manifest，记录采用引用、来源版本、排除和截断 |
| Active Focus | 本次检查未发现完整 Goal + Subject focus 模型 | 未证实 | 导航焦点持久化/恢复，不触发生命周期变更 |
| Automatic Discovery, Explicit Adoption | 候选检索、context selection 的部分基础 | 部分 | 发现与认知采用的语义边界尚未证实 |

## 5. 推荐目标：组合现有能力，不建立平行上下文存储

建议将 HCI Context Orchestration 定义为一个逻辑编排层，按需组合现有来源：

1. 解析 Active Conversation 与相关 Message。
2. 解析 Active Goal 及精确 Goal Revision。
3. 解析 Active Subject 的 User Perspective、AI Perspective、Shared Deliberation State 及各自 revision。
4. 解析明确采用的 cross-Subject / cross-Goal references，校验 source version。
5. 解析符合权限和状态要求的 Context Items，重新读取对象正文并校验 version/hash。
6. 通过既有后端策略读取允许访问的 PC、ProjC、KB、Project、Repository 等外部来源。
7. 形成 Context Manifest：记录 included / referenced / excluded inputs、source versions、selection reason、truncation/omission。
8. 将 manifest 与本次 AI execution / result 绑定。
9. 由本次输出形成的认知事件、证据引用和 Argument 更新，固定关联其实际输入 manifest 与来源版本。

这里的 Manifest 是每次执行的输入记录，不是新的权限 grant，也不是新的 Context Item。

## 6. Snapshot 语义必须分开

至少有三类不同 snapshot：

| 类型 | 目的 | 权威性 |
|---|---|---|
| Cognitive Snapshot | 当前 Goal/Subject 认知状态的读取投影，可由 Cognitive Events 重建 | 非历史权威来源 |
| Context Manifest / Run Snapshot | 固定某次 AI execution 实际使用的输入和来源版本 | 该次执行的历史输入记录 |
| Task RunContract Snapshot | 固定一次受控 Task/Run 的目标、验收、仓库范围、知识引用和策略 | 该次执行的约束契约 |

不可将它们合并为一个含义模糊的 `context_snapshot`。

必须保证：
- 历史结果展示原始 Manifest，而非当前上下文；
- 源对象修订和 hash 可追溯；
- 区分 source-current / source-stale；
- source 变化触发依赖检查和 Review Required，不静默重写认知项；
- Snapshot 与 Run/Result 身份可靠关联；
- 记录 builder/policy version、truncation 和 omission metadata。

## 6.1 Context Manifest 执行粒度 — 用户已确认

Context Manifest 以每一次实际 AI Model Execution 为基本单位。一个用户消息可以触发多个模型调用，每次调用均拥有独立、不可变的 Manifest。

不可变的是该次执行实际使用的上下文事实、精确来源版本和输入选择记录；不要求将所有外部对象正文重复复制到 Manifest。需要结合保留策略保存足以审计或必要复现的输入材料。

不同 Execution 可以在构建层复用缓存或相同上下文片段，但不能因此合并其 Manifest。父子/因果关系、消息级分组、共享上下文片段的身份与失效策略仍待设计。

### 6.3 Manifest 内容与持久化边界 — 用户已确认

采用 **Immutable Execution Context Manifest + Immutable Context Artifacts + Verifiable Final Payload**。Manifest 是每次 Model Execution 的不可变上下文清单，不是完整上下文正文的重复副本。

Manifest 至少记录：
- Execution / Execution Group identity 与执行时间；
- Conversation、Goal/Goal Revision、Subject/Subject Revision 和任务范围；
- 实际解析的上下文项身份；
- 来源身份、精确版本/revision、可用时的 content hash 和定位信息；
- Selected、Included in Final Payload、Referenced、Excluded、Truncated、Failed to Resolve 等处理状态及原因；
- Context Builder、组装策略/policy 版本、预算、排序、truncation/omission accounting；
- 最终模型输入 payload hash 和精确组装记录；
- 解释该次输入必要的模型/prompt 版本及执行参数（不包含敏感凭据）。

Context Artifact 独立保存必要的实际内容快照，或指向可恢复的不可变版本。Manifest 引用 Artifact；二者职责不同。Hash 不能恢复内容，因此无法保证外部来源长期可访问时，应按数据分类和保留策略保存快照。普通内部对象优先引用其不可变版本，不要求每次复制全部正文。

最终 payload 原文是否持久化，由数据分类、隐私、安全和保留策略决定；至少保存 hash 与精确组装记录。审计可验证是基本要求，完整执行复现是有条件能力。现有 Analysis Run `context_snapshot` 可作为实现先例，但不能据此假定所有 AI execution path 已具备上述完整能力；需进一步核对各路径是否能输出最终 payload hash、Artifact 保留和组装记录。

## 6.2 Execution Group 与 Execution Graph — 用户已确认

HCI 执行组织采用 **Interaction → Execution Group → Execution Graph → Per-Execution Manifest**：

- Interaction 是用户发起的交互；Execution Group 汇总该次交互触发的执行。
- Execution Graph 支持串行、并行分支和多路汇合。
- Model Execution 与 Tool Execution 分型；每个 Model Execution 有独立 Manifest。
- 图中的因果/数据依赖关系不等于认知认可或结论继承。
- Execution Group 不取代 Goal、Subject 或 Conversation；Goal 与 Interaction 之间不是一对一关系。

当前 AI-PM 的 Analysis Run Snapshot / Task RunContract 是特定执行路径的快照或契约，不能据此推定已经存在覆盖所有模型与工具调用的通用 Execution Group / Graph。需要进一步盘点 worker、tool invocation、retry、resume、parallel orchestration 和 run/result identity，再决定复用现有执行记录还是补充 HCI 层关联语义。

## 7. Clarification / Discovery 复用

当前 AI-PM Discovery 路径已存在专用访谈上下文投影和结构化问题机制。HCI 应复用已有的：
- 对话路由到特定 discovery workflow；
- structured findings/questions；
- `why_blocking`；
- deferred / unanswered question 状态；
- slot completeness / missing information tracking；
- 重复问题抑制及需要用户介入的状态；
- 人工确认/复核门禁。

HCI 新增的是跨 Goal、Subject、一般讨论的决策策略：
`Proceed` / `Proceed with Assumption` / `Record Uncertainty` / `Ask User`。

不要在 HCI 下另建一个与 Discovery Question/Answer 并行的问答系统。后续仍需沿当前固定 commit 继续核对 Discovery orchestration 的完整状态转换、最大问题数和重复抑制实现；本报告不将旧文档中描述的具体轮次上限当作已重新验证的当前实现事实。

## 8. 安全与访问边界

- PC / ProjC / KB 普通读取无需额外 HCI per-read prompt，仅当资源本来就在当前 AI execution context 可访问范围内；既有 tenant/project/principal/object visibility/classification/backend policy 继续生效。
- 直接用户代码评审请求是任务指令，不绕过 Provider auth、Repository connection 或用户可见性。
- 需要额外代码读取范围时，AI 请求最小化 capability grant。
- read_code 不等于 read_history、run_tests、run_shell、write_files、create_commit、open_pull_request 或 merge_pull_request。
- 后端/执行层在使用时验证授权；过期/撤销应生效。前端确认状态不是授权本身。

## 9. 需要继续核验的缺口

1. 当前 Cognition Service 的正式读取接口、上下文投影与授权边界；尤其确认旧 Discovery S2/S3 退役后的真实替代路径。
2. 所有 AI execution entry points 是否都保存其真实输入 snapshot/manifest；哪些路径尚未覆盖。
3. Context Item 注入、Context Anchor、AnalysisContext、RunContract 和各 UI path 的端到端关联。
4. Discovery orchestrator 当前问题数量上限、重复问题处理、defer/decline、状态转换和人工复核条件。
5. Active Focus 是否已有持久化字段/前端状态；若没有，决定其归属和恢复语义。
6. Goal/Subject cognition persistence 是否已有可复用服务/接口；本次检查不足以证明不存在。
7. Context Manifest 是否可扩展现有 Analysis Run snapshot pattern，还是需要新的执行结果关联；先做设计比较，不预设新表。
8. Context builder 的 token/character budgets、priority、truncation、omission reason 和 prompt injection defense 在各路径是否一致。

## 10. 建议的后续设计决策

- **CM-01**：保留现有 Context Anchor / Context Items 语义，不将它们改造成 Subject cognition。
- **CM-02**：HCI Context Orchestration 负责按 L1–L5 组合上下文，不创建平行 Context Store。
- **CM-03**：Context Manifest 固定每次 AI execution 实际输入，历史结果不可随当前上下文变化。
- **CM-04**：Cognitive Snapshot 与 per-execution Context Manifest 是不同对象/不同职责。
- **CM-05**：Active Focus 是导航状态，不是 Goal/Subject lifecycle。
- **CM-06**：自动发现跨 Subject 信息，但需明确采用并记录来源版本。
- **CM-07**：源版本变化触发 Review Required，不自动覆盖使用方认知。
- **CM-08**：复用 AI-PM Discovery 问答执行机制；HCI 提供通用询问策略。

以上 CM 项是本报告的设计建议，**尚未获得用户逐项确认**。

## 11. 当前结论

AI-PM 已有 Context Builder、对象级 Context Items、执行快照和历史上下文保留要求，HCI 应在此基础上演进。真正缺少的不是另一个泛化的“上下文存储”，而是把 Conversation、多个 Goal、多个 Subject、独立认知视角、跨 Subject 引用采用、来源版本和每次执行输入快照组合起来的统一语义与编排策略。

本报告是定向只读检查结果，不证明完整实现已存在，也不授权新增服务、表、API 或代码实现。

## 12. Outcome-Centric Retention 对 Context Builder 的影响（用户已确认原则）

HCI 的上下文编排应以当前有效认知成果为主要输入，而不是将历史记录越积越多、每次全部注入。

### 12.1 建议的默认上下文投影

1. 读取 Active Goal 的当前定义、范围、验收条件和必要历史状态。
2. 读取 Active Subject 的当前有效认知快照：相关事实、假设、立场、论证、结论、分歧、证据引用、未解决事项和依赖。
3. 读取当前任务确实依赖的跨 Subject / Goal 引用，并校验其来源版本。
4. 读取当前结论所需的必要外部证据和对象内容。
5. 不默认读取完整 Conversation Message 历史、全部 Cognitive Events、所有历史版本或完整决策形成过程。

### 12.2 Formation Record 按需读取

结论形成过程应优先以精简 Formation Record / Decision Rationale 保存，并通过稳定引用关联源 Message、关键 Evidence、重要版本和必要的审议记录。默认 Context Builder 不注入这些完整形成记录。

以下情形可按需检索相关记录：
- 用户询问某个结论为什么成立、由谁提出或如何形成；
- 当前讨论对某个决定或前提提出质疑；
- 来源或证据变化，需判断既有结论是否仍成立；
- Goal / Subject 被重新打开，或需要比较历史版本；
- 正式审查、审计或争议处理需要追溯形成依据。

因此，Context Builder 应区分 **Current Cognitive State** 与 **Historical / Formation Records** 两类来源，并允许按需检索，而不是将两者合并成一个不断增长的默认上下文。

### 12.3 与 Manifest / Artifact 的关系

Context Manifest 仍须记录每次 Model Execution 实际加载的材料、精确版本、选择/排除/截断情况和组装策略。Manifest 是执行输入审计记录，不是要求所有被引用正文永久保存，也不意味着历史 Manifest 或 Artifact 要自动进入后续上下文。

当前 AI-PM 已有的 Analysis Run snapshot 和前端历史快照要求，可作为“保留当次执行事实”的实现先例；但 HCI 仍需区分执行审计保留与后续认知上下文加载。对原始 Message、Cognitive Event、Artifact 的保留期限、删除/匿名化和法律保留策略，本次不作实现现状推断或设计定案。

### 12.4 当前差距与后续核验

- 需确认 Cognition Service 是否能分别提供当前有效认知投影与历史/形成记录检索，而不是只提供完整历史或单一摘要。
- 需定义 Formation Record 的最小字段、来源链接和更新策略。
- 需确认 Context Builder 如何按任务意图触发历史检索，并避免默认把完整历史拉入模型上下文。
- 需将“不可覆盖”“保留期限”“默认上下文加载”作为三个独立维度设计。
- 不应在未定义数据分类和合规策略前，推断 Message / Event / Artifact 必须永久保存或可以任意删除。

## 13. 认知提取必须保留有价值的分歧（用户已确认原则）

Context Builder 消费的当前认知状态不能只包含双方共同认可的结论。只要某项内容对 Goal 有持续价值，即使存在争议或尚未解决，也应保留在其来源主体的独立认知视角中。

- User Perspective 与 AI Perspective 中有价值的观点分别保留。
- Shared Deliberation State 应能表达双方立场、冲突关系和未解决状态。
- 认知项被保留不表示它已验证或被另一方认可。
- Joint Conclusion 只能来自双方明确认可。
- 下一次讨论应按当前任务需要加载相关分歧，而不是为了上下文简洁而把分歧压缩成虚假的共识。

实现核验需关注 Cognition Service / Context Builder 是否会错误地只输出 endorsed 或 consensus 内容，导致未解决但重要的观点在后续执行中丢失。

## 14. 增量认知更新与否定性成果的上下文支持（用户已确认原则）

Cognition Service 应支持讨论过程中的持续、增量式认知维护：当出现对 Goal 有持续价值的认知变化时更新相应 Subject 当前状态，不应依赖讨论结束时的一次性总结；同时不应把每条普通消息机械转换为认知项。

当前认知投影必须包含有价值的否定性成果，而不能只输出正面发现或已采纳方案。至少要能表达并保留以下不同语义：
- Disconfirmed：证据否定某项主张；
- Rejected：评估后不采用某方案；
- Not Found：在限定调查范围和条件下未发现；
- Failed Validation：验证未满足预期条件。

这些结果需要保留范围、条件、证据和不确定性，避免后续 Context Builder 将“未发现”误表达为“不存在”，或将“未采用”误表达为“客观不可行”。新证据或条件变化应触发依赖检查和重新审议，不自动改写原记录。

后续实现核验应检查：认知提取是否增量执行；当前认知投影是否包含否定性成果；检索与压缩是否会丢弃失败经验、排除理由或未解决的反证；Context Builder 是否在相关任务中加载这些内容。

## 15. 否定结论的边界、触发器与版本化复核

Cognition Service 应能为否定性认知项保存适用范围、证据引用、否定边界和重新评估触发条件。Context Builder 不应将带有环境/版本/约束边界的否定结论压缩成无条件禁令。

当依赖条件、运行环境、版本、配置、约束或相关证据发生变化时，应支持将相关认知项标记为 Review Required，并触发依赖检查或重新审议。旧结论不得静默覆盖；新评估应形成新的认知版本，显式关联旧结论，并说明确认、缩小、推翻或维持的结果。

需要核验的能力包括：
- 否定性认知项能否表达 Scope、Evidence、Boundary、Reassessment Trigger；
- 条件变化能否定位受影响的认知项及其下游结论；
- 旧结论是否能保留并标记 Review Required；
- 新旧结论能否建立版本与 supersedes / revises / confirms 等关系；
- 上下文投影是否同时提供结论内容、适用边界和复核状态，防止错误泛化。

### 15.1 重新评估触发条件

Cognition Service / 依赖检查机制应能识别以下实质变化，并定位受影响的否定性认知项：
- 环境变化：运行环境、操作系统、部署环境等；
- 版本变化：软件、依赖、模型或配置版本；
- 约束变化：性能要求、预算、资源限制或验收标准；
- 证据变化：新证据、反证、证据失效或来源修订；
- 方法变化：测试方法、调查范围、验证能力或测量方式；
- 时间敏感性：达到认知项自身定义的复核时间或有效期。

触发后应标记 Review Required 并支持依赖检查。触发仅表示需要复核，不表示旧结论错误或已被撤销。复核完成前，Context Builder 应保留旧结论及其原适用范围，并显式呈现复核状态，避免无条件应用于变化后的环境。时效性规则应按认知项性质配置，不应采用统一固定期限。

实现核验还应检查：变化事件能否映射到具体认知项；依赖链能否定位下游受影响结论；复核状态能否进入当前认知投影；未复核结论是否仍带有适用边界。
