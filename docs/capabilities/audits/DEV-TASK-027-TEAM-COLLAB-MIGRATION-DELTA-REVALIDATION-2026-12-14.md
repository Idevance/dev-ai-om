# DEV-TASK-027 — TEAM-COLLAB Migration 0063–0066 Delta Revalidation

- Date: 2026-12-14
- Audit type: **Read-only migration / Rust write-path / test-source reconciliation**
- AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Scope: migrations `0063`–`0066`, their directly corresponding authorization/bootstrap paths, and test-source coverage.
- Runtime / tests / database: **NOT EXECUTED / NOT QUERIED**.
- Authorization: Existing DEV-TASK-027 read-only source audit; documentation writes in `dev-ai-om` only.

## 1. Result

The four migrations added after the previously inventoried 0001–0062 range form one coherent TEAM-COLLAB Greenfield change set. Their principal database invariants are reflected in the current Rust authorization and bootstrap paths, and the inspected test sources contain targeted coverage for cross-tenant ownership, Team-based visibility/governance, and fixture-function lockdown.

| Migration | Purpose | Source-level disposition |
|---|---|---|
| 0063 | Project owning-Team identity and same-tenant composite constraints | **Reconciled** with `authz.rs`, `approver.rs`, `bootstrap.rs`; targeted test source exists |
| 0064 | Remove legacy `core.approver_grant` table | **Reconciled** with Team-member governance gate; targeted positive/negative test source exists |
| 0065 | Seed System Team/dev-off fixture anchor and add per-tenant fixture-Team helper | **Reconciled** as fixture-only support; 0066 hardens its execution surface |
| 0066 | Revoke PUBLIC execution and preserve SECURITY INVOKER; remove runtime lazy fallback | **Reconciled** with bootstrap fail-closed path and dedicated test source |

This is source and migration reconciliation, not proof that migrations were applied successfully to a live database or that tests pass.

## 2. Migration 0063 — Project owning Team and same-tenant relational constraints

DDL at blob `9aa154f7efa2ee980b3c0b63d05494199dc0bb8c`:

- Adds `UNIQUE (tenant_id, id)` anchors to `core.team` and `core.product`.
- Adds `core.project.team_id UUID NOT NULL` and composite FK `(tenant_id, team_id) → core.team(tenant_id, id)`.
- Adds same-tenant composite FKs for Product→Team, TeamMember→Team, ProductMember→Product, and both endpoints of ProductProjectLink.
- Retains the pre-existing single-column FKs and their existence/CASCADE semantics.
- Adds `idx_project_team_status(team_id, status)`.

Rust reconciliation:

- `crates/pm-application/src/authz.rs` blob `c81b9ea379d9add8febee82551625d5dc6ebfa8a`: project visibility is derived from `core.project.team_id` and `core.team_member` for trusted interactive/off humans; explicit-grant channels continue to require `core.project_member`. Queries pair Team and Project by tenant. Protected lifecycle operations require a Team Owner; ordinary collaboration requires an active human Team member.
- `crates/pm-application/src/approver.rs` blob `8b7e9e8272f038e20de018c6e8cda300f45190a3`: formal governance checks the Project's owning Team, active human principal and Team membership; no Project-scoped approver grant lookup remains in the authorization query.
- `crates/pm-application/src/bootstrap.rs` blob `44c47995ad74b3f60cc81179b6c51275f7fc2390`: `BootstrapRequest.team_id` is required; bootstrap checks the Team exists under the authenticated tenant, checks real caller membership on the owned path, and inserts `team_id` into `core.project` (lines 280–315, 337–347).
- `apps/pm-api/src/support.rs` blob `a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab`: REST project visibility delegates to the shared Team-aware `CallerScope` predicate; deleted Projects remain invisible.

Targeted test-source evidence in `apps/pm-api/tests/team_project_ownership.rs` blob `4cae664d94f4bd892ddf6ab957efa0da09277694`:

- `bootstrap_requires_existing_team_in_tenant` (85): missing owning Team rejected.
- `bootstrap_rejects_cross_tenant_team` (116) and `db_composite_fk_blocks_cross_tenant_project_team_row` (141): application and DB composite-FK cross-tenant rejection paths.
- `team_member_reads_project_without_project_member_row` (172): Team-wide human visibility does not require a Project Member row.
- `explicit_channel_without_membership_stays_blind` (256): explicit-grant channel remains fail-closed without Project membership.
- `team_member_confirms_without_grant_or_membership` (348): owning-Team member governance passes; non-Team human and Agent principal negative cases are also present.
- `owned_bootstrap_requires_caller_team_membership` (634) and `production_project_creation_never_creates_fixture_team` (698): owned creation and no-runtime-fixture fallback behavior.

## 3. Migration 0064 — Remove Project Approver grant

DDL blob `3e2ab0c26a2c01ad276599433dfbdd43909ac3c3` drops `core.approver_grant`.

The current application authority is not an empty gate: `approver.rs` replaces the former Lead-or-grant model with owning-Team active-human membership. The `team_member_confirms_without_grant_or_membership` test source (above, line 348 onward) checks both the positive Team-member path and negative non-Team / Agent cases.

Historical design and audit documents may still mention `core.approver_grant` because they describe the pre-TEAM-COLLAB baseline. Such historical snapshots are not evidence that the table or write path remains active. The current migration ledger records 0064 as applied in the source history.

## 4. Migration 0065 — Fixture Team anchors

DDL blob `f6b4d312b095ea8a43599b344fd68ccf44b5a214`:

- Idempotently seeds the SYSTEM_TENANT dev-off human, System Team and Owner membership.
- Adds a partial unique index for per-tenant `fixture-team` anchors.
- Creates `core.fixture_team_id(uuid)` as a SECURITY INVOKER helper for fixture/local-seed use.

The helper is a fixture facility, not a general tenant/team bootstrap API. Migration 0065 alone leaves a broad default EXECUTE surface; migration 0066 is the explicit hardening step and must be read together with 0065.

## 5. Migration 0066 — Fixture helper lockdown and fail-closed bootstrap

DDL blob `9448c4a67d23e86d3a0e6f52c9bb2e409549f6d1`:

- Revokes `EXECUTE` on `core.fixture_team_id(uuid)` from PUBLIC.
- Explicitly sets `SECURITY INVOKER`, preventing a later accidental SECURITY DEFINER change from silently expanding privilege.
- The migration comment records the paired application change: remove bootstrap's lazy fixture-Team fallback.

Rust reconciliation: `bootstrap.rs` lines 280–298 explicitly state that the fallback was removed and reject a missing same-tenant Team before inserting any Project. The inspected implementation has no call to `core.fixture_team_id`.

Dedicated test source: `crates/pm-application/tests/bootstrap_fixture_lockdown.rs` blob `5261cf6ec43ce2cc6275957d9a66ebfdb290afba`:
- `bootstrap_without_existing_team_fails_closed` (19) checks that missing Team creation fails closed.
- `fixture_team_function_is_owner_only_invoker_rights` (64) checks PUBLIC lacks EXECUTE and the function is not SECURITY DEFINER; it also exercises the owner-permitted helper path.

## 6. Evidence boundaries and remaining unknowns

- All migration and Rust evidence is pinned to AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`; blobs are recorded above.
- Test files were inspected only. No tests, services, migrations or database operations were run.
- The composite FK and privilege behavior are established from migration DDL and test source, not from a live PostgreSQL catalog or deployed-role configuration.
- The 0066 migration comment describes the current deployment's migration-role/runtime-role arrangement. This audit did not inspect a production deployment's actual database role grants.
- The migration ledger at the pinned source lists 0063–0066 as implemented. This report supplements the earlier 0001–0062 inventory; it does not rewrite that historical inventory baseline.

## 7. Disposition

1. The 0063 owning-Team and same-tenant constraints are represented in the current application visibility, governance and bootstrap paths.
2. 0064's removal of Project Approver grants is matched by a Team-member governance gate; historical references must be interpreted against their historical baseline.
3. 0065's fixture helper is correctly treated as fixture-only when paired with 0066's PUBLIC revoke and the removal of runtime fallback.
4. Targeted tests exist for the central positive and negative paths, but test execution is **NOT VERIFIED**.
5. No implementation defect is asserted by this delta review. No implementation repository was modified. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation only.
