# Knowledge Base (KB)

- Status: **Baseline consolidated; implementation details require continuing evidence refresh**
- Canonical implementation domain: `kb.*`
- Source baseline: [AI-PM current source](https://github.com/Idevance/ai-pm/tree/1e85c77d75cf145838f1068f3c1850fe07261f3d)

## Purpose

KB manages reusable knowledge assets and their provenance. Its conceptual scope includes Sources, Documents and immutable Document Revisions, Memories and Memory Revisions/References, indexing state, and links to the projects that consume knowledge.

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
- `kb.document` / `kb.document_revision`: document identity, revision lifecycle and parsed/curated content.
- `kb.memory` / `kb.memory_revision` / `kb.memory_ref`: structured memory proposals, human review and typed references.
- Section FTS and RetrievalPort foundations: searchable derived projections and evidence-aware retrieval.

But it did **not** complete the original target end-to-end. In particular, the legacy Git-backed `ai.project_document` stack and newer PostgreSQL-content-backed `kb.document` stack coexist; extraction-to-memory generation and a complete lint/catalog loop have documented gaps; current KB Document/Memory storage remains Project-bound in the inspected master. The current section FTS implementation must not be described as a complete PageIndex or full llm_wiki replacement.

## Core model and authority

| Concept | Responsibility | Authority rule |
|---|---|---|
| Source | Provenance and origin of knowledge | Preserve source identity and traceability |
| Document | Stable knowledge/document identity | Document metadata and family identity are distinct from a revision's content |
| Document Revision | Versioned body and lifecycle | Revision content is authoritative; search indexes are derived |
| Memory | Curated reusable knowledge | Must preserve review state and provenance |
| Memory Revision / Reference | Versioned memory and typed references | Formal review/confirmation gates control promotion |
| Index / Section / Retrieval projection | Search and navigation acceleration | Derived, rebuildable; never replaces the authoritative body or lifecycle state |

The architecture baseline describes KB document revision content and PC document revision content as authoritative bodies, with search indexes treated as derived data. PageIndex, BM25/tsvector and embeddings must not become competing content stores.

## Confirmation and publication

The governing rule is **AI may prepare candidate knowledge; it may not make it formally authoritative by itself**.

- Draft ingestion/analysis is distinct from confirmation and publication.
- **Target policy:** any active human member of the owning Team may confirm a Document Revision or review a Memory; one human confirmation is sufficient, and the author may confirm their own candidate.
- AI/Agent/Service principals may prepare or ingest candidates but cannot perform formal human confirmation.
- Team Owner and Team Member have equal ordinary knowledge confirmation rights; Team Owner-only controls are reserved for Team administration and protected operations.
- **Implemented (2026-12-09, branch-level, unmerged):** the confirmation gate no longer requires Project membership — any active human member of the Project's owning Team may confirm (`ensure_governance_authorized` unified gate; interactive human context required; CAS/pending-revision/audit preserved). KB Document/Memory *storage* remains project-bound; Team-owned storage migration is still an implementation gap, not an implemented capability.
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
- [PC / KB retrieval technical design baseline](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md)
- [Unified retrieval implementation taskbook](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/knowledge-services/pc-kb-unified-retrieval-implementation-taskbook-v1.md)

## Current capability status

| Capability | Status | Qualification |
|---|---|---|
| KB source/document/memory domain model | `IMPLEMENTED` | Domain/schema/service structures exist; exact feature completeness must be tied to current tests |
| Human-gated document revision confirmation | `IMPLEMENTED` (branch-level) | Owning-Team human confirmation implemented on `feat/team-wide-collaboration-greenfield` (2026-12-09); interactive-human + CAS safeguards preserved; **not merged** |
| Human-gated memory review | `IMPLEMENTED` (branch-level) | Route visibility now Team-wide for interactive humans; human-only review, CAS, pending-revision checks preserved; **not merged** |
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
