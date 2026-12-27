# DEV-TASK-176 — IVP Remaining Peripheral Routes Extraction (Phase 2G)

- Date: 2026-12-27
- Provider repository: `Idevance/ai-pm`
- Provider ref audited: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Provider tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Task contract blob: `404af1c35afe1610641ee2d6eec68d3cc2bfc606`
- Central HTTP IVP baseline blob: `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`
- Scope: source inspection and evidence recording only. No provider implementation, schema, migration, central protocol, frontend, runtime, test, deployment or release changes.

## 1. Purpose and limits

Phase 2G extends the provider-wide route census with selected peripheral modules and the direct routes registered in `apps/pm-api/src/routes.rs`. This remains an **implementation inventory**, not an approved or generated interface contract. Route registration and handler-level observations are source evidence at the pinned ref only. This report does not claim exhaustive field-level DTO, error, SQL, concurrency or service-transaction extraction.

The DEV-TASK-176 contract prohibits central IVP edits and all non-Goal-chat domain implementation changes. Therefore this phase records peripheral route families as context for consumer impact and later protocol reconciliation; it does not authorize implementing or changing them.

## 2. Source identity

All provider source files below were fetched at the exact commit `05cbe10f7d5f5ba563361345653bb682d8cdc5db`. Blob SHAs:

| Module | Blob SHA |
|---|---|
| `routes.rs` | `203e93d58580f45d9a195cfa796fc9deab1bcf98` |
| `team_llm.rs` | `cdeae2350cfb1da110dbff959c09c93e16abaadc` |
| `team_llm_catalog.rs` | `09bce9e4bd2502cdbd8ee0dd7b28798184354a23` |
| `onboarding.rs` | `63be9560e1e9cb5993e660b6dad4b203624dd0b5` |
| `skills_package.rs` | `5f275139d855d345a1f03d653b7678c0c582ef04` |
| `runner_package.rs` | `0b23b73180d0949738231a84193bcd624fc3611c` |
| `pm_imports.rs` | `b65edf9898ea897659b03914e75cb7770214eaa3` |
| `pm_external_commits.rs` | `fcec0281299615760775b8c7e233a9a4ad422dbb` |
| `ai_roles.rs` | `470474d31a5ac4984febfd99c1b3cd4a48d26b57` |
| `ai_team_monitor.rs` | `8de3a96b09f14ea2d375330bc6a109fdd4fc698a` |
| `ai_team_policies.rs` | `80e37138d43ec5d8b9eefe5b6506c4ee83377066` |
| `pm_devices.rs` | `2b1e80e10d0ffae6970bedf94d2a99cd3e1dfa5b` |
| `human_attention.rs` | `e8ed3c82da8af95b9558df1ebc971eceec28abbe` |
| `issue_risk.rs` | `5f1210edd20ba5e6cb998329a6f6b005a9e3bc67` |
| `viz_handlers.rs` | `1011214f2169a5747ab9ec873ea2aa52c4b80d5f` |
| `pm_repositories.rs` | `a1a3643e54c7b166eb59ae5ca23048bfe119a68b` |
| `outbox_ops.rs` | `4052a212da9e688172228a363023bcf75553a77c` |
| `command_center.rs` | `2f7d46c9539e7628bf72e4d6959ff672ef8050fa` |

Previously extracted modules are not repeated here: identity/team onboarding in Phase 2C; Project/Task/Execution/Repository binding in Phase 2D; governance and acceptance modules in Phase 2E; interactions in Phase 2F.

## 3. Peripheral route inventory and observed boundaries

### 3.1 Team LLM provider and model governance

`team_llm.rs` registers:
- `GET/POST /v1/pm/teams/{team_id}/llm-providers`
- `PATCH/DELETE /v1/pm/teams/{team_id}/llm-providers/{provider_id}`
- provider test, credential replacement and status operations under `/{provider_id}/test`, `/credential`, `/status`
- `GET/PUT /v1/pm/projects/{project_id}/ai-model-policies`

Source comments and guards specify Team Owner/Admin for Team provider management; Project Admin/Member are not substitutes. Cross-tenant access is hidden as 404. Legacy global `/v1/pm/llm/providers*` endpoints are retired. Project AI-model policy is a separate Project-domain guard surface.

`team_llm_catalog.rs` registers:
- `GET/POST /v1/pm/teams/{team_id}/llm-models`
- `PATCH /v1/pm/teams/{team_id}/llm-models/{model_row_id}`
- `GET/PUT /v1/pm/teams/{team_id}/llm-model-authorizations`
- `GET/PUT /v1/pm/teams/{team_id}/llm-model-policies`

Its module contract uses the same Team Owner/Admin boundary. The Project policy route remains in `team_llm.rs`, not the Team catalog router. Exact request/response fields and every error branch remain to be extracted.

### 3.2 Public bootstrap and package distribution

- `onboarding.rs`: `GET /install`, `GET /install/{tool}`. Public, pre-credential onboarding. Markdown is default; `Accept: application/json` or `?format=json` selects JSON. Guide content has a single application source and uses an `<API_KEY>` placeholder rather than returning credentials.
- `skills_package.rs`: `GET /install/packages/release-manifest.json`, `GET /install/packages/{file}`. Public, build-time embedded ZIP. Manifest includes package version and SHA-256; source explicitly limits this to integrity verification, not publisher identity authentication.
- `runner_package.rs`: `GET /install/runners/manifest.json`, `GET /install/runners/{file}`. Public same-origin runner distribution. Directory is configured by `AI_PM_RUNNER_DIST_DIR` (default `/app/dist/runners`); filenames are validated to reject path separators and traversal markers. The detailed response/cache/error contract is not extracted here.

### 3.3 Project import and external commit adoption

`pm_imports.rs` registers:
- `GET/POST /v1/pm/projects/{project_id}/imports`
- `GET /v1/pm/projects/{project_id}/imports/{import_id}`
- `POST .../{import_id}/cancel`, `/terminate`, `/apply`
- `GET .../{import_id}/proposals`

The module states that apply creates a proposal (`outcome='proposed'`) and does not directly write `delivery.*`; the existing human approval/decision chain performs the eventual write. The complete import state machine and per-handler authorization matrix are not fully extracted.

`pm_external_commits.rs` registers:
- `POST /v1/pm/projects/{project_id}/external-commits/discover`
- `GET /v1/pm/projects/{project_id}/external-commits`
- `GET /v1/pm/external-commits/{commit_id}`
- `POST .../{commit_id}/analyze`
- `POST .../{commit_id}/clarifications/{clarification_id}/answer`
- `POST .../{commit_id}/decision`, `/close`
- `GET .../{commit_id}/diff`

The source documents discovery as distinct from adoption. Clarification answers and adoption decisions use the human-decision gate; knowledge changes flow through the knowledge proposal pipeline. Error bodies follow the shared `{message}` convention. Exact DTOs, state transitions, diff bounds and transaction semantics need a dedicated extraction.

### 3.4 AI roles, team monitoring and execution policies

- `ai_roles.rs`: `GET /v1/pm/projects/{project_id}/ai-roles`; `PUT .../{role_id}/enabled`; `GET .../{role_id}/versions`. Reads use Project visibility; writes use tenant Owner/Admin or Project Owner. Project Manager is not sufficient for role disablement (409). Version history is append-only.
- `ai_team_monitor.rs`: `GET /v1/pm/projects/{project_id}/ai-team/overview`, `/ai-team/monitor`, and `/ai-readiness`. Read-only Project-visible projections. The monitor reads recent Runs and a bounded audit-event set; overview aggregates role/run/task/provider binding facts and does not read/decrypt provider credentials.
- `ai_team_policies.rs`: `GET /v1/pm/projects/{project_id}/ai-team/execution-policies`; `PUT .../execution-policies/project`; `PUT/DELETE /v1/pm/tasks/{task_id}/policy-override`. Read uses Project visibility; writes use tenant Owner/Admin or Project Owner. Organization-wide and task-type policy layers are read-only in this V1 surface. A task override requires at least one non-null field; all-null clearing uses DELETE.

These are distinct governance/read models; they must not be collapsed into one generic “AI settings” authorization rule.

### 3.5 Devices and human-attention projections

`pm_devices.rs` registers:
- `GET/POST /v1/pm/devices`
- `GET /v1/pm/devices/{device_id}`
- `POST /v1/pm/devices/{device_id}/bindings`
- `DELETE /v1/pm/devices/{device_id}/bindings/{binding_id}`
- `POST /v1/pm/devices/{device_id}/checks`, `/revoke`, `/credential`, `/credential/permissions`

Device is a directory entity and does not itself hold execution credentials. Registration/binding does not grant Project or repository access. A tenant member sees their own devices; tenant Owner/Admin can see tenant-wide devices. Other users' devices are hidden as 404. Caller-specific `project_accessible` is derived at read time, not stored. The module documents `{message}` errors and authenticated-principal identity.

`human_attention.rs` registers:
- `GET /v1/pm/products/{product_id}/human-attention`
- `GET /v1/pm/human-attention`

Both are read-only derived projections. Product scope and tenant scope have separate caller/channel boundaries; non-interactive machine channels and cross-tenant access are hidden as 404. Replies reuse the existing `POST /v1/pm/interactions/{id}/responses` endpoint; this module introduces no reply route. Visibility of a card does not imply reply authority: the existing interaction service still enforces its own human decision and role gates.

### 3.6 Issue/Risk/Blocker, visualization, repositories and Outbox

- `issue_risk.rs`: `GET/POST /v1/pm/projects/{project_id}/issues`, `/risks`, `/blockers`; ID-level writes `POST /v1/pm/issues/{id}/resolve|cancel`, `/v1/pm/risks/{id}/mitigate|close`, `/v1/pm/blockers/{id}/clear`. Reads require Project visibility. ID-level writes resolve entity ownership and Project visibility before the human-decision channel gate; terminal integrity is also DB-enforced. Errors map to 404/400/403/500.
- `viz_handlers.rs`: slots, artifacts, artifact detail/output, approval requests/decisions, refresh, and live Project view routes under `/v1/pm/visualizations/*`. All endpoints first establish Project visibility (directly or artifact→Project resolution); write operations use the human-decision gate. Errors use `{message}` with 404/409/400/500 mappings. Writes fail closed when the artifact publisher is not configured; live read behavior is a separate projection. This file's opening route comments describe the core read/approval set; the route registration also contains live-view endpoints.
- `pm_repositories.rs`: Project repository list/create; repository patch/delete, verify, update-version confirmation and archive; Project SSH-key list/create/import; key rename/revoke; repository SSH-key binding. Project/repository ownership is checked against the authenticated tenant and Project visibility. Private keys are import-only and never returned; responses expose derived public key/fingerprint. Verified repository/key binding and archive guards include conflict paths. The module uses the shared `{message}` error convention.
- `outbox_ops.rs`: `GET /v1/pm/outbox/dead-letters?project_id=...`, `POST /v1/pm/outbox/events/{event_id}/replay?project_id=...`, `GET /v1/pm/outbox/stats?project_id=...`. Project ID is required; visibility is checked; list limit defaults to 50 and clamps to 1–200. Replay is scoped by both Project and event ID, hiding absent/cross-Project events as 404 and non-dead-letter state as 409. Replay attempts are audited on success/failure outcomes, but audit-write failure is logged and does not block replay response.
- `command_center.rs`: `GET /v1/pm/projects/{project_id}/command-center`. Pure read-model projection, Project visibility first (invisible = 404), block-level degradation, and activity pagination only. Activity limit defaults to 20/max 100; offset floors at zero. Unavailable data is not represented as an empty/zero result.

## 4. Direct root routes outside merged domain modules

At the same provider ref, `routes.rs` directly registers the following operations in addition to the mounted module routers:

| Method | Path | Source-level note |
|---|---|---|
| GET | `/health` | Health probe |
| GET | `/.well-known/jwks.json` | Artifact-service delegated verification keys |
| GET | `/metrics` | Bounded database-backed Prometheus exposition; bearer-auth protected |
| GET | `/v1/pm/setup/status` | Public first-admin setup status |
| POST | `/api/v1/events` | Idempotent inbound event ingestion |
| POST | `/api/v1/supervision/veto` | Supervision veto |
| POST | `/api/v1/supervision/approvals/{id}/decision` | Supervision approval decision |
| POST | `/api/v1/supervision/freeze`, `/unfreeze` | Project freeze/unfreeze |
| GET | `/api/v1/projects/{project_id}/notifications` | Project notification feed |
| GET | `/v1/pm/events/stream` | Audit SSE; source comment documents query-token support because EventSource cannot set Authorization header |
| GET | `/v1/pm/documents`, `/documents/search`, `/documents/{document_id}` | Knowledge document list/search/detail |
| GET | `/v1/pm/projects/{project_id}/goal` | Project formal Goal |
| GET/POST | `/v1/pm/documents/proposals` | Knowledge proposal list/submit |
| POST | `/v1/pm/documents/proposals/{proposal_id}/confirm` | Human red-line confirmation |
| POST | `/v1/pm/documents/revisions/{revision_id}/veto`, `/reindex` | Revision veto and reindex |
| POST | `/v1/pm/documents/reindex` | Project-wide reindex |
| GET/POST | `/v1/pm/documents/{document_id}/references` | Document reference list/add |
| GET | `/v1/pm/documents/{document_id}/index-state` | Index state |
| POST | `/v1/pm/requirements/revisions/{revision_id}/migrate` | Requirement revision migration |

The root router separately nests the MCP service under `/mcp`. MCP is not part of the REST route inventory and must be reconciled with `IVP-AI-PM-MCP-001`; its tools must not be misreported as HTTP REST operations.

The inbound event handler's source comment records 202 accepted, 200 duplicate replay, 409 idempotency conflict, 404 unknown project and 500 internal. This is route-specific behavior and must not be generalized to other POST operations.

## 5. Cross-cutting findings

1. **Authorization is resource- and channel-specific.** Team Owner/Admin, tenant Owner/Admin, Project Owner, Project member, Product member and interactive-human channel are distinct gates. Do not derive one from another.
2. **Read visibility does not imply write authority.** Human-attention cards, role directories and monitoring projections can be visible while their associated mutation/reply path remains separately gated.
3. **Public bootstrap endpoints are intentional exceptions.** `/install*`, setup status and selected well-known/health paths must be reconciled with auth middleware's public-path allow-list, not inferred from router registration alone.
4. **Multiple error envelopes coexist.** Some legacy/direct routes use operation-specific JSON (`error`, `outcome`); shared `/v1/pm/*` modules commonly use `{message}`; Goal-chat has its own extracted mapping. A global single-envelope assumption is unsafe.
5. **Idempotency is endpoint-specific.** The documented event-ingestion idempotency must not be generalized to imports, repository operations, Outbox replay or any Goal-chat operation without direct evidence.
6. **REST and MCP are separate contracts.** The `/mcp` nested service is a different protocol surface.

## 6. Central IVP reconciliation status

Central protocol `protocol/IVP-AI-PM-HTTP-001.md` remains unchanged at blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`. Its status remains **Existing implementation inventory / full route-level extraction pending**.

This phase adds evidence for the listed route families, but does not close the central protocol's missing-canonicalization requirements:
- no complete method/path/DTO/error/auth/pagination/idempotency matrix for all 54 modules;
- no complete service/SQL transaction or locking audit;
- no generated OpenAPI or machine-readable canonical API schema;
- no exhaustive frontend API-client ↔ provider route mapping or contract tests;
- no full authentication middleware/public-path reconciliation;
- no line-by-line reconciliation of central IVP §§2, 7 and 8 against the pinned provider source.

The previously identified provider contract ambiguity for Goal-chat discussion messages versus timeline remains unresolved and is not changed by Phase 2G.

## 7. Verification and boundaries

- Provider source ref and tree were pinned and fetched; all module blob SHAs are recorded above.
- Direct route registration was inspected from `routes.rs` lines 290–463 at the same ref.
- The central IVP blob was re-fetched and matched the recorded baseline.
- No tests, runtime route probes, OpenAPI generation, database queries, migrations, CI or deployment were run.
- No `Idevance/ai-pm` source, schema, migration, database, branch, PR or release was changed.
- No frontend repository was changed.
- No central protocol file was changed.
- Only this evidence report and its result-archive index entry are intended to be committed to `Idevance/dev-ai-om/main`.

## 8. Remaining work

Phase 2G is a partial peripheral extraction, not completion of provider-wide route-level extraction. Next work should focus on:
1. exact request/response DTO fields and status/error mappings for the partially covered modules;
2. service-layer transaction, locking, idempotency and state-transition evidence for imports, external commits, devices, visualizations and repositories;
3. direct-root handlers' request/response/auth semantics and auth middleware public-path reconciliation;
4. the remaining mounted modules not yet extracted at per-route level;
5. frontend generated contract/client mapping and central IVP section-by-section reconciliation.

No implementation scope is expanded by these follow-up items.
