# DEV-TASK-176 — Backend Route Registration Matrix (Phase 2J)

- Date: 2026-12-28
- Status: **ROUTE REGISTRATION CENSUS COMPLETE FOR 54 MERGED MODULES; FULL CONTRACT MATRIX STILL PARTIAL**
- Provider: `Idevance/ai-pm`
- Provider ref: `master`
- Provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Provider tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Main router source: `apps/pm-api/src/routes.rs`, blob `203e93d58580f45d9a195cfa796fc9deab1bcf98`
- Extraction: all 54 modules merged by the main Axum router were fetched at the pinned HEAD; each route registration was parsed from its module source.
- Scope: source route registration only. No implementation changes.

## 1. Scope and interpretation

This phase advances the prior module census into a route-registration inventory: HTTP method(s), literal route template and handler symbol(s). A path with multiple methods is represented once with all methods and corresponding handler order.

This is **not yet a complete HTTP contract matrix**. Query/body DTO fields, serialized response schemas, success/error status matrices, per-handler authorization predicates, pagination, idempotency, state guards and transaction/domain effects still need route-specific extraction. Do not infer those from HTTP verbs or route names.

The main router mounts 54 modules. Nested `/mcp` is a separate protocol surface and is not counted as a REST route. The direct routes registered in `routes.rs` are listed separately below.

## 2. Main-router direct routes

Source: `apps/pm-api/src/routes.rs`, blob `203e93d58580f45d9a195cfa796fc9deab1bcf98`.

| Method | Path | Handler |
|---|---|---|
| GET | `/health` | `health_handler` |
| GET | `/.well-known/jwks.json` | `artifact_jwks_handler` |
| GET | `/metrics` | `metrics_handler` |
| GET | `/v1/pm/setup/status` | `setup::status_handler` |
| POST | `/api/v1/events` | `submit_event_handler` |
| POST | `/api/v1/supervision/veto` | `veto_handler` |
| POST | `/api/v1/supervision/approvals/{id}/decision` | `decide_handler` |
| POST | `/api/v1/supervision/freeze` | `freeze_handler` |
| POST | `/api/v1/supervision/unfreeze` | `unfreeze_handler` |
| GET | `/api/v1/projects/{project_id}/notifications` | `notifications_handler` |
| GET | `/v1/pm/events/stream` | `audit_stream::stream_handler` |
| GET | `/v1/pm/documents` | `documents::list_handler` |
| GET | `/v1/pm/documents/search` | `documents::search_handler` |
| GET | `/v1/pm/projects/{project_id}/goal` | `documents::goal_handler` |
| GET | `/v1/pm/documents/{document_id}` | `documents::get_handler` |
| GET, POST | `/v1/pm/documents/proposals` | `documents::list_proposals_handler`, `documents::submit_proposal_handler` |
| POST | `/v1/pm/documents/proposals/{proposal_id}/confirm` | `documents::confirm_redline_handler` |
| POST | `/v1/pm/documents/revisions/{revision_id}/veto` | `documents::veto_revision_handler` |
| POST | `/v1/pm/documents/revisions/{revision_id}/reindex` | `documents::reindex_handler` |
| POST | `/v1/pm/documents/reindex` | `documents::reindex_project_handler` |
| GET, POST | `/v1/pm/documents/{document_id}/references` | `documents::list_references_handler`, `documents::add_reference_handler` |
| GET | `/v1/pm/documents/{document_id}/index-state` | `documents::index_state_handler` |
| POST | `/v1/pm/requirements/revisions/{revision_id}/migrate` | `documents::migrate_requirement_handler` |

`/mcp` is mounted as a nested Streamable HTTP MCP service with separate permission and device-claim middleware. It is intentionally excluded from the REST inventory and must be reconciled against `IVP-AI-PM-MCP-001`.

## 3. Merged module route registrations

The notation below is `METHOD path → handler`. Source blob SHA pins the complete module file at provider HEAD `05cbe10f...`.

### 3.1 Identity, organization, project and task foundations

**pm_lists** — blob `c7f5203ce1a97dc962105434c5680376b0063a9f`
- GET `/v1/pm/principals` → `principals`
- GET, POST `/v1/pm/projects` → `projects`, `create_project_handler`
- GET `/v1/pm/requirements` → `requirements`
- GET, POST `/v1/pm/tasks` → `tasks`, `crate::pm_writes::create_task_handler`
- GET `/v1/pm/milestones` → `milestones`
- GET `/v1/pm/approvals` → `approvals`
- GET `/v1/pm/decisions` → `decisions`
- GET `/v1/pm/audit-logs` → `audit_logs`
- GET `/v1/pm/requirements/{requirement_id}/revisions` → `revisions`
- PATCH `/v1/pm/tasks/{task_id}` → `crate::pm_writes::update_task_handler`
- POST `/v1/pm/projects/{project_id}/tasks/mark-ready` → `crate::pm_writes::mark_tasks_ready_handler`
- POST `/v1/pm/approvals/{approval_id}/decide` → `crate::pm_writes::decide_handler`

**customers** — blob `da1651cea6976648a677500288e1ac7c9cf8d757`
- GET, POST `/v1/pm/customers` → `list_customers`, `create_customer`
- GET, PATCH `/v1/pm/customers/{customer_id}` → `get_customer`, `update_customer`

**principals** — blob `6ece325f661c2f5dcd67bf4346d64dcfb3a4dcd1`
- GET `/v1/pm/me` → `me_handler`
- PATCH `/v1/pm/principals/{principal_id}` → `update_handler`

**team_members** — blob `7612507b72785d6ea59fe803083d9d8f2714a136`
- GET, POST `/v1/pm/teams/{team_id}/members` → `list_handler`, `add_handler`
- GET, DELETE `/v1/pm/teams/{team_id}/members/{principal_id}` → `detail_handler`, `remove_handler`
- PATCH `/v1/pm/teams/{team_id}/members/{principal_id}/role` → `set_role_handler`
- POST `/v1/pm/teams/{team_id}/leave` → `leave_handler`

**products** — blob `8843abdf731c587807d7ed54aa0f20555ef05a33`
- GET, POST `/v1/pm/teams/{team_id}/products` → `list_products_handler`, `create_product_handler`
- GET `/v1/pm/products/{product_id}` → `product_profile_handler`
- GET, POST `/v1/pm/products/{product_id}/members` → `list_members_handler`, `add_member_handler`
- DELETE `/v1/pm/products/{product_id}/members/{principal_id}` → `remove_member_handler`
- POST `/v1/pm/products/{product_id}/members/{principal_id}/appoint-owner` → `appoint_owner_handler`
- POST `/v1/pm/products/{product_id}/members/{principal_id}/demote-owner` → `demote_owner_handler`
- POST `/v1/pm/products/{product_id}/lifecycle` → `lifecycle_handler`
- GET, POST `/v1/pm/products/{product_id}/links` → `list_links_handler`, `create_link_handler`
- POST `/v1/pm/product-links/{link_id}/end` → `end_link_handler`
- GET `/v1/pm/projects/{project_id}/products` → `project_products_handler`
- GET, POST `/v1/pm/products/{product_id}/tasks` → `product_tasks_handler`, `create_product_task_handler`
- POST `/v1/pm/products/{product_id}/tasks/{task_id}/execution-binding` → `bind_execution_handler`
- GET, POST `/v1/pm/products/{product_id}/work-packages` → `list_work_packages_handler`, `create_work_package_handler`

**project_members** — blob `53d6a60759d62e6d0152d96ae52966e1b0ec722c`
- GET, POST `/v1/pm/projects/{project_id}/members` → `list_handler`, `grant_handler`
- DELETE `/v1/pm/projects/{project_id}/members/{principal_id}` → `revoke_handler`
- POST `/v1/pm/projects/{project_id}/owner-transfer` → `transfer_handler`

**project_lifecycle** — blob `5c0fcd9fbf484bb7e52ac9d7333a964f2a3dae4a`
- POST `/v1/pm/projects/{project_id}/close` → `close_handler`
- POST `/v1/pm/projects/{project_id}/reopen` → `reopen_handler`
- DELETE `/v1/pm/projects/{project_id}` → `delete_project_handler`
- POST `/v1/pm/task-runs/{run_id}/cancel` → `cancel_run_handler`

**project_info** — blob `f97d02512bd475d6d5a775f0cf8b7c010fc2cace`
- GET, PATCH `/v1/pm/projects/{project_id}` → `get_handler`, `update_handler`

**command_center** — blob `2f7d46c9539e7628bf72e4d6959ff672ef8050fa`
- GET `/v1/pm/projects/{project_id}/command-center` → `command_center_handler`

### 3.2 Runs, delivery, reviews, visualizations and Team model configuration

**pm_runs** — blob `351468f869b745f0fc45e71699e07357eb16e1f6`
- GET `/v1/pm/task-runs` → `task_runs`
- GET `/v1/pm/task-run-cleanups/needs-human` → `cleanup_needs_human`
- GET `/v1/pm/task-runs/summary` → `task_runs_summary`
- GET `/v1/pm/task-runs/{run_id}` → `task_run_detail`
- GET `/v1/pm/task-runs/{run_id}/events` → `task_run_events`
- POST, DELETE `/v1/pm/task-runs/{run_id}/execution-authorization` → `grant_authorization_handler`, `revoke_authorization_handler`

**pm_delivery** — blob `d6da48f8b9d568f69ee945165c9e04f9a4625b9c`
- GET `/v1/pm/tasks/{task_id}/delivery` → `list_handler`
- GET `/v1/pm/projects/{project_id}/delivery` → `project_handler`

**pm_reviews** — blob `835a5f815360d0dd2c2c70e8d8715e38f6162887`
- GET `/v1/pm/review-approvals` → `list_handler`
- POST `/v1/pm/review-approvals/{approval_id}/decision` → `decision_handler`

**pm_acceptance** — blob `04054bb63874f4c05c69df2085b45e7fd30d6fc2`
- GET `/v1/pm/acceptance-overview` → `overview_handler`
- GET `/v1/pm/tasks/{task_id}/review-findings` → `review_findings_handler`
- GET `/v1/pm/tasks/{task_id}/criterion-verdicts` → `criterion_verdicts_handler`
- GET `/v1/pm/tasks/{task_id}/review-approvals` → `review_approvals_handler`

**pm_artifacts** — blob `d4e82716813712fee3d5aa83400ca46dab5dd4ec`
- GET `/v1/pm/artifacts` → `artifacts`

**viz_handlers** — blob `1011214f2169a5747ab9ec873ea2aa52c4b80d5f`
- GET `/v1/pm/visualizations/projects/{project_id}/slots` → `slots`
- GET, POST `/v1/pm/visualizations/projects/{project_id}/artifacts` → `list_artifacts`, `create_artifact`
- GET `/v1/pm/visualizations/artifacts/{artifact_id}` → `artifact_detail`
- GET `/v1/pm/visualizations/artifacts/{artifact_id}/outputs/{format}` → `artifact_output`
- POST `/v1/pm/visualizations/artifacts/{artifact_id}/approval-requests` → `approval_request`
- POST `/v1/pm/visualizations/approvals/{approval_id}/decision` → `approval_decision`
- POST `/v1/pm/visualizations/artifacts/{artifact_id}/refresh` → `artifact_refresh`
- GET `/v1/pm/visualizations/projects/{project_id}/live/{view_kind}` → `live_graph`

**team_llm** — blob `cdeae2350cfb1da110dbff959c09c93e16abaadc`
- GET, POST `/v1/pm/teams/{team_id}/llm-providers` → `list_handler`, `create_handler`
- PATCH, DELETE `/v1/pm/teams/{team_id}/llm-providers/{provider_id}` → `update_handler`, `delete_handler`
- POST `/v1/pm/teams/{team_id}/llm-providers/{provider_id}/test` → `test_handler`
- POST `/v1/pm/teams/{team_id}/llm-providers/{provider_id}/credential` → `credential_handler`
- POST `/v1/pm/teams/{team_id}/llm-providers/{provider_id}/status` → `status_handler`
- GET, PUT `/v1/pm/projects/{project_id}/ai-model-policies` → `project_policy_handler`, `project_policy_put_handler`

**team_llm_catalog** — blob `09bce9e4bd2502cdbd8ee0dd7b28798184354a23`
- GET, POST `/v1/pm/teams/{team_id}/llm-models` → `list_models_handler`, `create_model_handler`
- PATCH `/v1/pm/teams/{team_id}/llm-models/{model_row_id}` → `update_model_handler`
- GET, PUT `/v1/pm/teams/{team_id}/llm-model-authorizations` → `list_authorizations_handler`, `authorizations_handler`
- GET, PUT `/v1/pm/teams/{team_id}/llm-model-policies` → `team_policies_get_handler`, `team_policies_put_handler`

**team_onboarding** — blob `5ac26d4cf5dc7a5a60ad0d2a49dcd2c4b0d66f2a`
- POST `/v1/pm/teams` → `create_team_handler`
- GET, PATCH `/v1/pm/teams/{team_id}` → `team_profile_handler`, `update_team_handler`
- GET, POST `/v1/pm/teams/{team_id}/invitations` → `list_invitations_handler`, `create_invitation_handler`
- POST `/v1/pm/teams/{team_id}/invitations/{invitation_id}/revoke` → `revoke_invitation_handler`
- GET, POST `/v1/pm/teams/{team_id}/invitation-links` → `list_links_handler`, `create_link_handler`
- POST `/v1/pm/teams/{team_id}/invitation-links/{link_id}/revoke` → `revoke_link_handler`
- GET `/v1/pm/invitations/preview` → `preview_invitation_handler`
- POST `/v1/pm/invitations/accept` → `accept_invitation_handler`
- GET `/v1/pm/invitation-links/preview` → `preview_link_handler`
- POST `/v1/pm/invitation-links/accept` → `accept_link_handler`
- POST `/v1/pm/teams/apply` → `apply_handler`
- GET `/v1/pm/teams/{team_id}/applications` → `list_applications_handler`
- POST `/v1/pm/teams/{team_id}/applications/{application_id}/approve` → `approve_application_handler`
- POST `/v1/pm/teams/{team_id}/applications/{application_id}/reject` → `reject_application_handler`
- POST `/v1/pm/applications/{application_id}/withdraw` → `withdraw_application_handler`
- GET `/v1/pm/applications/mine` → `my_applications_handler`

### 3.3 Repository, import, discovery, dependency and risk surfaces

**pm_repositories** — blob `a1a3643e54c7b166eb59ae5ca23048bfe119a68b`
- GET, POST `/v1/pm/projects/{project_id}/repositories` → `list_handler`, `create_handler`
- PATCH, DELETE `/v1/pm/repositories/{repository_id}` → `update_handler`, `delete_handler`
- POST `/v1/pm/repositories/{repository_id}/verify` → `verify_handler`
- POST `/v1/pm/repositories/{repository_id}/update-version` → `confirm_version_handler`
- POST `/v1/pm/repositories/{repository_id}/archive` → `archive_handler`
- PUT `/v1/pm/repositories/{repository_id}/ssh-key` → `bind_key_handler`
- GET, POST `/v1/pm/projects/{project_id}/ssh-keys` → `list_keys_handler`, `create_key_handler`
- POST `/v1/pm/projects/{project_id}/ssh-keys/import` → `import_key_handler`
- PATCH, DELETE `/v1/pm/ssh-keys/{key_id}` → `rename_key_handler`, `revoke_one_key_handler`

**pm_external_commits** — blob `fcec0281299615760775b8c7e233a9a4ad422dbb`
- POST `/v1/pm/projects/{project_id}/external-commits/discover` → `discover_handler`
- GET `/v1/pm/projects/{project_id}/external-commits` → `list_handler`
- GET `/v1/pm/external-commits/{commit_id}` → `detail_handler`
- POST `/v1/pm/external-commits/{commit_id}/analyze` → `analyze_handler`
- POST `/v1/pm/external-commits/{commit_id}/clarifications/{clarification_id}/answer` → `answer_handler`
- POST `/v1/pm/external-commits/{commit_id}/decision` → `decision_handler`
- POST `/v1/pm/external-commits/{commit_id}/close` → `close_handler`
- GET `/v1/pm/external-commits/{commit_id}/diff` → `diff_handler`

**pm_imports** — blob `b65edf9898ea897659b03914e75cb7770214eaa3`
- GET, POST `/v1/pm/projects/{project_id}/imports` → `list_handler`, `start_handler`
- GET `/v1/pm/projects/{project_id}/imports/{import_id}` → `get_handler`
- POST `/v1/pm/projects/{project_id}/imports/{import_id}/cancel` → `cancel_handler`
- POST `/v1/pm/projects/{project_id}/imports/{import_id}/terminate` → `terminate_handler`
- POST `/v1/pm/projects/{project_id}/imports/{import_id}/apply` → `apply_handler`
- GET `/v1/pm/projects/{project_id}/imports/{import_id}/proposals` → `proposals_handler`

**pm_discovery** — blob `164aca18dff66b88789eeeb644e9537f73e2f0d6`
- GET, POST `/v1/pm/projects/{project_id}/discovery/sessions` → `list_handler`, `start_handler`
- GET `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}` → `get_handler`
- POST `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}/status` → `status_handler`
- POST `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}/findings` → `add_finding_handler`
- POST `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}/findings/{finding_id}/verification` → `verification_handler`
- POST `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}/questions` → `add_question_handler`
- POST `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}/questions/{question_id}/answers` → `answer_handler`
- POST `/v1/pm/projects/{project_id}/discovery/sessions/{session_id}/questions/{question_id}/defer` → `defer_handler`

**task_dependencies** — blob `3dd64c310dd1763549d4ca8ce6e834d8e8f57281`
- GET, POST `/v1/pm/tasks/{task_id}/dependencies` → `list_handler`, `add_handler`
- DELETE `/v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id}` → `remove_handler`

**task_products** — blob `e618c72715a3ce3b7bdcc571e00e1da7463357ba`
- GET, POST `/v1/pm/tasks/{task_id}/products` → `list_handler`, `add_handler`
- DELETE `/v1/pm/tasks/{task_id}/products/{product_id}` → `withdraw_handler`
- GET, POST `/v1/pm/tasks/{task_id}/product-acceptances` → `list_acceptances_handler`, `record_acceptance_handler`
- GET `/v1/pm/tasks/{task_id}/traceability` → `traceability_handler`

**feeds** — blob `7c22ac35744515a95f440a97772d1f6722302287`
- GET `/v1/pm/feeds/my` → `my_feed_handler`
- GET `/v1/pm/feeds/projects/{project_id}` → `project_feed_handler`
- GET `/v1/pm/feeds/products/{product_id}` → `product_feed_handler`
- POST `/v1/pm/feeds/read-state` → `mark_read_state_handler`
- POST `/v1/pm/feeds/mark-all-read` → `mark_all_read_handler`
- GET `/v1/pm/feeds/activities/{activity_id}` → `activity_detail_handler`
- GET `/v1/pm/work-items/{item_id}` → `work_item_detail_handler`
- GET `/v1/pm/work-items/{item_id}/execution-logs` → `execution_logs_handler`

**issue_risk** — blob `5f1210edd20ba5e6cb998329a6f6b005a9e3bc67`
- GET, POST `/v1/pm/projects/{project_id}/issues` → `list_issues_handler`, `create_issue_handler`
- GET, POST `/v1/pm/projects/{project_id}/risks` → `list_risks_handler`, `create_risk_handler`
- GET, POST `/v1/pm/projects/{project_id}/blockers` → `list_blockers_handler`, `create_blocker_handler`
- POST `/v1/pm/issues/{id}/resolve` → `resolve_issue_handler`
- POST `/v1/pm/issues/{id}/cancel` → `cancel_issue_handler`
- POST `/v1/pm/risks/{id}/mitigate` → closure handler `risk_transition_handler(..., "mitigating")`
- POST `/v1/pm/risks/{id}/close` → closure handler `risk_transition_handler(..., "closed")`
- POST `/v1/pm/blockers/{id}/clear` → `clear_blocker_handler`

**human_consultations** — blob `75e950542853249b6d0280069666220b0a76aff1`
- GET, POST `/v1/pm/human-consultations` → `list_handler`, `create_handler`
- POST `/v1/pm/human-consultations/{id}/start` → `start_handler`
- POST `/v1/pm/human-consultations/{id}/decide` → `decide_handler`
- POST `/v1/pm/human-consultations/{id}/cancel` → `cancel_handler`
- POST `/v1/pm/human-consultations/{id}/supersede` → `supersede_handler`

### 3.4 Task lifecycle, execution, AI team and conversation/context surfaces

**pm_tasks** — blob `7630d2181f168b858b6034905ba1ad931f8cd6c2`
- GET `/v1/pm/tasks/{task_id}` → `task_detail`
- GET `/v1/pm/tasks/{task_id}/revisions` → `task_revisions`
- PATCH `/v1/pm/tasks/{task_id}/schedule` → `set_task_schedule`
- POST `/v1/pm/tasks/{task_id}/transitions` → `task_transition`
- GET `/v1/pm/projects/{project_id}/dependency-graph` → `dependency_graph`
- GET `/v1/pm/projects/{project_id}/execution-readiness` → `execution_readiness`

**pm_execution** — blob `9362a362492341b16f87d8fe81d67431eea4bf60`
- GET `/v1/pm/projects/{project_id}/waiting` → `project_waiting`
- GET `/v1/pm/projects/{project_id}/execution-overview` → `project_execution_overview`
- GET `/v1/pm/projects/{project_id}/run-events` → `project_run_events`
- GET `/v1/pm/projects/{project_id}/agents` → `project_agents`
- GET `/v1/pm/tasks/{task_id}/collaboration` → `task_collaboration`
- GET `/v1/pm/task-runs/{run_id}/execution-authorization` → `list_run_authorizations`
- GET `/v1/pm/task-runs/{run_id}/commands` → `list_run_commands`
- GET `/v1/pm/task-runs/{run_id}/continuation` → `list_run_continuations`
- GET `/v1/pm/task-runs/{run_id}/commits` → `list_run_commits`

**human_attention** — blob `e8ed3c82da8af95b9558df1ebc971eceec28abbe`
- GET `/v1/pm/products/{product_id}/human-attention` → `product_human_attention`
- GET `/v1/pm/human-attention` → `tenant_human_attention`

**pm_requirement_read** — blob `3f105dbddfa7aa2a5a4ef64bd0f584ec61f47478`
- GET `/v1/pm/projects/{project_id}/requirement-review-queue` → `review_queue`
- GET `/v1/pm/projects/{project_id}/requirement-baseline` → `requirement_baseline`
- GET `/v1/pm/requirements/{requirement_id}/impact` → `requirement_impact`

**task_repositories** — blob `9f0a6fffcd5295fbebf7e97de872822728574ae7`
- GET, POST `/v1/pm/tasks/{task_id}/repositories` → `list_handler`, `bind_handler`
- DELETE `/v1/pm/tasks/{task_id}/repositories/{repository_id}` → `unbind_handler`

**ai_roles** — blob `470474d31a5ac4984febfd99c1b3cd4a48d26b57`
- GET `/v1/pm/projects/{project_id}/ai-roles` → `list_handler`
- PUT `/v1/pm/projects/{project_id}/ai-roles/{role_id}/enabled` → `set_enabled_handler`
- GET `/v1/pm/projects/{project_id}/ai-roles/{role_id}/versions` → `versions_handler`

**ai_team_monitor** — blob `8de3a96b09f14ea2d375330bc6a109fdd4fc698a`
- GET `/v1/pm/projects/{project_id}/ai-team/overview` → `overview_handler`
- GET `/v1/pm/projects/{project_id}/ai-team/monitor` → `monitor_handler`
- GET `/v1/pm/projects/{project_id}/ai-readiness` → `readiness_handler`

**ai_team_policies** — blob `80e37138d43ec5d8b9eefe5b6506c4ee83377066`
- GET `/v1/pm/projects/{project_id}/ai-team/execution-policies` → `list_handler`
- PUT `/v1/pm/projects/{project_id}/ai-team/execution-policies/project` → `set_project_handler`
- PUT, DELETE `/v1/pm/tasks/{task_id}/policy-override` → `set_task_override_handler`, `clear_task_override_handler`

**ai_conversations** — blob `9c0817dd579f2f81860b623c2b355b05b1dc1c99`
- GET, POST `/v1/pm/projects/{project_id}/conversations` → `list_conversations_handler`, `create_conversation_handler`
- GET, POST `/v1/pm/projects/{project_id}/conversations/{conversation_id}/messages` → `list_messages_handler`, `append_message_handler`
- POST `/v1/pm/projects/{project_id}/conversations/{conversation_id}/handoff/undo` → `undo_handoff_handler`
- POST `/v1/pm/projects/{project_id}/conversations/{conversation_id}/messages/{message_id}/interaction` → `submit_interaction_handler`

**ai_context_items** — blob `179ba110c4ec0227c85822a20dd34f078cdd4be9`
- GET, POST `/v1/pm/projects/{project_id}/conversations/{conversation_id}/context-items` → `list_context_items_handler`, `attach_context_items_handler`
- DELETE `/v1/pm/projects/{project_id}/conversations/{conversation_id}/context-items/{item_id}` → `remove_context_item_handler`
- PATCH `/v1/pm/projects/{project_id}/conversations/{conversation_id}/context-items/{item_id}/lifecycle` → `patch_context_item_lifecycle_handler`
- GET `/v1/pm/projects/{project_id}/conversations/{conversation_id}/interactions` → `list_conversation_interactions_handler`
- GET `/v1/pm/projects/{project_id}/context-candidates` → `list_context_candidates_handler`

### 3.5 Operations, packages, devices and knowledge governance

**outbox_ops** — blob `4052a212da9e688172228a363023bcf75553a77c`
- GET `/v1/pm/outbox/dead-letters` → `dead_letters_handler`
- POST `/v1/pm/outbox/events/{event_id}/replay` → `replay_handler`
- GET `/v1/pm/outbox/stats` → `stats_handler`

**onboarding** — blob `63be9560e1e9cb5993e660b6dad4b203624dd0b5`
- GET `/install` → `catalog_handler`
- GET `/install/{tool}` → `guide_handler`

**skills_package** — blob `5f275139d855d345a1f03d653b7678c0c582ef04`
- GET `/install/packages/release-manifest.json` → `manifest_handler`
- GET `/install/packages/{file}` → `package_handler`

**runner_package** — blob `0b23b73180d0949738231a84193bcd624fc3611c`
- GET `/install/runners/manifest.json` → `manifest_handler`
- GET `/install/runners/{file}` → `download_handler`

**pm_devices** — blob `2b1e80e10d0ffae6970bedf94d2a99cd3e1dfa5b`
- GET, POST `/v1/pm/devices` → `list_handler`, `register_handler`
- GET `/v1/pm/devices/{device_id}` → `detail_handler`
- POST `/v1/pm/devices/{device_id}/bindings` → `bind_handler`
- DELETE `/v1/pm/devices/{device_id}/bindings/{binding_id}` → `unbind_handler`
- POST `/v1/pm/devices/{device_id}/checks` → `checks_handler`
- POST `/v1/pm/devices/{device_id}/revoke` → `revoke_handler`
- POST, DELETE `/v1/pm/devices/{device_id}/credential` → `issue_credential_handler`, `revoke_credential_handler`
- PUT `/v1/pm/devices/{device_id}/credential/permissions` → `set_permissions_handler`

**pm_cognition** — blob `5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d`
- GET `/v1/pm/projects/{project_id}/cognition` → `overview`
- POST `/v1/pm/projects/{project_id}/cognition/runs` → `start_run`
- POST `/v1/pm/projects/{project_id}/cognition/items/{item_id}/decision` → `decide_item`
- GET `/v1/pm/projects/{project_id}/cognition/knowledge` → `knowledge`

**pm_requirements** — blob `a2218efcf27cb19bd174d0bd8c1ac6cb5ba3c04b`
- GET, POST `/v1/pm/projects/{project_id}/requirements` → `list_requirements`, `create_requirement`
- GET `/v1/pm/requirements/{requirement_id}` → `get_requirement`
- POST `/v1/pm/requirements/{requirement_id}/revisions` → `create_draft`
- PATCH `/v1/pm/requirements/{requirement_id}/revisions/{revision_id}` → `update_draft`
- POST `/v1/pm/requirements/{requirement_id}/revisions/{revision_id}/submit` → `submit_revision`
- POST `/v1/pm/requirements/{requirement_id}/revisions/{revision_id}/confirm` → `confirm_revision`
- POST `/v1/pm/requirements/{requirement_id}/revisions/{revision_id}/reject` → `reject_revision`
- POST `/v1/pm/requirements/{requirement_id}/withdraw` → `withdraw_requirement`
- POST `/v1/pm/requirements/{requirement_id}/restore` → `restore_requirement`
- POST `/v1/pm/requirements/{requirement_id}/archive` → `archive_requirement`
- POST `/v1/pm/projects/{project_id}/source-inputs` → `register_source_input`
- GET, POST `/v1/pm/requirements/{requirement_id}/source-inputs` → `list_requirement_sources`, `link_source_input`
- DELETE `/v1/pm/requirements/{requirement_id}/source-inputs/{input_id}` → `unlink_source_input`
- GET, POST `/v1/pm/requirements/{requirement_id}/findings` → `list_requirement_findings`, `link_finding`
- DELETE `/v1/pm/requirements/{requirement_id}/findings/{finding_id}` → `unlink_finding`
- POST `/v1/pm/requirements/{requirement_id}/basis/materialize` → `materialize_basis`
- GET, POST `/v1/pm/requirements/{requirement_id}/acceptance-criteria` → `list_criteria`, `add_criterion`
- PATCH, DELETE `/v1/pm/requirements/{requirement_id}/acceptance-criteria/{criterion_id}` → `update_criterion`, `remove_criterion`
- POST `/v1/pm/requirements/{requirement_id}/acceptance-criteria/{criterion_id}/verdict` → `record_criterion_verdict`

**pm_work_packages** — blob `2ff6a1b6dd463ca84822c7f7af1465a349138f8a`
- GET `/v1/pm/work-packages/{work_package_id}` → `get_work_package`
- POST `/v1/pm/work-packages/{work_package_id}/revisions` → `create_wp_revision`
- POST `/v1/pm/work-packages/{work_package_id}/realizes` → `pin_realizes`
- POST, DELETE `/v1/pm/work-packages/{work_package_id}/tasks/{task_id}` → `assign_task`, `unassign_task`
- POST `/v1/pm/work-packages/{work_package_id}/evidence` → `record_evidence`
- POST `/v1/pm/work-packages/{work_package_id}/evaluations` → `run_evaluation`
- POST `/v1/pm/work-packages/{work_package_id}/reopen` → `reopen_work_package`

### 3.6 Traceability, acceptance, design and planning

**pm_traceability** — blob `832a49a09b54c2100ede7fff1ef3c87f8b37c954`
- POST `/v1/pm/work-packages/{work_package_id}/criteria/{criterion_id}/upstream-refs` → `save_upstream_ref`
- POST `/v1/pm/work-packages/{work_package_id}/criteria/{criterion_id}/decomposition-refs` → `save_decomposition_ref`
- POST `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs` → `save_delivery_ref`
- POST `/v1/pm/tasks/{task_id}/criteria/{criterion_id}/supportive` → `mark_supportive`
- GET `/v1/pm/projects/{project_id}/traceability/delivery-status` → `delivery_status`
- GET `/v1/pm/projects/{project_id}/traceability/tr1` → `tr1`
- GET `/v1/pm/projects/{project_id}/traceability/tr2` → `tr2`
- POST `/v1/pm/projects/{project_id}/traceability/impact` → `impact`
- GET `/v1/pm/projects/{project_id}/traceability/deliverers` → `deliverers`
- GET `/v1/pm/tasks/{task_id}/delivery-ref-mismatches` → `ref_mismatches`

**pm_defect_triage** — blob `160a12399f236dfe8496cacdacf208c6a11a6fc9`
- GET, POST `/v1/pm/issues/{issue_id}/defect-refs` → `list_defect_refs`, `register_defect_ref`
- GET, POST `/v1/pm/issues/{issue_id}/triage` → `list_triage`, `record_triage`
- GET `/v1/pm/defect-refs/{ref_id}/materials` → `triage_materials`

**pm_milestone_acceptance** — blob `bee51d6a32435fa52822263ece4a4f29a9147d82`
- GET, POST `/v1/pm/milestones/{milestone_id}/acceptance-revisions` → `list_baselines`, `propose_baseline`
- POST `/v1/pm/milestones/{milestone_id}/acceptance-revisions/{acceptance_revision_id}/approve` → `approve_baseline`
- POST `/v1/pm/milestones/{milestone_id}/reopen` → `reopen_milestone`
- GET `/v1/pm/milestones/{milestone_id}/acceptances` → `list_acceptances`

**pm_designs** — blob `eaee1c0fefc6d81a5d69c03de76576278c1df811`
- GET, POST `/v1/pm/projects/{project_id}/designs` → `list_designs`, `create_design`
- GET `/v1/pm/designs/{design_id}` → `get_design`
- POST `/v1/pm/designs/{design_id}/revisions` → `create_revision`
- PATCH `/v1/pm/designs/{design_id}/revisions/{revision_id}` → `update_revision_draft`
- POST `/v1/pm/designs/{design_id}/revisions/{revision_id}/submit` → `submit_revision`
- GET, POST `/v1/pm/designs/{design_id}/revisions/{revision_id}/requirements` → `list_revision_requirements`, `link_requirement`
- DELETE `/v1/pm/designs/{design_id}/revisions/{revision_id}/requirements/{requirement_id}` → `unlink_requirement`
- GET, POST `/v1/pm/designs/{design_id}/revisions/{revision_id}/findings` → `list_findings`, `add_finding`
- POST `/v1/pm/designs/{design_id}/revisions/{revision_id}/findings/{finding_id}/close` → `close_finding`
- POST `/v1/pm/designs/{design_id}/revisions/{revision_id}/approvals` → `request_design_approval`
- POST `/v1/pm/design-approvals/{approval_id}/decide` → `decide_approval`
- GET, POST `/v1/pm/projects/{project_id}/adrs` → `list_adrs`, `create_adr`
- GET `/v1/pm/adrs/{adr_id}` → `get_adr`
- POST `/v1/pm/adrs/{adr_id}/revisions` → `create_adr_revision`
- POST `/v1/pm/adrs/{adr_id}/revisions/{revision_id}/submit` → `submit_adr_revision`
- POST `/v1/pm/adrs/{adr_id}/revisions/{revision_id}/designs` → `link_adr_design`
- POST `/v1/pm/adrs/{adr_id}/revisions/{revision_id}/requirements` → `link_adr_requirement`
- POST `/v1/pm/adrs/{adr_id}/approvals` → `request_adr_approval`
- POST `/v1/pm/adrs/{adr_id}/supersede` → `supersede_adr`
- POST `/v1/pm/adrs/{adr_id}/deprecate` → `deprecate_adr`
- POST `/v1/pm/adrs/{adr_id}/implementation-blocking` → `set_implementation_blocking`
- GET `/v1/pm/projects/{project_id}/implementation-readiness` → `implementation_readiness`
- GET, POST `/v1/pm/projects/{project_id}/implementation-baselines` → `list_baselines`, `freeze_baseline`
- GET `/v1/pm/implementation-baselines/{baseline_id}` → `get_baseline`
- GET `/v1/pm/implementation-baselines/{baseline_id}/tasks` → `baseline_tasks`
- GET `/v1/pm/projects/{project_id}/design-approvals` → `list_approvals`
- GET `/v1/pm/projects/{project_id}/design-workspace` → `design_workspace`
- GET `/v1/pm/projects/{project_id}/design-analysis` → `design_analysis`
- POST `/v1/pm/implementation-baselines/{baseline_id}/supersede` → `supersede_baseline`

**pm_plans** — blob `7d1483f35af281b2ad9ba10a4d254d1e9ad61efe`
- GET, POST `/v1/pm/projects/{project_id}/task-plans` → `list_plans`, `create_plan`
- GET `/v1/pm/task-plans/{plan_id}` → `get_plan`
- POST `/v1/pm/task-plans/{plan_id}/revisions` → `create_revision`
- PATCH `/v1/pm/task-plans/{plan_id}/revisions/{revision_id}` → `update_revision_draft`
- POST `/v1/pm/task-plans/{plan_id}/revisions/{revision_id}/submit` → `submit_revision`
- POST `/v1/pm/task-plans/{plan_id}/approvals` → `request_plan_approval`
- POST `/v1/pm/task-plans/{plan_id}/materialize` → `materialize`
- GET `/v1/pm/task-plans/{plan_id}/handoff` → `handoff`
- GET `/v1/pm/task-plans/{plan_id}/progress` → `progress`
- POST `/v1/pm/task-plans/{plan_id}/supersede` → `supersede_plan`
- POST `/v1/pm/projects/{project_id}/task-plans/decompose` → `decompose`
- GET `/v1/pm/task-plans/{plan_id}/decompositions` → `list_decompositions`

### 3.7 Goal-chat, file proxy, document processing and interactions

**pm_goal_chat** — blob `7c58d8caa647868274a1624c0dc352f38dbc77f5`
- GET, POST `/v1/pm/goal-chats` → `list_goal_chats`, `create_goal_chat`
- GET `/v1/pm/goal-chats/{goal_chat_id}` → `get_goal_chat`
- GET, POST `/v1/pm/goal-chats/{goal_chat_id}/subjects` → `list_subjects`, `fork_subject`
- POST `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select` → `select_subject`
- GET, POST `/v1/pm/goal-chats/{goal_chat_id}/goals` → `list_goals`, `create_goal`
- PUT `/v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}` → `update_goal`
- POST `/v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}/confirm` → `confirm_goal`
- POST `/v1/pm/goal-chats/{goal_chat_id}/outputs` → `create_output`
- GET, PUT `/v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}` → `get_output`, `update_output`
- POST `/v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}/retain` → `retain_output`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/workspace` → `get_workspace`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects` → `list_domain_objects`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/{authority}/{object_type}/{object_id}` → `get_domain_object`
- POST `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/activate` → `activate_domain_object`
- POST `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/deactivate` → `deactivate_domain_object`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/activations` → `list_activations`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition` → `get_subject_cognition`
- GET, POST `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition/refresh` → `list_cognition_refreshes`, `request_cognition_refresh`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition/refresh/{refresh_id}` → `get_cognition_refresh`
- GET `/v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}` → `get_execution`
- GET `/v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/assignments` → `list_assignments`
- POST `/v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/cancel` → `cancel_execution`
- PATCH `/v1/pm/goal-chats/{goal_chat_id}/collaboration-mode` → `patch_collaboration_mode`
- POST `/v1/pm/goal-chats/{goal_chat_id}/complete` → `complete_goal_chat`
- POST `/v1/pm/goal-chats/{goal_chat_id}/cancel` → `cancel_goal_chat`
- GET, POST `/v1/pm/goal-chats/{goal_chat_id}/handoffs` → `list_handoffs`, `create_handoff`
- POST `/v1/pm/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/mark-submitted` → `mark_handoff_submitted`
- GET `/v1/pm/goal-chat-outputs/discover` → `discover_outputs`
- GET `/v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/messages` → `list_subject_messages`
- POST `/v1/pm/goal-chats/{goal_chat_id}/messages` → `append_message`

**files** — blob `9e35a4c50e813a0bcf365b035d09a28db35c29e6`
- POST `/v1/file/upload` → `upload_handler`
- GET `/v1/file/list` → `list_handler`
- POST `/v1/file/presign` → `presign_handler`
- GET, DELETE `/v1/file/{id}` → `download_handler`, `delete_handler`
- GET `/v1/file/{id}/info` → `info_handler`

**docproc** — blob `b8e5106f3f8878cde2e0c73d448c01054ec45279`
- GET, POST `/v1/document-processing/documents` → `list_documents_handler`, `upload_handler`
- GET `/v1/document-processing/documents/{document_id}/versions` → `list_versions_handler`
- POST `/v1/document-processing/documents/{document_id}/process` → `create_job_handler`
- GET `/v1/document-processing/jobs/{job_id}` → `job_handler`
- GET `/v1/document-processing/jobs/{job_id}/report` → `job_report_handler`
- POST `/v1/document-processing/jobs/{job_id}/cancel` → `cancel_job_handler`
- POST `/v1/document-processing/jobs/{job_id}/retry` → `retry_job_handler`
- GET `/v1/document-processing/artifacts/{artifact_id}` → `artifact_handler`
- POST `/v1/document-processing/compare` → `compare_handler`
- POST `/v1/document-processing/export` → `export_handler`

**pm_interactions** — blob `0d4e7ac2b405b45e01f83997b822398db9bdf312`
- POST `/v1/pm/interactions/{interaction_id}/responses` → `submit_response`

## 4. Source findings requiring explicit follow-up

1. **Legacy Goal-chat routes remain physically registered.** `POST .../subjects` still invokes fork semantics; `POST .../subjects/{subject_id}/select` is registered; subject-scoped message GET and GoalChat-scoped append POST remain. These are implementation facts, not V0.4 conformance. Phase 1/2A already records the mismatch against the accepted HCI-01 design baseline.
2. **Route names do not imply semantics.** Example: route handlers can return 204, 202, 201 or 200 independently of method; exact status must be extracted from each handler.
3. **Context-reference policy must not be conflated with Conversation context-item lifecycle.** The `ai_context_items` routes are Conversation-owned context items; they are not HCI-01 Goal-chat context references. HCI-01 U-6 persistent-reference decision remains separate.
4. **Product, Project and Team paths coexist.** Same-looking membership and policy operations have different owner scopes and authorization predicates. Route matrix is not an authorization matrix.
5. **Files and Document Processing are separate surfaces.** `/v1/file/*` is the file proxy; `/v1/document-processing/*` is the document-processing API; `/v1/pm/documents/*` is the knowledge-space API.
6. **MCP remains separate.** Do not append `/mcp` tool names to this REST route inventory.

## 5. What remains to complete the contract matrix

For every route-method-handler tuple above, add:
- exact path/query/body DTO type and field optionality/default/null semantics;
- exact success response DTO and status;
- every reachable error code/status and response envelope;
- authentication middleware/public-path behavior plus route-specific authorization predicate and tenant/owner scope;
- pagination/cursor/default/max/clamping behavior;
- idempotency key, scope, replay behavior and payload/actor matching where applicable;
- state guards, transaction boundaries, row locks, audit ordering and domain side effects;
- source line ranges for route registration and handler implementation, plus relevant application-service and SQL/migration evidence;
- central IVP section/row mapping and classification;
- frontend API-client parity and MCP protocol cross-check, separately.

Priority order:
1. HCI-01 Goal-chat routes and mismatch resolution;
2. identity/Team/Product/Project owner and membership surfaces;
3. Task/Run/Execution/Repository binding;
4. Requirements/Design/Plans/WorkPackage/Acceptance/Review;
5. Conversation/context/cognition/files/documents;
6. remaining operational and peripheral modules.

## 6. Verification and limits

- PASS: current provider master resolves to `05cbe10f7d5f5ba563361345653bb682d8cdc5db` (confirmed from repository commit history).
- PASS: main router file fetched; blob SHA `203e93d58580f45d9a195cfa796fc9deab1bcf98`.
- PASS: all 54 merged module source files fetched at the pinned HEAD; module blob SHAs are recorded above.
- PASS: route registrations were extracted from the Axum `.route(...)` declarations, including multiple methods per path.
- NOT RUN: runtime route probing, OpenAPI generation, unit/integration tests, PostgreSQL tests, CI or deployment.
- NOT COMPLETE: exact DTO/status/error/auth/pagination/idempotency/service matrix; frontend parity; MCP reconciliation; independent review.
- No Backend source, schema, migration, database, frontend, central IVP or deployment artifact was modified.
- **Result: route registration census complete for the 54 merged modules; full IVP route-level contract extraction remains open.**
