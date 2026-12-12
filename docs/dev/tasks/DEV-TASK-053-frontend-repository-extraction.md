# DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository

- Task ID: `DEV-TASK-053`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **Blocked**
- Authorization: **Authorized** — Owner direction on 2026-12-12 to establish the independent frontend repository, followed by “推进”; scope is limited to repository extraction and migration validation below.
- Last Updated: `2026-12-12`
- Owner: AI-PM Owner; implementation coordination by ChatGPT
- Execution Links: Source [Idevance/ai-pm](https://github.com/Idevance/ai-pm) @ `master:d01825638e0f21520191ca31239a2a37263ba281`; destination [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) @ `main` (still empty; no migration commit); [ADR-IDE-002 PR #59](https://github.com/Idevance/ai-pm/pull/59) OPEN/unmerged @ `2a367635517674813ef0e7016343dc6804690dcc`
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-GOAL-001; DEV-TASK-026 (prior frontend build/delivery boundary proposal; its D2 “keep in same repository” is superseded by the later Owner direction for repository extraction)
- Source baseline: `Idevance/ai-pm` `master` @ `d01825638e0f21520191ca31239a2a37263ba281` (2026-12-12); target repository created as private `main` with no code at intake

## 1. Objective

Move the AI-PM Web frontend into `Idevance/ai-pm-frontend` as an independently maintainable repository while preserving the frontend's relevant Git history, runnable application structure, workspace packages, build/test tooling and integration boundary with the AI-PM backend.

## 2. Scope

1. Inventory the source frontend at `ai-frontend/`, including its complete directory tree, nested `pnpm-lock.yaml`, `packages/contracts`, `packages/http`, app source, tests, locales, build configuration, Docker assets and `AGENTS.md`.
2. Identify every source-root dependency referenced by the frontend (including Vditor asset synchronization, lint/check scripts, Docker/compose files, CI workflows and documentation); move or adapt only the frontend-owned pieces needed for a self-contained target repository.
3. Extract the frontend directory history from `Idevance/ai-pm` into the new repository root using a history-preserving Git operation (for example, `git filter-repo --subdirectory-filter ai-frontend`). Preserve author/commit metadata and the chronological history of commits that changed the frontend. Record the source HEAD and migration method.
4. Normalize the extracted repository root so package scripts do not depend on paths outside the repository. Keep `@digua/contracts` and `@digua/http` as local workspace packages.
5. Preserve the backend as the authoritative owner of API semantics/contracts. The frontend consumes published/generated/explicit API contracts; do not create a competing backend API schema or import backend implementation internals.
6. Preserve the frontend's current supported toolchain (Vue 3, Vite, TypeScript, pnpm) and its existing unit/E2E tests, lint/typecheck/build scripts. Do not upgrade dependencies or redesign UI as part of extraction.
7. Carry forward the frontend operating instructions and repository-specific `AGENTS.md`; repair paths and ownership references that become invalid after extraction.
8. Move frontend workflow definitions only in a non-executing/paused form. Frontend CI remains suspended by the Owner; do not enable, dispatch, or trigger frontend CI during this Task. Any later CI activation is a separate Owner decision. When reactivated, it must use the approved self-hosted Runner; do not introduce hosted runners.
9. Verify destination repository contents, commit history, workspace installation, typecheck, lint, unit tests, production build and E2E test availability. Record tests not run and why.
10. Update repository documentation/registry only after exact destination HEAD and migration evidence are available.

## 3. Non-goals

- Do not delete `ai-frontend/` or its supporting files from `Idevance/ai-pm` in this Task. Source cleanup requires separate explicit Owner authorization after migration acceptance.
- Do not enable, dispatch or otherwise run Frontend CI; do not alter its suspended state.
- Do not change backend APIs, database, migrations, Rust code, authentication/authorization or API semantics.
- Do not redesign screens, navigation, UX, branding or product behavior.
- Do not upgrade Node/pnpm/dependencies or replace the package manager.
- Do not publish packages, create releases, deploy or change production routing.
- Do not change secrets, repository permissions, branch protection or shared infrastructure.
- Do not claim Git history preservation if the resulting commit graph has not been independently verified.

## 4. Inputs and constraints

- `dev-ai-om` governance: root `AGENTS.md`, Cognition Loading Policy and feature workflow.
- KB: `docs/cognition/kb.md`; PC: `docs/cognition/product-cognition.md`; ProjC: `docs/cognition/project-cognition.md`. All three domain indexes were loaded; only relevant domain constraints are used here. No frontend-specific KB/PC object was identified in the loaded indexes; the inspected ProjC record establishes that repository/module facts must retain exact source evidence.
- Prior proposal: [DEV-TASK-026](DEV-TASK-026-frontend-build-delivery-boundary.md) and [ADR-IDE-001](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md). ADR-IDE-001 is still Proposed and its D2 recommends keeping the frontend in the backend repository. The later Owner direction explicitly chooses a separate frontend repository; update/resolve this architecture record through a separately reviewable ADR change before treating the new boundary as the canonical long-term architecture. This Task does not silently relabel the existing ADR as Approved.
- Current frontend manifest identifies `ai-pm-frontend`, Vue/Vite/TypeScript and pnpm workspace packages `@digua/contracts` / `@digua/http`; its scripts currently reference source-root paths such as `../scripts/sync-vditor-assets.js`.
- Supporting frontend-owned source-root scripts identified: `scripts/sync-vditor-assets.js`, `scripts/check-prism-tokens.js`, `scripts/check-i18n-namespace.js`, `scripts/check-i18n-hardcode.js` and `scripts/i18n-hardcode-baseline.json`. `scripts/check-viz.sh` is **backend-owned** (it scans Rust visualization modules and backend policies); do not migrate it as frontend tooling, and remove the stale `check:viz` package-script alias during extraction while leaving backend files untouched.
- `ai-frontend/e2e/flow/stack.ts` currently resolves test signing keys and `REPO_ROOT` into the backend repository (`apps/pm-api/tests/keys`). Keep those keys and backend test sources in `Idevance/ai-pm`; make the backend checkout path explicit/configurable for integration E2E instead of copying backend files into the frontend repository. Playwright's current report output also points outside the frontend tree (`../test-case/evidence/...`) and must be redirected to an ignored in-repository test-results directory.
- The frontend `.npmrc` points to the private internal Verdaccio registry (`10.1.1.12:14873`) and contains no credential in the inspected file; preserve this dependency source. The inspected `.env.development`, `.env.production`, `.env.staging` and `.env.test` contain configuration values but no credentials; re-scan their full history before migration, not only current files.
- `@digua/contracts` is a generated frontend package whose documented generator/source is backend-owned (`contracts/error-codes.yaml` and `contracts/codegen/gen-ts.js`); keep backend contract authority in `Idevance/ai-pm` and repair package documentation to link to that source rather than copying a competing generator.
- Source `master` at `d01825638e0f21520191ca31239a2a37263ba281`; refresh HEAD immediately before extraction and stop/reconcile if it changed.
- Destination is private `Idevance/ai-pm-frontend`; use its `main` branch. Do not assume it remains empty; inspect before every write.
- Frontend CI is paused. The user requires self-hosted Runner for frontend CI. Do not use GitHub-hosted runners.
- Secrets and environment files must not be copied. Review `.env.*` and configuration for non-secret examples versus credentials; do not migrate credentials or production values.

## 5. Deliverables

1. Independent `Idevance/ai-pm-frontend` repository with the frontend at repository root.
2. History-preserving extraction evidence: source baseline, extraction command/method, source commit count and destination commit graph verification.
3. Self-contained pnpm workspace and repaired scripts/configuration.
4. Preserved frontend instructions, tests, Docker assets and paused workflow definitions.
5. Exact-head validation report covering install, typecheck, lint, unit tests, build and E2E availability.
6. Follow-up ADR change proposal/PR link resolving the prior D2 repository-boundary proposal.
7. Updated `dev-ai-om` repository registry with destination HEAD and validation status after migration is verified.

## 6. Acceptance criteria

- [ ] Destination repository contains the complete intended frontend source and required workspace packages at its root.
- [ ] Relevant frontend Git history is present with original authorship and commit metadata; exact source-to-destination history mapping is documented.
- [ ] No required runtime/build/test script depends on files outside the destination repository.
- [ ] No secrets, credentials, caches, build outputs or unrelated backend files were copied.
- [ ] API contract authority remains the backend; no competing hand-maintained API schema is introduced.
- [ ] Existing tests and build commands are preserved; results are recorded against the exact destination HEAD.
- [ ] Frontend CI remains paused and no CI workflow was enabled or dispatched by this Task.
- [ ] Source `ai-frontend/` and source supporting files remain untouched.
- [ ] ADR-IDE-001's conflicting D2 is addressed by a separately reviewable architecture-record change; until then the extraction is an Owner-directed repository change, not a claim that the old ADR has been approved.
- [ ] Destination repository metadata and this Task's execution/evidence links are updated and independently verified.

## 7. Dependencies and risks

- Dependencies: source and destination repository access; local Git environment capable of cloning both repositories and running `git filter-repo`; Node.js `>=22.22.1`; pnpm `>=11`.
- Risks: source-root helper scripts and Docker/CI references may be missed; Git history filtering can omit merge topology or commits if not verified; private destination permissions may constrain later CI; frontend may currently rely on backend development services.
- CI is intentionally excluded from validation execution because it is paused. Local validation may run only in an available environment and must not be represented as CI evidence.

## 8. Authorization boundary

- Authorized actions: inspect source/destination; create a dedicated migration branch or perform the initial history-preserving import into the currently empty destination `main` as appropriate; move frontend-owned source/configuration; adapt frontend-local paths; run local non-CI frontend validation; create a reviewable ADR update in `Idevance/ai-pm`; update this Task and relevant `dev-ai-om` documentation with verified evidence.
- Prohibited actions: delete or modify source frontend files in `Idevance/ai-pm`; enable/dispatch Frontend CI; use hosted CI runners; merge unrelated backend PRs; publish, release, deploy, alter production routing/secrets/permissions or perform destructive/shared-data operations.
- Authorization source: Owner instruction “安排前端独立仓库把” and follow-up request to register `git@github.com:Idevance/ai-pm-frontend.git` on 2026-12-12, followed by “推进” authorizing continuation of the extraction.
- Stop conditions: stop for Owner judgment if history cannot be preserved, the destination is no longer empty and contains unaccounted work, secrets/credentials are found, backend API contract ownership would need to change, or a required production/permission/CI change is discovered.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | ChatGPT | Loaded governance and cognition indexes; verified source `master` and destination repository state; confirmed the prior D2 proposal conflicts with the Owner's later repository split direction | `dev-ai-om/main` @ `570fa7bb5d6b18fdc2b2bd6af80b84a39de75e5f`; source `ai-pm/master` @ `d01825638e0f21520191ca31239a2a37263ba281`; [DEV-TASK-026](DEV-TASK-026-frontend-build-delivery-boundary.md); [ADR-IDE-001](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md) |
| 2026-12-12 | ChatGPT | Registered and activated bounded extraction Task from explicit Owner direction; no source code or destination files have yet been changed | This Task record |
| 2026-12-12 | ChatGPT | Created ADR-IDE-002 recording the Owner-directed repository split and opened [ai-pm PR #59](https://github.com/Idevance/ai-pm/pull/59); inspected frontend manifest, lockfile, workflow, Vditor script, Docker config and repository instructions | PR #59 head `2a367635517674813ef0e7016343dc6804690dcc`; source baseline remains `d01825638e0f21520191ca31239a2a37263ba281` |
| 2026-12-12 | ChatGPT | Attempted to establish a local Git remote connection for history-preserving extraction; environment DNS/network cannot resolve `github.com`, so no clone/filter/push or destination write was performed | `git ls-remote https://github.com/Idevance/ai-pm.git HEAD` failed: `Could not resolve host: github.com`; migration is blocked pending execution in a network-enabled local client |

## 10. Status log

- 2026-12-12: Created as **In Progress / Authorized**. Owner explicitly selected a separate frontend repository and directed continuation. Authorization is limited to extraction, local validation, a reviewable ADR update and evidence/documentation; source deletion, CI activation, release and deployment remain excluded.
- 2026-12-12: Transitioned to **Blocked / Authorized** after the Git remote could not be reached from the current execution environment. ADR-IDE-002 is documented in [ai-pm PR #59](https://github.com/Idevance/ai-pm/pull/59); source and destination repositories remain unchanged by migration. Resume when the authorized local client can access both Git remotes.

## 11. Completion / closure

Do not mark **Completed** until the destination repository and relevant Git history are independently verified, exact-head validation evidence is recorded, the ADR conflict is addressed through reviewable documentation, and the Owner accepts the migration. Source cleanup, CI activation, release and deployment remain separate decisions.
