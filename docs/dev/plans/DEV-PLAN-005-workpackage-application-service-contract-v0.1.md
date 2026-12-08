# DEV-PLAN-005 — WorkPackage Application Service Contract V0.1

- Status: **PROPOSED APPLICATION CONTRACT — NOT APPROVED — NOT IMPLEMENTATION AUTHORIZATION**
- Version: 0.1
- Date: 2026-12-08
- Parent logical baseline: [DEV-PLAN-002 V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Owner-approved design baseline
- Physical schema reference: [DEV-PLAN-004 V0.2](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md) — proposed only
- Source gap analysis: [DEV-REVIEW-005](../reviews/DEV-REVIEW-005-workpackage-current-implementation-gap-analysis-2026-12-08.md)
- Domain decisions: [DEV-DECISION-003 §17 and §23](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md)
- Exact AI-PM source inspected: [`Idevance/ai-pm` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: application-level commands, authorization boundaries, transaction ownership, cross-domain service reuse, idempotency, audit, and read contracts. No REST route, MCP schema, executable DDL or implementation code is specified here.

> This document is a proposed contract. It does not amend the approved logical baseline, approve DEV-PLAN-004, reserve a migration number, activate an implementation Task, or authorize source/schema/API/MCP/UI/Outbox/runtime changes.

## 1. Purpose and contract hierarchy

This document defines how the WorkPackage domain is to be operated by application services without duplicating existing AI-PM business domains.

The contract hierarchy is:

1. **Domain decisions** define business meaning and non-negotiable invariants.
2. **Application Services** coordinate use cases, authorization, transactions, idempotency, domain adapters and audit.
3. **PostgreSQL** enforces identity, project/tenant isolation, cardinality, immutable references and concurrency invariants.
4. **Git document adapter** owns Markdown body commits and returns exact document/revision identities.
5. **Existing domain services** remain authoritative for Requirement, Task, TaskPlan, Knowledge and Milestone operations.
6. **REST / MCP / frontend** are adapters. They must not own business invariants or write around Application Services.

No new generic `WorkObject` aggregate or generic cross-domain document store is introduced.

## 2. Existing AI-PM capabilities to preserve

| Existing capability | Contract disposition |
|---|---|
| Requirement aggregate, revision, confirmation and impact workflows | Reuse. Add typed Accountable Owner assignment and expose exact approved Requirement Revision references to WorkPackage. |
| `requirement_acceptance_criterion` and Requirement verdict path | Reuse unchanged. These remain Requirement-owned criteria, not WorkPackage outcome criteria. |
| Task aggregate, status machine, revision, dependencies, repository binding, Task acceptance criteria and delivery review | Reuse. Extend Task creation contract with explicit classification and Primary WorkPackage assignment. |
| TaskPlan aggregate, approval and idempotent materialization | Reuse. Extend each approved task draft with classification / Primary WorkPackage / administrative reason and include them in revision content hash. |
| `task_requirement` execution-basis traceability | Reuse unchanged. It is not the WorkPackage `realizes` relation. |
| `task_dependency` graph | Reuse unchanged. It is not the WorkPackage decomposition DAG. |
| Knowledge Git document ledger and write coordinator | Reuse the identity, commit/hash, operation-id, base-revision and reconciliation concepts. Extend the adapter to support draft/candidate revisions; the current create path publishes immediately and cannot be called unchanged. |
| Existing Milestone aggregate and `SignAcceptance` red-line command | Reuse identity and protected command boundary. Extend its single transaction to persist baseline-pinned acceptance and criterion-scoped evidence. |
| `core.work_item` registry / activity projection | Extend target registration for `work_package`; it remains a projection and is not the WorkPackage lifecycle store. |
| Audit / policy / project access infrastructure | Reuse existing authorization and audit mechanisms; exact implementation mapping must be verified at implementation-time exact HEAD. |

## 3. Application Service boundaries

The names below are logical service boundaries, not commitments to exact Rust module names.

### 3.1 WorkPackageService

Owns WorkPackage aggregate lifecycle and coordinates the following operations:

- `create_draft`
- `create_revision`
- `transition_lifecycle`
- `record_outcome_evidence`
- `mark_outcome_achieved`
- `cancel`
- `supersede`
- `get_detail` / `list` (read model)

It does **not** create or execute Tasks, approve Requirements, accept Milestones, publish KB documents or mutate PC/ProjC cognition objects.

### 3.2 WorkPackageResponsibilityService

Owns typed WorkPackage responsibility assignments:

- `assign_initial_owner` — internal part of aggregate creation; not a separate post-create operation.
- `replace_accountable_owner`
- `add_contributor` / `close_contributor`
- `add_domain_reviewer` / `close_domain_reviewer`
- `list_responsibility_history`

Requirement responsibility remains a sibling typed service/table, not a polymorphic owner API.

### 3.3 WorkPackageRequirementService

Owns the WorkPackage `realizes` relation:

- `link_approved_requirement_revision`
- `rebaseline_requirement`
- `close_requirement_link`
- `list_requirement_coverage`

It calls the Requirement read/validation boundary; it does not edit Requirement content or confirmation state.

### 3.4 WorkPackageGraphService

Owns WorkPackage decomposition edges:

- `add_decomposition_edge`
- `close_decomposition_edge`
- `get_decomposition_graph`

It does not call or reuse Task dependency mutation APIs. It uses a distinct project-scoped graph lock namespace and cycle check.

### 3.5 WorkPackageMilestoneService

Owns the `contributes_to` relation:

- `add_contribution`
- `close_contribution`
- `list_milestone_contributions`

It cannot accept, reopen or change Milestone status.

### 3.6 TaskCreationService integration

Task creation remains owned by the existing Task application/domain path. A shared transactional helper/port must validate and persist Task classification and Primary WorkPackage assignment with the Task row, revision, acceptance criteria, audit and WorkObject registration.

No WorkPackage service may create a Task by direct SQL.

### 3.7 MilestoneAcceptance extension

Milestone acceptance remains owned by the existing `ProjectCommand::SignAcceptance` / `PgCommandExecutor::sign_acceptance` protected command. It is not a new WorkPackage service and cannot be invoked through a new status-changing bypass.

### 3.8 GitDocumentPort

A shared adapter boundary for typed business aggregates that use Git-backed Markdown:

- create a canonical document identity with a draft/candidate initial revision;
- append a new candidate revision using `base_revision_id` and `operation_id`;
- return `document_id`, `document_revision_id`, Git commit SHA, content hash and canonical path;
- reconcile Git-committed / PostgreSQL-unrecorded operations;
- never silently publish a draft.

The existing `ai.document_revision.status` CHECK already permits `draft / published / rejected / rolled_back`; therefore the WorkPackage adapter should reuse `draft` unless a separate lifecycle decision proves another value is needed. The current `knowledge::create_document` implementation hardcodes `published`, which is the actual compatibility gap. The adapter must reuse the existing Knowledge write coordinator's project serialization, idempotency and base-revision conflict discipline. It must not create a second independent Git ledger.

### 3.9 RequirementResponsibilityService integration

Requirement remains owned by its existing Requirement service. That service must add `replace_accountable_owner` and make initial Owner assignment mandatory in `create_requirement`: lock the active-human principal first, then insert the Requirement root, initial Requirement Revision and Owner assignment in one transaction. The Requirement and WorkPackage responsibility tables remain separately typed; no shared polymorphic owner table is introduced.

## 4. Command contracts

All mutating commands carry a trusted execution context, target tenant/project, actor principal, authorization source, expected aggregate revision where applicable, and a stable idempotency/operation key where retry can repeat side effects.

| Command | Required input | Preconditions | Atomic result |
|---|---|---|---|
| Create Requirement | existing Requirement payload + mandatory initial Owner principal | Project active; caller authorized; Owner active human; Requirement code unused | Requirement root + initial Requirement Revision + exactly one typed Requirement Owner + WorkObject registration/activity + audit in one transaction |
| Create WorkPackage Draft | project, code/title, Markdown, initial Owner principal, operation_id | Project active; caller authorized; Owner active human; code/doc_key unused | Canonical document identity + draft document revision + WorkPackage root + WorkPackage revision + exactly one Owner + WorkObject registration/activity + audit |
| Create WorkPackage Revision | WP id, expected WP revision, Markdown, change reason, operation_id, base document revision | WP writable; expected revision matches; caller authorized; base is current canonical document revision | Git candidate revision + immutable WP revision pin + current pointer/row revision update + audit |
| Replace Accountable Owner | WP id, expected WP revision, new human principal, reason | New principal active human; caller authorized; target WP exists in project | Close old assignment + insert new assignment + aggregate revision/audit; no committed ownerless state |
| Add/Close Contributor or Domain Reviewer | WP id, principal, assignment role, effective time/reason | Caller authorized; principal eligibility per role policy | Append/close typed assignment + audit; never satisfies Accountable Owner |
| Link Requirement Revision | WP id, Requirement id + exact Requirement revision id | Requirement and revision belong to same tenant/project; Requirement revision is approved/currently linkable under Requirement policy | Append `realizes` link + audit; no Requirement mutation |
| Re-baseline Requirement | WP id, expected WP revision, new approved Requirement revision, impact rationale | Explicit request; new revision validated by Requirement service; caller authorized | Close old current link + insert new pinned link + impact/audit record; previous link retained |
| Add/Close decomposition edge | parent WP, child WP, reason | Both endpoints same tenant/project; not same id; project graph lock acquired; no cycle | Append/close DAG edge + audit |
| Add/Close Milestone contribution | WP id, Milestone id, reason | Same tenant/project; both aggregates valid | Append/close `contributes_to` + audit; no acceptance/status mutation |
| Create delivery Task | Task payload + `classification=delivery` + exactly one `primary_work_package_id` | WP exists in same tenant/project and is assignable; Task caller authorized | Task + Task Revision + acceptance criteria + Primary assignment + audit + WorkObject activity in one transaction |
| Create administrative Task | Task payload + `classification=administrative` + non-empty administrative reason; no WP id | Caller authorized; explicit administrative classification | Task + Task Revision + reason + audit in one transaction; no Primary WP relation |
| Record WorkPackage evidence | WP revision, criterion id, typed source reference, exact source revision/hash, rationale | Criterion belongs to pinned WP revision; source adapter validates visibility, identity and authority | Append-only evidence row + audit; no automatic outcome transition |
| Mark outcome achieved | WP id, expected WP revision, evidence-set reference or deterministic evidence selection | All required criteria for current WP revision have qualifying evidence; source adapters revalidate evidence authority; caller authorized | Set `outcome_achieved` and timestamp + audit; no formal acceptance record |
| Sign Milestone Acceptance | Existing protected command + trusted RedlineApproval context | Human-only red-line source; exact approved acceptance baseline; every required criterion has pinned qualifying evidence; expected Milestone revision valid | Immutable acceptance + exact evidence set + Milestone accepted status/revision + audit in one transaction |

### 4.1 No implicit inference

The service must not infer:
- WorkPackage Owner from Project Owner/Lead, creator, Task Assignee, Approver Grant holder or revision confirmer;
- Primary WorkPackage from Task title, Requirement link, Milestone pointer, repository, TaskPlan proximity or shared code;
- administrative classification from an empty/missing WorkPackage;
- approved Requirement Revision from the Requirement's current pointer without checking its approval state;
- evidence authority from a URL, document title or AI-generated confidence.

## 5. Transaction and consistency contracts

### 5.1 WorkPackage creation: Git + PostgreSQL saga

Git and PostgreSQL cannot participate in one atomic transaction. Creation must therefore use an idempotent operation protocol:

1. Validate request shape, project access and caller authorization.
2. Resolve/lock the active-human Owner principal **before** inserting or locking the WorkPackage aggregate; reserve a stable operation_id and deterministic document key.
3. Through GitDocumentPort, create the Markdown file and candidate Git commit under the existing project-level Knowledge write coordinator. Record the document revision as `draft` (already permitted by the current schema); do not publish.
4. In one PostgreSQL transaction: re-check Project active state and operation claim; insert `ai.project_document` identity and draft `ai.document_revision`; insert WorkPackage root and initial immutable WorkPackage Revision pin; insert the initial Accountable Owner assignment; register WorkObjectEntry and initial activity; append audit; complete operation ledger.
5. Commit. A deferred existence check verifies exactly one current Accountable Owner and a valid current revision.
6. If Git succeeds but PostgreSQL fails, retry with the same operation_id and reconcile the same commit; never create a second document or publish it as a workaround.

No WorkPackage aggregate may commit without its initial Owner, canonical document identity and first revision.

### 5.2 New WorkPackage revision

1. Read and validate current WP/document revision.
2. Create a Git candidate revision using the exact base document revision and stable operation_id.
3. Begin PostgreSQL transaction; lock WorkPackage root; compare expected WP row revision and current document revision against the base.
4. Insert immutable `ai.document_revision` and `work_package_revision` pins; insert revision-scoped outcome criteria from the submitted Markdown manifest; update current revision pointer and optimistic revision; append audit; complete operation.
5. Commit.
6. If the base changed between Git commit and PostgreSQL finalization, do not move the pointer. Retain the Git commit as an unreferenced/reconcilable candidate and return a conflict; a retry must rebase explicitly.

A WorkPackage business revision number and Git document revision number are independent counters. The immutable pair of IDs is the authority link.

### 5.3 Responsibility lock order

For both Requirement and WorkPackage Owner assignment and principal eligibility mutations:

1. Lock all affected principal rows in ascending principal UUID order.
2. Validate the incoming Owner is active and `kind='human'`.
3. Lock the aggregate root.
4. Close the existing current Owner assignment and insert the replacement in the same transaction.
5. Update aggregate revision/audit and commit.
6. Deferred checks validate exactly one current Owner at commit.

The initial Requirement and WorkPackage create flows lock the Owner principal before inserting the aggregate root. Requirement's existing `create_requirement` transaction must be extended so its root, initial revision and initial Owner commit together. Principal deactivation/type-change paths must use the same principal-first protocol and reject a change while the principal remains a current Owner. The existing direct principal-active update path must be brought behind this owner-aware transaction boundary before enforcement.

Contributor/Reviewer changes must not weaken the Accountable Owner invariant. Deferred final-state checks must not introduce a reverse aggregate→principal lock order.

### 5.4 Requirement re-baseline

The Requirement service validates the target Requirement and exact approved revision. WorkPackageRequirementService then locks the WorkPackage, checks expected revision, closes the previous active relation and inserts the new exact pin in one transaction. The operation retains old relation history and records the reason and impact reference.

No Requirement update automatically changes a WorkPackage link. No WorkPackage operation confirms or approves a Requirement.

### 5.5 WorkPackage decomposition DAG

All edge writers acquire the same tenant/project-scoped transaction lock before checking reachability or mutating edges. Under that lock, the service/DB guard rejects self-edges and any edge that would create a cycle. Multiple parents are valid. Task dependency locks are not reused.

### 5.6 Task creation transaction

The shared Task creation helper is called from every existing SQL writer and participates in the caller's transaction. It inserts the Task and Primary WorkPackage relation atomically; there is no intermediate committed delivery Task without its WorkPackage.

Required integration points:
- `pm_write::create_task` (REST + Discovery shared funnel);
- `PgCommandExecutor::create_task` (Planner single command);
- `PgCommandExecutor::create_tasks` (cold-start batch and approved Repository Import convergence);
- `task_plan::materialize_plan` (direct SQL writer).

TaskPlan's approved task payload must include `classification`, `primary_work_package_id` for delivery tasks, and `administrative_reason` for administrative tasks. These fields are part of serialized revision content and therefore the approved content hash. Materialization validates the WP's tenant/project/lifecycle and inserts Task + assignment in the same transaction. A TaskPlan revision cannot be silently edited after approval to add or change its WorkPackage.

Existing tasks are not backfilled by inference. Backfill decisions require explicit source records or human decisions. `legacy_unclassified` is a migration classification, not a permitted new-task default.

### 5.7 Outcome achieved

The service evaluates the current WorkPackage Revision only. Every required outcome criterion must have at least one qualifying evidence record; the evidence must point to that same WorkPackage Revision and criterion. Source adapters re-check source visibility, exact revision, hash and authority status immediately before transition.

The transition records a deterministic evidence set/version and audit. It does not create a formal acceptance record. Under the Owner-confirmed rule in DEV-DECISION-003 §24, later evidence invalidation is append-only: record the invalidation/retraction reason, actor/time and source provenance without deleting or rewriting the original evidence. It does not silently erase the historical `outcome_achieved`; resumption requires an explicit authorized Reopen operation. The precise persistence shape for invalidation and source-authority freshness adapter remain technical gates in §9.

### 5.8 Milestone acceptance

The only formal write path remains the existing protected `SignAcceptance` command.

The extension must:
1. Require a human actor and trusted `CommandSource::RedlineApproval`; the approval ID is obtained from trusted execution context, never caller-controlled command input.
2. Look up an existing acceptance by trusted approval ID **before** applying the expected-revision stale guard. A redelivery returns the original immutable acceptance.
3. Lock the Milestone and validate expected Milestone revision and current approved acceptance baseline.
4. Validate every required criterion and the exact evidence set against that baseline.
5. Insert immutable acceptance and criterion-scoped evidence pins; update Milestone accepted status/revision; append audit in the same transaction.
6. Enforce unique approval identity. A later reaccept after a permitted reopen must use a new approval ID and a new acceptance number.

Task acceptance criteria/verdicts and Requirement acceptance criteria/verdicts are not Milestone acceptance and must not be reused as the Milestone aggregate.

## 6. Authorization and human authority

- All reads and writes are scoped to the execution context's tenant/project and existing project visibility/authorization policy.
- Application Services enforce authorization before mutation and re-check security-sensitive state inside the transaction.
- Accountable Owner is a responsibility assignment, not automatically a permission grant or universal approval authority.
- Contributor and Domain Reviewer assignments do not satisfy Owner cardinality and do not automatically grant write access.
- AI/Agent actors may prepare WorkPackage drafts, revisions, evidence and proposals only within the existing policy grants. They cannot assign a human Owner on behalf of a human without explicit authority, approve their own protected proposal, or sign Milestone acceptance.
- Formal Requirement confirmation and Milestone acceptance remain human-governed according to their existing domain contracts.
- Cross-domain evidence access is deny-by-default. KB/PC/ProjC retrieval may supply evidence references, but cannot bypass the source domain's visibility or confirmation authority.
- A service adapter must not convert an inaccessible source into an evidence claim by copying its content into WorkPackage Markdown.

Exact permission names/grants must be mapped to the current policy engine at implementation-time exact HEAD; this document does not invent new grant identifiers.

## 7. Audit, idempotency, events and projections

### 7.1 Audit

Every successful state-changing operation appends an audit record in the same PostgreSQL transaction as the domain mutation. Audit records identify actor principal, trusted execution source, target aggregate, operation, before/after revision and relevant source/evidence IDs.

Failed validation or conflict attempts do not create success audit records. Security-denial telemetry follows existing platform policy and is not substituted for domain audit.

### 7.2 Idempotency

- Git writes use the existing project-level write coordinator, operation_id and base_revision_id semantics.
- PostgreSQL operation claims and unique business keys make retries return the original result.
- TaskPlan materialization preserves existing `(plan_revision_id, plan_task_key)` idempotency and additionally guarantees a single Primary WorkPackage relation.
- Milestone acceptance is idempotent by trusted approval ID.
- Relationship creation uses stable request operation IDs or natural unique active-edge/link keys; retry must not duplicate history rows.
- An idempotency key cannot be reused with a different payload hash.

### 7.3 Outbox

This contract does not invent WorkPackage event names or claim that current Outbox delivery is ready for these new semantics. Event production is a separate integration contract gated by the existing Outbox readiness audit. If/when approved, event append must share the domain transaction, use versioned payloads, tenant/project/object identity, exact revision/evidence references and idempotent consumers.

### 7.4 WorkObject projection

WorkPackage registration and initial activity are part of creation's PostgreSQL transaction when the registry target extension is enabled. Subsequent projection updates must be derived from authoritative WorkPackage state and may not become a second lifecycle authority.

## 8. Read model contracts

Read models are query/assembly operations, not mutation paths:

- **WorkPackage detail:** root status/revision/current Markdown revision, Accountable Owner and responsibility history, outcomes/evidence, Requirement realization pins, decomposition edges, Milestone contributions, Primary Tasks and derived progress/blockers.
- **Project WorkPackage board:** status buckets, Owner, current revision, outcome readiness, risk/blocker summaries and Task progress; no manually authoritative percentage.
- **Requirement coverage:** WorkPackages linked to each exact Requirement revision, relation history and re-baseline impact.
- **Milestone contribution view:** all contributing WorkPackages and their pinned revision/outcome snapshots; contribution does not imply acceptance.
- **Responsibility history:** current and historical assignments with effective interval, actor, reason and supersession.
- **Outcome readiness:** per required criterion, qualifying evidence count and source authority freshness; missing/invalid evidence is explicit.
- **Task list/context:** include Primary WorkPackage identity and title without changing Task execution assignee or Task state semantics.

All read models must enforce tenant/project visibility at the source query and on each external evidence expansion. Derived indexes are rebuildable; they never replace typed domain rows or Git Markdown.

## 9. Open contract gates before executable SQL

The following items are deliberately not silently decided here:

1. **WorkPackage outcome reopening semantics — business rule resolved by Owner (2026-12-08):** `outcome_achieved` is evidence-backed for the current WorkPackage Revision; no direct status rollback is allowed. Reopening requires an explicit authorized operation, reason and audit record. If evidence becomes invalid, preserve the historical outcome and evidence, record the invalidation/retraction, and require explicit reopening before resuming work. If scope changes, create a new immutable WorkPackage Revision; never rewrite the revision that achieved the prior outcome. The exact full lifecycle transition graph and cancellation/supersession preconditions remain technical design work.
2. **Evidence validity/invalidation — business semantics partly resolved:** preserve evidence immutably and append a provenance-bearing invalidation/retraction record; never silently erase a prior outcome. Still define the source adapter registry, authority freshness rules, exact invalidation persistence shape and whether evidence may satisfy multiple criteria.
3. **Outcome evaluation:** exact verification kinds/operators and whether evidence may satisfy more than one criterion; deterministic evidence-set identity/hash.
4. **Milestone acceptance baseline governance:** exact command/proposal type and which existing approval mechanism approves a new acceptance baseline. The final acceptance itself remains the existing SignAcceptance red line.
5. **Milestone reopen/reaccept:** exact authorized reopen path and acceptance numbering behavior, consistent with immutable historical acceptance.
6. **Owner replacement permission:** exact policy grants and whether a current Owner, Project Lead or designated governance actor may initiate the change. The exactly-one-human Owner invariant is not open.
7. **Document adapter contract:** exact shared GitDocumentPort API, draft status vocabulary, Git/DB reconciliation records, and project lock interoperability.
8. **Task classification mapping:** audit existing `task_type` usage and define a non-lossy new classification column/API mapping; do not reuse `task_type` until semantics are proven equivalent.
9. **REST/MCP/UI contracts:** exact routes, request/response schemas and UI flows after Application Service contract approval. MCP must call shared services; no independent writer.
10. **Outbox event contract:** event families, versioning, replay, idempotency and consumer readiness, only if eventing is required for the rollout.
11. **Live database catalog:** verify deployed constraints, triggers, RLS, SQLx migration history and data shape at the target environment.
12. **Lock and failure rehearsal:** validate principal-first lock order, project graph serialization, Git-commit/DB-failure reconciliation and Task producer concurrency under integration tests.

Any open gate that changes confirmed domain meaning must return to the Owner as an explicit decision request. Technical implementation details may be resolved by the implementation owner and independent reviewers without weakening approved invariants.

## 10. Required test contracts

| Area | Required scenarios |
|---|---|
| Create | draft document is not published; Git/DB retry returns same IDs; ownerless creation cannot commit; duplicate operation payload mismatch rejected |
| Revision | stale WP revision rejected; stale document base rejected; Git commit/DB failure reconciles; revision pins immutable |
| Owner | active human accepted; inactive/non-human rejected; concurrent replacements serialize; principal deactivation races rejected; historical intervals do not overlap |
| Requirement | only approved exact revision links; cross-project link rejected; re-baseline retains old relation; no automatic repin |
| DAG | self-edge and direct/indirect cycle rejected; multiple parents accepted; concurrent opposite-edge race serialized |
| Task writers | REST, Discovery, Planner single, cold-start batch, Repository Import convergence and TaskPlan materialization all enforce identical classification/assignment semantics |
| TaskPlan | WorkPackage identity included in approved revision hash; materialization retries idempotently; missing/changed/inactive WP rejected |
| Milestone | contribution does not accept; stale baseline rejected; wrong criterion/evidence pin rejected; approval replay before stale-revision check returns same acceptance; AI/service cannot sign |
| Outcome | missing required criterion blocks; evidence from wrong WP revision/criterion blocks; inaccessible/draft/speculative source blocks; invalidation is append-only and never erases historical outcome; explicit Reopen required before resumption |
| Security | cross-tenant/project IDs, KB/PC/ProjC source references and read expansions cannot leak data |
| Audit | every successful mutation and acceptance is transactionally audited; failure rolls back all business writes |
| Projection | WorkObject is consistent but never overrides aggregate state; derived progress deduplicates multi-parent children |

## 11. Rollout dependency order

1. Freeze the service contracts and resolve §9 gates.
2. Independently review the service contract against current source and approved domain decisions.
3. Freeze GitDocumentPort draft/reconciliation semantics and shared Task insertion helper.
4. Finalize DEV-PLAN-004 DDL and exact composite FK/trigger design.
5. Independently review executable SQL and inspect the live target DB catalog.
6. Only after separate Owner authorization, create/activate implementation Task and execute staged migrations.
7. Roll out additive schema and read-only projections first.
8. Roll out WorkPackage services and Task producer extensions while hard enforcement remains disabled.
9. Backfill only grounded explicit historical mappings; observe invariant metrics.
10. Enable deferred Primary WorkPackage and exactly-one Owner enforcement after all producers and backfill are verified.
11. Run staging rehearsal, backup/restore and recovery checks before any production operation.

## 12. Authority and implementation boundary

- DEV-PLAN-002 V1.1 remains the Owner-approved logical design baseline.
- DEV-PLAN-003 V0.2 and DEV-PLAN-004 V0.2 remain proposed technical designs.
- This DEV-PLAN-005 V0.1 is proposed and not approved.
- No source code, database schema, migration, REST/MCP contract, frontend, Outbox runtime, production database or deployment was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
- A future approval of this Application Service Contract will still not itself authorize implementation; implementation requires a separately scoped and explicitly activated Task.
