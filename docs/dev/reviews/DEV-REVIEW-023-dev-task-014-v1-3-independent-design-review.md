# DEV-REVIEW-023 — DEV-TASK-014 Cleanup Authorization Design V1.3 Independent Technical Review

- Date: 2026-12-12
- Review type: Independent architecture / security / cross-platform filesystem / data-preservation design review
- Reviewer qualification: **LLM independent technical reviewer per the Idevance organization model; advisory only; no final approval authority.** This is not an Owner approval and not a coordinating-assistant review.
- Target: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md`
- Exact reviewed blob: `0457035547eb1eb467f00037e578c51ccef5aefc` at dev-ai-om main `ddca36d85c4869e1e31759c5f3f77000f4588f83` (identical to the blob reviewed by DEV-REVIEW-022; working-tree content verified via `git ls-files -s`)
- Inputs consulted:
  - Cognition indexes: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`
  - Review chain: DEV-REVIEW-017 (F-1…F-6), DEV-REVIEW-018 (F-7…F-9), DEV-REVIEW-020 (F-10/F-11), DEV-REVIEW-021 (V1.3 blob verification PASS), DEV-REVIEW-022 (cross-document consistency PASS)
  - Decision baselines: DEV-DECISION-PACKAGE-006 (D13-1…D13-6, D14-1…D14-7, Owner-approved), DEV-DECISION-PACKAGE-007 (OR-01…OR-09, Owner-approved; contract-owner ratification pending)
  - Integration baselines: WS-0 Cross-Repository Contract and Evidence Baseline; WS-0 Owner Resolution Package; DEV-PLAN-007 decomposition
  - Current-reality evidence: DEV-TASK-014 Windows/Linux Workspace Cleanup Capability Gap Assessment (static source audit with exact blob SHAs)
  - Upstream design: DEV-TASK-013 Repository Task Workspace Lifecycle Design V1 (blob `c47dc2b370b54a7f7c8c7ea708217b0a507aed5e`)
- Verdict: **CHANGES_REQUIRED — bounded design-text amendments before protocol freeze; design-baseline direction accepted.** P0: none. P1: R-1, R-2. P2: R-3…R-7. P3: R-8…R-16.
- Scope: design-logic correctness; authorization/identity/concurrency; SEM release evidence; Windows/Linux filesystem safety; Git/content preservation; event/failure recovery; cross-repository contract gaps; implementation readiness.
- Not performed: implementation, tests, runtime/host operations, physical cleanup, protocol freeze, merge, release or deployment. This review does not constitute Owner approval; final disposition rests with the Idevance Owner.

## 1. Executive Summary

V1.3 is a fail-closed-first destructive-operation protocol with unusually honest capability boundaries. The F-1…F-11 remediations driven by DEV-REVIEW-017/018/020 close the prior findings at design-text level in substance, not wording; this review adversarially re-derived each remediation and found no reopened defect.

This review found **one P1 data-preservation gap missed by all three prior review rounds**: the Git evidence dimension list omits stash entries, reflog-only objects and in-progress Git operation state — none of which appear in `git status` — and does not require the Git topology (linked-worktree shared object database location) to be part of the declared preservation capability. This is the most realistic path to "Git state looks clean but user work still exists". Additional P2 findings: concurrent cleanup mutual exclusion for physically overlapping scopes (container vs child Worktree) is undefined; the container/child qualification ordering from D13-4 is not restated as a testable V1.3 rule; the NeedsReconciliation resolution procedure is undefined; the V1.3 §5 message family is not converged with approved OR-01/OR-05 (no provisioning-attestation/generation-increment messages); the A.1 authoritative consume checklist omits fencing-token currency.

Platform implementation capability (mutation exclusion, handle/descriptor non-escape) is undemonstrated on both Windows and Linux; the design itself honestly declares this and mandates refusal, so it is an evidence gate rather than a design defect. Current code implementation of the protocol is zero (confirmed against the capability gap assessment).

## 2. Overall Assessment

Answering the required four-way separation:

| Dimension | Conclusion |
|---|---|
| ① Design-logic correctness | **Substantially correct.** Authorization/identity/linearization/generation/hard-link/recovery state machines are self-consistent. Of 18 adversarial scenarios constructed during this review, all but the new findings below are closed by existing clauses. 1×P1 and 5×P2 bounded text amendments are required. |
| ② Current code implementation | **No; implementation ≈ 0.** AI-PM `workspace_reclamation.rs` (blob `f430ed9e2969baaa02c90baa5c968e6a286e2b52`) is metadata-only with legacy 30-day staging and `repository_mirror` scope and no `sem_released_at` gate. Windows main `FileSystemWorkspacePreparer.cs` (blob `93d77ed100132d5bc2e3ca974bda84237f752845`) is lexical path validation plus recursive delete; PR #12 (head `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`) is a path-segment correction, OPEN/unmerged. Linux Runner `src/cgroup.rs` (blob `0799795beeb439f624deff882e17c9223d4d8bc4`) provides process containment only, no Workspace cleanup contract. |
| ③ Platform implementation capability | **Undemonstrated.** Mutation exclusion (§J.2 provisioning boundary), writable handle/descriptor non-escape (§J.5) and per-entry no-follow deletion (§K/§P) have no platform evidence on either OS. This review confirms the capability gap assessment's "NOT DEMONSTRATED" conclusion. |
| ④ Real testing | **None.** None of the 55 acceptance scenarios has been executed. The protocol correctly prohibits implementation before such verification, and that boundary currently holds. |

Design decisions most worth preserving against future dilution: opaque online handle with issuer-side atomic consume as the sole global linearization point (no offline signed fallback); the `ConsumedAbortedNoMutation` vs `CleanupFailedPartial` generation distinction; logical-only quarantine; and human approval that cannot override technical safety unknowns.

## 3. Critical Findings（P0/P1）

### R-1 — P1: Git internal-state evidence dimensions omitted (stash / reflog-only objects / in-progress Git operations) — silent data-loss path

- **Finding ID**: R-1
- **Severity**: P1 (irreversible loss, silent)
- **相关设计章节**: §4.1 gate 6; §B.1 rule 1; §5.1; §12 scenario 10; D14-5 minimum evidence dimensions; DEV-TASK-013 §4.3
- **问题描述**: The D14-5 minimum evidence dimensions (tracked/staged/untracked/ignored/nested repos/submodules/LFS/unpushed commits/remote divergence/base SHA/external artifacts/holds) and acceptance scenario 10 are all built on the `git status` visibility model. Three classes of user work do **not** appear in status: (a) `git stash` entries — stash commits are on no branch, so the "local commits not pushed" dimension cannot find them by branch ancestry; (b) reflog-only/dangling commits — `git reset --hard`, amend and branch rebuilds are common in agent workflows, and abandoned commits survive only in the reflog; (c) in-progress merge/rebase/bisect meta-state with special semantics. Furthermore, neither V1.3 nor DEV-TASK-013 requires the capability declaration to describe the **Git topology**: for a linked worktree the object database and refs (including `refs/stash`) live in the main repository's `.git`, and whether that location is inside or outside the deletion boundary determines where stash/unpushed commits actually live, which object database the "unpushed commits" check must query, and what tombstone remains after deletion.
- **可能后果**: A Worktree containing a stash or reflog-only commits presents as "clean" against every declared dimension, passes eligibility, and is destroyed with **no audit trail and no recovery path**. This is the highest-probability concrete instance of the question "can Git state look clean while user work still exists". The capability-level mechanism's failure mode is "known-unknowns retained, unknown-unknowns destroyed" — this gap places stash-class content in the unknown-unknown bucket.
- **修复建议**: ① Add to the D14-5 minimum dimensions: stash entries (`refs/stash` plus stash reflog), reflog-only/dangling objects (a `git fsck`-grade check, or declare unsupported and treat as unknown ⇒ retain), in-progress merge/rebase/bisect state, and worktree admin metadata; ② require the capability declaration to state the Git topology (standalone clone vs linked worktree, shared object database/refs location, relationship between deletion boundary and Git data); ③ add the conservative rule: any Git internal state not explicitly covered by the capability declaration ⇒ unknown ⇒ retain; ④ add acceptance scenarios (see §11, scenarios 56–59).
- **是否阻塞实现**: **Blocks protocol freeze** (the amendment is cheap — text plus scenarios); does not block adoption of V1.3 as the design-baseline direction.

### R-2 — P1 (evidence gate, not a design defect): platform enforceability of mutation exclusion and handle/descriptor non-escape is undemonstrated

- **Finding ID**: R-2
- **Severity**: P1 (implementation-blocking gate)
- **相关设计章节**: §J.2/J.3/J.4/J.5; §K.4; capability gap assessment §3/§5
- **问题描述**: The protocol's central safety promise (manifest valid through deletion via mutation exclusion) rests on the provisioning-time per-resource access boundary, write-admission closure, positive process-empty proof, write-capability revocation and non-escape, with an honest "refuse if not provable" rule. However: on Windows this requires reworking the Runner from the (apparent) interactive-user identity model to a service identity with per-resource DACLs — a runtime architecture change, not tuning; the J.5 constraints on handle inheritance/duplication/broker transfer have **zero implementation evidence** in either Runner sandbox (capability gap assessment marks this Unknown). Correct design text does not equal platform feasibility.
- **可能后果**: If the platform ultimately cannot prove the boundary, then per design every resource is permanently ineligible for automated cleanup — the protocol degenerates to bookkeeping. Worse, an implementation under pressure could quietly relax the §J.2 provisioning preconditions (for example reusing a shared interactive user), turning the §J.1 mutation-exclusion promise into an unsupported claim — reopening F-7.
- **修复建议**: Before WS-3/WS-4 starts, require a dedicated **platform capability specification** (supported OS/filesystem/kernel matrix plus a concrete non-escape enforcement mechanism selection) as a separate verification Task, independent of implementation tasks; explicitly forbid trading away §J.2 preconditions for implementability.
- **是否阻塞实现**: Blocks WS-3/WS-4 and all destructive-capability implementation; does not block non-destructive preparation.

**P0: none found.** The fail-closed skeleton and linearization model contain no fatal logical flaw.

## 4. Major Findings（P2）

### R-3 — P2: concurrent-cleanup mutual exclusion undefined for physically overlapping scopes (container vs child Worktree)

- **Finding ID**: R-3
- **Severity**: P2
- **相关设计章节**: §F (one claim per generation); §J.1; scenario 23; DEV-DECISION-PACKAGE-006 §4 rule 2 and D13-4
- **问题描述**: Exclusivity/fencing is defined per `(resource_id, resource_generation)`; scenario 23 covers only same-generation races. But an execution directory (container resource) and its contained Worktree (child resource) are **different resource_ids**, each able to hold a non-terminal reservation. Two authorizations can both be Consumed and each hold an exclusive claim, walking physically overlapping trees — each constituting the "another actor's mutation" that §J.1 forbids. The A.2 step-1 local exclusive claim is per-generation and unaware of physical containment.
- **可能后果**: Interleaved child and container deletion: hard-link counts (§P.2) show "unexplained deltas" caused by the other operation → frequent NeedsReconciliation (availability loss); in worse interleavings, the window between container manifest validation and child deletion makes the "no unclassified content deleted" defense depend on timing luck.
- **修复建议**: ① Record the **physical containment relation between resources** in the OR-01 provisioning attestation; ② add a normative rule: for two resources in a filesystem ancestor-descendant relation, non-terminal reservations/claims must not coexist — container cleanup is permitted only after all child resources are terminal (converging with D13-4), or define a strict lock order; ③ add an acceptance scenario: concurrent container+child authorization requests → the second is rejected/queued.
- **是否阻塞实现**: Blocks protocol freeze; does not block baseline adoption.

### R-4 — P2: D13-4 container/child qualification ordering is not restated as a testable normative rule in V1.3

- **Finding ID**: R-4
- **Severity**: P2
- **相关设计章节**: §B.2; DEV-DECISION-PACKAGE-006 D13-4 boundary ("Container deletion is permitted only after every child resource independently qualifies")
- **问题描述**: Owner-approved D13-4 requires every child resource to independently pass its own eligibility evaluation before container deletion, but V1.3 §B only requires descendants to be "classified"; it does not restate "a nested Worktree must pass the complete Git/retention gates under its own resource tuple" as a V1.3 normative clause, and no acceptance scenario covers it. A naive implementation can treat nested Worktrees as ordinary "disposable directory content".
- **可能后果**: Child Worktree Git gates (dirty/unpushed/holds) are bypassed by container-level manifest classification; container-wide deletion destroys protected work.
- **修复建议**: Add to §B a normative clause: for a `runner_execution_directory` manifest, a nested `run_worktree` entry with disposition=delete must reference that child resource's own passed eligibility evaluation/cleanup credential (or be explicitly retained); container-level classification alone is insufficient. Add a scenario: dirty child Worktree inside a container → whole-container cleanup refused.
- **是否阻塞实现**: Blocks protocol freeze (amend together with R-3).

### R-5 — P2: NeedsReconciliation/NeedsHuman resolution procedure is undefined

- **Finding ID**: R-5
- **Severity**: P2
- **相关设计章节**: §4.2; §F; §L.4; §O.2/O.4; OR-05 `cleanup.reconciliation_requested/resolved`
- **问题描述**: NeedsReconciliation is the sink for many failure paths (§L.4, §O.2, §O.4), but there is no procedure for leaving it: who executes (Runner rescan? human?), what operations are permitted (should be read-only inspection plus classification), what evidence resolves it (how are §O.2's six conditions verified and recorded), and when it escalates to NeedsHuman. §L.4 forbids operators from clearing without evidence gates but does not give the **procedure for clearing with evidence**.
- **可能后果**: Two failure modes: resources accumulate in NeedsReconciliation indefinitely (availability/operations strain that invites rule-bypassing manual cleanup — the real data-loss entry point), or "resolution" becomes an unconstrained side-channel destructive operation that escapes §6 checks.
- **修复建议**: Define a reconciliation procedure skeleton: read-only inspection phase (manifest rescan, identity/parent/hard-link re-verification), decidable outputs (Cleaned proof / NeedsHuman / fresh eligibility evaluation for a new generation), the minimum evidence set for each output and where it is recorded; state explicitly that reconciliation itself **never contains destructive operations** — any destructive action must go through a newly generated authorization.
- **是否阻塞实现**: Blocks protocol freeze.

### R-6 — P2: V1.3 §5 message family is not converged with approved OR-01/OR-05 (no resource registration / provisioning attestation / generation-increment messages)

- **Finding ID**: R-6
- **Severity**: P2
- **相关设计章节**: §3 ("filesystem identity expectation"); §5.1–5.5; OR-01; OR-05
- **问题描述**: The authorization binds an "expected filesystem identity", but the V1.3 message family contains **no** resource-registration/provisioning-attestation or generation-increment message — AI-PM first learns a local identity only via the advisory candidate report, leaving the generation lifecycle (replacement ⇒ new generation) without a defined channel. OR-01 (Owner-approved) requires a provisioning attestation; OR-05 defines a nine-message family including `cleanup.claim_acquired` and `cleanup.reconciliation_requested/resolved`; neither is normatively incorporated into V1.3 §5, and OR-01…09 remain "contract-owner ratification pending".
- **可能后果**: An implementation built from V1.3 alone omits the origin of the identity chain; the "expected identity" in §6 step 6 has no defined producer.
- **修复建议**: Before protocol freeze, incorporate the OR-05 message family (including registration/provisioning-attestation/generation events) into V1.3 §5 or bind it by explicit normative reference ("§5 together with OR-01/OR-05/OR-06/OR-07 forms the normative message contract"), and list OR-01…09 contract-owner acceptance as a freeze gate.
- **是否阻塞实现**: Blocks protocol freeze and WS-1/WS-2 implementation.

### R-7 — P2: the A.1 authoritative consume checklist omits fencing-token currency validation

- **Finding ID**: R-7
- **Severity**: P2 (normative-text gap)
- **相关设计章节**: §A.1 checklist; §L.3.3; §L.5; scenario 46
- **问题描述**: Scenario 46 requires that a stale reservation/claim generation be refused at consume, but the A.1 authoritative transaction checklist (authorization exists/issued/unexpired/unconsumed; exact resource ID/kind/generation/owner generation/Runner/Computer match; no newer hold/revoke; no other consumed-or-active authorization for the generation; policy and approvals valid) does **not** include "the cleanup_fencing_token/claim generation carried by the consume request is still the current recorded value". The behavior exists only as a scenario requirement.
- **可能后果**: Implementations coded literally from the A.1 checklist fail scenario 46, or invent divergent comparison logic.
- **修复建议**: Add to the A.1 checklist: "the claim/fencing generation presented by the consume request equals AI-PM's currently recorded claim generation".
- **是否阻塞实现**: Cleared together with the R-3/R-6 revision pass.

## 5. Minor Findings（P3）

| ID | Severity | 相关设计章节 | 问题描述与修复建议 | 阻塞实现 |
|---|---|---|---|---|
| R-8 | P3 | §5.4 | Receipt field "deleted object identity … verification" is imprecise: after deletion the object no longer exists; what is verifiable is **target absence + parent identity unchanged** (§C/§J.3.7 already state this correctly). Tighten wording. | No |
| R-9 | P3 | §B / §O.2 | `manifest_digest` canonical serialization and digest algorithm unspecified; digest ambiguity breaks Prepared-digest binding (A.2 step 4 idempotency). Canonical encoding must be a freeze-gate item. | Freeze gate |
| R-10 | P3 | §6 step 8 | "as far as supported" reads weaker than the strict §J.3.6/§K.4/§P.2 rules and can be read leniently by implementers. Delete the phrase and reference J/K/P uniformly. | No |
| R-11 | P3 | §P.2 | Double flush per unlink (Intent+Completed) gives very low throughput on large trees. Order-preserving batched journal commits are permissible only if §P.3 recovery semantics hold (intent durable before unlink). Correctness-first; implementation note only. | No |
| R-12 | P3 | §11 | Threat model does not explicitly state **Runner compromise = protocol premise failure** (the Runner is the local deletion executor); §J.2.6 already excludes privileged administrators — add the Runner-compromise boundary to the same table to prevent misreading the coverage by external reviewers. | No |
| R-13 | P3 | §A.1/§L | AI-PM DB backup-restore/replay could regress reservation/consumption state ("resurrecting" old authorizations). Runner tombstones plus local journals are the backstop (§7 replay behavior is correct), but DR procedures must define reservation/authorization/evidence records as append-only and non-regressible; add to operations gates. | No |
| R-14 | P3 | §4.1 gate 4 | If the evidence-snapshot store is lost between issuance and consume, only the hold/revoke channel can intervene; eligibility is **not** wholly re-evaluated at consume. This is an intentional performance trade-off — declare the limitation explicitly in §4.1. | No |
| R-15 | P3 | §8/§J.3 | The interlock between the provisioning path and the cleanup window (new provisioning must be denied while cleanup is active) is implied by §J.3.1 but has no explicit scenario. Add one. | No |
| R-16 | P3 | §9 / §J.4 | Windows path-aliasing vectors are not enumerated in the capability contract or test matrix: 8.3 short names (which bypass lexical segment validation as used in current mainline blob `93d77ed1` and PR #12), NTFS alternate data streams, trailing dots/spaces, reserved device names, case-folding collisions, `\\?\` normalization. The design's identity binding neutralizes them, but the capability declaration and scenarios 11/37 should name them explicitly. | No |

## 6. Cross-Repository Contract Gaps

All are already identified by the WS-0/OR system; this review confirms they are real and **not closed by the V1.3 document alone**, and are protocol-freeze preconditions:

1. **`sem_released_at` semantic mismatch (highest priority)**: the current field records the Platform-side release-*request* disposition (set on `Ok`/`NotFound` in run_executor.rs, blob `850b28ec055dd212868609b91d3f9b7d7d07f992`), not SEM release completion. V1.3 §4.1(2)'s "`sem_released_at` (or ratified equivalent)" depends on OR-03's distinct release-completion evidence projection — OR-03 is Owner-approved but **contract-owner ratification is pending**. Implemented as-is today, eligibility gate 2 is a weak gate (treating ACK as completion — violating the key principle that 202/ACK is never release completion). **Must land before any WS-2 implementation.**
2. **Canonical identity register not ratified**: issuer and uniqueness rules for resource_id/resource_generation/owner_generation/cleanup_fencing_token (OR-01/02/06/07) are Owner-approved but await contract-owner ratification; the current AI-PM ledger uses row id + kind/run/path as identity (migration 0055, blob `7cebbd0ec7c1633598da9f7c5164a9cc87fd6f51`), conflicting with the canonical model; OR-09 mandates the metadata-only disposition.
3. **Relay envelope undefined**: OR-05's SEM relay envelope, payload-digest preservation and conflict detection (same event_id, different payload = security/audit event) await SEM contract-owner acceptance.
4. **Durable Inbox before ACK** (OR-07): not stated in V1.3 §5; depends on OR-07 ratification, as do producer-sequence gap handling (buffer + replay) rules.
5. **AI-PM legacy reclamation path**: `repository_mirror` is still staged as a candidate kind (violates D14-7/OR-08) and `DEFAULT_RETENTION_DAYS = 30` remains in source (violates D13-6's no-TTL-as-deletion-authority rule). The V1 implementation must enforce a closed two-kind allowlist on the authorization path (OR-08 acceptance evidence).
6. **Windows Runner provisioning-boundary rework**: per-resource DACL plus service identity is incompatible with the current interactive-user model (see R-2).

## 7. Windows-Specific Risks

| Risk | Design coverage | Residual risk |
|---|---|---|
| Job Object coverage completeness / breakaway | OR-04 requires "breakaway disabled or accounted for" | Enforcement mechanism for nested jobs and `CREATE_BREAKAWAY_FROM_JOB` not selected (implementation gate) |
| Handle inheritance / DuplicateHandle / shared brokers | §J.5 non-escape requirement | No enforcement evidence (R-2); DACL exclusion of external readers (backup/AV/indexing) presumes the provisioning boundary holds |
| Reparse point / junction attacks | §9 matrix; §J.4; scenario 11; identity binding plus handle-relative operations neutralize them by design | **8.3 short names, ADS, trailing dots/spaces, reserved names, case folding, `\\?\` normalization** are not named in the capability contract or tests (R-16) |
| Stable file identity | volume + file ID (§K.1) | NTFS vs ReFS semantics differ (file-ID width; **ReFS does not support hard links**) — capability declarations must differentiate per filesystem; on ReFS the hard-link clauses are vacuous but link-count evidence paths differ |
| Concurrent writes during deletion | §J freeze sequence | Depends on the provisioning boundary holding (R-2); optional hardening: oplocks/leases as a supplementary mutation detector (not required) |

## 8. Linux-Specific Risks

| Risk | Design coverage | Residual risk |
|---|---|---|
| cgroup v2 exact binding | OR-04: exact scope/path + inode identity, populated=0, positive observation after admission fencing | Enforcement of "cannot migrate or spawn outside the designated containment" not selected (cgroup namespaces do not prevent authorized procs writes; needs a delegation-boundary argument) |
| FD transfer (SCM_RIGHTS / dup / inheritance) | §J.5 explicitly covers SCM_RIGHTS | Enforcement mechanism (seccomp/LSM/namespace combination) is an implementation + security-review decision; its absence is a hard capability failure (design already declares this) |
| Mount boundaries | §B.4; §J.4; scenario 37 | Recommend naming `openat2` `RESOLVE_NO_XDEV/NO_SYMLINKS/NO_MAGICLINKS` and a kernel floor in the capability declaration (the gap assessment lists openat2 as a gate; V1.3 text does not name it) |
| Descriptor-relative no-follow deletion | §K.4; §P.2 | None; requires fully `unlinkat`/`renameat2`-relative operation with verification |
| inode/link-count re-verification | §P.2 steps 2–3 and 6 | **Network/distributed filesystems (NFS etc.) have unreliable link counts and inode stability** — capability declarations must exclude them or restrict to local filesystems (not named in the local-fs list; see §10 amendment 9) |
| Crash recovery | §P.3 three-state recovery | None (the rule is well-designed) |

## 9. Data Preservation Risks

Ordered by irreversibility likelihood:

1. **R-1 (P1) silent stash/reflog loss** — the only path where everything can pass green and real data is still destroyed.
2. **R-4 (P2) container bypassing child Worktree Git gates** — bulk loss under naive implementation.
3. **R-3 (P2) overlapping-scope concurrency** — interleaved deletion plus unexplained hard-link deltas driving a reconciliation storm; worst-case timing can delete unclassified content.
4. **R-2 (P1 gate) quiet relaxation of the provisioning boundary** — returns the design to pre-F-7; a process risk that must be blocked by hard gates, not goodwill.
5. **Implementing eligibility gate 2 before OR-03 lands** — would admit cleanup while SEM completion is unproven (request disposition treated as completion), violating the key principles.
6. **R-5 (P2) reconciliation bypass** — NeedsReconciliation backlog inviting out-of-band manual cleanup.
7. Retention side (data kept, disk used): logical-only quarantine, unknown ⇒ retain, disk pressure limited to admission throttling (D14-6) — these design directions are safe.

## 10. Required Design Amendments

Bounded text amendments required before protocol freeze (none touch the Owner decision baseline):

1. **D14-5 dimension additions** (R-1): stash, reflog-only/dangling objects, in-progress Git operation state, worktree admin metadata; "undeclared Git internal state ⇒ unknown ⇒ retain"; capability declarations must describe Git topology and shared object database location.
2. **§B container clause** (R-4): a nested `run_worktree` disposition=delete must reference its own eligibility credential.
3. **Overlapping-scope mutual exclusion** (R-3): record physical containment relations in the OR-01 provisioning attestation; forbid simultaneous non-terminal reservations for filesystem ancestor-descendant resources.
4. **A.1 checklist fencing-currency item** (R-7).
5. **Message-family convergence** (R-6): incorporate or normatively reference OR-01/OR-05/OR-06/OR-07 into §5; add provisioning-attestation/generation-increment messages.
6. **Reconciliation procedure** (R-5): read-only inspection → decidable outputs → minimum evidence sets → NeedsHuman escalation; reconciliation never contains destructive operations.
7. **Scenario additions**: see §11.
8. **Wording corrections**: R-8 (receipt fields), R-10 ("as far as supported").
9. **Capability-declaration template additions**: Windows path-aliasing vector list (R-16); Linux filesystem allowlist (excluding NFS/network filesystems) plus openat2/kernel-floor naming; Windows NTFS/ReFS differentiation.
10. **Freeze-gate bindings**: OR-01…09 contract-owner ratification, OR-03 release-completion predicate landing, manifest canonical encoding (R-9), platform capability specification (R-2).

## 11. Recommended Acceptance Tests

In addition to the existing 55 scenarios:

56. **Worktree contains a stash entry**, all other dimensions clean → refuse/NeedsHuman; no deletion.
57. **Reflog-only commits** (after `reset --hard`) with the capability declaration not covering them → unknown ⇒ retain.
58. **In-progress merge/rebase conflict state** → refuse.
59. **Linked-worktree topology**: shared object database outside the deletion boundary → after deletion the object database/branch refs survive and admin metadata tombstones are recorded; inside the boundary → unpushed commits must first be proven exported/pushed.
60. **Concurrent container + child Worktree authorization/claim race** → physical-containment mutual exclusion takes effect.
61. **Dirty child Worktree inside a container** → whole-container cleanup refused (R-4).
62. **Reconciliation resolution flow**: read-only rescan → decision by the minimum evidence set to Cleaned-proof/NeedsHuman; zero destructive calls throughout (audit assertion).
63. **New provisioning request during an active cleanup window** → denied by the admission gate (R-15).
64. **8.3 short-name / trailing-dot / ADS path substitution** → identity validation refuses (Windows).
65. **AI-PM DB restored to pre-consume state** with the Runner tombstone in place → replay returns the existing receipt; no second deletion (R-13).
66. **NFS/network filesystem resource** → excluded by the capability declaration; direct refuse.
67. **Evidence store lost after issuance with no hold** → behavior snapshot recorded as a known limitation (R-14; regression baseline, not a rejection item).

## 12. Implementation Readiness Assessment

**Is V1.3 suitable as the formal implementation design baseline?**
**Suitable with conditions.** The design direction, responsibility boundaries, linearization model, fail-closed principles and the Owner 13+9 decision baseline are ready and self-consistent — adoptable as a **design baseline**. But for "formal implementation basis" the repository's own gates still require: the R-1 (P1) and R-3/R-4/R-5/R-6/R-7 (P2) amendments, OR-01…09 contract-owner ratification, and the OR-03 release predicate landing. All are bounded text/process amendments that do not disturb the architecture.

**Can non-destructive implementation preparation begin?**
**Yes, now**, independent of the amendments: AI-PM resource/reservation ledger logical model (the OR-09 four-part decomposition), message-schema drafting, Git-topology/capability-declaration template design, read-only platform capability spikes (DACL/openat2/Job Object semantics), and test-fixture design for the 55+ scenarios. Precondition: all artifacts are labeled non-destructive and never touch the physical deletion path.

**What must wait until safety proof and testing are complete?**
① All **destructive filesystem operations** (including any physical-quarantine variant); ② Windows/Linux enforcement-layer implementation (WS-3/WS-4, awaiting the R-2 platform capability specification plus evidence); ③ using SEM release completion as an eligibility gate (awaiting OR-03 landing, otherwise §4.1(2) is a weak gate); ④ protocol freeze (awaiting all §10 amendments, contract-owner ratification and genuinely independent security review); ⑤ any "emergency" path beyond disk-pressure admission throttling (design already forbids; implementations must not grow one).

**Are there P0/P1 issues that must be amended before implementation?**
**P0: none. P1: two —** R-1 (Git internal-state dimension omission; extremely cheap to amend but the text must land first) and R-2 (platform capability evidence gate; blocks WS-3/WS-4 but not baseline adoption). R-2's nature is "the design already correctly requires it; the evidence does not yet exist", so it blocks **implementation authorization**, not **baseline adoption**.

---

## Reviewer boundary statement

This review was produced by an LLM independent technical reviewer on the exact blob revisions listed in the header. No code was run, no tests were executed, no host operations were performed, and no repository was modified by the review itself. Under the Idevance organization model this report is advisory review input only and carries no final approval authority; baseline adoption, amendment merging and implementation authorization are decided by the Idevance Owner. Prior reviews DEV-REVIEW-017/018/020/021/022 were performed by the coordinating assistant and self-labeled as non-independent; this report is the first full adversarial review of this design without that reservation.
