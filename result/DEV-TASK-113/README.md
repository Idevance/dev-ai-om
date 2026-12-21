# DEV-TASK-113 结果索引

任务：SEM ↔ Runner 双端常驻循环实现（契约：docs/开发/任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md）

| 材料 | 内容 | 创建 | 来源 commit | 验证状态 |
|---|---|---|---|---|
| 三方对齐评审（会话内完成，本索引摘录） | identity 通道三方线路一致；data 通道缺口 F-1~F-6 | 2026-12-21 | dev-ai-om bcbb2174 / window-runner f76138c / sem 0f807ea / linux-runner d28caee | 评审结论完整，静态逐项核对 |
| WP-A window-runner | SemResidentLoop + SemFactJournal + SemWireShapeMapper + F-4/F-5/F-6 修复 + UI 接线（自动值守开关、手动启动已回执投递、协调退出 draining 心跳） | 2026-12-21 | smark-window-runner feat/sem-resident-loop @ d7d159f（基线 f76138c） | 全套 268/268 通过（本机 .NET 10；新增 13 项循环/映射/journal 测试） |
| WP-B linux-runner | sem_data 模块（wire/client/store/runner_loop）+ smark-runner-daemon + 共享 data-session 向量 + LNX-03/LNX-06 hold supersede | 2026-12-21 | smark-linux-runner feat/sem-data-channel @ （plan.md supersede 为分支头） | **Linux 套件 CI 全绿 @ a7e8b32**（fmt/clippy/全量测试含共享向量；修复链 fmt→前缀→clippy mut→signal feature） |
| SEM 服务端 | 零改动（Existing/Verified 基线 0f807ea） | — | — | 不适用 |

## 边界声明

- 两份协议仍为 Draft（1.0.0-draft.3）；本轮为 Owner 指令授权的 Draft 实现对照，不构成 wire-freeze 或生产部署授权。
- 自动启动 Harness 未实现（TB-007，taskId bootstrap 协议未批准）；window-runner 仅提供操作员手动启动按钮。
- 双边 live 冒烟（对 disposable SEM 环境）为可选下一步，需 Owner 另行批准（真实 enrollment 属生产门）。

## 2026-12-21 收尾处置（Owner 授权控制会话执行）

- 双分支合并推 main（window `ee1bd23` / linux `08e5fb6`）后按清理惯例删除已合并分支（本地+远端）。
- WPF Desktop Agent 部署替换 `C:\idevance\window-runner`（Rust 占位符移除），已驻留运行（PID 7940），登录自启已注册（Run\SmarkWindowRunnerSpike → WindowRunner.Desktop.exe --autostart）。
- 生产注册完成：computer `18cf7a24` / runner `9f592a4e`（key v2），心跳 15s 节拍流入生产 sem-server（healthy/accepting），身份存于 WPF 默认 DPAPI 库。
- disposable conformance 环境（sem-server-conf/sem-pg-conf @18081 + 数据目录）已拆除；如需复跑按 LIVE-CONFORMANCE 文档的环境节 + run-sem.sh 模式重建（独立 postgres + 独立信任锚 + SEM_SERVICE_KEY_PATH 数据目录 700 且属主=容器用户）。
- 未完成项（开放）：linux alpha 主机 daemon 部署（需该主机访问方式）；ai-pm→SEM 派发桥核实/接通；bootstrap 协议批准后启用自动启动 Harness。

- 分支清理（2026-12-21，Owner 授权）：window-runner 远端 13 个超换分支已删除（tips 记录如下，SHA 仍可从本地克隆对象恢复）；linux-runner integration/linux-identity-r2 已将 LNX-07 评审文档 cherry-pick 进 main（e2f6703）后删除，fix/lnx-07-real-cgroup-acceptance（tip e1f8390）已删（其交付内容经 PR #19 在 main）。
  - origin d1b1628
  - origin/docs/external-agent-boundary 134703d
  - origin/docs/idevance-public-brand-2026-12-08 e6ac03b
  - origin/docs/runner-boundary-readme-v2 3be3e91
  - origin/docs/runner-boundary-readme-v2-clean e745f7f
  - origin/docs/runner-responsibility-boundary-v1 fa6e8f8
  - origin/feat/windows-csharp-wpf-spike-01 859e3dc
  - origin/feat/windows-execution-engine-01 102fd79
  - origin/feat/windows-runner-rewrite-01 a7f6697
  - origin/feat/windows-sem-identity-r2 adc5174
  - origin/feat/windows-sem-identity-v1 c287991
  - origin/feat/windows-sem-mutual-key-rotation-v1 eb5382c
  - origin/fix/workspace-path-and-rollback-safety cdc3ced
