# DEV-TASK-025 — Consolidate Artifact Client SDK into AI-PM Workspace

- Task ID: `DEV-TASK-025`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **IMPLEMENTATION**
- Status: **Completed**
- Authorization: **Authorized** — bounded SDK workspace consolidation; implementation and merge were explicitly authorized and completed; no further publication/deployment authority is implied
- Last Updated: `2026-12-09`
- Execution Links: [AI-PM PR #53](https://github.com/Idevance/ai-pm/pull/53) (merged); [Artifact Service PR #36](https://github.com/Idevance/artifact-service/pull/36) (merged); final merge commit `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Priority: P2 (maintainability / developer workflow)
- Created: 2026-12-08
- Owning repository: `Idevance/ai-pm`
- Related ADR: [ADR-IDE-001 — AI-PM Repository, SDK and Frontend Boundaries](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md)
- Related upstream: [Artifact Service PR #36](https://github.com/Idevance/artifact-service/pull/36) (merged), [AI-PM PR #53](https://github.com/Idevance/ai-pm/pull/53) (merged)

## 1. Objective

The completed migration moved the AI-PM-consumed `idevance-artifact-client` crate into the AI-PM Cargo Workspace so the SDK and its consumers can be developed, tested and debugged together.

The Artifact Service server and service-owned contract crate remain in the Artifact Service repository.

## 2. Mandatory package-name resolution

The Owner confirmed on 2026-12-08 that `idevance-artifact-client` is the correct client SDK package name. AI-PM PR #53 and Artifact Service PR #36 use `idevance-artifact-client` for the client crate and `idevance-artifact-contract` for the separate contract crate.

Package identity is resolved: use `idevance-artifact-client` as the Cargo package name. Do not use `idevance-artifact-sdk` and do not rename the Cargo package, Rust library target or public import path.

## 3. Scope

1. Inspect current AI-PM and Artifact Service default branches and relevant PR heads; record exact SHAs.
2. Verify package metadata, license, dependencies, features, public API, tests and source ownership.
3. Move only the Artifact client SDK crate into `ai-pm/crates/`, preserving the explicitly resolved package identity.
4. Add it to the Cargo Workspace and use a local path dependency from AI-PM consumers.
5. Remove only the temporary Git patch/override made obsolete by the local crate; do not change unrelated Digua/Kellnr registry policy.
6. Preserve `idevance-artifact-contract` as a service-owned upstream contract dependency unless a separate approved decision changes that boundary.
7. Add or adapt SDK and consumer contract tests; verify package metadata and packaging independently.

## 4. Non-goals

- Do not move Artifact Service server code or its contract source.
- Do not change Artifact API semantics or data model.
- Preserve the confirmed package name `idevance-artifact-client`; do not rename it.
- Do not publish crates, create tags/releases, deploy or modify production.
- Do not merge PRs automatically or modify unrelated registry policy.

## 5. Deliverables

- Artifact client crate under `ai-pm/crates/`.
- Updated Cargo Workspace, consumer dependency declarations and lockfile.
- Tests proving the crate and AI-PM consumers build and test together.
- Package-name decision record and migration report with exact source/base/head SHAs, changed files and test results.

## 6. Acceptance criteria

- The resolved Artifact client SDK is a first-class, separately testable AI-PM workspace crate.
- AI-PM consumers resolve it through a local path dependency.
- No obsolete temporary Git patch remains for this SDK.
- The service-owned contract dependency remains correctly sourced.
- The package name remains `idevance-artifact-client`; public Rust API compatibility is preserved unless a separate explicit Owner approval authorizes a change.
- Relevant Cargo checks/tests/Clippy and exact-head CI pass, or inherited failures are separately evidenced and classified.
- No Artifact Service implementation, Digua registry policy, release or deployment scope is changed.

## 7. Dependencies and authorization

- Dependency: ADR-IDE-001 was approved on 2026-12-08. Package-name resolution is complete: `idevance-artifact-client`.
- Owner explicitly activated this Task on 2026-12-08. Implementation and merge were separately authorized and completed within the stated scope.

## 8. Completion evidence

- AI-PM implementation PR [#53](https://github.com/Idevance/ai-pm/pull/53) merged on 2026-12-08; merge commit `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- Artifact Service upstream naming PR [#36](https://github.com/Idevance/artifact-service/pull/36) merged; merge commit `c276c3cc6535230a626a849a64178e6d5e8f814f`.
- SDK crate `idevance-artifact-client` is now a separately testable crate under `ai-pm/crates/`; service-owned `idevance-artifact-contract` remains in Artifact Service.
- AI-PM PA-07 #333 and PA-08 #399 passed on implementation HEAD `b71209a0ebfa63a0f59ef624b278075686666af8` (10/10 jobs).
- Follow-up: publish the service-owned Artifact contract crate and retire the duplicate client SDK source; tracked separately.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Completed** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
