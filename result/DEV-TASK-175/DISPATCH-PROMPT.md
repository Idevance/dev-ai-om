# Task Execution Handoff — DEV-TASK-175: React 前端统一 Button / IconButton 公共组件实施

## 1. Task identity and authority

- Task: https://github.com/Idevance/dev-ai-om/blob/main/docs/开发/任务/DEV-TASK-175-React前端统一Button公共组件实施.md
- Governance Issue: https://github.com/Idevance/dev-ai-om/issues/67
- Task type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Task status: Ready
- Authorization: Authorized, bounded to this Task only.
- Authorization source: Owner confirmed that Button must be a shared component from the beginning to ensure consistency, then explicitly said “go” in the 2026-12-27 coordination session.
- Authorized scope: shared Button/IconButton source, styles, tests, migration of existing production button usages, and frontend-local AGENTS.md update in Idevance/frontend branch feat/dev-task-175-button-system.
- Coordinator / integration owner: Project Control Session.
- Dependencies: DEV-TASK-167 App Shell and DEV-TASK-170 authentication code are present on the pinned base; their acceptance states remain separate and must not be modified.

## 2. Intended outcome

Deliver one shared Button and IconButton implementation that becomes the single product-wide frontend entry point for button visual and baseline interaction consistency. Existing feature/business pages must consume these components instead of defining their own button appearance and interaction rules.

This is a bounded implementation slice, not a full design-system build.

## 3. Mandatory context packet

Read these exact sources before editing:

### Repository rules and implementation baseline
- Idevance/frontend AGENTS.md at the pinned base (blob 9c1e333a78e44bfc5cc78c1bcf9efbdf4c239732): Idevance/dev-ai-om is the sole project-level documentation authority.
- Idevance/frontend/docs/architecture/phase-1-decisions.md (blob 02985cbcdab08916273c0576e517af034b1031f5): CSS Custom Properties + one application stylesheet; no premature component-library lock-in.
- Idevance/frontend/src/styles.css (blob 352b196a521f54c06e01b7d4f4133f9d96b4ed94): existing colors, radius, focus outline, .primary-button, .secondary-button, .region-toggle, and other button styling.
- Idevance/frontend/src/app/AppShell.tsx (blob 77a50b54f45b93fc1c44cb708fd33a1f65e76532): shell controls and page composition.
- Idevance/frontend/src/app/router.tsx (blob 886f3cdd3fd516c1d071c587ede21340d13c6b0a): protected/public route composition.
- Idevance/frontend/src/auth/pages/LoginPage.tsx (blob c3549d37dcd133605faa4df3ac679eb22961d690): submit button semantics.
- Idevance/frontend/src/auth/routes/RequireAuth.tsx (blob 86021ec4b1eab132ff2157efce4cc40c3a0ef384): retry action semantics.
- Idevance/frontend/package.json (blob 61c8721d9429c60b08178995dc712e152b6b938f): exact dependency and script baseline.

### Project-level design context (read only; do not treat candidates as accepted architecture)
- Idevance/dev-ai-om/docs/开发/任务/DEV-TASK-165-React前端架构与迁移设计.md: architecture Task remains In Progress; design-only authority.
- Idevance/dev-ai-om/result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md: explicitly a design candidate, not Owner-accepted.
- Idevance/dev-ai-om/docs/开发/任务/DEV-TASK-167-React前端第一阶段实现.md: bounded App Shell implementation decisions; one stylesheet and no component library.
- Idevance/dev-ai-om/docs/开发/任务/DEV-TASK-169-React前端架构独立评审整改.md: architecture candidate remains under review; do not treat candidate proposals as approved.
- Idevance/dev-ai-om/result/DEV-TASK-170/IMPLEMENTATION-DELIVERY-2026-12-27.md: authentication implementation is delivered but pending code acceptance. Preserve all auth/session behavior.
- Idevance/dev-ai-om/AGENTS.md, DEV-PLAN-009, Project Control Session templates, Task template and Task Status Model: current task and handoff governance. DEV-PLAN-009 is the active manual operating protocol. Do not use the Proposed Harness Dispatch Contract as if activated.

If a referenced file path is absent, search for its actual current path; do not invent content. Record exact revisions actually read. The frontend implementation and local tests are authoritative for what currently exists; dev-ai-om is authoritative for project-level intent.

## 4. Exact starting baseline

- Repository: https://github.com/Idevance/frontend
- Base branch: feat/dev-task-170-auth
- Exact base SHA: 7419a4ac75dd0164335542a89e50f7f7e7c5d6c7
- Work branch: feat/dev-task-175-button-system
- The work branch was created from the base branch and compare verified it was initially identical (ahead_by=0, behind_by=0).
- Parent branch must remain untouched.
- PR #7 is open/Draft against the App Shell branch; it is historical context, not a CI result for this Task.
- DEV-TASK-170 report claims local 159 tests, lint/typecheck/build passing, but its report has a stale-head inconsistency; do not repeat that claim as verified. Run the current baseline yourself and report exact results.
- Worktree should be clean before changes.

### Baseline commands
Use Node 22 (CI baseline) where available:
1. npm ci --ignore-scripts
2. npm run lint
3. npm run typecheck
4. npm run test
5. npm run build

Record Node/npm versions, command exit codes, test totals and any pre-existing failures before editing.

## 5. Scope

### In scope
1. Inventory all production button elements and button-specific CSS in src/, including App Shell, AI Chat, account/authentication, pages and shared controls.
2. Implement shared typed Button and IconButton in the existing app's shared UI structure. Add a stable public export.
3. Derive the initial visual contract from existing button styles and actual usage. Keep the existing brand palette, typography, radius and sizing. Introduce only narrowly scoped Button tokens using CSS Custom Properties in the existing stylesheet.
4. Define the smallest useful semantic contract supported by current usage:
   - semantic variants only where real existing use cases require them;
   - size variants only where real existing use cases require them;
   - default type="button"; explicit submit/reset only when required;
   - disabled/loading, active/toggle, leading/trailing icon, and full-width behavior where required;
   - native HTML button attributes and event behavior remain available.
5. Loading must disable interaction, prevent repeated activation, and expose an accessible busy state without hiding the action's accessible label.
6. IconButton must require an accessible name (aria-label or an equally strong type-level contract); decorative icon content must not be announced twice.
7. Migrate all production button controls under src/ to the shared components, preserving behavior and layout. The only remaining raw button in production code should be inside the shared component implementation. If a genuine exception exists, document its exact path and reason.
8. Update root AGENTS.md with a clear mandatory rule: feature/business pages use the shared Button/IconButton; no local redefinition/override of button colors, dimensions, border, radius, hover/active/focus/disabled/loading behavior. New semantics require extending the shared component contract.
9. Add tests for component behavior, state semantics, accessibility and migration regression.

### Explicit non-goals
- No full design system, and no extraction of Input/Select/Card/Badge/Tabs/Dialog/Drawer/etc.
- No new dependencies, no changes to package.json/package-lock.json.
- No shadcn/ui, Radix, Tailwind, CSS-in-JS or component library.
- No global visual redesign or unrelated CSS cleanup.
- No auth/session/API/route/permission/business logic changes.
- No edits to any other repository.
- No merge, release, deployment, force push or parent-branch mutation.

## 6. Execution plan

1. Verify repository, branch, exact HEAD, clean worktree, AGENTS.md and the full source inventory.
2. Run and record all baseline checks before editing.
3. Inventory every production button element and every button-specific selector. Classify each as action, submit, retry, toggle, icon-only, disabled preview, etc.
4. Implement the public component contract based on actual usage; avoid speculative variants.
5. Add shared styles/tokens to the existing stylesheet. Do not create competing local button skins.
6. Migrate existing usages in small coherent changes. Preserve semantic Link/anchor navigation as links; do not turn links into buttons or vice versa.
7. Add component tests and migrated behavior regression tests.
8. Update frontend AGENTS.md.
9. Run lint, strict typecheck, full tests and production build on final HEAD.
10. Inspect the complete diff against 7419a4a, verify only allowed files changed, and search for raw production button plus local button-specific CSS overrides.
11. Commit and push only to feat/dev-task-175-button-system. Open a Draft PR targeting feat/dev-task-170-auth if repository permissions allow; if not, report the exact limitation and leave the branch pushed.
12. Return a complete execution report to the Project Control Session. Do not edit dev-ai-om Task/Status Board/result records; the coordinator owns those updates.

## 7. Verification and acceptance criteria

| ID | Observable criterion | Required evidence |
|---|---|---|
| AC-175-01 | Public typed Button and IconButton with stable exports | Source paths, prop types, import examples |
| AC-175-02 | Visual defaults derive from current CSS baseline | Before/after mapping of tokens and existing button styles |
| AC-175-03 | Variants/sizes and safe native type semantics | Component tests for each supported variant/size and default/submit behavior |
| AC-175-04 | Disabled/loading prevent activation and expose correct semantics | Tests for disabled, loading, aria-busy and repeated activation |
| AC-175-05 | IconButton has accessible name; keyboard/focus behavior remains native | Role/name and keyboard/focus tests |
| AC-175-06 | All production UI buttons migrated or exact justified exceptions documented | Inventory table and source search results |
| AC-175-07 | AGENTS.md prevents local button skinning | Exact updated rule and final file SHA |
| AC-175-08 | Lint/typecheck/tests/build pass | Exact commands, exit codes, counts, Node/npm versions |
| AC-175-09 | No unrelated auth/session/routing/API behavior changes | Final diff review and changed-file list |
| AC-175-10 | Delivery report complete | Final branch/head, PR link if available, criterion-to-evidence matrix, residual risks |

## 8. Authorization boundary

Allowed:
- Read the pinned frontend baseline.
- Modify frontend source, tests, root AGENTS.md and strictly necessary frontend-local implementation docs on feat/dev-task-175-button-system.
- Run local validation.
- Commit and push to the named work branch.
- Create a Draft PR with base feat/dev-task-170-auth if permissions allow.

Prohibited:
- Modify the parent branch or any other branch.
- Modify dev-ai-om or any other repository.
- Modify dependencies or lockfile.
- Change auth/session/API/permission semantics.
- Merge, release, deploy, force-push, access production/shared data, or perform destructive operations.

Stop and report if the pinned baseline does not match, a product/architecture decision outside the existing visual baseline is required, a migration changes behavior, or repository permissions prevent an authorized action.

## 9. Delivery report format

Return:
- Task ID and result (PASS / BLOCKED / FAILED / SCOPE_VIOLATION).
- Repository, branch, exact base SHA, final HEAD SHA, worktree state.
- PR URL and state, or exact reason no PR could be created.
- Changed-file list and concise diff summary.
- Button/IconButton contract summary.
- Complete inventory of migrated controls and remaining native-button exceptions.
- Baseline and final lint/typecheck/test/build commands, exit codes and results.
- Accessibility and state coverage.
- Criterion-by-criterion evidence mapping.
- Deviations, residual risks and follow-up recommendations.
- Confirmation that no prohibited actions occurred.

Return the report to this Project Control Session. Do not mark the Task Completed or approve your own work.
