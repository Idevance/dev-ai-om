# HCI-01 Goal-chat 执行持久化与上下文清单技术契约 V0.1

- 日期：2026-12-20
- 状态：**PROPOSED — TECHNICAL CONTRACT**
- 依赖：
  - 《HCI-01 Goal-chat 独立领域模型 V0.1》
  - 《HCI-01 Goal-chat 消息追加与 Subject 可见性契约 V0.1》
  - 《HCI-01 Goal-chat 独立交互执行模型 V0.1》
- 范围：定义 Execution 的最小持久化要求、状态一致性、GoalChat 终态写入栅栏，以及 Context Manifest 的可追溯契约。
- 非目标：具体数据库 schema、API 路由、消息队列、Worker 部署、模型供应商适配、工具注册中心和完整运维可观测性。
- 设计原则：**先保证可恢复、不可越权和可解释；不引入事件溯源、通用工作流引擎或新的对话容器。**

> 本文是技术行为契约，不是某种数据库或运行时的选型，也不构成实现授权。

## 1. 设计目标与边界

本阶段只解决三个问题：

1. 用户消息被接受后，Execution 必须可靠存在，并能从进程重启、Worker 故障和网络重试中恢复。
2. GoalChat 进入 Completed / Cancelled 后，任何迟到的异步执行都不能再写入讨论历史。
3. 每次实际模型调用必须能够说明模型实际收到的上下文，而不是只记录“原本打算发送什么”。

本契约沿用既有领域边界：

- GoalChat 是唯一聚合根；一个 GoalChat 只有一个 MainConversation。
- 用户消息与 Execution 的建立是一个原子领域结果。
- Execution 是一轮用户消息触发的处理。
- Model Execution 是 Execution 内的一次实际模型调用。
- Tool Invocation 是 Execution 内的一次工具调用。
- Context Manifest 是一次 Model Execution 的不可变输入清单。
- 不把 Model Execution、Tool Invocation 或 Context Manifest 变成新的 Conversation 或用户可见消息流。
- 不采用旧 AI-PM Conversation Runtime、旧 History Loader、旧 Response Envelope 或旧 Context Anchor / Item 实现。

## 2. 最小持久化模型

### 2.1 Execution 是持久化权威记录

每轮用户输入对应一个持久化 Execution。Execution 至少应保存以下信息：

| 信息 | 最低要求 | 目的 |
|---|---|---|
| 身份 | ExecutionId | 唯一标识一轮处理 |
| 所属关系 | GoalChatId、MainConversationId | 确定聚合和消息流 |
| 源消息 | SourceUserMessageId、SourceMessageSequence | 追溯触发本轮的用户消息 |
| 源上下文 | SourceSubjectId、AcceptedContextBoundary | 固定 Subject 与可见历史边界 |
| 状态 | Queued / Running / Completed / Failed / Cancelled | 表达当前权威生命周期 |
| 调度信息 | CreatedAt、StartedAt、FinishedAt（适用时） | 恢复与诊断 |
| 结果关联 | FinalTeamMessageId（Completed 时） | 证明最终回复已提交 |
| 失败/取消摘要 | FailureCategory、CancellationReason（适用时） | 解释非成功终态 |

字段名是语义名称，不要求照搬为数据库列。诊断堆栈、完整日志和供应商原始响应不属于 Execution 的核心状态字段。

Execution 必须可独立于 Worker 内存存在。进程重启后，系统应能根据持久化状态识别待处理、运行中、已完成、失败或已取消的执行；不能把“Worker 仍记得它”作为执行存在的依据。

### 2.2 执行过程记录

Execution 内允许存在两类子记录：

**Model Execution**
- 标识一次实际模型调用。
- 关联 ExecutionId 和唯一 ContextManifestId。
- 记录调用序号、模型/供应商标识（适用时）、开始与结束时间、结果状态，以及输出或错误的受控引用。
- 每次真正发起模型调用都创建独立记录；重试模型调用不得覆盖之前的记录。

**Tool Invocation**
- 标识一次实际工具调用。
- 关联 ExecutionId，并记录工具身份、调用状态、必要的请求/结果引用及副作用核验状态（适用时）。
- 发起外部调用前先持久化“已准备/待执行”的调用记录；获得结果后再持久化结果。
- 重试不得把一次可能已产生外部副作用的调用伪装成从未执行。必须先按工具自身的幂等与核验契约判断能否重发。

这两类记录服务于执行恢复和追溯，不要求 V0.1 把 Execution 实现成复杂 DAG，也不要求每个 Execution 都有多条 Model Execution 或 Tool Invocation。

### 2.3 不采用事件溯源

V0.1 不要求保存完整领域事件流，也不要求通过重放所有事件重建当前状态。

权威状态可以采用普通持久化记录维护；必要的状态变更时间、版本和诊断信息可作为辅助记录。不得为了审计完整性而引入一套与 Execution 状态并行、且可能互相矛盾的生命周期系统。

## 3. 用户消息接受与 Execution 创建的一致性

### 3.1 原子接受

用户消息被接受的唯一成功结果必须同时包含：

1. Message 已写入 MainConversation，拥有唯一 MessageId、Sequence 和 SubjectId。
2. 对应 Execution 已持久化，且 SourceUserMessageId / SourceSubjectId / SourceMessageSequence 与该 Message 完全一致。
3. Execution 初始状态为 Queued。
4. 该 Subject 的执行占用关系已建立，使系统不会同时接受同一 Subject 的第二条用户消息。

以上内容必须具有单一原子提交语义。不能出现以下部分成功：

- 用户消息已接受，但没有 Execution；
- Execution 已建立，但源 Message 不存在；
- 同一用户提交重试产生重复 Message 或重复 Execution；
- 同一 Subject 同时接受两条尚未处理完的用户消息。

若原子提交失败，服务端不得向客户端报告消息已成功接受。幂等重试必须返回原有成功结果，而不是新建一轮处理。

### 3.2 Worker 唤醒不是权威事实

持久化提交后，系统可以通过队列、通知、轮询或其他机制唤醒 Worker。唤醒消息只是调度提示，不是 Execution 已存在或已被接受的权威证明。

- 唤醒消息丢失，不得导致 Queued Execution 永久丢失。
- 同一 Execution 被重复唤醒，不得导致重复完成或重复追加回复。
- Worker 必须重新读取并校验权威持久化状态，不能仅凭队列消息执行写入。
- 具体使用何种队列或调度产品不在本契约范围内。

### 3.3 Running 的取得

Worker 开始处理时，必须以原子条件将 Queued Execution 转为 Running，或按明确恢复规则取得一个可恢复的 Failed Execution。

只有成功取得当前执行权的 Worker 才能继续产生该 Execution 的执行结果。重复领取、迟到领取或已失效 Worker 不得被视为有效执行者。

V0.1 不规定 Worker lease 的具体时长、心跳协议或调度算法；这些实现必须满足本节的单一有效执行权要求。

## 4. Execution 状态与恢复契约

### 4.1 状态转换

沿用既有最小状态集合：

- Queued → Running
- Queued → Cancelled
- Running → Completed
- Running → Failed
- Running → Cancelled
- Failed → Running：仅允许在既有契约规定的重试窗口内恢复同一个 Execution。

Completed 和 Cancelled 是终态。Failed 可以在受限窗口内恢复，但一旦同一 Subject 已接受后续用户消息，旧 Failed Execution 不得再恢复。

### 4.2 状态提交规则

- 状态转换必须由服务端基于当前持久化状态执行条件更新，不能信任 Worker 本地缓存的状态。
- 同一状态转换的重复请求应幂等返回当前结果。
- 不满足前置状态的转换必须拒绝，不能静默覆盖。
- Execution 完成必须与唯一最终 Team Message 的追加构成一个原子领域结果。
- Completed 必须有且仅有一个 FinalTeamMessageId；非 Completed 状态不得声明已有成功最终回复。
- 最终回复写入失败时，Execution 不得先行标记 Completed。
- 已取消或已失效的 Worker 不得通过重试状态更新重新取得执行权。

### 4.3 故障恢复

系统重启或 Worker 丢失后：

- Queued Execution 可重新调度。
- Running Execution 必须经恢复判定，确认原 Worker 已失去有效执行权后，才能恢复处理。
- 恢复必须沿用原 Execution、源用户消息、SourceSubjectId 和原始上下文边界。
- 任何恢复中的模型调用都创建新的 Model Execution 和新的 Context Manifest；不得覆盖先前调用记录。
- 如果工具调用可能已产生外部副作用，先核验结果或使用工具自身的幂等保障，再决定是否重试。
- 无法安全判断外部副作用是否发生时，应将 Execution 留在可诊断的失败/待人工处理路径，不得假设“肯定没执行”。

## 5. GoalChat 终态写入栅栏

### 5.1 必须解决的竞态

仅在 Worker 开始时检查 GoalChat.Active 不够。例如：

1. Worker 读取到 GoalChat 为 Active。
2. 用户将 GoalChat 取消。
3. Worker 使用之前读取的状态追加最终回复。

因此，终态校验必须发生在每一次权威写入的提交边界，而不能只发生在执行开始时。

### 5.2 最小 fencing 契约

为每个 GoalChat 维护一个单调递增的 **WriteEpoch（写入代次）**，作为异步执行写入的栅栏版本：

- GoalChat Active 时，接受用户消息并建立 Execution 的操作，记录当时的 WriteEpoch。
- Execution 及其异步 Worker 携带该代次；该值在本轮执行中固定。
- GoalChat 从 Active 转为 Completed 或 Cancelled 时，必须在同一个权威状态转换中递增 WriteEpoch，并提交终态。
- 任何由异步 Worker 发起、可能改变 GoalChat 讨论状态或 MainConversation 内容的写入，都必须在其最终提交边界同时验证：
  1. GoalChat 当前仍为 Active；
  2. Worker 携带的 WriteEpoch 等于 GoalChat 当前 WriteEpoch；
  3. Execution 仍处于允许该写入的状态，且调用者仍持有有效执行权。
- 任一条件不满足，写入必须拒绝；不得通过重试旧请求绕过栅栏。

WriteEpoch 是并发安全令牌，不是新的领域实体，也不表示 GoalChat 的业务版本历史。它只解决旧异步工作能否继续写入的问题。

### 5.3 线性化与原子边界

GoalChat 终态转换与异步写入必须在同一个权威一致性边界内竞争：

- 若某次合法写入先完成提交，则该写入属于终态转换之前已接受的结果。
- 若终态转换先完成，则旧 WriteEpoch 的写入全部失败。
- 不允许出现终态已提交、但旧 Worker 随后仍成功追加最终回复或其他讨论 Message 的状态。

具体可使用事务、条件写入、版本比较或等效机制实现；关键要求是具有可证明的单一先后顺序。仅靠应用层“先查询、再写入”不满足要求。

### 5.4 写入范围

至少以下操作必须受栅栏保护：

- 异步追加最终 Team Message；
- Execution 的 Completed 提交；
- 异步写入可能影响 MainConversation 或 GoalChat 领域状态的执行结果；
- 任何延迟到达、但试图改变讨论状态的 Worker 写入。

工具原始输出和内部诊断材料不应写入 MainConversation。它们即使需要在 GoalChat 终止后完成技术性落盘，也不能借此改变 GoalChat 讨论内容或绕过工具副作用处理规则。

### 5.5 终止操作的约束

- GoalChat Completed 前，仍须满足既有规则：不存在 Queued 或 Running Execution。
- GoalChat Cancelled 时，Queued Execution 取消，Running Execution 收到取消请求。
- Cancelled 的终态提交递增 WriteEpoch；未及时收到取消通知的 Worker 也会在写入时被栅栏拒绝。
- 取消请求的异步收敛可以晚于 GoalChat 状态转换，但迟到 Worker 不得写入 MainConversation。
- 终态不能证明外部工具副作用已撤销；其核验结果必须如实记录。

## 6. Context Manifest 契约

### 6.1 定义

Context Manifest 是一次实际 Model Execution 的不可变输入清单。它回答：

**“这一次模型调用实际使用了哪些输入、这些输入来自哪里、按什么顺序进入上下文？”**

Manifest 不是计划清单，不是完整知识库，也不是把消息正文复制一份的新 Conversation。

每次实际模型调用必须先形成并持久化一个 Manifest，再发起该模型调用。实际发送的模型输入必须与该 Manifest 所描述的输入一致。

### 6.2 最小内容

每个 Manifest 至少包含以下语义信息：

| 信息 | 要求 |
|---|---|
| 身份与归属 | ContextManifestId、ExecutionId、ModelExecutionId |
| 创建信息 | 创建时间、Manifest 格式版本 |
| 源输入 | SourceUserMessageId、SourceSubjectId、源消息 Sequence、固定上下文边界 |
| 消息材料 | 实际纳入的 MessageId 列表及其顺序；说明必要的裁剪或转换 |
| 非消息材料 | 实际纳入的系统指令、角色契约、工具说明等材料的稳定版本/身份 |
| 执行材料 | 实际使用的前序模型输出、Tool Invocation 结果等引用及来源 |
| 跨 Subject 材料 | 若获准使用，记录来源 Subject / Message / 输出身份及其采用依据 |
| 完整性 | 能够验证 Manifest 描述的输入材料未被事后静默替换的完整性信息 |

这是语义最低要求，不是最终 JSON schema。实现可以用不可变引用、版本号、内容摘要或受控快照满足要求，不要求将所有正文复制到 Manifest。

### 6.3 消息与派生历史

- 纳入的 MainConversation 消息必须使用权威 MessageId 引用。
- 消息集合必须遵循 Subject 可见性契约，不能因为 Manifest 构建器或 Worker 拥有更广泛读取权限而扩大可见范围。
- Manifest 应保留实际纳入消息的顺序；不能只记录一个 Sequence 上限而无法说明实际哪些消息被纳入。
- 如发生上下文裁剪、摘要替代或内容转换，必须记录实际使用的材料及其来源关系；不能把被裁剪掉的原始消息误记为模型已读。
- Subject 派生历史的来源可通过既有 lineage 关系追溯，不需要复制消息正文。

### 6.4 指令、角色与能力材料

- 系统指令和固定角色契约必须记录稳定版本或不可变身份；只记录“使用了最新 Prompt”不够。
- 如果指令或角色契约没有版本化身份，至少必须保留可验证的内容摘要及必要快照，确保未来能够解释当时的输入。
- 动态工具说明、能力声明或授权上下文只有在实际进入模型输入时才列入 Manifest。
- Manifest 记录上下文材料，不授予模型或工具任何权限。工具执行仍须独立完成服务端授权校验。

### 6.5 工具结果和跨 Subject 信息

- 工具结果通过 Tool Invocation 身份及不可变结果引用纳入 Manifest。
- 只记录模型实际收到的工具结果内容或受控快照，不把“工具调用成功”当作模型已经看到结果。
- 跨 Subject 内容必须遵守现有 Public Outputs / Explicit Adoption 与授权契约。
- 只有在某次 Model Execution 实际使用跨 Subject 材料时，才将其来源写入该次 Manifest。
- 不因建立 Manifest 而默认允许读取其他 Subject 的完整历史，也不自动将引用内容视为当前 Subject 已接受的事实或决定。

### 6.6 不可变与重试

- Manifest 创建后不可修改或复用为另一轮模型调用的 Manifest。
- 同一 Execution 的下一次模型调用必须创建新的 Manifest。
- 模型调用失败后重试，也必须创建新的 Model Execution 和新的 Manifest；旧记录保留。
- 如果重试输入与之前完全相同，仍创建新的调用记录；可通过内容摘要说明输入是否相同。
- 已存在的 Manifest 不因 Prompt 更新、Subject 重命名、后续消息追加或来源内容后来变化而被改写。

### 6.7 完整性与可解释性

Manifest 应能支持以下核验：

1. 该调用属于哪一个 Execution，触发源消息是什么。
2. 当时使用哪个 Subject 及哪一条可见历史边界。
3. 实际纳入了哪些消息、指令、角色契约、工具结果和跨 Subject 材料。
4. 这些材料以什么顺序、何种必要转换进入模型输入。
5. 是否发生裁剪、摘要替代或其他输入变换。
6. 当前记录是否与调用发生时的输入一致。

内容摘要用于发现材料变化，不等于必须永久保存所有敏感正文。对于不能长期保存的供应商请求或敏感载荷，应保留最小必要来源、版本、摘要和受控访问记录；具体保留期限与隐私策略另行设计。

## 7. 最小提交边界汇总

| 操作 | 必须作为一致结果提交的内容 |
|---|---|
| 接受用户消息 | Message + Queued Execution + 同 Subject 执行占用 |
| Worker 开始处理 | Execution 状态取得成功 + 有效执行权 |
| 发起模型调用 | 不可变 Context Manifest + Model Execution 记录 |
| 发起工具调用 | Tool Invocation 预执行记录 + 授权校验结果 |
| 工具调用结束 | Tool Invocation 结果/失败状态及必要副作用核验信息 |
| 最终回复成功 | 唯一 Team Message + Execution Completed + FinalTeamMessageId |
| GoalChat 终止 | GoalChat 终态 + WriteEpoch 递增 |
| 异步写入 | Active 状态 + WriteEpoch 匹配 + Execution / Worker 权限条件同时成立 |

表中“一致结果”表示领域上不可出现部分成功；具体实现可以使用单库事务、条件写入或其他能证明等效原子性的方案。若跨系统外部副作用无法原子提交，必须采用工具自身幂等与结果核验策略，不得假装存在分布式原子事务。

## 8. 安全与隐私边界

- Context Manifest 只记录模型实际上下文的来源与组成，不扩大 Subject 可见范围。
- OwnerScope、Subject 可见性和 Context Manifest 均不能代替资源授权或工具授权。
- 不应为了可追溯而无差别永久复制所有消息正文、工具载荷、密钥或个人敏感数据。
- 供应商密钥、访问令牌和内部凭据不得进入 Manifest。
- Manifest 的查看权限、敏感内容保留期限、删除/脱敏策略和审计访问策略留待专门隐私与授权设计。
- 任何无法保存原始载荷的情况，都应明确区分“可验证来源与版本”与“可完整重放原始调用”；不得声称仅凭摘要即可完整重放。

## 9. 与既有契约的协调

本契约不改变以下既有决定：

1. 每条用户消息对应一个 Execution，消息与 Execution 原子建立。
2. Execution 固定源消息、SourceSubjectId 和接受时的可见历史边界。
3. 同一 Subject 同时最多一个未完成 Execution；Failed 的恢复窗口受后续消息约束。
4. 每个实际模型调用拥有自己的不可变 Context Manifest。
5. 内部分析、工具原始结果和 Manifest 不默认成为 MainConversation Message。
6. 最终 Team Message 归属源 Subject；Execution Completed 与最终回复提交一致。
7. GoalChat 终态后，迟到 Worker 不得追加讨论消息。
8. CUT 仍由既有 AI-PM / Cognition 权威流程负责。

本契约新增的技术约束只有三组：

- Execution、Model Execution 和 Tool Invocation 的最小持久化与恢复要求；
- 使用 GoalChat WriteEpoch 和提交边界校验实现终态写入 fencing；
- Context Manifest 对实际输入材料、来源、顺序和变换的可验证记录。

## 10. 明确留待后续设计的内容

以下内容不阻止本契约成立，不在本阶段扩展：

1. 数据库表、索引、事务隔离级别、具体 CAS / 锁语法。
2. Worker lease、心跳、超时和故障检测算法。
3. 队列、Outbox / Inbox 或调度产品选型。
4. Model Execution 与 Tool Invocation 的完整 API / DTO。
5. Manifest 的最终 JSON schema、序列化格式、Token 预算算法。
6. 模型供应商原始请求/响应的保留策略及可重放级别。
7. 工具副作用补偿、人工核验 UI 和复杂 Saga。
8. Manifest / Execution 的详细权限、审计、脱敏和保留期限。
9. 流式输出的临时 UI 状态，以及何时将最终结果提交为正式 Message。

这些问题应在本契约通过审查后，按实际实现需要逐项设计；不得为了预先解决所有工程问题而扩张核心模型。

## 11. 设计结论

Goal-chat V0.1 采用以下最小技术契约：

- Execution 是一轮用户输入处理的持久化权威记录。
- 用户 Message、Queued Execution 和同 Subject 执行占用具有原子接受语义。
- Worker 唤醒只是提示，持久化状态才是事实。
- Worker 必须通过条件状态转换取得执行权；恢复不得改变源消息或上下文边界。
- Model Execution 与 Tool Invocation 作为 Execution 内部的可追溯执行记录，不成为新的核心对话实体。
- GoalChat 终态通过单调 WriteEpoch 和最终提交边界校验阻止迟到写入。
- 每次实际模型调用先创建不可变 Context Manifest，准确记录实际输入材料、来源、顺序和必要变换。
- Manifest 使用权威引用和必要的不可变版本/摘要，不复制整套知识或消息历史，也不授予访问权限。
- 不引入事件溯源、通用工作流引擎或额外 Conversation。

本契约将“可恢复执行、终态不可越权、模型上下文可追溯”定义为必须满足的行为，而把数据库、队列、Worker 和供应商实现留给后续工程设计。

本文仍为 PROPOSED 技术契约；审查通过不等于实现授权。
