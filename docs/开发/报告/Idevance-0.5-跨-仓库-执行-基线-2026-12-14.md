# Idevance 0.5 Cross-Repository Execution Baseline

- Status: **Draft — coordination baseline; not an approved architecture decision**
- Date: 2026-12-14
- Scope: Eight-repository read-only normalization for the Idevance 0.5 execution path
- Owner: Project Control Session
- Authorization: Documentation of observed state and proposed sequencing only. This document does not authorize implementation, PR changes, merges, releases, deployments, Task-state changes or destructive operations.

## 1. Purpose and authority

This document consolidates the eight independent repository audits into one cross-repository coordination baseline. It records the observed repository revisions, responsibility boundaries, cross-repository blockers, proposed implementation order and 0.5 acceptance evidence.

It is not:
- a replacement for any Requirement or formal product/architecture decision;
- a new Task system or a source of Task status;
- proof that a design is implemented or production-ready;
- implementation authorization.

Authority remains separated:
- Requirements and formal product/architecture decisions remain in their canonical AI-PM locations until explicitly migrated.
- Development coordination, plans and Task records remain in `dev-ai-om`.
- Source code, migrations, tests, CI and runtime behavior remain authoritative in each implementation repository.
- Human authorization and final acceptance remain explicit gates.

The existing [Execution Boundary: SEM, Runner, Harness and MCP](../../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md) remains the responsibility-boundary reference. This document applies that boundary to the current 0.5 repository state; it does not supersede it.

## 2. 0.5 target envelope

The minimum target is deliberately constrained:

- Two human collaborators.
- Four computers with the approved Harness/Runner environment.
- One active execution slot per computer.
- Up to four distinct Tasks executing concurrently, subject to dependency readiness.
- One active execution instance per Task by default.
- One isolated Git Worktree / Execution Workspace per Run.
- Basic crash, offline, timeout and restart recovery without blind retry.
- Human-controlled review, protected approval and final acceptance.

Out of scope for 0.5:
- enterprise-grade scheduling or dynamic preemption;
- automatic conflict resolution;
- multi-Agent execution as a core requirement;
- a new independent MCP Gateway;
- a broad artifact/log management console;
- unrelated cognition-domain migrations.

The acceptance target is a real four-computer / four-distinct-Task execution demonstration, not a PR-count or CI-only milestone.

## 3. Audited repository baseline

The following SHAs were supplied by the independent read-only audits. On 2026-12-14, the default-branch tip of each repository was queried and matched the supplied SHA in all eight cases. No baseline drift was observed at that check.

| Repository | Audited SHA = checked default-branch HEAD | Cross-repository role |
|---|---|---|
| [mcp](https://github.com/Idevance/mcp/tree/ad43bff7ce5df25a3745b3de85cb8e7ccab7bd50) | `ad43bff7ce5df25a3745b3de85cb8e7ccab7bd50` | Design-only / paused; not the 0.5 execution gateway |
| [linux-runner](https://github.com/Idevance/linux-runner/tree/3053d593a2fef38c90535b6204ac16f340260b41) | `3053d593a2fef38c90535b6204ac16f340260b41` | Linux process supervision foundation |
| [dev-ai-om](https://github.com/Idevance/dev-ai-om/tree/fa228342a7c3c8c310f04636e52b16a056937fbe) | `fa228342a7c3c8c310f04636e52b16a056937fbe` | Development governance and coordination |
| [window-runner](https://github.com/Idevance/window-runner/tree/57b13cc08f730223c1bd8c1adaaded498dd8a199) | `57b13cc08f730223c1bd8c1adaaded498dd8a199` | Windows process supervision foundation |
| [sem](https://github.com/Idevance/sem/tree/e242eee7a1448abebda55b56ddf23033a135589c) | `e242eee7a1448abebda55b56ddf23033a135589c` | Computer selection, admission, dispatch and infrastructure execution facts |
| [ai-pm](https://github.com/Idevance/ai-pm/tree/44bd2be64838032f409708d817d80c7959c0ded3) | `44bd2be64838032f409708d817d80c7959c0ded3` | Task, Business Run, Delivery, Review and Acceptance |
| [artifact-service](https://github.com/Idevance/artifact-service/tree/c83aa1c99b35cfb5490125ad7a2e18524fee8b1c) | `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c` | Artifact and immutable version services |
| [ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend/tree/26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c) | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` | Human-facing project/task/execution/review workflows |

**Evidence limitation:** the HEAD comparison verifies that the audit pins still match the default branches at the time of the check. It does not independently reproduce each audit, run tests, validate CI, or prove runtime behavior. Reported implementation status below remains an audit finding until independently verified against source, tests and runtime evidence.

## 4. Responsibility and state ownership

| Component | Sole responsibility in the 0.5 execution chain | Must not become |
|---|---|---|
| AI-PM | Task/dependency readiness, Business Run, business lifecycle, Delivery persistence, Review and human Acceptance | Runner supervisor or physical workspace manager |
| SEM | Computer eligibility/selection, slot admission, dispatch, Runner-facing execution lifecycle and infrastructure facts | Task business-state or human Acceptance authority |
| Windows Runner | Windows process supervision, workspace/worktree lifecycle, Harness start/stop, observations and evidence | Task or Delivery authority |
| Linux Runner | Linux process supervision, workspace/worktree lifecycle, Harness start/stop, observations and evidence | Task or Delivery authority |
| Harness | Actual delegated engineering work | Approval or acceptance authority |
| MCP (AI-PM `/mcp`) | Tool interface and submitted-result accept/reject decision under the Delivery contract | Execution engine or human approval substitute |
| Artifact Service | Artifact objects, immutable versions, generation jobs and artifact evidence | Task/Run/Acceptance authority |
| Human collaborators | Protected approvals, review judgment and final Acceptance | Automated execution service |

Keep these facts distinct:
1. **Runner Process:** what happened to the local Harness process.
2. **MCP accepted submission / AI-PM Delivery:** whether the submitted result passed the Delivery contract and was persisted.
3. **Human Review / Acceptance:** whether the work is accepted for its business purpose.

Process exit, accepted submission and human acceptance are not interchangeable. Follow the existing Execution Boundary contract for exact state transitions.

## 5. Cross-repository findings

### 5.1 SEM dispatch is the primary end-to-end blocker

The audits report that SEM has identity/API/data-channel/database/signature foundations, but the production dispatch path is incomplete:
- no production path creates the `execution_delivery` row required for Runner polling;
- Computer selection and admission are not complete as a production path;
- `binding_epoch` generation is missing from the production dispatch flow;
- accepted Execution creation does not yet guarantee a pollable Delivery;
- SEM and AI-PM state reconciliation is incomplete;
- no production Windows/Linux Runner client completes poll, receipt and observation;
- deadline, permanent-offline and safe slot-reclamation behavior remains unresolved.

Therefore, AI-PM-to-SEM SDK integration must not be described as a working end-to-end dispatch path.

### 5.2 Runner supervision exists; the common workspace contract is incomplete

Both platform repositories contain meaningful process-supervision foundations. Neither audit establishes a complete per-Run Git Worktree implementation integrated with SEM.

- Windows Runner: PR #12 is reported to have fixed the earlier W-WORKSPACE-01/02 findings. Do not reopen those as current defects without new evidence. Remaining findings include reparse-point/junction identity protection and the missing Git Workspace/Worktree path.
- Linux Runner: cgroup v2, process identity, exit evidence, quarantine and recovery foundations exist. A production daemon/service path, SEM integration, Git Worktree and resource-limit acceptance remain incomplete. Four kernel-dependent tests are reported ignored; service-level systemd acceptance was not performed.
- Old or unmerged SEM-related Runner branches are not approved integration baselines merely because code exists on a branch.

Required common contract: one Run maps to one isolated Workspace/Git Worktree, with a pinned base commit, workspace identity/evidence, safe cleanup, and recovery semantics. Platform-specific implementations must satisfy the same contract.

### 5.3 AI-PM business lifecycle is substantially present, with specific closure work

The audit reports mature Task/Dependency/Run/Delivery/Review/Acceptance foundations. Do not redesign these domains as part of 0.5 execution integration.

Open cross-cutting work includes:
- `run_cleanup` has implementation but no production Worker consumer;
- AUTH-01: three REST paths trust client-supplied `body.created_by` and require server-derived identity;
- PR #48 per-tool MCP permission refinement remains unmerged and needs independent review/authorization;
- the old in-repository Runner must be retired/reconciled rather than maintained as a competing executor (PR #26 is not to be merged blindly; follow its approved retirement/replay path);
- Artifact delegation lacks a durable issuance/revocation ledger and revocation enforcement is not connected end to end.

### 5.4 MCP: retain AI-PM `/mcp`; close the authorization boundary

The independent `Idevance/mcp` repository is design-only/paused for 0.5. Continue using the existing AI-PM `/mcp` integration.

The protected human-decision channel gate for KB confirm/veto was reported as implemented in the merged AI-PM PR #55 through DEV-TASK-038-SECURITY-05 / `ensure_human_decision_channel`; the current ProjC cognition record also records this merged evidence. Do not describe that gate as wholly absent. The separate AI-PM PR #48 remains open and adds explicit tool-permission / REST channel hardening; it requires exact-head review and a separate Owner merge decision.

Remaining controls:
- retain default-deny and verify per-tool authorization with positive and negative tests;
- keep human-only approval tools structurally inaccessible to AI/service principals, preserving the merged channel gate;
- verify legacy Git-writing tools such as `pm_submit_document` are removed, disabled or constrained to an explicitly authorized human channel;
- keep MCP submission acceptance distinct from human Review/Acceptance.

Do not start an independent Gateway build as a prerequisite for 0.5.

### 5.5 TEAM-COLLAB frontend migration

The frontend audit reports that the principal Task/Run/Delivery/Review surfaces use real REST APIs, but WS-B Team migration is incomplete. Project creation currently omits the backend-required `team_id`, making that path a P1 functional blocker. Product/Project authorization assumptions also need alignment with the Team-wide model.

SSE wiring, richer assignee selection and terminology cleanup are secondary unless they block the minimum human workflow.

### 5.6 Artifact Service remains controlled integration

Artifact Service has substantial object/version/job foundations, but the cross-service delegation lifecycle is incomplete:
- AI-PM issuance ledger and revocation endpoint are absent;
- Artifact Service revocation checker is not connected to the live path;
- the AI-PM Artifact contract is pinned to a commit not reachable from the dependency's mainline, creating moving-reference/build risk;
- LMMS object upload is reported to become formal immediately, without the desired upload-intent/finalize/hash-attestation/orphan-cleanup lifecycle.

Do not open unrestricted production artifact writes until delegation/revocation and object-lifecycle controls are closed or an explicit human decision accepts a narrowly scoped 0.5 limitation. Basic Task execution and review may use Git commit, Delivery manifest and test evidence without making Artifact Service a prerequisite.

## 6. Priority and dependency order

Priority is defined against the 0.5 acceptance target, not general product importance.

| Priority | Workstream | Owning repository/repositories | Dependency / exit condition |
|---|---|---|---|
| P0 | Freeze cross-service dispatch, identity, slot, state and workspace contracts | AI-PM, SEM, Windows Runner, Linux Runner; governance in dev-ai-om | Explicitly agreed wire/state/credential/workspace contract before incompatible parallel implementation |
| P0 | Complete SEM production dispatch: Computer eligibility/selection, slot admission, Delivery creation, binding epoch, pollability, receipts/observations, state reconciliation and deadline/offline recovery | SEM, with AI-PM contract coordination | A valid Execution becomes exactly one pollable Delivery; slot is safely released or quarantined on every terminal/recovery path |
| P0 | Implement Windows and Linux Runner clients against the same SEM protocol | Windows Runner, Linux Runner, SEM | Both platforms can authenticate, poll, claim, report observations and recover without duplicate execution |
| P0 | Implement per-Run Git Worktree / Workspace and safe lifecycle | Windows Runner, Linux Runner; AI-PM cleanup integration | Each Run has an isolated, evidenced workspace; reparse/junction safety on Windows; cleanup is recoverable |
| P0 | Prove four-computer / four-distinct-Task execution and human closeout | All execution-chain repositories + AI-PM frontend | End-to-end evidence satisfies Section 7 |
| P1 | AUTH-01 server-derived actor identity | AI-PM | Client cannot impersonate `created_by`; negative tests cover all affected routes |
| P1 | Complete MCP per-tool authorization hardening and independently verify the merged human-only channel gate | AI-PM | Review PR #48 exact head; verify default-deny and negative permission tests; preserve the already-merged PR #55 channel gate |
| P1 | Wire `run_cleanup` to a production consumer | AI-PM | Terminal Run cleanup is scheduled, retried safely and auditable |
| P1 | TEAM-COLLAB WS-B Project/Product frontend migration | ai-pm-frontend, coordinated with AI-PM | Project creation supplies `team_id`; Team-wide access behavior matches backend |
| P1 gate for artifact writes | Delegation issuance/revocation and LMMS object lifecycle | AI-PM, artifact-service, LMMS | No unrestricted production artifact writes until controls are verified or explicitly downgraded by human decision |
| P2 | SSE, richer assignee selector, non-blocking UI polish | ai-pm-frontend | Only after the core execution and acceptance flow works |
| Deferred | Independent MCP Gateway, enterprise scheduler, dynamic preemption, automatic conflict resolution, broad artifact/log console | Respective repositories | Not required for 0.5 |

Do not start all eight repositories in parallel. The critical path is contract freeze → SEM dispatch → Runner clients/workspaces → four-machine acceptance. AI-PM security/cleanup and frontend Team migration can proceed in bounded, non-conflicting workstreams after their exact write scopes and owners are authorized.

## 7. Minimum 0.5 acceptance evidence

0.5 is not accepted until a recorded end-to-end exercise demonstrates:

1. Four registered computers, each with one execution slot.
2. Four distinct dependency-ready Tasks dispatched and running concurrently.
3. No computer executes more than one active Run at a time.
4. No Task has more than one active execution instance.
5. Every Run receives a distinct Git Worktree/Workspace with a recorded base commit and workspace identity.
6. Runner evidence records process start, exit/outcome and the relevant observation/receipt chain.
7. Runner kill, machine offline, timeout and restart/reconnect cases do not cause blind duplicate execution or unsafe slot release.
8. A fifth ready Task while all four slots are occupied receives a deterministic, observable no-capacity/waiting outcome; it does not start on an occupied computer.
9. Accepted MCP submission is persisted as AI-PM Delivery, and is not confused with process exit.
10. Review, protected approval where applicable, and final human Acceptance remain distinct and auditable.
11. Cleanup completes safely or remains explicitly quarantined/recoverable with evidence.
12. Task → Business Run → SEM Execution → Runner Process/Workspace → Delivery → Review → Acceptance can be traced by stable identifiers.

Evidence must identify exact repository commits, test commands/results, CI run URLs where available, environment details and any untested/ignored cases. A merged PR, isolated unit test or green CI job alone does not satisfy the end-to-end acceptance criteria.

## 8. Known unresolved decisions / unknowns

These must be resolved before the affected implementation is dispatched:

- Exact SEM-to-Runner credential bootstrap, rotation and revocation contract.
- Final dispatch and state-reconciliation contract between AI-PM and SEM.
- Safe handling of a permanently offline Runner and the point at which a slot can be released versus quarantined.
- Exact workspace identity, base-commit, cleanup and recovery evidence contract shared by Windows and Linux.
- Whether Artifact Service production writes are excluded from the initial 0.5 acceptance path or require a narrowly scoped, explicitly approved TTL-only delegation downgrade.
- Exact human-only MCP transport/channel guarantees for protected approval tools.

Where a decision is not recorded in an approved canonical source, mark it Proposed/Unknown and obtain explicit human decision. Do not infer approval from this baseline.

## 9. Coordination rules

- Keep Requirement as the source of required product behavior; this baseline only maps cross-repository implementation dependencies.
- Keep Task status in the existing authoritative Task records. Do not create duplicate status registers here.
- Before dispatching an executable Task, create or update its existing Task contract with objective, scope/non-goals, inputs, constraints, deliverables, acceptance criteria, dependencies, risks, authorization source, allowed actions and evidence requirements.
- Every dispatch must identify one owning repository, exact base SHA, write boundaries, allowed operations and integration owner.
- A read-only audit, design task, or documentation commit does not authorize source implementation.
- Do not merge an unreviewed branch/PR or infer that a branch-only protocol is frozen.
- Preserve the distinction between source audit evidence, CI evidence and runtime acceptance evidence.
- Recheck default-branch HEADs before implementation dispatch; if a repository has moved, refresh the affected audit before relying on its findings.

## 10. Source context loaded for this coordination record

The following repository governance context was read from `Idevance/dev-ai-om` main before drafting:
- `AGENTS.md` blob `457020dcc278459d4f0aa8f635cf25ac988d8756`
- `docs/cognition/README.md` blob `86fbde684e81641267b04c39d88351cc7f979482`
- `docs/cognition/loading-policy.md` blob `c8b611cc7172a457eefe1bdd601782c8f4a14878`
- `docs/cognition/kb.md` blob `5bd683d327a32f3e96b433104fa39814c9b192a9`
- `docs/cognition/product-cognition.md` blob `18554685f0016eb2912de1ff1240ff780ac49d75`
- `docs/cognition/project-cognition.md` blob `53c3827f0958b65736ba2346d155461693bc99b4`
- `docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md` blob `fdd0420cabf6f10a20f6aba85f536547e057346f`
- `docs/governance/feature-development-workflow.md` blob `28063f4cc0bdedfb8f107d5222781d5311945cdb`
- `docs/capabilities/ai-pm-capability-baseline.md` blob `e08c759db321dd3a9de99a8933de3283255a6962`

The eight repository findings are based on the independent reports supplied in this coordination conversation. This record does not claim that those reports were independently reproduced.



## 12. Portfolio and source-boundary reconciliation (2026-12-14)

The initial cross-repository findings have now been checked against the existing dev-ai-om Task portfolio, current PR metadata and the current Execution Boundary record. This section refines the sequencing above; it does not grant implementation authority.

### Existing Task and Plan reuse

- DEV-PLAN-007 remains the active design-first operating plan; DEV-PLAN-008 already defines the existing design-batch task graph; DEV-PLAN-009 remains the active manual cross-session operating protocol.
- DEV-PLAN-010, [Idevance 0.5 Execution Integration Roadmap](../plans/DEV-PLAN-010-idevance-0-5-execution-integration-roadmap.md), maps this baseline to existing Tasks and gates.
- Reuse DEV-TASK-002/003/004/006 for their authorized read-only discovery refreshes, and DEV-TASK-036 for the canonical cross-repository contract design after its prerequisites and activation gate are satisfied. Do not create a duplicate contract-design Task.
- DEV-TASK-013/014 and DEV-TASK-056…063 are a separate workspace lifecycle / destructive-cleanup safety portfolio. They overlap with Worktree lifecycle evidence but do not become the general per-Run Worktree provisioning Task. The 0.5 execution design must consume their applicable accepted decisions without duplicating or activating their cleanup enforcement work.
- No implementation Task is registered by this baseline. Under DEV-PLAN-007, implementation Task contracts are deferred until the execution contract is accepted and exact write scopes are known.

### Current AI-PM PR state checked on 2026-12-14

| PR | State | Head SHA | Reconciliation |
|---|---|---|---|
| [#55 TEAM-COLLAB](https://github.com/Idevance/ai-pm/pull/55) | Merged | `9be9817075ac57f0dc27deaf0efbf8928d2175fb` (merge `44bd2be64838032f409708d817d80c7959c0ded3`) | Merged implementation evidence; Owner Task acceptance remains separate. |
| [#48 MCP permission hardening](https://github.com/Idevance/ai-pm/pull/48) | Open | `1d757f244a9ea27bd300b26d97d2d11534b43172` | Adds explicit tool-permission / trusted-human hardening; exact-head independent review and Owner merge decision remain. |
| [#27 AUTH-01](https://github.com/Idevance/ai-pm/pull/27) | Open | `f5cade5733909f9b378a1d55204a738506952319` | Existing server-derived actor identity fix; do not create a duplicate Task; revalidate its base and independent review. |
| [#26 Runner retirement](https://github.com/Idevance/ai-pm/pull/26) | Open | `86c0d3b7e70eced314ebe71afd84711f5b5badcb` | Existing retirement proposal; re-evaluate against current main and the approved independent Runner boundary; do not merge blindly. |

PR states are not Task statuses or authorization. All PR heads and bases must be refreshed before review or merge action.

### Authority clarification: SEM facts versus AI-PM business terminalization

The current Execution Boundary record clarifies that SEM owns infrastructure execution facts, not AI-PM Delivery success. The accepted-submission → AI-PM Delivery/Run terminalization boundary must be investigated and implemented at the MCP accepted-submission / AI-PM persistence boundary. Do not require SEM to emit AI-PM business completion events or make SEM the Delivery success authority.

### Evidence limitation

The current PR metadata and existing Task/ProjC records were checked for this reconciliation. This is not a fresh source-level review of PR #26/#27/#48, and it does not reproduce their CI or runtime evidence. The eight repository audit findings remain report-derived until the relevant discovery/design Task performs the required exact-source verification.

## 13. Status

**Draft — ready for human review.**

No source code, migrations, dependencies, branches, pull requests, Task states, runtime environments or deployments were changed as part of this baseline. Its existence or commit does not approve the proposed architecture details or authorize the implementation sequence.
