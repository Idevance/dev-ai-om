# DEV-REVIEW-028 — PR #55 TEAM-COLLAB Full-Scope Exact-HEAD Review Request

- Date prepared: 2026-12-13
- Status: **REQUEST PACKAGE ONLY — NOT A REVIEW RESULT — NOT PR APPROVAL — NOT MERGE AUTHORIZATION**
- Review type: **Independent full-scope source, migration, test and CI-evidence review**
- Source repository: [Idevance/ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55)
- Target branch: `feat/team-wide-collaboration-greenfield`
- Exact source HEAD: `3b77345739ae92ae43459f151d8026ccc079e078`
- PR base SHA at preparation: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Observed master SHA: `20262a91111a89c6c7c2f8f6662885944a0fedfa`
- PR state: OPEN, non-draft; GitHub mergeability: `mergeable=false`, `mergeable_state=dirty`
- Documentation authority: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om), main
- Related implementation closures: DEV-TASK-030 (accepted; PR #57 merged into feature base) and DEV-TASK-051 (accepted; DEV-REVIEW-016 PASS at earlier exact HEAD `6f6614853118ff3a4880804742595385aaf342d9`)
- Related integration coordination: PR #55 Conversation comments dated 2026-12-13; migration order #55 first, then PR #34 with its migration moved to 0067.

## 1. Independence and exact-head rules

The reviewer must be a separate agent/session that did not author the implementation commits, this request package, or the previous review result. The reviewer must independently inspect the exact source HEAD above and verify all claims against primary repository evidence. Prior reviews of earlier SHAs, executor summaries, green CI on another SHA, or this request package are not substitutes.

If PR #55 HEAD changes before or during review, stop and re-anchor the entire review to the new exact SHA. Record source HEAD, base SHA, merge base, documentation main SHA, and the precise diff range.

Produce a separate durable review-result document containing:
- explicit **PASS** or **CHANGES_REQUIRED** overall disposition;
- criterion-by-criterion verdicts;
- all findings with severity, exact file/line, impact, reproduction/evidence, and required remediation;
- explicit count/status of unresolved P0/P1/P2/P3;
- commands and test/CI run IDs, with exact tested SHAs;
- reviewer identity/session independence statement;
- confirmation that review performed no source edits, PR approval, merge, rebase, force-push, database mutation/reset, deployment, or release.

## 2. Required review scope

Review the full PR #55 implementation diff, not just the last documentation-only commit. The PR currently reports 349 changed files and includes the TEAM-COLLAB Greenfield implementation and subsequent security/authorization fixes.

### A. Product and API contract
- Team ownership of Projects and Project creation/bootstrap contract, including mandatory `team_id`.
- Team Product creation/list behavior, creator-as-initial-owner semantics, and separation of responsibility metadata from authorization.
- Project list/detail/general/members contract and Team visibility semantics.
- Confirm API DTOs, error behavior, validation, and authorization match the implementation and current design docs.

### B. Authorization and security
- DEV-TASK-030 accepted security closure: audit SSE tenant/team scoping; Task update authorization via owning Project/Team; docproc document/version/job/report/artifact/download reads scoped to authorized Team/Project; fixture helper lockdown; synthetic/implicit bootstrap safety.
- DEV-TASK-051 / DEV-REVIEW-016: CallerScope, TrustedHuman vs ExplicitGrant, execution authorization channel, family gates, and My Feed SQL parameterization.
- Tenant isolation remains absolute.
- Active human Team membership grants only the approved Team-wide human collaboration scope.
- API-key/client-credential/service/Agent channels do not inherit human Team-wide access; explicit resource grants remain narrow.
- Protected actions retain human hard gates; no self-approval or caller-supplied scope authority.
- Audit and denial paths must not leak cross-Tenant or cross-Team data.

### C. Database migrations and operational safety
Inspect the actual migration directory and migration execution/replay behavior for:
- `0063_team_project_ownership.sql`
- `0064_drop_approver_grant.sql`
- `0065_system_team_fixture_anchor.sql`
- `0066_fixture_team_lockdown.sql`

Verify:
- migration ordering, uniqueness, idempotency/transaction assumptions, constraints, indexes, grants/revocations, SECURITY DEFINER/INVOKER semantics, function owner/search_path/EXECUTE privileges;
- ledger and runbook agree with the actual migration files, including 0066;
- clean-database replay and migration test coverage;
- documented 0063 precondition: existing disposable development/test databases containing Project rows require explicitly authorized reset/recreation; no automatic reset, destructive DDL/DML, hidden backfill, or shared/production DB operation;
- migration 0063–0066 sequence remains intact. PR #34's PC migration must be 0067 and integrated only after #55; verify no duplicate SQLx migration versions on the reviewed tree.

### D. Tests and evidence quality
Independently inspect tests for:
- Team/Project ownership and bootstrap behavior;
- same-Tenant cross-Team and cross-Tenant authorization negatives;
- machine/service/Agent explicit-grant boundaries;
- audit SSE subscriber isolation;
- Task update and docproc parent/child ID-guessing boundaries;
- fixture/bootstrap restrictions;
- migration replay, migration ledger consistency and migration version uniqueness;
- DEV-TASK-051 execution authorization and family gates;
- meaningful assertions that would fail if the relevant guard regressed.
Assess test coverage for both positive and negative paths, not just test presence.

### E. Scope and integration
- Inspect all commits and changed paths; identify unrelated changes or scope drift.
- Compare against current master and report integration conflicts/risk. Do not update/rebase the branch during review.
- Treat the 43 `ai-frontend/` paths as historical-tree content requiring the explicit merge-plan treatment; do not recommend blindly restoring or deleting them. The current frontend baseline does not contain that tree.
- Respect the integration decision: #55 first; PR #34 migration moved from 0063 to 0067 and merged only afterward.

## 3. CI and gate evidence snapshot

At preparation, GitHub check-runs for exact HEAD `3b77345739ae92ae43459f151d8026ccc079e078` show 8/8 completed SUCCESS:
- Linux full tests shard 1/4
- Linux full tests shard 2/4
- Linux full tests shard 3/4
- Linux full tests shard 4/4
- windows-mirror-lock
- Linux workspace doctests
- public-registry-build
- linux-test-archive

Run: [CI Tiered run 49063906913](https://github.com/Idevance/ai-pm/actions/runs/49063906913).

**PA-07 and PA-08 are NOT VERIFIED at this exact HEAD in the evidence snapshot.** Earlier exact-head PA-07 evidence on older SHAs and PA-08 evidence on older SHAs must not be carried forward. The reviewer should inspect workflow configuration and current Actions run history, but must not claim either gate passed unless a run's head SHA exactly equals the reviewed HEAD and its conclusion is success.

GitHub PR Reviews and inline review threads were empty when this request was prepared. The PR conversation contains a review request comment, but a request/comment is not a submitted review.

## 4. Required final disposition

A PASS requires:
- no unresolved P0/P1 security or correctness findings;
- all required criteria above verified with source and test evidence;
- exact-head PA-07, PA-08, and CI evidence green, or an explicit documented Owner-approved gate exception (reviewer cannot grant an exception);
- migration directory, ledger, runbook and replay behavior consistent;
- integration risks fully enumerated.

Otherwise return CHANGES_REQUIRED and list blocking findings. Do not soften findings to achieve PASS.

## 5. Prohibited actions

Review only. Do not:
- edit source, tests, migrations, workflow files, or PR branch;
- approve, merge, close, retarget, rebase, or force-push PR #55;
- modify PR #34 or its migration;
- run migrations against shared or production databases, reset/recreate any database, deploy, publish, or release;
- change the frozen permission model or infer missing product behavior.

If remediation is needed, report findings and stop. Remediation must be separately authorized and reviewed on its own exact HEAD.

## 6. Expected handoff

Submit the result as a new document under `docs/dev/reviews/` on `Idevance/dev-ai-om/main`, following the DEV-REVIEW-016 request/result evidence standard. Then post the result link and concise disposition in PR #55 Conversation. This request document itself does not constitute assignment, review execution, approval, or merge authorization.
