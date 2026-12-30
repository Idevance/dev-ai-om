# DEV-TASK-166 — Result Archive

**Status:** In Progress / Authorized — React-native interaction model V0.2, page wireframes V0.2, state matrix V0.1 and API capability audit delivered; 2026-12-27 Owner AI Chat Scope clarification synced into the design candidates; independent UX review and Owner acceptance pending  
**Governance:** [DEV-TASK-166](../../docs/开发/任务/DEV-TASK-166-React前端交互设计.md) · [Issue #55](https://github.com/Idevance/dev-ai-om/issues/55)  
**Project:** [Idevance/frontend](https://github.com/Idevance/frontend) · [Project profile](../../docs/开发/项目/frontend-react.md)

## Scope

This archive is for the React frontend's product interaction design. It is intentionally separate from DEV-TASK-165, which owns technical architecture, React ecosystem selection, Interaction Runtime architecture and Vue migration strategy.

The interaction design may proceed in parallel with DEV-TASK-165, but must record technical assumptions and reconcile them against the accepted architecture before final UX acceptance. Owner has delegated interaction design decisions and explicitly stated that React need not copy the Vue frontend. V0.2 is the current layout/design direction; V0.1 shell and wireframes are historical/superseded. Per OD-03=A and the Owner clarification of 2026-12-27 ([Issue #55 comment](https://github.com/Idevance/dev-ai-om/issues/55#issuecomment-8106362634)), the V1 four-region Shell is retained with a persistent, independent AI Chat entry whose conversations carry exactly one immutable Scope — a Product or an independent (Product-free) Project; history conversations permanently keep their original Scope; AI Chat is not Goal-chat Discussion, and Goal-chat keeps its internal Conversation + Subject Workspace layout and all existing interaction rules unchanged.

## Fixed product constraints

- Product Overview is the default entry.
- Four areas: Goal-chat, Harness Inbox, Execution, Resources.
- Project is a filter/group/drill-down dimension.
- Resources are initially read-only.
- Goal-chat keeps its independent domain semantics.
- AI Chat is a persistent independent entry in the V1 Shell, distinct from Goal-chat Discussion; each AI Chat conversation carries exactly one immutable Scope — a Product or an independent (Product-free) Project; Product-owned Projects are not selectable as standalone Project Scopes; Product-bound chats may discuss Projects under that Product; history conversations permanently keep their original Scope (Owner clarification, 2026-12-27).
- Server-side authorization and Human Gate remain authoritative.
- Existing Vue frontend remains in service until React is accepted and migration gates are passed.

## Current design candidates and audits

- [React 前端交互设计候选 V0.1](../../docs/设计/React前端交互设计候选-V0.1.md) — first product-interaction draft; revised against verified API facts; not independently reviewed or Owner-accepted.
- [API Capability Map V0.1](API-CAPABILITY-MAP-V0.1.md) — direct source audit of Goal-chat, Human Attention, Execution, Product-owned Task / WorkPackage, Response Envelope, and current Project Knowledge / Cognition / Project Goal reads; explicitly reconciled with D20-3 Resources target and D20-6 deadline rule.
- [React 前端原生交互模型与体验方向 V0.2](../../docs/设计/React前端原生交互模型与体验方向-V0.2.md) — current design direction; React-native interaction model, no Vue layout cloning; V1 four-region Shell with persistent independent AI Chat (Product / independent Project scope rules per Owner 2026-12-27).
- [React 前端核心页面线框与交互说明 V0.2](../../docs/设计/React前端核心页面线框与交互说明-V0.2.md) — current page-level wireframes and responsive behavior.
- [交互状态矩阵 V0.1](INTERACTION-STATE-MATRIX-V0.1.md) — success/failure/permission/state behavior across areas.
- [Owner-confirmed Subject Workspace & Domain Object UX Decisions V0.1](OWNER-CONFIRMED-SUBJECT-WORKSPACE-AND-DOMAIN-OBJECT-UX-DECISIONS-V0.1.md) — 2026-12-27 incremental Owner-confirmed decisions for the Subject list, certainty/solidification, Subject Workspace, UML-style Domain Object graph, read-only detail modal, Properties/Relationships/Allowed Rules/Forbidden Rules. Design input only; backend lifecycle and implementation remain out of scope.
- [React 前端核心页面线框 V0.1](../../docs/设计/React前端核心页面线框-V0.1.md) — historical first-pass wireframes; layout superseded.
- [Owner-confirmed HCI-01 Goal-chat UI specification](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) — required internal Goal-chat interaction behavior.

- [Coordinator Preflight Review V0.1](COORDINATOR-PREFLIGHT-REVIEW-V0.1.md) — internal consistency check only, not independent UX review.

## Deliverable index

- Interaction Design Brief
- Information Architecture & Navigation
- End-to-end User Flows
- Key Screen Wireframes
- Interaction State Matrix
- Response Presentation Specification
- Accessibility & Responsive Rules
- Independent UX review package

No implementation repository has been modified. This archive does not authorize React source, dependency, configuration, API, protocol, deployment or Vue production-entry changes.
