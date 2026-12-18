# Runner 清理授权与协议设计 V1 — 提案

- 日期：2026-12-12
- 主任务：DEV-TASK-014
- 状态：待 Owner 评审的草案；不是冻结的线协议或已批准的实施契约
- 输入：DEV-TASK-012 发现报告和 DEV-TASK-013 Workspace 生命周期设计 V1
- 范围：授权生命周期、AI-PM/SEM/Runner 职责、消息语义、拒绝、恢复和测试场景
- 排除：代码变更、API/DB 迁移、协议冻结、物理清理、TTL 策略、部署

## 1. 设计不变量

1. **没有授权，就不能清理。** Runner 不得根据 TTL、磁盘压力、进程退出、Run 终态、目录年龄或本地启发式规则发起删除。
2. **AI-PM 拥有业务授权。** 它评估 Task/Run/审查/证据/保留状态，并针对一个精确资源 generation 和一种操作签发一次性授权。
3. **Runner 负责本地强制执行。** 它验证授权，并在破坏性操作前立即重新检查主机本地事实。它可以拒绝，但不能扩大范围。
4. **SEM 负责协调，不是权威。** SEM 可以承载不透明执行/释放事实并转发请求/结果。它不得签发业务清理授权、选择资源或访问主机路径。
5. **未知即拒绝。** 安全证据缺失、过期、矛盾或不可用时，阻止删除。
6. **授权不是忽略本地安全的命令。** 有效 token 是必要条件，但不是充分条件。
7. **进程释放和 Workspace 清理是两个独立生命周期。** 执行槽释放依赖进程确认为空/fencing 证明；目录删除还有额外门禁。
8. **每台 Computer 一个执行槽保持不变。** 本提案不增加同一主机上的 Harness 并发。
9. **不批准固定 TTL。** 历史 30 天候选暂存值不是清理策略。

## 2. 信任边界与职责

| 参与方 | 可以做 | 不得做 |
|---|---|---|
| AI-PM | 评估业务资格、记录决策、签发/撤销授权、保留/释放资源、消费持久化回执 | 直接删除主机文件；假设进程退出等于 SEM 已释放 |
| SEM | 转发不透明授权引用/请求/结果，提供释放/补偿事实，关联执行 ID | 签发或扩大授权、决定保留策略、将任意路径作为权威 |
| Runner | 验证 token、解析不可变本地资源身份、检查进程/fencing/文件系统/Git 安全、删除精确授权目标、报告回执/拒绝 | 臆造授权、从 TTL/磁盘压力推断权限、删除兄弟/父目录、在 token 范围外重试 |
| MCP/API Gateway | 在调用方范围和审计约束下暴露已授权 AI-PM 操作 | 接受任意路径删除请求或绕过 AI-PM 策略 |
| 操作员 | 审查候选、处理保留锁、批准策略定义的人工门禁 | 手工绕过 Runner 的身份/安全检查 |

具体传输可以是 AI-PM↔Runner 直连，也可以经 SEM 中继；本文有意不冻结拓扑。无论传输如何，授权签发者始终是 AI-PM，最终强制执行点始终是 Runner。

## 3. 资源与操作范围

授权针对不可变资源元组，而不是路径字符串：

- resource_kind：`run_worktree` 或 `runner_execution_directory`；
- resource_id 和 resource_generation；
- 适用时的 project_id/task_id/run_id/attempt_no 关联；
- 适用时的 repository_id 和 Worktree ID；
- runner_id 和 computer_id；
- owner_generation/fencing_token；
- manifest_digest 和文件系统身份预期；
- allowed_operation：精确操作枚举（初始提案为 `delete_resource`）；
- authorization_id、issuer、policy_version、issued_at、not_before、expires_at；
- 唯一 nonce/一次性消费标识；
- 证据快照引用和 reason code；
- 策略要求时的可选人工审批引用。

Token 不得授权路径前缀、通配符、父目录、任意递归删除、其他资源 generation 或不同 Runner/Computer。必须匹配本地 manifest 和文件系统对象身份。规范路径只是定位符，不足以构成授权。

Token 和 manifest 中禁止保存凭据或原始密钥。线协议表示形式（签名 token 或带在线查询的不透明 handle）仍待 Owner 决定；以下安全要求适用于两者。

## 4. 资格与授权生命周期

### 4.1 资格是服务端合取决策

只有全部适用门禁都得到肯定证明，AI-PM 才能签发授权：

1. Task/Run 业务状态允许回收；没有活动或返工 Attempt 引用该资源。
2. 对 SEM-dispatched 执行，释放/补偿已完成，并记录 `sem_released_at`（或获批准的等价字段）。Run 终态本身不够。
3. Runner 已报告进程隔离正向为空，并关闭相关 fencing 边界。
4. 所需交付输出、日志、校验和和证据已持久化且可寻址。
5. 不存在审查、申诉、调查、事件或显式保留锁。
6. Git 状态得到保全：不存在可能丢失的未提交/未跟踪/未推送/未导出工作。Git 状态未知时阻止授权。
7. Resource ID、generation、manifest 和文件系统身份一致。
8. 没有活动依赖/引用仍需要该资源。
9. Policy version 和授权新鲜度有效。
10. 任何要求的人工审批均已存在并可审计。

签发后资格仍可能变化。因此 Runner 必须本地重新验证，AI-PM 必须支持在消费前发出撤销/保留信号。撤销竞态通过原子一次性消费，或删除前立即在线验证状态来处理。

### 4.2 状态机

`Candidate → Evaluating → Eligible → Authorized → Dispatched → Validating → Cleaning → Cleaned`

非成功结果：

- `Held`：业务/审查/证据保留锁。
- `Denied`：一个或多个门禁失败。
- `Expired`：消费前有效期已过。
- `Revoked`：签发方在消费前撤销授权。
- `Refused`：Runner 本地验证失败。
- `CleanupFailed`：删除部分完成/失败，需要重协调。
- `NeedsHuman`：身份或状态存在无法安全解决的歧义。

授权只能使用一次。状态转换必须持久化，并由 authorization_id + resource_generation 关联。即使首次清理失败，已消费授权也不能重放。重试必须重新评估资格并签发新授权。

## 5. 拟议消息契约（逻辑层，尚未冻结线协议）

### 5.1 候选报告：Runner → AI-PM（可由 SEM 中继）

`CleanupCandidateReport`

必需逻辑字段：

- report_id、resource_id、resource_kind、resource_generation；
- runner_id、computer_id、manifest_digest、文件系统身份观察；
- 已观察生命周期状态和最后一次转换；
- 进程隔离状态及证据时间戳；
- Git dirty/untracked/unpushed 观察及其限制（仅 Worktree）；
- 本地容量压力等级及观察时间；
- 可观察到的本地活动引用/租约；
- 拒绝/不确定标记和诊断 correlation ID。

该报告仅供参考，不能触发删除。

### 5.2 授权：AI-PM → Runner（直连或 SEM 中继）

`CleanupAuthorization`

必需逻辑字段：

- authorization_id、issuer_id、policy_version；
- 精确资源元组和允许的操作；
- 目标 runner_id/computer_id；
- resource_generation、owner_generation、fencing_token；
- manifest_digest 和预期文件系统身份；
- evidence_snapshot_ref 和 reason_code；
- issued_at、not_before、expires_at、nonce；
- 必要时的 human_approval_ref；
- 按选定信任设计提供签名或不透明查询 handle。

不允许宽泛路径或 glob 授权。

### 5.3 接受/拒绝：Runner → AI-PM

`CleanupAuthorizationResult`

- authorization_id、resource_id/generation、runner_id/computer_id；
- result：accepted_for_validation / refused / expired / revoked / identity_mismatch；
- refusal_code、安全诊断详情、观察时间戳；
- 本地 manifest/文件系统身份 digest；
- consumed_at 和幂等关联信息。

accepted_for_validation 不代表删除已经开始或完成。

### 5.4 完成回执：Runner → AI-PM（可由 SEM 中继）

`CleanupReceipt`

- authorization_id、resource_id/generation、operation；
- outcome：cleaned / already_absent_verified / cleanup_failed；
- started_at、completed_at；
- 被删除对象身份和父对象身份验证；
- process-empty/fencing 证明引用；
- manifest/tombstone 更新引用；
- 部分失败阶段和可安全重试状态；
- 持久化 Runner journal sequence / receipt digest。

回执是证据，不能替代 AI-PM 状态转换。AI-PM 幂等地协调回执和资源状态。

### 5.5 保留/撤销：AI-PM → Runner（可由 SEM 中继）

`CleanupHoldOrRevoke`

- authorization_id 或 resource_id/generation；
- action：hold / revoke；
- reason_code、issuer、issued_at、sequence/fencing generation。

如果 Runner 知道更新的 hold/revoke，必须拒绝尚未消费的授权。若连接不可用，且无法根据选定 token 模型证明撤销状态，必须 fail closed。协议必须选择有界在线验证，或短期签名授权加必需的撤销通道；此项仍未决。

## 6. 删除前 Runner 即时验证

Runner 必须按顺序检查：

1. 签发方已认证，token/handle 完整性有效。
2. 目标 Runner/Computer 身份精确匹配。
3. 授权时间窗口、policy version 和一次性 nonce 状态。
4. 不存在更新的 hold/revoke，且授权未消费。
5. Resource ID、generation、owner generation 和 fencing token 与 manifest 匹配。
6. Manifest digest 和文件系统对象身份匹配；父对象身份稳定。
7. 解析出的目标恰好是预期资源根目录，不能解析为根、父级、兄弟或外部路径。
8. 不发生 symlink/reparse-point 遍历或替换；在平台能力范围内使用 handle-based 检查防止 TOCTOU。
9. 进程隔离已正向确认为空；没有活动 lease/claim/replay owner。
10. Worktree 保全检查仍然有效：dirty/untracked/unpushed 状态和所有配置的受保护制品均安全。信号不支持或有歧义时拒绝。
11. 证据和所需输出已持久化；本地证据 journal 已 flush。
12. 删除前持久化授权消费和 `Cleaning` 意图。
13. 只删除精确授权对象；不得跟随被替换链接或递归扩大范围。
14. 验证目标不存在且预期父对象完整；持久化 receipt/tombstone。

任一检查失败都必须结构化拒绝且不删除。有效授权不能覆盖本地拒绝。

## 7. 失败、重放与恢复语义

| 场景 | 必需行为 |
|---|---|
| 重复投递授权 | 幂等报告现有状态；绝不执行两次 |
| Generation/fencing token 过期 | 以 stale_identity 拒绝 |
| 授权过期/撤销 | 拒绝；要求重新评估 |
| 成功清理后的重放 | 返回之前的持久化回执；不再删除 |
| 部分失败后的重放 | 返回 CleanupFailed；不隐式重试 |
| 撤销检查期间 Runner 离线 | 除非协议能证明授权仍有效，否则 fail closed |
| SEM 不可用 | 仅当仍能证明授权新鲜度/撤销状态时才可直达或持久队列；否则延期 |
| 进程状态未知 | 拒绝；不释放执行槽或清理 |
| Git 状态 dirty/unpushed | 拒绝；保留并进入 NeedsHuman |
| 路径/reparse-point/symlink 不匹配 | 隔离并拒绝 |
| Manifest 缺失/损坏 | 隔离；不按路径回退 |
| Cleaning 意图持久化前崩溃 | 授权仍未消费，或从持久 journal 重协调 |
| 意图持久化后、删除前崩溃 | 重协调精确对象和 journal；绝不盲目重放 |
| 部分删除期间崩溃 | 标记 CleanupFailed，保留 tombstone/accounting；重协调后需要新授权 |
| 磁盘压力/TTL 到期 | 仅候选报告；绝不授权 |

Runner journal 必须足够持久，使重启后可以区分未开始、已开始、部分删除和完成状态。AI-PM 必须幂等处理重复报告/回执并保留审计链。

## 8. 磁盘压力与调度

磁盘压力仅是观察和优先级信号。

允许：

- 报告容量指标和压力等级；
- 对符合条件的候选资源排序，供操作员关注；
- 请求 AI-PM 按正常策略评估候选；
- 根据单独定义的准入策略暂停新的非必要 provisioning。

禁止：

- 签发授权；
- 绕过审查/证据/脏状态保留锁；
- 删除最旧目录；
- 缩短保留期或授权检查；
- 为避免清理而复用目录。

紧急行为可以拒绝新工作或请求人工干预，但不能静默破坏用户工作。

## 9. Windows/Linux 能力要求

| 能力 | Windows Runner | Linux Runner | 契约要求 |
|---|---|---|---|
| 进程为空 | Job Object/进程隔离证据 | cgroup v2/进程隔离证据 | 正向空状态证明、时间戳和 fencing |
| 路径身份 | 规范路径 + volume/file ID + 父身份 | 规范路径 + device/inode + 父身份 | 路径文本本身不够 |
| 链接替换 | Reparse-point/junction 检查和 handle 操作 | Symlink/mount/bind-mount 检查和 descriptor-relative 操作 | 安全解析不受支持时 fail closed |
| 持久 journal | 适用于 NTFS 的 flush/atomic replace 语义 | fsync/rename/directory durability 语义 | 可从崩溃恢复意图和回执 |
| Git 状态 | Git status + remote divergence 检查 | 相同 | 信号未知/不完整时阻止清理 |
| 删除结果 | 精确对象删除和验证 | 精确对象删除和验证 | 不删除父级/兄弟；必须有回执 |

这是要求矩阵，不代表当前任一 Runner 已实现所有控制。发现基线时 Windows PR #12 仍未合并；Linux mainline 有进程隔离，但没有完整 Workspace 生命周期管理器。

## 10. 审计与可观测性

每次转换记录：

- event_id、时间戳、actor/service 身份、correlation IDs；
- resource_id/kind/generation 和 authorization_id；
- 前一/新状态、policy version 和 reason code；
- 证据引用/digest（不含原始密钥）；
- Runner/Computer 身份和本地检查结果；
- 拒绝码或 receipt digest；
- 幂等/重放关联。

审计必须区分：报告候选、签发授权、投递授权、消费授权、开始删除、验证删除和 AI-PM 接收回执。单一 `cleanup_completed` 布尔值不够。

操作员视图应暴露候选原因、受保护保留锁、最近进程证明、Git 保全状态、授权过期时间、Runner 拒绝原因和部分清理状态。

## 11. 威胁模型摘要

| 威胁 | 缓解措施 |
|---|---|
| 伪造授权 | 已认证签发方、签名/不透明查询、严格 audience |
| 跨资源 confused deputy | 精确 resource ID/generation + runner/computer 绑定 |
| 重放 | 一次性 nonce、持久化消费、幂等回执 |
| 旧所有者删除已重新分配资源 | Owner generation/fencing token |
| TOCTOU/路径替换 | 文件系统对象/父身份、handle-relative 操作、重新验证 |
| 并发 Run/清理竞态 | 独占 claim、fencing、进程正向为空证明、原子转换 |
| SEM 或 Runner 试图绕过策略 | 仅 AI-PM 可签发；Runner 本地检查；SEM 仅中继 |
| 磁盘耗尽导致数据丢失 | 仅报告候选；准入压力与删除分离 |
| 回执丢失/部分完成 | 持久 journal、tombstone、重协调和重试时新授权 |
| 脏工作被破坏 | Git 保全门禁，未知状态由人工保留 |

这是设计级威胁模型，不是安全认证。平台专属安全审查和故障注入测试是实施门禁。

## 12. 实施验收前必需测试场景

1. 没有 token：不能清理。
2. 签发方/签名/audience 错误：拒绝。
3. Runner/Computer/resource ID/generation 错误：拒绝。
4. Token 过期、尚未生效、已撤销或已消费：拒绝。
5. 重复消息/回执：幂等；最多删除一次。
6. Owner generation/fencing token 过旧：拒绝。
7. Run 终态但缺少 SEM release：AI-PM 不签发授权。
8. 进程退出但隔离仍报告成员：Runner 拒绝。
9. 候选报告之后出现审查/事件保留锁：拒绝或撤销授权。
10. Dirty、untracked、ignored 或 unpushed 变更：保留并拒绝。
11. Symlink/reparse-point/junction/mount 替换或父目录替换：拒绝，且不删除目标范围外内容。
12. 目标路径是根、父级、兄弟或资源根之外：拒绝。
13. 在授权消费、Cleaning 意图、首次删除、部分删除、验证和回执持久化前后各阶段崩溃：确定性恢复。
14. Runner 在撤销/保留查询期间离线：按选定 token 模式 fail closed。
15. SEM 延迟、重复或不可用：不得扩大权限；安全延期/重试。
16. 磁盘压力和 TTL 信号：仅报告候选。
17. Worktree 与执行目录 resource kind 混淆：拒绝。
18. Manifest 缺失/损坏或文件系统身份不可用：隔离。
19. 证据 journal 不持久：拒绝。
20. Windows/Linux 等价条件下语义结果一致，并保留平台特定身份凭据。

## 13. 待 Owner 决策

1. **传输拓扑：**AI-PM↔Runner 直连还是经 SEM 中继。建议：保留 AI-PM 为签发者、Runner 为执行者，两种传输都遵循同一逻辑契约。
2. **Token 模型：**自包含签名 token，还是可在线查询的不透明授权 handle。建议：连接可靠时使用带在线消费/撤销的不透明 handle；否则使用短期签名 token 并强制撤销策略。协议冻结前必须决定。
3. **原子消费：**中央 AI-PM/授权服务事务，还是 Runner 持久 nonce journal。建议：签发方一次性消费 + Runner 持久 journal，二者均幂等。
4. **人工审批：**所有清理都要求人工审批，还是仅受保护/有歧义资源要求。建议：明确安全的合格资源不需要普遍人工审批；脏/未知/受保留锁状态必须人工处理；未知始终阻止。
5. **Git 保全证据：**ignored 文件、submodule、LFS、remote divergence 和外部制品的最低检查。建议：定义保守能力等级；不支持的检查意味着保留。
6. **紧急磁盘压力：**是否可独立引入准入限流。建议：可以，作为非破坏性控制；不允许紧急删除。
7. **资源类别：**Repository cache/mirror 是否共用本协议。建议：资源策略分开；本协议首先覆盖 Run Worktree 和 Runner 执行目录。Cache/mirror 清理需要独立依赖和完整性契约。

## 14. 实施门禁

协议冻结或实施前必须满足：

- Owner 接受 DEV-TASK-013 生命周期语义和影响身份/所有权的决策；
- Owner 解决上述七项决策；
- 精确 AI-PM/SEM/Runner 消息所有权和认证模型；
- 对 token、撤销、重放、fencing、文件系统身份、TOCTOU 和崩溃恢复进行独立安全审查；
- Windows 和 Linux 能力缺口关闭并有精确 HEAD 测试；
- §12 故障注入验收矩阵；
- 创建独立实施 Task 并明确激活。

本提案不授权代码、API/DB Schema、线协议、物理清理、TTL、合并、发布或部署。
