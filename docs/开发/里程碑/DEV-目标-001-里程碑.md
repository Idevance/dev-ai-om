# DEV-GOAL-001 — Milestone Register

- Goal: [DEV-GOAL-001 — 持续开发与完善 AI-PM](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Status: Proposed — pending Owner review and activation
- Plan: [DEV-PLAN-001](../plans/DEV-PLAN-001-ai-pm-ecosystem-development-plan.md)
- Baseline: [AI-PM Ecosystem Baseline V1.0](../../capabilities/ai-pm-ecosystem-baseline-v1.0-draft.md), merged to dev-ai-om/main at 31a3f72720077ddc770d6b3cbddced0519b71a60
- Observation date: 2026-12-08
- Scope: AI-PM, SMARK-SEM, Artifact Service, Linux Runner, Windows Runner, SMARK-MCP, LMMS and KB / PC / ProjC.

## Purpose and interpretation

This register converts the evidence-backed ecosystem baseline into outcome-oriented candidate Milestones for DEV-GOAL-001. It is a planning proposal, not a declaration that every candidate is approved, active or authorized for implementation.

The sequence is dependency-oriented, not a rigid waterfall. Independent design, audit and remediation preparation may proceed in parallel only where their own Task authorization permits it. No Milestone waives human approval for formal architecture/security decisions, protected permissions, destructive or irreversible operations, deployment, release or final acceptance.

## Summary

| ID | Candidate outcome | Main dependencies | Status |
|---|---|---|---|
| M0 | Evidence baseline and governance control | Existing discovery evidence | Proposed; baseline artifact merged |
| M1 | AI-PM control-plane and product workflow integrity | M0 | Proposed |
| M2 | SEM execution protocol closed and wire-frozen | M0; M1 contracts where applicable | Proposed |
| M3 | Linux and Windows Runner bilateral integration | M2 | Proposed |
| M4 | Real AI-PM → SEM → Runner → Harness execution and recovery proven | M1, M2, M3 | Proposed |
| M5 | Artifact delivery, review and human acceptance chain proven | M4; Artifact security gates | Proposed |
| M6 | Remote MCP gateway safely introduced without breaking embedded MCP | M0; upstream API/auth contracts | Proposed |
| M7 | Governed Runner evidence integrated into KB / PC / ProjC | M4; cognition governance | Proposed |
| M8 | Production readiness and operational acceptance | M1–M7 | Proposed |

## M0 — Evidence baseline and governance control

**Outcome:** one traceable, conservative view of capabilities, exact repository baselines, cross-repository ownership, open PR proposals, critical gaps and approval boundaries.

**Evidence available:** Ecosystem Evidence Inventory PR #10 and AI-PM Ecosystem Baseline V1.0 PR #11 are merged. The cross-repository domain-object inventory is being added as a supplementary M0 evidence artifact under [DEV-TASK-027](../tasks/DEV-TASK-027-domain-object-audit.md); its first-pass report is submitted in [dev-ai-om PR #27](https://github.com/Idevance/dev-ai-om/pull/27). The baseline preserves IMPLEMENTED, PARTIALLY_IMPLEMENTED, DESIGNED, PROPOSED and UNKNOWN distinctions and records that real end-to-end acceptance is not yet proven.

**Exit criteria:**
- Seven-repository baseline and evidence inventory are indexed.
- Material implementation claims point to exact source commits, PR states and verification evidence.
- Draft PR code, design-only work and unknown runtime/deployment facts are not promoted to implementation.
- Open Tasks and PRs are reconciled before selecting implementation work.
- Domain ownership and cross-repository contract boundaries are evidenced well enough to avoid duplicate or falsely shared business models; remaining gaps are explicit.

Remaining work includes refreshing moving repository HEADs before each implementation decision and reconciling outstanding discovery Tasks. The baseline-document deliverable exists; M0 remains Proposed pending Owner review.

## M1 — AI-PM control-plane and product workflow integrity

**Outcome:** AI-PM remains the single business authority for Goal, Requirement, planning, Task, Run, approvals, Delivery, Review and human acceptance; critical product workflows have explicit, tested contracts.

**Focus:**
- Preserve human-owned Goal, scope, protected approvals and final acceptance.
- Reconcile Requirements, Design, ADR, Task Plan, Work Item and Task semantics and handoffs.
- Close high-risk authorization, project-boundary, lost-update, self-approval and audit-attribution defects.
- Complete required AI Collaboration context, response, action and history workflows without creating a second authority store.
- Validate S01–S05 flows and UI/API/database traceability; prioritize blockers from capability and frontend E2E baselines.
- Keep formal product/architecture intent in canonical AI-PM documents.

**Exit criteria:** critical state transitions have explicit authority and audit contracts; protected human approvals cannot be performed by AI; project boundaries/default-deny are negative-tested; Goal-to-Task and Task-to-Run handoffs are traceable; relevant exact-head tests/CI pass and independent review closes critical findings.

## M2 — SEM execution protocol closed and wire-frozen

**Outcome:** AI-PM and SEM have a stable bilateral protocol for identity, admission, delivery, process observation, recovery, release and reconciliation.

**Focus:** close protocol-owner decisions, validator coverage and reconciliation boundary identified by DEV-TASK-023 / PR #28 review; reconcile identity generation/revocation/re-enrollment semantics; freeze wire compatibility only after protocol tests and owner decisions; merge server implementation only after review and required checks.

**Exit criteria:** protocol and implementation agree on schemas/auth/lifecycle/retry/idempotency/cancellation/error semantics; negative/security cases are covered; reconnect/duplicate/stale-generation/revocation behavior is deterministic; authorized owner records wire-freeze; accepted implementation is on SEM main with exact-head checks and review evidence.

## M3 — Linux and Windows Runner bilateral integration

**Outcome:** both Runner implementations authenticate to SEM and participate in the frozen protocol while preserving OS-specific supervision and isolation.

**Focus:** Runner identity and Data Channel clients; actual Linux host and Windows Supervisor/Agent wiring; enrollment/revocation, heartbeat, reconnect, process start/exit, cancellation, resource observation and cleanup; installation/upgrade/configuration/recovery.

**Exit criteria:** both platforms interoperate with SEM; auth and lifecycle tests pass; host supervision and cleanup work under normal/failure conditions; orphan/disconnect/restart cases produce deterministic evidence; per-OS exact-head CI and independent runtime reviews pass.

## M4 — Real AI-PM → SEM → Runner → Harness execution and recovery

**Outcome:** a real authorized execution path is proven end to end, without fake executors, duplicate executors or ambiguous authority.

**Focus:** connect AI-PM Run to SEM admission, Runner and approved external Harness; prove exactly-one-executor, lease/generation fencing, cancellation/retry/recovery; correlate process/receipt evidence to AI-PM Run; decide legacy apps/ai-pm-runner retirement only after successor parity and rollback proof.

**Exit criteria:** real Harness executes through the full chain; Task/Run/Runner/attempt/process/evidence are correlated; duplicate submit, stale lease, cancellation, disconnect, orphan and recovery cases pass; AI-PM reconciles from verified evidence; no fake executor is used for real acceptance; legacy Runner has a tested disposition.

## M5 — Artifact delivery, review and human acceptance

**Outcome:** real outputs pass through Artifact immutable versions and LMMS file bytes into AI-PM Delivery/Review, ending only with explicit human acceptance.

**Focus:** persisted delegation issuance/revocation and scope/key controls; immutable Artifact versions and file lifecycle; manifest mapping from Task/Run to Artifact and Delivery; distinct readiness, Review, correction and human acceptance states.

**Exit criteria:** delegation is auditable, scoped and revocable; Artifact and file bytes are retrievable under intended authorization; real M4 execution produces an Artifact and Delivery; Review and human acceptance are separate and audited; named-environment E2E and rollback evidence exist. Internal HTTP exceptions are not treated as production TLS.

## M6 — Remote MCP gateway safely introduced

**Outcome:** external clients use SMARK-MCP as a protocol gateway while AI-PM remains business authority and embedded /mcp remains available during migration.

**Focus:** supported upstream REST/API faces before tool implementation; gateway authentication, principal/project context, permission intersection and audit; incremental tool parity and rollback; default-deny for unknown writes and human-only protected operations.

**Exit criteria:** SMARK-MCP main has route/auth/upstream/business tools; permission tests cover user/project/tool/upstream intersection; no direct DB coupling or duplicated business logic; parity and negative authorization tests pass; incremental migration/rollback is demonstrated; embedded /mcp is not removed before acceptance.

## M7 — Governed Runner evidence integrated into KB / PC / ProjC

**Outcome:** execution evidence improves project and product cognition through provenance-preserving, human-governed candidate workflows.

**Focus:** evidence envelope with repository/commit/file/test/Run/Task/attempt/Runner/environment/time/verification scope; route technical facts to ProjC, product implications to PC and reusable knowledge to KB; preserve Requirements/ADR/Tasks/Runs/Deliveries in their own domains; candidate ingestion, deduplication, conflict detection and review.

**Exit criteria:** ingestion is idempotent, traceable and project-scoped; AI may prepare but not publish formal knowledge; PC and ProjC remain distinct; published knowledge retains source revision and authority; stale/conflicting evidence is visible; retrieval does not promote drafts as formal truth.

## M8 — Production readiness and operational acceptance

**Outcome:** explicitly scoped deployment(s) satisfy operational, security, reliability, observability, backup/restore, upgrade and human acceptance requirements.

**Focus:** threat model, TLS/secrets/identity rotation/network/least privilege; SLOs and incident response; backup/restore, rollback, upgrade and disaster recovery; package/container provenance and release permissions; production-like acceptance.

**Exit criteria:** security review accepted; target-environment transport and identity verified; backup/restore and rollback exercised; operational ownership and observability established; M1–M7 accepted or exceptions explicitly approved with risk owners; human owner records final production/release acceptance.

## Cross-cutting invariants

- Human owns Goals, scope, protected approvals and final acceptance.
- Default-deny and permission intersection; no AI self-approval.
- Markdown + Git remain development/specification body authority; database owns lifecycle/state/audit; indexes are derived and rebuildable.
- Claims cite exact commits, tests, CI, PR and runtime evidence.
- Use only IMPLEMENTED, PARTIALLY_IMPLEMENTED, DESIGNED, PROPOSED and UNKNOWN for capability status.
- No green Draft PR, merged document, isolated test or image tag proves end-to-end or production acceptance.

## Change control

Reordering or changing Milestones requires rationale and impact on dependencies, scope, risks and acceptance. Milestone activation does not activate every related Task; executable Tasks require their own bounded authorization.
