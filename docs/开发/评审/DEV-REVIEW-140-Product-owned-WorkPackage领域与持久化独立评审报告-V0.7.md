# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.7

- Date: 2026-12-24
- Verdict: **NEEDS REVISION**
- Findings: **0 Critical / 2 Major / 1 Minor / 2 Observation**
- Candidate: [Product-owned WorkPackage V0.7](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.7.md)
- Candidate blob SHA: `7599d5012116e3572de921ee1e1cf8a21ef55440`
- Candidate delivery commit: `f1285b03a2d18b67df931d059b838a5cc41495f2`; latest candidate authorization-boundary clarification commit: `15cac6e07e40dd07c7a09b05b0edff1cda0aafbf`.
- Governance repository: `Idevance/dev-ai-om/main`; latest HEAD observed during review: `15cac6e07e40dd07c7a09b05b0edff1cda0aafbf`.
- Implementation repository: `Idevance/ai-pm`, default branch `master`, freshly rechecked HEAD `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Review mode: read-only source and candidate audit. No repository writes were made to ai-pm; no SQL/DDL/migration/API/test changes, PR, merge, release or deployment.

## 1. Executive result

V0.7 materially improves V0.6 by separating Owner scope, execution scope and source provenance, and by proposing Owner-first authorization. However, the two V0.6 Major findings are **not closed**:

1. **M-01 remains:** the unbound child-record target is still logical and incomplete. It does not enumerate the physical Task child tables and their actual constraints/consumers, and it does not fully map existing criteria, knowledge/requirement references, waiting/policy records, audit/activity and registry dependencies.
2. **M-02 remains:** the API section describes broad families but does not provide the exact existing route/method inventory and endpoint-by-endpoint authorization migration. Multiple current Task endpoints still resolve Task→Project and require Project visibility.

The inherited acceptance actor issue is improved in wording but remains possible at the application boundary. V0.7 also introduces a Task-revision freshness rule for Product Acceptance that is not established by the existing implementation and must be returned to the Owner as a business decision.

V0.7 is **not ready for Owner Acceptance**. This verdict applies only to V0.7; it does not alter the historical V0.6 verdict.

## 2. Source baseline and evidence

### 2.1 Fresh baseline

The latest commit search for `Idevance/ai-pm` master returned `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. The following source paths were fetched at that exact ref.

| Path | Blob SHA | Verified fact |
|---|---|---|
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` | Base `delivery.task.project_id NOT NULL`; `task_acceptance_criterion.project_id NOT NULL`; `task_knowledge_ref.project_id NOT NULL`; `task_policy_override.project_id NOT NULL`; Project-keyed repository/other execution records |
| `migrations/0042_task_revision.sql` | `024ad98e84e77540c31d4a52554d6c9ddf64f228` | `task_revision.project_id NOT NULL`; current revision pointer and Run revision reference |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | `task_product.project_id NOT NULL`; active beneficiary partial unique index |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` | `task_product_acceptance.project_id NOT NULL`; append-only acceptance table |
| `migrations/0050_task_code.sql` | `0b48a04a167597990705b2b3cfb630cf484bd013` | Task code uniqueness and allocation partitioned by Project |
| `crates/pm-application/src/pm_write/task.rs` | `d8b5a91117a3b9140b919295e22bb67264d6e17a` | Task create requires a Project; direct update reads Project and writes Project audit; criteria replacement is Project-keyed; direct status path does not call Product acceptance gate |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Beneficiary add/withdraw and acceptance still read mandatory Task Project; acceptance app method accepts optional caller-supplied `accepted_by`; completion gate currently evaluates active `task_product` rows only |
| `crates/pm-application/src/command_executor/transition.rs` | `8f425c6a962e60d41fcbcc9695ba250a31e107b6` | Shared command transition uses Project graph lock/Project-keyed Task lookup and invokes acceptance gate for Completed |
| `crates/pm-application/src/task_dependency.rs` | `c568f1e380d3ab4900252b56bf331a7a70a78e8e` | Project-local dependency graph and advisory lock |
| `crates/pm-application/src/run_dispatch/claim.rs` | `a6761b5ba2392e36949b1c5b281e4e10c977f77b` | Claim lock order Project → Run → Task, then Product gate |
| `apps/pm-api/src/pm_tasks.rs` | `0659da26d229a13a4b9d6b592a52a59d5cce5e01` | Task detail, revisions, schedule and manual completion handlers use `require_task_project` |
| `apps/pm-api/src/pm_writes.rs` | `d4621c011e431d8cd61702d9430e9937ae58cc6f` | REST Task creation/update handlers; update uses `require_task_project`; REST creation remains human-gated |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` | Product links, Product Acceptance and Task traceability handlers all use Project visibility |
| `apps/pm-api/src/task_dependencies.rs` | `de555a080d3f1eaccbf5d5f4739fc07c2d001ff5` | Task dependency routes use Task→Project visibility |
| `apps/pm-api/src/task_repositories.rs` | `d71bc7d07e476d78381fbbd4882e3ab62bcfa77c` | Task repository routes use Task→Project visibility |
| `apps/pm-api/src/pm_acceptance.rs` | `04054bb63874f4c05c69df2085b45e7fd30d6fc2` | Review findings, criterion verdicts and review approvals are Task routes gated by Project visibility |
| `apps/pm-api/src/pm_delivery.rs` | `d6da48f8b9d568f69ee945165c9e04f9a4625b9c` | Task delivery endpoint uses `require_task_project` |
| `apps/pm-api/src/pm_execution.rs` | `107152b3d249f06875881165867e7a67ce7718e5` | Task collaboration endpoint exists; Run-associated endpoints remain Project-bound |\n| `apps/pm-api/src/pm_traceability.rs` | `5a07c707007c8dec92f25270f759caec1d4f6980` | Task criterion delivery-reference/supportive/mismatch endpoints resolve Task→Project |\n| `crates/pm-application/src/pm_write/task_revision.rs` | `ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f` | Revision snapshot writer reads Project from Task and inserts mandatory Project provenance |
| `apps/pm-api/src/pm_runs.rs` | `351468f869b745f0fc45e71699e07357eb16e1f6` | Run listing/detail/events/authorization routes are Project-scoped |
| `apps/pm-api/src/pm_plans.rs` | `69cc493290293c8064e59edb4f8cde2c7b2bbbdf` | TaskPlan route family is Project-rooted |
| `crates/pm-application/src/work_item.rs` | `659fb3d3feebc468220430ef4e3efb95ecbb2382` | Work Item registry/activity supports optional Project provenance at helper boundary; V0.7 still needs exact registry identity/Owner Product storage mapping |

### 2.2 WorkPackage migration inventory

The six relevant migrations were freshly fetched and table declarations counted:

| Migration | Physical tables |
|---|---:|
| 0068 WorkPackage domain | 9 |
| 0070 evidence/evaluation | 5 |
| 0071 milestone acceptance | 4 |
| 0072 traceability | 3 |
| 0073 defect triage | 2 |
| 0074 milestone acceptance signing | 0 new tables; alters existing acceptance/signing schema |
| **Total** | **23 physical tables** |

The 22 direct WorkPackage-related/reference objects remain 9+5+4+3+1 `defect_ref`; `defect_triage` is a downstream consumer and not counted as a direct WP reference object. This matches the candidate's stated 22-object distinction. The migration-0074 change remains a separate compatibility dependency and must not be omitted.

## 3. Findings

### M-01 — Unbound Task child persistence still lacks a complete physical table/consumer map

**Severity:** Major  
**Disposition:** V0.6 M-01 remains OPEN.

V0.7 §17 improves the logical model, but it is not yet a sufficient target mapping for the actual schema.

Verified current physical constraints include:

- Base `delivery.task.project_id` is NOT NULL in `migrations/0001_baseline.sql`.
- `delivery.task_acceptance_criterion.project_id` is NOT NULL in the same baseline.
- `delivery.task_knowledge_ref.project_id` and `delivery.task_policy_override.project_id` are also NOT NULL.
- `delivery.task_revision.project_id` is NOT NULL in migration 0042.
- `delivery.task_product.project_id` is NOT NULL in migration 0044.
- `delivery.task_product_acceptance.project_id` is NOT NULL in migration 0045.

The V0.7 table covers revision, generic criteria, beneficiary, acceptance, revision pointer, evidence and execution-only records, but does not enumerate every existing child table and consumer with physical field/FK/index treatment. In particular, the target map does not individually disposition `task_requirement`, `task_knowledge_ref`, `task_waiting`, `task_policy_override`, `task_supersession`, `acceptance_criterion_verdict`, and all Project-keyed audit/activity/registry relationships. Criteria is described as a generic family rather than a concrete mapping for the existing `task_acceptance_criterion` table and its dependent verdict/evidence references.

The application paths confirm this is not just a DDL concern:

- `pm_write::update_task` replaces criteria using `project_id`, writes Project audit and calls `snapshot_and_insert`.
- `snapshot_and_insert` selects `project_id` from Task and inserts it into `task_revision`.
- `add_task_product`, `withdraw_task_product` and `record_product_acceptance` read Task `project_id`, write Project provenance and use Project-scoped audit/activity.
- Work Item registry helper supports optional Project provenance, but the V0.7 target still needs to specify how Owner Product is stored, resolved and projected without a Project.

**Required remediation:**

1. Produce a physical inventory for every Task-related table and all direct consumers/writers, including all FKs, unique/partial indexes, NOT NULL columns, tenant anchors, triggers and source references.
2. For each table, specify whether it is Owner-scoped, Execution-scoped or Source-provenance-scoped; give exact logical/physical key, nullable provenance fields, tenant-safe FK and history behavior.
3. Explicitly map `task_acceptance_criterion` and dependent verdict/evidence records, `task_requirement`, `task_knowledge_ref`, `task_waiting`, `task_policy_override`, `task_supersession`, audit/activity and WorkObject/Work Item registry.
4. Specify the current-revision pointer's same-Task/same-tenant referential integrity, and the exact Task/Revision/Run reference treatment.
5. Do not claim M-01 closed until C-1 physical inventory and the corresponding schema/application compatibility review are complete.

### M-02 — Existing Task API/auth migration is not route-complete or endpoint-specific

**Severity:** Major  
**Disposition:** V0.6 M-02 remains OPEN.

V0.7 §18 has a useful route-family matrix, but the requested exact method/path inventory is still missing. The following existing Task surfaces were verified at the current source HEAD and remain Project-gated:

- `GET /v1/pm/tasks/{task_id}`, `GET /v1/pm/tasks/{task_id}/revisions`, `PATCH /v1/pm/tasks/{task_id}/schedule`, `POST /v1/pm/tasks/{task_id}/transitions` — `pm_tasks.rs`.
- `POST /v1/pm/tasks`, `PATCH /v1/pm/tasks/{task_id}` — `pm_writes.rs`. The application create path currently rejects a missing `project_id`; the candidate needs to state how the legacy Project Task create contract and the new Product-native create contract coexist.
- `GET/POST /v1/pm/tasks/{task_id}/products`, `DELETE /v1/pm/tasks/{task_id}/products/{product_id}`, `GET/POST /v1/pm/tasks/{task_id}/product-acceptances`, `GET /v1/pm/tasks/{task_id}/traceability` — `task_products.rs`.
- `GET/POST /v1/pm/tasks/{task_id}/dependencies`, `DELETE /v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id}` — `task_dependencies.rs`.
- `GET/POST /v1/pm/tasks/{task_id}/repositories`, `DELETE /v1/pm/tasks/{task_id}/repositories/{repository_id}` — `task_repositories.rs`.
- `GET /v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs`, `POST /v1/pm/tasks/{task_id}/criteria/{criterion_id}/supportive`, `GET /v1/pm/tasks/{task_id}/delivery-ref-mismatches` — `pm_traceability.rs`.
- `GET /v1/pm/tasks/{task_id}/review-findings`, `GET /v1/pm/tasks/{task_id}/criterion-verdicts`, `GET /v1/pm/tasks/{task_id}/review-approvals` — `pm_acceptance.rs`.
- `GET /v1/pm/tasks/{task_id}/delivery` — `pm_delivery.rs`.
- `GET /v1/pm/tasks/{task_id}/collaboration` — `pm_execution.rs`.
- Project-rooted TaskPlan endpoints in `pm_plans.rs`, plus Run listing/detail/events/authorization endpoints in `pm_runs.rs`, remain execution-context surfaces and must be explicitly classified as unavailable pre-bind or independently source-authorized.

The matrix also does not yet provide exact MCP tool names, REST aliases, route-to-application-service mapping, or complete internal intake/import/scheduler/administrative callers. V0.7 acknowledges this as C-1 work, so M-02 cannot be closed by the current candidate.

**Required remediation:**

1. Add a method/path/handler/source-file inventory for every Task route, including read-only projections and nested Task subresources.
2. For each endpoint, specify pre-bind behavior, owner predicate, tenant/non-disclosing behavior, whether execution Project visibility is additionally required, and typed precondition/error behavior.
3. Distinguish Owner-authorized Task metadata from Project-owned artifacts; do not make Project execution authorization a blanket condition for all Product-owned Task reads.
4. Add exact REST/MCP/intake/scheduler/internal call graph and status-write path census.
5. Add negative tests for Product Owner access, non-member denial, unrelated Project artifact denial, cross-tenant non-disclosure and unbound execution-only endpoint denial.

### m-01 — Application acceptance boundary still permits accepted_by to differ from authenticated actor

**Severity:** Minor  
**Disposition:** V0.6 m-01 remains OPEN pending explicit application-level enforcement.

In `crates/pm-application/src/task_products.rs`, `record_product_acceptance`:

- verifies that `actor` is a human via `requirement::require_human`;
- checks Product membership using `accepted_by.unwrap_or(actor.principal_id)`;
- persists the original `accepted_by` argument.

Thus an application caller can provide a different Product Member as `accepted_by` while the authenticated `actor` is another human. The current REST adapter passes `Some(principal.principal_id)`, so this is not evidence that the current HTTP body permits caller spoofing; it is an application-boundary contract weakness.

V0.7 says to reject a mismatched compatibility field, but it must apply this rule to the actual application function contract: remove the independent actor argument or require `accepted_by == actor.principal_id` and persist only the verified principal. The `source` workflow-origin field must remain separate from actor identity.

### O-01 — Task-revision freshness rule for Product Acceptance requires Owner decision

V0.7 §17.5 says acceptance for an older Task revision does not satisfy the completion gate after the Task contract changes. The current `acceptance_gate` orders latest acceptance by Product and does not compare `task_revision_id` with `current_task_revision_id`; the optional revision reference is currently evidence metadata rather than a gate predicate.

This is a material acceptance-policy change, not merely a persistence detail. The Owner-confirmed principles in V0.7 do not establish this freshness rule. Return the exact choice to the Owner before treating it as a normative rule. Do not silently change the existing latest-decision behavior.

### O-02 — Product-native creation and Owner Product acceptance need explicit compatibility semantics

The current `create_task` application path requires `project_id`; the current Product Acceptance application path requires an active explicit `task_product` row; the current completion gate evaluates only active `task_product` rows. V0.7 proposes new Owner Product intrinsic participation and no synthetic beneficiary row, but the exact cutover behavior for existing callers, historical tasks, empty participant sets and old acceptance history needs an explicit compatibility matrix and parity evidence. This is partly covered by C-1/C-4 and is not independently proven by the candidate.

## 4. Lock/concurrency review

The proposed local lock protocol is conceptually coherent at the stated level:

- Project graph lock precedes Task row lock for bound graph mutations.
- Run claim preserves Project → Run → Task → sorted Product.
- Task/Product participant mutations are proposed as Task → sorted Product.
- Product lifecycle writes are described as Product-only, with no reverse Task acquisition.

No new definite local lock inversion was proven from the reviewed source excerpts. However, current application writers do not yet implement the proposed participant protocol: beneficiary add reads Task then locks Product without first locking Task; withdraw updates beneficiary rows without Task/Product locks; acceptance reads Task/beneficiary and appends without Task/Product locks; completion gate reads participant and acceptance rows without participant-set locks. Product–Project link withdrawal, WorkPackage Primary assignment and Git projection remain outside a verified global lock census.

**C-3 remains OPEN.** This review does not certify global deadlock freedom.

## 5. V0.6 finding disposition

| V0.6 finding | V0.7 disposition |
|---|---|
| M-01 unbound child-record persistence | **OPEN** — logical mapping improved; physical table/consumer inventory incomplete |
| M-02 Task API/auth migration | **OPEN** — route-family matrix improved; exact endpoint and internal path census incomplete |
| m-01 acceptance actor identity | **OPEN** — wording improved; application function still permits identity mismatch |

## 6. WorkPackage object inventory and inherited conditions

- Migration 0068: 9 tables.
- Migration 0070: 5 tables.
- Migration 0071: 4 tables.
- Migration 0072: 3 tables.
- Migration 0073: `defect_ref` plus downstream `defect_triage`; only `defect_ref` is included in the 22 direct WP-related/reference object count.
- Migration 0074: acceptance signing schema changes remain a direct compatibility dependency.

Inherited conditions remain unchanged:

- **C-1 Inventory — OPEN.** Complete physical Task table, route, writer, reader, event, audit/activity, registry and WP consumer census not complete.
- **C-2 Authorization — OPEN.** Exact endpoint predicates and negative tests not complete.
- **C-3 Concurrency — OPEN.** Global Project/Task/Product/link/WP/Git lock census not complete.
- **C-4 Expand/contract — OPEN.** Exact migration order, dual-read/write windows, idempotent backfill, checksums, rollback and observability not approved.
- **C-5 Product Git projection — OPEN.** Namespace, identity, owner-scope ledger and locking unresolved.
- **Evidence contract drift — OPEN.** Migration-0070 evidence identifiers/revision/URI still require reconciliation with DEV-PLAN-004 opaque source-key/receipt contract.

## 7. Final recommendation

**NEEDS REVISION — 0 Critical / 2 Major / 1 Minor / 2 Observation.**

V0.7 should not proceed to Owner Acceptance. A V0.8 documentation remediation should:

1. Close M-01 with a complete physical child-table and consumer mapping, not just logical record families.
2. Close M-02 with exact route/method/handler and internal-call inventory plus per-endpoint Owner/Project/source authorization behavior.
3. Enforce actor identity at the application boundary.
4. Return the Task-revision freshness rule for Product Acceptance to the Owner for explicit decision.
5. Keep C-1…C-5 and evidence contract drift OPEN until independently evidenced.

No implementation authorization is implied. No ai-pm code, schema, migration, API, test, Figma, merge, release or deployment changes were made.
