# DEV-TASK-037 — AI Collaboration and Task Execution Workflow Design

- Status: **Proposed**
- Type: DISCOVERY + ANALYSIS + DESIGN + REVIEW
- Goal: DEV-GOAL-001
- Priority: P1
- Repository: Idevance/dev-ai-om; source audit Idevance/ai-pm
- Dependencies: DEV-TASK-031 accepted; DEV-TASK-032 WorkPackage contract stable; DEV-TASK-036 integration contracts stable; existing AI Collaboration Workspace decisions
- Authorization: **Not Authorized** — proposed discovery/design Task; read-only source audit and design documentation only after activation
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-031/032/036 design baselines

## Objective

Design one coherent AI-PM collaboration and execution workflow connecting human project leadership, per-project AI Project Lead, parallel specialist Agents, Task/WorkPackage governance, external execution tools, evidence/result ingestion and human acceptance.

## Scope

1. Reconcile current Planner, TaskPlan, Task, Run, Harness Session, Conversation and WorkPackage concepts; do not create duplicate Task/TaskExecution/Task DAG models.
2. Map project-bound AI Collaboration UI: Context, Sources, Results, Actions and History; preserve approved desktop layout and human approval gates.
3. Define Agent assignment, parallel execution, shared context snapshots, write-scope ownership, dependency/conflict detection and integration owner.
4. Define response envelope and result types using the existing eight envelope types; do not invent a parallel response taxonomy.
5. Define task lifecycle, dispatch eligibility, external execution, retries, cancellation, revocation, evidence ingestion, review and acceptance.
6. Define protected actions, default-deny permission intersection and mandatory human approval; AI cannot approve its own proposal.
7. Define project knowledge/context retrieval and citations, source freshness, evidence provenance and result-to-task traceability.
8. Define failure handling, partial results, blocked states, human intervention requests and audit history.
9. Define read models and UI surfaces without adding a generic Workspace product concept.
10. Define end-to-end acceptance scenarios and a non-overlapping implementation Task breakdown.

## Non-goals

- No UI/backend implementation.
- No new execution runtime in MCP.
- No new Task or TaskExecution aggregate unless a specific gap is proven and approved.
- No weakening of human approval or protected action gates.
- No unbound Conversation workflow in V1.
- No implementation Task activation.

## Deliverables

- AI collaboration domain/workflow specification.
- Human/AI/Agent/Runner responsibility and permission matrix.
- Task/WorkPackage/TaskPlan/Run/session lifecycle diagram.
- Multi-Agent parallelism and write-conflict protocol.
- Context/Sources/Results/Actions/History interaction contract.
- Result/evidence/review/acceptance contract.
- End-to-end test scenarios and implementation Task graph.
- Independent architecture/security review.

## Acceptance criteria

- Human remains project owner/decision-maker; AI Project Lead coordinates and specialist Agents execute bounded tasks.
- Every parallel Agent has pinned inputs and explicit write scope; shared write domains have one owner.
- Task, WorkPackage, TaskPlan, Run and Harness Session remain distinct and correctly related.
- AI cannot approve its own proposal or cross protected human approval gates.
- All results retain source, commit, artifact and task provenance as applicable.
- Workflow is compatible with SEM/Runner/Artifact/MCP contracts from DEV-TASK-036.
- No generic Workspace naming or duplicate execution runtime is introduced.

## Conflict policy

This Task owns collaboration workflow design only. It consumes but does not edit Domain Object, WorkPackage or cross-repository contract baselines. Shared semantics are raised as change proposals to their owning Task.

## Authorization boundary

Design only. Implementation, migrations, UI/API changes, PR, merge, deployment and release require separate explicit authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
