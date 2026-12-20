# HCI-01 Goal-chat 技术设计基线总审查报告 V0.1

- 日期：2026-12-20
- 状态：**CONDITIONAL PASS — TECHNICAL DESIGN BASELINE**
- 审查范围：Goal-chat 五份核心契约及团队定义、总架构协调修订、AI-PM / Cognition 兼容性审查、CUT Protocol Baseline V1
- 审查基准：GitHub `Idevance/dev-ai-om` 的 `main` 分支；审查期间逐份读取当前文件内容与 blob SHA
- 重要声明：本报告是设计一致性审查，不等于 Owner 对整体 HCI-01 的最终批准，也不构成实现授权。

## 1. 审查结论

**结论：CONDITIONAL PASS。**

五份核心契约在领域对象、消息与 Subject 可见性、执行上下文、持久化恢复、终态 fencing 及外部系统责任边界上整体一致。未发现需要推翻当前独立建模方向的结构性矛盾，也未发现必须新增平行 Conversation、事实库、CUT 生命周期或通用工作流引擎的理由。

审查发现一处值得明确的集成边界歧义：AI-PM CUT Intake 不可用时，“保留已确认的交接材料与待提交状态”容易被理解为 Goal-chat 自己维护 CUT 提交状态。已在《外部系统集成边界契约》修订，明确该状态属于 Goal-chat → AI-PM 的集成可靠性交付机制，不属于 GoalChat 或 CUT 业务生命周期。修订已回读验证。

CONDITIONAL 的含义是：领域/技术设计基线可作为后续接口规格设计的输入，但具体 API、身份认证、持久化实现、调度恢复及外部集成仍未定义或未验证；这些不是本轮设计矛盾，也不能被视为已经实现。

## 2. 审查材料与版本证据

以下 SHA 为审查时从 `main` 读取的文件 blob SHA：

| 文档 | Blob SHA |
|---|---|
| HCI-01 Goal-chat 独立领域模型 V0.1 | `924d0b4279e273bded7546248027be10b107fe25` |
| 消息追加与 Subject 可见性契约 V0.1 | `dca93f2879e7c4c0d31c7abe640c548fc8667718` |
| 独立交互执行模型 V0.1 | `dea94f9c77829ebb6fa01f23d796204c0d152165` |
| 执行持久化与上下文清单技术契约 V0.1 | `eaafd8e3c0109858ed2fd208982229d5f5cc4267` |
| 外部系统集成边界契约 V0.1（本轮修订后） | `58fcaabea945f1723aadf005b57071e445da90b5` |
| 软件团队定义 V0.1 | `b540c52e2afc0143de701a1c89b924a78cb5f4f7` |
| 总架构协调修订 V0.1 | `a80d4248903eba33a349bfce0dc7526e0df3d8d1` |
| AI-PM / Cognition 兼容性审查 V0.1 | `dd6f792e673f3be7b733f1947266b38acb4a0d4f` |
| CUT Protocol Baseline V1 | `8ad09c7ef54455652bf5aab6e584f4e1d362e4e4` |

## 3. 交叉一致性审查

### 3.1 领域对象与生命周期

**判定：PASS**

- GoalChat 是独立聚合根；一个 GoalChat 恰好拥有一个 MainConversation。
- Message 是唯一原始消息记录，产生时固定 Subject 归属及可靠 Sequence。
- Subject 是讨论主题和上下文边界，通过 ParentSubjectId / ForkMessageId 表达派生，不建立独立 Branch 或 per-Subject Conversation。
- Goal 是 GoalChat 内部对象，与 GoalChat 生命周期及 Subject 维度分离。
- CurrentSubjectId 是当前上下文焦点，不是 Subject 状态；切换不重写历史。
- GoalChat 仅 Active / Completed / Cancelled；Subject 仅 Active / Inactive；Goal 仅 Pending / Confirmed；Execution 状态独立。
- MainConversation 不另设平行生命周期状态机，其可追加性由 GoalChat 生命周期约束。

未发现对象重复所有权或状态机互相替代的问题。

### 3.2 消息追加、派生历史与并发

**判定：PASS**

- 用户消息追加必须由服务端权威执行，校验 GoalChat、Subject 与 Current Subject。
- Message、Execution 和同 Subject 执行占用具有原子接受语义；幂等重试不能生成重复消息或执行。
- MainConversation Sequence 提供稳定追加顺序；Fork 必须指向 Parent 当时可见历史中的消息。
- Subject 可见历史采用递归 lineage 规则；读取、分页、模型上下文与工具上下文必须统一执行服务端可见性规则。
- 客户端 Subject 过期时拒绝追加，不得静默写入另一个 Subject。
- 已接受执行固定 SourceSubjectId 与历史边界；Subject 切换不改变执行归属。

### 3.3 Execution、失败恢复与并发

**判定：PASS**

- 每条需要团队处理的用户消息对应一个 Execution；Execution 固定唯一源用户消息。
- 同一 Subject 同时最多一个未完成 Execution；V0.1 明确不支持同 Subject 排队或并发回复。
- Failed 可在同一 Subject 尚未接受后续用户消息前恢复；后续消息一旦接受，旧 Failed Execution 不得再恢复。
- Running 恢复须确认旧 Worker 已失去有效执行权；重复领取或失效 Worker 不能写入。
- 最终 Team Message 与 Execution Completed 必须作为一致结果提交，且一个 Execution 最多一条最终回复。
- Source Subject 即使后来 Inactive 或不再是 Current Subject，已接受执行仍可追加最终回复；这不等于接受该 Subject 的新用户输入。

该组规则之间没有冲突。其限制是明确的 V1 简化，而不是遗漏。

### 3.4 WriteEpoch 终态 fencing

**判定：PASS**

- GoalChat 终态转换递增 WriteEpoch。
- 异步 Worker 在最终提交边界同时验证 GoalChat Active、WriteEpoch 匹配及 Execution / Worker 执行权。
- 终态转换与异步写入必须在同一权威一致性边界竞争，不能采用仅“先查询再写入”的应用层检查。
- 工具原始输出与内部诊断材料可按技术需要落盘，但不得借此改变终态后的讨论历史。
- GoalChat Cancelled 不代表外部工具副作用已撤销；需要核验的副作用必须如实记录。

未发现“已完成/取消后仍可追加回复”的规则冲突。

### 3.5 Context Manifest

**判定：PASS**

- 每次实际模型调用均先持久化独立、不可变的 Context Manifest。
- Manifest 记录实际纳入的消息、指令、角色契约、工具结果、跨 Subject 材料、顺序及必要转换。
- Manifest 记录来源，不复制完整消息库；实际模型输入必须与 Manifest 描述一致。
- 每次模型重试创建新的 Model Execution 和 Manifest，不修改旧记录。
- Manifest 不授予访问权限；Subject 可见性、外部资源授权和工具授权仍分别校验。
- 对摘要、裁剪和内容转换，必须记录实际被模型使用的材料，不能声称模型读取了已裁剪掉的原文。

设计足以支撑可追溯性；最终 schema、保留策略与敏感内容访问规则仍属后续设计。

### 3.6 Product / Project、Owner Scope、Work Scope 与 Authorization

**判定：PASS**

- Owner Scope 说明讨论归属；Work Scope 表达涉及的外部资源；Authorization 决定是否可读取或操作。
- Product / Project / Repository 身份及权威授权不由 Goal-chat 重建。
- Product-scoped Goal-chat 不隐含获得 Project 访问权；每次外部资源读取与写操作都需要权威授权。
- Product 依赖未就绪时 fail closed，不伪造 ProductId，也不降级为 Project。
- V1 单一用户与固定 LLM 团队，不引入未确认的多人 ACL。

### 3.7 工具执行与外部副作用

**判定：PASS**

- LLM 提出工具调用意图；服务端独立验证工具身份、参数、能力授权、资源授权、操作授权及必要用户确认。
- 工具可见不代表可执行；资源可读不代表可修改；讨论授权不代表外部操作授权。
- 外部调用前持久化调用准备记录；超时不等于失败；可能已发生的副作用必须先核验或使用可靠幂等机制。
- 取消 Execution / GoalChat 不承诺撤销不可逆外部副作用。

该边界与 Execution 持久化契约相容。

### 3.8 CUT / Cognition 集成

**判定：概念职责边界已修订对齐；Intake Contract OPEN**

与 CUT Protocol Baseline V1 对照：

- Goal-chat Completed 后，用户选择最终讨论成果；Goal-chat / LLM 整理认知变更候选材料及来源关系。候选材料可包含拟议 CUT DTO 内容，但不是正式 CUT 对象。
- Cognition 规范定义 CUT DTO 结构与语义。
- AI-PM 接收候选材料后创建并拥有正式 CUT，负责 CUT 生命周期、用户逐条 Review / 确认的权威记录、冻结与 digest、分发调度和跨服务请求关联。
- 用户确认界面可以由 Goal-chat 呈现，但权威确认动作和记录必须属于 AI-PM CUT workflow。
- AI-PM 分别向 KB、PC、ProjC 调度消费；三方各自判断。
- Goal-chat 不创建或拥有 CUT，不持有 CUT ID / 状态副本，不冻结、不分发，也不追踪消费结果。

**后续状态：**《HCI-01 Goal-chat → AI-PM 认知变更候选材料接收契约 V0.1》已建立领域 / 集成语义，明确 Handoff Identity、候选材料、来源、受理回执与幂等恢复原则。仍未解决的是 wire-level 身份认证、精确 DTO / schema、传输绑定、错误响应、超时 / 重试参数及 conformance tests；AI-PM CUT Intake 与 Cognition 消费端到端实现也未被本轮验证。该候选材料接收契约仍为 PROPOSED，不代表 API 已存在或实现已就绪。

### 3.9 独立建模与旧 Conversation 实现

**判定：PASS**

五份核心契约持续遵守已确认的独立建模决定，不复用旧 AI-PM Conversation Runtime、Response Envelope、History Loader、Context Anchor / Item 或旧 interaction 业务实现。与 AI-PM / Cognition 的协作通过显式集成契约完成，不改变 Goal-chat 的领域语义。

## 4. 问题分类

### 4.1 本轮发现并修订

| 项目 | 原风险 | 处理 |
|---|---|---|
| CUT Intake 不可用时的“待提交状态” | 可能被误解为 Goal-chat 复制 CUT 生命周期 | 已在《外部系统集成边界契约》明确归属集成适配层，限定为不可变交接请求的可靠投递状态 |

修订 commit：`4e120311ddede9c78727c1f1ba99f09f1a300d49`  
修订后文件 blob SHA：`58fcaabea945f1723aadf005b57071e445da90b5`  
已重新读取文件并确认修订文本存在。

### 4.2 非阻塞的编辑问题

《独立交互执行模型 V0.1》中“7.4 同一 Subject 的执行并发”标题出现重复。内容没有形成语义冲突，不阻塞本次设计一致性结论；后续整理文档时可一并清理。

### 4.3 明确保留为后续接口 / 工程 Open Items

以下事项属于本阶段明确未定义的实现契约，不作为领域设计矛盾：

1. GoalChat、MainConversation、Message、Subject、Execution 与 Context Manifest 的最终 schema、索引和事务实现。
2. Message 幂等键格式、保留期限、Sequence 分配及分页游标实现。
3. Worker lease、心跳、故障检测、调度与恢复算法。
4. Context Manifest 的最终序列化、摘要算法、内容保留、脱敏和访问策略。
5. Tool Capability 注册、具体参数 schema、授权凭证、确认 UI、沙箱及副作用补偿。
6. Product Identity / Authorization 的正式可用接口。
7. AI-PM CUT Intake 的认证、用户确认凭据、DTO 版本、幂等键、受理凭据和错误恢复协议。
8. Goal-chat → AI-PM 可靠交接适配层的具体持久化与重试实现。
9. CUT Protocol V1 的 wire-level reservation、submission、ACK、callback 绑定及服务端实现。
10. 跨 Subject Public Outputs / Explicit Adoption 的完整数据契约与授权接口。

这些项目应在进入相应接口规格或工程设计时解决，不需要为此提前增加新的核心领域实体。

## 5. V1 简化决策复核

以下简化是有意识且内部一致的：

- 一个 GoalChat 只有一个 MainConversation。
- 不为 Subject 创建独立 Conversation，不建立独立 Branch 实体。
- 同一 Subject 最多一个未完成 Execution；不做消息排队和并发回复。
- Execution Group / Execution Graph 仅在确有必要时使用，不强制每轮建立 DAG。
- 不引入 Event Sourcing、通用 Workflow Engine 或独立知识库。
- 固定八个团队职责角色，不要求八个独立运行时 Agent。
- V1 单用户，不提前引入多人共享 ACL。
- Goal-chat 不复制 AI-PM / Cognition 的 CUT 生命周期。

未发现为了填补当前接口细节而必须扩张核心模型的证据。

## 6. 最终判定与建议

**CONDITIONAL PASS。**

当前五份核心契约可以作为 HCI-01 Goal-chat 的技术设计基线，进入下一阶段的最小接口规格设计。进入接口规格设计不等于批准实现。

建议下一步优先设计 **AI-PM CUT Intake Contract**，原因是：
1. Goal-chat 完成后的正式成果交接是明确的跨系统边界；
2. CUT DTO、用户逐条确认、AI-PM 权威身份与生命周期已有协议基线；
3. 仍需补齐调用方身份、确认凭据、来源关系、幂等、受理回执和不确定结果恢复；
4. 先把该边界明确，可避免 Goal-chat 因外部接口缺失而复制 CUT 生命周期。

接口规格应只定义 Goal-chat 与 AI-PM 之间的最小交接，不重新设计 AI-PM 内部 CUT 状态机或 KB / PC / ProjC 消费协议。

本报告及本轮文档修订不授权任何实现仓库代码修改、测试、PR、合并或部署。

## 7. CUT 所有权专项复核修订（2026-12-20）

本报告原第 3.8 节对 CUT Protocol 的行为边界概括基本正确，但“LLM 生成 CUT 草稿内容、用户逐条确认”未充分区分候选内容与正式 CUT 对象，容易使读者误认为 Goal-chat 负责创建 CUT 或拥有确认流程。该处原有 PASS 不应被理解为 Goal-chat CUT 对象所有权边界已通过完整审查。

本轮复核后的权责定义为：

- Goal-chat Completed 后，用户选择最终讨论成果；Goal-chat / LLM 整理认知变更候选材料及来源关系。材料可包含拟议 CUT DTO 内容，但不是正式 CUT 对象。
- Cognition 定义 CUT DTO 的结构和语义。
- AI-PM 接收候选材料后创建并拥有正式 CUT 对象，负责 CUT 生命周期、用户逐条 Review / 确认的权威记录、内容冻结与 digest、分发调度及跨服务请求关联。
- 用户确认界面可以由 Goal-chat 呈现，但权威确认操作和记录必须属于 AI-PM CUT workflow。
- AI-PM 分别向 KB、PC、ProjC 调度消费；三方各自独立判断。
- Goal-chat 不创建或拥有 CUT，不持有 CUT ID / 状态副本，不冻结、不分发，也不追踪消费结果。

《独立领域模型》《独立交互执行模型》《总架构协调修订》《外部系统集成边界契约》及本兼容性审查文档已按该边界修订并回读验证。外部系统集成边界契约第 5 节为当前最直接的规范表述。

**修订后的审查结论：** CUT 的职责边界在概念层面已对齐；Goal-chat → AI-PM 候选材料 Intake Contract 仍未定义，AI-PM CUT Intake 与 Cognition 消费端到端实现也未被本轮验证。因此本报告原 CONDITIONAL PASS 仍只适用于概念 / 技术设计基线，不构成接口就绪或实现就绪判定。后续接口设计必须以“交接候选材料，由 AI-PM 创建正式 CUT”为唯一正确语义，不得设计成 Goal-chat 创建 CUT 后再提交。

本轮只修改 Idevance/dev-ai-om 设计文档并逐份回读；未修改实现仓库，未运行测试，未创建 PR，未合并或部署。
