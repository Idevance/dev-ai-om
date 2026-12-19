# Idevance 1.0 alpha 现状差距盘点

- 状态：**Draft —— 只读现状调查；不构成实施、合并、发布、部署、主机操作或任务激活授权**
- 观察日期：2026-12-19
- 触发：Owner 于 2026-12-19 设定近期发布目标「1.0 alpha」，并指示「请执行盘点」
- Owner 同日补充约束：「infra 是已经可以部署的」；「1.0 alpha 版本，权限是可以很宽松的。因为是内部版本」
- 关联记录：[DEV-PLAN-011 — Idevance 1.0 alpha 发布目标与路线图](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md)（Proposed）
- 方法与限制：全程只读。未构建、未部署、未运行测试或服务，未访问 10.1.1.20，未改动任何实现仓库。「可部署」均为阅读源码与配置得出的判断，不是实测。
- 证据标注：**已核实**＝直接读到源码、配置或 git 状态；**报告**＝文档或 PR 标题的自述，未复现行为；**未知**＝未检查。

## 1. 结论

1. **部署：产品代码可部署，但今天没有可照着走的部署路径。** ai-pm 后端三个镜像可由仓库根 `Dockerfile` 从 master 构建，鉴权关闭时只硬依赖 PostgreSQL；ai-pm-frontend 自带 Dockerfile 与 nginx 配置。但 ai-pm 仓库内的启动脚本、远程部署脚本与部署 runbook 均已失效，默认编排一次拉起 30 个服务。1.0 alpha 需要一份新的单机部署方案。
2. **自举：后端规划链基本齐全，执行环有轻重两条路。** 轻路径是人在开发机启动 Harness，Harness 经 ai-pm 内嵌 `/mcp` 领取任务、读取上下文、报告进度、提交结果，人在系统内评审验收；所需的执行工具在 master 上已存在，且不依赖 SEM 与 Runner。重路径是 AI-PM → SEM → Runner → Harness 自动派发，在三个默认分支上不通，缺的是多块需从零实现的内容。
3. **权限从宽消除的是一批加固项，不改变上述功能缺口。**

## 2. 来源基线

### 2.1 实现仓库默认分支

| 仓库 | 默认分支 | 观察提交 | 说明 |
|---|---|---|---|
| ai-pm | master | `85b77149` → `882e28c7` | 取证期间前进一个提交（PR #73，里程碑验收增量 1/3）；部署相关文件在两个提交间无差异 |
| ai-pm-frontend | main | `4712ff2` | 2026-12-17 |
| infra | main | `59d90d52` | 2026-12-19 |
| sem | main | `1daba7d` | 2026-12-16 |
| window-runner | main | `082bcdf` | 2026-12-16 |
| linux-runner | main | `b2dcadc` | 2026-12-16 |
| mcp | main | `ee0dadb` | 2026-12-16 |
| artifact-service | main | `3737ce1` | 2026-12-16 |
| congition | main | `3cb4b9b` | 2026-12-18 |

仅存在于分支的证据：window-runner `feat/sem-http-v1-client` @ `7a1338b`（Draft PR #13）；linux-runner `feat/linux-sem-identity-r2` @ `7d90146`（无 PR）。

PR 状态经 `gh pr list` 于 2026-12-19 查询：ai-pm 开启的均为 Draft（#26、#61、#48、#27、#25、#24）；sem 开启 #35 Draft；window-runner 开启 #13 Draft；linux-runner 无；ai-pm-frontend 开启 #7 Draft；infra 开启 #87、#77 Draft。未查看任何 CI 运行结果。

### 2.2 本报告读取的中心记录（dev-ai-om main）

- [DEV-PLAN-010 — Idevance 0.5 执行集成路线图](../计划/DEV-计划-010-Idevance-0-5-执行-集成-路线图.md)（Proposed）
- [Idevance 0.5 跨仓库执行基线（2026-12-14）](Idevance-0.5-跨-仓库-执行-基线-2026-12-14.md)（Draft）
- [SEM D-1 跨仓库部署审计（2026-12-15）](../../../protocol/SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15.md)
- [SEM ↔ Runner ↔ Harness ↔ MCP 能力与授权审计（2026-12-15）](../../../protocol/SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md)
- [Windows Runner HTTP V1 实施进度（2026-12-15）](../../../protocol/SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md)
- [执行边界：SEM、Runner、Harness 与 MCP](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（负责人已确认）
- [协议目录](../../../protocol/catalog/README.md)
- [DEV-DECISION-003 — Requirement、WorkPackage 与 Milestone 模型](../决策/DEV-决策-003-需求-工作项-里程碑-模型.md)
- [多任务并行执行跨仓库设计对账（2026-12-16）](多-任务-并行-执行-跨-仓库-设计-对账-2026-12-16.md)
- [AI-PM 能力基线](../../能力/AI-PM-能力-基线.md)（锚定 2026-12-09 的代码，已过时，仅作背景）
- 认知加载策略、DEV-GOAL-001、里程碑登记册、DEV-REQ-003、DEV-TASK-065 / 081 记录

上述既往审计的结论先被完整读取，再对照各仓库当前默认分支重新取证；本报告与它们不一致之处，以本报告在 §2.1 提交上的取证为准。

## 3. 部署维度

### 3.1 各组件现状

| 组件 | 今天的状态 | 主要缺口 |
|---|---|---|
| ai-pm 后端 | 可从 master 构建三个镜像，未实测；鉴权关闭时只硬依赖 PostgreSQL，启动时自动迁移 | 无有效部署脚本；构建需从 GitHub 拉取 sem、artifact-service 两个 git 依赖，容器内构建需要 GitHub 访问能力 |
| ai-pm 前端 | 仓库自带 Dockerfile 与 `docker/nginx.conf`，未实测 | 生产配置指向 `/api` 反向代理，需接入网关；ai-pm 仓库内引用的预构建前端镜像来源提交不明，不应沿用 |
| infra（LMMS） | Owner 确认已可部署；仓库有完整部署样例 | 镜像全部来自 `zhcoder-docker-registry.com:8000`，10.1.1.20 能否拉取未知；鉴权关闭时可不予部署 |
| sem | 有 Dockerfile；曾部署于 10.1.1.20（报告） | 仓库内无 compose；主机上的构建早于 D-1；轻路径下不需要 |
| window-runner | 主干只有进程监督与通用启动器 | SEM 客户端仅在未合并的 Draft PR #13 上，且只能手动单次轮询 |
| linux-runner | 主干自述刻意不含 SEM 传输与注册 | 无数据通道客户端、无守护进程，任何分支都没有 |
| artifact-service | 有 `Dockerfile`、`Dockerfile.worker` 与 `deploy/docker-compose*.yml`（0.1.1） | 1.0 alpha 非必需；缺失时可视化写入返回 503 |
| 独立 MCP 网关（Idevance/mcp） | main 只有 `AGENTS.md`、`README.md`、`docs` | 实现停在已被 Owner 暂停的 `feat/phase-2-gateway-shell`（Draft PR #10）；1.0 alpha 非必需 |
| congition | main 只有 `crates`、`docs`、`.cargo`，无部署资产 | 1.0 alpha 非必需；认知内容继续由 dev-ai-om 承载 |

### 3.2 ai-pm 部署路径已失效的具体表现（已核实，`85b77149`）

- `infrastructure/full-dev/start.sh:236-239`：默认模式要求仓库内存在 `ai-frontend/`，该目录已于 2026-12-12 迁出（提交 `6b94eec8`），脚本直接退出；需 `--no-fe-build` 才能绕过。
- `infrastructure/scripts/deploy-remote.sh:97-98`：指向 `infrastructure/docker-compose.yml` 与 `docker-compose.prod.yml`，两者均不存在。
- `docs/runbooks/runbook-test-server-deploy.md`：自述 2026-11-03 在 192.168.2.10 走通；其 compose 位置、服务清单（含已删除的 `registrator`、`aipm-pg`）、镜像标签（lmms `1.6.0-pg`、`aipm/pm-api:0.1.0`）与现状均已漂移。
- `.github/workflows/` 下 `ci.yml`、`pa07-blast-radius.yml`、`pa08-registry-portability.yml` 均只跑测试，没有镜像构建或发布。
- `infrastructure/full-dev/.image.env:31-34`：`pm-api:1.0.3`、`ai-frontend-web:1.0.2` 等预构建镜像来自 `zhcoder-docker-registry.com:8000/cognivance`，来源提交不明。
- `docker-compose.yml:22-30`：默认聚合五个切片，`start.sh` 启动 30 个服务；含 sem 与 artifact 的 `docker-compose.cognivance.yml` 默认包含。

### 3.3 ai-pm 后端的最小依赖（已核实）

| 进程 | 必需配置 | 证据 |
|---|---|---|
| pm-api | `DATABASE_URL`；启动时执行迁移（共 73 个，最新 `0073_defect_triage`） | `apps/pm-api/src/main.rs:22-28` |
| pm-api 鉴权 | 默认 `jwks`，`AI_PM_JWKS_URL` 默认 `127.0.0.1:8082`；`AI_PM_AUTH_MODE=off` 须显式 `AI_PM_ENV=dev` 或 `test`，否则拒绝启动 | `apps/pm-api/src/main.rs:44`、`auth.rs:413-439` |
| pm-api `/mcp` 跨机访问 | 须设置 `AI_PM_MCP_ALLOWED_HOSTS`，默认仅接受回环 Host | `apps/pm-api/src/mcp_hosts.rs:1-13` |
| pm-worker | `DATABASE_URL` | `apps/pm-worker/src/main.rs:23` |
| ai-pm-worker | `DATABASE_URL` 与可读的策略文件，镜像内含 `/app/policies` | `apps/ai-pm-worker/src/main.rs:48,67-70` |

外部依赖：`digua_*` 四个 crate 均从 crates.io 解析，不依赖内部 crate 仓；`Idevance/sem@2708cf7b` 与 `Idevance/artifact-service@4adc89da` 为 GitHub git 依赖（`Cargo.toml:104-106`）；GitLab 仅出现在测试；LLM 提供方可选（`AI_PM_ANALYSIS_MODEL=auto` 时回退到假模型）；SEM 未配置时运行派发被禁用（`apps/ai-pm-worker/src/main.rs:143-180`）。

### 3.4 infra（LMMS）部署样例（已核实，`59d90d52`）

- `examples/docker-deploy-full/`：`docker-compose-infra.yml`（consul、redis、rabbitmq、postgres）、`docker-compose-services.yml`（file-service、api-gateway、token-service、iam-service、iam-outbox-publisher、notification-service、notification-outbox-publisher、audit-service、file-storage、token-keys），以及 prod、remote、nginx、observability 覆盖层与 `start.sh` / `stop.sh`。
- `.image.env`：平台服务镜像为 `zhcoder-docker-registry.com:8000/micro-server/*:1.9.0`，本仓库内无法构建这些镜像。
- 部署说明：`docs-site/user-manual/06-deployment.md`。

### 3.5 执行链现状

- **sem main `1daba7d`（已核实）**：Platform 签名 submit / get / release、Runner 身份服务、数据通道（长轮询 0–30 秒、回执、观测）与 D-1 交付分配（PR #39，squash `89cb8d0`）均在 main；每台计算机单槽位，资源感知多任务准入未实现。`SEM_RUNNER_CHANNEL_MODE` 默认 `disabled`。Dockerfile 为 `docker/sem-server.Dockerfile`，仓库内无 compose，无 CI 构建镜像。
- **10.1.1.20 上的 sem（报告）**：`docs/reviews/SMARK-MCP-PHASE2-FINAL-ACCEPTANCE.md`（2026-12-05）记载以交叉构建的原生二进制部署，配 PostgreSQL 16 容器，`internal-http`，Authority `10.1.1.20:18080`，并完成 Linux 与 Windows Runner 注册。该构建早于 D-1；报告自述「Runner 侧数据通道客户端不存在」「允许合并：否」。
- **交付契约（已核实）**：`ExecutionRequest` 与 `DeliveryOffer` 携带 `prompt {content_type, body}`，没有 taskId 字段。
- **window-runner main `082bcdf`（已核实）**：无 SEM 身份或数据客户端，无 `task_id`；`opencode` 仅出现在 `README.md` 与 `AGENTS.md`。分支 `feat/sem-http-v1-client` @ `7a1338b`（领先 main 149 个提交，Draft PR #13）含身份客户端、数据客户端（手动单次轮询、回执、观测）与一个没有生产调用方的启动桥接类；分支自述未接通轮询触发启动。
- **linux-runner main `b2dcadc`（已核实）**：`src/lib.rs:28-31` 自述「deliberately contains no SEM transport, enrollment」；Cargo 依赖只有 tokio、thiserror、serde、serde_json、libc；唯一二进制为 `smark-exec-gate`。身份客户端仅见于未合并且无 PR 的分支；任何分支都没有数据通道客户端或守护进程。
- **OpenCode 适配器**：任何仓库的代码中均不存在，仅见于文档。

## 4. 自举维度

「自己研发自己」的各环节。后端一栏的「有」指 ai-pm master 上存在对应 REST 处理模块，已核实模块文件存在，功能完整度未逐一核对。

| 环节 | 后端 | 前端 | 证据与说明 |
|---|---|---|---|
| 需求（修订、评审） | 有 | 有 | `pm_requirements.rs`；`src/views/project/requirement-*`。需求澄清（DEV-TASK-074 落地）未见专用页面，仅助手对话有「已切换到需求澄清」的交接提示（`AssistantView.vue:100`） |
| 设计、ADR、基线 | 有 | 有 | `pm_designs.rs`；`src/views/project/design/` |
| WorkPackage | 有（迁移 0068–0072） | 无 | `pm_work_packages.rs`；旧 Task Plan 页面仍在（`src/views/project/tasks/planning`） |
| 里程碑验收 | 部分 | 无 | `pm_milestone_acceptance.rs`，DEV-TASK-081 增量 1/3 已合并（`882e28c7`） |
| 追溯、缺陷分流 | 有 | 无 | `pm_traceability.rs`、`pm_defect_triage.rs` |
| 任务、依赖、就绪 | 有 | 有 | `pm_tasks.rs`、`task_dependencies.rs`、`pm_execution.rs`；`src/views/project/tasks/*` |
| 执行（领任务、取上下文、报进度） | 经 `/mcp` 有 | 有执行页 | 任务就绪时由 `TaskReadyHandler` 创建 queued Run（`crates/pm-application/src/run_dispatch/port.rs:3-9`）；`pm_claim_task` 不受 `AI_PM_RUN_DISPATCH` 约束（`crates/pm-mcp/src/server.rs:514-522`、`run_dispatch/claim.rs:147`） |
| 交付、评审、验收 | 有 | 有 | `pm_delivery.rs`、`pm_reviews.rs`、`pm_acceptance.rs` |
| AI 对话 | 有 | 有 | `ai_conversations.rs`；回复生成默认关闭（`AI_PM_CONVERSATION_REPLY`），需配置 LLM 提供方 |
| 规划类 MCP 工具 | 无 | 不适用 | `crates/pm-mcp/src/tools.rs` 注册 26 个工具，全部为执行、发现与文档提案类；没有创建需求、WorkPackage、里程碑或计划的工具 |
| 认知上下文（KB / PC / ProjC） | 已退役 | 已退役 | 迁移 0067 删除三个 schema；congition 无服务；继续由 dev-ai-om Markdown 承载 |
| 自动派发 | SEM 侧有，Runner 侧无 | 不适用 | 见 §3.5 |

其他事实：

- **前端建项目不可用（已核实）**：后端 `POST /v1/pm/projects` 的请求体要求 `team_id`（`apps/pm-api/src/pm_lists.rs:114-129`），前端 `createProject` 的请求体没有该字段（`src/api/projects.ts:5-10`，main `4712ff2`）；无修复中的 PR。
- **鉴权关闭的代价（已核实）**：`AI_PM_AUTH_MODE=off` 注入固定主体 `dev-off`，迁移 0065 为其预置 System Team；`ensure_human_decision_channel` 对 `interactive` 与 `off` 两种通道都放行（`crates/pm-mcp/src/caller.rs:106-114`），即系统不再区分人与智能体，正式人工决策工具对任何调用方开放。
- **前端没有鉴权关闭模式（已核实）**：主干有登录会话守卫（`src/router/auth.ts`、`session-guard.ts`、`src/api/base/session.ts`），代码中没有关闭鉴权的开关。
- **收尾项（已核实）**：`run_cleanup` 在 `apps/` 下除 pm-api 的指标与路由外没有消费者；旧的内嵌 Runner `apps/ai-pm-runner` 仍在 master，退役 PR #26 为 Draft。

## 5. 权限从宽后的重分类

Owner 已声明 1.0 alpha 为内部版本、权限可宽松。据此，既往审计中的下列条目降为可跳过的加固项，不再作为 1.0 alpha 阻塞：

- 服务端推导操作者身份（AUTH-01，ai-pm PR #27）。
- `/mcp` 逐工具权限加固（ai-pm PR #48）与默认拒绝的负向测试。
- Artifact 授权委托签发台账与撤销执行。
- sem 的 TLS 入口、可信入口令牌、运行角色与迁移角色分离、生产迁移演练、监控告警。
- 可观测性切片与日志切片。

**这是依据 Owner 声明所做的重分类建议，不是对上述审计发现的关闭**；相关记录保持原状态。重分类不改变下列功能缺口：

1. 单机部署方案缺失（§3.1、§3.2）。
2. 前端建项目缺 `team_id`（§4）。
3. WorkPackage、里程碑验收、追溯、缺陷分流、需求澄清没有前端页面（§4）。
4. 外部 Harness 接入 `/mcp` 所需的主机白名单与凭据方式（§3.3）。
5. `run_cleanup` 无消费者、旧 Runner 未退役（§4）。
6. 规划只能经 REST 或前端进行，没有规划类 MCP 工具（§4）。
7. 若纳入自动派发：taskId 引导契约、两个 Runner 的客户端与自动启动、OpenCode 适配器、Harness 凭据获取方式、每个 Run 的 Git 工作区（§3.5）。

## 6. 未核实事项与覆盖限制

- 10.1.1.20 对 GitHub、`zhcoder-docker-registry.com:8000` 与 crates.io 的访问能力；该主机的资源规格。
- `Idevance/sem` 与 `Idevance/artifact-service` 作为 git 依赖是否需要认证。
- 任何镜像的实际构建与启动行为；所有「可部署」均未实测。
- ai-pm 调用 sem 的提交路径（`SemSdkAdapter` 一侧）未在本次取证中审计。
- 后端各 REST 模块的功能完整度；前端各页面与当前后端路由的契约一致性。
- 需求澄清功能是否有前端界面，仅做了关键字检索。
- 任何 CI 运行结果；各 Draft PR 的正文。
- lmms iam-service、token-service 的源码（不在被审计仓库内）。
- 本报告的部分取证由后台取证任务完成；其关键结论（启动脚本退出、部署脚本指向缺失文件、`/mcp` 主机白名单、预构建镜像标签、linux-runner 自述、sem 无 compose、window-runner 无 `task_id`）已由协调会话在相同提交上抽查属实，其余条目未逐条抽查。

## 7. 建议（非决策）

以下为协调会话的建议，供 Owner 决策，均未经确认：

1. 鉴权模式以接 LMMS 登录为主，即部署 infra；`AI_PM_AUTH_MODE=off` 仅作为走 API 与 `/mcp` 的快速通道。
2. 1.0 alpha 的执行环以轻路径为验收线，自动派发移出范围。这涉及 2026-12-15 的一项既有记录，当时要求 Harness 的 MCP 提供方为独立网关、不得以 ai-pm 内嵌 `/mcp` 替代。
3. 规划先经前端与 REST 进行，规划类 MCP 工具后置。
4. 明确 1.0 alpha 与 DEV-PLAN-010（Idevance 0.5 执行集成路线图）的关系。

建议的验收线草案与工作分解见 [DEV-PLAN-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md)。

## 8. 状态

**Draft —— 待 Owner 审阅。** 本报告未改变任何任务状态、PR、分支、协议、运行时环境或部署。

## 9. Owner 处置（2026-12-19）

Owner 决定：DEV-PLAN-011 初版「不纳入（建议）」的五项——自动派发、独立 MCP 网关、Artifact 写入与 congition 认知服务、生产级加固、同机多任务并发——全部纳入 1.0 alpha 范围（原话「这个也纳入。已经做个多次测试和审计」）。本报告的取证结论与所引各审计记录的原有结论保持不变；范围与对应的工作项见 [DEV-PLAN-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) §2、§3.2。
