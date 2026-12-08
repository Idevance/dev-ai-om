# Idevance Cognition System

- Status: **Product-level documentation baseline; formal runtime scope gaps remain**
- Product: **Idevance**
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Last AI-PM source baseline reviewed: `master @ c966f7ca421691e0676ccd965f38b81b46a35fa5` (2026-12-07)

This directory defines the meaning, boundaries, source-of-truth rules and loading workflow for the three cognition domains used across Idevance. It is a curated product/architecture baseline, not a copy of source code and not a claim that every designed workflow is complete.

## Idevance product structure

Idevance is the Product. Its five Projects are AI-PM, SEM, Runner, Artifact and LMMS. The repository [dev-ai-om](https://github.com/Idevance/dev-ai-om) is the product/development documentation home, not a sixth Project. The `mcp` repository is a supporting communication integration, not an independent Project.

## The three cognition domains

| Domain | Canonical short name | Purpose | Primary authority |
|---|---|---|---|
| Knowledge Base | **KB** | Documents, revisions, memories, references, reusable knowledge and retrieval evidence | `kb.*` domain and its service/lifecycle |
| Product Cognition | **PC** | What the Idevance Product is: vision, business domains, capabilities, modules, features, actors, scenarios, processes, rules and product decisions | `pc.*` domain |
| Project Cognition | **ProjC** | What each specific Project/repository is: repositories, technology stack, repository modules and their evidence/relations | `projc.*` domain |

**Terminology warning:** PC means Product Cognition, not Project Cognition. Project Cognition is ProjC. Do not collapse PC and ProjC or use the ambiguous abbreviation “PC” for a project.

## Documents

- [KB — Knowledge Base](kb.md)
- [Product Cognition — PC](product-cognition.md)
- [Project Cognition — ProjC](project-cognition.md)
- [Idevance cognition candidate register](candidates/idevance/README.md) — documentation candidates for Product-level PC, five Project ProjC slices and shared KB questions; not formal records.
- [Cognition Authoring Standard](authoring-standard.md) — proposed common rules for authoring, evidence, provenance, relationships and review
- Templates:
  - [PC object template](templates/pc-object-template.md)
  - [ProjC object template](templates/projc-object-template.md)
  - [KB document template](templates/kb-document-template.md)
- [Cognition loading policy](loading-policy.md)
- [Feature development workflow](../governance/feature-development-workflow.md)
- [AI-PM implemented capability baseline](../capabilities/ai-pm-capability-baseline.md)

## Cross-domain relationship

- KB holds reusable knowledge and evidence. It is not a substitute for structured product or project cognition.
- PC describes Idevance Product semantics and product structure.
- ProjC describes each Project's technical environment and repository facts.
- Requirements, Design, ADR, Tasks and execution records remain their own business domains. They may link to KB, PC and ProjC; they must not be silently reclassified as cognition objects.
- Unified Retrieval is a cross-domain read/assembly capability. It does not merge ownership or formal confirmation authority.

## Status vocabulary

Use the following labels in all capability documentation:

- `IMPLEMENTED`: current default-branch source and tests provide direct evidence for the stated behavior.
- `PARTIALLY_IMPLEMENTED`: a meaningful subset exists; explicitly list missing paths or constraints.
- `DESIGNED`: an approved or stable design exists, but implementation is not proven.
- `PROPOSED`: an option or draft awaiting decision/approval.
- `UNKNOWN`: evidence has not been inspected sufficiently.
- `DEPRECATED`: explicitly retired; retain provenance and replacement.

A merged document, schema table, route, PR description or passing isolated test is not by itself proof of end-to-end capability. Every implementation claim must identify its evidence and scope.

## Authority and maintenance

- This repository owns the Idevance product-level cognition contract, terminology, cross-domain boundaries, loading policy and feature workflow.
- AI-PM source owns code, database migrations, API behavior, automated tests, CI and runtime facts.
- Detailed legacy design records remain linked to their canonical source until a separately reviewed migration explicitly moves them. This directory summarizes and indexes; it must not silently fork those records.
- Human confirmation remains mandatory for formal knowledge publication, formal cognition decisions/publication, product/architecture decisions and final acceptance as defined by the relevant domain contract.
