# KB Markdown + Git Storage Topology and Front Matter Design V1

- Status: **Proposed design baseline — not approved for implementation**
- Date: 2026-12-09
- Owner: AI-PM product governance
- Scope: KB canonical content storage, Markdown metadata, Git repository topology and PostgreSQL projection
- Related: [KB cognition baseline](../cognition/kb.md), [KB Memory Freshness and Context Assembly Design V1](./KB-MEMORY-FRESHNESS-AND-CONTEXT-ASSEMBLY-V1.md), [KB historical reconciliation](../capabilities/audits/IDEVANCE-KB-HISTORICAL-AND-IMPLEMENTATION-RECONCILIATION-2026-12-09.md), [DEV-TASK-035](../dev/tasks/DEV-TASK-035-knowledge-base-authority-and-team-sharing-design.md)
- Source baselines consulted:
  - `Idevance/dev-ai-om` main: `kb.md@ce77dfc5829483a3aa994ce5b5ca94dbab7fdae9`, `IDEVANCE-KB-HISTORICAL-AND-IMPLEMENTATION-RECONCILIATION-2026-12-09.md@42f2e932f0c5182519bcb423de53aa3f21bfa02f`, `IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md@23a3dca27d618621793bc297e9476455949d52f4`
  - `Idevance/ai-pm` main inspected baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - Historical KB selection record: `docs/architecture/knowledge-services/kb-pc-knowledge-layer-model-selection-v1.md` (2026-11-09; selection draft, not an implementation contract)

## 1. Purpose and governing constraints

This document advances the KB design without activating DEV-TASK-035 or authorizing code/schema changes.

The design must preserve these constraints:

1. **Markdown + Git is the target sole authority for KB canonical content.** Markdown body and canonical semantic metadata are versioned together.
2. **PostgreSQL is auxiliary.** It provides fast lookup, parsed metadata projections, workflow coordination, audit/event state and rebuildable retrieval indexes. It must not become a competing authority for canonical KB content.
3. **LLM reads are selective.** A model can inspect a compact Front Matter header to identify a document, scope and relevance, then retrieve the exact Markdown revision/body and bounded evidence. It does not need all KB bodies loaded into PostgreSQL or into context.
4. **KB assets are Team-owned, not Product-owned or Project-owned.** Projects and Products may be associations/applicability contexts. A Project spanning multiple Products must not force a KB asset into one Product's ownership.
5. **PC and ProjC reference KB evidence; they do not copy KB bodies or acquire KB ownership.**
6. **Historical revisions remain addressable.** Normal retrieval prefers current published content; historical retrieval explicitly identifies the selected revision and its authority state.
7. **No PG/Git dual-primary writes.** The current `kb.document_revision.content` PostgreSQL body is a known implementation deviation, not an approved authority change.
8. **Authorization is enforced by services.** Front Matter references and Git paths are not ACL grants. Human Team access and Agent/Runner Project-scoped access remain distinct.
9. Do not decide partitioning, retention tiers, archival or vector activation without measured corpus/workload evidence.

Historical qualification: the Phase 3 ledger records the Git-backed direction as a target/evolution path while acknowledging that current Document Revision bodies were in PostgreSQL and Git migration was not on that phase's critical path. This design preserves the target without rewriting that historical implementation fact.

## 2. Logical content model

| Logical item | Canonical representation (target) | Notes |
|---|---|---|
| Source | Immutable original in approved source/artifact storage, with a stable KB Source identity | PDFs, images, audio, video and original Office files remain binary assets; do not force binary bytes into Markdown/Git |
| Document | Stable identity in Front Matter; one canonical Markdown file family | A rename/move must not change identity |
| Document Revision | Immutable Git blob/tree/commit state for the Markdown file | A revision citation must resolve to exact content, not merely the current path |
| Knowledge Extraction | Traceable process record outside the canonical document body, pinning exact Document Revision | Extraction is not Memory and cannot confirm knowledge |
| Memory | A compact, time-sensitive working-context summary with a stable identity, explicit scope, freshness and links to authoritative sources | Its primary purpose is to help an AI quickly understand the current situation relevant to ongoing work; it is not a second source of truth for project/task state or durable domain knowledge |
| Memory Revision | Immutable Git-backed snapshot of the Memory Markdown | Every content change creates a new revision; only a formally confirmed and published revision becomes current, while the previous current revision becomes superseded |

| PC / ProjC evidence reference | Typed reference to KB identity + exact revision + source/evidence locator | Reference does not transfer ownership or authorization |

Document publication does not automatically publish a Memory. Extraction must pin an exact Document Revision; its output may inform a Memory candidate but does not itself create or confirm one. A Memory is intended primarily as a concise, freshness-sensitive working-context snapshot (for example, the current development situation needed to resume work), not as a general container for every durable fact. Its statements should point to authoritative Task/Delivery, ProjC, PC, Requirement, ADR or Document sources rather than copying their authority. Extraction output and generated summaries remain candidates until the applicable human review/confirmation path completes.

## 3. Front Matter design

### 3.1 Design goals

Front Matter should be:
- Small, stable and machine-parseable.
- Versioned independently from application release cadence.
- Sufficient to identify the asset and classify its semantic context before reading the body.
- Explicit about ownership, associations and applicability without implying permissions.
- Able to preserve stable identity across rename/move.
- Conservative about mutable workflow fields and derived values.

Do not serialize the entire PostgreSQL row into YAML. Avoid large ACL matrices, high-churn telemetry, indexing checkpoints, retry counters and other operational data.

### 3.2 Candidate common fields

The following is a **candidate schema**, not a frozen contract.

| Field | Required | Meaning | Authority |
|---|---:|---|---|
| `kb_schema` | yes | Front Matter schema version | Canonical metadata |
| `id` | yes | Globally stable KB asset ID | Canonical identity |
| `kind` | yes | `document` or `memory` | Canonical classification |
| `title` | yes | Human-readable title | Canonical metadata |
| `owner_team_id` | yes | Owning Team identity | Canonical ownership metadata |
| `created_at` | yes | First creation timestamp | Canonical provenance |
| `source_refs` | no | Source identities supporting the asset | Canonical relationship metadata |
| `project_refs` | no | Projects associated with or using the asset | Canonical association metadata |
| `product_refs` | no | Products to which content applies | Canonical applicability metadata |
| `tags` | no | Controlled or freeform discovery labels | Canonical semantic metadata |
| `language` | no | Primary content language | Canonical semantic metadata |
| `canonical_uri` | no | Stable logical URI independent of file path | Candidate identity locator |

Avoid embedding a mutable `current_revision` pointer in every historical file. Current revision is a derived/indexed family-level lookup unless the future Git publication protocol establishes a canonical manifest. Likewise, avoid treating a `status: published` field in arbitrary body Front Matter as sufficient proof of publication: publication must be backed by the approved human-governed workflow and verifiable provenance.

### 3.3 Document-specific candidate fields

- `document_family_id`: stable family identity if distinct from `id` is required by the chosen file/revision layout.
- `document_type`: classification from an approved taxonomy.
- `source_revision_refs`: exact source revisions/versions used to prepare the document.
- `supersedes` / `superseded_by`: explicit historical relationship when applicable; do not infer solely from filenames or timestamps.
- `effective_from` / `effective_until`: only for documents whose domain semantics genuinely define an effective period.

### 3.4 Memory-specific candidate fields

- `memory_type`: initially centered on `current_state_context`; any additional taxonomy requires evidence and a separate design decision.
- `applicability`: explicit project/workstream/context scope; this describes relevance, not ownership or authorization.
- `observed_at` / `refreshed_at`: when the summarized state was observed or last reconciled.
- `valid_until` or a freshness policy reference: optional freshness boundary; no universal TTL is selected here.
- `evidence_refs`: typed references to exact authoritative source objects/revisions (for example Task/Delivery state, ProjC revision, PC revision, Requirement/ADR or KB Document Revision).
- `supersedes` / `superseded_by`: governed replacement relationships between Memory revisions.

Memory review decisions and reviewer identity must be attributable to the formal workflow. Do not let an LLM self-assert a confirmation field in Markdown. Do not copy mutable Task status into Memory as a competing status authority; Memory may summarize it with a source reference and observation time.

### 3.5 Example

```yaml
---
kb_schema: "1"
id: "kbdoc_01J..."
kind: "document"
title: "OAuth 2.0 Integration Guide"
owner_team_id: "team_..."
created_at: "2026-12-09T08:00:00Z"
source_refs:
  - "kbsource_..."
project_refs:
  - "project_..."
product_refs:
  - "product_identity_..."
  - "product_provider_management_..."
tags:
  - identity
  - oauth
language: "en"
---
```

The multiple Product references are intentional: they express applicability, not ownership. A cross-Product Project can associate the same Team-owned document without choosing a single Product KB.

### 3.6 Memory semantics and authority boundary (owner-confirmed direction, 2026-12-09)

The owner clarified that “Memory” primarily means a **shallow, short-horizon working memory aligned with the current development situation**: a compact snapshot that helps an AI resume or coordinate current work without re-reading a large corpus. This is narrower than a generic long-term knowledge repository.

Apply these boundaries:

- **Current situation / execution progress:** Task, WorkPackage, Delivery and run state remain authoritative in AI-PM execution domains. A Memory may summarize the relevant state for context, but must cite the source and observation time; it must not become a second status ledger.
- **Project technical reality:** ProjC owns governed project/repository technical facts and their revisions. Memory may point to the relevant ProjC revision, not replace it.
- **Product meaning:** PC owns product-level cognition. Memory may point to PC evidence when relevant, not absorb product cognition.
- **Durable reusable material:** KB Documents remain the natural home for durable guides, specifications, historical records and reusable knowledge. Requirements and ADRs keep their own domain authority.
- **Working context:** Memory selects and compresses only what is useful now, carries explicit scope/freshness, and links back to the exact authoritative sources. Stale context must be detectable and refreshable.

This does not yet select a fixed TTL, automatic expiry schedule, taxonomy beyond the initial current-state-context focus, or whether all transient agent/session context belongs in KB Memory rather than a separate runtime context cache. Those are open design questions. The existing human confirmation gate remains in force for formal Memory publication.

## 4. Canonical metadata vs database projection vs operational state

| Data category | Example | Canonical location | DB treatment |
|---|---|---|---|
| Stable identity | KB asset ID, kind | Front Matter | Unique lookup projection |
| Semantic metadata | title, tags, language, type | Front Matter | Parsed/filterable columns |
| Ownership | owning Team ID | Front Matter, subject to identity validation | Indexed projection; validated against core Team/Tenant authority |
| Association/applicability | Project/Product refs | Front Matter or canonical Markdown relation records | Relationship projection; never ACL grant |
| Body | Markdown text | Markdown + Git | Hash, blob/commit refs, section projection |
| Revision history | exact content revision | Git history + stable revision identity | Revision lookup/provenance projection |
| Publication/review decision | human decision and authorized transition | Approved governance record/protocol; exact canonical representation still to be designed | Transactional workflow/audit/event projection |
| Ingestion/extraction progress | parser status, retries, worker lease | Operational workflow store | Mutable operational rows |
| Search | FTS, BM25, PageIndex sections, future embeddings | Rebuildable index | Derived index tables |
| Authorization | Team membership, caller type, explicit Agent Project binding | Identity/authorization domains | Evaluated server-side; never trusted from Front Matter |

Important distinction: PostgreSQL may hold operational authority for workflow execution (for example, a worker lease or delivery attempt) without becoming authority for the KB body. The future design must explicitly classify each non-content state and define how it relates to the Git-backed publication record.

## 5. Git repository topology: options and provisional direction

A Git repository is a physical storage and concurrency boundary, not the definition of KB ownership. Ownership remains the Team. The topology must support the cross-Product, cross-Project sharing model and must not use Product or Project as the default partition key.

| Option | Benefits | Costs / risks | Assessment |
|---|---|---|---|
| One global repository for all Teams | Few repositories; simple global maintenance and indexing | Weak repository-level isolation; large clone/fetch/history; noisy cross-Team commits; difficult per-Team backup/restore and credential scope | Not preferred as default |
| One repository per Team | Aligns repo boundary with KB owner and Team isolation; independent backup/restore and access policy; Project/Product associations remain inside one Team corpus | Repository count and provisioning/credential lifecycle; large individual Teams may outgrow one repository; Git provider limits and indexing fan-out | **Preferred logical default for evaluation**, not yet approved |
| One repository per Project or Product | Smaller repositories in some cases | Breaks shared ownership; duplicates cross-Product knowledge; cross-Product Projects cannot choose a correct owner; provenance and revision history fragment | Reject as default |
| Multiple repositories per Team (sharded by corpus/security/scale) | Supports very large corpus, distinct retention or operational boundaries | Requires a stable logical KB catalog mapping assets to repositories; cross-shard references, transactions and retrieval become more complex | Valid future scale-out option |
| One repository per document | Isolates writes but creates excessive repository/credential/metadata overhead and loses natural corpus navigation | Operationally disproportionate | Reject |

### 5.1 Provisional recommendation

Use **Team-owned logical KB corpus** as the stable product abstraction. Evaluate one Git repository per Team as the initial physical mapping, while designing a repository locator/registry that can later map one Team corpus to multiple physical repositories without changing KB asset IDs or PC/ProjC references.

This is a recommendation for the next design pass, not a frozen decision. Before selecting it, measure/verify:
- Expected Team count and active corpus size distribution.
- Document count, median/p95/max Markdown size and binary asset distribution.
- Daily commit/write rate and concurrent authoring patterns.
- Typical clone/fetch and history-diff costs.
- Git provider repository, API, storage, LFS and rate limits.
- Required tenant/team isolation, backup/restore and data export boundaries.
- Whether the chosen Git service supports service-side commit operations, conditional updates and audit identity.
- How credentials are scoped and rotated without giving Agents unrestricted Git access.

### 5.2 Repository layout candidate

Do not encode Project or Product as the top-level ownership directory. A candidate layout inside a Team corpus:

```text
kb/
  documents/
    <stable-document-id>/
      document.md
  memories/
    <stable-memory-id>/
      memory.md
  manifests/
    schema/
    catalog/
  sources/
    <source-id>.md
```

Binary originals should remain in approved Artifact/Source storage and be referenced by stable IDs/checksums. Do not put large binaries in ordinary Git history by default; evaluate Git LFS or external object storage only after actual file-size and retention measurements.

The directory structure is navigational, not authoritative identity. The Front Matter ID remains stable if a file is moved or renamed.

## 6. Read and retrieval flow

A target read path should be selective and authorization-first:

1. Authenticate caller and determine Tenant, owning Team and caller channel.
2. Authorize the operation before exposing metadata or content. Human Team membership and Agent/Runner explicit Project scope are evaluated separately.
3. Query the DB projection for candidate IDs using filters, tags, associations, authority and freshness.
4. Fetch the canonical Markdown Front Matter for candidate assets; validate schema version and identity against the requested ID.
5. Read only the required body/revision from Git using an exact commit/blob or immutable revision locator.
6. Retrieve bounded sections/evidence; preserve exact revision, source anchors and provenance.
7. Return a citation that identifies KB asset ID, exact revision, Git locator and authority state.
8. Record retrieval/audit telemetry without making telemetry a content authority.

The LLM may use Front Matter to decide relevance and which body to request. It must not use Front Matter to decide whether it is allowed to read the body.

## 7. Write, publication and projection consistency

The exact Git/database commit protocol remains open. The invariant is one canonical content write path and no dual-primary writes.

A candidate sequence for the future design:

1. Human/Agent creates a draft candidate under an authorized operation.
2. Content is validated (Front Matter schema, stable ID, references, content hash, size/type rules).
3. Human review/confirmation is performed through the formal KB governance gate; Agent/service cannot impersonate the human.
4. The canonical Markdown revision and publication record are committed through one controlled Git write path with attributable actor/provenance.
5. An event/outbox or durable reconciliation queue signals the DB projection worker.
6. The worker parses Front Matter/body sections and updates DB projections idempotently using commit/blob identity and content hash.
7. If projection fails after Git succeeds, canonical content remains committed; the asset is marked projection-stale in operational state and retried/reconciled. Retrieval may use a safe fallback or report temporary unavailability; it must not return a stale projection as if current.
8. If Git write fails, no DB projection may be promoted as canonical content. Draft workflow state may record the failed attempt, but no published body is created.
9. A periodic reconciler compares Git corpus and DB projection, detects missing/extra/stale rows and repairs derived state.
10. Full rebuild must be possible from Git canonical content plus explicitly classified external workflow/audit events.

This is a candidate failure model, not a selected implementation protocol. The design must still choose event durability, commit ordering, idempotency key, publication manifest/ledger, rollback/withdrawal semantics and rebuild cutover behavior.

## 8. PC and ProjC reference contract

PC and ProjC should store a typed KB reference, not a copied KB body. A reference should resolve at least:

- KB domain identifier.
- Asset kind and stable asset ID.
- Exact Document Revision or Memory Revision identifier.
- Git commit/blob locator or canonical immutable revision URI.
- Evidence locator (section/heading/anchor/page/paragraph as appropriate).
- Authority state at citation time (current published, historical published, superseded, draft candidate, withdrawn, speculative).
- Provenance and source chain.

A reference to an old revision remains historically resolvable even after a newer revision is published. Current-context retrieval should follow current published by default; a historical decision or claim may intentionally pin an older revision. Permission to read a referenced asset is checked against the KB owning Team and caller channel; the existence of a PC/ProjC relationship does not grant access.

## 9. Open decisions and evidence gates

| ID | Question | Needed evidence / decision |
|---|---|---|
| KB-GIT-01 | One repo per Team or multiple repos from day one? | Corpus scale, Team count, Git provider limits, isolation/backup needs |
| KB-GIT-02 | Which Git service/storage provider and service-side write mechanism? | Existing Idevance infrastructure and operational constraints |
| KB-FM-01 | Final Front Matter schema and taxonomy | Field registry, validation/versioning policy, real corpus samples |
| KB-FM-02 | Are publication state and revision identity stored in Front Matter, Git manifest, or a separate signed/attributable governance record? | Formal lifecycle and audit design |
| KB-PROJ-01 | Projection schema and rebuild protocol | Existing kb.* tables, outbox behavior, event replay and idempotency evidence |
| KB-REF-01 | Stable cross-domain KB revision/evidence reference contract | PC/ProjC current resolver, deletion/withdrawal/permission-change semantics |
| KB-ACL-01 | Formal Team visibility policy status and caller-channel enforcement | Canonical decision record and security audit; association is never authorization |
| KB-SCALE-01 | When to shard, archive or activate vector retrieval | Measured corpus/query workload and acceptance thresholds |

## 10. Memory revision lifecycle (owner-confirmed policy C, 2026-12-09)

For a stable Memory identity, every content change creates a new immutable revision. No in-place mutation of a published Memory body is permitted.

1. A proposed change creates a new candidate revision; it does not alter the currently published revision.
2. The candidate is reviewed and formally confirmed through the human-only governance gate. AI/Agent/Service may prepare or recommend a candidate but cannot confirm or publish it.
3. On successful publication, the new revision becomes the current published revision.
4. Only at that publication point does the previous current published revision become `superseded`; it remains addressable for historical retrieval and evidence.
5. If a candidate is rejected, abandoned or fails publication, the previous current revision remains current and unchanged.
6. Default retrieval selects the current published revision. Historical retrieval must explicitly identify the requested revision and its authority state.

“Superseded” is a lifecycle relationship, not deletion. A newly created or newer-dated candidate never supersedes the current revision merely by existing. The exact persisted representation of revision status and current pointer remains subject to the Git publication/projection protocol; Front Matter alone cannot assert a human approval.

## 11. Explicit non-decisions

This document does not:
- Approve one Git repository per Team as a final architecture decision.
- Freeze Front Matter field names, schema or lifecycle semantics.
- Decide a Git hosting provider, object store, LFS strategy or repository sharding threshold.
- Authorize PG-to-Git migration, data copy, dual-write, schema changes or code changes.
- Resolve the outstanding formal status of any historical visibility decision by inference.
- Activate DEV-TASK-035 or change any Task/Authorization state.

## 12. Next design sequence

1. Reconcile the exact historical KB authority and visibility decisions against the full canonical Phase 3/Phase 4 ledgers.
2. Inventory existing Git-backed and PG-backed content paths and identify the canonical migration boundary without data movement.
3. Define the Front Matter schema registry and canonical-vs-projection-vs-operational field matrix.
4. Define the Team corpus/repository registry abstraction and evaluate provider constraints.
5. Specify Git commit/publication protocol, outbox/reconciliation and failure recovery.
6. Define immutable KB revision/evidence references consumed by PC and ProjC.
7. Validate with representative historical documents (including version chains, PDFs, images and XLSX-derived Markdown) before freezing storage and indexing choices.
8. Define the working-context Memory freshness model and decide which transient context belongs in KB Memory versus a runtime context cache, without duplicating Task/ProjC/PC authority.

All steps remain design/research work. Implementation stays blocked by DEV-TASK-035's recorded dependencies and separate authorization.

## CUT protocol dependency

The [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) establishes a concrete completion requirement for KB consumption: KB may return `accepted` only after the KB-owned Markdown content has been committed to its authoritative Git history, the commit SHA/update locator has been recorded, and the final result has been durably persisted before callback to AI-PM.

This does not approve the repository topology or freeze the candidate Front Matter schema in this design. It does make the Git-canonical write path, commit evidence, durable result recording, callback recovery and DB projection reconciliation explicit dependencies for implementing the CUT `accepted` contract. Until those dependencies are implemented, the current PostgreSQL-backed content path remains a documented migration gap and must not be reported as satisfying CUT V1.
