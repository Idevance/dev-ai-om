# DEV-REVIEW-068-V0.5 — R1/R2 Follow-up Revision Verification

- Date: 2026-12-18
- Parent: DEV-TASK-068
- Authorization: Owner's "go" to close the two remaining documentation findings from the targeted review — WP-0 documentation-only in Idevance/dev-ai-om
- Candidate: `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md`
- Candidate blob before: `7e1c50e0ebb5f492ee00f7a584f7dde4ace30a31`
- Candidate blob after: `c6cdd06a4551d3375507cb7cb4fa75bf9b5a5704`
- Candidate revision commit: `625b3cfb7ca4e94bbbab82b41f97c9c15b83f77f`
- Prior R1/R2 fixer-side verification: [DEV-REVIEW-068-V0.5 R1/R2 revision verification](DEV-REVIEW-068-V0.5-r1-r2-revision-verification-2026-12-18.md)
- Independent review status: pending; this record is not independent review or Owner acceptance.

## 1. Scope

This follow-up closes only:
- R1: the check/use and premature-release gap between ownership verification and side-effect completion.
- R2: the missing two-path pre-image/post-image contract for `move`.

No product topology, Writer count, cross-network synchronization rule, CUT lifecycle, CUT Protocol V1 semantics or implementation authorization is changed.

## 2. R1 — operation-scoped ownership guard

Applied in candidate §2.1, §6 and §12(19).

| Check | Required text now present | Result |
|---|---|---|
| Handle encapsulation | One ownership controller; raw handle is not exposed, duplicated for independent lifetime management or closed outside the controller | PASS — text present |
| Atomic guard acquisition | Guard acquisition verifies active state and registers the in-flight operation atomically with shutdown coordination | PASS — text present |
| Check/use closure | Side effects require a live operation-scoped guard; a check whose protection ended cannot authorize a later side effect | PASS — text present |
| Guard lifetime | Guard pins the OS handle through the complete side-effect boundary and required immediate result/completion evidence | PASS — text present |
| Orderly shutdown | Transition to quiescing; reject new guards; drain in-flight guards and durable completion evidence; release handle only afterward | PASS — text present |
| Unexpected handle loss | Close guard gate; deny new guards; unproven in-flight outcome stops Writer and blocks recovery | PASS — text present |
| Replacement recovery gate | Recovery waits for orderly quiescence or independently proven prior-process termination; acquisition alone proves neither termination nor in-flight completion | PASS — text present |
| Conformance | §12(19) now requires check/use, premature-release, handle-loss-before/during-operation and recovery-gate fault-injection evidence | PASS — text present |

This closes the specification-level race identified in the follow-up review. It does not claim runtime behavior has been implemented or tested; the future implementation Task must prove these semantics on the selected OS and lock primitive.

## 3. R2 — move two-path state contract

Applied in candidate §8 and §12(21).

| Check | Required text now present | Result |
|---|---|---|
| Source pre-image | Source must exist as the expected regular file with digest-verified content at the move boundary | PASS — text present |
| Destination pre-image | Destination must be absent at the move boundary; a destination present in the synchronization base is invalid | PASS — text present |
| Same-CUT destination | A destination created by an earlier operation in the same CUT is already present and the move must be rejected, not overwritten | PASS — text present |
| Same-CUT source | A source created by an earlier operation may use that operation's digest-verified journal post-image | PASS — text present |
| Exact before-state | Source present with expected digest; destination absent | PASS — text present |
| Exact after-state | Source absent; destination present with expected digest | PASS — text present |
| Ambiguous states | Both-present, both-absent, wrong digest, unexpected object type or any other pair enters `recovery_blocked` | PASS — text present |
| Conformance | §12(21) verifies both paths and rejects overwrite or any non-exact pair | PASS — text present |

The move rule was cross-checked against architecture baseline `IV-COG-REWRITE-001` §16.1.2, which states that move requires a source revision and the destination must not already exist, and §16.1.3, which states that move does not overwrite an existing destination.

## 4. Context and evidence consulted

- Central `AGENTS.md`: blob `86c5bf3d76489a44b0c6daaf3ea60a71cabf8157` — audit-first, cognition-first and mainline-only rules.
- Cognition index: blob `881ff7d1c32a356b4ceb0651541d5a62d80359ce`.
- Cognition loading policy: blob `c8b611cc7172a457eefe1bdd601782c8f4a14878`.
- KB index: blob `c76324058b58e1adb2fda21b9ebe487b79e4dc9b`.
- PC index: blob `9fd965619e9c0a8fb46a932c270a9876622acccf`.
- ProjC index: blob `7443e00ccb4acfce8663c327e9cfd34180245733`.
- Architecture baseline `IV-COG-REWRITE-001`: blob `a03f5b36bf2a14eb1a275126f3c76ba999038f84`, §16.1.2–§16.1.3.
- CUT Protocol V1: blob `8ad09c7ef54455652bf5aab6e584f4e1d362e4e4`; not modified.
- Exact V0.5 candidate: before blob `7e1c50e0…`, after blob `c6cdd06a…`.
- DEV-REVIEW-068 independent review request: updated to include the strengthened R1/R2 questions.

This was a bounded document revision, not a fresh independent review of the complete contract or a re-audit of congition source/tests. Historical Taskbook/source evidence remains part of the mandatory independent review package.

## 5. Scope compatibility and boundaries

- Single-Product / Single-Directory / Single-Writer V1 remains unchanged.
- No concurrent same-product Writer, cross-host lock, distributed lock, fencing, Writer election or automatic takeover was introduced.
- Cross-network synchronization remains Git-only; passive clones remain non-Writers.
- Local durable journal, same-host recovery, exact manifest/staged-tree verification, trusted operation envelope and request idempotency remain unchanged.
- CUT acceptance/history semantics and push separation remain unchanged.
- CUT Protocol V1, source code, tests, database/schema, API/MCP, deployment and implementation repository were not modified.
- No implementation PR, merge, Task closure or Owner acceptance was performed.

## 6. Independence and status

This is a fixer-side textual verification by the same session that applied the revision. It is **not an independent review** and must not be represented as one. The candidate remains **DRAFT / pending independent re-review and Owner acceptance**; DEV-TASK-068 remains **In Review**. The next gate is an independent review of exact candidate blob `c6cdd06a4551d3375507cb7cb4fa75bf9b5a5704`, with mandatory R1/R2 follow-up checks in the updated review request.
