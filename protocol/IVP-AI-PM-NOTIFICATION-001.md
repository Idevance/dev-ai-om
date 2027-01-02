# IVP-AI-PM-NOTIFICATION-001 — AI-PM 业务事件通知投递（AI-PM → LMMS notification-service）

- 状态：**草稿（Draft）**
- 版本：`0.1.0`
- 创建/更新日期：`2027-01-02`
- 提供方负责人：`Idevance/infra` — `notification-service`（LMMS 通知域，租户公告/未读/已读/推送的权威）
- 消费方负责人：`Idevance/ai-pm` — outbox 消费进程（`pm-worker`、`ai-pm-worker`）
- 协议类型：API（服务到服务）
- 传输方式/绑定：HTTP/1.1 + JSON（集群内直连 `notification-service:8083`，不经 api-gateway）
- 参与程序：`ai-pm` outbox worker（`pm-worker`、`ai-pm-worker`）；`infra` `notification-service`；令牌由 `token-service` 签发
- 规范机器可读模式：TBD（实现时补 `infra/services/notification-service/openapi.yaml` 与请求/响应 JSON Schema）
- 相关决策/需求/任务：`DEV-TASK-188`；现状契约 `IVP-LMMS-NOTIFICATION-001`；服务身份 `IVP-LMMS-TOKEN-001`

## 1. 目的与边界

- 解决的问题：AI-PM 已经在 `integration.notification` 记录业务事实（如 `run_completed`、`change_applied`），但用户侧通知中心只消费 LMMS `notification-service` 的公告；两者之间没有投递通道。本协议定义 AI-PM 以**服务身份**把已记录的业务事件投递为租户内用户的站内通知的线路。
- 范围内：
  - AI-PM outbox worker → notification-service 的单向同步调用；
  - 一次调用创建并发布一条通知（等价于一条 `published` 公告 + 收件人 + 投递记录 + `NotificationAnnouncementPublished` outbox 事件）；
  - 服务身份认证（token-service service-jwt，`aud=notification-service`）与幂等去重（`dedupe_key`）。
- 范围外：
  - 用户面 REST / WebSocket 通知读取与推送（见 `IVP-LMMS-NOTIFICATION-001`）；
  - AI-PM 内部 `integration.notification` 表与 `/api/v1/projects/{project_id}/notifications` 的语义（AI-PM 自有领域）；
  - 公告管理端 UI 行为、邮件/短信/IM 推送；
  - 通知的更新、撤回、已读状态回传（v0.1 不支持，后续版本另议）。
- 领域对象负责人：通知实体、收件范围、已读/未读、推送归 `infra`（notification-service）；“哪个业务事件应该通知谁”归 `ai-pm`。
- 跨领域时的关系负责人：`ai-pm` 负责事件与收件人解析结果（IAM user id 列表）的正确性；`notification-service` 不反查 AI-PM 数据。
- 权威事实来源：`notification-service` 数据库（`ntf_announcements` / `ntf_announcement_recipients` / `ntf_announcement_deliveries` / `ntf_announcement_reads`）；AI-PM 侧 `integration.notification` 是事件记录权威，不因投递成功/失败而改变。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| notification-service | 提供方 | `Idevance/infra` | `notification-service:8083` | 通知域（公告、收件人、投递、已读、WS 推送） |
| ai-pm outbox worker | 消费方 / 调用方 | `Idevance/ai-pm` | `pm-worker`、`ai-pm-worker` | AI-PM 业务事件与收件人解析 |
| token-service | 身份提供方 | `Idevance/infra` | `token-service:8082` | 签发 `aud=notification-service` 的短时 service-jwt |
| api-gateway | 非参与方（必须隔离） | `Idevance/infra` | `api-gateway` | 不得把 `/v1/notification/internal/*` 暴露给浏览器 |

- 调用方主体：AI-PM 进程以 `SERVICE_BOOTSTRAP_FILE` 中 `owner=pm-api` 的 bootstrap token 向 `token-service` 换取 `aud=notification-service` 的短时 service-jwt（与现有 file-service 出站同款：`apps/pm-api/src/files.rs` 使用 `ServiceJwtCache`）。
- 服务身份：Bearer service-jwt；`aud=notification-service`；`tid` 为租户 id；`sub` 为调用方服务名。
- 租户/范围：单条通知只属于一个租户；收件人 `user_id` 必须是该租户内用户的 IAM 主体标识（JWT `sub`）。
- 授权责任：提供方只校验服务身份与请求合法性；收件人集合是否应收到该通知由 AI-PM 在其授权模型内决定，提供方按 `scope_type=user` 原样投递。

## 3. 交互生命周期

- 发起方：AI-PM outbox worker，在处理已提交的业务事件（outbox 至少一次投递）时同步调用。
- 交互类型：请求-响应；无回调。
- 接收与完成语义：提供方在同一数据库事务内完成「幂等占位 + 创建 `published` 公告 + 写收件人 + 写投递记录 + 写 `NotificationAnnouncementPublished` outbox 事件」；响应 200/201 表示已生效。
- 操作身份：公告 `created_by` 记录生产者归因（建议 `pm-api`，最终取值 TBD-3）；**不**要求也不接受用户身份令牌。
- 取消：无取消接口；调用方超时后可按幂等键重试。
- 终态结果：通知处于 `published`；后续用户已读/撤回仍走 `IVP-LMMS-NOTIFICATION-001` 既有用户/管理面。

## 4. 传输方式与端点

- 服务发现/基础地址：`NOTIFICATION_SERVICE_URL`（AI-PM 环境变量；默认 `http://notification-service:8083`）。
- 方法/路由：`POST /notification/internal/notifications`。
- 内容类型/序列化/编码：`Content-Type: application/json`；UTF-8。
- 连接和分帧：单请求单响应；无长连接。
- 负载限制：请求体 ≤ 64 KiB；`recipients` ≤ 500 项（超出返回 400/422，具体错误码 TBD-4）。
- 环境特定配置：AI-PM 需配置 `NOTIFICATION_SERVICE_URL`、`SERVICE_BOOTSTRAP_FILE`、`AI_PM_TOKEN_SERVICE_URL`；未配置时 AI-PM 侧应降级为不投递并告警（不得阻塞 outbox 事件确认，见 §8）。
- TLS/服务身份要求：集群内网明文 HTTP（与 file-service 出站一致）；生产 TLS 由部署面决定（TBD-5）。
- **网关隔离（强制）**：`api-gateway` 现有 `/v1/notification/{rest} → /notification/{rest}` 通配路由会把该路径暴露给浏览器；实现时必须保证 `/v1/notification/internal/*` 被网关拒绝（增加显式 deny 路由或等价机制），并只允许接受 `aud=notification-service` 的 service-jwt。

## 5. 线路契约

### 5.1 请求模式

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 | 示例 |
|---|---|---:|---:|---|---|
| `dedupe_key` | string | 是 | 否 | 1..200 字符；租户内唯一；生产者生成的幂等键，推荐 `pm:notification:{notification_id}` | `"pm:notification:6b1f…"` |
| `title` | string | 是 | 否 | 1..200 字符；纯文本 | `"任务执行完成"` |
| `body` | string | 是 | 否 | 1..4000 字符；纯文本 | `"项目 alpha 的 Run … 已完成"` |
| `recipients` | array\<object\> | 是 | 否 | 1..500 项；v0.1 仅支持 `scope_type=user` | `[{"user_id":"u-1"}]` |
| `recipients[].user_id` | string | 是 | 否 | 租户内 IAM 用户主体标识（JWT `sub`） | `"2b7c…"` |
| `pinned` | boolean | 否 | 否 | 默认 `false`；v0.1 允许但 AI-PM 不使用 | `false` |
| `popover` | boolean | 否 | 否 | 默认 `false`；v0.1 允许但 AI-PM 不使用 | `false` |
| `created_by` | string | 否 | 否 | 生产者归因标识（服务名），缺省 `"system"`；用于公告来源展示/审计 | `"pm-api"` |
| `publish_at` | string (RFC 3339) | 否 | 否 | 缺省 = 现在；早于现在按现在处理；未来时间则按调度语义（TBD-6） | `"2027-01-02T08:00:00Z"` |
| `expire_at` | string (RFC 3339) | 否 | 是 | 必须晚于 `publish_at`；`null` 表示不过期 | `null` |

### 5.2 响应模式

成功（201 新建 / 200 幂等命中）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 | 示例 |
|---|---|---:|---:|---|---|
| `id` | integer (int64) | 是 | 否 | 公告 id（`ntf_announcements.id`） | `1024` |
| `dedupe_key` | string | 是 | 否 | 原样回显 | `"pm:notification:…"` |
| `created` | boolean | 是 | 否 | 201 时 `true`；200 幂等命中时 `false` | `true` |
| `status` | string | 是 | 否 | `"published"`（v0.1 恒为该值） | `"published"` |
| `published_at` | string (RFC 3339) | 是 | 否 | 实际生效发布时间 | `"2027-01-02T08:00:00Z"` |
| `recipient_count` | integer | 是 | 否 | 本次生效的收件人数（去重后） | `3` |

错误响应：统一 JSON `{"error": {"code": "<稳定错误码>", "message": "<人类可读>"}}`；未知错误按 5xx 处理（可重试）。

### 5.3 标识符与时间戳

- `dedupe_key` 为生产者生成的调用幂等键，作用域 = `tenant_id`；保留期限至少覆盖 outbox 重试/死信重放窗口（建议 ≥ 30 天，TBD-7）。
- 时间戳一律 RFC 3339 UTC；数据库存储沿用 `notification-service` 既有约定（`publish_at`/`expire_at`）。
- 公告 id 与 `IVP-LMMS-NOTIFICATION-001` 中的公告 id 同域。

### 5.4 完整示例

请求：

```http
POST /notification/internal/notifications HTTP/1.1
Host: notification-service:8083
Authorization: Bearer <service-jwt aud=notification-service>
Content-Type: application/json

{
  "dedupe_key": "pm:notification:0f4c1a52-1f0e-4c7a-9a0f-0f7d9f7c1a11",
  "title": "任务执行完成",
  "body": "项目 alpha 的 Run 0f4c… 已完成。",
  "recipients": [{"user_id": "2b7c9f0e-…"}],
  "created_by": "pm-api"
}
```

响应（201）：

```json
{
  "id": 1024,
  "dedupe_key": "pm:notification:0f4c1a52-1f0e-4c7a-9a0f-0f7d9f7c1a11",
  "created": true,
  "status": "published",
  "published_at": "2027-01-02T08:00:00Z",
  "recipient_count": 1
}
```

重复投递同一 `dedupe_key` 的响应（200，`created=false`，不重复创建、不重复推送）。

无效示例：`recipients: []` 或 `title` 为空 → 400 `INVALID_ARGUMENT`（错误码命名 TBD-8），不产生任何副作用。

## 6. 身份、权威性与权限

- 调用方身份：服务 `pm-api`/`pm-worker`/`ai-pm-worker`（共享 `owner=pm-api` 的 bootstrap token 换 service-jwt）。
- 服务身份：`aud=notification-service` 的 service-jwt；提供方经 JWKS 校验签名、有效期、`aud`、`tid`。
- 身份认证：`Authorization: Bearer <jwt>`。
- 授权：仅 service 主体可调用内部端点；用户 access token、refresh token、跨租户 token 一律 401/403；不接受 `x-user-id` 等可伪造头。
- 作用范围：`tid` 锁定租户；请求不得携带或覆盖 `tenant_id`。
- 读取/修改副作用：创建公告/收件人/投递/outbox 事件（与 `iam.user.created → welcome` 同款事务）。
- 对象所有权：公告归 `notification-service`；AI-PM 不直接读写其数据库。
- 委派语义：无；提供方不代替 AI-PM 解析项目成员。
- 审计要求：公告 `created_by` 保留生产者归因；提供方日志记录 `dedupe_key`（必要时脱敏）、公告 id、收件人数、调用方 `sub`/`tid`。

## 7. 错误与拒绝行为

| 错误码（建议值，TBD-8） | 传输状态 | 含义 | 可重试 | 可能已生效？ | 调用方操作 |
|---|---|---|---:|---:|---|
| `INVALID_ARGUMENT` | 400 | 字段缺失/超长/recipients 非法 | 否 | 否 | 不重试，告警并修正 |
| `UNAUTHENTICATED` | 401 | 缺失/无效 service-jwt | 否 | 否 | 不重试，告警配置 |
| `FORBIDDEN` | 403 | 非 service 主体 / `aud` 不匹配 / 跨租户 | 否 | 否 | 不重试，告警 |
| `DEDUPE_CONFLICT` | 409 | 同 `dedupe_key` 已存在但载荷指纹不一致 | 否 | 是（旧记录） | 不重试，记录并人工核查 |
| `INTERNAL` | 500 | 服务端内部错误 | 是 | 可能 | 幂等重试 |
| `UNAVAILABLE` | 503 | 依赖（DB/outbox）暂不可用 | 是 | 可能 | 幂等重试 |

## 8. 截止时间、重试与幂等性

- 连接/读取/整体超时：建议 connect 2s、整体 5s（沿用 AI-PM 出站客户端约定，具体值 TBD）。
- 可重试故障：连接失败、超时、429、5xx；4xx（除 429）不重试。
- 退避和抖动：由 AI-PM outbox 既有重试/租约机制决定（不新增专用重试器）。
- 幂等键：`dedupe_key`。提供方以 `(tenant_id, dedupe_key)` 唯一占位（建议复用或扩展 `ntf_event_idempotency`）；占位、公告、收件人、投递、outbox 事件必须同一事务原子生效。
- 重复请求处理：幂等命中返回 200 + 既有 `id`，不重复创建、不重复推送。
- 投递保证：至少一次，效果等价一次（idempotent effect）。
- AI-PM 失败语义：投递失败不改变 `integration.notification` 已记录事实；事件按 outbox 重试；超过重试上限进入死信时应可观测（日志/指标），不阻塞其它事件。

## 9. 顺序与状态机

- 不保证跨通知的全局顺序；同一事件的重试与首次调用等价。
- 单条通知状态：直接创建为 `published`；v0.1 无更新/撤回/取消状态迁移。

| 当前状态 | 输入/事件 | 下一状态 | 负责人 | 重复/过期行为 |
|---|---|---|---|---|
| （不存在） | `POST /notification/internal/notifications` | `published` | notification-service | 同 `dedupe_key` 重放 → 返回既有记录 |

## 10. 版本与兼容性

- 版本位置：请求/响应中不带版本字段；以路由与 OpenAPI 版本记录（初版 `0.1.0`）。
- 向后兼容的变更：新增可选请求字段、新增响应字段、新增错误码。
- 破坏性变更：变更必填字段语义、收件人语义、鉴权要求、路径 → 需新协议版本/新端点并更新本文件与目录。
- 弃用窗口、消费者迁移、回滚兼容性：TBD。

## 11. 可观测性与运维

- 关联/追踪传播：沿用服务网格/OTel 既有传播（如有）；请求头透传 `traceparent` 由实现确认。
- 必需日志字段：`dedupe_key`、公告 id、`recipient_count`、调用方 `sub`、`tid`、耗时、结果。
- 指标：请求量/失败量/幂等命中量/延迟。
- 审计事件：公告 `created_by=pm-api`（或最终确定值）与 `created_at`。
- 脱敏：日志不记录完整标题/正文以外的敏感内容；`dedupe_key` 不含用户隐私。
- 仪表板/告警/运行手册：TBD。

## 12. 一致性与测试

- 提供方契约测试：创建成功（201）、重复调用（200）、幂等冲突（409）、鉴权失败（401/403）、校验失败（400）、事务原子性（outbox 事件与公告同事务）。
- 消费方契约测试：outbox handler 重试/重复调用、HTTP 失败时不误标 delivered、降级配置（未配置 URL）不阻塞。
- 测试向量：正常单收件人/多收件人去重、空收件人拒绝、超长标题/正文拒绝、跨租户令牌拒绝、同一 dedupe_key 不同载荷 409。
- 成功/错误/超时/重试/顺序/版本兼容场景：随实现补齐。
- 端到端验证：AI-PM 产生 `run_completed` → outbox 消费 → notification-service 公告可见（用户公告列表/未读数 +1）→ 前端通知中心展示。

## 13. 安全与隐私

- 不在请求中携带项目内部敏感数据；标题/正文由 AI-PM 生成，属于租户内可见信息。
- 内部端点不得被 api-gateway 暴露给浏览器；网关必须拒绝 `/v1/notification/internal/*`（待实现，见 §4）。
- 服务 JWT 短时有效、按租户铸造；日志不打印令牌。

## 14. 未决问题（TBD）

- TBD-1：内部端点最终路径与错误码命名（实现时与 `infra` OpenAPI 对齐）。
- TBD-2：`recipients` 是否需要支持 role/dept 或额外 `scope_type`（v0.1 仅 `user`）。
- TBD-3：公告 `created_by` 归因取值与前端“系统通知/公告管理”展示策略。
- TBD-4：请求体/收件人数上限与对应错误码。
- TBD-5：TLS/网格内身份要求。
- TBD-6：未来 `publish_at` 的调度语义（v0.1 建议 AI-PM 不使用）。
- TBD-7：幂等键保留期限与清理策略。
- TBD-8：稳定错误码词表。
- TBD-9：撤回/更新能力是否纳入后续版本（避免用户中心出现过期通知）。

## 15. 实现对齐记录（2027-01-02，Phase 1 本地实现；仍为 Draft，待评审确认）

本节记录实现侧对 TBD 的取值与偏差，供评审确认；不表示本协议已批准或已验收。证据与提交见 `result/DEV-TASK-188/README.md`。

- TBD-1（路径/错误体）→ 实现：`POST /notification/internal/notifications`（notification-service 内部路由，不挂用户 rate-limit 层）；错误体 `{"error":{"code","message"}}`（仅内部端点使用；用户面维持既有 `{"error":"…"}`）。网关拒绝浏览器侧 `/v1/notification/internal` 与 `/v1/notification/internal/{rest}`（404）。
- TBD-2（收件人范围）→ v0.1 仅 `user_id`（未支持 role/dept）。
- TBD-3（`created_by` 归因）→ 实现：AI-PM 固定 `created_by = "system:pm"`；系统通知判定为 `system` 或 `system:` 前缀（welcome 公告为 `system`）。前端用户侧显示「系统通知」标签，管理端公告列表对系统通知只读（隐藏发布/撤销），不提供 API 修改。
- TBD-4（上限与错误码）→ 实现：请求体上限 64 KiB（`DefaultBodyLimit`，超限的 JsonRejection 统一映射 400 `INVALID_ARGUMENT`）；`recipients` 1..=500、`title` 1..=200 字符、`body` 1..=4000 字符、`dedupe_key` 1..=200 字符；`user_id` ≤32、`created_by` ≤32（缺省 `"system"`）；控制字符拒绝；收件人去重保序；超限/非法 → 400 `INVALID_ARGUMENT` 无副作用。
- TBD-5（TLS/身份）→ 实现：集群内网明文 HTTP（与 file-service 出站一致）；生产 TLS 由部署面决定（未关闭）。服务身份校验：service-jwt `aud=notification-service`（失败 401 `UNAUTHENTICATED`），`purpose=="service"` 且 `roles` 含 `"service"`、`ct!=true`、`tid>0`、`sub` 非空（否则 403 `FORBIDDEN`/401），鉴权先于 body 解析。
- TBD-6（未来 `publish_at`）→ 实现：v0.1 仅即时发布；未来 `publish_at` 与 `expire_at <= now` 均 400 `INVALID_ARGUMENT`（不支持调度）。
- TBD-7（幂等键保留期限）→ 实现：`ntf_internal_notification_dedupe`（PK `(tenant_id, dedupe_key)`，存 `payload_fingerprint` SHA-256、`announcement_id`、`recipient_count`、`published_at`）持久保留，**暂无自动清理**；推荐键 `pm:notification:{integration.notification.id}`。幂等判定为占位行 + `SELECT … FOR UPDATE` 锁读 `announcement_id`（201 新建 / 200 同指纹重放返回既有 id 与 `created:false` / 409 同键异指纹 `DEDUPE_CONFLICT`），不依赖 `rows_affected`（兼容 MySQL `CLIENT_FOUND_ROWS`）。
- TBD-8（错误码词表，已实现）→ `INVALID_ARGUMENT`(400)、`UNAUTHENTICATED`(401)、`FORBIDDEN`(403)、`DEDUPE_CONFLICT`(409)、`INTERNAL`(500)、`UNAVAILABLE`(503；数据库 PoolTimedOut/PoolClosed/Io/Tls 映射 503)。`UNKNOWN` 仅在调用方解析非协议错误体时作为本地兜底，非服务端输出。
- TBD-9（更新/撤回）→ 未纳入 v0.1。
- 幂等创建语义：新键单事务内写入 `ntf_announcements(status='published')` + `ntf_announcement_recipients(scope_type='user')` + `ntf_announcement_deliveries`（双库冲突忽略）+ 回填占位行 + `ntf_outbox_events`（`NotificationAnnouncementPublished{announcement_id,title,pinned,popover,user_ids}`）；迁移 `V005__internal_notification_dedupe`（mysql/postgres 双版）。
- 调用方（AI-PM）实现对齐：service-jwt 经 `SERVICE_BOOTSTRAP_FILE` + `AI_PM_TOKEN_SERVICE_URL` 铸造，`tid` = `core.tenant.external_key`（`provider='lmms'` 正整数）；`NOTIFICATION_SERVICE_URL` 默认 `http://notification-service:8083`，空/`off` 或无 bootstrap token ⇒ 降级跳过（不阻塞业务事件确认）；无收件人/租户未映射 ⇒ 跳过不外呼。**偏差（待评审）**：§8 建议 4xx 不重试，实现中桥接自身无内部重试，但 4xx 仍由 outbox 统一退避重试，最多 5 次尝试后进入死信并保留 `last_error`。
- 实时信号（WP-4，属 AI-PM BFF ↔ 前端，不在本协议线路内）：`GET /v1/pm/notifications/stream?access_token=`（query token 白名单，与 `/v1/pm/events/stream` 同款）；PG channel `pm_notification`；投递成功（201/200）后发 `{"tenant_id","project_id","kind"}`（不含标题/正文），跳过/失败不发；前端 300ms 去抖刷新未读数 + 当前列表，并有 60s 轮询兜底。
