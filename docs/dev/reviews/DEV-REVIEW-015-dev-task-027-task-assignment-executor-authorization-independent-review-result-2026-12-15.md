# DEV-REVIEW-015 §47 — Task Assignment / Executor Authorization Independent Adversarial Review Result

- Date: 2026-12-15
- Review type: **Independent adversarial source/migration/test-source re-validation (read-only)**
- Subject: [DEV-REVIEW-015 §47 request](DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md) §47, reviewing [DEV-TASK-027 Task Assignment / Executor Authorization Audit](../../capabilities/audits/DEV-TASK-027-TASK-ASSIGNMENT-EXECUTOR-AUTHORIZATION-AUDIT-2026-12-14.md) (dev-ai-om blob introduced at `f5df940`)
- Pinned AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3` (= `origin/master` at review start; no drift)
- Cognition loading: `docs/cognition/README.md` + `docs/cognition/loading-policy.md` read; KB / ProjC / PC indexes acknowledged. Objects consulted for this task: the §47 target audit + request package, and in-repo design records of the implementation repository (`docs/project-ai-team-v2/ai-pm-ai-team-kickoff-adjudication-pack-v1.md`, `…batch-record-v1.md`) as product-intent evidence. No domain object was silently substituted.
- Source actually consulted: dev-ai-om @ `5fd46c6` (= origin/main at review start); ai-pm blobs listed in §1.
- Tests / services / database: **NOT EXECUTED**. Test source and migration DDL only. No implementation repository modified; no Task state changed; no remediation authorized.
- Verdict semantics: **PASS** = original claim independently confirmed from source; **PARTIAL** = confirmed with material calibration; **FAIL** = refuted; **NOT VERIFIED** = requires runtime or is outside source reachability.

## 1. Result summary

| §47 required check | Independent verdict |
|---|---|
| 1. Blob pins + full assignment-producer trace | **PASS** — 12/12 audit-cited blobs MATCH at `44bd2be6`; every production assignee writer traced; one producer-inventory gap registered (§2.4) |
| 2. Intended semantics of `assignee_id` | **PARTIAL** — no written manual-assignment eligibility contract exists; three independent in-repo surfaces treat `assignee_id` as the execution-subject reference; "pure business/display field" reading is not supported (§3) |
| 3. TaskReady preassigned fast path vs `resolve_role_assignee` | **PASS** — asymmetry confirmed at source; no written invariant exempts preassigned assignees from revalidation; the recovery note names manual assignment as a legitimate path without a qualification requirement (§4) |
| 4. Run claim identity chain (MCP/REST/Runner/SEM) | **PASS** — no channel binds the executing identity to `task.assignee_id`; the SEM channel carries no principal at all; Model B `claim_once` has no production caller (§5) |
| 5. Schema / migrations / triggers | **PASS** — FK is existence-only; `core.principal` is not tenant-scoped; no later migration constrains assignment targets (§6) |
| 6. Test-source coverage | **PASS** — all audited absences confirmed; an additional absence (resolver `is_active`) and a behavioral counter-example seed registered (§7) |
| 7. Counter-evidence classification | Missing assignment-validation invariant + claim-time identity-binding gap: **supported**. Intentional business-vs-executor distinction: **not established by any found contract**. Runtime exploitability: **NOT VERIFIED** (§8) |
| 8. Severity | **P2** (bounded; rationale in §9) |
| 9. Corrections to the audit | Three additions / one inventory completion; **no original subclaim refuted**; TA-01 confirmed with calibration (§10) |

Blob pin verification — **12/12 audit-cited blobs MATCH** at `44bd2be6` (`git rev-parse 44bd2be6:<path>`): `pm_write/mod.rs`=`14b9800e`, `pm_write/task.rs`=`d5b973ea`, `pm-api/src/pm_writes.rs`=`d4621c01`, `migrations/0001_baseline.sql`=`6f1e9e59`, `migrations/0041_agent_registry.sql`=`7b13d0e1`, `pm-infrastructure/src/outbox_handlers.rs`=`d6f5c0b2`, `pm-application/src/ai_roles.rs`=`80aa8fc4`, `run_dispatch/policy.rs`=`4bf04234`, `apps/pm-api/tests/pm_writes.rs`=`015e35b1`, `pm-application/tests/ai_role_dispatch.rs`=`acd092ea`, `pm-infrastructure/tests/outbox_handlers.rs`=`5e00695c`, `pm-mcp/tests/caller_ctx.rs`=`47f30db8`. All cited line ranges verified (audit's §4 "lines 103–120" covers the match tuple at 108–119; §5 "around 179–190" is exact). Additional blobs consulted: `run_dispatch/claim.rs`=`a6761b5b`, `run_dispatch/sem_dispatch.rs`=`3d320513`, `authz.rs`=`c81b9ea3`, `pm-mcp/src/caller.rs`=`79aa04ef`, `pm-mcp/src/tools.rs`=`8c819a23`, `bootstrap.rs`=`44c47995`, `command_executor/executor.rs`=`35e80e93`, `command_center/mod.rs`=`41f7faf5`, `pm-ai/src/discovery_writeback.rs`=`d27cee4a`, `apps/pm-worker/src/main.rs`=`a7860f80`, `apps/ai-pm-worker/src/main.rs`=`f51b6aa0`, `pm-application/tests/run_dispatch.rs`=`e9a2947c`, `pm-domain/src/project_member.rs`=`f7173add`, `apps/pm-api/tests/command_center.rs`=`41d0b670`, adjudication pack=`07bd31fa`, batch record=`c02d40d3`.

## 2. Check 1 — PASS: blob pins and producer trace

All audit citations re-verified at the pinned baseline:

- `CreateTaskRequest.assignee_id` (`pm_write/mod.rs`:140; struct 127–165 — the audit's 128–155 range stops at `acceptance_criteria` and omits the `goal`/`deliverables` tail, without changing any claim) and `UpdateTaskRequest.assignee_id` (`pm_write/mod.rs`:197).
- `create_task` binds `req.assignee_id` directly into the INSERT (`pm_write/task.rs`:91–109, bind at 105) after only project/title/priority/role-anchor/baseline validation (28–77). No principal-kind, active-state, membership or capability query exists anywhere in the function.
- `update_task` writes `req.assignee_id` under `FOR UPDATE` (216–222) + revision CAS (224) (UPDATE at 265–278, bind at 276). Note: `update_task` requires an explicit `status` (179–182: default `""` fails `TASK_STATUSES`), so every assignee PATCH also carries a status; the only human gate is the `draft→ready` edge (238–240). An assignee can be attached in the same PATCH that moves a task to `ready` — the eligibility question therefore lands on the TaskReady consumer, confirming the audit's framing.
- REST adapters authorize **caller + project only**: `create_task_handler` (`pm-api/src/pm_writes.rs`:182–202) uses `require_human_decision_context` (191) + `require_project_visible` (197); `update_task_handler` (204–224) uses `require_task_project` (220). Neither touches the principal named by `assignee_id`. Audit CONFIRMED.

### 2.1 Producer matrix (request check 1: "every production Task assignment writer")

| Producer | assignee behavior | Eligibility predicate applied |
|---|---|---|
| REST create/update (human face) | persists caller-supplied id | **none** (task.rs:105, 276) |
| Command channel `CreateTask` / batch import (`command_executor/executor.rs`:68–70, 798–866; INSERT 813–825) | `assignee_role` → `resolve_assignee` (executor.rs:602–603) or caller-supplied id | **membership-only**: `SELECT principal_id FROM ai.project_agent_member WHERE project_id=$1 AND role_kind=$2 LIMIT 1` (`bootstrap.rs`:435–448) — no join on `core.principal`, so **no kind, no `is_active`, no capability** (`pm-domain/src/project_member.rs`:7 documents it as "与访问权限无关") |
| TaskReady auto-resolution (`outbox_handlers.rs`:108–119 → `ai_roles.rs`:374–425) | resolver writes assignee (121–130) | **strict**: role-version tenant+project+enabled (392–393), non-revoked capability (397–399), `kind='dev_agent' AND is_active` (400–401), `ai.project_agent_member` (402–403), idle-first selection (407–415) |
| TaskReady preassigned fast path (`outbox_handlers.rs`:108–109) | `(Some(id), _) => Some(id)` trusted | **none** |
| Discovery writeback (`pm-ai/src/discovery_writeback.rs`:1265) | `assignee_id: None` — always unassigned; resolver decides later | n/a |
| TaskPlan materialization | no task creation / no assignee write (`task_plan.rs` contains no `create_task`/assignee reference) | n/a |
| MCP tools | **no assignee write surface** — `pm-mcp/src/tools.rs` reads `assignee_id` only in list-tasks output (369–407) | n/a |

Three producers, **three different predicate sets**. The audit's §8.5 open question ("do all producers share the same assignment semantics?") is answered: they do not.

### 2.2 Production wiring facts (new, sharpens §5 of the audit)

- `TaskReadyHandler` is registered in `register_all_handlers` (`outbox_handlers.rs`:453) and both worker binaries run the outbox loop (`pm-worker/src/main.rs`:39–69; `ai-pm-worker/src/main.rs`:130–141). TaskReady → Run creation is production-live.
- **SEM dispatch loop is production-live**: `dispatch_round` / `sync_round` / `release_terminal_round` are wired as the fourth loop of `ai-pm-worker/src/main.rs`:209–240 (fail-closed when `SEM_*` env is absent, 143–194). (My initial caller sweep found none — the loop is real; registering the correction to my own first pass.)
- **Model B `claim_once` has no production caller** — only tests (`run_dispatch.rs`, `project_archive.rs`, `repo_access_enforcement.rs`, `run_claim_lifecycle.rs`, `run_scope_snapshot.rs`). The only interactive claim channel at this baseline is MCP Model A (`pm-mcp/src/tools.rs`:706/718).

## 3. Check 2 — PARTIAL: intended semantics of `assignee_id`

No document found in either repository defines a manual-assignment eligibility contract, and no document declares `assignee_id` a display/business-only field. The in-repo design evidence that exists leans the **other** way — three independent surfaces treat `assignee_id` as the execution-subject reference:

1. **D-2=A scheduling adjudication** (`adjudication-pack-v1.md`:14, 82): "决策产出=写 `task.assignee_id`（或等价调度目标），后续照走现有七门与领取通道" — the assignee IS the scheduling decision output and dispatch target.
2. **Command Center** (`command_center/mod.rs`:387): "执行主体：**权威来源是 `task.assignee_id`**（`task_run.agent_id` 恒 NULL，禁用）" — the operator surface names `assignee_id` as the authoritative execution-subject source; `command_center/work.rs`:113–180 projects it into `ActiveRun.agent`; its test pins the behavior (`apps/pm-api/tests/command_center.rs`:331 `active_runs_report_the_task_assignee_as_agent`).
3. **Scheduler busyness/attribution** (`ai_roles.rs`:365–368): idle-preference and active attribution are keyed on `task.assignee_id` because `task_run.agent_id` is a reserved column with no production writes; batch record (`batch-record-v1.md`:39) calls this the "过渡口径".

The audit's caution against assuming human assignees are invalid for business purposes is sound — a human assignee persists without error today and is excluded from *execution* only by the kind gate (`policy.rs`:179–190), and the TaskReady recovery note explicitly names "人工指派" as a legitimate recovery path for `no_executor_available` (`outbox_handlers.rs`:172). But that note attaches no qualification requirement to the manual path, and no product document was found that either grants or withholds it. **The intended contract is therefore undetermined at the documentation level, while every implemented surface that consumes `assignee_id` treats it as an executor reference.** PARTIAL: semantics question is genuinely open as a product decision; the "display field" defense is not supported by any found evidence.

## 4. Check 3 — PASS: TaskReady preassigned fast path

`TaskReadyHandler` reads `status/assignee_id/ai_role_version_id/tenant_id` under `FOR UPDATE` (`outbox_handlers.rs`:72–87), gates on `status='ready'` (97–101), then applies the match at 108–119:

- `(Some(id), _) => Some(id)` — preassigned value trusted verbatim, resolver skipped, no re-validation of any predicate.
- `(None, Some(version_id))` → `resolve_role_assignee` (111–118); success writes assignee + `task_ready_assignee_resolved` audit (121–154); failure writes an active `task_waiting` row + `task_ready_skipped` audit (157–209).
- `(None, None)` → `no_assignee` skip (214–218).

The resolver (`ai_roles.rs`:374–425) enforces the five-part predicate exactly as the audit lists (§4 items 1–5 of the audit): version chain tenant+project+`pr.enabled` (392–393), non-revoked `ai_executor_capability` (397–399), `p.kind='dev_agent' AND p.is_active` (400–401), same-project `ai.project_agent_member` (402–403). Audit CONFIRMED, including the module-doc design rationale (7–14, D-2=A) and the run-creation flow consuming no assignee (107, 243–249).

On "supposed to be revalidated": no written invariant was found that exempts preassigned assignees — the only textual treatment is the recovery note (172), which presumes manual assignment is a valid way out of `no_executor_available` without stating its eligibility requirements. Whether preassigned agents must satisfy the resolver predicate is an **Owner product decision**, exactly as the audit scoped it. The source-level asymmetry itself is fully confirmed.

## 5. Check 4 — PASS: Run claim identity chain

Trace of the three channels at this baseline:

- **MCP Model A** (`pm-mcp/src/tools.rs`:694–742): `claim_task` authorizes the *caller* (`authorize` → `require_project_member` by channel scope + `resolve_project_executor`, `pm-mcp/src/caller.rs`:117–157), then calls `claim_task_run_as_client` / `claim_task_run_as`. `resolve_project_executor` (`authz.rs`:234–253) selects the project's lowest-id `ai.project_agent_member` principal of the requested kind — **additionally observed: it does not check `p.is_active`** (241–245 predicate is `am.project_id AND p.kind` only). Its output is used as the *audit actor*; it is never compared to `delivery.task.assignee_id`.
- **`claim_core` / `claim_core_in_project`** (`claim.rs`:323–409): candidate selection (441–478) has **no assignee join**; the only assignee predicate in the entire claim path is `claimability_assessment` (`policy.rs`:178–190) — verbatim `SELECT (p.kind = 'dev_agent') FROM delivery.task t JOIN core.principal p ON p.id = t.assignee_id WHERE t.id = $1` — no `is_active`, no membership, no capability, no role-version predicate. Lease issuance (937–972) writes `lease_owner` from the *caller* (`client:{device_id}` / `mcp:{client}:{token8}` / worker id) and `executor_id = COALESCE($9, executor_id)` where `$9` = `audit_actor.claimed_device_id` (962) — a **self-reported device attribution** ("自报不作凭证", comment at 961), not the assignee, not the resolved project executor.
- **SEM channel** (`sem_dispatch.rs`): same `claimability_assessment` gate (174–181), then submits `SemExecutionRequest { execution_id: run_id, request_id, prompt, harness_profile, runner_capabilities: [], supervision_mode, correlation_id: task_id }` (223–232) — **the SEM payload carries no principal at all**. Executor identity on this channel is structurally absent from the AI-PM side; whatever identity SEM's runner selection attaches is decided downstream (cross-repo; see below).

Result: on every production channel the executing identity is bound to the **caller/lease holder** (MCP) or to nothing above `run_id` (SEM), and never to `task.assignee_id`. The audit's §5 statement is CONFIRMED and sharpened: the assignee↔executor non-binding on the SEM channel is a structural property of the payload, not merely an unproven runtime behavior. Runtime consequences remain **NOT VERIFIED** (correctly not claimed by the audit). Cross-repo context, clearly out of §47 verification scope and cited from the separately audited smark-sem baseline `e242eee7`: SEM's own dispatch chain (execution_delivery INSERT / slot selection / epoch) was found unimplemented there, so the end-to-end question stays open until that repo implements and freezes the protocol.

## 6. Check 5 — PASS: schema / migrations

- `core.principal` (`0001_baseline.sql`:1222–1229): `id/kind/display_name/is_active/created_at` + kind CHECK — **no tenant column**; principals are tenant-less rows, so "tenant validation of the assignee" cannot exist at the principal level at all (the audit's phrasing is accurate).
- `delivery.task.assignee_id` (1680–1706, column at 1688): nullable UUID, no composite constraint.
- `task_assignee_id_fkey` (8434–8438): `FOREIGN KEY (assignee_id) REFERENCES core.principal(id)` — existence-only. CONFIRMED.
- `0041_agent_registry.sql` (10–29): `ai.project_agent_member` with independent tenant/project/principal FKs and PK `(project_id, principal_id)`. The task FK is not tied to it. CONFIRMED.
- Migration census: `assignee_id` appears in exactly one migration (`0001_baseline.sql`); **no later migration adds any assignment-target constraint or trigger** (checked all `migrations/` at the pinned baseline).

## 7. Check 6 — PASS: test-source coverage

Audit's §6 test claims all CONFIRMED, plus two additions:

- `apps/pm-api/tests/pm_writes.rs`: assignee appears only as NULL (343) and as the positive bootstrap `dev_agent_id` update (486, 496). Caller-side negatives exist (other-team 966, cross-tenant 978, machine credential 993/1007) — **no human/inactive/non-member/cross-project assignee negative case**, as audited.
- `ai_role_dispatch.rs`: resolver qualification positives and negatives all present (qualified positive 179; human-only 204; disabled role 217; capability-less role 250; cross-project version 328; registry positives 370/412; revoked capability 443). **Addition (new absence): no test seeds an inactive (`is_active=false`) dev_agent, so the resolver's `p.is_active` predicate (ai_roles.rs:401) has no direct negative coverage either.**
- `outbox_handlers.rs` (tests): covers unassigned/no-role skip (170), auto-resolution success (413) and no-qualified-executor waiting (467) — **no preassigned-but-unqualified-assignee bypass test**, as audited.
- `caller_ctx.rs`: claim/gate tests seed the assignee as the project's `project_agent_member` dev_agent (`seed_claimable_task`:103–118) — assignee and project executor are equal *by construction*, never asserted, and no mismatch scenario exists; `c178` (457–516) pins executor-missing → error without human fallback.
- **Addition (behavioral counter-example, test source only, not executed):** `run_dispatch.rs` PA07-IMP-009 seeds (`seed_second_ready_run`:1291–1349) insert a bare `dev_agent` principal with **no `ai.project_agent_member` row**, assign it, and the concurrent-claim tests then claim the run successfully via `claim_task_run_as_client` — the seed comment itself states only existence is needed ("assignee 必须存在，否则领取门以 no_executor_assignee 跳过", 1288–1290). This is in-repo behavioral evidence that the claim gate accepts a membership-less assignee, corroborating TA-01 item 3 from the test suite's own fixtures.

## 8. Check 7 — counter-evidence classification

- **Intentional business assignee vs executable executor distinction:** not established by any found contract; the three consuming surfaces (§3) treat `assignee_id` as the executor reference. The distinction *exists de facto* for human assignees (assignment persists; execution denied by kind gate) but as an *undocumented emergent behavior*, not a designed contract.
- **Missing assignment-validation invariant:** supported — three producers, three predicate sets, one of them empty (§2.1).
- **Claim-time identity-binding gap:** supported — no channel compares executor identity to `task.assignee_id` (§5); PA07-IMP-009 fixtures demonstrate the gate accepts a non-member assignee (§7).
- **Runtime exploitability claim:** remains **NOT VERIFIED**. Nothing in this review asserts that an inactive/non-member assignee has received a production Run, or that cross-project/cross-tenant execution is reachable: every claim path still independently authorizes its caller (project visibility/membership for MCP; fail-closed env for SEM), and project scoping is present in every gate query. No cross-tenant or arbitrary-execution vulnerability is claimed.

## 9. Check 8 — bounded severity: **P2**

Severity is assignable because both halves the audit deferred on are now settled at source level: (a) the intended-contract evidence leans to assignee-as-executor-subject (§3), so the unqualified-preassigned path is a contract gap rather than an intentional display-field design; (b) the execution chain is demonstrably not bound to the assignee (§5). Impact shape: an authorized human or the command channel can attach an inactive / non-member / capability-less / wrong-kind principal as the executable assignee of a Task; TaskReady schedules it and the claimability gate passes it on `kind` alone, while the Command Center reports that principal as the executing agent — degrading scheduling fairness/attribution and violating the system's own resolver predicate, without expanding any caller's execution authority beyond what its own authorization already grants. It is an **eligibility-consistency and identity-attribution defect**, not a privilege-escalation or cross-tenant issue. P2 (not P1): all execution channels still require independent caller authorization, and the SEM channel's end-to-end behavior is additionally blocked by the separately audited SEM-side implementation gap.

## 10. Check 9 — corrections to the audit

1. **Producer inventory completion (§2.1):** the audit's §8.5 asked whether other producers share the semantics; the command channel (`CreateTask`/batch import via `command_executor/executor.rs` + `bootstrap.rs:435–448` membership-only `resolve_assignee`) and `discovery_writeback.rs:1265` (`assignee_id: None`) were not covered. Answer: producers do **not** share semantics; three predicate sets exist, one stricter than everything the audit described.
2. **Addition:** `resolve_project_executor` (`authz.rs`:241–245) itself lacks `p.is_active` — the audit listed four asymmetries; there is a fifth on the MCP audit-actor path.
3. **Sharpening (not contradiction):** the SEM channel's assignee non-binding is structural (payload has no principal field, `sem_dispatch.rs`:223–232), and the SEM dispatch loop is production-wired (`ai-pm-worker/src/main.rs`:209–240) while Model B `claim_once` is not — the audit's neutral "claim entry points" phrasing underspecified which channels are live.
4. **Addition:** resolver `is_active` lacks direct negative test coverage, and `run_dispatch.rs` PA07-IMP-009 fixtures behaviorally demonstrate non-member-assignee claims passing.

**No original subclaim was refuted.** TA-01 is CONFIRMED as a source-level assignment/eligibility contract gap with P2 bounded severity; its "NOT VERIFIED" runtime boundary statements were accurate and are maintained.

## 11. Boundary

Read-only source/migration/test-source inspection at AI-PM `44bd2be6` (verified = `origin/master` at review start; ancestor relation checked — local clone was behind, all reads taken via `git show` at the pinned commit). No tests, services or databases were executed; no implementation repository, schema, API, test, CI, branch or PR was modified; DEV-TASK-027 state unchanged; no remediation authorized. This review closes §47 only — it does not accept DEV-TASK-027 and does not activate DEV-TASK-031 / DEV-TASK-036.
