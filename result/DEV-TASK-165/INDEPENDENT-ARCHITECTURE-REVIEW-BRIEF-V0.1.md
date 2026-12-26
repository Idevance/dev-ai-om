# DEV-TASK-165 Independent Architecture Review Brief V0.1

- Review type: **INDEPENDENT ARCHITECTURE REVIEW**
- Review status: **NOT DISPATCHED / NOT RUN**
- Candidate date: 2026-12-26
- Governance: DEV-TASK-165 / Issue #54
- Review baseline: Idevance/dev-ai-om main@8850ee02813f92e73c9d1e11e63971e5ca0cf6f3
- Reviewer constraint: The reviewer must not be the author/coordinator who produced the candidate documents.

## 1. Purpose

Independently assess whether the DEV-TASK-165 React architecture candidate is complete, internally consistent, compatible with accepted product/UX decisions and grounded in current source/protocol evidence.

This is a review brief only. It does not dispatch a reviewer, grant implementation authorization, accept the architecture or authorize PR merge/deployment.

## 2. Exact candidate artifacts

Review the exact blobs below. If any file changes, stop and request a refreshed review baseline.

| Artifact | Path | Blob SHA |
|---|---|---|
| Architecture | result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md | 5662ed4d4e9615373531df71ec9faa7ce0f5ec36 |
| Ecosystem matrix | result/DEV-TASK-165/REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md | e9bb51b2ce26727a2d6fc57986b77338750d72f5 |
| Interaction Runtime | result/DEV-TASK-165/AI-INTERACTION-RUNTIME-DESIGN-V0.1.md | feb45f6bdebdd987c1c7a5870a1f158759f27550 |
| Vue-to-React mapping | result/DEV-TASK-165/OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md | 7c33640e19e9ad8c2cc1346452438952e072b7b7 |
| Migration plan | result/DEV-TASK-165/INCREMENTAL-MIGRATION-PLAN-V0.1.md | e9eb356da9ed72ec7f5d9c01603b562dc599be49 |

## 3. Mandatory source inputs

The reviewer must read current authoritative sources, not rely solely on this brief:

1. DEV-TASK-165 task contract and DEV-TASK-165 result archive.
2. DEV-决策-020 (accepted Product-centric four-area IA).
3. DEV-TASK-166 React-native interaction model V0.2, wireframes V0.2, state matrix V0.1, API Capability Map V0.1, Independent UX Review Brief and Coordinator Preflight.
4. HCI-01 Goal-chat 1.0 Alpha UI/domain constraints and DEV-决策-024.
5. DEV-决策-023 and DEV-TASK-141 Human Attention authorization/read-model constraints.
6. dev-ai-om AGENTS.md, docs/认知/README.md, docs/认知/加载-策略.md, KB.md, 产品-认知.md, ProjC baseline and KB/PC/ProjC independent rewrite baseline.
7. protocol/README.md, protocol/catalog/README.md, IVP-AI-PM-HTTP-001 and relevant approved protocols.
8. Technical Decision Baseline Register TB-015 and TB-016; current pc-platform shared capability entries, especially user-label, Vditor, gateway, IAM and protocol-first.
9. Current ai-pm master source for Goal-chat routes, Human Attention, Execution read surfaces, Resources and all eight Response Envelope types.
10. Current ai-pm-frontend main source plus ADR-FE-001, FSR spec and FSR current-state audit.
11. Current frontend PR #7 and DEV-TASK-167 Issue #56, distinguishing Draft PR evidence from mainline/accepted architecture.

## 4. Review questions

### A. Product / UX consistency
- Does the architecture preserve the accepted four-area IA and Product Overview default?
- Does it correctly avoid a global persistent Chat rail while preserving Goal-chat internal Conversation + Subject Workspace two-region layout?
- Are Root/Child Subject semantics, MainConversation sharing, fork visibility, SourceSubjectId and explicit Subject switching preserved?
- Are mobile, accessibility, deep-link and detail-route constraints complete?

### B. Domain / API correctness
- Are Goal-chat, Human Attention, Execution and Resources mapped without inventing backend capabilities?
- Are Task, Run, waiting, Agent, delivery and acceptance states kept distinct?
- Does the architecture respect OwnerScope, tenant isolation, role-gated replies and nullable deadlines?
- Does it distinguish current Project Knowledge/Cognition/Project Goal APIs from future independent KB/PC/ProjC services?
- Does it preserve all eight Envelope kinds and the message-scoped metadata boundary?

### C. Runtime correctness
- Is the REST-first Goal-chat design safe with no verified generation SSE/WebSocket route?
- Are idempotency, timeout ambiguity, replay, ordering, late responses, Subject isolation and reconnect recovery sufficiently specified?
- Does it avoid conflating GoalChat lifecycle cancel with per-generation cancel?
- Are Tool Calling display and execution authorization separated?
- Are unknown/malformed Envelope/event versions fail-closed?

### D. Security / authorization
- Are server-side authorization, Human Gate, default-deny and audit authority preserved?
- Can any UI state or Envelope card accidentally imply permission?
- Are browser token/secret persistence, tenant switching and cache isolation addressed?
- Is Standalone simulation clearly separated from real side effects?

### E. Technology decisions
- Are React Router, TanStack Query, React Aria, Vditor, Vitest, Testing Library and Playwright justified for this product?
- Are package versions and maintenance status evidence-backed as of the review date?
- Is the absence of a global client store and AI SDK justified?
- Is the Zod/runtime schema boundary clear enough to avoid a second DTO authority?
- Are dependency costs, compatibility and upgrade policy credible?

### F. Shared capability and migration
- Does TB-016 reuse/exception handling comply with current catalog states?
- Does the user-label Vue-only provider correctly block duplicate React resolver work?
- Are old Vue FSR principles separated from Pinia/Vue implementation details?
- Is the parallel deployment, route cutover, rollback and Vue retirement gate sufficiently safe?
- Is the proposed first slice (read-only Human Attention Inbox) the best low-risk proof of architecture?

## 5. Findings format

For each finding include:
- ID (R-01, R-02, ...);
- severity: BLOCKER / MAJOR / MINOR / NOTE;
- exact candidate file and section;
- source evidence and precise citation;
- why it matters;
- required correction or rationale for no change.

Provide:
1. Executive verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / FAIL.
2. Count by severity.
3. Findings with exact evidence.
4. Cross-document consistency check.
5. Source-baseline freshness statement.
6. Explicit statement whether the review is independent of the candidate author.
7. Exact reviewed blob SHAs.

No source implementation, dependency changes, API/protocol changes, PR merge or deployment are part of this review.

## 6. Acceptance gate

- BLOCKER or MAJOR findings must be corrected and independently rechecked.
- MINOR/NOTE dispositions must be recorded.
- DEV-TASK-166 independent UX review remains a separate gate; this architecture review cannot substitute for it.
- Only after both review tracks close should the candidate be submitted to the Owner for acceptance.
- Owner acceptance is still not implementation authorization; future implementation scope must be covered by its own authorized Task.

---
This brief is prepared for handoff. No independent reviewer has been dispatched or has issued a verdict.
