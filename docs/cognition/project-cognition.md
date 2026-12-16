# Project Cognition (ProjC)

- Status: **Existing technical cognition domain documented; known model constraints recorded**
- Canonical implementation domain: `projc.*`
- Source review baseline: [Idevance/ai-pm master](https://github.com/Idevance/ai-pm/tree/f040e94126f29132b48e8d1fde293a328c12ec42) (documentation/source inspection baseline; not a fresh runtime or CI verification).

> **Independent rewrite precedence (2026-12-16):** For the clean implementation in [`Idevance/congition`](https://github.com/Idevance/congition), the governing architecture is the [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md). This document is retained as domain/history/design evidence. Its legacy implementation details, schema, API, storage topology, physical model and migration plan are not constraints on the new implementation unless a detail is separately revalidated and adopted in a new service-specific contract. Current Owner-confirmed domain boundaries, security policies and CUT behavior remain governing inputs. The status and implementation references below describe this document's historical scope; they do not establish the status of the new rewrite.

## Purpose

Project Cognition captures the technical reality and structure of a particular project and its repositories. It helps agents understand the codebase environment before proposing requirements, architecture, implementation tasks or changes.

**Terminology:** Project Cognition is **ProjC**. Product Cognition is **PC**. These are separate domains with separate object taxonomies and authority boundaries.

**Historical terminology:** In early AI-PM/S01-04 materials, Project Cognition was abbreviated PC because Product Cognition had not yet been introduced as a separate concept. Product Cognition was added later and took the PC abbreviation in the dedicated `pc.*` domain; the Project technical-cognition domain was separated as `projc.*` / ProjC. This explains historical references where PC means Project Cognition. Do not apply today's abbreviation to old artifacts without checking their date and semantics.


## Current object model

The frozen ProjC object taxonomy contains three Project-scoped types:

- `repository` — repository identity and repository-level facts.
- `tech_stack` — languages, frameworks, runtimes, infrastructure and technology choices.
- `repository_module` — modules/components within a repository.

A repository module is not a Product Cognition `feature_module`. The frozen relationship registry contains `depends_on` (ProjC-internal) and `implements` (a Project-owned assertion from repository module to a Product PC feature module). The latter's confirmation authority remains ProjC even though the target endpoint is Product-owned.

The central [ProjC Data Model and Governance Baseline V1](PROJC-DATA-MODEL-AND-GOVERNANCE-BASELINE-V1.md) is the canonical domain model and governance reference. It records the 18-table aggregate family, proposal/publication lifecycle, source/evidence semantics, relationship ownership, conflict freeze, analysis handoff, and current migration evidence.

The implementation has 18 `projc.*` tables (13 in migration 0025, 5 in 0026). Later migrations 0030, 0035, 0036 and 0037 add immutable guards, identity constraints and 79 foreign-key edges. This supersedes older audit snapshots that described the schema as having no foreign keys or missing the cognition-revision immutable guard. The later implementation reports and migration files remain the detailed evidence.

Canonical evidence:
- [ProjC Object Registry Addendum V1.3](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/docs/architecture/four-domain/object-registry-v1.1-projc-addendum.md)
- [P3-D04-02 Step 5 Batch 1 Implementation and Verification Report](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/docs/audit/ia-2026-11-16/P3-D04-02-Step5-Batch1-实施与验证报告-V1.0.md)
- [ProjC formal-chain integration test](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/tests/projc_formal_chain.rs)
- [ProjC mirror-guard and FK inventory test](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/tests/projc_mirror_guards.rs)

## Operating profile

**Owner-provided design input (2026-12-09):** ProjC is expected to support frequent additions, frequent governed revisions and frequent reads because repositories, technology stacks, modules and implementation evidence change over time. A change to published cognition should create a new evidence-bearing revision/proposal and follow the human-governed publication path; it must not silently rewrite prior observations. Commit freshness and historical evidence remain important.

## Lifecycle and governance

ProjC follows a governed cognition lifecycle: draft/analysis output is not automatically active formal project truth. Formal decision and publication use human-governed paths and should preserve evidence, source and revision provenance.

Do not infer that a ProjC object is complete merely because repository discovery produced a candidate. Repository identity, technical stack claims and module boundaries should carry source/evidence and confidence. Unknown or stale repository facts must remain visibly unknown/stale rather than being promoted to fact.

## Known implementation constraints

The earlier P4 code-evidence package was pinned before the later ProjC hardening batches. Its findings of zero ProjC foreign keys and a missing cognition-revision immutable trigger are historical and have been superseded by later migrations:

- Migration 0030 adds immutable UPDATE/DELETE guards for `projc.cognition_revision` and `projc.version_member`.
- Migration 0035 adds the ProjC cognition-version DELETE guard.
- Migration 0036 adds ProjC primary/business identity constraints.
- Migration 0037 adds 79 foreign-key edges and 12 FK-reference uniqueness constraints; the Step 6 source report records a zero-orphan preflight before applying them.

The current test source `projc_mirror_guards.rs` documents migration coverage through 0037 and checks guard/constraint inventories. The 2026-11-18 Step 5/6 reports contain the historical PASS and human-acceptance evidence. This documentation migration did not rerun those tests or inspect production runtime state.

The ProjC implementation is not complete in every area: the V1.3 registry rates Source as INTEGRATED and Relationship/Conflict as IMPLEMENTED with production entry-point limitations; cross-schema resolver and retrieval remain open. See the central ProjC baseline for exact status and O-01…O-09 boundaries.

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

## CUT consumption and ProjC authority

ProjC is one of the three independent cognition authorities participating in the [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md).

- AI-PM dispatches every user-confirmed CUT to ProjC; AI-PM and the LLM do not pre-classify Project Cognition relevance.
- ProjC alone decides whether a CUT belongs to its Project technical cognition and whether it has value. It may accept or discard the candidate; `discarded` is a normal completed outcome.
- If ProjC accepts, it must complete the ProjC-owned Markdown change, commit it to ProjC's authoritative Git history, record the commit SHA and update locator, durably record the final result, and only then callback AI-PM with `accepted`.
- ProjC's own human-governed proposal/confirmation/publication rules remain in force. CUT confirmation does not bypass formal ProjC governance or grant AI/service principals human decision authority.
- ProjC owns temporary failure recovery. `failed` is reserved for a terminal determination that the request cannot be completed.
- ProjC may independently request an AI-PM Task for a follow-up issue. ProjC records the returned Task ID, source CUT ID and completion tracking in its own `todo.md`; AI-PM remains authoritative for Task identity and lifecycle.

**Content-authority alignment:** The target authority for ProjC cognition facts is Markdown + Git owned by ProjC. PostgreSQL may provide identity, workflow, approval/audit, request coordination and rebuildable projections, but must not become a competing authority for the cognition body. The current PostgreSQL-backed `projc.document_revision.content` path is a known deviation from this target. The Git-canonical storage and recovery path must be delivered before ProjC can report CUT `accepted` under the protocol.

ProjC remains Project-scoped, and ProjC retains authority over its own relationships (including `implements`) even when an endpoint references a PC-owned Product object.
