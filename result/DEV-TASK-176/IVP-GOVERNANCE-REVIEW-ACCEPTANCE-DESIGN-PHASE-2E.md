# DEV-TASK-176 — Governance, Review, Acceptance, Requirement, Traceability and Design extraction (Phase 2E)

- Date: 2026-12-27
- Status: PARTIAL — ROUTE INVENTORY AND SELECTED GOVERNANCE HANDLER CONTRACTS
- Provider source HEAD: 05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Source tree: d921bcd3d26a71cc758bd1e843af254c222acc13

## Source evidence

| Module | Blob |
|---|---|
| pm_reviews.rs | 835a5f815360d0dd2c2c70e8d8715e38f6162887 |
| pm_acceptance.rs | 04054bb63874f4c05c69df2085b45e7fd30d6fc2 |
| pm_artifacts.rs | d4e82716813712fee3d5aa83400ca46dab5dd4ec |
| pm_requirements.rs | a2218efcf27cb19bd174d0bd8c1ac6cb5ba3c04b |
| pm_traceability.rs | 832a49a09b54c2100ede7fff1ef3c87f8b37c954 |
| pm_defect_triage.rs | 160a12399f236dfe8496cacdacf208c6a11a6fc9 |
| pm_milestone_acceptance.rs | bee51d6a32435fa52822263ece4a4f29a9147d82 |
| pm_designs.rs | eaee1c0fefc6d81a5d69c03de76576278c1df811 |
| pm_plans.rs | 7d1483f35af281b2ad9ba10a4d254d1e9ad61efe |

## Route inventory

### Review and acceptance

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/review-approvals | list_handler |
| POST | /v1/pm/review-approvals/{approval_id}/decision | decision_handler |
| GET | /v1/pm/acceptance-overview | overview_handler |
| GET | /v1/pm/tasks/{task_id}/review-findings | review_findings_handler |
| GET | /v1/pm/tasks/{task_id}/criterion-verdicts | criterion_verdicts_handler |
| GET | /v1/pm/tasks/{task_id}/review-approvals | review_approvals_handler |
| GET | /v1/pm/artifacts | artifacts |

### Requirement lifecycle, source inputs and criteria

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/projects/{project_id}/requirements | list_requirements, create_requirement |
| GET | /v1/pm/requirements/{requirement_id} | get_requirement |
| POST | /v1/pm/requirements/{requirement_id}/revisions | create_draft |
| PATCH | /v1/pm/requirements/{requirement_id}/revisions/{revision_id} | update_draft |
| POST | /v1/pm/requirements/{requirement_id}/revisions/{revision_id}/submit | submit_revision |
| POST | /v1/pm/requirements/{requirement_id}/revisions/{revision_id}/confirm | confirm_revision |
| POST | /v1/pm/requirements/{requirement_id}/revisions/{revision_id}/reject | reject_revision |
| POST | /v1/pm/requirements/{requirement_id}/withdraw | withdraw_requirement |
| POST | /v1/pm/requirements/{requirement_id}/restore | restore_requirement |
| POST | /v1/pm/requirements/{requirement_id}/archive | archive_requirement |
| POST | /v1/pm/projects/{project_id}/source-inputs | register_source_input |
| GET, POST | /v1/pm/requirements/{requirement_id}/source-inputs | list_requirement_sources, link_source_input |
| DELETE | /v1/pm/requirements/{requirement_id}/source-inputs/{input_id} | unlink_source_input |
| GET, POST | /v1/pm/requirements/{requirement_id}/findings | list_requirement_findings, link_finding |
| DELETE | /v1/pm/requirements/{requirement_id}/findings/{finding_id} | unlink_finding |
| POST | /v1/pm/requirements/{requirement_id}/basis/materialize | materialize_basis |
| GET, POST | /v1/pm/requirements/{requirement_id}/acceptance-criteria | list_criteria, add_criterion |
| PATCH, DELETE | /v1/pm/requirements/{requirement_id}/acceptance-criteria/{criterion_id} | update_criterion, remove_criterion |
| POST | /v1/pm/requirements/{requirement_id}/acceptance-criteria/{criterion_id}/verdict | record_criterion_verdict |

### Traceability

| Method | Path | Handler |
|---|---|---|
| POST | /v1/pm/work-packages/{work_package_id}/criteria/{criterion_id}/upstream-refs | save_upstream_ref |
| POST | /v1/pm/work-packages/{work_package_id}/criteria/{criterion_id}/decomposition-refs | save_decomposition_ref |
| POST | /v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs | save_delivery_ref |
| POST | /v1/pm/tasks/{task_id}/criteria/{criterion_id}/supportive | mark_supportive |
| GET | /v1/pm/projects/{project_id}/traceability/delivery-status | delivery_status |
| GET | /v1/pm/projects/{project_id}/traceability/tr1 | tr1 |
| GET | /v1/pm/projects/{project_id}/traceability/tr2 | tr2 |
| POST | /v1/pm/projects/{project_id}/traceability/impact | impact |
| GET | /v1/pm/projects/{project_id}/traceability/deliverers | deliverers |
| GET | /v1/pm/tasks/{task_id}/delivery-ref-mismatches | ref_mismatches |

### Defect triage and milestone acceptance

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/issues/{issue_id}/defect-refs | list_defect_refs, register_defect_ref |
| GET, POST | /v1/pm/issues/{issue_id}/triage | list_triage, record_triage |
| GET | /v1/pm/defect-refs/{ref_id}/materials | triage_materials |
| GET, POST | /v1/pm/milestones/{milestone_id}/acceptance-revisions | list_baselines, propose_baseline |
| POST | /v1/pm/milestones/{milestone_id}/acceptance-revisions/{acceptance_revision_id}/approve | approve_baseline |
| POST | /v1/pm/milestones/{milestone_id}/reopen | reopen_milestone |
| GET | /v1/pm/milestones/{milestone_id}/acceptances | list_acceptances |

### Designs and ADRs

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/projects/{project_id}/designs | list_designs, create_design |
| GET | /v1/pm/designs/{design_id} | get_design |
| POST | /v1/pm/designs/{design_id}/revisions | create_revision |
| PATCH | /v1/pm/designs/{design_id}/revisions/{revision_id} | update_revision_draft |
| POST | /v1/pm/designs/{design_id}/revisions/{revision_id}/submit | submit_revision |
| GET, POST | /v1/pm/designs/{design_id}/revisions/{revision_id}/requirements | list_revision_requirements, link_requirement |
| DELETE | /v1/pm/designs/{design_id}/revisions/{revision_id}/requirements/{requirement_id} | unlink_requirement |
| GET, POST | /v1/pm/designs/{design_id}/revisions/{revision_id}/findings | list_findings, add_finding |
| POST | /v1/pm/designs/{design_id}/revisions/{revision_id}/findings/{finding_id}/close | close_finding |
| POST | /v1/pm/designs/{design_id}/revisions/{revision_id}/approvals | request_design_approval |
| POST | /v1/pm/design-approvals/{approval_id}/decide | decide_approval |
| GET, POST | /v1/pm/projects/{project_id}/adrs | list_adrs, create_adr |
| GET | /v1/pm/adrs/{adr_id} | get_adr |
| POST | /v1/pm/adrs/{adr_id}/revisions | create_adr_revision |
| POST | /v1/pm/adrs/{adr_id}/revisions/{revision_id}/submit | submit_adr_revision |
| POST | /v1/pm/adrs/{adr_id}/revisions/{revision_id}/designs | link_adr_design |
| POST | /v1/pm/adrs/{adr_id}/revisions/{revision_id}/requirements | link_adr_requirement |
| POST | /v1/pm/adrs/{adr_id}/approvals | request_adr_approval |
| POST | /v1/pm/adrs/{adr_id}/supersede | supersede_adr |
| POST | /v1/pm/adrs/{adr_id}/deprecate | deprecate_adr |
| POST | /v1/pm/adrs/{adr_id}/implementation-blocking | set_implementation_blocking |
| GET | /v1/pm/projects/{project_id}/implementation-readiness | implementation_readiness |
| GET, POST | /v1/pm/projects/{project_id}/implementation-baselines | list_baselines, freeze_baseline |
| GET | /v1/pm/implementation-baselines/{baseline_id} | get_baseline |
| GET | /v1/pm/implementation-baselines/{baseline_id}/tasks | baseline_tasks |
| GET | /v1/pm/projects/{project_id}/design-approvals | list_approvals |
| GET | /v1/pm/projects/{project_id}/design-workspace | design_workspace |
| GET | /v1/pm/projects/{project_id}/design-analysis | design_analysis |
| POST | /v1/pm/implementation-baselines/{baseline_id}/supersede | supersede_baseline |

### Task plans

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/projects/{project_id}/task-plans | list_plans, create_plan |
| GET | /v1/pm/task-plans/{plan_id} | get_plan |
| POST | /v1/pm/task-plans/{plan_id}/revisions | create_revision |
| PATCH | /v1/pm/task-plans/{plan_id}/revisions/{revision_id} | update_revision_draft |
| POST | /v1/pm/task-plans/{plan_id}/revisions/{revision_id}/submit | submit_revision |
| POST | /v1/pm/task-plans/{plan_id}/approvals | request_plan_approval |
| POST | /v1/pm/task-plans/{plan_id}/materialize | materialize |
| GET | /v1/pm/task-plans/{plan_id}/handoff | handoff |
| GET | /v1/pm/task-plans/{plan_id}/progress | progress |
| POST | /v1/pm/task-plans/{plan_id}/supersede | supersede_plan |
| POST | /v1/pm/projects/{project_id}/task-plans/decompose | decompose |
| GET | /v1/pm/task-plans/{plan_id}/decompositions | list_decompositions |

## Selected handler semantics

### Review approval

- GET list requires project_id query; missing/invalid value is 400; Project visibility is checked before reading.
- POST body: project_id, decision (approved/rejected), optional reason. Caller identity is derived from AuthedPrincipal.
- Decision requires Project visibility and require_human_decision_context.
- Application operation is one transaction: lock pending approval row, re-read/validate anchor, re-run completion gate, update approval, transition Task, settle task_waiting, append audit and event. Any failure rolls the whole transaction back.
- Error mapping: approval_not_found 404; already_decided, anchor_drift, completion_gate_refused, review_not_succeeded 409; other errors 500.

### Requirement lifecycle

- Operations are guarded by server-resolved tenant/Project visibility. Missing and cross-tenant Requirement resolve to 404 before Project visibility.
- Create Requirement uses CreateRequirementRequest and returns 201 {requirement}.
- Create draft uses DraftRevisionRequest and returns 201 {revision}; update draft uses same DTO and returns {revision}.
- Submit, confirm and reject are separate lifecycle commands. Confirm and reject require human decision context; API-key context is rejected. Confirm returns Requirement plus criteria_drift since latest submitted timestamp.
- Old direct draft-to-approved route is retired; required path is draft → submit → confirm.
- Withdraw, restore and archive are distinct lifecycle actions; detailed DTO/error behavior remains pending.
- Source input, finding and acceptance-criteria links are separate commands.

### Milestone acceptance baseline

- Milestone resolves to Project; Project visibility is checked; absent milestone is 404.
- Propose baseline accepts ProposeAcceptanceBaselineRequest and returns 201 with acceptance_revision_id.
- Approve body contains expected_content_hash. Application verifies the hash and switches current_acceptance_revision_id in the same transaction; handler returns 200.
- Reopen body requires reason and expected_revision; returns resulting_revision.
- Formal SignAcceptance is not implemented in this module increment; listing acceptances is read-only. Baseline approval is not formal milestone acceptance.

### Defect triage

- Issue and DefectRef resolve to Project; Project visibility enforced; missing Issue/DefectRef is 404.
- Register defect ref and record triage each return 201 with new id.
- Triage materials are read-only assembled materials. Adjudication is made by planning session; AI only prepares materials.
- Close evidence is written through existing issue resolution route in issue_risk.rs, not a new approval route here.

### Acceptance read projections

- Acceptance overview requires project_id and Project visibility.
- Review findings, criterion verdicts and task review approvals resolve Task → Project; each returns task_id, project_id, items and total.
- Criterion verdict projection uses the latest successful review run.

## IVP reconciliation implications

- Governance is not one generic approval API. Review approval, Requirement confirmation, Design/ADR approval, milestone acceptance-baseline approval and formal acceptance are distinct commands.
- Human-decision guards are explicit in Review decision and Requirement confirm/reject. Milestone baseline approval has an expected-content-hash optimistic check; its exact shared human gate and role predicate require application-service extraction.
- Requirement revision direct approval is retired.
- Requirement source inputs, findings, criteria, verdicts and basis materialization are distinct traceability operations.
- Defect triage material preparation is not human adjudication.
- This is implementation inventory only. No central IVP change is proposed.

## Remaining work

- Exact DTO fields, status/error mapping, auth and state predicates for Design, ADR, Plan, Traceability and Artifact handlers.
- Application-service locking, optimistic concurrency, transactions, event/outbox and audit semantics.
- Complete Requirement lifecycle/link/unlink/materialize and criteria-verdict error behavior.
- Search repository for any formal milestone acceptance route elsewhere; this module alone cannot establish repository-wide absence.
- Reconcile every route against central IVP §§2/7/8 and historical deltas.
- Continue remaining modules and consumer-side generated contract/API mapping.
- No runtime probes, DB tests or CI were run.

## Verification and boundaries

- Nine source files fetched at pinned source HEAD; exact blob SHAs recorded above.
- No Backend source, schema, migration, database, central protocol, PR, deployment or release modified.
- No tests, runtime probes or CI run.
