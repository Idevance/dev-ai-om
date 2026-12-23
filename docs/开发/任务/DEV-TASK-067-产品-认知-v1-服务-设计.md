# DEV-TASK-067 — Product Cognition V1 Service Domain and Persistence Design

- Task ID: `DEV-TASK-067`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN`
- Status: **Completed**（设计交付 + 正式独立评审 PASS WITH FOLLOW-UP + Owner 决策闭环 DEV-决策-015/016/017，候选已批准；PC 服务实现属独立任务）
- Authorization: **Authorized** — bounded PC V1 analysis/design/documentation in `Idevance/dev-ai-om` only; no PC service implementation is authorized
- Last Updated: `2026-12-23`
- Owner: Idevance Owner / Project Control Session
- Execution Links: Design work activated by Owner instruction on 2026-12-17; central design artifacts only; no `Idevance/congition` source changes
- Result Directory: `result/DEV-TASK-067/` — create when durable design/review artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `IV-COG-REWRITE-001`, `IV-COG-REWRITE-002`, CUT Protocol Baseline V1, Product Cognition (PC) domain baseline
- Source baseline: `Idevance/congition/main@4cfb019dc68e16a24d22d857da4e26b599bd5d46` (reverified 2026-12-23; three commits after the prior `3cb4b9b8` audit baseline, adding the DEV-TASK-127 pc-catalog content-model library; no KB/PC/ProjC service API); governing architecture and Owner decisions in `Idevance/dev-ai-om`

## 1. Objective

Produce a first-principles, PC-specific V1 service design for the independent rewrite in `Idevance/congition`. The design must translate the Owner-confirmed PC authority boundary into a coherent domain model and operating contract, and decide whether any supporting persistence beyond canonical Markdown + Git is justified.

This Task is a **design-only successor** to the cancelled ai-pm Product PC WP1-A work. It does not inherit or approve Migration 0068, the `pcprod.*` schema, its 19-table inventory, PostgreSQL, or any legacy API/runtime contract.

## 2. Scope

1. Revalidate PC's product-owned semantic scope and its boundary with ProjC, KB, Requirements, Design/ADR and AI-PM Task/Delivery domains.
2. Define PC's conceptual object inventory, stable identity, object lifecycle, revision/supersession semantics and typed relationship model. Distinguish PC-owned product facts from references to ProjC-owned technical facts.
3. Design the canonical Markdown/Git representation:
   - service-local PC repository and directory organization;
   - document/object file shape and metadata/front-matter requirements;
   - exact revision and commit provenance;
   - navigation/index strategy and validation rules.
4. Design PC's protected proposal, human decision, publication and historical lookup workflow. Preserve the rule that AI/Agent/service identities may prepare proposals but cannot impersonate a human or perform protected confirmation/publication.
5. Define PC's CUT processing boundary: PC independently evaluates each delivered CUT, accepts/discards/fails under CUT V1, and commits accepted canonical Markdown changes before reporting `accepted`.
6. Evaluate persistence options from first principles **within the fixed authority rule**:
   - Markdown + Git only;
   - optional rebuildable metadata/index/projection store;
   - any other supporting component only if its purpose, consistency and recovery model are justified.
   If a database is proposed, define exactly which derived/workflow facts it may hold, how it is rebuilt/reconciled, and why it does not become a competing authority. Database selection remains open until this design is reviewed.
7. Define the read/retrieval and relationship-resolution approach, including exact revision pinning and cross-service references.
8. Identify concurrency, idempotency, crash recovery, commit/push, projection rebuild and operational observability requirements at the design-contract level.
9. Reuse legacy PC/PR #64/WP1-A findings only as candidate evidence; classify each adopted, rejected or still unresolved with rationale.

## 3. Non-goals

- No implementation, source-code changes, schema, DDL, migrations, database selection or database access.
- No API/MCP wire contract freeze, deployment topology, production operation, data migration, backfill or cutover.
- No direct port or mechanical adaptation of ai-pm `pc.*`, `pcprod.*`, `projc.*`, `ai.cognition_*` schemas, Migration 0068, or their tests.
- No change to KB V1 or ProjC domain/service design; no shared cognition object model or fourth cognition authority.
- No changes to the in-progress `cognition-fs` / RoomKit filesystem implementation or its Task branches. Treat the approved file-operation boundary as a dependency/adapter contract, not a place to add PC domain authority.
- No changes to CUT V1, central architecture precedence or Owner-confirmed security boundaries.
- No reopening of the fixed Markdown + Git canonical-content decision or the three-independent-Git-repositories topology.

## 4. Inputs and constraints

Governing sources:

- [IV-COG-REWRITE-001 — KB / PC / ProjC Independent Rewrite Architecture Baseline V1](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- [IV-COG-REWRITE-002 — DEV-TASK-066 / PR #64 Authorization Reconciliation](../../治理/决策/IV-COG-重构-002-DEV-TASK-066-PR64-对账-2026-12-17.md)
- [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)
- [Product Cognition domain record](../../认知/产品-认知.md)
- [Product-scoped PC Data Model V1](../../设计/产品-范围限定-PC-数据-模型-V1.md) — historical/candidate input only
- [Idevance Product Cognition Architecture V1](../../设计/IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md) — historical/candidate input only
- [Product PC WP-1/WP-2 implementation package](../../designs/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-TASK-PACKAGE-V1-2026-12-16.md) and PR #64 evidence — historical/candidate input only

Fixed architecture constraints from IV-COG-REWRITE-001:

- PC owns Product-level meaning and structure; ProjC owns Project/repository technical cognition; KB owns reusable knowledge documents.
- Markdown in Git is the canonical authority for PC content and history. The PC service owns its independent Git repository.
- Any database is optional supporting/rebuildable infrastructure; no dual-primary content authority is permitted.
- PC retains its own protected human-decision/publication requirements. A user-confirmed CUT is permission to evaluate/process, not automatic approval of a protected PC decision.
- Each cognition service independently evaluates every CUT; AI-PM does not pre-classify domain relevance.
- Shared infrastructure remains domain-neutral and cannot own PC semantics or publication state.

## 5. Deliverables

1. [PC V1 Service Design — First-Principles Candidate](../../认知/PC-V1-服务-设计-候选-2026-12-17.md) (DRAFT; independent review and Owner decisions pending).
2. PC object/relationship inventory with ownership, identity, revision and evidence semantics.
3. Markdown/front-matter and exact-revision reference proposal, including examples.
4. Proposal → human decision → publication state model and protected-operation matrix.
5. Persistence-options decision analysis with a clear recommendation, explicit trade-offs, rebuild/reconciliation model and unresolved decisions. Do not select a database by assumption.
6. Retrieval/index and cross-service reference design.
7. Legacy-evidence disposition matrix, including PR #64/WP1-A findings and the `canonical_path` duplication defect as a historical finding rather than a required schema shape.
8. [Independent review request DEV-REVIEW-067](../reviews/DEV-REVIEW-067-pc-v1-service-design-candidate-review-request-2026-12-17.md) and a list of decisions requiring explicit Owner confirmation.

## 6. Verification baseline

- **Source baseline:** `Idevance/congition/main@4cfb019dc68e16a24d22d857da4e26b599bd5d46`, re-verified 2026-12-23. Compared with the prior `3cb4b9b8` audit baseline, three commits add DEV-TASK-127's `pc-catalog` content-model library (entry/frontmatter/index/model/loader, seed fixtures and tests) plus Cargo workspace metadata. `pc-catalog` explicitly states it is not the PC service, does not consume CUT and exposes no service API; it is a content-model/validation/loader library. No KB/PC/ProjC service API or service implementation was identified. The reviewer must inspect this delta and must not treat `pc-catalog` as an established PC service or Explorer provider. `cognition-fs` remains a low-level file-operation adapter and must remain untouched.
- **Architecture baseline:** IV-COG-REWRITE-001 is Owner-confirmed; IV-COG-REWRITE-002 cancels the former ai-pm WP1-A implementation authorization.
- **Design verification:** every proposed element must map to a fixed architecture invariant or be explicitly marked as a new decision requiring Owner review. Show alternatives and trade-offs for genuinely open choices.
- **Boundary coverage:** PC vs ProjC; PC vs KB; PC vs Requirements/Design/ADR; PC vs AI-PM Task/Delivery; human vs AI/service decision authority; service-local vs shared infrastructure.
- **Content authority coverage:** Markdown/Git canonical writes; immutable history/provenance; no dual-primary; optional database rebuild/reconciliation; exact revision pins; independent Git repository.
- **Lifecycle coverage:** draft/proposal, human decision, publication, supersession, historical lookup, rejected/discarded CUT, retries, idempotency and recovery.
- **Security coverage:** no AI/service protected approval; no caller-supplied actor identity; no cross-service write authority; references do not transfer endpoint ownership.
- **Evidence coverage:** cite exact source revisions and classify facts, legacy assumptions, adopted candidate inputs, rejected inputs and unknowns.
- **Baseline provenance:** central documents and congition main checked 2026-12-17. Reconfirm all source refs before dispatch and before review.

## 7. Acceptance criteria

- [x] PC's authority and domain boundaries are explicit and consistent with IV-COG-REWRITE-001.
- [x] The design does not copy the PR #64 19-table schema or assume PostgreSQL/SQLx.
- [x] Markdown + Git remains the sole canonical authority for PC cognition content and content history.
- [x] Any proposed database or index is demonstrably rebuildable and cannot override canonical content.
- [x] Stable identity, revision, exact commit provenance, relationships and cross-domain references are specified.
- [x] Protected human decision/publication semantics are explicit and fail closed for AI/service identities.
- [x] CUT handling is consistent with CUT V1 and does not add an unauthorized second gate.
- [x] All material alternatives, trade-offs, assumptions, unresolved decisions and rejected legacy inputs are recorded.
- [x] Independent design review is completed; Owner decisions are listed separately from reviewer findings.
- [x] No implementation, schema, migration, API, deployment or production operation is performed under this Task.

## 8. Dependencies and risks

- Dependencies: IV-COG-REWRITE-001; IV-COG-REWRITE-002; CUT Protocol V1; PC domain and product-scope records; cognition-fs file-operation contract as it stabilizes.
- Risks: legacy WP1-A physical design may bias the new design; historical domain records may contain superseded assumptions; optional persistence could accidentally become a second authority; PC/ProjC boundaries may blur around product feature ↔ repository implementation links.
- Mitigation: first-principles review, explicit legacy disposition matrix, exact source provenance, independent review and Owner approval of new decisions.

## 9. Authorization boundary

- Authorized actions: Read-only analysis of governing sources and `Idevance/congition`; author/update PC V1 design documents and this Task record in `Idevance/dev-ai-om`; request independent design review when candidate is ready.
- Prohibited actions: changes to `Idevance/congition` source, branches or PRs; code, schema, migrations, API or database implementation/selection; production/shared database access; merge, release, deployment or data movement.
- Authorization source: Owner instruction “推进下一步” on 2026-12-17, following registration of this exact bounded design Task; interpreted narrowly as authorization for PC V1 analysis/design/documentation only. IV-COG-REWRITE-002 §4.4's separate-task requirement remains satisfied.
- Stop conditions: any attempt to reopen fixed architecture decisions, select a database without Owner review, change cognition-fs, or turn this Task into implementation requires a separate Owner decision.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-17 | Project Control Session | Registered the bounded PC service-design successor as Proposed / Not Authorized | IV-COG-REWRITE-002; congition main baseline `fe8f7001` |
| 2026-12-17 | Idevance Owner / Project Control Session | Activated bounded PC V1 analysis/design/documentation only; implementation remains prohibited | Owner instruction “推进下一步” in the conversation; exact scope §9 |
| 2026-12-17 | Project Control Session | Delivered first-principles PC V1 design candidate; not frozen or Owner-approved | [PC V1 Service Design Candidate](../../cognition/PC-V1-SERVICE-DESIGN-CANDIDATE-2026-12-17.md), current target commit `1ad6a624914701d69ea2e87f398482c6581e4893` (candidate blob `a2a80961fb891ba31b26bb786573a01ce11d8a05`) |
| 2026-12-17 | Project Control Session | Prepared independent review request; review not yet performed | [DEV-REVIEW-067 request](../reviews/DEV-REVIEW-067-pc-v1-service-design-candidate-review-request-2026-12-17.md), review request refresh commit `804f1f492168d55c9d8f513de5afd873b99906d6` |

## 11. Status log

Append-only.

- 2026-12-17: Created as **Proposed / Not Authorized** under IV-COG-REWRITE-002 §4.4.
- 2026-12-17: Owner instructed “推进下一步”; transitioned to **In Progress / Authorized** for bounded PC V1 analysis/design/documentation in `Idevance/dev-ai-om` only. PC service implementation remains unauthorized.
- 2026-12-17: First-principles PC V1 design candidate delivered; independent review and Owner decisions remain pending.

## 12. Completion / closure

Do not mark **Completed** until the design package, independent review and required Owner decisions are recorded. Any implementation requires a separate Task and explicit authorization.

- 2026-12-23: Refreshed DEV-REVIEW-067 to the current candidate/source baselines; the review remains pending a genuinely independent reviewer. No implementation repository was changed.

- 2026-12-23: Current candidate/source baselines reverified; DEV-REVIEW-067 adversarial review report delivered with verdict **CHANGES REQUIRED** (F-01 BLOCKER; F-02–F-07 MAJOR). Review was explicitly **NOT INDEPENDENT** because the reviewer participated in earlier design coordination; formal independent-review gate remains unsatisfied. Report: `result/DEV-TASK-067/DEV-REVIEW-067-PC-V1-SERVICE-DESIGN-REVIEW-REPORT-2026-12-23.md`. No implementation changes.


- 2026-12-23: Applied a documentation-only remediation to the PC V1 candidate for review findings F-01–F-07. The candidate now defines a non-circular publication anchor (manifest members bind path/blob OIDs; the containing commit OID is stored externally after commit), a versioned canonical hash preimage proposal, conservative full-snapshot membership exit semantics, fail-closed Team authorization rechecks, protected-decision/CUT pending behavior, PC-to-AI-PM Task request ownership/idempotency, and cognition-fs adapter/token boundaries. Owner-controlled lifecycle, canonicalization, Team-change, and transport choices remain explicitly open. Candidate commit: `5e51da29f2bf3c32b5ea44a6414a3be9374a5c89`; blob: `2a99fd03b797e655e76f27b33fbb3fa12fdc9bc2`. No source code, API, schema, migration, branch, or implementation repository was changed. Independent review and Owner design acceptance remain outstanding.


- 2026-12-23: Follow-up hardening of the remediation: replaced underspecified “canonical JSON” language with a concrete RFC 8785 JCS candidate and explicit path/OID/time rules; added required cross-language golden vectors; specified Git-reachable immutable Proposal snapshot members; separated snapshot paths from intended canonical paths; clarified that publication commit parent may include intervening proposal/decision-only commits while Product version CAS must still match the exact expected base; and added crash recovery/idempotency rules for the post-commit/pre-receipt window. Candidate latest commit: `deb2a904a43bdd4a0dab369892c32778725ad165`; blob: `4d1cd2554166ec53792032295f4250c0798f13ce`. Documentation-only; no implementation authorization.


- 2026-12-23: Refreshed the PC design source baseline to congition/main @ `4cfb019dc68e16a24d22d857da4e26b599bd5d46`. The three-commit delta adds the DEV-TASK-127 pc-catalog content-model library, not a PC service or provider read API. Updated the candidate's §14.7 evidence accordingly. Latest PC candidate blob: `c6e0e6f0bcfbae63a3fd861b0caa0249c8fe3ac5`. Formal independent review and Owner design acceptance remain outstanding; no implementation authorization.


- 2026-12-23: DEV-TASK-127 PC shared-capability catalog content-model library is now In Review: implementation merged into congition/main, independent review final PASS, CI run `51296176622` success, Owner final acceptance pending. This is supporting library evidence only; it does not establish the PC service, CUT consumer or Explorer provider API. PC design candidate updated to reflect this status; latest candidate blob `c6e0e6f0bcfbae63a3fd861b0caa0249c8fe3ac5`.
