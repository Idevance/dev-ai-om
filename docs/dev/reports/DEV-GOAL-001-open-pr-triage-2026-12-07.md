# AI-PM Open PR Triage — 2026-12-07

- Report status: Current GitHub metadata snapshot and planning triage; not a source-code review or merge recommendation
- Observed: 2026-12-07
- Development-management repository: `luqizheng/dev-ai-om`
- Development-management baseline: `main @ 620fd307e1831e2ad555418e71f8be8e08fdec90`
- Product implementation repository: `luqizheng/ai-pm`
- Product baseline: `master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Scope: All Open PR metadata in ai-pm, compare status against current master, and pull_request workflow runs for each observed PR head

## 1. Executive summary

At the observation time, `ai-pm` had **12 Open PRs; all 12 were Draft**. None should be treated as merge-ready solely from its title, age, or prior review history.

All 11 PRs based directly on `master` were divergent from the current master. Their branches were between 1 and 23 commits ahead and 96 to 103 commits behind. PR #25 is intentionally stacked on PR #24: it is 18 commits ahead of the exact #24 head, while #24 itself is 17 commits ahead / 102 behind current master.

The current-head workflow-run lookup found:
- No `pull_request` workflow runs for PR #21, #22, #23, #25, #29, #32 or #36.
- Failed runs for PR #24 (Frontend CI, PA-08 Registry Portability), #26 (PA-08 Registry Portability, PA-07 Blast Radius Regression), #27 (Frontend CI, PA-08 Registry Portability), #33 (PA-07 Blast Radius Regression, PA-08 Registry Portability), and #34 (PA-08 Registry Portability).

“No workflow run returned” is not a pass. Failed workflow conclusions are recorded as observed; their root causes and whether they are baseline failures require separate inspection.

## 2. Open PR inventory

All entries below were Open / Draft when queried.

| PR | Topic | Branch relationship to current base | Current-head workflow observation | Triage note |
|---|---|---:|---|---|
| [#21](https://github.com/luqizheng/ai-pm/pull/21) | PDO roadmap | 2 ahead / 103 behind master; diverged | No run returned | Reconcile roadmap with current product and implementation state before treating as execution plan |
| [#22](https://github.com/luqizheng/ai-pm/pull/22) | PDO readiness audit | 7 ahead / 103 behind master; diverged | No run returned | Historical audit; refresh evidence against current master and linked repositories |
| [#23](https://github.com/luqizheng/ai-pm/pull/23) | Planner / Task / Agent collaboration model | 21 ahead / 102 behind master; diverged | No run returned | Reconcile with current Goal, Task, Work Item and confirmed collaboration decisions |
| [#24](https://github.com/luqizheng/ai-pm/pull/24) | PDO-03B Product-scoped Planner | 17 ahead / 102 behind master; diverged | Frontend CI failed; PA-08 failed | Large implementation branch; requires fresh base reconciliation and test-failure classification |
| [#25](https://github.com/luqizheng/ai-pm/pull/25) | PDO-03C Conversation Sharing / Secret Exclusion | 18 ahead of its base (#24 exact head); stacked | No run returned for this head | Draft explicitly awaits independent security review; do not merge independently of #24 |
| [#26](https://github.com/luqizheng/ai-pm/pull/26) | Retire in-repo Runner | 2 ahead / 101 behind master; diverged | PA-08 failed; PA-07 failed | Must verify exactly-one-executor migration and rollback/E2E gates before retiring legacy execution |
| [#27](https://github.com/luqizheng/ai-pm/pull/27) | AUTH-01 proposal creator identity | 1 ahead / 99 behind master; diverged | Frontend CI failed; PA-08 failed | Security-sensitive identity/audit change; fresh source review and failure analysis required |
| [#29](https://github.com/luqizheng/ai-pm/pull/29) | External Agent orchestration architecture consolidation | 23 ahead / 98 behind master; diverged | No run returned | Architecture proposal contains important audit claims, but branch content is not current-master fact or implementation authorization |
| [#32](https://github.com/luqizheng/ai-pm/pull/32) | PC Markdown template readiness audit | 1 ahead / 96 behind master; diverged | No run returned | Use as evidence input to reconcile the competing implementation branches |
| [#33](https://github.com/luqizheng/ai-pm/pull/33) | PC Markdown templates implementation A | 16 ahead / 96 behind master; diverged | PA-07 failed; PA-08 failed | Shares migration version 0063 with #34 under a different migration filename; direct merge is blocked pending reconciliation |
| [#34](https://github.com/luqizheng/ai-pm/pull/34) | PC Markdown templates implementation B | 2 ahead / 96 behind master; diverged | PA-08 failed | Alternative implementation to #33; compare semantics, schema and tests before selecting or combining |
| [#36](https://github.com/luqizheng/ai-pm/pull/36) | Product Function domain object | 5 ahead / 96 behind master; diverged | No run returned | Domain proposal; validate semantic consistency with existing Product, Requirement, Goal, Work Item and Task models |

Counts are GitHub compare metadata snapshots. For PR #25, the comparison is against its actual base branch (#24 head), not directly against master.

## 3. Risk and dependency observations

### 3.1 PRs are not merge-ready as a group

The large behind counts mean that the PR heads do not represent a clean queue against current master. Rebase/merge operations could create conflicts or silently reintroduce stale assumptions. Each branch needs its own source and test review after reconciliation.

### 3.2 PR #24 and #25 form a dependency chain

PR #25 targets the #24 branch. The correct order is to review and reconcile #24 first, then review #25 against the resulting accepted base. PR #25's current `mergeable=true` metadata does not mean it is mergeable into master or security-approved.

### 3.3 PR #33 and #34 are competing PC-template implementations

Both branches add migration version 0063, but with different migration filenames and materially different implementation surfaces. Do not merge both. First compare the domain contract, migration semantics, compatibility behavior, template registry, validation, tests and rollback expectations; then select one or prepare a deliberate consolidated replacement.

### 3.4 PR #26 is coupled to SEM / Runner execution migration

Retiring the in-repo Runner is not a routine cleanup while it may still be the only real execution path for some configurations. Require evidence for one active executor per Run, SEM/Runner E2E, cancellation, uncertain outcomes, restart recovery and rollback before authorizing retirement.

### 3.5 PR #29 is a proposal and audit input, not current truth

Its body contains high-impact architecture and security claims. These must be verified against current `master` source, current formal architecture decisions and the latest SEM / Runner / MCP contracts. Do not copy branch-only findings into accepted product facts without revalidation.

## 4. Recommended next sequence

This sequence is a planning recommendation, not an implementation or merge authorization.

1. **Refresh the security and authority baseline on current master.** Revalidate project/tenant isolation, human-only confirmation, exhaustive MCP tool authorization, Run/Generation fencing, audit attribution and concurrent state transitions. Separate confirmed defects from stale audit claims.
2. **Reconcile the execution-authority transition.** Establish the current production-capable path and explicit migration/rollback gates between legacy `ai-pm-runner` and SEM-managed execution. Keep PR #26 blocked until exactly-one-executor and recovery evidence exists.
3. **Resolve the Planner branch chain.** Review PR #24 against current master and its prior remediation evidence; classify all current-head failures. Only then review PR #25 with an independent security review.
4. **Resolve PC template alternatives.** Use PR #32 as historical audit input, compare #33/#34, and choose one migration strategy. Do not merge two competing 0063 migrations.
5. **Refresh architecture/domain proposals.** Rebase or recreate #21/#22/#23/#29/#36 only after the above source facts and approved decisions are stable. Keep Proposed/Draft status explicit.
6. **Create a phased DEV-GOAL-001 plan only after the current-state evidence matrix is refreshed.** Preserve unknowns and require owner decisions for formal architecture, permission/security boundaries, destructive actions, merge and release.

## 5. Authorization boundary

This report records metadata and proposes a review order only.

- No PR was merged, closed, retargeted, rebased, reset or force-pushed.
- No source code, tests, schema, migrations, runtime, deployment or credentials were changed.
- No architecture proposal in a Draft PR is promoted to an approved decision.
- No failed workflow is waived or reclassified as passing.
- The report does not authorize implementation, merge, deployment, release or standard activation.

## 6. Evidence limitations

- PR inventory and workflow-run results are point-in-time GitHub observations from 2026-12-07.
- Workflow lookup was limited to `event=pull_request` for each exact PR head SHA; other event types and external CI systems were not assessed.
- This pass did not inspect every PR diff, reproduce failures, run tests locally, inspect production deployments or independently certify any security claim.
- Ahead/behind counts are relative to the stated base; PR #25 is stacked on #24.
- Re-query all PR metadata and workflow runs before taking action.

