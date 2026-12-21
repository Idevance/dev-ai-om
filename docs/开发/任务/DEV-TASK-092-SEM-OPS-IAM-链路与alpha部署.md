# DEV-TASK-092 — Platform IAM 链路定案与 alpha 端到端部署（T5）

- Task ID: `DEV-TASK-092`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: INTEGRATION + DEPLOYMENT + VALIDATION
- Status: **已激活（In Progress）——Owner 2026-12-21 会话"授权"（含 infra 侧动工授权 + PR #43 部署前置合并）**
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
- 2026-12-21: **TBD ① 定案（零 infra 代码改动）**：读 infra `token-service/src/issuer.rs`+gateway middleware 取证——平台令牌 issuer 权威盖写 `scope="access"`、固定 `aud="coder-micro-services"`，网关拒绝 scope≠access（"签 sem-ops scope"路径与网关模型冲突，废止）；令牌带 iam 注入 `roles`。定案：平台标准令牌即操作员令牌，SEM 侧 roles→scope 映射（`SEM_OPS_WRITE_ROLES` 默认 admin、`SEM_OPS_READ_ROLES` 默认 `*`、aud 默认 coder-micro-services）。协议 §6/§10 errata + 目录 + OpenAPI securitySchemes 回填。SEM 实现（roles 映射+新测试）`30898ce`；前端真实令牌接线（token.ts=平台会话令牌、base 默认 /gw 同源网关代理）ai-pm-frontend `520c7f7`。)

