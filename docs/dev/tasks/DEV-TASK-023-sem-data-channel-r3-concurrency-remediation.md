# DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation

- Task ID: `DEV-TASK-023`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **UPSTREAM PROTOCOL IMPLEMENTATION REMEDIATION + INDEPENDENT VALIDATION**
- Status: **In Review** — R3 remediation and exact-head review are complete; protocol/merge gates remain external and are not implied accepted
- Authorization: **Authorized** — bounded SEM R3 concurrency remediation and validation only; protocol freeze, merge, Runner/AI-PM integration, deployment and release excluded
- Last Updated: `2026-12-09`
- Execution Links: [SEM PR #28](https://github.com/Idevance/sem/pull/28) (Draft / unmerged); [R3 independent review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md)
- Priority: P1 (protocol correctness gate; not a product-severity classification)
- Created: 2026-12-07
- Owning repository: `luqizheng/smark-sem`
- Related PR: [SEM PR #28 — Runner Data Channel V1 R2 hardening](https://github.com/luqizheng/smark-sem/pull/28)
- Related review: [SEM Data Channel V1 R3 Independent Source Review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md)
- Related integration task: [DEV-TASK-022](DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)

## 1. Objective

Resolve the two concurrency findings from the exact-head R3 review of SEM PR #28, add deterministic PostgreSQL regression tests, and produce exact-head evidence for a fresh independent R3 review.

This task is limited to SEM Data Channel correctness. It does not authorize Runner client integration, AI-PM integration, protocol freeze, merge, deployment or release.

## 2. Reviewed baseline

- Repository: `luqizheng/smark-sem`
- PR #28 reviewed head: `a62e728b2a810165597a652b5e84898d04159b14`
- PR #28 base implementation head: `22a363a923d971adcde70854ae37a0d2041ed050`
- Exact-head CI run `47538727335`: SUCCESS
- Exact-head contract validation run `47538727340`: SUCCESS
- Review disposition: **CHANGES_REQUIRED**

The review is an independent documentation-side assessment, not a submitted GitHub review event or SEM Owner decision.

## 3. Required remediation

### R3-01 — Claim/release lock-order inversion

- Severity: **P1**
- Affected paths:
  - `crates/sem-infrastructure/src/identity/data_api.rs` — `claim_once`
  - `crates/sem-infrastructure/src/execution_api.rs` — `request_release`

**Observed defect**

Claim locks `execution_delivery` before updating the associated `execution`. Release locks `execution` before updating the associated `execution_delivery`. Concurrent claim/release on the same pair can form a PostgreSQL deadlock cycle.

**Required outcome**

1. Define one global lock order for the execution/delivery row pair.
2. Make both claim and release paths obey that order without weakening transaction fencing.
3. Preserve the two valid serial outcomes:
   - release wins first: queued delivery is terminally retracted and cannot be claimed;
   - claim wins first: release is handed to the now-bound Runner according to the protocol's release semantics.
4. Ensure transient database deadlock does not become an unhandled normal control-flow outcome; transaction retry may be considered only if it is bounded, safe, and does not duplicate state transitions.

**Required regression test**

A real-PostgreSQL test must coordinate two independent transactions so claim and release overlap on the same execution/delivery pair. It must assert:
- neither request returns an unexpected deadlock/storage failure;
- the final state matches exactly one valid serial outcome;
- no delivery is both claimed and retracted;
- no duplicate binding, release request or audit transition is created.

The test must be deterministic through explicit synchronization barriers/locks rather than timing sleeps.

### R3-02 — Concurrent resource-report retention race

- Severity: **P2**
- Affected path: `crates/sem-infrastructure/src/identity/data_api.rs` — `resource_report_endpoint`

**Observed defect**

Resource report insertion and keep-last-N pruning occur in one transaction, but concurrent submissions for the same Runner are not serialized on a Runner-scoped key. Under READ COMMITTED, concurrent transactions may each prune based on a snapshot that does not include the other's uncommitted insert, leaving more than N rows after both commit.

**Required outcome**

1. Serialize resource report insert-and-prune per Runner (e.g. lock the owning Runner row or use a transaction-scoped advisory lock keyed by runner identity), or provide an equally strong database-enforced design.
2. Keep report insertion and pruning atomic.
3. Avoid global serialization across unrelated Runners.
4. Preserve report ordering and newest-report selection semantics.

**Required regression test**

A real-PostgreSQL concurrent test must:
- configure retention to `N=1`;
- submit multiple reports concurrently for the same Runner;
- synchronize overlap deterministically;
- assert after all transactions complete that the retained row count is no greater than N;
- assert the retained report is the newest according to the protocol's ordering rule.

Add a control case proving reports for distinct Runner identities do not incorrectly interfere.

## 4. Required validation evidence

- New commit SHA and PR #28 head SHA.
- Relevant targeted PostgreSQL tests, including both concurrency regressions.
- Full SEM workspace test/validation results required by repository CI.
- Exact GitHub Actions run IDs and conclusions, all tied to the new head.
- Contract validation result tied to the same head.
- No test may be reported as passed based only on source inspection or mocked/in-memory behavior for these database concurrency properties.

## 5. Independent review exit criteria

R3 may be reconsidered only after:

1. Both findings have explicit code fixes.
2. Both deterministic PostgreSQL regression tests pass.
3. Exact-head CI and contract validation are green.
4. A fresh independent reviewer inspects the new exact PR head and confirms the lock ordering, transaction semantics and retention bound.
5. Review findings are closed with evidence, not merely marked resolved by PR labels.

This task does not itself accept R3 or authorize merge.

## 6. Remaining protocol-owner decisions

Even after R3-01/R3-02 are fixed, the following remain separate gates from the R3 code findings:

- §14.2 heartbeat/resource freshness thresholds and suspect/stale admission semantics.
- §14.3 exact session-revocation CLI contract.
- §14.5 Data Channel error-code contract-validator coverage.
- §14.4 uncertain/unreachable reconciliation remains outside V1 unless separately specified and approved.

No code change in this task may silently decide these protocol-owner questions.

## 7. Scope and authorization boundary

The original task definition was a remediation/acceptance specification and did not itself grant implementation authority. Before implementation, the SEM Owner explicitly authorized the narrowly scoped R3-01/R3-02 source changes and real-PostgreSQL regression tests on the existing SEM PR #28 branch.

That authorization was limited to:
- R3-01 Claim/Release lock-order correction and its PostgreSQL regression coverage.
- R3-02 per-Runner resource-report retention serialization and its PostgreSQL regression coverage.
- Relevant formatting, test, CI and contract-validation work required to verify those changes.
- Ordinary commits/pushes to the existing PR #28 branch.

It did **not** authorize:
- PR merge/close, rebase/force-push, base-branch changes or protocol freeze;
- Linux/Windows Runner client implementation or AI-PM integration;
- Runner enrollment/key issuance, host commands or production data changes;
- deployment, release or production acceptance.

The implementation and independent review are now complete for the two R3 findings. Any downstream integration, protocol-owner decision, merge, deployment or release remains subject to its own explicit authorization and gate.


## 8. R3 remediation and independent review result — 2026-12-08

- Implementation authorization: explicit SEM Owner authorization was given in the project conversation before the client-side implementation run.
- Implemented PR: [smark-sem PR #28](https://github.com/luqizheng/smark-sem/pull/28).
- Exact reviewed head: `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`.
- PR state at review: Open / Draft / unmerged; PR head matched the reviewed SHA.
- Exact-head CI: run `47859635196` — SUCCESS (Format, Test, Clippy).
- Exact-head SEM Protocol Contract Validation: run `47859635294` — SUCCESS.
- Fresh independent source review: **PASS** for R3-01 and R3-02, recorded in the addendum to [SEM Data Channel R3 Independent Source Review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

### R3 dispositions

- **R3-01 PASS:** Claim and Release now follow the execution-row → execution_delivery-row lock order. Deterministic real-PostgreSQL lock-barrier tests cover both valid serialization outcomes and verify lock ownership/blocker relationships.
- **R3-02 PASS:** resource report insert/prune is serialized by the owning Runner row lock; concurrent same-Runner retention and different-Runner isolation tests use real PostgreSQL.
- No blocking R3 implementation finding remains within the reviewed scope.

### Remaining gates / limitations

- PR #28 remains Draft and unmerged. R3 review acceptance is not a merge action.
- G0 remains blocked pending SEM protocol-owner decisions and authoritative contract closure.
- G1's R3 review sub-gate has passed, but the plan's full exit criteria (including SEM-owner-controlled integration/merge and exact gate evidence) are not satisfied merely by this review.
- Data Channel V1 is **not wire-frozen**. Outstanding §14.2 freshness/admission policy, §14.3 revocation CLI decision, §14.5 contract-validator coverage and §14.4 reconciliation boundary remain separate.
- No Runner Data Channel client integration, AI-PM integration, deployment or release is authorized by this task's R3 completion record.

**Task disposition:** R3 remediation and its independent review are complete. Cross-repository integration remains gated; do not promote this result to protocol freeze, merge readiness or production acceptance.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Review** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
