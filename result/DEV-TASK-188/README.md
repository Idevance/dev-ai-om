# DEV-TASK-188 — 通知系统接入：结果与证据索引

- Task: `DEV-TASK-188` — 通知系统接入（AI-PM 事件桥接 notify + Vue 前端通知增强，全链路）
- Status: **Phase 0 完成（现状核查 + 设计候选 + 协议草案 + 任务契约）；Phase 1 实现未开始、未改实现仓库**
- Date: `2027-01-02`

## 材料

| 材料 | 用途 | 来源/状态 |
|---|---|---|
| [通知系统接入 — 设计候选 V0.1](../../docs/设计/通知系统接入-设计候选-V0.1.md) | 现状核查、边界、目标架构、实时通道选型、WP 拆分、风险与 OD | `dev-ai-om` main，DRAFT，待评审与 Owner 批准 |
| [IVP-AI-PM-NOTIFICATION-001](../../protocol/IVP-AI-PM-NOTIFICATION-001.md) | AI-PM → notification-service 内部投递端点协议草案（含鉴权/幂等/错误/测试） | `dev-ai-om` main，Draft 0.1.0 |
| [DEV-TASK-188 任务契约](../../docs/开发/任务/DEV-TASK-188-通知系统接入-全链路设计与实现.md) | 范围、验收、验证基线、授权边界 | `dev-ai-om` main |
| 协议目录登记 | `protocol/catalog/README.md` 新增本协议条目 | `dev-ai-om` main |

## 基线（2027-01-02 实读）

- `Idevance/dev-ai-om` `origin/main@73008e63`
- `Idevance/ai-pm` `origin/master@be1395db2`
- `Idevance/ai-pm-frontend` `origin/main@2585017`
- `Idevance/infra` `origin/main@2f5057a6`（本地审查树 `chore/rust-builder-1.100.1-v4@e60c2012`；所读 notification-service / api-gateway / jwt-ctx 与 origin/main 仅 Dockerfile builder tag 差异）
- `Idevance/deploy` `origin/main@751a5bfc`
- 未修改任何实现仓库；未运行实现测试/数据库验证。

## 运行态探测（alpha，2027-01-02）

`GET http://10.1.1.20:3000/...`：

| 路径 | 结果 |
|---|---|
| `/v1/notification/health` | **503** |
| `/v1/notification/ws`（无令牌） | 401（网关路由存在，上游不可用） |
| `/v1/iam/health` | 200 |
| `/v1/pm/health` | 200 |
| `/v1/audit/health` | 200 |
| `/v1/file/health` | 200 |

结论：alpha 上 `notification-service` 当前不健康/未运行，通知系统在 alpha 实际不可用；`Idevance/deploy` 的 `single-node-all-in-one/docker-compose.lmms-extra.yml` 将其列为可选扩展片、未实机部署实证。端到端运行态验证需先恢复该服务（部署变更需 Owner 另行授权）。

## 关键事实摘要（证据位置）

- notification-service 公告模型/管理写面鉴权：`infra/services/notification-service/src/models.rs`、`src/rest.rs`、`src/auth.rs`；系统事件消费先例：`src/service/announcement_service.rs::ensure_welcome_for_user`（单事务 + `ntf_event_idempotency` + outbox `NotificationAnnouncementPublished`）。
- WS：`infra/services/notification-service/src/ws.rs`、`ws_hub.rs`；网关 `ws=true` 仅单向流式，无 Upgrade 隧道：`infra/services/api-gateway/src/router.rs::forward_to_service/forward_streaming`。
- 网关通知路由（含通配 `/v1/notification/{rest}`）：`ai-pm/infrastructure/full-dev/config/api-gateway/routes/notification.router.toml`。
- AI-PM 通知记录与 outbox handler：`ai-pm/crates/pm-infrastructure/src/outbox_handlers.rs::RunCompletedHandler`；`integration.notification` 定义 `ai-pm/migrations/0001_baseline.sql`；读面 `ai-pm/apps/pm-api/src/routes.rs:392-395,1054+` 与 `pm_application::supervision::notifications_feed`。
- AI-PM 服务身份出站先例：`ai-pm/apps/pm-api/src/files.rs`（`digua_common_jwt::ServiceJwtCache`、`SERVICE_BOOTSTRAP_FILE`/`AI_PM_TOKEN_SERVICE_URL`）；SSE 先例：`ai-pm/apps/pm-api/src/audit_stream.rs` + `routes.rs:496-501`。
- 成员与身份映射：`ai-pm/migrations/0063_team_project_ownership.sql`（`core.project.team_id`）、`0038_org_model_phase1.sql`（`core.team_member`）、`core.principal_identity`（provider `"lmms"`，`apps/pm-api/src/auth.rs`）。
- Vue 前端通知中心：`ai-pm-frontend/apps/web/src/api/base/notification.ts`、`api/notifications.ts`、`stores/notifications.ts`、`components/global/notification/NotificationCenter.vue`、`views/settings/NotificationsView.vue`；SSE 先例 `apps/web/src/api/events.ts`。

## 后续（Phase 1，待设计确认/评审后启动）

1. WP-2 `infra/notification-service`：`POST /notification/internal/notifications`（service-jwt、单事务幂等、OpenAPI、网关隔离拒绝 `/v1/notification/internal/*`）。
2. WP-3 `ai-pm`：outbox 侧 `NotificationBridge`（`RunCompletedHandler` 首批接入、收件人解析、降级/重试/幂等测试）。
3. WP-4 `ai-pm`：通知 SSE 刷新信号端点（复用 `audit_stream` 范式）。
4. WP-5 `ai-pm-frontend`：SSE 刷新联动 + 轮询兜底 + 系统通知来源展示 + 测试。
5. 部署前置：alpha 恢复 `notification-service` 并实机验证（另行授权）。
