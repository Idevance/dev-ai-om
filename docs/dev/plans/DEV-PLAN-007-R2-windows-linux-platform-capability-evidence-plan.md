# DEV-PLAN-007-R2 — Windows / Linux 平台清理能力证据计划

- Date: 2026-12-12
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Related Tasks: [DEV-TASK-056](../tasks/DEV-TASK-056-ws0-contract-ratification-closeout.md), [DEV-TASK-059 Windows Runner](../tasks/DEV-TASK-059-ws3-windows-runner-cleanup-enforcement.md), [DEV-TASK-060 Linux Runner](../tasks/DEV-TASK-060-ws4-linux-runner-cleanup-enforcement.md), [DEV-TASK-062 Conformance](../tasks/DEV-TASK-062-ws6-cross-platform-conformance-fault-injection.md)
- Governing design: [V1.3.1 Owner-approved bounded amendment](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md), especially R-2 / R-16
- Status: **Evidence-plan candidate · Not platform sign-off · Not implementation-authorizing**
- Authorization: Documentation only. No source changes in implementation repositories, test execution, host probes, host operations, filesystem mutation, destructive tests or physical cleanup.

## 1. Purpose

DEV-REVIEW-023 R-2 requires evidence that the selected platform can establish both:

1. **Mutation exclusion:** after a resource's cleanup boundary is frozen, no process outside the authorized cleanup operation can create, modify, rename, replace or otherwise mutate objects inside that resource.
2. **Writable handle/descriptor non-escape:** no writable handle or descriptor opened before or during the freeze can continue mutating the resource through an inherited, duplicated, transferred or externally retained reference.

Process containment is a separate prerequisite, not a substitute for either property. A Windows Job Object reporting zero members or a Linux cgroup reporting `populated=0` does not by itself prove that no external process retains a writable file handle/descriptor.

This plan defines evidence needed before WS-3/WS-4 destructive enforcement can be considered. It does not select an unproven security mechanism or certify either platform.

## 2. Current source evidence and limitations

### Windows

Current inspected main: `Idevance/window-runner main@1203a07472177485f56e3d086225e2fc8f06b460`.

- `WindowsProcessContainment.cs` blob `ce255e243bbafcf81ffc91713e19e85abf95da79` and tests `WindowsJobObjectMembershipTests.cs` blob `2904d3c5280913a3f52d951b515f24f59047294b` establish useful Job Object membership observations and fail-closed handling of incomplete/failed queries.
- `ContainmentHandleP1RegressionTests.cs` blob `759d430889f57e09733c78bc22a747b41d6a6a11` covers a descendant surviving its root process; “handle” refers to the process-containment handle, not arbitrary writable file handles.
- `FileSystemWorkspacePreparer.cs` blob `93d77ed100132d5bc2e3ca974bda84237f752845` has a lexical path/root check followed by recursive directory deletion for an admission rollback path. This is not a reparse-aware, per-resource fenced cleanup implementation.
- `FileExecutionJournal.cs` blob `2dd8d9bb366c3150cdd28d68036835d0126e9c51` appends JSONL events but the inspected implementation does not establish a power-loss durable flush contract.
- `FileExecutionStateStore.cs` blob `b8cf326f4dd7c3c033bf80ea08bcecb63a82877a` stages and flushes state before atomic replacement, but its own comment says power-loss crash durability has not been validated.

**Current conclusion:** process-containment evidence exists; per-resource mutation exclusion, arbitrary writable-handle non-escape, alias-safe deletion and cleanup-journal durability are not demonstrated.

### Linux

Current inspected main: `Idevance/linux-runner main@59380b34a1fdeb2d187099718250fb8d8927a37e`.

- `src/cgroup.rs` blob `0799795beeb439f624deff882e17c9223d4d8bc4` verifies cgroup v2 `cgroup.events populated` and `cgroup.procs`; the containment store writes a temporary file, calls `sync_all`, renames it and syncs the parent directory.
- `src/execution.rs` blob `b6c4185a9059f584566a68f4947e474c64efc6e1` and `tests/exec_gate_behavior.rs` blob `7fcff7e8e285973f8c2198cd74f1e0f55f238b2a` establish close-on-exec hygiene for the helper/provider launch path, including unrelated and high-numbered inherited descriptors.
- The exec-gate tests do not prove that an unrelated process cannot retain or receive a writable Workspace descriptor through fork, duplication, `SCM_RIGHTS`, another broker or another same-identity process.
- Existing real cgroup acceptance report `LNX-07-REAL-CGROUP-ACCEPTANCE-REPORT.md` blob `46e4b87c5e326daf6d268afa2582964d8bf13b8b` records a WSL2/container cgroup v2 run; systemd was not present. It is not bare-metal systemd-host certification.
- No implemented cleanup path using `openat2` was observed in the inspected source tree. V1.3.1 requires an explicit kernel floor, resolution policy and fail-closed fallback.

**Current conclusion:** process-containment and launch-FD hygiene evidence exists; all-process writer exclusion, arbitrary descriptor non-escape, filesystem allowlist and cleanup traversal safety are not demonstrated.

## 3. Windows evidence plan — DEV-TASK-059

A Windows capability report must cover each supported Windows build and each supported filesystem independently. NTFS evidence cannot be silently generalized to ReFS, or vice versa.

| ID | Required evidence | Minimum challenge / refusal case | Acceptance condition |
|---|---|---|---|
| WIN-CAP-01 | OS build, service identity, privilege model, volume/filesystem type and mount configuration | Unknown OS/filesystem profile | Unknown profile is unsupported and refuses cleanup. |
| WIN-CAP-02 | Per-resource provisioning boundary and writer admission control | A new process under the interactive-user identity attempts create/write/rename while the resource is frozen | The write is denied or the resource remains non-cleanable; no bypass through the existing interactive-user model. |
| WIN-CAP-03 | Pre-existing writable handle inventory/closure or a mechanism proving such handles cannot survive the freeze | A process opens a writable handle before freeze and holds it across authorization | Freeze cannot succeed while the handle can still mutate; otherwise refuse and retain. |
| WIN-CAP-04 | Handle inheritance, duplication and transfer boundary | Child inherits a handle; another process receives a duplicated handle; broker/IPC path attempts handle transfer | No external writable reference can mutate after freeze; unknown transfer path means refuse. |
| WIN-CAP-05 | Exact Job Object membership proof | Query fails, returns an incomplete PID list, or the root exits while a descendant survives | Only a successful complete query with zero members is process-empty evidence. |
| WIN-CAP-06 | Reparse-aware object identity and parent identity validation | Symlink/junction/reparse replacement, volume mount point or parent replacement during traversal | Object/parent identity mismatch refuses; traversal never follows an unapproved reparse target. |
| WIN-CAP-07 | Path alias and namespace coverage | 8.3 short name, ADS, trailing dot/space, reserved device name, case-fold collision and `\\?\` normalization | Alias ambiguity is detected or excluded; ambiguity never maps to an authorized target. |
| WIN-CAP-08 | Hard-link and filesystem-object boundary | A file has an external hard link or link count changes during preparation | External references are preserved or the resource is retained; no assumption that deleting one path deletes an isolated object. |
| WIN-CAP-09 | Journal durability and recovery | Process crash/power-loss simulation at every durable boundary | Required ordering and recovery proof are demonstrated on the declared filesystem; otherwise the capability is unsupported. |

**Windows profile must explicitly resolve:** whether a dedicated service identity is mandatory; how the existing interactive-user Runner/Harness model is fenced; how already-open handles are found or prevented; whether broker/IPC duplication is in scope; NTFS/ReFS differences; exact file-ID and reparse-point strategy; journal flush semantics.

No mechanism may be declared sufficient merely because a DACL was applied or the Job Object is empty. The evidence must show that the complete set of potential writers and writable references is closed.

## 4. Linux evidence plan — DEV-TASK-060

A Linux capability report must bind every claim to an exact kernel build, cgroup v2 delegation profile, mount namespace and filesystem type. NFS and unsupported network/distributed filesystems are excluded by default.

| ID | Required evidence | Minimum challenge / refusal case | Acceptance condition |
|---|---|---|---|
| LNX-CAP-01 | Kernel floor, cgroup v2 mount and delegated subtree properties | cgroup v1, hybrid/unknown mount, missing controller/control file or unavailable delegation | Unsupported profile refuses; no fallback to PID-only containment. |
| LNX-CAP-02 | Exact process-empty proof | Provider exits while descendant remains; `populated` and `cgroup.procs` disagree or are unreadable | Require exact cgroup `populated=0` and empty `cgroup.procs`; any inconsistency is Uncertain. |
| LNX-CAP-03 | Writer identity and admission boundary | Same-UID process or a process outside the cgroup attempts to mutate the frozen resource | Mutation is denied or independently detected before consume; otherwise refuse. |
| LNX-CAP-04 | Pre-existing descriptor inventory/closure | A process holds a writable descriptor before freeze and exits/leaves the cgroup while another process retains a duplicate | No surviving external writable reference can mutate; otherwise refuse. |
| LNX-CAP-05 | Descriptor inheritance and transfer | `fork`/exec inheritance, `dup`, `SCM_RIGHTS`, Unix socket broker and descriptor passing | Every transfer path is prevented or covered by an enforceable writer boundary; helper-only CLOEXEC tests are insufficient. |
| LNX-CAP-06 | `openat2` path resolution profile | Symlink/magic-link traversal, mount crossing, path escape, unsupported syscall/flags | Declare kernel floor and selected flags; require `RESOLVE_BENEATH` plus `RESOLVE_NO_XDEV`, `RESOLVE_NO_SYMLINKS`, `RESOLVE_NO_MAGICLINKS` where required by the boundary; unavailable flags cause refusal, not weaker fallback. |
| LNX-CAP-07 | Mount and filesystem allowlist | Bind mount, mount namespace replacement, overlay/union filesystem, NFS or unknown filesystem | Device/mount identity remains stable and the filesystem is explicitly supported; otherwise refuse. |
| LNX-CAP-08 | Inode/hard-link/object identity | Hard link outside the boundary, link count change, inode replacement or parent replacement | Identity and link-count rules are proven for the filesystem; uncertainty retains the resource. |
| LNX-CAP-09 | Journal durability | Crash between journal write, file sync, rename and parent-directory sync | Recovery is monotonic and never replays destructive action; missing/ambiguous evidence remains quarantined. |

**Linux profile must explicitly resolve:** minimum kernel and `openat2` support; exact resolution flags; cgroup v2 delegation; filesystem/mount allowlist; writer UID separation; descriptor inheritance/transfer prevention; bind-mount and namespace boundaries; inode/link-count semantics; journal durability.

The existing exec-gate tests provide useful evidence for the helper's own descriptor hygiene. They do not prove that all external writers or already-open descriptors have been fenced.

## 5. Shared evidence record

Each eventual platform report must include:

- exact repository commit and relevant file/test blobs;
- OS build or kernel release, filesystem type, mount options and namespace/delegation profile;
- service identity, privileges, writer identities and provisioning boundary;
- exact fixture source/revision and disposable fixture lifecycle;
- probe/test command, complete raw output, exit code and expected failure/refusal result;
- evidence digest, timestamp and producer identity;
- unsupported cases and explicit refusal behavior;
- independent reviewer disposition for the exact evidence revision.

Design specification, static source inspection, unit/integration tests, isolated platform probes and production-host certification are distinct evidence classes. One cannot substitute for another.

## 6. Execution and authorization gates

1. **Current phase:** documentation and read-only source reconciliation only. This plan is the deliverable; no probe or test has been executed.
2. **Probe preparation:** DEV-TASK-059/060 must separately define disposable isolated fixtures, exact environment profile and cleanup of those fixtures. A future Owner authorization must explicitly permit the exact test execution and environment.
3. **Platform evidence:** each platform must pass its own evidence matrix. Windows proof does not authorize Linux; Linux proof does not authorize Windows.
4. **Independent review:** exact platform evidence and source revision must be reviewed independently.
5. **Implementation:** WS-3/WS-4 remain Proposed / Not Authorized until unified contract confirmation, platform capability evidence, independent review and separate implementation authorization are satisfied.

At every stage, unknown, unsupported, untested or contradictory evidence means **refuse / retain / quarantine**. Do not relax a safety gate to make a platform pass.

## 7. Explicit non-authorization

This plan does not authorize:
- running the probes or tests described above;
- changing Windows service identity, ACLs, privileges, systemd units, cgroups or host configuration;
- changing implementation repositories;
- creating or deleting files outside disposable fixtures explicitly approved in a future authorization;
- deleting real Run Worktrees, Runner execution directories, caches or mirrors;
- protocol freeze, schema/API migration, merge, release or deployment.
