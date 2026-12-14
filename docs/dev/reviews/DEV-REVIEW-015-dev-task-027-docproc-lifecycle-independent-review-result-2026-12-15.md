# DEV-REVIEW-015 §46 — Document Processing Lifecycle / Worker Concurrency Independent Adversarial Review Result

- Date: 2026-12-15
- Review type: **Independent adversarial source/migration/test-source re-validation (read-only)**
- Subject: [DEV-REVIEW-015 §46 request](DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md) §46, reviewing [DEV-TASK-027 Document Processing Lifecycle / Worker / KB Handoff Audit](../../capabilities/audits/DEV-TASK-027-DOCUMENT-PROCESSING-LIFECYCLE-AUDIT-2026-12-14.md) (dev-ai-om blob `d2a4a6bddb4a9ddeed04d2a569a781bde7e95e12`, introduced at `65a0e41`)
- Pinned AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Cognition loading: `docs/cognition/README.md` + `docs/cognition/loading-policy.md` read; KB / ProjC / PC indexes acknowledged. Objects consulted for this task: DEV-TASK-027 audit under review + §46 request package. No domain object was silently substituted; no other PC/ProjC object was required by the §46 scope.
- Source actually consulted: dev-ai-om @ `f5df94002c73f565819bcc2c40eeccceab988dc2` (= origin/main at review start; includes `6d5a128` which already fixed the §45/§46 scope-label typos in the request package); ai-pm blobs listed in §1.
- Tests / services / database: **NOT EXECUTED**. Test source and migration DDL only. No implementation repository modified; no Task state changed; no remediation authorized.
- Verdict semantics: **PASS** = original claim independently confirmed from source; **PARTIAL** = confirmed with material calibration; **FAIL** = refuted; **NOT VERIFIED** = requires runtime.

## 1. Result summary

| §46 check | Original claim | Independent verdict |
|---|---|---|
| 1. DP-LC-01 job/outbox atomicity | Terminal status and outbox event split across commits; rollback leaves mappings/status inconsistent; parse-path comment contradicted by code | **PASS** (all four paths traced; failure window and unrecoverability confirmed; two extensions registered, §8) |
| 2. DP-LC-02 in-flight cancellation | Cancelled parse job retains artifacts/mappings; OCR/compare/export emit completed regardless of `finish_job` result; `fail_job==false` conflation emits failed for cancelled jobs | **PASS** (every branch confirmed; one extension registered, §8) |
| 3. DP-LC-03 lease fencing | No owner predicate / fencing token / heartbeat on finish/fail; stale worker can finalize or clear a reclaimed lease | **PASS** (reachable path confirmed; runtime timing NOT VERIFIED as the audit itself disclosed; two extensions registered, §8) |
| 4. Test coverage | No test covers outbox failure after terminal status / cancel-after-claim / terminal events after cancellation / stale-worker writes | **PASS** (all four absences confirmed against both pinned test files; see §5 matrix) |
| 5. Boundary controls | DocProc handler log-and-ack is an explicitly documented P1 deferral; KB ingestion is draft-only with confirmation-time checksum revalidation | **PASS** (both confirmed; one wiring observation added, §7) |

**Overall: DP-LC-01 / DP-LC-02 / DP-LC-03 are all CONFIRMED at source level. No audit claim was refuted.** The audit's reachability framing (source-level reachable; runtime NOT VERIFIED) is accurate and honest. Independent severities (my assignment, not the audit's): DP-LC-01 **P2**, DP-LC-02 **P2**, DP-LC-03 **P2** — rationale in §9.

Blob pin verification: **9/9 request-pinned blobs MATCH** at `44bd2be6` (`git rev-parse 44bd2be6:<path>`): `0016_docproc_domain.sql`=`5a1691b3`, `0017_kb_docproc_source_ref.sql`=`30aaa331`, `docproc_service.rs`=`246b56ae`, `docproc_worker.rs`=`fc66f9c9`, `outbox_handlers.rs`=`d6f5c0b2`, `apps/pm-api/src/docproc.rs`=`32987431`, `kb_service/document.rs`=`84ede9d1`, `docproc_pipeline.rs`(tests)=`11e1de4f`, `docproc_boundary.rs`(tests)=`8297e1a1`. Additional blobs consulted: `pm-infrastructure/src/outbox.rs`=`b15f9e99` (`append_team`), `apps/pm-worker/src/main.rs`=`a7860f80` (worker assembly), `apps/ai-pm-worker/src/main.rs`=`f51b6aa0`, `migrations/0001_baseline.sql`=`6f1e9e59` (outbox UNIQUE constraint).

## 2. Check 1 — PASS: DP-LC-01 job/outbox atomicity

`finish_job` (`docproc_service.rs`:474–496, audit cited 473–495 = the doc-comment line) runs an autocommit `UPDATE ... WHERE id = $1 AND status = 'processing'` (485) through `&PgPool`; it participates in **no caller transaction**. `fail_job` (499–521) is identical in shape (predicate at 510).

Independent per-path trace (`docproc_worker.rs`):

- **Parse** (223–413): `tx` opened 360; `insert_mappings` through `tx` 361–368; `finish_job(&self.pool, …)` 369–378 — a second connection outside `tx`; `append_team(&mut tx, …)` 396–408; `tx.commit()` 409. The inline comment at 359 ("终态 + mappings + 事件（单事务：TD-04 §4）") and the module doc at 4–5 ("事务内（mappings + job 终态 + outbox 事件）") both claim one transaction; the code does not provide one. Audit's contradiction claim CONFIRMED.
- **OCR** (187–218): `insert_artifact` via pool 187–200, `finish_job` via pool 201–210, then `emit_completed` 211–218, which opens and commits its own transaction (583–603).
- **Compare** (416–491): artifact via pool 462–475, `finish_job` 476–485, `emit_completed` 487–489.
- **Export** (494–573): artifact via pool 537–550, `finish_job` 551–560, `emit_completed` 561–571.

Failure window confirmed: if `tx.commit()`/`append_team` fails after `finish_job` succeeded (or the process dies between 378 and 409), `processing_job.status` is already terminal while the outbox row is absent; parse mappings roll back with `tx`. Recovery is blocked three ways, the third beyond what the audit stated:

1. `fail_job` predicate requires `status='processing'` (510) — no-op on a terminal row (`fetch_optional` → `None` → `unwrap_or(false)`).
2. `retry_job` only accepts `status='failed'` (566) — never `completed`/`partial_success`.
3. **Extension (new):** `create_job` (346–413) hits the partial unique index `uq_job_active_config` (`0016_docproc_domain.sql`:134–136, predicate `WHERE status <> 'cancelled'`) with `ON CONFLICT DO NOTHING` (376–377) and then returns the existing row (398–412). A `completed`/`partial_success`/`failed` row keeps occupying the (version, type, fingerprint) key, so **the same config cannot be re-enqueued** — the lost event is unrecoverable through the normal API, only by direct DB intervention. The audit did not state this non-healability property.

`append_team` (`outbox.rs`:87–104) is a plain `INSERT` into `integration.outbox_event`; the idempotency anchor is the schema constraint `UNIQUE (tenant_id, idempotency_key)` (`0001_baseline.sql`:5057–5058) — i.e. a duplicate emission **errors** rather than silently collapsing. This nuance matters for the DP-LC-02/03 impact analysis below.

## 3. Check 2 — PASS: DP-LC-02 in-flight cancellation

`cancel_job` (`docproc_service.rs`:524–555, audit cited 523–554) accepts `status IN ('pending','processing')` (532) — an in-flight job IS cancellable — and clears `lease_owner`/`locked_until`. REST route `/v1/document-processing/jobs/{job_id}/cancel` (`apps/pm-api/src/docproc.rs`:50, handler 614–626) gates on parent-document visibility (`require_visible!` 622) then calls the service; "owning-Team member cancel allowed / cross-Team 404" is test-pinned (`docproc_boundary.rs`:605–644).

Branch-by-branch independent confirmation:

- **Parse** (`docproc_worker.rs`): markdown/image/report artifacts are persisted **before** any finish check — `store.put` + `insert_artifact` via pool at 269–357 (each an immediate commit). If cancellation races the job, `finish_job` returns false (379), the worker still commits the mappings transaction (381) and suppresses the event. A cancelled parse job therefore **permanently retains artifacts + source mappings** (`docproc.artifact` is guarded append-only — `0016`:167–188 forbids deletion), visible via `job_view`/artifact endpoints to authorized viewers. Audit CONFIRMED.
- **OCR** (187–218), **compare** (462–489), **export** (537–571): the `Result<bool>` of `finish_job` is discarded (`.map_err(...)?` unwraps only the error side); `emit_completed` runs unconditionally. For a cancelled job no prior event holds the key `docproc:job:{id}:completed`, so the `UNIQUE (tenant_id, idempotency_key)` constraint does **not** block the insert — the contradictory `DocprocJobCompleted` is emitted and delivered. Audit CONFIRMED.
- **Error/timeout paths** (`run_once` 79–120; audit cited 91–119): `retried = svc::fail_job(...)`; `fail_job` returns `fetch_optional(...).unwrap_or(false)` (506–519) where the scalar is `status = 'pending'` — so it returns **false on both** a successful transition to terminal `failed` **and** zero rows affected (job cancelled/already terminal). Both branches then `if !retried { self.emit_failed(&job).await? }` (103–105, 117–119) → `DocprocJobFailed` is emitted for a job whose status is `cancelled`. The audit's conflation claim is exactly right.

**Extension (new):** re-creating the same config after cancellation IS possible (the partial unique index excludes `cancelled`), so the user-facing workflow can proceed with a fresh job — but the cancelled row's artifact/mapping residue persists on the old job id with no cleanup path.

## 4. Check 3 — PASS (reachable path): DP-LC-03 lease fencing

- `claim_job` (452–471) reclaims `pending` **or** `processing AND locked_until < now()` (462–464) under `FOR UPDATE SKIP LOCKED`, replacing `lease_owner`/`locked_until` and incrementing `attempts`.
- `ClaimedJob` (417–426) carries id/tenant/version/type/config/attempts/config_version — **no lease generation, no fencing token, no `locked_until` snapshot**.
- `finish_job` predicate (485) and `fail_job` predicate (510) check only `id` + `status='processing'` — **no `lease_owner`, no `locked_until`, no epoch**. A worker whose lease was reclaimed can therefore still finalize the job while the new worker runs, or `fail_job` can clear the new worker's lease (`lease_owner=NULL, locked_until=NULL`, 509) and return the job to `pending` (or terminal `failed` when `attempts >= max`).
- No heartbeat/lease renewal: repo-wide grep over `docproc_service.rs` + `docproc_worker.rs` for `heartbeat|renew` → **zero matches**. Defaults `DEFAULT_LEASE_SECS=300` (87) and `DEFAULT_JOB_TIMEOUT_SECS=120` (88) are independently env-overridable (`DOCPROC_JOB_LEASE_SECS` 428–433; `DOCPROC_JOB_TIMEOUT_SECS` worker.rs:44–49) with **no startup invariant tying `timeout < lease`** — if an operator sets the timeout above the lease, mid-flight reclaim becomes the norm rather than the exception. Runtime timing NOT VERIFIED (matches the audit's own disclosure).
- **Extension 1 (in-repo precedent):** the platform's own run-dispatch domain implements real fencing on `delivery.task_run`: `lease_generation` snapshots (`interaction.rs`:124, 815, 1070), `heartbeat_at` on claim (`run_dispatch/claim.rs`:940; `recovery.rs`:267), and owner-predicated lease release `WHERE id = $1 AND lease_owner = $2 AND status IN ('claimed','running')` (`run_dispatch/lease.rs`:264–275) plus `lease_token_hash`. DocProc diverges from the established in-repo fencing standard — this strengthens DP-LC-03 as a genuine gap rather than a defensible simplification.
- **Extension 2 (additional stale-worker damage path):** stale Worker A's `fail_job` while new Worker B runs clears B's lease and either requeues the job (a third claim can start while B is mid-flight → duplicate execution) or terminally fails it; B's finish then affects 0 rows and — on the OCR/compare/export paths where the finish boolean is discarded — B still emits `DocprocJobCompleted` for a job whose status is `failed`: a second contradictory-event route beyond the cancellation one. In the reverse order (stale A finalizes first), B's duplicate completed-event `INSERT` fails on the idempotency UNIQUE constraint and is swallowed by the `run_once` DB-error branch (`fail_job` 0-rows → no-op) — no duplicate row, but the emission contract is "error, not collapse".

## 5. Check 4 — PASS: test coverage (source presence only; nothing executed)

`docproc_pipeline.rs` (845 lines, 8 `#[sqlx::test]`/`#[test]` cases) and `docproc_boundary.rs` (792 lines, 13 cases) fully read. Coverage matrix for the four §46 scenarios:

| Scenario | Test present? | Evidence |
|---|---|---|
| Outbox append/commit failure after terminal status | **NOT COVERED** | All 8 pipeline cases inject no failure; outbox asserted only as *exists on success* (parse 267–279; `append_team_outbox_has_null_project` 534–560 tests NULL project_id only). No failure injection anywhere in either file. |
| Cancellation after worker claim | **NOT COVERED** | `cancel_pending_job_and_tenant_isolation` (394–430) cancels a pending job (414) with no prior `claim_job`; no other cancel test exists. `docproc_boundary.rs` `cancel_and_retry_require_parent_visibility` (605–644) is authorization-only against a seeded job. |
| Terminal events after cancellation | **NOT COVERED** | No test asserts absence/presence of any event for a cancelled job. |
| Stale-worker writes after lease reclaim | **NOT COVERED** | `job_idempotency_claim_and_lease` (158–189) asserts only that a second claim returns `None` within the unexpired lease (183); no time advance, no reclaim, no stale finish/fail. |

Both audit claims about these tests ("cancel … does not cancel a Job after a worker has claimed it"; "does not advance time, reclaim an expired lease") are CONFIRMED literal. Other docproc test references (`repo_facts.rs`:243 comment; `artifact_publisher.rs`:23 `ArtifactStore` port reuse) add no lifecycle coverage. Success-path coverage the audit acknowledged (parse 191–345, corrupted-retry 347–392, compare/export 432–532, OCR 809–845 — audit cited "809–836", actual 809–845) is real, including the bounded-attempts retry ladder and the failed-terminal state (383–386); per §46 discipline these are **source-presence findings, not passing-test claims**.

## 6. Check 5 — PASS: boundary controls

- **DocProc handler log-and-ack as documented P1 deferral:** `outbox_handlers.rs`:423–428 — the comment states the handler carries delivery semantics only and that the consumption surface (跨服务订阅、通知落表) is a P1 extension, "此处只做结构化日志，不假装业务写入"; registered for both `DocprocJobCompleted`/`DocprocJobFailed` (462–463); wired in `apps/pm-worker/src/main.rs`:39–47 (and `ai-pm-worker` 131). The audit's classification — documented capability boundary, not one of the three lifecycle defects — is CONFIRMED. No durable DocProc consumer exists at this baseline.
- **KB draft-only + confirmation-time checksum revalidation:** `ingest_from_docproc` (`kb_service/document.rs`:297–383) reads artifact content+checksum via `artifact_markdown`, rejects empty content (312–316), `ensure_project_writable` (319), inserts the revision with `status='draft'` (351) plus `source_ref=docproc:artifact:{id}` (359) and `source_checksum` (360), audit row (364–379), single transaction (318–381). `confirm_revision` (60–248) revalidates **before** any status transition (block ④b, 124–164): loads the artifact checksum under the same tenant (141–147), fail-closed on missing artifact (148–152) and on drift (158–163); the publication `UPDATE … WHERE id = $1 AND status = 'draft'` (198–207) admits only draft; published re-confirm is an idempotent no-op (167–180). The D-05 structural test (`docproc_pipeline.rs`:791–805) statically forbids any docproc→KB write reference. Audit CONFIRMED.
- **Observation (wiring):** `ingest_from_docproc` has **zero production callers** at `44bd2be6` — repo-wide grep finds the definition plus the three pipeline tests only; no REST route in `apps/pm-api/src/docproc.rs` (router 30–58) or anywhere else invokes it. The KB handoff is a service-layer capability not yet exposed by the API surface. This does not contradict the audit (which describes the service functions) but bounds the "KB ingestion remains draft-only" check: it is draft-only both by construction and by absence of any wired path.

## 7. Corrections to the audit report (precision only; none material)

1. `finish_job` cited 473–495 → the function spans 474–496 (473 is its doc comment); `cancel_job` cited 523–554 → 524–555; `run_once` failure branches cited 91–119 → 91–120.
2. Test line drift: cancel test cited 395–420 → actual 394–430; OCR test "around 809–836" → actual 809–845. Substance unaffected.
3. §6 cites "confirm_revision (124–164)" — that span is the checksum-revalidation block ④b; the function itself spans 60–248.
4. The §46 request-package scope-label typos ("covers §45/§46" cross-labelling) were already repaired on main by `6d5a128` before this review's commit; no correction needed.

## 8. Additions registered by this review (beyond the audit, all source-level)

1. **DP-LC-01 non-healability:** `uq_job_active_config` blocks re-enqueue of the same config while a terminal row exists (`0016`:134–136 + `create_job` 371–412), so a lost completion event is unrecoverable through the API (§2 above).
2. **Fencing precedent divergence:** `delivery.task_run` implements `lease_generation` + heartbeat + owner-predicated release + `lease_token_hash`; DocProc implements none of them (§4 above).
3. **Second contradictory-event route:** stale-worker `fail_job` → terminal `failed` → new worker's unchecked-finish emit → `DocprocJobCompleted` for a `failed` job (§4 above). Also: the outbox idempotency constraint makes duplicate emission an *error*, not a silent collapse (`append_team` is a plain INSERT; `0001_baseline.sql`:5057–5058).
4. **Config-drift hazard:** `DOCPROC_JOB_LEASE_SECS` and `DOCPROC_JOB_TIMEOUT_SECS` are independent env knobs with no `timeout < lease` invariant; drift makes mid-flight reclaim systematic (§4 above).
5. **KB handoff not API-wired:** `ingest_from_docproc` has zero production callers at this baseline (§6 above).

## 9. Independent severity assignment

- **DP-LC-01 — P2.** Durable, API-unrecoverable loss of the Team-level terminal event; today's sole consumer is the log-only `DocprocSettleHandler`, so no functional consumer breaks at this baseline. Escalates to P1 the moment the documented P1 consumption (notification/subscription) ships, and any operator reconciliation today requires direct DB access.
- **DP-LC-02 — P2.** Contradictory terminal events on cancelled jobs (completed on OCR/compare/export; failed via the `fail_job==false` conflation) plus permanent artifact/mapping residue on cancelled parse jobs. No authorization bypass (residue is visible only through the same parent-visibility gates); event consumers today are log-only.
- **DP-LC-03 — P2.** Stale finalize/lease-clear under lease expiry. Default config (timeout 120s < lease 300s) contains the window, but nothing enforces it (config-drift hazard above); duplicate execution stays within the at-least-once design; the in-repo fencing precedent makes this a genuine divergence rather than a cost trade-off. Runtime timing NOT VERIFIED.

## 10. Scope statement

This review covers §46 only. It does not independently review other DEV-TASK-027 audit tranches (including §45 and §47), does not accept DEV-TASK-027, does not authorize remediation, and does not activate DEV-TASK-031 / DEV-TASK-036. The original audit report, Task definitions, status registers and implementation repositories are untouched. Only this result file was committed.
