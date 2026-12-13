# DEV-TASK-064 — Domain Object ↔ CodeGraph Tag Association Feasibility Audit

- Status: **In Review** — audit executed and delivered; independent/expert review and Owner acceptance pending
- Authorization: **Authorized** — read-only source/documentation audit only; no code, schema, migration, configuration or runtime changes
- Last Updated: `2026-12-13`
- Owner: Idevance Owner
- Task Type: DISCOVERY + ANALYSIS
- Goal: DEV-GOAL-001
- Target repositories:
  - `Idevance/ai-pm` — implementation baseline `master@44bd2be64838032f409708d817d80c7959c0ded3`
  - `Idevance/mcp` — implementation baseline `main@ad43bff7ce5df25a3745b3de85cb8e7ccab7bd50`
  - `Idevance/dev-ai-om` — context baseline `main@2ea44a61357d990f3dee657a1114d8a545274221`
  - `colbymchenry/codegraph` — reference baseline `main@6b9839fe13e62d8ea2836f49dbd043b0ef05b398`
- Execution Links:
  - Audit report: `result/DEV-TASK-064/codegraph-tag-feasibility-audit-2026-12-13.md` (archived at mainline `8a4b911d6a0a9e1478b4c027ed1e1d0613251e9e`, 2026-12-13)
  - Result index: `result/DEV-TASK-064/README.md`
- Result Directory: `result/DEV-TASK-064/` — coordinator-managed; executor must not write here

## 1. Objective

Determine whether the existing CodeGraph capabilities and current Idevance PC/ProjC/Analysis/MCP implementation can support a lightweight semantic association between Domain Objects and code symbols using tags/names, without making ProjC a second code index.

The Owner's current design direction to evaluate (not to silently expand) is:

- ProjC/PC stores the semantic association: Domain Object ↔ code symbol name/tag.
- ProjC does not duplicate CodeGraph's file paths, line numbers, call graph, inheritance graph or code index.
- CodeGraph remains responsible for code parsing, symbol identity/location, structural relationships, search and code impact context.
- Analysis combines domain knowledge and CodeGraph results when assessing change impact.
- LLM-generated associations remain proposals; formal cognition confirmation remains human-governed.

This is a feasibility audit, not an architecture approval or implementation task.

## 2. Scope

### In scope

1. Inspect CodeGraph at the pinned commit:
   - extraction pipeline, node/edge model and symbol identity;
   - name, qualified-name and semantic search capabilities;
   - cross-file reference/call resolution and impact/blast-radius analysis;
   - context/source retrieval APIs and MCP tools;
   - incremental synchronization and stale-index behavior;
   - exact public/exported API and tool names, schemas, tests and limitations.
2. Verify whether the previously suggested concepts/names `searchNodes`, `buildContext`, and `getImpactRadius` actually exist. Do not assume these names are real APIs; identify exact equivalents or state that no equivalent exists.
3. Inspect Idevance at the pinned commits:
   - PC Domain Object and Domain Rule taxonomy/relationship/evidence lifecycle;
   - ProjC repository, repository-module and existing cross-domain relationship model;
   - current code/repository indexing, symbol extraction, CodeGraph integration (if any), MCP tools and Analysis/impact-analysis paths;
   - current ability to store/retrieve a semantic code-name Tag without adding a parallel code graph.
4. Evaluate minimal association semantics:
   - Domain Object ↔ code symbol name/tag;
   - one-to-many and many-to-many association;
   - duplicate or ambiguous symbol names across modules/repositories/languages;
   - whether bare names are sufficient or a qualified name/repository scope is the minimum disambiguator;
   - renamed, deleted, moved, stale and reintroduced symbols;
   - candidate/proposed/confirmed/rejected/stale states and evidence/provenance;
   - how CodeGraph can resolve a tag at query time without ProjC persisting file paths or line numbers.
5. Evaluate an end-to-end impact-analysis example: a Domain Object/Rule changes, Analysis resolves its code tags through CodeGraph, retrieves related code structure and tests, and reports direct evidence separately from LLM inference.
6. Compare the proposed minimal design with current Idevance capabilities and identify reuse, gaps, risks and smallest viable next step.

### Explicit non-goals

- Do not decide to adopt, vendor, fork, install or integrate CodeGraph.
- Do not design or implement a new code graph, indexer, symbol database or synchronization service.
- Do not add PC/ProjC object types, relationship types, tags, tables, APIs or migrations.
- Do not change product or architecture decisions.
- Do not modify source code, tests, docs, workflows, configuration, branches or PRs.
- Do not run destructive operations, production/shared database operations, deployment or release.
- Do not convert recommendations into implementation Tasks.

## 3. Mandatory context

Read and follow:

- `Idevance/dev-ai-om/AGENTS.md`
- `docs/cognition/README.md`
- `docs/cognition/loading-policy.md`
- `docs/cognition/product-cognition.md`
- `docs/cognition/project-cognition.md`
- `docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md`
- `docs/dev/standards/project-control-session-templates.md`
- relevant PC/ProjC implementation baseline and current source/migration/test evidence in `Idevance/ai-pm`
- reference project: https://github.com/colbymchenry/codegraph

Record exact revisions and files actually inspected. The above context baseline is not a substitute for reading the relevant source. Distinguish verified facts, design statements, assumptions, hypotheses and recommendations. If a required source is unavailable, disclose it.

## 4. Verification baseline

| Repository | Ref | Exact baseline |
|---|---|---|
| Idevance/ai-pm | master | `44bd2be64838032f409708d817d80c7959c0ded3` |
| Idevance/mcp | main | `ad43bff7ce5df25a3745b3de85cb8e7ccab7bd50` |
| Idevance/dev-ai-om | main | `2ea44a61357d990f3dee657a1114d8a545274221` |
| colbymchenry/codegraph | main | `6b9839fe13e62d8ea2836f49dbd043b0ef05b398` |

Before inspection, verify each ref still resolves to the pinned SHA. If any has moved, retain the pinned baseline for the audit and optionally report newer HEAD separately; do not silently switch baselines.

This is a static/read-only audit. No build or test execution is required unless it can be performed without changing the checkout, generated files, caches, lockfiles, databases or environment. If a test requires mutation or unavailable services, record it as not run and explain why.

## 5. Acceptance criteria

| ID | Observable criterion | Required evidence |
|---|---|---|
| A1 | CodeGraph's actual data model and extraction/resolution/sync pipeline are described accurately | Exact source paths, symbols and pinned commit |
| A2 | Exact CodeGraph search, context retrieval and impact-analysis interfaces are identified; nonexistent API names are corrected | Exported definitions, MCP schemas/tool registration and tests |
| A3 | Idevance PC/ProjC/Analysis/MCP current capabilities are mapped without relying on stale summaries | Exact source/migration/test paths and pinned SHAs |
| A4 | Minimal Tag/name association feasibility is evaluated, including name collisions and lifecycle/staleness | Concrete examples and evidence-backed trade-offs |
| A5 | End-to-end Domain Object/Rule → Tag → CodeGraph → impact-analysis flow is evaluated | Sequence/data-flow description; static facts separated from LLM inference |
| A6 | Reuse, gaps, risks and smallest viable next step are reported without prescribing premature implementation | Findings matrix and bounded recommendations |
| A7 | Scope compliance is confirmed: no source/config/schema/doc/branch/PR/runtime changes | Worktree/diff or environment evidence; explicit action log |

## 6. Authorization and safety boundaries

### Allowed

- Read public source, repository documentation, migrations, tests, API definitions and GitHub metadata in the repositories listed above.
- Search and inspect the CodeGraph reference repository at the pinned commit.
- Produce a read-only audit report and recommendations in the Harness's normal submission channel.

### Prohibited

- Any source, test, schema, migration, documentation, configuration or workflow write.
- Creating branches, commits, tags, issues or pull requests.
- Installing/running CodeGraph against a project or indexing any repository.
- Connecting to production/shared databases or changing external services.
- Writing artifacts into `Idevance/dev-ai-om/result/DEV-TASK-064/`; return the report to the coordinator for review and archival.
- Any implementation, integration, adoption or formal architecture decision.

### Stop and escalate if

- A required repository/ref is inaccessible or does not match the pinned baseline.
- The audit would require credentials, privileged access, production data or mutation.
- Existing source conflicts materially with the stated design direction or scope.
- A security/privacy issue is discovered that requires action beyond read-only reporting.

## 7. Execution plan

1. Verify pinned repository refs and load mandatory cognition/context documents.
2. Inspect CodeGraph's source, tests and exported interfaces; document what it actually does.
3. Inspect Idevance PC/ProjC/Analysis/MCP source and tests at the pinned baselines.
4. Trace one concrete Domain Object/Rule through the current Idevance representation and identify where code semantics could be attached.
5. Evaluate name-only vs qualified-name/repository-scoped tags, collision handling and stale-tag detection.
6. Trace the proposed query-time flow through CodeGraph and Analysis; distinguish graph facts from LLM semantic interpretation.
7. Produce the audit report, findings matrix, risks, unknowns and smallest next step.
8. Verify no files or repository state were changed; submit the report to the coordinator.

## 8. Required report structure

1. Executive conclusion: feasible / partially feasible / not feasible, with confidence and scope.
2. CodeGraph implementation:
   - architecture and extraction;
   - node/edge model;
   - exact search/context/impact interfaces;
   - sync and freshness;
   - limitations.
3. Idevance current-state inventory:
   - PC Domain Object/Rule;
   - ProjC repository/module/relationships;
   - Analysis;
   - MCP and existing repository/code intelligence;
   - reuse vs gaps.
4. Minimal Tag model evaluation:
   - name vs qualified name;
   - repository/project scoping;
   - collisions and stale/renamed/deleted symbols;
   - evidence and cognition lifecycle.
5. End-to-end impact-analysis flow with a concrete example.
6. Options (reuse only / minimal association addition / defer) and trade-offs; no adoption decision.
7. Risks, unknowns and evidence gaps.
8. Smallest viable next step and questions requiring Owner decision.
9. Exact source baseline, inspected paths/symbols, and scope-compliance statement.

## 9. Status log

- 2026-12-13: Created as **In Progress / Authorized** following Owner instruction `go`; authorization is limited to the read-only audit described above. Harness dispatch and execution have not yet been confirmed.
- 2026-12-13: Read-only audit executed in the Harness session against the pinned baselines (ai-pm `44bd2be6`, mcp `ad43bff7` cloned at HEAD=pinned, dev-ai-om `2ea44a6`, codegraph `6b9839fe`; origin/main had moved to `e821b01` with this task's registration — newer HEAD reported, pinned baselines retained per §4). Audit verdict **PASS**; feasibility verdict **partially feasible / conditional**. All three suggested API names verified real (`searchNodes`, `buildContext`, `getImpactRadius`); node IDs are position-sensitive (`sha256(filePath:kind:name:line)`) so tags must be name-based with query-time resolution; existing `pc/projc` external-endpoint relationships plus code-evidence records can carry a minimal tag model without schema migration; zero existing CodeGraph integration anywhere in Idevance. Scope compliance verified: no repository writes at execution time. Report archived to `result/DEV-TASK-064/` at mainline `8a4b911` by separate Owner instruction (GitHub transfer to expert review). Status → **In Review**; final review/acceptance remains pending and is not claimed.
