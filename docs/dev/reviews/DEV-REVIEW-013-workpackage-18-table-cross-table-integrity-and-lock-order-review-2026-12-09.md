# DEV-REVIEW-013 — WorkPackage 18-Table Cross-Table Integrity and Lock-Order Review

- Review date: 2026-12-09
- Review type: author-side static design review and cross-document reconciliation
- Independence: **NOT INDEPENDENT** — performed by the design author; does not satisfy the independent PostgreSQL review gate
- Reviewed baseline:
  - DEV-PLAN-004 V0.4, latest reviewed blob at the time of review: `91ac2d80ce02e8f8d77165f8862c91cc1675c3dd` before the final trigger-privilege amendment; latest amendments are recorded in the following commits: `e39a7cd`, `233333c`, `0ac48fc`, `4ecf197`, `6b9ff65`
  - DEV-PLAN-003 V0.3, updated in this review at commit `c143fae8ff7a6ea975116949b9a4c414089333a6`
  - DEV-PLAN-005 V0.5 and DEV-PLAN-006 V0.2 as owner-approved semantic/service baselines
  - DEV-DECISION-003 §§17, 23–30, including §30 required-criterion rule
  - Team-wide Collaboration target documents and Cognition context indexes, including KB, PC and ProjC
- Source baseline: no new AI-PM source-head claim is made in this review. The WorkPackage blueprint's earlier source snapshot is historical evidence only; the parallel TEAM-COLLAB-GREENFIELD-001 implementation and the current database audit remain external dependencies.
- Method: static inspection of all 18 table contracts, composite FK anchors, root/current-pointer cycles, lock/write-path inventory, immutability requirements, trigger event contracts, authorization integration boundaries and adversarial test coverage. No PostgreSQL instance, SQL, migration, live catalog, staging environment or source code was accessed or changed.

## 1. Conclusion

**PASS WITH FOLLOW-UP AS A STATIC CROSS-TABLE DESIGN REVIEW — NOT READY FOR EXECUTABLE DDL FREEZE.**

The 18-table design remains aligned with the approved logical inventory and the Owner-confirmed semantics. This pass found several cross-table hazards not visible when reviewing only the required-Criterion trigger in isolation. The physical blueprint has been amended to specify a global lock hierarchy, relation-history immutability, Milestone baseline sealing, and trigger-function privilege requirements.

This review is not independent and proves no PostgreSQL runtime behavior. Exact PL/pgSQL, candidate migration execution, two-session tests, current-source compatibility, live M0 catalog review and independent PostgreSQL review remain mandatory.

## 2. Findings and dispositions

### F-01 — Principal-to-aggregate lock inversion could deadlock — P1, design correction recorded

**Risk:** Owner handover/deactivation paths lock Principal rows before Requirement/WorkPackage roots (§3.10). Other writes lock a WorkPackage/Milestone root and then encounter actor foreign-key checks or explicit actor validation. If the first transaction holds Principal and waits for the root while the second holds the root and waits for Principal, a deadlock is possible.

**Correction:** DEV-PLAN-004 §3.19 now defines a global hierarchy: coordination locks → Principal rows → authorization-scope rows → all affected aggregate roots in stable typed-key order → revision/baseline rows → evidence rows in UUID order → child/audit/outbox writes. Commands must identify all actor identities before taking aggregate locks and may not upgrade a weaker Principal lock after acquiring roots.

**Residual gate:** Enumerate actual actor identities and lock modes in every command/service path; run two-session and multi-aggregate deadlock tests. This is a design correction, not runtime proof.

### F-02 — Milestone baseline approval could race criterion insertion — P1, design correction recorded

**Risk:** Milestone acceptance criteria were described as immutable after baseline approval, but the physical contract did not specify a shared lock protocol. A concurrent INSERT could race approval and appear after the accepted baseline had been checked.

**Correction:** DEV-PLAN-004 §§3.19 and 6.7 now require Milestone root → exact Acceptance Revision serialization. Criterion INSERT is allowed only while the baseline is draft; approval/sealing and pointer transition use the same lock order and transaction. Criterion UPDATE/DELETE and baseline content mutation are rejected.

**Residual gate:** Exact BEFORE trigger/function SQL, role grants, and concurrent criterion-insert-vs-approval tests.

### F-03 — Temporal relation endpoints were not consistently immutable — P1, design correction recorded

**Risk:** Requirement realization, decomposition and Milestone contribution relations use valid-time history, but endpoint UPDATE semantics could rewrite historical meaning. The DAG section also referred to endpoint UPDATE while other rules described immutable history.

**Correction:** Endpoint identity and valid_from are immutable after INSERT. The only permitted update is a one-way valid_to NULL→non-NULL closure; retargeting is close-old + insert-new. Decomposition endpoint changes are never UPDATE; the project advisory lock serializes edge insertion/closure and cycle detection. Owner responsibility history uses the same one-way closure rule.

**Residual gate:** Add exact column-level privileges/BEFORE triggers and test endpoint mutation denial, closure replay, overlapping intervals, concurrent retargets and DAG cycle races.

### F-04 — Trigger lock functions need definer privileges, not caller privileges — P1, design correction recorded

**Risk:** Application and trigger-probe roles intentionally lack direct UPDATE rights. A default invoker-rights BEFORE trigger that executes SELECT ... FOR UPDATE may fail due to insufficient privileges, making the intended lock protocol unusable.

**Correction:** DEV-PLAN-004 §6.6 now requires row-locking trigger functions to use a dedicated non-login SECURITY DEFINER owner with least-privilege SELECT/UPDATE access to the exact rows they lock. The owner is not a table owner and is not granted to application/probe roles. Safe search_path, schema qualification and PUBLIC EXECUTE revocation are mandatory. Seal function and seal guard use a compatible dedicated owner identity.

**Residual gate:** Verify exact PostgreSQL privilege semantics and prove function-owner isolation, safe search_path and ordinary-role denial in candidate migrations.

### F-05 — Team membership revocation and authorization scope are not yet physically integrated — P1, pending external implementation

**Risk:** Team-wide human authorization must not be a one-time service pre-check that races membership revocation. Agent access must remain tied to explicit Project assignment/device binding and cannot inherit Team-wide human visibility.

**Correction:** DEV-PLAN-004 global lock order now reserves an authorization-scope lock stage after Principal locks and before aggregate roots. Human commands must serialize against Team membership revocation; Agent commands lock and validate only explicit assignment/binding rows.

**Residual gate:** TEAM-COLLAB-GREENFIELD-001 is implementing the Team/Project model in parallel. Exact membership/assignment table names, row-lock modes, Tenant/Team composite FKs and transaction boundaries must be reconciled against its merged source and current DB audit. No speculative Team columns or FKs were added to WorkPackage tables.

### F-06 — Actor FK declarations are not explicit in every table subsection — P2, convention clarified

**Risk:** Some table sections list actor columns but omit repeating their Principal FK, despite the common convention.

**Correction:** DEV-PLAN-004 §3.19 now explicitly states that every actor identity column has a `core.principal(id)` FK. A Principal FK proves identity existence only; it does not prove tenant/team membership or active-human eligibility.

**Residual gate:** The executable FK inventory must enumerate every actor FK and verify that service authorization/active-human checks are performed under the appropriate authorization-scope lock.

### F-07 — Milestone zero-required-criterion semantics are not Owner-decided — P2, Owner decision required before final acceptance contract freeze

**Risk:** The Milestone acceptance guard requires evidence for every required criterion. If a baseline has zero required criteria, acceptance could be vacuously satisfied with no evidence. DEV-DECISION-003 §30 explicitly applies the non-empty required-criterion rule to WorkPackage Revisions only; it does not automatically extend to Milestone Acceptance baselines.

**Correction:** DEV-PLAN-004 §6.7 explicitly leaves the Milestone minimum-cardinality rule open and does not silently impose WorkPackage §30 on Milestones.

**Owner decision needed:** Decide whether every approved Milestone Acceptance Revision must contain at least one required criterion, or whether a zero-required baseline is a valid acceptance contract. This decision affects Markdown validation, baseline approval guard, deferred acceptance guard and adversarial tests. No implementation should infer the answer.

### F-09 — WorkPackage Revision sequence could admit orphan or regressing current pointers — P1, design correction recorded

**Risk:** A sealed Revision with a valid required criterion set could still be inserted without becoming current, or a direct root-pointer update could point back to an older Revision. That would leave durable but unreachable revisions and make the current pointer non-monotonic.

**Correction:** DEV-PLAN-004 §6.6.A/C now requires the BEFORE INSERT guard to allocate exactly the next contiguous revision number under the WorkPackage root lock. The deferred Revision INSERT validator requires the newly inserted Revision to become current in the same transaction; the root deferred guard requires current_revision_id to identify the highest revision_no, preventing pointer regression and orphan successor revisions.

**Residual gate:** Candidate DDL must implement the checks without violating initial root+first-revision circular FK insertion; two-session tests must prove contiguous allocation and CAS behavior.


### F-08 — Temporal relation history needs interval-overlap enforcement — P1, design correction recorded

**Risk:** Partial unique indexes prevent duplicate active relations but do not prevent overlapping historical valid-time intervals, which can make the relationship history ambiguous.

**Correction:** DEV-PLAN-004 §§3.5–3.10 now define immutable endpoints and one-way closure; Requirement realization, decomposition and Milestone contribution reject overlapping intervals for the same relation identity. Responsibility intervals reject overlapping duplicate object/principal/role assignments. Each check is serialized by its aggregate-root or project advisory lock.

**Residual gate:** Implement the overlap guards and test backdated, overlapping, touching-boundary and concurrent close/reinsert cases. Valid-time intervals are inclusive at valid_from and exclusive at valid_to.


## 3. Cross-table graph audit

| Area | Static result | Remaining proof |
|---|---|---|
| WorkPackage ↔ Revision current pointer | Circular root/revision identity is designed around deferred composite pointer FK and exact aggregate tuple | Candidate DDL must prove insert/update ordering and no cross-aggregate pointer |
| WorkPackage ↔ Evaluation pointer | Composite pointer target includes exact WorkPackage and Revision; status/pointer/time invariant is deferred | Candidate DDL must prove all root/evaluation event paths, including child-only evaluation inserts |
| Evidence → Criterion → Revision | Composite scope tuple is carried through the chain | Verify exact unique target keys and all FK deferrability against PostgreSQL |
| Invalidation → Evidence | Exact evidence/criterion/revision tuple is referenced; invalidation is append-only | Two-session invalidation/evaluation race in both commit orders |
| Evaluation result → Evaluation + Criterion | Separate composite FKs bind both endpoints to the same WorkPackage/revision | Deferred validator must prove exact full-set coverage and aggregation |
| Evaluation evidence → Result + Evidence | Composite FKs bind the result and evidence to the same criterion/revision | Verify supporting/rejected semantics and canonical evidence hash |
| Requirement realization | Exact Requirement revision pin and current-link uniqueness are specified | Lock/interval overlap tests and immutable endpoint triggers |
| Decomposition DAG | Multi-parent graph and project advisory lock are specified | Concurrent opposite-edge/long-cycle and closure tests |
| Milestone contribution | Contribution remains separate from acceptance | Endpoint immutability and concurrent close/insert tests |
| Task Primary WorkPackage | One assignment per Task plus deferred Task classification guard | Task+WorkPackage root lock ordering and all producer tests |
| Owner responsibility | Partial unique current Owner plus deferred existence/eligibility guard | Principal-first multi-object deadlock and interval overlap tests |
| Milestone baseline/acceptance | Baseline, criteria, acceptance and evidence are separate immutable identities | Baseline sealing concurrency, trusted approval replay, receipt freshness and Team membership authorization |
| Tenant/project scope | Composite anchors are defined for the 18-table graph | Reconcile every FK against actual current source and live catalog; Team ownership is an external dependency |

## 4. Required next gates

1. Reconcile this lock hierarchy against every actual writer in the latest AI-PM source, including REST, Planner, TaskPlan, Discovery, Repository Import, MCP, background jobs, approval executor, knowledge coordinator and maintenance functions.
2. Reconcile the Team membership and Agent assignment authorization locks after TEAM-COLLAB-GREENFIELD-001 merges.
3. Generate an exact FK/unique/deferrability inventory from the candidate DDL and compare every FK target tuple with a real unique/primary key.
4. Produce runnable PL/pgSQL and trigger DDL, including least-privilege function owners and grants.
5. Execute all two-session races and deadlock tests on a disposable PostgreSQL instance initialized from candidate migrations.
6. Obtain independent PostgreSQL review.
7. Perform M0 against the current database audit/catalog before any migration number or implementation freeze is assigned.

## 5. Authority and non-actions

- DEV-DECISION-003 §30 remains the authority for the required-criterion semantic rule.
- DEV-PLAN-004 V0.4 remains a proposed physical blueprint; this review does not approve executable DDL.
- DEV-PLAN-005 V0.5 remains the Owner-approved application-service design baseline.
- DEV-PLAN-006 V0.2 remains the Owner-approved 14→18 physical-model direction.
- This review does not authorize AI-PM source changes, migration creation, database operations, Task activation, merge, release or deployment.
- No database was connected or changed. No SQL or migration was executed.
