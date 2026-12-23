# IVP-SEM-OPS-001 — SEM 浏览器运维面协议（读 + 写）

- 状态：**已批准（Owner 2026-12-20 会话确认，DEV-TASK-088 A4）——已批准≠实现授权：TBD ①② 仍开放。0.3.0（2026-12-23）：读面 Runner 对象增量新增 `host_env` + `device_id` 接线修复（§5.6；Owner 指示运维台展示真实 IP/OS/架构，SEM/Linux Runner 同修订实施）**
- 版本：`0.3.0`
- 创建/更新日期：`2026-12-20` / `2026-12-23`
- 提供方负责人：`Idevance/sem`（smark-sem，cognivance-sem 设计线 D-13/D-14/D-15）
- 消费方负责人：`Idevance/ai-pm-frontend`（SEM 运维台页面）；经 `@cognivance-sem/ops-client` SDK 访问
- 协议类型：API（HTTP/JSON，浏览器直连）
- 传输方式/绑定：HTTP（`/ops/sem/v1`，仅 GET=读 / POST=写），内网明文（internal-http；TLS 延期至 SEM 2.0，见 smark-sem AGENTS.md 规则 2）
- 参与程序：`sem-server`（10.1.1.20:18080 部署实例）、`ai-pm-frontend`（浏览器端）、Platform IAM（签发操作员令牌，见 §6）
- 规范机器可读模式：`Idevance/sem` `docs/protocol/openapi/sem-ops-v1-draft.yaml` + `docs/protocol/json-schema/sem-ops-v1.schema.yaml`（提供方拥有；**draft.2 已扩展至全部 8 端点**，`Idevance/sem` `270aadd`，2026-12-20）
- 相关决策/需求/任务：Owner 裁决 2026-12-20（完整运维台一步到位 + 平台 IAM 链路），中央计划 `docs/开发/计划/DEV-计划-012-SEM-运维台-读-写-面-与-IAM-链路.md`（已批准）；定稿任务 `docs/开发/任务/DEV-TASK-088-SEM-OPS-设计定稿与模式扩展.md`

## 1. 目的与边界

- 解决的问题：让运维人员在浏览器中查看 Runner/Computer 基础设施状态，并执行注册码签发/撤销、Runner 撤销（B-same 重注册前置）等基础设施运维操作，摆脱"签码必须 SSH 上服务器跑 CLI"的障碍。
- 范围内：SEM 自有的基础设施身份/状态事实（D-13 六维状态、Computer 清单、身份审计时间线）+ 既有 CLI 语义的写操作（D-15 §4）。
- 范围外：任何业务 Task/Run/Claim/Lease/需求/验收字段（SEM 权威边界）；Runner 线路契约（`IVP-SEM-RUNNER-IDENTITY-001` / `IVP-SEM-RUNNER-DATA-001` 不受本协议影响）；人类身份签发（Platform IAM 职责）；TLS/HTTPS。
- 领域对象负责人：Computer、Runner 身份、注册码、`identity_audit_event` 归 SEM；操作员身份与令牌签发归 Platform IAM。
- 跨领域时的关系负责人：SEM 提供 API 语义；前端/SDK 不得重定义（清单消费者规则）。
- 权威事实来源：本协议 + 提供方机器可读模式 + `Idevance/sem` D-13/D-15 设计稿（语义细节）。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| `sem-server` | 提供方（读+写面） | `Idevance/sem` | 10.1.1.20:18080（alpha） | ops 面 API 语义、基础设施事实 |
| `ai-pm-frontend` | 消费方（浏览器） | `Idevance/ai-pm-frontend` | 10.1.1.20（alpha） | 页面、令牌注入、一次性码展示纪律 |
| Platform IAM（token-service/网关） | 身份提供方 | `Idevance/infra` | 10.1.1.20（alpha） | 操作员身份、`aud=sem-ops` 短时令牌签发 |
| `admin` CLI | 平行受信通道（保留） | `Idevance/sem` | SEM 主机本地 | 破窗通道；与 ops 写面共用同一应用服务层 |

信任边界：浏览器会话 ≠ 受信通道；每个请求自带短时 Bearer JWT，SEM 逐请求验证（§6）。签码明文只出现一次（§5.4）；SEM 永不成为人类身份提供方。未知项标记 TBD（见 §10）。

## 3. 交互生命周期

- 发起方：浏览器前端（经 SDK，transport-only，不缓存、不自动重试）。
- 交互类型：同步请求/响应，单请求单结果；无流、无事件推送（V1 明确排除 WebSocket/SSE）。
- 身份：每请求携带操作员 JWT；`sub` 即操作员身份，写入审计 `operator` 字段。
- 终态：读请求无副作用；写请求成功即落库并同事务追加审计；审计追加失败回滚写操作（D-15 §4）。
- 取消：客户端超时放弃不产生服务端回滚语义；写操作天然幂等性见 §8。

## 4. 传输方式与端点

- 基础地址（alpha 部署）：`http://10.1.1.20:18080/ops/sem/v1`；生产值属部署配置。
- 端点与鉴权 scope：

| 操作 | 方法与路径 | scope |
|---|---|---|
| 健康检查 | `GET /health` | `sem-ops-read` |
| Runner 列表（六维状态） | `GET /runners` | `sem-ops-read` |
| Runner 详情 | `GET /runners/{runner_id}` | `sem-ops-read` |
| Computer 清单 | `GET /computers` | `sem-ops-read` |
| Computer 审计时间线 | `GET /computers/{computer_id}/audit` | `sem-ops-read` |
| 签发注册（新 computer 或既有 computer 追加码） | `POST /enrollments` | `sem-ops-write` |
| 撤销未消费注册码 | `POST /enrollments/{enrollment_code_id}/revocation` | `sem-ops-write` |
| 撤销 Runner（CAS，§9 B-same 前置） | `POST /computers/{computer_id}/runners/revocation` | `sem-ops-write` |

- 内容类型：`application/json`；错误一律 RFC 9457 `application/problem+json`。
- 方法守卫：读路由非 GET、写路由非 POST → 认证前 405。
- 负载限制：读响应 `limit` 默认 100 / 最大 500；写请求体 ≤ 4 KiB。
- CORS：显式 origin 白名单（部署配置；alpha 为 ai-pm-frontend origin）；禁止通配；无 cookie、无重定向、无 ambient 凭据。
- TLS/服务身份要求：V1 无 TLS（延期至 SEM 2.0，如实记录残留风险）；部署必须做入网限制。

## 5. 线路契约

字段级 schema 以提供方 OpenAPI/JSON Schema 为准（§头部路径）；本节锁定关键语义，供双方独立实现与评审。

### 5.1 `POST /enrollments`（签发注册）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---:|---:|---|
| `display_name` | string | `computer_id` 缺省时必填 | 否 | 新建 computer 的显示名 |
| `computer_id` | UUID | 否 | — | 为既有 computer 追加注册码；该 computer 存在活跃 runner 时 409（B-same 需先撤 runner） |
| `ttl_seconds` | integer | 否 | — | 默认 600；夹取边界 **60–3600**（域常量 `ENROLLMENT_TTL_*_SECONDS`），越界 422 |

响应 201：`computer_id`、`enrollment_code_id`、`code`（**明文一次性码，全系统仅此一次出现**；SEM 只存 SHA-256 哈希）、`expires_at`。签发有意非幂等（每次调用即新码）。

### 5.2 `POST /enrollments/{enrollment_code_id}/revocation`（撤销码）

请求 `{ "reason": string? }`。未消费 → 撤销（审计 `enrollment.revoked`）200；已撤销 → **409 非幂等**（`CodeRevoked`，实现证据 `revoke_enrollment` `identity.rs:302`——v0.1.0 草稿曾写"幂等 200"，T1 取证后修正）；已消费 → 409（`CodeAlreadyConsumed`，含并发 CAS 输家）；未知 id → 404。

### 5.3 `POST /computers/{computer_id}/runners/revocation`（CAS 撤销 Runner）

请求 `{ "expected_runner_id": UUID, "reason": string? }`。与 `expected_runner_id` 不符 → 409 且零状态变化；成功路径复现身份稿 §9 事务（撤销 runner 并同事务撤销全部未消费码，追加 `runner.revoked` + 逐码 `enrollment.revoked` 子事件）。

### 5.4 一次性码展示纪律（消费方规范行为）

前端签发成功后：明文码仅展示一次、配对展示 `expires_at` 与"经受信通道交付、禁止进入日志/工单/聊天"警示；不做服务器端二次读取（协议无该端点，也不得增设）。

### 5.5 标识符与时间戳
- `computer_id`/`runner_id`/`enrollment_code_id`：UUID；`event_id`：UUID（审计主键）。
- 时间戳：RFC 3339 UTC（如 `expires_at`）；状态新鲜度语义（`fresh|stale|unknown`，绝不降级为零值）沿用 D-13 §6。

### 5.6 Runner 读面 `host_env`（0.3.0 增量，2026-12-23）

- `GET /runners` 与 `GET /runners/{runner_id}` 的 Runner 对象**增量新增** `host_env`：Runner 心跳上报的主机环境事实（`ip` / `os` / `os_version` / `arch`，均可空字符串 ≤128；见 [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md) §5.2）。子字段 null = 未采集；对象为 null = 该 Runner 从未上报（旧 Agent 兼容）。消费方（运维台）对缺失值呈现"Not reported"，不得伪造或从其他维度推断。
- 同修订修复：Runner 对象 `device_id` 由恒 null 改为真实 `computer_id`（`runner.computer_id`，服务端字段接线；语义为平台设备身份，从未变更）。
- 兼容性：纯增量（字段级 additive），不触碰六维状态/ Computer / 写面既有语义；旧消费方忽略新字段即可。

## 6. 身份、权威性与权限

- 调用方身份：人类操作员（经 Platform IAM 短时 JWT，`aud="sem-ops"`，≤10 分钟）。
- 身份认证：非对称签名（JWKS，`SEM_OPS_JWKS_URL`/`SEM_OPS_ISSUER` 部署配置，`kid` 轮换）；算法白名单钉死（`alg=none`/非白名单 → 401）；`exp` ±30s 可配偏斜；逐请求验证，失败即关。
- 授权：逐操作 scope 检查——读 `sem-ops-read`、写 `sem-ops-write`（audience 统一为 `sem-ops`，D-13 §5 已同步修订）。
- 作用范围：全 SEM 基础设施事实（运维台无项目/租户切片；引入切片需 v2）。
- 副作用：仅 §5.2/§5.3 两个写端点 + 签发；全部同事务追加 `identity_audit_event`，`operator = sub` 逐字记录。
- 委派语义：无（操作员直接操作；无代表他人语义）。
- 审计要求：成功写必须恰好一条主审计事件；审计追加失败回滚业务变更（fixture 证明）。
- **TBD ① 已定案（errata 2026-12-21，DEV-TASK-092；infra 权威事实为准）**：平台令牌即操作员令牌——token-service 以 issuer 权威盖写 `scope="access"`、固定 `aud="coder-micro-services"`（业务 claims 不可覆盖，且网关拒绝 scope≠access 的令牌，"签发 aud=sem-ops 令牌"与平台模型冲突，原 §6 草案语义废止）；操作员授权来自 iam 注入的 `roles` claim。SEM 期望 aud 默认 `coder-micro-services`（`SEM_OPS_EXPECT_AUD` 可覆盖），有效 ops scope = **roles→scope 映射**（`SEM_OPS_WRITE_ROLES` 默认 `admin`、`SEM_OPS_READ_ROLES` 默认 `*`）∪ 令牌显式 `sem-ops-*` scope 声明。实现：`Idevance/sem` `30898ce`。审计 `operator = sub` 不变。

## 7. 错误与拒绝行为

| 状况 | 状态 | problem type |
|---|---|---|
| 签名/过期/受众错/`sub` 空 | 401 | `Unauthorized` |
| scope 不足 | 403 | `Forbidden` |
| 未知 id（认证后） | 404 | `NotFound` |
| 活跃 runner 阻止追加码 / 码已消费 / CAS 不符 | 409 | `Conflict` |
| 请求体非法 | 422 | `InvalidBody` |
| 限流 | 429 | `RateLimited`（带 `Retry-After`） |
| JWKS 源不可用 | 503 | `sem-ops-auth-source-unavailable`（永不 fail-open） |

## 8. 超时、重试与幂等

- 超时：客户端 SDK 不自动重试（D-14 硬规则）；429/5xx 以类型化错误上抛。
- 幂等：**撤销码非幂等**——已撤销 → 409（`CodeRevoked`，§5.2/D-15 §4.2 实现证据）；签发非幂等（有意）；CAS 撤 Runner 世代回放幂等（200 + `replay=true`，§9 事务语义）。errata（2026-12-21）：本行 v0.1.0 草稿残留的"已撤销幂等 200"与 §5.2 矛盾，088 定稿修正了 §5.2 但漏改本行，现对齐。
- 服务端：写路径无重复提交窗口语义（V1 不引入 `Idempotency-Key`）。

## 9. 版本与兼容

- `/ops/sem/v1` 内只允许增量演进；字段删除/枚举收窄/scope 更名/切片引入 → 新主路径 `/ops/sem/v2`（D-13 §6 规则沿用）。
- 本协议**已批准**（Owner 2026-12-20，DEV-TASK-088 A4）：v0.2.0 线路语义冻结为双方实现基线；实现现状（2026-12-23 更新）——SEM ops 路由已实现并在 10.1.1.20:18080 部署运行、前端运维台已上线（DEV-TASK-091 系列，`@cognivance-sem/ops-client` SDK 同步）、集成测试建立（ops_surface 等）；v0.3.0 为纯增量（§5.6）。TBD ①（签发机制）已定案（2026-12-21，见 §6 errata）；②（部署配置值）定案后按增量演进回填，不得破坏已批准语义。

## 10. 完整示例与 TBD 清单

- 请求/响应模式：OpenAPI `1.0.0-draft.2` 覆盖全部 8 端点（含 NotFound/Conflict/InvalidBody/ServiceUnavailable 响应组件）；JSON Schema 26 定义、引用闭合（smark-sem `270aadd`，2026-12-20）。完整线路示例随 T2 一致性测试 fixtures 固化；读面示例沿用 D-13 fixtures。
- **已关闭（T1/DEV-TASK-088，2026-12-20）**：③ 写面 OpenAPI/JSON Schema 扩展——完成；④ 409 冲突枚举与 CLI/应用事务逐一对齐——D-15 §4.4 定稿表（实现证据逐条引用文件+行号；三处设计修正：撤码对已撤销码 **409 非幂等**、TTL 夹取 **60–3600**、CAS 撤 Runner **世代回放幂等 200+replay 标记**；"为既有 computer 追加码"确认为新操作员语义——redeem 侧 B-same 已被 `uq_runner_active_per_computer` 支撑，缺的只是签发命令）。
- 仍开放：② JWKS/issuer/CORS/限流数值（部署配置，alpha 实配归 DEV-TASK-092）。① 已定案（2026-12-21，见 §6 errata）：平台标准令牌 + SEM roles→scope 映射，无 infra 代码改动。

## 11. 一致性测试要求

1. 每个端点的正常/对抗/恢复三路径 fixture（伪造令牌、错误方法、跨源、JWKS 恢复）。
2. 全部错误体 RFC 9457 校验通过；429 带 `Retry-After`。
3. 审计回滚、一次性码单次出现、CAS 零状态变化三条不变量各有断言（D-15 §8 验收清单为准）。
4. CLI 与 ops 写面对同一命令产生同形审计（`operator` 字段除外）。
