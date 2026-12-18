# DEV-PLAN-007 — Runner Cleanup Implementation Decomposition

- Date: 2026-12-12
- Parent: DEV-TASK-013 / DEV-TASK-014
- Baseline: DEV-TASK-014 V1.3, DEV-DECISION-PACKAGE-006 and Owner-approved DEV-DECISION-PACKAGE-007
- Status: **Proposed plan · Not an execution authorization**
- Authorization: **Not Authorized** for implementation, protocol freeze, live-host tests, filesystem mutation, physical cleanup, merge, release or deployment.
- Evidence input: [DEV-TASK-014 platform capability gap assessment](../reports/DEV-TASK-014-platform-capability-gap-assessment-2026-12-12.md)

## 1. Purpose
**Current WS-0 evidence:** [WS-0 interim source reconciliation](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md), [DEV-REVIEW-023](../reviews/DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md) and the [component evidence matrix](./DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md). One Idevance Owner makes the unified contract decision; five component boundaries remain evidence dimensions, not five human approvals.


Translate the accepted cleanup design into bounded engineering workstreams, prerequisites, deliverables and stop conditions. Current Windows and Linux implementations do not demonstrate the complete V1.3 capability. This is capability construction and evidence production, not a routine cleanup rollout.

Unsupported or unprovable cases remain fail-closed. This plan does not assert that either platform can meet every requirement without design changes.

## 2. Governing decisions and invariants

1. AI-PM is the sole business authorization issuer; SEM is the normal transport relay; Runner performs local enforcement.
2. V1 uses an opaque authorization handle with online issuer lookup and atomic consume. Issuer unavailability means no new destructive operation.
3. AI-PM issuer-side transaction is the global consume linearization point, paired with Runner's durable Prepared/consume journal.
4. Routine technically eligible cleanup does not require universal human approval. Audited human disposition is required for business exceptions/protected-work decisions. Human approval cannot override technical uncertainty or failed proof.
5. Git preservation uses conservative declared capability levels. Unsupported or unknown content is retained.
6. Disk pressure permits non-destructive admission throttling, capacity reporting and alerts only. It never authorizes deletion or weakened gates.
7. V1 scope is Run Worktrees and Runner execution directories. Repository caches and mirrors are excluded.
8. Cleanup is bound to exact resource identity/generation, exclusive reservation and claim fencing, mutation exclusion, handle/descriptor non-escape, hard-link accounting and durable partial-operation recovery.
9. Any uncertainty, unsupported filesystem behavior, incomplete inventory or unverifiable boundary causes refusal and reconciliation, not best-effort deletion.

## 3. Workstream decomposition

### WS-0 — Contract and evidence baseline

**Purpose:** Convert V1.3/V1.3.1 and Owner-approved OR-01…OR-09 into a traceable, implementation-neutral conformance matrix and submit one unified cross-repository contract to the Idevance Owner for confirmation.

**Deliverables**
- Requirement-to-owner matrix for AI-PM, SEM, Windows Runner and Linux Runner.
- Canonical resource identity/generation fields and lifecycle vocabulary, reconciled with DEV-TASK-013.
- Message/event inventory, failure outcomes and audit-correlation requirements.
- Normative requirements mapped to acceptance scenarios 1–55 and additional platform-specific scenarios.
- Reconcile canonical resource identity/generation, typed epochs, SEM release-completion evidence, platform process-empty proofs, cleanup message/event family, identifier ownership, event ordering and legacy ledger disposition against DEV-DECISION-PACKAGE-007.
- Consolidate exact source, implementation, test and platform-capability evidence for AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git; these are technical boundaries, not separate human approval roles.\n- Record one unified Owner disposition against the exact contract revision; optional independent LLM reviews are advisory evidence only.

**Exit gate:** Every invariant maps to one authority, enforcing component and observable proof; component evidence and cross-boundary conflicts are reconciled; the exact unified contract is submitted to and confirmed by the single Owner. This does not freeze a protocol.

### WS-1 — AI-PM authorization authority and reservation ledger

**Purpose:** Implement the business-side source of truth only after the exact contract is ratified.

**Deliverables**
- Resource identity/generation model and transactional uniqueness constraints.
- Atomic reservation during authorization issuance; no check-then-insert.
- Opaque handle lookup, scope validation, expiry/revocation and atomic consume.
- Durable reservation/claim lifecycle, monotonic fencing and evidence-based terminalization.
- Protected-work/business-hold disposition and audit trail.
- Reconciliation states for issuer/Runner uncertainty; lease expiry alone never frees a reservation.

**Dependencies:** WS-0; DEV-TASK-013 resource/Worktree lifecycle; approved SEM release-evidence contract.

**Stop conditions:** Unstable identity/generation; no transactional duplicate prevention; no authoritative online consume; ambiguous state auto-released.

### WS-2 — SEM relay and release-evidence contract

**Purpose:** Preserve issuer identity and authorization state while relaying requests and reporting authoritative execution release.

**Deliverables**
- Transport-neutral logical contract with SEM as normal relay.
- Correlation of issuer, authorization handle, resource generation, Runner/Computer and cleanup attempt.
- Authoritative release/compensation evidence, source of truth, ordering and idempotency.
- Retry, duplicate delivery, timeout and unavailable-service semantics.
- Explicit distinction between transport acknowledgement and actual execution release.

**Dependencies:** WS-0 and WS-1 contract ownership.

**Stop conditions:** SEM cannot prove release/compensation; relay loses issuer identity; transport acknowledgement is treated as execution release.

### WS-3 — Windows Runner enforcement

**Purpose:** Build a Windows-specific resource boundary and cleanup mechanism that proves V1.3 invariants.

**Deliverables**
- Exact resource identity/generation binding and durable cleanup journal.
- Per-resource security boundary and writer-admission closure.
- Process/helper/broker/writable-handle containment; prove no handle inheritance, duplication, transfer or external writable-handle escape.
- Reparse-point and path-substitution protections.
- Stable file identity and hard-link inventory/link-count validation.
- Handle-relative/no-follow traversal and deletion with per-entry identity checks.
- Manifest regeneration while frozen; durable per-entry unlink intent/completion and crash recovery.
- Refusal for unsupported filesystems, identity semantics or boundary proofs.

**Dependencies:** WS-0, WS-1, WS-2; Windows capability design review before implementation.

**Known starting point:** Windows Runner PR #12 is open/unmerged and provides partial lexical path/rollback improvements only. It is not evidence of V1.3 compliance.

### WS-4 — Linux Runner enforcement

**Purpose:** Build a Linux-specific Worktree/execution-directory boundary. Do not conflate cgroup process cleanup with filesystem cleanup.

**Deliverables**
- Exact resource identity/generation binding and durable cleanup journal.
- Dedicated filesystem access boundary, mount-boundary handling and writer-admission closure.
- Process/helper/broker containment and descriptor non-escape proof, including inherited, duplicated and IPC/SCM_RIGHTS-transferred descriptors.
- Descriptor-relative/no-follow traversal and deletion; inode/device identity revalidation.
- Hard-link inventory/link-count validation and journaled unlink accounting.
- Manifest regeneration while frozen and crash-safe partial-cleanup recovery.
- Refusal for unsupported filesystems, mount arrangements or identity semantics.

**Dependencies:** WS-0, WS-1, WS-2; Linux capability design review before implementation.

**Known starting point:** Existing cgroup v2 containment and process-population checks prove process containment only, not Worktree or execution-directory cleanup safety.

### WS-5 — Content inventory and Git preservation

**Purpose:** Ensure cleanup cannot destroy unaccepted or protected work.

**Deliverables**
- Resource-kind-specific manifest schema and completeness proof.
- Coverage of tracked/staged, untracked/ignored, nested repositories, submodules, LFS, local unpushed commits, remote divergence, base/branch lineage, external artifacts and business holds.
- Declared preservation capability levels with conservative downgrade/refusal rules.
- Evidence freshness, manifest digest, mutation detection and final revalidation.
- Cross-platform fixtures for files, links, nested repositories, inaccessible entries and changing trees.

**Dependencies:** WS-0 and DEV-TASK-013 lifecycle/Worktree decisions; platform enforcement supplied by WS-3/WS-4.

**Stop condition:** Any content class cannot be inventoried or preserved reliably; retain the whole resource.

### WS-6 — Cross-platform conformance, fault injection and recovery

**Purpose:** Prove the integrated lifecycle, not merely helper-level behavior.

**Deliverables**
- Shared protocol/state-machine conformance suite.
- Windows and Linux acceptance suites.
- Deterministic race tests for issuance/reservation, claim fencing, consume/revoke, process exit, writer admission, manifest freeze, handle/descriptor escape, hard-link aliasing and concurrent mutation.
- Crash injection at every durable journal boundary, including each per-entry unlink.
- Duplicate/reordered/lost SEM messages, issuer outage, Runner restart, stale generation and reconciliation tests.
- Negative tests proving fail-closed behavior for unsupported capabilities and incomplete evidence.
- Exact commit, OS/filesystem configuration, command, raw result and artifact checksum for every result.

**Dependencies:** WS-1 through WS-5. Tests target exact reviewed commits. No live user data or production workspace without separate explicit environment authorization.

### WS-7 — Independent security review and capability sign-off

**Purpose:** Obtain review genuinely separate from the design author/coordinator.

**Deliverables**
- Independent threat-model review of issuer, relay, Runner boundary and filesystem deletion.
- Windows/Linux capability evidence review, including adversarial handle/descriptor and hard-link cases.
- Review of journal durability, recovery, identity/generation transitions and audit completeness.
- Findings with severity, exact commit/blob references, remediation and retest evidence.

**Dependencies:** WS-6 evidence package and exact candidate commits.

**Exit gate:** No unresolved P0/P1/P2 security finding; explicit platform-by-platform capability disposition; reviewer identity and reviewed commit set recorded. Coordinating self-review is not a substitute.

## 4. Dependency order

1. WS-0: contract/evidence matrix and resource identity reconciliation.
2. WS-1 and WS-2: issuer/reservation and SEM relay/release contracts. Their designs may proceed in parallel after WS-0, but shared fields and event ordering must be reconciled before implementation.
3. WS-5: content inventory and preservation contract, in parallel with WS-1/WS-2 design.
4. WS-3 and WS-4: platform enforcement designs. Implementation starts only after WS-0 through WS-5 contracts are approved and platform feasibility review passes.
5. WS-6: integrated conformance and fault-injection evidence.
6. WS-7: independent security review against exact candidate commits and evidence.
7. Only after all gates pass may a separate Owner decision consider protocol freeze, implementation completion, merge, release or deployment.

WS-3 and WS-4 may proceed in parallel only after shared contracts and preservation rules stabilize. Neither platform's success is evidence for the other.

## 5. Registered execution Tasks — Proposed / Not Authorized

Following the Owner's explicit request on 2026-12-12, WS-0…WS-7 have been registered as DEV-TASK records. Registration establishes traceable work contracts only. DEV-TASK-056 is In Review for Owner Task acceptance (the unified WS-0 logical contract is Owner-confirmed — V0.2 with conditions C-1…C-5 as implemented by the exact V0.3 blob `e16dd376`); DEV-TASK-057…063 remain Proposed / Not Authorized. No Agent has been assigned or dispatched.

| Workstream | Task | Scope | Suggested accountable component |
|---|---|---|---|
| WS-0 | [DEV-TASK-056](../tasks/DEV-TASK-056-ws0-contract-ratification-closeout.md) | Component evidence reconciliation and one unified Owner confirmation | Idevance Owner; assistant coordinates evidence |
| WS-1 | [DEV-TASK-057](../tasks/DEV-TASK-057-ws1-ai-pm-cleanup-authorization-authority.md) | Resource identity, reservation, authorization, consume and audit | ai-pm |
| WS-2 | [DEV-TASK-058](../tasks/DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md) | Opaque relay and release-completion evidence | sem |
| WS-3 | [DEV-TASK-059](../tasks/DEV-TASK-059-ws3-windows-runner-cleanup-enforcement.md) | Windows resource boundary and cleanup journal | window-runner |
| WS-4 | [DEV-TASK-060](../tasks/DEV-TASK-060-ws4-linux-runner-cleanup-enforcement.md) | Linux resource boundary and cleanup journal | linux-runner |
| WS-5 | [DEV-TASK-061](../tasks/DEV-TASK-061-ws5-content-inventory-git-preservation.md) | Content manifest and Git preservation capability | Cross-repository / AI-PM Git capability |
| WS-6 | [DEV-TASK-062](../tasks/DEV-TASK-062-ws6-cross-platform-conformance-fault-injection.md) | Shared conformance and fault-injection suite | Cross-repository test harness |
| WS-7 | [DEV-TASK-063](../tasks/DEV-TASK-063-ws7-independent-security-review-capability-signoff.md) | Independent security review and platform capability sign-off | Separate reviewer without implementation ownership |

Task records, not this plan, are the canonical execution contracts. Their registration does not authorize Agent assignment/dispatch, code changes, schema/API changes, tests, host operations, filesystem mutation, physical cleanup, protocol freeze, merge, release or deployment. Each requires its own explicit authorization and prerequisites.

Task registration does not activate implementation. Each downstream workstream requires explicit Owner activation and any applicable schema, environment, destructive-test, merge/release/deployment authorization.

## 6. Global acceptance gates

- **G1 Contract:** exact resource identity/generation, authorization lifecycle, SEM release proof and event ordering are confirmed by the single Owner against component evidence.
- **G2 Preservation:** full content inventory and protected-work disposition are complete for the resource kind.
- **G3 Isolation:** no unaccounted writer, process, helper, broker, handle or descriptor can mutate the resource during final validation/deletion.
- **G4 Filesystem safety:** traversal/deletion is no-follow and identity-bound; hard-link aliases and mount/reparse boundaries are accounted for.
- **G5 Durability:** reservation, claim, Prepared/Consumed/CleaningIntent and per-entry unlink journal survive crash/restart with deterministic reconciliation.
- **G6 Concurrency:** races, duplicate messages, stale generations and competing claimants are deterministically fenced.
- **G7 Evidence:** exact-head platform tests and fault-injection results are reproducible and archived.
- **G8 Independent review:** a genuinely separate security reviewer accepts the exact implementation and evidence set.
- **G9 Owner authorization:** protocol freeze, merge, release and deployment are separately and explicitly authorized.

A failed or unknown gate means retain the resource and report the precise reason. There is no emergency-delete bypass.

## 7. Current disposition

- V1.3 is the Owner-approved design direction; the exact V1.3.1 bounded amendment was Owner-approved on 2026-12-12 against blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`. Neither is a frozen wire/API/database protocol.
- Current Windows/Linux capability assessment: **V1.3 cleanup NOT DEMONSTRATED**.
- R-2's separate non-destructive evidence requirements are tracked in [DEV-PLAN-007-R2 Windows/Linux Platform Capability Evidence Plan](./DEV-PLAN-007-R2-windows-linux-platform-capability-evidence-plan.md); this plan does not authorize probes, host operations or tests.
- Windows PR #12 remains open/unmerged and partial.
- Linux cgroup cleanup is not filesystem cleanup.
- AI-PM reclamation is metadata-only and requires contract reconciliation before it can authorize physical work.
- DEV-TASK-056 current-source refresh maps OR-01…OR-09 against exact AI-PM/SEM/Windows/Linux/Repository-Git source revisions. OR-03 callback/completion remains draft-only; OR-01/02/05/06/07 cleanup foundations are absent or partial; OR-04 process-empty is partial; OR-08 legacy candidate staging still includes `repository_mirror`; OR-09 legacy ledgers remain non-authoritative for V1 resource identity.
- This plan authorizes documentation/planning only. It does not authorize implementation, code changes, test execution, host operations, physical cleanup, protocol freeze, merge, release or deployment.

## 8. Change control

Any change to resource scope, authorization authority, SEM release proof, preservation levels, fail-closed rules or platform capability claims must be recorded as an explicit design decision and reviewed against DEV-TASK-013/014. Do not weaken a gate to accommodate a platform limitation. If a platform cannot prove a required property, mark that capability unsupported and retain the resource.


## 9. WS-0 execution result — 2026-12-12

[WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](./DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md) was created at commit `d90e304e1596237c9962f34f72398d3476ddb5d0`.

Disposition (as of 2026-12-12; superseded by §10): **Evidence mapping in progress; unified Owner confirmation pending**. The identity register, lifecycle crosswalk, message/event inventory and component-to-proof matrix are recorded against exact source blobs from AI-PM, SEM, Windows Runner and Linux Runner.

Critical discrepancy: AI-PM's current `sem_released_at` is set after the Platform release request returns `Ok` or `NotFound`; its migration comment describes Platform confirmation of release to SEM. It is not authoritative proof that SEM has completed a bound execution release, and it is not proof that a Runner cleanup resource is safe to delete. The SEM draft separately models `execution.release_status` and `execution.unbound_release_applied`. The exact OR-03 release-completion predicate must be implemented and evidenced before release completion can gate cleanup eligibility; legacy `sem_released_at` remains request disposition only.

Other unresolved evidence items include the OR-03 implementation, Git internal-state/topology coverage (DEV-REVIEW-023 R-1), Windows/Linux platform capability proof (R-2), and the bounded contract amendments R-3…R-16.

No code, schema, tests, host operations, physical cleanup or protocol freeze occurred. WS-1/WS-2 remain contract analysis only; WS-3/WS-4 implementation remains blocked.

## 10. WS-0 contract confirmation — 2026-12-13

The Owner confirmed [WS-0 Unified Cross-Repository Logical Contract V0.2](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md) (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`, blob `b355709406893c0fbb660725bf14de9729b74c3f`) as the unified WS-0 logical contract baseline, with conditions C-1…C-5. Review chain: DEV-REVIEW-024 CHANGES_REQUIRED on V0.1 → Owner ACCEPT WITH CHANGES → V0.2 → DEV-REVIEW-025 PASS WITH FOLLOW-UP → Owner ACCEPT with conditions. Record: [DEV-DECISION-PACKAGE-007 §6](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md).

Disposition update: **Unified logical contract Owner-confirmed (with conditions); DEV-TASK-056 In Review for Owner Task acceptance; not a protocol freeze.** The gates retained in V0.2 §10 remain open, including OR-03 release-completion evidence, R-1 Git preservation and R-2 platform capability. FU-1…FU-5 textual fixes and their re-review are due before any WS-1/WS-2 implementation authorization. This confirmation authorizes no implementation, migration, test, host operation, physical cleanup, merge, release or deployment.

Follow-up (2026-12-13): the C-4/C-5 bounded **textual** revision [WS-0 V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) was prepared at commit `7277c32` (dev-ai-om main), implementing FU-1…FU-6, the C-3 confirmation annotation and the two DEV-DECISION-PACKAGE-007 §6 textual clarifications (OR-05/OR-06). It touches no §10 gate and adds no capability claim. [DEV-REVIEW-026](../reviews/DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md) returned **PASS** against exact blob `e16dd37631edfba260c337c097b78c73672a7025` (7×P3 N-1…N-7, non-blocking), and the Owner recorded **ACCEPT**: **the confirmed baseline now reads as V0.2 with conditions C-1…C-5 as implemented by the exact V0.3 blob.** C-5's re-review precondition is satisfied; WS-1/WS-2 implementation authorization remains a separate gate. Record: [DEV-DECISION-PACKAGE-007 §7](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md).


## 10. WS-0 Owner Resolution Package prepared — 2026-12-12

[WS-0 Owner Resolution Package](./DEV-PLAN-007-WS0-owner-resolution-package.md) is prepared at commit `2f4227a616a75bb78a60a7905d249dcf21a0fa75`.

It contains nine resolution items with recommended decisions, authority boundaries and acceptance evidence. OR-01…OR-09 were approved by the Owner and remain the technical decision baseline. OR-08 reaffirms the existing D14-7 scope (Run Worktrees and Runner execution directories only; repository caches/mirrors excluded). Evidence confirmation remains a unified Owner decision.

No implementation workstream is activated. WS-0 is consolidating evidence for one Owner confirmation; protocol freeze and implementation remain unauthorized.


## 11. DEV-REVIEW-023 bounded amendment and governance correction — 2026-12-12

DEV-REVIEW-023 reviewed exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc` and returned **CHANGES_REQUIRED before protocol freeze; design-baseline direction accepted**. R-1…R-16 and acceptance scenarios 56–67 are tracked in [V1.3.1 Owner-approved bounded amendments](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md).

- R-1 requires complete Git internal-state and topology preservation, including stash, reflog-only/dangling objects and in-progress Git operations.
- R-2 requires platform capability specifications and evidence for mutation exclusion and handle/descriptor non-escape; it blocks WS-3/WS-4 destructive enforcement, not non-destructive preparation.
- R-3…R-7 amend overlap exclusion, child Worktree qualification, read-only reconciliation, message-family convergence and fencing currency.
- R-8…R-16 add precision and operational constraints.
- OR-01…OR-09 remain Owner-approved without semantic change.
- Governance is one Owner confirmation over the unified cross-repository contract; optional LLM review is advisory only.
- OR-03 requires a distinct SEM release-completion evidence projection. Legacy `sem_released_at` is not a completion proof.

No protocol freeze, destructive implementation, real-workspace test, host operation or physical cleanup is authorized by this plan.
