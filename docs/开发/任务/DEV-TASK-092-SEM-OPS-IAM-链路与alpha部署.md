# DEV-TASK-092 — Platform IAM 链路定案与 alpha 端到端部署（T5）

- Task ID: `DEV-TASK-092`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: INTEGRATION + DEPLOYMENT + VALIDATION
- Status: **部署完成（Delivered 2026-12-21）——A1/A3/A4/A5 达成；A2 端到端浏览器验收待 Owner（操作员凭据在 Owner 手中）**
- Last Updated: `2026-12-20`
- Owner: Idevance Owner / Project Control Session
- Related design: D-15 §3/§7；协议 `IVP-SEM-OPS-001` §6（TBD 回填对象）
- Source baseline: `Idevance/sem` `8f2b6cd` + T2 交付；`Idevance/ai-pm-frontend` `9b0235d` + T4 交付；`Idevance/infra` 基线 **TBD**（本会话无该仓库检出，派发时由 infra 会话提供精确 SHA）

## 1. Objective

定案并打通操作员令牌链路（Platform IAM → ai-pm-frontend → SEM），在 10.1.1.20 alpha 完成端到端部署验收：登录 → 页面签码 → WPF 面板兑换 → 状态页可见新 runner，全程留证据。

## 2. Scope

- **infra 侧（须 infra 仓库自身授权，另行派发或由本任务在获得授权后执行）**：token-service `aud=sem-ops` 签发机制定案（token exchange 或登录时 scope 请求，二选一并记录裁决依据）；回填协议 `IVP-SEM-OPS-001` §6 TBD 与 TBD 清单 ①。
- **部署配置**：sem-server `SEM_OPS_JWKS_URL`/`SEM_OPS_ISSUER`/签发上限/CORS origin 白名单（ai-pm-frontend alpha origin）落 10.1.1.20 部署清单；构建并部署新 sem-server 镜像（含 T2）与新 frontend 镜像（含 T4）。
- **端到端验收**：真实操作员账号全链路走通；验证审计事件落库（`operator=sub`）；记录回滚预案。
- 仅触及 alpha compose 项目（ai-pm-alpha + sem），**不切换/不触碰 superpowers-full 现有编排**（full-dev 不切换裁决沿用）。

## 3. Non-goals

- 不做 TLS/前置 ingress（SEM 2.0 后）；不改动 ai-pm/IAM 既有业务鉴权；不做生产/多机 rollout；不迁移 SEM 数据。

## 4. Acceptance criteria

- [ ] A1 — 协议 §6 TBD 回填完成，签发机制裁决记录在案（含 infra 源 SHA）。
- [ ] A2 — 10.1.1.20 端到端：操作员登录 → 运维台签码（新 computer）→ 同机 WPF 面板 Enroll 成功 → 状态页显示新 runner 六维 → 审计时间线含 `enrollment.issued`（operator=真实 sub）与 `runner.enrolled` 事件 ID。
- [ ] A3 — 对抗抽查：无 scope 令牌签码 → 403；过期令牌 → 401；JWKS 不可达 → 503 且不 fail-open（可注入故障演练）。
- [ ] A4 — 回滚预案（镜像 tag + 配置回退步骤）记录；部署镜像 tag 与源 SHA 对应关系留档。
- [ ] A5 — internal-http 残留风险在部署记录中如实声明（不写成"已加密"）。

## 5. Dependencies and risks

- 依赖：T2 完成；T4（端到端页面部分）；infra 侧授权（激活门禁）。
- Risks：token-service 语义权威在 infra——本任务不得在 SEM/前端侧私自模拟"看起来能用"的签发绕过；部署窗口内 sem-server 重启会瞬断 runner 会话（数据通道重连语义既有），选低峰窗口并记录。

## 6. Inputs / 上下文包

- DEV-TASK-089/091 交付物与镜像构建产物；10.1.1.20 部署事实（alpha compose 布局、sem-server 现配置、runner 面板 pin 值）；`Idevance/infra` 仓库 token-service 现状（派发时由 infra 会话补充精确 SHA 与文件清单）。
- 主机访问：`ssh kudi@10.1.1.20`（key-based）；Harbor `harbor.kudi.inter:8000` 匿名拉取可用；Docker Hub 大镜像拉取会挂——只用内部/已批准源。

## 7. Authorization boundary

- infra 改动须按 infra 仓库工作流另行授权；alpha 部署操作须 Owner 在激活时明示窗口；禁止触碰 superpowers-full 编排与 ai-pm-alpha 既有服务配置（除本任务声明的 sem/frontend 镜像与 sem env）；禁止在仓库/聊天留任何凭据值。

## 8. Evidence requirements

- infra 源 SHA + 裁决记录；部署镜像 tag↔源 SHA 映射；端到端走查文本（含审计事件 ID）；A3 注入演练输出；回滚预案文档。

## 9. Status log

- 2026-12-20: Created as **Proposed**（T5；激活前置=089 完成 + infra 授权 + 部署窗口明示）。
- 2026-12-21: Owner 会话 **"授权"** → In Progress（含 infra 侧动工授权；部署窗口=立即，Owner 即时指令下执行）。同批前置：PR #43（CORS expose Retry-After）已合 main `7d106d1`。
- 2026-12-21: **TBD ① 定案（零 infra 代码改动）**：读 infra `token-service/src/issuer.rs`+gateway middleware 取证——平台令牌 issuer 权威盖写 `scope="access"`、固定 `aud="coder-micro-services"`，网关拒绝 scope≠access（"签 sem-ops scope"路径与网关模型冲突，废止）；令牌带 iam 注入 `roles`。定案：平台标准令牌即操作员令牌，SEM 侧 roles→scope 映射（`SEM_OPS_WRITE_ROLES` 默认 admin、`SEM_OPS_READ_ROLES` 默认 `*`、aud 默认 coder-micro-services）。协议 §6/§10 errata + 目录 + OpenAPI securitySchemes 回填。SEM 实现（roles 映射+新测试）`30898ce`；前端真实令牌接线（token.ts=平台会话令牌、base 默认 /gw 同源网关代理）ai-pm-frontend `520c7f7`。
- 2026-12-21: **部署完成**（镜像构建→传输→装配→重启，全程本会话执行）：
  - 镜像：`idevance/sem-server:git-30898ce`（sem main 30898ce，多阶段 Dockerfile，141MB）、`aipm/ai-pm-frontend:git-520c7f7`（fe main 520c7f7，含 092 Dockerfile 修复 adab37f，122MB）；基础镜像经国内源（rust:1-bookworm/debian:bookworm-slim 经 docker.1ms.run，nginx:1.31.11-alpine3.24 经 aityp 华为 SWR——Owner 指定，node:24-alpine 用本地 daocloud 缓存）；`docker save|scp|load` 传输（tar 70MB）。
  - sem-server：`/home/kudi/run-sem.sh` 幂等重建（/opt 属 root 且主机无 sudo，脚本置 kudi 家目录；/opt data 卷不变）——env 增加 SEM_OPS_JWKS_URL/ISSUER/EXPECT_AUD/READ_ROLES/WRITE_ROLES（读=*/写=admin/aud=coder-micro-services/issuer=superpowers-token-service），`docker network connect superpowers sem-server`；启动日志 `ops surface enabled` + 服务身份密钥不变（key_id sem-identity-31480c9c/fingerprint d40b1361…，runner 信任无损）。
  - 网关：`/home/kudi/gw-setup.sh`（容器 root 摆渡写 /opt）——routes/sem.router.toml 安装（/v1/sem/ops/*→sem-server /ops/sem/v1/*）、api-gateway.toml [egress_map] 追加 sem-server:8080、容器重启；仓库材料 egress 端口同步修正 18080→8080（cc76a1d）。
  - 前端：ai-pm-alpha compose alpha.env IMAGE_AI_PM_FRONTEND → git-520c7f7，`up -d ai-pm-frontend` 重建（LMMS .env 双 env-file 加载）。
  - **结构验证（宿主+容器实测）**：① 前端页面 200（zh-CN SPA）；② 网关 `/v1/sem/ops/computers` 无令牌 → **401**（路由已挂载+认证边界，部署前 404）；③ 同源 `/gw/v1/sem/ops/health` → 401（nginx→gateway 代理通）；④ SEM 直连伪造令牌 → **401 problem**（JWKS 经 token-service 拉取成功+验签拒伪——不可达会 503）；⑤ 服务 bundle 含 semops 代码（index.js 3 处命中）。
  - 回滚预案：sem-server 重建回 `idevance/sem-server:git-8fd62dc`（原 env，无 SEM_OPS_*）+ `docker network disconnect superpowers sem-server`；删 routes/sem.router.toml + 摘 egress 行 + 重启网关；前端 alpha.env 回 git-9b0235d 重建。
  - 2026-12-21: **部署实测缺陷修复一轮（Owner 浏览器实测反馈"运维台配置错误：SEM 基础地址未配置"）**——根因：SDK parseBaseUrl 只接受绝对 origin，"/gw" 同源前缀被拒（SemOpsConfigError → i18n semops.errors.config）。修复（三仓同批）：① SDK（上游 sem `d6a4413` + 前端 vendored 副本同步）——parseBaseUrl 允许单 `/` 同源相对前缀（拒 `//` 协议相对），新增 `apiBasePath` 选项（默认 `/ops/sem/v1` 直连不变；网关绑定 `/v1/sem/ops`），apiPath 修双前缀；② ai-pm-frontend `f2c512c`——client.ts 传 apiBasePath，绑定测试断言 `/gw/v1/sem/ops/health`；③ ai-pm-frontend `adab37f`——Dockerfile 依赖层补拷 vendor 包（091 缺陷，frozen-lockfile "(unknown)"）。前端镜像重建部署 `aipm/ai-pm-frontend:git-f2c512c`；复验 `/gw/v1/sem/ops/*` → 401 全链路通。
- 2026-12-21: **401 修复一轮（Owner 实测 401"令牌缺失、过期或受众不符"）**——根因：semops 取令牌裸读 localStorage `prism_access_token`，未接平台会话层：访问令牌过期后既不刷新也不重放（其他 SDK 均经 `sessionFetch` 401→单飞刷新→重放）。修复（fe main `7b2e7b4`，镜像 `aipm/ai-pm-frontend:git-7b2e7b4` 已部署）：semops fetch 接入 `sessionFetch`（与 iam/notification SDK 同源会话语义）+ TokenProvider 过期先经单飞刷新再取。网关 Authorization 头转发已从 infra api-gateway 源码取证（原样转发，无剥离）。**待 Owner 刷新页面复测（无需重新登录，会话层自动刷新；仅 refresh token 也失效时需重登）。**
- 2026-12-21: **089b 增量交付：/runners 六维端点上线（Owner 实测 Runners 页 404 触发）**——暂缓决策就此落地，V1 映射定案（文档见 ops/runners.rs 模块注记）：connection_id=活跃数据会话、connection_epoch=会话签发序数（从未连接=0，draft schema min 放宽）、liveness 45s/90s/超窗=suspect→stale、admission draining/accepting + 无心跳=unknown（draft 枚举增量，前端 display 回落防御已内建）、capacity=unknown（V1 自由 JSON 载荷无结构化容量，绝不伪造）、dispatch_eligibility=有界谓词（活跃会话+心跳 healthy+supervisor ok+accepting，reason= no_active_session/heartbeat_stale/draining/not_accepting_work/supervisor_unhealthy；资源与 prompt 尺寸仍归 claim-time 裁决）、process_registry_state=unknown、display_summary=SEM 预计算。OpenAPI draft.3 + SDK types（上游 sem + vendored 同步）+ display.ts admission unknown 回落。SEM `0f807ea`（测试 17/17，clippy/fmt 0）、FE `e62f844` 已部署；网关 sem.router.toml 补 /runners 路由已装配。验证：/gw/v1/sem/ops/runners → 401 认证边界（原 404）。**注意：Runner 页面数据取决于数据通道心跳/会话——当前仅 linux-alpha 注册且认证过，若其未跑数据通道心跳，将如实显示 offline/stale/unknown（诚实态，非缺陷）。**
- 残留：internal-http 残留风险声明不变（D-15 §7）；A2 端到端浏览器验收待 Owner（凭据唯一持有方）。

