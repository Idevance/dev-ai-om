# DEV-TASK-037 — AI Collaboration and Task Execution Workflow Design

- Status: **Proposed**
- Type: DISCOVERY + ANALYSIS + DESIGN + REVIEW
- Goal: DEV-GOAL-001
- Related Requirement: [DEV-REQ-003](../requirements/DEV-REQ-003-ai-collaboration-external-execution-workflow.md)
- Related Owner-confirmed working direction: [DEV-DECISION-004](../decisions/DEV-DECISION-004-external-harness-human-specialist-execution.md)
- Priority: P1
- Repository: Idevance/dev-ai-om; source audit Idevance/ai-pm
- Dependencies: DEV-TASK-031 accepted; DEV-TASK-032 WorkPackage contract stable; DEV-TASK-036 integration contracts stable; existing AI Collaboration Workspace decisions
- Authorization: **Not Authorized** — proposed discovery/design Task; read-only source audit and design documentation only after activation
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-031/032/036 design baselines

## Objective

Design one coherent AI-PM collaboration and task workflow connecting human project leadership, per-project AI Project Lead, specialist analysis, Task/WorkPackage governance, external Harness execution, human-performed specialist work, evidence/result ingestion and human acceptance.

Idevance is the project-management and collaboration control plane. It does not build or own a general-purpose code-execution Agent/Harness runtime. Actual professional execution is performed by external Harness tools or by a human using tools of their choice.

## Scope

1. Reconcile current Planner, TaskPlan, Task, Run, Harness Session, Conversation and WorkPackage concepts; do not create duplicate Task/TaskExecution/Task DAG models.
2. Map project-bound AI Collaboration UI: Context, Sources, Results, Actions and History; preserve approved desktop layout and human approval gates.
3. Define AI Project Lead coordination, specialist analysis roles, external execution handoff, shared context snapshots, write-scope ownership, dependency/conflict detection and integration ownership. Roles are responsibility contracts, not internal execution services.
4. Define response envelope and result types using the existing eight envelope types; do not invent a parallel response taxonomy.
5. Define Task lifecycle, dispatch eligibility, external execution, retries, cancellation, revocation, evidence ingestion, review and acceptance.
6. Define protected actions, default-deny permission intersection and mandatory human approval; AI cannot approve its own proposal.
7. Define project knowledge/context retrieval and citations, source freshness, evidence provenance and result-to-task traceability by composing the existing PC, ProjC, KB and Retrieval services; do not introduce parallel cognition stores or duplicate proposal/revision/publication lifecycles. Use the [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) as initial evidence and refresh at activation.
8. Define failure handling, partial results, blocked states, human intervention requests and audit history.
9. Define read models and UI surfaces without adding a generic Workspace product concept.
10. Define end-to-end acceptance scenarios and a non-overlapping implementation Task breakdown.
11. Define the minimal Runner target-machine environment check and warning behavior; do not design automated environment provisioning.
12. Define the professional-capability allowlist and human-task fallback for image, video, music and other specialist non-code deliverables.

## Non-goals

- No UI/backend implementation.
- No Idevance-owned code execution Agent or general-purpose execution runtime.
- No Harness registry, mandatory Harness registration, or mandatory Harness selection for ordinary coding work.
- No automatic Harness installation, upgrade, configuration, credential setup, environment repair or target-machine initialization in V1.0.
- No new execution runtime in MCP; MCP remains a communication/control interface, not an execution runtime.
- No new Task or TaskExecution aggregate unless a specific gap is proven and approved.
- No weakening of human approval or protected action gates.
- No unbound Conversation workflow in V1.
- No implementation Task activation.

## Owner-confirmed product constraints — design input (2026-12-09)

The following constraints were explicitly confirmed by the Owner during the Project Control Session. They are binding inputs for this design task, but do not by themselves approve the complete design, activate this Task, or authorize implementation.

### A. Product and execution boundary

- Idevance provides project understanding, knowledge/context, requirement analysis, planning, coordination, progress/risk tracking, delivery evidence, review and acceptance.
- Idevance does not develop or operate its own general-purpose coding/execution Agent.
- Actual execution is delegated to external Harness tools, including examples such as DSH, Codex, OpenCode, Trae and Claude Code. The list is illustrative, not a closed product-supported registry.
- Runner/SEM/MCP integration may provide communication, dispatch, identity, supervision and evidence transport, but must not turn Idevance into the owner of the external Harness execution runtime.
- Harness implementations and connection modes are heterogeneous; do not assume a single registration or invocation mechanism.

### B. Ordinary coding work

- Ordinary coding Tasks do not require Harness registration or a Harness selection step in Idevance.
- Users may use any suitable Harness already available to them.
- Idevance provides the Task contract/context and receives the resulting delivery/evidence through the supported workflow.
- The workflow must not introduce a product-level Harness registry merely to enumerate coding tools.

### C. Professional creative capabilities

- Some non-code work (initial examples: image, video and music generation/editing) may require a specialized Harness capability.
- Use a minimal capability allowlist to identify Harness options that Idevance can recognize as suitable for a professional capability. This allowlist is a capability-recognition aid, not a mandatory registration system and not a restriction on which tools a user may use.
- If no allowlisted capability is available, AI Project Lead creates or proposes a human-execution Task using the existing Task model; do not create a parallel HumanTask aggregate without evidence of a domain gap.
- The human may complete the work using any Harness or external service, including tools outside the allowlist.
- The human uploads the resulting image/video/audio or other requested artifact to Idevance. The Task retains the artifact, provenance and acceptance relationship; upload alone does not automatically mean the result is accepted or the Task is Completed.
- The Task contract should specify purpose, input/reference material, expected artifact type and only the necessary format/quality constraints.

### D. Runner target-machine checks

- Runner may attempt a lightweight inspection of the target machine to discover relevant installed Harness tools and basic availability/version information where safely detectable.
- Report results as available, unavailable or unknown; missing tools or prerequisites produce a clear warning describing the missing item and affected capability.
- The user is responsible for installing, upgrading, configuring, authenticating and maintaining target-machine tools.
- V1.0 avoids automated initialization/provisioning: no automatic installation, upgrades, configuration changes, credential management or repair.
- Environment observation is not permission to modify the target machine. A missing optional Harness should not block unrelated available capabilities.

## Deliverables

- AI collaboration domain/workflow specification.
- Human/AI/Agent/Runner/External Harness responsibility and permission matrix.
- Task/WorkPackage/TaskPlan/Run/session lifecycle diagram.
- Multi-Agent coordination and write-conflict protocol, with external execution ownership made explicit.
- Generic coding handoff and specialist human-task fallback contract.
- Professional-capability allowlist semantics and artifact upload/acceptance contract.
- Minimal Runner environment observation/warning contract.
- Context/Sources/Results/Actions/History interaction contract.
- Result/evidence/review/acceptance contract.
- End-to-end acceptance scenarios and implementation Task graph.
- Independent architecture/security review.

## Acceptance criteria

- Human remains project owner/decision-maker; AI Project Lead coordinates and specialist AI roles analyze/plan/review within bounded responsibilities.
- Idevance does not own or implement a general-purpose code execution Harness.
- Ordinary coding work requires no Harness registration or product-level Harness selection.
- External Harness is replaceable; its execution environment is outside Idevance's execution-runtime ownership.
- Professional capability allowlist is advisory for capability recognition only; it does not prevent users from using other tools.
- When a required professional capability is not available through the allowlist, the workflow can create a human-execution Task and accept uploaded artifacts from any user-selected Harness.
- Uploaded artifacts preserve task/source/provenance and enter the applicable review/acceptance path; upload is not automatic acceptance.
- Runner performs observation and warning only; V1.0 does not automatically initialize or maintain target machines.
- Every parallel Agent has pinned inputs and explicit write scope; shared write domains have one owner.
- Task, WorkPackage, TaskPlan, Run and Harness Session remain distinct and correctly related.
- AI cannot approve its own proposal or cross protected human approval gates.
- All results retain source, commit, artifact and task provenance as applicable.
- Workflow is compatible with SEM/Runner/Artifact/MCP contracts from DEV-TASK-036.
- No generic Workspace naming or duplicate execution runtime is introduced.

## Conflict policy

This Task owns collaboration workflow design only. It consumes but does not edit Domain Object, WorkPackage or cross-repository contract baselines. Shared semantics are raised as change proposals to their owning Task.

The Owner-confirmed constraints above are design inputs only. If they conflict with an accepted Domain Object, WorkPackage, SEM, Runner, Artifact or MCP contract, record the conflict and route a change proposal to the owning design Task; do not silently override that contract.

## Cognition context loaded

- `docs/cognition/README.md`
- `docs/cognition/loading-policy.md`
- `docs/cognition/kb.md`
- `docs/cognition/project-cognition.md` (ProjC)
- `docs/cognition/product-cognition.md` (PC)
- `docs/governance/feature-development-workflow.md`
- `docs/dev/agents/role-catalog.md`
- `docs/capabilities/audits/AI-COLLABORATION-RUN-EXECUTION-CURRENT-STATE-2026-12-07.md`
- `docs/dev/tasks/DEV-TASK-003-runner-integration-discovery.md`
- `docs/dev/plans/DEV-PLAN-007-design-first-portfolio-batch-execution-v1.md`

Repository documentation was read from Idevance/dev-ai-om mainline; the latest observed commit at the time of this update was `ef49873a7409af16078a58f2e216845ee113d14c`. The AI collaboration current-state audit cites ai-pm commit `c966f7ca421691e0676ccd965f38b81b46a35fa5` (2026-12-07); treat it as a historical source baseline and refresh source/PR/CI/runtime evidence when DEV-TASK-037 becomes eligible for activation. Cognition domain indexes currently cite an older AI-PM source baseline; do not treat those references as proof of current runtime behavior.

## Authorization boundary

Design only. Implementation, migrations, UI/API changes, PR, merge, deployment and release require separate explicit authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
- 2026-12-09: Added Owner-confirmed product/execution boundary, ordinary coding Harness policy, professional-capability allowlist and human-task fallback, and Runner observation-only/no-auto-initialization constraints as design inputs. Status remains **Proposed / Not Authorized**; dependencies DEV-TASK-031/032/036 remain unchanged.
