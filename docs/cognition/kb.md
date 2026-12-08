# Knowledge Base (KB)

- Status: **Baseline consolidated; implementation details require continuing evidence refresh**
- Canonical implementation domain: `kb.*`
- Source baseline: [AI-PM current source](https://github.com/Idevance/ai-pm/tree/1e85c77d75cf145838f1068f3c1850fe07261f3d)

## Purpose

KB manages reusable knowledge assets and their provenance. Its conceptual scope includes Sources, Documents and immutable Document Revisions, Memories and Memory Revisions/References, indexing state, and links to the projects that consume knowledge.

KB is not the same thing as Product Cognition (PC) or Project Cognition (ProjC). A product capability belongs to PC; repository and technology facts belong to ProjC; reusable documents and memories belong to KB. Requirements, ADRs and Tasks retain their own domain ownership even when they are indexed or referenced by KB.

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
- **Current implementation gap:** the inspected Document Revision confirmation handler still requires interactive human context plus Project membership; Memory review and related routes must be separately audited before claiming the Team-wide rule is implemented.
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
| Human-gated document revision confirmation | `PARTIALLY_IMPLEMENTED` | Human confirmation exists, but current handler requires Project membership; target Team-wide confirmation is not implemented |
| Human-gated memory review | `PARTIALLY_IMPLEMENTED` | Review/CAS path exists; Team-wide human membership authorization requires source audit and tests |
| Published-revision indexing pipeline | `PARTIALLY_IMPLEMENTED` | Retrieval taskbook records the event/index pipeline work; refresh exact default-branch CI evidence before stronger claim |
| Team-level multi-project Document/Memory association | `PARTIALLY_IMPLEMENTED` | Target decision exists; observed document/memory schema remains single-project bound |
| Vector/embedding retrieval | `PROPOSED` / gated | Do not claim available until gate is explicitly cleared |
| Unified authority/version/evidence-aware retrieval | `PARTIALLY_IMPLEMENTED` | Design and implementation work packages exist; validate each path and end-to-end behavior independently |

## Non-goals and invariants

- Do not turn KB into a generic bucket for every business object.
- Do not treat search indexes, embeddings or PageIndex as authoritative content.
- Do not allow AI/worker output to bypass human confirmation.
- Do not confuse project association with authorization or ownership.
- Do not merge PC and ProjC ownership into KB.


## Team-wide access target

Under [Idevance AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md), KB is Team-shared knowledge. Any active human Team Member can read and collaborate on KB assets owned by that Team, without Project Member grants. Project associations identify usage/context and provenance, not an ACL. The current Document/Memory schema still requires a single project_id, and current document handlers enforce Project visibility; these are implementation gaps, not reasons to retain Project-level permission complexity in the target design.

The future model should support Team-owned Source, Document and Memory records with optional Project associations. Do not claim that the current schema or APIs already provide this. Keep draft/published authority states, revision immutability, evidence provenance, CAS and human confirmation safeguards.
