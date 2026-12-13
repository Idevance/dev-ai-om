# DEV-TASK-NNN — <Task title>

- Task ID: `DEV-TASK-NNN`
- Goal: `DEV-GOAL-NNN`
- Type: `DISCOVERY | ANALYSIS | DESIGN | IMPLEMENTATION | VALIDATION | REVIEW | DOCUMENTATION | OPERATION` (combine only when needed)
- Status: **Proposed**
- Authorization: **Not Authorized** — registration is not dispatch authorization; cite the explicit authority when activated
- Last Updated: `YYYY-MM-DD`
- Owner: <accountable owner / coordinating role>
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-NNN/` — create/populate when durable execution artifacts are produced; see [Task result archive rule](README.md#task-result-and-evidence-archive)
- Related Requirements / Work Items / Milestones / WorkPackages: <IDs and links>
- Source baseline: <repository, branch, exact commit SHA, date>

## 1. Objective

<Outcome this Task must produce. State what changes or evidence will exist when accepted.>

## 2. Scope

- <In-scope item>

## 3. Non-goals

- <Explicitly excluded work and actions>

## 4. Inputs and constraints

- <Required context, source documents, exact revisions, assumptions and constraints>

## 5. Deliverables

1. <Concrete deliverable>

## 6. Verification baseline

Every dispatchable Task must carry a task-type-appropriate, evidence-backed verification baseline. Do not use a generic test list without checking applicability.

- Source baseline: repository/system, branch/ref, exact base SHA, PR/issue state, worktree and relevant environment.
- Behavior/contract baseline: current behavior, authoritative requirements/decisions/contracts, invariants that must remain true, and known regressions or limitations.
- Test baseline: existing relevant tests, exact commands, last known results/CI state, required services/fixtures and environment assumptions.
- Coverage matrix: applicable normal paths, error paths, boundary conditions, state transitions, permissions/security, concurrency/integration and build/release checks. Mark each item Applicable or N/A with a reason.
- Exit criteria: observable pass conditions, required evidence, acceptable residual risks and checks that must not be skipped.
- Baseline provenance: source links/revisions and date verified; distinguish verified facts from assumptions and unknowns.

The coordinator establishes this baseline before dispatch. The executor verifies that the actual starting state matches it. If the baseline is missing, stale, contradictory or materially different, stop and report; do not silently weaken or redefine it. Any baseline change requires coordinator review and Owner approval when it changes scope, behavior, risk or acceptance authority. Reviewers assess against the same pinned baseline and acceptance matrix; newly discovered criteria must be recorded as a proposed baseline change, not silently added mid-review.

Tailor verification by Task Type: DISCOVERY (source coverage, provenance, facts vs. hypotheses, unknowns); ANALYSIS (method, assumptions, evidence and alternatives); DESIGN (constraints, alternatives, trade-offs, decision status and unresolved points); IMPLEMENTATION (regression, error/boundary paths, compatibility, integration and applicable build checks); VALIDATION (fixed environment, reproducible steps, expected/actual results); REVIEW (pinned commit, scope, severity and evidence); DOCUMENTATION (source authority, links, terminology and consistency); OPERATION (preflight, safety, impact, reversibility, recovery and postconditions).

## 7. Acceptance criteria

- [ ] <Verifiable condition>
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 8. Dependencies and risks

- Dependencies: <Task/Requirement/decision IDs, or None>
- Risks / blockers: <Known risks, or None>

## 9. Authorization boundary

- Authorized actions: <Exact operations and repositories allowed>
- Prohibited actions: <Merge, release, deployment, production/shared DB, secrets, destructive operations, or other exclusions>
- Authorization source: <Owner decision / approved plan / other explicit authority and date>
- Stop conditions: <Conditions requiring Owner judgment>

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| YYYY-MM-DD | <actor> | <what changed> | <exact link / SHA> |

## 11. Status log

Append-only. Record each transition with date, previous Status / Authorization, new Status / Authorization, reason, actor and evidence.

- YYYY-MM-DD: Created as **Proposed / Not Authorized**. <Reason and source authority, if any>

## 12. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and the required human acceptance is recorded. Link the acceptance decision and evidence. If the Task is cancelled or superseded, record the authority and successor where applicable.
