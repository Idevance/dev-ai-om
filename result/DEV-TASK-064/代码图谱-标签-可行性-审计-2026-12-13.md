# DEV-TASK-064 — Domain Object ↔ CodeGraph Tag Association Feasibility Audit

- Status: **Audit Delivered — PASS** (audit completed; feasibility verdict = **partially feasible, conditional**; no adoption decision made)
- Date: 2026-12-13
- Task: `result/开发/任务/DEV-TASK-064-domain-object-codegraph-tag-audit.md` (read from `origin/main@e821b01`; context baseline `main@2ea44a6` per task §4)
- Report location: `result/DEV-TASK-064/` (this archival copy, committed 2026-12-13 by Owner instruction for GitHub transfer to independent expert review); the Harness submission channel message remains the original delivery record. The audit execution itself followed the task's read-only boundaries (no `result/` or repository documentation writes at execution time; this archival commit is the separately authorized coordinator step).
- Executor: ZCode Harness session (read-only audit per Owner authorization)

---

## 1. Executive Summary

**Verdict: PARTIALLY FEASIBLE — feasible as a design direction; NOT available as an existing capability.** Confidence: **high** for all source-verified facts below; **medium** for integration-architecture recommendations (no integration design is authorized by this task).

1. **CodeGraph (colbymchenry/codegraph @ `6b9839fe`) genuinely provides the needed code-side primitives.** All three previously suggested API names are real, exported, and test-covered: `searchNodes` (`src/index.ts:2774`), `buildContext` (`src/index.ts:3441`), `getImpactRadius` (`src/index.ts:3269` → `src/graph/traversal.ts:635`). Its MCP layer exposes 8 read-only tools (`codegraph_search/callers/callees/impact/node/explore/status/files`, all `readOnlyHint: true`, `src/mcp/tools.ts:1830–2060`) that accept **symbol names — not node IDs —** and resolve them at query time. This exactly matches the Owner's direction "CodeGraph locates code dynamically; ProjC stores only names."
2. **Name-based association is workable but bare names are NOT sufficient as the stored key.** CodeGraph's own source documents the failure mode (`src/graph/symbol-lookup.ts:8–19`: bare names merged callers of unrelated same-named symbols; qualified names under-reported until fixed). Resolution returns an `ambiguous` flag when a name maps to >1 `(filePath, qualifiedName)` definition group. Minimum stored key: **repository scope + qualified symbol name** (+ optional file hint recorded at confirmation).
3. **Idevance already has the semantic-side containers for a Tag — no new schema object type is required for a minimal design.** `pc.relationship` / `projc.relationship` support **external endpoints** (`*_ext_domain/type/id/revision_id`, XOR-checked against internal endpoints, `migrations/0001_baseline.sql:3293`, `migrations/0026_projc_formal_chain.sql:64`), and `relationship_revision.properties` is a `jsonb` bag. A code-symbol association can be a typed relationship with one internal endpoint (domain object / business rule) and one external endpoint (`domain='code', type='symbol', id='<qualified name>'`). The cross-domain precedent already exists: ProjC's seeded `implements` relation points `repository_module → pc.feature_module` via ext keys (`0026` seeds, lines 47–62).
4. **ProjC must NOT store CodeGraph node IDs, file paths or line numbers as the association — and doesn't need to.** CodeGraph node IDs are `sha256(filePath:kind:name:line)` (`src/db/queries.ts:4122`): any line shift changes the ID. Name-based query-time resolution is CodeGraph's own primary model. Point-in-time provenance belongs in `pc/projc.evidence`, which **already has code-evidence columns** (`evidence_type='code'` requires `file_path + commit_sha`; optional `symbol`, `code_range`, `start_line`, `end_line`; `verification_status` unverified/verified/refuted/conflicted; `0001_baseline.sql:3182`).
5. **Staleness has no native lifecycle value.** Relationship `lifecycle_status` CHECK = `identity/draft/active/deprecated/superseded` — candidate/confirmed/rejected map cleanly (draft/active/deprecated), but "stale" must be a **derived state** (query-time resolution result recorded as evidence), not a stored enum value.
6. **Zero integration exists today.** ai-pm @ `44bd2be6` contains no CodeGraph dependency, API, schema or MCP surface (only a committed `.codegraph/.gitignore` proving a developer runs the tool locally, plus a CI ignore path). `pm-mcp` exposes 26 `pm_*` tools; none touch PC/ProjC cognition or code intelligence. `Idevance/mcp @ ad43bff` is a **design-only repository** ("No implementation code exists yet", README) whose V1.0 catalog plans 14 `smark_*` tools with **no code-intelligence tool**. ai-pm has no code index, no symbol index, and no static semantic impact engine (`repo_facts.rs` extracts commits/file tree/languages/result only; `scripts/ci/impact_analysis.py` is path-rule CI tiering, not symbol impact).
7. **One non-obvious constraint:** CodeGraph has **no embedding/vector semantic search** (verified negative). "Semantic" means the symbol graph; queries are lexical (FTS5 → LIKE → Levenshtein) plus a prose-word→identifier-segment vocabulary that assumes Latin-script technical nouns (`src/db/schema.sql:181–199`). Tag values must be **code identifiers**, never Chinese display names — directly relevant because Idevance PC `display_name` values are Chinese (e.g. `领域对象`); matching must go through `object_key` / code symbol names.
8. **Smallest viable path (recommendation, not authorization):** ProjC-owned typed relationship (internal endpoint = PC `domain_object`/`business_rule`; external endpoint = code symbol with repository + qualified name) + `properties` for candidate/confirmed metadata + evidence rows for provenance + query-time resolution through CodeGraph MCP tools. Everything else (dedicated tag tables, new PC object types, server-side indexing) is expansion beyond the Owner's stated direction.

**Audit verdict: PASS** — all required investigations completed with pinned-baseline source evidence; no blocker prevented the audit. (This does not approve any design; per task §6 the report returns to the coordinator for review.)

---

## 2. CodeGraph actual implementation (pinned `main@6b9839fe13e62d8ea2836f49dbd043b0ef05b398`, v1.6.7, MIT)

### 2.1 Architecture and extraction

- npm package `@colbymchenry/codegraph` (`package.json`); Node.js/TypeScript host + **Rust native kernel** (`codegraph-kernel/`, tree-sitter grammars compiled in) with a portable TS engine fallback producing identical graphs (`README.md` "How It Works", line 506+; commit history shows active kernel work, e.g. `6b9839f` "name matcher's shared predicates in the native kernel (#3791)").
- Everything stored in a **local per-project SQLite DB**: `.codegraph/codegraph.db` (`README.md:510`; `getDatabasePath` at `src/db/index.ts:1022`). `100% local` is the product claim; there is no server deployment mode in the pinned source (MCP transport is stdio JSON-RPC + a shared local daemon, `src/mcp/transport.ts:71,269`).
- Embeddable library: `CodeGraph.init/open/indexAll/searchNodes/buildContext/getImpactRadius/watch()` (`README.md` "Library Usage", 616–658); requires Node 22.5+ (`node:sqlite`) in the embedding process.
- 42 languages declared (`src/types.ts` `LANGUAGES`, ~L82–125) including rust, java, kotlin, go, python, ts/tsx, vue — covers the Idevance stack (ai-pm = Rust; ai-frontend = Vue/TS).
- 1,066 vitest test files under `__tests__/` (counted via `ls`). Test execution was **not run** (static audit; task §4 allows read-only only).

### 2.2 Node/edge model (`src/db/schema.sql`, full file read; `src/types.ts:28–228`)

- `nodes`: `id` TEXT PK = **`sha256(filePath:kind:name:line)`** (documented at `src/db/queries.ts:4122`; types.ts comment says "hash of file path + qualified name", the implementation adds `:kind:name:line`); `kind` (23 values: file, module, class, struct, interface, trait, protocol, function, method, property, field, variable, constant, enum, enum_member, type_alias, namespace, parameter, import, export, route, component, union — `NODE_KINDS`, types.ts:28–46); `name`; `qualified_name` (e.g. `src/utils.ts::MathHelper.calculateTotal`); `file_path`; `language`; start/end line+column; `resulttring`; `signature`; `visibility`; is_exported/async/static/abstract; decorators/type_parameters/return_type as JSON.
- `edges`: `source`/`target` node IDs; `kind` (13 values: `contains, calls, imports, exports, extends, implements, references, type_of, returns, instantiates, overrides, decorates, navigates` — `EDGE_KINDS`, types.ts:64–78); `line`, `col`, `metadata` JSON, `provenance`; **unique identity** `(source, target, kind, IFNULL(line,-1), IFNULL(col,-1))` (schema.sql:219–220) with `INSERT OR IGNORE` dedup.
- `files`: `path` PK, `content_hash`, `language`, `size`, `modified_at`, `indexed_at`, `node_count`, `generated` (index-time generated-code verdict).
- `unresolved_refs`: extraction inserts `pending` rows for references that need post-index resolution; a completed pass either deletes (resolved) or marks `failed` with `name_tail` so a later sync retries when a changed file introduces a matching symbol (schema.sql:79–101).
- `nodes_fts` (FTS5 over name/qualified_name/resulttring/signature, trigger-synced); `name_segment_vocab` (identifier segments → name, e.g. `OrderStateMachine → order/state/machine`) powering prose-word queries; `object_members` (+FTS) for object-literal members; `synthesis_inputs`; `project_metadata`.
- **Consequence for tags:** node IDs and line numbers are unstable by design. Re-indexing a shifted file **changes node IDs**; `storeExtractionResult` preserves incoming edges by following an old→new identity map (`getCrossFileIncomingEdgesWithTarget`, queries.ts:4118–4127, issue #899). Any Idevance-side association must therefore key on **name + qualifier**, never on node ID or line.

### 2.3 Symbol identity, search and resolution

- **`searchNodes(query, options)` — REAL.** Library: `src/index.ts:2774`; implementation `QueryBuilder.searchNodes`, `src/db/queries.ts:1993`. Parses inline field filters `kind: / lang: / path: / name:`; pipeline = FTS5 prefix match → LIKE substring fallback → tight-Levenshtein fuzzy fallback (only when text ≥3 chars and nothing else matched); composable with `SearchOptions` (kinds, languages, limit, offset). Search may return fuzzy hits — resolution does not (below).
- **Name→definition resolution is a dedicated, shared path** (`src/graph/symbol-lookup.ts`, whole file read):
  - `lookupSymbolNodes(host, symbol)`: **exact-name index first** (`getNodesByName` — complete and uncapped), filter through `matchesSymbol`; FTS candidates must also satisfy the matcher; **no fuzzy fallback in resolution** ("partial or mistyped names must never select the top fuzzy hit", #1473). Returns `{nodes, ambiguous}` where `ambiguous = groupDefinitions(ranked).groups.length > 1` — i.e. >1 `(filePath, qualifiedName)` definition group. The header comment (lines 8–19) documents the exact bare-name failure this exists to prevent: `callers group` silently merged callers of every distinct `group` symbol in any language.
  - `matchesSymbol` qualifier support: bare name; **qualified scope with canonicalized separators** (`::`, `.`, `/`, `\` all canonicalized — `stage_apply::run`, `Session.request`, PHP `App\Models\Billing`); Erlang arity (`start/0`); **path-based scoping for rust/python/go** (module system lives in the path); stage-3 package+scope (`refresh.Discovery.refresh`); Go declared-package clause (`gin.New`). Boundary-safe (no `Format::Price` inside `LegacyFormat::Price`, #2908).
  - `groupDefinitions(nodes, fileFilter?)`: groups by `(filePath, qualifiedName)`; a non-matching `file` hint keeps all definitions and is disclosed via `filteredOut`. Shared by CLI and MCP so they cannot drift.
- Qualified lookup helper `qualifiedSymbolMatches` exists for ranked FTS-first flows; `getNodesByName / ByNamePrefix / ByNameSubstring / ByQualifiedName` are exported query methods (`src/index.ts:2748–2773`).

### 2.4 Cross-file reference/call resolution

- Extraction writes `unresolved_refs` for references not resolvable at parse time; a post-index resolution pass binds calls→definitions, imports→files, inheritance, framework patterns (`README.md` "How It Works" step 3). Failed refs are retained with `name_tail` and retried by later syncs when changed files introduce matching symbols (schema.sql:79–101) — this is the mechanism that closes most cross-file gaps incrementally.
- The codebase is explicitly engineered around same-name collisions across files/monorepos (the `file:` disambiguator parameter on `codegraph_callers/callees/impact` cites "one UserService per app in a monorepo", tools.ts:1884–1886). Test evidence: `__tests__/same-name-disambiguation.test.ts`, `__tests__/cli-definition-grouping.test.ts`, `__tests__/cross-language-resolution.test.ts`, `__tests__/alias-binding-resolution.test.ts`, `__tests__/erlang-arity-resolution.test.ts` (file names verified; contents not exhaustively read).

### 2.5 Context building

- **`buildContext(input, options)` — REAL.** `src/index.ts:3441` (resulttring 3426–3440): FTS search for entry points → graph expansion → code-block extraction → `TaskContext` object or markdown/JSON string. Options include `maxNodes`, `includeCode`, `format`.
- `findRelevantContext(query, {seedNames, ...})` → `Subgraph` (`src/index.ts:3405`): supplements FTS with `name_segment_vocab` word→name matching so word-level natural-language queries can reach camelCase identifiers (e.g. "auto-scroll to bottom" → `pinFeedIfNearBottom`); degrades to no supplement on failure.
- `getContext(nodeId)`, `getCode(nodeId)` (`src/index.ts:3168, 3391`).
- MCP-facing: `codegraph_explore` (primary tool; natural-language question or bag of symbol/file names; returns verbatim source grouped by file + call paths, char-capped by project size) and `codegraph_node` (symbol mode with `includeCode`; **file-read mode replacing Read with line-numbered source + dependent-files note**).

### 2.6 Impact / blast-radius analysis

- **`getImpactRadius(nodeId, maxDepth=3, {maxNodes, maxEdges})` — REAL.** Library `src/index.ts:3269`; implementation `GraphTraverser.getImpactRadius`, `src/graph/traversal.ts:635–677` (read in full). Semantics: BFS over **incoming edges** (dependents — callers/importers/referencers), excluding `contains`; for container nodes (class/interface/struct/union/trait/protocol/module/enum) it also descends into `contains` children so callers of contained methods appear; budget-capped with `truncated` flag; returns `Subgraph {nodes, edges, roots, truncated?}`. Takes a **node ID**, not a name.
- Name-level impact exists at the **MCP layer**: `codegraph_impact {symbol, file?, depth=2, projectPath?}` resolves the name via `lookupSymbolNodes` then runs the traversal; ambiguous names surface every definition group (tools.ts:1934–1958). There is **no single library call "impact by name"** — name→ID resolution is a separate step (`lookupSymbolNodes`).
- Adjacent graph queries: `getCallers/getCallees/getCallSites/findUsages/getCallGraph/getTypeHierarchy/traverse/findPath/getAncestors/getChildren` (`src/index.ts:3182–3305`), `getFileDependencies/getFileDependents/findCircularDependencies/findDeadCode/getNodeMetrics` (3315–3390).
- CI-oriented: CLI **`codegraph affected`** — transitive import-dependency trace from changed files to affected **test files**, with `--cross-tier` following process boundaries (HTTP client→server route, queue job→consumer, **event→handler**) (`README.md:569–600`). Directly reusable for the Scenario/Tests leg of the E2E flow.

### 2.7 MCP tools (exact names, schemas, `src/mcp/tools.ts:1840–2060`; all `annotations = {readOnlyHint: true, destructiveHint: false, idempotentHint: true, openWorldHint: false}`, tools.ts:1830–1835)

| Tool | Key inputs | Returns / semantics |
|---|---|---|
| `codegraph_search` | `query` (required), `kind` (enum), `limit=10`, `projectPath?` | Locations only, no code |
| `codegraph_callers` | `symbol` (required), `file?` (path/suffix disambiguator), `limit=20`, `offset`, `projectPath?` | Functions calling the symbol; ambiguous names → per-definition disclosure |
| `codegraph_callees` | same shape | Functions the symbol calls |
| `codegraph_impact` | `symbol` (required), `file?`, `depth=2`, `projectPath?` | Symbols affected by changing the symbol |
| `codegraph_node` | `symbol?` + `includeCode?`, `line?` / or `file` alone (+`offset/limit/symbolsOnly`) | Symbol mode: location+signature+source+caller/callee trail; **ambiguous name returns EVERY matching definition's body**. File mode: Read-equivalent source + dependents note |
| `codegraph_explore` | `query` (required; NL or bag of names), `maxFiles?`, `projectPath?` | Verbatim source of relevant symbols grouped by file + call paths; primary tool |
| `codegraph_status` | `projectPath?` | Files/nodes/edges counts, last indexed time, added/modified/removed |
| `codegraph_files` | `path?`, `pattern?`, `format=tree/flat/grouped/package`, `includeMetadata`, `maxDepth` | Indexed file tree |

- **Cross-project queries** via optional `projectPath` — but each project root has its **own SQLite DB**; there is **no cross-repository index** (`getDatabasePath`, `src/db/index.ts:1022`; "All tools support cross-project queries via the optional `projectPath` parameter", tools.ts:1846). A tag anchored in repo A cannot be resolved against repo B's index.

### 2.8 Incremental sync and staleness

- Watcher: native OS file events, debounced 2s, source-files only; noise filter compares current **size/mtime** against the indexed record (`src/sync/watcher.ts:388`); per-file `content_hash` in `files`.
- `sync()` (`src/index.ts:1176`, read through 1250): mutex + file lock; **`reopenIfReplaced`** follows a full rebuild that recreated the DB file (#1902); `pendingFullReconcile` widens scoped syncs after replacement; WAL auto-checkpoint deferral for the sync window (#1248); deferred synthesis pass.
- Re-index of a shifted file preserves cross-file edges via the old→new node-identity map (§2.2). `unresolved_refs` failed rows retried on later syncs.
- Staleness surfacing: `isIndexStale()` = stored `extractionVersion` < current `EXTRACTION_VERSION` (`src/index.ts:2325`); `getStats/getIndexHealth/getLastIndexedAt/getIndexRevision` expose freshness; `codegraph_status` reports added/modified/removed counts. **Fail-closed behavior is tested**: `__tests__/mcp-stale-refusal.test.ts` — "a degraded index refuses answers from changed files (#1959)" (watcher EMFILE degradation → MCP refuses to answer for changed files); also `cli-sync-stale-index.test.ts`, `mcp-staleness-banner.test.ts`, `mcp-stale-slice.test.ts`.
- Git awareness: `src/sync/git-hooks.ts`, `src/sync/worktree.ts` exist (purpose files not exhaustively read — see §7 Unknowns).

### 2.9 Named-API verification verdict (task A2)

| Suggested name | Exists? | Actual location / notes |
|---|---|---|
| `searchNodes` | **REAL** | `CodeGraph.searchNodes(query, options)` `src/index.ts:2774`; `QueryBuilder.searchNodes` `src/db/queries.ts:1993` |
| `buildContext` | **REAL** | `CodeGraph.buildContext(input, options)` `src/index.ts:3441` |
| `getImpactRadius` | **REAL** | `CodeGraph.getImpactRadius(nodeId, maxDepth=3, options)` `src/index.ts:3269` → `GraphTraverser.getImpactRadius` `src/graph/traversal.ts:635`. Library form takes a **node ID**; the name-taking form is MCP `codegraph_impact` |
| Vector/embedding "semantic search" | **DOES NOT EXIST** | grep for embedding/vector/cosine matched only incidental strings (HTTP-client regexes, C++ templates, Go struct embedding). Search is lexical + segment vocabulary |

---

## 3. Idevance current-state inventory (ai-pm `master@44bd2be64838032f409708d817d80c7959c0ded3`; mcp `main@ad43bff7ce5df25a3745b3de85cb8e7ccab7bd50`; dev-ai-om context baseline `main@2ea44a6`)

### 3.1 PC — Domain Object / Domain Rule

- `pc.cognition_object` (`0001_baseline.sql:3041`): `object_type` + `object_key` + `display_name` + `lifecycle_status` CHECK(`identity/draft/active/deprecated/superseded`) + `current_revision_id`/`superseded_by_id`.
- Taxonomy seeded at `0001:10260–10271`: 14 PC types — `product_profile, product_vision, business_domain, business_capability, feature_module, feature, actor, scenario, business_process, page, interaction,` **`domain_object`** (L4_semantic, L1), **`business_rule`** (L4_semantic, L2), `product_decision` — plus 4 snapshot-layer types `repository, module`（"热点文件映射的模块对象"）`, tech_stack, delivery_activity` (checkpoint-1 derived).
- Governance scaffold: `pc.cognition_revision/version/version_member/proposal/proposal_member/approval/conflict/write_operation` (0001:3021–3453).
- **Relationships**: `pc.relationship` (`0001:3293`) — typed (`relationship_type_key`), lifecycle-checked, **either internal (`source_object_id`) or external endpoint per side** (`source_ext_domain/type/id/revision_id`), XOR enforced by CHECKs `relationship_check/check1`; `pc.relationship_revision` (`0001:3327`) adds revision_no, endpoint revision pinning, **`properties jsonb`**, `content_hash`; `pc.relationship_type` registry (`0001:3369`) with `source_object_types/target_object_types` arrays, directionality, self-ref/duplicate flags, governance L1/L2.
- Seeded relationship types (`0001:10274–10290`): `supports, covers, contains, realized_by, specified_by (→ requirement.requirement_revision ext), participates_in, uses,` **`governed_by` ({business_process, domain_object} → {business_rule})**`, implements (page→feature), constrains (business_rule → requirement ext), affects, informs`. `0007_relationship_owner_domain_seeds.sql:55` adds owner-domain-split cross-domain relations targeting `requirement.requirement_revision`. **No code-related relationship type exists.**
- **Evidence**: `pc.evidence` (`0001:3182`) — `evidence_type` CHECK(`code/test_result/commit/document_section/meeting/user_statement/system_observation`); locator CHECK **requires `file_path + commit_sha`** for code/test_result/commit; optional `symbol`, `code_range`, `start_line`, `end_line`, `excerpt`; `verification_status` CHECK(`unverified/verified/refuted/conflicted`); `confidence` CHECK(high/medium/low); subject XOR object/relationship revision. Application layer: `crates/pm-application/src/pc/evidence.rs:146` (`symbol` input field).

### 3.2 ProjC — Repository / Repository Module / relationships

- `projc.*` domain created by `0025_projc_domain_bootstrap.sql` + `0026_projc_formal_chain.sql` (18+ tables). Object types seeded (`0025:60–64`): **`repository`** (L1_identity, "含分支/HEAD/规模快照语义"), **`tech_stack`** (L2_structure), **`repository_module`** (L2_structure; "非 PC Product Module").
- Full formal chain: `cognition_revision.analysis_mode` CHECK(`derived/derived_fallback/llm`) (`0025:126`); `proposal.origin_kind` CHECK includes **`ai_agent`** and **`repo_analysis`** (`0025:207`); `proposal_member.change_kind` includes `create_relationship/update_relationship/deprecate_*` (`0025:223`); `write_operation` ledger with `git_committed` state (`0025:180–181`); identity-immutability trigger `projc.enforce_object_lifecycle` present at this baseline (`0025:295+`).
- **`projc.relationship`/`_revision`** (`0026:64,93`): structurally identical to pc.* (external endpoints, properties jsonb). **`projc.relationship_type` adds `owner_domain` with CHECK `= 'project_cognition'`** (`0026:41`).
- Seeded ProjC relationship types (`0026:47–62`): **`implements`** — `repository_module → pc.feature_module`, cross-domain reference via ext keys, description explicitly states "ProjC 不因代码扫描自动创建 PC 对象" (ProjC does not auto-create PC objects from code scans) and the header comment separates "确认权威" (owner_domain) from "目标端对象身份" (target ext keys); **`depends_on`** — repository_module→repository_module in-domain edge.
- `projc.evidence` (`0025:268`): same code-evidence shape as pc.evidence (code type, file_path+commit_sha required, symbol/code_range columns, verification/confidence CHECKs). Application: `crates/pm-application/src/projc/evidence.rs:147`.

### 3.3 Existing relation/evidence mechanisms relevant to a Tag

1. **External-endpoint relationships** (both domains) — schema-native place for "domain object ↔ code symbol" without new tables.
2. **Code evidence rows** — provenance (`file_path+symbol+code_range+commit_sha`) with verification status; already accepted from agents: `crates/pm-application/src/discovery/finding.rs:135–162` `EvidenceInput {evidence_type, file_path|file, symbol, code_range, repository_id, import_id, commit_sha, attempt_no}` → `discovery.discovery_finding_evidence`; MCP `pm_submit_evidence` exposes evidence submission to Harnesses.
3. **`projc.repository`** objects — repository identity to scope tags per repo.
4. **Retrieval `pc_entity` channel** (`crates/pm-application/src/retrieval/channels.rs:25+`): four-level matching (exact key/编号 100 → exact name 60 → ILIKE 20 → type/status/context ordering), authority-filtered (active + draft only; deprecated/superseded excluded); V1 has only this channel real, others deferred ("待 WP-3 索引设施"). Contract vocabulary in `crates/kb-pc-contracts` (`KnowledgeDomain` PC/KB/REQUIREMENT, `AuthorityStatus` five values; ceilings 60 candidates/8000 ms/5 hops per the mcp catalog's upstream citation).
5. **KB document index** (`knowledge_index.rs`, `knowledge_indexer.rs`): Markdown section parsing + scoring + Git fallback read — documents, not code.

### 3.4 Analysis capability

- `ai.analysis_run` (`0001:675`): event-bound LLM run record — `model_name`, `policy_version`, `config_snapshot`, `context_snapshot`, `self_review`, `result`, `failure_code`, attempts. This is the LLM-analysis substrate; **not** a static analyzer.
- `crates/pm-application/src/snapshot_analysis.rs` (header read): LLM **constrained enhancement** over the 4 snapshot objects — object skeletons given by structured derivation (`plan_cognition_objects`), LLM writes only summary/content; **three-zone classification (事实/推断/不确定) enforced**; output always **PROPOSED**; `analysis_mode` derived/derived_fallback/llm with `Ok(None)`/`Err(_)` fallbacks; fixtures-fake-data prohibited into the governance plane.
- `crates/pm-application/src/repo_facts.rs` (header + Limits read): bare clone → commits (≤300), file tree (≤20k), result (≤64KB each/400KB total), repo ≤200MB; **no symbol-level extraction**.
- **CI "impact"** = `scripts/ci/impact_analysis.py` + `impact_verification.py`: path-rule classification → affected-crate closure → CI tier/job routing (verified via verification script resulttring, lines 1–36). **Not** semantic code impact.
- **No static impact-analysis engine, no code index, no symbol index exists in ai-pm.**

### 3.5 MCP

- **`crates/pm-mcp` @ `44bd2be6`** (the only implemented MCP surface): rmcp `#[tool_router]` with **26 `pm_*` tools** (`crates/pm-mcp/src/server.rs:73–580`, `#[tool]` annotations enumerated): `pm_submit_technical_design, pm_get_submission_status, pm_get_task_context, pm_list_tasks, pm_submit_document, pm_propose_document, pm_confirm_document_proposal, pm_veto_document_revision, pm_discovery_get, pm_discovery_get_context, pm_discovery_submit_findings, pm_submit_evidence, pm_discovery_submit_answers, pm_discovery_submit_proposal, pm_discovery_complete, pm_report_interaction, pm_poll_commands, pm_ack_command, pm_report_checkpoint, pm_discover_runs, pm_reacquire_lease, pm_report_consumption, pm_claim_task, pm_get_run_context, pm_report_progress, pm_submit_result`. **No PC/ProjC cognition tools; no code-intelligence tools.** (lib.rs header doc still says "three pinned tools" — stale doc comment, worth a note but out of scope to fix.)
- Protected-decision channel gate (CPK vs interactive human) present at this baseline (merged via PR #55; consistent with dev-ai-om cognition result noting branch-level evidence now merged).
- **`Idevance/mcp @ ad43bff`** (SMARK-MCP gateway): **design-only repository** — README states "No implementation code exists yet"; contents are architecture freeze result, threat model, capability catalog. V1.0 catalog (`result/api/smark-mcp-agent-capability-catalog-v1.md`) proposes 14 tools (`smark_list_projects/任务/get_task/claim_task/get_run_context/report_progress/submit_result/get_submission_status/get_task_context/get_project_context/search_knowledge/read_document/propose_knowledge_change/discovery_*×5`) with `[GAP G-1/G-3/G-4]` markers requiring upstream ai-pm API work. `smark_search_knowledge` proxies `POST /v1/retrieval/query` with **no scope parameter** (server-side planner only); `smark_propose_knowledge_change` is propose-only; §6 "deliberately absent": confirm/veto/publish, direct writes, cross-project search, SEM control. **No code-intelligence tool is planned in V1.0.**

### 3.6 Reuse vs gaps (summary matrix)

| Needed for Tag design | Status | Evidence |
|---|---|---|
| Domain Object / Business Rule objects | **EXISTS** | pc object types + lifecycle, 0001 |
| Typed relation with external (non-cognition) endpoint | **EXISTS** (schema) | pc/projc.relationship ext columns + XOR CHECKs |
| Cross-domain relation precedent with owner-domain split | **EXISTS** | projc `implements` → `pc.feature_module`; 0007 seeds |
| Candidate/confirmed/rejected lifecycle | **EXISTS** | identity/draft/active/deprecated/superseded + proposal/approval chain |
| "Stale" lifecycle value | **MISSING** (must be derived) | lifecycle CHECK enum, 0001:3058 / 0026 |
| Code-symbol provenance w/ verification | **EXISTS** | pc/projc.evidence code type + discovery findings |
| Per-repository scoping | **EXISTS** | projc.repository objects; project_id scoping everywhere |
| Name-based retrieval channel | **PARTIAL** | pc_entity channel (PC objects only; no code-symbol channel) |
| LLM proposal path with human confirm gate | **EXISTS** | proposal origin ai_agent; team-wide formal gate; MCP channel gate |
| Code index / symbol extraction | **MISSING in product** | repo_facts has no symbols; `.codegraph/` is local-only dev tooling |
| CodeGraph integration (any form) | **MISSING** | zero references in crates/; MCP has no code tools |
| Stale-tag detection job | **MISSING** | nothing re-validates associations; repo_facts commit stream is coarse only |

---

## 4. Minimal Tag model evaluation (task §C)

### 4.1 Is a bare symbol name sufficient as the stored association?

**No — insufficient as a stored key; acceptable as a search seed.** Evidence: CodeGraph's own resolution layer exists precisely because bare names over-report (`symbol-lookup.ts:8–19` — `callers group` merged unrelated symbols); `lookupSymbolNodes` returns `ambiguous: true` when a name spans >1 `(filePath, qualifiedName)` group; `codegraph_callers/callees/impact` expose a `file` disambiguator "when several same-named symbols exist (e.g. one UserService per app in a monorepo)" (tools.ts:1884). A bare name stored in ProjC will, over time, match a growing set of unrelated definitions. Minimum stored association: **name + qualifier**.

### 4.2 Qualified name and/or repository scope?

**Repository scope is mandatory for Idevance; qualified name is the minimal in-repo disambiguator.**

- CodeGraph has **no cross-repository index** — one SQLite DB per project root, selected by `projectPath` (§2.7). Idevance spans at least ai-pm, ai-frontend, mcp, sem, runners; a tag without repository identity cannot even select the right index.
- Within a repo, the qualified name resolves through `matchesSymbol` with canonical separators; Rust/Python/Go accept path-based qualification (`event_repo::attach_event_to_locations`), Java/Kotlin/C# class scopes, Go package+scope. Same-name collisions inside ai-pm are realistic (`run`, `execute`, `handle`, `new` abound; the resolver's own result cite `stage_apply::run` and gin's `refresh`).
- Recommended minimum stored triple: **`(repository_ref, qualified_symbol_name)`**; optional recorded-at-confirmation extras (definition `kind`, `filePath` group, `signature` digest) used only for re-validation comparisons, NOT as the association key — keeping the "no file paths/line numbers as association" direction intact (they live in evidence rows, which are point-in-time provenance, already the schema's design).

### 4.3 Rename / delete / move / stale detection

- **Rename/delete**: query-time resolution returns **zero nodes** (exact-name index is authoritative; resolution deliberately has no fuzzy fallback, #1473 — no misleading rebind). The tag then fails loudly → flag for re-confirmation. Detection is therefore **pull-based at query time**, plus a periodic revalidation sweep (not existing today — gap).
- **Move (file changed, name kept)**: resolution succeeds but the definition group `(filePath, qualifiedName)` differs from the group recorded at confirmation → comparison at query time detects the drift without storing the path as the association (the *confirmation-time* snapshot lives in evidence; current group comes from CodeGraph). Cost: one `codegraph_node`/`searchNodes` call per tag per check.
- **Dangerous case — destructive rebind**: the old symbol is deleted and an **unrelated new symbol takes the same name** before revalidation. Resolution silently succeeds. Mitigations available in current capabilities: qualified name (narrower), kind + signature comparison against the evidence snapshot, repository scope; **residual risk cannot be eliminated name-only** — flag as inherent to the design direction, to be stated in any future design doc.
- **CodeGraph-side freshness**: watcher-based incremental sync + `codegraph_status` freshness + tested fail-closed refusal for changed files on degraded watcher (`mcp-stale-refusal.test.ts`, #1959). Impact answers are only as fresh as the index; any report must carry `lastIndexedAt` + project commit.

### 4.4 Query-time dynamic resolution

**Yes — this is CodeGraph's native mode.** Every relevant MCP tool takes names (`symbol`/`query`), never IDs; the library's name→ID step (`lookupSymbolNodes`) is deterministic and fuzzy-free. ProjC storing `(repository, qualified_name)` and resolving at query time requires no CodeGraph-side persistence at all — satisfying the Owner's "ProjC 不保存文件路径、行号和代码调用关系" direction. The library-level `getImpactRadius` needs a node ID only as an internal step; the MCP `codegraph_impact` hides it.

### 4.5 Candidate / confirmed / stale lifecycle

- **candidate** → relationship `lifecycle_status='draft'` inside a `projc.proposal` (`origin_kind='ai_agent'` or `repo_analysis`), or a discovery finding with evidence.
- **confirmed** → human-approved proposal applied; relationship `lifecycle_status='active'`; one-human confirmation per the Team-wide baseline; machine channels are blocked from confirm by the MCP channel gate (SECURITY-05, now merged).
- **rejected** → `deprecated` (+ `superseded_by_id` chain for retargeting after renames).
- **stale** → **no native enum value** (CHECK constraint §3.1). Treat as a **derived/verification state**: re-validation outcomes recorded as `pc/projc.evidence` rows (`verification_status`: verified/refuted/conflicted) against the relationship revision; the relationship stays `active` with a `refuted`-evidence flag until a human re-confirms or deprecates. This is a convention, not a schema change; it must be written down in any future design.
- LLM tag proposals **never self-promote**: proposal→approval chain plus the channel gate enforce the Owner's "LLM 可以提出 Tag，但不能自动将其提升为权威认知".

### 4.6 New PC/ProjC structures needed?

**A minimal design needs no new table and no new object type.** Required additions are: (1) one seeded relationship-type row (registry data; e.g. ProjC-owned `anchors_code` / `implemented_by_symbol`, internal endpoint `{domain_object, business_rule}` ↔ external endpoint `code.symbol`), and (2) application-level conventions (endpoint spelling, `properties` keys for status metadata, re-validation evidence). Both are **changes** (data + code) and are explicitly out of scope now; the audit only establishes that the existing model carries the design without schema migration. Alternative (dedicated tag table / new PC object type) is more query-friendly but expands the model and drifts toward "a second code index" if it accumulates per-file metadata — the direction the Owner explicitly excluded.

---

## 5. End-to-end impact analysis — concrete example (Event / "Event 可以影响多个 Location")

Objects (illustrative, not created): PC `domain_object` `event`; PC `business_rule` `event-affects-multiple-locations`; existing seeded relation `event --governed_by--> event-affects-multiple-locations` (seed allows `{domain_object} → {business_rule}`, `0001:10287`).

**Stage 0 — Tag proposal (LLM, candidate).** Discovery/Analysis LLM proposes associations, e.g. `event ↔ Event`, `event ↔ EventLocation`, rule ↔ `validate_event_locations` (illustrative Rust symbols). Each proposal carries evidence rows `{file_path, symbol, code_range, commit_sha}` — a shape agents already submit today via discovery findings / `pm_submit_evidence`. Status: **candidate (proposal draft)**; NOT authoritative.

**Stage 1 — Human confirmation.** An active human Team Member reviews; proposal applied; ProjC-owned relationship `domain_object(event) --anchors_code--> ext(code.symbol='…::EventLocation')` becomes `active`. Machine channels cannot perform this step (MCP channel gate). Self-confirmation by the author is allowed under the Team-wide baseline.

**Stage 2 — Change occurs.** A task touches Location handling in ai-pm (Rust). Analysis resolves the domain anchor:

1. Reverse lookup in ProjC: which active relationships have ext endpoints matching the touched symbol name (tail/qualified match)? → hits `event`, `event-affects-multiple-locations`. *(Cognition fact, authority-filtered: active only.)*
2. Forward resolution through CodeGraph (per tagged symbol, in the right `projectPath`): `codegraph_impact {symbol: 'validate_event_locations', file: '…/event_location.rs', depth: 2}` → affected callers (static graph fact, index revision reported); `codegraph_callers` / `codegraph_callees` for the trail; `codegraph_node {symbol, includeCode: true}` to re-verify the current definition group `(filePath, qualifiedName, signature)` against the confirmation-time evidence snapshot → **staleness check**; `codegraph_search 'Location' kind:class` for sibling anchors.
3. Tests leg: `codegraph affected <changed files> --filter` (or `--cross-tier` for event→handler boundaries) → affected test files (static import-closure fact). LLM inference (marked as inference): which PC scenarios those test files plausibly cover.
4. Assembly: `ai.analysis_run` with `context_snapshot` = {cognition facts (Event, Rule, active tag relations, evidence), code facts (callers, impacted nodes, test files, `lastIndexedAt`, project commit_sha), LLM narrative (semantic impact, confidence, three-zone classification per snapshot_analysis discipline), unknowns (unresolved/ambiguous/stale tags)}.
5. Report delivered **PROPOSED**; human review decides actions. Static facts / LLM inference / human-confirmed content are structurally separable because the underlying records already are (evidence verification_status; relationship lifecycle; analysis_run result vs self_review).

**Feasibility of this flow at the pinned baselines:** every individual step exists somewhere — the ProjC relation + evidence + proposal chain (ai-pm), the name-based resolution/impact/test tools (CodeGraph), the LLM-run + three-zone + PROPOSED discipline (snapshot_analysis/analysis_run). **What does not exist is the connective tissue**: the seeded relation type, the resolution glue, the re-validation loop, and any deployment of CodeGraph. The flow is therefore a design-compatible composition, not an available capability.

---

## 6. Options and trade-offs (no adoption decision made)

| Option | Description | Pros | Cons / risks |
|---|---|---|---|
| **A. Reuse only (no CodeGraph)** | Store name-based associations; resolve via grep/CTAG-like tooling or not at all | Zero new dependencies | No reliable resolution, ambiguity, impact or tests leg; association quickly rots |
| **B. Minimal association + CodeGraph as agent-side tool (smallest viable)** | ProjC-owned relation (internal PC endpoint ↔ ext code-symbol endpoint) + evidence; CodeGraph run locally/per-Runner by the analyzing agent via its MCP tools | No ProjC second index; no schema migration; query-time freshness; ambiguity handled by CodeGraph's own resolver; MIT license | Requires adopting/operating CodeGraph (Owner decision, out of scope); per-machine index (no server truth); name-rebind residual risk; non-Latin identifier constraint |
| **C. Dedicated tag store + server-side index** | New tables/object types, backend-side CodeGraph-like service | Strongest queries/consistency | New schema + service; drifts toward the excluded "second code graph"; largest cost; explicitly beyond stated direction |

Recommendation captured for the Owner: **B is the smallest viable path consistent with the stated design direction**; C only if server-side freshness/consistency becomes a hard requirement. Nothing here authorizes any of them.

---

## 7. Risks, unknowns and evidence gaps

**Risks**
- R1 Same-name rebind after rename-then-reintroduce (§4.3) — inherent to name-based keys; mitigate with qualified name + kind/signature comparison; cannot be fully eliminated.
- R2 Index freshness asymmetry — CodeGraph is local and watcher-driven; reports must bind results to `lastIndexedAt` + commit; CI/server contexts have no index unless someone runs one (deployment question unresolved).
- R3 Non-Latin identifiers — `name_segment_vocab` assumes Latin-script technical nouns (schema.sql:181–199); PC display names are Chinese; matching must use `object_key`/code identifiers only.
- R4 Local `.codegraph/` artifacts in developer clones (ai-pm already carries one committed `.gitignore`) must never be adopted as runtime state.
- R5 Stale MCP doc comment in `pm-mcp/src/lib.rs` ("three pinned tools" vs 26 actual) — cosmetic, flagged only.
- R6 CodeGraph is a fast-moving external project (kernel PRs #37xx at the pinned commit); pinning strategy required before any future adoption.

**UNKNOWN / not verified (explicit)**
- U1 `projc/pc.relationship` ext-endpoint validation is enforced at DB level (CHECKs read); whether the application layer additionally validates ext endpoints against `relationship_type.source/target_object_types` arrays was **not traced** (relevant if option B is later chosen).
- U2 CodeGraph `src/sync/git-hooks.ts` and `worktree.ts` semantics not read (git-awareness details).
- U3 CodeGraph performance/limits on an ai-pm-sized Rust repo — **not measured** (indexing prohibited by task §6).
- U4 CodeGraph Windows daemon/long-run behavior — unverified in this audit (static reading of transport only).
- U5 CodeGraph test suite not executed (static audit); 1,066 test files counted, selective files cited by name.
- U6 `Idevance/mcp` implementation status beyond the pinned commit (repo may have moved; pinned baseline used per task §4).
- U7 Whether ai-pm retrieval exposes a public code-symbol query path beyond `pc_entity` — none found (negative evidence only).

---

## 8. Smallest viable next step and Owner decisions required

**Smallest next step (if the Owner wishes to proceed — none of this is authorized by DEV-TASK-064):** a bounded design task that specifies the ProjC-owned `anchors_code`-style relationship type (endpoint spelling, `properties` conventions, stale-as-evidence convention) and the query-time resolution contract against CodeGraph MCP tools — **design only**, no implementation, preceded by an explicit adoption decision for CodeGraph itself.

**Decisions only the Owner can make:**
1. Adopt or not adopt CodeGraph (capability audited here; adoption/operation is an architecture decision).
2. Domain placement of the association: ProjC-owned relation pointing at PC objects (matches the `implements` precedent) vs PC-owned pointing at code — the task's design direction says "ProjC/PC" ambiguously.
3. Confirm the minimum key policy: repository + qualified symbol name required for **confirmed** tags; bare names only as candidates.
4. Accept the stale-as-derived-state convention (evidence-based) or require a lifecycle extension (schema change — larger).
5. Where CodeGraph runs in any future flow (agent-local per Runner vs a managed index service) and the freshness/commit-binding contract for impact reports.
6. Whether MCP (pm-mcp or smark-mcp V1.x) should ever expose code-intelligence (currently planned in neither surface).

---

## 9. Baselines, inspected sources, and scope-compliance statement

**Pinned baselines verified before inspection (task §4):**
| Repository | Ref | SHA | Verified |
|---|---|---|---|
| Idevance/ai-pm | master | `44bd2be64838032f409708d817d80c7959c0ded3` | resolves in local clone (HEAD `0cb0d6d7…`, newer, untouched; pinned blobs read via `git show`/`git grep` — never checked out) |
| Idevance/mcp | main | `ad43bff7ce5df25a3745b3de85cb8e7ccab7bd50` | fresh read-only clone; HEAD == pinned |
| Idevance/dev-ai-om | main | `2ea44a61357d990f3dee657a1114d8a545274221` | local HEAD == pinned; task doc read from `origin/main@e821b01` (newer, reported per task §4) |
| colbymchenry/codegraph | main | `6b9839fe13e62d8ea2836f49dbd043b0ef05b398` | pre-existing local clone in `C:\projects\tmp-audit-codegraph\codegraph` verified at pinned SHA, clean status; reused |

**Inspected (key paths):** CodeGraph — `src/db/schema.sql` (full), `src/types.ts` (kinds/edges/languages/Node), `src/index.ts` (method census + searchNodes/getImpactRadius/buildContext/findRelevantContext/sync/isIndexStale), `src/db/queries.ts` (searchNodes impl, node-id comment), `src/graph/traversal.ts` (getImpactRadius impl), `src/graph/symbol-lookup.ts` (full), `src/mcp/tools.ts` (tool registrations + annotations), `src/db/index.ts` (getDatabasePath), `src/sync/watcher.ts`, `src/mcp/transport.ts` (grep), README (How It Works / CLI / Library Usage / MCP), `__tests__/` census + named files (same-name-disambiguation, cli-definition-grouping, mcp-stale-refusal, cli-sync-stale-index, mcp-staleness-banner, cross-language-resolution, alias-binding-resolution). ai-pm — migrations 0001/0007/0025/0026 (definitions + seeds), `crates/pm-mcp/src/{lib,server}.rs`, `crates/pm-application/src/{repo_facts,snapshot_analysis,knowledge_index}.rs`, `retrieval/channels.rs`, `discovery/finding.rs`, `pc/evidence.rs`, `projc/evidence.rs`, `scripts/ci/impact_{analysis,verification}.py`, `.codegraph/.gitignore`. mcp — `README.md`, `result/api/smark-mcp-agent-capability-catalog-v1.md`. dev-ai-om — `AGENTS.md`, `result/认知/{README,loading-policy,product-cognition,project-cognition,EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP}.md`, DEV-TASK-064 doc.

**Scope compliance (A7):**
- No source, test, schema, migration, config, or documentation file in any repository was created, modified, or deleted. dev-ai-om working tree contains only the three pre-existing untracked items present at session start (`.workbuddy/`, two unrelated `result/报告/*.md`); verified via `git status` after work.
- No branch, commit, tag, issue, or PR created anywhere. No checkout switched (ai-pm inspected via `git show <sha>:path` / `git grep <sha>` against the pinned blob).
- CodeGraph was **not installed, run, or used to index anything**; its clone was only read (clone reuse of a pre-existing local checkout).
- No database connections; no production/shared systems touched. No test execution anywhere.
- `result/DEV-TASK-064/` not written (prohibited); this report lives outside all repositories and is returned to the coordinator.
- Task status not modified by the executor; final acceptance not claimed.

**Cognition loading disclosure:** KB/PC/ProjC domain definitions, loading policy and execution-boundary result were read from the dev-ai-om baseline before analysis (paths above). No external Agent dispatches occurred; all work was executed serially in this session (per standing project discipline).
