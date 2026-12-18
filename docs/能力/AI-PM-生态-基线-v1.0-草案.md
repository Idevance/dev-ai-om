# AI-PM 生态基线 V1.0

- **状态：** 草案——待独立评审和 Owner 批准
- **观察日期：** 2026-12-08
- **范围：** AI-PM、SMARK-SEM、Artifact Service、Linux Runner、Windows Runner、SMARK-MCP 和 LMMS
- **目的：** 为 DEV-GOAL-001 建立跨仓库的产品、架构、实施和集成基线。
- **权威性：** 本文是有证据支持的快照，不能替代 `ai-pm` 中的规范产品/架构决策、仓库源码或已批准的 cognition 对象。

> 本基线有意采取保守口径。仓库存在、设计已冻结、Draft PR 的 CI 变绿，或配置中出现容器 tag，都不能单独证明能力已集成。每项状态只适用于明确声明的范围和精确源码基线。

## 1. 执行摘要

AI-PM 生态由相互协作的控制平面、执行、Artifact、身份/文件和外部 Agent 集成组件构成。它并非从七个彼此独立的仓库起步。

当前架构方向：

- **AI-PM** 拥有产品/项目/任务/Run 业务权威、规划、需求、审批、交付治理和人工验收。
- **SMARK-SEM** 拥有基础设施级执行协调、Runner 身份/会话、交付传输、进程观察和资源生命周期。它不能成为第二套 AI-PM 业务权威。
- **Linux Runner / Windows Runner** 拥有各自主机平台的进程监督和执行隔离。
- **Artifact Service** 拥有通用 Artifact 元数据、不可变版本、生成任务和生成器执行；**LMMS File Service** 拥有文件字节和对象存储生命周期。
- **LMMS** 提供共享身份/JWT/JWKS、文件服务及相关平台 SDK/服务能力。
- **SMARK-MCP** 是面向桌面/外部 Agent 的目标远程 MCP 网关。在共存期间，AI-PM 内嵌的 `/mcp` 仍是当前实际运行的 MCP 路径。
- **KB、PC 和 ProjC** 仍是 AI-PM 中彼此独立的认知领域。Runner 来源的 Evidence 导入 ProjC/PC 尚未实现。

**总体结论：** AI-PM 核心产品和若干基础设施服务已经实现，控制平面集成也有相当程度的源码级覆盖。但完整的七仓库执行与验收链条**尚未通过端到端证明**。最重要的缺口是从 SEM 服务端 Data Channel 实现过渡到真实 Linux/Windows Runner client 和主机接线，随后还需完成 AI-PM Run 对账以及受人工治理的 Delivery/Review/Acceptance。

## 2. 证据基线

### 2.1 精确默认分支提交

七个 ref 均于 2026-12-08 09:15 +08 重新核验，与本基线使用的源码审计锚点一致。

| 仓库 | 默认分支 | 精确 HEAD | 当前权威范围 |
|---|---|---|---|
| [ai-pm](https://github.com/luqizheng/ai-pm) | `master` | [`c966f7c`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5) | 产品/平台源码、DB、API、测试和 CI |
| [smark-sem](https://github.com/luqizheng/smark-sem) | `main` | [`4c4bce7`](https://github.com/luqizheng/smark-sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9) | 执行协调和 Runner 协议源码 |
| [smark-artifact-service](https://github.com/luqizheng/smark-artifact-service) | `main` | [`972fd72`](https://github.com/luqizheng/smark-artifact-service/commit/972fd726c57ce314221af6f554cd957a37169ef0) | Artifact API、worker、元数据/版本和生成源码 |
| [smark-linux-runner](https://github.com/luqizheng/smark-linux-runner) | `main` | [`0e13568`](https://github.com/luqizheng/smark-linux-runner/commit/0e135683adf4744a845b8d80a33857c07287e264) | Linux 主机进程/监督源码 |
| [smark-window-runner](https://github.com/luqizheng/smark-window-runner) | `main` | [`1203a07`](https://github.com/luqizheng/smark-window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460) | Windows 主机进程/监督源码 |
| [smark-mcp](https://github.com/luqizheng/smark-mcp) | `main` | [`4343c87`](https://github.com/luqizheng/smark-mcp/commit/4343c87d5008f749d8bb6e38d16f67862f226a40) | 远程 MCP 网关设计和当前 main 实现 |
| [lmms](https://github.com/luqizheng/lmms) | `main` | [`5bfb5ad`](https://github.com/luqizheng/lmms/commit/5bfb5ada154feba07b3cd55aba4e191e56e7e508) | 共享身份、文件服务和 SDK 源码 |

以上是固定到所列提交的移动分支观察。任何实施决策都必须刷新相关仓库 HEAD，并重新检查精确源码。

### 2.2 状态术语

统一使用以下状态值：

- `IMPLEMENTED` — 所述行为已存在于当前默认分支，并有相关源码/测试证据。
- `PARTIALLY_IMPLEMENTED` — 已实现有意义的子集；明确列出缺失路径和限制。
- `DESIGNED` — 存在完整设计/契约，但尚未确认当前默认分支已实现。
- `PROPOSED` — 存在未合并的实现或决策提案。
- `UNKNOWN` — 证据不足、不可用或未经核验。

Draft PR 不属于默认分支实现。CI 成功只验证精确受检提交和对应 jobs。进程成功退出不等于产品正确；Artifact READY 不等于 Task 交付；交付不等于评审；评审不等于人工验收。

## 3. 产品与权威边界

| 组件/领域 | 拥有的职责 | 不得拥有的职责 |
|---|---|---|
| AI-PM | Goals、Projects、Requirements、Design/ADR、Task Plan、Tasks、业务 Run 状态、业务审批、Delivery/Review/Acceptance、产品/认知权威 | 主机进程监督或第二套 Runner 执行权威 |
| SEM | Runner 身份/会话、基础设施准入、不透明执行交付、进程/资源观察、release handoff 和恢复记录 | Project/Task 业务状态、AI-PM 审批、HIR/Barrier 或业务完成状态 |
| Linux Runner | Linux 进程监督、cgroup/资源隔离、本地执行和进程事实 | Project/Task 业务权威或正式认知发布 |
| Windows Runner | Windows Desktop Agent/Supervisor、Job Object 隔离、本地执行和进程事实 | Project/Task 业务权威或正式认知发布 |
| Artifact Service | Artifact 元数据、不可变版本、生成任务、生成器适配器和技术就绪状态 | 业务审批、Task 验收或文件服务/对象存储权威 |
| LMMS | Token/JWT/JWKS、File Service 和共享平台 SDK/服务能力 | AI-PM 业务 Task/Run 权威 |
| SMARK-MCP | 远程 MCP 协议、连接上下文、面向客户端的 tool/resource/prompt 接口 | AI-PM 业务逻辑、数据库访问、任务调度或 Agent 执行 |
| KB | 可复用知识资产、文档、修订、记忆、引用和检索证据 | 作为竞争权威管理产品或仓库事实 |
| PC | 产品语义、能力、功能、Actor、Scenario、流程、规则和决策 | 仓库实现事实 |
| ProjC | Project/仓库身份、技术栈、仓库模块和技术证据/关系 | 产品 Feature 语义或产品级权威 |

### 3.1 AI-PM 认知边界

- **KB** 拥有可复用知识和证据。文档修订内容是权威，搜索索引是派生数据。仍然需要人工确认/发布。
- **PC** 指 Product Cognition。其正式生命周期为 revision/proposal/人工审批/published version。被检查的实现按 Project 范围限定；产品级共享权威仍是单独待决事项。
- **ProjC** 指 Project Cognition。被检查的对象模型有三个 seed 类型：`repository`、`tech_stack`、`repository_module`。ProjC repository module 不是 PC feature module。
- Requirements、Design、ADR、Tasks、Runs、Deliveries 和执行记录保留各自领域的所有权。
- Runner 来源技术证据必须进入受治理的 candidate/source/proposal 路径；不得直接写入已发布的 ProjC 或 PC。
- 当前 PC Evidence 支持将 `test_result` 附加到对象修订，但尚未证明存在完整的 Run/Delivery/attempt/verifier/environment 溯源契约。

## 4. 历史演进

以下是有证据支持的选定时间线，并非逐 commit 完整历史。

| 日期 | 组件 | 里程碑与意义 |
|---|---|---|
| 2026-07 起 | LMMS | 现有服务/SDK 历史早于当前 AI-PM 和集成仓库。 |
| 2026-10-29 | AI-PM / 原 smark-pm | 初始平台 workspace/schema 脚手架；当前 `ai-pm` 仓库保留早期 smark-pm Git 历史。 |
| 2026-11-07 | 遗留 AI-PM Runner | 引入 `apps/ai-pm-runner`，作为 MCP 自主 claim 客户端/进程适配器，具备 spawn/reap/terminate、heartbeat/lease 和结果提交。 |
| 2026-11-20–22 | AI-PM PA-07 | 执行编排架构和实现验收。PA-07 验收结果为 `APPROVED_WITH_LIMITATIONS`：12 项已核验、5 项部分实现、3 项未实现；内部 Runner CI 仍待完成。 |
| 2026-11-24 | Artifact Service | ART-00 审计了现有 Viz/DocProc/SeeCode/File Service/RustFS 能力；ART-01 定义独立 Artifact 契约；ART-02 确定委派和文件生命周期前置条件。在该审计时点尚无独立通用 Artifact Web Service。 |
| 2026-11-25 起 | SEM | 建立平台/SEM 权威边界：AI-PM 保留业务状态；SEM 拥有基础设施执行协调。 |
| 2026-11-29 | AI-PM / SEM | AI-PM 面向用户的 Cognivance 品牌重塑保留了仓库历史。SEM 仓库拆分最初迁移了 23 份架构文档和 6 份部署审计文档；没有将 AI-PM 中独立的 SEM 运行时实现整体搬迁。 |
| 2026-12-02 | AI-PM 集成 | 四仓库预览集成将 AI-PM 与 SEM/Artifact 及 LMMS 1.9.0 依赖工作接通。此时点早于后续 Runner/MCP 仓库拆分。 |
| 2026-12-03 | Linux / Windows Runner | 创建 OS 专属 Runner 仓库。Windows 后续从 Rust 转向 C#/.NET 10 WPF。 |
| 2026-12-04–05 | SMARK-MCP | 创建专用网关仓库；V1 架构/安全设计集确定、合并并冻结。 |
| 2026-12-08 | 跨仓库评审 | SEM Data Channel R3 并发发现已在 PR #28 精确 HEAD 上通过独立评审；协议 Owner/wire-freeze 门禁仍未完成。Artifact 公共发布路径在绿色 Draft-head CI 下仍未实际发布。 |

历史证据和精确 commit 链接见：[生态证据清单](../dev/reports/ecosystem-evidence-inventory-2026-12-08.md)。

## 5. 当前能力基线

以下状态仅限于 §2 所列精确默认分支基线上的对应能力切片。

| 能力 | 状态 | 有证据支持的范围 | 剩余缺口 |
|---|---|---|---|
| AI-PM Project/Requirements/Design/Task 管理 | `PARTIALLY_IMPLEMENTED` | 主要 S01–S05 路径具备核心领域服务、migrations、API 和已接入 UI；Requirements、Design/ADR、Task Plan、Work Item 和人工审批门禁已存在。 | 部分 UX 交接和端到端流程仍未完成；整体产品工作流尚未全部验收。 |
| AI-PM AI 协作/上下文 | `PARTIALLY_IMPLEMENTED` | Conversation/context anchors/items、服务端上下文注入、response envelopes 和交互写回已存在。 | 回复生成默认受 feature flag 关闭；完整 Context/Sources/Results/Actions/History UX 和权限覆盖仍待完成。 |
| AI-PM Run/Execution/Delivery | `PARTIALLY_IMPLEMENTED` | 平台 Run 控制平面、claim/lease/generation fencing、events、SEM SDK adapter、submit/sync/release 集成已存在。 | 尚未证明真实 SEM→Runner→Harness 执行、进程退出对账、Delivery/Review/人工验收 E2E。 |
| AI-PM 内嵌 MCP | `IMPLEMENTED` | 无状态 Streamable HTTP `/mcp`、26 个 tools、human JWT 和 cpk_ 身份通道、权限门禁及 project membership/executor 检查。 | 当前 E2E 尚未认证部分 MCP 结果交付和外部 commit 采纳路径。 |
| AI-PM ↔ SEM Platform API | `PARTIALLY_IMPLEMENTED` | AI-PM 消费 SEM SDK；SEM main 上已有签名 submit/get/release 和 Inbox 幂等。 | 不能据此证明 Runner 消费 Data Channel 或真实执行 E2E。 |
| SEM Runner Identity HTTP | `PARTIALLY_IMPLEMENTED` | SEM main 包含 enrollment/authentication challenge 流程、在线 key rotation 和 enrollment-code revocation 服务，并有源码/测试。 | Runner-generation revoke 和 B-same re-enrollment 尚未进入 main；Linux/Windows identity-client 集成和完整客户端生命周期仍不完整。 |
| SEM Runner revoke / B-same re-enrollment | `PROPOSED` | Draft SEM PR #35 实现 generation 范围 Runner revoke、失效未使用的 enrollment codes，并定义 B-same re-enrollment；精确 HEAD CI 为绿色。 | PR #35 仍为 Draft/未合并；独立安全评审、Owner/生产门禁以及 Linux/Windows client 一致性仍待完成。Identity revoke 不会隔离进程或释放执行 slot。 |
| SEM Runner Data Channel V1 server | `PROPOSED` | Draft PR #24/#28 上存在协议设计和相当完整的服务端实现；PR #28 的 R3-01/R3-02 已在精确 HEAD `1e29520cfd` 通过评审，精确 HEAD CI/契约校验为绿色。 | 尚未合并到 SEM main，也未 wire-freeze；§14.2/§14.3 Owner 决策、§14.5 validator 覆盖和 §14.4 对账边界仍未完成。 |
| Linux Runner 本地 supervisor | `PARTIALLY_IMPLEMENTED` | main 上已有进程 core/profile/cgroup 和本地 launcher 基础。 | SEM Data Channel client、daemon/host 接线、真实 enrollment/dispatch/receipt 路径尚未进入 main。 |
| Windows Runner 本地 supervisor | `PARTIALLY_IMPLEMENTED` | main 上已有 .NET 10/WPF Supervisor、Job Object 隔离、journal 和操作员 UI 基础。 | SEM Data Channel client 和 host 接线尚未进入 main；相较 HTTP V1 草案方向，Windows WSS 说明已过时。 |
| Artifact Service 核心 | `PARTIALLY_IMPLEMENTED` | main 上已有 API/worker、SeeCode adapter、不可变 Artifact versions 和 File Service 集成。 | 仅受控 DEV 集成；完整业务交付/验收和运行时部署尚未证明。 |
| Artifact 公共发布 | `PROPOSED` | PR #34 增加手动 crates.io/GHCR/GitHub Release workflow；精确 Draft HEAD `f87e0eddd1` 上 3 个 checks 全部成功。 | PR 仍为 Draft；必需的 Environment reviewers/allowed refs、CRATES secret、GHCR package access/protection 和实际发布均未核验/未执行。 |
| AI-PM Artifact 委派 | `PARTIALLY_IMPLEMENTED` | Delegating publisher/API adapter 和 JWKS 暴露已存在；SDK 从内部 Kellnr 解析。 | 当前 signer 仅为纯 RS256；持久化委派签发/撤销账本尚未实现（DEV-TASK-020 仅有设计）。 |
| LMMS SDK 集成 | `IMPLEMENTED` | AI-PM Cargo.lock 从内部 Kellnr 解析 `digua_file_sdk`、`digua_common_jwt`、`digua_common_consul` 1.9.0。 | LMMS v1.9.0 GitHub Release 对象不存在；镜像发布和部署运行时版本尚未核验。 |
| SMARK-MCP 架构 | `DESIGNED` | V1 架构、能力目录、上游契约、威胁模型和路线图已存在。 | 设计不等于运行中的网关，也不构成迁移授权。 |
| SMARK-MCP 网关外壳 | `PROPOSED` | Draft PR #10 包含 workspace/health/readiness 外壳和 CI。 | main 上没有 MCP route、auth edge、上游 adapter 或业务 tools。 |
| KB | `PARTIALLY_IMPLEMENTED` | 人工门禁的 Document revision 确认/发布、Memory review 结构和索引路径已存在。 | Document-to-Memory extraction 未接通；Document/Memory 仍绑定 Project；在已测试 V1 路径中 KB retrieval 不可用。 |
| PC | `IMPLEMENTED` | 结构化对象、修订、提案、人工审批、已发布版本、带类型关系和 Evidence 已存在。 | 产品级共享权威尚未实现/决策；并非所有跨领域边都已播种。 |
| ProjC | `IMPLEMENTED` | Repository/tech-stack/module 对象、Evidence 和人工治理的提案/发布已存在。 | Relationship authoring 路径未完全接通；被审计源码基线中仍存在 revision immutability guard 不对称问题。 |
| Unified Retrieval | `PARTIALLY_IMPLEMENTED` | REST query endpoint、planner/validator、PC channel、受控 traversal、fusion 和 evidence assembly 已存在。 | 已测试 V1 中 KB retrieval 不可用；vector/embedding 仍受门禁限制。 |

详细源码/测试/migration 证据见 [AI-PM 能力基线](ai-pm-capability-baseline.md) 及 §9 中链接的领域审计。

## 6. 跨仓库执行与交付链

### 6.1 预期执行链

```text
Human Goal / authorization
        |
        v
AI-PM Project / Requirement / Plan / Task
        |
        v
AI-PM Run control plane
        |
        | signed Platform API: submit / get / release
        v
SMARK-SEM Platform API / Inbox
        |
        | Runner Data Channel V1（Draft；wire 尚未冻结）
        v
Linux Runner / Windows Runner clients（默认分支尚无）
        |
        v
Host Supervisor -> external Agent / Harness process
        |
        | receipt / process observation / release handoff
        v
SMARK-SEM -> AI-PM Run reconciliation
        |
        v
Artifact / Delivery -> Review -> Human Acceptance
```

**当前证据：** AI-PM↔SEM 控制平面 SDK 路径和 SEM 身份服务已存在。SEM Data Channel 服务端实现位于 Draft 分支，并已通过 R3 并发评审；但 Linux/Windows Data Channel client 和主机/daemon 接线尚未进入各自默认分支。现有 S05 E2E 使用 fake executor。因此完整的真实执行链尚未建立。

### 6.2 遗留 Runner 过渡

AI-PM 的 `apps/ai-pm-runner` 仍存在于 AI-PM main，并保留 build/package/distribution 接口。AI-PM 计划文档将其作为 `AI_PM_RUN_DISPATCH=off` 时的 preview fallback。PR #26 提议退役，但仍为 Draft 且 checks 失败。Linux Runner 计划将旧 AI-PM process engine 作为复用基础；Windows Runner 则是独立的 .NET Supervisor。该过渡属于分阶段重构，不是已完成的一对一迁移。

在 successor 行为、控制平面权威、进程生命周期、恢复能力和 exact-one-executor E2E 获得验收前，不得删除或宣告遗留路径退役。

### 6.3 Artifact 与文件链

```text
AI-PM business authorization
        |
        | short-lived delegated grant（当前 signer 缺少持久化签发账本）
        v
Artifact Service API / immutable Version / Generation Job
        |
        v
LMMS File Service -> RustFS object bytes
        |
        v
AI-PM Delivery / Review / Human Acceptance
```

Artifact Service 拥有元数据/版本/生成；LMMS File Service 拥有文件字节。当前 AI-PM Compose 对内部 JWKS/File Service URL 显式启用 `ARTIFACT_ALLOW_INTERNAL_HTTP=true`；这是受控私有网络明文策略，不是 TLS。Compose 镜像 pin 不能证明 registry 中存在对应镜像或运行时已部署。AI-PM 目标主机部署和五链 E2E 验收仍未勾选完成。

### 6.4 MCP 共存与迁移

AI-PM 内嵌 `/mcp` 仍是当前实际运行路径。其 26-tool 实现与 AI-PM PgPool 和应用服务耦合；直接搬迁该 crate 会连同业务权威一起迁移。SMARK-MCP 是远程网关设计，当前只有 Draft health/readiness 外壳。Phase 3 需要上游 AI-PM REST/API 接口。迁移经过评审前继续共存，不进行 flag-day 切换。

### 6.5 Cognition Evidence 链

Runner 主机遥测和进程观察默认属于 SEM/Run 运行数据，不是 ProjC 事实或 PC validation。未来 Evidence intake 必须认证来源/Runner 身份，将证据绑定到 project/repository/commit/Run/attempt，保留溯源和时效性，去重重试，脱敏秘密，并创建受治理的 ProjC 候选。PC validation 声明必须固定精确 Feature/Scenario 和 requirement/revision；仅进程退出码 0 不代表产品正确。

DEV-TASK-022 目前仅为有条件的设计。尚未建立 Runner 来源 ProjC ingestion，也未建立完整 Run-to-PC validation 溯源。

## 7. 关键缺口与门禁

| 门禁 | 所需证据 | 当前状态 |
|---|---|---|
| SEM 协议闭合 | §14.2/§14.3 Owner 决策、§14.5 validator 覆盖、明确 §14.4 边界、wire-freeze | 开放 |
| SEM PR #28 | R3 评审和精确 HEAD checks | R3-01/R3-02 PASS；PR 仍为 Draft/未合并 |
| Linux Runner client | SEM Data Channel client、daemon/host 接线、共享 fixtures 和真实 PostgreSQL/SEM 集成 | 未进入 main |
| Windows Runner client | SEM Data Channel client、Desktop Agent 主机接线、Job Object 生命周期集成 | 未进入 main |
| 真实执行 E2E | enrollment → session → poll → claim → start → exit/uncertain → receipt → release → AI-PM Run reconciliation | 尚未证明 |
| 唯一执行者 | 遗留 AI-PM Runner 与 SEM/独立 Runner 过渡、fencing 和恢复 | 开放 |
| Artifact delegation | 持久化 issuance/JTI/expiry/revocation 账本、delegated scope 和 key-rotation 校验 | 仅有设计（DEV-TASK-020） |
| Artifact release | 独立评审/合并、受保护的 `release-public` Environment、CRATES secret、GHCR 权限/保护 | Draft / 外部设置未知 |
| Artifact 业务验收 | Artifact → Version → Generation → Delivery → Review → Human Acceptance 真实 E2E | 尚未证明 |
| LMMS runtime | 在目标环境核验内部 registry packages、image tags、service health 和部署版本 | 未知 |
| SMARK-MCP Phase 2/3 | Auth edge/负向测试、真实 MCP 客户端、上游 REST 接口、刷新当前 26-tool 清单 | 外壳为 Draft / 上游缺口未闭合 |
| Cognition ingestion | Runner Evidence envelope、ProjC source 幂等、quarantine/proposal 生命周期、PC 溯源 | 仅有设计 |
| 生产安全 | TLS/传输决策、secrets/issuer/audience、部署加固、备份和恢复证据 | 未认证 |

## 8. 候选里程碑顺序（仅为提案）

以下是面向后续 DEV-GOAL-001 规划的依赖顺序，不是获批的实施计划或授权。

1. **M0 — 基线与治理闭合：** 独立评审本基线和证据清单；解决过期任务/报告引用；确认 Owner 决策和事实来源链接。
2. **M1 — SEM 协议闭合：** 关闭剩余协议 Owner 决策、validator 覆盖和 wire-freeze；仅通过其自身审批门禁评审/合并 PR #28。
3. **M2 — Runner 双平台集成：** Linux 和 Windows Data Channel client/host 接线基于同一冻结协议和 fixtures 实现；证明平台一致性及真实 SEM/Runner 互操作。
4. **M3 — AI-PM 真实执行闭环：** 将 SEM receipts/process observations 与 AI-PM Run 状态集成；验证唯一执行者、重试/迟到事件/撤销/恢复，以及真实外部 Agent/Harness 执行。
5. **M4 — Artifact 交付与验收：** 持久化 delegation 签发/撤销记录；验证 Artifact/File Service Tenant 和 scope 边界；证明 Artifact→Delivery→Review→Human Acceptance。
6. **M5 — MCP 网关迁移：** 关闭 AI-PM 上游 API 缺口，实现/验收 SMARK-MCP Phase 2 安全和协议接口，然后逐步迁移能力族，同时保留 AI-PM `/mcp` 共存。
7. **M6 — Cognition Evidence 集成：** 只有在 SEM/Runner Evidence 契约存在后，才设计/实现隔离的 Runner 来源 ProjC intake，以及受人工治理的任何 PC validation 溯源扩展。
8. **M7 — 生产就绪：** 证明部署/运行时版本、传输安全、secrets 和 issuer rotation、可观测性、备份/恢复、发布保护和运维验收。

Artifact 发布治理、MCP 上游 API 清单和 cognition 设计澄清可以并行，但不得绕过其依赖，也不得暗示已获得实施授权。

## 9. 证据索引

- [生态证据清单与基线刷新（2026-12-08）](../dev/reports/ecosystem-evidence-inventory-2026-12-08.md)——源码 HEAD、历史时间线、CI/PR 证据和跨仓库缺口。
- [AI-PM 能力基线](ai-pm-capability-baseline.md)——详细产品能力图谱。
- [Cognition 与 Retrieval 当前状态审计](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md)。
- [Requirements、Design、ADR 与 Planning 当前状态审计](audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md)。
- [SEM、Artifact、Runner 与 LMMS 集成当前状态审计](audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md)。
- [MCP 安全与 SMARK-MCP 迁移审计](audits/MCP-SECURITY-AND-SMARK-MCP-STATUS-2026-12-07.md)。
- [DEV-TASK-002 — SEM 集成发现](../dev/tasks/DEV-TASK-002-sem-integration-discovery.md)。
- [DEV-TASK-003 — Runner 集成发现](../dev/tasks/DEV-TASK-003-runner-integration-discovery.md)。
- [DEV-TASK-004 — Artifact 集成发现](../dev/tasks/DEV-TASK-004-artifact-integration-discovery.md)。
- [DEV-TASK-005 — LMMS 集成发现](../dev/tasks/DEV-TASK-005-lmms-integration-discovery.md)。
- [DEV-TASK-006 — MCP 集成发现](../dev/tasks/DEV-TASK-006-mcp-integration-discovery.md)。
- [DEV-TASK-020 — Artifact delegation 签发账本设计](../dev/tasks/DEV-TASK-020-artifact-delegation-issuance-ledger-design.md)。
- [DEV-TASK-021 — S05 真实 Runner 交付与人工验收验证](../dev/tasks/DEV-TASK-021-s05-real-runner-delivery-acceptance-validation.md)。
- [DEV-TASK-022 — Runner Evidence 到 AI-PM Cognition 集成设计](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)。
- [DEV-TASK-023 — SEM Data Channel R3 并发修复](../dev/tasks/DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md)。

## 10. 限制与审批边界

- 本基线依据仓库源码/文档/PR/check 元数据编制；编制本基线的工作批次未执行新的本地 clone、workspace 测试、生产数据库检查、主机执行或实时部署。
- §2 列出精确默认分支 SHA；分支上的 PR 代码均明确标记，不计为默认分支实现。
- GitHub Release 对象、内部 registry packages、GHCR 镜像、部署配置和已部署运行时版本属于不同证据类型。
- CI 证据仅适用于精确 commit 和指定 jobs；AI-PM、Windows Runner 或 SMARK-MCP 当前默认分支 SHA 均未返回 checks。
- 内部 HTTP opt-in 和既有设计决策都不构成生产传输安全或安全认证。
- 历史时间线是选取内容，不是对每个 commit、部署和运维变更的完整重建。
- 默认分支推进后状态可能变化；实施或验收决策前必须刷新证据。

**本草案不授权实施、权限变更、PR 合并、协议冻结、部署、包/镜像发布、release 或最终人工验收。**
