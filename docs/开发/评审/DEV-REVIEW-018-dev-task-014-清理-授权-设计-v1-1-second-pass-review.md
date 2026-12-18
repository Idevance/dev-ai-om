# DEV-REVIEW-018 — DEV-TASK-014 Cleanup Authorization Design V1.1 Second-Pass Review

- Date: 2026-12-12
- Review type: Adversarial second-pass architecture / data-safety review
- Target: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.1.md`
- Reviewed blob: `603866e8486b5463762c51a106b77b28fda967bc`
- Prior review: DEV-REVIEW-017, verdict CHANGES_REQUIRED, target V1 blob `f199f84fd4805e16a9b28b253fb5e486e572e8ac`
- Verdict: **CHANGES_REQUIRED**
- Independence note: This is a fresh adversarial second-pass review by the same coordinating assistant, not an external or separately staffed independent review. It must not be represented as independent reviewer sign-off.
- Scope: V1.1 remediation adequacy, concurrency, content preservation, filesystem race safety, recovery and governance consistency
- Not performed: implementation, tests, runtime/host operations, protocol freeze, physical cleanup, merge, release or deployment

## 1. Executive assessment

V1.1 materially improves the V1 proposal and directly addresses the six findings in DEV-REVIEW-017:

- F-1 now selects issuer-authoritative atomic consume, defines the Prepared/Consumed/CleaningIntent order, bounds the post-consume permit and specifies same-Prepared-record recovery.
- F-2 introduces generation-bound descendant inventories for both resource kinds and makes unknown/inaccessible/changing content a hard refusal.
- F-3 ties `already_absent_verified` to a same-authorization, same-generation durable intent/tombstone.
- F-4 makes quarantine logical-only by default.
- F-5 separates releasable business holds, preservation decisions and non-overridable safety unknowns.
- F-6 introduces per-generation exclusivity, fencing and explicit transitions.

These are substantive corrections. However, the new inventory contract still does not establish that the inventoried tree remains immutable between validation and deletion, and its hard-link requirement does not define how aliases outside the resource tree are detected or excluded. Those are data-loss blockers. The issuance/claim model also needs a more precise global reservation rule before implementation.

## 2. Findings

### F-7 — P1: Descendant inventory is not protected against concurrent mutation through destructive execution

**Locations:** V1.1 amendments §B items 3–5; §A.2 steps 2, 5–6; §F; acceptance test 27.

V1.1 correctly requires a complete manifest, detects a changing tree during inventory, and calls for a final identity/content revalidation using handle-/descriptor-relative operations. These requirements do not by themselves prevent a writer from creating, replacing, extending or modifying descendants after the final scan and before or during recursive deletion.

The local exclusive cleanup claim excludes another cleanup claimant; it does not establish exclusive write ownership of the filesystem tree. Positive process-containment emptiness also proves only the relevant contained process set is empty, not that no unrelated host process, user session, service, open handle or external actor can mutate the directory.

A race can therefore occur after the manifest is accepted: a new file or replacement entry may appear, or an existing file's content may change, and the deletion walk may remove content that was never covered by the accepted manifest. Handle-relative unlinking prevents some path substitution attacks but is not equivalent to a tree-wide immutable snapshot or write exclusion.

**Required correction:**
1. Define how Runner obtains and maintains exclusive mutation control over the complete resource tree from final manifest validation through the last destructive operation.
2. Specify behavior for outstanding writable handles, unrelated host processes, user sessions and external services that can mutate descendants.
3. Define a platform-specific mechanism or capability contract (for example, enforceable write exclusion plus per-entry identity/content revalidation); if the platform cannot prove the required exclusion, refuse whole-resource deletion.
4. Ensure newly created, replaced or changed descendants are detected before they can be deleted; a scan-then-delete loop without a mutation barrier is insufficient.
5. Add fault-injection/concurrency scenarios that continuously create, rename, replace and modify descendants during the validation-to-delete window on both Windows and Linux.

This is P1 because the protocol's central promise is that every deleted descendant has an approved disposition. A stale manifest cannot establish that promise.

### F-8 — P1: Hard-link aliases outside the resource tree are not safely accounted for

**Locations:** V1.1 amendment §B manifest fields and rules 3–5; acceptance test 27; §9 capability matrix.

V1.1 requires the manifest to enumerate hard links and says hard-link aliases must not be traversed or removed as part of ordinary deletion. It does not define a verifiable test for whether a file object has names outside the resource root, how such aliases are enumerated, or what to do when the platform can report a link count but cannot enumerate all names.

Deleting a directory entry that is one hard link normally removes that name, not necessarily the underlying file object. That may be safe for external data, but the protocol cannot assume this without proving the exact operation semantics and accounting for aliases, shared content, parent identity and any policy that treats the file as externally referenced. Conversely, a recursive deletion routine that follows or otherwise mishandles an alias could affect data outside the authorized resource.

**Required correction:**
1. Define hard-link handling separately for Windows and Linux, including what evidence proves whether an object has aliases outside the resource boundary.
2. Where complete alias enumeration cannot be proven, use a conservative refusal/retain rule (for example, reject unexpected link counts or unsupported filesystem semantics); do not treat a root-only scan as complete.
3. Explicitly define that cleanup removes only directory entries inside the authorized resource and never attempts to delete a shared underlying object through an external name.
4. Include hard-link alias fixtures with one in-tree name and one or more out-of-tree names, including concurrent alias creation where supported.
5. State the supported filesystem/capability envelope; unsupported filesystems or object types must fail closed.

This is P1 because the manifest claims complete descendant ownership/disposition but does not yet prove the boundary for aliased file objects.

### F-9 — P2: “At most one live authorization/claim” is not fully specified at issuance and claim lifecycle

**Locations:** V1.1 amendments §A.1, §F and §F transition rules 1–3.

The design says there is at most one live cleanup authorization/claim per resource generation, AI-PM serializes authorization issuance and atomic consume, and the consume transaction checks that no other authorization is consumed or active. It does not define the exact reservation operation that prevents two distinct authorizations from being issued and remaining live for the same generation, nor the lifecycle by which a claim becomes active, expires, is released after a pre-consume refusal, or is recovered after Runner loss.

Atomic consume guarantees at most one successful consume if implemented correctly, but it does not by itself satisfy the stronger “one live authorization/claim” invariant. Multiple live authorizations can complicate revocation, operator visibility, retry and stale claimant handling.

**Required correction:**
1. Define an atomic per-resource-generation authorization reservation at issuance (or explicitly weaken the invariant to “at most one consumable/consumed authorization” and explain why multiple outstanding issued records are safe).
2. Define claim acquisition, owner identity, lease/expiry or durable ownership, renewal if any, release on pre-consume refusal, and recovery after Runner restart/loss.
3. Define how stale reservations and authorizations are invalidated before a replacement can be issued.
4. Add tests for two concurrent issuance requests, Runner loss before consume, expired reservation, stale claimant recovery and duplicate consume from a different prepared digest.

This is P2: it is a protocol determinism/concurrency gap, but the issuer-side atomic consume direction is sound.

## 3. Reassessment of DEV-REVIEW-017 findings

| Prior finding | Second-pass assessment |
|---|---|
| F-1 Atomic consume/revoke ordering | **Substantially addressed.** Issuer-side consume is the global linearization point; the bounded post-consume permit and recovery rules are explicit. F-7 is a separate local filesystem mutation race, not a reopening of the issuer linearization choice. |
| F-2 Complete content inventory | **Partially addressed; remains open.** The manifest scope is materially stronger, but F-7 and F-8 prevent treating inventory completeness/preservation as closed. |
| F-3 Already-absent proof | **Addressed in design.** Same authorization/resource/generation and durable CleaningIntent/tombstone are required. |
| F-4 Quarantine semantics | **Addressed in design.** Logical-only by default; physical isolation requires a separate operation. |
| F-5 Human approval boundary | **Addressed in design.** Business holds and preservation decisions are distinct from non-overridable safety unknowns. |
| F-6 Exclusive claim/state transitions | **Partially addressed; remains open.** State transitions and fencing are improved, but F-9 leaves issuance reservation and claim lifecycle underspecified. |

## 4. Cross-document and governance check

- DEV-TASK-014 remains In Review and design/documentation-only.
- The Task Register includes DEV-TASK-014.
- STATUS-BOARD includes DEV-TASK-014 in the In Review table.
- The result archive records V1.1 and the prior DEV-REVIEW-017 remediation.
- DEV-TASK-013 remains In Review; its lifecycle proposals are not ratified runtime contracts.
- No implementation, protocol freeze, physical cleanup, merge, release or deployment is authorized.

## 5. Required remediation order

1. Resolve F-7 by defining enforceable mutation exclusion and race-safe deletion semantics for each supported platform.
2. Resolve F-8 by defining hard-link boundary evidence and conservative unsupported-filesystem behavior.
3. Resolve F-9 by specifying the atomic issuance reservation and claim lifecycle, or explicitly narrowing the invariant.
4. Add acceptance/fault-injection scenarios for the new findings.
5. Publish a new design revision and request a genuinely separate reviewer for independent sign-off.

## 6. Final verdict

**CHANGES_REQUIRED.** V1.1 is a substantial improvement and closes several important ambiguities from V1, but it is not yet safe to freeze or implement. F-7 and F-8 are P1 data-preservation blockers; F-9 is a P2 concurrency/protocol gap.

No code, tests, runtime behavior, host operation, protocol, physical cleanup, merge, release or deployment was changed/performed by this review. A genuinely independent review remains outstanding.
