# PC ↔ ProjC `implements` — WP-7 Independent Readiness Review

- Date: 2026-12-16
- Governing repository: `Idevance/dev-ai-om`
- Review type: independent, source-backed static readiness review
- Status: **DESIGN PACKAGE OWNER-APPROVED — IMPLEMENTATION READINESS BLOCKED pending dynamic evidence**
- AI-PM source baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Scope: WP-0…WP-6 design package, production lock paths, API route state, and existing relevant test inventory.
- Exclusions: no code edits, DDL, migrations, database access, test execution, runtime probes, deployment, or PR creation.

## 1. Executive conclusion

The WP-1…WP-6 design package is materially more coherent after the cross-review corrections, but the implementation-readiness gate is **not passed**.

The three policy questions have now been decided by the Owner. Readiness remains blocked by dynamic evidence and remaining design gates:

1. **DEC-1 accepted:** Product `normal` only for a new ProjC `implements` assertion; `suspended`, `resuming` and `archived` reject. Historical assertions remain immutable/readable after later lifecycle changes.
2. **DEC-2 accepted:** Product→Link→Project advisory→write-operation→proposal→approval; Link withdrawal remains Link-only; proposal member-set edits preflight and lock Product→Link before proposal. PostgreSQL concurrency evidence is still required for the partial-unique Link insert interaction and the complete lock graph.
3. **DEC-3 accepted:** completed same-fingerprint replay returns the original committed receipt even after later Link withdrawal or Product lifecycle change. This is a replay, not a new publication.

WP-4, WP-5 and WP-6 are now Owner-approved design-only baselines. WP-7 remains **blocked on dynamic PostgreSQL evidence and implementation-readiness gates**; design approval is not implementation authorization.

## 2. Source-backed lock-path inventory

All source references below are from the pinned AI-PM baseline above.

| Production path | Current lock / transaction behavior | WP-7 disposition |
|---|---|---|
| `product::set_product_lifecycle` | Begins transaction; locks `core.product` with `FOR UPDATE`; checks Product Owner and allowed state transition; updates status and audit in the same transaction. | Product row is the lifecycle serialization point. A new ProjC assertion that depends on Product state must lock this row and check state while holding it. |
| `product::create_product_link` | Locks `core.product FOR UPDATE`; checks `normal`; inserts `core.product_project_link` with `ON CONFLICT ... DO NOTHING` under the active-pair partial unique index; writes audit. | Product-first is the existing order for Product/link creation. WP-5 candidate publication order aligns with this path. Actual unique-index wait behavior against a Link-first publisher must be tested, not assumed. |
| `product::end_product_link` | Locks exact Link row by ID with `FOR UPDATE`; checks TrustedHuman and Team membership; soft-writes `withdrawn_at/withdrawn_by`; audit and commit. It does not lock the Product row. | Withdrawal remains a Link-only path. It must not acquire a Product lock after holding Link. |
| `product::apply_member_change` | Locks Product row first, then relevant Product-member rows, then applies changes and audit. | Product-first aligns with candidate order. |
| `product::assert_product_active` / `task_products::add_task_product` | Locks Product row before creating Task–Product association. | Product lifecycle serialization precedent. |
| `task_products::product_gate_denied` / Run claim | Existing Run claim order is Project → Run → Task → Product. The ProjC publication path does not acquire Run/Task row locks. | No reverse mixed lock edge was identified for this pair; preserve existing Run gate ordering and include regression coverage. |
| `projc::publish_inner` | Current order is Project advisory → write-operation/idempotency → proposal `FOR UPDATE` → approval `FOR UPDATE`; it does not lock/revalidate Product or Link rows. Current `confirmed_at` is read with `SELECT now()` before authorization and before transaction/locks. | Must change for `implements`: preflight immutable pins; Product rows sorted; Link rows sorted; Project advisory; write-operation; proposal; approval; final set/hash/endpoint checks; then `clock_timestamp()` for `confirmed_at`. |
| `projc::create_relationship_draft` | Current service resolves endpoints and inserts relationship identity/revision in one transaction; it does not use the new Product-PC typed resolver or persist Product/Link provenance anchors. | New WP-4 route/service path must lock Product then Link and validate exact Product/Project/Link/target revision before committing the draft. |
| `projc::update_proposal_draft` | Locks proposal `FOR UPDATE`, normalizes candidate members, then deletes/reinserts `proposal_member`. It currently has no Product/Link lock because current members have no new provenance anchors. | Required future change: preflight candidate Product/Link IDs, lock Product→Link in sorted order, then lock proposal and revalidate the candidate set. It must not add Product/Link locks after proposal lock. |
| `projc::submit/decide/withdraw/expire` | Proposal/approval state transitions lock proposal and/or approval rows; they do not change Product/Link anchors. | Preserve current behavior; no Product/Link locks are needed if immutable member pins are unchanged. |
| `analysis_report::close_report` | Locks report row in an outer transaction, then calls domain publication through separate pool transactions; later withdraws pending proposals in the outer transaction. | Preserve the separate-transaction fact in deadlock review. No reverse Product/Link lock acquisition was found in the inspected close path. |
| `classify_projc_after_publish_err` | Short read-only transaction takes the existing ProjC publish advisory lock, then reads proposal/write-operation state. It does not acquire Product/Link rows. | No mixed Product/Link lock path in this classifier; retain advisory identity if the publish path changes. |

### Source blobs inspected

- `crates/pm-application/src/product.rs` — `a52a749c68914810737f39af366c625cf2eab757`
- `crates/pm-application/src/task_products.rs` — `53fd8e692b68f4ad82268a93c37f976ce55e1eed`
- `crates/pm-application/src/projc/publish.rs` — `346a2a1ca659ddd5ae4eb838fc66bab82944a114`
- `crates/pm-application/src/projc/proposal.rs` — `c0869270ee5fa2652e7decb97753b9ef0652a4df`
- `crates/pm-application/src/projc/relationship.rs` — `23bfcda9d696fac01fa10eac6612c01939adee0f`
- `crates/pm-application/src/analysis_report.rs` — `dc66277c4f93036541b24c7b9a18f58629359a2e`

## 3. Candidate lock contract

Subject to Owner approval, WP-5 now proposes:

```text
1. Product owner rows — distinct Product UUIDs, ascending UUID order
2. Product–Project Link rows — distinct Link UUIDs, ascending UUID order
3. Project advisory lock
4. write-operation / idempotency
5. ProjC proposal row
6. ProjC approval row
7. remaining ProjC aggregates, audit and outbox
```

- Link withdrawal is a Link-only transaction and must not acquire Product after Link.
- Product lifecycle and Product member administration remain Product-only / Product-first.
- Product PC revision membership is immutable evidence; it is not inserted into this lock sequence.
- `projc::update_proposal_draft` must be adapted so a mutable candidate member set is discovered before locks and revalidated after proposal lock.
- PostgreSQL `now()` / `CURRENT_TIMESTAMP` are transaction-start timestamps. A timestamp captured after lock waits must use `clock_timestamp()`, after final hash and endpoint checks and immediately before publication writes.

Static review does not establish a deadlock at the `ON CONFLICT DO NOTHING` partial-unique index boundary. The Product→Link order is the source-aligned candidate; deterministic PostgreSQL tests must prove or rule out the suspected blocking interaction.

## 4. Existing test evidence and gaps

Existing relevant tests are useful regression evidence but do not establish the new cross-domain contract:

- `projc_formal_chain.rs` covers ProjC formal lifecycle, human-only approval/publication, CAS failure and same-operation replay.
- `task_traceability.rs` covers Product–Project link creation and soft withdrawal behavior.
- `run_start_gates.rs` and `run_claim_lifecycle.rs` cover Product lifecycle / execution-gate serialization.
- The inspected test inventory does not contain deterministic Product→Link→ProjC publication races, Product lifecycle vs ProjC assertion publication, proposal-draft member-set edit vs publication preflight, or the new `clock_timestamp()` behavior under forced lock wait.

No tests were run during this review. WP-6 correctly requires real PostgreSQL multi-connection barrier tests for these cases; mocks and timing sleeps are insufficient.

## 5. Owner decisions — resolved 2026-12-16

### DEC-1 — Product lifecycle eligibility for a new assertion

**Recommendation:** require the target Product to be `normal` at the final ProjC publication check, while holding its Product row lock. `suspended`, `resuming` and `archived` reject a *new* assertion. A previously published assertion remains historical evidence and is not rewritten or invalidated merely because Product lifecycle later changes. Product archive does not itself withdraw the Product–Project Link.

Reason: existing Product–Project link creation and Product business-write gates accept only `normal`; Product lifecycle is serialized by the Product row lock. This is consistent with those existing rules without conflating Product PC historical revision eligibility with permission to create a new ProjC assertion.

**Owner disposition: ACCEPTED 2026-12-16.**

### DEC-2 — Global mixed-transaction lock order

**Recommendation:** approve Product→Link→Project advisory→write-operation→proposal→approval. Keep Link withdrawal Link-only. Require `update_proposal_draft` to preflight and lock Product/Link before proposal `FOR UPDATE`.

**Owner disposition: ACCEPTED 2026-12-16.** This does not waive WP-6 PostgreSQL concurrency tests.

### DEC-3 — Completed publication replay after later withdrawal/lifecycle change

**Recommendation:** a same-fingerprint replay of an already completed publication returns the original committed receipt even if its Link was later withdrawn or Product lifecycle later changed. Replay creates no new assertion and does not re-evaluate current eligibility. A new or non-completed publication must pass current eligibility checks.

**Owner disposition: ACCEPTED 2026-12-16.**

## 6. Readiness disposition

| Gate | Result |
|---|---|
| WP-0…WP-3 design baseline | Design-only; WP-3 Owner-approved |
| WP-4 REST contract | **OWNER-APPROVED DESIGN ONLY** |
| WP-5 transaction contract | **OWNER-APPROVED DESIGN ONLY**; dynamic evidence outstanding |
| WP-6 acceptance-test design | **OWNER-APPROVED TEST DESIGN ONLY**; no tests executed or added |
| Relevant source lock-path inventory | Static review completed for identified production paths; dynamic evidence missing |
| Product lifecycle policy | **DECIDED — DEC-1 accepted** |
| Mixed lock order | **DECIDED — DEC-2 accepted; dynamic evidence outstanding** |
| Completed replay policy | **DECIDED — DEC-3 accepted** |
| Implementation authorization | Not granted |

**Final status: BLOCKED — design package approved; dynamic evidence and readiness gates outstanding.** This report is a readiness review artifact, not a readiness pass. No code, DDL, migrations, tests or runtime behavior are approved by this report.


## 7. Owner decision record (2026-12-16)

The Owner explicitly accepted all three recommendations in §5:

- DEC-1: `normal` is the only Product lifecycle state eligible for a new formal `implements` assertion. Later Product lifecycle changes do not invalidate already-published historical assertions and do not automatically withdraw the Product–Project association.
- DEC-2: global mixed lock order is sorted Product rows → sorted Link rows → Project advisory → write-operation/idempotency → proposal → approval → remaining aggregates/audit/outbox. Link withdrawal remains Link-only. Proposal draft membership edits preflight and lock Product→Link before proposal lock.
- DEC-3: completed same-fingerprint replay returns the original committed receipt after later Link withdrawal or Product lifecycle change; it does not create a new assertion or re-evaluate current eligibility.

### Remaining blockers (not Owner policy questions)

1. Execute deterministic real-PostgreSQL multi-connection barrier tests required by CON-01…CON-15, especially CON-13 partial-unique-index behavior, CON-14 lifecycle serialization, CON-15 proposal member-set edit ordering, and PUB-12 `clock_timestamp()` under forced lock wait.
2. Preserve the approved WP-4/5/6 contracts as the design baseline; any newly discovered contradiction or implementation-source divergence must be documented and brought back for Owner review.
3. Reconfirm the complete mixed transaction lock graph against the implementation baseline and retain exact commit, PostgreSQL version, migration head, extension inventory, test commands and logs.

These blockers require implementation/test authorization and a suitable PostgreSQL test environment. The Owner decision itself grants neither. No tests were executed and no implementation was changed as part of recording this decision.


## 8. Owner approval of the WP-4…WP-6 design package (2026-12-16)

The Owner explicitly authorized finalization and approved the complete WP-4, WP-5 and WP-6 design package:

- **WP-4:** REST wire contract approved as design-only.
- **WP-5:** transaction/locking/publication contract approved as design-only, including DEC-1…DEC-3.
- **WP-6:** acceptance-test specification approved as test-design-only.

The package is now the canonical approved V1 design baseline in `dev-ai-om`. This does not mean implementation readiness has passed. WP-7 remains BLOCKED until the deterministic real-PostgreSQL concurrency evidence, final source-baseline verification, and all applicable release gates are satisfied. No application code, DDL, migration, test code, test execution, database operation, deployment, PR creation or merge is authorized by this design approval.

## 9. Follow-up source verification and execution attempt (2026-12-16)

A follow-up read-only verification was performed against the pinned AI-PM source baseline `f040e94126f29132b48e8d1fde293a328c12ec42`.

### Confirmed source-level divergence

- `crates/pm-application/src/projc/publish.rs` reads `confirmed_at` using `SELECT now()` before `ensure_formal_authorized`, before opening the publication transaction, and before acquiring the Project advisory lock.
- This does not satisfy the Owner-approved WP-5/WP-6 requirement to capture the assertion timestamp with `clock_timestamp()` only after all required locks and final hash/endpoint revalidation.
- This is a confirmed static source/design divergence, not a runtime test result. No production code was changed.

### Execution capability check

- The GitHub Actions workflow-run lookup for the pinned source commit with event `push` returned an empty run list.
- The available GitHub connection supports repository/file reads and workflow-run inspection, but does not expose a workflow-dispatch operation.
- The current execution session has no mounted AI-PM working tree or reachable PostgreSQL test service. Consequently, it cannot compile or execute the required real multi-connection PostgreSQL tests.
- No mock, sleep-based substitute, or inferred PASS result was used.

### Updated disposition

| Item | Result |
|---|---|
| Static source verification | PASS as a read-only inspection; PUB-12 divergence confirmed |
| CON-13 partial-unique-index interaction | BLOCKED — no real PostgreSQL execution |
| CON-14 Product lifecycle serialization | BLOCKED — no real PostgreSQL execution |
| CON-15 proposal member-set edit ordering | BLOCKED — no real PostgreSQL execution |
| PUB-12 timestamp after forced lock wait | BLOCKED — static divergence confirmed; dynamic test unavailable |
| PUB-13 completed replay after later Link/Product change | BLOCKED — no real PostgreSQL execution |
| Implementation readiness | **BLOCKED** |

The next executable step is to run the WP-6 barrier suite from an AI-PM checkout connected to the project's real PostgreSQL test database, recording the exact source commit, PostgreSQL version, migration head, extension inventory, barrier sequence, commands and logs. Any production-code correction required by the tests remains a separate authorization decision.

No application code, test code, DDL, migration, database state, deployment, PR or merge was changed or created by this follow-up.


## 10. WP-6 dynamic verification executed (2026-12-16)

The Owner-authorized WP-6 dynamic verification was executed against the same pinned baseline `f040e94126f29132b48e8d1fde293a328c12ec42`. Full result record: [WP-6 Dynamic PostgreSQL Verification Result](PROJC-IMPLEMENTS-WP6-DYNAMIC-POSTGRESQL-VERIFICATION-RESULT-2026-12-16.md). Test-only changes live in [Idevance/ai-pm Draft PR #62](https://github.com/Idevance/ai-pm/pull/62) (branch `wp6-dynamic-pg-verification-2026-12-16`, commits `c6c37c74`/`575ec7a5`/`5fc029a3`); no production code, schema, migration, deployment or merge.

| Item | Result |
|---|---|
| PUB-12 timestamp after forced lock wait | **FAIL — defect dynamically confirmed.** `confirmed_at` (03:52:23.679Z) predates advisory-lock release (03:52:23.718Z): `publish.rs` reads `SELECT now()` before authorization/transaction/locks (WP-5 §4.5 unimplemented). |
| PUB-13 completed replay after withdrawal / lifecycle change | **PASS.** Original receipt returned; no new version/audit/outbox. |
| PUB-13 new operation vs withdrawn Link | **FAIL — defect.** Different-fingerprint publication against the withdrawn Link succeeded (versions 1→2); WP-5 §4.3 step 4 eligibility absent. |
| CON-14 publication vs Product lifecycle | **FAIL — defect (both outcomes).** Publication completed while the Product row lock was held; a new assertion published on a `suspended` Product (DEC-1 unimplemented). Historical immutability face **PASS** (DB guards reject `version_member` UPDATE/DELETE and `cognition_version` anchor mutation; history readable after suspend). |
| CON-15 proposal member-set edit ordering | **FAIL — defect.** While the draft edit was blocked on the proposal lock, `FOR UPDATE NOWAIT` probes on the Product and Link rows succeeded — no Product/Link preflight (DEC-2 ordering unimplemented). Positive: approved-proposal member set is DB-anchored (INSERT/UPDATE/DELETE rejected by `trg_projc_proposal_member_anchored`). |
| CON-13 Link creation × publication | **FAIL — defect.** Publication completed while the link-creation transaction held the Product lock and an uncommitted active-link entry. Unique-index primitives **PASS** and settle the WP-5 §3 open question: the partial-unique index **does** block on uncommitted entries (commit → `DO NOTHING` skip; abort → insert proceeds), and duplicate creation serializes on the Product row lock — no reverse wait cycle is reachable on the Product-first target order. |
| Environment evidence | PostgreSQL 16.16 (`postgres:16`, extensions: `plpgsql` only), migration head `0066_fixture_team_lockdown`, Rust 1.100.0, CI run [49716344040](https://github.com/Idevance/ai-pm/actions/runs/49716344040) (tier-2 full gate; the 6 contract-target FAILs fail the suite by design and retain `WP6-EVIDENCE` diagnostics in the log). |
| Relevant regression | `projc_formal_chain`, `task_traceability`, `q10_race_closure`, `projc_model`, `projc_mirror_guards`, `run_start_gates`, `task_product_acceptance` → 28/28 PASS at CI concurrency. |

**Overall WP-6 disposition: FAIL — implementation defects demonstrated** (WP-5 transaction contract not implemented at this baseline: no Product/Link lock phases, no current-eligibility checks, `now()`-before-locks timestamp, no proposal-edit preflight).

### Updated disposition (supersedes §9 table)

| Item | Result |
|---|---|
| Static source verification | PASS as read-only inspection; PUB-12 divergence now **dynamically confirmed** |
| CON-13 partial-unique-index interaction | Index behavior **proven** (blocks on uncommitted entries; no cycle on target order); publication-side serialization **FAIL — defect** |
| CON-14 Product lifecycle serialization | **FAIL — defect** (both lock-winner outcomes); historical immutability PASS |
| CON-15 proposal member-set edit ordering | **FAIL — defect** (no preflight); member anchoring PASS |
| PUB-12 timestamp after forced lock wait | **FAIL — defect** (dynamic confirmation) |
| PUB-13 completed replay | Replay semantics PASS; new-operation eligibility FAIL — defect |
| Implementation readiness | **BLOCKED** — WP-5 contract implementation required; preserved failing tests in Draft PR #62 are the acceptance suite for that correction. A passing WP-6 suite remains necessary but not sufficient; source-baseline reconfirmation, full mixed-transaction lock-path inventory and all release gates stay open. |

No production implementation was modified by the WP-6 execution; correction remains a separate authorization decision.


## 11. WP-8 production correction executed (2026-12-16)

The Owner-authorized WP-8 production correction was executed against the re-confirmed baseline `f040e94126f29132b48e8d1fde293a328c12ec42`. Full record: [WP-8 Implementation Report](../../../result/WP-8-PROJC-IMPLEMENTS-PRODUCTION-CORRECTION/README.md); Draft PR [Idevance/ai-pm#63](https://github.com/Idevance/ai-pm/pull/63) (branch `wp8-production-correction-2026-12-16`, head `743364d9`; **Draft, not merged**).

| Item | Result |
|---|---|
| Critical dependency gate | **Triggered.** WP-3 provenance anchors (`target_product_id` / `product_project_link_id`) do not exist at this baseline (verified: migrations 0026–0066, all of `crates/`; no `pcprod.*`; draft resolver persists `implements` targets as free-text external quadruples, channel validation only). Five of six WP-6 failing tests (PUB-13c, CON-14a, CON-14b, CON-13d, CON-15a) require those columns to identify the exact Product/Link rows an `implements` member pins; the forbidden pair-lookup/Project-wide substitute was not introduced. |
| PUB-12 (WP-5 §4.5) | **FIXED and verified.** `projc::publish_inner` now captures `confirmed_at` via `clock_timestamp()` inside the transaction, after all currently required locks (advisory → write-operation → proposal → approval) and final checks, immediately before the publication writes. Local: `confirmed_at=05:02:55.006332Z > t_release=05:02:54.994612Z` (baseline defect was `03:52:23.679Z < 03:52:23.718Z`). Composes with the future WP-3 barrier (which precedes the advisory lock). |
| WP-6 acceptance suite (unweakened) | 13 run: **8 PASS / 5 FAIL** locally on PostgreSQL 16.16 (migration head 0066, `--test-threads 2`). The 5 FAILs are exactly the WP-3-gated set, unchanged in mechanism. CI tier-2 run [49723945012](https://github.com/Idevance/ai-pm/actions/runs/49723945012) completed `failure` exactly by design: 2,109 run, 2,104 passed, 5 failed (only the gate-blocked five); `pub12…` **PASS in CI** (shard 2/4). |
| Regression | Dispatch-named suites 28/28 PASS; `analysis_ledger_idempotency` + `pc_proposal` 15/15 PASS; clippy warning count unchanged; fmt clean. |
| Mixed-transaction lock-path inventory | Completed ([WP8-LOCK-PATH-INVENTORY.md](../../../result/WP-8-PROJC-IMPLEMENTS-PRODUCTION-CORRECTION/WP8-LOCK-PATH-INVENTORY.md)): no existing reverse-order Product/Link↔ProjC path (the defect class is absence of the barrier, not inversion); withdrawal/creation/lifecycle paths conformant; publication and proposal-edit gaps tracked as RC-1/RC-3 requiring WP-3. |
| WP-3 migration proposal | Produced per dispatch: [WP-3 Physical Migration Proposal V1 — PROPOSED](../../designs/PROJC-IMPLEMENTS-WP3-PHYSICAL-MIGRATION-PROPOSAL-V1-PROPOSED-2026-12-16.md) (exact DDL, order, source changes, rollback limits, test requirements, impact, Owner decisions D1–D5). **PROPOSED — not approved; not implementation authorization.** |

### Readiness disposition after WP-8

| Gate | Result |
|---|---|
| WP-6 suite | 8/13 PASS; 5 FAIL — blocked on WP-3 physical implementation approval (D1–D5) |
| Full mixed-transaction lock-path inventory | Static inventory complete at this baseline; must be reconfirmed against the corrected baseline after WP-3/WP-5 completion |
| Source baseline | Reconfirmed `f040e941` (no drift) |
| Release gates | Not satisfied |
| Implementation readiness | **BLOCKED (unchanged)** — blocked item is now exactly: Owner decisions D1–D5 in the WP-3 migration proposal, then WP-5 §4.1–§4.4/§6/§8 implementation (RC-1/RC-3), then full WP-6 re-pass and release-gate review |

No merge, deploy, schema change, or test weakening occurred in WP-8; PR #62 and PR #63 both remain open Drafts.
