# ProjC `implements` Publication / Withdrawal Transaction Contract V1 (WP-5)

- Date: 2026-12-16
- Status: **OWNER-APPROVED DESIGN ONLY — 2026-12-16; implementation not authorized**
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

For any transaction that touches Product lifecycle state, Product–Project association rows and ProjC publication aggregates, the candidate global order is:

```text
1. Exact Product owner rows (distinct product UUIDs, ascending UUID order)
2. Exact Product–Project association rows (distinct link UUIDs, ascending UUID order)
3. Project advisory lock
4. Existing write-operation / idempotency lock or row
5. ProjC proposal row
6. ProjC approval row
7. Remaining ProjC version / aggregate rows in the existing documented order
8. Audit and outbox writes
```

Why Product rows precede Link rows: the pinned `product::create_product_link` path locks `core.product FOR UPDATE` before inserting into the partial-unique active-link index. Product lifecycle changes and Product membership administration also lock the Product row first. Product→Link is therefore the source-aligned candidate order and lets publication serialize lifecycle eligibility before checking the exact Link. Static source review does **not** prove that a Link-first path deadlocks on the `ON CONFLICT DO NOTHING` index interaction; the exact PostgreSQL blocking behavior must be demonstrated or ruled out by the deterministic integration probe in WP-6.

Rules:
- Never acquire a Product row, Link row, Project advisory lock, proposal lock, approval lock, or other ProjC aggregate lock in an order that reverses the sequence above when the same transaction needs a later resource.
- A transaction that only withdraws an existing Link and never locks a Product row may begin at step 2; it must not add a Product-row lock after locking the Link.
- A transaction that does not touch Product/Link rows may retain the existing ProjC lock sequence.
- If a transaction may touch both Product and Link rows, it must acquire all Product rows first, then all Link rows, before Project advisory / ProjC locks.
- For multiple Products and Links, deduplicate and sort each set independently by canonical UUID byte order; lock one exact row at a time in that order.
- Product PC version rows are not part of this lock sequence; exact published membership/hash proofs are read and validated under their own immutable contract.
- Lock acquisition timeout/deadlock/serialization failures abort the entire transaction; never continue with a partially acquired lock set.

## 4. ProjC publication transaction

### 4.1 Preflight (read-only, no aggregate locks)

1. Authenticate the caller and validate Project visibility.
2. Read the candidate proposal and its immutable member/revision set without locking it, solely to discover the exact `product_project_link_id` values pinned by its `implements` members.
3. For each member, read the persisted `tenant_id`, `project_id`, `target_product_id`, `product_project_link_id`, source revision pin and target Product PC DomainRef/revision pin from the immutable relationship revision.
4. Build the distinct association ID set. Do not derive IDs from a fresh Product/Project pair lookup; use the persisted provenance tuple.
5. If the proposal has no `implements` member, use the existing ProjC publication sequence unchanged.

Preflight results are hints only. No eligibility decision is final until revalidated under lock.

### 4.2 Acquire Product and association barriers

1. Begin the database transaction.
2. Lock every exact Product owner row in sorted Product UUID order using `SELECT … FOR UPDATE`. These locks serialize the publication decision against Product lifecycle changes, Product membership administration and Product–Project link creation.
3. Lock every exact association row in sorted Link UUID order using `SELECT … FOR UPDATE`.
4. For every locked Link row, verify:
   - row exists;
   - `tenant_id` matches the ProjC relationship revision;
   - `project_id` matches the publishing Project;
   - `product_id` matches the relationship's `target_product_id`.
5. Do not reject a withdrawn Link or non-`normal` Product yet. The completed-operation replay check must run first; an already committed publication remains idempotently replayable after later withdrawal or Product lifecycle change.
6. If any owner row, Link row or owner tuple is absent/mismatched, abort with `association_changed` / conflict. Do not expose which cross-tenant Product or association exists.

The WP-3 composite FKs make persisted owner tuple mismatch impossible for valid rows, but the application still verifies the complete tuple as a defense-in-depth invariant.

### 4.3 Continue existing ProjC lock sequence

Only after all Product and Link rows are locked:

1. Acquire the existing Project advisory lock.
2. Acquire/replay-check the existing write-operation/idempotency key using its current semantics.
3. If the operation is already `completed`, verify its stored fingerprint against the original committed proposal/version and return the original publication receipt. This replay path succeeds even if the Link has since been withdrawn or the Product has since changed lifecycle state; it does not create a new assertion and must not re-run current eligibility.
4. For a new or non-completed operation, require every Link row to remain active (`withdrawn_at IS NULL`) and every referenced Product row to be in `normal`; otherwise abort with `association_changed` or `product_not_active`.
5. Lock the proposal row `FOR UPDATE`.
6. Lock the approval row `FOR UPDATE`.
7. Re-read the proposal's immutable member set and recompute its canonical proposal hash.
8. Prove the final member set, Product ID set and Link ID set exactly equal the preflight sets. If changed, abort; do not lock newly discovered Product or Link rows out of order. Retry the whole transaction from preflight.
9. Continue the existing ProjC version publication checks and writes.

The publication transaction must not acquire a new association lock after the sorted association-lock phase. Any changed set requires rollback and a fresh sorted-lock attempt.

### 4.4 Final endpoint and publication revalidation

While holding all Product/Link locks and the ProjC aggregate locks, revalidate every `implements` member:

- source is the exact Project-owned ProjC `repository_module` object/revision in the publishing Project;
- target is the exact Product-owned PC `feature_module` object/revision identified by the persisted DomainRef;
- the exact target revision is a member of at least one committed published Product PC version for `target_product_id`;
- the Product/Project/link tuple is still the exact active association row locked above;
- the relationship revision content hash matches the canonical serializer including exact `target_ext_revision_id`, `target_product_id` and `product_project_link_id`;
- the proposal's approved member hash still matches the locked proposal snapshot;
- no endpoint or association provenance anchor changed between draft and publication.

Historical published Product PC revisions remain eligible under D-1, even if a newer published revision now exists. The assertion pins the exact historical revision; current coverage may report `target_superseded` under D-5. Do not silently replace the target with latest.

### 4.5 Confirmation timestamp and commit point

- Capture the ProjC version's `confirmed_at` only after all Product/Link locks, Project/proposal/approval locks, proposal hash checks and final endpoint revalidation have succeeded. Use PostgreSQL `clock_timestamp()` (not `now()` / `CURRENT_TIMESTAMP`, which are fixed at transaction start) so lock wait time is not backdated.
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
- Keep the exact Link row lock as the first lock in this operation; this withdrawal-only path does not acquire a Product row lock and must not add one after the Link lock.
- Do not introduce a Project advisory lock or ProjC aggregate lock after it unless the operation genuinely needs those aggregates; if it does, acquire them only after the Link row and follow the global order.
- Keep soft withdrawal. Never physically delete the association row as part of this protocol.
- Re-link remains a separate insert creating a new row ID; it must not update the withdrawn row or reuse its ID.

Withdrawal does not need to mutate ProjC history, proposal membership, or Product PC history. Current coverage is derived after commit.

## 6. Draft creation and proposal preparation

Draft creation is not formal publication, but it must persist the exact association provenance from WP-3:

1. Resolve caller's Project context and visibility.
2. Resolve the Product selector using WP-2 rules.
3. Resolve the exact Product and association IDs from the typed context.
4. In the draft transaction, lock the Product row first, then the exact active Link row; revalidate the Product/Project/Link tuple and target revision.
5. Insert relationship identity and immutable revision with both provenance anchors.
6. Before transaction commit, verify the same Link remains active under its held row lock; if it was withdrawn before the lock was acquired, abort with `association_changed`.
7. Drafts and proposals may outlive the association, but a later formal publication must fail if the pinned association is inactive.

The implementation must follow Product→Link order for this short draft path. It must not acquire a Project aggregate lock and then wait for either row.

Proposal submission/approval must preserve the exact immutable relationship revision pins. It must not refresh Product PC targets or association IDs. If proposal membership is mutable before submission, every path that changes membership and touches Product/Link rows must use the same Product→Link lock order before Project advisory/proposal/approval locks. After submission/approval, member snapshots are immutable.

## 7. Concurrency and deadlock matrix

| Race / ordering | Required serialization | Expected result |
|---|---|---|
| Publication locks Product then Link first; withdrawal waits on Link | Product→Link order; withdrawal only holds Link | Publication commits; withdrawal may then commit; coverage becomes `association_inactive` |
| Withdrawal locks Link first; publication holds Product and waits on Link | Withdrawal does not request Product; it commits and releases Link | Publication wakes, sees withdrawn Link and fails conflict |
| Two publications reference same Product/Link | Both lock Product then Link before Project/proposal locks | Serialized by Product/Link rows; subsequent CAS/version checks decide whether second can publish |
| One publication references Products A+B and Links L1+L2; another overlaps B+C / L2+L3 | Each locks sorted Product set first, then sorted Link set | No circular wait from differing member order |
| Two publications reference disjoint links but same Project | Association sets first, then same Project advisory lock | Serialized at Project advisory lock without reverse-order cycle |
| Publication sees proposal membership change after preflight | Re-read set under proposal lock; mismatch aborts and retries from preflight | No late unsorted association lock |
| Withdrawal and re-link race | Withdrawal locks old row; re-link inserts new row | Old assertion remains pinned to old ID; new link is independent |
| Product PC publishes a newer revision while ProjC publication runs | Exact historical membership proof remains valid; latest head can advance independently | Assertion may commit against exact historical revision; coverage reports superseded |
| Product suspend/resume/archive while a new ProjC assertion is being published | Product row is locked before Link and Project/proposal locks; lifecycle transition also locks Product row. | Owner-approved DEC-1: new assertion publication only in `normal`; existing historical assertions remain readable/unchanged after later suspension/archive. |
| Transaction fails after acquiring some association locks | Entire transaction rolls back; all locks released | No partial assertion |
| A reverse-order path takes Project/proposal lock then association lock | Prohibited; source audit and WP-6 race probe required | Must be removed before implementation readiness |

## 8. Transaction-path inventory and source gaps

Static source inspection at the pinned AI-PM baseline establishes:

| Path | Current behavior | Required WP-5 disposition |
|---|---|---|
| `projc::publish` | Existing order is Project advisory → write-operation → proposal → approval; it does not lock/revalidate Product association rows. `confirmed_at` is currently captured before authorization and before the transaction/locks. | Change to Product→Link→Project advisory for proposals containing `implements`; revalidate immutable set after proposal lock; move `confirmed_at` capture to post-lock/post-revalidation `clock_timestamp()` in §4.5 |
| `product::end_product_link` | Exact Link row is selected `FOR UPDATE`; no Product row lock is acquired | Keep this as a Link-only transaction; it must not add a Product lock after Link. Soft-withdrawal history remains. |
| `product::create_product_link` | Locks `core.product FOR UPDATE` before inserting the Link under the partial-unique active-pair index (`ON CONFLICT DO NOTHING`) | Preserve Product→Link as the source-aligned order. Whether the unique-index interaction would block a Link-first publisher is not proven statically; WP-6 must test it against real PostgreSQL. |
| ProjC relationship draft creation | Resolves endpoints and writes relationship identity/revision in one transaction; current resolver is not Product-PC typed and does not persist association provenance | Add WP-2 resolver + WP-3 anchors; short draft path must lock Product then Link and revalidate before any Project aggregate lock |
| `projc::update_proposal_draft` | Locks the proposal row `FOR UPDATE`, normalizes candidate members, then deletes/reinserts `proposal_member`; it currently has no Product/Link lock because the current schema has no provenance anchors | For `implements` members, preflight candidate Product/Link IDs before the transaction; acquire sorted Product→Link locks before proposal `FOR UPDATE`; revalidate the candidate set under the proposal lock. This is a required source change before readiness. |
| `projc::submit/decide/withdraw/expire` | Proposal/approval locks only; they do not mutate Product/Link rows | Preserve current path; no Product/Link locks are needed if immutable member pins remain unchanged. |
| `product::set_product_lifecycle` / `apply_member_change` | Product row `FOR UPDATE` precedes Product status/member changes | Product→Link order is consistent with these Product administration paths. |
| `task_products::add_task_product` / `product::assert_product_active` | Locks Product row before creating a Task–Product link; Run claim path locks Project/Run/Task then Product | No current cycle with ProjC path because ProjC does not acquire Run/Task row locks; include regression coverage for lifecycle serialization. |
| `analysis_report::close_report` | Locks report row and invokes `publish_version` through a separate pool transaction; later withdraws pending proposals in the outer transaction | WP-7 must retain this cross-transaction boundary in the deadlock review; no reverse Product/Link acquisition was found in the inspected path. |

The baseline source facts are pinned to:
- `crates/pm-application/src/projc/publish.rs` blob `346a2a1ca659ddd5ae4eb838fc66bab82944a114`;
- `crates/pm-application/src/projc/relationship.rs` blob `23bfcda9d696fac01fa10eac6612c01939adee0f`;
- `crates/pm-application/src/product.rs` at `f040e94126f29132b48e8d1fde293a328c12ec42`;
- `migrations/0047_product_link_withdraw.sql` blob `0307fc96b553151bdeb91098cd2f03927f988121`.

The source inventory now covers the relevant production entry points found by repository code search at the pinned baseline. It remains a static review: PostgreSQL unique-index wait behavior and the complete mixed-transaction graph still require deterministic integration evidence. WP-7 must finish that evidence review before implementation readiness. In addition, DEC-1…DEC-3 were accepted by the Owner on 2026-12-16; the Product→Link candidate lock order, `normal`-only new assertion eligibility, and completed-replay receipt semantics are now approved design policy. WP-6 PostgreSQL evidence remains mandatory.

## 9. Failure mapping and retry policy

- Association missing or owner-tuple mismatched after lock: abort with stable conflict `association_changed`; do not retry automatically because caller intent may now be stale.
- Association withdrawn after a previously completed publication: return the original completed receipt on a same-fingerprint idempotent replay; do not treat historical replay as a new publication attempt. A new/non-completed publication against the withdrawn link fails with `association_changed`.
- Proposal member set differs from preflight: rollback and retry the whole transaction a bounded number of times; if it remains unstable, return `proposal_changed`.
- Existing version/CAS conflict: preserve existing ProjC conflict behavior.
- Deadlock detected / serialization failure / lock timeout: rollback; bounded retry only where existing write-operation semantics guarantee safe replay. Otherwise return retryable `transaction_conflict`.
- Approval missing/invalid or caller not authorized: preserve existing human-only authorization behavior; never downgrade to draft publication.
- Any unexpected DB error: rollback and return generic internal error; do not leak SQL details.

## 10. Required WP-6 test scenarios

1. Publication wins Product→Link locks, then withdrawal succeeds; assertion remains immutable and coverage becomes inactive.
2. Withdrawal wins Link lock, then publication waits and fails after Link revalidation.
3. Product link creation and ProjC publication for the same Product/Project pair race; deterministic PostgreSQL evidence must establish whether the partial-unique-index interaction blocks or creates a wait cycle (CON-13); static design does not claim this is already proven.
4. Product lifecycle transition and ProjC publication race; Product row lock serializes final eligibility check against status change.
5. Publication references multiple Products/Links in opposite proposal order; both transactions lock sorted Product IDs then sorted Link IDs and do not deadlock.
6. Product/Link set changes between preflight and proposal lock; transaction aborts/retries without acquiring a late lock.
7. Draft created, Link withdrawn, publication rejected.
8. Draft created, Link withdrawn and re-linked with a new ID; old proposal rejected and new assertion requires a new draft.
9. Product PC target revision is historically published but no longer latest; publication allowed and coverage superseded.
10. Product PC target revision is draft-only; publication rejected.
11. Hash mismatch for target revision/Product/Link anchor; publication rejected.
12. Existing ProjC publication without `implements` members retains current lock behavior and does not acquire unrelated Product/Link locks.
13. Reverse-order transaction path is detected by source audit/test and blocked before implementation readiness.
14. All failed transactions leave no published version membership, no outbox event and no formal assertion timestamp.

## 11. Design boundary and next step

WP-5 defines the intended lock order, validation point, timestamp point, serialization outcomes and required race matrix. It does not prove current source code follows this order, and it does not authorize code or SQL changes.

**Next:** execute the separately authorized WP-6 verification plan only after test implementation/execution authorization; then update WP-7 with retained evidence. WP-4/5/6 are now Owner-approved design-only baselines. Implementation remains separately gated.


## 12. Owner decision disposition (2026-12-16)

The Owner accepted all three WP-7 recommendations:

- **DEC-1 accepted:** a new `implements` assertion may be formally published only while the target Product is `normal`, checked under the Product row lock. `suspended`, `resuming` and `archived` reject new assertions. Later lifecycle changes do not rewrite or invalidate historical published assertions and do not automatically withdraw the Product–Project Link.
- **DEC-2 accepted:** global mixed-transaction order is Product rows (sorted) → Link rows (sorted) → Project advisory → write-operation/idempotency → proposal → approval → remaining aggregates/audit/outbox. Link withdrawal remains Link-only. Proposal draft member edits preflight and lock Product→Link before proposal `FOR UPDATE`.
- **DEC-3 accepted:** same-fingerprint replay of a completed publication returns its original committed receipt even after later Link withdrawal or Product lifecycle change; it creates no new assertion and does not re-evaluate current eligibility. New/non-completed publication still checks current eligibility.

This section records acceptance of DEC-1…DEC-3. The subsequent §13 Owner approval supersedes its earlier limited scope and approves WP-5 as part of the complete WP-4…WP-6 design package. Deterministic PostgreSQL tests remain mandatory; no code, schema, migration, test implementation, deployment or merge is authorized.


## 13. Owner approval (2026-12-16)

The Owner approves WP-5 as the V1 transaction design baseline, including the accepted DEC-1…DEC-3 policies, sorted Product→Link→Project advisory→write-operation→proposal→approval lock order, Link-only withdrawal, proposal-member preflight/revalidation, completed-operation replay semantics, final endpoint/hash checks, and post-lock `clock_timestamp()` capture.

This approval accepts the intended design, not its implementation correctness. The PostgreSQL partial-unique-index interaction and complete mixed-transaction lock graph remain unproven until the deterministic WP-6 tests produce retained evidence. Approval does not authorize Rust/SQL/DDL/migration changes, test implementation or execution, deployment, PR creation or merge.
