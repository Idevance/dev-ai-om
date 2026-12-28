# DEV-TASK-176 — Goal-chat remaining routes deep extraction, Phase 2L

- Status: **PARTIAL — SOURCE-PINNED SERVICE / ROUTE EXTRACTION**
- Provider: `Idevance/ai-pm`
- Pinned provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Source tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- API router blob: `7c58d8caa647868274a1624c0dc352f38dbc77f5`
- Workspace service blob: `4074e95bd4992f1eedb49cf0c24c99db35031ce8`
- Domain-object service blob: `b1bc73c1235ad80c4f4d12ecb9690b0b7bfd9e3e`
- Activation service blob: `c6991552fcc2a2890a05c74248412956849126de`
- Cognition service blob: `d71601eacadafaaadad3de40b71776d00d258276`
- Refresh service blob: `f4dcc0792bb9ab28aa075f1977beaab25b05b230`
- Lifecycle / Handoff service blob: `90e3b6941925f845929673e1e0f50f630d369e16`
- Execution / collaboration service blob: `fe40a540efca4544bab71e6df904c426122c5ac5`
- Discovery service blob: `8b3b49ef10631af59d7cf1b157efb7dea147b108`
- Accepted HCI-01 Backend HTTP design baseline: `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf`
- Central IVP current at inspection: `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`

## 1. Scope and evidence boundary

This phase extends Phase 2K to the remaining registered Goal-chat REST surfaces: Goals, Outputs, Subject Workspace, Domain Objects, activation records, working cognition, cognition refresh, Execution/Assignments, collaboration mode, lifecycle completion/cancellation, sender-side Handoff and retained-Output discovery.

The extraction is based on source files fetched at the pinned provider HEAD. It is not runtime evidence. No Backend source, schema, migration, database, frontend, central protocol, or deployment artifact was changed. No tests, SQL execution, runtime route probe, OpenAPI generation, CI, or deployment was run.

The accepted HTTP design baseline is a comparator, not proof that these legacy routes implement V0.4. The unapproved IVP delta proposal remains **PROPOSAL / DRAFT** and is not an implementation authority.

## 2. Registered route matrix

All paths below are registered by `apps/pm-api/src/pm_goal_chat.rs::router()`. Unless stated otherwise, handlers extract server-authenticated `AuthedPrincipal`, construct `ActingPrincipal` from server-side tenant/principal/auth_mode, and delegate authorization to the application service.

| Method | Path suffix | Handler | Success response |
|---|---|---|---|
| GET | `/{goal_chat_id}/goals` | list_goals | 200 `{items}` |
| POST | `/{goal_chat_id}/goals` | create_goal | 201 `{goal}` |
| PUT | `/{goal_chat_id}/goals/{goal_id}` | update_goal | 200 `{goal}` |
| POST | `/{goal_chat_id}/goals/{goal_id}/confirm` | confirm_goal | 200 `{goal}` |
| POST | `/{goal_chat_id}/outputs` | create_output | 201 `{output}` |
| GET | `/{goal_chat_id}/outputs/{output_id}` | get_output | 200 `{output}` |
| PUT | `/{goal_chat_id}/outputs/{output_id}` | update_output | 200 `{output}` |
| POST | `/{goal_chat_id}/outputs/{output_id}/retain` | retain_output | 200 `{output}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/workspace` | get_workspace | 200 `{outputs,cognition,goals}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/domain-objects` | list_domain_objects | 200 `{objects,integrity}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/domain-objects/{authority}/{object_type}/{object_id}` | get_domain_object | 200 `{object}` |
| POST | `/{goal_chat_id}/subjects/{subject_id}/domain-objects/activate` | activate_domain_object | 200 `{activation}` |
| POST | `/{goal_chat_id}/subjects/{subject_id}/domain-objects/deactivate` | deactivate_domain_object | 200 `{activation}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/activations` | list_activations | 200 `{activation_snapshot}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/cognition` | get_subject_cognition | 200 `{cognition}` |
| POST | `/{goal_chat_id}/subjects/{subject_id}/cognition/refresh` | request_cognition_refresh | 202 `{refresh}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/cognition/refresh` | list_cognition_refreshes | 200 `{items}` |
| GET | `/{goal_chat_id}/subjects/{subject_id}/cognition/refresh/{refresh_id}` | get_cognition_refresh | 200 `{refresh}` |
| GET | `/{goal_chat_id}/executions/{execution_id}` | get_execution | 200 `{execution}` |
| GET | `/{goal_chat_id}/executions/{execution_id}/assignments` | list_assignments | 200 `{items}` |
| POST | `/{goal_chat_id}/executions/{execution_id}/cancel` | cancel_execution | 200 `{execution}` |
| PATCH | `/{goal_chat_id}/collaboration-mode` | patch_collaboration_mode | 200 `{goal_chat}` |
| POST | `/{goal_chat_id}/complete` | complete_goal_chat | 200 `{goal_chat}` |
| POST | `/{goal_chat_id}/cancel` | cancel_goal_chat | 200 `{goal_chat}` |
| POST | `/{goal_chat_id}/handoffs` | create_handoff | 201 `{handoff}` |
| GET | `/{goal_chat_id}/handoffs` | list_handoffs | 200 `{items}` |
| POST | `/{goal_chat_id}/handoffs/{handoff_id}/mark-submitted` | mark_handoff_submitted | 200 `{handoff}` |
| GET | `/v1/pm/goal-chat-outputs/discover?q=...` | discover_outputs | 200 `{items}` |

The path prefix for the first 26 rows is `/v1/pm/goal-chats`. The discovery route is a separate top-level path.

## 3. Goals

### Request / response

`UpsertGoalRequest` accepts optional `title`, `description`, `background`, `expected_outcome` (all default to absent). There is no client-supplied status or revision. `GoalView` returns `id,title,description,background,expected_outcome,status,revision,created_at,updated_at`.

- List: tenant + GoalChat scoped; ordered `created_at,id`; returns all matching Goal rows (no cursor/limit in this service).
- Create: active GoalChat required; inserts Goal with initial status as defined by DB default; route returns 201.
- Update: active GoalChat required; transaction locks GoalChat `FOR UPDATE`, updates fields, resets status to Pending, increments revision and timestamp; commits, then reloads row.
- Confirm: explicit command only; transaction locks GoalChat `FOR UPDATE`, sets status Confirmed and updates timestamp/revision according to service SQL; commits, then reloads row.

The module contract comments state only explicit `confirm_goal` may set Confirmed. Any field modification returns it to Pending. LLM suggestions do not create Goal rows; they remain reply metadata. This is current implementation evidence, not a statement that Goal CRUD is part of the accepted V0.4 Discussion route set.

## 4. Outputs and Workspace

### 4.1 DTOs

`CreateOutputRequest`: required `source_subject_id,title,content`; optional `source_message_ids[]` (default empty) and `maturity` (default `draft`). `UpdateOutputRequest`: required `title,content`; optional `maturity` (default `draft`). Maturity accepts only `draft|confirmed`.

`OutputView` flattens Output row fields `id,source_subject_id,title,content,maturity,retained_at,revision,created_at,updated_at` and adds ordered `sources[]` message IDs.

### 4.2 Create and provenance

Create requires active GoalChat. In the caller's transaction, the service validates non-empty trimmed title/content, validates maturity, verifies source Subject belongs to the same GoalChat, de-duplicates source message IDs while preserving input order, and verifies each message belongs to the same GoalChat and is visible in the source Subject's fork lineage. It inserts `goal_chat.output` and its `output_source` rows. Provenance is therefore established at creation and is not an editable field.

### 4.3 Retain and edit

Retain requires active GoalChat and uses a GoalChat row lock. It sets `retained_at` only when null; repeated retain is idempotent; nonexistent Output returns `output_not_found`. Retention is a distinct user action and is the eligibility condition for cross-context discovery; maturity is not an access gate.

Update requires active GoalChat and validates title/content/maturity. It updates only title/content/maturity/revision/timestamp; provenance is deliberately absent from the DTO and cannot be rewritten by this command. The update statement itself is not wrapped in an explicit GoalChat lock transaction in this function.

Get re-authorizes via `load_goal_chat`, then tenant + GoalChat + Output ID query and loads ordered provenance IDs.

### 4.4 Workspace read

Workspace verifies GoalChat access and Subject membership. It returns:
- retained Outputs whose `source_subject_id` is exactly the requested Subject (not automatically merged from sibling Subjects), ordered by `retained_at DESC,id DESC`;
- current working cognition in summary form (object `detail` fields stripped);
- all Goal rows for the GoalChat, ordered by `created_at,id`.

Workspace cognition is explicitly non-authoritative working cognition, not a formal Domain Object.

## 5. Domain Objects and activation records

### 5.1 Domain Object reads

The resolver registry is built per request with `ResolverRegistry::alpha_default()`. The Subject's formal Domain Object list is derived only from its activation rows whose state is `active`; cognition is not used to infer Domain Objects.

List resolves each active reference live against the OwnerScope. A resolver-level unavailable condition is returned as an explicit unavailable object. An unregistered authority or resolver DB-channel failure degrades the list's `integrity` to `partial` with an unresolvable placeholder; successful resolution, including explicit unavailable states, can still be `complete`. Detail uses the same resolver path and scope.

`DomainObjectRef` has `authority,object_type,object_id`; invalid reference shape maps to validation error. Subject mismatch/missing is 404 `subject_not_found`; unknown authority maps to 404 `unknown_domain_object_authority` for detail.

### 5.2 Activation DTO and persistence

Request `ActivateDomainObjectRequest` requires three strings: `authority,object_type,object_id`; each is trimmed and validated. Response `ActivationView` returns `ref,state,created_at,updated_at`. Snapshot returns `subject_id,records[],integrity="complete"`.

Activate/deactivate both re-authorize GoalChat and verify Subject membership. They use an upsert keyed by tenant + GoalChat + Subject + reference identity:
- activate sets state `active`;
- deactivate sets state `inactive`;
- both are idempotent;
- deactivate does **not** delete the row; it preserves the explicit inactive history.
The resolver is not called during activation, so a reference can be bound even while its authority source is unavailable.

Snapshot returns active and inactive records, newest updated first. Formal Domain Object list returns active only.

**Important boundary:** these activation records are Goal-chat formal Domain Object bindings. They are not the HCI-01 Context Reference timeline entries governed by U-6. Their deactivate operation is not evidence of a Context Reference removal API and does not alter the U-6 decision that Context References persist once created.

## 6. Working cognition and refresh

### 6.1 Cognition read

`GET .../cognition?include=full` treats only exact `include=full` as full mode; default mode removes each object's `detail`. The returned view has fixed authority `non_authoritative_working_cognition`, server-side version/timestamp, source, summary, objects, notes and optional refresh_id. Legacy bare `{objects,notes}` values are tolerated and decorated as non-authoritative. Missing/unusable digest returns null cognition, not an invented object.

### 6.2 Refresh request and tracking

Refresh request has no JSON body. It requires active GoalChat and a Subject in that GoalChat. It inserts a `cognition_refresh` row with creator principal and returns 202 Accepted; it does not claim refresh completion. A partial unique constraint enforces at most one active refresh per Subject; violation maps to 409 `refresh_already_in_progress`.

`RefreshView` fields: `id,goal_chat_id,subject_id,status,digest_version_before,digest_version_after,compared_objects,result,failure_code,created_at,updated_at,finished_at`.

List returns at most `REFRESH_LIST_CAP` rows (source constant; this report does not infer a pagination cursor). Detail is scoped to GoalChat + Subject + Refresh ID and missing row is 404 `cognition_refresh_not_found`.

### 6.3 Worker / concurrency semantics

The same service module contains worker claim, heartbeat, run and failure paths. Claim uses transaction/row locks and `FOR UPDATE SKIP LOCKED`; GoalChat terminal status prevents new refresh work. Refresh write-back uses a cognition digest version compare-and-swap. If chat-finalize advanced the digest after the refresh captured its expected version, refresh receives `digest_superseded` and must not overwrite newer cognition. The worker lease/fencing lifecycle is deeper than the three REST endpoints and remains only partially extracted here.

## 7. Execution and collaboration mode

### 7.1 Read DTOs

Execution detail exposes `id,status,attempt_count,created_at,updated_at,collaboration_mode,failure_code,failure_detail,deadline_at`. Query is tenant + GoalChat + Execution scoped after `load_goal_chat`; missing/cross-scope row returns 404 `goal_chat_execution_not_found`.

Assignment view exposes `id,seq_no,member_key,display_name,status,summary,failure_code`. It deliberately excludes instruction, result_payload and plan text. Summary is null while in flight; terminal completed/failed/skipped summary is sliced to 240 Unicode characters with ellipsis if truncated. Assignments ordered by `seq_no`.

### 7.2 Execution cancellation

Cancellation constructs an audit actor from authenticated principal/identity/auth_mode. It checks GoalChat access, then begins transaction and locks GoalChat first. Only queued/running Execution can transition to cancelled; lease token hash/owner/expiry are cleared. Pending/running assignments are cancelled and finished in the same transaction. It writes `goal_chat_execution_cancelled` audit under Project or Product owner scope and commits. Inactive GoalChat returns 409 `goal_chat_not_active`; terminal/missing Execution returns 409 `goal_chat_execution_not_active`.

### 7.3 Collaboration mode

PATCH body is JSON with string `mode`; only `single_lead|member_team` accepted. Invalid/missing mode returns 400 `invalid_collaboration_mode`. Service updates active GoalChat only; terminal aggregate returns 409 `goal_chat_not_active`. It affects the next Execution; in-flight work keeps the mode captured at claim time. Handler then returns refreshed `{goal_chat}`.

## 8. Lifecycle and Handoff

### 8.1 Complete / Cancel

Both are explicit user commands and only Active → Completed or Active → Cancelled is allowed; terminal states do not reopen. The service locks GoalChat, terminalizes queued/running Executions (including clearing leases/fencing late workers), updates GoalChat status/finished_at/revision/timestamp in one transaction, and commits. Concurrent terminal transition loser gets 409 `goal_chat_not_active`.

Completed and Cancelled are not interchangeable: Cancelled retains history and retained Outputs but is not eligible for Handoff.

### 8.2 Sender-side Handoff

Request `CreateHandoffRequest`:
- required `handoff_id` UUID and `contract_version`;
- optional `selected_output_ids[]`, `selected_goal_ids[]` (default empty).
- accepted version is exactly `goal-chat-handoff-v1`; at least one selected item is required.

Only Completed GoalChat can create Handoff; otherwise 409 `goal_chat_handoff_requires_completed`. Selected Outputs must already be retained; selected Goals must belong to the GoalChat. Duplicate IDs are de-duplicated preserving order. Snapshot includes selected output content/maturity/provenance and selected Goal fields; canonical JSON SHA-256 fingerprint plus UNIQUE(tenant_id,handoff_id) arbitrates concurrent retries. Same binding and fingerprint returns original row; changed payload/binding returns 409 `goal_chat_conflict`.

Handoff state begins `prepared`. `mark-submitted` conditionally changes prepared → submitted; repeating it is idempotent. This state records only sender-side submit action. It does not prove receiver Receipt exists, acceptance succeeded, ownership transferred, or CUT was accepted. List is scoped to GoalChat, newest first.

## 9. Retained Output discovery

Route requires nonblank `q`; absent/blank is 400 `invalid_goal_chat_request`. Optional integer `limit` defaults to 10 and clamps to 1..50. Search is escaped ILIKE contains matching over Output title/content. Candidate set is filtered in SQL **before** matching:
- same tenant;
- `retained_at IS NOT NULL`;
- caller's Project visibility predicate, or active-human Product membership (`owner|member`) on normal Product.

Returns minimal `DiscoveryItem`: `output_id,goal_chat_id,source_subject_id,subject_title,title,summary,maturity,matched_on`; summary is first 160 characters. Full Output detail must be separately fetched and re-authorized. An inaccessible Output is not returned as a candidate, and a discovery result/reference is not an authorization token.

## 10. Error mapping and cross-cutting authorization

The shared GoalChat error mapper established in Phase 2K applies: Validation 400, Forbidden 403, NotFound 404, Conflict 409, internal/DB 500; public JSON envelope is `{message}`, not a structured `{code,message}` object.

Source-observed tokens in this slice include:
- 400: `output_title_required`, `output_content_required`, `invalid_output_maturity`, `output_source_subject_not_found`, `output_source_message_not_found`, `output_source_message_not_visible`, `invalid_domain_object_ref`, `invalid_collaboration_mode`, `unsupported_handoff_contract`, `handoff_selection_empty`, `handoff_output_not_retained`, `handoff_goal_not_found`, `invalid_goal_chat_request`.
- 403: `goal_chat_requires_active_human_principal` (discovery); additional service-level scope errors may be normalized by shared authorization.
- 404: `goal_chat_not_found`, `owner_scope_not_found`, `subject_not_found`, `output_not_found`, `goal_not_found`, `unknown_domain_object_authority`, `cognition_refresh_not_found`, `goal_chat_execution_not_found`, `handoff_not_found`.
- 409: `goal_chat_not_active`, `refresh_already_in_progress`, `digest_superseded` (worker CAS), `goal_chat_execution_not_active`, `goal_chat_handoff_requires_completed`, `goal_chat_conflict`.

All Goal-chat routes use the same `AuthedPrincipal` extraction and shared OwnerScope service checks unless explicitly noted. Discovery applies a dedicated active-human gate and performs authorization filtering inside its query. The read-route active-human discrepancy recorded in Phase 2K remains unresolved against the accepted HTTP design baseline.

## 11. U-6 and protocol/contract boundary

The Domain Object activation `deactivate` endpoint changes the activation row to explicit inactive and preserves its history. This is a distinct resource and lifecycle from the HCI-01 Context Reference timeline. It does not authorize removal, revocation, or implicit cleanup of Context References. U-6 remains unchanged.

This report records provider implementation only. It does not amend central `IVP-AI-PM-HTTP-001.md`, does not promote `IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md`, and does not claim the legacy S1/S3/S4/S5 surfaces satisfy the accepted V0.4 Discussion contract.

## 12. Remaining work

1. Complete line-level per-route response/error/auth/transaction matrices and compare each route to the accepted HCI-01 contract.
2. Inspect worker refresh lifecycle and Execution worker/fencing paths end-to-end, including all audit/side-effect boundaries.
3. Reconcile Goals/Outputs/Workspace/Domain Objects/Cognition/Handoff/Discovery with central IVP inventory and identify what is legacy, still supported, or candidate retirement.
4. Continue route-by-route extraction across the other 53 provider REST modules.
5. Reconcile MCP independently against `IVP-AI-PM-MCP-001`; do not mix MCP tools into REST route inventory.
6. Runtime API, PostgreSQL transaction/concurrency, CI and deployment remain unverified.

## 13. Change and verification record

- New documentation artifact only in `Idevance/dev-ai-om`.
- No Backend source/schema/migration/database changes.
- No frontend changes.
- No central protocol edits.
- No tests, DB queries, runtime route probes, OpenAPI, CI or deployment executed.
- Provider source remains pinned at `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- Central IVP remains current blob `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`.

**Conclusion:** Phase 2L adds a source-pinned extraction for the remaining Goal-chat REST families. It is partial implementation inventory, not an implementation change, protocol approval, V0.4 conformance result, or DEV-TASK-176 completion.
