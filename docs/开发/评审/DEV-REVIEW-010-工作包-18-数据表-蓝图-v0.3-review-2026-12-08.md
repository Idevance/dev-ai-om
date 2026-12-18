# DEV-REVIEW-010 — WorkPackage 18-Table Blueprint V0.3 Review

- Review date: 2026-12-08
- Review type: independent document-consistency and physical-blueprint readiness review
- Reviewed: [DEV-PLAN-004 V0.3](../plans/DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.3.md)
- Approved model: [DEV-PLAN-006 V0.2](../plans/DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md), approved under DEV-DECISION-003 §29
- Application service: [DEV-PLAN-005 V0.5](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.5.md), approved under DEV-DECISION-003 §28
- Logical base: [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)
- Source baseline: Idevance/ai-pm default branch at `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Method: static consistency review of the V0.3 overlay, approved V0.2 evidence/outcome model, prior DEV-REVIEW-008/009 findings and V0.2 table blueprint. No live catalog, SQL, source modification, migration or test execution.

## 1. Conclusion

**PASS AS A CONSOLIDATED DESIGN INDEX / NOT READY FOR EXECUTABLE DDL FREEZE.**

V0.3 correctly carries the Owner-approved 14→18 table decision into the physical blueprint and explicitly supersedes obsolete UUID-only source references, the old outcome transition rule and the old 14-table inventory statements. It preserves the separation between WorkPackage Outcome, Task delivery review and Milestone Acceptance.

The document is now a coherent design authority for the next technical elaboration step. It is not yet a table-by-table executable DDL specification: four new table definitions still need exact PostgreSQL columns/types, primary/unique keys, composite FK tuples, check constraints, indexes, trigger functions and privilege boundaries. The V0.3 overlay intentionally defers exact names/SQL until that elaboration.

## 2. Confirmed corrections

1. **Inventory:** 14 original tables plus four additions is explicitly stated and linked to DEV-DECISION-003 §29.
2. **Evidence identity:** opaque typed object/revision keys replace UUID-only polymorphic source references.
3. **Milestone evidence:** remains a separate immutable snapshot and adopts the same typed source identity envelope.
4. **Outcome semantics:** achievement requires a passed immutable evaluation for the exact current WorkPackage Revision; Reopen retains history.
5. **Transaction boundary:** remote adapters run in preflight outside database transactions; local persistence is atomic.
6. **Concurrency:** evaluation and invalidation share WorkPackage-root then ascending evidence-UUID lock order; post-lock invalidation check is specified under READ COMMITTED.
7. **Authority boundary:** DEV-PLAN-005 V0.5 and DEV-PLAN-006 V0.2 are Owner-approved designs; V0.3 remains proposed and does not authorize implementation.

## 3. Required technical work before DDL freeze

### P1-01 — Four new tables lack complete physical definitions

V0.3 §10.1/§10.6 defines semantic obligations, but does not yet provide complete per-column PostgreSQL types, nullability, exact PK/unique tuples and fully enumerated composite FK tuples for:
- `delivery.work_package_evidence_invalidation`
- `delivery.work_package_outcome_evaluation`
- `delivery.work_package_outcome_evaluation_criterion`
- `delivery.work_package_outcome_evaluation_evidence`

DEV-PLAN-006 provides proposed fields and behavior, but those still need to be normalized into the same exact physical-definition format used by original tables §3.1–§3.14. DDL freeze is blocked until done.

### P1-02 — Evidence and Milestone evidence replacement must be fully reconciled at column/key level

V0.3 §§10.2–10.3 explicitly supersede UUID-only source IDs, but the historical table blocks §3.4 and §3.14 still show the old fields. The overlay says which interpretation wins; before DDL freeze, produce a single consolidated definition for both tables and remove ambiguity from the active table-by-table sections.

### P1-03 — Current-evaluation pointer and deferred invariant need exact PostgreSQL enforcement

V0.3 requires a composite pointer and deferred status/revision/evaluation consistency guard, but exact unique target key, FK tuple, deferred-trigger event coverage and handling of pointer clear/reopen/current revision changes remain unspecified.

### P1-04 — Evaluation/invalidation locking needs complete writer inventory

The shared lock order is correct in principle. Before freeze, identify every evidence/invalidation writer and define one database-enforced path or trigger/privilege strategy so direct SQL or a secondary service cannot bypass WorkPackage → evidence lock ordering.

### P2-01 — Validation receipt trust and freshness need physical representation

V0.3 requires trusted receipts, adapter version, validation time and maximum age. Define whether the normalized evidence mapping stores all receipt fields or a canonical receipt hash plus immutable receipt snapshot, and specify who can create/verify it. Do not accept receipt contents from request JSON.

### P2-02 — Deterministic hash serialization needs a canonical format

Specify canonical encoding/version, field ordering, null representation, Unicode normalization, numeric normalization, hash algorithm and domain separation for criteria manifest, evidence set and full evaluation snapshot. Exclude nondeterministic timestamps/display-only text as V0.2 requires.

### P2-03 — Source-specific key and hash rules need adapter conformance tests

Define required hash/authority fields by source type. Immutable Git commit identity may be sufficient for some evidence, while mutable artifact/document content needs a content hash and source-owned authority state. An adapter must not infer authority from a URL or locator.

### P2-04 — Migration order and live-state assumptions remain unverified

No live catalog, migration ledger, duplicate scan, RLS/trigger inventory, row count, lock budget or SQLx runner rehearsal was performed. M0 remains a no-write preflight and migration numbers remain unallocated.

## 4. Review disposition

- DEV-PLAN-004 V0.3 is accepted as the consolidated 18-table proposed design index.
- DEV-PLAN-004 V0.3 is **not** approved as executable DDL freeze.
- DEV-PLAN-003 V0.2 remains a historical 14-table proposed technical package and must be reconciled or superseded before DDL freeze.
- Next step: prepare a fully normalized DEV-PLAN-004 V0.4 (or a separately versioned DDL detail appendix) addressing P1-01 through P1-04 and P2-01 through P2-03, then perform a fresh independent PostgreSQL review.

## 5. Non-actions

- No AI-PM source code, SQL, migration, API, MCP, UI or Outbox runtime was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
- No live database operation, migration, merge, release or deployment was performed.
