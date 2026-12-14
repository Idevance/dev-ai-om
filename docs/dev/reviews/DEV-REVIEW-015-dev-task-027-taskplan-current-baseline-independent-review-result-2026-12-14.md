# DEV-REVIEW-015 §44 — TaskPlan Current-Baseline Revalidation Independent Adversarial Review Result

- Date: 2026-12-14
- Review type: **Independent adversarial source/migration re-validation (read-only)**
- Subject: [DEV-REVIEW-015 §44 request](DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md) §44, reviewing [DEV-TASK-027 TaskPlan Current-Baseline Revalidation](../../capabilities/audits/DEV-TASK-027-TASKPLAN-CURRENT-BASELINE-REVALIDATION-2026-12-14.md) (dev-ai-om blob `cad98ec10fa9e6ba0e72fcddbc73a9f7a457be7b` at `00732dcd`)
- Pinned AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3` (= `origin/master` tip, TEAM-COLLAB #55 merge)
- Original report blob pins: **9/9 independently verified MATCH** against `44bd2be6` (`git rev-parse 44bd2be6:<path>`): `task_plan.rs`=`2f97f266`, `pm_plans.rs`=`69cc4932`, `plan_decomposition.rs`=`989acf8e`, `pm_write/task.rs`=`d5b973ea`, `plan.rs`=`d25de03b`, `design/approval.rs`=`dfaf1aef`, `plan_decomposition.rs`(tests)=`54541a62`, `0010_design_domain.sql`=`6345eb36`, `0011_task_plan_domain.sql`=`002a4b00`
- Additional blobs independently consulted for this review (same baseline): `design/baseline.rs`=`4f739a61`, `apps/pm-api/tests/e2e_flow.rs`=`50f54847`, `crates/pm-application/tests/design_s03.rs`=`400198f0`, `apps/pm-api/src/routes.rs`=`8e9acbd5`
- Tests / services / database: **NOT EXECUTED**. Test source and migration DDL only. No implementation repository modified.
- Verdict semantics: **PASS** = original finding independently confirmed from source; **PARTIAL** = confirmed with material corrections to the report's supporting claims; **FAIL** = refuted; **NOT VERIFIED** = requires runtime.

## 1. Result summary

| §44 check | Original claim | Independent verdict |
|---|---|---|
| 1. Superseded / non-frozen baseline via direct Plan create→approve→materialize | TP-CUR-01 Confirmed | **PASS** (confirmed; DB layer adds no protection either) |
| 2. `MaterializeRequest.task_keys` silently omits prerequisite edges | TP-CUR-02 Confirmed | **PASS** (confirmed; handoff/progress readers reconstruct nothing) |
| 3. Plan decision and DesignApproval finalization span two transactions | TP-CUR-03 Confirmed | **PASS** (confirmed; no outbox/reconciliation/fault-injection mitigation; retry fails, does not reconcile) |
| 4. Migration 0010/0011 constraint census (12 tables) | TP-CUR-04 Confirmed (10+2 tables, 0 PK, 0 FK) | **PASS** (counts reproduced; full UNIQUE/CHECK/trigger census added) |
| 5. Test-source coverage of the counterexamples | No counterexample coverage | **PARTIAL** (conclusion confirmed; one supporting claim corrected — a REST e2e test does exercise `task_keys` subset, though not the omission counterexample) |

Overall: the revalidation report's four findings are accurate at source level at `44bd2be6`. Three of its supporting statements need bounded correction (§7). All findings remain **source-level reachable paths**; none is runtime-reproduced under this authorization.

## 2. Check 1 — PASS: no frozen/superseded gate anywhere on the direct TaskPlan path

Independent trace of the four stages, all at `44bd2be6`:

1. **REST create** — `apps/pm-api/src/pm_plans.rs` (blob `69cc4932`) lines 58–77: handler `create_plan` checks only `require_project_visible` (line 64) then calls the service. No baseline inspection at the adapter layer. Router mounted at `routes.rs:400` (`.merge(crate::pm_plans::router())`) with `POST /v1/pm/projects/{project_id}/task-plans` at `pm_plans.rs:287–290`.
2. **Service create** — `crates/pm-application/src/task_plan.rs` (blob `2f97f266`) lines 369–397: when `source_baseline_id` is supplied, the only query is `SELECT project_id FROM design.implementation_baseline WHERE id=$1 AND tenant_id=$2` (383–391) and the only rejection is `owner != Some(project_id)` (392–396). **No status predicate.** A baseline with `status='superseded'` passes. (Baseline status vocabulary is exactly `['frozen','superseded']` per `0010_design_domain.sql:303`; supersession is a real transition — `crates/pm-application/src/design/baseline.rs` (blob `4f739a61655707133141533451c5932c148deb53`) `supersede_baseline` lines 280–357 sets `status='superseded'` at 325/336.)
3. **Approval** — `request_plan_approval` (654–707) re-reads only the plan head row and the revision `content_hash`; no baseline query. **Correction:** it locks the *plan* head row only (`lock_plan`, 660–662); the revision hash is read by a plain `SELECT` (668–678) without `FOR UPDATE` — the original report's "locks Plan and Revision" overstates this (content immutability is provided by the `plan.task_plan_revision` guard trigger, `0011:99–101`, so the bound hash is still safe).
4. **Materialize** — `materialize_plan` (891–1080) gates on plan `status='approved'` (900–905) and revision `state='approved'` (912–916) only. It never queries `design.implementation_baseline`. Task INSERT (967–985) copies the pointer forward: `implementation_baseline_id = (SELECT source_baseline_id FROM plan.task_plan WHERE id=$6)` (line 973). `prepare_handoff` also reads `implementation_baseline_id` (1186–1191) without a status check.

**DB layer adds no protection:** `plan.task_plan.source_baseline_id` (`0011_task_plan_domain.sql:35`) is a nullable bare column — no FK, no CHECK, no trigger inspects the referenced baseline's status. The two reachable sub-cases are both confirmed as source-level paths:
- *Attached already-superseded at creation:* only the same-project check runs.
- *Superseded after approval, before materialization:* no re-read of baseline status exists between `create_plan` and `materialize_plan`.

**Contrast paths independently verified:**
- Direct Task creation `crates/pm-application/src/pm_write/task.rs` (blob `d5b973ea`) lines 55–77: rejects cross-project (67–71) and `b_status != "frozen"` (72–76).
- AI decomposition admission `crates/pm-ai/src/plan_decomposition.rs` (blob `989acf8e`) lines 61–115: baseline existence (67–76), same-project (77–81), `b_status != "frozen"` → Conflict (82–86), readiness-gate re-evaluation (106–113). The admission gate protects only the `decompose` orchestration (`pm_plans.rs:315–318` route), not the public create/approve/materialize service path — as the original report states.

## 3. Check 2 — PASS: subset materialization silently drops prerequisites

Independent walk of `materialize_plan` (task_plan.rs, blob `2f97f266`):

1. `MaterializeRequest.task_keys` declared optional at 133–141; doc comment itself calls the explicit-key form "部分重试" (partial retry).
2. Subset selection 924–938: `picked = tasks.filter(key ∈ wanted)`; the only validation is that every requested key exists in the revision (932–936). Nothing validates prerequisites.
3. Pre-loop existing-task collection 942–958: `key_to_task` is seeded **only with already-materialized tasks** of the revision.
4. Creation loop 959–1063: each selected task is inserted (967–985) and then registered into `key_to_task` (1061) — so within one call, a dependency pointing at an *earlier selected* task does get its edge.
5. Dependency insertion 1033–1051: `if let Some(dep_task) = key_to_task.get(dep)` (1034) — **no `else` branch**. If the prerequisite is neither already materialized nor selected in this call, the edge is skipped without error, warning, or audit note; the audit record at 1064–1077 carries only `created`/`existing` counts; `tx.commit()` at 1078 completes normally.
6. Counterexample reproduced logically: approved revision `T002 depends_on T001`, neither materialized, request selects only `T002` → `T002` commits with zero dependency edges. The persisted Task graph then diverges from the immutable approved Plan revision.
7. **Readers reconstruct nothing:** `prepare_handoff` counts incomplete upstreams exclusively from persisted `delivery.task_dependency` (1141–1155); `plan_progress` blocked-list likewise (1328–1337); handoff payload dependencies read the same table (1234–1253). Nothing joins back to `plan.task_plan_revision.content`.
8. The only related DB guarantee is idempotency, not graph integrity: `uq_task_plan_revision_key ON delivery.task(plan_revision_id, plan_task_key) WHERE plan_revision_id IS NOT NULL` (`0011:124–126`).

The original report's scoping is also correct: with `task_keys: None` (full materialization) every dependency edge is reachable through the loop, so the full path is not implicated.

## 4. Check 3 — PASS: split-commit window confirmed, no mitigation exists

Transaction anatomy, independently traced:

- **T1** opens at `design/approval.rs` (blob `dfaf1aef`) line 394 (`pool.begin()`), takes `FOR UPDATE` on the `design.design_approval` row (407–416), enforces `status='pending'` (417–427).
- **task_plan branch** (601–623): the source comment itself declares "计划裁决走独立事务" (602–603). `apply_plan_decision(pool, …)` is called with the **pool, not `&mut tx`** (606–613), so **T2** opens at `task_plan.rs:718` and commits at `task_plan.rs:813` (revision supersede/approve 753–788, plan status 789–798, audit 799–812).
- Only then does T1 run `finalize_approval` (614–622; UPDATE … `WHERE status='pending'` at 645–656) and commit at line 628.

Window confirmed: if `finalize_approval` errors, or T1 commit fails, or the process dies between 613 and 628, Plan+Revision are already durably `approved` (T2 committed at 813) while `design.design_approval` stays `pending`.

**Retry does not reconcile:** a retry passes the pending check (425) and re-enters `apply_plan_decision`, whose plan transition is `(approved → approved)` — absent from the `TaskPlanStatus::can_transition_to` matrix (`crates/pm-domain/src/plan.rs`, blob `d25de03b`, lines 54–62) → `Conflict "illegal plan status transition on decision"` rolls back T2; the approval row stays `pending` with no recovery path short of manual intervention.

**Mitigation search (negative results, independently executed):**
- `grep outbox` over `design/approval.rs` and `task_plan.rs`: zero hits. The outbox infrastructure exists (`pm-application/src/outbox.rs`) and is wired in other modules (delivery, intake, kb_service, pc/projc, review, run_executor) — not here.
- Repo-wide `git grep -n "reconcil"` at `44bd2be6`: only `idevance-sem-sdk` client code and an unrelated delivery-domain test (`pm-application/tests/batch5_gates_and_draft.rs:356 reconciliation_diff_is_empty_on_consistent_state`). No approval reconciliation job; `execution_read.rs:135` merely counts pending approvals for dashboards.
- Repo-wide fault-injection search: only `apps/pm-api/tests/pm_requirement_acceptance.rs` (unrelated domain).
- No background/worker path re-enters `apply_plan_decision` (its only caller is `approval.rs:606`).

## 5. Check 4 — PASS: independent migration census (DDL source evidence)

All counts below were enumerated line-by-line from the two migration files at `44bd2be6` (blobs `6345eb36` / `002a4b00`; 339 + 126 lines). **This is migration-DDL evidence only; no live database catalog was queried.**

| # | Table | PK | FK | UNIQUE constr. | CHECK | Trigger |
|---|---|---:|---:|---:|---:|---:|
| 1 | design.design (0010:40) | 0 | 0 | 1 (`design_unique_code`) | 3 | 0 |
| 2 | design.design_revision (0010:60) | 0 | 0 | 1 (`…unique_version`) | 4 | 1 (`trg_design_revision_guard`) |
| 3 | design.design_requirement (0010:120) | 0 | 0 | 1 | 0 | 0 |
| 4 | design.adr (0010:137) | 0 | 0 | 1 (`adr_unique_code`) | 3 | 0 |
| 5 | design.adr_revision (0010:159) | 0 | 0 | 1 | 3 | 1 (`trg_adr_revision_guard`) |
| 6 | design.adr_design_revision (0010:204) | 0 | 0 | 1 | 0 | 0 |
| 7 | design.adr_requirement (0010:220) | 0 | 0 | 1 | 0 | 0 |
| 8 | design.review_finding (0010:234) | 0 | 0 | 0 | 4 | 0 |
| 9 | design.design_approval (0010:259) | 0 | 0 | 0 (+1 partial unique index, 0010:286) | 4 (after 0011 rebuild) | 0 |
| 10 | design.implementation_baseline (0010:290) | 0 | 0 | 1 (`…unique_code`) | 3 | 1 (`trg_implementation_baseline_guard`) |
| 11 | plan.task_plan (0011:27) | 0 | 0 | 1 (`task_plan_unique_code`) | 3 | 0 |
| 12 | plan.task_plan_revision (0011:48) | 0 | 0 | 1 (`…unique_version`) | 4 | 1 (`trg_task_plan_revision_guard`) |
| | **Total (12 tables)** | **0** | **0** | **10** | **31** | **4** |

Additional DDL facts independently established:
- **No `PRIMARY KEY` declaration exists in either migration** — including the `id uuid DEFAULT gen_random_uuid()` columns. Identity integrity is delegated entirely to the UUID default + application writers; there is not even a row-uniqueness guarantee at the constraint level.
- No `FOREIGN KEY` / `REFERENCES` clause exists in either file.
- Partial unique indexes beyond table constraints: `uq_design_approval_pending` (0010:286, on `design_approval`) and `uq_task_plan_revision_key` (0011:124–126, on `delivery.task` — a 13th table outside the 12).
- 0011 **replaces** two `design_approval` constraints rather than adding new ones: `design_approval_kind_check` is dropped and re-added with `'task_plan'` (0011:107–108; the 0010:275 version lists only 3 kinds) and `design_approval_target_check` likewise (0011:110–116). Steady-state CHECK total 31 already reflects the rebuilt versions.
- Column additions with no constraints: `delivery.task.implementation_baseline_id` (0010:338–339), `design_approval.plan_id` (0011:105), `delivery.task.plan_revision_id/plan_task_key` (0011:120–121).

TP-CUR-04's headline numbers (0010 = 10 tables, 0011 = 2 tables, 0 PK, 0 FK; UNIQUE/CHECK/triggers present) are independently reproduced. The original report did not enumerate UNIQUE/CHECK/trigger counts; this census supplies them.

## 6. Check 5 — PARTIAL: counterexample coverage absent, one report claim corrected

Test-source inspection only; nothing executed. Coverage matrix for the four §44 scenarios:

| Scenario | Coverage | Evidence |
|---|---|---|
| Superseded baseline via direct Plan create→approve→materialize | **Absent** | Only TaskPlan test file is `crates/pm-ai/tests/plan_decomposition.rs` (blob `54541a62`). `decomposition_requires_frozen_baseline` (840–937) tests: (a) no-baseline decompose → Validation; (b) **cross-project** decompose → error — the comment at 892 admits "这里退化为：跨项目引用"; (c) no-LLM-provider → Model error. No case creates a superseded baseline; the plan path is never exercised with a non-frozen baseline. `supersede_baseline` appears in exactly one test, `crates/pm-application/tests/design_s03.rs:1031–1044`, and is combined only with direct `create_task` rejection (1045–1064 `Validation`), never with TaskPlan. |
| Partial materialization omitting a prerequisite | **Absent** | `git grep "task_keys"` over all test sources: exactly **one** hit — `apps/pm-api/tests/e2e_flow.rs:965`, which selects `["t1","t2"]` = **both** tasks of the revision (happy-path subset selection only). No test selects a dependent task while omitting its prerequisite. All four `plan_decomposition.rs` materialize calls use `task_keys: None`. No post-materialization dependency-edge assertion exists in FLOW-09/11/13 (975–1047). |
| Approval finalization failure after Plan transaction commit | **Absent** | `plan_decomposition.rs` `approved_plan` helper (287–329) drives the happy path only (`decide_approval` unwrap). No fault injection exists anywhere in the approval tests (repo-wide search returned only an unrelated requirement-acceptance test). |
| DB identity / referential integrity | **No explicit assertions** | Integration tests run migrations via `#[sqlx::test(migrations=…)]`, so the schema is exercised, but no test asserts presence or absence of PK/FK/catalog constraints. |

**Correction to the original report:** §3 of the revalidation states "materialization test cases pass `task_keys: None`; no dependent-only subset case was found" — the first half is incomplete. `apps/pm-api/tests/e2e_flow.rs` FLOW-09 (line 965) does exercise subset materialization via REST with `task_keys: ["t1","t2"]` (and the same test creates its plan **without** `source_baseline_id`, i.e. the no-baseline plan path is REST-covered). The corrected statement is: *one REST e2e test exercises subset selection, but with the full key set; no test anywhere exercises the omission counterexample.* The report's conclusion (no counterexample coverage) is unaffected.

Incidental finding worth registering: FLOW-09 proves the REST path accepts a plan with **no** baseline at all (by design, Q4), so the TaskPlan traceability chain can start entirely baseline-less, in addition to the superseded-baseline hole.

## 7. Corrections and discrepancies vs the revalidation report

1. **(Material, Check 5)** `task_keys: None` claim incomplete — see §6. Report conclusion stands.
2. **(Minor, Check 1)** `request_plan_approval` locks the plan head row only; the revision row is not `FOR UPDATE`-locked (task_plan.rs 660–678). Original text "locks Plan and Revision" is an overstatement; hash binding safety holds via the guard trigger instead.
3. **(Minor, line ranges)** `materialize` REST handler spans 210–227 (report cites 220–240, which spills into `handoff`); `apply_plan_decision` spans 711–815 with `tx.commit()` at 813 (report cites 711–800, ending just before the commit that matters for TP-CUR-03); `materialize_plan` spans 891–1080 with commit at 1078 (report cites 891–985). None of these alters any conclusion.
4. **(Addition, Check 1)** The report does not state that the DB layer is equally unprotected (`plan.task_plan.source_baseline_id` has no FK/CHECK/trigger) — established here, tightening TP-CUR-01 from "application writers depend" to "no layer enforces".
5. **(Addition, Check 4)** Exact UNIQUE/CHECK/trigger census supplied (report gave only the qualitative statement).

## 8. Scope and authority notes

- This result covers **§44 only**. It does not review earlier DEV-TASK-027 audit tranches, does not accept DEV-TASK-027, does not authorize remediation, and does not activate DEV-TASK-031 / DEV-TASK-036.
- All findings are **source-level reachable paths** verified against pinned blobs at `44bd2be6`. No runtime reproduction, test execution, service start, or database query was performed; per §44, runtime behavior of the split-commit window and of the superseded-baseline flow remains **NOT VERIFIED at runtime** and requires a separately authorized bounded reproduction.
- Migration evidence is DDL-source evidence; live-catalog equivalence is **NOT VERIFIED** (no database queried).
- No code, schema, migration, API, test, branch or PR was changed in any implementation repository. DEV-TASK state untouched.
- Cognition context loaded per `docs/cognition/loading-policy.md` (KB/ProjC/PC domain indexes; ProjC evidence = ai-pm `44bd2be6` objects enumerated above).
