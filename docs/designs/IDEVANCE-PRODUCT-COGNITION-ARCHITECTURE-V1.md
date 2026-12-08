# Idevance Product Cognition Architecture V1

- Status: **Architecture direction partially approved — detailed model and governance remain in progress**
- Version: V1.0-draft
- Scope: Product / Product Cognition (PC) / Project Cognition (ProjC) / Knowledge Base (KB) boundaries across Idevance
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: `Idevance/ai-pm`
- Source baseline: AI-PM `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Prepared: 2026-12-08

> This document records verified current implementation facts and the approved PC/Product scope boundary, while retaining proposed details that still require design closure. Approval of PC-PROD-01 does not approve a schema change, migration, API change, permission policy or implementation task.

## 1. Executive summary

Idevance is modeled as one Product with five managed Projects:

1. AI-PM
2. SEM
3. Artifact
4. Runner (one Project containing the Windows and Linux Runner repositories)
5. LMMS

The current AI-PM implementation already has a first-class Product aggregate and Product–Project association. We must not create a second Product identity model.

The architecture gap is elsewhere:

- `core.product` represents Product identity, Team ownership, membership and lifecycle.
- `core.product_project_link` associates a Product with one or more Projects.
- PC contains product-semantic object types such as Product Profile, Product Vision, Business Domain, Business Capability and Feature Module, but the current PC persistence model is still Project-scoped: its objects, revisions, documents, versions and proposals require `project_id` and do not carry `product_id`.
- ProjC is correctly Project-scoped and represents repository/technical facts.
- Consequently, current PC cannot yet represent one canonical Product Cognition shared by multiple Projects without duplication or an artificial anchor Project.

**Recommendation:** retain `core.product` as Product identity; make PC's semantic authority Product-scoped; keep ProjC Project/repository-scoped; connect them through explicit, evidence-bearing relationships. This is a target design recommendation, not a claim about current implementation.

## 2. Verified current implementation

### 2.1 Product identity and Product–Project association

AI-PM already implements:

- `core.product`: Product identity, with `tenant_id`, `team_id`, name and description (migration `0038_org_model_phase1.sql`).
- `core.product_member`: Product Owner/Member membership (migration `0040_product_membership.sql`).
- `core.product_project_link`: Product–Project association, with tenant consistency and a unique active Product/Project pair (migration `0038_org_model_phase1.sql`).
- Link withdrawal is historical/soft-delete based: `withdrawn_by` and `withdrawn_at`; a withdrawn pair may be linked again as a new row (migration `0047_product_link_withdraw.sql`).
- Product has a stable business key in addition to its internal ID (migration `0049_product_key.sql`).
- The application service exposes Product creation, membership and Product–Project link operations in `crates/pm-application/src/product.rs`.

This is sufficient as the identity/association foundation for one Idevance Product and its five Projects. The existence of these tables does not prove that a corresponding Product row has already been created in a live database; runtime data was not inspected.

### 2.2 PC is currently Project-scoped

The current PC type registry includes Product Profile, Product Vision, Business Domain, Business Capability, Feature Module, Feature, Actor, Scenario, Business Process, Page, Interaction, Domain Object, Business Rule and Product Decision.

However, the current schema is Project-scoped:

- `pc.cognition_object.project_id` is required.
- `pc.cognition_revision.project_id` is required.
- `pc.cognition_version.project_id` is required.
- PC documents, proposals, relationships, evidence and write-operation records also use the Project scope.
- Object identity and singleton constraints are keyed within a Project; Product Profile and Product Vision are therefore currently modeled as per-Project singletons, not one Product-wide singleton.
- `crates/pm-application/src/pc/object.rs` resolves the tenant through `core.project` and upserts objects using `project_id`.

The PC-01B V1.2 design explicitly describes Project-level composite keys and Project-scoped isolation. It is the current PC design baseline, but it predates the Product aggregate introduced in the organization model and does not integrate `product_id` into PC persistence.

### 2.3 ProjC is Project-scoped

ProjC has its own schema and independent authority. Its core object types include:

- `repository`
- `tech_stack`
- `repository_module`

ProjC objects and relationships require `project_id`. The ProjC formal-chain migration defines an `implements` relationship from a ProjC `repository_module` to an external PC `feature_module`; the relationship's confirmation authority remains ProjC (`owner_domain='project_cognition'`).

This is the correct conceptual separation:

- PC Feature Module: product-semantic module/capability structure.
- ProjC Repository Module: technical module/component in a specific repository.

They must not be collapsed or renamed into one object type.

### 2.4 KB remains an independent knowledge domain

KB owns source-backed knowledge documents, revisions, memories and retrieval evidence. It does not own Product identity, Project identity or Product capability semantics.

The current KB design records a known implementation gap: Document and Memory still require a single `project_id`, although the intended ownership model includes Team-level shared assets. This issue is related to, but separate from, the Product Cognition scope decision.

### 2.5 Source references

All source links below are pinned to the AI-PM source baseline recorded in this document:

- [Product / Team / Product–Project model — migration 0038](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0038_org_model_phase1.sql)
- [Product membership — migration 0040](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0040_product_membership.sql)
- [Product–Project link withdrawal — migration 0047](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0047_product_link_withdraw.sql)
- [Product stable key — migration 0049](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0049_product_key.sql)
- [PC schema and object taxonomy — baseline migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [PC object upsert service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/object.rs)
- [Product application service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/product.rs)
- [ProjC domain service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/mod.rs)
- [ProjC bootstrap schema — migration 0025](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0025_projc_domain_bootstrap.sql)
- [ProjC formal relationships — migration 0026](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0026_projc_formal_chain.sql)
- [PC-01B V1.2 overview and decisions](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3/docs/architecture/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md)
- [PC-01B V1.2 core tables](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3/docs/architecture/product-cognition/pc-01b/pc-01b-02-core-tables-object-relationship-v1.1.md)

## 3. Target domain boundaries

| Concept | Owning domain | Scope | Responsibility |
|---|---|---|---|
| Product identity | Core Product (`core.product`) | Team / Tenant | Stable Product identity, key, membership and lifecycle |
| Product–Project membership | Core Product link | Product ↔ Project | Which Projects belong to or contribute to a Product |
| Product Cognition | PC | Product | Product profile, vision, domains, capabilities, feature modules, actors, scenarios, processes, rules and decisions |
| Project Cognition | ProjC | Project | Repository identity, technology stack, repository modules and technical evidence |
| Knowledge assets | KB | Team/Project association according to KB ownership policy | Reusable documents, memories, revisions and retrieval evidence |
| Project execution management | Project / Goal / Requirement / Task / WorkPackage / Milestone / Run / Delivery | Project or its own aggregate | Project planning, execution, delivery and acceptance |

Product identity and Product Cognition are related but not the same aggregate. `core.product` must not become a free-form capability document, and PC must not become a second Product identity table.

## 4. Recommended target relationship model

### 4.1 Product and Projects

- One Product may link to multiple Projects.
- A Project may be linked to more than one Product when a repository/project genuinely contributes to multiple products; the active link is explicit and auditable.
- A Product–Project link records association only. It does not prove that the Project implements any particular Product capability.
- The Idevance Product is intended to associate the five Projects listed in §1. Runner remains one Project with two platform repositories.

### 4.2 Product capabilities and implementation

The recommended semantic chain is:

```text
Product (core.product)
  └── Product Cognition (PC, product-scoped)
        ├── Product Vision
        ├── Business Domains
        ├── Business Capabilities
        ├── Product Feature Modules
        └── Product Features / Rules / Decisions
                  ▲
                  │ ProjC implements relationship with evidence
                  │
Project (core.project)
  └── ProjC (project-scoped)
        └── Repository
              └── Repository Modules
```

- A Product Capability belongs to PC, not ProjC.
- A Repository Module belongs to ProjC, not PC.
- A Product Feature Module is product-semantic structure; a Repository Module is code structure.
- One Product Capability may be realized by several Product Feature Modules and several Projects.
- One Project may contribute to several Product Capabilities.
- Each implementation link must identify the exact ProjC repository module, the PC target, the source revision/evidence and the relationship revision.
- The existing ProjC `implements` relationship is a useful starting point, but its target must resolve to a Product-scoped PC object rather than a duplicate Project-scoped PC object.

### 4.3 KB as evidence and knowledge service

KB may supply documents, memories and evidence to PC/ProjC. It does not decide whether a capability exists, whether a repository implements it, or whether a Product decision is approved. KB confirmation/publication remains governed by the KB lifecycle; PC approval/publication remains governed by PC.

## 5. Recommended architecture direction

**R1 — Reuse the existing Product aggregate.** Do not add another Product identity or a Product Registry in PC.

**R2 — Move Product-semantic PC authority to Product scope.** Product Profile/Vision and all Product capability objects should have one canonical Product identity. The target PC identity, revision, relationship, proposal and published-version model must be scoped to `product_id` (plus `tenant_id`), not copied once per linked Project.

**R3 — Keep ProjC Project-scoped.** ProjC continues to represent the technical facts of a particular Project and its repositories. Do not add Product semantics to ProjC.

**R4 — Use explicit cross-domain relationships.** PC describes intended Product semantics; ProjC describes observed technical implementation. The relationship between them must preserve endpoint identity, revision, source evidence, confirmation authority and lifecycle.

**R5 — Do not use an anchor Project as a workaround.** A synthetic or designated Project used only to host Product-wide PC would conflate Product and Project identity, distort Project reporting and create misleading Project Goal/Repository relationships.

**R6 — Separate ownership from collaboration access.** PC remains Product-owned and ProjC remains Project-owned, but ordinary human read/collaboration access follows the owning Team. Product Member and Project Member rows are not routine ACLs. Cross-domain references do not transfer semantic ownership or implementation-confirmation authority.

## 6. Governance implications requiring design closure

The current PC design uses Project-scoped authorization (Project Lead / authorized approver). A Product-scoped PC cannot simply keep that rule unchanged.

The target authorization model follows the Team-wide collaboration baseline:

- Any active human Team Member in the owning Team may read and collaborate on Product PC and ProjC without separate Product/Project membership grants.
- Any active human Team Member may approve/reject and publish ordinary Product PC changes; one confirmation is sufficient and author self-confirmation is allowed.
- AI/service principals may prepare drafts/proposals but cannot perform human confirmation or publication.
- Team Owner retains Team administration and protected-operation authority; Product Owner retains Product lifecycle responsibilities. Neither role creates a general knowledge-access boundary.
- Product/Project membership rows remain responsibility, assignment and lifecycle metadata, not ordinary read ACLs.
- Human Team-wide visibility does not widen Agent/Runner execution scope, which remains bound to explicit Project assignments.

**Governance decision update (2026-12-08):** The earlier PC-PROD-14A–14C Product-Member-only approval rule is superseded by the Team-wide baseline. Any active human member of the Product's owning Team may approve/reject and publish ordinary Product PC; one human confirmation is sufficient and author self-confirmation is allowed. Project Lead / Project Approver and Product Member status are not additional permission gates. AI/service principals remain barred from formal confirmation and publication. Product lifecycle constraints remain applicable. This records target policy only; no implementation is authorized. See [Product-scoped PC Governance and Approval V1](PC-PROD-GOVERNANCE-AND-APPROVAL-V1.md), [PC-PROD Context and Reference Contract V1](PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md) and [PC-PROD Consumer Impact Inventory V1](../audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md).

## 7. Alternatives considered

| Option | Description | Assessment |
|---|---|---|
| A. Product-scoped PC | Use `core.product` as identity; PC objects/revisions/versions are Product-scoped; ProjC remains Project-scoped | **Recommended** — matches Product Cognition semantics and supports cross-Project capability realization |
| B. Keep PC Project-scoped | Each linked Project owns its own Product Profile/Vision/Capability copies | Not recommended — duplicates Product truth, creates drift and makes one Product-wide decision ambiguous |
| C. Synthetic anchor Project | Store all Product PC objects under one designated Project and let other Projects reference it | Not recommended — confuses Product and Project identity and produces misleading project-level semantics |
| D. Markdown-only Product Cognition | Keep Product-wide cognition in Git documents while retaining project-scoped PC database objects | Temporary documentation bridge only — creates two different authority/retrieval paths unless explicitly designed as a transitional contract |

## 8. Open decisions

| ID | Decision | Recommendation | Status |
|---|---|---|---|
| PC-PROD-01 | Should PC's canonical scope be Product rather than Project? | Yes; Product-scoped PC (`product_id`), ProjC Project-scoped (`project_id`), KB independent | **APPROVED — Owner, 2026-12-08** |
| PC-PROD-02 | Who formally approves Product Cognition publication? | Any active human Team Member in the Product's owning Team; one confirmation, author may confirm | **TEAM-WIDE BASELINE 2026-12-08; supersedes PC-PROD-14A–14C** |
| PC-PROD-03 | Can one Project contribute to multiple Products? | Preserve the current many-to-many Product–Project association; require explicit links and evidence | **Current schema supports association; product policy pending** |
| PC-PROD-04 | Should Product Feature Module remain distinct from Repository Module? | Yes; keep PC and ProjC types distinct | **Recommended** |
| PC-PROD-05 | How should Product-level PC relate to Project Goal and project-specific Requirements? | Cross-domain references with explicit revision/evidence and no authority transfer | **Design pending** |
| PC-PROD-06 | What is the future ownership scope for shared KB Documents and Memories? | Separate KB decision; do not solve it by changing PC scope | **Out of scope for this decision** |

## 9. Non-goals and safety boundaries

This proposal does not:

- Change `core.product`, `core.product_project_link` or any existing Product lifecycle behavior.
- Change PC/ProjC migrations, API routes, application services or authorization checks.
- Create or modify live Product/Project rows or Product–Project links.
- Publish a PC cognition version or KB revision.
- Convert Project-scoped PC records into Product-scoped records.
- Change Task, WorkPackage, Milestone, Run, Delivery, Review or Acceptance semantics.
- Authorize implementation, migration, PR creation, merge, release or deployment.

Any implementation requires a separate approved design, exact migration plan, authorization review and Owner activation.

## 10. Next work

1. ~~Owner confirms or changes PC-PROD-01.~~ **Completed:** Owner approved Product-scoped PC (`product_id`), Project-scoped ProjC (`project_id`) and independent KB on 2026-12-08.
2. Reconcile PC-01B V1.2 with the existing Core Product aggregate and define the Product-scoped PC identity/revision/version model.
3. Close the remaining Product PC governance details: proposal-author self-approval, non-member delegated reviewers and exact Product lifecycle gates.
4. Close PC-PROD-15 context/reference policy: explicit Product context for PC operations, independent Product/Project access, no implicit multi-Product fan-out, ProjC-only resolution for project_cognition, Product-addressed events and association-only Product–Project links.
5. Define the PC↔ProjC relationship contract for multiple Projects implementing one Product capability.
6. Refresh `docs/cognition/product-cognition.md`, `docs/cognition/project-cognition.md` and the managed-project registry against the current Idevance repositories.
7. Only after those decisions, prepare implementation tasks and migration/API changes in AI-PM.



## 11. Owner decision log

### PC-PROD-01 — Canonical PC ownership scope

- **Decision:** APPROVED by Owner on 2026-12-08.
- **Decision:** Product Cognition's canonical ownership scope is `product_id`, referencing the existing `core.product` aggregate.
- **Boundary:** ProjC remains Project-scoped by `project_id`; KB remains an independent knowledge/evidence domain.
- **Rationale:** Product semantics must have one canonical identity across multiple associated Projects. A Project is an implementation/execution context, not the identity of the Product.
- **Approval limit:** This decision approves the domain ownership boundary only. It does not approve detailed table design, migration strategy, API changes, authorization policy, data conversion, publication or implementation.


### PC-PROD-13 — Historical PC migration design reopened

- **Decision:** Owner selected option B on 2026-12-08: reopen the historical migration question and prepare a migration plan before deciding whether to execute.
- **Scope:** Design/planning only. This does not supersede PC-01A §6.7, which remains effective until a separate explicit Owner approval.
- **Proposed strategy:** staged, provenance-preserving import into new Product-scoped candidate objects; preserve legacy Project-scoped records and Git history unchanged; resolve ambiguity and conflicts through human review; publish only through normal Product Cognition governance.
- **Not authorized:** runtime database inventory/access, DDL/DML, migration, backfill, dual-write, compatibility deployment, Product publication or consumer cutover.
- **Design artifact:** [PC-PROD Legacy Migration Plan V1](PC-PROD-LEGACY-MIGRATION-PLAN-V1.md).
- **Approval limit:** The Owner approved reconsideration and plan preparation only. The strategy itself is recommended, not approved for execution.


### PC-PROD-14A–14C — Product Cognition V1 approval authority

- **Historical decision:** APPROVED by Owner on 2026-12-08 under the earlier Product-Member-only policy.
- **Original rule:** Active human Product Members could approve/reject and publish; one human approval was sufficient.
- **Supersession:** The Team-wide collaboration baseline now allows any active human Team Member in the owning Team to confirm and publish ordinary Product PC, including self-confirmation.
- **Retained boundary:** AI/service principals cannot perform human confirmation. Product lifecycle and audit controls remain. No runtime permission change is authorized.


## 12. Owner direction update — Team-wide collaboration

The [Idevance AI Knowledge and Access Baseline V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md) is the governing target permission model.

- Team membership is the normal human collaboration boundary. Active human Team Members may read and collaborate across all Products and Projects owned by their Team.
- Product Member and Project Member rows are not required for ordinary read, cognition retrieval or knowledge collaboration.
- Product PC approval/publication is available to any active human Team Member in the owning Team. One confirmation is sufficient; author self-confirmation is allowed.
- AI/service principals cannot formally confirm or publish. Their retrieval and writes remain restricted to explicit execution scope and tool capability.
- Team Owner handles Team administration and protected operations; Product Owner retains Product lifecycle responsibilities. Ordinary knowledge access and confirmation are not role-gated between Team Owner and Team Member.
- Tenant and Team isolation remain mandatory. Cross-Team access is not implied by common Tenant membership.
- This supersedes the earlier Product-Member-only approval and read assumptions in PC-PROD-14/15. Current source remains Project-scoped and retains Project Lead/Approver gates; no runtime permission change is claimed.
