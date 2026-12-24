# Product-owned WorkPackage 领域与持久化修订候选 V0.4

- Date: 2026-12-24
- Status: **DRAFT — NEEDS REVISION AFTER TARGETED INDEPENDENT REVIEW; NOT OWNER-ACCEPTED**
- Supersedes: V0.3 as the current candidate; V0.1–V0.3 remain historical review artifacts.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Prior review: [V0.3 targeted independent review](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.2.md) — NEEDS REVISION.
- Source baseline inherited from V0.3: Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26. This is a historical pinned audit baseline, not asserted to be the current HEAD; reviewer must recheck current ai-pm HEAD and affected source.
- Authorization: governance documentation and read-only review only. No ai-pm source, SQL, DDL, migration, backfill, API, test, Figma, merge, release or deployment work is authorized.

## 1. Owner-confirmed domain principles (unchanged)

1. WorkPackage belongs to Product and is a durable Product-level outcome aggregate.
2. One WorkPackage may organize Tasks with different Project execution contexts.
3. A Project may exist independently without any Product association. Product–Project remains N:M.
4. Task has exactly one business owner: Project or Product. It is not a User, Assignee or Delivery Owner.
5. Task records this ownership with mutually exclusive owner_project_id and owner_product_id; exactly one is non-null.
6. Existing project_id remains the optional Project execution context. A Product-owned Task may have no Project context.
7. A Product-owned Task may be managed as a Product-native Task before it has an execution Project.
8. task_product remains conceptually distinct from Task ownership and WorkPackage membership; it represents additional/explicit Product beneficiary relationships and must not be silently inferred from Project association.
9. Keep 1.0 Alpha simple; do not introduce a generic shared-execution graph or duplicate Task lifecycle.

| Concept | Meaning |
|---|---|
| Task business owner | Exactly one Product or Project, via owner fields |
| Task execution context | Optional Project in which the Task is executed, via project_id |
| Task assignee | User/Agent carrying out the Task |
| WorkPackage Delivery Owner | Person/role accountable for Product outcome delivery |
| Task Product beneficiary | Product benefiting from the Task, via the beneficiary relation policy below |

## 2. V0.4 minimal lifecycle boundary

### 2.1 Product-native Task lifecycle

V0.4 recommends a deliberately small two-stage model, not a second Task state machine:

- **Product-managed / unbound:** Task has owner_product_id, owner_project_id IS NULL, and project_id IS NULL. It can be created, edited, assigned an Assignee, linked to a Product-owned WorkPackage, and shown in Product execution views. It is not eligible for the existing Project-scoped Ready/Run pipeline.
- **Execution-context bound:** the same Task remains Product-owned but receives a non-null project_id referencing an active Project associated with its owner Product. It can then use the existing Project-scoped planning and execution facilities, subject to the Project execution gates. Binding does not change Task owner or WorkPackage identity.

This is an implementation-compatibility recommendation for independent review, not an additional Owner-confirmed domain principle.

### 2.2 1.0 Alpha constraints proposed for review

1. A Product-native Task may be created without a Project.
2. A Product-native Task may be assigned to a WorkPackage of its owner Product before Project binding.
3. A Product-native Task cannot enter Ready/Run while project_id IS NULL; UI/API must return a typed actionable precondition, not a generic 404.
4. Binding selects one active Project–Product association belonging to the Task's owner Product. The binding is audited and does not change owner_product_id.
5. Once execution has started, changing or clearing the execution Project is prohibited in 1.0 Alpha. Before first run, correction may be allowed only through an explicit audited operation; no silent update.
6. Project-owned Task uses owner_project_id = project_id in 1.0 Alpha. A distinct execution Project for a Project-owned Task is not supported absent a proven use case and a separate Owner decision.
7. Product-owned Task with a Project context must use a Project actively associated with its owner Product for binding and Product WorkPackage membership. A Project may still exist independently and Project-owned Tasks need no Product association.
8. No Product-level TaskPlan aggregate is introduced in 1.0 Alpha. Product-native Tasks are directly managed as Task records; existing TaskPlan materialization remains Project-scoped and creates Project-owned Tasks.
9. Repository, implementation baseline, AI role version and other Project execution configuration become mandatory only when binding/entering the existing execution pipeline, not merely when a Product-native Task is created.

### 2.3 Explicit lifecycle transitions

| Transition | Owner fields | project_id | 1.0 Alpha policy |
|---|---|---|---|
| Create Project Task | Project owner set | Same Project | Existing Project-nested creation remains supported |
| Create Product-native Task | Product owner set | NULL | Supported |
| Bind Product Task to Project | Unchanged | NULL → associated Project | Explicit, authorized, audited |
| Start execution | Unchanged | Must be non-null | Existing Project run gates apply |
| Rebind after execution started | Unchanged | Change prohibited | Requires future design |
| Change Task business owner | Would change owner fields | Unchanged | Prohibited in 1.0 Alpha; create replacement Task and preserve traceability if needed |

No Task status names are added here. The candidate only defines execution eligibility as a precondition over the existing lifecycle.

## 3. WorkPackage–Task membership and Primary policy

WorkPackage remains Product-owned. Membership does not rewrite Task owner or execution context.

### 3.1 Candidate membership predicate

A Task may be assigned as the Primary Task of a Product P WorkPackage when:

- the Task and WorkPackage belong to the same tenant;
- the Task has no existing Primary WorkPackage (global uniqueness per Task);
- and one of the following owner/beneficiary cases holds:
  - **Product-owned Task:** owner_product_id = P; ownership itself satisfies the Primary membership's Product-scope predicate. A duplicate task_product row for P is not required solely to repeat the same ownership fact.
  - **Project-owned Task:** Task has an active task_product beneficiary link to P, and its execution Project is actively associated with P.
- for a Product-owned Task with a bound execution Project, that Project must be actively associated with P.
- for a Product-native Task with no execution Project, no Product–Project link is required merely for Task existence or WorkPackage membership.

This keeps owner and beneficiary semantics distinct: Product ownership satisfies the membership predicate only for the same Product; task_product remains the explicit relation for additional beneficiary Products and for Project-owned Tasks benefiting a Product.

### 3.2 Global Primary invariant

Retain the V0.2/V0.3 1.0 Alpha recommendation:

- at most one Primary WorkPackage per Task globally, independent of project_id;
- no shared-execution relation in 1.0 Alpha;
- a Task serving other Products uses beneficiary links, not additional Primary WorkPackages;
- if another Product needs a separately accountable outcome, create a distinct Task under the appropriate owner and connect it through explicit dependency/traceability rules.

The physical design must enforce uniqueness using tenant + stable Task identity, not a nullable Project key. It must preserve tenant-safe referential integrity.

### 3.3 Product execution read set

Expose separate classifications, with stable reason codes:

1. **Owned:** owner_product_id = P.
2. **Primary delivery:** Task is Primary-assigned to a WorkPackage owned by P but Task owner is not P.
3. **Beneficiary:** active explicit beneficiary link to P, not already represented as a Primary delivery row for the same view.
4. **Legacy/unassigned:** explicitly classified historical or administrative Task; never inferred from current Product–Project association.

A Task can have more than one relationship to P, but the API should return one Task identity with a set of relationship classifications rather than duplicate Task rows. WorkPackage outcome evaluation remains based on WorkPackage criteria/evidence/evaluation snapshots, not Task completion counts.

## 4. task_product beneficiary contract

The current task_product schema is Project-scoped and its project_id is NOT NULL. This conflicts with Product-native Tasks that have no Project context.

V0.4 recommends:

1. Keep task_product as the explicit Task→additional-beneficiary Product relation; do not redefine it as Task owner or WorkPackage membership.
2. For a Product-owned Task, the owner Product is an intrinsic beneficiary fact and does not require a duplicate task_product row for that same Product.
3. Additional beneficiary Products continue to require explicit task_product rows.
4. For a Product-native Task with no execution Project, beneficiary rows must not invent a Project ID. The physical relation should reference tenant + stable Task ID and Product ID; its Project provenance becomes nullable and records the execution Project at link creation only when one exists.
5. For historical rows, preserve existing Project provenance and withdrawal history. Do not rewrite or infer beneficiary rows from Task owner fields.
6. Adding/withdrawing a beneficiary remains independently authorized and audited. For Product-owned Task with no Project, authorize against Task owner Product and beneficiary Product; when a Project provenance/context is present, additionally enforce the required execution-context boundary.
7. Tenant-safe FKs and immutable provenance are required. A nullable provenance field is not itself an authorization grant.

The independent reviewer must verify that this approach can be introduced without weakening existing run-gate or acceptance semantics that currently consume task_product.

## 5. Authorization matrix (candidate)

All predicates are tenant-scoped, fail closed and must avoid disclosing the existence of unauthorized Tasks (non-disclosing 404 where the existing API contract requires it). The matrix separates owner authorization from execution-context authorization.

| Operation | Project-owned Task | Product-owned, no Project | Product-owned, with Project |
|---|---|---|---|
| List/detail business data | Owner Project visibility | Owner Product membership/authority | Owner Product membership/authority |
| Edit Task business fields | Owner Project write authority | Owner Product write authority | Owner Product write authority |
| Assign/change Assignee | Owner-scope write authority | Owner Product write authority | Owner Product write authority; execution-sensitive changes also check Project |
| WorkPackage membership | Product WP authority + explicit beneficiary link to WP Product + active Project–Product link | Same owner Product as WP; no Project link needed | Same owner Product as WP + active Project–Product link |
| Add/withdraw other Product beneficiary | Task owner authority + beneficiary Product authority | Task owner Product authority + beneficiary Product authority | Same, plus execution-context checks where operation touches Project data |
| Read/write Project execution artifacts | Owner Project authority | Not available until bound | Project execution authority for the specific artifact/operation |
| Ready/Run | Existing Project gates | Denied with actionable “execution Project required” precondition | Owner authority + Project execution authority + existing run gates |
| Read WorkPackage outcome/evidence | Product WP authority plus source-specific evidence authorization | Same | Same; Project membership is not bypassed by Product membership |

Additional rules:

- IV-ACCESS-001 applies only to Product member access to a Project effectively associated with that Product; it is not blanket permission for unrelated Project data.
- Team-wide TrustedHuman visibility must be evaluated as a separate explicit policy input; it must not be conflated with Product ownership or Project membership.
- A Product owner grant does not automatically grant access to a bound Project's repositories, baselines, KB/PC/ProjC sources or unrelated Project records.
- WorkPackage operations must authorize both the Product aggregate and every external source they read or mutate.
- Authorization helpers and API route-by-route predicates are implementation deliverables and remain unimplemented.

## 6. Planning, dependency and execution compatibility

### 6.1 Planning

- Existing Project TaskPlan remains Project-scoped and continues to materialize Project-owned Tasks with owner_project_id = project_id and project_id = owner_project_id.
- Product-native Task creation/editing is a direct Product-scoped Task operation; no Product TaskPlan or second planning aggregate is added in 1.0 Alpha.
- A Product-native Task may be organized by a Product WorkPackage while unbound.
- Project-specific planning artifacts are attached only after an execution Project is selected.

### 6.2 Dependencies

- Dependency endpoints identify Tasks by stable tenant-scoped Task identity, not by assuming equal Project IDs.
- V0.4 recommends allowing a dependency between Tasks in different execution Projects within the same tenant, because a Product outcome may span Projects. Each endpoint must be independently authorized and the edge must preserve each Task's owner and execution provenance.
- Dependency cycles and ordering semantics remain the existing domain contract; cross-Project support must not weaken cycle detection.
- A dependency on an unbound Product-native Task may be recorded, but execution scheduling must not treat it as runnable until its required execution context is bound.
- If current dependency persistence cannot safely support global Task identity in 1.0 Alpha, the reviewer must identify the smallest safe restriction and its product consequence rather than silently claiming cross-Project support.

### 6.3 Ready / Run gate

A Task is eligible for the existing execution pipeline only when:

- project_id is non-null and references a valid Project in the same tenant;
- owner/execution compatibility holds (Project-owned: equality; Product-owned: active Product–Project association);
- the caller has owner-scope authority and the required Project execution authority;
- required repository, implementation baseline, AI role version and other existing Project gates are satisfied;
- dependencies and required inputs are satisfied.

A Product-native Task with no Project remains a valid managed Task and WorkPackage member, but is not runnable. This is an explicit Alpha boundary, not an invalid/incomplete Task record.

## 7. Product-native Task identity, code, audit and registry

1. Task identity remains stable and tenant-scoped, independent of Project execution context.
2. Task code uniqueness should be scoped by tenant + owner kind + owner ID + normalized code. This supports independent Project and Product namespaces without requiring a fake Project.
3. Existing Project code uniqueness and IDs remain compatible during expand/contract; migration must detect collisions before changing canonical uniqueness.
4. Creation/edit/assignment audit records must carry owner scope. Execution audit additionally carries execution Project when present.
5. WorkObject registry/activity references must support owner scope (project or product) independently from optional execution context. The registry remains a reference/index, never the authoritative Task state.
6. Product-native Task created before Project binding must be discoverable through Product scope. Binding adds execution context without changing its owner-scope identity.
7. No generic owner-scope framework should be introduced beyond the minimum required fields and typed references for this Alpha change.

## 8. Persistence/API compatibility requirements

V0.4 remains a design candidate, not executable DDL. The successor physical blueprint must:

1. Add owner_project_id and owner_product_id with XOR CHECK and tenant-safe composite FKs.
2. Preserve project_id as nullable execution context; audit every NOT NULL, FK, unique key, index, API request, event and consumer.
3. Ensure Task identity and WorkPackage Primary uniqueness do not depend on nullable Project context.
4. Define exact FK anchors for Product, Project, Task, WorkPackage and beneficiary relations; specify delete restrictions and tenant consistency.
5. Define the Product-native Task create/read/update API and explicit bind-execution-Project operation; retain existing Project-nested creation compatibility.
6. Define typed Ready/Run precondition response for unbound Product Task.
7. Reconcile task_product nullable Project provenance and preserve all historical withdrawal semantics.
8. Rework Task dependency persistence/read predicates for stable Task identity, or state and justify any Alpha restriction.
9. Audit task planning, run gates, runner dispatch, execution events, Task acceptance, repository/baseline/AI-role binding, WorkPackage traceability, defect triage and every consumer of project_id.
10. Define Product/Project owner indexes and query plans. Product and Project owner lists must be explicit; do not use one generic OR predicate as an authorization shortcut.
11. Define Task code namespace, audit scope and WorkObject registry behavior for unbound Product-native Tasks.
12. Preserve WorkPackage IDs/revisions, Task IDs, execution provenance, Git projection identities, evidence/evaluation/acceptance/audit history and typed traceability references.
13. Reconcile at least the 22 identified WorkPackage persistence/reference objects, migration 0074 acceptance additions, and application consumers task_plan.rs, work_package_traceability.rs, defect_triage.rs.
14. Do not implement any of these requirements under this documentation-only authorization.

## 9. Inherited review conditions and compatibility debt

All V0.2 review conditions remain open. V0.4 does not claim to close them:

- **C-1 Inventory:** enumerate all 22 identified WP-related objects (including delivery.defect_ref from migration 0073), include migration 0074 Milestone acceptance changes and application consumers.
- **C-2 Authorization:** implementable predicates for Product/Project owner scopes, IV-ACCESS-001, Team-wide TrustedHuman, tenant isolation and non-disclosing behavior.
- **C-3 Concurrency:** consistent lock order and transaction boundary for Product–Project withdrawal, Task–Product beneficiary withdrawal and Primary assignment; close TOCTOU.
- **C-4 Expand/contract:** exact dependency order, dual-read/write windows, idempotent backfill, dual-read checksums, rollback and observability.
- **C-5 Product Git projection:** Product namespace/identity, owner-scope ledger and lock strategy; historical Project document pointers immutable.
- **Evidence contract drift:** reconcile migration 0070 evidence identity with DEV-PLAN-004 V0.4 opaque-key/receipt contract.

These remain mandatory inputs to DEV-PLAN-004 V0.5 or its successor and a later targeted re-review.

## 10. Legacy data and rollout rules

- Existing Project-scoped Tasks may be mapped to Project owner only after source/data proof that historical project_id represented Task ownership; preserve it as execution context.
- Product owner must never be inferred from current Project–Product association or task_product.
- Ambiguous legacy ownership requires human confirmation; do not guess.
- Product-native Task creation is additive. Existing Project Task APIs remain compatible during rollout.
- No ID rewrite, destructive cascade, silent re-home, implicit beneficiary creation or loss of withdrawal/evidence/audit history.
- Owner fields are immutable after creation in Alpha; migration exceptions must be explicitly reviewed and auditable.
- Rollout must be additive/expand-contract and independently reversible at application rollout level. Exact steps remain C-4 work.

## 11. Required targeted review questions

The V0.4 independent reviewer must recheck current ai-pm HEAD (do not assume V0.3's pinned commit is current) and answer:

1. Is the two-stage Product-native Task lifecycle coherent with existing status/run gates and can the unbound Task be useful without inventing a Project?
2. Is the proposed bind rule (active Product–Project association) correct, including withdrawal races and post-run immutability?
3. Is Product owner identity sufficient for same-Product WorkPackage Primary membership, while task_product represents additional beneficiaries?
4. Can task_product preserve its current run-gate/acceptance meaning with nullable Project provenance and Product-native Task authorization?
5. Can global Task identity support cross-Project dependencies safely, or what minimal Alpha restriction is necessary?
6. Are the owner-scope authorization predicates complete for all endpoint classes, including Team-wide TrustedHuman and IV-ACCESS-001?
7. Are Task code, audit and WorkObject registry scopes coherent for unbound Product-native Tasks?
8. Are all project_id consumers, routes, tables, FKs, indexes and tests inventoried against exact current source?
9. Are all 22 WP-related objects, migration 0074 changes, evidence-contract drift and C-1…C-5 addressed as explicit future blueprint inputs?
10. Does the design preserve all Owner-confirmed principles without turning technical recommendations into Owner decisions?

Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT. Classify findings Critical / Major / Minor / Observation with exact source evidence. Do not modify implementation repositories.

## 12. V0.4 targeted review disposition — 2026-12-24

- Independent review verdict: **NEEDS REVISION** (0 Critical / 5 Major / 4 Minor / 3 Observation). Report: [DEV-REVIEW-140 V0.3](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.3.md).
- Major issues: owner Product participation in run gate/acceptance; complete Product-owned WorkPackage schema/API scope; unbound Task Product acceptance lifecycle; cross-Project dependency graph/snapshot; Task code/audit/activity/registry compatibility.
- Review rechecked ai-pm default branch `master` at `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; source pins are in the report.
- V0.4 does not qualify for Owner Acceptance. V0.5 remediation and another independent review are required.

## 13. Acceptance and authorization boundary

- V0.4 is **not Owner-accepted**.
- V0.3 verdict NEEDS REVISION remains historical and applies only to V0.3.
- The Owner-confirmed principles in §1 remain unchanged.
- The technical policies in §§2–10 are candidate recommendations requiring independent review; any new business decision must be returned to the Owner.
- No implementation is authorized.
- No ai-pm source, SQL, DDL, migration, backfill, API, tests, Figma, merge, release or deployment changes are authorized or performed.

## 14. Revision history

- V0.1: initial Product-owned WorkPackage candidate.
- V0.2: refined Product/Project/Task cross-scope and persistence requirements; independent review PASS WITH CONDITIONS.
- V0.3: Owner-confirmed Task owner fields and optional Project execution context; independent review NEEDS REVISION.
- V0.4: defines Product-native Task pre-execution lifecycle, Project binding, WorkPackage membership, beneficiary contract, authorization, planning/dependency/run boundary, code/audit/registry requirements; targeted independent review completed: NEEDS REVISION; V0.5 remediation required.
