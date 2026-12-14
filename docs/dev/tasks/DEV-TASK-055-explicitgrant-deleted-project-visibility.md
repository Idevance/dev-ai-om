# DEV-TASK-055 — Deny ExplicitGrant Access to Soft-Deleted Projects

- Task ID: `DEV-TASK-055`
- Parent: DEV-TASK-030 / DEV-TASK-051 (shared project visibility predicate)
- Type: IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION
- Status: **In Review**
- Authorization: **Authorized** — Owner instruction “推进” on 2026-12-12, limited to ExplicitGrant visibility for soft-deleted Projects and regression coverage
- Last Updated: `2026-12-14`
- Owner: AI-PM Owner / Project Control Session
- Execution Links: [Idevance/ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55), branch `feat/team-wide-collaboration-greenfield`, final PR HEAD `9be9817075ac57f0dc27deaf0efbf8928d2175fb`, merged as `44bd2be64838032f409708d817d80c7959c0ded3` on 2026-12-13 (source fix `832afa34`; regression test `e8a9aedc`; SQL literal correction `8b4aea80`; formatting correction `28dd6c97` fast-forwarded to the PR branch after Frontend CI was disabled). Staging branch `fix/dev-task-055-rustfmt` deleted in the 2026-12-12 ai-pm repository cleanup; see [cleanup report](../reports/ai-pm-branch-pr-cleanup-2026-12-12.md)
- Result Directory: `result/DEV-TASK-055/` — create only when durable execution evidence is produced and archived
- Related Requirements / Work Items / Milestones / WorkPackages: DEV-TASK-030 F3 document-processing visibility; DEV-TASK-051 CallerScope shared predicate; DEV-DECISION-005
- Source baseline: `Idevance/ai-pm` PR #55 exact HEAD `6f6614853118ff3a4880804742595385aaf342d9`; current `master` `d01825638e0f21520191ca31239a2a37263ba281` (PR branch is behind master and must be rechecked before final validation)

## 1. Objective

Ensure an ExplicitGrant caller with a surviving `core.project_member` row cannot read or mutate document-processing resources belonging to a Project whose lifecycle status is `deleted`. Preserve the existing 404 non-disclosure contract and all valid ExplicitGrant access to non-deleted Projects.

## 2. Scope

- Correct the shared `project_visibility_predicate(CallerScope::ExplicitGrant, ...)` so the explicit project-member row is insufficient when the target Project is soft-deleted.
- Audit every direct consumer of this predicate on the PR #55 source baseline, especially document-processing list/detail/child-object paths.
- Add real-database REST integration tests using an API-key/ExplicitGrant principal that has an explicit Project Member row, then soft-delete the Project and verify the resource is hidden.
- Cover the relevant Document → Version → Job → Report / Artifact parent chain, plus processing/cancel/retry/compare/export operations that consume the shared predicate.
- Preserve existing behavior for active/closed non-deleted Projects according to their current authorization rules; do not broaden or narrow TrustedHuman policy.

## 3. Non-goals

- No change to CallerScope, JWT channel derivation, TrustedHuman eligibility or explicit grant issuance/revocation semantics.
- No change to Project Member responsibility/assignment semantics.
- No schema migration or Project lifecycle redesign.
- No change to ACP-07 Run execution-authorization approver roles; that is tracked separately by DEV-TASK-054 pending policy reconciliation.
- Frontend CI remains paused/non-blocking per Owner instruction; do not rerun it.
- No PR approval/merge, deployment, release or production/shared database operation.

## 4. Inputs and constraints

- Cognition loaded: KB `docs/cognition/kb.md`, PC `docs/cognition/product-cognition.md`, ProjC `docs/cognition/project-cognition.md`, loading policy `docs/cognition/loading-policy.md`; repository policy `AGENTS.md`.
- Project access contract: active human Team Members use TrustedHuman; machine/service principals use ExplicitGrant and do not inherit human Team-wide visibility. Deleted Projects must be non-visible, including when an old explicit membership row remains.
- Exact source evidence at PR #55 HEAD:
  - `crates/pm-application/src/authz.rs::project_visibility_predicate`: TrustedHuman checks `p_vis.status <> 'deleted'`; ExplicitGrant currently checks only `core.project_member`.
  - `apps/pm-api/src/docproc.rs` builds Document/Job/Artifact parent-chain checks directly from this shared predicate.
  - `crates/pm-application/src/docproc_service.rs::document_viewer_predicate` uses the same predicate for unfiltered Document lists.
- The implementation branch is behind current master. Do not claim final merge-tree validation until the source diff and CI are checked against the refreshed base state.

## 5. Deliverables

1. Minimal shared-predicate correction on the existing PR #55 branch.
2. Real REST + database regression tests proving ExplicitGrant cannot access soft-deleted Project documents or child resources.
3. Local or CI evidence at the exact updated HEAD; PA-07 / PA-08 are required. Frontend CI is explicitly non-blocking.
4. Updated Task evidence and independent review handoff; no merge.

## 6. Acceptance criteria

- [ ] ExplicitGrant predicate requires the target Project to exist in the same tenant scope and have `status <> 'deleted'`.
- [ ] A machine/API-key caller with a valid explicit Project Member row receives 404 for documents, versions, jobs, reports and artifacts after the Project is soft-deleted.
- [ ] The same caller cannot create/retry/cancel/compare/export through the hidden parent chain; no mutation occurs on denial.
- [ ] Existing positive ExplicitGrant behavior for a non-deleted Project remains unchanged.
- [ ] TrustedHuman behavior remains unchanged.
- [ ] Focused database-backed tests pass; PA-07 and PA-08 pass at the exact final HEAD.
- [ ] Independent review confirms no unrelated authorization or lifecycle behavior changed.
- [x] PR #55 lifecycle fact reconciled: the Owner later merged it on 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3`; this merge was outside this Task's executor authorization and does not constitute Task acceptance.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-030 document-processing F3 implementation; DEV-TASK-051 shared CallerScope implementation; DEV-DECISION-005.
- Risks: shared predicate is reused by multiple read surfaces; tests must enumerate direct consumers to avoid fixing only the REST handler path. PR #55 base drift may affect final CI and mergeability.

## 8. Authorization boundary

- Authorized actions: read/modify the bounded shared visibility predicate and its direct regression tests on the existing PR #55 branch; run relevant local tests and PA-07/PA-08; update this Task's evidence/status.
- Prohibited actions: alter other CallerScope semantics; alter ACP-07 approver roles; schema migrations; production/shared DB access; Frontend CI reruns; PR approval/merge; deployment/release.
- Authorization source: Owner instruction “推进” responding to the 2026-12-12 remediation proposal.
- Stop conditions: any required policy change, schema change, broader authorization redesign, or behavior change beyond hiding soft-deleted Project resources requires a separate Owner decision.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Project Control Session | Registered bounded follow-up after source inspection confirmed ExplicitGrant predicate omits the deleted-Project guard used by TrustedHuman | PR #55 HEAD `6f6614853118ff3a4880804742595385aaf342d9`; source paths in §4 |
| 2026-12-12 | Project Control Session | Added the deleted-Project guard to the shared ExplicitGrant predicate and a database-backed REST regression covering list, versions, process, job/report, cancel/retry, artifact, compare and export; denial assertions verify no job creation or mutation | ai-pm commits `832afa34713bae810d8fe2bbe564d93ac6e497f6`, `e8a9aedcdb45ac381919592d61db5038e555b677`, `8b4aea805d99edda941373a0fa1b7707c2884940`; PA-07 run `48935518812` SUCCESS; CI Tiered run `48935518901`: Windows job SUCCESS, Linux doctests SUCCESS, Linux full test archive in progress, public-registry-build failed only at rustfmt (two formatting diffs in the new test); all other steps in that job SUCCESS. Frontend CI run `48935518829` is in progress because the workflow is still active. |
| 2026-12-12 | Project Control Session | Prepared rustfmt-only correction on a staging branch; did not update PR #55 branch to avoid triggering Frontend CI again before it is disabled | staging branch `fix/dev-task-055-rustfmt` @ `28dd6c97a95a2415cf17b970005c4f20cbca4fd1`; exact two formatting differences from CI addressed |
| 2026-12-12 | Project Control Session | Fast-forwarded the rustfmt correction to PR #55 after the Owner disabled Frontend CI; staging branch removed in the ai-pm repository cleanup; backend CI re-verified green on the new head | PR #55 HEAD `28dd6c97a95a2415cf17b970005c4f20cbca4fd1`; CI Tiered + PA-07 runs 2026-12-12T05:30 both SUCCESS @`28dd6c97`; Frontend CI workflow `disabled_manually`; cleanup report `docs/dev/reports/ai-pm-branch-pr-cleanup-2026-12-12.md` |

## 10. Status log

Append-only.

- 2026-12-12: Created as **In Progress / Authorized** under the Owner's “推进” instruction. Scope is limited to deleted-Project ExplicitGrant visibility and regression coverage; no PR merge authority.

## 11. Completion / closure

Do not mark Completed until the exact-head implementation, tests, CI and independent review are complete and Owner Task acceptance is recorded. PR approval/merge remains a separate gate.


- 2026-12-14: PR #55 merge reconciliation: final PR HEAD `9be9817075ac57f0dc27deaf0efbf8928d2175fb` merged to ai-pm/master as `44bd2be64838032f409708d817d80c7959c0ded3`. Task status moves **In Progress → In Review** because the bounded implementation is in the merged tree. Focused acceptance criteria, exact-final-head test/CI mapping, independent review and Owner Task acceptance remain to be checked; no completion is claimed.
