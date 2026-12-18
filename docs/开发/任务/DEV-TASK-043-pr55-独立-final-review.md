# DEV-TASK-043 — PR #55 Exact-Head Independent Final Review

- Task ID: `DEV-TASK-043`
- Type: `REVIEW + VALIDATION + DOCUMENTATION`
- Status: **In Review** (final review submission recorded 2026-12-13; Owner acceptance and independent-review provenance remain pending)
- Authorization: **Authorized** — read-only independent review and task-scoped documentation only; no code edits, PR review submission, approval, merge, deployment or release
- Last Updated: `2026-12-14`
- Priority: P1 (required before DEV-TASK-038 acceptance / merge decision)
- Related: DEV-TASK-038, DEV-TASK-030, DEV-TASK-040, DEV-TASK-041, DEV-TASK-042, DEV-TASK-044, DEV-TASK-045, DEV-TASK-050
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Review baseline HEAD: `611964426b494ec9d560cc19372320f8df14d3ab` (re-baselined 2026-12-10 after DEV-TASK-050 product-status fixture / assertion-scope correction)
  - Base: `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`

## Objective

Perform an independent, exact-HEAD review of the full TEAM-COLLAB-GREENFIELD implementation in PR #55, separate from implementer reports and CI status. Determine whether the implementation satisfies the approved Team ownership, Team-wide human collaboration, explicit machine-grant, tenant-isolation and governance contracts, and whether any P0/P1 issue blocks Owner acceptance.

## Review plan

1. **Data model and migrations** — Project owning-Team NOT NULL/FKs, tenant composite anchors, Product/Team relationships, migration ordering, Greenfield assumptions, fixture anchors and 0066 execution lockdown.
2. **Authorization primitives** — TrustedHuman vs ExplicitGrant routing, active membership, tenant scoping, soft-delete/archive behavior, Team owner/lifecycle authority, and default-deny behavior.
3. **REST coverage** — enumerate changed handlers and SQL read/write paths; verify no project-ID-only bypass, cross-tenant leakage, missing owning-Team checks, or actor spoofing.
4. **MCP / execution boundaries** — authentication principal provenance, client credentials, device claims, permission gates, human-decision channels, and ordinary Agent write/read grants.
5. **Governance domains** — requirements, PC, ProjC, interaction and knowledge confirmation consistency; record unresolved design questions in DEV-TASK-041/042 rather than silently expanding scope.
6. **Frontend contract** — Project Team selection, Product creation/ownership, member responsibility semantics, settings and API shape alignment.
7. **Tests and CI** — exact-head checks, meaningful negative cases, regression coverage and discrepancies between reported and actual coverage.
8. **Final result** — findings ranked P0/P1/P2/P3 with file/line evidence, residual risks, acceptance recommendation, and explicit Owner decision gates.

## Review rules

- Review the exact HEAD above; if PR head changes, stop and re-baseline before continuing.
- Treat source and tests as untrusted evidence; independently inspect critical implementation paths.
- Do not infer correctness from CI green or PR mergeability.
- Do not modify source or tests. Findings that require changes must first be registered as a DEV-TASK and designed before any Fix.
- Do not submit an approving GitHub review. This is an advisory independent review for the Owner.
- Do not approve or merge PR #55.

## Acceptance criteria

- [ ] All review-plan areas inspected or explicitly marked not reviewed with reason.
- [ ] Findings include exact file/line references and impact.
- [ ] P0/P1 findings either absent or tracked through separately authorized Tasks.
- [ ] CI and frontend queued status reconciled at exact HEAD.
- [ ] Final recommendation clearly distinguishes code review, Task acceptance and merge authorization.
- [ ] Owner receives the final report and retains merge decision.

## Status log

- 2026-12-09: Registered and activated read-only exact-head review after Owner instruction to continue. No code write or PR lifecycle action authorized.
- 2026-12-10: Previous baseline `dde41297` superseded by DEV-TASK-050 implementation commits through exact HEAD `3f8ad9be9167b9970f99181c866cc64c9bff4369`. Re-baselined PR #55 at that exact head; DEV-TASK-050 remediation candidates must be independently inspected before prior P1 findings can be closed.
- 2026-12-10: Final independent review executed at exact HEAD `611964426b494ec9d560cc19372320f8df14d3ab` and recorded below. Verdict: **CHANGES_REQUIRED** (DEV-TASK-050 remediation verified; one new P1-class residual finding F-1 plus CI-evidence qualification F-2). No PR approval, merge or source edit performed; controlled Status deliberately kept `In Progress` pending Owner disposition (per review dispatch instruction not to alter other Tasks' statuses without authorization).
- 2026-12-10: Owner disposition recorded — the recommended path was taken: F-1 remediation registered as [DEV-TASK-051](DEV-TASK-051-run-execution-authorization-channel-fix.md) (In Progress / Owner Authorized) with F-2/F-3 remediation included, and the CallerScope design frozen as [DEV-DECISION-005](../decisions/DEV-DECISION-005-callerscope-authorization-freeze.md). The CHANGES_REQUIRED verdict and all findings are unchanged; Owner acceptance of this review itself remains open.

## Re-baseline after authority remediation — 2026-12-10

PR #55 remains OPEN, non-Draft and unmerged. Current base is `master`; exact head is `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`.

### Remediation evidence to independently verify

- DEV-TASK-044 P1 machine-channel finding: DEV-TASK-046 commit `e8cf431badbeafc464eca886e7c0fc3cc245043d` adds mandatory typed `CallerScope` to Team, Team LLM, Product, Project bootstrap and lifecycle service boundaries.
- DEV-TASK-047 adds same-principal REST channel regression coverage and application/infrastructure service-scope tests at `2b2af6dd26d2fd24040dd4b49771438e4ba2653a`.
- DEV-TASK-045 P2 manager-authority finding: DEV-TASK-049 commit `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580` removes Project Member Owner and Tenant-wide Team Owner fallbacks; manager resolution is tied to target Project owning Team and REST Project-admin routes require TrustedHuman.
- Local test evidence recorded in the child Tasks: DEV-TASK-046 124/124 regression checks; DEV-TASK-047 130 API + 10 service/repository; DEV-TASK-049 154 API + 12 service/repository + 333 workspace library tests. These are executor/coordinator-reported local results, not a substitute for independent source review.
- DEV-TASK-050 CI: PA-07 run 355 **SUCCESS** (unit + integration) on preceding head `6c2250f1`; deleted-Project My Feed filter was added at `3f8ad9be`; PA-07 #358 **SUCCESS** on exact HEAD `f1731520`; PA-08 #424 completed FAILURE: Linux shard 1/4 had 546/548 pass, including one DEV-TASK-050 Product-key fixture failure and one pre-existing ai_role_policy_authority failure. The DEV-TASK-050 fixture was corrected at `daa3dfa7`; subsequent triage showed the second failure was caused by write-handler guard ordering introduced by DEV-TASK-050. Corrected at `ce4625ad`; PA-07 #360 / PA-08 #426 are pending on the latest head. Frontend CI remains non-blocking per Owner instruction. PA-08 run 420 found only rustfmt diffs, corrected in `6c2250f1`.
- PR review submissions and inline review threads were empty at the latest query. No approving GitHub review was submitted.

### Review disposition

The previous P1/P2 findings have implementation candidates and targeted tests, but DEV-TASK-043 must now independently inspect the exact-head code paths before marking them resolved. Continue the read-only review across the full review plan, record exact file/line evidence, and distinguish:
1. remediation present in source;
2. remediation adequately covered by tests;
3. residual P0/P1/P2/P3 findings;
4. Owner Task acceptance; and
5. PR merge authorization.

No PR approval, merge, deployment, release, production/shared database operation or source edit is authorized by this review Task.


## Preliminary review findings — 2026-12-09

### P1 candidate: REST machine channels may inherit Team-wide authority

At exact HEAD `413d2ff`, the REST-reachable risk is **API-key / service / unknown JWTs resolving to the same human principal**, not CPK: CPK `client_credential` tokens are explicitly restricted to `/mcp` and cannot call these REST handlers. The existing `apps/pm-api/tests/human_decision_channel.rs` documents and exercises the same human principal with different `interactive`, `api_key`, `service` and `unknown` tokens. The shared project visibility primitive correctly distinguishes TrustedHuman from ExplicitGrant, but several Product/Project operations accept only the principal ID and therefore cannot apply that distinction.

Confirmed call paths include Product create/list and Product profile/member operations in `apps/pm-api/src/products.rs` / `crates/pm-application/src/product.rs`; Project lifecycle in `apps/pm-api/src/project_lifecycle.rs` / `crates/pm-application/src/authz.rs::is_project_team_owner`; and Project creation in `apps/pm-api/src/pm_lists.rs` / `crates/pm-application/src/bootstrap.rs`. The Product/Project service checks active human Team membership or Team Owner / Product Owner roles but does not receive `auth_mode`. This may allow an API key (or other REST JWT channel) tied to a Team Member/Owner human principal to inherit human Team-wide authority.

This historical P1 finding was formalized as **DEV-TASK-044**; the Owner accepted its design, and the implementation/test work was delivered through DEV-TASK-046/047. The subsequent Project Member Owner scope was handled by DEV-TASK-045/049. The remaining roster/Product feed channel-blind read paths were found during exact-head review and are now tracked by DEV-TASK-050. These remediation candidates remain open until the current exact-head review verifies them; the original `413d2ff` call-path list is historical, not a claim that those same paths remain unfixed.

### P2 design note: project manager authority scoping

`project_member::is_project_manager` and its transaction-local variant query Team Owner membership by Tenant rather than target Project Team. However, V1 `team_onboarding::create_team` enforces one Team per Tenant, so a current cross-Team exploit is not established. The helper is not future-safe if multi-Team Tenants become supported. The remaining question is whether Project Member Owner responsibility rows should continue to grant narrow AI-role/policy management authority. This was registered as DEV-TASK-045 (P2); the Owner accepted the design and DEV-TASK-049 delivered the bounded Project Member Owner authority fix. Independent exact-head review remains required.

### Review progress

- [x] PR metadata and exact-head CI refreshed.
- [x] Migrations 0063–0066 inspected.
- [x] Core visibility primitive and REST visibility helper inspected.
- [x] Product service and Product handlers inspected.
- [x] Project lifecycle and bootstrap paths inspected.
- [x] MCP caller/channel gate and SECURITY-05 test coverage inspected.
- [ ] Full endpoint/call-site inventory. (Sampled 2026-12-10: feeds, project_members, pm_runs, authz, work_item, project_member, auth, support modules plus the DEV-TASK-050 matrix; the sample surfaced F-1 — a complete sweep remains part of the F-1 remediation task.)
- [ ] Frontend/API contract review. (Frontend CI still QUEUED at `61196442`; non-blocking per Owner instruction; not reviewed this session.)
- [x] Tenant isolation / read and write path sampling across all changed REST modules. (Sample scope recorded in the 2026-12-10 final review section.)
- [x] Final findings and acceptance recommendation. (2026-12-10: CHANGES_REQUIRED — see final review section below.)



### Migration rollout gate

0063's `team_id NOT NULL` addition has no backfill and fails on existing Project rows. 0064 drops `core.approver_grant` and would discard any existing grants. CI uses fresh temporary databases; it does not prove any existing deployment database is empty. No database was inspected or modified. Treat empty-table / authorized rebuild-or-migration confirmation as a deployment gate, not as evidence of CI failure.


### P1 finding: Project Member roster read bypasses ExplicitGrant channel boundary

**Exact baseline:** ai-pm PR #55 HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`.

**Affected path**
- `apps/pm-api/src/project_members.rs:50-70`: `GET /v1/pm/projects/{project_id}/members` calls `guard_project` then returns the complete Project Member roster.
- `apps/pm-api/src/project_members.rs:184-205`: `guard_project` passes only `caller.principal_id` and `caller.is_admin` into `caller_can_see_members`; it does not pass or enforce `caller.auth_mode` / `CallerScope`.
- `crates/pm-application/src/project_member.rs:620-654`: `caller_can_see_members` retains an `is_tenant_admin` bypass that returns true for any Project in the caller's Tenant; otherwise it checks owning-Team membership by principal ID only. Neither branch distinguishes TrustedHuman from ExplicitGrant.
- `apps/pm-api/src/auth.rs:136-147, 538-544`: `auth_mode` is derived separately from signed token purpose, while `is_admin` is derived from the resolved principal's Team role. Therefore the same human Team Owner/Member principal can have `is_admin` / Team membership true under an `api_key`, `service` or `unknown` token.
- The endpoint returns `principal_id`, `display_name`, `role`, `kind` and `is_active` for every Project Member. This exposes Team-wide Project roster data through machine/unknown channels without an explicit Project grant; a Team Owner's `is_admin` branch can expose rosters for any Project in the Tenant.

**Evidence / coverage gap**
- DEV-TASK-047 `team_authority_matrix.rs` covers Team roster and Product roster families but contains no `GET /v1/pm/projects/{project_id}/members` case.
- DEV-TASK-049 tests Project Member write authorization (grant/revoke/transfer), not the roster read endpoint.
- DEV-TASK-046/047/049 do not close this read path. This is separate from their successful tested write/service boundaries.

**Impact:** P1 confidentiality-boundary violation. The approved DEV-TASK-044 model requires ExplicitGrant channels to remain limited to explicit Project grants and forbids inheriting Team-wide human visibility solely because a machine credential resolves to a human principal.

**Required disposition:** register a separate remediation Task. The eventual fix must pass a required server-derived `CallerScope` into the roster-read authorization path, remove the `is_admin` channel-blind bypass, define the ExplicitGrant behavior against an explicit `project_member` row, and add same-principal interactive/api_key/service/unknown tests with hidden-resource and no-side-effect assertions. No source edit is authorized by DEV-TASK-043.

This finding is tracked as **DEV-TASK-050 — In Progress / Owner Authorized**. The implementation candidate at exact PR #55 HEAD `3f8ad9be` now passes `CallerScope` into the roster visibility helper, removes the `is_admin` bypass, uses explicit target-Project membership for ExplicitGrant, and adds same-principal API channel tests. My Feed also excludes soft-deleted Projects. Exact-head PA-07/PA-08 validation and independent review are still required before this finding can be closed.

### P1 finding: Product activity feed read bypasses ExplicitGrant channel boundary

**Exact baseline:** ai-pm PR #55 HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`.

- `apps/pm-api/src/feeds.rs:196-230` implements `GET /v1/pm/feeds/products/{product_id}`.
- The handler checks only an active human `core.team_member` row by `principal_id`; it does not derive/check `CallerScope` or `auth_mode`.
- It then returns the Product activity feed via `product_feed`. Thus an `api_key`, `service` or `unknown` credential resolving to the same human principal inherits owning-Team-wide Product feed visibility.
- In contrast, `project_feed_handler` uses `require_project_visible(..., &principal)`, which derives the scope and enforces ExplicitGrant.
- No matching Product-feed channel case was found in DEV-TASK-047's Team authority matrix.

**Impact:** P1 confidentiality-boundary violation. Product activity summaries/details can reveal Team-wide work and activity to machine/delegated channels without a matching explicit Product/Project grant.

**Required disposition:** included in **DEV-TASK-050 — In Progress / Owner Authorized**. The candidate at exact HEAD `f1731520` applies a required channel policy to Product Feed, Product-only Activity Detail and Work Item Detail activity expansion; My Feed rows/counts/mark-all-read exclude Product-only items selected only by Product Member responsibility rows. Same-principal interactive/api_key/service/unknown tests are present. Exact-head PA-07/PA-08 and independent review remain pending; no source edit is authorized by DEV-TASK-043.


## DEV-TASK-050 remediation candidate inspection — 2026-12-10

**Review baseline:** `Idevance/ai-pm` PR #55 HEAD `3f8ad9be9167b9970f99181c866cc64c9bff4369`.

### Source inspection

- `apps/pm-api/src/project_members.rs:187-210`: `guard_project` now passes `CallerScope::from_auth_mode(&caller.auth_mode)`; no `caller.is_admin` is passed.
- `crates/pm-application/src/project_member.rs:622-662`: TrustedHuman requires an active human member of the target Project's owning Team; ExplicitGrant requires a row for the same target Project in `core.project_member`; both are tenant-bound and hide deleted Projects.
- `apps/pm-api/src/feeds.rs:208-238`: Product Feed visibility is TrustedHuman-only in V1; ExplicitGrant fails closed because no Product-scope grant model exists.
- `apps/pm-api/src/feeds.rs:293-323,353-371`: Work Item Detail checks every returned activity's Project/Product resource; Activity Detail checks the resource before marking the activity read.
- `apps/pm-api/src/feeds.rs:139-185` and `crates/pm-application/src/work_item.rs:531-652`: My Feed rows/counts and Mark All Read use channel-aware selectors; ExplicitGrant excludes Product-only activity reached only through Product Member responsibility rows.
- `apps/pm-api/tests/team_authority_matrix.rs:969-1220`: regression matrix covers the same Team Owner principal across interactive/api_key/service/unknown channels, the `is_admin=true` case, explicit Project grant, cross-tenant hidden Project, Product Member responsibility non-grant, Product Feed/Activity Detail/Work Item Detail, My Feed counts and mark-all-read side effects, plus normal owning-Team Member positive paths.

### Preliminary disposition (not final closure)

The two DEV-TASK-043 P1 read-boundary findings now have implementation candidates and targeted API coverage. Source inspection shows the expected channel split, and My Feed selectors now exclude soft-deleted Project activity. Do **not** mark the findings closed yet: PA-07 #355 is **SUCCESS** on preceding HEAD `6c2250f1`; PA-07 #358 **SUCCESS** on exact HEAD `f1731520`; PA-08 #424 remains in progress; the broader full-PR review remains open. Frontend #95 is queued and intentionally non-blocking.


### Re-baseline after test-fixture correction — 2026-12-10

PR #55 head moved to `daa3dfa7214b0d7df452b41dc85acea3ec82afd5` to uppercase the Product key generated by the DEV-TASK-050 integration-test fixture. PA-08 #424's shard 1/4 showed this fixture error; it also exposed a separate failure in the earlier `ai_role_policy_authority::machine_channels_cannot_administer_project_settings` test, which expects 403 but receives `project not found`. That test is outside DEV-TASK-050's changed files and must be triaged separately under its owning task; it is not treated as a DEV-TASK-050 regression. Exact-head PA-07 #359 / PA-08 #425 are pending. Review remains read-only; no PR approval or merge.


### Re-baseline after write-channel ordering correction — 2026-12-10

PR #55 head is now `ce4625ad8fe89163d453b7bb819003c3de254e9b`. The previous PA-08 #424 run exposed two failures; the Product-key fixture was corrected at `daa3dfa7`, and the second failure was traced to the new read-scope guard running before DEV-TASK-049's machine-write 403 guard. Grant/revoke/owner-transfer now reject non-TrustedHuman channels before the visibility lookup. PA-07 #360 completed SUCCESS on preceding logic head `ce4625ad`; PA-08 #426's public-registry job failed only because rustfmt wanted line wrapping in the Product-key fixture, now corrected at `ac9bb36a`. PA-08 #426's Linux archive and Windows mirror-lock were still running at last poll. Exact-head reruns for `ac9bb36a` are pending. Independent review remains read-only; no approval or merge.


### DEV-TASK-050 exact-head source review — 2026-12-10

**Review baseline:** ai-pm PR #55 HEAD `ce4625ad8fe89163d453b7bb819003c3de254e9b`.

- `crates/pm-application/src/project_member.rs:620-665`: `caller_can_see_members` now separates TrustedHuman (active human owning-Team member) from ExplicitGrant (explicit target-Project `project_member` row); both predicates bind tenant and exclude soft-deleted Projects. No Tenant `is_admin` bypass remains in this helper.
- `apps/pm-api/src/project_members.rs:50-70,206-237`: roster GET uses the channel-aware visibility guard; the returned roster fields are only emitted after that guard.
- `apps/pm-api/src/project_members.rs:88-157,159-167`: grant/revoke/owner-transfer handlers now run `require_trusted_human` before the read visibility guard. This is required to preserve DEV-TASK-049's established early 403 for machine/delegated writes; `run_change` retains a defensive TrustedHuman check before database mutation.
- `apps/pm-api/src/feeds.rs:208-238,241-260`: Product Feed is TrustedHuman-only in V1; ExplicitGrant fails closed because no Product-scope grant model is approved.
- `apps/pm-api/src/feeds.rs:293-323,353-386`: Work Item Detail checks the owning Project and each non-matching Project/Product activity before response; Activity Detail checks the resource before marking read.
- `crates/pm-application/src/work_item.rs:531-652`: My Feed rows, counts and Mark All Read share the scope selector; ExplicitGrant uses only active, non-deleted Project Member rows and excludes Product-only activities selected through Product Member responsibility rows.
- `apps/pm-api/tests/team_authority_matrix.rs`: same-principal matrix covers interactive/api_key/service/unknown-purpose/legacy-unknown, explicit Project grant, cross-tenant hidden Project, Product Member responsibility non-grant, Product-only Activity/Work Item Detail, My Feed/count/mark-all-read, deleted Project and TrustedHuman Team Member positive paths.
- The earlier PA-08 #424 failures are now understood and corrected: Product key fixture casing at `daa3dfa7`; machine-write early-403 ordering at `ce4625ad`. No further P1 issue has been identified in the inspected DEV-TASK-050 paths. Exact-head PA-07 #360 / PA-08 #426 are still pending, so findings are not yet closed and this is not a final PR recommendation.


### Re-baseline after rustfmt cleanup — 2026-12-10

PR #55 head is now `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`. PA-07 #360 succeeded on preceding logic head `ce4625ad`; PA-08 #426 found one rustfmt-only difference in `team_authority_matrix.rs`, corrected in this commit. Exact-head PA-07/PA-08 reruns are pending. The Product-key and machine-write early-403 behavior fixes are unchanged by this style-only commit.


### Re-baseline after product-status fixture and assertion-scope correction — 2026-12-10

PR #55 head is now `611964426b494ec9d560cc19372320f8df14d3ab`. Local substitute verification confirmed the `ac9bb36a` shard-1/4 failure was the DEV-TASK-050 matrix fixture inserting `core.product` with `status='active'` (vocabulary retired by migration 0044's rebuilt `ck_product_status`); once seeding was unblocked, a second same-file defect surfaced — the denied-path zero-side-effect assertion counted read-state rows across all principals, contradicting the authorized owning-Team Member read and the open-marks-read (PA-05-09) behavior asserted for the owner within the same test. Both were corrected test-only in `61196442` (`team_authority_matrix.rs`, +8/-3); DEV-TASK-050's confirmed authorization semantics are unchanged and the machine-channel zero-side-effect invariant is preserved at full strength via principal-scoped counting. Local Windows and Linux-container matrix runs are 9/9 (see [fix verification report](../reports/AIPM-PR55-fixture-status-fix-verification-61196442-2026-12-10.md)); these are local results, not GitHub CI passes. PA-07 run `48560397745` / PA-08 run `48560397750` on the new exact head completed **SUCCESS** (same day; PA-08 includes the previously failing shard 1/4); Frontend remains QUEUED and non-blocking per Owner instruction. Review remains read-only; no approval or merge.


## Final independent review — 2026-12-10 (exact HEAD `611964426b494ec9d560cc19372320f8df14d3ab`)

All facts below were re-verified directly by this review session against GitHub (`gh pr view` / `gh run view`, headSha matched) and a clean local clone at the same SHA (`C:\projects\ai-pm` @ `61196442`, working tree clean). Governance inputs loaded: cognition README + loading policy, this Task record, DEV-TASK-050 record, STATUS-BOARD, tasks register, and the two 2026-12-10 verification reports.

### 1. Review baseline and CI correspondence

- PR #55: **OPEN**, not Draft, unmerged, **MERGEABLE**, head = `611964426b494ec9d560cc19372320f8df14d3ab` (matches the expected fixture-fix head; no drift since the last re-baseline).
- **PA-07 Blast Radius Regression** run `48560397745`: completed / **SUCCESS** at exact head `61196442` (unit + integration, includes the DEV-TASK-050 matrix).
- **PA-08 Registry Portability** run `48560397750`: completed / **SUCCESS** — all 8 jobs, including the previously failing `Linux full tests (shard 1/4)`, shards 2–4, linux-test-archive, doctests, public-registry-build, unit, integration, windows-mirror-lock. Qualification: the `windows-mirror-lock` job's SUCCESS is vacuous (see F-2).
- **Frontend CI** run `48560397807`: still **QUEUED** (self-hosted runner offline). Non-blocking per Owner instruction; not counted as passed.

### 2. DEV-TASK-050 remediation paths — independently verified in source

- **CallerScope primitive** (`crates/pm-application/src/authz.rs:33-48`): `from_auth_mode` maps only `interactive`/`off` to TrustedHuman; every other channel (`api_key`, `client_credential`, `service`, unknown) falls to ExplicitGrant. `auth_mode` is derived server-side from the issuer-authoritative `purpose` claim with fail-closed unknown mapping (`apps/pm-api/src/auth.rs:136-152`).
- **Project Member roster** (`crates/pm-application/src/project_member.rs:622-662`): TrustedHuman branch requires an active human owning-Team member; ExplicitGrant branch requires an explicit target-Project `core.project_member` row; both bind `tenant_id` and exclude `status='deleted'`. The former Tenant `is_admin` bypass no longer exists in the helper (no `is_admin` parameter at all). `guard_project` (`apps/pm-api/src/project_members.rs:206-229`) passes only the server-derived `CallerScope`; roster fields are emitted only after the guard.
- **Machine-write preflight ordering** (`apps/pm-api/src/project_members.rs:88-157,159-181`): grant/revoke/owner-transfer run `require_trusted_human` (403) **before** the visibility guard (404), preserving DEV-TASK-049's early-403 contract and avoiding existence disclosure to machine channels; `run_change` retains a defensive re-check before mutation.
- **Product Feed** (`apps/pm-api/src/feeds.rs:208-239`): TrustedHuman = active human owning-Team member (tenant-bound); ExplicitGrant returns `false` — fail-closed because no Product-scope grant model exists; `core.product_member` is never treated as a grant. Denied callers get 404 without existence disclosure.
- **Activity Detail** (`apps/pm-api/src/feeds.rs:353-398`): the resource guard (project → `require_project_visible`; product-only → `require_product_feed_visible`) runs **before** `mark_read_state`, so authorization precedes the open-marks-read side effect (PA-05-09).
- **Work Item Detail** (`apps/pm-api/src/feeds.rs:293-323`): after the item's own project guard, every returned activity is checked against its own Project/Product resource; Product-only activity cannot leak through the embedded timeline to ExplicitGrant. Execution-logs handler is guarded by the same item check.
- **My Feed / counts / mark-all-read** (`crates/pm-application/src/work_item.rs:531-652`): the shared `my_feed_scope` selector gives TrustedHuman project-grant + product-responsibility routing and ExplicitGrant project-grant-only (Product-only activity and Product-Member rows excluded); both branches join `core.project` and exclude `status='deleted'`, so deleted-Project activity cannot be listed, counted or marked read.
- **Cross-tenant / hidden resource**: all predicates bind tenant; cross-tenant Project roster is 404 (matrix-asserted).

### 3. Fixture fix independent verification — PASSED

- Commit `61196442` is test-only: `apps/pm-api/tests/team_authority_matrix.rs`, +8/-3, no source authorization change (diff inspected directly).
- Root cause 1 confirmed against migration `0044_run_start_gates.sql:14-17`: `ck_product_status` allows only `normal/suspended/resuming/archived`; the fixture's `status='active'` violated it (23514) before any assertion ran. Fix writes `'normal'` — the test data now matches the real product-status vocabulary.
- Root cause 2 (masked) confirmed by reading the test flow: the zero-side-effect assertion counted `work_item_read_state` rows across **all** principals, which contradicted the authorized owning-Team Member read and the open-marks-read semantic asserted later in the same test — unpassable by construction. The fix scopes the count to the denied principal (`w.owner_pid`, which is exactly the principal all four machine tokens resolve to), evaluated **before** the owner's own authorized read. A regressed machine-channel guard would still insert a row for that principal and fail the assertion — the zero-side-effect invariant is preserved at full strength, and the member's authorized read-state row no longer trips the count.
- Coverage traps checked: the test explicitly asserts the fixture precondition `me["is_admin"] == true` (`team_authority_matrix.rs:1014-1017`); `machine_tokens` produces api_key (legacy-inferred), service, unknown-purpose (`"teleport"`), legacy-unknown variants (`:43-74`); denials assert 404 **and** no `items` body; the deleted-Project case carries a retained explicit `project_member` row so the ExplicitGrant + deleted branch is genuinely exercised; product-only fixtures seed `project_id = NULL` so the product-only branch is real. PA-08 shard 1/4 SUCCESS at this head proves the matrix now executes on CI (it previously died at seeding).
- Not accepted as closure by test-loosening: no assertion was removed or weakened; the matrix retains TrustedHuman/ExplicitGrant/cross-tenant/Product-Member-non-grant/My-Feed/mark-all-read coverage.

### 4. Findings

**F-1 — P1-class (code, pre-existing relative to base; new discovery of this final review): channel-blind write guard on run execution authorization, plus same-family channel-blind `is_admin` checks on other surfaces.**

- Verified instance: `POST/DELETE /v1/pm/task-runs/{run_id}/execution-authorization` (`apps/pm-api/src/pm_runs.rs:49-51`), guarded only by `ensure_authorization_manager` (`:80-123`), which accepts when `ctx.team_role == Some("owner")`. `team_role` comes from `core.tenant_member.role` (`crates/pm-infrastructure/src/repo_runs.rs:29-56`) with no `CallerScope`/`auth_mode` discrimination and no active-human check; the service layer (`crates/pm-application/src/acp06_07.rs:154+`) inserts the authorization row with no channel check. An `api_key`/`service`/unknown token resolving to a tenant-owner principal therefore inherits tenant-wide human authority for a protected ACP-07 write — the exact inheritance DEV-TASK-044 forbids. The `is_project_owner` branch (explicit `project_member` owner row) also admits ExplicitGrant channels to what is semantically a human execution-authorization decision — a policy question the remediation must settle.
- Same-family candidate surfaces (handler-level channel-blind `is_admin` verified; full path not traced in this session): `apps/pm-api/src/admin_config.rs:42` (`require_system_admin`, embedding-config write surface) and `apps/pm-api/src/pm_devices.rs:218` (device access incl. the credential-issuance path behind it). `team_llm`/`team_onboarding`/`bootstrap` are covered by DEV-TASK-046's service-layer TrustedHuman enforcement (verified present).
- Baseline relationship: `pm_runs.rs`'s PR diff touches only read-path channelization; `ensure_authorization_ctx`/`ensure_authorization_manager`/`acp06_07` are byte-identical to base `1e85c77d` — pre-existing, not a PR #55 regression, but inside this PR's declared review scope and of the same family the PR closes elsewhere. No test covers machine channels on these endpoints.
- Required disposition: register a separate Owner-approved remediation Task (DEV-TASK-044 pattern): pass server-derived `CallerScope` (or an explicit human-decision-channel requirement) into `ensure_authorization_manager` and the ACP-06/07 service boundary; sweep `admin_config`/`pm_devices` and complete the endpoint inventory; add same-principal channel tests. Per this Task's authority boundary, no source edit is made; DEV-TASK-048 remains inactive.

**F-2 — P2 (CI configuration drift, pre-existing): `windows-mirror-lock` is a vacuous pass.**

- PA-08's job runs `cargo test -p pm-infrastructure --lib active_mirror_lock_cannot_be_stolen_even_when_lockfile_mtime_is_stale` (`.github/workflows/pa08-registry-portability.yml:44`), but no symbol matching `active_mirror_lock` exists anywhere in the workspace at `61196442` (repo-wide grep: 0 matches; the test appears to have been removed by commit `9018b816`, 2026-12-02, which predates the PR base). `cargo test <filter>` with zero matches exits 0, so the job's SUCCESS executes 0 tests and contributes no regression signal to PA-08's green at this head (nor at base). Required disposition: restore the test or fix the CI filter in a separately authorized ai-pm change; until then, PA-08 SUCCESS must be read as "8 jobs green, of which mirror-lock is contentless".

**F-3 — P2 (code hygiene / injection-class risk, pre-existing): `my_feed` interpolates query parameters into SQL.**

- `crates/pm-application/src/work_item.rs:556-563` interpolates client-controlled `actor_type`/`activity_type` strings from `GET /v1/pm/feeds/my` directly into the SQL text. Identical code exists at base `1e85c77d`, so this is not introduced by PR #55. Static reading indicates a crafted `actor_type` can terminate the literal and alter the statement's `WHERE` (scope/tenant clauses included); this review did not execute an exploit (read-only review). Even without injection, an apostrophe yields a 500. Required disposition: parameterize the filters in a separately authorized fix; classify P1 if runtime-confirmed.

**F-4 — P3 (pre-existing): bulk read-state endpoint has no visibility guard.**

- `POST /v1/pm/feeds/read-state` (`apps/pm-api/src/feeds.rs:277-291`) accepts arbitrary `item_ids`; the `updated` count distinguishes existing from non-existent items in the tenant (existence oracle) and allows marking invisible items read in the caller's own state. Present at base; caller-scoped state only. Record for the endpoint-inventory follow-up.

**F-5 — P3 (defense-in-depth, pre-existing): activities with neither `project_id` nor `product_id` face no guard.**

- `work_item_detail_handler`/`activity_detail_handler` guard via `if let Some(...)`, and `core.work_item_activity` (`migrations/0051_pa05_work_item.sql:74-92`) permits both columns NULL with no CHECK; `record_activity` (`crates/pm-application/src/work_item.rs:212-246`) also accepts both-`None`. No current production call site was found passing both `None`, so exposure is latent. Recommend a schema CHECK or guard fallback in follow-up hardening.

### 5. Verdict — CHANGES_REQUIRED

- DEV-TASK-050's remediation (roster read, Product Feed, Activity Detail, Work Item Detail, My Feed/count/mark-all-read, deleted-Project exclusion) is **verified correct in source at `61196442`** with meaningful same-principal channel coverage; its two recorded P1 read-boundary findings may be treated as remediated in source. The fixture fix `61196442` independently **PASSES** verification (genuine test-only repair; invariant preserved; matrix now actually executes on CI).
- The PR as a merge candidate is **CHANGES_REQUIRED**: F-1 is a P1-class violation of the Owner-approved DEV-TASK-044 policy inside this PR's review scope and must be either remediated through a separately authorized Task or explicitly waived by the Owner with recorded justification; F-2/F-3 require registration (F-2 qualifies how PA-08 green may be cited). This verdict does not question CI's factual success — PA-07/PA-08 did succeed at this head.
- PR #55 is **not** ready for a no-change merge decision. It **is** ready for an informed Owner decision package: the Owner's real choice is "register F-1 remediation (recommended), then merge" vs "merge with explicit recorded waiver of F-1/F-2/F-3". Independent review passing does not merge the PR; Owner authorization remains required either way.
- Documentation consistency: no semantic conflict found between the DEV-TASK-050 records/verification reports and the inspected code; STATUS-BOARD/tasks-register head and CI references that had fallen behind (`ac9bb36a`/`3f8ad9be`, runs #361/#427/#349/#415) were refreshed to `61196442`/runs `48560397745`/`48560397750` in the same documentation pass.


## Re-review dispatch after security closure — 2026-12-11

- Owner directive `go` authorizes continuation of this existing read-only review Task to perform a fresh full-scope exact-HEAD review of PR #55 after DEV-TASK-030 and DEV-TASK-051 acceptance.
- Re-review target: PR #55, branch `feat/team-wide-collaboration-greenfield`, exact HEAD `6f6614853118ff3a4880804742595385aaf342d9`, base `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`. PR #57 security-closure merge commit `196100922dfbe89a06860218aeec00b6457a0699` is an ancestor of this HEAD (GitHub compare: base `6f661485` vs head `1961009`, merge base `1961009`; 31 commits remain after the security-closure commit).
- DEV-TASK-030 is Owner Accepted / Completed: P0 audit SSE, P1 Task update, P1 docproc, fixture/bootstrap V1/V2 and migration 0063 operational precondition were implemented, merged via PR #57, and independently reviewed PASS (46/46 targeted tests; no unresolved P0/P1). DEV-TASK-051 is Owner Accepted / Completed after DEV-REVIEW-016 PASS at the same PR #55 HEAD.
- The prior CHANGES_REQUIRED verdict remains historical and is **not** silently overwritten. The fresh review must independently re-check the full review plan, confirm the DEV-TASK-030/051 closures in the integrated tree, re-evaluate all remaining P2/P3 findings and CI evidence, then issue a new verdict. No PR approval, merge, deployment, release, production/shared-database operation or reset is authorized.
- PR #55 remains OPEN / unmerged. Its latest recorded PA-07/PA-08 exact-head runs remain SUCCESS and Frontend CI remains FAILURE at pnpm registry install timeout (non-blocking per Owner instruction); reviewer must verify current run/head correspondence before finalizing.


## Final-head re-review and merge reconciliation — 2026-12-14

### Reported review result

- PR #55 final implementation HEAD: `9be9817075ac57f0dc27deaf0efbf8928d2175fb`; base at review: `20262a91111a89c6c7c2f8f6662885944a0fedfa`; reported two-point diff: 306 files, +12,921 / −3,284.
- GitHub review submission: **COMMENTED**, submitted 2026-12-13 10:57:40 UTC by `luqizheng` (the PR author account). The review body reports **PASS**, no unresolved P0/P1/P2, and seven P3 follow-ups. It records exact-head checks of DEV-TASK-030, DEV-TASK-051, B1 run-authorization ownership, migrations 0063–0066, tenant/team boundaries, protected operations and tests.
- Exact-head CI reported in the review/conversation: CI Tiered run `49093397325` SUCCESS; PA-07 run `49093397326` SUCCESS; PA-08 run `49096725749` SUCCESS, all reported against `9be98170`.
- **Independence qualification:** the review text describes itself as independent, but GitHub records the submission under the same account that authored the PR. This metadata does not establish that a separate reviewer/session performed the work. Therefore this coordinator records the PASS as a *reported review result*, not as independently verified acceptance of the independence criterion. The prior 2026-12-10 CHANGES_REQUIRED verdict remains historical and is not overwritten.

### Merge fact (not Task acceptance)

- GitHub reports PR #55 **CLOSED / MERGED** at 2026-12-13 11:13:59 UTC by `luqizheng`, merge commit `44bd2be64838032f409708d817d80c7959c0ded3`, base `20262a91111a89c6c7c2f8f6662885944a0fedfa`. The merge commit has that base as its parent.
- DEV-TASK-043 moves **In Progress → In Review** because the final review submission has been delivered. This Task is not Completed: Owner acceptance and independent reviewer provenance remain unresolved. The merge does not retroactively turn the author-account COMMENTED review into an APPROVED review or prove the independent-review criterion.
- No code, PR, CI, migration, deployment, release, or database operation was performed by this documentation reconciliation.
