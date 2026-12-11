# DEV-TASK-052 — Execution Evidence

- Task: [DEV-TASK-052 — Windows Runner Workspace Path and Rollback Safety](../../docs/dev/tasks/DEV-TASK-052-window-runner-workspace-rollback-safety.md)
- Status: **In Review · Authorized**
- Date: 2026-12-11
- Target repository: [Idevance/window-runner](https://github.com/Idevance/window-runner)
- PR: [#12 — fix: make Workspace path handling and rollback data-safe](https://github.com/Idevance/window-runner/pull/12)
- Branch: `fix/workspace-path-and-rollback-safety`
- Exact PR head: `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`
- Base: `main` @ `1203a07472177485f56e3d086225e2fc8f06b460`
- CI: [Run #48735410333](https://github.com/Idevance/window-runner/actions/runs/48735410333) — **SUCCESS** on the exact PR head.

## Delivered changes

1. Added shared DeliveryId validation: reject `.`, `..`, trailing-dot names, invalid characters and overlength IDs at both AgentLaunchService and FileSystemWorkspacePreparer boundaries.
2. Validate ProfileId as a safe path segment in the Workspace preparer.
3. Resolve the per-delivery path and require it to be a strict lexical descendant of the expected profile directory.
4. Restrict explicit discard to exactly two path segments below the Runner workspace root (`profileId/deliveryId`); reject profile-root and outside-root targets.
5. Removed automatic recursive Workspace deletion after MCP bootstrap failure and admission rejection. Such a directory may pre-exist or be concurrently reused; failure is not deletion authority.
6. Updated Core and Windows integration tests to assert retention and path safety.
7. Updated README and REWRITE-01 D3 to document the retention behavior and separate Workspace cleanup from process-slot admission.

## Validation evidence

The exact-head Windows workflow completed successfully:

| Workflow step | Result |
|---|---|
| Restore | SUCCESS |
| Build Release x64 | SUCCESS — 0 warnings, 0 errors |
| Test Release x64 — Core | 89 / 89 passed |
| Test Release x64 — Windows | 147 / 147 passed |
| Test Release (Default Platform) — Core | 89 / 89 passed |
| Test Release (Default Platform) — Windows | 147 / 147 passed |
| Overall run | **SUCCESS** |

The first CI run (#48734966534) exposed two existing Core tests that still asserted the old deletion behavior. Those assertions were updated to verify Workspace retention; the successful rerun is #48735410333 at the exact PR head above.

## Residual limitations

- The path containment checks are lexical (`GetFullPath` / `GetRelativePath`). This Task does not claim protection against malicious reparse-point/junction replacement or all TOCTOU races; those remain subject to the Runner local threat model and a separate security assessment.
- Retained pre-admission directories can accumulate. No TTL, automatic cleanup, quarantine, quota accounting or retention policy is introduced here.
- No Linux Runner or Git clone/checkout/worktree lifecycle was changed.
- The PR is open and unmerged. Merge, release and deployment remain unauthorized.

## Acceptance mapping

- [x] Dot-segment and trailing-dot DeliveryIds rejected before Workspace creation.
- [x] Resolved delivery path constrained to a strict child of the profile path.
- [x] Explicit discard rejects profile root and paths outside the managed root.
- [x] Bootstrap failure on a reused Workspace preserves existing marker data.
- [x] Admission rejection on a reused Workspace preserves existing marker data.
- [x] Automatic failure-path Workspace deletion removed.
- [x] Existing idempotent reuse and single-slot tests pass.
- [x] Exact-head Windows build and both test configurations pass.
- [x] Reparse-point / TOCTOU limitation recorded.
- [x] No merge, release or deployment performed.

## Review / closure

Awaiting PR review and Owner Task acceptance. Do not mark the Task Completed solely because CI is green.
