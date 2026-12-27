# DEV-TASK-176 — Central IVP Reconciliation (Phase 2I)

- Date: 2026-12-27
- Status: **PARTIAL RECONCILIATION — §2 / §7 / §8; NOT APPROVAL-READY**
- Provider: Idevance/ai-pm
- Provider source HEAD: 05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Provider tree: d921bcd3d26a71cc758bd1e843af254c222acc13
- Central IVP baseline blob: 8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c
- Accepted HCI-01 provider contract blob: ba3af590b0fd0c6b932596a990e39b6d38d1c0bf
- Evidence inputs: DEV-TASK-176 Phase 1 and 2A–2H reports
- Scope: evidence/reconciliation only. No protocol, Backend source, schema, migration, database or frontend changes.

## 1. Authority and classification

The central protocol remains an existing-implementation inventory, not an approved canonical interface contract. The accepted HCI-01 HTTP contract is a Backend design baseline; it does not itself amend the central IVP. DEV-TASK-176 prohibits editing the central protocol. This report records discrepancies only.

Classifications:
- **IMPLEMENTED / PARTIAL CONTRACT:** provider route family is evidenced, but exact DTO/status/auth/pagination/idempotency/service semantics remain incomplete.
- **MISMATCH / RETIRED:** current route exists but differs from the accepted target, or the target retires it.
- **NOT VERIFIED:** available source evidence does not establish the route.
- **INVENTORY GAP:** provider implementation is evidenced but the central IVP lacks route-level detail.

## 2. Central IVP §2 — known API surface

| Central entry | Provider evidence | Reconciliation |
|---|---|---|
| POST /api/v1/events | Direct root route registered in routes.rs; Phase 2B/2G root-route census. Central IVP documents 202/200/409/404/500 and (project_id, source, idempotency_key) scope. | **IMPLEMENTED / PARTIAL CONTRACT.** Keep this idempotency rule specific to this endpoint. Exact handler DTO and source-line evidence remain to be added. |
| GET /v1/pm/projects | Project router mounted; Phase 2D extracts Project routes and ownership/visibility. | **IMPLEMENTED / PARTIAL CONTRACT.** Query, projection, pagination and exact authorization details are not complete in central IVP. |
| GET /v1/pm/tasks; GET /v1/pm/tasks/{task_id} and revisions | pm_tasks and related modules mounted; Phase 2D extracts Task, revision, dependency, Product-owned Task and transition behavior. | **IMPLEMENTED / PARTIAL CONTRACT.** Central entry omits owner-product facets and owner-dependent authorization/lifecycle behavior. |
| POST /v1/retrieval/query | Main router census does not establish a one-to-one route/handler mapping for this legacy path. | **NOT VERIFIED.** Confirm exact registration and handler before treating this as a current route. |
| Document list/detail/search | Direct document/knowledge routes registered; Phase 2F covers document/file/docproc surfaces. | **IMPLEMENTED / PARTIAL CONTRACT.** Separate document APIs from file proxy and docproc; exact DTO/auth/status remain incomplete. |
| GET /v1/pm/projects/{id}/goal | Direct route included in root-route census. | **IMPLEMENTED / PARTIAL CONTRACT.** Exact projection and auth/error behavior remain to be pinned. |
| Document proposals and decision faces | Proposal, confirm, veto, reindex, references and index-state routes registered; Phase 2F covers human consultation and document processing boundaries. | **IMPLEMENTED / PARTIAL CONTRACT.** Central row collapses distinct operations and omits human decision gates, states and envelopes. |
| Project discovery sessions | pm_discovery mounted; Phase 2F/2G records discovery routes. | **IMPLEMENTED / PARTIAL CONTRACT.** Exact DTO/state/status and human-control semantics remain incomplete. |
| Task Runs list/detail | pm_runs mounted; Phase 2D extracts Run visibility and execution boundaries. | **IMPLEMENTED / PARTIAL CONTRACT.** Exact methods, DTOs, authorization and pagination remain incomplete. |
| Task/Project delivery manifests | pm_delivery mounted; Phase 2D distinguishes delivered from accepted. | **IMPLEMENTED / PARTIAL CONTRACT.** Enumerate both operations and preserve the non-equivalence of delivery and acceptance. |

§2 conclusion: the central table is a family-level index, not a complete route contract. Most families have provider-side evidence; unified retrieval remains NOT VERIFIED against the pinned router evidence. Other entries remain partial until exact handler, DTO, status, authorization and service-effect rows are complete.

## 3. Central IVP §7 — Product / WorkPackage delta

| Central entry | Provider evidence | Reconciliation |
|---|---|---|
| Product Task create/list | Phase 2D records Product-owned Task routes, owner split and unbound Task semantics. | **IMPLEMENTED / PARTIAL CONTRACT.** Product membership is not Project execution authority; unbound Task cannot enter execution lifecycle. |
| Product Task execution-binding | Phase 2D records dual Product + Project membership authorization and binding constraints. | **IMPLEMENTED / PARTIAL CONTRACT.** Binding is a separate capability; Product membership alone grants no Project access. |
| Product WorkPackage create/list | Phase 2D records Product-owned WorkPackage model and migration from Project-owned creation. | **IMPLEMENTED / PARTIAL CONTRACT.** Preserve cross-Project membership and one-WorkPackage-per-Task invariant. |
| DELETE WorkPackage Task membership | Phase 2D distinguishes membership removal from Task deletion. | **IMPLEMENTED / PARTIAL CONTRACT.** Exact status and error branches still need row-level capture. |
| Task-key authorization/lifecycle changes | Phase 2D records owner-dependent authorization and Product-owned Task lifecycle restrictions. | **IMPLEMENTED / PARTIAL CONTRACT.** Central summary does not enumerate every affected detail/revision/schedule/transition/acceptance operation. |
| Retired Project WorkPackage route and replaced Product task-list semantics | Phase 2D records current Product-owned model and legacy disposition. | **MISMATCH / RETIREMENT EVIDENCE PARTIAL.** Verify each retired path explicitly before central cleanup. |

§7 conclusion: provider evidence supports the core Product ownership and WorkPackage model. Exact method/path/handler/status/auth details for every affected Task-key operation remain open. Historical PR/branch provenance is not current-state evidence; the observation point is provider HEAD 05cbe10f.

## 4. Central IVP §8 — Goal-chat collaboration delta

Phase 1 and 2A establish these routes at the pinned provider HEAD:

| Method | Current path | Handler | Reconciliation |
|---|---|---|---|
| GET | /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id} | get_execution | **IMPLEMENTED.** OwnerScope-scoped execution detail. |
| GET | /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/assignments | list_assignments | **IMPLEMENTED.** Safety-subset member view, not full instruction/result payload. |
| POST | /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/cancel | cancel_execution | **IMPLEMENTED.** Execution cancellation is distinct from GoalChat lifecycle cancellation. |
| PATCH | /v1/pm/goal-chats/{goal_chat_id}/collaboration-mode | patch_collaboration_mode | **IMPLEMENTED.** Affects next Execution; in-flight Execution retains its claimed mode. |
| POST | /v1/pm/goal-chats | create_goal_chat | **IMPLEMENTED.** Optional collaboration_mode defaults to single_lead and is validated. |

Phase 2A also extracts authentication middleware, OwnerScope checks, active-human write gates, Goal-chat error envelope and selected status/state/idempotency behavior. Exact serialized response schemas and the complete Goal-chat route matrix remain incomplete.

§8 conclusion: collaboration routes are present and broadly consistent with the central delta. The central section still lacks the full canonical route/DTO/status/error table. Its historical branch-state note must not be read as current absence; pinned provider source is authoritative.

## 5. Cross-cutting discrepancies and gaps

1. The central IVP is family-level; provider has 54 mounted modules plus direct root routes and a larger Goal-chat surface.
2. Error envelopes are not uniform: Imports uses {error}; many routes use {message}; credential branches include {code,message}; Goal-chat has its own mapping.
3. Status codes are operation-specific. The provider uses 201, 202, 200, 204 and route-specific errors; HTTP verb does not determine status.
4. Authorization differs by domain: Team Owner, Product member, Project visibility/member/manager, GoalChat OwnerScope, active human and trusted interactive human are not interchangeable.
5. Idempotency is endpoint-specific. Inbound events, Goal-chat append and Project Imports have distinct scopes and replay semantics.
6. Visibility is not write authority. Device directory/binding, Product membership, Project visibility and execution authority remain separate.
7. Service/database invariants are externally observable: row locks, conditional updates, transaction boundaries, audit ordering and proposal pipelines affect behavior.
8. REST and MCP remain separate. Nested /mcp must be reconciled against IVP-AI-PM-MCP-001, not counted as REST endpoints.
9. Provider route existence does not prove frontend integration. Generated frontend contracts and API-client calls have not been exhaustively mapped.

## 6. Required completion work

- Complete the route-by-route matrix for all 54 mounted modules and direct root routes: method/path/handler, source lines, blob SHA, pinned commit, request/response DTO, success/error status, auth, pagination, idempotency, state guards and domain effects.
- Resolve POST /v1/retrieval/query uncertainty from exact route registration and handler source.
- Verify each §2/§7/§8 route against pinned source, recording absent, renamed, retired and behaviorally mismatched routes individually.
- Reconcile frontend generated contract/client calls separately.
- Reconcile nested MCP routes with the MCP protocol separately.
- Obtain independent review of source pins and classifications.
- Only then prepare a minimal central-IVP delta proposal for Project Control. Do not edit the central protocol under DEV-TASK-176.

## 7. Verification and limits

- Central IVP fetched from Idevance/dev-ai-om/main; blob SHA 8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c.
- Provider source baseline/tree are those recorded in Phase 1/2A–2H; this phase reconciles prior evidence and did not re-fetch every provider file.
- No runtime route probing, tests, PostgreSQL queries, migration, CI, OpenAPI generation, deployment or frontend validation was run.
- No central protocol or Backend implementation file was changed.
- **Overall result: PARTIAL; central IVP remains unapproved and full route-level extraction remains open.**
