# DEV-TASK-174 — Owner Decision Addendum (2026-12-27)

- Authority: explicit Owner decisions in the Project Control conversation on 2026-12-27, corroborated by [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md), which records the React line pause and Vue 3 `ai-pm-frontend` return as the sole primary frontend.
- Applies to: DEV-TASK-174 implementation-readiness design and subsequent HCI-01 design alignment.
- Status: **OWNER DECISIONS ACCEPTED — documentation alignment required; implementation NOT AUTHORIZED by this record.**
- Supersession: this addendum supersedes only the earlier unresolved U-5/U-6 status and the prior React-only frontend direction (V0.4 OQ-04 / ODC-11). All other accepted V0.4 domain semantics remain unchanged.
- Historical integrity: HCI-01 V0.4 and DEV-TASK-173's original Owner Decision Record remain immutable historical records. This addendum is the later Owner decision authority for the matters below.

## 1. U-5 — Alpha/local GoalChat data disposition

**Decision: ACCEPT — Option A, preserve and map existing data.**

1. Preserve the existing Alpha/local GoalChat data; do not choose the clear-and-rebuild alternative.
2. Before migration, inventory the affected data and produce a verifiable backup with a documented restore path.
3. Every legacy Subject row whose old status is `inactive` must receive an explicit, row-by-row Owner disposition. The system, migration, executor, or AI must not infer whether an inactive row should become `abolished` or `legacy_inactive`.
4. The accepted mapping design remains fail-closed: unresolved rows, snapshot mismatches, invalid authorization, or revoked authorization block the formal migration.
5. Owner authorization must be recorded through the trusted verification and triage mechanism defined in DEV-TASK-174. Closing a triage batch prevents additional triage entries but does not invalidate already committed decisions; revocation of the underlying Owner authorization does invalidate the affected decisions.
6. This decision selects the data-preservation strategy; it does not constitute approval to execute a migration or to make any individual row-level disposition now.

## 2. U-6 — Explicit context-reference removal

**Decision: ACCEPT — Alpha does not provide explicit reference removal.**

1. Once an explicit context reference is created, it remains present for the lifetime of the Alpha data.
2. Alpha provides no reference-removal or revocation API endpoint and no UI affordance that implies a reference can be removed.
3. This does not alter source-message ownership, provenance, or visibility rules.
4. A future removal capability would be a new product decision and would require a separately reviewed schema/API/UI change.

## 3. Frontend direction — Vue 3 is primary

**Decision: ACCEPT — Vue 3 is the primary and sole planned frontend direction for HCI-01 Goal-chat.**

1. Supersede the earlier V0.4 OQ-04 / ODC-11 decision that React was the unique future direction and Vue had been abandoned.
2. Use the existing `Idevance/ai-pm-frontend` repository as the primary frontend source of truth. Its current main-branch package manifest identifies it as an independent Vue frontend and declares Vue 3, Vite, Vue Router, Pinia, VueUse, Reka UI, and Vitest.
3. HCI-01 UI specifications and future frontend task proposals must target Vue 3 and the existing `ai-pm-frontend` architecture. They must not assume the React app shell or React-specific DEV-TASK-165/167 work as implementation prerequisites.
4. Do not create a dual-frontend strategy. Existing React-oriented documents and work remain paused/historical under DEV-决策-031 until explicitly resumed or reconciled; this decision does not authorize deleting repositories, branches, PRs, or code.
5. DEV-TASK-175 (React Button) is separately **Paused / Authorization Suspended** under DEV-决策-031; this addendum does not retarget, resume, or cancel it. Any resumption requires a separate explicit Owner decision.
6. This is a design-direction decision only. It does not authorize source-code changes, migration, merge, release, deployment, or repository cleanup.

## 4. Required documentation alignment

- Create a new HCI-01 design amendment that explicitly supersedes only the former frontend-direction decision while retaining all other V0.4 semantics.
- Produce a new Vue 3-oriented UI interaction candidate; preserve UI V2.0 and prior React-oriented artifacts as historical evidence.
- Update the DEV-TASK-174 conflict matrix, traceability matrix, and follow-up task decomposition to reflect U-5/U-6 as decided and Vue 3 as the primary frontend.
- Recheck the exact `Idevance/ai-pm-frontend` baseline when a separately authorized implementation task is registered.

## 5. Explicit non-authorization

No implementation task is activated by this addendum. DEV-TASK-176/177 remain proposals only. The React-line tasks listed in DEV-决策-031 remain paused until the Owner explicitly resumes that line. No database connection, migration execution, row-level triage, code change, PR merge, release, deployment, or repository deletion is authorized.
