# DEV-TASK-176 — Peripheral Route DTO and Service Semantics Extraction (Phase 2H)

- Date: 2026-12-27
- Provider repository: `Idevance/ai-pm`
- Provider source ref: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Provider tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Task contract: `404af1c35afe1610641ee2d6eec68d3cc2bfc606`
- Central IVP baseline: `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`
- Scope: additional source inspection and evidence recording only.

## 1. Purpose and scope

Phase 2H deepens Phase 2G's partial handler census for six peripheral surfaces: Team LLM provider/catalog management, Project Imports, External Commit adoption, Device directory/bindings, Outbox operations, AI Team Execution Policies, and Issue/Risk/Blocker. It records concrete request shapes, response/status behavior, authorization ordering, and service-layer transaction/state semantics where directly visible.

This remains an implementation inventory, not an approved interface contract. No API behavior is changed or newly authorized. Unextracted response DTOs are explicitly marked rather than inferred.

## 2. Pinned source and blob evidence

All sources were fetched at provider ref `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.

### HTTP handlers
| File | Blob SHA |
|---|---|
| `apps/pm-api/src/team_llm.rs` | `cdeae2350cfb1da110dbff959c09c93e16abaadc` |
| `apps/pm-api/src/team_llm_catalog.rs` | `09bce9e4bd2502cdbd8ee0dd7b28798184354a23` |
| `apps/pm-api/src/pm_imports.rs` | `b65edf9898ea897659b03914e75cb7770214eaa3` |
| `apps/pm-api/src/pm_external_commits.rs` | `fcec0281299615760775b8c7e233a9a4ad422dbb` |
| `apps/pm-api/src/pm_devices.rs` | `2b1e80e10d0ffae6970bedf94d2a99cd3e1dfa5b` |
| `apps/pm-api/src/outbox_ops.rs` | `4052a212da9e688172228a363023bcf75553a77c` |
| `apps/pm-api/src/ai_team_policies.rs` | `80e37138d43ec5d8b9eefe5b6506c4ee83377066` |
| `apps/pm-api/src/issue_risk.rs` | `5f1210edd20ba5e6cb998329a6f6b005a9e3bc67` |

### Application services
| File | Blob SHA |
|---|---|
| `crates/pm-application/src/team_llm.rs` | `33d926104943f8b3672ef46709e5147541d4de6d` |
| `crates/pm-application/src/team_llm_catalog.rs` | `996c14e08926509ebd49fdf5e7e88eb28ddde4e3` |
| `crates/pm-application/src/project_import/mod.rs` | `cda293bed5cff01131f3d90263c64f70c65c40e7` |
| `crates/pm-application/src/project_import/lifecycle.rs` | `89605ac6b22d4abd31b62670bae6ba2b68bc3627` |
| `crates/pm-application/src/project_import/advance.rs` | `c721b52190f3795a4c1793b3609709db0c227dc5` |
| `crates/pm-application/src/project_import/proposal.rs` | `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb` |
| `crates/pm-application/src/external_commit.rs` | `bc689858f5a61a1653d5693ffc3dcf67d976aa77` |
| `crates/pm-application/src/devenv/binding.rs` | `d6761e8bd6a92a67d7fbd5672577c03fc27943cf` |
| `crates/pm-application/src/devenv/checks.rs` | `4930fc39fa17ecbaf43d7f4fce80e2da89a0d45a` |
| `crates/pm-application/src/outbox_ops.rs` | `9f5de86a825b6b0614d2633042801374adb30fcf` |
| `crates/pm-application/src/ai_team_policies.rs` | `5fc9556e46e2e5cc915f4d1e1c5c575ba5ea6331` |
| `crates/pm-application/src/issue_risk.rs` | `8c42a7782d39333e35f1a1094f515dbbcf2e329c` |

## 3. Team LLM provider and catalog

### 3.1 Provider request DTOs

`CreateTeamProviderRequest`:
- required: `name`, `provider_type`, `endpoint`;
- optional/defaulted: `configuration: Option<Value>`, `api_key: Option<String>`, `timeout_secs: Option<i32>`.
- Empty/missing API key creates a provider in `not_configured`; a supplied key can create it as configured.

`UpdateTeamProviderRequest`:
- `expected_revision: i64` (serde default 0);
- optional `name`, `provider_type`, `endpoint`, `configuration`, `timeout_secs`.

`ReplaceCredentialRequest`: `expected_revision` (default 0), required `api_key`.

`SetStatusRequest`: `expected_revision` (default 0), required `action`; allowed action vocabulary is `enable | disable | archive`.

Status/response:
- list: 200 `{items,total}`;
- create: 201 provider row;
- patch: 200 provider row;
- delete: 200 `{deleted:true}`;
- test, credential replacement and status action: 200 operation result/provider row.
- Errors: 404 not found; 403 forbidden; 400 validation; 409 status transition/referenced/CAS revision conflict; 503 missing secret-key configuration; 500 crypto/database. Most bodies are `{message}`; conflict and adapter-unavailable branches add stable `code`; revision conflict adds `actual_revision`.

Authorization:
- Team router first resolves Team existence/tenant anchor; cross-tenant Team is hidden as 404.
- Management handlers require Team Owner (the source uses the authenticated Team-owner `is_admin` fact); Project Admin/Member is not a substitute.
- Project AI-model policy is a separate route/guard: Project tenant boundary 404, trusted interactive human 403, then Project Manager/owning-Team Owner rule. Tenant admin flag alone does not bypass it.

### 3.2 Model catalog DTOs

`CreateModelRequest`: required `provider_id`, `model_id`, `display_name`; default empty `capabilities: Vec<String>`; optional `context_window: Option<i32>`.

`UpdateModelRequest`: required `expected_revision`; optional `display_name`, `capabilities`, nested optional `context_window: Option<Option<i32>>` (distinguishes omission from explicit null), and `enabled`.

`AuthorizationItem`: `model_id`, `action` (`grant | revoke`).

`PolicyItem`: `role_key`, `model_id: Option<Uuid>` (None deletes a role row/restores inheritance; deleting the `general` row can result in a terminal explicit Configuration Error), optional `expected_revision`.

All catalog list/create/update/authorization/policy handlers require interactive Team Owner. Model list query supports optional `provider_id` and `q`; `q` is case-insensitive in-memory substring matching on `display_name` or `model_id`. Exact per-handler response bodies, status codes and every CAS/error branch remain to be completed.

## 4. Project Imports

### 4.1 Request and response surface

`POST /v1/pm/projects/{project_id}/imports` accepts optional JSON body with:
- `repository_ids: Vec<Uuid>` (default empty but handler rejects empty);
- `idempotency_key: Option<String>`.

The application `StartImportRequest` carries those same two fields. Selected repository IDs are frozen at import creation; they are not implicitly expanded to every verified Project repository. Every selected repository must be a verified repository belonging to the Project. The idempotency key is passed through to `integration.inbound_event.idempotency_key`.

`POST .../{import_id}/cancel` accepts an optional body with optional `reason`. The HTTP handler does not require a reason at the boundary; service/state validation determines allowed transition.

Observed status/response:
- list 200 `{items,total}`;
- start 202 with service outcome; missing body or empty `repository_ids` returns 422 `{error:"repository_ids_required"}`;
- detail 200 import detail;
- cancel 200 `{status:"cancelled"}`;
- terminate 200 `{status:"cancelled",terminated:true}`;
- proposals 200 proposal collection;
- apply 200 proposed result; already-applied is 200 `{outcome:"already_applied"}`.

Import errors use a legacy `{error: machine_code}` family, not the shared `{message}` envelope. The complete enum-to-status mapping is not reproduced here.

### 4.2 Service state and side effects

- Start validates non-empty selected repository IDs and verified Project ownership.
- Idempotency lookup is scoped to Project + `source='repo_import'` + key.
- The service locks the Project row `FOR UPDATE` before creating the import/event/job/run-associated records and writes audit evidence.
- Apply creates proposal rows; it does not write `delivery.*` authoritative objects directly.
- Proposal advancement observes all proposal statuses: veto causes import rejection; all executed causes applied and Project status restoration; failed proposal outcomes leave the import in proposed/partial-error handling.
- The separate human approval/decision chain executes the actual proposal commands.
- Import state transition and full locking/error matrix still require a dedicated pass across all lifecycle functions.

## 5. External Commit adoption

### 5.1 Request DTOs

- Discover body: optional `repository_id: Option<Uuid>`.
- List query: optional `status: Option<String>`.
- Clarification answer: required `answer: String`.
- Adoption decision: required `decision: String`, optional `note: Option<String>`.

### 5.2 Handler behavior and limits

- Discover 200 outcome; list 200 `{items,total}`; detail 200 `{commit,clarifications,repository_name}`; analyze 200 outcome; answer/decision/close 200 outcome; diff 200 `{diff,truncated,commit_sha}`.
- Error responses use shared `{message}` envelope and stable application error codes where supplied; visibility failure is 404, infrastructure visibility-check failure is 500.
- Project visibility is checked before discovery/list. ID-level operations resolve commit → Project and enforce Project visibility.
- Clarification answer, adoption decision and close require `require_human_decision_context`; AI analysis is user-triggered but its result remains draft/unverified.
- Discovery is not adoption. Knowledge changes flow through the knowledge proposal pipeline, never direct authoritative document writes.

### 5.3 Application invariants and bounds

Application source defines the state progression `discovered → analyzed → awaiting_adoption → adopted → closed`; analysis failure enters `failed` and can be retried. Database constraints enforce the unanalysed-before-adoption guard. Adoption decisions are human-only: `approved`, `no_update`, or `rejected`. Duplicate discovery is prevented by unique `(repository_id, commit_sha)` and scan anchor; repeated discovery uses conflict-ignore semantics.

Bounded inputs/outputs observed:
- scan registers at most 50 new commits per invocation;
- at most 200 changed files per commit;
- analysis diff excerpt max 32,000 characters;
- diff view max 64,000 characters;
- at most 5 related candidates per kind;
- at most 3 knowledge update suggestions;
- at most 5 clarification questions;
- proposed Markdown max 24,000 characters;
- current document context max 8,000 characters.

Model absence (`Ok(None)`) uses structured derived analysis; model invocation/parse error is recorded as failed/retryable and is not silently converted to derived mode.

## 6. Device directory and bindings

### 6.1 Request DTOs

Registration body:
- `device_id: Option<Uuid>` (client-persisted ID; absent means first registration);
- required `name`, `platform`;
- optional `os_version`, `executor_kind`, `executor_version`;
- `is_runner: bool` default false;
- `owner_team_id: Option<Uuid>` default absent (personal ownership unless valid Team Owner registration).

Binding body: required `project_id`, optional/default-empty `declared_repository_ids: Vec<Uuid>`.

Checks body: `installed`, `connected`, `tool` booleans default false; `accessible_repositories: Vec<Uuid>` default empty; optional arbitrary JSON `evidence`.

Credential permission body: required `granted_permissions: Vec<String>`.

### 6.2 Response/status and semantics

- Registration returns 201 for new device and 200 with `reused:true` for reuse; body is device projection plus `reused`.
- Device list returns `{items,total}`; detail returns detail projection.
- Bind returns 200 binding projection; unbind returns 204.
- Checks and device revoke return updated device projection.
- Credential issue returns 201 with `device_id`, one-time plaintext `key`, `issued_at`, warning that key cannot be retrieved later, and ownership metadata. Credential revoke and permission update use distinct response/error envelopes.
- Most device errors use `{message}`; credential operations include their own `{code,message}` branches.

Application binding:
- Declared repository IDs must belong to the specified Project.
- Existing binding is locked `FOR UPDATE`; duplicate binding does not create duplicate rows (unique device/project).
- Changed declarations update the existing binding and append audit evidence.
- Unbind locks the active binding and audits the action.
- A device directory record or Project binding does not grant Project or repository access. Device `project_accessible` is derived for the current caller when reading.
- Device checks re-evaluate server-side repository identity; client-reported accessible repository IDs are not themselves grants.

## 7. Outbox operations

Query DTOs:
- dead-letter list: required-at-handler `project_id`, optional `limit`;
- replay: required-at-handler `project_id`;
- stats: required-at-handler `project_id`.

Behavior:
- List defaults limit to 50 and clamps to [1,200]. Response `{items,total}`; total is all Project dead letters, not page length.
- Replay success returns `{replayed:true,event_id}`; missing/cross-Project event returns 404; event in Project but not dead-letter returns 409.
- Stats returns serialized status snapshot.
- Project visibility is checked at API layer; application SQL also binds every query/update to Project ID.
- Replay is one conditional UPDATE requiring event ID + Project ID + `status='dead_letter'`, sets `pending`, resets attempts to 0, sets next attempt now, clears lease fields. If no row updated, a same-Project-only lookup distinguishes not-dead-letter from absent/cross-Project. It does not guarantee successful processing; worker must claim it later.
- Every replay outcome is audit-attempted. The route's audit-write failure can fail the API response even if replay UPDATE has already succeeded; this is a material side-effect ordering consideration for API consumers.
- Stats `failure_rate` means current `dead_letter / (delivered + dead_letter)`, not historical failure rate; oldest pending age includes both pending and processing. Replay resets attempts and moves the row out of dead-letter, so this metric is not historical reliability.

## 8. AI Team Execution Policies

Request DTOs:
- Project policy PUT: `{require_human_approval: bool|null}`; null deletes Project row and restores inheritance.
- Task override PUT: optional `require_human_approval`, `auto_accept`, `auto_merge`, `auto_publish_knowledge` booleans. At least one must be non-null; all-null is rejected (400). Clear via DELETE, which is idempotent if row absent.
- V1 exposes read-only organization and task_type layers; only Project and Task layers have write routes.

GET returns `organization`, `project`, `taskTypes`, `taskOverrides`, `composition`. Task override list is bounded to 100, sorted by `updated_at DESC, task_id DESC`. The composition documents precedence organization → project → task_type → task. Capability fields default deny and require explicit allowance at every configured layer; approval requirement is monotonic tightening (any true requires human approval); human approval forces auto_accept false.

Read uses Project visibility (invisible = 404). Write requires Project tenant boundary, interactive trusted human, and owning-Team Project Manager/Owner; tenant admin flag alone is not an alternate bypass. Task writes first resolve Task's Project and then apply the same guard. Successful Project policy write returns the current `Option<ScopePolicyView>`; Task PUT/DELETE return 204.

Application writes use a transaction with governance audit append; the read response's container keys intentionally use camelCase `taskTypes` and `taskOverrides`, while row fields are snake_case.

## 9. Issue / Risk / Blocker

Request DTOs:
- Issue create: required `title`; optional `description`, `severity` (default medium; low/medium/high).
- Risk create: required `title`; optional `description`, `impact`, `probability` (both default medium; low/medium/high).
- Blocker create: required `title`; optional `description`, `blocked_task_id`.
- List query: optional `status`.
- Issue cancel: required `reason`.
- Issue resolve: no JSON body; optional `closure_evidence` query parameter.

Create returns 201 `{id}`; list returns `{items}`; transitions return 204. Read requires Project visibility. Writes require visibility followed by human-decision context; ID-level transitions resolve owning Project first, then visibility, then human channel gate, preventing entity-existence leakage.

Application behavior:
- Issue status: open → resolved|cancelled. Cancel requires non-empty reason. Only open Issue can transition; row is locked `FOR UPDATE`.
- Risk: identified → mitigating → closed.
- Blocker: open → cleared.
- Creation inserts the domain row and ensures the corresponding `core.work_item` and Timeline `created` activity in the same transaction.
- Status transition updates domain state and records semantic work-item activity in the same transaction. DB CHECK constraints enforce terminal completeness.
- Clearing a Blocker does not mutate Task blocked state; `blocked_task_id` is a reference only, with Task blocking still governed by task dependency logic.
- Issue resolution with an associated defect-triage routing decision requires closure evidence/backfill before commit; the status transition and evidence backfill are atomic.

## 10. Material protocol observations

1. Peripheral contracts are not uniform: Imports use `{error}`; many modules use `{message}`; device credential endpoints include stable `{code,message}`; Goal-chat uses its own contract.
2. Human channel enforcement is not implied by authentication. External Commit decisions/answers, policy writes and Issue/Risk/Blocker writes explicitly enforce trusted interactive-human gates.
3. Several APIs return 204 for successful mutation, while similar-looking operations return 200/201. Status cannot be normalized by HTTP verb.
4. Service-side invariants and DB constraints are part of the effective contract: Project Import proposal pipeline, External Commit state machine, Device binding locks, Outbox conditional replay, Issue/Risk/Blocker transactional work-item wiring.
5. The Outbox replay audit occurs after the state update; callers must treat an error response as potentially following a successful replay update.

## 11. Still incomplete

- Full serialized response DTO field lists for Team provider/catalog and every device credential branch.
- Complete Team catalog route status/error/CAS matrix.
- Complete Project Import `ApplyRequest` shape, every error mapping, all lifecycle transaction boundaries and concurrency behavior.
- External Commit decision enum validation details, DB transaction/locking per command, and full error-code/status matrix.
- Device credential issuance/revocation/permission ACL and all owner/team lifecycle branches.
- Outbox audit failure behavior and replay concurrency integration tests.
- Exact DTOs/service transactions for Phase 2G modules not covered here.
- Full auth middleware/public-path reconciliation, frontend client mapping, OpenAPI, complete 54-module route matrix and central IVP line-by-line reconciliation.

## 12. Verification and boundaries

- Source blobs and provider ref recorded above; findings are source inspection only.
- No runtime route probing, tests, PostgreSQL queries, migration, CI, OpenAPI generation or deployment were run.
- No Backend source/schema/migration/database/frontend changes were made.
- Central IVP remains unchanged at blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`.
- Only this evidence report and its result-archive README index entry are committed to `Idevance/dev-ai-om/main`.
