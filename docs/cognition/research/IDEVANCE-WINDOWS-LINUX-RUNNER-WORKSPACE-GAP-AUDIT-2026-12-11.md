# Windows / Linux Runner Workspace 能力差距审计 — 2026-12-11

- Status: Research / Proposed
- Scope: 当前默认分支源码、测试与架构文档静态审计
- Repositories: `Idevance/window-runner`、`Idevance/linux-runner`
- Related research: [Attempt → Workspace → Runner 生命周期对照研究](IDEVANCE-ATTEMPT-WORKSPACE-RUNNER-LIFECYCLE-RESEARCH-2026-12-11.md)
- Decision status: 不批准新协议字段、状态机、API、数据库迁移、Git 策略、自动清理策略或并发模型。

## 1. Executive summary

本次检查从上一轮的文档对照升级为源码和测试证据审计。结论：

1. **Windows Runner：存在可运行的 per-profile/per-delivery 本地目录准备实现**，包括重复调用复用目录、保留已有内容，以及只允许在配置 workspace root 内执行 discard 的初步保护；测试覆盖了基本幂等复用和 root 外路径拒绝。
2. **Windows Runner：清理调用存在两个需要优先修复/确认的高风险缺陷**：
   - DeliveryId 允许单独的 `.` / `..`。它们会让组合路径退化到 profile 目录，而不是唯一 delivery 目录。若后续 discard，就可能递归删除该 profile 下多个 delivery 的目录。
   - `WorkspacePreparation.DirectoryCreated` 已被返回，但 AgentLaunchService 在 bootstrap 失败及若干 admission rejection 分支没有检查该标记，直接调用 `DiscardWorkspace`。当本次请求复用了已有目录时，清理会删除既有 Workspace 内容，而不只是回滚本次创建物。
3. **Linux Runner：已实现的是 process/cgroup containment 与 journal/reconciliation，不是 Workspace lifecycle**。当前执行参数中有 evidence directory；cgroup directory 的创建、清空、移除属于进程 containment 清理，不能当作 Harness 工作目录或 Git checkout 的实现。
4. 两端都没有可证明的完整 Git clone/checkout/worktree、base commit、branch/ref、dirty-state/evidence manifest 或多仓库 Workspace 生命周期。
5. Windows 当前“同 delivery 复用目录”是实现事实，不应直接提升为跨平台统一重试合同；Linux 尚未实现相同语义。

**建议：先把 Windows 两项清理问题作为 Runner 实现缺陷独立修复；跨平台 Workspace contract 仍保持 OPEN。** 本文不直接修改 Runner 代码。

## 2. 审计方法与证据等级

检查当前默认分支的递归 Git tree、README、plan、架构文档、Workspace / execution / containment 源码及相关测试。实现状态按以下等级表达：

- **源码已实现**：默认分支代码中存在明确实现。
- **测试覆盖**：默认分支测试对该行为有明确断言；不代表本轮重新运行了测试。
- **文档声明**：仅在 README / plan / design 中描述。
- **未发现 / 未实现**：检查的源码树中未发现对应能力。
- **OPEN**：本轮证据不足或需要 Owner / 双边合同决定。

本轮是 GitHub 默认分支静态审计，**没有在 Windows 或 Linux 主机上重新运行构建、单元测试、真实内核测试或故障注入**。测试结果仅引用仓库已有测试源码和文档记录。

## 3. 仓库基线

| Repository | Default branch tree SHA | 审计对象 |
|---|---|---|
| `window-runner` | `1203a07472177485f56e3d086225e2fc8f06b460` | `FileSystemWorkspacePreparer.cs`、`AgentLauncher.cs`、Workspace integration tests、REWRITE-01 docs |
| `linux-runner` | `59380b34a1fdeb2d187099718250fb8d8927a37e` | `execution.rs`、`cgroup.rs`、execution orchestration tests、LNX-07 / CLI Agent docs |

两个仓库均继续采用一台 Computer 一个 Runner Supervisor、一个执行槽位的 V1 方向。本次没有发现同机多 Harness 已获批准或已实现的证据。

## 4. Windows Runner — 实际实现

### 4.1 Workspace 准备

源码：`src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs`

- 默认目录位于 LocalApplicationData 下的 Runner workspace root。
- per-execution 路径由 `workspaceRoot / profileId / deliveryId` 组合。
- 对路径调用 `Path.GetFullPath`。
- 目录存在时返回 `createdNow: false` 并复用现有内容；不存在时创建目录并返回 `createdNow: true`。
- fixed working directory 也受 profile 支持。
- `DiscardWorkspace` 通过 `Path.GetRelativePath` 做 root 内路径检查，随后递归删除目录；root 外或 fixed directory 不应被删除。

### 4.2 调用时序

源码：`src-csharp/WindowRunner.Core/AgentLauncher.cs`

当前 `AgentLaunchService.LaunchProfileAsync` 顺序：

1. 校验 DeliveryId。
2. 解析 profile。
3. 准备 Workspace。
4. 写入 MCP bootstrap 文件。
5. 构造 launch plan。
6. 进入 Supervisor admission gate。
7. 对特定 admission rejection 调用 `DiscardWorkspace`。

Workspace 在 admission gate 前就已准备。源码返回 `WorkspacePreparation.DirectoryCreated`，但后续清理调用没有使用它区分“本次新建”与“本次复用”。

### 4.3 已有测试

源码：`src-csharp/WindowRunner.Windows.Tests/WindowsAgentLauncherIntegrationTests.cs`

`FileSystemWorkspacePreparer_IdempotentReuse_GuardedDiscard` 覆盖：

- 首次准备会创建 `profileId/deliveryId` 目录；
- 同一对 profile/delivery 再次准备会复用目录；
- 已写入的 marker file 在重复准备后仍存在；
- 对 Runner root 内路径调用 discard 会删除目录；
- root 外目录不会被 discard。

其他集成测试覆盖真实 Supervisor 启动路径、stdout/stderr 文件落盘和进程退出。**当前没有看到专门测试以下情况：复用目录后 bootstrap 失败、复用目录后 admission rejection、DeliveryId 为点路径段、reparse point/symlink 路径攻击、并发重复创建或清理 TOCTOU。**

## 5. Windows Runner — 发现的问题

### W-WORKSPACE-01：DeliveryId 的点路径段可造成目录别名

**证据**
- `AgentLaunchService.LaunchProfileAsync` 只限制长度和字符集合 `[A-Za-z0-9._-]`。
- `.` 与 `..` 都满足该字符集合。
- `FileSystemWorkspacePreparer` 直接将 DeliveryId 作为 Path.Combine 的最后一个路径段。

**影响**
- DeliveryId 为 `.` 或 `..` 时，最终路径会退化为 profile 目录（或其规范化别名），不再是唯一 delivery 目录。
- admission rejection 或 bootstrap failure 后调用 discard，可能对 profile 目录执行递归删除，连带删除该 profile 下其他 delivery 的 Workspace。

**建议修复方向（不构成已批准实现合同）**
- DeliveryId 必须拒绝 `.`、`..` 等 dot segment；更稳妥的是使用严格 ID grammar 或将不透明 delivery identity 映射为不可歧义的安全目录名。
- 组合后验证最终路径必须严格位于预期 profile root 下，并且最终目录不能等于 profile root。
- 增加 dot-segment、别名、目录删除范围的回归测试。

<badge color="danger">高风险</badge>

### W-WORKSPACE-02：复用目录可能在失败回滚时被递归删除

**证据**
- `PrepareWorkspace` 明确区分 `createdNow: true/false`。
- MCP bootstrap 异常分支无条件调用 `DiscardWorkspace(workspace.WorkspaceDirectory)`。
- 多个 Supervisor admission rejection 分支也无条件调用 discard。
- discard 使用 `Directory.Delete(..., recursive: true)`。
- 当前测试验证了复用时保留内容，但没有验证“复用后发生失败”时的行为。

**影响**
- 一次重放或再次尝试若复用了之前的目录，bootstrap 写入失败或 admission 被拒绝可能删除已有工作文件、未提交改动、诊断材料。
- 这与源码注释中“existing contents are reused untouched”的承诺不一致。

**建议修复方向**
- 只允许回滚本次调用明确创建、且尚未被任何执行占用的目录；不能只凭路径判断归属。
- `DirectoryCreated` 至少必须参与回滚判断；同时应考虑并发调用、重复 delivery 和目录 claim，避免“本次新建”标记在并发场景下仍导致误删。
- 对复用目录的 bootstrap failure / admission rejection 增加测试，断言原有 marker 和文件树保持不变。

<badge color="danger">高风险</badge>

### W-WORKSPACE-03：路径保护是词法路径检查，不是完整文件系统身份保护

**证据**
- root 与目标目录使用 `Path.GetFullPath`，然后通过相对路径前缀规则判断。
- 未看到对 root / 中间目录 / 最终目录的 reparse point、junction 或符号链接身份验证，也未看到基于目录句柄的安全删除。
- 当前测试只验证普通 root 外路径。

**影响**
- 词法上位于 root 内的路径，不必然代表文件系统解析后的目标仍在 root 内。
- 并发替换目录或 reparse point 的 TOCTOU 风险没有被现有测试覆盖。
- 不能据此断言当前代码已经具备抗恶意本地文件系统重定向的安全边界。

**建议**
- 明确 Runner workspace root 的 ACL / ownership 假设。
- 如果本地不可信主体可以修改 workspace 路径，则需要平台适配器级的 reparse-point / symlink 防护与安全删除策略。
- 若 threat model 不包含同机恶意用户，应将此限制写清楚，不要把词法检查描述成完整 sandbox。

### W-WORKSPACE-04：没有 Git Workspace 能力证据

在当前 Windows 默认分支源码树中，Workspace preparer 只创建/复用目录；没有发现 Git clone、fetch、checkout、branch、worktree、base commit 验证或 dirty-state manifest 的实现。

因此它是**本地工作目录准备器**，不是 Git Worktree 管理器。

## 6. Linux Runner — 实际实现

### 6.1 当前实现焦点

源码：
- `src/execution.rs`
- `src/cgroup.rs`
- `tests/execution_orchestration.rs`

当前 `ExecutionParams` 中包含 `evidence_dir`，注释说明它用于 identity evidence 与 captured output logs。执行 helper 会切换到 launch payload 指定的 working directory；但当前源码树没有与 Windows `FileSystemWorkspacePreparer` 对应的 profile/delivery Workspace provisioning service。

### 6.2 已实现的 containment / cleanup

`src/cgroup.rs` 当前实现：

- 打开并验证 systemd delegated cgroup v2 root；
- 创建 execution cgroup；
- 通过解析后的 execution cgroup ID 重新打开直接子目录；
- 验证进程 membership 与 `cgroup.events` populated 状态；
- 只在验证 empty 后移除 cgroup directory；
- journal reconciliation 区分 Preparing / Active / Stopping / Clearing / Empty / Uncertain；
- 两阶段清理：先 durable persist `Clearing`，再移除已验证 empty 的 cgroup，最后持久化 `Empty`；
- 已 quarantine 的异常目录不会被自动清理。

这些是**进程 containment boundary** 的生命周期与清理，不是 Harness 文件 Workspace 的删除策略。

### 6.3 测试证据

仓库已有 `tests/execution_orchestration.rs` 和真实 cgroup acceptance report。计划/报告记录了 launch-before-exec barrier、子进程/后代 containment、journal 故障恢复、真实 cgroup v2 dedicated subtree acceptance。

但仓库文档同时明确：systemd `Delegate=yes` service-level acceptance 与 daemon deployment 仍未完成；当前不应声称完整生产 Runner 或端到端 SEM dispatch 已就绪。

### 6.4 未发现的 Workspace 能力

在当前 Linux 默认分支 `src/` 与 `tests/` 中未发现以下完整实现：

- profileId/deliveryId → 本地 Workspace root 的目录分配；
- Workspace identity / ownership / claim；
- delivery replay 复用 Workspace；
- Workspace prepare partial failure recovery；
- Git clone/checkout/worktree/branch/base commit；
- Workspace 内容保留、隔离、删除或重试清理；
- Workspace disk/quota accounting；
- Workspace 与 Delivery evidence 的保留/释放联动。

Linux 的 cgroup directory 清理不能替代以上能力。

## 7. 跨平台能力矩阵

| 能力 | Windows Runner | Linux Runner | 证据结论 |
|---|---|---|---|
| 单 Computer 单执行槽位 | IMPLEMENTED + tests | containment core implemented; daemon/SEM integration gated | 两端设计方向一致 |
| 本地 per-execution 工作目录创建 | IMPLEMENTED | 未发现 | 不一致 |
| 相同 delivery 重放复用目录 | IMPLEMENTED（当前行为） | 未发现 | 不能作为统一合同 |
| 创建与复用结果区分 | 有 `DirectoryCreated` | 未发现对应 Workspace 类型 | Windows 已有基础，但回滚未正确使用 |
| Workspace 安全删除 | 部分实现，存在上述风险 | 未发现 Workspace 删除 | 两端均无统一能力 |
| Git clone / checkout / worktree | 未发现 | 未发现 | 未实现 |
| base commit / branch policy | 未发现 | 未发现 | OPEN |
| dirty / untracked / ignored evidence | 未发现 | 未发现 | OPEN |
| Workspace cleanup retry / quarantine | 未发现 | 未发现 | OPEN |
| Process cleanup 与 Workspace cleanup 分离 | 进程实现存在；Workspace 清理逻辑耦合于 admission rollback | cgroup cleanup 是 process containment | 需要统一概念合同 |
| durable Workspace journal / restart reconcile | 未发现独立 Workspace journal | 未发现独立 Workspace journal | OPEN |
| reparse-point / symlink hardening | 未证明完整 | cgroup root 使用 canonicalize/direct-child check；不等于普通 Workspace 防护 | 平台 threat model OPEN |

## 8. 建议的统一边界（Proposed）

不建议把 Windows 当前实现直接复制到 Linux，也不建议把 Linux cgroup 状态机扩展成 Workspace 状态机。

建议维持三类独立对象：

1. **Process / containment**：精确进程与 OS containment 的创建、停止、退出证明和清理。它决定计算执行槽位何时安全释放。
2. **Workspace**：Runner 本地文件目录、checkout/worktree、文件系统身份、保留和删除。它可以在进程退出后继续存在。
3. **Evidence / journal**：Delivery 证据、进程日志、journal、幂等 tombstone 与审计材料。各自按权威方的策略持久化/清理。

统一 Runner contract 未来可以要求平台适配器提供相同的语义结果，但不必要求 Windows 和 Linux 使用相同的系统 API 或文件系统实现。

在没有新决策前：
- 保持一台 Computer 一个执行槽位；
- 不引入同机多 Harness；
- 不批准自动递归删除 Workspace；
- 不批准固定 TTL；
- 不把 cgroup cleanup 视为 Workspace cleanup；
- 不把本地目录存在视为进程仍在运行；
- 不把远程 Git ref 视为本地 Workspace HEAD / dirty state 证明。

## 9. 建议后续顺序

### 优先级 1 — Windows Runner 缺陷修复（独立实现任务）

1. 拒绝 DeliveryId dot segments 并保证目录身份无歧义。
2. 仅回滚本次调用安全 claim 且新建的 Workspace；复用目录不得因 prepare/admission 失败被递归删除。
3. 增加复用后失败、点路径段、并发重复请求和 root containment 回归测试。
4. 明确 reparse point / junction 威胁模型和保护范围。

### 优先级 2 — 形成跨平台 Workspace 语义合同（保持 OPEN）

明确 Workspace identity、创建时机、重放/重试语义、准备失败恢复、保留 hold、删除资格、清理失败重试、磁盘记账与 journal 恢复。再决定哪些能力属于通用 Runner Core，哪些由 Windows/Linux adapter 实现。

### 优先级 3 — Git Workspace 与 Delivery 合同

另行决定单仓库/多仓库布局、clone vs worktree、base commit、branch/ref、未提交内容和 evidence manifest。不要让 SEM 读取本地文件系统或替 AI-PM 验收 Git Delivery。

## 10. 本轮结论与决策状态

- **已确认事实**：Windows 有基础 Workspace directory preparer；Linux 当前有 process/cgroup containment，但未发现 Workspace manager；两端都未发现 Git checkout/worktree 生命周期。
- **发现的实现风险**：Windows dot-segment path alias 和复用目录被失败回滚删除。
- **推荐动作**：先修复 Windows 两项清理风险，再做统一 Workspace contract 的 Owner 决策。
- **仍 OPEN**：Workspace 基数、创建时机、跨重试复用、Git Worktree、多仓库、branch/base、保留/清理授权、TTL、evidence manifest、平台路径安全与 journal。
- **不在本轮批准范围**：任何协议字段、状态机、API、数据库迁移、SEM 新职责、自动删除、固定 TTL 或同机并发。

