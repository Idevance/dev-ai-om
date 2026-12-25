# Product-owned WorkPackage — Alpha 收敛设计候选 V0.14

- Date: 2026-12-25
- Status: **DRAFT / ALPHA DESIGN CANDIDATE — NOT OWNER-ACCEPTED**
- Supersedes: V0.13 only as the proposed Alpha implementation baseline; V0.1–V0.13 remain historical and reviewable.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Scope input: [Alpha 复杂度收敛审查](../开发/评审/DEV-TASK-140-Alpha复杂度收敛审查-2026-12-25.md)
- Source baseline: historical ai-pm master `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; must be refreshed before implementation.
- Authorization: documentation only. This candidate does not authorize implementation, schema/API changes, migrations, tests, merge, release or deployment.

## 1. Alpha outcome

A Product can own and manage a WorkPackage as one durable Product outcome. That WorkPackage can organize Tasks executed by different Projects. Product ownership and Project execution context are separate. Existing Project-owned workflows continue to work.

Alpha is not a general cross-Project execution engine. It adds Product-level organization and acceptance while retaining each Project's existing execution and authorization boundary.

## 2. Domain model — frozen for this candidate

### 2.1 Task ownership and execution context

- A Task has exactly one business Owner: Project or Product.
- Exactly one of `owner_project_id` and `owner_product_id` is non-null.
- Existing `project_id` remains the optional Project execution context; it is not the Owner field.
- Existing Project-owned Task behavior remains: `owner_project_id = project_id`.
- Product-owned Task can be created, edited and assigned while `project_id` is null.
- Binding a Product-owned Task to an execution Project does not change its Owner.
- Adding/removing a Task from a WorkPackage never changes its Owner or execution Project.

### 2.2 Product–Project relationship

- Product–Project remains N:M.
- Project may exist without any Product association.
- A Product-owned Task may be bound only to a Project with an active Product–Project link.
- Until bound, Product-owned Task cannot enter Ready/Run or any Project execution surface.
- After binding, execution continues under that Project's existing membership, repository, run and policy authorization. Product Membership does not grant Project access.

### 2.3 WorkPackage

- WorkPackage belongs to exactly one Product.
- A WorkPackage may include Tasks from multiple Projects, including Product-owned unbound Tasks only where the relevant WorkPackage workflow does not initiate execution.
- WorkPackage identity, outcome, criteria, revision and lifecycle are Product-level.
- Task membership is an organizing relation; it does not transfer Task ownership or Project authorization.
- Alpha does not convert Requirement, Milestone, Issue, Repository, Run or Task Dependency into Product-owned entities.

### 2.4 Beneficiary relation

- `task_product` continues to mean an explicit Product beneficiary association.
- It is not Task ownership and is not WorkPackage membership.
- Do not create synthetic beneficiary rows merely because `owner_product_id` is set.
- Historical beneficiary rows retain their existing meaning.

## 3. Authorization boundaries

| Operation | Required authority | Explicitly insufficient |
|---|---|---|
| Create/manage Product-owned Task | Product membership with the applicable Product role | Membership in an unrelated Project |
| Manage Product WorkPackage | Membership/role on the owning Product | Membership in one included Task's Project alone |
| Read or execute Project resources | Existing authorization on that exact Project/resource | Product membership or WorkPackage membership |
| Bind Task to Project | Product authority over the Task plus an active Product–Project link; caller must also be authorized for the Project-side operation | Product membership alone |
| Formal Product Acceptance | Authenticated human who is an eligible member of the owning Product | Agent/service identity, Project membership alone, caller-supplied actor identity |

Tenant boundaries remain mandatory for every operation. No implicit access inheritance is introduced.

## 4. Product Acceptance — exact Revision rule

- Every new formal Product Acceptance references one non-null exact `task_revision_id` belonging to the same tenant and Task.
- The persistence relationship must enforce same-tenant, same-Task Revision identity using a tenant-safe composite anchor/FK (or an equivalently strong database constraint demonstrated in the focused schema design).
- The acceptance writer locks the Task root first, then verifies the supplied Revision is the Task's current Revision.
- Revision advancement and transition to Completed must serialize against that same Task root.
- The completion gate evaluates only decisions for the exact current Task Revision. For each required Product, its latest decision for that Revision must be approval. Missing or rejected latest decision means the gate is unsatisfied.
- An approval for an older Revision never satisfies the current Revision gate.
- Actor identity is derived from the authenticated human request principal; the caller cannot substitute a different `accepted_by`.
- Historical rows that cannot be proven to reference a valid Revision remain explicitly legacy/unbound. They are not silently converted into current approvals.

The above is the Owner-decided O-01 Option A. It is retained, not reopened by this scope reduction.

## 5. Persistence and compatibility strategy

Alpha uses the smallest additive/compatibility-first change set that can represent the rules above.

1. Add the minimum Task Owner representation and nullable execution Project support required for Product-native Task. Preserve existing Project-owned identity and behavior.
2. Add Product ownership to WorkPackage and Product-scoped membership relation for its Tasks. Do not repurpose `task_product`.
3. Add only the tenant-safe anchors and constraints needed by Task Owner, WorkPackage membership and exact-Revision Acceptance.
4. Keep Project execution records Project-scoped. Do not create Run, claim, dispatch, waiting or dependency records for an unbound Task.
5. Preserve existing Project-owned WorkPackage/history behavior during transition. No historical Product Owner is inferred from Project–Product links, Task beneficiary rows or current membership.
6. Legacy Acceptance rows without a verifiable Revision remain historical and cannot be treated as approval for a current Revision.
7. Do not remove old API routes/columns or perform broad historical backfill as part of Alpha.
8. Every migration must have a bounded forward path, precondition checks and a failure-safe rollback/recovery plan. Exact DDL and rollback mechanics belong to the implementation design after current source revalidation.

## 6. Evidence — minimum Alpha contract only

Alpha does not unify Evidence across the platform. For Evidence attached to a Product WorkPackage, retain only the minimum proof needed to establish:

- source identity and source type;
- source tenant and, where applicable, source Project;
- authorization to read/reference the source at the time of use;
- immutable snapshot or content hash sufficient to detect source change;
- explicit unavailable/revoked/deleted behavior.

Evidence access must not be widened by Product membership. No generic provider framework, cross-tenant broker or universal receipt model is introduced.

## 7. Product document / Git projection

Alpha requires a stable Product and WorkPackage identity for any persisted Product document/projection, plus tenant-safe storage location and concurrency/conflict protection. Reuse the existing projection adapter if it can satisfy those conditions.

A wholesale Git projection redesign, repository abstraction rewrite or generalized document platform is out of scope. If the existing adapter cannot safely represent Product scope, document the smallest adapter extension before implementation; do not silently fall back to Project identity.

## 8. Alpha implementation boundary

### In scope

- Task Owner XOR and optional execution Project for Product-native Task.
- Product–Project active-link check for execution binding.
- Product-owned WorkPackage and cross-Project Task membership.
- Product/Project authorization separation at the four boundaries in Section 3.
- Exact-Revision Product Acceptance and current-Revision completion gate.
- Compatibility for existing Project-owned Task/WorkPackage/history.
- Minimal Evidence provenance/authorization and Product document identity where required by the WorkPackage flow.

### Explicitly out of scope

- Full 425-file Rust census or exhaustive inventory of every theoretical caller.
- General-purpose cross-Project execution graph.
- Cross-Project Task Dependency; Alpha dependencies remain within one execution Project.
- Product ownership conversion for Requirement, Milestone, Issue, Repository, Run or other execution objects.
- Automatic historical Owner/Project/Acceptance backfill.
- Platform-wide Evidence contract unification.
- Full MCP/worker/admin/import matrix for paths not touched by Alpha.
- Global lock-order proof beyond affected transactions.
- Removal of legacy API/columns or a full cutover program.
- Generalized Product Git/document platform.

## 9. Required implementation evidence — bounded, not a new full-system audit

Before the implementation PR is considered ready for review, its author must provide:

1. **Touched-surface matrix**: exact changed tables/constraints, REST routes, application services, projections, workers and tests; each row states current behavior, target behavior and compatibility.
2. **Four-boundary authorization tests**: Product Task/WorkPackage management, Project execution, Task binding, Product Acceptance; include cross-tenant, wrong-Product, no-Project-access and non-human-actor rejection.
3. **Affected-transaction concurrency tests**: Task Revision advancement vs Acceptance/Completed; WorkPackage membership vs lifecycle/update. Record lock order and retry/deadlock behavior for these transactions only.
4. **Migration validation**: existing Project-owned records remain readable and semantically unchanged; legacy Acceptance cannot satisfy current Revision; migration failure is recoverable; no inferred backfill.
5. **Evidence tests**: source provenance and authorization are enforced; Product membership cannot read a source Project resource without Project permission.
6. **Projection tests**: stable Product/WP identity, tenant separation and concurrent update conflict detection.

The implementation author may discover a newly affected caller while producing this evidence. Such a caller is added to the touched-surface matrix; this does not reopen an unbounded repository census.

## 10. Deferred conditions and reopening triggers

| Deferred item | Reopen only when |
|---|---|
| Full C-1 caller census | Alpha changes a new consumer family or an observed affected path cannot be bounded |
| Full C-2 authorization inventory | New cross-domain delegation/sharing is introduced |
| Full C-3 global lock census | Alpha adds a new shared lock root or evidence shows a broader deadlock cycle |
| Full C-4 historical backfill/parity | A later release removes legacy fields/routes or explicitly migrates old records |
| Full C-5 Git projection redesign | Existing adapter cannot satisfy Product identity, tenant isolation and concurrency |
| Platform-wide Evidence drift | A new provider or cross-tenant source requires a shared contract |
| Full MCP/worker/admin/import census | One of those paths is changed to create/read/execute Product-native Task or Product WorkPackage |

Deferred means **not an Alpha prerequisite**, not “resolved”. Any affected path must still be proven safe before it is included in Alpha.

## 11. Decisions still required before design freeze

This candidate narrows scope but does not pretend all physical design details are settled. The following must be made explicit in a focused implementation design, using a refreshed source HEAD:

- exact touched-table and API/consumer matrix;
- stable Product/WP identity and projection storage key;
- minimum Evidence fields and source authorization check;
- additive migration sequence and recoverable failure behavior;
- exact authorization role/action mapping using IV-ACCESS-001;
- proof that all Alpha Task execution entry points reject an unbound Product-owned Task.

These are bounded deliverables. They do not require a 425-file full census or a platform-wide redesign.

## 12. Status and authorization

- V0.14 is a proposed Alpha baseline, **not Owner-accepted** until the Owner explicitly accepts it.
- V0.13 remains the detailed historical candidate and review evidence; its broader inventories are not all Alpha implementation requirements.
- The Alpha complexity-reduction report is scope rationale, not an implementation approval.
- No `Idevance/ai-pm` source, SQL/DDL, migration, API, test or runtime data was modified in preparing this candidate.
- No PR, merge, release, deployment, backfill or Owner Acceptance occurred.
- Implementation remains unauthorized until separately approved.
