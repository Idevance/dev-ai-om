# KB Historical Decision and Implementation Reconciliation

- Audit ID: IDEVANCE-KB-RECON-01
- Observation date: 2026-12-09
- Status: Read-only historical/document/source reconciliation; not an implementation acceptance
- Related design Task: [DEV-TASK-035](../../dev/tasks/DEV-TASK-035-knowledge-base-authority-and-team-sharing-design.md)
- Implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact implementation baseline inspected: master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d
- Governance repository: Idevance/dev-ai-om
- Method: read-only inspection of historical Phase 3 decisions, the 2026-11-15 KB audit, selected migrations, current application source, cognition specification and the historical KB architecture selection record. No source code, schema, data, PR, Task state or authorization was changed.

## 1. Executive findings

1. **Team-level KB asset ownership is an already-confirmed architecture decision, not a new proposal.** The 2026-11-16 Phase 3 decision ledger records P3-KB-01 as “Team-level unified assets, confirmed A, do not reopen.” Project is an association/usage context rather than the asset owner.
2. **The decision is only partially implemented.** The current schema and service paths support Team/Tenant-owned kb.source with a many-Project kb.source_project association. However, kb.document and kb.memory still require a single project_id; their ingestion, review, references, indexes and retrieval paths remain Project-scoped.
3. **P3-KB-02 visibility is separate from ownership.** The historical ledger leaves visibility pending. Expert feedback recommends Default Deny + permission intersection; Project Association is explicitly not an authorization source. Treat this as a recommendation unless a formal decision record confirms approval.
4. **Extraction is not a complete KB domain object today.** Current implementation borrows docproc processing jobs/artifacts for document parsing. It does not implement the full traceable Knowledge Extraction process from a pinned Document Revision through candidate Memory generation and human review.
5. **The historical architecture is a hybrid, not “llm_wiki as the database.”** It combines llm_wiki-inspired ingest/index/lint operations, PageIndex-style hierarchical retrieval and AI-PM's human-governed immutable revision/publication model.
6. **Two knowledge/document stacks with different physical content carriers coexist, but this does not establish two authorities.** Legacy ai.project_document / ai.document_revision is Git-backed; new kb.document_revision.content is PostgreSQL-backed. The historical target is Markdown + Git as the sole content authority, with PostgreSQL as a derived query/operational projection. The current kb.* PostgreSQL body is an acknowledged deviation from that target, not a newly approved authority.
7. No storage-engine, partitioning, archival-tier, retention or vector-activation decision is made here. These require corpus/workload evidence and existing cross-domain dependency gates.

## 2. Historical decision reconstruction

### 2.1 Team-level ownership resolves the cross-Product Project problem

The historical design problem matches the Owner's recollection: if KB assets are Product-owned, a Project spanning multiple Products has no sound single Product destination for shared source material. Assigning that Project's knowledge to one Product misstates ownership; duplicating the same source into each Product KB fragments provenance and history.

The Phase 3 ledger resolves the ownership dimension at Team level:
- Source, Document and Memory are Team-level assets.
- Project is an association and usage context, not the owner.
- Document and Memory may be associated with multiple Projects.
- Concrete association-table implementation was explicitly deferred; the ledger specifically says not to create kb.document_project_binding and kb.memory_project_binding merely because the relationship appears N:M.
- Existing kb.source_project is acknowledged as a real implementation precedent.

Canonical record: [Phase3 baseline calibration and decision ledger, 2026-11-16](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/ia-2026-11-16/Phase3-%E5%9F%BA%E7%BA%BF%E6%A0%A1%E5%87%86%E4%B8%8E%E8%A3%81%E5%86%B3%E5%8F%B0%E8%B4%A6-v1.0.md).

Historical “Team-owned” maps to the current implementation's core.tenant identity; the inspected architecture records that there is no separate core.team aggregate. This report uses Team for the business ownership concept and tenant_id for the physical key.

### 2.2 Ownership is not visibility

The same ledger records P3-KB-02, Team Knowledge Visibility, as pending. The 2026-11-16 expert feedback recommends:
- Default Deny and permission intersection.
- Team membership alone is not an automatic grant.
- KB Permission and Asset Visibility are required access conditions.
- Operation Permission separately governs edit/review/confirm/publish/archive.
- Project Membership alone is not a KB grant.
- Project Association is not an authorization source.
- Reuse the existing identity/membership foundation; do not create a second Team/Project membership system.

This is an expert recommendation in the feedback record. Do not upgrade it to a formally approved policy without a corresponding formal decision record.

Canonical record: [Phase3 expert feedback, 2026-11-16](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/ia-2026-11-16/Phase3-%E4%B8%93%E5%AE%B6%E5%8F%8D%E9%A6%88%E6%84%8F%E8%A7%81-V1.0.md).

### 2.3 Document, Extraction and Memory are distinct

The Phase 3 ledger corrects earlier KB claims:
- Document and Memory are distinct business concepts and lifecycles.
- Document publication does not automatically create a Memory.
- Extraction is a traceable process/relationship carrier, not a Memory and has no formal knowledge-confirmation authority.
- Extraction must pin the exact Document Revision actually used, not merely the stable Document identity.
- Extracted content must enter a Memory proposal/review/revision path.
- Memory body changes are revisioned; formal Memory Revision approval is human-gated.
- Accepting a proposal is not confirming/publishing a formal revision; Apply is an execution action, not itself the human decision.

Historical six-step flow:
1. Document Published.
2. Knowledge Extraction against a pinned Document Revision.
3. Memory Proposal (create/change/withdraw).
4. Human Review of source, duplication, conflict and applicability.
5. Human confirmation producing a formal Memory Revision.
6. Approved knowledge becomes available to the relevant retrieval scope.

## 3. Historical architecture evolution: llm_wiki + PageIndex + AI-PM governance

The 2026-11-09 selection record is explicitly a decision draft awaiting confirmation. It is evidence of design direction, not proof every proposal was frozen or implemented.

The selected direction was a layered hybrid:

| Layer | Borrowed idea | AI-PM rule |
|---|---|---|
| Knowledge production | llm_wiki ingest / index / lint loop | Incremental processing, content-hash idempotency, stale/orphan/conflict detection; AI output remains a candidate |
| Retrieval | PageIndex hierarchy | Document/section hierarchy, anchors, bounded evidence retrieval; FTS first, vector later only behind a gate |
| Governance | AI-PM native lifecycle | Human confirmation/review and immutable revisions; no LLM direct overwrite or autonomous publication |
| History | Version families and supersession | Stable Document identity with append-only Document Revisions; preserve superseded history and distinguish current from historical |
| Structured cognition | Domain separation | Reusable knowledge remains KB; product meaning belongs to PC; project technical facts belong to ProjC |

The historical record warns against flattening successive policy versions into one wiki page: an old rule must not appear as the current rule merely because its text still matches a query.

Reference: [KB/PC knowledge-layer model selection V1](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/architecture/knowledge-services/kb-pc-knowledge-layer-model-selection-v1.md).

## 4. Current implementation evidence and gaps

### 4.1 Source

Observed: kb.source is keyed by tenant_id; registration deduplicates by tenant + content hash. kb.source_project links one source to multiple Projects. Registration is currently invoked with a Project context and checks that Project is writable.

Assessment: partial implementation of Team-owned Source assets plus Project association. The association is not itself an authorization grant.

Code: [source.rs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/source.rs).

### 4.2 Document and Document Revision

Observed schema and write paths:
- kb.document has required tenant_id and required project_id.
- kb.document_revision stores Markdown content in PostgreSQL, with revision number, hash, status and analysis metadata.
- Ingestion paths select/create a Document by tenant_id + project_id + doc_key.
- Both docproc ingestion and direct ingestion require a Project context and call Project writability checks.
- Human confirmation publishes a draft revision under a human gate; published events drive indexing.

Assessment: Document identity and Revision lifecycle exist, but Team-owned multi-Project Document is not implemented. The current kb.* implementation physically carries Markdown content in PostgreSQL; historical decisions explicitly classify this as an acknowledged deviation from the intended Markdown + Git single-authority model. Do not describe PostgreSQL as the approved knowledge authority.

Code: [document.rs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/document.rs); schema: [0001_baseline.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql).

### 4.3 Memory and Memory Revision

Observed:
- kb.memory has required tenant_id and required project_id.
- kb.memory_revision carries proposal content, review state, formal version number and version status.
- Memory create/change paths accept Project context and record project_id in kb.memory_ref.
- Human review requires a human principal, locks the Memory in Project scope, checks the pending revision/base revision and uses stale-review protection.
- Approval supersedes the prior current version and creates the next formal version; withdrawal is explicit.
- Current KB-domain references to knowledge_base are restricted to target type source; a Memory cannot yet cite a KB Document Revision through this KB target route.
- KB source-reference validation requires the Source to be associated with the current Project.

Assessment: Memory revision/review mechanics are materially implemented, but Memory remains Project-bound. Team-level Source ownership does not yet mean every Project can use it through Memory references without a Project association.

Code: [memory.rs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/memory.rs).

### 4.4 Extraction

Observed: the older KB audit maps document parsing to docproc.processing_job/artifact. Document ingestion can convert a docproc Artifact into a KB draft Document Revision and stores an artifact reference/checksum. That is a parsing/ingestion bridge.

Gap: this is not the full Knowledge Extraction object/process required by P3-D02. There is no proven independent extraction identity that pins the exact source Document Revision, records extraction outputs/provenance and connects those outputs to Memory proposals and review outcomes. Do not label docproc parsing alone as completed Knowledge Extraction.

Historical audit: [KB domain audit, 2026-11-15](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/kb-analysis-pc-2026-11-15/02_kb_domain_audit.md).

### 4.5 Indexing and Retrieval

Observed:
- kb.document_section_index and kb.document_index_state are derived tables.
- Section rows include tenant_id and project_id; the migration defines a Project-scoped index lookup.
- Published Document Revision events trigger indexing; a rebuild function exists.
- The current KB retrieval channel is called with both tenant_id and project_id.
- Current retrieval channels include PC entity, PC FTS and KB section; vector channels remain gated/unavailable in the inspected baseline.

Assessment: this is section-level FTS and a rebuildable index foundation, not a complete PageIndex implementation or a Team-wide retrieval model. Removing Project ownership from Documents requires revisiting index scope and retrieval filtering, not merely relaxing a Document table constraint.

Code: [retrieval/service.rs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/retrieval/service.rs); migration: [0008_kb_section_index.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0008_kb_section_index.sql).

### 4.6 Legacy Git-backed knowledge stack

Legacy ai.project_document / ai.document_revision stores Git commit/hash references and serves existing project documents such as requirements, decisions and architecture records. The new kb.* stack stores kb.document_revision.content in PostgreSQL and has no Git writeback in the inspected service.

**Authority clarification from the historical Phase 3 ledger:** the original target principle is Markdown + Git as the sole authority for Document/Memory content. PostgreSQL content storage is a known, acknowledged implementation deviation (KB-02), not a decision that PostgreSQL has become the authority. P3-D02.2 records that Git migration is not on the Phase 3 critical path; this does not abandon the target, and it prohibits PG/Git dual-primary writes. Therefore, distinguish physical carrier (current PG content column), logical authority (Markdown + Git revision history), and query projection (database/index). The older target DDL is useful historical evidence but is not itself an approved migration plan.

References:
- [KB domain audit](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/kb-analysis-pc-2026-11-15/02_kb_domain_audit.md)
- [Historical KB target DDL draft](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/architecture/knowledge-services/kb-document-target-ddl-draft-v1.md)
- [Phase 3 decision ledger](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/ia-2026-11-16/Phase3-%E5%9F%BA%E7%BA%BF%E6%A0%A1%E5%87%86%E4%B8%8E%E8%A3%81%E5%86%B3%E5%8F%B0%E8%B4%A6-v1.0.md)

## 5. Reconciliation matrix

| Area | Historical/target direction | Observed on inspected master | Status |
|---|---|---|---|
| Source ownership | Team/Tenant | Tenant-owned + source_project N:M | PARTIAL / closest match |
| Document ownership | Team/Tenant | Required single project_id | GAP |
| Memory ownership | Team/Tenant | Required single project_id | GAP |
| Project association | Usage/context, not owner or ACL | Source association exists; Document/Memory association implicit in ownership columns | GAP |
| Visibility | Default Deny + permission intersection (expert proposal; formal status must be checked) | Project-scoped service and retrieval checks; separate Team-wide storage/ACL policy incomplete on this baseline | NOT RECONCILED |
| Document Revision | Markdown + Git sole content authority; immutable version history | Revision lifecycle exists; current kb.* content is physically in PG | IMPLEMENTED WITH KNOWN AUTHORITY DEVIATION |
| Knowledge Extraction | Separate traceable process, pins Document Revision | docproc parse Artifact bridge only | GAP |
| Memory | Independently reviewed reusable knowledge | Pending review + human review + formal versioning | PARTIAL |
| Memory ↔ Document provenance | Explicit Extraction path with pinned Document Revision | memory_ref KB target limited to source | GAP |
| PageIndex-style retrieval | Hierarchical, anchored, bounded evidence | Section FTS and RetrievalPort foundation; Project-scoped | PARTIAL |
| llm_wiki loop | Ingest/index/lint/catalog operations | Ingestion/index portions exist; full lint/catalog loop not proven | PARTIAL / GAP |
| Git/PG authority | One authority per body; no dual primary | Legacy Git stack + new PG body stack coexist | CONFLICT TO RESOLVE |
| Scale strategy | Large read/append-heavy historical corpus | No workload/corpus evidence sufficient for partition/archive/vector decisions | UNKNOWN |

## 6. Design implications (not yet formal decisions)

1. Preserve Team/Tenant ownership for Source, Document and Memory. Do not reopen P3-KB-01 as though undecided.
2. Model ownership, association, applicability and authorization as separate dimensions:
   - Ownership: which Team owns the stable KB asset.
   - Association: which Projects use, produce or reference the asset.
   - Applicability: which Product/Project/domain contexts the content is about.
   - Authorization: who can read or perform an operation, determined independently of association.
3. Do not infer every Team-owned asset is visible to every Team member; resolve P3-KB-02 from the canonical decision history before treating the expert recommendation as approved.
4. Do not equate docproc parsing with Knowledge Extraction. The latter must pin Document Revision and preserve output-to-Memory-proposal provenance.
5. Preserve Memory as an independently governed knowledge unit; Document publication must not auto-publish Memory.
6. Resolve old Git-backed and new PG-backed document authorities without dual-write or silent data copying.
7. Revisit retrieval/index scope together with ownership and access policy; Project-wide filters cannot simply be deleted without a replacement Team/asset authorization boundary.
8. Treat Product association as classification/applicability or an explicit relationship, not ownership. A cross-Product Project can reference the same Team-owned Source/Document without assigning the KB asset to one Product.
9. Defer partitioning, archive tiers, retention, vector activation and storage-engine choices until measured corpus/query evidence exists.

## 7. Open items for eventual DEV-TASK-035

- Locate and reconcile the formal P3-KB-02 decision status; expert feedback alone is not formal approval.
- Reconcile Phase 3 Team ownership with the later Phase 4 G-01/P4 audit, which records the implementation gap.
- Specify stable Team-owned Document/Memory identity and association contract without prematurely selecting binding tables.
- Define distinct roles of Source, Document, Document Revision, Knowledge Extraction, Memory and Memory Revision.
- Specify current published vs historical published vs superseded/withdrawn/draft retrieval semantics and exact revision pinning.
- Specify PC/ProjC references to KB evidence without copying KB bodies or transferring domain authority.
- Define migration boundary for legacy ai.* Git-backed documents vs kb.* PostgreSQL-backed knowledge documents.
- Gather real corpus size, document size distribution, ingestion rate, query mix, hot/cold history ratio, index rebuild time and operational constraints before scale decisions.

## 8. Scope and governance

This report is preparatory, read-only evidence reconciliation for future DEV-TASK-035 activation. It does not activate DEV-TASK-035 or alter its Proposed / Not Authorized state; authorize schema/code changes, migration, backfill, data movement, PR, merge, deployment or release; formally approve P3-KB-02 or unapproved storage/retention/vector decisions; or supersede canonical AI-PM architecture/decision records.

The formal design Task remains blocked by its recorded dependencies: DEV-TASK-031 accepted, DEV-TASK-030 security baseline accepted and DEV-TASK-027 closed.


## 9. Owner clarification: Markdown Front Matter and database projection

On 2026-12-09, the Owner reiterated the original design principle: **Markdown is the sole authority; the database is auxiliary for querying.** The Owner further clarified the intended document access pattern: canonical Markdown files carry metadata in their header (Front Matter), so an LLM/system can identify a document's identity and context from the Markdown header and read the Markdown content when needed, rather than requiring every knowledge document/body to become a database-resident authoritative record.

This clarification is consistent with the historical Phase 3 ledger:
- Original target: Markdown + Git as the sole content authority for Document and Memory.
- Current implementation: PostgreSQL physically stores kb.document_revision.content; this is a known/acknowledged deviation, not a change of authority.
- P3-D02.2: Git migration is not in the Phase 3 critical path; it does not abandon the target and prohibits PG/Git dual-primary writes.

### 9.1 Proposed authority and projection split (design input; not yet frozen)

| Concern | Proposed authoritative representation | Database role |
|---|---|---|
| Document identity and semantic metadata | Markdown Front Matter | Parsed/searchable projection |
| Document body | Markdown file | Content hash, revision lookup, section index |
| Revision history | Git commit/tree/blob history plus stable document/revision identifiers in Markdown | Fast revision lookup and status projection |
| Relationships and citations | Explicit IDs/references in Front Matter or canonical Markdown links, according to a future schema | Relationship lookup and integrity checks |
| Current publication/review workflow | Canonical Markdown revision/state record under the approved Git workflow; exact placement remains to be designed | Transactional workflow coordination, audit/event delivery and query projection; must not silently override canonical content state |
| Search/index | Derived and rebuildable | Primary purpose: filtering, ranking, retrieval acceleration and navigation |

Important distinction: “Database is auxiliary” does not mean “database is unnecessary.” It means the DB cannot independently redefine canonical document content or silently become a second source of truth. It may hold parsed metadata, hashes, Git commit/blob identifiers, current pointers, processing state, permissions/cache and derived indexes, provided the authority and rebuild/reconciliation rules are explicit.

### 9.2 Front Matter candidate

A future canonical Markdown file could carry a compact, versioned header such as:

```yaml
---
kb_schema: "1"
id: "kbdoc_..."
kind: "document"
tenant: "tenant_..."
title: "OAuth 2.0 Integration Guide"
status: "published"
revision: 7
created_at: "2026-12-01T10:00:00Z"
updated_at: "2026-12-09T08:30:00Z"
source_refs:
  - "kbsource_..."
project_refs:
  - "project_..."
product_refs:
  - "product_..."
tags:
  - identity
  - oauth
---
```

This is illustrative only. Field names, identifiers, mutable status semantics, revision numbering and relationship cardinality are not approved. In particular:
- Keep the header small and machine-parseable; do not duplicate the entire database row into YAML.
- Stable identity and semantic metadata can live in Front Matter; high-churn execution telemetry and large ACL matrices should not automatically be embedded there.
- Project/Product references express association/applicability, not asset ownership and not authorization.
- Access control must be enforced by the service before returning content; an LLM reading a header is not an authorization mechanism.
- The database projection must be rebuildable from the canonical Markdown/Git corpus plus explicitly identified external workflow events. Any non-rebuildable database-only fact must be classified as a separate operational authority, not disguised as KB content metadata.
- Large binary originals (PDF, images, audio, video) remain Source/Artifact assets; Markdown may describe and cite them, but does not replace their bytes.

### 9.3 Design questions still open

1. Does each Document Revision correspond to one immutable Markdown blob/commit, and what is the stable identity of the document across renames/moves?
2. Which metadata fields are canonical Front Matter, which are derived DB columns, and which are operational workflow state?
3. How do Memory Markdown files use the same authority model while preserving separate human review/confirmation and immutable revision history?
4. How are Git commit/blob references, content hashes, source anchors and exact revision citations represented?
5. How are publication state, revocation/withdrawal and current-vs-historical retrieval represented without allowing the DB to override canonical content?
6. What are the atomicity, outbox, reconciliation and rebuild rules when Git succeeds but DB projection fails, or vice versa?
7. What are the repository layout, multi-tenant isolation, storage scale and backup/restore boundaries?

This Owner clarification corrects the authority wording in earlier sections of this report. The report remains a read-only reconciliation artifact and does not authorize implementation, migration, or Task activation.


## 10. Owner-directed Team-wide access decision addendum (2026-12-09)

The original reconciliation matrix in §5 recorded KB visibility as **NOT RECONCILED** because the formal status of P3-KB-02 had not yet been established at the time that audit section was written. This is a historical snapshot, not the current target policy.

The Owner-directed [IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08](../../decisions/IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08.md) is now the governing target decision:

- An active human member of the owning Team can ordinarily read and collaborate across Team-owned KB assets; no per-document grants or Project membership gates are required for ordinary human collaboration.
- One active human Team Member may confirm/publish ordinary KB knowledge; author self-confirmation is allowed.
- AI/Agent/Service principals may prepare candidates but cannot impersonate a human or perform formal human confirmation.
- Agent/Runner access remains explicitly Project-assignment/device-binding/execution-authorization scoped and is not expanded by Team-wide human visibility.
- Tenant and Team isolation remain mandatory; Project/Product associations are not ownership or ACL grants.

Accordingly, the target-policy status is resolved. The implementation status is not: the inspected KB services and retrieval paths still require source-level and runtime verification against this policy, including Team ownership, Team membership revocation, cross-Team/Tenant denial and Agent isolation. This addendum does not claim the policy is fully implemented and does not authorize permission-code changes or deployment.
