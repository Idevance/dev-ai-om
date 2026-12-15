# IVP-LMMS-NOTIFICATION-001 — LMMS Notification Service API

- Status: Existing OpenAPI contract; central behavior review pending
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

The repository README states the browser notification SDK does not include WebSocket. Consumers must not assume a push channel exists; polling/read APIs and any separate transport must be documented independently.

## Consumer rules

Use the official notification SDK and API Gateway path. A successful notification publish does not mean the recipient has read or acted on the message. Read state is user-scoped; do not share or infer one user's read marker for another user.
