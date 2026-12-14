# Project Cognition (ProjC)

- Status: **Existing technical cognition domain documented; known model constraints recorded**
- Canonical implementation domain: `projc.*`
- Source baseline: [AI-PM current source](https://github.com/luqizheng/ai-pm/tree/1e85c77d75cf145838f1068f3c1850fe07261f3d)

## Purpose

Project Cognition captures the technical reality and structure of a particular project and its repositories. It helps agents understand the codebase environment before proposing requirements, architecture, implementation tasks or changes.

**Terminology:** Project Cognition is **ProjC**. Product Cognition is **PC**. These are separate domains with separate object taxonomies and authority boundaries.

**Historical terminology:** In early AI-PM/S01-04 materials, Project Cognition was abbreviated PC because Product Cognition had not yet been introduced as a separate concept. Product Cognition was added later and took the PC abbreviation in the dedicated `pc.*` domain; the Project technical-cognition domain was separated as `projc.*` / ProjC. This explains historical references where PC means Project Cognition. Do not apply today's abbreviation to old artifacts without checking their date and semantics.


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

## Operating profile

**Owner-provided design input (2026-12-09):** ProjC is expected to support frequent additions, frequent governed revisions and frequent reads because repositories, technology stacks, modules and implementation evidence change over time. A change to published cognition should create a new evidence-bearing revision/proposal and follow the human-governed publication path; it must not silently rewrite prior observations. Commit freshness and historical evidence remain important.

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

## Product Cognition boundary

ProjC remains Project-scoped. A Project repository module may assert that it implements a Product Cognition feature module through an explicit, evidence-bearing implements relationship. The assertion is owned and confirmed by ProjC/Project; it does not approve or mutate the Product PC endpoint. A Product–Project association is required for new Project-originated contribution assertions but does not grant or restrict ordinary human read access. Active human members of the owning Team can read ProjC and linked Product PC under the Team-wide access baseline; Project Member rows remain responsibility/assignment metadata.

The target context/reference policy is documented in [PC-PROD Context and Reference Contract V1](../designs/PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md), governed by [Idevance AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md). Team Members of the Project's owning Team can read ProjC without Project Member grants; Agent access remains bound to explicit Project assignment.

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


## Team-wide access target

ProjC remains Project-owned data, but ordinary human read/collaboration access follows the owning Team. Any active human Team Member may read a Project's ProjC and related implementation evidence without a Project Member grant. Project roles remain useful for responsibility, task assignment and project lifecycle semantics, not as a second routine knowledge ACL. AI/Runner identities remain restricted to explicit Project bindings and capabilities.


## Team-wide confirmation target

Any active human Team Member of the Project's owning Team may create, review, confirm and publish ordinary ProjC knowledge changes, including author self-confirmation. Project Lead and Project Approver are not additional gates for ordinary ProjC formalization. Product Cognition remains a separate Product-owned endpoint: confirming a ProjC `implements` assertion records the Project's implementation fact but does not approve or modify the referenced Product PC object. AI/Agent/Service principals may propose but cannot perform the human confirmation. Preserve revision immutability, source/evidence provenance, CAS, audit and publication lifecycle checks.

**Implemented in merged source (ai-pm PR #55, merged 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3`):** the ProjC formal gate (`ensure_formal_authorized`) and read visibility now use owning-Team human membership via the shared `ensure_governance_authorized` rewrite and `CallerScope` predicates. Project Member rows remain responsibility/assignment metadata. Historical audits pinned to ai-pm `1e85c77d` predate this merge.


## AI-PM execution integration: SEM → Runner → Harness → MCP

The Owner-confirmed technical responsibility chain is documented in [Execution Boundary: SEM, Runner, Harness and MCP](EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md).

For this Project's implementation evidence:

- AI-PM creates the Task and supplies the execution context.
- SEM manages the Runner-facing dispatch and execution lifecycle.
- Runner starts/supervises Harness on the target machine.
- Harness calls MCP to retrieve Task/context and submit results.
- MCP decides whether the result submission is accepted under the AI-PM Delivery contract.
- AI-PM persists accepted Delivery facts and applies Task/review transitions.

ProjC should track the concrete API/tool contracts, state writers, event/outbox behavior, source commits and tested failure/recovery paths. Do not infer implementation completeness from this architecture statement. In particular, distinguish Runner-reported process exit, MCP-accepted Delivery submission and AI-PM review/human acceptance. SEM execution status is not itself Delivery acceptance.

## Project Cognition: MCP actor attribution and decision-channel boundary

The Project execution chain uses MCP for Harness task/context retrieval and result submission. The MCP caller context must preserve both the authenticated principal and the request channel. A Runner/Harness CPK can resolve to the credential owner's principal; that does not make the Harness an interactive human and must not grant it protected human-decision authority.

Keep these facts separate in Project Cognition and audit records:
1. **Principal identity** — the server-resolved subject associated with the credential.
2. **Credential/channel** — for example, interactive JWT versus client credential/CPK.
3. **Operation** — ordinary task/result submission versus protected human decision.
4. **Business outcome** — MCP accepted/rejected submission, followed separately by AI-PM review and any human acceptance.

DEV-TASK-038-SECURITY-05 reports that MCP applies a channel gate to protected confirm/veto operations while ordinary proposal/document submission remains available to machine callers. This implementation was merged through ai-pm PR #55 on 2026-12-13 (final PR HEAD `9be9817075ac57f0dc27deaf0efbf8928d2175fb`, merge commit `44bd2be64838032f409708d817d80c7959c0ded3`). This merged evidence does not change DEV-TASK-027's pinned baseline `1e85c77d`, which predates the merge.
