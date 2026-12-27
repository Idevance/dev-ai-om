# DEV-TASK-176 — HCI-01 Goal-chat API 路由级提取（Phase 2A）

- 日期：2026-12-27
- 状态：**PARTIAL — GOAL-CHAT HANDLER / DTO / AUTH / ERROR / STATE EXTRACTION**
- Provider repository: `Idevance/ai-pm`
- Protocol: `IVP-AI-PM-HTTP-001`
- Source HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- `apps/pm-api/src/pm_goal_chat.rs` blob: `7c58d8caa647868274a1624c0dc352f38dbc77f5`
- `apps/pm-api/src/routes.rs` blob: (same pinned tree; see source commit)
- `apps/pm-api/src/support.rs` blob: `c37434648639940d4521f07d698525a155bbd835`
- `crates/pm-application/src/goal_chat/mod.rs` blob: `6ae242b71e0ddd7b4b956d977de44cf728f15e28`
- `crates/pm-application/src/goal_chat/workspace.rs` blob: `4074e95bd4992f1eedb49cf0c24c99db35031ce8`
- `crates/pm-application/src/goal_chat/lifecycle.rs` blob: `90e3b6941925f845929673e1e0f50f630d369e16`
- `crates/pm-application/src/goal_chat/ops.rs` blob: `fe40a540efca4544bab71e6df904c426122c5ac5`

## 1. Authentication and error envelope — existing implementation

1. `routes.rs` builds the authenticated router with middleware order (outermost first): `require_bearer` → `resolve_principal` → `require_active` → routes. The default JWKS path is fail-closed; the `off` mode injects a fixed active dev human principal rather than removing handler identity.
2. Every Goal-chat handler extracts `Extension<AuthedPrincipal>`; `acting()` passes only server-derived `tenant_id`, `principal_id`, and `auth_mode` into the application service. No caller identity is accepted from the Goal-chat request body.
3. `load_goal_chat()` loads by tenant + GoalChat ID and rechecks the owning scope. Missing, cross-tenant and inaccessible owning scope collapse to `goal_chat_not_found` (404); non-active human or forbidden channel gates return 403.
4. Project OwnerScope: active human + the current Project membership rule selected from server auth mode. Product OwnerScope: interactive human only + active Product member (owner/member) + normal Product lifecycle. Team membership is not an alternate Product grant.
5. `GoalChatError` maps `NotFound`→404, `Conflict`→409, `Validation`→400, `Forbidden`→403, DB→500. `ApiError` emits `{ "message": "<machine code>" }`. This is the actual current implementation mapping, not the accepted V0.4 candidate's future route-specific error vocabulary.

## 2. Existing HCI-01-related route details

The following details describe the source at the pinned commit only. They must not be copied into the V0.4 contract as if they were V0.4-conformant.

| Method / route | Request and response shape in current code | Status / guards / behavior |
|---|---|---|
| POST `/v1/pm/goal-chats` | `CreateGoalChatRequest { owner_scope: {kind,id}, collaboration_mode?: string }`; response `{goal_chat}` | 201; validates active-human + OwnerScope; accepts only `single_lead` or `member_team`; one transaction creates GoalChat, MainConversation and Root Subject |
| GET `/v1/pm/goal-chats` | Query `owner_scope_kind`, `owner_scope_id`; response `{items}` | 200; missing/invalid scope 400; inaccessible scope 404; fixed cap 200, ordered updated_at DESC then id DESC |
| GET `/v1/pm/goal-chats/{goal_chat_id}` | Response `{goal_chat}` | 200; tenant-scoped load + OwnerScope reauthorization |
| GET `/v1/pm/goal-chats/{goal_chat_id}/subjects` | Response `{items: SubjectView[]}`; SubjectView currently includes `parent_subject_id`, `fork_message_id`, title, description, status, created_at | 200; full flat list ordered created_at/id; not V0.4 Subject tree response |
| POST `/v1/pm/goal-chats/{goal_chat_id}/subjects` | `ForkSubjectRequest { parent_subject_id, fork_message_id, title?, description? }`; response `{subject}` | 201; requires GoalChat active; validates parent and fork message are in same GoalChat and fork message visible in parent lineage; creates a fork anchored to a message; does not conform to V0.4 derived-from-only creation |
| POST `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select` | No body; response `{goal_chat}` | 200; GoalChat active; target Subject must exist in same GoalChat and be active; updates `current_subject_id` + revision; V0.4 retires this operation |
| GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/messages` | Query `after_sequence?: i64`, `limit?: i64`; response `{items,next_cursor}` | 200; invalid integer 400; service page default 200 / max 500; cursor is sequence position, not authorization; legacy read replaced by V0.4 Discussion timeline |
| POST `/v1/pm/goal-chats/{goal_chat_id}/messages` | `AppendMessageRequest { subject_id, client_submission_id, content, metadata?, attachments? }`; metadata defaults object, attachments defaults array; response `{message,execution}` | 201 new / 200 replay; GoalChat active; supplied Subject must equal current Subject; client_submission_id + payload fingerprint idempotency; same key different payload/actor/subject conflicts; non-replay blocked if same Subject has queued/running Execution; message + queued Execution inserted atomically |
| GET/POST `/v1/pm/goal-chats/{goal_chat_id}/goals` | GET `{items}`; POST `UpsertGoalRequest {title?,description?,background?,expected_outcome?}` → `{goal}` | GET 200; POST 201; writes require GoalChat active |
| PUT `/v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}` | `UpsertGoalRequest` → `{goal}` | 200; GoalChat active; update increments revision and resets status to pending |
| POST `/v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}/confirm` | No body → `{goal}` | 200; GoalChat active; confirms Goal |
| POST `/v1/pm/goal-chats/{goal_chat_id}/outputs` | `CreateOutputRequest {source_subject_id,source_message_ids?,title,content,maturity?}` → `{output}` | 201; GoalChat active; validates provenance/source lineage in application service |
| GET/PUT `/v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}` | GET → `{output}`; PUT `UpdateOutputRequest {title,content,maturity?}` → `{output}` | 200; update requires GoalChat active; command cannot alter provenance |
| POST `/v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}/retain` | No body → `{output}` | 200; retain is disallowed for cancelled GoalChat |
| GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/workspace` | Response `{outputs,cognition,goals}` | 200; workspace aggregate read |
| GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects` and `/.../{authority}/{object_type}/{object_id}` | Responses `{objects,integrity}` and `{object}` | 200; resolver registry; current Subject-scoped domain context |
| POST `/.../domain-objects/activate`, POST `/.../domain-objects/deactivate`; GET `/.../activations` | Body `ActivateDomainObjectRequest`; response `{activation}`; list response `{activation_snapshot}` | 200; activation/deactivation are idempotent; inactive rows retained as history |
| GET `/.../cognition` | Query `include=full` optional; response `{cognition}` | 200; summary by default, full content only for exact value `full` |
| POST `/.../cognition/refresh`; GET `/.../cognition/refresh`; GET `/.../cognition/refresh/{refresh_id}` | POST → `{refresh}`; list → `{items}`; detail → `{refresh}` | POST 202 (async request accepted); reads 200; refresh list is capped |
| GET `/.../executions/{execution_id}`; GET `/.../executions/{execution_id}/assignments` | `{execution}`; `{items}` | 200; assignments expose a safety subset; running summary is null |
| POST `/.../executions/{execution_id}/cancel` | `{execution}` | 200; only queued/running Execution; GoalChat must be active; terminal/invalid state 409; cancellation updates nonterminal assignments and records audit |
| PATCH `/.../collaboration-mode` | JSON object with string `mode`; returns `{goal_chat}` | 200; invalid/missing mode 400; GoalChat active; affects next Execution |
| POST `/.../complete`, POST `/.../cancel` | No body → `{goal_chat}` | 200; only active GoalChat; repeat/terminal transition 409 |
| POST/GET `/.../handoffs`; POST `/.../handoffs/{handoff_id}/mark-submitted` | POST `CreateHandoffRequest {handoff_id,selected_output_ids?,selected_goal_ids?,contract_version}`; GET `{items}`; POST `{handoff}` | create 201; reads/mark 200; create requires completed GoalChat; same handoff id and identical binding/fingerprint replays, changed payload conflicts |
| GET `/v1/pm/goal-chat-outputs/discover` | Query `q` required, `limit?` default 10, clamped 1..50; response `{items}` | 200; empty query 400; returns minimal retained Output metadata; detail read reauthorizes |

## 3. Idempotency and concurrency facts from current implementation

- GoalChat create: no idempotency key.
- Subject fork: no client request idempotency key in the current DTO.
- Message append: `client_submission_id` is scoped by tenant + MainConversation; fingerprint is server-calculated. Same binding/fingerprint replays without allocating sequence; mismatch returns conflict. The application locks GoalChat then MainConversation, rechecks status/current Subject, then serializes same-Subject queued/running Execution.
- Domain-object activate/deactivate: documented in handler comments as idempotent; inactive activation rows remain as history.
- Handoff create: same tenant + handoff_id + identical fingerprint/binding replays; changed payload/binding conflicts.
- Current Goal-chat Subject message paging is sequence-based, default 200/max 500; it is not the V0.4 Discussion keyset cursor contract.

## 4. Material V0.4 deltas confirmed by source comparison

1. **Discussion resources do not exist in this router/application surface** at this source HEAD: no GoalDiscussion/SubjectDiscussion list/detail, unified timeline, or context-reference REST route.
2. **Current message append is semantically legacy**: GoalChat path + body Subject ID + current_subject guard + MainConversation sequence; V0.4 requires Discussion path binding, no body-controlled Subject ownership, unified Discussion timeline sequence, and Discussion-scoped idempotency.
3. **Current Subject creation is fork semantics**: mandatory parent + fork message anchor and visible-lineage check; V0.4 requires optional derived_from_subject_id only, no message anchor, no inherited messages and no implicit references.
4. **Current select route and current_subject_id are active implementation behavior**; V0.4 contract retires select and removes the aggregate current_subject_id model. Current source cannot be called conformant on route-path equality alone.
5. **No current REST routes** for current-direction/final-conclusion pointers, explicit user naming, abolish preview or abolish command.
6. Existing OwnerScope middleware/service authorization and error envelope are real implementation facts. The V0.4 route-specific machine-code contract must be implemented/tested; it is not already satisfied just because the generic 400/403/404/409 mapping exists.

## 5. Evidence and incomplete work

Source line anchors (all at source HEAD above):
- `apps/pm-api/src/pm_goal_chat.rs`: handler definitions lines 29–620; route registration lines 628–745.
- `crates/pm-application/src/goal_chat/mod.rs`: GoalChatError/OwnerScope lines 50–110; auth lines 221–334; create/list/fork/select lines 336–638; message request/append lines 786–1080.
- `crates/pm-application/src/goal_chat/workspace.rs`: Goal and Output request/service behavior.
- `crates/pm-application/src/goal_chat/lifecycle.rs`: complete/cancel/handoff state and idempotency.
- `crates/pm-application/src/goal_chat/ops.rs`: Execution detail/assignment/cancel and collaboration-mode state.
- `apps/pm-api/src/support.rs`: error mapping lines 14–44 and 135–147.
- `apps/pm-api/src/routes.rs`: auth middleware assembly and Goal-chat router merge.

Not yet extracted/verified in this phase:
- Exact field-level serialized response DTOs for every existing route and all error variants reachable per handler.
- Every SQL table read/write and complete state guard matrix for all Goal-chat supporting endpoints.
- Route-level contract for every other mounted API module across the entire provider.
- Full line-by-line reconciliation against central IVP §§2/7/8 and consumer-side generated client.
- Runtime route probing, OpenAPI output, tests, PostgreSQL or CI.

No source code, schema, migration, database, central protocol, PR, deployment or release was changed. This is source inspection only.
