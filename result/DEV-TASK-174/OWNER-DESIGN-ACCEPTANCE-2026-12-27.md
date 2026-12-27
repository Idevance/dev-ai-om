# DEV-TASK-174 Backend Design Baseline — Owner Acceptance

- **Date:** 2026-12-27
- **Decision:** **ACCEPTED — Backend implementation baseline**
- **Authority:** Owner instruction in the project-control conversation: “go”, in direct response to the request to formally accept the DEV-TASK-174 design baseline and authorize DEV-TASK-176 Backend.
- **Scope of acceptance:** Backend physical data model, executable migration strategy, provider-owned HTTP API contract, and their OQ/I/AC traceability as captured at the repository baseline below. This acceptance does **not** accept the UI interaction candidate, does not approve a production migration, and does not authorize deployment/release.

## Exact accepted artifacts

Repository: `Idevance/dev-ai-om`

Baseline commit: `131bfa038cc04aa8ceaa8ffb50666e9dd434a2c1` (main, verified 2026-12-27)

| Artifact | Blob SHA | Accepted role |
|---|---|---|
| `result/DEV-TASK-174/BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md` | `3266f171d1db3362c100d635b4e5f3c3180bc4a8` | Backend physical model, invariants, role boundaries, two-stage migration and executable DB behavior |
| `result/DEV-TASK-174/MIGRATION-0084-0085-EXECUTABLE-SQL.md` | To be pinned in task evidence before implementation; same accepted main baseline | Migration 0084 preparation, Owner triage phase, atomic 0085 migration and post-checks |
| `result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md` | `fae469d80883e2918d9956544ff19435bed97deb` | Provider-owned REST routes, DTOs, authorization, errors, idempotency and opaque timeline cursor |
| `result/DEV-TASK-174/TRACEABILITY-MATRIX-OQ-I-AC.md` | `5a384678ea9285a2158aeb7d54075954d40a55f1` | Required backend/API invariants and BT/CT assertions, including revision-round 5 tests |

The accepted contract is read together with the HCI-01 V0.4 accepted semantic baseline and the Owner Decision Record. The above artifacts are not permission to silently alter those semantics.

## Owner decisions frozen into implementation

1. **U-5 — existing data:** preserve/map existing Alpha/local GoalChat data (Option A), with a complete inventory and backup. Every legacy inactive Subject requires an explicit per-row Owner authorization and outcome. No automatic inference, bulk default outcome, fabricated actor, timestamp, rationale, or ODR provenance. Stage A (0084) precedes Owner triage; Stage C (0085) remains fail-closed until all required rows are explicitly resolved.
2. **U-6 — references:** Alpha does not provide explicit context-reference removal. Once created, a context reference persists; do not implement a removal endpoint, soft-delete semantic, or UI/backend behavior implying removal.
3. Existing HCI-01 V0.4 domain semantics remain authoritative; GoalChat/Subject/Discussion are implemented against the accepted independent model, not by opportunistically reusing legacy Conversation persistence.
4. Vue 3 `Idevance/ai-pm-frontend` remains the sole active frontend direction. This Backend acceptance does not reopen React or authorize frontend changes.

## Conditions and non-authorizations

- All BT/CT tests in the traceability matrix are obligations for implementation; their prior status was **defined but not executed**. Acceptance of the design does not claim those tests pass.
- Migration 0084/0085 must first be rehearsed on isolated test PostgreSQL with seeded legacy fixtures, catalog/ACL assertions, real concurrent sessions, and deterministic rollback/retry evidence.
- The Owner alone performs and authorizes each inactive-row triage decision through the trusted process. Backend implementation may build the verifier, capability roles, runbook and fail-closed gate, but may not decide outcomes.
- No production database connection/migration, Alpha deployment, release, PR merge, or production data mutation is authorized by this acceptance.
- DEV-TASK-176 is separately activated by the same Owner “go” instruction, within its task-specific scope. The Vue 3 frontend task DEV-TASK-177 remains Proposed / Not Authorized pending its own gates.

## Result

The Backend portion of DEV-TASK-174 is now the accepted implementation baseline. DEV-TASK-176 may proceed. Any required semantic change must be raised as an explicit change request and accepted before implementation diverges from this baseline.
