# IVP-LMMS-AUDIT-001 — LMMS Audit Service API

- Status: Existing OpenAPI contract; central behavior review pending
- Provider: Idevance/infra — services/audit-service
- OpenAPI: https://github.com/Idevance/infra/blob/main/services/audit-service/openapi.yaml
- Shared error/permission sources: https://github.com/Idevance/infra/tree/main/contracts

## Purpose

Audit Service provides login and operation-log queries, compliance exports and retention-policy operations. It is the infrastructure audit record service; business-domain services remain responsible for deciding which business events must be audited and for their own transaction boundaries.

## Operation inventory

| Method | Path | operationId |
|---|---|---|
| GET | /audit/export/compliance/login/csv/{user_id} | export_login_csv |
| GET | /audit/export/compliance/operation/csv/{user_id} | export_operation_csv |
| GET | /audit/export/compliance/operation/json/{user_id} | export_operation_json |
| GET | /audit/internal/migrations/state | handler |
| GET | /audit/login | query_login_logs |
| GET | /audit/operation | query_operation_logs |
| POST | /audit/retention/cleanup | trigger_cleanup |
| GET/PUT | /audit/retention/policy | get_retention_policy / update_retention_policy |
| GET | /audit/retention/stage/{created_at} | get_data_stage |
| GET | /audit/retention/stats | get_retention_stats |

## Wire and authorization

The linked OpenAPI is authoritative for query filters, date formats, export content types, response schemas, authorization requirements, retention configuration and error codes. Compliance export endpoints are sensitive read operations and must preserve the exact caller scope and audit permissions.

## Consumer rules

Do not use Audit Service as a substitute for the owning business service's transactional audit event. Do not assume logs are synchronously visible before the producer's documented commit/ingestion point. Retention cleanup and policy changes are administrative mutations and must not be invoked by ordinary application clients.
