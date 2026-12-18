# DEV-TASK-068 — RoomKit Cognition Service Integration Contract Design (WP-0)

- Task ID: DEV-TASK-068
- Goal: DEV-GOAL-001
- Type: DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION
- Status: Accepted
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

1. Revalidate the completed RoomKit filesystem source/test baseline and identify the public crate/API surface that service adapters may consume. Use the pinned source baseline unless a new source inspection is separately authorized and necessary.
2. Load and reconcile KB, PC and ProjC contexts, IV-COG-REWRITE-001/002, CUT Protocol V1 and the protocol registry.
3. Define the responsibility boundary between cognition-fs, each product service adapter/Writer, local operational persistence, the Git adapter and AI-PM CUT dispatch/callback handling.
4. Define trusted execution context and Workspace derivation. The service derives product, repository root and (where applicable) Project scope; the LLM cannot provide arbitrary roots or select another service's Workspace.
5. Define the bounded filesystem adapter surface over supported cognition-fs operations without adding shell/process execution or arbitrary Git commands to the LLM-facing surface.
6. Define service-owned mutation envelopes, operation ordering, mutation evidence, local durable journal and same-host restart recovery. Do not misrepresent the current in-memory mutation audit as a durable ledger.
7. Define the V1 Writer model: one designated Cognition service runtime and one sequential Writer for each independent product directory (KB, PC and ProjC). Same-product concurrent writers are explicitly out of scope.
8. Define Git staging/commit/push evidence, explicit manifest-path staging, staged-tree verification, Git-only cross-network synchronization and fail-closed divergence handling.
9. Reconcile service outcomes with CUT V1: durable submission acknowledgement, service request identity, same-ID/same-payload idempotency, conflict on same-ID/different-payload and terminal accepted/discarded/failed outcomes. Accepted requires canonical Markdown changes committed to the product's Git history.
10. Preserve independent domain authority and governance: KB autonomy, PC protected human decision/publication and ProjC Project-scoped technical authority.
11. Compare viable integration approaches, treat legacy ai-pm only as historical evidence, and recommend the smallest safe shared interface.
12. Record remaining Owner decisions and protocol details as TBD. Do not freeze wire-level behavior.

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
- result/认知/README.md and result/认知/加载-策略.md
- result/认知/KB.md
- result/认知/产品-认知.md
- result/认知/project-认知.md
- result/认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md
- result/认知/PROJC-数据-模型-与-治理-基线-V1.md
- result/认知/KB-V1-设计-基线.md
- result/认知/PC-V1-服务-设计-候选-2026-12-17.md (candidate only; not approved)
- result/治理/决策/IV-COG-重构-002-DEV-TASK-066-PR64-对账-2026-12-17.md
- protocol/README.md
- protocol/catalog/README.md
- protocol/CUT-PROTOCOL-BASELINE-V1.md
- result/认知/实施/RoomKit-文件系统-V1-实施-索引.md and Task 00–05 records
- current congition README, AGENTS, crate manifest, source, tests and CI workflows
- prior DEV-REVIEW-068 audits/review results and V0.1–V0.4 candidates before reviewing V0.5.

Fixed architecture and Owner-confirmed V1 scope:
- KB, PC and ProjC are independent cognition authorities and each owns an independent canonical directory and Git repository.
- Each product has one designated Cognition service runtime and one sequential Writer for its own directory. Same-product concurrent writing is not a V1 problem to solve.
- A passive clone is not a second authorized Writer. Multiple active instances, distributed Writer election/fencing, cross-host takeover/recovery and distributed repository Git locks are deferred future capabilities.
- Cross-network direct directory/filesystem access is prohibited. Content/history synchronization across hosts or clones is Git-only. No shared or network-mounted working directory, worktree, Git metadata or index is allowed.
- Only the product's Cognition service may modify its canonical working directory. Manual/editor/unrelated-process changes are prohibited and must fail closed.
- cognition-fs provides bounded filesystem primitives; it does not own Git, CUT lifecycle, Task, approval, publication or cross-service authority.
- The service derives Workspace root and Project scope from trusted server-side context; the LLM cannot provide arbitrary roots.
- Local durable operation journaling and same-host restart recovery remain in V1. Cross-host journal reachability/payload replication and automatic host failover do not.
- Git staging is limited to the explicit operation/CUT manifest; actual staged paths and content must match recorded evidence. Divergence or ambiguous outcomes stop writes and require explicit reconciliation.
- An accepted CUT is immutable; business correction uses a new CUT. Push remains distinct from acceptance, with sole-host loss before remote synchronization documented as an operational backup/restore limitation.
- Shared infrastructure does not merge KB/PC/ProjC domain models, confirmation authorities or lifecycle semantics.
- CUT Protocol V1 remains Proposed; wire bindings are TBD and are not frozen by this Task.

## 5. Deliverables

1. [WP-0 Integration Contract Candidate V0.5](../../认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md) — current DRAFT candidate for the Owner-confirmed Single-Product / Single-Directory / Single-Writer V1 scope.
2. Service responsibility and authority matrix for KB / PC / ProjC.
3. Candidate adapter/interface descriptions, explicitly non-normative until separately approved; no database or transport binding.
4. Mutation operation envelope, local journal/recovery and manifest/staged-tree evidence proposal.
5. Sequential Writer and Git synchronization/commit/push model, including fail-closed conflict handling.
6. CUT lifecycle mapping and idempotency/failure matrix consistent with CUT Protocol V1.
7. Legacy ai-pm reuse/disposition matrix: reusable algorithmic ideas, incompatible business semantics and evidence gaps.
8. Open decision register identifying Owner decisions, protocol TBDs and domain-specific follow-up design dependencies.
9. V0.5 author self-review, independent review result and Owner acceptance; all completed, with final independent R1/R2 verdict PASS and Owner acceptance recorded 2026-12-18.

## 6. Acceptance criteria

- [ ] A1 — Current congition source/API/test baseline and provenance are pinned; no unsupported source claims are made.
- [ ] A2 — KB, PC and ProjC contexts plus mandatory governance/protocol sources are loaded; unavailable context is disclosed.
- [ ] A3 — cognition-fs, service adapter/Writer, local operational persistence, Git adapter and AI-PM responsibilities are distinct.
- [ ] A4 — Workspace roots and Project scope are derived from trusted service context; arbitrary LLM-supplied roots are rejected by design.
- [ ] A5 — The LLM-facing filesystem surface remains bounded and excludes shell/process execution and arbitrary Git commands.
- [ ] A6 — Mutation envelopes, local journal and same-host recovery are sufficient to reconcile filesystem effects with CUT and Git evidence; in-memory audit is not misrepresented as durable.
- [ ] A7 — Each product has one independent directory/repository and one designated sequential Writer; same-product concurrency and distributed coordination are explicitly out of V1 scope.
- [ ] A8 — Cross-network synchronization is Git-only; shared/network-mounted directories, worktrees, indexes and Git metadata are prohibited.
- [ ] A9 — Git staging/commit evidence is limited to the explicit manifest and exact staged-tree content; conflicts and ambiguous outcomes fail closed.
- [ ] A10 — CUT ACK, idempotency, terminal outcomes and accepted-after-Commit semantics match CUT Protocol V1 without freezing wire details.
- [ ] A11 — KB autonomy, PC protected human decisions and ProjC relationship authority remain separate.
- [ ] A12 — Alternatives, trade-offs, open decisions, risks and independent review criteria are explicit.
- [ ] A13 — No implementation, protocol freeze, database selection, deployment or production operation is performed.

## 7. Dependencies and risks

Dependencies:
- IV-COG-REWRITE-001 and IV-COG-REWRITE-002.
- CUT Protocol V1 and protocol authoring/registry rules.
- RoomKit Filesystem V1 Tasks 00–05 merged to congition main.
- KB V1 design baseline, PC V1 candidate and ProjC data/governance baseline.
- Current congition public API and tests.
- V0.3 independent review result and V0.4/V0.5 review evidence.

Risks:
- Treating legacy ai-pm Worker/Queue/Git code as reusable business architecture could reintroduce retired domain authority.
- A shared Worker state machine could erase KB/PC/ProjC lifecycle differences.
- Mutation evidence that cannot be reconciled to the CUT and actual Git diff is insufficient for acceptance.
- Local journal or Git ambiguity must block later writes rather than guess or discard content.
- A passive clone must not silently become a second writer or independent content authority.
- Sole-Writer-host loss before remote synchronization has no automatic HA guarantee; operational backup/restore remains a limitation.
- CUT wire bindings, database choice and deployment details remain open and must not be invented.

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
| 2026-12-17 | Project Control Session | Owner-authorized adversarial author self-review completed; verdict REVISE; independence requirement not satisfied | [DEV-REVIEW-068 result](../评审/DEV-REVIEW-068-RoomKit-认知-服务-集成-契约-候选-review-result-2026-12-17.md) @ 7a2167d5; P1 findings R068-01 through R068-04 |

## 10. Status log

Append-only.

- 2026-12-17: Created as **In Progress / Authorized** for WP-0 read-only analysis and design documentation in Idevance/dev-ai-om only. No implementation or protocol freeze is authorized.
- 2026-12-17: WP-0 Candidate V0.1 and review request delivered; transitioned to **In Review / Authorized**.
- 2026-12-17: Owner-authorized adversarial author self-review completed with **REVISE**. Candidate V0.1 is not accepted; independent-review requirement remains unsatisfied. V0.2 remediation is required before further acceptance consideration.

- 2026-12-18: Owner accepted the V0.5 WP-0 design baseline after independent R1/R2 review final **PASS** and same-reviewer targeted re-review of F-1/F-2/F-3. Candidate status-update blob `c4a42e4dfb5f06e50e78bd5a86b49196a4e48901`; Task transitioned to **Accepted** (not Completed). Implementation and all source/schema/API/MCP/deployment/CUT-freeze work remain unauthorized without separate Tasks and explicit Owner authorization.

## 11. Completion / closure

Do not mark Completed until the WP-0 candidate, evidence package, independent design review and required Owner decisions are recorded. Any service implementation requires separate implementation Tasks and explicit Owner authorization.


## 12. V0.3 revision and review result (historical)

- 2026-12-18: Owner confirmed multi-instance Cognition services coordinated through DB task/Writer ordering, with only one Writer process per canonical directory and service-only working-tree mutation. Accepted-CUT correction is performed through a new CUT.
- 2026-12-18: Re-read central design/loading policy, KB V1 baseline, PC V1 candidate, ProjC domain baseline, RoomKit Task 00–05 taskbooks, V0.2 candidate/self-review/review request, Owner-provided V0.2 independent review result, and exact cognition-fs source at `congition/main@ade66d5584856921bcddedcc451f46615bea211a`.
- 2026-12-18: Verified `Workspace` mutation lock and audit context are per in-process Workspace instance; the filesystem crate does not itself coordinate separate processes opening the same directory.
- 2026-12-18: Created [Integration Contract Candidate V0.3](../../认知/RoomKit-认知-服务-集成-契约-候选-V0.3.md), blob `75d81f40fab70ae0aba6b6adf972b8f8c76bc944`; author self-review [PASS WITH CONDITIONS](../评审/DEV-REVIEW-068-v0.3-RoomKit-认知-集成-契约-author-自身-review-2026-12-18.md); independent incremental review request [ready](../评审/DEV-REVIEW-068-v0.3-RoomKit-认知-集成-契约-review-request-2026-12-18.md).
- 2026-12-18: **Independent incremental review DEV-REVIEW-068-V0.3-IND completed** — reviewer WorkBuddy AI agent (independent, not the candidate author), target blob `75d81f40fab70ae0aba6b6adf972b8f8c76bc944`, verdict **PASS WITH CONDITIONS**. IND-068-01…09 resolved; cognition-fs source facts independently re-verified at `congition@ade66d55…` (accurate); new conditions: C1 topology/fencing mechanism + takeover proof, C2 instance-spanning Git lock and journal reachability, C3 normative stale-generation side-effect rejection, C4 single write-capable Workspace instance per directory per process. Result: [DEV-REVIEW-068-V0.3-IND](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.3-independent-review-result-2026-12-18.md). Task remains **In Review**; V0.3 remains DRAFT pending Owner decisions on conditions C1–C4; no implementation, DB selection, protocol freeze or deployment is authorized.


## 13. V0.4 revision and review record (historical)

- 2026-12-18: Owner clarified the network boundary: direct cross-network directory/filesystem access is prohibited; cross-network repository content synchronization occurs through Git. V0.4 interprets this as independent host-local clones/working copies, no NFS/SMB/network-mounted canonical directories, and Git-only cross-network synchronization.
- 2026-12-18: V0.4 proposes one globally exclusive logical Writer lane per KB/PC service directory or ProjC Project directory across participating hosts. Different ProjC Project lanes may mutate concurrently; repository-level Git operations are serialized across all service instances/hosts by a durable repository-wide coordination lane.
- 2026-12-18: V0.4 incorporates V0.3 independent-review conditions C2a/C2b/C3/C4 and clarifications V3-05/V3-06. The physical process termination/fencing mechanism, durable coordination/journal backend, remote divergence adjudication, external remote-writer policy, accepted-but-unpushed commit durability, cross-host recovery payload durability, and Writer-lane/repository-lane lock-order conformance remain open (V4-01…V4-07).
- 2026-12-18: Created [Integration Contract Candidate V0.4](../../认知/RoomKit-认知-服务-集成-契约-候选-V0.4.md), exact blob `71e4994d4850461afbd252ec175618561942de8a`; author self-review [PASS WITH CONDITIONS for independent review only](../评审/DEV-REVIEW-068-v0.4-RoomKit-认知-集成-契约-author-自身-review-2026-12-18.md); independent review request [ready](../评审/DEV-REVIEW-068-v0.4-RoomKit-认知-集成-契约-review-request-2026-12-18.md), reviewer not yet assigned.
- 2026-12-18: Archived the Owner-supplied V0.3 independent review report verbatim under [result/DEV-TASK-068](../../../result/DEV-TASK-068/README.md). V0.3 verdict remains PASS WITH CONDITIONS; V0.4 remains DRAFT pending independent incremental review and remaining Owner/implementation-design decisions. Task remains **In Review**.
- 2026-12-18: No changes to `Idevance/congition` source/tests; no DB/schema selection, CUT Protocol V1 freeze, API/MCP, deployment, implementation PR, merge or Task completion.


## 14. V0.5 Owner-confirmed scope amendment — 2026-12-18

The Owner confirmed that each product has one independent directory/workspace and that same-product concurrent writing is not a V1 problem to solve. The V1 direction is **Single-Product / Single-Directory / Single-Writer**.

The V0.5 amendment and candidate are authoritative for the current WP-0 design scope:
- Owner scope amendment: [DEV-TASK-068 V0.5 Owner Scope Amendment](DEV-TASK-068-V0.5-负责人-scope-amendment-2026-12-18.md).
- Current candidate: [Integration Contract Candidate V0.5](../../认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md).
- Author self-review: [DEV-REVIEW-068 V0.5 author self-review](../评审/DEV-REVIEW-068-v0.5-RoomKit-认知-集成-契约-author-自身-review-2026-12-18.md), PASS WITH CONDITIONS; not independent.
- Independent review request: [DEV-REVIEW-068 V0.5 review request](../评审/DEV-REVIEW-068-v0.5-RoomKit-认知-集成-契约-review-request-2026-12-18.md), ready; reviewer not assigned.

For V1, one designated sequential Writer owns each product directory. Multiple active instances, same-product concurrent Writers, distributed Writer lanes/fencing, cross-host failover and recovery, concurrent ProjC Project writers, and distributed repository Git locks are deferred future capabilities, not V1 blockers. Cross-network filesystem access remains prohibited; Git-only synchronization remains mandatory. A passive clone is not a second Writer.

This amendment supersedes conflicting multi-host concurrency requirements in earlier Task sections for the V1 candidate only. It does not remove local journal/restart recovery, exact manifest/staged-tree verification, trusted operation envelopes, fail-closed divergence handling, independent KB/PC/ProjC authority, or the rule that accepted CUT correction requires a new CUT.

V1 does not claim automatic HA. Loss of the sole Writer host before a local accepted commit reaches the Git remote remains an operational backup/restore limitation. Push remains independent of CUT acceptance unless separately changed by an Owner decision.

Authorization remains limited to WP-0 analysis/design/documentation in Idevance/dev-ai-om. No congition source/tests, database/schema, API/MCP, deployment, CUT Protocol V1 wire freeze, implementation PR or merge is authorized. DEV-TASK-068 remains In Review pending independent review and Owner acceptance.


## 15. V0.5 execution record — 2026-12-18

- Owner confirmed the Single-Product / Single-Directory / Single-Writer V1 scope. The exact scope amendment is [DEV-TASK-068 V0.5 Owner Scope Amendment](DEV-TASK-068-V0.5-负责人-scope-amendment-2026-12-18.md).
- V0.5 candidate: [ROOMKIT Cognition Service Integration Contract Candidate V0.5](../../认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md).
- Author self-review: [DEV-REVIEW-068 V0.5](../评审/DEV-REVIEW-068-v0.5-RoomKit-认知-集成-契约-author-自身-review-2026-12-18.md), PASS WITH CONDITIONS; not independent.
- Independent review request: [DEV-REVIEW-068 V0.5](../评审/DEV-REVIEW-068-v0.5-RoomKit-认知-集成-契约-review-request-2026-12-18.md), ready; reviewer not assigned.
- V0.4 distributed multi-host requirements are deferred, not V1 blockers. V0.5 retains local journal/recovery, exact manifest/staged-tree verification, trusted operation envelopes, Git-only synchronization and fail-closed integrity behavior.
- No congition source/tests, database/schema, API/MCP, deployment, CUT Protocol V1 wire freeze, implementation PR or merge was performed or authorized. Task remains In Review pending independent review and Owner acceptance.
- 2026-12-18: **Independent design review DEV-REVIEW-068-V0.5-IND completed** — reviewer independent AI review agent (not the candidate author), target blob `02c2e0b1aa3477edc25506b851b0a841dbaca43e` (verified via `git rev-parse` on `origin/main@c1b642a2` and GitHub REST API), verdict **PASS WITH CONDITIONS**. The Owner Single-Product / Single-Directory / Single-Writer scope is faithfully executed; no V0.4 distributed residue found; V4-01…V4-07 dispositioned (V4-02/03/06/07 correctly deferred, V4-01/04/05 acceptably simplified). Findings V5-01 (P1: single-Writer exclusivity lacks a resource-enforced ownership-token/restart-termination requirement) and V5-02…V5-06 (P2: local-correctness reinstatements — per-process single-Workspace rule, per-kind recovery predicates and staged verification, commit identity binding, recorded synchronization base, recovery allowlist + digest-verified HEAD pre-image), V5-07/V5-08 (P3). Conditions C1–C6 are candidate-text amendments required before implementation-design sign-off; C7 folds into implementation design; C8 is an optional Owner status note on the architecture baseline. Result: [DEV-REVIEW-068-V0.5-IND](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-independent-review-result-2026-12-18.md). Task remains **In Review**; V0.5 remains DRAFT pending Owner decision on the conditions; no implementation, DB selection, protocol freeze or deployment is authorized.
- 2026-12-18: **Owner authorized the fix ("授权修复问题"); conditions C1–C7 applied in place to Candidate V0.5** — blob `02c2e0b1aa3477edc25506b851b0a841dbaca43e` → `0a93f3803bec864a609d535bc8a840ae593cd6af` (+32/−9): resource-enforced single-Writer ownership token + restart termination gate + stale-process rejection (§2.1/§6), one-write-capable-Workspace-per-directory-per-process (§4), per-kind idempotency predicates and per-kind staged verification (§6/§7), commit identity binding (§7), recorded synchronization base + pre-CUT clean-state check (§7), recovery allowlist + digest-verified pre-image (§6/§8), duplicate-operation integrity rule (§6), conformance additions §12(19)–(22), and amendment records in §13/§14. No distributed requirement reintroduced; CUT Protocol V1 untouched; source baseline unchanged. C8: one clearly-labeled V1 operating-model note added to [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) §16. Amendment verification: [DEV-REVIEW-068-V0.5-amendment-verification](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-amendment-verification-2026-12-18.md). V0.5 remains **DRAFT pending Owner acceptance**; implementation still requires a separate authorized Task.


## 16. V0.5 R1/R2 targeted revision — 2026-12-18

- The Owner directed two targeted precision fixes to the amended V0.5 candidate text (R1/R2 dispatch, 2026-12-18). They refine the applied C1/C6 amendment wording only; no Owner V1 scope decision, product topology, CUT Protocol V1 semantics or source baseline changed. Authorization remains WP-0 design/documentation only.
- **R1 — single-Writer ownership-token semantics (§2.1, §6; review condition C1 / finding V5-01 as applied).** The token must be a genuine OS-managed exclusive resource, not a lock-file existence check; the handle is held for the Writer's lifetime and never released while write side effects remain possible; unexpected handle loss immediately disqualifies the Writer; every write side-effect boundary (filesystem mutation, journal append, Git operation, terminal-state persistence) re-verifies current ownership and fails closed when it cannot be confirmed; Writer identity binds to the currently valid handle — a PID or journal identity string alone never proves ownership; a new Writer's acquisition proves only that the previous Writer lost write qualification, and "process termination" may be stated only when independently proven; no cross-host lock, distributed lock, fencing, Writer election or automatic takeover is introduced. Conformance §12(19) aligned.
- **R2 — recovery pre-image semantics (§8; review condition C6 / finding V5-06 as applied).** A path present in the recorded synchronization base yields a digest-verified base blob as the recovery pre-image; a path absent at the base makes that absence the legitimate pre-image, with no read from a nonexistent blob; the current state must be verified against the expected pre-image and the journaled recovery preconditions before any recovery action; mismatched, unprovable or ambiguous state enters recovery_blocked; no guessing, silent overwrite, automatic version substitution or history rewrite; per-kind consistency for create/replace-edit/delete/move and the intra-CUT journal post-image pre-image source are stated. Conformance §12(21) aligned.
- Revised candidate blob: `7e1c50e0ebb5f492ee00f7a584f7dde4ace30a31` (commit `60f5403`; prior amended blob `0a93f380…`). Fixer-side verification: [DEV-REVIEW-068-V0.5 R1/R2 revision verification](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-revision-verification-2026-12-18.md) — a self-check by the revision session, **not** an independent review.
- The [V0.5 independent review request](../评审/DEV-REVIEW-068-v0.5-RoomKit-认知-集成-契约-review-request-2026-12-18.md) was updated so the next independent re-review targets the current amended blob and explicitly checks the R1/R2 semantics. No author self-check is presented as an independent review conclusion.
- V0.5 remains **DRAFT / pending independent re-review and Owner acceptance**; DEV-TASK-068 remains **In Review**. No congition source/tests, database/schema, API/MCP, deployment, CUT Protocol V1 wire freeze, implementation PR or merge was performed or authorized. Implementation still requires a separate authorized Task.


## 17. V0.5 R1/R2 follow-up revision — 2026-12-18

- Owner directed a final documentation-only follow-up to close two remaining precision gaps identified after the prior R1/R2 revision. Authorization remains WP-0 documentation only in `Idevance/dev-ai-om`.
- **R1 — operation-scoped ownership guard (§2.1, §6, §12(19)).** The ownership handle is encapsulated by one controller; every side effect requires an operation-scoped guard whose acquisition/in-flight registration is atomic with orderly shutdown; the guard pins the OS handle through the complete side-effect boundary and required immediate evidence. Shutdown closes the guard gate, drains in-flight guards and durable completion evidence, then releases the handle. Unexpected handle loss closes the gate, stops the Writer on an unproven in-flight outcome and blocks recovery until orderly quiescence or independently proven prior-process termination. New Writer acquisition alone proves neither process termination nor in-flight-effect completion.
- **R2 — move two-path recovery contract (§8, §12(21)).** Move now requires source-present with expected digest and destination-absent as its exact before-state; its exact after-state is source-absent and destination-present with expected digest. A destination already present in the synchronization base or created by an earlier operation in the same CUT rejects the move; no destination overwrite is allowed. All other source/destination pairs are ambiguous and enter `recovery_blocked`. This aligns with IV-COG-REWRITE-001 §16.1.2–§16.1.3.
- Updated candidate blob: `c6cdd06a4551d3375507cb7cb4fa75bf9b5a5704` (candidate revision commit `625b3cfb7ca4e94bbbab82b41f97c9c15b83f77f`). Follow-up fixer-side verification: [DEV-REVIEW-068-V0.5 R1/R2 follow-up revision verification](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-followup-revision-verification-2026-12-18.md); it is explicitly not an independent review.
- Independent review request updated with the stronger R1 guard/check-use and R2 move-pair questions. DEV-TASK-068 remains **In Review**; V0.5 remains **DRAFT / pending independent re-review and Owner acceptance**. No implementation authorization is created.
- No congition source/tests, database/schema, API/MCP, deployment, CUT Protocol V1, implementation PR, merge or Task closure was performed.



## 18. V0.5 R1 orderly-quiescence proof amendment — 2026-12-18

- Owner directed a documentation-only clarification of the remaining R1 replacement-recovery proof gap. The candidate now defines a controller-generated `WriterQuiesced` terminal journal record, rather than leaving "orderly shutdown/quiescence record" as an undefined phrase.
- The record is created only after the guard gate is permanently closed, every in-flight guard and side-effect capability has drained, and all required completion evidence is durable. It is emitted through a controller-only shutdown-finalization path while the genuine OS ownership handle remains held; the record must cross the journal durability boundary before handle release.
- The record binds product/canonical-directory identity, journal identity, unique Writer-instance generation, final durable journal sequence, final completed-operation sequence and completion watermark. It attests gate closure, zero in-flight guards, no remaining side-effect capability and durable completion through the watermark. A replacement must acquire the OS resource and validate the intact terminal record for the prior Writer generation, matching identities, sequence/watermark consistency and absence of later records attributed to that prior generation before relying on orderly quiescence. Subsequent journal records may belong to the replacement generation only after token acquisition and proof validation.
- Unexpected ownership-handle loss is distinct: the failed Writer cannot fabricate a quiescence record. Recovery then remains blocked until prior-process termination is independently proven. Missing/torn/stale/mismatched/non-terminal/inconsistent records, PID, timeout, ordinary journal identity and token reacquisition alone are insufficient.
- Candidate V0.5 updated from blob `c6cdd06a4551d3375507cb7cb4fa75bf9b5a5704` to `6a3848e66b44ac17bcbc4c4048c1a73f04c90cd7` (commit `e664c4e7bb4a1bd0a5f03966b38e69681429d065`). Independent review request updated to target the exact new blob and adds mandatory crash-boundary, proof-integrity and post-release side-effect questions.
- This amendment is documentation-only. It does not change Owner V1 scope, product topology, CUT Protocol V1, source baseline or implementation authorization. DEV-TASK-068 remains **In Review**; V0.5 remains **DRAFT pending independent re-review and Owner acceptance**. No source/tests, database/schema, API/MCP, deployment, implementation PR, merge or Task closure was performed.


## 19. Owner-directed R1 simplification — 2026-12-18

- The Owner determined that the V0.5 R1 ownership proof had become unnecessarily complex for the confirmed V1 single-Writer model.
- Current R1 contract: one OS-managed exclusive lock per product directory, held for the Writer process lifetime. A second Writer must fail to acquire the lock and refuse to write. Orderly shutdown stops accepting new requests, waits for the current operation and its required journal completion evidence to become durable, then releases the lock. After process crash, the OS releases the lock; a replacement acquires it before journal recovery. If a running Writer unexpectedly loses lock ownership, it must stop and exit before recovery proceeds.
- Remove from current V1 requirements: WriterQuiesced journal record, shutdown-finalization guard, Writer-generation terminality, final sequence binding and completion watermark. These are not implementation or review requirements.
- R2 move two-path before/after-state requirements remain unchanged.
- The prior §18 quiescence-proof amendment remains in the append-only history but is superseded by this section. The current candidate is 9540faf26009915649afd211cd3061dc45baf76d; the independent review request must target this exact blob and review only the simplified R1 plus retained R2 rules.
- Status remains **In Review**. This documentation update does not grant implementation authorization or constitute Owner acceptance; independent re-review is still required.


## 20. V0.5 independent R1/R2 re-review — 2026-12-18

- Independent re-review DEV-REVIEW-068-V0.5-R1/R2-IND-RE of exact candidate blob `9540faf26009915649afd211cd3061dc45baf76d` (HEAD `c0bab94f476ea059d59183973d5abbe8d68caf6b`): **PASS WITH CONDITIONS** — the Owner-directed R1 simplification (one process-lifetime OS exclusive lock plus orderly drain) is faithfully executed and achievable with real OS primitives; R2 move two-path recovery is correctly retained and consistent with IV-COG-REWRITE-001 §16.1.2–§16.1.3; no BLOCKER and no MAJOR findings.
- Findings: F-1/F-2/F-3 (MINOR documentation precision) and observations O-1/O-2 (no change required; not applied). Fixes applied by the executor session as documentation-precision-only changes (no mechanism, scope, protocol or Owner-decision change): fix commit `17fa451` on the pre-rename path, re-landed byte-identical (candidate blob `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`) as commit `b3651f19` at the renamed path docs/认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md after the 2026-12-18 translation wave renamed docs/cognition/ on origin/main.
- Targeted re-review by the same independent reviewer: F-1/F-2/F-3 all RESOLVED; no new problems (one non-blocking N-1 forward link resolved by archiving the full report at the linked path); final verdict for blob `f99cdfe6` = **PASS** (conditions discharged).
- Full report: [DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18.md).
- Status at the time of the review: V0.5 remained **DRAFT pending Owner acceptance**; DEV-TASK-068 remained **In Review**. This historical review record did not itself authorize implementation, database/schema, API/MCP, deployment, CUT Protocol V1 freeze, implementation PR, merge or Task closure.


## 21. Owner acceptance of V0.5 design — 2026-12-18

- The Owner formally accepts the DEV-TASK-068 WP-0 V0.5 design baseline following the independent R1/R2 review and same-reviewer targeted re-review final verdict **PASS**.
- Accepted Candidate: [RoomKit Cognition Service Integration Contract Candidate V0.5](../../认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md). The reviewed pre-acceptance content was blob `1174aba9eee8f4857643a42400b6f8e7bca2f127`; the Owner-acceptance status amendment is recorded at candidate blob `c4a42e4dfb5f06e50e78bd5a86b49196a4e48901`.
- Independent review evidence: [DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18](../../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18.md), including Part B initial findings, Part C minimal fixes and Part D same-reviewer targeted re-review.
- The three MINOR findings F-1/F-2/F-3 are resolved; O-1/O-2 remain non-blocking observations and were intentionally not converted into additional requirements.
- **Task status: Accepted.** This records acceptance of the WP-0 design deliverable; it does not mark the Task Completed.
- **Authorization remains limited to the accepted design/documentation in `Idevance/dev-ai-om`.** No implementation is authorized. Any implementation work requires separately registered and activated implementation Task(s), explicit Owner authorization, and completion of the applicable design-first and protocol gates.
- Bounded implementation-design follow-ups remain open and must be resolved in the appropriate future Task: concrete OS lock primitive/platform ownership-loss semantics; host-local evidence for prior-process exit; and exact Git staging/commit drain boundary. These do not reopen or block acceptance of the V0.5 design baseline.
- No source/tests, database/schema, API/MCP, deployment, CUT Protocol V1 freeze, implementation PR, merge or runtime change is authorized by this acceptance.
