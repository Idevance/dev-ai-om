# DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend 实现

- **Task ID:** DEV-TASK-176
- **Goal:** DEV-GOAL-001 / HCI-01 Goal-chat V0.4
- **Type:** IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- **Status:** **Merged** — PR #95 squash-merged to `master` as `069c429bb3fdd94ca19753a15ba09acd3f184af5` (2026-12-30T10:23:08Z); DEV-TASK-187 (Context Provider) now merged onto this task branch at `4c5ef123a`. Independent review of the combined 176×187 baseline returned `REQUEST CHANGES` (P1-01; P2-01…P2-06; P3-01…P3-03); the fixes are on `fix/dev-task-176-187-independent-review-remediation` @ `b38053d6c`. The second independent review of `b38053d6c` (dev-ai-om PR #82) returned `REQUEST CHANGES` with P2-03 as the only open finding; the P2-03 fix is on the same branch @ `aa70d5560`. The third review found one residual P2-03 edge (provider-sourced `ReadOutcome.revision` unbounded); that fix is pushed @ `70d8ac5d7` with status `READY FOR FOURTH INDEPENDENT REVIEW` (fourth independent review and Owner acceptance still required before any further `master` merge). Still open: Timeline runtime ACL gap (§13 / §18.5), and overall technical/Owner acceptance for the post-merge scope.
- **Authorization:** **Authorized — Owner 2026-12-27 “go”**; scope-bound to this Task
- **Last Updated:** 2027-01-02
- **Governance:** [Issue #72](https://github.com/Idevance/dev-ai-om/issues/72)
- **Accepted design baseline:** [DEV-TASK-174 Backend Owner acceptance](../../../result/DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md)
- **Result archive:** [result/DEV-TASK-176/](../../../result/DEV-TASK-176/README.md)

## 1. Goal

Implement the HCI-01 V0.4 Goal-chat Backend in `Idevance/ai-pm` against the exact accepted DEV-TASK-174 Backend physical model, migration strategy, provider-owned HTTP API contract and OQ/I/AC traceability. Deliver one greenfield V0.4 migration, unified Discussion timeline, application/API/worker integration, and real PostgreSQL evidence.

## 2. Authority and accepted inputs

Owner explicitly instructed “go” on 2026-12-27, accepting the DEV-TASK-174 Backend baseline and activating this implementation Task.

Authoritative inputs:
- DEV-TASK-174 Backend physical model and migration candidate.
- `MIGRATION-0084-0085-EXECUTABLE-SQL.md` is retained as historical evidence only and explicitly superseded by the Owner greenfield correction; the new implementation target is one 0087 V0.4 schema migration from an empty database.
- `HTTP-API-CONTRACT-CANDIDATE.md` (provider-owned HTTP contract).
- `TRACEABILITY-MATRIX-OQ-I-AC.md` (all Backend BT and API CT assertions, including revision rounds 1–5).
- HCI-01 V0.4 accepted semantic baseline and ODR; do not redefine them.

Historical source audit baseline: `Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`. This is historical evidence only. At execution start, re-fetch current master, inspect migration directory and current worktree/PR state, and record exact base SHA before creating a branch. Do not assume the historical SHA is still current.

## 3. Frozen Owner decisions

- **Greenfield correction (Owner 2026-12-29):** this system is pre-production, has no users and no historical production data. The earlier U-5 legacy-data preservation/triage assumption is superseded for DEV-TASK-176. Do not inventory, back up, map, triage or preserve hypothetical legacy GoalChat/Subject rows. Build the accepted V0.4 model directly from an empty database.
- **U-6 / context references:** Alpha provides no explicit removal. A context reference persists once created. No remove endpoint, delete/soft-delete path, or UI/backend semantics suggesting removal.
- GoalChat, Subject and Discussion use the accepted independent HCI-01 V0.4 model; do not silently reuse legacy Conversation storage or import legacy implementation semantics.
- Vue 3 `Idevance/ai-pm-frontend` is the sole active frontend direction. Backend work must not modify either frontend repository.

## 3.1 Greenfield implementation rule

The repository `AGENTS.md` and `docs/architecture/engineering-lifecycle-policy.md` govern this work: AI-PM is pre-production, has no historical production data or customers, and is initialized from an empty database. Do not add migration, backup, compatibility, dual-write or transitional machinery for never-released behavior. Inspect current references before replacing existing structures; retain runtime transaction integrity, concurrency safety, credential security, auditability and empty-database initialization.

## 4. Scope and work packages

### T-B0 — Minimum runtime database capabilities
- Keep only database roles and function ownership/ACL boundaries required by the final V0.4 runtime model.
- Do not create triage authorizer/verifier roles or an ODR verification subsystem for nonexistent legacy rows.
- Preserve normal tenant/OwnerScope authorization and timeline append-function privilege boundaries.

### T-B1 — Two-stage migration and per-row Owner triage
- Revalidate old schema and exact migration history; build seeded legacy fixtures based on actual 0076–0083 schema.
- Implement additive `0084_goal_chat_inactive_triage_prep.sql`: authorization/revocation/batch/triage ledger, snapshot digest, role permissions, SECURITY DEFINER functions, B2-1 concurrency serialization, B2-2 locked-row TOCTOU revalidation.
- Provide an Owner-operated, auditable per-row triage runbook. The implementation team must not choose row outcomes.
- Implement atomic `0085_goal_chat_v04_discussion_model.sql` (S0–S12): lock and full snapshot checks, root archival, legacy mapping, timeline model, function ownership and permissions, strict invariants, and A1–A11 catalog/ACL assertions.
- Enforce READ COMMITTED at the first statement of every controlled write transaction; reject REPEATABLE READ/SERIALIZABLE fail-closed and retry only in a fresh READ COMMITTED transaction.
- Execute Stage A → explicit Owner triage fixtures → Stage C → post-checks; prove rollback and deterministic retry.

### T-B2 — Discussion timeline, message and context reference
- Implement one `discussion_timeline_entry` sequence across message/reference types; DB-level unique sequence and 1:1 anchoring.
- All app/worker writes use `append_discussion_timeline_entry`; no direct insert or legacy GUC credential.
- Implement strict append-only / immutable rules and `aipm_timeline_fn` capability checks; `next_sequence` can advance only through the function.
- Implement keyset paging sorted only by `sequence ASC`, opaque `{v,g,d,s,k}` cursor, kind filtering, cursor validation and stable pagination.
- Implement idempotent message append and explicit context reference creation; no reference removal.

### T-B3 — Subject, pointers, abolish, naming and API guards
- Implement Subject ownership/visibility/derivation, client request idempotency, pointer invariants, active-child guards, reverse abolish guards and ordered locking.
- Implement abolish transaction and clear pointers without violating active Execution constraints.
- Naming is user-confirmed fact; reject AI/Worker attempts to assert confirmation.
- Implement provider-owned REST DTO/routes/errors/auth matrix exactly as accepted; preserve fail-closed scope authorization and no existence leakage.

### T-B4 — Worker / Execution / Output anchoring
- Re-anchor existing Execution, orchestration and member references to the accepted Discussion model without broad worker changes.
- Preserve write_epoch fencing and ensure worker final replies allocate timeline sequence via the same append function.
- Preserve Output owner/provenance and source bindings.

### T-B5 — Test migration, concurrency, regression and evidence
- Re-anchor the existing Goal-chat tests; preserve DEV-TASK-168 member_team / execution / domain_context behavior.
- Implement the greenfield BT/CT acceptance set: empty-database migration; schema/catalog/ACL assertions; timeline append/immutability/cross-type sequence; rollback/no sequence hole; cursor/pagination; real runtime concurrency; GoalChat/Subject/Execution/Output invariants.
- Concurrency tests use independent PostgreSQL sessions where the operation is genuinely concurrent.
- Run migration failure/rollback, catalog/ACL checks under actual runtime roles, focused Goal-chat tests, full required cargo test/nextest commands and tiered CI/PA-08 shards.
- Record exact command, environment, database version, role, fixture, exit status, counts and exact tested SHA. A defined test is not a passed test.

## 5. Acceptance criteria

- **AC-176-01 — Exact baseline:** implementation references the accepted DEV-TASK-174 backend artifact blobs and HCI-01 V0.4/ODR; any deviation is a separately accepted change.
- **AC-176-02 — Runtime capabilities:** only required V0.4 roles, ownership and ACL boundaries exist; app cannot bypass privileged append functions or tenant/OwnerScope authorization.
- **AC-176-03 — Migration 0087:** one greenfield V0.4 schema migration initializes correctly from an empty database; no historical-data preparation/triage migration exists.
- **AC-176-04 — Domain schema:** accepted V0.4 tables, constraints, indexes, timeline model, ownership/provenance and invariants are present; no legacy root archival or row mapping is performed.
- **AC-176-05 — Database validation:** catalog/ACL checks, empty-database initialization, migration failure/rollback and deterministic test setup pass.
- **AC-176-06 — Concurrency/security:** real application concurrency requirements are tested with independent PostgreSQL sessions where relevant; retain normal transaction integrity, unique execution ownership and required row-level serialization. No migration-wide TOCTOU lock protocol is required.
- **AC-176-07 — Timeline:** cross-type sequence uniqueness, strict append-only and immutable behavior, rollback has no sequence hole, cursor binding and stable keyset pagination pass.
- **AC-176-08 — API/domain:** all accepted V0.4 domain and HTTP contract behaviors implemented; authorization fail-closed; idempotency/error envelopes match contract.
- **AC-176-09 — Regression:** DEV-TASK-168 member_team/execution/domain_context and existing unrelated Goal-chat behavior have zero regressions; all required BT/CT and tiered CI/PA-08 pass on exact final SHA.
- **AC-176-10 — Independent review:** independent exact-head review has no open BLOCKER/MAJOR; all required remediation is re-reviewed at the resulting exact SHA. For this Task, the Owner-approved ODR-176-GOV-2U clarifies that this means Independent Technical Review plus a separate Owner Acceptance decision; a Formal GitHub Review is not required where the approved task-scoped single-member evidence substitution applies. The Phase 2U review condition is technically satisfied at its pinned HEAD; overall Owner Acceptance remains deferred.
- **AC-176-11 — Evidence and boundaries:** complete result archive; no production DB/deployment/release/merge; no changes outside authorized Goal-chat backend scope; no claims unsupported by execution evidence.

## 6. Explicit non-goals / prohibited actions

- No production database connection, migration, write, data triage, Alpha deployment, release or rollout.
- No production or Alpha data mutation; test DB only.
- No legacy inactive-row triage or ODR verification subsystem; there are no historical rows to process.
- No PR #82 / `feat/goal-chat-alpha-subject-adjustments` actions.
- No central protocol file edits; protocol alignment proposal is reported to Project Control for separate governance.
- No frontend repository modifications; no React direction or React implementation.
- No non-Goal-chat domain, `pm-domain`, or `pm-infrastructure` changes.
- No bypass/alternate timeline append path, no direct timeline writes, no legacy GUC credential.
- No merge, deployment or release authorization.

## 7. Dependencies and coordination

- DEV-TASK-174 Backend design baseline accepted 2026-12-27.
- HCI-01 V0.4 semantic baseline and ODR remain authoritative.
- DEV-TASK-177 Vue 3 frontend is separately registered Proposed / Not Authorized; this Task provides the backend provider contract, but does not authorize frontend work.
- Alpha rollout and any production migration require a separate deployment Task and explicit authorization.
- Current `Idevance/ai-pm` master and migrations must be re-inspected at execution start; no branch may be based on stale historical audit SHA.

## 8. Execution links

- Governance: [dev-ai-om Issue #72](https://github.com/Idevance/dev-ai-om/issues/72)
- Implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Branch: [`feat/dev-task-176-hci01-v04-backend`](https://github.com/Idevance/ai-pm/tree/feat/dev-task-176-hci01-v04-backend), created from verified `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- PR: [#89](https://github.com/Idevance/ai-pm/pull/89) — OPEN / Draft / Unmerged; no formal GitHub Review submitted.
- Current `master` at Gate 0: `601d820522e7efffe94eda345f06b07d75a44882`.
- Current synchronized PR HEAD: `fc1ec7dd1b2970739e7f140dce8102bd31d875b9` (merge commit; first parent current master, second parent former Phase 2U HEAD `1388778ae50e1bfb07814a708e17380c863cf15a`). PR branch is 0 commits behind current master.
- Phase 2U independent review and CI Run `52229984362` remain pinned to former HEAD `1388778ae50e1bfb07814a708e17380c863cf15a`; they are not new-head review or CI evidence. Current synchronized HEAD is under fresh exact-HEAD Tiered CI Run `52247176011` (in progress at latest check; 3 Tier 1 jobs skipped), and still requires review of the merge result before acceptance. See [Gate 0 reconciliation](../../../result/DEV-TASK-176/GATE-0-BASELINE-AND-DESIGN-INPUT-RECONCILIATION.md).
- Result archive: [result/DEV-TASK-176/README.md](../../../result/DEV-TASK-176/README.md)

## 9. Status log

| Date | Actor | From → To | Reason / evidence |
|---|---|---|---|
| 2026-12-27 | Owner / Project Control | Proposed → In Progress; Not Authorized → Authorized | Owner “go” explicitly accepted DEV-TASK-174 Backend design baseline and authorized this bounded Backend implementation; Issue #72 created. No merge/deploy/production authority. |
| 2026-12-27 | Project Control | Preflight completed; implementation branch created | `Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`; migrations verified through 0083 (0084/0085 absent); branch `feat/dev-task-176-hci01-v04-backend` at exact base; PR #82 read-only and untouched; [preflight report](../../../result/DEV-TASK-176/PREFLIGHT-2026-12-27.md), [executor handoff](../../../result/DEV-TASK-176/DISPATCH-PROMPT.md). No PostgreSQL connection or tests run. |
| 2026-12-28 | Owner / Project Control | Phase 2U review governance resolved; overall technical Owner Acceptance deferred | Owner approved [ODR-176-GOV-2U](../../../result/DEV-TASK-176/OWNER-DECISION-RECORD-PHASE-2U-GOVERNANCE.md): D1 approved; D2 task-scoped substitute-evidence exception approved for DEV-TASK-176 only; D3 additional review not commissioned; D4 evidence limitations acknowledged/accepted with disclosure for this governance path; D5 overall PR #89 technical Owner Acceptance deferred. Phase 2U independent technical review is accepted as review evidence at PR HEAD `1388778ae50e1bfb07814a708e17380c863cf15a`; this is not a GitHub APPROVE. PR #89 remains OPEN / Draft / Unmerged; no merge/deploy/DEV-TASK-177 authorization. |

| 2026-12-28 | Project Control | PR branch baseline synchronized; Gate 0 partial | Merged current `master@601d8205` into PR #89 at `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`; PR remains OPEN / Draft / Unmerged. Fresh exact-HEAD CI and merge-result review remain pending. Gate 0 inventory records current 0076–0083 tables, GoalChat application SQL table-name surfaces, V0.4 provider route deltas and 0084/0085 design-only shape. Full query/lock-order and route DTO/auth/error/idempotency matrices remain open. No migration authored or executed. |

| 2026-12-28 | GitHub Actions / Project Control | Exact-HEAD CI started on synchronized branch | Tiered CI Run `52247176011` targets `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`; change-impact triage succeeded, four Tier 2 jobs were running and three Tier 1 jobs were skipped at latest check. Final CI conclusion pending. |


## 10. Owner correction — greenfield implementation boundary (2026-12-29)

Owner clarified that AI-PM is still under development, has no users and has no historical data. This instruction supersedes the earlier U-5/Alpha-local preservation assumption for DEV-TASK-176 and all derived migration/triage planning. The repository `AGENTS.md` and `docs/architecture/engineering-lifecycle-policy.md` already state the same greenfield rule.

Consequences:
- Cancel the inactive-Subject preparation migration (previously allocated 0087). It is not to be created.
- Migration 0088 is not needed as a second stage. Reassign the formal V0.4 schema migration to **0087**, the next free migration after DEV-TASK-181's 0086.
- Remove historical-row inventory, backup/restore, per-row Owner decisions, ODR provenance verification for legacy triage, root archival/mapping and associated triage ledgers/functions/roles.
- Remove G0-TOCTOU-01/02 and migration-wide lock sets as implementation blockers. They only protected the abandoned historical-data workflow.
- Preserve ordinary runtime transaction integrity, tenant authorization, execution ownership/fencing, and only the row locks needed by real concurrent business operations.
- Build and test from an empty database. Inspect existing references before replacing structures; do not preserve never-released behavior merely for compatibility.

No database has been accessed or migrated. No production/Alpha operation, deployment, merge or release is authorized by this correction.


## 11. Execution correction — active implementation branch (2026-12-29)

- Active implementation branch: `feat/dev-task-176-v04-greenfield-20261229`, created from verified `master@99134509afce69afc7e01bebadf0f25c8b4d8500`.
- The first scope correction removed the two-stage migration, historical triage and migration-wide lock requirements from this Task. The formal V0.4 schema is a single migration 0087; 0086 remains untouched.
- The task is not implementation-complete. No database has been accessed or migrated. The branch contains initial migration/application work, but no local PostgreSQL rehearsal or CI result has been obtained.

## 12. Implementation progress — first V0.4 slice (2026-12-29)

Branch: `Idevance/ai-pm:feat/dev-task-176-v04-greenfield-20261229`.

Committed work:
- `migrations/0087_goal_chat_v04_discussion_model.sql`: Greenfield schema conversion. It fails closed if GoalChat business rows already exist; removes Root Subject/MainConversation persistence; introduces GoalDiscussion, SubjectDiscussion, unified timeline, ContextReference, Output provenance and Discussion-bound Execution anchors. Migration 0086 is untouched.
- The migration defines `goal_chat.append_discussion_timeline_entry` as the shared sequence allocator, append-only triggers for Message/timeline/ContextReference, and non-null `execution.context_sequence` for the submission-time context boundary.
- `crates/pm-application/src/goal_chat/discussion.rs`: GoalChat/Subject creation, Discussion projections, Subject name/pointers/abolishment, Discussion message append, unified timeline reads/cursor, persistent ContextReference creation and Worker context resolution including referenced source messages.
- `crates/pm-application/src/goal_chat/execution.rs` and `orchestration.rs`: claim/finalization bind to the source Discussion; Worker context and manifests are bounded by the immutable `context_sequence`, so references created after submission do not enter an in-flight Execution. GoalDiscussion uses the existing PostgreSQL Worker path, not RabbitMQ.
- `workspace.rs`, `discovery.rs`, and `lifecycle.rs`: Subject Output provenance anchors to SubjectDiscussion; API Output projection includes nested Discussion provenance; handoff snapshots retain it.
- `mod.rs`: removes the old MainConversation/Root Subject application API surface.
- `apps/pm-api/src/pm_goal_chat.rs`: routes GoalChat, Subject, Discussion, timeline, message, ContextReference, pointer, naming and abolishment operations through V0.4 services.
- Application/API test fixtures have been converted to explicit SubjectDiscussion routes and Subject derivation without message-history inheritance. New tests cover empty-database migration structure, append-only objects, V0.4 API flows and Execution context snapshot boundaries. Tests are authored but **not run**.

Implementation branch: `Idevance/ai-pm:feat/dev-task-176-v04-greenfield-20261229`
Latest code HEAD: `9e6396df6ecef83376b17a46cf17070f3af3d5b3`

Explicit boundaries:
- GoalChat does not use RabbitMQ. Execution remains PostgreSQL-backed using the existing claim/lease/fencing model. No second queue, outbox or dual-dispatch path was introduced.
- This is still an implementation candidate, not a complete accepted backend. GoalDiscussion Output creation is not yet supported; the current Output creation path is SubjectDiscussion-scoped. The runtime-role ACL/capability boundary against direct table DML has now been inspected and is **not implemented**: migration 0087 defines the append function and immutable-history triggers, but does not create a dedicated function owner, revoke direct `INSERT` on `discussion_timeline_entry`, or grant function execution to a restricted application role. The current `pm-api` connection uses the configured `DATABASE_URL` role; repository evidence does not establish a separate runtime role. Full compile/test and regression evidence remains outstanding.
- No build, test, migration rehearsal, PR, merge, deployment or release has been claimed or performed.


## 13. Timeline database privilege boundary — verified gap (2026-12-29)

A source inspection of the active implementation branch `Idevance/ai-pm:feat/dev-task-176-v04-greenfield-20261229` confirmed:

- Migration 0087 creates `goal_chat.append_discussion_timeline_entry` and the append-only UPDATE/DELETE rejection triggers.
- The function is not declared `SECURITY DEFINER`; no dedicated `aipm_timeline_fn` owner is created or assigned.
- No migration ACL statements were found that revoke direct INSERT on `goal_chat.discussion_timeline_entry` from the application runtime role or grant that role EXECUTE on a privileged append function.
- The application service uses the append function for normal timeline allocation, but this is an application convention, **not a database-enforced prohibition** against direct INSERT by a role that already has table write privileges.
- Existing foreign keys/unique constraints protect relational consistency, and immutable triggers protect UPDATE/DELETE; neither prevents a permitted direct INSERT.

**Disposition:** AC-176-02 and the database-ACL portion of AC-176-05 remain **NOT SATISFIED / NOT VERIFIED**. Do not claim that database permissions prevent bypass. The deployment boundary is more constrained than a missing GRANT/REVOKE statement: both `apps/pm-api/src/main.rs` and `apps/pm-worker/src/main.rs` read the same `DATABASE_URL` setting. In addition, `pm-api` runs the SQLx migration set through the same pool immediately after connecting. The source therefore does not provide separate migration and runtime credentials for the API, and the Worker also uses the shared setting. No separate role provisioning or deployment secret wiring was found in the inspected application source. Introducing `SECURITY DEFINER`, a dedicated function owner, or restricted runtime grants alone would not establish a usable boundary while the API still needs to run migrations through that same connection. A minimal future change would first need to separate migration execution/credentials from the API runtime connection, then give the API/Worker runtime role only the necessary table permissions and EXECUTE on the append function. This is a real deployment/runtime credential boundary change, not a local migration-only patch.

The current implementation is therefore described accurately as **application-level use of the shared append function plus relational constraints and immutable-history triggers**. A future minimal ACL change must be based on the actual deployment role topology and prove, under the real runtime role, that direct timeline INSERT and sequence-counter updates are denied while EXECUTE on the append function succeeds. This is a known implementation gap, not a passed acceptance item.

No database connection or SQL privilege test was performed for this inspection; this is source-level evidence only.


## 14. Validation preflight — current exact branch state (2026-12-29)

A fresh GitHub check of Idevance/ai-pm:feat/dev-task-176-v04-greenfield-20261229 confirms:

- Branch HEAD: `268665068fc32bc9ed68ebac6df12457628b3fcb` (`refactor(DEV-TASK-176): align subject suggestions with V0.4 derivation`).
- Branch comparison against `master@99134509afce69afc7e01bebadf0f25c8b4d8500`: 138 commits ahead, 0 behind. The changed-file inventory is limited to the GoalChat V0.4 implementation surface (migration 0087, GoalChat application/API code and related tests).
- No DEV-TASK-176 implementation PR exists for this branch. PR #89 is closed/superseded and PR #94 is a separate, bounded GoalChat activation lifecycle fix; neither is evidence that this V0.4 branch has passed validation.
- GitHub Actions reports no workflow runs for the V0.4 branch HEAD under either `push` or `pull_request`; the combined commit status is empty. Therefore there is no CI result to report for this exact HEAD.
- The current execution environment has no checked-out `Idevance/ai-pm` worktree and no configured PostgreSQL test service/credentials. GitHub source inspection alone cannot run Cargo compilation, migration rehearsal or database integration tests.

**Validation disposition:** compile, focused tests, empty-database migration rehearsal, full regression suite and exact-HEAD CI are all **NOT RUN** (not PASS). Do not open an implementation PR or claim implementation readiness until these execution checks are available and completed. No code or migration was changed by this validation preflight.

## 15. Draft PR opened for exact-HEAD validation (2026-12-29)

The validation preflight established that the repository's `.github/workflows/ci.yml` is triggered by `pull_request` and `workflow_dispatch`; the current GitHub integration exposes no workflow-dispatch action. To obtain exact-HEAD CI evidence without treating local execution as available, a validation-only Draft PR was opened:

- [PR #95](https://github.com/Idevance/ai-pm/pull/95), head `feat/dev-task-176-v04-greenfield-20261229` at `268665068fc32bc9ed68ebac6df12457628b3fcb`, base `master@99134509afce69afc7e01bebadf0f25c8b4d8500`.
- PR state: OPEN / Draft / Unmerged. It is not approval to merge and does not satisfy independent review or Owner Acceptance.
- GitHub Actions subsequently registered exact-head Tiered CI Run [#52445111318](https://github.com/Idevance/ai-pm/actions/runs/52445111318) (run number 98), event `pull_request`, head `268665068fc32bc9ed68ebac6df12457628b3fcb`. The latest job check showed `Change impact triage` in progress; no result is yet available. CI is **IN PROGRESS**, not PASS.
- No code or migration changed as part of opening the PR. The previously recorded source-level Timeline ACL gap remains open. No production DB, deployment, release, or RabbitMQ GoalChat integration was performed.

The earlier statement in §14 that no implementation PR exists is superseded by this §15 record. Validation remains incomplete until exact-head CI and required database evidence are available.

## 16. CI failure triage and compile fix (2026-12-29)

The first exact-head run [#52445111318](https://github.com/Idevance/ai-pm/actions/runs/52445111318) (run 98, initial HEAD `268665068fc32bc9ed68ebac6df12457628b3fcb`) exposed a compile error:

- `crates/pm-application/src/goal_chat/orchestration.rs:1632`: use of `history` while the `run_single_member_task` parameter was named `_history` (around line 1510), producing Rust E0425.
- `crates/pm-application/src/goal_chat/discussion.rs:1068`: unused `subject_id` binding warning.

Both were corrected on the implementation branch:
- `883243326d0ed86ec829d5e48f48539187006a3c`: rename `_history` to `history` in the member task signature.
- `baf54fc17a8fd304904b021a037721c657ae2e90`: rename the unused tuple binding to `_subject_id`.

The updated branch HEAD is `baf54fc17a8fd304904b021a037721c657ae2e90`. Exact-head PR CI run [#52445328437](https://github.com/Idevance/ai-pm/actions/runs/52445328437) (run 99) was created for this HEAD and was pending at the time of this record. Run 98 remains a failed historical run; its failure is not treated as current-head validation. No ACL/schema change was made in this fix.


## 17. Exact-HEAD CI follow-up — compile fixed; formatting remains blocked (2026-12-29)

The implementation branch received the helper-name correction at commit `3d82064cc2ddc61aceba2b86e95b962f2a2005f8`. The corrected test helper is named `create_two_derived_subjects`, matching its call sites.

Exact-head PR CI Run [#52463995264](https://github.com/Idevance/ai-pm/actions/runs/52463995264) (run number 103) targets this exact branch HEAD. Observed results:
- Public-registry workspace build: **PASS**.
- Workspace Clippy: **PASS**.
- SQLx migration-version uniqueness check: **PASS**.
- PA08-06 Prometheus alert-rule validation: **PASS**.
- Linux workspace doctests: **PASS**.
- Windows infrastructure unit tests and Windows Runner/Worker compilation checks: **PASS**.
- Rust formatting check: **FAIL**. The CI rustfmt check reports formatting differences across the 21 changed Rust files; this is a formatting failure, not a compile or Clippy failure.
- Linux full workspace test archive: still running at the latest observation; no test result is claimed.

The run is therefore **NOT PASS / VALIDATION INCOMPLETE**. No follow-up formatting commit has been made: this execution environment has no local checkout or installed Rust toolchain/rustfmt, and the available GitHub file API cannot itself run rustfmt. Do not hand-edit a large set of formatter-only changes without running the formatter. The next implementation action is to run the repository-pinned formatting command against the branch, commit only the resulting formatting changes, then re-run exact-head CI and inspect the full Linux test result.

PR #95 remains OPEN / Draft / Unmerged. No merge, production database operation, deployment or release is authorized. The Timeline database ACL gap documented in §13 remains unresolved and is not covered by these CI results.

## 18. Format repair, migration/runtime fixes and exact-HEAD green CI (2026-12-29)

This section records the implementation-execution round that starts from the §17 formatting failure. Historical sections above are preserved unchanged.

### 18.1 Head sequence and scope

- Starting HEAD: `3d82064cc2ddc61aceba2b86e95b962f2a2005f8` (helper `create_two_derived_subjects` naming fix).
- Final HEAD after this round: `fe1697b5c8a2122b15d0322c524e5faf943bd258`.
- PR [#95](https://github.com/Idevance/ai-pm/pull/95) remains **OPEN / Draft / Unmerged**, base `master@99134509afce69afc7e01bebadf0f25c8b4d8500`; its head now points at `fe1697b5`. No merge, deployment, release, production database connection/migration, or RabbitMQ-for-GoalChat change was performed.

Commits pushed on `feat/dev-task-176-v04-greenfield-20261229`:

1. `516221c8abd2b02076aa472511b5dd016c454d53` — rustfmt-only changes for 19 of the 21 PR-changed Rust files, using the CI changed-files invocation.
2. `c7923e485207fdaafbf7d994ef3be94c0ad9ee6b` — minimal migration `0087_goal_chat_v04_discussion_model.sql` executability fixes (DDL ordering only; no privilege/ACL change).
3. `fe1697b5c8a2122b15d0322c524e5faf943bd258` — runtime SQL string escaping, a test-fixture transaction boundary, and a nullable-boolean decode fix.

### 18.2 Format gate

The repository CI does not gate on `cargo fmt --all`; `.github/workflows/ci.yml` / `scripts/ci/rustfmt_changed.py` run, for the Rust files changed against the merge-base, the equivalent of:

```
rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false <changed .rs files>
```

- At `3d82064c` this reproduced the §17 failure. Applying the same invocation without `--check` produced commit `516221c8`; the CI-equivalent check then passed and `git diff --check` was clean.
- `cargo fmt --all -- --check` is **not** clean, but its residual diff is module reordering only in files outside this PR's change set (`apps/pm-api/src/lib.rs`, `crates/pm-ai/src/lib.rs`, identical to `master`) plus `goal_chat/mod.rs` module ordering that the CI config explicitly disables (`reorder_modules=false`). Those writes were intentionally not made, to avoid unrelated changes.
- After the later `fe1697b5` source edits, the same changed-file rustfmt check and `git diff --check` were re-run locally and passed.

### 18.3 Exact-HEAD CI runs and failures fixed

- Run [#52463995264](https://github.com/Idevance/ai-pm/actions/runs/52463995264) (#103) at `3d82064c`: Rust formatting **FAIL** (historical; see §17).
- Run [#52465026677](https://github.com/Idevance/ai-pm/actions/runs/52465026677) at `516221c8`: build/static jobs passed, but all Linux test shards failed while applying migration 0087 (`42601 syntax error at or near "RENAME"`, migration version 87).

Migration 0087 DDL fixes in `c7923e48` (empty local PostgreSQL 16 database then applied all 87 migrations successfully):

- Split `ALTER TABLE ... RENAME COLUMN ...` into its own statement; PostgreSQL RENAME cannot be comma-combined with other ALTER actions.
- Drop `goal_chat.execution.fk_execution_source_message` before rebuilding the `message` unique constraint it depended on, and remove the duplicate later drop; the new FK is re-created after both tables are re-anchored.
- Remove `ALTER ... DROP NOT NULL` on columns added in the same `ALTER TABLE` statement (the new columns are already nullable; the XOR shape constraint remains).
- Remove an explicit `DROP INDEX uq_execution_one_active_per_subject`; that index was already dropped automatically when its indexed column was dropped.

- Run [#52467919271](https://github.com/Idevance/ai-pm/actions/runs/52467919271) at `c7923e48`: all build/static/doctest/Windows/archive jobs passed, while the four Linux test shards executed and reported **2111 tests run, 2070 passed, 41 failed**. The dominant root causes were reproduced locally and fixed in `fe1697b5`:
  1. **SQL line-continuation escaping (`42601`).** V0.4 goal-chat SQL strings contained doubled trailing backslashes (`\\`). Inside ordinary Rust string literals the first backslash escaped the second, sending a literal `\` to PostgreSQL while preserving the newline; the first failing statement was `SELECT status FROM goal_chat.goal_chat \ ...` at character 40. This broke the shared message-append/timeline/execution path used by `goal_chat_execution`, `goal_chat_member_team` and the pm-api GoalChat HTTP tests. Commit `fe1697b5` normalized 179 such continuations (`discussion.rs` 153, `execution.rs` 25, `goal_chat_execution.rs` 1); no business logic was changed by this normalization.
  2. **Deferred timeline FK in a test fixture.** `insert_history_message` called `append_discussion_timeline_entry` and then inserted the message on separate auto-commit connections. `fk_timeline_entry_message` is `DEFERRABLE INITIALLY DEFERRED`, so the timeline statement's commit correctly failed before the message row existed. The fixture now performs both writes in one transaction and commits after the message insert. No assertion was removed or weakened.
  3. **NULL boolean decode in subject abolish preview.** `abolish_preview` decoded `current_direction_child_subject_id = $4` / `final_conclusion_child_subject_id = $4` into non-null `bool`; SQL three-valued logic yields NULL when a pointer column is NULL (`ColumnDecode UnexpectedNullError`, surfaced as HTTP 500). Both expressions are now `COALESCE(..., FALSE)`. `abolish_subject` already read pointers as `Option<Uuid>` and needed no change.

Local focused verification before push (Windows host, disposable PostgreSQL 16 container on `127.0.0.1:55432`): pm-application targets `execution_read` 4, `goal_chat_cognition_refresh` 20, `goal_chat_domain_context` 11, `goal_chat_execution` 12, `goal_chat_member_team` 20, `goal_chat_v04_migration` 1 — **68 passed, 0 failed**; pm-api targets `pm_goal_chat` 1, `pm_goal_chat_domain_context` 5, `pm_goal_chat_member_team_ops` 1, `pm_goal_chat_s3` 6, `pm_goal_chat_s45` 5 — **18 passed, 0 failed**. These are focused local checks; the authoritative full-platform result is the Linux CI run below.

### 18.4 Final exact-HEAD CI result — Run #106 green

Run [#52472911817](https://github.com/Idevance/ai-pm/actions/runs/52472911817) (run number 106, event `pull_request`) targets exact head SHA `fe1697b5c8a2122b15d0322c524e5faf943bd258` and concluded **success**.

| Job | Result |
| --- | --- |
| Change impact triage | success (selected tier 2) |
| Full CI (tier 2) / public-registry-build | success |
| Full CI (tier 2) / linux-test-archive | success |
| Full CI (tier 2) / Linux workspace doctests | success |
| Full CI (tier 2) / windows-mirror-lock | success |
| Full CI (tier 2) / Linux full tests shard 1/4 | success |
| Full CI (tier 2) / Linux full tests shard 2/4 | success |
| Full CI (tier 2) / Linux full tests shard 3/4 | success |
| Full CI (tier 2) / Linux full tests shard 4/4 | success |
| Tier 1 affected-closure quick/Windows/Rust-test jobs | skipped by triage (not failures) |

The public-registry-build steps all succeeded: locked dependency metadata, Digua crates resolution, workspace build, workspace Clippy, SQLx migration-version uniqueness, PA08-06 Prometheus rules, and **Check Rust formatting for changed files**. The Windows job passed pm-infrastructure unit tests and Runner/Worker compilation checks; the test-archive job built and archived the complete workspace test suite.

Linux full test counts from the four nextest shard logs (same SHA, `fe1697b5`, GitHub Actions Linux):

| Shard | Tests run | Passed | Failed | Filter-skipped |
| --- | ---: | ---: | ---: | ---: |
| 1/4 | 547 | 547 | 0 | 1565 |
| 2/4 | 523 | 523 | 0 | 1589 |
| 3/4 | 512 | 512 | 0 | 1600 |
| 4/4 | 529 | 529 | 0 | 1583 |
| **Total** | **2111** | **2111** | **0** | **6337** |

The 6337 skipped entries are nextest partition/filter counts across shards (each binary is partitioned), not `#[ignore]` tests and not failures. Expected negative-path PostgreSQL constraint errors still appear in the captured server logs of passing tests; they are intentional assertions, not job failures.

### 18.5 Unresolved: Timeline runtime ACL gap (unchanged, still open)

The known gap from §13 is **not** closed by this round. The migration edits above only repaired DDL executability and constraint ordering; they did not change function ownership, `SECURITY DEFINER`, `GRANT`/`REVOKE`, or the runtime role topology.

- `goal_chat.append_discussion_timeline_entry` remains the application's normal append function, but there is still no proof that the runtime application role is denied direct `INSERT`/sequence writes on `goal_chat.discussion_timeline_entry`.
- `pm-api` and `pm-worker` use the same `DATABASE_URL`; `pm-api` also runs SQLx migrations over that connection. Adding `SECURITY DEFINER`, changing the function owner, or issuing `GRANT`/`REVOKE` alone therefore does not establish a runtime privilege boundary while the migration DDL role and runtime DML role are the same principal.
- Minimal viable path, to be done as a separate scoped change: (1) separate a migration/DDL credential from the pm-api/pm-worker runtime DML credential; (2) revoke direct timeline-table and sequence write privileges from the runtime role while granting `EXECUTE` on the append function (and align any other required tables/functions); (3) add a real role-based test proving direct timeline `INSERT`/sequence update is denied while the append function succeeds. Until that evidence exists, **AC-176-02 must not be reported as passed**.

### 18.6 Disposition

At `fe1697b5`, the specific blockers assigned in this execution round are cleared: changed-file Rust formatting passes, all applicable exact-HEAD CI jobs are green, and the complete Linux test archive executed with a real **2111 passed / 0 failed** result. PR #95 remains Draft and unmerged.

This is **not** overall DEV-TASK-176 acceptance or merge authorization: the Timeline runtime ACL/AC-176-02 gap remains open (§13/§18.5), independent review and Owner acceptance are still required, and no deployment, release, production database operation, or GoalChat RabbitMQ integration was performed. The branch can be handed back for the next review/workflow step with the CI evidence above; merge and phase-exit decisions remain with the Owner.

## 19. Merged state and DEV-TASK-187 integration (2027-01-02)

Authoritative current state for this task; earlier sections (§9–§18) remain as-of-date evidence and their "PR #95 OPEN / Draft / Unmerged" lines are superseded.

- **PR #95 merged:** `Idevance/ai-pm` PR #95 (head `feat/dev-task-176-v04-greenfield-20261229` @ `f4151997f`) was **squash-merged** to `master` on 2026-12-30T10:23:08Z as `069c429bb3fdd94ca19753a15ba09acd3f184af5`. `tree(069c429bb) == tree(f4151997f)` (empty diff), so `master` carries the full 176 V0.4 greenfield implementation.
- **PR #98 merged into the task branch (stacked, not into `master`):** DEV-TASK-187 Context Provider (`feat/dev-task-187-context-provider` @ `809eba223`) was merged into `feat/dev-task-176-v04-greenfield-20261229` on 2027-01-02T04:01:11Z as `4c5ef123a2051950b898d8b8bd7299c85c412c08`; `tree(4c5ef123a) == tree(809eba223)`.
- **`master` has moved on:** at handoff `master` head is `be1395db2` (PR #97), 9 commits after the PR #95 squash (goal-chat phase split refactor, CUT drafts / candidate intake, ssh-keys, GoalChat title). The 176 branch is therefore 160 commits ahead / 10 behind relative to `master` (master side = the PR #95 squash commit + the 9 subsequent commits; `merge-base` `b92a14185`).
- **Combined baseline verification at `4c5ef123a`:** `cargo check --workspace --all-targets` passes; 8 goal_chat test binaries total **101 passed / 0 failed**; 187's 11-file diff (`f4151997f..4c5ef123a`, +4302/−132) contains two commits added after the last PR #98 review (`6e514c34b` hard-limit fix, `809eba223` formatting) and the merge commit itself.
- **CI:** PR #98 never received automatic CI because `CI Tiered` only auto-triggers on `pull_request` targeting `master` and PR #98 targeted the task branch. Manual `workflow_dispatch` runs: `53242043586` on `6e514c34b` failed `public-registry-build`; `53243942236` on `809eba223` succeeded (Tier 2); `53251068782` on `4c5ef123a` (dispatched 2027-01-02T04:57Z) **succeeded** — triage, `public-registry-build`, workspace doctests, `windows-mirror-lock`, `linux-test-archive` and all four Linux full-test shards green; three affected-closure jobs skipped by Tier 2 selection (skipped ≠ passed). See the integration acceptance record for details.
- **Merge path:** a merge dry-run of `4c5ef123a` into `master@be1395db2` conflicts in 4 files (`apps/pm-api/src/pm_goal_chat.rs`, `apps/pm-api/tests/pm_goal_chat.rs`, `goal_chat/discussion.rs` add/add, `goal_chat/orchestration.rs`). Recommended path is a fresh branch from `master` carrying the 187 change set, not merging this task branch.
- **Governance:** no merge of the task branch into `master`, no deployment, no production/Alpha database operation was performed or authorized by this update. Independent review and Owner acceptance remain required; see [integration acceptance record](../../../result/DEV-TASK-176/INTEGRATION-ACCEPTANCE-WITH-187-2027-01-02.md) and [independent review handoff](../../../result/DEV-TASK-176/INDEPENDENT-REVIEW-HANDOFF-DEV-TASK-176-187-INTEGRATION.md).
- **Still open from 176:** Timeline runtime ACL gap (§13 / §18.5, AC-176-02) is unchanged and not covered by PR #95 CI; baseline rustfmt drift (`cut_dispatch.rs` / `projc_read_client.rs`, R-4=B) remains unaddressed.
- **Independent review and remediation (2027-01-02):** the independent review of the combined 176×187 baseline at `4c5ef123a` (dev-ai-om PR #81, record `result/DEV-TASK-176/INDEPENDENT-REVIEW-RECORD-4c5ef123a.md`) returned `REQUEST CHANGES` — P1-01 (soft-deleted Project Requirement exposure in Product `work_items`), P2-01…P2-06, P3-01…P3-03. Fix commit `b38053d6c34e3240002de18ed7c030709bb5da91` is on ai-pm branch `fix/dev-task-176-187-independent-review-remediation` (base `4c5ef123a`; 4 files, +1556/−128; production code + tests only). Regression tests added for every P1/P2 finding; 8 goal_chat test binaries **111 passed / 0 failed** locally; exact-HEAD `CI Tiered` run `53259691726` **success**. Full report: [INDEPENDENT-REVIEW-REMEDIATION-b38053d6c.md](../../../result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-b38053d6c.md). P3-02 (intermittent workspace-race flake) remains an unclassified observation and P3-03 (section order 1→2→3→5→6→4→7) was confirmed against design candidate §5 (line 164) to be intentional, not a defect.
- **Second review and P2-03 remediation (2027-01-02):** the second independent review of `b38053d6c` (dev-ai-om PR #82, branch `review/dev-task-176-187-second-independent-review-b38053d6c` @ `8dfec3ce`, record `result/DEV-TASK-176/SECOND-INDEPENDENT-REVIEW-RECORD-b38053d6c.md`) closed P1-01, P2-01, P2-02, P2-04, P2-05, P2-06, P3-01 and returned `REQUEST CHANGES` with **P2-03** as the only open finding — the invalid kind/op early return in `execute_one` bypassed `enforce_result_char_limit`, oversized request strings could reach the Context Read Manifest, and `read_result_max_chars` could be configured below the mandatory V8 outcome envelope. Fix commit `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75` is on ai-pm `fix/dev-task-176-187-independent-review-remediation` (single commit on top of `b38053d6c`; 2 files, +638/−30; production code + tests only; no P1/P2 closed-finding surfaces, no schema/migration, no contract/design changes, no P3-02/P3-03 touch). Unified outcome finalization now covers every path in `execute_context_reads`; request-controlled `kind`/`op` are bounded at parse time (rejected with the existing `invalid_context_read_request` reason, oversized raw text never enters outcome/manifest, no provider call); `MIN_READ_RESULT_MAX_CHARS` (512) normalizes too-small budgets and guarantees the worst-case mandatory V8 envelope fits. New regressions Test A–E (oversized invalid kind, oversized invalid op, unified budget on rejected/unavailable/authorization-failure paths incl. oversized provider error-code echo, minimum-budget normalization + mandatory-field preservation, multi-byte Unicode char-boundary truncation); 8 goal_chat test binaries **117 passed / 0 failed** locally; exact-HEAD `CI Tiered` run [`53264302512`](https://github.com/Idevance/ai-pm/actions/runs/53264302512) **success**. Full report: [INDEPENDENT-REVIEW-REMEDIATION-P2-03-aa70d5560.md](../../../result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-P2-03-aa70d5560.md). Status is **`READY FOR THIRD INDEPENDENT REVIEW`** — not APPROVED, not MERGE READY; no merge, no push to `master`, no deployment.
- **Third review and P2-03 revision-bound remediation (2027-01-02):** the third review found one residual P2-03 edge on `aa70d5560` — provider-sourced `ReadOutcome.revision` (kb_doc read) had no length limit, so the serialized outcome could still exceed the effective per-result budget after `enforce_result_char_limit` handled `result` and `reason`. Fix commit `70d8ac5d7a026acf658d8cd7e453d6930f0ae996` is on ai-pm `fix/dev-task-176-187-independent-review-remediation` (single commit on top of `aa70d5560`; 2 files, +275/−32; only `context_provider.rs` + its test file; no budget enlargement or redefinition, no schema/migration/contract change, no P2-05/P3-02/P3-03 touch): new `MAX_REVISION_CHARS = 64` with application-boundary normalization at the single provider-revision entry point (kb read; oversized revisions char-truncated before entering any outcome/manifest, disclosed via the existing `truncated` flag, `status="ok"` preserved, no V8 field deleted), and the `enforce_result_char_limit` cascade extended (reason → revision → commit_sha) so `finalize_read_outcome` provably returns an outcome within the effective budget on every path. Provider-sourced outcome fields audited: `result` (shrinkable), `reason` (cascade since second round), `revision` (bounded this round), `commit_sha` (local git rev-parse, bounded; cascade covers defensively), `authorization` (server-side static predicates); `ResolvedDomainObject.authority_version` is pack-side data covered by the separate pack budget (checked, untouched). New regressions R-1/R-2 (4,000-char revision incl. manifest + V8-fields + normal-revision-unaffected assertions; 4,000-char multi-byte revision char-boundary truncation incl. MIN-budget variant); 8 goal_chat test binaries **119 passed / 0 failed** locally; exact-HEAD `CI Tiered` run [`53267209458`](https://github.com/Idevance/ai-pm/actions/runs/53267209458) **success**. Full report: [INDEPENDENT-REVIEW-REMEDIATION-P2-03-REVISION-70d8ac5d7.md](../../../result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-P2-03-REVISION-70d8ac5d7.md). Status is **`READY FOR FOURTH INDEPENDENT REVIEW`** — not APPROVED, not MERGE READY; no merge, no push to `master`, no deployment.
