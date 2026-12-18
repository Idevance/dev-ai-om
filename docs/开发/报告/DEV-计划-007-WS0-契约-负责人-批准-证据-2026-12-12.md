# WS-0 Cross-Repository Evidence and Gap Register — Historical Five-Boundary Snapshot

- Date: 2026-12-12
- Parent: [DEV-PLAN-007](../plans/DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Owner decision: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Owner-approved design source: [WS-0 Owner Resolution Package](../plans/DEV-PLAN-007-WS0-owner-resolution-package.md)
- Status: **Historical read-only source snapshot; superseded five-owner ratification model; unified Owner cross-repository confirmation pending**
- Authorization: Documentation/evidence mapping only. No source changes, API/DB changes, tests, host operations, filesystem mutation, protocol freeze, merge, release or deployment.

## 1. Executive disposition

The Owner-approved OR-01…OR-09 decisions are not yet reflected as a complete implemented cross-repository contract. The source review confirms several concrete mismatches and missing evidence:

1. AI-PM's current `sem_released_at` is set after a successful release-request response, after an observed already-released state, or after SEM NotFound. It is not proof of SEM release completion or Runner process-empty.
2. SEM's inspected release endpoint validates the requested execution/binding fence, writes a `release_log` row, sets `execution.infrastructure_state = release_requested`, and returns HTTP 202. The inspected handler does not dispatch to Runner, receive Runner process-empty evidence, or emit an authoritative terminal release-completion event.
3. AI-PM's legacy `workspace_reclamation` code explicitly documents that physical deletion execution was removed. Candidate staging still creates `repository_mirror` rows, which conflicts with the newly reaffirmed OR-08 candidate exclusion unless that legacy inventory path is explicitly separated from the V1 destructive-candidate selector.
4. Windows has useful Job Object membership observation, including fail-closed handling of incomplete/failed queries, but its workspace discard implementation remains path-based recursive deletion and is not a V1.3 cleanup implementation.
5. Linux has a substantial positive cgroup-empty proof (`cgroup.events populated 0` plus empty `cgroup.procs`) and launch-before-exec containment. These are process-containment facts only; the inspected Linux Runner sources do not provide the required Worktree/execution-directory filesystem inventory, descriptor non-escape, hard-link accounting or cleanup journal.
6. The inspected Repository/Git source set does not establish an independently ratified immutable `worktree_id`/resource-generation contract or the required preservation evidence interface.

**Conclusion:** Continue WS-0 contract refinement. Do not start WS-1…WS-6 implementation based solely on this review. All unsupported or unknown cleanup conditions remain Held/NotEligible.

## 2. Evidence reviewed

The paths and blob SHAs below identify the exact files read from the repositories' default branches during this review.

| Owner domain | Repository / source | Blob SHA | Direct finding |
|---|---|---|---|
| AI-PM | `crates/pm-application/src/workspace_reclamation.rs` | `f430ed9e2969baaa02c90baa5c968e6a286e2b52` | Metadata-only staging/ledger; source comment says physical deletion execution was removed; still stages worktrees and repository mirrors. |
| AI-PM | `crates/pm-application/src/run_dispatch/sem_dispatch.rs` | `3d3205134f559a5545d7ad15b859f57b39678132` | `release_terminal_round` marks `sem_released_at` after release acceptance, already-released snapshot, or NotFound. |
| AI-PM | `crates/pm-application/src/sem_execution.rs` | `fd2da676d62d84709b5a9b43bcd7f78456f85a25` | Current port exposes submit, snapshot read and release request; no distinct release-completion evidence operation is present in this port. |
| SEM | `crates/sem-infrastructure/src/execution_api.rs` | `070223570869e50bb58a95491a8831959c5f9caa` | Release endpoint accepts a bound/unbound fenced request and records `release_requested`; response is acceptance, not completion. |
| SEM | `apps/sem-server/src/main.rs` | `af9cd2d76fba277dbfb7ac2730cee0af5e3cdf9c` | Server assembles Platform↔SEM HTTP execution API and Runner identity channel; inspected startup does not establish an execution release worker or cleanup event projection. |
| SEM | `docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md` | `fb00e7b4414bc6efc9fc87f11541d62ad31f5193` | Correctly assigns local process supervision to Runner and infrastructure release facts to SEM; companion contract remains review-pending. |
| SEM | `docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md` | `a353eb76a6e3a5da60a22d7fe72497958e16d32b` | Draft defines execution/binding identity and opaque message boundary, but is review-pending and does not yet supply the approved cleanup release proof contract. |
| Windows Runner | `src-csharp/WindowRunner.Windows/WindowsProcessContainment.cs` | `ce255e243bbafcf81ffc91713e19e85abf95da79` | Job Object membership query reports failure for incomplete/failed observations; positive observed empty membership is available as a process fact. |
| Windows Runner | `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs` | `93d77ed100132d5bc2e3ca974bda84237f752845` | `DiscardWorkspace` uses `Directory.Delete(..., recursive: true)` after lexical full-path/root-relative checks; exceptions are swallowed. This is not handle-relative, manifest-bound deletion. |
| Windows Runner | `docs/architecture/SEM-INTEGRATION.md` | `bef53ecf1542395943765e2dcb98f45a984a12ca` | Integration document is a draft and explicitly requires final SEM contract mapping; process facts remain Runner-owned. |
| Linux Runner | `src/cgroup.rs` | `0799795beeb439f624deff882e17c9223d4d8bc4` | `verify_empty` requires both `populated=0` and empty `cgroup.procs`; journal/reconciliation are for process containment. |
| Linux Runner | `src/execution.rs` | Current default-branch source inspected | Enforces launch-before-exec barrier and refuses completion unless child is reaped and cgroup is verified empty. |
| Linux Runner | `src/supervisor.rs` | `de48b4ccd71ecf113e3cfeaca2304fa5e0eb8212` | Direct child/PID identity is explicitly not process-tree completion; cgroup is required. |
| Linux Runner | `docs/architecture/LNX-07-SYSTEMD-CGROUP-V2-DESIGN.md` | `b4ceaf0cfb2c7d44b9e61ec047898711de42f35d` | Process containment design; not a filesystem cleanup capability claim. |

## 3. Ratification matrix and exact owner asks

No contract-owner acceptance has been inferred from code authorship, repository write permissions, existing design approval, or the Owner's approval. Each row below remains **Pending** until the responsible owner explicitly accepts the exact contract and evidence requirements.

### 3.1 AI-PM contract owner — Pending

**Evidence/gaps**
- Existing `sem_released_at` conflates release-request disposition with completion semantics.
- Existing `workspace_reclamation` primary key, Run/repository/path tuple and claim token are not canonical `resource_id`, `resource_generation`, `reservation_id` or cleanup fencing.
- Existing candidate staging still inserts `repository_mirror` records. OR-08 requires mirrors excluded from the V1 destructive-candidate selector, authorization path and Runner validation. Legacy mirror metadata may be retained, but must not enter V1 destructive eligibility.
- No current source evidence for the AI-PM online opaque-handle authorization/atomic consume and durable cleanup-event Inbox required by OR-05/07.

**Required acceptance**
1. AI-PM issues `resource_id`, `resource_generation`, `owner_generation`, `reservation_id`, `authorization_id`, `cleanup_attempt_id` and `cleanup_fencing_token` with the scopes defined in DEV-DECISION-PACKAGE-007.
2. A new release-completion projection is distinct from legacy `sem_released_at`; only authenticated exact SEM terminal proof can satisfy it.
3. Legacy reclamation data stays metadata-only. Repository mirrors/caches cannot be selected as V1 destructive candidates.
4. AI-PM Inbox durably commits producer/event identity, digest and sequence before ACK; conflicting duplicate IDs fail closed.
5. AI-PM confirms the logical state transitions and reconciliation semantics for authorization, reservation, claim, Prepared, consume, refusal and receipt.

### 3.2 SEM contract owner — Pending

**Evidence/gaps**
- Current release handler fences the request against `binding_epoch` or absence of binding, inserts a `release_log` disposition, sets `release_requested`, and returns 202.
- The current `ReleaseDisposition` values describe request acceptance/fencing, not successful Runner release.
- The inspected endpoint does not show an authenticated Runner process-empty receipt or a terminal release-completion projection tied to `release_id` and `binding_epoch`.

**Required acceptance**
1. Distinguish `release_requested`, `release_in_progress`, `release_uncertain`, terminal release success and terminal failure; HTTP 202/ACK is never completion.
2. For bound release, terminal success requires exact `release_id` + `binding_epoch` and authenticated Runner process/containment-empty evidence.
3. For unbound release, terminal success requires exact `unbound_release_applied` evidence tied to `dispatch_fence_id`; NotFound is not proof.
4. Define authenticated producer identity, event IDs, producer-scoped sequence, durable SEM delivery/replay, and exact ACK semantics.
5. Confirm SEM remains an opaque relay for AI-PM cleanup authorization; SEM does not issue or consume cleanup authorization.

### 3.3 Windows Runner contract owner — Pending

**Evidence/gaps**
- Job Object member enumeration is a useful positive process proof and fails closed on invalid handles, native query errors and incomplete PID lists.
- `FileSystemWorkspacePreparer` still uses path-based recursive directory deletion; it has no V1.3 resource-generation binding, complete manifest, handle-relative no-follow deletion, hard-link accounting, writable-handle non-escape proof or per-entry durable cleanup journal.

**Required acceptance**
1. Define exact Job Object identity, process-empty receipt, observation freshness and restart/reconciliation semantics, correlated to SEM release identity.
2. Define Windows filesystem/object identity and handle-relative traversal/deletion with reparse-point defenses.
3. Prove mutation exclusion and writable-handle non-escape (inheritance, duplication, broker/IPC transfer).
4. Provide complete manifest and hard-link boundary/accounting proof, with crash-safe journal and fail-closed unsupported-filesystem behavior.
5. Confirm no legacy path-based recursive delete can be used as a V1.3 cleanup path.

### 3.4 Linux Runner contract owner — Pending

**Evidence/gaps**
- cgroup v2 has a strong process-empty primitive: `cgroup.events populated 0` and `cgroup.procs` empty must both hold.
- Current cgroup identity/journal is execution-containment identity, not AI-PM canonical cleanup-resource identity.
- The inspected Runner sources do not implement Worktree/execution-directory manifest, filesystem object identity, descriptor non-escape, hard-link accounting or a cleanup journal.

**Required acceptance**
1. Define exact cgroup scope identity, boot/daemon incarnation and positive-empty evidence payload, correlated to SEM release identity.
2. Prove no process can migrate outside the execution cgroup and no writable descriptors/handles escape through inheritance, duplication or SCM_RIGHTS/IPC.
3. Define mount/filesystem boundary and descriptor-relative no-follow inventory/deletion.
4. Provide complete manifest, inode/device identity, hard-link accounting, mutation exclusion and per-entry durable cleanup journal.
5. Keep process-empty proof explicitly separate from filesystem-cleanup proof.

### 3.5 Repository/Git capability owner — Pending

**Evidence/gaps**
- The current cleanup evidence set does not yet identify a ratified capability owner/API that issues immutable `worktree_id`, proves Worktree lineage, inventories all content classes, or reports preservation guarantees.
- A path or Git branch name cannot substitute for immutable Worktree/resource identity.

**Required acceptance**
1. Identify the authoritative component and API for Worktree creation, identity, ownership association and retirement.
2. Define immutable `worktree_id` and its relation to AI-PM `resource_id` + `resource_generation`.
3. Define evidence for branch/base lineage, tracked/staged/untracked/ignored files, nested repositories/submodules/LFS, local unpushed commits, remote divergence and external artifact references.
4. Define conservative capability levels; unsupported/unknown content means Held/NotEligible.
5. Confirm Git content-preservation evidence remains separate from Runner filesystem/process evidence.

## 4. Cross-owner invariants to ratify together

1. One exact tuple correlates AI-PM resource generation, SEM execution/release/binding, Runner/Computer/boot/supervisor, local containment and cleanup attempt.
2. `owner_generation`, `cleanup_fencing_token`, SEM `binding_epoch` and Runner journal sequence are typed, separately issued and never substituted.
3. Every terminal proof names its producer, exact subject, generation/epoch, evidence digest, event ID and sequence.
4. Process-empty is necessary for execution release but insufficient for filesystem deletion.
5. No clock timestamp substitutes for producer sequence or exact identity.
6. Any missing, stale, contradictory, unverifiable or unsupported evidence results in Held/NotEligible and reconciliation.
7. V1 destructive resource kinds are a closed allowlist: `run_worktree` and `runner_execution_directory`; repository mirrors/caches are rejected at every destructive boundary.

## 5. Proposed next sequence

1. AI-PM owner reviews §3.1 and confirms the resource/authorization authority and legacy ledger disposition.
2. SEM owner reviews §3.2 and supplies the exact release-completion event and durable relay contract.
3. Windows and Linux owners independently review §3.3/§3.4 and map platform proof to the same semantic envelope.
4. Repository/Git capability owner reviews §3.5 and supplies the immutable Worktree/content-preservation contract.
5. Reconcile accepted feedback into a versioned WS-0 contract baseline and exact schemas; record every amendment.
6. Run a cross-repository consistency review against exact source blobs. Only then may WS-0 be considered for Contract Baseline Ratified.

## 6. Stop conditions

- This report is read-only evidence mapping, not owner acceptance.
- Do not modify business source code, API schemas, migrations, or Runner behavior under this report.
- Do not execute destructive/fault-injection tests against real workspaces.
- Do not interpret Owner approval of OR-01…OR-09 as protocol freeze or implementation authorization.
- Do not mark any of the five owner rows accepted without an explicit recorded response.


---

## 7. Governance correction — single Owner, component evidence boundaries — 2026-12-12

This addendum supersedes the five-person designation and five-signature process described in the earlier sections. The Idevance Owner has clarified that Idevance is a one-person company and that the approval process must remain simple.

- The Idevance Owner is the sole final decision authority for the unified cross-repository contract.
- AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git remain five technical evidence boundaries; they are not five human approval roles.
- No separate human appointments, Assignment records or five ratification signatures are required.
- The coordinating assistant consolidates exact component revisions, implementation facts, tests, platform evidence and conflicts into one package for the Owner.
- Optional independent LLM reviews are advisory evidence only; they do not have final approval authority.

The historical per-component evidence in this report remains useful. The current governance artifacts are the [WS-0 component evidence matrix](../plans/DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md) and [unified Owner response aid](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md).

DEV-REVIEW-023 adds the following technical blockers:
- **R-1 P1:** Git preservation must include stash/stash reflog, reflog-only/dangling objects, in-progress Git operations, Worktree administration metadata and linked-worktree Git topology/shared object-database locations. Clean `git status` is not sufficient.
- **R-2 P1 evidence gate:** Windows/Linux mutation exclusion and writable handle/descriptor non-escape remain unproven; this blocks WS-3/WS-4 destructive enforcement.
- **R-3…R-7 P2:** overlapping-scope exclusion, independent child Worktree qualification, read-only reconciliation, OR-01/OR-05 message-family convergence and current fencing-token validation.
- **R-8…R-16 P3:** additional precision and operational requirements; see DEV-REVIEW-023 and V1.3.1.

OR-01…OR-09 remain Owner-approved without semantic change. Legacy `sem_released_at` remains Platform release-request disposition only; OR-03's distinct SEM release-completion evidence must be implemented before it can gate cleanup eligibility.

This report remains a read-only source evidence record. It does not authorize implementation, protocol freeze, tests, host operations or physical cleanup.
