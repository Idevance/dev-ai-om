# DEV-TASK-027 REST DTO / Response Reconciliation — Slice 2: Representative Domains

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Related inventory: [REST / MCP / SDK Contract Audit — Slice 1](DEV-TASK-027-REST-MCP-SDK-CONTRACT-AUDIT-SLICE-1-2026-12-15.md)
- Observation date: 2026-12-15
- Fixed AI-PM source baseline: [`44bd2be64838032f409708d817d80c7959c0ded3`](https://github.com/Idevance/ai-pm/commit/44bd2be64838032f409708d817d80c7959c0ded3)
- Scope: representative static comparison of handler request DTO ownership, serde defaults/aliases, response shapes and error envelopes in Requirement, Task, TaskPlan, Run authorization, KB Memory/PC decision and Issue/Risk routes.
- Boundary: documentation only in `dev-ai-om`; no implementation changes, tests, CI, service, database or runtime execution.

## 1. Source evidence

| Source | Blob SHA | Evidence focus |
|---|---|---|
| `apps/pm-api/src/pm_requirements.rs` | `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6` | Requirement handlers and request/response wrapper use |
| `crates/pm-application/src/requirement.rs` | `57cf279321673cc5133e06515795cdd4a616a665` | Create/draft/confirm/reject request DTOs and serialized views |
| `apps/pm-api/src/pm_tasks.rs` | `0659da26d229a13a4b9d6b592a52a59d5cce5e01` | Task transition local DTO and custom conflict responses |
| `crates/pm-application/src/task_read.rs` | `eb9543832497a5601a581cb8c332390311f27bc9` | Task schedule request and typed read models |
| `apps/pm-api/src/pm_plans.rs` | `69cc493290293c8064e59edb4f8cde2c7b2bbbdf` | TaskPlan handler request/response wiring |
| `crates/pm-application/src/task_plan.rs` | `2f97f26628025cc7e4198e79628eb57c2a31bd3f` | TaskPlan request DTO defaults and response models |
| `apps/pm-api/src/pm_runs.rs` | `351468f869b745f0fc45e71699e07357eb16e1f6` | Execution authorization request DTO and custom error bodies |
| `apps/pm-api/src/kb_memory_api.rs` | `484bc0ec4ab3f0da2a6154ca53a56c4f26b14025` | Raw JSON extraction followed by typed parsing for Memory |
| `apps/pm-api/src/knowledge_services.rs` | `370c77fd10f167a002f44f8929c87960e8282778` | PC/ProjC proposal decision parsing and alias semantics |
| `apps/pm-api/src/issue_risk.rs` | `82d6c45c98d45c173c635feda862521c71a0180e` | Local Issue/Risk/Blocker request DTOs and response forms |
| `apps/pm-api/src/support.rs` | `a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab` | Shared `ApiError` envelope |

## 2. Request DTO ownership and field semantics

| Domain / endpoint family | Request DTO source | Required / optional semantics observed | Response pattern |
|---|---|---|---|
| Requirement create / draft / confirm | `pm-application::requirement` | Create: `code`, `title` required; description, type, priority, markdown and basis finding IDs have `serde(default)`. Draft: markdown required; summary and basis finding IDs default optional. Confirm: expected content hash required; expected current revision ID and expected row revision default optional. | JSON wrappers such as `{requirement: ...}`, `{revision: ...}`; lists use `{items: ...}`. |
| Task schedule | `pm-application::task_read::TaskScheduleRequest` | Three optional schedule fields: planned start/end and estimate hours. | Typed service result is wrapped into JSON `task`. |
| Task transition | Handler-local `TaskTransitionBody` | `to` and `reason` required; expected revision defaults to optional. Handler only accepts `to="completed"` and rejects blank reason. | Success: task_id/status/revision. Revision conflict: `error=revision_conflict` plus expected/actual revision. Validation transition rejection: `error=transition_rejected` plus detail. |
| TaskPlan create / draft / materialize | `pm-application::task_plan` | Create: title required; code, source baseline, tasks and instructions default optional/empty. Draft: tasks defaults empty and instructions optional. Materialize: plan revision ID and task keys are optional; omission means current approved revision / all tasks. | Handler uses multiple response forms: plan detail, revision wrapper, decomposition outcome, materialization outcome, handoff payload and progress report. |
| Run execution authorization | Handler-local `GrantAuthorizationBody` / `RevokeAuthorizationPath` | Grant requires reason and new deadline timestamp. Revoke body requires authorization ID. | Grant returns authorization ID, run ID and new deadline; revoke returns authorization ID and boolean. Custom `code/message` error bodies. |
| KB Memory proposal/change | Handler-local `ProposeMemoryBody` / `ProposeChangeBody`, but HTTP extractor first accepts `serde_json::Value` | Propose: memory type/title/summary/change reason required; body optional; refs default empty. Change: action and change reason required; content fields optional at deserialize stage, then update requires type/title/summary and withdraw forbids content fields. | Created receipt; list/detail JSON wrappers. |
| PC / ProjC proposal decision | Shared handler-local `DecisionBody`, HTTP extractor first accepts `serde_json::Value` | action required; note optional with `reason` alias; expected version defaults to optional at Serde layer but is explicitly required by handler logic (CAS). | PC and ProjC share the decision input shape but response refs are domain-specific; ProjC currently returns null published-version fields in this decision response. |
| Issue / Risk / Blocker | Handler-local DTOs | Title required; description and classification fields default optional; cancel reason required; list status optional. | Create returns only `{id}`; list returns `{items}`; resolve/cancel/mitigate/close/clear paths return 204. |

This confirms at least three request-model ownership patterns in one API:
1. Application-layer DTOs directly used by REST handlers.
2. Handler-local DTOs.
3. Generic `Json<Value>` extraction followed by manual deserialization/semantic validation.

These patterns are not inherently incorrect, but they mean a REST schema cannot be derived by scanning only one DTO namespace or one derive macro.

## 3. Confirmed response/error envelope divergence

### 3.1 Shared baseline

`apps/pm-api/src/support.rs` maps common `ApiError` variants to HTTP status and a JSON body containing `message`. This is the common path used by many `/v1/pm/*` handlers.

### 3.2 In-family exceptions

Two representative handler families return bespoke error bodies rather than the shared envelope:

- **Task manual completion** (`pm_tasks.rs`): revision conflict returns `{"error":"revision_conflict","expected_revision":...,"actual_revision":...}`; transition validation returns `{"error":"transition_rejected","detail":...}`. Ordinary request validation and internal errors still flow through `ApiError` and therefore use `{"message":...}`.
- **Run execution authorization** (`pm_runs.rs`): its local authorization-context helper and grant/revoke handlers return `{"code":"internal","message":...}`, `{"code":"run_not_found","message":...}`, or `{"code":"FORBIDDEN","message":...}`. The code vocabulary itself is not normalized (`internal` lowercase, `FORBIDDEN` uppercase). A failure from the shared human-decision gate is converted from `ApiError` and therefore follows the message-only shape, so even this route family can return more than one error envelope.

These are confirmed wire-shape differences at the source level. They may be intentional legacy/client contracts; no client breakage is asserted without a pinned SDK consumer comparison.

### 3.3 Semantic requiredness hidden behind optional Serde fields

The PC/ProjC `DecisionBody.expected_version_no` is `Option<i64>` with `serde(default)`, but the handler rejects absence with “expected_version_no is required (CAS)”. A schema generator inferring requiredness solely from the Rust type would likely describe this field as optional unless the contract is separately annotated. The current REST surface has no generated OpenAPI source to capture that semantic requiredness. This is a confirmed documentation/schema risk, not a runtime acceptance gap.

## 4. Findings

| ID | Finding | Status | Severity / interpretation |
|---|---|---|---|
| API-DTO-01 | REST request DTO ownership is split among application DTOs, handler-local structs and raw-Value-then-parse handlers. | CONFIRMED | Contract-governance / schema-generation complexity; not itself a defect. |
| API-DTO-02 | Shared `ApiError` message-only envelope has confirmed in-family exceptions in Task transition and Run authorization routes. | CONFIRMED | P3 client compatibility risk pending consumer mapping; do not silently normalize. |
| API-DTO-03 | PC/ProjC decision CAS field is semantically required but represented as defaulted `Option<i64>` in the deserialization type. | CONFIRMED | P3 schema-documentation risk; runtime handler still enforces presence. |
| API-DTO-04 | Requirement and TaskPlan use application DTOs, while Issue/Risk and Run authorization use handler-local DTOs; KB/PC handlers also parse generic JSON values manually. | CONFIRMED | Completeness risk for a single-source schema; full DTO matrix remains open. |
| SDK-DTO-01 | These source shapes have not been paired against a frozen frontend SDK commit. | NOT VERIFIED | No claim of frontend mismatch or match. |

## 5. Disposition and next work

- This slice confirms several REST wire-shape patterns and error-envelope exceptions.
- It does not claim a full REST endpoint matrix or complete field-level compatibility analysis.
- The next bounded comparison should inspect the exact frontend API DTOs and generated contract package only after recording the frontend baseline commit that is intended to correspond to AI-PM `44bd2be6`.
- Before any API contract normalization, Owner/product compatibility intent must be established for the existing `error`, `code/message` and `message` response families.

## 6. Limits

- Static source inspection only at AI-PM fixed pin `44bd2be64838032f409708d817d80c7959c0ded3`.
- No tests, CI, HTTP calls, MCP calls, services, database or runtime reproduction were performed.
- No frontend/SDK parity conclusion is made.
- No API, DTO, response, error, schema, SDK, MCP or implementation changes are authorized.
- DEV-TASK-027 remains **In Progress**.
