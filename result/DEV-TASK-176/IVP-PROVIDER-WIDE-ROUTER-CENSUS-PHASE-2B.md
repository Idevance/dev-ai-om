# DEV-TASK-176 — Provider-wide HTTP router census and IVP gap analysis (Phase 2B)

- Date: 2026-12-27
- Status: **PARTIAL — ALL-MODULE ROUTER CENSUS + CENTRAL-IVP STRUCTURAL GAP ANALYSIS**
- Provider: Idevance/ai-pm
- Source ref: 05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Source tree: d921bcd3d26a71cc758bd1e843af254c222acc13
- Main router source: apps/pm-api/src/routes.rs
- Central IVP baseline blob: 8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c
- Previous phases: IVP-ROUTE-LEVEL-EXTRACTION-PHASE-1.md; IVP-GOAL-CHAT-ROUTE-EXTRACTION-PHASE-2A.md

## 1. Scope and limits

This phase inspected the main Axum router assembly and all 54 merged domain router modules. It records the provider's mounted module surface and identifies which existing IVP entries are too narrow or stale relative to that surface.

This is not yet a complete route-by-route API contract. A route registration may be multiline or use a chained method expression; module registration alone does not prove each individual method/path. Exact endpoint paths, handler-to-DTO mappings, response DTOs, status/error behavior, authorization, idempotency, pagination and domain effects still require per-module extraction. Do not treat this report as completion of the full route-level extraction.

## 2. Main router assembly

At the pinned source commit, apps/pm-api/src/routes.rs builds one main Axum router with:
- Direct root registrations: health, delegated JWKS, metrics, setup status; inbound event submission; supervision veto/approval decision/freeze/unfreeze; project notifications.
- 54 merged domain router modules, listed below.
- Direct audit SSE and document/knowledge routes after the module merges.
- A separately nested MCP router at /mcp. MCP tool operations are not REST routes and must be reconciled against IVP-AI-PM-MCP-001, not duplicated in this HTTP protocol.

### 2.1 All 54 merged modules

1. pm_lists
2. customers
3. principals
4. team_members
5. products
6. project_members
7. project_lifecycle
8. project_info
9. command_center
10. pm_runs
11. pm_delivery
12. pm_reviews
13. pm_acceptance
14. pm_artifacts
15. viz_handlers
16. team_llm
17. team_llm_catalog
18. team_onboarding
19. pm_repositories
20. pm_external_commits
21. pm_imports
22. pm_discovery
23. task_dependencies
24. task_products
25. feeds
26. issue_risk
27. human_consultations
28. pm_tasks
29. pm_execution
30. human_attention
31. pm_requirement_read
32. task_repositories
33. ai_roles
34. ai_team_monitor
35. ai_team_policies
36. ai_conversations
37. ai_context_items
38. outbox_ops
39. onboarding
40. skills_package
41. runner_package
42. pm_devices
43. pm_cognition
44. pm_requirements
45. pm_work_packages
46. pm_traceability
47. pm_defect_triage
48. pm_milestone_acceptance
49. pm_designs
50. pm_plans
51. pm_goal_chat
52. files
53. docproc
54. pm_interactions

## 3. Direct route inventory outside merged modules

The following registrations are made directly in routes.rs (rather than through the 54 module routers):

| Method | Path | Handler / area |
|---|---|---|
| GET | /health | health_handler |
| GET | /.well-known/jwks.json | artifact_jwks_handler |
| GET | /metrics | metrics_handler |
| GET | /v1/pm/setup/status | setup::status_handler |
| POST | /api/v1/events | submit_event_handler |
| POST | /api/v1/supervision/veto | veto_handler |
| POST | /api/v1/supervision/approvals/{id}/decision | decide_handler |
| POST | /api/v1/supervision/freeze | freeze_handler |
| POST | /api/v1/supervision/unfreeze | unfreeze_handler |
| GET | /api/v1/projects/{project_id}/notifications | notifications_handler |
| GET | /v1/pm/events/stream | audit_stream::stream_handler |
| GET | /v1/pm/documents | documents::list_handler |
| GET | /v1/pm/documents/search | documents::search_handler |
| GET | /v1/pm/projects/{project_id}/goal | documents::goal_handler |
| GET | /v1/pm/documents/{document_id} | documents::get_handler |
| GET, POST | /v1/pm/documents/proposals | documents::list_proposals_handler, submit_proposal_handler |
| POST | /v1/pm/documents/proposals/{proposal_id}/confirm | documents::confirm_redline_handler |
| POST | /v1/pm/documents/revisions/{revision_id}/veto | documents::veto_revision_handler |
| POST | /v1/pm/documents/revisions/{revision_id}/reindex | documents::reindex_handler |
| POST | /v1/pm/documents/reindex | documents::reindex_project_handler |
| GET, POST | /v1/pm/documents/{document_id}/references | documents::list_references_handler, add_reference_handler |
| GET | /v1/pm/documents/{document_id}/index-state | documents::index_state_handler |
| POST | /v1/pm/requirements/revisions/{revision_id}/migrate | documents::migrate_requirement_handler |

Source anchor: apps/pm-api/src/routes.rs at pinned source commit; router assembly lines 286–468 (direct registrations and merge list).

## 4. Structural comparison with central IVP §§2, 7 and 8

Central IVP remains an incomplete inventory. The following differences are established at the router/module level:

### 4.1 §2 Known API surface is not a complete inventory

Section 2 currently describes a small subset: inbound events, project/task discovery, retrieval, documents, project goal, knowledge proposals, discovery, Task Runs and delivery manifests. The provider router also mounts substantial families not represented as families in §2, including:
- identity and organization: principals, team members, customers, products, project members, team onboarding;
- task/project lifecycle and planning: task writes/revisions/schedule/transitions, project lifecycle/info, task plans, dependencies, repositories, products, work packages;
- execution and operational visibility: execution, feeds, human attention/consultations, outbox operations, devices, AI team monitor/policies;
- governance and engineering: review, acceptance, artifacts, requirements, traceability, defect triage, milestone acceptance, designs/ADRs;
- collaboration and knowledge: Goal-chat, AI conversations/context items, cognition, imports/discovery, files and document processing;
- distribution and integration: team LLM/catalog, AI roles, skills package, runner package, visualization and interactions.

This list is a module-family gap indicator, not a statement that every route is used by the Vue frontend or should be exposed to every consumer.

### 4.2 Historical deltas need reconciliation against current source

- §7 DEV-TASK-140 records Product-owned Task/WorkPackage routes and changed authorization behavior. The current router includes products and pm_work_packages modules, but this phase did not verify every historical route row against the pinned source handler. Preserve §7 as historical delta until exact per-route reconciliation proves current status.
- §8 DEV-TASK-168 records four Goal-chat collaboration routes and create-body behavior. The current Goal-chat source does register the execution detail, assignments, cancellation and collaboration-mode routes, and Phase 2A extracts their current handler behavior. The source route inventory should become the current evidence; §8 remains the historical change record, not a substitute for the complete current route table.
- HCI-01 V0.4 routes are not in the pinned Goal-chat source router, as detailed in Phase 1 and Phase 2A. Existing Goal-chat routes with matching path prefixes are not semantically conformant automatically.

### 4.3 Existing route inventory gaps and stale wording

- §2 says “current source documentation and MCP upstream inventory identify these API families”; it is explicitly partial and does not enumerate all mounted families.
- §5 itself lists the required remaining work (all routers, frontend generated contract, fields/nullability, pagination/idempotency/conditional updates/status codes, machine-readable description and provider/consumer contract tests). Phase 2B confirms these are still open.
- No single root OpenAPI file was established by this phase. Do not claim OpenAPI absence as a repository-wide fact without a dedicated artifact search; Phase 2B only confirms the router source was used as the route registration source.

## 5. Extraction status matrix

| Area | Status | Evidence |
|---|---|---|
| Main router + module registration | Extracted | routes.rs, pinned commit |
| 54 merged router module names | Extracted | routes.rs |
| Direct root route list | Extracted | routes.rs |
| Goal-chat routes and selected DTO/auth/error/idempotency/state behavior | Partial detailed extraction | Phase 2A |
| Other 53 module routes: exact method/path/handler table | Pending |
| Other module request/response DTOs and field nullability | Pending |
| Other module status/error mapping and authorization predicates | Pending |
| Other module idempotency, pagination, concurrency and state guards | Pending |
| Consumer generated API contract/client mapping | Pending |
| Full reconciliation with IVP §§2/7/8 and exact stale/retired route states | Pending |
| Runtime probes, contract tests, PostgreSQL tests and CI | Not run |

## 6. Next extraction sequence

1. Extract exact route registrations for modules in bounded domain batches (identity/org; project/task; execution/operations; governance/design; knowledge/collaboration/integration).
2. For every route, follow the handler into request/query/path DTO, response DTO, status and error conversion, auth predicate, idempotency/pagination/state guard and domain read/write behavior.
3. Compare each exact route with central IVP §§2/7/8 and classify: current implemented; historical-only; planned/unimplemented; retired; conflict; or consumer-only.
4. Inspect ai-pm-frontend generated contract package and API client call sites to establish actual consumer usage independently from backend route existence.
5. Prepare a minimal central IVP delta proposal only after the complete inventory is independently reviewed. DEV-TASK-176 does not authorize direct edits to the central protocol file.

## 7. Verification and boundaries

- Source HEAD and tree are pinned as listed above.
- The 54 module merges and direct route registrations were read from the actual main router source.
- The 54 module files were inspected for route registration declarations across this and the preceding route-extraction phases; the detailed method/path extraction remains incomplete where declarations are multiline or composed.
- Central IVP baseline blob was re-read and matches 8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c.
- No Backend source, schema, migration, database, central protocol, PR, deployment or release was modified.
- No tests or CI were run.
