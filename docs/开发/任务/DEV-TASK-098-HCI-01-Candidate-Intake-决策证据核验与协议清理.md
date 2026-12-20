# DEV-TASK-098 — HCI-01 Candidate Intake 决策证据核验与协议清理

- Task ID: `DEV-TASK-098`
- Goal: `DEV-GOAL-001`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Completed · AI-approved with conditions under delegated design-review authority**
- Design disposition: **Draft 0.2.1 decision-ready with conditions; NOT OWNER-ACCEPTED / NOT ACTIVATED / NOT IMPLEMENTATION-READY**
- Authorization: **Authorized — bounded read-only evidence review, semantic consistency cleanup and documentation only** under continuing Owner delegation; no implementation authority.
- Last Updated: 2026-12-21
- Owner: Idevance Owner; coordinating role: Team Lead
- Dependencies: DEV-TASK-093…097; HCI-01 Alpha baseline; Candidate Intake Protocol Draft 0.2.0; CUT Protocol V1.
- Result Directory: `result/DEV-TASK-098/`
- Source baseline: `Idevance/ai-pm` default branch `master` was checked at `82529535f1356e0e9e5e7954f738a1336a89ca5c` on 2026-12-21; this is the same exact HEAD used by DEV-TASK-095. Relevant source blob SHAs must be recorded in the evidence report before adding implementation claims.

## 1. Objective

Prepare Candidate Intake Draft 0.2.0 for Owner decision by (a) removing contradictions and stale TBD statements inherited from Draft 0.1.0, (b) refreshing the evidence basis for existing identity/authorization assumptions without accessing credentials or runtime, and (c) presenting concise, evidence-backed recommendations and consequences for unresolved Owner decisions.

This Task does not make Owner decisions on the Owner's behalf and does not claim the protocol is approved or implementation-ready.

## 2. Scope

1. Audit Draft 0.2.0 for contradictions between §§1–15 legacy text and §16 consolidated semantics.
2. Normalize protocol status/version, authority, lifecycle, identity, OwnerScope, grant, receipt, idempotency, CUT, testing and release language to one consistent semantic baseline.
3. Reconfirm the AI-PM source baseline and relevant read-only identity/authorization evidence (human principal, service JWT boundary, Team CPK/MCP boundary, Product and Project predicates); record exact commit/blob evidence and distinguish source fact from recommendation.
4. Prepare decision briefs for D-01, D-03, D-04, D-06, Product authorization readiness and selection-evidence trust boundary. Each brief must state question, evidence, recommendation, alternatives, consequences and unresolved unknowns.
5. Clarify what evidence is still required before any physical contract design can be considered ready.
6. Update protocol registry/catalog and task/evidence records consistently.

## 3. Explicit non-goals

- No source or test implementation, test execution, runtime authentication probe or credential access.
- No API route, transport, RPC/MCP endpoint, wire schema, JSON Schema, JWT claim, token, database schema, migration, configuration or infrastructure change.
- No protocol activation, implementation-ready declaration, PR, merge, release or deployment.
- No Owner decision or inferred approval for D-01/D-03/D-04/D-06, Product eligibility or selection trust.
- No expansion of Candidate Handoff authority, private Goal-chat content access, OwnerScope or CUT authority.
- No automatic creation/activation of a downstream implementation Task.

## 4. Required decision analysis

- **D-01 Workload identity:** assess conditional LMMS service JWT reuse against the existing service-JWT business REST rejection and the requirement for a dedicated client registration and AI-PM audience. Do not claim issuer/client/audience/rotation readiness without exact evidence.
- **D-03 Human eligibility:** compare exact OwnerScope owning-Team active human membership with Product Member/Owner and Project explicit-member alternatives. Preserve the distinction between visibility, responsibility and delegated operation authorization.
- **D-04 Grant lifetime:** retain one grant per handoff_id + content fingerprint. Recommend finite, short-lived, revocable grant semantics; do not invent a numeric TTL without measured workflow and security evidence. Define required decision inputs.
- **D-06 Invalidation:** assess tenant/OwnerScope disablement, delegator membership/authority loss, workload disablement, grant revocation/expiry and security suspension; identify who is authoritative for each signal and what cannot yet be observed.
- **Product authorization:** stable Product identity and verifiable resource-side authorization must be demonstrated; until then Product-scoped handoff remains fail-closed.
- **Selection trust:** make explicit that a fingerprint proves package integrity, not semantic correspondence between UI presentation and source messages; Owner must accept this trust boundary or commission a stronger proof design.

## 5. Deliverables

1. Cleaned Candidate Intake Protocol Draft 0.2.1 (semantic wording cleanup only; no physical binding freeze).
2. Evidence-backed Owner Decision Brief and source evidence matrix under `result/DEV-TASK-098/`.
3. Consistency review report and evidence README.
4. Updated Task Register and status board.

## 6. Acceptance criteria

- [x] No contradictory legacy TBD text remains where §16 has already established semantics.
- [ ] Protocol status consistently says Draft / Owner acceptance pending / not activated / not implementation-ready.
- [ ] Current AI-PM source HEAD and relevant source blob SHAs are recorded; DEV-TASK-095 evidence is either confirmed or explicitly superseded.
- [ ] Implemented facts, design recommendations, assumptions and unknowns are clearly separated.
- [ ] D-01/D-03/D-04/D-06 and Product/selection trust decisions each have evidence, recommendation, alternatives and consequences.
- [ ] No numeric TTL, issuer readiness, eligibility rule or invalidation authority is silently promoted to Owner decision.
- [ ] Candidate Handoff receipt and CUT lifecycle remain strictly separate.
- [ ] Protocol registry, catalog, task record and result archive agree on version and status.
- [ ] No implementation, credential, runtime, test, API/schema, PR/merge/release/deployment action occurs.

## 7. Review and completion policy

The coordinating session may perform a bounded consistency review under delegated design-review authority and record **AI-APPROVED WITH CONDITIONS** if warranted. It must not claim independent reviewer provenance. Any unresolved Owner decision remains visibly pending and is not checked off as Owner acceptance.

## 8. Authorization boundary

Authorized: read-only GitHub source/document inspection; semantic analysis; protocol wording cleanup; decision briefs; evidence and task documentation writes in `Idevance/dev-ai-om`.

Prohibited: implementation repository writes; test source or test execution; secrets/credential access; runtime probes; API/DB/schema/token/config changes; PR/merge/release/deployment; physical contract implementation.

## 9. Status log

| Date | From → To | Reason / evidence | Actor |
|---|---|---|---|
| 2026-12-21 | Proposed → In Progress | Owner instruction “go” after DEV-TASK-097; bounded evidence/decision-readiness and semantic cleanup registered. | Team Lead |

## 10. Completion and review disposition

- **Completed · AI-approved with conditions** under delegated design-review authority.
- Candidate Intake Protocol Draft 0.2.1 removes stale Draft 0.1.0 wording and aligns receipt, workload identity, grant, OwnerScope, decision and implementation-gate semantics.
- Evidence report: [Candidate Intake Owner decision brief and evidence verification](../../../result/DEV-TASK-098/Candidate-Intake-Owner决策简报与证据核验-2026-12-21.md).
- Evidence archive: [result/DEV-TASK-098](../../../result/DEV-TASK-098/README.md).
- AI-PM source HEAD was confirmed unchanged at `82529535f1356e0e9e5e7954f738a1336a89ca5c`; relevant blob SHAs recorded in the report.
- Review provenance: coordinating design session; not independent reviewer review.
- Owner decisions D-01/D-02/D-03/D-04/D-06, C-01 and SEL-01 remain pending. No Owner acceptance is inferred.
- No implementation, test execution, credential access, runtime probe, API/schema/token/database/config change, PR/merge, release or deployment occurred or was authorized.
