# Project Control Session — Execution Handoff and Result Intake Templates

- Status: **Active manual templates**
- Governing protocol: [DEV-PLAN-009 — Project Control Session and Multi-Session Execution Operating Model V1](../plans/DEV-PLAN-009-project-control-session-and-multi-session-execution-v1.md)
- Authority: Owner-confirmed manual operating protocol, 2026-12-09
- Scope: Human-led coordination of Tasks executed in another ChatGPT Session, Codex client or approved Agent/Harness
- These templates do not create Task authorization, activate a Task, or authorize implementation, merge, release, deployment or production/shared-database operations.

Use the handoff when a Task is ready to be dispatched. Use the result intake when the Owner returns an executor submission. Tailor or omit fields only when explicitly marked not applicable with a reason. Never leave critical authority, baseline or acceptance details to executor inference.

---

## 1. Task Execution Handoff

Copy the completed section below into the selected execution client/session. Replace every placeholder. If a value is unknown, state that it is unknown and define a safe discovery step or stop condition.

```markdown
# Task Execution Handoff — <TASK-ID>: <TITLE>

## 1. Task identity and authority
- Task ID / title:
- Task type:
- Current Task Status:
- Authorization state:
- Authorization source and date:
- Authorized scope:
- Goal / Requirement / Decision / WorkPackage:
- Dependencies and their verified states:
- Coordinator / integration owner:

## 2. Intended outcome
- Problem:
- Expected deliverables:
- What must be true when the Task is accepted:

## 3. Mandatory context packet
- Target repository instructions (AGENTS.md and applicable local instructions):
- KB index and relevant KB sources/revisions:
- ProjC index and relevant project/repository facts:
- PC index and relevant product sources/revisions:
- Related plans, decisions, requirements, Tasks and reviews:
- Relevant source files, PRs and exact commits actually inspected:
- Known facts:
- Assumptions:
- Unknowns / conflicts:
- Context not loaded (and why):

Do not claim a source was inspected unless it was actually read. If any mandatory cognition domain is unavailable, disclose it and follow the fail-closed rules in the cognition loading policy.

## 4. Exact starting baseline
- Repository / system:
- Branch / ref:
- Expected base commit / HEAD:
- PR / issue and current state:
- Worktree expectation:
- Environment / target:
- Baseline verification steps:

## 5. Verification baseline (mandatory dispatch packet)

- Baseline owner / verified date:
- Source baseline: repository/system, branch/ref, exact base SHA, PR/issue state, worktree and environment:
- Behavior baseline: current behavior, authoritative requirements/decisions/contracts, invariants to preserve:
- Known defects, limitations and existing failures (with evidence):
- Test baseline: relevant existing tests, exact commands, latest known results/CI runs, required services/fixtures:
- Coverage matrix (mark Applicable or N/A with reason):
  - Normal/happy paths:
  - Error/failure paths:
  - Boundary/invalid inputs:
  - State transitions and stale/concurrent updates:
  - Permissions/security/authorization:
  - Integration/API/contract compatibility:
  - Build/release/artifact isolation:
  - Documentation/configuration/data migration (as applicable):
- Exit criteria: pass conditions and required evidence for each applicable item:
- Residual risks and checks not run:
- Baseline source links/revisions; facts vs. assumptions vs. unknowns:

The coordinator supplies this baseline; the executor verifies it before work. If missing, stale, contradictory or materially different from reality, stop and report. Do not silently reduce coverage or acceptance criteria. A baseline change requires coordinator reconciliation and Owner approval when it changes scope, behavior, risk or acceptance authority. Review uses the same pinned baseline; newly found criteria are proposed explicitly rather than added invisibly.

Tailor checks to Task Type. Discovery/analysis emphasizes source provenance and uncertainty; design emphasizes constraints and trade-offs; implementation emphasizes regression, failure/boundary and integration paths; validation pins environment and reproducibility; review pins the exact commit and severity/evidence; documentation checks authority and consistency; operations checks preflight, impact, reversibility and recovery. Mark genuinely inapplicable checks N/A with a reason.

## 6. Scope
### In scope
- ...

### Explicit non-goals
- ...

### Files / components / systems allowed to change
- ...

### Parallel execution and write ownership
- Other concurrent Tasks:
- Shared write domains:
- Single integration owner:
- Required sequencing:

## 7. Authorization boundary
### Explicitly allowed
- ...

### Explicitly prohibited
- Merge:
- Release / publish:
- Deployment:
- Production or shared database access/mutation:
- Secrets / credentials / external sharing:
- Other prohibited actions:

### Stop and ask the Owner if
- A product, architecture, security or scope decision is required.
- The baseline differs materially from the specified baseline.
- Required dependencies or permissions are missing.
- Work would touch an unlisted write domain or exceed the authorized scope.
- An irreversible or higher-impact action appears necessary.

A handoff prompt communicates existing authority; it does not grant or expand authority.

## 8. Execution plan
1. Verify repository, branch, HEAD, worktree and relevant instructions.
2. Load and inspect the referenced context and source baseline.
3. Execute only the authorized scope.
4. Run the specified validation.
5. Inspect the final diff and confirm no out-of-scope changes.
6. Capture durable evidence and complete the report below.

## 9. Acceptance criteria
| ID | Observable criterion | Verification | Required evidence |
|---|---|---|---|
| A1 | ... | ... | ... |

## 10. Risk, impact and recovery
- Affected systems / users / data:
- Failure modes / blast radius:
- Reversibility:
- Recovery / rollback:
- Irreversible effects (or None):

## 11. Required execution report
Return the completed **Execution Result Intake** structure below. Include exact links/SHAs and test evidence. Redact secrets and personal data.

## 12. Return and escalation
- Submit substantial reports/audit records/test evidence as durable artifacts and identify the proposed path `result/<TASK-ID>/` in `dev-ai-om`. Do not write to that repository unless the handoff explicitly authorizes the exact result path; otherwise return the artifact to the coordinator for review and archival.
- Include exact source repository, branch, commit SHA, CI run/review identifiers and verification status in the result artifact index.
- Return the report to the coordinating Project Control Session.
- Do not mark the Task Completed or approve your own work.
- Report blockers, failures, deviations and newly discovered work explicitly.
- Wait for Owner approval before any action outside the authorization boundary.
```

---

## 2. Execution Result Intake

The Owner can paste this structure with the executor's report, or the coordinator can use it to normalize an unstructured submission. A claimed PASS is not acceptance.

```markdown
# Execution Result — <TASK-ID>: <TITLE>

## 1. Submission identity
- Task ID / title:
- Submission date:
- Executor tool / session:
- Repository / target:
- Branch / base SHA / final SHA:
- PR / issue:
- Worktree state:
- Claimed result: PASS / BLOCKED / FAILED / SCOPE_VIOLATION

## 2. Work actually performed
- Changes made:
- Files / systems changed:
- Commits / pushes / PR actions:
- Actions not performed:
- Deviations from the handoff:

## 3. Acceptance evidence
| Criterion ID | PASS / FAIL / NOT RUN | Evidence (exact link, SHA, log or artifact) | Reviewer notes |
|---|---|---|---|
| A1 | | | |

## 4. Commands and validation
| Command / check | Executed? | Exit code | Result / evidence |
|---|---|---|---|
| | | | |

Distinguish local tests, CI, integration tests, runtime evidence and independent review. Do not report a check as passing if it was not run.

## 5. Scope and authorization compliance
- All changes within authorized scope?:
- Any prohibited or unexpected actions?:
- Any shared/production data touched?:
- Any credentials or sensitive data exposed?:
- Final diff reviewed for unrelated changes?:

## 6. Failures, limitations and residual risk
- Blockers:
- Failed or skipped checks:
- Known defects / regressions:
- Unresolved questions:
- Recovery / cleanup performed:
- Follow-up work suggested:

## 7. Executor conclusion
- Claimed result: PASS / BLOCKED / FAILED / SCOPE_VIOLATION
- Reason:
- What remains incomplete:

## 8. Coordinator-only reconciliation (do not fill as executor acceptance)
- Task contract and authorization verified:
- Each acceptance criterion mapped to sufficient evidence:
- Current source/PR/CI state independently checked:
- Scope compliance confirmed:
- Review outcome: ACCEPTED FOR REVIEW / REMEDIATION REQUIRED / BLOCKED / REJECTED
- Task Status transition:
- Authorization transition (if any) and authority:
- Evidence / review record:
- Follow-up Task or Owner decision:
- Coordinator and date:
```

---

## 3. Coordinator intake checklist

Before changing a Task to **In Review** or **Completed**, verify:

- [ ] The exact Task, pinned Verification Baseline and applicable contract have been identified.
- [ ] Actual starting state matched the baseline, or approved baseline drift/amendment is recorded.
- [ ] Every applicable coverage category is mapped to exit criteria and evidence; N/A items have reasons.
- [ ] The executor's baseline and final source identifiers are independently checked where possible.
- [ ] Every acceptance criterion has an evidence-backed result.
- [ ] Test execution is distinguished from test pass; CI is distinguished from runtime validation.
- [ ] The actual diff and actions comply with the authorized scope.
- [ ] Deviations, skipped checks, blockers and residual risks are recorded.
- [ ] Required independent review and human acceptance gates are satisfied.
- [ ] The canonical Task file is updated before the Task Register and Status Board.
- [ ] Related WorkPackage, Requirement, Decision, Plan and evidence records are reconciled.
- [ ] The next work batch is selected from the overall dependency and conflict graph.

A Task is **Completed** only when its acceptance criteria and required acceptance gates are satisfied. Executor claims, green CI, an open PR or a pushed commit are not sufficient by themselves.

## 4. Relationship to existing contracts

The Verification Baseline is mandatory in every handoff and must be reconciled against the final submission. It does not grant authority or expand Task scope.

- [DEV-PLAN-009](../plans/DEV-PLAN-009-project-control-session-and-multi-session-execution-v1.md) governs the manual cross-session coordination lifecycle.
- [TASK-TEMPLATE.md](../tasks/TASK-TEMPLATE.md) remains the canonical Task record template.
- [Task Status Model](../tasks/README.md) governs Status and Authorization.
- [Cognition Loading Policy](../../cognition/loading-policy.md) governs KB, ProjC and PC context loading.
- [Harness Task Dispatch Contract](harness-task-dispatch-contract.md) remains **Proposed** unless separately activated by the Owner. These templates do not activate it.
