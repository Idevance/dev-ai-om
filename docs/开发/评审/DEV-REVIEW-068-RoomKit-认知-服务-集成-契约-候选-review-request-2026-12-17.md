# DEV-REVIEW-068 — RoomKit Cognition Service Integration Contract Candidate V0.1 Review Request

- Review ID: DEV-REVIEW-068
- Parent Task: DEV-TASK-068
- Target: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.1
- Status: **Review Completed — adversarial author self-review; NOT INDEPENDENT**
- Review type: Adversarial architecture / security / concurrency / recovery design review (author self-review; not independent)
- Documentation authority: Idevance/dev-ai-om
- Implementation baseline: Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a
- Candidate document: ../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.1.md
- Task: ../tasks/DEV-TASK-068-roomkit-cognition-service-integration-contract-design.md

## 1. Review objective

Independently determine whether Candidate V0.1 defines a minimal, safe and implementable domain-neutral integration boundary between cognition-fs and the three independent cognition services without merging their authority, lifecycle or Git topology.

The reviewer must challenge the proposal rather than merely summarize it. In this execution, the reviewer is the Candidate author; the Owner explicitly authorized this adversarial self-review, but it does not satisfy independence. Report concrete findings with severity, evidence, impact, and required disposition.

## 2. Required review dimensions

1. **Authority and separation**
   - Does cognition-fs remain a bounded filesystem component without Git, CUT, Task, approval, publication or domain authority?
   - Are KB, PC and ProjC independent authorities with separate repositories and service-owned decisions?
   - Does the proposal avoid a global cognition Worker, global lifecycle, global conflict resolver or fourth authority?

2. **Trusted context and Workspace security**
   - Can the service derive roots exclusively from authenticated service/domain context?
   - Is Project scope explicit for ProjC?
   - Can an LLM or untrusted caller influence Workspace root, service selection or cross-Project access?
   - Are authorization checks repeated appropriately when Workspace handles are cached?

3. **Mutation audit and recovery**
   - Does the current MutationAuditEvent carry enough evidence for a Worker-side manifest?
   - Is the gap between successful mutation and durable event persistence addressed?
   - Is the distinction between opaque Revision tokens and content hashes correct?
   - Can actual Git diff be reconciled with a CUT's intended changed paths without widening the manifest?

4. **Concurrency and queue topology**
   - Does the one-Writer-per-Workspace requirement correctly protect the mutable audit context?
   - Are KB/PC service FIFO queues and ProjC per-Project Writer scheduling faithfully represented?
   - Can different ProjC Project Writers mutate concurrently without corrupting the shared Git index or mixing CUT changes at Commit time?
   - Are queue ordering and repository Git serialization kept distinct?

5. **Git correctness**
   - Are staging, Commit and Push locks scoped to each service repository?
   - Does the proposal prevent unrelated pre-staged/untracked changes from entering a CUT Commit?
   - Are ambiguous Commit outcomes and Push divergence handled without reset, force-push or loss of local work?
   - Is accepted correctly gated on canonical Markdown Commit plus durable final result?

6. **CUT protocol consistency**
   - Does the proposal preserve service-generated request UUIDs, durable ACK, payload digest/idempotency and independent accepted/discarded/failed outcomes?
   - Does it avoid inventing wire-level routes, JSON schemas, authentication or callback semantics while CUT V1 remains Proposed/TBD?

7. **Legacy evidence**
   - Are ai-pm Worker/Queue/Git implementations treated only as historical evidence?
   - Does the proposal avoid porting old persistence models or authority boundaries into congition?

8. **Decision quality**
   - Is Option A (service-specific adapters over cognition-fs) preferable to a shared cognition-runtime crate for V1?
   - Are open decisions complete and correctly separated into Owner decisions, protocol details and implementation design choices?
   - Are there missing alternatives, invariants or conformance tests?

## 3. Required reviewer output

- Overall verdict: PASS / PASS WITH CONDITIONS / REVISE / REJECT.
- Findings table with severity, exact candidate section, evidence, impact and required change.
- Explicit confirmation or rejection of the Option A recommendation.
- Missing invariants and tests required before any implementation Task.
- Open Owner decisions that cannot be resolved by technical review.
- Statement confirming whether the candidate remains design-only and whether any implementation authorization is implied (it must not be).

## 4. Reviewer independence and constraints

The reviewer must not be the candidate author. The review must use the exact candidate blob and source baselines above. If any source baseline has moved, record the newer HEAD separately and distinguish it from the candidate's pinned evidence.

No source implementation, schema, migration, database, API, protocol freeze, deployment, production operation, merge or release is authorized by this review request.


## 5. Review result

The Owner authorized the Candidate author to perform an adversarial review after no external Reviewer was assigned. The review was completed and recorded at [DEV-REVIEW-068 result](DEV-REVIEW-068-roomkit-cognition-service-integration-contract-candidate-review-result-2026-12-17.md), commit `7a2167d5adf8f2ed65abb2c4a4d4a863a23769f3`.

Verdict: **REVISE**. This is explicitly an author self-review and does not satisfy an independent-review requirement. Candidate V0.1 remains unaccepted; V0.2 must address all P1 findings before any implementation consideration.
