# 项目：Runner

- Project key: `runner`
- Repositories:
  - Windows: [luqizheng/smark-window-runner](https://github.com/luqizheng/smark-window-runner)
  - Linux: [luqizheng/smark-linux-runner](https://github.com/luqizheng/smark-linux-runner)
- Initial default branches: `main`（GitHub 元数据已核验）
- Relationship: SEM 管理下的跨平台执行端项目

## 项目边界

Runner 是一个统一管理项目，Windows 与 Linux 是两个独立执行端仓库，不应误登记为两个业务 Project。它们仍需分别跟踪代码、PR、CI、版本和平台特定能力。

## 目标

在受控执行环境中承接 SEM 授权的执行工作，并向 SEM 提供可核验的执行状态、进程生命周期和结果证据。

## 集成边界

- Runner 不拥有 AI-PM 的 Task / Run 业务状态或授权决策。
- Runner 只能执行来自受信任 SEM 路径的授权请求；执行身份、租约/代际、取消和恢复必须有明确契约。
- Windows 与 Linux 实现可以不同，但协议语义、状态和安全边界必须一致。
- 不得仅凭本地 Supervisor 测试或 README 声明推断 SEM 端到端链路已完成。

## 当前状态

截至 2026-12-07，本次直接核对两个仓库的 `main/README.md`，并检索了 Open PR：

- **Windows**：README 声明 REWRITE-01 已完成，当前实现为 C# / .NET 10 + WPF Desktop Agent，包含本地 Supervisor、Windows Job Object、执行日志、托盘 UI 和资源遥测；README 报告 232 项确定性/真实机器测试通过。SEM enrollment / WSS 与 AI-PM delegated-grant 集成仍受冻结契约约束，README 明确尚无协议客户端。不得把本地 REWRITE-01 完成等同于 SEM 端到端接入完成。
- **Linux**：README 描述独立 Rust process core 正在开发，具备 argv 启动、受限 stdout/stderr 捕获、字节安全脱敏、退出观察和 PID starttime 身份证据。该 process core 本身尚非 production-ready；执行槽释放仍要求验证 systemd scope/cgroup 为空并完成重启协调。SEM enrollment / key rotation 属于外部依赖，dispatch 集成等待正式协议/SDK。
- **PR 检索**：本次对两个仓库分别执行 Open PR 检索，均未返回 Open PR。该结果是本次检索快照，不代表不存在未推送分支或其他未公开工作。

以上是 README 与 PR 元数据级核验，不是源码审查、独立测试或生产就绪认证。后续状态变化应重新核对默认分支和对应证据。

## 证据与后续工作

- DEV-GOAL-001 / DEV-TASK-003
- 当前 gates：SEM Data Channel / enrollment / key lifecycle 契约冻结；Windows SEM 协议客户端与 AI-PM delegated-grant 集成；Linux daemon、launch-before-exec、systemd/cgroup 生命周期与重启恢复；双端执行取消、退出、uncertain 和单机唯一执行权 E2E。
