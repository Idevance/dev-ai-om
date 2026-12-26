# DEV-TASK-166 Independent UX Review — Reviewer Brief V0.2

- Date: 2026-12-26
- Status: **REVIEW REQUEST / NOT A REVIEW RESULT**
- Review type: Independent UX / product interaction review
- Task: DEV-TASK-166 / Issue #55
- Reviewer requirement: reviewer must not have authored the candidate documents, the OwnerScope reconciliation proposal, or the coordinator preflight/revision. The coordinator is not the independent reviewer.

## 1. Review mandate

Review the revised DEV-TASK-166 design candidate against the exact source pins below, accepted Owner decisions, HCI-01, API capability evidence and user journeys. Be critical. Do not implement, edit candidate documents, modify application source, or infer implementation authorization.

The prior V0.1 brief is superseded for Shell instructions. In particular, its request to challenge/remove the persistent Chat rail is obsolete and conflicts with OD-03=A. Do not reuse that obsolete instruction.

## 2. Exact candidate and authority pins

| Source | Exact blob / commit | Authority |
|---|---|---|
| React-native interaction model V0.2 | `a29d676144fa2e0b31b2b69062777059fe9f444e` | Current UX candidate |
| Core page wireframes V0.2 | `b2a33375ba934b52e9ad07b37d9ab2024110612f` | Current UX candidate |
| Interaction state matrix V0.1 | `fdf7d3b30a78476c28e558090448942dcb7e9569` | Current UX candidate |
| API Capability Map V0.1 | `24f7133c32e7b5b364c9349f5765790bd7ba852e` | Read-model / API evidence |
| Owner Decision Record V0.1 | `955ef718f39ad1948c2c5f94865f8598e2aaed74` | Binding Owner decisions OD-01…OD-04 |
| Owner-confirmed V1 Shell | `daf726de368803e78968a49a985f36575af54237` | Binding product/UI baseline |
| Accepted Product-centric IA V0.2 | `23bbce150cb7617e16231e6ca7d8d9883fb1bf9a` | Binding product IA |
| HCI-01 Goal-chat UI V1.0 | `c56d8ede2666d95c8efbadb3ddf113c2fd09b99d` | Binding Goal-chat interaction baseline |
| OwnerScope reconciliation proposal | `2771d550e9d76216b89da29efe325847df7692c4` | Coordinator proposal, not Owner-accepted |
| DEV-TASK-165 architecture candidate V0.1 | `5662ed4d4e9615373531df71ec9faa7ce0f5ec36` | Unaccepted architecture candidate; consistency input only |
| DEV-TASK-165 archive README | `a05ecf5814e04334f2bec53a90e1ab0aec391b9e` | Unaccepted architecture-track status/context |

Backend source for OwnerScope claims: `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`. Re-fetch the source at this pin before relying on it. It models Goal-chat OwnerScope as mutually exclusive Project or Product and validates access according to the persisted scope. Do not infer a Product↔Project ownership relation.

## 3. Binding decisions and non-negotiable constraints

1. **OD-03=A:** React retains the Owner-confirmed V1 Shell, including persistent Project-bound AI Chat. The V1 Shell has Navigation, Main Area, AI Chat (Project-bound), and Context Panel. Focus Mode temporarily expands Main Area and must restore state. The four Shell regions are not additional product IA navigation items.
2. **V1 Project-bound Chat:** Global AI is a Project selector. The user explicitly selects a Project, then creates or resumes that Project's Conversation. Project switch must not transfer/mix Conversation, Context, Sources, Results, Actions or History. No unbound Conversation.
3. **Product-centric IA:** Product Overview is default; four product areas are Goal-chat, Harness Inbox, Execution and Resources; Settings is separate; Project is a filter/group/drill-down dimension, not the default Product entry.
4. **Goal-chat remains its own domain:** Do not conflate Goal-chat with legacy ai_conversations / old InteractionEnvelope semantics.
5. **HCI-01:** Goal-chat initial state is Conversation-only. After Root Subject confirmation, show Goal Header and Subject Workspace (Overview / Domain Context / Outputs). Preserve Subject tree, fork isolation, explicit creation confirmation and explicit post-create switch choice. Keep Conversation/input/Workspace synchronized.
6. **Human Gate and backend authority:** visibility is not reply permission; protected writes require exact server authorization and human action. No client-inferred permission.
7. **No unsupported capability claims:** no unverified Goal-chat streaming, per-generation cancel, fake progress, invented deadlines, fake Product-wide Execution timeline, or Resources provider connectivity.
8. **No implementation or acceptance by implication:** this is design review only. No source/API/schema/protocol/dependency/config/deployment/Vue changes, no PR merge, no Owner acceptance.

## 4. Critical cross-task consistency issue to assess explicitly

The DEV-TASK-165 architecture candidate V0.1 and its README currently state **“No global persistent Chat rail”** and “light navigation + single main canvas.” Those are unaccepted architecture-candidate statements and directly conflict with binding OD-03=A / V1 Shell.

The revised DEV-TASK-166 UX candidate restores the V1 four-region Shell. The coordinator proposal maps:
- Project-owned Goal-chat → V1 persistent Project-bound AI Chat.
- Product-owned Goal-chat → Product Goal-chat in Main Area.
- Product and Project Goal-chat remain distinct Goal-chat aggregates with isolated Subject/history/context/permissions; no inferred Product↔Project ownership, transfer or merge.

This mapping is a coordinator proposal, not Owner acceptance. Assess whether the proposal is coherent with the pinned backend OwnerScope contract and the user mental model. Do not silently resolve the cross-task architecture contradiction. Record it as a joint DEV-TASK-165 / DEV-TASK-166 consistency finding if still open, and state what evidence or Owner adjudication is required.

## 5. Review objectives

1. Verify Product-centric IA and the distinction between product navigation and the four-region V1 Shell.
2. Verify Project-bound AI Chat behavior, explicit Project selection, isolation on Project switch, Context Panel tabs and History Drawer.
3. Verify Product-owned vs Project-owned Goal-chat placement, labels, navigation, route context and mental-model clarity. Confirm no fake ownership inference or cross-scope data mixing.
4. Verify HCI-01 Goal-chat initial / Root / Child / creation / Workspace states and fork isolation.
5. Verify Goal-chat request submission, response rendering, execution recovery, idempotency, 403/409/unknown and all eight Envelope types including Artifact. Unknown/malformed Envelope must fail closed.
6. Verify Harness Inbox: Human Attention read projection, trusted-human channel, visibility≠reply permission, role-gated approval, nullable server deadline, 120-second rule where applicable, waiting-since not deadline, idempotency and failure states.
7. Verify Execution: Product-owned Task / Product-rooted WorkPackage, Task and Run separate, project-scoped events not synthesized into a false Product-wide timeline.
8. Verify Resources: formal D20-3 target KB / PC / ProjC read-only separately from current Project Knowledge / Project Goal / Cognition read surfaces. Do not assume three connected providers.
9. Verify responsive behavior at 1440 / 1280 / 1024 and narrow mobile, Focus Mode, collapse/restore, no horizontal overflow, state preservation, keyboard, focus, screen-reader semantics and reduced motion.
10. Verify end-to-end journeys, deep links, refresh/reconnect, loading/empty/unavailable/degraded/forbidden/conflict/unknown states and truthful user feedback.
11. Verify consistency with DEV-TASK-165 without treating its unaccepted candidate as authority over OD-03. Explicitly identify remaining architecture/UX contradictions.
12. Confirm no implementation authorization or Owner acceptance is inferred.

## 6. Required report

Create `result/DEV-TASK-166/independent-review/UX-REVIEW-V0.2.md`.

Include:
- Reviewer identity and independence statement; list any prior participation that could compromise independence.
- Exact re-fetched blob SHAs / repository refs actually reviewed.
- Overall verdict: PASS / PASS WITH CONDITIONS / REVISE / BLOCK.
- Findings with ID, severity (BLOCKER / MAJOR / MINOR / NOTE), exact evidence, user impact, required remediation and owner (UX / architecture / backend / Owner decision).
- Separate results for all 12 objectives above.
- Explicit page/state coverage matrix for every supplied wireframe and state-matrix group.
- Accessibility and responsive assessment with concrete viewport/interaction evidence; do not claim hands-on browser tests if not performed.
- Prioritized remediation list and unresolved Owner questions.
- A clear statement that the report is independent and that review PASS does not itself equal Owner acceptance or implementation authorization.

The reviewer may recommend edits but must not apply them. No implementation task may be created from this review without separate authorization.

## 7. Current known status

- Previous coordinator review found UX-01 MAJOR: V0.2 removed the V1 persistent Project-bound Chat. That finding has been addressed in the revised candidate, but is not independently closed.
- OwnerScope reconciliation is recorded as a coordinator proposal only.
- DEV-TASK-165 architecture candidate still contains the contradictory no-global-Chat statement; its architecture review/Owner acceptance remains open.
- DEV-TASK-166 independent UX review and Owner acceptance remain open.
- PR #7 remains Draft; no merge.
