# DEV-TASK-095 — HCI-01 Goal-chat OwnerScope 身份与授权能力审计

- Task ID: `DEV-TASK-095`
- Goal: `DEV-GOAL-001`
- Type: `DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed · AI-approved with conditions under delegated design-review authority**
- Authorization: **Authorized — bounded read-only discovery, analysis and documentation only**; no source/test changes, schema/API implementation, PR/merge, release or deployment
- Last Updated: `2026-12-20`
- Owner: Idevance Owner; coordinating role: Team Lead
- Execution Links: Read-only inspection only; no implementation branch or PR
- Result Directory: [result/DEV-TASK-095/](../../../result/DEV-TASK-095/README.md) — closeout report and evidence index archived
- Related Requirements / Work Items / Milestones / WorkPackages: HCI-01 Goal-chat 1.0 Alpha; C-01; DEV-TASK-094 OQ-01/OQ-02
- Source baseline: Pin current `Idevance/ai-pm` and relevant identity/authorization source baselines to exact commit SHAs before conclusions

## 1. Objective

Determine whether the current Idevance identity, Product/Project ownership, membership and authorization capabilities can safely support an independent Goal-chat runtime submitting candidate handoffs to AI-PM under a user-authorized Product or Project OwnerScope.

Clarify the distinction between:
- authenticated human principal;
- Goal-chat runtime/service identity;
- user delegation / acting-on-behalf-of semantics;
- Product and Project identity;
- membership / access eligibility;
- operation authorization;
- OwnerScope as business context versus authorization grant.

Produce an evidence-backed reuse/gap recommendation. Do not assume that Product Member membership, Team/Harness credentials or an ordinary user JWT automatically authorizes Goal-chat.

## 2. Scope

- Read-only inventory of AI-PM Product and Project identity, membership, role, visibility and authorization paths.
- Inspect existing authentication principal types, service/machine credential channels, delegation support, revocation and audit semantics.
- Map current Product/Project authorization to Goal-chat OwnerScope requirements, including Product-scoped and Project-scoped behavior.
- Determine whether an independent Goal-chat runtime can authenticate and submit on behalf of an authorized user without impersonating a human or gaining ambient access to private Subject content.
- Check current central IAM/identity and cross-repository protocol records for reusable identity/delegation contracts.
- Propose the smallest missing authorization contract if the existing capability is insufficient; label unknowns and do not invent claims or token fields.
- Record explicit fail-closed behavior for unsupported or unverified scopes.

## 3. Non-goals

- No code, test, schema, migration, API, token, credential or configuration changes.
- No issuing, reading, copying, rotating or revoking real credentials.
- No runtime authentication probes or mutable environment tests.
- No implementation, PR/merge, release or deployment.
- No change to CUT authority or Candidate Intake payload semantics.
- No authorization of Goal-chat to read all Subject messages, attachments, sibling Subjects or external repositories.
- No expansion of Product/Project domain membership semantics beyond the evidence-backed audit.

## 4. Inputs and constraints

- HCI-01 Goal-chat 1.0 Alpha baseline and Candidate Intake Contract V0.1.
- DEV-TASK-094 closeout report and `IVP-AI-PM-CANDIDATE-INTAKE-001` Draft 0.1.0.
- HCI-01 cross-document review condition C-01: Product identity and verifiable authorization interface not yet proven available.
- AI-PM source baseline must be pinned to exact HEAD and exact file blob SHAs.
- Product Membership, Product Owner responsibility, Project access eligibility and operation authorization are distinct concepts unless source evidence proves otherwise.
- Service identity must not impersonate a human principal; user delegation must be explicit, scoped, revocable and auditable.
- Product-scoped Goal-chat must fail closed until stable Product identity and authorization are verified.
- Existing Goal-chat OwnerScope is not itself an authorization grant.

## 5. Deliverables

1. [Exact-source capability inventory and authorization matrix](../../../result/DEV-TASK-095/Goal-chat-OwnerScope-身份与授权能力审计-2026-12-20.md) covering human, service, personal CPK and team CPK channels.
2. Product/Project OwnerScope mapping and reuse/gap conclusion: Product/Project identities exist, but no independent Goal-chat service identity + user delegation + OwnerScope authorization path is evidenced.
3. Minimal semantic design recommendation: separate service caller and delegating human; bind scope/operation/expiry/revocation; dual-identity audit; no token claims or API schema frozen.
4. Fail-closed conditions and six open questions documented.
5. Result index: [DEV-TASK-095 evidence archive](../../../result/DEV-TASK-095/README.md).

## 6. Verification baseline

- Pin AI-PM main HEAD and exact source blob SHAs before capability claims.
- Inspect both implementation and authoritative design/decision documents; distinguish current code from historical proposals.
- Map: authentication, principal kind, tenant scope, Team/Product/Project scope, membership eligibility, operation authorization, delegation, revocation, audit, cross-tenant denial, and private-content access.
- Existing test definitions/results may be inspected read-only; no test execution is authorized.
- Every matrix row must be classified as Implemented, Partial, Documented-only, Absent or Unknown, with exact evidence.
- Stop if proving a claim would require secrets, credentials or runtime mutation.

## 7. Acceptance criteria

- [x] Current AI-PM identity and Product/Project authorization sources are pinned to exact commits and blobs.
- [x] Human, service/machine and delegated caller identities are distinguished; no Goal-chat delegation implementation was found within the inspected boundary.
- [x] Product Member/Owner responsibility records are distinguished from service authorization and Product profile access.
- [x] Goal-chat OwnerScope requirements are mapped to current authorization behavior.
- [x] Product and Project scopes have explicit access/denial conclusions; Project ExplicitGrant does not imply Product scope.
- [x] Product-scoped fail-closed conditions are defined.
- [x] Proposed delegation semantics are minimal; unsupported token claims, schema and APIs remain TBD.
- [x] No source/test/credential/runtime/PR/merge/release/deployment operation occurred.
- [x] Evidence and residual risks are archived and linked.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-094 completed; HCI-01 Alpha baseline; Candidate Intake Protocol Draft 0.1.0; current AI-PM and central identity/authorization baselines.
- Risks: Product Member may represent responsibility or eligibility rather than the required Goal-chat delegated authorization; service credential channels may be limited to Harness execution; Product and Project access paths may differ.
- Any missing authorization is a hard integration blocker, not a reason to trust request-supplied OwnerScope values.

## 9. Authorization boundary

- Authorized actions: read-only GitHub source/document inspection; analysis; design recommendations; documentation and evidence archive writes in `Idevance/dev-ai-om`.
- Prohibited actions: implementation repository writes; test execution; credential access or mutation; auth probes; database changes; API/schema/migration implementation; PR/merge; release/deployment.
- Authorization source: Owner's `go` continuing the HCI-01 work after DEV-TASK-094; interpreted narrowly as bounded discovery/analysis/design/documentation.
- Stop conditions: source baseline cannot be pinned; access requires credentials/secrets; runtime or mutable environment testing is required; any scope expansion beyond identity/authorization.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-20 | Team Lead | Registered and activated bounded read-only identity/authorization audit after DEV-TASK-094 identified OQ-01/OQ-02 as implementation blockers | DEV-TASK-094 closeout report; Owner `go` |
| 2026-12-20 | Team Lead | Pinned AI-PM identity/authorization source at `82529535`; mapped interactive JWT, service JWT, personal CPK, team CPK, Product and Project scopes; delivered evidence report | [Closeout report](../../../result/DEV-TASK-095/Goal-chat-OwnerScope-身份与授权能力审计-2026-12-20.md); source blob SHAs recorded therein |

## 11. Status log

Append-only.

- 2026-12-20: Created as **In Progress / Authorized (bounded read-only discovery, analysis and documentation only)**. No implementation or credential/runtime operations are authorized.
- 2026-12-20: Transitioned **In Progress → Completed** under delegated AI design-review authority after all nine acceptance criteria were evidenced. Conclusion is conditional: no reusable Goal-chat service identity + user delegation + OwnerScope authorization path was found. This is coordinating-session review, not independent reviewer provenance.

## 12. Completion / closure

**Closure: Completed · AI-approved with conditions.** All nine acceptance criteria are satisfied by the closeout report and evidence archive. Existing human authentication and Product/Project identity models remain intact; no existing CPK or service-token path is repurposed for Goal-chat.

Conditions retained: (1) service identity issuer/rotation/revocation authority; (2) delegation issuer and user-authorized operation; (3) exact Product-scope eligibility; (4) exact Project-scope eligibility; (5) delegation expiry/revocation/audit policy; and (6) whether delegation is bound in Candidate Intake or a separate credential exchange. These block protocol approval and implementation. Any implementation or credential/runtime validation requires a separate Task and explicit authorization.
