# DEV-REVIEW-022 — DEV-TASK-013/014 Owner-Decision Cross-Document Consistency Review

- Date: 2026-12-12
- Review type: Direct-access coordinating review; **not independent sign-off**
- Verdict: **PASS — documentation consistency scope only**
- Decision authority: DEV-DECISION-PACKAGE-006, Owner-approved 2026-12-12
- Exact reviewed blobs:
  - DEV-DECISION-PACKAGE-006: `438c6f0a5753054a3fe97d01255a298225003c4b`
  - DEV-TASK-013 Design V1: `c47dc2b370b54a7f7c8c7ea708217b0a507aed5e`
  - DEV-TASK-014 Design V1.3: `0457035547eb1eb467f00037e578c51ccef5aefc`

## 1. Review scope

Compared the approved 13-decision package against the current DEV-TASK-013 lifecycle design and DEV-TASK-014 cleanup design. Checked decision ownership, resource scope, authorization semantics, Git preservation, admission/retention separation, cross-task dependencies, stale historical alternatives and authorization boundaries.

This is a document-level consistency review. It is not an independent security review, platform capability test, implementation review, protocol freeze, or proof that current Runner implementations satisfy the design.

## 2. Findings discovered and corrected

### F-1 — P2: stale V1.1 appendix contradicted approved Owner decisions

The V1.3 body and §R recorded the approved SEM relay, opaque online authorization handle, issuer-side atomic consume, human-approval boundary, preservation capability levels, admission throttling and V1 resource scope. However, historical §H still stated that these choices remained open. The V1.1 introduction also said transport/token choices and DEV-TASK-013 decisions had not been selected.

**Correction:** §321 now declares historical unresolved-choice language superseded; §A.4 records the approved token model; §H is explicitly historical and lists the accepted choices; §R remains the authoritative Owner-approved baseline.

### F-2 — P2: stale V1.2 revision status could be read as current status

The V1.2 amendment header still said “not approved” despite the later Owner-approved V1.3 baseline.

**Correction:** the V1.2 header now explicitly identifies that status as historical and superseded by V1.3 §R. V1.2 safety requirements remain applicable unless explicitly superseded.

### F-3 — P2: lifecycle design historical recommendation list could be read as unresolved

DEV-TASK-013 §12 recorded accepted decisions, but its following historical list still contained candidate options and recommendations, including unresolved ownership wording.

**Correction:** the historical list now explicitly states it is decision history only and is superseded by the accepted choices in §12 and DEV-DECISION-PACKAGE-006.

All three findings are closed in the exact reviewed blobs above.

## 3. Decision consistency matrix

| Approved decision | DEV-TASK-013 / V1.3 alignment |
|---|---|
| D13-1 Runner-controlled Repository capability adapter | V1 lifecycle §9; historical alternatives explicitly superseded |
| D13-2 unique branch per Run attempt + explicit handoff | V1 lifecycle §4.1 |
| D13-3 human resolution first for dirty/unknown work | V1 lifecycle §§4.3, 8 |
| D13-4 aggregate execution directory only as container; independently fenced Worktrees | V1 lifecycle §§2, 4; V1.3 resource identity/inventory |
| D13-5 cross-host reconstruction from Git commits and explicit artifacts | V1 lifecycle §12 accepted decision; continuation model |
| D13-6 evidence-driven retention; no fixed TTL authority | V1 lifecycle §§8, 12; V1.3 §§1, 13 |
| D14-1 SEM normal relay, transport-neutral logical contract | V1.3 §§1, 2, 13 |
| D14-2 opaque handle, online issuer lookup/consume; no offline signed fallback | V1.3 §§4, A.4, 13 |
| D14-3 AI-PM issuer transaction as global consume point + Runner durable journal | V1.3 §§A, F, O |
| D14-4 human disposition for business exceptions/protected work; never overrides technical safety | V1.3 §§B, E, 13 |
| D14-5 conservative declared Git preservation capability; unknown means retain | V1.3 §§B, 13 |
| D14-6 disk pressure only admission throttling/reporting; no deletion authority | V1.3 §§1, 13; DEV-TASK-013 §8 |
| D14-7 V1 scope limited to Run Worktrees and Runner execution directories; caches/mirrors excluded | V1.3 §§B, 13; DEV-TASK-013 resource model |

## 4. Cross-task invariants checked

1. AI-PM is the sole business authorization authority; SEM relays; Runner enforces local safety and performs the local operation.
2. SEM release/compensation evidence remains a prerequisite for cleanup eligibility; Run terminality alone is insufficient.
3. Business eligibility, process-empty proof, content preservation, filesystem identity, dependency checks and authorization freshness are conjunctive gates.
4. Dirty, ignored, untracked, unpushed, unclassified or unsupported content is retained or sent to audited human resolution; human approval cannot override technical unknowns.
5. Disk pressure/admission throttling and resource retention/cleanup remain separate state machines.
6. Worktrees are independently identified/fenced; an aggregate execution directory is not a shared writable checkout.
7. Repository caches/mirrors are outside V1 cleanup scope.
8. V1.3 post-consume recovery, generation replacement and hard-link unlink accounting remain subject to the explicit O/P amendment rules and scenarios 48–55.
9. Windows/Linux behavior must preserve equivalent safety outcomes; unsupported platform capabilities fail closed.

## 5. Remaining gates — not closed by this review

- Independent security review of token/authorization, revocation, replay, fencing, filesystem identity, TOCTOU, handle/descriptor escape, hard-link semantics and crash recovery.
- Concrete Windows and Linux capability evidence, including ACL/permission boundaries, handle/descriptor non-escape, directory-relative deletion, durability semantics and hard-link accounting.
- Exact AI-PM/SEM/Runner ownership contract and authoritative evidence for `sem_released_at` (or ratified equivalent).
- Separate implementation Tasks and explicit implementation authorization.
- Platform-specific acceptance and fault-injection tests.

## 6. Authority boundary

**PASS applies only to the exact documentation blobs and cross-document decision consistency listed above.** It does not mean independent review, security certification, implementation readiness, runtime conformance or platform feasibility.

No protocol freeze, API/DB/wire change, code implementation, test execution, host operation, physical cleanup, destructive Git/filesystem operation, merge, release or deployment is authorized by this review.
