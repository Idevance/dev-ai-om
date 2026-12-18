# DEV-TASK-027 Outbox Producer / Wire Contract Refresh — 2026-12-14

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Previous matrix: [2026-12-09 Outbox Producer Payload vs Wire Contract Matrix](DEV-TASK-027-OUTBOX-PRODUCER-PAYLOAD-MATRIX-2026-12-09.md), originally pinned to AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Current AI-PM source baseline: [`44bd2be64838032f409708d817d80c7959c0ded3`](https://github.com/Idevance/ai-pm/commit/44bd2be64838032f409708d817d80c7959c0ded3)
- Wire catalog: `crates/kb-pc-contracts/src/events.rs` blob `6bb8ea716a0258f2d363773c200253fafcef4aec`
- Runtime catalog: `crates/pm-application/src/outbox.rs` blob `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e`
- Handler assembly / payload readers: `crates/pm-infrastructure/src/kb_pc_handlers.rs` blob `ae876d861d3c4481ecb84ef5ec759e4fe102a1d5`
- Scope: current-head static revalidation of all 16 KB/PC/ProjC wire events, runtime registration, producer payloads, consumer field reads and event-version handling. No tests executed, no runtime/database access, no source changes.

## 1. Executive result

The 2026-12-09 payload matrix was refreshed against AI-PM `44bd2be6`. The wire catalog remains **16 events, all v1**. The runtime Outbox catalog contains **36 event types**: 21 have handlers and are enabled by default; 15 are intentionally unhandled and disabled. All 16 KB/PC/ProjC wire events are registered as handled/enabled.

The earlier source findings remain present at the current baseline:

1. `pc.decision.submitted` declares `decision`, but the generic Intake producer emits `source_ref` instead. The registered consumer is still `PcDecisionSubmittedStub`, not a real PC decision/proposal flow.
2. Consumer-required `task_ref` is absent from the wire declarations for `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `projc.change_proposed`; `pc.conflict.detected` handler also requires it despite no first-party producer.
3. Real PC and ProjC proposal payloads contain `source_ref` and `task_ref` beyond the declared fields.
4. `processing.failed` sends and consumes `error_detail`, which is absent from the declared payload fields.
5. `pc.evidence_requested` handler reads optional `request_id`, but that field is not declared. A test fixture can inject this event; no first-party business producer was found.
6. `pc.conflict.detected` likewise has a registered handler but no first-party business producer was found.
7. `kb.document_revision.published` is now confirmed as a real, transactional producer with a registered handler. The handler calls `indexer::index_published_revision` and performs the WP-3 retrieval-index operation; the earlier notification/trace-only characterization was incorrect and is corrected by the DEV-REVIEW-015 §43 independent review. Notification/trace is recorded only after successful indexing.

No material correction to the 2026-12-09 mismatch list is needed. The refreshed source does, however, make several ownership/metadata and validation limitations explicit below.

## 2. Current 16-event matrix

“Declared” is the wire `EventContract.payload_fields`; “actual” is the producer JSON; “consumer” is the registered handler's field access, not a claim that the downstream business capability is complete.

| Event | Declared payload | Current producer payload / source | Consumer / current result |
|---|---|---|---|
| `intake.received` | `intake_ref, intake_type, content_hash` | Same fields; `pm-application/src/intake/mod.rs` | `IntakeReceivedHandler` records intake notification/trace; match |
| `kb.analysis.requested` | `intake_ref, task_ref, source_ref` | Same fields from Intake routing; evidence-request handler also emits same shape with an evidence-request `source_ref` | `KbAnalyzeRequestedHandler`; match |
| `kb.analysis.completed` | `kb_analysis_ref, source_ref, document_ref, memory_draft_refs, conclusion` | Real repository analysis and non-repository stub both add `task_ref` | `KbAnalysisCompletedHandler` resolves task; undeclared required `task_ref` |
| `kb.cognition_signal.emitted` | `relevance, confidence, rationale, subject_refs, evidence_refs` | Same five fields from repository analysis signal producer | `CognitionSignalRouterHandler`; match |
| `kb.memory.approved` | `memory_ref, reviewed_by, approval_state` | Same three fields from human memory approval transaction | `KbMemoryApprovedHandler`; match |
| `kb.document_revision.published` | `document_ref, confirmed_by, published_at, revision_no` | Same four fields; transactional publication producer in `kb_service/document.rs` | `KbDocumentRevisionPublishedHandler`; match; invokes the WP-3 retrieval indexer before notification/trace |
| `pc.analyze.requested` | `intake_ref, task_ref, signal, content_refs` | Same fields from `intake/signal.rs` | `PcAnalyzeRequestedHandler`; match |
| `pc.decision.submitted` | `intake_ref, task_ref, decision` | Generic Intake payload is `intake_ref, task_ref, source_ref`; `decision` absent | `PcDecisionSubmittedStub` reads task identity and emits placeholder proposal semantics; producer/contract mismatch |
| `pc.analysis.completed` | `pc_analysis_ref, conclusion, refs` | Stub/no-change completion adds `task_ref`; real completion paths likewise use task correlation | `PcAnalysisCompletedHandler`; undeclared required `task_ref` |
| `pc.change_proposed` | `proposal_ref, governance_level, members, content_hash` | Real PC proposal adds `source_ref, task_ref`; decision stub also emits task-correlated placeholder | `PcChangeProposedHandler`; undeclared `task_ref` and producer `source_ref` |
| `pc.conflict.detected` | `conflict_ref, frozen` | No first-party business producer found | `PcConflictDetectedHandler` calls task resolver and therefore requires undeclared `task_ref`; producer/contract gap |
| `pc.cognition.version_published` | `version_ref, version_no, snapshot_hash, proposal_ref` | Same four fields from PC publish transaction | `PcVersionPublishedHandler`; match |
| `pc.evidence_requested` | `pc_analysis_ref, requested_about, reason` | No first-party business producer found; integration test constructs a fixture | `PcEvidenceRequestedHandler` also reads optional `request_id` and falls back to event ID; undocumented optional field |
| `projc.change_proposed` | `proposal_ref, governance_level, members, content_hash` | Real ProjC proposal producer adds `source_ref, task_ref` | `ProjChangeProposedHandler`; undeclared `task_ref` and `source_ref` |
| `projc.cognition.version_published` | `version_ref, version_no, snapshot_hash, proposal_ref` | Same four fields from ProjC publish transaction | `ProjcVersionPublishedHandler`; match |
| `processing.failed` | `failed_ref, error_code, retry_count, recoverable` | Producer sends all declared fields plus `error_detail` | `ProcessingFailedHandler` reads `error_detail` to mark Analysis Report failed; undeclared consumed/produced field |

## 3. Producer and consumer evidence at current HEAD

The following paths were read at the exact source SHA in the header:

- Intake dispatch and `intake.received`: `crates/pm-application/src/intake/mod.rs`, blob `603b0c33d7ea8ccee51e7b0a817cc2c209513dfa`. `dispatch_event_type("pc_decide")` selects `PC_DECISION_SUBMITTED`, while the single generic payload builder always emits `intake_ref/task_ref/source_ref`; there is no `decision` payload branch.
- PC analysis dispatch: `crates/pm-application/src/intake/signal.rs`, blob `11935f1fcac87a4972d5451cdacb831735298516`.
- KB/PC/ProjC result and failure consumers, stub producers, evidence-request routing and handler assembly: `crates/pm-infrastructure/src/kb_pc_handlers.rs`, blob `ae876d861d3c4481ecb84ef5ec759e4fe102a1d5`.
- KB analysis completion and cognition signal: `crates/pm-infrastructure/src/kb_pc_analysis.rs`, blob `c94a720282514ac4abe414703cf98d6c94654efc`.
- PC proposal producer: `crates/pm-application/src/pc/proposal.rs`, blob `601eb717b1ada84d892eba529f50543d7cc75b97`.
- PC version publication: `crates/pm-application/src/pc/publish.rs`, blob `f82d3f8f773a6b973d7c620478e2f4344bf01359`.
- ProjC proposal producer: `crates/pm-application/src/projc/proposal.rs`, blob `c0869270ee5fa2652e7decb97753b9ef0652a4df`.
- ProjC version publication: `crates/pm-application/src/projc/publish.rs`, blob `346a2a1ca659ddd5ae4eb838fc66bab82944a114`.
- KB Memory approval producer: `crates/pm-application/src/kb_service/memory.rs`, blob `6117583c78467ef800272d21ca30159bda3a1e02`.
- KB Document publication producer: `crates/pm-application/src/kb_service/document.rs`, blob `84ede9d19c370699dc0e0dce7c4e6577cf1468a7`.
- Wire event declarations and DomainRef structural validator: `crates/kb-pc-contracts/src/events.rs`, blob `6bb8ea716a0258f2d363773c200253fafcef4aec`.
- Runtime event registry: `crates/pm-application/src/outbox.rs`, blob `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e`.
- Worker dispatch: `crates/pm-infrastructure/src/outbox_worker.rs`, blob `7578ec703144cbb16040f72ebf98ed85ff45ee94`.
- Claim and event materialization: `crates/pm-infrastructure/src/outbox.rs`, blob `b15f9e990ec9eab658734da0bed72ff208954375`.

## 4. Runtime registration and metadata drift

Current source-derived counts:

| Catalog | Count | State |
|---|---:|---|
| Wire catalog `kb-pc-contracts::events::CATALOG` | 16 | All v1 |
| Runtime `pm-application::outbox::CATALOG` | 36 | 21 handled/enabled; 15 unhandled/disabled |
| KB/PC/ProjC wire events | 16 | All registered as handled/enabled in runtime catalog |

The runtime catalog and handler assembly have useful fail-fast alignment checks. However, comments and descriptive metadata are stale:
- `kb_pc_handlers.rs` module and assembly comments still refer to the older 13-event / 12-consumer scope, while the current wire catalog has 16 events.
- `outbox.rs` describes the KB-PC contract family as 14 items in comments, while the wire catalog now contains 16 entries.
- Some runtime producer labels still use old generic/stub names and do not precisely describe the current real producer path. In particular, labels naming `outbox_handlers.rs` point to a file with no KB/PC producers; for `pc.conflict.detected` and `pc.evidence_requested` they misleadingly imply producer locations despite no first-party producer existing. `KB_MEMORY_APPROVED` also retains a stale Phase-4 placeholder label although a human-approval producer exists. Runtime `producer` is documentation metadata, not an enforced owner identity.
- Stale WP-3 comments at `pm-application/src/outbox.rs:374–377` and `pm-infrastructure/tests/intake_flows.rs:771` claim retrieval indexing is not yet landed / the handler is trace-only. These comments are inverted relative to the implementation: WP-3 indexing was already wired through `KbDocumentRevisionPublishedHandler` at the pinned baseline.

These stale comments do not change the actual catalog or handler wiring, but they increase the chance of future omissions during contract changes.

## 5. Validation and versioning gaps re-confirmed

### 5.1 Payload schema validation is not a universal append invariant

- `kb-pc-contracts::events::validate_payload_references` validates the shape/domain of nested DomainRef objects; it does not validate the event-specific allowed/required payload key set or field types.
- Only 2 of 16 wire producers call the DomainRef validator explicitly (KB Memory approval and KB Document publication); the other 14 do not.
- `PgOutboxAppend::append` is a persistence/deduplication port; it does not universally validate event type, event enablement, event version, or event-specific payload schema.
- Consequently, the declared `EventContract.payload_fields` remains descriptive metadata rather than an append-time enforced schema. A producer can compile while omitting a required field or adding an undeclared field.

### 5.2 Persisted schema version is not checked before dispatch

The current worker routes by `event_type` and invokes the handler without comparing the persisted `schema_version` with the supported wire/runtime event version. The claim result carries the stored version, but `dispatch_once` does not gate on it. Thus a known event type with an unsupported version can reach a handler as if it were supported. All current entries are v1, so this is a forward-compatibility enforcement gap, not a claim of an observed production failure.

### 5.3 Outbox event enablement is producer-call-site behavior

The runtime registry's `event_is_enabled` correctly fails closed for unregistered and unhandled event types, and environment configuration can only narrow the enabled set. However, the generic `PgOutboxAppend` port itself does not enforce `event_is_enabled`; producers must call the gate or use an equivalent invariant. Independent review strengthened this finding: none of the 16 KB/PC/ProjC wire producers calls `event_is_enabled`; the gate is called only by legacy producer families. Thus the runtime enablement policy is not enforced on the wire-family producer path, even though all 16 are currently registered handled/enabled. The `AI_PM_OUTBOX_EVENTS` narrowing configuration therefore does not prevent these producers from appending events.

## 6. Current disposition — no implementation authorization

1. Fix candidate: `pc.decision.submitted` must carry a defined `decision` shape or its wire contract must be changed through review. A stub that ignores the missing field is not a valid compatibility strategy.
2. Contract correction: declare `task_ref` for every event whose consumer requires it, or remove task correlation from the consumer contract and implementation consistently.
3. Contract correction: decide whether `source_ref` is a formal field for PC/ProjC proposal events.
4. Contract correction: declare `error_detail` and optional `request_id` with explicit type/optionality, or remove their use.
5. Producer ownership: do not treat registered handlers as proof of a first-party producer for `pc.conflict.detected` or `pc.evidence_requested`. Assign an external producer contract or keep these flows non-production.
6. Validation: add event-specific payload validation at the producer/append boundary and producer-level key/type tests.
7. Versioning: reject unsupported schema versions before invoking handlers and test the operational outcome.
8. Update stale catalog comments/producer metadata when separately authorized; do not confuse metadata cleanup with functional closure.

The 2026-12-09 runtime evidence report remains bounded to the tests and flows it actually exercised. It does not prove all 16 payloads match the wire catalog, nor does it close unknown-version handling, full replay/idempotency coverage, or no-handler worker-level dead-letter behavior.

This is a read-only source audit. No test was run, no database was accessed, and no implementation, migration, PR, merge, release, deployment or Task-state change was made. DEV-TASK-027 remains In Progress; this report is not Owner acceptance and does not activate DEV-TASK-031 or DEV-TASK-036.


## 9. Independent review reconciliation — DEV-REVIEW-015 §43 (2026-12-14)

Independent result: [DEV-REVIEW-015 — Outbox Producer / Wire Contract Independent Review Result](../../dev/reviews/DEV-REVIEW-015-dev-task-027-outbox-wire-contract-independent-review-result-2026-12-14.md), committed to `dev-ai-om` as `b2a9e49ad209f496c17ab5a863927d59e949f784`. The result independently inspected AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`; all 14 source blobs cited by this audit were independently recomputed and matched.

### 9.1 Verdict and material correction

- Independent review reproduced the 16-entry v1 wire catalog, 36-entry runtime catalog (21 handled/enabled + 15 unhandled/disabled), producer payload traces, all four undeclared-field families, the `pc.decision.submitted` mismatch, the two producerless events, the DomainRef-only validation limitation, and the absence of schema-version dispatch gating.
- **Correction:** the `kb.document_revision.published` handler is not notification/trace-only. `KbDocumentRevisionPublishedHandler` calls `pm_application::kb_service::indexer::index_published_revision` (`kb_pc_handlers.rs:750–825`; `kb_service/indexer.rs:180–256`) and records notification/trace only after successful indexing. This is the WP-3 retrieval-index implementation, already wired by `83089a21` (2026-11-09). The audit's earlier conclusion copied stale runtime comments rather than following the handler body. The producer and declared four-field payload remain confirmed.
- This correction changes the capability map, **not** the wire mismatch findings or their disposition. The WP-3 comments are themselves stale and inverted: the implementation exists while comments still say it is not landed / trace-only.

### 9.2 Additional independent findings

- Only **2/16** wire producers call `validate_payload_references`; the remaining 14 do not.
- **0/16** KB/PC/ProjC wire producers call `event_is_enabled`; the gate is only used by the five legacy producer families. The generic append port also does not enforce it.
- Runtime producer labels naming `outbox_handlers.rs` point to a 468-line file with no KB/PC producer implementations. For `pc.conflict.detected` and `pc.evidence_requested`, the labels imply a producer location although no first-party producer exists. The `KB_MEMORY_APPROVED` label is also stale despite the existing human-approval producer.
- DEV-REVIEW-015 §41's “37 EventSpec” count is a precision error: the correct runtime catalog array count is **36**; the naive 37 match includes the `EventSpec` struct declaration. This Outbox refresh's 36 count is correct.
- Unsupported persisted `schema_version` dispatch behavior remains **NOT VERIFIED** at runtime; the independent review supplied a bounded disposable-PostgreSQL reproduction plan, which requires separate authorization.

### 9.3 Reconciled disposition

1. **Wire-contract defects requiring contract review:** `pc.decision.submitted` missing declared `decision` / emitting undeclared `source_ref`; required `task_ref` undeclared on five consumer paths; proposal `source_ref` undeclared; `processing.failed.error_detail` undeclared; optional `pc.evidence_requested.request_id` undeclared.
2. **Incomplete business capabilities:** `pc.decision.submitted` remains a recorded stub; `pc.conflict.detected` and `pc.evidence_requested` have no first-party producer at the inspected baseline. External producers cannot be excluded by in-repository search.
3. **Metadata-only cleanup candidates:** stale 13-event/12-consumer comments; 14-item banner; inverted WP-3 “not landed / trace-only” comments; inaccurate producer labels. These require separate authorization and are not functional closure.
4. **Systemic enforcement gaps:** event-specific payload validation is absent at the append boundary; only 2/16 producers call the DomainRef walker; 0/16 wire producers use the enablement gate; persisted schema version is not checked before handler dispatch; claim SQL errors collapse to `Idle`. Runtime behavior for unsupported versions remains NOT VERIFIED.

The independent review was source-only: no tests, database, service, runtime reproduction or implementation changes. This reconciliation does not authorize fixes, Task closure, DEV-TASK-031 / DEV-TASK-036 activation, merge, release or deployment.
