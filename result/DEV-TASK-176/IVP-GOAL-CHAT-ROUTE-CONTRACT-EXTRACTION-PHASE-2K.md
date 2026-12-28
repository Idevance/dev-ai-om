# DEV-TASK-176 — HCI-01 Goal-chat route-level extraction, Phase 2K

- Status: **PARTIAL — SOURCE-PINNED EXTRACTION; CONTRACT RECONCILIATION OPEN**
- Provider repository: `Idevance/ai-pm`
- Provider ref: `master` / `feat/dev-task-176-hci01-v04-backend`
- Pinned provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Source tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Route handler file blob: `7c58d8caa647868274a1624c0dc352f38dbc77f5`
- Application Goal-chat module blob: `6ae242b71e0ddd7b4b956d977de44cf728f15e28`
- Shared API error/auth support blob: `c37434648639940d4521f07d698525a155bbd835`
- Auth middleware blob: `e5fa593f75307236aa72e7f314e931fa5f9bbb62`
- Accepted HCI-01 Backend HTTP design baseline blob: `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf`
- Central IVP at Phase 2J baseline: blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`; at Phase 2K delivery/current `main`: blob `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`.
- Related proposal: `result/DEV-TASK-174/IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md`, status **PROPOSAL / DRAFT**, not approved.

## 1. Scope and evidence rules

This phase deepens the existing Goal-chat REST extraction for the legacy S1 routes: GoalChat create/list/detail, Subject list/fork/select, Subject message history, and user-message append. It also records the shared Goal-chat authorization and error mapping on which those routes depend.

All claims below are derived from source files fetched at the pinned provider HEAD. This is a source inspection report, not runtime evidence. No Backend source, migration, schema, database, frontend, central protocol, or deployment artifact was changed. No tests, database queries, runtime route probes, OpenAPI generation, CI, or deployment were run.

The accepted HTTP design baseline is used as a design comparator only. The provider implementation is not presumed conformant merely because a handler exists. The separate delta proposal remains unapproved and is not an implementation authority.

## 2. Existing S1 route registration

Source: `apps/pm-api/src/pm_goal_chat.rs` (blob above; `router()`).

| Method | Path | Handler | Current implementation result |
|---|---|---|---|
| POST | `/v1/pm/goal-chats` | `create_goal_chat` | 201 `{goal_chat}` |
| GET | `/v1/pm/goal-chats` | `list_goal_chats` | 200 `{items}`; requires exact OwnerScope query |
| GET | `/v1/pm/goal-chats/{goal_chat_id}` | `get_goal_chat` | 200 `{goal_chat}` |
| GET | `/v1/pm/goal-chats/{goal_chat_id}/subjects` | `list_subjects` | 200 `{items}` |
| POST | `/v1/pm/goal-chats/{goal_chat_id}/subjects` | `fork_subject` | 201 `{subject}`; legacy fork semantics |
| POST | `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select` | `select_subject` | 200 `{goal_chat}`; mutates current Subject pointer |
| GET | `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/messages` | `list_subject_messages` | 200 `{items,next_cursor}` |
| POST | `/v1/pm/goal-chats/{goal_chat_id}/messages` | `append_message` | 201 new; 200 idempotent replay; `{message,execution}` |

The same router also registers Goal, Output, Workspace, Domain Object, activation, cognition/refresh, Execution, collaboration-mode, lifecycle, handoff and discovery routes. Those are in the provider-wide census and are not fully deep-extracted by this Phase 2K report.

## 3. Shared authentication, tenant and OwnerScope

### 3.1 Identity source

The HTTP handlers extract `Extension<AuthedPrincipal>`; the helper `acting()` copies `tenant_id`, `principal_id` and `auth_mode` from that server-created identity into `ActingPrincipal`. The request DTO does not supply or override these identity fields.

The auth middleware chain is bearer verification → identity/principal resolution → active-principal gate. JWT purpose maps to `interactive`, `api_key`, `service` or `unknown`; unknown purpose is fail-closed. Client credentials have a distinct path. This is platform authentication evidence, not a Goal-chat-specific role grant.

### 3.2 Goal-chat service authorization

`load_goal_chat()` first selects the aggregate by `tenant_id + goal_chat_id`, then calls `ensure_scope_access()` for the aggregate's persisted OwnerScope. Missing aggregate and inaccessible OwnerScope are normalized to `goal_chat_not_found` (404).

`ensure_scope_access()` itself first queries `core.principal` and requires `kind='human' AND is_active`. Then:
- Project OwnerScope uses the existing `authz::require_project_member` predicate derived from auth_mode. A failed membership/executor predicate becomes `owner_scope_not_found` (subsequently normalized to GoalChat 404).
- Product OwnerScope is restricted to `TrustedHuman` / interactive human; it queries a normal Product and a matching active human `core.product_member` row with role `owner|member`. Owning-Team membership alone is not a substitute.

### 3.3 Important discrepancy against the accepted HTTP design baseline

The accepted HTTP design baseline distinguishes read endpoints (OwnerScope access) from user-specific write endpoints (OwnerScope plus active-human gate). In the inspected implementation, `ensure_scope_access()` unconditionally applies the active-human DB gate and is used by `load_goal_chat()` as well as list/create entry points. Consequently, Goal-chat reads are also active-human-only in this implementation. This is a source-observed difference requiring explicit reconciliation; this report does not decide whether the implementation or accepted contract should change.

## 4. Request and response DTO extraction

### 4.1 Create GoalChat

Request DTO `CreateGoalChatRequest`:
- `owner_scope: OwnerScope`, tagged representation `{kind: "project"|"product", id: uuid}`.
- Optional `collaboration_mode`; absent or `single_lead` resolves to `single_lead`; `member_team` is accepted; other values return 400 `invalid_goal_chat_request`.

Response: 201 `{goal_chat: GoalChatView}`. Current GoalChatView contains `id`, `owner_scope`, `status`, `current_subject_id`, `collaboration_mode`, `revision`, `created_at`, `updated_at`.

### 4.2 List GoalChats

Query requires both `owner_scope_kind` and `owner_scope_id`. Kind must be `project` or `product`; ID must parse as UUID. Missing fields map to 400 `owner_scope_kind_required` / `owner_scope_id_required`; invalid kind/UUID maps to 400 `invalid_goal_chat_request`.

Response: 200 `{items: GoalChatView[]}`. Service query is tenant-scoped, exact XOR OwnerScope-scoped, ordered by `updated_at DESC, id DESC`, capped at 200; no cursor or total count.

### 4.3 Subject list / fork / select

Subject list: 200 `{items: SubjectView[]}`, tenant + GoalChat scoped, ordered by `created_at,id`.

Fork request DTO:
- Required `parent_subject_id`, `fork_message_id`.
- Optional `title`, `description`.

Fork response: 201 `{subject: SubjectView}`. The service checks GoalChat active, locks the GoalChat row, checks parent Subject and fork Message belong to the same GoalChat, then invokes the shared lineage resolver to verify the fork Message was visible in the parent Subject at that point. It inserts an active child Subject in the same transaction. It does not copy message content and does not automatically select the new Subject. There is no request idempotency key in this DTO.

Select route has no body; path carries GoalChat and Subject IDs. It requires active GoalChat, locks GoalChat, checks the target Subject is in the same GoalChat and active, then updates `current_subject_id`, increments revision and updates timestamp. Missing Subject maps to 400 `subject_not_found`; inactive Subject maps to 409 `subject_inactive`.

### 4.4 Subject message history

Query parameters `after_sequence` and `limit` are optional signed integers. A non-integer is 400 `invalid_goal_chat_request`. Limit defaults to 200 and is clamped to 1..500 (it is not rejected when outside that range). Service verifies GoalChat access and Subject existence, then applies the recursive fork-lineage visibility resolver before pagination. Results are 200 `{items: MessageView[], next_cursor: integer|null}`; `next_cursor` is the last sequence only when the returned page is full.

MessageView fields: `id`, `sequence`, `subject_id`, `speaker`, `message_kind`, `content`, `metadata`, `attachments`, `actor_principal_id`, `created_at`.

The sequence cursor is a position only, not an authorization credential. The server re-evaluates the visible lineage for every request.

### 4.5 Append user message

Request DTO:
- Required `subject_id`, `client_submission_id`, `content`.
- `metadata` defaults to empty object and must be a JSON object.
- `attachments` defaults to empty array and must be a JSON array; non-empty attachments are rejected in this Alpha slice.

The route path binds GoalChat ID, while Subject ID is still in the request body. The service requires the body Subject to equal the persisted `current_subject_id`.

Response: new acceptance = 201 `{message,execution}`; idempotent replay = 200 with the original message and original execution. ExecutionView exposes only `id,status,attempt_count,created_at,updated_at`; lease token/hash/owner are not returned.

## 5. Idempotency, transaction and state semantics

### 5.1 Append-message idempotency

The service validates content non-empty and at most 100,000 bytes; metadata object; attachments array and currently empty. It calculates a server-side submit fingerprint over tenant, GoalChat, MainConversation, Subject, actor, content, metadata and attachments.

It then opens a transaction and locks in order:
1. GoalChat row (`FOR UPDATE`), rechecking active status and current Subject under lock;
2. MainConversation row (`FOR UPDATE`).

It looks up the user Message by tenant + conversation + `client_submission_id`. A replay succeeds only if actor, Subject, speaker/kind and fingerprint all match. It returns the original Message + Execution without allocating another sequence. Missing associated Execution is treated as integrity conflict. Reuse of the key with different binding/content returns 409 `goal_chat_conflict`.

For a new submission, any queued/running Execution for that Subject causes 409 `goal_chat_conflict`. Otherwise the transaction increments `main_conversation.next_sequence`, inserts the user Message with its fingerprint, inserts the unique queued Execution linked to that Message, then commits. Thus Message + Execution + sequence allocation are atomic.

### 5.2 State guards

- Create GoalChat: OwnerScope must be accessible; new aggregate starts `active`; GoalChat, MainConversation and Root Subject are inserted in one transaction.
- Fork and select: GoalChat must be active; fork and select lock GoalChat before dependent writes.
- Append: GoalChat active and request Subject must still be current after lock; one queued/running Execution per Subject for a non-replay append.
- Reads: GoalChat/Subject existence and OwnerScope are rechecked per request; Subject history is resolved from current lineage, not from cursor authority.
- Terminal GoalChat states reject further writes in the relevant service methods; full lifecycle deep extraction is outside this Phase 2K slice.

## 6. Error/status mapping

GoalChat application errors map through shared `ApiError` to JSON `{message: string}`:
- `NotFound` → 404
- `Conflict` → 409
- `Validation` → 400
- `Forbidden` → 403
- database/internal failure → 500 with public message `internal error` and server-side log detail

For the extracted S1 routes, source-observed message tokens include:
- 400: `owner_scope_kind_required`, `owner_scope_id_required`, `invalid_goal_chat_request`, `content_required`, `content_too_long`, `metadata_must_be_object`, `attachments_must_be_array`, `attachments_not_supported_yet`, `parent_subject_not_found`, `fork_message_not_found`, `fork_message_not_visible`, `subject_not_found`, `subject_not_current`
- 403: `goal_chat_requires_active_human_principal`, `product_goal_chat_requires_interactive_human`
- 404: `goal_chat_not_found`, `owner_scope_not_found`, `subject_not_found` (service-level missing Subject handling differs by operation)
- 409: `goal_chat_not_active`, `subject_inactive`, `goal_chat_conflict`, `goal_chat_integrity_violation`

These are message values in the `{message}` envelope, not a separate structured `code` property. The exact per-handler status/error matrix still needs a complete route-by-route pass and runtime confirmation.

## 7. Accepted HTTP design comparison

| Design baseline topic | Existing provider implementation at pinned HEAD | Classification |
|---|---|---|
| GoalChat create/list/detail | Present; legacy GoalChat/MainConversation/Root Subject aggregate | Existing implementation inventory |
| OwnerScope Project/Product | Present; server identity + tenant + exact scope checks | Existing implementation inventory; auth semantics discrepancy noted above |
| Subject creation | Existing POST Subject = fork; requires `fork_message_id` | Legacy route to be retired under accepted V0.4 design |
| Subject current selection | Existing `/select` mutates `current_subject_id` | Legacy route to be retired under accepted V0.4 design |
| Subject message read | Existing lineage-filtered Subject messages + integer `after_sequence` | Legacy route to be replaced by Discussion timeline |
| Message append | Existing path-level GoalChat + body Subject ID + MainConversation lock/sequence | Legacy route to be replaced by Discussion-bound append |
| Discussion routes | No implementation evidence in inspected Goal-chat router | Not implemented in this pinned source snapshot |
| Context-reference timeline entries | No implementation evidence in inspected Goal-chat router | Not implemented in this pinned source snapshot |
| V0.4 cursor `{v,g,d,s,k}` | Existing integer sequence cursor only | Not implemented in this pinned source snapshot |
| V0.4 strict append DB function / immutable timeline registration | Existing MainConversation sequence increment + Message/Execution transaction | Different legacy mechanism; not V0.4 evidence |

The accepted provider-owned HTTP design baseline is blob `ba3af590...`; it records V0.4 Discussion-bound route shapes and semantics. The delta proposal remains `PROPOSAL / DRAFT`. This report does not promote the proposal or alter the central IVP.

## 8. Open items for subsequent extraction

1. Finish exact per-handler DTO/status/error/auth/transaction mapping for the remaining Goal-chat subroutes: Goal, Output, Workspace, Domain Object, activation/deactivation, cognition/refresh, Execution, collaboration-mode, lifecycle, handoff and discovery.
2. Extract exact response DTOs and SQL/service semantics for those routes, including side effects and audit writes.
3. Reconcile Goal-chat authentication middleware ordering and all route-specific auth behavior against the accepted contract; the current all-endpoint active-human gate needs explicit disposition.
4. Compare the full provider route table against accepted baseline and central IVP, preserving the distinction between implementation inventory and approved contract.
5. Continue provider-wide per-route extraction for the other router modules.
6. Runtime/API tests, PostgreSQL behavior, CI and deployment remain unverified and must be reported separately when actually run.

## 9. Change and verification record

- This report is a new documentation artifact in `Idevance/dev-ai-om`.
- No Backend source or migration changed.
- No central `protocol/IVP-AI-PM-HTTP-001.md` change.
- No frontend change.
- No tests, DB, runtime route probes, CI or deployment executed.
- Central IVP was not edited in Phase 2K. Its blob advanced from the Phase 2J baseline `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c` to `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f` in the intervening DEV-TASK-168 close-out commit `09e2ce0c82360320a84dde5aa6d967dc269d625c` (protocol §8 merge-fact/status synchronization). The protocol still labels itself Existing implementation inventory / full route-level extraction pending. Phase 2K does not characterize this unrelated §8 edit as approval of the Goal-chat V0.4 delta.
- Provider HEAD remains the pinned source baseline `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.

**Conclusion:** Phase 2K establishes a source-pinned contract extraction for the legacy S1 Goal-chat routes and identifies concrete implementation/design differences. It is partial, not a conformance approval and not a completion of DEV-TASK-176.
