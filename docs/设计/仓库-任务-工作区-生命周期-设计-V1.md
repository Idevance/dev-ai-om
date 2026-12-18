# Repository and Task Workspace Lifecycle Design V1 — Proposal

- Date: 2026-12-12
- Governing Task: DEV-TASK-013
- Status: **Owner-approved design baseline (2026-12-12); not an approved runtime contract**
- Input: DEV-TASK-012 discovery report, pinned to AI-PM, SEM, Windows Runner, Linux Runner and MCP baselines.
- Scope: domain ownership, Git workspace lifecycle, continuation, recovery and cleanup eligibility.
- Exclusions: implementation, protocol/API/DB migration, physical cleanup, fixed TTL, multi-Harness concurrency.

## 1. Executive proposal

Do not model every directory as one generic Workspace. Keep separate identities for repository analysis cache, repository mirror, Task Git Worktree, Runner execution directory, process containment and evidence storage.

Proposed defaults:

1. AI-PM owns business identity, Task↔Repository authorization, Run/Attempt association, immutable base snapshots, retention holds and cleanup authorization.
2. Each Run attempt receives an isolated writable Worktree per Repository. A retry does not silently reuse the previous Run's writable tree.
3. Same-Task continuation is an explicit handoff that creates a new Run Worktree from an accepted handoff commit or an explicitly selected preserved artifact. Dirty state is never silently inherited.
4. Runner owns host-local directory preparation, process containment and local filesystem safety checks. Runner does not decide business retention.
5. SEM transports opaque execution/release/cleanup coordination facts. SEM is not a planner, Git executor, filesystem owner or cleanup policy authority.
6. Cleanup requires AI-PM authorization bound to an immutable resource identity and a final Runner-side safety check. Disk pressure can trigger reporting, never authorization.
7. The current one-Harness-execution-slot-per-Computer constraint remains unchanged.

This is a target proposal, not a description of current implementation.

## 2. Resource model and ownership

| Resource | Identity | Owner | Purpose |
|---|---|---|---|
| Repository | repository_id | AI-PM | Business/project association and remote identity |
| Repository analysis cache | repository_id + generation | AI-PM | Read-oriented bare clone; never a Task working tree |
| Repository mirror | repository_id + generation | Repository capability; policy from AI-PM | Long-lived bare mirror, not writable Task state |
| Task↔Repository binding | task_id + repository_id + version | AI-PM | Authorization input, frozen into Run snapshot |
| Run repository snapshot | run_id + repository_id | AI-PM | Immutable access/base facts for one Run |
| Task branch lineage | task_id + repository_id + lineage_id | AI-PM association; Git mutation delegated | Logical integration branch, not a shared checkout |
| Run Worktree | worktree_id | Repository/Git capability | One writable checkout for one Run attempt |
| Runner execution directory | execution_workspace_id | Runner | Host-local Harness profile/delivery directory |
| Process containment | process_execution_id | Runner | Process lifecycle and positive-empty evidence |
| Evidence bundle | evidence_id | AI-PM evidence authority | Durable delivery, logs and review evidence |
| Cleanup authorization | cleanup_authorization_id | AI-PM | One-time authorization bound to exact resource generation |

A Task may bind multiple repositories. Its logical working set is an aggregate container, but each repository Worktree has its own identity, Base SHA and fencing. A Runner execution directory may contain a manifest and multiple Worktrees, but is not itself a Git Worktree and may exist without one.

Never conflate Run ID with Worktree ID; SEM execution/delivery/binding with business Attempt; Runner process with execution directory; evidence_dir with Workspace identity; process exit with cleanup authorization; or Task branch name with exclusive checkout ownership.

## 3. Run snapshot and Git baseline

At Run claim, AI-PM freezes for each bound Repository: repository_id and binding version; canonical remote identity; selected base ref; resolved immutable base_commit_sha; permitted access mode and current authorization intersection; Task branch lineage; and whether a writable checkout is required.

The immutable Base SHA is the reproducibility anchor. A moving branch name alone is insufficient. If the remote branch advances after claim, the active Run remains anchored to its recorded SHA. A later Run may choose a newer base only through a new claim snapshot and explicit rebase/continuation policy.

## 4. Worktree allocation and continuation

### 4.1 Isolation

Each Run attempt receives its own writable Worktree per Repository. A Worktree is exclusively claimed by one Run at a time. Two Runs must never write to the same checkout or share a branch working directory concurrently.

The stable Task branch is a logical integration target, not a directory-sharing mechanism. Two candidate Git strategies were evaluated. The Owner-approved baseline is a unique branch per Run attempt, followed by explicit handoff/acceptance into the Task lineage.

### 4.2 Same-Task continuation

Continuation is a new Run with a new Worktree identity. It must explicitly select one source:
- Accepted commit handoff: previous Run's accepted commit SHA becomes the new base (recommended default).
- Owner-approved preserved snapshot: a durable content-addressed snapshot is explicitly selected.
- Rework from original/new base: new Run starts from a selected base and receives prior review findings as context.

A continuation request names the source Run/Worktree and handoff artifact. It must not infer directory reuse merely because Task IDs match.

### 4.3 Dirty and unpushed state

Uncommitted changes protect a Worktree from automatic deletion. A clean Git status is not sufficient proof of safety: unpushed commits, ignored/untracked files, generated artifacts, LFS objects, submodules and external sidecars may still matter.

If dirty or unpushed state exists, preserve it, explicitly export/snapshot it, or request human resolution. Never discard implicitly on launch failure, admission rejection, timeout, retry or process exit.

## 5. Proposed lifecycle states

### Run Worktree

Requested → Provisioning → Ready → InUse → HandoffPending → Retained.

Exception and cleanup states: ProvisioningFailed, Quarantined, CleanupEligible, Cleaning, Cleaned, CleanupFailed, NeedsHuman.

A partial provisioning failure is preserved until recovery proves whether retry or abandonment is safe. Identity conflict, path substitution, unknown process ownership or corrupt manifest enters Quarantined. A cleaned identity is never reused for a newly created directory.

### Runner execution directory

Absent → Preparing → Prepared → BoundToExecution → ProcessExited → Retained.

Cleanup is a separate lifecycle: CleanupEligible → Cleaning → Cleaned. Preparation may precede process admission. Admission/bootstrap failure does not prove the directory was newly created or exclusively owned by that attempt; preserve it unless a create-ownership token proves otherwise. This aligns with the data-safety correction in Windows Runner PR #12, which is still an unmerged candidate at the discovery baseline.

### Process containment

Process containment has its own lifecycle and positive-empty proof. Runner must prove the process tree/cgroup/Job Object is empty and its fencing boundary closed before releasing the local execution slot. This does not authorize deleting the execution directory or Worktree.

## 6. Manifest and durable identity

Every Runner-managed execution directory and provisioned Run Worktree requires a durable manifest. Logical fields:

- schema_version, resource_id and resource_kind;
- project_id, task_id, run_id and attempt_no;
- repository_id, binding_version and run_snapshot_id;
- remote fingerprint without credentials;
- base_ref, base_commit_sha, branch_ref and branch_lineage_id;
- runner_id, computer_id and profile_id;
- opaque SEM execution/delivery correlation where applicable;
- created_at, updated_at, state and last_transition_id;
- owner_generation and fencing_token;
- canonical path plus platform-specific filesystem identity evidence;
- timestamped dirty-state and unpushed-commit observations, including observation limitations;
- durable evidence references and opaque retention-hold references;
- cleanup_authorization_id only while an authorized cleanup attempt is active.

Never store credentials or raw secrets. A path string alone is not identity: implementation must bind filesystem object and parent identity, and detect symlink/reparse-point substitution.

## 7. Replay, fencing and crash recovery

- Provisioning/binding is idempotent by immutable resource ID plus generation, not path alone.
- Replayed delivery returns the existing resource result; it cannot create a second owner or trigger destructive rollback.
- A different Run cannot claim an in-use Worktree without explicit handoff and fencing-token advance.
- Stale operations with an old generation/token are rejected.
- On Runner restart, reconcile manifest, process-containment journal, SEM correlation and actual filesystem identity before reuse or cleanup.
- Unknown process/filesystem/manifest state fails closed into Quarantined or NeedsHuman.
- Partial provisioning is recoverable only after proving no process uses the path and no competing owner holds it.
- Cleanup is two-phase: persist Cleaning intent and consume authorization before deletion; after restart verify actual absence and persist a Cleaned receipt. Partial deletion becomes CleanupFailed with tombstone/accounting retained.

## 8. Cleanup eligibility: conjunctive gates

A candidate is eligible only when every applicable gate is true:

1. Business terminality: Task/Run lifecycle permits release and no active/rework attempt references the resource.
2. Infrastructure release: SEM release/compensation is complete. For SEM-dispatched Runs, sem_released_at or its future ratified equivalent must be present; terminal Run state is insufficient.
3. Process emptiness: Runner positively verifies containment empty and fencing closed.
4. Delivery durability: required output, logs, checksums and delivery evidence are durably stored and addressable.
5. Review/incident holds: no pending review, appeal, investigation, incident or explicit retention hold exists.
6. Git preservation: no uncommitted, untracked, unpushed or unexported work will be destroyed. Unknown state means preserve or human decision.
7. Resource identity: manifest, resource ID, path and filesystem identity match; no path substitution is detected.
8. Dependency references: no Task/Run, Worktree, mirror, cache or evidence object still depends on the resource.
9. Authorization freshness: authorization is current, scoped to exact resource and generation, and not previously consumed.
10. Runner local check: immediately before deletion, Runner independently rechecks local safety facts and may refuse even with valid authorization.

All gates are conjunctive. Unknown is not true. A failed or unknown gate yields Retained, Quarantined or NeedsHuman, never deletion.

The existing 30-day constant is historical candidate-staging behavior, not an Owner-approved retention policy. V1 proposes no fixed TTL. Disk pressure may emit telemetry or rank candidates for operator attention; it may not create authorization, bypass holds or trigger deletion.

## 9. Cross-service responsibility

- AI-PM decides whether a business resource may be reclaimed and issues opaque one-time authorization after business/evidence gates.
- SEM correlates/transports execution and release facts. It does not decide Task retention or access host paths.
- Runner verifies exact local identity and process emptiness, performs only the authorized operation, and returns a durable cleanup receipt or refusal.
- MCP exposes authorized AI-PM operations; it never receives arbitrary filesystem deletion authority.
- Git provisioning is performed initially by a Runner-controlled adapter behind a Repository capability contract. It is not assigned to SEM; a dedicated Repository service may replace the adapter later without changing Task/Run semantics.

## 10. Failure/refusal matrix

| Condition | Required behavior |
|---|---|
| Duplicate delivery/replay | Return existing identity; no duplicate owner or destructive rollback |
| Bootstrap/admission failure | Retain pre-existing or ownership-ambiguous directory |
| Process exit but SEM release pending | Retain; await release compensation |
| Run terminal but review pending | Retain under review hold |
| Dirty or unpushed Worktree | Preserve/export/NeedsHuman; no cleanup |
| Path or file identity mismatch | Quarantine and refuse |
| Process containment uncertain | Retain; do not release slot or clean |
| Manifest missing/corrupt | Quarantine; recover only from durable independent evidence |
| Partial delete/crash during delete | CleanupFailed; retain tombstone/accounting and reconcile before retry |
| Disk pressure or TTL elapsed | Candidate/report only; never authorization |

## 11. Alternatives

- One shared writable Worktree per Task: rejected as default because retries, parallel Runs, dirty state and crash recovery have ambiguous ownership.
- One writable Worktree per Run attempt: recommended baseline; clear ownership and provenance, at the cost of disk and explicit handoff.
- One Worktree per Task with serialized leases: possible future optimization, but requires lease renewal, fencing and strict one-writer enforcement; not V1.
- Runner-owned business cleanup policy: rejected because Runner lacks Task/review/acceptance semantics.

## 12. Owner decisions — resolved by DEV-DECISION-PACKAGE-006

The six lifecycle decisions in this section are resolved by Owner approval on 2026-12-12. The accepted defaults are: (1) Runner-controlled Repository capability adapter for initial Git provisioning, behind a replaceable capability contract; (2) unique branch per Run attempt with explicit handoff/acceptance; (3) human resolution first for dirty/unknown work, with snapshot/export deferred to separate design; (4) aggregate execution directory as container only, with independently identified/fenced Worktrees; (5) cross-host reconstruction from Git commits and explicit artifact references by default; (6) evidence-driven retention, with no fixed TTL as deletion authority. See [DEV-DECISION-PACKAGE-006](../dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md) for rationale and boundaries.

## 12. Historical decision list (resolved; retained for traceability)

The alternatives and recommendations below are preserved as decision history only. They are superseded by the accepted choices in §12 above and DEV-DECISION-PACKAGE-006; do not treat these historical recommendations as unresolved or authoritative.

1. Git provisioning owner: dedicated Repository capability/service or Runner adapter. Recommendation: isolate behind a Repository capability contract; select concrete owner after capability comparison.
2. Branch strategy: unique per-Run attempt branch or temporary branch plus explicit handoff. Recommendation: unique per-Run branch and explicit handoff.
3. Dirty-work preservation: snapshot/export or mandatory human resolution. Recommendation: human resolution first; design snapshot/export separately.
4. Multi-repository layout: aggregate execution directory containing independent Worktrees or independently scheduled repository resources. Recommendation: aggregate directory as container only; each Worktree remains independently identified/fenced.
5. Cross-host continuation: move/restore Worktree bytes or reconstruct from Git commits plus explicit artifacts. Recommendation: reconstruct by default; no implicit host-directory migration.
6. Retention policy: fixed TTL or evidence-driven retention. Recommendation: no fixed TTL until usage/evidence and product policy are reviewed.

## 13. Implementation gates (not authorized here)

Before implementation: exact-blob consistency review across DEV-TASK-013/014 and DEV-DECISION-PACKAGE-006; confirmation of the AI-PM/SEM/Runner ownership contract including sem_released_at; independent security review of path identity, symlink/reparse-point, TOCTOU, replay/fencing and partial deletion; concrete Windows/Linux capability evidence; separate implementation Tasks with explicit activation; platform-specific acceptance and fault-injection tests. Owner approval of the 13 design decisions is complete; these remaining gates are not waived.

No implementation, API/DB/protocol migration, fixed retention policy, physical deletion, PR merge, release or deployment is authorized by this proposal.


## 14. Owner approval and consistency boundary

Owner approval of DEV-DECISION-PACKAGE-006 on 2026-12-12 ratifies the six lifecycle decisions and the cross-task consistency rules. This document is now the accepted design baseline, but it remains a proposal with respect to runtime implementation. No API/DB schema, wire format, protocol freeze, implementation, tests, destructive Git/filesystem operations, physical cleanup, merge, release or deployment is authorized. The next step is exact-blob consistency review against DEV-TASK-014 V1.3 and the approved decision package, followed by separate security/capability gates.


## 7. Owner decision amendment — multi-Task parallel execution (2026-12-16)

**Governing decision:** [DEV-DECISION-008 — Multi-Task Parallel Execution on a Computer](../dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md).

The former §1 item 7 statement that one Harness execution slot per Computer remains unchanged is superseded. Idevance V1 supports multiple independent Task/Run executions concurrently on one Computer, subject to resource-aware admission and atomic reservations. Each Run Attempt MUST retain its own execution Workspace, per-repository writable Git Worktree and unique branch, Harness Session, process-containment identity, and durable journal. Different executions MUST NOT share writable Workspace/Worktree state.

All other approved lifecycle rules remain unchanged: one Worktree per Run Attempt and Repository; explicit continuation/handoff; dirty or uncertain work preservation; multi-repository aggregate containers with independently identified child Worktrees; evidence-driven retention; AI-PM cleanup authorization; Runner local safety enforcement. Disk pressure may throttle new admission but never authorizes deletion.

This amendment changes the concurrency target only. It does not establish that Windows or Linux Runner currently implements concurrent supervision, nor does it authorize runtime/API/DB changes or implementation.
