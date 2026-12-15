# IVP-AI-PM-HTTP-001 — AI-PM Backend HTTP API and Frontend Consumer Contract

- Status: **Existing implementation inventory / full route-level extraction pending**
- Provider: AI-PM backend (Idevance/ai-pm)
- Consumer: AI-PM Frontend (Idevance/ai-pm-frontend), MCP Gateway and explicitly authorized platform integrations
- Implementation source: https://github.com/Idevance/ai-pm
- Frontend boundary: https://github.com/Idevance/ai-pm-frontend/blob/main/README.md
- Related upstream inventory: https://github.com/Idevance/mcp/blob/main/docs/architecture/smark-mcp-upstream-contracts-v1.md

## 1. Ownership

AI-PM owns its REST API behavior, business authorization, Projects, Requirements, Tasks, Runs, approvals, delivery/review/acceptance and business audit. The frontend owns only presentation and client-side interaction; it consumes backend APIs and generated contract artifacts. MCP is another API consumer and must not bypass backend service boundaries or access databases directly.

The frontend repository explicitly states that API/error/permission/OpenAPI contract source and code generation are backend-owned; generated frontend contract packages are checked into its packages directory. The frontend must not import backend source files or maintain competing endpoint schemas.

## 2. Known API surface

Current source documentation and MCP upstream inventory identify these API families:

| API family | Known route(s) | Consumer use |
|---|---|---|
| Inbound events | POST /api/v1/events | Idempotent event submission; README documents 202 accepted, 200 duplicate, 409 idempotency conflict, 404 unknown project/actor, 500 internal |
| Project discovery | GET /v1/pm/projects | Project list |
| Task discovery/detail | GET /v1/pm/tasks; GET /v1/pm/tasks/{task_id} and revisions | Task list/detail |
| Unified retrieval | POST /v1/retrieval/query | KB/PC/ProjC and project knowledge retrieval |
| Document read | GET /v1/pm/documents; GET /v1/pm/documents/{id}; GET /v1/pm/documents/search?q= | KB document listing/current body/search |
| Project goal | GET /v1/pm/projects/{id}/goal | Project context |
| Knowledge proposal | GET/POST /v1/pm/documents/proposals and decision faces | Human-governed knowledge proposal lifecycle |
| Discovery | /v1/pm/projects/{id}/discovery/sessions… | Human-directed discovery |
| Task Runs | GET /v1/pm/task-runs; GET /v1/pm/task-runs/{run_id} | Run status visibility |
| Delivery manifest | GET /v1/pm/tasks/{task_id}/delivery; GET /v1/pm/projects/{project_id}/delivery | Delivery evidence projection; delivered is not accepted |

This is a partial route inventory from current README and MCP source-contract audit, not a complete OpenAPI contract. Exact request/response schemas, authentication headers, all error codes, pagination and concurrency semantics must be extracted from the implementation routes/handlers and generated frontend contracts before this protocol is marked Approved.

## 3. Authentication and authorization

Backend authorization is authoritative. Frontend identity/session handling and MCP credential pass-through must follow the backend's current authentication contract. A caller-provided Project, Task, Run or document identifier is a selector, never proof of visibility or mutation authority. Do not add gateway or frontend authorization that diverges from backend decisions.

The MCP upstream contract records the V1 preference for credential pass-through, with AI-PM performing token verification, activation, membership and executor resolution. That MCP design remains subject to its own approval gates.

## 4. Known idempotency example

AI-PM README documents POST /api/v1/events with body fields:
- project_id
- actor_id
- source
- event_type
- idempotency_key
- payload

Idempotency scope is (project_id, source, idempotency_key). Documented outcomes:
- 202: first accepted, returning event_id and processing_status=queued.
- 200: same key and same payload replay, returning duplicate outcome.
- 409: same key with different payload, idempotency_conflict.
- 404: unknown_project.
- 500: internal.

This example must not be generalized to unrelated write APIs without route-level evidence.

## 5. Missing canonicalization

The repository does not expose a single root OpenAPI file in the current inventory. Before the contract can be marked fully documented:
1. inventory all mounted routers and handlers;
2. reconcile backend-owned error/permission schema with frontend generated package;
3. map frontend API client calls to exact backend operations;
4. capture required fields, nullability, pagination, idempotency, conditional updates and status codes;
5. generate or maintain a machine-readable API description from backend-owned source;
6. add provider/consumer contract tests.

## 6. Change rule

Backend owns the contract. Any externally observable API change must update backend-owned schema/source and consumer-generated artifacts in a coordinated change. Frontend may propose but must not redefine backend semantics.
