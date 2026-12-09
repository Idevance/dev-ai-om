# DEV-REQ-003 — AI Collaboration and External Execution Workflow

- Status: Proposed
- Goal: DEV-GOAL-001
- Source: 2026-12-09 Project Control Session owner discussion
- Related design Task: [DEV-TASK-037](../tasks/DEV-TASK-037-ai-collaboration-task-execution-workflow-design.md)
- Priority: P1; sequencing remains dependency-gated

## Requirement

Idevance must provide AI-driven project management and collaboration while leaving professional execution to external Harness tools or human-selected tools. Idevance is the project-management/control plane, not a general-purpose code-execution Agent or Harness runtime.

## Required behavior

1. AI Project Lead understands project context, maintains knowledge, analyzes requirements, plans and coordinates Tasks, tracks progress/risks/dependencies, and manages delivery evidence, review and human acceptance.
2. Idevance does not build, own or operate a general-purpose coding/execution Agent runtime. DSH, Codex, OpenCode, Trae, Claude Code and other suitable external Harness tools are examples, not a closed supported list.
3. Ordinary coding Tasks do not require Harness registration, a Harness registry entry, or a product-level Harness selection step. Users may use any suitable Harness available to them.
4. Runner may perform lightweight, read-only observation of relevant tools on a target machine. It may report Available, Unavailable or Unknown, including detectable version/basic availability. Missing tools/prerequisites produce a clear warning and affected-capability explanation.
5. Runner environment observation does not authorize installation or modification. V1.0 does not automatically install, upgrade, configure, authenticate, repair or initialize target-machine tools. The user maintains the machine and its tools.
6. Some professional non-code capabilities (initially image, video and music creation/editing) may use a minimal capability allowlist to recognize suitable Harness options. The allowlist is advisory capability metadata, not mandatory Harness registration and not a restriction on user choice.
7. If a required professional capability is not available through the allowlist, AI Project Lead creates or proposes a human-execution Task using the existing Task model. Do not introduce a parallel HumanTask aggregate without a proven domain gap.
8. The human may use any Harness or external service, including tools outside the allowlist, and uploads the resulting artifact to Idevance.
9. The human Task records purpose, inputs/reference material, expected artifact type and only necessary format/quality constraints. Uploaded artifacts retain Task association, provenance and review/acceptance linkage. Upload alone does not mean acceptance or Task completion.
10. External execution, delivery submission, review and human acceptance remain distinct lifecycle facts. Harness output is evidence/input, not authoritative Task status or automatic acceptance.
11. Runner/SEM/MCP integrations may support communication, dispatch, identity, supervision and evidence transport, but do not become the external Harness execution runtime.
12. Human authorization and protected-action approval gates remain mandatory; AI cannot approve its own proposal.

## Acceptance criteria

- Ordinary coding work proceeds without a Harness registry or Idevance Harness-selection step.
- A suitable external Harness can be used without becoming a registered Idevance product entity.
- Runner reports detectable environment state and missing-tool warnings without modifying the target machine.
- A missing optional tool does not block unrelated available capabilities.
- Professional capability recognition is allowlist-based but user tool choice remains unrestricted.
- Missing allowlisted capability results in a human-execution Task, not a failed attempt to provision a Harness.
- A human can upload an artifact produced by any chosen tool; provenance and acceptance remain traceable.
- Uploaded artifacts are reviewed/accepted through the applicable workflow and are not auto-accepted.
- Idevance has no Idevance-owned general-purpose code execution runtime.
- Existing Task/WorkPackage/TaskPlan/Run/Delivery/Review/Acceptance semantics are reused rather than duplicated.
- Protected human approval gates and project/tenant boundaries remain intact.

## Constraints and non-goals

- No Harness registry for ordinary coding tools.
- No mandatory Harness registration or selection for coding Tasks.
- No automatic target-machine initialization/provisioning/repair in V1.0.
- No credential harvesting or management as part of environment inspection.
- No parallel HumanTask or duplicate TaskExecution aggregate absent a separately proven domain need.
- No implementation authorization is granted by this Proposed Requirement.
- Detailed integration contracts remain owned by the relevant cross-repository design work; this Requirement does not override accepted SEM, Runner, Artifact or MCP contracts.

## Originating discussion

On 2026-12-09, the Owner confirmed that Idevance must not become an execution Agent platform; users invoke external Harness tools. The Owner further confirmed that ordinary coding requires no Harness selection, professional creative capabilities may use a capability allowlist, and missing professional capability should fall back to a human Task with artifact upload. Runner should inspect and warn only; automatic initialization is deferred.
