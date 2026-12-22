# DEV-TASK-121 — Cognition Explorer V1 实现准备基线审计

- Date: 2026-12-22
- Status: **READINESS AUDIT COMPLETE — BLOCKED / IMPLEMENTATION NOT AUTHORIZED**
- Scope: read-only GitHub source/repository/PR inspection and central documentation only
- Governing design: Cognition Explorer V1 D1 V0.2, blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`
- Owner design acceptance record: blob `e43bd044feba7272a75f963424089730a3199de7`

## 1. Executive result

The three repositories were re-checked against their current default branches. Cognition Explorer V1 is **not implementation-ready**. The clean cognition repository contains only the `cognition-fs` Rust workspace crate; it does not yet contain KB, PC or ProjC domain services or service-owned read APIs. The central architecture explicitly states that the three services' detailed contracts remain to be designed, and the clean rewrite repository README says service API/database/deployment implementation has not started.

The existing frontend `src/api/cognition.ts` is a legacy AI-PM project-cognition client (project-scoped Run / item decision / project knowledge endpoints). It is not a Cognition Explorer read client and must not be repurposed as a new KB/PC/ProjC service contract. Existing legacy backend implementations in `ai-pm` are historical evidence only, not a porting template.

**Decision:** keep DEV-TASK-121 **Blocked** after completing this bounded readiness audit. Do not start Explorer UI implementation against mocks or legacy endpoints as if the three authorities were connected. First close service-provider read-contract and authorization design gaps, then refresh the baseline and request explicit Owner activation for implementation.

## 2. Exact repository baselines

| Repository | Default branch | Latest observed commit | Current relevant state |
|---|---|---|---|
| `Idevance/ai-pm` | `master` | `82529535f1356e0e9e5e7954f738a1336a89ca5c` | Open PR #83 (Goal-chat Domain Context; stacked on PR #81), #82 and #81; these are Goal-chat work, not Cognition Explorer service APIs |
| `Idevance/ai-pm-frontend` | `main` | `d3ae5f0aa620870b8f7ef3af591ca1ddff8e45ff` | Open PR #13 (Goal-chat Domain Object visualization MVP), #12 (Goal-chat S6 Draft), plus older HCI/retirement audit PRs; none implements Cognition Explorer |
| `Idevance/congition` | `main` | `3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` | No open PRs observed; workspace currently has one member crate, `crates/cognition-fs` |

Exact default-branch HEADs were subsequently verified through GitHub's branch-tip commit resources: `ai-pm-frontend/main@d3ae5f0aa620870b8f7ef3af591ca1ddff8e45ff`; `ai-pm/master@82529535f1356e0e9e5e7954f738a1336a89ca5c`; `congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`. These are audit snapshots only, not authorized implementation bases.

### Relevant open PRs inspected

- `ai-pm#83` head `2a9ea04336b320e1384ebc6ac2ea410faf246a04`: Domain Context formal domain-object reference/detail and cognition refresh. Its body explicitly says KB/PC/ProjC are `authoritative_source_not_connected`, congition is not online, and there is no read-side protocol (TB-006).
- `ai-pm#81` head `37fbe0f0f4af53e95cd8559c92e7c91979fea28e`, #82 head `8c22f543fd294fd4e29680a9c8bde59bd81fae5`: Goal-chat foundation and tests; unrelated to cognition services.
- `ai-pm-frontend#12` head `765d9aa84bc674f38c4d8158fc0520211d56f5fb`: Goal-chat S6 frontend Draft.
- `ai-pm-frontend#13` head `c09d6a84e4bdc57c4454bd95c0a2eb1f7e8a6990`: Domain Object visualization SVG MVP; not Cognition Explorer.
- `ai-pm-frontend#7`: historical audit of retired legacy PC/KB/ProjC frontend surfaces; it is not a current read contract.

## 3. Source findings

### 3.1 `Idevance/congition`

- Repository README says clean rewrite, design baseline established, implementation not started, and no service code, database schema, migration, API or deployment topology established.
- Root `Cargo.toml` workspace currently lists only `crates/cognition-fs`.
- The repository's `AGENTS.md` requires design-first/audit-first, central contracts before implementation, and prohibits API/schema/production changes before explicit service-specific design and authorization.
- `cognition-fs` is a low-level file adapter. It is not a domain service, Explorer API, CUT lifecycle authority or frontend integration surface.
- No KB, PC or ProjC read API can be treated as available from this repository baseline.

### 3.2 `Idevance/ai-pm-frontend`

- Current default branch contains `src/api/cognition.ts`. Its own comments and types show the legacy S01-04 AI-PM cognition model: project-scoped cognition Runs, item decisions, and project knowledge. It contains mutation calls (`startCognitionRun`, `decideCognitionItem`) and therefore is not the read-only KB/PC/ProjC Explorer API.
- The existing file is legacy evidence only. Reusing it would conflate old AI-PM cognition with the three independent clean-rewrite authorities and violate the accepted D1 boundary.
- Current default-branch view listing does not show Cognition Explorer pages. Existing open PRs #12/#13 concern Goal-chat, not Explorer.
- Frontend may implement a unified shell only after its read-provider contract dependencies are defined; it must not ship placeholder data as connected authoritative cognition.

### 3.3 `Idevance/ai-pm`

- Latest default-branch commit observed: `82529535f1356e0e9e5e7954f738a1336a89ca5c`.
- Open PR #83 is a separate Goal-chat Domain Context workstream. Its stated current formal-domain-object sources for KB/PC/ProjC are explicitly disconnected; it does not supply the new cognition service read protocol.
- Legacy cognition endpoints/implementations must not be treated as the clean rewrite service APIs. They may be consulted only as historical evidence and must be revalidated against current Owner-approved service contracts.
- The location of the Explorer aggregation layer (AI-PM BFF/application service vs controlled frontend-to-provider requests) remains open under D1 §4. No current implementation decision was established in this audit.

## 4. Provider readiness matrix

| Provider / capability | Current evidence | Readiness |
|---|---|---|
| KB Document discovery, metadata, Markdown read, exact Git provenance | KB V1 design direction is Owner-confirmed; service API and transport details remain open; no KB service implementation in congition | **BLOCKED — provider contract/API absent** |
| PC Product structure, object detail, relationships, exact revision and governance state | PC V1 service design candidate is DRAFT, requires independent review and Owner decision; no PC service implementation/API | **BLOCKED — provider design/API absent** |
| ProjC Project/Repository technical structure, DomainObjects, relationships and Git evidence | ProjC architecture baseline exists but has detailed open items and explicitly warns historical implementation is not the clean rewrite; no new ProjC service/API | **BLOCKED — provider design/API absent** |
| Cross-domain reference resolution | Each target owner must independently resolve and authorize; no service read protocol/adapter established | **BLOCKED — depends on provider contracts** |
| Overview aggregation | D1 leaves aggregation placement open; no connected provider APIs | **BLOCKED — cannot select or implement safely yet** |
| Frontend Explorer shell/views | Existing Vue frontend baseline exists; no Explorer views and no connected service contracts | **PARTIAL — UI-only scaffolding is possible, but full V1 implementation is not dispatch-ready** |
| Read-only enforcement and scope isolation | Must be enforced by each owning service; exact service auth contracts are not yet defined | **BLOCKED — cannot be proven at service boundary** |

## 5. Governing design status and implications

- Independent rewrite architecture V1: Owner-confirmed boundary, but detailed service contracts remain to be designed. It forbids inferring APIs or implementation details from legacy code.
- KB V1 design baseline: Owner-confirmed direction; service API and transport details remain open; the design explicitly says it does not authorize API or production code.
- PC V1 service design candidate: DRAFT, awaiting independent review and Owner decision; not implementation authorization.
- ProjC baseline: architecture/semantic baseline with detailed open items. Historical implementation status does not establish new service read APIs.
- Cognition Explorer D1 V0.2: Owner accepted as a logical read-boundary design. It intentionally does not freeze HTTP routes, DTOs, fields, tokens, pagination, transport or deployment topology.
- CUT Protocol V1: behavioral baseline remains Proposed/TBD at wire level; Explorer must not implement CUT lifecycle operations.

## 6. Required gates before implementation activation

1. **KB provider:** define and review a KB read contract covering Document discovery, metadata, Markdown retrieval, provenance/revision references, authorization context and error semantics.
2. **PC provider:** complete PC V1 service design review/Owner decision and define read contract for Product-scoped structures, details, relationships, revisions and protected governance-state presentation.
3. **ProjC provider:** define new-rewrite ProjC read contract for Project/Repository scope, technical objects/relationships, source evidence and Git revision references; explicitly resolve relevant open items without importing legacy APIs.
4. **Identity and authorization:** each provider must define caller identity, tenant/team/product/project scope and reference-resolution denial semantics. P3-04 machine identity / Team-level credentials requires explicit service-contract proposal and Owner decision; no implicit relaxation.
5. **Aggregation:** decide AI-PM BFF/application aggregation vs controlled per-provider frontend requests only after auth propagation, partial availability, failure semantics and service ownership are designed.
6. **Fresh baseline:** re-fetch exact default branch and PR heads, relevant workflow/CI state, and exact source files before dispatch. No abbreviated or reconstructed SHA may be used as an implementation base.
7. **Owner gate:** after the above contracts and readiness evidence are reviewed, obtain explicit Owner activation of DEV-TASK-121 for a named implementation scope. This audit does not grant that authority.

## 7. Non-actions / safety confirmation

- No source, test, schema, migration, API, configuration or deployment files were changed in `ai-pm`, `ai-pm-frontend` or `congition`.
- No branches or PRs were created or modified.
- No KB/PC/ProjC authoritative content was written.
- No CUT was created, confirmed, dispatched or consumed.
- No Figma changes were made.
- No implementation, merge, release or deployment was performed.

## 8. Recommendation

Keep DEV-TASK-121 **Blocked**. Do not dispatch an implementation agent against the current baseline. The next useful work is service-provider contract design/closure, not frontend coding. Service contracts should be designed and authorized in their own bounded workstreams; DEV-TASK-121 can resume after those dependencies are accepted and their read APIs are available or have a dispatch-approved implementation plan.
