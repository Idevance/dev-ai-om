# DEV-TASK-027 Repository Import / Discovery Domain Integrity and Lifecycle Audit

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Source baseline: [Idevance/ai-pm 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: integration.repo_import and related source/attempt/draft tables; Discovery session/message/finding/question/answer/proposal/evidence; lifecycle, worker, proposal and approval paths.
- Status: **Bounded static audit complete. Schema integrity is comparatively strong; cancellation terminal-state protection has an uncovered in-flight race candidate.**
- Change scope: dev-ai-om documentation only; no source, migration, database, test, PR or runtime changes.

## 1. Executive findings

1. **Repository Import and Discovery have strong composite relational structure.** The pinned constraint inventory shows 14 Integration PKs / 27 FKs / 19 UNIQUE / 19 CHECK and 8 Discovery PKs / 18 FKs / 9 UNIQUE / 13 CHECK. RepoImport source attempts and Discovery evidence are explicitly bound through tenant/project/import/repository/attempt composite FKs.
2. **Repository Import is a proposal producer, not a direct Delivery writer.** propose_import writes analysis_run, change_proposal and approval_request; it stores CreateMilestones/CreateRequirements/CreateTasks/WriteDocuments commands as proposals. Delivery tables remain empty until the separate human approval / command-application path executes them. The API integration test asserts zero delivery writes before approval.
3. **Multi-repository partial failure is handled correctly in the current source.** run_import_job continues after a repository clone/collection failure, records that Attempt as failed, preserves successful repository results and only fails the whole import if all repositories fail. This supersedes the older code-facts statement that the first failed repository aborted the import.
4. **Discovery Finding confirmation follows the accepted F3 rule.** A direct human statement of kind user_confirmed is inserted as CONFIRMED; an Agent-relayed user_confirmed statement remains PENDING; all other kinds start PENDING. The external contract cannot supply verification_status. Dedicated tests exist for human-direct, Agent-relayed and caller-supplied-state rejection.
5. **Discovery orchestration serializes concurrent rounds.** apply_orchestrator_round locks the session row, checks the expected last message by monotonic seq and commits findings/questions/answers/status/message updates in one transaction. The AI target-state allowlist prevents the orchestrator from deciding formal completion itself.
6. **Import cancellation is only partially protected across both Import and Job state.** set_stage and fail_import avoid overwriting terminal cancelled state, but the final draft_ready update, propose_import's proposed update and advance_import_after_decision's rejected/applied updates are unconditional. In addition, cancel_import marks the matching integration.job cancelled, while an already-running Worker later calls job_queue::complete or job_queue::fail; both queue updates are unconditional by job ID and can overwrite cancelled with completed, queued or failed. The existing cancelled_import_is_not_resurrected_by_the_worker test cancels before run_import_job starts and does not cover either in-flight race.
7. **Some Integration references are tenant-bound but not project-bound.** repo_import.analysis_run_id is FK-bound by tenant only; job.event_id is FK-bound by tenant only while job.project_id is separately project-bound; repo_analysis_report project/repository/tenant FKs are separate. Same-tenant cross-project references are therefore not all excluded by DB composite keys, although normal service writers carry the matching project context.

## 2. Schema integrity matrix

### 2.1 Integration

| Table | Key / constraints | Scope assessment |
|---|---|---|
| repo_import | PK(id); tenant+project FK; tenant+analysis_run FK; tenant+project+discovery_session composite FK; status/progress CHECKs; unique tenant/id and tenant/project/id | Project and Discovery Session scope are strong; AnalysisRun binding is tenant-only, not same-project |
| repo_import_source | PK(tenant_id,import_id,repository_id); composite FK to RepoImport; composite FK to ProjectRepository; unique reference key | Same-project repository snapshot is structurally enforced |
| repo_import_source_attempt | PK(tenant_id,import_id,repository_id,attempt_no); composite FK to RepoImportSource; status/time CHECKs | Attempt belongs to its Source and Import; retry history is append-per-attempt |
| repo_import_draft_version | PK(tenant_id,import_id,revision); FK to RepoImport ON DELETE CASCADE; generation status CHECK | Immutable revision history is keyed; JSONB draft is structured proposal payload, not canonical Markdown knowledge |
| inbound_event | PK; tenant+project FK; tenant/idempotency unique; actor FK | Tenant/project and ingress idempotency are enforced |
| job | PK; tenant+event FK; tenant+project FK; unique event/job_type | Event and Project are each tenant-bound but not composite-bound to each other; direct SQL could pair same-tenant event and another same-tenant project |
| outbox_event | PK; tenant+project FK; status CHECK; tenant/idempotency unique | Delivery state is project-scoped; event payload remains JSON |
| repo_analysis_report | PK; unique intake_id; separate project_id/repository_id/tenant_id FKs; status/run-mode CHECK | The DB does not prove repository belongs to the report's project/tenant via one composite FK |
| repository_version_confirmation | PK; separate repository_id and tenant_id FKs | No project-composite FK in the checked inventory |
| project_repository / project_ssh_key | PKs; tenant+project composite FKs; repo URL/project uniqueness; SSH key and creator FKs; role/status/key-type CHECKs | Good project boundary for repository/key rows |

### 2.2 Discovery

| Table | Key / constraints | Scope assessment |
|---|---|---|
| discovery_session | PK(id); unique tenant/id and tenant/project/id; tenant+project FK; created_by FK; source/kind/status CHECKs | Session is tenant/project scoped |
| discovery_message | PK(id); unique tenant/id and tenant/session/seq; tenant+session FK; speaker/source CHECKs | Ordered messages are session-bound |
| discovery_finding | PK(id); unique tenant/id and tenant/project/id; tenant+project+session FK; kind/confidence/verification CHECKs | Finding is bound to the session's Project |
| discovery_finding_repository | PK(tenant,finding,repository); composite FK to Finding and ProjectRepository | Same-project repository association is DB-enforced |
| discovery_finding_evidence | PK(id); composite FK to Finding; composite FK to RepoImportSource; five-column composite FK to RepoImportSourceAttempt; evidence-type/linkage CHECKs; created_by FK | Strong evidence provenance: code/test/commit evidence is tied to the exact repository attempt |
| discovery_question | PK(id); tenant/id unique; composite FK to session and optional finding; status CHECK | Question is session/finding scoped |
| discovery_answer | PK(id); tenant/id unique; tenant/question FK; answered_by FK | Answer is bound to a question and actor |
| discovery_proposal | PK(id); tenant/id unique; composite FK to session; tenant/document/base-revision/document-proposal FKs; action/status CHECKs | Proposal is bound to the session and knowledge document/revision chain |

## 3. Repository Import lifecycle and writer boundaries

### 3.1 Start and source snapshot

start_import:
- Resolves the Project Tenant, validates the selected verified repositories belong to that Project and rejects an empty selection.
- Locks the Project row and checks active import/initialization state.
- In one transaction creates the inbound event, job, RepoImport row, ProjectInitializationOperation active row, RepoImportSource rows, first SourceAttempt rows and audit event.
- Partial unique indexes enforce one active RepoImport per Project and one active ProjectInitializationOperation per Project.
- The selected repository set is snapshotted at Import start; later ProjectRepository changes do not silently expand the running Import.

### 3.2 Worker and attempt history

run_import_job:
- Returns early if Import is already cancelled or not in an in-progress status.
- Processes each snapshotted repository independently.
- On clone or facts-collection failure, records the individual SourceAttempt failure and continues to the next repository.
- If at least one repository succeeds, analysis proceeds with the successful materials and failed repositories remain represented in source/attempt evidence.
- If every repository fails, the Import is failed and the ProjectInitializationOperation active slot is released.
- Successful SourceAttempt records are updated with commit SHA, facts, counts, size and truncation; Source head_commit_sha is write-once via COALESCE and current_attempt_no points to the current attempt.
- Drafts are versioned in repo_import_draft_version; repo_import.draft_revision is the current pointer.

### 3.3 Proposal / human approval / Delivery boundary

propose_import:
- Requires Import status draft_ready and an exact draft_revision match.
- Converts selected milestones, requirements, tasks and optional knowledge documents into ProjectCommand proposals.
- Writes ai.analysis_run, ai.change_proposal and governance.approval_request only.
- Does not insert delivery.milestone, delivery.requirement, delivery.task or knowledge document rows.
- Sets Import status proposed after all proposals and approvals are persisted in the same transaction.

advance_import_after_decision:
- Reads all change_proposal statuses for the analysis run.
- Any vetoed proposal marks Import rejected.
- All executed proposals mark Import applied and returns Project to planning, with audit.
- Failed proposal execution leaves Import proposed with partial failure detail.
- The actual Delivery writes occur through the approved change-proposal command execution path, not propose_import.

The tests import_creates_four_proposals_without_delivery_writes, approvals_execute_import_and_project_becomes_planning and imports_e2e::cold_start_import_runs_end_to_end cover this boundary. This report records test presence, not a fresh test execution.

## 4. Discovery semantics and authority

- create_session binds a session to tenant/project and creator; multiple sessions may coexist.
- append_message allocates monotonic session seq under the same session-row lock used by orchestration.
- apply_orchestrator_round locks the session and checks expected_last_message_id against the latest seq before applying a round. A stale round is rejected.
- AI-generated findings are inserted PENDING; AI can move the session only to allowlisted non-final target states. Formal completion and human decisions are separate operations.
- add_finding_in_tx derives verification_status internally:
  - HumanDirect + user_confirmed → CONFIRMED.
  - AgentRelay + user_confirmed → PENDING.
  - All other kinds → PENDING.
- The public contract does not accept verification_status from the caller.
- Finding verification decisions use a separate human-only service, operation idempotency, before/after audit and serialized row-lock logic. Tests cover non-human rejection, replay, same-decision no-op, concurrent decisions and cross-session rejection.
- discovery_proposal is an intermediate proposal record. It validates the base DocumentRevision and creates/links an ai.document_proposal; it does not directly overwrite the Document body.
- Discovery WriteBack runs only through explicit review-required / approved hooks. A session's existence or AI-generated findings do not themselves publish knowledge.

## 5. Residual RepoImport cancellation race candidate

### Existing protection

- cancel_import accepts in-progress, draft_ready and proposed imports, sets status cancelled and marks running attempts cancelled.
- set_stage updates only when current status is not cancelled/failed/rejected/applied/proposed.
- fail_import uses the same terminal-state exclusion.
- run_import_job checks cancelled before beginning.
- Test cancelled_import_is_not_resurrected_by_the_worker cancels the Import before calling run_import_job; it proves the early-return path, not cancellation after the Worker has claimed the Job or entered model/repository work.
- cancel_import also updates the associated integration.job to cancelled in the same transaction (by inbound-event idempotency key). This is useful queue cleanup, but it does not stop an already-running Worker.

### Uncovered write paths

1. After long clone/analysis, run_import_job opens a transaction, selects draft_revision FOR UPDATE, inserts the next draft version, then executes:
   UPDATE integration.repo_import SET status='draft_ready', ... WHERE id=$1
   This update does not require the current status to remain in-progress.
2. propose_import reads draft_ready before building proposal rows, then later updates Import status to proposed with WHERE id=$1 only. It does not recheck that cancellation did not occur after the initial read.
3. advance_import_after_decision sets rejected/applied based on proposal statuses with WHERE id=$1 only. cancel_import permits proposed status, so a late approval callback can potentially overwrite cancelled.
4. The Worker completion path calls job_queue::complete after run_import_job returns Ok; the failure path calls job_queue::fail. Both functions update integration.job with WHERE id=$1 only, without requiring status='running' or matching lease_owner. If cancel_import has already set the Job to cancelled while the Worker is in flight, completion can overwrite it to completed and failure can overwrite it to queued/failed. This is a separate queue-state race from the RepoImport status race.

### Race scenario

- Worker reads Import as analyzing and begins long repository/model work.
- Human cancels; cancel_import commits status cancelled and releases the active initialization slot.
- Worker finishes analysis and executes the unconditional draft_ready update, changing cancelled back to draft_ready.
- Similar read-then-write windows exist between propose_import's initial state check and final proposed update, and between cancel and advance_import_after_decision.

**Assessment:** The earlier stage-write regression was partially fixed, but terminal cancellation is not protected across every lifecycle writer or across the linked Job lifecycle. Two independently persisted state machines can therefore disagree after a cancellation race. This is a source-level race candidate requiring an adversarial synchronization test; no runtime reproduction is claimed.

Recommended correction candidates, subject to separate authorization:
- Lock the RepoImport row and recheck its current state inside the same transaction before draft version insertion and status update.
- Make every transition conditional on an allowed source-state set (e.g. WHERE status='draft_ready' or WHERE status='proposed') and verify rows_affected.
- Ensure cancellation and finalization use one shared row-lock/state-transition primitive.
- Make Job completion/failure conditional on the expected running state and lease owner (or another explicit execution-generation token), and treat a previously cancelled Job as terminal; test cancel-after-claim followed by both successful and failed Worker exits.
- Add deterministic barrier/fault-injection tests for cancellation during clone, during model draft, during proposal creation, and during approval callback; assert cancelled remains terminal and no post-cancel proposal/Delivery side effects occur.

## 6. Other scope-integrity gaps

- repo_import.analysis_run_id FK is tenant+id only, not tenant+project+id. Same-tenant cross-project AnalysisRun linkage is not excluded by DB constraints.
- integration.job links event by tenant+event_id and Project by tenant+project_id independently. It does not prove the event and job belong to the same Project.
- repo_analysis_report has separate project, repository and tenant FKs; a composite same-project repository binding is not enforced by the inspected constraints.
- These relationships are currently constructed from the same project context in service paths. They are defense-in-depth/schema gaps, not evidence of existing corrupt rows.

## 7. Evidence links

Pinned to AI-PM 1e85c77d75cf145838f1068f3c1850fe07261f3d:

- [Squashed baseline schema](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [Pinned constraint inventory](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/four-domain-2026-11-15/raw/inv_constraints.tsv)
- [RepoImport lifecycle and worker](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_import/lifecycle.rs)
- [RepoImport proposal producer](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_import/proposal.rs)
- [RepoImport post-approval advancement](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_import/advance.rs)
- [Job queue claim / complete / fail](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-infrastructure/src/job_queue.rs)
- [RepoImport Worker completion / failure path](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/ai-pm-worker/src/main.rs)
- [Discovery finding and evidence service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/discovery/finding.rs)
- [Discovery proposal service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/discovery/proposal.rs)
- [Discovery orchestration round transaction](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/discovery/orchestrator_round.rs)
- [Discovery orchestrator](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-ai/src/discovery_orchestrator.rs)
- [AI Plan decomposition admission](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-ai/src/plan_decomposition.rs)
- [RepoImport integration tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/tests/imports.rs)
- [RepoImport end-to-end API test](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/tests/imports_e2e.rs)
- [Discovery integration tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/discovery.rs)

No runtime test was executed as part of this audit. The cancellation race requires independent reproduction and an authorized fix task.
