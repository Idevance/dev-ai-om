# HCI-01 Goal-chat 独立交互执行模型 V0.1

- 日期：2026-12-20
- 状态：**PROPOSED — INTERACTION EXECUTION MODEL**
- 依赖：
  - 《HCI-01 Goal-chat 独立领域模型 V0.1》
  - 《HCI-01 Goal-chat 消息追加与 Subject 可见性契约 V0.1》
  - 《HCI-01 Goal-chat 软件团队定义 V0.1》
  - 《HCI-01 Goal-chat 总架构协调修订 V0.1》
- 范围：定义一条用户消息如何触发一轮团队处理，以及上下文固定、团队协作、模型/工具执行和最终团队回复的领域契约。
- 非目标：数据库 schema、API、队列产品、模型供应商、Prompt 模板、Agent Runtime、工具沙箱实现和部署设计。

> 本文采用 Goal-chat 独立领域模型，不采用 AI-PM 旧 Conversation Runtime、旧 Response Envelope、旧 History Loader 或旧 interaction 业务实现。总架构中仍有效的 Context Manifest、Execution Group / Execution Graph 原则在本文中重新定义其 Goal-chat 语义。

## 1. 设计目标与最小模型

Goal-chat 必须让用户只通过自然语言与统一团队界面交流。用户不需要选择 Agent、指定工作流、填写执行参数或理解内部角色调度。

第一阶段采用一个核心概念：

**Execution：由一条已追加的用户 Message 触发的一轮团队处理。**

一个 Execution 可以包含 Team Lead 的协调、一个或多个专业角色的分析、多个模型调用和工具调用；这些内部步骤共同服务于同一条用户输入，最终由 Team Lead 组织一条团队回复。

最小对象关系：

| 概念 | 职责 |
|---|---|
| Execution | 表示一次完整的团队处理，绑定唯一源用户消息 |
| Execution Context | 固定本轮处理的 Subject 身份、可见历史边界及必要上下文来源 |
| Model Execution | 一次实际模型调用，使用自己的不可变 Context Manifest |
| Tool Invocation | 一次受授权的工具调用及其结果 |
| Team Reply | 本轮唯一面向 MainConversation 追加的正式团队回复 Message |

其中 Execution 是本阶段唯一新增的核心领域对象。Execution Context、Model Execution、Tool Invocation 是执行过程中的必要概念，不因此建立平行讨论空间或新的用户可见消息流。

## 2. 一轮 Execution 的触发与边界

### 2.1 触发条件

- 用户消息先按《消息追加与 Subject 可见性契约》成功追加到 MainConversation。
- 消息追加与对应 Execution 的建立必须属于同一个原子领域结果：不能出现用户消息已接受却没有对应执行请求，或执行请求指向不存在的源消息。
- 每条需要团队处理的用户消息对应一个 Execution。
- 同一次提交的网络重试不得创建重复 Message 或重复 Execution。
- 系统通知、纯展示内容或不需要团队处理的消息是否存在，属于消息类型设计；不得把它们误当成用户发起的 Execution。

### 2.2 一对一因果关系

每个 Execution 固定绑定：

- GoalChatId
- MainConversationId
- SourceUserMessageId
- SourceSubjectId
- 接受该消息时的 MainConversation 可见历史边界 / Sequence
- Execution 身份及其生命周期

一个 Execution 只能有一个 SourceUserMessageId。不得将多条用户消息合并为同一个 Execution，也不得让一个用户消息在正常提交路径上触发多个独立 Execution。

模型调用、工具调用和最终团队回复都必须能追溯到该 Execution；最终回复还必须明确关联源用户消息。

### 2.3 一轮的结束

Execution 在以下任一结果下结束：

- Completed：成功追加唯一的最终团队回复。
- Failed：无法继续完成本轮处理，且未成功追加最终团队回复。
- Cancelled：用户明确取消本轮处理，或执行因已确认的取消请求而终止。

Execution 结束不改变 Goal-chat、Goal 或 Subject 的生命周期与状态。

## 3. 上下文固定与 Context Manifest

### 3.1 Execution Context 固定

Execution 建立时，服务端固定源用户消息及其 Subject 上下文：

1. GoalChatId、MainConversationId、SourceUserMessageId 和 SourceSubjectId。
2. 源消息追加时的 Sequence。
3. 按 Subject lineage / Fork 规则计算的可见历史边界。
4. 当前轮处理允许使用的必要系统指令、团队角色契约及能力边界。
5. 本轮处理所需的授权上下文引用。

之后用户切换 Current Subject、追加其他 Subject 消息或修改 Subject 描述，都不得改变已经开始的 Execution 的源 Subject 和历史边界。

### 3.2 Context Manifest

Context Manifest 是一次实际 Model Execution 的不可变输入清单，而不是另一条 Conversation，也不是可任意更新的共享上下文容器。

- 每次实际模型调用都必须有自己的不可变 Context Manifest。
- Manifest 必须能说明本次调用实际使用的消息、上下文材料、角色职责指令、工具结果引用及必要来源信息。
- Manifest 只能从本 Execution 已固定的上下文和本轮合法产生/获准使用的材料构建。
- 同一 Execution 内后续模型调用可以使用前序步骤产生且允许共享的结果，但必须形成新的 Manifest；不得回写或修改已经执行过的 Manifest。
- 历史 Execution 的 Manifest 不因消息追加、Subject 切换、引用来源变化或提示词更新而被改写。
- Manifest 中的内容来源不自动获得访问授权；上下文可见性和工具授权必须分别校验。

Manifest 的精确字段、序列化格式、Token 预算和内容哈希留待后续技术设计。

### 3.3 禁止上下文漂移

执行过程中不得重新读取“当前 Current Subject”来替换 SourceSubjectId，也不得在重试时把后来追加的消息悄悄加入原 Execution 的历史。

如果本轮确实需要其他 Subject 的信息，必须遵守既有跨 Subject 引用、Public Outputs、Explicit Adoption 和授权规则，并在实际使用它的 Model Execution Manifest 中保留来源。发现相关内容不等于自动采用，也不意味着可以读取其他 Subject 的全部私有讨论。

## 4. Team Lead 与专业角色协作

### 4.1 Team Lead 是统一协调者

Team Lead 对一轮 Execution 的组织和最终回复负责：

1. 理解用户当前输入及其所在 Subject。
2. 判断问题复杂度和需要的分析深度。
3. 决定是否需要专业角色参与，以及参与哪些角色。
4. 组织必要的专业分析、模型调用和工具调用。
5. 识别重要分歧、事实不确定性和待解决问题。
6. 判断当前信息是否已足够回答。
7. 整合为一条面向用户的团队回复。

Team Lead 不代替用户决定产品方向、重要取舍或需要用户授权的动作。

### 4.2 角色不是 Agent 实例

- 固定八个角色继续作为职责契约：Team Lead、Product Manager、Business Analyst、UX Designer、UI / Visual Designer、Software Architect、Technical Lead、QA Engineer。
- 角色按需参与，不要求每轮全部参与。
- 一个模型可以承担多个角色；一个角色也可以通过多次模型调用完成分析。
- 角色身份描述专业职责和判断标准，不意味着必须创建独立 Agent、独立会话或独立持久化对象。
- 专业角色可以主动指出重要问题、挑战其他角色的判断；Team Lead 负责控制节奏和组织对用户有价值的结果。
- 不为制造团队感而强制每个角色发言。

### 4.3 内部分析与用户可见内容

- 专业角色的内部分析、协调信息、模型中间结果和工具原始输出，不自动成为 MainConversation Message。
- Team Lead 可以在最终回复中呈现有价值的专业判断、理由、实质分歧、证据摘要和不确定性。
- 不要求暴露完整内部推理过程；对用户提供结论、可核验依据、必要解释和决策影响。
- 用户始终面对统一团队回复，而不是多个 Agent 的并行发言流。

## 5. 模型调用与工具调用

### 5.1 Model Execution

Model Execution 是一次实际模型调用，不是一个新的 Conversation。

- 每次调用绑定所属 Execution 和自己的 Context Manifest。
- 调用输入必须在发起时固定；调用完成后记录结果引用和必要执行元数据。
- 模型输出只有在经过当前执行流程的校验和协调后，才能影响后续步骤或最终回复。
- 模型输出本身不自动成为权威领域事实、用户决定或正式 Goal / Subject 变更。
- 模型调用失败不改变源用户消息，也不允许把失败输出当成已完成回复。

### 5.2 Tool Invocation

Tool Invocation 表示 Execution 内的一次工具调用。

- 工具调用必须由当前 Execution 中的模型/协调步骤明确提出，并经过服务端能力和权限校验。
- 模型生成工具参数不等于获得执行授权。
- 工具权限来自独立授权规则；Goal-chat 的 OwnerScope、Subject 可见性或 Context Manifest 均不能替代工具授权。
- 工具结果属于本轮执行材料，不自动成为 MainConversation Message 或正式知识。
- 对可能产生外部副作用的工具，必须具备适当的确认、幂等和结果核验机制；不能仅因用户要求“讨论”就推断用户授权执行外部动作。
- 工具失败应作为执行结果提供给 Team Lead 判断；不得伪造成功结果或静默忽略影响判断的失败。

工具注册、参数 schema、沙箱、超时、重试策略和各类工具的人类确认策略留待后续能力与安全设计。

### 5.3 执行组织方式

Execution 内部可以按需采用顺序步骤、并行专业分析或工具调用依赖关系。

保留总架构中的两个概念，但明确其新语义：

- **Execution Group**：组织同一 Execution 中一组有共同目标的模型/工具步骤。
- **Execution Graph**：在确有依赖或并行关系时，表达这些步骤的先后和依赖。

它们只是 Execution 的内部组织方式，不是新的 Goal-chat、Conversation 或 Subject。简单问题可以只有一次模型调用，不必创建复杂执行图。第一阶段不要求所有 Execution 都持久化为复杂 DAG，也不预设固定流水线。

## 6. 最终团队回复与 MainConversation

### 6.1 唯一正式回复

- 一个 Execution 最多追加一条最终团队回复 Message。
- 最终回复由 Team Lead 组织，Message.Author 使用 Team；可保留参与角色等必要来源元数据，但不为每个角色分别追加消息。
- 最终回复归属于 Execution 的 SourceSubjectId，而不是回复完成时的 Current Subject。
- 即使 Source Subject 在执行期间已不再是 Current Subject，或已被标记为 Inactive，仍可追加该 Execution 的最终回复；这是完成已接受交互的结果，不是向该 Subject 接受新的用户输入。前提是 GoalChat 仍为 Active，且该 Execution 未被取消。
- 最终回复通过 ExecutionId 和 SourceUserMessageId 与触发它的用户消息建立明确因果关系。
- 最终回复使用 MainConversation 的权威追加顺序分配 Sequence。
- 最终回复追加成功与 Execution 标记 Completed 必须形成一个一致的领域结果，避免出现回复已写入但 Execution 仍显示未完成，或同一 Execution 重复追加两条回复。

### 6.2 什么不进入 MainConversation

以下内容默认不作为独立 MainConversation Message：

- 专业角色的内部分析；
- Team Lead 的内部调度和协调步骤；
- 模型调用的原始中间输出；
- 工具调用请求和原始工具结果；
- Execution Group / Execution Graph 的内部节点和边；
- Context Manifest 的完整内容。

如果某些结果对用户有价值，由 Team Lead 在最终回复中以摘要、证据、链接或可读结果呈现。是否需要额外的执行审计与诊断存储属于独立技术/运维设计，不得通过把内部日志塞入 MainConversation 解决。

### 6.3 最终回复失败

若最终回复尚未成功追加，Execution 不得标记 Completed。系统可以在相同固定上下文下恢复或重试最终回复生成/追加，但必须确保同一 Execution 最多只有一条权威最终回复。

## 7. 生命周期、失败、取消与重试

Execution 采用最小状态集合：

| 状态 | 含义 |
|---|---|
| Queued | 源用户消息已接受，等待开始处理 |
| Running | 团队正在处理本轮消息 |
| Completed | 唯一最终团队回复已成功追加 |
| Failed | 本轮处理失败，尚无成功追加的最终回复 |
| Cancelled | 本轮处理已按明确取消请求终止 |

状态转换：

- Queued → Running
- Queued → Cancelled
- Running → Completed
- Running → Failed
- Running → Cancelled
- Failed → Running（用户或系统策略明确发起恢复/重试，且满足下述重试窗口）

Completed 和 Cancelled 是终态；不得重新打开。Failed 表示本轮没有成功交付回复，但允许在受限条件下恢复同一个 Execution。

### 7.1 失败处理

- 用户原始 Message 不因 Execution 失败而删除或改写。
- 失败必须保留足以说明失败阶段和原因类别的信息；具体诊断日志结构留待技术设计。
- 若工具调用已产生外部副作用，重试前必须核验其结果或使用可靠幂等机制，不能盲目重复执行。
- 重试继续绑定同一 SourceUserMessageId、SourceSubjectId 和原始可见历史边界。
- 重试不得自动引入失败之后的新消息或新的 Current Subject 上下文。
- 每次新的实际模型调用仍使用新的不可变 Context Manifest；原有 Manifest 不修改。

### 7.2 取消处理

- 用户可以明确取消 Queued 或 Running 的 Execution。
- 取消是对本轮处理的控制，不是删除用户消息，也不等于取消或终止 Goal-chat。
- 系统应尽力停止尚未完成的模型/工具工作；对已经发生且不可逆的外部副作用，必须如实保留结果，不能声称已撤销。
- 取消确认后，不得再追加该 Execution 的最终团队回复。
- 已完成的 Execution 不接受取消。

### 7.3 Failed 重试窗口

- Failed 是一次处理尝试失败后的可见状态；同一 Execution 的恢复仍沿用原 SourceUserMessageId、SourceSubjectId 和历史边界，不创建第二个 Execution。
- 只有在同一 Subject 尚未接受后续用户消息时，才允许将该 Failed Execution 恢复为 Running。
- 一旦该 Subject 接受了后续用户消息，之前的 Failed Execution 不再允许恢复；用户如仍需要处理原问题，应在当前讨论中重新提出，形成新的用户 Message 和新的 Execution。
- 因此，Failed 结束该 Subject 对新输入的阻塞；是否重试必须在接受下一条用户消息之前决定。系统不得在后续消息已被接受后，悄悄恢复旧 Execution 并造成回复交错。

### 7.4 同一 Subject 的执行并发
### 7.4 同一 Subject 的执行并发

沿用消息追加与 Subject 可见性契约 V0.1 的简化约束：

- 同一 Subject 同一时刻最多一个未完成的 Execution。
- 在该 Subject 的 Execution 完成、失败或明确取消前，不接受该 Subject 的第二条用户消息。
- 不同 Subject 的 Execution 可以并行。
- 不引入同一 Subject 的消息排队、并发回复排序或多轮交错协调机制。

此约束是 V0.1 的有意简化；未来若真实使用场景证明需要更高并发，再单独设计。

### 7.5 GoalChat 终止与未完成 Execution

GoalChat 进入终态与 Execution 执行必须有明确的先后和写入栅栏：

- GoalChat 转为 Completed 前，必须不存在 Queued 或 Running 的 Execution。Failed、Completed、Cancelled 均视为已停止执行；用户可以在处理失败后决定是否继续讨论或完成 GoalChat。
- GoalChat 转为 Cancelled 时，所有 Queued Execution 必须取消；所有 Running Execution 必须收到取消请求。
- GoalChat 一旦进入 Completed 或 Cancelled，服务端必须拒绝所有尚未完成 Execution 的最终回复追加、工具结果写入 MainConversation 或其他新的讨论消息。
- 正在运行的模型/工具调用应尽力停止。若外部副作用已发生或无法确认是否发生，执行记录必须如实保留并按工具副作用规则核验；GoalChat 终态不能被解释为外部副作用已撤销。
- 取消请求的异步收敛可以晚于 GoalChat 状态转换，但任何迟到的 Worker 都不能越过终态写入栅栏。Execution 在停止确认后转为 Cancelled；不得在终态后追加最终团队回复。
- GoalChat Completed 不自动取消已完成或 Failed 的 Execution，也不改变它们的历史状态；它只允许在没有 Queued / Running Execution 时发生。

## 8. 与 Goal-chat 其他领域行为的边界

### 8.1 Subject 切换

Execution 一旦开始，Subject 身份和上下文边界固定。用户可以在其他允许的交互中切换 Current Subject，但该切换不会迁移、重定向或修改正在运行的 Execution。

### 8.2 Goal / Subject 变更

模型或专业角色可以提出 Goal、Subject 或其关系的整理建议，但不能仅凭内部分析自动执行需要用户决定的创建、确认、切换、派生、拆分或合并动作。相关动作继续遵守各自领域契约和用户授权门槛。

### 8.3 Cognition 变更候选材料与 CUT

- Execution 可以在讨论中形成阶段性认识或建议，但不能因此绕过 Goal-chat 完成条件。
- Goal-chat Completed 后，用户选择最终成果；Goal-chat 将选定成果及来源关系整理为认知变更候选材料，交接给 AI-PM。
- LLM 可协助整理符合 Cognition 所定义 CUT DTO 的候选内容，但该内容在 AI-PM 创建正式 CUT 对象前，不是 CUT 草案对象。
- AI-PM 接收候选材料后创建并拥有正式 CUT 草案，负责用户逐条 Review / 确认的权威记录、内容冻结与 digest、生命周期和分发调度。
- 用户确认界面可以由 Goal-chat 呈现，但权威确认操作和记录属于 AI-PM CUT workflow。
- Execution / Goal-chat 不拥有 CUT 身份、状态、冻结、分发或消费结果跟踪职责。
- 模型生成的内容不因写入最终团队回复而自动成为正式 Cognition。

### 8.4 旧 AI-PM Conversation 实现

本模型独立定义 Execution、模型调用、工具调用和最终回复语义。不采用旧 AI-PM Conversation Runtime、旧 Response Envelope、旧 History Loader、旧 Context Anchor / Item 或旧 interaction 业务实现。任何跨系统对接都必须通过后续明确的集成契约，不得让旧实现反向决定 Goal-chat 领域模型。

## 9. 关键不变量

1. 每个 Execution 恰好绑定一条已追加的源用户 Message。
2. 每个 Execution 固定一个 SourceSubjectId 和源消息可见历史边界。
3. Current Subject 后续变化不改变已开始 Execution 的上下文。
4. 每次实际 Model Execution 使用独立且不可变的 Context Manifest。
5. 模型调用、工具调用和最终回复均可追溯到所属 Execution。
6. 工具调用权限独立校验，模型输出不能自行授予权限。
7. 内部角色分析、模型中间输出和工具原始结果默认不成为 MainConversation Message。
8. 一个 Execution 最多追加一条最终团队回复，且最终回复归属源 Subject。
9. Execution Completed 与最终回复成功追加保持一致。
10. Failed 重试沿用原始源消息和上下文边界，不吸收后续消息。
11. Cancelled 后不得追加该 Execution 的最终团队回复。
12. 同一 Subject 同时最多一个未完成 Execution；不同 Subject 可并行。
13. Execution 状态不改变 Goal-chat、Goal 或 Subject 状态。
14. Execution 不能绕过 Goal-chat 完成及用户逐条确认的 CUT 流程。

## 10. 本阶段明确不设计的内容

本阶段不定义：

- 数据库表、索引、事务、锁、租约和持久化日志格式；
- API 路由、事件协议、队列、Worker 部署和消息传输协议；
- 模型供应商、模型路由算法、Prompt 模板和 Token 预算算法；
- Agent Runtime、多 Agent 通信协议或角色独立进程；
- 工具注册中心、参数 schema、沙箱和具体授权 UI；
- 工具副作用补偿、通用 Saga 或分布式事务框架；
- 完整可观测性、审计日志、指标和追踪系统；
- 附件、多模态上下文的完整数据结构；
- 跨 Subject Public Output / Explicit Adoption 的新规则；
- 用户可配置的并发、排队和自动重试策略。

这些内容应在领域执行契约稳定后按需设计，不能提前引入复杂基础设施。

## 11. 设计结论

Goal-chat V0.1 的交互执行采用以下最小模型：

1. 用户消息成功追加时，原子建立一个 Execution。
2. Execution 绑定唯一源消息、Source Subject 和固定的可见历史边界。
3. Team Lead 根据问题复杂度组织固定团队角色，按需进行模型和工具调用。
4. 每次实际模型调用拥有独立、不可变的 Context Manifest。
5. Execution Group / Execution Graph 仅在需要时组织内部步骤，不构成新的对话容器。
6. 内部分析和工具结果默认不进入 MainConversation。
7. Team Lead 最终组织一条 Team Message，追加到源 Subject。
8. Execution 只有在最终回复成功追加后才 Completed。
9. 失败、取消和重试不改变源消息及原始上下文身份。
10. 同一 Subject 暂不支持并发 Execution 或消息排队。

本模型保持自然语言交互和统一团队界面，同时为模型、工具和角色协作提供明确的执行边界。它没有把团队角色膨胀为多个 Agent，也没有引入完整工作流引擎。

本文是 Goal-chat 领域交互执行设计，不是数据库/API 规格，也不是实现授权。下一阶段应审查该模型与 Goal-chat 独立领域模型、消息追加/Subject 可见性契约及团队角色契约之间的一致性，再决定是否进入技术契约设计。
