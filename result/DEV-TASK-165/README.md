# DEV-TASK-165 — Result Archive

**Status:** Ready / Authorized — P0 architecture design only  
**Governance:** [DEV-TASK-165](../../docs/开发/任务/DEV-TASK-165-React前端架构与迁移设计.md) · [Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)

## 1. Scope of this archive

This archive begins with the coordinator's source-baseline audit and handoff. It is **not** the completed React architecture design. The design team must produce the architecture candidate, ecosystem selection matrix, Interaction Runtime model, migration plan and implementation breakdown under DEV-TASK-165.

No implementation repository has been modified. No React source, dependencies, build configuration, API, schema, protocol, deployment or existing Vue production entry has been changed.

## 2. Pinned source baselines

| Repository | Ref / SHA | Verified facts |
|---|---|---|
| `Idevance/frontend` | `main`, empty repository | Private; default branch main; size 0; no initial commit or source files |
| `Idevance/ai-pm-frontend` | `main@0d314bfbf97491f30b6f740fa915785c638d4109` | Current Vue 3 frontend; package manifest includes Vue 3.5.35, Pinia 3.0.4, Vue Router 5.1, Vite 8.0.10, TypeScript 6.0.3, Vitest 2.1.9, pnpm 11.29.1; CI workflow is paused per README |
| `Idevance/ai-pm` | `master@0c4157dfd75345ffd0945e98ca2953529497b68d` | Backend/API authority; AI Response Envelope implementation at `crates/pm-application/src/ai_interaction_envelope.rs` |
| `Idevance/dev-ai-om` | initial task base `785e4f39b0d2f3de9bf847e9b154027d0e4128a2` | Central product/system architecture, Owner decisions, governance and protocol authority |
| `Idevance/pc-platform` | `main@5c623372496fa97e7eebe88aea4297ef202d4ab3` | Shared capability catalog with 15 registered entries in `INDEX.md` |

## 3. Architecture inputs already identified

- **Product-centric IA:** DEV-TASK-139 V0.2, blob `23bbce150cb7617e16231e6ca7d8d9883fb1bf9a`, accepted through DEV-决策-020. Four primary areas: Goal-chat, Harness Inbox, Execution, Resources. This IA is an input, not a design target to reopen.
- **Human Attention:** DEV-TASK-141 / DEV-决策-023. The design must preserve the approved aggregation/read and authorization boundaries.
- **Goal-chat:** HCI-01 1.0 Alpha and DEV-决策-024. Goal-chat retains its own domain model and context-derived OwnerScope; do not reuse old `ai_conversations` semantics by name alone.
- **FSR:** old frontend ADR-FE-001 is Accepted within the scope of `ai-pm-frontend`; its framework-independent ideas (Provider contracts, explicit Standalone/Connected/Degraded modes, deterministic scenarios, server authority) require evaluation for React. Vue SFC, Pinia and Vue Router decisions are not automatically portable.
- **AI Response Envelope:** eight existing response types are an established display contract. They are not a generic business-command engine and do not grant permissions.
- **Human Gate:** AI may prepare/propose; protected formal approval remains an authorized human action and server-side enforcement. Unknown writes fail closed.

## 4. Shared capability catalog pre-check (TB-016)

The catalog was reachable and read at `Idevance/pc-platform/main@5c623372`.

| Entry | Status / constraint | Initial relevance to React |
|---|---|---|
| `cap-e0729d5b` User Display Name Component | available / prefer_reuse | Existing implementation is a Vue component and consumes PM `principal_id`; design team must determine a compliant cross-framework reuse path. Do not silently build a competing implementation. |
| `cap-6d5f41aa` Markdown Rendering | available / optional | Vditor is an available optional package; assess reuse and integration cost. |
| `cap-90d6c534` Cross-program Protocol First | available / mandatory | Must be followed for all cross-repository/service communication. |
| `cap-46c5a873` API Gateway | available / prefer_reuse | Use documented provider route/contracts; deployment URLs remain environment configuration. |
| `cap-d4a62b08` User and Identity | available / prefer_reuse | Identity/display-name authority; distinguish IAM user IDs from PM principal IDs. |

No catalog entry specifically establishes a React component library or a React AI Interaction Runtime. The design team must record the exact entries checked and the reuse/adaptation decision. If the Vue-only user-label implementation cannot be consumed by React without creating a duplicate, raise the TB-016 clarification/follow-up rather than silently bypassing it.

## 5. Current delivery state

- [x] Governance issue #54 created.
- [x] DEV-TASK-165 created and marked Ready / Authorized for P0 design/documentation only.
- [x] Task Register updated.
- [x] Status Board updated under Ready / authorized, not yet executing.
- [x] Project repository registry updated with the new empty React repository.
- [ ] React architecture candidate delivered.
- [ ] Independent architecture review completed.
- [ ] Owner design acceptance recorded.

## 6. Next step

Dispatch the task using [DISPATCH-PROMPT.md](DISPATCH-PROMPT.md). The executor must verify the exact source heads again before work and stop if any pinned baseline has materially changed.


## 7. Interaction design dependency

DEV-TASK-166 has now delivered a React-native interaction candidate V0.2, core screen wireframes V0.2 and interaction state matrix V0.1. DEV-TASK-165 must treat these as the current UX input and explicitly reconcile its Shell/Router/Interaction Runtime design with them. Key distinction: no application-wide persistent AI Chat rail, while Goal-chat itself retains HCI-01's internal Conversation + Subject Workspace two-region layout after Root Subject confirmation. The interaction design remains a candidate, not an Owner-accepted final spec.
