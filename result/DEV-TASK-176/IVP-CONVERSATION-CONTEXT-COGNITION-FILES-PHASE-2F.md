# DEV-TASK-176 — Conversation, Context, Cognition, File and Document Processing extraction (Phase 2F)

- Date: 2026-12-27
- Status: PARTIAL — exact route inventory and selected handler/auth semantics
- Backend source HEAD: 05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Source tree: d921bcd3d26a71cc758bd1e843af254c222acc13

## 1. Source evidence

| Module | Blob |
|---|---|
| ai_conversations.rs | 9c0817dd579f2f81860b623c2b355b05b1dc1c99 |
| ai_context_items.rs | 179ba110c4ec0227c85822a20dd34f078cdd4be9 |
| pm_cognition.rs | 5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d |
| pm_interactions.rs | 0d4e7ac2b405b45e01f83997b822398db9bdf312 |
| files.rs | 9e35a4c50e813a0bcf365b035d09a28db35c29e6 |
| docproc.rs | b8e5106f3f8878cde2e0c73d448c01054ec45279 |
| feeds.rs | 7c22ac35744515a95f440a97772d1f6722302287 |
| human_consultations.rs | 75e950542853249b6d0280069666220b0a76aff1 |
| pm_discovery.rs | 164aca18dff66b88789eeeb644e9537f73e2f0d6 |

## 2. Exact route inventory

### 2.1 Project conversations and message interactions

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/projects/{project_id}/conversations | list_conversations_handler, create_conversation_handler |
| GET, POST | /v1/pm/projects/{project_id}/conversations/{conversation_id}/messages | list_messages_handler, append_message_handler |
| POST | /v1/pm/projects/{project_id}/conversations/{conversation_id}/handoff/undo | undo_handoff_handler |
| POST | /v1/pm/projects/{project_id}/conversations/{conversation_id}/messages/{message_id}/interaction | submit_interaction_handler |

### 2.2 Conversation context and interaction history

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/projects/{project_id}/conversations/{conversation_id}/context-items | list_context_items_handler, attach_context_items_handler |
| DELETE | /v1/pm/projects/{project_id}/conversations/{conversation_id}/context-items/{item_id} | remove_context_item_handler |
| PATCH | /v1/pm/projects/{project_id}/conversations/{conversation_id}/context-items/{item_id}/lifecycle | patch_context_item_lifecycle_handler |
| GET | /v1/pm/projects/{project_id}/conversations/{conversation_id}/interactions | list_conversation_interactions_handler |
| GET | /v1/pm/projects/{project_id}/context-candidates | list_context_candidates_handler |

### 2.3 Cognition

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/projects/{project_id}/cognition | overview |
| POST | /v1/pm/projects/{project_id}/cognition/runs | start_run |
| POST | /v1/pm/projects/{project_id}/cognition/items/{item_id}/decision | decide_item |
| GET | /v1/pm/projects/{project_id}/cognition/knowledge | knowledge |

### 2.4 Human consultation and interaction response

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/human-consultations | list_handler, create_handler |
| POST | /v1/pm/human-consultations/{id}/start | start_handler |
| POST | /v1/pm/human-consultations/{id}/decide | decide_handler |
| POST | /v1/pm/human-consultations/{id}/cancel | cancel_handler |
| POST | /v1/pm/human-consultations/{id}/supersede | supersede_handler |
| POST | /v1/pm/interactions/{interaction_id}/responses | submit_response |

### 2.5 File proxy

| Method | Path | Handler |
|---|---|---|
| POST | /v1/file/upload | upload_handler |
| GET | /v1/file/list | list_handler |
| POST | /v1/file/presign | presign_handler |
| GET, DELETE | /v1/file/{id} | download_handler, delete_handler |
| GET | /v1/file/{id}/info | info_handler |

### 2.6 Document processing

| Method | Path | Handler |
|---|---|---|
| POST, GET | /v1/document-processing/documents | upload_handler, list_documents_handler |
| GET | /v1/document-processing/documents/{document_id}/versions | list_versions_handler |
| POST | /v1/document-processing/documents/{document_id}/process | create_job_handler |
| GET | /v1/document-processing/jobs/{job_id} | job_handler |
| GET | /v1/document-processing/jobs/{job_id}/report | job_report_handler |
| POST | /v1/document-processing/jobs/{job_id}/cancel | cancel_job_handler |
| POST | /v1/document-processing/jobs/{job_id}/retry | retry_job_handler |
| GET | /v1/document-processing/artifacts/{artifact_id} | artifact_handler |
| POST | /v1/document-processing/compare | compare_handler |
| POST | /v1/document-processing/export | export_handler |

### 2.7 Feeds and work-item detail

| Method | Path | Handler |
|---|---|---|
| GET | /v1/pm/feeds/my | my_feed_handler |
| GET | /v1/pm/feeds/projects/{project_id} | project_feed_handler |
| GET | /v1/pm/feeds/products/{product_id} | product_feed_handler |
| POST | /v1/pm/feeds/read-state | mark_read_state_handler |
| POST | /v1/pm/feeds/mark-all-read | mark_all_read_handler |
| GET | /v1/pm/feeds/activities/{activity_id} | activity_detail_handler |
| GET | /v1/pm/work-items/{item_id} | work_item_detail_handler |
| GET | /v1/pm/work-items/{item_id}/execution-logs | execution_logs_handler |

### 2.8 Discovery

| Method | Path | Handler |
|---|---|---|
| GET, POST | /v1/pm/projects/{project_id}/discovery/sessions | list_handler, start_handler |
| GET | /v1/pm/projects/{project_id}/discovery/sessions/{session_id} | get_handler |
| POST | /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/status | status_handler |
| POST | /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/findings | add_finding_handler |
| POST | /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/findings/{finding_id}/verification | verification_handler |
| POST | /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/questions | add_question_handler |
| POST | /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/questions/{question_id}/answers | answer_handler |
| POST | /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/questions/{question_id}/defer | defer_handler |

## 3. Selected implementation semantics

### 3.1 Conversation

- Conversation routes call Project visibility checks before operations; tenant and principal IDs are server-derived from AuthedPrincipal.
- Create accepts optional title and context; missing title defaults to empty string; success is 201.
- Message append accepts content, content_type, mode and optional discovery_session_id. REST forces sender to user; metadata is not accepted by this route. Success is 201.
- Message pagination query supports before/after cursors and latest. latest=true reads newest limit rows by (created_at,id) descending then reverses to ascending; latest cannot be combined with before/after.
- Message interaction accepts action, optional reason, option_id and answer. New interaction result is 201; idempotent replay is 200. Terminal replay is idempotent; changing action conflicts; non-owner is concealed as 404.
- Handoff undo is documented as a 30-minute window operation that rolls back thread linkage and pauses an interview created by the upgrade.

### 3.2 Context items

- Context item routes require Project visibility and pass tenant, Project, principal and audit actor from server authentication.
- Listing defaults include_detached=false.
- Attach accepts a collection of object references with object_type/object_id and optional code, revision, version, content hash, row version, lifecycle, read_only and source. This is not an opaque free-form context blob.
- Lifecycle patch accepts lifecycle and optional unavailable_reason.
- Error mapping distinguishes NotFound, Validation (400), Forbidden (403), Conflict (409) and DB (500).
- The current provider exposes DELETE remove_context_item_handler. This is an implementation fact only; it must be reconciled against the accepted HCI-01 U-6 rule that Alpha has no explicit reference-removal capability and references persist once created. Do not silently assume this route is the same consumer contract or authorize its use in the HCI-01 UI. The route's exact behavior and compatibility scope require further extraction.
- Conversation interactions can also be listed through the context-items module.

### 3.3 Cognition

- Module contract says all reads and writes require Project membership; it explicitly prevents AI from confirming cognition items.
- Cognition overview returns recent runs (limit 20), latest run ID and items, active knowledge count and proposed item count.
- V1 manually starts a Run and synchronously derives cognition entries from existing structured facts (Project record and repository metadata); it does not claim LLM-generated analysis. Real model orchestration is deferred to worker work.
- Each cognition item is independently decided; decisions are not bound to Run completion. Confirmation writes Project knowledge and records decided_by/at; reject/defer/investigate preserve history.
- Decision route imports require_human_decision_context. Formal knowledge publication follows the existing knowledge-space pipeline; cognition module is not itself a general publication API.

### 3.4 Human consultation and interaction response

- Consultation create/list/start/decide/cancel/supersede enforce Project visibility; missing or cross-tenant consultation is concealed as 404.
- Decide, cancel and supersede require human decision context; API does not accept a caller-supplied decider identity. The authenticated principal is the decision maker.
- Create returns 201 with ID; start returns 204; decide returns 204.
- Interaction response body requires response_payload and idempotency_key. It resolves interaction → Project within caller tenant, checks Project visibility and human decision context, then calls application submit_interaction_response with server-derived responder principal and audit actor.
- Interaction route returns serialized application output; precise idempotency replay/status and conflict matrix remains to be extracted from application service.

### 3.5 File proxy

- User-facing /v1/file routes proxy to file-service; the internal service is not directly exposed to browser.
- Per-request service JWT is minted for caller tenant; tenant_id supplied by client is discarded, user_id is overwritten with authenticated principal ID.
- Cross-tenant token is rejected upstream by pm-api auth; v1 proxy assumes ct=false.
- Missing proxy/bootstrap config returns 503. Upstream auth/server/network/token errors map to 502; business NotFound maps 404; Conflict maps 409; rate limit maps 429; validation status is forwarded.
- Upload body limit is 100 MiB. Exact multipart DTO fields and all route-specific error cases remain to be extracted.

### 3.6 Document processing

- Upload body limit is 100 MiB.
- Optional Project scope is checked against server-side Project visibility. Unscoped documents are not tenant-wide: only uploader can read. Child resources are resolved along Artifact → Job → Version → Document → Project parent chain; invisible and nonexistent objects both return 404.
- Errors include unsupported format/magic mismatch/empty file (400), too large (413), encrypted/corrupt/archive bomb/state conflict (409), not found (404), storage unavailable/rejected (502), DB (500), and unconfigured storage (503).
- Routes cover document/version/job/report/artifact lifecycle, cancellation/retry, compare and export. Exact DTO, transition matrix and job idempotency semantics remain pending.

### 3.7 Feeds and discovery

- Feeds expose personal, Project and Product scopes, read-state mutations, activity detail and work-item/execution-log detail. Full query bounds, scope predicates and response DTOs remain pending.
- Discovery is Project-scoped. It exposes sessions, status, findings and verification, questions, answers and deferral. Exact state transition graph, actor permissions and error mapping remain pending.

## 4. IVP reconciliation implications

- Conversation and GoalChat are distinct route families in current implementation. Do not collapse legacy Conversation message endpoints into HCI-01 GoalDiscussion / SubjectDiscussion without an explicit approved mapping.
- Context-item attach, lifecycle and remove are separate operations. The provider currently has a DELETE route, but the accepted HCI-01 U-6 decision forbids assuming reference-removal capability; consumer contract and Alpha semantics must remain explicitly separated until reconciled.
- Cognition decision is a human-gated per-item operation and is separate from formal knowledge publication.
- Human consultation decision and interaction response require human decision context; caller identity is server-derived.
- File proxy is a user API façade over file-service, not a direct public file-service contract.
- Document processing has its own artifact/job visibility chain and error envelope; it should not be normalized into generic file endpoints.
- This report is implementation inventory only. No central IVP changes are proposed.

## 5. Remaining work

- Extract exact request/response DTO fields and all state/error/idempotency semantics for Conversation messages, Context lifecycle, Cognition decisions, consultation, interaction responses, feeds and discovery.
- Follow application/service/repository layers for transaction, locking, audit and outbox semantics.
- Inspect remaining modules not covered here, including team LLM/catalog, onboarding, skills/runner packages, imports, external commits, notification/supervision, and remaining collaboration modules.
- Reconcile route inventory against central IVP §§2/7/8 and existing MCP protocol; keep MCP tools separate from REST.
- Map frontend consumer API usage and generated contracts. No consumer contract may be inferred from provider route shape alone.
- No runtime probes, DB tests or CI were run.

## 6. Verification and boundaries

- All nine source files were fetched at pinned Backend HEAD; exact blob SHAs are recorded in §1.
- No Backend source, schema, migration, database, central IVP, PR, deployment or release was modified.
- No tests, runtime probes or CI were run.
