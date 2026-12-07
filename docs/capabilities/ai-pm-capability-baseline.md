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
| Requirements | `IMPLEMENTED` core domain / end-to-end status pending | Requirement and revision lifecycle, human confirmation/rejection and acceptance-criteria model are present in baseline. | Map S02 flows, source provenance, approvals, projections and frontend |
| Design / ADR | `PARTIALLY_IMPLEMENTED` | Design Revisions, requirement/design associations and separate ADR governance are in the documented implementation baseline. | Verify routes, approval gates, relationship constraints and UX |
| Tasks / Work Items / Planning | `IMPLEMENTED` core domain / `PARTIALLY_IMPLEMENTED` workflow | Task, dependencies, plans, Work Item registry/relations/activity and readiness concepts exist. | Validate planning, dependency semantics, human readiness gate and acceptance |
| AI Collaboration | `PARTIALLY_IMPLEMENTED` | Conversation/context anchoring and response/proposal mechanisms exist; four-zone workspace has a defined design contract. | Validate Sources/Results/Actions/History, context fidelity, object attachment and actual execution boundaries |
| Run / Execution / Delivery | `PARTIALLY_IMPLEMENTED` | Run, lease/fencing, result submission and review/acceptance read models exist. | Validate interruption/recovery, human intervention, process exit reporting and real Runner execution |
| Artifact integration | `PARTIALLY_IMPLEMENTED` | Artifact Service architecture and AI-PM integration work exist. | Verify current external default branch, exact integration commit, end-to-end object/version/file flows and CI |
| SEM integration | `PARTIALLY_IMPLEMENTED` | Submit/poll/release integration and Runner identity foundations are documented. | Verify SEM and Runner default branches, lifecycle, authority and end-to-end execution |
| MCP integration | `PARTIALLY_IMPLEMENTED` | MCP authentication, Client Registry credentials and tool authorization mechanisms exist. | Verify all registered tool permissions and resolve current security review findings; inspect `smark-mcp` separately |
| UI scenarios / release readiness | `PARTIALLY_IMPLEMENTED` | S01–S05 scenarios and UI designs exist; release mock-data guard is present. | Map approved requirements and UX flows to frontend routes/components/tests; inspect live full-dev flows |

## Audited domain evidence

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
