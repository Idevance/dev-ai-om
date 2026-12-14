# DEV-REVIEW-015 (Result) — DEV-TASK-027 Outbox Producer / Wire Contract Refresh — Independent Review

- Date: 2026-12-14
- Review type: **Independent source-level review** of the 2026-12-14 audit tranche (DEV-REVIEW-015 §43)
- Status: **REVIEW RESULT — NOT TASK ACCEPTANCE — NO IMPLEMENTATION AUTHORIZATION**
- Audited document: [DEV-TASK-027 Outbox Producer / Wire Contract Refresh — 2026-12-14](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-WIRE-CONTRACT-REFRESH-2026-12-14.md) (blob `aab63a982cb9d7cd9614c73b927980bee401c7fa`)
- Review request: [DEV-REVIEW-015](DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md) §43 (added in dev-ai-om `4abcb2b285d8e463d6f3d9091953eccf80f0abb1`; task-tracker line in `5c5ac574babcf7da747493e8910ea4ac810be9e2`)
- AI-PM source baseline: [`44bd2be64838032f409708d817d80c7959c0ded3`](https://github.com/Idevance/ai-pm/commit/44bd2be64838032f409708d817d80c7959c0ded3) (= `origin/master` HEAD of the local clone at inspection time; verified `git cat-file -t` = commit, 2026-12-13 19:13:59 +0800, TEAM-COLLAB-GREENFIELD-001 #55)
- Coordination repository: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om) `main` @ `5c5ac574babcf7da747493e8910ea4ac810be9e2` (fast-forwarded from `ac1a6dc` before this review; contains the audited report blob)
- Out of scope: all other DEV-REVIEW-015 tranches; DEV-TASK-027 closure; DEV-TASK-031 / DEV-TASK-036 activation.

## 1. Independence declaration

This review was performed by a reviewer who is not the author of the audited report and who did not reuse the audit's conclusions as evidence. Every claim below was re-derived from the pinned source tree at `44bd2be6` by direct blob reads and repo-wide symbol/literal searches (`git grep <pattern> 44bd2be6`). The audited report was consulted only (a) to determine the claims under test and (b) at the end, to compare verdicts and record errors, omissions and corrections (§10).

## 2. Method and constraints

Per DEV-REVIEW-015 §43 authorization this review is **static source and documentation inspection only**: no tests were executed, no database was created or queried, no service was started, no runtime state was mutated, no implementation repository object (branch, migration, API, CI, PR) was modified, and no DEV-TASK state was changed.

- All evidence files were read at the exact pinned commit via `git show 44bd2be6:<path>`; the implementation repository working tree and refs were not touched (extracted copies live in an untracked review-temp directory of the coordination repository).
- Blob SHAs of every evidence file were recomputed at the pinned commit (`git ls-tree`) and cross-checked against the blob SHAs the audited report cites in its header and §3: **all 14 cited blob SHAs match exactly** (§4). This independently verifies that the audit pinned the source it claims.
- Producer enumeration used two independent searches per event: the `kb_pc_contracts::events::*` constant name and the wire string literal (e.g. `pc.conflict.detected`), across all crates and apps at the pinned commit.
- Runtime-only scenarios are **NOT VERIFIED**; a bounded disposable-environment plan is in §9.

## 3. Verdict summary (DEV-REVIEW-015 §43 checks 1–12)

| # | Criterion | Verdict | Basis |
|---|---|---|---|
| 1 | Independent wire catalog enumeration | **PASS** — 16 events, all v1; counts/fields reproduced | §5 |
| 2 | Runtime EventSpec registration | **PASS** — 36 entries = 21 handled/enabled + 15 unhandled/disabled; all 16 wire events registered handled+enabled | §6 |
| 3 | Producer payload traces for all 16 events | **PASS** — 14 events have ≥1 first-party producer; payloads independently reproduced; 2 events have no first-party producer | §7, §8 |
| 4 | Handler required/optional payload reads | **PASS** — undeclared `task_ref` / `source_ref` / `error_detail` / `request_id` claims all confirmed | §8 |
| 5 | `pc.decision.submitted` producer vs declared `decision` | **PASS (audit confirmed)** — producer emits generic `source_ref`, never `decision`; consumer is a registered stub | §8.1 |
| 6 | `pc.conflict.detected` / `pc.evidence_requested` producers | **PASS (audit confirmed)** — no first-party producer for either; `pc.evidence_requested` exists only as a test fixture | §8.2 |
| 7 | `kb.document_revision.published` producer + handler semantics | **PARTIAL** — producer claims confirmed (transactional, exact payload); **audit's handler characterization REFUTED**: the handler performs real retrieval indexing, it is not notification/trace-only | §8.3, §10.1 |
| 8 | `validate_payload_references` scope; `PgOutboxAppend` enforcement | **PASS (audit confirmed, strengthened)** — DomainRef structural walker only; only 2 of 16 wire producers call it; append port enforces neither schema nor version nor enablement | §8.4 |
| 9 | Persisted `schema_version` vs handler invocation | **PASS (audit confirmed)** — version is claimed and carried but never compared; no dispatch gate; zero test coverage. Runtime unknown-version behavior NOT VERIFIED | §8.5 |
| 10 | Stale comments / runtime producer metadata | **PARTIAL** — the two audit examples are confirmed, but the audit **missed the most consequential stale metadata** (WP-3 "not yet landed" comments contradicted by the handler body) and understated the producer-label defect | §8.6, §10.2 |
| 11 | Test presence vs execution | **PASS** — test sources inventoried, none executed (authorization forbids execution); specific gaps listed | §8.7 |
| 12 | Corrections to the audited report | 1 material source error (§10.1), 2 metadata/omission corrections (§10.2–10.3), 1 cross-record precision note (§10.4) | §10 |

Overall: the audited refresh report is **substantially accurate on its mismatch list, counts, and validation/versioning gaps** — every claim in its §1 items 1–6 and §5.1–5.3 was independently reproduced — but its **§1 item 7 / §2 handler characterization of `kb.document_revision.published` is factually wrong at the pinned baseline** (§10.1), and its stale-metadata inventory is incomplete (§10.2).

## 4. Evidence file inventory (blobs recomputed at 44bd2be6)

| File | Blob | Audit's cited blob | Match |
|---|---|---|---|
| `crates/kb-pc-contracts/src/events.rs` | `6bb8ea716a0258f2d363773c200253fafcef4aec` | same | ✓ |
| `crates/pm-application/src/outbox.rs` | `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e` | same | ✓ |
| `crates/pm-infrastructure/src/kb_pc_handlers.rs` | `ae876d861d3c4481ecb84ef5ec759e4fe102a1d5` | same | ✓ |
| `crates/pm-application/src/intake/mod.rs` | `603b0c33d7ea8ccee51e7b0a817cc2c209513dfa` | same | ✓ |
| `crates/pm-application/src/intake/signal.rs` | `11935f1fcac87a4972d5451cdacb831735298516` | same | ✓ |
| `crates/pm-infrastructure/src/kb_pc_analysis.rs` | `c94a720282514ac4abe414703cf98d6c94654efc` | same | ✓ |
| `crates/pm-application/src/pc/proposal.rs` | `601eb717b1ada84d892eba529f50543d7cc75b97` | same | ✓ |
| `crates/pm-application/src/pc/publish.rs` | `f82d3f8f773a6b973d7c620478e2f4344bf01359` | same | ✓ |
| `crates/pm-application/src/projc/proposal.rs` | `c0869270ee5fa2652e7decb97753b9ef0652a4df` | same | ✓ |
| `crates/pm-application/src/projc/publish.rs` | `346a2a1ca659ddd5ae4eb838fc66bab82944a114` | same | ✓ |
| `crates/pm-application/src/kb_service/memory.rs` | `6117583c78467ef800272d21ca30159bda3a1e02` | same | ✓ |
| `crates/pm-application/src/kb_service/document.rs` | `84ede9d19c370699dc0e0dce7c4e6577cf1468a7` | same | ✓ |
| `crates/pm-infrastructure/src/outbox_worker.rs` | `7578ec703144cbb16040f72ebf98ed85ff45ee94` | same | ✓ |
| `crates/pm-infrastructure/src/outbox.rs` | `b15f9e990ec9eab658734da0bed72ff208954375` | same | ✓ |

Additional files inspected beyond the audit's list (this review's own evidence):

| File | Blob | Used for |
|---|---|---|
| `crates/pm-application/src/kb_service/indexer.rs` | `b77e92314ea5e83a76a348458ed3d94e7d32f306` | §8.3 retrieval-index handler refutation |
| `crates/pm-infrastructure/src/outbox_handlers.rs` | (read at pinned commit; 468 lines) | §8.6 producer-label verification |
| `apps/pm-worker/src/main.rs` / `apps/ai-pm-worker/src/main.rs` | (read at pinned commit) | assembly + `assert_catalog_consistent` verification |
| `migrations/0001_baseline.sql` | (read at pinned commit, `integration.outbox_event` at lines 2704–2724) | `schema_version` DB default = 1 |
| `crates/pm-infrastructure/tests/intake_flows.rs`, `outbox_worker.rs`, `outbox_handlers.rs`, `outbox.rs`; `crates/pm-application/tests/kb_revision_confirm.rs`, `outbox_events.rs` | (read at pinned commit) | §8.7 test inventory |

Line references below are `path:line` at the pinned blobs.

## 5. Criterion 1 — independent wire catalog enumeration

`crates/kb-pc-contracts/src/events.rs`: `CATALOG` (lines 65–265) contains exactly **16** `EventContract` entries; `EVENT_VERSION = 1` (line 62) and every entry sets `event_version: EVENT_VERSION`. The crate's own header (line 1) declares the composition "V1.1 §13.3 14 项 + P3-11 ProjC 独立域 2 项", and its unit test `catalog_has_exactly_sixteen_events` (lines 361–371) asserts `CATALOG.len() == 16` and all-v1. Independent enumeration:

| # | event_type | producer | consumers | idempotency hint | declared payload_fields |
|---|---|---|---|---|---|
| 1 | `intake.received` | platform | platform | `intake_id` | intake_ref (DomainRef), intake_type (string), content_hash (string) |
| 2 | `kb.analysis.requested` | platform | kb | `intake_task_id` | intake_ref, task_ref, source_ref (jsonb(source_reference)) |
| 3 | `kb.analysis.completed` | kb-service | platform | `kb_analysis_id` | kb_analysis_ref, source_ref (jsonb), document_ref (DomainRef\|null), memory_draft_refs (DomainRef[]), conclusion (string) |
| 4 | `kb.cognition_signal.emitted` | kb-service | platform | signal_hash(intake_id+内容) | relevance, confidence, rationale (≤256), subject_refs, evidence_refs |
| 5 | `kb.memory.approved` | kb-service | platform | `memory_revision_id` | memory_ref, reviewed_by (string), approval_state (string) |
| 6 | `kb.document_revision.published` | kb-service | platform | `document_revision_id` | document_ref, confirmed_by, published_at, revision_no |
| 7 | `pc.analyze.requested` | platform | pc | `intake_task_id` | intake_ref, task_ref, signal (jsonb\|null), content_refs |
| 8 | `pc.decision.submitted` | platform | pc | `intake_task_id` | intake_ref, task_ref, decision (jsonb 摘要) |
| 9 | `pc.analysis.completed` | pc-service | platform | `pc_analysis_id` | pc_analysis_ref, conclusion (enum PROPOSED\|NO_CHANGE\|CONFLICT), refs |
| 10 | `pc.change_proposed` | pc-service | platform | `proposal_id` | proposal_ref, governance_level (L1\|L2), members, content_hash |
| 11 | `pc.conflict.detected` | pc-service | platform | `conflict_id` | conflict_ref, frozen |
| 12 | `pc.cognition.version_published` | pc-service | platform | `version_id` | version_ref, version_no, snapshot_hash, proposal_ref |
| 13 | `pc.evidence_requested` | pc-service | platform | `request_id` | pc_analysis_ref, requested_about, reason (≤256) |
| 14 | `projc.change_proposed` | projc-service | platform | `proposal_id` | proposal_ref, governance_level, members, content_hash |
| 15 | `projc.cognition.version_published` | projc-service | platform | `version_id` | version_ref, version_no, snapshot_hash, proposal_ref |
| 16 | `processing.failed` | any | platform | 失败任务键+`:failed` | failed_ref, error_code, retry_count, recoverable |

**Verdict: PASS.** Matches the audited report's §1 ("16 events, all v1") and its §2 declared-payload column.

## 6. Criterion 2 — runtime EventSpec registration

`crates/pm-application/src/outbox.rs` `CATALOG` (lines 107–387) mechanically counted at the pinned blob: **36 array entries** (`^    EventSpec {` grep count = 36; the naive 37-match count includes the `pub struct EventSpec {` definition at line 90 — see §10.4).

- `has_handler: true` + `enabled_by_default: true`: **21** — 5 pre-existing (TaskReady `task_dependency.rs:618`, DeliverySubmitted `delivery/mod.rs:882`, RunCompleted `run_executor.rs:261`, DocprocJobCompleted/Failed `docproc_worker.rs`) + all **16** KB/PC/ProjC wire events (lines 261–386).
- `has_handler: false` + `enabled_by_default: false`: **15** — ReviewCompleted, KnowledgeBaseWriteRequested, 8 Requirement-family, 5 Design/ADR-family ("留位" placeholders).
- Handler assembly: `register_all_handlers` (`outbox_handlers.rs:443–468`) wires the 5 legacy handlers and delegates to `register_kb_pc_handlers` (`kb_pc_handlers.rs:1294–1373`) which registers exactly 16 wire handlers (16 `with_handler` calls, lines 1300–1372). Both worker binaries (`apps/pm-worker/src/main.rs:39–54`, `apps/ai-pm-worker/src/main.rs:131`) call `assert_catalog_consistent()` (`outbox_worker.rs:88–101`), which fail-fasts if registration ≠ catalog `has_handler` set in either direction.
- `event_is_enabled` (`pm-application/src/outbox.rs:412–426`) fails closed for unregistered/unhandled types and lets `AI_PM_OUTBOX_EVENTS` only narrow within the handled set — as the audit's §5.3 states.

**Verdict: PASS.** The audited counts (36 / 21+15 / all 16 registered handled+enabled) are exactly reproduced.

## 7. Criterion 3 — producer enumeration method and result

Two searches per event at the pinned commit — (a) the `kb_pc_contracts::events::<CONST>` constant and (b) the wire string literal — excluding the contracts file and the catalog itself. First-party producers found:

| Event | Producer site(s) | Payload lines |
|---|---|---|
| `intake.received` | `intake/mod.rs:454–476` (intake transaction, one write with intake_record + intake_task) | 463–472 |
| `kb.analysis.requested` | `intake/mod.rs:433–445` (dispatch via `dispatch_event_type`, line 281–288); `kb_pc_handlers.rs:1064–1081` (kb_supply re-dispatch from evidence request) | 418–432 / 1072–1076 |
| `kb.analysis.completed` | real repository path `kb_pc_analysis.rs:609–624`; non-repository stub `kb_pc_handlers.rs:1192–1212` (`complete_kb_as_stub`) | 614–621 / 1200–1207 |
| `kb.cognition_signal.emitted` | `kb_pc_analysis.rs:649–667` (first real producer, same transaction as the completed event) | 657–663 |
| `kb.memory.approved` | `kb_service/memory.rs:826–872` (`emit_memory_approved`, human approval transaction) | 845–852 |
| `kb.document_revision.published` | `kb_service/document.rs:226–234` → `emit_revision_published` (247–290), same transaction as the status UPDATE (194–206) and audit | 260–269 |
| `pc.analyze.requested` | `intake/signal.rs:229–258` (`create_pc_analyze_task`, task+event same transaction) | 230–245 |
| `pc.decision.submitted` | `intake/mod.rs:433–445` (dispatch for `pc_decide`, line 283) — generic builder only | 418–432 |
| `pc.analysis.completed` | real derive NO_CHANGE path `kb_pc_handlers.rs:363–383`; stub `kb_pc_handlers.rs:1225–1243` (`complete_pc_as_stub`) | 372–377 / 1233–1238 |
| `pc.change_proposed` | real proposal `pc/proposal.rs:1847–1870`; decision stub `kb_pc_handlers.rs:444–463` | 1855–1867 / 452–458 |
| `pc.conflict.detected` | **none** (constant and literal searches return only catalog + handler) | — |
| `pc.cognition.version_published` | `pc/publish.rs:585–624` ("⑫b" same-transaction outbox, line 596) | 616–621 |
| `pc.evidence_requested` | **none** first-party; test fixture `pm-infrastructure/tests/intake_flows.rs:428–447` | — |
| `projc.change_proposed` | `projc/proposal.rs:1846–1869` | 1854–1867 |
| `projc.cognition.version_published` | `projc/publish.rs:585–624` ("⑫b", line 596) | 612–621 |
| `processing.failed` | `kb_pc_handlers.rs:1265–1284` (`report_processing_failed`; idempotency key line 1280) | 1273–1279 |

All producer appends go through `PgOutboxAppend::append` (`pm-application/src/outbox.rs:42–77`) or the two legacy direct INSERTs in `pm-infrastructure/src/outbox.rs:53–104`; a repo-wide grep for `INSERT INTO integration.outbox_event` finds no other non-test writer. None of the three write paths sets `schema_version` — every row gets the DB default 1 (`migrations/0001_baseline.sql:2719`).

## 8. Criterion 4–11 — detailed findings

### 8.1 Criterion 5 — `pc.decision.submitted`

Confirmed exactly as audited:

- **Producer:** `dispatch_event_type("pc_decide")` selects `PC_DECISION_SUBMITTED` (`intake/mod.rs:283`), but the single generic payload builder (lines 418–432) always emits `{intake_ref, task_ref, source_ref}`. There is no `decision` branch anywhere; the declared `decision` field is never produced, and the emitted `source_ref` is undeclared for this event.
- **Consumer:** `PcDecisionSubmittedStub` (`kb_pc_handlers.rs:401–468`, registered at line 1333–1336) reads `task_ref` (required, line 418) and reads `decision` only **tolerantly** — `payload.get("decision").unwrap_or(&Value::Null)` (lines 429–433) — then emits a placeholder `pc.change_proposed` (`proposal_ref = "pc-proposal-{task_id}"`, L2, empty members, line 452–458). The missing `decision` therefore fails silently: the stub hashes `null` and proceeds. The code comment (lines 401–404) records the KP-2 decision (2026-11-09) to keep the stub and route the real decision flow through analysis drafting.

Classification: **wire-contract defect** (declared `decision` never produced; undeclared `source_ref` produced) **plus incomplete business capability** (stub consumer accepted by recorded decision, not a real decision/proposal consumer). Matches the audit.

### 8.2 Criterion 6 — `pc.conflict.detected` / `pc.evidence_requested` producers

Repo-wide constant + literal searches at the pinned commit (crates + apps):

- `pc.conflict.detected`: referenced only by the wire catalog and its runtime registration/handler. **No first-party producer exists.** The handler `PcConflictDetectedHandler` (`kb_pc_handlers.rs:897–925`) is registered and `enabled_by_default: true` (`pm-application/src/outbox.rs:325–331`).
- `pc.evidence_requested`: same — no first-party producer. The only construction site is the flow-E test fixture `intake_flows.rs:428–447`, which appends the event through the application outbox port with payload including `request_id: "ev-req-1"`.

Classification: **incomplete business capabilities**, not removable defects — but the runtime producer labels claim otherwise (§8.6). Whether an external producer is part of the intended architecture is an Owner question the audit already flags (§6.5) — upheld. Matches the audit.

### 8.3 Criterion 7 — `kb.document_revision.published` handler semantics (**audit corrected**)

- **Producer:** confirmed transactional — status UPDATE, audit row and `emit_revision_published` are in one transaction (`kb_service/document.rs:194–237`, commit at 237); payload exactly the 4 declared fields (260–269); `validate_payload_references` called (271); idempotency key `kb_document_revision_published:{revision_id}` (283).
- **Handler:** the audited report states (§1 item 7, §2 row 6) the handler "is a notification/trace consumer; it is not yet the intended retrieval-index implementation". **This is refuted at the pinned baseline.** `KbDocumentRevisionPublishedHandler` (`kb_pc_handlers.rs:750–825`) requires `document_ref.target_id` and `document_ref.target_revision_id` (769–793) and calls `pm_application::kb_service::indexer::index_published_revision` (795–800), returning `Err` on index failure so the worker retries (813); the notification is written **after** successful indexing (816–823). `index_published_revision` (`kb_service/indexer.rs:180–256`, blob `b77e9231`) is the real WP-3 retrieval-index consumer: document-family advisory lock (188), authoritative family-current read (195), stale-event old-index cleanup (`kb.document_section_index` / `kb.document_index_state` deletes, 205–220), section index build with CJK-bigram tsv (`index_revision_tx`, 71–172) and index-state upsert — all in one transaction. The wiring landed in commit `83089a21` ("feat(retrieval): WP-3 PostgreSQL FTS 索引设施…", 2026-11-09), i.e. over a month before the pinned baseline. The handler's own doc comment (lines 750–755) says "检索索引消费（WP-3 接真；WP-0 期为留痕）".
- Adjacent confirmation: `PcVersionPublishedHandler` likewise performs real PC-domain FTS recompute (`recompute_pc_revision_tsv`, `kb_pc_handlers.rs:720–738`) plus notification.

Classification: the payload matches the contract; the handler-capability characterization in the audit is a **material factual error** (it echoed the stale runtime-catalog comment — §8.6/§10.1). Functionally this *shrinks* the known gap: WP-3 retrieval indexing of KB revisions is implemented and event-driven at this baseline.

### 8.4 Criteria on undeclared fields (criterion 4) and validation (criterion 8)

Undeclared-field claims — all four confirmed:

- **`task_ref` required but undeclared** for `kb.analysis.completed` (handler line 563), `pc.analysis.completed` (841), `pc.change_proposed` (874), `pc.conflict.detected` (912), `projc.change_proposed` (944) — via the shared `task_id_of` helper (lines 41–49), which errors (→ retry/dead-letter) when `payload.task_ref.target_id` is absent. Real/stub producers of the first four compensate by adding `task_ref`; `pc.conflict.detected` has no producer at all. `pc.decision.submitted` and the two `*.analyze.requested` events declare `task_ref`, so their handlers' use is contract-conformant.
- **`source_ref` produced but undeclared**: `pc.decision.submitted` (generic builder, 431), `pc.change_proposed` (pc/proposal.rs:1866), `projc.change_proposed` (projc/proposal.rs:1866). Handlers ignore it (they read `proposal_ref` only).
- **`error_detail` produced and consumed but undeclared**: producer `report_processing_failed` (1276); consumer `ProcessingFailedHandler` (1124–1128) passes it to `analysis_report::mark_failed` (1120–1129). Producer also sends all four declared fields (1273–1279).
- **`request_id` optionally read but undeclared**: `PcEvidenceRequestedHandler` (1018–1023) with fallback `req-{event.id}`; used as the kb_supply idempotency/task key (1044–1050). The test fixture supplies it.

Validation claims — confirmed and strengthened:

- `validate_payload_references` (`events.rs:278–355`) is a **DomainRef structural walker only**: it inspects objects that contain a `target_domain` key, forbids `service`/`source_service`/`target_service` keys, requires non-empty `target_domain`/`target_type`/`target_id`, validates the domain against the registry, and requires `target_revision_id` to be string-or-null. It never checks event-specific key sets, types, or optionality — the declared `payload_fields` remain descriptive metadata.
- Production call sites: exactly **2 of 16** wire producers call it (`kb_service/document.rs:271`, `kb_service/memory.rs:854`); the other 14 producers call nothing.
- `PgOutboxAppend::append` (42–77) validates neither event type, enablement, version, nor payload schema; it is an idempotency-deduplicating INSERT.
- Additional (not in the audit): **no KB/PC/ProjC wire producer calls `event_is_enabled`** — its only call sites are the legacy families (`executor.rs:266`, `delivery/mod.rs:882`, `review/decide.rs:772`, `run_executor.rs:261`, `task_dependency.rs:618`). All 16 wire events are `enabled_by_default: true` today, so behavior is identical, but `AI_PM_OUTBOX_EVENTS` narrowing would not stop these producers from appending; the runtime catalog's fail-closed property is not enforced on this family's production path.

### 8.5 Criterion 9 — `schema_version` gating

Confirmed: `claim` materializes the persisted `schema_version` into `ClaimedOutboxEvent` (`pm-infrastructure/src/outbox.rs:38, 155–189`), but `dispatch_once` routes **only** by `event.event_type` (`outbox_worker.rs:117–137`) and never reads `schema_version`. A repo-wide search finds no other reader of the claimed outbox `schema_version` (the identically-named fields in `worker_command.rs` / `artifact_publisher.rs` are unrelated ACP receipt/artifact envelopes). Zero occurrences of outbox `schema_version` in any test file. Therefore a known event type persisted with an unsupported version would be dispatched to its handler as if supported — a forward-compatibility enforcement gap, exactly as the audit's §5.2 states. **Runtime behavior of such a row: NOT VERIFIED** (no runtime authorization); the audit correctly left it unclaimed.

Preserved negative result: the claim path's `fetch_optional(...).await.ok()?` (`pm-infrastructure/src/outbox.rs:162–164`) converts claim SQL errors into `Idle` with no log/metric — the second standing defect — also confirmed.

### 8.6 Criterion 10 — stale comments and runtime producer metadata

Confirmed as audited:

- `kb_pc_handlers.rs` module header line 1 says "§13.3 **13 事件**接线"; line 39 says "全部 **13 事件**…都带 task_ref"; assembly comment lines 1290–1291 say "**13 事件的 12 个消费者**" — while the file now registers **16** consumers (1294–1373).
- `pm-application/src/outbox.rs:257` banner says "KB-PC 服务化 **14 项**跨服务事件" — the section beneath it registers **16** wire events (261–386). (Precision: the wire family has been 16 since P3-11; the comment counts only the §13.3 subset.)

Found by this review, missed by the audit:

- **The stale WP-3 comments are materially wrong in the opposite direction.** `pm-application/src/outbox.rs:374–377` still says the consumer is the retrieval-index pipeline "(WP-3，尚未落地)" and the current handler is "**留痕型**" (trace-only), and `pm-infrastructure/tests/intake_flows.rs:771` repeats "留痕型 handler，WP-3 接真索引". Both contradict the handler body (`kb_pc_handlers.rs:750–825`), which has performed real indexing since `83089a21` (2026-11-09). The audited report reproduced these comments' claim instead of flagging them — the root cause of its §10.1 error.
- **Producer labels assert producers that do not exist.** Runtime labels `"pc 桩（outbox_handlers.rs）"` for `PC_ANALYSIS_COMPLETED`, `PC_CHANGE_PROPOSED`, `PC_CONFLICT_DETECTED`, `PC_EVIDENCE_REQUESTED` and `"kb 桩（outbox_handlers.rs）"` for `KB_ANALYSIS_COMPLETED`, `KB_COGNITION_SIGNAL_EMITTED` (`pm-application/src/outbox.rs:280–345`) point at `crates/pm-infrastructure/src/outbox_handlers.rs` (468 lines), which contains only `TaskReadyHandler`, `DeliverySubmittedHandler`, `RunCompletedHandler`, `DocprocSettleHandler` and the assembly function — no KB/PC stub producers (those live in `kb_pc_handlers.rs:1184–1288`, and the real producers in `kb_pc_analysis.rs` / `pc` / `projc`). For `PC_CONFLICT_DETECTED` / `PC_EVIDENCE_REQUESTED` the label implies a producer exists in that file when **no producer exists anywhere** — metadata that would mislead a future maintainer in the exact direction the "不假装消费" rule warns about. `KB_MEMORY_APPROVED`'s label "kb 记忆审核（Phase 4 留位）" is also stale: the real human-approval producer exists (`kb_service/memory.rs:826–872`).

### 8.7 Criterion 11 — test coverage (presence only; none executed)

Inventoried at the pinned commit:

- `pm-infrastructure/tests/intake_flows.rs` — end-to-end flows A–F through the real `register_all_handlers` worker on a disposable DB (document-upload full chain, no-relevance filtering, failure → FAILED → manual retry, decision → proposal L4 separation, evidence-request → optional kb_supply, aggregation priority), idempotent resubmission, multi-signal merge, after-terminal policy, and `handler_assembly_covers_catalog` (742–784, constant-level assembly coverage assertion).
- `pm-infrastructure/tests/outbox_worker.rs` — RunCompleted idempotency/rollback, assembly-coverage positive test (E-23, line 214+) and two `#[should_panic]` catalog-misregistration tests (247–261).
- `pm-infrastructure/tests/kb_pc_repo_flows.rs`, `kb_analysis_onboarding.rs` — repository-analysis chain and DK-E consumption wiring.
- `pm-application/tests/kb_revision_confirm.rs` — transactional outbox row + idempotency for `kb.document_revision.published` (lines 5–6, 138, 191–194, 211).
- `pm-application/tests/outbox_events.rs` — `event_is_enabled` fail-closed matrix (lines 187–199).
- `pm-infrastructure/tests/outbox.rs` / `outbox_handlers.rs` — claim/lease/backoff/dead-letter-park mechanics and TaskReady handler semantics.

Confirmed gaps (consistent with, and extending, the audit):

1. **No test exercises persisted `schema_version` at all** — no unsupported-version row, no dispatch-level version assertion (repo-wide test grep: zero hits).
2. **No worker-level test persists an event with no registered handler and drives `dispatch_once` to assert dead_letter status/reason** — the None-branch (`outbox_worker.rs:138–146`) is uncovered by integration tests; the panicking tests cover assembly-time registration mismatches, not the runtime path.
3. Producer-presence is enforced nowhere: `handler_assembly_covers_catalog` proves handler coverage, not producer existence — consistent with `pc.conflict.detected` surviving as handled+enabled with no producer.
4. Per the authorization, no test was executed; all of the above is source-presence evidence only.

## 9. NOT VERIFIED items and bounded disposable-environment plan

1. **Runtime dispatch of an unsupported `schema_version`** — plan (requires separate Owner authorization): on a disposable PostgreSQL, insert a `kb.analysis.completed` row with `schema_version = 2` and a well-formed payload, run one worker `dispatch_once`, and record whether the handler is invoked, the event completes, and any dead-letter/audit trace appears; compare with `schema_version = 1`.
2. **Claim-SQL-error observability** — plan: induce a transient claim failure (e.g. revoked SELECT) against a disposable DB and observe `dispatch_once` reporting `Idle` with no log/metric.
3. **All integration-test PASS/FAIL counts** — not runnable under this authorization; the audited report likewise ran none, and does not claim to.
4. **External producers** of `pc.conflict.detected` / `pc.evidence_requested` outside this repository cannot be excluded by in-repo search; treat as an architecture question for the Owner, not a verifiable absence.

## 10. Corrections to the audited report

### 10.1 Material source error (must be revised before use as a design input)

- **Claim (audit §1 item 7, §2 row 6):** "`kb.document_revision.published` … handler is notification/trace rather than retrieval-index consumer"; "not yet the intended retrieval-index implementation".
- **Reality at 44bd2be6:** the handler is the WP-3 retrieval-index consumer — it invokes `indexer::index_published_revision` (real section-FTS indexing with family-current consistency protocol) and only then records the notification (`kb_pc_handlers.rs:750–825`, `kb_service/indexer.rs:180–256`; wired since `83089a21`, 2026-11-09).
- **Root cause:** the audit reproduced the stale comments at `pm-application/src/outbox.rs:374–386` and `intake_flows.rs:771` instead of reading the handler body it cites.
- **Required correction:** revise audit §1 item 7, §2 matrix row, and §6 disposition accordingly; note that the *metadata* problem (stale WP-3 comments) remains real but its direction is inverted — the code is ahead of the comments, not behind.
- **Severity impact:** none of the mismatch findings changes; this error affects capability-mapping accuracy only.

### 10.2 Incomplete stale-metadata inventory

The audit's §4 lists the 13-event comments and the 14-item banner but misses: (a) the WP-3 "not yet landed / 留痕型" comments (§10.1); (b) the `intake_flows.rs:771` test comment; (c) that producer labels reference a file (`outbox_handlers.rs`) containing no KB/PC producers, and for `pc.conflict.detected` / `pc.evidence_requested` assert a producer where none exists (§8.6). Cleanup of all of these remains metadata-only work, to be authorized separately (audit §6.8 stands, expanded).

### 10.3 Validation-gap strengthening

Audit §5.1 is correct but understated: only 2 of 16 wire producers call `validate_payload_references`, and none of the 16 wire producers consults `event_is_enabled` (§8.4) — the enablement gate exists only on the legacy families. This makes the audit's §5.3 "gating policy must remain explicit at each business boundary" concrete: today the entire KB/PC/ProjC family is ungated at production time.

### 10.4 Cross-record precision note

DEV-REVIEW-015 §41's independent-review result records "37 `EventSpec` entries" for the same blob `e00ef3ca`. The correct CATALOG entry count is **36** (37 naive matches include the `pub struct EventSpec {` definition). The audited 2026-12-14 report's count of 36 is correct; the §41 record's count should be read as 36.

## 11. Disposition summary (§43 expected result 3)

- **Wire-contract defects** (declared payload ≠ producer/consumer reality; contract correction via review required):
  1. `pc.decision.submitted`: declared `decision` never produced; undeclared `source_ref` produced (§8.1).
  2. Undeclared **required** `task_ref` consumed by handlers of `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `pc.conflict.detected`, `projc.change_proposed` (§8.4).
  3. Undeclared `source_ref` produced by `pc.change_proposed` / `projc.change_proposed` (§8.4).
  4. Undeclared `error_detail` produced and consumed by `processing.failed` (§8.4).
  5. Undeclared optional `request_id` read by the `pc.evidence_requested` handler (§8.4).
- **Incomplete business capabilities** (not solvable by metadata edits):
  1. `pc.decision.submitted` consumer is a registered stub by recorded KP-2 decision (§8.1).
  2. `pc.conflict.detected` has no first-party producer; handler enabled (§8.2).
  3. `pc.evidence_requested` has no first-party producer; test fixture only (§8.2).
- **Merely stale comments / metadata** (cleanup under separate authorization):
  1. `kb_pc_handlers.rs` 13-event/12-consumer comments (lines 1, 39–40, 1290–1291).
  2. `pm-application/src/outbox.rs:257` "14 项" banner over a 16-entry section.
  3. WP-3 "尚未落地 / 留痕型" comments at `pm-application/src/outbox.rs:374–386` and `intake_flows.rs:771` (inverted direction — code ahead of comments).
  4. Producer labels pointing at `outbox_handlers.rs` (§8.6).
- **Enforcement gaps** (systemic, not per-event): no event-specific payload schema validation at append (2/16 producers call the DomainRef walker); no `schema_version` gate before dispatch; no production-side enablement gate on the wire family; claim SQL errors collapse to `Idle` (§8.4–8.5).

## 12. Explicit statements

- No source, migration, schema, API, CI, branch or PR was modified in any implementation repository; no test was executed; no database was created or queried; no service was started; no runtime state was mutated.
- No DEV-TASK state was changed; DEV-TASK-027 remains In Progress. This record does not accept DEV-TASK-027, does not authorize DEV-TASK-031 / DEV-TASK-036, and grants no implementation, merge, release or deployment authorization.
- The audited report remains a candidate audit input; its §10.1 correction must land before its capability map is used as a design input. The mismatch list itself (§11 row set 1) stands as independently verified.
