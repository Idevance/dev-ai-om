# DEV-TASK-095 — HCI-01 Goal-chat OwnerScope 身份与授权能力审计

- Task ID: `DEV-TASK-095`
- Goal: `DEV-GOAL-001`
- Type: `DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized — bounded read-only discovery, analysis and documentation only**; no source/test changes, schema/API implementation, PR/merge, release or deployment
- Last Updated: `2026-12-20`
- Owner: Idevance Owner; coordinating role: Team Lead
- Execution Links: Read-only inspection only; no implementation branch or PR
- Result Directory: `result/DEV-TASK-095/` — populate when durable evidence is produced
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

1. Exact-source capability inventory for Product/Project identities, membership, authentication, service credentials, delegation and authorization.
2. Authorization matrix for human user, Goal-chat service identity, Product Owner/Member, Project-scoped user and machine/Harness principal.
3. Evidence-backed mapping to Goal-chat OwnerScope and Candidate Intake OQ-01/OQ-02.
4. Reuse/gap recommendation: reuse existing mechanism, require a small scoped delegation extension, or block until a prerequisite is completed.
5. Minimal contract proposal only if a concrete gap is established; do not draft token claims or API schema without authoritative source evidence.
6. Closeout report with exact source SHAs, unresolved decisions and fail-closed conditions.

## 6. Verification baseline

- Pin AI-PM main HEAD and exact source blob SHAs before capability claims.
- Inspect both implementation and authoritative design/decision documents; distinguish current code from historical proposals.
- Map: authentication, principal kind, tenant scope, Team/Product/Project scope, membership eligibility, operation authorization, delegation, revocation, audit, cross-tenant denial, and private-content access.
- Existing test definitions/results may be inspected read-only; no test execution is authorized.
- Every matrix row must be classified as Implemented, Partial, Documented-only, Absent or Unknown, with exact evidence.
- Stop if proving a claim would require secrets, credentials or runtime mutation.

## 7. Acceptance criteria

- [ ] Current AI-PM identity and Product/Project authorization sources are pinned to exact commits and blobs.
- [ ] Human, service/machine and delegated caller identities are distinguished.
- [ ] Product Member/Owner responsibilities are not conflated with general authorization without evidence.
- [ ] Goal-chat OwnerScope requirements are mapped to current authorization behavior.
- [ ] Product and Project scopes have explicit access/denial conclusions.
- [ ] Product-scoped fail-closed conditions are defined.
- [ ] Any proposed delegation contract is minimal and all unsupported details remain TBD.
- [ ] No source/test/credential/runtime/PR/merge/release/deployment operation occurs.
- [ ] Evidence and residual risks are archived and linked.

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

## 11. Status log

Append-only.

- 2026-12-20: Created as **In Progress / Authorized (bounded read-only discovery, analysis and documentation only)**. No implementation or credential/runtime operations are authorized.

## 12. Completion / closure

Complete only after the identity/authorization matrix, exact-source evidence and reuse/gap recommendation are delivered. Any implementation or credential/runtime validation requires a separate Task and explicit authorization.
