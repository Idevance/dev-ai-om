# DEV-REVIEW-016 — DEV-TASK-051 Execution-Authorization Channel Remediation Independent Review Request

- Date prepared: 2026-12-11
- Review type requested: **Independent exact-HEAD source, test and CI-evidence review**
- Status: **REQUEST PACKAGE ONLY — NOT A REVIEW RESULT — NOT TASK ACCEPTANCE — NOT PR APPROVAL**
- Review result: [DEV-REVIEW-016 result — PASS at `6f661485`, 2026-12-11](DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-result-2026-12-11.md); verdict is a review result only — not PR approval, not Task acceptance, not merge authorization
- Target source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm), PR #55 branch `feat/team-wide-collaboration-greenfield`
- Review baseline (implementation HEAD): `6f6614853118ff3a4880804742595385aaf342d9`
  - finding baseline (review input): `611964426b494ec9d560cc19372320f8df14d3ab`
  - base: `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - fix commits: `b92bf09d` (F-1 core) → `0eabfd4d` (F-1 family + REST matrix) → `b0e20767` (F-3) → `6f661485` (F-2)
- Documentation repository: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om), main at the commit carrying this request
- Governing design: [DEV-DECISION-005](../decisions/DEV-DECISION-005-callerscope-authorization-freeze.md) (frozen CallerScope / TrustedHuman–ExplicitGrant boundary); policy parent [DEV-TASK-044](../tasks/DEV-TASK-044-machine-credential-team-authority.md); finding source [DEV-TASK-043 F-1/F-2/F-3](../tasks/DEV-TASK-043-pr55-independent-final-review.md)
- Task under review: [DEV-TASK-051](../tasks/DEV-TASK-051-run-execution-authorization-channel-fix.md)

## 1. Independence requirement

The reviewer must not be the author of the implementation commits or of this request, and must independently inspect the pinned source HEAD. CI success, PR mergeability or the executor's local results are not acceptable substitutes for source inspection.

The reviewer should produce a separate review record with: exact source and documentation baselines; files/queries/commands independently inspected; finding ID, severity, exact file/line evidence and impact for every finding; an explicit pass/fail/partial verdict for every criterion in §3; and a statement that no source, database, migration, PR lifecycle, release or deployment was modified by the review.

## 2. Review scope

The four fix commits above only. The reviewer must flag, not absorb, any unrelated change discovered in the range `61196442..6f661485`.

### 2.1 Source surfaces in scope

1. F-1 core: `apps/pm-api/src/pm_runs.rs` (`ensure_authorization_manager`, grant/revoke handlers), `crates/pm-infrastructure/src/repo_runs.rs` (`run_authorization_ctx` binding fix), `crates/pm-application/src/acp06_07.rs` (required `CallerScope`, `Forbidden` fail-closed before any write/audit).
2. F-1 family: `apps/pm-api/src/admin_config.rs`, `apps/pm-api/src/pm_devices.rs` (`ensure_credential_manager`; verify the device-owner branch is preserved as an explicit resource grant and the `is_admin` branch is TrustedHuman-only), `apps/pm-api/src/principals.rs`, `apps/pm-api/src/team_llm_catalog.rs` (`require_admin` covers all 7 handlers).
3. F-3: `crates/pm-application/src/work_item.rs` `my_feed` parameterization (verify no interpolation of client-controlled values remains in that selector and that clause/bind ordering cannot desynchronize).
4. F-2: `.github/workflows/pa08-registry-portability.yml` `windows-mirror-lock` job (no filter → no empty-match; non-zero-passed grep assertion present; job id unchanged).

### 2.2 Test deliverables in scope

- `apps/pm-api/tests/execution_authorization_channel.rs` (same-principal interactive/api_key/service/unknown-purpose/legacy-unknown matrix across execution-authorization, admin config, principals, devices, team LLM catalog; zero-side-effect assertions; cross-tenant 404; device-owner ExplicitGrant allowance; role-policy negatives).
- `crates/pm-application/tests/acp06_07.rs` (service-layer ExplicitGrant rejection with zero authorization-row/audit-row assertions; TrustedHuman path preserved).
- `crates/pm-application/tests/work_item.rs` (F-3 literal-filter cases).
- The reviewer must assess whether the assertions are meaningful (would fail if the guard regressed), not merely present. The DEV-TASK-043 F-1 policy question ("may an explicit `project_member` owner row authorize ExplicitGrant for execution-authorization?") must be verified as settled per DEV-DECISION-005 §4: no — this endpoint is a protected human decision and ExplicitGrant is denied regardless of role rows.

## 3. Required independent checks (each needs a verdict)

- **A. F-1 core enforcement**: machine channels (api_key/service/unknown/legacy-unknown) cannot grant or revoke execution authorization through any reachable path; enforcement exists at both handler and service layer; no side effects (authorization rows, audit rows, state) on denial; TrustedHuman tenant-owner and project-owner positive paths preserved; unknown-run 404 semantics preserved for interactive callers.
- **B. Binding-defect fix**: `run_authorization_ctx` binds the caller principal; the tenant-owner branch is now genuinely evaluated for TrustedHuman callers and unreachable for ExplicitGrant; confirm the fix does not newly grant any previously-denied non-interactive caller.
- **C. Family gates**: each of the four family surfaces requires TrustedHuman before role authority; device-owner explicit-grant semantics preserved; hidden-resource 404 behavior preserved where pre-existing.
- **D. Frozen-design conformance**: no Bot user type, no new RBAC/authorization taxonomy, no `auth_mode`-derivation change, no schema migration, no API-contract change beyond the intended denials; consistent with DEV-DECISION-005 and the DEV-TASK-044 V1 matrix.
- **E. F-3**: selectors parameterized; injection-shaped and apostrophe filters behave as literals; legitimate filter behavior unchanged (including DEV-TASK-050's My Feed/count/mark-all-read semantics).
- **F. F-2**: the job can no longer report SUCCESS on zero executed tests; CI log at the review head shows real execution (`8 passed`).
- **G. Test quality**: matrix assertions are discriminating (negative tests would fail on regression); no assertion weakening of DEV-TASK-050/047 suites (`team_authority_matrix`, feed suites unchanged in asserted semantics).
- **H. CI correspondence**: PA-07 run `48588938491` and PA-08 run `48588938695` completed SUCCESS at exactly `6f661485` (verify headSha match; Frontend run `48588938533` is pending and explicitly non-blocking per Owner instruction — not a pass claim).
- **I. Scope discipline**: diff range `61196442..6f661485` contains only the in-scope changes; no unrelated refactors, no dependency changes, no migration.

## 4. Out of scope / prohibited

- No PR approval, merge, label or review submission on GitHub; no source edits; no database/production operations; no activation of DEV-TASK-048 (that review Task belongs to the DEV-TASK-044 children and remains Proposed / Not Activated); no modification of the frozen design.
- Findings must be registered (new DEV-TASK or recorded review findings) rather than fixed by the reviewer.

## 5. Executor-reported evidence (to be independently re-verified, not accepted on faith)

- Local: `execution_authorization_channel` 6/6; `acp06_07` 6/6; `work_item` 12/12; `execution_read` 4/4; full pm-api/pm-application/pm-infrastructure regression green except the 3 pre-existing `e2e_flow` environment failures (GitLab `192.168.2.16:22` unreachable, identical at the finding baseline); changed-file rustfmt clean; clippy adds no warnings beyond the pre-existing baseline; F-2 step local replica 8/8 with grep match.
- CI at `6f661485`: PA-07 `48588938491` SUCCESS; PA-08 `48588938695` SUCCESS (8/8 jobs; `windows-mirror-lock` log shows `running 8 tests / test result: ok. 8 passed`).
