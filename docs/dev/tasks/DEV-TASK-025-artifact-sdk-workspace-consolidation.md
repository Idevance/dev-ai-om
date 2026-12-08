# DEV-TASK-025 — Consolidate Artifact Client SDK into AI-PM Workspace

- Task ID: `DEV-TASK-025`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **IMPLEMENTATION**
- Status: **Active — Owner activated on 2026-12-08**
- Priority: P2 (maintainability / developer workflow)
- Created: 2026-12-08
- Owning repository: `Idevance/ai-pm`
- Related ADR: [ADR-IDE-001 — AI-PM Repository, SDK and Frontend Boundaries](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md)
- Related upstream: [Artifact Service PR #36](https://github.com/Idevance/artifact-service/pull/36), [AI-PM PR #49](https://github.com/Idevance/ai-pm/pull/49)

## 1. Objective

After ADR-IDE-001 is approved and this Task is explicitly activated, move the AI-PM-consumed `idevance-artifact-client` crate into the AI-PM Cargo Workspace so SDK and consumer changes can be developed, tested and debugged together.

The Artifact Service server and service-owned contract crate remain in the Artifact Service repository.

## 2. Mandatory package-name resolution

The Owner confirmed on 2026-12-08 that `idevance-artifact-client` is the correct client SDK package name. Current AI-PM PR #49 and Artifact Service PR #36 use `idevance-artifact-client` for the client crate and `idevance-artifact-contract` for the separate contract crate.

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

- Dependency: ADR-IDE-001 approved on 2026-12-08. Package-name resolution is complete: `idevance-artifact-client`. Owner explicitly activated this Task on 2026-12-08.
- Implementation is authorized within this Task's stated scope: source edits, local validation, commits, pushes and creation/update of an implementation PR.
- PR merge, crates.io publication, Git tags, GitHub Releases, container publication, deployment and production rollout are not authorized and require separate Owner approval.
- Follow the repository's Git authorization discipline and record exact source/head SHAs and validation evidence.
