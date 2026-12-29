# DEV-TASK-177 — UI Acceptance Traceability (working review)

- Date: 2026-12-29
- Governance update: 2026-12-30 — DEV-决策-036 (Owner clarification revision) supersedes the earlier permissive interpretation: basic tenant isolation is required, while complex/high-assurance isolation architecture is not.

> **Owner decision update (2026-12-30, clarified):** Under [DEV-决策-036](../../docs/开发/决策/DEV-决策-036-内部软件跨租户访问与GoalChat权限验收口径-2026-12-30.md), basic tenant isolation is required: requests must be constrained to the active OwnerScope/resource ownership, and unauthorized cross-Scope reads/writes must be rejected by the server. The implementation need not use dedicated DB roles, split credentials, comprehensive RLS, complex ACL hierarchies or high-assurance non-disclosure techniques. AC-UI-220 requires basic allow/deny evidence; mocks alone do not prove live server enforcement.

> **Independent verification evidence (2026-12-30):** The OwnerScope Product-first implementation was independently checked at frontend branch HEAD `6571310f49d4e18d60e68ecf9884731514205f47`; 4 focused test files / 105 tests, typecheck, ESLint and Prettier passed. See [independent verification report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-OWNERSCOPE-PRODUCT-FIRST-INDEPENDENT-VERIFICATION-2026-12-30.md). The remaining AC-UI-220 question is the actual application route/context entry boundary noted by that report's F-02, not cross-tenant isolation.
- Frontend branch: `feat/dev-task-177-goal-chat-v04-vue3`
- Current implementation is provisional against DEV-TASK-176 PR #95; HTTP contract revision 6 remains pending review.
- This matrix is an implementation review snapshot, not acceptance evidence. Tests listed below are authored but not executed.

| Criterion | Current implementation | Test/evidence | Status / remaining |
|---|---|---|---|
| AC-UI-201 Initial GoalDiscussion | Workbench defaults to the GoalDiscussion returned by the provider; no Root Subject is created client-side. | Explicit default GoalDiscussion test asserts provider GoalDiscussion identity and no Subject creation. | Implemented; tests authored, not executed. |
| AC-UI-202 Goal proposal, editing and confirmation | V0.4 Workbench reads the latest provider team-reply `metadata.goal_chat_envelope.goal_proposals` across opaque Timeline pages, renders proposal details, and creates a Pending Goal only on explicit user action. The persisted Goal remains separately editable and requires a separate explicit Confirm action. A failed create is reconciled against the refreshed Goal list before retry is allowed; if reconciliation itself fails, that proposal action is locked for the current view to avoid a blind duplicate POST. | Added adapter route test, Workbench explicit-action test, response-loss reconciliation test, and regression coverage for proposals beyond the first 50 Timeline entries. | **Implemented in frontend branch; validation pending.** Tests are authored but not executed at current HEAD; backend runtime/contract integration remains pending. Provider create has no idempotency key, so client-side reconciliation is best-effort rather than a server guarantee. |
| AC-UI-203 Subject creation | Creates a new Subject under the active Subject (or at Goal level), then asks whether to open the new SubjectDiscussion. No client-side history copy. | “creates a child Subject and asks before switching” test. | Implemented in UI; backend integration not verified. |
| AC-UI-204 Discussion switch and URL | URL query restores the selected Discussion; query removal returns to GoalDiscussion; route parameter changes reload GoalChat data; stale responses are ignored. | URL restore, query removal and GoalChat route-change tests. | Implemented; tests not executed. |
| AC-UI-205 Discussion history isolation | Timeline reads are scoped to the selected Discussion; switching clears the prior timeline before loading the new one. | Provider-order and stale-submit navigation tests. | Implemented in adapter/UI; cross-Discussion integration test pending. |
| AC-UI-206 Context Reference | References render as distinct timeline entries with source status/content; creation and source Discussion navigation are available; no removal action exists. | Create-reference, source-navigation and legacy-source-status tests. | Implemented against the current SubjectDiscussion projection; verify against accepted provider contract. |
| AC-UI-207 Async reply source | Client does not move replies between Discussions; append response shows its initial Execution status. | No live backend integration. | Server-owned behavior; verify against accepted provider contract and backend integration. |
| AC-UI-208 Independent pointers | Current Direction and Final Conclusion have separate set/clear controls and share only the selected child list. | Pointer set/clear test. | Implemented; tests not executed. |
| AC-UI-209 Pointer changes do not switch Discussion | Pointer updates do not navigate or mutate the Discussion URL. | Pointer test asserts URL remains on the current SubjectDiscussion. | Implemented; tests not executed. |
| AC-UI-210 Recovery does not select a pointer | Existing SubjectDiscussion remains directly navigable; opening it does not update either pointer. | Dedicated regression test reopens an unpointed SubjectDiscussion, asserts the original Discussion is loaded, URL changes to that Discussion, no Subject is created, no pointer update is sent, and pointer indicators remain unchanged. | Implemented in frontend test coverage; authored, execution pending. |
| AC-UI-211 Unselected branches remain visible | Subject tree renders all provider-listed SubjectDiscussions, not only pointed branches. | Test renders an unpointed child branch and opens its SubjectDiscussion directly. | Implemented; tests authored, not executed. |
| AC-UI-212 Abolishment confirmation | Preview displays irreversibility, read-only archive, history retention, pointer clearing, no automatic replacement, and in-flight Execution consequences; explicit confirmation follows. | Preview/confirmation test checks all six consequence categories, including both pointer-clear cases and no-in-flight state. | Implemented in UI; backend confirmation and provider response remain unverified. |
| AC-UI-213 In-flight abolishment rejection | Confirmation is disabled when preview reports queued/running Executions; if server rejects a race, preview is refreshed and no cancellation is attempted. | In-flight preview test. | Implemented defensively; real 409 integration pending. |
| AC-UI-214 Post-abolishment history | After success, lists refresh and the view returns to the parent or GoalDiscussion; the archived branch remains navigable as read-only history with its timeline retained and composer disabled. | Extended lifecycle regression test covers successful abolishment, return to parent, re-entry into archived child, history notice/timeline and disabled composer. | Implemented; focused test authored but not executed. Real backend lifecycle integration remains pending. |
| AC-UI-215 Official Subject name | User can confirm/change the official name; unconfirmed names remain confirmable. | Name-confirmation and unconfirmed-name tests. | Implemented for provider-returned state; tests not executed. |
| AC-UI-216 Output actions | SubjectDiscussion messages can be selected as Output sources; the UI creates a draft Output with explicit source Subject/message provenance, then exposes an explicit Retain action. Retained Outputs appear in Workspace and can be edited through the Output resource update adapter. The edit command only sends title/content/maturity; provenance remains provider-owned and immutable. Authorization-filtered retained Output discovery shows minimal metadata; full detail is fetched separately. Unretained draft recovery is best-effort within the same tab: known resource IDs are stored in tab-scoped sessionStorage and reloaded through authorized detail reads; no provider collection/listing route exists. | Existing create/retain/discovery/detail tests plus retained-Output edit/provenance-preservation tests are authored; Product route tests also authored. | Partial: tests not executed at current HEAD; tab-scoped recovery does not provide general server-side draft discovery/listing; Output-level reference/adopt operations remain unavailable. Contract caveat: read-only route audit confirms `PUT /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}` and its `{title, content, maturity?}` DTO match the DEV-TASK-176 greenfield backend implementation branch. The DRAFT provider contract still summarizes Output CRUD without enumerating this exact route/DTO; approved provider-contract conformance remains unverified. Full adapter mapping is recorded in `result/DEV-TASK-177/FRONTEND-API-ROUTE-AUDIT-2026-12-30.md`. Sender-side Handoff remains a separate completed-GoalChat workflow. |
| AC-UI-217 Authority boundary and Domain Context detail | Working Cognition and formal Domain Objects remain separate projections; cognition is non-authoritative, shows authority/version and expands on explicit action. Formal Domain Object list now exposes Inspect; selected object is fetched through the existing detail route and Inspector renders the full existing authoritative field set. | Added full-cognition adapter/Workbench tests, Domain Object detail adapter route-encoding test, and Inspector interaction/detail-field test. | **Implemented in source; validation pending.** Tests authored but not executed; typecheck/lint/format/build and live-backend integration remain pending. Unified Explorer collection membership/source semantics remain a separate question. No separate detail DTO is required. |
| AC-UI-218 Execution waiting | A queued/running Execution returned by append disables further sends; after reload, the latest message's `execution_id` in the loaded Timeline is used to fetch its current status. User can manually refresh; no timer or streaming endpoint is invented. | Manual refresh and latest-Execution reload-recovery tests authored. | Partial: tests not executed; recovery depends on the latest message/Execution ID being present in the loaded Timeline page; no polling cadence is accepted. |
| AC-UI-219 Terminal protection | Reads GoalChat lifecycle state; active-only Complete/Cancel actions; terminal state locks composer and write controls. | Lifecycle adapter tests and workbench panel visibility test authored. | Implemented provisionally; tests not executed; verify terminal behavior against accepted HTTP contract/live backend. |
| AC-UI-220 OwnerScope refusal | OwnerScope derives Product first, otherwise Project, otherwise unavailable, per DEV-决策-035. DEV-决策-036 requires basic server-side resource/OwnerScope isolation, without prescribing complex DB-role/RLS architecture. | Independent frontend verification at HEAD `6571310f`; 4 files / 105 focused tests plus typecheck, ESLint and Prettier passed. Subsequent Product-route integration and route regression tests are present on the current implementation branch. These frontend tests are not live server authorization evidence. | Partial: F-02 is implemented (`/products/:productId/goal-chat` mounts the V0.4 list and preserves Product membership gating/scope display); focused route tests are authored but not executed at current HEAD. The remaining authorization gate is basic server-side allow/deny evidence. Frontend OwnerScope tests do not prove authorization. Dedicated DB roles, split credentials, comprehensive RLS and strict 403/404 non-disclosure are not required. |
| AC-UI-221 Timeline pagination/filter/refresh | Uses provider order and opaque cursor unchanged; deduplicates by `entry_kind+sequence`; filter changes start at first page; `invalid_cursor` resets to first page. | Provider order, cursor passthrough, duplicate-page, filter reset and invalid-cursor tests. | Implemented in UI; tests not executed; concurrent append integration remains pending. |
| AC-UI-222 `legacy_inactive` read-only | Subject tree and Context Reference source show the historical label; Subject writes are gated by provider `writable` plus active lifecycle status. | Read-only control test and Context Reference legacy-source-status test. | Implemented in UI; confirm against accepted provider contract and live backend. |

| AC-UI-223 GoalChat lifecycle and sender-side Handoff | Displays provider status; explicit Complete/Cancel while active; handoff creation/list/mark-submitted only when Completed; submitted is sender-side state only. | API route adapter tests; workbench active/completed visibility tests authored. | Implemented provisionally; tests not executed; backend PR #95 and HTTP contract remain unaccepted/unmerged. |

## Current blockers and boundaries

1. Provider HTTP revision-6 remains pending Project Control/Owner review. The adapter is provisional against DEV-TASK-176 PR #95.
2. PR #95 remains OPEN/Draft/Unmerged. Under DEV-决策-036, basic server-side OwnerScope/resource-ownership isolation remains required, but dedicated DB roles, split credentials, comprehensive RLS or complex ACL architecture are not mandated. Contract compatibility and backend availability remain separate integration dependencies.
3. Product-route integration and focused regression tests are present at the current branch HEAD, but focused tests, typecheck, lint, i18n/UI/token checks and build have not yet been executed against that exact HEAD. No pass is claimed.
4. Pending user actions are not rendered because no supported provider projection exists. Output discovery is surfaced. Sender-side Handoff is now surfaced only after GoalChat Completed, using retained Outputs and Goal selections; `submitted` is labeled sender-side only and never presented as receiver receipt or acceptance.
5. No backend/schema/migration/protocol changes, PR creation, merge, release or deployment were performed.


## Product route integration update — 2026-12-30

- F-02 implementation: `/products/:productId/goal-chat` now embeds `GoalChatV04ListView`; Product OwnerScope comes from the existing `WorkspaceShell` `:productId` route context and DEV-决策-035 Product-first derivation. Product membership gate and explicit scope banner remain. Legacy Alpha routes are retained.
- Evidence: [frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).
- F-02 is **implemented, pending local validation**, not independently accepted. AC-UI-220 remains Partial because basic server-side allow/deny behavior has not yet been demonstrated.


## AC-UI-216 functional follow-up — 2026-12-30

- Retained Output editing is implemented on the frontend task branch. Route audit confirms method/path and the update DTO match the DEV-TASK-176 greenfield backend implementation branch; the DRAFT provider-owned contract still lacks the exact route/DTO entry, so approved-contract conformance remains pending.
- Full 33-operation adapter-to-backend mapping and 11 backend operations not consumed by the adapter are recorded in `FRONTEND-API-ROUTE-AUDIT-2026-12-30.md`.
- No method/path mismatch was found among the 33 adapter operations. Goal creation (`POST .../goals`) is backend-supported but has no `createGoalV04` helper in the adapter/current Workbench; confirm its AC scope before implementing.
- Added localized edit/save/error states and a focused test for editing title/content while retaining source provenance.
- This does not add an unretained Output listing/recovery route or Output-level reference/adopt operations; those remain provider capability gaps, not mocked frontend behavior.
- Exact implementation and validation limits: [frontend route/Output follow-up report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).


## AC-UI-214 functional follow-up — 2026-12-30

- Added post-abolishment regression assertions: archived child branch remains navigable, read-only notice is visible, historical timeline remains available and message composer is disabled.
- Test is authored but not executed in this environment; no pass is claimed.


## Product route stale-response regression — 2026-12-30

- Added a Product route test that delays the first Product profile response, navigates to a second Product, and then resolves the stale response. The assertion verifies the current Product remains displayed.
- This supplements the Product-first OwnerScope and route-parameter reload tests; it does not replace route-level runtime validation.
- Test is authored but not executed. Exact branch HEAD `82d1d9d99666763999cacdd360e8630542b6c234` has no GitHub Actions workflow runs or commit status checks. Local focused tests, typecheck, lint, format and build remain pending.
- AC-UI-220 remains **PARTIAL** pending basic server-side allow/deny evidence; this frontend regression test is not authorization evidence.


## AC-UI-217 authority-boundary regression — 2026-12-30

- Frontend test added for Working Cognition vs formal Domain Objects: asserts separate section labels, cognition summary, provider authority/version, and a formal provider-owned Domain Object with its own authority version.
- AC-UI-210 already has a dedicated recovery test on the current frontend branch: opening an unpointed SubjectDiscussion must not create a Subject or mutate either pointer. The matrix now reflects that evidence rather than retaining the older “no dedicated assertion” note.
- Frontend branch: `feat/dev-task-177-goal-chat-v04-vue3`; test commit: `95c1c961473e1abbe21f15c85f5f295f9224c8e7`.
- The new test is authored but not executed. No test/typecheck/lint/format/build pass is claimed for this commit.
- AC-UI-220 remains Partial pending basic server-side allow/deny evidence; this UI test is not authorization evidence.
## AC-UI-202 Goal proposal workflow — implementation follow-up 2026-12-30

- Product acceptance: HCI-01 developer handoff §3.3 and UI specification AC-UI-02 require the user to view, edit and explicitly confirm an LLM-proposed Goal; ordinary conversation is not confirmation.
- Frontend implementation is now present on `feat/dev-task-177-goal-chat-v04-vue3` at HEAD `8b34411766cc313be5ac9b8f3d147a07994eea95`: added `createGoalV04`, provider team-reply envelope parsing, Goal proposal cards, explicit create-as-Pending action, separate edit/Confirm actions, create-response reconciliation against the Goal list, and EN/zh-CN error messages.
- Tests authored: API route/response test; Workbench explicit-action test proving no create occurs before user click and no automatic confirmation follows; regression test that discovers a proposal on a later opaque Timeline page.
- Retry boundary: backend create has no idempotency key. If POST fails, UI reloads the Goal list and looks for a newly-created Goal matching all proposal fields. If that read also fails, the current view disables that proposal action rather than issuing a blind second POST. This is best-effort client protection, not server idempotency.
- Validation: no GitHub Actions run or commit status exists for the exact frontend HEAD; Vitest, typecheck, lint, formatting and build have not been executed. Runtime backend integration is not claimed.
## AC-UI-217 Domain Context detail follow-up — corrected interpretation (2026-12-30)

- Owner-confirmed HCI-01 UI specification §7.2A says Working Cognition defaults to summary and can expand to full content. DEV-TASK-176 provides `GET /v1/pm/goal-chats/{gcid}/subjects/{sid}/cognition?include=full`; V0.4 adds the explicit expand/collapse action and fetches full cognition only on user action. The full cognition projection remains non-authoritative Working Cognition and must not be used as a substitute for formal Domain Object detail.
- Owner-confirmed UI specification §7.2B requires clicking a formal Domain Object to inspect its full details. Domain Context data contract V0.1 §2.3 already defines the full authoritative object view fields: `ref`, `title`, `summary`, `lifecycle_status`, `authority_version`, `last_updated_at`, `availability`, and `unavailable_reason`. It states list and detail use the same resolution path and preserve identity.
- The backend detail route returning the same `ResolvedDomainObject` field set as list is consistent with that contract. A separate `detail` field or distinct detail DTO is not required. The remaining check is whether the frontend exposes the click-to-inspect interaction and displays the complete existing authoritative field set; if absent, this is a frontend interaction/presentation gap, not a provider DTO gap.
- Keep unified Explorer collection membership/source semantics as a separate open question. Do not treat the active Subject activation list as the complete Explorer object collection without evidence. Demo fixture identifiers are not real business data and must not be rendered as such.
- Activation/deactivation APIs and activation snapshot are not mapped to an accepted V1.0 UI action in the current DEV-TASK-177 AC matrix; the visualisation contract that defines Activate/Deactivate remains a proposed design. Keep those operations out of this task until separately accepted.


## AC-UI-217 formal Domain Object Inspector follow-up — 2026-12-30

- Implemented explicit Inspect action on each provider-listed formal Domain Object.
- Added `getDomainObjectV04` for the existing GET detail route. Inspector displays the complete existing authoritative projection, not invented detail content.
- Added request-version invalidation on Subject switch/Inspector close and focused API + Workbench regression tests. Tests are authored, not executed; no validation pass is claimed.
- The missing separate detail DTO interpretation is superseded: this is a frontend interaction/presentation implementation using the existing provider projection.


## Exact frontend revision — Domain Object Inspector follow-up (2026-12-30)

- Repository: `Idevance/ai-pm-frontend`
- Branch: `feat/dev-task-177-goal-chat-v04-vue3`
- Exact frontend HEAD: `aab9a573e5bc99769cccc33bb54a853cc465b57d`
- The Inspector adapter, UI, zh-CN/en labels and focused tests are present at this branch revision. GitHub reports no commit status checks and no push workflow runs for this exact HEAD. No test/typecheck/lint/format/build pass is claimed.
- The branch comparison against frontend `main` is divergent (235 commits ahead, 5 behind at comparison time); no rebase, PR, merge or deployment was performed.
