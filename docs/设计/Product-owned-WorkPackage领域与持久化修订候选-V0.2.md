# Product-owned WorkPackage 领域与持久化修订候选 V0.2

- Date: 2026-12-24
- Status: **DRAFT — TECHNICAL CANDIDATE FOR INDEPENDENT REVIEW; NOT OWNER-ACCEPTED**
- Supersedes: V0.1 as the current review candidate; V0.1 remains historical.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Review request: [DEV-REVIEW-140](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md)
- Source baseline: `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26` (newest commit returned by repository commit search on 2026-12-24)
- Authorization: governance design and read-only audit only. No source, SQL, DDL, migration, backfill, API, Figma, merge, release or deployment work is authorized.

## 1. Owner-confirmed principles

1. WorkPackage belongs to Product, not Project.
2. One WorkPackage may organize Tasks from multiple Projects.
3. Task keeps its own Project execution context; WorkPackage association never reparents a Task.
4. WorkPackage is a durable Product-level outcome aggregate: identity, outcome, revisions, criteria, evidence, lifecycle and Delivery Owner are Product-scoped.
5. Project remains the Task execution/engineering context.
6. Keep 1.0 Alpha simple; do not introduce a generic shared-execution graph or duplicate task lifecycle.

## 2. Current source facts and design blockers

The source audit at the pinned HEAD confirms that migrations 0068–0072 and the current application/API are Project-scoped. WorkPackage create/read/revision/evidence/evaluation and Git projection all take Project context. The REST Task assignment handler compares Task `project_id` to WorkPackage `project_id` and rejects a mismatch.

### 2.1 Physical inventory discrepancy — review blocker

The approved V1.1 logical inventory and DEV-PLAN-004 V0.4 physical blueprint describe 18 tables (9 created by migration 0068, 5 by 0070, 4 by 0071). However, migration 0072 creates three additional persistent traceability tables:

- `delivery.wp_criterion_upstream_ref`
- `delivery.wp_criterion_decomposition_ref`
- `delivery.task_criterion_delivery_ref`

The shipped migration set therefore contains **21 WorkPackage-related tables**, not 18. These three tables are Project-scoped and carry typed traceability links. Before any DDL work, DEV-PLAN-004/003 and the table inventory must be reconciled with migration 0072. The target Product-scope design must explicitly include all 21 current tables or document a reviewed consolidation/removal; it must not silently omit the three traceability tables.

### 2.2 Current exact implementation boundaries

- 0068: 9 tables — WorkPackage root/revision/criteria, Requirement/Milestone links, decomposition, Primary Task assignment, Requirement and WorkPackage responsibility.
- 0070: 5 tables — evidence, invalidation, evaluation, evaluation criterion and evaluation evidence.
- 0071: 4 tables — Milestone acceptance revision/criterion/acceptance/evidence.
- 0072: 3 tables — criterion upstream reference, criterion decomposition reference, Task criterion delivery reference.
- Application service `work_package.rs`, evidence/evaluation service and Git projection all use `project_id`.
- REST routes are project-nested for creation; detail/revision/link/evidence/evaluation operations resolve the WorkPackage's Project and require Project visibility.
- `task_product` is a separate Task→Product business-beneficiary relation. It is not a WorkPackage assignment and does not replace Product–Project membership.
- Product–Project is N:M, with soft withdrawal history. A Project may serve multiple Products.
- Product membership plus an effective Product–Project association is the accepted Product-context access path (IV-ACCESS-001); it does not grant blanket access to unrelated Projects or source data.

## 3. Recommended 1.0 Alpha relationship model

Keep three relations distinct:

1. **Product–Project**: which Projects are currently part of a Product, with temporal/withdrawal history.
2. **Task–Product (`task_product`)**: which Products a Task serves as a business beneficiary, with its own scope and withdrawal history.
3. **WorkPackage–Task Primary assignment**: which one WorkPackage is accountable for organizing the Task's primary delivery contribution.

### 3.1 Primary WorkPackage policy

Candidate recommendation for 1.0 Alpha:

- A newly created delivery Task has exactly one Primary WorkPackage globally, not one per Product.
- The Primary WorkPackage's owning Product must be an active business beneficiary of that Task through `task_product`.
- A Task may have additional `task_product` links to other Products, but those links do not create additional Primary WorkPackages or duplicate Task execution.
- Administrative Tasks may remain unassigned under the existing explicit classification/reason rules; historical unclassified Tasks are not guessed or silently backfilled.
- Do not introduce a shared-execution/contribution relation in 1.0 Alpha. If a real use case later requires a second Product to track a separately accountable outcome, create a distinct Task in that Product's execution Project and link dependencies explicitly.

This keeps the current exactly-one-Primary invariant and avoids ambiguity about who owns Task-level delivery responsibility. This is a design recommendation for independent review, not a new Owner decision.

### 3.2 Product Task read set

For Product execution views, expose a clearly classified union rather than treating all associated-Project Tasks as Product Tasks:

- **Primary delivery Tasks**: Tasks assigned to a Primary WorkPackage owned by the Product.
- **Other beneficiary Tasks**: Tasks with an active `task_product` link to the Product but whose Primary WorkPackage belongs elsewhere (display as shared/beneficiary context, not as Product-owned WorkPackage work).
- **Unassigned legacy/admin Tasks**: visible only under explicit classifications and authorization; never infer Primary ownership from Project association alone.

The UI/API must preserve these categories. WorkPackage outcome evaluation consumes its own Primary Tasks and criterion evidence, not every Task returned by the Product read set. Product-specific Task acceptance remains distinct from WorkPackage outcome evaluation.

## 4. Product–Project association integrity

- A WorkPackage may include a Task only when the Task's Project has an effective (not withdrawn) association with the WorkPackage's owning Product.
- The Task's `project_id` remains unchanged and is retained as execution provenance.
- `task_product` is not sufficient proof that a Task's Project belongs to the WorkPackage Product; both relations must be checked independently.
- At write time, validate Product status, effective Product–Project association and active Task–Product beneficiary link for the WorkPackage Product.
- At read time, apply IV-ACCESS-001: Product member plus effective Product–Project link may access the Project context needed for this Product operation. Never use that to grant access to unrelated Projects or arbitrary evidence sources.
- A Product–Project withdrawal prevents new Primary Task assignments from that Project. Existing assignments and all history remain. Do not cascade-delete or automatically re-home. Existing WorkPackages become visibly blocked/needs-resolution until an explicitly authorized re-home or association restoration. Completed historical outcomes remain readable under historical provenance and authorization rules.
- The current association schema stores soft withdrawal but no effective-from/effective-to temporal interval. If historical ownership reconstruction depends on time, migration must introduce a trustworthy temporal record or require human confirmation; current active links alone cannot prove past ownership.

## 5. Product-owned persistence target (conceptual only)

The aggregate root becomes:

`delivery.work_package(tenant_id, product_id, id, code, ...)`

- FK `(tenant_id, product_id) → core.product(tenant_id, id)`.
- Stable code uniqueness becomes `(tenant_id, product_id, code)`.
- WorkPackage revisions, criteria, responsibility, decomposition, evidence, invalidation and evaluation are owned by the Product aggregate and keyed by Product scope.
- Primary Task assignment retains Task execution provenance: its row carries `tenant_id, product_id, task_project_id, task_id, work_package_id`; its FK to Task uses `(tenant_id, task_project_id, task_id)`, and its FK to WorkPackage uses `(tenant_id, product_id, work_package_id)`. A global unique constraint on `(tenant_id, task_id)` preserves exactly-one Primary assignment across Products.
- The Task assignment relation must also validate that the Product–Project link is active and that the Task has an active `task_product` beneficiary link for that Product. Because the existing link tables have different keys and temporal semantics, this needs an explicit integrity/service contract; do not rely on a loose application-only join.
- Product-scoped decomposition is a DAG within one Product. Both endpoints must share `tenant_id, product_id`.
- WorkPackage responsibility principal eligibility and authority are checked against the Product's owning Team and the relevant active human membership policy; role labels remain responsibility, not ACL roles.

### 5.1 Keep Requirement and Milestone as Project-owned aggregates

Do not silently convert Requirement or Milestone ownership to Product:

- Requirement and its revisions remain Project-owned. A WorkPackage–Requirement relation must carry both `product_id` (the WorkPackage owner scope) and `requirement_project_id` (the Requirement provenance scope), and pin the exact Requirement revision. Cross-Project references are allowed only where the Requirement Project is effectively associated with the WorkPackage Product and the caller is authorized for that source context.
- Milestone and its acceptance baseline/history remain Project-owned. A WorkPackage–Milestone `contributes_to` relation carries both WorkPackage Product scope and Milestone Project provenance. It never accepts a Milestone. Formal Milestone acceptance stays in the owning Project's protected human path.
- The three migration-0072 traceability tables must likewise retain explicit source Project provenance for Requirement and Task acceptance-criterion references while their WorkPackage criterion endpoint is Product-scoped.
- These cross-scope relations must use composite keys/typed references that prevent cross-tenant or wrong-owner joins. Do not use untyped UUID-only links.

## 6. Evidence and authorization

- Evidence remains an immutable typed source reference pinned to exact source object/revision, authority state and content hash where applicable.
- A Product-owned WorkPackage does not own the evidence source and does not transfer its authorization.
- Each source adapter validates the source's tenant, source Project, exact revision, authority, visibility and hash at record/evaluation time.
- Product membership grants only the associated Project context covered by IV-ACCESS-001. It does not grant global KB/PC/ProjC or unrelated Project access.
- Temporary source unavailability is indeterminate, not invalidation. A user's loss of access is not global evidence invalidation.
- Evaluation preflight remains outside DB transactions; persisted snapshots remain immutable and pin exact evidence and source provenance.
- Migration 0070's existing source identity fields (`evidence_id`, optional `evidence_revision_id`, URI) differ from the newer proposed opaque-key contract in DEV-PLAN-004 V0.4. Reconcile this pre-existing implementation/design drift before the Product-scope schema is frozen.

## 7. Product Git document projection

The current adapter uses `ai.project_document`, `ai.document_revision`, Project-context locks and `doc_key = wp-{work_package_id}`. Product ownership requires a new explicit adapter contract:

- canonical identity is Product + WorkPackage ID, with a stable Product-level document namespace/path;
- write coordination/locking is Product-scoped, not silently reused as a Project lock;
- the shared document ledger must support a Product-owned document scope or a reviewed generalized owner-scope key;
- every Git commit/DB projection operation remains idempotent and crash-recoverable;
- existing Project-scoped document identities/revisions remain historical immutable references; do not move files or rewrite Git history in place;
- Product ID, repository/path, commit SHA, content hash and document scope are pinned in each new WorkPackage revision.

Migration 0069 only permits the `work-package` doc type/command; it does not provide these semantics.

## 8. 21-table scope reconciliation

The migration inventory at the audited source HEAD is 9 + 5 + 4 + 3 = 21 tables. The Product-owned revision must update the proposed 18-table DEV-PLAN-004 blueprint to include the three 0072 traceability tables. Expected ownership treatment:

- Product-owned WorkPackage side: root, revisions, criteria, decomposition, WorkPackage responsibility, evidence/invalidation/evaluation tables.
- Cross-scope relation tables: Requirement realization, Milestone contribution, Primary Task assignment, upstream traceability and Task-criterion delivery references carry Product owner scope plus source Project provenance as required.
- Project-owned supporting aggregates: Requirement responsibility remains with Requirement Project; Milestone acceptance 4 tables remain with Milestone Project.
- Any table retained as Project-owned must state why it is not part of Product WorkPackage aggregate ownership.

No claim is made that this conceptual classification is a final table-by-table DDL blueprint. DEV-PLAN-004 V0.5 (or successor) must provide exact columns, keys, FKs, indexes, temporal rules, lock order and migration order for all 21 tables.

## 9. Legacy migration and rollout

- Preserve all existing WorkPackage IDs, revision numbers, Git commit/path/hash references, evidence rows, invalidation events, evaluations, Milestone acceptance records, audit and traceability references.
- Do not infer a Product from the current Project–Product association. The association is N:M and soft-withdrawable; current association does not prove historical ownership.
- Cohort A: legacy WorkPackage with explicit, authoritative historical Product ownership evidence — eligible for proposed automatic mapping only after independent proof and Owner-approved migration rules.
- Cohort B: Project has multiple Product associations or no authoritative historical Product proof — unresolved; requires human confirmation.
- Cohort C: Project has no current Product association, or association withdrawn — retain in legacy Project scope until controlled re-home; do not orphan or fabricate Product ownership.
- Use additive expand/contract rollout: add Product ownership and dual-read compatibility; backfill only proven rows; shadow-compare old/new reads; switch writes after all writers/adapters are ready; retain rollback path and old document pointers; remove legacy columns only in a later separately reviewed migration.
- No destructive cascade, no ID rewrite, no evidence/evaluation rewrite, and no silent Task reassignment.

## 10. Authorization and implementation gates

Independent review must validate: all 21 tables; every composite FK and index; route/service authorization; Product–Project withdrawal; task_product coexistence; source evidence provenance; Git document adapter; Task producers and atomic assignment; legacy cohorts; concurrency/idempotency; rollback.

This V0.2 candidate is not Owner-accepted and authorizes no implementation. A separate implementation Task and explicit Owner activation are required after independent review and Owner acceptance.


### 5.2 Required relational anchors and temporal checks

The keys above are target requirements, not claims that all referenced unique anchors already exist. The audited Product association migrations currently define simple endpoint FKs and a primary key on the association row; they do not establish every tenant-composite key required by the WorkPackage graph. Before a successor DDL blueprint is frozen, inventory and add (where absent) explicit unique anchors such as:

- `core.product(tenant_id,id)`;
- `core.product_project_link(tenant_id,id,product_id,project_id)` (or an equivalent immutable link identity with endpoint tuple);
- `delivery.task_product(tenant_id,id,task_id,product_id)` (or equivalent);
- `delivery.task(tenant_id,project_id,id)` and the Product-owned WorkPackage endpoint tuples.

A Primary Task relation should retain the exact Product–Project link identity and Task–Product beneficiary link identity used at assignment time, alongside Task Project provenance. A transaction/trigger/service guard must verify both links are active when creating or changing the assignment. The FK to a historical link row proves provenance only; it does not prove that the link is currently active. Withdrawal must close eligibility for new assignments without erasing the historical link used by existing assignments. Re-check the two link rows under a consistent lock order to prevent a withdrawal/assignment race.

Because `core.product_project_link` and `delivery.task_product` currently preserve withdrawal but not a complete temporal interval model, a future migration must either add immutable link events/effective timestamps or explicitly keep uncertain historical periods in the human-confirmation cohort. Do not fabricate `valid_from` from row creation time unless that timestamp is authoritative and retained for all existing rows.
