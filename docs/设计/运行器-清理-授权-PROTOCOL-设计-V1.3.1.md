# Runner 清理授权与协议设计 V1.3.1——DEV-REVIEW-023 有界修订

- 日期：2026-12-12
- 治理任务：DEV-TASK-014
- 状态：**Owner 已批准的有界设计修订（精确 blob 于 2026-12-12 获批）；尚未冻结协议**
- 设计评审用途上取代：V1.2；DEV-DECISION-PACKAGE-006 已于 2026-12-12 获批，解决全部 13 项 Owner 设计选择
- 输入：DEV-TASK-012 发现报告及 DEV-TASK-013 Workspace 生命周期设计 V1
- 范围：授权生命周期、AI-PM/SEM/Runner 职责、消息语义、拒绝、恢复及测试场景
- 排除：代码变更、API/DB 迁移、协议冻结、物理清理、TTL 策略、部署

## 1. 设计不变量

1. **没有授权，不得清理。** Runner 不得因 TTL、磁盘压力、进程退出、Run 终态、目录年龄或本地启发式规则发起删除。
2. **AI-PM 拥有业务授权权。** AI-PM 评估 Task/Run/Review/证据/保留状态，并针对一个精确资源代际和一种操作签发一次性授权。
3. **Runner 负责本地强制执行。** Runner 校验授权，并在破坏性操作前立即重新检查主机本地事实。它可以拒绝，但不能扩大范围。
4. **SEM 是协调层，不是授权方。** SEM 可以传递不透明的执行/释放事实并中继请求/结果；不得签发业务清理授权、选择资源或访问主机路径。
5. **未知即拒绝。** 安全证据缺失、过期、矛盾或不可用时，必须阻止删除。
6. **授权不等于忽略本地安全检查的命令。** 有效 token 是必要条件，但不是充分条件。
7. **进程释放与工作区清理是两个独立生命周期。** Slot 释放以正向证明进程为空/隔离边界已封闭为条件；目录删除还需满足额外门禁。
8. **每台 Computer 一个执行 Slot** 的规则保持不变。本提案不增加同一主机上的 Harness 并发。
9. **尚未批准固定 TTL。** 历史上的 30 天候选暂存值不是清理策略。

## 2. 信任边界与职责

| 参与方 | 可以做 | 不得做 |
|---|---|---|
| AI-PM | 评估业务资格；记录决策；签发/撤销授权；持有/释放资源；消费持久化回执 | 直接删除主机文件；假定进程退出等于 SEM 已释放 |
| SEM | 中继不透明授权引用/请求/结果；提供释放/补偿事实；关联执行 ID | 签发或扩大授权；决定保留策略；将任意路径作为权限依据 |
| Runner | 校验 token；解析不可变本地资源身份；检查进程/隔离/文件系统/Git 安全；删除精确授权目标；报告回执/拒绝 | 自行创造授权；从 TTL/磁盘压力推断许可；删除兄弟项/父目录；在 token 范围外重试 |
| MCP/API gateway | 在调用者作用域和审计约束下暴露已授权的 AI-PM 操作 | 接受任意路径删除请求或绕过 AI-PM 策略 |
| Operator | 审查候选项、处理 hold、批准策略定义的人类门禁 | 手动绕过 Runner 的身份/安全检查 |

确切传输方式可以是 AI-PM↔Runner 直连，也可以经 SEM 中继。此处刻意不冻结拓扑。无论传输方式如何，授权签发方始终是 AI-PM，最终强制执行点始终是 Runner。

## 3. 资源与操作范围

授权针对不可变资源元组，而不是路径字符串：

- resource_kind：`run_worktree` 或 `runner_execution_directory`；
- resource_id 和 resource_generation；
- 适用时的 project_id/task_id/run_id/attempt_no 关联信息；
- 适用时的 repository_id 和 Worktree ID；
- runner_id 和 computer_id；
- owner_generation/fencing_token；
- manifest_digest 和文件系统身份预期；
- allowed_operation：精确操作枚举（初始提案：`delete_resource`）；
- authorization_id、issuer、policy_version、issued_at、not_before、expires_at；
- 唯一 nonce/一次性消费标识；
- evidence snapshot 引用和 reason code；
- 策略要求时的可选 human approval 引用。

Token 不得授权路径前缀、通配符、父目录、任意递归删除、其他资源代际或不同 Runner/Computer。必须匹配本地 manifest 和文件系统对象身份。规范路径只是定位符，本身不足以构成授权。

Token 和 manifest 中禁止包含凭据及原始 secret。wire 表示方式（签名 token，或通过在线查询取得授权的不透明 handle）仍由 Owner 决定；以下安全要求适用于两种方式。

## 4. 资格与授权生命周期

### 4.1 资格必须由服务端进行合取判定

只有所有适用门禁均得到肯定确认时，AI-PM 才能签发授权：

1. Task/Run 业务状态允许回收；没有活动中或返工中的 attempt 引用该资源。
2. 对 SEM 分发的执行，必须存在 OR-03 定义的、独立且权威的 SEM release-completion evidence projection，并且该证据对精确 release operation 有效。旧的 `sem_released_at` 仅记录 Platform release-request disposition，**不得**满足此门禁。Run 终态、API `Ok`、NotFound、HTTP 202、transport ACK 或仅接受请求，均不足以证明释放完成。
3. Runner 已报告进程隔离容器为空的正向证据，并关闭相关 fencing 边界。
4. 所需交付输出、日志、校验和及证据已持久化且可寻址。
5. 不存在 Review、申诉、调查、事件或显式保留 hold。
6. Git 状态和拓扑必须按照声明的能力得到保全：覆盖 tracked/staged/unstaged/untracked/ignored 内容、嵌套仓库、submodules、LFS、本地未推送提交、远端分歧、stash 条目及 stash reflog、仅存在于 reflog 的对象/悬空对象、进行中的 merge/rebase/bisect 状态、Worktree 管理元数据，以及共享 object-database/ref 位置。任何未被能力声明明确覆盖的 Git 内部状态或拓扑均视为 unknown，**必须保留**。干净的 `git status` 不构成充分证据。
7. Resource ID、代际、manifest 和文件系统身份证据一致。
8. 不存在仍依赖/引用该资源的活动依赖。
9. Policy version 和授权时效均为当前有效。
10. 策略要求的任何人工审批均已完成且可审计。

签发后资格仍可能变化。因此 Runner 必须在本地重新验证，AI-PM 必须支持消费前的撤销/hold 信号。撤销竞争通过原子一次性消费，或在删除前立即在线校验状态来处理。

### 4.2 状态机

`Candidate → Evaluating → Eligible → Authorized → Dispatched → Validating → Cleaning → Cleaned`

非成功结果：

- `Held`：存在业务/Review/evidence hold。
- `Denied`：一个或多个门禁未通过。
- `Expired`：消费前有效期已过。
- `Revoked`：签发方在消费前使授权失效。
- `Refused`：Runner 本地校验失败。
- `CleanupFailed`：删除部分失败或失败；需要协调恢复。
- `NeedsHuman`：身份或状态歧义无法安全解决。

授权只能使用一次。状态转换必须持久化，并通过 authorization_id 和 resource_generation 关联。已消费授权不得重放，即使原清理失败也不例外。重试必须重新评估资格并签发新授权。

## 5. 拟议消息契约（逻辑契约，尚未冻结 wire 格式）

### 5.1 候选资源报告：Runner → AI-PM（可选经 SEM 中继）

`CleanupCandidateReport`

必要逻辑字段：

- report_id、resource_id、resource_kind、resource_generation；
- runner_id、computer_id、manifest_digest、文件系统身份观察结果；
- 观察到的生命周期状态及最近一次转换；
- 进程隔离状态及证据时间戳；
- Git 保全观察结果及能力覆盖范围（仅 Worktree 适用），包括 stash/reflog/进行中操作状态和仓库拓扑；
- 本地容量压力等级及观察时间戳；
- 可观察到的本地活动引用/租约；
- 拒绝/不确定标记和诊断关联 ID。

该报告仅供参考，不能触发删除。

### 5.2 授权：AI-PM → Runner（直连或经 SEM 中继）

`CleanupAuthorization`

必要逻辑字段：

- authorization_id、issuer_id、policy_version；
- 精确资源元组及允许的操作；
- 目标 runner_id/computer_id；
- resource_generation、owner_generation 和 fencing_token；
- manifest_digest 和预期文件系统身份；
- evidence_snapshot_ref 和 reason_code；
- issued_at、not_before、expires_at、nonce；
- 策略要求时的 human_approval_ref；
- 按选定信任设计提供 signature 或不透明查询 handle。

不允许授予宽泛路径或 glob 权限。

### 5.3 接受/拒绝：Runner → AI-PM

`CleanupAuthorizationResult`

- authorization_id、resource_id/generation、runner_id/computer_id；
- result：accepted_for_validation / refused / expired / revoked / identity_mismatch；
- refusal_code、安全诊断细节、观察时间戳；
- 本地 manifest/文件系统身份摘要；
- consumed_at 和幂等关联信息。

接受验证不代表删除已经开始或完成。

### 5.4 完成回执：Runner → AI-PM（可选经 SEM 中继）

`CleanupReceipt`

- authorization_id、resource_id/generation、operation；
- outcome：cleaned / already_absent_verified / cleanup_failed；
- started_at、completed_at；
- 目标不存在的验证结果及预期父对象身份未变化的证明；
- 进程为空/fencing 证明引用；
- manifest/tombstone 更新引用；
- 部分失败阶段及是否可安全重试；
- 持久化 Runner journal 序列号/回执摘要。

回执是证据，不能替代 AI-PM 状态转换。AI-PM 必须幂等地协调回执与资源状态。

### 5.5 Hold/撤销：AI-PM → Runner（可选经 SEM 中继）

`CleanupHoldOrRevoke`

- authorization_id 或 resource_id/generation；
- action：hold / revoke；
- reason_code、issuer、issued_at、sequence/fencing generation。

若 Runner 已知更新的 hold/revoke，则必须拒绝尚未消费的授权。Owner 已批准的 V1 token 模型要求在线向签发方查询/消费；若签发方/消费权威或当前撤销状态不可用，则必须 fail closed。V1 不批准离线签名 token 回退方式。

## 6. 删除前即时执行的 Runner 校验

Runner 必须按以下顺序检查：

1. 签发方已认证，token/handle 完整性有效。
2. 目标 Runner/Computer 身份精确匹配。
3. 授权时间窗口、policy version 和一次性 nonce 状态有效。
4. 不存在更新的 hold/revoke；授权此前未被消费。
5. Resource ID、代际、owner generation 和 fencing token 与 manifest 匹配。
6. Manifest digest 和文件系统对象身份匹配；父对象身份稳定。
7. 解析出的目标恰好是预期资源根目录，不能解析为根目录、父目录、兄弟目录或外部路径。
8. 不存在符号链接/reparse-point 遍历或替换。平台特定的 handle/descriptor-relative 检查必须满足 §J、§K 和 §P；若所需原语或证明不受支持/不可用，则拒绝并保留。
9. 进程隔离容器已被正向证明为空；不存在活动租约/claim/replay owner。
10. Worktree 保全检查仍然有效：dirty/untracked/unpushed 状态和所有配置的受保护产物均安全。若信号不受支持或有歧义，则拒绝。
11. 证据和必需输出已持久化；本地证据 journal 已 flush。
12. 删除前持久化授权消费和 `Cleaning` 意图。
13. 只删除精确授权对象；不得跟随被替换的链接，也不得扩大递归范围。
14. 验证目标不存在且预期父对象完整；持久化 receipt/tombstone。

任何检查失败都必须返回结构化拒绝，且不得删除。有效授权永远不能覆盖本地拒绝。

## 7. 失败、重放与恢复语义

| 场景 | 必需行为 |
|---|---|
| 重复投递授权 | 幂等返回现有状态；绝不执行两次 |
| 代际/fencing token 过期 | 以 stale_identity 拒绝 |
| 授权已过期/撤销 | 拒绝；要求重新评估 |
| 清理成功后重放 | 返回此前持久化的 receipt；不执行第二次删除 |
| 部分失败后重放 | 返回 CleanupFailed 状态；不隐式重试 |
| Runner 离线，无法检查撤销 | 除非所选协议能证明授权仍有效，否则 fail closed |
| SEM 不可用 | 只有在仍能证明授权时效/撤销状态的情况下，才可直投或使用持久队列；否则延后 |
| 进程状态未知 | 拒绝；不得释放 Slot 或清理 |
| Git 状态 dirty/unpushed | 拒绝；保留并进入 NeedsHuman |
| 路径/reparse-point/符号链接不匹配 | 隔离并拒绝 |
| Manifest 缺失/损坏 | 隔离；不得回退到仅按路径操作 |
| Cleaning 意图持久化前崩溃 | 授权仍未消费，或依据持久 journal 协调状态 |
| 意图持久化后、删除前崩溃 | 协调精确对象和 journal；绝不盲目重放 |
| 部分删除期间崩溃 | 标记 CleanupFailed，保留 tombstone/记账；协调后必须签发新授权 |
| 磁盘压力/TTL 到期 | 只能报告候选项；永远不能授权 |

Runner journal 必须足够持久，以便重启后区分尚未开始、已开始、部分删除和已完成结果。AI-PM 必须幂等处理重复报告/回执并保留审计轨迹。

## 8. 磁盘压力与调度

磁盘压力只是观察和优先级信号。

允许：

- 报告容量指标和压力等级；
- 对符合资格的候选项排序，供 Operator 关注；
- 请求 AI-PM 按正常策略评估候选项；
- 根据单独定义的准入策略，暂停非必要的新资源供给。

禁止：

- 签发授权；
- 绕过 Review/evidence/dirty-state hold；
- 删除最旧目录；
- 缩短保留期或授权检查；
- 为避免清理而复用目录。

紧急行为可以拒绝新工作或请求人工介入，但不得静默销毁用户工作。

## 9. Windows/Linux 能力要求

| 能力 | Windows Runner | Linux Runner | 契约要求 |
|---|---|---|---|
| 进程为空证明 | Job Object/进程隔离证据 | cgroup v2/进程隔离证据 | 正向空状态证明、时间戳和 fencing |
| 路径身份 | 规范路径加 volume/file ID 和父对象身份 | 规范路径加 device/inode 和父对象身份 | 仅路径文本不足 |
| 链接替换 | Reparse-point/junction 检查及基于 handle 的操作 | 符号链接/mount/bind-mount 检查及相对 descriptor 的操作 | 不支持安全解析时 fail closed |
| 持久 journal | 适用于 NTFS 的 flush/原子替换语义 | fsync/rename/目录持久性语义 | 崩溃后可恢复的意图和回执 |
| Git 状态 | Git status 加远端分歧检查 | 相同 | 信号未知或不完整时阻止清理 |
| 删除结果 | 精确删除对象并验证 | 精确删除对象并验证 | 不删除父/兄弟对象；必须有回执 |

这是能力要求矩阵，并非声称当前任一 Runner 已实现全部控制。发现基线时 Windows PR #12 尚未合并；Linux 主线已有进程隔离，但没有完整 Workspace 生命周期管理器。

## 10. 审计与可观测性

每次状态转换都记录：

- event_id、timestamp、actor/service identity、correlation IDs；
- resource_id/kind/generation 和 authorization_id；
- previous/new state、policy version 和 reason code；
- evidence 引用/摘要（不记录原始 secret）；
- Runner/Computer 身份和本地检查结果；
- refusal code 或 receipt digest；
- 幂等/重放关联信息。

审计必须区分：报告候选项、签发授权、投递授权、消费授权、开始删除、验证删除、AI-PM 接受回执。单一的 `cleanup_completed` 布尔值不足以表达这些阶段。

Operator 视图应展示候选原因、受保护 hold、最近一次进程证明、Git 保全状态、授权过期时间、Runner 拒绝原因和部分清理状态。

## 11. 威胁模型摘要

| 威胁 | 缓解措施 |
|---|---|
| 伪造授权 | 已认证签发方、签名/不透明查询、严格 audience |
| 跨资源 confused deputy | 精确 Resource ID/代际 + Runner/Computer 绑定 |
| 重放 | 一次性 nonce、持久消费记录、幂等 receipt |
| 旧 owner 删除已重新分配的资源 | Owner generation/fencing token |
| TOCTOU/路径替换 | 文件系统对象/父对象身份、基于 handle 的相对操作、重新验证 |
| 并发 Run/清理竞争 | 独占 claim、fencing、进程为空正向证明、原子转换 |
| SEM 或 Runner 被攻陷并试图绕过策略 | 仅 AI-PM 可签发；Runner 本地检查；SEM 仅中继 |
| 磁盘耗尽导致数据丢失 | 仅报告候选项；准入压力与删除分离 |
| 回执丢失/部分回执 | 持久 journal、tombstone、协调恢复及重试时新授权 |
| dirty work 被销毁 | Git 保全门禁；状态未知时由人工 hold |

这是设计级威胁模型，不是安全认证。平台专项安全审查和故障注入测试是实施门禁。

## 12. 实施验收前必需的测试场景

1. 无 token：不可能清理。
2. 错误 issuer/signature/audience：拒绝。
3. 错误 Runner/Computer/resource ID/代际：拒绝。
4. token 已过期、尚未生效、已撤销或已消费：拒绝。
5. 重复消息/回执：幂等；最多删除一次。
6. 旧 owner generation/fencing token：拒绝。
7. Run 已终态但 SEM release 缺失：AI-PM 不签发授权。
8. 进程退出但隔离容器仍报告有成员：Runner 拒绝。
9. 候选报告后出现 Review/incident hold：拒绝或撤销授权。
10. dirty、untracked、ignored 或 unpushed 变更：保留并拒绝。
11. 符号链接/reparse-point/junction/mount 替换及父对象替换：拒绝，且不得删除目标范围外对象。
12. 目标路径是根目录、父目录、兄弟目录或资源根目录之外：拒绝。
13. 在授权消费、Cleaning 意图、首次删除、部分删除、验证和回执持久化前后各阶段崩溃：确定性恢复。
14. Runner 离线，无法查询撤销/hold：按所选 token 模式 fail closed。
15. SEM 延迟、重复投递或不可用：不得扩大授权；安全延期/重试。
16. 磁盘压力和 TTL 信号：仅报告候选项。
17. Worktree 与 execution-directory resource kind 混淆：拒绝。
18. Manifest 缺失/损坏或文件系统身份不可用：隔离。
19. Evidence journal 未持久化：拒绝。
20. Windows/Linux 对等性：等价条件下语义结果相同，身份证据可因平台而异。

## 13. Owner 决策（已由 DEV-DECISION-PACKAGE-006 解决）

1. **传输拓扑——已批准：**SEM 是 AI-PM 与 Runner 之间的常规中继，位于与传输方式无关的逻辑契约之后。任何直连回退都必须保留相同的签发方身份、授权状态和审计关联。
2. **Token 模型——已批准：**使用不透明授权 handle，在线查询签发方并原子消费。V1 不批准离线签名 token 回退；签发方不可用意味着不得启动新的破坏性工作。
3. **原子消费——已批准：**AI-PM 签发方侧事务是全局线性化点，并结合 Runner 持久化 Prepared/consume journal；两端都必须幂等。
4. **人工审批边界——已批准：**常规且符合资格的清理不要求普遍人工审批；业务例外和受保护工作处置必须有可审计的人类决策。人工审批不能覆盖技术安全未知状态，也不能覆盖身份/进程/文件系统/清单证明失败。
5. **Git 保全证据——已批准：**按资源类别/平台声明保守能力等级；不支持或未知的检查意味着保留。证据覆盖 tracked/staged 变更、untracked/ignored 内容、submodules、LFS、远端分歧和外部产物。
6. **磁盘压力——已批准：**允许独立实施准入限流；磁盘压力绝不授权删除，也不改变保留策略。
7. **资源类别——已批准：**V1 仅覆盖 Run Worktree 和 Runner execution directory；Repository cache/mirror 排除在外，需要独立策略和授权。

Owner 还于 2026-12-12 批准 DEV-TASK-013 的六项上游生命周期决策及跨任务一致性规则。获批决策包是权威决策记录。上述批准解决设计选择，但不冻结 wire format/API/数据库 Schema/传输实现，也不授权代码、测试、主机操作、物理清理、合并、发布或部署。

## 14. 实施门禁

实施或协议冻结前必须完成：

- Owner 接受 DEV-TASK-013 生命周期语义及影响身份/所有权的决策；
- Owner 解决上述七项决策；
- 明确 AI-PM/SEM/Runner 消息所有权和认证模型；
- 对 token、撤销、重放、fencing、文件系统身份、TOCTOU 和崩溃恢复进行独立安全审查；
- 通过精确 HEAD 测试补齐 Windows 和 Linux 能力差距；
- 完成 §12 故障注入验收矩阵；
- 创建独立实施 Task 并明确授权激活。

本提案不授权任何代码、API/DB Schema、wire protocol、物理清理、TTL、合并、发布或部署。

---

# V1.1 规范性整改修订

以下修订针对 DEV-REVIEW-017 的 F-1 至 F-6 发现。它们取代上文 §§4–7、11–13 中任何冲突措辞。V1 中未修改的章节继续适用。本文件仍是设计提案：不冻结 wire format，不选择传输拓扑或 token 表示方式，不批准 DEV-TASK-013 尚待决定的生命周期选项，也不授权实施。

## A. F-1——授权消费与撤销的线性化

### A.1 权威消费转换

权威线性化点是 AI-PM 授权权威（或明确指定的事务型授权服务）中的**单次原子消费操作**。它必须基于最新已提交状态原子验证：

- 授权存在、已签发、未过期且此前未消费；
- 精确 resource ID、kind、generation、owner generation、Runner 和 Computer 均匹配；
- 不存在序列号晚于授权资格快照的 hold 或撤销；
- 同一 resource generation 没有其他已消费或活动中的清理授权；
- policy version 和必需业务审批仍然有效。

任何检查失败，消费都必须失败，且不得将授权改为 Consumed。在该事务之前提交的 hold/revoke 优先。这是唯一的全局排序点；本地 Runner 时间戳或消息到达顺序不能覆盖它。

### A.2 Runner 必需的 prepare/consume 顺序

1. Runner 为精确 resource generation 和 fencing token 获取本地独占清理 claim。若已有其他本地 claim，则拒绝。
2. Runner 完成本地所有预检，并持久化写入 `Prepared` journal 记录，其中包含 authorization ID、资源元组、manifest digest、文件系统身份、claim/fencing 数据和预检证据摘要。此时不得删除，也不得执行破坏性 rename。
3. Runner 请求 AI-PM 原子消费，并将请求绑定到 Prepared journal 的身份/摘要以及自身 Runner/Computer 身份。
4. AI-PM 原子地将 `Authorized → Consumed`，并返回绑定到该精确 Prepared 记录的持久化 consume receipt。同一授权、同一 prepared digest 的重复消费请求返回同一 receipt；不同 digest 或 claimant 必须被拒绝。
5. Runner 在首次破坏性文件系统操作之前，持久化记录 consume receipt 和 `CleaningIntent`。
6. Runner 使用受支持的 handle/descriptor-relative 操作进行最后一次本地身份/进程/内容检查，然后只删除精确授权资源，并持久化验证结果/receipt。

Consume receipt 是一个范围有限、针对精确资源的执行许可。AI-PM 一旦提交 `Consumed`，之后的 hold/revoke 不能追溯取消该执行中的许可。后续 hold 适用于任何新授权和其他资源。Runner 仍必须在本地安全检查失败时拒绝；消费不会覆盖本地强制检查。此规则避免假装远程 revoke 与文件系统 unlink 能组成一个原子事务。

### A.3 崩溃与恢复规则

- AI-PM consume 提交前崩溃：授权仍未消费；Runner 只能使用同一条持久化 Prepared 记录重试同一消费请求。
- consume 提交后、Runner 记录 consume receipt 前崩溃：重启后 Runner 使用同一 authorization ID 和 prepared digest 查询 AI-PM。AI-PM 仅向同一 Runner/Computer claimant 返回原 receipt。只有持久化 Prepared 记录及所有当前本地检查仍匹配时，Runner 才能继续。
- `CleaningIntent` 后、首次删除前崩溃：协调同一授权和精确目标。只能作为与 journal 关联的续作继续；不得创建第二个独立清理尝试。
- 部分删除期间/之后崩溃：将授权终结为 `CleanupFailed`；协调 manifest 和文件系统。后续任何破坏性尝试都必须重新评估资格并签发新授权。
- Prepared 记录缺失/损坏、claimant/digest 不匹配、消费状态不确定，或权威消费状态不可用：拒绝并保留。不得本地猜测，也不得回退到仅签名 token 模式。

恢复续作不算第二次授权使用：它是同一个唯一标识的操作，绑定同一条持久化 Prepared 记录和 AI-PM consume receipt。Journal 必须阻止两个并发续作。

### A.4 Token 表示仍由 Owner 决定

自包含签名 token 与不透明 handle 仍是待决选择。无论采用哪种表示，**原子消费必须在线执行且以签发方为权威**。仅有签名 token 无法证明未被重放或当前撤销状态。若 AI-PM consume authority 不可用，则不得启动新的破坏性工作。

## B. F-2——资源内容清单与保全

资源根目录身份检查不能证明其后代内容都可丢弃。两种受支持的资源类型都必须具有完整、持久化、绑定代际的内容 manifest。

Manifest 必须枚举以下内容，或以密码学方式承诺完整枚举器的结果：

- 每一个后代条目及对象身份（包括目录和文件）；
- 内容类别、创建者/所有者、生命周期 owner 和处置方式（删除、保留/导出或禁止/未知）；
- 嵌套仓库和 Git 元数据、ignored/untracked 文件、submodules 和 LFS 内容；
- 生成产物、日志、交付产物和外部产物引用；
- 符号链接/reparse points、junctions、mount/bind-mount/volume 边界、硬链接及其他别名关系；
- 用于检测盘点与删除之间对象替换的文件身份、父对象身份及相关元数据。

规则：

1. `run_worktree`：仅 Git clean 不够。Untracked/ignored 内容、嵌套仓库、submodules、LFS 和远端分歧都必须由声明的保全能力覆盖。任何未被明确证明已保全/导出或可丢弃的内容，都必须阻止清理。
2. `runner_execution_directory`：每个后代对象都必须由 Runner 管理并明确分类为可丢弃，或独立保全/导出并排除在删除范围之外。用户创建、未知、被外部引用或未分类的内容会阻止整个目录删除。
3. Manifest 必须对精确资源代际完整，并绑定文件系统身份。扫描不完整、条目不可访问、对象类型不受支持、目录树发生变化或 digest 不匹配，均必须硬性拒绝。
4. 普通资源删除不得遍历或递归删除 mount point、bind mount、volume 边界、符号链接/reparse points、junctions 或硬链接别名，也不得跨越这些边界。不支持安全处理时必须保留/拒绝。
5. 破坏性操作开始前，Runner 重新验证 manifest 和对象身份。删除算法必须相对于已验证的目录 handle/descriptor 执行，不得跟随链接或跨越 mount 边界。
6. 不包含完整后代清单的 root manifest digest 不能作为充分证据。

在某资源类别具备经过证明的内容 manifest 能力之前，该类别不符合自动清理资格。这并不决定 Repository cache/mirror 是否纳入 V1；资源类别 Owner 决策仍保持开放。

## C. F-3——资源已经不存在时的精确语义

仅当持久化 Runner journal/tombstone 证明**同一个 authorization ID、resource ID 和 generation**此前已进入持久化的 `CleaningIntent`（或更后阶段），且该精确目标已在该操作中验证为不存在时，才允许使用 `already_absent_verified`。

若在存在匹配的持久化 intent 之前目标就已不存在，或只有路径字符串匹配，Runner 不得报告清理成功。它应返回 `identity_mismatch` 或 `reconciliation_required`，保留父对象/tombstone 证据并请求协调。父对象身份和代际 tombstone 也必须匹配。意外消失不等于成功。

## D. F-4——隔离默认仅为逻辑状态

`Quarantined` 表示该资源代际被标记为不可复用、不可 claim、不可清理，等待调查。它只是控制平面/journal 状态，不意味着 rename、move、chmod、archive、mount 或任何其他文件系统变更。

任何物理隔离或迁移都是独立操作，必须具有自己的资源身份、精确范围、授权、本地安全检查、journal 和恢复契约。普通清理授权不包含隔离变更的权限。

## E. F-5——人工决策不能覆盖缺失的安全证据

必须区分以下三类：

- **业务 hold：**只能由授权业务 owner 按经过审计的策略解除。解除 hold 会触发重新评估资格；不会直接授权删除。
- **保全决策：**dirty/untracked/unpushed/用户创建的工作必须通过可审计流程导出、接受或以其他方式明确解决。解决后重新生成 manifest，并重新评估资格。
- **不可覆盖的安全未知状态：**进程是否为空、fencing、资源/文件系统身份、内容清单完整性、journal 缺失/损坏、不支持安全路径操作或本地证据矛盾等未知状态，始终禁止清理。任何人工审批或紧急标志都不能把 unknown 变成 true。

人工审批引用仅证明必需的业务决策已发生；它绝不是绕过 Runner 检查的通用开关。

## F. F-6——独占 claim 与完整状态转换

每个 resource generation 最多只能有一个活动清理授权/claim。AI-PM 按 resource ID + generation 串行化授权签发和原子消费。Runner 还必须使用 owner generation 和 fencing token 持有本地独占 claim。旧 claimant 在资源重新分配后不得删除资源。

逻辑转换：

`Candidate → Evaluating → Eligible → Authorized → Dispatched → Prepared → Consumed → Cleaning → Cleaned`

终态或旁路状态：

- `Denied`：授权前资格评估失败。
- `Held`：存在业务 hold；不得消费授权。
- `Revoked` / `Expired`：授权在消费前失效或过期。
- `Refused`：Runner 本地校验/预检失败；破坏性操作尚未开始。
- `NeedsHuman`：需要人工决策的保全/业务歧义；安全未知状态仍不可覆盖。
- `Quarantined`：等待调查的逻辑不可复用状态。
- `CleanupFailed`：破坏性操作已开始但未完成/验证；需要协调恢复。

转换规则：

1. 原子消费前发生 hold/revoke，会阻止消费，因而阻止破坏性操作开始。
2. 原子消费后，精确许可处于执行中，不会被追溯撤销；后续 hold 会阻止未来授权。Runner 本地安全拒绝仍具有权威性。
3. 每个 resource generation 只能消费一个授权。竞争授权必须被拒绝/失效。
4. 若本地安全拒绝发生在原子消费前，`Refused` 不消费授权。若消费后、本地安全状态发生变化，则将该授权终结为带有已消费许可的拒绝状态，并要求协调恢复及新授权；绝不能将其用于第二次尝试。
5. `CleanupFailed` 始终要求先协调恢复，并在下一次破坏性尝试前取得新授权。
6. `Cleaned` 必须以已验证的目标不存在和持久化 receipt/tombstone 为条件。重复消息返回既有状态/receipt，不执行新的删除。

## G. 附加验收测试

在 V1 场景矩阵中增加：

21. 原子消费前一刻提交 hold/revoke：消费失败，删除不开始。
22. 原子消费后一刻提交 hold/revoke：当前精确许可仍在限定范围内执行；后续授权被阻止。
23. 两个授权请求竞争同一 resource generation：最多一个能够被消费。
24. AI-PM consume 提交后、Runner 持久化 receipt 前崩溃：相同 prepared claimant 恢复原 receipt；不同 claimant/digest 被拒绝。
25. 在 Prepared → Consumed → CleaningIntent 的每一步崩溃：不得产生重复的独立破坏性尝试。
26. Execution directory 包含 ignored/untracked/用户创建/未分类内容：拒绝整个资源清理。
27. Manifest 扫描遇到不可访问的后代、mount 边界、链接、硬链接别名或目录树变更：拒绝，且不跨越边界。
28. 目标不存在但没有匹配的持久化 CleaningIntent/tombstone：不得报告清理成功。
29. Quarantine 请求：只改变逻辑状态，不发生文件系统变更。
30. 提供人工审批，但进程/文件系统/内容证据仍未知：仍然拒绝清理。
31. 两个 Runner 或过期 owner generation 竞争同一资源：只有当前 fencing claimant 可以继续。
32. 已消费许可在破坏性操作开始前遇到本地安全状态变化：Runner 拒绝；许可终结且不可复用。

## H. 保留待决的 Owner 决策

以下事项仍保持开放，不因本次整改而被默认为已决定：

1. 传输拓扑（AI-PM↔Runner 直连或 SEM 中继）。
2. Token 表示方式（签名 token 或不透明 handle），但必须满足 §A 中强制的在线原子消费语义。
3. 对其他条件均明确且符合资格的清理，是否要求人工审批（本提案不假定普遍要求人工审批）。
4. Git 保全能力等级及 ignored files、submodules、LFS、远端分歧和外部产物的最低证据。
5. 是否独立允许紧急准入限流；它绝不授权删除。
6. 是否纳入其他资源类别（Repository cache/mirror）；没有完整盘点能力的类别仍禁用自动清理。
7. DEV-TASK-013 生命周期和身份选择仍是提案，须单独接受。

此前“中央消费还是 Runner journal”的选项不再是开放的替代方案：提议契约要求签发方权威的原子消费，加上 Runner 持久化 Prepared/consume/cleanup journal。这是安全要求，不是 wire format 选择。

## I. V1.1 评审门禁

V1.1 提交第二轮独立评审，专门针对 DEV-REVIEW-017 F-1…F-6。本文不自我认证为 PASS。本修订不授权实施、协议冻结、主机操作或物理清理。


---

# V1.2 规范性整改修订——DEV-REVIEW-018 F-7…F-9

- 修订日期：2026-12-12
- 状态：评审整改提案；尚未批准、冻结或授权实施。
- 已评审发现：DEV-REVIEW-018 F-7（P1）、F-8（P1）、F-9（P2）。
- 以下修订取代 V1/V1.1 中与之冲突的陈述。未修改条款继续适用。本修订更严格时，以更严格规则为准。

## J. F-7——从最终盘点到删除期间排除所有变更

### J.1 安全不变量

已接受的后代 manifest 必须在整个破坏性操作期间持续有效，而不只是扫描时有效。从最终 manifest 验证开始，直到最终删除和验证完成，除获授权的 Runner 清理操作外，任何参与方都不得创建、删除、重命名、替换、重新链接或修改任何后代对象或相关父目录条目。

本地 cleanup claim 本身不是文件系统变更屏障。进程隔离容器为空，也不能证明无关主机进程或用户会话无法写入目录树。

### J.2 必需的资源能力边界

只有在 Runner 管理的、每资源独立安全边界下创建的资源才符合自动清理资格，并且必须具备以下全部属性：

1. 资源根目录和父目录身份在资源创建时记录，并绑定到资源代际。
2. 访问权限仅授予 Runner service identity 和明确分配的 execution identity。其他用户、交互式会话和无关服务均无权读取/写入该资源目录树。
3. 每个获准写入资源的进程都必须在该资源的 execution containment 下启动，并由对应的进程为空/fencing 证明覆盖。
4. 除受控 execution 外，只有 Runner service 可以更改资源所有权、ACL/权限、名称或目录结构。
5. 自动清理资源不得使用共享可写父目录、共享 execution identity、主机级 scratch 目录或外部可写 mount。
6. 特权主机管理员/内核被攻陷不属于本协议威胁模型。如果主机信任状态不确定，或资源边界曾被绕过，则拒绝清理，并将资源逻辑隔离。

在该边界建立前创建的资源，或其访问历史无法证明的资源，不会仅因当前路径和 manifest 看起来正确而追溯获得自动清理资格。

### J.3 静默化与冻结顺序

Runner 必须在持有独占 resource-generation claim 时按以下顺序执行：

1. 关闭资源写入准入门禁，阻止新的 execution process 或 writer 获得访问权限。
2. 确认 execution lease 已关闭、精确进程隔离容器为空，并且所有以该资源身份启动的 writer process 均已退出。
3. 撤销 execution identity 的写入能力，并进入平台特定的、由 Runner 控制的清理阶段。该操作本身不能被视为充分条件，必须结合上述访问边界证明和进程为空证明。
4. 证明不存在受控 execution 之外的 writer 曾持有或取得可写 handle。设计依赖资源创建时建立的边界，使这类 handle 不可能出现；不依赖尽力而为的全主机进程或打开 handle 枚举。
5. 通过已验证的 root 和 parent handles/descriptors 重新打开/解析资源；重新生成完整后代 manifest，并与绑定授权的 manifest 比较。任何差异、不可访问条目、不支持对象或身份变化都会中止清理。
6. 在整个删除遍历期间保持资源冻结。每项操作都相对于已验证的目录 handles/descriptors 执行，不跟随链接，并在 unlink/removal 前立即重新验证条目身份和预期父对象。
7. 验证预期资源根目录已不存在且父对象身份未变化；持久化 receipt/tombstone 后才释放 cleanup claim。

若任何平台无法强制执行访问边界、撤销 writer，或在删除期间保持冻结，Runner 必须拒绝整个资源清理。不得降级为“扫描后递归删除”。

### J.4 平台能力契约

**Windows**

- 创建专用资源目录，使用严格 DACL，仅允许 Runner service identity 和指定 execution identity 访问；不得依赖共享交互式用户身份。
- 所有拥有写权限的 execution process 必须属于精确隔离容器，且不得通过其他 principal 或共享可写父目录继承更宽权限。
- 在正向证明隔离容器为空后，移除/撤销 execution identity 的写权限，并进入 Runner 控制的清理阶段。
- 使用 volume identity 和 file ID；在支持时采用基于 handle 的相对操作；重新验证每个条目和父对象身份。拒绝 reparse points、非预期对象类型和跨 volume 边界遍历。
- 本契约不假定 Windows 能可靠枚举主机上的每个打开 handle。如果创建/访问边界无法证明不存在外部可写 handle，则不支持自动清理，必须拒绝。

**Linux**

- 创建专用资源目录，设置严格 owner/permissions 和专用 execution identity；不得与无关主机服务或交互式会话共享可写 UID。
- 所有获得写权限的进程都必须受精确 execution cgroup/fencing 边界约束。关闭写入准入，并在正向证明 cgroup 为空后撤销 execution identity 的写权限。
- 使用目录 file descriptor 和 descriptor-relative 遍历/删除；验证 device/inode 和父对象身份；拒绝符号链接及 mount/bind-mount 跨越，遍历时不跟随条目。
- 不得将单独的 chmod/chown 视为已有可写 file descriptor 已消失的证明。如果访问边界和进程模型无法证明此类 descriptor 不可能逃逸隔离容器，则不支持自动清理，必须拒绝。

以上平台要求是能力契约，不代表当前 Windows/Linux Runner 实现已经满足。必须通过实施证据声明支持的文件系统和 OS 版本。不支持所需语义的文件系统必须保留/拒绝。

## K. F-8——硬链接边界证明与安全 unlink 语义

### K.1 必需的 manifest 记账

Manifest 必须按稳定文件系统对象身份对普通文件条目分组，不能只按路径分组：

- Windows 身份：volume identity 加 file ID，并从已打开文件 handle 获取平台报告的 hard-link count。
- Linux 身份：device 加 inode，并从已打开 file descriptor/stat 结果获取平台报告的 link count。
- 对每个身份组，记录完整遍历发现的所有资源内名称、其父对象身份和观察到的 link count。
- 目录和其他对象类型必须按平台特定语义处理；意外的硬链接目录或不支持对象类型必须硬性拒绝。

### K.2 资格规则

对于每个普通文件身份组，只有满足以下条件才允许自动清理整个资源：

1. 遍历完整，并受 J 节变更排除契约保护。
2. 每个观察到的资源内名称都映射到同一稳定对象身份，且具有已验证的资源内父对象。
3. 对受支持的文件系统而言，平台 link count 可靠。
4. 在最终预检时，观察到的资源内名称数量等于报告的 link count；并且在删除前立即重新验证相关 file handle 时仍保持一致。
5. 不存在指向授权资源边界之外的链接或别名。

若报告数量超过资源内名称数量、计数不可用/不可靠、身份发生变化，或文件系统不提供所需语义，则拒绝整个资源清理。Runner 不得猜测其他名称位于何处。

此规则有意采取保守策略：即使技术上可能安全 unlink，也可能保留资源；但它避免在无法排除外部别名时声称拥有完整控制权。

### K.3 删除语义

清理只移除父对象已验证位于精确授权资源根目录内的目录条目。绝不通过资源根目录外的路径打开、截断、覆盖或删除底层文件；绝不将硬链接名称作为遍历边；绝不尝试删除外部别名。

只有 K.2 已证明该对象的所有名称均位于授权资源内，且变更屏障仍然有效时，才允许移除资源内硬链接名称。如果文件系统或 API 无法保证这种“仅删除目录项”的行为，则拒绝。

### K.4 必需的平台证据

- Windows：从已打开文件 handle 获取 file identity 和 link count（例如 volume/file ID 及 standard-information link count）；unlink 前再次验证身份和计数。实现必须记录文件系统特定保证，并拒绝不受支持的文件系统。
- Linux：从已打开 descriptor 获取 device/inode/link count；使用 descriptor-relative unlink 操作并重新验证身份/计数。实现必须记录文件系统特定保证，并拒绝不受支持的文件系统。
- 两个平台：只有结合 J 节完整遍历和变更排除时，link-count 相等才有意义。仅扫描根目录或在没有冻结时检查 link count 均不充分。

## L. F-9——原子授权预留与清理 claim 生命周期

### L.1 签发预留

AI-PM 必须在签发授权前，原子预留元组 `(resource_id, resource_generation)`。预留创建和授权签发必须在同一个权威事务中完成。

逻辑不变量：

- 每个 resource generation 最多存在一个非终态清理 reservation。
- 每个 reservation 最多只有一个授权可被消费。
- 对同一 resource generation 的第二个签发请求必须幂等映射到现有 reservation/authorization，或被拒绝；不得创建竞争中的活动授权。

Reservation 是签发方一侧的串行化记录，不是 Runner 文件系统锁，也不单独构成删除权限。必须由数据库约束/事务强制唯一性；仅在应用层执行 check-then-insert 不够。这是逻辑要求，不冻结数据库 Schema。

### L.2 Reservation 与 claim 状态

Reservation 生命周期：

`Reserved → Issued → Dispatched → Claimed → Prepared → Consumed → Cleaning → Cleaned`

非成功状态包括 `Denied`、`Held`、`Revoked`、`Expired`、`RefusedBeforeConsume`、`RefusedAfterConsume`、`NeedsReconciliation` 和 `CleanupFailed`。

- **Reserved：**每个 resource generation 唯一；尚未向 Runner 暴露授权。
- **Issued：**一个精确授权已持久绑定到 reservation。
- **Dispatched：**已尝试投递；投递状态本身不赋予 claim。
- **Claimed：**指定 Runner/Computer 已取得本地独占 claim，且 AI-PM 已记录 claimant identity 和 claim generation。
- **Prepared：**Runner 的持久化 Prepared journal 已绑定 reservation、authorization 和 claimant。
- **Consumed：**签发方针对该精确 Prepared digest 的原子消费成功。
- **Cleaning/Cleaned：**同一操作正在进行，或已有经过验证的持久 receipt。
- **Released/terminal：**只有满足下述释放规则时，才能退役 reservation。

### L.3 Claim 获取与 fencing

1. 只有授权中指定的 Runner/Computer 可以获取 claim。
2. 相同 claimant 和相同 reservation generation 的 claim 获取必须幂等。不同 claimant 或 Prepared digest 必须被拒绝。
3. AI-PM 记录单调递增的 claim generation/fencing 值。Runner 将其持久化到本地 journal，并在 prepare 和 consume 前检查。
4. 本地 Runner claim 对该 resource generation 是独占的。不能仅因进程退出、消息超时或 lease 时间戳到期就释放。
5. 可以使用 claim lease 监测活性，但 lease 到期不能证明先前 claimant 已停止，也不能证明授权未被消费。

### L.4 释放、过期与替换

只有当 AI-PM 能证明以下全部条件时，才可释放 reservation 并签发替代授权：

- 授权尚未消费（签发方权威状态）；
- 授权已撤销/过期或被明确关闭；
- Runner 已提供与同一 reservation 和本地 journal 绑定的持久化消费前拒绝/释放 receipt，或同等强度的协调证据证明不存在 Prepared/可消费操作；
- 不存在仍活动的本地 cleanup claim 或续作；
- resource generation 和文件系统身份保持不变。

若 Runner 不可用、其 journal 缺失/损坏，或消费状态/claim owner 不确定，则 reservation 必须保持在 `NeedsReconciliation`。仅超时永远不能释放它。Operator 也不能绕过相同证据门禁手动清除 reservation。

消费后，不得为新尝试释放 reservation。清理成功则将其终结为 Cleaned。消费后的任何失败都需要协调恢复；只有重新评估资格并明确作出 generation-safe 协调决策后，才允许为另一轮破坏性尝试签发新授权。如果部分删除改变了资源身份或内容，旧 generation 不得被静默复用。

### L.5 并发与恢复规则

- 两个同时发生的签发请求：原子地由一个 reservation 胜出；另一个观察到该 reservation，不得再签发活动授权。
- 两个同时发生的 claimant：只有指定的当前 claimant/fencing generation 可以继续。
- Runner 在消费前丢失：保持 reservation，直到证明权威状态未消费且消费前操作已持久关闭；否则进入 NeedsReconciliation。
- Runner 在消费后重启：只有同一 claimant 和同一 Prepared digest 可以恢复原 consume receipt 并继续同一操作。
- 重新分配后出现旧 claimant：拒绝；只有先在消费前安全终结旧 reservation，才允许重新分配。已消费操作绝不转交给其他 Runner。
- 重复 consume：相同 reservation、claimant 和 Prepared digest 返回原 receipt；任何不匹配都拒绝。

## M. 附加验收与故障注入场景

在现有 V1/V1.1 矩阵中增加：

33. 具有共享可写父目录或共享 execution identity 的资源，不符合自动清理资格。
34. 无关交互用户/服务尝试在清理期间创建或修改后代对象；由已配置的边界拒绝访问。
35. Writer 在尝试冻结期间仍持有 handle 或 descriptor；若创建/进程模型无法证明其已受控且退出，则拒绝清理。
36. 最终盘点与删除之间创建、重命名、替换或修改后代对象；变更排除机制阻止该操作，或清理检测到不匹配并在删除未列入 manifest 的对象前拒绝。
37. 冻结/删除窗口内出现 Windows reparse point 或 Linux symlink/mount/bind-mount；拒绝清理且不跨越边界。
38. 硬链接组存在资源外别名；观察到的 link count 大于资源内名称数量，拒绝清理。
39. 文件系统不提供、无法稳定提供或不支持 hard-link count；拒绝清理。
40. 资源内硬链接名称全部得到盘点；清理只移除资源内目录项，不影响任何外部对象。
41. 两个同时发生的 AI-PM 授权签发请求针对同一 resource generation，最多创建一个 reservation/authorization。
42. 两个 Runner claimant 竞争；只有指定的 fenced claimant 可以 prepare/consume。
43. Runner 在消费前丢失；不得仅因超时释放 reservation，必须保持占用直到证明未消费且 journal 已关闭。
44. Runner 在消费后丢失；只有同一 claimant 和 Prepared digest 可以恢复操作。
45. 持久化关闭的消费前拒绝可以释放 reservation；journal 缺失/损坏则保持 NeedsReconciliation。
46. 过期 reservation/claim generation 在建立更新 generation 后尝试 consume；消费必须拒绝。

## N. V1.2 评审门禁与非授权声明（历史记录）

V1.2 已按 Owner 指示，通过直接访问 GitHub 的方式完成 DEV-REVIEW-020 审查。该审查属于协调助手审查，不是独立签署。V1.3 针对有限范围的 F-10/F-11 整改，取代 V1.2 的设计评审门禁。当前设计验证步骤是对精确 V1.3 blob 进行直接访问的协调审查；不得将其描述为独立评审。

本文不声称任何现有 Runner 已满足这些能力。在平台证据形成之前，无法证明变更排除和硬链接边界完整性的资源，不符合自动清理资格。协议冻结或实施验收前，仍必须通过单独的实施/安全门禁，取得平台专项证据和独立安全审查。

本修订不授权代码、API/DB 迁移、wire protocol、协议冻结、物理清理、TTL 策略、合并、发布或部署。

### J.5 Handle/descriptor 不得逃逸要求

文件系统 ACL/permissions 和进程隔离容器为空，都不能撤销已经打开的可写 handle 或 descriptor。因此，资源边界还必须阻止具有写能力的 handle/descriptor 从受控 execution 中逃逸：

1. Execution sandbox 必须阻止将可写文件/目录 handle 继承、复制、经 broker 转交、通过 IPC/SCM_RIGHTS 传递，或以任何等效方式传给精确 execution containment 之外的进程。
2. 任何合法持有此类 handle 的 Runner broker/helper 都属于受信资源边界的一部分，必须参与同一独占 claim、静默化和 journal 协议。最终盘点前必须关闭所有可写 handle。
3. 受控 containment 之外的进程可能持有可写 handle，或 execution 模型无法阻止/归因 handle 转移时，该资源不符合自动清理资格。
4. 协议不得依赖全主机 handle 枚举来替代阻止 handle 逃逸。如果实现无法强制执行不逃逸，必须拒绝并保留资源。

将此要求加入 Windows 和 Linux 能力证据：Windows 必须约束 handle inheritance/duplication 和 broker 行为；Linux 必须约束 descriptor inheritance 及通过 IPC（包括 SCM_RIGHTS）传递 descriptor。具体强制机制属于实施/安全评审决策，但缺乏可强制执行的机制属于硬性能力失败。

新增验收场景 47：受控进程尝试将可写 handle/descriptor 传递给 containment 外进程；必须阻止该传递或拒绝该资源，且不得开始清理。


---

# V1.3 规范性整改修订——DEV-REVIEW-020 F-10/F-11

- 修订日期：2026-12-12
- 状态：历史修订状态；已被 §R 中 Owner 批准的 V1.3 设计基线取代。本修订仍受“不冻结协议/不授权实施”边界约束。
- 已评审发现：DEV-REVIEW-020 F-10（P2）和 F-11（P2）。
- 以下修订取代前文中与 reservation/recovery 及硬链接删除记账冲突的措辞。所有未修改条款继续适用。

## O. F-10——消费后拒绝、部分删除与代际安全重新授权

### O.1 两种不同的消费后结果

已消费授权永远不可复用。恢复流程必须区分以下情况：

1. **已消费，但尚未开始 namespace/content 删除：**Runner 可以证明清理操作尚未 unlink、truncate、overwrite、rename 或 replace 任何目录项。授权终结为 `ConsumedAbortedNoMutation`。不得释放，也不得重放。
2. **已开始破坏性 namespace/content 变更：**授权终结为 `CleanupFailedPartial` 或 `CleanupCompleted`；永远不能再授权针对该 resource generation 的其他破坏性尝试。

冻结期间更改访问边界/ACL，本身不构成内容删除已开始的证据。但是，只有 Runner 持久化证明精确资源树和身份未改变，并且原先受支持的访问边界状态已恢复且验证通过，或资源仍被 hold 等待协调恢复时，删除前中止才可视为 no-mutation。无法证明时，资源必须保持在 `NeedsReconciliation`。

### O.2 Reservation 终结与替换

Reservation 生命周期增加以下终态：

- `ConsumedAbortedNoMutation`：消费成功，未发生内容/namespace 删除，且 Runner 已持久化证明该结果。
- `CleanupFailedPartial`：已执行一个或多个获授权目录项移除或其他破坏性内容操作，但清理未完成。
- `Cleaned`：精确授权资源代际已被完整删除并验证。

终态 reservation 永远不得重新打开。替代 reservation 必须是具有新 reservation ID 的新记录；不得修改或回收旧记录。

**仅在 `ConsumedAbortedNoMutation` 后允许同代际替换**，并且必须同时满足：

1. AI-PM 持有签发方权威 consume receipt，以及绑定同一 authorization、claimant、Prepared digest 和 journal sequence 的持久化 Runner abort receipt。
2. Runner journal 证明没有发生破坏性 namespace/content 操作。
3. 完整资源 manifest、资源根目录/父目录身份、文件系统身份和绑定代际的内容 digest，仍与消费前 Prepared 记录一致。
4. 资源访问边界已恢复到经验证的合格状态；否则资源继续保持 hold。
5. 旧的本地 claim/续作已持久关闭，且无法恢复执行。
6. AI-PM 重新执行完整资格评估，并在确认前一 reservation 已终结后，为同一 resource generation 原子创建新的 reservation。

新授权必须具有新的 authorization ID、nonce、reservation ID 和 Prepared 记录。它不能复用旧 consume receipt 或 journal 作为执行许可。

**任何破坏性 namespace/content 变更发生后**，旧 resource generation 永久禁止获得新授权。AI-PM 必须：

1. 将旧 generation、已消费授权、部分回执和 journal 作为不可变审计链保留；
2. 协调精确剩余目录树，并判断所有剩余内容是否仍然安全且可完整分类；
3. 建立新的 resource generation（generation 必须严格大于旧 generation），并生成新的 manifest digest 以及当前 root/parent/filesystem identities；
4. 将新 generation 与旧 generation 和部分清理 receipt 关联；
5. 重新执行业务资格与保全评估；并且
6. 仅针对新 generation 原子创建新的 reservation/authorization。

若无法证明剩余目录树、父对象身份、访问边界、硬链接记账或内容处置，则不得使新 generation 获得资格；资源必须保持 hold/逻辑隔离以等待协调恢复。增加 generation 不等于可以丢弃未解决内容。

### O.3 AI-PM 串行化不变量

AI-PM 必须在权威事务中强制执行：

- 一个 resource generation 最多存在一个非终态 reservation。
- 终态 reservation 不可变，且不得重新打开。
- 只有前一 reservation 已终结为 `ConsumedAbortedNoMutation`，并且 O.2 全部证据已提交后，才允许创建同代际的新 reservation。
- 只有前一 generation 已终结为 partial/cleaned，且新 generation 及其 lineage 已持久记录后，才允许为新 generation 创建 reservation。
- 旧 authorization IDs、consume receipts、Prepared digests 和 fencing generations 永远不得重新绑定到替代 reservation 或 resource generation。

仅靠应用层 check-then-insert 不够；唯一性和状态转换必须通过事务强制执行。

### O.4 必需的恢复顺序

消费后中止时，Runner 写入并 flush 每操作 abort intent，验证没有发生破坏性 namespace/content 变更，恢复/验证受支持的资源边界，然后写入并 flush `ConsumedAbortedNoMutation`。AI-PM 只有在验证该 receipt 后才能终结 reservation。若崩溃导致顺序不确定，reservation 必须保持 `NeedsReconciliation`。

部分删除时，Runner 必须在每次操作前写入逐条目 destructive intent，并在验证结果后写入完成记录。重启后，按精确 resource generation、对象身份、父对象身份和预期 hard-link count 协调每个 intent。任何无法解释的差异都会阻止续作并要求协调恢复。已消费授权绝不能作为新的尝试重放。

### O.5 附加验收场景

48. 已消费授权在首次破坏性 namespace/content 操作前被拒绝；持久化的 `ConsumedAbortedNoMutation` receipt 证明没有删除，旧 reservation 被终结而非重新打开。
49. 若旧的已消费 reservation 缺少完整 no-mutation abort 证明、边界恢复证明、重新资格评估或已关闭的本地 claim，则拒绝同代际替代授权。
50. 部分删除会终结旧 generation；替代授权只能针对严格更新的 generation，并使用重新生成的剩余目录树 manifest，且与旧 receipt 建立不可变 lineage。
51. 若部分删除后的剩余内容未知、父对象身份变化、硬链接未解决或 journal 状态不确定，则资源保持 hold；不得仅通过增加 generation 重新授权。

## P. F-11——确定性的硬链接删除记账

### P.1 不可变的初始记账

对于每个普通文件对象身份组，Prepared manifest 记录：

- 稳定对象身份及受支持的文件系统身份；
- 完整的资源内硬链接名称集合，每个名称均带有已验证的父对象身份和相对名称；
- 文件系统初始报告的 link count；
- 确定性的 unlink 顺序（按已验证的相对 parent/name 稳定排序）；
- 预期剩余资源内名称集合和预期剩余 link count。

只有在 J 节变更排除边界下，初始报告 link count 等于完整资源内名称数量时，该组才符合资格。

### P.2 逐名称 unlink 协议

对于确定顺序中的每个名称，Runner 必须：

1. 相对于已验证的 parent handle/descriptor 打开/解析名称条目，不跟随链接。
2. 验证条目仍解析为记录的对象身份，且父对象身份未变化。
3. 在 unlink 前验证当前 link count 等于 journal 中预期的剩余数量。
4. 持久化写入并 flush 一个 `UnlinkIntent`，其中包含对象身份、名称、父对象身份、预期删除前数量、预期删除后数量和操作序列。
5. 使用已验证的 parent handle/descriptor 只移除该目录项。
6. 验证精确名称已不存在、所有剩余名称仍解析为同一对象身份，并且报告的 link count 恰好减少 1。
7. 持久化写入并 flush `UnlinkCompleted`，将预期剩余名称集合和预期计数各更新一步。

不允许出现无关计数变化。若计数增加、减少超过 1、身份变化、出现非预期剩余名称、父对象不匹配或计数观察不受支持，则必须拒绝并进入 `NeedsReconciliation`。

### P.3 unlink 与 journal 完成记录之间的崩溃恢复

若 Runner 重启时存在 `UnlinkIntent`，但没有匹配的 `UnlinkCompleted`，则只能协调该精确操作：

- 若名称仍以原身份存在，且计数等于 expected-before，则 unlink 尚未发生；在重新验证冻结状态后，可以继续同一条与 journal 关联的操作。
- 若名称已不存在、每个剩余资源内名称仍具有相同身份，且计数等于 expected-after，则 unlink 已发生；Runner 可以为该精确 intent 补写缺失的完成记录。
- 任何其他状态都存在歧义，必须协调恢复；Runner 不得仅凭名称不存在推断成功，也不得再次执行 unlink。

该恢复是同一个已消费操作的续作，不是新的授权或 claimant。

### P.4 必需的验收场景

52. 一个资源内存在三个或更多硬链接名称；每次已验证 unlink 都使预期计数恰好减少 1，并在处理下一个名称前更新 journal。
53. 写入 `UnlinkIntent` 后、unlink 前崩溃：恢复时观察到原名称和 expected-before 计数，只续作同一操作。
54. unlink 后、`UnlinkCompleted` 前崩溃：恢复时证明精确名称不存在且计数为 expected-after，然后补全同一 journal 条目，不再执行第二次 unlink。
55. 两次 unlink 之间发生无法解释的 link-count 差值、新别名、名称缺失、对象身份变化或父对象替换：Runner 拒绝并要求协调恢复。

## Q. V1.3 评审门禁与非授权声明

V1.3 是针对 DEV-REVIEW-020 的有限范围设计整改。必须依据最终精确 blob 重新审阅，包含 O 和 P 与先前 F-1…F-9 条款之间的交互。直接访问的协调审查可以验证修订，但不得称为独立签署。

本修订不授权代码、API/DB 迁移、wire protocol、协议冻结、物理清理、TTL 策略、合并、发布或部署。

## R. Owner 批准与已接受的决策基线

Owner 于 2026-12-12 批准 [DEV-DECISION-PACKAGE-006](../dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md)，正式确认全部七项 DEV-TASK-014 决策：SEM 是传输方式无关逻辑契约后的常规中继；V1 默认使用不透明授权 handle，并在线向签发方查询/原子消费；签发方 AI-PM 事务是全局消费线性化点，并配合 Runner 持久化 journal；业务例外/受保护工作处置需要人工审批，但不能覆盖技术安全门禁；Git 保全采用保守声明能力等级，未知即保留；磁盘压力可以限制准入但永不授权删除；V1 资源范围仅为 Run Worktree 和 Runner execution directory，不包含 cache/mirror。

DEV-TASK-013 的六项上游生命周期决策及跨任务一致性规则也已获接受，并适用于本设计。已批准决策包是权威决策记录。本文仍是逻辑设计提案：批准不冻结 wire format、API、数据库 Schema 或传输实现，也不授权代码变更、测试、主机操作、物理清理、合并、发布或部署。实施前仍必须取得平台专项安全/能力证据及单独的实施授权。


---

# V1.3.1 规范性修订——DEV-REVIEW-023 R-1…R-16

- 修订日期：2026-12-12
- 状态：**Owner 已批准的有界文本修订；精确文本 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` 于 2026-12-12 获批；尚未冻结协议。**
- 优先级：本节及 V1.3.1 明确修改内容对本修订具有规范效力，并取代冲突的 V1.3 表述。未修改的 V1.3 条款以及 Owner 已批准的 DEV-DECISION-PACKAGE-006 / -007 语义继续有效。
- 边界：不重新定义 OR-01…OR-09 的任何技术决策。本修订不冻结 wire protocol，也不授权实施、测试、主机操作或物理清理。

## S. R-1——完整保全 Git 内部状态与拓扑

`run_worktree` 的最低 Git 保全能力**必须**覆盖以下内容；若不支持，必须明确声明不支持并因此保留资源：

1. Tracked、staged、unstaged、untracked 和 ignored 内容。
2. 嵌套仓库、submodules、LFS 对象/指针和外部产物引用。
3. 未能证明已导出/推送的本地提交、远端分歧、base commit 和 HEAD lineage。
4. Stash 条目，包括 `refs/stash` 及其 reflog。
5. 仅存在于 reflog 的提交，以及无法从普通 branch refs 到达的悬空 commits/objects。能力可以采用 `git fsck` 级别的盘点或其他已证明等效方案；若无法证明覆盖，则结果为 Unknown，资源必须保留。
6. 进行中的 merge、rebase、cherry-pick、revert、bisect 和其他操作状态，包括相关 Git 管理元数据。
7. Linked-worktree 管理元数据及实际仓库拓扑：独立 clone 还是 linked Worktree；common Git directory；object database；refs 和 reflog 位置；alternates/object-store 引用；以及每个位置处于物理删除边界内还是边界外。

能力声明**必须**说明检查和保全了哪些 Git 目录、object databases、refs、reflogs 和管理元数据，并且**必须**标明这些位置与资源删除边界之间的关系。Linked Worktree 的共享 object database 和 refs **必须**在其实际 common Git directory 处评估，不能仅从 Worktree 路径推断。

**保守规则：**任何未被能力声明明确覆盖的 Git 内部状态、object store、ref/reflog 命名空间、管理元数据或拓扑边，均视为 Unknown ⇒ retain / NotEligible。不得将干净的 `git status` 当作不存在用户工作残留的证明。

## T. R-3 / R-4——物理重叠与容器/子资源资格

每个资源的 Provisioning attestation **必须**记录其与同一文件系统上其他已注册资源之间经过验证的物理包含关系，包括适用时的父/子资源身份和代际。该关系必须有证据支持，不得仅从路径字符串推断。

物理范围存在文件系统祖先/后代包含关系的两个资源，**不得**同时持有非终态 cleanup reservation 或本地 claim。AI-PM reservation 签发和 Runner 本地 claim 获取都**必须**强制执行此排斥规则。冲突请求应被拒绝或排队；超时或 lease 到期本身不能释放排斥关系。

`runner_execution_directory` 是一个容器，不是对所有嵌套资源的概括性授权。对于 manifest disposition 为 `delete` 的每个嵌套 `run_worktree` 条目，容器授权**必须**引用该子资源独立通过的资格评估、精确资源元组/代际，以及清理授权/消费证据。否则必须保留该子资源；如果保留它会使整个容器删除不安全，则必须拒绝容器清理。容器级分类永远不能替代子资源自身的 Git、保留、hold 和身份门禁。

只有每个子资源都已基于其自身资源元组达到安全终态处置后，才允许清理容器。这是 DEV-DECISION-PACKAGE-006 D13-4 的规范性、可测试应用。

## U. R-5——只读协调恢复流程

`NeedsReconciliation` 是非破坏性恢复状态。协调恢复本身**不得** rename、unlink、truncate、overwrite、原位修复或以其他方式修改资源文件系统。任何破坏性续作都是单独授权的操作，**不得**隐藏在协调恢复流程中。

协调恢复流程：

1. **冻结并识别：**保留现有 reservation/journal/tombstone；验证精确 resource ID/generation、owner generation、fencing token、Runner/Computer、root 和 parent identity。无法确立身份时，升级到 `NeedsHuman`。
2. **只读重新扫描：**检查当前 manifest、逐条目对象/父对象身份、硬链接名称/计数、Git 拓扑/内部状态、进程/隔离证据、未完成的 provisioning/cleanup claims 和持久 journal sequence。不得修复或删除。
3. **比较证据：**将重新扫描结果与最近一次持久化 Prepared manifest、consume receipt、journal intents/completions、此前 receipt，以及 AI-PM 权威 reservation/authorization 状态进行比较。保留矛盾观察结果；不得覆盖它们。
4. **产生一个明确结果：**
   - `CleanedProofEstablished`：仅当现有 journal 和当前只读证据证明精确的既有授权操作已经完成，包括目标不存在和父对象身份验证时。该结果只记录证明，不执行清理。
   - `FreshEligibilityRequired`：仅当先前尝试已终结、没有含糊的部分变更，并且资源仍作为同一已验证 generation 存在时。新的破坏性操作必须重新完成完整资格评估并取得新授权。
   - `NeedsHuman`：身份不连续、无法解释的变更/link-count 差值、journal 缺失/损坏、消费状态不确定、Git/平台状态不受支持、证据矛盾，或任何不符合前两种结果的情况。
5. **持久化协调证据：**追加不可变协调结果，包含证据引用/摘要、来源 journal sequence、actor、时间和原因。不得擦除或改写先前事实。
6. **升级处理：**只有记录精确业务/保全决策并重复相关只读证据检查后，才可清除 `NeedsHuman`。人工决策不能覆盖缺失的技术安全证明。

仅超时、进程消失、路径不存在、绿色 `git status` 或 Operator 单方面声明，都不能单独解决协调恢复状态。

## V. R-6——跨仓库消息族的规范性收敛

V1 逻辑消息契约由以下与传输方式无关的事件族构成。SEM 仍是 opaque relay；AI-PM 仍是唯一在线授权签发方和消费权威；Runner 仍是本地物化状态与文件系统事实的来源。

**资源身份与 Provisioning（OR-01）：**

- `resource.provisioning_attested`：Runner 报告已物化资源元组、本地 root/object identity、适用时的 Git Worktree 关联、经过验证的物理包含关系、平台/文件系统能力配置及证据引用。AI-PM 分配并记录规范 `resource_id` 和 `resource_generation`；Runner 不得自行签发这些值。
- `resource.generation_advanced`：在已证明替换或不连续后，由 AI-PM 记录新的 generation。旧 generation 继续保持 hold/可协调状态；先前授权和 receipt 不得转移到新 generation。

**清理生命周期（OR-05）：**

- `cleanup.candidate_reported`
- `cleanup.authorization_issued`
- `cleanup.claim_acquired`
- `cleanup.prepared`
- `cleanup.authorization_consumed`
- `cleanup.refused`
- `cleanup.progress`
- `cleanup.receipt`
- `cleanup.reconciliation_requested`
- `cleanup.reconciliation_resolved`

每条消息**必须**携带与其阶段对应的 OR-06 标识元组、精确 resource ID/generation 和 owner generation、producer identity、schema version、event/message ID、correlation ID 及 canonical payload digest。Cleanup claim/consume 消息**必须**携带当前由 AI-PM 签发的 `cleanup_fencing_token`。Runner 本地 journal sequence 必须与 SEM execution event sequence、AI-PM producer/inbox sequence 保持区分。

适用 OR-07 投递语义：AI-PM 在应用层 ACK 前提交持久 Inbox；相同 ID + 相同 digest 的重复消息必须幂等；相同 ID + 不同 digest 属于冲突；sequence gap 必须 buffer/replay/reconciliation；时间戳不是排序权威。SEM **必须**保留 payload digest 和 producer identity，且**不得**解释业务资格或改变授权范围。若使用直连回退，**必须**保留等效的 issuer、identity、digest、ordering、replay、audit 和 receipt 语义。

## W. R-7——消费时验证当前 fencing

AI-PM 原子 consume 事务**必须**将传入的 `cleanup_fencing_token` 与当前为精确 `resource_id + resource_generation` 和活动 claim 记录的 token 比较。过期、未来、缺失、不匹配或已被取代的 token 必须被拒绝，且不得消费授权。该比较是对各自领域中的 owner_generation、SEM binding_epoch 和 Runner journal_sequence 验证的补充，而不是替代。

## X. R-2——平台能力证据门禁

在 WS-3 或 WS-4 开始实施强制执行层之前，相关平台必须有单独评审的能力规范，明确：

- 支持的 OS 版本、kernel 版本、文件系统和 mount/storage 类型。
- 强制执行每资源变更排斥及关闭写入准入的具体机制。
- 阻止可写 handle/descriptor 继承、复制、broker 转交和 IPC 逃逸的具体机制。
- 精确的进程为空正向证明，以及它与 resource/Runner/host boot 的绑定方式。
- 基于 handle/descriptor-relative 且 no-follow 的盘点和删除原语。
- 明确的不支持场景及 fail-closed 行为。
- 可复现的非破坏性能力探测，以及破坏性路径测试前所需的证据。

Windows 和 Linux 必须分别评估。任何平台都不得弱化 provisioning 边界，也不得用尽力而为的进程/handle 枚举替代能力证明。若机制无法证明，该平台/资源类别的自动清理仍不可用。此门禁阻止 WS-3/WS-4 的破坏性强制执行工作，但不阻止采用该设计方向或进行非破坏性准备。

## Y. R-8…R-16——额外精确性与运维门禁

1. **R-8 回执精度：**Receipt 验证目标不存在且预期父对象身份未变化；它不声称检查一个已经不存在对象的身份。
2. **R-9 Manifest digest：**协议冻结前，必须定义唯一 canonical manifest serialization（包括字段顺序、字符串/数字编码、路径/名称表示、absent/null 区分及 schema version）、digest 算法/版本和测试向量。Prepared、authorization、journal 和 receipt **必须**绑定相同的 canonical digest 语义。任何实现都不得自行发明本地 canonicalization。
3. **R-10 严格文件系统措辞：**所有遍历/删除都必须满足 J/K/P 节规范。Handle/descriptor 或 no-follow 行为不受支持时必须拒绝；不允许“尽力而为”的降级。
4. **R-11 Journal 性能：**只有在保持顺序和持久性的前提下才允许批处理或组 flush，确保每次破坏性 unlink 发生前，其持久化 intent 已提交，且恢复流程能够区分每次已完成的 namespace 变更。性能优化不得削弱崩溃一致性。
5. **R-12 威胁边界：**Runner service 或其受信本地强制执行进程被攻陷，属于协议前提失效。本协议不声称能抵御恶意/完全被攻陷的 Runner；检测、主机恢复和重新注册属于独立事件响应事项。特权主机/内核被攻陷仍在信任模型之外。
6. **R-13 数据库灾难恢复：**备份/恢复和事件重放流程**必须**防止授权签发/消费、reservation 终结、fencing token、inbox 去重及证据引用发生回退。这些记录在逻辑上只追加/不可回退。若恢复无法证明单调连续性，受影响资源/授权必须 hold，并与 Runner tombstone/journal 协调；不得让旧授权重新变为可复用状态。
7. **R-14 资格快照局限：**签发时资格是被记录的快照。若在消费前证据快照存储丢失，且没有更新的 hold/revoke，系统无法声称在 consume 时重新计算了每一项资格谓词。该局限**必须**在审计/运维文档中可见；任何必需证据的新鲜度检查失败仍必须拒绝 consume。
8. **R-15 Provisioning 互锁：**当某资源代际具有活动中的非终态 cleanup reservation/claim，或处于冻结清理窗口时，禁止在重叠物理范围内进行新的 provisioning、writer admission、rematerialization 或后代创建。只有在 cleanup reservation 安全终结且资源身份状态完成协调后，才可恢复 provisioning。
9. **R-16 Windows 路径别名：**Windows 能力声明和测试除 reparse points/junctions 外，**必须**明确覆盖 8.3 短文件名、NTFS alternate data streams、尾随点/空格、保留设备名、大小写折叠冲突和 `\\?\` 规范化。能力配置必须区分 NTFS 与 ReFS；硬链接假设和 link-count 证据必须按文件系统区分（ReFS 不支持硬链接）。
10. **Linux 文件系统基线：**Linux 能力声明**必须**说明支持的 kernel 最低版本，以及 descriptor-relative no-follow 原语的使用情况/可用性。若选择 `openat2`，能力配置和测试**必须**说明强制执行的 resolution flags，包括所选边界要求的 `RESOLVE_NO_XDEV`、`RESOLVE_NO_SYMLINKS` 和 `RESOLVE_NO_MAGICLINKS`，以及不可用时精确的回退/拒绝行为。除非单独能力证明能够证明所需保证，否则排除 NFS 和其他 inode/link-count 稳定性不受支持的网络/分布式文件系统。不支持的 filesystem/mount 类型均为 NotEligible。

## Z. 附加验收场景 56–67

56. Worktree 存在 stash entry，而普通 status 的所有维度均为 clean → 拒绝/NeedsHuman；不得删除。
57. branch reset/rewrite 后存在 reflog-only/dangling commits，且能力未覆盖 → Unknown ⇒ retain。
58. 存在进行中的 merge/rebase/cherry-pick/bisect 状态 → 拒绝。
59. Linked-worktree 拓扑：删除边界外的共享 object database/refs 必须保留；若 Git objects 或 refs 位于边界内，则必须先 export/push 并证明已保全；记录必需的管理元数据 tombstone。
60. 容器与物理嵌套子 Worktree 同时申请 cleanup reservation/claim → 第二个请求被拒绝或排队；不得存在重叠活动 claim。
61. Execution-directory 容器内存在 dirty 或 held 子 Worktree → 拒绝整个容器清理；容器分类不得绕过子资源 Git/保留门禁。
62. Reconciliation 只读重新扫描，且仅解析为 CleanedProofEstablished / FreshEligibilityRequired / NeedsHuman，并提供证据；断言破坏性文件系统调用次数为零。
63. 活动 cleanup freeze 或重叠非终态 reservation 期间发起新的 provisioning/writer admission → 拒绝。
64. Windows 8.3 短名称、尾随点/空格、ADS 或路径规范化替换 → 身份验证拒绝。
65. AI-PM 数据库恢复到 consume 前状态，但 Runner tombstone/journal 证明 consume 已发生 → 重放返回原 receipt；授权永远不可复用，且不发生第二次删除。
66. 无 inode/link-count 语义证明的 NFS/网络文件系统 → 能力排除并直接拒绝。
67. 授权签发后资格证据快照丢失，且没有更新 hold → 记录声明的局限；不得声称 consume 时完整重新评估，无法证明必需新鲜度时应拒绝。

## AA. 协议冻结与实施门禁

以下门禁彼此独立，**不得合并为一个门禁**：

- **设计基线采用：**V1.3 方向及 Owner 批准的 OR 决策可作为目标架构基线。
- **V1.3.1 文本接受：**Owner 审查精确修订 blob，并接受/拒绝有界文本变更。
- **跨组件契约确认：**唯一的 Idevance Owner 根据 AI-PM、SEM、Windows Runner、Linux Runner 和 Repository/Git 的证据，确认统一的跨仓库契约。组件证据按技术边界映射；单人公司治理模型不要求分别任命/签署多名人类负责人。
- **平台能力签署：**Windows 和 Linux 各自提供能力证据；一个平台的证明不能替代另一个平台。
- **独立安全评审：**独立评审者检查精确修订契约和平台证据；协调助手自审不算独立。
- **协议冻结：**要求文本已接受、OR 契约语义已协调、canonical manifest 编码已定义、平台证据齐备且独立评审通过，之后还必须由 Owner 明确作出冻结决定。
- **实施授权：**仍然独立，必须指定精确 workstream/repository/actions。本修订不授权破坏性实施、针对真实 workspace 的测试、主机操作或物理清理。

V1.3.1 规范性修订结束。

## Owner 处置——2026-12-12

Idevance Owner 通过明确指令 `go`，针对 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`，批准了此精确 V1.3.1 文本。该批准接受 R-1…R-16 有界设计文本修订及验收场景 56–67，作为更新后的设计基线。它**不**构成跨仓库契约确认、平台能力签署、独立安全评审、协议冻结、实施授权、破坏性测试授权、主机操作或物理清理授权。OR-01…OR-09 保持不变。
