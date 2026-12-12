# WS-0 统一跨仓库逻辑契约候选 V0.1

- Date: 2026-12-13
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Governing Owner decisions: [DEV-DECISION-PACKAGE-006](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md), [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Design baseline: [DEV-TASK-014 V1.3.1](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md)
- Independent review: [DEV-REVIEW-023](../reviews/DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md)
- Evidence baseline: [WS-0 Cross-Repository Evidence Baseline](./DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Status: **Proposed logical contract candidate · Pending unified Owner confirmation · Not protocol-frozen**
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
2. The explicit resource-registration/provisioning/generation message family required to close R-6.
3. The resource-overlap reservation interlock required by R-3.
4. The complete logical envelope and producer-stream sequence scope needed to make OR-05/07 interoperable.
5. The atomic consume tuple and the current-fencing-value check required by R-7.
6. The retry/reconciliation relationship between reservation, cleanup_attempt_id, claim, journal and receipt.

No refinement may change the approved authority split or weaken any V1.3.1 safety gate.

## 2. Authority and non-interchangeable identities

| Fact / identity | Sole authority or issuer | Contract meaning | Explicit non-equivalence |
|---|---|---|---|
| Project / Task / Run / attempt | AI-PM | Business scope and lifecycle | Not SEM Execution or filesystem resource identity |
| execution_id / release_id / binding_epoch | SEM execution contract (execution_id originates with AI-PM) | Infrastructure execution, release operation and Runner-binding epoch | Not resource_id, owner_generation or cleanup_fencing_token |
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
- A cross-host reconstruction is a distinct host-local cleanup resource and MUST receive a fresh resource_id plus its initial resource_generation; it links provenance to the source Worktree/commits/artifacts but does not reuse the prior host's local materialization evidence or authorization. This applies DEV-DECISION-PACKAGE-006 D13-5's new host-local resource identity/generation rule.
- After partial destructive mutation, the current generation is non-reusable until read-only reconciliation establishes the outcome. A subsequent materialization requires a fresh generation; an in-progress partial cleanup is never retried by silently incrementing the generation.
- Ownership reassignment changes `owner_generation`; it does not by itself change `resource_generation` if the materialization identity remains unchanged. If the host-local materialization changes, apply the generation rule above.
- Every generation transition is append-only and references the prior generation and reason. Timestamps alone do not establish generation order.

### 3.4 Resource registration message family — R-6

The logical message family is extended with:
- `cleanup.resource_registered` — AI-PM → Runner/SEM relay: announces the exact logical resource tuple and provisioning intent.
- `cleanup.provisioning_attested` — Runner → AI-PM (normally via SEM): reports the exact local materialization attestation.
- `cleanup.resource_generation_registered` — AI-PM → Runner/SEM relay: announces a newly accepted generation and its prior-generation/provenance relation.

These messages establish identity provenance; they do not authorize cleanup. SEM relays the opaque payload and cannot allocate or advance the resource tuple.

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

- AI-PM maintains one authoritative reservation serialization record for each exact resource tuple. At most one non-terminal cleanup reservation may exist for that tuple.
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
- Read-only reconciliation may discover or update the overlap relation; it must not perform deletion.

### 4.4 Identifier issuer and uniqueness rules

| Identifier | Issuer | Uniqueness / stability scope | Retry rule |
|---|---|---|---|
| `resource_id` | AI-PM | Opaque unique identity in the AI-PM authority namespace; immutable | Never reused for another logical resource |
| `resource_generation` | AI-PM | Strictly increasing within resource_id | Never reused; stale generations remain addressable |
| `owner_generation` | AI-PM | Strictly increasing within resource_id ownership history | Never rolled back or reused |
| `reservation_id` | AI-PM | One durable serialization record per resource tuple | Stable across delivery/replay of that reservation |
| `authorization_id` | AI-PM | One exact authorization record | One-time; never reused for a later authorization |
| `cleanup_attempt_id` | AI-PM | One attempt to prepare/consume/execute under a reservation | Same attempt replay reuses ID/body; new attempt only after prior attempt is terminalized under reconciliation rules |
| `cleanup_fencing_token` | AI-PM | Monotonic per resource tuple | New claim epoch advances it; never reused |
| `cleanup_claim_id` | Runner | Globally unique opaque local claim identity | Same local claim replay reuses ID; a new claimant gets a new ID and current fence |
| `journal_id` | Runner | One durable journal for one cleanup attempt | Stable across restart/recovery |
| `journal_sequence` | Runner | Strictly increasing within journal_id | Never reset on restart; timestamps do not order records |
| `receipt_id` | Runner | One immutable receipt/reconciliation result | Replays return the same receipt; corrections are new linked records |
| `message_id` / `event_id` | Command/event producer | Unique within the producer's durable identity namespace; receiver also stores producer identity | Same ID/same digest is idempotent; same ID/different digest is conflict |
| `producer_stream_id` | Event producer | One monotonic event stream incarnation | New Runner boot/Supervisor stream gets a new stream ID; never resets an old stream |

### 4.5 Attempt and recovery rule

A transport retry is not a new cleanup attempt. It reuses the same message/event ID and canonical body. A process restart resumes the same journal and attempt. A new `cleanup_attempt_id` is permitted only after the previous attempt is durably terminalized and reconciliation has established that a fresh eligibility evaluation is safe.

A partial deletion, uncertain journal, missing receipt or unresolved filesystem identity remains NeedsReconciliation/NeedsHuman and cannot be made retryable by lease expiry, a new message ID or a new authorization alone.

## 5. Logical message family and envelope — OR-05 / R-6

### 5.1 Required logical message family

| Message/event | Direction | Authority / semantics |
|---|---|---|
| `cleanup.resource_registered` | AI-PM → Runner (normally via SEM) | Logical resource identity and provisioning intent |
| `cleanup.provisioning_attested` | Runner → AI-PM (normally via SEM) | Local materialization proof |
| `cleanup.resource_generation_registered` | AI-PM → Runner (normally via SEM) | Accepted new generation/provenance |
| `cleanup.candidate_reported` | Runner → AI-PM | Advisory inventory only; no authority |
| `cleanup.authorization_issued` | AI-PM → Runner | Opaque online handle bound to exact resource tuple and operation |
| `cleanup.claim_acquired` | Runner → AI-PM | Local exclusive claim and current fence |
| `cleanup.prepared` | Runner → AI-PM | Durable Prepared journal reference and complete manifest digest |
| `cleanup.authorization_consumed` | AI-PM → Runner | Atomic online consume receipt for exact Prepared digest/claim |
| `cleanup.hold_or_revoke` | AI-PM → Runner | Hold/revoke control before consume; cannot reverse an already committed consume |
| `cleanup.refused` | Runner → AI-PM | Fail-closed refusal with stable reason and evidence |
| `cleanup.progress` | Runner → AI-PM | Advisory journal progress; never grants authority to continue |
| `cleanup.receipt` | Runner → AI-PM | Immutable exact local outcome receipt |
| `cleanup.reconciliation_requested` | Runner/AI-PM → counterpart | Request read-only state reconciliation |
| `cleanup.reconciliation_resolved` | Authoritative reconciliation coordinator → counterpart | Record read-only outcome and linked evidence; no destructive action |

SEM is the normal opaque relay for these messages. It may authenticate the transport peer, validate the outer routing envelope, enforce delivery/replay mechanics and relay the unchanged logical payload. It MUST NOT allocate resource identities, decide eligibility, select resources, interpret business authorization, alter operations, issue or consume authorization, or infer local filesystem/process facts.

A direct AI-PM↔Runner fallback is permitted only if it preserves the same AI-PM issuer, online lookup/consume, identity, sequence, digest, audit, replay and receipt semantics. It is not a second protocol.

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
- Each event producer emits `producer_sequence` monotonically within one `producer_stream_id`. The stream identity is bound to the authenticated producer and its incarnation. Runner reboot/Supervisor restart creates a new stream ID; it does not reset an existing journal sequence.
- Sequences from different producers/streams are not compared globally. Timestamps are not an ordering authority.

### 6.2 AI-PM durable Inbox contract

For every inbound cleanup event (and any release event used by the cleanup eligibility gate), AI-PM must:
1. Authenticate the producer and validate the producer key/version and message scope.
2. Validate event ID, producer stream, sequence, resource/attempt correlation and payload digest.
3. Insert the immutable event envelope into a durable Inbox with unique constraints for event identity and producer-stream sequence.
4. Commit the Inbox transaction before sending an application-level ACK.
5. Apply the business projection idempotently from the durable Inbox record; projection retries must not duplicate side effects.
6. Preserve conflicts, sequence gaps and reconciliation outcomes as durable audit facts.

Transport ACK before durable Inbox commit is forbidden. The event producer retains/retries until application ACK or explicit terminal rejection.

### 6.3 Gap and replay behavior

- A sequence gap is buffered; later events may be durably received but cannot advance a dependent state transition across the gap.
- AI-PM requests replay from the last contiguous sequence or performs an authenticated read-only reconciliation against the authoritative producer state.
- Missing authorization, consume, refusal or receipt events are never synthesized from timeout, status polling or timestamps.
- Same event ID/same digest replay returns the original ACK; conflicting duplicates are rejected.
- A new stream after reboot is distinct; open attempts/journals from an earlier stream are reconciled by journal identity and authoritative reservation state, not by assuming sequence continuity.

## 7. Atomic prepare/consume contract — OR-02 / OR-06 / OR-07 / R-7

1. AI-PM evaluates business eligibility and creates/retains the reservation for the exact resource tuple.
2. AI-PM issues one opaque online authorization bound to the exact resource tuple, owner_generation, current cleanup_fencing_token, operation, Runner/Computer, reservation_id and cleanup_attempt_id.
3. Runner validates local resource identity, process/release prerequisite, Git/content preservation, mutation exclusion, filesystem inventory, overlap constraints and holds. It acquires a local cleanup_claim_id and durably writes Prepared to its journal.
4. Runner sends `cleanup.prepared` with reservation_id, authorization_id, cleanup_attempt_id, cleanup_claim_id, journal_id, journal_sequence, exact resource tuple, owner_generation, cleanup_fencing_token, Runner/Computer, manifest digest and local proof references.
5. AI-PM performs one atomic transaction that verifies:
   - authorization is online, current, unexpired, unrevoked and not already consumed;
   - exact resource_id/resource_generation/resource_kind and owner_generation match;
   - Runner/Computer and permitted operation match;
   - reservation_id and cleanup_attempt_id are the current active records;
   - cleanup_claim_id is the designated active claimant;
   - the supplied cleanup_fencing_token equals AI-PM's **currently recorded fencing value for this exact resource generation and active claim**;
   - Prepared digest and manifest/evidence references match the issued authorization snapshot;
   - no hold, revocation, competing claim or overlapping-scope reservation invalidates the operation.
6. In the same transaction, AI-PM marks the authorization consumed, records the exact Prepared digest/claim/journal tuple, persists the consume receipt and any outbox event. This transaction is the global linearization point.
7. AI-PM returns `cleanup.authorization_consumed` only after the transaction commits. Runner durably persists that exact consume receipt and CleaningIntent before any destructive filesystem operation.
8. Runner performs only the exact authorized operation within the attested local materialization boundary and writes durable per-entry journal records and a terminal receipt.
9. AI-PM consumes the receipt through the durable Inbox and terminalizes the reservation idempotently. It does not infer cleanup success from Runner process exit, SEM release, missing path or timeout.

If the AI-PM online authority is unavailable, a new destructive operation cannot start. SEM cannot consume on AI-PM's behalf. A consumed attempt can only be recovered through the exact durable Prepared record, original AI-PM consume receipt and Runner journal.

## 8. Read-only reconciliation and terminalization — R-5

Reconciliation is a read-only evidence operation. It MUST NOT unlink, rename, repair, quarantine by moving files, retry deletion, or otherwise mutate the resource.

It inspects:
- AI-PM reservation/authorization/consume state;
- SEM execution/release state where relevant;
- Runner journal and durable receipt/tombstone;
- current resource tuple/generation/owner/fencing values;
- local materialization identity and target/parent identities;
- Git/Worktree preservation evidence and parent/child overlap state.

Permitted reconciliation outcomes:
- **CleanedProof:** exact existing durable receipt proves the same authorization/resource generation was completed; replay the receipt and close the same reservation.
- **NeedsHuman:** evidence is missing, contradictory, incomplete or cannot establish safe identity/state; retain the resource and require audited human disposition.
- **FreshEligibilityRequired:** the prior attempt is conclusively terminalized without destructive ambiguity and a new materialization/generation or fresh authorization may be evaluated. This outcome itself grants no authorization.

A reconciliation result never authorizes a destructive action. No timeout, absent callback, expired lease or missing path is a substitute for evidence.

## 9. OR-03 / OR-04 / OR-08 / OR-09 cross-references

- **OR-03:** legacy `sem_released_at` is request disposition only. Bound cleanup eligibility requires the exact authenticated SEM terminal release event for release_id + binding_epoch plus Runner positive process/containment-empty proof. Unbound cleanup eligibility requires the exact `unbound_release_applied` event for release_id + dispatch_fence_id. Current runtime implementation does not yet provide this projection; see WS-2.
- **OR-04:** Runner produces positive OS-specific process/containment-empty evidence; SEM relays it without changing its meaning. This is not mutation-exclusion or handle/descriptor non-escape proof.
- **OR-08:** V1 candidate selectors, AI-PM authorization and Runner validation use a closed allowlist containing only `run_worktree` and `runner_execution_directory`. `repository_mirror`, caches and mirrors are excluded at every destructive layer.
- **OR-09:** legacy `workspace_reclamation` remains metadata-only. Its row IDs, relative paths, claim fields and retention fields are not canonical resource identity, generation, reservation, authorization or cleanup fencing.

## 10. Exact unresolved gates (not silently resolved by this candidate)

| Gate | Current disposition | Consequence |
|---|---|---|
| OR-03 release-completion runtime projection | Not implemented in inspected AI-PM/SEM source | No cleanup eligibility may rely on `sem_released_at` or draft event schema |
| R-1 Git preservation capability | Not demonstrated by current AI-PM Runner Git adapter | Worktree cleanup remains refused/retained where any required state is unknown |
| R-2 Windows/Linux mutation exclusion and handle/descriptor non-escape | Not demonstrated | WS-3/WS-4 destructive enforcement remains blocked |
| R-9 canonical manifest serialization/digest | Not specified | Digest is semantic requirement only; no wire/schema freeze |
| R-13 backup/restore monotonicity | Not demonstrated | Recovery cannot restore an earlier authorization/consume state as current |
| R-16 platform path/filesystem constraints | Evidence plan prepared; platform proof not run | Unsupported/unknown filesystems fail closed |
| Independent security review | Not completed | No security acceptance or protocol freeze |
| Protocol serialization, schema versioning and endpoint details | Not selected | No wire/API contract freeze |

## 11. Owner confirmation requested

The Owner is asked to review this exact candidate revision and record one disposition:

- **ACCEPT** — accept the logical cross-repository semantics in §§2–9 as the unified WS-0 contract candidate, preserving the previously approved OR-01…OR-09 meanings.
- **ACCEPT WITH CHANGES** — identify exact section/paragraph changes; do not implement until incorporated and re-reviewed.
- **REJECT** — identify the conflicting authority or invariant.

Specific confirmation points:
1. Accept the registration/provisioning/generation message family in §3.4 / §5.1 as the R-6 completion.
2. Accept the exact uniqueness scopes and increment rules for owner_generation, cleanup_fencing_token and OR-06 IDs in §4.
3. Accept mutual exclusion for overlapping parent/child physical scopes and independent child Worktree qualification in §4.3.
4. Accept the common logical envelope, producer_stream_id sequence scope, durable Inbox and replay rules in §§5–6.
5. Accept the atomic consume tuple and exact current-fencing-token check in §7.
6. Accept read-only reconciliation outcomes and its no-mutation boundary in §8.
7. Confirm that unresolved OR-03, R-1, R-2, R-9, R-13, R-16 and independent-review gates remain explicit blockers and are not waived.

This confirmation is a design/contract decision only. It does not freeze the wire protocol or authorize implementation, migrations, tests, host operations, destructive cleanup, merge, release or deployment.

## 12. Source revisions and evidence consulted

### Governance / cognition

- `Idevance/dev-ai-om main@2692cbdfc2c3beb26048c7f22879460596256fa7`
  - `AGENTS.md` blob `457020dcc278459d4f0aa8f635cf25ac988d8756`
  - `docs/cognition/README.md` blob `86fbde684e81641267b04c39d88351cc7f979482`
  - `docs/cognition/loading-policy.md` blob `c8b611cc7172a457eefe1bdd601782c8f4a14878`
  - `docs/cognition/kb.md` blob `04999a1201cf0cbb0a4b2381563c745c5128b457`
  - `docs/cognition/product-cognition.md` blob `d8adf2e383a1b6f315e142f057fda197609fc2c8`
  - `docs/cognition/project-cognition.md` blob `89091ff1a8b01916b6702d6b38b3d6a53882d176`
  - `docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md` blob `fdd0420cabf6f10a20f6aba85f536547e057346f`
  - `docs/governance/feature-development-workflow.md` blob `00c3b5c0584f7e4eaa465d59206f2b776b337328`
- `DEV-DECISION-PACKAGE-006` blob `438c6f0a5753054a3fe97d01255a298225003c4b` (Owner-approved lifecycle decisions)
- `DEV-DECISION-PACKAGE-007` consulted blob `65ae1ddb68059fdb6ae9cf34d5246d259c583e64` at candidate preparation. It was subsequently updated to current blob `f4e428aab7c4ad04cda111889d13c4601ae766bb` only to clarify the unified Owner process and link this candidate; OR-01…OR-09 technical semantics did not change.
- `DEV-TASK-014 V1.3.1` approved exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`

### Current implementation repositories

| Repository / default branch HEAD | Exact inspected source blob(s) | Current evidence disposition |
|---|---|---|
| `Idevance/ai-pm master@515e2d1c30dd61e7642d45058529b6fb6e503d34` | `workspace_reclamation.rs@f430ed9e2969baaa02c90baa5c968e6a286e2b52`; `run_cleanup.rs@b3b7815bbb7907f20312fdcfa6c59b14831f543c`; `run_executor.rs@850b28ec055dd212868609b91d3f9b7d7d07f992`; `workspace.rs@c978a05a91da79cdd7cda93817d709b4de35bdb5` | No V1 canonical resource registry/reservation/authorization/consume contract in inspected paths; legacy mirror staging remains; legacy claim token is not cleanup_fencing_token; sem_released_at is request disposition. |
| `Idevance/sem main@73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | `execution_api.rs@070223570869e50bb58a95491a8831959c5f9caa`; protocol draft `f7b96d5dd4ace3b6a11b4a5b840aa91f751f219c`; schema draft `83664b081ba16dd2b43341c9e7dd650aa3b0c016` | Runtime API/tests demonstrate 202 + release_requested and no terminal callback consumer/producer path in inspected source; release-status/unbound events remain draft protocol/schema, not implemented end-to-end. |
| `Idevance/window-runner main@1203a07472177485f56e3d086225e2fc8f06b460` | `WindowsProcessContainment.cs@ce255e243bbafcf81ffc91713e19e85abf95da79`; `FileSystemWorkspacePreparer.cs@93d77ed100132d5bc2e3ca974bda84237f752845` | Job Object membership evidence exists; no V1 cleanup resource registry, mutation-exclusion or writable-handle non-escape proof in inspected files. |
| `Idevance/linux-runner main@59380b34a1fdeb2d187099718250fb8d8927a37e` | `cgroup.rs@0799795beeb439f624deff882e17c9223d4d8bc4`; `execution.rs@b6c4185a9059f584566a68f4947e474c64efc6e1` | cgroup v2 process-empty evidence and launch-helper FD hygiene exist; no V1 cleanup resource identity or all-writer descriptor non-escape proof in inspected files. |

### Evidence limits

- This is targeted source inspection, not an exhaustive audit of every module in each repository.
- No code was built or executed. No tests, CI reruns, host probes, destructive tests, filesystem mutations or physical cleanup were performed.
- A design contract, source structure, test source and real platform capability proof are distinct evidence classes.
- Any uninspected path or unproven capability remains UNKNOWN and fails closed.

## 13. Change history

- V0.1 — 2026-12-13: First consolidated logical contract candidate prepared from Owner-approved OR decisions, V1.3.1 and DEV-REVIEW-023. No wire format or implementation was frozen.
