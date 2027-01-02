# DEV-TASK-176 — Result Archive

**Task:** [DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend 实现](../../docs/开发/任务/DEV-TASK-176-HCI-01-V0.4-Goal-chat-Backend实现.md)  
**Governance:** [Issue #72](https://github.com/Idevance/dev-ai-om/issues/72)  
**Status:** Merged — PR #95 was squash-merged to `master` as `069c429bb` on 2026-12-30T10:23:08Z (tree identical to `f4151997f`); DEV-TASK-187 Context Provider (PR #98) was merged onto the task branch at `4c5ef123a` on 2027-01-02. Independent review of the combined baseline returned `REQUEST CHANGES` (P1-01; P2-01…P2-06; P3-01…P3-03); fixes for P1-01, P2-01…P2-06 and P3-01 are pushed on `fix/dev-task-176-187-independent-review-remediation` @ `b38053d6c` with status `READY FOR SECOND INDEPENDENT REVIEW` — second independent review and Owner acceptance remain required before any further `master` merge. PR #94 was closed/superseded; migration numbering is Owner-approved as 0087/0088 after 0086 was occupied by DEV-TASK-181; Timeline runtime ACL gap and overall technical Owner Acceptance for post-merge scope remain open. Entries below are historical as-of-date records — see [§ Merged state and 176/187 integration (2027-01-02)](#merged-state-and-176187-integration-2027-01-02) for current state
**Implementation repository:** [Idevance/ai-pm](https://github.com/Idevance/ai-pm)  
**Design baseline:** [DEV-TASK-174 Backend Owner acceptance](../DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md)

## Owner authorization

2026-12-27: Owner said “go” in response to the explicit request to accept the DEV-TASK-174 Backend design baseline and activate DEV-TASK-176 Backend. This authorizes only the scope in the canonical Task record. No production DB, deployment, merge, release, or Alpha rollout authorization.

## Frozen decisions

- U-5 legacy-data preservation/triage: superseded for DEV-TASK-176 by Owner greenfield correction 2026-12-29; no users or historical data, initialize V0.4 from empty database.
- U-6: Alpha has no explicit context-reference removal; references persist once created.

## Execution artifacts

- [Source preflight](PREFLIGHT-2026-12-27.md): verified current `ai-pm/master@05cbe10f`, migration inventory through 0083, Goal-chat code/test surfaces, and PR #82 boundary.
- [Executor handoff prompt](DISPATCH-PROMPT.md): prepared for the authorized implementation branch.
- [IVP route extraction — Phase 1](IVP-ROUTE-LEVEL-EXTRACTION-PHASE-1.md): verified provider router/module census and mapped current Goal-chat routes against the accepted HCI-01 V0.4 contract. Partial only; full per-route DTO/status/auth/idempotency/domain extraction and central-IVP reconciliation remain pending. No central protocol file was edited.
- [IVP Goal-chat route extraction — Phase 2A](IVP-GOAL-CHAT-ROUTE-EXTRACTION-PHASE-2A.md): extracted existing Goal-chat handlers, DTO/request shapes, global and OwnerScope authorization, error envelope, status behavior, idempotency and key state guards. Partial only; remaining provider-wide route inventory and central-IVP reconciliation are pending.
- [Provider-wide router census — Phase 2B](IVP-PROVIDER-WIDE-ROUTER-CENSUS-PHASE-2B.md): records all 54 mounted domain router modules, direct root routes and structural gaps in central IVP §§2/7/8. Exact per-route extraction for the other modules and full contract reconciliation remain pending.
- [Identity, organization and membership extraction — Phase 2C](IVP-IDENTITY-ORG-MEMBERSHIP-ROUTES-PHASE-2C.md): six modules covering principals, Teams, Team membership/onboarding, Products, Project membership and Customers. Handler-level route, request, response, authorization and error evidence recorded; some Product/Onboarding detail and service-level transaction semantics remain pending.
- [Project, Task, Execution, Run and Delivery extraction — Phase 2D](IVP-PROJECT-TASK-EXECUTION-ROUTES-PHASE-2D.md): core Project/Task/Run routes, dependency and Product acceptance semantics, repository binding, delivery and Product-owned WorkPackage routes. Full DTO/error/state extraction and service-level transaction review remain pending.
- [Governance, Review, Acceptance, Requirement, Traceability and Design extraction — Phase 2E](IVP-GOVERNANCE-REVIEW-ACCEPTANCE-DESIGN-PHASE-2E.md): current route inventory plus selected human-decision, Requirement lifecycle, milestone baseline and defect-triage semantics. Design/ADR/Plan and traceability handler contracts remain partially extracted.
- [Conversation, Context, Cognition, File and Document Processing extraction — Phase 2F](IVP-CONVERSATION-CONTEXT-COGNITION-FILES-PHASE-2F.md): exact routes and selected auth/decision/visibility semantics for conversations, context items, cognition, human consultation, interaction responses, file proxy, document processing, feeds and discovery. Full DTO/state/service extraction remains pending.

- [Peripheral DTO and service semantics — Phase 2H](IVP-PERIPHERAL-DTO-SERVICE-SEMANTICS-PHASE-2H.md): deeper request DTO, response/status, auth and application-service extraction for Team LLM/catalog, Project Imports, External Commit adoption, Devices, Outbox, AI Team Execution Policies, and Issue/Risk/Blocker. Partial source-level extraction; full response DTOs, transaction matrix, remaining modules and central-IVP reconciliation remain open.
- [Remaining peripheral route extraction — Phase 2G](IVP-REMAINING-PERIPHERAL-ROUTES-PHASE-2G.md): selected Team LLM/model governance, public bootstrap/package distribution, imports/external commits, AI roles/monitoring/policies, devices, human-attention, Issue/Risk/Blocker, visualization, repositories, Outbox, command-center and direct root routes. Partial handler-level inventory only; DTO/service/transaction, auth middleware reconciliation and full central-IVP reconciliation remain pending.
- [Central IVP reconciliation — Phase 2I](IVP-CENTRAL-PROTOCOL-RECONCILIATION-PHASE-2I.md): compares central IVP §§2/7/8 with provider evidence, classifies implemented/partial/unverified/retired surfaces, and records cross-cutting contract gaps. Partial reconciliation only; full route matrix, frontend/MCP parity and independent review remain pending. No central protocol or Backend source changes.
- [Backend route registration matrix — Phase 2J](IVP-BACKEND-ROUTE-REGISTRATION-MATRIX-PHASE-2J.md): source-pinned method/path/handler census for all 54 merged REST modules plus direct root routes. Route registration census complete; DTO/status/auth/error/pagination/idempotency/service semantics, frontend parity, MCP reconciliation and independent review remain open.
- [Goal-chat route contract extraction — Phase 2K](IVP-GOAL-CHAT-ROUTE-CONTRACT-EXTRACTION-PHASE-2K.md): source-pinned deep extraction of legacy S1 GoalChat create/list/detail, Subject list/fork/select and message read/append routes, including DTOs, OwnerScope authorization, status/error envelope, idempotency, transaction locks and comparison with the accepted V0.4 HTTP baseline. Partial only; other Goal-chat subroutes and the read-auth discrepancy remain open.
- [Goal-chat remaining route extraction — Phase 2L](IVP-GOAL-CHAT-REMAINING-ROUTES-PHASE-2L.md): source-pinned extraction of Goals, Outputs, Subject Workspace, Domain Objects/activation, working cognition/refresh, Execution/Assignments, collaboration mode, lifecycle, sender-side Handoff and retained-Output discovery. Partial only; worker/transaction depth, route-level contract reconciliation and provider-wide module extraction remain open.
- [Goal-chat transaction, concurrency and Worker fencing — Phase 2O](IVP-GOAL-CHAT-TRANSACTION-CONCURRENCY-WORKER-FENCING-PHASE-2O.md): Goal-chat-only service-level extraction of message append atomicity, Worker claim/lease/fencing, finalization, lifecycle cancellation and selected Output/Goal/Handoff transaction semantics. Partial legacy implementation inventory; no V0.4 implementation or runtime verification claimed.
- [Domain Object Activation terminal guard implementation — Phase 2R](IVP-ACTIVATION-TERMINAL-GUARD-IMPLEMENTATION-PHASE-2R.md): implements GoalChat-first row locking and active-state enforcement for activate/deactivate; adds terminal-state regression and PostgreSQL lock-race test definitions. Tests are committed; PostgreSQL integration coverage is included, and the latest Tier 2 CI run passed on the exact PR HEAD. No schema or central protocol change.
- [Domain Object Activation terminal guard technical review — Phase 2S](IVP-ACTIVATION-TERMINAL-GUARD-REVIEW-PHASE-2S.md): AI technical second-pass review of exact PR #89 HEAD; no blocking findings. This is not a Formal GitHub Review, second-human sign-off, overall Owner Acceptance, or merge authorization.
- [Independent review handoff — Phase 2T](INDEPENDENT-REVIEW-HANDOFF-PHASE-2T.md): exact-HEAD scope, independent-review checklist, known test observation, CI evidence, required reviewer output and governance boundaries. Reviewer not yet assigned; this handoff is not itself an independent review.
- [Phase 2T review-condition remediation — Phase 2U](IVP-ACTIVATION-TERMINAL-GUARD-REMEDIATION-PHASE-2U.md): replaces the simulated race with public lifecycle-service interleavings in both lock orders and scopes PostgreSQL lock-wait detection to the exact blocker. Tier 2 CI PASS on exact HEAD `1388778ae50e1bfb07814a708e17380c863cf15a` (Run [#52229984362](https://github.com/Idevance/ai-pm/actions/runs/52229984362)); targeted independent re-review completed and recorded in the linked Phase 2U review report; overall Owner Acceptance remains deferred.
- [Phase 2U independent technical review](INDEPENDENT-REVIEW-PHASE-2U.md): exact-HEAD targeted review verdict ACCEPT; F-01/F-02 RESOLVED; no open BLOCKER/MAJOR; OBS-03/OBS-04 remain P3. This is external independent technical evidence, not a GitHub Review or Owner Acceptance.
- [Overall Owner Acceptance evidence-gap assessment](OVERALL-OWNER-ACCEPTANCE-EVIDENCE-GAP-ASSESSMENT.md): revalidated PR #89 exact HEAD, two-file bounded activation-guard scope, formal-review absence and CI evidence; AC-176-01…11 matrix shows D5 is not ready because the complete HCI-01 V0.4 Backend implementation and acceptance evidence are not established by this PR. No merge/deploy authorization.
- [Gate 0 branch synchronization update](GATE-0-BASELINE-AND-DESIGN-INPUT-RECONCILIATION.md#8-pr-89-branch-synchronization-completed-2026-12-28): current master merged into PR #89 at `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`; PR is 0 commits behind, remains OPEN/Draft/Unmerged; old CI/review evidence is not attributed to the new HEAD.
- [Gate 0 baseline and design-input reconciliation](GATE-0-BASELINE-AND-DESIGN-INPUT-RECONCILIATION.md): revalidated current `ai-pm/master@601d8205`, migrations 0076–0083, DEV-TASK-174 accepted/revision-6 artifact SHAs, runtime-role shape and GoalChat source/test surfaces; found PR #89 is 3 commits behind current master. Gate 0 is partial and implementation remains on hold pending branch synchronization and complete schema/route delta inventory.
- [T-B0…T-B5 implementation inventory and execution plan](TB0-TB5-IMPLEMENTATION-INVENTORY-AND-EXECUTION-PLAN.md): confirms T-B0/T-B1/T-B2 are not implemented/evidenced, T-B3 is partial (activation guard only), T-B4 remains legacy-only, and T-B5 is partial (activation concurrency only); defines staged exit gates and preserves all governance boundaries.
- [Owner Decision Record — Phase 2U review governance](OWNER-DECISION-RECORD-PHASE-2U-GOVERNANCE.md): APPROVED 2026-12-28; D1 approved, D2 approved for DEV-TASK-176 only, D3 not commissioned, D4 acknowledged/accepted with disclosure for the governance path, D5 overall technical Owner Acceptance deferred.
- [Activation lifecycle and Member Assignment semantics — Phase 2Q](IVP-ACTIVATION-LIFECYCLE-AND-MEMBER-ASSIGNMENT-PHASE-2Q.md): reconciles Domain Object activate/deactivate with the accepted terminal-write guard and extracts member_team Assignment plan validation, Worker fencing/state transitions, cancellation and the read-only REST projection. Confirms an activation lifecycle contract gap; source extraction only, no Backend code or protocol changes.
- [Goal-chat orchestration, cognition refresh and Domain Object activation — Phase 2P](IVP-GOAL-CHAT-ORCHESTRATION-COGNITION-ACTIVATION-PHASE-2P.md): source-pinned extraction of single-lead/member-team orchestration, worker claim discipline, non-authoritative cognition digest/CAS, refresh lifecycle/fencing, and Domain Object activation/resolution. Partial legacy inventory; flags the missing active-GoalChat guard on activation for contract reconciliation and tests.
- [Identity, Project and Task route extraction — Phase 2M](IVP-IDENTITY-PROJECT-TASK-ROUTE-EXTRACTION-PHASE-2M.md): source-pinned route/auth/error extraction for principal self/admin, Team membership, Project membership/lifecycle, Task ownership-aware reads/schedule/manual completion, Task-Repository binding, dependencies and Task-Product/acceptance. Partial only; Product/Project info, service-level transaction depth and remaining modules are open.
- [Product, Project Info, Execution and WorkPackage route extraction — Phase 2N](IVP-PRODUCT-PROJECT-EXECUTION-WORKPACKAGE-ROUTES-PHASE-2N.md): source-pinned extraction of Product ownership/membership/lifecycle/links, Project Info, Execution read projections and Product-rooted WorkPackage routes. Partial only; service-level transaction, concurrency/idempotency and DTO details remain open.

**Implementation branch:** [`feat/dev-task-176-hci01-v04-backend-sync-20261228`](https://github.com/Idevance/ai-pm/tree/feat/dev-task-176-hci01-v04-backend-sync-20261228) @ `07cfa5b244222bbc27ab29cd882e281bf7b847ef` (PR #94 HEAD; OPEN / Draft / Unmerged; based on `master@99134509`). PR #89 is closed as superseded.

| Artifact | Status |
|---|---|
| Source baseline audit / branch and migration inventory | Pending |
| Capability roles + trusted ODR verification | Pending |
| Migration 0087 / Owner triage runbook / migration 0088 | Pending |
| Backend domain/application/API/worker implementation | Pending |
| BT/CT + real PostgreSQL concurrency/migration suites | Pending |
| Tiered CI / PA-08 exact-head evidence | Pending |
| Phase 2U independent exact-head technical review | ACCEPT — F-01/F-02 RESOLVED; Formal GitHub Review not submitted; overall Owner Acceptance deferred |
| Final acceptance package | Pending |

Do not interpret pending items as passed. Every test result must identify the exact implementation SHA and actual PostgreSQL environment.

## Phase 2U governance decision

Owner approved [ODR-176-GOV-2U](OWNER-DECISION-RECORD-PHASE-2U-GOVERNANCE.md) on 2026-12-28. The decision distinguishes Independent Technical Review, Formal GitHub Review and Owner Acceptance; permits the Phase 2U report as substitute technical-review evidence for DEV-TASK-176 / PR #89 only; does not commission another different-model review; and explicitly acknowledges the skipped CI jobs, unavailable per-job logs and absence of local PostgreSQL runtime execution. Overall Owner Acceptance of PR #89 is deferred. Formal GitHub Review was not submitted and no GitHub APPROVE exists. PR #89 remains OPEN / Draft / Unmerged.


## Gate 0 refresh — accepted design blobs and exact-head CI (2026-12-28)

See [Gate 0 baseline and design-input reconciliation](GATE-0-BASELINE-AND-DESIGN-INPUT-RECONCILIATION.md) §15.

- PR #89 synchronized HEAD: `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`.
- Exact-head CI Run [52247176011](https://github.com/Idevance/ai-pm/actions/runs/52247176011): **completed / success**, 9 jobs SUCCESS, 3 Tier-1 affected-closure jobs SKIPPED, 0 failed. Skipped jobs are not PASS.
- Owner-accepted physical model, migration candidate and traceability matrix remain pinned to their original accepted blobs. Their current R6 blobs differ and are not automatically accepted. The R6 HTTP contract blob `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf` is the only R6 replacement explicitly accepted by the Owner acceptance record.
- Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**. Full DDL semantics, query-level lock graph, route DTO/auth/error/idempotency matrix and migration role/fixture plan remain open.
- No 0084/0085 SQL authored or executed; no Alpha/production DB access; PR #89 remains OPEN / Draft / Unmerged; no merge/deploy/release or DEV-TASK-177 activation.


## Gate 0 schema and lock-graph progress (2026-12-28)

The Gate 0 report now includes:
- §16 first-pass GoalChat DDL manifest for migrations 0076–0083, with exact source blob pins and 14 GoalChat tables identified across 0076/0078/0083.
- §17 first-pass transaction/lock sequences across 11 GoalChat application modules. GoalChat-first paths are identified, as are Execution-first fenced append paths and orchestration/helper paths that still require complete call-chain tracing.

These are source-level inventories, not a live database catalog snapshot or proof of deadlock freedom. Full FK/index/delete-action semantics, implicit row-lock ordering, every public transaction call chain and route-contract comparison remain open. Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**; no 0084/0085 SQL has been authored or executed.


## Gate 0 provider route contract progress (2026-12-28)

Gate 0 report §18 now pins the current provider router (ai-pm/master@601d8205, blob 7c58d8c...) against the current R6 HTTP contract candidate (blob ba3af590..., the R6 HTTP replacement explicitly accepted in the Owner acceptance record).

- Confirmed V0.4 Discussion list/detail/timeline/context-reference routes, Discussion-scoped message/reference writes, Subject direction/conclusion pointers, naming and abolition routes are absent from the current provider router.
- Confirmed legacy fork/select/Subject-message/GoalChat-message paths require replacement or retirement; Subject creation keeps its path but changes semantics and idempotency.
- Recorded retained Goal/Output/Workspace/Domain Context/cognition/refresh/Execution/member-team/lifecycle/handoff/discovery surfaces and the requirement to preserve DEV-TASK-168 fencing.
- Service-level auth, exact DTO/status/error/idempotency and transaction proof remain open; this is not completed implementation or full route review.

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**. No 0084/0085 SQL authored or executed; no database access; PR #89 remains OPEN / Draft / Unmerged.


## Gate 0 schema constraint progress (2026-12-28)

Gate 0 report §19 expands the 0076–0083 source census: core GoalChat composite tenant anchors, lifecycle/JSON/lease checks, partial unique indexes, default NO ACTION deletion behavior, DEV-TASK-168 assignment constraints, and adjacent 0079–0082 migration effects are now recorded. It also identifies invariants that remain application-level (including assignment DAG acyclicity and member catalogue membership).

This remains a source-level declaration audit, not a live catalog verification or proof of migration safety. Full column/default inventory, exact query/index use, accepted-model semantic reconciliation and isolated PostgreSQL rehearsal remain open. Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**; no 0084/0085 SQL has been authored or executed.


## Gate 0 R6 design-blob reconciliation (2026-12-28)

Gate 0 report §20 records exact comparison against the original Owner-accepted DEV-TASK-174 artifacts. The physical-model substantive body is unchanged; the R6 migration candidate's four fenced SQL blocks are byte-identical to the accepted version, with only an added D32-1 inventory/backup/restore precondition in prose. The R6 traceability changes align Vue 3 and DEV-032 status; all BT/CT/FT tests remain defined, not executed.

The R6 physical-model and migration file blobs have not themselves been separately accepted as replacement blobs in the Owner record. The differences are currently classified as DEV-032 alignment and version-pinning/governance gap, not a discovered SQL semantic delta. Gate 0 still remains **PARTIAL — IMPLEMENTATION HOLD** pending transaction-lock graph, complete route/service proof and exact PR-head validation. No SQL was authored or executed.


## Gate 0 transaction/lock graph progress (2026-12-28)

Gate 0 report §21 expands the explicit lock-order map for lifecycle, Execution claim/finalize, context-manifest append, cognition refresh, Goal/Output writes, member orchestration and assignment paths. It distinguishes explicit row locks from UPDATE target-row locks and `EXISTS` fencing predicates. It also flags Output update's read/write race and the need to inspect helper call chains and PostgreSQL implicit FK locks.

No deadlock-freedom claim is made. The graph remains partial pending helper expansion, all public entry-point call chains, exact synchronized PR-head review and independent-session concurrency tests. Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**.


## PR #89 synchronized HEAD recheck (2026-12-28)

Live GitHub metadata confirms PR #89 remains OPEN / Draft / Unmerged at `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`, based on current master, ahead 9 / behind 0. The two PR patch files are byte-identical to the previously reviewed Phase 2U blobs. Exact-HEAD CI has 9 successful checks and 3 skipped affected-closure checks; skipped is not PASS. GitHub formal Reviews API remains empty. This verifies patch continuity and current CI metadata, not a fresh independent review of the whole synchronized tree. Owner Acceptance remains deferred.


## Gate 0 helper call-chain expansion (2026-12-28)

Gate 0 report §23 now expands helper-level lock behavior using source-pinned current `ai-pm/master` modules:
- Output create/retain helpers rely on caller-held GoalChat locks; `update_output` is confirmed to update Output after an earlier active-state read without taking the GoalChat lock, leaving a terminalization race.
- Member assignment fencing EXISTS predicates do not themselves lock the parent Execution row. Resume is Execution-first; individual assignment state updates lock MemberAssignment as their target row, creating a different write-lock order from GoalChat terminalization.
- Refresh successful finalize is GoalChat → Subject digest CAS UPDATE → cognition_refresh UPDATE; claim is GoalChat → cognition_refresh. Heartbeat/finish are single-row fenced writes.
- Member audit append runs in the caller transaction after domain updates; shared `pm_write::append_audit*` lock effects remain to be expanded.

These findings refine the static lock graph but do not prove deadlock or runtime behavior. Remaining Gate 0 work includes exact digest helper SQL/callers, shared audit helper internals, the remaining public entry points, and reconciliation against candidate 0084/0085 lock protocol plus independent-session PostgreSQL tests.

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**. No 0084/0085 SQL authored or executed; no database access; PR #89 remains OPEN / Draft / Unmerged; no merge/deployment.


## Gate 0 digest and audit helper expansion (2026-12-28)

Gate 0 report §24 now pins and expands the shared digest/audit helpers:
- Cognition digest bump and CAS are Subject-row UPDATEs (target-row write locks), not pre-lock SELECTs; their callers must supply the intended parent lock order.
- Refresh finalize is GoalChat → Subject digest CAS → cognition_refresh; Worker finalize with digest holds GoalChat → Execution before Subject digest update.
- Project/Product audit append helpers INSERT into `governance.audit_log`; they do not acquire domain aggregate locks. Audit/index/FK lock details still need catalog-level verification.

This is source-level helper expansion only. Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD** pending all caller/route/schema reconciliation and independent-session PostgreSQL tests. No 0084/0085 SQL authored or executed; no database access or ai-pm source mutation; PR #89 remains OPEN / Draft / Unmerged.

## Gate 0 — 0085 authorization TOCTOU blocker (2026-12-28)

Gate 0 report §25 expands the remaining GoalChat module inventory and compares the R6 candidate lock order with current master. It identifies **G0-TOCTOU-01 (BLOCKER)**: 0085 S0 G-2 locks GoalChat and inactive Subject rows, then reads effective triage authorization/revocation state, but does not lock the corresponding Batch/Owner Decision governance rows or enforce a database-level freeze of governance writes. Since `revoke_owner_decision` and `close_triage_batch` do not acquire GoalChat locks, a revocation/closure can commit after G-2 passes and before 0085 commits. The domain locks do not serialize those governance events.

Required before implementation: a database-enforced governance write freeze or deterministic governance-row serialization acquired before GoalChat/Subject locks; coverage must include batch open, per-row triage, decision revocation, batch close and stage-A verifier/authorizer writes. Add independent PostgreSQL session tests for both serialization orders. Do not patch candidate SQL until the protocol and lock order are designed and reviewed.

PR #89 metadata was refreshed: OPEN / Draft / Unmerged, head `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`; fetched metadata currently says `mergeable=false`. The PR body records exact-head CI 9 SUCCESS / 3 SKIPPED / 0 failed; skipped checks remain skipped. No formal review or overall Owner Acceptance is inferred.

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**. No candidate SQL or ai-pm source was modified; no database access or migration/test execution; no merge/deployment.
## Gate 0 — second 0085 quiescence TOCTOU blocker (2026-12-28)

Gate 0 report §26 identifies **G0-TOCTOU-02 (BLOCKER)**. Current 0085 S0 checks for queued/running Execution, cognition_refresh and pending/running MemberAssignment before acquiring GoalChat locks, then does not recheck after acquiring them. Existing `append_user_message` takes GoalChat FOR UPDATE and inserts Message + queued Execution in one transaction; Worker claim also takes GoalChat first. A writer can therefore commit after G-1's check but before S0 obtains the GoalChat lock, leaving the migration to proceed without a fresh quiescence check. `create_goal_chat` can INSERT a new aggregate and is not excluded merely by locking existing GoalChat rows.

This is independent of G0-TOCTOU-01 (concurrent Owner Decision revocation / batch closure). Both require a database-enforced migration maintenance gate or equivalent complete writer exclusion, acquired before the G-1/G-2 checks and held through commit. It must cover GoalChat creation, message submission, worker/refresh/assignment writes and all triage governance functions. Independent-session tests must prove both writer-first and migration-first interleavings.

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**. Do not patch 0084/0085 SQL yet; first design the shared gate, enumerate every writer, prove lock order and define deterministic PostgreSQL concurrency tests. No source/SQL/database changes or migration/test execution.
## Gate 0 — shared maintenance-gate remediation proposal

Gate 0 report §27 records a candidate remediation shape (not yet accepted): a protected singleton schema-write gate row with shared-lock BEFORE DML triggers across all runtime writer tables and all stage-A triage governance tables. 0085 would take the gate row exclusively before G-1/G-2, wait for in-flight writers, perform the checks against a serialized state, and set a durable maintenance mode so old app/triage writes remain rejected after migration commit until compatible backend deployment and an explicit gate release. The migration role bypass must be protected by database-authenticated identity, not caller-set GUC.

This mechanism is only a design proposal. It still requires exhaustive writer/role/trigger coverage, lock-order proof, rollback/deploy sequencing and independent-session PostgreSQL tests. It has not been added to or accepted in the DEV-TASK-174 candidate artifacts.

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**; no implementation or migration SQL was changed.
## Gate 0 — provider route-to-contract inventory

Gate 0 report §28 pins current provider router `pm_goal_chat.rs` and the R6 HTTP contract candidate. It maps current GoalChat/Subject/Message/Output/Domain Context/Cognition/Execution/Lifecycle/Handoff routes to retain/change/retire dispositions, and lists the missing V0.4 Discussion timeline/reference, Subject pointer/name and abolish routes. Legacy Subject message read, Subject select and GoalChat-level message append must retire or be replaced by Discussion-scoped paths.

The HTTP candidate requires opaque Discussion-bound keyset cursors, unified sequence ordering, Discussion-scoped message idempotency, context-reference creation without removal, direct-child active pointer checks, user-confirmed naming and explicit abolish preview/confirmation semantics. The provider candidate remains DRAFT. Exact Rust DTOs, per-error HTTP mapping, route-specific auth predicates and writer-gate integration remain open.

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**.


## Owner-authorized migration numbering update (2026-12-29)

The current V0.4 migration sequence is **0087** (inactive Subject triage preparation) and **0088** (formal migration). This supersedes the earlier 0086/0087 allocation because DEV-TASK-181 occupies migration 0086. The existing DEV-TASK-181 migrations 0084/0085/0086 remain untouched. This is a numbering-only update; production migration/deployment remains unauthorized.


## PR #94 — refreshed activation lifecycle candidate

PR #89 was closed as superseded because its branch fell 20 commits behind current master. The same two-file activation lifecycle guard and PostgreSQL concurrency tests were replayed on a fresh branch from current master `99134509afce69afc7e01bebadf0f25c8b4d8500`.

- New PR: [#94](https://github.com/Idevance/ai-pm/pull/94) — OPEN / Draft / Unmerged.
- Branch: `feat/dev-task-176-hci01-v04-backend-sync-20261228`.
- Exact head: `07cfa5b244222bbc27ab29cd882e281bf7b847ef`.
- Diff: only `activation.rs` and `goal_chat_domain_context.rs`.
- CI: no exact-head check run was visible immediately after PR creation; validation pending.

No migration/API/frontend/RabbitMQ or production changes. T-B0/T-B1 remain not started; this PR is only the bounded activation lifecycle fix.


## 2026-12-29 — PR #94 CI and migration-number collision

- PR #94 exact HEAD `07cfa5b244222bbc27ab29cd882e281bf7b847ef`: Tiered CI Run [52330776059](https://github.com/Idevance/ai-pm/actions/runs/52330776059) completed / success. Four Linux full-test shards, doctests, public-registry build + Clippy + migration uniqueness + formatting, and Windows mirror-lock checks succeeded; three affected-closure quick checks were skipped (not PASS).
- PR #94 remains OPEN / Draft / Unmerged. No merge or deployment.
- New master migration inventory shows DEV-TASK-181 PR #91 already occupies `0086_remove_legacy_llm_roles.sql` (blob `b869cde5bb622d3f51d743400f3870a02fd075aa`). Therefore the earlier Owner-approved DEV-TASK-176 sequence 0086/0087 is now blocked by a real collision.
- Owner confirmed on 2026-12-29: use 0087 (triage preparation) / 0088 (formal V0.4 migration). Candidate artifacts and planning references have been aligned; no migration file has been created in `ai-pm/migrations`.


## 2026-12-29 — G0 concurrency candidate refresh

The DEV-TASK-174 executable SQL candidate now includes a proposed G0 serialization lock order (revision 7): Owner decision table SHARE → all existing triage batch rows FOR UPDATE → all Owner decision rows FOR UPDATE → GoalChat table SHARE ROW EXCLUSIVE + all GoalChat rows FOR UPDATE → execution/cognition_refresh/member_assignment tables SHARE → all inactive Subject rows FOR UPDATE. G-1/G-2 checks run only after the complete lock set is held.

Source inspection at `ai-pm/master@99134509afce69afc7e01bebadf0f25c8b4d8500` confirmed that `append_user_message` locks GoalChat before creating Execution, refresh claim/finalize use GoalChat-first locking, but `request_cognition_refresh` inserts without first locking GoalChat. This is why the runtime-state table locks are included. MemberAssignment writes are also covered by its table lock.

This is **not yet a proven fix**. G0-TOCTOU-01/02 remain OPEN until independent PostgreSQL sessions verify writer-first, migration-first, existing-active-state detection, and lock-timeout fail-closed behavior. T-B0/T-B1 implementation remains NOT STARTED; no migration file was created in `ai-pm/migrations`, no DB was accessed, and no production/Alpha operation occurred.

PR #94's body was refreshed to reflect the Owner-approved 0087/0088 numbering and the unproven lock candidate. PR #94 remains OPEN / Draft / Unmerged at `07cfa5b244222bbc27ab29cd882e281bf7b847ef`.


## Owner correction — greenfield boundary (2026-12-29)

AI-PM is pre-production, has no users and has no historical data. This supersedes the earlier legacy-data preservation and inactive-Subject triage assumption for DEV-TASK-176. The 0087 triage-preparation migration is cancelled; there is no 0088 second stage. The formal V0.4 greenfield schema migration is 0087 (0086 remains DEV-TASK-181-owned and untouched). No historical inventory, backup/restore, per-row Owner triage, ODR triage verification, root archival/mapping, triage ledger, migration-wide lock protocol, or G0-TOCTOU-01/02 blocker is required. Keep normal runtime transaction integrity, execution fencing, tenant authorization and only business-required row locks. Implement and validate from an empty database.

## Merged state and 176/187 integration (2027-01-02)

Current authoritative state; earlier sections above are historical as-of-date records.

- **PR #95 merged (squash):** `Idevance/ai-pm` PR #95 head `f4151997f` → `master` as `069c429bb3fdd94ca19753a15ba09acd3f184af5` on 2026-12-30T10:23:08Z; `tree(069c429bb) == tree(f4151997f)`.
- **PR #98 merged into the task branch (stacked):** `feat/dev-task-187-context-provider` @ `809eba223` → `feat/dev-task-176-v04-greenfield-20261229` as `4c5ef123a2051950b898d8b8bd7299c85c412c08` on 2027-01-02T04:01:11Z; `tree(4c5ef123a) == tree(809eba223)`. 187 is **not** in `master`.
- **PR #94:** closed, superseded; the "current Draft activation candidate" wording in the historical sections no longer applies.
- **`master` state at handoff:** `be1395db2` (PR #97); task branch is 160 ahead / 10 behind `master` (10 = the PR #95 squash commit + 9 subsequent commits).
- **Combined baseline at `4c5ef123a`:** workspace check passes; 8 goal_chat test binaries **101 passed / 0 failed**; `CI Tiered` manual dispatch run `53251068782` on `4c5ef123a` **succeeded** (Tier 2: public-registry-build, workspace doctests, windows-mirror-lock, linux-test-archive, Linux full tests 4/4 shards; 3 affected-closure jobs skipped); the 4-conflict merge dry-run is recorded in:
  - [Integration acceptance record](INTEGRATION-ACCEPTANCE-WITH-187-2027-01-02.md)
  - [Independent review handoff](INDEPENDENT-REVIEW-HANDOFF-DEV-TASK-176-187-INTEGRATION.md)
- **Still open:** Timeline runtime ACL gap (§13 / §18.5 in the task contract); independent review of `4c5ef123a`; Owner decision on how 187 reaches `master` (recommended: fresh branch from `master`, not merging the task branch); baseline rustfmt drift (`cut_dispatch.rs` / `projc_read_client.rs`, R-4=B).
- **Not authorized / not performed:** merge of the task branch into `master`, deployment, production/Alpha database operation.
- **Independent review and remediation (2027-01-02):** independent review of `4c5ef123a` (dev-ai-om PR #81) returned `REQUEST CHANGES`; fixes for P1-01, P2-01…P2-06 and P3-01 are on ai-pm `fix/dev-task-176-187-independent-review-remediation` @ `b38053d6c` (`READY FOR SECOND INDEPENDENT REVIEW`; 111/111 goal-chat tests; exact-HEAD CI run `53259691726` success) — see [Remediation report](INDEPENDENT-REVIEW-REMEDIATION-b38053d6c.md). P3-02 (one-off workspace-race flake) remains an unclassified observation; P3-03 (section order 1→2→3→5→6→4→7) was confirmed against design candidate §5 (line 164) to be intentional, not a defect; a second independent review and Owner acceptance are still required.
- **Second review and P2-03 remediation (2027-01-02):** the second independent review of `b38053d6c` (dev-ai-om PR #82, record `SECOND-INDEPENDENT-REVIEW-RECORD-b38053d6c.md` on branch `review/dev-task-176-187-second-independent-review-b38053d6c`) closed P1-01, P2-01, P2-02, P2-04, P2-05, P2-06, P3-01 and returned `REQUEST CHANGES` with **P2-03** as the only open finding (invalid kind/op early return bypassing the single-result limiter; minimum result budget below the mandatory V8 envelope). The fix is a single commit `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75` on ai-pm `fix/dev-task-176-187-independent-review-remediation` (2 files, +638/−30; production code + tests only; closed-finding surfaces, schema/migrations, contracts and P3-02/P3-03 untouched): unified outcome finalization at the single `execute_context_reads` choke point, parse-time bounding of request-controlled `kind`/`op` (existing `invalid_context_read_request` reason, no provider call), and `MIN_READ_RESULT_MAX_CHARS` (512) budget normalization with the worst-case mandatory V8 envelope asserted. New regressions Test A–E; 8 goal_chat test binaries **117 passed / 0 failed**; exact-HEAD CI run [`53264302512`](https://github.com/Idevance/ai-pm/actions/runs/53264302512) **success** — see [P2-03 remediation report](INDEPENDENT-REVIEW-REMEDIATION-P2-03-aa70d5560.md).
- **Third review and P2-03 revision-bound remediation (2027-01-02):** the third review found one residual P2-03 edge on `aa70d5560` — provider-sourced `ReadOutcome.revision` (kb_doc read) had no length limit, so the serialized outcome could still exceed the effective per-result budget after `enforce_result_char_limit` handled `result` and `reason`. Fix commit `70d8ac5d7a026acf658d8cd7e453d6930f0ae996` on ai-pm `fix/dev-task-176-187-independent-review-remediation` (2 files, +275/−32; only `context_provider.rs` + its test file; no budget enlargement/redefinition, no schema/migration/contract change, no P2-05/P3-02/P3-03 touch): new `MAX_REVISION_CHARS = 64` with application-boundary normalization at the single provider-revision entry point (disclosed via the existing `truncated` flag, `status` semantics untouched, no V8 field deleted), and the finalizer cascade extended (reason → revision → commit_sha) so `finalize_read_outcome` provably returns an outcome within the effective budget on every path. Provider-sourced outcome fields audited (`result`/`reason`/`revision`/`commit_sha`/`authorization` all bounded; `ResolvedDomainObject.authority_version` is pack-side, covered by the pack budget, untouched). New regressions R-1/R-2 (4,000-char revision incl. manifest + V8-fields + normal-revision-unaffected; 4,000-char multi-byte revision char-boundary truncation incl. MIN-budget variant); 8 goal_chat test binaries **119 passed / 0 failed**; exact-HEAD CI run [`53267209458`](https://github.com/Idevance/ai-pm/actions/runs/53267209458) **success** — see [P2-03 revision-bound remediation report](INDEPENDENT-REVIEW-REMEDIATION-P2-03-REVISION-70d8ac5d7.md). Status is **`READY FOR FOURTH INDEPENDENT REVIEW`** — not APPROVED, not MERGE READY; no merge, no push to `master`, no deployment; fourth independent review and Owner acceptance still required.
