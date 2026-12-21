# DEV-TASK-115 — S0 API / DTO 契约候选 V0.1

- 日期：2026-12-21
- 适用：Goal-chat 1.0 Alpha / DEV-TASK-115
- 上位设计：HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2
- 源码基线：`Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c`
- 状态：**API/DTO TECHNICAL REFERENCE — NOT A REQUIRED IMPLEMENTATION BLUEPRINT**
- Owner 已明确将技术实现交由开发团队。本文记录讨论时的 route/DTO 候选，不要求开发团队照抄路由或 DTO；只需满足开发交付要求与验收标准中的用户可观察行为和产品语义。独立 exact-HEAD review 移至实现完成后。
- 原则：沿用现有 `/v1/pm/*` Axum handler 与 `AuthedPrincipal`；本仓没有可复用的统一 `ApiError` 类型，各模块自行映射常见 `{message}` 错误体；Goal-chat 在模块内实现本契约，不新增通用 API abstraction。

## 1. Existing API conventions confirmed

- Route modules expose `router() -> Router<AppState>` and are composed by the existing pm-api router.
- Authenticated handlers receive `Extension<AuthedPrincipal>`; actor/principal/tenant/auth_mode come from this server-resolved value, never from request DTO.
- Existing modules commonly use the `{ "message": "..." }` response shape, but there is no shared `ApiError` type; Goal-chat will implement its stable mapping locally:
  - 400 BadRequest
  - 404 NotFound
  - 409 Conflict
  - 403 Forbidden only where explicitly appropriate
  - 500 Internal error; DB detail remains in logs.
- Existing Project visibility helper separates `interactive/off` TrustedHuman from other ExplicitGrant channels. Product Goal-chat must use explicit Product Member + normal lifecycle; it must not inherit Team-wide visibility.
- Repository search found no existing utoipa/OpenAPI contract generation. This Task will use this document + Rust request/response DTOs + route integration tests as the contract. Do not introduce OpenAPI tooling solely for Goal-chat Alpha.

## 2. Route candidate

All routes are under `/v1/pm`. Resource IDs are UUIDs. Every handler revalidates current request-time principal and exact OwnerScope; IDs never act as bearer authorization.

| Method | Path | Purpose |
|---|---|---|
| POST | `/goal-chats` | Create Goal-chat + MainConversation + Root Subject atomically |
| GET | `/goal-chats?owner_scope_kind=&owner_scope_id=` | List within one exact Project/Product OwnerScope |
| GET | `/goal-chats/{goal_chat_id}` | Goal-chat detail |
| POST | `/goal-chats/{goal_chat_id}/complete` | User marks Goal-chat Completed; Worker work is terminalized in the same lifecycle transaction |
| POST | `/goal-chats/{goal_chat_id}/cancel` | User marks Goal-chat Cancelled |
| GET | `/goal-chats/{goal_chat_id}/goals` | List Goals |
| POST | `/goal-chats/{goal_chat_id}/goals` | Create Pending Goal |
| PUT | `/goal-chats/{goal_chat_id}/goals/{goal_id}` | Replace editable Goal fields; status becomes Pending |
| POST | `/goal-chats/{goal_chat_id}/goals/{goal_id}/confirm` | Explicit user confirmation |
| GET | `/goal-chats/{goal_chat_id}/subjects` | List same-Goal-chat Subjects |
| POST | `/goal-chats/{goal_chat_id}/subjects` | Fork a Subject from a parent Subject and visible fork Message |
| POST | `/goal-chats/{goal_chat_id}/subjects/{subject_id}/select` | Select current active Subject |
| GET | `/goal-chats/{goal_chat_id}/subjects/{subject_id}/messages?after_sequence=&limit=` | Read the server-resolved visible history for the specified Subject lineage |
| POST | `/goal-chats/{goal_chat_id}/messages` | Append user Message + queued Execution atomically |
| GET | `/goal-chats/{goal_chat_id}/executions/{execution_id}` | Read Execution status |
| POST | `/goal-chats/{goal_chat_id}/outputs` | Create an Output with immutable provenance |
| PUT | `/goal-chats/{goal_chat_id}/outputs/{output_id}` | Edit Output content only; provenance fields are not accepted |
| POST | `/goal-chats/{goal_chat_id}/outputs/{output_id}/retain` | Explicitly retain Output |
| GET | `/goal-chat-outputs/discover?q=&limit=` | Search retained Outputs (`retained_at IS NOT NULL`) after Subject/Public Output visibility and OwnerScope authorization filtering |
| GET | `/goal-chats/{goal_chat_id}/outputs/{output_id}` | Read Output detail with fresh OwnerScope authorization |
| POST | `/goal-chats/{goal_chat_id}/handoffs` | Create immutable sender-side Handoff snapshot; Goal-chat must be Completed |
| POST | `/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/mark-submitted` | Record caller-confirmed submission action; does not assert receiver Receipt |

No separate endpoints for generic workflow, job management, Candidate Intake receipt, receiver acceptance, or receipt lookup are included.

## 3. Request DTOs

### 3.1 Create Goal-chat

```json
{
  "owner_scope": {
    "kind": "project",
    "id": "uuid"
  }
}
```

`owner_scope.kind` is exactly `project` or `product`; the body carries one tagged object, not two nullable IDs. Server resolves tenant and validates scope. No actor, tenant_id, status, current_subject_id, or conversation_id is accepted from the client.

### 3.2 Goal

Create:

```json
{
  "title": "string or null",
  "description": "string or null",
  "background": "string or null",
  "expected_outcome": "string or null"
}
```

Replace uses the same full representation. Status is server-managed: create/update yields `pending`; only the explicit confirm endpoint can set `confirmed`. A PUT does not accept status or revision as authority.

### 3.3 Fork Subject

```json
{
  "parent_subject_id": "uuid",
  "fork_message_id": "uuid",
  "title": "string or null",
  "description": "string or null"
}
```

Server verifies same Goal-chat and that fork_message_id is visible in the parent Subject lineage. Client cannot provide Goal-chat ID, tenant ID, status, or timestamps.

### 3.4 Append Message

```json
{
  "subject_id": "uuid",
  "client_submission_id": "uuid",
  "content": "string",
  "metadata": {},
  "attachments": []
}
```

- Server supplies tenant_id, goal_chat_id, conversation_id, actor_principal_id, `message_kind=user`, `speaker=user`, sequence, fingerprint and timestamps.
- `metadata` is a JSON object; `attachments` is an ordered list of validated immutable attachment references. No arbitrary URL/path is accepted.
- The request subject_id must equal GoalChat.current_subject_id and that Subject must be active in the same Goal-chat. A client cannot append to a non-current Subject by supplying its ID.
- `client_submission_id` must be reused byte-for-byte for retries of the same logical submission.
- A matching replay returns the original Message and Execution without allocating another sequence; a binding/fingerprint mismatch returns 409.
- If the Subject already has a `queued` or `running` Execution, reject a new non-replay submission with 409 `goal_chat_conflict`; do not persist a Message, allocate a sequence, or create an Execution. A matching idempotent replay is resolved before this active-execution check and returns its original result.
- New acceptance returns 201; idempotent replay returns 200.

### 3.5 Output create/edit/retain

Create body contains `source_subject_id`, ordered `source_message_ids`, `title`, `content`, and `maturity` (`draft | confirmed`). Server validates every source Message belongs to the Goal-chat and is visible in the source Subject lineage. Retention is a separate explicit POST action setting `retained_at`. Maturity is independent metadata and does not gate discovery; a retained Draft Output is eligible wherever the applicable Subject/Public Output visibility and OwnerScope rules permit it.

PUT body contains only `title`, `content`, and `maturity`; it cannot contain `source_subject_id`, `source_message_ids`, `tenant_id`, `goal_chat_id`, `retained_at`, or revision authority. Revision is server-managed.

### 3.6 Handoff

Create body contains a stable `handoff_id` UUID generated by the Goal-chat client before the first request, selected Goal/Output/Message references, and requested handoff contract version. The server persists that ID with the immutable package snapshot. A retry with the same tenant + handoff_id + identical bindings/fingerprint returns the original Handoff; any changed binding or payload returns 409. The Goal-chat must already be Completed. `mark-submitted` is an explicit sender-side state update only; it does not mean a Candidate Intake Receipt exists or was accepted. Repeating mark-submitted returns the existing submitted state. Candidate Intake receiver and Receipt APIs are excluded.

## 4. Response DTOs

All DTOs use snake_case JSON field names and UUID strings.

Enum values are fixed to the HCI-01 Alpha baseline:
- Goal-chat status: `active | completed | cancelled`.
- Goal status: `pending | confirmed`.
- Subject status: `active | inactive`.
- Message speaker/kind pairs: `user/user` or `assistant/team_reply` only. Lifecycle/audit events are not chat Messages.
- Execution status: `queued | running | completed | failed | cancelled`.
- Output maturity: `draft | confirmed`.
- Handoff sender state: `prepared | submitted`; submitted does not mean a receiver Receipt exists.

- GoalChat: `id, owner_scope{kind,id}, status, current_subject_id, revision, created_at, updated_at`.
- Goal: `id, title, description, background, expected_outcome, status, revision, created_at, updated_at`.
- Subject: `id, parent_subject_id, fork_message_id, title, description, status, created_at`.
- Message: `id, sequence, subject_id, speaker, message_kind, content, metadata, attachments, actor_principal_id, created_at`.
- Message submit response: `{ message, execution }`; Execution contains `id, status, attempt_count, created_at, updated_at` only. Never expose lease token/hash or internal worker credential.
- Execution detail: `id, source_message_id, status, attempt_count, failure_code, created_at, updated_at, finished_at`. No lease token/hash or provider secrets.
- Output: `id, source_subject_id, title, content, maturity, retained_at, revision, sources[], created_at, updated_at`.
- Handoff: `handoff_id, goal_chat_id, state, contract_version, fingerprint, created_at, submitted_at`. Do not expose full internal credential or unrelated tenant records.

### 4.1 Subject-scoped Message read semantics

`GET /goal-chats/{goal_chat_id}/subjects/{subject_id}/messages?after_sequence=&limit=` returns the visible history V(Subject), never the raw MainConversation. The server resolves the complete Parent Subject lineage recursively. For a root Subject, V(S) is its own messages. For a child Subject, V(S) is its own messages plus V(parent) truncated at and including the child's fork Message sequence; this cutoff is recursively applied at every ancestor edge.

The server applies `after_sequence` and `limit` to this resolved visible set, ordered by ascending MainConversation sequence. It must not paginate raw MainConversation rows and then filter. A cursor is a sequence position only, not an authorization token. The same authoritative visibility resolver must be reused by UI reads, model-context construction, execution recovery, summaries and tool context. `subject_id` must belong to the requested Goal-chat; inaccessible/foreign Subjects use the existing non-disclosure response.

List endpoints return `{items: [...], next_cursor: ...}` where pagination is applicable.

## 5. Error mapping

- 404 `{"message":"goal_chat_not_found"}`: missing, cross-tenant, inaccessible OwnerScope, Product non-normal, missing Product Member, or hidden child resource. Keep indistinguishable.
- 400 `{"message":"invalid_goal_chat_request"}`: malformed DTO, invalid enum, invalid UUID representation, invalid attachment shape.
- 409 `{"message":"goal_chat_conflict"}`: idempotency key reused with different actor/subject/payload, Subject already has a queued/running Execution, duplicate/invalid state transition, current Subject no longer selectable, or immutable snapshot conflict.
- 403 only for an explicitly rejected request channel before a resource-specific disclosure decision; do not use it to reveal a hidden resource.
- 500 `{"message":"internal error"}`: database/provider orchestration internal error; details only in structured logs.

## 6. Authorization and handler rules

1. Authenticate and resolve `AuthedPrincipal`; require active human for Goal-chat user operations.
2. Derive tenant/principal/auth_mode only from server context.
3. Project OwnerScope:
   - interactive/off: active human member of the Project's current owning Team;
   - all other channels: explicit Project Member grant; no Team-wide inheritance.
4. Product OwnerScope:
   - active human + Product Member row with role owner/member + Product status normal;
   - Team membership alone is insufficient;
   - non-human/machine/delegated channels default deny.
5. Every list/detail/write/discovery/handoff endpoint rechecks exact OwnerScope at request time. No authorization locks or strict ordering against concurrent permission changes are required by Owner decision.
6. For missing, tenant-mismatched, lifecycle-inaccessible, or unauthorized resources, return the same 404/non-disclosure shape.
7. Discovery applies tenant + applicable Subject/Public Output visibility + exact OwnerScope authorization + `retained_at IS NOT NULL` in the query before returning metadata. Maturity (`draft | confirmed`) is metadata only and never an eligibility gate. Detail retrieval checks again.
8. Subject-scoped Message reads resolve recursive fork lineage on the server; pagination occurs after visibility resolution. Raw MainConversation history is never returned to a Subject-scoped caller.
9. Worker routes are not exposed as public REST endpoints. Worker lifecycle transitions are internal application operations with claim/lease fencing.

## 7. Implementation verification (S1/S2)

- Existing `ApiError` envelope and status mapping support this contract without a new error framework.
- Existing API has no generated OpenAPI contract; do not add OpenAPI tooling solely for Alpha.
- Implement route/DTO behavior against the frozen semantics above; use existing Axum/serde conventions and keep abstractions local to the Goal-chat module.
- Verify Product/Project OwnerScope request-time authorization, DTO validation, Subject-lineage pagination and route-level non-disclosure through implementation tests.
- These are implementation/test tasks, not S0 design-freeze prerequisites.
