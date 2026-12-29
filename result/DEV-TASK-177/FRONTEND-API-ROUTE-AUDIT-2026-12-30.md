# DEV-TASK-177 — GoalChat V0.4 frontend adapter / provider route audit

- Date: 2026-12-30
- Status: **READ-ONLY ROUTE AUDIT COMPLETE — CONTRACT DOCUMENTATION INCOMPLETE**
- Frontend branch: `Idevance/ai-pm-frontend:feat/dev-task-177-goal-chat-v04-vue3`
- Frontend HEAD: `ec5bf313be8b03f6d2ce0d4f1699321cd08697b6`
- Frontend adapter: `apps/web/src/api/goalchat-v04.ts`, blob `3728d93b6a0e4ddd2699027a61567458b88f05e6`
- Backend implementation reference: `Idevance/ai-pm:feat/dev-task-176-v04-greenfield-20261229`
- Backend branch HEAD: `fe1697b5c8a2122b15d0322c524e5faf943bd258`
- Backend router: `apps/pm-api/src/pm_goal_chat.rs`, blob `0cee3d0a63dcbea50799ac72a6ada03a1bc49731`
- Provider-owned HTTP contract candidate: `result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md`, blob `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf`, status **DRAFT**
- Central protocol: `protocol/IVP-AI-PM-HTTP-001.md`, blob `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`, status **Existing implementation inventory / full route-level extraction pending**

## 1. Executive result

1. The initial V0.4 frontend adapter baseline at `ec5bf313` contained **33 HTTP operations**. Every operation's HTTP method and resolved path matched a route mounted by the DEV-TASK-176 greenfield backend branch; **no method/path mismatch was found**. Follow-up implementation added two more matching operations: `POST .../goals` and `GET .../cognition?include=full` (current adapter total: 35 operations).
2. The previously questioned Output update route is present in that backend branch: `PUT /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}`. The frontend adapter uses the same method and path. The backend request DTO is `UpdateOutputRequest { title, content, maturity? }`, matching the frontend `UpdateOutputV04Request`. Its response is wrapped as `{ output }`, matching the adapter.
3. The provider-owned HTTP contract candidate does **not** enumerate every retained route and DTO at route level. It describes several families only (GoalChat, Goal, Output, Workspace/Domain Context, cognition/refresh, discovery, Handoff, lifecycle, Execution). Therefore route existence/path compatibility is evidenced by the backend implementation branch, but complete approved-contract conformance cannot be claimed from the current DRAFT contract.
4. The central IVP explicitly remains pending full route-level extraction. This audit supplies consumer-to-provider implementation evidence; it does not approve or amend the provider-owned contract.
5. Backend `master` remains at `01018163477c9207749a06847404909e24c319ab` and its mounted router is the older Alpha surface. The V0.4 routes are on the DEV-TASK-176 greenfield branch, not yet on backend master. The frontend must not treat the branch-only routes as deployed/available in the master runtime.
6. The frontend adapter does not expose every backend operation. Some omissions are intentional UI scope (for example, references are consumed through the unified timeline); the Goal create operation is a potential consumer-surface gap because the backend exposes it but this adapter and current Workbench import list do not.

## 2. Frontend operation-to-backend route mapping

All paths below are resolved from the adapter's `base(goalChatId)` and `discussionBase(goalChatId, discussionId)` helpers. “Match” means method and path are present in the DEV-TASK-176 backend router.

| # | Frontend operation | HTTP route | Backend route | Result |
|---:|---|---|---|---|
| 1 | `createGoalChatV04` | POST `/v1/pm/goal-chats` | `create_goal_chat` | Match |
| 2 | `listGoalChatsV04` | GET `/v1/pm/goal-chats?owner_scope_kind=&owner_scope_id=` | `list_goal_chats` | Match |
| 3 | `getGoalChatV04` | GET `/v1/pm/goal-chats/{gcid}` | `get_goal_chat` | Match |
| 4 | `listDiscussions` | GET `/v1/pm/goal-chats/{gcid}/discussions` | `list_discussions` | Match |
| 5 | `getDiscussion` | GET `/v1/pm/goal-chats/{gcid}/discussions/{did}` | `get_discussion` | Match |
| 6 | `listSubjects` | GET `/v1/pm/goal-chats/{gcid}/subjects` | `list_subjects` | Match |
| 7 | `createSubject` | POST `/v1/pm/goal-chats/{gcid}/subjects` | `create_subject` | Match |
| 8 | `confirmSubjectName` | PUT `/v1/pm/goal-chats/{gcid}/subjects/{sid}/name` | `set_subject_name` | Match |
| 9 | `setSubjectPointer` (current direction) | PUT `/v1/pm/goal-chats/{gcid}/subjects/{sid}/current-direction` | `set_current_direction` | Match |
| 10 | `setSubjectPointer` (final conclusion) | PUT `/v1/pm/goal-chats/{gcid}/subjects/{sid}/final-conclusion` | `set_final_conclusion` | Match |
| 11 | `previewSubjectAbolition` | GET `/v1/pm/goal-chats/{gcid}/subjects/{sid}/abolish-preview` | `abolish_preview` | Match |
| 12 | `abolishSubject` | POST `/v1/pm/goal-chats/{gcid}/subjects/{sid}/abolish` | `abolish_subject` | Match |
| 13 | `discoverOutputsV04` | GET `/v1/pm/goal-chat-outputs/discover?q=&limit=` | `discover_outputs` | Match |
| 14 | `getOutputV04` | GET `/v1/pm/goal-chats/{gcid}/outputs/{oid}` | `get_output` | Match |
| 15 | `createOutputV04` | POST `/v1/pm/goal-chats/{gcid}/outputs` | `create_output` | Match |
| 16 | `updateOutputV04` | PUT `/v1/pm/goal-chats/{gcid}/outputs/{oid}` | `update_output` | Match |
| 17 | `retainOutputV04` | POST `/v1/pm/goal-chats/{gcid}/outputs/{oid}/retain` | `retain_output` | Match |
| 18 | `listGoalsV04` | GET `/v1/pm/goal-chats/{gcid}/goals` | `list_goals` | Match |
| 19 | `updateGoalV04` | PUT `/v1/pm/goal-chats/{gcid}/goals/{goal_id}` | `update_goal` | Match |
| 20 | `confirmGoalV04` | POST `/v1/pm/goal-chats/{gcid}/goals/{goal_id}/confirm` | `confirm_goal` | Match |
| 21 | `getSubjectWorkspace` | GET `/v1/pm/goal-chats/{gcid}/subjects/{sid}/workspace` | `get_workspace` | Match |
| 22 | `listDomainObjectsV04` | GET `/v1/pm/goal-chats/{gcid}/subjects/{sid}/domain-objects` | `list_domain_objects` | Match |
| 23 | `listCognitionRefreshesV04` | GET `/v1/pm/goal-chats/{gcid}/subjects/{sid}/cognition/refresh` | `list_cognition_refreshes` | Match |
| 24 | `requestCognitionRefreshV04` | POST `/v1/pm/goal-chats/{gcid}/subjects/{sid}/cognition/refresh` | `request_cognition_refresh` | Match |
| 25 | `listTimeline` | GET `/v1/pm/goal-chats/{gcid}/discussions/{did}/timeline?limit=&cursor=&kind=` | `list_discussion_timeline` | Match |
| 26 | `getExecutionV04` | GET `/v1/pm/goal-chats/{gcid}/executions/{eid}` | `get_execution` | Match |
| 27 | `appendDiscussionMessage` | POST `/v1/pm/goal-chats/{gcid}/discussions/{did}/messages` | `append_discussion_message` | Match |
| 28 | `createContextReference` | POST `/v1/pm/goal-chats/{gcid}/discussions/{did}/context-references` | `create_context_reference` | Match |
| 29 | `completeGoalChatV04` | POST `/v1/pm/goal-chats/{gcid}/complete` | `complete_goal_chat` | Match |
| 30 | `cancelGoalChatV04` | POST `/v1/pm/goal-chats/{gcid}/cancel` | `cancel_goal_chat` | Match |
| 31 | `listHandoffsV04` | GET `/v1/pm/goal-chats/{gcid}/handoffs` | `list_handoffs` | Match |
| 32 | `createHandoffV04` | POST `/v1/pm/goal-chats/{gcid}/handoffs` | `create_handoff` | Match |
| 33 | `markHandoffSubmittedV04` | POST `/v1/pm/goal-chats/{gcid}/handoffs/{handoff_id}/mark-submitted` | `mark_handoff_submitted` | Match |

## 3. DTO / response spot checks

| Operation | Frontend expectation | Backend implementation evidence | Assessment |
|---|---|---|---|
| Create Subject | `{ subject, subject_discussion_id, replay }` | Handler returns these three fields | Match |
| List Subjects | `{ subjects }` | V0.4 handler returns `{ "subjects": subjects }` | Match |
| List Discussions | direct `{ goal_discussion, subject_discussions }` | Handler returns the same two top-level fields | Match |
| Get Discussion | `{ discussion }` | Handler wraps detail as `{ "discussion": view }` | Match |
| Append Message | `{ message, execution, replay }` | Application outcome contains message/execution/replay | Match; request may omit metadata/attachments because backend defaults them |
| Create Context Reference | `{ reference }` | Handler returns reference plus idempotent replay metadata | Compatible; frontend's reference model allows optional `existing` |
| Create Output | `{ output }`; request includes source Subject/message IDs and content fields | Handler accepts `CreateOutputRequest` and wraps `output` | Shape compatible; final field constraints remain provider-contract documentation work |
| Update Output | `{ output }`; request `title`, `content`, optional `maturity` | Backend `UpdateOutputRequest` has the same fields and wraps `output` | Match |
| Subject Workspace | direct `{ outputs, cognition, goals }` | Handler returns these three top-level fields | Match |
| Domain Objects | direct `{ objects, integrity }` | Handler returns these fields | Match |
| Cognition Refresh | GET `{ items }`; POST `{ refresh }` | Handlers return `items` and `refresh`; POST status is 202 Accepted | Shape match; caller should continue to treat refresh as asynchronous |
| GoalChat | `{ goal_chat }`; view has `goal_discussion_id`, owner scope and collaboration mode | V0.4 view exposes corresponding fields | Match on inspected fields |
| Handoff | `{ handoff }` / `{ items }` | Handlers return those wrappers | Shape match on inspected fields |

## 4. Backend operations not consumed by the current adapter — disposition

The initial audit found 11 backend operations not called by the frontend baseline. Two are now consumed by follow-up work: Goal creation (§9) and full Subject cognition read (§10). Eight operations remain unconsumed:

| Backend operation | Current adapter status | Disposition |
|---|---|---|
| GET `.../discussions/{did}/context-references` | Not called | No separate call required: the unified Timeline already returns Context Reference entries and source metadata. |
| GET `.../subjects/{sid}/domain-objects/{authority}/{object_type}/{object_id}` | **Consumed** by `getDomainObjectV04` and the formal Domain Object Inspector. | Adapter encodes each reference segment and reads the existing `ResolvedDomainObject` projection; Inspector displays ref, title, summary, lifecycle, authority version, update time, availability and unavailable reason. No separate detail DTO/field is required. A focused adapter route test and Workbench interaction test are authored; execution pending. Demo fixtures remain excluded from real business data. |
| POST `.../subjects/{sid}/domain-objects/activate` | Not called | No Activate action is defined in the Owner-confirmed HCI-01 UI V1.0 §7.2 or current DEV-TASK-177 AC matrix. Activate/Deactivate appears in a proposed visualization design only; keep out of current scope pending acceptance. |
| POST `.../subjects/{sid}/domain-objects/deactivate` | Not called | Same disposition as Activate; not a current accepted UI action. |
| GET `.../subjects/{sid}/activations` | Not called | The current list endpoint returns active Domain Object projections; separate activation snapshot is only needed if the proposed visualization/activation-state UI is accepted. |
| GET `.../subjects/{sid}/cognition/refresh/{refresh_id}` | Not called | Not currently required: refresh list returns the same `RefreshView` field set (status, versions, compared_objects, result, failure_code, timestamps) as detail. UI displays these fields from list. |
| GET `.../executions/{eid}/assignments` | Not called | Member participation is a separate multi-LLM collaboration surface (DEV-TASK-168/179). It is not in current DEV-TASK-177 V0.4 AC-UI-201..222; do not port automatically. |
| POST `.../executions/{eid}/cancel` | Not called | Execution-level cancel belongs to the separate member-collaboration feature; current AC-UI-218 requires honest waiting/recovery, not this additional control. |
| PATCH `.../collaboration-mode` | Not called | Runtime collaboration-mode switching is part of the separate member-collaboration surface. Current V0.4 GoalChat create adapter can carry the provider field, but no accepted current AC requires a mode switch. Reconcile with DEV-TASK-179 before porting. |


## 4A. Accepted Goal proposal workflow gap (AC-UI-02)

- HCI-01 Alpha developer handoff §3.3 and UI interaction specification AC-UI-02 require the user to view, edit and explicitly confirm a Goal proposed by the LLM. Ordinary conversational agreement is not confirmation.
- DEV-TASK-176 greenfield `crates/pm-application/src/goal_chat/orchestration.rs` emits `goal_proposals` inside `team_reply.metadata.goal_chat_envelope`. At the initial audit baseline the V0.4 Workbench did not read/render this envelope; the follow-up implementation is described in §9.
- Backend route `POST /v1/pm/goal-chats/{gcid}/goals` accepts the Goal fields (`title`, `description`, `background`, `expected_outcome`) and creates a Pending Goal with a 201 `{goal}` response. `PUT .../goals/{goal_id}` updates the editable fields; `POST .../goals/{goal_id}/confirm` is the explicit confirmation action. Frontend follow-up now implements create/list/update/confirm.
- At the time of the read-only audit, AC-UI-202 was **PARTIAL**: the UI could edit/confirm a persisted Pending Goal but could not turn the LLM proposal into that persisted Goal. The frontend follow-up implementation is recorded in §9; it closes the source-level feature gap but remains unvalidated until tests and provider integration run.
- Safe implementation boundary: render only provider-returned team-reply proposal metadata; user action explicitly creates a Pending Goal; then retain separate edit and Confirm actions. Never auto-create or auto-confirm from model output or ordinary conversation. Because create has no documented idempotency key, design response-loss/retry duplicate protection before implementation.

## 5. Contract documentation gaps

- Candidate §3.1–§3.8 explicitly documents the new Discussion/Subject V0.4 routes.
- Candidate §1 only summarizes retained route families: GoalChat create/list/detail; Goal list/create/update/confirm; Output create/get/update/retain; discovery; Workspace/Domain Context/cognition/refresh; Handoff; GoalChat complete/cancel; Execution detail/assignments/cancel; collaboration-mode. It does not provide a complete exact path + request DTO + response DTO + status/error table for those families.
- In particular, the Output update path exists in the DEV-TASK-176 implementation branch and matches the frontend adapter, but the current provider contract candidate does not spell out that exact route or DTO.
- The contract candidate remains DRAFT. The Owner-accepted Backend baseline recorded in its header points to the older blob `fae469d8...`; this later candidate blob has not thereby become Owner-accepted.
- Central `IVP-AI-PM-HTTP-001.md` §5 itself requires mapping frontend API calls to exact backend operations and capturing fields/nullability/status/error behavior before the protocol is considered complete.

## 6. Version and integration boundary

- Backend `master` HEAD at audit time: `01018163477c9207749a06847404909e24c319ab`. Its `pm_goal_chat.rs` router still contains the earlier Alpha endpoints (fork/select/subject messages), not the V0.4 Discussion routes.
- V0.4 route compatibility above is against backend branch `fe1697b5...`, not backend master or a deployed environment.
- This report does not claim backend branch merge, runtime availability, successful live requests, or API contract approval.

## 7. Recommended next actions

1. Have the provider-owned contract owner reconcile the route/DTO details from DEV-TASK-176 into the provider-owned contract and central IVP through the authorized governance process; do not edit the provider contract from the frontend task.
2. Execute the focused Goal proposal adapter/Workbench tests, then typecheck/lint/format/build on the exact implementation HEAD. Runtime integration remains pending.
3. Inspect the current Domain Object Explorer UI against HCI-01 UI V1.0 §7.2B and Domain Context data contract V0.1 §2.3: verify click-to-inspect and display of the full existing authoritative fields. Treat any missing inspect behavior/fields as a frontend gap, not a missing detail DTO. Separately track the unresolved source/membership semantics for the unified Domain Object collection; do not equate it with the active Subject activation list. Decide separately whether DEV-TASK-179 member-collaboration controls are to be ported into V0.4.
4. Keep Output edit as implementation-route matched, but contract approval pending.
5. Map the nine remaining unconsumed operations as recorded in §4; do not automatically port proposed activation UI or separate member-collaboration controls.

## 8. Non-actions

- No backend code changed. The original route audit was read-only; subsequent frontend implementation follow-ups are documented in §§9–10.
- No backend branch was merged.
- No PR was created or merged.
- No release or deployment was performed.
- No API request was made against a running environment.

## 9. Follow-up implementation — AC-UI-202 Goal proposal journey

After the read-only audit, the V0.4 frontend branch received a bounded implementation follow-up:

- Frontend branch: `feat/dev-task-177-goal-chat-v04-vue3`
- Current HEAD at documentation update: `8b34411766cc313be5ac9b8f3d147a07994eea95`
- Added `createGoalV04` adapter for `POST /v1/pm/goal-chats/{gcid}/goals`.
- Workbench now extracts the latest team-reply `metadata.goal_chat_envelope.goal_proposals` by walking all opaque Timeline pages, renders proposal fields, and only creates a Pending Goal after explicit user action. The separate edit and Confirm actions remain unchanged; no LLM proposal is automatically persisted or confirmed.
- After a create error, the UI reloads Goals and checks for a newly-created record matching the proposal before permitting retry. If reconciliation read also fails, that proposal action is disabled for the current view to avoid a blind duplicate POST. The backend create endpoint has no idempotency key; this remains best-effort client reconciliation, not server idempotency.
- Added API route test, Workbench explicit-action and response-loss reconciliation tests, later-Timeline-page proposal regression test, and EN/zh-CN error messages.
- Validation: exact HEAD has no GitHub Actions run and no commit statuses. Vitest, typecheck, lint, formatting and build have not been executed; no runtime integration is claimed.

The original static route audit remains valid as an implementation-to-implementation comparison. This follow-up does not change the provider-owned DRAFT contract or approve its route/DTO details.

## 10. Follow-up implementation — full Subject Working Cognition (AC-UI-217)

- Owner-confirmed HCI-01 UI spec §7.2A requires default summary plus user-expanded full cognition content. The provider route is `GET /v1/pm/goal-chats/{gcid}/subjects/{sid}/cognition?include=full`; response carries the full cognition `objects` and `notes` while retaining `authority=non_authoritative_working_cognition` and provider version.
- Frontend branch `feat/dev-task-177-goal-chat-v04-vue3` now adds `getSubjectCognitionV04(..., true)` and an explicit expand/collapse control in the Subject Domain Context drawer. Full content is fetched only after the user expands; request version guards prevent a late response from a previous Subject/GoalChat replacing current content.
- Added API test for exact query route and Workbench test proving no full read occurs before explicit expansion. Tests are authored, not executed.
- The provider's separate Domain Object detail route remains unresolved: the backend returns the same `ResolvedDomainObject` shape as list and exposes no separate detail body. Owner-confirmed UI spec §7.2B expects click-to-inspect full details; the frontend currently shows list summary only. Provider DTO/contract clarification is needed before the UI can fulfill that expectation without inventing detail.
- Latest frontend HEAD at this follow-up: `8b34411766cc313be5ac9b8f3d147a07994eea95`. No Actions run or commit status exists for this exact HEAD. Tests, typecheck, lint, formatting and build remain unexecuted.


## Correction — Domain Object detail interpretation (2026-12-30)

The earlier wording in §4 and §10 that classified the absence of a separate Domain Object `detail` field/DTO as a provider contract gap was incorrect and is superseded by this correction.

- HCI-01 UI V1.0 §7.2B requires click-to-inspect full object details and clear authority/source context; it does not require a distinct `detail` property or a second DTO.
- Domain Context data contract V0.1 §2.3 defines the authoritative object view as `ref`, `title`, `summary`, `lifecycle_status`, `authority_version`, `last_updated_at`, `availability`, and `unavailable_reason`; list and Inspector use the same resolution path and preserve object identity.
- The backend detail route returning the same `ResolvedDomainObject` field set as list is therefore compatible with that documented data model. The actionable check is frontend behavior: whether an object can be selected and the Inspector exposes the complete existing authoritative view. Any missing interaction or display is a frontend gap.
- Keep the distinct issue of unified Explorer collection membership/source semantics open: the complete Explorer object collection must not be conflated with the Subject activation list. Resolve its source/relationship contract separately if the current evidence does not establish it.
- Figma demo identifiers/fixtures are examples only and must not be rendered as real business objects. Empty or unavailable provider data must be represented honestly.


## AC-UI-217 formal Domain Object Inspector implementation follow-up — 2026-12-30

- Frontend branch `feat/dev-task-177-goal-chat-v04-vue3` now adds `getDomainObjectV04(goalChatId, subjectId, ref)` using the existing GET route `/v1/pm/goal-chats/{gcid}/subjects/{sid}/domain-objects/{authority}/{object_type}/{object_id}`. Each path segment is URL-encoded independently.
- The formal Domain Object list now has an explicit Inspect action. It fetches the selected object from the provider detail route and renders the full existing authoritative projection: reference, title, summary, lifecycle status, authority version, last-updated timestamp, availability and unavailable reason. It does not synthesize detail from Working Cognition or list summary.
- Subject change and inspector close invalidate pending detail requests; a late response cannot replace the selected Subject's Inspector.
- Added adapter route-encoding coverage and a Workbench interaction test. Both are authored but not executed. Typecheck, lint, formatting, full suite, build and live-backend integration remain pending.
- This closes the source-level frontend inspect interaction gap. AC-UI-217 remains pending validation and runtime integration; no provider DTO gap is claimed.


## Exact frontend revision — Domain Object Inspector follow-up (2026-12-30)

- Repository: `Idevance/ai-pm-frontend`
- Branch: `feat/dev-task-177-goal-chat-v04-vue3`
- Exact frontend HEAD: `aab9a573e5bc99769cccc33bb54a853cc465b57d`
- The Inspector adapter, UI, zh-CN/en labels and focused tests are present at this branch revision. GitHub reports no commit status checks and no push workflow runs for this exact HEAD. No test/typecheck/lint/format/build pass is claimed.
- The branch comparison against frontend `main` is divergent (235 commits ahead, 5 behind at comparison time); no rebase, PR, merge or deployment was performed.
