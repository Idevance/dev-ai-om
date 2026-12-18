# DEV-REVIEW-068-V0.5 — R1/R2 Targeted Revision Verification

- Date: 2026-12-18
- Parent: DEV-TASK-068; related results: [DEV-REVIEW-068-V0.5-IND](DEV-REVIEW-068-V0.5-independent-review-result-2026-12-18.md), [C1–C7/C8 amendment verification](DEV-REVIEW-068-V0.5-amendment-verification-2026-12-18.md)
- Authorization: Owner-directed R1/R2 targeted revision dispatch (2026-12-18) — precision fixes only to the applied C1/C6 amendment text; WP-0 documentation-only in Idevance/dev-ai-om
- Amended target: `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md`
- Blob before: `0a93f3803bec864a609d535bc8a840ae593cd6af` (post-C1–C7 amendment state)
- Blob after: `7e1c50e0ebb5f492ee00f7a584f7dde4ace30a31` (R1/R2 revision, verified via `git rev-parse main:<path>` at commit `60f5403`)
- Source baseline unchanged: `Idevance/congition@ade66d5584856921bcddedcc451f46615bea211a`; no congition change.
- CUT Protocol V1: untouched.

## R1 checklist — single-Writer ownership-token semantics (§2.1, §6; review condition C1 / finding V5-01 as applied)

| # | Required semantics | Where applied | Verification |
|---|---|---|---|
| R1-1 | Genuine OS-managed exclusive resource; lock-file existence alone never decides ownership | §2.1 bullet 1; §6 ¶1 | ✅ Token = "genuine operating-system-managed exclusive resource (e.g., exclusive OS-level file lock held open by the Writer process)"; "observing that a lock file exists is not ownership verification"; §6: "not a lock-file existence flag" |
| R1-2 | Ownership handle held for the Writer's lifetime | §2.1 bullet 1 | ✅ "remains held for the Writer's entire lifetime" |
| R1-3 | Handle never released while the Writer could still execute write side effects | §2.1 bullet 2 | ✅ "must not be released at any moment when the Writer could still execute a write side effect"; normal release only by process death or shutdown after side-effect capability irreversibly ceased |
| R1-4 | Unexpected handle loss ⇒ immediate loss of execution qualification | §2.1 bullet 2 | ✅ "immediately loses execution qualification: it must stop initiating further mutations, and every subsequent side-effect attempt fails closed" |
| R1-5 | Every write side-effect entry point checks current ownership; fail closed when unverifiable | §2.1 bullet 3; §6 ¶1 | ✅ All four boundaries (filesystem mutation, journal append, Git operation, terminal-state persistence) re-verify the currently valid handle; "when current ownership cannot be confirmed, the boundary fails closed" |
| R1-6 | New Writer acquisition ⇒ old Writer lost write qualification; never unconditionally described as old-process termination | §2.1 bullet 4; §6 ¶1 | ✅ "proves only that the previous Writer has lost write qualification"; superseded Writer's boundaries fail closed "whether or not its process has exited"; "Supersession … is not, by itself, proof that the previous Writer process terminated" |
| R1-7 | "Process termination" claimed only when independently proven | §2.1 bullet 4 | ✅ "may be stated only when termination is independently proven (for example, the supervisor observing process exit)" |
| R1-8 | Writer identity bound to the currently valid handle; PID/journal identity strings insufficient | §2.1 bullet 3; §12(19) | ✅ "Writer identity is bound to the currently valid ownership handle"; "A PID or a historical identity string recorded in the journal is never, by itself, evidence that ownership is still valid" |
| R1-9 | No cross-host lock, distributed lock, fencing, Writer election or automatic takeover | §2.1 bullet 5; §2.2 unchanged | ✅ Host-local OS resource only; §2.2 exclusion list re-anchored, not weakened |
| R1-closure | Acquisition/holding/loss/release/side-effect-check form one consistent loop | §2.1 bullets 1–5 + §6 ¶1 + §12(19) | ✅ Superseded-but-live Writer cannot pass boundary ownership checks (R1-5) — this is what makes acquisition-by-new-Writer equivalent to loss-of-qualification (R1-6) without assuming termination; the earlier "acquiring the ownership token is that proof [of no longer active]" over-claim and "stale process identity" wording were removed |

## R2 checklist — recovery pre-image semantics (§8; review condition C6 / finding V5-06 as applied)

| # | Required semantics | Where applied | Verification |
|---|---|---|---|
| R2-1 | Path exists in synchronization base: read base Git blob → verify blob digest → use as pre-image | §8 branch 1 | ✅ "the pre-image is that base tree's Git blob for the path … verifies its content digest against the journaled precondition, and only then uses it" |
| R2-2 | Path absent in synchronization base: base-absence is the legitimate pre-image; no read from a nonexistent blob | §8 branch 2 | ✅ "the absence of the path at the base is the legitimate pre-image … must not read content from a nonexistent blob and must not treat base absence as a verification failure" |
| R2-3 | Current state verified against expected pre-image / recorded recovery preconditions before any recovery action | §8 closing ¶ | ✅ "Before any recovery action executes, the Writer must verify that the current state matches the expected pre-image and the operation's recorded recovery preconditions" |
| R2-4 | Mismatch / unprovable / ambiguous ⇒ recovery_blocked | §8 closing ¶ | ✅ "does not match the expectation, cannot be proven to match, or is ambiguous enters recovery_blocked" |
| R2-5 | No guessing, silent overwrite, automatic version substitution or history rewrite; no unqualified checkout/reset; no pre-image inferred from the working tree | §8 closing ¶ | ✅ All four prohibitions restated verbatim in force |
| R2-consistency | create / replace-edit / delete / move recovery semantics mutually consistent; intra-CUT pre-image source defined | §8 per-kind ¶ | ✅ create = base path-absence; replace/edit = base blob (existence branch); delete = original content proven from base blob; move = source pre-image by the same existence/absence rule + journaled destination evidence; intra-CUT preconditions use the journal's recorded post-image of the earlier operation, digest-verified the same way. Aligned with §6 per-kind idempotency predicates (no contradiction: §6 decides executed/not-executed; §8 sources and verifies the pre-image) |
| R2-conformance | §12(21) updated to both-branch semantics + pre-action state verification | §12(21) | ✅ "digest-verified synchronization-base blob as pre-image where the path exists at the base and uses recorded base-absence as the legitimate pre-image where it does not; the current state is verified … before any recovery action" |

## Scope and compatibility check

- No Owner-confirmed V1 scope decision changed: single directory/repository per product, one sequential Writer, Git-only cross-network sync, passive-clone non-Writer, fail-closed divergence, accepted-CUT immutability, journal/restart recovery, push/acceptance separation, no-HA — all unchanged.
- No product topology redesign and no V1 scope expansion: no distributed mechanism introduced (R1 explicitly host-local; §2.2 untouched in substance).
- No conflict with CUT Protocol V1: §8 lifecycle/idempotency/outcome semantics unchanged; only recovery pre-image sourcing made precise.
- No conflict with architecture baseline IV-COG-REWRITE-001: §16 V1 operating-model note unaffected; §16.1.7 residue-cleanup rule untouched.
- No source code, tests, database/schema, API/MCP, deployment, wire freeze, implementation PR or merge performed.
- The earlier wording "on one host, acquiring the ownership token is that proof" (termination proof) is removed everywhere; §12(19) no longer says "confirmed no longer active".

## Independence caveat

This check was performed by the same agent that applied the Owner-directed R1/R2 revision (fixer-side verification). It is **not an independent review** and must not be cited as one; a new independent re-review of the amended candidate is requested. This record does not accept the candidate, authorize implementation, or close DEV-TASK-068.

## Post-revision status

- Candidate V0.5 remains **DRAFT / pending independent re-review and Owner acceptance**; DEV-TASK-068 remains **In Review**.
- No distributed requirement reintroduced; §2.2 exclusions and §11 open-decision closing paragraph unchanged in substance.
- CUT Protocol V1 remains Proposed; no wire semantics touched.
