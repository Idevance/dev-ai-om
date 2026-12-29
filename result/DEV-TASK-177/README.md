# DEV-TASK-177 — Result Index

- Task: [DEV-TASK-177](../../docs/开发/任务/DEV-TASK-177-HCI-01-V0.4-Goal-chat-Vue3前端实现.md)
- Governance: [Issue #71](https://github.com/Idevance/dev-ai-om/issues/71)
- Status: **IN PROGRESS — OWNER AUTHORIZED (2026-12-29)**
- Target repository: [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend)
- Implementation branch: [feat/dev-task-177-goal-chat-v04-vue3](https://github.com/Idevance/ai-pm-frontend/tree/feat/dev-task-177-goal-chat-v04-vue3)
- Base: `main@20c5ab8aebaa7b70d3773b1d164a0d9164f1b039`
- Latest implementation HEAD (OwnerScope Product-first slice): `6571310f49d4e18d60e68ecf9884731514205f47`
- OwnerScope code/test commit: `3640de46490a2154c70d1409a70301fefd319f95`; documentation commit: `6571310f49d4e18d60e68ecf9884731514205f47`
- The 2026-12-30 independent verification report confirms remote HEAD = local HEAD and a clean worktree; do not reuse the older branch-ahead count above as current.
- Updated: 2026-12-30

## Delivered

1. Activation-time Vue 3 repository baseline audit:
   [DEV-TASK-177-ACTIVATION-BASELINE-2026-12-29.md](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-ACTIVATION-BASELINE-2026-12-29.md)
2. Separate V0.4 provider API adapter `apps/web/src/api/goalchat-v04.ts`; legacy `goalchat.ts` and Alpha routes remain intact.
3. V0.4 GoalChat list and Discussion workbench; GoalDiscussion/SubjectDiscussion navigation, URL restoration, server-order Timeline, opaque cursor passthrough, filters, paging and message append.
4. Subject creation with an explicit post-create switch prompt; official-name confirmation; independent Current Direction / Final Conclusion set/clear controls.
5. Subject abolishment preview and confirmation with all six consequence facts and an in-flight Execution guard.
6. Persistent Context Reference creation and source Discussion navigation. No removal/revocation UI or API was added.
7. Subject Workspace projection for retained Outputs, source Discussion/source-message provenance, Goals and non-authoritative working cognition.
8. Initial Execution status display; queued/running state disables further sends in-session and can be refreshed manually through the existing Execution detail endpoint. No timer cadence or streaming endpoint has been invented.
9. Chinese/English locale entries and API, list, workbench and router tests.
10. Explicit Goal confirmation from Subject Workspace via the provider `POST /goals/{goal_id}/confirm` operation; pending/confirmed state is reflected immediately after the provider response.
11. Added typed API adapters and focused API tests for Goal confirmation, Output creation and Output retention. In an active SubjectDiscussion, users can select source messages, create a persisted draft Output with explicit Subject/message provenance, then explicitly retain it; retained results appear in the Subject Workspace. Unretained drafts are held in the current view only because the provider exposes no unretained-Output collection route. Added authorization-filtered retained Output discovery with minimal metadata results and a separately authorized full-detail read.

## Latest review/remediation slice

- Added stale-response guards for Discussion selection, Timeline refresh/pagination, GoalChat route-parameter changes, OwnerScope list loading, Subject Workspace projections, message submissions, Context Reference creation and Execution status refresh.
- Prevented unsent drafts and initial Execution status from leaking between Discussions.
- Added provider-order-preserving page deduplication by `entry_kind+sequence` and `invalid_cursor` recovery from the first page.
- Enforced server-provided read-only state and explicit `legacy_inactive` labeling in Subject navigation.
- Added complete Subject abolishment consequence presentation and a user choice before switching to a newly created Subject.
- Cross-checked the provisional adapter against DEV-TASK-176 PR #95. Corrected two DTO mismatches: Context Reference `existing` is nested inside `reference`; abolishment preview Execution items expose `execution_id` and `created_at`.

## UI acceptance traceability

- Working matrix: [UI-AC-TRACEABILITY.md](UI-AC-TRACEABILITY.md).
- Remaining gaps are now narrower: Output-level reference/adopt operations are not exposed by the provider (ContextReference targets messages); unretained Output recovery is limited to the tab-scoped resource-ID recovery described below, with no provider collection/listing route; full Execution recovery/polling and remaining explicit tests/validation are still open. GoalChat terminal actions and sender-side Handoff UI are already surfaced. The matrix distinguishes implemented, partial and unimplemented criteria; it is not an acceptance claim.

## Validation and integration status

- Unit tests are authored but **not executed** in this environment. No test, typecheck, lint, i18n/UI/token check or build pass is claimed.
- Exact-head GitHub Actions lookup for earlier frontend HEAD `a32f83b77f383112db4c55107cec2548b69aac1b` returned no push workflow runs; frontend CI remains paused per repository `AGENTS.md`.
- Provider HTTP revision-6 blob `ba3af590…` remains pending Project Control/Owner review. The earlier accepted baseline blob `fae469d8…` is not silently replaced. The current API adapter remains provisional against DEV-TASK-176 PR #95.
- DEV-TASK-176 PR #95 remains OPEN / Draft / Unmerged. Basic server-side OwnerScope/resource-ownership isolation remains required under the clarified DEV-决策-036; dedicated DB roles, split credentials, comprehensive RLS or complex ACL architecture are not required. Real backend integration and final contract conformance remain gated by accepted contract and backend availability.
- Pending user actions remain explicitly unavailable because the current provider projection does not expose a supported field/endpoint. No API was invented.
- In-flight Execution state is enforced for the append response in the current session and can be manually refreshed. Full restoration/polling after reload remains a contract/UI gap; no cadence was invented.

## AC-UI-202 Goal proposal workflow — implementation follow-up 2026-12-30

- HCI-01 AC-UI-02 requires a user to view, edit and explicitly confirm an LLM-proposed Goal. The backend emits `team_reply.metadata.goal_chat_envelope.goal_proposals` and exposes `POST .../goals` (create Pending), `PUT .../goals/{goal_id}` (edit) and `POST .../goals/{goal_id}/confirm` (explicit confirmation).
- Frontend branch `feat/dev-task-177-goal-chat-v04-vue3` @ `8b34411766cc313be5ac9b8f3d147a07994eea95` now adds `createGoalV04`, parses/renders provider team-reply Goal proposals across Timeline pages, creates Pending Goals only after explicit user action, and preserves separate edit and Confirm actions. API, explicit-action, response-loss reconciliation and later-page regression tests are authored.
- AC-UI-202 implementation is now present in the frontend branch; validation remains pending. The backend create route has no idempotency key. On an ambiguous POST failure the UI reconciles against the Goal list; if that read also fails, the current proposal action is disabled rather than blindly retried. This is best-effort client protection, not server idempotency.
- Detailed evidence and mapping: `FRONTEND-API-ROUTE-AUDIT-2026-12-30.md` and `UI-AC-TRACEABILITY.md`.

## AC-UI-217 full Working Cognition expansion — 2026-12-30

- Owner-confirmed HCI-01 UI spec §7.2A requires the default summary to expand into full Working Cognition content on user action. The V0.4 frontend now calls `GET .../subjects/{sid}/cognition?include=full` only after the user expands the section; request-version guards prevent stale Subject/GoalChat responses from replacing current content.
- Added exact API route test and Workbench test proving the full read is not made before user action. Tests are authored, not executed. Frontend HEAD: `8b34411766cc313be5ac9b8f3d147a07994eea95`.
- Remaining AC-UI-217 gap: Owner-confirmed UI spec §7.2B requires click-to-inspect full formal Domain Object details. Current UI shows the list projection only. The backend detail route returns the same `ResolvedDomainObject` fields as list and has no separate detail body; provider DTO/contract clarification is required. Do not invent detail from Working Cognition.

## Remaining work

1. Close remaining UI matrix gaps only where supported provider capabilities exist: Output-level reference/adopt remains unavailable; clarify and preserve the existing tab-scoped unretained Output recovery boundary (no provider collection/listing route); complete Execution reload recovery where the contract supports it.
2. Complete accessibility and keyboard-navigation review, plus i18n/UI-token/static checks.
3. Complete the remaining test matrix and add explicit tests for currently partial criteria.
4. Run frozen install, typecheck, lint, unit tests, i18n/UI/token checks and production build in a real local environment when available.
5. Reconcile the adapter against the accepted provider HTTP contract and run real backend integration only after contract acceptance and backend availability. Basic server-side tenant isolation is required under DEV-决策-036; dedicated DB roles, split credentials, comprehensive RLS or complex ACL architecture are not prerequisites.
6. Submit the branch for Project Control review and then Owner acceptance as separate gates.

## Boundaries

No backend/schema/migration/protocol changes, database or production data access, PR creation, merge, release or deployment were performed. No GoalChat RabbitMQ integration was introduced. The central IVP delta remains PROPOSAL/DRAFT and is not represented as approved.

## Latest implementation slice — GoalChat lifecycle and sender-side Handoff

- Frontend branch `feat/dev-task-177-goal-chat-v04-vue3` now reads GoalChat status, exposes explicit Complete/Cancel actions, and locks workbench write controls after terminal status.
- Completed GoalChats can select retained Outputs and Goals to create an immutable `goal-chat-handoff-v1` snapshot, list sender-side records, and explicitly mark the sender action submitted.
- The UI never equates `submitted` with receiver receipt, acceptance, CUT adoption, or ownership transfer. Cancelled GoalChats cannot hand off.
- Current frontend HEAD at this slice: `d61ba12a8be30a59df6b6a439616964dc157f086` (166 commits ahead of `main`, 0 behind at last compare; no PR created).
- API/workbench tests were authored. They have **not** been executed; no typecheck, lint, build, or runtime integration pass is claimed. No push workflow run was found for this HEAD.
- Backend contract remains provisional: DEV-TASK-176 PR #95 is OPEN/Draft/Unmerged; HTTP revision-6 remains pending Project Control/Owner review and Timeline ACL remains an integration gate.

## Latest implementation slice — lightweight recovery

- On Discussion reload, the workbench inspects the loaded Timeline page for its highest-sequence message and fetches that message's existing `execution_id`; a recovered queued/running Execution keeps the composer locked. Manual refresh remains the only refresh cadence.
- Unretained Output drafts now persist only their resource IDs in tab-scoped `sessionStorage`. On returning/reloading the same tab, the UI fetches each resource through the existing authorized Output detail route and restores only still-unretained Outputs belonging to the active Subject. Draft content is not copied into browser storage.
- Draft editing remains unavailable because the frontend has no Output update adapter/UI. Output-level reference/adopt is still unsupported. Recovery is best-effort if session storage is unavailable or the server denies/deletes a draft.
- API/workbench tests for both recovery paths were authored but not executed. No typecheck/lint/build/test pass is claimed; frontend CI remains paused in `AGENTS.md`, and no workflow run exists for this HEAD.
- Exact frontend HEAD: `dda7cc9271026e5744c1f78a38aea391965fde23`; 167 ahead / 0 behind `main`; no PR created.


## Owner conditional acceptance — 2026-12-29

- Independent review disposition: **ACCEPT WITH CONDITIONS**.
- Owner accepted the M-1 opaque-cursor recovery scan approach and its known scan-cost limitation for long Discussions.
- Owner accepted the absence of real backend integration as a current delivery limitation only. This does **not** satisfy AC-177-14 or establish API conformance; real integration remains open.
- H-2 reconciliation: the task document and Issue #71 already recorded Owner authorization. The stale `Proposed / Not Authorized` wording in the project registry was corrected.
- Overall task remains **IN PROGRESS — NOT COMPLETED**. Remaining UI AC gaps, validation, Project Control review, whole-implementation Owner acceptance, and contract/backend integration gates remain open.
- Full decision record: [OWNER-CONDITIONAL-ACCEPTANCE-2026-12-29.md](OWNER-CONDITIONAL-ACCEPTANCE-2026-12-29.md).


## Owner decision and independent verification update — 2026-12-30

- Owner decision: [DEV-决策-036](../../docs/开发/决策/DEV-决策-036-内部软件跨租户访问与GoalChat权限验收口径-2026-12-30.md). Idevance is internal company software and requires basic tenant isolation: unauthorized cross-OwnerScope reads/writes must be rejected server-side. The implementation need not use dedicated DB roles, split credentials, comprehensive RLS, complex ACL hierarchies or high-assurance non-disclosure mechanisms.
- This decision does not waive business correctness, API-contract conformance, or correct handling of service errors. It does not automatically mark AC-UI-220 PASS.
- OwnerScope Product-first implementation: code/test commit `3640de46490a2154c70d1409a70301fefd319f95`; docs commit / current verified frontend HEAD `6571310f49d4e18d60e68ecf9884731514205f47`.
- Independent verification: ACCEPT WITH CONDITIONS. The verifier reran 4 focused test files / 105 tests, typecheck, ESLint and Prettier successfully. No frontend code changes were made during verification.
- Remaining condition F-01 (governance archive synchronization) is addressed by this update and the synchronized [UI AC traceability matrix](UI-AC-TRACEABILITY.md).
- F-02 Product route integration is implemented on the frontend task branch: `/products/:productId/goal-chat` mounts the V0.4 list while preserving Product membership gating, visible Product scope and legacy Alpha routes. Focused route tests are authored but not executed; local typecheck/lint/build remain unverified.
- AC-UI-220: Product route F-02 is implemented; basic server-side OwnerScope/resource-ownership allow/deny evidence remains required. Dedicated DB roles, split credentials, comprehensive RLS and strict 403/404 non-disclosure are not required under DEV-决策-036. Keep the criterion Partial until server-side enforcement evidence exists.
- DEV-TASK-177 remains **IN PROGRESS — NOT COMPLETED**. No PR creation, merge, release or deployment is implied by this governance update.


## Owner clarification — DEV-决策-036 revised, 2026-12-30

- Corrected interpretation: tenant isolation **is required**, but the implementation need not be high-assurance or over-engineered.
- Unauthorized cross-OwnerScope reads/writes must be rejected by the server. Frontend OwnerScope derivation is not itself an authorization check.
- No mandatory dedicated database roles, split DB credentials, comprehensive RLS, complex ACL hierarchy or strict 403/404 information-hiding regime.
- AC-UI-220 remains **PARTIAL** until both the Product-context route boundary (F-02) and basic server-side allow/deny evidence are resolved. Mock-only tests do not prove live server enforcement.
- This revision supersedes the earlier 2026-12-30 interpretation that cross-tenant access itself was acceptable without isolation.


## Product Goal-chat V0.4 route integration — 2026-12-30

- Fixed the actual Product entry boundary: `/products/:productId/goal-chat` previously rendered legacy `GoalChatListPanel`; it now embeds `GoalChatV04ListView` and therefore uses the shared V0.4 list/create behavior plus DEV-决策-035 Product-first OwnerScope derivation.
- Preserved Product membership gating, scope banner, existing Product overview link and legacy Alpha routes. Added route-param reload protection for Product profile data.
- Implementation branch: [feat/dev-task-177-goal-chat-v04-vue3](https://github.com/Idevance/ai-pm-frontend/tree/feat/dev-task-177-goal-chat-v04-vue3). Evidence: [implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).
- Validation remains pending: no local Vitest/typecheck/ESLint/Prettier/build or browser/real-backend E2E pass is claimed. AC-UI-220 remains Partial until basic server-side allow/deny evidence exists; this frontend route change alone does not prove authorization.
- DEV-TASK-177 remains **IN PROGRESS — NOT COMPLETED**. No PR, merge, release or deployment was performed.


## AC-UI-216 retained Output editing — 2026-12-30

- Added frontend `updateOutputV04` adapter for the existing provisional PUT Output resource route and an explicit edit/save flow for retained Outputs in the active writable Subject Workspace.
- The update payload is limited to title, content and current maturity. Provenance and source-message lineage are not editable from the UI.
- Added zh-CN/en copy and a focused workbench test. Product route tests were also authored for V0.4 list mounting, Product-first scope and Product route parameter reload.
- Tests have **not been executed**; local checkout is blocked by unavailable GitHub network access in this environment and no Actions run exists for the latest branch commit. Typecheck, lint, format and production build remain pending.
- Output-level reference/adopt remains unavailable because no such provider operation is exposed. Same-tab reload recovery for known unretained Output IDs is implemented through tab-scoped sessionStorage plus authorized detail reads; no provider collection/listing route exists, so this is not general draft discovery.
- Read-only route audit confirms the retained Output edit adapter's `PUT /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}` method/path and `{title, content, maturity?}` DTO match the DEV-TASK-176 greenfield backend implementation branch. The DRAFT HTTP contract candidate summarizes Output CRUD but does not enumerate this exact route/DTO; approved provider-contract conformance remains unverified.
- Full 33-operation frontend adapter mapping, DTO spot checks, and 11 backend operations not currently consumed by the adapter are recorded in `FRONTEND-API-ROUTE-AUDIT-2026-12-30.md`. No method/path mismatch was found. Goal creation is backend-supported but lacks a `createGoalV04` helper/current Workbench use; confirm acceptance-criteria scope before implementation.
- Detailed evidence: [frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).


## AC-UI-214 post-abolishment history — 2026-12-30

- Extended the Subject abolishment regression test to verify the archived child remains navigable after the successful operation, displays its read-only status and historical timeline, and disables the composer.
- Test is authored but not executed; AC-UI-214 remains implemented pending test execution and real-backend lifecycle integration evidence.
- See [frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).


## Product route stale-response regression — 2026-12-30

- Frontend branch advanced to `82d1d9d99666763999cacdd360e8630542b6c234` with a focused test for stale Product profile responses after route navigation.
- Test authored but not executed. No exact-HEAD Actions run or commit status check exists; local Vitest/typecheck/lint/format/build remain pending.
- This is frontend route-race regression coverage only. AC-UI-220 still requires basic server-side authorization evidence. DEV-TASK-177 remains **IN PROGRESS — NOT COMPLETED**.
- Details: [frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).


## AC-UI-217 authority-boundary regression — 2026-12-30

- Added a focused frontend test for Working Cognition vs formal Domain Objects, asserting separate section labels, cognition summary, authority/version and a formal Domain Object with its own authority version.
- AC-UI-210 recovery test already exists and verifies an unpointed SubjectDiscussion can be reopened without Subject creation or pointer mutation; the central matrix now reflects it.
- Frontend test commit: `95c1c961473e1abbe21f15c85f5f295f9224c8e7`. Test authored but not executed; no exact-HEAD Actions or local validation pass is claimed.
- AC-UI-220 remains **PARTIAL** pending basic server-side allow/deny evidence. DEV-TASK-177 remains **IN PROGRESS — NOT COMPLETED**.


## Correction — Domain Object detail interpretation (2026-12-30)

The earlier DEV-TASK-177 route-audit and AC-UI-217 notes incorrectly described the lack of a separate Domain Object `detail` DTO/field as a provider contract gap. That conclusion is superseded. HCI-01 UI V1.0 §7.2B requires a click-to-inspect full-detail interaction; Domain Context data contract V0.1 §2.3 already defines the complete authoritative object view fields and says list and detail share the same resolution path. The same `ResolvedDomainObject` projection can serve both. Any missing Inspector interaction or display of the existing fields is a frontend gap, not a missing provider DTO. Unified Explorer collection membership/source semantics remain separately tracked; demo fixture objects must not be presented as real business data.


## AC-UI-217 formal Domain Object Inspector — implementation update (2026-12-30)

The Vue 3 DEV-TASK-177 branch now implements the formal Domain Object click-to-inspect flow using the existing detail GET route and the same `ResolvedDomainObject` projection as list. The Inspector presents all authoritative fields; no new DTO/field is requested. Adapter route and Workbench interaction tests are authored but unexecuted. Full local validation and real-backend integration remain pending, so DEV-TASK-177 remains IN PROGRESS — NOT COMPLETED.


## Exact frontend revision — Domain Object Inspector follow-up (2026-12-30)

- Repository: `Idevance/ai-pm-frontend`
- Branch: `feat/dev-task-177-goal-chat-v04-vue3`
- Exact frontend HEAD: `aab9a573e5bc99769cccc33bb54a853cc465b57d`
- The Inspector adapter, UI, zh-CN/en labels and focused tests are present at this branch revision. GitHub reports no commit status checks and no push workflow runs for this exact HEAD. No test/typecheck/lint/format/build pass is claimed.
- The branch comparison against frontend `main` is divergent (235 commits ahead, 5 behind at comparison time); no rebase, PR, merge or deployment was performed.
