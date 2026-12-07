# AI-PM Capability Baseline — Initial Inventory

- Status: **Initial discovery baseline; not a complete acceptance inventory**
- Observed implementation baseline: `ai-pm/master` at `c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Discovery report: [DEV-GOAL-001 current-state discovery, 2026-12-06](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/dev/reports/DEV-GOAL-001-current-state-discovery-2026-12-06.md)

## Evidence rule

This is a capability-area index, not a declaration that all user journeys are production-complete. The initial discovery report explicitly says it did not freshly clone/build the repository, map all approved requirements and S01–S05 UX flows to code, or inspect the live full-dev environment. Every area below therefore needs a deeper source/test/CI evidence pass before release-readiness claims.

## Capability areas found in the source/documentation baseline

| Area | Current evidence / observed basis | Initial status | Next evidence required |
|---|---|---|---|
| KB — Knowledge Base | `kb.*` domain, document/memory revisions, human confirmation/review and indexing/retrieval design | `PARTIALLY_IMPLEMENTED` | Trace current APIs, migrations, tests, published indexing and project association end-to-end |
| PC — Product Cognition | `pc.*` structured product objects, revision/proposal/approval/version model, relationships/evidence | `IMPLEMENTED` for core domain model; workflows need validation | Enumerate routes, lifecycle tests, publication and product-wide scope |
| ProjC — Project Cognition | `projc.*` repository/tech_stack/repository_module domain, proposal/formal-chain tests | `IMPLEMENTED` for core domain model; integrity gaps recorded | Recheck constraints/triggers, audit trail, discovery and publication paths |
| Unified Retrieval | RetrievalPort/API, policy validation, PC/KB retrieval, traversal, BM25/RRF/evidence work packages | `PARTIALLY_IMPLEMENTED` | Verify each WP against current source and CI; confirm gated vector/embedding work remains gated |
| Requirements | Requirement and revision lifecycle, human confirmation/rejection and acceptance criteria | `IMPLEMENTED` core domain / `UNKNOWN` end-to-end | Map S02 flows, source provenance, approvals, projection and UI |
| Design / ADR | Design Revisions, many-to-many requirement/design associations and separate ADR governance | `PARTIALLY_IMPLEMENTED` | Verify current routes, approval gates, relationship constraints and UX |
| Tasks / Work Items / Planning | Task, dependencies, plans, Work Item registry/relations/activity, readiness gates | `IMPLEMENTED` core domain / `PARTIALLY_IMPLEMENTED` workflow | Validate task lifecycle, planning, dependencies, mark-ready human gate and acceptance |
| AI Collaboration | Conversation/context anchoring, response envelope, interaction writeback; four-zone workspace design | `PARTIALLY_IMPLEMENTED` | Validate Sources/Results/Actions/History, context fidelity, object attachment and real execution |
| Run / Execution / Delivery | Run, lease/fencing, result submission and review/acceptance read models | `PARTIALLY_IMPLEMENTED` | Validate interruption/recovery, human intervention, process exit and real Runner execution |
| Artifact integration | Artifact Service architecture and AI-PM integration work | `PARTIALLY_IMPLEMENTED` | Verify current release, end-to-end object/version/file flows and CI |
| SEM integration | Submit/poll/release integration and Runner identity foundations | `PARTIALLY_IMPLEMENTED` | Verify current SEM execution engine and Runner end-to-end authority; don't equate dispatch with execution |
| MCP integration | MCP authentication, Client Registry credentials and per-tool authorization mechanisms | `PARTIALLY_IMPLEMENTED` | Close current security review findings and verify all registered tool permissions |
| UI scenarios / release readiness | S01–S05 scenarios, collaboration surfaces and release mock-data guard | `PARTIALLY_IMPLEMENTED` | Map approved requirements and UX flows to source/tests; inspect live full-dev flows |

## Important known limitations

- The discovery report is explicitly preliminary and does not certify a release.
- Product/architecture designs and current code may differ; preserve both and record gaps.
- Current open PRs are proposals until merged; do not incorporate branch-only behavior into the current capability baseline.
- External SEM/Runner/Artifact/LMMS/MCP repository state must be rechecked at their own default branches and exact commits before asserting integrated capability.
- No claim in this inventory is a security certification, production-readiness certification or final acceptance.

## Update rule

For each capability, add:
- Current status and date.
- Exact source commit.
- Relevant source paths and migrations.
- Relevant automated test paths and observed results.
- CI run links and conclusions.
- End-to-end coverage / missing flows.
- Open PR dependencies and known defects.
- Reviewer and acceptance evidence.

Do not upgrade status based on design completion alone.
