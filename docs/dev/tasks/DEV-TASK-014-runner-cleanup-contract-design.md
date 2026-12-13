# DEV-TASK-014 — Design Runner Cleanup Authorization and Protocol

- Status: **In Review · V1.3.1 exact text Owner-approved; WS-0 evidence confirmation, platform/security gates and protocol freeze remain separate**
- Goal: DEV-GOAL-001
- Requirement: DEV-REQ-002
- Work Item: DEV-WI-002
- Task Type: DESIGN
- Targets: AI-PM ↔ Runner contract (SEM coordination where evidence requires)
- Authorization: **Authorized** — Owner directive `go` on 2026-12-12; design/documentation only in `dev-ai-om`; no code changes, protocol freeze, physical cleanup, merge, release or deployment
- Last Updated: `2026-12-12`
- Execution Links: [Design V1](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.md); [Design V1.3](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md); [Design V1.3.1 Owner-approved bounded amendment](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md); [DEV-REVIEW-023 independent review](../reviews/DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md); [Design V1.1](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.1.md); [DEV-REVIEW-017](../reviews/DEV-REVIEW-017-dev-task-014-cleanup-authorization-design-review.md); [DEV-REVIEW-019 request](../reviews/DEV-REVIEW-019-dev-task-014-v1-2-independent-review-request.md); [DEV-REVIEW-020 direct-access review](../reviews/DEV-REVIEW-020-dev-task-014-v1-2-direct-access-review.md); [DEV-REVIEW-021 V1.3 verification](../reviews/DEV-REVIEW-021-dev-task-014-v1-3-direct-access-design-verification.md); [Result archive](../../../result/DEV-TASK-014/README.md); [Consolidated decision package](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md); [WS-0 Owner resolutions](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md); [DEV-TASK-012 discovery](../reports/DEV-TASK-012-workspace-lifecycle-discovery-2026-12-11.md); [DEV-TASK-013 lifecycle design V1](../../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md)

## Objective

Specify how AI-PM authorizes workspace cleanup and how Runner validates and executes that authorization safely, including disk-pressure handling, reporting and failure recovery.

## Scope

- Define AI-PM cleanup decision/authorization record: target identity, eligibility, reason, policy version, expiry/nonce or equivalent replay protection, allowed operation and audit correlation.
- Define Runner-side validation and refusal conditions.
- Define how Runner verifies process/containment emptiness, resource fencing, Git preservation and protected delivery state; Git evidence includes stash, reflog-only objects, in-progress Git operations and linked-worktree topology.
- Define disk pressure observation, candidate reporting, eligible-only scheduling and emergency behavior.
- Define cleanup result/report, partial failure, retries, idempotency and audit events.
- Define trust boundaries and protocol ownership across AI-PM, SEM and Runner.
- Consider Windows/Linux implementation differences and unavailable signals.

## Non-goals

- No implementation in AI-PM, SEM or Runner.
- No wire-protocol freeze, security claims or certificate/TLS scope expansion.
- No automatic cleanup authorization based only on disk pressure.
- No deletion/reset/clean execution.

## Execution plan

1. Consume DEV-TASK-012 and DEV-TASK-013 findings/design.
2. Define authorization lifecycle and protocol messages.
3. Threat-model replay, stale authorization, identity confusion, race conditions and partial failure.
4. Define Runner refusal and fail-closed behavior.
5. Define observability, audit and operator-visible reporting.
6. Present options and unresolved owner decisions.

## Acceptance criteria

- Runner cannot initiate cleanup without a valid, scoped AI-PM authorization.
- Disk pressure cannot override the authorization gate.
- Authorization is bound to exact workspace/repository/task identity and permitted operation.
- Runner revalidates safety conditions immediately before deletion and refuses on uncertainty.
- Concurrent Task execution and cleanup races are addressed.
- Partial failures and retries are safe and auditable.
- Atomic authorization consumption/revocation ordering and crash recovery are deterministic.
- Every resource kind has a complete content inventory; unknown descendants block deletion.
- Already-absent receipts, logical quarantine, non-overridable safety unknowns and per-generation exclusive claims are defined.
- Windows/Linux capability differences are explicit.
- No protocol or implementation is changed.

## Deliverables

- AI-PM ↔ Runner cleanup contract proposal, message/state definitions, trust-boundary analysis, refusal matrix and test scenarios.
- Open decisions requiring owner approval.
- Harness delivery report.

## Dependencies and stop conditions

Depends on DEV-TASK-012 and DEV-TASK-013. Stop if the design requires changing existing security/identity/dispatch contracts; report the required decision and do not silently expand scope.

## Follow-up

Implementation and protocol adoption require separate owner-approved Tasks after design review.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
- 2026-12-12: Owner directive `go` activates DEV-TASK-014 as **In Progress · Authorized**, limited to cleanup authorization/protocol design and documentation in `dev-ai-om`. DEV-TASK-012/013 remain separately In Review; their proposals are inputs, not approved runtime contracts. No implementation, protocol freeze, physical cleanup, merge, release or deployment is authorized.
- 2026-12-12: Design V1 delivered at `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.md` (commit `237673b424b3fee7748cc25b24c0efc329f25969`); result archived at `result/DEV-TASK-014/README.md` (commit `c0db1098613e81be36195d1773f6dbec74c1cd7d`). Task moved to **In Review** for Owner decisions; implementation and protocol freeze remain unauthorized.


- 2026-12-12: DEV-REVIEW-017 independent review returned **CHANGES_REQUIRED** (F-1/F-2 P1; F-3…F-6 P2). Findings recorded at `docs/dev/reviews/DEV-REVIEW-017-dev-task-014-cleanup-authorization-design-review.md`; no implementation authority added.
- 2026-12-12: Owner directive `推进` activated bounded design remediation only. Design V1.1 submitted at `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.1.md` (commit `3d5f08e277f063678284538e1182edabaa47c539`). It defines issuer-authoritative atomic consume, bounded post-consume permit semantics, durable Runner Prepared/recovery journal, complete descendant inventory, strict already-absent proof, logical-only quarantine, non-overridable safety unknowns and per-generation exclusive claims. Seven remaining Owner decisions are retained. Awaiting second independent review; protocol freeze and implementation remain unauthorized.

- 2026-12-12: DEV-REVIEW-018 second-pass adversarial review of V1.1 returned **CHANGES_REQUIRED** (F-7 P1 concurrent descendant mutation; F-8 P1 hard-link aliases outside resource boundary; F-9 P2 issuance reservation/claim lifecycle). Review was performed by the same coordinating assistant and is not external independent sign-off. V1.1 remains In Review; design remediation only, no protocol freeze or implementation authority.

- 2026-12-12: Following DEV-REVIEW-018 CHANGES_REQUIRED, V1.2 delivered at `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.2.md` (commit `3b3ec9d152d53307a80ef225116ab2d50d0a3a71`, blob `f8c3774ddc33dc2c367e7101404edbd96d34c439`). V1.2 adds F-7 mutation-exclusion/access-boundary requirements, F-8 hard-link boundary proof and F-9 atomic issuance reservation/claim lifecycle, plus scenarios 33–46. Status remains **In Review · Authorized** for design/documentation only; a genuinely separate independent review is pending. No implementation, protocol freeze or host operation is authorized.

- 2026-12-12: V1.2 capability self-check added explicit non-escape requirements for writable Windows handles/Linux descriptors (inheritance, duplication and IPC/SCM_RIGHTS transfer) and acceptance scenario 47. This closes an omission in the F-7 mutation-boundary wording; external independent review remains pending.
- 2026-12-12: Independent review handoff prepared as [DEV-REVIEW-019](../reviews/DEV-REVIEW-019-dev-task-014-v1-2-independent-review-request.md), targeting exact V1.2 blob `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`.
- 2026-12-12: Per Owner direction, the coordinating assistant directly accessed GitHub and completed [DEV-REVIEW-020](../reviews/DEV-REVIEW-020-dev-task-014-v1-2-direct-access-review.md) against exact V1.2 blob `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`; verdict **CHANGES_REQUIRED** (F-10 P2 post-consume failure/re-generation lifecycle; F-11 P2 hard-link link-count accounting during deletion). This is a direct-access coordinating review, **not independent sign-off**. DEV-REVIEW-019 was closed as Not pursued per Owner direction; a separate independent review can be reactivated only if the Owner later requests it. DEV-TASK-014 remains In Review; design/documentation-only authorization is unchanged. No implementation, protocol freeze, host operation, physical cleanup, merge, release or deployment authority is added.

- 2026-12-12: Following DEV-REVIEW-020 F-10/F-11, design V1.3 delivered at [RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md), commit `9c8373b64d389e1db5d7d4db5087d7a3620e28c0`, blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`. V1.3 defines terminal post-consume outcomes, same-generation replacement only after durable no-mutation proof, mandatory generation increment and lineage after partial mutation, and journaled per-hard-link unlink count accounting; scenarios 48–55 added. Awaiting direct-access coordinating review of the exact V1.3 blob. This does not constitute independent sign-off and adds no implementation/protocol-freeze authority.

- 2026-12-12: Direct-access coordinating verification [DEV-REVIEW-021](../reviews/DEV-REVIEW-021-dev-task-014-v1-3-direct-access-design-verification.md) reviewed exact V1.3 blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5` and returned **PASS — bounded design-text remediation only**; F-10/F-11 closed at design-text level, with no new P1/P2 finding in scope. This is not independent sign-off. DEV-TASK-014 remains In Review pending Owner disposition of the consolidated 13-item recommendation package, followed by platform-specific security/capability gates. No protocol freeze, implementation, tests, host operation, physical cleanup, merge, release or deployment authority is added.

- 2026-12-12: Published [DEV-DECISION-PACKAGE-006](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md), consolidating the seven cleanup decisions with the six DEV-TASK-013 lifecycle decisions.
- 2026-12-12: Owner approved all 13 decisions and the cross-task consistency rules. V1.3 now records the accepted cleanup baseline. DEV-TASK-014 remains In Review while exact-blob consistency review and platform-specific security/capability gates remain open. Approval is design/documentation only; no protocol freeze, implementation, tests, host operation, physical cleanup, merge, release or deployment is authorized.

- 2026-12-12: Following Owner approval of DEV-DECISION-PACKAGE-006, V1.3 was reconciled to remove stale open-decision wording and record the approved SEM relay, opaque online handle, issuer-side consume, human-approval boundary and V1 resource-class scope. Decision-resolution commit `0a61a7915fb64e260b37dfa7856f40751bbd2708`, current V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc` (supersedes the prior alignment blobs `9665282cb0d20d16bf1162b7f3ab2c29ea8d7b66` and `80fdbed52bb9b731f1eb1f079ccf36d9cc4fc9e3`). DEV-REVIEW-021 reviewed the preceding V1.3 blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`; the post-approval alignment revision still requires exact-blob consistency review. No protocol freeze or implementation authority added.

- 2026-12-12: Cross-task decision consistency review [DEV-REVIEW-022](../reviews/DEV-REVIEW-022-dev-task-013-014-owner-decision-consistency-review.md) returned PASS for exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc`, DEV-TASK-013 design blob `c47dc2b370b54a7f7c8c7ea708217b0a507aed5e`, and approved decision package blob `438c6f0a5753054a3fe97d01255a298225003c4b`. Three stale historical-wording findings were corrected before this review. This is coordinating documentation review only; independent security review and Windows/Linux capability validation remain open.

- 2026-12-12: Added [Windows/Linux Workspace Cleanup Capability Gap Assessment](../reports/DEV-TASK-014-platform-capability-gap-assessment-2026-12-12.md), based on current GitHub source blobs. Result: neither platform demonstrates the complete V1.3 cleanup capability; Windows PR #12 remains OPEN/unmerged and is only a partial path/rollback correction; Linux cgroup code proves process containment only, not Workspace cleanup. AI-PM reclamation remains metadata-only and retains legacy 30-day/mirror staging plus missing SEM release gate. No source was modified and no tests/host operations were run. Protocol freeze and implementation remain unauthorized.


- 2026-12-12: Added [DEV-PLAN-007 — Runner Cleanup Implementation Decomposition](../plans/DEV-PLAN-007-runner-cleanup-implementation-decomposition.md). It decomposes the accepted V1.3 design into WS-0 contract baseline, WS-1 AI-PM issuer/reservation, WS-2 SEM relay/release evidence, WS-3 Windows enforcement, WS-4 Linux enforcement, WS-5 content/Git preservation, WS-6 conformance/fault injection and WS-7 genuinely independent security review. This is a proposed dependency plan only: no implementation Tasks were registered or activated, no agents/branches dispatched, and no implementation, tests, protocol freeze, host operation, physical cleanup, merge, release or deployment is authorized.


- 2026-12-12: Executed WS-0 source/contract mapping. Added [WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](../plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md), commit `d90e304e1596237c9962f34f72398d3476ddb5d0`. Disposition: mapping complete / ratification blocked. Critical discrepancy: current AI-PM `sem_released_at` records Platform release-request disposition (set on SEM port Ok or NotFound), not authoritative SEM release completion and not Runner process-empty/resource-deletion proof. The SEM draft has distinct release-status and unbound-release-applied events. Resource ID/generation issuer, owner-generation/fencing semantics, cleanup claim IDs, cleanup event envelope and process-empty evidence mapping also remain unresolved. No implementation or protocol freeze is authorized.


- 2026-12-12: Prepared [WS-0 Owner Resolution Package](../plans/DEV-PLAN-007-WS0-owner-resolution-package.md), commit `2f4227a616a75bb78a60a7905d249dcf21a0fa75`. OR-01..OR-09 provide proposed cross-repository resolutions and acceptance evidence. OR-08 only reaffirms the existing D14-7 resource-scope decision. All new proposals remain unapproved; WS-0 is still ratification blocked. No implementation Task or code change was created.

- 2026-12-12: Owner approved all WS-0 Owner Resolution Package recommendations OR-01…OR-09; decision recorded in [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md). WS-0 mapping baseline reconciled to the approved logical authority model. Cross-repository contract-owner ratification, exact schema/evidence acceptance, independent security review and platform capability validation remain pending. This approval does not authorize protocol freeze, source/DB/API changes, tests, host operations, physical cleanup, merge, release or deployment.


- 2026-12-12: Owner confirmed DEV-TASK-013/014 design as the formal implementation design baseline and requested registration of the implementation workstreams. DEV-TASK-056…063 now represent WS-0…WS-7. All child Tasks are **Proposed / Not Authorized**; this design acceptance and Task registration do not authorize implementation, API/DB changes, tests, host operations, physical cleanup, protocol freeze, merge, release or deployment. Current platform evidence still records V1.3 cleanup capability as **NOT DEMONSTRATED**.

- 2026-12-12: Independent technical review [DEV-REVIEW-023](../reviews/DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md) delivered against exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc` at main `ddca36d`. Reviewer: LLM independent technical reviewer per the Owner organization model; advisory only, not Owner approval. Verdict **CHANGES_REQUIRED — bounded design-text amendments before protocol freeze; design-baseline direction accepted**. P0 none; P1 R-1 (Git internal-state preservation dimension gap: stash/reflog-only objects/in-progress Git operations plus Git-topology capability declaration) and R-2 (platform mutation-exclusion / writable handle-descriptor non-escape capability evidence gate, blocks WS-3/WS-4); P2 R-3…R-7 (overlapping-scope container/child cleanup mutual exclusion; D13-4 container-child ordering not normative in V1.3; NeedsReconciliation resolution procedure undefined; §5 message family not converged with OR-01/OR-05; A.1 consume checklist missing fencing-token currency); P3 R-8…R-16. Twelve additional acceptance scenarios (56–67) proposed. F-1…F-11 remediations verified as closed at design-text level with no reopened defect. Implementation, protocol freeze and physical cleanup remain unauthorized; amendments await Owner disposition.


- 2026-12-12: DEV-REVIEW-023 completed the first full independent adversarial review without a coordinating-assistant reservation, against exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc`. Verdict: **CHANGES_REQUIRED before protocol freeze; design-baseline direction accepted**. R-1…R-16 recorded; P0 none; P1 R-1 Git internal-state/topology preservation and R-2 platform capability evidence; P2 R-3…R-7; scenarios 56–67 added. F-1…F-11 remain closed with no reopened finding.
- 2026-12-12 (historical checkpoint): Owner authorized preparation of the bounded V1.3.1 documentation revision and approved the one-person-company governance correction; at that point the exact text was Proposed. This interim status was superseded by the later explicit Owner approval of exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`, recorded below. The approval does not freeze the protocol or authorize implementation.
- 2026-12-12: WS-0 governance is simplified: one Idevance Owner makes the unified cross-repository decision. AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git remain separate evidence boundaries, not five human contract-owner appointments/signatures. Optional independent LLM review remains advisory.
- 2026-12-12: OR-03 remains a hard prerequisite before release completion can gate cleanup eligibility: legacy `sem_released_at` continues to mean Platform release-request disposition only. R-2 blocks WS-3/WS-4 destructive enforcement until platform capability specifications and evidence exist.

- 2026-12-12 (historical checkpoint): V1.3.1 exact text was finalized at blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`, commit `85dd9332d4d8f6067869a1ecb6c1a84bfbaf9ae4`; at that time it was Proposed pending Owner review. This status was superseded by the explicit Owner approval recorded below. The current decision-record blob is `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`, commit `29a7f6f4de65ce458a0ddb75e73114f33a8bc55a`. No protocol freeze or implementation authorization is implied.

- 2026-12-12: Owner explicitly approved exact V1.3.1 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` by `go`. V1.3.1 is now the Owner-approved bounded design amendment to V1.3; DEV-REVIEW-023 R-1…R-16 and scenarios 56–67 are incorporated. Cross-repository contract confirmation, platform capability sign-off, independent security review, protocol freeze and implementation remain separate gates and are not authorized by this approval.
