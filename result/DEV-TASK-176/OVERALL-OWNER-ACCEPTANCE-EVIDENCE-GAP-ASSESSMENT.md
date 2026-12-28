# DEV-TASK-176 — Overall Owner Acceptance Evidence Gap Assessment

- **Date:** 2026-12-28 (GMT+8)
- **Assessment type:** Project Control evidence inventory; not an independent review and not an Owner Acceptance decision.
- **Task:** DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend
- **Implementation PR:** [Idevance/ai-pm#89](https://github.com/Idevance/ai-pm/pull/89)
- **Pinned implementation HEAD:** `1388778ae50e1bfb07814a708e17380c863cf15a`
- **Base SHA:** `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`
- **PR state at inspection:** OPEN / Draft / Unmerged
- **Governance authority:** [ODR-176-GOV-2U](OWNER-DECISION-RECORD-PHASE-2U-GOVERNANCE.md)

## 1. Executive conclusion

**D5 — overall technical Owner Acceptance: NOT READY / DEFERRED.**

PR #89 is explicitly a bounded Domain Object Activation lifecycle fix. Its current diff contains exactly two files:

1. `crates/pm-application/src/goal_chat/activation.rs`
2. `crates/pm-application/tests/goal_chat_domain_context.rs`

The production change serializes Domain Object activation/deactivation against GoalChat terminal transitions using a GoalChat-first row lock, requires active GoalChat state, and keeps the check and upsert in one transaction. The test change adds PostgreSQL integration coverage for terminal-state rejection and public lifecycle-service lock interleavings.

This is useful, relevant backend work, but it does not implement or evidence the complete HCI-01 V0.4 Backend scope defined by DEV-TASK-176. The PR description itself identifies the change as a bounded lifecycle fix. The result archive still lists the migration, capability roles, Owner triage, API/domain/worker implementation, full BT/CT suites and final acceptance package as pending.

The Phase 2U ACCEPT verdict remains valid only for its exact F-01/F-02 remediation scope. It must not be promoted to an overall PR or task acceptance.

## 2. Revalidated PR and review facts

- PR #89: OPEN, Draft, unmerged; title: `fix(goal-chat): guard Domain Object activation after terminalization`.
- Exact HEAD: `1388778ae50e1bfb07814a708e17380c863cf15a`.
- Changed files: exactly the two paths listed above.
- Formal GitHub Reviews API: empty array; no formal GitHub Review or APPROVE exists.
- PR scope statement: no schema/migration, HTTP API, frontend, central protocol, PR #82, production/Alpha DB or deployment changes.
- Phase 2U review evidence: targeted independent technical review ACCEPT for F-01/F-02 at the pinned HEAD; no open BLOCKER/MAJOR in that review; OBS-03/OBS-04 remain P3 observations.
- ODR-176-GOV-2U: D1 approved; D2 task-scoped substitute evidence approved; D3 not commissioned; D4 limitations acknowledged with disclosure for this governance path; D5 deferred.

## 3. CI evidence and limitations

Exact-HEAD workflow: [Run 52229984362](https://github.com/Idevance/ai-pm/actions/runs/52229984362), workflow `CI Tiered`, completed / success.

The jobs endpoint returned:
- 9 jobs completed successfully, including Change impact triage, workspace doctests, public-registry build/Clippy/rustfmt, Linux full-test archive, Windows mirror-lock, and Linux full-test shards 1/4 through 4/4.
- 3 Tier 1 affected-closure jobs completed as **skipped**: Rust quick checks, Rust tests, and Windows checks. These are not PASS.
- The shard 2/4 job and its “Run this complete-workspace test partition” step report success. Per-step status is available, but the individual job log endpoint previously returned 403; therefore individual test names/results from that shard have not been directly inspected in this evidence set.
- Local targeted compilation with `cargo test --locked -p pm-application --test goal_chat_domain_context --no-run` is compile-only evidence, not a local PostgreSQL runtime test.

Accordingly, CI is reported as the workflow's actual result with the three skipped jobs and log-access limitation disclosed. No claim is made that every affected-closure job passed or that local PostgreSQL runtime tests were executed.

## 4. Acceptance-criteria evidence matrix

| Criterion | Current evidence | Assessment |
|---|---|---|
| AC-176-01 Exact baseline | Task and ODR pin accepted baseline; current PR is limited to a lifecycle guard. | **PARTIAL** — no complete implementation-to-baseline traceability package. |
| AC-176-02 Roles and trusted ODR verification | No role/ACL/ODR-verification implementation in the two-file PR diff. | **NOT EVIDENCED** |
| AC-176-03 Migration 0084 | No migration file in PR diff. | **NOT EVIDENCED** |
| AC-176-04 Owner triage gate | No inventory, per-row Owner authorization ledger or triage execution evidence in PR diff. | **NOT EVIDENCED** |
| AC-176-05 Migration 0085 | No migration file or S12/A1–A11 catalog/ACL evidence in PR diff. | **NOT EVIDENCED** |
| AC-176-06 Concurrency/security | Phase 2U addresses the bounded activation-vs-terminalization race. It does not evidence the full BT-CONC/TXN/TOCTOU/ISO/CAP matrix. | **PARTIAL — bounded scope only** |
| AC-176-07 Timeline | No timeline model, append function, cursor or pagination implementation in PR diff. | **NOT EVIDENCED** |
| AC-176-08 API/domain | No V0.4 HTTP API/domain implementation or contract conformance package in PR diff. | **NOT EVIDENCED** |
| AC-176-09 Regression | Exact-HEAD Tier 2 workflow reports success, with 3 Tier 1 jobs skipped; complete registered BT/CT and PA-08 affected-closure evidence is not established by this PR diff. | **PARTIAL / INSUFFICIENT** |
| AC-176-10 Independent review | Phase 2U exact-HEAD targeted technical review ACCEPT for F-01/F-02; ODR permits task-scoped substitute evidence. | **SATISFIED FOR PHASE 2U SCOPE ONLY**; not overall acceptance. |
| AC-176-11 Evidence and boundaries | PR scope and CI evidence are recorded; overall result archive and final acceptance package remain incomplete. | **PARTIAL** |

“Not evidenced” means the current PR and inspected result archive do not establish the criterion; it does not assert that no related code exists anywhere in the repository. Any existing implementation must be located, mapped to the accepted baseline and tested at the exact target SHA before it can count as acceptance evidence.

## 5. Required work before D5 can be reconsidered

1. **Implementation inventory:** inspect the exact PR branch and repository state for all DEV-TASK-176 work packages T-B0 through T-B5. Build a source-pinned map of implementation files, migrations, routes, services, worker integration and tests to AC-176-01…11.
2. **Migration and data-governance evidence:** establish executable 0084/0085 migration evidence, rollback/restore evidence, capability role/ACL assertions, complete legacy-row inventory and Owner-authorized per-row triage evidence. No production/Alpha data operations are authorized.
3. **Domain/API/timeline/worker completeness:** establish accepted V0.4 contract coverage for Subject, Discussion timeline, context references, lifecycle, authorization, idempotency, Execution/Output anchoring and worker fencing.
4. **Complete test matrix:** map every registered BT/CT assertion to an executed test result at the exact final SHA; include real independent PostgreSQL sessions for required concurrency cases and migration/rollback/restore/catalog/ACL checks.
5. **CI and reproducibility:** resolve or explicitly disposition skipped affected-closure jobs; preserve exact run/job/test evidence. Directly inspect restricted logs if access becomes available, or retain the limitation explicitly.
6. **Final exact-HEAD review:** after all implementation and remediation, pin the final SHA and obtain the required independent technical review for the complete changed scope. Phase 2U's review is not a substitute for review of later or unrelated implementation.
7. **Separate Owner decision:** present the complete acceptance package and residual risks for an explicit D5 decision. Do not infer acceptance from implementation progress, CI green status or the Phase 2U review.

## 6. Governance and safety boundary

Until a separate Owner decision:
- DEV-TASK-176 remains **In Progress**.
- D5 overall technical Owner Acceptance remains **DEFERRED**.
- PR #89 remains **OPEN / Draft / Unmerged**.
- No merge, deployment, release, Alpha rollout, production database access/mutation or DEV-TASK-177 start is authorized.
- Any PR HEAD change requires SHA re-pinning and review of the changed scope, consistent with ODR-176-GOV-2U.

---
**Assessment disposition:** `D5 NOT READY — IMPLEMENTATION / EVIDENCE GAP`.
