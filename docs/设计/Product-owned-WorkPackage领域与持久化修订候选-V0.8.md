# Product-owned WorkPackage 领域与持久化修订候选 V0.8

- Date: 2026-12-24
- Status: **DRAFT / DOCUMENTATION CANDIDATE — NOT OWNER-ACCEPTED**
- Supersedes: V0.7 as the current candidate; V0.1–V0.7 remain historical and reviewable.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Remediation input: [V0.7 independent review](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md), verdict NEEDS REVISION.
- Source baseline for this remediation: Idevance/ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`, as freshly rechecked by the V0.7 reviewer. This must be rechecked again before any implementation design is frozen.
- Authorization: documentation-only remediation. No implementation, executable schema, API, test, migration, merge, release or deployment is authorized.

## 1. Owner-confirmed domain principles — unchanged

1. WorkPackage belongs to Product and is a durable Product-level outcome aggregate.
2. One WorkPackage may organize Tasks with different Project execution contexts.
3. A Project may exist independently without Product association; Product–Project remains N:M.
4. Task has exactly one business Owner: Project or Product; Owner is not User, Assignee or Delivery Owner.
5. Exactly one of `owner_project_id` and `owner_product_id` is non-null.
6. Existing `project_id` is optional Project execution context. Product-owned Task may be unbound and remains Product-owned after binding.
7. Product-native Task may be created, managed and assigned before Project binding.
8. `task_product` remains explicit beneficiary relation, distinct from Task ownership and WorkPackage membership.
9. 1.0 Alpha stays simple: one Task lifecycle; no generic shared-execution graph.
10. Project-owned Task Alpha rule remains `owner_project_id = project_id`.

All technical details below are candidate recommendations, not approved DDL or implementation authorization. Any new business rule is returned to Owner.

## 2. V0.7 finding disposition

| Finding | V0.8 response | Status |
|---|---|---|
| M-01 Physical Task child inventory incomplete | Add a named physical-table inventory with known constraints, scope classification, writer/consumer evidence and explicit unknowns | Partially addressed; full C-1 inventory remains OPEN |
| M-02 Exact route and internal caller inventory incomplete | Add method/path/handler inventory for routes verified in the V0.7 report; distinguish verified routes from unenumerated MCP/internal paths | Partially addressed; full C-1/C-2 remains OPEN |
| m-01 `accepted_by` actor mismatch | Normative application contract: remove caller authority over actor identity; persist only authenticated human principal | Design rule; requires implementation verification |
| O-01 Acceptance revision freshness | Return to Owner as an explicit policy decision; V0.8 does not select either behavior | OPEN — Owner decision required |
| O-02 Legacy compatibility/cutover | Add explicit compatibility matrix for legacy Project Tasks, historical beneficiaries/acceptances and Product-native Tasks | Candidate; parity evidence and C-1/C-4 remain OPEN |

## 3. Physical Task persistence inventory (known source facts)

This is a source-grounded minimum inventory, not a claim of exhaustive schema discovery. “Known NOT NULL” reflects the V0.7 reviewer’s exact migration inspection. Other columns, FK target shapes, indexes, triggers and all consumers must be extracted and checked in the future C-1 deliverable; this document intentionally does not invent them.

| Physical table / object | Verified current constraint or behavior | Target scope | Product-native unbound Task | Required remediation / unresolved detail |
|---|---|---|---|---|
| `delivery.task` | `project_id NOT NULL` in `migrations/0001_baseline.sql`; Project-keyed identity/code assumptions also exist | Owner + optional execution context | Required; Project nullable in target | Owner XOR fields, tenant-safe anchors, nullable execution Project, owner-scoped code allocator, exact indexes/FKs |
| `delivery.task_acceptance_criterion` | `project_id NOT NULL` in baseline migration | Owner-scoped Task contract | Required | Exact PK/FK, revision binding, dependent verdict/evidence references, uniqueness and writer conversion |
| `delivery.task_knowledge_ref` | `project_id NOT NULL` in baseline migration | Source-provenance scoped | Only when source independently authorized; otherwise unavailable pre-bind | Source kind/key, source tenant/scope, Project provenance semantics and read authorization |
| `delivery.task_policy_override` | `project_id NOT NULL` in baseline migration | Owner policy or execution policy — not yet proven | Do not assume available pre-bind | Inspect policy meaning, writer, authorization and whether it is intrinsic Task contract or Project execution configuration |
| `delivery.task_revision` | `project_id NOT NULL` in migration 0042; snapshot writer reads Project from Task | Owner-scoped revision history | Required | Nullable Project provenance; same-Task/tenant revision FK; pointer integrity; immutable history |
| `delivery.task_product` | `project_id NOT NULL` in migration 0044; active beneficiary relation | Owner-scoped beneficiary relation with optional provenance | Allowed as explicit beneficiary, no synthetic Owner row | Nullable provenance; tenant-safe Task/Product FK; active uniqueness and withdrawal history; Task-first locking |
| `delivery.task_product_acceptance` | `project_id NOT NULL` in migration 0045; append-only decisions | Owner-scoped acceptance | Required for formal Product acceptance | Nullable provenance; actor derived from authenticated human; decision identity and history retained |
| `delivery.task_waiting` | Identified by reviewer as additional Project-rooted child needing disposition; exact DDL not established in report | Undetermined | No pre-bind support claimed | Inspect physical definition, writer/reader and whether waiting reason is Task-owned or Project scheduling |
| `delivery.task_requirement` | Identified as an unenumerated Task child/reference dependency; exact DDL not established in report | Source-provenance scoped pending inspection | Only if source independently authorized | Inspect exact FK/source owner, tenant anchors, API consumers and delete/history behavior |
| `delivery.task_supersession` | Identified as an unenumerated Task relation; exact DDL not established in report | Owner-scoped relation candidate | Potentially allowed only after tenant-safe Task identity proof | Inspect endpoint FKs, uniqueness, cycle constraints and authorization |
| `acceptance_criterion_verdict` | Identified as a dependent verdict record; exact physical schema not established in report | Owner acceptance/review record or Project source scope — unresolved | No pre-bind support claimed until classified | Inspect criterion FK, review approval authority, source evidence and Project dependency |
| Audit / activity / WorkObject registry | Existing Project audit/activity consumers identified; Work Item helper accepts optional Project provenance; exact Task registry identity remains open | Owner-scoped identity + optional execution/source provenance | Must support unbound Task without fabricated Project | Inventory every event/table/helper, key, payload, writer, projection and tenant anchor |
| Run / claim / attempt / dispatch records | Project-rooted execution surfaces; claim lock order Project → Run → Task | Execution-scoped | Prohibited pre-bind | Keep unavailable until valid binding; do not synthesize historical execution rows |
| TaskPlan / dependency / repository / baseline records | Project execution artifacts and Project-rooted handlers | Execution-scoped or source-provenance scoped | Prohibited pre-bind unless independently classified as source reference | Preserve Project-specific authorization and same-Project dependency Alpha rule |

### 3.1 Mandatory physical inventory deliverable before C-1 closure

The implementation-repository audit must enumerate every table with a Task FK or Task ID reference, including (at minimum) all rows above, plus any additional matches discovered by schema/code search. For each physical table it must record:

- migration and exact blob SHA;
- schema/table, columns, nullability, defaults and generated fields;
- primary key, unique/partial indexes, check constraints, FK targets and delete/update actions;
- tenant anchor and proof that cross-tenant references are impossible;
- triggers, RLS policies and database functions, if any;
- all application writers, readers, REST/MCP handlers, event consumers, schedulers, seeders and administrative repair paths;
- Owner / Execution / Source-provenance classification and pre-bind availability;
- historical conversion, immutable-history, backfill and rollback behavior;
- tests proving both allowed and denied cases.

Unknown is an explicit result, not permission to assume a table is owner-scoped. C-1 remains OPEN until the inventory is complete and independently reviewed.

## 4. Route and handler inventory (verified minimum)

The following method/path pairs are recorded as verified by the V0.7 independent reviewer against ai-pm HEAD `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. They are not asserted to be the complete route set. Before implementation, route registration and aliases must be re-enumerated at the then-current HEAD.

| Method | Path | Handler/source | Target authorization and pre-bind behavior |
|---|---|---|---|
| GET | `/v1/pm/tasks/{task_id}` | `pm_tasks.rs` | Resolve Task Owner first; Product Owner can read unbound/bound Task metadata; Project artifacts separately gated |
| GET | `/v1/pm/tasks/{task_id}/revisions` | `pm_tasks.rs` | Owner-scoped revision history, including unbound Product Task |
| PATCH | `/v1/pm/tasks/{task_id}/schedule` | `pm_tasks.rs` | Owner schedule metadata only if not Project calendar/resource scheduling; execution schedule unavailable pre-bind |
| POST | `/v1/pm/tasks/{task_id}/transitions` | `pm_tasks.rs` | Shared owner-aware transition service; Ready/Run preconditions; Completed acceptance gate |
| POST | `/v1/pm/tasks` | `pm_writes.rs` | Preserve legacy Project-owned creation; add distinct Product-native contract only after compatibility/auth design |
| PATCH | `/v1/pm/tasks/{task_id}` | `pm_writes.rs` | Owner-authorized ordinary fields; no direct Completed write; status changes use shared transition boundary |
| GET, POST | `/v1/pm/tasks/{task_id}/products` | `task_products.rs` | Owner Task authority plus target Product authorization; beneficiary only |
| DELETE | `/v1/pm/tasks/{task_id}/products/{product_id}` | `task_products.rs` | Same; Task-first participant lock; preserve withdrawal history |
| GET, POST | `/v1/pm/tasks/{task_id}/product-acceptances` | `task_products.rs` | Task Owner authority + target Product membership + authenticated human actor |
| GET | `/v1/pm/tasks/{task_id}/traceability` | `task_products.rs` | Owner Task read plus independent source-object authorization |
| GET, POST | `/v1/pm/tasks/{task_id}/dependencies` | `task_dependencies.rs` | Execution Project authorization; both Tasks same non-null Project; unavailable unbound |
| DELETE | `/v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id}` | `task_dependencies.rs` | Same Project graph authorization and lock protocol |
| GET, POST | `/v1/pm/tasks/{task_id}/repositories` | `task_repositories.rs` | Project execution/resource authorization; unavailable unbound |
| DELETE | `/v1/pm/tasks/{task_id}/repositories/{repository_id}` | `task_repositories.rs` | Same |
| GET | `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs` | `pm_traceability.rs` | Owner Task + independent source artifact authorization |
| POST | `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/supportive` | `pm_traceability.rs` | Owner Task + source artifact authorization; unavailable if source inaccessible |
| GET | `/v1/pm/tasks/{task_id}/delivery-ref-mismatches` | `pm_traceability.rs` | Owner Task + each referenced source's authorization |
| GET | `/v1/pm/tasks/{task_id}/review-findings` | `pm_acceptance.rs` | Owner Task read plus review/source-specific access |
| GET | `/v1/pm/tasks/{task_id}/criterion-verdicts` | `pm_acceptance.rs` | Owner Task read plus review/source-specific access |
| GET | `/v1/pm/tasks/{task_id}/review-approvals` | `pm_acceptance.rs` | Human review authority; Product membership alone does not grant unrelated Project review access |
| GET | `/v1/pm/tasks/{task_id}/delivery` | `pm_delivery.rs` | Owner Task metadata plus independent Project artifact checks |
| GET | `/v1/pm/tasks/{task_id}/collaboration` | `pm_execution.rs` | Owner Task metadata may be readable; Run-associated execution data remains Project-gated |

The reviewer also confirmed that Project-rooted TaskPlan routes (`pm_plans.rs`) and Run listing/detail/events/authorization routes (`pm_runs.rs`) remain execution-context surfaces. Their exact method/path inventory was not included in the V0.7 report and must be enumerated before C-1/C-2 closure; no paths are guessed here.

### 4.1 Required authorization contract per endpoint

For every route and non-HTTP caller:

1. Resolve authenticated principal and tenant.
2. Resolve Task by stable tenant-scoped identity without disclosing inaccessible existence.
3. Validate exactly one Owner tuple; corrupt Owner state fails closed as integrity error.
4. Authorize Project-owned Task against Owner Project; Product-owned Task against Owner Product, independent of execution Project nullability.
5. Require execution Project and resource-specific authorization only for Project execution/source artifacts.
6. For acceptance, require target Product membership and human actor; derive actor from authenticated principal.
7. Return non-disclosing not-found for inaccessible Task. Return typed preconditions only after caller is authorized to see the Task.
8. Product membership never grants blanket access to unrelated Project repositories, baselines, TaskPlans, Milestones, Requirements or audit records.

### 4.2 Unenumerated surfaces — explicit OPEN list

- Every additional route/alias discovered from route registration, including Task list/search, criteria CRUD, TaskPlan, Run and execution subresources.
- Exact MCP tool names and command adapter schemas.
- Intake/import endpoints and their creation/owner-resolution rules.
- Scheduler, retry, dispatch, event consumer and automation callers.
- Direct application-service calls and internal status mutation paths.
- Dashboard/list/search projections and cache invalidation.
- Seeders, fixtures, tests, administrative and repair commands.
- All WorkPackage routes and source-object reads/writes.

C-1 and C-2 remain OPEN until every item is mapped to exact handler/caller, authorization predicate, transaction boundary and negative tests.

## 5. Product Acceptance actor identity — application contract

The V0.7 review verified that the existing application function can check membership using `accepted_by.unwrap_or(actor.principal_id)` and then persist the original optional caller value. V0.8 makes the target contract unambiguous:

- The authenticated application actor is the only source of the persisted accepting principal.
- Prefer removing `accepted_by` from the application command/input entirely.
- If a compatibility DTO still carries `accepted_by`, the REST/MCP adapter and application boundary both reject any mismatch with the authenticated human principal.
- Persist exactly `actor.principal_id` after `require_human(actor)` and target Product membership verification.
- Workflow `source` remains separate metadata and cannot override actor identity or human-only authority.
- Agent/service may provide evidence or initiate workflow, but cannot become the formal accepting actor.
- Negative tests must prove mismatch rejection at the application boundary, not only at the HTTP adapter.

This is a design requirement, not a claim that ai-pm has been changed.

## 6. Owner decision required — Product Acceptance revision freshness (O-01)

V0.7 proposed that acceptance of an older Task revision becomes stale after the Task contract changes. The reviewer found the current gate does not compare acceptance `task_revision_id` with the current Task revision. This is a business-policy choice and V0.8 deliberately does not decide it.

**Please choose one policy before this rule can become normative:**

- **Option A — latest Task revision required:** when a Task contract/acceptance criterion revision changes, prior Product Acceptances remain immutable history but no longer satisfy completion; each effective Product must accept the current required revision.
- **Option B — latest Product decision remains effective:** a previously approved Product Acceptance remains effective until explicitly superseded/revoked, even if the Task contract revision later changes; the revision reference is evidence of what was reviewed, not an automatic invalidation rule.

Until Owner decides, the completion gate must not implement a new revision-freshness predicate. Preserve the current behavior as the compatibility baseline for analysis only; do not treat that as Owner approval of Option B.

## 7. Legacy compatibility and cutover matrix (O-02)

| Existing record/task class | Preserve as-is | New target behavior | Cutover condition |
|---|---|---|---|
| Existing Project-owned Task with valid Project provenance | Preserve Task ID, Project owner mapping only where immutable provenance proves it, code, status, revisions and audit history | Remains Project-owned; Alpha invariant Owner Project = execution Project | Verified provenance and parity; ambiguous rows quarantined |
| Existing Task with uncertain Owner provenance | Preserve all original fields and history; do not infer Owner from current Project/Product link or beneficiary | No automatic Product/Project Owner assignment | Human disposition required before owner-scoped operations |
| Existing active/withdrawn `task_product` rows | Preserve every row, original Product, Project provenance, timestamps and withdrawal state | Remain beneficiary-only; no synthetic Owner row | Row counts/checksums and old/new read parity; no owner inference |
| Existing `task_product_acceptance` rows | Preserve actor/source/decision/evidence/time and original Project provenance | Remain immutable history; no fabricated Task revision or Project provenance | Human actor provenance verified; unknown actors quarantined |
| Existing Project-keyed Task revisions/criteria | Preserve identity and Project provenance | New owner-scoped rows may have nullable Project provenance; old rows are not rewritten | Dual-read parity and referential integrity checks |
| New Product-native unbound Task | Not applicable | Create under Product Owner with null execution Project; owner-scoped revision/criteria/acceptance only | Product CRUD/auth, Task revision and acceptance tests pass |
| Product-native Task bound to Project | Not applicable | Add execution Project + exact active Product–Project link provenance; Owner remains Product | Binding and link withdrawal serialize; history unchanged |
| Existing Run/claim/attempt/TaskPlan/repository/baseline records | Preserve Project execution identity and history | Remain execution-scoped; no retroactive synthesis for unbound Tasks | Existing execution parity and Project authorization tests pass |
| WorkPackage and 22 direct WP-related/reference objects, plus acceptance dependency and migration 0074 | Preserve IDs, source Project provenance and acceptance/signing history | Product-root target migration as defined by successor physical blueprint | Full object inventory, evidence contract reconciliation, parity and explicit rollout approval |

No destructive contraction, backfill predicate, DDL, migration ordering or deployment window is approved by this matrix. C-4 remains OPEN.

## 8. Effective Product participation and acceptance compatibility

- Product-owned Task participant set is intrinsic Owner Product plus active explicit beneficiaries; Owner Product is not represented by a synthetic `task_product` row.
- Project-owned Task participant set is active explicit beneficiaries only.
- Historical beneficiary rows remain beneficiaries and are never reinterpreted as Owner.
- Legacy acceptance records must not be silently attached to a newly invented revision. Their eligibility under the chosen O-01 policy requires an explicit compatibility classification.
- Empty participant-set behavior must be explicitly parity-tested against current behavior before cutover.
- Adding/withdrawing beneficiaries, acceptance append, Task contract revision and completion serialize through the Task-first participant protocol; global C-3 census remains required.
- Current legacy create path requires Project; new Product-native creation must be a distinct, explicitly authorized application/API contract until a reviewed compatibility migration proves safe unification.

## 9. Retained Alpha boundaries and inherited open conditions

- Task dependencies remain restricted to two Tasks in the same non-null execution Project.
- Unbound Product Task cannot enter Ready/Run, be claimed, dispatched or use Project TaskPlan/repository/baseline artifacts.
- Binding does not change Task Owner, Assignee, WorkPackage membership or historical acceptance.
- `task_product` remains beneficiary-only; no inferred Owner.
- Formal Product Acceptance remains human Product Member-only.
- WorkPackage remains Product-rooted; 22 direct WP-related/reference objects plus `task_product_acceptance` and migration 0074 remain in the compatibility impact set.

Conditions:

- **C-1 Inventory — OPEN:** full physical table/route/handler/internal caller/consumer inventory and exact schema constraints.
- **C-2 Authorization — OPEN:** endpoint-specific predicates, IV-ACCESS-001/TrustedHuman semantics and negative tests.
- **C-3 Concurrency — OPEN:** global Project/Task/Product/link/WP/Git lock census and race tests.
- **C-4 Expand/contract — OPEN:** migration order, dual read/write, idempotent backfill, checksums, rollback and observability.
- **C-5 Product Git projection — OPEN:** namespace, identity, owner-scope ledger, transaction and lock strategy.
- **Evidence contract drift — OPEN:** migration 0070 evidence identity/revision/URI reconciliation with DEV-PLAN-004 opaque source-key/receipt contract.

## 10. Required next evidence before another independent review

1. Complete schema extraction for every Task-related table and enumerate all Task FK/reference columns; reconcile the table list above against migrations and current schema.
2. Enumerate all route registrations with exact method/path/handler, including aliases and nested routes.
3. Search all status writes, Task creation/update/acceptance writers and Task readers/projections across application, REST, MCP, scheduler, event, intake and admin paths.
4. Produce per-endpoint authorization matrix and typed precondition/non-disclosure behavior.
5. Produce legacy/new read parity and acceptance compatibility test plan; include the Owner's O-01 decision.
6. Verify application actor identity contract and participant-set lock order.
7. Recheck current ai-pm HEAD and exact source blobs; prior pins are historical evidence only.

## 11. Authorization boundary and status

- V0.8 is a documentation candidate only; it is not Owner-accepted, not executable DDL and not implementation-ready.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes, merge, release or deployment are authorized.
- C-1…C-5 and evidence contract drift remain OPEN.
- O-01 is explicitly returned to Owner and unresolved.
- V0.7's NEEDS REVISION verdict remains historical and applies only to V0.7. V0.8 requires a fresh independent review.
