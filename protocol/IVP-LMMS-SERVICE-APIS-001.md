# IVP-LMMS-SERVICE-APIS-001 — LMMS Shared Platform Service APIs

- Status: Existing API/schema inventory; child protocols remain independently versioned
- Provider: Idevance/infra
- Consumers: AI-PM, Artifact Service, frontends and explicitly configured platform clients
- Public entrypoint: api-gateway (port 3000 in local development)
- Shared contract source: contracts/ plus each service's services/*/openapi.yaml
- SDK entrypoints: sdk/, packages/@digua/contracts and packages/@digua/http

## 1. Boundary

LMMS provides shared platform infrastructure: API gateway, token/service identity, IAM, audit, file storage and notifications. It is not the AI-PM business-authorization layer. Consuming Projects retain their own business-domain authority and must not infer business permission from LMMS authentication alone.

The repository documents a single public gateway entrypoint for browser/client access. Consumers should use published TypeScript/Rust/Java SDKs and generated contracts rather than hand-maintaining competing endpoint models.

## 2. Independently specified service surfaces

| Protocol slot | Service | Canonical schema |
|---|---|---|
| IVP-LMMS-GATEWAY-001 | API Gateway | https://github.com/Idevance/infra/blob/main/services/api-gateway/openapi.yaml |
| IVP-LMMS-IAM-001 | IAM Service | https://github.com/Idevance/infra/blob/main/services/iam-service/openapi.yaml |
| IVP-LMMS-TOKEN-001 | Token Service | https://github.com/Idevance/infra/blob/main/services/token-service/openapi.yaml |
| IVP-LMMS-FILE-001 | File Service | https://github.com/Idevance/infra/blob/main/services/file-service/openapi.yaml |
| IVP-LMMS-AUDIT-001 | Audit Service | https://github.com/Idevance/infra/blob/main/services/audit-service/openapi.yaml |
| IVP-LMMS-NOTIFICATION-001 | Notification Service | https://github.com/Idevance/infra/blob/main/services/notification-service/openapi.yaml |

These are six separate protocol slots, not one shared API. Each has its own owner, OpenAPI operations, error/permission semantics and SDK surface. This umbrella document is navigation and boundary only; child protocols must be individually extracted before being marked fully documented/approved.

## 3. Shared conventions and generated contracts

The contracts directory is the shared source for error codes, permission codes, event definitions and HTTP conventions. scripts/contracts-gen.js generates Rust and TypeScript artifacts. Generated outputs must not be hand-edited.

Relevant SDKs:
- TypeScript: packages/@digua/contracts, packages/@digua/http, sdk/iam-services, sdk/audit-services, sdk/file-services, sdk/notification-services.
- Rust: sdk/rust/*-service-sdk.
- Java: sdk/java/*.

## 4. Client integration rules

- Use api-gateway as public entrypoint unless deployment contract explicitly authorizes an internal service address.
- Do not bypass gateway authentication, tenant resolution, rate limiting or request policy from browser clients.
- Use matching SDK and generated contracts.
- Propagate correlation/request identifiers according to contracts/http-conventions.md.
- Preserve service-specific error codes and permission semantics.
- File upload/download uses File Service contract; do not substitute Artifact Service metadata endpoints for object transfer.
- Notification API and notification delivery channels are distinct; current README says browser notification SDK does not include WebSocket.

## 5. Detailed contract status

This inventory is derived from the current repository tree and README. It has not extracted every operation, request/response field and error code from all six OpenAPI files. The six child IDs are registered but not marked fully documented/approved. OpenAPI files and shared contracts remain machine-readable source and must be reviewed individually before a client implementation or Active status.

## 6. Required next extraction

For each child protocol add exact route/method/operationId inventory; request/response schemas and required/nullability constraints; authentication and permission mapping; tenant/object scope; pagination/idempotency/concurrency; error envelope/codes; SDK mapping/version; executable provider/consumer contract tests.
