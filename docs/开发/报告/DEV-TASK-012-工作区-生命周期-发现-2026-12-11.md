# DEV-TASK-012 — Repository and Workspace Lifecycle Discovery

- Date: 2026-12-11
- Task: DEV-TASK-012
- Status: Discovery delivered; **In Review**
- Scope: read-only source/documentation inspection across AI-PM, SEM, Windows Runner, Linux Runner and MCP
- Target baselines:
  - `Idevance/ai-pm`: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - `Idevance/sem`: `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`
  - `Idevance/window-runner` main: `1203a07472177485f56e3d086225e2fc8f06b460`
  - `Idevance/linux-runner`: `59380b34a1fdeb2d187099718250fb8d8927a37e`
  - `Idevance/mcp`: `4343c87d5008f749d8bb6e38d16f67862f226a40`
- Method: GitHub source and documentation inspection only. No target-repository source was modified; no build/test/runtime/filesystem operation was executed.

## 1. Executive findings

1. **There is no single cross-platform Repository/Task Workspace lifecycle today.** AI-PM has Repository/Task/Run associations, repository snapshots, a bare-clone cache for repository analysis, and a database-only reclamation ledger. Windows Runner has a local per-execution directory preparer. Linux Runner has process/cgroup containment and evidence directories, but no implemented Workspace manager. SEM and MCP do not own host filesystem workspaces.
2. **Repository analysis cache, repository mirror, Task branch, Run repository snapshot and Runner execution directory are different resources.** They must not be represented by one generic `workspace` object.
3. **AI-PM's current reclamation path is metadata-only.** The source explicitly says the physical adapter-driven reclamation rounds were removed with the local executor path. Candidate staging/claim/revalidation/bookkeeping remain; there is no active filesystem deletion worker in this module.
4. **A cleanup eligibility gap exists for SEM-dispatched Runs.** The current reclamation predicates check legacy `executor_session` / `task_run_cleanup` facts but do not check `sem_released_at`. The SEM dispatch path uses `executor_kind='sem'`; the migration separately records `sem_released_at`. This is not an active physical-deletion defect today because the deletion worker is absent, but it is a blocking design/implementation gap before reclamation can be re-enabled.
5. **Windows mainline has two concrete workspace safety defects addressed by PR #12, but the PR is still unmerged.** Mainline's discard guard does not require exactly `profileId/deliveryId` depth and can delete a profile root; launch/admission failure rollback can also discard a pre-existing reused workspace. PR #12 changes both behaviors. Its path checks remain lexical and do not claim protection against malicious junction/reparse-point replacement or all TOCTOU races.
6. **No source evidence proves protection of uncommitted/unpushed work across the complete lifecycle.** The current AI-PM staging predicates check Run terminality and legacy process-cleanup rows, not Git dirty state, unpushed commits, accepted delivery evidence, or explicit retention holds. The absence of a deletion worker currently prevents this from becoming an active filesystem deletion path.

## 2. Ownership and capability matrix

| Area | AI-PM | SEM | Windows Runner | Linux Runner | MCP |
|---|---|---|---|---|---|
| Project / Task / Run business identity and status | Authoritative | Opaque correlation only | No business Task semantics | No business Task semantics | Exposes authorized AI-PM operations |
| Project Repository and Task↔Repository binding | Authoritative | No | No | No | No |
| Repository analysis bare clone/cache | Owns cache policy and read-only Git analysis | No | No | No | No |
| Per-Run repository baseline/access snapshot | Authoritative | Opaque execution correlation | No | No | No |
| Host execution directory | No local filesystem ownership in SEM dispatch path | Routes opaque execution | Creates a directory for a profile/delivery | Not implemented | No |
| Process lifecycle / containment | Consumes evidence; business decisions remain here | Infrastructure dispatch/binding/release | Windows process/Job Object supervision | Linux process/cgroup core | No |
| Workspace deletion authorization | Business/policy authority should remain here; current cross-system contract not frozen | Transport coordination only | Must enforce locally | Not implemented | No |
| Physical workspace cleanup | No active filesystem worker found | No host filesystem access | Explicit local primitive exists; no approved cross-system authorization contract | No Workspace cleanup implementation | No |

Authority documents consistently separate AI-PM business Run/attempt, SEM infrastructure Execution/delivery/binding/release, and Runner local process truth. SEM's D-05 is still a detailed design draft, not a ratified implementation contract.

## 3. AI-PM current state

### 3.1 Repository and Task association

- `crates/pm-application/src/task_repository_binding.rs` binds a Task only to a Repository belonging to the same Project and in `verified` state. The write is idempotent and audited. The code comments state that binding changes affect future claims; `task_run_repository` freezes the association at claim time.
- `crates/pm-application/src/repo_access.rs` builds a per-Run repository-access snapshot from Task-bound, verified repositories. Execution-time authorization is the intersection of the immutable snapshot and current Repository/Project status.
- `crates/pm-application/src/run_dispatch/claim.rs` creates/claims a Delivery Run, increments its task-local `attempt_no`, captures repository baselines and access policy in the Run snapshot, and assigns the Task branch `task/<task-id-prefix>` if one is not already set.
- `crates/pm-application/src/run_dispatch/port.rs` contains `workspace_path_for(repository_id, name)`, which deterministically returns `repos/<safe-name>-<repository_id>`. This is a path-generation helper; it is not evidence that AI-PM creates or owns the corresponding host directory.
- The reclamation code reads `task_run_repository.workspace_path`, so a per-Run/per-Repository path is represented in the persistence model. The actual provisioning/checkout owner is not established by the AI-PM source inspected here.

### 3.2 Git clone/cache is not an execution workspace

- `crates/pm-application/src/git_access.rs` is explicitly a read-oriented Git subprocess wrapper. It supports remote-head inspection, bare clone, bare-cache fetch, and read-only Git inspection commands; it does not expose a `git worktree add` / checkout lifecycle.
- `crates/pm-application/src/repo_facts.rs` places bare clones under `AI_PM_REPO_CACHE_ROOT` or the OS temp directory (`ai-pm-repo-cache/repo-<repository_id>`). These are AI-PM-owned analysis caches, not mutable Task worktrees.
- `clone_bare` removes its destination on clone failure/timeout; `fetch_bare` refreshes the AI-PM cache. The source comments explicitly distinguish this cache from user working directories.

### 3.3 Reclamation ledger and important gap

- `crates/pm-application/src/workspace_reclamation.rs` declares `DEFAULT_RETENTION_DAYS = 30` and stages `run_worktree` / `repository_mirror` candidates. The constant is existing code, **not an Owner-approved product retention policy**.
- Staging is metadata-only. The module's own header states that physical adapter-driven reclamation rounds were removed with the local executor path; remaining operations are candidate staging, claim fencing, revalidation, completion/failure bookkeeping, and `needs_human` operator review.
- Worktree staging currently requires a terminal Run, `finished_at` older than the supplied retention interval, and no unfinished legacy `task_run_cleanup` row. Mirror staging additionally requires an archived Repository and completed Run-worktree reclamation records.
- **Missing SEM release gate:** migration `0060_sem_dispatch.sql` adds `sem_released_at` and documents that NULL means release compensation is still owed. `run_dispatch/sem_dispatch.rs` submits the Run to SEM and marks `executor_kind='sem'`. The current worktree staging and revalidation SQL do not check `sem_released_at`; they only gate on the old `executor_session` / `task_run_cleanup` fields. Therefore a terminal SEM-dispatched Run with no legacy executor_session can satisfy the current metadata staging predicate without proof that SEM/Runner release has completed. No physical deletion worker is present, so this is a latent eligibility-contract gap, not evidence that current production code is deleting those directories.
- The inspected predicates also do not establish Git cleanliness, pushed-commit status, accepted delivery/review state, or a durable hold preventing reclamation of valuable uncommitted/unpushed work.

## 4. Windows Runner

### 4.1 Mainline capability

At mainline `1203a074`, Windows Runner is a Desktop Agent Launcher + Process Supervisor. `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs` creates or reuses:

`<workspaceRoot>/<profileId>/<deliveryId>/`

Preparation is idempotent for a profile/delivery pair; an existing directory is reused and its contents are left untouched. The Runner does not clone a Repository or create a Git Worktree as part of this preparer. Profiles may instead use a fixed working directory, which is outside Runner-managed per-execution directory semantics.

### 4.2 Mainline safety findings

- Mainline `DiscardWorkspace` computes a relative path and rejects paths beginning with `.` or rooted paths, but it does not require exactly two managed path segments. A path equal to `<workspaceRoot>/<profileId>` is a descendant and can therefore be recursively deleted by this method.
- The mainline AgentLaunchService invokes discard on bootstrap failure / admission rejection. Since preparation may reuse a pre-existing directory, failure does not prove the directory was newly created or is exclusively owned by that invocation. Deleting it can destroy prior work or a concurrent replay's directory.

### 4.3 PR #12 candidate fix — not mainline

- [window-runner PR #12](https://github.com/Idevance/window-runner/pull/12), branch `fix/workspace-path-and-rollback-safety`, head `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`, contains:
  - DeliveryId and ProfileId path-segment validation;
  - full-path / relative-path checks requiring a strict profile/delivery descendant;
  - discard restricted to exactly two segments below the workspace root;
  - removal of automatic discard on bootstrap/admission failure, retaining Workspace for explicit cleanup.
- Exact-head CI run `48735410333` was previously verified SUCCESS (Core 89/89 and Windows 147/147 in both Release x64 and default-platform configurations; 472 test executions total). PR #12 remains OPEN/unmerged and awaits independent review / Owner acceptance.
- The path checks are lexical (`GetFullPath` / `GetRelativePath`). The PR does not claim to defend against hostile reparse-point/junction replacement or every TOCTOU race.
- The PR adds no Git clone/worktree operations, cleanup authorization protocol, TTL, or cross-platform contract.

## 5. Linux Runner

- Mainline `59380b34` contains a process execution core and cgroup v2 containment/journal, not a Workspace lifecycle manager.
- `src/execution.rs` defines `ExecutionParams.evidence_dir` as the absolute destination for identity evidence and captured output logs. An evidence directory is not a Workspace identity, provisioning contract, or ownership claim.
- `src/cgroup.rs` creates one child cgroup beneath a caller-supplied delegated Runner subtree and records containment states `Preparing`, `Active`, `Stopping`, `Clearing`, `Empty`, and `Uncertain`. The module explicitly does not launch processes and does not claim containment until the launch barrier attaches/verifies the process before exec.
- The process journal/reconciliation is durable and fail-closed: uncertain containment retains the boundary; terminal Empty is reverse-verified; Clearing provides two-phase terminal cleanup. This is process containment cleanup, not Git or Workspace deletion.
- The inspected Linux `src/` and `tests/` evidence contains no Repository clone manager, Git checkout/worktree manager, Workspace ownership/claim/reuse API, Workspace cleanup journal, or Workspace retention worker.
- `docs/architecture/CLI-AGENT-EXECUTION.md` proposes a per-execution Workspace policy and conceptual adapter methods (`prepare`, `cleanup`), but the document is an architecture proposal and explicitly defers exact traits until SEM contract freeze. It is not implementation evidence.
- The Linux design and current product constraints preserve one Harness execution slot per Computer; this discovery does not propose changing that constraint.

## 6. SEM and MCP

### SEM

- SEM README defines ownership of Runner enrollment/connection, execution dispatch, delivery/binding/release ledger and infrastructure observations. AI-PM remains authoritative for Project/Task/Run business state; Runner owns local process start/stop and OS evidence.
- `docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md` states that workspace/worktree backup is not introduced and a Workspace is not process-exit evidence.
- D-05 (`lifecycle-state-machines-and-crash-consistency-draft.md`) says Workspace is disposable and explicitly distinguishes AI-PM Run/attempt, SEM Execution/delivery/binding and Runner process. D-05 remains review-pending design, not an approved wire or runtime contract.
- No ratified SEM message in the inspected protocol set authorizes or describes a Workspace deletion operation. SEM should not become the business policy owner or interpret Task/Run semantics to decide cleanup.

### MCP

- MCP README and V1 architecture define MCP as the external Agent gateway to AI-PM-authorized Task/context/progress/result operations.
- MCP does not own repository clones, worktrees, Runner process lifecycle, workspace paths or cleanup. No workspace manager or filesystem operation was found in its described product boundary.

## 7. Cross-platform lifecycle and safety matrix

| Capability | AI-PM | Windows Runner main | Windows PR #12 | Linux Runner main | SEM / MCP |
|---|---|---|---|---|---|
| Repository entity / Task binding | Implemented | None | None | None | None |
| AI-PM bare clone analysis cache | Implemented | None | None | None | None |
| Deterministic per-repository path hint | Helper / DB association | N/A | N/A | N/A | N/A |
| Per-execution directory creation/reuse | No host provisioning | Implemented | Implemented | Not found | None |
| Git clone / checkout / worktree provisioning for execution | Not found in current Git adapter | Not implemented in preparer | Not implemented | Not found | None |
| Process containment and positive exit evidence | Consumes evidence | Windows Job Object / Supervisor | Same | Linux cgroup v2 core | SEM ledger; MCP none |
| Durable Workspace ownership / claim / replay fencing | Not established | Not established | Not established | Not found | Not found |
| Physical Workspace deletion worker | Not present in current module | Explicit primitive only | Explicit primitive only | Not found | Not found |
| Cross-system cleanup authorization | Not frozen | Not integrated | Not integrated | Not integrated | Not frozen |
| Git dirty / unpushed / accepted-delivery hold | Not proven in reclamation path | Not inspected/implemented | Not added | Not implemented | Not specified |
| Disk pressure → cleanup authorization | Not authorized by current design | No such authority | No such authority | No such authority | No such authority |

## 8. Recommended design direction for DEV-TASK-013

Do not start by designing one generic Workspace table or by adding Git operations to Runner. Define distinct resource identities and owners first:

1. **Repository record** — AI-PM business/project association and remote identity.
2. **AI-PM analysis bare clone cache** — AI-PM-owned, read-oriented cache; separate from execution.
3. **Task↔Repository binding** — AI-PM authorization scope, frozen into a Run's repository snapshot.
4. **Run repository snapshot** — immutable base-ref/base-SHA/access facts for each Run and each repository.
5. **Task branch** — current AI-PM source generates a stable Task-level branch name; its relationship to per-Run worktrees and same-Task continuation needs an explicit decision.
6. **Task Worktree / execution checkout** — mutable Git state with a clear owner, immutable identity, base SHA, branch, Run/attempt association, and a defined continuation/handoff rule.
7. **Runner execution directory** — host-local directory used by a selected Harness profile; not automatically equivalent to a Git Worktree.
8. **Process containment and evidence directory** — Runner-owned process identity/journal and output/evidence storage; cleanup follows process truth, not business completion alone.
9. **Repository mirror** — distinct long-lived bare mirror resource; its retention must wait for all dependent Run worktrees and accepted evidence holds.

Design questions to close:
- Is a writable Task Worktree per Task, per Run/attempt, or per Task continuation lineage? How does a retry preserve or isolate uncommitted work?
- For a Task with multiple repositories, is there one aggregate workspace root containing multiple independent worktrees, or independent workspace resources per repository?
- How do Task-level `git_branch` and Run-level repository snapshots/worktree paths relate across retries and rework?
- Which component provisions the actual Git clone/worktree: AI-PM-side repository service, Runner adapter, or a separate repository capability? Keep SEM as transport, not Git executor or planner.
- What durable manifest binds Task, Run/attempt, Repository, base SHA, branch, Worktree path, Computer, Runner, profile, delivery and process identity?
- How are duplicate delivery/replay, same-Task continuation, Runner restart, host replacement, partial provisioning and cross-platform path identity handled?
- What exact facts prove no process/containment remains, SEM release is complete, delivery evidence is durable, no review/incident hold exists, and no uncommitted/unpushed work is being destroyed?
- How are AI-PM cleanup authorization and Runner's last-moment local safety checks bound to exact resource identity and operation? Disk pressure may trigger reporting/candidate discovery, never authorization by itself.
- Is the existing 30-day default merely historical candidate-staging behavior, or should a new Owner-approved retention policy replace it? Do not silently promote it to a platform rule.
- How do we defend path resolution against symlink/reparse-point replacement and TOCTOU races on Windows and Linux?

## 9. Recommended ordering and gates

1. DEV-TASK-012 discovery delivered; request Owner review/acceptance.
2. DEV-TASK-013 design: define resource model, ownership, Git lifecycle, workspace state machine, manifest, recovery and cleanup eligibility. Keep it design-only.
3. DEV-TASK-014 design: define cleanup authorization, replay protection, Runner refusal matrix, SEM transport responsibilities, audit and failure reporting. Keep it design-only.
4. Only after design review and Owner approval should separate implementation Tasks be proposed. No implementation, protocol freeze, fixed retention policy, or physical deletion is authorized by this report.

## 10. Evidence index

### AI-PM — `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`

- `crates/pm-application/src/task_repository_binding.rs` — Task/Repository binding and verified status gate.
- `crates/pm-application/src/repo_access.rs` — Run repository access snapshot and execution-time intersection.
- `crates/pm-application/src/run_dispatch/claim.rs` — Run claim, attempt identity, repository baseline snapshot and Task branch assignment.
- `crates/pm-application/src/run_dispatch/port.rs` — `workspace_path_for` deterministic path helper.
- `crates/pm-application/src/run_dispatch/sem_dispatch.rs` — SEM dispatch path and persistent request idempotency.
- `crates/pm-application/src/workspace_reclamation.rs` — metadata-only candidate staging / claim / revalidation / bookkeeping.
- `crates/pm-application/src/git_access.rs` and `repo_facts.rs` — AI-PM-owned bare clone analysis cache and read-oriented Git operations.
- `migrations/0060_sem_dispatch.sql` — `sem_released_at` release compensation marker.

### SEM — `Idevance/sem` @ `73e64369`

- `README.md` — system ownership and implementation status.
- `docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md` — authority split and no Workspace backup.
- `docs/architecture/server-execution-management/lifecycle-state-machines-and-crash-consistency-draft.md` — D-05 lifecycle design draft; not ratified.

### Windows Runner — main @ `1203a074`; PR #12 @ `cdc3ced4`

- `AGENTS.md`, `README.md` — Runner authority and one-slot product boundary.
- `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs` — mainline path handling/discard behavior.
- `src-csharp/WindowRunner.Core/AgentLauncher.cs` — profile and launch orchestration.
- PR #12 changes `FileSystemWorkspacePreparer.cs`, `AgentLauncher.cs` and regression tests; exact-head CI run `48735410333` SUCCESS.

### Linux Runner — main @ `59380b34`

- `AGENTS.md`, `README.md` — Runner boundary and implementation readiness.
- `src/execution.rs` — process launch barrier, evidence directory and execution journal integration.
- `src/cgroup.rs` — cgroup containment, journal states and restart reconciliation.
- `docs/architecture/CLI-AGENT-EXECUTION.md` — proposed workspace policy; not implementation evidence.

### MCP — `Idevance/mcp` @ `4343c87d`

- `AGENTS.md`, `README.md`, `docs/architecture/smark-mcp-v1-architecture-baseline.md` — gateway-only responsibility; no Runner filesystem lifecycle.

## 11. Limitations

- This is a static source/documentation audit pinned to the commits above.
- No local builds, tests, Git operations, process inspection, Windows/Linux host acceptance, filesystem fault injection, or real workspace inspection was performed.
- Some architecture documents are drafts and are labeled as such; a draft is not treated as a frozen protocol or implemented behavior.
- The Windows PR #12 candidate is compared as a separate branch/PR artifact, not represented as mainline capability.
