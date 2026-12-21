# DEV-TASK-113 — SEM ↔ Runner 双端常驻循环实现

- 状态：**进行中（In Progress）**
- 创建：2026-12-21
- 授权来源：Owner 会话指令「全部对一次，然后实现他们」（2026-12-21，本仓库控制会话内下达）。本指令同时取代 linux-runner 仓库内 LNX-03/LNX-06 的「等协议批准」hold（其引用的 RUNNER-DATA-CHANNEL-V1-DECISION-BRIEF 已被中心协议 `IVP-SEM-RUNNER-DATA-001` 1.0.0-draft.3 的 2026-12-15 收敛与传输批准取代）。
- 协议依据：`protocol/IVP-SEM-RUNNER-IDENTITY-001.md` 与 `protocol/IVP-SEM-RUNNER-DATA-001.md`，均 `1.0.0-draft.3`（**Draft**）。Draft 不自动构成实施授权；本任务以 Owner 指令为授权来源，符合 AGENTS.md §1.3 与 TB-006 的显式授权路径。
- 关联基线：`protocol/SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md`（W7 线）及其进度报告 §8 部署附录；TB-006/TB-007。

## 1. 目标

把 window-runner 与 linux-runner 的 SEM data 通道从「库代码/零实现」推进到「协议规定的常驻循环运行时」，使三方（SEM / window-runner / linux-runner）在 wire 与运行时两层对齐。

## 2. 范围

- window-runner：新增 `SemResidentLoop` 常驻循环（会话生命周期、心跳 15s、资源报告 60s、长轮询、durable 收单+回执、观测上报、release 停机处理）；修复对齐评审发现的 F-4/F-5/F-6 与 UI 文案；UI 增加「自动值守」开关与「启动已回执投递」手动按钮。
- linux-runner：新增 `src/sem_data/`（6 端点客户端 + 会话持久化 + fact journal）、`smark-runner-daemon` 守护入口 + systemd unit + 配置；观测映射（ExitObservation→exited、/proc starttime→started）；共享向量 fixture 补齐；supersede 仓库内过时 hold 注释。
- dev-ai-om：本任务契约、进度报告、结果归档、协议 §12/§13 消费方符合性证据补记（不改协议状态）。

## 3. 非目标（硬边界）

- SEM 服务端（`Idevance/sem`）任何改动。
- 协议语义修改或状态提升（wire-freeze 仍归 §14 ID-1/DD-2/DD-3/DD-5 门）。
- TLS / trusted ingress / 生产部署 / 真实 enrollment（ID-3，owner 已延期）。
- SEM 收单→**自动**启动 Harness（TB-007：taskId 引导线路字段必须先写入协议；`IVP-RUNNER-HARNESS-BOOTSTRAP-001` 仍 Draft 0.1.0）。window-runner 仅提供操作员手动启动按钮。
- 多执行并行（协议 §15 amendment 为 Draft，C3 单槽约束维持）。
- 替换 `C:\idevance\window-runner` 现有 Rust 占位部署物（部署动作另行授权）。

## 4. 输入与基线（评审时的精确来源）

| 来源 | 修订 |
|---|---|
| 协议规范 | dev-ai-om `bcbb2174`（draft.3） |
| window-runner | `f76138c`（线路代码与 PR #13 合并点 `0edb7bb` 一致） |
| linux-runner | `d28caee`（integration/linux-identity-r2；identity client 已合入 main `ae3d478`） |
| sem | `0f807ea`（runner 线路文件与部署基线 `8fd62dc` 零漂移） |
| 对齐评审 | 本任务 §6 结论；评审时无任何针对 window-runner SEM 客户端的既往独立评审（本次为第一份）；linux 侧安全评审见 sem 仓库 `docs/reviews/LINUX_RUNNER_SECURITY_REVIEW.md`（R2，2 项 P1 已修，2 项 P2 记录项） |

## 5. 交付物与验收标准

1. window-runner：`dotnet test` 全量绿（≥255 既有 + 新增循环测试）；新增测试覆盖心跳映射、410 续期、release→stop→observation 链、观测形状、journal 重发、关机 draining 最终心跳。
2. linux-runner：`cargo test` 全量绿（≥148 既有 + 新增）；新增 data wire/canonical/journal/循环状态机测试与 `runner-data-session-crypto-v1.json` 共享向量；Unix-cfg Docker 套件绿；clippy/fmt 干净（CI 同口径）。
3. dev-ai-om：进度报告与最终结果归档于 `result/DEV-TASK-113/`（含精确源 SHA 与测试证据）。
4. 双端不回归 identity 通道既有行为（共享向量不改动）。

## 6. 对齐评审结论登记（2026-12-21，本任务前置评审）

三方矩阵：identity 通道三方线路语义一致（域前缀、transcript 双份重建、受限域 JCS、错误分类、幂等锚均逐项核对一致；window-runner 与 linux-runner 的 `runner-identity-crypto-v1.json` sha256 逐字节相同 `01b54f84…`）。data 通道：SEM 服务端 Existing/Verified；window-runner 客户端类线路符合但零运行时接线；linux-runner 零实现。

window-runner 缺陷清单（本轮修复 F-4/F-5/F-6，F-1/F-2/F-3 由循环实现关闭）：

- F-1（P1）release offer 不执行停止，偏离协议 §5.4 client rule 3；UI 文案「receipted」不准确。
- F-2 heartbeat/resource-report/observation 客户端方法无运行时调用方。
- F-3 SEM→launch 桥未接线（本轮按 Owner 裁决以手动按钮接线，不做自动启动）。
- F-4（P2）断言 TTL 300s 未精确校验。
- F-5（P3）重试退避无 full jitter。
- F-6（P2）poll 响应 4 MiB 截断口径与规范不一致（ContentLength 预检 32 MiB 与字节检查 4 MiB 不一致）。

## 7. 风险

- 协议仍 Draft：若 draft.4 语义变化，需回归（两侧客户端均有共享向量与形状测试兜底）。
- linux-runner hold 的 supersede 需在本任务与对方仓库双侧留痕，防止后续会话按旧注释行事。
- 10.1.1.20 为真实部署实例，本轮一切验证仅用确定性测试与本地 fake handler；双边 live 冒烟需 Owner 另行批准。
