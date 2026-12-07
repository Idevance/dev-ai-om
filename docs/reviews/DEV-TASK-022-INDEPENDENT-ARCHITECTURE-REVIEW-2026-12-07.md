# DEV-TASK-022 Independent Architecture Review — 2026-12-07

- Review ID: REVIEW-DEV-TASK-022-01
- Reviewed artifact: [Runner Evidence → AI-PM Cognition Integration Design V1](../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md)
- Related task: [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- Status: **CONDITIONAL — material design gaps; do not freeze or authorize implementation**
- Source baseline: AI-PM c966f7ca421691e0676ccd965f38b81b46a35fa5; SEM/Runner heads recorded in the 2026-12-07 integration audit.
- Scope: source-contract consistency, domain ownership, evidence trust, PC/ProjC fit and dependency order.
- Not performed: runtime tests, CI reproduction, live enrollment, host execution or deployment.

## 1. Executive result

The core responsibility split is sound: Runners are evidence producers; SEM owns Runner identity and execution-facing transport; AI-PM owns project/run attribution and domain workflows; PC/ProjC publication remains governed.

The first design draft nevertheless overstated how directly Runner evidence can enter existing cognition models. Two concrete gaps were found:
1. ProjC has no Runner/host object in its current object taxonomy, and its proposal-origin allowlist has no Runner-origin value.
2. ProjC's cross-domain implements relation is a technical implementation mapping, not proof that a PC Feature/Scenario validation-evidence association exists.

Security and lifecycle refinements are also required. The design was revised to correct the most direct overstatements. DEV-TASK-022 remains in progress.

## 2. Findings

### F-022-01 — Host inventory is not a ProjC object by default
- Severity: **P1 — architecture boundary**
- Evidence: the current ProjC model documents only repository, tech_stack and repository_module objects in [Project Cognition](../cognition/project-cognition.md).
- Problem: the first draft classified host inventory as ProjC candidate evidence. A Runner host can serve multiple projects and be reassigned; OS build, CPU/RAM, installed tools and supervisor version are operational host facts, not automatically repository facts.
- Required disposition: keep host inventory and Runner capability in SEM/Runner operational metadata by default. Promote only independently supported, project/repository-scoped claims to ProjC. A future host object requires a separate taxonomy decision.
- Status: **Addressed in revised design**.

### F-022-02 — Existing ProjC proposal path has no Runner-origin contract
- Severity: **P1 — source/API/domain gap**
- Evidence: AI-PM crates/pm-application/src/projc/proposal.rs defines a closed ORIGIN_KINDS allowlist: ai_agent, kb_memory, manual_input, requirement_change, conflict_resolution and repo_analysis. The ProjC source_kind CHECK is also separately constrained; the audited baseline records product_cognition and repo_analysis. kb_pc_handlers.rs calls derive_projc_cognition and projc::propose_from_analysis; the analysis path uses repo_analysis.
- Problem: reusing the formal ProjC lifecycle does not mean Runner evidence can be passed through propose_from_analysis or mislabeled repo_analysis. Runner evidence has a different issuer, scope, freshness and provenance.
- Required disposition: design a distinct Runner-origin source/evidence/intake contract, including origin kind, actor semantics, idempotency, evidence linkage, audit, authorization and compatibility. Keep the existing human-governed ProjC approval/publication lifecycle.
- Status: **Partially addressed**; the gap is now explicit, exact source_kind/origin_kind migration and intake contract remain open.

### F-022-03 — ProjC implements is not PC validation evidence
- Severity: **P1 — domain semantics**
- Evidence: Project Cognition documents implements as a cross-domain relation from repository_module to PC feature_module. Product Cognition separately documents PC evidence and relationship records.
- Problem: implementation mapping does not prove a Feature or Scenario was executed, tested, reviewed or accepted. PC already supports typed `test_result` evidence attached to a specific PC object revision, but the evidence row has no dedicated Run ID, Delivery/attempt ID, verifier-definition revision or environment snapshot pin. A basic Feature-revision evidence attachment exists; a strongly traceable Feature/Scenario-to-Run/Delivery association is not established.
- Required disposition: keep Run/Delivery as the authoritative execution record. Use the existing PC `test_result` attachment only within its supported scope; do not imply it creates a full Run/Delivery traceability link. Do not reuse `implements` for test results. A future extension should pin exact PC object/revision, requirement criterion, test definition, commit, Run attempt, Delivery, environment and immutable evidence digest.
- Status: **Addressed as an explicit model gap/open decision**.

### F-022-04 — Separate transport authentication, Runner attestation and SEM receipt
- Severity: **P1 — security contract**
- Problem: authenticated Runner-to-SEM transport, a Runner-origin signed payload and a SEM-signed receipt prove different things. A SEM receipt proves SEM accepted a payload under a particular identity/dispatch context; it does not independently prove the host observation is true. A compromised Runner can sign false observations if its key/collector is compromised.
- Required disposition: specify key custody, epochs, rotation, revocation, algorithm agility, canonical bytes and signature coverage. If there is no protected Runner key/attestation root, call it authenticated supervisor-reported evidence, not hardware-backed attestation. High-impact claims need corroboration or reproducibility.
- Status: **Partially addressed**; concrete cryptographic profile remains open.

### F-022-05 — Validation dimensions are not a linear confidence ladder
- Severity: **P1 — lifecycle semantics**
- Problem: executed, test_passed, scenario_exercised, reviewed and accepted are not strictly ordered. A Scenario may be exercised while its test fails; a Delivery may be reviewed but not accepted.
- Required disposition: model orthogonal dimensions: Run execution outcome, verification result, scenario coverage, Review decision and Human Acceptance. Keep each state owned by its existing domain.
- Status: **Addressed in revised design**.

### F-022-06 — Evidence and ProjC source idempotency are separate
- Severity: **P1 — data integrity**
- Evidence: the historical ProjC registry audit records source registration without row-level natural-key deduplication, while ProjC evidence identity has a uniqueness constraint. Recheck exact current schema before implementation.
- Problem: SEM receipt or raw evidence deduplication does not automatically make ProjC source registration or proposal generation idempotent.
- Required disposition: define independent idempotency keys/constraints for receipt, raw evidence, normalized claim, ProjC source, ProjC evidence and proposal generation. Same identity with changed digest must be quarantined.
- Status: **Open — must be resolved before implementation**.

### F-022-07 — Real Runner delivery is an upstream hard gate
- Severity: **P1 — dependency**
- Evidence: the 2026-12-07 integration audit records Linux enrollment/data-channel and Windows enrollment/WSS/delegated-grant integration as gated; SEM Runner Data Channel V1 remained Draft/review-gated at audited heads; AI-PM S05 E2E used a mock executor.
- Problem: cognition ingestion must not precede a trustworthy real Runner → SEM → AI-PM receipt/reconciliation path.
- Required disposition: Phase 2 real enrollment, ordered events, terminal receipt, artifact integrity and Run reconciliation is a hard gate before ProjC ingestion. Require exact-head CI and real Linux/Windows E2E.
- Status: **Preserved as a phase gate**; refresh exact PR/branch/CI state before implementation.

### F-022-08 — Collection authorization and shared-host privacy need policy rules
- Severity: **P1 — security/privacy**
- Problem: “project-authorized collection” is underspecified. Host inventory can expose machine IDs, paths, usernames, IPs and installed software. A project grant must not authorize inventory of other tenants' workloads on a shared host.
- Required disposition: separate SEM operational health collection from project-authorized repository collection; define allowlists, tenant/project authorization, minimization, retention, redaction and reassignment semantics. Never collect arbitrary environment variables or broad filesystem inventories.
- Status: **Partially addressed**; detailed policy remains open.

## 3. Revisions applied to Design V1

- Host inventory and Runner capability are SEM operational metadata by default, not ProjC objects.
- ProjC's closed origin allowlist is documented; a Runner-origin intake contract is required.
- PC Feature/Scenario validation linkage is explicitly unverified; implements is not reused.
- Transport authentication, Runner attestation and SEM receipt signing are distinguished.
- Execution, verification, scenario coverage, review and acceptance are orthogonal dimensions.
- Remaining decisions include ProjC Runner-origin intake, PC validation model, idempotency, cryptographic profile and collection policy.

## 4. Required V1.1 work

1. Source-of-truth ownership matrix: Runner inventory vs repository facts vs per-Run snapshots.
2. ProjC Runner-origin contract: source kind, origin kind, actor, evidence, proposal, idempotency and audit.
3. PC validation association proposal, explicitly marked new/unverified unless exact source evidence proves an existing model.
4. Multi-layer idempotency matrix from SEM receipt through ProjC source/evidence/proposal.
5. Concrete cryptographic trust profile and compromise assumptions.
6. Collection authorization/privacy policy for shared and reassigned hosts.
7. Dependency gate checklist tied to exact PR/commit/CI and real Linux/Windows E2E evidence.

## 5. Disposition

**Conditional architecture acceptance for continued design only. Not design freeze. Not implementation-ready.**

The responsibility split is sound, but the gaps affect domain schema, security trust and lifecycle semantics. DEV-TASK-022 remains In progress. A new design revision and second review are required before implementation authorization.

No source, schema, protocol, Runner configuration, credentials, hosts, tests, PR merges, deployments or releases were changed or authorized by this review.
