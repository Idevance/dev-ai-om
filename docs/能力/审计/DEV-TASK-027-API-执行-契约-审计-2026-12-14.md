# DEV-TASK-027 API / Execution Contract Reconciliation — 2026-12-14

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-14
- AI-PM source baseline: [44bd2be64838032f409708d817d80c7959c0ded3](https://github.com/Idevance/ai-pm/commit/44bd2be64838032f409708d817d80c7959c0ded3)
- Frontend source baseline observed: [26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c](https://github.com/Idevance/ai-pm-frontend/commit/26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c)
- Coordination repository baseline: [af90d8748cf463b623e471f94f840c8a8a137dfc](https://github.com/Idevance/dev-ai-om/commit/af90d8748cf463b623e471f94f840c8a8a137dfc)
- Scope: read-only API, MCP, DTO, Run/Revision, RepoImport and Analysis Report contract trace. Documentation output only.
- Method: pinned-commit source inspection via GitHub file reads and code search. No tests executed; no source, database, migration, PR, branch, deployment or Task-state changes.
- Status: **Bounded contract tranche completed; high-priority execution-context mismatch and several lifecycle/contract gaps identified. Full SDK/frontend parity and independent review remain open.**

## 1. Executive summary

The current AI-PM implementation has several well-formed boundaries:
- REST Requirement / ADR decision endpoints use project visibility checks and a trusted interactive-human decision context.
- MCP's current document tools are Git-backed knowledge submission/proposal/confirm/veto tools, not Requirement Revision or ADR lifecycle APIs.
- RepoImport freezes the selected verified repository set at creation and records per-repository analysis attempts.
- Delivery Run creation pins a Task Revision ID, and repository baselines are separately snapshotted per Run.
- Analysis Report closure has an explicit interactive-human gate and project/report ownership checks.

However, the pinned implementation also has the following material mismatches:
1. **Run Revision pin is not honored by the Run context reader.** A Run stores `task_revision_id`, but `get_run_context_with_injection` reads the live Task row and live acceptance-criterion rows rather than the Run's pinned Revision. A Task edit after Run creation can therefore change the context returned to an older Run.
2. **RepoImport cancellation can leave its Job active when a custom idempotency key was supplied.** Creation stores the caller's key, while cancellation looks up the inbound event using `import_id.to_string()`.
3. **Analysis Run has two write paths and incompatible terminal status vocabularies.** Normal orchestration uses `completed/failed`; RepoImport directly inserts `succeeded`. The table has no DB CHECK or trigger normalizing this.
4. **Requirement and ADR decision concurrency tokens are optional at the REST/service boundary.** The documented dual-token CAS is not enforced when callers omit both optional fields.
5. **Requirement and ADR status transitions do not update Work Item status projections.** Task, Issue, Risk and Blocker have synchronization paths; Requirement and ADR do not in the inspected transition paths.
6. **Analysis Report is not directly versioned or linked to Analysis Run.** It is keyed idempotently by intake, borrows KB Revision as report body, and holds PC/ProjC source UUIDs without DB FKs. This is an architectural contract gap requiring an explicit decision, not automatically a defect.

## 2. Positive controls and confirmed boundaries

### 2.1 Requirement / ADR REST human-decision boundary

At the pinned source:
- Requirement confirm/reject and lifecycle governance handlers check project visibility and call the human-decision-context guard.
- ADR approval decision and deprecation handlers likewise check project visibility and require the human decision context.
- The domain services also enforce their human actor rules.

The current MCP tool registration includes Git-backed knowledge/document tools such as `pm_submit_document`, `pm_propose_document`, `pm_confirm_document_proposal` and `pm_veto_document_revision`. These do not represent a Requirement Revision confirm endpoint or an ADR approval endpoint. No dedicated Requirement/ADR formal decision MCP tool was found in the inspected tool registry. This preserves the distinction between submitting AI-produced material and a formal human decision.

### 2.2 RepoImport repository scope and attempt history

`POST /v1/pm/projects/{project_id}/imports` requires a non-empty `repository_ids` list. The application validates that every supplied repository is verified and belongs to the target Project, then freezes the set in `repo_import_source` and creates the first `repo_import_source_attempt` in the same transaction.

The detail reader returns the selected source set, the current attempt's facts, and the per-repository attempt history. Previous attempts are not overwritten by later attempts. This is a positive lifecycle boundary.

### 2.3 Task Revision and Run identity

`delivery.task_revision` stores immutable execution-contract snapshots; `delivery.task.current_task_revision_id` is the current pointer; `delivery.task_run.task_revision_id` pins the Revision at Run creation. Delivery Run creation reads the pointer after the caller has locked the Task row and fails closed if the pointer is NULL.

The Run also has a per-Run repository snapshot (`task_run_repository`) containing repository baseline and workspace metadata. This is distinct from the Task Revision and should remain separately modeled.

### 2.4 Analysis Report close gate

The Analysis Report REST surface is project-scoped. List/detail/close first resolve a visible Project. Close additionally calls `ensure_closable`, which requires an interactive human auth mode, then the application close path locks the report row and checks that it belongs to the supplied Project and is in `analyzed` state.

The close transaction handles PC/ProjC proposal disposition and KB draft rejection, then anchors the repository's analyzed commit. This is a real human closure gate; it must not be confused with AI analysis completion.

## 3. Confirmed findings

### F-API-01 — Run Revision pin is bypassed by execution-context reads

**Priority: Critical / execution correctness**

Evidence:
- `run_dispatch/port.rs::insert_task_run` stores the current `current_task_revision_id` into `task_run.task_revision_id`.
- `pm_write/task_revision.rs::snapshot_and_insert` freezes goal, scope, acceptance criteria and execution-contract data in `delivery.task_revision`.
- `run_context.rs::get_run_context_with_injection` verifies the Run lease, but then reads Task goal/constraints/deliverables from `delivery.task` and acceptance criteria from `delivery.task_acceptance_criterion`. The reader does not use the Run's `task_revision_id` to load the frozen snapshot.
- The Task Revision module itself documents that Run context should prefer the Run-pinned snapshot; this read path does not do so.

Impact:
A Task can be materially edited after a Run is created. When that older Run subsequently requests its context, the service can return the newer live Task content rather than the exact contract represented by its pinned Revision. Historical Run reproducibility and the meaning of `task_revision_id` are therefore not guaranteed by the current context read path.

Required follow-up:
1. Independently reproduce with Run R1 pinned to Revision r1, update the Task to r2, then read R1 context and compare every execution-contract field.
2. Trace all Run-context consumers, including MCP and Runner-facing adapters, to ensure no alternative reader has the same bypass.
3. After separate implementation authorization, make the Run-pinned Revision the source for execution-contract fields; keep explicitly live fields separate and labeled as live if they are intentionally dynamic.
4. Add regression coverage proving an old Run continues to receive r1 after the Task moves to r2.

No implementation is authorized by this audit.

### F-API-02 — RepoImport custom idempotency key breaks Job cancellation lookup

**Priority: High / lifecycle consistency**

Evidence:
- `project_import/lifecycle.rs::start_import` stores `req.idempotency_key` when supplied; only when absent does it use `import_id.to_string()`.
- `cancel_import` updates `integration.job` by finding the inbound event whose `idempotency_key = import_id.to_string()`.
- The Job is linked to the inbound event by `event_id`; it is not directly keyed by the caller's idempotency key.

Impact:
When a caller supplies a custom idempotency key, cancellation can set the Import and running Attempts to `cancelled` and release the initialization operation, while the corresponding Job update matches no event and leaves the Job non-cancelled. This produces inconsistent Import / Attempt / Job lifecycle state.

Required follow-up:
- Independently reproduce with a custom idempotency key and inspect Import, Attempt, inbound event and Job states after cancellation.
- A separately authorized fix should locate the Job through the Import's actual inbound event identity/payload relation, not assume the idempotency key equals the Import ID.
- Add tests for both custom and default idempotency keys.

### F-API-03 — Analysis Run has split writers and incompatible terminal status vocabularies

**Priority: High / domain contract integrity**

Evidence:
- Normal Analysis Run orchestration in `pm-ai/context.rs` owns queued/analyzing/completed/failed transitions.
- RepoImport proposal creation in `project_import/proposal.rs` directly inserts an `ai.analysis_run` row with status `succeeded`.
- The RepoImport row stores that Analysis Run ID; `ai.change_proposal.analysis_run_id` also points to the created Run.
- Existing architecture matrices identify the table as lacking a status CHECK, trigger or optimistic concurrency guard; the two writers do not share one lifecycle service.

Impact:
The same domain object has two producers and different terminal vocabulary. The normal orchestration's idempotent reuse logic recognizes `completed`, so the RepoImport `succeeded` row is outside that semantic path. This can produce inconsistent queries, metrics, retry logic and downstream status interpretation.

Required follow-up:
- Decide whether RepoImport's record is a true Analysis Run or a distinct import-proposal generation record.
- If it is a true Analysis Run, route creation/finalization through one lifecycle owner or a formally specified adapter mapping.
- Define and enforce one status vocabulary; add cross-writer compatibility tests.
- Do not infer that adding a CHECK alone resolves the two-writer ownership issue.

### F-API-04 — Requirement / ADR dual-token CAS is optional at the request boundary

**Priority: High / concurrency-contract mismatch**

Evidence:
- Requirement `ConfirmRevisionRequest` defines `expected_row_revision` and `expected_current_revision_id` as optional. The service checks each only when present; content hash validation remains separate.
- ADR `DecideApprovalRequest` similarly makes its two expected-state tokens optional and checks them only when supplied.
- Current callers can therefore reach the decision service without supplying the documented dual CAS tokens.

Impact:
The documented dual-token concurrency contract is not mandatory. Content-hash checks and approval-target checks remain useful safeguards, but they do not make the dual-token contract mandatory or equivalent.

Required follow-up:
- Decide whether dual CAS is mandatory for all formal decisions or whether omission is a deliberately supported compatibility mode.
- If mandatory, enforce presence at the API/service boundary and add omission/replay/stale-token tests.
- Do not describe the current behavior as unconditional dual-token CAS.

### F-API-05 — Requirement / ADR Work Item status projection is not synchronized

**Priority: Medium / derived read-model consistency**

Evidence:
- Task transitions call `on_task_transition` and synchronize Work Item status.
- Issue/Risk/Blocker transitions use `semantic_transition` to update Work Item status in the same transaction.
- Requirement lifecycle transitions update Requirement lifecycle state and audit, but no Work Item status synchronization was found.
- ADR proposed/under_review/accepted/rejected/deprecated/superseded writers update ADR state, but no Work Item status synchronization was found.
- `ensure_work_item` is idempotent registration and does not overwrite status on conflict.

Impact:
The `core.work_item` projection can remain at its creation-time semantic status after Requirement or ADR lifecycle changes. This affects cross-domain work queues and status summaries, not the domain object's own lifecycle authority.

Required follow-up:
- Confirm the desired Work Item projection semantics for each Requirement and ADR state.
- Add transactionally coupled synchronization and Timeline activity only after a separately authorized implementation task.
- Preserve the distinction: Work Item is a projection/registry, not the Requirement or ADR lifecycle authority.

### F-API-06 — Analysis Report has no direct Run identity or Report Revision

**Priority: Architecture decision required**

Evidence:
- `integration.repo_analysis_report` is created idempotently by `intake_id`.
- The report row has no `analysis_run_id`; the RepoImport model does have an Analysis Run ID, but that is a different pipeline.
- Report body is read through `kb_revision_id → kb.document_revision`; the Report row itself has no body or revision history.
- `kb_revision_id`, `pc_source_id` and `projc_source_id` are UUID references without database FKs; application logic resolves and uses them.
- The report is a one-row-per-intake lifecycle (`analyzing → analyzed → closed`, with failed/cancelled terminal vocabulary), not a revision chain.

Impact:
There are multiple analysis execution/reporting models: RepoImport → Analysis Run, intake-driven repository analysis → Analysis Report, and Task Run → delivery. Their relationships and version/revision semantics are not uniform.

Required follow-up:
- Resolve the existing architectural question: is `intake_id` the formal Analysis Report-to-execution link, or should a direct Run identity be introduced?
- Decide whether Report Revision is a real domain requirement or whether each new intake/report row is the intended history mechanism.
- Define cross-domain reference validation and retention semantics for KB/PC/ProjC anchors.
- Do not merge Report, Analysis Run and Task Run into a generic Run object without explicit authority/lifecycle analysis.

## 4. Event and transport boundary observations

- The generic Outbox runtime catalogue distinguishes event wire contracts from runtime handler availability. Events without a handler are intentionally disabled for production; this is a fail-closed posture, not evidence of an Outbox runtime failure.
- Requirement and ADR event families were found registered as disabled / without handlers in the inspected runtime catalogue. Their event payloads are not yet a fully active cross-service notification contract.
- Task Run lifecycle events are stored in `delivery.task_run_event` and exposed through a polling read endpoint; they are not the same mechanism as the transactional Outbox event catalogue.
- MCP's inspected tools expose Task execution operations and Git-backed knowledge/document operations. They do not expose Requirement Revision confirmation or ADR approval as formal MCP mutations.
- The current frontend repository HEAD was verified, but GitHub code search returned no indexed file results for the targeted Import / Analysis Report / Task Revision API queries. Therefore this report does **not** claim full frontend SDK/type parity or mismatch. That comparison remains open and must use direct repository file access in a later tranche.

## 5. REST / DTO boundary inventory

| Surface | Observed contract | Assessment |
|---|---|---|
| Requirement decision | Project visibility + human decision context; optional dual CAS tokens | Human gate positive; CAS mandatory-ness mismatch |
| ADR decision/deprecate | Project visibility + human decision context; optional dual CAS tokens | Human gate positive; CAS mandatory-ness mismatch |
| RepoImport start | Project visibility; non-empty explicit verified repository IDs; optional idempotency key | Explicit repository scope; custom-key cancellation defect |
| RepoImport detail | Import ID + Project ID; returns draft, Analysis Run ID, source set and attempt history | Good read aggregation; cross-entity Run link is application-level |
| Analysis Report list/detail | Project visibility; report ID scoped under Project | Project-scoped read boundary |
| Analysis Report close | Project visibility + interactive-human gate + report belongs to Project + analyzed-state check | Positive human closure gate |
| Task Revision history | Tenant-scoped Task lookup; returns Revision timeline and stale active Runs | Read projection is available |
| Run execution context | Lease token + generation verified; repositories read from Run snapshot; Task contract fields read from live Task | **Pinned Task Revision not consumed** |
| MCP formal Requirement/ADR decision | No dedicated formal decision tool found | REST remains formal decision entry |

## 6. Not established / limits

- No tests were executed in this tranche. Findings are source-level, not runtime reproductions.
- No live database state was read; no production row counts or actual orphan Job instances are claimed.
- No full frontend SDK/type compatibility comparison was completed; the frontend code search index returned no matching files.
- No complete OpenAPI-generated schema or client SDK export diff was performed.
- No complete Outbox payload-by-payload comparison was repeated here; the existing 2026-12-09 event payload matrix is pinned to an older AI-PM baseline and must not be treated as current HEAD evidence without refresh.
- Search absence is not proof of repository-wide nonexistence; negative tool-surface claims are limited to the inspected current MCP registry and code-search results.
- Existing older audit documents were not silently promoted to current source evidence. This tranche uses the exact AI-PM commit listed in the header.

## 7. Suggested disposition

1. Treat F-API-01 as the first critical correctness issue for independent review and a separate bounded fix proposal.
2. Treat F-API-02 as a high-priority RepoImport lifecycle consistency issue; independently reproduce before creating an implementation Task.
3. Resolve F-API-03 and F-API-06 as Analysis domain contract decisions before cross-repository contract design.
4. Record F-API-04 and F-API-05 as concrete API/projection gaps for independent review; do not repair under this audit Task.
5. Continue frontend SDK/API parity through direct file access and then refresh the Outbox producer/payload matrix at the current source baseline.
6. Keep DEV-TASK-027 **In Progress**. This report is not an independent review, Owner acceptance, implementation authorization, or a request to activate DEV-TASK-031 / DEV-TASK-036.

## 8. Evidence anchors

All source links below are pinned to AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`:
- [Run context reader](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/run_context.rs)
- [Task Revision snapshot writer](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/pm_write/task_revision.rs)
- [Delivery Run creation](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/run_dispatch/port.rs)
- [RepoImport lifecycle](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/project_import/lifecycle.rs)
- [RepoImport proposal / Analysis Run writer](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/project_import/proposal.rs)
- [RepoImport decision advancement](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/project_import/advance.rs)
- [Analysis Report lifecycle](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/analysis_report.rs)
- [Analysis Report REST adapter](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/apps/pm-api/src/analysis_reports.rs)
- [RepoImport REST adapter](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/apps/pm-api/src/pm_imports.rs)
- [Outbox runtime catalogue and append port](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-application/src/outbox.rs)
- [MCP tool registry](https://github.com/Idevance/ai-pm/blob/44bd2be64838032f409708d817d80c7959c0ded3/crates/pm-mcp/src/server.rs)

No implementation changes, tests, database writes, PR operations or Task status changes were performed.


## 9. Independent review reconciliation — 2026-12-14

Independent result: [DEV-REVIEW-015 API / execution contract review result](../../dev/reviews/DEV-REVIEW-015-dev-task-027-api-execution-contract-independent-review-result-2026-12-14.md), committed as `ac1a6dc511102560ff818d35a11c1758de665212`.

The independent reviewer inspected the pinned AI-PM and frontend source trees directly. Verdicts:
- F-API-01 through F-API-06: **PASS — audit findings confirmed at source level**.
- Positive human gates and MCP boundary: **PASS**.
- Frontend parity: **PASS for the bounded inspected surfaces** (the original audit's NOT VERIFIED gap is now resolved).
- Test coverage assessment: **PARTIAL**; test sources were inspected but not executed, as required by §42.
- No material source errors were found in the original audit.

### 9.1 Corrections and additions accepted

1. **F-API-01 severity remains Critical, but its disposition is refined.** The missing Run-pinned Task Revision read is already tracked as PA07-IMP-004 in the PA-07 implementation specification. Treat it as a pending planned read-side migration, not an undocumented accidental bypass. Do not create a duplicate design item. Runtime context drift remains NOT VERIFIED.
2. **F-API-02 is systematic for current UI-triggered imports.** Both inspected UI call sites always pass `crypto.randomUUID()`; therefore the custom-key cancellation defect affects every UI-triggered cancellation on this baseline, not merely callers that happen to customize an optional field. The cancellation lookup also lacks project/source scoping and a rows-affected check. Keep High priority; include these aspects in any separately authorized fix proposal. Runtime row-state behavior remains NOT VERIFIED.
3. **F-API-03 impact is narrower than a general retry failure.** The two status vocabularies and split writers are confirmed. However, the normal Analysis Run reuse lookup is keyed by `event_id`, and the RepoImport-created row belongs to a separate event; cross-pipeline retry interference is theoretical on the inspected paths. Record the immediate issue as status vocabulary / lifecycle ownership inconsistency.
4. **F-API-04 practical exposure is partially mitigated.** The current UI supplies `expected_row_revision` and mandatory content hash, but omits `expected_current_revision_id`. The backend still accepts omission of both optional CAS fields. Keep the finding as a documented contract mismatch; Owner must decide whether dual CAS is mandatory or a compatibility mode is intended.
5. **F-API-05 semantic mappings already exist.** Requirement and ADR mapping functions are present but are only used for creation-time registration. The missing piece is transition-path synchronization, not definition of the semantic vocabulary.
6. **F-API-06 has a concrete frontend expectation.** The frontend API comment states a one-analysis-run-to-one-report relationship, while the backend Report row has no `analysis_run_id`. Include that cross-repository expectation in the Analysis-domain decision.
7. **Frontend parity is now verified for the bounded surfaces**: Requirements, ADR decisions, RepoImport, Analysis Report, and the contracts package. No mismatch was found in those inspected mirrors. The package's generated OpenAPI clients cover audit/config/file platform services, not AI-PM REST DTOs; no full AI-PM generated SDK or complete Rust↔TypeScript compatibility matrix exists in the inspected frontend.

### 9.2 Updated disposition

- F-API-01: reference existing PA07-IMP-004; no duplicate design item.
- F-API-02: highest-priority implementation candidate, but requires a separately authorized Task and runtime reproduction in a disposable environment.
- F-API-03 / F-API-06: Owner-level Analysis-domain decisions before cross-repository contract design.
- F-API-04: Owner decision on mandatory dual CAS.
- F-API-05: bounded projection synchronization candidate, separate implementation authorization.
- Frontend parity: bounded tranche complete; automated cross-repository contract test coverage remains an engineering maintenance concern.

This independent review does not change source-level findings into runtime-proven facts. No tests or runtime reproductions were performed. DEV-TASK-027 remains In Progress / NOT READY to close; DEV-TASK-031 and DEV-TASK-036 remain inactive.
