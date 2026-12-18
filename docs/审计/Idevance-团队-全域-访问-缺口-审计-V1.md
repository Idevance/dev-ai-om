# Idevance Team-wide Access Gap Audit V1

- Status: **Static source audit complete; target policy defined; implementation not authorized**
- Prepared: 2026-12-08
- Repository: Idevance/ai-pm
- Inspected source baseline: 1e85c77d75cf145838f1068f3c1850fe07261f3d
- Policy authority: [Idevance AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- Scope: Team / Product / Project / PC / ProjC / KB human access and formal knowledge confirmation
- Method: repository source, migrations and docs only; no live database or runtime inspection

## 1. Executive result

The current implementation is materially narrower than the Owner's desired low-friction collaboration model.

The recommended target is **Team-wide human collaboration**:
- Any human principal with a current Team Member row and active principal may read and ordinarily collaborate across the Team's Products, Projects, PC, ProjC and KB assets.
- Product Member and Project Member records remain useful for ownership, responsibility, assignment and reporting, but are not routine read ACLs or knowledge-confirmation prerequisites.
- One active human Team Member may confirm/publish ordinary PC, ProjC and KB knowledge; author self-confirmation is allowed.
- AI/Agent/Service principals may prepare drafts/proposals within their explicit execution scope, but cannot perform formal human confirmation.
- Team Owner retains Team administration and protected-operation authority; Team Owner and Team Member are peers for ordinary knowledge collaboration.
- Tenant and Team isolation remain mandatory. Agent execution does not inherit human Team-wide visibility.

**Important missing ownership link:** the inspected core.project schema has no team_id. core.product is Team-owned, but Project access is currently Project-member based. A Team-wide Project visibility model therefore needs an explicit Project-to-Team owner relation. Recommendation: add one owning team_id to each Project in the target model, rather than deriving ownership from Product–Project links or adding a complex shared-access ACL.

## 2. Source baseline and evidence

All source references below are pinned to the inspected commit, not a claim about a later uninspected revision.

### 2.1 Team and Product membership

- Migration 0038_org_model_phase1.sql creates core.team, core.team_member, core.product and core.product_project_link.
- core.team_member roles are owner and member; Team Owner and Team Member are the Team-level membership facts. `core.team_member` currently has separate FKs to Team and Tenant, not a composite `(tenant_id, team_id)` FK.
- `core.team` has a primary key on `id` but no `UNIQUE(tenant_id,id)` in migration 0038.
- `core.product` has required `team_id` and `tenant_id`, but its Team and Tenant are separate FKs; it has no composite `(tenant_id,id)` unique key or composite `(tenant_id,team_id)` FK to Team.
- `core.project` already has `UNIQUE(tenant_id,id)` in the squashed baseline, so this prerequisite is already satisfied for Project references.
- Migration 0040_product_membership.sql creates a separate core.product_member with owner / member; its migration comment explicitly says Team Member does not automatically become Product Member. The table also has separate Product/Tenant FKs, not a composite same-Tenant FK.
- core.product_project_link is many-to-many and stores tenant_id, but the inspected migration's individual foreign keys do not by themselves prove composite same-Tenant Product/Project ownership consistency. This must be rechecked across all constraints/triggers before implementation. It does not make Project ownership a Team-owned concept.
- Product application service comments state that Product creation is Team Owner-only; Product list/profile still restrict ordinary Team Members to Product Member rows. This is a direct gap against Team-wide read/collaboration. Target: any active human Team Member may create a Product and becomes its initial Product Owner; Product Owner/Member remain lifecycle/responsibility metadata, not routine read gates.

Source:
- [0038 organization model](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0038_org_model_phase1.sql)
- [0040 Product membership](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0040_product_membership.sql)
- [Product application service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/product.rs)

### 2.2 Project ownership and visibility

- The inspected core.project baseline columns include tenant_id, customer_id, code, name, status and revision/timestamps; there is no team_id. It already has `UNIQUE(tenant_id,id)`.
- `core.project_member` retains a legacy role CHECK that includes Agent role strings, but current bootstrap writes only the human owner row there and writes Agent execution assignments to `ai.project_agent_member`.
- apps/pm-api/src/support.rs::project_visible checks visibility by joining core.project to core.project_member; a same-Tenant person who is not a Project Member receives not-found semantics.
- crates/pm-application/src/project_member.rs requires a human target to be a member of a Team in the Tenant before granting Project membership. This validates eligibility to be granted; it does not automatically make all Team Members members of every Project.
- Consequently, Team membership is currently a prerequisite to be granted Project membership, but it is not itself the Project visibility rule.
- `bootstrap_inner` currently creates a Project from `tenant_id` without a Team context, inserts the caller as Project `owner`, and provisions Agent assignments separately. Target creation must require an explicit Team context and validate the creator's Team membership. Any Team Member may create; the creator remains the responsibility owner, not the read ACL.

Source:
- [0001 baseline project schema](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [Project visibility helper](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/support.rs)
- [Project member application service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_member.rs)

### 2.3 Product Cognition formal governance

- crates/pm-application/src/pc/mod.rs::ensure_formal_authorized first checks core.principal.kind='human'.
- It then delegates to ensure_governance_authorized(pool, project_id, principal_id).
- crates/pm-application/src/approver.rs::ensure_governance_authorized authorizes a Project Lead (core.project_member.role='owner') OR an active core.approver_grant row for the same Project.
- The helper is Project-scoped. It is incompatible with the approved target Product-scoped PC owner identity and with the new Team-wide human collaboration policy.
- PC proposal/approval/publication lifecycle and hash/CAS/locking protections exist and should be preserved while replacing only the access qualification.

Source:
- [PC formal authorization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/mod.rs)
- [Project approver authorization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/approver.rs)

### 2.4 Project Cognition formal governance

- crates/pm-application/src/projc/mod.rs::ensure_formal_authorized uses the same human-principal check plus Project Lead / Project Approver gate.
- This is consistent with the current Project-scoped ProjC owner model, but is too narrow for the target Team-wide human collaboration rule.
- ProjC must remain Project-owned; broad Team access changes who may read/confirm ordinary knowledge, not the semantic owner of ProjC assertions.

Source:
- [ProjC formal authorization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/mod.rs)

### 2.5 KB Document confirmation and read visibility

- apps/pm-api/src/kb_memory_api.rs::confirm_document_revision requires a Project query context and calls a scope helper that enforces Project visibility.
- crates/pm-application/src/kb_service/document.rs::confirm_revision requires auth_mode='interactive', a human principal, an active/writable Project, and a Document/Revision pair whose project_id matches the request.
- The current code comments explicitly say Project Member is required; Project Lead or Approver Grant is not required.
- Document list/detail are also Project-scoped and documented as Project Member-readable.
- Target policy is any active human Team Member of the owning Team, with no Project Member requirement and no second-person ceremony. The current implementation does not meet this target.

Source:
- [KB document API](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/kb_memory_api.rs)
- [KB document confirmation service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/document.rs)

### 2.6 KB Memory review

- apps/pm-api/src/knowledge_services.rs::k4_review_memory requires project_id and calls the shared guard, which requires Project visibility.
- The KB service port binds caller tenant, project and audit actor.
- crates/pm-application/src/kb_service/memory.rs::review requires a human principal, writable Project and CAS/current-pending-revision checks. It does not add a Project Lead / Approver Grant gate in the inspected service.
- Thus current memory review is human-only but still constrained by the route's Project Member visibility.
- Target Team-wide access should remove the Project Member prerequisite while preserving human-only review, CAS, pending-revision checks and audit.

Source:
- [KB/PC service routes and K4 review](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/knowledge_services.rs)
- [KB memory review service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/memory.rs)
- [KB service port](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/port.rs)

## 3. Gap matrix

| Area | Current source behavior | Target policy | Gap |
|---|---|---|---|
| Team membership | core.team_member is authoritative Team membership; Owner/Member | Both roles have equal ordinary collaboration | Small policy alignment |
| Product read | Product list/profile restrict Team Members to Product Member rows; Team Owner has broader list access | Owning-Team human member can read all Team Products | Remove Product Member as ordinary read gate |
| Product create | Team Owner-only; creator may nominate first Product Owner | Any active human Team Member can create; creator becomes initial Product Owner | Simplify Team Owner-only ceremony while retaining lifecycle owner |
| Product–Project link | Current P4-02 design requires Product-side and Project-side write authority intersection | Any active human Team Member of the shared owning Team can create/withdraw a same-Team association | Supersede dual-owner permission intersection; preserve same-Team integrity and association history |
| Project lifecycle | Close/delete/basic info changes are gated by linked Product Owner under DR-PA-05 | Team Owner for close/delete; any Team Member for ordinary name/description edits | Move Project lifecycle authority to its owning Team; Product link is not an authority edge |
| Project ownership | core.project has no team_id; visibility via Project Member | One owning Team; Team Members can read all its Projects | **Missing Team→Project ownership relation** |
| Tenant integrity | Team/Product/Link relations use separate single-column FKs; Project already has UNIQUE(tenant_id,id) | Composite FKs enforce Team/Product/Project/Link same-Tenant identity | Add Team/Product composite unique keys and composite FKs; reconcile existing violations first |
| Project read | core.project_member required | Owning-Team membership sufficient | Replace routine Project Member visibility gate |
| PC approval/publication | Human + Project Lead or Project Approver | Human Team Member; one confirmation; self-confirmation allowed | Replace Project-scoped A3 gate with owning-Team membership |
| ProjC approval/publication | Human + Project Lead or Project Approver | Human Team Member of owning Project Team; one confirmation | Replace Project-scoped A3 gate |
| KB Document read | Project Member via project_id | Human Team Member of owning Team | Requires Team ownership and visibility path |
| KB Document confirmation | Interactive human + Project Member + writable Project | Human Team Member; one confirmation, author may confirm | Replace Project Member gate; preserve human and lifecycle checks |
| KB Memory review | Human + Project-visible route + CAS | Human Team Member; one confirmation, author may confirm | Replace route Project visibility gate; preserve CAS |
| Agent/Service | Explicit project/client auth and capability gates | Remain explicitly Project-bound; no Team-wide inheritance | Preserve and test separation |
| Tenant/Team isolation | Tenant checks across domain rows; Team membership exists | Tenant and owning-Team boundaries | Add consistent Team ownership checks |

## 4. Recommended target access model

### 4.1 Team as the ordinary human collaboration boundary

- Every Project has exactly one owning Team in V1. The current Team schema has no Team lifecycle/status column; membership validity is represented by the current team_member row and principal.is_active.
- Every Product already has one owning Team, but current schema does not enforce `product.tenant_id = team.tenant_id` with a composite FK.
- PC inherits its Product's Team access boundary.
- ProjC inherits its Project's Team access boundary.
- KB Source/Document/Memory target Team ownership; Project associations are usage/provenance, not ACLs.
- Active human Team Members can read and ordinarily collaborate across all Products and Projects owned by that Team.
- Team Owner and Team Member have equal ordinary knowledge collaboration and confirmation rights.
- Product Member and Project Member records remain for responsibility, assignment, reporting and aggregate-specific lifecycle semantics, not ordinary read ACLs.

**Project-Team ownership recommendation:** add a required team_id to core.project (with same-Tenant composite integrity) as the canonical owning Team. The current project schema has no such field. Existing Projects need a one-time ownership reconciliation before backfill: use linked Products only when all linked Product owners resolve to the same Team; otherwise do not guess and require an explicit Owner mapping. Do not infer Project ownership from whichever Product link happens to be traversed. A Product–Project link remains a business association and does not itself grant access. Cross-Team sharing is out of V1; it can be added later only for a demonstrated need.

### 4.2 Ordinary knowledge confirmation

- Any active human Team Member in the owning Team may approve/reject and publish ordinary PC changes.
- Any active human Team Member in the owning Team may confirm ProjC revisions/publications, KB Document Revisions and review KB Memories.
- One human confirmation is sufficient.
- The same human may author and confirm a proposal; no second-person approval is required in V1.
- No Product-specific approver grant, Project approver grant, delegated reviewer grant or quorum is required for these ordinary knowledge actions.
- Preserve immutable decision facts, actor/time/reason, source revision/hash, optimistic concurrency/CAS, transaction locks, lifecycle gates and audit.

### 4.3 AI and Agent boundary

- AI/Agent/Service may draft, analyze and submit candidate proposals within explicitly assigned execution scope.
- AI/Agent/Service cannot perform formal human confirmation, publish as a human or forge a human interaction context.
- A human Team Member's broad visibility does not transfer to an Agent. Agent/Runner access remains bound to explicit Project assignment, device binding and tool capabilities.
- Service identities must not be used to widen retrieval beyond the authenticated human's Team/tenant context.

### 4.4 Protected operations

Keep a small protected surface:
- Team membership/ownership administration.
- Tenant/Team ownership transfer and tenant deletion.
- Credentials, secrets, integration/security configuration.
- External sharing and destructive/irreversible operations.

Do not add object-level ACLs, per-document grants, per-edge permissions or per-Project approver grants to solve ordinary collaboration.

## 5. Implementation sequence recommendation

1. **Ownership foundation:** define Project owning Team (core.project.team_id), same-Tenant composite keys/FKs for Team/Product/Project/Link, and a one-time mapping/backfill plan. Determine how project creation, transfer and archive interact with Team ownership. A read-only mapping query has been prepared at [PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql](PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql); it has not been run.
2. **Shared authorization helper:** establish one Team membership check for active human access, based on core.team_member plus active principal and tenant/Team ownership validation. Do not rely on stale token role claims.
3. **Human read paths:** update Project visibility, Project lists, PC/ProjC reads, KB document/memory reads and cross-domain retrieval to use owning-Team membership.
4. **Formal knowledge paths:** update PC approval/publication, ProjC approval/publication, KB document confirmation and memory review to use the same Team human gate. Preserve human-only interaction, lifecycle and concurrency controls.
5. **Agent isolation:** prove Agent/Runner retrieval and writes remain limited to explicit Project assignment, even though human Team Members can see all Team Projects.
6. **UI simplification:** remove routine Product/Project membership prompts from ordinary human knowledge navigation; keep membership views for ownership/responsibility.
7. **Regression and security tests:** Team Member reads another Project in same Team; outsider in same Tenant but different Team cannot read; inactive principal or missing/revoked Team Member row denied; Agent cannot inherit Team visibility; cross-Tenant reference denied; any Team Member can confirm; AI cannot confirm; author self-confirm works; CAS/race protections remain.

## 6. Newly verified implementation details

- `core.project` already has `UNIQUE(tenant_id,id)` in `migrations/0001_baseline.sql`; do not add a duplicate constraint.
- `core.team` and `core.product` currently lack `UNIQUE(tenant_id,id)` composite anchors.
- `core.product` uses separate FKs for `team_id` and `tenant_id`; `core.team_member` similarly uses separate Team/Tenant FKs.
- `core.product_project_link` uses separate Product/Project/Tenant FKs. Migration 0047 records active-link history through `withdrawn_at`; dry-run ownership evidence must ignore withdrawn rows.
- Product listing/profile is currently narrower than the Team-wide policy: Product Members only for ordinary Team Members; Team Owner has a broader list path. This must be changed along with Project visibility.
- `bootstrap_inner` accepts `tenant_id`, not `team_id`; it writes the caller as Project owner and uses `ai.project_agent_member` for Agent assignments. The new Team owner must be explicit at creation time.
- P4-02 previously froze a dual-sided Product Owner/Project Owner permission intersection for link changes. The new Team-wide collaboration direction supersedes that authorization rule for ordinary same-Team association changes; keep same-Team validation, active-link lifecycle, immutable history and audit.
- Existing Project close/delete and basic-info update guards use Product Owners of linked Products (`is_project_lifecycle_manager`). Target: Team Owner is the protected Project lifecycle authority; any Team Member may edit ordinary Project metadata. A Product–Project link must not transfer Project lifecycle authority.

## 7. Non-goals and limits

- This is a static source audit and target policy proposal. No live database was queried.
- No migration, backfill, schema change, API/code change, runtime permission change or deployment is authorized by this audit. The SQL report is prepared but not executed.
- The inspected source SHA is the pinned baseline for all findings. Re-inspect the default branch before implementation.
- This audit does not define cross-Team sharing. V1 is one owning Team per Project and Product.
- Product lifecycle ownership remains distinct from ordinary PC knowledge confirmation.
