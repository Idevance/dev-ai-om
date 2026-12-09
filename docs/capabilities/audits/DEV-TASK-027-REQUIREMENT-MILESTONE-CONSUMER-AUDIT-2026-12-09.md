# DEV-TASK-027 Requirement Owner and Milestone Consumer Audit

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Status: **Source trace completed for Requirement responsibility and Milestone consumers; broader API/SDK contract compatibility remains open**
- Source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: read-only source/migration/API/MCP/UI consumer audit. No implementation, schema, runtime or PR changes.

## 1. Executive result

1. **Requirement has no first-class Accountable Owner in the inspected baseline.** The full 62-migration scan recorded in DEV-TASK-027 found no Requirement Owner column, typed Requirement responsibility table or generic responsibility-assignment table. The current Requirement request, response and read DTOs likewise expose no Owner field or assignment contract.
2. Existing actor fields are not substitutes for ownership:
   - `delivery.requirement.created_by/updated_by`: creation and last-update attribution.
   - `delivery.requirement_revision.created_by/approved_by`: revision author and legacy approval attribution.
   - `delivery.requirement_confirmation.human_principal_id`: actor of one immutable confirm/reject action.
   - `delivery.requirement_acceptance_criterion.verdict_by`: actor of one criterion verdict.
   - `core.approver_grant`: project governance authorization, not per-Requirement accountability.
   - `delivery.task.assignee_id`: Task execution assignment, not Requirement ownership.
   - `requirement_finding.created_by` / `requirement_source_input.created_by`: association creator, not asset owner.
3. **Milestone is a project-scoped planning/acceptance object, not an outcome-oriented WorkPackage.** Its baseline row is `id, project_id, name, planned_at, status, revision, tenant_id`; Task has nullable `milestone_id`. No WorkPackage identity, owner, outcome criteria or revisioned acceptance-evidence relation is represented by this Milestone row.
4. Milestone consumers are now traced across list/read projections, Task creation, ProjectCommand, command execution, AI orchestration, REST list adaptation, MCP Task context and frontend DTOs. Its protected acceptance action is milestone-level `SignAcceptance`, not Task-level acceptance.
5. The broader REST/MCP/SDK contract comparison remains open. This report closes the bounded ownership and Milestone consumer trace; it does not claim every API response schema, frontend component or test fixture has been exhaustively compared.

## 2. Requirement ownership evidence

### 2.1 Persistence model

At the pinned baseline, `migrations/0001_baseline.sql` defines:

| Table | Relevant actor / relationship fields | Actual semantics |
|---|---|---|
| `delivery.requirement` | `created_by`, `updated_by`, `project_id`, `tenant_id` | Creation/update attribution and project/tenant scope |
| `delivery.requirement_revision` | `created_by`, `approved_by`, `requirement_id`, `project_id`, `tenant_id` | Revision author and legacy approval actor |
| `delivery.requirement_confirmation` | `human_principal_id`, `identity_id`, `action`, `confirmed_at` | Immutable actor/action record for confirm or reject |
| `delivery.requirement_acceptance_criterion` | `created_by`, `verdict_by`, `verdict_at` | Criterion author and individual verdict actor |
| `delivery.requirement_finding` | `created_by` | Creator of a Requirement–Finding association |
| `delivery.requirement_source_input` | `created_by` | Creator of a Requirement–SourceInput association |

The task's full migration audit covers all 62 migrations (0001–0062), including ownership/responsibility/assignment/principal/approval/confirmation/acceptance structures. It found no Requirement-specific owner field, typed responsibility assignment table or generic responsibility table. This finding is bounded to the pinned source baseline.

### 2.2 Application and API contracts

Source evidence:

- `crates/pm-application/src/requirement.rs`:
  - `CreateRequirementRequest`: `code`, `title`, optional `description`, `requirement_type`, `priority`, `markdown`, `basis_finding_ids`.
  - `RequirementEntry`: identity, project, code/title, type/priority/lifecycle, timestamps, row revision, current revision and latest revision summary.
  - `RevisionView`: revision/content/hash, author, legacy approved-by attribution, submission time and basis finding IDs.
  - `ConfirmationView`: revision, action/reason, human principal, identity, source, content hash and confirmation time.
  - None includes an Accountable Owner or responsibility assignment.
- `apps/pm-api/src/pm_requirements.rs`: REST routes adapt create/list/detail/draft/submit/confirm/reject and lifecycle operations to the application service. The confirmation adapter calls `ensure_trusted_context`; domain confirmation authorization is handled by the Requirement service and project governance checks. This is confirmation authority, not an ownership contract.
- `crates/pm-infrastructure/src/repo_lists.rs`: project requirement listing selects identity/project/code/title/lifecycle/current revision/row revision/created time; it does not select an owner.
- `crates/pm-application/src/requirement_read.rs`: review queue, baseline and impact projections expose Requirement/revision and linked impact objects, not a responsibility owner.
- `ProjectCommand::ApproveRequirementRevision` remains a legacy command variant, but the executor routes it to `refuse_requirement_confirmation`; the Requirement module documents that MCP does not expose confirmation tools and that human confirmation is REST/UI-only.

### 2.3 Authority distinctions

| Concept | Existing representation | Why it is not Requirement Owner |
|---|---|---|
| Creator | `requirement.created_by` / revision `created_by` | Historical authorship; may no longer be accountable |
| Last editor | `requirement.updated_by` | Last mutation attribution only |
| Confirmer | `requirement_confirmation.human_principal_id` | One decision event; can differ by revision |
| Approver / Project Lead | `core.approver_grant` and project roles | Governance permission at project scope, not per-Requirement responsibility |
| Task assignee | `delivery.task.assignee_id` | Executes a Task; many Tasks can realize a Requirement |
| Association creator | `requirement_finding.created_by`, `requirement_source_input.created_by` | Records who created a traceability edge |

**Audit conclusion:** a distinct typed Requirement responsibility assignment is justified by the Owner-approved Domain Model V1.0 baseline. Do not overload any of the fields or roles above. The schema/API shape, history semantics and transition policy still belong to DEV-TASK-031/032 design closure and are not authorized for implementation here.

## 3. Milestone persistence and lifecycle

### 3.1 Schema and relation

At the pinned baseline, `delivery.milestone` contains:

- `id uuid`, `project_id uuid`, `tenant_id uuid`
- `name text`, `planned_at timestamptz nullable`
- `status text NOT NULL DEFAULT 'planned'`
- `revision bigint NOT NULL DEFAULT 1`

The Task table has nullable `milestone_id`; its association is one Task-to-zero/one Milestone. Milestone does not contain a Requirement reference, WorkPackage reference, Accountable Owner, outcome criteria or revisioned acceptance-evidence collection. The inspected baseline DDL does not define a Milestone-specific status CHECK vocabulary; the acceptance transition is enforced in the application command path.

### 3.2 Read and write consumers

| Surface | Source | Fields / behavior | Classification |
|---|---|---|---|
| REST collection read | `apps/pm-api/src/pm_lists.rs` → `PmListRepo::list_milestones` → `PgPmListRepo` | Tenant + project-member scoped; returns paged `MilestoneRow` with `id/project_id/name/planned_at/status/revision` | REST read adapter |
| Application row DTO | `crates/pm-application/src/rows.rs::MilestoneRow` | Serialized list/read model; not an aggregate or write command | Read DTO |
| Frontend API | `ai-frontend/src/api/pm.ts::listMilestones`; `ai-frontend/src/api/workspace-view.ts::Milestone` | GET `/v1/pm/milestones`; same six public fields | Frontend API/read DTO |
| Task list/detail | `TaskRow`, task API types, `pm_write::CreateTaskRequest` | Exposes nullable `milestone_id`; REST Task creation may set it | Task-to-Milestone association |
| Batch import | `MilestoneDraft`, `ProjectCommand::CreateMilestones`, `project_import::proposal` | Draft fields `key/name/planned_at`; command creates Milestones under project execution context | Import proposal / command DTO |
| Batch Task materialization | `TaskDraft::milestone_key` in `CreateTasks` executor | Resolves milestone by project + name; unresolved reference becomes a finding and Task remains unlinked | Consumer / association writer |
| AI command | `ProjectCommand::AdjustMilestonePlan` | `project_id/milestone_id/new_planned_at/expected_revision`; adjusts planned date with optimistic revision guard | State-changing command |
| Formal acceptance | `ProjectCommand::SignAcceptance` | `project_id/milestone_id/expected_revision`; red-line command, human-only | Protected acceptance command |
| AI proposal target validation | `crates/pm-ai/src/orchestrator.rs` | Checks Milestone exists within the current project before execution | Scope validation |
| MCP Task context | `pm_get_task_context` → `pm-application/src/read.rs::TaskContextRow` | Returns Task fields, latest linked Requirement revision content and Milestone row as JSON; project-scoped, missing/foreign Task is NotFound | Read-only execution context |
| Task execution contract | `pm-ai/src/context.rs` | Resolves `milestone_ref` as `delivery.milestone` for execution context | Context reference resolution |

### 3.3 Acceptance path

`SignAcceptance` is marked irreversible/red-line in `pm-domain::ProjectCommand`. The command executor locks the Milestone row, checks `expected_revision`, sets `status='accepted'`, increments `revision` and writes audit. The command policy rejects non-human actors before execution. This is a formal Milestone acceptance boundary; it is not evidence that a Task has been individually accepted, nor that a WorkPackage outcome has been achieved.

The legacy `ApproveRequirementRevision` command is a different path and is explicitly refused by the current command executor; Requirement confirmation uses its dedicated human/trusted REST/UI service path.

## 4. MCP and execution-context projection

The registered MCP tool `pm_get_task_context` is read-only. Its underlying `TaskContextRow` is:

- `task_id`, `title`, `status`, `revision`
- `requirement: Option<JSON>` — latest linked Requirement revision content selected through `delivery.task_requirement`
- `milestone: Option<JSON>` — full Milestone row converted to JSON

Two implications matter for the target model:

1. The context projection does not expose a Requirement Accountable Owner because none exists in the source model.
2. The SQL selects the latest linked Requirement revision by `created_at/version`, whereas `task_requirement` stores a concrete `revision_id` relation and can represent multiple pinned revisions. The Task context is therefore a compact latest-linked-revision summary, not a lossless serialization of every Requirement association.

No MCP Requirement-confirmation or Milestone-acceptance mutation tool is registered in the inspected fixed tool surface. Do not add one as part of this audit.

## 5. Design consequences and follow-up

1. Add a typed Requirement responsibility assignment in the future target model, with one current Accountable Owner and separate Contributor/Reviewer roles/history as already approved in DEV-DECISION-003 §17. It must remain distinct from creator, confirmer, Project Lead, Approver and Task assignee.
2. Preserve Milestone as a distinct project phase/acceptance boundary. Do not rename it to WorkPackage or overload it with outcome decomposition.
3. WorkPackage should own outcome criteria/evidence and its own progress semantics; Milestone links to WorkPackage via the separately approved `contributes_to` relation and retains protected human SignAcceptance.
4. Any Task-context expansion for WorkPackage/Requirement responsibility must be read-only and must not silently create new MCP mutation authority.
5. Full public API/SDK request-response compatibility, all event payloads and contract tests remain a separate open acceptance item. Requirement events are registered but disabled/unhandled in the current runtime catalog; see the existing [Outbox Contract and Delivery Readiness Audit](IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md).

## 6. Evidence index

All links below are pinned to the exact source baseline:

- [Baseline migration — Requirement/Milestone/Task tables](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [Requirement application model and DTOs](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/requirement.rs)
- [Requirement REST adapter](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_requirements.rs)
- [Requirement read projections](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/requirement_read.rs)
- [Milestone list repository adapter](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-infrastructure/src/repo_lists.rs)
- [Milestone application row DTO](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/rows.rs)
- [ProjectCommand wire representation](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-domain/src/command.rs)
- [Command executor](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/executor.rs)
- [Task context read model](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/read.rs)
- [MCP tool server](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-mcp/src/server.rs)
- [Frontend Milestone DTO](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/ai-frontend/src/api/workspace-view.ts)

No implementation changes, migrations, tests, database writes, PR updates, merges or releases were performed by this audit.
