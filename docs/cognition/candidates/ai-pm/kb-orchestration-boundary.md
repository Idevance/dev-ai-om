# KB Candidate — AI-PM Orchestration and Execution Boundary

- Status: **Draft knowledge candidate — awaiting taxonomy and human review**
- Domain: Knowledge Base (KB)
- Scope: AI-PM / Cognivance project
- Existing KB document type: `knowledge` (from `kb.document.doc_type` CHECK)
- Audience: Product owners, project leads, architecture reviewers, implementation Agents and integration maintainers
- Intended use: Prevent confusion between project management, AI coordination, external Agent execution, Runner supervision, SEM orchestration and delivery acceptance.
- Source baseline: [ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)

> This is reusable knowledge candidate content only. The exact KB category must be selected from the existing KB taxonomy; no category or KB object ID is invented here. This file is not a published KB Document Revision or Memory.

## 1. Summary

AI-PM is the project-management, coordination and results-governance platform. It is not a replacement coding Agent or engineering Harness. Specialized engineering work is performed by configured external Agent tools; Runner supervises tool/process execution; SEM owns execution orchestration and the Platform↔Runner dispatch/receipt channel; AI-PM retains project/task authority, Run control-plane records, business Delivery submission, review workflow and human acceptance.

The lifecycle must remain explicit:

`Task → Run submission → external execution → result/delivery submission → review → human acceptance`

These are separate stages. A successful earlier stage must not be interpreted as proof that a later stage occurred.

## 2. Background and question

The platform evolved from an initial in-repository Runner client toward separate SEM, Linux Runner, Windows Runner and SMARK-MCP repositories. This repository separation created a risk of confusing historical implementation, current default-branch behavior and intended future integration.

The central question is: which component owns each business decision, execution responsibility and evidence record?

## 3. Observed facts

### 3.1 AI-PM responsibility

- Root `AGENTS.md` §8 defines AI-PM as an external mature AI Agent tool scheduling and results-management platform, not an AI coding tool.
- AI-PM manages project context, goals, requirements, task decomposition, dependencies, risks, tool selection, dispatch coordination, progress, result integration, quality gates and knowledge archival.
- Formal product/architecture decisions, protected approvals and final acceptance remain human-governed.

### 3.2 External Agent responsibility

- Configured external Agent tools (for example Codex, Trae, Claude Code, DSH or OpenCode) perform specialized engineering work.
- AI-PM defines the Task contract: objective, inputs, scope, constraints, acceptance criteria and deliverables.
- External Agent output is an execution result/evidence candidate; it is not automatically an approved requirement, architecture decision or published cognition object.

### 3.3 Runner responsibility

- Runner starts and supervises configured tools/processes and reports lifecycle, heartbeat, cancellation, resource and execution evidence according to its contract.
- Runner does not replace the external Agent's professional work and does not own AI-PM business decisions.
- The current repository baseline still contains the standalone legacy `apps/ai-pm-runner` client/distribution path. Linux and Windows Runner repositories provide separate process-supervision foundations; their SEM Data Channel integration is not established across all default branches.

### 3.4 SEM responsibility

- SEM owns execution orchestration and the Platform↔Runner dispatch/receipt contract; AI-PM owns the business Delivery, Review and human Acceptance lifecycle.
- AI-PM consumes the SEM SDK/protocol for Platform-side submit/sync/release integration.
- The inspected baseline does not establish a complete default-branch SEM Data Channel path to Linux and Windows Runner clients. A successful SEM PR-head CI run is branch evidence, not mainline integration.

### 3.5 MCP responsibility

- AI-PM's embedded `/mcp` is the current live MCP control surface in the inspected source baseline.
- SMARK-MCP is a separate gateway product. Its inspected main branch contains architecture/design; its Draft PR #10 is only a health/readiness shell and is not a usable gateway.
- Do not migrate or expose human-only approval operations through an Agent gateway.

### 3.6 Delivery and acceptance

- Run submission, process completion, delivery submission, review and human acceptance are separate lifecycle stages.
- AI-PM validates delivery evidence and maintains the business review/acceptance process; process exit alone does not establish an accepted delivery.
- A queued Run accepted by SEM is not equivalent to a completed Run or accepted delivery.

## 4. Analysis and inferences

- **Inference:** Repository separation is an ownership and deployment boundary, not proof that the end-to-end execution chain is complete.
- **Inference:** The safest integration model is to preserve AI-PM as the business/control plane, SEM as execution orchestration, Runner as host/process supervision and external Agent tools as specialist executors.
- **Inference:** Cognition ingestion should be a downstream curation step. Execution evidence may support ProjC technical facts, PC validation links or KB knowledge, but each domain must retain its own authority and human confirmation rules.

These inferences are based on the source and architecture references below. They do not authorize protocol changes, migrations, credential issuance or product decisions.

## 5. Recommendations

- **Recommendation:** Keep Task, Run, process execution, Delivery, Review and human Acceptance as separate states and evidence records.
- **Recommendation:** Treat external Agent results as candidates until AI-PM validates provenance, scope and acceptance.
- **Recommendation:** Use ProjC for verified repository/technology/module facts, PC for product semantics and KB for reusable knowledge; do not copy one domain's authoritative object into another.
- **Recommendation:** Keep SMARK-MCP and AI-PM embedded MCP distinct until gateway transport, auth, upstream APIs, business tools and acceptance gates are implemented and reviewed.

## 6. Limitations and unresolved questions

- The inspected AI-PM source SHA has no returned GitHub Actions workflow runs; no CI pass is claimed.
- SEM Data Channel server/client and Linux/Windows Runner integration are not established across the respective default branches in the audited baseline.
- Artifact delegation issuance/revocation persistence remains a documented hardening gap.
- Assistant reply generation is feature-flagged off by default in the inspected source baseline.
- The KB document type is `knowledge` in the inspected schema. Final document identity and formal publication still require the existing KB service and human confirmation path.
- This candidate does not certify deployment, production readiness, security acceptance or complete end-to-end execution.

## 7. Sources and method

| Source | Exact revision | Method | What it supports |
|---|---|---|---|
| AI-PM `AGENTS.md` | `c966f7c` | Read source instructions | AI-PM vs external Agent / Runner responsibility boundary |
| AI-PM `README.md` | `c966f7c` | Read repository overview | Product identity and source-repository lineage |
| AI-PM PA-07 orchestration baseline | linked from AI-PM docs index at `c966f7c` | Read architecture baseline | Task/Run/SEM/Runner/Agent responsibility separation |
| AI-PM capability baseline | dev-ai-om main at `0680b471` | Read current audit inventory | Current implementation and integration qualifications |
| MCP security and SMARK-MCP audit | dev-ai-om main at `0680b471` | Read source-linked audit | Embedded MCP vs separate gateway boundary |
| SEM / Artifact / Runner / LMMS audit | dev-ai-om main at `0680b471` | Read source-linked audit | Cross-repository integration gaps and release qualifications |

## 8. Related cognition and business objects

- PC: AI-PM Product Profile / Product Vision candidate.
- ProjC: AI-PM repository candidate and future verified repository-module objects.
- Requirements / Design / ADR: retain their own authoritative lifecycle and revision history.
- KB: publish only through the existing human-confirmed KB revision lifecycle.

## 9. Provenance and revision history

- Authored from the AI-PM source baseline and the current dev-ai-om capability audit corpus on 2026-12-08.
- Facts, inferences and recommendations are explicitly separated.
- Reviewed by: pending independent review.
- Publication authority: existing KB human confirmation/publication path.
- Revision notes: initial candidate; no formal KB record or Memory was created.
