# DEV-REVIEW-015 §45 — TaskPlan Materialization / Work Item Projection Independent Adversarial Review Result

- Date: 2026-12-14
- Review type: **Independent adversarial source/migration/test-source re-validation (read-only)**
- Subject: [DEV-REVIEW-015 §45 request](DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md) §45, reviewing [DEV-TASK-027 TaskPlan Materialization / Work Item Projection Audit](../../capabilities/audits/DEV-TASK-027-TASKPLAN-WORK-ITEM-MATERIALIZATION-AUDIT-2026-12-14.md) (dev-ai-om blob `c2cb9e232905535678cc1d5979c2e96ff029a9ef` at `2085459`)
- Pinned AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3` (= `origin/master` tip, re-fetched and verified during this review)
- Original report blob pins: **6/6 independently verified MATCH** against `44bd2be6` (`git ls-tree 44bd2be6 -- <path>`): `pm_write/task.rs`=`d5b973ea`, `0051_pa05_work_item.sql`=`448622a7`, `0052_issue_risk_blocker.sql`=`d24fc6b9`, `task_plan.rs`=`2f97f266`, `plan_decomposition.rs`(tests)=`54541a62`, `e2e_flow.rs`(tests)=`50f54847`
- Additional blobs independently consulted for this review (same baseline): `work_item.rs`=`659fb3d3`, `apps/pm-api/src/pm_plans.rs`=`69cc4932`, `task_products.rs`=`53fd8e69`, `command_executor/transition.rs`=`23c30d51`, `command_executor/audit.rs`=`f2c0ddd8`, `apps/pm-api/src/feeds.rs`=`7c22ac35`, `0050_task_code.sql`=`0b48a04a`, PA-05 decision doc=`37748f35`
- Tests / services / database: **NOT EXECUTED**. Test source and migration DDL only. No implementation repository modified.
- Verdict semantics: **PASS** = original claim independently confirmed from source; **PARTIAL** = confirmed with material calibration to the report's framing; **FAIL** = refuted; **NOT VERIFIED** = requires runtime.

## 1. Result summary

| §45 check | Original claim | Independent verdict |
|---|---|---|
| 1. `materialize_plan` write trace | Direct Task INSERT; no per-Task audit/WI/activity; single Plan-level record | **PASS** (every write and line range confirmed; zero WI references in the whole pinned file) |
| 2. Ordinary `create_task` comparison | Atomic INSERT→Revision→audit→ensure→activity→commit | **PASS** (sequence confirmed at lines 91–163) |
| 3. Migration / trigger search | No Task INSERT trigger writes the registry | **PASS** (49-trigger census; only `tg_task_fill_code` touches `delivery.task`, code-fill only; `notify_audit_insert` is `pg_notify` only) |
| 4. Application fallback search | No automatic registration of materialized Tasks | **PASS** (confirmed; two self-heal paths exist beyond the report's Task-Product mention — see §5) |
| 5. Intended contract / allowlist | Registration required at creation? | **PARTIAL** (adjudicated: PA-05 wires registration to five named write points; materialization is not one of them, and transition-time self-heal registration is the *designed* mechanism for objects created outside wired create paths — but PA-05 specifies no activity/audit parity for the plan producer, and none exists) |
| 6. Test-source coverage | No TaskPlan test asserts WI/audit parity | **PASS** (zero `work_item`/`audit_log` references in both pinned test files; "delivery rollup" wording verified literal) |
| 7. Impact scope | Discovery/feed/relation and audit parity, no lifecycle claim | **PARTIAL** (confirmed with calibration: registry-row absence is *transient by design*; the `created` activity and per-Task `task.create` audit are *permanently* missing) |
| 8. Counter-evidence | — | None refuting; two additions registered (§9) |
| 9. Blob / line pins | Exact pins | **PASS** (6/6 blob MATCH; all cited line ranges verified within ±2 lines) |

**Overall: TP-WI-01 is CONFIRMED at source level in all three sub-claims** (no per-Task `core.work_item` registration, no per-Task `created` activity, no per-Task `task.create` audit on the materialization path). The finding is a real producer side-effect divergence. Its impact framing needs bounded calibration (§8): the registry-row absence is PA-05's designed eventual registration and self-heals at the first `apply_task_transition`; the durable, never-repaired gaps are the `created` Activity Timeline entry and the per-Task `task.create` governance audit. Severity: **P2-class cross-domain projection parity gap** — no lifecycle, security, authorization or data-integrity impact; partially self-healing.

## 2. Check 1 — PASS: `materialize_plan` write trace

Independent walk of `crates/pm-application/src/task_plan.rs` (blob `2f97f266`), whole-file `grep -i -E "work_item|record_activity|ensure_work_item|on_task_transition"` → **zero matches**:

1. Gates 898–916: plan `status='approved'` + revision `state='approved'`; locks via `lock_plan`/`lock_plan_revision`.
2. Pre-loop existing-collection 942–958 seeds `key_to_task` with already-materialized tasks.
3. Creation loop 959–1063: Task INSERT 967–985 (direct `INSERT INTO delivery.task`, status `'draft'`, baseline pointer copied from `plan.task_plan`); acceptance criteria 987–1002; verified-repository binding 1003–1030; dependency edges 1033–1051; `task_revision::snapshot_and_insert` 1052–1060; map registration + response entry 1061–1062.
4. **Exactly one** audit write for the whole batch: `append_audit_with_after(..., "task_plan.materialized", "task_plan", Some(plan_id), {revision_id, created, existing})` at 1064–1077. No per-Task `task.create`; no Work Item call; no activity write.
5. Commit 1078; response `{created, already_materialized}` 1079.

**REST adds nothing:** `apps/pm-api/src/pm_plans.rs` (blob `69cc4932`) `materialize` handler 211–226 = `require_plan_visible` → `task_plan::materialize_plan` → return; route at 308. **No outbox emission** exists anywhere in the materialization path, so no event consumer can observe these Task creations either.

## 3. Check 2 — PASS: ordinary `create_task` is atomic across all six side effects

`crates/pm-application/src/pm_write/task.rs` (blob `d5b973ea`), one transaction begun at line 50:

- Task INSERT 91–109 → acceptance criteria 112–114 → `task_revision::snapshot_and_insert` 116–122 → `append_audit(..., "task.create", "task", Some(task_id))` 123–131 (target table confirmed: `INSERT INTO governance.audit_log`, `command_executor/audit.rs` blob `f2c0ddd8`:25) → `ensure_work_item("task", …, task_status_semantic("draft"))` 138–148 → `record_activity(..., "created", "human", …)` 149–162 → `tx.commit()` 163.

The report's "Work Item registration/activity block at approximately lines 138–166" matches (actual 138–163). All six effects commit atomically; the two producers therefore demonstrably diverge on three of them.

## 4. Check 3 — PASS: no database-level registration path exists

Full migration-tree census at `44bd2be6` (DDL source only; no live catalog):

- **49 `CREATE TRIGGER` statements** across `0001`–`0050`. Exactly one fires on `delivery.task`: `tg_task_fill_code` (`0050_task_code.sql`:54), a BEFORE INSERT trigger that only issues the `PM-NNN` business code; it performs no other writes. Neither `0051` nor `0052` defines any trigger.
- `governance.notify_audit_insert` (`0001_baseline.sql`:203–211, trigger at 6924) is an AFTER INSERT trigger on `governance.audit_log` that only executes `pg_notify('pm_audit', …)` — it registers nothing.
- `0051` (blob `448622a7`) creates `core.work_item` (19), `uq_work_item_target` (43), `ix_work_item_project` (44), `core.work_item_relation` (46), `core.work_item_activity` (74); its CHECK allowlist covers `task/requirement/adr` (per the `0052`:89 comment). `0052` (blob `d24fc6b9`) 90–94 expands the allowlist to the six registered types. Neither installs any trigger.

So no trigger, function, or event pathway writes `core.work_item` / `core.work_item_activity` as a side effect of a Task INSERT.

## 5. Check 4 — PASS, with an inventory addition: the complete self-heal path set

Production `ensure_work_item` / `ensure_work_item_for_target` callers (`work_item.rs` blob `659fb3d3`; helpers at 150 / 184):

1. **Create-time wiring (five points, PA-05 batch B):** `pm_write/task.rs`:138, `requirement.rs`:521, `design/adr.rs`:235, `issue_risk.rs`:516 (create wiring) and 557 (shared `semantic_transition`).
2. **Linking self-heals (two paths):** requirement linking `pm_write/task.rs`:753/763 — the source comment itself says "双方事项自愈注册（存量兼容）" — and Task-Product linking `task_products.rs`:519. **The original report cites only the Task-Product path; requirement linking is a second repair path it omits.**
3. **Transition hook:** `on_task_transition` (`work_item.rs`:427, self-heal at 439) — invoked from the single guarded entry `apply_task_transition` (`command_executor/transition.rs` blob `23c30d51`:196), which is called from ≥10 modules: command executor 234, delivery 853, interaction 272/285/530/599/752, review decide 382/730 and queue 258, run_context 861, run_dispatch 14, task_dependency 606, worker_command 652. Practically every lifecycle progression of any task passes through it.

**Negative results independently established:**
- No raw production `INSERT INTO core.work_item` outside `work_item.rs` (only test fixtures, `apps/pm-api/tests/team_authority_matrix.rs`:938/967).
- **No read-side self-heal:** the Work Item detail endpoint reads `core.work_item` (`work_item.rs`:797; route `feeds.rs` blob `7c22ac35`:71) and all feeds (`my_feed` 540, `project_feed` 671, `product_feed` 695) read `core.work_item_activity` exclusively. No GET path calls any `ensure_*` helper.
- No outbox event covers plan-materialized Task creation (§2), so no consumer-side registration exists.

## 6. Check 5 — PARTIAL: intended-contract adjudication (PA-05)

The governing decision record is `docs/architecture/smark-pm-architecture-decisions/PA-05-work-item-and-activity-feed.md` (blob `37748f35`):

- §PA-05-01/02: registry form adopted; Task/Requirement/ADR are explicitly registered target types; per-domain semantic mappings are declared service-side.
- §252 (batch B wiring, five write points): "`create_task`（创建即注册+created 活动）→ `apply_task_transition` 单点（**自愈注册**+状态同步+语义变化记 status_changed）→ create_requirement / create_adr → link_task_requirement". **TaskPlan materialization is not among the wired points.**
- The `ensure_work_item_for_target` doc comment states its purpose verbatim: "领域对象自愈注册：查领域标题后注册（**存量事项首次经过接线点时调用**）" — self-heal registration for existing/other-producer objects on first contact with a wiring point.

**Adjudication:** creation-time registration is wired only for the `create_task` producer; eventual registration via `apply_task_transition` is the *designed* mechanism for objects created by other producers. Therefore TP-WI-01's registry-row sub-claim is a **designed eventual-registration outcome, not a violated creation-time invariant** — the report's §7 suggestion that remediation "reproduce the same Task creation side effects transactionally" must first reconcile with this design. What PA-05 leaves genuinely unspecified is **activity/audit parity for the plan producer**, and the source shows no mechanism provides it: `ensure_work_item` writes no activity on either branch (ON CONFLICT updates only `title`/`updated_at`, 165–172), and no production `record_activity` call site ever emits `created` for a task outside `pm_write/task.rs`:149 (all nine production call sites enumerated: four create wirings, two linking paths writing relation/product activities, `add_relation`/`remove_relation` writing `relation_changed`, the transition hook writing `status_changed`).

## 7. Check 6 — PASS: test-source coverage

Both pinned test files scanned in full; nothing executed:

- `crates/pm-ai/tests/plan_decomposition.rs` (blob `54541a62`): `grep -i -E "work_item|governance\.audit|audit_log"` → **zero matches** in the entire file. `full_chain_plan_approve_materialize_ready_handoff` spans 334–507 (report: "around 335–500" ✓); `plan_lifecycle_and_resplit_preserves_materialized` (681) also exercises rematerialization and is equally unasserted.
- `apps/pm-api/tests/e2e_flow.rs` (blob `50f54847`): zero `work_item` references in the entire file. FLOW-09 materializes via REST with `task_keys: ["t1","t2"]` at ≈960–968 and asserts `created.len() == 2` at ≈975 (report: "around 960–975" ✓). The report's "delivery rollup" wording is literal, not a paraphrase: at ≈1037–1046 the test GETs `/v1/pm/projects/{id}/delivery` and asserts "every materialized task must appear in the project delivery rollup" — a `delivery.task`-derived projection, not the Work Item registry.
- No test anywhere asserts one `core.work_item` row, one `created` activity, or one per-Task `task.create` audit per materialized Task.

Incidental: FLOW-11 (≈984–1001) immediately marks the materialized tasks ready via `POST /v1/pm/projects/{id}/tasks/mark-ready` — in the designed flow, the registry self-heal therefore fires one endpoint later (§8).

## 8. Check 7 — PARTIAL: impact calibration (transient vs permanent components)

Confirmed impacts, split by durability:

1. **Transient — registry row (self-heals by design).** `prepare_handoff` gates on `status='ready'` (`task_plan.rs`, check at 1111–1114), and every ready-ing / dispatch / lifecycle path routes through `apply_task_transition` → `on_task_transition` → `ensure_work_item_for_target`. The designed S05 flow (materialize → mark-ready → handoff) therefore repairs registration one endpoint after materialization; e2e FLOW-11 exercises exactly that. During the window, `/v1/pm/work-items/{id}` 404s for the task and no feed can surface it; task lists, task detail and the project delivery rollup are unaffected (proven by FLOW-09/11 assertions passing against `delivery.*` tables).
2. **Permanent — Timeline `created` entry.** Because both `"draft"` and `"ready"` map to semantic `open` (`task_status_semantic`, `work_item.rs`:52–53), the mark-ready self-heal transition is a semantic no-op: `on_task_transition` returns before writing any activity (early return at 447–449). The first Activity Timeline entry for a plan-materialized task is its first *semantic-changing* transition (typically `claimed → running`). No production path ever backfills `created` (§6).
3. **Permanent — per-Task governance audit.** Only the Plan-level `task_plan.materialized` record exists; `governance.audit_log` never receives per-Task `task.create` rows for plan-created tasks. Consumers keying on per-Task creation audit entries see nothing.
4. **Not impacted (report's own boundaries, re-verified):** Task lifecycle status projection is intact once registered (`on_task_transition` explicitly UPDATEs status); nothing here breaks state transitions, and the finding is correctly separated from the Work Item Status Projection Audit's WI-PROJ-01/02.

## 9. Corrections and additions vs the original report

1. **(Material, impact framing)** The registry-row absence is transient-by-design (PA-05 eventual registration + ready-gate forcing the self-heal transition); the report's §1 sentence "absent from the Work Item / Activity Timeline projection until another write path happens to self-heal" is accurate but under-specifies that the *designed* flow reaches a self-heal point one endpoint later, while the activity and audit components never self-heal at all. §8 above is the calibrated statement.
2. **(Addition, Check 4)** Requirement-linking (`pm_write/task.rs`:753/763) is a second application-level self-heal path; the report names only Task-Product linking.
3. **(Addition, Check 5)** PA-05 §252's five-point wiring list is the authoritative intent record: materialization was never a wired registration point, so "restore parity by registering at materialization" is a design change to PA-05's wiring contract, not a bug fix against an existing invariant. The genuine invariant gap is activity/audit parity, which PA-05 does not address for this producer.
4. **(Minor, line ranges)** Acceptance-criteria insert loop is 987–1002 (report: 986–1000); all other cited ranges match exactly or within one line. No conclusion affected.
5. **(Addition, evidence)** The audit trail write target is confirmed `governance.audit_log` (`command_executor/audit.rs`:25), and the `audit_log_notify` trigger is `pg_notify`-only — closing the theoretical possibility of a DB-side hidden registrar.

## 10. Scope and authority notes

- This result covers **§45 only**. It does not review earlier DEV-TASK-027 audit tranches, does not accept DEV-TASK-027, does not authorize remediation, and does not activate DEV-TASK-031 / DEV-TASK-036.
- TP-WI-01 disposition per §7 of the audit stands as a **future implementation decision**, which must explicitly reconcile with PA-05's designed eventual-registration mechanism and decide activity/audit parity for the plan producer. It naturally belongs alongside the already-registered "no single Task creation funnel" producer-consolidation line in the DEV-TASK-027 task record; nothing in this review activates that work.
- All findings are **source-level reachable paths** verified against pinned blobs at `44bd2be6`. No runtime reproduction, test execution, service start, or database query was performed. Runtime feed visibility, live self-heal behavior, production row counts and live-catalog equivalence remain **NOT VERIFIED**.
- No code, schema, migration, API, test, branch or PR was changed in any implementation repository. DEV-TASK state untouched by this review beyond its own completion records in `dev-ai-om`.
- Cognition context loaded per `docs/cognition/loading-policy.md` (KB/ProjC/PC domain indexes; ProjC evidence = ai-pm `44bd2be6` objects enumerated above; PA-05 consulted as the governing product decision record).
