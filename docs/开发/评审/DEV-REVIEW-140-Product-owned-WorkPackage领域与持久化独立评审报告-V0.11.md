# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.11

- Review date: 2026-12-25
- Candidate: `docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.11.md`
- Candidate blob: `a1a828ffb0c182767df1b5a40146477941e886ba`
- Source repository: `Idevance/ai-pm`
- Rechecked default-branch HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- Baseline migration: `migrations/0001_baseline.sql`
- Baseline migration blob: `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`
- Review mode: read-only targeted independent review.

## 1. Verdict

**PASS WITH CONDITIONS** — New findings: Critical 0 / Major 0 / Minor 0 / Observation 0.

V0.11 closes the single V0.10 Major finding within the requested targeted scope. The previously omitted `decided_by` principal FK, both immutable-update triggers, and the invoked trigger function behavior are now documented consistently with the pinned baseline.

This is a targeted review result only. It does not close C-1…C-5 or Evidence Contract Drift, decide O-01, grant Owner Acceptance, or authorize implementation.

## 2. Targeted evidence

### 2.1 `acceptance_criterion_verdict.decided_by` FK

Baseline lines 7970–7974 define:

- constraint `acceptance_criterion_verdict_decided_by_fkey`;
- FK `(decided_by) REFERENCES core.principal(id)`.

The table definition at lines 1407–1420 defines `decided_by` as nullable. V0.11 correctly records this as a nullable principal FK.

The remaining known FK set for this table is also present in the candidate and baseline:
- `(project_id, criterion_id)` → `task_acceptance_criterion(project_id, id)` (lines 7978–7982);
- `(project_id, review_run_id)` → `task_run(project_id, id) ON DELETE CASCADE` (lines 7986–7990);
- `(tenant_id, project_id)` → `core.project(tenant_id, id)` (lines 7994–7998).

### 2.2 Immutable-update triggers

Baseline lines 6900–6903 define `trg_criterion_verdict_immutable BEFORE UPDATE` on `delivery.acceptance_criterion_verdict`, invoking `delivery.forbid_row_update()`.

Baseline lines 6907–6910 define `trg_review_finding_immutable BEFORE UPDATE` on `delivery.review_finding`, invoking the same function.

V0.11 records both trigger names, timing/event, target table and invoked function correctly.

### 2.3 Trigger function behavior

Baseline lines 174–183 define `delivery.forbid_row_update() RETURNS trigger`. Its body raises an exception with `OLD.id`, `TG_TABLE_SCHEMA` and `TG_TABLE_NAME`, with the message identifying the row and table as immutable. V0.11's description that UPDATE is rejected is accurate.

### 2.4 V0.10 M-01 disposition

| V0.10 M-01 subfinding | V0.11 disposition |
|---|---|
| Missing nullable `decided_by → core.principal(id)` FK | **CLOSED** — present in candidate and verified in baseline. |
| Missing immutable trigger on `acceptance_criterion_verdict` | **CLOSED** — present and verified. |
| Missing immutable trigger on `review_finding` | **CLOSED** — present and verified. |
| Trigger function behavior not described | **CLOSED** — function behavior recorded and verified. |

No new finding was identified within the requested targeted scope.

## 3. Conditions retained

- C-1 complete physical schema, route, handler and consumer census: **OPEN**. The V0.10/V0.11 table additions remain targeted corrections, not proof of exhaustive inventory.
- C-2 authorization matrix and negative tests: **OPEN**.
- C-3 global concurrency/lock census and race tests: **OPEN**.
- C-4 expand/contract, backfill, parity, rollback and rollout evidence: **OPEN**.
- C-5 Product Git projection: **OPEN**.
- Evidence-contract drift: **OPEN**.
- O-01 revision freshness: **undecided; Owner decision required**.
- O-02 compatibility/cutover: **OPEN**.
- Acceptance actor mismatch remains an implementation conformance gate.
- No Owner Acceptance; no implementation authorization.

## 4. Scope and non-actions

The ai-pm latest commit search was rechecked; default-branch HEAD remains `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. The baseline migration blob remains `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.

This review was read-only against the candidate and pinned source evidence. No ai-pm source, SQL/DDL/migration, API, tests, PR, merge, release or deployment were changed or initiated. Only governance documentation in `Idevance/dev-ai-om/main` was updated.

## 5. Recommended next step

Keep V0.11 as the current **targeted-review PASS WITH CONDITIONS** candidate. The next substantive work is to resolve the remaining C-1…C-5 / evidence-contract conditions and obtain the Owner's O-01 decision and formal acceptance. Do not begin implementation until separately authorized.
