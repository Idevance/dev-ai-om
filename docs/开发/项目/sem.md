# Project: SEM

- Project key: `sem`
- Repository: [luqizheng/smark-sem](https://github.com/luqizheng/smark-sem)
- Initial default branch: `main` (GitHub 元数据已核验)
- Relationship: AI-PM 的执行管理与基础设施集成项目

## Purpose

提供独立的执行基础设施与执行消息/调度能力。SEM 与 AI-PM 之间的责任边界、协议版本、执行权威和 Runner 管理必须以双方当前正式契约为准。

## Integration Boundaries

- AI-PM 保持 Goal、Requirement、Task、Run、授权、交付和验收等业务权威。
- SEM 负责其正式契约范围内的基础设施派发与执行协调，不得产生第二套 Task/Run 业务状态权威。
- Runner 具体执行能力与 SEM 协议必须双边核对；不能将协议草案或旧 WSS 目标视为当前实现。
- 执行切换必须证明单一执行权、fencing、取消、恢复和失败隔离。
- SEM 相关各条协议的关系与完整执行通信链，见 [SEM 通信协议概览](../../架构/SEM-通信-协议-概览.md)；线路契约正文在仓库根 `protocol/`。

## Current Status

截至 2026-12-21（核对基线：sem main `0f807ea`）：

- **Runner 身份通道**（[IVP-SEM-RUNNER-IDENTITY-001](../../../protocol/IVP-SEM-RUNNER-IDENTITY-001.md)）与 **Runner 数据通道**（[IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)）均已 **Approved v1.0.0**，线路冻结于 `schema_version 1`；传输为 HTTP 长轮询 V1（负责人方案 A）。
- SEM 服务端身份/数据端点与 D-1 投递创建均为 Existing/Verified；sem-server 已部署（镜像 `git-0f807ea`），通道以受控 `internal-http` 模式启用。
- Windows 与 Linux 两侧 Runner 客户端均已实现并合并（[DEV-TASK-113](../任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md)）；两平台核心场景双边 live 一致性通过。
- 运维台读/写面（[IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md) v0.2.0）已批准并上线，`/runners` 六维状态来自数据通道心跳与资源上报。
- **未闭合**：AI-PM ↔ SEM 平台通道（[IVP-SEM-PLATFORM-001](../../../protocol/IVP-SEM-PLATFORM-001.md)）仍为 Proposed / Draft 0.2；Harness 自动启动引导协议未立项（TB-007）；TLS / 可信入口由负责人延期至 SEM 2.0 之后。

早期发现阶段的记录（PR #23/#24/#28 评审、WSS 取舍等）保留在 DEV-TASK-002 及其报告中，作为带来源的历史材料。

## Evidence / Follow-up

- DEV-GOAL-001 / DEV-TASK-002（初始发现）
- DEV-TASK-088~092（运维台）、DEV-TASK-113（双端常驻循环与协议批准）——[结果归档](../../../result/DEV-TASK-113/README.md)
- 当前 gates：IVP-SEM-PLATFORM-001 双边评审与冻结；Harness 引导协议立项；Linux 守护进程部署；ai-pm → SEM 派发桥接通；DATA-001 §15 多执行并行修正案的 provider 设计。
