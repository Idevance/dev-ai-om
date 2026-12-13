# DEV-PLAN-007 — WS-0 Owner Resolution Package

- Date: 2026-12-12
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Evidence baseline: [WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](./DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Governing decisions: [DEV-DECISION-PACKAGE-006](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md)
- Governing designs: DEV-TASK-014 V1.3 and Owner-approved V1.3.1 bounded amendment
- Status: **Owner-approved OR-01…OR-09 · V1.3.1 text approved · Unified cross-repository logical contract Owner-confirmed 2026-12-13 — V0.2 exact blob with conditions C-1…C-5 (DEV-DECISION-PACKAGE-007 §6), as implemented by the V0.3 exact blob `e16dd376` (DEV-DECISION-PACKAGE-007 §7)**
- Protocol status: **Not frozen**
- Authorization: Documentation and decision preparation only. No implementation, API/DB migration, code changes, tests, host operations, physical cleanup, merge, release or deployment are authorized.

## 1. Purpose

WS-0 source mapping exposed several unresolved cross-repository contract points. This package converts them into explicit, bounded Owner decisions; the component boundaries are technical evidence responsibilities, not separate human approval roles.

Each item includes:
- recommended disposition;
- authority boundary;
- rationale and rejected ambiguity;
- minimum acceptance evidence;
- downstream impact.

The Owner approved the recommended dispositions OR-01…OR-09 on 2026-12-12. The approval is recorded in [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md). OR-08 remains a reaffirmation of existing D14-7, not a new scope decision. Unified cross-repository evidence confirmation, independent security review and all implementation gates remain separate.

## 2. Decision summary

| ID | Topic | Recommended disposition | Decision state |
|---|---|---|---|
| OR-01 | Logical resource identity and generation | AI-PM allocates canonical resource_id/resource_generation; Runner attests local materialization; Git capability remains authority for worktree_id/content lineage | Owner-approved |
| OR-02 | owner_generation and fencing_token | Separate ownership epoch from cleanup-claim fencing; AI-PM owns cleanup reservation fencing; SEM binding_epoch remains isolated | Owner-approved |
| OR-03 | SEM release completion evidence | Preserve sem_released_at as request disposition; add a distinct authoritative SEM release-completion evidence projection | Owner-approved |
| OR-04 | Process/containment-empty proof | OS-specific Runner evidence, authenticated and correlated through SEM; never infer from heartbeat, transport ACK or PID absence | Owner-approved |
| OR-05 | Cleanup message/event family | SEM is normal opaque relay; AI-PM remains online authorization issuer and consume authority; typed logical cleanup messages | Owner-approved |
| OR-06 | Reservation/attempt/claim/journal IDs | Define one owner and scope for each ID; no identifier reuse across domains | Owner-approved |
| OR-07 | Event ordering, deduplication and ACK | Producer-scoped monotonic sequence, durable Inbox before ACK, replay/reconciliation on gaps | Owner-approved |
| OR-08 | V1 resource scope and repository mirrors | Reaffirm existing Owner decision: only Run Worktrees and Runner execution directories; mirrors/caches excluded | Already decided in DEV-DECISION-PACKAGE-006 D14-7; reaffirmation only |
| OR-09 | Existing reclamation ledger | Keep as metadata-only candidate inventory; do not repurpose its row IDs or activate physical cleanup; design a separate canonical resource/reservation model after ratification | Owner-approved |

## 3. Detailed Owner-approved resolutions

### OR-01 — Canonical resource identity and generation

**Recommendation**

AI-PM should own the canonical logical cleanup identity because it is the sole business authorization issuer and must atomically reserve one resource generation before issuing authorization.

- AI-PM allocates an opaque, immutable `resource_id` when the logical cleanup resource is registered.
- AI-PM allocates `resource_generation` monotonically for each new materialization generation under that resource identity.
- Runner returns a provisioning attestation binding the logical tuple to the local materialization: Runner/Computer, root and parent identity, filesystem/volume identity, provisioning profile and initial manifest/provisioning evidence.
- For Run Worktrees, the Git/Repository capability remains authoritative for `worktree_id`, branch and Git content lineage. AI-PM binds that identity to its cleanup resource tuple; it must not invent or replace Git identity.
- For Runner execution directories, AI-PM allocates the logical resource identity before or as part of the provisioning intent; Runner attests the actual root identity after provisioning.
- A new materialization that replaces the underlying root/object identity receives a new resource_generation. A path rename alone does not automatically create a new generation if the same root identity and ownership boundary can be proven; if continuity cannot be proven, create a new generation and retain the old one for reconciliation.
- A path is a locator, never the canonical identity.

**Do not use as substitutes:** reclamation-ledger row ID, relative_path, Run ID, execution_id, SEM delivery_id, or a raw filesystem path.

**Acceptance evidence**
1. Unique constraint on `(resource_id, resource_generation)`.
2. Provisioning and generation registration are idempotent.
3. Replacing the root cannot inherit a prior generation's authorization or receipt.
4. A stale generation authorization is rejected after replacement.
5. Worktree identity and Git lineage remain traceable independently of the AI-PM cleanup resource ID.

**Downstream:** AI-PM resource registry/reservation design; Runner provisioning attestation contract; Git capability adapter mapping.

### OR-02 — owner_generation versus fencing_token

**Recommendation**

Keep these as distinct typed values with separate issuers and comparison scopes.

- `owner_generation`: AI-PM-owned monotonic ownership epoch for the logical resource assignment, incremented when the authoritative Runner/Computer owner assignment changes. It prevents a previous owner from reporting or acting as current owner.
- `cleanup_fencing_token`: AI-PM-issued monotonic token for a cleanup claim/reservation under a resource generation. It fences stale cleanup claimants and is checked at prepare/consume/recovery.
- `binding_epoch`: SEM-owned monotonic epoch for one execution's Runner binding. It is only valid for SEM execution/release sequencing.
- Runner-local journal sequence: Runner-owned monotonic sequence within a journal; it orders local durable operations but is not a distributed fencing token.

No token may be compared outside its issuer and scope. A SEM binding_epoch must never be reused as cleanup_fencing_token.

**Acceptance evidence**
1. Each field has a declared issuer, scope, storage owner, monotonicity rule and comparison rule.
2. Reassignment increments owner_generation; stale-owner messages are rejected.
3. A new cleanup claim increments cleanup_fencing_token; stale claims cannot prepare or consume.
4. SEM binding changes do not alter cleanup fencing except through an explicit AI-PM owner reassignment transaction.
5. Restart/replay preserves the last committed value; timestamps and lease expiry are not substitutes.

**Downstream:** AI-PM transaction contract; SEM/Runner message schemas; Runner journal.

### OR-03 — SEM release completion proof and sem_released_at

**Recommendation**

Do not change the meaning of the existing `sem_released_at` column in place. Preserve it as the legacy Platform-side release-request disposition timestamp.

Introduce a distinct immutable release evidence record (and, if needed, a derived timestamp such as `sem_release_completed_at`) that points to the authoritative SEM event and exact release operation.

The evidence record should include:
- execution_id and release_id;
- bound/unbound release variant;
- binding_epoch for bound release, or dispatch_fence_id for unbound release;
- SEM event_id and execution_event_sequence;
- SEM release outcome and event digest/reference;
- Runner identity and process/containment evidence reference when a Runner binding existed;
- received_at and durable AI-PM Inbox commit reference.

**Success predicate**
- **Bound execution:** authenticated SEM release-status event for the exact release_id and binding_epoch reaches the ratified terminal success state, with exact Runner process/containment-empty evidence. A generic API `Ok`, NotFound, transport ACK, or release-request acceptance is insufficient.
- **Unbound execution:** authenticated SEM `unbound_release_applied` event for the exact release_id and dispatch_fence_id proves the dispatch fence won before any Runner binding. Do not fabricate process-exit evidence for an execution that never bound.
- `release_uncertain`, `stale_rejected`, `cleanup_failed`, missing event, mismatched binding or missing required process proof are not successful release completion. Keep the execution/resource held for reconciliation.
- SEM release completion remains separate from cleanup-resource deletion eligibility.

**Acceptance evidence**
1. The exact event predicate is ratified by AI-PM and SEM owners.
2. Duplicate events are idempotent; mismatched release_id/binding_epoch are rejected.
3. AI-PM persists the authoritative event before acknowledging it.
4. Existing sem_released_at consumers are audited and do not silently assume the stronger meaning.
5. Tests cover bound success, unbound success, stale binding, uncertain release, duplicate callback and missing process proof.

**Downstream:** SEM event contract and AI-PM release evidence projection. This resolution must be made before any cleanup implementation uses release completion as an eligibility gate.

### OR-04 — Positive process/containment-empty evidence

**Recommendation**

Runner is the evidence producer; SEM authenticates/routes and durably records the infrastructure event; AI-PM consumes the evidence as an external fact. SEM must not synthesize local process truth.

- **Windows:** evidence must identify the exact Job Object/containment and execution binding, establish that breakaway is disabled or otherwise accounted for, and record a positive zero-active-process observation from the authoritative Job Object query after admission is fenced. Record host boot, Supervisor instance, launch and containment identities. PID disappearance alone is insufficient.
- **Linux:** evidence must identify the exact cgroup v2 scope/path and inode/identity, show admission is closed and the authoritative populated state is zero, and prove the execution cannot migrate or spawn outside the designated containment. Record host boot, Supervisor instance, launch and containment identities. A missing PID or stale process cache is insufficient.
- For both platforms, process-empty proof does not prove no writable handle/descriptor escaped. Handle non-escape remains a separate V1.3 J.5 requirement.
- Evidence is scoped to an exact execution_id + binding_epoch + Runner/Computer + boot/Supervisor instance. A later binding or host reboot invalidates stale observations.

**Acceptance evidence**
1. OS-specific evidence schema and supported OS/filesystem declaration.
2. Positive-empty observation produced after stop/admission fencing.
3. Fault injection for process race, breakaway/migration, Supervisor restart, host reboot and stale binding.
4. SEM relays the original Runner evidence reference/digest without changing its meaning.
5. AI-PM rejects missing, stale or mismatched evidence.

**Downstream:** Windows/Linux Runner process supervisor, SEM event schema and AI-PM evidence validation.

### OR-05 — Cleanup message and event contract

**Recommendation**

Define a transport-neutral logical cleanup message family. SEM remains the normal relay but treats cleanup payloads as opaque business content. AI-PM remains the only authorization issuer and consume authority.

Logical messages/events:
1. `cleanup.candidate_reported` — Runner reports an advisory candidate and observed resource identity.
2. `cleanup.authorization_issued` — AI-PM returns an opaque online authorization handle and exact resource/operation binding.
3. `cleanup.claim_acquired` — designated Runner reports its local exclusive claim and fencing token.
4. `cleanup.prepared` — Runner submits durable Prepared journal reference and manifest digest for AI-PM consume.
5. `cleanup.authorization_consumed` — AI-PM returns the atomic consume receipt for the exact Prepared digest.
6. `cleanup.refused` — Runner reports a refusal with stable reason code and evidence reference.
7. `cleanup.progress` — Runner reports journal sequence/progress; advisory only, never authority to continue.
8. `cleanup.receipt` — Runner reports Cleaned, AlreadyAbsentVerified, RefusedAfterConsume, Partial/NeedsReconciliation or other ratified terminal result.
9. `cleanup.reconciliation_requested/resolved` — explicit recovery handshake; resolution cannot be based on timeout alone.

Every envelope carries message_id/event_id, schema_version, producer identity, created_at, correlation_id, resource tuple and a canonical payload digest. Authorization handle is never copied into logs or exposed as a self-contained signed/offline permit.

SEM may validate outer routing/authentication envelope, enforce delivery idempotency and relay bytes. It must not interpret business eligibility, select a resource, change allowed operation, mint authorization or decide cleanup outcome.

Direct AI-PM↔Runner fallback is allowed only if it uses the same AI-PM online authority, canonical message identity, audit correlation, replay rules and durable receipt semantics. It is a transport fallback, not a second protocol.

**Acceptance evidence**
1. Shared logical schema and examples approved by AI-PM, SEM and Runner owners.
2. SEM relay preserves payload digest and issuer identity.
3. Direct fallback and SEM relay produce equivalent authorization/consume/audit semantics.
4. Same message ID with different body is rejected as conflict.
5. SEM has no code path that can mint or widen cleanup authority.

**Downstream:** SEM relay schema, AI-PM cleanup application contract, Runner client.

### OR-06 — Reservation, attempt, claim and journal identifiers

**Recommendation**

Use the following ownership and uniqueness scopes:

| Identifier | Issuer | Uniqueness / lifetime | Meaning |
|---|---|---|---|
| reservation_id | AI-PM | One reservation for one resource_id + resource_generation; durable across retries | Issuer-side serialization record |
| authorization_id | AI-PM | One opaque authorization record; handle secret is stored/returned separately | One exact operation and target |
| cleanup_attempt_id | AI-PM | One attempt to obtain/consume/execute an authorization; new ID only after prior attempt is safely terminalized | Cross-system attempt correlation |
| cleanup_claim_id | Runner | One local exclusive claim acquisition; globally unique opaque ID, stable on idempotent retry | Identifies the local claimant/journal ownership |
| cleanup_fencing_token | AI-PM | Monotonic per resource generation | Fences stale claims |
| journal_id | Runner | One durable local cleanup journal | Crash recovery identity |
| journal_sequence | Runner | Monotonic within journal_id | Orders durable local records |
| receipt_id | Runner | One immutable terminal or reconciliation receipt | Exact local outcome |
| event_id / message_id | Producer | Globally unique per emitted event/request | Delivery deduplication; not authorization |

AI-PM stores the tuple connecting reservation_id, authorization_id, cleanup_attempt_id, Runner/Computer, cleanup_claim_id, fencing token, journal_id and Prepared/receipt digests. Runner persists the same tuple before destructive work.

A retry of the same attempt reuses its IDs and canonical body. A new cleanup_attempt_id is allowed only after the prior authorization/claim is terminalized under V1.3. Lease expiry alone never permits a new claim.

**Acceptance evidence**
1. Identifier ownership and uniqueness constraints documented in one schema.
2. Every lifecycle event carries the minimum correlation tuple.
3. Duplicate same-body requests are idempotent; same-ID changed-body requests conflict.
4. Two simultaneous claimants cannot both prepare/consume.
5. Recovery can locate the exact journal and receipt without path-based guessing.

**Downstream:** AI-PM ledger model, Runner journal schema, SEM relay envelope.

### OR-07 — Event ordering, deduplication, ACK and reconciliation

**Recommendation**

Use producer-scoped monotonic sequences, not one global cross-system sequence.

- SEM execution events retain SEM's `execution_event_sequence` scoped to execution_id.
- Runner cleanup journal uses journal_sequence scoped to journal_id.
- Runner→SEM cleanup event stream uses a producer stream sequence scoped to runner_id + boot_id + stream_id (or an equally explicit stream identity).
- AI-PM inbox stores event_id, producer/stream identity, sequence, canonical payload digest, received_at and durable commit reference.
- Callback ACK is sent only after the AI-PM Inbox transaction commits.
- Duplicate event_id + same digest returns the prior ACK; same event_id + different digest is a conflict and security/audit event.
- A sequence gap is buffered and triggers replay/reconciliation. It must not be silently skipped for authorization, consume, refusal or receipt transitions.
- A Runner reboot starts a new stream identity; it does not reset or overwrite an existing journal sequence.
- Timestamps are diagnostic metadata, not event ordering or fencing authority.

**Acceptance evidence**
1. Exact sequence scope and reset/reboot rules are documented.
2. Durable Inbox commit-before-ACK is demonstrated.
3. Duplicate, reordered, delayed, missing and conflicting events are tested.
4. Reconciliation can query authoritative AI-PM reservation/consume state and Runner journal state.
5. No timeout or missing callback terminalizes a reservation.

**Downstream:** AI-PM Inbox, SEM event delivery, Runner event/journal persistence.

### OR-08 — V1 resource scope and repository mirrors

**Disposition: already decided; no new Owner decision required.**

DEV-DECISION-PACKAGE-006 D14-7 already limits V1 physical cleanup to:
- Run Worktrees;
- Runner execution directories.

Repository caches and mirrors are excluded and require a separate integrity/dependency contract and Owner-approved policy.

**Recommendation for enforcing the existing decision**
- Keep repository_mirror rows as metadata/observations only.
- They must never be converted to V1 cleanup authorizations or physical-delete candidates.
- UI/status/reporting may show mirror disk usage and retention state, but no destructive action is exposed through this V1 flow.
- Any future mirror cleanup is a separate design/task and separate authorization scope.

**Acceptance evidence**
1. Candidate selector has a closed allowlist of the two V1 resource kinds.
2. Mirror/cache rows are excluded at query, authorization and Runner validation layers.
3. A mirror resource cannot be represented as a valid V1 authorization target.
4. Tests prove exclusion even under malformed or stale candidate records.

**Downstream:** AI-PM candidate staging/eligibility. This is implementation of an existing approved decision, not a new policy decision.

### OR-09 — Existing workspace_reclamation ledger disposition

**Recommendation**

Retain the existing ledger as a legacy metadata-only candidate inventory until a separately reviewed migration design exists. Do not treat its primary key as resource_id, do not infer resource_generation from Run ID/path, and do not activate its current retention/claim fields as destructive authority.

A future schema design should separate:
1. `cleanup_resource`: canonical resource identity, generation, kind, business association, owner generation, provisioning attestation and current local materialization identity reference.
2. `cleanup_reservation`: unique active reservation for resource_id + generation, AI-PM fencing token, authorization/attempt/claim correlation and lifecycle.
3. `cleanup_evidence`: immutable references/digests for eligibility, SEM release proof, Runner manifest, Prepared, consume, journal, refusal and receipt.
4. `cleanup_event_inbox`: durable producer-scoped event deduplication and sequence state.

This is a logical decomposition only; it does not mandate table names or migration shape. Existing candidate inventory data should be mapped conservatively and must not be backfilled as cleanable resources unless identity/provisioning evidence exists. Missing evidence means Held/NotEligible, not guessed identity.

**Acceptance evidence**
1. Migration proposal preserves existing records and historical audit.
2. No legacy row is automatically promoted to an authorized resource.
3. Resource identity/generation uniqueness and reservation atomicity are DB-enforced.
4. Rollback/reconciliation plan does not make already-consumed authorization reusable.
5. Separate implementation authorization is obtained before migration/code changes.

**Downstream:** AI-PM schema design only after the unified Owner confirms the exact logical contract candidate and separately authorizes schema implementation.

## 4. Dependency and decision order

Resolve in this order because later decisions depend on earlier identities and facts:

1. OR-01 canonical resource identity/generation.
2. OR-02 ownership epoch and fencing scopes.
3. OR-03 SEM release-completion predicate.
4. OR-04 process/containment-empty evidence.
5. OR-06 reservation/attempt/claim/journal identity.
6. OR-07 event ordering, deduplication and ACK.
7. OR-05 message family and relay envelope (finalize only after identity/event fields are fixed).
8. OR-08 reaffirm existing V1 resource scope.
9. OR-09 existing ledger disposition and future logical schema.

OR-03 and OR-04 are hard prerequisites for any implementation that uses execution release as cleanup eligibility. OR-01/02/06/07 are hard prerequisites for authorization ledger and claim implementation. OR-05 is a hard prerequisite for cross-repository integration. OR-08 must be enforced before any candidate can reach an authorization path.

## 5. Unified Owner confirmation and component evidence

Idevance operates as a one-person company. The Idevance Owner is the sole final decision authority for the unified cross-repository contract. The five component boundaries below define evidence to collect; they do not require five separately appointed human owners or five signatures.

- **AI-PM:** resource identity/generation, eligibility, reservation, authorization, consume, Inbox and audit.
- **SEM:** exact bound/unbound release-completion proof, binding fence, relay, ordering and durable ACK.
- **Windows Runner:** Job Object/process proof, local materialization, mutation exclusion, handle non-escape and filesystem/journal capability.
- **Linux Runner:** cgroup/process proof, local materialization, mutation exclusion, descriptor non-escape and filesystem/journal capability.
- **Repository/Git:** Worktree identity, Git topology/lineage and complete content-preservation capability.

The coordinating assistant consolidates exact source revisions, implementation/test evidence, capability gaps and conflicts into one evidence package. Optional independent LLM reviews may challenge the package; their conclusions are advisory and do not constitute Owner approval or platform sign-off.

## 6. Acceptance and stop conditions

WS-0 may be submitted for unified Owner confirmation only after:
- OR-01…OR-09 remain mapped to the exact technical authority, enforcement point and observable proof;
- DEV-REVIEW-023 amendments R-1…R-16 and scenarios 56–67 are reconciled in the V1.3.1 candidate;
- the WS-0 evidence matrix records exact source revisions and explicitly identifies unimplemented/untested/unsupported capabilities;
- the Owner receives one consolidated contract and records ACCEPT / ACCEPT WITH CHANGES / REJECT for that exact revision.

Separate gates remain:
- OR-03 release-completion evidence must be implemented and proven before release completion is used for cleanup eligibility; legacy `sem_released_at` remains request disposition only.
- R-2 Windows/Linux mutation-exclusion and handle/descriptor non-escape capability evidence blocks WS-3/WS-4 destructive enforcement.
- WS-6 destructive/fault-injection tests require separate implementation authorization and safe isolated fixtures.
- WS-7 independent security review remains a later, genuinely independent gate.
- Protocol freeze, code changes, DB/API migration, host operations, physical cleanup, merge, release and deployment remain separately unauthorized.

## 7. Owner response record

**Owner response recorded — 2026-12-12:** The Owner approved OR-01 through OR-09 without amendment. See [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md). The approved OR semantics are unchanged by DEV-REVIEW-023 or V1.3.1. The Owner's unified cross-repository confirmation of the revised exact contract was recorded as a separate step on 2026-12-13 (below). Independent security review, platform capability sign-off, protocol freeze and implementation authorization are not implied.

**Unified contract confirmation recorded — 2026-12-13:** The Owner confirmed the exact V0.2 logical contract (blob `b355709406893c0fbb660725bf14de9729b74c3f`) with conditions C-1…C-5; see [DEV-REVIEW-025](../reviews/DEV-REVIEW-025-ws0-unified-contract-v0-2-follow-up-review.md) §6 and [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §6. OR-01…OR-09 semantics are unchanged; two wording clarifications (OR-06 reservation row per V1.3.1 §O.2; OR-05 message family including `cleanup.hold_or_revoke`) are recorded there and fall due at the next bounded revision.

**V0.3 textual revision confirmation recorded — 2026-12-13:** The two wording clarifications above are now reflected in the contract text ([V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) §4.2 and §5.1). [DEV-REVIEW-026](../reviews/DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md) returned PASS against exact V0.3 blob `e16dd37631edfba260c337c097b78c73672a7025`, and the Owner recorded **ACCEPT**: the confirmed baseline reads as V0.2 with conditions C-1…C-5 as implemented by V0.3; see [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §7. The OR-01…OR-09 rows in this package are not re-worded; whether to align the literal OR-06 row with the §O.2 reading remains an Owner decision (DEV-REVIEW-026 N-6).

## 8. Authorization boundary

This package is a documentation/decision artifact. It does not create implementation Tasks, change database schemas, modify AI-PM/SEM/Runner source code, authorize tests or host operations, freeze a protocol, or authorize merge/release/deployment.
