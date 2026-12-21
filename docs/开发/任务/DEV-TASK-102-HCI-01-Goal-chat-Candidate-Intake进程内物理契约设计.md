# DEV-TASK-102 — HCI-01 Goal-chat Candidate Intake 进程内物理契约设计

- Task ID: `DEV-TASK-102`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: **Authorized** — Owner 已授权持续推进设计/文档工作；本次明确指令 “go”，范围仅限进程内 Candidate Intake 物理契约设计与相关文档修订
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Execution Links: Documentation-only updates in `Idevance/dev-ai-om`; no implementation branch or PR
- Result Directory: `result/DEV-TASK-102/`
- Related Requirements / Work Items / Milestones / WorkPackages: HCI-01; DEV-TASK-094–101
- Source baseline:
  - `Idevance/dev-ai-om` main: Candidate Intake Protocol Draft 0.2.4 (blob `7ae32efeac66aa19b3d09b250faa4d3dc0e0e3d6`); Goal-chat design baseline blob `7d8029d87b8818e0a61234ce92068638d2bd57cc`
  - `Idevance/ai-pm` master: `apps/pm-api/src/support.rs` blob `e37d4d83c0b9f748cf3c786456dca9daddf931e0`; `apps/pm-api/src/auth.rs` blob `ddb8348655d720be34d44ab36175d26c77123e10`; `apps/pm-api/tests/ai_role_policy_authority.rs` blob `9b57716f25b40895f3b87f45358cbba33397d279`; `crates/pm-application/src/interaction.rs` blob `baec99495d5b52a94489a5103b3117cd6618b1bb`
  - Source inspection is read-only; exact repository head SHA was not returned by the file-content calls and is not inferred.

## 1. Objective

Define the smallest safe in-process application contract for Goal-chat → AI-PM Candidate Intake under the Owner-confirmed single deployment boundary. Preserve explicit user consent, exact OwnerScope authorization, durable handoff receipt, atomic/idempotent acceptance, replay protection and audit, while removing the obsolete service-JWT / opaque service-to-service grant design.

## 2. Scope

- Inspect current AI-PM human authentication, human decision channel gate, OwnerScope/owning-Team authorization patterns and transactional application-service conventions.
- Define the internal application boundary, trusted human context flow, submit command, receipt and package persistence semantics.
- Define identity binding, fingerprinting responsibilities, duplicate/replay behavior, transaction and audit invariants, failure/retry behavior.
- Revise Candidate Intake Protocol to Draft 0.2.5 and add a bounded physical-contract design record.
- Identify unresolved schema-level details only where evidence is insufficient; avoid speculative framework expansion.

## 3. Non-goals

- No code, tests, API/DTO implementation, migrations, database changes, configuration, credentials, runtime probes or deployment.
- No public HTTP endpoint or Goal-chat service identity, service-JWT, audience grant or independently deployed service.
- No CUT creation/confirmation/freeze/dispatch implementation; AI-PM retains those authorities.
- No new generic workflow, approval engine, event bus or outbox unless a concrete existing requirement is demonstrated.
- No automatic acceptance of Product-scoped handoff; Product identity/authorization remains fail-closed until proven.

## 4. Inputs and constraints

- DEV-TASK-101 Owner decision: Goal-chat is an independent domain module inside AI-PM, not a separately deployed microservice.
- Candidate Intake Protocol Draft 0.2.4 and HCI-01 design baseline.
- AI-PM auth layer resolves `AuthedPrincipal`; `require_human_decision_context` allows only interactive/off channel and verifies `core.principal.kind='human'`.
- AI-PM's project visibility/administration patterns use target Project owning-Team membership/Owner checks; Project Member Owner rows are responsibility records, not owning-Team authority.
- Existing application services use database transactions and append audit records in the same transaction for coupled business changes.

## 5. Deliverables

1. Physical-contract design record under `result/DEV-TASK-102/`.
2. Candidate Intake Protocol Draft 0.2.5, aligned to in-process module boundary.
3. Task/status register updates and a concise evidence index.

## 6. Verification baseline

- Source baseline: exact file blob SHAs recorded above; read-only source inspection.
- Contract baseline: DEV-TASK-101 supersedes independent workload identity assumptions for Alpha; AI-PM retains Candidate Intake, receipt, CUT and Task authority.
- Design checks: trusted context cannot be client-asserted; explicit consent binds the exact submitted package; OwnerScope is checked by AI-PM; receipt is durable before success; same-key/same-content retry is stable; same-key/different-content conflicts; receipt does not imply CUT creation.
- Review checks: transaction atomicity, concurrent duplicate submission, cross-tenant isolation, scope mismatch, inactive/non-human principal, machine channel, Product fail-closed behavior, unknown commit outcome and retry.
- No tests are run because this Task is design/documentation only.

## 7. Acceptance criteria

- [x] A minimal in-process module/application interface and trusted human-context path are specified.
- [x] Explicit consent, OwnerScope eligibility and tenant/scope/operation binding are specified.
- [x] Durable receipt and candidate package persistence are atomic; success is returned only after commit.
- [x] Idempotency, replay, concurrent duplicate and changed-payload behavior are specified.
- [x] Audit evidence and failure/retry semantics are specified.
- [x] CUT and Task authority remain exclusively with AI-PM.
- [x] Protocol Draft 0.2.5 and design evidence are consistent with DEV-TASK-101.
- [x] No implementation, test, schema, runtime, PR, merge, release or deployment action is performed.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-101; DEV-TASK-099 semantic decisions as amended by DEV-TASK-101.
- Risks: Product identity/authorization is not proven; selection UI/source semantic correspondence is not proven by a fingerprint; exact schema types/retention and transaction implementation require later source-aware implementation design.

## 9. Authorization boundary

- Authorized actions: read AI-PM source/docs; create/update design and governance documentation in `Idevance/dev-ai-om`; update task register and evidence archive.
- Prohibited actions: code/API/DTO/schema/migration/test changes in any repository; credentials; runtime/DB probes; PR/merge/release/deployment.
- Authorization source: Owner's standing authorization for design/documentation work and current explicit “go”, 2026-12-21.
- Stop conditions: any need to change Owner-approved deployment boundary, Product authorization semantics, CUT/Task authority, or implementation scope.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-21 | AI Team Lead | Registered and started bounded design Task after Owner “go”; inspected protocol 0.2.4 and AI-PM auth/transaction patterns | Source blob SHAs in Source baseline; design record in result directory |

## 11. Status log

- 2026-12-21: Created as **In Progress / Authorized** under the Owner's standing design/documentation authorization and explicit “go”. Scope excludes implementation and deployment.
- 2026-12-21: **In Progress → Completed**; design candidate reviewed and AI-approved with conditions. No independent reviewer review was performed; implementation remains unauthorized.

## 12. Design review and completion

**Review outcome: AI-approved with conditions; consistency PASS WITH CONDITIONS.** The design record, protocol Draft 0.2.5 and HCI-01 baseline were read back from GitHub and checked for the same in-process boundary, trusted human context, OwnerScope authorization, atomic durable receipt, idempotency, audit and CUT/Task authority separation. This is a coordinating design review in the same control conversation, not an independent reviewer review.

Conditions retained:

1. Product-scoped authorization remains fail-closed until Product identity/owning-Team eligibility is proven.
2. UI/source semantic correspondence is not proven by fingerprint; the SEL-01 trust boundary remains.
3. Exact schema types/indexes, canonical serialization/fingerprint algorithm, error envelope, retention and transaction isolation remain implementation-level decisions requiring source-aware evidence.
4. Implementation, tests, API/schema/migrations, PR/merge/release/deployment remain separately unauthorized.

**Completed · AI-approved with conditions.** Design completion does not authorize implementation.
