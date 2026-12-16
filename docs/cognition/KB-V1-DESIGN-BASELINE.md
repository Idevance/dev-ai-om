# KB V1 Service Design Baseline

- Baseline: KB V1
- Status: **Owner-confirmed design direction; implementation contracts remain open**
- Date: 2026-12-16
- Central authority: [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](./KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md)
- Cross-service intake: [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)

## 1. Purpose and authority

KB is an autonomous LLM-managed service for maintaining reusable knowledge. It is not a universal object registry, a working-memory service, a Task manager, or an authority for Product Cognition (PC) or Project Cognition (ProjC).

KB owns its reusable knowledge Documents and their Markdown/Git history. PC owns product facts; ProjC owns project/repository technical facts; AI-PM owns conversation/task working context and Task lifecycle.

## 2. Minimal knowledge model

The only KB knowledge object in V1 is **Document**.

V1 explicitly does not introduce:
- a standalone Source object or Source lifecycle;
- a standalone Evidence object or Evidence lifecycle;
- a Memory object (Memory belongs to AI-PM);
- a separate Document Revision domain object or parallel revision state machine;
- a mandatory PostgreSQL database or database-owned content model.

A Document is a Markdown file in the single KB Git repository. Git commit history is the authoritative content history. A commit SHA can identify a historical state when exact historical citation is needed; it is not a separate KB domain object.

### 2.1 Document metadata

Each Document has Markdown front matter maintained by the KB LLM. The initial metadata vocabulary is:

| Field | Purpose |
|---|---|
| `id` | Stable Document identity |
| `title` | Human-readable title |
| `tags` | LLM-managed discovery labels |
| `summary` | Short description for navigation and candidate selection |
| `keywords` | Additional terms useful for retrieval |

The exact serialization and validation rules may be refined during service-contract design. Metadata is navigation/retrieval assistance, not a substitute for the body or an independent authority.

### 2.2 Tags

- Tags are fully managed by the KB LLM.
- The LLM may create, rename, merge, remove and assign tags without per-tag user approval.
- V1 has no mandatory taxonomy, fixed category tree or parent/child tag hierarchy.
- Tags support discovery only; they do not confer authority or approval status.

### 2.3 Sources and evidence

Provenance is recorded directly in Document Markdown. V1 does not model Source or Evidence as independent domain objects.

A Document may record multiple provenance/evidence references, and the same external source/evidence identifier may be referenced by multiple Documents. This provides the required many-to-many traceability without creating separate Source/Evidence lifecycles.

Records should identify the origin and, where useful, a precise locator such as CUT ID, repository/path, URL, commit SHA, section, line range or quoted excerpt. Preserve enough context to understand what supports the Document's claims. Do not treat a reference alone as proof that its content supports a claim.

## 3. Canonical storage and repository topology

- KB, PC and ProjC use **one unified Git repository** with separate service-owned directories (`kb/`, `pc/`, `projects/`).
- The KB corpus is stored under the repository's `kb/` directory; Markdown files there are the only authority for KB knowledge content.
- Git commits are the only authority for content history.
- No dual-primary content writes are permitted.
- KB must remain able to read and operate on its knowledge corpus without PostgreSQL.
- V1 does not require PostgreSQL, a vector database, embeddings or a separate full-text search service.

The KB directory within the unified repository has this minimal layout:

```text
cognition-data/
├── kb/
│   ├── documents/
│   │   ├── <document-id>.md
│   │   └── <topic>/
│   │       ├── index.md
│   │       └── <topic-detail>.md
│   ├── INDEX.md
│   ├── README.md
│   └── AGENTS.md
├── pc/
└── projects/
    └── <project-id>/
```

The layout is illustrative. It does not require domain-based top-level folders; the LLM may organize Documents based on knowledge structure.

## 4. Navigation and retrieval

The repository-level `INDEX.md` is a lightweight, LLM-maintained navigation index. It should expose enough information to find candidate Documents, including identity, title, path, summary and tags (and keywords where useful).

- `INDEX.md` is derived navigation, not knowledge authority.
- It must be regenerable by scanning Markdown Documents and their metadata.
- If the index is missing or stale, the LLM uses the Markdown corpus as truth and repairs/rebuilds the index.
- An index entry alone is insufficient evidence for a substantive answer; the LLM reads the relevant Document body and surrounding context.
- PostgreSQL and other search infrastructure may be considered later only if observed scale or latency justifies them. They remain optional, rebuildable accelerators.

### 4.1 Query answering

For a KB query, the LLM:
1. uses `INDEX.md` and Document metadata to locate candidate Markdown files;
2. reads relevant Document bodies and follows useful internal/provenance references;
3. checks context and support rather than relying on titles, tags or summaries alone;
4. synthesizes an answer grounded in the retrieved Markdown;
5. provides traceable Document references (and exact Git commit/path/section when needed).

The normal query path is direct Markdown access, not a database query. The LLM may answer that the corpus does not contain enough support rather than inventing missing facts.

## 5. Document size governance and hierarchical splitting

A Markdown file reaching approximately **15 KB (15 KiB threshold is a planning convention, not a hard limit)** triggers the KB LLM to assess whether the Document should be split. The threshold is a review signal, not an automatic line-count split or an unconditional size cap.

The LLM considers topic independence, coherent sections, independent citation/use, maintenance boundaries and retrieval noise. It may keep a larger file intact when its content is cohesive.

When splitting a standalone file, the LLM first creates a directory named for the Document/topic and moves the Document's entry point to `index.md`. It then distributes the content into focused child Markdown files.

Before:

```text
documents/architecture.md
```

After first split:

```text
documents/architecture/
├── index.md
├── architecture-overview.md
├── retrieval-architecture.md
└── cognition-boundaries.md
```

If a child file later needs splitting, it is promoted in the same way:

```text
documents/architecture/
├── index.md
├── architecture-overview.md
├── cognition-boundaries.md
└── retrieval-architecture/
    ├── index.md
    ├── retrieval-overview.md
    ├── bm25.md
    └── ranking.md
```

Rules:
- The directory is an organizational container, not a new domain object.
- Each `index.md` is the entry-point Document for that directory/topic.
- The index explains scope and navigates to child Documents; detailed knowledge belongs in focused files.
- Preserve stable Document identity where a logical Document is continued through the directory promotion; define exact ID/path migration mechanics in implementation design.
- Preserve all useful content, provenance and evidence references during splitting.
- Update affected internal links and the repository `INDEX.md`.
- Commit the structural move, child files, links and navigation-index update together as one coherent Git change.
- Splitting must be semantic; never cut content mechanically just to meet 15 KB.

## 6. Autonomous CUT curation

Every user-confirmed CUT is dispatched to KB under the central CUT Protocol. KB independently decides what, if anything, should enter its corpus.

For each CUT, KB may:
- create one or more Documents;
- update one or more existing Documents;
- make no content change and discard the CUT;
- combine content curation with a separate AI-PM Task request when investigation, clarification or a user decision is needed.

There is no one-CUT/one-Document mapping. A CUT is an intake work request, not a command to create a file.

The KB LLM autonomously:
- evaluates reusable knowledge value and domain relevance;
- locates existing relevant Documents and assesses overlap;
- chooses create/update/discard;
- organizes and rewrites Markdown;
- manages tags and metadata;
- maintains provenance/evidence records;
- performs appropriate document splitting, merging, correction or deletion;
- updates `INDEX.md`;
- commits accepted knowledge changes to Git.

No second general-purpose human confirmation gate is added after the user confirms a CUT. KB's autonomy does not authorize it to change PC- or ProjC-owned facts. It may explain or cite those facts, while preserving the owning authority and exact reference.

### 6.1 Problems and AI-PM Tasks

When the KB LLM encounters missing information, unresolved contradictions, unverifiable claims, or a question requiring investigation/user judgment, it may independently request an AI-PM Task.

- Task creation is independent of the CUT outcome.
- KB may create/update some Documents and request a Task in the same consumption.
- KB may discard the CUT and still request a Task if the issue merits follow-up.
- The consumed CUT is not reopened or mutated.
- A later user discussion may produce a new CUT.
- Task identity and lifecycle remain AI-PM-authoritative.
- Follow the central `source + source_request_id` idempotency contract and maintain KB's service-local `todo.md` as a work-tracking aid, not as Task authority.

### 6.2 Terminal outcomes and commit ordering

The per-service CUT outcomes remain `accepted`, `discarded` and `failed`.

- `accepted`: all intended authoritative Markdown changes and the corresponding `INDEX.md` update are committed to KB Git; record commit SHA and update locator, durably persist the terminal result, then callback AI-PM.
- `discarded`: KB completed its evaluation and chose not to absorb the CUT; no content commit is required.
- `failed`: KB determined it cannot complete the request after its own recovery process. Temporary Git/network/dependency failures are not immediate failure.

The LLM must not report `accepted` before the authoritative Git commit and durable terminal result exist.

## 7. Update, deletion and history

The KB LLM may autonomously create, update, reorganize, split, merge and delete Documents without a second user approval.

Deleting a Document removes it from the current corpus and navigation index. A normal deletion is a Git commit; prior Git history remains available for traceability and recovery. Deleting one Document must not delete provenance material or references still used by other Documents.

A content correction is committed as a new Git state. Do not create a separate Document Revision object or duplicate Git's history model.

## 8. Explicit V1 non-goals

- PostgreSQL as a required query or content dependency.
- Vector databases, embeddings or a mandatory RAG pipeline.
- Standalone Source or Evidence domain objects.
- KB-owned Memory or working-context lifecycle.
- Separate Document Revision objects or a second revision state machine.
- Fixed document categories or hierarchical tag taxonomies.
- Mandatory human review/approval of KB curation after CUT confirmation.
- Mechanical splitting based only on byte count.
- A one-CUT/one-Document constraint.
- KB ownership of PC, ProjC, Requirement or Task facts/lifecycles.

## 9. Open design/implementation details

The following are not yet authorized or specified by this design baseline:
- exact Git write credentials, commit identity and protected-branch/write mechanism;
- exact metadata schema validation and stable ID format;
- exact provenance/evidence record syntax and locator normalization;
- repository scanning, index regeneration and integrity-check implementation;
- precise size calculation convention (UTF-8 bytes; 15 KB remains approximate until finalized);
- link rewriting and stable identity/path handling when promoting a file into a directory;
- LLM execution, tool permissions, resource limits and operational safeguards;
- service APIs and transport details beyond the central CUT behavior.

Do not infer implementation authorization from this design baseline. Do not create database schemas, migrations, APIs or production code until the relevant contracts are designed and explicitly authorized.

## 10. Read/Write Worktree architecture

The unified KB/PC/ProjC Git repository may use multiple shared Read Worktrees for all three corpora. Their count is not fixed and may scale with query capacity. KB/PC's write side uses one shared Write Worktree; ProjC uses separate temporary Project Write Worktrees as defined by the unified architecture baseline.

| Worktree | Responsibility | Write permission |
|---|---|---|
| **Write Worktree** | The single CUT consumer; creates, updates, splits, merges and deletes Documents; maintains metadata and `INDEX.md`; validates and commits accepted knowledge | Sole writer |
| **Shared Read Worktree pool** | Serves KB, PC and all ProjC Project queries from integrated main-branch content | Read-only for query instances; updated by the shared sync worker |

KB/PC share one serialized Write Worker. ProjC has Project-scoped concurrent Write Workers. All query instances across KB, PC and ProjC use the shared Read Worktree pool; instances may share a Worktree or use different Worktrees. Query consistency is intentionally best-effort in V1.

### 10.1 Write SHA and periodic synchronization

- The synchronization target is the latest integrated commit SHA on the unified repository's main branch, not an individual Project branch or a Project Writer's unintegrated commit.
- Read Worktrees use detached HEAD and may point to the same commit independently.
- A shared Sync Worker checks for updates once every **one minute** and synchronizes each managed Read Worktree.
- If a Read Worktree HEAD already equals the latest integrated main-branch SHA, no action is needed.
- If it differs, the Sync Worker updates that Read Worktree to the exact SHA using `git reset --hard <target_sha>`.
- After a successful update, that Read Worktree HEAD equals the latest integrated main-branch SHA.
- Read Worktrees may be added or removed according to query capacity needs; failure to synchronize one does not block the others.
- If several Write commits occur between checks, Read catches up directly to the latest recorded SHA; intermediate commits do not need separate synchronization.
- A synchronization failure is retried on a later check. It does not roll back a Write commit, fail an otherwise successful CUT, or block subsequent CUT consumption.
- The exact storage location and update mechanism for the latest integrated main-branch SHA are implementation details; the required behavior is that the Sync Worker can read the authoritative target SHA.

### 10.2 Deliberately accepted read inconsistency

V1 does not attempt to provide snapshot consistency while the Read Worktree is being updated.

- A query may read stale content.
- A query concurrent with synchronization may observe inconsistent or partially updated content.
- No query reference counting, leases, locks, read-directory rotation, atomic directory swap, per-query commit pinning or crash-recovery cleanup is required.
- The Sync Worker does not wait for active queries before updating Read.
- Query instances must not modify the Read Worktree or create commits.

This is an intentional V1 simplicity trade-off. Strong read consistency and protection against transient inconsistent reads are out of scope.

### 10.3 Superseded design alternatives

The following previously discussed alternatives are **not part of KB V1**:
- two Read Worktrees with directory rotation;
- an active `read/current` symlink and atomic directory replacement;
- query-level path pinning for safe Worktree reuse;
- process-level or cross-process reference counting;
- leases, active-query registration, or stale-reference cleanup;
- waiting for queries to finish before synchronizing Read.

## 11. Write Worker concurrency and lifecycle

Write execution is partitioned by the authoritative writable directory, not by a single global worker.

### 11.1 KB and PC shared writable directory

- KB and PC use the same writable directory.
- They share one FIFO queue and one Write Worker for that directory.
- Only one CUT is processed for that shared directory at a time.
- A KB/PC CUT produces one Git commit for its resulting changes.
- The shared-directory writer owns the Git commit; the LLM may edit files but must not commit.
- The commit message includes the complete CUT ID.

### 11.2 ProjC per-Project writers

- ProjC content is partitioned by Project directory.
- Each Project has its own Write Worktree, Writer and logical FIFO queue.
- Each Project Writer processes only one CUT at a time in its own Write Worktree.
- Different Project directories may have active Writers concurrently.
- Work for one Project must not block another Project's Writer.
- Each Project Writer commits its CUT changes on a Project-specific branch in the unified KB/PC/ProjC Git repository.
- Each CUT commit includes the complete CUT ID in its commit message.
- A ProjC Project Writer is started lazily when its Project has pending work. When its queue becomes empty, it may exit; it does not need to remain running for every Project.
- The implementation must ensure that two Writers never write concurrently to the same Project Worktree.
- A Project Writer must not directly update the shared main branch.

### 11.2.1 ProjC integration

- Project-specific branches isolate concurrent writes and commits; they do not create separate Git repositories.
- A shared integration mechanism merges completed Project branches into the ProjC main branch.
- Integration into the main branch is serialized to avoid concurrent ref updates and integration races.
- Because each Project owns a distinct directory, changes from different Projects should normally be independent. If a merge conflict or an unexpected cross-Project change occurs, integration must stop for the affected branch and report the conflict; it must not silently overwrite another Project's content.
- A Project branch is considered integrated only after its changes are successfully merged into the main branch.
- The integration mechanism does not serialize Project-level CUT processing or Project-branch commits; only main-branch integration is serialized.

### 11.3 Shared Write Worker responsibilities

The Writer is the execution and Git-commit boundary; the LLM performs knowledge curation.

The Writer:
1. obtains the next CUT from the queue assigned to its writable directory;
2. marks that CUT as processing;
3. invokes the LLM to evaluate and curate the CUT;
4. checks the resulting file changes;
5. commits all changes for that CUT as one Git commit, when the result is accepted;
6. records the resulting latest `write_sha`;
7. persists the terminal CUT outcome and arranges its callback.

The LLM:
- reads the CUT and relevant existing Markdown;
- independently decides whether to create, update, delete, split, merge or discard Documents;
- edits Markdown, metadata, tags and `INDEX.md` within its assigned writable directory;
- may request an AI-PM Task when follow-up is needed;
- does not execute Git commits.

A discarded CUT creates no knowledge commit. An accepted CUT must have its complete intended Markdown and index changes included in its single commit before `accepted` is reported. Temporary failures follow the existing retry/recovery rules.

### 11.4 Concurrency boundary

Concurrency is allowed across independent writable directories and Worktrees only:
- KB/PC shared directory: maximum one active Writer and one shared Write Worktree.
- Each ProjC Project: maximum one active Writer and one Project-specific Write Worktree.
- Different ProjC Projects: Writers and branch commits may run concurrently.
- ProjC main-branch integration: serialized through one integration mechanism.

This section does not authorize concurrent writes to the same Project Worktree or concurrent updates to the ProjC main branch.

## 12. Change history

- 2026-12-16: Initial KB V1 design decisions consolidated from Owner-confirmed discussion.
- 2026-12-16: Owner confirmed the two-Worktree model and one-minute latest-SHA synchronization; removed read-consistency, double-Read-Worktree rotation and query-reference management requirements.
- 2026-12-16: Owner confirmed directory-scoped Writer concurrency: KB/PC share one serialized writer; ProjC has one lazy-started writer and Write Worktree per Project, with concurrent Project-branch commits and serialized integration into the shared main branch.
- 2026-12-16: Owner confirmed KB, PC and ProjC use one unified Git repository with separate service-owned directories; ProjC Project branches are branches of that same repository.
- 2026-12-16: Owner confirmed a scalable shared Read Worktree pool for KB/PC/ProjC, using detached HEAD and one-minute synchronization to the latest integrated unified main-branch SHA.
