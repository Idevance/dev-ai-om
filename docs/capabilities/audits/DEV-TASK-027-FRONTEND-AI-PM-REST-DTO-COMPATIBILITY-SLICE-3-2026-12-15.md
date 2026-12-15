# DEV-TASK-027 — Frontend / AI-PM REST DTO Compatibility Audit (Slice 3)

- Date: 2026-12-15
- Status: **PARTIAL — representative field-level reconciliation; not full SDK parity acceptance**
- Scope: static source comparison of `Idevance/ai-pm-frontend` API packages and representative feature DTOs against the fixed AI-PM REST implementation.
- Authorization: existing DEV-TASK-027 authorization only; read-only implementation repositories, documentation write in `dev-ai-om` only.

## 1. Frozen source baselines

| Repository | Ref | Exact commit | Basis |
|---|---|---|---|
| `Idevance/ai-pm` | fixed audit pin | `44bd2be64838032f409708d817d80c7959c0ded3` | unchanged REST/MCP audit baseline; not refreshed |
| `Idevance/ai-pm-frontend` | `main` | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` | fetched recursive Git tree for current default branch |

The previously recorded frontend baseline `6fccd56be681adbe5b63442adf475a9711846598` is the direct parent of the current main pin: GitHub compare reports **ahead_by=1, behind_by=0**. The intervening commit is `26a0d913` (`fix(frontend): close post-migration quality gate findings`). It is now part of the fetched `main` tree; it is not treated as an unmerged branch tip. The commit's own remediation report records an earlier execution-branch HEAD `90bc3495`; that historical value is not substituted for current `main`.

## 2. Method and limits

- Read GitHub repository metadata, recursive tree, pinned frontend files and fixed-pin AI-PM files through GitHub.
- Compared request/response names, wrappers, nullability/optionality, enum vocabulary, pagination and error normalization for representative domains.
- No checkout, build, typecheck, tests, CI, HTTP request, service, database or runtime reproduction was performed.
- This is not an exhaustive route-by-route field matrix. Uninspected feature APIs, runtime JSON serialization behavior and deployed frontend/backend pairing remain **NOT VERIFIED**.

## 3. Package architecture findings

### 3.1 `@digua/contracts`

At frontend pin `26a0d913`:
- `packages/contracts/src/index.ts` re-exports generated error-code and permission-code modules.
- `error-codes.ts` contains platform-style `ErrorCode` / `ErrorMessages`; `permissions.ts` contains `PermissionCode` / descriptions.
- Package README explicitly identifies AI-PM `contracts/error-codes.yaml` and `contracts/permissions.yaml` as the authoritative sources, with generated output copied into this frontend package.
- It does **not** provide the feature REST DTOs for Requirement, Task, TaskPlan, Run, Analysis Report, KB, PC or ProjC. Those remain handwritten in `src/api/**`.

Disposition: **PARTIAL**. The generated shared package is a narrow error/permission vocabulary, not a generated REST client/schema. Its existence cannot establish full frontend/backend DTO parity.

### 3.2 `@digua/http`

The transport layer defines generic Axios request methods and `HttpError { code?, status?, data? }`. It accepts `code/message/msg/data` error fields, preserves the raw response body in `data`, and chooses the display message from `message`, `msg`, Axios fallback, optionally translated by code.

AI-PM `/v1/pm/*` `ApiError` intentionally emits only `{ "message": ... }`; this is compatible with the generic transport's message-only path. The transport is not itself a schema validator and its generic `T` return type does not verify response fields.

Disposition: **PASS** for the common message-only error-envelope pairing; **PARTIAL** for the overall error contract because other AI-PM handler families have documented alternate bodies (see §5.5).

## 4. Representative DTO reconciliation

| Domain / surface | Frontend declaration | Fixed AI-PM source behavior | Result |
|---|---|---|---|
| Requirement list | `GET /v1/pm/projects/{project_id}/requirements` → `{items: RequirementCoreEntry[]}` | `pm_requirements.rs::list_requirements` returns `{items}` after project visibility check | **MATCH** |
| Requirement create | `POST .../requirements` → `{requirement: RequirementCoreEntry}` | `create_requirement` returns HTTP 201 and `{requirement}` | **MATCH** |
| Requirement detail | `{requirement, revisions, confirmations}` | Handler constructs those three named members from application detail | **MATCH** |
| Requirement draft create | `{revision: RequirementCoreRevision}` | Handler returns HTTP 201 and `{revision}` | **MATCH** |
| Requirement confirm | `expected_content_hash` required; optional `expected_current_revision_id` / `expected_row_revision` | Handler deserializes `ConfirmRevisionRequest`; application enforces confirmation/CAS semantics | **PARTIAL** — names align in client and request type, but full serde null/missing semantics and response field matrix not exhaustively compared |
| Classic Requirement revision helpers in `pm.ts` | `createRevision` POSTs to `/v1/pm/requirements/{id}/revisions`; `approveRevision` POSTs to `.../{revision_id}/approve` | Current route inventory exposes GET for `.../revisions`; the S02 requirement adapter owns POST draft/submit/confirm/reject routes and explicitly retires the old approve shortcut | **DRIFT** — exported legacy helpers describe retired write paths; repository code search found no call-site result, but that absence is not a runtime proof |
| Task list | `Paged<Task>` | shared `paging()` returns `items,total,page,size`; list handlers use that response builder | **MATCH** at envelope/pagination level |
| Task create | `POST /v1/pm/tasks` → `Task`; frontend requires `project_id`, permits nullable optional milestone/assignee | handler returns 201 with bare Task JSON; service fixes status=draft, revision=1 and default priority=normal; human REST gate is at handler | **PARTIAL** — response shape and primary fields align; complete request-field null/default matrix not closed |
| Task update | frontend requires `revision,title,status,priority`; optional nullable description/assignee | handler accepts `UpdateTaskRequest`; service validates status/priority/title and enforces revision conflict semantics | **PARTIAL** — semantic shape aligns; exact optional/missing serde behavior not fully compared |
| TaskPlan list | `{items: TaskPlanEntry[]}` | `pm_plans.rs::list_plans` returns `{items}` | **MATCH** |
| TaskPlan detail/create | frontend expects bare `TaskPlanDetail`; create and get handlers serialize the detail object directly | `create_plan` returns 201 bare detail; `get_plan` returns bare detail | **MATCH** at envelope level |
| TaskPlan materialization | frontend file defines task-plan models; no matching materialize wrapper was found in the inspected API module | backend registers `POST /v1/pm/task-plans/{plan_id}/materialize` | **NOT VERIFIED / coverage gap** — no claim that the endpoint is unused elsewhere |
| Analysis Report list | `{items: AnalysisReportRow[]}`; frontend always sends `project_id` | backend requires project_id, optionally parses repository_id/status and returns `{items}` | **MATCH** at request/query and envelope level |
| Analysis Report detail / close | frontend detail is bare aggregate; close sends project_id as query parameter | backend detail route and close route use project scope; close returns application `CloseOutcome` | **PARTIAL** — top-level call shape aligns; full ProjC additive field and close-result field-by-field comparison not completed |
| KB / PC / ProjC reads | frontend uses separate `/v1/kb`, `/v1/pc`, `/v1/projc` prefixes and project_id query | these are separate domain API surfaces, not the legacy `/v1/pm/documents` read model | **PARTIAL** — correct domain separation is visible in frontend; complete route/field mapping deferred |
| Cognition | frontend models CognitionRun/Item/ProjectKnowledge with explicit state unions and nullable decision fields | application and REST DTOs were not exhaustively paired in this slice | **NOT VERIFIED** |

## 5. Confirmed compatibility risks / drift

### 5.1 Retired Requirement write helpers remain exported

Frontend `src/api/pm.ts` lines 92–105 still exports:
- `createRevision` → POST `/v1/pm/requirements/{id}/revisions`
- `approveRevision` → POST `/v1/pm/requirements/{id}/revisions/{rid}/approve`

At the fixed AI-PM pin, `pm_lists.rs` registers the revision collection as GET-only, while `pm_requirements.rs` uses the newer draft → submit → confirm/reject lifecycle and its module comment states that the old direct-write and approve routes were retired. The newer `src/api/requirements.ts` correctly models the replacement lifecycle. This is a **confirmed stale exported client surface**; no in-repository call-site was returned by code search, so actual invocation is **NOT VERIFIED**.

### 5.2 Generated contracts are not feature DTO contracts

The frontend package contains generated error/permission vocabularies only. The large feature DTO surface remains local handwritten TypeScript. This is an architecture/maintenance limitation, not by itself a runtime mismatch.

### 5.3 Loose enum and JSON typing weaken compile-time parity

Examples in the inspected feature DTOs include generic `string` state/type fields, `Record<string, unknown>` payloads, and generic approval/blocked arrays. Those declarations accept values beyond the backend's actual vocabulary and cannot prove exhaustiveness. Classify as **PARTIAL / compile-time assurance gap**, not a demonstrated serialization failure.

### 5.4 Nullability is not equivalent to optionality

The code uses both `field?: T` and `field: T | null`. This is meaningful: omitted request fields can trigger backend defaults, while explicit null can request clearing. A complete distinction requires the corresponding Serde `default`, `Option`, `skip_serializing_if`, and handler validation for every request type. This slice verifies selected examples only; remaining field semantics are **NOT VERIFIED**.

### 5.5 Error-body variants can lose structured display information

The common AI-PM `ApiError` emits `{message}`, which the HTTP client handles correctly. However, prior Slice 2 source reconciliation identified handler-specific Task manual-completion bodies using `error/expected_revision/actual_revision` and Run execution-authorization bodies using `code/message` (with mixed code casing). The frontend transport's generic error parser does not define an `error` field; it preserves the complete raw body in `HttpError.data`, but a body with no `message/msg` falls back to Axios's generic message. For `code/message`, the base translator returns the code itself when no generated catalog entry exists, which can replace the server's explanatory message. This is a **confirmed error-normalization risk**; whether each UI consumer renders `data` or `message` is not established here.

## 6. Evidence pins (blob SHA)

### Frontend
- `packages/contracts/src/index.ts` — `9d76a7e7d9b7c1ce6a72a9c0d55144dcd355bf6a`
- `packages/contracts/src/error-codes.ts` — `cf7bff49331bf03513be32e2107b592fc5c705ea`
- `packages/contracts/src/permissions.ts` — `1211eeb0070dabbdc751ba3041f554f783a2a9c1`
- `packages/contracts/README.md` — `970241c785f94178b7472e67df92f9ab08af6cb0`
- `packages/http/src/types.ts` — `8c9dc4dad8dba26ae407b47ecf90dc7453d9cb75`
- `packages/http/src/client.ts` — `b6c39a95167cc7fc63e9d6f07aba5057660cb89c`
- `src/api/pm.ts` — `a73ca57210b5a0e1c3703a4bc1ae9a63135e6d27`
- `src/api/requirements.ts` — `9758010b9a21c8bfe6dae179f7ed905ef37b5a52`
- `src/api/tasks.ts` — `362406f37a3d39c5ebc945e3c0ed5bc1315ec1cf`
- `src/api/task-plans.ts` — `182423f7fce555960257a1cb146103d9da1ac77a`
- `src/api/execution.ts` — `2b26748631ccf23ff32169c01cab10fc5e5003d6`
- `src/api/analysis-reports.ts` — `574d706cd20ec1d26cdd07bc736aa409508e3f00`
- `src/api/knowledge.ts` — `a4183ab2b8923e90da39ff9329878cb4350e30d8`
- `src/api/cognition.ts` — `7be5aae6dd492184e3cf2287966845d15c26f768`
- `src/api/base/client.ts` — `a77af68055bad44da105d1cb497530f7bde181dd`
- `src/api/types.ts` — `433c7aa997401761407762008aad548fa9c31439`

### AI-PM
- `apps/pm-api/src/support.rs` — `a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab`
- `apps/pm-api/src/pm_lists.rs` — `25009bfd6664659e581812a7dcfa28e90be40ce3`
- `apps/pm-api/src/pm_requirements.rs` — `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6`
- `apps/pm-api/src/pm_writes.rs` — `d4621c011e431d8cd61702d9430e9937ae58cc6f`
- `apps/pm-api/src/pm_plans.rs` — `69cc493290293c8064e59edb4f8cde2c7b2bbbdf`
- `apps/pm-api/src/analysis_reports.rs` — `ab4e2364ecc5b710d285745710e865fefd1c9439`
- `apps/pm-api/src/knowledge_services.rs` — `370c77fd10f167a002f44f8929c87960e8282778`
- `crates/pm-application/src/pm_write/task.rs` — `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a`

## 7. Disposition and next boundary

- Frontend pin is frozen for this slice at `26a0d913`; AI-PM remains pinned at `44bd2be6`.
- Confirmed: common message-only `/v1/pm/*` error envelope pairing; selected Requirement, TaskPlan and Analysis Report response wrappers; stale legacy Requirement write helper exports; generic error-normalization risk for alternate error bodies.
- Partial: Task and Requirement request null/default semantics; Analysis Report additive fields; KB/PC/ProjC/Cognition full field parity.
- Not verified: all remaining REST feature DTOs, all client call sites, runtime serialization/deserialization, deployed frontend/backend compatibility and all uninspected endpoints.
- No implementation changes, tests, CI, services, HTTP calls, database queries or runtime execution.
- DEV-TASK-027 remains **In Progress / Authorized**. Its full REST/SDK acceptance criterion remains open. This report does not authorize frontend/backend fixes, API changes, schema changes, or independent review unless separately authorized.
