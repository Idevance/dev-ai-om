# AI-PM PC / ProjC / KB Implementation Baseline

- Audit ID: `IDEVANCE-COG-BASELINE-01`
- Related Task: [DEV-TASK-027 — Domain Object Inventory and Cross-Repository Sharing Audit](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Status: **Static source/document baseline; implementation evidence classified, not an end-to-end runtime acceptance**
- Implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact default-branch baseline: `master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d` (verified via GitHub commit endpoint on 2026-12-09; commit authored 2026-12-08)
- Governance repository baseline: `Idevance/dev-ai-om/main` at the time of this report
- Method: read-only inspection of current source paths, migrations, existing audit/evidence documents and cognition specifications. No implementation repository was modified; no database/runtime operation or test rerun was performed.

## 1. Executive conclusion

The Owner's recollection is correct: **PC (Product Cognition), ProjC (Project Cognition) and KB (Knowledge Base) are already implemented as distinct AI-PM domains.** They have schemas, application services, formal lifecycle mechanisms and cross-domain integration. They are not greenfield design areas.

The remaining work is primarily **implementation-to-target reconciliation, gap closure, product-scope migration, authority/storage convergence, evidence refresh and end-to-end validation**. Downstream design Tasks must not recreate these domains or duplicate their existing proposal/revision/publication models.

This baseline distinguishes:
- `IMPLEMENTED`: default-branch source contains the stated domain structures and write paths; this does not automatically prove every end-to-end scenario has passed.
- `PARTIALLY_IMPLEMENTED`: a meaningful path exists, but material constraints, consumers, migrations or validations remain absent.
- `DESIGNED`: a target contract or design exists, but the corresponding default-branch implementation is not present.
- `UNKNOWN`: not established by the inspected evidence.

## 1A. Historical terminology clarification

The current names must be read with their historical timeline in mind. Owner context on 2026-12-09 explains that early AI-PM materials used **PC** for **Project Cognition**, before Product Cognition was introduced as a separate concept. Product Cognition was introduced later and the dedicated `pc.*` schema uses PC for Product Cognition. The Project technical-cognition domain was then separated into `projc.*` / ProjC.

This is consistent with the audit trail:
- Earlier S01-04 / `ai.cognition_*` and `ai.project_knowledge` materials use Project Cognition semantics.
- The newer `pc.*` schema and Product Cognition documents describe product concepts such as product profile/vision, business capabilities, features, actors, scenarios, processes and rules.
- The later `projc.*` schema describes repository, tech stack and repository module facts.

Therefore, historical occurrences of “PC” cannot be mechanically reinterpreted as today's Product Cognition. Preserve original wording in historical artifacts; use PC exclusively for Product Cognition and ProjC exclusively for Project Cognition in new artifacts. Any data migration must follow schema/workflow semantics, not abbreviation text.

## 1B. Owner-provided operating profile for the three domains

The Owner's design input on 2026-12-09 distinguishes their expected write/read patterns:

| Domain | Expected operating pattern | Architectural consequence |
|---|---|---|
| KB | Read-heavy, append-heavy, relatively few modifications; very large and historically cumulative | Preserve source and revision history; optimize ingestion idempotency, indexing, retrieval, historical lookup and authority filtering |
| PC | Frequent additions, governed revisions and reads | Immutable revision/proposal/approval/published-version lifecycle must support ongoing product evolution |
| ProjC | Frequent additions, governed revisions and reads | Evidence- and commit-aware technical cognition must support repository reality changing over time |

“Frequent modification” in PC/ProjC means new governed revisions, not destructive in-place rewriting of published facts. This is an Owner-provided design input, not yet a frozen storage/retention/performance decision.

## 1C. KB architecture evolution: llm_wiki inspiration to a hybrid

The AI-PM repository contains a 2026-11-09 knowledge-layer selection record, `docs/architecture/knowledge-services/kb-pc-knowledge-layer-model-selection-v1.md`. It describes an **llm_wiki-inspired knowledge-production loop combined with PageIndex-style retrieval**, rather than a literal adoption of llm_wiki:

- Borrow ingest / index / lint as knowledge operations; preserve immutable original sources and process incrementally by content hash.
- Use hierarchical document/section navigation and anchors for retrieval, with keyword search and later gated vector channels.
- Keep AI-PM's own candidate → human confirmation/review → published revision governance; no LLM direct overwrite or autonomous publication.
- Preserve version families and superseded revisions. The historical selection explicitly warns against flattening successive versions of a policy into one wiki page.
- Keep structured product and project technical cognition in governed PC/ProjC rather than treating all extracted content as one wiki page.

The selection document was itself labeled a decision draft awaiting confirmation. It is reliable evidence of the historical design direction, but not proof that every proposed ingest/index/lint, wiki catalog or lint workflow was implemented. Current source has KB Source/Document/Memory, section FTS and RetrievalPort foundations; audits still record gaps in extraction-to-memory generation, complete catalog/lint operations, old Git-backed `ai.*` versus new PostgreSQL-backed `kb.*` convergence and Team-owned Document/Memory storage. The exact current status is summarized in §5 and the cited KB audit.

## 2. Source baseline and branch discipline

The current AI-PM default branch was verified as:

```
1e85c77d75cf145838f1068f3c1850fe07261f3d
```

This is the source of truth for the classifications below. The separate `feat/team-wide-collaboration-greenfield` branch and PR #55 are not part of this master baseline; branch-only changes must remain labeled as such until merged and re-audited. In particular, a Team-wide access fix on that branch must not be used to claim that master already has the behavior.

Useful canonical code locations:
- PC: `crates/pm-application/src/pc/`
- ProjC: `crates/pm-application/src/projc/`
- KB: `crates/pm-application/src/kb_service/`
- Retrieval: `crates/pm-application/src/retrieval/`
- Cross-domain contracts: `crates/kb-pc-contracts/`
- Analysis integration: `crates/pm-infrastructure/src/kb_pc_analysis.rs`
- API adapters: `apps/pm-api/src/`
- Database migrations: `migrations/`

## 3. PC — Product Cognition

### 3.1 Implemented on master

**Status: IMPLEMENTED — Project-scoped PC engine and formal lifecycle.**

The existing PC domain includes:
- Stable cognition object identity and object-type registry.
- Immutable/versioned cognition revisions and document revisions.
- Product-cognition versions and immutable version-member snapshots.
- Proposal and proposal-member workflow.
- Human approval records and formal publication.
- Typed relationships, sources and evidence.
- Idempotent write-operation support, optimistic concurrency/CAS and outbox publication events.
- Draft generation from analysis and controlled formal publication.

Representative implementation:
- `crates/pm-application/src/pc/object.rs` — draft object/revision creation.
- `crates/pm-application/src/pc/proposal.rs` — proposal lifecycle, analysis-origin proposals and approval.
- `crates/pm-application/src/pc/publish.rs` — formal version publication transaction.
- `crates/pm-application/src/pc/relationship.rs` — typed relationship endpoint handling.
- `crates/pm-application/src/pc/mod.rs` — domain policy, hashing and authorization helpers.
- `migrations/0001_baseline.sql` — PC schema, constraints, indexes and triggers.

The PC publish path is not merely a CRUD endpoint: the existing implementation documents and enforces proposal/approval anchoring, human authorization, expected-version CAS, conflict freeze checks, canonical snapshot hashing, version/member creation, lifecycle transition, audit and outbox in a governed transaction.

### 3.2 Target not yet implemented

**Status: DESIGNED — Product-scoped ownership target.**

Owner decision PC-PROD-01 establishes canonical PC ownership by `product_id`, using the existing `core.product` aggregate. A Product may have multiple associated Projects; there must be one canonical Product-level cognition identity rather than one PC copy per Project.

However, the inspected master PC schema and service paths remain Project-scoped:
- `project_id` remains required on current PC persistence and write paths.
- The current PC schema does not yet carry the target Product ownership model.
- Product–Project association and Product-addressed PC context/reference semantics are not evidence of a completed PC storage migration.
- ProjC `implements` assertions must remain owned by ProjC and must not publish or mutate the Product PC endpoint.

Therefore:
- PC is **not** greenfield.
- The PC lifecycle engine should be preserved and migrated, not redesigned from zero.
- DEV-TASK-033 should focus on Product-scoped target reconciliation, table/consumer migration, compatibility, authorization and rollout.

Canonical target documents:
- `docs/cognition/product-cognition.md`
- `docs/designs/IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md`
- `docs/designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md`
- `docs/designs/PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md`
- `docs/audit/PC-PROD-STATIC-SCHEMA-INVENTORY-V1.md`
- `docs/audit/PC-PROD-TABLE-MIGRATION-MAPPING-V1.md`
- `docs/audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md`

## 4. ProjC — Project Cognition

### 4.1 Implemented on master

**Status: IMPLEMENTED — Project-scoped technical cognition and formal lifecycle.**

The existing ProjC domain has a dedicated `projc.*` schema and application module. Its core object taxonomy includes:
- `repository`
- `tech_stack`
- `repository_module`

It also has:
- Cognition object/revision and published version/version-member structures.
- Typed relationships, including Project-owned `implements` assertions to PC feature modules and ProjC-local `depends_on` relations.
- Source/evidence provenance.
- Proposal, approval and publication flow.
- Conflict objects and conflict freeze checks.
- Analysis worker integration that derives technical facts into ProjC candidates and proposals.
- API and UI read surfaces for ProjC proposals/revisions in the inspected historical delivery evidence.

Representative implementation:
- `crates/pm-application/src/projc/` — object, proposal, publish, relationship, conflict and domain modules.
- `crates/pm-infrastructure/src/kb_pc_analysis.rs` — analysis-derived KB/PC/ProjC integration.
- `migrations/0025_projc_domain_bootstrap.sql`
- `migrations/0026_projc_formal_chain.sql`
- `migrations/0027_pc_snapshot_dictionary_deprecated.sql` — PC snapshot object dictionary retirement after technical cognition was routed to ProjC.
- `crates/pm-application/tests/projc_formal_chain.rs`
- `crates/pm-application/tests/kb_pc_repo_flows.rs`

Existing historical delivery evidence records ProjC repository/tech-stack/module derivation, formal proposal lifecycle and a full repository-analysis worker flow. These are source/test artifacts in the repository, not a claim that the same flow was rerun during this 2026-12-09 audit.

### 4.2 Known gaps and integrity questions

**Status: PARTIALLY_IMPLEMENTED for full target integrity and operational proof.**

The inspected architecture evidence records:
- A ProjC cognition-revision immutability-guard asymmetry relative to PC in the audited baseline. Re-check the current migration/source before deciding whether it remains open; do not assume it was fixed.
- The audited ProjC schema had no foreign keys, relying on application validation, CHECK constraints, triggers and unique indexes. Reconcile this against the current source and approved integrity policy.
- ProjC source registration/idempotency and cross-domain reference resolution need a current write-path audit.
- The `implements` edge is a Project assertion about implementation, not permission to access or mutate Product PC.
- Commit freshness, selected/confirmed analysis commit, multi-repository read models, bootstrap and failed-intake recovery are separate design concerns; they must not be represented as already complete merely because the cognition domain exists.

DEV-TASK-034 should therefore be a targeted implementation-gap and integration/bootstrap design, not a new ProjC domain design. DEV-TASK-028 remains separately gated and is not activated by this baseline.

Canonical context:
- `docs/cognition/project-cognition.md`
- `docs/audit/ia-2026-11-16/P4-03-00-current-cognition-architecture-audit-v1.1.md`
- `docs/audit/phase4-2026-11-16/P4-03-Phase2-V1.1-Independent-Review-Package/05-PC-ProjC-Code-Evidence.md`
- `crates/pm-application/tests/projc_formal_chain.rs`

## 5. KB — Knowledge Base

### 5.1 Implemented on master

**Status: IMPLEMENTED — KB Source, Document, Memory and retrieval foundations.**

The current `kb.*` domain includes:
- `kb.source` and `kb.source_project` for source identity and project association.
- `kb.document` and append-only `kb.document_revision`.
- `kb.memory`, `kb.memory_revision` and `kb.memory_ref`.
- Document ingestion, revision confirmation/publication and published-revision outbox events.
- Memory create/change/withdraw proposals and human review with CAS/version advancement.
- Rebuildable chapter/section FTS indexing and index-state tracking.
- A unified retrieval service with PC entity/FTS and KB section channels, policy-aware planning, evidence and RRF assembly.

Representative implementation:
- `crates/pm-application/src/kb_service/document.rs` — ingestion and human-gated document revision confirmation.
- `crates/pm-application/src/kb_service/memory.rs` — memory proposal/review/version lifecycle.
- `crates/pm-application/src/kb_service/source.rs` — source registration and project association.
- `crates/pm-application/src/kb_service/indexer.rs` — section index build/rebuild.
- `crates/pm-application/src/retrieval/` — retrieval planning, policy and evidence assembly.
- `crates/pm-infrastructure/src/kb_pc_handlers.rs` — outbox-driven published-document indexing.
- `crates/kb-pc-contracts/src/retrieval.rs` and `registry.rs` — cross-domain references and retrieval contracts.
- `migrations/0001_baseline.sql`, `0006*`, `0008*` and subsequent KB/retrieval migrations.

Formalization boundaries already exist: AI can prepare candidates; document confirmation and memory review require a trusted human path. A draft candidate is not a published knowledge revision.

### 5.2 Known gaps and target mismatches

**Status: PARTIALLY_IMPLEMENTED for Team-owned asset scope and full content authority.**

1. **Two KB/document systems coexist.** The legacy `ai.project_document` / `ai.document_revision` path uses Git-backed document content; the newer `kb.*` service stores Markdown body content in PostgreSQL. They serve overlapping but non-identical workflows and have not been fully reconciled.
2. **KB Document and Memory ownership remains Project-bound in the inspected schema.** The target architecture describes Team-owned reusable assets with optional Project associations. The current source audit records required `project_id` on `kb.document` and `kb.memory`; full Team-owned multi-Project storage is not implemented.
3. **Content authority is not fully aligned.** The newer KB Document Revision body is physically stored in PostgreSQL and has no complete Git write-back path. Historical Phase 3 records classify this as an acknowledged deviation from the intended Markdown + Git sole-authority model, not as a decision making PostgreSQL authoritative. The Owner reconfirmed on 2026-12-09 that Markdown (including Front Matter) is the sole content authority and DB is an auxiliary query/projection layer. Do not silently claim parity.
4. **Memory review queue integration is incomplete.** The memory human-review lifecycle exists, but its pending work was not fully surfaced in the unified review center in the inspected audit.
5. **Retrieval is not fully feature-complete.** Current inspected channels include PC entity/FTS and KB section FTS. Embedding/vector retrieval and other WP-6 gated capabilities remain gated; the chapter/section FTS index is not proof of a fully implemented semantic PageIndex.
6. **End-to-end operational proof remains distinct.** Existing migrations, service tests and historical worker evidence do not by themselves prove the full current deployed path and production data lifecycle.

DEV-TASK-035 should focus on convergence and migration of the existing KB systems, ownership/storage authority, Team sharing, review integration and retrieval evidence. It must not create a third knowledge store or copy Requirements/Tasks into KB as generic content.

Canonical context:
- `docs/cognition/kb.md`
- `docs/architecture/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md`
- `docs/architecture/knowledge-services/pc-kb-unified-retrieval-implementation-taskbook-v1.md`
- `docs/audit/kb-analysis-pc-2026-11-15/00_summary_report.md`
- `docs/audit/kb-analysis-pc-2026-11-15/02_kb_domain_audit.md`
- `crates/pm-application/src/kb_service/`
- `crates/pm-application/src/retrieval/`

## 6. Cross-domain integration already present

The existing repository-analysis integration is materially implemented:
1. Repository analysis produces a report and derived content.
2. The worker writes a KB Document Revision candidate.
3. Human confirmation publishes the KB revision.
4. Analysis-derived technical facts are registered as ProjC candidates with source/evidence.
5. ProjC proposals follow their own formal proposal/approval/publication lifecycle.
6. Product cognition proposals are separately governed; technical ProjC facts must not be routed into deprecated PC technical-snapshot object types.
7. Unified retrieval consumes published PC/KB information through registered contracts.

This is not a single fully proven production E2E assertion. The historical audit records gaps in report/run linkage, report-body ownership/reference integrity, some legacy knowledge write paths and real-data exercise. Keep those gaps visible; do not flatten the flow into “complete” without exact current CI/runtime evidence.

## 7. Consolidated capability matrix

| Capability | Classification on inspected master | Notes |
|---|---|---|
| PC object/revision/proposal/approval/version lifecycle | `IMPLEMENTED` | Existing Project-scoped formal cognition engine |
| PC Product-scoped ownership and multi-Project canonical identity | `DESIGNED` | Owner target approved; schema/service migration not implemented |
| ProjC repository/tech-stack/module domain | `IMPLEMENTED` | Independent Project-scoped domain |
| ProjC formal proposal/approval/publication | `IMPLEMENTED` | Existing formal chain and tests; current full E2E not rerun here |
| ProjC integrity/freshness/bootstrap closure | `PARTIALLY_IMPLEMENTED` | Specific integrity and bootstrap gaps need refreshed audit |
| KB source/document/memory lifecycle | `IMPLEMENTED` | New `kb.*` domain and services exist |
| KB Team-owned Document/Memory multi-Project storage | `DESIGNED` | Current schema remains Project-bound |
| KB legacy/new content-system convergence | `PARTIALLY_IMPLEMENTED` | `ai.*` Git-backed and `kb.*` PG-carried paths coexist; Markdown + Git remains the content authority target |
| KB human confirmation/review gates | `IMPLEMENTED` | Current master behavior must be rechecked against Team-wide branch changes |
| KB section FTS and retrieval foundation | `IMPLEMENTED` | Not equivalent to all PageIndex/vector capabilities |
| KB vector/embedding retrieval | `DESIGNED` / gated | Not active in inspected retrieval channel set |
| Cross-domain references and retrieval contracts | `IMPLEMENTED` | Contract and resolver foundations exist; not every edge/path is complete |
| Full deployed PC/ProjC/KB E2E acceptance | `UNKNOWN` | Not executed as part of this static audit |

## 8. Consequences for downstream Tasks

Do not restart PC, ProjC or KB domain design from zero. Preserve existing aggregates, lifecycle semantics and code unless a gap is proven.

| Task | Corrected design framing | Core question |
|---|---|---|
| DEV-TASK-031 | Cross-domain domain-object ownership/lifecycle closure, consuming the existing PC/ProjC/KB implementations | How do existing cognition domains relate to Product, Project, Team, Task, WorkPackage and Evidence without duplicate aggregates? |
| DEV-TASK-033 | Product-scoped PC migration and compatibility closure | How to migrate the existing Project-scoped PC engine to one canonical Product-owned identity and version stream? |
| DEV-TASK-034 | ProjC integrity, evidence freshness, bootstrap/read-model and intake-recovery gap closure | What must be fixed or specified around the existing ProjC implementation without recreating its domain? |
| DEV-TASK-035 | KB dual-system convergence, Team-owned asset migration and authority/retrieval closure | How to reconcile legacy Git-backed `ai.*` documents and new PG-backed `kb.*` assets with the approved content and Team ownership model? |
| DEV-TASK-036 | Cross-repository protocol and evidence integration | What existing contracts/flows are stable across AI-PM, SEM, Runner, Artifact and MCP, and what is still missing? |
| DEV-TASK-037 | AI collaboration workflow composed from existing Task/Run/Delivery/Review/Acceptance and cognition services | How does the control plane delegate external Harness/human work and ingest evidence without inventing parallel execution/task models? |

Dependency and authorization rules remain unchanged. This report does not activate any Task, approve a design, authorize implementation, or satisfy DEV-TASK-027's independent review/Outbox/API evidence gates. DEV-TASK-030 remains pending Owner acceptance unless separately accepted.

## 9. Required follow-up evidence

1. Refresh the exact AI-PM master baseline at the activation of each downstream design Task.
2. Complete DEV-TASK-027's remaining migration/table-to-code reconciliation, REST/MCP DTO matrix, Outbox runtime replay/unknown-version/dead-letter/idempotency evidence and independent review.
3. Reconcile the current ProjC immutability/foreign-key/source-integrity findings against all migrations after the historical audit.
4. Map every PC and ProjC table/consumer for the Product-scope migration, including REST, MCP, retrieval, event payloads, UI, tests and existing data.
5. Map all old `ai.*` document/knowledge writers and all new `kb.*` writers before selecting a KB convergence strategy.
6. Verify Team-wide access behavior against merged master only; do not rely on unmerged PR #55 behavior.
7. Run focused and full test/CI plus a controlled non-production E2E exercise only under a separately authorized validation plan.

## 10. Audit limitations

- This is a static source/document baseline, not a production database audit.
- No live database row counts, deployed service behavior or current production data were inspected.
- Existing historical test and CI results are cited as prior evidence, not rerun results.
- Branch-only code is excluded from master classifications.
- No Task status, authorization, implementation code, schema, PR, deployment or release state was changed by this report.


## 11. Owner clarification: KB Markdown authority and database projection

The Owner reiterated on 2026-12-09 that the original KB principle is **Markdown as the sole authority, with the database as auxiliary query support**. Markdown files should carry a compact metadata header (Front Matter) so an LLM/service can identify the document, its type, scope and references from the header, then read the body and exact revision when relevant. Every KB body does not need to become a database-authoritative record.

The authority split is:
- Canonical content and semantic document metadata: Markdown file + Git history.
- Front Matter: canonical, versioned metadata embedded in the Markdown file (exact schema still to be designed).
- PostgreSQL: derived projection for lookup/filtering, parsed metadata, hashes, Git commit/blob pointers, current/revision lookup, workflow coordination and operational query state.
- Search/section/PageIndex/vector indexes: derived and rebuildable retrieval structures.
- Binary originals: Source/Artifact storage, cited by canonical Markdown; Markdown does not replace binary bytes.

This corrects the wording in §5.2 and §7: the current `kb.document_revision.content` column is a physical PG content carrier, not proof that PostgreSQL is the approved knowledge authority. The Phase 3 ledger records Markdown + Git as the intended sole content authority, acknowledges the current PG deviation, and states that Git migration is not in the Phase 3 critical path without abandoning the target; PG/Git dual-primary writes are prohibited.

The database projection must be rebuildable/reconcilable from canonical Markdown + Git plus explicitly classified external workflow events. It cannot silently override the canonical Markdown body or become a second primary content authority. Front Matter references to Tenant, Project or Product express identity/association/applicability, not authorization. Access is enforced by services before content is returned.

An illustrative Front Matter shape (not frozen):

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

This Owner clarification is a design input to be reconciled in DEV-TASK-035. It does not authorize a Git migration, database/schema changes, backfill, Task activation or implementation.
