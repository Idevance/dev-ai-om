# Product-owned WorkPackage 领域与持久化修订候选 V0.3

- Date: 2026-12-24
- Status: **DRAFT — NEEDS REVISION after V0.3 targeted independent review; NOT OWNER-ACCEPTED**
- Supersedes: V0.2 as the current review candidate; V0.1/V0.2 remain historical review artifacts.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Prior review: [DEV-REVIEW-140 V0.2 review report](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.1.md) — PASS WITH CONDITIONS, applies to V0.2 only.
- Source baseline: `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26` (rechecked as latest commit on 2026-12-24)
- V0.3 independent review: [DEV-REVIEW-140 V0.2 report](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.2.md) — **NEEDS REVISION** (Critical 0 / Major 5 / Minor 4 / Observation 3).
- Authorization: governance design and read-only audit only. No source, SQL, DDL, migration, backfill, API, Figma, merge, release or deployment work is authorized.

## 1. Owner-confirmed domain principles

The following are confirmed by the Owner in the 2026-12-24 conversation:

1. **WorkPackage belongs to Product**, not Project. It is a durable Product-level outcome aggregate.
2. One WorkPackage may organize Tasks whose execution contexts are different Projects.
3. A Project may exist independently and does not need to be associated with any Product.
4. Product–Project association remains N:M: a Product may have multiple Projects, and a Project may serve multiple Products.
5. A Task may be Project-owned or Product-owned. Task business ownership is not a User, Assignee or Delivery Owner.
6. Task persistence must distinguish business ownership from execution context by adding two mutually exclusive owner fields:
   - `owner_project_id`: Project business owner;
   - `owner_product_id`: Product business owner.
   Exactly one of these two fields is populated for each Task.
7. Existing `project_id` is retained as the Task's **execution context**, not repurposed as its business owner. It may be null for a Product-owned Task.
8. A Product-owned Task is allowed to exist and be managed without any Project execution context.
9. Keep 1.0 Alpha simple; do not add a generic shared-execution graph or duplicate Task lifecycle.

The following terms remain distinct:

| Concept | Meaning |
|---|---|
| Task business owner | Exactly one Product or Project, represented by the two owner fields |
| Task execution context | Optional Project in which the Task is carried out, represented by existing `project_id` |
| Task assignee | User/Agent responsible for carrying out the Task |
| WorkPackage Delivery Owner | Person/role accountable for Product-level outcome delivery |
| Task Product beneficiary | Product receiving business benefit, represented by existing `task_product` relation |

## 2. Revised Task ownership and execution model

### 2.1 Conceptual fields

| Field | Role | Nullability / invariant |
|---|---|---|
| `owner_project_id` | Project business owner | Nullable; exactly one of owner fields must be non-null |
| `owner_product_id` | Product business owner | Nullable; exactly one of owner fields must be non-null |
| `project_id` | Project execution context | Nullable; may be null for Product-owned Task |

The owner fields are not aliases for `project_id`. Queries by business ownership become direct and explicit:

```sql
-- Tasks owned by a Project
SELECT * FROM delivery.task
WHERE tenant_id = :tenant_id
  AND owner_project_id = :project_id;

-- Tasks owned by a Product
SELECT * FROM delivery.task
WHERE tenant_id = :tenant_id
  AND owner_product_id = :product_id;
```

The XOR constraint is a target invariant:

```sql
CHECK (
  (owner_project_id IS NOT NULL AND owner_product_id IS NULL)
  OR
  (owner_project_id IS NULL AND owner_product_id IS NOT NULL)
)
```

This check expresses only exclusive ownership. Tenant-safe composite foreign keys and referenced unique anchors must also be specified in the physical blueprint.

### 2.2 Supported Task shapes

| Shape | `owner_project_id` | `owner_product_id` | `project_id` execution context | Status |
|---|---:|---:|---:|---|
| Independent Project Task | Project A | NULL | Project A (default/current Project-owned execution) | Supported |
| Product-native Task | NULL | Product P | NULL | Supported; Owner-confirmed |
| Product Task executed in a Project | NULL | Product P | Project X | Supported; execution context does not change ownership |

A Product-owned Task with a Project execution context does not become Project-owned. Conversely, a Project-owned Task does not become Product-owned merely because it has a `task_product` beneficiary link or its Project is associated with a Product.

**Compatibility rule for Project-owned Tasks:** the default execution context remains the owning Project, preserving the existing Project-centric creation/execution behavior. The physical/API contract must state whether this is a mandatory equality (`project_id = owner_project_id`) or a default with explicitly supported alternate context. V0.3 recommends equality for 1.0 Alpha unless a verified existing use case requires otherwise; this is a technical recommendation, not an additional Owner decision.

**Product-owned Task with Project context:** V0.3 does not infer Product ownership from the execution Project. When such a Task is organized by a Product-owned WorkPackage, the WorkPackage membership operation must validate the required Product–Project association and beneficiary relationship independently. Whether every Product-owned Task with any Project context must always have an active Product–Project link, even when not assigned to a WorkPackage, is left as an explicit review question rather than silently imposed as a global rule.

### 2.3 What `task_product` continues to mean

`task_product` remains a separate Task→Product business-beneficiary relation. It is not:

- Task business ownership;
- Task execution context;
- Product–Project association;
- WorkPackage–Task Primary assignment.

A Task may have multiple Product beneficiaries regardless of whether its unique business owner is a Project or Product. The owner fields do not implicitly create or delete `task_product` rows. Beneficiary link lifecycle and authorization remain independently auditable.

The V0.2 recommended Primary WorkPackage policy said that a Primary WorkPackage's Product must be an active `task_product` beneficiary. Retain this as a candidate integrity rule for both Project-owned and Product-owned Tasks until independent review explicitly accepts or revises it. For a Product-owned Task whose owner Product is the WorkPackage Product, reviewers must assess whether requiring a duplicate explicit beneficiary link is intentional and useful or whether owner identity should satisfy this one membership predicate. Do not silently collapse the two relations.

## 3. WorkPackage membership under the revised model

WorkPackage remains Product-owned. Its Primary Task assignment must be able to organize:

- a Project-owned Task executing in Project X, where X is effectively associated with the WorkPackage Product;
- a Product-owned Task with no Project execution context;
- a Product-owned Task executing in Project X, subject to the independently reviewed association and source-provenance rules.

The Task's owner fields are immutable business ownership identity for the Task lifecycle unless an explicit owner-transfer operation is designed. Assigning a Task to a WorkPackage does not rewrite either owner field or its `project_id`.

### 3.1 Candidate Primary assignment rules

Keep the V0.2 1.0 Alpha recommendation provisionally:

- A newly created delivery Task has exactly one Primary WorkPackage globally.
- No shared-execution relation is introduced in 1.0 Alpha.
- Administrative / legacy Tasks may remain unassigned under explicit classification and reason rules.
- The Primary WorkPackage belongs to a Product.
- For a Task with a non-null execution `project_id`, the Product–Project association is checked where required by the WorkPackage membership contract.
- The Task's active `task_product` beneficiary link to the WorkPackage Product is checked independently unless the review resolves the Product-owner/beneficiary overlap described in §2.3.
- For a Product-owned Task with null `project_id`, no Product–Project link is required merely to make the Task exist. Product ownership itself supplies the owner scope; the Task can still be organized by a WorkPackage of that same Product, subject to the final beneficiary rule.

The globally unique Primary invariant must no longer depend on a non-null Task `project_id`. Its target uniqueness is based on tenant + Task identity, not tenant + Project + Task. The exact FK/unique-anchor design must handle nullable execution context and preserve tenant isolation.

### 3.2 Product Task read sets

Product execution views should classify rather than flatten:

1. **Product-owned Tasks**: `owner_product_id = Product`; includes Product-native Tasks and Product-owned Tasks with Project execution context.
2. **Primary delivery Tasks owned elsewhere**: Project-owned Tasks (or other Product-owned Tasks) assigned to this Product's WorkPackages.
3. **Other beneficiary Tasks**: active `task_product` links to this Product, but not Primary-assigned to its WorkPackages.
4. **Unassigned legacy/admin Tasks**: explicit classifications only; never infer ownership from Project association.

A Task may appear in more than one read classification when the semantics genuinely differ (for example, owned by Product P and also a beneficiary of Product Q). The API must expose classification/reason explicitly to avoid double-counting. WorkPackage outcome evaluation continues to consume its own criterion evidence and evaluation snapshot; Task completion is not substituted for outcome evidence.

## 4. Product / Project / Task relation matrix

| Relation | Cardinality | Purpose | Does not imply |
|---|---|---|---|
| Task → Project owner (`owner_project_id`) | Exactly one owner branch | Business ownership | Product beneficiary |
| Task → Product owner (`owner_product_id`) | Exactly one owner branch | Business ownership | Project execution context |
| Task → Project execution (`project_id`) | Zero or one | Execution/provenance context | Project business ownership |
| Product ↔ Project (`core.product_project_link`) | N:M, independently withdrawable | Product composition / Project context eligibility | Task ownership |
| Task ↔ Product (`task_product`) | N:M beneficiary links | Business benefit / Product read set | Task ownership or WP assignment |
| Product WorkPackage ↔ Task | At most one Primary per Task (candidate) | Product outcome organization | Task reparenting |

A Project without any Product association remains valid. A Task owned by that Project remains valid. A Product-owned Task without Project context remains valid. These cases must not be blocked by a global requirement that every Project or Task be linked to a Product.

## 5. Authorization and lifecycle implications

- Project-owned Task access follows the Project owner scope and existing Project authorization rules.
- Product-owned Task access follows the Product owner scope; it must not require a Project membership merely because a Product Task has no Project context.
- If a Product-owned Task has an execution Project, authorization must separately cover Product ownership and the requested Project execution context. IV-ACCESS-001 applies only to its stated Product-member + effective Product–Project association context; it is not blanket access to unrelated Project data.
- WorkPackage operations use Product authorization and validate every external Project/source context they actually touch.
- Product–Project withdrawal blocks new WorkPackage membership operations that rely on that association; it does not delete the Task, change its owner, erase its execution provenance or silently re-home it.
- A Project can be withdrawn from one Product while remaining associated with another Product. This must not rewrite Tasks owned by the Project or Tasks merely executed there.
- Product Task owner transfer, Project Task owner transfer, and changing execution `project_id` are separate lifecycle operations. V0.3 does not introduce any of these APIs; their authorization, history and concurrency behavior must be specified before implementation.
- Tenant isolation must be enforced on owner FKs, execution context FK, WorkPackage membership, beneficiary links and read predicates.

## 6. Persistence and API compatibility requirements

V0.3 is conceptual and does not prescribe executable DDL. The successor physical blueprint must:

1. Add `owner_project_id` and `owner_product_id` to Task with exactly-one-owner enforcement and tenant-safe composite FKs.
2. Preserve `project_id` as nullable execution context; audit every current NOT NULL, FK, unique index, query, API request and event assumption before relaxing it.
3. Preserve the existing Task identity independent of Project context. Any current unique keys such as `(project_id,id)` must be reviewed; Primary assignment and Task lookup must not require non-null `project_id`.
4. Add explicit owner-scope indexes for common Product and Project Task queries, considering tenant-leading indexes and query plans.
5. Define create/update/read API contracts for all three supported Task shapes. Project-nested Task creation remains valid; Product-native Task creation must not invent a Project ID.
6. Audit Task planning, run gates, runner dispatch, execution events, task-product endpoints, Task acceptance, WorkPackage traceability, defect triage and every consumer of `task.project_id`.
7. Define whether Project-owned Task `project_id` must equal `owner_project_id` in 1.0 Alpha, and whether a Product-owned Task's non-null execution Project must be actively associated with its owner Product outside WorkPackage operations.
8. Preserve historical `task_product` beneficiary semantics and do not backfill it from owner fields without an explicit reviewed rule.
9. Make Product and Project owner reads explicit and tenant-safe; do not use a generic OR predicate that bypasses source-specific authorization.
10. Update the Product Task read set to classify Product-owned, Primary delivery, beneficiary and legacy/admin rows without double-counting.
11. Reconcile all WorkPackage-related persistence references, including the review-discovered `delivery.defect_ref` reference table (migration 0073), and explicitly enumerate all current tables before the next physical blueprint.
12. Preserve WorkPackage IDs/revisions, Task IDs, execution provenance, Git projection identities, evidence/evaluation/acceptance/audit history and typed traceability references.

### 6.1 Required query semantics

The direct owner columns simplify the common query path:

- Project-owned Task listing filters `owner_project_id`.
- Product-owned Task listing filters `owner_product_id`.
- Product execution view adds separately classified Primary assignments and beneficiary links; it must not treat every Task from every associated Project as Product-owned.
- Project execution view filters execution `project_id`, which can include Tasks owned by a Product.
- Task detail authorization checks the owner scope and, when requested data requires it, the execution-context scope.

The API must name these query modes explicitly; a single `project_id` filter must not ambiguously mean owner and execution context.

## 7. V0.2 independent review conditions carried forward

The V0.2 review verdict remains **PASS WITH CONDITIONS for V0.2 only**. It does not automatically approve V0.3. The following conditions remain mandatory inputs to the next physical blueprint and targeted re-review:

- **C-1 — Complete persistence inventory:** explicitly enumerate the 21 tables from 0068/0070/0071/0072 plus `delivery.defect_ref` from 0073 (the 22nd identified WP reference table), reflect 0074 Milestone acceptance additions, and name application consumers `task_plan.rs`, `work_package_traceability.rs`, `defect_triage.rs`.
- **C-2 — Authorization:** define concrete Product-owned WorkPackage and Task owner-scope predicates, IV-ACCESS-001 interaction, Team-wide TrustedHuman visibility interaction, tenant isolation and non-disclosing 404 behavior.
- **C-3 — Withdrawal/assignment concurrency:** define one consistent lock order and transaction boundary for Product–Project withdrawal, Task–Product beneficiary withdrawal and Primary assignment; eliminate TOCTOU races.
- **C-4 — Expand/contract sequence:** specify exact dependency order, dual-write/read windows, idempotent backfill, dual-read checksums, rollback and observability.
- **C-5 — Product Git document projection:** decide Product namespace/identity, generalized owner-scope ledger and lock strategy; keep historical Project document pointers immutable.
- **Evidence contract drift:** reconcile migration 0070's existing evidence identity fields with DEV-PLAN-004 V0.4 opaque-key/receipt contract before schema freeze.

## 8. Complete WorkPackage persistence inventory requirement

The prior independent review established 21 tables across 0068/0070/0071/0072 and separately identified `delivery.defect_ref` from 0073 as an additional WorkPackage reference table. Therefore the successor blueprint must enumerate at least these 22 objects and explain each ownership/provenance treatment; it must also include the 0074 changes to Milestone acceptance. No 18-table or 21-table shorthand is sufficient as a complete inventory. The table-by-table DDL, exact anchors, lock order and migration order remain for DEV-PLAN-004 V0.5 or successor and independent review.

## 9. Open questions for independent review (not silently decided)

1. Should Project-owned Task `project_id` be constrained equal to `owner_project_id` for 1.0 Alpha, or is there an evidenced need for a different execution Project?
2. For Product-owned Task with a non-null execution Project, is an active Product–Project association required globally, or only when WorkPackage membership/authorized Product operations depend on it?
3. When a Product-owned Task is assigned to a WorkPackage of the same Product, should owner identity satisfy the Primary WorkPackage Product beneficiary predicate, or must an explicit `task_product` row still exist?
4. Does Task owner transfer need to be modeled in 1.0 Alpha, or can owner fields be immutable after creation with controlled replacement/deprecation for legacy rows?
5. Which API surface creates Product-native Tasks without a Project context, and how do run/runner planning operations handle such Tasks before a concrete execution context is selected?

These are technical/API/persistence questions for independent review. They do not undo the Owner-confirmed core domain facts in §1.

## 10. Legacy migration and rollout discipline

- Do not infer Task owner from current Product–Project associations or `task_product` beneficiaries. Neither proves original business ownership.
- Existing Project-scoped Tasks should be mapped to `owner_project_id = existing project_id` only after verifying that the historical `project_id` represented ownership in the current Task model; preserve the old execution context in `project_id`. This is a proposed mapping rule requiring source/data proof and Owner-approved migration rules.
- Product-owned legacy Task mapping requires explicit authoritative evidence; ambiguous rows require human confirmation.
- Product-native Task creation is additive. Existing Project Task APIs remain compatible during rollout.
- No destructive cascade, ID rewrite, silent re-home, guessed Product ownership or implicit beneficiary-link creation.
- Expand/contract, dual-read, dual-write and rollback details must satisfy C-3/C-4 before implementation.
- No DDL, backfill, migration number reservation or runtime change is authorized by this document.

## 11. Authorization and implementation gates

This V0.3 candidate is not Owner-accepted and authorizes no implementation. The V0.2 review result does not transfer to V0.3. Required next steps are independent review of this revised model, resolution of the open technical questions, Owner acceptance of the resulting version, and a separate explicit implementation Task/activation.

**Prohibited until separately authorized:** ai-pm source/test writes; SQL/DDL/migration changes; database writes/backfill; API/wire/runtime changes; Figma edits; merge, release or deployment.

## 12. Revision history

- V0.1: initial Product-owned WorkPackage design candidate.
- V0.2: refined cross-Project WorkPackage membership, Primary Task recommendation, Product–Project/task_product integrity, evidence and Git projection requirements; independently reviewed PASS WITH CONDITIONS.
- V0.3: Owner-confirmed Task ownership split into mutually exclusive Project/Product owner fields; existing `project_id` retained as optional execution context; Product-native Task without Project context explicitly supported; V0.2 review conditions carried forward and new technical questions exposed for targeted independent review.


## 13. V0.3 independent review disposition

The targeted independent review completed on 2026-12-24 with verdict **NEEDS REVISION**. The Owner-confirmed domain principles remain intact; the candidate is not yet ready for Owner Acceptance.

Major findings:
- M-01: nullable execution context is not supported end-to-end by current Task authorization and execution paths;
- M-02: current WorkPackage–Task relation cannot represent cross-Project or Product-native Tasks;
- M-03: current `task_product.project_id NOT NULL` conflicts with Product-native Tasks without Project context;
- M-04: Product owner authorization predicates and endpoint matrix are not concrete;
- M-05: planning, dependencies, repository/baseline/AI-role binding and Ready/run contracts remain Project-bound.

See [independent review report V0.2](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.2.md) for source evidence, Minor findings and remediation requirements. The next design revision should be V0.4; V0.3 remains historical. No implementation is authorized.
