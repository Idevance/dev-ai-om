# Product-owned WorkPackage 领域与持久化修订候选 V0.13

- Date: 2026-12-25
- Status: **DRAFT / DOCUMENTATION CANDIDATE — NOT OWNER-ACCEPTED**
- Supersedes: V0.12 as the current candidate; V0.1–V0.12 remain historical and reviewable.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Remediation input: V0.12 targeted independent review NEEDS REVISION (M-01, m-01, m-02); O-01 Option A was approved by Owner on 2026-12-25.
- Source baseline inherited from V0.11: Idevance/ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. This is historical evidence and must be rechecked before any implementation design is frozen.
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

## 2. Historical review disposition and current O-01 decision

| Finding | V0.8 response | Status |
|---|---|---|
| M-01 Task-reference inventory omissions | V0.11 names delivery.task_repository, records exact acceptance_criterion_verdict DDL/FKs, and adds review_finding as an indirect Task-dependent record | Targeted omissions corrected; full C-1 census remains OPEN |
| M-02 Route method and missing endpoint rows | V0.9 route corrections retained: delivery-refs POST, Task list GET, policy-override PUT/DELETE | Verified subset corrected; full C-1/C-2 census remains OPEN |
| m-01 `accepted_by` actor mismatch | Retain the authenticated-human-only application contract; current source mismatch remains an implementation gate | OPEN — no implementation changes |
| O-01 Acceptance revision freshness | Owner approved Option A in V0.12: exact Task Revision binding | DECIDED — target persistence/gate conformance corrected in V0.13; implementation evidence remains OPEN |
| O-02 Legacy compatibility/cutover | Retain V0.8 matrix; expanded Task-reference inventory is not row-level migration/parity evidence | OPEN — C-1/C-4 evidence required |

## 3. Physical Task persistence inventory (known source facts; V0.11 corrections)

This is a source-grounded expanded inventory of concrete Task-ID/FK references verified in the pinned baseline and named later migrations. It is still not a claim that every application-level or indirect reference has been found. “Known NOT NULL” reflects the exact fetched migration/schema text. Indexes, all FK actions, triggers/RLS and all consumers still require the complete C-1 census; unknown details are not invented.

| Physical table / object | Verified current constraint or behavior | Target scope | Product-native unbound Task | Required remediation / unresolved detail |
|---|---|---|---|---|
| `delivery.task` | `project_id NOT NULL` in `migrations/0001_baseline.sql`; Project-keyed identity/code assumptions also exist | Owner + optional execution context | Required; Project nullable in target | Owner XOR fields, tenant-safe anchors, nullable execution Project, owner-scoped code allocator, exact indexes/FKs |
| `delivery.task_acceptance_criterion` | `project_id NOT NULL` in baseline migration | Owner-scoped Task contract | Required | Exact PK/FK, revision binding, dependent verdict/evidence references, uniqueness and writer conversion |
| `delivery.task_knowledge_ref` | `project_id NOT NULL` in baseline migration | Source-provenance scoped | Only when source independently authorized; otherwise unavailable pre-bind | Source kind/key, source tenant/scope, Project provenance semantics and read authorization |
| `delivery.task_policy_override` | `project_id NOT NULL` in baseline migration | Owner policy or execution policy — not yet proven | Do not assume available pre-bind | Inspect policy meaning, writer, authorization and whether it is intrinsic Task contract or Project execution configuration |
| `delivery.task_revision` | `project_id NOT NULL` in migration 0042; snapshot writer reads Project from Task | Owner-scoped revision history | Required | Nullable Project provenance; same-Task/tenant revision FK; pointer integrity; immutable history |
| `delivery.task_product` | `project_id NOT NULL` in migration 0044; active beneficiary relation | Owner-scoped beneficiary relation with optional provenance | Allowed as explicit beneficiary, no synthetic Owner row | Nullable provenance; tenant-safe Task/Product FK; active uniqueness and withdrawal history; Task-first locking |
| `delivery.task_product_acceptance` | `project_id NOT NULL` in migration 0045; append-only decisions | Owner-scoped acceptance | Required for formal Product acceptance | Nullable provenance; actor derived from authenticated human; decision identity and history retained |
| `delivery.task_waiting` | Baseline `0001_baseline.sql` (`6f1e9e59…`), `project_id`, `task_id`, `tenant_id` NOT NULL; composite Project/Task FK | Execution scheduling / waiting record | No pre-bind support | Preserve Project-scoped scheduling history; exact writer/reader and indexes in C-1 |
| `delivery.task_requirement` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Project/Task/Tenant columns NOT NULL; composite Project/Task FK | Source-provenance scoped | Only if source independently authorized | Preserve source owner/provenance and Project authorization; inventory all consumers |
| `delivery.task_supersession` | Baseline `0001_baseline.sql` (`6f1e9e59…`), old/new Task IDs and Project/Tenant columns NOT NULL; composite Project/Task FKs | Owner relation candidate with legacy Project provenance | Only after tenant-safe Task identity and cycle constraints are proven | Preserve both endpoint identities, uniqueness and cycle protection |
| `delivery.acceptance_criterion_verdict` | Baseline `0001_baseline.sql` (`6f1e9e59…`): `id`, `tenant_id NOT NULL`, `project_id NOT NULL`, `criterion_id NOT NULL`, `review_run_id NOT NULL`, `verdict NOT NULL`, `evidence jsonb NOT NULL DEFAULT '{}'`, nullable `decided_by` / `decided_at`, `created_at`; CHECKs constrain evidence to JSON object and verdict enum. PK `id`; unique `(criterion_id, review_run_id)` and `(tenant_id, id)`. FKs: nullable `decided_by → core.principal(id)`; `(project_id, criterion_id)` → `task_acceptance_criterion(project_id, id)`; `(project_id, review_run_id)` → `task_run(project_id, id) ON DELETE CASCADE`; `(tenant_id, project_id)` → `core.project(tenant_id, id)`. No direct `task_id` column. Trigger `trg_criterion_verdict_immutable BEFORE UPDATE` calls `delivery.forbid_row_update()`; the function raises an exception identifying OLD.id and trigger schema/table, so UPDATE is rejected. | Project-scoped review/verdict record indirectly dependent on Task criterion and Run | No pre-bind support | Preserve criterion/Run/Project provenance and verdict history; exact consumers and writer conversion remain in C-1 |
| Audit / activity / WorkObject registry | Existing Project audit/activity consumers identified; Work Item helper accepts optional Project provenance; exact Task registry identity remains open | Owner-scoped identity + optional execution/source provenance | Must support unbound Task without fabricated Project | Inventory every event/table/helper, key, payload, writer, projection and tenant anchor |
| Run / claim / attempt / dispatch records | Project-rooted execution surfaces; claim lock order Project → Run → Task | Execution-scoped | Prohibited pre-bind | Keep unavailable until valid binding; do not synthesize historical execution rows |
| `delivery.task_dependency` | Baseline `0001_baseline.sql` (`6f1e9e59…`), `task_id`, `depends_on_task_id`, Project/Tenant columns NOT NULL | Project execution graph | Prohibited pre-bind | Preserve same-Project dependency Alpha rule and graph locking |
| `delivery.task_run` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant references; Project NOT NULL; revision pointer added by 0042 | Execution Run | Prohibited pre-bind | Preserve Run identity, Task revision snapshot and claim history |
| `delivery.task_repository` | Baseline `0001_baseline.sql` (`6f1e9e59…`): `task_id`, `project_id`, `repository_id`, `tenant_id` NOT NULL; `write_access` default true, `base_ref` default `main`, nullable `base_commit`/`path_scope`, `role` default `primary`, `created_at`; role CHECK allows primary/secondary/knowledge. Composite FK `(project_id, task_id)` → `task(project_id, id) ON DELETE CASCADE`. | Project execution/resource binding | Prohibited pre-bind | Preserve repository binding provenance and delete semantics; repository read/write handlers remain Project-scoped |
| `delivery.review_finding` | Baseline `0001_baseline.sql` (`6f1e9e59…`): `id`, `tenant_id`, `project_id`, `review_run_id` NOT NULL; nullable `criterion_id`; finding kind/severity/message; nullable code location/evidence ref; created_at. PK `id`, unique `(tenant_id, id)`; `(project_id, criterion_id)` → `task_acceptance_criterion(project_id, id)`; `(project_id, review_run_id)` → `task_run(project_id, id) ON DELETE CASCADE`; `(tenant_id, project_id)` → `core.project(tenant_id, id)`. No direct `task_id`; indirect criterion/Run dependency. Trigger `trg_review_finding_immutable BEFORE UPDATE` calls `delivery.forbid_row_update()`, which raises an exception identifying OLD.id and trigger schema/table; UPDATE is rejected. | Project-scoped review finding | No pre-bind support | Preserve review provenance and Run cascade behavior; classify reader/writer authorization in C-1/C-2 |
| TaskPlan / repository / baseline records | Project execution artifacts and Project-rooted handlers | Execution-scoped or source-provenance scoped | Prohibited pre-bind unless independently classified as source reference | Preserve Project-specific authorization |
| `delivery.continuation` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant/Run references; Project NOT NULL | Execution-scoped continuation | Prohibited pre-bind | Preserve Run and continuation identity; map all writers/readers |
| `delivery.interaction_response` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant/Run references plus Interaction | Execution-scoped response | Prohibited pre-bind | Preserve response history and parent interaction relation |
| `delivery.task_checkpoint` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant/Run references | Execution-scoped checkpoint | Prohibited pre-bind | Preserve Run/checkpoint history and worker readers |
| `delivery.task_interaction` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant/Run references | Execution-scoped interaction | Prohibited pre-bind | Preserve interaction, retry and Run references |
| `delivery.worker_command` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant/Run/Interaction references | Execution-scoped command | Prohibited pre-bind | Preserve command lifecycle and Run/Interaction references |
| `governance.review_approval` | Baseline `0001_baseline.sql` (`6f1e9e59…`), Task/Project/Tenant and review Run references; composite Project/Task FK | Project review authority record | Prohibited pre-bind absent authorized Project context | Preserve human decision/audit identity; Product membership does not confer Project review authority |
| `delivery.task_run_event` | Migration `0013_task_run_event.sql` (`bec35e8e…`), Task/Project/Tenant/Run IDs; migration explicitly uses application-level cross-aggregate references rather than DB FK | Execution event ledger | Prohibited pre-bind | Preserve append-only event identity and retention semantics; no invented FK |
| `delivery.task_run_dependency_snapshot` | Migration `0044_run_start_gates.sql` (`69068307…`), Task and predecessor Task IDs; Run and Tenant FKs | Execution evidence snapshot | Prohibited pre-bind | Preserve snapshot as historical evidence, not dependency authority |
| `delivery.task_product_acceptance` | Migration `0045_task_product_acceptance.sql` (`af81384a…`), Task/Project/Tenant/Product and optional Task Revision | Owner acceptance history with legacy Project provenance | Formal Product acceptance target; preserve legacy Project provenance | Preserve actor/source/decision/evidence and revision identity; nullable Project provenance is target design only |
| `delivery.blocker.blocked_task_id` | Migration `0052_issue_risk_blocker.sql` (`d24fc6b9…`), nullable FK to `delivery.task(id)`; Blocker itself is Project/Tenant-scoped | Project blocker reference | No pre-bind assumption | Preserve blocker identity and Task reference; define behavior when Task owner/execution context changes |
| `delivery.work_package_task` | Migration `0068_work_package_domain.sql` (`3366d72c…`), composite FK `(project_id, task_id)` → `delivery.task(project_id, id)` with RESTRICT | WorkPackage membership / Project provenance | Current physical shape blocks unbound Product Task | Target migration must preserve WP membership while removing false Project root; keep WP Task identity and history |
| `delivery.task_criterion_delivery_ref` | Migration `0072_work_package_traceability.sql` (`d93b0c77…`), composite Task and Task-criterion FKs under Project | Task→WP outcome traceability | No pre-bind support in current schema | Preserve traceability identity and source criterion; target scope needs explicit authorization design |
| `delivery.defect_ref.task_id` | Migration `0073_defect_triage.sql` (`8ab2b718…`), nullable composite FK `(project_id, task_id)` → Task; Task criterion reference also Project-scoped | Defect/source provenance reference | No pre-bind assumption | Preserve nullable unresolved-deliverer semantics and source provenance; do not infer Task Owner |

### 3.1 Mandatory physical inventory deliverable before C-1 closure

**Pinned migration evidence used for the expanded rows:**

| Source | Blob SHA |
|---|---|
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` |
| `migrations/0013_task_run_event.sql` | `bec35e8e03f9dc36db3f8484a05fad19f6694ef9` |
| `migrations/0042_task_revision.sql` | `024ad98e84e77540c31d4a52554d6c9ddf64f228` |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` |
| `migrations/0052_issue_risk_blocker.sql` | `d24fc6b9f070cbe2851387286ec0129943f298ce` |
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` |
| `migrations/0073_defect_triage.sql` | `8ab2b718f787096e1198de2cc6a1433c5944e2d8` |

The implementation-repository audit must enumerate every table with a Task FK or Task ID reference, plus indirect Task-dependent records. V0.11 explicitly adds the previously omitted direct Task table delivery.task_repository and the known indirect review records delivery.acceptance_criterion_verdict / delivery.review_finding. These additions correct specific omissions but do not prove the full schema/code census is complete. For each physical table it must record:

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

The following method/path pairs were re-fetched from route registration at ai-pm HEAD `277ff0b1922eb575d683e40dbe50e9477ebc1f26` during V0.9 remediation. They are a verified expanded subset, not a complete route/caller census. Exact route-module blobs: `pm_traceability.rs` `5a07c707007c8dec92f25270f759caec1d4f6980`; `pm_lists.rs` `25009bfd6664659e581812a7dcfa28e90be40ce3`; `ai_team_policies.rs` `c96e3276dfd69ccbe917080f085eff6a6b550b7f`. Before implementation, re-enumerate registration and aliases at the then-current HEAD.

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
| POST | `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs` | `pm_traceability.rs::save_delivery_ref` | Owner Task + independent source artifact authorization |
| POST | `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/supportive` | `pm_traceability.rs` | Owner Task + source artifact authorization; unavailable if source inaccessible |
| GET | `/v1/pm/tasks/{task_id}/delivery-ref-mismatches` | `pm_traceability.rs` | Owner Task + each referenced source's authorization |
| GET | `/v1/pm/tasks/{task_id}/review-findings` | `pm_acceptance.rs` | Owner Task read plus review/source-specific access |
| GET | `/v1/pm/tasks/{task_id}/criterion-verdicts` | `pm_acceptance.rs` | Owner Task read plus review/source-specific access |
| GET | `/v1/pm/tasks/{task_id}/review-approvals` | `pm_acceptance.rs` | Human review authority; Product membership alone does not grant unrelated Project review access |
| GET | `/v1/pm/tasks/{task_id}/delivery` | `pm_delivery.rs` | Owner Task metadata plus independent Project artifact checks |
| GET | `/v1/pm/tasks/{task_id}/collaboration` | `pm_execution.rs` | Owner Task metadata may be readable; Run-associated execution data remains Project-gated |
| GET | `/v1/pm/tasks` | `pm_lists.rs::tasks` | Owner-aware list scope; Product Owner scope and Project execution filters must remain separate |
| PUT, DELETE | `/v1/pm/tasks/{task_id}/policy-override` | `ai_team_policies.rs::set_task_override_handler / clear_task_override_handler` | Policy semantics must be classified; current handlers remain Project-guarded and do not prove Product Owner support |

The pinned source also confirms that current Task detail/revision/schedule/transition, Product beneficiary/acceptance, policy override and traceability handlers still resolve/require a Project in important paths. The Owner-first rules in this document are **target authorization requirements**, not a statement that current source already supports unbound Product-owned Tasks.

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

- Every additional route/alias discovered from route registration, including criteria CRUD, TaskPlan, Run and execution subresources; the verified Task list and policy-override routes are now included above.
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

## 6. Owner decision O-01 — approved policy and normative target contract

V0.7 identified that the current completion gate does not compare an acceptance's `task_revision_id` with the current Task revision. The Owner approved Option A on 2026-12-25. V0.13 makes the persistence and gate requirements explicit; it does not claim the current implementation conforms.

**Owner decision — Option A APPROVED:** Product Acceptance is bound to the exact Task Revision it accepts. When the Task contract or acceptance criteria change and a new Task Revision is created:

1. Existing Product Acceptance records remain immutable historical evidence linked to the original `task_revision_id`.
2. An acceptance for an older revision does not satisfy the completion/acceptance gate for the current revision.
3. Each Product whose acceptance is required must formally accept the current required Task Revision again.
4. The new acceptance must be made by an authenticated human Product Member; an Agent or service cannot substitute for that actor.
5. No historical acceptance is rewritten, silently rebound, or deleted. Legacy records without a trustworthy revision identity must be classified explicitly; no revision may be fabricated.

This is a normative domain decision and target contract. The following target persistence and gate requirements are mandatory for any future implementation:

### 6.1 New acceptance row identity and referential integrity

- Every new formal Product Acceptance MUST carry a non-null `task_revision_id` identifying the exact Task Revision being accepted. The supplied Revision must belong to the same `tenant_id` and `task_id` as the acceptance row.
- The target `task_revision` relation MUST expose a unique tenant-safe composite anchor `(tenant_id, task_id, id)` (in addition to its row identity). The target acceptance relation MUST enforce a composite FK `(tenant_id, task_id, task_revision_id) → task_revision(tenant_id, task_id, id)`. This makes cross-Task and cross-Tenant Revision binding structurally impossible. The referenced Task anchor must itself prove `(tenant_id, task_id)` belongs to one Task; if the existing Task key does not provide that exact unique anchor, add it as part of the target blueprint rather than weakening the FK.
- `task_revision_id` is NOT NULL for all new formal acceptance rows. Historical rows with no trustworthy Revision identity may remain nullable only as explicitly classified legacy-unbound history; they are not eligible for current acceptance. A narrow legacy marker `legacy_unbound boolean NOT NULL DEFAULT false` may preserve those rows. Its CHECK must be exact: `(legacy_unbound = true AND task_revision_id IS NULL) OR (legacy_unbound = false AND task_revision_id IS NOT NULL)`. During expand migration, pre-existing null-Revision rows are explicitly classified `legacy_unbound = true` before validating the CHECK; rows with a trustworthy Revision remain `false`. Only a dedicated migration/legacy-preservation database role or privileged import procedure may set `legacy_unbound = true`; the normal application role must lack that privilege, and normal acceptance writers must always insert `legacy_unbound = false` with a non-null current Revision.
- Project provenance remains nullable in the target for Product-native unbound Tasks. Revision identity is not inferred from Project provenance, timestamps, current Task pointer, or nearby Run records.
- Acceptance rows remain append-only. A later decision for the same Product and same Revision supersedes earlier decisions for gate evaluation but does not update or delete history.

### 6.2 Current-Revision completion gate

For each required active Product in the effective participant set, the gate MUST evaluate only acceptance rows matching all of:

`acceptance.tenant_id = task.tenant_id AND acceptance.task_id = task.id AND acceptance.product_id = required_product.id AND acceptance.task_revision_id = task.current_task_revision_id`.

Within that exact current-Revision subset, select the latest decision by the established deterministic order (`created_at DESC, id DESC`). The Product is satisfied only if such a row exists and `result = 'approved'`. No matching row, a latest `rejected` row, or any acceptance tied only to an older Revision means the Product is unsatisfied. An old Revision's `approved` row MUST NOT be considered merely because it is the latest acceptance overall.

The gate must use the current Task Revision pointer read in the same transaction/consistency boundary as the completion transition. If there is no current Revision pointer, formal Product acceptance cannot be satisfied by a null or legacy row; the Task must first obtain a valid Revision under the Task revision contract.

### 6.3 Write-time freshness and concurrency contract

- The acceptance write transaction MUST lock the Task row first using the globally agreed Task-first order, read `current_task_revision_id` after acquiring that lock, and reject a supplied Revision that is not exactly current.
- Task substantive-revision creation/pointer advancement and acceptance writes MUST serialize on the same Task lock. The completion transition MUST acquire the same serialization boundary and re-evaluate the current-Revision gate before committing Completed.
- The authenticated human actor is derived from the trusted request principal; any caller-supplied `accepted_by` must not override or differ from that actor. Product membership and tenant/Task/Product scope are checked independently. This is a target contract; the current actor mismatch remains an implementation conformance gate.
- Exact global lock ordering, retry/deadlock behavior and race-test coverage remain part of C-3 and must be proven before implementation readiness.

This contract resolves O-01 as a business decision and specifies the intended target behavior. It does not approve DDL/API implementation, migration/backfill, rollout, or Owner Acceptance of the overall design.

## 7. Legacy compatibility and cutover matrix (O-02)

| Existing record/task class | Preserve as-is | New target behavior | Cutover condition |
|---|---|---|---|
| Existing Project-owned Task with valid Project provenance | Preserve Task ID, Project owner mapping only where immutable provenance proves it, code, status, revisions and audit history | Remains Project-owned; Alpha invariant Owner Project = execution Project | Verified provenance and parity; ambiguous rows quarantined |
| Existing Task with uncertain Owner provenance | Preserve all original fields and history; do not infer Owner from current Project/Product link or beneficiary | No automatic Product/Project Owner assignment | Human disposition required before owner-scoped operations |
| Existing active/withdrawn `task_product` rows | Preserve every row, original Product, Project provenance, timestamps and withdrawal state | Remain beneficiary-only; no synthetic Owner row | Row counts/checksums and old/new read parity; no owner inference |
| Existing `task_product_acceptance` rows | Preserve actor/source/decision/evidence/time and original Project provenance; preserve any trustworthy existing Revision reference | Rows with a trustworthy exact Revision remain historical for that Revision; rows with null/unverifiable Revision are explicitly legacy-unbound and never satisfy a current-Revision gate | No fabricated Revision; controlled legacy classification; parity and actor provenance review; only new formal writes require exact current Revision |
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
- Legacy acceptance records with a trustworthy exact Revision remain historical for that Revision; null/unverifiable Revision records remain legacy-unbound and never satisfy a current-Revision gate. No historical row is silently rebound or assigned a fabricated Revision.
- New formal acceptance writes require non-null exact current Revision, tenant-safe same-Task FK, authenticated human actor identity, and Task-first transactional freshness validation.
- The completion gate selects the latest decision per required Product within the exact current Task Revision only; an older Revision's approval cannot satisfy it.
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
5. Produce legacy/new read parity and acceptance compatibility test plan; verify the exact current-Revision acceptance predicate, null legacy exclusion, cross-Task/tenant FK rejection, stale-revision write rejection and concurrent revision/acceptance/completion serialization.
6. Verify application actor identity contract and participant-set lock order.
7. Recheck current ai-pm HEAD and exact source blobs; prior pins are historical evidence only.

## 11. Authorization boundary and status

- V0.13 is a documentation candidate only; it is not Owner-accepted, not executable DDL and not implementation-ready.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes, merge, release or deployment are authorized.
- C-1…C-5 and evidence contract drift remain OPEN.
- O-01 is DECIDED: Option A — revision-bound Product Acceptance; see §6. This does not close C-1/C-2/C-4 or authorize implementation.
- V0.8, V0.9 and V0.12 NEEDS REVISION verdicts remain historical and apply only to their respective candidates. V0.13 requires a fresh targeted independent review.


## 12. V0.8 independent review remediation record

| V0.8 finding | V0.9 response | Status |
|---|---|---|
| M-01 Task-reference inventory omissions | Added concrete baseline Task-reference records (continuation, interaction response, checkpoint, interaction, worker command, review approval, dependency, Run and related records) plus later migration references (Run event/revision, Product acceptance, blocker, WP Task, Task criterion delivery ref, defect ref). Added exact migration blob pins and conservative scope/pre-bind classifications. | Documentation remediation delivered; complete C-1 census remains OPEN |
| M-02 delivery-refs method and missing routes | Corrected delivery-refs to POST; added GET Task list and PUT/DELETE policy-override with current Project guard explicitly disclosed. | Verified subset corrected; full C-1/C-2 route/caller census remains OPEN |
| m-01 acceptance actor mismatch | No implementation changes; preserve V0.8 target contract and current source mismatch as an implementation gate. | OPEN |
| O-01 acceptance revision freshness | Owner approved Option A: acceptance bound to exact Task Revision; stale older-revision acceptance cannot satisfy current gate. | DECIDED — implementation conformance and migration evidence remain OPEN |
| O-02 legacy compatibility/cutover | Expanded Task-reference inventory only; no row-level migration/parity proof claimed. | OPEN |

C-1…C-5 and evidence-contract drift remain OPEN. V0.9 remains a historical documentation candidate; V0.13 is the current documentation candidate and must receive a fresh independent review. Neither candidate grants Owner Acceptance or implementation authorization.


## 13. V0.9 independent review remediation record

| V0.9 finding | V0.11 response | Status |
|---|---|---|
| M-01 delivery.task_repository omitted | Added the concrete table, NOT NULL columns, defaults, role CHECK and composite Task FK with ON DELETE CASCADE; classified as Project execution/resource binding | Targeted omission corrected; complete C-1 census remains OPEN |
| M-01 acceptance_criterion_verdict schema described as unknown | Replaced with exact baseline columns, CHECKs, PK/unique constraints and criterion/Run/tenant-Project FKs; explicitly classified as indirect Task dependency, not direct Task ID | Targeted schema fact corrected; consumers remain OPEN |
| M-01 delivery.review_finding omitted | Added exact known columns, PK/unique constraints and criterion/Run/tenant-Project FKs; classified as indirect Task-dependent review record | Targeted omission corrected; consumers remain OPEN |
| m-01 acceptance actor mismatch | No implementation changes; authenticated-human-only contract remains | OPEN — implementation gate |
| O-01 revision freshness | Owner approved Option A: exact Task Revision binding; stale acceptance does not satisfy current gate | DECIDED — implementation conformance remains OPEN |
| O-02 compatibility/cutover | No parity or cutover evidence claimed | OPEN |

Source facts above were re-fetched from Idevance/ai-pm master@277ff0b1922eb575d683e40dbe50e9477ebc1f26, migrations/0001_baseline.sql blob 6f1e9e59a4a539a26bf83d1826c48ddaf9fea566. Exact DDL is at the baseline table definitions around lines 1407–1420 (acceptance_criterion_verdict), 1660–1677 (review_finding), and 1837–1849 (task_repository); FK constraints include lines 7978–7998, 8394–8410 and 8626–8630. V0.11 corrected only these identified omissions; V0.12 records the O-01 Owner decision. C-1 remains OPEN until a complete, independently checked schema and consumer census is delivered.


## 14. V0.11 remediation record — V0.10 review M-01

V0.10 review report: [DEV-REVIEW-140 V0.10](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.10.md), NEEDS REVISION (0 Critical / 1 Major / 0 Minor / 0 Observation).

| V0.10 M-01 subfinding | V0.11 correction | Evidence |
|---|---|---|
| Missing FK `acceptance_criterion_verdict.decided_by → core.principal(id)` | Added nullable principal FK to the known FK inventory. | Baseline `0001_baseline.sql`, blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`, FK section around lines 7978–7984. |
| Missing immutable trigger on `acceptance_criterion_verdict` | Added `trg_criterion_verdict_immutable BEFORE UPDATE`, invoking `delivery.forbid_row_update()`. | Same baseline, trigger section lines 6900–6903. |
| Missing immutable trigger on `review_finding` | Added `trg_review_finding_immutable BEFORE UPDATE`, invoking `delivery.forbid_row_update()`. | Same baseline, trigger section lines 6907–6910. |
| Trigger function behavior not described | Recorded exact function behavior: raises an exception with OLD.id and TG_TABLE_SCHEMA/TG_TABLE_NAME, rejecting UPDATE. | Same baseline, function definition lines 174–183. |

These are targeted, source-verified additions only. They do not establish that all indexes, triggers, RLS policies, functions, routes, callers or consumers have been inventoried. C-1 remains OPEN. O-01 is decided as Option A. C-2…C-5 and Evidence Contract Drift remain OPEN. No Owner Acceptance or implementation authorization is implied.


## 15. V0.12 Owner decision record — O-01 — 2026-12-25

- Decision maker: Product Owner (user).
- Decision: **Option A — Product Acceptance is bound to the exact Task Revision.**
- Effect: a new Task Revision makes earlier Product Acceptance historical only for the older revision; current-revision acceptance must be collected again from each required Product by an authenticated human Product Member.
- Preservation: historical acceptance records and their original revision references remain immutable; no silent rebinding, deletion or fabricated revision identity.
- Scope: this resolves the business-policy question only. It does not close C-1/C-2/C-4, prove current implementation conformance, grant overall Owner Acceptance, or authorize implementation/migration/backfill/release.


## 16. V0.13 remediation record — V0.12 independent review — 2026-12-25

- V0.12 report: [DEV-REVIEW-140 V0.12](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.12.md), NEEDS REVISION (0 Critical / 1 Major / 2 Minor / 0 Observation).
- M-01 corrected: new formal acceptance requires a non-null exact current Task Revision; target composite FK binds tenant + Task + Revision; gate evaluates the latest decision only within the current Revision; legacy null/unverifiable Revision history is explicitly excluded from current gate; acceptance writes and revision advancement serialize on Task-first lock and verify freshness.
- m-01 corrected: current O-01 metadata identifies Option A as Owner-approved; historical V0.11 state is not presented as current.
- m-02 corrected in the review request: V0.13 is the current candidate; V0.11/V0.12 outcomes remain historical.
- O-01 remains DECIDED — Option A approved. This remediation specifies target contract only; it does not claim implementation conformance.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN. Actor identity mismatch remains an implementation conformance gate.
- V0.13 is documentation-only, not executable DDL and not implementation authorization. A fresh targeted independent review is required.
