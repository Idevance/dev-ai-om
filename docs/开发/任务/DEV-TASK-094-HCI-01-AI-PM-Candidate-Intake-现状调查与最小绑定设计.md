# DEV-TASK-094 — HCI-01 AI-PM Candidate Intake 现状调查与最小绑定设计

- Task ID: `DEV-TASK-094`
- Goal: `DEV-GOAL-001`
- Type: `DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed · AI-approved with conditions under delegated design-review authority**
- Authorization: **Authorized — bounded read-only discovery, analysis, design and documentation only**; no source changes, tests, schema migrations, implementation, PR/merge, release or deployment
- Last Updated: `2026-12-20`
- Owner: Idevance Owner; coordinating role: Team Lead
- Execution Links: Read-only inspection of `Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c`; protocol draft `IVP-AI-PM-CANDIDATE-INTAKE-001` registered in `Idevance/dev-ai-om`; no implementation branch or PR
- Result Directory: [result/DEV-TASK-094/](../../../result/DEV-TASK-094/README.md) — closeout report and evidence index archived
- Related Requirements / Work Items / Milestones / WorkPackages: HCI-01 Goal-chat 1.0 Alpha; no additional ID inferred
- Source baseline: `Idevance/ai-pm@main` HEAD `82529535f1356e0e9e5e7954f738a1336a89ca5c`; central design/protocol baselines and source blob SHAs are pinned in the closeout report

## 1. Objective

Determine whether AI-PM already provides a reusable, authorized and persistable intake path for Goal-chat cognition-change candidate materials. Reconcile the existing HCI-01 Candidate Intake domain contract with actual AI-PM capabilities, and specify only the smallest missing integration binding required for the Goal-chat 1.0 Alpha handoff.

The Task must not assume that a new API, DTO, workflow or persistence model is necessary. Reuse an existing supported AI-PM capability where it satisfies the contract; otherwise document the smallest gap and a bounded design proposal.

## 2. Scope

- Read-only inventory of AI-PM repositories, documented APIs, application services, domain objects, authorization boundaries and persistence paths relevant to candidate intake and formal CUT draft creation.
- Verify whether an existing intake capability can accept Goal-chat candidate materials without changing CUT authority or reusing the legacy Conversation runtime as Goal-chat's domain model.
- Map the existing capability (or verified gap) against the HCI-01 Candidate Intake Contract V0.1: caller identity and authorization, Handoff Identity/idempotency, source provenance, durable acceptance acknowledgement, recovery/query behavior, and separation from CUT draft creation/confirmation.
- Reconcile the integration boundary with CUT Protocol Baseline V1 and the Goal-chat 1.0 Alpha design baseline.
- If and only if an implementation-critical gap remains, propose a minimal wire-level binding and acceptance scenarios; clearly mark every proposed detail as not yet implemented or approved.
- Record facts, assumptions, unknowns, and evidence separately.

## 3. Non-goals

- No changes to AI-PM, Goal-chat, Cognition or other implementation repositories.
- No source-code, test-source, database, schema, migration, API or configuration changes.
- No implementation, test execution against mutable/shared environments, PR creation, merge, release or deployment.
- No redesign of CUT DTO, CUT lifecycle, user confirmation, freezing, dispatch or service consumption.
- No second CUT workflow, generic workflow engine, rules engine, approval framework or complex candidate split/merge algorithm.
- No automatic authorization of Product-scoped Goal-chat or access to private Subject content.
- No independent implementation Task registration in this Task.

## 4. Inputs and constraints

- [HCI-01 Goal-chat → AI-PM 认知变更候选材料接收契约 V0.1](../../设计/HCI-01-Goal-chat-AI-PM-认知变更候选材料接收契约-V0.1.md), current blob `fad3e335565af9cfd2a8c8c6a2d8787ba75f3656`.
- [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md), current reviewed baseline blob `cfb583dc6b5a60532203cce138bd20366272c8c5`.
- [CUT Protocol Baseline V1](../../../protocol/CUT-PROTOCOL-BASELINE-V1.md), current reviewed baseline blob `8ad09c7ef54455652bf5aab6e584f4e1d362e4e4`.
- [DEV-TASK-093](DEV-TASK-093-HCI-01-Goal-chat-1.0-Alpha-设计闭环.md) is completed; this Task is a separate bounded follow-up and must not reopen it.
- Existing domain contract is authoritative for Goal-chat ↔ AI-PM responsibilities. Do not duplicate its established semantics; investigate the unresolved implementation binding only.
- AI-PM owns formal CUT identity, content lifecycle, user confirmation, freezing, dispatch and Task lifecycle. Cognition defines CUT DTO semantics; KB / PC / ProjC independently consume CUTs.
- Goal-chat submits user-selected candidate materials only. Handoff acceptance is not CUT creation, CUT confirmation or dispatch.
- Default to reuse and minimum viable integration. Do not invent endpoint names, payload fields, identity formats or authorization claims without source evidence.

## 5. Deliverables

1. [Read-only capability inventory and requirement mapping](../../../result/DEV-TASK-094/AI-PM-Candidate-Intake-现状调查与最小绑定设计-2026-12-20.md) — AI-PM source baseline pinned; old Conversation → Discovery handoff shown not to be Candidate Intake; no matching CUT creation entry found within the stated search boundary.
2. Reuse/gap disposition — **no suitable existing Candidate Intake capability**; do not reuse old Conversation/Discovery or repository-intake/cognition-signal workflows.
3. [IVP-AI-PM-CANDIDATE-INTAKE-001 Draft 0.1.0](../../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md) — one-operation semantic draft for Submit Candidate Handoff; transport, identity and machine schema remain TBD.
4. Conformance/acceptance scenarios and unresolved conditions are included in the protocol draft and closeout report.
5. Result index: [DEV-TASK-094 evidence archive](../../../result/DEV-TASK-094/README.md). Existing HCI-01 domain contract was not edited because its established semantics remain valid.

## 6. Verification baseline

- Source baseline: pin all inspected repositories to exact commit SHAs before making capability claims. Default-branch names alone are insufficient.
- Contract baseline: compare against the three exact HCI-01 / CUT documents listed in §4.
- Evidence baseline: distinguish source-code evidence, API/documentation evidence, tests/CI evidence, and unverified assumptions. Do not infer runtime availability from a type or route declaration alone.
- Coverage matrix: identity; caller authentication; authorization scope; Handoff Identity uniqueness and idempotency; payload immutability; provenance resolution; durable persistence before ACK; lost-ACK retry; same-key/different-content conflict; recovery/query; CUT draft provenance; separation from user confirmation; access denial and fail-closed behavior.
- Test execution is not required or authorized. Existing test definitions/results may be inspected read-only and reported with their exact provenance.
- Exit criteria: every matrix row is evidenced or explicitly marked unknown; no invented implementation claims; no change to formal CUT authority; smallest viable recommendation is documented.

## 7. Acceptance criteria

- [x] AI-PM source and documentation baselines are pinned to exact commits and relevant paths.
- [x] Existing candidate intake / CUT draft entry points are explicitly found absent within the stated source-search boundary; the old Conversation → Discovery path is evidenced as a different workflow.
- [x] Candidate Intake V0.1 requirements are mapped to existing capability, proven gap or unknown in the closeout report.
- [x] Reuse-first assessment rejects the old Conversation handoff and separate repository-intake/cognition-signal workflow as substitutes; no duplicate CUT DTO or workflow is introduced.
- [x] A minimal semantic protocol draft is registered for the proven gap; transport, identity, exact schema and runtime behavior are explicitly Proposed/TBD and not implemented.
- [x] Goal-chat, AI-PM, Cognition and KB/PC/ProjC authority boundaries remain consistent with HCI-01 and CUT Protocol V1.
- [x] No implementation, source/test changes, PR/merge, release or deployment occurred.
- [x] Evidence, limitations and follow-up decisions are documented and linked to exact revisions.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-093 completed HCI-01 Alpha design baseline; existing Candidate Intake Contract V0.1; CUT Protocol Baseline V1.
- Risks / blockers: AI-PM repository access or source coverage may be incomplete; Product identity / authorization readiness remains a separate C-01 dependency. Product-scoped intake must fail closed if its required identity and authorization cannot be verified.
- This Task does not close the Product identity/authorization condition or Subject cognition persistence condition.

## 9. Authorization boundary

- Authorized actions: read-only GitHub repository/document/source inspection; analysis; creation and revision of design/task documentation in `Idevance/dev-ai-om`; exact-source evidence recording.
- Prohibited actions: source/test changes in any implementation repository; schema/migration/API implementation; mutable environment tests; PR/merge; release/deployment; credential or secret access; changes to CUT authority or runtime data.
- Authorization source: Owner's `go` in the HCI-01 Goal-chat design continuation, 2026-12-20, interpreted narrowly as bounded discovery/design/documentation; no implementation authority.
- Stop conditions: missing repository access; inability to pin source baseline; evidence requiring privileged credentials or mutable environment; any need to alter source behavior or widen authorization.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-20 | Team Lead | Registered and activated bounded read-only discovery/design Task after confirming Candidate Intake Contract V0.1 already exists | Existing contract blob `fad3e335565af9cfd2a8c8c6a2d8787ba75f3656`; Owner `go` |
| 2026-12-20 | Team Lead | Pinned AI-PM source at `82529535`; found no reusable Candidate Intake/CUT entry within stated search boundary; created and indexed Protocol Draft 0.1.0; delivered evidence report | [Closeout report](../../../result/DEV-TASK-094/AI-PM-Candidate-Intake-现状调查与最小绑定设计-2026-12-20.md); protocol commit `79cc63bf`; registry commits `a87a033a`, `36aecfe5` |

## 11. Status log

Append-only.

- 2026-12-20: Created as **In Progress / Authorized (bounded read-only discovery, analysis, design and documentation only)**. The Owner's `go` authorizes continuation of the narrowed follow-up; it does not authorize implementation, source/test changes, PR/merge, release or deployment.
- 2026-12-20: Transitioned **In Progress → Completed** under delegated AI design-review authority after all Task deliverables and acceptance criteria were evidenced. The protocol itself remains **Draft / not approved / not active**; OQ-01…OQ-05 block implementation readiness. This is coordinating-session review, not independent reviewer provenance.

## 12. Completion / closure

**Closure: Completed · AI-approved with conditions.** All eight acceptance criteria are satisfied by the closeout report and evidence archive. The HCI-01 Candidate Intake domain contract remains unchanged; its established semantics are preserved. The new protocol is registered as Draft 0.1.0 only and is not approved or active.

Conditions retained for future work: (1) Goal-chat runtime service identity/delegation; (2) Product OwnerScope identity and authorization; (3) transport/process binding; (4) exact machine-readable schema/error/timeout/retry binding; and (5) receipt/idempotency retention. These conditions block protocol approval and implementation, not completion of this bounded discovery/design Task. Any implementation must be separately scoped and explicitly authorized.
