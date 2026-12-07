# SEM Runner Data Channel V1 — R3 Independent Source Review

- Review ID: `SEM-RDC-R3-2026-12-07`
- Review date: 2026-12-07
- Repository: [`luqizheng/smark-sem`](https://github.com/luqizheng/smark-sem)
- Target PR: [PR #28 — R2 hardening](https://github.com/luqizheng/smark-sem/pull/28)
- Exact reviewed head: `a62e728b2a810165597a652b5e84898d04159b14`
- PR base: `feat/runner-data-channel-v1` @ `22a363a923d971adcde70854ae37a0d2041ed050` (PR #24)
- Review mode: read-only source and contract inspection through GitHub; no source checkout or local test execution
- Disposition: **CHANGES_REQUIRED — do not merge; R3 is not accepted**

## 1. Executive result

R2 addresses the previously recorded R1 findings in the areas inspected: claim-time session revalidation, session issuance transactionality, queued-release fencing, resource Field validation/retention, database observation constraints and session-revocation administration. Exact-head CI is green.

This review found two remaining concurrency defects in the R2 implementation:

1. **R3-01 — claim/release lock-order inversion can deadlock** (P1).
2. **R3-02 — concurrent resource reports can exceed the configured keep-last-N retention bound** (P2).

The implementation therefore does not pass this review. The two findings require source fixes and exact-head regression tests, followed by another independent review.

This report is a documentation-side technical assessment. It is not a GitHub PR review event, SEM owner approval, protocol freeze, merge authorization or production-security certification.

## 2. Exact-head validation evidence

At the reviewed head:

| Evidence | Result |
|---|---|
| PR #28 | Open / Draft / unmerged |
| PR head | `a62e728b2a810165597a652b5e84898d04159b14` |
| PR base | PR #24 implementation branch at `22a363a923d971adcde70854ae37a0d2041ed050` |
| CI run `47538727335` | SUCCESS |
| Contract validation run `47538727340` | SUCCESS |

The green runs establish that the submitted workflows passed at this exact head. They do not establish absence of concurrency defects, independent review acceptance, owner decisions or wire-freeze readiness.

## 3. Findings

### R3-01 — Claim and release acquire the same rows in opposite order

- Severity: **P1 — concurrency correctness / critical-path availability**
- Affected paths:
  - `crates/sem-infrastructure/src/identity/data_api.rs` — `claim_once`
  - `crates/sem-infrastructure/src/execution_api.rs` — `request_release`

**Evidence**

The claim transaction selects and locks a queued `execution_delivery` row through the `UPDATE ... WHERE delivery_id = (SELECT ... FOR UPDATE SKIP LOCKED)` statement. After that lock is held, it updates the corresponding `execution` row to fill `runner_id` and `binding_epoch`.

The release transaction first locks the `execution` row while reading the current binding/release state. It then updates the matching `execution_delivery` row to retract a queued delivery or set `release_requested_at` on a delivered/receipt-accepted delivery.

**Deadlock interleaving**

1. Transaction A (poll/claim) locks delivery row D.
2. Transaction B (release) locks execution row E.
3. A attempts to update E and waits for B.
4. B attempts to update D and waits for A.

This is a classic lock-order cycle. PostgreSQL must abort one transaction with a deadlock error (normally SQLSTATE `40P01`). The affected API operation can surface as a storage failure rather than completing the intended release/claim ordering. Existing row-locking makes the successful serial outcomes safe, but it does not remove this deadlock window.

**Required correction**

- Establish and document one global lock order for the execution/delivery pair, preferably execution row before delivery row, and apply it consistently to claim and release.
- Preserve the atomic fencing guarantees: if release wins before claim, the queued delivery must remain retracted and unclaimable; if claim wins, release must be delivered exactly once to the bound Runner.
- Add a PostgreSQL integration test that coordinates two independent transactions to force the release-vs-claim overlap. Assert no deadlock response and assert one of the two valid serial outcomes. The existing `poll_concurrent_claim_exactly_once` test covers poll-vs-poll contention, not this cross-path lock-order race.

**Status:** Open; blocks R3 acceptance.

### R3-02 — Resource report keep-last-N is not serialized per Runner

- Severity: **P2 — bounded-retention invariant**
- Affected path: `crates/sem-infrastructure/src/identity/data_api.rs` — `resource_report_endpoint`

**Evidence**

The endpoint inserts a resource report and then prunes rows beyond `state.dispatch.resource_retain` in the same transaction. However, concurrent requests for the same Runner do not first serialize on a Runner-scoped lock.

Under PostgreSQL READ COMMITTED, two concurrent transactions can each insert a row and execute the pruning query while the other transaction's insert is still uncommitted. Each pruning query may therefore see its own row and the same older committed rows, delete the older rows, and leave both new rows after both transactions commit. With configured retention `N=1`, more than one row can remain after the concurrent burst.

This does not falsify the newest-report selection semantics, but it means the advertised keep-last-N storage bound is not a strict concurrency invariant.

**Required correction**

- Serialize insert-and-prune for a Runner (for example, by locking the owning Runner row or taking a transaction-scoped advisory lock keyed by runner_id), or use another design that enforces the bound under concurrent writes.
- Keep the insert and retention decision atomic.
- Add a real-PostgreSQL concurrent resource-report test with retention set to 1 and assert that the committed row count never exceeds the configured bound after all requests complete.

**Status:** Open; should be fixed before claiming retention is strictly bounded.

## 4. Owner decisions and wire-freeze blockers remain open

These are not silently converted into code-review findings, but they prevent the branch from being treated as a frozen protocol:

1. **§14.2 — heartbeat/resource freshness policy:** the draft's high-level §12 wording mentions a suspect band with a resource-capacity condition, while the implementation intentionally admits only the healthy band and fails closed for suspect/stale. The implementation notes disclose this difference; the exact 45s/120s defaults and suspect/stale behavior still require Owner confirmation.
2. **§14.3 — session revocation CLI:** `admin runner revoke-session --session-id --operator --reason` is implemented, but the exact CLI surface remains an Owner decision.
3. **§14.5 — contract validator coverage:** the draft still records the Data Channel error-code validator extension as outstanding.
4. **§14.4 — uncertain/unreachable reconciliation:** remains deliberately outside V1. No automatic reassignment may be inferred from heartbeat timeout, session expiry or uncertain observation.

The Data Channel draft remains **DRAFT / NOT wire-frozen**. PR #28's own description correctly says not to merge before R3.

## 5. Areas reviewed without a new blocking finding

The following R2 changes were inspected and no additional blocking defect was established within this read-only review scope:

- Session issuance keeps challenge consumption, session insertion and issuance audit in one transaction; request-id collision handling distinguishes same-payload replay from different-payload conflict.
- Each claim transaction revalidates session expiry/revocation, Runner status and current key version under row-share locks.
- The claim predicate is applied inside the transaction and includes admission, heartbeat/resource freshness, supervisor state, prompt-size bound and execution binding checks.
- Queued delivery release is represented by terminal retraction; delivered/receipt-accepted release is marked for handoff.
- Resource Field values are validated before storing the original payload.
- Migration 0008 closes the `started` observation exit-column CHECK gap and adds the `data_session.revoked` audit action.
- Session revocation is idempotent and audited; the data-channel gate rejects revoked sessions.

This section is limited to the inspected code paths and is not a blanket security certification.

## 6. Test coverage observations

- `poll_concurrent_claim_exactly_once` tests two concurrent pollers competing for one delivery.
- The inspected tests cover queued retraction and the release/claim state semantics in sequential test flows.
- No test was found that forces a concurrent `request_release` transaction to overlap a `claim_once` transaction on the same execution/delivery pair.
- No test was found that concurrently submits multiple resource reports for the same Runner while asserting the keep-last-N bound.

Both missing cases should be added as regression tests alongside the fixes.

## 7. Review disposition and next gate

**R3 = CHANGES_REQUIRED.**

Before another R3 review:

1. Fix R3-01 with a consistent lock order and a deterministic real-PostgreSQL release-vs-claim concurrency test.
2. Fix R3-02 with per-Runner retention serialization and a concurrent retention test.
3. Re-run the relevant workspace tests and CI; record exact workflow IDs and the new PR head.
4. Re-review the exact new head. Do not carry this review forward automatically after the source changes.
5. Resolve Owner decisions and remaining contract-validator work before any wire-freeze or merge decision.

No source, migration, protocol, Runner, AI-PM, host, credential, deployment, PR state or runtime data was changed by this review.


## 8. Fresh independent re-review addendum — 2026-12-08

- Exact target: [SEM PR #28](https://github.com/luqizheng/smark-sem/pull/28), head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`.
- PR state at inspection: Open / Draft / unmerged; PR head matched the reviewed SHA.
- Exact-head CI run `47859635196`: SUCCESS (Format, Test, Clippy).
- Exact-head SEM Protocol Contract Validation run `47859635294`: SUCCESS.
- Review method: read-only inspection of the exact-head source and PostgreSQL integration-test additions via GitHub; no local checkout or independent local test execution was performed.

### R3-01 — PASS

The claim path now acquires the execution row before the associated execution_delivery row; the release path follows the same execution → delivery order. Candidate selection uses `SKIP LOCKED`, followed by execution-row locking and state revalidation before the delivery mutation.

The real-PostgreSQL regression tests inspected:

- `claim_parks_on_execution_lock_without_holding_delivery_lock`: confirms Claim is blocked by an execution-row barrier and does not hold the delivery row while parked; then validates the release-wins serialization outcome.
- `release_blocks_on_claim_execution_lock_not_delivery`: confirms Claim owns the execution lock, the real release path blocks behind Claim rather than the delivery barrier, and the claim-wins outcome preserves binding epoch and release handoff semantics.

The tests use PostgreSQL lock state and `pg_blocking_pids`/NOWAIT probes as synchronization evidence, not timing-only sleeps.

### R3-02 — PASS

The resource-report transaction locks the owning Runner row before insert and retains that lock through pruning and commit. This gives per-Runner serialization without a global lock.

The real-PostgreSQL regression tests inspected:

- `concurrent_resource_reports_keep_last_n`: eight concurrent reports for one Runner converge to the configured keep-last-1 bound.
- `resource_reports_are_isolated_across_runners`: Runner A is deliberately blocked on its own row lock while Runner B completes independently; both retain their own latest report.

### Final disposition

**R3-01 PASS; R3-02 PASS; R3 independent source review PASS at `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`.**

This supersedes the earlier CHANGES_REQUIRED disposition only for the two R3 concurrency findings at the new exact head. It does not close the separate protocol-owner decisions in §14.2/§14.3, the §14.5 validator-coverage item, or the §14.4 V1 reconciliation boundary. PR #28 remains Draft and unmerged; the protocol remains DRAFT / NOT wire-frozen. This addendum is not a GitHub PR review event, merge authorization, deployment approval or production-security certification.
