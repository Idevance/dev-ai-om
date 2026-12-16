# KB / PC / ProjC Independent Rewrite Architecture Baseline V1

- Baseline ID: `IV-COG-REWRITE-001`
- Status: **Owner-confirmed architectural direction; detailed domain contracts remain to be designed**
- Date: 2026-12-16
- Canonical project documentation authority: `Idevance/dev-ai-om`
- Implementation repository: [`Idevance/congition`](https://github.com/Idevance/congition)
- Related cross-domain protocol: [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)

## 1. Purpose and decision

KB (Knowledge Base), PC (Product Cognition) and ProjC (Project Cognition) will be independently rewritten in the new `Idevance/congition` repository.

The rewrite is a clean architectural start, not a port or incremental refactor of the legacy KB/PC/ProjC implementation in `Idevance/ai-pm`. The legacy source, database, migrations, tests and historical design packages may be inspected as evidence of prior behavior, discovered constraints, defects and lessons. They do not prescribe the new service boundaries, domain models, storage topology, APIs, database schema or code structure.

The three services remain independent cognition authorities inside one repository. A monorepo is a source-control and delivery choice; it does not create a shared cognition authority or a unified domain model.

This baseline establishes the boundaries and invariants for the rewrite. It does not approve implementation, database selection, schema creation, migration, deployment or API details.

## 2. Three independent cognition authorities

| Service | Owns and decides | Does not own |
|---|---|---|
| **KB — Knowledge Base** | Reusable knowledge assets, source provenance, documents, revisions, working-context memories, evidence and KB retrieval semantics | Product meaning, product structure, project/repository technical truth, Task lifecycle |
| **PC — Product Cognition** | Product-level meaning and structure: product vision, business domains, capabilities, modules, features, actors, scenarios, processes, rules and product decisions | Project/repository technical facts and implementation truth; KB document bodies |
| **ProjC — Project Cognition** | Project/repository technical cognition: repositories, technology stack, repository modules, technical objects, project-specific relationships and evidence | Product-owned semantics and KB content |

Each service is authoritative only within its own domain. Each independently determines whether incoming information belongs to its domain, whether it has value, how it should be represented, and whether it should be accepted or discarded.

No service may write or revise another service's authoritative facts. A shared repository, transport, identity provider, library or retrieval facade does not change this rule.

### 2.1 PC and ProjC are not interchangeable

- PC means **Product Cognition**.
- ProjC means **Project Cognition**.
- ProjC owns technical DomainObjects and their authoritative definitions.
- PC may hold typed references to ProjC objects when product capabilities are realized by project assets. It must not copy or redefine ProjC DomainObjects.
- ProjC may hold typed references to PC objects when a technical object implements or supports a product capability. It must not become the authority for product semantics.
- The cross-domain relationship contract must preserve independent endpoint ownership and authorization. A relationship does not transfer ownership.

### 2.2 KB is not a universal object registry
### 2.3 Canonical file ownership boundaries

Canonical Markdown files are placed under the service that owns the facts they express. Classification is by **authority and meaning**, not by file extension, author, or which service happens to consume the information.

| Service | Files and facts that belong to its canonical corpus | Must not become authoritative for |
|---|---|---|
| **KB** | Reusable knowledge documents and their immutable revisions; concise working-context Memory records and revisions; evidence/citation references and relevant attached artifacts that support those knowledge assets | Product definitions and decisions; project/repository technical facts; Requirement, Task, ADR, Delivery or Run lifecycle |
| **PC** | Product-owned meaning: Product profile/vision; business domains and capabilities; feature modules and features; actors and scenarios; business processes; product pages/interactions where they define product behavior; domain objects, business rules and product decisions; PC-owned relationships and evidence | Actual repository structure, code modules, technology stack, implementation status or project technical contracts |
| **ProjC** | Project/repository technical facts: Project and repository identity; technology stack and environment; repository modules; technical DomainObjects; technical dependencies and relationships; project-owned implementation assertions linking repository modules to PC features; API/interface contracts and implementation evidence owned by a Project, including exact repository/commit references | Product meaning, product capability definitions, business rules or product decisions |

Additional placement rules:

- A KB document may explain or summarize a PC or ProjC fact, but must link to the owning object and exact revision; it does not replace that authority.
- A product feature definition belongs to PC. The repository module that implements it, the actual technology and the implementation evidence belong to ProjC.
- A reusable guide, research synthesis, external standard copy or architecture explanation belongs to KB unless it is itself a formal PC product decision or a ProjC-owned technical fact.
- CUT is an AI-PM-owned request object, not a KB/PC/ProjC knowledge file to be copied into each corpus as an authoritative fact. Services may retain its ID and relevant evidence/reference metadata with their own records.
- A service's todo.md is its local work-tracking aid for AI-PM Task IDs; it is not the Task authority and does not transfer Task lifecycle ownership.
- Cross-domain protocols, shared architecture decisions and Owner decisions belong in Idevance/dev-ai-om, not in any service's canonical cognition corpus.
- Root-level repository instructions, build/test configuration and genuinely domain-neutral shared infrastructure may be shared. They must not contain shared cognition facts or define a common cognition object model.
- The exact directory tree and file naming conventions remain service-specific design work. This boundary does not prescribe paths or front-matter schemas.


- KB owns reusable knowledge documents, their revisions and working-context memories. Provenance is retained as CUT/evidence metadata; V1 does not define a standalone Source object or Source lifecycle.
- Requirements, Tasks, ADRs, delivery records and other business objects retain their respective domain authorities even when KB indexes or references them.
- A document explaining a product capability does not become the authoritative PC capability.
- API specifications and external service contracts may be preserved as KB material, but the authoritative identity, contract and implementation relationships of an Idevance-owned external service/API belong to ProjC.
- KB references to PC/ProjC objects must resolve to their owning service; they do not duplicate those objects.

## 3. Canonical content authority: Markdown + Git

Markdown files stored in Git are the canonical authority for KB, PC and ProjC cognition facts.

Each service owns and maintains its own canonical Markdown content and Git history. A service's accepted content change must be attributable to that service's authority and exact Git commit.

The database, if selected, is supporting infrastructure only. It may provide:
- stable identity lookup and uniqueness enforcement;
- workflow coordination, processing leases and operational state;
- authorization inputs and audit projections;
- parsed metadata, relationship indexes and query projections;
- full-text, vector or other rebuildable retrieval indexes;
- caches and performance-oriented read models.

The database must not become a competing authority for cognition content, published facts, domain relationships or revision bodies. Derived state must be rebuildable or reconcilable from canonical Markdown/Git plus explicitly identified external governance/identity records.

No dual-primary write model is permitted. A database projection cannot override canonical Git content. A successful database write alone cannot establish that a cognition fact was accepted or published.

### 3.1 Revision and governance invariants

- Canonical content history is preserved; published/accepted historical facts are not silently overwritten.
- Content changes are represented through explicit new revisions or new canonical records, with provenance and supersession semantics where the domain requires them.
- Governance is domain-specific, not a shared second confirmation gate for all cognition updates. In particular, a user-confirmed CUT authorizes KB to evaluate, curate and commit accepted KB knowledge without another general-purpose human confirmation.
- PC and ProjC retain their own protected human-decision requirements for formal product/project decisions and publication; AI, Agent and service identities cannot impersonate a human or bypass those protected actions.
- Exact revision identity and Git provenance must be resolvable for citations and cross-domain references.
- The precise revision layout, Front Matter schemas, commit protocol, publication manifests and projection recovery mechanisms remain to be designed per service.

These are content-authority requirements, not a mandate to reuse the legacy schema or its revision state machine.

## 4. Independent service responsibility and shared infrastructure

The repository may contain shared technical infrastructure where reuse is genuinely useful, such as logging, configuration, authentication adapters, Git transport clients, event delivery utilities, observability and test helpers.

Shared infrastructure must remain domain-neutral. It must not:
- define a common cognition object model for all three services;
- own a global cognition lifecycle or publication state;
- decide which service should consume a candidate;
- merge, deduplicate or resolve semantic conflicts across domains;
- create a fourth cognition authority;
- make one service's transaction or failure determine another service's outcome.

Each service owns its domain model, validation, business rules, processing, Markdown/Git writes, projection reconciliation and final decision. Shared libraries may support these operations but cannot make the domain decisions.

The final package/process/deployment topology is open. The implementation must preserve independent service responsibility regardless of whether the services are deployed together or separately.

## 5. CUT integration

The [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) governs AI-PM → cognition-service update requests and remains the cross-domain contract.

- Every user-confirmed CUT is dispatched to **KB, PC and ProjC**.
- AI-PM and the LLM do not pre-classify the target service, assess domain value, globally deduplicate or resolve conflicts.
- Each service independently decides whether the CUT is relevant and valuable to its domain.
- Each service may accept, discard or terminally fail its own request independently.
- `accepted` requires the service's canonical Markdown update to be committed to its authoritative Git history, with commit SHA/update locator and durable final result recorded before callback.
- `discarded` is a normal completed decision and does not require a Git content commit.
- The service-generated request UUID, reservation, durable submission ACK, idempotent retry and callback rules remain as defined by CUT V1.
- A service may separately request an AI-PM Task. The service's own `todo.md` tracks returned Task IDs and completion; AI-PM remains authoritative for Task identity and lifecycle.

CUT confirmation is not domain publication approval. Existing or newly designed protected governance gates remain enforced by the owning service.

## 6. Service-specific design direction

This section preserves domain intent while leaving implementation choices open.

### 6.1 KB — Knowledge Base

KB should be designed as a durable, read-heavy and append-oriented knowledge corpus. Its architecture should prioritize provenance, immutable history, retrieval, citations, authority filtering and the ability to distinguish current from historical knowledge.

The conceptual areas to evaluate include:
- durable knowledge documents and explicit immutable revisions;
- concise, freshness-aware working-context memories;
- evidence/provenance references carried by the CUT and attached to relevant document or memory content, without a standalone Source domain object;
- ingestion, curation, indexing and reconciliation as internal service workflows;
- retrieval and citation over canonical content.

Memory is working context, not a competing Task status ledger or replacement for PC/ProjC facts. A Memory should be compact, scoped, freshness-aware and linked to exact authoritative evidence.

Do not assume the old `kb.*` tables, old `ai.project_document` stack, legacy project-bound storage, existing retrieval implementation or prior Git repository topology. Re-evaluate ownership scope, corpus topology, Front Matter, revision model, publication representation and projection design from first principles against current product requirements.

### 6.2 PC — Product Cognition

PC should describe what a Product is and means. Its model should be designed around product-owned semantics and the ability to evolve them through governed, traceable revisions.

The conceptual areas to evaluate include:
- Product identity and scope;
- product vision, business domains and capabilities;
- modules, features, actors, scenarios, processes and rules;
- product-level decisions and their evidence;
- references to external and ProjC-owned technical objects;
- proposal, human decision, publication and historical revision semantics.

PC is Product-scoped in meaning. Product/Project associations may provide context or implementation links but do not transfer product fact ownership to a Project.

Do not inherit the old project-scoped `pc.*` implementation, table names, physical keys, API routes, taxonomy or proposed migration map as constraints. Previously Owner-confirmed semantic decisions remain relevant inputs, but detailed physical/API designs must be revalidated for the clean rewrite before adoption.

### 6.3 ProjC — Project Cognition

ProjC should describe the technical and repository reality of a specific Project, with explicit evidence and traceable evolution.

The conceptual areas to evaluate include:
- Project and repository identity and associations;
- technology stack and technical environment;
- repository modules and technical DomainObjects;
- technical relationships, including implementation relationships to PC-owned product capabilities;
- source-code and external evidence, exact revisions and provenance;
- candidate analysis, human governance where required, publication and historical facts.

ProjC owns the authoritative definitions of its technical DomainObjects and project/repository facts. Source code is evidence of implementation, not automatic authorization to rewrite formal contracts or published cognition.

Do not inherit the old `projc.*` tables, object taxonomy, relationship taxonomy, DDL, trigger design, route layout or migration sequence as constraints. Previously Owner-confirmed cross-domain semantics are inputs for revalidation, not a mandate to reproduce the legacy physical model.

## 7. Access, authorization and protected actions

The rewrite must preserve the project's current central security and collaboration decisions unless an explicit later Owner decision supersedes them.

- Tenant isolation and Team ownership boundaries remain mandatory.
- Human collaboration follows the central Team-wide access baseline; ordinary access must not be inferred from a Product–Project association.
- Agent/Runner access remains explicitly bound to an authorized Project context.
- Authorization is evaluated by the owning service for each operation; a reference or relationship is not an access grant.
- Default-deny and permission intersection apply.
- Protected formal approval/publication actions require the authorized human decision defined by the applicable domain contract. AI/service actors cannot approve their own proposals or manufacture human confirmation.

Detailed service-specific authorization interfaces and persistence are open design items. Do not copy legacy access predicates without revalidating them against current central policy.

## 8. Retrieval and cross-domain references

Retrieval may provide a unified read/assembly experience, but it must not unify write authority.

- KB, PC and ProjC remain independently authoritative.
- Cross-domain references are typed references to owner-controlled identities and exact revisions.
- Evidence must preserve source domain, object identity, revision, authority state and provenance.
- A read facade may resolve and assemble evidence from multiple services, subject to each owner's authorization and authority rules.
- Search indexes, caches, embeddings and ranking results are derived data, never authority.
- A relationship or successful retrieval does not grant permission to read the referenced content.

The existing central retrieval architecture is a source of requirements to review, not a requirement to preserve legacy query plans, indexes, schemas or implementation channels.

## 9. Legacy evidence and decision precedence

The following precedence applies during the rewrite:

1. Current Owner-confirmed project decisions and central policies in `Idevance/dev-ai-om`.
2. This independent rewrite baseline and later Owner-approved service-specific contracts.
3. Historical design documents and legacy implementation evidence, interpreted with their original date, scope and approval status.
4. Current legacy code/schema behavior as evidence of what the old implementation does, not as a design instruction.

No legacy implementation detail becomes a new requirement merely because it exists in code, migrations, tests or a former design document.

Where an older design conflicts with a current Owner-confirmed decision, the current decision governs. Where a historical detail is not covered by a current decision, it is an input for review, not an implicit decision. Do not silently upgrade Proposed or Draft designs to Approved during migration.

## 10. Repository authority and documentation

`Idevance/dev-ai-om` remains the sole central authority for project-level architecture, cross-repository contracts, Owner decisions and governance.

`Idevance/congition` owns:
- implementation source code for KB, PC and ProjC;
- service-local technical documentation that does not redefine central architecture;
- tests, build configuration and implementation evidence;
- service-specific operational runbooks.

Its root `AGENTS.md` must direct contributors to the central `dev-ai-om` documentation for project-level architecture and decisions. Local documents may refine implementation details within the approved boundaries but may not create competing project-level authority.

## 11. Open design work before implementation

The following are intentionally not decided by this baseline:

1. Service package, process and deployment topology.
2. Per-service domain models, object taxonomies and relationship vocabularies.
3. Canonical Markdown directory layout and Front Matter schemas.
4. Stable ID and revision identity formats.
5. Git credentials and controlled write mechanism.
6. Human proposal/approval/publication representation and audit evidence.
7. Database selection and the exact boundary between workflow state and derived projections.
8. Event delivery, idempotency, projection rebuild and reconciliation details.
9. Service API and event contracts beyond the already-defined CUT behavior.
10. Cross-domain typed reference formats and retrieval interfaces.
11. Per-service migration/import policy for any legacy material worth preserving.
12. Deployment, observability, backup, restore and operational recovery.

These must be designed and reviewed before their implementation. Do not create schema, migrations, APIs or service code merely to fill these open items.

## 12. Explicit non-goals

- No shared cognition database or unified cognition object authority.
- No fourth cognition service or global knowledge registry.
- No AI-PM/LLM global target classifier, semantic deduplication or cross-domain conflict resolver.
- No automatic promotion of source-code changes into formal cognition facts.
- No assumption that legacy KB/PC/ProjC code, schemas or APIs should be ported.
- No dual-primary Markdown/Git and database content writes.
- No implementation authorization implied by this baseline.

## 13. Change history

- 2026-12-16: Initial Owner-confirmed direction for an independent KB/PC/ProjC rewrite in `Idevance/congition`; established three independent authorities, Markdown/Git canonical content, CUT integration, legacy-evidence treatment and implementation boundary.


## 14. Owner-confirmed KB V1 design baseline

The detailed KB-specific decisions are maintained in [KB V1 Service Design Baseline](./KB-V1-DESIGN-BASELINE.md). That document supersedes the earlier exploratory KB direction in this architecture baseline wherever they conflict.

Key corrections to the initial exploratory text above:

- KB's only V1 knowledge object is Document. Memory/working context belongs to AI-PM.
- KB does not define standalone Source, Evidence or Document Revision domain objects.
- Markdown in one Git repository is the only KB knowledge-content authority; Git commit history is the only content-history authority.
- PostgreSQL is not a V1 requirement. The normal retrieval path reads Markdown directly, using repository `INDEX.md` and per-Document metadata for navigation.
- Tags are fully LLM-managed; there is no fixed category tree.
- Provenance and evidence references are recorded directly in Document Markdown, allowing many Documents to refer to the same source/evidence and each Document to record multiple references.
- The LLM autonomously creates, updates, splits, merges, reorganizes and deletes Documents, or discards a CUT. It may independently request AI-PM Tasks for unresolved issues.
- Approximately 15 KB is a soft document-splitting review threshold. Splitting is semantic and hierarchical: promote the file to a same-named directory, place its entry Document at `index.md`, and put focused child Documents alongside it. Repeat this pattern for later splits.
- KB query answering uses metadata/indexes to find candidates, reads Markdown bodies for evidence, and has the LLM synthesize an answer with traceable references.
- Accepted CUT changes and the corresponding navigation index are committed together before KB reports `accepted`.

The earlier KB paragraphs in Sections 2.3, 3.1 and 6.1 are historical/exploratory wording and must be read subject to this Owner-confirmed KB V1 baseline. PC and ProjC design direction is unchanged.

## 15. Change history

- 2026-12-16: Added Owner-confirmed KB V1 service design decisions; superseded exploratory KB memory/revision/database assumptions.

## 16. Owner-confirmed three-repository Git topology

KB, PC and ProjC use **three independent Git repositories**, one per cognition service. The repositories have separate working trees, Git histories, Remotes, credentials, Commit operations and scheduled Push operations.

- KB owns and operates its KB repository.
- PC owns and operates its PC repository.
- ProjC owns and operates one ProjC repository containing all Project-specific directories. V1 does not create one Git repository per Project.
- A service's accepted content change is committed to that service's own repository. No cross-service Commit or Push coordination is required.
- Each service configures its own Git Remote URL, credentials and target branch through runtime/deployment configuration. Credentials and URLs are not written into cognition Markdown or CUT content.
- Each service attempts `git push` once per minute. A failed Push preserves local commits and does not change any CUT's `accepted` result; the next scheduled interval retries. Never force-push or reset local history. A remote divergence stops blind retries and is reported for resolution.

### 16.1 Service-local read/write and Commit

- Each service reads and writes its own canonical Markdown directory directly; there are no separate Read/Write Worktrees or periodic read synchronization.
- The LLM receives a CUT, reads relevant Markdown through file tools, decides which files to create/update/delete/split, and directly performs those file operations. It does not generate Python or shell programs to edit the corpus.
- The shared V1 file-operation implementation is the Rust filesystem component from [RoomKit Tools](https://github.com/roomkit-live/roomkit-tools), reused as a library/component rather than adopting its broader Agent framework. KB, PC and ProjC use the same approved file-operation semantics while retaining separate repository roots and service ownership.
- Expose only bounded filesystem operations needed for cognition Markdown: read, list, glob, grep, write, edit and diff. Do not expose shell/process execution or let the file layer perform Git operations. Move may be enabled where document reorganization requires it; destructive trash/delete capabilities are not exposed by default and must follow each service's domain rules.
- Mutations use RoomKit's shared `Workspace` scope per writable directory/repository context so its own mutation operations serialize. Read operations remain concurrent. A write/edit based on an earlier read must supply the returned `revision` as `expected_revision`; stale revisions are rejected and the LLM must reread and reassess rather than force-overwrite.
- New files use `write`; localized changes use `edit`; full-content replacement is allowed when a document is intentionally rewritten or reorganized. Writes use same-directory temporary-file staging followed by rename. Preview/diff may be used before applying a mutation.
- The service Worker remains responsible for authorization and root scoping, validating the actual Git diff, CUT-level Commit, Push scheduling and recovery. RoomKit path checks are not an OS security sandbox; runtime/container isolation and service-owned directory permissions remain the outer security boundary.
- After the LLM finishes a CUT, the service records the actual changed-file list and checks it against the repository's Git diff. The diff is authoritative; an LLM-reported list alone is not sufficient.
- The service commits the completed CUT immediately in its own repository. Each CUT produces at most one knowledge commit, and the commit message contains the complete CUT ID.
- Git staging, Commit and Push operations are serialized **within each repository only**. A repository-local lock is sufficient; there is no global Commit Coordinator, global Git queue or cross-repository Git lock.
- For KB and PC, each service has its own serialized Writer for its own repository.
- ProjC has one stable directory and one logical FIFO queue/active Writer per Project. Different Project Writers may edit their own directories concurrently. Because all Projects share the ProjC repository, their Git staging/Commit operations use the ProjC repository-local lock and are serialized; file editing remains concurrent.
- During Push, Writers may continue reading and modifying Markdown files. Those uncommitted edits are not part of the Push; a Commit waits until the repository's Push operation finishes.
- If Commit fails, preserve the failed CUT's Markdown changes; do not automatically roll back or discard them. After repairing the cause, inspect the full repository history for the exact CUT ID before retrying: one match means Commit succeeded and only operational finalization remains; zero matches permits retrying the preserved changes; multiple matches are an integrity error. Pause later CUTs in the same writable directory until recovery; independent directories may continue if repository-local Git operations remain safe.

### 16.2 ProjC Project directory lifecycle

- Each ProjC Project has one stable, unique, persistent directory inside the ProjC repository.
- A Project Writer starts lazily when that Project has pending work and may stop when its queue is empty; the directory remains.
- A Project Writer may not modify KB, PC or another Project's directory.
- Different Project directories may be read and edited concurrently. The repository-local Git lock serializes only ProjC Git staging, Commit and Push operations.
- Project directory deletion is an explicit Project lifecycle operation, not part of ordinary CUT processing.

## 17. Change history

- 2026-12-16: Owner superseded the unified Git repository and global Commit Coordinator design. KB, PC and ProjC now use three independent Git repositories, each with its own working tree, Git history, Remote, credentials and one-minute Push schedule.
- 2026-12-16: Owner confirmed ProjC remains one repository containing all Project directories, not one repository per Project. Project Writers may edit separate directories concurrently, while ProjC Git staging/Commit/Push operations serialize only within the ProjC repository.
- 2026-12-16: Owner confirmed RoomKit Tools Rust filesystem component as the shared V1 file-operation layer for KB, PC and ProjC, with revision-checked mutations, same-directory temp-file-and-rename writes, bounded tools and no shell/Git authority. Service Workers retain Git diff validation and all Git lifecycle responsibilities.
- 2026-12-16: Owner confirmed LLMs directly read/write Markdown through file tools; each CUT records changed files, validates them against actual Git diff, then commits immediately in its service repository. No generated Python editing scripts or global Coordinator are required.
- 2026-12-16: Earlier unified-repository, shared KB/PC Writer, global Commit Coordinator, global Git queue and shared Remote decisions are superseded.
