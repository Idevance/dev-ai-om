# DEV-TASK-176 — IVP-AI-PM-HTTP-001 路由级提取（Phase 1）

- 日期：2026-12-27
- 状态：**PARTIAL — SOURCE CENSUS + HCI-01 ROUTE MAPPING；NOT FULL ROUTE CONTRACT EXTRACTION**
- Protocol：IVP-AI-PM-HTTP-001
- Provider：Idevance/ai-pm
- Consumer：Idevance/ai-pm-frontend（HCI-01 唯一规划前端）及其他已授权消费者
- Verified source ref：master 与 feat/dev-task-176-hci01-v04-backend
- Verified source HEAD：05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Source tree：d921bcd3d26a71cc758bd1e843af254c222acc13
- Central protocol baseline blob：8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c
- Accepted HCI-01 provider contract blob：ba3af590b0fd0c6b932596a990e39b6d38d1c0bf
- Task contract blob：404af1c35afe1610641ee2d6eec68d3cc2bfc606
- Backend AGENTS blob：8085ce4f31f6327bca87f2b9625ef4a7b1b744e3

## 1. Authority and boundaries

The DEV-TASK-176 Task contract explicitly prohibits edits to the central protocol file. This report is source evidence and route mapping only. It does not modify or approve the central protocol, does not turn the provider-owned DRAFT candidate into an Approved central protocol, and does not expand Backend implementation authorization.

The Owner acceptance record's revision-round-6 update explicitly accepts blob ba3af590... as the replacement Backend design baseline. It also explicitly states that this does not approve the central IVP protocol. The central protocol remains an existing-implementation inventory with full route-level extraction pending; the delta proposal remains PROPOSAL / DRAFT.

## 2. Source and router census

The exact source tree and apps/pm-api/src/routes.rs were inspected. The main Axum router directly registers health/JWKS/metrics/setup, inbound event submission, supervision operations and notification feed; merges the domain router modules; registers audit SSE and document/knowledge routes; and nests the MCP router under /mcp.

The main router merges these API modules: pm_lists, customers, principals, team_members, products, project_members, project_lifecycle, project_info, command_center, pm_runs, pm_delivery, pm_reviews, pm_acceptance, pm_artifacts, viz_handlers, team_llm, team_llm_catalog, team_onboarding, pm_repositories, pm_external_commits, pm_imports, pm_discovery, task_dependencies, task_products, feeds, issue_risk, human_consultations, pm_tasks, pm_execution, human_attention, pm_requirement_read, task_repositories, ai_roles, ai_team_monitor, ai_team_policies, ai_conversations, ai_context_items, outbox_ops, onboarding, skills_package, runner_package, pm_devices, pm_cognition, pm_requirements, pm_work_packages, pm_traceability, pm_defect_triage, pm_milestone_acceptance, pm_designs, pm_plans, pm_goal_chat, files, docproc and pm_interactions.

Additional direct routes include /v1/pm/events/stream, document list/search/detail, project goal, document proposals/confirm/veto/reindex/references/index-state, and requirement revision migration. This is a router/module census, not a complete per-endpoint extraction of DTOs, statuses, auth predicates and domain effects.

## 3. Goal-chat actual route inventory

Source: apps/pm-api/src/pm_goal_chat.rs, blob 7c58d8caa647868274a1624c0dc352f38dbc77f5, router registration lines 628–745. The module is merged by routes.rs.

| Method | Actual path | Handler | Classification |
|---|---|---|---|
| POST, GET | /v1/pm/goal-chats | create_goal_chat, list_goal_chats | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id} | get_goal_chat | Existing; retain |
| GET, POST | /v1/pm/goal-chats/{goal_chat_id}/subjects | list_subjects, fork_subject | Path retained; POST semantics must be replaced |
| POST | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select | select_subject | Legacy; retire |
| GET, POST | /v1/pm/goal-chats/{goal_chat_id}/goals | list_goals, create_goal | Existing; retain |
| PUT | /v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id} | update_goal | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}/confirm | confirm_goal | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/outputs | create_output | Existing; retain |
| GET, PUT | /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id} | get_output, update_output | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}/retain | retain_output | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/workspace | get_workspace | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects | list_domain_objects | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/{authority}/{object_type}/{object_id} | get_domain_object | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/activate | activate_domain_object | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/deactivate | deactivate_domain_object | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/activations | list_activations | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition | get_subject_cognition | Existing; retain |
| POST, GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition/refresh | request_cognition_refresh, list_cognition_refreshes | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition/refresh/{refresh_id} | get_cognition_refresh | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id} | get_execution | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/assignments | list_assignments | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/cancel | cancel_execution | Existing; retain |
| PATCH | /v1/pm/goal-chats/{goal_chat_id}/collaboration-mode | patch_collaboration_mode | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/complete | complete_goal_chat | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/cancel | cancel_goal_chat | Existing; retain |
| POST, GET | /v1/pm/goal-chats/{goal_chat_id}/handoffs | create_handoff, list_handoffs | Existing; retain |
| POST | /v1/pm/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/mark-submitted | mark_handoff_submitted | Existing; retain |
| GET | /v1/pm/goal-chat-outputs/discover | discover_outputs | Existing; retain |
| GET | /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/messages | list_subject_messages | Legacy; replace with Discussion timeline |
| POST | /v1/pm/goal-chats/{goal_chat_id}/messages | append_message | Legacy; replace with Discussion-scoped append |

## 4. HCI-01 V0.4 contract mapping

The accepted Backend design baseline is provider-owned contract blob ba3af590b0fd0c6b932596a990e39b6d38d1c0bf.

### 4.1 Required routes absent from current source

| Method | Contract path | Current source result |
|---|---|---|
| GET | /v1/pm/goal-chats/{gcid}/discussions | Not registered |
| GET | /v1/pm/goal-chats/{gcid}/discussions/{did} | Not registered |
| GET | /v1/pm/goal-chats/{gcid}/discussions/{did}/timeline | Not registered |
| GET | /v1/pm/goal-chats/{gcid}/discussions/{did}/context-references | Not registered |
| POST | /v1/pm/goal-chats/{gcid}/discussions/{did}/messages | Not registered |
| POST | /v1/pm/goal-chats/{gcid}/discussions/{did}/context-references | Not registered |
| PUT | /v1/pm/goal-chats/{gcid}/subjects/{sid}/current-direction | Not registered |
| PUT | /v1/pm/goal-chats/{gcid}/subjects/{sid}/final-conclusion | Not registered |
| PUT | /v1/pm/goal-chats/{gcid}/subjects/{sid}/name | Not registered |
| GET | /v1/pm/goal-chats/{gcid}/subjects/{sid}/abolish-preview | Not registered |
| POST | /v1/pm/goal-chats/{gcid}/subjects/{sid}/abolish | Not registered |

### 4.2 Legacy operations requiring replacement/removal

- POST /v1/pm/goal-chats/{goal_chat_id}/subjects currently dispatches to fork_subject. The accepted contract retains the path but replaces fork semantics with independent Subject creation (derived_from_subject_id, optional title/description and client_request_id; no inherited messages and no implicit references). A matching path does not prove semantic conformance.
- POST /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select is registered but retired by the V0.4 contract.
- GET /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/messages is registered but replaced by Discussion timeline reading.
- POST /v1/pm/goal-chats/{goal_chat_id}/messages is registered but replaced by Discussion-scoped message append.
- GET /v1/pm/goal-chats/{goal_chat_id}/subjects remains at the same path but its response must satisfy the V0.4 full Subject tree and abolished historical visibility semantics.

### 4.3 Contract ambiguity

The accepted contract candidate has an internal route-name discrepancy: §1 says the old Subject message read is replaced by GET .../discussions/{did}/messages; §3.1 defines GET .../discussions/{did}/timeline, and §7 also refers to /timeline. Do not infer a second alias or silently choose. Project Control should correct the stale §1 reference or explicitly confirm the canonical route before implementation/IVP integration.

## 5. Auth and error extraction status

The router assembly applies provider authentication/middleware layers globally. Goal-chat handlers extract AuthedPrincipal and pass acting(&caller) into the Goal-chat application service. The accepted contract specifies OwnerScope Project/Product XOR authorization, tenant isolation, fail-closed 404 behavior and active-human-only writes. This phase has not extracted every per-handler auth predicate, DTO field/nullability, exact success status, error mapping, idempotency scope, pagination semantics or domain read/write effects. These remain Phase 2 obligations.

## 6. Full IVP extraction remaining

1. For every route across all mounted API modules and direct root routes, extract exact method/path, path/query/body DTO, response DTO, success/error status, auth predicate, idempotency, pagination, state guards and domain read/write semantics.
2. Record source file, line range, source blob SHA and pinned source commit for every route row.
3. Reconcile every route against central IVP §§2/7/8; distinguish existing implementation inventory from approved interface contract and planned/unimplemented routes.
4. Reconcile frontend generated contracts/API client separately; do not infer consumer usage from backend route existence.
5. Reconcile nested /mcp separately with IVP-AI-PM-MCP-001; do not duplicate MCP tools as REST routes.
6. Only after complete inventory and independent checking, prepare a minimal IVP delta for Project Control. DEV-TASK-176 does not authorize direct central protocol edits.

## 7. Verification and limits

- PASS: master and assigned branch both resolve to 05cbe10f7d5f5ba563361345653bb682d8cdc5db at survey time.
- PASS: exact source tree and router module registration inspected.
- PASS: current Goal-chat route registration compared with accepted HCI-01 contract paths.
- NOT RUN: runtime route probing, OpenAPI generation, contract tests, PostgreSQL tests or CI.
- NOT COMPLETE: full all-route DTO/status/auth/idempotency/domain extraction and full central-IVP reconciliation.
- No source code, migrations, database, central protocol, branch, PR, deployment, release or production data was modified by this survey.
