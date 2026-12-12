# DEV-REVIEW-021 — DEV-TASK-014 V1.3 Direct-Access Design Verification

- Date: 2026-12-12
- Review type: Direct-access coordinating review of design remediation
- Reviewer qualification: Coordinating assistant; **not independent sign-off**.
- Target: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md`
- Exact reviewed blob: `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`
- Prior report: DEV-REVIEW-020, V1.2 direct-access review, CHANGES_REQUIRED
- Verdict: **PASS — bounded design-text remediation only**
- Scope: F-10/F-11 closure; interactions with inherited F-1…F-9; post-consume recovery, resource-generation lineage, hard-link deletion accounting, acceptance scenarios 48–55.
- Not performed: implementation, tests, host/runtime operations, platform capability validation, protocol freeze, physical cleanup, merge, release or deployment.

## 1. Executive assessment

V1.3 addresses both DEV-REVIEW-020 findings with deterministic normative rules:

- F-10 now distinguishes a consumed authorization that is durably proven to have made no destructive namespace/content mutation from one that has begun destructive mutation. It terminalizes the old reservation, permits same-generation replacement only after complete no-mutation and boundary-restoration proof plus fresh eligibility, and requires a strictly newer resource generation with immutable lineage after partial mutation.
- F-11 now defines deterministic per-object unlink ordering, expected remaining-name/link-count accounting, durable per-entry intent/completion records, and exact crash recovery before/after unlink.

The review found no remaining P1/P2 design-text defect in the bounded F-10/F-11 remediation or a contradiction with the inherited authorization and claim model. This PASS is limited to the written design contract. It does not establish that Windows/Linux Runner implementations can enforce the required boundary, nor does it approve the protocol for freeze or implementation.

## 2. F-10 closure

**Status: CLOSED at design-text level.**

Verified in §O:

1. `ConsumedAbortedNoMutation` is distinct from `CleanupFailedPartial` and `Cleaned`; a consumed authorization is never reused.
2. Same-generation replacement requires a durable abort receipt, proof of no destructive namespace/content mutation, unchanged manifest/root/parent/filesystem identity, restored eligible access boundary, closed local claim and fresh AI-PM eligibility.
3. Partial mutation permanently closes the old generation to new authorization. A new generation must be strictly greater, have a regenerated manifest and current identities, retain immutable lineage to the prior generation/receipt, and pass fresh eligibility.
4. AI-PM's transaction prevents old authorization IDs, consume receipts, Prepared digests and fencing generations from being rebound.
5. Uncertain crash/recovery state remains `NeedsReconciliation`; generation increment alone cannot clear unknown content.

Scenarios 48–51 cover pre-delete abort, denial of unsupported same-generation replacement, generation transition after partial deletion, and refusal when remaining content/identity/journal evidence is uncertain.

## 3. F-11 closure

**Status: CLOSED at design-text level.**

Verified in §P:

1. The Prepared manifest records stable object identity, all in-resource names, parent identities, initial link count and deterministic unlink order.
2. Each unlink verifies identity/parent and expected-before count, persists `UnlinkIntent`, removes exactly one directory entry, verifies exact absence and a one-count decrement, then persists `UnlinkCompleted` and updates expected remaining names/count.
3. Unexpected count deltas, aliases, identity changes, missing names or parent substitution stop cleanup and require reconciliation.
4. Crash recovery distinguishes unlink-not-performed from unlink-performed-but-not-journaled using the exact intent, target name, remaining names, object identity and expected-before/after count. Ambiguous state never continues.

Scenarios 52–55 cover multiple in-tree names, crashes before and after unlink, and unexplained link-count changes.

## 4. Inherited finding closure

| Finding | Current design-text assessment |
|---|---|
| F-1 Atomic consume/revocation | Closed: issuer-authoritative consume, bounded permit and same-claimant recovery remain consistent. |
| F-2 Content inventory/preservation | Addressed normatively; actual completeness remains conditional on platform capability and resource-class evidence. |
| F-3 Already-absent proof | Closed: same authorization/generation and durable intent/tombstone required. |
| F-4 Quarantine | Closed: logical-only by default. |
| F-5 Human decision boundary | Closed: business/preservation decisions cannot override safety unknowns. |
| F-6 Claims/state/recovery | Closed at design-text level after O's terminalization and generation-safe replacement rules. |
| F-7 Mutation exclusion | Addressed normatively; no concrete Runner/platform implementation evidence was tested. |
| F-8 Hard-link boundary | Closed at design-text level after P's per-unlink count ledger and crash recovery. |
| F-9 Issuance reservation/claim | Closed at design-text level; O clarifies terminal reservation and replacement-generation serialization. |
| F-10 Post-consume failure/re-generation | Closed by §O. |
| F-11 Hard-link unlink accounting | Closed by §P. |

## 5. Remaining gates and limitations

The following remain outside this bounded design-text PASS:

- Seven Owner decisions in §13 remain open.
- DEV-TASK-013 lifecycle and identity decisions remain separate, unratified dependencies.
- Windows/Linux supported OS and filesystem versions have not been established by implementation evidence.
- No current Runner is claimed to enforce per-resource access isolation, handle/descriptor non-escape, mutation freeze, descriptor-relative deletion or hard-link accounting.
- Platform-specific security review and exact-head fault-injection tests remain required before implementation acceptance.
- The independent security review required by the implementation gate remains separate from this coordinating design review.

No code, tests, API/database changes, runtime/host operations, protocol freeze, physical cleanup, merge, release or deployment was performed.

## 6. Final verdict

**PASS — bounded design-text remediation only.** V1.3 closes DEV-REVIEW-020 F-10 and F-11 in the written protocol proposal, and no new P1/P2 design-text finding was identified in the reviewed scope.

This is a direct-access coordinating review, **not independent sign-off**. DEV-TASK-014 remains In Review. The design is not frozen; implementation and physical cleanup remain unauthorized.
