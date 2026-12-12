# DEV-PLAN-007 — Runner Cleanup Implementation Decomposition

- Date: 2026-12-12
- Parent: DEV-TASK-013 / DEV-TASK-014
- Baseline: DEV-TASK-014 V1.3, DEV-DECISION-PACKAGE-006 and Owner-approved DEV-DECISION-PACKAGE-007
- Status: **Proposed plan · Not an execution authorization**
- Authorization: **Not Authorized** for implementation, protocol freeze, live-host tests, filesystem mutation, physical cleanup, merge, release or deployment.
- Evidence input: [DEV-TASK-014 platform capability gap assessment](../reports/DEV-TASK-014-platform-capability-gap-assessment-2026-12-12.md)

## 1. Purpose
**Current ratification evidence:** [WS-0 Contract Owner Ratification Evidence Register](../reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md). The five owner domains remain Pending; WS-1…WS-6 implementation remains blocked.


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

**Purpose:** Convert V1.3 and Owner-approved OR-01…OR-09 into a traceable, implementation-neutral conformance matrix and obtain exact cross-repository contract-owner acceptance.

**Deliverables**
- Requirement-to-owner matrix for AI-PM, SEM, Windows Runner and Linux Runner.
- Canonical resource identity/generation fields and lifecycle vocabulary, reconciled with DEV-TASK-013.
- Message/event inventory, failure outcomes and audit-correlation requirements.
- Normative requirements mapped to acceptance scenarios 1–55 and additional platform-specific scenarios.
- Reconcile canonical resource identity/generation, typed epochs, SEM release-completion evidence, platform process-empty proofs, cleanup message/event family, identifier ownership, event ordering and legacy ledger disposition against DEV-DECISION-PACKAGE-007.
- Obtain explicit contract-owner acceptance from AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git capability owners; record amendments and evidence requirements.

**Exit gate:** Every invariant maps to one authoritative source, one enforcing component and one observable proof; each affected contract owner accepts the exact identity/event/proof contract; the WS-0 baseline is reconciled and consistency-reviewed against exact source blobs. This does not freeze a protocol.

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

## 5. Proposed execution packages (not registered or activated)

These workstreams are planning units, not DEV-TASK records. Do not create implementation Tasks, assign agents, open implementation branches or dispatch work from this plan alone.

| Package | Scope | Suggested owner |
|---|---|---|
| A | Resource identity, reservation, authorization and audit | ai-pm |
| B | Relay and release/compensation evidence | sem |
| C | Windows resource boundary and cleanup journal | window-runner |
| D | Linux resource boundary and cleanup journal | linux-runner |
| E | Content manifest and Git preservation capability | Cross-repository; contract first |
| F | Shared conformance and fault-injection suite | Cross-repository test harness |
| G | Independent security review | Separate reviewer without implementation ownership |

Task IDs are intentionally not allocated. Registration is deferred until the Owner explicitly chooses which package(s) to activate.

## 6. Global acceptance gates

- **G1 Contract:** exact resource identity/generation, authorization lifecycle, SEM release proof and event ordering are ratified.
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

- V1.3 is an Owner-approved design baseline, not a frozen wire/API/database protocol.
- Current Windows/Linux capability assessment: **V1.3 cleanup NOT DEMONSTRATED**.
- Windows PR #12 remains open/unmerged and partial.
- Linux cgroup cleanup is not filesystem cleanup.
- AI-PM reclamation is metadata-only and requires contract reconciliation before it can authorize physical work.
- This plan authorizes documentation/planning only. It does not authorize implementation, code changes, test execution, host operations, physical cleanup, protocol freeze, merge, release or deployment.

## 8. Change control

Any change to resource scope, authorization authority, SEM release proof, preservation levels, fail-closed rules or platform capability claims must be recorded as an explicit design decision and reviewed against DEV-TASK-013/014. Do not weaken a gate to accommodate a platform limitation. If a platform cannot prove a required property, mark that capability unsupported and retain the resource.


## 9. WS-0 execution result — 2026-12-12

[WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](./DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md) was created at commit `d90e304e1596237c9962f34f72398d3476ddb5d0`.

Disposition: **Mapping complete / ratification blocked**. The identity register, lifecycle crosswalk, message/event inventory and requirement-to-owner-to-proof matrix are recorded against exact source blobs from AI-PM, SEM, Windows Runner and Linux Runner.

Critical discrepancy: AI-PM's current `sem_released_at` is set after the Platform release request returns `Ok` or `NotFound`; its migration comment describes Platform confirmation of release to SEM. It is not authoritative proof that SEM has completed a bound execution release, and it is not proof that a Runner cleanup resource is safe to delete. The SEM draft separately models `execution.release_status` and `execution.unbound_release_applied`. Owner ratification of the exact release-completion predicate is required before implementation.

Other unresolved ratification items: issuer/allocator for `resource_id` and `resource_generation`; semantics/issuer for `owner_generation` and cleanup fencing; cleanup claim/attempt identifiers; cleanup relay/event envelope; process-empty proof mapping; and disposition of the legacy metadata-only repository-mirror ledger.

No code, schema, tests, host operations, physical cleanup or protocol freeze occurred. WS-1/WS-2 remain contract analysis only; WS-3/WS-4 implementation remains blocked.


## 10. WS-0 Owner Resolution Package prepared — 2026-12-12

[WS-0 Owner Resolution Package](./DEV-PLAN-007-WS0-owner-resolution-package.md) is prepared at commit `2f4227a616a75bb78a60a7905d249dcf21a0fa75`.

It contains nine resolution items with recommended decisions, authority boundaries and acceptance evidence. OR-08 is a reaffirmation of the already approved D14-7 scope (Run Worktrees and Runner execution directories only; repository caches/mirrors excluded), not a new decision. Other recommendations remain pending explicit Owner/contract-owner disposition.

No implementation workstream is activated. WS-0 remains ratification blocked; protocol freeze and implementation remain unauthorized.
