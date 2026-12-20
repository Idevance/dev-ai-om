# HCI-01 Goal-chat 总架构协调修订 V0.1

- 日期：2026-12-20
- 状态：**AI-approved under delegated design-review authority；仅对 Goal-chat 领域形成协调基线，整体 HCI-01 总架构仍待 Owner 最终确认**
- 上位文档：[HCI-01 人机交互与目标驱动协作架构 V0.3](HCI-01-人机交互与目标驱动协作架构-V0.3.md)
- 领域基线：[HCI-01 Goal-chat 设计整合基线 V0.1](HCI-01-Goal-chat-设计整合基线-V0.1.md)
- 决策记录：[HCI-01 决策登记册 V0.3](HCI-01-决策登记册-V0.3.md)
- 团队契约：[HCI-01 Goal-chat 软件团队定义 V0.1](HCI-01-Goal-chat-软件团队定义-V0.1.md)

> 本文是对总架构 V0.3 的增量协调文件，不重写或删除旧文档。对 Goal-chat 领域，本文与 Goal-chat 设计整合基线共同构成现行设计依据；旧条款冲突时按第 9 节处理。本文不代表实现事实，也不授权代码实现、测试、PR、合并或部署。

## 1. 修订目的

总架构 V0.3 的早期模型以 Goal 为中心，并按 Goal 组织 MainConversation。后续 Goal-chat 讨论明确了新的产品入口和讨论容器：用户从 Idea、问题或困惑开始自然语言讨论；Goal-chat 是用户与固定软件团队共同探索和澄清 Idea 的完整讨论空间；一个 Goal-chat 可以包含多个 Goal 和多个 Subject；Goal 与 Subject 是独立维度；一个 Goal-chat 使用一个主要 MainConversation；正式认知变更复用既有 CUT 流程。

本修订协调新旧概念的所有权、生命周期和上下文边界，同时保留 V0.3 中不冲突的认知、证据、执行上下文和权限治理原则。

## 2. 核心概念与所有权

### 2.1 Goal-chat

Goal-chat 是一次完整的用户—软件团队共同讨论空间，承担自然语言 Idea 探索、问题澄清、专业分析、共同理解形成、讨论历史保留，以及用户决定完成后的成果整理。

Goal-chat 不是需求录入工具、开发任务或正式认知库。它的成功不以是否产生 Goal、需求、CUT 或开发任务衡量。

一个 Goal-chat 有一个主要 Idea / 讨论方向，但不是硬性话题限制。相关探索继续留在当前 Goal-chat；独立 Idea 可由 Team Lead 建议另建 Goal-chat，是否拆分由用户决定。

### 2.2 MainConversation

一个 Goal-chat 有一个主要 MainConversation，作为用户与团队实际讨论的载体。

- MainConversation 归属于 Goal-chat，而不是某一个 Goal。
- MainConversation 可以讨论、识别和维护多个 Goal。
- Goal 不拥有独立 MainConversation。
- 原始消息只保存一次，并归属于实际产生它的 Subject。
- 当前 Subject 是上下文焦点，不改变 MainConversation 的归属。

总架构 V0.3 中 MainConversation、Subject Conversation、Change Analysis Conversation 的细分属于旧概念模型。Goal-chat 第一阶段不据此创建多个用户可见的讨论容器。一次交互内部的分析步骤仍可由 Execution Group / Execution Graph 组织；执行图不是新的讨论空间。

### 2.3 Goal

Goal 是用户希望实现的目标，是 Goal-chat 讨论过程中逐渐识别出来的可选成果，不是开始讨论的前置条件。

第一阶段字段为 Title、Description、Background、Expected Outcome、Status；所有字段允许为空。Status 只有 Pending / Confirmed。

- LLM 可以识别和整理 Goal 候选，但只有用户明确确认才变为 Confirmed。
- 用户修改已确认 Goal 后，当前定义更新，状态回到 Pending。
- 普通对话中的认可不自动视为确认。
- Goal 确认不触发 CUT、开发任务或 Goal-chat 完成。
- 第一阶段不加入 Scope、Acceptance Criteria、Requirements、Tasks 等字段。
- Goal 不维护独立版本历史；MainConversation 保留目标演变的讨论记录。

一个 Goal-chat 可以产生零个、一个或多个 Goal。Goal 可为主要目标、子目标或相互关联的独立目标；关系由 LLM 分析建议，重要创建、修改、拆分、合并和确认由用户决定。

### 2.4 Subject

Subject 是 Goal-chat 内部的讨论主题和上下文边界，不是任务、Goal 或严格禁止偏离的边界。

第一阶段字段为 Title、Description、Status（Active / Inactive）。

- 一个 Goal 可以跨多个 Subject；一个 Subject 可以帮助澄清多个 Goal。
- 同一 MainConversation 同一时刻只有一个 Current Subject；一个 Goal-chat 可以有多个 Active Subject。
- Subject Status 与 Current Subject 独立；切换 Current Subject 不改变 Status。
- Inactive 不代表删除、归档或禁止引用。

### 2.5 Subject 派生

不建立独立 Branch 实体。Subject 派生通过 SubjectId、ParentSubjectId（可为空）、ForkMessageId（可为空）表达。

派生 Subject 从指定 MainConversation 消息节点继承必要共享历史，不复制 Parent 的全部历史或消息正文。原始消息只保存一份。派生后各路径独立演进；父路径后续消息不自动进入子路径，子路径消息也不自动进入父路径。

拆分是从指定消息节点派生新 Subject；合并不做物理合并，而是用户选择一个主要 Subject，LLM 整理另一个 Subject 的有价值认识，经用户确认后以引用方式引入。原 Subject 和历史均保留。

## 3. Goal-chat 生命周期与成果处置

Goal-chat 只有 Active、Completed、Cancelled 三个状态。状态由用户决定。LLM 可建议完成或取消，但不得自行改变状态。暂时停止讨论不改变状态。Completed / Cancelled 不重新打开；继续探索时创建新 Goal-chat，并保留来源关系，可选择性继承旧 Subject、派生路径、最终成果和必要历史。

### 3.1 Completed

用户决定完成后：
1. 整理最终讨论成果；
2. 用户选择希望采用的认识；
3. 未选择的 Subject / 派生路径保留为探索历史；
4. Goal-chat / LLM 根据用户选择的成果整理认知变更候选材料及来源关系；材料可包含拟议 CUT DTO 内容，但不是正式 CUT 对象；
5. 将候选材料交接给 AI-PM，由 AI-PM 创建并拥有正式 CUT 草案；
6. 用户通过 AI-PM CUT workflow 逐条 Review 和确认；界面可以由 Goal-chat 呈现，但权威确认动作和记录属于 AI-PM；
7. AI-PM 冻结已确认 CUT 并负责向 KB / PC / ProjC 分发。

Completed 是正式发起 Cognition 变更的必要前提，但不表示必须产生 CUT 或必须修改正式认知，也不自动产生开发任务。

### 3.2 Cancelled

Cancelled 后不整理正式最终成果、不生成 CUT、不创建后继开发对象；已有讨论历史保留供查阅。

## 4. 团队与 Subject 管理责任

Goal-chat 使用固定八个软件团队角色：Team Lead、Product Manager、Business Analyst、UX Designer、UI / Visual Designer、Software Architect、Technical Lead、QA Engineer。角色是职责契约，不要求八个独立运行时 Agent。用户面对统一团队界面；Team Lead 组织沟通，专业角色按需参与。

核心协作原则：
- 团队对专业判断负责，用户对最终方向和取舍负责；
- 团队指出事实错误、风险和有价值的替代方案，不为迎合用户放弃专业判断；
- 用户了解风险后仍坚持选择，团队尊重，不反复争论；
- 团队主动评估 Idea 的真实性、价值、必要性、可行性和机会成本；
- 区分事实、推测、假设、未知、建议和用户决定；
- 保留用户和 LLM 提出的重要例子及其背景；
- 维护轻量 Open Questions，采用事件驱动总结。

**Subject 管理是 LLM 的主动职责，Subject 的重要变更是用户的决定。**

LLM 主动识别主题、偏移和上下文增长，并建议创建、切换、派生或拆分 Subject。创建和切换按单个动作逐项向用户提出并取得确认；拒绝或沉默不构成授权。用户不承担 ParentSubjectId、ForkMessageId 等内部结构管理工作。

不同 Subject 总数超过 20 时，Team Lead 必须建议用户考虑拆分 Goal-chat；20 是提醒阈值，不是硬限制或自动拆分条件。

## 5. 上下文编排与跨 Subject 边界

### 5.1 Current Subject 上下文

切换 Subject 对 LLM 是实际上下文切换，不是 UI 标签变化。默认加载当前 Subject 的讨论历史及派生点之前必要的共享历史；不默认加载其他 Subject 的全部历史。

V0.3 的 Context Manifest、Execution Group、Execution Graph、Per-Execution Manifest、Context Artifact、最终 Payload 可验证性等执行层原则继续有效：
- 每次实际 Model Execution 拥有独立、不可变的 Context Manifest；
- Execution Group / Execution Graph 组织一次交互内的模型和工具执行；
- 上下文选择不等于权限授权；
- 历史执行 Manifest 不因后续 Subject 或来源变化而被改写。

### 5.2 跨 Subject 自动发现与明确采用

继续采用 Automatic Discovery, Explicit Adoption：
- LLM 可以发现其他 Subject 中相关内容；
- 默认跨 Subject 协作接口是来源 Subject 的有效 Public Outputs；
- 发现不等于读取全部 Private Cognition，也不等于采用；
- 引用遵循“引用，不复制”，保留来源 Subject、消息/成果身份及必要版本/背景；
- 引用不改变来源 Subject，也不代表目标 Subject 接受来源观点；
- 来源变化不自动改写目标 Subject 的解释或结论；
- 需要深入调查其他 Subject Private Cognition 时，遵循已有明确调查门槛、用户确认、访问权限和最小披露要求。

采用动作必须遵守明确采用原则。具体交互是否逐次确认，或允许用户预先授权某类采用策略，仍是 Open，不在本修订中擅自决定。

### 5.3 Public Outputs 与 Private Cognition

V0.3 中 Subject 认知封装、Public Outputs、成果级依赖和跨 Subject 影响分析原则继续保留，但其容器归属调整为 Goal-chat 内的 Subject，不应依赖“每个 Goal 各自拥有 MainConversation”的旧前提。

跨 Subject 默认通过 Public Outputs 协作；不默认读取其他 Subject 的 Private Cognition。Public Output 的 Effective / Ineffective 两态及更新后的影响透明原则继续有效。

Subject 变更期间的轻量潜在影响 Tag、完成后用户明确启动跨 Subject 分析、完整影响报告先呈现、用户逐项确认进入待处理 Subject 等规则继续适用，但这些分析流程不构成新的 MainConversation 或 Goal-chat。

## 6. Cognition / CUT 权责边界

Goal-chat 不建立平行认知管理系统：
- Goal-chat / Subject：承载讨论、探索、阶段性认识和历史；
- Goal-chat / LLM：在 Goal-chat Completed 且用户选择最终成果后，整理认知变更候选材料及来源关系；可包含拟议 CUT DTO 内容，但候选材料不是 CUT 对象；
- Cognition：定义 CUT DTO 的结构与语义；
- AI-PM：接收候选材料，创建并拥有正式 CUT 对象，管理 CUT 生命周期、用户逐条 Review / 确认的权威记录、内容冻结与 digest，以及分发调度；
- 用户：通过 AI-PM CUT workflow 逐条 Review / 确认正式 CUT；界面可以由 Goal-chat 呈现，但权威确认动作和记录属于 AI-PM；
- KB / PC / ProjC：各自消费 AI-PM 调度的 CUT，独立判断是否接受并维护各自权威认知。

PC 引用 ProjC 的 Domain Object，不产生第二份权威对象副本。Goal-chat 不建立独立 Fact Registry、Hypothesis Registry 或 Knowledge Store。

只有 Goal-chat Completed 后，才能向 AI-PM 交接用户选定的认知变更候选材料。AI-PM 基于候选材料创建正式 CUT，并在自己的 workflow 中完成用户逐条确认、冻结和分发。Goal-chat 不创建 CUT 对象，不把自己的界面确认记录当作权威凭据，也不重新实现 CUT 分发、排序、依赖、结果追踪或执行状态管理。

## 7. 总架构 V0.3 中继续有效的原则

除非与本修订明确规定的 Goal-chat 所有权和生命周期冲突，下列原则继续有效：

1. 人与 AI 的认知协作可以平等，但权限与最终授权不对等；沉默不等于同意或授权。
2. 用户发起交互；AI 不主动 outreach 或自行制造用户待办。
3. Interaction Intensity 是交互风格，不是权限配置。
4. Provenance、Epistemic Status、Endorsement、Verification 分开表达。
5. 保留用户观点、AI 观点和实质分歧，不强制形成共同结论。
6. Evidence / Provenance、Argument Model、否定性成果及其适用边界和复核原则继续有效。
7. Outcome-Centric Retention、认知价值与共识分离、持续增量认知维护继续作为认知维护原则，但不得恢复已被 Goal-chat 模型取代的旧 Goal / Conversation 所有权关系。
8. Context Manifest、Execution Group / Execution Graph、Context Artifact、Necessary / Relevant / Discoverable Context 及预算不足处理原则继续有效。
9. Clarification / Inquiry Policy、Capability Request / Authorization、Human Gate 与后端权限验证继续有效。
10. 复用 AI-PM 现有 Context、Discovery、RunContract 等能力，不另建竞争系统。

上述“复用”仅指在各自语义兼容且经独立评估后复用通用能力，不表示采用旧 AI-PM Conversation 业务实现。Owner 已明确 Goal-chat 独立建模、不采用之前的 Conversation 实现；该决定优先于本修订中任何可能被理解为旧 Conversation 复用的历史建议。
11. 单一权威 Domain Object、Subject 工作认知与权威领域定义分离的原则继续有效。
12. Subject Public Outputs、成果级依赖、影响分析、透明 Tag 与用户授权门槛继续有效。
13. 示例驱动设计和测试追溯继续有效；Example 不自动成为正式需求或 Test Case。

本节只声明概念兼容性，不代表这些原则已全部实现或完成新一轮独立实现核验。

## 8. 旧条款协调矩阵

| V0.3 旧条款/模型 | 对 Goal-chat 领域的处理 |
|---|---|
| 第 4 节 Conversation → Goal → Multiple Subjects | 更新为 Goal-chat → MainConversation + 多个 Goal / Subject |
| 第 4.1 节 Conversation 是连续交流容器 | 保留交流容器含义；具体产品容器由 Goal-chat 承载 |
| 第 4.2 节 Goal 拥有范围、验收条件及独立生命周期 | Goal 第一阶段按五字段与 Pending / Confirmed；旧状态和字段不作为 Goal-chat 第一阶段定义 |
| 第 4.3 节 Goal 拥有 Subject 集合及 Subject 多状态生命周期 | Subject 归属于 Goal-chat；采用 Active / Inactive；Current Subject 单独表达 |
| 第 4.4 节拆分/合并将原 Subject 标记 Superseded 并创建新认知空间 | 采用消息节点派生和选择性引用合并，不自动把原 Subject 置为 Superseded |
| 第 4.5 节 Discussion Graph | 可保留用于描述关系，但不替代 ParentSubjectId / ForkMessageId 派生语义 |
| 第 5–9 节独立认知视角、来源、认可、事件、Evidence、Argument | 原则继续有效；具体持久化和运行时结构仍按各自设计状态处理 |
| 第 10 节 Context Orchestration | 执行层原则保留；Goal / Subject 的上下文所有权按本修订更新 |
| 第 11 节 Goal Synthesis / Assessment | 对 Goal-chat 改为用户选择最终成果的整理机制；不再将旧验收生命周期直接套用于每个 Goal |
| 第 12–18 节保留、否定性成果、示例、认知项生命周期 | 作为通用认知设计原则保留；不得覆盖 Goal-chat 的状态集合及用户决策门槛 |
| 第 19–20 节 Domain Object、Subject Cognition、Public Outputs | 原则保留，容器归属调整为 Goal-chat 内 Subject |
| 第 23 节 Conversation Applied / Discarded 与 Application Package | Goal-chat 采用 Completed / Cancelled；不创建 Application Package；Completed 后复用 CUT 流程 |
| 第 23 节 Conversation Applied / Discarded、Subject 直接应用及 CUT 应用边界 | Applied / Discarded 不再作为 Goal-chat 生命周期；改用 Goal-chat Completed / Cancelled。Subject 仍是认知来源，但仅在 Completed、用户选择成果并逐条确认 CUT 后进入现有 AI-PM / Cognition 流程；Goal-chat 不自行执行应用或 CUT 生命周期 |\n| 第 29.9 节专用 Change Analysis Conversation | 保留“一次明确授权的 Subject 变更分析可形成独立执行/分析上下文”的工作语义；不再创建独立用户可见 Conversation 容器，具体承载方式归入 Goal-chat MainConversation 内部执行组织，接口仍 Open |\n| 第 29.10–29.14 节 per-Goal MainConversation、Goal 拆分/替换/完成后的 Conversation 规则 | 对 Goal-chat 领域整体由本修订第 2、3 节取代：MainConversation 归属于 Goal-chat；Goal 拆分、替换或完成不创建 per-Goal MainConversation；Goal-chat 结束后通过新 Goal-chat 继续 |\n| 第 29.15–29.16 节 Goal 确认后进入正式产出、Goal 调整独立对话及重新评估 | Goal 状态仅 Pending / Confirmed；Goal 确认不触发 CUT 或开发；Goal 修改后回到 Pending；Goal-chat 完成才是正式发起 Cognition 变更的必要前提。Goal-chat 内调整继续在同一 MainConversation 讨论 |\n| 第 24–29 节其余 Context Manifest、Public Outputs、跨 Subject 分析与影响治理 | 执行上下文、成果接口、影响分析和授权原则保留；必须使用 Goal-chat / Subject 新归属，不得依赖 per-Goal MainConversation 或多类用户可见 Conversation 组织方式 |

旧文档历史条款不删除。表中“更新”仅对 Goal-chat 领域生效；若 HCI-01 其他非 Goal-chat 业务场景仍需旧能力，应在相应领域单独说明，不能未经分析全局推断旧概念全部失效。

## 9. 文档优先级与冲突处理

对 Goal-chat 领域，适用顺序：

1. 本协调修订；
2. 《HCI-01 Goal-chat 设计整合基线 V0.1》；
3. 《HCI-01 Goal-chat 软件团队定义 V0.1》（团队角色和协作契约范围）；
4. 《HCI-01 决策登记册 V0.3》中 GCH-01 至 GCH-53 及仍有效的相关既有决策；
5. 《HCI-01 人机交互与目标驱动协作架构 V0.3》中的兼容原则和历史条款。

如发现本协调修订与 Goal-chat 整合基线之间存在直接矛盾，应先记录冲突并修订协调文件，不得静默选择实现便利的一方。

本优先级只解决设计文档间的 Goal-chat 语义冲突，不改变用户权限、现有服务权威性或实现仓库状态。

## 10. 仍然开放的设计事项

1. Goal-chat 与 AI-PM 通用技术能力的集成边界；不再设计 Goal-chat 到旧 AI-PM Conversation 业务实体/API 的继承或映射。
2. MainConversation 由 Goal-chat 独立领域模型拥有；不得直接复用旧 Conversation 实体作为其领域/运行时基础。若未来评估低层通用能力复用，须另有证据和授权，不能改变 Goal-chat 自身身份、生命周期、消息归属与上下文语义。
3. 跨 Subject Explicit Adoption 的逐次确认与预先授权策略。
4. Goal-chat 归属 Product / Project 的具体数据表达和既有 Project Goal 关联规则。
5. Goal-chat 与现有 Goal Synthesis / Assessment / Development Task / WorkPackage 流程的精确接口边界。
6. Subject 派生、消息可见性、Public Outputs、影响分析的 schema、API、存储和并发语义。
7. 原 V0.3 中非 Goal-chat 场景是否仍需要 per-Goal MainConversation 或专用 Conversation 类型。

软件团队定义 V0.1 已包含完整的八个角色职责契约（含 Technical Lead），因此不再把 Technical Lead Role Contract 列为未决事项。其余开放事项不阻止当前概念基线成立，但在对应接口或实现设计开始前必须完成必要审查。

## 11. 审批与授权边界

本修订依据用户已授权助手自动完成后续设计审批及写入设计文档的范围形成，状态为 **AI-approved under delegated design-review authority**。这不冒充 Owner 逐项 User-confirmed，也不代表整个 HCI-01 总架构已获 Owner 最终批准。

授权仅覆盖本文件及相关设计文档的整理、修订和归档；不包含修改实现仓库、数据迁移、API 实现、测试执行、CI 配置修改、创建 PR、合并代码、发布或部署。

## 12. 修订记录

- 2026-12-20：根据 Goal-chat 设计整合基线 V0.1 和决策登记册 GCH-01 至 GCH-53，建立 Goal-chat 对总架构 V0.3 的领域协调层；保留旧架构历史和兼容能力，明确旧 per-Goal MainConversation 模型对 Goal-chat 领域不再适用；未授权实现。


## Owner decision clarification — independent Goal-chat model (2026-12-20)

Owner clarified that Goal-chat is independently modeled and does not adopt the prior AI-PM Conversation implementation. This clarification supersedes any historical wording in this coordination document that could imply direct reuse of the old Conversation entity, lifecycle, history loader, or interaction runtime. MainConversation is a Goal-chat-owned domain concept. Generic low-level capabilities may only be considered through a separate, evidence-based assessment; no reuse is presumed or authorized by this design statement.


## Team role contract closure note (2026-12-20)

The eight-role definition, including the full Technical Lead Role Contract in §4.7 of 《HCI-01 Goal-chat 软件团队定义 V0.1》, is present in the current source document. The earlier open item asking for final Technical Lead Role Contract confirmation is therefore removed from this coordination document's open-item list. This is a document completeness reconciliation, not a new role or runtime-Agent authorization.
