# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.13

- Review date: 2026-12-25
- Candidate: `docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.13.md`
- Exact candidate blob: `5e6a53df57ea53155dfa0a1cf488d4b55e689fd3`
- Review request blob before result registration: `1b0477632ca8843bfbd01eaafbeaf6c1862f38d2`
- Source repository: `Idevance/ai-pm`
- Rechecked default-branch HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- Rechecked relevant source blobs: migration 0045 `af81384aafefc535100a2af85184b13d2adba40c`; migration 0042 `024ad98e84e77540c31d4a52554d6c9ddf64f228`; `task_products.rs` `53fd8e692b68f4ad82268a93c37f976ce55e1eed`.
- Review mode: targeted independent review of V0.12 M-01 / m-01 / m-02 remediation and directly relevant pinned source evidence.

## 1. Verdict

**PASS WITH CONDITIONS** — Critical 0 / Major 0 / Minor 0 / Observation 0.

V0.13 closes the three V0.12 findings within the reviewed scope. The Owner's O-01 Option A decision is translated into a coherent target persistence, gate, and write-time freshness contract. The document does not claim the existing implementation already conforms.

## 2. V0.12 finding closure

### M-01 — CLOSED within targeted design scope

Verified V0.13 requirements:
1. Every new formal acceptance has a non-null exact `task_revision_id`.
2. Target `task_revision` has a tenant-safe unique anchor `(tenant_id, task_id, id)`; acceptance uses composite FK `(tenant_id, task_id, task_revision_id)` to that anchor. The Task side must also prove its tenant+Task anchor; the document explicitly requires adding the unique anchor if absent.
3. Historical null/unverifiable Revision rows are explicitly `legacy_unbound`; the exact CHECK requires either `(legacy_unbound=true AND task_revision_id IS NULL)` or `(legacy_unbound=false AND task_revision_id IS NOT NULL)`. Only a dedicated migration/legacy-preservation role or privileged import procedure may set the legacy marker; the normal application role cannot.
4. Completion gate filters by exact current `task.current_task_revision_id` before selecting the latest decision for each required Product; no row or latest rejection means unsatisfied. Older-Revision approvals cannot satisfy the current gate.
5. Acceptance writes lock Task first, read the current pointer after lock, reject stale supplied Revision, and serialize with revision-pointer advancement and completion transition on the same Task lock.

Pinned current source confirms why this is a target-contract requirement rather than a statement of existing conformance:
- Migration 0045 leaves `task_revision_id` nullable and defines no Revision FK.
- Migration 0042 defines `task_revision` and `task.current_task_revision_id`, but its existing constraints do not provide the target tenant+Task+Revision composite acceptance anchor described in V0.13.
- Current `acceptance_gate` checks the latest result but does not compare acceptance Revision to the current Task Revision.
- Current `record_product_acceptance` accepts an optional Revision and therefore permits null.

### m-01 — CLOSED

V0.13 candidate header and §2 reflect O-01 as DECIDED — Option A approved by Owner. V0.11's then-open state is retained only as historical context.

### m-02 — CLOSED

Review request header identifies V0.13 as Current Candidate and V0.13 review as pending before this result registration. V0.11/V0.12 outcomes remain historical.

## 3. O-01 disposition

**DECIDED — Option A approved by Owner.** The business decision is not reopened. V0.13 now defines its target technical contract. Existing source nonconformance remains an implementation gate and is not waived by this design review.

## 4. Conditions and inherited open work

This verdict is limited to the V0.12 findings and the O-01 target contract. The following remain open and are not closed by this review:
- C-1 complete physical schema, route, handler, internal caller and consumer census: **OPEN**.
- C-2 authorization matrix and negative tests: **OPEN**.
- C-3 global concurrency/lock census, lock-order proof, retry/deadlock behavior and race tests: **OPEN**.
- C-4 expand/contract, legacy classification/backfill, parity, rollback and rollout evidence: **OPEN**.
- C-5 Product Git projection: **OPEN**.
- Evidence Contract Drift: **OPEN**.
- O-02 compatibility/cutover: **OPEN**.
- Authenticated actor identity mismatch remains an implementation conformance gate; the source service still accepts a caller-provided `accepted_by` independently of the audit actor.

## 5. Scope and non-actions

The ai-pm default-branch HEAD was rechecked and remains `277ff0b1922eb575d683e40dbe50e9477ebc1f26`, matching the V0.13 source baseline. This was not an exhaustive C-1…C-5 review.

No ai-pm source, SQL/DDL, migration, API, test, PR, merge, release or deployment was changed or initiated. No overall Owner Acceptance or implementation authorization is granted.

## 6. Recommended next step

Continue the bounded C-1 physical schema/route/handler/consumer census and Evidence Contract Drift reconciliation. Keep C-2…C-5 and O-02 open until their own evidence and reviews are complete. Do not begin implementation without separate explicit authorization.
