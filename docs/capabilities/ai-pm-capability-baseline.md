# AI-PM Capability Baseline — Evidence-Backed Inventory

- Status: **Initial domain tranche audited; full capability inventory remains in progress**
- Observed implementation baseline: [`ai-pm/master` at `c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Discovery report: [DEV-GOAL-001 current-state discovery, 2026-12-06](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/dev/reports/DEV-GOAL-001-current-state-discovery-2026-12-06.md)
- Detailed domain audit: [Cognition and Retrieval Current-State Audit, 2026-12-07](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md)

## Evidence rule

This inventory describes only the stated capability slice. An implemented core domain does not imply complete UX coverage, product-wide scope, production readiness or release acceptance. Each implementation claim must be supported by source and relevant tests; CI is reported only when an exact run exists.

## Capability areas

| Area | Current status | Evidence-backed scope / limitation | Next evidence required |
|---|---|---|---|
| KB — Knowledge Base | `PARTIALLY_IMPLEMENTED` | Document revision human confirmation/publication, transactional event and indexing path implemented; Memory proposal/review APIs exist. Document-to-Memory extraction is not wired. Document and Memory remain project-bound despite Team-shared target. | Complete Memory lifecycle/API/frontend/MCP trace; validate Team-scope target gap and all index/retrieval paths |
| PC — Product Cognition | `IMPLEMENTED` (core project-scoped lifecycle) | Structured product objects, revisions, proposals, approvals, version publication and tests exist. Product profile/vision singleton identities are created per project, not shared product-wide. | Map all product object types and approved product requirements to UI/API; resolve product-wide scope decision |
| ProjC — Project Cognition | `IMPLEMENTED` (core project-scoped lifecycle) | Repository/tech_stack/repository_module analysis, evidence, proposal, human approval and formal publication chain exist. Relationship authoring production entry is not wired; cognition_revision immutability guard is asymmetric. | Verify/fix recorded integrity gaps in a separately authorized implementation task; map discovery UX |
| Unified Retrieval | `PARTIALLY_IMPLEMENTED` | Single query endpoint, deterministic/LLM planning, validation, PC entity channel, controlled traversal, fusion and evidence assembly exist. KB retrieval is unavailable in the tested V1 path; vector/embedding remains gated. | Complete channel-by-channel API/service/migration/test trace and assess gated BM25/vector/Reranker work |
| Requirements | `IMPLEMENTED` core domain | Unified lifecycle service, human confirmation, hash + CAS concurrency, project authorization, Finding/source traceability and requirement-level acceptance criteria. Real Requirements workspace is connected. | Close frontend gaps: some view-model fields remain placeholders and withdrawn/archived are not first-class UI states; verify Git/Markdown projection/reconciliation end to end |
| Design / ADR / Baseline | `IMPLEMENTED` core domain and Readiness Gate | Migration 0010, unified design service, ADR service, review findings, human approvals, immutable revisions, five-condition gate and frozen implementation baseline; SC-01–SC-08 integration tests. | Complete route-by-route Design UI/E2E coverage audit; distinguish approved design from frozen baseline and task handoff |
| Tasks / Task Plan / Work Items | `IMPLEMENTED` core services / `PARTIALLY_IMPLEMENTED` integrated UX | Task Plan revision/approval, AI decomposition, idempotent materialization into existing Tasks, dependency DAG, human-only ready transition, task read models and Work Item registry/activity are implemented. | Trace Task Plan UI, project-level dependency graph and A–F readiness UI; validate all planning-to-execution handoff paths |
| AI Collaboration | `PARTIALLY_IMPLEMENTED` (core conversation/context/card paths implemented) | Principal-owned conversations, chat/interview routing, context anchors/items, server-side context injection, eight-type envelope protocol and interaction writeback are implemented. | Conversation reply producer is feature-flagged off by default; LLM free text is not generically converted into cards; complete Sources/Results/Actions/History workspace and permissions audit remains |
| Run / Execution / Delivery | `PARTIALLY_IMPLEMENTED` (Platform control plane implemented) | Claim/lease/generation fencing, Run events, SEM submission port, delivery validation and manifest persistence exist. Local process executor is retired; external execution is handed to SEM. | Verify SEM submit/claim race fix against exact PR/CI, HIR terminate/continue, process-exit/orphan evidence, external Runner behavior and delivery/review/acceptance UX |
| Artifact integration | `PARTIALLY_IMPLEMENTED` | Artifact Service architecture and AI-PM integration work exist. | Verify current external default branch, exact integration commit, end-to-end object/version/file flows and CI |
| SEM integration | `PARTIALLY_IMPLEMENTED` | Submit/poll/release integration and Runner identity foundations are documented. | Verify SEM and Runner default branches, lifecycle, authority and end-to-end execution |
| MCP integration | `PARTIALLY_IMPLEMENTED` (AI-PM embedded MCP implemented; SMARK-MCP gateway in Draft shell) | AI-PM `/mcp` has stateless Streamable HTTP, 26 tools, human JWT + Client Registry `cpk_` identity channels, per-tool permission gate and project membership/executor checks. SMARK-MCP architecture is frozen; PR #10 bootstraps only a health/readiness shell. | Refresh SMARK-MCP's pinned AI-PM tool inventory from current master; complete Phase 2 F-2/F-3 negative tests and F-4/F-5/F-6 acceptance; resolve upstream API gaps before Phase 3; preserve Runner/ACP coexistence |
| UI scenarios / release readiness | `PARTIALLY_IMPLEMENTED` | S01–S05 scenarios and UI designs exist; release mock-data guard is present. | Map approved requirements and UX flows to frontend routes/components/tests; inspect live full-dev flows |

## Audited domain evidence

The second completed audit tranche covers Requirements, Findings/Acceptance Criteria, Design/ADR/Implementation Baseline, Task Plan/AI decomposition, Task read models and Work Item registry. See the [Requirements, Design, ADR and Planning Current-State Audit](audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md) for source, migration, test and frontend evidence.

The first completed audit tranche covers KB, PC, ProjC and unified retrieval. See the [detailed audit](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md) for exact source files, migrations, test paths, limitations and CI observation.

Important findings:
- KB document publication is a real human-gated state transition, not merely a schema status value. Publication and outbox event are transactional; the indexer checks current published revision before indexing.
- KB document publication does not automatically create a KB Memory. The current handler indexes and notifies only.
- PC is Product Cognition; ProjC is Project Cognition. Their object dictionaries and authority domains are separate.
- PC and ProjC current cognition objects are project-scoped. Do not describe them as product-wide/shared catalogs.
- ProjC has a formal proposal/publication chain, but relationship authoring is not fully wired into a production authoring path; `cognition_revision` immutability remains asymmetric.
- Retrieval has a working single endpoint and controlled PC/traversal path, but KB retrieval is unavailable in the tested V1 path and vector/embedding is gated.
- GitHub Actions returned no workflow runs for source commit `c966f7ca421691e0676ccd965f38b81b46a35fa5`; no CI pass is claimed.

## Important global limitations

- The 2026-12-06 discovery report is preliminary and does not certify release readiness.
- Product/architecture designs and current code may differ; preserve both and record gaps.
- Open PRs are proposals until merged; branch-only behavior must not enter current implementation status.
- External SEM/Runner/Artifact/LMMS/MCP repository state must be rechecked at each repository's own default branch and exact commit.
- No claim in this inventory is a security certification, production-readiness certification or final acceptance.

## Update rule

For each capability, add:
- Current status and observation date.
- Exact source commit.
- Relevant source paths and migrations.
- Relevant automated test paths and observed results.
- CI run links and conclusions (or explicitly state no run was observed).
- End-to-end coverage / missing flows.
- Open PR dependencies and known defects.
- Reviewer and acceptance evidence.

Do not upgrade status based on design completion, schema presence or an unmerged PR alone.


Important corrections from the second tranche:
- Requirements is no longer a Placeholder: a real workspace is connected to REST; the old S02 placeholder observation is stale.
- Requirement approval now uses a unified service, human/trusted-context gates, content-hash verification and CAS; old DEF-01/02/03 findings must not be repeated as current defects without fresh reproduction.
- Design/ADR/Implementation Baseline is implemented as a distinct governed domain. Design approval, ADR acceptance and baseline freeze are separate actions.
- Task Plan is an aggregate over existing Task records, not a second task system. AI decomposition produces draft revisions; human approval and human Task-ready transition remain hard gates.
- Work Item is a registry/activity aggregation layer, not the authoritative Task/Run/Delivery record.


Third-tranche corrections:
- Project conversation storage is implemented, but assistant reply generation is controlled by `AI_PM_CONVERSATION_REPLY` (default off); no provider means explicit skip, not fabricated output.
- Context anchors and object context items are separate: one locates the project/repository thread, the other pins domain-object references and lifecycle/version state.
- Response Envelopes are a presentation contract with scenario-driven production; interaction feedback being recorded does not itself mutate the referenced business object.
- AI-PM owns Run control-plane records and fencing, while actual process execution evidence belongs to SEM/Runner. The old local process executor is explicitly retired.
- A queued Run accepted by SEM is not the same as a completed/accepted delivery. Submission, review and human acceptance remain separate stages.


Fourth-tranche corrections:
- AI-PM embedded `/mcp` remains an implemented control surface; it is not the same repository/product as SMARK-MCP.
- Human LMMS JWT and Runner Client Registry `cpk_` credentials are separate authorization channels. PM permission-code middleware is enforced for cpk credentials; human JWTs rely on identity activation plus tool-level membership/executor authorization.
- SMARK-MCP main contains frozen architecture documents. Its Draft PR #10 has a minimal Rust gateway shell and exact-head CI success, but no MCP protocol endpoint, authentication edge, upstream adapter or business tools. It is not yet a usable gateway.
- SMARK-MCP's migration inventory pins an older AI-PM SHA `43c83d07`; refresh it against `c966f7c` before Phase 3 planning.
