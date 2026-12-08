# DEV-PLAN-001 — AI-PM Ecosystem Development Plan

- Goal: [DEV-GOAL-001 — 持续开发与完善 AI-PM](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Status: Proposed — pending Owner review and approval
- Plan owner: AI Planner (proposal); Human Goal Owner (approval)
- Version: Draft 0.1
- Created: 2026-12-08
- Baseline: [AI-PM Ecosystem Baseline V1.0](../../capabilities/ai-pm-ecosystem-baseline-v1.0-draft.md), merged commit 31a3f72720077ddc770d6b3cbddced0519b71a60
- Milestone register: [DEV-GOAL-001 Milestones](../milestones/DEV-GOAL-001-milestones.md)

## 1. Executive proposal

DEV-GOAL-001 should proceed as an evidence-led, dependency-gated program rather than a broad feature sprint. The ecosystem baseline shows substantial AI-PM and infrastructure implementation, but the complete real execution-to-human-acceptance chain is not yet proven. The largest integration risk is the gap between SEM's server-side protocol proposal and bilateral Linux/Windows Runner clients and host wiring; downstream Run reconciliation and Artifact/Delivery/Review/Acceptance depend on closing that gap.

The plan:
1. preserves AI-PM business authority and human approval boundaries;
2. closes control-plane integrity and product workflow gaps;
3. freezes the SEM protocol before building Runner clients;
4. proves real execution and recovery before claiming delivery integration;
5. validates Artifact and human acceptance as separate stages;
6. migrates MCP incrementally, without a flag-day switch;
7. introduces Runner evidence into cognition only through governed candidate/publication paths; and
8. treats production readiness as a separately evidenced acceptance gate.

Product workflow, AI Collaboration, requirements/planning UX and project lifecycle improvements remain central AI-PM outcomes; M1 addresses them alongside infrastructure work.

## 2. Planning baseline and evidence

### 2.1 Governance baseline

- dev-ai-om main after PR #11: 31a3f72720077ddc770d6b3cbddced0519b71a60.
- PR #10 Evidence Inventory and PR #11 Ecosystem Baseline V1.0 are merged.
- PR #11 was reviewed at exact head e55becb8e0e2685e3f1df50e0c9bda17a9001b77; no workflow runs were returned for that exact head. This is not a CI pass.
- DEV-GOAL-001's original AI-PM baseline 07f8197bbd47608716669591f9dc2c56bd635efd is retained as its historical trigger baseline. The ecosystem audit separately records AI-PM source anchor c966f7ca421691e0676ccd965f38b81b46a35fa5. Refresh moving HEADs before implementation.

### 2.2 Seven-repository source anchors

| Repository | Branch | Audited SHA |
|---|---|---|
| ai-pm | master | c966f7ca421691e0676ccd965f38b81b46a35fa5 |
| smark-sem | main | 4c4bce7038d1d67b49fdea13e74bf94ce85810a9 |
| smark-artifact-service | main | 972fd726c57ce314221af6f554cd957a37169ef0 |
| smark-linux-runner | main | 0e135683adf4744a845b8d80a33857c07287e264 |
| smark-window-runner | main | 1203a07472177485f56e3d086225e2fc8f06b460 |
| smark-mcp | main | 4343c87d5008f749d8bb6e38d16f67862f226a40 |
| lmms | main | 5bfb5ada154feba07b3cd55aba4e191e56e7e508 |

These are audit anchors, not a guarantee that branches remain at these commits.

### 2.3 Sequencing facts

- AI-PM embedded /mcp is the current live MCP path; SMARK-MCP main does not yet provide the complete gateway route/auth/upstream/business-tool chain.
- AI-PM ↔ SEM signed submit/get/release and Inbox idempotency exist, but do not prove real Runner execution or Data Channel integration.
- SEM Data Channel server work in PR #28 remains Draft/unmerged; protocol-owner decisions, validator coverage, reconciliation boundary, wire-freeze and merge remain gates.
- Linux/Windows Runner Data Channel clients and host wiring are absent from their audited default branches.
- Legacy apps/ai-pm-runner remains in AI-PM main as a preview MCP client fallback; retirement proposal PR #26 is Draft with failed checks.
- S05 evidence used a fake executor; the full real AI-PM → SEM → Runner → Harness → receipt → Run reconciliation → Delivery/Review/Human Acceptance chain is not proven.
- Artifact Service has API/worker/version/generation implementation, but delegation issuance/revocation and full delivery acceptance remain open; deployed runtime and release gates are not established.
- KB, PC and ProjC are distinct domains. Runner-origin evidence ingestion is not implemented; vector retrieval remains gated.

Revalidate all material facts before dispatch.

## 3. Execution strategy and dependency graph

Three connected lanes:

- **Lane A — AI-PM control plane:** M0 → M1 → M4.
- **Lane B — execution substrate:** M0 → M2 → M3 → M4 → M5.
- **Lane C — external access and cognition:** M0/M1 → M6; M4 → M7.
- **Operational convergence:** M8 consumes accepted evidence from required lanes.

```text
M0 Baseline & Governance
 ├── M1 AI-PM Control-Plane Integrity ───────────┐
 ├── M2 SEM Protocol Closure → M3 Runners ──────┼→ M4 Real Execution
 └── M6 MCP Gateway (after API/auth contracts)  │       ├→ M5 Artifact & Human Acceptance
                                                 │       └→ M7 Governed Cognition Evidence
                                                 └──────────────────────────────┐
                                                                                ↓
                                                                          M8 Production
```

This is a planning model. It does not create/activate Tasks or authorize parallel implementation.

## 4. Proposed phase order

| Phase | Milestones | Purpose | Gate |
|---|---|---|---|
| P0 — Baseline | M0 | Evidence, ownership and governance baseline | Owner accepts baseline scope and priority |
| P1 — Control + protocol | M1, M2 | Stabilize AI-PM business contracts and SEM wire contract | Human approval gates; SEM protocol owner freeze |
| P2 — Host integration | M3 | Implement bilateral Runner clients and host wiring | Per-OS validation |
| P3 — Real execution | M4 | Prove execution, recovery and AI-PM reconciliation | Real Harness E2E, no fake executor |
| P4 — Delivery acceptance | M5 | Prove Artifact to human acceptance | Artifact delegation/security gates |
| P5 — Access + cognition | M6, M7 | Safely introduce gateway and evidence learning | Security review; governed publication |
| P6 — Operations | M8 | Production readiness | Environment-specific human acceptance |

M6 may proceed in parallel after upstream API/auth contracts are stable. M7 design and evidence-schema work may start earlier, but production ingestion depends on M4.

## 5. Work packages

### WP-0 — Baseline reconciliation
Refresh all seven default-branch SHAs before implementation; reconcile open PRs, branch dependencies, exact-head CI and reviews; complete or explicitly close DEV-TASK-001–006 discovery; keep unknown runtime/deployment facts unknown. Deliver a dated baseline refresh and prioritized decision/risk register.

### WP-1 — Control-plane integrity and product workflows (M1)
Prioritize cross-project isolation, protected approval, lost updates, authenticated attribution and default-deny. Reconcile overlapping proposals before merging. Validate Goal/Requirement/Design/Task Plan/Task/Run handoffs and S01–S05 traceability. Advance AI Collaboration, S04 governance UI and project/repository lifecycle only through approved design and bounded Tasks. Deliver approved contracts, tests and product workflow acceptance evidence.

### WP-2 — SEM protocol closure (M2)
Close DEV-TASK-023 protocol-owner, validator and reconciliation gates. Reconcile PR #28 and identity lifecycle proposals against current SEM main. Freeze protocol only after explicit owner decisions and tests. Deliver versioned protocol, accepted server implementation and compatibility/negative-test evidence.

### WP-3 — Runner integration (M3)
Build Linux and Windows clients against the frozen protocol; wire host supervisors; validate enrollment/revocation, heartbeat, reconnect, process observations, cancellation and cleanup. Deliver per-platform integration and runtime acceptance reports.

### WP-4 — Real execution closure (M4)
Wire AI-PM Run to SEM and real Runner/Harness. Validate exactly-one-executor, fencing, retries, cancellation and recovery. Reconcile process/receipt evidence into AI-PM business Run state. Decide legacy Runner retirement only after parity and rollback. Deliver repeatable real execution E2E reports.

### WP-5 — Artifact and acceptance (M5)
Implement separately approved Artifact delegation issuance/revocation; verify immutable versions and LMMS file lifecycle; connect real outputs to Delivery, Review and human acceptance. Deliver named-environment acceptance evidence.

### WP-6 — MCP gateway migration (M6)
Establish upstream REST/API contracts before gateway tools. Implement auth, principal/project context, permission intersection and audit. Migrate small tool groups with parity and rollback. Deliver gateway acceptance and coexistence/rollback evidence.

### WP-7 — Cognition evidence integration (M7)
Finalize Runner evidence envelope and ingestion boundaries. Route technical facts to ProjC, product implications to PC and reusable knowledge to KB. Keep publication human-governed; no direct Runner writes to published cognition. Deliver candidate ingestion, review and authority-aware retrieval evidence.

### WP-8 — Production readiness (M8)
Verify threat model, TLS/secrets/identity/network boundaries, operational metrics, backup/restore, rollback, upgrade and incident response. Deliver production readiness dossier and explicit human release/acceptance decision.

## 6. Prioritization rules

Rank work by: (1) security, authorization and data-integrity risk; (2) blockers for real execution and human acceptance; (3) product/user workflow impact; (4) cross-repository integration risk; (5) reversibility and cost of delay; (6) evidence quality and testability.

Do not prioritize by repository age, number of open PRs, code volume or ease of merging. A green PR is not necessarily the highest-value next step.

## 7. Risk register

| Risk | Impact | Mitigation / gate |
|---|---|---|
| SEM protocol changes before freeze | Runner rework | Owner-approved freeze before M3 |
| Legacy and successor Runner execute concurrently | Duplicate side effects | Exactly-one-executor and rollback proof |
| Fake executor mistaken for real E2E | False acceptance | Real Harness and named Runner runtime evidence |
| AI-PM and SEM business authority overlap | Incorrect completion/approval | Business state and human acceptance remain in AI-PM |
| Artifact delegation lacks durable revocation/audit | Unauthorized access | Persisted ledger, scope tests, independent security review |
| MCP gateway couples to DB or duplicates logic | Security/consistency drift | Upstream API adapters and incremental migration |
| Runner evidence bypasses cognition governance | False formal knowledge | Candidate-only ingestion and human publication |
| Branch/PR baseline drifts | Stale decisions | Refresh exact HEAD, PR, CI and review at each gate |
| Scope expands into internal coding Agent | Strategic divergence | Retain external Harness delegation boundary |

## 8. Verification and acceptance policy

Every Milestone acceptance packet includes exact repositories/branches/SHAs; PR state and merge commit; test names/results and exact-head CI; migration/compatibility evidence; runtime environment and observation time; independent review disposition; limitations, risks and rollback; explicit human decisions for protected approval, release and final acceptance.

Use IMPLEMENTED, PARTIALLY_IMPLEMENTED, DESIGNED, PROPOSED and UNKNOWN. State verification scope precisely: source-present, unit-tested, integration-tested, E2E-verified, runtime-observed or not-verified.

## 9. Authorization boundary

This plan authorizes no implementation, PR merge, protocol freeze, permission change, production operation, deployment, package/image publication, release or final acceptance. It proposes sequence and acceptance gates only. Existing Task authorizations remain limited to their stated scope. New executable Tasks, Milestone activation and scope expansion require explicit Owner approval. Formal product/architecture/security decisions remain subject to canonical governance.

## 10. Open decisions for Owner

1. Should M1 control-plane/product workflow integrity be the first implementation priority alongside SEM protocol closure, or should one lane be serialized?
2. Should M4 require both Linux and Windows for first real E2E acceptance, or validate one platform first?
3. Should M6 MCP gateway work proceed in parallel once upstream API/auth contracts are stable?
4. Approve or revise the M0–M8 order and acceptance boundaries.
5. Activate specific Milestones and authorize executable Tasks only after plan acceptance.

Until those decisions are made, this document remains a planning proposal.
