# DEV-REVIEW-020 — DEV-TASK-014 V1.2 Direct-Access Adversarial Review

- Date: 2026-12-12
- Review type: Direct GitHub read-only architecture / authorization / filesystem-safety review
- Reviewer qualification: **Coordinating assistant review; not independent sign-off.** Per Owner direction, the repository was accessed directly without requesting a separate GitHub reviewer identity. This review must not be represented as an independent review.
- Target: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.2.md`
- Exact reviewed blob: `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`
- Inputs: DEV-REVIEW-017 (V1) and DEV-REVIEW-018 (V1.1 second pass)
- Verdict: **CHANGES_REQUIRED**
- Scope: V1.2 remediation adequacy, end-to-end authorization/claim/recovery lifecycle, mutation exclusion, hard-link accounting, Windows/Linux capability contract, acceptance scenarios 1–47.
- Not performed: implementation, tests, host/runtime operations, protocol freeze, physical cleanup, merge, release or deployment.

## 1. Executive assessment

V1.2 materially strengthens the proposal. It adds an enforceable-by-contract per-resource access boundary, write-admission closure, writer containment, writable-handle/descriptor non-escape, freeze-through-delete requirements, hard-link identity/link-count accounting, and atomic issuer-side issuance reservation. It also correctly states that no current Runner implementation is claimed to satisfy these capabilities and that unsupported configurations must retain/refuse.

The review confirms that the principal conceptual direction of DEV-REVIEW-018 F-7…F-9 has been addressed. However, the full lifecycle is not yet deterministic after a consumed authorization encounters a post-consume refusal or partial deletion. The reservation rules prohibit releasing a consumed reservation for another attempt, while also allowing a fresh authorization after reconciliation, without defining the exact generation transition and reservation terminalization that make both rules true. In addition, the hard-link deletion algorithm does not define how expected link counts evolve as in-resource names are unlinked.

These are protocol-contract gaps, not implementation observations. The design should not be frozen until they are resolved.

## 2. Findings

### F-10 — P2: Post-consume failure and fresh-authorization lifecycle is not closed

**Locations:** V1.2 §A.3; §F transition rules 4–6; §L.4–L.5; acceptance scenarios 24, 25, 32, 44 and 45.

The proposal correctly says:
- a consumed authorization cannot be replayed;
- a post-consume local safety failure or partial deletion requires reconciliation;
- a consumed reservation cannot be released for a new attempt; and
- after reconciliation, a fresh eligibility evaluation and new authorization may permit another destructive attempt, subject to a generation-safe decision.

It does not define the state transition that reconciles these statements. In particular, it does not specify:
1. whether a partially modified resource retains its original `resource_generation` or must be assigned a new generation;
2. how the consumed authorization/reservation becomes terminal without being treated as released/reusable;
3. how the next authorization binds to the remaining tree, new manifest digest, prior partial-deletion receipt and updated parent/filesystem identities;
4. how AI-PM atomically prevents the old consumed authorization/claim from being resumed while the new generation is authorized; and
5. whether a post-consume refusal before the first unlink follows the same generation transition as a partial deletion.

As written, an implementation must choose between leaving the reservation permanently held (blocking all future cleanup) or inventing a retirement/re-generation rule. An unsafe interpretation could accidentally reuse the old generation or manifest after partial deletion.

**Required correction:** define an explicit reconciliation state machine for both (a) consumed-but-no-destructive-operation-started and (b) partial deletion. Specify generation retention/increment rules, immutable linkage to the old authorization and journal, reservation terminalization, new manifest construction, and the atomic condition under which a new reservation/authorization may be issued. Add separate fault-injection scenarios for both cases.

### F-11 — P2: Hard-link count accounting during multi-name deletion is underspecified

**Locations:** V1.2 §K.2–K.4; §J.3; acceptance scenarios 38–40.

The design requires the observed in-resource name count to equal the filesystem-reported link count at final preflight and requires the count to be revalidated immediately before deletion. For a regular file with multiple hard-link names inside the same resource, each successful unlink naturally decreases the filesystem link count.

The contract does not define how the expected count is updated and journaled during the deletion walk. For example, a file object with three in-resource names begins with link count three. After the first in-resource name is removed, the remaining names should observe link count two. A literal comparison against the original manifest count would refuse valid continuation; silently accepting a lower count without an expected-decrement ledger could conceal an unexpected alias removal or mutation.

**Required correction:** define deterministic per-object deletion accounting: stable object identity, complete ordered/inventory set of names, expected remaining-name/link count before and after each unlink, durable journal update ordering, and refusal behavior for any count delta not explained by the Runner's own verified unlink. Add a crash/restart test between successive unlink operations.

## 3. F-1…F-9 closure matrix

| Finding | Assessment | Rationale |
|---|---|---|
| F-1 Atomic consume/revocation | **Closed at design level** | Issuer-side atomic consume is the single linearization point; Prepared digest, bounded permit and same-claimant recovery are specified. |
| F-2 Content inventory/preservation | **Substantially addressed; dependent closure** | Both resource classes have explicit descendant inventory/disposition requirements. Completeness still depends on F-7/F-8 capability enforcement and the new F-11 deletion accounting. |
| F-3 Already-absent proof | **Closed at design level** | Same authorization/resource generation and durable CleaningIntent/tombstone are required; unexpected absence is reconciliation, not success. |
| F-4 Quarantine | **Closed at design level** | Quarantine is explicitly logical-only; physical isolation is a separate authorized operation. |
| F-5 Human decision boundary | **Closed at design level** | Business holds/preservation decisions are separated from non-overridable safety unknowns. |
| F-6 Claims/state/recovery | **Partially closed** | Issuance reservation and claim lifecycle are materially improved; post-consume failure/re-generation remains open under F-10. |
| F-7 Mutation exclusion | **Addressed normatively; platform feasibility not demonstrated** | J.2–J.5 and scenario 47 define a conservative boundary and refusal envelope. No supported OS/filesystem/version matrix or implementation evidence establishes that current Runner sandboxes can enforce every requirement. |
| F-8 Hard-link boundary | **Partially closed** | Stable identity, link-count equality and external-alias refusal are defined. Per-unlink count evolution and crash recovery remain underspecified under F-11. |
| F-9 Atomic issuance reservation/claim | **Substantially closed; recovery dependency remains** | Unique issuer-side reservation and evidence-based release are specified. F-10 leaves the post-consume terminalization/re-generation path incomplete. |

## 4. Windows/Linux capability assessment

### Windows

The design's restrictive per-resource DACL, dedicated execution identity, positive Job Object containment emptiness, constrained handle inheritance/duplication, broker participation, volume/file identity, link-count evidence and handle-relative operations form a coherent *requirements envelope*. The critical refusal rule is correct: if external writable handles cannot be ruled out by the provisioning model, cleanup is unsupported.

However, the document does not yet name a supported Windows version/filesystem matrix or demonstrate that the proposed Runner execution model can enforce non-escape for all relevant handle duplication/broker paths. This is an implementation/security-evidence gate, not a claim that the current Runner satisfies it.

### Linux

The dedicated UID/resource boundary, cgroup containment, descriptor-relative traversal, device/inode/link-count evidence, mount-boundary rejection and explicit SCM_RIGHTS/non-escape requirement form a coherent *requirements envelope*. The document correctly warns that chmod/chown does not revoke pre-existing writable descriptors.

The exact sandbox/LSM/namespace/IPC controls and supported filesystem matrix remain implementation/security-evidence gates. If descriptor passing or external writable access cannot be excluded, the resource must remain ineligible.

### Overall platform conclusion

The design is appropriately fail-closed in principle, but implementation feasibility is **not demonstrated** for any concrete supported Runner configuration. Before implementation acceptance, a separate platform capability specification and exact-head tests must identify supported OS/filesystem versions and prove the access-boundary and handle/descriptor non-escape assumptions. This review did not run such tests.

## 5. Acceptance-scenario coverage

Scenarios 1–47 cover the principal authorization, replay, inventory, mutation, hard-link and reservation races. Add at least:

48. A consumed authorization is refused after consume but before the first unlink; reconciliation terminalizes its reservation and defines whether the resource generation changes before any replacement authorization.
49. Partial deletion is followed by reconciliation; the next authorization is bound to a new or explicitly retained generation, a regenerated remaining-tree manifest, prior receipt and parent identity, while the old authorization remains non-replayable.
50. A resource contains multiple in-tree hard-link names; after each unlink the expected link count is updated durably, and a crash between unlinks resumes only with the exact expected remaining count.
51. An unexpected link-count decrement/increment occurs during deletion; cleanup refuses and records reconciliation rather than accepting an unexplained count delta.

## 6. Governance and scope

DEV-REVIEW-019 correctly requested a genuinely separate reviewer and must remain a valid handoff artifact. The Owner's instruction to access GitHub directly removes the need to ask for a reviewer username; it does not change the reviewer-independence fact. This report is therefore a direct-access coordinating review, not independent sign-off.

No code, tests, runtime/host operations, API/database changes, protocol freeze, physical cleanup, merge, release or deployment was performed. DEV-TASK-014 remains **In Review · Authorized for design/documentation only**. V1.2 remains a proposal. The seven Owner decisions and DEV-TASK-013 dependencies remain open.

## 7. Final verdict

**CHANGES_REQUIRED.** V1.2 substantially improves the contract and addresses the main F-7…F-9 design direction, but F-10 and F-11 must be resolved before protocol freeze or implementation. This verdict is not an independent review result.
