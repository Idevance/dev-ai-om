# DEV-TASK-013 — Design Repository and Task Workspace Lifecycle

- Status: **In Review · Owner decisions accepted; consistency review in progress**
- Goal: DEV-GOAL-001
- Requirement: DEV-REQ-002
- Work Item: DEV-WI-002
- Task Type: DESIGN
- Target: luqizheng/ai-pm architecture/development docs
- Authorization: **Authorized** — Owner directive `推进` on 2026-12-12; design/documentation only in `dev-ai-om`; no implementation, runtime contract change, destructive Git/filesystem operation, cleanup, merge, release or deployment
- Last Updated: `2026-12-12`
- Execution Links: [Design V1 proposal](../../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md); [DEV-TASK-012 discovery report](../reports/DEV-TASK-012-workspace-lifecycle-discovery-2026-12-11.md); [Result archive](../../../result/DEV-TASK-013/README.md); [Consolidated decision package](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md)

## Objective

Design a reproducible, isolated lifecycle for persistent Repository Clones and per-Task Git Worktrees, including creation, continuation, handoff, retention and safe cleanup.

## Scope

- Define Repository, Clone, Workspace/Worktree, Task, Run and Runner execution associations.
- Define Base Branch/Base Commit selection and immutable Base SHA recording.
- Define workspace creation, reuse, same-Task continuation, branch ownership, parallel execution and completion handoff.
- Define manifest fields and authoritative ownership.
- Define workspace state machine, recovery, orphan detection and retention.
- Define safe cleanup eligibility and preconditions.
- Define audit events, cleanup reports and failure/partial-cleanup handling.
- Evaluate disk monitoring policy and configurable thresholds without turning pressure into authorization.

## Non-goals

- No implementation or runtime contract changes.
- No destructive Git operations or workspace deletion.
- No fixed threshold/retention policy unless owner-approved.
- No assumption that all target platforms support identical Git operations.

## Execution plan

1. Consume DEV-TASK-012 evidence.
2. Draft domain model and lifecycle/state machine.
3. Specify Git operations and concurrency invariants.
4. Specify manifest and recovery semantics.
5. Specify cleanup eligibility and audit requirements.
6. Evaluate edge cases and platform constraints.
7. Submit alternatives and open decisions for owner review.

## Acceptance criteria

- Repository Clone and Task Worktree lifecycles are distinct.
- Each independent Task has isolated writable workspace and recorded Base SHA.
- Same-Task continuation is explicit and safe.
- Parallel tasks cannot silently share a writable checkout or branch.
- Uncommitted/unpushed/unaccepted work is protected.
- State transitions, recovery, cleanup eligibility and audit are specified.
- Design is consistent with actual AI-PM/SEM/Runner ownership found in discovery.
- No implementation occurs.

## Deliverables

- Architecture/design proposal with entity relationships, lifecycle diagrams, invariants, manifest proposal, failure handling and alternatives.
- Open decisions requiring owner approval.
- Harness delivery report.

## Dependencies and stop conditions

Depends on DEV-TASK-012. Stop if current approved architecture conflicts with the proposed design; document the conflict rather than changing the contract.

## Follow-up

Any implementation must be separately planned and authorized after design review.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
- 2026-12-12: Owner directive `推进` activates this Task as **In Progress · Authorized**, limited to architecture/design and documentation in `dev-ai-om`. DEV-TASK-012 report is available as the discovery input; its separate Owner acceptance remains pending. No implementation, runtime contract change, destructive Git/filesystem operation, cleanup, merge, release or deployment is authorized.
- 2026-12-12: Design V1 proposal delivered at `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md` (commit `093500ff348b55a3a3c713226a70e5137368627e`). Task moved to **In Review** for Owner decision on the six open design choices. No implementation is authorized.

- 2026-12-12: Consolidated six DEV-TASK-013 lifecycle decisions with the seven dependent DEV-TASK-014 cleanup decisions in [DEV-DECISION-PACKAGE-006](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md). The package contains recommended dispositions and cross-task consistency rules; all remain recommendations pending Owner approval. No runtime contract or implementation authority is added.


- 2026-12-12: Owner approved all six DEV-TASK-013 lifecycle decisions through [DEV-DECISION-PACKAGE-006](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md), together with the seven dependent DEV-TASK-014 decisions and cross-task consistency rules. Design V1 updated to record the accepted baseline. This remains design/documentation authority only; no runtime contract, protocol freeze, implementation, tests, destructive operation, merge, release or deployment is authorized. Exact-blob consistency review is the current gate.

- 2026-12-12: Following Owner approval of DEV-DECISION-PACKAGE-006, Design V1 wording was reconciled with the approved Git provisioning and branch-strategy choices (commit `e1a8ed6658ff588bda632ebf7f8c8d5490bd1e07`, blob `e6c5bf08fc805c438b8620fe5d9c38be2d966563`). Exact-blob cross-task consistency review remains pending; no implementation authority added.

- 2026-12-12: Cross-task decision consistency review [DEV-REVIEW-022](../reviews/DEV-REVIEW-022-dev-task-013-014-owner-decision-consistency-review.md) returned PASS for exact DEV-TASK-013 design blob `c47dc2b370b54a7f7c8c7ea708217b0a507aed5e`, DEV-TASK-014 V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc`, and decision package blob `438c6f0a5753054a3fe97d01255a298225003c4b`. This is a coordinating documentation review, not independent security review or platform validation. Remaining security/capability gates and implementation authorization remain open.
