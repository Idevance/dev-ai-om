# IVP-LMMS-GATEWAY-001 — LMMS API Gateway

- Status: **Gateway boundary confirmed; route-level OpenAPI contract unavailable/incomplete**
- Provider: Idevance/infra — services/api-gateway
- OpenAPI file: https://github.com/Idevance/infra/blob/main/services/api-gateway/openapi.yaml
- Repository integration guide: https://github.com/Idevance/infra/blob/main/README.md

## 1. Purpose

API Gateway is the documented single public entrypoint for browser and client access to LMMS-backed services. It fronts service routes and applies the shared gateway-level request/authentication/routing policies. Direct browser access to internal service ports is not the supported default.

## 2. Current contract evidence

The current services/api-gateway/openapi.yaml is only 274 bytes and does not expose a usable operation inventory. The repository README documents api-gateway at port 3000 in local development and identifies IAM, token, notification, audit and File Service integration surfaces. The gateway route table, forwarding behavior, auth middleware, tenant propagation, rate limits, correlation headers and error normalization have not yet been extracted into a complete machine-readable gateway contract.

Therefore this protocol is an inventory record, not an implementable route contract.

## 3. Consumer rules

- Use the configured API Gateway base URL as the public entrypoint.
- Do not bypass gateway auth, tenant resolution, rate limiting or policy by calling internal services directly from browser clients.
- Use service SDKs and generated shared contracts.
- Preserve the upstream service's permission/error semantics unless the gateway contract explicitly defines a mapping.
- Do not assume every service operation is publicly routed just because it exists in a service OpenAPI.

## 4. Required completion

Publish the gateway's actual route map and for each route record upstream service, method/path mapping, auth policy, tenant propagation, body/response transformation, timeout/retry behavior, rate limits, correlation propagation and error mapping. Add gateway-level contract tests for each exposed route. Until then, keep the status Draft/Inventory and do not treat this file as a gateway API specification.
