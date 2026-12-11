# DEV-TASK-052 — Windows Runner Workspace Path and Rollback Safety

- Task ID: `DEV-TASK-052`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION`
- Status: **In Review**
- Authorization: **Authorized** — Owner instruction “执行” on 2026-12-11; exact scope below
- Last Updated: `2026-12-11`
- Owner: Idevance Owner; implementation coordination by ChatGPT
- Execution Links: [Idevance/window-runner PR #12](https://github.com/Idevance/window-runner/pull/12), branch `fix/workspace-path-and-rollback-safety` @ `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`; dev-ai-om audit source below
- Result Directory: `result/DEV-TASK-052/`
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-REQ-002 / DEV-WI-002 (Runner execution lifecycle); DEV-TASK-012/013/014 remain separate lifecycle discovery/design tracks and are not activated by this Task
- Source baseline: `Idevance/window-runner` `main` @ `1203a07472177485f56e3d086225e2fc8f06b460` (2026-12-11 refresh); `Idevance/dev-ai-om` audit @ `7d639fc1a8221ee7a83110c084d9cfc7cf98a890`

## 1. Objective

Eliminate the two confirmed Windows Runner Workspace data-loss hazards: DeliveryId dot-segment path aliasing and automatic recursive deletion of a reused Workspace during bootstrap/admission failure. Preserve the existing single-execution-slot model and per-profile/per-delivery directory layout.

## 2. Scope

- Reject unsafe DeliveryId path segments, including exactly `.` and `..`, before any Workspace path is created.
- Enforce the same DeliveryId validation at the Workspace preparer boundary, not only at the launch-service entry point.
- Ensure the resolved per-execution directory is a strict descendant of the expected profile directory and that guarded discard cannot target the profile root itself.
- Remove automatic recursive Workspace deletion from bootstrap-failure and admission-rejection paths. Retain failed/unused directories for explicit later cleanup; do not risk deleting data that a concurrent/replayed request may already be using.
- Add regression tests for dot-segment IDs, profile-root deletion attempts, bootstrap failure on an existing Workspace, and admission rejection on an existing Workspace where practical.
- Update Runner documentation to state that failed pre-admission Workspace directories are retained; process-slot release and Workspace deletion remain separate.

## 3. Non-goals

- No Linux Runner changes.
- No Git clone/checkout/worktree, branch or base-commit policy.
- No new Workspace journal, TTL, retention policy, disk quota accounting, protocol/API/DB fields or SEM responsibilities.
- No symlink/reparse-point threat-model expansion beyond what is required for the above path-identity checks; record any remaining limitation.
- No same-Computer multi-Harness or concurrency-policy change.
- No automatic cleanup implementation, bulk deletion, reset or Workspace content mutation.
- No merge to `main`, release or deployment without a separate explicit Owner decision.

## 4. Inputs and constraints

- [Windows / Linux Runner Workspace gap audit](../../cognition/research/IDEVANCE-WINDOWS-LINUX-RUNNER-WORKSPACE-GAP-AUDIT-2026-12-11.md), especially W-WORKSPACE-01 and W-WORKSPACE-02.
- [Attempt → Workspace → Runner lifecycle research](../../cognition/research/IDEVANCE-ATTEMPT-WORKSPACE-RUNNER-LIFECYCLE-RESEARCH-2026-12-11.md), especially Process / Workspace / Evidence cleanup separation.
- Current Windows source baseline: `src-csharp/WindowRunner.Core/AgentLauncher.cs`, `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs`, `src-csharp/WindowRunner.Windows.Tests/WindowsAgentLauncherIntegrationTests.cs`.
- Prefer safe retention over speculative rollback deletion. A boolean “created by this call” is not sufficient to authorize deletion when another concurrent/replayed caller may reuse the same directory.

## 5. Deliverables

1. Bounded Windows Runner source fix on a dedicated branch and a reviewable PR.
2. Regression tests covering the acceptance cases.
3. Exact-head Windows build/test/CI evidence, or an explicit record of unavailable Windows execution evidence.
4. Updated Task execution report and source/documentation links.

## 6. Acceptance criteria

- [x] `.` and `..` DeliveryIds are rejected before Workspace creation; direct preparer calls fail closed too.
- [x] A resolved per-execution directory cannot alias the profile directory or escape its expected profile root.
- [x] Guarded discard cannot recursively delete the profile root or a path outside the Runner workspace root.
- [x] Bootstrap failure on a pre-existing/reused Workspace preserves every pre-existing marker/file.
- [x] Admission rejection on a pre-existing/reused Workspace preserves every pre-existing marker/file.
- [x] No automatic failure path recursively deletes a Workspace that may be shared by a replay/concurrent request; retention behavior is documented.
- [x] Existing idempotent reuse behavior and single execution-slot behavior remain unchanged.
- [x] Windows-targeted tests/build pass on the exact PR head; no result is inferred from an empty/skipped CI job.
- [x] Remaining reparse-point/TOCTOU limitations and the absence of Linux/Git Workspace work are explicit.
- [x] No main-branch merge, release or deployment occurs under this Task.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-012/013/014 provide broader discovery/design context but do not block this narrow defect fix.
- Risks: changing rollback behavior retains empty or partially prepared directories; this is an intentional fail-safe trade-off until an independently authorized cleanup lifecycle exists. Windows-only tests require Windows CI/host evidence.

## 8. Authorization boundary

- Authorized actions: create a dedicated branch in `Idevance/window-runner`; edit the listed Windows Runner source, tests and directly related documentation; run targeted tests/builds where an authorized Windows environment is available; create/update a PR for review; update this Task and its result archive.
- Prohibited actions: modify Linux Runner, alter SEM/AI-PM protocol or database, add automatic cleanup/TTL, delete existing user Workspace contents, merge to main, publish/release, deploy, change secrets or shared/production data.
- Authorization source: Owner instruction “执行” in the conversation on 2026-12-11, approving the previously proposed bounded Windows Workspace path/rollback safety task.
- Stop conditions: stop before any change requiring deletion of pre-existing Workspace content, a protocol/DB change, a broader threat-model/security architecture decision, or merge/release/deployment.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-11 | ChatGPT | Registered and activated bounded implementation Task from explicit Owner instruction; source baseline refreshed | [Workspace gap audit](../../cognition/research/IDEVANCE-WINDOWS-LINUX-RUNNER-WORKSPACE-GAP-AUDIT-2026-12-11.md); Windows main `1203a074` |
| 2026-12-11 | ChatGPT | Implemented path validation, strict directory containment, explicit-only discard guard, and failure-retention behavior; added regression tests and opened PR #12 | [PR #12](https://github.com/Idevance/window-runner/pull/12), head `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`; exact-head Windows CI run `48735410333` SUCCESS (89 Core + 147 Windows tests passed in both Release x64 and Default Platform) |
| 2026-12-11 | GitHub Actions | Exact-head Windows build and tests passed: Core 89/89 + Windows 147/147 in Release x64 and Default Platform; build 0 warnings / 0 errors | [Run #48735410333](https://github.com/Idevance/window-runner/actions/runs/48735410333); [result archive](../../../result/DEV-TASK-052/README.md) |
| 2026-12-11 | ChatGPT | Submitted implementation and evidence for review; Task transitioned to In Review | PR #12 remains OPEN/unmerged; awaiting PR review and Owner Task acceptance |

## 10. Status log

- 2026-12-11: Created as **In Progress / Authorized**. Owner explicitly instructed execution of the bounded Windows Workspace path and rollback safety fix. Authorization excludes Linux, Git Workspace design, automatic cleanup, merge, release and deployment.
- 2026-12-11: Source changes and regression tests submitted in [window-runner PR #12](https://github.com/Idevance/window-runner/pull/12), branch head `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`. Exact-head Windows CI run `48735410333` passed: Release x64 and Default Platform each passed 89 Core + 147 Windows tests; build completed with 0 warnings and 0 errors. Implementation/evidence submitted for review; status is **In Review / Authorized**. PR merge, release and deployment remain unauthorized.

## 11. Completion / closure

Do not mark **Completed** until exact-head Windows test/build evidence and the required review/Owner acceptance are recorded. A PR or green CI alone does not close this Task.
