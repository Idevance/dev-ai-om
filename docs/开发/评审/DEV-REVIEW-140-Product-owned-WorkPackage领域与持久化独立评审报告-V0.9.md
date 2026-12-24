# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.9

- Date: 2026-12-24
- Verdict: **NEEDS REVISION**
- Findings: **0 Critical / 1 Major / 1 Minor / 2 Observation**
- Candidate: [Product-owned WorkPackage V0.9](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.9.md)
- Candidate blob SHA: `68046e3fb4d7877b215bd83f4680a4d7705db5f0`
- Candidate delivery/refinement commits: `c473f7191fae12f039e75b7d7ed0d92634d4a69f`, `7af28ed6a3b37cac23cee2fbf1aa0b2c452e4eae`, `2533f8d2a737e7adab575159a9a2e9a987509727`
- Governance repository baseline before report: `Idevance/dev-ai-om/main@05b5f8bf0e5386958093d376ab2bf7d475ab7361`
- Implementation repository: `Idevance/ai-pm`, `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26` (freshly rechecked; matches V0.9 pins).
- Review mode: read-only implementation-source review. This report is a governance-document write only. No ai-pm source/schema/API/test writes, PR, merge, release or deployment.

## 1. Executive result

V0.9 materially responds to the V0.8 review:
- the delivery-ref route is correctly recorded as POST;
- Task list GET and Task policy-override PUT/DELETE are now included;
- the candidate distinguishes current Project guards from the desired Owner-first target;
- the physical inventory names several concrete Task-reference records omitted by V0.8;
- O-01 remains undecided and C-1…C-5/evidence-contract drift remain open.

However, V0.9 still has one Major inventory defect: **`delivery.task_repository` is a concrete baseline table with a direct composite FK to `delivery.task(project_id, id)`, but it is absent from the physical inventory table.** The route matrix includes its API, but the physical persistence inventory only groups “TaskPlan / repository / baseline records”; this is insufficient for the exact table-by-table inventory required by C-1.

The candidate also understates known schema facts for `delivery.acceptance_criterion_verdict` and omits the related `delivery.review_finding` dependent record. These are not direct Task-ID columns, but both have explicit Project-scoped FKs to Task acceptance criteria and/or Task Runs and therefore need accurate indirect-reference classification. The current candidate says the verdict's exact physical schema is not established, although the pinned baseline contains its full table definition and FK constraints.

The V0.8 M-02 targeted corrections are verified. The complete route and non-HTTP caller census remains open, as V0.9 correctly acknowledges. The authenticated-actor mismatch remains an implementation conformance gate. No Owner business decision is inferred.

## 2. Fresh source baseline and pinned evidence

The current `ai-pm/master` ref resolves to `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; the V0.9 candidate source baseline is therefore still current at review time.

| Path | Blob SHA | Verified evidence |
|---|---|---|
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` | Baseline Task tables, `task_repository`, `acceptance_criterion_verdict`, `review_finding`, and FK constraints |
| `migrations/0013_task_run_event.sql` | `bec35e8e03f9dc36db3f8484a05fad19f6694ef9` | Task Run event ledger with Task ID |
| `migrations/0042_task_revision.sql` | `024ad98e84e77540c31d4a52554d6c9ddf64f228` | Task revision and Task/Run revision pointers |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | Task Product and Run dependency snapshot |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` | Product Acceptance physical schema |
| `migrations/0052_issue_risk_blocker.sql` | `d24fc6b9f070cbe2851387286ec0129943f298ce` | Blocker Task reference |
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` | WorkPackage Task membership composite FK |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` | Task criterion delivery reference |
| `migrations/0073_defect_triage.sql` | `8ab2b718f787096e1198de2cc6a1433c5944e2d8` | Defect Task reference |
| `apps/pm-api/src/pm_traceability.rs` | `5a07c707007c8dec92f25270f759caec1d4f6980` | Delivery-ref route is POST |
| `apps/pm-api/src/pm_lists.rs` | `25009bfd6664659e581812a7dcfa28e90be40ce3` | Task list GET and Task create/update routes |
| `apps/pm-api/src/ai_team_policies.rs` | `c96e3276dfd69ccbe917080f085eff6a6b550b7f` | Policy-override PUT/DELETE route |
| `apps/pm-api/src/task_repositories.rs` | `d71bc7d07e476d78381fbbd4882e3ab62bcfa77c` | Task repository route and Project guard |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Product Acceptance actor handling |

The migration tree at this HEAD includes migrations `0001` through `0075`. Relevant Task-bearing migrations named above were fetched at the exact HEAD; the baseline DDL and FK sections were inspected directly. No source pin was inferred from a prior review.

## 3. Findings

### M-01 — Physical inventory still omits a direct Task-reference table and misstates dependent schema facts

**Severity:** Major  
**Disposition:** V0.8 M-01 is only partially addressed; M-01 and C-1 remain OPEN.

The V0.9 physical inventory table (§3) names many additional records, but omits `delivery.task_repository`. The pinned baseline defines it at `migrations/0001_baseline.sql` around lines 1837–1849 with:
- `task_id uuid NOT NULL`;
- `project_id uuid NOT NULL`;
- `repository_id uuid NOT NULL`;
- `tenant_id uuid NOT NULL`;
- repository write/base/path/role fields;
- a composite FK `(project_id, task_id) REFERENCES delivery.task(project_id, id) ON DELETE CASCADE` (baseline around lines 8626–8630).

This is a direct Task reference and a Project execution/resource binding. The candidate already lists the corresponding repository REST routes and states they are unavailable pre-bind, but the physical table itself is not named. Grouping it under “TaskPlan / repository / baseline records” does not satisfy the candidate's own per-physical-table C-1 requirement.

The candidate's `acceptance_criterion_verdict` row also says its exact physical schema is not established. That is contradicted by the same pinned baseline:
- `delivery.acceptance_criterion_verdict` is defined around lines 1407–1424;
- it contains `tenant_id`, `project_id`, `criterion_id`, `review_run_id`, verdict/evidence/actor/timestamp columns;
- composite FK `(project_id, criterion_id)` points to `delivery.task_acceptance_criterion(project_id, id)`;
- composite FK `(project_id, review_run_id)` points to `delivery.task_run(project_id, id)` with `ON DELETE CASCADE`;
- `(tenant_id, project_id)` points to `core.project(tenant_id, id)`.

It does not have a direct `task_id` column; it is an indirect criterion/Run-dependent review record. This distinction matters: do not describe it as a direct Task FK, but do record the exact schema and its indirect Task dependency.

The related `delivery.review_finding` is also defined in baseline around lines 1660–1678. Its nullable `criterion_id` references `delivery.task_acceptance_criterion(project_id, id)`; its `review_run_id` references `delivery.task_run(project_id, id)` with `ON DELETE CASCADE`; and it is tenant/Project anchored. V0.9 does not name this dependent record in the physical inventory.

**Required remediation:**
1. Add `delivery.task_repository` as a named physical row with its columns, tenant/Project anchor, composite Task FK and delete action; classify it as Project execution/resource scope and unavailable pre-bind.
2. Correct `acceptance_criterion_verdict` to an exact, source-grounded indirect-reference classification with its actual columns and FK targets; do not label its schema unknown.
3. Add `delivery.review_finding` as an indirect criterion/Run-dependent review record and document its FK/tenant/Project scope.
4. Reconcile the full baseline Task-reference list again, distinguishing direct Task ID/FK, Task-Run-mediated, criterion-mediated, and polymorphic/registry references.
5. Keep C-1 OPEN until the complete physical schema and application consumer census is independently verified.

### m-01 — Product Acceptance actor identity remains an implementation conformance gap

**Severity:** Minor  
**Disposition:** Correctly retained as OPEN; no implementation change is expected in this documentation-only review.

The pinned application function `record_product_acceptance` accepts `accepted_by: Option<Uuid>`, uses `accepted_by.unwrap_or(actor.principal_id)` for its Product membership check, then binds the original optional `accepted_by` into the persisted row. Thus the application boundary can still accept an actor identity distinct from the authenticated actor. The V0.9 candidate correctly preserves the authenticated-human-only target contract and does not claim the code has been fixed.

Required implementation gate remains: remove caller authority over actor identity or reject mismatch at the application boundary, persist only the authenticated human principal, and test this directly at the application layer. This review does not authorize implementation.

### O-01 — Acceptance revision freshness remains an Owner decision

**Severity:** Observation  
**Disposition:** Correctly OPEN; no option selected.

V0.9 preserves Option A and Option B and does not add a normative freshness predicate. The review does not choose either policy. Current legacy behavior remains a compatibility fact only, not implied Owner approval of Option B.

### O-02 — Legacy compatibility and cutover matrix remains a proposal, not parity evidence

**Severity:** Observation  
**Disposition:** Correctly OPEN.

V0.9's expanded physical inventory is not row-level migration/parity evidence. Existing Project provenance, beneficiary history, Product Acceptance history, revision/criterion identity, and Project-rooted execution records still require cohort analysis, read parity, backfill/rollback design and explicit rollout approval. C-4 remains OPEN.

## 4. V0.8 finding disposition

| V0.8 finding | V0.9 disposition |
|---|---|
| M-01 Task-reference inventory omissions | **Partially addressed / OPEN** — many rows added, but `delivery.task_repository` remains omitted and indirect review-record schema is inaccurate/incomplete |
| M-02 delivery-refs method and route omissions | **Targeted corrections verified** — delivery-refs is POST; Task list GET and policy-override PUT/DELETE are present. Full route/caller census remains OPEN under C-1/C-2 |
| m-01 acceptance actor mismatch | **Correctly retained OPEN** — current application boundary still permits mismatch |
| O-01 acceptance revision freshness | **Correctly returned to Owner** — unresolved |
| O-02 legacy compatibility/cutover | **Correctly retained OPEN** — no parity proof claimed |

The V0.9 route method and the two added route families were verified against exact router registrations. This does not close the wider route/caller inventory. Task detail/revision/schedule/transition, Product beneficiary/acceptance, Task repository, traceability, policy override and review endpoints still contain Project-bound guards in the current implementation; V0.9 appropriately describes Owner-first as target behavior, not current behavior.

## 5. Inherited conditions and final assessment

- C-1 physical schema, route, handler and consumer census: **OPEN**.
- C-2 endpoint-specific authorization and negative tests: **OPEN**.
- C-3 global concurrency/lock census and race tests: **OPEN**.
- C-4 expand/contract, parity, backfill and rollback: **OPEN**.
- C-5 Product Git projection: **OPEN**.
- Evidence contract drift: **OPEN**.
- O-01: Owner decision required; no decision inferred.
- Owner Acceptance: **not granted**.
- Implementation authorization: **not granted**.

V0.9 is **not ready for Owner Acceptance** because M-01 remains Major. The next bounded step is a V0.10 documentation-only correction of the physical inventory and dependent review records, followed by a fresh independent review. Do not modify ai-pm source, schema, API or tests without explicit authorization.
