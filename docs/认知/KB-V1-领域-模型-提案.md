# KB V1 Domain Model Proposal

- Design ID: `IV-KB-DOMAIN-001`
- Version: 1.0
- Status: **Superseded — initial proposal only; do not use as the V1 implementation baseline**
- Date: 2026-12-16
- Target implementation repository: `Idevance/congition`

> **Supersession notice (2026-12-16):** Subsequent Owner decisions simplify KB V1. There is no standalone Source or Source Observation object/lifecycle. CUT is the sufficient incoming cognition-update request and carries the relevant provenance/evidence context. A user-confirmed CUT authorizes KB to independently evaluate, curate and commit accepted knowledge; KB must not add a second general-purpose human confirmation gate. This initial proposal's Source model, Source Observation model and generic human-confirmation/publication requirements are superseded. Retain this file only as historical design discussion until a simplified replacement is prepared.
- Governing architecture: [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](./KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md)
- Related protocol: [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)

## 1. Purpose

This proposal defines the first-pass business/domain model for the independently rewritten Knowledge Base (KB).

It defines what KB owns, the distinctions between its knowledge assets, how provenance and exact evidence are preserved, and how durable knowledge differs from short-horizon working context.

It does not define database tables, APIs, repository topology, file paths, YAML field names, deployment, indexing technology or implementation code. Those are separate design decisions.

The old KB implementation and its physical schema are historical evidence only. This proposal is derived from current Owner-confirmed domain boundaries and the KB semantics previously confirmed in central documentation; it is not a porting plan.

## 2. Domain responsibility

KB owns reusable knowledge material and the provenance needed to assess, retrieve and cite it.

KB is responsible for:
- maintaining Team-owned knowledge assets;
- preserving source identity and source provenance;
- curating durable knowledge documents and immutable revisions;
- maintaining concise, freshness-aware working-context memories and immutable revisions;
- preserving exact evidence references and citation locations;
- deciding independently whether a CUT has value to KB;
- retrieval and evidence assembly over KB-owned assets;
- maintaining its own derived search/index projections.

KB does not own:
- Product meaning, capabilities, rules or product decisions (PC);
- Project/repository technical truth or technical DomainObjects (ProjC);
- Requirements, ADRs, Tasks, WorkPackages, Deliveries, Runs or their lifecycle;
- authoritative approval records owned by another domain;
- a global cross-domain knowledge graph or global deduplication/conflict-resolution process.

A KB document may explain or summarize a fact owned elsewhere, but it does not become the authority for that fact. Where useful, it must link to the owning domain and exact revision.

## 3. Ownership and applicability

### 3.1 Team owns KB assets

The logical owner of a KB Source, Document or Memory is a Team.

- A Project or Product association describes applicability, consumption or context.
- A Project association does not make the Project the asset owner.
- A Product association does not make PC the owner of the KB asset.
- One KB asset may be relevant to multiple Projects and/or Products.
- A Project spanning multiple Products does not force a KB asset into one Product's ownership.
- References and associations do not grant read permission.

This is the intended domain boundary for the clean rewrite. It must not be confused with the old implementation's Project-bound Document/Memory storage.

### 3.2 Authorization is evaluated independently

KB must authorize access using the current central identity and access policies before revealing asset metadata or content.

- Human access is evaluated against the owning Team's active membership and applicable permissions.
- Agent/Runner access remains bound to an explicitly authorized Project context and its permitted scope.
- Team ownership, Project applicability, Product references, Git paths and Front Matter are not substitutes for authorization.
- A PC/ProjC reference does not bypass KB authorization.
- Default-deny and permission intersection remain applicable.

The exact authorization API and policy evaluation implementation are not part of this domain model.

## 4. Core domain model

The proposed model has four primary concepts: **Source, Document, Memory and Evidence Reference**. Each content-bearing concept has immutable revisions or immutable observations where needed.

| Concept | Meaning | Content/history rule |
|---|---|---|
| **Source** | Stable identity of an origin from which knowledge or evidence is obtained | Identity is stable; individual observations/captures are separately identifiable |
| **Source Observation** | An immutable observation, capture or version of a Source at a particular point | Never silently replace an earlier observation |
| **Document** | Stable identity of a durable, reusable KB knowledge asset | Identity survives title/path changes; body changes create a new revision |
| **Document Revision** | One immutable content state of a Document | Exact content and provenance remain addressable |
| **Memory** | Stable identity of a compact, short-horizon working-context asset | Separate from durable documents and execution-state authorities |
| **Memory Revision** | One immutable context snapshot for a Memory | Each content change creates a new revision; human confirmation/publication controls the current revision |
| **Evidence Reference** | A typed pointer to exact supporting material and a location within it | Immutable reference to a source observation, document revision or external authoritative revision |

Evidence Reference is initially a value/reference structure attached to a Document Revision or Memory Revision, not a separate general-purpose knowledge object. A later need for independently managed reusable evidence anchors must be demonstrated before introducing a separate aggregate.

### 4.1 Source

A Source identifies where information originated. Examples include:
- a user-provided file or other artifact;
- an external web page, standard or publication;
- a repository or a specific repository resource;
- a conversation or confirmed CUT;
- an external system or API response;
- a human-provided statement or observation.

A Source is provenance identity, not necessarily the content itself and not necessarily a KB-authored document.

A Source should distinguish:
- stable source identity (what origin/resource this is);
- source type and owning Team;
- origin locator or external identity;
- source-level descriptive metadata;
- associations/applicability;
- its immutable observations/captures.

### 4.2 Source Observation

A Source Observation records what KB actually observed or received from a Source at a particular time/version.

It should preserve, where available:
- observation identity;
- Source identity;
- observed/captured time;
- external version, ETag, commit, publication identifier or other source version token;
- content hash;
- original artifact locator or immutable capture locator;
- extraction/normalization provenance;
- whether the observation is complete, partial or metadata-only.

A Source Observation is not automatically a verified truth claim. It records what was received or observed, by whom/what and when.

Where the source cannot be snapshotted or version-pinned, KB must say so: retain the locator, observation time and available hash/version evidence, but do not imply that the external content is still retrievable or immutable.

Binary originals (PDF, images, Office files, audio/video and similar artifacts) remain source/artifact assets. They are not forced into Markdown bodies. The physical artifact store and retention strategy remain open design decisions.

### 4.3 Document

A Document is a durable, reusable knowledge asset curated and maintained by KB.

Examples may include:
- a technical or business guide;
- a curated explanation or knowledge note;
- a research synthesis;
- a reusable process description;
- a historical record or reference;
- a curated summary of multiple sources.

A Document:
- has a stable identity independent of title and file path;
- is owned by one Team;
- may be associated with multiple Projects and Products;
- may cite multiple Sources, Source Observations and authoritative external-domain revisions;
- has one or more immutable Document Revisions;
- has a current published revision only when the applicable governance process establishes one.

A Document is not automatically the authoritative owner of every statement it contains. It may be an explanatory or synthesized knowledge asset; source and authority references must make the basis of important claims inspectable.

### 4.4 Document Revision

A Document Revision is an immutable content state.

It includes the Markdown body and its canonical semantic metadata as one versioned unit. A revision must be resolvable to exact content and provenance, not merely to the current file path.

Proposed lifecycle semantics:
- a candidate revision may be prepared by a human, AI, Agent or service under authorization;
- a candidate does not become current merely because it is newer or exists;
- formal confirmation/publication requires the applicable authorized human decision;
- after publication, the new revision becomes current and the prior current revision becomes historical/superseded;
- rejected or abandoned candidates do not displace the current published revision;
- historical revisions remain addressable;
- withdrawal/supersession must not erase historical evidence.

The exact persisted representation of decisions and publication is not frozen here. A Git commit alone proves content persistence, not that a protected human decision occurred.

### 4.5 Memory

A Memory is a compact, short-horizon working-context snapshot that helps an AI quickly recover the current situation relevant to ongoing work.

Memory is intentionally narrower than a general knowledge repository.

A Memory should answer:
- what matters in the current context;
- which Project/workstream/operation it applies to;
- when the summarized state was observed or reconciled;
- why the context is useful;
- where the authoritative evidence lives;
- whether the context may now be stale.

A Memory may summarize Task/WorkPackage/Delivery/Run state, PC product facts, ProjC technical facts, Requirements, ADRs and KB Documents, but it must link to their exact authoritative sources. It must not become a second status ledger or copy another domain's authority.

A Memory is not:
- a Task or work-progress record;
- a replacement for retrieval over durable Documents;
- a generic long-term fact store;
- a copy of PC or ProjC cognition;
- every transient prompt, session message or runtime cache entry.

The initial Memory type should remain limited to `current_state_context`. Additional Memory types require demonstrated use cases and a separate design decision.

### 4.6 Memory Revision

For one stable Memory identity:
1. Every content change creates a new immutable Memory Revision.
2. A new revision starts as a candidate and does not alter the current published revision.
3. Formal confirmation/publication requires the human-only KB governance gate.
4. On successful publication, the new revision becomes current and the prior current revision becomes superseded.
5. Rejected, abandoned or failed candidates do not supersede the current revision.
6. Historical revisions remain addressable; default retrieval selects the current published revision.

Publication state and freshness are independent dimensions. A current published Memory can be stale, unknown or expired. A stale marker does not mutate or withdraw the published body; a materially useful refresh creates a new candidate revision.

No universal TTL is selected in this proposal.

## 5. Evidence and provenance model

Evidence is a precise, inspectable reference chain, not a free-form claim that something is “sourced”.

An Evidence Reference should identify:
- source domain/type;
- stable source or object identity;
- exact Source Observation, Document Revision or external authoritative revision where available;
- content hash/version token where available;
- a locator such as heading, section, paragraph, page, line, timestamp or structured field;
- observation/capture time where relevant;
- authority/verification state at the time of use;
- the provenance chain needed to explain how the evidence was obtained.

Evidence references may point to:
- a KB Source Observation;
- another KB Document Revision;
- a PC-owned Product Cognition object/revision;
- a ProjC-owned Project Cognition object/revision;
- an AI-PM Requirement, ADR, Task, Delivery or other authoritative execution/business record;
- an external source with a stable version or capture token.

KB stores references to external authority; it does not clone or re-own the external object.

A citation must not silently resolve an old reference to the latest revision. Historical citations pin the revision that supported the original statement. Current-context retrieval may additionally resolve the current revision, but must show that it is current rather than substituting it into historical evidence.

## 6. Relationship model

The V1 relationship vocabulary should remain deliberately small.

| Relationship | From → To | Meaning |
|---|---|---|
| `observed_as` | Source → Source Observation | This observation was obtained from this source |
| `derived_from` | Document Revision → Source Observation / other exact revision | This revision was prepared using the referenced evidence |
| `cites` | Document Revision / Memory Revision → Evidence Reference | This content points to exact supporting evidence |
| `applies_to` | KB asset → Project / Product reference | The asset is relevant in this context; not ownership or permission |
| `supersedes` | New revision → prior revision | Explicit historical replacement where applicable |
| `related_to` | KB asset/revision → KB asset/revision | Broad relevance link where a stronger relation is not justified |

Do not introduce a general-purpose semantic graph or arbitrary user-defined relationship engine in V1. Relationships to PC, ProjC and AI-PM objects are typed references to their authorities, not KB-owned copies.

## 7. Ingestion and knowledge curation

Ingestion is a process, not a knowledge authority.

Potential inputs include user-provided material, external sources, repositories, conversations, confirmed CUTs and other explicitly authorized inputs.

A high-level KB flow is:

1. Receive an input and establish its caller, Team scope and authorization.
2. Identify or create the Source identity where provenance warrants one.
3. Capture a Source Observation or pin an immutable external version where possible.
4. Extract and analyze content; preserve the exact input observation and extraction provenance.
5. Decide whether the result merits a durable Document, a Memory candidate, both, or neither.
6. Prepare a candidate revision with explicit evidence references.
7. Apply KB's own governance requirements before publishing.
8. Commit accepted canonical Markdown content to KB's authoritative Git history.
9. Reconcile derived indexes/projections from the committed content.
10. Preserve the result and provenance for future retrieval and audit.

Extraction output is not automatically a Document, Memory or accepted fact. A generated summary remains a candidate until the relevant KB decision and governance process are complete.

Ingestion jobs, parser runs, retries, leases and index progress are operational records. They must not be confused with canonical knowledge assets.

## 8. CUT integration

KB receives every user-confirmed CUT under the central CUT protocol and independently decides whether it has KB value.

- KB must not rely on AI-PM to classify or pre-filter the CUT.
- KB may accept or discard independently of PC and ProjC.
- `accepted` requires the KB-owned Markdown update to be committed to the authoritative Git history, with commit SHA/update locator and durable final result recorded before callback.
- `discarded` is a normal completed decision and does not require a content commit.
- A CUT is an input/request, not a Source identity by default. If its provenance is useful, KB records a typed reference to the immutable CUT identity and payload digest.
- KB may independently request an AI-PM Task. AI-PM owns Task identity and lifecycle; KB's `todo.md` is a rebuildable KB-owned work list.

CUT confirmation does not replace KB's own document/memory confirmation and publication requirements.

## 9. Retrieval and context assembly

Retrieval is a read capability over canonical KB content and permitted external references. It is not a separate authority.

A safe conceptual read flow is:
1. Authenticate and authorize the caller before disclosing metadata or content.
2. Determine Team ownership and any explicit Agent/Runner Project scope.
3. Search derived indexes for candidate assets and revisions.
4. Validate candidate identity, schema and authority metadata against canonical Git content.
5. Fetch exact Markdown revision content from Git.
6. Resolve only the bounded evidence needed for the request, checking each referenced domain's authorization.
7. Return content with exact revision, source anchors, authority state and provenance.
8. Record retrieval telemetry as operational evidence, not as knowledge content.

Default retrieval:
- uses current published Document Revisions;
- uses current published Memory Revisions but clearly labels freshness;
- excludes drafts/candidates unless an explicitly authorized draft-inspection mode is requested;
- does not silently substitute a current revision for a historical pinned citation;
- does not expose an asset merely because its ID or reference is known.

A Context Package is an ephemeral per-operation assembly of selected context. It is not automatically persisted as a Memory. A Memory is a separately curated, human-published working-context asset.

## 10. Canonical content, operational state and projections

Markdown in Git is the canonical authority for KB knowledge content and semantic metadata.

Potential canonical content:
- Source identity/description and canonical provenance metadata;
- Source Observation manifests and retained text captures where appropriate;
- Document metadata and Markdown bodies;
- immutable Document Revision history;
- Memory metadata and Markdown bodies;
- immutable Memory Revision history;
- typed evidence references and applicability relationships.

Potential operational/derived state:
- ingestion/extraction attempts and retry state;
- human review/confirmation workflow coordination;
- callback delivery and CUT request coordination;
- projection freshness/reconciliation state;
- search sections, BM25/FTS, embeddings and ranking metadata;
- caches and retrieval telemetry.

Operational records may be mutable where required to coordinate execution, but they do not override canonical content or protected decision evidence. Database selection and exact persistence boundaries remain open.

No PG/Git dual-primary content writes are permitted.

## 11. Invariants

1. Team owns KB assets; Project/Product associations do not transfer ownership.
2. Authorization is checked by KB and is never inferred from Front Matter or a reference.
3. Source identity is distinct from a particular source observation.
4. Durable Document knowledge is distinct from short-horizon Memory.
5. Memory never replaces Task, PC or ProjC authority.
6. Every Document/Memory content change creates an immutable revision.
7. A new candidate does not become current without the applicable formal human decision.
8. Evidence references pin exact revisions/observations and locators where possible.
9. Search/index/embedding state is derived and rebuildable.
10. Accepted CUT requires canonical Git commit evidence before callback.
11. A failed projection does not invalidate a successful canonical Git commit; it creates a reconciliation problem.
12. A failed Git content write cannot be represented as an accepted canonical knowledge update.

## 12. Explicit non-goals

V1 does not introduce:
- a universal knowledge graph or global cognition registry;
- a generic arbitrary object store for all Idevance business entities;
- KB ownership of Product or Project cognition;
- a second Task/Delivery/Run status system;
- automatic acceptance/publication of AI-generated content;
- a universal Memory TTL or automatic deletion policy;
- a requirement that every source be copied into KB storage;
- a fixed Git hosting provider, repository-per-Team decision, object store or LFS policy;
- a database schema, API contract, deployment design or implementation authorization.

## 13. Owner decisions requested

The following decisions are needed to close the KB V1 domain model:

### D1 — Core object boundary

**Proposal:** Keep Source, Source Observation, Document, Document Revision, Memory and Memory Revision as the core concepts. Evidence Reference remains an immutable typed reference structure, not a standalone aggregate.

### D2 — Team ownership

**Proposal:** Confirm that Source, Document and Memory are all Team-owned KB assets. Project/Product associations express applicability only and may be many-to-many.

### D3 — Human confirmation

**Proposal:** Preserve the previously confirmed rule that AI/Agent/Service may prepare candidates but cannot formally confirm/publish Document or Memory revisions; an authorized active human member of the owning Team may do so. One human confirmation is sufficient; the author may confirm their own candidate.

### D4 — Memory scope

**Proposal:** V1 Memory remains limited to short-horizon `current_state_context`; no general long-term memory taxonomy and no fixed universal TTL.

### D5 — Source capture

**Proposal:** Preserve immutable source observations and exact version/hash/locator evidence where available, but do not require KB to copy every external source or binary original into its own Git repository.

### D6 — Evidence structure

**Proposal:** Evidence references pin exact source observations or authoritative object revisions plus a bounded locator. Do not create a general evidence graph or independent evidence service.

## 14. Open design work after domain approval

After the domain semantics are accepted, separate designs are still required for:
1. stable identity and revision ID formats;
2. canonical Markdown file families and Front Matter schema;
3. Team corpus and Git repository topology;
4. binary artifact storage, source capture and retention;
5. publication/confirmation evidence representation and Git commit protocol;
6. projection rebuild, reconciliation and consistency behavior;
7. freshness evaluation and invalidation for Memory;
8. authorization integration and Agent/Runner scope;
9. retrieval API and citation envelope;
10. representative conformance examples and test scenarios.

No implementation, database, migration or API work is authorized by this proposal.

## 15. Change history

- 2026-12-16: Initial KB V1 domain-model proposal for Owner review, using current central decisions and the independent rewrite baseline; no implementation authorization.
