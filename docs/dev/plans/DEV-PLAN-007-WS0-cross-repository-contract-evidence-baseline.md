# WS-0 — Cross-Repository Cleanup Contract and Evidence Baseline

- Date: 2026-12-12
- Parent plan: [DEV-PLAN-007](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Governing designs: DEV-TASK-013 Lifecycle Design V1; DEV-TASK-014 Cleanup Authorization Design V1.3 and Owner-approved V1.3.1 bounded amendments
- Decision authority: DEV-DECISION-PACKAGE-006 and DEV-DECISION-PACKAGE-007
- Status: **Owner OR-01…OR-09 decisions accepted · Unified cross-repository logical contract Owner-confirmed 2026-12-13: V0.2 exact blob with conditions C-1…C-5 (DEV-DECISION-PACKAGE-007 §6), then its C-4/C-5 textual revision V0.3 (commit `7277c32`, exact blob `e16dd376`) confirmed after DEV-REVIEW-026 PASS (DEV-DECISION-PACKAGE-007 §7); the confirmed baseline reads as V0.2 with conditions as implemented by V0.3 · Not marked Contract Baseline Ratified; DEV-TASK-056 In Review**
- Protocol status: **Not frozen**
- Authorization: Documentation and contract analysis only. No implementation, API/DB migration, code changes, tests, host operations, physical cleanup, merge, release or deployment are authorized.

## 1. Purpose and disposition
**Latest evidence:** [DEV-REVIEW-023](../reviews/DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md), [interim source reconciliation](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md), [component evidence matrix](./DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md), [DEV-REVIEW-024](../reviews/DEV-REVIEW-024-ws0-unified-contract-v0-1-independent-review.md)（CHANGES_REQUIRED → Owner ACCEPT WITH CHANGES）and the [V0.2 unified logical contract](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md)（commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`，blob `b355709406893c0fbb660725bf14de9729b74c3f`；bounded revision of [V0.1](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md), blob `abb8e00d81f37f1bb9d2e69efb447532514f082e`；[DEV-REVIEW-025](../reviews/DEV-REVIEW-025-ws0-unified-contract-v0-2-follow-up-review.md) PASS WITH FOLLOW-UP；Owner-confirmed 2026-12-13 with conditions C-1…C-5）and its C-4/C-5 textual revision [V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`，blob `e16dd37631edfba260c337c097b78c73672a7025`；[DEV-REVIEW-026](../reviews/DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md) PASS；Owner-confirmed 2026-12-13 — V0.2 with conditions C-1…C-5 as implemented）. The five component boundaries are evidence dimensions; one Idevance Owner makes the unified contract decision.


This document maps the accepted DEV-TASK-013/014 design baseline against current AI-PM, SEM, Windows Runner and Linux Runner contracts and source evidence.

It is an integration baseline, not a new wire protocol. It identifies:
- which system is authoritative for each identity and fact;
- which identifiers are distinct even when current implementations reuse a value;
- how business Run, SEM Execution, Runner process and cleanup-resource lifecycles relate;
- which events and durable evidence are required before cleanup authorization;
- current implementation evidence and gaps;
- evidence gaps and implementation prerequisites that must be resolved before downstream workstreams can safely advance.

**WS-0 is not fully closed.** The Owner approved OR-01…OR-09 in DEV-DECISION-PACKAGE-007. This establishes the intended identity, epoch, release-proof, event, ordering and ledger-disposition baseline. Exact component evidence and consistency reconciliation remain in progress and will be submitted to the single Owner for unified confirmation. No downstream implementation work is activated by this document.

## 2. Governing ownership model

| Domain / fact | Authoritative owner | Other components may do | Must not be inferred as |
|---|---|---|---|
| Project, Task, Run, attempt, business completion/cancellation, holds, review and retention disposition | AI-PM | SEM/Runner report infrastructure facts | SEM execution state or process exit |
| Logical cleanup eligibility, authorization issuance/revocation/consume, reservation and audit | AI-PM | Runner returns local proof/refusal; SEM relays opaque requests/events | Runner-local heuristic or SEM policy |
| SEM Execution, delivery, binding, release sequencing and infrastructure reservation | SEM | AI-PM consumes authenticated events; Runner reports local facts | Task/Run business status |
| Runner identity, Computer binding and infrastructure routing | SEM enrollment/identity authority | Runner proves key possession and reports host facts | AI-PM business identity |
| Local Harness process launch, stop, exact process identity and positive process/containment observations | Runner Supervisor | SEM durably relays and records events | SEM heartbeat, transport ACK or exit code asserted by Harness |
| Host-local cleanup boundary, resource manifest, filesystem object identity, hard-link accounting and deletion journal | Runner platform adapter | AI-PM stores evidence references/digests; SEM may relay opaque cleanup facts | Path string, Run terminality or process release alone |
| Git content preservation and Worktree lifecycle | Repository/Git capability under DEV-TASK-013 ownership model; AI-PM owns business association and retention decision | Runner enforces host-local boundary; Git capability supplies immutable Worktree identity and content facts | A clean process or directory timestamp |
| Cross-system trace correlation | Sending/owning system per identifier below | Receivers persist and echo exact identifiers | Authentication or authorization |

The boundaries agree with the SEM Authority Boundary model: AI-PM owns business semantics, SEM owns execution transport/infrastructure state, and Runner owns local process truth. A transport acknowledgement is not a business acknowledgement; process exit is not Task completion; SEM release is not proof that a Worktree or execution directory has been deleted.

## 3. Canonical identity register

The names below are semantic identities, not interchangeable aliases. Reuse of the same UUID value in a current implementation does not merge their meanings.

| Identifier | Authority / issuer | Meaning and permitted use | Current evidence / gap |
|---|---|---|---|
| tenant_id, project_id, task_id | AI-PM | Business ownership and scope | Existing AI-PM domain/database identities |
| run_id, attempt_no | AI-PM | Business Run and its attempt lineage | DEV-TASK-013/014 use these as business correlation |
| repository_id | AI-PM Repository association | Repository bound to the Project/Run | Existing AI-PM repository binding |
| worktree_id | Repository/Git capability identity; AI-PM stores association | One per-Run writable Git Worktree | DEV-TASK-013 proposes it; current reclamation ledger does not store it as an immutable resource identity |
| resource_kind | DEV-TASK-014 logical contract | Exactly run_worktree or runner_execution_directory for V1 cleanup | Defined by V1.3 |
| resource_id | **AI-PM** | Stable logical identity of one cleanup resource | Owner-approved OR-01; current AI-PM reclamation ledger still uses row id + kind/run/repository/path rather than this canonical identity |
| resource_generation | **AI-PM** | Monotonic generation of the logical resource; prevents stale authorization/recovery from crossing generations | Owner-approved OR-01; no demonstrated shared implementation |
| owner_generation | **AI-PM** | Monotonic ownership assignment epoch; fences stale owner reports/actions | Owner-approved OR-02; no common implementation contract was found |
| cleanup_fencing_token | **AI-PM** | Monotonic fencing token for cleanup reservation/claim under one resource generation | Owner-approved OR-02; distinct from owner_generation, SEM binding_epoch and Runner journal sequence |
| execution_id | AI-PM creates; SEM records as opaque execution identity | One infrastructure execution attempt associated with a Run | Current AI-PM SEM dispatch maps execution_id to task_run.id. This is a current value mapping, not permission for SEM to interpret Run business semantics |
| request_id / message_id | Sending system | Stable request idempotency and message deduplication | SEM protocol draft |
| delivery_id / release_id | SEM | Durable delivery and release operation identities | SEM protocol draft/schema |
| binding_epoch | SEM | Monotonic fence for a particular Runner binding of an execution | SEM allocates; AI-PM must use the latest authenticated epoch for a bound release |
| runner_id / runner_key_version | SEM enrollment | Authenticated Runner infrastructure identity and key version | SEM protocol/schema |
| computer_id | SEM enrollment | Stable Computer identity / infrastructure slot scope | SEM architecture and Runner integration mapping |
| boot_id / supervisor_instance_id | Runner | Host boot and Supervisor incarnation | SEM protocol event payloads carry Runner observations |
| launch_id / containment_id | Runner / OS integration | Idempotent process launch and OS containment identity | SEM schema has these in process observations |
| process_identity | Runner / OS | Exact process identity, including start identity and containment evidence | PID alone is insufficient |
| authorization_id / opaque handle | AI-PM | One-time business authorization record/reference | V1.3 approved opaque online handle; the handle itself is not a self-contained authority token |
| reservation_id | AI-PM | Unique reservation for resource_id + resource_generation | V1.3 requires atomic issuance reservation; current implementation absent |
| cleanup_claim_id / journal_id / journal_sequence / receipt_id | **Runner** | Local cleanup claim, durable journal, journal-local sequence and terminal receipt identifiers | Owner-approved OR-06; exact wire schemas remain subject to unified Owner logical-contract confirmation and a separate protocol-freeze gate |
| journal_id / event_sequence | Runner for local journal; producer-specific for event stream | Durable local recovery order and deduplication | Runner architecture / SEM event contracts |
| manifest_digest | Runner computes; AI-PM records as authorization evidence | Digest of complete resource inventory and relevant identities | V1.3 requirement; not demonstrated in current Runner contracts |
| filesystem_identity / object_identity / parent_identity | Runner platform adapter / OS | Stable root, parent, file-object and link identity used for safe operations | Platform-specific; not portable as one raw field without typed semantics |
| correlation_id | Originating business/request flow | Trace correlation only | SEM contract explicitly says correlation is never authorization |

### 3.1 Resource identity model — Owner-approved logical shape, not wire-frozen

The minimum semantic identity and cross-repository message lifecycle are consolidated in [WS-0 unified logical contract V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（V0.2 的有界文字修订，落实 Owner 条件 C-4/C-5；2026-12-13 经 DEV-REVIEW-026 复核 PASS 后获 Owner 确认为统一基线，读作 V0.2 及其条件按 V0.3 落实；前序 [V0.2](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md) 为 V0.1 的有界修订，2026-12-13 获 Owner 确认、附条件 C-1…C-5）; the following remains the concise baseline summary.

The minimum semantic identity is:
- resource_kind
- resource_id
- resource_generation
- owner_generation (AI-PM-issued ownership-assignment epoch, Owner-approved under OR-02)
- business association: project_id, task_id, run_id, attempt_no, and repository_id / worktree_id where applicable
- infrastructure association: runner_id, computer_id
- Runner-observed root/parent/filesystem identity and manifest digest
- exact allowed operation

A canonical path is a locator only. It is not identity, proof of ownership or authorization.

Two separate identity layers must be preserved:
1. **Logical resource identity** — stable across services and used by AI-PM authorization/reservation.
2. **Local materialization identity** — Runner-observed filesystem root, parent, volume/device and object identities, revalidated locally immediately before destructive operations.

AI-PM is the Owner-approved issuer of resource_id and resource_generation under OR-01. Do not silently use the current reclamation ledger row id, relative_path, run_id or execution_id as a substitute.

## 4. Lifecycle separation and crosswalk

The following lifecycles are related by explicit references and evidence. They are not one shared state machine.

| Lifecycle | Authoritative component | States / observations in current design | Terminal meaning |
|---|---|---|---|
| Task / Run business lifecycle | AI-PM | Task and Run domain states; terminal Run is a business fact | Business work no longer active; not proof of process release |
| SEM Execution lifecycle | SEM | queued → assigned/bound → starting → running → releasing → released, plus failure/uncertainty | SEM infrastructure execution/binding release disposition |
| Runner process lifecycle | Runner Supervisor | starting, started, start_failed, exited, exit_status_unknown; exact process/containment evidence | Positive process/containment emptiness only when supported by evidence |
| Cleanup authorization lifecycle | AI-PM | Candidate → Evaluating → Eligible → Authorized → Dispatched → Validating → Cleaning → Cleaned; Held/Denied/Expired/Revoked/Refused/CleanupFailed/NeedsHuman | Business authorization and reservation state; not local deletion proof |
| Runner cleanup journal | Runner | Prepared → AI-PM atomic consume receipt → CleaningIntent → per-entry UnlinkIntent/UnlinkCompleted → terminal receipt | Durable evidence of exact local operation and recovery outcome |

### 4.1 Required ordering constraints

1. AI-PM makes the business Run/retention/hold decision. A terminal Run does not imply process release.
2. AI-PM requests release through SEM using the exact execution_id and tagged expected-binding state. Bound release must include the exact SEM binding_epoch; unbound release must not invent Runner/process identities.
3. SEM serializes release against dispatch/binding. A stale release cannot terminate a newer binding.
4. Runner Supervisor reports exact process and containment observations. Heartbeat loss, WSS disconnect, command receipt or missing PID is not positive exit evidence.
5. AI-PM consumes authenticated SEM release evidence and records the infrastructure outcome separately from business state.
6. Runner independently proves the cleanup resource is frozen against mutation, fully inventoried, identity-stable, free of escaped writable handles/descriptors and safe for the exact operation.
7. Runner acquires the resource-generation claim and writes durable Prepared evidence.
8. AI-PM atomically consumes the opaque authorization against that exact Prepared digest and claimant.
9. Runner persists the consume receipt and CleaningIntent before any destructive operation.
10. Runner journals every destructive namespace operation and reconciles partial state after crash.
11. AI-PM terminalizes the reservation only from the durable Runner receipt and the applicable recovery proof.

No step may be inferred from a later or weaker fact. Process exit, SEM capacity release, business Run terminality and workspace deletion are four distinct facts.

## 5. Release evidence: critical cross-repository distinction

### 5.1 What exists today

AI-PM migration 0060_sem_dispatch.sql documents delivery.task_run.sem_released_at as the time when Platform confirmed a bound/unbound release to SEM for a terminal SEM-dispatched Run; NULL means the release compensation sweep still owes SEM a release.

The current run_executor path sets sem_released_at after request_release returns Ok(_) or NotFound. This is a Platform-side release-request disposition/acknowledgement timestamp.

SEM's current draft schema separately defines:
- execution.release_status with release_id, binding_epoch, Runner identity and states including requested, stop_fenced, termination_requested, process_exited, released, cleanup_failed, release_uncertain and stale_rejected;
- process-exit evidence references for the process_exited state;
- execution.unbound_release_applied as a dispatch-fence tombstone when an unbound release wins before any Runner binding existed.

### 5.2 Required semantic correction before implementation

sem_released_at **must not be treated as proof that the SEM execution is positively released**, and must not be treated as proof that the Runner cleanup resource is safe to delete.

The contract must distinguish at least these facts:

| Fact | Evidence owner | Meaning |
|---|---|---|
| Platform release request recorded/accepted for delivery to SEM | AI-PM Outbox/response ledger | The request was sent/accepted according to the Platform↔SEM API disposition |
| Bound SEM execution release completed | SEM authenticated execution.release_status event, exact release_id + binding_epoch + required process/containment evidence | SEM's infrastructure release state for the exact binding |
| Unbound release applied | SEM authenticated execution.unbound_release_applied event, exact release_id + dispatch_fence_id | No binding/process existed under the SEM sequencer; this is not fabricated process-exit evidence |
| Runner process/containment positively empty | Runner OS/Supervisor evidence, relayed by SEM where appropriate | The exact process containment unit is empty |
| Cleanup resource eligible for destructive operation | AI-PM business eligibility + Runner local proof + atomic authorization consume | A separate gate; none of the above alone is sufficient |
| Cleanup completed | Runner durable cleanup receipt and per-entry journal evidence | Exact resource generation was removed/verified |

**Owner decision already accepted (OR-03):** AI-PM must require a distinct authoritative SEM release-completion evidence projection. For bound execution this is the exact SEM release-status event for the release_id + binding_epoch plus Runner positive process/containment-empty evidence; for unbound execution it is the exact unbound-release-applied event and dispatch_fence_id. The remaining gap is implementation and cross-component evidence, not an unmade Owner decision.

V1.3.1 makes the rule explicit: legacy sem_released_at is Platform release-request disposition only and MUST NOT satisfy the cleanup eligibility gate. The distinct OR-03 evidence projection must be implemented and proven before it can be used.

## 6. Message and event contract inventory

| Logical message/event | Direction | Authority / purpose | Minimum correlation and idempotency | Current status |
|---|---|---|---|---|
| Execution request | AI-PM → SEM | Create opaque infrastructure execution | request_id, execution_id, message_id | SEM draft contract exists |
| Binding established | SEM → AI-PM | Report Runner binding and binding_epoch | event_id, execution_id, event sequence, binding_epoch, runner identity | SEM draft schema exists |
| Delivery status | SEM → AI-PM | Report durable delivery/receipt | event_id, execution_id, delivery_id, binding_epoch | SEM draft schema exists |
| Process observed | Runner → SEM → AI-PM | Report exact process lifecycle evidence | event_id, execution_id, binding_epoch, runner/boot/supervisor/launch/containment identities | SEM draft schema exists |
| Release requested | AI-PM → SEM | Request bound or unbound release | message_id, request_id, execution_id, release_id, expected_binding; bound form includes binding_epoch | SEM draft schema exists |
| Release status | SEM → AI-PM | Report release/stop/process outcome | event_id, execution_id, release_id, binding_epoch and exact Runner identity | SEM draft schema exists; this is process/execution release, not filesystem resource deletion |
| Unbound release applied | SEM → AI-PM | Confirm unbound dispatch fence | event_id, execution_id, release_id, dispatch_fence_id | SEM draft schema exists |
| Cleanup candidate report | Runner → AI-PM, optionally via SEM | Advisory resource inventory/status | report_id, resource tuple, runner/computer, manifest digest | V1.3 logical proposal only; no shared SEM schema found |
| Cleanup authorization | AI-PM → Runner, optionally via SEM | Exact one-time destructive authority | authorization_id/opaque handle, resource tuple, operation, target Runner/Computer, manifest digest, nonce | V1.3 logical proposal; opaque online handle approved; relay envelope unresolved |
| Cleanup prepare/consume | Runner ↔ AI-PM | Atomic consume bound to durable Prepared evidence | authorization_id, reservation/claim identity, Prepared digest, Runner/Computer, journal identity | V1.3 normative semantics; no cross-repo wire/API schema |
| Cleanup refusal/result | Runner → AI-PM, optionally via SEM | Report accepted-for-validation/refusal and reason | authorization_id, resource generation, local evidence digest, journal sequence | V1.3 logical proposal only |
| Cleanup receipt | Runner → AI-PM, optionally via SEM | Report cleaned/already-absent/partial outcome | authorization_id, resource generation, receipt digest, journal sequence, manifest/tombstone refs | V1.3 logical proposal only |
| Hold/revoke | AI-PM → Runner, optionally SEM relay | Prevent not-yet-consumed authorization from proceeding | authorization/resource tuple, issuer sequence/fence | V1.3 logical proposal; online consume is authoritative |

### 6.1 Transport and delivery rules

- SEM remains the normal relay for infrastructure messages, but it is not the cleanup authorization issuer.
- A direct fallback, if later retained, must preserve the same AI-PM issuer identity, online authorization state, idempotency and audit correlation.
- SEM may validate its envelope and route opaque cleanup payloads; it must not parse business authorization or choose a resource.
- Platform↔SEM Outbox/Inbox is at-least-once and idempotent. A transport ACK is not the authoritative resource-release event.
- SEM event consumers must deduplicate event_id and enforce per-execution event ordering using execution_event_sequence; callback ACK must follow durable AI-PM Inbox commit as specified by the bilateral contract.
- A retry must reuse the original operation identity and canonical body. Same identity with a changed body is a conflict.
- A cleanup retry after consumed authorization is not a replay. It requires the V1.3 terminalization/re-generation rules and a fresh authorization.

## 7. Requirement-to-owner-to-proof matrix

| Requirement | Decision / authority | Enforcing component | Required observable proof | Current evidence status |
|---|---|---|---|---|
| Business eligibility and holds | AI-PM | AI-PM application/transaction | Eligibility snapshot, hold state, policy version, audit | Business state exists; cleanup-specific full predicate not demonstrated |
| Stable resource identity/generation | Owner-approved OR-01: AI-PM issues logical identity/generation; Runner attests local materialization | AI-PM logical registry + Runner local binding | Unique resource tuple, generation lineage, local root identity | **Not implemented in inspected source** |
| Single active reservation per generation | AI-PM | AI-PM DB transaction/unique constraint | Reservation record and concurrency test | **Gap** |
| Opaque online authorization | AI-PM | AI-PM issuer | Online lookup/consume receipt, revocation ordering | Design approved; implementation absent |
| Atomic consume | AI-PM | AI-PM transactional authority | Same prepared digest returns same receipt; conflicting claimant denied | Design only |
| SEM release command delivery | AI-PM + SEM | Outbox/Inbox + SEM release sequencer | Request/release IDs, binding fence, durable response/event | Partial existing contract; cleanup eligibility semantics unresolved |
| SEM release completion | SEM | SEM event ledger | Authenticated release-status or unbound-release-applied event, exact sequence and binding | Draft schema exists; AI-PM field currently records request disposition, not completion proof |
| Process/containment emptiness | Runner | OS-specific Supervisor | Exact process identity and positive Job Object / cgroup emptiness evidence | Partial process-containment capability; cleanup-specific proof not demonstrated |
| Content preservation | AI-PM policy + Git capability | Git adapter / Runner manifest | Complete content manifest and protected-work decision | Design only; platform evidence incomplete |
| Mutation exclusion | Runner | OS-specific security boundary | Writer closure, process/helper/handle/descriptor non-escape proof | Not demonstrated on either platform |
| Filesystem object identity / no-follow deletion | Runner | OS filesystem adapter | Root/parent/object identity checks and handle/descriptor-relative unlink evidence | Not demonstrated end-to-end |
| Hard-link boundary | Runner | OS filesystem adapter | Complete in-resource names equal link count; per-name journal | Design only |
| Durable partial cleanup recovery | Runner + AI-PM | Runner journal + AI-PM reservation ledger | Prepared/consume/intent/completion/terminal receipt and crash recovery | Design only |
| Cross-service audit | Each authority | AI-PM, SEM, Runner journals | Correlated immutable records without secret/token leakage | Partial existing infrastructure audit; cleanup chain not demonstrated |
| Cross-platform conformance | Joint contract owners | Shared fixtures + platform suites | Exact-head reproducible fault-injection results | Not yet produced |
| Independent security acceptance | Separate reviewer | Independent review process | Reviewer identity, exact commit set, findings and retest evidence | Not yet produced |

## 8. Current source evidence pinned for this baseline

The following files were read from GitHub. Blob SHA is recorded to make this analysis reproducible.

| Repository | File | Blob SHA | Evidence relevant to WS-0 |
|---|---|---|---|
| dev-ai-om | DEV-TASK-014 V1.3 | 0457035547eb1eb467f00037e578c51ccef5aefc | Resource tuple, opaque authorization, eligibility, message proposal, consume and recovery semantics |
| dev-ai-om | DEV-TASK-013 Lifecycle V1 | c47dc2b370b54a7f7c8c7ea708217b0a507aed5e | Separate Repository/Worktree/Runner execution/process/evidence identities and lifecycle |
| dev-ai-om | DEV-DECISION-PACKAGE-006 | 438c6f0a5753054a3fe97d01255a298225003c4b | Owner-approved business and cleanup decisions |
| sem | Execution Identity/Lifecycle/Fencing/Delivery contract draft | a353eb76a6e3a5da60a22d7fe72497958e16d32b | Identity ownership, Runner binding and infrastructure lifecycle |
| sem | Platform–SEM execution message protocol draft | f7b96d5dd4ace3b6a11b4a5b840aa91f751f219c | Request, binding, release request and event semantics |
| sem | Platform–SEM JSON Schema draft | 83664b081ba16dd2b43341c9e7dd650aa3b0c016 | Strict bound/unbound release branches and release-status payload |
| sem | SEM authority boundary model | fb00e7b4414bc6efc9fc87f11541d62ad31f5193 | Sole authority split and independent lifecycle model |
| sem | D-05 lifecycle/crash-consistency draft | ee09013e59dab47c29ac569e339090b71a3dbd9f | Identity tuple, durable-before-effect and independent fencing |
| ai-pm | workspace_reclamation.rs | f430ed9e2969baaa02c90baa5c968e6a286e2b52 | Metadata-only staging; current 30-day default; worktree + mirror candidate kinds; claim lease |
| ai-pm | 0055 workspace reclamation ledger migration | 7cebbd0ec7c1633598da9f7c5164a9cc87fd6f51 | Current ledger fields and uniqueness are based on Run/repository and mirror/repository, not canonical resource ID/generation |
| ai-pm | run_executor.rs | 850b28ec055dd212868609b91d3f9b7d7d07f992 | sem_released_at set after release request returns Ok or NotFound |
| ai-pm | 0060 SEM dispatch migration | f9aa9d58da14be26739357d47b5d57e367b83714 | Column comment defines sem_released_at as Platform-confirmed release to SEM |
| window-runner | Windows architecture baseline | 4c7a03c20fc15aaa0e64d7075efe0bfacba5fc06 | Runner owns local Supervisor/process identity/Job Objects/journal |
| window-runner | SEM integration boundary | bef53ecf1542395943765e2dcb98f45a984a12ca | SEM contract dependency; local process safety and infrastructure identity |
| linux-runner | Linux Process Core v0.1 | 9eb6f303a02acbd79c1973388b3749da1f946f31 | Process identity; cgroup emptiness required for slot release; Workspace preparation excluded |

This is a source-document audit, not a build, test, runtime, filesystem or host-capability validation.

## 9. Historical open questions — superseded by DEV-DECISION-PACKAGE-007

1. **Resource identity issuer:** Which authority allocates stable resource_id and resource_generation? Recommended direction for decision: AI-PM owns logical resource identity/generation and generation lineage; Runner creates and attests local materialization identity. The Repository/Git capability remains authoritative for Worktree identity and content lineage.
2. **Owner generation vs fencing token:** Define whether owner_generation is an authority-ownership epoch and fencing_token is a claim-specific monotonic token. Name the issuer and comparison scope for each; do not reuse SEM binding_epoch for cleanup claims.
3. **SEM release proof:** Ratify the exact bound and unbound event predicate AI-PM must persist before considering SEM execution release complete. Clarify that sem_released_at is request disposition only, or introduce a separately named evidence field/event projection.
4. **Process-empty evidence:** Define which Runner proof is required for Windows Job Object/process containment and Linux systemd scope/cgroup, and how SEM carries the evidence without becoming its authority.
5. **Cleanup message transport:** Decide the logical SEM relay envelope and callback event family for CleanupCandidateReport, CleanupAuthorization, Prepare/Consume, Refusal and CleanupReceipt. Keep payload opaque to SEM.
6. **Cleanup attempt identity:** Ratify cleanup_claim_id / cleanup_attempt_id semantics and their relationship to reservation_id, authorization_id, Runner journal_id and event sequence.
7. **Event ordering and ACK:** Ratify durable AI-PM Inbox commit-before-ACK, event sequence gap handling, replay window and reconciliation query for cleanup events.
8. **Resource scope enforcement:** Confirm AI-PM legacy repository_mirror candidate staging is excluded from V1 physical cleanup; keep mirrors metadata-only/held until a separate Owner-approved policy and contract exist.
9. **Current resource ledger disposition:** Decide whether the existing workspace_reclamation ledger is retained as a metadata-only candidate inventory, migrated later, or superseded by a new resource-generation/reservation ledger. No migration is authorized by this document.

## 10. Current WS-0 unified confirmation criteria

WS-0 may be marked **Contract Baseline Ratified** only when all of the following exist:

- One reviewed canonical identity register with issuer, type, uniqueness scope, lifecycle and persistence owner for every ID, as consolidated in [WS-0 unified cross-repository logical contract V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (the Owner-confirmed text — V0.2 with conditions C-1…C-5 as implemented).
- One state/event crosswalk with no semantic alias between Task/Run, SEM Execution, Runner process and cleanup resource.
- An explicit, evidence-backed SEM release completion predicate; request acceptance and process/resource release are not conflated.
- A cleanup message/event envelope and idempotency/replay/ordering contract shared by AI-PM and SEM, with Runner payload semantics and no business interpretation in SEM; the exact logical contract is [V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`, blob `e16dd37631edfba260c337c097b78c73672a7025`), the bounded textual revision of [V0.2](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md) (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`), which passed DEV-REVIEW-026 and is Owner-confirmed 2026-12-13; the FU-1…FU-5 textual fixes required before any WS-1/WS-2 implementation authorization (C-5) are landed and re-reviewed, so that precondition is satisfied — implementation authorization remains a separate gate.
- A resource identity/generation and claim/reservation contract with transactional uniqueness and crash recovery.
- A component-to-proof matrix covering AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git, reviewed as one package by the Idevance Owner.
- Exact source blob references and unresolved assumptions updated; no contradictory legacy text presented as current authority.

As of 2026-12-13 the unified logical contract is **Owner-confirmed — V0.2 with conditions C-1…C-5 as implemented by V0.3 exact blob `e16dd376`**, while WS-0 remains **In Review — not yet Contract Baseline Ratified**: the gates retained in V0.3 §10 (identical to V0.2 §10: OR-03, R-1, R-2, R-9, R-13, R-14, R-16, SEM-relay producer authentication mechanism, independent security review, protocol details) are still open, and Owner Task acceptance of DEV-TASK-056 is pending. Non-destructive documentation and capability analysis may proceed within authorization; WS-3/WS-4 destructive enforcement, destructive tests and protocol freeze remain blocked.

## 11. Change and authorization boundary

This artifact records the accepted DEV-TASK-013/014 and OR-01…OR-09 decision baseline. V1.3.1 is the Owner-approved bounded text amendment; it does not change the technical semantics of OR-01…OR-09.

No code or schema was changed in ai-pm, sem, window-runner or linux-runner. No tests, host operations, filesystem mutations or physical cleanup were performed. No implementation Tasks were created or activated. Protocol freeze, merge, release and deployment remain separately unauthorized.


## 12. Owner resolution package prepared — 2026-12-12

Prepared [WS-0 Owner Resolution Package](./DEV-PLAN-007-WS0-owner-resolution-package.md), commit `2f4227a616a75bb78a60a7905d249dcf21a0fa75`.

The package originally presented proposed dispositions and acceptance evidence for OR-01 through OR-09. These were subsequently approved by the Owner and recorded in DEV-DECISION-PACKAGE-007. OR-08 remains a reaffirmation of D14-7, not a new scope decision. This historical preparation note is superseded by the Owner decision record and the unified governance correction in §14.

The recommendations clarify canonical resource identity/generation, ownership and fencing scopes, SEM release-completion evidence, OS-specific process-empty proof, cleanup event family, reservation/claim/journal IDs, event ordering/ACK, and metadata-only disposition of the legacy reclamation ledger.

No implementation Tasks or source changes were created. WS-0 remains mapping complete / ratification blocked.


## 13. Contract-owner response pack prepared — 2026-12-12

Created [WS-0 Contract Owner Ratification Response Pack and SEM Release Proof Proposal](./DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md).

The pack provides:
- A wire-neutral bound/unbound SEM release-completion proof predicate;
- Explicit distinction between request acceptance, process-empty, SEM release completion and filesystem cleanup;
- Event identity, producer sequence, digest, durable inbox/ACK and replay requirements;
- Five technical component evidence checklists (AI-PM, SEM, Windows Runner, Linux Runner, Repository/Git), not five human approval sheets;
- A common evidence-backed acceptance/rejection response template and WS-0 closure gates.

This historical response pack has been superseded by the unified Owner response aid. The five technical boundaries remain evidence dimensions; the Idevance Owner is the single final decision authority. This document does not define a wire schema or authorize implementation, API/DB migration, tests, host operations, physical cleanup, merge, release or deployment.


## 14. DEV-REVIEW-023 and unified governance update — 2026-12-12

DEV-REVIEW-023 reviewed exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc` and returned **CHANGES_REQUIRED before protocol freeze; design-baseline direction accepted**. R-1…R-16 and scenarios 56–67 are tracked in [V1.3.1 Owner-approved bounded amendments](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md).

The former five contract-owner designation/ratification process is superseded. Idevance is a one-person company: the Owner makes one unified cross-repository decision. AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git remain separate evidence boundaries. Optional LLM reviews are advisory only.

Key review consequences:
- **R-1:** Git preservation must cover stash, stash reflog, reflog-only/dangling objects, in-progress Git operation state, Worktree administration metadata and actual Git topology/shared object database locations. Clean `git status` is not sufficient.
- **R-2:** Windows/Linux mutation exclusion and writable handle/descriptor non-escape remain unproven. This blocks WS-3/WS-4 destructive enforcement until platform capability specifications and evidence exist.
- **R-3…R-7:** overlapping-scope mutual exclusion, independent child Worktree qualification, read-only reconciliation, OR-01/OR-05 message-family convergence and current fencing-token validation are added to V1.3.1.
- **R-8…R-16:** precision, canonical digest, durability, threat-boundary, disaster-recovery, snapshot-loss, provisioning interlock and platform-specific filesystem requirements are tracked.
- **OR-03:** legacy `sem_released_at` is request disposition only; the separate authoritative SEM release-completion projection must be implemented before cleanup eligibility relies on release completion.

No code, DB/API schema, tests, host operations or physical cleanup were performed by this documentation update. Protocol freeze and implementation authorization remain separate and ungranted.
