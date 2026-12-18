# Cognition Domains and Unified Retrieval — Current-State Audit

- Observation date: 2026-12-07
- Source repository: [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm)
- Exact source baseline: [`c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Default branch: `master`
- Scope: KB, PC (Product Cognition), ProjC (Project Cognition), unified retrieval
- Method: source, migration, test and canonical-document inspection. No source changes, database access or runtime test execution in this audit.
- CI: querying Actions runs for the exact source commit returned no workflow runs. This is **not** a passing CI result.

## 1. Executive result

| Capability | Status | What current source proves | Main boundary / gap |
|---|---|---|---|
| KB document lifecycle | **IMPLEMENTED** (document publication path) | Human interactive confirmation, append-only content, transactional outbox publication event and indexing consumer | Document-to-memory extraction is not wired; KB Document/Memory remain project-bound despite Team-shared target |
| KB Memory lifecycle | **PARTIALLY_IMPLEMENTED** | Memory proposals, review/current revision and references have service/API paths | No automatic document-to-memory extraction; frontend/MCP coverage is not established here |
| PC | **IMPLEMENTED** (core domain and formalization) | Structured product objects, revisions, proposal/approval, version publication, sources/evidence and tests | Current objects are project-scoped; product-wide shared cognition is not implemented/proven |
| ProjC | **IMPLEMENTED** (core domain and analysis/formalization chain) | Repository/tech-stack/repository-module drafts, source/evidence, proposals, human approval, version publication and relationship model | No direct relationship-draft production entry; `cognition_revision` immutability asymmetry remains; project-scoped |
| Unified Retrieval | **PARTIALLY_IMPLEMENTED** | Single REST query, deterministic/LLM plan path, validation, PC entity retrieval, controlled traversal, fusion/assembly and tests | KB section indexing exists but KB retrieval channel is not yet proven fully connected; several planned channels are gated/unavailable; vector/embedding is not enabled |

The words IMPLEMENTED above apply only to the stated sub-capability. They do not imply complete UX coverage, product-wide scope, production readiness or release acceptance.

## 2. Authority and domain boundaries

The current implementation and canonical architecture documents distinguish:

- **KB** — reusable knowledge assets, documents, revisions, memories, sources and references.
- **PC** — product semantics: product identity, vision, business domains/capabilities, product modules/features, actors, scenarios, processes, rules and decisions.
- **ProjC** — project/repository technical facts: repositories, technology stacks and repository modules.
- Requirements, Design, ADR, Tasks and execution records remain separate business domains; they are not silently reclassified as cognition objects.

PC and ProjC are separate schemas and authority domains. In particular, `repository_module` is not PC's `feature_module`; the ProjC `implements` relationship explicitly links a repository module to a PC feature module.

Evidence:
- [Four-domain authority matrix](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/four-domain/authority-matrix-v1.md)
- [PC/ProjC current architecture audit](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/audit/ia-2026-11-16/P4-03-00-current-cognition-architecture-audit-v1.1.md)
- [ProjC object registry addendum](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/four-domain/object-registry-v1.1-projc-addendum.md)

## 3. KB — Knowledge Base

### 3.1 Document revision publication

**Status: IMPLEMENTED.**

Trace:
1. `POST /v1/kb/documents/{document_id}/revisions/{revision_id}/confirm` is registered in `apps/pm-api/src/kb_memory_api.rs`.
2. The route delegates to `pm_application::kb_service::document::confirm_revision`.
3. `confirm_revision` requires `auth_mode='interactive'`, a human principal and active project membership. It checks that the revision belongs to the specified document, tenant and project.
4. Migration `0006_kb_revision_confirm_columns.sql` adds `confirmed_by` and `published_at`, a consistency CHECK, and a database guard. Content identity fields remain immutable; only `draft → published` is permitted; publication metadata cannot later be changed.
5. Publication state and `kb.document_revision.published` outbox event are committed in the same transaction.
6. `KbDocumentRevisionPublishedHandler` consumes the event. `kb_service/indexer.rs` indexes the current published revision into `kb.document_section_index` and updates `kb.document_index_state` transactionally. It rechecks the current published revision rather than trusting event order; stale events cannot overwrite newer indexes.

Key source:
- [KB confirm service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/kb_service/document.rs)
- [KB API router](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/kb_memory_api.rs)
- [Migration 0006](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/migrations/0006_kb_revision_confirm_columns.sql)
- [KB indexer](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/kb_service/indexer.rs)
- [KB publication flow and consumer boundary](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/four-domain/KB-01-document-to-memory-flow.md)

### 3.2 Memory

**Status: PARTIALLY_IMPLEMENTED.**

The KB API router exposes memory proposal creation, change proposals, listing and detail reads. The service model includes review and current immutable revisions. However, the canonical current-state flow audit explicitly records a broken automatic knowledge-formation path: the published-document handler indexes and notifies, but does not extract a Memory proposal. Memory creation remains a separate manual/API proposal path. Do not describe document ingestion as automatically creating reusable KB memories.

### 3.3 Scope mismatch

**Status: PARTIALLY_IMPLEMENTED against the Team-shared target.**

The current audit records `kb.source` as supporting Team ownership while `kb.document` and `kb.memory` still require a single `project_id`. Therefore the Team-level shared-asset target is not fully realized by the current schema. Project-scoped authorization remains part of the live behavior.

### 3.4 KB test evidence and limitations

- The current repository includes API-level end-to-end chain coverage in [`chain-01-full-loop.spec.ts`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/chain/chain-01-full-loop.spec.ts): analysis → KB draft → human confirmation → cognition proposal/decision → close/publication.
- [`retrieval_negative_matrix.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/retrieval_negative_matrix.rs) exercises KB draft exclusion, historical-version exclusion and index-currentness/isolation scenarios.
- These are source-level test artifacts; this audit did not execute them or claim CI passed.

## 4. PC — Product Cognition

**Status: IMPLEMENTED for the core project-scoped cognition lifecycle.**

Current PC includes:
- Product identity and semantic object types, including product profile/vision, business domain/capability, feature module/feature, actor/scenario/process/page, domain object, business rule and product decision.
- Object identity plus document/document-revision content, cognition revisions and current-revision pointers.
- Proposal/member, approval, formal cognition version/version-member snapshots and idempotent write-operation ledger.
- Sources, evidence and typed relationships.
- Project bootstrap creates the product profile and product vision singleton identities for that project.

The current formalization path is not “AI writes formal knowledge”: AI/service may prepare draft/proposal material, but approval/publication requires the configured human authority gate. The audit report records the review/decision operation separately from final publication; approved proposals are published through the report-close formalization path.

Test evidence:
- [`pc_proposal.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/pc_proposal.rs) covers lifecycle, human/AI authorization, approver grant, L3 freeze, CAS, anchoring, rejection/withdrawal, analysis proposal idempotency and bootstrap singleton behavior.
- [`analysis_report.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/analysis_report.rs) contains the report-close PC publication path.

**Important scope limitation:** the current audit finds PC identity singletons are created per project. It explicitly notes that the same product represented across N projects has N separate, unlinked PC singleton sets. This is not product-wide shared cognition.

## 5. ProjC — Project Cognition

**Status: IMPLEMENTED for the core project-scoped analysis and formalization chain.**

Current object dictionary:
- `repository`
- `tech_stack`
- `repository_module`

The formal domain is introduced by migration `0025`; `0026` adds relationships, conflict objects, version-member endpoint-closure enforcement and the repository-analysis source anchor; `0027` deprecates the four legacy PC snapshot types; `0028` adds a database unique constraint for named ProjC object keys.

The current analysis chain derives technical cognition into ProjC, registers sources/evidence and creates ProjC proposals. The analysis-report close path separately publishes approved PC and ProjC proposals with independent counts and operation keys. ProjC approval/publication has human + A3 authorization, conflict freeze, content anchoring, expected-version CAS and idempotent publication behavior.

Test evidence:
- [`projc_model.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/projc_model.rs) covers draft upsert, identity/revision behavior, lifecycle/immutability guards, source/evidence references and identity deduplication.
- [`projc_formal_chain.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/projc_formal_chain.rs) covers proposal lifecycle, human authorization, CAS/idempotency, conflict freeze, relationship endpoint validation/closure and analysis proposal candidate rules.
- [`analysis_report.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/analysis_report.rs) contains dual-domain source registration and close-time publication.

Known gaps / precise qualifications:
- ProjC relationship schema and service-level draft creation exist, but the current audit says a production relationship-draft authoring entry is not wired. Do not claim the relationship graph is fully populated by production workflows.
- Migration/test evidence protects `projc.document_revision` immutability; the current audit identifies an asymmetry in the separate `projc.cognition_revision` guard compared with PC. Do not describe all ProjC revision records as DB-immutable.
- The model is project-scoped, not a cross-project shared project-cognition catalog.

## 6. Unified Retrieval

**Status: PARTIALLY_IMPLEMENTED.**

### Implemented path

- REST exposes one endpoint: `POST /v1/retrieval/query`. Planning, validation, execution, traversal and evidence are internal module boundaries, not separate public endpoints.
- The endpoint requires `project_id` and project visibility.
- `AI_PM_RETRIEVAL_PLANNER` defaults off. When off, no LLM is called; the deterministic PC+KB fallback plan is used.
- `RetrievalServiceLive` runs plan → validate → execute → traversal → fusion → evidence/context assembly. Planner output and fallback plans pass through the same validator before execution.
- PC entity retrieval is implemented with exact-key/name and ILIKE matching, lifecycle filtering and evidence metadata.
- Controlled traversal uses predefined SQL, active relationships, type whitelist, tenant/project and both-endpoint scope checks, cycle prevention, hop/candidate limits and timeout/truncation reporting.
- RRF fusion and evidence assembly are in the execution path.

Source:
- [REST endpoint](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/retrieval.rs)
- [Retrieval service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/retrieval/service.rs)
- [Retrieval channels](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/retrieval/channels.rs)
- [Traversal](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/retrieval/traversal.rs)
- [Retrieval module contract](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/retrieval/mod.rs)

### Tests

- [`retrieval_service.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/retrieval_service.rs): Planner OFF/timeout/bad JSON/no model policy, PC entity retrieval, KB channel unavailability reporting, cross-project/non-member rejection and malicious planner output rejection.
- [`retrieval_negative_matrix.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/retrieval_negative_matrix.rs): draft/historical/superseded revision exclusion and cross-project/endpoint isolation.
- [`retrieval_traversal.rs`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/retrieval_traversal.rs): direction semantics, cross-domain paths, cycle detection, draft-edge isolation, candidate budget, gaps and multi-path preservation.

### Gaps and gated work

- The retrieval service test contract explicitly records KB independent retrieval as unavailable in the tested V1 path (`kb_index_unavailable`); the existence of KB indexing tables/indexer must not be mistaken for a fully connected KB retrieval channel.
- The technical design keeps vector/embedding behind provider and acceptance gates. No evidence in this baseline proves a production embedding pipeline or pgvector search is enabled.
- Do not claim full PageIndex, BM25, vector, Reranker or complete adaptive retrieval parity merely because these appear in target architecture documents.

## 7. CI and validation

- Source commit verified from the GitHub default-branch commit endpoint: `c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- GitHub Actions workflow-run query for this exact commit returned an empty list.
- The source and tests above were inspected as repository files. No local build, test execution, live database test or browser E2E run was performed during this documentation audit.
- Consequently, this report makes no CI-pass, runtime-health or release-readiness claim.

## 8. Follow-up audit items

1. Inspect KB memory review tests and identify exact frontend/MCP reachability for memory operations.
2. Trace KB and PC/ProjC retrieval channels separately through route, service, migrations, tests and actual query behavior.
3. Recheck ProjC `cognition_revision` immutability and relationship-draft production wiring against the precise source; keep these as explicit gaps until closed.
4. Map approved S01–S05 scenarios and requirements to actual frontend components/routes and E2E tests.
5. Continue with Requirements, Design/ADR, Tasks/Work Items, AI Collaboration, Run/Execution, MCP and external integrations.

