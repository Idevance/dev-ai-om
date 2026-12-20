# HCI-01 Goal-chat 跨文档一致性审查报告 V0.1

- 日期：2026-12-20
- 状态：**PASS — DESIGN BASELINE CONSISTENT**
- 审查范围：Goal-chat 独立领域模型、消息追加与 Subject 可见性契约、独立交互执行模型、软件团队定义、总架构协调修订，以及 AI-PM / Cognition 兼容性审查中的独立建模决策。
- 审查方式：读取 GitHub main 当前版本；对核心概念、状态、归属、权限和执行边界进行交叉核对；对发现的文档缺口进行最小修订并回读验证。
- 非目标：实现代码审查、schema/API 核验、运行测试、CI 验证或实现授权。

## 1. 审查结论

**PASS — DESIGN BASELINE CONSISTENT**

五份核心设计文档在领域所有权、消息模型、Subject 上下文、团队协作和交互执行方面形成一致的设计基线。AI-PM / Cognition 兼容性审查中的独立建模决策与该基线一致：Goal-chat 独立定义自身领域与执行语义，不采用旧 AI-PM Conversation Runtime / Envelope / History Loader / interaction 业务实现；外部系统通过显式集成契约对接。

审查中发现并修复了三个需要明确的边界：

1. 工具调用、工具结果及内部系统记录与 MainConversation Message 的关系；
2. Failed Execution 的重试窗口与同一 Subject 接受后续用户消息之间的关系；
3. GoalChat 进入 Completed / Cancelled 时，未完成 Execution 的停止和迟到写入保护。

修订后已回读两个受影响文件，并验证关键规则均存在。未发现需要改变核心领域模型或团队协作方向的剩余矛盾。

本结论只表示当前设计文档之间的一致性审查通过，不表示 Owner 已对整个 HCI-01 总架构作最终批准，也不表示任何实现已经完成或经过测试。

## 2. 审查基线

| 文档 | 当前审查结论 |
|---|---|
| 《Goal-chat 独立领域模型 V0.1》 | GoalChat 聚合根、唯一 MainConversation、原始 Message、Subject lineage、Goal 与 Current Subject 的边界清楚 |
| 《消息追加与 Subject 可见性契约 V0.1》 | 消息追加、Sequence、Fork 可见性、Current Subject 竞态及异步执行源身份规则明确 |
| 《独立交互执行模型 V0.1》 | Execution、Context Manifest、角色协作、模型/工具调用、最终团队回复及失败/取消边界明确 |
| 《软件团队定义 V0.1》 | 固定八角色、Team Lead 统一协调、专业角色按需参与、分歧与足够回答原则一致 |
| 《总架构协调修订 V0.1》 | Goal-chat 所有权与生命周期已协调；Context Manifest、Execution Group / Graph 等兼容原则被保留并重新定义 |
| 《AI-PM / Cognition 兼容性审查 V0.1》 | 独立建模决策、不复用旧 Conversation 业务实现及 CUT 外部集成边界一致 |

## 3. 一致性检查结果

### 3.1 领域对象与所有权 — PASS

- GoalChat 是讨论聚合根。
- 每个 GoalChat 恰好一个 MainConversation。
- Message 是 MainConversation 中唯一的原始消息记录。
- Subject 属于 GoalChat，通过 ParentSubjectId / ForkMessageId 表达派生。
- Goal 与 Subject 是独立维度。
- CurrentSubjectId 是当前交互焦点，不是 Subject 状态或独立 Conversation。
- 不建立 per-Subject / per-Goal MainConversation，不建立独立 Branch 实体，不复制派生消息。

### 3.2 消息追加与 Subject 可见性 — PASS

- 消息追加由服务端权威处理，SubjectId 在产生时固定。
- Sequence 提供稳定的追加顺序。
- Subject 可见历史按完整 lineage 和 Fork 边界递归计算。
- 所有读取、模型上下文和工具执行遵守同一服务端可见性规则。
- Current Subject 切换不重定向已接受消息或正在运行的 Execution。
- 跨 Subject 引用不改变来源消息归属，也不绕过授权。

### 3.3 团队角色与用户交互 — PASS

- 用户通过自然语言与统一团队界面交互。
- Team Lead 负责组织、角色选择、协调和最终团队回复。
- 八个固定角色是职责契约，不要求八个独立 Agent。
- 专业角色按需参与，允许有依据的分歧，不强制每轮发言或统一结论。
- 内部分析不自动变成用户可见消息；团队回复遵守足够回答原则。

### 3.4 Execution 与上下文固定 — PASS

- 每条需要团队处理的用户消息对应一个 Execution。
- Execution 固定 SourceUserMessageId、SourceSubjectId 和源消息可见历史边界。
- 每次实际 Model Execution 有独立、不可变的 Context Manifest。
- Execution Group / Execution Graph 仅组织一轮内部步骤，不构成新的讨论容器。
- 工具权限独立于上下文选择和模型输出，模型不能自行授予权限。
- 最终团队回复由 Team Lead 组织，归属源 Subject，并通过 Execution 因果关联回源用户消息。

### 3.5 MainConversation 消息与执行内部材料 — PASS（已补充澄清）

消息可见性契约原先将工具调用、工具结果和内部系统消息描述为归属 SourceSubjectId，交互执行模型则规定这些内部材料默认不进入 MainConversation。两者并非领域方向冲突，但“归属”容易被误读为“必须成为 Message”。

已在消息可见性契约第 7.2 节澄清：这些记录在执行上下文中关联 SourceSubjectId，不因此成为 MainConversation Message；只有最终团队回复或明确设计为用户可见的讨论消息才追加到 MainConversation。

### 3.6 Failed 重试与同一 Subject 输入 — PASS（已补充约束）

原文同时允许 Failed → Running 重试，并允许 Execution 失败后接受下一条用户消息。若没有时间窗口，旧 Execution 可能在新消息已被接受后恢复，造成回复交错。

已在交互执行模型第 7.3 节明确：
- Failed Execution 仍是原 Execution，不创建第二个 Execution；
- 只有同一 Subject 尚未接受后续用户消息时，才允许恢复；
- 一旦后续用户消息已被接受，旧 Failed Execution 不再恢复；用户可重新提出问题，产生新的 Message / Execution；
- Failed 结束对新输入的阻塞，重试必须在接受下一条消息之前决定。

### 3.7 GoalChat 终态与未完成 Execution — PASS（已补充约束）

领域模型要求 GoalChat 进入终态后不得追加新讨论消息；消息可见性契约要求正在执行的工作遵守生命周期收敛；执行模型此前尚未明确两者的交接。

已在交互执行模型第 7.5 节明确：
- GoalChat Completed 前不得存在 Queued / Running Execution；
- GoalChat Cancelled 时，Queued Execution 取消，Running Execution 收到取消请求；
- GoalChat 进入终态后，服务端拒绝未完成 Execution 的最终回复和其他讨论写入；
- 取消收敛可以异步完成，但迟到 Worker 不得越过终态写入栅栏；
- 外部副作用必须如实核验，不得把 GoalChat 取消误称为副作用已撤销。

### 3.8 Subject Inactive 与已接受回复 — PASS（已补充明确）

Subject 在 Execution 期间可能不再是 Current Subject，甚至变为 Inactive。已明确：只要 GoalChat 仍为 Active 且 Execution 未取消，已接受的 Execution 仍可将最终回复追加到原 SourceSubjectId。这是完成既有交互，不代表重新开放该 Subject 接收新用户输入。

### 3.9 CUT / Cognition 边界 — PASS

- GoalChat 讨论期间不触发正式 CUT 分发。
- GoalChat Completed 是正式发起 Cognition 变更的必要前提，但不代表必须产生 CUT。
- 用户选择最终成果并逐条确认 CUT 草稿后，才进入现有 AI-PM / Cognition 流程。
- Cognition 定义 CUT DTO；LLM 生成符合 DTO 的内容；现有权威流程负责 CUT 身份、生命周期和分发；KB / PC / ProjC 独立判断是否接受。
- Goal-chat 不建立平行知识库或 CUT 生命周期。

## 4. 本轮文档修订记录

### 4.1 消息追加与 Subject 可见性契约

文件：`docs/设计/HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md`

- 修订 commit：`2901747272ac703618649324685eb8da0c27d901`
- 回读 blob SHA：`dca93f2879e7c4c0d31c7abe640c548fc8667718`
- 修改：第 7.2 节明确执行内部材料的 Subject 关联不等于 MainConversation Message。

### 4.2 独立交互执行模型

文件：`docs/设计/HCI-01-Goal-chat-独立交互执行模型-V0.1.md`

- 修订 commit：`0f537adf0e582d282001ca3b720597639e48eaad`
- 回读 blob SHA：`dea94f9c77829ebb6fa01f23d796204c0d152165`
- 修改：
  - 明确 Subject Inactive / 非 Current 时已接受回复仍归属源 Subject；
  - 增加 Failed 重试窗口；
  - 增加 GoalChat 终止与未完成 Execution 的协调规则及终态写入栅栏。

### 4.3 回读验证

已重新读取上述两个 main 文件，并检查以下关键断言：
- 内部工具材料不自动成为 MainConversation Message；
- Inactive Subject 的已接受回复仍可写回源 Subject；
- 后续消息被接受后旧 Failed Execution 不再恢复；
- GoalChat Completed 前不存在 Queued / Running Execution；
- GoalChat Cancelled 后迟到 Worker 不能追加最终回复；
- 文档仍明确不构成实现授权。

全部检查通过。

## 5. 剩余 Open Items

以下事项属于后续技术契约或产品交互设计，不阻止当前领域设计一致性通过：

1. Execution、Model Execution、Tool Invocation、Context Manifest 的持久化与 API 表达。
2. 终态写入栅栏、取消确认、Worker lease / fencing token 的具体实现。
3. 工具副作用的幂等、核验与补偿策略。
4. Context Manifest 的精确 schema、来源引用、版本和可验证性。
5. 跨 Subject Public Outputs / Explicit Adoption 的具体授权交互。
6. Product / Project Owner Scope、Work Scope 和 Authorization 的集成协议。
7. 流式回复是否作为临时 UI 状态呈现，以及最终 Message 的提交时机。
8. Execution 审计、诊断、可观测性与隐私边界。

这些事项应在后续技术设计中逐项解决；不得通过复用旧 AI-PM Conversation 业务模型来绕过 Goal-chat 已确认的独立语义。

## 6. 审查边界与授权

本次审查只核对并修订设计文档。没有：
- 修改任何实现仓库；
- 修改数据库或 API；
- 执行测试或 CI；
- 创建实现 PR、合并代码或部署；
- 声称任何运行时代码已经实现上述契约。

本报告状态为 **PASS — DESIGN BASELINE CONSISTENT**，属于已授权范围内的设计审查结论，不等同于 Owner 对整个 HCI-01 产品架构的最终批准，也不构成实施授权。

## 7. 结论

Goal-chat 的独立领域模型、消息追加与 Subject 可见性、团队角色协作、独立交互执行和 AI-PM / Cognition 集成边界已形成相互一致的 V0.1 设计基线。

本阶段不再建议增加新的核心执行实体或复杂工作流机制。下一步应进入有边界的技术契约设计：先确定 Execution 持久化与状态一致性、终态 fencing、Context Manifest 和工具授权接口，再决定 schema/API。实现仍需单独授权。
