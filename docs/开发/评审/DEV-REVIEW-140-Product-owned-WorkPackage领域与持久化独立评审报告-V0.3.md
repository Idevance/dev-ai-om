# DEV-REVIEW-140 — Product-owned WorkPackage V0.4 定向独立评审报告

- Date: 2026-12-24
- Candidate: `docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.4.md`
- Candidate blob: `3f9d5a5adec8d10b315459bd8220d71968705d02`
- Candidate commit containing current index: `3ed684a4dcd58127f9b8f5191ded0ee7486437e4`
- ai-pm default branch: `master`
- ai-pm current HEAD rechecked via repository metadata + recent commit listing: `277ff0b1922eb575d683e40dbe50e9477ebc1f26` (2026-12-23)
- Review mode: read-only source inspection; no implementation repository writes.

## 1. Verdict

**NEEDS REVISION**

| Severity | Count |
|---|---:|
| Critical | 0 |
| Major | 5 |
| Minor | 4 |
| Observation | 3 |

The review does not reject the Owner-confirmed domain principles. The V0.4 lifecycle direction is useful, but the candidate does not yet reconcile several current Project-scoped completion, acceptance, dependency and WorkPackage persistence contracts. In particular, treating `task_product` as only an optional “additional beneficiary” relation is incompatible with existing execution and completion semantics unless a complete replacement contract is specified.

V0.3's verdict remains historical and is not transferred to V0.4.

## 2. Rechecked source baseline

ai-pm current default branch is `master`; latest commit listing returned `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. Pinned inspected files:

| Path | Blob |
|---|---|
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` |
| `migrations/0050_task_code.sql` | `0b48a04a167597990705b2b3cfb630cf484bd013` |
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` |
| `migrations/0070_work_package_evidence_evaluation.sql` | `452286a06d59cbc639045ee091ee1d271114e8c1` |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` |
| `migrations/0073_defect_triage.sql` | `8ab2b718f787096e1198de2cc6a1433c5944e2d8` |
| `migrations/0074_milestone_acceptance_signing.sql` | `46e2fc05d12160227eb127f5ae5e94fae322db36` |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` |
| `crates/pm-application/src/work_package.rs` | `143f7e13620d4843dfa0f279854f0b9f61182e5d` |
| `crates/pm-application/src/task_plan.rs` | `002a4b00c3acf1283bbdfe3f54d3825a84a13726` |
| `crates/pm-application/src/work_package_traceability.rs` | `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1` |
| `crates/pm-application/src/defect_triage.rs` | `573cb83e601387375599c96c53e6f86696daa7c9` |
| `apps/pm-api/src/pm_work_packages.rs` | `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638` |
| `apps/pm-api/src/pm_traceability.rs` | `5a07c707007c8dec92f25270f759caec1d4f6980` |
| `apps/pm-api/src/pm_defect_triage.rs` | `b691df2fac1f8f6584677bbc4e28872950b27b1d` |

Additional exact findings came from `migrations/0038_org_model_phase1.sql` blob `2c02b885dcaa2437b038c453e1dc238985e31837` and code search results at the same HEAD. This is a focused review, not a complete repository-wide `project_id` consumer census.

## 3. Major findings

### M-01 — Product ownership does not currently participate in Task Product completion/run-gate semantics

**Evidence**
- `migrations/0044_run_start_gates.sql` creates `delivery.task_product` with `project_id UUID NOT NULL`; comments explicitly describe it as Task→Product business service/beneficiary association and the run snapshot records associated Product statuses.
- `migrations/0045_task_product_acceptance.sql` creates `delivery.task_product_acceptance` with `project_id UUID NOT NULL`; Product-specific acceptance is retained per linked Product.
- `crates/pm-application/src/task_products.rs` obtains Task `project_id` before adding a Product link, writes Project audit/activity, writes product acceptance records, and computes completion acceptance from active `task_product` rows.
- Run gate snapshots in the same application module derive Products from `task_product`.

**Issue**
V0.4 §3.1 says Product ownership alone satisfies WorkPackage membership and §4 says no duplicate `task_product` row is required for the owner Product. But V0.4 does not define how the owner Product enters existing Product execution snapshots and completion acceptance gates. If the row is omitted, the Product may be absent from run gates and completion acceptance. If it is inserted, it is not merely an “additional beneficiary” and its semantics must be specified. The current service also cannot create such a row without a Project.

**Required remediation**
Define one authoritative contract for the owner Product's execution/acceptance participation: either keep an explicit owner Product row in a revised task_product model with a distinct relation kind/constraint, or migrate those consumers to derive owner Product plus beneficiary links. Specify acceptance lifecycle for unbound Product-native Tasks and bind transition behavior. Do not leave the decision implicit.

### M-02 — WorkPackage schema and REST remain Project-rooted; V0.4 does not specify a complete cross-scope relational redesign

**Evidence**
- `migrations/0068_work_package_domain.sql`: `delivery.work_package` has mandatory `project_id`, project-scoped code uniqueness and Project FK. `work_package_task` primary key is (tenant_id, project_id, task_id), and FK `(project_id, task_id)` → `delivery.task(project_id,id)`.
- The same migration's revision, criterion, requirement, decomposition, milestone and responsibility tables repeat Project scope and composite FKs.
- `apps/pm-api/src/pm_work_packages.rs`: create route is `/v1/pm/projects/{project_id}/work-packages`; lookup helper resolves WP Project and calls `require_project_visible`; Task assignment rejects any Task whose `project_id` differs from WP Project.
- `crates/pm-application/src/work_package.rs`: create/revision/view/evidence operations all take `project_id`; Git projection is invoked with Project ID.
- `apps/pm-api/src/pm_traceability.rs`: both WP and Task resolution require Project IDs and Project visibility.

**Issue**
V0.4 states Product-owned WorkPackage and global Task identity, but does not provide the full target scope for all WP child tables, typed traceability refs, source Project provenance, REST route ownership, authorization, and Git projection transaction/locking. The current same-Project composite FK cannot accept Product-native Task (NULL Project) or Tasks from multiple Projects. This is a structural redesign, not only changing the WP root FK.

**Required remediation**
Provide an exact per-table target mapping for every WP object (including all 22+ objects and 0074 impact), distinguishing Product aggregate owner, source Project provenance, Task identity and cross-scope references. Include API route/auth changes and projection identity/locking. Avoid describing Primary uniqueness as globally implementable until the exact FK/index design is specified.

### M-03 — Product-native Task acceptance contract is incomplete

**Evidence**
- `migrations/0045_task_product_acceptance.sql` stores acceptance by (tenant, project, task, product); Project ID is mandatory.
- `crates/pm-application/src/task_products.rs` implements Product acceptance and completion-gate evaluation against active Task→Product rows.
- V0.4 §2 allows unbound Product-native Tasks to be managed and assigned to WorkPackage, but does not define whether such Tasks may enter terminal states, what acceptance is required, how evidence is stored, or how a later Project binding affects acceptance records.

**Issue**
V0.4's “not runnable until bound” is not a complete Task lifecycle rule. Existing Product acceptance/completion is a separate lifecycle gate from Ready/Run. A Product-native Task could be marked completed through non-Run paths or remain blocked forever if acceptance cannot be recorded without Project context.

**Required remediation**
Explicitly define allowed status transitions while unbound, whether completion is prohibited or supported, how Product-specific acceptance is authorized and recorded without Project provenance, and whether binding preserves or starts acceptance history. Include a typed API contract and audit behavior.

### M-04 — Cross-Project dependency recommendation is not supported by the current dependency/run snapshot model

**Evidence**
- `crates/pm-application/src/task_dependency.rs` inserts dependency edges with `project_id`; implementation uses Project graph lock and Project-local dependency semantics.
- `crates/pm-application/src/rows.rs` joins predecessor Task using matching `project_id`.
- `crates/pm-application/src/task_products.rs` loads run dependency snapshots by Project ID and joins predecessor Task through the same Project.
- `migrations/0044_run_start_gates.sql` stores run dependency snapshots with mandatory `project_id`.

**Issue**
V0.4 §6.2 recommends cross-Project dependencies based on global Task identity but does not specify the lock graph, dependency table target keys/indexes, tenant boundary, snapshot schema, scheduler behavior when predecessor is unbound, or atomic cycle detection across Projects. Current Project-scoped locks cannot guarantee acyclic graph under cross-Project concurrent edge writes.

**Required remediation**
For Alpha, prefer the smaller safe policy: keep dependency edges within one execution Project and require separate Tasks/dependencies or Product-level sequencing outside the Task dependency graph for cross-Project outcomes. If cross-Project dependencies remain required, specify global tenant graph locking/serialization and all persistence/snapshot/read changes before review.

### M-05 — Project-native Task and Product-native Task code/audit compatibility is under-specified

**Evidence**
- `migrations/0050_task_code.sql` backfills by Project, requires `code NOT NULL`, creates unique index `uq_task_code_project(project_id, lower(code))`, and code-generation trigger partitions by Project.
- `crates/pm-application/src/task_products.rs` writes audit and Product activity using Project ID; Project context is required before any beneficiary link can be added.
- Existing API routes for WorkPackage, Task Product and traceability resolve Task scope from Project.

**Issue**
V0.4 proposes owner-scoped code uniqueness and Product-native audit/registry, but does not specify how existing immutable codes, task intake/command/MCP creation paths, audit schema (which currently requires project context in many service calls), activity feed, and existing project code namespace coexist during expand/contract. The proposed owner-scoped code rule can collide with historical project-only numbering or alter stable external references.

**Required remediation**
Inventory every Task creation path and every Project-keyed audit/activity/registry consumer. Define a dual-key transition preserving all existing Task codes and a deterministic policy for Product-native code generation. Specify whether audit rows can have Product owner without Project context and how downstream feeds query them.

## 4. Minor findings

### m-01 — Candidate mislabels current `task_product` semantics as only “additional beneficiary”
Migration 0044 and application comments describe the current relation as Task→Product business service/beneficiary scope; migration 0045 consumes it as a Product-specific acceptance set. V0.4 must distinguish current semantics from proposed future semantics, not retroactively narrow the relation.

### m-02 — V0.4 does not explicitly include `task_product_acceptance` in the persistence inventory
The document names 22 WP objects and migration 0074, but Task Product acceptance migration 0045 is a direct dependency of Product-native Task lifecycle and must be explicitly listed in the affected-object inventory.

### m-03 — Project TaskPlan materialization and task dependency semantics are not enough to cover Product-native Tasks
TaskPlan is Project-scoped (migration 0011, `plan.task_plan` / revision). V0.4 correctly avoids adding Product TaskPlan, but it must state that Product-native Tasks are not materialized from TaskPlan in Alpha and define how dependencies can be authored for them under the restricted Alpha policy.

### m-04 — Product/Project authorization matrix remains conceptual
Current `require_project_visible` and Product membership policy are implemented in separate services. V0.4 must map each endpoint family to concrete predicates and avoid implying that Product membership automatically authorizes Project-scoped audit/evidence/repository operations.

## 5. Observations

- o-01: Current Product–Project link is N:M with soft withdrawal (`0038` + `0047`); binding must pin the exact link row ID and serialize with withdrawal.
- o-02: Migration 0074 adds acceptance evidence criterion mapping and command payload hash; it does not solve the Product-native Task acceptance gap. Its effects should be retained in the migration dependency inventory.
- o-03: `task_product` has no tenant-safe composite FK to Task/Product in migration 0044; V0.4 correctly calls for tenant-safe anchors, but must include this existing integrity debt in the target matrix.

## 6. Review-question disposition

1. Two-stage lifecycle: **partially coherent**; Ready/Run boundary is clear, completion/acceptance while unbound is not.
2. Binding rule: **plausible but incomplete**; exact link row pin, lock order and withdrawal race need schema/transaction design.
3. Product owner as WP membership predicate: **domain-coherent**, but current persistence and execution/acceptance consumers need migration.
4. task_product nullable provenance: **not accepted as specified**; owner Product gate/acceptance participation is unresolved.
5. Cross-Project dependency: **not supported by current design evidence**; recommend same-Project-only Alpha restriction unless a global graph protocol is specified.
6. Authorization: **incomplete**; endpoint-specific implementation matrix needed.
7. Code/audit/registry: **incomplete**; legacy code immutability and no-Project audit path unresolved.
8. project_id inventory: **partial only**; this review inspected key consumers, not every repository occurrence.
9. 22 objects + 0074 + evidence drift: **not closed**; 0045 task_product_acceptance must also be added.
10. Owner principles: **preserved in intent**; no Owner-confirmed principle was rejected.

## 7. Required V0.5 remediation

1. Define one authoritative Product owner participation rule for run gate and Product acceptance; resolve M-01/M-03.
2. Add `delivery.task_product_acceptance` and all dependent API/service paths to the complete impact inventory.
3. Provide exact Product-owned WP target schema for every related table and route; resolve M-02.
4. Restrict Task dependencies to same execution Project for Alpha unless global graph locking/snapshot design is fully specified; resolve M-04.
5. Provide Task code, audit, activity and registry compatibility matrix with legacy-preserving expand/contract; resolve M-05.
6. Keep C-1…C-5 and evidence contract drift open until separately evidenced; do not claim closure.
7. Re-run independent review against freshly pinned current source after V0.5.

## 8. Authorization boundary

- V0.4 verdict: **NEEDS REVISION**; not eligible for Owner Acceptance.
- The Owner-confirmed principles remain unchanged.
- Technical policies remain proposals only.
- No ai-pm source, SQL, migration, API, tests, Figma, merge, release or deployment changes were made.
