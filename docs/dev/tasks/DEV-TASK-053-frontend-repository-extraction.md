# DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository

- Task ID: `DEV-TASK-053`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **In Review**
- Authorization: **Authorized** — Owner direction on 2026-12-12 to establish the independent frontend repository, followed by “推进”; scope is limited to repository extraction and migration validation below.
- Last Updated: `2026-12-12`
- Owner: AI-PM Owner; implementation coordination by ChatGPT; migration execution by ZCode (authorized local Git client)
- Execution Links: Source [Idevance/ai-pm](https://github.com/Idevance/ai-pm) @ `master:d01825638e0f21520191ca31239a2a37263ba281` (untouched by migration); destination [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) @ `main:66425e7a0539f6bc637e80b3459ab78af861d821` (pushed, remote verified identical); [ADR-IDE-002 PR #59](https://github.com/Idevance/ai-pm/pull/59) OPEN/unmerged @ `2a367635517674813ef0e7016343dc6804690dcc`; result archive [result/DEV-TASK-053/](../../result/DEV-TASK-053/README.md)
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-GOAL-001; DEV-TASK-026 (prior frontend build/delivery boundary proposal; its D2 “keep in same repository” is superseded by the later Owner direction for repository extraction)
- Source baseline: `Idevance/ai-pm` `master` @ `d01825638e0f21520191ca31239a2a37263ba281` (2026-12-12); target repository created as private `main` with no code at intake; migration executed against re-verified empty destination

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

- [x] Destination repository contains the complete intended frontend source and required workspace packages at its root. — [result/DEV-TASK-053/migration-report.md §5](../../result/DEV-TASK-053/migration-report.md); tip content diff vs source baseline (extracted paths) empty
- [x] Relevant frontend Git history is present with original authorship and commit metadata; exact source-to-destination history mapping is documented. — 296/296 commits 1:1 (`commit-map.txt`), author/committer fields 100% identical, verified by [verify-final.py output](../../result/DEV-TASK-053/evidence/verify-final-output.txt) (ALL CHECKS PASSED); 3 in-message SHA renormalizations and 4 pruned-parent lineage collapses documented
- [x] No required runtime/build/test script depends on files outside the destination repository. — `package.json` scripts repointed to `scripts/*`; gate scripts ESM-adapted; E2E backend path via `AI_PM_BACKEND_REPO` (default `../ai-pm`); Playwright outputs moved to in-repo ignored `e2e-artifacts/`
- [x] No secrets, credentials, caches, build outputs or unrelated backend files were copied. — `.env.*` full history (6 blobs) and `.npmrc` history (2 blobs) scanned: no credentials; no key/secret-class files; extracted content byte-identical to source
- [x] API contract authority remains the backend; no competing hand-maintained API schema is introduced. — `@digua/contracts` kept as generated artifacts only; package README now points to backend `contracts/error-codes.yaml` + codegen as the sole source of truth
- [x] Existing tests and build commands are preserved; results are recorded against the exact destination HEAD. — install/typecheck/lint/unit (1439/1439)/build all exit 0 at `66425e7a` (local, Node v26.13.1/pnpm 12.21.0; not CI evidence); E2E listed as not run with backend dependencies documented
- [x] Frontend CI remains paused and no CI workflow was enabled or dispatched by this Task. — workflow lives at `.github/workflows-paused/frontend-ci.yml` (never executed from there); no workflow dispatch/runner usage
- [x] Source `ai-frontend/` and source supporting files remain untouched. — post-push `git ls-remote`: source `master` still `d0182563`, PR #59 head still `2a367635`
- [ ] ADR-IDE-001's conflicting D2 is addressed by a separately reviewable architecture-record change; until then the extraction is an Owner-directed repository change, not a claim that the old ADR has been approved. — ADR-IDE-002 recorded in [PR #59](https://github.com/Idevance/ai-pm/pull/59) (OPEN); formal revision/reconciliation of ADR-IDE-001 D2 remains open for independent review/merge (Owner decision)
- [ ] Destination repository metadata and this Task's execution/evidence links are updated and independently verified. — dev-ai-om records updated by this Task's commits; **independent verification and Owner acceptance pending** (task intentionally left open)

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
| 2026-12-12 | ZCode (authorized local client) | Resumed per Owner “推进” dispatch: fresh clone in isolated temp dir; re-verified source HEAD = expected baseline `d0182563`; verified destination still empty (`git ls-remote` 0 refs); scanned `.env.*` full history (6 blobs) and `.npmrc` history (2 blobs) — no credentials; installed git-filter-repo `a40bce548d2c` | Local temp workspace `C:\projects\tmp-dev-task-053`; source bundle backup `ai-pm-master-backup.bundle` |
| 2026-12-12 | ZCode | History extraction: `git filter-repo --path`×7 over `master` (ai-frontend/ + 5 frontend gate scripts + frontend-ci.yml); 1999 source commits → 296 extracted; commit-map archived | `result/DEV-TASK-053/evidence/commit-map.txt`, `pre-filter-commits.txt` |
| 2026-12-12 | ZCode | Correspondence verification: 296 commits 1:1 mapped, author/committer metadata 100% identical, 3 in-message SHA renormalizations (filter-repo behavior), 4 documented pruned-parent lineage collapses, tip content byte-identical for extracted paths; migration restructure series (9 commits) verified linear and exact | `result/DEV-TASK-053/evidence/verify-final.py` + output (ALL CHECKS PASSED) |
| 2026-12-12 | ZCode | Restructure + repair: ai-frontend/ → root (pure git mv), workflow → `.github/workflows-paused/`, package.json/gate-script path fixes + `check:viz` removal, Playwright outputs → in-repo `e2e-artifacts/`, `AI_PM_BACKEND_REPO` E2E contract, standalone Dockerfile, gate scripts CJS→ESM (root is `type:module`), contracts README truth-source repair | Destination commits `d4cb8712`…`66425e7a` (9 commits listed in [migration-report.md §4](../../result/DEV-TASK-053/migration-report.md)) |
| 2026-12-12 | ZCode | Local validation at destination `66425e7a`: install/typecheck/lint/unit 1439/1439/build all exit 0; `sync:vditor` + `check:i18n` PASS; `check:prism-tokens` full-scan findings proven pre-existing via pre-restructure worktree comparison (byte-identical output, exit 1 at source too; CI uses changed-mode); E2E not run (backend stack required) — honestly marked unverified; Docker image build unverified (docker.io pull stalls on this network) | [migration-report.md §6/§7](../../result/DEV-TASK-053/migration-report.md) |
| 2026-12-12 | ZCode | Pushed `main` to `Idevance/ai-pm-frontend` (re-pointed `origin` first — the clone's leftover remote still pointed at the source repo and was corrected before any push); post-push verified remote ref == `66425e7a`, tree diff empty, 305 commits; source `master`/PR #59 unchanged | `git ls-remote` outputs recorded in [migration-report.md §2/§9](../../result/DEV-TASK-053/migration-report.md) |
| 2026-12-12 | ZCode | Updated this Task, [STATUS-BOARD](STATUS-BOARD.md), repository registry ([projects/README](../projects/README.md)) and result archive; Task moved Blocked → **In Review** for independent acceptance — NOT closed by the executor | `dev-ai-om/main` commits after `54b2103`; [result/DEV-TASK-053/README.md](../../result/DEV-TASK-053/README.md) |

## 10. Status log

- 2026-12-12: Created as **In Progress / Authorized**. Owner explicitly selected a separate frontend repository and directed continuation. Authorization is limited to extraction, local validation, a reviewable ADR update and evidence/documentation; source deletion, CI activation, release and deployment remain excluded.
- 2026-12-12: Transitioned to **Blocked / Authorized** after the Git remote could not be reached from the current execution environment. ADR-IDE-002 is documented in [ai-pm PR #59](https://github.com/Idevance/ai-pm/pull/59); source and destination repositories remain unchanged by migration. Resume when the authorized local client can access both Git remotes.
- 2026-12-12: Resumed and executed by ZCode (authorized local Git client) per Owner dispatch. Pre-migration gates passed (source HEAD unchanged at `d0182563`; destination empty; `.env.*`/`.npmrc` full history clean). Extraction + 9 restructure commits pushed to destination `main` @ `66425e7a` (remote verified identical; 305 commits). Local validation green (install/typecheck/lint/unit 1439/build); E2E and Docker image build honestly marked unverified with dependency documentation. Source repository untouched; Frontend CI untouched/paused; PR #59 not merged. Status → **In Review / Authorized**: awaiting independent acceptance and Owner decision; completion intentionally withheld (see §11).

## 11. Completion / closure

Do not mark **Completed** until the destination repository and relevant Git history are independently verified, exact-head validation evidence is recorded, the ADR conflict is addressed through reviewable documentation, and the Owner accepts the migration. Source cleanup, CI activation, release and deployment remain separate decisions.

## 12. Independent review — CHANGES_REQUIRED

- 2026-12-12: Independent review completed against GitHub remote state and archived evidence. Verdict: **CHANGES_REQUIRED**; migration is substantially complete, but the Task remains In Review.
- Independently confirmed: destination repository is Private/main at `66425e7a0539f6bc637e80b3459ab78af861d821`; source `ai-pm/master` remains at `d01825638e0f21520191ca31239a2a37263ba281` with `ai-frontend/` present; `dev-ai-om/main` is at `36ae3273e4ea09ca87b702c58ec763e0b472c501`; Frontend workflow is parked outside `.github/workflows/`; 296 unique non-zero commit mappings are recorded and three representative source/destination commit pairs match author/committer metadata and subject.
- Findings: **F-1** Dockerfile does not explicitly pin pnpm 11 and Docker image build is unverified; **F-2** local green checks used Node 26.13.1 / pnpm 12.21.0 rather than repository runtime Node 24.16.0 / workflow pnpm 11; **F-3** default mock-only s02 Playwright suite was available but not attempted; **F-4** history verifier hardcodes the executor's local path and its lineage-collapse allowlist does not assert the complete exact expected set, so the full graph verification could not be independently reproduced from the archive.
- Full details and required actions: [result/DEV-TASK-053/independent-review.md](../../result/DEV-TASK-053/independent-review.md).
- Review does not authorize Frontend CI activation, source cleanup, PR #59 merge, release or deployment. Resolve F-1 through F-4 and the ADR review gate before acceptance/closure.
