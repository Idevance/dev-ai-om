# DEV-REVIEW-140 — Product-owned WorkPackage 独立评审报告 V0.12

- Review date: 2026-12-25
- Candidate: `docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.12.md`
- Candidate blob: `c214f4e400db74ab8a655b80d8ef28af5a2b1c32`
- Governance review-request baseline: `Idevance/dev-ai-om/main`; request blob before result registration: `b0738ba8ff93f54aeabf1ee9a720954dc4c1ecb9`
- Source repository: `Idevance/ai-pm`
- Rechecked default-branch HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`
- Inspected source blobs:
  - `crates/pm-application/src/task_products.rs`: `53fd8e692b68f4ad82268a93c37f976ce55e1eed`
  - `migrations/0045_task_product_acceptance.sql`: `af81384aafefc535100a2af85184b13d2adba40c`
  - `migrations/0042_task_revision.sql`: `024ad98e84e77540c31d4a52554d6c9ddf64f228`
- Review mode: read-only targeted independent review.

## 1. Verdict

**NEEDS REVISION** — Critical 0 / Major 1 / Minor 2 / Observation 0.

V0.12 correctly records the Owner's O-01 Option A decision as a normative business rule in §§6 and 15. However, the target persistence contract does not yet fully encode that rule, and the existing application gate does not enforce it. Candidate and review-request metadata also retain stale V0.11 / undecided-O-01 statements.

## 2. Findings

### M-01 — Revision-bound acceptance is not fully specified in target persistence and is not enforced by current completion gate

**Candidate evidence**

- V0.12 §3 row `delivery.task_product_acceptance` classifies it as owner-scoped acceptance with nullable Project provenance, but does not specify that every new formal acceptance must reference a non-null exact Task Revision.
- V0.12 §6 requires exact Task Revision binding and says older-revision acceptance cannot satisfy the current gate. §15 repeats the Owner decision.
- V0.12 §7 preserves legacy acceptance rows and correctly prohibits fabricated revision identities, but does not define a complete target constraint/compatibility rule separating legacy null-revision rows from new formal acceptance writes.

**Pinned source evidence**

- `migrations/0045_task_product_acceptance.sql` defines `task_revision_id uuid` as nullable and does not declare a FK from that column to `delivery.task_revision`.
- `migrations/0042_task_revision.sql` defines `delivery.task.current_task_revision_id` as the current Revision pointer and defines immutable Task Revision rows.
- `crates/pm-application/src/task_products.rs::acceptance_gate` selects the latest acceptance per active Product ordered by `created_at DESC, id DESC`, then checks only whether its `result` is `approved`. It does not compare the acceptance's `task_revision_id` to the Task's `current_task_revision_id`.
- The same file's `record_product_acceptance` accepts `ProductAcceptanceInput.task_revision_id: Option<Uuid>` and inserts it as supplied; therefore the current write path permits a null revision reference.

**Required V0.13 design correction**

1. Specify that every new formal Product Acceptance must carry the exact current `task_revision_id`; null is not valid for a new acceptance once revision-bound acceptance is active.
2. Specify tenant-safe, same-Task referential integrity from acceptance to Task Revision (including the exact FK/unique anchor needed to prevent cross-Task or cross-tenant revision binding).
3. Define the gate predicate explicitly: an `approved` acceptance satisfies a required Product only when its `task_revision_id = task.current_task_revision_id`; otherwise that Product remains unsatisfied.
4. Preserve historical rows without inventing Revision IDs. Explicitly define their legacy classification and whether they can ever satisfy a gate (they must not satisfy a current-revision gate without a trustworthy exact revision reference).
5. Require the write transaction to verify the supplied Revision is the Task's current Revision at decision time, with concurrency behavior addressed under C-3. Do not implement this in ai-pm during this documentation review.

### m-01 — Candidate remediation metadata still says O-01 was returned to Owner

V0.12 header says the remediation input is “V0.11 O-01 returned to Owner”; §2 still says O-01 is OPEN / Owner decision required. These statements conflict with V0.12 §§6 and 15, which correctly record Option A as approved. Update the metadata and historical disposition table so they distinguish the historical state at V0.11 from the current V0.12 decision.

### m-02 — Review request header still identifies V0.11 as current

The review-request file header still names V0.11 as Current Candidate and says V0.11 review completed PASS WITH CONDITIONS, while its appended §21 requests a V0.12 review. This is internally ambiguous for future reviewers. Update the header/current status to V0.12 and retain the V0.11 result only as historical record.

## 3. O-01 disposition

**DECIDED — Option A approved by Owner.** The business policy itself is accepted as a review input. The remaining M-01 is a technical contract/conformance gap, not a request to reopen the Owner decision.

## 4. Inherited conditions

- C-1 complete physical schema, route, handler and consumer census: **OPEN**.
- C-2 authorization matrix and negative tests: **OPEN**.
- C-3 global concurrency/lock census and race tests: **OPEN**.
- C-4 expand/contract, backfill, parity, rollback and rollout evidence: **OPEN**.
- C-5 Product Git projection: **OPEN**.
- Evidence Contract Drift: **OPEN**.
- O-02 compatibility/cutover: **OPEN**.
- Authenticated actor identity mismatch remains an implementation conformance gate.
- V0.11's PASS WITH CONDITIONS applies only to V0.11; it is not inherited by V0.12.

## 5. Scope and non-actions

This was a targeted review of V0.12's O-01 incorporation and directly relevant source paths, not an exhaustive C-1…C-5 review. The ai-pm default-branch HEAD was rechecked as `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; it matches the source baseline inherited by V0.12.

No ai-pm source, SQL/DDL, migration, API, test, PR, merge, release or deployment was changed or initiated. No Owner Acceptance or implementation authorization is granted.

## 6. Recommended next step

Prepare V0.13 documentation-only remediation for M-01 and the two metadata findings, then request a fresh targeted independent review. Continue C-1…C-5 and Evidence Contract Drift work separately; do not treat this review as closure of those conditions.
