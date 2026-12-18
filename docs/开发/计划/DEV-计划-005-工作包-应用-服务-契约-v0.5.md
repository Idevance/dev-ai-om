# DEV-PLAN-005 — WorkPackage Application Service Contract V0.5

- Status: **APPROVED APPLICATION-SERVICE DESIGN BASELINE — NOT IMPLEMENTATION AUTHORIZATION**
- Version: 0.5
- Date: 2026-12-08
- Supersedes: [DEV-PLAN-005 V0.4](DEV-PLAN-005-workpackage-application-service-contract-v0.4.md), V0.3, V0.2 and V0.1 (retained for history)
- Logical baseline: [DEV-PLAN-002 V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Owner-approved
- Physical blueprint: [DEV-PLAN-004 V0.4](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.4.md) — proposed 18-table physical contract, not executable DDL
- Technical integration package: [DEV-PLAN-003 V0.3](DEV-PLAN-003-workpackage-18-table-technical-implementation-package-v0.3.md) — proposed, not executable DDL
- Domain decisions: [DEV-DECISION-003](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md), especially §§17 and 23–28
- Implementation gap evidence: [DEV-REVIEW-005](../reviews/DEV-REVIEW-005-workpackage-current-implementation-gap-analysis-2026-12-08.md)
- AI-PM source baseline inspected: `Idevance/ai-pm/master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`

> V0.5 incorporates the independent review corrections and the Owner-confirmed low-friction project collaboration principle. Ordinary project operations use active human project membership as the sole authorization boundary; specialized grants and approval steps are reserved for explicitly protected business decisions. AI agents act through a sponsoring human member's project-scoped authorization context and cannot impersonate a human for ownership or protected approvals. Milestone baseline approval, formal acceptance and reopening eligibility are now Owner-confirmed as any active human Project Member, with one human confirmation and immutable history. This is an Owner-approved application-service design baseline. It is not executable DDL, source implementation, migration authorization or Task activation.

## 1. Purpose and authority

This contract defines application-service boundaries and transactional behavior for the approved WorkPackage domain model. It extends existing Requirement, Task, TaskPlan, Knowledge, Milestone, approval and WorkObject capabilities; it must not create parallel implementations of those domains.

Authority order:

1. DEV-DECISION-003 §§17 and 23–28 — confirmed business rules and V0.5 service-contract approval.
2. DEV-PLAN-002 V1.1 — approved logical persistence baseline.
3. DEV-PLAN-005 V0.5 — Owner-approved application-service design baseline.
4. DEV-PLAN-004 / 003 — proposed physical implementation designs; not approved.
5. Current source — evidence of implementation reality, not authority to weaken target behavior.

The contract does not authorize source changes, SQL, migrations, API/MCP/UI/Outbox changes, production operations, implementation Task creation/activation, merge, release or deployment.

## 2. Exact source baseline and verified compatibility facts

All source facts below were inspected on `master` at `1e85c77d75cf145838f1068f3c1850fe07261f3d`.

| Source | Blob SHA | Verified fact and impact |
|---|---|---|
| `crates/pm-application/src/command_executor/executor.rs` | `35e80e932c3970ed4b6dc899bff981586ce22ced` | `sign_acceptance` currently locks Milestone, checks expected revision, updates status and writes audit. It does not yet persist acceptance identity/evidence or evaluate a baseline. |
| `crates/pm-domain/src/command.rs` | `18d32f9f5dff61e16a9a5dabb739258b4d50e504` | `ProjectCommand::SignAcceptance` is a red-line command. |
| `crates/pm-application/src/command_executor/mod.rs` | `fabcabea48524774f2142651b481310cb5af35b6` | Trusted `CommandSource::RedlineApproval { approval_id }` is part of `ExecutionContext`; the ID is not caller command data. |
| `crates/pm-application/src/supervision/approval.rs` | `4b142b024a77dbf6367726ed4432fc3595ed5966` | Existing generic proposal approval executes approved commands through `RedlineApproval`; execution failure is surfaced and recorded. |
| `crates/pm-application/src/knowledge_write_coordinator.rs` | `a71c1a57f9d157faafb3fc1680ae0ea01c4a571b` | Existing project-scoped session advisory lock, operation ledger, idempotent replay and base-revision helper can be reused. |
| `crates/pm-application/src/knowledge.rs` | `fe952d12f0368208fdeedd8b1b2487f3ddd9fa6c` | `create_document` writes Git before DB finalization under the project lock and operation ledger, but hardcodes initial `ai.document_revision.status='published'`. |
| `crates/pm-application/src/task_plan.rs` | `2f97f26628025cc7e4198e79628eb57c2a31bd3f` | `PlanTaskDraft` currently has no classification or Primary WorkPackage field; `materialize_plan` directly inserts `delivery.task`. |
| `crates/pm-application/src/pm_write/task.rs` | `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a` | REST/Discovery shared Task writer directly creates Task, revision, acceptance criteria, audit and WorkObject in one transaction. |
| `crates/pm-application/src/ai_team_policies.rs` | `5fc9556e46e2e5cc915f4d1e1c5c575ba5ea6331` | `task_type` is a policy layer in the organization → project → task_type → task composition. |
| `crates/pm-application/src/run_dispatch/claim.rs` | `a6761b5ba2392e36949b1c5b281e4e10c977f77b` | Task `task_type` is read into dispatch policy composition. |
| `crates/pm-application/src/review/decide.rs` | `cd8ccb9646112077edd26de5657b18617bf06094` | Review/dispatch reads Task `task_type`; it is not a safe alias for delivery/admin classification. |
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` | `delivery.task.task_type` is an existing nullable field; it is semantically used by execution policy and must remain independent. |
| `crates/pm-application/src/design/approval.rs` | `dfaf1aef4828511a90db9dd90a075bf3dfc817e6` | `design.design_approval` serves design revision, ADR acceptance and implementation baseline freeze; it is not Milestone acceptance-baseline approval. |

The source inspection confirms that the WorkPackage implementation must be an extension of existing service paths, not table-only CRUD.

## 3. Service boundaries

| Service / port | Owns |
|---|---|
| `RequirementService` + `RequirementResponsibilityService` | Requirement creation/revisions/confirmation and typed Requirement Owner assignments |
| `WorkPackageService` | WorkPackage aggregate, immutable revision pins, lifecycle transitions and detail reads |
| `WorkPackageResponsibilityService` | Accountable Owner, Contributor and Domain Reviewer assignments/history |
| `WorkPackageRequirementService` | Exact approved Requirement revision `realizes` links and explicit re-baseline |
| `WorkPackageGraphService` | Project-local DAG edge creation/removal and cycle serialization |
| `WorkPackageMilestoneService` | `contributes_to` relation only; never accepts a Milestone |
| `WorkPackageEvidenceService` | Criterion-scoped evidence validation, append-only evidence invalidation and outcome evaluation |
| `TaskCreationService` integration | One shared Task + classification + Primary WorkPackage transaction used by every Task writer |
| `TaskPlanService` integration | Approved plan payload carries classification and Primary WorkPackage identity in the content hash |
| `MilestoneAcceptanceService` extension | Baseline proposal/approval, evidence evaluation, protected SignAcceptance, reopen and reaccept history |
| `GitDocumentPort` | Shared Git-backed Markdown identity/revision write coordination with draft/published lifecycle parameter |
| Existing `WorkObject` projection | Registration/activity projection only; never a second aggregate or lifecycle authority |

No WorkPackage service may create Tasks through direct SQL. MCP and REST must call these same services; they are adapters, not independent writers.

## 4. Commands and transaction contracts

All mutations carry trusted tenant/project/actor context, authorization source, expected aggregate revision where relevant, and stable idempotency/operation identity when retries can repeat side effects.

| Command | Preconditions | Atomic result |
|---|---|---|
| Create Requirement | Project active; caller authorized; initial Owner is active human | Requirement root + initial revision + exactly one typed Owner + audit in one transaction |
| Create WorkPackage Draft | Project active; caller authorized; code/doc_key unused; initial Owner active human | Git-backed canonical document identity + draft document revision + WP root/revision + exactly one Owner + WorkObject registration/activity + audit |
| Create WorkPackage Revision | Expected WP revision and exact document base match; WP writable; reason present | Git candidate + immutable document/WP revision pins + criteria snapshot + current pointer/revision + audit |
| Replace Accountable Owner | Expected WP revision; replacement is active human; authorization passes | Close old interval + insert new interval + update aggregate revision + audit; no committed ownerless state |
| Add/close Contributor or Domain Reviewer | Caller is an active human Project Member; target is an eligible active human principal; assignment interval constraints pass | Append/close typed assignment + audit; cannot satisfy Owner invariant; no role-specific grant or caller permission tier |
| Link Requirement | Exact approved Requirement revision, same tenant/project | Append `realizes` pin + audit; no Requirement mutation |
| Re-baseline Requirement | Explicit request, approved target revision, impact rationale | Close prior current relation + insert new exact pin + audit |
| Add/close decomposition edge | Same project; not self-edge; graph lock; no cycle | Append/close DAG edge + audit |
| Add/close Milestone contribution | Same tenant/project; both aggregates valid | Append/close `contributes_to` + audit; no acceptance/status mutation |
| Create delivery Task | Explicit `delivery` classification + exactly one Primary WP | Task + Task Revision + acceptance criteria + assignment + audit + WorkObject activity in one transaction |
| Create administrative Task | Explicit `administrative` classification + non-empty reason; no WP | Task + Task Revision + reason + audit in one transaction |
| Record evidence | Exact WP revision + criterion + typed source ref + source revision/hash | Append-only evidence row + audit; no implicit outcome transition |
| Mark outcome achieved | All required criteria on current WP revision have qualifying evidence | Immutable evaluation snapshot + `outcome_achieved` transition + audit |
| Reopen WorkPackage | Explicit authorized Reopen + mandatory reason | Append reopen audit/event; retain prior achieved evaluation/evidence; move to permitted active state |
| Propose Milestone baseline | New immutable baseline revision + criteria + content hash | Draft/proposed baseline and proposal record; no current approved pointer change |
| Approve Milestone baseline | Human red-line approval of exact baseline hash | Approved baseline + current baseline pointer + Milestone revision + audit |
| Sign Milestone Acceptance | Existing protected command via trusted RedlineApproval; current baseline approved; evidence complete | Immutable acceptance + criterion evidence pins + status/revision + audit in one transaction |
| Reopen Milestone | Separate human red-line approval, mandatory reason | Retain all prior acceptances; change current Milestone lifecycle under revision guard; audit |
| Reaccept Milestone | New approval ID; current approved baseline; evidence complete | Next immutable acceptance number + new evidence snapshot + status/revision + audit |

### 4.1 No implicit inference

Never infer:
- Owner from Project Owner/Lead, creator, Task Assignee, Approver Grant holder or revision confirmer;
- Primary WP from Task title, Requirement link, Milestone pointer, repository, TaskPlan proximity or shared code;
- administrative classification from a missing WorkPackage;
- Requirement approval from its current pointer alone;
- evidence authority from a URL, title or AI confidence;
- Milestone acceptance from WorkPackage outcome or contribution.

## 5. Evidence and outcome contract

### 5.1 Evidence is immutable and criterion-scoped

Each WorkPackage evidence row identifies exactly one WorkPackage Revision and one criterion within that revision. The same source document/commit/test report may be independently referenced by multiple criteria, but each criterion association is a separate evidence row with its own rationale and validation. One evidence row must never be ambiguously reused across multiple criteria.

At record time and immediately before outcome evaluation, the source adapter returns a typed result and validates:
- source domain/type and object identity;
- tenant/project visibility and current caller access;
- exact source revision identity;
- content hash when the source is mutable;
- source-domain authority state (draft/speculative/rejected sources cannot satisfy required outcomes);
- source-specific revocation/retraction signals.

The adapter result is one of: `eligible` (with canonical source revision/hash and authority reference), `ineligible` (with a stable reason such as draft, rejected, superseded, retracted, access-revoked or hash-mismatch), or `temporarily_unavailable` (retryable; must not be treated as evidence absence or silently downgraded). Source adapters must not widen source-domain visibility merely because the caller is a Project Member.

A URL or copied excerpt is not evidence authority. Evidence from KB, PC or ProjC remains subject to the owning domain's access and authority rules.

### 5.2 Invalidation is append-only

**Owner-confirmed business rule (DEV-DECISION-003 §24):** evidence invalidation must not update/delete the original evidence row or silently erase a prior `outcome_achieved`.

Proposed technical contract:
- Add an append-only typed invalidation/retraction record referencing the exact evidence row.
- Record invalidation kind, source-domain event/reference, reason, actor, timestamp and operation/idempotency identity.
- Invalidation kinds should be a controlled registry, initially covering source-retracted, source-revision-superseded, content-hash-mismatch, source-access-revoked and authority-status-withdrawn. The registry is technical vocabulary and must be validated against actual source adapters before freeze.
- A repeated delivery of the same source invalidation event is idempotent. A new source state does not mutate an earlier invalidation record.
- Reinstatement does not erase invalidation; record a new validation/evidence row pinned to the new source state if it is again eligible.
- Invalidation makes that evidence ineligible for future outcome evaluations. It does not rewrite historical evaluations or acceptance records.
- If a currently achieved WorkPackage needs work resumed, the authorized explicit Reopen operation is still required.

The exact table/row shape is a DDL gate. Candidate design: a dedicated `work_package_evidence_invalidation` table with one append-only row per invalidation event, rather than nullable mutable `invalidated_at` columns on evidence.

### 5.3 Deterministic outcome evaluation

Proposed evaluation behavior:
1. Lock the WorkPackage and pin the exact current WP Revision.
2. Load the required criteria from that revision.
3. Revalidate every candidate evidence reference through its source adapter.
4. Select a deterministic qualifying evidence set for every required criterion; tie-break only by explicit source authority, exact revision, and stable evidence ID—not arrival order or model ranking.
5. Persist an immutable evaluation snapshot identifying the WP revision, criteria-set hash, evaluator contract version, selected evidence IDs/source revision IDs/content hashes and evaluation timestamp. Canonicalize the selected evidence set by criterion ID, then stable evidence ID; compute a deterministic snapshot hash over the canonical serialized payload. Arrival order and model ranking must not affect the hash.
6. Transition the WorkPackage to `outcome_achieved` only if all required criteria pass; the transition and evaluation snapshot commit atomically.

A later invalidation does not modify the snapshot. A later successful re-achievement after explicit Reopen creates a new evaluation snapshot.

**Physical modeling disposition (updated after §29 approval):** DEV-PLAN-006 V0.2 is the Owner-approved 14→18 table expansion. DEV-PLAN-004 V0.4 now defines the four additional invalidation/evaluation tables and the normalized immutable outcome snapshot, including criterion/evidence mappings and current-evaluation pointer semantics. This closes the earlier 14-table physical-model gap at the design level only; it does not approve executable DDL. The current detailed physical contract is DEV-PLAN-004 V0.4, subject to independent PostgreSQL review and live M0 preflight.

### 5.4 Evaluation operators

Do not reuse Requirement acceptance or Task acceptance verdict tables as WorkPackage outcome criteria. Each criterion must declare a typed verification contract. Candidate verification families include human-confirmed fact, automated test/result, artifact presence/hash, review verdict and quantitative threshold. Exact operator parameters and evidence reuse policy remain technical contract gates and must be validated against real evidence source adapters.

## 6. Milestone acceptance contract

### 6.1 Acceptance baseline is not an implementation baseline

The existing `design.design_approval` supports design revision approval, ADR acceptance and implementation baseline freeze. It is not the authority for a Milestone's business acceptance criteria. Do not reuse it.

The Milestone acceptance baseline is a separate immutable, revision-pinned definition of what constitutes acceptance for that Milestone. Criteria are immutable after approval. A changed acceptance scope requires a new baseline revision and explicit approval; prior acceptance history remains pinned to its prior baseline.

### 6.2 Baseline approval path

Use the existing generic proposal/approval records only as transport where their shape is compatible; they are not themselves the Milestone domain service.

- Represent the proposal with a typed Milestone baseline command payload that pins `tenant_id`, `project_id`, `milestone_id`, immutable `baseline_revision_id` and `baseline_content_hash`. The command must not accept a caller-selected approver principal.
- The decision adapter resolves the target Project from the approval record and verifies both (a) the authenticated principal is active and `core.principal.kind = 'human'`, and (b) that same principal has a `core.project_member` row for the exact target Project and tenant. The authenticated principal is the actor; never trust an `actor_id` from request JSON. A same-tenant non-member, inactive principal, AI principal or service principal is denied. No additional approver grant or role is checked.
- Execute a typed command that approves exactly the pinned baseline revision/hash. The trusted approval identity comes only from `ExecutionContext.source = RedlineApproval { approval_id }`.
- Approval decision, approved baseline state/current pointer, Milestone revision increment, proposal terminal state and audit must commit atomically in the same PostgreSQL transaction. A failed command rolls back all of them, leaving the approval pending for retry with the same approval ID.
- A baseline revision cannot be edited after proposal; changes create a new revision.
- Do not use `design.design_approval`, `review_approval`, Task acceptance or Requirement acceptance for this operation.

The current generic REST approval decision endpoint is not reusable unchanged: at the reviewed source HEAD it performs a tenant-scoped approval lookup but does not enforce membership in the target Project. Reuse the trusted approval ID/audit transport only after adding the membership boundary or through a dedicated Milestone decision adapter.

### 6.3 SignAcceptance extension

The existing `ProjectCommand::SignAcceptance` / `PgCommandExecutor::sign_acceptance` remains the only formal Milestone acceptance write path.

Required transaction order:
1. Require a human actor and trusted `RedlineApproval` source.
2. Extract trusted `approval_id`; reject any non-redline invocation.
3. Look up an existing acceptance by that approval ID **before** expected-revision validation. If found, return the exact original immutable acceptance.
4. Because approval and acceptance commit in one transaction, no acceptance record means the approval decision did not commit. Retry the same approval ID and exact command payload; do not allocate a new approval ID for a rolled-back transaction.
5. Lock the Milestone and validate expected revision/current approved acceptance baseline.
6. Revalidate every required criterion and freeze exact evidence/source revision/hash pins.
7. Insert immutable acceptance and criterion-scoped evidence; update Milestone status/revision; append audit; commit.
8. A reacceptance requires a new trusted approval ID and next acceptance number.

### 6.5 Protected approval execution, retry and idempotency

The generic approval implementation currently commits the approval-request pending→decided update before executing the stored command. If command execution then fails, the approval remains decided and the proposal is marked failed; the same approval ID cannot simply be retried. That behavior is not sufficient for Milestone baseline approval, acceptance or reopening.

Required protected-operation contract:
1. The trusted `approval_id` is the stable idempotency key and is bound to the exact command payload/hash and target aggregate.
2. A duplicate delivery first looks up the durable execution result by `approval_id`, before evaluating current expected revision. If already completed with the same payload, return the original result; if reused with a different payload, reject.
3. For Milestone baseline approval, SignAcceptance, reopen and reaccept, the approval decision and protected domain mutation MUST commit in one PostgreSQL transaction. Refactor the command executor to expose a transaction-borrowing handler (for example, `sign_acceptance_in_tx`) so the approval row, proposal state, immutable domain record, aggregate state/revision and audit share the same transaction. Do not use the current generic sequence that commits pending→approved before executing the command. A failed transaction leaves the approval pending and retryable; no separate recoverable execution state machine is needed for these same-database operations.
4. The transaction writes the immutable baseline approval / acceptance / reopen record, aggregate state and revision, audit record, and proposal/approval terminal status together where they share the database. External notifications, if any, follow an outbox committed in that same transaction.
5. A retry after a transient database failure may resume using the same approval ID. A stale expected revision is checked only after completed-result idempotency lookup; a genuinely new operation against a stale revision conflicts.
6. Rejection is terminal and idempotent. A failed command must retain enough diagnostic state to retry safely or require a newly submitted proposal; the policy must be explicit and must not silently consume the only approval ID.

Prefer one transaction-backed typed Milestone decision service over routing through the existing generic `decide_approval` implementation unchanged. No second human approval or additional role is introduced.

### 6.4 Milestone approval, acceptance and reopen — Owner-confirmed rule

**Owner-confirmed by DEV-DECISION-003 §27.** Any active human Project Member may approve a proposed immutable Milestone acceptance baseline, perform formal acceptance after evidence checks pass, or reopen an accepted Milestone. One human confirmation is sufficient. No special approver/reopener role, dedicated grant, second approver, quorum or routine permission request is required.

- Baseline approval: one active human Project Member may approve the exact immutable baseline revision/hash.
- Formal acceptance: one active human Project Member may confirm the current approved baseline when all required criterion/evidence checks pass.
- Reopen: one active human Project Member may reopen an accepted Milestone; a reason is mandatory and the audit must identify actor, time and prior acceptance.
- Reaccept: any active human Project Member may accept again after reopening when the approved baseline and evidence checks pass. Each acceptance gets a new immutable acceptance record, sequence number and trusted operation/approval identity.
- History: prior baseline approvals, acceptances, evidence snapshots and reopen events remain immutable and visible. Reopening never erases or retroactively invalidates a prior acceptance.
- AI boundary: Agents may prepare proposals and evidence summaries but cannot impersonate a human or perform these human confirmations.

The existing red-line command/approval transport may remain as the trusted audit/idempotency mechanism, but its eligible human set must be all active human Project Members. Each operation must resolve the target Project and enforce both active-human principal kind and membership using the authenticated human principal. Do not preserve a narrower approver-grant requirement merely because the current implementation uses one; the implementation contract must adapt it to the confirmed membership rule. The exact status-transition vocabulary and command decomposition are technical design work, not additional Owner permission decisions.

## 7. Broad project collaboration authorization — Owner decision resolved

**Status: CONFIRMED BY PROJECT OWNER — DEV-DECISION-003 §25.**

Idevance targets small teams with substantial shared product/project context. Ordinary collaboration must use a low-friction authorization model rather than enterprise-style role/grant administration.

For ordinary project collaboration, an active human Project Member may, without a separate role/grant assignment:
- read project-scoped business objects available to the project;
- create and edit ordinary Requirements, WorkPackages, Tasks, evidence records, comments/notes and their ordinary relationships;
- create or replace Requirement and WorkPackage Accountable Owners, and manage Contributor / Domain Reviewer assignments;
- create and revise ordinary drafts, propose changes and perform ordinary lifecycle operations that do not cross a protected approval boundary.

For Requirement and WorkPackage Accountable Owner assignments specifically:
- Any active human member of the same project may create or replace the current Accountable Owner.
- Project membership is sufficient authorization. No dedicated Owner-management grant, current-Owner veto, project-lead-only permission or additional approval workflow is required.
- A reason is optional. Audit/history records actor, timestamp, aggregate, previous Owner and new Owner.
- Replacement remains atomic and concurrency/revision guarded. The exactly-one-current-active-human Owner invariant is unchanged.
- AI/service principals cannot be assigned as human Owners.

Authorization defaults:
- Project membership is the default read/write boundary for ordinary project work. Do not introduce per-object ACLs, Owner-only edit rules, Contributor-only read rules, reviewer-specific grants or permission-request workflows unless a concrete security or protected business requirement demonstrates the need.
- A responsibility label (Owner, Contributor, Domain Reviewer, Task Assignee) describes accountability or participation; it does not narrow the ordinary project-member collaboration rights above.
- An AI Agent invoked for a project operation is authorized using the sponsoring active human member's `HumanActor.principal_id` before resolving the project's `dev_agent` / `ai_pm` execution principal. It receives no broader project scope than that member, cannot become a human Owner or perform a human-only protected approval, and requires no separate Agent grant matrix for ordinary operations. Audit attribution must preserve both the execution principal and the sponsoring human principal; do not treat `identity_id` as a substitute for the sponsor principal ID. Proposed logical audit fields: `actor_id` remains the execution principal; add nullable `sponsoring_human_principal_id` (FK to `core.principal`) for delegated Agent operations; `actor_identity_id` remains the credential identity reference. For direct human actions the sponsor field may equal the human actor or remain null according to one consistent convention; choose and document one before DDL freeze. Do not overload existing identity/device columns.
- Tenant isolation, project membership validity, active principal checks, auditability and source-domain visibility remain mandatory. Cross-project access is not implied by membership in another project.
- Protected operations are an explicit short list, not a general permission framework: formal Milestone baseline approval, Milestone acceptance and any separately designated irreversible/security-sensitive action remain human-confirmed. Where the existing approval pipeline requires a trusted approval record, keep that transport but do not add a second role/grant taxonomy solely to decide which ordinary member may initiate a request.

General principle: broad permissions for active project members are the default. Add extra grants or approval steps only for a concrete protected business boundary. No dedicated Owner-management permission string or per-object permission matrix should be introduced.

## 8. Task classification and TaskPlan integration

The existing `delivery.task.task_type` must remain unchanged: it is consumed by policy composition and run dispatch. It is not equivalent to delivery/admin classification.

Add a separate typed classification field with exactly:
- `delivery` — new delivery Task; exactly one Primary WorkPackage;
- `administrative` — explicitly non-delivery Task; no Primary WorkPackage and a non-empty administrative reason;
- `legacy_unclassified` — migration-only label for existing tasks whose classification cannot be grounded.

Rules:
- New Task producers must explicitly submit classification; `legacy_unclassified` is forbidden for new rows.
- Keep `task_type` orthogonal and preserve all current execution policy behavior.
- TaskPlan `PlanTaskDraft` gains classification, `primary_work_package_id` for delivery, and administrative reason for administrative.
- All three fields are included in the approved TaskPlan revision content/hash.
- Materialization validates WorkPackage tenant/project/lifecycle and atomically inserts Task + Primary WP assignment.
- Existing Task writers must converge on one shared transactional TaskCreationService: REST/Discovery `pm_write::create_task`; Planner single `PgCommandExecutor::create_task`; cold-start batch/Repository Import `PgCommandExecutor::create_tasks`; TaskPlan `materialize_plan`.
- Backfill is evidence-only; no inference from `task_type`, title, Requirement, Milestone, repo or TaskPlan proximity.

## 9. GitDocumentPort contract

Reuse the existing project-level Knowledge write coordinator, not a second lock or Git ledger.

Required port operations:
- `create_draft_document(project, doc_type, doc_key, markdown, operation_id)`;
- `append_draft_revision(document_id, expected_base_revision_id, markdown, change_reason, operation_id)`;
- `read_exact_revision(document_id, document_revision_id)`;
- `reconcile_operation(project_id, operation_id)`.

Contract:
- Same project-scoped advisory lock and operation ledger as current Knowledge writes.
- New WorkPackage document initial revision is `draft`, never auto-published.
- WorkPackage updates require a non-null exact base revision; no last-writer-wins omission.
- Git commit SHA, content hash, canonical path, document ID and document revision ID are returned as one typed result.
- PostgreSQL finalization writes the exact document/revision pin plus WorkPackage aggregate/revision/Owner/audit in one DB transaction.
- Git success + DB failure is reconciled with the same operation ID; never create a duplicate document or publish as a workaround.
- Refactor the existing `knowledge::create_document` hardcoded initial `published` behavior into a shared status-aware adapter while preserving existing Knowledge call semantics.
- Extend the existing write-operation ledger with typed command identities/payload hashes as required; retries with a different payload hash are rejected.
- Do not add a second project lock. The current coordinator uses a session-level advisory lock held by a dedicated detached connection; implementation must preserve its connection-lifecycle discipline.

## 10. Authorization, audit, idempotency and Outbox

- For ordinary project-scoped operations, an active human Project Member has broad read/write access. Authorization is a membership check plus tenant/project isolation, not a per-object role/grant matrix. The authenticated human principal must be verified as active and `kind='human'`, then checked against the exact target Project membership in the application-service boundary; do not infer it from tenant membership, a responsibility assignment or the Agent execution principal.
- Owner, Contributor, Domain Reviewer and Task Assignee are responsibility/participation metadata; none of these labels removes ordinary project-member rights or creates additional rights by itself.
- AI Agents execute ordinary operations after membership authorization using the sponsoring `HumanActor.principal_id`, then resolve the project execution principal. The system records both the Agent execution principal and sponsoring human principal using separate, correctly typed audit identities (`actor_id` and `sponsoring_human_principal_id`); `actor_identity_id` remains the credential identity and is not a substitute. An Agent cannot exceed the sponsor's project scope, be assigned as a human Owner, or satisfy a human-only approval.
- Keep extra authorization/approval gates only for the explicitly protected operations listed in §7. Do not add dedicated grants for ordinary CRUD, Owner replacement, Contributor/Reviewer management, evidence recording or routine lifecycle changes.
- Evidence source expansion still honors source-domain visibility and authority; project membership does not bypass another domain's access boundary.
- Successful mutation + audit commit atomically. Stable operation IDs are bound to payload hashes; mismatched retries reject.
- Protected Milestone baseline approval, SignAcceptance and Milestone Reopen use trusted approval IDs from execution context, not caller-supplied IDs. Any active human Project Member is eligible; the operation must enforce that exact membership check and must not require an approver grant.
- Do not invent WorkPackage Outbox event names or enable event gates until real producer and consumer implementations and wire payload schemas both exist. Outbox event design remains a separate integration gate; no event is required merely to make synchronous service transactions correct.

## 11. Remaining gates before executable DDL freeze

| Gate | Status after V0.5 | Required closure |
|---|---|---|
| Outcome reopen semantics | **Closed by Owner** | DEV-DECISION-003 §24 |
| Evidence invalidation semantics | **Business and logical model closed; physical blueprint proposed** | DEV-PLAN-006 V0.2 + DEV-PLAN-004 V0.4; independent DDL review and source-adapter conformance remain |
| Deterministic outcome snapshot | **Physical design specified; not DDL-frozen** | DEV-PLAN-004 V0.4 §§3.15–3.18 and §6; independent PostgreSQL review, exact trigger SQL and hash conformance remain |
| Verification operators | **Physical projection specified; adapter contracts open** | DEV-PLAN-004 V0.4 §3.3 / §13.7; define and test each enabled source adapter and operator contract |
| Milestone baseline approval / acceptance / reopen / reaccept | **Business authorization closed by Owner; service recovery contract proposed** | Any active human Project Member; one human confirmation; reopen reason mandatory; immutable history; exact-project membership check and approval-ID retry semantics (§6.4–6.5 / DEV-DECISION-003 §27) |
| Ordinary project authorization | **Closed by Owner; service mapping clarified** | Broad read/write for active human project members; exact-project membership check; sponsor HumanActor authorization and explicit dual audit attribution; no per-object ACL/grant matrix (§7 / DEV-DECISION-003 §26) |
| Owner replacement permission | **Closed by Owner** | Any active human project member may replace Owner; no dedicated grant or approval; audit + atomic invariant (§7 / DEV-DECISION-003 §25) |
| GitDocumentPort | **Proposed technical resolution** | Exact API/ledger extension and failure rehearsal |
| Task classification | **Semantics resolved technically** | New orthogonal field; audit all producers and policy behavior |
| REST/MCP/UI | **Deferred** | Design after service contract approval; shared service only |
| Outbox | **Deferred** | Only if required; event contract and consumers must be real |
| Live DB catalog | **Open operational gate** | Target DB catalog, RLS, triggers, SQLx ledger and data shape |
| Lock/failure rehearsal | **Open validation gate** | Principal-first lock, graph lock, Git/DB saga, producer concurrency |

Any change to confirmed domain semantics returns to the Owner. Technical details may be resolved by implementation owner and independent review without weakening approved invariants.

## 12. Required adversarial tests

| Area | Required scenarios |
|---|---|
| Owner | Exactly one active human from creation; concurrent replacement; unauthorized replacement; principal disable/type-change race; no overlapping intervals |
| Git | Draft not published; exact base required; stale base conflict; Git success/DB failure reconciliation; idempotent replay; payload mismatch rejection |
| Revision | Immutable WP/document pins; stale WP revision; criteria manifest hash tied to revision |
| Evidence | Cross-tenant/project denied; wrong revision/criterion denied; draft/speculative source denied; hash drift; source revocation; duplicate invalidation; invalidation does not rewrite prior evaluation |
| Outcome | Missing criterion blocks; deterministic evidence selection; evaluation snapshot immutable; Reopen reason/audit; Reopen does not delete prior outcome; re-achievement creates new evaluation |
| DAG | Self-edge/cycle rejected; multi-parent accepted; concurrent opposite-edge race serialized |
| Task | All writers enforce classification; delivery exactly one Primary WP; admin zero WP + reason; legacy forbidden on new Task |
| TaskPlan | Approved hash includes classification/WP/reason; changed/missing/inactive WP rejected; partial materialization idempotent |
| Milestone | Baseline draft cannot accept; approval hash pin; wrong baseline/evidence rejected; member-only decision; same-approval retry/replay before stale guard; failure does not consume approval; AI/service denied; reopen retains history; reaccept increments acceptance number |
| Security | Tenant/project isolation; active human Project Member succeeds without a role grant; same-tenant non-member denied; AI/service cannot perform protected confirmation; source-domain read expansion remains constrained |
| Audit | Every successful mutation audited in same transaction; failures roll back business state; Agent execution principal and sponsoring human principal both queryably attributed |
| Projection | WorkObject derived from authoritative aggregate; no duplicate progress for multi-parent graph |

## 13. Rollout dependencies

1. Milestone authorization semantics are resolved by DEV-DECISION-003 §27. Broad ordinary project authorization and Owner replacement are resolved by §§25–26.
2. Owner approves this Application Service Contract as a design baseline.
3. Independently review the approved service contract against current exact-head source and domain decisions.
4. Finalize GitDocumentPort and TaskCreationService contracts.
5. Reconcile outcome evaluation/invalidation physical representation with DEV-PLAN-002 and DEV-PLAN-004.
6. Finalize DEV-PLAN-004 physical blueprint and exact composite FK/trigger design.
7. Independently review executable SQL and inspect live target DB catalog.
8. Only after separate explicit Owner implementation authorization, create and activate implementation Task.
9. Additive schema/read projections → service rollout → all Task producers → evidence-based backfill → deferred enforcement → staging rehearsal.
10. Production migration/deployment remains separately authorized.

## 14. Authority and implementation boundary

- DEV-PLAN-002 V1.1 remains the Owner-approved logical persistence baseline.
- DEV-PLAN-003 V0.2 is historical 14-table context; DEV-PLAN-003 V0.3 is the current proposed 18-table technical integration package. DEV-PLAN-004 V0.4 is the current proposed 18-table physical blueprint.
- This DEV-PLAN-005 V0.5 is **Owner-approved as an application-service design baseline** under DEV-DECISION-003 §28. It does not approve executable DDL, source implementation, migration or deployment. DEV-PLAN-004 V0.4 and DEV-PLAN-003 V0.3 remain proposals and require independent PostgreSQL review.
- The Owner-approved outcome reopening decision is recorded in DEV-DECISION-003 §24. Broad project-member collaboration and Owner replacement authorization are recorded in §§25–26. Milestone baseline approval, acceptance and reopening authorization are recorded in §27.
- No source code, SQL, database schema, migration, REST/MCP/UI/Outbox runtime, production database or deployment was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
- Approval of this contract will still not itself authorize implementation; implementation requires a separately scoped and explicitly activated Task.
## Owner domain-alignment addendum — Requirement Revision and Baseline terminology (2026-12-14)

Apply [DEV-DECISION-003 §32](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#32-owner-decision--requirement-as-the-persistent-need-no-standalone-baseline-or-intent-aggregate-2026-12-14) to this service contract.

- Requirement creation/revision/confirmation remains the persistence path for a durable business/product need. No separate Intent or generic Baseline aggregate is introduced.
- A confirmed Requirement Revision may exist without any WorkPackage or scheduled Task. Delivery planning separately creates/associates WorkPackage(s), and Milestones remain optional.
- WorkPackageRequirementService must pin the exact confirmed Requirement Revision. A later revision must not silently mutate an existing pin; explicit impact analysis and re-baseline are required.
- The service contract's Milestone acceptance-baseline proposal/approval operations remain valid: they version and approve a Milestone-owned acceptance definition. They are not operations on a generic Baseline entity. WorkPackage Revision similarly remains WorkPackage-owned.
- Existing Milestone confirmation, reopening, evidence and human-authorization contracts are unchanged by this addendum.

This is a semantic clarification only. DEV-PLAN-005 remains an application-service design baseline, not source implementation or implementation authorization.
