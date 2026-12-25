# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.10

- Review date: 2026-12-25
- Candidate: `docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.10.md`
- Candidate blob: `606ff453ac9f92a549e8bf4d1b6ae85a2df6124f`
- Source repository: `Idevance/ai-pm`
- Rechecked default-branch HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- Baseline migration: `migrations/0001_baseline.sql`
- Baseline migration blob: `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`
- Review mode: read-only source and candidate inspection; no implementation repository writes.

## 1. Verdict

**NEEDS REVISION** — Critical 0 / Major 1 / Minor 0 / Observation 0.

V0.10 has corrected the three *named* omissions from V0.9 at the level of identifying the relevant records and classifying their Task dependency. However, the claim that the two newly detailed review records have exact known FK/schema coverage is still incomplete: one FK on `acceptance_criterion_verdict` is omitted, and the baseline's immutability triggers on both review records are not surfaced in their inventory facts. The targeted review therefore cannot pass.

This verdict applies only to V0.10. It does not transfer earlier candidate verdicts and does not imply Owner Acceptance.

## 2. Findings

### M-01 — Review-record physical constraints remain incomplete

**Severity:** Major  
**Affected candidate sections:** §3 rows `delivery.acceptance_criterion_verdict` and `delivery.review_finding`; §3.1 mandatory physical inventory deliverable.  
**Source:** `migrations/0001_baseline.sql`, blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.

Evidence:

1. The `acceptance_criterion_verdict` table definition includes nullable `decided_by` (baseline lines 1407–1420). The same baseline adds `acceptance_criterion_verdict_decided_by_fkey`: `decided_by REFERENCES core.principal(id)` (lines 7978–7984). V0.10 enumerates the criterion, Run and tenant-Project FKs but omits this principal FK. This is a concrete FK omission in the row described as exact known FKs.
2. The baseline defines `trg_criterion_verdict_immutable BEFORE UPDATE` on `delivery.acceptance_criterion_verdict` and `trg_review_finding_immutable BEFORE UPDATE` on `delivery.review_finding`, both invoking `delivery.forbid_row_update()` (lines 6900–6910). V0.10 does not record these triggers in either row, although §3.1 explicitly requires trigger inventory where present.
3. The other V0.10 targeted facts were rechecked: `task_repository` table columns/defaults/role CHECK are present at lines 1837–1849, and its composite Task FK with `ON DELETE CASCADE` is present at lines 8626–8630. The `acceptance_criterion_verdict` CHECKs and criterion/Run/tenant-Project FKs are present at lines 1407–1420 and 7986–8002. `review_finding` columns and severity CHECK are present at lines 1660–1677; its criterion/Run/tenant-Project FKs are present at lines 8394–8410. These confirmations do not cure the omissions above.

**Required remediation:** amend the two rows to include the complete known FK set (including the optional principal reference for `decided_by`) and the two immutable-update triggers, with exact trigger/function behavior. Keep any unverified index/RLS/function/consumer details explicitly open rather than infer them. Re-pin the candidate blob and request a fresh targeted review.

## 3. V0.9 finding disposition

| V0.9 finding | V0.10 result |
|---|---|
| M-01: `delivery.task_repository` omitted | Corrected at the named-table / Task-FK level; verified against baseline. |
| M-01: `acceptance_criterion_verdict` incorrectly described as unknown | Substantially corrected, but exact FK inventory remains incomplete (M-01 above). |
| M-01: `review_finding` indirect Task-dependent record omitted | Corrected; indirect criterion/Run dependency is accurately identified. Its immutable trigger is not recorded (M-01 above). |
| m-01 acceptance actor mismatch | Remains an implementation conformance gate; no source changes reviewed or made. |
| O-01 revision freshness | Remains undecided and returned to Owner. |
| O-02 compatibility/cutover | Remains open; no parity/cutover evidence claimed. |

## 4. Inherited conditions and boundaries

- C-1 full physical schema, route, handler and consumer census: **OPEN**.
- C-2 authorization matrix and negative tests: **OPEN**.
- C-3 global concurrency/lock census and race tests: **OPEN**.
- C-4 expand/contract, backfill, parity, rollback and rollout evidence: **OPEN**.
- C-5 Product Git projection: **OPEN**.
- Evidence-contract drift: **OPEN**.
- O-01: no Option A or B selected.
- No Owner Acceptance; no implementation authorization.

## 5. Scope and non-actions

The ai-pm default-branch HEAD was rechecked from recent commit results; the newest commit returned was `277ff0b1922eb575d683e40dbe50e9477ebc1f26`, matching the candidate's pinned source HEAD. The exact baseline migration blob was fetched and checked at the line ranges cited above.

This was a read-only review of the candidate and source evidence. No ai-pm source, SQL/DDL/migration, API, tests, PR, merge, release or deployment were changed or initiated. The report and associated status records are written only to `Idevance/dev-ai-om/main`, following this repository's direct-documentation workflow.

## 6. Recommended next step

Perform a bounded V0.11 documentation-only correction for M-01: include the missing `decided_by` principal FK and both immutable triggers, preserve all open conditions, then request a fresh targeted independent review. Do not begin implementation until the Owner's acceptance and separate implementation authorization gates are satisfied.
