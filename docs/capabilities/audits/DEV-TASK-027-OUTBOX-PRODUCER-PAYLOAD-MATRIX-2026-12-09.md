# DEV-TASK-027 Outbox Producer Payload vs Wire Contract Matrix

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Source baseline: [AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Wire contract source: `crates/kb-pc-contracts/src/events.rs`
- Scope: static source trace of all 16 KB/PC/ProjC event contracts against producer JSON construction and consumer field reads. No code/tests/runtime changed.
- Status: **16-event source payload matrix completed; contract mismatches remain. Runtime replay/unknown-version validation remains open.**

## 1. Executive result

The declared 16-event catalog was compared against actual producer payload construction and handler field access. The result is not a clean contract:

- **One additional producer-vs-contract mismatch:** `pc.decision.submitted` declares `decision`, but the current generic Intake dispatcher emits `source_ref` instead. The consumer stub does not read either field, so the mismatch has been hidden by incomplete consumer behavior.
- Existing undeclared fields remain confirmed:
  - `task_ref` on `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, and `projc.change_proposed`; `pc.conflict.detected` handler also requires it although there is no first-party producer.
  - `source_ref` on real `pc.change_proposed` and `projc.change_proposed` producers.
  - `error_detail` on `processing.failed`.
- `pc.conflict.detected` and `pc.evidence_requested` still have registered handlers but no first-party business producer was found.
- `pc.decision.submitted` has a first-party producer but its registered consumer remains `PcDecisionSubmittedStub`; the stub creates a placeholder proposal reference, not a real PC proposal.
- The matrix is source evidence only. It does not prove event payload validation at append time, full producer integration coverage, replay safety across every event, or unsupported-version behavior.

## 2. Event-by-event matrix

“Declared” is `EventContract.payload_fields`; “producer” is the actual JSON object passed to `OutboxEvent`; “consumer reads” lists fields actually accessed by the registered handler, not all business semantics the event should eventually carry.

| Event | Declared payload | Actual producer payload | Consumer reads / result | Source assessment |
|---|---|---|---|---|
| `intake.received` | `intake_ref, intake_type, content_hash` | `intake_ref, intake_type, content_hash` | Intake notification/trace uses intake identity | Match |
| `kb.analysis.requested` | `intake_ref, task_ref, source_ref` | Generic Intake dispatch: `intake_ref, task_ref, source_ref`; evidence-request route uses source_ref `{kind, request_id}` | KB handler resolves intake/task/source refs | Match; producer metadata is stale in runtime catalog |
| `kb.analysis.completed` | `kb_analysis_ref, source_ref, document_ref, memory_draft_refs, conclusion` | Real snapshot and non-repository stub both emit declared fields **plus `task_ref`** | Handler requires `task_ref` and reads analysis/document refs for completion | **Mismatch: undeclared consumer-required `task_ref`** |
| `kb.cognition_signal.emitted` | `relevance, confidence, rationale, subject_refs, evidence_refs` | Same five fields | Signal router reads signal fields | Match |
| `kb.memory.approved` | `memory_ref, reviewed_by, approval_state` | Same three fields | Handler resolves memory ref and records notification/trace | Match; runtime producer metadata is stale |
| `kb.document_revision.published` | `document_ref, confirmed_by, published_at, revision_no` | Same four fields | Handler resolves document/revision and calls published-revision indexer/notification path | Match |
| `pc.analyze.requested` | `intake_ref, task_ref, signal, content_refs` | `intake_ref, task_ref, signal, content_refs` from `intake/signal.rs` | PC analysis handler reads intake/task and signal/content references | Match |
| `pc.decision.submitted` | `intake_ref, task_ref, decision` | Generic Intake dispatch emits `intake_ref, task_ref, source_ref`; no `decision` field | Stub reads `task_ref`, does not read `decision`; emits placeholder `pc.change_proposed` | **Mismatch: required declared `decision` absent; undeclared `source_ref` present** |
| `pc.analysis.completed` | `pc_analysis_ref, conclusion, refs` | PC/ProjC no-change and PC stub paths emit declared fields **plus `task_ref`** | Handler requires `task_ref` and `pc_analysis_ref`; uses result ref to complete Intake task | **Mismatch: undeclared consumer-required `task_ref`** |
| `pc.change_proposed` | `proposal_ref, governance_level, members, content_hash` | Real PC producer emits declared fields **plus `source_ref, task_ref`**; decision stub emits declared fields plus `task_ref` | Handler requires `task_ref` and `proposal_ref`; notifies pending proposal | **Mismatch: two undeclared required/produced refs; producer variants differ** |
| `pc.conflict.detected` | `conflict_ref, frozen` | No first-party business producer found | Handler calls `task_id_of` (requires `task_ref`) and resolves `conflict_ref` | **No producer; consumer-required `task_ref` absent from contract** |
| `pc.cognition.version_published` | `version_ref, version_no, snapshot_hash, proposal_ref` | Same four fields from PC publish transaction | Handler reads version ref for notification/trace | Match |
| `pc.evidence_requested` | `pc_analysis_ref, requested_about, reason` | No first-party business producer found | Handler reads `pc_analysis_ref`, optional `request_id` (fallback to event ID), `reason`, `requested_about` | **No producer; handler consumes optional undeclared `request_id`** |
| `projc.change_proposed` | `proposal_ref, governance_level, members, content_hash` | Real ProjC producer emits declared fields **plus `source_ref, task_ref`** | Handler requires `task_ref` and `proposal_ref`; notifies pending ProjC proposal | **Mismatch: undeclared consumer-required `task_ref` and produced `source_ref`** |
| `projc.cognition.version_published` | `version_ref, version_no, snapshot_hash, proposal_ref` | Same four fields from ProjC publish transaction | Handler reads version ref for notification/trace | Match |
| `processing.failed` | `failed_ref, error_code, retry_count, recoverable` | `failed_ref, error_code, error_detail, retry_count, recoverable` | Handler reads failed ref/error code/retry count and **error_detail** for report; recoverable is not used by this handler | **Mismatch: undeclared consumed/produced `error_detail`** |

## 3. Confirmed producer and consumer anchors

- Intake event construction: [`intake/mod.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/intake/mod.rs) — the same generic payload object is appended with event type selected by `dispatch_event_type`. For `pc_decide`, that selector returns `PC_DECISION_SUBMITTED`; the payload object still contains `source_ref`, not `decision`.
- PC analysis request: [`intake/signal.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/intake/signal.rs).
- KB snapshot producer and cognition signal: [`kb_pc_analysis.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-infrastructure/src/kb_pc_analysis.rs).
- KB Memory and Document publication: [`memory.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/memory.rs), [`document.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/document.rs).
- PC proposal/publication: [`pc/proposal.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/proposal.rs), [`pc/publish.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/publish.rs).
- ProjC proposal/publication: [`projc/proposal.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/proposal.rs), [`projc/publish.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/publish.rs).
- Consumer field requirements, stubs and failure reporting: [`kb_pc_handlers.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-infrastructure/src/kb_pc_handlers.rs).
- Authoritative declared field list: [`events.rs`](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/kb-pc-contracts/src/events.rs).

## 4. Required contract corrections — not authorized here

1. Resolve `pc.decision.submitted`: either change the producer to supply the declared `decision` object (and define its shape), or revise the contract to the actual source-reference semantics. Do not keep a misleading `decision` declaration merely because the stub ignores it.
2. Declare `task_ref` wherever a registered consumer requires it: `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `projc.change_proposed`; for `pc.conflict.detected`, decide whether it is a task-correlated event and then align both producer and schema.
3. Decide whether `source_ref` belongs in the PC/ProjC proposal event contract, with a typed shape and compatibility policy.
4. Declare `error_detail` in `processing.failed` if it is a supported consumer input, or stop sending/reading it.
5. Decide whether `request_id` is a formal optional `pc.evidence_requested` field or remove the fallback semantics. Do not let consumer-only undocumented fields become accidental API.
6. Add producer-side payload schema validation before append, plus tests that compare actual producer JSON key sets and types with the catalog and exercise each consumer-required field.
7. Keep `pc.conflict.detected` and `pc.evidence_requested` disabled until real producer ownership and payload contracts are established, or explicitly define them as externally produced with an authenticated producer contract.
8. Do not enable WorkPackage events until the same source/consumer/schema/version/replay gates pass.

These are implementation recommendations only. No source changes, test additions, runtime tests, database writes, migration changes or PR operations were performed.

## 5. Remaining runtime evidence

The separate Outbox runtime evidence report establishes 32/32 existing integration tests pass at this pinned baseline. It also explicitly records that unsupported-version coverage is absent. Those tests do not validate all 16 event payloads against the declared wire catalog.

Still open:

- Producer-level schema validation and exact payload tests for all 16 event types.
- Unsupported-version dispatch rejection test and defined operational outcome.
- Replay/idempotency tests for every real producer/consumer flow, including stubs and failure handling.
- No-handler worker-level end-to-end dead-letter path.
- Independent review of source matrix and runtime evidence.

DEV-TASK-027 remains In Progress. No implementation authorization is implied.
