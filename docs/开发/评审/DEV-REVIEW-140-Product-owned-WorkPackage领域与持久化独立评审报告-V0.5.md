# DEV-REVIEW-140 — Product-owned WorkPackage V0.6 定向独立评审报告

- Review: DEV-REVIEW-140 / V0.6
- Date: 2026-12-24
- Candidate: [Product-owned WorkPackage V0.6](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.6.md)
- Candidate blob reviewed: `4d3cf3c5de7ed9b133956d90a74d2788613c724e`
- Governance baseline before review: dev-ai-om/main `a3958d557abe1e0658369ffc07f484fe20c58861`
- Implementation source freshly rechecked: Idevance/ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- Review mode: read-only targeted independent review. No implementation repository writes.

## 1. Verdict

**NEEDS REVISION**

| Severity | Count |
|---|---:|
| Critical | 0 |
| Major | 2 |
| Minor | 1 |
| Observation | 3 |

V0.6 resolves several V0.5 conceptual omissions: it explicitly preserves human Product Member-only formal acceptance, defines a canonical Owner+beneficiary participant set, proposes a Task/Product lock protocol, adds a base Task Owner XOR target, and states that direct PATCH cannot bypass the shared Completed gate.

However, V0.6 is **not yet coherent for Owner Acceptance**. The central promise—an unbound Product-owned Task can be created, edited, assigned, accepted and completed—still lacks the target persistence contract for its essential child records, and existing Task API/authentication entry points remain Project-bound without an exhaustive route migration contract.

## 2. Fresh baseline verification

- Idevance/ai-pm default branch: `master`.
- Latest commit rechecked through repository metadata and commit search: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Candidate source pins fetched again and matched:

| Path | Blob SHA | Verified fact |
|---|---|---|
| `crates/pm-application/src/command_executor/transition.rs` | `8f425c6a962e60d41fcbcc9695ba250a31e107b6` | Existing transition service selects Task by `project_id`, uses Project graph lock, invokes acceptance gate for Completed, and writes Project audit/Work Item activity |
| `crates/pm-application/src/pm_write/task.rs` | `d8b5a91117a3b9140b919295e22bb67264d6e17a` | Direct Task update locks/loads by Project, writes status directly after domain validation, and updates Project-scoped criteria/revision/audit |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Beneficiary add/withdraw and Product Acceptance remain Project-dependent; acceptance application method requires an active task_product row |
| `crates/pm-application/src/run_dispatch/claim.rs` | `a6761b5ba2392e36949b1c5b281e4e10c977f77b` | Claim transaction lock order is Project → Run → Task |
| `apps/pm-api/src/pm_tasks.rs` | `0659da26d229a13a4b9d6b592a52a59d5cce5e01` | Task detail, revisions, schedule and manual completion routes call `require_task_project` |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` | Product links and Product Acceptance routes call `require_task_project`; acceptance handler forwards the caller principal |
| `apps/pm-api/src/pm_writes.rs` | `d4621c011e431d8cd61702d9430e9937ae58cc6f` | Task update endpoint authorizes through `require_task_project` |
| `migrations/0042_task_revision.sql` | `024ad98e84e77540c31d4a52554d6c9ddf64f228` | `delivery.task_revision.project_id` is NOT NULL |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | `delivery.task_product.project_id` is NOT NULL |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` | `delivery.task_product_acceptance.project_id` is NOT NULL |
| `migrations/0050_task_code.sql` | `0b48a04a167597990705b2b3cfb630cf484bd013` | Existing Task code uniqueness and generation are Project-partitioned |
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` | Nine Project-rooted WorkPackage domain tables |
| `migrations/0070_work_package_evidence_evaluation.sql` | `452286a06d59cbc639045ee091ee1d271114e8c1` | Evidence/evaluation schema |
| `migrations/0071_work_package_milestone_acceptance.sql` | `04f4fe2e4b8ed236c87c22f0d81df71895b55d11` | Four Project-scoped Milestone acceptance tables |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` | Three traceability objects; Task criterion delivery ref requires Project |
| `migrations/0073_defect_triage.sql` | `8ab2b718f78777b3ebc78c00f9cbbb5fca2590e1` | defect_ref plus downstream defect_triage |
| `migrations/0074_milestone_acceptance_signing.sql` | `46e2fc05d12160227eb127f5ae5e94fae322db36` | Milestone acceptance evidence and command payload hash extension |

The 22-object count inherited from V0.5 remains arithmetically consistent: 9 + 5 + 4 + 3 + defect_ref. `defect_triage` remains a downstream consumer, not a WP reference object. This count does not close the full application/API consumer census.

## 3. Major findings

### M-01 — Unbound Task child-record persistence is still underspecified

**Evidence**

- V0.6 §3.2 promises that a Product-owned Task without Project binding can edit its Task contract and acceptance criteria through the same revision mechanism, record Product Acceptance, and complete.
- V0.6 §4.4 says Product Acceptance storage has optional execution Project provenance.
- V0.6 §5.3 classifies Task contract, acceptance criteria/revisions and Task Product Acceptance as Owner-scoped.
- The actual schema remains Project-required:
  - `delivery.task_revision.project_id NOT NULL` in migration 0042 (`024ad98e...`).
  - `delivery.task_product.project_id NOT NULL` in migration 0044 (`69068307...`).
  - `delivery.task_product_acceptance.project_id NOT NULL` in migration 0045 (`af81384a...`).
- Existing Product beneficiary creation reads `delivery.task.project_id` and writes it into `task_product`; Product Acceptance reads Task `project_id`, requires an active `task_product` row, and writes a non-null Project provenance.
- Existing Task revision snapshot creation and acceptance-criteria replacement are called with Project context.

**Why this blocks acceptance**

Changing only `delivery.task.project_id` to nullable and adding Owner columns does not make the promised unbound lifecycle persistable. An unbound Task cannot use the current revision, criteria, beneficiary and Product Acceptance paths as-is. V0.6 names these records as Owner-scoped but does not provide their target table shapes, nullable Project/provenance rules, tenant-safe references, uniqueness keys, revision pointers or migration treatment.

This is not merely a C-1 inventory detail: these are mandatory records on the core lifecycle V0.6 claims to support.

**Required remediation**

1. Add an explicit target persistence mapping for `task_revision`, Task acceptance criteria, `task_product`, `task_product_acceptance`, Task revision pointers and their run/evidence references.
2. For each, state whether it is owner-scoped, execution-scoped or source-provenance scoped; define nullable Project semantics and stable Task/Product identity.
3. Define tenant-safe FK and uniqueness constraints, including how unbound beneficiary rows are represented without inventing a Project.
4. Define the bind-time transition and how existing revision/acceptance history remains immutable.
5. Add the corresponding API/application read-write contract and negative cases. Keep physical DDL and rollout order unapproved until separately reviewed.

### M-02 — Product-owned Task API/auth migration does not cover existing Task entry points

**Evidence**

- `apps/pm-api/src/pm_tasks.rs` routes Task detail, revisions, schedule and manual completion through `require_task_project`.
- `apps/pm-api/src/task_products.rs` routes Task Product list/add/withdraw and Product Acceptance list/record through a helper that resolves `delivery.task.project_id` and calls `require_project_visible`.
- `apps/pm-api/src/pm_writes.rs` Task update endpoint also calls `require_task_project`.
- V0.6 §10 lists new Product Task CRUD/list and generic transition/acceptance route families, but does not enumerate how the existing Task detail, revisions, schedule, Product links, Product Acceptance, traceability, delivery, execution and related task-scoped routes are migrated or which remain intentionally Project-only.

**Why this blocks acceptance**

A Product-owned unbound Task may be representable in the proposed base row, but the existing task-facing API surface still rejects it because `project_id` is required to resolve visibility. V0.6's generic Owner Product predicate does not specify the route-by-route distinction between Owner Product operations and Project execution/artifact operations, nor the non-disclosing behavior for an unbound Task.

The same gap affects the user-visible lifecycle and the authorization boundary; Product membership must not accidentally grant unrelated Project artifact access.

**Required remediation**

1. Provide an endpoint inventory for every existing Task route and write path.
2. For each route, classify Product Owner, Project Owner, execution Project or source-object authorization; state whether unbound Product-owned Tasks are supported, rejected with a typed precondition, or not applicable.
3. Explicitly cover Task detail/revisions/schedule, ordinary update, transitions, beneficiary links, Product Acceptance, traceability, delivery, execution, repositories, dependencies, TaskPlan and WorkPackage membership.
4. Specify the server-side Owner resolution and tenant-safe non-disclosing checks; do not rely on caller-supplied Product/Project IDs.
5. Reconcile the route inventory with the application/MCP/intake/scheduler paths before C-1/C-2 can close.

## 4. Minor finding

### m-01 — Acceptance actor identity is not fully enforced at the application boundary

In `crates/pm-application/src/task_products.rs`, `record_product_acceptance` requires the current actor to be human, but its membership lookup uses `accepted_by.unwrap_or(actor.principal_id)` while the inserted `accepted_by` value is the optional caller-supplied argument. The REST adapter currently supplies the authenticated caller's principal ID, so this is not evidence that the exposed route lets a caller impersonate another member. It is, however, a weaker application contract than V0.6 §4.3's rule that `accepted_by` must be the verified human principal and cannot be supplied as an arbitrary identity.

**Required remediation:** derive the persisted accepting principal from the authenticated actor inside the application boundary, or explicitly validate equality and reject any mismatch. Keep workflow `source` separate from actor identity.

## 5. V0.5 finding disposition

| V0.5 finding | V0.6 disposition |
|---|---|
| M-01 unbound Task lifecycle | Partially addressed conceptually; M-01 remains because required child persistence and existing API entry points are not specified |
| M-02 human-only Product Acceptance | Addressed at policy level; m-01 remains at the application actor-binding contract |
| M-03 effective Product set / locking | Improved materially; resolver and lock protocol are clearer. Writer-path conversion and global lock census remain open |
| M-04 base Task persistence | Partially addressed; base Owner XOR target exists, but essential child tables and API scope are incomplete |
| m-01 direct PATCH bypass | Policy now explicitly forbids bypass; current direct update path remains separate and must be routed/rejected with negative tests |
| m-02 historical task_product conversion | Addressed by explicit beneficiary preservation/no-guess rule |

## 6. Locking and effective Product set review

V0.6's Task → sorted Product lock direction is internally plausible for beneficiary add/withdraw, acceptance and completion, and its stated Run claim order Project → Run → Task → Product is compatible at the stated abstraction level. Product lifecycle writes holding only Product rows do not by themselves introduce a reverse Task lock.

However, current source writers do not yet implement the proposed protocol:
- `add_task_product` reads Task without locking it, then calls Product active-state validation (which locks Product).
- `withdraw_task_product` updates the relation without first locking Task or Product.
- `record_product_acceptance` reads Task and beneficiary relation without locking Task/Product.
- `acceptance_gate` reads active `task_product` and latest acceptance rows without locking the participant set.
- Run claim locks Project → Run → Task, then Product rows.

V0.6 correctly labels C-3 open for the global graph, link-withdrawal and projection lock census. The targeted Task/Product lock order is therefore a candidate protocol, not evidence of a currently race-free implementation. Do not close C-3 based on this review.

## 7. Inherited conditions

- **C-1 Inventory: OPEN.** Current API evidence confirms multiple Project-bound Task routes. Full create/update/status/command/MCP/intake/scheduler/worker/internal and child-table census is still required.
- **C-2 Authorization: OPEN.** Product Owner vs Project execution/source-object authorization needs endpoint-by-endpoint predicates and negative tests.
- **C-3 Concurrency: OPEN.** Task/Product protocol improved, but existing relation/acceptance writers and global Product–Project/WorkPackage/Git projection lock order remain unverified.
- **C-4 Expand/contract: OPEN.** No exact migration order, dual-read/write windows, backfill predicates, parity checks or rollback plan.
- **C-5 Product Git projection: OPEN.** Namespace/identity, owner-scope ledger, lock and historical document pointers remain unresolved.
- **Evidence contract drift: OPEN.** Migration 0070 evidence references still need reconciliation with DEV-PLAN-004 opaque source-key/receipt contract.

## 8. Overall recommendation

V0.6 is a substantial improvement over V0.5, but it is **not ready for Owner Acceptance**. Resolve M-01 and M-02 in a V0.7 candidate, preserve the human-only acceptance rule, and keep C-1…C-5 plus evidence contract drift open until separately evidenced.

No new Owner business decision is requested by this review. If the remediation requires changing a confirmed business rule, return that specific decision to the Owner.

## 9. Authorization and scope

- Review was read-only against the exact source baseline above.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes were made.
- No merge, release or deployment was performed.
- V0.6 remains historical DRAFT / NEEDS REVISION and is not Owner-accepted.
