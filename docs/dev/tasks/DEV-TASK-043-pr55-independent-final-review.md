# DEV-TASK-043 — PR #55 Exact-Head Independent Final Review

- Task ID: `DEV-TASK-043`
- Type: `REVIEW + VALIDATION + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized** — read-only independent review and task-scoped documentation only; no code edits, PR review submission, approval, merge, deployment or release
- Last Updated: `2026-12-10`
- Priority: P1 (required before DEV-TASK-038 acceptance / merge decision)
- Related: DEV-TASK-038, DEV-TASK-030, DEV-TASK-040, DEV-TASK-041, DEV-TASK-042
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Review baseline HEAD: `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e` (re-baselined 2026-12-10 after DEV-TASK-050 rustfmt cleanup)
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
- [ ] Full endpoint/call-site inventory.
- [ ] Frontend/API contract review.
- [ ] Tenant isolation / read and write path sampling across all changed REST modules.
- [ ] Final findings and acceptance recommendation.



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
