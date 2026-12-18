# DEV-REVIEW-008 — WorkPackage Evidence / Outcome Physical Model Review

- Review date: 2026-12-08
- Review type: independent physical-model and source-compatibility review
- Reviewed proposal: [DEV-PLAN-006 V0.1 — WorkPackage Evidence and Outcome Physical Model](../plans/DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.1.md)
- Logical authority: [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)
- Service authority: [DEV-PLAN-005 V0.5](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.5.md), approved under [DEV-DECISION-003 §28](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md)
- Source baseline: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: evidence identity, invalidation, deterministic outcome snapshots, current outcome pointer, source adapter boundaries and overlap with existing Task/Knowledge/Artifact infrastructure.
- Method: read-only comparison of V0.1, DEV-PLAN-002/004/005 and exact-head source references for Task delivery review, Knowledge document revisions and Artifact Service version identity. No source changes, SQL, migration, database access or tests were performed.

## 1. Conclusion

**PASS WITH REQUIRED REVISION — V0.1 has the right domain decomposition, but one transaction-boundary defect must be corrected before the model can be considered ready for Owner review.**

The proposed separation is sound:
- evidence reference is immutable;
- invalidation is a separate append-only event;
- evaluation is a normalized immutable snapshot;
- per-criterion verdicts are queryable;
- exact evidence mappings are retained;
- current lifecycle state points to the evaluation that justified achievement.

The model correctly avoids reusing Task review tables as WorkPackage Outcome tables, avoids a second generic evidence registry, and keeps Milestone Acceptance independent.

One P1 issue remains: V0.1 currently places source-adapter revalidation inside the PostgreSQL transaction while holding the WorkPackage lock. Remote Git, Artifact, Knowledge or other source-domain calls must not run inside a database transaction/row lock. This risks long-held locks, connection exhaustion and deadlocks/timeouts. The source validation must be a preflight step outside the transaction, with a bounded validation receipt pinned to immutable source identity/hash/authority; the transaction then verifies the receipt, serializes against invalidation rows and atomically persists the evaluation/status/audit.

## 2. Findings

### P1-01 — Remote source-adapter calls must not execute inside the WorkPackage transaction

**Location:** DEV-PLAN-006 V0.1 §6, steps 1–4.

The current sequence says to lock the WorkPackage and then revalidate every candidate through its source adapter. The initial adapter set includes repository, Task delivery/review, Artifact Service and Knowledge sources. These are not all local reads against the same PostgreSQL transaction.

**Impact:** Holding a WorkPackage row lock and a database connection while performing network or cross-service reads creates unbounded transaction duration and makes the outcome transition vulnerable to remote outages. It also couples database lock availability to external service latency.

**Required correction:**
1. Resolve the candidate source references and obtain typed validation receipts **before** opening the outcome transaction.
2. Each receipt must bind the exact evidence domain/type, object key, immutable revision key, content hash (when applicable), authority state/reference, adapter contract version and validation timestamp.
3. Start the PostgreSQL transaction, lock the WorkPackage, verify expected revision/current criteria manifest, and lock referenced evidence rows in stable UUID order.
4. Recheck locally that no committed invalidation event already makes a candidate evidence row ineligible. The transaction must not make remote calls.
5. Insert evaluation header, criterion results, selected evidence mappings, current outcome pointer/status and audit atomically.
6. Treat the result as a point-in-time evaluation. A source withdrawal committed after the receipt/evaluation is recorded as a later invalidation event; it does not rewrite the snapshot.
7. For source domains that cannot provide an immutable revision/hash or trustworthy point-in-time authority receipt, return temporarily unavailable/unsupported and do not allow that source to prove an outcome.

This preserves deterministic evaluation and atomic database state without holding locks over network calls.

### P1-02 — Evaluation and invalidation must serialize on the same evidence rows

**Location:** DEV-PLAN-006 §§3.2, 3.5, 6 and 7.

The proposal requires append-only invalidation and an evidence snapshot, but does not define the concurrency protocol when an invalidation is inserted while an evaluation is selecting the same evidence.

**Impact:** Without a shared lock order, an evaluation could pass using evidence that was concurrently invalidated before the evaluation transaction committed, depending on transaction snapshot/isolation behavior.

**Required correction:**
- Evaluation locks all referenced evidence rows in stable ascending evidence UUID order before checking invalidation state and writing the evaluation.
- Invalidation service locks the target evidence row before inserting the invalidation event.
- Both operations use the same lock order (WorkPackage first where applicable, then evidence IDs in ascending order) and a single transaction.
- If invalidation commits first, evaluation observes it and cannot use that evidence. If evaluation commits first, the later invalidation remains a later event and does not mutate the already committed evaluation.
- Add concurrent evaluation-vs-invalidation tests and retry behavior.

### P2-01 — Existing Task review tables are correctly treated as source evidence, not reused as WorkPackage criteria

Exact-head source references:
- `crates/pm-application/src/review/worker.rs` writes `delivery.acceptance_criterion_verdict` for a Task review run.
- `crates/pm-application/src/review/decide.rs` reads those verdicts to decide Task delivery-review progression.
- The D5 review design describes `delivery.task_acceptance_criterion`, `delivery.acceptance_criterion_verdict` and `governance.review_approval` as Task review structures.

The V0.1 rule not to reuse these tables for WorkPackage Outcome is correct. A completed Task review result may be referenced as an external evidence source, but WorkPackage must retain its own criterion and evaluation records.

### P2-02 — Opaque external source keys are necessary and correct

The current DEV-PLAN-004 V0.2 sketch uses UUID-typed generic `evidence_id` / `evidence_revision_id`. That is not a safe universal representation for Git commit SHAs, artifact version keys or other source-owned identifiers.

V0.1's `source_object_key` + `source_revision_key` text contract is the better boundary. No polymorphic FK should be attempted. The source adapter owns canonicalization and validation; the WorkPackage DB stores an immutable typed reference and hash/authority snapshot.

The same opaque reference contract must be used by `milestone_acceptance_evidence`; V0.1 now states this.

### P2-03 — Four-table logical expansion is clearly disclosed but requires a separate Owner decision

V0.1 proposes four additional tables beyond the approved 14-table DEV-PLAN-002 V1.1 model. The document correctly marks this as not approved and does not silently amend the logical baseline.

The four-table proposal is reasonable and minimally scoped for queryable immutable evaluation history. However, no DDL freeze or implementation may proceed until the Owner separately approves the 14→18 logical inventory change, or a follow-up design demonstrates an equally strong representation within the existing inventory.

### P2-04 — Verification configuration must remain a projection of the Git-pinned criterion

V0.1 correctly keeps criterion prose in the pinned Markdown revision and proposes structured `verification_kind/config` fields only as a machine-readable projection. Before freeze, define the deterministic projection hash and ensure a caller cannot edit the JSONB independently of the exact Markdown revision. Unknown operator kinds must fail closed.

### P2-05 — Source access denial must not be confused with evidence invalidation

V0.1 correctly distinguishes a requester's access denial from global source withdrawal. It should be enforced as a non-disclosing authorization failure: do not reveal source existence/content, do not persist a global invalidation, and do not let an unauthorized caller obtain a successful or failed evaluation snapshot from inaccessible source material.

## 3. Required V0.2 corrections

DEV-PLAN-006 V0.2 should:
1. Move all remote adapter validation to preflight outside the PostgreSQL transaction and define the immutable validation receipt.
2. Define the WorkPackage/evidence row lock order shared by evaluation and invalidation.
3. Make the evaluation transaction local-only and atomic for normalized records, status/current pointer and audit.
4. Add concurrency tests for invalidation racing with evaluation.
5. Preserve the 14→18 expansion as a proposal requiring separate Owner approval.

## 4. Non-actions and authority

- DEV-PLAN-005 V0.5 remains Owner-approved as an application-service design baseline.
- DEV-PLAN-002 V1.1 remains the approved 14-table logical baseline.
- DEV-PLAN-006 V0.1 remains proposed and not approved.
- DEV-PLAN-004 V0.2 remains proposed and not approved.
- No AI-PM source, SQL, migration, API, MCP, UI or Outbox runtime was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
- No database operation, production migration, merge, release or deployment was performed.
