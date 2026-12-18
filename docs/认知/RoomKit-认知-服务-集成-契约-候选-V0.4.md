# RoomKit 认知服务集成契约——候选稿 V0.4

- 设计 ID：ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.4
- 状态：草稿 / V0.3 独立评审修复候选稿——需要独立增量评审；尚未批准实现
- 父级 Task：DEV-TASK-068
- 取代：仅供未来评审时取代候选稿 V0.3；V0.2 和 V0.3 保持不变
- 编制日期：2026-12-18
- 具有约束力的架构：IV-COG-REWRITE-001
- 协调决策：IV-COG-REWRITE-002
- CUT 协议：IVP-AI-PM-COGNITION-CUT-001 v1.0（Proposed；线路级细节 TBD）
- 实现目标：Idevance/congition
- 源码基线：congition/main@ade66d5584856921bcddedcc451f46615bea211a
- 修订输入：DEV-REVIEW-068-V0.3-IND（PASS WITH CONDITIONS；C1–C4 和 V3-05/V3-06），以及 Owner 已确认的多实例、每目录一个 Writer、仅服务可修改工作树、禁止网络文件系统、跨网络仅通过 Git 同步等约束

> V0.4 是仅限文档的设计提案，用于回应 V0.3 独立评审，以及 Owner 关于规范工作目录必须是主机本地、跨网络内容同步只能通过 Git 的澄清。它不批准 API、传输、线路格式、数据库、journal 实现、进程监督器、运行时部署或源码实现。不冻结 CUT Protocol V1。下述具体机制是后续设计和评审的规范性要求，不构成实现授权。

## 1. 执行摘要

集成仍由服务所有：每个认知服务拥有自己的 Worker、领域决策、持久请求/操作恢复和 Git 适配器。cognition-fs 仍是有界 Workspace 文件操作组件。

V0.4 纳入 V0.3 独立评审和 Owner 已确认的网络边界：

1. 认知服务可以运行多个服务实例，通过持久化的跨实例 Task 和 Writer 调度状态进行协调。
2. **规范工作目录必须位于主机本地。** 主机不得通过 NFS、SMB、网络挂载、远程文件系统协议或任何其他直接文件系统路径访问另一台主机的规范目录。
3. 每台参与主机都有自己的独立本地 Git clone/工作树。规范内容和历史的跨网络传输只能通过对配置的 Git remote 执行 Git 操作。Git clone 是本地工作副本；主机之间不共享 Git 元数据目录、index 或工作树。
4. 一个逻辑 Writer 通道在所有服务实例之间，对其规范领域目录（KB/PC）或 ProjC Project 目录全局独占。所有者进程只写入其主机本地工作副本。不同 ProjC Project 通道可以并发变更。
5. 只有 Cognition 服务进程可以修改其主机本地规范工作副本。禁止人工/编辑器/无关程序编辑。
6. 一个仓库的 Git 操作通过持久化的仓库级协调通道，在服务实例之间串行执行；本地 Git 锁仍作为每个 clone 的额外纵深保护。远端 ref 更新必须采用非强制方式，并在发生分叉时明确失败。
7. 同一逻辑 Writer 通道中，必须先恢复最早的未完成 Task，才能执行后续请求。只要前一个 Writer 进程仍可能执行副作用（包括本地变更、commit 或 push），新所有者就不能接管。
8. 对已接受内容进行业务更正时，应创建新的 CUT 写入期望的旧值；不得原地丢弃/回滚旧 CUT。
9. 每项预期 Git 暂存变更都必须与持久操作 journal 和清单完全匹配；完整性证据缺失或不匹配时必须 fail-closed。

DB 仅用于运行协调/恢复。Git commit 历史仍是认知内容/历史的规范权威。KB、PC 和 ProjC 仍是独立权威和独立仓库。

关键所有权规则是：**所有服务实例之间，每个逻辑目录通道最多有一个活动 Writer 进程**，每个进程只操作主机本地工作副本。KB 和 PC 各有一个服务级逻辑通道；ProjC 每个 Project 目录有一个逻辑通道。不同 ProjC Project 通道可以并发变更，而共享 ProjC 仓库的 Git 操作仍需跨实例全局串行执行。

## 2. 基线与范围

源码基线仍是已合并的 RoomKit 文件系统 V1 实现：`congition/main@ade66d5584856921bcddedcc451f46615bea211a`。本次修订重新读取了当前 `congition/main` 仓库规则和精确 cognition-fs 源码。

已核实的相关源码事实：
- `Workspace` 拥有进程内变更锁和审计上下文槽。
- `MutationPermit` 仅在签发它的特定 Workspace 实例内串行化变更。
- `Workspace::open` 创建进程唯一的 Workspace 实例身份；另一个进程打开同一根目录，不会共享第一个进程的内存锁或审计上下文。
- `MutationAuditEvent` 是返回给可信调用方的不可变结果证据，但不是持久记录、全局有序记录或恢复凭据。
- 审计上下文可以缺失；当前文件系统组件有意允许没有上下文的变更事件。因此服务适配器必须在分发前强制绑定操作信封。
- Revision token 是进程/会话范围的，不得作为重启稳定的恢复证据重复使用。

本候选稿不要求修改 cognition-fs。它规定安全使用该组件所需的服务侧契约。如果后续实现证明当前文件系统 API 无法满足某项不变量，则应成为单独授权的设计/API Task；不得在本契约中静默打补丁。

运行模型明确要求主机本地工作副本和仅通过 Git 进行跨网络同步。一个本地规范目录绝不在主机之间共享。DB 调度身份是多个服务实例/主机共享的逻辑目录通道；只有当前所有者可以写入自己的主机本地 clone。进程生命周期/主机级所有权仍是物理进程排他机制。仅有 DB lease 过期并不能证明旧进程已经停止。

## 3. 固定拓扑与所有权

| 领域 | 逻辑目录/主机本地 Workspace | 跨服务实例和主机的 Writer 调度 | Git 协调 |
|---|---|---|---|
| KB | 一个逻辑服务目录；每台参与主机有独立本地 clone | 一个全局服务级 FIFO 通道；所有实例中最多一个活动 Writer 进程 | 一个跨实例 KB 仓库 Git 通道 |
| PC | 一个逻辑服务目录；每台参与主机有独立本地 clone | 一个全局服务级 FIFO 通道；所有实例中最多一个活动 Writer 进程 | 一个跨实例 PC 仓库 Git 通道 |
| ProjC | 一个仓库中每个 Project 一个逻辑目录；每台主机有独立本地 clone | 每个 Project 一个全局 FIFO 通道；该 Project 的所有实例中最多一个活动 Writer 进程；不同 Project 通道可并发 | 一个跨实例 ProjC 仓库级 Git 通道 |

Workspace 是主机本地的文件操作和授权上下文，不是 Git Worktree。每个主机本地 clone 都是同一仓库的独立本地副本。ProjC 不会为每个 Project 创建 Git 仓库、分支或 worktree。任何规范工作目录、Git 元数据目录或 Git index 都不得在主机之间挂载/共享。

**逻辑通道与主机本地目录规则：**
- 每个通道都有稳定的逻辑目录身份，不依赖主机路径、clone 路径或进程 ID。
- 调度器记录该通道唯一所有者实例、主机、本地 clone、进程身份和 generation。
- 只有当前通道所有者可以修改其主机本地目录。任何主机上的第二个服务实例都不能并发拥有同一逻辑通道。
- 主机本地规范目录绝不远程打开，也不通过网络文件系统共享。
- 不同 ProjC Project 通道彼此独立，可以并发变更，包括在不同主机上并发变更。
- 读取可以按照中央架构允许的方式观察工作树状态；不引入快照读取保证。
- 如果所有权或副本同步状态不确定，该目录必须保持不可写，不得接受新写入。

职责归属：
- cognition-fs：有界文件操作、路径/revision 校验、每个 Workspace 实例内的变更互斥，以及返回的变更证据。
- 服务适配器：认证/授权、可信目录推导、不可变操作信封和有界 LLM 工具。
- 服务 Worker 进程：一个由通道拥有的请求、领域决策、journal 协调、清单、恢复和终态结果。
- DB 协调：持久入队顺序、通道所有者/generation/进程身份、恢复状态和运行证据引用。
- 服务 Git 适配器：隔离暂存、diff 校验、commit/ref 验证和定时 push。
- AI-PM：CUT 创建/确认/分发和 Task 生命周期。

不引入共享 Worker 状态机或跨服务事务。

## 4. 可信上下文与操作信封

服务从可信服务端上下文推导服务身份、Project 范围、逻辑目录身份、仓库身份、主机本地 clone/Workspace 根目录、CUT ID、服务生成的请求 ID、服务实例 ID、主机身份、操作系统进程身份和 Writer generation。LLM 输入不能选择根目录、仓库、服务或 Project。ProjC Project ID 必须明确提供并经过授权。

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

Journal 存储在每台主机的规范内容目录之外，并从 Git staging 中排除。它是运行恢复元数据，不是第二个内容权威。它必须能被任何可能被分配来恢复/接管该逻辑通道的服务实例持久访问；其他合格恢复实例无法读取的实例本地 journal 不符合要求。Journal 通过所选服务持久化后端访问，而不是通过挂载另一台主机的规范目录访问。KB 必须能够在不要求 PostgreSQL 的情况下满足此契约。具体 journal/协调后端尚未选择。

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

对于每项承载内容的操作，持久 journal 必须保留或引用精确、不可变的后像字节（或等效的内容寻址载荷），使另一个合格恢复实例能够在自己的本地 clone 中重建该操作；仅有摘要不足以重建丢失的未提交字节。载荷引用和摘要绑定到操作信封。此恢复载荷是运行证据，不是第二个规范内容权威；规范内容/历史仍通过 Git 物化并提交。如果无法恢复精确后像字节，跨主机恢复必须保持 `recovery_blocked` 并等待裁决，不得猜测。

Journal 必须检测撕裂/无效记录。仅当已验证的先前记录完整，并且有证据证明最后一个已验证 intent 之后不可能发生副作用时，才可以忽略撕裂的尾部。否则通道进入 `recovery_blocked`。

### 5.3 持久协调与 Outbox

DB 协调记录包含请求身份/载荷摘要/入队序列、逻辑通道身份、所有者实例/主机/本地 clone/进程身份、generation、租约/恢复状态、操作/journal 引用、manifest 和 Git 证据引用、终态及 outbox 投递状态。持久协调后端必须让所有参与服务实例一致地看到逻辑通道和仓库级 Git 通道。入队顺序必须持久化，绝不能从时间戳推断。

如果 accepted 终态已持久化但回调未投递，恢复流程使用相同服务请求身份重建/重试 outbox；不得创建第二个 commit，也不得撤销接受结果。intent 持久化前协调存储不可用时，禁止新变更。恢复期间发生故障时，通道保持阻塞。

### 5.4 顺序保证

操作序列在副作用发生前分配并持久化。每个目录只有一个活动 Writer 进程，因此该目录内操作具有严格全序。墙上时钟时间戳仅用于诊断。不同 operation ID 使用重复序列号，或相同 ID 使用不同信封，均属于完整性错误。

## 6. Writer 所有权与队列调度

### 6.1 每个目录一个进程

DB 决定多个 Cognition 服务实例之间的 FIFO 顺序和当前逻辑通道所有者。逻辑不变量更强且必须满足：**所有参与主机中，任何时刻一个逻辑规范目录通道最多只能有一个进程拥有写权限。** 所有者只写入自己的主机本地 clone；另一台主机上的独立 clone 不会产生第二个所有者的权限。

通道所有者记录包含服务、稳定逻辑目录身份、主机本地目录/clone 身份、请求/CUT、服务实例 ID、主机身份、进程身份、generation、租约/心跳状态和恢复状态。协调机制必须在所有参与主机之间原子获取通道。获胜进程只打开/使用自己的主机本地可写 Workspace；所有主机上的失败实例都必须等待，不得为同一逻辑通道打开竞争性 Writer。

只有当每个通道映射到不同逻辑 Project 目录，且每个目录都有独占 Writer 进程时，一个服务实例才可以拥有多个不同的 ProjC Project 通道。无论同一主机还是不同主机，都不得有两个进程同时拥有同一逻辑 Project 通道。

### 6.2 租约过期不等于进程终止

心跳超时或租约过期会将逻辑通道转入 `recovery_pending`；即使另一台主机拥有独立本地 clone，也不能因此启动第二个 Writer 进程。激活替代进程前，必须确认前一个进程无法再执行副作用。禁止跨网络文件系统访问，可以阻止替代主机触碰旧主机的目录，但本身不能阻止旧进程创建 commit 或推送陈旧内容。

接管不变量：

> 只有在已知前一个 Writer 进程已经终止，或已被可靠地阻止执行任何后续文件系统、Git 或终态副作用后，新 Writer 进程才可以开始。

心跳过期必须使用与进程 fencing 机制一起选定的唯一权威协调时间/租约测量模型评估；时间戳仍仅用于诊断，绝不能决定 FIFO 顺序。时钟偏差、进程暂停、心跳延迟或协调存储不可用时必须 fail-closed。如果旧进程可以恢复运行并继续修改本地 clone 或执行 Git 副作用，那么 DB compare-and-swap、行锁、TTL 或 generation 递增本身都无法证明此不变量。因此设计要求对前一个所有者使用进程生命周期/主机级终止或 fencing 机制，并在每个副作用边界拒绝陈旧 generation。具体监督器/主机机制尚未选择。如果无法证明终止/fencing，则保持逻辑通道阻塞；不得启动另一个 Writer 进程。

同样的终止/fencing 规则适用于仓库级 Git 协调通道：仓库通道租约过期时，如果前一个进程仍可能 fetch、commit、更新 refs 或 push，就不能授权替代者。这不是要求两个 Writer 进程竞争后依赖应用层 generation 检查，而是禁止同一逻辑目录通道或仓库 Git 通道出现并发所有权。Generation 是额外的陈旧所有者身份和审计保护，不是进程终止/fencing 的替代品。每次文件系统变更、journal 完成追加、进入 Git 临界区、fetch/commit/ref/push 操作及终态持久化，都必须拒绝陈旧进程身份或 generation。

### 6.3 Writer 生命周期与 FIFO

Writer 从首次变更之前开始拥有通道，并持续到：
- 领域决策和所有文件操作；
- Manifest 最终确定；
- 如果接受，则执行 Git staging/commit/ref 验证；
- 持久化终态和证据；
- 持久化 callback/outbox。

LLM 完成编辑或文件操作完成时，不会释放通道。同一通道的后续请求必须等待当前请求持久化为终态，且不再存在变更/commit 歧义。

KB 和 PC 各有一个服务级 FIFO 通道。ProjC 每个 Project 目录有一个 FIFO 通道；调度器可以从每个空闲 Project 通道分发最早的符合条件请求，同时保留该 Project 内 FIFO。某个 Project 阻塞不会阻塞无关 Project 目录。

### 6.4 cognition-fs Workspace 与审计上下文范围

在源码基线 `ade66d5584856921bcddedcc451f46615bea211a` 中，变更锁和审计上下文槽属于进程内 `Workspace` 实例。Permits 绑定到该实例；另一个进程打开相同规范根目录会创建独立锁/上下文。因此 cognition-fs 本身不协调两个服务实例对同一目录的访问。

服务契约必须确保只有通道所有者进程可以为该逻辑目录创建/使用可写 Workspace。**同一进程内，同一规范目录只能打开一个可写 Workspace 实例。** 服务层必须拒绝同一进程对同一目录进行第二次可写打开。变更调用和 `set_audit_context` / `clear_audit_context` 必须使用同一个 Workspace mutation permit 并串行化。适配器必须始终附加经过验证的 CUT/Writer 上下文，并拒绝没有上下文的变更结果。本文档不授权修改 cognition-fs 源码。

## 7. ProjC 私有 Index 的 Git 隔离

### 7.1 必需不变量

ProjC 只有一个逻辑仓库，但每台主机都有独立本地 clone。Project 目录拥有独立逻辑 Writer 通道，可以在各自本地副本中并发变更。所有服务实例/主机之间的仓库级 Git 操作，都由一个持久化仓库级协调通道串行执行；每个 clone 的原生 Git 锁仅是本地纵深保护。变更前必须先取得逻辑目录通道；只有 journal 变更集合完成后才取得仓库 Git 通道。任何代码路径都不得在持有仓库 Git 通道时等待目录通道。定时 Push/fetch Worker 只取得仓库 Git 通道，不得取得 Writer 通道。此锁顺序是强制要求，用于避免跨通道死锁。仅有仓库锁并不能隔离暂存快照。

CUT Commit 必须仅包含其清单和已授权 Project 目录所属的已验证变更。不得包含其他 Project 的变更、预先暂存内容、journal 文件或无关路径。

### 7.2 私有 Index 算法

在持有持久化的跨实例仓库级 Git 协调通道时：
1. 重新验证 Project 通道的所有者进程/请求/generation 仍然有效，且所有 journal 操作均已完成。
2. Fetch 并验证配置的远端分支 HEAD；将其精确 commit 记录为同步基线。
3. 确认当前 Project 目录在本 CUT 开始前已从记录的远端基线同步，并且它相对于该基线的当前差异完全可归因于本 CUT 已完成的 journal 操作。任何无法解释的本地编辑或预先存在的未推送本地 commit 都会停止处理，并进入 `remote_diverged` 或 `recovery_blocked`；不得覆盖本地内容。
4. 在规范内容树之外创建唯一的私有 `GIT_INDEX_FILE`，并从该精确远端 HEAD tree 初始化。
5. 仅暂存已授权 Project 目录下的显式规范化清单路径；绝不使用共享 index 暂存或 `git add -A`。
6. 验证私有 index tree diff 的路径集合与清单完全一致，并符合预期操作结果。
7. 对每个 create/replace，要求暂存 Git blob 摘要等于持久 journal 完成摘要。对于 delete，要求精确路径缺失。对于 move，要求源路径缺失且目标 blob 摘要相等。
8. 摘要缺失、暂存路径无法解释、路径前缀违规、不匹配，或无法确定必需 blob，均属于硬性完整性失败。不得 commit；必须协调恢复或设置 `recovery_blocked`。
9. 创建 commit 元数据，绑定服务请求 ID、CUT ID 和 manifest 摘要。
10. 以 fetch 得到的远端 HEAD 作为 parent 创建 commit，并且只通过相对于 commit 前观察到的精确本地 ref 执行 compare-and-swap 推进主机本地服务分支 ref；绝不强制更新本地 ref。远端 Push 是由 §10 管理的独立操作。尝试 Push 时必须使用非强制的 fast-forward/ref 更新；如果远端 HEAD 已不兼容地移动或 Push 发生 non-fast-forward，则保留本地 commit 并进入 `remote_diverged`；不得自动 merge、rebase、reset 或重写历史。
11. 验证结果本地 ref、parent、tree、commit 和路径证据；在 accepted 终态前持久记录这些证据。远端 Push/ref 结果根据 §10 单独跟踪。Push 失败不会撤销本地已持久化的 accepted CUT，但会阻止后续仓库 commit，直到待处理 Push 或分叉/网络状态按照批准的恢复策略得到协调。

私有 index 隔离暂存状态；它不是工作树快照，也不会自行阻止并发文件变更。目录级 Writer 所有权，加上 journal→工作树→index 的精确摘要比较，共同提供所需证明。

### 7.3 并发 Project 写入

Project A 和 Project B 可以并发修改不同目录，包括在不同主机和不同本地 clone 中并发修改。全局仓库 Git 协调通道串行化它们的 fetch/commit/push 阶段。A 的私有 index 仅暂存 A 的清单路径，并必须验证其精确摘要。B 的变更仍不会暂存到 A 的 index 中。之后 B 在同一个跨实例仓库通道下，根据当时最新远端 HEAD 构建自己的私有 index。

如果 staging 或摘要验证期间任何路径发生变化，操作必须 fail-closed。不得扩大清单或接纳无法解释的变更。Writer 开始新的 CUT 前，必须取得逻辑 Project 通道和仓库 Git 协调通道，fetch 最新远端分支状态，并且仅当 Project 通道空闲、没有待处理 journal 变更或未推送 commit 时，才从该状态同步其主机本地 Project 目录。同步只能更新已授权的 Project 目录；当其他 Project 通道可能存在本地变更时，不得 checkout/reset 整个共享工作树。任何无法解释的本地变更或同一 Project 的远端分叉都会阻塞该通道并等待协调。同步基线 commit 必须记录在 CUT 的持久操作信封/manifest 中。

### 7.4 KB 和 PC

KB 和 PC 也使用隔离暂存和精确的 journal-to-index 验证。两者各自拥有独立仓库、主机本地 clone、index、凭证和跨实例仓库 Git 通道。新的 KB/PC CUT 开始前，所有者通道必须在该仓库通道下，将干净的主机本地工作副本同步到最新远端分支；由于每个服务只有一个服务级 Writer 通道，此同步期间同一仓库内不会有其他内容变更活动。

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

回调失败不会撤销接受结果。超时绝不会创建第二个逻辑 commit。V0.4 尚未证明：在计划 Push 前主机丢失时，本地已接受的 commit 对象仍能存活。实现设计必须解决这一持久性缺口，同时不能静默改变 Push 独立于 CUT 接受的现有规则；在规定持久恢复/复制策略之前，已接受但尚未推送 commit 的主机丢失持久性仍是开放关口。

**业务更正：** 已接受的 CUT 不可变。要恢复较早的值，应创建一个新 CUT 写入该值。例如：CUT-1 写入 A→B 并被接受；CUT-2 随后写入 B→A 并独立被接受。第一个 CUT 及其 commit 保持不变。

这里不改变 CUT Protocol V1 的结果词汇。尚未接受且没有产生规范变更的 CUT，可以遵循现有领域结果。如果中断/失败的 CUT 已部分修改工作树，必须先协调其 journal 记录的影响。不得将业务 `discarded` 当作已接受内容的撤销操作。任何必要补偿变更都必须是在受控恢复上下文中写入 journal 的新前向操作；如果无法安全归因，则保持 `recovery_blocked`。对于未提交的试探性编辑，补偿操作的前像来源是记录的 Git HEAD 中对应 blob，只有在其内容摘要与 journal 前置条件验证一致后才能使用。不得使用无条件 checkout/reset，也不得从当前工作树推断前像。

不得仅为释放有歧义的通道而使用终态 `failed`。

## 9. 幂等性与有歧义的 Commit 恢复

服务请求 ID 对一次服务本地 CUT 消费不可变。相同 ID/相同载荷返回现有状态；相同 ID/不同载荷产生冲突。

Commit 恢复在分支可达历史中搜索精确的服务请求 ID、CUT ID 和 manifest 摘要，然后验证 parent/tree/path 证据：
- 一个具有匹配证据的精确可达 commit：记录 commit 证据并继续终态持久化；
- 没有匹配 commit：仅在验证当前 HEAD 和精确 manifest 后重试；
- 存在冲突/多个匹配或 ref 状态有歧义：阻塞并等待裁决；
- 不要求通过搜索无界的 dangling/unreachable objects 作为必要恢复机制；
- 绝不盲目重复 commit、reset、force-push 或丢弃无关工作。

Outbox 恢复复用持久化终态 accepted 状态和相同请求身份；绝不重复内容 commit。

## 10. Push 行为

Push 独立于 CUT 接受。每个服务根据架构基线安排定时 Push（每分钟一次），并使用持久化的跨实例仓库级 Git 协调通道。临时网络故障会保留本地 commits，不会撤销已接受 CUT；重试使用相同 commit/ref 证据。non-fast-forward 更新或意外远端分支移动会进入 `remote_diverged`：执行 fetch 并保留证据，但不得自动 merge、rebase、reset、force-push 或重写历史。在单独授权的协调流程解决分叉之前，仓库 commits 保持阻塞。任何主机都不得通过复制文件或挂载另一台主机的工作目录进行同步；Git 是唯一跨网络内容同步机制。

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
- 远端同步待处理/远端分支分叉/non-fast-forward push；
- 本地 clone 尚未与远端分支协调/主机本地工作树漂移；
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
5. 主机本地 clone 拓扑已固定：不得使用网络挂载/共享规范目录；跨网络内容同步仅通过 Git。安全接管所需的具体进程/主机终止证明或 fencing 机制仍然开放。
6. Git 进程/库选择及目标平台支持的 private-index 行为；Git remote 传输/认证和服务端 ref 策略。
7. Commit 元数据/trailer 语法和 commit 身份策略。
8. Callback/outbox 传输和重试策略。
9. 运行 journal 加密、访问控制、压缩和保留。
10. 确保只有 Cognition 服务进程可以修改规范工作树的 OS/服务账户强制机制。
11. 获授权的远端分叉裁决者、证据包、有界恢复允许列表，以及安全退出 remote_diverged 的转换；除非另行决策，否则禁止自动 merge/rebase/reset/force-push。
12. 远端分支权威和服务端 ref 策略，包括管理员、bot 或其他带外 ref 推进的处理方式。
13. 如果所有者主机在计划 Push 前丢失，如何持久恢复已接受的本地 commit 对象和精确 commit SHA；除非 Owner 单独修改，否则保留 Push 独立于接受的现有规则。
14. 在另一台主机恢复未提交操作所需的精确后像载荷字节/内容寻址引用，其持久存储、访问控制、加密和保留策略；这些仍是运行恢复元数据，不是规范内容权威。
15. Writer 通道先于仓库通道的锁顺序如何强制并验证，包括死锁、饥饿和锁持有者故障行为。

这些选择仍然开放。本候选稿不选择 DB 产品/schema、主机编排、API/MCP、部署或 CUT 线路契约。

## 15. 必需的一致性与故障注入证据

获得实现授权前，单独的实现 Task 必须定义测试并证明：
1. 两个服务实例竞争同一个 KB/PC 通道时，只有一个进程打开可写 Workspace。
2. 两个实例竞争同一个 ProjC Project 通道时，只有一个进程修改该目录。
3. 两个不同 ProjC Project 目录可以在不同主机/本地 clone 上并发变更；持久化仓库级 Git 协调通道会跨所有实例串行化 fetch/commit/push。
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
17. 两台主机使用独立本地 clone；通过网络文件系统/路径访问另一台主机规范目录的尝试会被拒绝，只有 Git 传输仓库内容。
18. 两个不同主机上的服务实例竞争同一逻辑目录通道时，只有一个取得 Writer 所有权，另一个不能打开可写 Workspace。
19. 两个不同主机上的 ProjC Project 通道可以并发变更；所有 Git fetch/commit/push 操作都由持久化仓库级 Git 协调通道串行化。
20. 本地 Project 通道活动期间远端分支推进；同一 Project 的路径分叉会阻塞，而无关 Project commits 会在下一个私有 index tree 中保留。
21. non-fast-forward push 保留本地 commits，记录 `remote_diverged`，不执行 force-push/自动重写，并阻塞后续仓库 commits，直到完成协调。
22. 在文件系统变更、journal 完成、Git 锁进入、commit/ref/push 和终态持久化处拒绝陈旧 generation。
23. 同一进程内拒绝对同一目录进行第二次可写 Workspace 打开。
24. 主机本地 Writer 崩溃并选择另一台主机恢复时，新实例可以读取持久 journal，验证前一个进程已终止/fenced，从持久载荷引用重建精确的未提交后像字节，通过 Git 同步，并在接纳后续工作前完成协调。
25. 承载内容的操作只有摘要而没有可恢复后像载荷时，跨主机恢复仍保持阻塞，不得臆造/重建字节。
26. 主机在本地 commit 已接受但尚未 Push 时发生故障；恢复设计证明精确 commit 对象和已接受 commit SHA 如何保持可恢复，同时不违反 Push 独立于接受的规则。

这些是未来的一致性/故障注入要求。本次文档任务不会执行或修改任何实现测试。

## 16. V0.2 独立评审发现的可追溯处置

| 发现 | V0.3 处置 |
|---|---|
| IND-068-01 租约过期后 Writer 仍可能存活 | 规范化同目录单进程所有权；租约过期进入 recovery_pending；在证明旧进程终止/fencing 前禁止替代进程；仅 DB CAS/TTL 不足 |
| IND-068-02 丢弃/回滚前像 | 已接受 CUT 的更正使用新 CUT；不得通过业务回滚/丢弃已接受内容；部分未接受操作使用 journal 恢复 |
| IND-068-03 摘要校验可选 | 要求 journal 完成、观察到的工作树内容和私有 index 暂存 blobs/tree 三者 fail-closed 一致 |
| IND-068-04 操作幂等性 | 精确 create/replace/delete/move 前/后置条件谓词 |
| IND-068-05 恢复操作允许列表 | 精确意图恢复/协调；验证精确后置条件；写入 journal 的补偿前向操作；明确裁决；不允许直接未写入 journal 的文件编辑 |
| IND-068-06 审计上下文范围 | 从源码验证：上下文/permit/锁均按 Workspace 实例和进程划分；适配器必须确保每目录一个 Writer 进程并按操作绑定上下文 |
| IND-068-07 租约语义 | 所有者/进程/generation/心跳/过期和 recovery-pending 语义；过期不等于授权接管 |
| IND-068-08 Git 历史搜索 | 使用 request/CUT/manifest 和 parent/tree 证据搜索分支可达历史 |
| IND-068-09 Journal 撕裂/outbox | 撕裂尾部 fail-closed 规则，以及由终态驱动的 outbox 重建 |
| IND-068-10 工作树协调 | 检测漂移；禁止外部变更；绝不静默接纳意外字节 |

## 17. V0.3 独立评审条件处置

| 评审项 | V0.4 处置 | 剩余关口 |
|---|---|---|
| C1——物理拓扑和终止证明 | 纳入 Owner 澄清：禁止跨网络访问目录；每台主机使用独立本地 clone；跨网络内容同步仅通过 Git。 | 实现设计签署前，仍需确定具体的旧进程终止/主机 fencing 机制及故障注入证明。 |
| C2a——跨实例 Git 锁 | 定义为跨服务实例/主机的一个持久化仓库级协调通道，并以每个 clone 的 Git 锁作为本地纵深防御。 | 具体协调后端及故障/fencing 语义仍未确定。 |
| C2b——Journal 可达性 | Journal 必须位于每个合格恢复实例都可访问的持久服务后端；仅实例本地 journal 不符合要求。 | 具体后端和持久性保证仍未确定；KB 不得要求 PostgreSQL。 |
| C3——陈旧 generation 副作用拒绝 | 规范要求在文件系统变更、journal 完成、Git 临界区进入、commit/ref/push 和终态持久化处拒绝陈旧身份。 | 需要实现一致性和故障注入证据。 |
| C4——每进程每目录一个 Workspace | 规范要求每个进程对每个规范目录恰好一个可写 Workspace 实例；第二次打开必须拒绝。 | 需要服务层强制执行和一致性测试。 |
| V3-05——补偿前像 | 对未提交的试探性编辑，只有在 Git HEAD blob 摘要与 journal 前置条件验证一致后，才能将其作为前像；不得使用 checkout/reset 捷径。 | 已在 §8 增加澄清。 |
| V3-06——心跳时钟 | 租约/心跳测量必须使用与 fencing 机制一起选择的唯一权威时间源/测量模型；墙上时钟时间戳仍是非排序诊断信息。 | 具体时钟来源、单调性/容差和故障语义仍未确定。 |

## 18. V0.4 未解决风险登记表

| 发现 | 候选严重程度 | 当前处置 | 必需的独立质疑 |
|---|---|---|---|
| V4-01 远端分叉裁决 | P2 | 禁止自动 merge/rebase/reset/force-push；仓库 commits 在 `remote_diverged` 状态下阻塞。 | 定义授权裁决者、证据包、有界恢复允许列表和安全返回转换。 |
| V4-02 仓库 Git 通道 fencing | P1/P2 | 相同的旧进程终止/fencing 和陈旧 generation 规则适用于仓库级 Git 通道。 | 证明暂停的前任所有者在接管后不能 fetch、commit、更新 refs 或 push。 |
| V4-03 主机本地 clone 同步 | P2 | 要求按路径范围同步 Project，以及在静止状态下同步 KB/PC；无法解释的脏状态会阻塞。 | 验证未跟踪/脏文件/本地 commit 处理，以及与其他 Project 目录的并发行为。 |
| V4-04 远端分支权威/外部写入方 | P2 | 意外远端移动时 fail-closed；服务端策略仍开放。 | 定义管理员/bot/带外 ref 推进行为及分支保护假设。 |
| V4-05 Push 前已接受本地 commit 的持久性 | P1/P2 | 保留现有 Push 独立于接受的语义，但已接受且未推送 commit 的主机丢失恢复尚未得到证明。 | 确定精确 commit 对象/SHA 如何在主机丢失后存活，同时不静默将 Push 变成接受关口。 |
| V4-06 通道锁顺序 | P2 | 先取得目录通道再变更；journal 完成后才取得仓库 Git 通道；禁止反向获取。 | 验证所有 Worker、调度器和 Push 路径遵循该顺序，并避免饥饿/死锁。 |
| V4-07 跨主机恢复载荷 | P1/P2 | 持久 journal 必须保留/引用精确后像字节；仅有摘要无法重建丢失主机上的未提交变更。 | 验证载荷持久性/访问/安全，并确保其仍是运行恢复元数据，而不是第二个内容权威。 |

## 19. 来源与状态

V0.4 是从 V0.3 和 V0.3 独立评审中派生的新候选稿。V4-01…V4-07 明确是尚未解决的评审风险，不是已批准的实现选择。V0.2 和 V0.3 保持不变，作为历史评审目标。Owner 的网络边界澄清记录为：禁止跨网络访问目录/文件系统；每台主机使用本地 Git clone；跨网络内容同步仅通过 Git。

本次修订查阅的来源：
- `Idevance/dev-ai-om/AGENTS.md` 和认知加载策略。
- IV-COG-REWRITE-001、KB V1 基线、PC V1 候选稿、ProjC 领域基线和 CUT Protocol V1。
- RoomKit 文件系统 V1 Task 00–05 任务书及 Task 05 实现基线。
- V0.2 候选稿、作者自评、独立评审请求，以及 Owner 提供的独立评审结果 IND-068-01…09。
- `Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a`：`audit.rs`、`workspace.rs`、`lib.rs` 和并发/审计测试。

关键源码事实：cognition-fs 锁和审计上下文按 Workspace 实例划分，不跨进程共享；不同进程对同一根目录的打开不会共享内存锁/上下文。服务层必须强制目录级单进程所有权。

状态：**草稿 / V0.3 独立评审修复候选稿**。需要独立增量评审。主机本地工作副本和仅通过 Git 进行跨网络同步已明确；具体进程 fencing、journal/协调后端、远端分叉裁决、已接受但未推送 commit 的持久性，以及跨主机恢复载荷处理仍未解决。不授权实现、数据库选型、冻结 CUT Protocol V1、API/MCP、部署、合并或运行时变更。
