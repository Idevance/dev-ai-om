# DEV-REVIEW-017 — DEV-TASK-014 Cleanup Authorization Design V1

- Date: 2026-12-12
- Review type: Independent architecture / safety review
- Target: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.md`
- Reviewed blob: `f199f84fd4805e16a9b28b253fb5e486e572e8ac`
- Related inputs: DEV-TASK-012 discovery; DEV-TASK-013 lifecycle design V1
- Verdict: **CHANGES_REQUIRED**
- Scope: design consistency, authorization/revocation semantics, resource identity and data-preservation safety, recovery, cross-document governance
- Not performed: implementation, tests, runtime/host operations, protocol freeze, physical cleanup, merge, release or deployment

## 1. Executive assessment

The design has the correct high-level responsibility split: AI-PM is the business authorization authority, SEM is a coordination/relay layer, and Runner is the final local enforcement point. The no-authorization/no-cleanup rule, fail-closed treatment of unknown evidence, separation of process release from resource cleanup, one-slot-per-Computer invariant, and rejection of TTL/disk-pressure deletion are sound.

However, the proposal is not yet sufficiently deterministic to become an implementation contract. The highest-risk gaps concern (a) the distributed race between one-time consumption, revocation/hold and the first destructive filesystem operation, and (b) proof that every file inside a `runner_execution_directory` is disposable, not merely that the directory root has the expected identity. The current wording also leaves idempotent handling of an already-absent target and quarantine behavior underspecified.

## 2. Findings

### F-1 — P1: Authorization consumption, revocation and deletion have no defined linearization point

**Locations:** §§4.1, 4.2, 5.5, 6 steps 3–4 and 12; Owner decision 3.

The design permits either atomic one-time consumption or online status validation immediately before deletion, and separately requires Runner to persist local consumption plus `Cleaning` intent before deletion. It does not define the ordering/authority when these operations span AI-PM and Runner.

Consequently, a hold/revoke can race with:
- AI-PM consuming the authorization;
- Runner durably recording local intent;
- Runner beginning the first destructive filesystem operation.

The phrase “immediately before” is not a concurrency guarantee. A successful online check can become stale before deletion; a local journal cannot atomically commit with an AI-PM transaction. A crash between central consumption and local intent can also strand an authorization, and the recovery/re-authorization path is not fully defined.

**Required correction:**
1. Define one authoritative linearization point for authorization consumption and explicitly state whether a hold/revoke committed before that point wins.
2. Define the post-consumption rule: either consumption creates an irrevocable bounded execution permit, or a separate cancellation/abort handshake remains effective until a precisely defined destructive-start transition.
3. Specify the durable ordering across issuer state, Runner journal and filesystem operation, including crash windows and idempotent recovery.
4. State whether a consumed-but-not-started authorization can ever be reissued, and how the prior authorization is terminalized without permitting replay.

Do not leave this as “atomic consume or online check”; select and specify one protocol before implementation.

### F-2 — P1: Execution-directory content preservation is weaker than the authorization's resource scope

**Locations:** §§3, 4.1 item 6, 5.1, 6 step 10, 9 and 12 scenario 10.

The protocol authorizes deletion of both `run_worktree` and `runner_execution_directory`, but Git preservation checks are explicitly limited to Worktrees (“Worktree only” / “where applicable”). A Runner execution directory may contain ignored or untracked files, generated output, user-created files, logs, artifacts, nested repositories, mount points or other non-Git data. Matching the directory's root identity and a manifest digest does not by itself prove that every descendant is disposable.

**Required correction:**
1. Define a content inventory/manifest contract for each resource kind, including ownership and disposition of every managed content class.
2. For execution directories, either prove that all contents are Runner-managed and covered by a durable inventory, or restrict deletion to an explicitly enumerated safe subset and retain the directory when unknown content exists.
3. Specify handling of ignored/untracked files, nested repositories, external artifacts, mount/bind-mount or volume mount points, hard links and user-added content.
4. Make “unknown descendant/content” a hard refusal, not merely a Git-specific check.

This is a data-loss blocker, not a cosmetic completeness issue.

### F-3 — P2: `already_absent_verified` can be confused with an idempotent replay

**Locations:** §5.4 and §7.

The receipt allows `already_absent_verified`, but does not distinguish:
- a replay after this authorization previously began/completed cleanup and a durable journal proves the result; from
- a target that was already absent before this authorization was consumed, or disappeared unexpectedly.

Without that distinction, an absent path could be reported as successful cleanup without proving that this authorization acted on the exact resource generation or that the absence is an expected result.

**Required correction:** permit `already_absent_verified` only when a durable Runner journal/tombstone links the same authorization ID and resource generation to a previously persisted cleanup intent (or completed operation). Otherwise return an identity/state refusal or reconciliation-required result. Specify how parent identity and resource-generation tombstones are verified.

### F-4 — P2: Quarantine is required but its semantics are undefined

**Locations:** §§6, 7 and 12.

The proposal says path/manifest mismatches are “Quarantined”, but does not say whether quarantine is only a logical state/hold or a physical rename/move. A physical move changes filesystem identity and can itself race with active processes, mounts, references or recovery.

**Required correction:** define quarantine as a logical non-reusable, non-cleanable state by default. Any physical isolation/move must be a separate operation with its own authorization, identity checks and recovery contract. Do not let “quarantine” silently become a filesystem mutation.

### F-5 — P2: Human approval wording conflicts with fail-closed semantics

**Locations:** §13 decision 4 and §4.1 items 6/10.

The recommendation says human approval is mandatory for “dirty/unknown/held state”, while the invariant says unknown evidence blocks deletion. A human approval cannot turn missing process, identity, evidence or filesystem proof into positive evidence. “Held” also represents an active restriction, not necessarily an approval request that can be overridden.

**Required correction:** distinguish:
- resolvable business holds, which may be released only by the authorized business owner under an audited policy;
- dirty-work decisions, which require explicit preservation/export or human resolution before a new eligibility evaluation;
- safety unknowns (identity, process emptiness, fencing, filesystem identity, durable journal), which remain non-overridable and deny cleanup.

Human approval must not be a generic override bit.

### F-6 — P2: The state machine omits explicit cancellation and concurrency transitions

**Locations:** §4.2, §5.5 and §7.

The state list includes `Held`, `Revoked`, `Refused` and `CleanupFailed`, but the transition graph does not define when a hold/revoke can move an authorization from Authorized, Dispatched, Validating or Cleaning, nor how concurrent candidate/authorization requests for the same resource generation are serialized.

**Required correction:** define allowed transitions and a per-resource-generation exclusive cleanup claim/fencing rule. Explicitly state the last point at which revoke/hold prevents destructive start, and prohibit two live authorizations from cleaning the same resource generation.

## 3. Cross-document consistency

1. The role split agrees with DEV-TASK-013: AI-PM owns business decisions, SEM relays execution/release facts, Runner enforces host-local safety.
2. The separate lifecycles for process release and Workspace cleanup agree with DEV-TASK-013 and the Windows Runner PR #12 retention correction.
3. Both proposals preserve one execution slot per Computer and reject fixed TTL / emergency deletion.
4. DEV-TASK-013 remains In Review. Its resource identity, Worktree handoff and content-preservation choices are proposals, not ratified runtime contracts; DEV-TASK-014 must not silently treat them as approved.
5. The Task Register includes DEV-TASK-014, but the current `docs/dev/tasks/STATUS-BOARD.md` omits it from the In Review table. This is a governance/read-model synchronization defect and should be corrected.

## 4. Owner decisions still required

The seven decisions in DEV-TASK-014 remain genuine Owner decisions. This review does not resolve them. In particular, token representation and transport may remain options during design, but the consumption/revocation linearization semantics in F-1 must be made deterministic before protocol freeze. Resource-class scope should remain limited to the two proposed classes only if F-2 is closed for both.

## 5. Required remediation order

1. Resolve F-1 authorization consumption/revocation ordering and state transitions.
2. Resolve F-2 resource-content inventory and preservation rules.
3. Resolve F-3 idempotent absence proof.
4. Define logical quarantine and non-overridable safety unknowns (F-4/F-5).
5. Define exclusive per-resource cleanup claim and complete transition graph (F-6).
6. Reconcile STATUS-BOARD and then request a second independent review against the updated design blob.

## 6. Final verdict

**CHANGES_REQUIRED.** The architecture direction is accepted as a sound proposal direction, but this V1 is not ready for protocol freeze or implementation. No code or runtime behavior was changed by this review.