# DEV-REVIEW-068-V0.5 — Independent Design Review Request

- Review ID: DEV-REVIEW-068-V0.5-IND
- Parent Task: DEV-TASK-068
- Exact target: docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md
- Owner decision: docs/dev/tasks/DEV-TASK-068-V0.5-owner-scope-amendment-2026-12-18.md
- Status: UPDATED FOR OWNER-DIRECTED SIMPLIFIED R1 — independent re-reviewer not yet assigned
- Source baseline: Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a

> Revision history of the review target since this request was first issued: the first independent review (DEV-REVIEW-068-V0.5-IND, PASS WITH CONDITIONS, blob `02c2e0b1aa3477edc25506b851b0a841dbaca43e`) led to Owner-authorized conditions C1–C7 applied in place (blob `0a93f3803bec864a609d535bc8a840ae593cd6af`) and the C8 architecture-baseline note; the Owner then directed the R1/R2 targeted precision revision (blob `7e1c50e0ebb5f492ee00f7a584f7dde4ace30a31`, commit `60f5403`); a further Owner-directed follow-up closed the R1 operation-guard/check-use gap and R2 move two-path pre-image/post-image gap (blob `c6cdd06a4551d3375507cb7cb4fa75bf9b5a5704`, candidate commit `625b3cfb7ca4e94bbbab82b41f97c9c15b83f77f`). A subsequent Owner-directed R1 precision amendment defines the controller-generated durable `WriterQuiesced` terminal journal record, its binding fields, write-before-release ordering, replacement validation and the distinct unexpected-handle-loss rule (prior blob `6a3848e66b44ac17bcbc4c4048c1a73f04c90cd7`, candidate commit `e664c4e7bb4a1bd0a5f03966b38e69681429d065`; current simplified blob `9540faf26009915649afd211cd3061dc45baf76d`). The latest fixer-side verification is archived at `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-quiescence-proof-verification-2026-12-18.md` (verification blob `f088050ec8ebae9af9dbb3f2c78d215aab39553a`). The next independent review must target the exact current blob `9540faf26009915649afd211cd3061dc45baf76d` and verify the amended sections; all fixer-side amendment/revision verification records are claims to check, not independent evidence.

## 1. Independence and exact-target rule

The reviewer must not be the V0.5 candidate author. Review the exact V0.5 candidate, not V0.4 or a later unreviewed revision. The author self-review is a checklist only, not independent evidence.

## 2. Mandatory reading order

Follow central Idevance/dev-ai-om/AGENTS.md and Cognition Loading Policy. Read evidence before candidate:
1. V0.3 independent review result and its C1–C4 / V3-05 / V3-06 conditions.
2. V0.3 and V0.4 candidates and their author reviews.
3. V0.4 independent-review request and V4-01…V4-07 risk register.
4. RoomKit Filesystem V1 Task 00–05 audit/taskbooks and exact source evidence.
5. Exact source baseline congition@ade66d5584856921bcddedcc451f46615bea211a.
6. Central Cognition architecture, KB V1, PC V1 candidate, ProjC governance baseline and CUT Protocol V1.
7. DEV-TASK-068 and the Owner V0.5 scope amendment.
8. All fixer-side amendment/revision verification records, including the R1/R2 follow-up and R1 orderly-quiescence-proof verification records (claims to check, not independent evidence).
9. Exact V0.5 candidate blob `9540faf26009915649afd211cd3061dc45baf76d` and author self-review.

Record exact revisions read. Disclose unavailable evidence and reduce the verdict accordingly.

## 3. Owner-confirmed V1 operating model

The Owner confirmed that each product has one independent directory/workspace and that same-product concurrent writing is not a V1 problem to solve.

V0.5 therefore specifies:
- one independent canonical directory and Git repository per product (KB, PC, ProjC);
- one designated Cognition service Writer per product;
- sequential/FIFO processing within that product;
- no same-product concurrent Writer, distributed Writer election, cross-host fencing, automatic host failover or distributed Git lock in V1;
- no cross-network filesystem/directory access or shared worktree/index;
- Git-only cross-network content/history synchronization;
- passive clones are not authorized Writers.

Distinguish Owner-confirmed scope from detailed V0.5 design requirements. Do not reintroduce distributed concurrency as an implicit acceptance criterion.

## 4. Mandatory review questions

### A. Product isolation and Writer scope
1. Does each product unambiguously own one canonical directory and independent Git repository?
2. Is one designated sequential Writer per product sufficient and consistently expressed?
3. Are same-product concurrent writes excluded without accidentally excluding independent operation of different products?
4. Does ProjC correctly use one product Writer rather than introducing per-Project concurrent Writer lanes?

### B. Cross-network Git boundary
1. Is direct cross-network directory/filesystem access prohibited?
2. Are local clones independent and passive unless explicitly designated as the sole Writer?
3. Is Git the only cross-network content/history synchronization mechanism?
4. Are shared worktrees, Git metadata and indexes prohibited?

### C. Local journal and recovery
1. Is journal intent durable before every filesystem side effect?
2. Are operation IDs, ordering and exact pre/postcondition predicates sufficient for same-host restart recovery?
3. Does ambiguous or torn journal state fail closed?
4. Is the lack of automatic cross-host recovery stated clearly and consistently?
5. Is the journal operational metadata rather than canonical content authority?

### D. Git evidence and acceptance
1. Are actual diff paths and staged paths restricted to the CUT manifest?
2. Are staged blob/tree digests verified against operation completion evidence?
3. Is one coherent commit verified before accepted terminal state?
4. Is request idempotency and ambiguous commit recovery bounded?
5. Does Push remain separate from acceptance, and is the sole-host loss limitation disclosed?

### E. Domain authority and CUT correction
1. Are KB, PC and ProjC authorities kept independent?
2. Is PC's human-protected decision/publication boundary preserved?
3. Is an accepted CUT corrected only by a new CUT, without rewriting old accepted history?
4. Does V0.5 avoid changing CUT Protocol V1 wire semantics?

### F. Failure handling and operational limitations
1. Does remote divergence stop unsafe writes and prohibit automatic force-push/reset/rebase/merge?
2. Are external working-tree edits detected and not silently adopted?
3. Is backup/restore for the sole Writer host an explicit open operational decision?
4. Are deferred multi-writer/HA capabilities clearly future work rather than V1 blockers?

### G. Owner-directed simplified R1 and retained R2
1. **R1 — simple single-Writer lock:** Is there exactly one OS-managed exclusive lock per product directory, held for the Writer process lifetime? Does a second Writer fail to acquire it and refuse to write? Does orderly shutdown stop accepting requests, wait for the current operation and required journal completion evidence to become durable, then release the lock? After process crash, does the OS release the lock and must the replacement acquire it before journal recovery? If a running Writer unexpectedly loses lock ownership, does it stop and exit before recovery can proceed? Does the design avoid adding a separate shutdown record, finalization guard, Writer generation, completion watermark or distributed coordination?
2. **R2 — move two-path recovery:** Does move require source-present with expected digest and destination-absent as its exact before-state, and source-absent plus destination-present with expected digest as its exact after-state? Are destinations already present in the synchronization base or created by an earlier operation in the same CUT rejected rather than overwritten? Do all other source/destination pairs enter recovery_blocked? Is this consistent with IV-COG-REWRITE-001 §16.1.2–§16.1.3?

## 5. Required findings and verdict

Use PASS, PASS WITH CONDITIONS, REVISE or REJECT. For every finding include severity, exact section, evidence, impact, disposition and required action. Include exact materials/revisions read, source verification and limitations, conformance/fault-injection tests required before implementation, Owner decisions still open and any inconsistency preventing implementation design sign-off.

## 6. Scope and authorization

Independent design review only. Do not modify Idevance/congition source/tests; select a database/schema/migration; implement API/MCP/deployment; freeze or promote CUT Protocol V1; create implementation PRs or merge; or mark DEV-TASK-068 Completed.

V0.5 remains DRAFT until independent review and Owner acceptance. This request does not authorize source implementation.
