# WS-0 统一跨仓库逻辑契约候选 V0.3

- Date: 2026-12-13
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Governing Owner decisions: [DEV-DECISION-PACKAGE-006](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md), [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Design baseline: [DEV-TASK-014 V1.3.1](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md)（Owner 批准精确 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`；当前文件 blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`。规范性段落与批准文本逐字节一致——由 [DEV-REVIEW-024](../reviews/DEV-REVIEW-024-ws0-unified-contract-v0-1-independent-review.md) 以 `git diff` 独立核对，并由 V0.3 撰写会话以 blob 间 `git diff` 复核：差异仅为状态行、"End of" 措辞与文末 Owner disposition 记录）
- Bounded revision of: [V0.2 candidate](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md)（精确 blob `b355709406893c0fbb660725bf14de9729b74c3f`，内容提交 `98b048ed3e8aae65519f4a7b5e0375c2340dceef`，保持不动；更早的 [V0.1](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md) blob `abb8e00d81f37f1bb9d2e69efb447532514f082e` 同样保持不动）
- Owner confirmation of V0.2: **ACCEPT — V0.2 精确 blob 确认为统一 WS-0 逻辑契约基线，附条件 C-1…C-5**（2026-12-13；[DEV-REVIEW-025](../reviews/DEV-REVIEW-025-ws0-unified-contract-v0-2-follow-up-review.md) §6、[DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §6）。**已确认基线仍是 V0.2 精确 blob；本 V0.3 只是落实条件 C-4/C-5 的有界文字修订候选，待独立复核与 Owner 对本精确 blob 的确认，不得替换"已确认基线"指针。**
- Independent review chain: [DEV-REVIEW-024](../reviews/DEV-REVIEW-024-ws0-unified-contract-v0-1-independent-review.md) blob `42bd0356927a02289b2ad8a17cc1298d1ad4bea7`（V0.1 审查，verdict **CHANGES_REQUIRED (bounded)**，Owner disposition **ACCEPT WITH CHANGES**）→ [DEV-REVIEW-025](../reviews/DEV-REVIEW-025-ws0-unified-contract-v0-2-follow-up-review.md) blob `c89a6c831f8c86f41c5638ffd910cc34bc7d372e`（V0.2 跟进复核，verdict **PASS WITH FOLLOW-UP**：新发现 FU-1…FU-6，Owner 条件 C-1…C-5）。本 V0.3 落实其中 C-4/C-5 所要求的文字更正，逐项对照见 §15。
- Evidence baseline: [WS-0 Cross-Repository Evidence Baseline](./DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Status: **Proposed logical contract candidate · Owner 已确认的统一 WS-0 基线为 V0.2 精确 blob `b3557094…`（附条件 C-1…C-5）· V0.3 是落实 C-4/C-5 的文字修订候选，待独立复核与 Owner 对精确 blob 的确认 · Not protocol-frozen**
- Authorization: Documentation and read-only contract reconciliation only. No wire/API/schema freeze, implementation, migration, tests, host operations, destructive tests, physical cleanup, merge, release or deployment.

## 1. Purpose and disposition

This document consolidates the already Owner-approved semantics of OR-01, OR-02, OR-05, OR-06 and OR-07 into one cross-repository logical contract. It closes terminology and lifecycle gaps exposed by DEV-REVIEW-023 R-3, R-5, R-6 and R-7, and explicitly connects resource registration/provisioning to cleanup authorization.

It is a **logical semantic contract candidate**, not a wire schema. It does not select JSON/Protobuf/HTTP shapes, cryptographic algorithms, canonical byte serialization, database tables, endpoint names or transport implementation. Those remain separate protocol-freeze and implementation decisions.

### 1.1 What is already decided vs what this candidate asks the Owner to confirm

Already Owner-approved and unchanged:
- AI-PM issues canonical resource identity/generation and owns cleanup business authorization.
- Runner attests and enforces local materialization identity.
- Git/Repository capability owns Worktree identity and Git content lineage.
- owner_generation, cleanup_fencing_token, SEM binding_epoch and Runner journal sequence are distinct, typed values with separate issuers/scopes.
- SEM is the normal opaque relay; AI-PM is the only online authorization issuer and consume authority.
- Identifier ownership, producer-scoped event ordering, durable Inbox commit-before-ACK, duplicate/conflict and gap/replay semantics follow OR-05/06/07.
- V1 scope remains Run Worktrees and Runner execution directories only; caches/mirrors remain excluded under D14-7.
- Legacy workspace_reclamation remains metadata-only under OR-09.

Candidate refinements requiring one unified Owner confirmation:
1. Exact uniqueness scopes and lifecycle rules for the OR-01/02/06 identifiers below.
2. The explicit resource-registration/provisioning/generation message family required to close R-6, using the V1.3.1 §V/§U.4 approved names plus the disclosed names that are not in the §V list: `resource.registered` (new; disclosed in §3.4) and `cleanup.hold_or_revoke` (carried over from the V1.3.1 base §5.5 `CleanupHoldOrRevoke`; omitted from the §V list; disclosed in §5.1).
3. The resource-overlap reservation **and provisioning-supply** interlock required by R-3.
4. The complete logical envelope and producer-stream sequence scope needed to make OR-05/07 interoperable, including the bounded blocking scope of sequence gaps.
5. The atomic consume checklist — explicitly a **superset of V1.3.1 §A.1** — and the current-fencing-value check required by R-7.
6. The retry/reconciliation relationship between reservation, cleanup_attempt_id, claim, journal and receipt.
7. The V0.2-only refinements listed in §14 (snapshot-freshness refusal, new-resource vs new-generation discrimination, unregistered-resource disposition, stream-gap blocking scope, SEM-relay producer-authentication trust rule).

No refinement may change the approved authority split or weaken any V1.3.1 safety gate.

### 1.2 Normative priority and superset clause (added in V0.2)

V1.3.1 remains the governing design text. Its normative paragraphs — base §§1–14, the F-1…F-11 segments A–R, and the V1.3.1 segments S–Z plus AA — **continue in force unchanged**. This candidate only refines, never loosens:

1. Every checklist, step list or enumerated rule set in V0.2 is a **restatement plus refinement**, and each one MUST be read as a **superset requirement** relative to its V1.3.1 counterpart (§A.1, §A.2, §L, §O, §U, §V, §Y). Where a V0.2 list is silent on a point that V1.3.1 requires, the V1.3.1 requirement still applies; silence is never a relaxation.
2. Conversely, where V0.2 and V1.3.1 conflict, **V1.3.1 governs** until the Owner confirms the unified contract; after confirmation this candidate governs its own refinements subject to the same no-weakening rule.
3. Message and result **names** follow the approved V1.3.1 names (§V, §U.4) with minimal deviation; the names not present in the §V list are disclosed in §3.4 and §5.1 and require explicit Owner confirmation: `resource.registered` (genuinely new; V1.3.1 defines no registration-announcement message) and `cleanup.hold_or_revoke` (present in the V1.3.1 base §5.5 as `CleanupHoldOrRevoke` and consistent with F-6 rules 1–2, but omitted from the §V list). Until such confirmation, V1.3.1 names are authoritative.
4. Any future amendment that would weaken a fail-closed invariant listed here or in V1.3.1 requires a separate Owner decision and is out of scope for every task authorized to edit this candidate.

## 2. Authority and non-interchangeable identities

| Fact / identity | Sole authority or issuer | Contract meaning | Explicit non-equivalence |
|---|---|---|---|
| Project / Task / Run / attempt | AI-PM | Business scope and lifecycle | Not SEM Execution or filesystem resource identity |
| execution_id / release_id / binding_epoch | SEM execution contract (execution_id originates with AI-PM) | Infrastructure execution, release operation and Runner-binding epoch | Not resource_id, owner_generation or cleanup_fencing_token |
| dispatch_fence_id | SEM | Unbound-release fencing epoch inside SEM's dispatch/release sequencing | Not cleanup_fencing_token, owner_generation or resource_generation; referenced by §9 / OR-03 unbound-release evidence only |
| claim_token | Legacy cleanup ledger (AI-PM legacy tables): the claim/lease token record is `delivery.task_run_cleanup.claim_token` (migration 0054); `workspace_reclamation` carries only a claim field | Legacy metadata bookkeeping token of the pre-V1 reclamation flow | Explicitly NOT cleanup_fencing_token, reservation or authorization; carries no cleanup authority under OR-09 |
| resource_id | AI-PM | Opaque stable logical cleanup-resource identity | Not ledger row ID, Run ID, execution_id, worktree_id or path |
| resource_generation | AI-PM | Monotonic materialization generation under resource_id | Not owner_generation, binding_epoch or journal_sequence |
| owner_generation | AI-PM | Monotonic ownership-assignment epoch for a resource | Not cleanup attempt/claim fence |
| cleanup_fencing_token | AI-PM | Monotonic cleanup reservation/claim fence under one resource generation | Not owner_generation, SEM binding_epoch, lease expiry or timestamp |
| worktree_id / branch / Git lineage | Repository/Git capability | Immutable Worktree identity and content provenance | Not AI-PM cleanup-resource identity |
| local materialization identity | Runner platform adapter | Root, parent, filesystem/volume and object identities actually provisioned on one host | Not a path string or Git identity |
| reservation_id / authorization_id / cleanup_attempt_id | AI-PM | Business serialization, one-time authority and attempt correlation | Not Runner local claim/journal identifiers |
| cleanup_claim_id / journal_id / journal_sequence / receipt_id | Runner | Local exclusive claimant, durable journal, journal-local order and outcome receipt | Not distributed fencing or AI-PM authorization |
| message_id / event_id | Sending event/command producer | Idempotency and delivery identity | Not authorization or business identity |
| correlation_id | Originating request flow | Trace correlation only | Never authorization, ordering or fencing |
| AI-PM producer/inbox sequence | AI-PM (event producer and Inbox roles) | AI-PM's own durable outbox sequence per AI-PM producer stream, and the per-producer `(producer identity, producer_stream_id, producer_sequence)` record the Inbox stores for every accepted event (V1.3.1 §V) | Not a global order; never compared across producers/streams |

A receiver must preserve the original issuer and semantic type. No component may reinterpret an identifier merely because two systems currently serialize the same UUID value.

## 3. Canonical resource identity and registration lifecycle — OR-01

### 3.1 Logical resource tuple

Every V1 cleanup resource is addressed by:

`(resource_kind, resource_id, resource_generation)`

Allowed `resource_kind` values are exactly:
- `run_worktree`
- `runner_execution_directory`

The AI-PM registry is authoritative for the tuple. `resource_id` is opaque and immutable. `resource_generation` is strictly monotonic within one `resource_id`; it identifies one host-local materialization generation and prevents stale authorizations, claims, journals or receipts from crossing a replacement boundary.

A canonical path is only a locator. It MUST NOT be used as resource identity, proof of ownership or authorization.

### 3.2 Registration and provisioning

1. AI-PM creates the logical resource record and allocates `resource_id` plus the initial `resource_generation` before or as part of the provisioning intent.
2. AI-PM records the intended Project/Task/Run/attempt, resource kind, target Runner/Computer assignment and current `owner_generation`.
3. Runner provisions the host-local resource through its platform/Repository capability boundary and returns a provisioning attestation.
4. For `run_worktree`, the Repository/Git capability supplies `worktree_id`, repository identity, branch, base commit and Git lineage; Runner attests the resulting local materialization. AI-PM associates, but does not invent, the Git identity.
5. For `runner_execution_directory`, AI-PM allocates the logical identity and Runner attests the created root.
6. AI-PM accepts the attestation only when the resource tuple, owner assignment, Runner/Computer and provisioning intent match. The accepted attestation becomes the initial local-materialization evidence snapshot.

**Provisioning supply interlock (V0.2, implements V1.3.1 §Y.9 / scenario 63 — UC-2; V0.3 adds the recovery condition and enforcement attribution, FU-3):** while any resource generation holds a non-terminal cleanup reservation or declaration, or is inside an active freeze/quiesce window, supply is refused — within every physically overlapping scope of that reservation (as recorded by §4.3 overlap relations, and treating unprovable-disjoint as overlapping):

- new resource registration and new provisioning for sub-resources (including child Worktrees inside a container execution directory) — refused by AI-PM;
- write admission / re-materialization into the affected scope — its closure is enforced locally by the Runner (V1.3.1 §J.3 quiesce step 1: close the resource's write-admission gate so no new execution process or writer can obtain access), not by AI-PM;
- creation of sub-resources of any kind under the affected scope — refused by AI-PM.

The interlock is fail-closed: when the overlap relation or reservation state cannot be evaluated, supply is refused. **Recovery condition (V1.3.1 §Y.9 second sentence, FU-3): provisioning may resume only after the cleanup reservation is safely terminalized and the resource identity state is reconciled.** The interlock does not by itself authorize any cleanup; it only prevents new dependencies from being created inside a scope that may soon be destructively cleaned.

**Unregistered host-local resources (V0.2, UC-11):** a host-local resource that was provisioned outside the registration flow and has no accepted provisioning attestation never acquires cleanup eligibility by discovery, inventory or path evidence alone. Such resources remain Held/NotEligible pending audited human disposition, consistent with OR-09 (missing identity evidence means Held/NotEligible, never auto-eligible).

The provisioning attestation must semantically bind:
- resource kind, ID and generation;
- owner_generation and intended Runner/Computer;
- host boot and Supervisor instance;
- root and parent object identities;
- filesystem/volume identity and declared filesystem type;
- canonical path locator (diagnostic/lookup only);
- provisioning profile and boundary version;
- initial inventory/manifest reference and digest;
- for Worktrees: worktree_id, repository ID, branch/base commit and Git common-dir/object-database/ref topology references;
- parent/child physical containment relationships, when present.

### 3.3 Generation and reassignment rules

- Replacing the root, volume/object identity or security boundary creates a new resource generation. Continuity that cannot be proven is treated as replacement; the prior generation is retained for reconciliation.
- A path rename alone does not create a new generation if the same root/parent/object identity and security boundary are positively proven.
- **New resource vs new generation (V0.2, UC-10 — discrimination criterion confirmed per OR-01 by the Owner on 2026-12-13, DEV-REVIEW-025 §6 C-3):** a new Run attempt that provisions a new Worktree identity, or any new Worktree/directory identity, is a **new resource** (`resource_id` fresh, generation initialized). Re-materialization of the **same** logical Worktree/execution-directory identity **within the same attempt** (same attempt-scoped logical identity, replaced host-local materialization) is a **new `resource_generation`** of the same `resource_id`. This restates DEV-DECISION-PACKAGE-006 D13-5's "new local resource generation" at attempt granularity, as confirmed; any future change to this discrimination line requires a separate Owner decision (§1.2(4)).
- A cross-host reconstruction is a distinct host-local cleanup resource and MUST receive a fresh resource_id plus its initial resource_generation; it links provenance to the source Worktree/commits/artifacts but does not reuse the prior host's local materialization evidence or authorization. This applies DEV-DECISION-PACKAGE-006 D13-5's new host-local resource identity/generation rule.
- After partial destructive mutation, the current generation is non-reusable until read-only reconciliation establishes the outcome. A subsequent materialization requires a fresh generation; an in-progress partial cleanup is never retried by silently incrementing the generation.
- Ownership reassignment changes `owner_generation`; it does not by itself change `resource_generation` if the materialization identity remains unchanged. If the host-local materialization changes, apply the generation rule above.
- Every generation transition is append-only and references the prior generation and reason. Timestamps alone do not establish generation order.

### 3.4 Resource registration message family — R-6

Message names follow the approved V1.3.1 §V/§U.4 names with minimal deviation (V0.2, UC-4). The identity/provisioning family uses the `resource.` prefix:

- `resource.registered` — AI-PM → Runner/SEM relay: announces the exact logical resource tuple and provisioning intent. **Disclosure (V0.2): this name is new; V1.3.1 defines no registration-announcement message. It is introduced by this candidate to close R-6 and requires explicit Owner confirmation (§11).**
- `resource.provisioning_attested` — Runner → AI-PM (normally via SEM): reports the exact local materialization attestation. **Approved V1.3.1 §V name; V0.1's `cleanup.provisioning_attested` is corrected.**
- `resource.generation_advanced` — AI-PM → Runner/SEM relay: announces a newly accepted generation and its prior-generation/provenance relation. **Approved V1.3.1 §V name; V0.1's `cleanup.resource_generation_registered` is corrected.**

These messages establish identity provenance; they do not authorize cleanup. SEM relays the opaque payload and cannot allocate or advance the resource tuple.

After Owner confirmation of this candidate, V1.3.1 receives a bounded name-alignment note so that the approved text and the confirmed candidate reference one name set; until then the V1.3.1 §V names above govern.

## 4. Epochs, reservations, claims and attempts — OR-02 / OR-06

### 4.1 Typed epoch rules

| Field | Issuer | Monotonic scope | Increment / change rule | Checked by |
|---|---|---|---|---|
| `owner_generation` | AI-PM | One resource_id ownership history | Increment on authoritative Runner/Computer ownership reassignment | AI-PM on every report/command; Runner validates its assigned value |
| `cleanup_fencing_token` | AI-PM | One resource_id + resource_generation | Advance for each newly granted cleanup claim/reservation epoch; never reuse or decrement | AI-PM atomically at consume; Runner at claim/prepare/consume receipt |
| `binding_epoch` | SEM | One execution_id binding history | Advance on each new Runner binding | SEM release sequencer and AI-PM OR-03 evidence validator |
| `journal_sequence` | Runner | One journal_id | Advance for each durable journal record | Runner recovery and receipt validator only |

No comparison is valid across different issuers or scopes. Lease expiration, wall-clock timestamps, process IDs and transport sequence numbers are not substitutes for `cleanup_fencing_token`.

### 4.2 Reservation and claim

- AI-PM maintains reservation serialization for each exact resource tuple. **At most one non-terminal cleanup reservation may exist for that tuple/generation. A terminal reservation is never reopened; a replacement reservation is a new immutable reservation record with a new `reservation_id` (V1.3.1 §O.2). This supersedes the OR-06 source-row shorthand "one reservation per resource_id + resource_generation", which is hereby clarified to mean exactly this non-terminal-uniqueness invariant over immutable per-reservation records — not a single reusable row (V0.2, UC-3；本段同时是 [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §6（2026-12-13）对 OR-06 预留行的文字澄清——按 V1.3.1 §O.2 读，V0.3 将该确认澄清显式落字于此).**
- **Reservation creation and authorization issuance execute inside one authoritative AI-PM transaction (V1.3.1 §L.1). A check-then-insert sequence without that transactional atomicity is non-conforming, because two concurrent requests could both pass an existence check and issue two authorizations for one generation (V0.2, UC-3).**
- The reservation binds `reservation_id`, resource tuple, current owner_generation, current cleanup_fencing_token, target Runner/Computer and lifecycle state.
- Runner creates one `cleanup_claim_id` for its local exclusive claim. The claim binds the same tuple, owner_generation, fencing token, Runner/Computer, journal_id and host-local materialization identity.
- A local claim is necessary but not sufficient. It does not replace the AI-PM reservation or atomic consume.
- A second claimant with a stale or different fencing token MUST refuse. A token is current only if it exactly equals AI-PM's currently recorded value for the exact resource generation and active reservation at consume time.

### 4.3 Overlapping physical scopes — R-3 / R-4

Provisioning attestation records physical ancestor/descendant containment among registered resources. AI-PM must enforce mutual exclusion for overlapping physical scopes: two resources whose deletion boundaries overlap MUST NOT simultaneously hold non-terminal reservations or live claims, even if their resource_id values differ.

- If overlap cannot be disproven, treat the scopes as overlapping and refuse concurrent reservations.
- A parent/aggregate execution directory is not a substitute for child Worktree identities.
- A parent/container cleanup requires every nested Worktree to pass its own full eligibility and exact cleanup-authorization/claim/receipt path. The parent manifest must also prove no unclassified content remains.
- A dirty, held, unknown or otherwise ineligible child blocks deletion of the containing parent. A parent-level manifest classification cannot waive child qualification.
- **The same overlap relation feeds the §3.2 provisioning-supply interlock: overlapping-scope provisioning, re-materialization and sub-resource creation are refused while a reservation/declaration is non-terminal or a freeze window is active (V1.3.1 §Y.9, scenario 63; V0.2, UC-2).**
- Read-only reconciliation may discover or update the overlap relation; it must not perform deletion.

### 4.4 Identifier issuer and uniqueness rules

| Identifier | Issuer | Uniqueness / stability scope | Retry rule |
|---|---|---|---|
| `resource_id` | AI-PM | Opaque unique identity in the AI-PM authority namespace; immutable | Never reused for another logical resource |
| `resource_generation` | AI-PM | Strictly increasing within resource_id | Never reused; stale generations remain addressable |
| `owner_generation` | AI-PM | Strictly increasing within resource_id ownership history | Never rolled back or reused |
| `reservation_id` | AI-PM | One immutable reservation record; at most one **non-terminal** reservation per resource tuple/generation; terminal reservations are never reopened (§O.2) | Stable across delivery/replay of that reservation; replacements are new records with new `reservation_id`s |
| `authorization_id` | AI-PM | One exact authorization record | One-time; never reused for a later authorization |
| `cleanup_attempt_id` | AI-PM | One attempt to prepare/consume/execute under a reservation | Same attempt replay reuses ID/body; new attempt only after prior attempt is terminalized under reconciliation rules |
| `cleanup_fencing_token` | AI-PM | Monotonic per resource tuple | New claim epoch advances it; never reused |
| `cleanup_claim_id` | Runner | Globally unique opaque local claim identity | Same local claim replay reuses ID; a new claimant gets a new ID and current fence |
| `journal_id` | Runner | One durable journal for one cleanup attempt | Stable across restart/recovery |
| `journal_sequence` | Runner | Strictly increasing within journal_id | Never reset on restart; timestamps do not order records |
| `receipt_id` | Runner | One immutable receipt/reconciliation result | Replays return the same receipt; corrections are new linked records |
| `message_id` / `event_id` | Command/event producer | Unique within the producer's durable identity namespace; receiver also stores producer identity | Same ID/same digest is idempotent; same ID/different digest is conflict |
| `producer_stream_id` | Event producer | One monotonic event stream incarnation, **scoped per (authenticated producer, cleanup attempt/journal) for transition-relevant events**, and per (authenticated producer, exact resource tuple) for transition-relevant events outside any cleanup attempt/journal (§6.1, V0.3 FU-5) | New Runner boot/Supervisor stream gets a new stream ID; old streams are sealed, never reset; replay preserves original stream ID and sequence (§6.3) |

### 4.5 Attempt and recovery rule

A transport retry is not a new cleanup attempt. It reuses the same message/event ID and canonical body. A process restart resumes the same journal and attempt. A new `cleanup_attempt_id` is permitted only after the previous attempt is durably terminalized and reconciliation has established that a fresh eligibility evaluation is safe.

A partial deletion, uncertain journal, missing receipt or unresolved filesystem identity remains NeedsReconciliation/NeedsHuman and cannot be made retryable by lease expiry, a new message ID or a new authorization alone.

## 5. Logical message family and envelope — OR-05 / R-6

### 5.1 Required logical message family

**Textual clarification of OR-05 (recorded in V0.3 per [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §6, 2026-12-13):** the confirmed OR-05 cleanup message family comprises the names in this table and §3.4, **including `cleanup.hold_or_revoke`**. The V1.3.1 §V cleanup list omits that name; its source is the V1.3.1 base §5.5 `CleanupHoldOrRevoke` together with the F-6 transition rules 1–2. This clarification lands the decision-package wording in text; OR-05 semantics are unchanged.

| Message/event | Direction | Authority / semantics |
|---|---|---|
| `resource.registered` | AI-PM → Runner (normally via SEM) | Logical resource identity and provisioning intent (new name, disclosed §3.4) |
| `resource.provisioning_attested` | Runner → AI-PM (normally via SEM) | Local materialization proof |
| `resource.generation_advanced` | AI-PM → Runner (normally via SEM) | Accepted new generation/provenance |
| `cleanup.candidate_reported` | Runner → AI-PM | Advisory inventory only; no authority; never a blocking-gap event (§6.3) |
| `cleanup.authorization_issued` | AI-PM → Runner | Opaque online handle bound to exact resource tuple and operation |
| `cleanup.claim_acquired` | Runner → AI-PM | Local exclusive claim and current fence |
| `cleanup.prepared` | Runner → AI-PM | Durable Prepared journal reference and complete manifest digest |
| `cleanup.authorization_consumed` | AI-PM → Runner | Atomic online consume receipt for exact Prepared digest/claim |
| `cleanup.hold_or_revoke` | AI-PM → Runner | Hold/revoke control before consume; cannot reverse an already committed consume. **Disclosure (V0.3, FU-2/C-2): not in the V1.3.1 §V list; carried over from the V1.3.1 base §5.5 `CleanupHoldOrRevoke` (with F-6 rules 1–2) and part of the confirmed OR-05 family (DEV-DECISION-PACKAGE-007 §6)** |
| `cleanup.refused` | Runner → AI-PM | Fail-closed refusal with stable reason and evidence |
| `cleanup.progress` | Runner → AI-PM | Advisory journal progress; never grants authority to continue; never a blocking-gap event (§6.3) |
| `cleanup.receipt` | Runner → AI-PM | Immutable exact local outcome receipt |
| `cleanup.reconciliation_requested` | Runner/AI-PM → counterpart | Request read-only state reconciliation |
| `cleanup.reconciliation_resolved` | AI-PM (as reconciliation coordinator) → counterpart | Records the read-only outcome (incl. `CleanedProofEstablished`) and linked evidence; no destructive action |

SEM is the normal opaque relay for these messages. It may authenticate the transport peer, validate the outer routing envelope, enforce delivery/replay mechanics and relay the unchanged logical payload. It MUST NOT allocate resource identities, decide eligibility, select resources, interpret business authorization, alter operations, issue or consume authorization, or infer local filesystem/process facts.

A direct AI-PM↔Runner fallback is permitted only if it preserves the same AI-PM issuer, online lookup/consume, identity, sequence, digest, audit, replay and receipt semantics. It is not a second protocol.

**Reconciliation coordinator roles (V0.2, UC-5):** the *authoritative reconciliation coordinator* is AI-PM — it coordinates the procedure, decides the outcome per §8 and durably persists the result. The Runner executes the local read-only re-scan within the attested materialization boundary and supplies the current-evidence record. No reconciliation role (including the coordinator) may mutate the resource.

### 5.2 Common logical envelope

Every command/event carries the applicable subset of:
- schema_version;
- message_id (commands) or event_id (events);
- authenticated producer identity and key version;
- producer_stream_id and producer_sequence (events);
- event_type / command_type;
- exact resource tuple and owner_generation when resource-scoped;
- correlation_id;
- created_at / observed_at for diagnostics only;
- canonical payload digest;
- typed payload.

The transport authentication mechanism proves the producer identity; a caller-supplied producer_id field alone is not authentication. Authorization handles and secrets MUST be excluded from logs and diagnostic payloads.

**Producer identity across the SEM relay (V0.2, UC-7 — logical trust rule, no algorithm selected):** when a Runner-originated event/command is relayed by SEM, the transport peer of AI-PM is SEM. AI-PM accepts the original producer identity as authenticated **only if** the relayed envelope carries a SEM-originated relay attestation that (a) is bound to SEM's own authenticated transport peer (the originating Runner), and (b) preserves the original producer identity and key version verbatim together with the unchanged payload digest. Without such an attestation, AI-PM treats the producer as unauthenticated and fails closed (Inbox insertion refused; no business projection). Direct AI-PM↔Runner delivery authenticates the Runner transport peer directly. The concrete attestation mechanism (signature, mTLS binding or equivalent) is a protocol-freeze decision and is **not** selected here; its end-to-end runtime realization is not implemented in current inspected source and remains a WS-2-evidenced gate (§10).

The canonical payload digest is required for duplicate/conflict semantics. The exact canonical byte serialization and digest algorithm remain an explicit protocol-freeze gate under DEV-REVIEW-023 R-9; this candidate does not choose them.

### 5.3 Idempotency and conflict

- Same event_id + same authenticated producer + same canonical payload digest: idempotent replay; return the prior durable application ACK/result.
- Same event_id with a different digest or producer identity: conflict; reject, preserve evidence and emit a security/audit record.
- Same producer_stream_id + producer_sequence with a different event identity/digest: conflict; never overwrite.
- Duplicate command message_id with same canonical body: return prior command disposition; changed body under the same ID is conflict.
- A message_id/event_id is never authorization. A correlation_id is never a deduplication or ordering key.

## 6. Event ordering, durable Inbox and replay — OR-07

### 6.1 Sequence scopes

- SEM `execution_event_sequence` remains scoped to one `execution_id` and orders SEM execution lifecycle events only.
- Runner `journal_sequence` remains scoped to one `journal_id` and orders local durable cleanup journal records only.
- Each event producer emits `producer_sequence` monotonically within one `producer_stream_id`. The stream identity is bound to the authenticated producer and its incarnation. Runner reboot/Supervisor restart creates a new stream ID and **seals** the prior incarnation; it does not reset an existing journal sequence.
- **Transition-relevant event streams are scoped per (producer, cleanup attempt/journal)** so that a sequence gap can block at most the state transitions of that one attempt/journal and never blocks unrelated resources (V0.2, UC-8). Advisory events (`cleanup.candidate_reported`, `cleanup.progress`) are explicitly non-blocking (§6.3). **Decidable unknown-gap rule (V0.3, FU-5):** a gap's content is unknown until replay resolves it; an unknown-type gap is treated as transition-relevant and blocks only the dependent state transitions of the gapped stream's own scope (attempt/journal, or resource tuple for non-attempt streams), and once replay identifies the gapped events as advisory, that block is lifted. This stream-partition refinement is subject to Owner confirmation (§11).
- **Transition-relevant streams outside any cleanup attempt/journal (V0.3, FU-5):** the identity/provisioning/generation events of §3.4/§5.1 (`resource.registered`, `resource.provisioning_attested`, `resource.generation_advanced`) — and any other transition-relevant event that does not belong to a cleanup attempt/journal — are scoped per **(authenticated producer, exact resource tuple)**. Their `producer_stream_id` binds to the `resource_id`/`resource_generation` the event attests or announces; provisioning attestation precedes any cleanup attempt, so attempt/journal partitioning cannot own these events. A sequence gap in such a stream blocks only the state transitions dependent on that resource's own registration/provisioning flow (for example, accepting an attestation as the initial materialization-evidence snapshot), never unrelated resources.
- **`journal_sequence` vs `producer_sequence` within one attempt (V0.3, FU-5):** they are distinct, non-correlated ordered namespaces. `journal_sequence` orders the Runner's durable journal records within one `journal_id` (recovery/receipt-validation scope, §4.1); `producer_sequence` orders event emission within one `producer_stream_id` (Inbox admission/dedup scope; V1.3.1 §V likewise keeps the Runner journal sequence distinct from SEM's execution event sequence and AI-PM's producer/inbox sequence). A journal record emitted as an event carries its `journal_sequence` in the typed payload; the envelope's `producer_sequence` is independent. Neither is derived from, compared with, or substituted for the other; replay preserves both original values.
- **AI-PM's own producer/inbox sequences (V0.2, UC-12):** AI-PM, acting as an event producer (outbox), assigns `producer_sequence` per AI-PM producer stream under the same rules; its durable Inbox records `(producer identity, producer_stream_id, producer_sequence)` for every accepted event with unique constraints on that triple and on event identity. These sequences order AI-PM's own event production and Inbox admission; they are not a global order and are never compared across producers/streams.
- Sequences from different producers/streams are not compared globally. Timestamps are not an ordering authority.

### 6.2 AI-PM durable Inbox contract

For every inbound cleanup event (and any release event used by the cleanup eligibility gate), AI-PM must:
1. Authenticate the producer and validate the producer key/version and message scope — applying the §5.2 SEM-relay trust rule when the transport peer is SEM.
2. Validate event ID, producer stream, sequence, resource/attempt correlation and payload digest.
3. Insert the immutable event envelope into a durable Inbox with unique constraints for event identity and producer-stream sequence.
4. Commit the Inbox transaction before sending an application-level ACK.
5. Apply the business projection idempotently from the durable Inbox record; projection retries must not duplicate side effects.
6. Preserve conflicts, sequence gaps and reconciliation outcomes as durable audit facts.

Transport ACK before durable Inbox commit is forbidden. The event producer retains/retries until application ACK or explicit terminal rejection.

### 6.3 Gap and replay behavior

- A sequence gap is buffered; later events may be durably received but cannot advance a dependent state transition across the gap. **Blocking scope is bounded by stream partitioning (§6.1): a gap blocks only transitions of the gapped attempt/journal stream, and only for transition-relevant events; for an unknown-type gap the §6.1 decidable rule applies — the gap is treated as transition-relevant, blocks only its own stream's scope, and any block is lifted once replay identifies the gapped events as advisory (V0.2, UC-8; V0.3, FU-5). Advisory events never create a blocking gap: their absence is recorded as an audit fact and must not stall any other resource's state advancement (V0.2, UC-8).**
- **Replay source and identity (V0.2, UC-8):** replay is requested from and served by the authoritative producer of the gapped stream — for a Runner stream, the Runner itself (or, while that Runner incarnation is unreachable, its durable successor under the same authenticated producer identity after failover). Replayed events keep the **original `producer_stream_id` and original `producer_sequence`** so the Inbox constraint triple stays stable; a replayed event is admitted under the same idempotency rules (same identity+digest ⇒ prior ACK). The replier is identified by the authenticated producer identity bound to that stream — AI-PM never accepts replay of stream S from a producer identity not bound to S.
- **Sealed streams (V0.2, UC-8):** a stream incarnation is sealed when its producing incarnation terminates (declared by the producer's successor boot record or by producer failover bookkeeping). Sealed streams are never reset, never extended, and never reopened; AI-PM retains each sealed stream's final contiguous high-water mark. Gaps in a sealed stream that remain after replay attempts are escalated to read-only reconciliation (§8) — never synthesized over.
- AI-PM requests replay from the last contiguous sequence or performs an authenticated read-only reconciliation against the authoritative producer state.
- Missing authorization, consume, refusal or receipt events are never synthesized from timeout, status polling or timestamps.
- Same event ID/same digest replay returns the original ACK; conflicting duplicates are rejected.
- A new stream after reboot is distinct; open attempts/journals from an earlier stream are reconciled by journal identity and authoritative reservation state, not by assuming sequence continuity.

## 7. Atomic prepare/consume contract — OR-02 / OR-06 / OR-07 / R-7

1. AI-PM evaluates business eligibility and — in the **same authoritative transaction** — creates the reservation record and issues one opaque online authorization bound to the exact resource tuple, owner_generation, current cleanup_fencing_token, operation, Runner/Computer, reservation_id and cleanup_attempt_id (V1.3.1 §L.1; V0.2, UC-3). The eligibility evaluation is a **snapshot at issuance time**: it is not a guarantee of continued eligibility, and its limits must remain visible in audit/operations records (V1.3.1 §Y.7, scenario 67; V0.2, UC-9).
2. Runner validates local resource identity, process/release prerequisite, Git/content preservation, mutation exclusion, filesystem inventory, overlap constraints and holds. It acquires a local cleanup_claim_id and durably writes Prepared to its journal.
3. Runner sends `cleanup.prepared` with reservation_id, authorization_id, cleanup_attempt_id, cleanup_claim_id, journal_id, journal_sequence, exact resource tuple, owner_generation, cleanup_fencing_token, Runner/Computer, manifest digest and local proof references.
4. AI-PM performs one atomic transaction that verifies **each of the following; the list is a superset restatement of V1.3.1 §A.1 and is governed by §1.2 — V1.3.1's own checks apply even where not restated (V0.2, UC-1)**:
   - authorization is online, current, unexpired, unrevoked and not already consumed;
   - **同资源代际没有其他有效的、或已消费但未持久终结的清理授权；已按 V1.3.1 §O.2 终结为 `ConsumedAbortedNoMutation` 的先前授权不阻止替换授权**（Owner 确认的 C-1 读法原文，DEV-REVIEW-025 §6 C-1；英文对应表述：*no other cleanup authorization for the same resource generation is valid, or has been consumed without durable finalization; a prior authorization finalized as `ConsumedAbortedNoMutation` under V1.3.1 §O.2 does not block a replacement authorization*。V0.2 本项原有的括注 "one authorization consumed per resource generation; V1.3.1 §A.1, §F-6 rule 3" 与 §O.2 的同代际替换规则相抵（FU-1），已删去并由本读法取代）；
   - **the policy version and required business approvals under which the authorization was issued remain valid at consume time** (V1.3.1 §A.1);
   - eligibility inputs remain within their demonstrated freshness: where the freshness required by V1.3.1 §Y.7 cannot be established at consume time, the consume is refused (V0.2, UC-9);
   - exact resource_id/resource_generation/resource_kind and owner_generation match;
   - Runner/Computer and permitted operation match;
   - reservation_id and cleanup_attempt_id are the current active records;
   - cleanup_claim_id is the designated active claimant;
   - the supplied cleanup_fencing_token equals AI-PM's **currently recorded fencing value for this exact resource generation and active claim**;
   - Prepared digest and manifest/evidence references match the issued authorization snapshot;
   - no hold, revocation, competing claim or overlapping-scope reservation invalidates the operation.
5. In the same transaction, AI-PM marks the authorization consumed, records the exact Prepared digest/claim/journal tuple, persists the consume receipt and any outbox event. This transaction is the global linearization point.
6. AI-PM returns `cleanup.authorization_consumed` only after the transaction commits. Runner durably persists that exact consume receipt and CleaningIntent before any destructive filesystem operation.
7. **Immediately before the first destructive operation — and in every case after Prepared and after persisting the consume receipt — the Runner re-executes one local re-check using handle/descriptor-relative operations against the attested local materialization identity: it re-verifies local identity (root/parent/object), the process/release prerequisite, and content identity (V1.3.1 §A.2.6, base §6 steps 12–14). This re-check is the race-defense between Prepared and the first unlink; it MUST use relative/descriptor-based operations, never re-resolved path strings (V0.2, UC-6).**
8. Runner performs only the exact authorized operation within the attested local materialization boundary and writes durable per-entry journal records and a terminal receipt.
9. AI-PM consumes the receipt through the durable Inbox and terminalizes the reservation idempotently. It does not infer cleanup success from Runner process exit, SEM release, missing path or timeout.

If the AI-PM online authority is unavailable, a new destructive operation cannot start. SEM cannot consume on AI-PM's behalf. A consumed attempt can only be recovered through the exact durable Prepared record, original AI-PM consume receipt and Runner journal.

## 8. Read-only reconciliation and terminalization — R-5

Reconciliation is a read-only evidence operation. It MUST NOT unlink, rename, repair, quarantine by moving files, retry deletion, or otherwise mutate the resource.

**Procedure (V0.2, UC-5):** reconciliation follows the V1.3.1 §U six-step procedure and its escalation rules; that procedure governs. AI-PM is the authoritative reconciliation coordinator (decides and durably persists the outcome); the Runner performs the local read-only re-scan and supplies the current-evidence record (§5.1).

It inspects:
- AI-PM reservation/authorization/consume state;
- SEM execution/release state where relevant;
- Runner journal and durable receipt/tombstone;
- current resource tuple/generation/owner/fencing values;
- local materialization identity and target/parent identities;
- Git/Worktree preservation evidence and parent/child overlap state.

Permitted reconciliation outcomes:

- **CleanedProofEstablished** (approved V1.3.1 §U.4 name; V0.2, UC-4/UC-5): established **only** when the existing durable journal/receipt **and a current read-only re-scan of live evidence** **jointly** prove that the same authorization/resource generation was completed — the re-scan must include positive target-absence evidence for the exact attested boundary and the parent-identity check. A durable receipt alone, a missing path, a timeout or any single evidence class is never sufficient. The outcome replays the receipt and closes the same reservation.
- **NeedsHuman:** evidence is missing, contradictory, incomplete or cannot establish safe identity/state; retain the resource and require audited human disposition.
- **FreshEligibilityRequired:** the prior attempt is conclusively terminalized without destructive ambiguity and a new materialization/generation or fresh authorization may be evaluated. This outcome itself grants no authorization.

A reconciliation result never authorizes a destructive action. No timeout, absent callback, expired lease or missing path is a substitute for evidence.

## 9. OR-03 / OR-04 / OR-08 / OR-09 cross-references

- **OR-03:** legacy `sem_released_at` is request disposition only. Bound cleanup eligibility requires the exact authenticated SEM terminal release event for release_id + binding_epoch plus Runner positive process/containment-empty proof. Unbound cleanup eligibility requires the exact `unbound_release_applied` event for release_id + dispatch_fence_id. Current runtime implementation does not yet provide this projection; see WS-2.
- **OR-04:** Runner produces positive OS-specific process/containment-empty evidence; SEM relays it without changing its meaning. This is not mutation-exclusion or handle/descriptor non-escape proof.
- **OR-08:** V1 candidate selectors, AI-PM authorization and Runner validation use a closed allowlist containing only `run_worktree` and `runner_execution_directory`. `repository_mirror`, caches and mirrors are excluded at every destructive layer.
- **OR-09:** legacy `workspace_reclamation` remains metadata-only. Its row IDs, relative paths, claim fields (incl. `claim_token`) and retention fields are not canonical resource identity, generation, reservation, authorization or cleanup fencing.

## 10. Exact unresolved gates (not silently resolved by this candidate)

| Gate | Current disposition | Consequence |
|---|---|---|
| OR-03 release-completion runtime projection | Not implemented in inspected AI-PM/SEM source | No cleanup eligibility may rely on `sem_released_at` or draft event schema |
| R-1 Git preservation capability | Not demonstrated by current AI-PM Runner Git adapter | Worktree cleanup remains refused/retained where any required state is unknown |
| R-2 Windows/Linux mutation exclusion and handle/descriptor non-escape | Not demonstrated | WS-3/WS-4 destructive enforcement remains blocked |
| R-9 canonical manifest serialization/digest | Not specified | Digest is semantic requirement only; no wire/schema freeze |
| R-13 backup/restore monotonicity | Not demonstrated | Recovery cannot restore an earlier authorization/consume state as current |
| R-14 eligibility-snapshot freshness evidence | Snapshot semantics adopted in §7 (V0.2, UC-9); runtime freshness proof not implemented | Consume refuses where required freshness cannot be proven; audit records must expose snapshot limits |
| SEM-relay producer authentication mechanism (UC-7 logical rule) | Logical trust rule adopted in §5.2; relay-attestation runtime mechanism not implemented in inspected source | No Inbox admission of relayed events without the §5.2 attestation; mechanism selection remains a protocol-freeze decision, WS-2 evidence |
| R-16 platform path/filesystem constraints | Evidence plan prepared; platform proof not run | Unsupported/unknown filesystems fail closed |
| Independent security review | Not completed | No security acceptance or protocol freeze |
| Protocol serialization, schema versioning and endpoint details | Not selected | No wire/API contract freeze |

## 11. Owner confirmation requested

The Owner has already confirmed the exact V0.2 blob `b355709406893c0fbb660725bf14de9729b74c3f` (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`) as the unified WS-0 logical contract baseline, with conditions C-1…C-5 (DEV-REVIEW-025 §6; DEV-DECISION-PACKAGE-007 §6). This V0.3 revision implements the textual corrections those conditions place on the next bounded revision (C-4/C-5); it changes no semantics and touches no gate. The Owner is asked to review this exact V0.3 revision and record one disposition on it:

- **ACCEPT** — accept the V0.2→V0.3 bounded textual revision (§15) so that the recorded conditions C-1…C-5 are discharged in text, preserving the previously approved OR-01…OR-09 meanings. The confirmed logical baseline then reads as V0.2-with-conditions-as-implemented-by-V0.3.
- **ACCEPT WITH CHANGES** — identify exact section/paragraph changes; do not implement until incorporated and re-reviewed.
- **REJECT** — identify the conflicting authority or invariant.

Specific confirmation points:
1. Accept the registration/provisioning/generation message family in §3.4 / §5.1 as the R-6 completion — including the V1.3.1-approved names (`resource.provisioning_attested`, `resource.generation_advanced`), the reconciliation result name `CleanedProofEstablished`, and the disclosed names not present in the §V list: `resource.registered` (new) and `cleanup.hold_or_revoke` (from base §5.5; §V list omits it — C-2).
2. Accept the exact uniqueness scopes and increment rules for owner_generation, cleanup_fencing_token and OR-06 IDs in §4 — including the §O.2-conformant reservation rules (one non-terminal reservation per generation; terminal never reopened; replacement = new immutable record + new reservation_id) and the §L.1 same-transaction issuance requirement (UC-3, incl. the recorded clarification of the OR-06 source-row wording).
3. Accept mutual exclusion for overlapping parent/child physical scopes, independent child Worktree qualification, **and the §3.2/§4.3 provisioning-supply interlock** (UC-2).
4. Accept the common logical envelope, producer_stream_id sequence scope (per-attempt/journal partition for transition-relevant events; per-resource-tuple scope for transition-relevant events outside any attempt/journal, V0.3 FU-5; sealed-stream and replay-identity rules; decidable unknown-gap rule; advisory events non-blocking), durable Inbox and replay rules in §§5–6 (UC-8, UC-12, FU-5).
5. Accept the atomic consume checklist in §7 as a **superset of V1.3.1 §A.1** (including the restored same-generation and policy/approval-validity checks per the C-1 reading and the R-14 freshness refusal) and the exact current-fencing-token check (UC-1, UC-9).
6. Accept the pre-destruction handle/descriptor-relative local re-check as a mandatory step between consume receipt and the first destructive operation (UC-6).
7. Accept the SEM-relay producer-authentication logical trust rule in §5.2, with its runtime mechanism remaining an explicit §10 gate (UC-7).
8. Accept the read-only reconciliation outcomes (`CleanedProofEstablished` per §U.4 joint-evidence criteria), the §U six-step procedure reference, and the AI-PM-coordinator/Runner-scanner role split in §8 (UC-5).
9. Accept the V0.2-only refinements: new-resource vs new-generation discrimination criterion (§3.3, UC-10 — confirmed per OR-01, C-3, 2026-12-13), never-registered resource disposition (§3.2, UC-11), R-14 snapshot-freshness refusal (§7/§10, UC-9), and the §2 identity-table additions (`dispatch_fence_id`, `claim_token`, AI-PM producer/inbox sequence) (UC-12).
10. Confirm that unresolved OR-03, R-1, R-2, R-9, R-13, R-14, R-16, the SEM-relay authentication mechanism, and independent-review gates remain explicit blockers and are not waived.

This confirmation is a design/contract decision only. It does not freeze the wire protocol or authorize implementation, migrations, tests, host operations, destructive cleanup, merge, release or deployment.

## 12. Source revisions and evidence consulted

### Governance / cognition

- `Idevance/dev-ai-om main@0de9cee02b08ae713cc7b15ae66ac68af0640f1b`（V0.3 修订工作所依据的主线基线；开工时 `git pull --ff-only` 核验无前移，与派发基线一致）
- **更正（FU-6，V0.3）：** V0.2 §12 记录的工作基线 `main@7c152b543a96e75aca1d58c085cf4e9673632cf8` 实为 DEV-REVIEW-024 的审查基线；V0.2 撰写的派发基线为 `ee32613…`，两者之差仅为审查记录与任务日志两个提交，不影响内容（DEV-REVIEW-025 §4 FU-6）。V0.2 文件不改，本条为事实更正记录。
- `DEV-REVIEW-025` blob `c89a6c831f8c86f41c5638ffd910cc34bc7d372e`（V0.3 的直接输入：FU-1…FU-6、条件 C-1…C-5）
- `DEV-REVIEW-024` blob `42bd0356927a02289b2ad8a17cc1298d1ad4bea7`（V0.2 的直接输入，未改动）
- `WS-0 unified contract candidate V0.2` blob `b355709406893c0fbb660725bf14de9729b74c3f`（内容提交 `98b048ed3e8aae65519f4a7b5e0375c2340dceef`；Owner 确认的基线，保持不动）；`V0.1` blob `abb8e00d81f37f1bb9d2e69efb447532514f082e`（保持不动）
- `DEV-TASK-014 V1.3.1`：Owner 批准精确 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`；当前文件 blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`。**证据边界（V0.3）：** 本撰写会话在修订期间**直接全文读取**了 V1.3.1 当前文件 blob `f96b8b4f…`，本轮直接核对的段落包括基础 §5.5/§6/§9、§A.1/§A.2.6、F 段 Transition rules（F-6 规则 1–4）、§J.1–§J.4、§L.1–§L.5、§O.1–§O.5、§U、§V、§W、§Y.7/§Y.9、§Z 场景 62/63/67、§AA；并以 blob 间 `git diff` 复核了 `f9b794ee…`（批准文本）与 `f96b8b4f…`（当前文件）的一致性——差异仅为状态行、"End of" 措辞与文末 Owner disposition 记录（与 DEV-REVIEW-024 的独立核对结论一致）。上一轮（V0.2）未重读全文的披露由本条取代。
- `DEV-DECISION-PACKAGE-006` blob `438c6f0a5753054a3fe97d01255a298225003c4b`（Owner-approved lifecycle decisions，未改动）
- `DEV-DECISION-PACKAGE-007` blob `b85bb0a8982e952ee653c22bee8da98ba27639a2`（含 2026-12-13 §6 统一确认记录与两条 OR-05/OR-06 澄清；V0.2 §12 所记 `f4e428aa…` 为其确认前版本，其后演进为状态行、§5 第 6 项指针与新增 §6，已由本会话以 `git diff` 直接核对）
- Governance/cognition entry points (`AGENTS.md`, `docs/cognition/README.md`, `docs/cognition/loading-policy.md`) consulted at their main `0de9cee0` versions.

### Current implementation repositories

Unchanged from V0.1 §12 — the same inspected-source evidence table applies (ai-pm `master@515e2d1c…`, sem `main@73e64369…`, window-runner `main@1203a074…`, linux-runner `main@59380b34…` with their exact file blobs). No implementation repository was re-inspected for V0.2 or V0.3; V0.3 is a textual revision and changes no implementation-evidence disposition.

### Evidence limits

- This is targeted source inspection lineage from V0.1 plus review-report input for V0.2/V0.3; it is not an exhaustive audit of every module in each repository.
- No code was built or executed. No tests, CI reruns, host probes, destructive tests, filesystem mutations or physical cleanup were performed.
- A design contract, source structure, test source and real platform capability proof are distinct evidence classes.
- Any uninspected path or unproven capability remains UNKNOWN and fails closed.

## 13. Change history

- V0.1 — 2026-12-13: First consolidated logical contract candidate prepared from Owner-approved OR decisions, V1.3.1 and DEV-REVIEW-023. No wire format or implementation was frozen.
- V0.2 — 2026-12-13: Bounded revision per [DEV-REVIEW-024](../reviews/DEV-REVIEW-024-ws0-unified-contract-v0-1-independent-review.md) CHANGES_REQUIRED and Owner disposition ACCEPT WITH CHANGES on exact V0.1 blob `abb8e00d…`. All twelve findings (UC-1…UC-12) incorporated; none rejected. Added the §1.2 normative priority and superset clause; restored the two missing §A.1 consume checks; adopted §O.2/§L.1 reservation/issuance semantics; renamed the identity message family to approved §V/§U.4 names with one disclosed new name; aligned reconciliation criteria/procedure/names with §U; restored the pre-destruction local re-check; defined SEM-relay producer trust, stream partition/seal/replay rules and the AI-PM producer/inbox sequence; added R-14 freshness refusal, the new-resource/new-generation criterion and the unregistered-resource rule; extended the identity table. No authority split, V1-scope or §10-gate weakening; gates expanded (R-14, relay authentication) rather than merged. Owner disposition on exact V0.2 blob: **ACCEPT with conditions C-1…C-5**（DEV-REVIEW-025 §6）.
- V0.3 — 2026-12-13: Bounded **textual** revision implementing the Owner conditions C-4/C-5 attached to the V0.2 confirmation (DEV-REVIEW-025 §6; DEV-DECISION-PACKAGE-007 §6): §7 step 4 item 2 replaced by the C-1 reading (FU-1); honest disclosure of `cleanup.hold_or_revoke` in §1.1/§1.2(3)/§5.1/§11 (FU-2/C-2); §3.2 gains the §Y.9 recovery condition and Runner-local write-admission enforcement attribution (FU-3); §2 identity-table precision fixes for `dispatch_fence_id` and `claim_token` (FU-4); §6 defines stream attribution outside attempts/journals, the journal/producer sequence relation and the decidable unknown-gap rule (FU-5); §12/§14 provenance corrections (FU-6); §3.3 discrimination criterion annotated as confirmed per OR-01 (C-3); the two DEV-DECISION-PACKAGE-007 §6 clarifications (OR-05/OR-06) landed in §4.2/§5.1. Purely textual: no semantic change, no new capability claim, no §10-gate change, no §1.2 priority/superset change (§1.2(3) corrected per C-2 only). Item-by-item mapping: §15.

## 14. V0.1 → V0.2 revision notes — finding → section mapping

Owner disposition ACCEPT WITH CHANGES required a bounded revision. All findings are adopted; **no finding is rejected**, so no Owner arbitration of rejected items is requested (DEV-REVIEW-024 §5.5).

| Finding | Severity | V0.2 resolution |
|---|---|---|
| UC-1 — §7 consume checklist not a superset of V1.3.1 §A.1 | P1 | §1.2 priority/superset clause (checklists are supersets; silence never relaxes); §7 step 4 restores "no other cleanup authorization consumed or active for the same resource generation" and "policy version and required business approvals remain valid"; §11 point 5 restated |
| UC-2 — R-15 provisioning-supply interlock missing | P2 | §3.2 interlock paragraph (registration/provisioning/re-materialization/sub-resource refusal under non-terminal reservation or freeze window, fail-closed); §4.3 cross-reference; §10 unchanged; §11 point 3 |
| UC-3 — reservation uniqueness vs §O.2; §L.1 atomicity lost | P2 | §4.2 rewritten to §O.2 semantics (one non-terminal reservation per tuple/generation; terminal never reopened; replacement = new record + new reservation_id) + §L.1 same-transaction issuance in §4.2/§7 step 1; OR-06 source-row clarification recorded here and in §11 point 2 |
| UC-4 — message/result names deviated from approved text without disclosure | P2 | §3.4/§5.1 renamed to approved `resource.provisioning_attested` / `resource.generation_advanced` / `CleanedProofEstablished`; new name `resource.registered` explicitly disclosed; `cleanup.` prefix retained only for cleanup-operation messages; name-priority rule in §1.2(3); §11 point 1 |
| UC-5 — reconciliation criteria looser than §U; undefined coordinator; six-step procedure not referenced | P2 | §8 result renamed `CleanedProofEstablished` with §U.4 joint-evidence criteria (journal + current read-only re-scan, target absence, parent identity); §U six-step procedure declared governing; coordinator roles defined (AI-PM coordinates/persists, Runner re-scans read-only) in §5.1/§8 |
| UC-6 — pre-destruction local re-check lost | P2 | §7 step 7 restores the handle/descriptor-relative re-check of identity/process/content immediately before the first destructive operation (V1.3.1 §A.2.6, base §6 steps 12–14) |
| UC-7 — producer identity through SEM relay undefined | P2 | §5.2 logical trust rule (SEM relay attestation bound to authenticated peer + preserved producer identity/key version + unchanged digest; else fail-closed); §10 new gate row; §11 point 7 |
| UC-8 — post-restart stream gap/replay semantics incomplete | P2 | §6.1 stream partition per (producer, attempt/journal); §6.3 replay source/identity rules (original stream ID + sequence; replier bound by authenticated producer identity), sealed-stream rule, bounded blocking scope, advisory events never blocking; §11 point 4 |
| UC-9 — R-14 snapshot limits absent | P3 | §7 step 1 snapshot caveat + §7 step 4 freshness-refusal check; §10 new R-14 row; §11 points 5/9/10 |
| UC-10 — new-generation vs new-resource criterion unstated | P3 | §3.3 candidate discrimination criterion (new attempt/Worktree identity ⇒ new resource; re-materialization within same attempt ⇒ new generation), flagged for Owner confirmation under OR-01; §11 point 9 |
| UC-11 — never-registered resources undefined | P3 | §3.2 unregistered-resource rule (no accepted provisioning proof ⇒ never eligible; Held/NotEligible + human disposition, OR-09-consistent) |
| UC-12 — identity table and sequence definitions incomplete | P3 | §2 adds `dispatch_fence_id`, legacy `claim_token`, and AI-PM producer/inbox sequence rows; §6.1 defines the AI-PM producer/inbox sequence semantics; §11 point 9 |

Compliance with DEV-REVIEW-024 §5 pass conditions: (1) UC-1…UC-8 implemented above with this mapping table; (2) priority + superset clause in §1.2, applied to §7/§8 lists; (3) authority split (§2), V1 scope (§1.1/§9 OR-08) and §10 unresolved gates preserved — two gates **added** (R-14, relay authentication), none merged or weakened; (4) V0.1 blob `abb8e00d…` untouched, V0.2 is a new file, status log references commit SHAs. （2026-12-13 V0.3 溯源更正，FU-6：V0.2 原文此处含 "pointers updated once"，与事实不符——当时的指针同步实际分落 `7539a4e` 与 `dd6f2d9` 两个提交，原因已如实披露于 DEV-TASK-056 状态日志与 DEV-REVIEW-025 §2；该表述按 DEV-REVIEW-025 §4 FU-6 删去。） (5) no rejected findings.

## 15. V0.2 → V0.3 revision notes — condition/finding → section mapping

Owner confirmation of V0.2 attached conditions C-1…C-5 (DEV-REVIEW-025 §6). C-4 routes FU-1…FU-6 into the next bounded revision and C-5 requires it before any WS-1/WS-2 implementation authorization; this V0.3 is that revision. All corrections are adopted; none is rejected. Two DEV-DECISION-PACKAGE-007 §6 clarifications (OR-05/OR-06) are landed in text here; the decision package itself is not modified.

| Trigger | Section | Before (V0.2) | After (V0.3) |
|---|---|---|---|
| C-1 / FU-1 | §7 step 4 item 2 | "**no other cleanup authorization has been consumed for the same resource generation, and none is otherwise active for it** (one authorization consumed per resource generation; V1.3.1 §A.1, §F-6 rule 3)" | Replaced verbatim by the Owner-confirmed C-1 reading（"同资源代际没有其他有效的、或已消费但未持久终结的清理授权；已按 V1.3.1 §O.2 终结为 `ConsumedAbortedNoMutation` 的先前授权不阻止替换授权"）plus a labeled English correspondence; the conflicting parenthetical is deleted and its supersession is noted |
| C-2 / FU-2 | §1.1 item 2 | "…plus one disclosed new name (`resource.registered`)" | "…plus the disclosed names that are not in the §V list: `resource.registered` (new; §3.4) and `cleanup.hold_or_revoke` (base §5.5; §V list omits it; §5.1)" |
| C-2 / FU-2 | §1.2(3) | "the single new name is disclosed in §3.4" | "the names not present in the §V list are disclosed in §3.4 and §5.1": `resource.registered` (new) and `cleanup.hold_or_revoke` (base §5.5 `CleanupHoldOrRevoke`, F-6 rules 1–2; §V list omits it). Priority/superset clauses §1.2(1)/(2)/(4) untouched; "Until such confirmation, V1.3.1 names are authoritative" retained |
| C-2 / FU-2 | §5.1 `cleanup.hold_or_revoke` row | No provenance disclosure | Row gains disclosure: not in §V list; carried over from base §5.5 `CleanupHoldOrRevoke` with F-6 rules 1–2; part of the confirmed OR-05 family (DEV-DECISION-PACKAGE-007 §6) |
| C-2 / FU-2 | §11 point 1 | "…and the one disclosed new name `resource.registered`" | "…and the disclosed names not present in the §V list: `resource.registered` (new) and `cleanup.hold_or_revoke` (from base §5.5; §V list omits it — C-2)" |
| FU-3 | §3.2 interlock paragraph | Three refusal bullets all attributed to AI-PM; no recovery condition | Write-admission/re-materialization closure attributed to the Runner's local enforcement (V1.3.1 §J.3 step 1); AI-PM attribution retained for registration/provisioning/sub-resource refusal; §Y.9 second sentence added verbatim as the recovery condition ("provisioning may resume only after the cleanup reservation is safely terminalized and the resource identity state is reconciled") |
| FU-4 | §2 `dispatch_fence_id` row | "referenced by OR-09/OR-03 unbound-release evidence only" | "referenced by §9 / OR-03 unbound-release evidence only" (the dispatch_fence_id reference lives in this candidate's §9 OR-03 bullet; OR-09 is the legacy-reclamation decision and does not reference it) |
| FU-4 | §2 `claim_token` row | Issuer "Legacy `workspace_reclamation` row (AI-PM legacy table)" | Issuer "Legacy cleanup ledger (AI-PM legacy tables): the claim/lease token record is `delivery.task_run_cleanup.claim_token` (migration 0054); `workspace_reclamation` carries only a claim field" (per the WS-0 mid-term source reconciliation report §8.5) |
| FU-5 | §6.1 | Only transition-relevant events scoped per attempt/journal; "advisory events never blocking" undecidable for unknown gaps; non-attempt transition events (e.g. `resource.provisioning_attested`) unassigned; `journal_sequence` vs `producer_sequence` relation undefined | Three additions: (a) transition-relevant events outside any attempt/journal scoped per (authenticated producer, exact resource tuple), gaps bounded to that resource's own flow; (b) `journal_sequence` and `producer_sequence` defined as distinct, non-correlated namespaces with payload-vs-envelope carrying rules; (c) decidable unknown-gap rule — unknown-type gap treated as transition-relevant, blocks only its own stream's scope, lifted once replay identifies the gapped events as advisory. §4.4 `producer_stream_id` row extended to reference the non-attempt scope |
| FU-5 | §6.3 first bullet | "…only for transition-relevant events. Advisory events never create a blocking gap…" (undecidable while gap content unknown) | Adds the §6.1 decidable rule reference for the unknown-type case; advisory-non-blocking rule retained verbatim |
| FU-6 | §12 | Work baseline recorded as `main@7c152b54…` (actually DEV-REVIEW-024's review baseline; V0.2 dispatch baseline was `ee32613…`); V1.3.1 consulted via DEV-REVIEW-024 quotations only; DEV-DECISION-PACKAGE-007 blob `f4e428aa…` | Work baseline stated as the true V0.3 baseline `main@0de9cee0…` with the V0.2 correction disclosed; V1.3.1 read in full this round at blob `f96b8b4f…` with the blob-diff recheck recorded; decision-package blob updated to `b85bb0a8…` with its evolution characterized |
| FU-6 | §14 compliance item (4) | "pointers updated once" | Phrase deleted; factual note added (pointer sync landed across `7539a4e` and `dd6f2d9`, disclosed in the DEV-TASK-056 status log) |
| C-3 | §3.3 discrimination criterion | "candidate discrimination criterion awaiting Owner confirmation as part of OR-01 … if the Owner confirms a different discrimination line, that decision governs" | "discrimination criterion confirmed per OR-01 by the Owner on 2026-12-13 (DEV-REVIEW-025 §6 C-3)"; future changes routed to §1.2(4) separate Owner decision |
| DEV-DECISION-PACKAGE-007 §6 clarification (OR-06) | §4.2 first bullet | §O.2-conformant reading present (V0.2, UC-3) but not labeled as the confirmed clarification | Same text, now explicitly labeled as the textual clarification of the OR-06 reservation row per DEV-DECISION-PACKAGE-007 §6 (read per V1.3.1 §O.2) |
| DEV-DECISION-PACKAGE-007 §6 clarification (OR-05) | §5.1 preamble | No explicit statement | New note: the confirmed OR-05 message family comprises the names in §5.1/§3.4 **including `cleanup.hold_or_revoke`**; OR-05 semantics unchanged; decision package not modified |
| Provenance / framing | Header, §11, §13, §15 | V0.2 framing (pending follow-up review; §11 requested first confirmation) | V0.3 framing: V0.2 exact blob = Owner-confirmed baseline with conditions; V0.3 = bounded textual revision candidate pending independent re-review and Owner confirmation of its exact blob; §13 gains the V0.3 entry; this §15 added |

**FU-5 option choice (single option recorded, as required):** DEV-REVIEW-025 §4 FU-5 offered two candidate formulations for making "advisory events never create blocking gaps" decidable. V0.3 adopts the **bounded-blocking-with-replay-resolution** formulation (unknown-type gap blocks only its own stream's scope; block lifted once replay identifies the gapped events as advisory) and does **not** adopt the separate-advisory-stream formulation. Reasons: (a) the separate-stream option would introduce a new stream-partition structure for advisory events and require defining its scope (per attempt? per producer?) — new undefined structure beyond this purely textual bounded revision; (b) the adopted rule is a direct refinement of the existing §6.1/§6.3 bounded-blocking-scope semantics, so no existing semantics move; (c) it is consistent with the fail-closed principle — while content is unknown the stricter side applies, and relaxation requires positive replay evidence.

Compliance with the dispatch boundaries for this revision: V0.2 blob `b3557094…` (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`) untouched — V0.3 is a new file; no semantic change, no new capability claim; §10 gates unchanged (none merged, none weakened, none added); §1.2(1)/(2)/(4) untouched — §1.2(3) corrected only as mandated by C-2; V1.3.1, V0.1, DEV-REVIEW-024/025, DEV-DECISION-PACKAGE-006/007, the ratification response pack and all design documents untouched. Pointer synchronization is a separate commit; status logs reference commit SHAs, not per-file blobs. This revision does not authorize protocol freeze, implementation, migration, tests, host operations, physical cleanup, merge, release or deployment; DEV-TASK-057…063 remain Proposed / Not Authorized.
