# Idevance Attempt → Workspace → Runner 生命周期对照研究

- 状态：**Research / Proposed；非架构决策，未授权实现**
- 研究日期：2026-12-11
- 目的：在 Orca Worker / Worktree 对照之后，梳理 Idevance 当前 AI-PM、SEM、Runner 文档中已经存在的生命周期约束，识别 Attempt、Infrastructure Execution、Runner Process 与 Workspace 的关系及尚未闭合的契约。
- 本文不批准新增字段、状态机、API、协议、数据库迁移或并发策略。

## 1. 结论摘要

Idevance 已经有相当完整的 **Business Attempt → SEM Execution → Runner Process** 三层身份与生命周期草案；但 **Workspace 生命周期尚未形成同等完整、跨平台一致的契约**。

1. **业务 Attempt、SEM Execution、Runner Process 是三个独立生命周期**，其身份、状态写入权和恢复依据不可合并。
2. **Workspace 是 Runner 本地执行资源，不是业务 Attempt，也不是 SEM Execution 的状态机**。SEM 不应读写文件系统或解释 Git。
3. 现有 Windows Runner 已有 per-delivery Workspace preparer；Linux Runner 文档描述了 Workspace / cleanup 责任，但其主线当前主要在 process core、cgroup 和 daemon 基础设施阶段。两端不能据此推断已经有统一、完整的 Workspace contract。
4. SEM D-05 明确提出 Workspace disposable、无需备份；但这不等于 Workspace 可以在 Harness 退出时立即删除。未提交的变更、交付证据收集、诊断保留和清理失败仍需明确策略。
5. 当前 D-05 与执行身份草案已经规定：进程退出证据、stop fencing、cleanup、资源释放是不同事实；Workspace 清理不能反向证明进程已退出，也不能让不确定进程槽位被释放。
6. **推荐下一步先冻结跨仓库的概念与生命周期关系，再决定字段/状态/API**。暂时维持单 Computer 单执行槽位，不引入同机多 Harness。

## 2. 检查基线与证据范围

本轮检查的是各仓库当前默认分支可读取文档，不是完整源代码审计，也不是运行时测试：

| 仓库 | 检查对象 | 观察 |
|---|---|---|
| dev-ai-om | Cognition README / Loading Policy / KB / PC / ProjC / Execution Boundary | 三域加载要求及 Owner 确认的责任边界 |
| sem | plan.md、D-05 Lifecycle State Machines、Execution Identity/Lifecycle/Fencing/Delivery Draft | 三层生命周期、幂等、fencing、恢复与 Git 交付草案 |
| window-runner | README、REWRITE-01 Audit/Design、SEM Integration | 单槽位、per-execution workspace preparer、本地 journal、进程隔离 |
| linux-runner | README、plan.md、CLI Agent Execution | 单槽位、进程 containment、Workspace/dispatch 集成仍受协议门控 |

重要状态限定：
- SEM D-05 与 Execution Identity Contract 均为 Draft / Review pending，不是已批准实现合同。
- Windows Runner README 报告 REWRITE-01 实现完成；其 per-execution workspace 机制在对应设计/实现记录中描述。
- Linux Runner 的 systemd/cgroup 进展不代表 SEM dispatch、统一 Workspace contract 或端到端交付已经完成。
- 当前文档的分支/提交基线并非全部在同一时点，后续正式实现前必须重新核对默认分支代码和测试。

## 3. 当前身份与生命周期分层

### 3.1 AI-PM：Business Attempt

AI-PM 创建并拥有业务执行尝试及授权：
- Task / Run / attempt identity；
- authorization_generation 等业务授权 fencing；
- 是否创建新业务尝试、是否重试、是否取消；
- 哪些 Delivery 证据可被接受；
- Task、Review、Human Acceptance 的业务状态。

业务重试必须产生新的 Attempt 身份与新的 execution_id。传输重试不能创建新的业务 Attempt。

### 3.2 SEM：Infrastructure Execution

SEM 记录和管理基础设施执行事实：
- execution_id；
- Runner 选择、容量预留、binding 与 binding_epoch；
- delivery / release 操作身份；
- Runner 进程观察事件及基础设施不确定状态；
- 基于可信退出/无进程证据与清理策略的资源释放。

SEM 不持有 Task/Run 业务状态，不决定 Delivery 是否满足 AI-PM 合同，也不解释 Git 工作区内容。

### 3.3 Runner：本地 Process 与 Workspace

Runner Supervisor 是本机进程生命周期权威：
- 准备执行目录；
- 通过唯一受控路径启动 Harness；
- 记录本地执行 journal；
- 监督进程和 containment；
- 提供精确的启动、退出和不确定性证据；
- 在进程生命周期结束后执行本地资源清理或保留策略。

Runner 不决定业务 Attempt 成功，也不决定 AI-PM 是否接受提交。

### 3.4 Harness / MCP

Harness 是实际执行者，通过 MCP 获取 Task/context、提交进度和 Delivery。MCP 是 AI-PM 业务交付合同的接受/拒绝边界。Harness 退出、MCP 接受提交、人工验收是三个不同事实。

## 4. Workspace 当前证据与差距

### 4.1 Windows Runner 已有的实现方向

REWRITE-01 文档描述：
- AgentLaunchService 先解析 profile，再准备 per-execution workspace，写入 MCP bootstrap descriptor，最后进入 Supervisor admission gate。
- FileSystemWorkspacePreparer 使用 profileId / deliveryId 组织目录，相同 delivery 重试复用目录。
- 当前设计记录明确写明：workspace contents 不由 Runner 删除。
- 如果 Supervisor admission 拒绝，刚创建的目录会 best-effort 移除。
- 执行 journal 记录 admitted / started / exit-confirmed / uncertainty 等事实。

这证明 Windows 有本地 Workspace 准备路径，但它没有回答跨平台统一身份、Git 分支策略、交付证据快照、保留期限、成功/失败后的最终清理者等问题。

### 4.2 Linux Runner 当前方向

Linux Runner 文档将每个 Execution 的工作目录准备、Supervisor 进程控制和清理纳入 Runner 职责；同时强调：
- 一台 Computer 一个 Supervisor、一个活动或基础设施不确定的执行槽位；
- systemd/cgroup containment 的正向证据是释放槽位的前提；
- dispatch 集成仍受 SEM 协议与双边合同门控；
- Workspace 不是业务任务队列，也不属于 SEM 的调度权威。

当前 Linux 的主要完成项集中在进程启动屏障、cgroup v2、journal 和失败注入；不能把这些局部完成视为 Workspace / Git lifecycle 已端到端实现。

### 4.3 SEM 草案中的 Workspace 原则

D-05 与 Execution Identity Draft 已经给出几条关键约束：
- Workspace 是 disposable；持久化的是 process registry、dedupe ledger 和 event journal，不是 Workspace backup。
- SEM 仅持有 execution、binding、delivery、release 等基础设施事实，不检查 Git refs/commits，也不读取 Runner 本地 Workspace。
- 对远程 Git 交付，AI-PM 可以授权 execution-scoped branch/ref 并记录锁定基线 commit。
- 远程 ref 能证明已推送的 Git object 状态，不能证明 Runner 本地 Workspace HEAD；如需精确本地状态，需要独立的 Runner attestation 和信任模型。
- Workspace 清理失败可以保留磁盘/quota 记账；如果 containment owner 已证明进程树退出，进程槽位是否释放与磁盘清理是否完成可以分离。

这些是重要设计原则，但目前仍处于 Draft，不能视为所有 Runner 已实现的行为。

## 5. 推荐的概念关系（Proposed）

建议把四个对象保持为不同概念：

| 概念 | 语义 | 建议身份关联 | 权威方 |
|---|---|---|---|
| Business Attempt | 一次经 AI-PM 授权的业务执行尝试 | AI-PM Run/attempt identity | AI-PM |
| Infrastructure Execution | 对该尝试提供的一次基础设施执行生命周期 | execution_id + binding epoch | SEM |
| Runner Process | 某一 binding 上被 Supervisor 管理的实际 Harness 进程/containment | launch/process/containment identity | Runner |
| Execution Workspace | 该执行使用的本地文件系统工作目录及 Git checkout | Runner-local workspace identity，关联 execution/binding | Runner |

建议的关系表达：
- 一个 Business Attempt 至多关联一个活动的 Infrastructure Execution；是否允许同一 Attempt 在旧 Execution 已明确终止后产生新的基础设施执行，必须服从正式合同，不能静默创建第二个活动进程。
- 一个 Infrastructure Execution 在同一时间最多有一个活动 binding / Harness process；rebind 必须先解决旧 binding 的进程不确定性。
- 一个 Runner Process 使用一个确定的 Workspace 实例；是否允许同一 Workspace 跨 binding 重用尚未决定。
- 一个 Workspace 可以在进程退出后继续保留，等待证据收集、交付核验、人工检查或清理；Workspace 存在不代表进程仍在运行。
- Workspace 删除不代表进程退出；进程退出也不自动意味着 Workspace 已清理。
- 传输重放复用同一执行身份与幂等键；新的业务 Attempt 使用新的执行身份，不复用旧 Workspace 身份。

以上是用于澄清关系的建议，不是已冻结的 cardinality 或 schema。

## 6. 建议的生命周期阶段（概念层，不是状态枚举）

将 Workspace 的生命周期作为 Runner 本地资源流程理解，不把它塞进 SEM Execution 状态机：

1. **Not prepared**：Runner 尚未为此执行准备本地目录。
2. **Preparing**：正在分配目录、checkout 或准备基础文件；操作必须可幂等恢复。
3. **Prepared**：目录已准备好，尚未授权 Harness 开始执行。
4. **In use**：Harness 进程使用该 Workspace。
5. **Process ended / retained**：进程已获得可信退出证据，但 Workspace 仍保留。
6. **Evidence finalized**：所需 Git / Delivery / diagnostic evidence 已采集或明确不需要。
7. **Cleanup pending**：允许清理但尚未完成，或清理失败待重试。
8. **Cleaned**：本地资源清理完成；必要的幂等 tombstone / journal 保留。

特别注意：
- Prepared 之后、进程启动之前发生 release/cancel，必须有 stop/start fence，避免延迟启动。
- In use 时遇到 Runner 重启、连接中断或进程证据丢失，Workspace 与进程都不能被猜测为安全。
- Process ended / retained 与 Cleaned 必须可区分。
- Cleanup 失败不能回滚已经证明的进程退出；但可能继续占用磁盘额度或保留隔离记录。
- Workspace cleanup 不得删除仍需用于交付证据的文件，也不能成为唯一的退出证据。

## 7. Git / Delivery 证据边界

建议把 Git 交付拆成三个证据层次：
1. **启动基线**：执行开始前由 AI-PM / Delivery contract 锁定的 repository、base commit 和执行范围。具体字段尚未冻结。
2. **提交证据**：Harness 通过批准的交付流程提交的 branch/ref/commit。AI-PM 负责验证它是否符合 Delivery 合同；SEM 不检查 Git。
3. **本地 Workspace 证据**：Runner 本地 HEAD、未提交 diff、未跟踪文件、dirty 状态等。如业务确实要求这些证据，必须定义采集时点、签名/信任、内容哈希、大小限制、敏感信息过滤和保留策略。

不能把远程 branch/ref 当作本地 Workspace 状态的证明；也不能默认把整个 Workspace 打包上传作为证据。

**建议默认策略：** Git remote/ref/commit 作为交付主证据；本地 Workspace 状态仅在特定验收/诊断场景中按需采集。该建议仍需业务与安全决策。

## 8. 跨层事件与恢复原则

| 场景 | 必须保留的事实 | 禁止推断 |
|---|---|---|
| delivery 重放 | 同一 delivery / binding 的原始处理结果 | 不得创建第二个 Workspace/Process |
| Workspace 准备失败 | 失败阶段、幂等身份、是否留下部分目录 | 不得假设目录一定不存在 |
| Harness 启动前 release | durable stop fence、无延迟启动证明 | 不得让迟到的 start 越过 release |
| Runner 断线 / 重启 | journal、boot/supervisor identity、containment 证据 | 不得把断线当进程退出 |
| Harness 退出 | 精确 process/containment 的正向退出证据 | 不得推断 Delivery 已提交或 Task 完成 |
| MCP 接受 Delivery | AI-PM 交付合同接受事实 | 不得推断进程已退出或 Workspace 已清理 |
| Workspace 清理失败 | cleanup error、保留目录身份、磁盘额度状态 | 不得回滚可信进程退出，也不得误报清理完成 |
| Workspace 删除成功 | 本地目录清理结果 | 不得把它当作进程退出证据 |
| 新业务重试 | 新 Attempt / execution identity | 不得复用旧 execution/workspace 身份绕过 fencing |

## 9. 需要继续保持 OPEN 的决策

以下事项不应由研究文档替 Owner 决定：
1. **Workspace 基数**：Attempt ↔ Workspace 是否严格 1:1；一个 Execution 是否可能产生多个 Workspace（例如显式重建或多仓库 checkout）。
2. **创建时机**：Workspace 是在 SEM binding 后由 Runner 创建，还是 delivery 到达后创建；当前建议 Runner 创建，SEM 只传递 opaque execution/binding identity。
3. **Git checkout 模型**：是否必须使用 Git Worktree；单仓库 checkout 与多仓库组合如何表达。
4. **分支与基线**：branch 命名、base commit 锁定者、push 权限、protected ref、提交回收与冲突策略。
5. **重试语义**：同一 delivery 重放是否复用同一 Workspace；Workspace 损坏/准备失败时何时允许新建实例。
6. **保留策略**：进程退出后保留多久；哪些状态/证据需要人工检查；谁有权触发清理。
7. **未提交内容**：未提交 diff、未跟踪文件、生成物、ignored files 是否保留/采集；秘密与凭据必须默认排除。
8. **清理失败**：磁盘配额、重试、隔离、告警和人工处置；与 SEM 进程槽位释放如何解耦。
9. **多仓库**：一个业务 Attempt 对多个 repositories 时，是一个 Workspace root 下多个 checkout，还是多个独立 Workspace。
10. **证据可信度**：Runner 对本地 HEAD/dirty 状态的 attestation 是否有实际业务价值，何时必须采集。
11. **平台一致性**：Windows 与 Linux 的路径、权限、锁、文件句柄、进程退出后目录删除等差异，哪些是统一 contract，哪些是 platform adapter 行为。

## 10. 推荐推进顺序

建议分阶段，不直接进入实现：
- **阶段 A — 术语和对象关系**：确认 Attempt / Execution / Process / Workspace 的语义及最小关联关系。
- **阶段 B — Workspace 生命周期与失败语义**：确认准备、使用、保留、证据封存、清理的边界；补齐 crash/restart/release race。
- **阶段 C — Git 与多仓库合同**：确认 base commit、branch/ref、Delivery evidence 和本地 workspace evidence 的区别。
- **阶段 D — Windows/Linux 对照审计**：逐项检查实现、journal、测试和差异；形成统一 contract gap list。
- **阶段 E — 独立架构决策与实现任务**：只有 Owner 对 OPEN 项作出选择、SEM/Runner 双边合同完成审查后，才建立正式 DEV-DECISION / DEV-TASK。

## 11. 本轮建议

当前最合理的做法不是给 SEM 增加 Workspace 管理，也不是立即把 Orca Worktree 实现搬入 Runner。

建议先由 Runner 拥有 Workspace 的创建、目录隔离、Git checkout、保留与清理；SEM 只持有基础设施执行身份和 opaque routing 信息；AI-PM / Delivery 持有业务授权、Git 交付合同与验收证据。

这与已确认的责任链一致，也能避免 SEM 同时承担调度、Git、文件系统和 Harness 生命周期。

**状态仍为 Research / Proposed。** 本文不改变任何仓库的实现状态，不新增协议字段，不批准同机多 Harness，也不批准工作目录自动删除策略。

## 12. 清理语义拆分：不能用一个 cleanup 状态代表三种资源

对照 SEM D-05 与两个 Runner 的现有文档后，发现“cleanup”在当前设计中至少覆盖三种不同资源操作。若不拆开，容易产生错误的槽位释放、数据删除或证据丢失。

### 12.1 三类清理

| 清理类别 | 清理对象 | 主要执行者 | 完成证据 | 是否应阻塞执行槽位释放 |
|---|---|---|---|---|
| Process / containment cleanup | Harness、子进程、OS containment unit、临时句柄 | Runner Supervisor / OS adapter | 对精确 process/containment 的正向退出及 containment empty 证据 | **是**，直到进程树已被证明退出；之后可释放计算槽位 |
| Workspace cleanup | checkout、worktree、本地文件、生成物、临时目录 | Runner 本地 Workspace 管理器 | 对确定 Workspace identity/path 的删除或隔离结果 | **通常否**；但应保留独立磁盘/quota 记账与隔离状态 |
| Evidence / journal retention cleanup | Delivery evidence、运行日志、journal、幂等 tombstone、审计材料 | 各自数据权威方；Runner 执行本地日志保留策略 | 各自保留策略的到期与删除记录 | **否**；不能因证据保留而占用 Harness 执行槽位 |

这不是要求立即新增三套状态机，而是要求文档、事件和运维报告明确区分三种结果。

### 12.2 现有文档的语义张力

SEM D-05 §1 将 Workspace 定义为 disposable，并禁止引入 Workspace/worktree backup；§3.2 的 `released` 又要求 process exit/absence 与 cleanup requirements 均已满足；§3.3 则区分 `cleanup_pending`、`cleaned`，并允许 Workspace cleanup failure 保留 disk/quota accounting，而 process slot 在 containment owner 已证明进程树退出时释放。

这几条原则可以兼容，但前提是明确：`released` 中的 cleanup requirements 指哪些必须满足的资源清理条件，而不是笼统要求 Workspace 目录必须删除。否则 §3.2 的状态描述可能与 §3.3、容量释放规则及 D05-55 的失败场景产生歧义。

Windows Runner REWRITE-01 现有设计还明确规定：同一 delivery 重试复用目录，Workspace contents 不由 Runner 删除；只有 admission 拒绝时才 best-effort 删除刚创建的目录。Linux Runner 当前可验证的主要进展是 process/cgroup containment 与 journal 恢复，尚不能视为已经实现统一 Workspace 删除策略。

因此当前不能把“Workspace disposable”解释为“Runner 在 Harness 退出后自动递归删除目录”。Disposable 表示它不是权威持久数据副本、允许按策略回收；不代表删除时机和删除责任已经确定。

### 12.3 建议的权限与责任边界（Proposed）

建议采用“业务保留决定、基础设施执行、Runner 本地落实”的分层：

1. **AI-PM / Delivery** 决定业务证据是否已提交、是否需要补交、是否存在 Review / Changes Requested / 调查保留要求，以及是否发出 Workspace retention hold / release 意图。它不直接访问 Runner 文件系统，也不指定本地路径。
2. **SEM** 负责传递并记录与执行资源有关的 release / hold 指令及其幂等身份；它不检查 Workspace 内容、不判断 Git dirty 状态，也不自行决定业务证据是否足够。
3. **Runner** 是本地目录的唯一实际管理者。它验证进程安全条件、hold 与 evidence prerequisites，执行 Workspace quarantine / cleanup，并记录本地结果。Runner 不得自行推断业务已验收。
4. **Operator** 可以按明确定义的运维权限处置磁盘压力或永久丢失，但强制删除必须留下 actor、reason、scope 和结果审计；不能伪装成正常业务清理。

上述是责任分工建议。是否由 AI-PM 直接发出 hold/release，或由独立 Delivery policy service 形成策略，仍是 OPEN；本轮不指定新 API 或字段。

### 12.4 推荐的 Workspace 删除前置条件

建议 Workspace 进入可删除候选状态前，至少同时满足：

- 精确的 Harness process / containment 已有正向退出或无创建证明；仅有 WSS 断线、超时、stop ACK、PID 不存在均不够。
- 不存在可继续执行的迟到 start；stop/start fencing 已闭合。
- 本地需要交付的 Git ref / commit / Delivery manifest 已提交并获得 durable receipt，或者 AI-PM 明确记录该次执行不要求此类证据。
- 没有尚未解除的业务保留要求，例如待 Review、Changes Requested 后需要检查现场、失败调查或人工取证。
- 所需诊断日志、journal 和审计证据已在各自权威存储中持久化；不能把唯一证据留在即将删除的 Workspace 中。
- 目录身份、归属、路径和删除范围经过校验；不得跟随符号链接或路径重解析删除 Workspace root 之外的内容。
- 清理操作具备幂等性；失败后保留可重试记录和磁盘/quota 记账，不把部分删除报告为完整清理。

如果任何条件未知，应进入保留或隔离，而不是猜测可以删除。此处的“可删除候选”是策略判断，不应直接等同于新的 SEM Execution 状态。

### 12.5 推荐的分离结果

清理完成后，至少应能独立回答以下问题：

- Harness 是否已被证明完全退出？
- 计算执行槽位是否可以释放？
- Workspace 是否完整删除、部分删除、保留，还是隔离？
- 磁盘额度是否仍被该 Workspace 占用？
- Delivery / Review 所需证据是否已持久化？
- Runner journal / dedupe tombstone 是否仍在其保留期内？

这意味着一个合理的最终结果可以是：**Process exited + compute slot released + Workspace retained + evidence preserved**；也可以是 **Process exited + compute slot released + Workspace cleanup failed + disk quota retained**。两者都不应被报告成“所有资源完全清理”。

### 12.6 保留期限不宜先定固定天数

当前没有足够依据设定统一的 1 天、7 天或 30 天 Workspace TTL。建议先区分保留原因，再由策略配置期限：

| 保留原因 | 结束条件 |
|---|---|
| Delivery 尚未可靠提交 | Delivery 被 durable 接受，或 AI-PM 明确放弃该交付 |
| Review / Changes Requested 需要现场 | Review 完成，或人工明确解除现场保留 |
| 失败调查 / 人工诊断 | 调查关闭或授权人员解除保留 |
| 正常完成后的短期恢复窗口 | 经批准的产品/运维保留期限到期 |
| 清理失败 / 磁盘隔离 | 清理重试成功，或 Operator 完成有审计的处置 |

保留期限届满只是允许清理的一个条件，不是无条件删除授权；业务 hold、未封存证据和不确定进程状态优先阻止删除。

## 13. 本轮结论与待决事项

本轮建议将以下内容作为下一版双边合同审查的重点：

1. 明确 SEM `released` 是“执行槽位已释放”还是“该 execution 的所有资源均已完成清理”。如两者不同，必须避免用一个状态名称掩盖两个结果。
2. 将 Process / containment cleanup 与 Workspace cleanup 分开定义；Workspace 删除失败不应自动占用已证明安全的计算槽位，但必须保留磁盘/quota 记账。
3. 明确 Workspace deletion 的业务保留依据来自 AI-PM / Delivery policy，实际文件系统操作只由 Runner 执行；SEM 只传递/记录不透明的控制意图。
4. Windows 当前“不删除 Workspace contents”的行为与 Linux 未来实现都需要纳入同一合同审查，不应以文档建议宣称实现已完成。
5. 先定义证据封存与 hold/release 语义，再讨论 TTL、自动清理、强制清理及其审计要求。

**仍为 Research / Proposed。** 本节没有批准 Workspace 自动删除、固定 TTL、SEM 新状态、新 API、新协议字段或数据库变更。
