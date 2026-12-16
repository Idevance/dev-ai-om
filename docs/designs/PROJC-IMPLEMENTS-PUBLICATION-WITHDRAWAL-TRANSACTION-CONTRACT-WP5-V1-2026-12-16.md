# ProjC `implements` Publication / Withdrawal Transaction Contract V1 (WP-5)

- Date: 2026-12-16
- Status: **WP-5 DESIGN DRAFT — Owner review pending**
- Governing repository: `Idevance/dev-ai-om`
- Source baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Depends on: Owner-approved D-1…D-5, P-1…P-5; WP-0…WP-3 design contracts.

> Design only. No Rust changes, SQL, transaction implementation, database operations, tests, deployment or PR/merge is authorized.

## 1. Purpose

This contract defines one serialization barrier between:
1. formal publication of a ProjC version containing one or more `implements` relationship revisions; and
2. withdrawal of the exact Product–Project association row referenced by those assertions.

The association row is the shared concurrency object. Publication and withdrawal must lock the same row, in the same global order, and then revalidate mutable eligibility facts before committing.

## 2. Required outcomes

For a given exact association row ID:

- If publication acquires and validates the association lock first, publication may commit. A later withdrawal may commit; derived current coverage then reports `association_inactive`. The historical assertion remains immutable and queryable.
- If withdrawal acquires the lock first and commits, publication waits, observes `withdrawn_at IS NOT NULL`, and fails with a conflict. It must not publish an assertion against the withdrawn association.
- If withdrawal rolls back, publication may proceed after the lock is released and revalidation succeeds.
- Re-link after withdrawal creates a new association row ID. It cannot revive, retarget or satisfy a proposal pinned to the old association ID.
- No outcome rewrites a published ProjC relationship revision or its Product PC target revision.

These are transaction semantics, not timing promises. The lock winner determines the valid serialization order.

## 3. Global lock order

For any transaction that touches both Product–Project association rows and ProjC publication aggregates, the only permitted order is:

```text
1. Exact Product–Project association rows (distinct UUIDs, ascending UUID order)
2. Project advisory lock
3. Existing write-operation / idempotency lock or row
4. ProjC proposal row
5. ProjC approval row
6. Remaining ProjC version / aggregate rows in the existing documented order
7. Audit and outbox writes
```

Rules:
- Never acquire a Project advisory lock, proposal lock, approval lock, or other ProjC aggregate lock and then attempt to acquire an association row lock.
- If a transaction does not touch association rows, it may retain the existing ProjC lock sequence.
- If it might touch an association row, it must enter at step 1 before any lock in steps 2–6.
- For multiple associations, deduplicate IDs and sort by canonical UUID byte order (equivalent to ascending UUID order in PostgreSQL); lock one exact row at a time in that order.
- Do not lock Product rows or Product PC version rows before association rows in this mixed transaction path.
- Lock acquisition timeout/deadlock/serialization failures abort the entire transaction; never continue with a partially acquired association set.

## 4. ProjC publication transaction

### 4.1 Preflight (read-only, no aggregate locks)

1. Authenticate the caller and validate Project visibility.
2. Read the candidate proposal and its immutable member/revision set without locking it, solely to discover the exact `product_project_link_id` values pinned by its `implements` members.
3. For each member, read the persisted `tenant_id`, `project_id`, `target_product_id`, `product_project_link_id`, source revision pin and target Product PC DomainRef/revision pin from the immutable relationship revision.
4. Build the distinct association ID set. Do not derive IDs from a fresh Product/Project pair lookup; use the persisted provenance tuple.
5. If the proposal has no `implements` member, use the existing ProjC publication sequence unchanged.

Preflight results are hints only. No eligibility decision is final until revalidated under lock.

### 4.2 Acquire association barrier

1. Begin the database transaction.
2. Lock every exact association row in sorted UUID order using `SELECT … FOR UPDATE` by association ID.
3. For every locked row, verify:
   - row exists;
   - `tenant_id` matches the ProjC relationship revision;
   - `project_id` matches the publishing Project;
   - `product_id` matches `target_product_id`.
4. Do not reject `withdrawn_at IS NOT NULL` yet. The completed-operation replay check must run first; an already committed publication remains idempotently replayable after a later association withdrawal.
5. If any row is absent or its owner tuple mismatches, abort with `association_changed` / conflict. Do not expose which cross-tenant Product or association exists.

The composite FK from WP-3 makes persisted owner tuple mismatch impossible for valid rows, but the application still verifies the complete tuple as a defense-in-depth invariant.

### 4.3 Continue existing ProjC lock sequence

Only after all association rows are locked:

1. Acquire the existing Project advisory lock.
2. Acquire/replay-check the existing write-operation/idempotency key using its current semantics.
3. If the operation is already `completed`, verify its stored fingerprint against the original committed proposal/version and return the original publication receipt. This replay path must succeed even if the association has since been withdrawn; it does not create a new assertion and must not re-run current eligibility.
4. For a new or non-completed operation, validate that every locked association row still has `withdrawn_at IS NULL`; if not, abort with `association_changed`.
5. Lock the proposal row `FOR UPDATE`.
4. Lock the approval row `FOR UPDATE`.
5. Re-read the proposal's immutable member set and recompute its canonical proposal hash.
6. Prove the final member set and its association ID set exactly equal the preflight set. If changed, abort; do not lock newly discovered association rows out of order. Retry the whole transaction from preflight.
7. Continue the existing ProjC version publication checks and writes.

The publication transaction must not acquire a new association lock after the sorted association-lock phase. Any changed set requires rollback and a fresh sorted-lock attempt.

### 4.4 Final endpoint and publication revalidation

While holding all association locks and the ProjC aggregate locks, revalidate every `implements` member:

- source is the exact Project-owned ProjC `repository_module` object/revision in the publishing Project;
- target is the exact Product-owned PC `feature_module` object/revision identified by the persisted DomainRef;
- the exact target revision is a member of at least one committed published Product PC version for `target_product_id`;
- the Product/Project/link tuple is still the exact active association row locked above;
- the relationship revision content hash matches the canonical serializer including exact `target_ext_revision_id`, `target_product_id` and `product_project_link_id`;
- the proposal's approved member hash still matches the locked proposal snapshot;
- no endpoint or association provenance anchor changed between draft and publication.

Historical published Product PC revisions remain eligible under D-1, even if a newer published revision now exists. The assertion pins the exact historical revision; current coverage may report `target_superseded` under D-5. Do not silently replace the target with latest.

### 4.5 Confirmation timestamp and commit point

- Capture the ProjC version's `confirmed_at` only after all association locks, Project/proposal/approval locks, proposal hash checks and final endpoint revalidation have succeeded.
- The timestamp is captured inside the transaction immediately before the publication writes that establish the immutable published ProjC version membership.
- The formal assertion time for a relationship revision is the `confirmed_at` of the earliest successfully committed published ProjC version whose immutable version-member row pins that exact relationship revision.
- Draft creation time, proposal submission time, approval decision time and transaction start time are not formal assertion time.
- A failed or rolled-back publication creates no formal assertion timestamp.
- Commit publication writes, version membership, audit and outbox atomically under the existing transaction boundary.

## 5. Product–Project link withdrawal transaction

The current source path in `crates/pm-application/src/product.rs` already:
- begins a transaction;
- selects the exact link row by ID `FOR UPDATE`;
- validates TrustedHuman scope and owning Team membership;
- updates `withdrawn_at/withdrawn_by`;
- writes audit and commits.

Required invariant:
- Keep the exact association row lock as the first lock in this operation.
- Do not introduce a Project advisory lock or ProjC aggregate lock after it unless the operation genuinely needs those aggregates; if it does, acquire them only after the association row and follow the global order.
- Keep soft withdrawal. Never physically delete the association row as part of this protocol.
- Re-link remains a separate insert creating a new row ID; it must not update the withdrawn row or reuse its ID.

Withdrawal does not need to mutate ProjC history, proposal membership, or Product PC history. Current coverage is derived after commit.

## 6. Draft creation and proposal preparation

Draft creation is not formal publication, but it must persist the exact association provenance from WP-3:

1. Resolve caller's Project context and visibility.
2. Resolve the Product selector using WP-2 rules.
3. Resolve the exact active association row and exact Product PC target revision.
4. Insert relationship identity and immutable revision with both provenance anchors.
5. Before transaction commit, verify the same association row remains active. Use a row lock or equivalent serialization check for the short draft transaction; if it is withdrawn before the draft commits, abort with `association_changed`.
6. Drafts and proposals may outlive the association, but a later formal publication must fail if the pinned association is inactive.

The implementation must reconcile this short draft path with the global lock order. It must not acquire a Project aggregate lock and then wait for the association row.

Proposal submission/approval must preserve the exact immutable relationship revision pins. It must not refresh Product PC targets or association IDs. If proposal membership is mutable before submission, every path that changes membership and touches association rows must use the same association-first lock order. After submission/approval, member snapshots are immutable.

## 7. Concurrency and deadlock matrix

| Race / ordering | Required serialization | Expected result |
|---|---|---|
| Publication locks association first; withdrawal waits | Same row lock; publication completes first | Publication commits; withdrawal may then commit; coverage becomes `association_inactive` |
| Withdrawal locks association first; publication waits | Same row lock; withdrawal completes first | Publication revalidates withdrawn row and fails conflict |
| Two publications reference same association | Both lock same row before Project/proposal locks | Serialized by association row; subsequent CAS/version checks decide whether second can publish |
| One publication references links A+B; another B+C | Each deduplicates and locks UUID-sorted set | No circular wait from differing association order |
| Two publications reference disjoint links but same Project | Association sets first, then same Project advisory lock | Serialized at Project advisory lock without reverse-order cycle |
| Publication sees proposal membership change after preflight | Re-read set under proposal lock; mismatch aborts and retries from preflight | No late unsorted association lock |
| Withdrawal and re-link race | Withdrawal locks old row; re-link inserts new row | Old assertion remains pinned to old ID; new link is independent |
| Product PC publishes a newer revision while ProjC publication runs | Exact historical membership proof remains valid; latest head can advance independently | Assertion may commit against exact historical revision; coverage reports superseded |
| Product suspend/resume/archive while a new ProjC assertion is being published | **Owner policy unresolved:** WP-1 says Product PC publication requires `normal` and archived history remains readable, but does not decide whether ProjC may newly publish an assertion against an already-published historical target in each state. Define eligibility and the serialization point before implementation. | Do not infer ProjC assertion eligibility from the Product PC publication gate; WP-7 remains blocked until policy is explicit |
| Transaction fails after acquiring some association locks | Entire transaction rolls back; all locks released | No partial assertion |
| A reverse-order path takes Project/proposal lock then association lock | Prohibited; source audit and WP-6 race probe required | Must be removed before implementation readiness |

## 8. Transaction-path inventory and source gaps

Static source inspection at the pinned AI-PM baseline establishes:

| Path | Current behavior | Required WP-5 disposition |
|---|---|---|
| `projc::publish` | Existing order is Project advisory → write-operation → proposal → approval; it does not lock/revalidate Product association rows. `confirmed_at` is currently captured before authorization and before the transaction/locks. | Change to association-first for proposals containing `implements`; revalidate immutable set after proposal lock; move `confirmed_at` capture to the post-lock, post-revalidation point in §4.5 |
| `product::end_product_link` | Exact link row is selected `FOR UPDATE` before TrustedHuman/Team checks and soft-withdrawal update | Retain association row as first lock; preserve soft-delete history |
| Product link creation | Inserts a new active link row under partial unique pair constraint; no existing association row is updated | New ID is independent; ensure it does not acquire Project/ProjC locks before any later association lock |
| ProjC relationship draft creation | Resolves endpoints and writes relationship identity/revision in one transaction; current resolver is not Product-PC typed and does not persist association provenance | Add WP-2 resolver + WP-3 anchors; short draft path must lock/revalidate association before any Project aggregate lock |
| Proposal member mutation/submission | Must be checked against the exact implementation baseline before coding; this draft does not claim all such paths were exhaustively traced | WP-6/WP-7 source audit must enumerate each write path and enforce the global order if it touches association rows |

The baseline source facts are pinned to:
- `crates/pm-application/src/projc/publish.rs` blob `346a2a1ca659ddd5ae4eb838fc66bab82944a114`;
- `crates/pm-application/src/projc/relationship.rs` blob `23bfcda9d696fac01fa10eac6612c01939adee0f`;
- `crates/pm-application/src/product.rs` at `f040e94126f29132b48e8d1fde293a328c12ec42`;
- `migrations/0047_product_link_withdraw.sql` blob `0307fc96b553151bdeb91098cd2f03927f988121`.

This is a focused source review, not proof that every transaction path in the repository has been exhaustively audited. WP-6/WP-7 must perform a repository-wide lock-path inventory before implementation. In addition, the Product lifecycle eligibility ambiguity in §7 must be resolved by an explicit Owner policy, including whether a Product row lock or another serialization barrier is required to prevent a state transition racing the final ProjC publication check.

## 9. Failure mapping and retry policy

- Association missing or owner-tuple mismatched after lock: abort with stable conflict `association_changed`; do not retry automatically because caller intent may now be stale.
- Association withdrawn after a previously completed publication: return the original completed receipt on a same-fingerprint idempotent replay; do not treat historical replay as a new publication attempt. A new/non-completed publication against the withdrawn link fails with `association_changed`.
- Proposal member set differs from preflight: rollback and retry the whole transaction a bounded number of times; if it remains unstable, return `proposal_changed`.
- Existing version/CAS conflict: preserve existing ProjC conflict behavior.
- Deadlock detected / serialization failure / lock timeout: rollback; bounded retry only where existing write-operation semantics guarantee safe replay. Otherwise return retryable `transaction_conflict`.
- Approval missing/invalid or caller not authorized: preserve existing human-only authorization behavior; never downgrade to draft publication.
- Any unexpected DB error: rollback and return generic internal error; do not leak SQL details.

## 10. Required WP-6 test scenarios

1. Publication wins association lock, then withdrawal succeeds; assertion remains immutable and coverage becomes inactive.
2. Withdrawal wins association lock, then publication fails after waiting and revalidation.
3. Publication references multiple associations in opposite proposal order; both transactions lock sorted UUIDs and do not deadlock.
4. Association set changes between preflight and proposal lock; transaction aborts/retries without acquiring a late lock.
5. Draft created, association withdrawn, publication rejected.
6. Draft created, association withdrawn and re-linked with a new ID; old proposal rejected and new assertion requires a new draft.
7. Product PC target revision is historically published but no longer latest; publication allowed and coverage superseded.
8. Product PC target revision is draft-only; publication rejected.
9. Hash mismatch for target revision/Product/link anchor; publication rejected.
10. Existing ProjC publication without `implements` members retains current lock behavior and does not acquire unrelated association locks.
11. Reverse-order transaction path is detected by source audit/test and blocked before implementation readiness.
12. All failed transactions leave no published version membership, no outbox event and no formal assertion timestamp.

## 11. Design boundary and next step

WP-5 defines the intended lock order, validation point, timestamp point, serialization outcomes and required race matrix. It does not prove current source code follows this order, and it does not authorize code or SQL changes.

**Next:** complete WP-6 cross-domain acceptance/test design, then WP-7 independent readiness review. WP-4 and WP-5 remain Owner-review drafts until explicitly approved. Implementation remains separately gated.
