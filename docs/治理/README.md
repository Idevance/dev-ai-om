# Idevance Governance

This directory contains project-wide governance policies and cross-repository control records.

## Authority and documentation

- [Documentation Authority and Migration Policy](DOCUMENTATION-权威-与-迁移-策略.md) — establishes `Idevance/dev-ai-om` as the single project-level documentation authority and defines how local documents are reviewed and migrated.
- [Cross-Repository Documentation Migration Register](跨-仓库-DOCUMENTATION-迁移-REGISTER.md) — tracks source documents, review status, central destinations and migration evidence.
- [SEM Authority Boundary Migration Review](评审/SEM-权威-边界-文档-迁移-REVIEW-2026-12-16.md) — source review identifying conflicts that prevent a safe wholesale migration.
- [AI-PM Product and Architecture Migration Review](评审/AI-PM-产品-与-架构-迁移-REVIEW-2026-12-16.md) — complete AI-PM result tree inventory (1,261 files), first full-text review, migration outputs and remaining queue.
- [AI-PM SEM Architecture Migration Review](评审/AI-PM-SEM-架构-迁移-REVIEW-2026-12-16.md) — review of 12 substantive SEM architecture documents, reusable safety/resource decisions and WSS/HTTP, bootstrap and MCP identity conflicts.
- [AI-PM KB / PC / ProjC Architecture Migration Review](评审/AI-PM-KB-PC-PROJC-架构-迁移-REVIEW-2026-12-16.md) — reconciliation of legacy KB/PC service, cognition, ProjC, retrieval and Markdown authority designs against the central cognition baselines.

## Owner decisions

- [IV-COG-REWRITE-002 — DEV-TASK-066 / PR #64 Authorization Reconciliation](决策/IV-COG-重构-002-DEV-TASK-066-PR64-对账-2026-12-17.md) — revokes the earlier ai-pm Product PC persistence authorization, aligns DEV-TASK-066 with the independent cognition rewrite, and directs PR #64 closure without merge.

## Rules

- Do not create competing project-level architecture, decision, policy or protocol authorities in implementation repositories.
- Preserve implementation repositories as the source of truth for code, migrations, tests, CI and runtime evidence.
- Migrate documents incrementally; preserve provenance and status; never silently rewrite historical decisions.
- A central Draft/Proposed document does not authorize implementation.
