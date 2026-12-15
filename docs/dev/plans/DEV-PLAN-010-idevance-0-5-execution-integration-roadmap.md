# DEV-PLAN-010 — Idevance 0.5 Execution Integration Roadmap

- Status: **Proposed coordination plan — not an implementation authorization**
- Goal: [DEV-GOAL-001 — AI-PM self-development](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Created: 2026-12-14
- Parent operating model: [DEV-PLAN-007 — Design-First Portfolio Planning and Batch Execution V1](DEV-PLAN-007-design-first-portfolio-batch-execution-v1.md)
- Cross-session operating protocol: [DEV-PLAN-009](DEV-PLAN-009-project-control-session-and-multi-session-execution-v1.md)
- Baseline: [Idevance 0.5 Cross-Repository Execution Baseline](../reports/IDEVANCE-0.5-CROSS-REPOSITORY-EXECUTION-BASELINE-2026-12-14.md)
- Authority: Owner's instruction to proceed with review and next-step planning. This plan records sequencing only; it does not activate Proposed Tasks or authorize source changes, tests, protocol freeze, merge, release, deployment, host operations or shared/production data mutation.

## 1. Purpose

Translate the eight-repository Idevance 0.5 audit into a conflict-checked portfolio roadmap while reusing existing Tasks and approved design work. The purpose is to reach a four-computer / four-distinct-Task end-to-end execution acceptance without creating duplicate Task, Run, Workspace, cleanup or authority models.

This plan supplements DEV-PLAN-007 and DEV-PLAN-008. It does not replace either plan, the formal Requirement set, the SEM/Runner/Harness/MCP Execution Boundary, or the separately governed WS-0…WS-7 cleanup workstream.

## 2. 0.5 target and exclusions

Target:
- Two human collaborators and four Harness-equipped computers.
- Multiple independent Task/Run executions per Computer, subject to resource-aware admission and isolated Workspaces (Owner decision DEV-DECISION-008).
- Up to four distinct dependency-ready Tasks in concurrent execution.
- One active execution instance per Task by default.
- One isolated Git Worktree / Execution Workspace per Run.
- Basic crash, offline, timeout and restart recovery without blind retry.
- AI-PM Delivery, human Review and human Acceptance remain distinct.

Excluded from this plan: enterprise scheduling, dynamic preemption, automatic conflict resolution, a new MCP Gateway, multi-Agent execution as a core requirement, and broad artifact/log console work.

## 3. Existing Task reuse — no duplicate registration

| Existing record | Current recorded state | Role in this roadmap | Reconciliation rule |
|---|---|---|---|
| DEV-TASK-002 — SEM integration discovery | In Progress / Authorized | Refresh SEM production dispatch, Computer admission, Delivery creation, binding epoch, state/release/deadline facts | Keep read-only. Attach current SEM audit evidence and explicitly separate verified mainline behavior from branch-only proposals. |
| DEV-TASK-003 — Runner integration discovery | In Progress / Authorized | Refresh Windows/Linux host, identity, Data Channel and Workspace/Worktree evidence | Keep read-only. Windows PR #12 fixes W-WORKSPACE-01/02; retain W-WORKSPACE-03 reparse/junction and W-WORKSPACE-04 Git Workspace gaps unless newer evidence disproves them. |
| DEV-TASK-004 — Artifact integration discovery | In Progress / Authorized | Refresh Artifact delegation, revocation, contract pin and LMMS lifecycle facts | Keep read-only. Do not block basic four-machine Task execution on unrestricted Artifact production writes. |
| DEV-TASK-006 — MCP integration discovery | In Progress / Authorized | Refresh AI-PM /mcp, per-tool permission, protected human channel and Delivery result path | Keep read-only. Reconcile merged PR #55 channel gate with open PR #48 hardening; do not describe the human-channel gate as wholly absent. |
| DEV-TASK-036 — Cross-Repository Integration Contracts Design | Proposed / Not Authorized | Canonical read-only cross-service contract design after upstream evidence refresh | Reuse this Task; do not create a parallel 0.5 contract-design Task. It remains gated on DEV-TASK-031 acceptance and refreshed DEV-TASK-002/003/004/006 evidence; preserve its explicit activation gate. |
| DEV-TASK-037 — AI Collaboration and Task Execution Workflow Design | Proposed / Not Authorized | Broader collaboration/product workflow design | Not a prerequisite for the narrow SEM/Runner execution integration unless a concrete contract dependency is identified. |
| DEV-TASK-013 / 014 and DEV-TASK-056…063 | In Review / bounded docs / Proposed as recorded individually | Existing workspace lifecycle and cleanup safety contract portfolio | Do not duplicate or absorb. Consume exact approved decisions and keep destructive cleanup authorization separate from ordinary per-Run Worktree provisioning. |
| DEV-TASK-026 / 053 | Proposed / extraction work completed separately, as individually recorded | Frontend build boundary / repository extraction history | Do not use as a substitute for the TEAM-COLLAB frontend migration Task; first identify whether a canonical existing Task already owns WS-B. |

The individual Task files remain authoritative. This plan does not change their status or authorization.

## 4. Existing PR reconciliation

The following AI-PM PR states were queried on 2026-12-14:

| PR | Current GitHub state | Exact head | Plan treatment |
|---|---|---|---|
| [#55 TEAM-COLLAB](https://github.com/Idevance/ai-pm/pull/55) | Merged | 9be9817075ac57f0dc27deaf0efbf8928d2175fb (merge 44bd2be64838032f409708d817d80c7959c0ded3) | Merged implementation evidence; not equivalent to all Owner Task acceptances. |
| [#48 MCP permission hardening](https://github.com/Idevance/ai-pm/pull/48) | Open | 1d757f244a9ea27bd300b26d97d2d11534b43172 | Independent exact-head review and Owner merge decision remain separate. It builds on merged #55. |
| [#27 AUTH-01](https://github.com/Idevance/ai-pm/pull/27) | Open | f5cade5733909f9b378a1d55204a738506952319 | Existing fix proposal; independent review and current-base revalidation required. Do not create a duplicate AUTH-01 Task. |
| [#26 Runner retirement](https://github.com/Idevance/ai-pm/pull/26) | Open | 86c0d3b7e70eced314ebe71afd84711f5b5badcb | Existing retirement proposal; re-evaluate against current main and approved migration boundary. Do not merge blindly or create another Runner-removal Task. |

PR state is artifact state, not Task completion or authorization. Recheck exact PR head/base immediately before any review, merge or execution handoff.

## 5. Cross-repository dependency sequence

### Stage 0 — Baseline reconciliation (coordination / read-only)

1. Preserve the eight audit SHAs and the checked default-branch HEAD match recorded in the Cross-Repository Execution Baseline.
2. Add the audit report references and exact findings to the existing DEV-TASK-002/003/004/006 records where appropriate; do not mark those Tasks Completed solely because a report was delivered.
3. Refresh current PR and source pins before downstream design.
4. Reconcile current ProjC/PC/KB cognition boundaries and the existing Execution Boundary contract.

Exit: no unresolved source-baseline drift or duplicate responsibility claim is hidden.

### Stage 1 — Canonical execution contract design (read-only implementation-repo access)

Use DEV-TASK-036 only after DEV-TASK-031 is accepted, DEV-TASK-002/003/004/006 evidence is refreshed, and the Owner explicitly activates the design Task. At this review, DEV-TASK-031 remains Proposed / Not Authorized and DEV-TASK-027 remains In Progress, so DEV-TASK-036 is not yet dispatchable. The design must specify:
- AI-PM Business Run ↔ SEM Execution identity and idempotency.
- Computer eligibility/selection, one-slot admission and deterministic no-capacity behavior.
- SEM Delivery creation, binding epoch, poll/claim/receipt/observation and fencing.
- Deadline, timeout, permanent-offline and safe slot release/quarantine.
- Windows/Linux Runner credential bootstrap, rotation/revocation and common Data Channel behavior.
- Per-Run Worktree identity, base commit, evidence, recovery and cleanup integration.
- SEM infrastructure facts versus AI-PM business Run/Delivery terminalization.
- MCP accepted submission versus AI-PM Delivery and human Acceptance.
- Compatibility/versioning, negative authorization cases and exact acceptance matrix.

No protocol is frozen by producing a design draft. Contract owners review their own rows; one integrator owns the cross-repository matrix.

Exit: exact design reviewed, unresolved Owner decisions listed, and explicit Owner disposition recorded. Only then prepare implementation Task contracts.

### Stage 2 — Bounded implementation Task portfolio (not yet registered/activated)

After Stage 1 acceptance, prepare the smallest non-overlapping implementation Tasks:
1. SEM production dispatch/admission/Delivery path.
2. Windows Runner SEM client and per-Run Worktree implementation.
3. Linux Runner SEM client and per-Run Worktree implementation.
4. AI-PM Run cleanup Worker integration, if current source audit confirms no existing Task owns it.
5. Frontend TEAM-COLLAB WS-B migration, after checking current Task register for an existing owner.
6. Cross-service integration test harness and four-computer acceptance.

Do not create these implementation Task records before the execution contract is accepted and exact source/write scopes are known. This is consistent with DEV-PLAN-007's rule against implementation Tasks while essential semantics remain unresolved.

Existing PR #26/#27/#48 must be reconciled with their existing Tasks and not duplicated by these future Tasks.

### Stage 3 — Execute in dependency order

1. SEM dispatch path and its contract tests.
2. Windows/Linux Runner clients and Worktree behavior against the same accepted protocol; parallelize only after shared contract freeze and disjoint repository write scopes.
3. AI-PM business-state/cleanup integration and frontend Team migration in bounded, independent batches.
4. Four-computer end-to-end validation with fault injection and human closeout.

No source implementation starts under this plan without separate explicit Owner authorization for the relevant Task.

### Stage 4 — Artifact production-write gate

Artifact issuance/revocation and LMMS upload-intent/finalize/hash-attestation/orphan cleanup remain a separate gate. Keep Artifact Service in controlled integration until the authorization and object lifecycle are verified or the Owner explicitly approves a narrow downgrade. Do not make this gate a blocker for the basic Git-based Task Delivery demonstration.

## 6. WS-0…WS-7 cleanup workstream separation

The current cleanup portfolio is governed by DEV-PLAN-007 WS-0 evidence baseline, DEV-TASK-013/014, DEV-TASK-056 and child workstreams DEV-TASK-057…063. It has stricter resource identity, reservation, authorization, mutation-exclusion, Git preservation, release-completion and fail-closed requirements.

That portfolio is related to the safe lifecycle of Run Worktrees, but it is **not the same deliverable** as creating, assigning and using an ordinary per-Run Worktree. Do not:
- duplicate its cleanup authorization protocol in this 0.5 plan;
- treat WS-0 Owner confirmation as wire/protocol freeze or implementation authorization;
- activate WS-3/WS-4 platform enforcement or destructive cleanup through this plan;
- broaden cleanup scope to repository mirrors/caches;
- infer that a Runner cleanup PR or test authorizes physical cleanup.

The execution integration design must consume the applicable accepted cleanup/lifecycle decisions and explicitly define where ordinary workspace disposal hands off to the separately authorized cleanup protocol.

## 7. Minimum 0.5 acceptance

The final validation Task must demonstrate, with exact commits and reproducible evidence:
- four computers registered, one active slot each;
- four distinct ready Tasks executing concurrently;
- fifth Task deterministically waits/no-capacity while all four slots are occupied;
- no duplicate active Run for a Task and no over-admission on a Computer;
- unique Worktree/Workspace per Run with base commit and identity evidence;
- authentic Runner start/exit/receipt/observation evidence;
- kill, offline, timeout, restart/reconnect and uncertain-outcome handling without blind duplicate execution;
- MCP submission accepted into AI-PM Delivery independently of process exit;
- Review, protected approval where applicable and human Acceptance remain separate;
- cleanup is safe or explicitly retained/quarantined and recoverable;
- full traceability from Task through Business Run, SEM Execution, Runner Process/Workspace, Delivery, Review and Acceptance.

CI green, a merged PR or mocked executor does not substitute for this evidence.

## 8. Authorization and stop conditions

This plan is **Proposed**. It authorizes no implementation, test execution, protocol freeze, branch/PR mutation, merge, release, deployment, credential issuance, host operation, physical cleanup or production/shared database operation.

Stop and request Owner disposition if:
- a proposed change alters an approved Requirement, product/architecture decision or WS-0 cleanup invariant;
- AI-PM and SEM authority boundaries conflict;
- the same Task/Run can be active twice or a Computer slot can be released without sufficient evidence;
- Runner credentials or protected human decision channels are ambiguous;
- an implementation Task overlaps an existing Task or PR without an explicit integration owner;
- a current source/PR base differs from the recorded audit pin.

## 9. Status

**Proposed — coordination sequence only.** Existing Task statuses and authorizations remain unchanged. Implementation Task registration is deferred until Stage 1 contract acceptance and exact write-scope definition.


## 8. Owner decision amendment — same-Computer parallel execution (2026-12-16)

The §2 target "one active execution slot per computer" is superseded by [DEV-DECISION-008](../decisions/DEV-DECISION-008-multi-task-parallel-execution.md). V1 targets multiple independent Task/Run executions concurrently on one Computer, subject to SEM resource-aware admission and atomic reservations. The existing target of one active execution instance per Task by default remains unchanged.

Each active Run retains an isolated execution Workspace, per-repository Git Worktree and unique branch, Harness Session, process-containment identity, and durable journal. The plan must not treat the number of concurrent Runs as a fixed constant until Task resource profiles, conservative defaults, thresholds, and Windows/Linux capacity evidence are established. Resource exhaustion or stale telemetry queues/rejects new admissions and must not terminate active work.

This amendment changes the architecture target and roadmap assumptions only. Existing implementation Tasks and protocol contracts require provider/consumer reconciliation; this is not implementation authorization.
