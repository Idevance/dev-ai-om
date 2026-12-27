# DEV-TASK-174 — Owner Decision Addendum (2026-12-27)

> **非 canonical 历史记录 — SUPERSEDED（NOT AUTHORITATIVE）**
>
> 本文件从未进入 `main`，仅保留在 PR #70 分支作为历史参考。其内容已被 `main` 上项目级权威 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 / D32-2 / D32-3）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 取代。**本文件不得作为 U-5/U-6、前端方向或任何产品语义的权威依据、实现依赖或能力证据；当前权威以 `main` 的 DEV-决策-032/031 为准。**

- Authority（历史记录）：explicit Owner decisions in the Project Control conversation on 2026-12-27, corroborated by [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md). 当前项目级权威为 `main` 上的 DEV-决策-032/031。
- Applies to（历史范围）：DEV-TASK-174 implementation-readiness design and subsequent HCI-01 design alignment.
- Status: **SUPERSEDED / NON-CANONICAL 历史记录（未合并入 main；已被 DEV-决策-032/031 取代）；不构成实现授权。**
- Supersession（历史表述）：本文件起草时曾记录其取代早期 U-5/U-6 未决状态与旧 React 唯一方向（V0.4 OQ-04 / ODC-11）；该取代效力现由 `main` 的 DEV-决策-032（及 DEV-决策-031）承载，本文件本身不创设权威。
- Historical integrity: HCI-01 V0.4 and DEV-TASK-173's original Owner Decision Record remain immutable historical records; 本文件仅作历史参考，不是当前决策权威。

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

> **当前任务状态注（2026-12-27；仅事实同步，不改变本历史文件性质）**：上述“remain proposals only”为起草时表述。当前状态以 `main` 任务登记为准：DEV-TASK-176（HCI-01 V0.4 Goal-chat Backend 实现）已另行登记并由 Owner 激活；DEV-TASK-177（HCI-01 V0.4 Goal-chat Vue 3 前端实现）已正式登记为 **Proposed / Not Authorized**；React 线任务继续按 DEV-决策-031 暂停。本历史文件不激活、不变更任何任务状态。
