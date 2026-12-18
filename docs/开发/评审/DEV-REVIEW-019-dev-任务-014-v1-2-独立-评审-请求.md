# DEV-REVIEW-019 — DEV-TASK-014 V1.2 Independent Review Request

- Date: 2026-12-12
- Review type requested: **Independent architecture, authorization-protocol and data-preservation review**
- Task: [DEV-TASK-014](../tasks/DEV-TASK-014-runner-cleanup-contract-design.md)
- Review target: [Runner Cleanup Authorization and Protocol Design V1.2](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.2.md)
- Exact target blob: `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`
- Prior reviews: [DEV-REVIEW-017](DEV-REVIEW-017-dev-task-014-cleanup-authorization-design-review.md) and [DEV-REVIEW-018](DEV-REVIEW-018-dev-task-014-cleanup-authorization-design-v1-1-second-pass-review.md)
- Review status: **Not pursued per Owner direction (2026-12-12)**. Owner directed direct GitHub access instead of assigning a separate reviewer identity.
- Reviewer requirement if reopened: a genuinely separate reviewer identity/session that did not author V1.2 or coordinate its remediation. The coordinating assistant must not self-issue an independent PASS.
- Current handling: superseded for the present bounded design-verification path by direct-access coordinating reviews DEV-REVIEW-020 and DEV-REVIEW-021. These reviews are not independent sign-off. This request may be reactivated only if the Owner later asks for a separately staffed independent review.

## 1. Purpose and decision requested

Review V1.2 as a proposed safety-critical protocol contract. Determine whether the design now closes DEV-REVIEW-017 findings F-1…F-6 and DEV-REVIEW-018 findings F-7…F-9 without introducing new authorization, concurrency, recovery, content-preservation or platform-feasibility defects.

The reviewer must issue one explicit verdict:

- **PASS** — no unresolved P1/P2 findings; all acceptance criteria below are supported by the design.
- **CHANGES_REQUIRED** — one or more P1/P2 findings remain, or a critical claim is underspecified/unverifiable.
- **INCONCLUSIVE** — evidence or platform semantics needed to decide are unavailable. List the exact missing evidence; do not convert uncertainty into PASS.

P3 observations may be recorded separately and must not conceal a P1/P2 blocker.

## 2. Required review method

1. Independently fetch and read the exact V1.2 blob above. Do not rely solely on this request, prior summaries or the author's explanation.
2. Read DEV-REVIEW-017 and DEV-REVIEW-018, then verify each claimed remediation against V1.2 text and its acceptance scenarios.
3. Trace the full lifecycle end-to-end: eligibility → reservation/issuance → dispatch → claim/fencing → Prepared journal → atomic consume → CleaningIntent → freeze/inventory → deletion → receipt/tombstone → recovery/reconciliation.
4. Challenge every safety invariant with at least one counterexample or race analysis. Distinguish normative requirements from evidence that a platform can enforce them.
5. Review Windows and Linux separately. Identify unsupported filesystem, privilege, handle/descriptor, process-containment and broker configurations that must refuse cleanup.
6. Check interactions between findings; do not review each section in isolation.
7. Record exact section/scenario references, severity, exploit/failure preconditions, consequence and the minimum required correction.
8. Do not change source files, run cleanup, modify hosts, implement protocol code, freeze the protocol, merge, release or deploy. This assignment is read-only review/documentation only.

## 3. Mandatory finding-closure matrix

### F-1 — Atomic authorization consume/revocation ordering (DEV-REVIEW-017)

Verify that:
- AI-PM has one unambiguous atomic linearization point for reservation/consume/revocation.
- Runner persists a generation-bound Prepared record before consume.
- Destructive work cannot begin before successful consume receipt and durable CleaningIntent.
- Post-consume permit scope is exact and bounded; recovery cannot substitute another Runner, Computer, resource generation or Prepared digest.
- Duplicate, delayed, reordered and uncertain messages fail closed without creating a second cleanup execution.

### F-2 — Complete content inventory and preservation (DEV-REVIEW-017)

Verify that:
- Every supported resource class has a complete, explicit descendant/content disposition.
- Nested repositories, ignored/untracked files, submodules/LFS, generated outputs, logs/artifacts, external references, links/reparse points, mounts, hard links and unknown objects are addressed.
- Unknown, inaccessible, unclassified, changing or unprovable content blocks whole-resource deletion.
- Git clean status or repository metadata is not treated as sufficient proof of preservation.

### F-3 — Already-absent proof (DEV-REVIEW-017)

Verify that `already_absent_verified` requires durable evidence tied to the same authorization, resource identity and generation, including a prior CleaningIntent/tombstone. Unexpected absence must lead to refusal/reconciliation, not success.

### F-4 — Quarantine semantics (DEV-REVIEW-017)

Verify that quarantine is explicitly logical-only by default (non-reusable/non-claimable/non-cleanable) and that physical isolation/deletion requires a separate authorization and evidence.

### F-5 — Human decision versus non-overridable safety gates (DEV-REVIEW-017)

Verify that business holds and preservation decisions can be resolved only through audited owner processes and fresh eligibility evaluation, while identity, process, fencing, filesystem, inventory, handle and descriptor uncertainty cannot be overridden by a human approval.

### F-6 — Concurrency, claims, states and recovery (DEV-REVIEW-017)

Verify complete transitions for cancellation, concurrent claims, stale claimants, generation fencing, pre-consume refusal, post-consume failure, Runner loss, restart and reconciliation. Confirm that no timeout or lease expiry alone releases a destructive-operation claim.

### F-7 — Mutation exclusion through destructive execution (DEV-REVIEW-018)

Verify that V1.2 establishes an enforceable resource boundary from final inventory validation through the last destructive operation, not merely a scan followed by recursive deletion. Challenge:
- writer admission closure and execution containment;
- revocation of execution write capability;
- unrelated host processes, user sessions, services and outstanding writable handles;
- helper/broker processes and their journal/claim participation;
- handle/descriptor inheritance, duplication, broker transfer and IPC/SCM_RIGHTS transfer;
- handle-/descriptor-relative deletion and per-entry/parent identity revalidation;
- root absence and parent identity verification.
The reviewer must identify whether each platform's requirements are technically coherent and whether unsupported configurations reliably refuse. Do not assume host-wide handle enumeration is a sufficient substitute.

### F-8 — Hard-link aliases and filesystem boundary (DEV-REVIEW-018)

Verify the per-platform stable object identity and link-count rules, complete in-tree name accounting, final revalidation and refusal behavior. Challenge concurrent alias creation, unavailable/unreliable link counts, network/virtual/overlay filesystems and object types with semantics different from ordinary files. Confirm deletion is limited to directory entries beneath the authorized root and cannot target an external alias/object.

### F-9 — Atomic issuance reservation and claim lifecycle (DEV-REVIEW-018)

Verify that reservation and authorization issuance are one atomic issuer-side operation per `(resource_id, resource_generation)`; concurrent requests cannot create multiple live authorizations. Verify designated claimant identity, monotonic fencing, idempotency, release evidence, Runner-loss handling and reconciliation. Lease expiry alone must never free a reservation when consume state is uncertain.

## 4. Cross-cutting review questions

- Are resource identity, generation, parent identity, filesystem identity and authorization scope consistently bound across every message and durable record?
- Is there any check-then-act gap between eligibility, reservation, claim, consume, freeze, inventory, deletion and receipt?
- Can a crash at every transition be resumed idempotently without widening authority or losing evidence?
- Can stale or duplicated messages cause a second claimant, second deletion, false success or premature reservation release?
- Are all refusal outcomes distinguishable from successful cleanup and from verified prior absence?
- Are the stated Windows/Linux mechanisms precise enough to implement and test, without implying guarantees that ACLs, chmod/chown, process emptiness or file IDs do not provide?
- Are broker/helper handles and all possible writers inside the trust boundary, or is the resource refused?
- Are unsupported platforms/filesystems and uncertain capability detection explicitly fail-closed?
- Are acceptance scenarios 1–47 sufficient, non-contradictory and capable of detecting the claimed failure modes? Identify missing scenarios.
- Do any unresolved Owner decisions make the protocol internally ambiguous or unsafe to freeze?

## 5. Required reviewer deliverable

Create a separate review report containing:
1. Exact reviewed blob SHA and review identity/process qualification.
2. Verdict: PASS / CHANGES_REQUIRED / INCONCLUSIVE.
3. Executive assessment and scope/limitations.
4. Finding table with ID, severity, exact V1.2 section/scenario, evidence, failure mode, impact and required correction.
5. F-1…F-9 closure matrix with **closed / partially closed / open / not assessable** and rationale.
6. Windows and Linux capability assessment, including explicit refusal envelope.
7. Acceptance-scenario coverage assessment and missing adversarial cases.
8. Any new findings and P3 observations.
9. Explicit statement that no implementation, host operation, protocol freeze, merge, release or deployment was performed.

A PASS must not be based on the mere presence of normative wording. It must establish that the proposed contract is internally complete, implementable within its declared trust model, and fail-closed where platform guarantees cannot be established.

## 6. Review boundary and current authority

This request does not authorize implementation, API/database/schema changes, wire-protocol freeze, physical cleanup, host inspection or mutation, merge, release or deployment. DEV-TASK-014 remains **In Review** and authorized for design/documentation only. DEV-TASK-013 remains separately In Review; its proposal is not a ratified runtime contract.

After the review, the Owner must separately decide whether to accept the design and resolve retained Owner decisions. Even a review PASS does not itself freeze the protocol or authorize implementation.


## Closure note — 2026-12-12

The Owner instructed that no separate GitHub reviewer identity was needed and that the repository should be accessed directly. Accordingly, this handoff was not dispatched to an external reviewer. V1.2 was reviewed directly in DEV-REVIEW-020, and V1.3 was verified directly in DEV-REVIEW-021. Both are coordinating-assistant reviews, not independent sign-off. The request is closed as **Not pursued**, not completed as an independent review.
