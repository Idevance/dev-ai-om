# AI-PM 能力基线 — 有证据支撑的能力清单

- 状态：**首批领域已完成审计；完整能力清单仍在推进中**
- 已观察实现基线：[`ai-pm/master` @ `c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- 发现报告：[DEV-GOAL-001 当前状态调查，2026-12-06](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/dev/reports/DEV-GOAL-001-current-state-discovery-2026-12-06.md)
- 详细领域审计：[认知与检索当前状态审计，2026-12-07](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md)

## 证据规则

本清单仅描述明确列出的能力切片。核心领域已实现，不代表 UX 覆盖完整、具备产品级范围、已达到生产就绪状态或已通过发布验收。每项实现声明都必须有源代码和相关测试支撑；只有存在精确 workflow run 时才能报告 CI 结果。

## 能力领域

| 领域 | 当前状态 | 有证据支撑的范围/限制 | 下一步所需证据 |
|---|---|---|---|
| KB — Knowledge Base（知识库） | `PARTIALLY_IMPLEMENTED` | 文档修订的人类确认/发布、事务性事件和索引路径已实现；Memory 提案/评审 API 已存在。文档到 Memory 的提取链路尚未接通。尽管目标是 Team 共享，Document 和 Memory 仍绑定 Project。 | 补齐 Memory 生命周期/API/前端/MCP 追踪；验证 Team 范围目标缺口及全部索引/检索路径 |
| PC — Product Cognition（产品认知） | `IMPLEMENTED` | 结构化产品对象、修订、提案、审批、版本发布和测试均已存在。Product Profile/Vision 单例身份按 Project 创建，并非产品级共享。 | 将所有产品对象类型及已批准产品需求映射到 UI/API；解决产品级范围决策 |
| ProjC — Project Cognition（项目认知） | `IMPLEMENTED` | Repository/tech_stack/repository_module 分析、证据、提案、人类审批和正式发布链路已存在。关系编写生产入口尚未接通；cognition_revision 不可变性保护存在不对称。 | 在单独授权的实施任务中验证/修复已记录的完整性缺口；梳理发现 UX |
| 统一检索 | `PARTIALLY_IMPLEMENTED` | 单一查询端点、确定性/LLM 规划、校验、PC 实体通道、受控遍历、融合和证据组装均已存在。已测试的 V1 路径尚不支持 KB 检索；向量/embedding 仍受门禁控制。 | 完成逐通道 API/服务/迁移/测试追踪，并评估受门禁控制的 BM25/vector/Reranker 工作 |
| Requirements（需求） | `IMPLEMENTED` | 统一生命周期服务、人类确认、hash + CAS 并发控制、Project 授权、Finding/来源追踪和需求级验收标准均已实现。真实 Requirements 工作区已接通。 | 补齐前端缺口：部分 view-model 字段仍为占位值，withdrawn/archived 尚未成为一等 UI 状态；端到端验证 Git/Markdown 投影与对账 |
| Design / ADR / Baseline（设计/ADR/基线） | `IMPLEMENTED` | Migration 0010、统一设计服务、ADR 服务、评审发现、人类审批、不可变修订、五条件门禁和冻结实施基线均已存在；包含 SC-01–SC-08 集成测试。 | 完成逐路由 Design UI/E2E 覆盖审计；区分设计批准、基线冻结和 Task 交接 |
| Tasks / Task Plan / Work Items | `PARTIALLY_IMPLEMENTED` | Task Plan 修订/审批、AI 分解、幂等物化到既有 Tasks、依赖 DAG、仅人类可执行的 ready 状态转换、Task 读模型以及 Work Item 注册表/活动记录均已实现。 | 追踪 Task Plan UI、Project 级依赖图和 A–F 就绪 UI；验证所有规划到执行的交接路径 |
| AI Collaboration（AI 协作） | `PARTIALLY_IMPLEMENTED` | Principal 所有的对话、聊天/访谈路由、上下文锚点/条目、服务端上下文注入、八类型 envelope 协议和交互回写均已实现。 | 对话回复生产器默认由 feature flag 关闭；LLM 自由文本不会通用地转换成卡片；Sources/Results/Actions/History 工作区及权限审计仍未完成 |
| Run / Execution / Delivery（运行/执行/交付） | `PARTIALLY_IMPLEMENTED` | Claim/lease/generation fencing、Run 事件、SEM 提交端口、交付校验和 manifest 持久化均已存在。旧 worker-local executor 已退役，但当 `AI_PM_RUN_DISPATCH=off` 时，独立的 `apps/ai-pm-runner` 仍在 main 上作为预览 MCP 客户端存在；PR #26 提议退役，但仍为 Draft 且检查失败。 | 对账旧 Runner 与独立 Linux/Windows 后继实现；证明唯一执行器、SEM 进程退出/恢复，以及真实交付/评审/人类验收 E2E |
| Artifact 集成 | `PARTIALLY_IMPLEMENTED` | AI-PM 从内部 Kellnr 解析 `cognivance-artifact-client` 0.1.0；`pm-api` 从环境配置接入 `DelegatingArtifactPublisher`，导出 AI-PM JWKS，并使用 LMMS File Service 获取源/输出对象字节。Artifact Service main 已有 API/worker/SeeCode/不可变版本。 | 持久化 delegation 签发/撤销台账仍未完成（DEV-TASK-020）；验证 delegation 范围/JWKS 轮换和完整 Artifact→Version→Generation→Delivery→Review→人类 Acceptance 链路；解决 Artifact main 的 fmt 失败；审查 PR #34 公共发布路径及外部 Environment/CRATES/GHCR 门禁；运行时仍未经验证 |
| SEM 集成 | `PARTIALLY_IMPLEMENTED` | AI-PM 从内部 Kellnr 解析 `cognivance-sem-sdk`/protocol 0.1.0；`SemSdkAdapter` 已接入 `ai-pm-worker` 的 dispatch/sync/release。SEM main 已有签名 submit/get/release API 和 Runner Identity HTTP 服务。SEM PR #28 的 Data Channel R2/R3 服务端实现仍为 Draft，未进入 main。 | PR #28 head `1e29520cfd` 上 R3-01/R3-02 独立评审已通过；协议 Owner 决策（§14.2/§14.3）、validator 覆盖（§14.5）、reconciliation 边界（§14.4）、wire-freeze 和合并仍未完成；Runner 客户端/主机接线及真实交付/进程/退出/释放 E2E 仍缺失；验证 HIR/intervention 契约 |
| Runner 集成 | `PARTIALLY_IMPLEMENTED` | Linux main 有受门禁控制的进程/cgroup 监督；Windows main 有 .NET 10/WPF Supervisor、Job Object 隔离、journal 和资源遥测。 | SEM Runner Data Channel 和 Runner 侧身份客户端尚未进入默认分支；真实 Linux cgroup-v2 和 Windows 交互会话/已安装 Agent 验收仍未完成 |
| LMMS 集成 | `IMPLEMENTED` | AI-PM Cargo manifest 和 lock 从内部 Kellnr 解析 `digua_common_jwt`、`digua_common_consul`、`digua_file_sdk` 1.9.0；已使用 LMMS JWT 身份和 File Service SDK。LMMS `v1.9.0` 源码 tag/发布说明存在；GitHub Releases API 仍显示 v1.8.0 为最新版本，且没有 v1.9.0 Release 对象。 | 区分内部 registry、Git tag、GitHub Release、镜像发布和已部署服务版本；验证实时文件上传/下载、JWT/JWKS 轮换及目标环境兼容性 |
| MCP 集成 | `PARTIALLY_IMPLEMENTED` | AI-PM `/mcp` 具有无状态 Streamable HTTP、26 个工具、人类 JWT + Client Registry `cpk_` 身份通道、逐工具权限门禁及 Project 成员/执行者检查。SMARK-MCP 架构已冻结；PR #10 仅搭建健康/就绪检查 shell。 | 根据当前 master 刷新 SMARK-MCP 固定的 AI-PM 工具清单；完成 Phase 2 F-2/F-3 负向测试和 F-4/F-5/F-6 验收；Phase 3 前解决上游 API 缺口；保留 Runner/ACP 共存 |
| UI 场景/发布就绪 | `PARTIALLY_IMPLEMENTED` | S01 Project 创建/Command Center 真实数据路径；S02 Requirements + live checkpoint spec；S03 Design/ADR/分析路由 + 链路 E2E；S04 分解/图/时间线/就绪界面；S05 七个执行/协作页面已连接真实 API。 | S01 真实登录表单验收受 P0-01 阻塞；S02 fixture UI E2E 已退役；S04 计划审批/物化/就绪交接 UI 操作尚未接通；S05 E2E 使用 fake executor，MCP delivery callback 仍为 NOT_IMPLEMENTED；没有当前 HEAD 的 AI-PM CI run |

## 已审计领域证据

第二批已完成的审计覆盖 Requirements、Findings/Acceptance Criteria、Design/ADR/Implementation Baseline、Task Plan/AI 分解、Task 读模型和 Work Item 注册表。源码、迁移、测试及前端证据见 [Requirements、Design、ADR 与 Planning 当前状态审计](audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md)。

第一批已完成的审计覆盖 KB、PC、ProjC 和统一检索。精确源文件、迁移、测试路径、限制和 CI 观察见[详细审计](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md)。

重要发现：

- KB 文档发布是真正受人类门禁控制的状态转换，不只是 schema 中的一个状态值。发布和 outbox 事件处于同一事务；indexer 在索引前会检查当前已发布修订。
- KB 文档发布不会自动创建 KB Memory。当前 handler 只执行索引和通知。
- PC 是 Product Cognition；ProjC 是 Project Cognition。二者的对象字典和权威领域彼此分离。
- 当前 PC 和 ProjC 认知对象均为 Project 范围。不得将其描述为产品级/共享目录。
- ProjC 具有正式提案/发布链路，但关系编写尚未完全接入生产编写路径；`cognition_revision` 不可变性仍存在不对称。
- 检索已有可用的单一端点和受控 PC/遍历路径，但已测试的 V1 路径尚不支持 KB 检索，vector/embedding 仍受门禁控制。
- GitHub Actions 对源提交 `c966f7ca421691e0676ccd965f38b81b46a35fa5` 未返回 workflow runs；因此不声称 CI 通过。

## 重要的全局限制

- 2026-12-06 发现报告属于初步报告，不构成发布就绪认证。
- Product/架构设计可能与当前代码不同；应同时保留两者并记录差距。
- Open PR 在合并前均属于提案；仅存在于分支的行为不得计入当前实现状态。
- SEM/Runner/Artifact/LMMS/MCP 外部仓库状态，必须在各自默认分支和精确提交上重新核验。
- 本清单中的任何声明都不是安全认证、生产就绪认证或最终验收。

## 更新规则

每项能力都应补充：

- 当前状态和观察日期。
- 精确源提交。
- 相关源代码路径和迁移。
- 相关自动化测试路径及观察结果。
- CI workflow run 链接和结论（或明确说明未观察到 run）。
- 端到端覆盖情况/缺失流程。
- Open PR 依赖和已知缺陷。
- Reviewer 和验收证据。

不得仅凭设计完成、schema 存在或 PR 尚未合并就提升能力状态。

## 第二批审计后的重要修正

- Requirements 已不再是 Placeholder：真实工作区已连接 REST；早期 S02 占位观察已过时。
- Requirement 审批现在使用统一服务、人类/可信上下文门禁、内容 hash 校验和 CAS；未经重新复现，不得将旧 DEF-01/02/03 发现继续描述为当前缺陷。
- Design/ADR/Implementation Baseline 已作为独立治理领域实现。Design 审批、ADR 接受和 Baseline 冻结是不同操作。
- Task Plan 是既有 Task 记录上的聚合对象，不是第二套 Task 系统。AI 分解产生草稿修订；人类审批和人类 Task-ready 转换仍是硬门禁。
- Work Item 是注册表/活动聚合层，不是权威 Task/Run/Delivery 记录。

## 第三批审计修正

- Project 对话存储已实现，但助手回复生成由 `AI_PM_CONVERSATION_REPLY` 控制（默认关闭）；没有 provider 时会明确跳过，不会伪造输出。
- Context anchors 与 object context items 是不同概念：前者定位 Project/Repository 对话线程，后者固定领域对象引用及生命周期/版本状态。
- Response Envelopes 是由场景驱动生产的呈现契约；记录交互反馈本身不会修改被引用的业务对象。
- AI-PM 拥有 Run 控制面记录和 fencing；实际进程执行证据属于 SEM/Runner。旧本地进程执行器已明确退役。
- SEM 接受排队中的 Run，不等于交付已完成/已接受。提交、评审和人类验收仍是不同阶段。

## 第四批审计修正

- AI-PM 内嵌的 `/mcp` 仍是已实现的控制接口；它与 SMARK-MCP 不是同一个仓库/产品。
- 人类 LMMS JWT 与 Runner Client Registry 的 `cpk_` 凭据属于不同授权通道。PM permission-code middleware 对 cpk 凭据生效；人类 JWT 依赖身份激活以及工具级成员/执行者授权。
- SMARK-MCP main 包含已冻结的架构文档。其 Draft PR #10 只有最小 Rust gateway shell，且精确 HEAD CI 成功；它没有 MCP 协议端点、认证入口、上游适配器或业务工具，因此尚不是可用 gateway。
- SMARK-MCP 的迁移清单固定引用了较旧的 AI-PM SHA `43c83d07`；Phase 3 规划前应将其更新到 `c966f7c`。

## 第五批审计修正

- AI-PM 从内部 Kellnr 使用 SEM SDK/protocol 0.1.0；Platform 侧 adapter 和 dispatch/sync/release worker loop 已接通。这不等于 Runner 端到端执行，因为 SEM Runner Data Channel V1 仍处于 Draft PR #24/#28，并受评审门禁控制。
- SEM main 已有真实的签名 Platform HTTP API 和 Runner identity service。SEM/Linux/Windows 之间的 mutual-key-rotation PR 已合入功能/设计分支，并未全部进入三个默认分支。
- AI-PM 使用 Artifact SDK 0.1.0；`pm-api` 已接入 ArtifactPublisher 和 JWKS 路由。当前纯 signer 没有持久化 delegation 签发台账，这是明确的生产加固缺口。
- Linux 和 Windows Runner main 分支包含本地进程 supervisor，但其 README 明确要求 SEM enrollment/data-channel 集成继续受门禁控制。本地进程实现不等于端到端执行路径。
- AI-PM Cargo.lock 从内部 Kellnr 解析 LMMS 1.9.0 crates。LMMS v1.9.0 tag/发布说明存在；GitHub Releases API 仍列出 v1.8.0 为最新版本，因此不得混淆内部 package 发布和 GitHub Release 发布。
- 关联仓库精确 HEAD 的 CI 证据及 Draft 分支限制记录在 [SEM、Artifact、Runner 和 LMMS 集成审计](audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md)。

## 第六批审计修正

- S01 Command Center 并非仅使用 fixtures：release build 使用真实的 `/command-center` read model；只有在 `VITE_USE_MOCK=1` 时才加载 fixtures。其组件测试使用 preview fixtures，而 P0-02 E2E 覆盖 Project 创建和 Command Center 行为。
- S01 P0-01 onboarding E2E 注入 session token；该规格明确阻塞/未覆盖真实表单登录场景。
- S02 旧的 fixture-based `s02-ui.spec.ts` 已退役/跳过；`s02-ui-live.spec.ts` 是真实 checkpoint-stack 路径，stack 离线时会按条件跳过。P0-04 覆盖 Git/Markdown/PG 权威性和派生索引重建。
- S03 具有真实 Design/ADR/analysis/readiness 路由和组件测试。ACP-09 历史报告记录本地 full-stack 20/20 PASS，但它不是精确 HEAD 的 CI 结果，并明确将真实 Runner claim-loop 测试分开处理。
- S04 UI 有意保留未接通的命令：Task Breakdown 只读，dependency graph 只读，readiness 没有 resolve/waive 或 handoff 操作；Timeline 可以写入日程。P0-05 覆盖服务/API 层的 plan materialization，不代表 S04 浏览器 UI 验收。
- S05 执行/协作页面使用真实 API，并有组件测试。P0-05 使用确定性 fake executor 和服务级交付提交；MCP delivery-result callback 明确为 NOT_IMPLEMENTED，因此不属于真实 SEM/Runner E2E。
- 详细的 scenario→route→view→test 映射记录在 [S01–S05 前端与 E2E 可追溯性审计](audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md)。

## 跨仓库证据刷新 — 2026-12-08

七个仓库的默认分支引用已于 2026-12-08 09:15 +08 重新核验，与 2026-12-07 审计锚点保持一致。精确 SHA、Open PR、CI 和历史沿革见[生态证据清单与基线刷新](../dev/reports/ecosystem-evidence-inventory-2026-12-08.md)。

当前需要特别说明的事项：

- SEM PR #28 的 R3-01/R3-02 并发评审在精确 HEAD `1e29520cfd` 上为 PASS，精确 HEAD CI 和契约校验均为绿色。这并不意味着 Data Channel 代码已进入 SEM main、协议已 wire-freeze 或 Runner 客户端已创建。
- Artifact Service PR #34 的精确 HEAD CI 检查为 3/3 通过，但仍为 Draft；没有 crate/image/tag/GitHub Release 发布。所需 GitHub Environment 保护规则和 secrets 仍未经外部核验。
- AI-PM full-dev 镜像 pin 仅是配置证据。目标主机部署和五链路端到端验收仍未在 AI-PM `plan.md` 中核实。
- AI-PM Artifact 集成仍使用没有持久化 delegation 签发/撤销记录的纯 RS256 signer。当前 Compose 的 `ARTIFACT_ALLOW_INTERNAL_HTTP=true` 配置明确允许内部 JWKS/File Service 明文流量；这不是 TLS。
- LMMS 1.9.0 已在源码 tag 和内部 package 解析层面确认；GitHub Release v1.9.0 以及已部署镜像/服务状态尚未确立。
- SMARK-MCP 仍是架构/设计加 Draft 健康/就绪检查 shell。AI-PM 内嵌 `/mcp` 仍是当前可用能力路径；没有声称工具迁移已完成。

本次更新不改变总体基线状态：完整能力清单和跨仓库端到端验收仍在推进中。

## 相关跨仓库基线

七仓库权威关系图、历史沿革、当前集成状态、执行/交付链、关键门禁和候选里程碑顺序见 [AI-PM 生态基线 V1.0 — 草案](ai-pm-ecosystem-baseline-v1.0-draft.md)。该文档仍是草案，等待独立评审和 Owner 批准。
