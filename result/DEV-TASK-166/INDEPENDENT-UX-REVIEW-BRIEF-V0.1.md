# DEV-TASK-166 Independent UX Review — Reviewer Brief V0.1

You are the independent UX / product interaction reviewer. You did not author the React interaction candidate or the API capability map. Review them against source facts and accepted Owner decisions; do not implement anything.

## Inputs

- [Current React-native interaction model V0.2](../../docs/设计/React前端原生交互模型与体验方向-V0.2.md)\n- [Historical interaction candidate V0.1](../../docs/设计/React前端交互设计候选-V0.1.md) — source audit only; its layout is superseded
- [Historical core page wireframes V0.1](../../docs/设计/React前端核心页面线框-V0.1.md) — superseded layout
- [API capability map V0.1](API-CAPABILITY-MAP-V0.1.md)
- [Accepted Product-centric IA V0.2](../../docs/设计/Product-centric前端信息架构-设计候选-V0.2.md)
- [Project registry](../../docs/开发/项目/frontend-react.md)
- [DEV-TASK-166 contract](../../docs/开发/任务/DEV-TASK-166-React前端交互设计.md)

Backend source baseline: `Idevance/ai-pm` main @ `0c4157dfd75345ffd0945e98ca2953529497b68d`.

## Review objectives\n\nReview V0.2 as the current design proposal. Also review the new [Core Screen Wireframes V0.2](../../docs/设计/React前端核心页面线框与交互说明-V0.2.md) and [Interaction State Matrix V0.1](INTERACTION-STATE-MATRIX-V0.1.md), including failure paths and server-authoritative confirmation points. Also compare Goal-chat behavior against the Owner-confirmed [HCI-01 Goal-chat UI interaction specification V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md): initial Conversation-only state; Goal Header after first Subject confirmation; Subject Workspace tabs (Overview / Domain Context / Outputs); Subject tree and fork isolation; user-confirmed creation followed by explicit switch choice; synchronized Conversation/input/Workspace state. The application-level no-persistent-Chat decision must not be misread as removing the accepted Goal-chat-internal Subject Workspace. Do not assess whether it matches the old Vue frontend. Specifically challenge the decision to use a light navigation + single main canvas, remove the persistent AI Chat rail, and keep Goal-chat as a full workspace. Preserve formal accepted decisions (DEV-决策-020 four-area IA and Product Overview default) unless reporting a formal contradiction; do not silently override them. Check the D20-3 Resources target (KB / PC / ProjC read-only) separately from current backend availability. Verify deadline semantics against the accepted 120-second intervention rule and per-item server deadlines; approvals and waiting items must not inherit an invented countdown.

1. Verify information architecture: Product Overview default; Goal-chat / Harness Inbox / Execution / Resources as four product areas; Product Settings separate; Project as filter/drill-down.
2. Verify Shell distinction: product IA vs persistent AI Chat / context surfaces. No accidental fifth top-level nav; no blind reuse of old fixed 4-column dimensions.
3. Review Goal-chat flows against independent GoalChat / Subject / Message / Goal / Output / Handoff semantics. Flag assumptions about Subject creation/selection, streaming, cancellation, attachment, and execution recovery not backed by current contracts.
4. Review Inbox carefully: Product/Tenant Human Attention is a read projection; visibility ≠ reply permission; trusted-human channel; approval role gate; deadline nullable; waiting since is not deadline; response idempotency and 403/409 states.
5. Review Execution: Product-owned Task / Product-rooted WorkPackage; Task and Run separate; project-scoped event streams are not Product-wide consistent timeline; no client-side synthetic aggregation.
6. Review Resources against both formal product intent and current source: D20-3 retains KB / PC / ProjC as the accepted read-only Resources target; current implementation provides Project Knowledge document list/body/search/references/index-state, Project Goal and Cognition overview/knowledge. Verify the proposed UI keeps these distinct and does not assume three live providers.
7. Review all eight Response Envelope types including Artifact, invalid payload fail-closed and distinction between display status and business state.
8. Review accessibility, responsive layout, keyboard/focus, loading/empty/unavailable/degraded/error states, deep links, and user comprehension.
9. Identify missing critical user journeys, excessive cognitive load, duplicate concepts, inconsistent naming, and any UI that suggests a write action without a confirmed server capability.
10. Confirm no implementation authorization is inferred.

## Required output

Create a review report under `result/DEV-TASK-166/independent-review/UX-REVIEW-V0.1.md` with:

- Exact source/document commits reviewed (re-fetch and record current HEADs).
- Overall verdict: PASS / PASS WITH CONDITIONS / REVISE / BLOCK.
- Findings table with ID, severity (BLOCKER / MAJOR / MINOR / NOTE), evidence, user impact, and required remediation.
- Separate assessment for each of the 10 objectives above.
- Explicit check of each wireframe/page state.
- Prioritized remediation list.
- Any questions requiring Owner decision (do not make decisions on Owner's behalf).

Do not modify the candidate, wireframes, application source, API, protocol, dependencies, or deployment. Do not create implementation tasks. The reviewer may propose design edits but must not apply them. This is a read-only independent review.
