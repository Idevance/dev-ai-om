# DEV-REVIEW-140 — Product-owned WorkPackage V0.3 定向独立评审报告

- Review ID: `DEV-REVIEW-140-V0.3`
- Date: 2026-12-24
- Verdict: **NEEDS REVISION**
- Severity: **Critical 0 / Major 5 / Minor 4 / Observation 3**
- Candidate reviewed: `Product-owned-WorkPackage领域与持久化修订候选-V0.3.md`
- Governance baseline: `Idevance/dev-ai-om` V0.3 candidate blob `d14ef9ed2317b86211543c9d679e16f925ba77ce`; task record and review request as of this review.
- Implementation baseline: `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26` (latest commit rechecked 2026-12-24).
- Review mode: independent read-only review of domain coherence, persistence compatibility, authorization, API/application consumers and inherited review conditions.
- Scope boundary: no source, SQL, DDL, migration, test, API, Figma, runtime, data or deployment changes.

## 1. Executive conclusion

The Owner-confirmed core model is coherent as a domain direction:

- Task has exactly one business owner: Project or Product.
- `owner_project_id` and `owner_product_id` are mutually exclusive owner fields.
- Existing `project_id` is a separate, nullable Project execution context.
- Product-owned Task may exist without a Project execution context.
- `task_product` remains a separate Product-beneficiary relation.
- WorkPackage remains Product-owned and may organize Tasks from multiple Projects.

However, V0.3 is **not yet ready for Owner Acceptance**. It confirms the conceptual distinction but does not yet resolve several hard compatibility breaks that follow from making `project_id` nullable and allowing Product-native Tasks. The existing implementation treats `project_id` as the Task's ownership, authorization, execution, persistence and cross-object join key across many independent subsystems. The Product-native Task case also conflicts with the current `task_product.project_id NOT NULL` contract and current WorkPackage membership key.

The review therefore returns **NEEDS REVISION**, not PASS WITH CONDITIONS. This is a design-candidate remediation gate, not a rejection of the Owner-confirmed domain principles.

## 2. Owner-confirmed decisions verified

| Decision | Review result |
|---|---|
| Task business Owner is not a User / Assignee | ACCEPTED as explicit domain meaning |
| Exactly one of `owner_project_id` / `owner_product_id` | ACCEPTED as Owner-confirmed target invariant |
| Existing `project_id` is optional Project execution context | ACCEPTED as Owner-confirmed target invariant |
| Product-owned Task may have no Project context | ACCEPTED as Owner-confirmed |
| Product-owned Task with Project context remains Product-owned | ACCEPTED as Owner-confirmed |
| `task_product` remains beneficiary, not owner | ACCEPTED as distinct relation |
| WorkPackage belongs to Product and can organize cross-Project Tasks | Retained from prior Owner decision |

No reviewer finding changes these business decisions. Findings below require the candidate to define how they can be implemented compatibly.

## 3. Major findings

### M-01 — Nullable execution context is not supported by the existing Task execution and authorization spine

**Evidence**

- `crates/pm-application/src/pm_write/task.rs` blob `d8b5a91117a3b9140b919295e22bb67264d6e17a`: `create_task` rejects a missing `req.project_id`, looks up the Project, inserts Task with `project_id`, derives tenant from Project, and writes Project-scoped audit and WorkObject activity.
- `crates/pm-infrastructure/src/repo_guard_query.rs` blob `cc13865b66d597eb3a1061748d39588713a518e4`: Task visibility anchor is `SELECT project_id FROM delivery.task`; `None` is treated as not found by callers.
- `apps/pm-api/src/support.rs` blob `e37d4d83c0b9f748cf3c786456dca9daddf931e0`: shared Task-scoped guards resolve Task→Project and then call `require_project_visible`.
- `apps/pm-api/src/pm_work_packages.rs` blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`: WorkPackage Task assignment currently rejects a Task whose `project_id` differs from the WorkPackage Project.
- Run creation, recovery, lease and monitoring paths use `delivery.task_run.project_id`; e.g. `docs/tasks/ai-pm-taskready-idempotency-v1.md` and `crates/pm-application/src/recovery.rs` queries bind run access to Project.

**Finding**

A nullable column alone does not create a usable Product-native Task. With `project_id = NULL`, existing Task detail, Task Product, dependency, repository, acceptance, traceability and run paths either return not-found, cannot establish authorization, or cannot construct the Project-scoped run record.

**Required revision**

Define the Product-native Task lifecycle end-to-end: creation, detail/list visibility, owner-scope authorization, audit/work-item registration, planning, readiness, run dispatch, run identity, monitoring, cancellation/recovery and transition from no execution context to a selected Project context. Explicitly state which operations are valid before a Project context is attached and which return a deliberate domain state rather than accidental 404/DB failure.

### M-02 — Existing WorkPackage membership cannot represent cross-Project or Product-native Tasks

**Evidence**

- `migrations/0068_work_package_domain.sql` blob `3366d72c485e7e1bf4960cff69f20b70c35a2d63`: `delivery.work_package` is Project-owned with `project_id NOT NULL`; `delivery.work_package_task` primary key is `(tenant_id, project_id, task_id)` and FK `(project_id, task_id)` → `delivery.task(project_id,id)`.
- `crates/pm-application/src/work_package.rs` blob `143f7e13620d4843dfa0f279854f0b9f61182e5d`: Primary assignment API takes a single `project_id`.
- `apps/pm-api/src/pm_work_packages.rs` blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`: REST handler explicitly compares Task `project_id` with WorkPackage `project_id` and rejects mismatch.

**Finding**

The current relation cannot associate one Product WorkPackage with Tasks from different Projects, and cannot associate a Task with null execution context. V0.3 says Primary assignment should be globally unique by tenant + Task identity, but does not yet specify the replacement relation's authoritative Product scope, execution-project provenance, FKs, uniqueness or history model.

**Required revision**

Specify the target WorkPackage–Task relation explicitly. At minimum define Product-owned WorkPackage identity; global Primary uniqueness by tenant + Task; optional Task execution Project provenance; owner-scope and beneficiary predicates; tenant-safe FKs; assignment history; and behavior when the Task's execution Project or Product–Project link is later withdrawn. Do not retain `project_id` as the relation's mandatory shared partition key.

### M-03 — `task_product` beneficiary relation currently requires a Project and therefore conflicts with Product-native Tasks

**Evidence**

- `migrations/0044_run_start_gates.sql` blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6`: `delivery.task_product` includes `project_id uuid NOT NULL`, alongside `tenant_id`, `task_id` and `product_id`.
- The same migration documents `task_product` as Task→Product business service/beneficiary relation, separate from Product execution-gate dependencies.
- `crates/pm-application/src/task_products.rs` blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed` validates Task existence and persists beneficiary links under the existing schema.
- `apps/pm-api/src/task_products.rs` blob `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` first resolves the Task's Project and requires Project visibility before listing/adding/withdrawing Product links.

**Finding**

V0.3 states that a Product-native Task may have no Project context and that `task_product` remains the independent beneficiary relation. Under the current schema/API, such a Task cannot acquire or manage beneficiary links because the relation requires `project_id` and its REST guard requires Project visibility.

**Required revision**

Choose and document the Product-native beneficiary representation. If `task_product` remains authoritative for all Task types, define its Project provenance as nullable or otherwise decouple its FK/authorization from Task execution context while preserving tenant-safe integrity and historical withdrawals. Alternatively, explicitly define owner Product as a distinct membership/beneficiary fact for the owning Product while keeping `task_product` only for additional beneficiaries. Do not leave the Product-native Task beneficiary contract implicit.

### M-04 — Product owner authorization is not specified as an executable guard model

**Evidence**

- `apps/pm-api/src/task_products.rs` blob `31f8a5dba9ee795b29ed3c631ea685fe5cf38328`: `require_task_project` resolves Project and applies `require_project_visible`; no Product-owner fallback exists in this Task scope guard.
- `apps/pm-api/src/pm_traceability.rs` blob `5a07c707007c8dec92f25270f759caec1d4f6980`: Task traceability scope resolves `delivery.task.project_id`, then Project visibility; null Project returns Task not found.
- `crates/pm-infrastructure/src/repo_guard_query.rs` blob `cc13865b66d597eb3a1061748d39588713a518e4`: the generic Task guard returns only Project ID.
- Prior IV-ACCESS-001 is limited to Product member access to an effectively associated Project; it does not define Product-owned Task access where no Project exists.

**Finding**

The candidate says Product-owned Task access follows Product ownership, but does not define concrete read/write guard predicates, Product membership checks, non-disclosing 404 behavior, interactions with Team-wide TrustedHuman visibility, or endpoint-by-endpoint authority when a Product-owned Task also has a Project execution context.

**Required revision**

Provide a concrete authorization matrix for Task detail/list, mutation, assignee, dependencies, Product beneficiaries, acceptance, repository binding, planning, execution and WorkPackage membership. Define which scope authorizes each operation and when both Product ownership and Project execution-context access are required. Preserve tenant isolation and fail-closed/non-disclosing behavior.

### M-05 — Product-native Task planning, dependencies and repository/baseline contracts remain Project-bound

**Evidence**

- `crates/pm-application/src/task_plan.rs` blob `f63c16450477d815aa3fe05a5c364fdd6fc3d8d0`: TaskPlan entry is Project-scoped; `materialize_plan` locks a Project-owned plan and creates Tasks using that Project ID, validates repositories within that Project, creates same-Project dependency edges and appends audit against the Project.
- `crates/pm-application/src/work_package_traceability.rs` blob `f69dbd864ac090228f758da9c18b4b4ca07a8611`: WorkPackage traceability APIs take a `project_id` and join WorkPackage/Task references through Project-scoped keys.
- `crates/pm-application/src/task_products.rs` and `task_dependency.rs` search evidence show dependency and beneficiary operations remain Project-context based.
- `crates/pm-application/src/pm_write/task.rs` validates implementation baseline and AI role version against the Task Project; repository binding is explicitly same-Project.

**Finding**

V0.3 supports Product-owned Tasks without Project context but does not define whether TaskPlan can be Product-owned, whether Product-native Tasks may depend on Project-owned Tasks, whether dependency edges can cross Project contexts, or how Project-specific repositories, implementation baselines and AI role versions are attached after execution context selection.

**Required revision**

Keep 1.0 Alpha simple, but explicitly select a minimal policy. For example, Product-native Tasks may be created/managed at Product scope but cannot become Ready or run until an execution Project is selected; planning and execution artifacts remain Project-scoped; dependencies across execution Projects are either explicitly supported with tenant-safe global Task IDs or prohibited with a clear validation rule. Document repository/baseline/role binding requirements and the point at which they become mandatory.

## 4. Minor findings

### m-01 — Owner XOR and tenant-safe FK design is still only a target sketch

The candidate includes an XOR CHECK example but not exact composite unique anchors/FKs for `owner_project_id`, `owner_product_id`, nullable `project_id`, and tenant ownership. The successor physical blueprint must specify null-safe FK behavior, delete restrictions, tenant consistency and index ordering.

### m-02 — Task code uniqueness and numbering need a Product-native namespace

`migrations/0050_task_code.sql` creates Project-scoped Task code uniqueness `(project_id, lower(code))`. Product-native Tasks need an explicit code-generation namespace and uniqueness rule without inventing a Project ID.

### m-03 — Owner transfer and execution-context attachment are distinct state changes

The candidate lists owner transfer and execution-context change as open questions but does not specify whether owner fields are immutable after creation, how a Project context is attached/changed, or how provenance and authorization are recorded. These should be explicit even if owner transfer is prohibited in 1.0 Alpha.

### m-04 — Product-native Task audit and WorkObject registry scope need explicit semantics

Current Task creation writes audit against Project and registers the Task with `Some(project_id)` in the WorkObject registry/activity stream. Product-owned Task without Project needs a Product-scoped or neutral registry scope and query behavior, without making WorkObjectEntry the authoritative Task state.

## 5. Observation

1. The V0.3 split between owner and execution context is a meaningful improvement over V0.2 and correctly avoids equating Product beneficiary with Task ownership.
2. The current Task API, database and execution stack are much more Project-coupled than a single nullable `project_id` suggests. The design should treat this as a compatibility program, not a small nullable-column migration.
3. The V0.2 conditions C-1…C-5 and evidence-contract drift remain valid. V0.3 correctly carries them forward, but they are not closed by this review.

## 6. Inherited V0.2 condition disposition

| Condition | V0.3 disposition |
|---|---|
| C-1 Complete WorkPackage persistence inventory, defect_ref and consumers | **OPEN** — candidate names the identified 22 objects and consumers, but physical ownership/provenance disposition remains future work |
| C-2 Authorization predicates and IV-ACCESS-001 | **OPEN / expanded by M-04** |
| C-3 Withdrawal/assignment concurrency and lock order | **OPEN** |
| C-4 Expand/contract migration sequence and rollback | **OPEN** |
| C-5 Product Git document projection identity/namespace/locking | **OPEN** |
| Evidence contract drift (0070 vs DEV-PLAN-004) | **OPEN** |

The exact V0.3 source review also confirms the following references remain relevant:
- `migrations/0073_defect_triage.sql` blob `8ab2b718f787096e1198de2cc6a1433c5944e2d8` adds `delivery.defect_ref` and `delivery.defect_triage`; defect references pin WorkPackage and Task provenance using Project-scoped keys.
- `migrations/0074_milestone_acceptance_signing.sql` blob `46e2fc05d12160227eb127f5ae5e94fae322db36` adds `criterion_key` and `command_payload_hash` to Milestone acceptance evidence/record. It is not a new WorkPackage table, but must remain in the acceptance/evidence compatibility analysis.
- `migrations/0047_product_link_withdraw.sql` blob `0307fc96b553151bdeb91098cd2f03927f988121` preserves Product–Project link withdrawal history; it does not establish a Product context for independent Projects.

## 7. Required V0.4 remediation scope

Before another independent review, revise the candidate to:

1. Add an explicit Task lifecycle/state model for Product-native Tasks before and after Project execution context attachment.
2. Define WorkPackage–Task membership persistence and globally unique Primary assignment independently of Task execution Project.
3. Resolve `task_product` for Product-native Tasks, including FK, authorization and history.
4. Specify concrete Task authorization predicates and endpoint classes for Project-owned, Product-owned/no-context and Product-owned/with-context cases.
5. State the 1.0 Alpha policy for Product-native Task planning, dependencies, repositories, baselines, AI role versions and Ready/run gates.
6. Define Product-native Task code uniqueness, audit and WorkObject registry scope.
7. Carry forward C-1…C-5 and evidence-contract drift into the next physical blueprint without claiming closure.
8. Preserve all Owner-confirmed principles in §2. Do not change the domain decision merely to fit the current implementation.

## 8. Acceptance and authorization boundary

- V0.3 verdict: **NEEDS REVISION**.
- V0.3 is not ready for Owner Acceptance.
- The Owner-confirmed domain principles remain accepted as design inputs.
- No implementation is authorized.
- No ai-pm source, SQL, DDL, migration, backfill, API, test, Figma, merge, release or deployment changes were made.
- Next gate: V0.4 candidate remediation, followed by a new targeted independent review; only then present the coherent candidate for Owner Acceptance.
