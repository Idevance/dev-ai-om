# KB Candidate — Cognivance Project and Execution Boundaries

- Status: **Draft knowledge candidate — awaiting taxonomy and human review**
- Domain: Knowledge Base (KB)
- Product: **Cognivance**
- Related Projects: SEM, Artifact, Runner, AI-PM and LMMS
- Existing KB document type: `knowledge` (from `kb.document.doc_type` CHECK)
- Audience: Product owners, project leads, architecture reviewers, implementation Agents and integration maintainers
- Intended use: Preserve Cognivance's multi-Project responsibility boundaries and prevent confusion between project management, execution orchestration, Agent runtime supervision, artifact services, model management and delivery acceptance.
- Source baseline for AI-PM implementation observations: [ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)

> This is reusable knowledge candidate content only. It is not a published KB Document Revision or Memory. The inspected KB implementation is project-bound; do not treat this as an already supported product-wide/shared KB object.

## 1. Summary

Cognivance is the Product composed of five distinct Projects: AI-PM, SEM, Artifact, Runner and LMMS. The Projects collaborate through explicit contracts but retain separate source authority and business responsibilities.

- **AI-PM** owns product/project management, human-led governance, requirements and design, task planning, AI coordination, Run control-plane records, business Delivery submission, Review and human Acceptance.
- **SEM** owns execution orchestration and the Platform↔Runner dispatch/receipt contract.
- **Runner** starts and supervises configured external Agent tools/processes and reports execution lifecycle/evidence; it is not the specialist coding Agent.
- **Artifact** owns its artifact/delegation and artifact lifecycle services.
- **LMMS** owns model-management and related file-service capabilities.
- **External Agent tools** (for example Codex, Trae, Claude Code, DSH or OpenCode) perform specialized engineering work.

The lifecycle must remain explicit:

`Task → Run submission → SEM dispatch → Runner supervision / external Agent execution → result and artifact submission → AI-PM review → human acceptance`

These are separate stages. A successful earlier stage must not be interpreted as proof that a later stage occurred.

## 2. Ownership and responsibility boundaries

| Component | Owns | Does not own |
|---|---|---|
| Cognivance Product | Overall product identity, product-level capability model and cross-Project architecture intent | The internal source implementation or release authority of each Project |
| AI-PM Project | Product/project governance, task and Run business control, delivery/review/acceptance, knowledge/cognition governance | Specialist Agent execution, SEM orchestration internals, Runner host supervision, Artifact internals or LMMS internals |
| SEM Project | Execution orchestration and Platform↔Runner dispatch/receipt | AI-PM business Delivery, Review or human Acceptance |
| Runner Project | Host/process supervision, cancellation, heartbeat, resource and execution evidence | Specialist engineering decisions or product/project business authority |
| Artifact Project | Artifact/delegation and artifact lifecycle services | AI-PM acceptance decisions or the source implementation of other Projects |
| LMMS Project | Model-management and related file-service capabilities | AI-PM product decisions or execution lifecycle authority |
| External Agent | Specialized engineering work under a Task contract | Formal product decisions, protected approvals or final acceptance |

## 3. Background and central question

The product is implemented through multiple repositories and services. Repository separation is an ownership and deployment boundary; it is not proof that every end-to-end integration is complete.

The central question is: which component owns each business decision, execution responsibility and evidence record?

## 4. Observed facts and qualifications

### 4.1 AI-PM and external Agent

- AI-PM root `AGENTS.md` §8 defines AI-PM as an external mature AI Agent tool scheduling and results-management platform, not an AI coding tool.
- AI-PM defines the Task contract: objective, inputs, scope, constraints, acceptance criteria and deliverables.
- External Agent output is an execution result/evidence candidate; it is not automatically an approved requirement, architecture decision or published cognition object.

### 4.2 Runner

- Runner starts and supervises configured tools/processes and reports lifecycle, heartbeat, cancellation, resource and execution evidence according to its contract.
- The inspected AI-PM baseline still contains the standalone legacy `apps/ai-pm-runner` client/distribution path. Linux and Windows Runner repositories provide separate process-supervision foundations; their SEM Data Channel integration is not established across all default branches.

### 4.3 SEM

- SEM owns execution orchestration and the Platform↔Runner dispatch/receipt contract; AI-PM owns the business Delivery, Review and human Acceptance lifecycle.
- AI-PM consumes the SEM SDK/protocol for Platform-side submit/sync/release integration.
- The inspected baseline does not establish a complete default-branch SEM Data Channel path to Linux and Windows Runner clients. A successful SEM PR-head CI run is branch evidence, not mainline integration.

### 4.4 Artifact

- AI-PM consumes Artifact Service client functionality and exposes the publisher/JWKS integration path.
- The inspected baseline records a missing persisted delegation issuance/revocation ledger as a production-hardening gap.
- Artifact's own API, workers, persistence and artifact lifecycle remain owned by the Artifact Project; an AI-PM adapter does not transfer that ownership.

### 4.5 LMMS

- AI-PM consumes LMMS JWT/File Service SDK capabilities.
- Internal package resolution does not by itself prove public GitHub Release publication or deployed service compatibility.
- LMMS identity and service implementation remain owned by the LMMS Project.

### 4.6 MCP

- AI-PM's embedded `/mcp` is the current live MCP control surface in the inspected source baseline.
- SMARK-MCP is a separate gateway repository. Its inspected main branch contains architecture/design; its Draft PR #10 is only a health/readiness shell and is not a usable gateway.
- Do not migrate or expose human-only approval operations through an Agent gateway.

### 4.7 Delivery and acceptance

- Run submission, process completion, delivery submission, review and human acceptance are separate lifecycle stages.
- AI-PM validates delivery evidence and maintains the business review/acceptance process; process exit alone does not establish an accepted delivery.
- A queued Run accepted by SEM is not equivalent to a completed Run or accepted delivery.

## 5. Analysis and recommendations

- **Inference:** The safest integration model is to preserve AI-PM as the business/control plane, SEM as execution orchestration, Runner as host/process supervision, Artifact as artifact lifecycle owner, LMMS as model/file-service owner and external Agent tools as specialist executors.
- **Recommendation:** Keep Task, Run, SEM dispatch, process execution, Artifact submission, Delivery, Review and human Acceptance as separate states and evidence records.
- **Recommendation:** Treat external Agent results as candidates until AI-PM validates provenance, scope and acceptance.
- **Recommendation:** Use ProjC for verified repository/technology/module facts, PC for Cognivance product semantics and KB for reusable knowledge; do not copy one domain's authoritative object into another.
- **Recommendation:** Keep SMARK-MCP and AI-PM embedded MCP distinct until gateway transport, auth, upstream APIs, business tools and acceptance gates are implemented and reviewed.

These inferences and recommendations do not authorize protocol changes, migrations, credential issuance or product decisions.

## 6. KB scope limitation

- The inspected `kb.document.doc_type` CHECK includes `knowledge`; no new document type is proposed here.
- KB Document and Memory remain project-bound in the inspected implementation. Document-to-Memory extraction is not wired.
- This candidate describes reusable Cognivance-wide knowledge, but the current KB scope model may not support one product-wide document shared by all five Projects. Product-wide ownership, project visibility, authorization and publication semantics must be resolved before formal ingestion.
- Do not silently create five duplicate documents as a workaround; decide whether the canonical model is product-owned shared knowledge, project-owned documents with explicit references, or another supported design.
- Final document identity and formal publication still require the existing KB service and human confirmation path.

## 7. Limitations

- The inspected AI-PM source SHA has no returned GitHub Actions workflow runs; no CI pass is claimed.
- SEM Data Channel server/client and Linux/Windows Runner integration are not established across the respective default branches in the audited baseline.
- Artifact delegation issuance/revocation persistence remains a documented hardening gap.
- Assistant reply generation is feature-flagged off by default in the inspected source baseline.
- This candidate does not certify deployment, production readiness, security acceptance or complete end-to-end execution.

## 8. Sources and provenance

| Source | Exact revision | What it supports |
|---|---|---|
| AI-PM `AGENTS.md` | `c966f7c` | AI-PM vs external Agent / Runner responsibility boundary |
| AI-PM `README.md` | `c966f7c` | Cognivance product identity and repository lineage |
| AI-PM PA-07 orchestration baseline | linked from AI-PM docs index at `c966f7c` | Task/Run/SEM/Runner/Agent responsibility separation |
| AI-PM capability baseline | dev-ai-om main at `0680b471` | Current implementation and integration qualifications |
| MCP security and SMARK-MCP audit | dev-ai-om main at `0680b471` | Embedded MCP vs separate gateway boundary |
| SEM / Artifact / Runner / LMMS audit | dev-ai-om main at `0680b471` | Cross-Project integration gaps and release qualifications |

- Authored from the AI-PM source baseline and the current dev-ai-om capability audit corpus on 2026-12-08.
- Facts, inferences and recommendations are explicitly separated.
- Reviewed by: pending independent review.
- Publication authority: existing KB human confirmation/publication path.
- No formal KB record or Memory was created.
