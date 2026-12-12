# WS-0 Contract Owner Ratification — Response Pack and SEM Release Proof Proposal

- Date: 2026-12-12
- Parent: [DEV-PLAN-007](DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Governing Owner decisions: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Evidence register: [WS-0 Contract Owner Ratification Evidence](../reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Related baseline: [WS-0 Cross-Repository Contract and Evidence Baseline](DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Owner assignment proposal: [WS-0 Contract Owner Assignment Matrix](DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md)
- Status: **Proposed response aid · Not ratified · Not protocol-frozen**
- Authorization: Documentation and contract analysis only. No source changes, API/DB changes, tests, host operations, filesystem mutation, protocol freeze, merge, release or deployment.

## 1. Purpose

This pack converts the five pending contract-owner rows in the evidence register into explicit acceptance questions and a common response format. It also proposes a wire-neutral SEM release-completion evidence envelope because this is the most important prerequisite for proving that an execution has actually been released before cleanup is considered.

This document does not identify or appoint individual owners. The responsible repository/component maintainers must be identified through the project's existing ownership process. No response is inferred from repository access, authorship, code presence or silence.

### 1.1 Owner-assignment discovery

A read-only check of the current development-management records found no concrete Assignment records for this work:

- `docs/dev/agents/assignments/` contains only its README, which defines the required fields for an actual assignment.
- `docs/dev/agents/role-catalog.md` defines general roles, but does not assign a SEM, Windows Runner, Linux Runner, AI-PM contract owner or Repository/Git capability owner to this Task.
- `docs/dev/projects/sem.md` and `docs/dev/projects/runner.md` register project/repository boundaries and current project context, not named contract-owner assignments.

Therefore the five owner roles remain **unassigned / not evidenced in the current Assignment register**. This is not a claim that the repositories have no maintainers; it means this project-management record does not currently establish who is authorized to ratify each component contract. Do not infer the answer from commit authorship or repository permissions.

The proposal is subordinate to the Owner-approved OR-01…OR-09 decisions. If a detail here conflicts with those decisions, the Owner decision controls. This proposal itself is not a new Owner decision.

## 2. Global ratification rules

A contract-owner response must:
1. Identify the repository/component and the exact contract or source revision reviewed.
2. State **ACCEPT**, **ACCEPT WITH CHANGES**, or **REJECT** for each numbered item.
3. Link concrete contract text, source paths, tests or platform documentation supporting the response.
4. Identify unresolved assumptions and unsupported platform/filesystem cases.
5. State whether the response is limited to semantic agreement or also confirms an implemented capability. These are separate claims.

A response of ACCEPT means the owner agrees that the stated contract is the intended contract for their component. It does not mean the capability is implemented or tested unless the response explicitly supplies that evidence.

A response of ACCEPT WITH CHANGES must include replacement wording or a precise change request. The central WS-0 baseline must not be silently changed by local interpretation.

Silence, a green CI run, an HTTP success response, a code author's comment, or an existing draft document is not ratification.

## 3. Proposed SEM release-completion evidence envelope

### 3.1 Semantic distinction

The following are different facts and must remain distinguishable:

| Fact | Meaning | Can satisfy release completion? |
|---|---|---|
| Release request accepted | SEM accepted and durably recorded a request | No |
| Transport ACK / HTTP 202 | A message or request reached the next protocol boundary | No |
| Release in progress | SEM is coordinating release | No |
| Release uncertain | SEM cannot establish the terminal result | No |
| Runner process/containment empty | Runner positively observed the exact execution containment scope empty | Necessary for bound success; not sufficient alone |
| SEM terminal release success | SEM authenticated, correlated and durably recorded the required release proof | Yes, subject to the exact bound/unbound predicate below |
| Filesystem cleanup complete | Runner completed a separately authorized filesystem operation | Not a release proof; separate lifecycle |

Legacy AI-PM `sem_released_at` retains its historical request-disposition meaning. It must not be reinterpreted as this new completion fact.

### 3.2 Bound release success predicate

A bound release may become terminal-success only when all of the following are true:

1. The SEM release operation is identified by the exact `release_id`.
2. The release is tied to the exact `execution_id` and `binding_epoch` being released.
3. The Runner producer is authenticated under the enrolled Runner identity/key version applicable to that binding.
4. The Runner evidence identifies the exact `runner_id`, `computer_id`, `boot_id`, `supervisor_instance_id` and OS containment identity needed to disambiguate the observation.
5. The platform adapter reports a positive empty observation, not an inferred absence:
   - Windows: exact Job Object membership query completed successfully and reported zero active members; invalid handle, incomplete PID list or query failure is not empty.
   - Linux: exact cgroup v2 scope reports `populated=0` and `cgroup.procs` empty; missing/unreadable/inconsistent evidence is not empty.
6. The observation is correlated to the release operation and binding epoch, and is fresh under the platform contract's stated observation rules.
7. SEM durably commits the terminal result and evidence reference before acknowledging delivery to AI-PM.

Process-empty proves only that the exact supervised process/containment scope is empty at the observation point. It does not prove that no writable file descriptor/handle escaped, that no external process can mutate the resource, or that filesystem cleanup is safe.

### 3.3 Unbound release success predicate

An unbound release has no Runner process identity to query. Terminal success therefore requires an exact SEM-authenticated `unbound_release_applied` fact tied to the exact `execution_id` and `dispatch_fence_id`, proving that the dispatch/binding fence was applied and no launch can subsequently become valid under the fenced dispatch generation.

NotFound, absence of a current binding, a transport ACK, or a successful release-request response is not this proof.

### 3.4 Proposed event shape (semantic fields, not wire schema)

A terminal release-completion event should carry at least:

| Field | Issuer | Requirement |
|---|---|---|
| `event_id` | Event producer | Stable globally unique event identity for deduplication |
| `producer_id` / `producer_key_version` | Authenticated producer | Establishes producer identity and key version |
| `producer_sequence` | Event producer | Monotonic within the agreed producer scope |
| `event_type` | Event producer | Explicit terminal event type; do not overload request disposition |
| `event_schema_version` | Event producer | Versioned decoding contract |
| `event_digest` | Event producer/receiver contract | Digest over the canonical event representation for conflict detection |
| `execution_id` | AI-PM-originated identity, carried through SEM | Exact execution |
| `release_id` | SEM | Exact release operation |
| `binding_state` | SEM | Explicit bound or unbound discriminator |
| `binding_epoch` | SEM | Required for bound release; absent for unbound release |
| `dispatch_fence_id` | SEM | Required for unbound release |
| `terminal_status` | SEM | Success or explicit terminal failure; uncertainty is non-terminal |
| `runner_identity` | Runner/SEM | Required for bound proof |
| `containment_identity` | Runner | Exact OS containment scope for bound proof |
| `process_empty_observation` | Runner | Positive platform-specific evidence for bound success |
| `unbound_release_applied` | SEM | Positive dispatch-fence evidence for unbound success |
| `evidence_digest/reference` | Producer/SEM | Immutable evidence locator/digest |
| `observed_at` / `recorded_at` | Producer/SEM | Audit timestamps only; timestamps do not establish event order |

The exact encoding, field names, cryptographic construction, retention and transport are deliberately left for SEM and Runner contract-owner review. This table is not an API schema.

### 3.5 State outcomes

| Outcome | Terminal? | Cleanup prerequisite satisfied? |
|---|---:|---:|
| `release_requested` | No | No |
| `release_in_progress` | No | No |
| `release_uncertain` | No | No |
| `stale_rejected` | Yes, failure | No |
| `cleanup_failed` | Yes, failure | No |
| `release_failed` | Yes, failure | No |
| `released` with valid bound proof | Yes, success | Release prerequisite only |
| `unbound_release_applied` with exact dispatch fence | Yes, success | Release prerequisite only |

A terminal failure must never be normalized to success by retry, NotFound, stale snapshot, timeout, or local inference. Reconciliation may later establish a new authoritative fact, but it must preserve the earlier outcome and identity.

### 3.6 Durable delivery and acknowledgement

- The producer assigns stable `event_id` and producer-scoped monotonic sequence.
- The receiving component authenticates the producer and validates the event identity, exact release/binding tuple, schema version and digest.
- The receiver durably commits the event to its inbox/ledger before returning an application-level ACK.
- Duplicate `event_id` with the same digest is idempotent.
- Duplicate `event_id` with a different digest is a conflict and must fail closed.
- A sequence gap is buffered or triggers replay/reconciliation; it must not be silently skipped.
- A transport-level ACK is not an application-level durable-commit ACK.
- Timestamps are for audit and freshness policy only, never the ordering authority.

## 4. Five contract-owner response sheets

### 4.1 AI-PM — Pending

Please confirm:

- **PM-1 Identity issuance:** AI-PM is the sole issuer of `resource_id`, `resource_generation`, `owner_generation`, `reservation_id`, `authorization_id`, `cleanup_attempt_id` and `cleanup_fencing_token`, with non-interchangeable scopes.
- **PM-2 Release completion:** a new authoritative release-completion projection is distinct from legacy `sem_released_at`; only authenticated exact SEM terminal proof satisfies it.
- **PM-3 Legacy inventory isolation:** legacy reclamation rows remain metadata-only; `repository_mirror` and cache records are excluded from V1 destructive candidate selection, authorization and Runner validation.
- **PM-4 Online authorization:** cleanup authorization is an opaque online handle, validated and atomically consumed by AI-PM; no offline token fallback.
- **PM-5 Inbox and reconciliation:** durable inbox commit precedes ACK; event identity/digest/sequence conflicts fail closed; authorization, reservation, claim, Prepared, consume, refusal and receipt transitions are explicit.

Required evidence: owning application ports/use cases, durable inbox/transaction boundary, legacy candidate selector behavior, and tests or a clear statement that the behavior is not implemented.

### 4.2 SEM — Pending

Please confirm:

- **SEM-1 Release states:** request acceptance, in-progress, uncertain, terminal success and terminal failure are distinct; HTTP 202/ACK never means completion.
- **SEM-2 Bound proof:** exact `release_id + execution_id + binding_epoch` plus authenticated Runner positive process/containment-empty evidence is required for bound terminal success.
- **SEM-3 Unbound proof:** exact `unbound_release_applied + execution_id + dispatch_fence_id` is required for unbound terminal success; NotFound is not proof.
- **SEM-4 Event durability:** authenticated producer, event ID/digest, producer sequence, durable relay/replay and application-level ACK are defined.
- **SEM-5 Authority boundary:** SEM relays opaque cleanup authorization messages and release/process evidence; it does not issue or consume AI-PM cleanup authorization.

Required evidence: protocol document, event producer/consumer responsibilities, persistence/replay behavior, and release state transition tests or an explicit implementation gap.

### 4.3 Windows Runner — Pending

Please confirm:

- **WIN-1 Process evidence:** exact Job Object identity and positive zero-member observation, including failure/incomplete-query behavior and observation freshness.
- **WIN-2 Filesystem identity:** local resource generation is bound to validated volume/object identity; paths are locators only.
- **WIN-3 Traversal/deletion:** handle-relative no-follow traversal and deletion with reparse-point defenses.
- **WIN-4 Mutation exclusion:** no writable handle can escape or be used concurrently through inheritance, duplication, brokers or IPC; unsupported cases fail closed.
- **WIN-5 Preservation/journal:** complete manifest, hard-link accounting, crash-safe per-entry journal and no fallback to legacy path-based recursive deletion.

Required evidence: Windows API/platform contract, supported filesystem matrix, threat assumptions, and targeted tests or an explicit capability gap.

### 4.4 Linux Runner — Pending

Please confirm:

- **LNX-1 Process evidence:** exact cgroup v2 identity including boot/daemon incarnation; both `populated=0` and empty `cgroup.procs` required.
- **LNX-2 Containment integrity:** no process can escape/migrate from the exact execution cgroup before release proof.
- **LNX-3 Descriptor non-escape:** inheritance, duplication, SCM_RIGHTS and other IPC transfer paths are covered; unknown paths fail closed.
- **LNX-4 Filesystem boundary:** mount/filesystem identity and descriptor-relative no-follow inventory/deletion are defined.
- **LNX-5 Preservation/journal:** complete manifest, device/inode identity, hard-link accounting, mutation exclusion and crash-safe per-entry journal are defined; process-empty remains separate from filesystem-cleanup proof.

Required evidence: kernel/cgroup assumptions, supported filesystem/mount matrix, descriptor threat model, and targeted tests or an explicit capability gap.

### 4.5 Repository/Git capability — Pending

Please confirm:

- **GIT-1 Worktree identity:** immutable `worktree_id` issuance/authority and its association with AI-PM `resource_id + resource_generation`.
- **GIT-2 Lineage:** branch, base commit, HEAD, local commits and remote divergence are captured as content lineage, not inferred from path.
- **GIT-3 Content preservation:** tracked, staged, unstaged, untracked, ignored, nested repositories/submodules, LFS and external artifact references are covered.
- **GIT-4 Capability result:** preservation capability is explicit and conservative; unsupported/unknown content state yields Held/NotEligible.
- **GIT-5 Boundary:** Git capability owns Git content facts; Runner owns host-local filesystem identity and deletion; AI-PM owns business retention/authorization.

Required evidence: capability API/contract, immutable identity lifecycle, content inventory semantics and preservation tests or an explicit capability gap.

## 5. Common response template

Each contract owner can reply using this structure:

```text
Component / repository:
Contract owner role (not merely code author):
Reviewed contract revision / commit:
Disposition: ACCEPT | ACCEPT WITH CHANGES | REJECT

Item-by-item:
- <ID>: ACCEPT | ACCEPT WITH CHANGES | REJECT
  Evidence:
  Gaps / assumptions:
  Required changes (if any):

Implemented capability status:
- Implemented and tested:
- Designed but not implemented:
- Unsupported / unknown:
- Evidence links:

Does this response ratify semantic ownership and contract only? YES / NO
If NO, state the exact implementation capability being attested:

Known platform/version/filesystem limitations:
Follow-up actions and responsible role:
```

## 6. Consolidation and closure gates

WS-0 may be considered ratified only after:

1. All five component owners provide explicit responses.
2. Conflicting responses are reconciled against OR-01…OR-09 by the Owner; no local component can unilaterally redefine cross-system identity or authority.
3. Exact event schemas, identity tuples, state predicates, ACK/replay rules and platform evidence requirements are incorporated into a versioned contract draft.
4. A consistency review checks AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git mappings against the same exact contract revision.
5. The Owner separately authorizes protocol freeze, if desired.

Ratification does not itself authorize implementation, schema migration, destructive testing, host operations, physical cleanup, merge, release or deployment. Those remain separate authorization gates.

## 7. Immediate sequencing proposal

1. SEM owner reviews §3 and SEM-1…SEM-5 first because release completion is a prerequisite for safe downstream cleanup eligibility.
2. Windows and Linux owners review the common process-empty semantics and their platform-specific evidence requirements in parallel.
3. AI-PM owner reviews the separation of legacy `sem_released_at`, online authorization and durable inbox semantics.
4. Repository/Git owner confirms immutable Worktree identity and content-preservation evidence.
5. Consolidate responses into the existing Ratification Evidence Register; do not mark any row accepted until explicit evidence is received.

**Current disposition remains Pending for all five owners.** This pack creates a reviewable proposal; it does not claim that any owner has received, accepted or implemented it.
