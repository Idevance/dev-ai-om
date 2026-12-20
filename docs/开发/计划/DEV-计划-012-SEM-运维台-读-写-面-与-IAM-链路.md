# DEV-计划-012 — SEM 运维台（读+写面）与 Platform IAM 链路

- 状态：**已批准（Owner 2026-12-20 会话"go"；任务激活与合并授权仍逐任务单独给出）**
- 创建日期：2026-12-20
- 计划负责人（Owner 方向）：luqizheng（本会话记录裁决）
- 设计基线：`Idevance/sem` D-13（读面，已刷新）、D-14（前端 SDK，已刷新）、**D-15（写面 + IAM 链路，新增）**（`0870edf` / `8f2b6cd`）
- 协议基线：`protocol/IVP-SEM-OPS-001.md` v0.1.0 草稿 + 目录登记（`920235bd`）
- 身份语义权威：`IVP-SEM-RUNNER-IDENTITY-001` 与 `Idevance/sem` runner-enrollment-and-cryptographic-identity-draft（§7 撤销 + B-same、§9 事务）

## 1. Owner 裁决记录（2026-12-20）

1. **完整运维台一步到位**：首批同时交付 Runner/Computer 状态页与签码/撤销操作页，不采用"只读先行、写面后置"的分期方案。
2. **操作员认证走平台 IAM 链路**：ai-pm-frontend 登录态经 Platform 授权服务换取 `aud=sem-ops` 短时 JWT（`sem-ops-read`/`sem-ops-write` scope），SEM 逐请求验证；不采用 SEM 本地 operator 令牌。

裁决仅确定方向与安全模型选型；计划批准、任务激活、实现合并各自仍是独立门禁（先例：083"设计确认≠合并授权"）。

## 2. 背景与问题

- Runner 注册（SEM 身份面）与 Harness MCP 设备密钥（ai-pm `cpk_`）是两条独立身份线；运维台只覆盖前者。
- 现状签码只有本地受信 CLI：每上/重注册一台机器都要 SSH 到 SEM 主机，注册码默认 10 分钟过期（alpha 已发生 `dev-windows` 码过期未消费事件，2026-12-20 `01:51Z` 签发 `02:01Z` 过期）。
- SEM 当前无任何浏览器可达端点；读面（D-13）与 SDK（D-14）此前已有草案但未批准、未实现，且 consumer 指向已废弃的 `ai-frontend`。
- Linux runner 已在 alpha 注册并认证成功（`linux-alpha-101120`，runner `d7ae56a8`，2026-12-20），注册链路本身已被真实机器验证。

## 3. 目标 / 非目标

**目标**
1. ai-pm-frontend 内新增 SEM 运维台页面：Runner 六维状态列表/详情、Computer 清单、逐 computer 身份审计时间线。
2. 页面内完成：签发注册（新 computer / 为既有 computer 追加码）、撤销未消费码、CAS 撤销 Runner；一次性码单次展示纪律（§5.4 of IVP-SEM-OPS-001）。
3. SEM 侧 `/ops/sem/v1` 读+写路由，复用与 CLI 相同的应用服务层与身份事务；全部写操作同事务追加 `identity_audit_event`（`operator = JWT sub`）。
4. Platform IAM 链路打通并部署到 10.1.1.20，alpha 内可端到端走通"登录 → 签码 → 面板兑换 → 状态可见"。

**非目标**
- 不做 TLS/HTTPS 与前置 ingress（SEM 2.0 后；smark-sem AGENTS 规则 2）。
- 不动 `IVP-SEM-RUNNER-IDENTITY/DATA-001` Runner 线路契约与 WPF 面板兑换流程。
- 不引入业务 Task/Run 字段、项目/租户切片、Idempotency-Key、WebSocket/SSE、网关代理（V1 直连+CORS 白名单）。
- 不退役 CLI（保留为破窗通道）。

## 4. 工作分解与依赖

| # | 工作项 | 任务契约 | 仓库 | 关键交付物 | 依赖 |
|---|---|---|---|---|---|
| T1 | 设计定稿 + 机器可读模式扩展 | `DEV-TASK-088`（提议中） | sem | D-15 定稿（409 冲突枚举与 CLI §9 事务对齐表回填）；OpenAPI/JSON Schema 扩展写面三端点；中央协议 TBD 回填 | Owner 批准本计划 ✓（2026-12-20） |
| T2 | SEM ops 路由实现 | `DEV-TASK-089`（提议中） | sem | `/ops/sem/v1` 读+写路由、JWT/JWKS 验证（fail-closed）、限流、RFC9457、审计同事务；D-15 §8 十条验收全过 + 既有双边测试绿 | T1、协议批准 |
| T3 | TS SDK 写面扩展 | `DEV-TASK-090`（提议中） | sem | `@cognivance-sem/ops-client` 增补写方法与类型化错误，保持 transport-only 硬规则（不存令牌、不重试、不缓存） | T1 |
| T4 | ai-pm-frontend 运维台页面 | `DEV-TASK-091`（提议中） | ai-pm-frontend | 状态页（六维不坍缩，`display_summary` 用 SEM 预计算值）+ 注册向导（签码/撤销/审计）；一次性码单次展示纪律入验收 | T2/T3、协议批准 |
| T5 | IAM 链路与 alpha 部署 | `DEV-TASK-092`（提议中） | infra + 部署 | token-service `aud=sem-ops` 签发机制定案（回填协议 §6 TBD）；CORS/JWKS/issuer 部署配置；10.1.1.20 端到端验收 | T2、infra 侧授权 |

任务激活时按 §5 任务纪律另立 DEV-TASK 契约（目标/范围/输入/约束/交付物/验收标准/依赖/风险/授权来源/工具/证据要求）。

## 5. 验收门（计划级）

1. T1 定稿前：Owner 评审 D-15 并显式批准（草稿→已批准状态变更记录在案）。
2. T2 合并前：全部 fixture（正常/对抗/恢复）绿；审计回滚、一次性码单次出现、CAS 零状态变化三条不变量有断言；CLI 与 ops 写面审计同形（operator 除外）。
3. T4 合并前：无业务语义坍缩（六维各自呈现）；无 `git add -A` 类污染；CI 按仓库门禁绿。
4. T5 完成定义：10.1.1.20 上以真实操作员账号端到端签码→WPF 面板兑换→状态页可见新 runner，全程留证据（SHA、截图外的文本证据、审计事件 ID）。
5. 安全残留如实记录：internal-http 明文为已知延期项（SEM 2.0），任何报告不得写成"已加密传输"。

## 6. 风险与边界

- **明文 HTTP 上的操作员令牌与一次性码**：内网限制缓解，残留风险已记录（D-15 §7）；若 alpha 暴露面扩大，需提前重估。
- **浏览器成为签发通道的信任边界变更**：由 Owner 裁决 2 授权；审计与 fail-closed 验证是补偿控制，T2 验收不得打折。
- **infra 侧 TBD**：`aud=sem-ops` 签发机制未定案前，T2 的 JWT 验证实现可用测试双亲（自签测试密钥）先行，但不得部署 alpha。
- **跨会话并行**：SEM/Runner/ai-pm 三个开发线同时活跃；各任务写前必须 fetch/rebase 核验主线，协议/设计变更在本计划范围内协调，不得旁路。

## 7. 授权来源与证据要求

- 方向裁决：Owner 2026-12-20（本计划 §1）。
- 实现授权：待 Owner 批准本计划并逐任务激活；合并授权另行授予（先例 083）。
- 证据：每任务报告须含精确源 SHA、测试清单与结果、部署镜像 tag、涉及审计事件 ID；审计/一次性码/CAS 三不变量必须有机器可验证断言。
