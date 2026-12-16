# Knowledge Base (KB)

- Status: **Baseline consolidated; implementation details require continuing evidence refresh**
- Canonical implementation domain: `kb.*`
- Source baseline: [AI-PM current source](https://github.com/Idevance/ai-pm/tree/1e85c77d75cf145838f1068f3c1850fe07261f3d)

> **Independent rewrite precedence (2026-12-16):** For the clean implementation in [`Idevance/congition`](https://github.com/Idevance/congition), the governing architecture is the [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md). This document is retained as domain/history/design evidence. Its legacy implementation details, schema, API, storage topology, physical model and migration plan are not constraints on the new implementation unless a detail is separately revalidated and adopted in a new service-specific contract. Current Owner-confirmed domain boundaries, security policies and CUT behavior remain governing inputs. The status and implementation references below describe this document's historical scope; they do not establish the status of the new rewrite.

## Purpose

KB manages knowledge assets and their provenance. Its conceptual scope includes Sources, Documents and immutable Document Revisions, working-context Memories and immutable Memory Revisions/References, indexing state, and links to the projects that consume knowledge. Documents preserve durable knowledge; Memories primarily provide concise, freshness-sensitive context for ongoing work.

KB is not the same thing as Product Cognition (PC) or Project Cognition (ProjC). A product capability belongs to PC; repository and technology facts belong to ProjC; reusable documents and memories belong to KB. Requirements, ADRs and Tasks retain their own domain ownership even when they are indexed or referenced by KB.

## Operating profile and scale

**Owner-provided working principle (2026-12-09; design input to be validated, not yet a frozen storage decision):**

- KB is **read-heavy and append-heavy, with relatively few modifications**. It is expected to grow into a large, long-lived historical knowledge corpus.
- PC and ProjC are **add / revise / read** domains: their structured cognition changes more frequently as product intent and project technical reality evolve.
- KB must optimize for preserving, locating, citing and comparing accumulated history. A correction or new understanding should normally add a new source/document revision/memory revision or an explicit supersession relationship, not erase or silently rewrite prior knowledge.
- PC and ProjC must support frequent governed changes through immutable revisions, proposals, human decisions and published snapshots. “Frequently modified” means frequent new revisions, not in-place mutation of published facts.
- KB's scale means retrieval, indexing, deduplication, ingestion idempotency, retention, authority filtering and historical/current separation are first-class architectural concerns, not later UI enhancements.

This profile does **not** yet decide partitioning, archival tiers, retention/deletion policy, vector activation, or a specific database/storage engine. Those require measured corpus size, file-size distribution, query patterns, retention/legal requirements and operational evidence.

## Historical architecture: llm_wiki to the current hybrid

The original KB direction was influenced by **llm_wiki**. The historical AI-PM design record dated 2026-11-09 shows that the architecture evolved toward a hybrid rather than a literal copy of llm_wiki:

1. **Knowledge production borrowed llm_wiki's operating loop:** ingest, index and lint; preserve immutable raw sources; incrementally process by content hash; generate navigable knowledge and detect stale, orphaned or conflicting material.
2. **Retrieval borrowed PageIndex's hierarchical navigation model:** document/section hierarchy, anchors and bounded evidence retrieval, with keyword/full-text retrieval and later optional vector channels.
3. **Governance remained AI-PM-native:** generated material lands as draft/candidate revisions and proposals, then passes human confirmation; LLMs must not directly overwrite source files or publish formal cognition.
4. **Version history was a deliberate differentiator:** the design explicitly rejected flattening successive versions of policies/instructions into one wiki page. A stable document/family identity and append-only revisions preserve superseded history; ordinary current retrieval should prioritize the current published revision, while historical retrieval must remain possible when requested.
5. **Structured cognition remains separate:** KB retains sources, extracted documents and reusable memory; product meaning and technical project facts are proposed into PC and ProjC respectively, each under its own lifecycle and authority.

Historical reference: AI-PM `docs/architecture/knowledge-services/kb-pc-knowledge-layer-model-selection-v1.md` (2026-11-09; recorded as a selection/decision draft, not proof that every proposed operation was implemented). The design's intended mapping was Original Sources → `kb.source`, extracted/wiki-like content → `kb.document_revision`, structured knowledge → `kb.memory` and governed PC/ProjC candidates. It also called for an index/catalog view and lint operations; current code evidence does not establish that the full llm_wiki-style ingest/index/lint loop or a complete Wiki page/catalog workflow is operational.

### What changed in implementation

The later implementation materialized important parts of that design:
- `kb.source` / `kb.source_project`: source identity and project association.
- `kb.document` / `kb.document_revision`: document identity, revision lifecycle and parsed/curated content; current `kb.*` stores content in PG as a known deviation from the Markdown + Git target.
- `kb.memory` / `kb.memory_revision` / `kb.memory_ref`: structured memory proposals, human review and typed references.
- Section FTS and RetrievalPort foundations: searchable derived projections and evidence-aware retrieval.

But it did **not** complete the original target end-to-end. In particular, the legacy Git-backed `ai.project_document` stack and newer PostgreSQL-content-backed `kb.document` stack coexist; extraction-to-memory generation and a complete lint/catalog loop have documented gaps; current KB Document/Memory storage remains Project-bound in the inspected master. The current section FTS implementation must not be described as a complete PageIndex or full llm_wiki replacement.

## Core model and authority

| Concept | Responsibility | Authority rule |
|---|---|---|
| Source | Provenance and origin of knowledge | Preserve source identity and traceability |
| Document | Stable knowledge/document identity | Document metadata and family identity are distinct from a revision's content |
| Document Revision | Versioned body and lifecycle | Revision content is authoritative; search indexes are derived |
| Memory | Compact, short-horizon working-context summary aligned with the current situation | Must identify scope, freshness and authoritative source references; it is not a second Task/ProjC/PC status or fact authority |
| Memory Revision / Reference | Immutable context snapshot and typed references to exact evidence | Every content change creates a new revision; human confirmation/publication controls which revision is current; superseded revisions remain historically addressable |
| Index / Section / Retrieval projection | Search and navigation acceleration | Derived, rebuildable; never replaces the authoritative body or lifecycle state |

The KB content authority target is **Markdown + Git**, with Markdown Front Matter carrying canonical document metadata. PostgreSQL is an auxiliary, derived query/operational projection: it may store parsed metadata, identifiers, hashes, Git references, workflow projections and rebuildable indexes, but it must not independently redefine canonical KB content. The inspected `kb.*` implementation physically stores revision content in PostgreSQL; this is a known acknowledged deviation from the target, not a decision that PostgreSQL is the KB content authority. PageIndex, BM25/tsvector and embeddings are derived retrieval structures and must never become competing content stores.

## Markdown authority and Front Matter

**Owner clarification (2026-12-09): Markdown is the sole KB content authority; the database is auxiliary for querying.** The canonical Markdown document should carry a compact, versioned YAML Front Matter header describing its identity, type and semantic metadata. An LLM or service can inspect this header to understand what the document is and whether it is relevant, then read the Markdown body and exact revision when needed. It should not need every document body to be promoted into a database-authoritative record.

The database remains useful and necessary as a derived query/operational layer: parsed metadata, stable lookup keys, Git commit/blob identifiers, hashes, current pointers, processing/workflow projections, permission evaluation inputs and rebuildable section/search indexes. The DB projection must be reconcilable/rebuildable from canonical Markdown + Git and explicitly identified external workflow events. It must not silently override Markdown content or become a second primary authority.

Front Matter is not itself an authorization mechanism. Project/Product references describe association or applicability, not ownership or access grants; the service must enforce access before returning a document. Binary originals remain Source/Artifact assets and are referenced by Markdown rather than replaced by Markdown text.

Illustrative only (schema and fields are not frozen):

```yaml
---
kb_schema: "1"
id: "kbdoc_..."
kind: "document"
tenant: "tenant_..."
title: "OAuth 2.0 Integration Guide"
source_refs: ["kbsource_..."]
project_refs: ["project_..."]
product_refs: ["product_..."]
tags: [identity, oauth]
---
```

Keep stable semantic metadata in Front Matter; do not copy every mutable operational field or large ACL matrix into YAML. Separate canonical metadata from derived index columns and high-churn operational state. Git migration is not in the Phase 3 critical path, but that does not abandon the Markdown + Git target and does not permit PG/Git dual-primary writes.

## Confirmation and publication

The governing rule is **AI may prepare candidate knowledge; it may not make it formally authoritative by itself**.

- Draft ingestion/analysis is distinct from confirmation and publication.
- **Target policy:** any active human member of the owning Team may confirm a Document Revision or review a Memory; one human confirmation is sufficient, and the author may confirm their own candidate.
- AI/Agent/Service principals may prepare or ingest candidates but cannot perform formal human confirmation.
- Team Owner and Team Member have equal ordinary knowledge confirmation rights; Team Owner-only controls are reserved for Team administration and protected operations.
- **Implemented in merged source (PR #55, 2026-12-13; merge `44bd2be64838032f409708d817d80c7959c0ded3`):** the confirmation gate no longer requires Project membership — any active human member of the Project's owning Team may confirm (`ensure_governance_authorized` unified gate; interactive human context required; CAS/pending-revision/audit preserved). KB Document/Memory *storage* remains project-bound; Team-owned storage migration is still an implementation gap, not an implemented capability. The DEV-TASK-027 audit baseline `1e85c77d` predates this merge and its historical findings remain pinned to that baseline.
- Published revisions and their events drive downstream indexing.
- Retrieval must exclude drafts from formal answers unless a separately authorized draft-inspection mode explicitly says otherwise.
- Evidence must retain domain, object identity, revision, authority status and provenance.

The code/domain audit records the KB document confirmation path and memory review path as human-gated. The target Team-wide rule above supersedes the current Project-member-only confirmation gate, but does not change runtime behavior. See the [domain-model audit](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/audit/ia-2026-11-16/P3-D04-01-%E9%A2%86%E5%9F%9F%E6%A8%A1%E5%9E%8B%E7%8E%B0%E7%8A%B6%E8%B0%83%E6%9F%A5%E6%8A%A5-v1.1.md).

## Ownership scope: target vs observed implementation

There is an important recorded discrepancy that must remain visible:

- Architecture/domain decision: KB Source, Document and Memory are intended as Team-level shared knowledge assets; Project is an association/usage context, not the asset owner.
- Observed schema in the cited audit: `kb.source` supports Team-level ownership and project association, while `kb.document` and `kb.memory` still have a required single `project_id`.
- Therefore, do not describe full Team-level multi-project Document/Memory ownership as implemented until the schema and service paths prove it. Track this as an implementation gap, not as a new design choice.

## Retrieval contract

The unified Retrieval design covers:

1. Intent-aware query planning and deterministic policy validation.
2. PC-only, KB-only, combined PC+KB and cross-domain retrieval modes.
3. Structured entity/relationship retrieval, keyword/BM25, PageIndex navigation and gated vector retrieval.
4. Controlled multi-hop traversal with tenant/Team boundaries, registered relationship types, cycle detection and hop/candidate/time budgets.
5. RRF fusion, deduplication and reranking.
6. Authority-aware and version-aware context assembly with evidence references.

The implementation taskbook records completed work packages and later gated capabilities. The current documentation baseline must not imply that every retrieval channel is active: vector/embedding and other explicitly gated work remain gated until source, migrations and CI prove otherwise.

Canonical design references:
- [Cognition Retrieval Architecture Baseline V1](../architecture/COGNITION-RETRIEVAL-ARCHITECTURE-BASELINE-V1.md) — central project-level retrieval contract across PC, KB and S02.
- [PC / KB retrieval technical design baseline](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md) — source design and implementation detail; remains preserved locally.
- [Unified retrieval implementation taskbook](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/knowledge-services/pc-kb-unified-retrieval-implementation-taskbook-v1.md) — source-level WP, code and test detail; re-verify against current code before implementation.

## Current capability status

| Capability | Status | Qualification |
|---|---|---|
| KB source/document/memory domain model | `IMPLEMENTED` | Domain/schema/service structures exist; exact feature completeness must be tied to current tests |
| Human-gated document revision confirmation | `IMPLEMENTED` (merged source) | Owning-Team human confirmation merged via ai-pm PR #55 on 2026-12-13 (`44bd2be6`); interactive-human + CAS safeguards preserved; DEV-TASK-027's pinned `1e85c77d` baseline predates this merge |
| Human-gated memory review | `IMPLEMENTED` (merged source) | Route visibility now Team-wide for interactive humans; human-only review, CAS, pending-revision checks preserved; merged via ai-pm PR #55 on 2026-12-13 (`44bd2be6`) |
| Published-revision indexing pipeline | `PARTIALLY_IMPLEMENTED` | Retrieval taskbook records the event/index pipeline work; refresh exact default-branch CI evidence before stronger claim |
| Team-level multi-project Document/Memory association | `PARTIALLY_IMPLEMENTED` | Read/collaboration access now follows the Project owning Team; the Team-owned *storage* migration (Source/Document/Memory脱离单项目绑定) remains pending |
| Vector/embedding retrieval | `PROPOSED` / gated | Do not claim available until gate is explicitly cleared |
| Unified authority/version/evidence-aware retrieval | `PARTIALLY_IMPLEMENTED` | Design and implementation work packages exist; retrieval validator now enforces the Team boundary per caller channel (2026-12-09); validate each path and end-to-end behavior independently |

## Non-goals and invariants

- Do not turn KB into a generic bucket for every business object.
- Do not treat search indexes, embeddings or PageIndex as authoritative content.
- Do not allow AI/worker output to bypass human confirmation.
- Do not confuse project association with authorization or ownership.
- Do not merge PC and ProjC ownership into KB.


## Team-wide access target

Under [Idevance AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md), KB is Team-shared knowledge. Any active human Team Member can read and collaborate on KB assets owned by that Team, without Project Member grants. Project associations identify usage/context and provenance, not an ACL.

**Implemented access path (2026-12-09):** KB Document/Memory visibility and confirmation follow the bound Project's owning Team (`CallerScope` predicates + unified governance gate on `feat/team-wide-collaboration-greenfield`). The *storage* migration — Team-owned Source/Document/Memory with optional Project associations — remains a designed target, not an implemented schema; do not describe it as available. Keep draft/published authority states, revision immutability, evidence provenance, CAS and human confirmation safeguards.


## Markdown/Git storage topology

The next-stage storage and Front Matter proposal is maintained in [KB Markdown + Git Storage Topology and Front Matter Design V1](../designs/KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1.md). Memory freshness, source-change invalidation, refresh and cross-domain context assembly are specified separately in [KB Memory Freshness and Context Assembly Design V1](../designs/KB-MEMORY-FRESHNESS-AND-CONTEXT-ASSEMBLY-V1.md). It treats a Team-owned logical KB corpus as the stable abstraction, evaluates repository-per-Team as a provisional physical option, and keeps repository sharding, final Front Matter fields, publication protocol and projection recovery open pending evidence. The proposal is not an implementation authorization or a frozen architecture decision.


## Memory semantics: working context, not a second knowledge authority

**Owner clarification (2026-12-09):** Memory primarily means a shallow, short-horizon working memory aligned with the current development situation. Its purpose is to let an AI quickly recover the context needed to continue current work, rather than to turn every durable fact or historical record into a Memory.

The intended division is:

- **Memory:** concise current-state context, scoped to the relevant project/workstream and carrying observation/freshness information plus links to source evidence.
- **Task / WorkPackage / Delivery:** authoritative execution progress, status, assignments and run outcomes. Memory may summarize these but must not maintain a competing status ledger.
- **ProjC:** authoritative governed project/repository technical cognition. Memory points to the relevant ProjC object/revision rather than copying it as an independent fact.
- **PC:** authoritative Product Cognition. Memory may include relevant PC references but does not absorb Product-owned meaning.
- **Document / Requirement / ADR:** durable guides, specifications, decisions and historical knowledge remain in their respective authoritative domains. They should not be reclassified as Memory merely because an AI may need them in context.

A Memory should therefore be selective and compact: what matters now, why it matters, when it was observed, and where the authoritative evidence lives. Stale context must be detectable and refreshable. This is a working-context layer, not a replacement for retrieval over the full KB corpus.

### Memory Revision policy — confirmed option C (2026-12-09)

For one stable Memory identity:

1. Every content change creates a new immutable Memory Revision. Published revision bodies are never edited in place.
2. A new revision starts as a candidate and does not change the current published revision.
3. Formal confirmation and publication require the existing human-only governance gate. AI/Agent/Service may prepare a candidate but cannot approve or publish it.
4. When the new revision is successfully published, it becomes current and the previous current published revision becomes **Superseded**.
5. Rejected, abandoned or failed candidates do not supersede the current revision.
6. Default retrieval uses the current published revision. Historical retrieval can address any retained revision explicitly.

Superseded means no longer current, not deleted or unresolvable. The mere existence or newer timestamp of a candidate never changes current authority.

### Freshness and unresolved design points

The short-horizon meaning does not by itself establish a fixed TTL or automatic expiry policy. The following remain open for a later design pass:

- How freshness is represented and evaluated (observed-at, refreshed-at, valid-until, or policy-based).
- Whether stale Memory is hidden, labeled stale, or refreshed on demand.
- Which transient agent/session context belongs in KB Memory versus a separate runtime context cache.
- Whether additional Memory types are justified beyond the initial current-state-context focus.

No code/schema migration or Task activation is authorized by this semantic clarification.

### Freshness and context assembly baseline

The governing distinction is that a **Context Package** is an ephemeral per-operation assembly, while a **KB Memory** is a persistent, human-published short-horizon snapshot. Context assembly does not automatically create a Memory.

Memory revision lifecycle and freshness are independent:
- Revision lifecycle: Candidate / Current Published / Superseded / Withdrawn.
- Freshness assessment: Fresh / Stale / Unknown / Expired.

A Current Published Memory can be Stale or Unknown if its supporting Task/Delivery, ProjC, PC, Requirement, Design/ADR or KB evidence has changed or cannot be checked. Source domains remain authoritative; a stale Memory must never be silently presented as current.

Prefer event-driven invalidation through typed evidence dependencies, with on-demand version checks and periodic reconciliation as fallbacks. A stale marker does not edit a Memory or publish a replacement. Refresh creates a candidate revision only when useful content materially changes; the existing human confirmation/publication gate remains mandatory. No universal TTL is selected.

See [KB Memory Freshness and Context Assembly Design V1](../designs/KB-MEMORY-FRESHNESS-AND-CONTEXT-ASSEMBLY-V1.md) for the proposed source reference contract, freshness evaluation, refresh sequence, authorization-first context assembly and failure behavior.

### Freshness source contract audit

The source-level contract matrix is recorded in [KB Memory Freshness Source Contract Audit — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md). Key rule: current-context correctness comes from direct reads of each owning domain's source token; Outbox events are only early invalidation hints where producer, payload and consumer coverage is proven.

The audit also records implementation gaps that must not be mistaken for completed capabilities: current KB Memory still uses the legacy six-value taxonomy and Project scope, its body is PostgreSQL-backed, PC is project-scoped in the inspected implementation, and cross-domain reference resolution remains partial. These gaps do not change the approved conceptual direction; they require separately authorized implementation work.


## Reusable execution architecture knowledge

The responsibility boundary for external Task execution is recorded in [Idevance Execution Boundary: SEM, Runner, Harness and MCP](EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md). This is a reusable KB architecture record: SEM manages Runner; Runner starts/supervises Harness; Harness obtains Task/context and submits results through MCP; MCP decides whether a result submission is accepted under the AI-PM Delivery contract. Keep process exit, accepted Delivery submission and human review/acceptance as distinct facts. PC owns the product meaning and ProjC owns AI-PM's implementation-specific technical evidence; KB preserves the cross-product explanation and provenance.

## MCP caller identity and human-decision channel

**Related implementation evidence (DEV-TASK-038-SECURITY-05, ai-pm PR #55 merged 2026-12-13 as `44bd2be6`):** The MCP request path carries an authenticated caller context derived by the server from the Bearer credential and principal resolution. A credential owner's principal identity must not be interpreted as proof that the current operation was initiated through an interactive human channel. In particular, a CPK used by a Runner/Harness remains a machine credential even when it resolves to the credential owner's principal.

KB governance operations must preserve the distinction between:
- machine-authored candidate work (for example, proposing or submitting ordinary knowledge changes); and
- protected human decisions (for example, confirming or vetoing a governed revision), which require an authenticated interactive-human decision channel.

The DEV-TASK-038 branch adds an MCP-side channel gate aligned with the REST human-decision boundary. Its reported tests cover owner/agent CPK denial for protected decisions, interactive-human success, forged actor parameters, and continued ordinary MCP document proposal/submission. This is now **merged-source evidence** at PR #55 final HEAD `9be98170` / merge commit `44bd2be6`. It does not rewrite the historical DEV-TASK-027 source baseline `1e85c77d`, which predates the merge; any audit conclusion pinned there remains valid only for that exact older baseline.

## CUT consumption and KB authority

KB is one of the three independent cognition authorities participating in the [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md).

- AI-PM dispatches every user-confirmed CUT to KB; AI-PM and the LLM do not pre-filter for KB relevance.
- KB alone decides whether a CUT has knowledge value and belongs in KB. It may return `accepted` or `discarded`; `discarded` is a normal completed outcome.
- If KB accepts, it must complete the KB-owned Markdown change, commit it to KB's authoritative Git history, record the commit SHA and update locator, durably record the result, and only then callback AI-PM with `accepted`.
- If KB does not absorb the candidate, it may return `discarded` without creating a Git commit.
- Temporary failures are recovered within KB. `failed` is only the terminal outcome after KB determines it cannot complete the request.
- KB may independently ask AI-PM to create a follow-up Task. KB records the returned Task ID, source CUT ID and completion tracking in its own `todo.md`. The Task's identity and lifecycle remain AI-PM-authoritative; `todo.md` is a KB-owned tracking list and can be rebuilt.

**Content-authority alignment:** Owner direction establishes Markdown + Git as the canonical authority for KB knowledge content. PostgreSQL may retain identity lookup, lifecycle/approval/audit records, request coordination and rebuildable search/index projections, but must not become a competing authority for the knowledge body. The current `kb.*` PostgreSQL-content-backed document/memory paths are a known implementation/migration gap, not proof that Git-canonical storage is already operational. The KB Markdown/Git topology and commit/publication protocol must be completed before implementation can claim the CUT `accepted` guarantee.

CUT confirmation is not a substitute for KB's own required human confirmation/publication governance. The CUT protocol does not authorize an AI/service principal to impersonate a human or bypass protected KB transitions.
