# AI-PM Outbox Contract and Delivery Readiness Audit

- Audit: `IDEVANCE-DOMAIN-AUDIT-01` / `DEV-TASK-027`
- Observation date: 2026-12-08
- Status: **Source-level audit complete; runtime replay/integration validation remains open**
- AI-PM source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Wire contract: `crates/kb-pc-contracts/src/events.rs` (`6bb8ea716a0258f2d363773c200253fafcef4aec`)
- Runtime catalog: `crates/pm-application/src/outbox.rs` (`e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e`)
- Handler assembly: `crates/pm-infrastructure/src/kb_pc_handlers.rs` (`ae876d861d3c4481ecb84ef5ec759e4fe102a1d5`)

## 1. Executive findings

1. The wire catalog contains **16 events**, all version 1. The runtime catalog contains **36 event types**: 21 with registered handlers and 15 intentionally unhandled/disabled entries (8 Requirement, 5 Design/ADR/Baseline, ReviewCompleted and KnowledgeBaseWriteRequested).
2. All 16 KB/PC/ProjC wire events are registered with runtime handlers and currently enabled by default. This is registration, not proof of a complete business flow.
3. Two registered event families have no first-party business producer in the inspected source: `pc.conflict.detected` and `pc.evidence_requested`.
4. `pc.decision.submitted` has a real Intake producer, but its consumer is deliberately `PcDecisionSubmittedStub`; that handler emits a placeholder `pc.change_proposed` reference rather than creating a real PC proposal.
5. `kb.document_revision.published` has a real producer and a registered Platform handler, but the current handler is notification/trace behavior; the intended WP-3 retrieval-index consumer is not yet implemented by that handler.
6. The wire field declarations omit consumer-required `task_ref` on five result/proposal events. Real producers include it on four of those paths; `pc.conflict.detected` currently has no producer. Real PC/ProjC proposal producers also include `source_ref`, which is not declared in those two proposal contracts. `processing.failed` producer includes `error_detail`, also absent from its declared field list.
7. Runtime producer metadata is stale for KB Analysis Completed, KB Cognition Signal Emitted, KB Memory Approved and PC Change Proposed. The comments describing the KB-PC wire family as 13/14 events are also stale relative to the current 16-entry contract.
8. `PgOutboxAppend` provides same-transaction insertion and tenant/idempotency-key deduplication, but does not itself validate the event schema, event enablement or all DomainRefs. Those checks are distributed across producer call sites.

## 2. Wire-contract matrix

All entries below are declared as `EVENT_VERSION = 1`. “Handler” refers to the registered consumer, not necessarily a complete downstream business capability.

| Event | Declared payload fields | Producer evidence | Registered handler | Assessment |
|---|---|---|---|---|
| `intake.received` | `intake_ref, intake_type, content_hash` | `pm-application/src/intake/mod.rs` Intake transaction | `IntakeReceivedHandler` | Real producer and consumer |
| `kb.analysis.requested` | `intake_ref, task_ref, source_ref` | Intake routing in `intake/mod.rs` | `KbAnalyzeRequestedHandler` | Real producer and consumer |
| `kb.analysis.completed` | `kb_analysis_ref, source_ref, document_ref, memory_draft_refs, conclusion` | Repository-snapshot analysis path; `complete_kb_as_stub` for non-repository input | `KbAnalysisCompletedHandler` | Real path plus explicit stub fallback; contract omits required `task_ref` |
| `kb.cognition_signal.emitted` | `relevance, confidence, rationale, subject_refs, evidence_refs` | Repository-snapshot KB analysis signal path in `pm-infrastructure/src/kb_pc_analysis.rs` | `CognitionSignalRouterHandler` | Real producer on repository path; non-repository stub intentionally emits no signal |
| `kb.memory.approved` | `memory_ref, reviewed_by, approval_state` | Human approval transaction in `kb_service/memory.rs` | `KbMemoryApprovedHandler` | Real producer and notification/state consumer; runtime producer label is stale |
| `kb.document_revision.published` | `document_ref, confirmed_by, published_at, revision_no` | Human publication transaction in `kb_service/document.rs` | `KbDocumentRevisionPublishedHandler` | Real producer; current handler is notification/trace, not the intended retrieval-index consumer |
| `pc.analyze.requested` | `intake_ref, task_ref, signal, content_refs` | RT route in `intake/signal.rs` | `PcAnalyzeRequestedHandler` | Real producer and consumer |
| `pc.decision.submitted` | `intake_ref, task_ref, decision` | Intake generic dispatcher actually emits `intake_ref, task_ref, source_ref`; it does **not** emit `decision` | `PcDecisionSubmittedStub` | **Producer/contract mismatch**; consumer ignores decision semantics and emits a placeholder proposal reference |
| `pc.analysis.completed` | `pc_analysis_ref, conclusion, refs` | Analysis result and `complete_pc_as_stub` paths in `kb_pc_handlers.rs` | `PcAnalysisCompletedHandler` | Real path plus stub fallback; contract omits required `task_ref` |
| `pc.change_proposed` | `proposal_ref, governance_level, members, content_hash` | Real proposal in `pc/proposal.rs`, plus placeholder from `PcDecisionSubmittedStub` | `PcChangeProposedHandler` | Real and stub producers coexist; contract omits `task_ref` and real producer's `source_ref`; runtime producer label is stale |
| `pc.conflict.detected` | `conflict_ref, frozen` | No first-party business producer found | `PcConflictDetectedHandler` | Handler registered but no producer; handler currently requires `task_ref`, also absent from contract |
| `pc.cognition.version_published` | `version_ref, version_no, snapshot_hash, proposal_ref` | Publication transaction in `pc/publish.rs` | `PcVersionPublishedHandler` | Real producer and consumer |
| `pc.evidence_requested` | `pc_analysis_ref, requested_about, reason` | No first-party business producer found | `PcEvidenceRequestedHandler` | Handler registered but no producer |
| `projc.change_proposed` | `proposal_ref, governance_level, members, content_hash` | Real proposal in `projc/proposal.rs` | `ProjChangeProposedHandler` | Real producer and consumer; contract omits `task_ref` and producer's `source_ref` |
| `projc.cognition.version_published` | `version_ref, version_no, snapshot_hash, proposal_ref` | Publication transaction in `projc/publish.rs` | `ProjcVersionPublishedHandler` | Real producer and consumer |
| `processing.failed` | `failed_ref, error_code, retry_count, recoverable` | Failure reporting in `kb_pc_handlers.rs::report_processing_failed` | `ProcessingFailedHandler` | Real producer and consumer; producer also sends undeclared `error_detail` |

## 3. Contract mismatches and consumer requirements

### 3.1 Required task reference omitted from the wire declarations

`pm-infrastructure/src/kb_pc_handlers.rs::task_id_of` extracts `payload.task_ref.target_id` and fails the event if it is absent. The helper is used by the handlers for:

- `kb.analysis.completed`
- `pc.analysis.completed`
- `pc.change_proposed`
- `pc.conflict.detected`
- `projc.change_proposed`

The first, second, third and fifth event producer paths inspected include `task_ref`, but their `EventContract.payload_fields` do not declare it. The conflict handler also requires it despite there being no first-party producer. These are wire-contract defects, not merely documentation style differences: a generated or independently implemented consumer following the declared field list cannot know that the field is mandatory.

### 3.2 Other producer fields omitted from the declared field lists

- Real `pc.change_proposed` and `projc.change_proposed` proposal producers include `source_ref` in addition to the declared fields.
- `processing.failed` producer includes `error_detail` in addition to the declared fields.

Decide whether each is a supported optional/required contract field or should be removed from producer payloads. Do not silently rely on undeclared extension fields as a cross-service contract.

### 3.3 Additional producer payload mismatch: `pc.decision.submitted`\n\nThe complete 2026-12-09 source comparison is recorded in [DEV-TASK-027 Outbox Producer Payload vs Wire Contract Matrix](DEV-TASK-027-OUTBOX-PRODUCER-PAYLOAD-MATRIX-2026-12-09.md). It found that `intake/mod.rs` builds one generic dispatch payload (`intake_ref`, `task_ref`, `source_ref`) and chooses the event type separately. For `pc_decide`, the event type is `pc.decision.submitted`, whose wire contract instead declares `decision`. The actual producer omits `decision` and sends undeclared `source_ref`. The registered `PcDecisionSubmittedStub` only resolves `task_ref`, so this mismatch is not caught by the stub.\n\n### 3.4 Versioning and append guarantees

- All 16 wire contracts and corresponding runtime entries are currently v1.
- `OutboxEvent` has no explicit version member; the database `integration.outbox_event.schema_version` default is 1. This is consistent for the current v1-only set, but future version changes require a deliberate write-path and consumer compatibility change.
- `PgOutboxAppend` inserts in the caller's transaction and deduplicates on `(tenant_id, idempotency_key)`. It does not invoke `event_is_enabled` or validate payload fields. Producers must gate and validate before append.
- DomainRef validation is not a universal append guarantee; selected producer paths call it explicitly.

## 4. Test and operational readiness

Existing tests cover the 16-entry wire catalog/version syntax, DomainRef reference-shape validation and selected Intake/KB/PC integration flows. The inspected test set does not establish a complete matrix proving every producer payload matches the declared contract and every consumer-required field is declared.

### 4.1 Persisted event-version enforcement gap

A follow-up source trace at the same pinned AI-PM baseline (`1e85c77d75cf145838f1068f3c1850fe07261f3d`) found a concrete runtime gap:

- `integration.outbox_event.schema_version` is persisted with default `1`.
- `pm-infrastructure::outbox::claim` selects and returns `schema_version` in `ClaimedOutboxEvent`.
- `pm-application::outbox::EventSpec` declares `event_version`; the KB/PC wire catalog is the documented wire authority.
- `OutboxWorker::dispatch_once` routes only by `event_type` and calls the registered handler without comparing the persisted `schema_version` to the runtime/wire catalog version.
- The inspected Outbox worker/handler integration tests only construct version-1 fixtures. `crates/pm-infrastructure/tests/outbox_worker.rs` has no unknown-version case; its only `schema_version` references are the v1 fixture and copying the value into another event. The handler integration fixtures are likewise v1-only.
- Consequently, an event with a known `event_type` but an unsupported `schema_version` currently reaches the current handler as if it were supported. An unknown `event_type` is dead-lettered, but that is a different check and does not protect version compatibility.

This is a **source-proven version-enforcement gap**, not a demonstrated production failure: all currently declared wire/runtime event versions are v1. It becomes operationally significant as soon as a producer writes a later version or a worker is deployed without support for that version. The runtime must fail closed for unsupported versions before invoking a handler, preserve the original event/payload for diagnosis, and expose a deterministic operational outcome. The precise policy (dead-letter versus a distinct unsupported-version state) should be settled in the implementation design; do not silently deliver or reinterpret an unsupported payload.

No runtime replay or unknown-version experiment was run as part of this read-only audit. The absence of a guard is established by the pinned dispatch code path; end-to-end behavior and recovery semantics still require tests.

### 4.2 Claim database errors are collapsed into idle

`pm-infrastructure::outbox::claim` currently returns `Option<ClaimedOutboxEvent>` and converts the SQL query result with `.fetch_optional(pool).await.ok()?`. Any database error therefore becomes `None`, exactly the same value as an empty queue. `OutboxWorker::dispatch_once` interprets `None` as `DispatchOutcome::Idle`; the worker loop sleeps and continues without emitting its normal dispatch-error warning.

This is a source-proven observability and failure-classification defect: a transient database outage can look like an idle queue instead of a failed claim. The recommended correction is to return `Result<Option<ClaimedOutboxEvent>, sqlx::Error>` and let `dispatch_once` propagate the error to the existing warning/backoff path, with a test that injects or otherwise provokes a claim query error. No runtime failure injection was performed in this audit.

### 4.3 Remaining test and operational evidence

Replay behavior across handler retries, and end-to-end idempotency for all 16 event types remain to be independently demonstrated. The source audit does not claim these integration/runtime tests passed.

Before a new event family (including WorkPackage events) is enabled, require:

1. A real business producer and real consumer (or explicitly documented observer semantics) with named ownership.
2. A complete field-level schema including every consumer-required field; producer payload validation before append.
3. Explicit event-version propagation and an additive compatibility policy.
4. Transactional producer tests, duplicate/replay tests, retry/dead-letter tests, unknown-version behavior and consumer idempotency tests.
5. A test that runtime catalog, wire catalog and handler assembly agree, with startup fail-fast preserved.

Do not add WorkPackage events as a placeholder or enable a registered-but-unimplemented handler.

## 5. Current PR reconciliation against refreshed master

Comparison base: AI-PM `master` `1e85c77d75cf145838f1068f3c1850fe07261f3d`. All four PRs remain open and Draft; no branch was rebased or modified in this audit.

| PR | Head SHA | Ahead / behind current master | Diff scope | Current disposition |
|---|---|---:|---|---|
| [#23 Planner](https://github.com/Idevance/ai-pm/pull/23) | `df81405646b060a7a17acbb95d14537317e0a7a9` | 21 / 104 | 10 documentation files only | Keep Draft; rebase/reconcile against current Requirement, WorkPackage, PC/ProjC/KB and Planner boundaries before review |
| [#29 Agent orchestration](https://github.com/Idevance/ai-pm/pull/29) | `85197ccecbc3360702590412ab6ef2f33af27c14` | 23 / 100 | 4 documentation files only | Keep Draft; rebase and reconcile Task / Run / Harness Session / Conversation boundaries |
| [#36 Product Function](https://github.com/Idevance/ai-pm/pull/36) | `c35191165a7923ceacaf8c2b5bff1d20437e74e2` | 5 / 98 | 2 documentation files only | Keep Draft; update PA-05 registry terminology to WorkObjectEntry and reconcile Product Function with PC and WorkPackage |
| [#48 trusted-human / MCP permissions](https://github.com/Idevance/ai-pm/pull/48) | `312618729a42d47b5115846f6b236496263b6050` | 39 / 2 | 9 files: code/tests/docs | Keep open; its approval/auth correction is relevant but does not implement Requirement Owner |

PR #48 check-runs for its head show four failures and one skipped job. The previously inspected job logs attribute the Linux test/doctest and Windows mirror-lock failures to inability to reach the private Kellnr registry for `cognivance-artifact-client`; public-registry verification separately fails the Digua crates.io lockfile check. This remains a CI blocker, not a green or merge-ready PR. The PR's `project_owner` approval policy fixture is not a substitute for the confirmed first-class Requirement Accountable Owner model.

## 6. WorkPackage implementation sequence and migration strategy

This is a readiness plan only. It does not authorize implementation.

### Phase A — domain and persistence foundation

1. Add the Delivery-owned `work_package` aggregate with tenant/project scope, explicit lifecycle, outcome criteria and revision/audit metadata.
2. Add typed, project-scoped relations:
   - WorkPackage ↔ Requirement (`realizes`) with pinned approved Requirement revision.
   - WorkPackage parent/child DAG (multiple parents permitted; reject self-edge/cycles).
   - WorkPackage ↔ Milestone (`contributes_to`).
   - Task → Primary WorkPackage (at most one).
3. Add typed `requirement_responsibility` and `work_package_responsibility` assignment history with Accountable / Contributor / Reviewer roles and one current Accountable Owner per object.
4. Add revisioned Milestone acceptance criteria/evidence and preserve protected human SignAcceptance.
5. Register WorkPackage itself in PA-05 as a WorkObjectEntry only where the generic cross-domain registry/activity projection is useful. Do not move WorkPackage lifecycle/state into `core.work_item`.

### Phase B — additive compatibility and producer migration

1. Ship additive tables and nullable Task assignment. Do not add a non-null WorkPackage column to existing Task rows and do not guess historical mappings.
2. Extend application/domain services and read models while preserving existing Task, Requirement, Milestone and TaskPlan contracts.
3. Upgrade every identified delivery Task writer through one transaction-safe assignment service: human REST, Discovery writeback, ProjectCommand single/batch, repository import and TaskPlan materialization. Explicitly classify administrative Tasks; no generic bypass.
4. Add WorkPackage-aware TaskPlan revision binding and stable package keys for import/decomposition proposals.
5. Add dual-read/compatibility projections where needed; keep legacy clients operational during the migration window.

### Phase C — observe, enforce and derive

1. Backfill only mappings supported by explicit evidence; leave ambiguous historical Tasks unassigned.
2. Deploy producer changes and collect a missing-primary-package audit metric/query.
3. Enforce exactly one Primary WorkPackage for every newly created delivery Task at the shared application boundary. Add database uniqueness and project/tenant FK protection; retain explicit historical/admin exceptions.
4. Implement derived progress and Requirement impact analysis from criteria, primary Tasks/evidence, child packages, blockers, human input and accepted Milestone contributions. Do not store a manually authoritative percentage.
5. Add WorkPackage events only after Section 4 gates pass.

### Rollback posture

- Before enforcement: disable the new write/read feature path; leave additive tables and recorded data intact.
- During producer rollout: retain nullable assignment and backward-compatible reads; revert individual producers to the prior contract only if doing so cannot create new delivery Tasks that violate the enabled gate.
- After hard enforcement: rollback application code only to a version that understands the new assignment invariant, or first disable the enforcement gate under an explicit controlled rollback. Do not drop tables, delete relationship history or silently detach WorkPackages.
- Prefer forward repair for data/relationship corrections. Any schema contraction or destructive rollback requires a separate approved migration and verified backup/restore plan.

### Required acceptance gates

- Cross-tenant/project FK rejection; concurrent DAG cycle prevention; self-edge rejection; multi-parent DAG support; stable-child deduplication.
- One current Accountable Owner under concurrent writes; assignment history and valid-time transitions.
- Requirement revision pinning and explicit re-baseline audit; no automatic repinning on Requirement revision change.
- Task primary-package uniqueness, all producer-path tests, explicit admin exception and idempotent retries.
- Milestone criteria revision immutability, evidence traceability and human-only acceptance.
- Derived progress correctness and impact analysis coverage.
- Outbox producer/consumer/schema/version/replay gates from Section 4.

## 7. Scope and authorization

This audit is read-only against AI-PM source. No AI-PM code, database, migration, runtime configuration, PR branch, CI configuration or PR state was changed. The documentation update in `dev-ai-om` records evidence and a proposed implementation sequence only. The five Domain Model V1.0 decisions remain confirmed; no new business decision is implied here. DEV-TASK-028 remains Proposed/inactive.


## 7. 2026-12-09 producer-payload matrix completion and correction

A follow-up pinned-source trace compared all 16 wire declarations with actual producer JSON and consumer field reads. The complete matrix is recorded in [DEV-TASK-027 Outbox Producer Payload vs Wire Contract Matrix](DEV-TASK-027-OUTBOX-PRODUCER-PAYLOAD-MATRIX-2026-12-09.md).

**Additional mismatch:** `pc.decision.submitted` declares `intake_ref, task_ref, decision`, but `intake/mod.rs` routes `pc_decide` through a generic payload builder that emits `intake_ref, task_ref, source_ref`. No `decision` field is supplied. `PcDecisionSubmittedStub` ignores decision semantics and emits a placeholder proposal. The event is therefore not contract-correct merely because the stub completes.

Other source-confirmed mismatches:
- Consumer-required `task_ref` omitted from declarations for `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `projc.change_proposed`; `pc.conflict.detected` handler also requires it despite no first-party producer.
- `source_ref` omitted from real PC/ProjC proposal payload declarations.
- `error_detail` omitted from `processing.failed` although the producer sends it and the consumer reads it.
- `request_id` is optionally read by `pc.evidence_requested` but not declared; no first-party producer was found.

The earlier table's `pc.decision.submitted` producer description should be read with this correction: the producer is real, but its actual payload does not match the declared field schema. No implementation or test correction was made.
