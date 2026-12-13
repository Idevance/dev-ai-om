# DEV-PLAN-009 — Project Control Session and Multi-Session Execution Operating Model V1

- Status: **Active manual operating protocol**
- Goal: [DEV-GOAL-001 — 持续开发与完善 AI-PM](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Created: 2026-12-09
- Authority: Owner confirmation in the 2026-12-09 project-control workflow discussion
- Scope: Idevance project work coordinated through dev-ai-om
- Operating mode: Human-led, AI-coordinated, multi-session execution
- This plan defines manual practice. It does not claim that AI-PM runtime orchestration, cross-session memory, automatic dispatch, automatic result ingestion or autonomous acceptance is implemented.
- This plan does not activate existing Proposed Tasks or grant implementation, merge, release, deployment, production or shared-database authority.

## 1. Purpose and operating principle

Project work is managed through one coherent coordination loop while execution may occur in multiple replaceable sessions and tools.

**The coordinating conversation maintains project continuity; executor sessions perform bounded Task work; all submissions return to the coordinating workflow for reconciliation and acceptance.**

A session is an execution environment, not a project object, Task, source of authority or source of truth. A session may end, be replaced or be unavailable without changing the Task contract or accepted project knowledge.

The workflow is: discuss and understand → specify and plan → prepare Task and handoff → Owner chooses execution environment → executor performs bounded work → result is submitted → coordinator verifies and reconciles → project state is updated → next work is planned.

## 2. Roles and responsibilities

### 2.1 Human Owner
- Initiates Goals and discusses requirements with the coordinator.
- Makes product, architecture, priority and scope decisions.
- Explicitly authorizes work and protected actions.
- Chooses the execution client, session, Agent or tool.
- Returns execution reports and evidence to the coordinating workflow.
- Makes required formal approvals and final acceptance decisions.

### 2.2 Project Control Session

Project Control Session is the coordination role played by the conversation currently responsible for maintaining the coherent project view. It is not a special runtime or permanent ChatGPT session identity.

It is responsible for:
- loading relevant project context and current source baselines;
- facilitating requirements and design discussions;
- distinguishing facts, proposals, decisions and unknowns;
- preparing Requirements, Decisions, Plans, WorkPackages and Task contracts;
- deciding whether work warrants a Task or should remain discussion/context;
- preparing execution handoff prompts and recording dispatch boundaries;
- receiving and assessing executor submissions;
- reconciling status, evidence, dependencies, risks and documentation;
- proposing the next work batch and surfacing decisions for the Owner.

It must not infer that a Task has started merely because a prompt was generated or displayed. It must not treat an executor PASS claim as acceptance.

If coordination moves to another conversation, the new coordinator must reconstruct context from canonical project records and supplied evidence rather than assume access to the prior transcript.

### 2.3 Executor Session / Agent

An Executor Session is any user-selected client or execution environment, including a new ChatGPT conversation, Codex or another approved Agent tool.

It must:
- execute only the assigned Task scope and authorized actions;
- load exact referenced context and repository instructions;
- verify target repository, branch and starting commit before writes;
- stop and report when a required decision or scope expansion is encountered;
- return actual changes, exact evidence, failures, limitations and unresolved questions;
- never approve its own authority expansion or final acceptance.

Multiple sessions may execute independent Tasks in parallel only after write boundaries, dependencies and integration ownership are explicit. Splitting one Task across executors requires explicit sub-scope boundaries and a single integration owner.

## 3. Project object model

| Object | Meaning |
|---|---|
| Goal | Human-initiated outcome and authority boundary |
| Requirement | Verifiable condition, capability or constraint needed to achieve a Goal |
| Decision | Explicitly confirmed choice with rationale and authority |
| WorkPackage | Coherent delivery outcome that may require multiple Tasks |
| Task | Independently dispatchable, trackable and acceptable work contract |
| Session / Instance | Replaceable environment that executes an assigned Task |
| Assignment / Handoff | Binds a Task to an executor context and bounded scope |
| Execution Submission | Executor report of work performed and claimed result |
| Evidence | Durable artifact supporting implementation, validation or review claims |
| Acceptance | Authorized decision that determines whether Task criteria are satisfied |

A Conversation is an interaction carrier and provenance source. It is not itself a Task or WorkPackage. Do not create a Task for every discussion point; create one when there is a concrete deliverable with independent execution, ownership, verification or lifecycle value.

## 4. End-to-end operating lifecycle

### Phase A — Discuss and understand

The coordinator:
1. captures the problem, intended outcome, constraints and explicit non-goals;
2. loads applicable KB, ProjC and PC indexes and relevant context under the cognition loading policy;
3. reads related Goals, Requirements, Decisions, Plans, WorkPackages, Tasks, risks, reviews and current execution evidence;
4. distinguishes verified facts, user statements, assumptions, inferences, proposals and unknowns;
5. identifies conflicts with existing decisions or implementation reality;
6. asks the Owner only for decisions that cannot safely be inferred.

Not every discussion needs a document or Task. Preserve exploratory thinking as discussion/context until it produces a stable requirement, decision, design deliverable or independently trackable work.

### Phase B — Specify and plan

Produce or update the appropriate records:
- Requirement when a verifiable need or constraint must be tracked;
- Decision when the Owner confirms a material choice;
- Design / Plan when a coherent solution or execution sequence is needed;
- WorkPackage when the outcome spans multiple related Tasks or has its own delivery/acceptance boundary;
- Task when work is independently dispatchable, owned, verifiable or has its own lifecycle.

Before registering a new object, reconcile existing records to avoid duplicate Tasks and competing sources of truth. Design approval, Task registration and dependency satisfaction do not automatically authorize implementation.

### Phase C — Prepare a dispatchable Task

A Task is **Ready** only when its contract is sufficiently complete for an executor to proceed without guessing about critical intent or authority.

The Task contract must include, as applicable:
- stable Task ID and title;
- Goal, Requirement, Decision, WorkPackage and dependency references;
- objective, scope and explicit non-goals;
- target repository/system and exact starting baseline;
- relevant instructions, cognition context and source references actually consulted;
- deliverables and testable acceptance criteria;
- allowed and prohibited actions;
- authorization source, scope and stop/escalation conditions;
- risk, impact, reversibility and recovery expectations;
- evidence and delivery-report requirements;
- integration owner and required independent review.

The coordinator prepares a self-contained **Task Execution Handoff** prompt that can be copied into the selected client or a new session. It must not depend on hidden chat history. The handoff communicates the existing Task contract; it does not create or enlarge authorization.

### Phase D — Human dispatch choice

The Owner chooses whether and where to execute: current client/session, a new ChatGPT session, Codex or another Agent/Harness, and serial or approved parallel execution.

Generating a handoff prompt does not mean the Task has started. The coordinator records **Ready** until execution is confirmed or evidence proves work is underway. Once execution is confirmed, the Task may transition to **In Progress** with date, actor, environment and known branch/base recorded.

The coordinator must not automatically dispatch, launch another session or infer that the user copied or ran a prompt.

### Phase E — Execute and report

The executor returns a structured submission containing at minimum:
- Task ID and title;
- target repository/system and execution environment/tool description;
- branch, base commit and final commit/HEAD where relevant;
- worktree state and changed-file summary;
- actions actually performed, including commit/push/PR actions;
- acceptance-criteria results and evidence for each;
- commands/tests/checks actually run, exit codes and outcomes;
- links to PRs, commits, reports, artifacts and logs;
- deviations, failures, skipped checks, blockers and limitations;
- unresolved questions and proposed follow-up work;
- claimed result: PASS, BLOCKED, FAILED or SCOPE_VIOLATION.

A result pasted into a conversation is a submission, not automatically durable evidence. Link or preserve durable artifacts and exact source identifiers where available.

For this `dev-ai-om` project, durable Task artifacts are archived under repository-root `result/<TASK-ID>/`. Each populated directory has a `README.md` index with artifact purpose, date, provenance, exact source SHAs/run identifiers, verification status and links. Keep long reports out of Task definition files; link them from the Task record. Executor writes to this directory require explicit path-specific authorization in the handoff; otherwise the coordinator/designated documentation maintainer performs the archive. Do not commit secrets, sensitive personal data, caches or temporary build output. This repository convention does not impose a directory layout on implementation repositories.

### Phase F — Result intake and assessment

When the Owner returns an executor result, the coordinator:
1. identifies the Task; if ambiguous, asks one concise clarification rather than guessing;
2. checks the result against the original Task contract and authorization;
3. verifies repository, branch, commit and PR state against current source where possible;
4. maps every acceptance criterion to evidence;
5. distinguishes implementation, test, CI, runtime and independent-review evidence;
6. checks scope compliance and unauthorized side effects;
7. identifies incomplete work, regressions, contradictions, newly discovered risks and changed assumptions;
8. determines whether the submission is ready for review, blocked, failed, requires remediation or is eligible for acceptance.

The coordinator must not mark a Task Completed solely because an executor says PASS, a branch exists, a PR is open, CI is green or a commit has been pushed.

If the result is incomplete, the coordinator may request a bounded continuation from the same executor, prepare a revised handoff for a new session against a refreshed baseline, propose a separate remediation/review Task where independently warranted, or return to requirements/design discussion when the original specification is wrong or incomplete.

A changed scope or new protected action requires the applicable Owner decision and authorization before execution.

### Phase G — Reconcile and replan

After result intake, update the authoritative Task record first, then the Task Register and Status Board. Update affected WorkPackage, Requirement, Decision, Plan, risk and evidence records as appropriate.

Re-evaluate Goal progress, WorkPackage outcomes, Task dependencies and parallelism, current source/PR/CI/runtime baselines, newly discovered product/architecture/security/process gaps, whether additional Tasks are justified, whether another executor/session is needed, and which decisions require Owner confirmation.

The next batch is proposed from the full dependency/conflict graph, not merely from whichever executor finished most recently.

## 5. Task lifecycle and session lifecycle

Task Status and Authorization remain separate fields, governed by the [Task Status Model](../tasks/README.md).

| Situation | Task status guidance |
|---|---|
| Discussion/design not yet specified as an executable contract | Proposed, if a Task record is warranted |
| Contract complete and handoff prompt prepared; execution not confirmed | Ready |
| Owner confirms execution started or evidence proves work is underway | In Progress |
| Executor cannot safely proceed | Blocked, with reason and resume condition |
| Executor submits work for required review/acceptance | In Review |
| Acceptance criteria met and required acceptance recorded | Completed |
| Owner stops the work | Cancelled |
| A successor replaces the Task | Superseded, with successor link |

Authorization values remain Not Authorized, Authorized, Suspended and Revoked. Status does not grant permission. Ready / Not Authorized is valid when the contract is prepared but execution has not been authorized. A Task may be dispatched only when its required authorization is explicit and active.

Session lifecycle is independent:
- A session can be created, paused, resumed, replaced or closed without changing Task Status by itself.
- A Task may span multiple sequential sessions.
- A session may execute multiple Tasks only where each Task scope and authorization are separately respected.
- A session ending does not mean a Task is Completed, Cancelled or Superseded.
- A new session must use the Task handoff and canonical project records, not rely on implicit transcript access.

## 6. Parallel execution and integration rules

Parallelism is allowed only when each Task has an independent objective and acceptance boundary; dependencies are satisfied or overlap is documented; repository/file/schema/API/event write scopes do not conflict; each conflict domain has one write owner; integration ownership and merge ordering are defined; source baselines are pinned; and independent validation is planned where risk warrants it.

If two executors need to modify the same authoritative document, source module, migration sequence or contract, serialize the work or assign one integration owner. Do not use multiple sessions to create competing edits.

## 7. Required Task Execution Handoff structure

Every dispatched Task must include a **Verification Baseline** as a mandatory, version-pinned part of the handoff. The baseline is prepared by the coordinator from authoritative project context and current repository/system evidence; it is not delegated to the executor to invent after dispatch.

The baseline packet must include:
- source baseline (repository/system, branch/ref, exact base SHA, PR/issue and worktree/environment state);
- behavior baseline (current behavior, authoritative requirements/decisions/contracts and invariants to preserve);
- test baseline (relevant existing tests, exact commands, known results/CI status, required services/fixtures and environment assumptions);
- task-type-appropriate coverage matrix for normal, error, boundary, state/concurrency, permission/security, integration/contract, build/release and documentation/operation paths as applicable;
- explicit exit criteria and evidence required for each applicable check;
- known failures, residual risks, unverified assumptions, unknowns and provenance/date.

Every coverage category must be marked Applicable or N/A with a reason. Task types must be tailored rather than forced through irrelevant checks. If the executor finds a stale, missing, contradictory or materially different baseline, it stops and reports instead of guessing or weakening the baseline. The coordinator reconciles changes; Owner approval is required when scope, behavior, risk, authorization or acceptance authority changes. Independent review uses the same pinned baseline and acceptance matrix. Newly discovered criteria are proposed as an explicit amendment or follow-up Task, not silently added mid-cycle. This rule is intended to prevent repeated dispatch/review/fix loops caused by incomplete initial acceptance criteria; it does not prohibit raising a reproducible critical safety or correctness defect.


Every dispatch prompt should contain these sections or explicitly mark a section not applicable:
1. **Task identity** — ID, title, type, Goal/Requirement/WorkPackage links.
2. **Purpose and expected outcome** — why this work exists and what must be delivered.
3. **Verification Baseline** — pinned source, behavior/contract and test baselines; task-type-specific coverage matrix; exit criteria, evidence and known limitations.
4. **Context packet** — repository instructions, KB/ProjC/PC references, decisions, design docs, relevant source files and exact revisions/SHAs actually consulted.
5. **Starting state** — repository URL, branch/base/HEAD, PR/issue state, worktree expectations.
6. **Scope and non-goals** — files/systems/actions in and out.
7. **Authorization** — explicit source, allowed actions, prohibited actions and stop conditions.
8. **Execution plan** — ordered steps, including preflight and post-change scope checks.
9. **Acceptance criteria** — observable checks and required evidence per criterion.
10. **Delivery report format** — required structured execution report.
11. **Return instructions** — where/how to submit the report and which decisions must be escalated.

Use the [Project Control Session Handoff and Result Intake Templates](../standards/project-control-session-templates.md) to prepare a copyable, self-contained dispatch prompt and normalize returned execution evidence. The [Harness Task Dispatch Contract](../standards/harness-task-dispatch-contract.md) remains a separate detailed executor-facing standard and is still Proposed unless explicitly activated by the Owner. This plan and its templates govern the manual operating protocol without activating that standard.

## 8. Result intake record

For each returned execution submission, record:

| Field | Required content |
|---|---|
| Task | Exact Task ID and title |
| Executor | Tool/session description, if known |
| Submission date | Date received |
| Source baseline | Repository, branch, base SHA and final SHA |
| Claimed result | PASS / BLOCKED / FAILED / SCOPE_VIOLATION |
| Acceptance mapping | Criterion → result → evidence |
| Scope review | In-scope changes, out-of-scope changes, authorization deviations |
| Review outcome | Accepted for review / remediation required / blocked / rejected |
| Task transition | Previous and new Status / Authorization, reason and actor |
| Follow-up | Existing Task continuation, new Task proposal or Owner decision |

A small delivery may be recorded in the Task execution log. A substantial delivery should use a separate review/evidence document. Avoid copying large logs into Task files; link durable artifacts instead.

## 9. Continuous improvement and product feedback

This manual operating model is also a real-world validation environment for Idevance. After meaningful execution cycles, identify whether friction came from unclear Requirements/Decisions, incorrect Task decomposition or WorkPackage boundaries, incomplete context loading or stale baselines, weak handoff contracts or authorization boundaries, executor/session context loss, insufficient result/evidence reporting, missing review/acceptance semantics, status/index reconciliation overhead or missing AI-PM capabilities.

Record product gaps as evidence-backed proposals. Do not silently turn an observed workflow inconvenience into an approved product Requirement or implementation Task. Automate this workflow in AI-PM only after repeated manual use establishes stable semantics and acceptance rules.

## 10. Relationship to existing standards and plans

- [AI-PM Operating Model](../operating-model.md) defines broader human/AI/Agent responsibilities.
- [DEV-PLAN-007](DEV-PLAN-007-design-first-portfolio-batch-execution-v1.md) governs design-first portfolio planning and bounded execution batches.
- [DEV-PLAN-008](DEV-PLAN-008-design-batch-001-task-graph.md) defines the current design-batch dependency graph and write boundaries.
- [Harness Task Dispatch Contract](../standards/harness-task-dispatch-contract.md) defines the detailed executor-facing Task contract.
- [Task Status Model](../tasks/README.md) defines canonical Task Status and Authorization.
- [Cognition Loading Policy](../../cognition/loading-policy.md) defines mandatory KB, ProjC and PC context loading.
- [DEV-TASK-010/011](../tasks/DEV-TASK-010-conversation-to-work-discovery.md) cover separate product discovery/design for conversation-to-work capabilities; this manual plan does not duplicate or activate those Tasks.

## 11. Success criteria for the manual protocol

- Discussions produce durable Requirements/Decisions/designs only when warranted.
- Every dispatched Task has a self-contained, scope-bounded handoff.
- The Owner can choose a suitable execution session/tool without losing Task identity or authority boundaries.
- Executor submissions can be reconciled against exact evidence.
- Task/WorkPackage/project state remains coherent across sessions.
- Incomplete or failed work is represented honestly and can be resumed safely.
- Follow-up work is selected from project-wide dependencies and risks.
- Repeated workflow gaps become evidence-backed AI-PM product proposals.
- No runtime automation is claimed before it exists and is verified.
