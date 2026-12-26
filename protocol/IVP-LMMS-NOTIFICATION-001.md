# IVP-LMMS-NOTIFICATION-001 — LMMS Notification Service API

- Status: Existing OpenAPI contract; central behavior review pending（2026-12-26 additive：§Pagination contract `list_mine` 分页信封登记——DEV-REVIEW-159 C-2 漂移断案 + DEV-TASK-160 消费实现对齐）
- Provider: Idevance/infra — services/notification-service
- OpenAPI: https://github.com/Idevance/infra/blob/main/services/notification-service/openapi.yaml
- Consumer SDK: https://github.com/Idevance/infra/tree/main/sdk/notification-services

## Purpose

Notification Service manages tenant announcements, per-user delivery visibility, read state, unread counts, publishing and revocation. Notification delivery is not itself an authorization or business workflow authority.

## Operation inventory

| Method | Path | operationId |
|---|---|---|
| GET/POST | /notification/announcements | list_mine / create |
| GET | /notification/announcements/manage | list_all |
| POST | /notification/announcements/read-all | read_all |
| GET | /notification/announcements/{id} | detail |
| POST | /notification/announcements/{id}/publish | publish |
| POST | /notification/announcements/{id}/read | read_one |
| POST | /notification/announcements/{id}/revoke | revoke |
| GET | /notification/unread-count | unread_count |
| GET | /ntf/internal/migrations/state | handler |

## State and client semantics

OpenAPI defines the announcement schemas, visibility, publishing and revocation operations, read markers and unread-count response. The exact state transitions, authorization codes and pagination constraints must be taken from the schema.

## Pagination contract — `list_mine`（additive, 2026-12-26; normative for consumers）

`GET /notification/announcements`（`list_mine`）自 infra 2026-11-29/30 起返回 **`PagedAnnouncements` 信封**（非裸数组）：

- 形状：`{ items: Announcement[], total: int, page: int, size: int }`；`page` 自 1 起；`size` 默认 20、上限 100。
- 消费方**必须**按 `items` 读取列表；不得假设单页响应即全量（`total > items.length` = 存在未载入页，UI 须如实提示截断，不得伪装全量）。
- 早期裸数组形态为 legacy（2026-11-29 前部署）；消费方如保留 legacy 兜底分支必须显式降级分页事实（total/page/size = null），不得伪造数字。
- 未读计数不走本端点：`GET /notification/unread-count` → `{ count }` 为徽标/计数唯一权威源（DEV-TASK-159 消费口径）。
- 依据链：DEV-REVIEW-159 C-2（infra 四版本服务端源码对照亲证）+ DEV-TASK-160（ai-pm-frontend `15c6a85` 信封解包消费实现，六门绿）。
- 同端点同漂移的潜在消费点 `listAnnouncementsForAdmin`（SDK 同声明）仓内暂零消费——接入消费前须按同法收敛（DEV-TASK-160 实现注释已标注）。

The repository README states the browser notification SDK does not include WebSocket. Consumers must not assume a push channel exists; polling/read APIs and any separate transport must be documented independently.

## Consumer rules

Use the official notification SDK and API Gateway path. A successful notification publish does not mean the recipient has read or acted on the message. Read state is user-scoped; do not share or infer one user's read marker for another user.
