# DEV-TASK-177 — UI Acceptance Traceability (working review)

- Date: 2026-12-29
- Frontend branch: `feat/dev-task-177-goal-chat-v04-vue3`
- Current implementation is provisional against DEV-TASK-176 PR #95; HTTP contract revision 6 remains pending review.
- This matrix is an implementation review snapshot, not acceptance evidence. Tests listed below are authored but not executed.

| Criterion | Current implementation | Test/evidence | Status / remaining |
|---|---|---|---|
| AC-UI-201 Initial GoalDiscussion | Workbench defaults to the GoalDiscussion returned by the provider; no Root Subject is created client-side. | Explicit default GoalDiscussion test asserts provider GoalDiscussion identity and no Subject creation. | Implemented; tests authored, not executed. |
| AC-UI-202 Goal confirmation | No Goal draft/confirmation workflow is exposed in the V0.4 workbench. | None. | Not implemented; confirm whether this remains in the V0.4 frontend scope and use only provider-supported Goal APIs. |
| AC-UI-203 Subject creation | Creates a new Subject under the active Subject (or at Goal level), then asks whether to open the new SubjectDiscussion. No client-side history copy. | “creates a child Subject and asks before switching” test. | Implemented in UI; backend integration not verified. |
| AC-UI-204 Discussion switch and URL | URL query restores the selected Discussion; query removal returns to GoalDiscussion; route parameter changes reload GoalChat data; stale responses are ignored. | URL restore, query removal and GoalChat route-change tests. | Implemented; tests not executed. |
| AC-UI-205 Discussion history isolation | Timeline reads are scoped to the selected Discussion; switching clears the prior timeline before loading the new one. | Provider-order and stale-submit navigation tests. | Implemented in adapter/UI; cross-Discussion integration test pending. |
| AC-UI-206 Context Reference | References render as distinct timeline entries with source status/content; creation and source Discussion navigation are available; no removal action exists. | Create-reference, source-navigation and legacy-source-status tests. | Implemented against the current SubjectDiscussion projection; verify against accepted provider contract. |
| AC-UI-207 Async reply source | Client does not move replies between Discussions; append response shows its initial Execution status. | No live backend integration. | Server-owned behavior; verify against accepted provider contract and backend integration. |
| AC-UI-208 Independent pointers | Current Direction and Final Conclusion have separate set/clear controls and share only the selected child list. | Pointer set/clear test. | Implemented; tests not executed. |
| AC-UI-209 Pointer changes do not switch Discussion | Pointer updates do not navigate or mutate the Discussion URL. | Pointer test asserts URL remains on the current SubjectDiscussion. | Implemented; tests not executed. |
| AC-UI-210 Recovery does not select a pointer | Existing SubjectDiscussion remains directly navigable; opening it does not update either pointer. | No dedicated recovery assertion. | Partially covered by navigation model; add explicit pointer-preservation test. |
| AC-UI-211 Unselected branches remain visible | Subject tree renders all provider-listed SubjectDiscussions, not only pointed branches. | Test renders an unpointed child branch and opens its SubjectDiscussion directly. | Implemented; tests authored, not executed. |
| AC-UI-212 Abolishment confirmation | Preview displays irreversibility, read-only archive, history retention, pointer clearing, no automatic replacement, and in-flight Execution consequences; explicit confirmation follows. | Preview/confirmation test checks all six consequence categories, including both pointer-clear cases and no-in-flight state. | Implemented in UI; backend confirmation and provider response remain unverified. |
| AC-UI-213 In-flight abolishment rejection | Confirmation is disabled when preview reports queued/running Executions; if server rejects a race, preview is refreshed and no cancellation is attempted. | In-flight preview test. | Implemented defensively; real 409 integration pending. |
| AC-UI-214 Post-abolishment history | After success, lists refresh and the view returns to the parent or GoalDiscussion; abolished/archived status labels are supported. | No complete lifecycle test. | Partially covered; add post-abolishment read-only/history test. |
| AC-UI-215 Official Subject name | User can confirm/change the official name; unconfirmed names remain confirmable. | Name-confirmation and unconfirmed-name tests. | Implemented for provider-returned state; tests not executed. |
| AC-UI-216 Output actions | Subject Workspace displays retained Outputs and provenance. | Workspace projection test. | Read projection only; retain/reference/adopt/handoff actions are not implemented. |
| AC-UI-217 Authority boundary | Working cognition is labelled separately and displays provider authority/version; Goals and Outputs remain separate projections. | Workspace projection test. | Partially implemented; add explicit non-authoritative presentation assertions. |
| AC-UI-218 Execution waiting | A queued/running Execution returned by append disables further sends; user can manually refresh its status through the existing Execution detail endpoint. No timer or streaming endpoint is invented. | Manual Execution refresh test. | Partial: no polling cadence is accepted; in-flight state cannot always be rehydrated after reload if the latest Execution ID is not present in loaded timeline pages. |
| AC-UI-219 Terminal protection | Composer honors provider `writable` state. | Read-only Discussion test. | Partial: GoalChat Completed/Cancelled navigation and terminal-state messaging are not implemented here. |
| AC-UI-220 OwnerScope refusal | GoalChat list requests use current Project/Product OwnerScope; authorization remains server-owned. | List view scope behavior; no denial integration test. | Partial; verify 403/404 behavior against backend and avoid local authorization inference. |
| AC-UI-221 Timeline pagination/filter/refresh | Uses provider order and opaque cursor unchanged; deduplicates by `entry_kind+sequence`; filter changes start at first page; `invalid_cursor` resets to first page. | Provider order, cursor passthrough, duplicate-page, filter reset and invalid-cursor tests. | Implemented in UI; tests not executed; concurrent append integration remains pending. |
| AC-UI-222 `legacy_inactive` read-only | Subject tree and Context Reference source show the historical label; Subject writes are gated by provider `writable` plus active lifecycle status. | Read-only control test and Context Reference legacy-source-status test. | Implemented in UI; confirm against accepted provider contract and live backend. |

## Current blockers and boundaries

1. Provider HTTP revision-6 remains pending Project Control/Owner review. The adapter is provisional against DEV-TASK-176 PR #95.
2. PR #95 remains OPEN/Draft/Unmerged; Timeline ACL closure is still outstanding.
3. Frontend tests, typecheck, lint, i18n/UI/token checks and build have not been executed in this environment. No pass is claimed.
4. Pending user actions are not rendered because no supported provider projection exists.
5. No backend/schema/migration/protocol changes, PR creation, merge, release or deployment were performed.
