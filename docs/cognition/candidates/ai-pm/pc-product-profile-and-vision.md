# PC Candidates — AI-PM Product Profile and Vision

- Status: **Draft candidates — awaiting human review**
- Domain: Product Cognition (PC)
- Target project: AI-PM / Cognivance
- Object types: `product_profile` and `product_vision` (existing canonical PC types)
- Scope qualification: **project-scoped candidate only**
- Source baseline: [ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)

> These are candidate contents for review, not canonical object IDs, formal decisions, or published PC versions. Do not assign invented UUIDs or treat this file as a database record.

## 1. Product Profile candidate

| Field | Candidate value |
|---|---|
| Object type | `product_profile` |
| Candidate object key | `cognivance-ai-pm` |
| Display name | Cognivance — AI-PM |
| Definition | An AI-native project and product management platform that helps people govern product/project intent and coordinate engineering work with AI assistance. |
| Product category | AI-assisted project management, engineering coordination and knowledge management platform |
| Primary users | Human product/project owners, project leads, project members and reviewers; external Agent tools are authorized integrations, not human user roles |
| Status | Draft candidate; not published |
| Authority scope | Current PC implementation binds the object to a Project, not to a global Product entity. |

### Purpose and scope

The platform provides a governed place to manage project goals, requirements, plans, tasks, dependencies, design/ADR decisions, execution records, reviews, delivery evidence and reusable knowledge.

It supports one customer with multiple projects and multiple repositories per project, while preserving project/tenant authorization and the authority of each owning business domain.

### In scope

- Product/project context and governed project initialization.
- Requirements, findings, acceptance criteria, design revisions, ADRs and implementation baselines.
- Task planning, decomposition, dependency management, readiness and dispatch coordination.
- AI-assisted project analysis, collaboration, risk identification and architecture consistency support.
- Run control-plane, execution coordination, delivery submission, review and human acceptance.
- KB, PC and ProjC knowledge/cognition management and retrieval.
- Integration with external Agent tools, Runner, SEM, Artifact Service and LMMS through explicit contracts.

### Out of scope

- Building a replacement coding Agent, IDE Agent or general-purpose engineering Harness inside AI-PM.
- Replacing Codex, Trae, Claude Code, DSH, OpenCode or other mature external Agent tools.
- Treating Runner as the professional engineering Agent; Runner starts and supervises configured tools and reports process/execution evidence.
- Treating a queued Run, successful process exit, submitted delivery or generated cognition proposal as human acceptance or formal publication.
- Treating the current PC object as a cross-project Product master record.

### Evidence and qualifications

- Repository README describes Cognivance as an AI-native decision and knowledge-management platform with project management and AI collaboration capabilities.
- Root `AGENTS.md` §8 explicitly defines AI-PM as an external mature AI Agent tool scheduling and results-management platform, not an AI coding tool.
- The current source audit shows implemented Requirements, Design/ADR, Task Plan, Work Item, conversation/context, Run control-plane, embedded MCP and integration adapter paths, with separately documented partial and unverified areas.
- This profile describes product intent and scope; it does not claim every listed capability is complete or production-ready.

## 2. Product Vision candidate

| Field | Candidate value |
|---|---|
| Object type | `product_vision` |
| Candidate object key | `cognivance-ai-pm-vision` |
| Display name | Cognivance AI-PM Product Vision |
| Governance level | L2 under the current PC type registry |
| Status | Draft candidate; requires human decision and publication |
| Authority scope | Project-scoped under the current implementation; cross-project Product authority is unresolved |

### Vision statement

Enable people to lead projects with confidence while AI handles the continuous work of understanding context, organizing plans, coordinating specialized tools, tracking evidence and surfacing risks — without taking ownership of human product decisions or replacing the professional tools that perform specialized work.

### Desired outcomes

1. **Human ownership remains clear.** People own goals, product direction, formal requirements, architecture decisions, protected approvals and final acceptance.
2. **AI-PM understands the whole project.** It maintains project context across repositories, requirements, designs, tasks, risks, execution and knowledge.
3. **Work is organized before it is dispatched.** AI-PM analyzes, clarifies, decomposes, checks dependencies and prepares explicit execution contracts.
4. **Specialized work uses mature external tools.** AI-PM dispatches configured external Agents through Runner/MCP/SEM contracts rather than building a competing engineering Agent.
5. **Execution is evidence-driven.** Task, Run, process execution, delivery, review and acceptance remain distinct states with traceable evidence.
6. **Knowledge compounds safely.** Reusable knowledge and project/product cognition are curated with provenance, versioning and human-governed publication.

### Guiding principles

- Human-led project ownership; AI-assisted coordination and execution management.
- Evidence before claims; explicit separation of observed fact, approved decision, inference, proposal and unknown.
- One authoritative owner for each business object and lifecycle.
- Default-deny authorization and explicit project/tenant scope.
- No silent promotion from analysis or execution output to formal knowledge or decision.
- Prefer existing domain contracts and mature external tools over parallel systems.

## 3. Proposed business capability map

The following names are a proposed grouping of the existing `business_capability` type. They are not yet canonical object keys, IDs or approved relationships.

| Candidate capability | Meaning | Current evidence boundary |
|---|---|---|
| Project and Product Governance | Goals, project initialization, project context and human decision boundaries | Project and Goal paths exist; a global Product business entity is not present in the inspected implementation |
| Requirements and Design Governance | Requirements, findings, acceptance criteria, Design Revisions, ADRs and implementation baselines | Core governed services and real UI paths exist; workflow/UI coverage is uneven |
| AI Project Coordination | Context understanding, analysis, planning, task decomposition, dependency/risk coordination and collaboration | Several backend paths exist; conversation reply is feature-flagged off by default |
| Execution and Delivery Governance | Run control plane, SEM submission, Runner execution evidence, delivery, review and human acceptance | Platform control-plane paths exist; real cross-repository Runner E2E remains incomplete |
| Knowledge and Cognition | KB, PC, ProjC, evidence, retrieval and knowledge maintenance | KB/PC/ProjC core paths exist with documented gaps; tested V1 KB retrieval is unavailable |
| External Tool and Platform Integration | MCP, Runner, SEM, Artifact Service and LMMS integration | Consumer adapters and embedded MCP exist; SMARK-MCP gateway and several bilateral E2E paths remain incomplete |

## 4. Relationships and change impact

- PC ↔ ProjC: future explicit mapping from product feature modules to technical repository modules. Do not create equivalence or imply that a source module automatically creates a product feature.
- PC ↔ Requirements / Design / ADR: link to their owning business objects and revisions; do not duplicate their authoritative content.
- PC ↔ KB: use KB revisions as supporting evidence; KB does not approve or publish PC objects.
- PC ↔ Project: current implementation scope is project-bound. A future Product entity and product-wide PC ownership require a separate architecture decision and implementation.

## 5. Human review questions

1. Is the proposed product profile/vision wording accurate for Cognivance / AI-PM?
2. Are the six capability groupings useful as the first PC capability layer, or should any be merged/split?
3. Should these objects remain project-scoped until a separate Product-domain decision is made?

No PC object has been created or published by this document.
