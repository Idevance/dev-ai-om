# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.8

- Date: 2026-12-24
- Verdict: **NEEDS REVISION**
- Findings: **0 Critical / 2 Major / 1 Minor / 2 Observation**
- Candidate: [Product-owned WorkPackage V0.8](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md)
- Candidate blob SHA: `5eef5682942a4a80b3e906d7072401e6c47891c6`
- Candidate delivery commit: `32ab3604a885c80fadd1283adc18b8d7d8532a73`
- Governance repository baseline before report: `Idevance/dev-ai-om/main@320d0d003b290c8e692342cbf0cbc78c1208b609`
- Implementation repository: `Idevance/ai-pm`, default branch `master`, freshly rechecked HEAD `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Review mode: read-only implementation-source review. No ai-pm writes, schema/API/test changes, PR, merge, release or deployment. This report is a governance-document write only.

## 1. Executive result

V0.8 is materially better than V0.7: it separates verified facts from unknowns, explicitly leaves C-1…C-5 and evidence-contract drift open, states the authenticated-human actor target, and correctly returns O-01 to the Owner rather than selecting a freshness policy.

However, V0.8 is **not ready for Owner Acceptance**. Two Major issues remain:

1. The physical inventory is correctly labelled a minimum, but it still omits several concrete Task-referencing persistence objects that are present in the pinned baseline. Some are execution-only, but they still need exact names, FK/identity treatment and explicit pre-bind disposition before C-1 can be closed.
2. The supposedly verified route matrix contains a wrong HTTP method for delivery refs and does not yet enumerate all currently registered Task-facing routes. In particular, Task list and policy-override endpoints are live and relevant to the Owner/Execution split.

The acceptance actor contract is now normatively clear in V0.8, but the current application implementation still permits `accepted_by` to differ from the authenticated human actor. O-01 is accurately left undecided. No new Owner business decision is inferred by this review.

## 2. Fresh source baseline and pinned evidence

The GitHub `master` ref and commit endpoint both resolve to `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. The following files were fetched at that exact commit.

| Path | Blob SHA | Evidence |
|---|---|---|
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` | Base schema; direct Task ID references and Project NOT NULL columns |
| `migrations/0013_task_run_event.sql` | `bec35e8e03f9dc36db3f8484a05fad19f6694ef9` | `delivery.task_run_event` and its Task reference |
| `migrations/0042_task_revision.sql` | `024ad98e84e77540c31d4a52554d6c9ddf64f228` | `task_revision.project_id NOT NULL`, revision pointer and Run revision reference |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | `task_product.project_id NOT NULL`; run dependency snapshot table |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` | `task_product_acceptance.project_id NOT NULL`; nullable `accepted_by` |
| `migrations/0052_issue_risk_blocker.sql` | `d24fc6b9f070cbe2851387286ec0129943f298ce` | `delivery.blocker.blocked_task_id REFERENCES delivery.task(id)` |
| `apps/pm-api/src/pm_traceability.rs` | `5a07c707007c8dec92f25270f759caec1d4f6980` | Delivery-ref route is POST, not GET |
| `apps/pm-api/src/pm_lists.rs` | `25009bfd6664659e581812a7dcfa28e90be40ce3` | Task list GET, Task create POST and Task update PATCH registrations |
| `apps/pm-api/src/ai_team_policies.rs` | `c96e3276dfd69ccbe917080f085eff6a6b550b7f` | Task policy-override PUT/DELETE route |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` | Product link/acceptance routes still require Task→Project visibility |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Acceptance actor mismatch and Project-bound reads/writes |
| `apps/pm-api/src/pm_tasks.rs` | `0659da26d229a13a4b9d6b592a52a59d5cce5e01` | Task detail/revisions/schedule/transitions routes and Project guard |
| `apps/pm-api/src/pm_acceptance.rs` | `04054bb63874f4c05c69df2085b45e7fd30d6fc2` | Review-finding/verdict/approval Task reads remain Project-gated |
| `apps/pm-api/src/routes.rs` | `99cbf06cde11b4eb772091bd502597ce42ac6e84` | Router composition and registered route modules |

The candidate itself was freshly fetched at blob `5eef5682942a4a80b3e906d7072401e6c47891c6`. No source pin from V0.7 was accepted without re-fetching.

## 3. Findings

### M-01 — Physical Task-reference inventory still omits concrete persistence objects

**Severity:** Major  
**Disposition:** V0.7 M-01 is partially addressed, but C-1 and M-01 remain OPEN.

V0.8 §3 (lines 38–55) explicitly calls its inventory a minimum and §3.1 requires a future exhaustive census. That qualification is correct. The current source audit nevertheless identifies concrete records that should be named in the candidate's inventory, rather than left implicit in broad “Run / claim / attempt / dispatch” or “execution artifacts” families.

In `migrations/0001_baseline.sql`, direct Task references include:

- `delivery.continuation` — `task_id`, lines 1427–1441;
- `delivery.interaction_response` — `task_id`, lines 1448–1461;
- `delivery.task_checkpoint` — `task_id`, lines 1733–1746;
- `delivery.task_interaction` — `task_id`, beginning line 1770;
- `delivery.worker_command` — `task_id`, beginning line 2236;
- `governance.review_approval` — `task_id`, beginning line 2550.

Additional concrete relations include:

- `delivery.blocker.blocked_task_id` references `delivery.task(id)` in migration 0052, lines 66–72;
- `delivery.task_run_event` is introduced in migration 0013 and stores `task_id`;
- `delivery.task_run_dependency_snapshot` is introduced in migration 0044 and stores Task/predecessor Task IDs;
- `delivery.task_repository` exists in the baseline and is only grouped generically in V0.8 §3.5;
- `delivery.task_dependency` exists in the baseline and is only grouped generically in V0.8 §3.5.

These objects do not all need to become available to an unbound Product-native Task. Most interaction, checkpoint, worker-command, Run, approval and snapshot records are execution/review scoped and should likely remain unavailable until binding. The issue is that the candidate must name and classify them, identify the authoritative Task/Run/Project/tenant anchors, and preserve their history; “execution-only” as a family does not establish that treatment.

The V0.8 list also does not enumerate the full consumer relationship for `delivery.blocker`, even though its direct FK means Task identity migration can affect blocker integrity and read models.

**Required remediation:**

1. Add every concrete Task-ID/FK table and relation found by schema search, including the objects above.
2. For each, record migration/blob, Task reference kind, Project/tenant columns, FK and delete behavior, indexes/uniqueness, writers/readers and whether it is Owner-, Execution- or Source-provenance-scoped.
3. Explicitly classify execution-only records as unavailable pre-bind and define how their existing rows remain attached to the immutable Task identity after migration.
4. Include indirect consumers such as blocker, review approval, Task Run event/snapshot, interaction and worker-command projections.
5. Keep C-1 OPEN until a complete schema + code consumer census is independently checked.

### M-02 — Route matrix has a wrong method and omits currently registered Task routes

**Severity:** Major  
**Disposition:** V0.7 M-02 is partially addressed, but the exact route inventory is not yet reliable or complete.

V0.8 §4, line 93 lists `GET /v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs`. At the pinned HEAD, `apps/pm-api/src/pm_traceability.rs` lines 392–395 registers this path with **POST** (`post(save_delivery_ref)`). The same router registers the supportive route with POST and delivery-ref-mismatches with GET. The method error must be corrected before the table can be treated as a verified route inventory.

The current source also contains Task-facing routes absent from the §4 matrix:

- `GET /v1/pm/tasks` — Task list, `apps/pm-api/src/pm_lists.rs` line 39;
- `PUT /v1/pm/tasks/{task_id}/policy-override` and `DELETE` on the same path — `apps/pm-api/src/ai_team_policies.rs` route registration around lines 59–70.

V0.8 §4.2 lists Task list/search and criteria CRUD as unenumerated, but does not name the policy-override endpoint. Other route families and callers also remain open as V0.8 already acknowledges: TaskPlan, Run, MCP, intake/import, scheduler, event, administrative and internal application paths.

The existing authorization behavior remains Project-bound in important handlers. For example, `apps/pm-api/src/task_products.rs` uses its local `require_task_project` helper and `require_project_visible` for Product link and Product Acceptance endpoints; `pm_tasks.rs` uses `require_task_project` for Task detail/revisions/schedule/transitions; and `pm_acceptance.rs` resolves the Task Project before review-related reads. V0.8 describes the desired Owner-first target, but it must distinguish this target from current behavior and complete the endpoint/caller inventory.

**Required remediation:**

1. Correct the delivery-refs method to POST and verify every method against router registration, not comments or older interface matrices.
2. Add Task list and policy-override routes, plus all remaining registered Task-facing aliases and nested resources.
3. For every route, record registration module, handler, application service, current guard, target Owner predicate, Project-artifact gate and pre-bind behavior.
4. Keep exact MCP, intake/import, scheduler, event, direct application and administrative caller census open until backed by repository-wide evidence and negative tests.
5. Keep C-1/C-2 OPEN.

### m-01 — Product Acceptance actor identity target is clear, but current application code still permits mismatch

**Severity:** Minor  
**Disposition:** V0.7 m-01 is addressed as a design statement; implementation conformance remains OPEN.

V0.8 §5 (lines 130–142) correctly states that the authenticated human principal must be the sole persisted accepting actor and that any compatibility field must be rejected on mismatch at the application boundary.

The current `crates/pm-application/src/task_products.rs` implementation does not yet satisfy this rule:

- `record_product_acceptance` accepts `accepted_by: Option<Uuid>` (around line 381);
- membership is checked against `accepted_by.unwrap_or(actor.principal_id)` (line 422);
- the original `accepted_by` is persisted (lines 455–469).

Therefore a caller can supply a different Product Member while the authenticated `actor` is another human. The current REST adapter passing the authenticated principal does not remove this application-boundary weakness. V0.8 does not claim implementation has changed, so this is a pending implementation conformance condition, not a reason to infer that V0.8 silently changed source.

**Required disposition:** retain as an implementation acceptance test: remove the independent field or reject mismatch and persist only `actor.principal_id`; test the application boundary directly.

### O-01 — Revision freshness policy is correctly returned to Owner

**Severity:** Observation  
**Disposition:** Correctly OPEN; no reviewer decision.

V0.8 §6 (starting line 144) accurately presents Option A and Option B and explicitly forbids introducing a new freshness predicate before Owner decision. Current `acceptance_gate` in `crates/pm-application/src/task_products.rs` selects the latest acceptance per active Product by `created_at, id`; it does not compare the acceptance's `task_revision_id` with `task.current_task_revision_id`.

The existing behavior is a compatibility fact, not implicit Owner approval of Option B. This review makes no recommendation that chooses A or B. O-01 remains an explicit Owner decision gate.

### O-02 — Compatibility matrix is useful but not yet source-parity evidence

**Severity:** Observation  
**Disposition:** Partially addressed; C-1/C-4 remain OPEN.

V0.8 §7 provides a useful no-inference matrix for legacy Project-owned Tasks, uncertain ownership, historical beneficiaries/acceptances and new Product-native Tasks. It correctly prohibits inferring Product ownership from historical `task_product` rows.

However, current application paths still assume a non-null Task Project in revision snapshot creation, beneficiary add/withdraw and Product Acceptance; Product Acceptance also currently requires an active explicit `task_product` row. The matrix is a target proposal, not proof that existing rows and callers can be dual-read or cut over without behavior changes. Preserve its candidate status and require cohort counts, row-level provenance, parity and rollback evidence in C-1/C-4.

## 4. V0.7 finding disposition and inherited conditions

| V0.7 finding | V0.8 disposition |
|---|---|
| M-01 physical Task child inventory | **Partially addressed / OPEN** — named minimum exists, but concrete Task-reference objects and consumers remain omitted |
| M-02 exact route and internal caller inventory | **Partially addressed / OPEN** — matrix exists, but one method is wrong and current routes are missing |
| m-01 acceptance actor mismatch | **Design rule addressed; implementation OPEN** — current application still accepts/persists a different actor |
| O-01 revision freshness | **Correctly returned to Owner** — unresolved by design |
| O-02 compatibility/cutover | **Partially addressed / OPEN** — matrix exists; parity and source conversion are unproven |

C-1, C-2, C-3, C-4, C-5 and evidence-contract drift all remain **OPEN**. No condition is closed by this review. The Owner-confirmed domain principles in V0.8 §1 remain unchanged and are not challenged.

## 5. Final assessment and next gate

- V0.8 is **not ready for Owner Acceptance** because M-01 and M-02 remain Major.
- The next bounded step is a V0.9 documentation-only correction: complete the named Task-reference inventory, correct and expand the route matrix, and retain all source/implementation gaps as explicit conditions.
- O-01 must remain open until the Owner chooses Option A or B. Do not make a normative freshness rule before that decision.
- No ai-pm implementation, DDL, migration, backfill, API, test, PR, merge, release or deployment is authorized by this review.
