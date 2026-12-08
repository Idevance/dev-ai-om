# PC Candidates — Idevance Product Profile and Vision

- Status: **Draft product-level candidates — not formally ingestible under the inspected PC implementation**
- Domain: Product Cognition (PC)
- Product: **Idevance**
- Constituent Projects: **SEM, Artifact, Runner, AI-PM, LMMS**
- Object types: `product_profile` and `product_vision` (existing canonical PC types)
- Intended authority scope: **Product-level**
- Source baseline for AI-PM implementation observations: [ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5](https://github.com/Idevance/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)

> These are candidate contents for Idevance, not canonical object IDs, formal decisions, or published PC versions. Do not attach this product identity to an arbitrary Project merely to fit the current schema.

## 1. Product Profile candidate

| Field | Candidate value |
|---|---|
| Object type | `product_profile` |
| Candidate object key | `idevance` |
| Display name | Idevance |
| Definition | An integrated AI-native product and engineering management platform composed of coordinated projects for project management, execution orchestration, artifact lifecycle, Agent runtime supervision and model management. |
| Product category | AI-native engineering / product lifecycle platform |
| Constituent Projects | SEM; Artifact; Runner; AI-PM; LMMS |
| Status | Draft candidate; not published |
| Authority scope | Product-level; current inspected PC implementation only supports Project-scoped cognition objects |

### Purpose and scope

Idevance brings together the governance and execution capabilities required to plan, coordinate, perform, observe and deliver engineering work. Its product identity and architecture span five distinct Projects. Each Project retains its own repository/source authority, implementation lifecycle and ProjC technical cognition.

### Product composition

| Project | Product-level responsibility | Boundary |
|---|---|---|
| **AI-PM** | Project and product management, human-led governance, requirements/design/task planning, AI coordination, Run control plane, delivery/review/acceptance and knowledge/cognition governance | Does not replace specialist coding Agents or own the internal implementation of the other Projects |
| **SEM** | Execution orchestration and Platform↔Runner dispatch/receipt coordination | Does not take over AI-PM's business Delivery, Review or human Acceptance authority |
| **Artifact** | Artifact/delegation and delivery asset services | Its own artifact API, lifecycle and persistence remain within the Artifact Project |
| **Runner** | Host/process supervision for configured external Agent tools; execution lifecycle and evidence reporting | Runner is not the specialist engineering Agent and does not own project/product decisions |
| **LMMS** | Model management and model/file service capabilities used by the platform | Its service identity and implementation remain within the LMMS Project |

These are product architecture responsibility boundaries. They do not assert that every cross-project integration is complete or production-ready.

### In scope

- Product and project governance with explicit human decision authority.
- Requirements, findings, acceptance criteria, design revisions, ADRs and implementation baselines.
- Task planning, decomposition, dependencies, readiness and dispatch coordination.
- AI-assisted project analysis, collaboration, risk identification and architecture consistency support.
- Execution orchestration, external Agent integration, host/process supervision and Run evidence.
- Artifact lifecycle integration, delivery submission, review and human acceptance.
- Model-management integration, KB, PC, ProjC and evidence-based retrieval.
- Explicit contracts and ownership boundaries across the five Projects.

### Out of scope

- Treating Idevance as a single monolithic Project or collapsing the five Projects into one repository.
- Building a replacement coding Agent, IDE Agent or general-purpose engineering Harness inside AI-PM.
- Treating Runner as the professional engineering Agent; configured external Agent tools perform specialist engineering work.
- Treating a queued Run, successful process exit, submitted delivery or generated cognition proposal as human acceptance or formal publication.
- Treating current Project-scoped PC records as if they were Product-level Idevance records.

### Evidence and qualifications

- The AI-PM README at the inspected source pin still uses the historical Cognivance brand; the current human-confirmed Product identity is Idevance. This is a source-documentation migration item, not a change to the pinned implementation evidence.
- AI-PM root `AGENTS.md` §8 defines AI-PM as an external mature AI Agent tool scheduling and results-management platform, not an AI coding tool.
- The inspected source/audit corpus establishes AI-PM integration boundaries with SEM, Artifact and LMMS and distinguishes Runner process supervision from specialist Agent execution.
- The five-Project composition is the confirmed product structure. The responsibility summaries above are architecture-level descriptions; each implementation claim must continue to be checked against the owning Project's default branch and tests.
- This profile describes product intent and scope; it does not claim every listed capability is complete or production-ready.

## 2. Product Vision candidate

| Field | Candidate value |
|---|---|
| Object type | `product_vision` |
| Candidate object key | `cognivance-vision` |
| Display name | Idevance Product Vision |
| Governance level | L2 under the current PC type registry |
| Status | Draft candidate; requires human decision and publication |
| Authority scope | Product-level; not representable correctly by the inspected Project-scoped PC storage model |

### Vision statement

Enable people to lead products and engineering projects with confidence while an integrated AI-native platform continuously understands context, organizes plans, coordinates specialized execution systems, tracks evidence and surfaces risks — while preserving human ownership of product decisions and the autonomy of specialist tools.

### Desired outcomes

1. **Human ownership remains clear.** People own product direction, goals, formal requirements, architecture decisions, protected approvals and final acceptance.
2. **The product works as one coherent system.** Five independently governed Projects — SEM, Artifact, Runner, AI-PM and LMMS — collaborate through explicit contracts without losing their own ownership boundaries.
3. **Intent is organized before execution.** AI-PM analyzes, clarifies, decomposes, checks dependencies and prepares explicit execution contracts.
4. **Execution uses the right specialist.** External Agent tools perform engineering work; SEM coordinates execution; Runner supervises host/process lifecycle; Artifact and LMMS provide their respective platform services.
5. **Execution is evidence-driven.** Task, Run submission, process execution, delivery, review and acceptance remain distinct states with traceable evidence.
6. **Knowledge compounds safely.** KB, PC and ProjC are curated with provenance, versioning, explicit ownership and human-governed publication.

### Guiding principles

- Human-led product/project ownership; AI-assisted analysis, coordination and execution management.
- Five Projects with clear responsibility boundaries and explicit integration contracts.
- Evidence before claims; separate observed fact, approved decision, inference, proposal and unknown.
- One authoritative owner for each business object and lifecycle.
- Default-deny authorization and explicit tenant/project/product scope.
- No silent promotion from analysis or execution output to formal knowledge or decision.
- Prefer mature external Agent tools and existing domain contracts over parallel systems.

## 3. Proposed business capability map

The following names are proposed groupings of the existing `business_capability` type. They are not canonical object keys, IDs or approved relationships.

| Candidate capability | Meaning | Primary Project(s) |
|---|---|---|
| Product and Project Governance | Product identity, project composition, goals and human decision boundaries | AI-PM |
| Requirements and Design Governance | Requirements, findings, acceptance criteria, Design Revisions, ADRs and implementation baselines | AI-PM |
| AI Project Coordination | Context understanding, analysis, planning, task decomposition, dependency/risk coordination and collaboration | AI-PM |
| Execution Orchestration | Execution contracts, dispatch, synchronization and Platform↔Runner coordination | SEM |
| Agent Runtime Supervision | Host/process lifecycle, cancellation, heartbeat, resource and execution evidence | Runner |
| Artifact and Delivery Asset Management | Artifact/delegation and artifact lifecycle services | Artifact |
| Model Management and File Services | Model-management capabilities and related file services | LMMS |
| Knowledge and Cognition | KB, PC, ProjC, evidence, retrieval and knowledge maintenance | AI-PM, with owning domains preserved |
| External Tool and Platform Integration | MCP, external Agents and bilateral service contracts among the five Projects | Cross-project |

### Evidence boundary

Current audits identify implemented, partial and unverified paths across these capability areas. A capability's inclusion in this map means it belongs to the product model, not that its full implementation or cross-project E2E is complete. The owning Project's source and acceptance evidence determine implementation status.

## 4. Relationships and change impact

- **Product → Projects:** Idevance is composed of five separate Projects: SEM, Artifact, Runner, AI-PM and LMMS. Each Project requires its own ProjC identity and repository evidence.
- **PC ↔ ProjC:** map Idevance product capabilities/features to technical modules only through explicit, evidence-backed relationships. A source module does not automatically create a product feature.
- **PC ↔ Requirements / Design / ADR:** link to their owning business objects and revisions; do not duplicate their authoritative content.
- **PC ↔ KB:** use published KB revisions as supporting evidence; KB does not approve or publish PC objects.
- **PC implementation gap:** current inspected implementation has no Product business entity and no `product_id` on PC cognition objects; `product_profile` and `product_vision` singleton objects are Project-scoped. Product-level Idevance semantics therefore cannot yet be ingested through that scope without misrepresenting ownership. This requires an explicit Product-domain model/authorization/publication design and implementation.

## 5. Human review and next decisions

1. Confirmed product identity and composition: Idevance with SEM, Artifact, Runner, AI-PM and LMMS Projects.
2. Product-level PC semantics are established by this candidate; technical implementation must support Product ownership before formal ingestion.
3. Capability names and groupings remain candidates for PC authoring review.
4. Each of the five Projects needs its own source-bound ProjC audit/candidate; this document does not substitute for those records.

No PC object has been created or published by this document.
