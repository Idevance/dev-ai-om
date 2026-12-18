# DEV-REVIEW-009 — WorkPackage Evidence / Outcome Physical Model V0.2 Follow-up

- Review date: 2026-12-08
- Review type: focused follow-up to DEV-REVIEW-008
- Reviewed proposal: [DEV-PLAN-006 V0.2 — WorkPackage Evidence and Outcome Physical Model](../plans/DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md)
- Prior review: [DEV-REVIEW-008](DEV-REVIEW-008-workpackage-evidence-outcome-physical-model-2026-12-08.md)
- Authority: DEV-PLAN-002 V1.1 (approved logical model), DEV-PLAN-005 V0.5 (approved service contract), DEV-DECISION-003 §§24 and 28
- Source baseline: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Method: reviewed V0.2 against DEV-REVIEW-008 P1/P2 findings and the exact source compatibility evidence. No implementation, SQL or database operation.

## 1. Conclusion

**PASS WITH FOLLOW-UP — V0.2 closes both P1 findings from DEV-REVIEW-008 and is ready for Owner review as a proposed physical-model expansion.**

The model now has a clean two-phase evaluation protocol:
- source-domain reads and adapter validation happen before the database transaction;
- PostgreSQL then serializes WorkPackage/evidence state and writes the complete immutable evaluation and lifecycle transition atomically.

Evaluation and invalidation use the same WorkPackage → evidence row lock order, and the post-lock invalidation check is specified under READ COMMITTED. This gives deterministic race semantics without holding database locks across network calls.

## 2. Prior finding disposition

| Finding | V0.2 disposition | Result |
|---|---|---|
| P1-01 — remote adapter calls inside DB transaction | **Closed** | Preflight validation receipts are obtained outside the transaction; transaction is local PostgreSQL only |
| P1-02 — evaluation/invalidation race | **Closed in contract** | Shared WorkPackage → evidence UUID lock order; invalidation check after evidence locks; READ COMMITTED semantics; both race outcomes specified |
| P2-01 — Task review overlap | **Retained correctly** | Task review verdict remains a source adapter only; WorkPackage criteria/evaluation stay independent |
| P2-02 — UUID-only external evidence identity | **Closed in proposal** | Canonical opaque source object/revision text keys replace UUID-only polymorphic target assumption |
| P2-03 — logical inventory expansion | **Open by design** | 14→18 table expansion is explicitly proposed and requires Owner approval before DDL freeze |
| P2-04 — Markdown/JSONB projection authority | **Bounded follow-up** | Markdown remains authority; JSONB is a validated projection pinned by definition hash |
| P2-05 — requester access denial | **Closed in contract** | Non-disclosing authorization failure; no stored evaluation and no global invalidation |

## 3. Remaining bounded gates

These are technical gates, not hidden permission decisions:

1. Exact source adapters must prove canonical source object/revision identity and return validation receipts with version/hash/authority semantics.
2. Adapter receipt freshness/max-age must be set per source type; an expired receipt triggers a new preflight, never a remote call under a DB lock.
3. All invalidation writers must use the same WorkPackage → evidence lock order; no alternate SQL writer may bypass it.
4. The `current_outcome_evaluation_id` deferred invariant must prove the pointer references a passed evaluation for the current WorkPackage Revision whenever status is `outcome_achieved`.
5. The Owner must decide whether to expand the approved 14-table logical inventory to the proposed 18 tables. Until then, DEV-PLAN-002 V1.1 remains unchanged and V0.2 is not executable.
6. Exact FK anchors, trigger/function definitions, live catalog, indexes, retention and migration ordering remain part of the later DEV-PLAN-004 / executable-DDL review.

## 4. Recommendation

V0.2 is ready for Owner consideration as a **proposed physical model**, including its explicit four-table logical expansion. Do not yet freeze DDL or start implementation. The next Owner decision is narrowly scoped: approve or reject the four-table expansion and the associated criterion/evidence identity extensions. If approved, consolidate them into a new DEV-PLAN-004 version and perform an independent PostgreSQL DDL review.

## 5. Non-actions

- DEV-PLAN-005 V0.5 remains Owner-approved as an application-service design baseline.
- DEV-PLAN-002 V1.1 remains the approved 14-table logical baseline.
- DEV-PLAN-006 V0.2 remains proposed and not approved.
- DEV-PLAN-004 V0.2 remains proposed and not approved.
- No AI-PM source, SQL, schema, migration, API, MCP, UI or Outbox runtime was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
- No database operation, production migration, merge, release or deployment was performed.
