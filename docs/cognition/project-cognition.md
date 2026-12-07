# Project Cognition (ProjC)

- Status: **Existing technical cognition domain documented; known model constraints recorded**
- Canonical implementation domain: `projc.*`
- Source baseline: [AI-PM current source](https://github.com/luqizheng/ai-pm/tree/c966f7ca421691e0676ccd965f38b81b46a35fa5)

## Purpose

Project Cognition captures the technical reality and structure of a particular project and its repositories. It helps agents understand the codebase environment before proposing requirements, architecture, implementation tasks or changes.

**Terminology:** Project Cognition is **ProjC**. Product Cognition is **PC**. These are separate domains with separate object taxonomies and authority boundaries.

## Current object model

The cited implementation audit identifies three ProjC object types:

- `repository` — repository identity and repository-level facts.
- `tech_stack` — languages, frameworks, runtimes, infrastructure and technology choices.
- `repository_module` — modules/components within a repository.

A repository module is not a Product Cognition `feature_module`. They represent different concepts and may be linked through an explicit typed relationship.

The current schema audit records 18 `projc.*` tables, a proposal/publication model, and typed relations including:
- `depends_on` — within the project-cognition domain.
- `implements` — repository module to Product Cognition feature module, with explicit cross-domain ownership.

Canonical evidence:
- [P4 current cognition architecture audit](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/audit/ia-2026-11-16/P4-03-00-current-cognition-architecture-audit-v1.1.md)
- [PC / ProjC code evidence package](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/audit/phase4-2026-11-16/P4-03-Phase2-V1.1-Independent-Review-Package/05-PC-ProjC-Code-Evidence.md)
- [ProjC formal-chain integration test](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/projc_formal_chain.rs)

## Lifecycle and governance

ProjC follows a governed cognition lifecycle: draft/analysis output is not automatically active formal project truth. Formal decision and publication use human-governed paths and should preserve evidence, source and revision provenance.

Do not infer that a ProjC object is complete merely because repository discovery produced a candidate. Repository identity, technical stack claims and module boundaries should carry source/evidence and confidence. Unknown or stale repository facts must remain visibly unknown/stale rather than being promoted to fact.

## Known implementation constraints

The cited code evidence package records:
- `projc.*` has 18 tables and the three object types above.
- Its tables use CHECK constraints, triggers and partial unique indexes; the audit observed no foreign keys in the ProjC schema.
- The audit found an immutability-guard asymmetry: unlike the PC cognition revision, the ProjC cognition revision did not have an equivalent immutable trigger in the inspected baseline.
- The formal model and source review should continue to track that integrity gap; this summary does not claim it has since been repaired.

These are source-baseline observations, not timeless guarantees. Re-check migrations and code before relying on them for a new implementation.

## Relationships to other domains

- ProjC ↔ PC: explicit relationship connects technical repository modules to product feature modules; do not collapse the two module taxonomies.
- ProjC ↔ KB: technical knowledge, architecture records and decisions may be linked as supporting knowledge through governed cross-domain relationships.
- ProjC ↔ Repository/Source: repository metadata and code evidence must retain exact source location and observed commit where practical.
- ProjC ↔ Requirements/Design/ADR/Tasks: these objects remain independently owned; ProjC provides technical context and impact links.

## Required discipline for feature discussions

Before designing a change that touches code or architecture:
1. Identify affected repositories and repository modules.
2. Load the relevant tech stack and integration constraints.
3. Identify code evidence and the commit baseline used.
4. Check dependencies and existing implementation boundaries.
5. Link the impacted PC features, Requirements, Designs and ADRs.
6. Mark any uninspected repository/module facts as unknown.
