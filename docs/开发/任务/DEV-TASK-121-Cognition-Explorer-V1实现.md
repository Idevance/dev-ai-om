# DEV-TASK-121 — Cognition Explorer V1 实现

- Task ID: `DEV-TASK-121`
- Goal: `DEV-GOAL-001` — 持续开发与完善 AI-PM
- Type: **DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION**
- Status: **Blocked**
- Authorization: **Authorized — bounded read-only source audit, readiness analysis and central documentation only** (Owner “go”, 2026-12-22). **Implementation remains Not Authorized** and requires a separate explicit Owner activation.
- Last Updated: `2026-12-22`
- Owner: Idevance Project Owner；AI-PM 产品治理负责协调
- Execution Links: [Readiness baseline audit](../../../result/DEV-TASK-121/READINESS-BASELINE-AUDIT-2026-12-22.md); no implementation branch/PR
- Result Directory: `result/DEV-TASK-121/` — create/populate only after durable execution evidence exists and archive write scope is authorized
- Related Requirements / Work Items / Milestones / WorkPackages: Cognition Explorer V1; parent DEV-TASK-120; IV-COG-REWRITE-001; CUT Protocol V1
- Source baseline:
  - Accepted logical design: `Idevance/dev-ai-om` D1 V0.2 blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`
  - Owner acceptance record blob: `e43bd044feba7272a75f963424089730a3199de7`
  - Parent design Task: DEV-TASK-120, current recorded blob `bdb0d1915b29199d56115067c072389953e0ade2`
  - Implementation repository heads and frontend/service baselines: **must be re-verified immediately before any activation/dispatch**; no historical SHA in this Task is an implementation base.

## 1. Objective

Implement Cognition Explorer V1 in AI-PM as one unified, read-only experience over the three independent cognition authorities KB, PC and ProjC. Deliver the four accepted views (Overview, PC Explorer, ProjC Explorer, KB Explorer), consuming service-owned read capabilities while preserving domain ownership, authorization and source provenance.

This Task is registered against the Owner-accepted logical design. A subsequent Owner “go” authorized only a bounded read-only readiness audit and central documentation. The audit found that the three provider services and their read APIs are not established. The Task is therefore **Blocked**. No implementation is authorized. After provider contracts and the fresh baseline are ready, the Owner must separately activate implementation.

## 2. Scope

### 2.1 Mandatory pre-dispatch readiness

- Re-verify current default branches, exact HEADs, PRs, CI, repository structure and implementation reality for `Idevance/ai-pm`, `Idevance/ai-pm-frontend` (if still the active frontend repository), and `Idevance/congition`.
- Reconcile the accepted logical design against current service designs and actual read capabilities. Do not assume that KB, PC or ProjC read APIs exist.
- Identify the minimum service-specific contracts and dependencies needed for the four views. Any missing domain contract, authorization decision or wire-level protocol detail must be recorded as a blocker/open decision rather than invented.
- Produce a dispatch-ready source baseline, component/repository ownership map, acceptance matrix and implementation sequence. If this requires a new domain service contract or an Owner decision, stop at that gate.

### 2.2 Implementation (only after separate activation)

- Implement the unified Cognition Explorer navigation entry and the four V1 views: Overview, PC Explorer, ProjC Explorer and KB Explorer.
- Integrate through owning-service read APIs/contracts only. Each domain remains responsible for its own data model, read semantics, authorization and canonical content.
- Implement Overview composition while retaining per-domain source identity, object identity and exact source revision for recent-update items. Missing source revision must be presented as unavailable, never synthesized.
- Provide explicit loading, empty, error and partial-availability behavior without turning one domain's failure into a false global success.
- Enforce read-only behavior at the backend/service boundary as well as in the UI; the UI must not expose mutation operations.
- Add appropriate automated tests, integration/contract tests and validation evidence for all applicable acceptance criteria.

### 2.3 Documentation

- Record actual service contracts and implementation references only after verified from source.
- Update implementation/developer documentation and the Task evidence archive with exact commits, PRs, test commands and CI runs.

## 3. Non-goals

- No direct frontend access to cognition Git repositories; no client-side parsing of repository Markdown as a substitute for service APIs.
- No direct edit, create, delete, approve, publish or other mutation UI/API for KB, PC or ProjC.
- No direct writes to KB/PC/ProjC authoritative content. All domain changes remain exclusively through AI-PM's user-confirmed CUT workflow; each domain independently accepts, discards or fails a confirmed CUT.
- Cognition Explorer must not create, confirm, dispatch or consume CUTs, and must not bypass PC/ProjC protected human decision/publication gates.
- No shared cognition domain-object schema, global lifecycle, global conflict resolver, global deduplication authority, cross-domain write transaction or fourth cognition authority.
- No assumption that CUT Protocol V1 wire-level details are frozen. Transport, authentication, schema, digest serialization, reservation expiry, callbacks and conformance remain subject to their own approved contracts.
- No credential or authorization relaxation, including Team-level machine-credential authority, without an explicit service-contract proposal and Owner decision (DEV-TASK-120 P3-04 disposition).
- No deployment, release, production data migration, destructive operation or PR merge authorization is implied by this Task registration.

## 4. Inputs and constraints

- Binding logical design: [Cognition Explorer V1 — 只读读取契约候选 V0.2](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md), exact blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`.
- Binding Owner decision: [DEV-TASK-120 Owner design acceptance record](../评审/DEV-TASK-120-Owner-设计接受记录-Cognition-Explorer-V1-只读读取契约-V0.2-2026-12-22.md), exact blob `e43bd044feba7272a75f963424089730a3199de7`.
- Parent Task: [DEV-TASK-120](DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md).
- Cognition authority baseline: IV-COG-REWRITE-001. KB, PC and ProjC remain independent; Markdown in each service's own Git repository is canonical content and Git commit history is the content-history authority.
- CUT behavioral baseline: IVP-AI-PM-COGNITION-CUT-001 remains Proposed; this Task must not treat it as a frozen wire contract.
- Four accepted Figma frames: Overview `385:3690`; PC Explorer `385:3722`; ProjC Explorer `385:3761`; KB Explorer `385:3800`; page `385:3689`, file `ai-pm`.
- Existing service-specific designs may have different maturity/status. Owner-confirmed, Draft/Proposed, historical and unknown facts must be distinguished.
- Any change to the accepted logical boundary or scope requires a recorded proposal and Owner decision before implementation.

## 5. Deliverables

1. Fresh source/baseline and implementation-readiness report, including actual service API availability and exact revisions.
2. Dispatch-ready implementation plan and traceability matrix from each accepted Figma view to owning-service read capabilities.
3. Implemented Cognition Explorer V1 across the approved frontend/backend repositories, after activation.
4. Service-owned read contracts/adapters required for V1, only where separately designed and approved by the owning domain.
5. Automated test suite and integration/contract validation evidence, including authorization isolation, read-only enforcement, provenance, partial availability and failure behavior.
6. Developer documentation and an indexed evidence archive with exact source commits, PRs, test commands and CI run identifiers.
7. Independent exact-head implementation review and Owner Task acceptance package.

## 6. Verification baseline

A concrete baseline is **not yet established**. Before activation/dispatch, the coordinator must record and verify:

- Exact current repository default branches and HEAD SHAs for AI-PM backend, frontend and cognition services; worktree/branch/PR state; relevant CI workflows and recent results.
- Existing route/component/service/API structures and actual KB/PC/ProjC read API availability. Repository skeletons, design docs or mock data are not proof of a running/implemented API.
- Approved domain contracts and their exact revisions, including service-specific authorization/scope semantics and the current status of CUT protocol bindings.
- Existing relevant unit, component, API, integration and end-to-end tests, exact commands, fixtures/services, environment assumptions and last known results.
- Coverage matrix, each marked Applicable or N/A with reason:
  - four view normal paths and navigation;
  - empty, loading, timeout, unavailable and malformed-response paths;
  - single-domain failure and mixed-domain partial availability;
  - Tenant/Team isolation, PC Product scope and ProjC Project/repository scope;
  - cross-domain references not granting access;
  - exact source domain/object/revision provenance;
  - read-only enforcement at UI, API and service boundary;
  - no direct Git access from frontend;
  - no CUT create/confirm/dispatch/consume path and preservation of protected domain gates;
  - compatibility, regression, build and CI.
- Exit evidence must be reproducible and pinned to the exact final implementation head. The executor verifies the actual starting state against this baseline and stops on material drift.

## 7. Acceptance criteria

- [ ] One Cognition Explorer entry exposes exactly the four V1 views defined by the accepted design.
- [ ] Each domain's content is read through its owning service contract; frontend has no direct Git-repository access.
- [ ] KB, PC and ProjC remain independently modeled, authorized and governed; no shared domain lifecycle or cross-domain authority is introduced.
- [ ] Overview recent-update items retain source domain, object identity and exact source revision; unavailable revision is never fabricated.
- [ ] A domain outage/error is represented accurately; partial results do not imply a complete successful aggregate.
- [ ] Tenant/Team, Product and Project/repository scopes are enforced by the owning service, and cross-domain references do not grant access.
- [ ] Explorer has no direct domain mutation surface; read-only is enforced beyond hidden/disabled UI controls.
- [ ] No CUT lifecycle operation is exposed by Explorer; confirmed CUT broadcast and independent domain decisions remain unchanged.
- [ ] PC/ProjC protected human decision/publication gates remain intact.
- [ ] No unapproved credential/authentication relaxation or unapproved wire-level CUT assumptions are introduced.
- [ ] Tests cover all applicable rows in the approved verification matrix; exact commands, results and CI evidence are recorded.
- [ ] Independent exact-head review is PASS or PASS WITH CONDITIONS with all blocking findings closed or explicitly accepted by Owner.
- [ ] Owner formally accepts Task completion against this Task's pinned baseline and evidence.

## 8. Dependencies and risks

- Dependencies:
  - DEV-TASK-120 accepted logical design and Owner acceptance record.
  - IV-COG-REWRITE-001 cognition authority baseline.
  - Service-specific KB, PC and ProjC read contracts and authorization decisions.
  - AI-PM frontend/backend integration architecture and current repository baselines.
  - CUT Protocol V1 only to the extent required to preserve its confirmed behavioral boundary; wire-level implementation is not assumed.
- Risks / blockers:
  - Current service APIs may not exist or may not cover the accepted read responsibilities.
  - PC service design and ProjC canonical-content migration/contract maturity may block service integration.
  - CUT Protocol V1 remains Proposed with wire-level details open.
  - P3-04 machine identity / Team-level credentials remains deferred to explicit future service-contract design and Owner decision.
  - Exact source and CI baselines are stale until re-verified immediately before dispatch.

## 9. Authorization boundary

- Authorized actions now: read-only inspection of GitHub repository metadata, default-branch source files, PR metadata and central design documents; create/update audit and Task-governance documentation in `Idevance/dev-ai-om` only.
- Not authorized: any source/test/API/schema/migration/configuration change in implementation repositories; any Figma modification; any write to KB/PC/ProjC; any CUT operation; branch/PR creation or update; merge, release, deployment, production/shared DB access or destructive operation.
- Implementation actions remain **Not Authorized** until the Owner explicitly activates a named implementation scope after the service-provider read contracts and dispatch-ready plan are accepted.
- Authorization source: Owner “go” on 2026-12-22 following Task registration, interpreted narrowly as the next proposed read-only readiness audit and central documentation, not implementation.
- Stop conditions: missing or contradictory domain contract; source drift; need for an unapproved shared schema or authority; unresolved authorization decision; need to bypass CUT or protected human gates; any request to change production/shared state.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-22 | AI-PM coordination | Registered Task as Proposed / Not Authorized; no implementation actions performed | Parent DEV-TASK-120; accepted D1 V0.2 blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`; Owner acceptance record blob `e43bd044feba7272a75f963424089730a3199de7` |
| 2026-12-22 | AI-PM coordination | Owner authorized bounded read-only readiness audit; audit completed and Task moved to Blocked because KB/PC/ProjC service read APIs are not established | [Readiness audit](../../../result/DEV-TASK-121/READINESS-BASELINE-AUDIT-2026-12-22.md); exact default branch heads pinned in report |

## 11. Status log

- 2026-12-22: Created as **Proposed / Not Authorized**. Owner “go” authorized Task registration only.
- 2026-12-22: Owner separately authorized a bounded read-only readiness audit and central documentation. Audit found no new KB/PC/ProjC service read APIs in `congition`; PC service design remains DRAFT; aggregation placement and service authorization contracts remain open. Task moved to **Blocked**. See [readiness audit](../../../result/DEV-TASK-121/READINESS-BASELINE-AUDIT-2026-12-22.md). Implementation/API/schema/test changes, branches/PRs, CUT operations, merge, release and deployment remain unauthorized.

- 2026-12-23: DEV-TASK-122 performed a read-only source rebaseline: congition/main `4cfb019dc68e16a24d22d857da4e26b599bd5d46`; ai-pm/master `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; ai-pm-frontend/main `2d0967860f4d5982a134b0fac0f8cae438e243ff`. The congition delta adds pc-catalog, a content-model library explicitly not a PC service/API; the legacy pm_cognition backend and CognitionPage frontend remain a separate mutable Project Cognition flow, not the new Explorer provider APIs or read-only UI. No KB/PC/ProjC provider read API was found. DEV-TASK-122 delivered DRAFT KB and ProjC logical read contracts plus a DRAFT aggregation/identity proposal; independent review requests DEV-REVIEW-081/082/083 await reviewer assignment. PC remains gated by DEV-TASK-067 review/Owner decision; IV-ACCESS-001 runtime alignment remains unverified. Task remains **Blocked** and implementation remains **Not Authorized**.

## 12. Completion / closure

Do not mark Completed until all acceptance criteria are met, independent exact-head review is complete, and Owner acceptance is recorded. If the implementation is split into separate service-owned Tasks because of distinct ownership or contracts, record explicit dependencies and keep this Task as the integration/Explorer coordination parent; do not assume this Task grants authority to those child Tasks.
