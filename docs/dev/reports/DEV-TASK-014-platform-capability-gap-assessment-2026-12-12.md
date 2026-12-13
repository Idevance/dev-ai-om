# DEV-TASK-014 — Windows/Linux Workspace Cleanup Capability Gap Assessment

- Date: 2026-12-12
- Type: Read-only source capability assessment
- Scope: Current Windows Runner main, Windows Runner PR #12 candidate, Linux Runner main, AI-PM reclamation ledger
- Authority: DEV-TASK-013/014 design and documentation only
- No source changes, builds, tests, host operations or filesystem operations performed.

## 1. Executive result

**Neither Windows nor Linux Runner currently demonstrates the complete V1 cleanup capability contract.** The approved V1.3 design is therefore not implementation-ready and cannot be protocol-frozen on the basis of current source evidence.

This assessment separates three different facts:

1. Windows mainline contains a local per-execution directory preparer and recursive discard primitive, but its current path guard is lexical and too broad for the approved resource identity contract.
2. Windows PR #12 is an open, unmerged candidate that improves path-segment validation, strict profile/delivery path depth, and removal of automatic cleanup on admission/bootstrap failure. It still does not implement the V1 authorization, inventory, mutation-exclusion, handle/descriptor non-escape, hard-link accounting or journal protocol.
3. Linux Runner implements process/cgroup containment and durable containment reconciliation, not Run Worktree or Runner execution-directory lifecycle/cleanup. Its cgroup cleanup is not evidence of Workspace cleanup capability.

AI-PM's current workspace reclamation module remains metadata-only but still contains legacy 30-day candidate staging and repository_mirror scope. It does not implement the approved V1 authorization contract, and its predicates do not establish SEM release, Git preservation or content inventory gates. The absence of an active physical deletion worker is explicitly distinguished from a currently active deletion defect.

## 2. Exact source evidence

| Component | Ref / blob | Observed evidence |
|---|---|---|
| Windows Runner main FileSystemWorkspacePreparer.cs | default branch blob 93d77ed100132d5bc2e3ca974bda84237f752845 | Reuses per-profile/delivery directory; current delivery ID validation is only non-empty; discard accepts any lexical descendant and recursively deletes it. |
| Windows Runner PR #12 | open PR head cdc3ced4ed5f099aec293b554f8f470103e0ecb8; file blob c48253725139294ffd0c32aeaf985b328180d83b | Adds safe segment validation, strict profile/delivery child checks, exactly two path segments for discard, and explicit-only cleanup; removes automatic discard on pre-admission failures. PR remains OPEN/unmerged. |
| Linux Runner src/cgroup.rs | default branch blob 0799795beeb439f624deff882e17c9223d4d8bc4 | Implements delegated cgroup v2 creation, process membership/population checks, durable journal and cgroup-only reconciliation/removal. No Run Worktree or execution-directory cleanup contract is present in this module. |
| Linux Runner src/execution.rs | default branch blob b6c4185a9059f584566a68f4947e474c64efc6e1 | Enforces launch-before-exec containment barrier, helper process attach, child reap and positive-empty verification. Evidence directory is output/evidence storage, not Workspace identity. |
| AI-PM workspace_reclamation.rs | default branch blob f430ed9e2969baaa02c90baa5c968e6a286e2b52 | Candidate staging and ledger are database-only; DEFAULT_RETENTION_DAYS = 30; stages both run_worktree and repository_mirror; SQL uses legacy executor cleanup predicates and lacks sem_released_at checks. |

## 3. Capability matrix against approved V1.3

Legend: **Present** = source evidence exists for that capability; **Partial** = related primitive exists but does not satisfy V1 contract; **Absent** = no implementation evidence in the inspected source; **Unknown** = requires host/platform evidence.

| Required capability | Windows main | Windows PR #12 | Linux main | Assessment |
|---|---|---|---|---|
| Per-execution directory preparation | Partial | Partial | Absent | Directory preparation exists only on Windows; no cross-platform resource model. |
| Exact resource identity + generation manifest | Absent | Absent | Absent | Path/profile/delivery identifiers are not the approved immutable resource identity/manifest. |
| AI-PM opaque online authorization + atomic consume | Absent | Absent | Absent | No Runner integration with the approved issuer contract. |
| SEM release/compensation gate | Absent | Absent | Absent | Requires authoritative sem_released_at or ratified equivalent and end-to-end ownership proof. |
| Durable cleanup Prepared/Consumed/CleaningIntent journal | Absent | Absent | Absent | Linux cgroup journal is process-containment journal, not cleanup journal. |
| Complete content manifest + Git preservation | Absent | Absent | Absent | No evidence of tracked/ignored/untracked/unpushed/submodule/LFS/external-artifact inventory. |
| Mutation exclusion through deletion | Absent | Absent | Absent | No exclusive per-resource security boundary, writer revocation and no-outside-writer proof. |
| Writable handle/descriptor non-escape | Unknown | Unknown | Unknown | Must be demonstrated for the actual execution sandbox and all brokers/helpers; no host-level proof. |
| Hard-link alias inventory/accounting | Absent | Absent | Absent | No stable object grouping, external alias check or per-unlink link-count journal. |
| Handle/descriptor-relative safe deletion | Absent | Absent | Absent | Windows PR #12 still uses lexical path checks and recursive directory deletion; Linux cgroup removal is not Workspace deletion. |
| Cross-platform crash recovery for partial cleanup | Absent | Absent | Absent | Existing cgroup recovery only proves cgroup lifecycle, not content deletion recovery. |
| Resource class scope restricted to Run Worktree + execution directory | Not enforced | Not enforced | Not implemented | AI-PM ledger still stages repository_mirror; V1 policy has not been implemented. |
| Disk-pressure admission throttling separated from cleanup | Not evidenced | Not evidenced | Not evidenced | Approved policy is documented; no implementation evidence reviewed here. |

## 4. Platform-specific observations

### 4.1 Windows

Current mainline blob 93d77ed:
- PrepareWorkspace accepts any non-empty delivery ID and combines it with the profile path.
- DiscardWorkspace uses Path.GetFullPath and Path.GetRelativePath, then recursively deletes any path that passes its broad lexical descendant check.
- It does not prove exact profile/delivery depth or bind deletion to a filesystem object identity.
- No authorization lookup/consume, content manifest, durable cleanup journal, hard-link inventory or mutation-exclusion barrier exists in this file.

PR #12 candidate blob c482537 improves important preconditions:
- Validates delivery/profile path segments.
- Requires the resolved delivery directory to be a strict child of the profile directory.
- Restricts explicit discard to exactly two path segments under the workspace root.
- Retains workspace on bootstrap/admission failure instead of treating failure as deletion authority.

PR #12 is still **OPEN / unmerged**. Even if merged, its lexical path validation and Directory.Delete(recursive: true) do not satisfy V1.3's handle-relative deletion, mutation exclusion, reparse-point/junction, hard-link, complete inventory and authorization requirements. Do not interpret this PR as V1 cleanup implementation.

### 4.2 Linux

Current source implements cgroup v2 process containment:
- It validates the delegated cgroup subtree and direct-child cgroup identity.
- It verifies emptiness using both cgroup.events populated and cgroup.procs.
- It persists a containment journal with file sync, atomic rename and parent-directory sync.
- It reconciles cgroup states and removes only verified-empty cgroup directories.

These are useful process-containment primitives, but the cgroup directory is not a Run Worktree or Runner execution directory. The inspected source does not establish Workspace creation/reuse/ownership, Git Worktree management, cleanup authorization, complete content inventory or resource deletion recovery.

### 4.3 AI-PM and SEM gate

AI-PM's current reclamation ledger explicitly says physical adapter-driven reclamation was removed; candidate staging/bookkeeping are metadata-only. Nevertheless:
- DEFAULT_RETENTION_DAYS = 30 remains in source as legacy candidate-staging behavior.
- Candidate staging includes repository_mirror, contrary to the approved V1 scope (which excludes caches/mirrors).
- Worktree staging/revalidation predicates rely on legacy executor_session / task_run_cleanup conditions and do not check sem_released_at.
- The source does not prove Git cleanliness, unpushed commits, accepted delivery/review evidence or explicit retention holds.

These are implementation gaps to address in separately authorized implementation Tasks. This report does not change source or activate any such Task.

## 5. Required capability gates before implementation acceptance

1. **Windows identity and deletion:** demonstrate stable file/parent identity; no-follow reparse-point handling; directory-handle-relative enumeration/deletion; exact resource root and generation checks; no path substitution/TOCTOU escape.
2. **Linux identity and deletion:** demonstrate descriptor-relative traversal/deletion (openat2/openat-family or an equivalently justified mechanism), mount/bind-mount boundaries, inode/link-count handling and parent identity checks.
3. **Common mutation exclusion:** prove all writers are inside the designated execution boundary, admission is closed, process containment is empty, writable capability is revoked, and no writable handle/descriptor can escape through inheritance, duplication, broker transfer or IPC.
4. **Content preservation:** complete manifest and preservation evidence for Git status, ignored/untracked files, nested repositories, submodules, LFS, unpushed commits, remote divergence, generated output and external artifact references.
5. **Hard links:** stable object grouping, reliable link count, complete in-resource name mapping, external alias refusal and durable per-unlink before/after accounting.
6. **Authorization:** AI-PM atomic reservation/issuance/consume by resource ID + generation; SEM relay only; Runner durable Prepared/consume/cleanup journal; stale claimant fencing.
7. **SEM release:** identify the authoritative source and transition that proves release/compensation completion, then bind it into AI-PM eligibility. Run terminality is insufficient.
8. **Recovery:** crash/fault-injection at every journal, boundary, inventory and unlink transition; same-generation retry only for proven no-mutation abort; new generation after any destructive mutation.
9. **Resource scope:** remove/disable repository_mirror from the V1 cleanup path; caches/mirrors require a separate policy and dependency contract.
10. **Retention/admission:** do not treat the legacy 30-day value as deletion authority; implement evidence-driven retention separately from disk-pressure admission throttling.

## 6. Disposition

- DEV-TASK-013/014 approved design decisions: unchanged.
- DEV-REVIEW-022 cross-document consistency PASS: unchanged.
- Windows Runner PR #12: still a useful partial safety correction, but open/unmerged and not V1 cleanup conformance.
- Windows/Linux V1 cleanup capability: **NOT DEMONSTRATED**.
- Protocol freeze: **NOT AUTHORIZED**.
- Implementation, tests, host operations, physical cleanup, merge, release and deployment: **NOT AUTHORIZED**.

This assessment is static GitHub source inspection only. It does not claim platform runtime behavior, independent security assurance or test results.
