# DEV-TASK-026 — Isolate AI-PM Frontend Build and Delivery Boundary

- Task ID: `DEV-TASK-026`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **IMPLEMENTATION**
- Status: **Proposed**
- Authorization: **Not Authorized** — inactive pending ADR approval and explicit Owner activation; no source edits, commits, PR, merge, deployment or release
- Last Updated: `2026-12-09`
- Execution Links: None — implementation has not been activated or dispatched
- Priority: P2 (maintainability / developer workflow)
- Created: 2026-12-08
- Owning repository: `Idevance/ai-pm`
- Related ADR: [ADR-IDE-001 — AI-PM Repository, SDK and Frontend Boundaries](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/smark-pm-architecture-decisions/ADR-IDE-001-ai-pm-repository-boundaries-v1.0.md)

## 1. Objective

After ADR-IDE-001 is approved and this Task is explicitly activated, establish an independent frontend application build, test, CI and deployment-artifact boundary while keeping the frontend source in the AI-PM repository.

This is a repository-internal separation, not a frontend repository extraction.

## 2. Scope

1. Audit the current frontend directory, package manager, lockfile, build scripts, test setup, Docker/deployment packaging and existing CI workflows.
2. Confirm the actual frontend source directory and retain its current location unless the audit finds a concrete reason to change it.
3. Establish frontend-owned dependency installation, type checking, linting, unit tests, E2E tests and production build commands.
4. Establish path-filtered frontend CI so frontend-only changes do not unnecessarily run unrelated backend workflows, while retaining a full integration workflow for cross-boundary changes and release candidates.
5. Identify the existing authoritative API contract (for example, OpenAPI or another generated contract source); use one source of truth for frontend API types and validation.
6. Ensure the frontend consumes backend APIs through HTTP/API contracts and does not import Rust backend implementation details or private server modules.
7. Produce an independently buildable frontend deployment artifact; document how it is versioned and coordinated with backend compatibility.
8. Update developer documentation and CI workflow ownership.

## 3. Non-goals

- Do not create a separate frontend Git repository.
- Do not redesign screens, navigation, UX or product behavior.
- Do not change API semantics or backend authorization behavior.
- Do not introduce a second manually maintained API schema.
- Do not change production routing, deploy or release without separate authorization.
- Do not weaken the full integration gate to make path-filtered CI appear green.

## 4. Inputs and constraints

- ADR-IDE-001 must be approved before implementation.
- Keep source history in the existing AI-PM repository.
- Discover current tooling and contract source before selecting or adding tools.
- Preserve existing supported developer workflows; avoid introducing a second package manager.
- Clearly distinguish frontend unit/build success from backend/frontend integration acceptance.

## 5. Deliverables

- Frontend build/test/lint/typecheck command contract.
- Independent frontend CI workflow with appropriate path filters.
- Explicit full integration CI workflow and documented trigger conditions.
- Authoritative API contract consumption/generation/validation path.
- Independently buildable frontend deployment artifact and developer documentation.

## 6. Acceptance criteria

- Frontend can be installed, checked, tested and built without invoking Cargo.
- Frontend changes have an appropriate independent CI path.
- Backend changes do not needlessly execute frontend-only checks unless contract or integration impact requires them.
- A full integration gate still validates the frontend/backend boundary.
- Frontend API types and validation derive from one authoritative contract.
- Frontend remains in the AI-PM repository; no UX or API behavior changes are introduced.
- Exact-head CI evidence and changed-file list are recorded.

## 7. Dependencies and authorization

- Dependency: ADR-IDE-001 approval.
- This Task is Proposed and inactive. Its creation does not authorize source edits, commits, pushes, PR creation, merge, deployment or release.
- Implementation requires explicit Owner activation and must follow the repository's Git authorization discipline.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
