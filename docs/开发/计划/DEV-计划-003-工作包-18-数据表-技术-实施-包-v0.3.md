# DEV-PLAN-003 — WorkPackage 18-Table Technical Implementation Package V0.3

- Status: **PROPOSED CONSOLIDATED TECHNICAL PACKAGE — NOT EXECUTABLE DDL — NOT DDL FREEZE — NOT IMPLEMENTATION AUTHORIZATION**
- Version: 0.3
- Date: 2026-12-08
- Supersedes: [DEV-PLAN-003 V0.2](DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md) as the current technical integration package; V0.2 is retained as historical 14-table proposal.
- Logical authority: [DEV-PLAN-002 V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md), additively extended by Owner-approved [DEV-PLAN-006 V0.2](DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md) under DEV-DECISION-003 §29.
- Physical contract: [DEV-PLAN-004 V0.4](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.4.md) — proposed full 18-table physical blueprint; not executable DDL.
- Application-service contract: [DEV-PLAN-005 V0.5](DEV-PLAN-005-workpackage-application-service-contract-v0.5.md) — Owner-approved design baseline under DEV-DECISION-003 §28.
- Source baseline inspected: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d).
- Related reviews: DEV-REVIEW-005 through DEV-REVIEW-013; DEV-REVIEW-011, DEV-REVIEW-012 and DEV-REVIEW-013 are author-side and explicitly not independent.
- Scope: consolidate the 18-table WorkPackage implementation dependencies, write-path integration, migration order, verification and pre-DDL freeze gates.

> This document is a technical integration package. It is not a migration file, executable SQL, a live-database report, a DDL freeze, or permission to change AI-PM source, database, API, MCP, UI, Outbox, production data or deployment.

## 1. Authority and model inventory

### 1.1 Authority order

1. DEV-DECISION-003 §§17 and 23–29 — Owner-confirmed business semantics and approvals.
2. DEV-PLAN-002 V1.1 — original 14-table logical baseline.
3. DEV-PLAN-006 V0.2 — Owner-approved additive extension from 14 to 18 tables.
4. DEV-PLAN-005 V0.5 — Owner-approved Application Service design contract.
5. DEV-PLAN-004 V0.4 — proposed physical table/constraint blueprint, subject to independent review and executable-DDL gates.
6. Current AI-PM source — implementation evidence only; it does not weaken approved target semantics.

A newer technical proposal does not override an Owner decision. If a proposed physical detail changes confirmed semantics, stop and request an Owner decision rather than silently choosing.

### 1.2 Complete 18-table inventory

The current WorkPackage persistence model contains exactly these 18 logical/physical tables:

| # | Table | Responsibility |
|---:|---|---|
| 1 | `delivery.work_package` | Aggregate identity, lifecycle and current revision/evaluation pointers |
| 2 | `delivery.work_package_revision` | Immutable Git-pinned WorkPackage revision |
| 3 | `delivery.work_package_outcome_criterion` | Revision-scoped outcome criteria and verification contract |
| 4 | `delivery.work_package_evidence` | Immutable criterion-scoped source evidence reference |
| 5 | `delivery.work_package_requirement` | Pinned Requirement realization relation |
| 6 | `delivery.work_package_decomposition` | Project-local multi-parent DAG edges |
| 7 | `delivery.work_package_milestone` | WorkPackage contribution to Milestone |
| 8 | `delivery.work_package_task` | Exactly-one Primary WorkPackage for delivery Tasks |
| 9 | `delivery.requirement_responsibility` | Requirement Owner/Contributor/Reviewer history |
| 10 | `delivery.work_package_responsibility` | WorkPackage Owner/Contributor/Reviewer history |
| 11 | `delivery.milestone_acceptance_revision` | Immutable/versioned Milestone acceptance baseline |
| 12 | `delivery.milestone_acceptance_criterion` | Baseline-scoped acceptance criteria |
| 13 | `delivery.milestone_acceptance` | Immutable formal human acceptance record |
| 14 | `delivery.milestone_acceptance_evidence` | Immutable criterion-scoped Milestone evidence snapshot |
| 15 | `delivery.work_package_evidence_invalidation` | Append-only invalidation of one exact evidence row |
| 16 | `delivery.work_package_outcome_evaluation` | Immutable evaluation header/snapshot |
| 17 | `delivery.work_package_outcome_evaluation_criterion` | Immutable per-criterion evaluation result |
| 18 | `delivery.work_package_outcome_evaluation_evidence` | Immutable mapping from criterion result to exact evidence |

Tables 15–18 are the four Owner-approved additions in DEV-PLAN-006 V0.2. They are not generic workflow tables. Do not reduce the inventory to 14 or implement V0.2's historical 14-table inventory.

### 1.3 Non-negotiable domain invariants

- Markdown + Git is WorkPackage and Requirement content authority; PostgreSQL stores identity, lifecycle, references, responsibility, evidence, immutable evaluation/acceptance snapshots and audit.
- Requirement and WorkPackage have exactly one current active human Accountable Owner from creation. Owner handover is one transaction; any active human Project Member may perform it.
- Responsibility labels are not authorization roles. Ordinary active human Project Members have broad project collaboration rights; no per-object ACL or routine grant workflow is introduced.
- AI Agent operations use a sponsoring active human Project Member's project-scoped authorization context, are audited as Agent plus sponsor, and cannot become a human Owner or perform protected human approval.
- WorkPackage decomposition is a project-local DAG; multiple parents are allowed; self-edge and cycles are rejected.
- WorkPackage-to-Milestone means `contributes_to`; it never accepts a Milestone.
- Every newly created delivery Task has exactly one Primary WorkPackage; an administrative Task has none and requires a reason. Historical unclassified Tasks are not inferred or silently backfilled.
- WorkPackage `outcome_achieved` requires a persisted immutable passed evaluation for the exact current revision. Reopen is explicit and audited; prior evaluations/evidence are retained. **Owner-confirmed rule (DEV-DECISION-003 §30):** every immutable WorkPackage Revision must contain at least one required Outcome Criterion. Empty required sets are invalid and cannot be evaluated or pass vacuously. Git/Markdown validation and deferred database final-state/evaluation guards must enforce this, including concurrent/direct-SQL paths. Optional criteria remain supported.
- Milestone formal acceptance remains the protected `ProjectCommand::SignAcceptance` path, human-only and immutable. Task review, WorkPackage Outcome and Milestone Acceptance remain separate.
- Same-tenant and same-project references require composite FK enforcement. No destructive cascade is introduced.

## 2. Physical contract and FK foundation

### 2.1 Authoritative table definitions

DEV-PLAN-004 V0.4 §§2–3 is the single table-by-table physical contract for all 18 tables. It defines columns, PostgreSQL types, nullability, PK/unique anchors, composite FK tuples, checks, indexes and append-only requirements. Do not copy older 14-table fragments from V0.2 or infer missing columns from an overlay.

DEV-PLAN-004 V0.4 §§4–6 defines canonical serialization, cross-domain FK anchors, deferred constraints, trigger obligations and lock contracts. Its §3.2/§3.19/§6.6 now specifies one-way Revision criterion sealing, BEFORE-trigger root→revision serialization, immutable Criterion rows, deferred final-state validation and independent evaluation-time rechecks for DEV-DECISION-003 §30. Important lock details: the trusted seal function must lock root→Revision before issuing UPDATE; its BEFORE UPDATE guard must not acquire the root lock because PostgreSQL has already locked the target Revision row before firing that trigger. The BEFORE lock/check trigger functions must be VOLATILE and issue root-lock and post-wait seal-read as separate SPI commands under READ COMMITTED, so the post-wait read receives a fresh snapshot. DEV-PLAN-004 V0.4 §6.6.H–I defines the MVCC requirement and two-session integration-test protocol, separating ordinary app-role privilege-denial tests from a temporary non-owner INSERT-only trigger-probe role used to exercise defensive triggers. V0.4 §3.19 additionally defines a global cross-table lock order (coordination → principal → authorization-scope → sorted aggregate roots → revisions/baselines → evidence → child/audit), closes the principal↔aggregate deadlock inversion, makes temporal relation endpoints immutable with one-way closure, and serializes Milestone baseline criterion insertion against approval. The trigger functions performing row locks require reviewed SECURITY DEFINER least-privilege ownership because application/probe roles do not hold UPDATE privileges. V0.4 §3.19 now makes the lock hierarchy global across the 18-table graph (coordination → principal → authorization scope → sorted aggregate roots → revisions/baselines → evidence → children/audit), including explicit Team membership/Agent assignment synchronization as a pending Team-collaboration integration. It also fixes relation history to immutable endpoints plus one-way valid_to closure with non-overlapping intervals, and V0.4 §6.7 defines Milestone baseline/criterion sealing and deferred acceptance evidence validation. V0.4 §6.6 additionally requires contiguous WorkPackage revision numbers, every inserted revision to become current in the same transaction, and the root pointer to remain on the highest revision. A Milestone baseline with zero required criteria remains an Owner semantic question; do not copy WorkPackage §30 onto Milestones without a decision. Treat these as the current proposed physical contract. Any executable migration must be generated from a single reconciled version of those contracts and pass an independent PostgreSQL review.

### 2.2 Existing relation anchors to preflight

The blueprint identifies the following required target tuples (exact live names and existing equivalent constraints must be verified before DDL):

| Existing relation | Required referenced unique tuple |
|---|---|
| `core.project` | `(tenant_id,id)` — existing anchor reported in source |
| `ai.project_document` | `(tenant_id,project_id,id)`; `(tenant_id,project_id,id,doc_key)` |
| `ai.document_revision` | `(tenant_id,project_id,document_id,id)` |
| `delivery.requirement` | `(tenant_id,project_id,id)` |
| `delivery.requirement_revision` | `(tenant_id,project_id,requirement_id,id)` |
| `delivery.task` | `(tenant_id,project_id,id)` |
| `delivery.milestone` | `(tenant_id,project_id,id)` |
| `ai.change_proposal` | `(tenant_id,project_id,id)` |
| `governance.approval_request` | `(tenant_id,project_id,id)`, plus same-project proposal relation |

Do not assume a composite unique key exists because component unique keys exist. Inspect exact catalog definitions and duplicate data. Design/ADR composite anchors are excluded because the approved WorkPackage graph has no direct typed Design/ADR FK.

### 2.3 Typed external evidence identity

WorkPackage evidence and Milestone acceptance evidence use typed opaque source identities:
`(evidence_domain,evidence_type,source_object_key,source_revision_key)`.
Keys are adapter-owned canonical text; they are not coerced to UUID. A locator/URL is navigation only. No generic polymorphic FK is introduced. The source adapter proves identity, source visibility, tenant/project scope, revision, hash and authority. Temporary source unavailability is not equivalent to ineligible or missing evidence.

### 2.4 Evaluation and invalidation consistency

- Evidence rows are immutable; invalidation is a separate append-only event.
- Evaluation is two-phase: remote adapter preflight outside PostgreSQL transaction; local transaction locks the WorkPackage root, then evidence rows in stable ascending UUID order.
- Invalidation writers use the same root-first lock order. The invalidation query is made after evidence locks under READ COMMITTED.
- A passed evaluation is immutable and pins exact revision, criterion results, evidence mappings, validation receipt snapshots and canonical hashes.
- The current evaluation pointer must identify a passed evaluation for the exact current revision. Reopen clears the pointer and timestamp but preserves history.
- No remote call, cross-service request or adapter refresh occurs while a PostgreSQL transaction or relevant row lock is held.

## 3. Application-service and source integration

### 3.1 Shared service boundaries

Use the services and transaction contracts in DEV-PLAN-005 V0.5. REST, MCP, Planner, Discovery, Repository Import and background workers are adapters/producers; they must converge on shared Application Services. No table-oriented CRUD path or MCP-only writer is allowed.

### 3.2 Task producer inventory

The implementation must cover every observed Task producer, not only the primary REST route:

1. REST/Discovery shared writer: `pm_write::create_task`.
2. Planner single command writer: `PgCommandExecutor`.
3. Planner batch command writer: `PgCommandExecutor` batch path.
4. TaskPlan materialization direct SQL path: must be brought behind the shared creation contract or preserve equivalent atomic enforcement.
5. Repository Import approved apply: converges on the batch writer.
6. Future MCP Task creation: calls the same service, never a separate writer.

For every new delivery Task, Task + classification + exactly-one Primary WorkPackage assignment commit atomically. TaskPlan's approved payload hash includes the Primary WorkPackage identity. Do not use `task_type` as the delivery/administrative classification; it is already used by dispatch policy.

### 3.3 Git document integration

Use the existing `ai.project_document` / `ai.document_revision` ledger and shared Git document coordination. WorkPackage needs a `doc_type` compatibility addition and a draft/candidate lifecycle; the current Knowledge create path that publishes immediately cannot be called unchanged. Git and PostgreSQL are not one atomic transaction: use operation identity, expected base revision, durable intent/reconciliation, retry and exact content-hash verification.

### 3.4 Milestone acceptance integration

Extend the existing `ProjectCommand::SignAcceptance` / `PgCommandExecutor::sign_acceptance` path. Do not create a bypass endpoint or reuse Task delivery-review verdict tables. Authenticate the active human Project Member from trusted execution context; do not trust a caller-supplied actor ID. Approval state, command execution, immutable acceptance record, evidence snapshot, aggregate update and audit must commit in the same PostgreSQL transaction. Same approval identity replay returns the original result before stale-revision validation.

### 3.5 Authorization and audit

Keep ordinary authorization low-friction: active human Project Member is the normal project-operation boundary. Preserve tenant/project isolation, membership validity, source-domain visibility and audit. Do not add per-object ACLs, owner-only editing, reviewer-only grants, approval-grant bureaucracy or separate routine Owner-management permission. Agent authorization must resolve through the sponsor before resolving the Agent executor and cannot exceed sponsor project scope.

## 4. Trigger, lock and write-path obligations

The following are database invariants, not merely application pre-checks:

| Invariant | Required enforcement shape |
|---|---|
| Exactly-one Owner | Partial unique index for at-most-one + deferred final-state guard for at-least-one |
| Active human Owner | Principal-first row lock; principal deactivation/kind-change writers serialized against assignment |
| Task classification | Deferred final-state checks on both Task and assignment writes; new legacy-unclassified inserts rejected |
| DAG acyclicity | One project-scoped transaction advisory lock shared by all edge writers before recursive reachability |
| Outcome achieved | Deferred exact-current-revision evaluation pointer/result/evidence guard; current revision must be sealed and have ≥1 required criterion |
| Evidence invalidation | Append-only row, root-first then evidence-row lock order shared with evaluation |
| Milestone acceptance | Trusted human and exact Project membership check, one transaction with protected approval and immutable acceptance |
| Immutability | DB trigger/privilege and service boundary; application-only conventions are insufficient |

All writer paths must be enumerated from source and database catalog: REST, MCP, Planner, Discovery, Repository Import, TaskPlan, AI/Agent services, background workers, direct SQL, triggers and maintenance paths. No unreviewed writer may bypass the same locking and invariant protocol.

Exact runtime database roles, grants, ownership and trigger event coverage are not yet verified. Do not invent role names or assume a privileged function boundary exists.

## 5. Migration and rollout package

Migration numbers are not reserved. Select them only after M0 exact-head and live-catalog preflight.

| Stage | Required work | Gate |
|---|---|---|
| M0 — Preflight | Freeze current source HEAD; inspect live catalog, migration ledger/checksums, duplicates/orphans, triggers, RLS, grants, Task writers, principal lifecycle writers, Git document state, backup/restore and lock budget | No writes; independent review inputs complete |
| M1A — Key foundation | Add/validate exact existing-table unique anchors and approval project-scope FK | Duplicate scans and FK target tuples proven |
| M1B — Domain tables | Create all 18 tables and indexes; add document type and nullable Task compatibility fields | No producer enforcement yet |
| M1C — Trigger primitives | Add immutable-row guards and deferred Owner/DAG/Task/evaluation/acceptance checks in compatibility mode | No new hard enforcement before producers are ready |
| M2 — Services | Implement shared Responsibility, WorkPackage, DAG, Evidence/Evaluation, Git document and Milestone Acceptance services | Feature flags; transaction tests pass |
| M3 — Producers | Upgrade all Task producers and TaskPlan payload hash; verify MCP convergence | Observe-only reports show no missing assignment writes |
| M4 — Backfill | Evidence-backed Owner/Task mapping and historical reconciliation; unknown remains explicitly unknown/legacy | No inference from creator, Project Owner, assignee, title or proximity |
| M5 — Enforcement | Enable Owner, Task, DAG, outcome and acceptance guards | All producers and source adapters conform |
| M6 — Stabilization | Observe, reconcile, backup/restore and forward-repair rehearsal; remove compatibility paths only by separate review | No destructive cleanup |

### 5.1 SQLx and migration runner

- Current source inspection reports SQLx 0.8.6 and embedded migrations invoked by PM API startup; exact current lockfile/binary and deployment behavior must be reverified at M0.
- Transactional DDL is preferred where supported.
- `CREATE INDEX CONCURRENTLY` requires a byte-zero SQLx `-- no-transaction` marker and a dedicated migration file; rehearse failure and invalid-index cleanup.
- Use `NOT VALID` + `VALIDATE CONSTRAINT` only after exact constraint and lock behavior review.
- Production migration must have an explicit operator-controlled stage; ordinary rolling application startup must not unexpectedly run long migrations.
- After data writes, recovery is forward repair or compensating records; no destructive down migration is assumed.

## 6. Required verification

### 6.1 Schema and transaction tests

- Cross-tenant and cross-project FKs rejected for every relation.
- Current pointers cannot reference another aggregate/revision/evaluation.
- Ownerless root, duplicate Owner, inactive/non-human Owner, deactivation race and temporal overlap fail; atomic handover preserves history.
- Self-edge, short/long cycle and concurrent opposite DAG edges fail; multi-parent succeeds.
- Delivery Task without assignment, multiple assignment, administrative Task with assignment, missing administrative reason and newly inserted legacy classification fail.
- Each Task producer creates Task + classification + assignment atomically and idempotently.
- Evidence from wrong revision/criterion, wrong source authority, stale receipt, hash mismatch and invalidated evidence cannot pass evaluation.
- Evaluation snapshot is deterministic; same operation replay returns same result; changed payload under same operation rejects.
- Reopen clears only current pointer/status fields and preserves prior evaluation/evidence/invalidation records.
- Milestone baseline/criterion/evidence tuple integrity, human membership, AI/service denial, same-approval replay, rollback atomicity and reacceptance history are verified.
- WorkObject SQL CHECK and Rust registry remain in parity; no WorkPackage registry writer before both support it.
- Migration concurrency, FK validation, SQLx startup isolation, failed concurrent-index retry, backup/restore and forward-repair are rehearsed.

### 6.2 Source-adapter conformance

For every enabled `(evidence_domain,evidence_type)`, specify and test canonical object/revision keys, source visibility, authority states, content-hash rules, receipt maximum age/expiry, stable reason codes and the distinction among requester access denied, definitive ineligible and temporary unavailable. At minimum assess Repository/Git, Task delivery/review, Artifact Service, KB and human confirmation adapters. Presence of a source table/API is not proof an adapter exists.

### 6.3 Canonical hash conformance

Provide language-neutral fixtures for criterion manifest, validation receipt, evidence set, operation payload and full evaluation snapshot. Rust and every service/worker implementation must produce byte-identical canonical bytes and SHA-256 digests using the versioned canonicalization/domain-separation contract in DEV-PLAN-004 §4.

## 7. Exact-head and live-state gates

The inspected AI-PM baseline is `1e85c77d75cf145838f1068f3c1850fe07261f3d`. It is the source baseline for this package, not proof that it remains current at implementation time. Re-fetch the default branch before any future implementation task.

The following remain unknown until M0:
- live PostgreSQL catalog, deployed constraints/triggers/RLS/grants and runtime roles;
- live `_sqlx_migrations` applied versions/checksums and drift;
- duplicate/orphan data and row counts for every proposed composite anchor;
- production table sizes, lock budget, timeouts and deployment window;
- complete database writer inventory, including operational/admin scripts;
- staging migration rehearsal, failure/retry, backup/restore and forward repair;
- source-adapter contracts and conformance fixtures;
- independent PostgreSQL review of the exact DDL and transaction/trigger design.

Repository migrations and source code cannot substitute for these live-state facts.

## 8. Reconciliation and supersession

- DEV-PLAN-003 V0.2 is a historical 14-table proposed technical package. Its 14-table inventory and older evidence/outcome transition are superseded by DEV-PLAN-006 V0.2 and DEV-PLAN-004 V0.4.
- This V0.3 is the current 18-table technical integration package. It does not claim that the detailed DDL has been independently accepted.
- DEV-PLAN-004 V0.4 is the single current physical table contract. If this package and V0.4 conflict, stop and reconcile both documents before executable DDL freeze; do not choose silently.
- DEV-PLAN-005 V0.5 is the approved application-service design dependency. The older V0.2 references and physical-gate statements in its historical review lineage must not be treated as current physical authority.
- DEV-PLAN-006 V0.2 remains the approved semantic/physical-model expansion authority for the four additional tables.

## 9. Readiness and authorization boundary

**Current disposition: PROPOSED CONSOLIDATED 18-TABLE TECHNICAL PACKAGE — NOT EXECUTABLE DDL — NOT DDL FREEZE.**

Before executable DDL freeze:
1. Apply the Owner-confirmed Milestone criterion rule in DEV-DECISION-003 §31: every formal Acceptance Revision must contain at least one required criterion. The baseline approval and deferred acceptance guards, Markdown/Git validation and adversarial tests must enforce it; this is separate from WorkPackage §30.
2. Complete an independent PostgreSQL review of DEV-PLAN-004 V0.4 and this package.
3. Resolve every P1 finding and material P2 finding with exact contract changes.
4. Produce one normalized, exact DDL specification (or migration candidate) with deterministic constraint/index/trigger names and complete trigger SQL.
5. Complete source-adapter and canonical-hash conformance specifications.
6. Complete M0 live-catalog/migration-ledger preflight and staging migration rehearsal.
7. Convert the proposed §30 and Milestone baseline trigger contracts into exact PostgreSQL DDL/function bodies and execute adversarial concurrency/direct-SQL/deadlock tests (including the §6.6.H–I VOLATILE/SPI-snapshot and two-session lock protocol); the current blueprint is not runnable SQL and does not close this gate.
8. Obtain the required explicit Owner approval for executable DDL freeze and separately for implementation.

This document does not authorize migration number allocation, implementation Task creation/activation, source changes, SQL/migration execution, database writes, API/MCP/UI/Outbox changes, merge, release or deployment.
## Owner domain-alignment addendum — Requirement Revision and Baseline terminology (2026-12-14)

This technical package consumes [DEV-DECISION-003 §32](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#32-owner-decision--requirement-as-the-persistent-need-no-standalone-baseline-or-intent-aggregate-2026-12-14) and [DEV-PLAN-002 V1.1 §14](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md#14-owner-domain-clarification--requirement-revision-is-the-need-version-no-baseline-aggregate-2026-12-14).

- There is no generic Requirement/Project Baseline aggregate or table. Every WorkPackage realization of a Requirement must pin the exact confirmed Requirement Revision; the relation must not be silently retargeted when a later revision is confirmed.
- Requirement persistence is independent of delivery scheduling. A Requirement may have no WorkPackage or Task. WorkPackage and Task creation remain explicit delivery-planning outcomes; Milestone creation remains optional.
- Preserve WorkPackage Revision and Milestone Acceptance Revision as versioned content owned by those aggregates. In this package, *Milestone acceptance baseline* means the immutable, revision-pinned acceptance definition for that Milestone, not a generic Baseline object.
- Any Requirement revision change invokes explicit bounded impact analysis; it does not cascade into WorkPackage pins, Task snapshots, Milestone state or evidence.
- These semantic clarifications do not alter this package's proposed technical status or authorize executable DDL, source changes, migration, Task activation or deployment.
