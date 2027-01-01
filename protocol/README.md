# Idevance 协议注册表

- 状态：**提议中的全仓库协议治理基线**
- 负责人：Idevance 架构治理
- 最后更新：2027-01-01

## 目的

本目录是独立 Idevance 仓库、服务、进程、智能体、运行器及其他独立部署程序之间通信契约的可发现规范注册表。

任何与其他程序通信的独立运行程序，都必须在此处记录其通信契约，之后才能将该集成视为已具备实施条件。协议不仅仅是端点列表：其详细程度必须足以让两个团队独立实现、测试互操作性并诊断生产环境行为，而无需依赖未记录的假设或通过阅读源代码反向考古。

## 详细协议记录

- [CUT 协议基线 V1](CUT-PROTOCOL-BASELINE-V1.md) — AI-PM 将不可变且经用户确认的认知更新工作项分派给 KB、PC 和 ProjC，涵盖服务生成的请求 UUID、持久化 ACK、幂等回调和由服务发起的任务。KB 不增加第二个人工通用确认门禁；PC/ProjC 保留各自受保护的领域决策。行为基线已由负责人确认；传输绑定仍为 TBD；**AMP-1 CUT payload 内容模型 V1.0 已冻结（2026-12-28，DEV-决策-034 D34-4，§15）**；三服务共用同一套 CUT 通信机制、差异仅在域内处理（D34-1）。
- [IVP-AI-PM-PC-CUT-001](IVP-AI-PM-PC-CUT-001.md) — AI-PM ↔ PC 服务的 CUT 线路集成契约（预留/提交/终态回调/PC 发起 Task 请求）；**Approved 0.1.1**（2026-12-23），Active 待实现与双边验证。
- [IVP-AI-PM-PROJC-CUT-001](IVP-AI-PM-PROJC-CUT-001.md) — AI-PM ↔ ProjC 服务的 CUT 线路集成契约；**Approved 0.1.0**（2026-12-25），批准≠实现授权。
- [IVP-AI-PM-KB-CUT-001](IVP-AI-PM-KB-CUT-001.md) — AI-PM ↔ KB 服务的 CUT 线路集成契约（`/kb` 路由、无 anchor/project 维度、`ref_kind=cut|kb_document`）；**已批准 0.1.1**（2026-12-28 Owner 批准，[DEV-决策-033](../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) D33-1；DEV-REVIEW-149 修订轮 1 + DEV-REVIEW-150 定向复核 APPROVE，首轮发现全部 CLOSED；Active 待 §13 ②–④；批准 ≠ 实现授权）。
- [IVP-PC-SERVICE-001](IVP-PC-SERVICE-001.md) — AI-PM ↔ PC 服务只读读取线路（锚点列举 / 对象列举 / 对象详情）；Draft 0.1.0（2026-12-31 起草，登记 `congition` main `f2172a7` 现有只读面）；未经评审、不构成批准或实现授权；Q-1…Q-8 未决（用户级委托、检索、revision↔commit、代码读取）。（0.1.0 原文保留作审计对照；当前待审修订草案见 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md)，未批准）
- [IVP-PROJC-SERVICE-001](IVP-PROJC-SERVICE-001.md) — AI-PM ↔ ProjC 服务只读读取线路（项目列举 / 对象列举 / 对象详情）；Draft 0.1.0（2026-12-31）；复用 PC 基线形状，Project 作用域；未经评审。（0.1.0 原文保留作审计对照；当前待审修订草案见 [IVP-PROJC-SERVICE-001 0.1.1](IVP-PROJC-SERVICE-001-0.1.1.md)，未批准）
- [IVP-KB-SERVICE-001](IVP-KB-SERVICE-001.md) — AI-PM ↔ KB 服务只读读取线路（Document 列举 / Document 详情）；Draft 0.1.0（2026-12-31）；复用 PC 基线形状，单仓单 Workspace 无 Product/Project 维度；未经评审。（0.1.0 原文保留作审计对照；当前待审修订草案见 [IVP-KB-SERVICE-001 0.1.1](IVP-KB-SERVICE-001-0.1.1.md)，未批准）
- [IVP-PC-SERVICE-001 0.1.1（修订草案）](IVP-PC-SERVICE-001-0.1.1.md) — PC 只读线路 Draft 0.1.1（2027-01-01 按 DEV-TASK-185 评审/审计结论修订：P0-01/03/04/05/06、P1-01…05、X-1…X-6）；独立复核通过并获 Owner 授权实现，**已随 dev-ai-om PR #75 合并入 main（2027-01-01，merge `00b6f3e6`）**，实现 PR `congition#5` 已合并（`229b4c6b`）；文件头仍为起草时标注（协议文本未回写）；0.1.0 原文保留于 `IVP-PC-SERVICE-001.md`。
- [IVP-PROJC-SERVICE-001 0.1.1（修订草案）](IVP-PROJC-SERVICE-001-0.1.1.md) — ProjC 只读线路 Draft 0.1.1（2027-01-01 修订：P0-01/05/06、P1-01…05、X-1…X-6；关系图/代码读取/检索缺失显式标注）；独立复核通过并获 Owner 授权实现，**已随 dev-ai-om PR #75 合并入 main（2027-01-01，merge `00b6f3e6`）**，实现 PR `congition#5` 已合并（`229b4c6b`）；文件头仍为起草时标注（协议文本未回写）；0.1.0 保留于 `IVP-PROJC-SERVICE-001.md`。
- [IVP-KB-SERVICE-001 0.1.1（修订草案）](IVP-KB-SERVICE-001-0.1.1.md) — KB 只读线路 Draft 0.1.1（2027-01-01 修订：P0-01/02/05/06、P1-01…05、X-1…X-6；含 KB 授权责任声明、`document_id` 文法与时间字段缺失标注）；独立复核通过并获 Owner 授权实现，**已随 dev-ai-om PR #75 合并入 main（2027-01-01，merge `00b6f3e6`）**，实现 PR `congition#5` 已合并（`229b4c6b`）；§5.4 边界由 0.1.2 E-1 勘误；文件头仍为起草时标注（协议文本未回写）；0.1.0 保留于 `IVP-KB-SERVICE-001.md`。
- [IVP-KB-SERVICE-001 0.1.2（已批准）](IVP-KB-SERVICE-001-0.1.2.md) — KB 只读线路 Approved 0.1.2（2027-01-01 按 Owner 对 DEV-TASK-186 R-2 的裁定（选 A）仅勘误 §5.4 边界文本与 §5.2 注记（E-1）：`documents/` 不存在时未提供 cursor → 200 空页、提供无效/不匹配 cursor → 400 `VALIDATION_FAILED`（`invalid cursor:`）、提供合法 cursor → 200 空页；保留 0.1.1/0.1.0 原文）；**DEV-REVIEW-170 复核通过（APPROVE，2027-01-01）；已随 dev-ai-om PR #76 合并入 main（2027-01-01，merge `9f62b8bc`）；2027-01-01 由 Owner 批准为 Approved 0.1.2（[DEV-决策-038](../docs/开发/决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md) D38-1；批准只更新状态头与 §14，E-1 正文未改）**。
- [IVP-AI-PM-CANDIDATE-INTAKE-001](IVP-AI-PM-CANDIDATE-INTAKE-001.md) — Goal-chat → AI-PM 认知变更候选材料交接；Draft 0.2.4（DEV-TASK-097/098/099/100/101）；Goal-chat 1.0 Alpha 为 AI-PM 内部独立领域模块，不是独立微服务；用户委托与 OwnerScope 授权保留；未启用、未 implementation-ready。

- [IVP-AI-PM-HTTP-001](IVP-AI-PM-HTTP-001.md) — AI-PM 后端 HTTP API 与前端消费者清单。
- [IVP-SEM-PLATFORM-001](IVP-SEM-PLATFORM-001.md) — AI-PM ↔ SEM 执行消息契约。
- [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md) — Runner 注册、持有证明和密钥轮换；基于 SEM 实现形成的完整行为契约。
- [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md) — Runner 会话/心跳/资源/交付/观测通道；HTTP 长轮询 V1（负责人已批准方案 A）。
- [SEM-RUNNER-SURVEY-2026-12-15](SEM-RUNNER-SURVEY-2026-12-15.md) — 基于精确提交证据的三个仓库现状调查。
- [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md) — HTTP 长轮询与 WSS 的决策记录（批准负责人方案 A，2026-12-05）。
- [SEM-RUNNER-STATE-MACHINES](SEM-RUNNER-STATE-MACHINES.md) — 身份/会话/交付/执行状态机，以及 SEM ↔ AI-PM 状态映射。
- [执行边界：SEM、Runner、Harness 与 MCP](../docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md) — 负责人已确认仅通过 taskId 引导启动；Runner 负责启动/监督，Harness 通过 idevance-mcp 获取任务；首个目标为 OpenCode。
- [SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15](SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md) — 对独立 Idevance/mcp 设计状态、旧版 AI-PM /mcp Task/Run 工具、taskId/项目范围及 Harness 身份缺口进行只读审计。
- [SEM-RUNNER-ERROR-CODES](SEM-RUNNER-ERROR-CODES.md) — 两个 Runner 通道的汇总错误码表。
- [SEM-RUNNER-CONFORMANCE-TESTS](SEM-RUNNER-CONFORMANCE-TESTS.md) — 包含 32 个场景的跨平台一致性规范。
- [SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001](SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md) — Windows HTTP V1 身份/数据客户端与 Supervisor 集成任务；已获负责人授权，实施中（[进度报告](SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md)）。
- [SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001](SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001.md) — 提议中的 Linux HTTP V1 身份/数据客户端及 systemd/cgroup 集成任务；尚未获得实施授权。
- [fixtures/runner-identity-samples.json](fixtures/runner-identity-samples.json) 和 [fixtures/runner-data-samples.json](fixtures/runner-data-samples.json) — 共享结构样例消息（签名为占位符，不是测试向量）。
- [IVP-MCP-AGENT-001](IVP-MCP-AGENT-001.md) — 外部智能体 ↔ MCP 网关能力及身份边界。
- [IVP-ARTIFACT-API-001](IVP-ARTIFACT-API-001.md) — Artifact Service REST API 和操作状态。
- [IVP-LMMS-SERVICE-APIS-001](IVP-LMMS-SERVICE-APIS-001.md) — LMMS 服务 API 清单。
- [IVP-LMMS-GATEWAY-001](IVP-LMMS-GATEWAY-001.md) — API Gateway 公共入口；路由契约尚不完整。
- [IVP-LMMS-IAM-001](IVP-LMMS-IAM-001.md) — IAM API。
- [IVP-LMMS-TOKEN-001](IVP-LMMS-TOKEN-001.md) — Token Service API。
- [IVP-LMMS-FILE-001](IVP-LMMS-FILE-001.md) — File Service API。
- [IVP-LMMS-AUDIT-001](IVP-LMMS-AUDIT-001.md) — Audit Service API。
- [IVP-LMMS-NOTIFICATION-001](IVP-LMMS-NOTIFICATION-001.md) — Notification Service API。

## 进度跟踪

- [协议提取与仓库采用登记册](PROTOCOL-EXTRACTION-REGISTER.md) — 已核查的协议记录、仓库规则采用情况，以及尚未完成的字段级工作/一致性工作清单。

## 导航

- [协议编写标准](PROTOCOL-AUTHORING-STANDARD.md) — 每份协议必须包含的内容及其生命周期要求。
- [协议规范模板](PROTOCOL-TEMPLATE.md) — 创建新协议时复制使用。
- [协议目录](catalog/README.md) — 系统、通信关系、规范协议文档及其状态。

## 强制规则

1. 所有跨程序通信契约都必须登记在本目录中。
2. 每份协议都必须具有稳定标识符、负责人、状态、版本和兼容性策略。
3. 协议文档必须定义交互双方：生产方/客户端和消费方/服务器。
4. HTTP、RPC、消息总线、Webhook、文件系统交接、进程调用、MCP/工具调用和流式接口，只要跨越独立维护或独立运行的边界，都属于通信协议。
5. 任何实现都不得臆造未记录的字段、状态转换、重试行为、身份语义或错误处理方式。
6. 如果代码变更改变了对外可观察的通信行为，必须在同一变更集中更新协议文档，或明确证明协议保持不变。
7. 每个参与仓库都必须在自己的 `AGENTS.md` 和仓库 README 中链接到本注册表。
8. 每份协议都必须包含适合其传输方式的可执行或可复现一致性示例/测试。
9. 草案/TBD 协议是可见的规划记录，不代表可以基于猜测的语义进行实施。
10. 协议负责人拥有契约控制权。消费者可以提出变更，但不能悄悄重新定义由生产方负责的语义。

## 本目录应包含的内容

- 服务间 API。
- 事件/消息模式及投递语义。
- SEM ↔ Runner 契约。
- AI-PM/应用 ↔ KB、PC 和 ProjC 契约。
- 需求 ↔ 编排/执行契约。
- 在独立版本管理时的 MCP 服务器/客户端及工具调用契约。
- 智能体之间或程序之间的交接契约。
- 共享身份、关联、追踪、错误和版本约定。

同一进程、同一仓库内部的函数调用不需要独立协议文档，除非它们被有意公开为稳定的扩展/插件边界。

## 变更规则

协议变更就是契约变更。每次变更都必须明确兼容性影响、发布顺序、消费者迁移、弃用窗口和回滚行为。破坏性变更必须采用明确的新主版本协议，或单独获批的迁移策略。
