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
| `result/DEV-TASK-174/MIGRATION-0084-0085-EXECUTABLE-SQL.md` | `92ec3044db09263bb532a92cb43a4d62df786c64` | Migration 0084 preparation, Owner triage phase, atomic 0085 migration and post-checks |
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


## Owner acceptance update — HTTP contract revision round 6 (2026-12-27)

- **Decision:** **ACCEPTED — replacement HTTP contract baseline blob**.
- **Prior accepted blob:** `fae469d80883e2918d9956544ff19435bed97deb` (baseline commit `131bfa038cc04aa8ceaa8ffb50666e9dd434a2c1`).
- **New accepted blob:** `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf` (`result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md`, verified at `954b046bb043aa5d439c75f1292b2e6ee4fbc1e7)).
- **Review basis:** exact line-level comparison of the old and new blobs. Changes are limited to (1) explicit status separation between the provider-owned DRAFT candidate, previously accepted Backend baseline, central IVP inventory, and unapproved IVP delta proposal; (2) alignment of U-6 wording with DEV-032 D32-2 (no reference removal/revocation/deletion or implicit cleanup); (3) alignment of Consumer wording with DEV-032 D32-3 (Vue 3 `Idevance/ai-pm-frontend` as the sole planned HCI-01 frontend; React is historical/paused); and (4) a revision-round 6 decision/status note. No HTTP route, DTO, error-code, authorization, or idempotency behavior was changed.
- **Acceptance effect:** the new blob replaces the prior HTTP contract blob in the accepted Backend design baseline. The candidate document itself remains labeled provider-owned `DRAFT`; this record fixes the accepted design artifact and does not turn the candidate into an approved central protocol.
- **Unchanged boundaries:** the central `protocol/IVP-AI-PM-HTTP-001.md` remains Existing implementation inventory / full route-level extraction pending; `IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` remains `PROPOSAL / DRAFT`; no implementation, migration, database operation, test execution, deployment, release, or DEV-TASK-177 activation is authorized by this update.



## Owner authorization — DEV-TASK-176 migration numbering (2026-12-28)

- **Decision:** APPROVED. The DEV-TASK-174 HCI-01 V0.4 migration candidate sequence is renumbered to **0086** (inactive Subject triage preparation) and **0087** (formal V0.4 migration).
- **Reason:** `Idevance/ai-pm/master@586e039db2fed653898d7d491255f636a40ec1d2` already contains DEV-TASK-181 migrations `0084_project_cognition_role.sql` and `0085_cognition_cut.sql`. These files are unrelated and must remain untouched.
- **Scope:** numbering and corresponding migration identifiers/references only. Domain semantics, physical schema design, data retention/mapping, authorization, migration transaction behavior and acceptance conditions are unchanged.
- **Implementation boundary:** this authorization permits updating the DEV-TASK-174 candidate artifacts and DEV-TASK-176 planning references, and preparing the corresponding 0086/0087 implementation. It does not authorize running migrations against Alpha/production, deploying, merging PR #89, or starting DEV-TASK-177.


## Owner authorization — DEV-TASK-176 migration collision resolution (2026-12-29)

- **Decision:** APPROVED. Superseding the 2026-12-28 numbering allocation, DEV-TASK-176 now uses **0087** for inactive Subject triage preparation and **0088** for the formal HCI-01 V0.4 migration.
- **Reason:** `Idevance/ai-pm/master` contains DEV-TASK-181 migration `0086_remove_legacy_llm_roles.sql` (blob `b869cde5bb622d3f51d743400f3870a02fd075aa`). Migration 0086 must remain untouched.
- **Scope:** numbering and corresponding candidate identifiers/references only. The approved domain semantics, physical schema design, data-retention/mapping decisions, authorization rules and migration behavior are unchanged.
- **Implementation boundary:** update DEV-TASK-174 candidate artifacts and DEV-TASK-176 planning references for 0087/0088. This does not authorize production/Alpha migration, deployment, merge, or DEV-TASK-177.


## Owner superseding decision — Greenfield baseline correction (2026-12-29)

**APPROVED / SUPERSEDES U-5 migration assumptions for DEV-TASK-176.** Owner clarified that AI-PM remains under development, has no users and has no historical data. The prior U-5 Option A preservation/mapping workflow was based on a legacy-data premise that does not exist in the current project. Do not inventory, back up, restore, map or per-row triage hypothetical legacy rows. Do not create the inactive-Subject preparation migration or its ODR/triage ledger and lock infrastructure. The formal HCI-01 V0.4 greenfield schema migration is 0087 (0086 is occupied by DEV-TASK-181). This changes the implementation/migration path, not the accepted user-facing V0.4 domain semantics. Ordinary runtime authorization, transaction integrity, concurrency and audit requirements remain. No database execution, deployment, merge or release is authorized.
