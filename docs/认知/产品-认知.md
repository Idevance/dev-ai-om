# Product Cognition (PC)

- Status: **PC Product-scope boundary approved; current implementation remains Project-scoped pending detailed design and migration approval**
- Canonical implementation domain: `pc.*`
- Source baseline: [AI-PM current source](https://github.com/luqizheng/ai-pm/tree/1e85c77d75cf145838f1068f3c1850fe07261f3d)

> **Independent rewrite precedence (2026-12-16):** For the clean implementation in [`Idevance/congition`](https://github.com/Idevance/congition), the governing architecture is the [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md). This document is retained as domain/history/design evidence. Its legacy implementation details, schema, API, storage topology, physical model and migration plan are not constraints on the new implementation unless a detail is separately revalidated and adopted in a new service-specific contract. Current Owner-confirmed domain boundaries, security policies and CUT behavior remain governing inputs. The status and implementation references below describe this document's historical scope; they do not establish the status of the new rewrite.

## Purpose

Product Cognition is the structured, governed representation of what a product is and how it behaves. It provides stable product semantics that agents and people can use to reason about product scope, capability coverage, consistency and change impact.

**PC means Product Cognition.** It must not be used as shorthand for Project Cognition; that separate domain is ProjC.

**Historical terminology:** Early AI-PM materials used PC to mean Project Cognition before Product Cognition was introduced as a separate domain. The current `pc.*` schema and current canonical abbreviation PC mean Product Cognition. The historical Project Cognition technical domain is now `projc.*` / ProjC. Legacy `ai.cognition_*` and `ai.project_knowledge` artifacts are not renamed or reclassified solely from the old abbreviation; their semantics must be determined from their date, schema and owning workflow.


## Product knowledge represented

The current PC object taxonomy includes (subject to the canonical object-type registry):

- Product profile and product vision
- Business domains and business capabilities
- Feature modules and features
- Actors and scenarios
- Business processes
- Pages and interactions
- Domain objects and business rules
- Product decisions

These are structured cognition objects with typed relationships and versioned content, not merely tags or free-form descriptions.

## Operating profile

**Owner-provided design input (2026-12-09):** PC is expected to support frequent additions, frequent governed revisions and frequent reads as product scope, capabilities, processes and rules evolve. A “modification” to published cognition is represented by a new immutable revision/proposal and a human-governed publication, not an in-place rewrite of published history. Historical versions and decision provenance remain addressable.

## Lifecycle and authority

The recorded PC model separates identity, revision/proposal and published version concepts:

- Cognition object: stable identity and lifecycle.
- Cognition revision/document revision: versioned content.
- Proposal and proposal members: candidate changes and review workflow.
- Human decision/approval: formal governance gate.
- Cognition version/version members: immutable published snapshot.
- Relationship and evidence records: typed links and provenance.
- Write-operation ledger: idempotency and controlled mutation support.

AI can help produce draft objects and proposals. Formal decisions and publication are human-governed. A generated proposal or a successful analysis run is not itself published product truth.

Canonical model reference: [Product-scoped Product Cognition Data Model V1](../designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md). The historical [PC-01B V1.2 source model](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/docs/architecture/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md) remains a detailed compatibility source; its Project-scoped schema assumptions are superseded by PC-PROD-01.

## Scope and cross-project boundary

**Owner decision PC-PROD-01 (2026-12-08):** PC's canonical ownership scope is Product-scoped by `product_id`, referencing the existing `core.product` aggregate. ProjC remains Project-scoped by `project_id`; KB remains independent.

This is an approved target architecture boundary, not a statement that the current implementation has already changed. The inspected PC implementation and PC-01B V1.2 schema remain Project-scoped: `project_id` is required and the current PC tables do not carry `product_id`. Until a separately approved implementation/migration is completed, runtime behavior must be described as Project-scoped.

A Product may have multiple associated Projects. Product Cognition must have one canonical Product-level semantic identity rather than per-Project copies. Project-specific repository facts remain in ProjC and may reference Product PC objects through explicit, versioned, evidence-bearing relationships. A Product–Project association alone does not prove implementation.

See [Idevance Product Cognition Architecture V1](../designs/IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md) and [Product-scoped PC Data Model V1](../designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md).

## Governance update

**Team-wide governance baseline (2026-12-08):** Any active human member of the Product's owning Team may read, collaborate on, approve/reject and publish ordinary Product Cognition changes. One human confirmation is sufficient; the same person may author and confirm. Product Member membership is not required. AI/service principals may prepare proposals but cannot formally confirm or publish. Product lifecycle and protected operations retain their own controls.

**Implemented in merged source (ai-pm PR #55, merged 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3`):** PC formal authorization (`ensure_formal_authorized`) no longer requires Project Lead or an Approver Grant — any active human member of the Project's owning Team passes the gate (`ensure_governance_authorized`), and PC reads follow the Project's owning Team via the unified `CallerScope` visibility predicates. PC storage remains Project-scoped (`project_id`), per PC-PROD-01's staged plan; the Product-scoped *data model* migration is still pending and must not be described as implemented. Historical audits pinned to ai-pm `1e85c77d` predate this merge.

**Context/reference contract:** Product PC ownership remains Product-scoped, while ordinary read/collaboration access follows the owning Team. Product–Project links are not permission grants. See [PC-PROD Context and Reference Contract V1](../designs/PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md) and [Idevance AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md).

## Relationships to other domains

- PC ↔ KB: product objects can be supported by requirements, designs, ADRs and knowledge references through governed typed relationships.
- PC ↔ ProjC: product modules/features can be related to repository modules and technical implementation evidence.
- PC ↔ Requirements/Design/ADR: these remain independently governed business domains; PC may express product semantics and link to their authoritative objects.
- PC ↔ Product–Project association: association does not by itself change PC object ownership or publication authority.

## Current capability status

| Capability | Status | Qualification |
|---|---|---|
| Structured Product Cognition object taxonomy | `IMPLEMENTED` | Current source/domain audit identifies the PC object types |
| Revision/proposal/approval/published-version lifecycle | `IMPLEMENTED` | Domain model and lifecycle audit evidence exists; verify current route/test evidence for each path |
| Typed relationships and evidence | `IMPLEMENTED` | Domain model includes relationship/evidence records; not every proposed cross-domain edge is necessarily seeded |
| Product-wide shared cognition across multiple Projects | `PROPOSED` | Target scope approved; detailed model and implementation/migration remain pending |
| Automated product completeness/consistency analysis | `PARTIALLY_IMPLEMENTED` | Analysis/proposal mechanisms exist; do not infer all coverage checks or UX workflows are complete |

## Required discipline

Every new feature proposal should identify:
1. Which PC objects, capabilities, actors, scenarios, processes or rules it changes.
2. Whether the proposal changes product scope or only implementation detail.
3. Which requirements, designs, ADRs and KB knowledge support it.
4. Which existing PC objects may be impacted.
5. Whether a human decision or publication is required.

A feature discussion must not create a formal PC object or publish a cognition version without the relevant human approval path.


## Team-wide access target

All active human members of the Product's owning Team may read and collaborate on Product Cognition without Product Member or Project Member grants. Team Owner and Team Member have equal ordinary knowledge rights. Product membership remains useful for Product responsibility and lifecycle semantics, but is not a read ACL or routine PC approval gate.

**Implemented in merged source (ai-pm PR #55, merged 2026-12-13 as `44bd2be6`):** the runtime Project Lead / Approver gate has been replaced by owning-Team human membership for PC reads and formal confirmation. Because PC storage is still Project-scoped, "Product's owning Team" currently resolves through the bound Project's `team_id`; after the Product-scoped PC data model migration lands, the same gate resolves through `core.product.team_id`.


## External execution product boundary

The Owner-confirmed Idevance product boundary (2026-12-09) is recorded in [Execution Boundary: SEM, Runner, Harness and MCP](EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md). Product semantics:

- SEM manages Runner and the SEM-side execution lifecycle.
- Runner starts and supervises the external Harness process.
- Harness obtains Task/context and submits its result through MCP.
- MCP is the Task/result business-facing decision boundary and decides whether the submitted result is accepted under the AI-PM Delivery contract.
- AI-PM persists the accepted Delivery and governs Task lifecycle, review and any human acceptance.

This is a product responsibility contract, not a claim that every integration path is already implemented. Process exit, MCP-accepted submission and human review/acceptance are distinct events. SEM must not become the authority for Delivery acceptance.

## MCP identity channels and protected Product Cognition decisions

PC workflows exposed through MCP must distinguish authenticated principal identity from the channel and actor class of the current request. A CPK may resolve to its owning human principal for attribution/authorization purposes, but it remains a machine credential; it must not inherit that owner's interactive decision authority. Caller-supplied fields such as `confirmed_by` or `vetoed_by` are not identity evidence.

The intended operation split is:
- Agents/Harness may retrieve context and prepare or submit proposals through the supported MCP contract.
- Protected cognition decisions (confirm/veto/publish where the domain requires human approval) require a server-derived interactive-human decision context.
- MCP acceptance of a proposal or delivery submission is not equivalent to human approval or publication.

**Evidence status:** DEV-TASK-038-SECURITY-05 reports an MCP channel gate and regression tests merged through ai-pm PR #55 on 2026-12-13 (final PR HEAD `9be9817075ac57f0dc27deaf0efbf8928d2175fb`, merge commit `44bd2be64838032f409708d817d80c7959c0ded3`). This is merged-source evidence, but it does not change DEV-TASK-027's pinned source baseline `1e85c77d`, which predates the merge.

## CUT consumption and PC authority

PC is one of the three independent cognition authorities participating in the [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md).

- AI-PM dispatches every user-confirmed CUT to PC; AI-PM and the LLM do not pre-classify Product Cognition relevance.
- PC alone decides whether a CUT belongs to Product Cognition and whether it has value. PC may accept or discard it; `discarded` is a normal completed outcome.
- If PC accepts, it must complete the PC-owned Markdown change, commit it to PC's authoritative Git history, record the commit SHA and update locator, durably record the final result, and only then callback AI-PM with `accepted`.
- PC's existing human-governed proposal/confirmation/publication rules remain in force. A user-confirmed CUT is permission to evaluate and process the candidate, not an automatic approval of a protected PC decision or publication.
- PC handles temporary failures and recovery internally. `failed` is reserved for a terminal determination that the request cannot be completed.
- PC may independently request an AI-PM Task for a follow-up issue. PC records the returned Task ID, source CUT ID and completion tracking in its own `todo.md`; AI-PM remains authoritative for Task identity and lifecycle.

**Content-authority alignment:** Owner direction establishes Markdown + Git as the canonical authority for PC business cognition facts. Database records may support identity, workflow, approval/audit, lookup and rebuildable projections, but must not become a competing authority for PC business content. Existing PostgreSQL-backed PC content and the current Project-scoped implementation are recorded implementation/migration gaps relative to the approved Product-scoped and Git-canonical target; this section does not claim those migrations are complete.

The CUT protocol does not change PC's Product ownership boundary, the distinction between PC Feature Modules and ProjC Repository Modules, or the protected human decision rules.
