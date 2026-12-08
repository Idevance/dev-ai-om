# DEV-TASK-025 — Consolidate Artifact Client SDK into AI-PM Workspace

- Task ID: `DEV-TASK-025`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **IMPLEMENTATION**
- Status: **Proposed — inactive pending ADR approval, package-name resolution and explicit Owner activation**
- Priority: P2 (maintainability / developer workflow)
- Created: 2026-12-08
- Owning repository: `Idevance/ai-pm`
- Related ADR: [ADR-IDE-001 — AI-PM Repository, SDK and Frontend Boundaries](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md)
- Related upstream: [Artifact Service PR #36](https://github.com/Idevance/artifact-service/pull/36), [AI-PM PR #49](https://github.com/Idevance/ai-pm/pull/49)

## 1. Objective

After ADR-IDE-001 is approved, the Artifact client crate identity is resolved, and this Task is explicitly activated, move the AI-PM-consumed Artifact client SDK crate into the AI-PM Cargo Workspace so SDK and consumer changes can be developed, tested and debugged together.

The Artifact Service server and service-owned contract crate remain in the Artifact Service repository.

## 2. Mandatory package-name resolution

The Owner discussion used the name `idevance-artifact-sdk`, while the current AI-PM PR #49 and Artifact Service PR #36 identify the consumer crate as `idevance-artifact-client` and the separate contract crate as `idevance-artifact-contract`.

Before any move or rename:
1. Inspect the exact package names and paths on Artifact Service PR #36 and AI-PM PR #49.
2. Confirm whether `idevance-artifact-client` is the intended client SDK and whether the Owner intends to rename it to `idevance-artifact-sdk`.
3. Record the resolved package name and compatibility impact in the Task execution report.
4. Do not rename a published package, Cargo package, Rust library target or public import path without explicit Owner approval.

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
- Do not silently rename the client package.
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
- Package name and public Rust API compatibility are preserved or changed only under explicit Owner approval.
- Relevant Cargo checks/tests/Clippy and exact-head CI pass, or inherited failures are separately evidenced and classified.
- No Artifact Service implementation, Digua registry policy, release or deployment scope is changed.

## 7. Dependencies and authorization

- Dependencies: ADR-IDE-001 approval; package-name resolution in §2.
- This Task is Proposed and inactive. Its creation does not authorize source edits, commits, pushes, PR creation, merge, publication or deployment.
- Implementation requires explicit Owner activation and must follow the repository's Git authorization discipline.
