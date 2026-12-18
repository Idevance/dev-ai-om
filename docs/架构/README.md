# Idevance Architecture

This directory contains the central project-level architecture baselines and cross-system designs for Idevance.

## Current baselines

- [Cognition Retrieval Architecture Baseline V1](认知-检索-架构-基线-V1.md) — unified read-only retrieval across PC, KB and S02 Requirement endpoints; preserves domain ownership, deterministic policy validation, controlled traversal, evidence provenance and evaluation gates. Migration is partial; source implementation evidence remains authoritative.
- [AI-PM Product and System Architecture Baseline V1](Idevance-AI-PM-产品-与-系统-架构-基线-V1.md) — migrated summary of Product/Project boundaries, five-stage lifecycle, PA-06 human/Agent authority, PA-07 task orchestration and the current SEM/Runner/Harness/MCP boundary. Detailed legacy source documents remain under migration review.

## Related authoritative records

- [Execution Boundary: SEM, Runner, Harness and MCP](../认知/执行-边界-SEM-运行器-执行框架-MCP.md)
- [AI-PM SEM Architecture Migration Review](../治理/评审/AI-PM-SEM-架构-迁移-REVIEW-2026-12-16.md) — legacy SEM architecture reconciliation and protocol conflict disposition.
- [DEV-DECISION-008 — Multi-Task Parallel Execution](../开发/决策/DEV-决策-008-多-task-并行-执行.md)
- [Repository / Task Workspace Lifecycle Design V1](../设计/仓库-TASK-工作区-生命周期-设计-V1.md)
- [Documentation Authority and Migration Policy](../治理/DOCUMENTATION-权威-与-迁移-策略.md)
- [Cross-Repository Documentation Migration Register](../治理/跨-仓库-DOCUMENTATION-迁移-REGISTER.md)

## Maintenance rules

- Project-level architecture authority is centralized in this repository.
- Preserve each source document's original approval status and exact source revision.
- A migration summary does not silently supersede every section of a source document.
- Design intent is not implementation evidence; code, migrations, tests, CI and runtime facts must cite their exact implementation baseline.
- Record unresolved conflicts and migration disposition in the central migration register.
