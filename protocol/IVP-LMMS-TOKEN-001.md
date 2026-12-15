# IVP-LMMS-TOKEN-001 — LMMS Token Service API

- Status: Existing OpenAPI contract; central behavior review pending
- Provider: Idevance/infra — services/token-service
- OpenAPI: https://github.com/Idevance/infra/blob/main/services/token-service/openapi.yaml
- Shared contracts: https://github.com/Idevance/infra/tree/main/contracts

## Purpose

Token Service issues, refreshes, revokes and administers user/service credentials, signing keys, bootstrap tokens, OAuth clients and service JWT audience grants. It is an identity infrastructure service, not a business authorization authority.

## Operation inventory

| Method | Path | operationId |
|---|---|---|
| GET/POST | /admin/bootstrap-tokens | handle_list / handle_create |
| GET/DELETE | /admin/bootstrap-tokens/{owner} | handle_get / handle_delete |
| POST | /admin/bootstrap-tokens/{owner}/rotate | handle_rotate |
| PUT | /admin/bootstrap-tokens/{owner}/status | handle_set_status |
| GET | /admin/keys | handle_list |
| POST | /admin/keys/rotate | handle_rotate |
| DELETE | /admin/keys/{kid} | handle_delete |
| POST | /admin/keys/{kid}/retire | handle_retire |
| POST | /admin/oauth-clients | handle_create |
| PUT | /admin/oauth-clients/{client_id} | handle_update |
| POST | /admin/oauth-clients/{client_id}/reset-secret | handle_reset_secret |
| GET/POST | /admin/service-jwt-grants | handle_list / handle_create |
| GET/DELETE | /admin/service-jwt-grants/{owner}/{audience} | handle_get / handle_delete |
| PUT | /admin/service-jwt-grants/{owner}/{audience}/status | handle_set_status |
| GET/POST | /api-keys | handle_list_api_keys / handle_create_api_key |
| GET/DELETE | /api/v1/admin/oauth-clients/{client_id} | handle_list / handle_delete |
| POST | /internal/bootstrap/ensure-grants | handle_ensure_grants |
| GET | /internal/bootstrap/readiness | handle_readiness |
| GET | /token/internal/migrations/state | handler |
| POST | /tokens/access | handle_access |
| POST | /tokens/refresh | handle_refresh |
| POST | /tokens/revoke | handle_revoke |
| POST | /tokens/user-jwt | handle_user_jwt |
| GET/POST | /v1/admin/bootstrap-tokens | handle_list / handle_create |
| GET/POST | /v1/admin/service-jwt-grants | handle_list / handle_create |
| GET/DELETE | /v1/admin/service-jwt-grants/{owner}/{audience} | handle_get / handle_delete |
| PUT | /v1/admin/service-jwt-grants/{owner}/{audience}/status | handle_set_status |

## Security and lifecycle facts

OpenAPI summaries explicitly state that newly created bootstrap-token and OAuth-client secrets are returned in plaintext only once; signing-key listing returns metadata only; previous JWT verification keys remain available during rotation; retired keys may be deleted only after retention; refresh_token is single-use; revoke updates both database and shared gateway blacklist.

Exact request/response schemas, required headers, JWT claims, key retention, error codes and permissions are defined by OpenAPI and shared contracts. Never log or persist one-time plaintext secret values outside the approved secret-handling flow.

## Consumer rules

Use the Token Service SDK and approved gateway/service identity pattern. Do not mint independent token formats or infer application-level business permission from a token's cryptographic validity. Keep issuer, audience, owner, scope and rotation semantics intact.
