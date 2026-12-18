# DEV-TASK-027 REST / MCP / SDK Contract Audit — Slice 1: Surface Inventory

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-15
- Fixed AI-PM source baseline: [`44bd2be64838032f409708d817d80c7959c0ded3`](https://github.com/Idevance/ai-pm/commit/44bd2be64838032f409708d817d80c7959c0ded3)
- Scope: static source inventory of REST route composition, REST DTO/schema generation posture, MCP tool registration/input schema and error envelope. This is a first bounded slice, not the complete field-by-field REST/SDK compatibility audit.
- Change boundary: documentation only in `dev-ai-om`; no implementation repository changes, tests, services, database, CI or runtime execution.

## 1. Evidence baseline

| Source | Blob SHA | Relevant range / evidence |
|---|---|---|
| `apps/pm-api/src/lib.rs` | `d736b8ef097657400816ec789c2ce31fe531f9e6` | Public API module declarations |
| `apps/pm-api/src/routes.rs` | `8e9acbd505b4319feac18c89639fa7784958e193` | Router composition: lines 290–429; 55 module routers are merged, plus direct routes and nested `/mcp` |
| `apps/pm-api/src/support.rs` | `a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab` | `ApiError` serialization and paging helper |
| `crates/pm-mcp/src/server.rs` | `71763a8e27996a7a8ce056fae340878a85669f2a` | 26 `#[tool]` registrations, lines 74–601 |
| `crates/pm-mcp/src/tools.rs` | `8c819a230c5bc279f2ae15b51df46c2bddffb6f2` | 25 argument structs and `ToolError`; all argument/nested schema types carry `schemars::JsonSchema` |
| `crates/pm-mcp/src/lib.rs` | `eb4927def287ef27592f304930eb51ffdec726d7` | Module-level MCP inventory comment |
| `crates/pm-mcp/tests/tools.rs` | `73fd6eca82c644631fd2c837d12edbf753f16d1b` | `tools/list` exact-name assertion, lines 438–489 |
| `docs/scenarios/s03/S03-00-api-and-mcp-inventory.md` | `a630d4a028408be67c42a23e7559f1b4d65fbd35` | Historical REST/MCP inventory; declares 19 MCP tools and baseline `3ccb42f` |

## 2. REST route and DTO surface

### 2.1 Route composition

At the fixed baseline, `apps/pm-api/src/routes.rs` merges **55 module-level routers** (lines 311–406), in addition to direct route declarations (health/JWKS/metrics, legacy `/api/v1/*`, documents and other standalone routes) and the nested `/mcp` service. The 55 figure is a router-module count, **not** an endpoint count. `apps/pm-api/src/lib.rs` exposes a wider set of modules, some of which are helpers or route-independent modules; the public-module count must not be substituted for the registered-route count.

The REST surface is therefore distributed across route modules. A complete contract matrix must enumerate each module's `.route(...)` declarations, HTTP method, handler, path/query/body DTO, response shape and error mapping. This slice does not claim that enumeration complete.

### 2.2 REST schema publication posture

- Handler-local request types commonly derive Serde `Deserialize` (examples returned by source search include `pm_writes.rs`, `pm_runs.rs`, `documents.rs`, `pm_reviews.rs`, `pm_interactions.rs`, `ai_conversations.rs`, `task_dependencies.rs`, `human_consultations.rs`, `pm_discovery.rs`, `pm_baseline.rs` and others).
- The repository source search at this fixed baseline found no `utoipa::` usage and no first-party OpenAPI document for the general pm-api REST surface. The only `schemars::JsonSchema` code hit was in `crates/pm-mcp/src/tools.rs`, i.e. the MCP argument model, not REST handlers.
- Response construction is heterogeneous: shared helpers return JSON values; a source search found `Json<serde_json::Value>` in at least 25 pm-api modules (the search result was capped at 25), while other handlers serialize typed domain/application values or build JSON inline.
- `support.rs` defines a shared `ApiError` for the `/v1/pm/*` family and serializes it as `{"message": ...}`; it maps BadRequest/Conflict/NotFound/Forbidden/NotImplemented/Internal and dynamic Text. This is not proof that every legacy route family uses the same error envelope: `routes.rs` documents a distinct legacy `/api/v1/events` response mapping with `error` keys and different status/body shapes.

**Disposition: PARTIAL.** The implementation posture is clear enough to establish that there is no single generated REST schema source in the inspected code surface, but endpoint-by-endpoint request/response fields, nullability, defaults, unknown-field behavior, pagination and error compatibility remain to be enumerated.

## 3. MCP tool contract

### 3.1 Registered tool inventory

The actual `PmMcpServer` tool router at the fixed pin registers **26 tools**:

1. `pm_submit_technical_design`
2. `pm_get_submission_status`
3. `pm_get_task_context`
4. `pm_list_tasks`
5. `pm_submit_document`
6. `pm_propose_document`
7. `pm_confirm_document_proposal`
8. `pm_veto_document_revision`
9. `pm_discovery_get`
10. `pm_discovery_get_context`
11. `pm_discovery_submit_findings`
12. `pm_submit_evidence`
13. `pm_discovery_submit_answers`
14. `pm_discovery_submit_proposal`
15. `pm_discovery_complete`
16. `pm_report_interaction`
17. `pm_poll_commands`
18. `pm_ack_command`
19. `pm_report_checkpoint`
20. `pm_discover_runs`
21. `pm_reacquire_lease`
22. `pm_report_consumption`
23. `pm_claim_task`
24. `pm_get_run_context`
25. `pm_report_progress`
26. `pm_submit_result`

The source has 25 distinct `*Args` structs; `DiscoveryGetArgs` is reused by both `pm_discovery_get` and `pm_discovery_get_context`. All 25 argument structs, plus nested argument types, derive `schemars::JsonSchema` and Serde Serialize/Deserialize. The server binds each registered method to its corresponding typed `Parameters<...>` wrapper. This is a concrete MCP input-schema source, separate from the REST DTO surface.

### 3.2 MCP success and error envelope

- Success values are serialized as structured tool content by `PmMcpServer::tool_result`.
- `ToolError` has seven variants: NotFound, InvalidRequest, Conflict, Forbidden, LeaseExpired, Unsupported and Db.
- The server converts a `ToolError` to an MCP `isError` result carrying the rendered message text; it does not expose a stable structured machine-readable error code in that shared conversion path. Callers therefore must not assume the REST `ApiError` envelope or status-code semantics apply to MCP tool failures.
- Tool descriptions are authored beside the `#[tool]` methods in `server.rs`; argument JSON Schemas derive from the `*Args` types in `tools.rs`. Schema compatibility therefore spans both files and the rmcp/schemars generation behavior.

### 3.3 Stale inventory comments and historical documentation

The executable registration and the exact-name assertion in `tests/tools.rs:438–489` agree on 26 tools. Several comments have not kept pace:
- `crates/pm-mcp/src/server.rs` module comment says it declares “the three pinned MCP tools”.
- `crates/pm-mcp/src/lib.rs` says the tool router registers three pinned names and that all three tools reuse the original ingestion/task-context functions.
- The test file header describes three tool functions; the transport test comment says “the four tool names”; the assertion itself lists 26.
- Historical `S03-00-api-and-mcp-inventory.md` says 19 MCP tools and is explicitly based on older commit `3ccb42f`.

These are confirmed documentation/comment drift, not a mismatch in the current runtime registration source. The exact-name test assertion is current at the fixed pin. No test was executed in this audit.

**Disposition:**
- MCP tool registration vs checked-in expected-name vector: **PASS (static source agreement)**.
- MCP source comments and historical inventory freshness: **FAIL (documentation drift confirmed)**.
- Full MCP input/output schema snapshot and backward-compatibility analysis: **PARTIAL**; the schema types are identifiable, but this slice did not compare every field/default/enum/optional/null semantic against every client.

## 4. Cross-repository SDK parity boundary

The frontend was split into `Idevance/ai-pm-frontend`. The earlier project context records a frontend baseline/PR history, but this audit has not established a frozen, mutually agreed frontend commit to pair with the fixed AI-PM pin `44bd2be6`, nor completed a path-by-path mapping of generated `@digua/contracts`, `@digua/http` and feature API DTOs to the backend handlers.

A recent frontend commit found during repository navigation is not automatically the correct parity baseline and must not be silently paired with the AI-PM source pin. Therefore cross-repository SDK/frontend DTO parity is **NOT VERIFIED** in this slice. No frontend repository was modified.

## 5. Findings and next bounded work

| ID | Finding | Status | Severity / meaning |
|---|---|---|---|
| API-CON-01 | REST route composition is distributed across 55 module routers plus direct route registrations; no single generated REST OpenAPI/JSON Schema source was found in the inspected source baseline. | PARTIAL | Inventory/contract-governance gap; not itself a runtime defect. |
| API-CON-02 | `/v1/pm/*` shared error envelope is `{"message":...}`, while the legacy event route family documents a different response contract. | PARTIAL | Requires family-by-family compatibility mapping; do not normalize by assumption. |
| MCP-CON-01 | Current registration and exact-name test vector agree on 26 MCP tools; older comments/docs still state 3, 4 or 19. | CONFIRMED | Documentation drift; no runtime defect inferred. |
| MCP-CON-02 | MCP tool errors are rendered as `isError` plus text, unlike REST status + JSON body. | CONFIRMED | Client compatibility requirement; ensure SDK adapters do not collapse the distinction. |
| SDK-CON-01 | No frozen paired frontend/backend contract baseline or complete DTO mapping was established. | NOT VERIFIED | No severity assigned until the parity surface is pinned and enumerated. |

Recommended next bounded tranche:
1. Enumerate every registered REST route from all 55 router modules and direct routes, including method, handler and request/response type.
2. Deep-compare representative high-value domains first (Requirement, Task/TaskPlan, Delivery/Run, KB/PC, Issue/Risk) for serde field names, optionality, defaults, enum wire values, error envelope and pagination.
3. Freeze the frontend repository commit that the Owner wants paired with AI-PM `44bd2be6`; then map `@digua/contracts`, `@digua/http` and feature API modules against the backend. Do not use an unmerged feature branch as the default parity baseline.
4. Separately reconcile stale MCP module/test comments and the S03 historical inventory only if a future documentation-only errata tranche is explicitly recorded.

## 6. Limits

- Static GitHub source inspection only at the fixed AI-PM commit above.
- No tests, CI, services, database, runtime MCP `tools/list` request or HTTP request were executed.
- No REST request/response compatibility claim is made for modules not individually compared.
- No SDK/frontend parity claim is made.
- No implementation, schema, API, MCP tool, generated contract, frontend or protocol change is authorized by this report.
- DEV-TASK-027 remains **In Progress** under its existing authorization.
