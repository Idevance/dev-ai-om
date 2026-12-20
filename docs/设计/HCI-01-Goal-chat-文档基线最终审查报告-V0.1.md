# HCI-01 Goal-chat 文档基线最终审查报告 V0.1

- 日期：2026-12-20
- 审查范围：Goal-chat 设计整合基线、总架构协调修订、HCI-01 总架构 V0.3、决策登记册及软件团队定义
- 审查状态：**CONDITIONAL PASS — Goal-chat 领域概念基线一致；整体 HCI-01 总架构仍待 Owner 最终确认**
- 审查方式：读取 GitHub `main` 当前文件，逐项对照概念、生命周期、Conversation 所有权、Subject 上下文边界及 Cognition / CUT 职责
- 本报告状态：AI-approved under delegated design-review authority；不冒充 Owner 最终批准

## 1. 结论摘要

Goal-chat 领域的核心产品模型已经形成一致的设计基线：

- Goal-chat 是用户与软件团队围绕主要 Idea 进行的完整讨论空间；
- 一个 Goal-chat 拥有一个主要 MainConversation，可包含多个 Goal 和多个 Subject；
- Goal 与 Subject 是独立维度；
- Goal-chat、Goal、Subject 的状态集合彼此独立；
- Subject 派生使用 ParentSubjectId / ForkMessageId，不建立 Branch 实体；
- LLM 主动管理 Subject，上下文切换是实际上下文切换；
- Goal-chat Completed 后才可能进入正式 Cognition 变更，且必须经过用户选择成果和逐条确认 CUT；
- Goal-chat 复用既有 AI-PM / Cognition / KB / PC / ProjC 职责，不新建平行认知库或 CUT 生命周期。

**结论：Goal-chat 领域概念基线通过条件审查。** 旧版 HCI-01 V0.3 仍保留若干与新模型冲突的历史条款，因此不应把 V0.3 原文直接视为当前 Goal-chat 规则；应以总架构协调修订中的领域优先级和替代矩阵为准。

本审查没有把旧文档中的冲突历史删除或静默改写。旧文档仍保留为历史设计记录。

## 2. 本次审查核对的文档

1. 《HCI-01 人机交互与目标驱动协作架构 V0.3》
2. 《HCI-01 Goal-chat 设计整合基线 V0.1》
3. 《HCI-01 Goal-chat 总架构协调修订 V0.1》
4. 《HCI-01 决策登记册 V0.3》
5. 《HCI-01 Goal-chat 软件团队定义 V0.1》

审查确认总架构 V0.3 当前文档状态仍为 Proposed — consolidated discussion baseline，待独立设计评审与 Owner 最终确认。本文不会把该状态提升为 Owner-approved。

## 3. 发现的旧架构冲突及处理结论

### 3.1 V0.3 第 4 节：Goal-centric 结构

旧模型以 `Conversation → Goal → Multiple Subjects` 为核心，并将 Subject 描述为 Goal 拥有的独立认知空间。

处理：
- 对 Goal-chat 领域，更新为 `Goal-chat → MainConversation + 多个 Goal / Subject`；
- Subject 归属于 Goal-chat，不由 Goal 拥有；
- Goal 与 Subject 不要求一对一映射；
- 旧 Goal 生命周期 Proposed / Active / Paused / Achieved / Abandoned / Superseded 不适用于 Goal-chat 第一阶段 Goal；
- Goal 第一阶段仅 Pending / Confirmed；
- Subject 第一阶段仅 Active / Inactive，Current Subject 单独表达。

### 3.2 V0.3 第 11 节：Goal Synthesis / Assessment

旧文档允许 AI 在验收条件满足时将普通探索 Goal 标记 Achieved，并以 Goal Assessment 作为完成评估。

处理：
- Goal-chat 完成由用户决定，状态只有 Active / Completed / Cancelled；
- Goal 的 Confirmed 不等于 Goal-chat Completed；
- Goal-chat Completed 后，先由用户选择希望采用的最终认识，再生成 CUT 草稿并逐条确认；
- 旧 Goal Assessment 可作为分析能力参考，但不能替代用户对 Goal-chat 生命周期的决定，也不能自动触发正式认知变更。

### 3.3 V0.3 第 23 节：Conversation Applied / Discarded

旧模型使用 Applied / Discarded 作为 Conversation 最终处置，并描述 Subject 成果直接作为 CUT 输入。

处理：
- Goal-chat 使用 Completed / Cancelled，不使用 Applied / Discarded 作为生命周期状态；
- Subject 仍然是讨论成果来源，但不是正式认知写入机制；
- 只有 Goal-chat Completed、用户选择成果并逐条确认 CUT 后，才进入现有 AI-PM / Cognition 流程；
- Goal-chat 不自行执行 CUT 应用，不维护 CUT 分发、排序、依赖、结果追踪或执行状态；
- Cancelled 不生成 CUT，不创建后继开发对象。

### 3.4 V0.3 第 29.9 节：专用 Change Analysis Conversation

旧模型为每次明确授权的 Subject 变更分析创建新的专用 Conversation。

处理：
- 保留一次明确授权的 Subject 变更可以触发独立分析工作的语义；
- 不再将其建模为独立用户可见的 Conversation 容器；
- 其具体承载方式应落在 Goal-chat MainConversation 内部的执行组织中，可复用 Execution Group / Execution Graph；
- 技术实体映射仍是 Open，不在概念文档中臆造 API 或 schema。

### 3.5 V0.3 第 29.10–29.14 节：per-Goal MainConversation

旧模型规定：
- MainConversation 归属于 Goal；
- Subject Conversation 和 Change Analysis Conversation 也归属于 Goal；
- 每个 Goal 始终只有一个 MainConversation；
- Goal 拆分、替换后，新 Goal 各自建立 MainConversation；
- Goal 完成后，后续工作创建新 Goal 和新 MainConversation。

处理：
- 对 Goal-chat 领域，这组规则整体由 Goal-chat 作为讨论容器的模型取代；
- 一个 Goal-chat 只有一个主要 MainConversation；
- MainConversation 可以讨论多个 Goal；
- Goal 的创建、拆分、替换或确认不创建新的 Goal-owned MainConversation；
- Goal-chat 完成或取消后不能重新打开；继续讨论时创建新 Goal-chat，并保留来源关系。

### 3.6 V0.3 第 29.15–29.16 节：Goal 确认和调整对话

旧模型将 Goal 确认与正式产出/开发阶段相连，并为已确认 Goal 的调整建立独立 Goal 调整对话。

处理：
- Goal 确认只改变 Goal 自身状态，不触发 CUT、正式认知变更或开发任务；
- 用户修改已确认 Goal 后，当前 Goal 内容更新并回到 Pending；
- Goal-chat 内的 Goal 调整仍在同一个 MainConversation 中讨论；
- 只有 Goal-chat Completed 才满足正式发起 Cognition 变更的必要前提；
- CUT 仍须由用户逐条 Review 和确认。

## 4. 保留的 V0.3 架构能力

以下能力与 Goal-chat 模型不冲突，继续作为 HCI-01 总架构能力保留：

- 人与 AI 在认知讨论中的专业平等，以及人的最终授权权；
- Provenance、Epistemic Status、Endorsement、Verification 的区分；
- 用户观点、AI 观点和分歧的来源归属及历史保留；
- Evidence / Provenance 与 Argument Model；
- Context Manifest 以每次实际 Model Execution 为粒度；
- Execution Group / Execution Graph 的执行组织语义；
- 上下文选择与权限授权分离；
- Automatic Discovery, Explicit Adoption；
- Subject Public Outputs / Private Cognition 的成果接口与认知封装原则；
- 跨 Subject 影响分析、来源追溯和用户授权门槛；
- Human Gate、Capability Authorization 和后端权限验证；
- 复用 AI-PM 现有 Context、Discovery、RunContract 等能力；
- 单一权威 Domain Object，以及 PC / ProjC / KB 的既有职责边界。

“保留”表示概念上兼容，不代表这些能力已经全部实现或通过本次实现审计。

## 5. 尚未关闭的 Open Items

以下事项继续开放，不阻止 Goal-chat 概念基线成立，但在接口或实现设计开始前需要单独处理：

1. Goal-chat 与现有 AI-PM Conversation 实体、API、Response Envelope 的精确映射。
2. MainConversation 与现有 Conversation 技术实体是一对一还是其他映射。
3. Change Analysis 工作如何映射到现有 Conversation、Execution Group / Execution Graph。
4. 跨 Subject Explicit Adoption 是逐次确认还是支持用户预先授权策略。
5. Technical Lead 完整 Role Contract 的最终确认。
6. Goal-chat 的 Product / Project 归属及与既有 Goal 的关联数据表达。
7. Subject 派生、消息可见性、Public Outputs、影响分析的 schema、API、存储和并发语义。
8. HCI-01 中非 Goal-chat 场景是否仍需要 per-Goal MainConversation 或专用 Conversation 类型。

## 6. 文档适用规则

Goal-chat 领域按以下优先级解释：

1. 《HCI-01 Goal-chat 总架构协调修订 V0.1》
2. 《HCI-01 Goal-chat 设计整合基线 V0.1》
3. 《HCI-01 Goal-chat 软件团队定义 V0.1》（团队角色和协作契约范围）
4. 《HCI-01 决策登记册 V0.3》中 GCH-01 至 GCH-53 及仍有效的相关决策
5. 《HCI-01 人机交互与目标驱动协作架构 V0.3》中兼容原则和历史条款

此优先级只适用于 Goal-chat 领域，不代表总架构 V0.3 中所有其他领域的旧规则已被整体替代。

## 7. 最终审查判定

| 审查项目 | 判定 |
|---|---|
| Goal-chat / Goal / Subject 概念边界 | PASS |
| MainConversation 所有权 | PASS（概念层） |
| Goal-chat / Goal / Subject 生命周期 | PASS |
| Subject 派生与上下文边界 | PASS |
| 团队职责与用户决策权 | PASS |
| Cognition / CUT 权责边界 | PASS（按本报告第 10 节修订：候选材料由 Goal-chat 交接，正式 CUT 由 AI-PM 创建并拥有） |
| V0.3 历史冲突条款的识别 | PASS |
| 旧架构非 Goal-chat 场景兼容性 | OPEN |
| Conversation 技术实体与 API 映射 | OPEN |
| 整体 HCI-01 Owner 最终批准 | NOT YET APPROVED |

**最终判定：CONDITIONAL PASS。**

Goal-chat 领域设计可以作为后续详细设计的概念输入；但在进入实现设计前，必须解决与现有 AI-PM Conversation 实体和执行上下文的映射问题。整体 HCI-01 架构仍需 Owner 最终批准。

## 8. 授权边界

本报告依据用户授权助手自动完成后续设计审批和写入设计文档的范围形成，状态为 **AI-approved under delegated design-review authority**。不冒充 Owner 逐项 User-confirmed 或 Owner-approved。

本次只审查和修订设计文档；没有修改实现仓库，没有创建 PR，没有运行 CI，没有进行数据库迁移、API 实现、代码测试、合并或部署。

## 9. 审查记录

- 2026-12-20：读取 GitHub `main` 上 HCI-01 V0.3、Goal-chat 整合基线、决策登记册、团队定义和总架构协调修订；识别第 4、11、23、29.9–29.16 节与 Goal-chat 新模型之间的冲突；更新总架构协调修订的替代矩阵；形成条件通过审查报告。

## 10. CUT 职责边界复核补充（2026-12-20）

原审查表中的“Cognition / CUT 权责边界 PASS”仅表示当时识别到 Goal-chat 不应复制 CUT 生命周期；它没有充分区分候选内容与正式 CUT 对象，因此不能作为 Goal-chat 可以创建 CUT 或持有用户确认记录的依据。

现明确修订为：

- Goal-chat Completed 后，用户选择最终讨论成果；Goal-chat / LLM 整理认知变更候选材料及来源关系。候选材料不是 CUT 对象。
- Cognition 定义 CUT DTO 结构和语义。
- AI-PM 接收候选材料后创建并拥有正式 CUT，管理 CUT 生命周期、用户逐条 Review / 确认的权威记录、冻结与 digest、分发调度。
- 用户确认界面可以由 Goal-chat 呈现，但权威确认动作和记录属于 AI-PM CUT workflow。
- AI-PM 向 KB / PC / ProjC 分别调度消费，三方独立判断；Goal-chat 不创建、冻结、分发或跟踪 CUT。

相关独立领域模型、交互执行模型、总架构协调修订、兼容性审查及外部系统集成边界契约已按该语义修订。此前对 CUT 边界的 PASS 应限定为“概念职责已修订对齐”，不代表 AI-PM Intake Contract 已完成或端到端实现已就绪。

因此，原报告的 CONDITIONAL PASS 继续有效，但后续接口设计必须先明确 Goal-chat → AI-PM 交接的是认知变更候选材料，而不是 Goal-chat 创建的 CUT 对象。本文不构成实现授权。

## 11. 候选材料接收契约进展（2026-12-20）

已新增《[HCI-01 Goal-chat → AI-PM 认知变更候选材料接收契约 V0.1](./HCI-01-Goal-chat-AI-PM-认知变更候选材料接收契约-V0.1.md)》，定义 Goal-chat 将用户选定成果交接给 AI-PM 的领域语义、候选材料概念结构、来源关系、AI-PM 持久化受理、正式 CUT 创建、权威确认、幂等和恢复边界。

该契约仍为 PROPOSED。wire-level schema、认证、传输绑定、错误响应和运行参数尚未定义；AI-PM Intake 与 Cognition 消费端到端实现也未验证。因此它补齐了领域 / 集成语义，不代表接口或实现就绪。
