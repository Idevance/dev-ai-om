# DEV-REVIEW-140 — Product-owned WorkPackage V0.5 定向独立评审报告

- Review: DEV-REVIEW-140 / V0.5
- Date: 2026-12-24
- Candidate: [Product-owned WorkPackage V0.5](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.5.md)
- Candidate blob: `6e261c9844de14fef8d42fb1786e523515c0e389`
- Candidate commit: `00a304f476f6e13f43a2786a8b6fedf2ef8e8967`
- Governance baseline before candidate: dev-ai-om/main `f634093928346f0c9b2685724c4625351cd0d707`
- Implementation source rechecked: Idevance/ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- Review mode: read-only targeted independent review; SQL/application/API source files were fetched again from the pinned default branch. No implementation repository writes.

## 1. Verdict

**NEEDS REVISION**

| Severity | Count |
|---|---:|
| Critical | 0 |
| Major | 4 |
| Minor | 2 |
| Observation | 3 |

V0.5 materially improves the conceptual model and resolves several V0.4 review questions at the proposal level. It is **not yet coherent for Owner Acceptance**, because the unbound Task lifecycle and Product acceptance rules are not reconciled with the actual Project-bound Task application paths and human-only acceptance boundary. The canonical Product participant resolver is also described as a rule but not specified sufficiently to establish its transactional integration.

This verdict applies only to candidate V0.5. It does not alter the historical V0.4 verdict.

## 2. Baseline verification

- ai-pm default branch is `master`; latest commit independently rechecked as `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- The candidate's principal migration pins were fetched and matched:
  - 0044 `690683073a052c362ed4a1bc4e8d7c26d1e0cda6`
  - 0045 `af81384aafefc535100a2af85184b13d2adba40c`
  - 0050 `0b48a04a167597990705b2b3cfb630cf484bd013`
  - 0068 `3366d72c485e7e1bf4960cff69f20b70c35a2d63`
  - 0070 `452286a06d59cbc639045ee091ee1d271114e8c1`
  - 0071 `04f4fe2e4b8ed236c87c22f0d81df71895b55d11`
  - 0072 `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529`
  - 0073 `8ab2b718f787096e1198de2cc6a1433c5944e2d8`
  - 0074 `46e2fc05d12160227eb127f5ae5e94fae322db36`
- Application/API pins independently fetched and matched:
  - `task_products.rs` `53fd8e692b68f4ad82268a93c37f976ce55e1eed`
  - `command_executor/transition.rs` `8f425c6a962e60d41fcbcc9695ba250a31e107b6`
  - `pm_write/task.rs` `d8b5a91117a3b9140b919295e22bb67264d6e17a`
  - `run_dispatch/claim.rs` `a6761b5ba2392e36949b1c5b281e4e10c977f77b`
  - `task_dependency.rs` `c568f1e380d3ab4900252b56bf331a7a70a78e8e`
  - `pm_work_packages.rs` `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`
  - `task_traceability.rs` `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1`
- Table count check: 0068 creates 9 tables, 0070 creates 5, 0071 creates 4, 0072 creates 3, and 0073 creates `defect_ref` plus `defect_triage`. V0.5's 22-object impact list includes the first 21 plus `defect_ref`, and correctly treats `defect_triage` as a downstream consumer rather than a WP reference object.
- V0.5's Task dependency source pin was independently verified at the exact blob above. The Alpha same-non-null-Project restriction is consistent with the current Project-keyed graph lock, dependency rows and Run dependency snapshots.

## 3. Major findings

### M-01 — Unbound Product-native Task cannot yet reuse the existing Task lifecycle

**Evidence**
- `crates/pm-application/src/command_executor/transition.rs` blob `8f425c6a962e60d41fcbcc9695ba250a31e107b6`, lines 62–78: terminal transitions acquire `acquire_project_graph_lock(tx, ctx.project_id)`; Task row is selected using both `task_id` and `project_id = ctx.project_id`.
- Same file lines 201–230: transition side effects call `work_item::project_tenant(..., ctx.project_id)` and `work_item::on_task_transition(..., ctx.project_id, ...)`.
- `crates/pm-application/src/pm_write/task.rs` blob `d8b5a91117a3b9140b919295e22bb67264d6e17a`, lines 205–240 and 280 onward: UI Task update reads a non-null Project ID from Task, uses Project-keyed graph lock for terminal transitions, replaces Project-scoped Task acceptance criteria and writes Project audit.
- `crates/pm-application/src/run_dispatch/claim.rs` blob `a6761b5ba2392e36949b1c5b281e4e10c977f77b`: Run claim and finalization remain Project-keyed; this is consistent with the proposed Ready/Run boundary, but does not supply the unbound pre-Run lifecycle.

**Problem**

V0.5 §2.1 says an unbound Product-owned Task can use the existing Task lifecycle and may become Completed after Product Acceptance. The current transition/application paths are not owner-scope-neutral: they require `ctx.project_id`, project graph locking, Project-local task lookup, Project audit and Project Work Item activity. Making `delivery.task.project_id` nullable alone will not make create/edit/assign/status-transition/complete work.

The candidate does not specify the alternate Product-owner transition context or how the same state machine, audit, Work Item registration/activity and concurrency guarantees work without a Project. It also does not map the Task's own acceptance criteria and other Project-keyed Task child records for an unbound lifecycle.

**Required V0.6 change**

Define a scope-aware Task application contract for Product-owned unbound Tasks, including:
1. one authoritative status-transition boundary that supports owner scope without inventing a Project;
2. which transition types are allowed before binding, including completion;
3. owner-scope audit/activity/Work Item behavior and tenant-safe identity;
4. how Task acceptance criteria, revision snapshots and other Task child records work while unbound;
5. the exact bind transition into Project execution context without changing owner;
6. all REST, command, MCP, intake, direct PATCH, internal and scheduler paths, with negative tests proving no bypass.

### M-02 — Formal Product Acceptance human-only authority is not preserved explicitly

**Evidence**
- `crates/pm-application/src/task_products.rs` blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`, lines 376 onward: `record_product_acceptance` enforces `require_human` and membership in the target Product. Its comment cites DR-PA-06 / PA-06-05: formal Product acceptance is human Product Member-only; Agent must not substitute.
- Same file around lines 455–510: acceptance requires an active `task_product` row, reads Task `project_id`, inserts the acceptance with mandatory Project ID, and writes Project audit plus Product activity.
- `migrations/0045_task_product_acceptance.sql` blob `af81384aafefc535100a2af85184b13d2adba40c`: `project_id uuid NOT NULL`; result is append-only approved/rejected; history is per Product.

**Problem**

V0.5 §3.3 allows Owner Product and beneficiary Product participants, and §4.4/§9 says target Product acceptance authority / acceptance actor-source policy, but it does not explicitly preserve the existing formal acceptance rule: a real human Product Member must decide; an Agent cannot provide formal Product acceptance. The `platform_flow` storage enum is not permission for an Agent to act as the accepting human.

It also does not fully specify the Owner Product acceptance endpoint path when the Owner Product is not represented by a `task_product` row, nor the Product-owner audit/activity path for an unbound Task.

**Required V0.6 change**

State explicitly that formal Product Acceptance remains human Product Member-only (unless Owner separately changes that business rule). Distinguish an Agent's technical evidence/evaluation from the human Product decision. Specify owner-vs-beneficiary acceptance authorization, `accepted_by` identity, source policy, audit/activity, and the nullable-Project write/read API contract.

### M-03 — Effective Product set is not yet a complete transactional consumer contract

**Evidence**
- `crates/pm-application/src/task_products.rs` blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`, around lines 254–310: `product_gate_denied` and `write_run_gate_snapshots` select only active `delivery.task_product` rows.
- Same file around lines 571–605: `acceptance_gate` builds the required Product set only from active `task_product` rows and checks the latest acceptance for those rows.
- `migrations/0044_run_start_gates.sql` blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6`: current Run snapshot is explicitly described as snapshots of associated Products; `task_product.project_id` is NOT NULL.
- `migrations/0045_task_product_acceptance.sql` blob `af81384aafefc535100a2af85184b13d2adba40c`: acceptance rows are Project-keyed.

**Problem**

V0.5's owner-plus-beneficiary union is a useful domain rule, but it is not yet an executable transaction contract. Both existing consumers must be changed: Run Gate denial/snapshot and Completed acceptance gate. The candidate says to use a canonical resolver, but does not specify:
- exact resolver inputs/tenant-safe joins and stable participant identity;
- how Product owner and beneficiaries are locked in deterministic order;
- how beneficiary add/withdraw serializes with Run claim and Task completion;
- how owner Product status is locked and snapshotted;
- whether completion checks the current participant set or a versioned set, and how that set is pinned to the decision.

C-3 is correctly left open, but the absence of this minimum protocol means the central V0.5 remediation remains conceptual rather than fully specified.

**Required V0.6 change**

Provide a transaction/locking sequence and participant-set snapshot contract for Run claim, acceptance append, beneficiary add/withdraw and Completed transition. Include concurrency cases and exact lock order. Preserve the current rule that Product status authority remains `core.product.status`.

### M-04 — Task owner persistence target is underspecified relative to the Owner-confirmed XOR rule

**Evidence**
- V0.5 §1 confirms exactly one of `owner_project_id` / `owner_product_id` and optional `project_id`, but §4.2 maps the WP-related tables rather than the base `delivery.task` table.
- `crates/pm-application/src/pm_write/task.rs` blob `d8b5a91117a3b9140b919295e22bb67264d6e17a` demonstrates the base Task application contract still derives and assumes Project scope.
- `migrations/0050_task_code.sql` blob `0b48a04a167597990705b2b3cfb630cf484bd013` enforces Project-local code uniqueness and a Project-partitioned trigger.

**Problem**

V0.5 discusses adding owner fields and making execution Project optional, but does not provide the target Task-row persistence contract: exact owner FKs (including tenant-safe composite targets), XOR CHECK, Project-owner equality rule, nullable execution Project constraints, indexes/uniqueness, and how owner identity coexists with Task Product beneficiary links. The WorkPackage table mapping does not fill this gap.

**Required V0.6 change**

Add a base `delivery.task` target schema section and Task owner/execution-context compatibility matrix. Specify database-enforced XOR, tenant-safe FKs, nullable Project semantics, Project-owned Alpha equality, Product-owned binding rules, owner-key code uniqueness and the legacy expand/contract path. Do not provide executable DDL unless separately authorized.

## 4. Minor findings

### m-01 — Current direct Task PATCH path needs explicit completion-gate proof

`crates/pm-application/src/pm_write/task.rs` blob `d8b5a91117a3b9140b919295e22bb67264d6e17a`, lines 217–330, has a separate direct Task update/status write path with its own state-machine validation and SQL update; it does not call `task_products::acceptance_gate`. The command transition path does call it (`transition.rs`, around line 155). The existing state-machine facts may reject some direct Completed transitions, but V0.5's assertion that all completion paths share one atomic Product acceptance boundary must explicitly prove that no direct path can complete without that gate, or route the path through the same boundary.

### m-02 — Historical `task_product` semantic conversion needs an explicit compatibility statement

Migration 0044 describes `task_product` as Task→Product business service affiliation/ownership, while V0.5 adopts the Owner-confirmed distinction that `task_product` is a beneficiary relation and Task owner is separate. That target direction is valid as a design change, but the migration/backfill plan must explicitly state how all historical rows are retained as beneficiary links and how no historical row is silently promoted into `owner_product_id`. V0.5's no-guess rule is good but should be connected to this semantic conversion.

## 5. Observations

- **O-01 Table inventory:** The 22-object count in V0.5 is arithmetically consistent with the cited migrations (9 + 5 + 4 + 3 + 1 `defect_ref`). `defect_triage` is correctly treated as a downstream Issue/Project consumer rather than a WP reference object. This does not close C-1 because API/application consumer census remains incomplete.
- **O-02 Dependency restriction:** The exact `task_dependency.rs` source blob was fetched and matched. Current dependency graph lock, dependency reads and Run dependency snapshots are Project-keyed; the same-non-null-Project Alpha restriction is the smallest safe recommendation in this candidate.
- **O-03 Inherited conditions:** C-1…C-5 and evidence contract drift remain open in V0.5. This is correct; none is closed by prose alone.

## 6. V0.4 finding disposition

| V0.4 finding | V0.5 review result |
|---|---|
| M-01 Owner Product absent from Run Gate / acceptance | Partially addressed conceptually; M-03 remains because resolver consumers/transaction contract are underspecified |
| M-02 WP schema/API Project-rooted | Improved by Product-root mapping and route families; C-1/C-2/C-5 remain open |
| M-03 Unbound Task acceptance lifecycle | Partially addressed; M-01 and M-02 remain |
| M-04 Cross-Project dependencies | Addressed at Alpha proposal level; see O-02 |
| M-05 Task code/audit/activity/registry | Partially addressed; M-01/M-04 and m-01 remain |
| m-01 task_product semantics | Direction aligns with Owner-confirmed semantics; migration conversion still needs clarification (m-02) |
| m-02 task_product_acceptance inventory | Addressed in impact inventory; target lifecycle/authority remains M-02 |
| m-03 TaskPlan/dependency | Addressed at Alpha restriction level; see O-02 |
| m-04 conceptual authorization | Improved but still open under C-2; M-02 highlights formal acceptance authority |

## 7. Inherited condition disposition

| Condition | V0.5 disposition |
|---|---|
| C-1 Complete inventory | OPEN — table list checked, but all Task creation/status paths and all dependent API/application consumers not exhaustively inventoried |
| C-2 Authorization | OPEN — endpoint matrix remains candidate-level; formal Product Acceptance human-only boundary needs explicit preservation |
| C-3 Concurrency | OPEN — exact lock order and participant-set serialization absent |
| C-4 Expand/contract | OPEN — no exact migration sequence, dual-write/read window, backfill predicates or rollback |
| C-5 Product Git projection | OPEN — Product namespace/identity, ledger, lock and transaction strategy absent |
| Evidence contract drift | OPEN — DEV-PLAN-004 opaque source-key/receipt reconciliation not demonstrated |

## 8. Required V0.6 remediation

1. Resolve M-01: owner-scope Task lifecycle for unbound Product-native Tasks, including transitions, child acceptance criteria, audit/activity and every entry point.
2. Resolve M-02: explicitly preserve human Product Member-only formal acceptance and define owner Product acceptance without a synthetic beneficiary row.
3. Resolve M-03: define canonical effective Product set consumers, locking, snapshots and concurrency cases.
4. Resolve M-04: specify base Task persistence target and XOR/tenant-safe constraints.
5. Close m-01: prove direct PATCH cannot bypass Product acceptance or route it through the same gate.
6. Close m-02: document historical `task_product` rows as beneficiaries and no-guess owner migration.
7. Keep C-1…C-5 and evidence contract drift open until independently evidenced.
8. Re-run targeted review against a fresh source baseline. Return any new business-rule change to Owner; do not decide on Owner's behalf.

## 9. Authorization boundary

- Verdict is **NEEDS REVISION** for V0.5 only.
- V0.5 is not eligible for Owner Acceptance.
- This review is documentation/read-only only.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes, merge, release or deployment were made or authorized.
