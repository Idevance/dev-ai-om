# DEV-DECISION-004 — External Harness and Human Specialist Execution Boundary

- Status: Owner-confirmed working direction; formal product/architecture approval pending
- Date: 2026-12-09
- Goal: DEV-GOAL-001
- Related Requirement: [DEV-REQ-003](../requirements/DEV-REQ-003-ai-collaboration-external-execution-workflow.md)
- Related Design Task: [DEV-TASK-037](../tasks/DEV-TASK-037-ai-collaboration-task-execution-workflow-design.md)

## Decision

Idevance is the project-management and collaboration control plane. It does not build or own a general-purpose code-execution Agent/Harness runtime. Actual professional execution is performed by external Harness tools or by a human using tools of their choice.

### Ordinary coding

- No Harness registry is required.
- No Harness registration or selection step is required in Idevance.
- Users may use any suitable Harness available to them (examples include DSH, Codex, OpenCode, Trae and Claude Code).
- Idevance manages Task/context handoff, coordination, result/evidence intake, review and acceptance.

### Professional creative capabilities

- Image, video and music capabilities may use a minimal allowlist to recognize known suitable Harness options.
- The allowlist is advisory capability-recognition metadata only; it is not a registration requirement and does not restrict user choice.
- If no allowlisted capability is available, AI Project Lead creates or proposes a human-execution Task using the existing Task model.
- The human may use any Harness or external service, including one outside the allowlist, then upload the resulting artifact to Idevance.
- Artifact upload is evidence submission, not automatic review, acceptance or Task completion.

### Runner target-machine behavior

- Runner may perform lightweight, read-only inspection of relevant installed tools and basic availability/version where safely detectable.
- Results are Available, Unavailable or Unknown; missing tools/prerequisites produce a warning that identifies the missing item and affected capability.
- The user maintains the target machine and installs, upgrades, configures and authenticates tools.
- V1.0 excludes automatic installation, upgrade, configuration, credential setup, repair and environment initialization.
- Observation does not grant permission to modify the target machine; an unavailable optional tool must not block unrelated capabilities.

## Rationale

A Harness registry and mandatory selection flow would add administration without helping ordinary coding work, where users already have preferred tools. Professional creative work may depend on specialized capabilities, but Idevance should recognize capability availability without controlling the user's tool choice. A human Task and artifact upload provide a simple fallback without building another execution platform or duplicate Task aggregate.

## Consequences

- Runner remains an environment observer/integration component, not a provisioning manager or execution-runtime owner.
- SEM/MCP remain communication/control interfaces; they do not become execution runtimes.
- Task, Run, Delivery, Review and Human Acceptance retain distinct meanings and authority.
- DEV-TASK-037 must consume this direction while remaining dependency-gated; this decision does not activate that Task or authorize implementation.
- Any conflict with accepted domain or cross-repository contracts must be raised to the owning design Task rather than silently overriding it.

## Change history

- 2026-12-09 — Recorded the Owner-confirmed working direction from the Project Control Session. Formal product/architecture approval and implementation remain separate gates.
