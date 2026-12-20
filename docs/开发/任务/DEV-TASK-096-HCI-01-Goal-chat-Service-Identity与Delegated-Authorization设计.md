# DEV-TASK-096 — HCI-01 Goal-chat Service Identity 与 Delegated Authorization 设计

- Task ID: DEV-TASK-096
- Goal: DEV-GOAL-001
- Type: DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION
- Status: **In Progress**
- Authorization: **Authorized — bounded design and documentation only**; no source/test/schema/API/token/credential/runtime changes, PR/merge, release or deployment
- Last Updated: 2026-12-20
- Owner: Idevance Owner; coordinating role: Team Lead
- Execution Links: HCI-01 Alpha baseline; DEV-TASK-094 Candidate Intake discovery; DEV-TASK-095 OwnerScope identity/authorization audit
- Result Directory: result/DEV-TASK-096/ — populate with design and evidence
- Related: HCI-01 Goal-chat 1.0 Alpha; C-01; IVP-AI-PM-CANDIDATE-INTAKE-001 OQ-01/OQ-02; DEV-TASK-095 OQ-01…OQ-06
- Source baseline: AI-PM identity audit at 82529535f1356e0e9e5e7954f738a1336a89ca5c; exact central document blobs to be recorded in closeout

## 1. Objective

Define the smallest safe identity and delegated-authorization design that allows an independent Goal-chat runtime to submit a user-selected Candidate Handoff to AI-PM, without impersonating a human, trusting request-supplied OwnerScope, or granting broader Product/Project/Subject access.

Resolve the boundary between authenticated Goal-chat workload identity, the authenticated human principal authorizing the handoff, a narrow authorization/delegation for Candidate Handoff submission, and AI-PM's independent authorization and durable audit record.

The design must preserve HCI-01's independent Goal-chat domain model. Existing service JWT, personal CPK, Team CPK, Product Member roles and Project membership must not be assumed to provide this capability automatically.

## 2. Scope

- Compare service identity options using existing Idevance identity infrastructure and current AI-PM channels.
- Define caller authentication and principal separation.
- Define who authorizes a user delegation, how human authority over Product/Project OwnerScope is checked, and how grants are scoped, expired and revoked.
- Bind the minimum handoff permission to Goal-chat identity, OwnerScope, Goal-chat ID and handoff identity.
- Define AI-PM enforcement and dual-principal audit semantics.
- Define fail-closed behavior and Product/Project distinctions.
- Recommend a minimal Alpha path; defer general-purpose IAM/RBAC features.

## 3. Non-goals

- No code, API route, database schema/migration, token claim, credential or configuration changes.
- No issuing, reading, copying, rotating or revoking real credentials.
- No runtime authentication probes or test execution.
- No implementation, PR/merge, release or deployment.
- No general-purpose delegation platform or role/permission framework.
- No permission to read Goal-chat messages, attachments, sibling Subjects, repositories or Cognition stores merely because a handoff is authorized.
- No change to CUT authority, CUT confirmation, Cognition publication or Task creation.
- No assumption that Product Owner/Member responsibility roles alone define access eligibility.

## 4. Inputs and constraints

- HCI-01: OwnerScope is business ownership context, not an authorization grant.
- Candidate Intake Draft 0.1.0: AI-PM must authenticate and independently authorize each handoff; request fields cannot self-authorize.
- DEV-TASK-095: interactive human JWT exists; service JWT is rejected by business REST; personal and Team CPK are /mcp-only and have unsuitable actor semantics; no Goal-chat service/delegation path was evidenced.
- Team Harness credential is designed for Team-scoped /mcp tool access and does not represent a delegating human.
- Product and Project authorization differ; Product-scoped path remains fail-closed until eligibility and authoritative identity are verified.
- User selection authorizes submission of selected materials only; it does not confirm CUTs.
- Service identity and human delegator must remain distinct in all authorization and audit records.
- The narrow operation is Candidate Handoff submission only.

## 5. Deliverables

1. Service identity option analysis and recommended Alpha workload-authentication boundary.
2. Delegation lifecycle and authorization ceremony semantics, including issuer/authority, human eligibility, OwnerScope binding, operation, expiry and revocation.
3. Product/Project authorization matrix and explicit fail-closed rules.
4. AI-PM enforcement sequence and dual-principal audit requirements.
5. Minimal protocol amendments needed by IVP-AI-PM-CANDIDATE-INTAKE-001; do not freeze concrete wire fields or token claims without evidence.
6. Design review report, residual conditions and evidence archive.

## 6. Verification baseline

- Reuse exact evidence from DEV-TASK-095; refresh any source baseline before adding new implementation claims.
- Inspect relevant central identity/service credential/delegation contracts read-only if needed.
- Compare service JWT, Team CPK, personal CPK, and dedicated workload identity with narrow grant.
- Compare user-session forwarding, signed user assertion, and AI-PM-issued persisted delegation grant.
- Distinguish design capability from implemented capability.
- Do not access secrets or invoke runtime authentication.
- Unsupported issuer, token, claim, key, audience or revocation details remain TBD.

## 7. Acceptance criteria

- [ ] Service/workload identity is distinct from human principal and its authority boundary is explicit.
- [ ] Delegation issuer/authority and user authorization ceremony are explicitly defined or recorded as an Owner decision.
- [ ] Delegation is bound to tenant, OwnerScope kind/id, Goal-chat identity, delegating human and Candidate Handoff operation only.
- [ ] Expiry, revocation and authority-change behavior are defined.
- [ ] Product and Project eligibility are treated separately; unsupported Product scope remains fail-closed.
- [ ] AI-PM independently validates service identity and delegation on each handoff.
- [ ] Dual-principal audit records service caller and human delegator without impersonation.
- [ ] No access to unselected/private Goal-chat content or unrelated resources is implied.
- [ ] Candidate Intake protocol changes are minimal and do not alter CUT authority.
- [ ] Design, evidence, residual risks and Owner decisions are archived and linked.
- [ ] No implementation, credential, runtime, test, PR/merge/release/deployment operation occurs.

## 8. Dependencies and risks

Dependencies: HCI-01 Alpha baseline; DEV-TASK-094; DEV-TASK-095; current central identity and AI-PM auth baselines.

Risks: workload identity issuer and deployment trust are not established; Product eligibility is unresolved; a signed user assertion without durable revocation may be replayable; a generic delegation framework would overcomplicate Alpha.

If authority cannot be verified, AI-PM must reject the handoff. Do not fall back to Team CPK or a human-impersonating personal CPK.

## 9. Authorization boundary

- Authorized: read-only source/design/protocol inspection; analysis; design recommendations; documentation and evidence archive writes in Idevance/dev-ai-om.
- Prohibited: implementation repository writes; source/test/schema/migration/API changes; credential access or mutation; runtime probes; PR/merge; release/deployment.
- Authorization source: Owner go following DEV-TASK-095 and bounded DEV-TASK-096 design work.
- Stop conditions: source inspection requires secrets; service identity/delegation requires runtime validation; a decision changes OwnerScope semantics or broadens authorization beyond Candidate Handoff.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-20 | Team Lead | Registered and activated bounded service-identity/delegation design after DEV-TASK-095 identified missing Goal-chat delegation path | DEV-TASK-095 closeout; Owner go |

## 11. Status log

Append-only.

- 2026-12-20: Created as In Progress / Authorized (bounded design and documentation only). No implementation or credential/runtime operation is authorized.

## 12. Completion / closure

Complete after service identity and delegation design, Product/Project matrix, enforcement/audit sequence, protocol delta and residual Owner decisions are documented and reviewed. Implementation requires a separate Task and explicit authorization.
