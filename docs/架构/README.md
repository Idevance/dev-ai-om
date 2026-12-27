# Idevance 架构

本目录存放 Idevance 项目级架构基线与跨系统设计。

> 本目录只是文档体系的一个章节。平台全貌与其他章节见[文档体系总入口](../README.md)；跨程序通信的线路契约正文在仓库根的 [`protocol/`](../../protocol/README.md)，本目录只提供架构层概览。

## 当前基线

- [SEM 通信协议概览](SEM-通信-协议-概览.md) — SEM 参与的各条跨程序协议（AI-PM↔SEM、SEM↔Runner 身份/数据通道、运维台）的关系、一次任务执行的完整通信链、关键设计不变量与当前状态；说明性文档，契约正文在 `protocol/`。
- [Runner 通信协议概览](Runner-通信-协议-概览.md) — Runner 视角的协议清单与生命周期、Windows/Linux 两平台实现对照、客户端义务红线；说明性文档，契约正文在 `protocol/`。
- [认知检索架构基线 V1](认知-检索-架构-基线-V1.md) — 在 PC、KB 和 S02 Requirement endpoints 之间提供统一的只读检索；保留领域所有权、确定性策略校验、受控遍历、证据来源追踪和评估门禁。迁移尚未完成；实现事实仍以来源仓库证据为准。
- [AI-PM 产品与系统架构基线 V1](Idevance-AI-PM-产品-与-系统-架构-基线-V1.md) — 从旧文档迁移整理而成，概述 Product/Project 边界、五阶段生命周期、PA-06 人类/Agent 权限边界、PA-07 任务编排，以及当前 SEM/Runner/Harness/MCP 职责边界。详细的历史来源文档仍处于迁移审查中。
- [AI-PM SDK 架构 V1（Accepted，实施未授权）](AI-PM-SDK-V1/README.md) — 将 `ai-pm-frontend` 演进为 pnpm workspace 下的 AI-PM Official SDK & Web Client 的目标架构、包边界、SDK API 设计、后端能力映射、迁移路线与 Owner Q1–Q10 决策记录；状态 `ARCHITECTURE ACCEPTED (2026-12-27) / PHASE IMPLEMENTATION NOT YET AUTHORIZED`，不构成任何 Phase 实施授权。

## 相关权威记录

- [HCI-01 AI-PM 上下文能力映射与差距分析 V0.1](HCI-01-AI-PM-上下文能力映射与差距分析-V0.1.md) — 基于固定 AI-PM 源码提交的定向只读检查，区分 Context Anchor、Context Items、Discovery Context Builder、Analysis Run Snapshot 与 Task RunContract，并映射到 HCI L1–L5；不是完整实现审计。
- [HCI-01 人机交互与目标驱动协作架构 V0.3](../设计/HCI-01-人机交互与目标驱动协作架构-V0.3.md) — HCI-01 的 Proposed 总体设计入口。

- [执行边界：SEM、Runner、Harness 与 MCP](../认知/执行-边界-SEM-运行器-执行框架-MCP.md)
- [AI-PM SEM 架构迁移评审](../治理/评审/AI-PM-SEM-架构-迁移-评审-2026-12-16.md) — 对历史 SEM 架构进行对账，并处置协议冲突。
- [DEV-DECISION-008 — 多任务并行执行](../开发/决策/DEV-决策-008-多-任务-并行-执行.md)
- [仓库/任务工作区生命周期设计 V1](../设计/仓库-任务-工作区-生命周期-设计-V1.md)
- [文档权威性与迁移策略](../治理/文档-权威-与-迁移-策略.md)
- [跨仓库文档迁移登记册](../治理/跨-仓库-文档-迁移-登记册.md)

## 维护规则

- 项目级架构权威统一集中在本仓库。
- 保留每份来源文档原有的批准状态和精确来源修订版本。
- 迁移摘要不得在未说明的情况下取代来源文档的全部章节。
- 设计意图不等于实现证据；代码、迁移、测试、CI 和运行时事实必须引用精确的实现基线。
- 将未解决的冲突及迁移处置结论记录在中央迁移登记册中。
