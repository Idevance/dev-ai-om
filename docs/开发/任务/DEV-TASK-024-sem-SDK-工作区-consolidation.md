# DEV-TASK-024 — Consolidate SEM Client SDK into AI-PM Workspace

- Task ID: `DEV-TASK-024`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **IMPLEMENTATION**
- Status: **Completed**
- Authorization: **Authorized** — bounded SDK workspace consolidation; implementation and merge were explicitly authorized and completed; no further publication/deployment authority is implied
- Last Updated: `2026-12-09`
- Execution Links: [AI-PM PR #53](https://github.com/Idevance/ai-pm/pull/53) (merged); [SEM PR #36](https://github.com/Idevance/sem/pull/36) (merged); final merge commit `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Priority: P2 (maintainability / developer workflow)
- Created: 2026-12-08
- Owning repository: `Idevance/ai-pm`
- Related ADR: [ADR-IDE-001 — AI-PM Repository, SDK and Frontend Boundaries](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md)
- Related upstream: [SEM PR #36](https://github.com/Idevance/sem/pull/36) (merged), [AI-PM PR #53](https://github.com/Idevance/ai-pm/pull/53) (merged)

## 1. Objective

The completed migration moved the AI-PM-consumed `idevance-sem-sdk` client crate into the AI-PM Cargo Workspace so the SDK and its consumers can be developed, tested and debugged together.

The SEM server and service-owned protocol crate remain in the SEM repository.

## 2. Scope

1. Inspect current AI-PM default branch and PR #49, SEM default branch and PR #36; record exact base/head SHAs and package paths.
2. Verify the SDK crate's package metadata, license, dependencies, features, public API, tests and generated/source files.
3. Add the SDK as a separately named crate under `ai-pm/crates/`; preserve package identity `idevance-sem-sdk`.
4. Add it to the Cargo Workspace and use a local path dependency from AI-PM consumers.
5. Remove only the temporary Git patch/override made obsolete by the local crate; do not alter unrelated registry configuration such as Digua/Kellnr.
6. Preserve the service-owned `idevance-sem-protocol` contract dependency and its upstream ownership.
7. Add or adapt tests proving the SDK crate and AI-PM consumers build and test together.
8. Verify package metadata and packaging independently so a path dependency does not hide a broken crate manifest.

## 3. Non-goals

- Do not move SEM server code or the `idevance-sem-protocol` source crate.
- Do not change SEM API/protocol semantics.
- Do not rename the SDK package.
- Do not publish crates, create tags/releases, deploy, or modify production.
- Do not merge PRs automatically or modify unrelated CI/registry policy.

## 4. Inputs and constraints

- ADR-IDE-001 was approved on 2026-12-08 before implementation.
- AI-PM PR #53 and SEM PR #36 are merged; exact completion evidence is recorded below.
- The exact source revision must be pinned and recorded before migration.
- Keep the SDK independent from `pm-api` and application-layer internals.
- Run the repository's documented Cargo format, check, test and Clippy commands as applicable.
- Any discovered incompatibility in the upstream protocol contract must be reported as a blocker, not silently worked around.

## 5. Deliverables

- SDK crate under `ai-pm/crates/`.
- Updated root Cargo Workspace and consumer dependency declarations.
- Updated lockfile and targeted regression/contract tests.
- Migration report with source/base/head SHAs, package metadata, changed files and test results.

## 6. Acceptance criteria

- `idevance-sem-sdk` is a first-class, separately testable AI-PM workspace crate.
- AI-PM consumers resolve it through a local path dependency.
- No temporary Git patch remains for this SDK when the local crate is active.
- `idevance-sem-protocol` remains sourced from its authoritative upstream package.
- Cargo fmt/check/test/Clippy and relevant CI pass on the exact final head, or inherited failures are separately evidenced and classified.
- No service implementation, protocol semantics, Digua registry policy, release or deployment scope is changed.

## 7. Dependencies and authorization

- Dependency: ADR-IDE-001 approval.
- This Task record is Proposed and inactive. Its creation does not authorize source edits, commits, pushes, PR creation, merge, publication or deployment.
- Owner explicitly activated this Task on 2026-12-08. Implementation and merge were separately authorized and completed within the stated scope.

## 8. Completion evidence

- AI-PM implementation PR [#53](https://github.com/Idevance/ai-pm/pull/53) merged on 2026-12-08; merge commit `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- SEM upstream naming PR [#36](https://github.com/Idevance/sem/pull/36) merged; merge commit `b90688614d74bcdec557cb1b5a76d4d979237001`.
- SDK crate `idevance-sem-sdk` is now a separately testable crate under `ai-pm/crates/`; service-owned `idevance-sem-protocol` remains in SEM.
- AI-PM PA-07 #333 and PA-08 #399 passed on implementation HEAD `b71209a0ebfa63a0f59ef624b278075686666af8` (10/10 jobs).
- Follow-up: publish the service-owned protocol crate and retire the duplicate SEM SDK source; tracked separately.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Completed** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
