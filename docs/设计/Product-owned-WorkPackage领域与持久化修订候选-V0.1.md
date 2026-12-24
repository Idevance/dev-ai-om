# Product-owned WorkPackage 领域与持久化修订候选 V0.1

- Date: 2026-12-24
- Status: **DRAFT — OWNER PRINCIPLE CONFIRMED; TECHNICAL DESIGN PENDING AUDIT / INDEPENDENT REVIEW**
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Governance issue: [dev-ai-om#52](https://github.com/Idevance/dev-ai-om/issues/52)
- Related Product-centric IA: [DEV-TASK-139 candidate](Product-centric前端信息架构-设计候选-V0.1.md)
- This document does not authorize implementation, DDL, API changes, backfill, merge, release or deployment.

## 1. Owner-confirmed domain principles

On 2026-12-24, the Owner explicitly confirmed:

1. **WorkPackage belongs to Product, not Project.**
2. **One WorkPackage may include Tasks from multiple Projects.**
3. **Task retains its own Project execution context.** Linking a Task to a WorkPackage does not move or re-parent that Task.
4. WorkPackage is the durable Product-level outcome aggregate; Project is an execution/engineering context.

Example: "change password" is one Product outcome. Frontend, User Service and Token Service may be separate Projects. Their respective Tasks are coordinated by one WorkPackage and collectively contribute to its outcome criteria and evidence.

## 2. Conceptual target (not yet physical schema)

```
Product
  └── WorkPackages
        ├── outcome / scope / delivery owner / revisions
        ├── outcome criteria / evidence / evaluation
        ├── Requirement links
        ├── WorkPackage decomposition (same Product)
        ├── Milestone contribution links (scope to be decided)
        └── Primary Tasks
              ├── Task A — Project Frontend
              ├── Task B — Project User Service
              └── Task C — Project Token Service

Project
  └── Tasks (execution context remains Project-owned)
```

A Product may have many WorkPackages. A WorkPackage may have many Tasks across Projects. A delivery Task has one Primary WorkPackage by the existing domain direction; administrative and historical exceptions remain explicitly classified. The exact Product–Task read semantics and coexistence with `task_product` require audit.

## 3. Existing approved baseline and shipped implementation (must not be rewritten retroactively)

- DEV-DECISION-003 describes WorkPackage as a distinct Delivery aggregate, but its implementation-boundary recommendation currently says "project scope".
- DEV-PLAN-002 V1.1 is an Owner-approved implementation design baseline whose WorkPackage tables and relation constraints are project-scoped.
- DEV-PLAN-006 extends the physical model for evidence/evaluation and acceptance.
- DEV-TASK-075 completed the initial implementation; ai-pm PR #68 was merged as `c878e013` according to the governance record.
- The current source audit has already found `project_id` in WorkPackage tables, composite foreign keys, project-local code uniqueness, application service parameters, projection/evaluation/traceability operations and REST authorization/context helpers.

These are historical facts about the existing baseline. The Owner's new Product ownership decision requires a versioned amendment and compatibility plan; it does not change the meaning of past commits or records.

## 4. Relationship and integrity questions to close

| Relationship | Target direction | Required analysis |
|---|---|---|
| Product → WorkPackage | Product owns WorkPackage | Product FK, tenant boundary, Product-local code uniqueness, lifecycle and authorization |
| WorkPackage → Task | WorkPackage coordinates primary Tasks across Projects | Ensure every Task's Project is validly associated with the WorkPackage's Product; define behavior when association is removed |
| Project → Task | Task retains Project execution context | No change to Task ownership/assignment semantics |
| Product ↔ Project | Existing association | Determine cardinality (including one Project linked to multiple Products), effective dates and revocation semantics |
| WorkPackage ↔ Requirement | Product-level realization | Confirm Requirement owner scope and cross-Product links; pin exact Requirement revision |
| WorkPackage ↔ WorkPackage | Product-local decomposition DAG | Reject cross-Product edges, self-edge and cycles |
| WorkPackage ↔ Milestone | Contribution to checkpoint | Determine Milestone owner scope; do not assume current Project-scoped Milestone can be shared across Projects |
| Evidence → WorkPackage outcome | Evidence can originate from different Projects/services | Preserve provenance and source authorization; prevent cross-tenant or unauthorized content leakage |
| WorkPackage → WorkObjectEntry | Optional registry projection | Registry remains non-authoritative and must not hold WorkPackage state |

## 5. Product–Project association is a critical invariant

A cross-Project WorkPackage does not imply unrestricted access to every Project in a Product. The design must distinguish:
- Product membership and Product-owned WorkPackage access;
- Task's execution Project;
- a currently valid Product–Project association;
- explicit authority to inspect or operate on a Task in that Project;
- evidence references whose source may have separate authorization.

**Existing accepted baseline: Product–Project is N:M.** One Project may serve multiple Products; independent Projects are also legal (P4-02 frozen design V1.0; migration 0038). Therefore a WorkPackage's Product cannot be inferred from its Project. A Task may also serve multiple Products through the separate `task_product` business-beneficiary relation. The target model must resolve whether a shared Task can have only one primary Product WorkPackage or needs an explicit shared-execution relation. If a Product–Project association is withdrawn, the system must define whether existing WorkPackage/Task links are retained as historical facts, become blocked, or require a controlled re-home; never cascade-delete delivery history.

## 6. Product Task semantics and `task_product`

Current Product Task reads are described as active explicit `task_product` links. This relation is not automatically equivalent to:
- Product–Project association;
- WorkPackage ownership;
- WorkPackage–Task primary assignment.

The audit must decide whether:
1. `task_product` remains an explicit Product index/read projection;
2. Product Task membership becomes derived from Product-owned WorkPackages plus explicitly classified Product-level administrative Tasks;
3. a compatibility period supports both with consistency checks;
4. legacy Product-linked Tasks without WorkPackage assignment remain visible without inventing a WorkPackage.

No choice is frozen in V0.1. Product Execution must not silently broaden to every Task in every associated Project.

## 7. Persistence and migration candidate constraints

The technical design must compare alternatives rather than assume a simple column rename:

- Product FK on the WorkPackage aggregate root;
- Product scope on all authoritative WorkPackage child tables and typed relationship tables;
- cross-Project Task references validated through Task.project_id + effective Product–Project association;
- Product-local code uniqueness and revision identity;
- Requirement/Milestone scope compatibility;
- document Git path/key uniqueness and projection ownership;
- evidence provenance and source access checks;
- audit/outbox/event keys and replay semantics;
- REST path and application service context changes;
- legacy project-scoped API compatibility and client rollout.

**No-guess backfill:** a WorkPackage's Product cannot be inferred from its Project if that Project can be associated with multiple Products. Even if a Project currently has one Product association, migration must record the evidence and define whether historical association is sufficient. Ambiguous records remain in a compatibility/legacy state until explicitly resolved; do not arbitrarily assign them.

Preserve all existing WorkPackage IDs, revisions, criteria, evidence, evaluations, acceptance records, audit history and document provenance. Destructive down migrations are out of scope.

## 8. Password-change acceptance scenario

One Product-owned WorkPackage: "Secure password change end-to-end".

| Project | Example Task | Evidence / outcome contribution |
|---|---|---|
| Frontend | Build password-change interaction and client-side validation | User can securely submit a change request; errors are handled |
| User Service | Verify caller and update password credential | Credential update is committed and audited |
| Token Service | Revoke or invalidate sessions/tokens after password change | Previously issued credentials are rejected under the defined revocation model |

WorkPackage completion is derived from the required outcome criteria and evidence across all three Tasks. Completion is not inferred from all Tasks merely reaching a generic "done" status.

Security note: a JWT is normally immutable after issuance. A service cannot rewrite a previously issued JWT's expiry claim in-place; early invalidation requires a server-enforced mechanism such as session/token versioning, revocation state, or short-lived access tokens plus refresh-token/session revocation. The exact security design belongs to the relevant implementation contract and is not frozen by this WorkPackage model.

## 9. Required source audit

Pin exact ai-pm HEAD and inspect:
- migrations 0068–0072 and all WorkPackage-related constraints/indexes;
- WorkPackage create/revise/evidence/evaluate/reopen/traceability application services;
- all REST routes, path parameters, `wp_project_id` resolution, caller authorization and query predicates;
- Task primary WorkPackage assignment and Task `project_id` constraints;
- Product–Project association schema and write/read lifecycle;
- `task_product` relation schema, Product Task endpoint and authorization;
- Requirement and Milestone table scopes and relationship FKs;
- Git document projection, WorkObjectEntry registration, audit/outbox/event references;
- tests for cross-tenant, cross-project, authorization, association revocation, concurrency and idempotency.

The candidate must cite exact commits, paths, line ranges or migration names. Search excerpts alone are not sufficient proof for final schema claims.

## 10. Open Owner decisions after technical audit

The following must be returned to the Owner with concrete alternatives and consequences; do not guess:
1. Product–Project N:M is already accepted and implemented. Given this, may a Task that serves multiple Products via `task_product` have a Primary WorkPackage in only one Product, or is an explicit shared-execution relationship required?
2. What is the authoritative Product Task set: explicit `task_product`, WorkPackage primary Tasks, or a controlled combination? How do Product-specific Task acceptance and WorkPackage outcome evaluation coexist?
3. Are Requirements Product-owned, Team-owned, or allowed to be shared across Products?
4. Are Milestones Product-owned, Project-owned, or independently scoped? Can one Milestone accept contributions from multiple Projects?
5. What is the policy for a Product–Project association being removed while active/completed WorkPackages still reference Tasks in that Project?
6. Which legacy WorkPackages can be migrated automatically with sufficient evidence, and which require human confirmation?

## 11. Non-goals and authorization

No source code, SQL, DDL, migration, database writes/backfill, REST/MCP/wire contract, runtime, Figma, merge, release or deployment changes are authorized. A later implementation Task requires a separately accepted design and explicit Owner activation.


## 12. Initial exact-head source findings (partial)

Audited `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26`:

- `migrations/0068_work_package_domain.sql` blob `3366d72c485e7e1bf4960cff69f20b70c35a2d63`: WorkPackage root, revisions, criteria, Requirement/Milestone relations, decomposition, Task assignment and responsibility all use `project_id`; the Task assignment FK and WorkPackage FK share the same project key.
- `migrations/0070_work_package_evidence_evaluation.sql` blob `452286a06d59cbc639045ee091ee1d271114e8c1`: evidence/invalidation/evaluation are project-scoped.
- `migrations/0071_work_package_milestone_acceptance.sql` blob `04f4fe2e4b8ed236c87c22f0d81df71895b55d11`: Milestone acceptance is also project-scoped.
- `migrations/0072_work_package_traceability.sql` blob `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529`: criterion traceability references are project-scoped.
- `crates/pm-application/src/work_package.rs` blob `143f7e13620d4843dfa0f279854f0b9f61182e5d`: application operations take `project_id`; WorkPackage view exposes `project_id`; primary Task assignment is keyed by project.
- `crates/pm-application/src/work_package_projection.rs` blob `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1`: Git projection writes are coordinated in project context.
- `crates/pm-application/src/work_package_evaluation.rs` blob `573cb83e601387375599c96c53e6f86696daa7c9`: evidence/evaluation operations take project context.
- `apps/pm-api/src/pm_work_packages.rs` blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`: create route is project-nested; all operations resolve the WorkPackage's project and require project visibility; assigning a Task from another Project is explicitly rejected.

**Interim conclusion:** the merged DEV-TASK-075 shape enforces Project-local WorkPackages and same-Project Tasks in schema and service/API code. Cross-Project membership requires a versioned domain/persistence/API/auth compatibility design, not a front-end-only change.

This audit is partial. Product–Project association cardinality, `task_product`, Requirement/Milestone scope, migration 0069, tests and data backfill remain open; no final schema choice is made here.


## 13. Additional exact-head Product relationship findings

Audited `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26`:

- `migrations/0038_org_model_phase1.sql` blob `2c02b885dcaa2437b038c453e1dc238985e31837`: Product–Project link is an association table; no one-to-one restriction.
- `migrations/0047_product_link_withdraw.sql` blob `0307fc96b553151bdeb91098cd2f03927f988121`: active Product–Project links are unique per pair and withdrawal is historical/soft.
- Frozen `P4-02-product-project-relationship-design-v1.0.md` blob `9bedbccf06f3233af29df5eda5218d057de8d0f9`: accepted Product–Project cardinality is N:M; a Project may serve multiple Products.
- `migrations/0044_run_start_gates.sql` blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6`: `delivery.task_product` is a separate Task→Product business-beneficiary association, with `scope` and withdrawal history.
- `crates/pm-application/src/task_products.rs` blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`: service documentation explicitly says the relation means which Products a Task serves, distinct from technical Product dependency gates.
- `apps/pm-api/src/task_products.rs` blob `31f8a5dba9ee795b29ed3c631ea685fe5cf38328`: Task Product links are Task-scoped API resources and access is first checked against the Task's Project.

**New compatibility issue:** one Task may serve multiple Products, while the existing WorkPackage domain rule defaults to one Primary WorkPackage per Task. A Product-owned WorkPackage design must state whether a shared Task's Primary WorkPackage is unique across all Products or whether a separately typed shared execution link is needed. Product-specific Task acceptance and WorkPackage outcome evaluation are separate concepts and must not be conflated.


## 13. Approved-plan and document-adapter reconciliation (2026-12-24)

The existing approved and proposed design layers do not yet implement the Product-owned scope:

- DEV-PLAN-002 V1.1 remains the Owner-approved Project-scoped persistence baseline. It must be amended through a new version; historical V1.1 and DEV-TASK-075 records remain accurate.
- DEV-PLAN-006 V0.2 approves the 14→18-table evidence/evaluation extension, not a change from Project ownership to Product ownership.
- DEV-PLAN-003 V0.3 is a proposed technical integration package, not executable DDL or authority to change aggregate ownership.
- The current WorkPackage Git projection is Project-context keyed. Migration 0069 only extends `ai.project_document.doc_type` to accept `work-package` and the knowledge-write command allowlist to accept `bind_work_package_projection`; it does not establish Product-level document ownership.

### Candidate compatibility constraints

1. Preserve Product–Project as N:M. A WorkPackage may include Tasks only from Projects with an effective association to its owning Product, unless an explicit, separately authorized exception is designed.
2. Keep Task's `project_id` unchanged. Cross-Project WorkPackage membership must use a relation whose integrity checks both the WorkPackage Product and the Task Project's effective Product association.
3. Do not conflate three independent relations: Product–Project association, Task–Product business-beneficiary (`task_product`), and WorkPackage–Task Primary assignment.
4. Keep the current one-Primary-WorkPackage-per-delivery-Task invariant as the compatibility default until a deliberate Owner decision changes it. A Task serving multiple Products may therefore have Product links beyond the Product that owns its Primary WorkPackage; whether other Products need a typed non-primary execution/contribution link remains open.
5. Requirement and Milestone are currently Project-scoped in the shipped schema. Product ownership of WorkPackage does not automatically make those aggregates Product-owned. Cross-Project realization/contribution needs explicit target identity, scope, authorization and revision pinning; do not use a loose UUID or infer owner Product from Project.
6. Evidence remains immutable and source-provenance-bound. Product membership alone must not grant access to another Project's KB/PC/ProjC or other evidence source.
7. Product document projection requires a stable Product-scoped key/path and concurrency boundary while retaining old Project-scoped document references for history. Migration 0069 is not a substitute for this design.
8. Product–Project withdrawal must not cascade-delete Tasks, WorkPackages, evidence or history. The candidate direction is to retain historical links and block/flag new execution or require a controlled re-home; exact state transitions remain for review.
9. Legacy Project-owned WorkPackages must not be assigned to a Product merely because their Project is linked to one. Where the Project has multiple Product links, mapping is ambiguous and requires explicit human confirmation. Even a single currently linked Product is not sufficient proof of historical ownership unless effective-time evidence supports it.

### Remaining decisions before V0.2

- Shared Task semantics across Products while preserving the Primary assignment invariant.
- Product Task read-set reconciliation across `task_product`, Primary WorkPackage membership and explicitly classified legacy/admin Tasks.
- Requirement and Milestone ownership/reference model.
- Cross-Project evidence authorization and provenance contract.
- Product document adapter/path and migration behavior.
- Legacy mapping cohorts, temporal Product–Project history, controlled re-home and rollback.
- Exact current ai-pm HEAD re-audit and test/route coverage.

This section records compatibility constraints and candidate directions only. It does not freeze the unresolved choices or authorize implementation.
