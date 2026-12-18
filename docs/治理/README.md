# Idevance Governance

This directory contains project-wide governance policies and cross-repository control records.

## Authority and documentation

- [Documentation Authority and Migration Policy](DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md) — establishes `Idevance/dev-ai-om` as the single project-level documentation authority and defines how local documents are reviewed and migrated.
- [Cross-Repository Documentation Migration Register](CROSS-REPOSITORY-DOCUMENTATION-MIGRATION-REGISTER.md) — tracks source documents, review status, central destinations and migration evidence.
- [SEM Authority Boundary Migration Review](reviews/SEM-AUTHORITY-BOUNDARY-DOCUMENT-MIGRATION-REVIEW-2026-12-16.md) — source review identifying conflicts that prevent a safe wholesale migration.
- [AI-PM Product and Architecture Migration Review](reviews/AI-PM-PRODUCT-AND-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md) — complete AI-PM result tree inventory (1,261 files), first full-text review, migration outputs and remaining queue.
- [AI-PM SEM Architecture Migration Review](reviews/AI-PM-SEM-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md) — review of 12 substantive SEM architecture documents, reusable safety/resource decisions and WSS/HTTP, bootstrap and MCP identity conflicts.
- [AI-PM KB / PC / ProjC Architecture Migration Review](reviews/AI-PM-KB-PC-PROJC-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md) — reconciliation of legacy KB/PC service, cognition, ProjC, retrieval and Markdown authority designs against the central cognition baselines.

## Owner decisions

- [IV-COG-REWRITE-002 — DEV-TASK-066 / PR #64 Authorization Reconciliation](decisions/IV-COG-REWRITE-002-DEV-TASK-066-PR64-RECONCILIATION-2026-12-17.md) — revokes the earlier ai-pm Product PC persistence authorization, aligns DEV-TASK-066 with the independent cognition rewrite, and directs PR #64 closure without merge.

## Rules

- Do not create competing project-level architecture, decision, policy or protocol authorities in implementation repositories.
- Preserve implementation repositories as the source of truth for code, migrations, tests, CI and runtime evidence.
- Migrate documents incrementally; preserve provenance and status; never silently rewrite historical decisions.
- A central Draft/Proposed document does not authorize implementation.
