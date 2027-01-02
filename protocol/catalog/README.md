# 协议目录

- 状态：**初始清单；协议细节尚未正式批准**
- 最后更新：2026-12-28（**IVP-AI-PM-KB-CUT-001** 经 DEV-REVIEW-149 修订轮 1 + **DEV-REVIEW-150 定向复核 APPROVE** 后由 Owner 批准 **Approved 0.1.1**（DEV-决策-033 D33-1；Active 待 §13 ②–④；批准 ≠ 实现授权）；**CUT 基线 §15 AMP-1 CUT payload 内容模型 V1.0 冻结**（DEV-决策-034 D34-4）；D34-3 授权一起实施；§3 congition 事实为 main `f8b748b`、4 crate）；2026-12-31：新增三份只读线路草稿 0.1.0（`IVP-PC/PROJC/KB-SERVICE-001`，登记 congition main `f2172a7` 现有只读面，未经评审）；§3 congition 事实更新为 6 crate（含 `kb-service`、`cut-sdk`）；2027-01-01：三份只读线路按 DEV-TASK-185 评审/审计结论修订为 Draft 0.1.1（新增 0.1.1 文件，0.1.0 原文保留；执行见 DEV-TASK-186；未评审/未批准）；2027-01-01：KB 只读线路按 Owner 对 DEV-TASK-186 R-2 的裁定（选 A）出 0.1.2 勘误草案（E-1，仅 §5.4 边界/§5.2 注记；0.1.1 原文保留；DEV-REVIEW-170 复核通过 APPROVE（2027-01-01）；已随 dev-ai-om PR #76 合并入 main（2027-01-01，merge `9f62b8bc`）；2027-01-01 由 Owner 批准为 **Approved 0.1.2**（[DEV-决策-038](../../docs/开发/决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md) D38-1；批准只更新状态头与 §14，E-1 正文未改））；2027-01-01 收尾：DEV-TASK-186 三个 PR 全部合并（dev-ai-om #75 `00b6f3e6`、#76 `9f62b8bc`；congition #5 `229b4c6b`）

本目录用于发现跨仓库的通信关系。某项关系被列入目录，并不能证明对应 API/事件已经存在，也不代表其契约已获批准。

## 1. 独立程序及预期通信界面

| 程序/轨道 | 领域职责 | 预期通信对象 | 协议状态 |
|---|---|---|---|
| KB | 知识库 | AI-PM/应用、PC、ProjC、检索/上下文组装消费者 | 待盘点；不预设线路契约 |
| PC | 产品认知 | AI-PM/应用、ProjC 关系引用、检索/上下文组装消费者 | 待盘点；不预设线路契约 |
| ProjC | 项目认知 | AI-PM/应用、PC 关系引用、仓库/代码证据生产方 | 待盘点；不预设线路契约 |
| SEM | 执行编排/状态 | AI-PM/应用、Runner、执行结果消费者 | 记录精确契约前，必须先检查现有实现 |
| Runner | 进程/执行工作节点 | SEM、执行环境、制品/证据服务 | 记录精确契约前，必须先检查现有实现 |
| Requirement | 需求生命周期 | AI-PM/应用、规划/编排，可能还包括 SEM | 新 V1 契约；需要设计 |
| AI-PM/应用 | 面向用户的工作流与编排 | 所有相关领域服务 | 必须先盘点当前集成路径；目标契约为 TBD |

## 2. 详细协议记录

| 协议 ID | 边界 | 中心详细记录 | 当前状态 |
|---|---|---|---|
| IVP-AI-PM-PC-CUT-001 | AI-PM ↔ PC 服务（CUT 线路：预留/提交/终态回调/PC 发起 Task 请求） | [AI-PM ↔ PC 服务 CUT 线路集成契约](../IVP-AI-PM-PC-CUT-001.md) | **已批准 0.1.1**（2026-12-23，DEV-TASK-128 交付 + DEV-REVIEW-128 评审/修复/定向复核闭环 + Owner「go」批准转正）；CUT 基线 §14 线路 TBD 的 PC 边界定案（HTTP/REST + TB-002 鉴权 + JCS 单一摘要 + 幂等/回调/长期 pending 规范块）；CUT payload 内容模型上报修订提案 AMP-1；**Active 待实现+双边验证（§13 ②–④）**；KB/ProjC 边界不在本记录内 |
| IVP-AI-PM-PROJC-CUT-001 | AI-PM ↔ ProjC 服务（CUT 线路：预留/提交/终态回调/ProjC 发起 Task 请求） | [AI-PM ↔ ProjC 服务 CUT 线路集成契约](../IVP-AI-PM-PROJC-CUT-001.md) | **已批准 0.1.0**（2026-12-25 Owner「143 批准」；DEV-REVIEW-143 独立评审 M-1…M-6 修复轮已落即修订轮 1 blob `6ae99aa1`，续轮定向复核随回填登记）；复用 PC 0.1.1 形状 + 设计候选 §8.1 绑定条件七项（单一摘要复用 / 长期非终态 / `/projc` 路由 + `service:"projc"` / 回调定位 `git_commit_sha`+`project_id`+`changed_paths` 无 anchor 维度 / `ref_kind` 扩展 `cut`/`proposal`/`projc_object`/`projc_relationship` / AMP-1 挂接 + Owner 排序 / `source="projc"` 命名空间隔离）；C-1…C-27；**批准≠实现授权：CUT 消费实现须另立任务；§13 守卫——ProjC 权威仓库建立前不得对任何 CUT 报告 `accepted`** |
| IVP-AI-PM-KB-CUT-001 | AI-PM ↔ KB 服务（CUT 线路：预留/提交/终态回调/KB 发起 Task 请求） | [AI-PM ↔ KB 服务 CUT 线路集成契约](../IVP-AI-PM-KB-CUT-001.md) | **已批准 0.1.1**（2026-12-28 Owner 批准，[DEV-决策-033](../开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) D33-1；DEV-TASK-180 WP-A：0.1.0 经 DEV-REVIEW-149（APPROVE WITH CHANGES，1 MAJOR + 4 MINOR）修订轮 1 + DEV-REVIEW-150 定向复核 APPROVE（首轮发现全部 CLOSED）；**Active 待 §13 ②–④**；批准 ≠ 实现授权）；复用 PC 0.1.1 / ProjC 0.1.0 形状 + KB 边界差异定案：`/kb` 路由 + `service:"kb"`、回调 accepted 证据 = `git_commit_sha`（权威）+ `changed_paths`/`paths_truncated`（**诊断字段**，AI-PM 对不合路径约定条目净化/丢弃并告警、不据此拒绝 accepted；**无 anchor / project 维度**，KB 单仓库）、`kb_document.ref_value` canonical = Document id、Task `ref_kind` = `cut`/`kb_document`、CUT 基线 §8.1 不加第二人工确认、**KB 权威仓库建立前不得报告 `accepted`** 守卫、回调 400 归入停止自动重发（`rejected_diagnostic`）；C-1…C-33；Q-2 增 V1 最小租户口径建议（部署级 allowlist + 未配置 fail-closed，WP-D 硬前置）；`kb-service` 不存在（WP-D 是否承接由 Owner 决定） |
| IVP-RUNNER-DIST-001 | smark-window-runner / smark-linux-runner ↔ ai-pm-frontend 镜像（构建期制品收纳）↔ 浏览器下载 ↔ Runner 自动更新消费（0.2.0 起） | [Runner 分发制品交接](../IVP-RUNNER-DIST-001.md) | **已批准 v0.2.0**（0.1.0 2026-12-23 Owner 指示落地；0.2.0 2026-12-24 Owner 批准合并 DEV-TASK-132 修订提案——manifest `buildNumber` 版本序权威 + 版本化制品路径 + Runner 消费方可观察行为 + JSON Schema §5.6 兼答 TBD-1；additive 零破坏；TBD-2…5/U1…4 开放） |
| IVP-AI-PM-HTTP-001 | AI-PM 后端 ↔ 前端/MCP 消费者 | [AI-PM HTTP API 清单](../IVP-AI-PM-HTTP-001.md) | 现有 API；待提取到路由级别 |
| IVP-AI-PM-CANDIDATE-INTAKE-001 | Goal-chat → AI-PM 候选材料交接 | [Candidate Intake Protocol](../IVP-AI-PM-CANDIDATE-INTAKE-001.md) | Draft 0.2.9（DEV-TASK-097/098/099/102/103 + 2026-12-31 阶段 1 实现级绑定 §23 + 阶段 2 Handoff Receipt → CUT 草案与确认入口实现级绑定 §24）；Owner-accepted semantic baseline with conditions；D-01/D-02/D-03/D-04/D-06/C-01/SEL-01 已裁决；Phase-1 服务端受理链路与 Phase-2 CUT 草案最小闭环已实现并记录物理 schema/指纹/授权/审计/来源绑定；Task/WorkPackage/Run、retention 与机器可读 schema 仍未完成；未启用、未 Owner 验收 |
| IVP-AI-PM-MCP-001 | 外部 Harness/Agent ↔ ai-pm 内嵌 `/mcp` | [内嵌 MCP 通信边界](../IVP-AI-PM-MCP-001.md) | 草稿 V0.2（OD-10，DEV-决策-014 D14-6；0.2.0 additive 26→27：`pm_resolve_execution` 执行引用解析，DEV-决策-028/DEV-TASK-157，ai-pm master `0c4157df` 已实现）；通道矩阵/27 工具权限表/错误模型/生命周期登记；通道③ `team_credential` 已实现并经首链演练通道③ HTTP 链实证；未决问题 Q-1…Q-14（含 TBD-D2：`pm_discovery_submit_proposal` 描述要求 DOCUMENT_WRITE 但无执行点，待裁决）；未经评审，不得据其 TBD 或示例臆造线路行为 |
| [IVP-SEM-PLATFORM-001](../IVP-SEM-PLATFORM-001.md) → **已批准 0.3.2**（0.3 基线 2026-12-25 Owner「按推荐」T-1…T-11（[DEV-决策-027](../../docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md)）；0.3.1 additive：`credential` wire 成员收编（WP-B 实现+评审闭环；sem `7f1e5c0` 部署实证）；**0.3.2 additive：§3.1.1 mcp_registration Authorization 值形态规则（Bearer 强制）**——首链演练断点 F 实测定案（裸值 iam 401；Bearer 27 工具全通），Runner MergeMcpEntry 修复随 DEV-TASK-154 收尾）；**批准 ≠ 实现授权：实现归 DEV-TASK-154 三工包（WP-B/WP-C 已实现收口、WP-A 评审收口中），Active 须实现+验证** |
| IVP-SEM-PLATFORM-001（定稿提案草案 2026-12-25） | AI-PM ↔ SEM（派发桥整合依据，历史候选文本） | [IVP-SEM-PLATFORM-001 定稿提案草案 2026-12-25](../IVP-SEM-PLATFORM-001-定稿提案草案-2026-12-25.md)（配套[设计候选 V0.2](../../docs/设计/SEM平台派发桥-设计候选-V0.1.md)） | **已整合（2026-12-25）**：经 [DEV-REVIEW-151](../../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md)（PASS WITH CONDITIONS，blob `d135066e` @ `b3cb1646`）+ 修订轮 1（blob `98312206` @ `119ebb88`）+ 定向复核 PASS（提交 `8b7e8983`）+ Owner「按推荐」批准（DEV-决策-027），R-1…R-9 已整合入 [IVP-SEM-PLATFORM-001 0.3](../IVP-SEM-PLATFORM-001.md)（Approved）；本文件保留为整合依据候选文本（历史留档），不再独立流转，规范效力以 0.3 记录为准 |
| IVP-SEM-RUNNER-IDENTITY-001 | SEM ↔ Windows/Linux Runner | [Runner 注册与身份](../IVP-SEM-RUNNER-IDENTITY-001.md) | **已批准 v1.0.0**（2026-12-21 Owner 裁决；双边核心 live 符合性 PASS；生产 enrollment 仍由 TLS/运行时门独立把守） |
| IVP-SEM-RUNNER-DATA-001 | SEM ↔ Windows/Linux Runner | [Runner 数据/执行通道](../IVP-SEM-RUNNER-DATA-001.md) | **已批准 v1.2.0**（v1.0.0 2026-12-21；1.1.0 2026-12-23 heartbeat `host_env`；**1.2.0 2026-12-26 additive：bound-release 受理即交付终结**——释放清占解锁 allocator/C3 双闸，sem `1b2aaed` 实现迁移 0017 回填，DEV-REVIEW-154-BP-B PASS；生产派发仍由 D-1 集成与运行时门独立把守） |
| IVP-SEM-RUNNER-INSTALL-001 | SEM ↔ Windows/Linux Runner（经 web ops 发起） | [Runner 安装命令通道](../IVP-SEM-RUNNER-INSTALL-001.md) | **已批准 v0.2.0**（v0.1.0 2026-12-24 Owner 批准：OC-1…OC-5、凭据 redaction + 白名单不变量 + 重启凭据不可得语义；v0.2.0 同日 Owner 批准合并 DEV-TASK-138 增量：`harness_guidance` 固定引导提示词（LLM 自装为主，opencode/codex 通道）+ `harness_discovery` 盘点命令 + discovery 端点 + reason_code ×5 + OC-138-1…5 确认；`harness_install` 语义零改动）；已批准≠生产启用授权：实现须独立授权任务，生产启用另授权（§13 ⑥；TBD-S1/TBD-C1 随实现交付，OPS-001 读面增量另线）；**0.2.1 已批准合并**（2026-12-24 Owner 批准）：reason_code 新增 `download_failed` @ download、仅 `harness_install`，发布次序 SEM 接受面先行（批准依据 [0.2.1 提案](../IVP-SEM-RUNNER-INSTALL-001-0.2.1-增量提案-草案-2026-12-24.md)） |
| IVP-SEM-OPS-001 | 浏览器运维台 ↔ SEM（经 Platform IAM） | [SEM 浏览器运维面协议（读+写）](../IVP-SEM-OPS-001.md) | **已批准 v0.3.0**（v0.2.0 Owner 2026-12-20 确认，088 A4；0.3.0 additive 2026-12-23 §5.6 Runner 读面 `host_env` + `device_id` 接线修复，SEM ops 路由与前端运维台已上线）：OpenAPI draft.2 全 8 端点 + JSON Schema 引用闭合（sem `270aadd`）；冲突/幂等枚举已对齐实现取证（D-15 §4.4）；TBD ①（操作员令牌机制）2026-12-21 定案：平台标准令牌（aud coder-micro-services/scope access/roles）+ SEM roles→scope 映射（sem `30898ce`）；② 部署配置值随 DEV-TASK-092 alpha 实配 |
| SEM-D1-ADR-001 | SEM 内部交付分配生命周期 | [D-1 异步分配/领取时绑定 ADR](../SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md) | 提议中；事务性发件箱；临时 epoch 1；领取时绑定；能力匹配暂缓 |
| SEM-D1-IMPLEMENT-001 | SEM 内部交付分配实施 | [D-1 实施任务](../SEM-D1-IMPLEMENTATION-TASK-001.md) | 已完成并合并到 `Idevance/sem` main（`89cb8d0`）；生产迁移/部署仍需单独授权 |
| SEM-D1-ROLLOUT-AUDIT-001 | SEM D-1 生产发布就绪情况 | [基于源代码的发布就绪审计](../SEM-D1-PRODUCTION-ROLLOUT-READINESS-AUDIT-2026-12-15.md) | 已记录源代码审查；生产发布仍受阻，待完成生产数据库容量评估/锁演练、部署配置、TLS 入口、监控及明确授权 |
| SEM-D1-CROSS-REPO-AUDIT-001 | SEM D-1 跨仓库部署与 Runner 就绪情况 | [跨仓库部署审计](../SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15.md) | 只读审计已完成；预览 Compose 不会启动分配器；Windows/Linux main 缺少 SEM 数据通道客户端；生产入口/清单及端到端预发布验证仍未完成 |
| SMARK-MCP-PHASE2-REVIEW-001 | SMARK-MCP 第二阶段网关外壳独立实现评审 | [独立评审报告](../SMARK-MCP-PHASE-2-GATEWAY-SHELL-INDEPENDENT-REVIEW-2026-12-15.md) | 源代码评审完成：Rust 引导程序已存在，但 MCP 传输/身份认证/Host/请求体/能力门禁尚未实现；当前分支领先 19 个提交、落后 5 个提交；第二阶段仍暂停，等待负责人明确恢复 |
| SEM-RUNNER-WINDOWS-IMPLEMENT-001 | SEM ↔ Windows Runner 消费方实现 | [Windows Runner HTTP V1 实施任务](../SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md) | Draft PR #13 中实施；Runner 仅启动/监督，Harness 通过 idevance-mcp 获取任务。MCP 审计涉及 `feat/phase-2-gateway-shell`：Rust 引导程序已存在，但 Streamable HTTP/身份认证/能力注册表/业务适配器仍不完整；分支暂停在 Gateway Bootstrap，PR #10 仍为开启/Draft。此前基于 DPAPI PromptBody 的消费路径已被业务执行方案取代；[进度](../SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md) · [MCP 能力审计](../SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md) |
| SEM-RUNNER-LINUX-IMPLEMENT-001 | SEM ↔ Linux Runner 消费方实现 | [Linux Runner HTTP V1 实施任务](../SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001.md) | 提议中的任务章程；需要重新审查仅身份候选方案；尚未获得实施授权 |
| IVP-MCP-AGENT-001 | 外部智能体 ↔ MCP 网关 | [MCP 智能体协议](../IVP-MCP-AGENT-001.md) | 提议中的 V1；仍存在实现缺口。负责人 2026-12-19 决定 1.0 alpha 不实施独立网关、Harness 采用 ai-pm 内嵌 `/mcp`；本协议保持提议状态，网关保持暂停（见 [执行边界 2026-12-19 附记](../../docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md)） |
| IVP-ARTIFACT-API-001 | AI-PM/平台客户端 ↔ Artifact Service | [Artifact Service API](../IVP-ARTIFACT-API-001.md) | OpenAPI 已批准；实现部分完成/P0 门禁仍待处理 |
| IVP-LMMS-SERVICE-APIS-001 | Idevance 消费方 ↔ LMMS 服务 | [LMMS API 清单](../IVP-LMMS-SERVICE-APIS-001.md) | 现有 OpenAPI 清单；待提取子协议 |
| IVP-AI-PM-NOTIFICATION-001 | AI-PM outbox worker ↔ LMMS notification-service（业务事件通知内部投递） | [AI-PM 业务事件通知投递](../IVP-AI-PM-NOTIFICATION-001.md) | **草稿 0.1.0（2027-01-02，DEV-TASK-188）**：`POST /notification/internal/notifications`，service-jwt `aud=notification-service`，`dedupe_key` 单事务幂等创建 `published` 公告 + 收件人/投递 + outbox 事件；TBD-1…TBD-9 开放；未实现、未评审、未批准；网关须隔离 `/v1/notification/internal/*` |

### LMMS 子协议位置

| 协议 ID | 服务 | 来源模式 | 状态 |
|---|---|---|---|
| IVP-LMMS-GATEWAY-001 | API Gateway | [中心清单](../IVP-LMMS-GATEWAY-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/api-gateway/openapi.yaml) | 路由级模式不完整；目前仅有清单 |
| IVP-LMMS-IAM-001 | IAM Service | [中心协议](../IVP-LMMS-IAM-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/iam-service/openapi.yaml) | 已有模式；已记录操作清单；字段审查待完成 |
| IVP-LMMS-TOKEN-001 | Token Service | [中心协议](../IVP-LMMS-TOKEN-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/token-service/openapi.yaml) | 已有模式；已记录操作清单；字段审查待完成 |
| IVP-LMMS-FILE-001 | File Service | [中心协议](../IVP-LMMS-FILE-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/file-service/openapi.yaml) | 已有模式；已记录操作清单；字段审查待完成 |
| IVP-LMMS-AUDIT-001 | Audit Service | [中心协议](../IVP-LMMS-AUDIT-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/audit-service/openapi.yaml) | 已有模式；已记录操作清单；字段审查待完成 |
| IVP-LMMS-NOTIFICATION-001 | Notification Service | [中心协议](../IVP-LMMS-NOTIFICATION-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/notification-service/openapi.yaml) | 已有模式；已记录操作清单；字段审查待完成 |

## 3. 未来领域服务协议位置

以下是**未来服务拆分的位置预留**，并不代表当前已存在独立服务端点。KB/PC/ProjC 的遗留 AI-PM 内实现已于 2026-12-17 退役（ai-pm PR #65，squash `194f2b49`）；独立重写归宿为 [`Idevance/congition`](https://github.com/Idevance/congition)，当前（main `f2172a7`，2026-12-31 核对）已落地 6 个 crate：`cognition-fs` 文件操作组件库、`pc-catalog` 内容模型库、`pc-service`、`projc-service`、`kb-service`（三者均已实现 CUT 消费面与最小只读面 `/v1/{pc,projc,kb}/...`）与 `cut-sdk`。只读面已按 2026-12-31 草稿登记（见下表）；未来的独立服务仍须获得新的、由提供方负责的 API/事件契约。Requirement 是正在重新设计的业务领域，目前并非已确认的独立服务/API。

| 未来协议 ID | 目标边界 | 当前事实 | 状态 |
|---|---|---|---|
| IVP-KB-SERVICE-001 | AI-PM 消费方 ↔ KB 服务 | `congition` `kb-service` 已实现最小只读面（`GET /v1/kb/documents`、`GET /v1/kb/documents/{id}`，Service JWT + 可选 tenant）；无检索、无 Product/Project 维度、无时间字段 | **Approved 0.1.2（E-1 勘误）**（2027-01-01 按 Owner R-2=A 裁定，见 [IVP-KB-SERVICE-001-0.1.2](../IVP-KB-SERVICE-001-0.1.2.md)；0.1.1 及其 0.1.0 保留；DEV-REVIEW-170 复核通过 APPROVE（2027-01-01）；已随 dev-ai-om PR #76 合并入 main；2027-01-01 由 Owner 批准为 Approved 0.1.2（[DEV-决策-038](../../docs/开发/决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md) D38-1）） |
| IVP-PC-SERVICE-001 | AI-PM 消费方 ↔ PC 服务 | `congition` `pc-service` 已实现最小只读面（`GET /v1/pc/anchors…`，锚点 + 对象列举/详情）；CUT 消费面已实现（域决策为 seam）；PC V1 服务设计候选仍 DRAFT | **0.1.1（修订；已随 dev-ai-om PR #75 合并入 main `00b6f3e6`；实现 PR congition#5 已合并 `229b4c6b`）**（2027-01-01 修订，见 [IVP-PC-SERVICE-001-0.1.1](../IVP-PC-SERVICE-001-0.1.1.md)；0.1.0 保留；为三份只读线路的基线形状） |
| IVP-PROJC-SERVICE-001 | AI-PM 消费方 ↔ ProjC 服务 | `congition` `projc-service` 已实现最小只读面（`GET /v1/projc/projects…`，Project 作用域）；无关系图、无代码文件读取端点、无检索 | **0.1.1（修订；已随 dev-ai-om PR #75 合并入 main `00b6f3e6`；实现 PR congition#5 已合并 `229b4c6b`）**（2027-01-01 修订，见 [IVP-PROJC-SERVICE-001-0.1.1](../IVP-PROJC-SERVICE-001-0.1.1.md)；0.1.0 保留） |
| IVP-REQUIREMENT-SERVICE-001 | AI-PM 消费方 ↔ 未来独立 Requirement 服务 | Requirement V1 业务设计尚未形成独立服务契约 | 仅预留未来位置 |

在服务边界、仓库所有权及 API/事件契约分别获得批准之前，不得实施这些未来位置预留的内容。

## 4. 协议 ID 分配与后续发现

当存在多个独立版本管理的交互时，不要创建宽泛的总括协议。每个通信边界和生命周期都应分配一个稳定的协议 ID。以上详细记录是当前经过核实的第一轮清单。

发现任何新边界时：

1. 确认提供方、消费者、负责人以及仓库/进程边界；
2. 分配协议 ID 之前，先检查当前代码和现有模式；
3. 使用协议模板创建中心详细规范；
4. 链接由提供方负责的机器可读模式和一致性测试；
5. 明确标记未知事项，在审查完成之前保留草稿/清单状态。

未来独立的 KB、PC、ProjC 和 Requirement 服务在第 3 节单独跟踪。不得将这些未来预留位置视为现有 API。SEM Runner 身份契约与数据通道契约相互独立；不得将它们合并为一个通用 Runner 协议。

## 5. 协议状态含义

- **清单位置（Inventory slot）**：已识别预期通信边界，但尚未核实精确的现有实现。
- **草稿（Draft）**：正在编写协议结构；不得据此假设可以实施。
- **提议中（Proposed）**：候选契约已完整，等待负责人/消费者审查。
- **已批准（Approved）**：契约已获批准，但实现可能尚未启用。
- **已启用（Active）**：已按照批准的契约实现并验证。
- **已弃用（Deprecated）**：已有替代方案；旧契约在明确的支持窗口内仍受支持。
- **已退役（Retired）**：已无受支持的消费者；保留历史规范。

## 6. 仓库发现要求

每个参与仓库都必须：

- 在根 README 和根目录 `AGENTS.md` 中链接本目录。
- 声明其实现或消费的协议 ID。
- 在实现仓库中保留本地 OpenAPI/protobuf/AsyncAPI/JSON Schema 或生成客户端制品，并链接回规范行为说明。
- 在新增、变更、弃用或退役协议时更新本地索引。
