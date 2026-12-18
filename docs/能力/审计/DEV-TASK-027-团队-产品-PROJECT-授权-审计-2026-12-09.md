# DEV-TASK-027 Team / Product / Project Ownership and Authorization Boundary Audit

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Source baseline: [Idevance/ai-pm 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: Team/Product/Project schema, membership, association lifecycle, API/service authorization and current implementation versus accepted P4-ORG / P4-PA decisions.
- Status: **Bounded static audit complete. A material accepted-decision / implementation mismatch remains in Project human membership and access.**
- Change scope: dev-ai-om documentation only; no source, migration, database, test, PR or runtime changes.

## 1. Executive findings

1. **Team and Product are separate aggregates in the current source.** core.team/team_member were introduced in migration 0038; core.product belongs to a Team; core.product_member is a separate Product membership table from migration 0040. Team Member does not automatically become Product Member (DR-PA-01 superseded the earlier DR-ORG-03 rule).
2. **Product↔Project link history is implemented.** Migration 0047 adds withdrawn_by/withdrawn_at and an active-row partial unique index; unlink is a soft withdrawal, not physical deletion. Link creation checks same-tenant Project, Product status normal and Team Owner OR Product Owner authority. This matches the post-DR-ORG-04 union rule; the earlier P4-02 dual-side intersection rule was superseded.
3. **The most important mismatch: DR-PA-04 is ACCEPTED, but the source still treats core.project_member owner/member as active human Project roles and access grants.** Migration 0041 retains the owner/member CHECK; bootstrap still inserts the creator as Project owner; the Project Members REST API still grants/revokes/transfers human Project membership; and require_project_visible / require_project_member continue to use those rows as the Project visibility/authorization source.
4. **This also conflicts with the explicit OPEN-6 boundary.** DR-PA-04 says no Project-only human membership and leaves shared-Project access qualification unresolved/fail-closed. The current source instead authorizes a human solely because a core.project_member row exists; it does not derive Project access from Product membership and active ProductProject links. This is not a completed Product-based access model.
5. **Team Owner management shortcut remains in Project membership service paths.** DR-PA-04 explicitly left the Team Owner shortcut's future disposition unresolved; project_member::is_manager still treats Team Owner as a Project membership manager and the old Project Member API remains available.
6. **Team/Product tenant consistency is only partially enforced in the database.** Individual FKs exist, but several rows do not use composite FKs binding tenant_id to the parent Team/Product/Project. Normal service paths derive and check tenant scope; direct SQL can create mismatched tenant/parent combinations.
7. **Some owner/lifecycle invariants are application-only.** Team and Product last-Owner protection, one-Team-per-Tenant, Product lifecycle transitions, and link withdrawal actor/time consistency are not fully enforced by database constraints/triggers.

## 2. Current Team / Product schema

### 2.1 Team and Team membership

Migration 0038 creates:
- core.team with PK(id), tenant_id FK, name/description.
- core.team_member with PK(team_id,principal_id), role CHECK {owner,member}, separate FKs to Team, Principal and Tenant.
- No UNIQUE(team_id,tenant_id) or composite FK binding team_member.tenant_id to the tenant_id of its referenced Team.
- No UNIQUE(team.tenant_id). The service enforces one Team per Tenant by locking the Tenant row and rejecting an existing Team; the DB does not independently enforce this 1:1 service policy.
- granted_by is not FK-bound to a Principal.

create_team locks core.tenant, checks no Team exists, inserts Team + first Owner membership + activates Principal + audit in one transaction. The concurrency path is serialized by the Tenant row lock, but direct SQL can create a second Team for the same Tenant because no unique constraint exists.

Team membership mutation uses a single transaction: lock Team, lock caller/target membership rows, count Owners, apply pure policy, cascade-revoke Project membership rows on removal and audit. The last Owner rule is service-enforced, not a DB constraint or trigger.

### 2.2 Product and Product membership

Migration 0038 creates core.product with PK(id), team_id FK, tenant_id FK and Product identity fields. It does not add a composite FK binding (team_id,tenant_id) to a Team key.

Migration 0040 creates core.product_member with PK(product_id,principal_id), role CHECK {owner,member}, separate FKs to Product, Principal and Tenant. It does not composite-bind product_member.tenant_id to the Tenant of its Product. granted_by is not FK-bound to a Principal.

DR-PA-01 (2026-11-20) explicitly supersedes DR-ORG-03's former “Team Member automatically gets all Products” rule:
- Product membership is managed inside the Product.
- Team Member is not automatically a Product Member.
- Product roles are only Owner/Member.
- Product Member has ordinary Product business-management and decision rights; Product Owner holds lifecycle authority, with Team Owner recovery/appointment powers as separately defined.
- Product Owner leaving Team does not automatically revoke ordinary Product membership (OPEN-1 / current behavior).

Product last-Owner protection, Owner succession and Team Owner recovery appointment are enforced in product.rs under Product-row locking and transaction rules; the DB only enforces membership PK and role CHECK.

### 2.3 Product lifecycle and Product↔Project link

- Migration 0040 initially defined status {active,abandoned}; migration 0044 supersedes this with {normal,suspended,resuming,archived}.
- Product lifecycle transitions are validated in product.rs; the DB CHECK constrains allowed values but does not enforce the transition graph or actor authorization.
- Migration 0038 initially used UNIQUE(product_id,project_id); migration 0047 replaces this with partial UNIQUE(product_id,project_id) WHERE withdrawn_at IS NULL.
- product_project_link has PK(id) and separate FKs to Product, Project and Tenant. It has no composite FK proving that Product and Project belong to the row's tenant.
- created_by and withdrawn_by are not FK-bound to Principal; there is no CHECK requiring withdrawn_by and withdrawn_at to be set/cleared together.
- create_product_link validates Project tenant equals Product tenant, requires Product status normal, then permits Team Owner OR Product Owner. end_product_link uses the same Team Owner OR Product Owner authority and writes withdrawn_at/withdrawn_by + audit in one transaction.
- The source's union authorization matches the post-DR-ORG-04 model. Do not apply the superseded P4-02 dual-side intersection formula.

## 3. Accepted Project access decisions versus current implementation

### 3.1 Accepted decisions that govern the source baseline

P4-PA DR-PA-04 (2026-11-20, ACCEPTED) explicitly decides:
- No human Project Owner/Admin/Member roles and no independent human Project permission system.
- No Project-only human membership grant mechanism.
- Human values owner/member in core.project_member.role are to be removed.
- The old Project Owner/Admin derivation is abolished.
- Agent function values move to ai.project_agent_member / Agent Registry; the old Project Member table must not remain the human authorization source.
- Product Member ordinary Project operations are the intended business participation path, but exact shared-Project access qualification is OPEN-6 and must remain fail-closed until defined.

P4-PA DR-PA-05 (ACCEPTED) separately decides:
- Project Closed remains a distinct lifecycle from Product Abandoned.
- Close/reopen authority is any valid Product Owner connected through an active ProductProject link.
- Ordinary knowledge reads are based on effective Project business access, not Product Membership as a KB ACL. The exact access boundary remains subject to OPEN-6.
- Product Membership is not, by itself, a KB ACL.

### 3.2 Current source contradicts DR-PA-04 / OPEN-6

| Surface | Accepted decision | Current pinned implementation | Assessment |
|---|---|---|---|
| Migration role vocabulary | Remove human owner/member values from Project member domain | 0041_agent_registry.sql explicitly keeps CHECK {owner,member} on core.project_member.role | Direct mismatch |
| Project bootstrap | Do not create a human Project Owner row | bootstrap.rs still inserts the real caller as core.project_member(role='owner') | Direct mismatch |
| Project membership API | No Project-only human grant/revoke/transfer | apps/pm-api/src/project_members.rs still exposes GET/POST members, DELETE member and owner-transfer; service accepts human principals and writes owner/member | Direct mismatch |
| Project visibility | OPEN-6 unresolved; do not use a legacy Project-only ACL as the substitute | support::project_visible / require_project_visible authorizes by core.project_member row | Direct mismatch; old authorization remains live |
| Application/MCP member check | No Project human role authorization source | pm-application::authz::require_project_member checks core.project_member; MCP caller and devenv bindings/checks depend on it | Direct mismatch |
| Retrieval | Effective Project business access boundary not yet approved; fail-closed | retrieval::validator independently checks core.project_member | Direct mismatch |
| Product → Project access | Exact shared Project eligibility remains OPEN-6 | Product membership is not consulted by require_project_visible / require_project_member; a Product Member without a legacy Project row is not recognized by these gates | Product-based access not implemented |
| Team Owner Project management | DR-PA-04 left the old Team Owner shortcut for separate disposition | project_member::is_manager and project_member.rs still treat Team Owner as a manager for Project Member operations | Unresolved decision still embodied in active code |
| Close/reopen | Any valid linked Product Owner | archive::is_project_lifecycle_manager and project_lifecycle routes use Product Owner + active Link | Aligned with DR-PA-05 |

The mismatch is not limited to a stale UI or unused table: require_project_visible is called by a broad set of REST modules (Tasks, Plans, Runs, Retrieval, Requirements, Cognition, Artifacts, Feeds, Execution, Reviews, Outbox operations and others). require_project_member is also used by MCP caller authorization and devenv binding/check paths. The old Project membership model is therefore an active authorization dependency.

### 3.3 Product Owner close/reopen implementation

The project_lifecycle API does not use the old Project Owner row for close/reopen. It calls archive::is_project_lifecycle_manager, whose intended source is an active ProductProject link + Product Owner membership. This is aligned with DR-PA-05. However ordinary Project visibility/read/write paths still use the legacy project_member gate; the lifecycle fix does not close the broader access-model mismatch.

## 4. Cross-tenant integrity and authorization guard matrix

| ID | Finding | Current protection | Severity / next gate |
|---|---|---|---|
| ORG-DB-01 | Team membership row tenant_id not bound to referenced Team tenant_id | Service derives tenant from Team; separate FKs only | P2; add composite key/FK or prove DB-only writes are prohibited |
| ORG-DB-02 | Product row tenant_id not bound to Team tenant_id | create_product reads tenant from locked Team | P2; composite key/FK candidate |
| ORG-DB-03 | Product membership tenant_id not bound to Product tenant_id | apply_member_change reads Product tenant and inserts it | P2; composite key/FK candidate |
| ORG-DB-04 | ProductProjectLink tenant_id not bound to both Product and Project | create_product_link verifies same tenant before insert | P1/P2; composite FKs should be considered before KB/Product extraction |
| ORG-DB-05 | One Team per Tenant is service-only | create_team locks Tenant and checks no Team exists | P2; add UNIQUE(tenant_id) if 1:1 is a durable invariant |
| ORG-DB-06 | Link withdrawn_by/created_by lack Principal FKs and withdrawal actor/time pairing CHECK | service writes both values atomically | P2; DB integrity gap |
| ORG-AUTH-01 | Project human membership and Project-only grant remain active despite DR-PA-04 ACCEPTED | 0041 + bootstrap + REST API + authz/support gates all still use owner/member rows | **P1; architecture acceptance blocker** |
| ORG-AUTH-02 | Product Member → shared Project access qualification is not implemented; OPEN-6 remains unresolved | Legacy project_member remains the only general Project visibility predicate | **P1; keep OPEN-6 fail-closed; do not infer Product Member read rights** |
| ORG-AUTH-03 | Team Owner shortcut remains in Project Member management while its fate is unresolved | project_member::is_manager checks Team Owner | P2; must be explicitly reconciled before removing legacy API |
| ORG-AUTH-04 | Team/Product last Owner rules and Product lifecycle transition graph are application-only | locked service transactions and DB role/status CHECKs | P2; adversarial direct-SQL/parallel mutation tests needed |

## 5. Recommended closure sequence

1. Treat ORG-AUTH-01/02 as a decision-to-implementation closure gate. Do not expand Product Member visibility or KB access by inference; OPEN-6 must be explicitly resolved first.
2. Inventory all current core.project_member readers/writers, including REST, MCP, retrieval, command center, task/run reads, Product Project views, approver checks, visualization, and Project lifecycle/owner shortcuts.
3. Reconcile DR-PA-04 against the active implementation. The intended target cannot be represented as “remove owner/member” while bootstrap, API and every Project visibility gate still rely on those values.
4. Define a single Project access qualification service only after OPEN-6 is decided. It must distinguish access qualification, operation authorization and object lifecycle gates; Product Membership is not a KB ACL.
5. Add tenant-composite FKs / unique constraints and adversarial tests for Team, Product, ProductMember, ProjectLink and invitation rows in a separately authorized implementation task.
6. Preserve ProductProjectLink soft-withdraw history; do not replace it with physical deletion.

No implementation is authorized by this audit. The report does not resolve OPEN-6 or grant permission to modify the access model.

## 6. Evidence links

Pinned to AI-PM 1e85c77d75cf145838f1068f3c1850fe07261f3d:

- [Team / Product / Link schema migration 0038](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0038_org_model_phase1.sql)
- [Team invitation migration 0039](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0039_org_model_phase2.sql)
- [Product membership migration 0040](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0040_product_membership.sql)
- [Agent Registry migration 0041](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0041_agent_registry.sql)
- [Product lifecycle / task-product migration 0044](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0044_run_start_gates.sql)
- [Product link soft-withdraw migration 0047](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0047_product_link_withdraw.sql)
- [Team onboarding and membership](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/team_onboarding.rs)
- [Team membership transaction implementation](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-infrastructure/src/repo_team_members.rs)
- [Product and ProductMember services](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/product.rs)
- [Project membership application service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_member.rs)
- [Project membership REST API](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/project_members.rs)
- [Project visibility gate](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/support.rs)
- [MCP / application Project membership guard](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/authz.rs)
- [Project bootstrap](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/bootstrap.rs)
- [Project lifecycle routes](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/project_lifecycle.rs)
- [P4-PA accepted decisions DR-PA-01…06](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/architecture/phase4/P4-PA-修订决策记录-v1.0.md)

No runtime tests were run. These findings are static source/decision alignment results; independent review and OPEN-6 resolution remain required.
