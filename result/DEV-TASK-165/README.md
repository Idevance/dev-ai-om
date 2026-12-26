# DEV-TASK-165 — Result Archive

**Status:** In Progress / Authorized — source audit and architecture design only  
**Governance:** [DEV-TASK-165](../../docs/开发/任务/DEV-TASK-165-React前端架构与迁移设计.md) · [Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)

## 1. Scope and current result

The source-baseline audit and first architecture candidate package are delivered. This archive is **not** an accepted architecture: independent architecture review and Owner acceptance remain open.

No source code, dependency, API, schema, protocol, deployment or production route was modified by DEV-TASK-165. The separately authorized DEV-TASK-167 App Shell implementation remains in its own PR and review gates.

## 2. Current source baselines

| Repository | Current ref / SHA | Evidence status |
|---|---|---|
| Idevance/dev-ai-om | main@0fdc63939f8dd8f1b9e8de733515eb6d6f1f8224 before this archive update; subsequent task-doc commits recorded in GitHub history | Governance and accepted product decisions |
| Idevance/frontend | main@1943af3de255cc8d052484d6cfa2ec4a38880a7e | README-only main; App Shell exists in Draft PR #7, not merged |
| Idevance/frontend PR #7 | Draft, branch feat/dev-task-167-app-shell-release-candidate, HEAD 4182394dd457aabf7ac0ce89745a38639c5024da | CI runs 51928096855 and 51928100367 passed; visual review, independent code review and Owner acceptance pending |
| Idevance/ai-pm-frontend | main@0d314bfbf97491f30b6f740fa915785c638d4109 | Vue source and FSR evidence |
| Idevance/ai-pm | master@0c4157dfd75345ffd0945e98ca2953529497b68d | Backend/API/authorization/Envelope authority |
| Idevance/congition | main@f8b748b2f7d07122db90796da9021b016a9e2cf8 | Cognition rewrite context; not a current browser API |
| Idevance/pc-platform | main@5c623372496fa97e7eebe88aea4297ef202d4ab3 | TB-016 shared capability catalog |

Earlier DEV-TASK-165 baselines that described the new repository as empty and dev-ai-om at 785e4f39 are superseded. The frontend main branch is still README-only; PR #7 is the current App Shell candidate.

## 3. Architecture input reconciliation

- **Product-centric IA:** DEV-决策-020 is accepted. Four areas remain Goal-chat, Harness Inbox, Execution and Resources; Product Overview is default; Settings is separate.
- **React-native UX:** DEV-TASK-166 V0.2 interaction model and wireframes plus state matrix V0.1 are treated as current design inputs. No global persistent Chat rail; Goal-chat retains its internal Conversation + Subject Workspace two-region model.
- **Goal-chat:** independent domain model; do not reuse legacy ai_conversations semantics. Subject creation/selection, fork isolation and SourceSubjectId ownership remain server-governed.
- **Human Gate:** visibility does not imply reply permission. Approval/write actions require exact backend authorization and confirmation.
- **FSR:** reuse provider-contract, explicit Standalone/Connected/Degraded, deterministic-scenario and server-authority principles; do not copy Pinia/Vue implementation or claim the old FSR is complete.
- **Protocol-first:** TB-006 / capability cap-90d6c534 is mandatory for cross-repository/service communication.
- **TB-015:** rich details require stable, independently addressable URLs.
- **TB-016:** capability reuse decisions are recorded in the selection matrix. In particular, user-label is available/prefer_reuse but Vue-only today; React must not create a competing resolver.

## 4. Delivered candidate documents

| Artifact | Purpose | Status |
|---|---|---|
| [React Frontend Architecture Design V0.1](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) | Modular React architecture, feature boundaries, state ownership, security, test strategy and first-slice recommendation | Candidate |
| [React Ecosystem Selection Matrix V0.1](REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md) | Evidence-backed dependency recommendations and TB-016 reuse decisions | Candidate |
| [AI Interaction Runtime Design V0.1](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) | Message lifecycle, idempotency, ordering, reconnect, Envelope, Tool Calling and Human Gate boundaries | Candidate |
| [Old-to-New Architecture Mapping V0.1](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) | Vue/Pinia/FSR/API current-state mapping to React-native target | Candidate |
| [Incremental Migration Plan V0.1](INCREMENTAL-MIGRATION-PLAN-V0.1.md) | Parallel operation, slices, rollback and Vue retirement gates | Candidate |
| [Independent Architecture Review Brief V0.1](INDEPENDENT-ARCHITECTURE-REVIEW-BRIEF-V0.1.md) | Exact blob set and independent review checklist for external reviewer | Prepared; not dispatched |

## 5. Critical findings

1. Goal-chat message submission returns a Message and Execution reference, but the current Goal-chat router has no generation SSE/WebSocket subscription route. The global audit SSE is not a Goal-chat stream. Per-generation cancel is not established; GoalChat lifecycle cancel is not generation cancel.
2. The API inventory IVP-AI-PM-HTTP-001 is not yet a complete route-level OpenAPI contract. Connected integration must consume backend-owned contracts and respect protocol-first.
3. Human Attention is a read projection. Approval response can be role-gated; deadline_at may be null. Do not invent reply permission or countdowns.
4. Execution facts remain Project-scoped in important read surfaces. Do not merge unrelated Project Run events into a false Product-wide consistent snapshot.
5. Resources is read-only initially. Project Knowledge, Project Goal and Cognition reads must not be described as complete independent KB/PC/ProjC services.
6. user-label (cap-e0729d5b) is available/prefer_reuse but its current implementation is Vue-only and keyed by PM principal_id. React person-name rendering needs an approved cross-framework reuse path or authoritative name hint.
7. Vditor (cap-6d5f41aa) is optional/available; reuse through a React adapter is recommended after security/accessibility/asset verification.

## 6. Review and acceptance state

- [x] Governance issue #54 and DEV-TASK-165 authorization.
- [x] Current source heads rechecked; stale empty-repository baseline corrected.
- [x] DEV-TASK-166 interaction model, wireframes and state matrix reconciled.
- [x] TB-015 and TB-016 reviewed; shared-capability decisions recorded.
- [x] Architecture, ecosystem, runtime, mapping and migration candidates delivered.
- [x] Independent architecture review brief prepared with exact candidate blob SHAs.
- [ ] Independent architecture review dispatched and completed.
- [ ] BLOCKER / MAJOR findings remediated and independently rechecked.
- [ ] DEV-TASK-166 independent UX review and final architecture/UX joint consistency check.
- [ ] Owner acceptance of the architecture baseline.
- [ ] Any implementation beyond DEV-TASK-167 requires its own explicit Task authorization.

## 7. Next step

Submit the candidate package for an independent architecture review using the exact current blobs. The reviewer must not be the author of this candidate. In parallel, keep DEV-TASK-166 independent UX review as a separate acceptance gate. Do not merge PR #7 or start a connected business slice merely because this candidate exists.

---
All documents in this archive are design candidates until independent review and Owner acceptance.
