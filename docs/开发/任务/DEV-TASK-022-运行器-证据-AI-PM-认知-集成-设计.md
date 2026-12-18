# DEV-TASK-022 — Runner Evidence to AI-PM Cognition Integration Design

- Task ID: `DEV-TASK-022`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `ARCHITECTURE + INTEGRATION DESIGN`
- Status: **In Progress**
- Authorization: **Authorized** — design/documentation revision only; source implementation, protocol freeze, PR merge, deployment and release are not authorized
- Last Updated: `2026-12-09`
- Execution Links: [Runner Evidence → AI-PM Cognition Integration Design V1](../../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md); [first independent review](../../reviews/DEV-TASK-022-INDEPENDENT-ARCHITECTURE-REVIEW-2026-12-07.md); [second independent review](../../reviews/DEV-TASK-022-SECOND-INDEPENDENT-REVIEW-2026-12-07.md); [cross-repository gate plan](../../plans/DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md); [2026-12-09 execution report](../../../result/DEV-TASK-022/DEV-TASK-022-LIVE-GATE-REFRESH-EXECUTION-REPORT-2026-12-09.md); [Project Control acceptance](../../../result/DEV-TASK-022/PROJECT-CONTROL-ACCEPTANCE-2026-12-09.md)
- Result Directory: [result/DEV-TASK-022/](../../../result/DEV-TASK-022/README.md) — execution report and Project Control acceptance index
- Priority: P1 (cross-repository architecture; not a product-severity classification)
- Created: 2026-12-07
- Related repositories: `ai-pm`, `smark-sem`, `smark-linux-runner`, `smark-window-runner`
- Related domains: ProjC, PC, Run/Execution, Delivery/Review/Acceptance, KB

## Objective

Define a governed, evidence-preserving integration that allows Linux and Windows Runners to contribute trustworthy project technical evidence to AI-PM, while keeping SEM execution lifecycle, AI-PM Run/Delivery records, ProjC technical cognition and PC product cognition distinct.

The design must establish how:
1. Runner identity, host/OS/toolchain/capability and execution-environment observations are captured and attributed to the correct project/repository.
2. SEM preserves execution identity, environment snapshot, event/receipt provenance and delivery evidence.
3. AI-PM turns eligible technical observations into ProjC candidate sources/evidence/proposals, without direct Runner writes to formal cognition.
4. Verified execution outcomes can be associated with PC Feature/Scenario as evidence, without treating a successful process exit as proof of product correctness.
5. Human governance, revocation, freshness, conflict handling, retention and audit work across the boundaries.

## Source baseline and known facts

The initial design baseline is the 2026-12-07 cross-repository audit recorded in:
[SEM, Artifact, Runner and LMMS Integration — Current-State Audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md).

The audited source heads were:
- `ai-pm/master`: `c966f7ca421691e0676ccd965f38b81b46a35fa5`
- `smark-sem/main`: `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`
- `smark-linux-runner/main`: `0e135683adf4744a845b8d80a33857c07287e264`
- `smark-window-runner/main`: `1203a07472177485f56e3d086225e2fc8f06b460`

These are historical audit anchors, not claims about current HEAD. Re-fetch exact default-branch heads and relevant PRs before implementation.

Known baseline qualifications:
- AI-PM consumes SEM SDK/protocol and has dispatch/sync/release adapter wiring; this does not establish a complete real Runner delivery loop.
- SEM Platform signed submit/get/release and Runner identity services exist, while Runner Data Channel V1 and associated cross-repository review gates were still Draft/review-gated at the audited heads.
- Linux Runner has a local process/cgroup supervisor; SEM enrollment/data-channel integration remained gated.
- Windows Runner has a .NET 10/WPF local supervisor and Job Object containment; SEM enrollment/WSS and AI-PM delegated-grant integration remained gated.
- AI-PM already has a repository-analysis → ProjC proposal path (`derive_projc_cognition`); that path is not evidence of Runner-originated ingestion.
- ProjC has `repository`, `tech_stack` and `repository_module` object types and a human-governed proposal/publication lifecycle.
- PC is a separate product cognition domain. PC and ProjC are project-scoped in the audited implementation.
- The audited S05 E2E uses a fake executor; it is not proof of real SEM → Runner → Delivery → human Acceptance.

## Required cognition context

Load and apply:
- [Cognition Loading Policy](../../cognition/loading-policy.md)
- [Project Cognition / ProjC](../../cognition/project-cognition.md)
- [Product Cognition / PC](../../cognition/product-cognition.md)
- [AI-PM capability inventory](../../capabilities/ai-pm-capability-baseline.md)
- The current SEM/Runner integration audit and current AI-PM Run/Execution, ProjC and PC source evidence.

Keep the domain meanings strict:
- **ProjC**: repository identity, technology stack, repository modules and technical implementation facts.
- **PC**: product capabilities, features, actors, scenarios, processes and business/product semantics.
- **Run / Execution**: execution attempts, lifecycle, logs, events and process outcomes.
- **Delivery / Review / Human Acceptance**: separate delivery and validation/acceptance stages.
- **SEM**: execution coordination and Runner-facing protocol boundary.
- **Runner**: execution host and source of signed/attributed observations, not a cognition authority.

## Scope

1. Define trust boundaries and responsibilities across Runner, SEM, AI-PM and cognition domains.
2. Define identity and attribution: Runner identity, SEM enrollment, project binding, repository binding, run/task/revision binding and credential/grant lifecycle.
3. Define a versioned evidence envelope with source identity, issuer, subject, observation time, ingestion time, nonce/sequence or replay protection, integrity/authentication, provenance, scope, confidence, expiry/freshness and redaction metadata.
4. Separate host inventory/capability evidence, repository/module evidence, per-run environment snapshots, process outcomes, test results and product-validation evidence.
5. Define how technical observations become ProjC source/evidence/proposal inputs using existing governed lifecycle; do not invent direct writes into published versions.
6. Define how execution evidence may be linked to PC Feature/Scenario through explicit typed, traceable relationships and validation claims; do not auto-create or publish PC truth.
7. Define Linux and Windows parity requirements and platform-specific fields without assuming identical collection mechanisms.
8. Define freshness, drift, revocation, host reassignment, project/repository reassignment, duplicate/replay, partial upload, offline buffering, conflicting observations and deletion/retention behavior.
9. Define security/privacy controls for secrets, environment variables, paths, usernames, IPs, source contents, test output and artifact references.
10. Define observability, audit events, failure states and recovery/reconciliation.
11. Produce phased rollout and acceptance criteria that do not depend on unapproved implementation.
12. Identify the required source/API/schema changes per repository as proposals only, with explicit owners and dependency order.

## Non-goals

- No direct Runner → PC or Runner → ProjC database writes.
- No automatic formal cognition approval/publication.
- No assumption that Runner capability inventory proves a repository uses that technology.
- No assumption that process exit code 0 proves a Task, Feature or Scenario is correct.
- No replacement of AI-PM Run, Delivery, Review or Human Acceptance domains.
- No merging SEM and AI-PM responsibilities.
- No implementation source/configuration/migration/test changes.
- No runner enrollment, credential issuance, host commands, deployment, release or production data changes.
- No PR merge or rebase.

## Deliverables

1. Cross-repository context and current-state evidence matrix.
2. Trust-boundary and responsibility architecture.
3. Evidence taxonomy and versioned envelope proposal.
4. Identity/authorization/attribution and anti-replay model.
5. Runner → SEM → AI-PM ingestion and reconciliation sequence.
6. ProjC technical evidence/proposal lifecycle mapping.
7. PC Feature/Scenario evidence-linking and validation-strength model.
8. Linux/Windows capability parity matrix.
9. Threat model, privacy/redaction, retention and revocation policy.
10. Failure/retry/idempotency/concurrency behavior.
11. Phased implementation plan with repository-specific change inventory.
12. End-to-end acceptance matrix, including negative and adversarial cases.
13. Open Owner decisions and explicit implementation authorization boundary.

## Acceptance criteria

- Every evidence class has a named producer, authority, consumer, subject scope and lifecycle.
- Runner identity and project/repository/run attribution are authenticated and cannot be supplied as arbitrary client claims.
- Evidence is integrity-protected, replay-resistant, traceable to an immutable execution/source anchor and safely deduplicated.
- Host capability, repository fact, per-run environment and product validation are not conflated.
- ProjC candidates preserve source, evidence, observed commit and freshness; formal publication remains human-governed.
- PC links express a bounded validation claim, identify the exact Feature/Scenario and requirement/revision under test, and preserve test/evidence provenance.
- Process success, test pass, delivery submission, review and human acceptance remain distinct outcomes.
- Linux and Windows behavior is comparable at the contract level, with explicit platform-specific qualification.
- Secrets and sensitive host data are excluded or redacted by default.
- Reassignment, revocation, expiry, stale observations, replay, duplicate and conflicting evidence have defined outcomes.
- No implementation is described as complete based solely on a design, Draft PR or fake-executor test.

## Authorization boundary

This task authorizes architecture/design documentation and read-only source/contract inspection only. It does not authorize implementation in `ai-pm`, `smark-sem`, either Runner repository or other repositories. It does not authorize schema/API/protocol changes, credentials, runner enrollment, host execution, tests, PR creation, merge, deployment or release. Each implementation tranche requires separate explicit Owner authorization.

## Initial status

Design task registered. No implementation agent assigned. No source changes performed.


## Independent review update — 2026-12-07

Independent architecture review completed: [DEV-TASK-022 Independent Architecture Review](../../reviews/DEV-TASK-022-INDEPENDENT-ARCHITECTURE-REVIEW-2026-12-07.md).

Disposition: **Conditional acceptance for continued design only; not design freeze and not implementation-ready.**

Key findings:
- Host inventory remains SEM/Runner operational metadata by default; it is not a current ProjC object type.
- ProjC needs an explicit Runner-origin source/proposal contract; the existing origin allowlist and repo_analysis path cannot be reused by mislabeling.
- PC Feature/Scenario validation evidence association is unverified; ProjC implements is not a test-validation relation.
- Separate transport authentication, Runner attestation and SEM receipt signing.
- Execution, verification, scenario coverage, review and acceptance are orthogonal dimensions.
- Resolve multi-layer idempotency, cryptographic profile and shared-host collection/privacy policy before implementation.

The design V1 has been revised for the first set of corrections. DEV-TASK-022 remains In progress pending V1.1 and a second review. This review authorizes documentation only.


## V1.1 design refinement update — 2026-12-07

Added Section 18 to the design draft:
- source-of-truth ownership matrix;
- explicit ProjC Runner-origin source_kind and origin_kind proposal;
- multi-layer idempotency matrix;
- distinct channel authentication / Runner-origin integrity / SEM receipt trust claims;
- shared-host collection authorization and privacy policy;
- exact-head real Linux/Windows Runner and AI-PM E2E dependency gates.

This is still a proposed design. Exact current source constraints, schema, actor semantics and protocol compatibility require re-audit before implementation. A second independent review remains required.


## Second independent review update — 2026-12-07

Completed [DEV-TASK-022 Second Independent Review](../../reviews/DEV-TASK-022-SECOND-INDEPENDENT-REVIEW-2026-12-07.md).

Disposition: **Conditional acceptance for continued design only; not design freeze or implementation-ready.**

Key corrections:
- SEM Data Channel V1 does not transport arbitrary test/artifact evidence and does not define a Runner-signed evidence envelope; internal HTTP is not transport security.
- PC `test_result` evidence can attach to a PC object revision, but no dedicated Run/Delivery/attempt/verifier/environment pins exist.
- ProjC's three seeded object types are distinct from its relationship/conflict aggregates; source_kind and origin_kind are separate constraints.
- ProjC source registration lacks row-level natural-key idempotency.
- SEM PR #28 R2 remains Draft and requires R3 review; Runner Linux/Windows mainlines still lack SEM Data Channel clients; Windows transport documentation is stale (WSS vs SEM HTTP V1 direction).

DEV-TASK-022 remains In progress. Implementation is blocked on upstream SEM/Runner gates and separate authorization.


## Cross-repository gate plan — 2026-12-07

Added [Cross-Repository Gate and Delivery Plan](../../plans/DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md).

The plan decomposes the remaining path into SEM contract/R3, Linux and Windows clients, cross-platform interoperability, AI-PM real Run reconciliation, Delivery/Review/Human Acceptance, conditional evidence-transport and PC traceability extensions, ProjC source idempotency, quarantined cognition intake and independent closure.

It records entry criteria, exit evidence, repository ownership, cross-platform acceptance matrix and sequencing prohibitions. The current upstream blockers remain open; no gate is marked passed by this planning document. DEV-TASK-022 remains In progress and conditional for design continuation only. This update does not authorize source implementation, runner enrollment, credentials, host execution, PR creation, merge, deployment or release.


## Live gate evidence refresh — 2026-12-07

Added [Live Cross-Repository Gate Evidence Ledger](../../plans/DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md).

The refresh confirms identity-client progress on Linux and Windows feature branches with exact-head CI success, while both default branches remain unchanged and neither Runner repository has an open PR. These clients do not implement the SEM Data Channel (heartbeat/dispatch/telemetry); G2-L/G2-W remain blocked.

SEM PR #28 R2 exact-head CI is green but R3 review is absent and the PR remains Draft. SEM PR #33 R6 exact-head contract validation is green but fresh independent review and IDL-OD-08 remain open. AI-PM real Run reconciliation remains unproven; no gate is closed by this refresh.

DEV-TASK-022 remains In progress. This was a read-only source/CI/PR audit plus documentation update only; no source implementation or runtime operation was performed or authorized.


## SEM Data Channel R3 review update — 2026-12-07

Added [SEM Data Channel V1 R3 Independent Source Review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md), reviewed against SEM PR #28 exact head `a62e728b2a810165597a652b5e84898d04159b14`.

Disposition: **CHANGES_REQUIRED — not accepted for merge**.

Two concurrency findings were recorded:
- R3-01 (P1): claim and release acquire the execution/delivery rows in opposite order, creating a PostgreSQL deadlock window under concurrent claim/release.
- R3-02 (P2): concurrent resource-report submissions for one Runner can exceed the configured keep-last-N retention bound because insert/prune is not serialized per Runner.

Exact-head CI runs `47538727335` and `47538727340` were successful. They do not close the findings. The review was read-only GitHub source/contract inspection; no local tests, source edits, formal GitHub review event, merge or runtime operation was performed. PR #28 remains Draft. A fresh review is required after fixes on a new exact head.

The SEM §14.2/§14.3 Owner decisions and §14.5 Data Channel validator extension remain open; the protocol remains DRAFT / NOT wire-frozen. DEV-TASK-022 remains In progress and conditional for design continuation only. This review does not authorize source implementation.


## SEM R3 remediation follow-up — 2026-12-07

Registered [DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) to track the two exact-head R3 findings in SEM PR #28.

DEV-TASK-023 is **Proposed / not implementation-authorized**. It assigns source ownership to `smark-sem` and defines the lock-order and per-Runner retention corrections, deterministic PostgreSQL regression tests, exact-head CI evidence and fresh independent review criteria. It does not authorize SEM source changes, Runner/AI-PM integration, protocol freeze, merge or deployment.


## 2026-12-08 upstream gate status correction — SEM R3

The 2026-12-07 review sections above are preserved as historical snapshots. Their statement that SEM PR #28 still requires an R3 review is superseded by the fresh exact-head review completed on 2026-12-08:

- PR #28 exact head: `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`.
- R3-01 Claim/Release lock-order and deadlock regression: PASS.
- R3-02 per-Runner resource-report retention serialization: PASS.
- Exact-head CI run `47859635196`: SUCCESS.
- Exact-head contract validation run `47859635294`: SUCCESS.
- Review evidence: [SEM Data Channel V1 R3 Independent Source Review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md), 2026-12-08 addendum; implementation/acceptance record: [DEV-TASK-023](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md).

This closes the two R3 concurrency findings only. It does **not** close:
- SEM protocol-owner decisions and contract closure (§14.2, §14.3, §14.5);
- the explicit V1 uncertain/unreachable reconciliation boundary (§14.4);
- protocol wire-freeze or SEM PR #28 merge approval;
- Linux/Windows Runner Data Channel client implementation and host/daemon wiring;
- real cross-platform Runner → Harness execution and AI-PM Run/Delivery/Review/Acceptance E2E.

The architecture design may now treat the R3 concurrency remediation as passed evidence, but must continue to treat Data Channel V1 as Draft/not wire-frozen and must not begin Runner-client implementation without the remaining upstream gates and separate Owner authorization.


## Live gate refresh and design closure pass — 2026-12-09

Completed a read-only cross-repository refresh and design-reconciliation pass (GitHub API/`git ls-remote` only; no local checkouts, builds, tests, PR operations or runtime actions). Deliverables:

- Live ledger update: [Ledger §12](../../plans/DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md) — new default-branch heads (`ai-pm/master` `1e85c77d`, `sem/main` `73e64369`, `linux-runner/main` `59380b34`, `window-runner/main` unchanged `1203a074`), repositories renamed under the Idevance org, exact-head PR/CI revalidation.
- Design V1.2 candidate: [Design §20](../../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md) — baseline refresh and gate-checklist update; **all V1.1 architecture contracts remain valid and uncontradicted**; still Draft, not design freeze.
- Reconciliation/dependency/owner-decision record: [DEV-TASK-022 Review Reconciliation and Owner Decisions](../../plans/DEV-TASK-022-REVIEW-RECONCILIATION-AND-OWNER-DECISIONS-2026-12-09.md).

Material evidence changes recorded: SEM IDL-OD-08 decided and revoke implementation PR #35 exists, but the R6 identity-design review is owner-directed same-executor (explicitly not independent) and the revoke path drops the 900s quiescence gate; LNX-07 real cgroup acceptance merged to linux-runner main while issue #18 stays open; `idevance-sem-protocol 0.1.0` publish wrapper merged but unpublished (failed publish run, failing fix branch); ai-pm master gained `idevance-sem-sdk` consolidation with exact-head green PA-07/PA-08 CI. Unchanged and re-verified: SEM Data Channel stack all Draft with the contract still not on main and not wire-frozen; PR #28 unmerged at `1e29520` (zero GitHub review events); neither Runner mainline has a Data Channel client; ProjC `origin_kind`/`source_kind` allowlists and `pc.evidence` pin set unchanged at `1e85c77d`; AI-PM real Run/Delivery/Review/Acceptance remains unproven (mock executor; DEV-TASK-021 Proposed).

All gates remain open as dispositioned in Ledger §12.6. New owner decisions are registered as ODR-01…ODR-07. No gate is closed and no implementation is authorized by this pass. DEV-TASK-022 remains In Progress; the execution report is returned to the Project Control Session for independent reconciliation and acceptance.


## Project Control Session acceptance — 2026-12-09

The 2026-12-09 live evidence refresh and reconciliation submission is **ACCEPTED as a documentation deliverable for continued design work**. The acceptance record is [archived here](../../../result/DEV-TASK-022/PROJECT-CONTROL-ACCEPTANCE-2026-12-09.md), with the execution report and artifact index in [result/DEV-TASK-022](../../../result/DEV-TASK-022/README.md).

Acceptance scope:
- The submitted range `8cdb605..161784b` was independently compared: 7 commits, 7 changed files, no behind commits; file statistics match the handoff.
- The four reported default-branch SHAs, material PR states and selected exact-head CI runs were independently re-read and match the evidence ledger.
- Finding reconciliation, ODR-01…07 and the G0–G9 gate distinctions are accepted as a faithful current-state record, subject to the limitations stated in the report.
- The canonical execution report's commit index was corrected to include all seven commits, including `161784b`.

This is **not** final Task completion or approval/freeze of design V1.2. No gate is newly closed, ODR-01…07 remain Owner decisions, and no implementation/protocol-freeze/merge/deployment/release authority is granted.

Task Status remains **In Progress**; Authorization remains **Authorized — design/documentation revision only**.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
- 2026-12-09: Live gate refresh and design closure pass executed (read-only). Deliverables listed in the section above. Status remains **In Progress**; not Completed — pending Project Control Session reconciliation and acceptance.

- 2026-12-09: Project Control Session accepted the live refresh/reconciliation submission for continued design work; archived the execution report and acceptance record under `result/DEV-TASK-022/`. Status remains **In Progress**; design V1.2 is still Draft and Owner decisions ODR-01…07 remain open. Evidence: [acceptance record](../../../result/DEV-TASK-022/PROJECT-CONTROL-ACCEPTANCE-2026-12-09.md).
