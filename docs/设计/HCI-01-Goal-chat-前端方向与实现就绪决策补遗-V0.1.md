# HCI-01 Goal-chat — 前端方向与实现就绪决策补遗 V0.1

> **非 canonical 历史草案 — SUPERSEDED（NOT AUTHORITATIVE）**
>
> 本文件从未进入 `main`，仅保留在 PR #70 分支作为历史参考。其内容已被 `main` 上项目级权威 [DEV-决策-032](../开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 / D32-2 / D32-3）与 [DEV-决策-031](../开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 取代。**本文件不得作为产品语义、U-5/U-6 或前端方向的权威依据、实现依赖或能力证据；当前权威以 `main` 的 DEV-决策-032/031 为准。**

- 日期：2026-12-27
- 状态：**SUPERSEDED / NON-CANONICAL 历史草案（未合并入 main；已被 DEV-决策-032/031 取代）；不得作为权威依据；不构成实现授权。**
- 基础设计（历史记录）：HCI-01 V0.4 accepted candidate（保存在 `docs/dev-task-173-minor-remediation` 分支，尚未合并入 main；`main` 侧文档核验的 accepted candidate blob 为 `c7a42492…`；本草案原引用的 blob 为早期引用）。
- Owner authority（历史记录）：[DEV-TASK-174 Owner Decision Addendum](../../result/DEV-TASK-174/OWNER-DECISION-ADDENDUM-2026-12-27.md)（同为非 canonical 历史记录）与 [DEV-决策-031](../开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)；当前项目级权威为 `main` 的 [DEV-决策-032](../开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md) 与 DEV-决策-031。
- Scope（历史表述）：本文起草时拟取代 V0.4 的旧前端方向决定；该方向现由 DEV-决策-032 D32-3 确立，本草案不创设权威。

## 1. Supersession of the previous frontend decision

V0.4 OQ-04 / ODC-11 recorded “Vue abandoned; React is the sole future frontend direction.” The Owner has now explicitly superseded that direction.

**Decision recorded at drafting time (current project-level authority: DEV-决策-032 D32-3 on `main`): Vue 3 is the primary and sole planned frontend direction for HCI-01 Goal-chat.**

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

The previous V0.4 text remains immutable historical evidence. 本文起草时曾自称前端方向的 current authority，但从未进入 `main`，现已被 `main` 的 DEV-决策-032 D32-3（及 DEV-决策-031）取代，不再是权威依据。All domain rules—including Discussion ownership, explicit references, branch pointers, final conclusion, abolition, Output ownership, naming confirmation, and GoalDiscussion team boundaries—remain as accepted in V0.4.

## 3. Related DEV-TASK-174 decisions

- **U-5:** preserve and map existing Alpha/local GoalChat data (Option A); inventory and back up before migration; every legacy `inactive` Subject requires explicit row-by-row Owner disposition; unresolved or invalidly authorized rows block migration.
- **U-6:** Alpha provides no explicit context-reference removal API or UI; references persist once created.
- Closing a triage batch blocks new triage entries but leaves already committed decisions valid; revoking the underlying Owner authorization invalidates affected decisions.

The detailed decision and authorization boundary are recorded in the linked Owner Decision Addendum（非 canonical 历史记录）；当前项目级权威记录为 `main` 上的 [DEV-决策-032](../开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)。

## 4. Implementation boundary

This amendment is design-only. It does not activate DEV-TASK-176/177 or authorize source changes, database migration, row-level triage, merge, release, deployment, or repository cleanup. DEV-TASK-175 is paused/suspended under DEV-决策-031; this amendment does not resume or retarget it.

> **当前状态注（仅事实同步）**：起草时 DEV-TASK-176/177 尚未登记；当前 DEV-TASK-176（Backend）已由 Owner 另行登记并激活，DEV-TASK-177（Vue 3 Frontend）已登记为 Proposed / Not Authorized。本历史草案不激活、不变更任何任务状态。

## 5. Verification basis

Repository inspection on 2026-12-27（历史记录）：

- `Idevance/ai-pm-frontend/README.md`, blob `788e4f1077a5506ffa9c99162dbe0d5e57ede9f6`: identifies the repository as the independent Vue 3 frontend and its source of truth.
- `Idevance/ai-pm-frontend/package.json`, blob `88015a8aa3b397adbdb0ee4442a93df9980337f2`: declares Vue 3, Vite, Vue Router, Pinia, VueUse, Reka UI, Vitest, and the relevant scripts（历史快照；当前基线以 `ai-pm-frontend` 开工时重新核验的 main 为准）。
- Exact branch head and working-tree baseline must be rechecked when a future implementation task is registered.
