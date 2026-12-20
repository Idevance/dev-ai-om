# HCI-01 Goal-chat 消息追加与 Subject 可见性契约 V0.1

- 日期：2026-12-20
- 状态：**PROPOSED — DOMAIN BEHAVIOR CONTRACT**
- 依赖：《HCI-01 Goal-chat 独立领域模型 V0.1》
- 范围：定义消息追加、Subject 派生历史可见性、Current Subject 切换及异步执行上下文的一致性行为。
- 非目标：数据库 schema、API 路由、具体事务/锁实现、队列产品、LLM Provider 和部署设计。

## 1. 目标与基本原则

本契约保证：

1. 每条原始消息只保存一份，且产生时的 Subject 归属不可变。
2. 任意 Subject 的可见历史可以由其自身消息和完整派生链唯一计算。
3. Fork 边界稳定、可验证，不依赖时间戳或随机 ID 推断消息先后。
4. 消息写入、Subject 派生和 Current Subject 切换具有明确的一致性边界。
5. 异步模型回复、工具调用及执行恢复始终绑定触发它们的消息和 Subject。
6. UI、消息读取、模型上下文和工具执行使用同一套服务端可见性规则。

本契约定义领域行为，不规定具体技术实现。

## 2. 消息追加契约

### 2.1 追加的权威来源

- 只有 GoalChat 的服务端领域操作可以向 MainConversation 追加权威 Message。
- 用户提交消息时，服务端确定其 GoalChat、MainConversation 和 Subject 归属。
- 客户端展示的 Current Subject 只是交互状态；不能单独作为服务端授权或归属依据。
- 每条消息追加时必须绑定一个明确的 SubjectId。
- SubjectId 一经写入不可因后续切换、重命名、Inactive 或派生关系变化而改写。

### 2.2 追加的原子结果

一次成功追加必须作为一个完整操作产生以下结果：

1. 校验 GoalChat 仍为 Active。
2. 校验 Subject 属于该 GoalChat 且为 Active。
3. 校验提交所依据的 Current Subject 仍然有效。
4. 分配 MainConversation 内唯一、严格递增的 Sequence。
5. 创建唯一 Message 身份并持久化消息内容及 SubjectId。
6. 若这是需要 LLM 处理的用户消息，建立与该消息绑定的执行请求。

不得出现“消息已保存，但没有 Subject 归属”或“执行请求已创建，但源消息不存在”的部分成功状态。

### 2.3 防止切换竞态

客户端提交用户消息时，应携带其当时选中的 Subject 身份（必要时携带当前选择版本）。服务端在追加的线性化点验证该 Subject 仍是有效的 Current Subject：

- 仍匹配：按该 Subject 追加。
- 已被切换：拒绝本次追加并返回可恢复的冲突；客户端刷新当前 Subject 后由用户重新提交。
- 不得静默把用户原本发往 Subject A 的消息写入 Subject B。

如果用户主动在提交时明确选择另一个 Subject，该选择必须作为明确的交互动作处理，而不是从过期 UI 状态推断。

### 2.4 幂等与失败

- 同一次用户提交的网络重试不得产生重复 Message 或重复执行请求。
- 同一幂等身份与相同内容重复提交，应返回原成功结果。
- 同一幂等身份却携带不同内容，必须拒绝。
- 若追加失败，不能留下可见的半条消息或孤立执行请求。
- 具体幂等键格式和保留期限留待接口设计。

## 3. MainConversation 消息顺序

### 3.1 Sequence 语义

- Sequence 在单个 MainConversation 内严格递增且不重复。
- Sequence 表示服务端接受并提交消息追加的权威顺序。
- MessageId 用于身份识别，不承担排序职责。
- CreatedAt 用于时间展示和审计，不承担严格因果排序职责。
- 一旦提交，Sequence 不得重排或复用。

### 3.2 追加顺序与对话因果

Sequence 确定唯一的存储追加顺序，但不单独表达所有交互因果关系。

例如，用户消息触发模型执行，模型稍后才生成回复。回复的 Sequence 反映回复实际追加的时间；它还必须通过执行关联指向触发它的用户消息。不能仅凭 Sequence 推断回复属于哪一轮交互。

因此，模型回复、工具调用及工具结果必须保留其源消息 / 执行关联。具体 Execution ID 结构属于后续执行模型，但因果关系是本契约的强制要求。

## 4. Subject 可见历史的确定性规则

### 4.1 定义

令：

- V(S) 表示 Subject S 的可见消息集合；
- Own(S) 表示 SubjectId = S 的全部原始消息；
- P(S) 表示 S 的 Parent Subject；
- F(S) 表示 S 的 ForkMessage；
- Seq(M) 表示消息 M 的 MainConversation Sequence。

根 Subject：

V(S) = Own(S)

派生 Subject：

V(S) = Own(S) ∪ {M ∈ V(P(S)) | Seq(M) ≤ Seq(F(S))}

该规则递归应用于完整 Parent lineage。

### 4.2 规则解释

1. Subject 可以看到自己产生的全部消息。
2. Subject 可以看到父 Subject 在 ForkMessage（含）之前可见的历史。
3. 父 Subject 在 ForkMessage 之后产生的消息不进入子 Subject 的可见历史。
4. 祖先历史必须沿每一层 Parent / Fork 边界递归截断。
5. 派生后的消息不会自动传播到父 Subject、兄弟 Subject 或其他后代。
6. 同一条消息可能对多个后代 Subject 可见，但其原始记录始终只有一份，SubjectId 始终指向实际产生它的 Subject。
7. 合并、复制或重新归属消息不属于本契约；不能通过改写 SubjectId 来模拟跨 Subject 采用。

### 4.3 示例

假设：

- A 是根 Subject，产生 M1、M2、M3、M4；
- B 的 Parent=A，Fork=M2；B 后续产生 M5、M6；
- C 的 Parent=B，Fork=M5；C 后续产生 M7。

则：

- V(A) = {M1, M2, M3, M4}
- V(B) = {M1, M2, M5, M6}
- V(C) = {M1, M2, M5, M7}

B 不会看到 A 在 M2 之后的 M3、M4；C 不会看到 B 在 M5 之后的 M6。

### 4.4 Fork 创建校验

创建派生 Subject 时：

1. Parent 必须属于同一个 GoalChat。
2. ForkMessage 必须属于同一个 MainConversation。
3. ForkMessage 必须在创建操作的线性化点处属于 V(Parent)。
4. ForkMessage 必须已成功提交并具有确定 Sequence。
5. Parent 与 ForkMessage 必须同时存在；不允许只有 Parent 或只有 Fork。
6. 新 Subject 的 Parent lineage 不得形成循环。
7. 新 Subject 创建后，其 ForkMessageId 和 ParentSubjectId 不得被静默改写。

若用户希望从 Parent 的更早历史派生，必须明确选择该历史中的消息；系统不能自行用“最新消息”替代用户指定的节点。

## 5. 所有读取路径必须共享同一可见性规则

下列功能必须调用同一权威可见性语义：

- Subject 消息列表与分页；
- LLM 输入历史构建；
- 回复执行恢复；
- 工具调用所需的讨论上下文；
- 对话摘要和上下文压缩；
- 任何导出或向用户展示 Subject 历史的功能。

禁止：
- 仅在前端隐藏不可见消息；
- 某些 API 按 Subject 过滤、另一些 API 读取整个 MainConversation；
- LLM Worker 绕过 Subject lineage 直接读取整条 MainConversation；
- 通过消息 metadata 中的非权威标记代替服务端归属和 lineage 校验。

分页必须在确定的可见消息集合上进行，并使用稳定的 Sequence 游标。不能先对整条 MainConversation 分页，再在客户端过滤；否则可能造成缺页、重复或泄漏。

## 6. Current Subject 切换契约

### 6.1 切换行为

- Current Subject 是 GoalChat 当前交互焦点。
- 切换操作必须验证目标 Subject 属于同一 GoalChat 且 Status=Active。
- 切换成功后，后续新用户消息归属于新的 Current Subject。
- 切换不修改任何既有 Message 的 SubjectId、Sequence 或内容。
- 切换不自动改变旧 Subject 的 Active / Inactive 状态。
- 切换不自动把旧 Subject 的讨论历史复制到新 Subject。

### 6.2 切换与并发追加

Subject 切换和消息追加必须有明确的服务端线性化顺序：

- 若追加先于切换提交，消息属于切换前的 Subject。
- 若切换先于追加提交，追加必须属于切换后的 Subject。
- 若客户端提交所依据的 Subject 与服务端当前值不一致，按第 2.3 节拒绝，不得猜测用户意图。

这保证快速切换、多个浏览器标签或网络延迟不会使消息进入错误 Subject。

## 7. 异步模型回复与工具执行上下文固定

### 7.1 触发绑定

每个用户消息触发的模型执行必须固定以下上下文身份：

- GoalChatId；
- MainConversationId；
- SourceUserMessageId；
- SourceSubjectId；
- 该 Subject 在执行开始时解析出的可见历史边界；
- 执行所使用的上下文构建版本 / Manifest 身份（具体结构后续定义）。

Worker 不得在执行时重新读取“最新 Current Subject”来替换 SourceSubjectId。

### 7.2 回复归属

- 模型回复归属于触发它的 SourceSubjectId。
- 工具调用、工具结果和执行产生的系统消息在执行上下文中关联同一 SourceSubjectId，除非它们是明确发起的独立用户交互。
- 上述“归属”表示执行来源和上下文关联，不表示这些内部记录必须作为 MainConversation Message 追加；工具调用请求、原始工具结果和内部系统记录默认保存在执行材料/审计边界内。只有 Team Lead 组织的最终团队回复，或明确设计为用户可见的讨论消息，才追加到 MainConversation。
- 用户切换到其他 Subject，不会把已经开始的回复改写到新 Subject。
- 原 Subject 变为 Inactive 或不再是 Current Subject，也不会自动改变已接受执行的来源身份。
- 若 GoalChat 已 Completed / Cancelled，则未开始的执行不得继续产生新的讨论消息；正在执行的工作如何停止或收敛由生命周期执行规则另行定义，但不得在终态后写入新的讨论消息。

### 7.3 历史快照

执行开始时必须确定其可见历史边界，确保重试或恢复不会因为之后的消息追加、Subject 切换或 lineage 变化而意外获得额外上下文。

后续消息不应自动进入已开始执行的上下文。若确实需要补充上下文，应作为明确的新执行输入，并保留其来源与授权。

具体可采用不可变 Context Manifest、消息 Sequence 上界或等价机制；本契约不指定实现形式。

### 7.4 同一 Subject 的执行顺序

V0.1 推荐采用简单规则：

- 同一 Subject 同一时刻最多有一个正在生成回复的交互执行。
- 在该 Subject 的回复完成、失败或被明确取消前，不接受该 Subject 的第二条用户消息；交互界面应明确显示正在处理，避免用户误以为消息已提交。
- 用户可以切换到另一个 Active Subject，并在该 Subject 发起新的讨论；不同 Subject 的执行可以并行，因为它们拥有独立上下文。
- 每个执行仍绑定自己的 SourceSubjectId 和历史快照。
- 不得让同一 Subject 的两个回复并发完成后以不确定顺序写入，造成用户无法理解的交错。

这是 V1 的刻意简化：优先保证讨论顺序和上下文可理解性，不引入同一 Subject 的排队消息、并发回复或复杂的因果合并。若未来确实需要同一 Subject 内边生成边继续输入，再单独设计排队、打断和上下文边界。

## 8. 失败、重试和恢复

1. 执行失败不删除已提交的用户消息。
2. 重试必须沿用同一源用户消息身份和 Subject 归属；不能因 Current Subject 已变化而重绑定。
3. 重试的上下文必须遵守原执行的固定快照；若要使用新上下文，应创建新的执行请求并明确记录其来源。
4. 工具执行结果写回前必须验证执行仍有效且 GoalChat 允许写入。
5. 对于无法确定是否已成功写入的网络超时，使用幂等机制避免重复消息。
6. 已终止 GoalChat 的历史可读，但不得通过恢复旧 Worker 在终态后追加讨论消息。

## 9. 安全与信息隔离

- Subject 可见性是服务端强制执行的领域边界，不是 UI 展示偏好。
- Subject A 的私有后续消息不得通过列表、搜索、摘要、模型上下文、工具结果或缓存间接泄漏到 Subject B。
- 跨 Subject 引用属于独立的显式引用/采用机制；引用不能改变原消息归属，也不能绕过访问权限。
- 日志、追踪和诊断信息不得将不可见消息正文暴露给无权读取该 Subject 的执行或用户。
- Product / Project Work Scope 的授权检查独立于 Subject 可见性；通过 Subject lineage 不意味着获得被引用 Project 资源的权限。

## 10. 领域不变量

1. 每条 Message 恰好属于一个 MainConversation 和一个产生时 Subject。
2. MainConversation Sequence 唯一、严格递增且不可重用。
3. Message 的身份、Sequence 和 SubjectId 追加后不可变。
4. ForkMessageId 必须指向 Parent 在创建时可见历史中的已提交消息。
5. 每个派生 Subject 的 ParentSubjectId 与 ForkMessageId 同时存在。
6. Subject lineage 无环。
7. Subject 可见历史严格遵循递归 Fork 截断规则。
8. 所有读取、模型执行和工具执行路径使用相同的服务端可见性规则。
9. 每个异步执行绑定唯一源用户消息及其 Subject。
10. 执行恢复不能改变原执行的 Subject 身份或上下文快照。
11. Current Subject 切换与消息追加有明确的线性化顺序。
12. GoalChat 终止后不得追加新的讨论消息。

## 11. 仍需后续设计的事项

本契约有意不决定：

- Sequence 的具体生成技术；
- 幂等键和执行身份的具体格式；
- Context Manifest 的完整字段和存储方式；
- 工具执行的沙箱、权限和资源生命周期；
- 取消正在执行的模型/工具调用时的精确协议；
- Subject 跨域引用与 Explicit Adoption 的完整交互；
- 消息附件、多模态内容及其可见性；
- 数据库事务、隔离级别、锁和重试策略。

这些实现方案必须满足本契约，不得改变本契约的领域语义。

## 12. 设计结论

V0.1 采用以下简单而严格的规则：

- 消息追加时固定 SubjectId 和 Sequence；
- Fork 使用精确的已提交 Message 作为边界；
- Subject 可见历史由 Parent / Fork lineage 递归计算；
- 所有读取与模型上下文共享同一服务端可见性规则；
- Current Subject 切换和消息追加必须有确定的先后关系；
- 异步回复和工具执行绑定源用户消息、Subject 与执行快照；
- V1 同一 Subject 串行执行，不同 Subject 可以并行；
- 失败重试不改变原消息或执行的上下文身份。

本契约完成后，下一阶段再设计独立的交互执行模型：如何将用户消息转换为团队协作、模型执行、工具调用和最终团队回复，同时保留 Context Manifest、Execution Group / Execution Graph 等仍有效的执行原则。

本文是领域行为契约，不是数据库/API 规格，也不是实施授权。
