# Idevance Governance

This directory contains project-wide governance policies and cross-repository control records.

## Authority and documentation

- [Documentation Authority and Migration Policy](DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md) — establishes `Idevance/dev-ai-om` as the single project-level documentation authority and defines how local documents are reviewed and migrated.
- [Cross-Repository Documentation Migration Register](CROSS-REPOSITORY-DOCUMENTATION-MIGRATION-REGISTER.md) — tracks source documents, review status, central destinations and migration evidence.
- [SEM Authority Boundary Migration Review](reviews/SEM-AUTHORITY-BOUNDARY-DOCUMENT-MIGRATION-REVIEW-2026-12-16.md) — first source-document review; identifies conflicts that prevent a safe wholesale migration.

## Rules

- Do not create competing project-level architecture, decision, policy or protocol authorities in implementation repositories.
- Preserve implementation repositories as the source of truth for code, migrations, tests, CI and runtime evidence.
- Migrate documents incrementally; preserve provenance and status; never silently rewrite historical decisions.
- A central Draft/Proposed document does not authorize implementation.
