# DEV-REVIEW-068-V0.5 — Independent Design Review Request

- Review ID: DEV-REVIEW-068-V0.5-IND
- Parent Task: DEV-TASK-068
- Exact target: docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md
- Owner decision: docs/dev/tasks/DEV-TASK-068-V0.5-owner-scope-amendment-2026-12-18.md
- Status: REQUEST PACKAGE UPDATED FOR THE LATEST AMENDED CANDIDATE — independent re-reviewer not yet assigned
- Source baseline: Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a

> Revision history of the review target since this request was first issued: the first independent review (DEV-REVIEW-068-V0.5-IND, PASS WITH CONDITIONS, blob `02c2e0b1aa3477edc25506b851b0a841dbaca43e`) led to Owner-authorized conditions C1–C7 applied in place (blob `0a93f3803bec864a609d535bc8a840ae593cd6af`) and the C8 architecture-baseline note; the Owner then directed the R1/R2 targeted precision revision (blob `7e1c50e0ebb5f492ee00f7a584f7dde4ace30a31`, commit `60f5403`); a further Owner-directed follow-up closed the R1 operation-guard/check-use gap and R2 move two-path pre-image/post-image gap (blob `c6cdd06a4551d3375507cb7cb4fa75bf9b5a5704`, candidate commit `625b3cfb7ca4e94bbbab82b41f97c9c15b83f77f`). A subsequent Owner-directed R1 precision amendment defines the controller-generated durable `WriterQuiesced` terminal journal record, its binding fields, write-before-release ordering, replacement validation and the distinct unexpected-handle-loss rule (current blob `6a3848e66b44ac17bcbc4c4048c1a73f04c90cd7`, candidate commit `e664c4e7bb4a1bd0a5f03966b38e69681429d065`). The latest fixer-side verification is archived at `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-quiescence-proof-verification-2026-12-18.md` (verification blob `f088050ec8ebae9af9dbb3f2c78d215aab39553a`). The next independent review must target the exact current blob `6a3848e66b44ac17bcbc4c4048c1a73f04c90cd7` and verify the amended sections; all fixer-side amendment/revision verification records are claims to check, not independent evidence.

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
9. Exact V0.5 candidate blob `6a3848e66b44ac17bcbc4c4048c1a73f04c90cd7` and author self-review.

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

### G. Post-review amendment verification (R1/R2 follow-up, mandatory for the re-review)
1. **R1 ownership guard and check/use closure (§2.1, §6, §12(19)):** Is the OS ownership handle encapsulated and unavailable for independent/early close? Does every side effect require an operation-scoped guard whose acquisition and in-flight registration are atomic with respect to shutdown? Does the guard pin the actual OS handle through the complete side-effect boundary and required immediate result/completion evidence? Does orderly shutdown close the guard gate, drain all in-flight guards and durable completion evidence, and only then release the handle? Is there any check/use window, premature release, unguarded side effect or handle-close path outside the controller? What happens if ownership is lost before guard acquisition or during an in-flight operation? Does the specification fail-stop the Writer, treat an unproven in-flight result as ambiguous, and block recovery until orderly quiescence or independently proven prior-process termination? Does new Writer acquisition avoid being treated as proof of process termination or in-flight-effect completion? Are PID/journal identity strings insufficient? Is any cross-host lock, distributed lock, fencing, election or automatic takeover introduced (there must be none)?
2. **R2 move two-path pre-image/post-image closure (§8, §12(21)):** Does move explicitly require the source to exist with the expected content digest and the destination to be absent at the move boundary? Is a destination already present in the synchronization base or created by an earlier operation in the same CUT rejected rather than overwritten? Are the only valid move before/after pairs respectively (source present with expected digest, destination absent) and (source absent, destination present with expected digest)? Do both paths' states derive from the synchronization base or exact earlier journal post-images, not vague destination evidence? Do both-present, both-absent, wrong digest, unexpected object type or any other pair enter recovery_blocked? Is this consistent with the architecture baseline's V1 rule that move never overwrites an existing destination and with §6 idempotency predicates?
3. **R1 orderly-quiescence proof (§2.1, §6, §12(19)):** Is `WriterQuiesced` generated only by the ownership controller after the guard gate is permanently closed, all in-flight guards and side-effect capabilities are drained, and all completion evidence is durable? Is it written while the genuine OS handle is still held, through a controller-only shutdown-finalization path, and made durable before handle release? Does it bind product/canonical-directory identity, journal identity, unique Writer generation, final durable journal sequence, final completed-operation sequence and completion watermark? Can a replacement validate that it is the intact terminal record for the prior Writer generation, with consistent sequence/watermark and no later journal record attributed to that prior generation? Are subsequent journal records permitted only under the replacement generation after it acquires the OS token and validates the prior proof? Is the record impossible to synthesize after unexpected handle loss? Do crash points before record durability, after durability but before release, and after release fail or recover exactly as specified? If the record is missing, torn, stale, mismatched, non-terminal or inconsistent, does recovery remain blocked until prior-process termination is independently proven? Does the text avoid treating PID, timeout, ordinary journal records or token reacquisition as quiescence proof?

## 5. Required findings and verdict

Use PASS, PASS WITH CONDITIONS, REVISE or REJECT. For every finding include severity, exact section, evidence, impact, disposition and required action. Include exact materials/revisions read, source verification and limitations, conformance/fault-injection tests required before implementation, Owner decisions still open and any inconsistency preventing implementation design sign-off.

## 6. Scope and authorization

Independent design review only. Do not modify Idevance/congition source/tests; select a database/schema/migration; implement API/MCP/deployment; freeze or promote CUT Protocol V1; create implementation PRs or merge; or mark DEV-TASK-068 Completed.

V0.5 remains DRAFT until independent review and Owner acceptance. This request does not authorize source implementation.
