# DEV-TASK-068 — RoomKit Cognition Service Integration Contract Design (WP-0)

- Task ID: DEV-TASK-068
- Goal: DEV-GOAL-001
- Type: DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION
- Status: In Review
- Authorization: Authorized — read-only source analysis and WP-0 design/documentation in Idevance/dev-ai-om only
- Last Updated: 2026-12-18
- Owner: Idevance Owner / Project Control Session
- Implementation repository: Idevance/congition
- Documentation authority: Idevance/dev-ai-om
- Source baselines:
  - congition/main: ade66d5584856921bcddedcc451f46615bea211a
  - ai-pm/master (legacy evidence only): 991dec5d7e061f9b6b3e0c14d07c24738582cd1c
  - dev-ai-om/main at task registration: 88059d1a844cbdf5c8edeeb3c8ba061c9877cd34
- Governing architecture: IV-COG-REWRITE-001
- Related protocol: IVP-AI-PM-COGNITION-CUT-001 v1.0 (Proposed; wire-level details TBD)

## 1. Objective

Define the smallest stable, domain-neutral integration contract between the completed RoomKit filesystem component in congition and the three independent cognition services: KB, Product Cognition (PC), and Project Cognition (ProjC).

WP-0 must specify component responsibilities, trusted execution context, Workspace derivation, file-operation adapter boundary, mutation evidence, Writer/queue interfaces, Git coordination boundary, and failure/recovery semantics. It must distinguish genuinely shared infrastructure contracts from service-owned policies and domain lifecycles.

This is a design-only Task. It must not assume that the old AI-PM Worker, Queue, Git verification or persistence implementation is reusable as the new cognition service runtime.

## 2. Scope

1. Revalidate current congition source and tests after RoomKit Filesystem V1 Task 05 merge. Pin exact HEAD and identify the public crate/API surface that adapters may consume.
2. Load and reconcile all three domain contexts (KB, PC, ProjC), IV-COG-REWRITE-001, IV-COG-REWRITE-002, CUT Protocol V1, and current protocol registry.
3. Define a responsibility matrix for:
   - cognition-fs filesystem primitives;
   - service adapter and trusted caller authorization;
   - service Worker and CUT consumption;
   - service-local FIFO Writer / Project-scoped Writer scheduling;
   - service-local Git adapter and repository-wide Git serialization;
   - durable audit / operation ledger / recovery;
   - AI-PM dispatch and callback tracking.
4. Define a candidate trusted execution context and Workspace resolution contract. The service/Worker must derive the Workspace root from authenticated service and domain context. The LLM must never supply an arbitrary root or select another service's Workspace.
5. Define a candidate service-neutral filesystem adapter surface over the existing supported operations: read, list, glob, grep, write, edit, diff, move and delete. Preserve existing filesystem semantics and do not add shell/process execution, Git commands, patch, copy or trash to the LLM-facing surface.
6. Define the mutation evidence contract between filesystem operations and the Worker. Evaluate the minimum information needed to prove which Workspace and paths changed, operation ordering, expected revisions, resulting revisions/hashes, created directories, and failure/rollback outcomes. Do not assume the current in-memory mutation audit is already a durable audit ledger.
7. Define the queue/Writer abstraction while preserving the fixed topology and directory-level single-process ownership across multiple service instances:
   - KB: one service-owned FIFO Writer/queue;
   - PC: one service-owned FIFO Writer/queue;
   - ProjC: one global FIFO lane per logical Project directory across all service instances/hosts and at most one active Writer process for that lane;
   - ProjC Project file mutations may run concurrently across Projects;
   - Git fetch/staging/Commit/ref update/Push are serialized at the service repository boundary across all service instances/hosts by a durable repository-wide coordination lane.
- Multiple Cognition service instances may run; DB-backed coordination determines FIFO order and lane ownership. Lease expiry alone never authorizes takeover: the prior Writer process must be proven terminated or reliably fenced before another process can write the same directory.
- Only Cognition service processes may modify canonical working trees; manual/editor/unrelated-program edits are prohibited.
8. Define the Git adapter boundary and evidence contract: actual diff verification, CUT attribution, one coherent service-local Commit for accepted changes, commit SHA/path evidence, recovery after ambiguous outcomes, and scheduled Push behavior. Keep Git operations outside cognition-fs and unavailable to the LLM.
9. Reconcile Worker outcomes with CUT V1: durable submission ACK, independent service request identity, same-ID/same-payload idempotency, conflict on same ID/different payload, and terminal accepted/discarded/failed outcomes. An accepted outcome requires committed canonical Markdown changes; a local filesystem mutation alone is insufficient.
10. Preserve independent service authority and domain-specific governance:
    - KB autonomously evaluates and curates/discards CUTs without adding a second general human-confirmation gate;
    - PC retains its protected human decision/publication boundary; AI/service identities cannot act as human approvers;
    - ProjC retains Project-scoped technical cognition and its own authority to confirm ProjC-owned relationships such as implements;
    - no shared Worker state machine may merge domain decisions or transfer ownership.
11. Compare at least two viable contract designs, identify reuse candidates from legacy ai-pm only as historical evidence, and recommend the smallest safe shared interface.
12. Record unresolved Owner decisions and protocol details that remain TBD. Do not silently freeze wire-level behavior.

## 3. Non-goals

- No source-code, test, Cargo manifest, schema, migration, database, API, MCP tool, deployment or runtime changes in congition or any implementation repository.
- No creation of cognition-fs service adapters, Workers, queues, Git adapters or durable audit implementation.
- No direct port of ai-pm legacy schemas, queue state machines, Worker code, Git coordinator or authorization implementation.
- No changes to KB, PC or ProjC domain models, object taxonomies, approval rules or authority boundaries.
- No changes to CUT Protocol V1, protocol status promotion, wire-level freeze, route definitions or transport selection.
- No production/shared database access, credentials, data movement, backfill, cutover, release or deployment.
- No PR creation or merge in any implementation repository.

## 4. Mandatory context and governing constraints

Read and follow:
- Idevance/dev-ai-om/AGENTS.md
- docs/cognition/README.md and docs/cognition/loading-policy.md
- docs/cognition/kb.md
- docs/cognition/product-cognition.md
- docs/cognition/project-cognition.md
- docs/cognition/KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md
- docs/cognition/PROJC-DATA-MODEL-AND-GOVERNANCE-BASELINE-V1.md
- docs/cognition/KB-V1-DESIGN-BASELINE.md
- docs/cognition/PC-V1-SERVICE-DESIGN-CANDIDATE-2026-12-17.md (candidate only; not approved)
- docs/governance/decisions/IV-COG-REWRITE-002-DEV-TASK-066-PR64-RECONCILIATION-2026-12-17.md
- protocol/README.md
- protocol/catalog/README.md
- protocol/CUT-PROTOCOL-BASELINE-V1.md
- docs/cognition/implementation/ROOMKIT-FILESYSTEM-V1-IMPLEMENTATION-INDEX.md and Task 00–05 records
- current congition README, AGENTS, crate manifest, source, tests and CI workflows.

Fixed architecture constraints:
- KB, PC and ProjC are independent cognition authorities.
- Each service owns an independent Git repository, history, remote, credentials, Commit operations and scheduled Push. Each participating host has its own local clone/working tree; canonical directories, Git metadata and indexes are never shared or mounted across hosts. Cross-network content synchronization is Git-only.
- KB and PC each have one global service-wide FIFO Writer lane across all instances/hosts; each participating host operates only its own independent local clone/Workspace.
- ProjC has one logical Project directory per Project in one Git repository; each participating host uses an independent local clone/working tree, with no shared or network-mounted directory. One global FIFO Writer lane per logical Project across all instances; at most one active Writer process for that lane.
- ProjC file mutations may run concurrently across different Project directories, including on different hosts/local clones; no two service instances may own the same logical Project lane concurrently; ProjC Git operations remain repository-wide and serialized across all hosts by durable coordination.
- Workspace is a file-operation context and authorization boundary, not a Git Worktree.
- Worker derives Workspace root from authenticated service/Project context; LLM cannot provide arbitrary roots.
- cognition-fs has no Git, CUT lifecycle, Task, approval, publication or cross-service authority.
- Shared infrastructure does not merge domain object models, confirmation authorities or lifecycle semantics.
- CUT Protocol V1 is behaviorally Owner-confirmed but remains Proposed and not implementation-ready; wire bindings are TBD.

## 5. Deliverables

1. [WP-0 Integration Contract Candidate V0.1](../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.1.md) — DRAFT; component boundaries, trusted context, Workspace derivation, mutation evidence, Writer/queue, Git coordination, errors and recovery.
2. Service responsibility and authority matrix for KB / PC / ProjC.
3. Candidate Rust type/interface sketches, explicitly non-normative and non-compilable until separately approved; avoid binding to a database or transport.
4. Mutation Manifest / durable audit evidence proposal, including operation identity, Workspace identity, path/revision/hash evidence and failure semantics.
5. Queue/Writer and Git serialization model with concurrency diagrams or sequence diagrams.
6. CUT lifecycle mapping and idempotency/failure matrix, consistent with IVP-AI-PM-COGNITION-CUT-001.
7. Legacy ai-pm reuse/disposition matrix: reusable algorithmic ideas, incompatible business semantics, and evidence gaps.
8. Open decision register identifying Owner decisions, protocol TBDs and domain-specific follow-up design dependencies.
9. [DEV-REVIEW-068 review request](../reviews/DEV-REVIEW-068-roomkit-cognition-service-integration-contract-candidate-review-request-2026-12-17.md) and [review result](../reviews/DEV-REVIEW-068-roomkit-cognition-service-integration-contract-candidate-review-result-2026-12-17.md); adversarial author self-review completed, verdict REVISE; not independent.

## 6. Acceptance criteria

- [ ] A1 — Current congition main HEAD and relevant crate/source/test/CI evidence are pinned to exact revisions.
- [ ] A2 — All three cognition domains and mandatory governance/protocol sources are loaded; any unavailable context is disclosed.
- [ ] A3 — Each component has one explicit responsibility owner; cognition-fs remains domain-neutral and Git/CUT/approval unaware.
- [ ] A4 — Workspace roots are derived from trusted service/domain context; arbitrary LLM-supplied roots are rejected by design.
- [ ] A5 — The candidate adapter surface maps only to the approved filesystem operations and does not expand the LLM tool surface.
- [ ] A6 — Mutation evidence is sufficient to reconcile actual Git diff with operations attributed to one CUT; in-memory audit is not misrepresented as durable.
- [ ] A7 — KB, PC and ProjC Writer/queue topology exactly preserves IV-COG-REWRITE-001 §16.1.1.
- [ ] A8 — Git staging/Commit/Push serialization is repository-scoped, independent per service and outside cognition-fs.
- [ ] A9 — CUT ACK, idempotency, terminal outcomes and accepted-after-Commit semantics match CUT Protocol V1; no invented wire details are frozen.
- [ ] A10 — KB autonomy, PC human-protected decisions and ProjC relationship authority remain separate.
- [ ] A11 — Legacy ai-pm code is treated as historical evidence only; no direct implementation port or domain authority reuse is prescribed.
- [ ] A12 — Alternatives, trade-offs, open decisions, risks and independent review criteria are explicit.
- [ ] A13 — No implementation, protocol freeze, database selection, deployment or production operation is performed.

## 7. Dependencies and risks

Dependencies:
- IV-COG-REWRITE-001 and IV-COG-REWRITE-002.
- CUT Protocol V1 and protocol authoring/registry rules.
- RoomKit Filesystem V1 Tasks 00–05 merged to congition main.
- KB V1 design baseline, PC V1 candidate, and ProjC data/governance baseline.
- Current congition public API and tests.

Risks:
- Treating the legacy ai-pm Worker/Queue/Git coordinator as reusable business architecture could reintroduce retired domain authority.
- Freezing a shared Worker state machine could erase KB/PC/ProjC lifecycle differences.
- A mutation event without durable correlation to a CUT and actual Git diff is insufficient acceptance evidence.
- Project-level ProjC Writer isolation could be confused with repository-level Git serialization.
- Designing transport bindings before CUT protocol closure could create incompatible provider/consumer contracts.
- The PC V1 candidate is still under independent review; any PC-specific assumptions must remain provisional and traceable.

## 8. Authorization boundary

Authorized actions:
- Read-only inspection of governing documents and implementation repositories.
- Create and update design/task/review documentation in Idevance/dev-ai-om.
- Produce candidate interface sketches, diagrams, matrices and review requests.
- Request independent design review when the candidate is ready.

Prohibited actions:
- Any source, test, manifest, schema, migration, API, MCP, CI or runtime writes in congition or other implementation repositories.
- Any implementation of service adapters, Workers, queues, Git integration or durable audit.
- Any protocol wire freeze, protocol status promotion or unapproved change to CUT semantics.
- Database selection/access, production operations, credentials, data movement, deployment, release or cutover.
- Any merge or implementation authorization.

Authorization source:
Owner instruction “go” on 2026-12-17 following the WP-0 integration-gap audit. This is interpreted narrowly as authorization for WP-0 analysis/design/documentation only in dev-ai-om. It does not authorize implementation or protocol freeze.

Stop conditions:
If the design requires changing a fixed authority boundary, choosing a database, freezing a wire contract, changing CUT outcomes, or altering the RoomKit filesystem API, record the issue and request a separate Owner decision.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-17 | Project Control Session | Registered DEV-TASK-068 from the RoomKit Cognition Service Integration gap audit; activated for WP-0 design only | Owner instruction “go”; source baselines in task metadata |
| 2026-12-17 | Project Control Session | Delivered WP-0 Integration Contract Candidate V0.1; submitted for review | Candidate blob 9d2d90bf; review request commit 7cec7f47; source baseline congition/main@ade66d55 |
| 2026-12-17 | Project Control Session | Owner-authorized adversarial author self-review completed; verdict REVISE; independence requirement not satisfied | [DEV-REVIEW-068 result](../reviews/DEV-REVIEW-068-roomkit-cognition-service-integration-contract-candidate-review-result-2026-12-17.md) @ 7a2167d5; P1 findings R068-01 through R068-04 |

## 10. Status log

Append-only.

- 2026-12-17: Created as **In Progress / Authorized** for WP-0 read-only analysis and design documentation in Idevance/dev-ai-om only. No implementation or protocol freeze is authorized.
- 2026-12-17: WP-0 Candidate V0.1 and review request delivered; transitioned to **In Review / Authorized**.
- 2026-12-17: Owner-authorized adversarial author self-review completed with **REVISE**. Candidate V0.1 is not accepted; independent-review requirement remains unsatisfied. V0.2 remediation is required before further acceptance consideration.

## 11. Completion / closure

Do not mark Completed until the WP-0 candidate, evidence package, independent design review and required Owner decisions are recorded. Any service implementation requires separate implementation Tasks and explicit Owner authorization.


## 12. V0.3 revision and review result (historical)

- 2026-12-18: Owner confirmed multi-instance Cognition services coordinated through DB task/Writer ordering, with only one Writer process per canonical directory and service-only working-tree mutation. Accepted-CUT correction is performed through a new CUT.
- 2026-12-18: Re-read central design/loading policy, KB V1 baseline, PC V1 candidate, ProjC domain baseline, RoomKit Task 00–05 taskbooks, V0.2 candidate/self-review/review request, Owner-provided V0.2 independent review result, and exact cognition-fs source at `congition/main@ade66d5584856921bcddedcc451f46615bea211a`.
- 2026-12-18: Verified `Workspace` mutation lock and audit context are per in-process Workspace instance; the filesystem crate does not itself coordinate separate processes opening the same directory.
- 2026-12-18: Created [Integration Contract Candidate V0.3](../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.3.md), blob `75d81f40fab70ae0aba6b6adf972b8f8c76bc944`; author self-review [PASS WITH CONDITIONS](../reviews/DEV-REVIEW-068-v0.3-roomkit-cognition-integration-contract-author-self-review-2026-12-18.md); independent incremental review request [ready](../reviews/DEV-REVIEW-068-v0.3-roomkit-cognition-integration-contract-review-request-2026-12-18.md).
- 2026-12-18: **Independent incremental review DEV-REVIEW-068-V0.3-IND completed** — reviewer WorkBuddy AI agent (independent, not the candidate author), target blob `75d81f40fab70ae0aba6b6adf972b8f8c76bc944`, verdict **PASS WITH CONDITIONS**. IND-068-01…09 resolved; cognition-fs source facts independently re-verified at `congition@ade66d55…` (accurate); new conditions: C1 topology/fencing mechanism + takeover proof, C2 instance-spanning Git lock and journal reachability, C3 normative stale-generation side-effect rejection, C4 single write-capable Workspace instance per directory per process. Result: [DEV-REVIEW-068-V0.3-IND](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.3-independent-review-result-2026-12-18.md). Task remains **In Review**; V0.3 remains DRAFT pending Owner decisions on conditions C1–C4; no implementation, DB selection, protocol freeze or deployment is authorized.


## 13. V0.4 revision and current gate

- 2026-12-18: Owner clarified the network boundary: direct cross-network directory/filesystem access is prohibited; cross-network repository content synchronization occurs through Git. V0.4 interprets this as independent host-local clones/working copies, no NFS/SMB/network-mounted canonical directories, and Git-only cross-network synchronization.
- 2026-12-18: V0.4 proposes one globally exclusive logical Writer lane per KB/PC service directory or ProjC Project directory across participating hosts. Different ProjC Project lanes may mutate concurrently; repository-level Git operations are serialized across all service instances/hosts by a durable repository-wide coordination lane.
- 2026-12-18: V0.4 incorporates V0.3 independent-review conditions C2a/C2b/C3/C4 and clarifications V3-05/V3-06. The physical process termination/fencing mechanism, durable coordination/journal backend, remote divergence adjudication, external remote-writer policy, accepted-but-unpushed commit durability, cross-host recovery payload durability, and Writer-lane/repository-lane lock-order conformance remain open (V4-01…V4-07).
- 2026-12-18: Created [Integration Contract Candidate V0.4](../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.4.md), exact blob `71e4994d4850461afbd252ec175618561942de8a`; author self-review [PASS WITH CONDITIONS for independent review only](../reviews/DEV-REVIEW-068-v0.4-roomkit-cognition-integration-contract-author-self-review-2026-12-18.md); independent review request [ready](../reviews/DEV-REVIEW-068-v0.4-roomkit-cognition-integration-contract-review-request-2026-12-18.md), reviewer not yet assigned.
- 2026-12-18: Archived the Owner-supplied V0.3 independent review report verbatim under [result/DEV-TASK-068](../../../result/DEV-TASK-068/README.md). V0.3 verdict remains PASS WITH CONDITIONS; V0.4 remains DRAFT pending independent incremental review and remaining Owner/implementation-design decisions. Task remains **In Review**.
- 2026-12-18: No changes to `Idevance/congition` source/tests; no DB/schema selection, CUT Protocol V1 freeze, API/MCP, deployment, implementation PR, merge or Task completion.


## 14. V0.5 Owner-confirmed scope amendment — 2026-12-18

The Owner confirmed that each product has one independent directory/workspace and that same-product concurrent writing is not a V1 problem to solve. The V1 direction is **Single-Product / Single-Directory / Single-Writer**.

The V0.5 amendment and candidate are authoritative for the current WP-0 design scope:
- Owner scope amendment: [DEV-TASK-068 V0.5 Owner Scope Amendment](DEV-TASK-068-V0.5-owner-scope-amendment-2026-12-18.md).
- Current candidate: [Integration Contract Candidate V0.5](../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md).
- Author self-review: [DEV-REVIEW-068 V0.5 author self-review](../reviews/DEV-REVIEW-068-v0.5-roomkit-cognition-integration-contract-author-self-review-2026-12-18.md), PASS WITH CONDITIONS; not independent.
- Independent review request: [DEV-REVIEW-068 V0.5 review request](../reviews/DEV-REVIEW-068-v0.5-roomkit-cognition-integration-contract-review-request-2026-12-18.md), ready; reviewer not assigned.

For V1, one designated sequential Writer owns each product directory. Multiple active instances, same-product concurrent Writers, distributed Writer lanes/fencing, cross-host failover and recovery, concurrent ProjC Project writers, and distributed repository Git locks are deferred future capabilities, not V1 blockers. Cross-network filesystem access remains prohibited; Git-only synchronization remains mandatory. A passive clone is not a second Writer.

This amendment supersedes conflicting multi-host concurrency requirements in earlier Task sections for the V1 candidate only. It does not remove local journal/restart recovery, exact manifest/staged-tree verification, trusted operation envelopes, fail-closed divergence handling, independent KB/PC/ProjC authority, or the rule that accepted CUT correction requires a new CUT.

V1 does not claim automatic HA. Loss of the sole Writer host before a local accepted commit reaches the Git remote remains an operational backup/restore limitation. Push remains independent of CUT acceptance unless separately changed by an Owner decision.

Authorization remains limited to WP-0 analysis/design/documentation in Idevance/dev-ai-om. No congition source/tests, database/schema, API/MCP, deployment, CUT Protocol V1 wire freeze, implementation PR or merge is authorized. DEV-TASK-068 remains In Review pending independent review and Owner acceptance.
