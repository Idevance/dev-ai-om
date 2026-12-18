# DEV-REVIEW-011 — WorkPackage 18-Table Blueprint V0.4 Technical Review

- Review date: 2026-12-08
- Review type: focused second-pass technical consistency review
- Independence: **NOT INDEPENDENT** — author-side review only; it does not satisfy the separate independent PostgreSQL review gate
- Reviewed: [DEV-PLAN-004 V0.4](../plans/DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.4.md)
- Approved logical expansion: [DEV-PLAN-006 V0.2](../plans/DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md), DEV-DECISION-003 §29
- Approved application service: [DEV-PLAN-005 V0.5](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.5.md), DEV-DECISION-003 §28
- Prior review: [DEV-REVIEW-010](DEV-REVIEW-010-workpackage-18-table-blueprint-v0.3-review-2026-12-08.md)
- AI-PM source baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Method: static review of all 18 table contracts, composite FK tuples, pointer semantics, evidence receipt/hash representation, lock order, authority references and migration/test gates. No SQL execution, live database catalog, staging environment, source changes or migration rehearsal.

## 1. Conclusion

**PASS AS A FULL 18-TABLE PHYSICAL DESIGN BLUEPRINT — NOT READY FOR EXECUTABLE DDL FREEZE.**

V0.4 materially addresses the design completeness gaps recorded by DEV-REVIEW-010:
- all 18 table contracts are present in one ordered section;
- the four additional Evidence/Outcome tables have explicit columns, PostgreSQL types, unique anchors, composite FK tuples, indexes and immutability requirements;
- WorkPackage Evidence and Milestone Acceptance Evidence now use one consistent typed opaque source identity envelope;
- the current-evaluation pointer is tied to the exact current WorkPackage Revision;
- evaluation and invalidation share the WorkPackage-root-first lock protocol;
- validation receipts are normalized into immutable snapshot fields and hashes;
- canonical serialization and hash domain separation are specified.

The result is a complete physical-model proposal, not executable migration SQL. The review is not independent and must not be used as a substitute for the required independent PostgreSQL review.

## 2. DEV-REVIEW-010 finding disposition

| Prior finding | V0.4 result | Notes |
|---|---|---|
| P1-01 — four new tables lacked complete physical definitions | **Closed at blueprint level** | 3.15–3.18 now define columns/types, keys, composite FKs, indexes and write semantics |
| P1-02 — evidence and Milestone evidence source identity conflicted with old UUID fields | **Closed at blueprint level** | 3.4 and 3.14 are consolidated around opaque typed object/revision keys |
| P1-03 — current evaluation pointer/deferred invariant underspecified | **Partially closed** | Exact semantic invariant and composite target tuple are specified; trigger/function SQL and adversarial execution tests remain |
| P1-04 — evidence/invalidation writer inventory incomplete | **Partially closed** | 3.19 identifies command paths, lock order and privilege intent; actual database roles/grants and all runtime writers still require exact-head/live-state verification |
| P2-01 — receipt trust/freshness representation | **Partially closed** | Normalized receipt fields, expiry and hash are defined; source-specific freshness policy remains adapter-owned |
| P2-02 — deterministic hash serialization | **Closed at design level** | Canonical JSON version, NFC normalization, sorting, SHA-256 and domain separation are specified; conformance fixtures remain |
| P2-03 — source-specific key/hash rules | **Open for adapter contracts** | Exact repository, Task, Artifact, KB and human-confirmation adapters need conformance definitions/tests |
| P2-04 — migration/live-state assumptions | **Open** | No live catalog, applied migration ledger, grants, RLS, row counts, lock budget or SQLx rehearsal was available |

## 3. Physical consistency checks

The static pass confirms:
1. The WorkPackage root's nullable `current_outcome_evaluation_id` composite FK targets the evaluation's unique `(tenant_id, project_id, work_package_id, work_package_revision_id, id)` anchor.
2. Evaluation criterion rows reference both the exact evaluation and exact immutable criterion revision.
3. Evaluation evidence mappings reference both the exact criterion-result row and the exact evidence row with matching tenant/project/WorkPackage/revision/criterion tuple.
4. Invalidation rows reference the exact evidence row and cannot be detached from its WorkPackage revision or criterion.
5. Milestone evidence remains anchored to the exact acceptance baseline and acceptance record; it does not reuse WorkPackage evaluation mappings.
6. Task delivery-review verdicts remain distinct from WorkPackage Outcome and Milestone Acceptance.
7. No direct cross-domain polymorphic FK is introduced for external evidence; source adapters own visibility and authority validation.

These are static document checks, not proof that PostgreSQL accepts the future DDL or that the runtime writers comply.

## 4. Remaining blockers before executable DDL freeze

### P1-01 — Exact DDL and deferred-trigger implementation

V0.4 specifies the physical contract but intentionally does not contain the final executable SQL. Before freeze, provide:
- exact CREATE/ALTER TABLE statements and deterministic constraint/index names;
- exact deferred constraint trigger event coverage and functions for current-pointer/result aggregation;
- exact immutable-row and lock-order trigger implementations;
- privilege grants/revokes using verified runtime database roles;
- a no-remote-I/O transaction boundary proof for all adapters.

### P1-02 — Live catalog and migration-ledger preflight

M0 must inspect the target database, not infer it from source migrations:
- existing relation/constraint/index/trigger/RLS/grant catalog;
- `_sqlx_migrations` versions and checksums;
- duplicate and orphan scans for every new composite FK anchor;
- table sizes, lock budget, statement timeout and deployment window;
- SQLx migration failure/retry and non-transactional migration behavior.

No migration number may be reserved before this preflight.

### P1-03 — Source adapter conformance

For each enabled `(evidence_domain,evidence_type)`, define:
- canonical source object/revision key;
- source visibility authorization;
- accepted authority states;
- content-hash requirements and algorithm;
- receipt maximum age/expiry;
- temporary-unavailable vs definitive-ineligible vs requester access-denied behavior;
- stable reason codes and conformance fixtures.

No adapter may be inferred as implemented from the presence of a source table or API.

### P2-01 — Hash conformance fixtures

Add language-neutral fixtures for criteria manifest, validation receipt, evidence set, operation payload and full evaluation snapshot. At least Rust and any future service/worker implementation must produce byte-identical canonical bytes and SHA-256 digests.

### P2-02 — Reconcile DEV-PLAN-003 V0.2

DEV-PLAN-003 V0.2 remains a historical 14-table package. It must be explicitly superseded or rewritten as an 18-table executable-DDL candidate aligned with V0.4 before freeze. Do not use its old 14-table inventory as an implementation input.

## 5. Approval and non-actions

- DEV-PLAN-006 V0.2 remains Owner-approved as the 14→18 logical/physical-model direction.
- DEV-PLAN-005 V0.5 remains Owner-approved as the application-service design baseline.
- DEV-PLAN-004 V0.4 remains proposed; it is not approved as executable DDL.
- This review is not independent and does not close the independent PostgreSQL review gate.
- No migration number was allocated.
- No implementation Task was created or activated.
- No AI-PM source, SQL, schema, migration, API, MCP, UI or Outbox runtime was changed.
- No live database operation, migration, merge, release or deployment was performed.

**Disposition: PASS AS FULL PHYSICAL DESIGN BLUEPRINT / NOT READY FOR EXECUTABLE DDL FREEZE.**
