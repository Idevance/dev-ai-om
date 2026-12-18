# Idevance Cognition Retrieval Architecture Baseline V1

- Date: 2026-12-16
- Status: **Migrated architecture baseline; implementation status remains source-evidence-bound**
- Scope: Unified retrieval across Product Cognition (PC), Knowledge Base (KB), and the S02 Requirement domain; this document does not merge those domains or transfer their knowledge authority.
- Source repository: `Idevance/ai-pm`
- Source branch and commit: `master@f040e94126f29132b48e8d1fde293a328c12ec42`
- Primary source: [PC / KB Retrieval Technical Design Baseline V1.1](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md) — blob `395d211efc300512b6270713d0cffc645bc2118e`
- Supporting source: [PC / KB Unified Retrieval Implementation Taskbook V1.0](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/knowledge-services/pc-kb-unified-retrieval-implementation-taskbook-v1.md) — blob `c7a0fe2008166cb37db84221f9d542814afea86b`
- Supporting code-reality review: [Expert Design × Code Reality Review V1.0](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/knowledge-services/pc-kb-retrieval-expert-review-code-reality-v1.md) — blob `a83b12c2b32c5e63e3286acc984704f4fab13afb`
- Central domain parents: [KB](../cognition/kb.md), [Product Cognition](../cognition/product-cognition.md), [Project Cognition](../cognition/project-cognition.md)
- Migration disposition: **PARTIAL_MIGRATION**. This document consolidates the reusable retrieval architecture and its recorded decisions. Detailed implementation evidence, source-specific schemas, test reports and operational instructions remain in the implementation repository and require current-baseline verification before being treated as current facts.

## 1. Purpose and authority boundaries

Retrieval is shared infrastructure for discovering and assembling evidence. It is not a fourth knowledge-owning domain.

- PC remains authoritative for Product Cognition objects and PC-owned relationships.
- KB remains authoritative for knowledge documents, revisions, memories and KB-owned relationships.
- S02 remains authoritative for requirements and acceptance criteria (including `delivery.requirement_revision` and `delivery.requirement_acceptance_criterion`).
- Retrieval owns query planning, policy validation, read-only channel orchestration, controlled traversal, fusion and evidence assembly. It does not create, confirm, publish or mutate formal knowledge or relationships.
- Search indexes, PageIndex structures, embeddings and other retrieval projections are derived and rebuildable. They never replace authoritative content, revision state or relationship lifecycle state.

The central cognition documents define domain meaning and ownership. This document defines the cross-domain retrieval contract only.

## 2. Owner-confirmed architecture decisions

The source baseline records Q1=B and Q2=A as formal retrieval decisions:

| Decision | Baseline |
|---|---|
| Q1 — query routing | Intent-aware adaptive retrieval: understand intent and select the appropriate retrieval domains/modes. |
| Q2 — cross-domain retrieval | PC/KB cross-domain multi-hop retrieval is part of V1, not deferred merely because implementation is complex. |
| Retrieval scope | PC-only, KB-only, combined PC+KB and controlled cross-domain traversal. The actual graph can include S02 Requirement endpoints; do not describe Requirement as a KB document type. |
| Retrieval ownership | PC and KB keep separate knowledge models and data ownership. One logical Retrieval Service coordinates them. |
| Index authority | All retrieval indexes are derived projections, never formal knowledge authorities. |
| Formalization | AI may prepare candidates; formal publication/confirmation remains with the owning domain's human-governed workflow. |
| Retrieval mutability | Retrieval is read-only with respect to PC, KB and S02 authoritative records. |

The source taskbook labels its WP decisions as approved/finalized within that source design. Migration preserves those source statuses and does not itself authorize implementation or change an API/schema.

## 3. Logical architecture and service boundary

The logical request path is:

1. Query understanding and plan generation.
2. Deterministic Policy Validator.
3. Adaptive router selecting permitted domains and retrieval channels.
4. Domain adapters for PC, KB and the S02 requirement endpoints.
5. Controlled relationship traversal where requested and authorized.
6. Candidate filtering, per-channel ranking and RRF fusion.
7. Evidence and context assembly with authority, version, provenance, gaps and budget reporting.
8. LLM reasoning over the returned evidence; the LLM does not change formal knowledge.

The Retrieval Service is a logical application boundary, not a requirement to deploy a new microservice. The source baseline selects an in-process orchestration module and a `RetrievalPort` contract, preserving PC-Service and KB-Service ownership.

### 3.1 API surface

- V1 public REST entry point: `POST /v1/retrieval/query`.
- Internal port capabilities: `plan`, `validate`, `execute`, `expand`, and `evidence`.
- Do not expose separate public `/plan`, `/execute`, `/expand` or `/evidence` endpoints in V1. In particular, public expansion must not bypass plan validation and policy enforcement.
- The source taskbook requires `execute` to accept only a `ValidatedPlan` whose constructor is private to the validator boundary.
- The source taskbook records the existing MCP four-tool signatures as frozen; adding an MCP retrieval tool requires a separate decision.

These are architecture contracts, not claims that the current default branch implements every path. Verify current source and route/test evidence before making implementation claims.

## 4. Planner and deterministic policy validation

The LLM planner may interpret intent, identify candidate anchors, rewrite queries and propose a retrieval plan. It must never:
- generate or execute SQL;
- select arbitrary tables or data sources;
- decide authorization or override caller scope;
- bypass registered relationship types;
- expand hop, candidate or timeout budgets;
- cause draft or unauthorized historical content to enter formal results.

The Policy Validator is deterministic code and is the sole execution gate. Its six validation responsibilities are:

1. **Caller visibility:** enforce the actual caller's tenant/project/team visibility using the owning domain's authorization boundary; do not trust caller-supplied identity or project fields.
2. **Cross-domain boundary:** enforce the V1 same-project boundary; cross-project traversal is denied. The source taskbook records this as a hard-coded V1 policy, not a configurable project flag.
3. **History policy:** current published content is the default. Historical published revisions may be retrieved under the explicit history policy and must remain visibly historical. Drafts are never returned to Agent/API-key retrieval.
4. **Relationship allowlist:** require an active registered relationship type and valid source/target endpoint type membership. Unknown or inactive types cannot be traversed.
5. **Budget clamps:** default traversal depth is 3, hard maximum 5; candidate count maximum 60; total request timeout maximum 8 seconds. The request budget is shared across traversal hops, not reset per hop.
6. **Sensitive knowledge:** fail closed where a sensitivity rule exists or cannot be evaluated; reserve a deterministic policy hook. Do not infer permission from an embedding or index hit.

Planner disabled, unavailable, timed out or invalid output must yield one deterministic fallback plan (PC+KB baseline query, zero traversal hops, fixed bounded budget), with machine-readable degradation metadata. A valid JSON response is not automatically a safe or executable plan.

Agent/API-key retrieval is permitted for published knowledge within the caller's explicit project scope. This does not grant the machine principal the ability to confirm or publish a revision. KB confirmation remains a separate human-interactive operation; retrieval and confirmation must not share an authorization shortcut.

## 5. Retrieval channels and V1 ranking

### 5.1 V1 channels

The finalized taskbook narrows V1 RRF inputs to three channels:

| Channel | Responsibility | V1 status in source design |
|---|---|---|
| `pc_entity` | Structured PC entity lookup, including exact ID/key/name before fuzzy matching and contextual ordering | Included |
| `pc_fts` | PC revision full-text retrieval | Included |
| `kb_section` | KB section retrieval with a composite internal rank | Included |

PageIndex is a navigation/section-location capability inside KB section retrieval, not a fourth independent RRF channel. Counting the same KB source once as FTS and again as PageIndex would double-count it.

Vector channels (`pc_vector`, `kb_vector`) are gated extensions, not part of the V1 RRF baseline. A future vector channel must enter RRF as an independent candidate source only after the full evaluation suite demonstrates an actual improvement.

### 5.2 PostgreSQL FTS is not BM25

The taskbook explicitly corrects the terminology: PostgreSQL `tsvector` / `tsquery` / GIN with `ts_rank` or `ts_rank_cd` and shared CJK bigram preprocessing is PostgreSQL Full Text Search (FTS), **not BM25**. Do not call the V1 implementation BM25 or introduce a new search extension merely to preserve the old phase label.

- Indexing and query processing must use the same CJK bigram tokenizer and Unicode normalization rules.
- Preserve single CJK characters as tokens so short queries do not silently disappear.
- Exact ADR/Requirement/Design keys and IDs must be resolved by structured lookup, not depend on full-text ranking.
- True BM25 or an extension such as pg_search remains gated by the real-corpus evaluation decision (D-8).

### 5.3 KB section composite ranking

The source taskbook defines KB section-internal ranking inputs: FTS rank, title match bonus, anchor match bonus, document-type weight and reference-anchor bonus. Initial illustrative weights in that source are architecture/decision=12, requirement=11, other=10. These are channel-internal ranking configuration, not authority weights or universal quality scores.

## 6. Cross-domain relationship traversal

### 6.1 Relationship authority

- Formal PC-owned relationships are maintained and confirmed by PC.
- Formal KB-owned relationships are maintained and confirmed by KB.
- S02 requirement and acceptance-criterion records remain S02-owned endpoints.
- `owner_domain` means the domain that has confirmation authority for that relationship type. It does not mean whichever service happens to be able to write the row.
- Retrieval reads and traverses relationships; it does not own relationship creation or publication.

The graph is not simply PC↔KB. The source code-reality review corrected the earlier semantic error: Requirement is an S02 domain object, not a KB `doc_type=requirement`. The relevant cross-domain model can therefore connect PC, KB and S02.

### 6.2 No dual confirmation authority

A shared physical relationship table or common lifecycle primitive does not merge business confirmation authorities. In particular:
- A KB-owned relationship must not be made formally active through a PC Proposal/Publish workflow.
- Reusing PC relationship storage does not give PC the right to confirm KB-owned relationship types.
- A relationship's `active` state is not the same as a document revision's `published` state. They are separate state machines with separate owners.
- Where V1 lacks a KB relationship confirmation workflow, KB-owned relationship instances may remain draft and must not enter formal traversal. Test fixtures may exercise engine behavior with active rows, but fixtures do not authorize a production bypass.

### 6.3 Traversal semantics

- V1 traversal uses registered formal relationships only. Evidence-reference and memory-reference graph expansion are reserved for separate evaluation; they are not implicitly enabled.
- Use controlled, constant SQL (for example, recursive CTEs), never LLM-generated SQL.
- Enforce tenant/project visibility at every hop and validate both relationship endpoints against the same boundary. A dirty cross-project endpoint must not leak through an otherwise visible edge.
- Detect cycles with a visited-path structure and a hop limit.
- Default to 3 hops, hard maximum 5; maximum 60 candidates; share the 8-second total request budget.
- Prefer shorter paths, but preserve distinct valid paths to the same endpoint. Direct and indirect paths must not be collapsed into a pathless conclusion.
- Reverse traversal changes traversal direction, not the relationship's semantic type. Record `Forward` or `Reverse`; never invent a reverse relationship type.
- If the budget expires, return partial results with `truncated=true`; callers must not describe a truncated impact analysis as complete.

The source taskbook defines machine-readable traversal gaps including: `no_registered_relationship`, `no_active_edge`, `endpoint_not_allowed`, `traversal_depth_exceeded`, `candidate_budget_exceeded`, and `traversal_timeout`. Missing relationships must be reported as gaps, not fabricated.

### 6.4 Seed and owner-domain decisions

The source taskbook's final WP-2 decision removes the proposed duplicate `rule-enforced-by-requirement` seed because reverse traversal of existing `constrains` expresses the same formal relationship in the opposite traversal direction. It retains distinct direct semantics where a chained path is not equivalent to a direct relationship.

The taskbook also records that KB-owned relationship types without a KB confirmation surface remain draft in V1. This baseline preserves that boundary rather than copying seed lists as a new central schema authority. Exact seed keys and endpoint arrays remain implementation-owned data and must be verified against current migrations before changes.

## 7. Fusion, authority and evidence assembly

### 7.1 RRF

RRF uses an initial smoothing constant `k=60`. Only candidates that have already passed permission, version and authority hard filters may enter RRF. Traversal edges do not participate in RRF: they are structured relationship evidence, not similarity-ranked documents.

Deduplicate textual evidence by domain/type/object/revision while retaining contributing channel provenance. Apply deterministic tie-breakers so equal ranks do not produce unstable evidence order.

### 7.2 Five independent dimensions

The Evidence output keeps five dimensions separate:

- **Relevance** — textual/semantic match quality from retrieval channels.
- **Authority** — whether the source is formally authoritative.
- **Version** — current versus historical/superseded revision status.
- **Relationship** — formal path provenance and path characteristics.
- **Freshness** — age/freshness of the underlying authoritative version.

Do not collapse these into a single opaque quality score. RRF rank is internal ordering metadata; it is not a formal authority or evidence-quality judgment. Freshness cannot override permissions, publication status or version policy.

### 7.3 Authority vocabulary

The source baseline defines the normalized evidence vocabulary:

- `current_published`
- `historical_published`
- `draft_candidate`
- `superseded`
- `speculative`

Draft candidates and speculative relationships are not formal evidence for normal Agent retrieval. Superseded revisions may be returned only under explicit historical policy and must never be represented as current.

### 7.4 EvidenceBundle

The response must preserve:
- evidence identity and owning domain;
- object and exact revision identity;
- authority/version/freshness state;
- retrieval channel and relevance metadata;
- exact source locator (document/section/anchor/line or equivalent);
- complete typed relationship paths, including direction;
- traversal gaps and partial/truncated state;
- machine-readable degradation reasons;
- a budget report explaining evidence/path truncation and dropped items.

The source taskbook fixes the following V1 assembly limits: at most 16 text evidence items, 12,000 Unicode characters total, at most 5,000 characters per text item, and at most 24 traversal edges. Preserve complete paths: do not truncate a path to a prefix and present it as a complete impact chain. Generate temporary citation labels only after final budget trimming so labels are continuous; keep stable evidence identity separate from per-response labels.

The answer layer must be able to state what is supported, what is formally confirmed, what is speculative, which paths were traversed, and where evidence is missing or conflicting. If no evidence supports a claim, say so.

## 8. Indexing, publication and rebuild discipline

Indexing is downstream of authoritative publication:
- A published KB revision or published PC version emits its owning-domain event through the outbox path.
- Indexing consumers write derived index structures only; they never mutate authoritative knowledge content or lifecycle.
- Indexing must be idempotent, retryable and rebuildable.
- Index validity depends on the exact content hash, parser/index version, current-published family status and (for vector rows) embedding model version. A mismatch means stale.
- Draft, rejected, withdrawn or otherwise ineligible content must not participate in formal retrieval. An index hit is not sufficient proof: final authority/version checks must consult the owning domain's authoritative records.
- Current active indexes contain only the family-current published revision. Historical retrieval is explicit and version-pinned; the requested historical revision is read directly and parsed on demand rather than requiring a second archive index.
- If a revision is not in indexed state, its derived index rows must be absent under the source taskbook's index-state invariant.
- PC and KB index tables remain in their owning schemas. Do not reuse or modify the legacy `ai.document*` stack or weaken its guard as a shortcut.

The source review identified an important content-pipeline dependency: without a working KB human confirmation/publication path, there is no legitimate KB published event for the indexing pipeline to consume. Parsing may prepare a draft but must never publish it. The source taskbook also gates automated document-family grouping on a real 50-file filename sample (D-6); synthetic samples do not prove real-world grouping accuracy.

The source taskbook describes an append-only revision model with a controlled one-way draft→published transition, human confirmer and publication timestamp, a same-transaction outbox event, and idempotent repeat confirmation. The human confirmation gate is separate from retrieval authorization: Agent/API-key retrieval of published content is allowed within scope; machine confirmation is not.

## 9. Work-package baseline and recorded status

The source implementation taskbook defines the following work packages. Status below is the status recorded in that source taskbook at the source commit; it is **not a fresh verification of current default-branch code, migrations or CI**.

| Work package | Scope | Source taskbook status / qualification |
|---|---|---|
| WP-0 | KB publication/content-pipeline seam, human confirmation, parser contract and document-family gating | Decision finalized in source taskbook. Runtime completion is not asserted by this central migration. |
| WP-1 | RetrievalPort, query API, deterministic validator, planner and fallback | Decision approved/finalized in source taskbook. Runtime completion is not asserted here. |
| WP-2 | Relationship owner-domain semantics, seeds and controlled multi-hop traversal | Final revised decision recorded; KB-owned relationship types remain draft until KB confirmation authority exists. |
| WP-3 | PC/KB FTS and indexing pipeline | Finalized design; PostgreSQL FTS+CJK is the V1 baseline, not true BM25. |
| WP-4 | Three-channel RRF, five-dimension evidence assembly and budget contracts | Finalized design. |
| WP-5 | RT regression suite, synthetic evaluation harness and D-8 BM25 adjudication package | Source taskbook records deliverables as complete and D-8 as **GATED**. Its recorded synthetic metrics are not a real-corpus quality claim. |
| WP-6 | Vector, true BM25, sensitive-knowledge hooks and reranker deepening | Gated future capabilities; not part of V1 baseline. |

### 9.1 WP-5 evaluation discipline

The source taskbook requires:
- Recall@1/@5, MRR, nDCG@10, exact ID/key hit rate and CJK recall;
- relationship metrics: Edge Recall, Edge Precision, Endpoint Hit Rate and Path Coverage;
- locator effectiveness and authority assertion checks;
- a separate negative-isolation matrix with 100% pass requirement for permissions, draft isolation, historical-version isolation and cross-project endpoint isolation;
- explicit attribution of losses to retrieval-stage misses versus evidence-assembly truncation;
- reproducible Markdown and JSON reports, with unknown metadata recorded as unknown rather than invented;
- a 50-question synthetic dataset for harness verification, not as proof of real-corpus ranking quality;
- D-8 real BM25 decision remains GATED until real files/versions, representative corpus and human-labelled queries are evaluated side by side.

Do not promote synthetic benchmark results into a production SLA or claim true BM25 is approved.

### 9.2 Gated future capabilities

- Vector retrieval may be enabled only after the complete evaluation suite demonstrates an improvement; the existence of an embedding provider does not itself activate vector retrieval.
- True BM25 or a search extension requires D-8 real-corpus evidence.
- Cross-Encoder or deeper reranking requires measured ranking benefit against latency and cost.
- Sensitive-knowledge policy must be deterministic and fail closed before sensitive content is made retrievable.
- Any future channel must preserve the same permission/version/authority filters, five independent dimensions, evidence provenance, traversal semantics, gaps/degradations and budget report.

## 10. Non-goals and invariants

V1 does not:
1. introduce a separate graph database;
2. introduce a separate Elasticsearch/OpenSearch cluster;
3. permit LLM-generated SQL;
4. permit retrieval to mutate PC/KB/S02 formal knowledge;
5. use embedding similarity as an authority decision;
6. admit unconfirmed AI-inferred relationships into the formal graph;
7. permit unbounded cross-tenant or cross-project traversal;
8. treat PageIndex as authoritative content storage;
9. let retrieval results overwrite human-approved requirements, designs or ADRs.

The central invariant is: **domain owners determine knowledge authority; retrieval indexes discover; formal relationship traversal explains paths; evidence assembly preserves provenance; evaluation measures whether retrieval works.**

## 11. Open dependencies and migration cautions

1. Re-verify current source, migration and CI evidence before describing any WP as implemented. This migration is not a code audit.
2. The source taskbook's migration numbers and file paths are historical source details. Re-check current migration directories before any implementation work; never assume an old next migration number remains free.
3. Verify the KB confirmation/publish route and its database guard against current source before relying on it operationally.
4. Verify the exact relationship registry seed set and `owner_domain` values against current migrations. Do not duplicate seed lists in central docs as a second schema authority.
5. The source taskbook's D-6 real-file sample gate and D-8 real-corpus evaluation gate remain explicit; synthetic fixtures do not clear either gate.
6. The source review's statement that a particular extension was absent, or that a particular code path was missing, is a dated source observation, not a timeless fact. Re-audit the current default branch before making a new implementation decision.
7. The old source design contains implementation details and historical references that are not reproduced here in full. The original files remain preserved in `Idevance/ai-pm` and are linked above.

## 12. Source migration disposition

| Source | Material reviewed | Central disposition |
|---|---|---|
| `pc-kb-retrieval-technical-design-baseline-v1.md` V1.1/V1.1a | R-01…R-12, logical architecture, retrieval modes, validator, traversal, ranking, Evidence, indexing, S1…S8, RT-001…RT-015, non-goals, relationship ownership | Core reusable architecture rewritten here. |
| `pc-kb-retrieval-expert-review-code-reality-v1.md` V1.0 | Existing assets, content-pipeline dependency, S02 Requirement correction, endpoint/authority conflicts, FTS/CJK and indexing constraints | Key corrections and dated evidence cautions incorporated. |
| `pc-kb-unified-retrieval-implementation-taskbook-v1.md` V1.0 | WP-0…WP-6, final WP-1/WP-2/WP-3/WP-4 decisions, EvidenceBundle, budgets, RT-001…038, evaluation, gates | Architecture-level decisions and gates summarized; detailed test mappings, code locations, SQL, Rust signatures and implementation procedures remain source-local. |

**Migration status: PARTIAL_MIGRATION.** The source documents remain intact. The next migration pass must separately review detailed implementation/evaluation evidence and verify current source status before any item is promoted to `MIGRATED`.
