# Idevance Architecture

This directory contains the central project-level architecture baselines and cross-system designs for Idevance.

## Current baselines

- [Cognition Retrieval Architecture Baseline V1](COGNITION-RETRIEVAL-ARCHITECTURE-BASELINE-V1.md) — unified read-only retrieval across PC, KB and S02 Requirement endpoints; preserves domain ownership, deterministic policy validation, controlled traversal, evidence provenance and evaluation gates. Migration is partial; source implementation evidence remains authoritative.
- [AI-PM Product and System Architecture Baseline V1](IDEVANCE-AI-PM-PRODUCT-AND-SYSTEM-ARCHITECTURE-BASELINE-V1.md) — migrated summary of Product/Project boundaries, five-stage lifecycle, PA-06 human/Agent authority, PA-07 task orchestration and the current SEM/Runner/Harness/MCP boundary. Detailed legacy source documents remain under migration review.

## Related authoritative records

- [Execution Boundary: SEM, Runner, Harness and MCP](../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md)
- [AI-PM SEM Architecture Migration Review](../governance/reviews/AI-PM-SEM-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md) — legacy SEM architecture reconciliation and protocol conflict disposition.
- [DEV-DECISION-008 — Multi-Task Parallel Execution](../dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md)
- [Repository / Task Workspace Lifecycle Design V1](../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md)
- [Documentation Authority and Migration Policy](../governance/DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md)
- [Cross-Repository Documentation Migration Register](../governance/CROSS-REPOSITORY-DOCUMENTATION-MIGRATION-REGISTER.md)

## Maintenance rules

- Project-level architecture authority is centralized in this repository.
- Preserve each source document's original approval status and exact source revision.
- A migration summary does not silently supersede every section of a source document.
- Design intent is not implementation evidence; code, migrations, tests, CI and runtime facts must cite their exact implementation baseline.
- Record unresolved conflicts and migration disposition in the central migration register.
