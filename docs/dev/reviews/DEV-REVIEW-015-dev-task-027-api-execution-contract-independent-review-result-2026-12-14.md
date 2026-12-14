# DEV-REVIEW-015 (Result) — DEV-TASK-027 API / Execution Contract Reconciliation — Independent Review

- Date: 2026-12-14
- Review type: **Independent source-level review** of the 2026-12-14 audit tranche (DEV-REVIEW-015 §41)
- Status: **REVIEW RESULT — NOT TASK ACCEPTANCE — NO IMPLEMENTATION AUTHORIZATION**
- Audited document: [DEV-TASK-027 API / Execution Contract Reconciliation — 2026-12-14](../../capabilities/audits/DEV-TASK-027-API-EXECUTION-CONTRACT-AUDIT-2026-12-14.md)
- Review request: [DEV-REVIEW-015](DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md) §41 (scope) and §42 (authorization clarification)
- AI-PM source baseline: [`44bd2be64838032f409708d817d80c7959c0ded3`](https://github.com/Idevance/ai-pm/commit/44bd2be64838032f409708d817d80c7959c0ded3) (identical to `origin/master` HEAD of the local clone used for inspection)
- Frontend source baseline: [`26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`](https://github.com/Idevance/ai-pm-frontend/commit/26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c) (repo HEAD at clone time)
- Coordination repository: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om) `main` @ `43542fc0890683acde12d6d1ece5d658de1e8f7a` (request document revision containing §41/§42)
- Out of scope for this record: DEV-REVIEW-015 §40 (Requirement / Task responsibility identity audit) — a separate tranche, not covered here.

## 1. Independence declaration

This review was performed by a reviewer who is not the author of the audited document and who did not reuse the audit's conclusions as evidence. Every finding below was re-derived from the pinned source trees at the exact commits listed above. The original audit was consulted only (a) to determine the claims under test and (b) at the very end, to compare verdicts and identify errors, omissions, and overstatements.

## 2. Method and constraints

Per DEV-REVIEW-015 §42, this review is **static source inspection only**: no tests were executed, no database was created or queried, no service was started, no branch/PR/release operation was performed, and no DEV-TASK state was changed.

- Backend inspected from a detached read-only worktree of `Idevance/ai-pm` at `44bd2be64838032f409708d817d80c7959c0ded3` (`git worktree add --detach … 44bd2be6`; existing checkouts untouched).
- Frontend inspected from a fresh clone of `Idevance/ai-pm-frontend` whose HEAD is exactly `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` (`git ls-remote` confirmed before cloning).
- Blob SHAs of every evidence file were recomputed at the pinned commits (`git ls-tree`) and are listed in §4. File references are `path:line` at those blobs.
- Runtime-dependent scenarios (actual row states after cancel, actual context bytes returned to an old Run) are **NOT VERIFIED**; bounded disposable-environment reproduction plans are in §7, awaiting separate Owner authorization.

## 3. Verdict summary (DEV-REVIEW-015 §41 checks 1–10)

| # | Criterion | Verdict | Basis |
|---|---|---|---|
| 1 | F-API-01 Run Revision read bypass | **PASS (audit confirmed)** — source level; runtime reproduction NOT VERIFIED | §4.1 |
| 2 | F-API-02 RepoImport custom-key cancel gap | **PASS (audit confirmed)** — source level; runtime NOT VERIFIED; finding is stronger than audited | §4.2 |
| 3 | F-API-03 Analysis Run split writers/status vocab | **PASS (audit confirmed)** — source level; runtime NOT VERIFIED | §4.3 |
| 4 | F-API-04 Requirement/ADR dual CAS optional | **PASS (audit confirmed)** — source level, incl. static stale-sibling reasoning; runtime NOT VERIFIED | §4.4 |
| 5 | F-API-05 Requirement/ADR Work Item status not synced | **PASS (audit confirmed)** — source level | §4.5 |
| 6 | F-API-06 Analysis Report identity/revision gap | **PASS (audit confirmed as accurate architecture-gap description)** | §4.6 |
| 7 | Positive human gates (REST/MCP/report close) | **PASS** — all audit §2 positive controls re-verified against source | §5 |
| 8 | Frontend parity via direct file access | **PASS for the inspected surfaces** (author-side NOT VERIFIED now resolved by direct inspection; bounded scope) | §6 |
| 9 | Test coverage of claimed behaviors | **PARTIAL** — test sources inspected, none executed (§42 forbids execution); specific gaps listed | §8 |
| 10 | Corrections to the audit | No material source errors found; 6 omissions and 1 severity nuance recorded | §9 |

Overall recommendation: **DEV-TASK-027 remains NOT READY to close**; it stays In Progress. No activation of DEV-TASK-031 or DEV-TASK-036.

## 4. Finding-by-finding verification

### 4.1 F-API-01 — Run Revision pin is bypassed by execution-context reads → PASS (audit confirmed)

Claim under test: a Run stores `task_revision_id`, but `get_run_context_with_injection` reads live Task rows and live acceptance-criterion rows instead of the pinned Revision.

Independently verified at `44bd2be6`:

1. **Pin is written.** `crates/pm-application/src/run_dispatch/port.rs:29-50` (`insert_task_run`, blob `f3592cf7b91062b5c8112ae59094d2951896450e`): reads `current_task_revision_id` from the `FOR UPDATE`-locked Task row and stores it as `task_run.task_revision_id` in the INSERT. The in-code comment states the intent: after Run creation, substantive Task changes only produce new snapshots and must not retroactively rewrite this Run's execution basis.
2. **Snapshot content.** `crates/pm-application/src/pm_write/task_revision.rs` (`snapshot_and_insert`, blob `ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f`, lines 23-101): freezes `goal`, `scope` (= task constraints), `acceptance_criteria` (frozen row set of ordinal/text/verification_kind), and `execution_contract` (deliverables/task_type/git_branch/milestone_id/ai_role_version_id) into `delivery.task_revision`, advancing the pointer in the same transaction.
3. **Read bypasses the pin.** `crates/pm-application/src/run_context.rs` (`get_run_context_with_injection`, blob `756c5e1f953c169263e58d8c6f606ce625af76a5`): after `verify_lease` (line 389), the contract fields are read from live rows — Task fields (`title, task_type, status, revision, priority, goal, description, constraints, deliverables, git_branch`) from `delivery.task` (lines 404-412) and acceptance criteria from `delivery.task_acceptance_criterion` (lines 417-423). The Run's `task_revision_id` is never selected, referenced, or joined anywhere in the function. Only `repositories` come from the per-Run snapshot `delivery.task_run_repository` (lines 434-446), and `knowledge_refs` implement their own live-resolution-with-pinned-override semantics (lines 464-489).
4. **Single read funnel.** The `get_run_context` / `get_run_context_with` / `get_run_context_with_injection` chain is the only Run-contract reader; the MCP tool `pm_get_run_context` (`crates/pm-mcp/src/server.rs:537-552`, `crates/pm-mcp/src/tools.rs:745-751`) and the Runner (which documents its use of `pm_get_run_context` for workspace preparation, `apps/ai-pm-runner/src/mcp.rs:259`) both funnel into it. `ClaimOutcome` (`run_dispatch/claim.rs:17-29`) carries only lease identity fields, not contract fields. UI-facing revision read models (`task_revisions.rs`, `task_traceability.rs`) do read `delivery.task_revision` but are not execution-context paths.
5. **The gap is a tracked, planned item — not an undocumented accident.** `pm_write/task_revision.rs:22` explicitly defers the read side: "读侧消费（run_context 优先读 Run 固定的快照而非活任务行）归 PA07-IMP-004", and the PA-07 implementation spec (`docs/architecture/smark-pm-architecture-decisions/PA-07-developer-implementation-specification-v1.0.md:291`) lists PA07-IMP-004 as pending. Meanwhile the D2 contract spec (`docs/slice-d/ai-pm-slice-d2-mcp-context-v1.md` §4.2 mapping, v1.1 semantic declaration) originally defined `task.*` fields as live `delivery.task` reads, and PA07-IMP-004's implemented portions (Product execution gates `task_products.rs:244`, dependency-edge gate snapshots `run_dispatch/claim.rs:1024-1026`) do not include the Task-contract fields.

Consequence confirmed statically: once a Task edit produces revision r2 (live columns updated + new snapshot + pointer advance), an older Run R1 (pinned r1) that subsequently requests its context receives r2 content for goal/constraints/deliverables/acceptance criteria. The audit's impact statement is accurate.

Review addition (audit omission): see §9 O-2 — this is a pending tracked work item (PA07-IMP-004) layered on a D2 spec that deliberately specified live reads, which affects disposition framing.

**NOT VERIFIED (runtime):** the actual returned-bytes drift (R1 pinned r1 → edit to r2 → fetch R1 context) was not reproduced; see §7.1 for the bounded plan.

### 4.2 F-API-02 — RepoImport custom idempotency key breaks Job cancellation → PASS (audit confirmed; finding is stronger than audited)

Claim under test: `start_import` stores the caller's key when supplied; `cancel_import` looks up the inbound event by `import_id.to_string()`; the Job hangs non-cancelled.

Independently verified at `44bd2be6`:

1. **Creation stores the caller's key.** `crates/pm-application/src/project_import/lifecycle.rs:170-186` (blob `ee92e94225da287610e3ce1dd5bf7014e1b8b677`): the `integration.inbound_event` INSERT binds `req.idempotency_key.clone().unwrap_or_else(|| import_id.to_string())` (lines 178-182). The replay lookup (lines 100-122) correctly searches by `(project_id, source='repo_import', idempotency_key)`.
2. **Cancellation assumes the default key.** `cancel_import` (same file, lines 429-497) updates the Job via:
   ```sql
   UPDATE integration.job SET status = 'cancelled'
    WHERE event_id = (SELECT id FROM integration.inbound_event WHERE idempotency_key = $1)
   ```
   bound to `import_id.to_string()` (lines 488-494). With a caller-supplied key this subquery matches no row (0-row UPDATE, no `rows_affected` check, no error), leaving the Job non-cancelled while the Import and its running Attempt are set to `cancelled` and the initialization operation is released. The Job is indeed linked only by `event_id` (Job INSERT at lines 187-189).
3. **The failure mode is already documented in this codebase — and fixed elsewhere.** `lifecycle.rs:1016-1032` (`import_id_for_event`, used by the worker) carries the N-4 comment: resolving `import_id` from `idempotency_key` was a **measured defect on 2026-11-14** ("前端发的是随机 UUID … 2026-11-14 实测缺陷"), because the frontend sends a random UUID; the authoritative source is `payload->>'import_id'`. `cancel_import` was not included in that fix.
4. **Systematic for UI-triggered imports (audit omission, confirmed by direct frontend inspection at `26a0d913`).** `src/lib/import-analysis.ts:38-41` (`makeIdempotencyKey` = `crypto.randomUUID()`); both production call sites always pass a custom key: `src/views/project/command-center/components/InitializationCard.vue:163-176` and `src/views/project/settings/SettingsProjectRepositoriesView.vue:529-534`. The API layer makes the key optional (`src/api/imports.ts:13-28`), but no UI path omits it. Therefore every UI-initiated import stores a non-default key, and every UI-initiated cancellation leaves its `integration.job` row non-cancelled.
5. **Additional bounded risk (audit omission).** The cancel subquery has no `project_id`/`source` filter, while the unique constraint is only `UNIQUE (project_id, source, idempotency_key)` (`migrations/0001_baseline.sql:4970`). A key crafted to equal another import's id (or colliding across projects) could cause the cancel UPDATE to match a different/extra event and cancel an unrelated Job. Not reproduced; classified as a schema-level defense-in-depth gap.

**NOT VERIFIED (runtime):** actual Import/Attempt/inbound_event/Job states after cancel with a custom key; control case with the default key. Static reasoning is complete; see §7.2 for the bounded plan. Note `apps/pm-api/tests/import_contract.rs` contains an N-4 replay test (line 163) and a cancel/termination test (lines 283-300) — but the cancel test starts the import **without** a custom key, so the defective path has no test coverage (§8).

### 4.3 F-API-03 — Analysis Run has split writers and incompatible terminal vocabularies → PASS (audit confirmed)

Claim under test: `pm-ai` orchestration uses queued/analyzing/completed/failed; RepoImport inserts `succeeded` directly; no DB CHECK/trigger; reuse logic only recognizes `completed`.

Independently verified at `44bd2be6`:

1. **Orchestration writer.** `crates/pm-ai/src/context.rs` (blob `7ac03f8079e89015ee379bb618a2639fb347fcd5`): INSERT with `'analyzing'` (lines 153-160), adopt/reuse of open `queued|analyzing` rows (lines 79-91), terminal `'completed'` (lines 291-293) and `'failed'` (lines 312-314). The reuse logic treats the latest run by `event_id`: `completed` → `AlreadyDone`; `queued|analyzing` (not finished) → adopt; **anything else — including `succeeded` — falls through to insert a new row** (lines 79-93). The audit's claim that a RepoImport `succeeded` row is outside the reuse semantics is exactly right.
2. **RepoImport writer.** `crates/pm-application/src/project_import/proposal.rs:311-322` (blob `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb`): direct `INSERT INTO ai.analysis_run … VALUES (…, 'succeeded', …, now(), …)` with `policy_version=1`, `config_snapshot='{}'`, `result={"import_id": …}`. `ai.change_proposal.analysis_run_id` references it (lines 336-342); `integration.repo_import.analysis_run_id` is read by `advance.rs:10-21`.
3. **Schema guards.** `migrations/0001_baseline.sql:675-692`: `ai.analysis_run.status text DEFAULT 'queued' NOT NULL` — no CHECK, no trigger; the only constraints are the PK and `UNIQUE (project_id, id)` (lines 3566-3578). No later migration adds one.
4. **Review addition (audit omission): the `succeeded` vocabulary is the `delivery.task_run` vocabulary.** `succeeded` is a legitimate terminal status for `delivery.task_run` (e.g., `acceptance_overview.rs:254`, `execution_read.rs:186,232,251`, `workspace_reclamation.rs:55,87,185` use `succeeded/failed/timed_out/cancelled`). The RepoImport writer apparently borrowed the Run-table idiom for the Analysis-Run table, which supports the audit's interpretation (two vocabularies colliding in one table) and the "decide whether this is a true Analysis Run or a distinct proposal-generation record" question.
5. **Interference scope is narrower than "retry logic breakage" (nuance, not contradiction).** The reuse lookup keys by `event_id`; the RepoImport-inserted Run belongs to the import's own inbound event, which the AI-analysis orchestrator does not consume. No production query against `ai.analysis_run` filters on `'succeeded'` (grep across `crates/`, `apps/`). The practical impact today is vocabulary/query/metrics inconsistency and lost normalization guarantees, as the audit states — cross-pipeline retry interference is theoretical.

**NOT VERIFIED (runtime):** no row states inspected (no database access). Static evidence is sufficient for the finding as written.

### 4.4 F-API-04 — Requirement/ADR dual-token CAS is optional at the boundary → PASS (audit confirmed)

Claim under test: `expected_row_revision` / `expected_current_revision_id` are optional on both Requirement confirm and ADR decide; the service checks each only when present.

Independently verified at `44bd2be6`:

1. **Requirement DTO.** `crates/pm-application/src/requirement.rs:156-163` (blob `57cf279321673cc5133e06515795cdd4a616a665`): `ConfirmRevisionRequest { expected_content_hash: String (required), expected_current_revision_id: Option<Uuid> #[serde(default)], expected_row_revision: Option<i64> #[serde(default)] }`. Service `confirm_revision` (lines 805-876): each CAS token is checked only under `if let Some(expected)` (lines 831-843); `expected_content_hash` is mandatory (empty → `Validation`, lines 813-817; mismatch → `Conflict`, lines 862-866). REST handler `apps/pm-api/src/pm_requirements.rs:161-186` (blob `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6`) adds visibility + `require_human_decision_context` but no CAS enforcement — the body is passed through.
2. **ADR DTO.** `crates/pm-application/src/design/mod.rs:345-356` (blob `281079862a7108c47e72648385dd17cadb13bc9d`): `DecideApprovalRequest` marks both tokens `Option` + `#[serde(default)]`. `design/approval.rs:437-456` (blob `dfaf1aef4828511a90db9dd90a075bf3dfc817e6`): both checked only when supplied; the content-hash check against the approval row's `target_hash` is unconditional (lines 452-456).
3. **Static stale-sibling reasoning (audit's implied impact, made explicit).** In `confirm_revision`, the only guard against a stale sibling pending revision superseding a newer approved revision is the optional `expected_current_revision_id` token: the flow supersedes all other `approved` revisions (lines 848-856) and requires the target revision to be `pending_confirmation` with a matching content hash. A second pending revision based on the pre-confirm state can therefore be confirmed after the first one without any base/current conflict if callers omit the optional tokens. This is source-level reasoning, not runtime reproduction.
4. **Practical exposure is narrower than "callers can bypass" (nuance, supports the audit's own follow-up question).** The shipped UI sends `expected_content_hash` + `expected_row_revision` (but not `expected_current_revision_id`) — `src/views/project/requirements/RequirementsView.vue:310-317` at `26a0d913`. The frontend API mirror documents and mirrors the optionality verbatim (`src/api/requirements.ts:7-9, 169-171`; `src/api/designs.ts:525-526`). Whether omission is a deliberately supported compatibility mode is exactly the open decision the audit defers; the dual-token design source (`requirement.rs:18-21`, citing I1 §7 / DEF-03) presents the tokens as the concurrency contract, so the mismatch framing is fair. Severity "High" is defensible as a contract-integrity issue; practical immediate risk is partially mitigated by the mandatory content-hash check and current UI behavior.

**NOT VERIFIED (runtime):** the stale-sibling supersession scenario (§7.3) and any test execution (§42 forbids execution). Test sources show both omission (`apps/pm-api/tests/requirement_projection.rs:266-277` passes `None/None` tokens and reaches the unbound-revision check, i.e., past the CAS) and token-present paths (`apps/pm-api/tests/pm_requirement.rs:264,281`); no dedicated test asserts the omitted-tokens happy path or the stale-sibling ordering (§8).

### 4.5 F-API-05 — Requirement/ADR Work Item status projection not synchronized → PASS (audit confirmed)

Claim under test: Task and Issue/Risk/Blocker transitions synchronize `core.work_item.status`; Requirement and ADR transitions do not.

Independently verified at `44bd2be6`:

1. **Exactly two Work Item status synchronizers exist.** Grep for `UPDATE core.work_item` across production code yields only: `crates/pm-application/src/work_item.rs:453` (inside `on_task_transition`, called from `command_executor/transition.rs`) and `crates/pm-application/src/issue_risk.rs:568` (inside `semantic_transition`, called at `issue_risk.rs:181,324,464`).
2. **ensure_work_item does not overwrite status on conflict.** `work_item.rs:150-186`: `ON CONFLICT (tenant_id, target_type, target_id) DO UPDATE SET title = EXCLUDED.title, updated_at = now()` — status is only set on INSERT. The audit's characterization is exact.
3. **Requirement writers have no sync.** `requirement.rs` contains exactly one Work Item touchpoint — creation-time `ensure_work_item` with `requirement_status_semantic("active")` (lines 521-535). The lifecycle vocabulary exists (`work_item.rs:67-74`: `active→open`, `withdrawn→cancelled`, `archived→archived`) but `requirement_status_semantic` is invoked **only** with the hardcoded `"active"` (also `pm_write/task.rs:769`); confirm/reject/withdraw/archive transitions never touch the Work Item.
4. **ADR writers have no sync.** `design/adr.rs` touches Work Item only at creation (`ensure_work_item` with `adr_status_semantic("proposed")`, lines 235-249). The status writers — `under_review` (line 378), `superseded` (line 631), `deprecated` (line 683, in `deprecate_adr`) — and the approval decision path in `design/approval.rs` contain no Work Item reference.
5. The audit's impact statement (projection can remain at creation-time status; affects cross-domain queues/summaries; Work Item remains a projection, not lifecycle authority) is accurate, including the Medium severity.

**NOT VERIFIED (runtime):** none required beyond row state; the finding is fully derivable from source.

### 4.6 F-API-06 — Analysis Report has no Run identity or Report Revision → PASS (audit confirmed as an accurate architecture-gap description)

Independently verified at `44bd2be6`:

1. `migrations/0023_repo_analysis_report.sql:16-35`: `UNIQUE (intake_id)`; columns `kb_revision_id uuid`, `pc_source_id uuid` with no REFERENCES; `status … CHECK (status IN ('analyzing','analyzed','closed','failed','cancelled'))`; no `analysis_run_id`, no body/revision columns. `migrations/0026_projc_formal_chain.sql:230-232` adds `projc_source_id uuid` without FK; `0024_analysis_report_run_mode.sql` adds `run_mode`/`since_commit`. The row does have real FKs for tenant/project/repository — consistent with (and not contradicting) the audit's wording.
2. `crates/pm-application/src/analysis_report.rs` (blob `dc66277c4f93036541b24c7b9a18f58629359a2e`): creation with `ON CONFLICT (intake_id) DO NOTHING` (lines 204-235); report body read through `kb_revision_id → kb.document_revision` (line 503 and module doc lines 10-16); the module doc confirms the linkage model is `intake_id → integration.intake_task`, not a Run identity.
3. The distinct pipelines (RepoImport → Analysis Run with `'succeeded'`; intake-driven analysis → Analysis Report; Task Run → delivery) are real, as described.
4. Review addition (audit omission): the frontend already encodes a 1:1 identity assumption — `src/api/analysis-reports.ts:4` at `26a0d913` says "一次分析运行 = 一份报告" (one analysis run = one report) — while the backend row carries no run identity. This is a concrete cross-repository contract expectation that the pending architecture decision must reconcile.

**NOT VERIFIED (runtime):** not applicable; the finding is a schema/architecture description, fully source-derivable.

## 5. Positive controls re-verified (§41 check 7)

All audit §2 positive-control claims were independently confirmed at the pinned baselines:

- **Requirement/ADR human gates**: `pm_requirements.rs` confirm/reject handlers call `require_requirement_visible` + `require_human_decision_context` (e.g., lines 166-168, 195-197); the service additionally enforces `require_human` and owning-Team governance authorization (`requirement.rs:828`, `832-835` via `approver::ensure_governance_authorized`). ADR decide similarly resolves project visibility and a human decision context in `apps/pm-api/src/pm_designs.rs` (blob `b2200812ab57db6639b8ada1d3ae724640cebbaa`).
- **MCP registry**: exactly 26 `#[tool(name=…)]` registrations in `crates/pm-mcp/src/server.rs` (blob `71763a8e27996a7a8ce056fae340878a85669f2a`, lines 74-581), enumerated independently. No Requirement Revision confirm and no ADR approve/deprecate tool exists; `pm_confirm_document_proposal` / `pm_veto_document_revision` are Git-backed knowledge-document tools, correctly kept distinct by the audit.
- **RepoImport scope freeze**: verified repositories + non-empty list enforced (`lifecycle.rs:70-98`); `repo_import_source` + first `repo_import_source_attempt` inserted in the same transaction (`lifecycle.rs:227-247`).
- **Analysis Report close gate**: REST project scoping plus `ensure_closable` requiring `auth_mode == "interactive"` (`analysis_report.rs:1131-1140`); close transaction takes `FOR UPDATE` on the report row scoped by `(id, project, tenant-derived)` and requires `status = 'analyzed'` (`analysis_report.rs:815-837`).
- **Outbox posture**: 37 `EventSpec` entries in `crates/pm-application/src/outbox.rs` (blob `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e`); Requirement and design/ADR families are registered with `has_handler: false` + `enabled_by_default: false` and producers marked "留位" (placeholder) — the fail-closed reading in audit §4 is correct.

## 6. Frontend API/DTO/SDK types — direct inspection (§41 check 8)

The audit explicitly left this NOT VERIFIED (code-search index returned nothing). This review performed **direct file inspection** of the frontend at `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`. Result: **PASS for the inspected surfaces** — no parity defect found; scope bounded to the surfaces listed below.

| Backend contract | Frontend mirror | Result |
|---|---|---|
| `ConfirmRevisionRequest` (hash required; 2 optional CAS tokens) | `src/api/requirements.ts:169-171` + doc lines 7-9 | Exact mirror incl. optionality; UI sends hash + `expected_row_revision` (`RequirementsView.vue:310-317`) |
| `DecideApprovalRequest` (optional tokens) | `src/api/designs.ts:525-526` | Exact mirror |
| `POST /imports` (`repository_ids` required; `idempotency_key` optional) | `src/api/imports.ts:13-28` | Exact mirror; UI always supplies `crypto.randomUUID()` (`src/lib/import-analysis.ts:38-41`; both call sites) |
| `repo_import` read model (incl. `analysis_run_id`) | `src/api/types.ts:290-335` (`ProjectImport`, `ImportListItem`, `ProposedImport`) | Exact mirror incl. `analysis_run_id` |
| `repo_analysis_report` + 0024/0026 columns (no run identity) | `src/api/analysis-reports.ts:1-58` | Exact mirror (`run_mode`, `since_commit`, `projc_source_id`, status CHECK vocabulary); no `analysis_run_id` — matches backend absence; adds frontend-only 1:1 run/report comment (§4.6.4) |
| `@digua/contracts` package | `packages/contracts/src/index.ts` | Exports generated `error-codes` / `permissions` (codegen from YAML) + handwritten zh-CN messages. Its `sdk/` directory contains generated OpenAPI clients **for the audit/config/file platform services only** — not an AI-PM REST DTO SDK. No AI-PM OpenAPI generator exists in frontend `package.json` dependencies. |
| Run execution contract | n/a | Not mirrored (executor-side contract; Runner consumes via MCP `pm_get_run_context`) |

Bounded limitation: the parity check covers the audit-tranche surfaces (imports, analysis reports, requirements, designs, contracts package). It does not constitute a full Rust↔TypeScript compatibility matrix, and it found no automated field-level contract tests — `src/api/requirements.test.ts` and similar are adapter unit tests only (consistent with DEV-REVIEW-015 §18.6's bounded expectation).

## 7. NOT VERIFIED items — bounded reproduction plans (await separate Owner authorization)

Per §42, the following runtime reproductions were **not** performed. Each plan uses a disposable PostgreSQL instance only, no shared/dev/prod database, and no source changes.

1. **F-API-01 context drift.** Seed project → Task T with snapshot r1 → create Run R1 via the normal `insert_task_run` path → edit T (goal/constraints/criteria) producing r2 → call MCP `pm_get_run_context` with R1's lease → diff `task.goal/constraints/deliverables` and `acceptance_criteria[]` against r1 vs r2 snapshots. Record before/after row states of `delivery.task_revision`, `delivery.task`, `delivery.task_acceptance_criterion`.
2. **F-API-02 cancel-key mismatch + control.** (a) `start_import` with `idempotency_key="custom-<uuid>"` → wait for queued Job → `cancel_import` → assert `integration.repo_import.status='cancelled'` while `integration.job.status` remains non-cancelled and `inbound_event.idempotency_key = 'custom-<uuid>'`. (b) Control: same flow without `idempotency_key` → Job becomes `cancelled`. (c) Optional negative probe: import with `idempotency_key` equal to a second import's id string → cancel first import → observe whether the second import's Job is affected.
3. **F-API-04 stale-sibling supersession.** Create requirement R, submit revision A (base = current), confirm A, submit revision B from the stale base, confirm B with only `expected_content_hash` → observe whether B supersedes A. Repeat with `expected_current_revision_id` = A → expect 409.
4. **F-API-03 vocabulary collision.** Insert both writer shapes on one disposable DB and run the pm-ai reuse query against a `'succeeded'` row to observe the fall-through-to-new-row branch.

## 8. Test-coverage assessment (§41 check 9; test sources inspected, not executed)

- F-API-01: `crates/pm-application/tests/run_context.rs` and `tests/task_revision.rs` provide positive pinning/lease coverage; **no test drives context-after-revision-change for an old Run**.
- F-API-02: `apps/pm-api/tests/import_contract.rs` has an N-4 custom-key **replay** test (line 163) and a cancel test (lines 283-300) that starts **without** a custom key; **no custom-key cancel test exists**.
- F-API-03: no test covers the two-writer vocabulary intersection; the pm-ai reuse fall-through for unknown statuses is untested.
- F-API-04: `requirement_projection.rs:266-277` exercises `None/None` tokens reaching the unbound-revision guard (soft evidence that omission is accepted upstream of CAS); `pm_requirement.rs:264,281` exercise token-present paths; **no stale-sibling ordering test**.
- F-API-05/06: no Work Item projection tests for Requirement/ADR transitions; report identity semantics untested.

All statements above concern test **source presence**; no test was executed (§42).

## 9. Corrections to the original audit

### 9.1 Material source errors

None found. Every audited claim re-verified in §4-§5 matched the pinned source. Cross-references to earlier audits inside F-API-03 ("existing architecture matrices identify the table as lacking a status CHECK…") were not re-verified here — they cite prior documents, not the pinned source, and do not affect the finding.

### 9.2 Omissions (evidence the audit should have included)

- **O-1 (F-API-02, strengthens severity):** the UI always supplies a custom key (`crypto.randomUUID()`), so the defect is systematic for UI-triggered imports, not a corner case. The in-code N-4 comment (`lifecycle.rs:1021-1024`) records the same bug class as a measured 2026-11-14 defect fixed only for `import_id_for_event`; `cancel_import` is the surviving instance. The cancel subquery additionally lacks project/source scoping and any rows-affected check (§4.2.5).
- **O-2 (F-API-01, affects disposition framing):** the read-side consumption is a tracked pending work item — `task_revision.rs:22` defers it to PA07-IMP-004, and the D2 v1.1 spec deliberately specified live `task.*` reads before PA-07 introduced Revisions. The correct characterization is "planned PA07-IMP-004 read-side migration not yet implemented," which strengthens reproducibility expectations but softens "undocumented bypass." The finding stands as written; the follow-up should reference the existing work item rather than open a new design.
- **O-3 (F-API-03, interpretation support):** `'succeeded'` is the `delivery.task_run` terminal vocabulary — evidence the RepoImport writer borrowed the wrong table's idiom; and the reuse interference is theoretical because reuse is keyed by `event_id` (§4.3.4-5).
- **O-4 (F-API-04, real-world exposure):** the shipped UI sends `expected_row_revision` (not `expected_current_revision_id`), and the frontend mirrors/documents the optionality verbatim — material to the "compatibility mode?" decision (§4.4.4).
- **O-5 (F-API-05, implementation hint):** the semantic mapping functions (`requirement_status_semantic`, `adr_status_semantic`) already exist but are invoked only with hardcoded creation states — the vocabulary is designed; only transition-path wiring is missing (§4.5.3).
- **O-6 (F-API-06, cross-repo evidence):** the frontend asserts a 1:1 report↔run identity in its API doc comment while the backend has no run identity — an existing, unstated contract expectation the architecture decision must address (§4.6.4).
- **O-7 (frontend parity):** the audit's declared gap is now resolved by direct inspection (§6); the audit should incorporate the `@digua/contracts` nuance (generated OpenAPI clients for audit/config/file platform services exist in the package, though none for AI-PM).

### 9.3 Overstatement assessment

- F-API-01 "Critical": defensible — the pinned-revision guarantee is documented in-code (`port.rs:29-31`) and violated by the only execution-context read path; note O-2 for framing.
- F-API-02 "High": defensible and, given O-1, arguably understated for the UI path (every UI cancel leaves an orphan Job row; Impact section should say "systematic for UI-triggered imports").
- F-API-03 "High": defensible as a domain-contract integrity issue; immediate cross-pipeline breakage is theoretical (§4.3.5).
- F-API-04 "High": defensible as a documented-contract mismatch; immediate practical risk is partially mitigated by the mandatory content-hash check and current UI behavior (§4.4.4).
- F-API-05 "Medium", F-API-06 "Architecture decision required": both proportionate as written.

## 10. Disposition recommendations (no authorization granted)

1. F-API-01: attach to the pending PA07-IMP-004 work item as its execution-context deliverable; a separate bounded fix proposal remains subject to separate authorization.
2. F-API-02: highest-priority lifecycle fix candidate; scope must include the UI-always-custom-key reality, project/source scoping of the Job lookup, and custom+default-key test coverage. Implementation requires a separately authorized Task.
3. F-API-03 / F-API-06: Owner-level Analysis-domain contract decisions (true Analysis Run vs. proposal-generation record; intake-centric report identity vs. direct Run link; Report Revision or row-per-intake history), before any cross-repository contract design.
4. F-API-04: Owner decision on whether dual CAS is mandatory for formal decisions; if mandatory, enforce at the API/service boundary with omission/replay/stale-token tests.
5. F-API-05: record as a bounded projection-synchronization gap for a separately authorized implementation Task; preserve Work Item as projection, not lifecycle authority.
6. Frontend parity: incorporate §6 into DEV-TASK-027; no frontend change is required for the inspected surfaces; the missing automated Rust↔TS contract matrix remains a maintenance risk.

DEV-TASK-027 remains **In Progress / NOT READY to close**. This record does not accept the task, does not activate DEV-TASK-031 or DEV-TASK-036, and grants no source, migration, API, test, PR, merge, release, or deployment authorization. Runtime reproductions require separate explicit Owner authorization (§42).

## 11. Evidence anchors (exact blobs at the pinned commits)

Backend `Idevance/ai-pm` @ `44bd2be64838032f409708d817d80c7959c0ded3`:

| File | Blob SHA |
|---|---|
| crates/pm-application/src/run_context.rs | `756c5e1f953c169263e58d8c6f606ce625af76a5` |
| crates/pm-application/src/run_dispatch/port.rs | `f3592cf7b91062b5c8112ae59094d2951896450e` |
| crates/pm-application/src/run_dispatch/claim.rs | (read at worktree; ClaimOutcome lines 17-29) |
| crates/pm-application/src/pm_write/task_revision.rs | `ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f` |
| crates/pm-application/src/project_import/lifecycle.rs | `ee92e94225da287610e3ce1dd5bf7014e1b8b677` |
| crates/pm-application/src/project_import/proposal.rs | `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb` |
| crates/pm-ai/src/context.rs | `7ac03f8079e89015ee379bb618a2639fb347fcd5` |
| crates/pm-application/src/requirement.rs | `57cf279321673cc5133e06515795cdd4a616a665` |
| crates/pm-application/src/design/mod.rs | `281079862a7108c47e72648385dd17cadb13bc9d` |
| crates/pm-application/src/design/approval.rs | `dfaf1aef4828511a90db9dd90a075bf3dfc817e6` |
| crates/pm-application/src/design/adr.rs | `4a43884d2d69302024cf84506ac44bbf041dbf76` |
| crates/pm-application/src/work_item.rs | `659fb3d3feebc468220430ef4e3efb95ecbb2382` |
| crates/pm-application/src/issue_risk.rs | `4af405cc77468d414817e09a3b6cb9582ade0e80` |
| crates/pm-application/src/command_executor/transition.rs | `23c30d5104a73d65ee3c8f3e6165559b25cd15e7` |
| crates/pm-application/src/task_revisions.rs | `fca95b941e3c344a91bd662eb736858098187bf3` |
| crates/pm-application/src/analysis_report.rs | `dc66277c4f93036541b24c7b9a18f58629359a2e` |
| crates/pm-application/src/outbox.rs | `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e` |
| crates/pm-mcp/src/server.rs | `71763a8e27996a7a8ce056fae340878a85669f2a` |
| apps/pm-api/src/pm_requirements.rs | `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6` |
| apps/pm-api/src/pm_designs.rs | `b2200812ab57db6639b8ada1d3ae724640cebbaa` |
| migrations/0001_baseline.sql | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` |
| migrations/0023_repo_analysis_report.sql | `246a54bec2f2b51260c7bb99897ce08fd1b8ad4f` |
| migrations/0024_analysis_report_run_mode.sql | `7045184b1c6d178a56c33bc280baae1cc061da96` |
| migrations/0026_projc_formal_chain.sql | `b878e59aa8a8fd6f8f6f818ca7a2fced7c303851` |
| docs/architecture/…/PA-07-developer-implementation-specification-v1.0.md | `b81bb9d0799b71ea05aac9d259c445d9f982703d` |
| docs/slice-d/ai-pm-slice-d2-mcp-context-v1.md | (read at worktree; §4.2 mapping + v1.1 declaration) |

Frontend `Idevance/ai-pm-frontend` @ `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`:

| File | Blob SHA |
|---|---|
| src/api/requirements.ts | `9758010b9a21c8bfe6dae179f7ed905ef37b5a52` |
| src/api/designs.ts | `cb37212b86af656bc02482543646e701d9526c54` |
| src/api/imports.ts | `f48fc58802ccd82d0cc9443d41ca0aee56157fb8` |
| src/api/analysis-reports.ts | `574d706cd20ec1d26cdd07bc736aa409508e3f00` |
| src/api/types.ts | `433c7aa997401761407762008aad548fa9c31439` |
| src/lib/import-analysis.ts | `bc35bb37f3ef054e03cfad34af8ce0aeb69d9f1a` |
| src/views/project/requirements/RequirementsView.vue | `86ddf40e8e616a503aa4a44cf23bfd34b85b9cd9` |
| src/views/project/command-center/components/InitializationCard.vue | `b548ff1de695f822c92e8fde3c7dfdc23992d207` |
| src/views/project/settings/SettingsProjectRepositoriesView.vue | `604f8db3fafde847118d230ff385b1b063c4f62e` |
| packages/contracts/src/index.ts | `9d76a7e7d9b7c1ce6a72a9c0d55144dcd355bf6a` |

Test sources inspected (not executed): `crates/pm-application/tests/run_context.rs`, `crates/pm-application/tests/task_revision.rs`, `apps/pm-api/tests/import_contract.rs`, `apps/pm-api/tests/requirement_projection.rs`, `apps/pm-api/tests/pm_requirement.rs`.

---

No implementation, test execution, database, migration, API, branch, PR, merge, release, deployment, or DEV-TASK state change was performed by this review. The original audit's F-API-01…F-API-06 are independently confirmed at the pinned baselines; the frontend parity gap declared by the audit is closed by direct inspection in §6.
