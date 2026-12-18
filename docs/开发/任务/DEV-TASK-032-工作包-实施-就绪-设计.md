# DEV-TASK-032 — WorkPackage Implementation Readiness Design

- Status: **Proposed**
- Type: ANALYSIS + DESIGN + VALIDATION + REVIEW
- Goal: DEV-GOAL-001
- Priority: P0 after DEV-TASK-031
- Repository: Idevance/dev-ai-om; Idevance/ai-pm is read-only source audit
- Dependencies: DEV-TASK-031 accepted; DEV-TASK-027 closed; current Team ownership/security baseline accepted
- Authorization: **Not Authorized** — proposed design/validation Task; no implementation, DDL, migration, PR, merge or deployment
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-031 and DEV-TASK-027 closure

## Objective

Consolidate the approved WorkPackage design series into one implementation-ready package aligned with the finalized Domain Object model and current AI-PM source. Resolve physical, transactional, service, adapter and verification gaps before creating implementation Tasks.

## Scope

1. Reconcile latest DEV-PLAN-002, 003, 004, 005 and 006; explicitly mark superseded versions.
2. Reconcile the 18-table model with current source migrations and current master; do not rely on stale migration numbers or branch assumptions. Use the [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) for cognition-domain ownership and existing lifecycle boundaries, then refresh the source baseline at activation.
3. Complete exact table/column/type/index/FK/CHECK/trigger/grant specifications and executable DDL review.
4. Define aggregate commands, transaction boundaries, lock ordering, concurrency/CAS, idempotency, immutable revision and append-only evidence/invalidation behavior.
5. Define WorkPackage-to-Task assignment, Task-to-Milestone contribution, Requirement realization and typed WorkPackage DAG semantics.
6. Define Outbox producer/consumer contract, payload versioning, enablement, replay, unknown-version and failure handling using DEV-TASK-027 evidence.
7. Define REST/MCP/internal producer rollout order and staged enforcement for new Tasks vs historical/admin Tasks.
8. Define migration sequencing, empty-database validation, disposable-database procedure, rollback/recovery and explicit no-production gate.
9. Close the zero-required Milestone acceptance-criteria Owner decision and any other unresolved design gates; do not infer answers.
10. Produce implementation Task decomposition by non-overlapping write ownership.

## Non-goals

- No source/DDL/migration changes.
- No production or shared-database access.
- No automatic migration execution or reset.
- No changes to approved domain semantics without an Owner decision.
- No implementation Task activation.

## Deliverables

- WorkPackage Implementation Readiness Specification.
- Final 18-table schema/constraint/trigger matrix.
- Command/service/API/MCP/event contract matrix.
- Transaction, lock, idempotency and concurrency specification.
- Migration sequence and environment safety plan.
- Test matrix including multi-session PostgreSQL tests and adapter conformance.
- Implementation Task graph with exact repository/path ownership and gates.
- Independent PostgreSQL/domain review.

## Acceptance criteria

- All five plan documents are reconciled to one explicitly versioned current baseline.
- Every table and invariant maps to a service write path and tests.
- DDL is executable in an isolated disposable environment and independently reviewed before implementation authorization.
- All producer and consumer contracts are compatible and versioned; no event is enabled without both sides.
- Migration ordering has one integration owner and no collision with Team/PC/ProjC migrations.
- Historical/admin Task handling and new-delivery enforcement are explicit.
- All Owner decisions are resolved or clearly block the relevant implementation slice.
- Design approval does not imply implementation authorization.

## Conflict policy

This Task owns the WorkPackage physical design package. Other Tasks may consume its frozen contract but must not allocate migrations or edit its canonical DDL matrix. One integration owner controls migration numbering across the portfolio.

## Authorization boundary

Design only. DDL execution, source implementation, migration, PR creation, merge, production operations, deployment and release require separate authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
## Owner decision input — Requirement Revision and delivery semantics (2026-12-14)

DEV-DECISION-003 §32 and the aligned latest plan versions are mandatory inputs to this design Task.

Before producing an implementation-ready package, reconcile the 18-table model, service contracts and tests with these rules:

1. Do not introduce a generic Baseline or Intent aggregate/table. Requirement plus its confirmed Revision is the persistent business/product need.
2. A Requirement may be persisted without WorkPackage or Task scheduling. WorkPackage creation is a separate delivery-planning decision; Milestone remains optional and its existing domain/lifecycle is not being redesigned.
3. Preserve the exact confirmed Requirement Revision on each WorkPackage realization. A later revision does not silently update the relation or any Task's historical execution basis.
4. Define the explicit impact-analysis/replanning path for Requirement Revision changes, including when current WorkPackages continue, receive a new WorkPackage Revision/relation, pause, require revalidation, close or are superseded. Do not invent automatic cascade behavior.
5. Preserve non-accumulative Requirement revision semantics and historical traceability, including rejected candidates and later revisions that withdraw or reverse previously confirmed content.
6. Keep WorkPackage Revision and Milestone Acceptance Revision as their own immutable/versioned aggregate content. Distinguish these from document-governance uses of design baseline or implementation baseline.
7. Do not change Milestone business semantics or existing human confirmation gates under this Task unless a separate Owner decision explicitly requires it.

This input updates the design Task's required domain assumptions only. Its **Proposed / Not Authorized** status remains unchanged; no DDL execution, source implementation, migration, PR, merge or deployment is authorized.
