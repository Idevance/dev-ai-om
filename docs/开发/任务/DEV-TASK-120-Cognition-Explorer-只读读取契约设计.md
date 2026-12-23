# DEV-TASK-120 — Cognition Explorer V1 只读读取契约与 CUT 边界设计

- Task ID: `DEV-TASK-120`
- Goal: `DEV-GOAL-001` — 持续开发与完善 AI-PM
- Type: **DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION**
- Status: **In Progress**
- Authorization: **Authorized — bounded read-only source inspection, logical read-contract design and central documentation only**；Owner 2026-12-22 “go”。
- Last Updated: `2026-12-22`
- Owner: Idevance Project Owner；AI-PM 产品治理负责协调
- Execution Links: None — design task; no implementation branch/PR authorized
- Result Directory: `result/DEV-TASK-120/` — create only when durable review/evidence artifacts are produced and the exact path is separately authorized
- Related Requirements / Work Items / Milestones / WorkPackages: Cognition Explorer V1 Figma design acceptance; IV-COG-REWRITE-001; CUT Protocol V1
- Source baseline:
  - `Idevance/dev-ai-om/main@7ebfddfede4f81165580575603f3463b6f68fcb6` (current HEAD verified 2026-12-22)
  - `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` (current HEAD verified 2026-12-22)
  - Figma `ai-pm`, page `385:3689`, frames `385:3690`, `385:3722`, `385:3761`, `385:3800`

## 1. Objective

Produce an Owner-reviewable V1 design for Cognition Explorer's **read-only data access boundary** across KB, PC and ProjC, aligned with their independent authority models and the confirmed CUT behavioral baseline.

The design must make it impossible to mistake Explorer reads for direct domain editing. Any change to KB/PC/ProjC facts remains routed through AI-PM's user-confirmed CUT workflow; each domain independently decides whether and how to consume a confirmed CUT.

## 2. Scope

- Re-load the complete KB, PC and ProjC indexes and relevant domain documents, plus Goal/Task/design/protocol and technical-decision baselines; record exact revisions and document status.
- Perform bounded, read-only source/repository inspection of `Idevance/congition` to establish what is actually present. Treat the three cognition service bodies and their read APIs as **not implemented** unless current default-branch evidence proves otherwise.
- Define the logical read responsibilities and minimum query capabilities of each domain independently:
  - KB: document discovery/navigation, search, Markdown read, tags, in-document provenance references and Git history references.
  - PC: Product-scoped structure/navigation, object detail, Product-owned relationships, and explicit status/revision semantics.
  - ProjC: Project/repository-scoped technical objects, modules, typed relationships, object detail and Git evidence/history references.
- Define the Overview read composition boundary: whether AI-PM composes the three independent read results, or uses a domain-neutral read aggregator; preserve source ownership and per-domain authorization.
- Define the frontend consumption boundary: AI-PM frontend consumes service-owned read contracts; it never reads cognition Git repositories directly and never treats search/index/graph projections as authoritative content.
- Define access-control requirements at the service boundary, including Tenant/Team isolation, Product scope for PC, Project scope for ProjC, and the rule that a relationship/reference is not authorization.
- Define the CUT governance boundary in the design: Explorer exposes no domain mutation operation or CUT approval/dispatch control. AI-PM owns CUT identity/content lifecycle and user confirmation; confirmed CUTs go to all three domains; each domain independently decides. CUT confirmation does not bypass PC/ProjC protected human decision/publication requirements.
- Map the four Figma views (visual self-check complete; Owner design acceptance pending) to the logical read capabilities and identify all illustrative content that must be replaced by real API data later.
- Identify unresolved service-specific design dependencies, protocol TBDs, migration gaps and decisions that must be resolved before any API contract is frozen.

## 3. Non-goals

- No service code, frontend code, API endpoint/DTO implementation, database schema, migration, tests, deployment or runtime changes.
- No direct writes to KB, PC or ProjC, and no bypass around CUT.
- No creation, confirmation, dispatch, freeze or consumption of a CUT as part of this task.
- No approval or freeze of CUT Protocol V1 wire-level bindings; its transport, authentication, schemas, digest serialization, reservation expiry, callbacks and conformance details remain governed by that protocol's open-item list.
- No new shared cognition object model, shared domain lifecycle, global conflict resolver, global deduplication, cross-domain write transaction or fourth cognition authority.
- No direct Git access from the frontend and no assumption that any cognition service read API already exists.
- No further Figma visual expansion unless a concrete design defect blocks mapping the accepted screens to read responsibilities.
- No implementation Task creation or dispatch. A later implementation Task requires a separate Owner decision after the design is reviewed and accepted.

## 4. Inputs and constraints

### Governing sources loaded

- `docs/认知/README.md` — three-domain index and ownership/navigation.
- `docs/认知/加载-策略.md` — mandatory KB/ProjC/PC context loading and source provenance discipline.
- `docs/认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md`, baseline ID `IV-COG-REWRITE-001` — Owner-confirmed architecture direction; detailed service contracts remain design work.
- `protocol/CUT-PROTOCOL-BASELINE-V1.md`, protocol ID `IVP-AI-PM-COGNITION-CUT-001` — Owner-confirmed behavioral baseline, **Proposed**, wire-level bindings TBD.
- `docs/认知/KB-V1-设计-基线.md` — Owner-confirmed KB V1 design direction; service/API details remain open.
- `docs/认知/PC-V1-服务-设计-候选-2026-12-17.md` — **DRAFT**, not an approved implementation contract.
- `docs/认知/PROJC-数据-模型-与-治理-基线-V1.md` — migrated ProjC domain/model baseline with open details and a documented PostgreSQL-to-Markdown/Git authority migration gap.
- `docs/认知/产品-认知.md` and `docs/认知/项目-认知.md` — domain/history references; legacy implementation details do not constrain the clean rewrite.
- `docs/认知/KB-PC-PROJC-使用-文档-V1.md` — **Draft**, usage-oriented CUT narrative; does not create new wire behavior.
- `docs/治理/技术-决策-基线-登记册.md` — approved index of mandatory technical methods.
- `docs/治理/功能-开发-工作流.md` and `docs/开发/任务/任务-模板.md` — development workflow and Task requirements.
- `Idevance/congition/README.md` and `AGENTS.md` — clean rewrite, design-first/audit-first, central documentation authority, no implementation until service contracts are designed and explicitly authorized.

### Binding invariants

- KB, PC and ProjC remain three independent cognition authorities with distinct domain models, Git histories, decisions and lifecycles.
- PC means Product Cognition; ProjC means Project Cognition.
- Canonical cognition content is Markdown in each service's own Git repository; Git commit history is the content-history authority. Search/index/graph/database projections are non-authoritative.
- PC is Product-scoped; ProjC is Project/repository technical cognition; KB owns reusable Documents and their provenance.
- Cross-domain references resolve to the owning domain and do not transfer ownership or grant access.
- All confirmed CUTs are broadcast to KB, PC and ProjC. AI-PM/LLM do not pre-classify or filter targets; domain decisions are independent.
- Explorer is read-only by architecture, not merely by hiding controls. No direct mutation API is to be exposed through Explorer.
- PC/ProjC protected human decision and publication requirements remain in force; CUT confirmation is not a substitute for those gates.

## 5. Deliverables

**D1 candidate V0.2 delivered:** [Cognition Explorer V1 — 只读读取契约候选 V0.2](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md) — incorporates the bounded DEV-REVIEW-078 P3 dispositions: P3-02 assigns functional owners to open decisions; P3-03 requires source domain/object/exact revision on Overview recent-update rows; P3-04 remains deferred to an explicit future service-contract and Owner decision. P3-01 spelling correction was already closed. DRAFT / Owner design acceptance pending; no API freeze or implementation authorization.

1. Read-only source audit record with exact repositories, branches/SHAs, relevant paths, observed capabilities and explicit unknowns.
2. Cognition Explorer V1 logical read-contract design, with separate KB, PC and ProjC responsibilities and no shared domain schema.
3. Overview aggregation design and service authorization/data-provenance rules.
4. Screen-to-read-capability mapping for the four Figma frames (visual self-check complete; Owner design acceptance pending).
5. CUT governance and prohibited-write boundary matrix.
6. Open-decision register and a readiness recommendation identifying which service-specific designs or protocol bindings must be completed before implementation.
7. Independent review request package and Owner-facing acceptance summary.

## 6. Verification baseline

- Source baseline is pinned in the header. The executor must re-check current `main` heads before inspection and stop on material drift.
- Verify service implementation reality from the exact `Idevance/congition` default branch; README statements alone are not implementation evidence if code contradicts them.
- Compare every proposed read responsibility against IV-COG-REWRITE-001, the KB V1 baseline, PC candidate status, ProjC domain baseline and CUT V1. Mark each source as Owner-confirmed, Draft/Proposed, historical or unknown.
- Verify that no proposed Explorer operation mutates cognition content, creates a CUT, confirms a CUT, dispatches a CUT, or bypasses service-owned authorization.
- Verify that each domain read remains separately authorized and that aggregation does not imply shared ownership or cross-domain access.
- Verify that the frontend never accesses Git directly and that any graph/search/index result is labeled as a derived read model with traceable owner references.
- Do not invent routes, field names, payloads, status values, authentication schemes or consistency guarantees where the owning service contract is not yet designed.
- Acceptance requires a traceability matrix from each Figma view to service read responsibilities, plus explicit disposition of every unresolved API/protocol dependency.

## 7. Acceptance criteria

- [ ] Exact source revisions and implementation reality are recorded for KB, PC, ProjC and the frontend target.
- [ ] KB, PC and ProjC read responsibilities are separately defined without a shared cognition object model.
- [ ] Overview composition preserves domain ownership and authorization.
- [ ] All four Figma frames map to the read contract, with illustrative data clearly distinguished from production data.
- [ ] Explorer has no direct edit/delete/approve/publish/CUT-confirm/dispatch capability, and no domain mutation API.
- [ ] Every confirmed CUT remains broadcast to all three domains, with independent service decisions; no global outcome/transaction is introduced.
- [ ] PC/ProjC protected decision/publication rules are preserved.
- [ ] Frontend-to-service boundary, authorization, provenance, freshness and error/partial-availability semantics are either designed or explicitly left TBD with a blocking rationale.
- [ ] Service-specific design gaps and CUT wire-level TBDs are not silently treated as approved or implemented.
- [ ] Independent review is PASS or PASS WITH CONDITIONS, and Owner accepts the design before any implementation Task is proposed for activation.
- [ ] Evidence is linked to exact commits, documents and review artifacts; residual unknowns and follow-up work are explicit.

## 8. Dependencies and risks

- Dependencies:
  - IV-COG-REWRITE-001 architecture baseline.
  - KB V1 service design baseline.
  - PC V1 service design candidate and any later Owner-approved replacement.
  - ProjC data/model/governance baseline and any later Owner-approved service design.
  - CUT Protocol V1; wire-level bindings remain open.
  - Cognition Explorer Figma page `385:3689`.
- Risks / blockers:
  - PC service design remains DRAFT.
  - ProjC Git/Markdown canonical-content migration remains a documented gap.
  - CUT Protocol V1 remains Proposed with transport/auth/schema/retry/conformance TBD.
  - Current cognition services/read APIs are not established by the repository skeleton.
  - Existing historical PC/ProjC docs and old ai-pm implementation must not be mistaken for the new service contracts.

## 9. Authorization boundary

- Authorized actions:
  - Read-only inspection of relevant GitHub repositories, branches, files, PR metadata and existing Figma design.
  - Create/update design and audit documentation in `Idevance/dev-ai-om` only, within this Task.
  - Prepare an independent review request and report design findings.
- Prohibited actions:
  - Any source code, test, schema, migration, API implementation or deployment change in any repository.
  - Any write to KB/PC/ProjC authoritative cognition content.
  - Any CUT creation/confirmation/dispatch/consumption or service write operation.
  - Any Figma changes beyond correcting a verified blocking defect.
  - PR creation/update/approval/merge, release, deployment, production/shared DB access or destructive operations.
  - Creating or activating implementation Tasks.
- Authorization source: Owner “go” in the Cognition Explorer design-acceptance conversation, 2026-12-22; scope is limited to discovery, analysis, logical design, review preparation and central documentation.
- Stop conditions: missing/contradictory governing source; source revision drift affecting scope/authority; unresolved Owner decision required to select behavior; any requirement to change code/schema/API/production state.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-22 | AI-PM coordination | Created Task under Owner “go”; bounded to read-only discovery and logical design; no implementation authority | Cognition Explorer Figma page `385:3689`; source baselines in header |
| 2026-12-22 | AI-PM coordination | Delivered D1 logical read-contract candidate V0.1; kept all wire-level API details TBD and implementation unauthorized | [Candidate V0.1](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.1.md); dev-ai-om commit `4e19d458ee3ea10378c28512d6b315fa4c37e60d` |

## 11. Status log

- 2026-12-22: Created as **In Progress / Authorized** for bounded read-only source inspection, logical read-contract design and central documentation only. Owner “go” authorizes this design phase; it does not authorize implementation, API/schema changes, CUT execution, PR/merge, release or deployment.
- 2026-12-22: Prepared and registered [DEV-REVIEW-078](../评审/DEV-REVIEW-078-Cognition-Explorer-只读读取契约-独立-设计-评审-请求-2026-12-22.md), pinning original D1 candidate blob `373ed3f1db492121e23bee9c10b85e7acf420eba`. Independent review returned **PASS WITH CONDITIONS**. P2-01 was remediated in candidate blob `46f502a57d2712875ec6b9bdeb21e3c6402540ed` (commit `c83ed9d40cced1813fa409d03334d1026a4763dd`); targeted independent confirmation and Owner design acceptance remain pending.

## 12. Completion / closure

Complete only after the design package has been independently reviewed and Owner acceptance is recorded. A later implementation Task, if needed, must be separately registered and explicitly authorized.


- 2026-12-22: Received independent review DEV-REVIEW-078-IND, verdict **PASS WITH CONDITIONS** (exact original target blob `373ed3f1db492121e23bee9c10b85e7acf420eba`). P2-01 found the phrase "visual acceptance ACCEPT WITH CONDITIONS" unsupported by a durable Owner acceptance record. Historical context confirms that wording was an assistant-authored visual self-check, not an explicit Owner acceptance. Remediation: candidate §9 now records author-side visual self-check only and keeps Owner design acceptance pending; P3-01 ProjC spelling corrected. The revised candidate is a new blob and requires targeted independent confirmation of P2-01 before Owner acceptance. Full review findings: 0 P1, 1 P2, 4 P3; architecture premises unchanged. Review verdict is advisory and does not authorize implementation.

- 2026-12-22: Prepared targeted confirmation request [DEV-REVIEW-078-R1](../评审/DEV-REVIEW-078-P2-01-定向独立确认请求-2026-12-22.md), pinned to revised candidate blob `46f502a57d2712875ec6b9bdeb21e3c6402540ed`. The returned same-reviewer report was explicitly **NOT INDEPENDENT**. Owner subsequently chose direct documentary remediation and waived the extra independent R2 confirmation; this is not reported as an independent PASS. No implementation authority is created.

- 2026-12-22: Added an erratum to the historical DEV-REVIEW-078 request: its “accepted frames” / “Figma visual acceptance” wording refers only to the four author-side visual self-check frames; it is not Owner design acceptance. R1's same-reviewer factual recheck was recorded as **NOT INDEPENDENT**; it is not represented as independent confirmation.
- 2026-12-22: Owner directed direct documentary remediation instead of recruiting another reviewer. P2-01's underlying false statement was removed from candidate blob `46f502a57d2712875ec6b9bdeb21e3c6402540ed`; the historical review request's remaining “accepted frames” shorthand was corrected by the erratum. **P2-01 documentation remediation: CLOSED by direct correction; no R2 independent-review gate will be pursued.** This closure does not change the original review verdict or constitute Owner design acceptance. Owner design acceptance remains pending; no implementation/API freeze authorization is created.


- 2026-12-22: Owner approved direct bounded documentary remediation instead of recruiting another independent R2 reviewer. P2-01 remediation is CLOSED by correction of the unsupported visual-acceptance statement and historical-request erratum; the same-reviewer R1 result remains NOT INDEPENDENT and is not described as an independent PASS. R2 was cancelled/superseded and Issue #45 closed.
- 2026-12-22: Prepared [D1 candidate V0.2](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md) (final candidate update commit `c15b76d6f668785a392b996bd195bac7ef15239a`; exact candidate blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`). P3 disposition: P3-01 CLOSED (prior spelling correction); P3-02 CLOSED (functional owner roles assigned to open decisions); P3-03 CLOSED (Overview recent-update rows require source domain, object identity and exact source revision); P3-04 DEFERRED to explicit future service-contract design and Owner decision, with no Team-level machine-credential relaxation implied. Owner formally accepted the exact V0.2 candidate blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1` on 2026-12-22 as the Cognition Explorer V1 logical read-boundary design. See [Owner design acceptance record](../评审/DEV-TASK-120-Owner-设计接受记录-Cognition-Explorer-V1-只读读取契约-V0.2-2026-12-22.md). Acceptance does not freeze APIs or authorize implementation; no implementation/API freeze/CUT/PR/release authorization has been granted.

- 2026-12-22: Owner decision: **ACCEPT** exact D1 V0.2 blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1` as the Cognition Explorer V1 logical read-boundary design. P3-04 remains deferred under the explicit condition in the acceptance record. Implementation Task creation and implementation authorization remain separate and have not been granted.

- 2026-12-23: Owner authorized a bounded follow-up to close the HCI-01 Explorer prerequisites P1-01 and P1-02 through central logical contract design only. Delivered:
  - [HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1](../../设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md), blob `e149c7504a24a8e7acd42245a66ccf0036319a0d` — DRAFT; defines ProjC-owned membership under authorized Project scope, independent of Subject activation, completeness and Unknown semantics.
  - [ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md), blob `a424f8ea56e4bab9b5af0db838f1e8e79052b8cf` — DRAFT; defines stable relation identity/revision, kind registry, endpoint roles, direction, multiplicity and explicit aggregation/composition requirements.
  - Neither candidate freezes routes/DTO/schema or creates an API protocol. `IVP-PROJC-SERVICE-001` remains a future inventory slot; no service API is asserted to exist.
  - Both candidates require independent review and Owner acceptance before any service contract freeze or implementation proposal. Open questions M-01…M-06 and R-01…R-10 remain explicit blockers.

  - Independent review request [DEV-REVIEW-080](../评审/DEV-REVIEW-080-P1-01-P1-02-逻辑契约独立评审请求-2026-12-23.md) is prepared and pins both exact candidate blobs; non-author review is pending.
