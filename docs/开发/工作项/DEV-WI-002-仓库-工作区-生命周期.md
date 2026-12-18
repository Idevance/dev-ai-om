# DEV-WI-002 — Repository and Task Workspace Lifecycle

- Status: Proposed
- Goal: DEV-GOAL-001
- Related Requirement: [DEV-REQ-002](../requirements/DEV-REQ-002-repository-workspace-lifecycle.md)
- Origin: 2026-12-07 project-owner discussion

## Intended outcome

Define and eventually deliver safe, reproducible and resource-aware Git Repository and Task Workspace management across AI-PM and its execution infrastructure.

## Work boundaries

This WorkPackage groups related discovery and design work and may organize multiple independently tracked Tasks. It does not authorize implementation in AI-PM, SEM, Runner or MCP repositories.

## Initial Tasks

- [DEV-TASK-012 — Investigate current repository/workspace lifecycle](../tasks/DEV-TASK-012-workspace-lifecycle-discovery.md)
- [DEV-TASK-013 — Design repository and Task workspace lifecycle](../tasks/DEV-TASK-013-workspace-lifecycle-design.md)
- [DEV-TASK-014 — Design Runner cleanup authorization and protocol](../tasks/DEV-TASK-014-runner-cleanup-contract-design.md)

## Completion conditions

- Existing Git/Workspace behavior and ownership boundaries are verified across relevant repositories.
- Repository, Worktree and Task relationships and lifecycle transitions are documented.
- Cleanup eligibility, authorization, Runner enforcement, reporting and failure handling are specified.
- Human owner confirms any formal architecture or cross-project contract changes before implementation.


> Terminology: this record represents a **WorkPackage** under DEV-DECISION-003. The legacy `DEV-WI-*` identifier is retained to avoid breaking existing references; it does not mean this record represents the old `core.work_item` registry entry (WorkObjectEntry).
