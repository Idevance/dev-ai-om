# RoomKit 认知服务集成契约——候选稿 V0.3

- 设计 ID：ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.3
- 状态：草稿/已修订设计候选稿——需要独立增量评审；尚未批准实现
- 父级 Task：DEV-TASK-068
- 取代：仅供未来评审时取代候选稿 V0.2；V0.2 保持不变
- 编制日期：2026-12-18
- 具有约束力的架构：IV-COG-REWRITE-001
- 协调决策：IV-COG-REWRITE-002
- CUT 协议：IVP-AI-PM-COGNITION-CUT-001 v1.0（Proposed；线路级细节 TBD）
- 实现目标：Idevance/congition
- 源码基线：congition/main@ade66d5584856921bcddedcc451f46615bea211a
- 修订输入：DEV-REVIEW-068-V0.2-IND（REVISE）以及 Owner 已确认的多实例/每目录单 Writer/仅服务可修改工作树约束

> V0.3 是仅限文档的设计提案。不批准 API、传输、线路格式、数据库、journal 实现、进程监督器、运行时部署或源码实现。不冻结 CUT Protocol V1。下述具体机制是后续设计和评审的规范性要求，不构成实现授权。

## 1. 执行摘要

集成仍由服务所有：每个认知服务拥有自己的 Worker、领域决策、持久请求/操作恢复和 Git 适配器。cognition-fs 仍是有界 Workspace 文件操作组件。

V0.3 纳入 V0.2 独立评审以及 Owner 已确认的运行约束：

1. 认知服务可以运行多个服务实例，通过持久化、由 DB 支撑的 Task 和 Writer 调度状态协调。
2. **每个规范目录/Workspace 最多只能有一个活动 Writer 进程。** 可以存在多个服务实例，但它们绝不能并发修改同一目录。DB 决定 FIFO 顺序和当前唯一通道所有者。
3. 只有 Cognition 服务进程可以修改规范工作树。禁止人工/编辑器/无关程序修改。
4. 同一 Writer 通道中，必须先恢复最早的未完成 Task，才能执行后续请求。只要前一个 Writer 进程仍可能执行副作用，新进程就不能接管。
5. 对已接受内容进行业务更正时，应创建新的 CUT 写入期望的值；不得原地丢弃/回滚旧 CUT。
6. 每项预期 Git 暂存变更都必须与持久操作 journal 和清单完全匹配；证据缺失或不匹配时必须 fail-closed。

DB 仅用于运行协调/恢复。Markdown + Git 仍是认知内容/历史的唯一规范权威。KB、PC 和 ProjC 仍是独立权威和独立仓库。

关键所有权规则是**目录级进程排他性**，而不是 Cognition 服务全局单进程。KB 和 PC 各有一个服务级通道；ProjC 每个 Project 目录有一个通道。不同 ProjC Project 目录可由不同 Writer 进程并发变更，而 Git 操作仍在 ProjC 仓库级串行执行。

## 2. 基线与范围

源码基线仍是已合并的 RoomKit 文件系统 V1 实现：`congition/main@ade66d5584856921bcddedcc451f46615bea211a`。本次修订重新读取了当前 `congition/main` 仓库规则和精确 cognition-fs 源码。

已核实的相关源码事实：
- `Workspace` 拥有进程内变更锁和审计上下文槽。
- `MutationPermit` 仅在签发它的特定 Workspace 实例内串行化变更。
- `Workspace::open` 创建进程唯一的 Workspace 实例身份；另一个进程打开同一根目录，不会共享第一个进程的内存锁或审计上下文。
- `MutationAuditEvent` 是返回给可信调用方的不可变结果证据，但不是持久记录、全局有序记录或恢复凭据。
- 审计上下文可以缺失；当前文件系统组件有意允许没有上下文的变更事件。因此服务适配器必须在分发前强制绑定操作信封。
- Revision token 是进程/会话范围的，不得作为重启稳定的恢复证据重复使用。

本候选稿不要求修改 cognition-fs。它规定安全使用该组件所需的服务侧契约。如果后续实现证明当前文件系统 API 无法满足某项要求，则应成为单独授权的设计/API Task；不得在本契约中静默打补丁。

运行模型明确要求：任何时候都不能有两个服务进程同时为同一个规范目录打开可写 Writer。DB 调度是逻辑仲裁机制；进程生命周期/OS 级所有权是物理单 Writer 强制机制。仅有 DB lease 过期并不能证明旧进程已经停止。

## 3. 固定拓扑与所有权

| 领域 | 规范目录/Workspace | 跨服务实例的 Writer 调度 | Git 协调 |
|---|---|---|---|
| KB | 一个稳定的服务 Workspace | 一个服务级 FIFO 通道；该目录最多一个活动 Writer 进程 | 一个 KB 仓库 Git 通道 |
| PC | 一个稳定的服务 Workspace | 一个服务级 FIFO 通道；该目录最多一个活动 Writer 进程 | 一个 PC 仓库 Git 通道 |
| ProjC | 一个仓库/worktree 内每个 Project 一个稳定 Workspace 目录 | 每个 Project 一个 FIFO 通道；每个 Project 目录最多一个活动 Writer 进程；不同 Project 目录可并发运行 | 一个 ProjC 仓库级 Git 通道 |

Workspace 是文件操作和授权上下文，不是 Git Worktree。ProjC 不会为每个 Project 创建 Git 仓库、分支或 worktree。

**目录级单进程规则：**
- 服务调度器记录哪个进程实例拥有通道及其 generation。
- 进程只有在它是该精确目录唯一活动 Writer 进程时，才可以变更目录。
- 同一目录不得由另一个服务实例并发打开并执行写操作。
- 不同 ProjC Project 目录是独立 Writer 通道，可以并发变更。
- 读取可以按照中央架构允许的方式观察工作树状态；不引入快照读取保证。
- 如果所有权不确定，该目录必须保持不可写，不得接受新写入。

所有权：
- cognition-fs：有界文件操作、路径/revision 校验、每个 Workspace 实例内的变更互斥，以及返回的变更证据。
- 服务适配器：认证/授权、可信目录推导、不可变操作信封和有界 LLM 工具。
- 服务 Worker 进程：一个由通道拥有的请求、领域决策、journal 协调、清单、恢复和终态结果。
- DB 协调：持久入队顺序、通道所有者/generation/进程身份、恢复状态和运行证据引用。
- 服务 Git 适配器：隔离暂存、diff 校验、commit/ref 验证和定时 push。
- AI-PM：CUT 创建/确认/分发和 Task 生命周期。

不引入共享 Worker 状态机或跨服务事务。

## 4. 可信上下文与操作信封

服务从可信服务端上下文推导服务身份、Project 范围、仓库根目录、规范目录/Workspace 根目录、CUT ID、服务生成的请求 ID、服务实例 ID、操作系统进程身份和 Writer generation。LLM 输入不能选择根目录、仓库、服务或 Project。ProjC Project ID 必须明确提供并经过授权。

每次变更都封装在服务所有的不可变操作信封中：
- `service_request_id`、`cut_id`、`workspace_id`、可选的 `project_id`、`writer_id`；
- `service_instance_id`、进程身份和单调递增的 Writer generation；
- 唯一 `operation_id` 和每个请求内严格递增的 `operation_seq`；
- 操作类型和规范化的 Workspace 相对源/目标路径；
- 预期前置条件和预期后置条件，涉及字节内容的操作还包括内容摘要；
- 入队序列和通道身份。

每次变更都必须具有完整且经过验证的信封。适配器必须在暴露或调用变更工具前拒绝缺失的 CUT/request/Writer/instance/generation 上下文。不得依赖 cognition-fs 可选审计上下文作为授权机制。

不透明 cognition-fs Revision 仍仅是乐观并发令牌。不得将其序列化为持久恢复凭据，也不得假定它在进程重启后仍然有效。

## 5. 持久化 Mutation Journal 与崩溃恢复

### 5.1 写前协议

对于每项操作，拥有该通道的 Writer 进程：
1. 在持久通道所有权下分配下一个 `operation_seq` 和唯一 `operation_id`。
2. 追加包含完整信封和前置条件的不可变 `OperationIntent`。
3. 在调用 cognition-fs 前，将 intent flush 到 journal 的实际持久化边界。
4. 在该通道唯一活动 Writer 进程中执行恰好一个文件系统操作。
5. 捕获返回的 MutationAuditEvent，并独立观察结果字节/路径状态。
6. 追加包含返回事件字段、内容摘要、路径证据和结果的 `OperationCompleted`；并持久 flush。
7. 只有之后才能开始该 CUT 的下一项操作。

Journal 存储在规范内容目录之外，并从 Git staging 中排除。它是运行恢复元数据，不是第二个内容权威。KB 必须能够在不要求 PostgreSQL 的情况下满足此契约。具体 journal 后端尚未选择。

如果无法确认 intent 已持久化，不得开始文件系统变更。如果无法持久化完成记录，则通道必须保持占用，并根据观察到的状态协调恢复该 intent。

### 5.2 进程崩溃与重启恢复

重启时，调度器读取 DB 持久化 Task/通道状态，并在接纳后续请求前，选择该通道最早的未完成请求。恢复按序重放 journal 记录：
- 精确前置条件成立且后置条件不存在：操作未生效；仅当该操作专属幂等谓词允许时才重试；
- 精确后置条件成立：根据观察到的字节和路径证据记录恢复完成；
- 两者都不成立或有歧义：保留工作树并设置 `recovery_blocked`；不得猜测、覆盖、reset 或释放通道。

必须使用操作专属谓词：
- create：目标不存在表示未执行；目标摘要等于预期摘要表示已执行；其他目标状态均有歧义；
- replace/edit：当前摘要等于前像表示未执行；当前摘要等于预期后像表示已执行；否则有歧义；
- delete：目标存在且有记录的前像证据表示未执行；仅当 journal 证明精确目标和父路径范围时，目标不存在才表示已执行；意外替换/类型变化均有歧义；
- move：源/目标路径对必须与精确前态/后态之一匹配；两者同时存在、两者都不存在或目标内容冲突均有歧义。

Journal 必须检测撕裂/无效记录。仅当已验证的先前记录完整，并且有证据证明最后一个已验证 intent 之后不可能发生副作用时，才可以忽略撕裂的尾部。否则通道进入 `recovery_blocked`。

### 5.3 持久协调与 Outbox

DB 协调记录包含请求身份/载荷摘要/入队序列、通道身份、所有者实例/进程身份、generation、租约/心跳状态、恢复状态、操作/journal 引用、manifest 和 Git 证据引用、终态及 outbox 投递状态。入队顺序必须持久化，绝不能从时间戳推断。

如果 accepted 终态已持久化但回调未投递，恢复流程使用相同服务请求身份重建/重试 outbox；不得创建第二个 commit，也不得撤销接受结果。intent 持久化前协调存储不可用时，禁止新变更。恢复期间发生故障时，通道保持阻塞。

### 5.4 顺序保证

操作序列在副作用发生前分配并持久化。每个目录只有一个活动 Writer 进程，因此该目录内操作具有严格全序。墙上时钟时间戳仅用于诊断。不同 operation ID 使用重复序列号，或相同 ID 使用不同信封，均属于完整性错误。

## 6. Writer 所有权与队列调度

### 6.1 每个目录一个进程

DB 决定多个 Cognition 服务实例之间的 FIFO 顺序和当前逻辑通道所有者。物理不变量更强且必须满足：**任何时刻，一个规范目录最多只能有一个进程拥有写权限。**

通道所有者记录包含服务、精确目录/Workspace、请求/CUT、服务实例 ID、进程身份、generation、租约/心跳状态和恢复状态。协调机制必须原子获取通道。获胜进程打开/使用可写 Workspace；失败实例等待，不得为该目录打开竞争性 Writer。

只有当每个通道对应不同目录且每个目录都有独占 Writer 进程时，一个服务实例才可以拥有多个不同的 ProjC Project 通道。不得有两个进程变更同一个 Project 目录。

### 6.2 租约过期不等于进程终止

心跳超时或租约过期会将通道转入 `recovery_pending`；它不会允许第二个 Writer 进程开始写入。必须确认前一个进程无法再执行副作用，才能激活替代进程。

接管不变量：

> 只有在已知前一个 Writer 进程已经终止，或已被可靠地阻止执行任何后续文件系统、Git 或终态操作后，新 Writer 进程才可以开始。

如果旧进程仍可恢复运行并访问目录，那么 DB compare-and-swap、行锁、TTL 或 generation 递增本身都无法证明此不变量。因此设计要求进程生命周期/主机级排他机制，或等效的资源强制所有权。此处有意不选择具体机制。如果无法证明终止/fencing，则保持目录通道阻塞；不得启动另一个 Writer 进程。

这不是要求两个 Writer 进程竞争后依赖应用层 generation 检查。这是禁止同一目录存在并发 Writer 进程。Generation 是额外的陈旧所有者身份和审计保护，不是物理排他性的替代品。

### 6.3 Writer 生命周期与 FIFO

Writer 从以下阶段之前开始拥有通道，并持续持有：
- 领域决策和所有文件操作；
- Manifest 最终确定；
- 如果接受，则执行 Git staging/commit/ref 验证；
- 持久化终态和证据；
- 持久化 callback/outbox。

LLM 完成编辑或文件操作完成时，不会释放通道。只有请求已持久化为终态，且不存在变更/commit 歧义时，同一通道的后续请求才能继续。

KB 和 PC 各有一个服务级 FIFO 通道。ProjC 每个 Project 目录有一个 FIFO 通道；调度器可以从每个空闲 Project 通道分发最早的符合条件请求，同时保留该 Project 内 FIFO。某个 Project 阻塞不会阻塞无关 Project 目录。

### 6.4 cognition-fs Workspace 与审计上下文范围

在源码基线 `ade66d5584856921bcddedcc451f46615bea211a` 中，变更锁和审计上下文槽属于进程内 `Workspace` 实例。Permits 绑定到该实例；在另一个进程中打开相同规范根目录会创建独立锁/上下文。因此 cognition-fs 本身不协调两个服务实例对同一目录的访问。

服务契约必须确保只有通道所有者进程可以为该目录创建/使用可写 Workspace。在该进程内，变更调用和 `set_audit_context` / `clear_audit_context` 必须使用同一个 Workspace mutation permit 并串行化。适配器必须始终附加经过验证的 CUT/Writer 上下文，并拒绝没有上下文的变更结果。本文档不授权修改 cognition-fs 源码。

## 7. ProjC 私有 Index 的 Git 隔离

### 7.1 必需不变量

ProjC 共享一个仓库和工作树，而 Project 目录拥有独立 Writer 进程。仓库 Git 命令会串行化，但不同 Project 目录可以继续并发变更。仅有仓库锁并不能隔离暂存快照。

CUT Commit 必须仅包含其清单和已授权 Project 目录所属的已验证变更。不得包含其他 Project 的变更、预先暂存内容、journal 文件或无关路径。

### 7.2 私有 Index 算法

持有仓库级 Git 锁时：
1. 重新验证 Project 通道的所有者进程/请求/generation 仍然有效，且所有 journal 操作均已完成。
2. 读取当前服务分支 HEAD。
3. 在规范内容树之外创建唯一的私有 `GIT_INDEX_FILE`，并从该精确 HEAD tree 初始化。
4. 仅暂存已授权 Project 目录下的显式规范化清单路径；绝不使用共享 index 暂存或 `git add -A`。
5. 验证私有 index tree diff 的路径集合与清单完全一致，并符合预期操作结果。
6. 对每个 create/replace，要求暂存 Git blob 摘要等于持久 journal 完成摘要。对于 delete，要求精确路径缺失。对于 move，要求源路径缺失且目标 blob 摘要相等。
7. 摘要缺失、暂存路径无法解释、路径前缀违规、不匹配，或无法确定必需 blob，均属于硬性完整性失败。不得 commit；必须协调恢复或设置 `recovery_blocked`。
8. 创建 commit 元数据，绑定服务请求 ID、CUT ID 和 manifest 摘要。
9. 仅在相对于预期 parent 执行 compare-and-swap 后推进分支 ref；绝不强制更新。
10. 验证结果 HEAD、parent、tree、commit 和路径证据；在 accepted 终态前持久记录这些证据。

私有 index 隔离暂存状态；它不是工作树快照，也不会自行阻止并发文件变更。目录级 Writer 所有权，加上 journal→工作树→index 的精确摘要比较，共同提供所需证明。

### 7.3 并发 Project 写入

Project A 和 Project B 可以并发修改不同目录。A 的私有 index 仅暂存 A 的清单路径，并必须验证其精确摘要。B 的变更仍不会暂存到 A 的 index 中。之后 B 在仓库 Git 锁下，根据当时最新 HEAD 构建自己的私有 index。

如果 staging 或摘要验证期间任何路径发生变化，操作必须 fail-closed。不得扩大清单或接纳无法解释的变更。

### 7.4 KB 和 PC

KB 和 PC 也使用隔离暂存和精确的 journal-to-index 验证。两者各自拥有独立仓库、工作树、index、凭证和 Git 锁。

## 8. Manifest、Commit 与终态协议

规范 manifest 从持久 journal 完成记录派生。它包含请求/CUT/服务/Workspace/Project/Writer/进程/generation 身份、入队和操作序列、有序操作 ID、规范化路径和 move 映射、精确前/后置条件证据、内容摘要及操作结果。

Commit 前，Git 适配器必须证明以下内容一致：
1. Journal 操作完成记录；
2. 观察到的工作树路径和字节；
3. 私有 index 暂存 tree/blob 内容。

对于承载内容的操作，不允许使用“如果可用则检查摘要”的可选策略。证据缺失或不匹配时阻止 commit。

Accepted 转换：
1. 所有操作均已完成并写入 journal；
2. Manifest 已最终确定并持久化；
3. 私有 index tree 已精确验证；
4. Commit 和 ref 推进已验证；
5. Commit 证据已持久化；
6. 终态 `accepted` 已持久化；
7. 使用相同请求身份尝试/重试 callback/outbox 投递。

回调失败不会撤销接受结果。超时绝不会创建第二个逻辑 commit。

**业务更正：** 已接受的 CUT 不可变。要恢复较早的值，应创建一个新 CUT 写入该值。例如：CUT-1 写入 A→B 并被接受；CUT-2 随后写入 B→A 并独立被接受。第一个 CUT 及其 commit 保持不变。

这里不改变 CUT Protocol V1 的结果词汇。尚未接受且没有产生规范变更的 CUT，可以遵循现有领域结果。如果中断/失败的 CUT 已部分修改工作树，必须先协调其 journal 记录的影响。不得将业务 `discarded` 当作已接受内容的撤销操作。任何必要补偿变更都必须是在受控恢复上下文中写入 journal 的新前向操作；如果无法安全归因，则保持 `recovery_blocked`。

不得仅为释放通道而使用终态 `failed`。

## 9. 幂等性与有歧义的 Commit 恢复

服务请求 ID 对一次服务本地 CUT 消费不可变。相同 ID/相同载荷返回现有状态；相同 ID/不同载荷产生冲突。

Commit 恢复在分支可达历史中搜索精确服务请求 ID、CUT ID 和 manifest 摘要，然后验证 parent/tree/path 证据：
- 一个具有匹配证据的精确可达 commit：记录 commit 证据并继续终态持久化；
- 没有匹配 commit：仅在验证当前 HEAD 和精确 manifest 后重试；
- 存在冲突/多个匹配或 ref 状态有歧义：阻塞并等待裁决；
- 不要求通过搜索无界的 dangling/unreachable objects 作为必要恢复机制；
- 绝不盲目重复 commit、reset、force-push 或丢弃无关工作。

Outbox 恢复复用持久化终态 accepted 状态和相同请求身份；绝不重复内容 commit。

## 10. Push 行为

Push 独立于 CUT 接受。每个服务根据架构基线安排定时 Push（每分钟一次）。Push 失败会保留本地 commits，不会撤销已接受 CUT。远端分叉会停止盲目重试并暴露可诊断状态。Push 使用服务仓库锁，绝不 force-push、reset 或重写历史。

## 11. 领域权威与生命周期

- KB 根据 KB 规则独立整理或丢弃自己的领域内容；CUT 确认后不增加额外通用人工确认关口。
- PC 保留其受保护的人类决策/发布边界；CUT 不等于发布批准。
- ProjC 独立拥有 Project 范围的技术事实和诸如 `implements` 的关系。
- AI-PM 拥有 CUT 创建/确认/分发和 Task 生命周期，而不是服务的领域决策。
- 任何共享基础设施层都不能批准、发布、分类或在服务之间转移权威。

## 12. 替代方案与权衡

**A — 服务专属适配器和 Workers（推荐）。** 少量重复适配器，权威清晰，耦合最低。只有在批准后才共享中立值类型和一致性测试。

**B — 共享 cognition-runtime。** 可以减少重复，但会过早耦合，并有隐藏第四权威、通用 Worker 生命周期或不适合 ProjC 的队列语义风险。

**C — 仅共享 Git Coordinator 库。** 未来可以提取私有 index 机制，但必须先由 KB/PC/ProjC 独立验证同一契约，并且提取出的组件不得拥有请求生命周期或领域状态。

选项 A 仍是 V1 推荐方案。未来可考虑将 C 作为范围狭窄的技术提取；不推荐 B。

## 13. 错误与恢复状态

至少区分：
- 授权拒绝/可信范围无效；
- 通道已被占用/同目录 Writer 进程已活动；
- 所有者心跳/租约过期，但尚未证明前一进程已终止；
- 恢复待处理/恢复阻塞；
- generation 或进程身份过期；
- 协调存储不可用/journal 持久化失败/journal 撕裂；
- 仅有 intent 的操作/操作专属前置或后置条件有歧义；
- journal、工作树或暂存 blob 摘要缺失/不匹配；
- Manifest/路径前缀不匹配；
- 私有 index 暂存/验证失败；
- 分支 compare-and-swap 冲突/commit-ref 结果有歧义；
- 终态持久化失败；
- Outbox 投递待处理/Push 失败/远端分叉。

任何失败路径都不得启动第二个同目录 Writer，也不得在规范文件或 Git 状态仍有歧义时释放通道。

## 14. 开放决策（尚未冻结）

1. 认证机制和精确身份声明。
2. CUT reservation/submission/status/callback 路由、schema 和载荷限制。
3. Manifest 和载荷的规范序列化及摘要算法/版本。
4. 具体持久 journal 和协调后端；KB 不得要求 PostgreSQL。
5. 精确的跨实例通道协调和进程/主机 fencing 机制，包括共享文件系统或多主机拓扑。
6. Git 进程/库选择，以及目标平台支持的 private-index 行为。
7. Commit 元数据/trailer 语法和 commit 身份策略。
8. Callback/outbox 传输和重试策略。
9. 运行 journal 加密、访问控制、压缩和保留。
10. 确保只有 Cognition 服务进程可以修改规范工作树的 OS/服务账户强制机制。

这些选择仍然开放。本候选稿不选择 DB 产品/schema、主机编排、API/MCP、部署或 CUT 线路契约。

## 15. 必需的一致性与故障注入证据

获得实现授权前，单独的实现 Task 必须定义测试并证明：
1. 两个服务实例竞争同一个 KB/PC 通道时，只有一个进程打开可写 Workspace。
2. 两个实例竞争同一个 ProjC Project 通道时，只有一个进程修改该目录。
3. 两个不同 ProjC Project 目录可以并发变更；Git 操作仍在仓库级串行。
4. Writer 进程暂停或失去心跳时，第二个进程必须等到前者被证明终止/fenced 后才能启动。
5. 旧进程仍存活时 DB lease 过期，通道仍保持阻塞，不能将旧进程视为已安全替换。
6. 在所选运行时强制机制下，竞争进程不能独立打开同一目录的可写 Workspace。
7. intent flush 前协调 DB 故障会阻止变更；恢复期间故障会阻塞同一通道的后续请求。
8. 接受 CUT A→B 后，再通过更正 CUT B→A，两个 commits 都得到保留。
9. 部分未接受操作的恢复遵循精确 create/replace/delete/move 谓词。
10. 暂存 blob 摘要与 journal 完成摘要不一致时，拒绝 commit。
11. 过期进程/generation 不能变更、完成 journal、进入 Git 临界区或持久化终态。
12. 已接受终态缺少回调投递时，可以重建 outbox，而不再创建 commit。
13. Journal 尾部撕裂得到正确处理，不丢失已验证历史，也不遗漏可能发生的副作用。
14. 检测到被禁止的人工/外部工作树编辑，并作为完整性事件处理，绝不静默吸收。
15. Private index 排除预先存在的暂存/未跟踪内容及其他 Project 路径。
16. 分支可达 commit 恢复能够精确找到一个 request/CUT/manifest 身份，否则 fail-closed。

这些是未来的一致性/故障注入要求。本次文档任务不会执行或修改任何实现测试。

## 16. V0.2 独立评审发现的可追溯处置

| 发现 | V0.3 处置 |
|---|---|
| IND-068-01 租约过期后 Writer 仍可能存活 | 规范化同目录单进程所有权；租约过期进入 recovery_pending；在证明旧进程终止/fencing 前禁止替代进程；仅 DB CAS/TTL 不足 |
| IND-068-02 丢弃/回滚前像 | 已接受 CUT 的更正使用新 CUT；不得通过业务回滚/丢弃已接受内容；部分未接受操作使用 journal 恢复 |
| IND-068-03 摘要校验可选 | 要求 journal 完成、观察到的工作树内容和私有 index 暂存 blob 三者 fail-closed 一致 |
| IND-068-04 操作幂等性 | 精确 create/replace/delete/move 前/后置条件谓词 |
| IND-068-05 恢复操作允许列表 | 精确意图恢复/协调；验证精确后置条件；写入 journal 的补偿前向操作；明确裁决；不允许直接未写入 journal 的文件编辑 |
| IND-068-06 审计上下文范围 | 从源码验证：上下文/permit/锁均按 Workspace 实例和进程划分；适配器必须确保每目录一个 Writer 进程并按操作绑定上下文 |
| IND-068-07 租约语义 | 所有者/进程/generation/心跳/过期和 recovery-pending 语义；过期不等于授权接管 |
| IND-068-08 Git 历史搜索 | 使用 request/CUT/manifest 和 parent/tree 证据搜索分支可达历史 |
| IND-068-09 Journal 撕裂/outbox | 撕裂尾部 fail-closed 规则，以及由终态驱动的 outbox 重建 |
| IND-068-10 工作树协调 | 检测漂移；禁止外部变更；绝不静默接纳意外字节 |

## 17. 来源与状态

V0.3 是从 V0.2 和 V0.2 独立评审中派生的新候选稿。V0.2 保持不变，作为历史评审目标。

本次修订查阅的来源：
- `Idevance/dev-ai-om/AGENTS.md` 和认知加载策略。
- IV-COG-REWRITE-001、KB V1 基线、PC V1 候选稿、ProjC 领域基线和 CUT Protocol V1。
- RoomKit 文件系统 V1 Task 00–05 任务书及 Task 05 实现基线。
- V0.2 候选稿、作者自评、独立评审请求，以及 Owner 提供的独立评审结果 IND-068-01…09。
- `Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a`：`audit.rs`、`workspace.rs`、`lib.rs` 和并发/审计测试。

关键源码事实：cognition-fs 锁和审计上下文按 Workspace 实例划分，不跨进程共享；不同进程对同一根目录的打开不会共享内存锁/上下文。服务层必须强制目录级单进程所有权。

状态：**草稿/已修订设计候选稿**。仍需要独立增量评审和 Owner 决策。不授权实现、数据库选型、冻结 CUT Protocol V1、API/MCP、部署、合并或运行时变更。
