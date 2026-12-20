# DEV-TASK-093 — HCI-01 Goal-chat 1.0 Alpha 设计闭环

- Task ID: `DEV-TASK-093`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized — bounded design and documentation only**; no implementation, test-source changes, PR/merge, release or deployment
- Last Updated: `2026-12-20`
- Owner: Idevance Owner
- Execution Links: Design/documentation work only; no implementation dispatch
- Result Directory: `result/DEV-TASK-093/` — create only when durable execution/review artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: No directly applicable ID confirmed; do not infer one
- Source baseline: `Idevance/dev-ai-om@main`, documentation baseline observed 2026-12-20; individual source document revisions are recorded in the HCI-01 design records

## 1. Objective

Close a coherent, minimal and internally consistent HCI-01 Goal-chat design baseline for 1.0 Alpha, so that the product behavior, domain model, interaction execution model and AI-PM/Cognition integration boundary can be reviewed and accepted as one bounded design. The result must preserve the decisions already made in the Goal-chat discussions and avoid introducing unnecessary platform complexity.

## 2. Scope

- Reconcile the current HCI-01 Goal-chat design documents into one authoritative 1.0 Alpha design baseline, retaining supporting contracts where separation is useful.
- Confirm the minimum user-facing lifecycle and interaction loop: natural-language entry, LLM-led clarification, Goal-chat completion/cancellation, Subject/context switching and user-controlled handoff.
- Confirm the minimum domain model and message/Subject visibility rules, including Subject.Parent-based derivation and provenance-preserving references.
- Confirm team collaboration responsibilities and the user/LLM decision boundary.
- Confirm the integration boundary with AI-PM and Cognition: Goal-chat hands off candidate cognition-change material; AI-PM owns formal CUT creation, confirmation, freezing, dispatch and lifecycle; Task authority remains with AI-PM.
- Define a small, testable set of 1.0 Alpha acceptance scenarios and identify only material unresolved decisions.
- Perform cross-document consistency review and record the final design disposition and any conditions.

## 3. Non-goals

- No implementation code, schema migration, database changes, API/RPC/HTTP contract, MCP tool, frontend, runtime Agent or deployment work.
- No adoption of the legacy AI-PM Conversation implementation as Goal-chat's foundation; the design remains independently modeled.
- No generalized workflow engine, rules engine, approval framework, automatic Goal/CUT/Task generation pipeline or complex candidate split/merge algorithm.
- No redesign of AI-PM Task or CUT authority.
- No implementation Task creation or authorization inferred from this Task registration or design acceptance.

## 4. Inputs and constraints

- Current HCI-01 Goal-chat design records in `docs/设计/`, including the independent domain model, message append and Subject visibility contract, independent interaction execution model, team definition, architecture coordination revision, AI-PM/Cognition compatibility review and technical design baseline review.
- `protocol/CUT-PROTOCOL-BASELINE-V1.md`: AI-PM owns formal CUT identity/content lifecycle, user confirmation, freezing, dispatch tracking and Task creation/lifecycle authority; KB/PC/ProjC independently consume CUTs.
- `docs/开发/任务/DEV-TASK-011-对话-至-工作-设计.md`: existing Conversation-to-Work intelligence design is a reference for Task creation distinctions, not a foundation to reuse as Goal-chat implementation.
- 1.0 Alpha simplicity constraint: prefer the smallest complete end-to-end behavior; avoid speculative extension points and premature transport/schema detail.
- User decisions recorded in the HCI-01 discussions are authoritative product input. Distinguish confirmed decisions, team recommendations, assumptions and unresolved matters.

## 5. Deliverables

1. [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) — consolidated draft created; Owner acceptance and independent consistency review pending.
2. A bounded domain/interaction/integration design that is consistent with existing AI-PM Task and CUT authority.
3. A concise acceptance scenario set covering the primary user journey, Subject context isolation/derivation, completion/cancellation, and optional candidate-material handoff.
4. A cross-document consistency review and final disposition, including any conditions or deferred items.
5. A clear statement of what remains outside 1.0 Alpha and what would require a separate Task and explicit authorization.

## 6. Verification baseline

- Source baseline: current `Idevance/dev-ai-om` main at the time of dispatch; exact commit and every source document blob SHA must be recorded before execution.
- Design baseline: inspect the actual current contents of all referenced HCI-01 documents and the CUT protocol; do not rely on prior summaries where exact wording affects authority or lifecycle.
- Coverage: domain identity/ownership; lifecycle and state transitions; message append and visibility; Subject derivation and references; team roles and human decision gates; Goal-chat completion/cancellation; AI-PM candidate intake/CUT boundary; Task authority; Alpha scope and non-goals.
- Exit criteria: no contradictory ownership/lifecycle statements; every material user decision is represented accurately; no unapproved implementation detail is treated as a requirement; acceptance scenarios are observable and bounded; unresolved issues are explicitly listed.
- Baseline provenance: record repository, branch, exact commit SHA, document blob SHAs and verification date at dispatch.

## 7. Acceptance criteria

- [ ] The authoritative 1.0 Alpha design and supporting-document precedence are explicit.
- [ ] Goal-chat, Goal, Subject, MainConversation, candidate cognition-change material, CUT and Task remain semantically distinct.
- [ ] AI-PM ownership of formal CUT and Task lifecycles is consistent across all documents.
- [ ] User-controlled decisions and LLM/team advisory responsibilities are explicit and consistent.
- [ ] The core 1.0 Alpha journey is specified without requiring users to fill structured forms.
- [ ] Subject derivation, message visibility and cross-Subject reference behavior are internally consistent.
- [ ] Completion and cancellation have clear, non-automatic effects; no mandatory CUT or Goal is implied.
- [ ] Acceptance scenarios cover the minimum end-to-end behavior and key boundaries.
- [ ] Non-goals and deferred capabilities are explicit; no implementation, test-source, PR, merge, release or deployment work is performed.
- [ ] Required review disposition and residual unknowns are recorded with evidence.

## 8. Dependencies and risks

- Dependencies: current HCI-01 design documents and `CUT-PROTOCOL-BASELINE-V1.md`; no implementation dependency.
- Risks / blockers:
  - Existing design documents may contain stale or contradictory statements; reconcile against current source text and recorded user decisions.
  - The current HCI-01 design corpus is broader than the desired Alpha; avoid carrying nonessential architecture into the normative baseline.
  - Do not mistake design-document registration or acceptance for implementation authorization.

## 9. Authorization boundary

- Authorized actions: bounded analysis of the current HCI-01 design corpus; design reconciliation and documentation edits in `Idevance/dev-ai-om`; preparation of the Alpha design baseline and acceptance scenarios; cross-document consistency review and recording its disposition.
- Prohibited actions: implementation or test-source changes; schema/database/API/MCP/runtime changes; creating or activating implementation Tasks; PR creation, merge, release, deployment or mutation of shared/production environments.
- Authorization source: Owner's explicit `go` on 2026-12-20, in response to the recommendation to activate this bounded design Task. This authorization covers only the scope and permitted actions listed above.
- Stop conditions: stop and present options if closing the design requires changing an already-approved AI-PM/Cognition contract, altering CUT/Task authority, or expanding beyond the 1.0 Alpha scope.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-20 | Project control session | Registered bounded HCI-01 Goal-chat 1.0 Alpha design-closure proposal | Commit `2781ffa4e88a1796f6409066d9828e4d1a2e5fb8` |
| 2026-12-20 | Owner | Explicitly authorized activation for bounded design/documentation only (`go`); implementation and operational actions remain prohibited | Current conversation; Task activation recorded in `d469a848d05101d678697a654062378c197df6d1` |
| 2026-12-20 | Design control | Created consolidated Alpha design baseline and 12 acceptance scenarios; superseded the stale legacy Conversation reuse recommendation in the compatibility review and coordination document | Baseline commit `877043aefe9be97886cabdaa3b0f9ff1ebbf390a`; compatibility addendum `bba6afd82b7c667836da8c34b114081f00145aca`; coordination correction `2182b8a45d7d571ea2b41872a8de9883f2300f95`; baseline provenance refresh `731130bca0094655455ee0da2fcd98dbaaf3881a` |

## 11. Status log

- 2026-12-20: Created as **Proposed / Not Authorized**; registered only.
- 2026-12-20: Owner explicitly replied `go` to the recommendation to activate bounded design work. Status changed to **In Progress / Authorized (bounded design and documentation only)**. No implementation or operational authority is granted.
- 2026-12-20: Consolidated draft baseline and 12 acceptance scenarios delivered. Historical compatibility and coordination documents amended to reflect the Owner's independent-model decision. Cross-document review and independent review remain in progress; no acceptance criteria are marked complete yet.

## 12. Completion / closure

Complete only after the design baseline, acceptance scenarios and required review disposition satisfy all acceptance criteria and the Owner's required acceptance is recorded. Any implementation follow-up must be a separate Task with its own explicit authorization.
