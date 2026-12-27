# HCI-01 Goal-chat — 前端方向与实现就绪决策补遗 V0.1

- 日期：2026-12-27
- 状态：**OWNER DECISION ACCEPTED — DESIGN AMENDMENT; implementation NOT AUTHORIZED**
- 基础设计：HCI-01 V0.4 accepted candidate, blob `f99181f9f4cf115e4a5a12e542153d6733784f3f` on `docs/dev-task-173-minor-remediation`.
- Owner authority: [DEV-TASK-174 Owner Decision Addendum](../../result/DEV-TASK-174/OWNER-DECISION-ADDENDUM-2026-12-27.md) and [DEV-决策-031](../开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md).
- Scope: supersedes the V0.4 frontend-direction decision only; all other V0.4 domain semantics remain unchanged.

## 1. Supersession of the previous frontend decision

V0.4 OQ-04 / ODC-11 recorded “Vue abandoned; React is the sole future frontend direction.” The Owner has now explicitly superseded that direction.

**Current decision: Vue 3 is the primary and sole planned frontend direction for HCI-01 Goal-chat.**

- Primary repository: `Idevance/ai-pm-frontend`.
- The existing repository is an independent Vue 3 application. Its inspected `main` branch package manifest declares Vue `^3.5.35`, Vite `^8.0.10`, Vue Router `^5.1.0`, Pinia `^3.0.4`, VueUse, Reka UI, and Vitest. The repository README identifies this repository as the frontend source of truth.
- The UI design must consume the existing Vue 3 application shell, routing, stores, contracts, HTTP package, component conventions, design tokens, and test infrastructure after a fresh baseline audit at implementation-task start.
- React is not the primary implementation target. The `Idevance/frontend` React line and its tasks 165/166/167/169/170/175/178 are **Paused / Authorization Suspended** under DEV-决策-031; their artifacts remain historical evidence, not prerequisites for HCI-01 Vue implementation.
- No dual-frontend strategy is introduced.
- This decision does not authorize deleting or modifying the React repository, Vue repository, branches, PRs, or source code. Any implementation requires a separate task and explicit authorization.

## 2. Effect on V0.4

The following V0.4 content is superseded only to the extent that it states React is the sole future direction or Vue has been abandoned:

- §1.1 goal 6;
- §2.2 OQ-04 summary;
- §8.6 frontend direction;
- AC-26;
- ODC-11 disposition;
- §14.1 OQ-04 archive;
- §15 frontend-direction boundary;
- §16 OQ-04 self-check.

The previous V0.4 text remains immutable historical evidence. This amendment is the current authority for frontend direction. All domain rules—including Discussion ownership, explicit references, branch pointers, final conclusion, abolition, Output ownership, naming confirmation, and GoalDiscussion team boundaries—remain as accepted in V0.4.

## 3. Related DEV-TASK-174 decisions

- **U-5:** preserve and map existing Alpha/local GoalChat data (Option A); inventory and back up before migration; every legacy `inactive` Subject requires explicit row-by-row Owner disposition; unresolved or invalidly authorized rows block migration.
- **U-6:** Alpha provides no explicit context-reference removal API or UI; references persist once created.
- Closing a triage batch blocks new triage entries but leaves already committed decisions valid; revoking the underlying Owner authorization invalidates affected decisions.

The detailed decision and authorization boundary are recorded in the linked Owner Decision Addendum.

## 4. Implementation boundary

This amendment is design-only. It does not activate DEV-TASK-176/177 or authorize source changes, database migration, row-level triage, merge, release, deployment, or repository cleanup. DEV-TASK-175 is paused/suspended under DEV-决策-031; this amendment does not resume or retarget it.

## 5. Verification basis

Repository inspection on 2026-12-27:

- `Idevance/ai-pm-frontend/README.md`, blob `788e4f1077a5506ffa9c99162dbe0d5e57ede9f6`: identifies the repository as the independent Vue 3 frontend and its source of truth.
- `Idevance/ai-pm-frontend/package.json`, blob `88015a8aa3b397adbdb0ee4442a93df9980337f2`: declares Vue 3, Vite, Vue Router, Pinia, VueUse, Reka UI, Vitest, and the relevant scripts.
- Exact branch head and working-tree baseline must be rechecked when a future implementation task is registered.
