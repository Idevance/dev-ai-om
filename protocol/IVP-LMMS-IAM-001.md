# IVP-LMMS-IAM-001 — LMMS IAM Service API

- Status: Existing OpenAPI contract; central behavior review pending
- Provider: Idevance/infra — services/iam-service
- OpenAPI: https://github.com/Idevance/infra/blob/main/services/iam-service/openapi.yaml
- Shared conventions: https://github.com/Idevance/infra/blob/main/contracts/http-conventions.md
- Permission source: https://github.com/Idevance/infra/blob/main/contracts/permissions.yaml

## Purpose and authority

IAM owns authentication and user/tenant/org/role/permission management. It does not own AI-PM business authorization for Projects, Tasks, Runs or approvals. Consumers must preserve the distinction between identity authentication and downstream business permission.

## Operation inventory

| Method | Path | operationId |
|---|---|---|
| POST | /iam/auth/forgot-password | forgot_password |
| POST | /iam/auth/invitations/accept | accept_invitation |
| POST | /iam/auth/login | login |
| POST | /iam/auth/logout | logout |
| POST | /iam/auth/password | change_password |
| POST | /iam/auth/refresh | refresh |
| POST | /iam/auth/register | register |
| POST | /iam/auth/reset-password | reset_password |
| GET | /iam/auth/sessions | list_sessions |
| DELETE | /iam/auth/sessions/{session_id} | revoke_session |
| GET | /iam/auth/setup-status | setup_status |
| GET | /iam/internal/membership-bootstrap | membership_bootstrap |
| GET | /iam/internal/migrations/state | migration_state_handler |
| GET | /iam/internal/users/by-dept/{dept_id} | list_users_by_dept |
| POST | /iam/internal/users/by-ids | batch_get_users_by_ids |
| POST | /iam/internal/users/by-org-and-role | list_users_by_org_and_role |
| GET | /iam/internal/users/by-role/{role_id} | list_users_by_role |
| GET/POST | /iam/org-units | list_org_units / create_org_unit |
| GET/PUT/DELETE | /iam/org-units/{org_unit_id} | get_org_unit / update_org_unit / delete_org_unit |
| PUT | /iam/org-units/{org_unit_id}/users | assign_users |
| GET/POST | /iam/permissions | list_permissions / create_permission |
| GET/PUT/DELETE | /iam/permissions/{permission_id} | get_permission / update_permission / delete_permission |
| GET/POST | /iam/roles | list_roles / create_role |
| GET/PUT/DELETE | /iam/roles/{role_id} | get_role / update_role / delete_role |
| PUT | /iam/roles/{role_id}/permissions | assign_permissions |
| GET | /iam/roles/{role_id}/users | list_users_by_role |
| POST | /iam/tenants | register_tenant |
| GET/POST | /iam/users | list_users / create_user |
| GET/PUT | /iam/users/me | get_me / update_me |
| GET | /iam/users/simple | list_users_simple |
| GET/PUT/DELETE | /iam/users/{user_id} | get_user / update_user / delete_user |
| PUT | /iam/users/{user_id}/roles | assign_user_roles |
| GET | /internal/users/{user_id}/claims | get_user_claims |
| POST | /v1/bootstrap | post_bootstrap |
| GET | /v1/bootstrap/status | get_status |

## Wire schemas and behavior

The linked OpenAPI is the exact source for operation request/response schemas, required fields, status codes, security declarations and error response DTOs. The shared permission catalog and error-code YAML are generated-contract sources; do not duplicate or hand-edit generated clients.

## Consumer rules

Use the API Gateway/public client path and official SDKs unless a deployment contract explicitly permits service-to-service direct access. Never treat successful login or a valid JWT as authorization for an AI-PM business operation. Preserve tenant scope and IAM permission semantics.

## Remaining centralization

A route-level operation inventory is captured here; request/response field tables, auth scheme per operation, permission mapping and conformance test mapping still need extraction from OpenAPI and service tests before this central record can be marked fully reviewed.
