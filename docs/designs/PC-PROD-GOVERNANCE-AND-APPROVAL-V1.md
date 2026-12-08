# Product-scoped PC Governance and Approval V1

- Status: **Historical Product-member approval rule superseded by Team-wide collaboration baseline; implementation remains pending**
- Version: V1.0-draft
- Prepared: 2026-12-08
- Parent: [Idevance Product Cognition Architecture V1](IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md)
- Related: [Product-scoped PC Data Model V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
- Migration impact: [PC-PROD Legacy Migration Plan V1](PC-PROD-LEGACY-MIGRATION-PLAN-V1.md)
- Implementation authority: `Idevance/ai-pm`

 > **Decision boundary:** PC-PROD-01 approved Product-scoped PC ownership. Owner initially approved PC-PROD-14A–14C on 2026-12-08. The later Team-wide collaboration baseline supersedes the Product-Member qualification: any active human Team Member of the Product's owning Team may approve/reject and publish ordinary Product PC; one human confirmation is sufficient, and author self-confirmation is allowed. AI/service principals remain barred. Product lifecycle gates remain applicable. This records governance policy only; it does not change authorization code, schema, APIs, approval records or publication behavior.

## 1. Purpose

PC is moving from Project ownership to Product ownership. Its formal approval gate must therefore stop deriving authority from a Project Lead or Project-scoped `core.approver_grant`.

The target governance contract must answer:

- Who may approve or reject a Product Cognition proposal?
- Who may publish an approved Product Cognition version?
- Does Product Owner have exclusive authority, or do Product Members share ordinary business decision authority?
- What authority, if any, is retained by Project Leads, Team Owners and delegated reviewers?
- How do human-only confirmation and AI proposal-only rules survive the scope change?

## 2. Verified existing authority facts

### 2.1 Existing Product membership semantics

At the pinned AI-PM source baseline:

- `core.product_member` is the Product membership authority, with `role ∈ {owner, member}`.
- Product Owner and Product Member are two Product-local roles; Team membership does not automatically grant Product membership.
- Product Owner controls Product lifecycle decisions and protected Owner succession/recovery rules.
- Product Member has ordinary Product management and business-decision authority; Owner and Member are peers for those ordinary decisions.
- Product Member cannot appoint or demote a Product Owner through the ordinary membership path.
- Team Owner has a narrowly defined recovery/initial-appointment role; Team Owner status does not automatically make the person a Product Member or Product Cognition approver.

These semantics are stated in `crates/pm-application/src/product.rs` and the PA Product access contract. They are the starting point for PC governance; PC must not invent a conflicting role hierarchy without an explicit Product-domain decision.

### 2.2 Existing PC approval semantics

At the same source baseline:

- `pc.proposal` / `pc.approval` form the PC-specific proposal and approval model.
- Draft/submit may be initiated by AI or other permitted proposal producers; formal approval/rejection and publication require a human principal.
- The current authorization helper requires a human principal plus either Project Lead (`core.project_member.role='owner'`) or an active row in `core.approver_grant`.
- Project Lead and explicitly granted Project Approver have equal confirmation authority.
- The same formal authorization gate is used for approval/rejection and publication.
- The current code does not make governance level L2 an Owner-only approval role; the same formal authorization gate applies.
- The current approval fact is hash/version anchored and immutable after decision. Proposal/approval state transitions and publication use row locks/CAS and database guards.

Relevant source evidence at `1e85c77d75cf145838f1068f3c1850fe07261f3d`:
- `migrations/0040_product_membership.sql`
- `crates/pm-application/src/product.rs`
- `crates/pm-application/src/pc/mod.rs`
- `crates/pm-application/src/pc/proposal.rs`
- `crates/pm-application/src/pc/publish.rs`
- `crates/pm-application/src/approver.rs`
- `docs/architecture/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md` (Q-PC-08)

### 2.3 Scope incompatibility

Q-PC-08 states: Project Lead and explicitly authorized Project Approver have equal PC approval rights. That is valid only while PC is Project-scoped.

It cannot be carried forward literally because:

1. A Product can have several linked Projects, each with a different Project Lead.
2. A Project can contribute to more than one Product.
3. Project Lead authority governs Project execution and Project-owned facts; it does not establish Product decision authority.
4. `core.approver_grant` is keyed by `project_id`, and its grantee qualification is Project membership.
5. Product membership is a separate aggregate and is not implied by a Product–Project link.

Therefore, Q-PC-08 must be superseded for Product-scoped PC. Project Lead and Project Approver do not receive Product PC approval authority by virtue of their Project role.

## 3. Governance principles

1. **Authority follows the owning aggregate.** Product Cognition approval is authorized by Product membership, not Project membership.
2. **Membership is explicit.** Only a current Product Member (including Product Owner) can act as a Product PC approver under the recommended V1 model.
3. **Owner and Member role semantics remain consistent.** Product Owner's special authority remains lifecycle and Owner-succession authority; ordinary Product business decisions remain available to Product Members.
4. **Human-only formalization.** Agent and service principals may draft/submit within their capabilities but may not approve, reject or publish.
5. **No implicit cross-domain authority.** Project Lead, Project Approver, Team Owner and repository maintainer roles do not confer Product PC authority.
6. **Approval is not publication.** Product approval is a human decision fact; publication remains a separate guarded transaction that creates a Product cognition version.
7. **Fail closed.** Missing Product, inactive membership, non-human principal, invalid Product lifecycle state or unresolved authorization must reject formal actions.
8. **Historical decisions remain immutable.** The actor, Product, proposal hash, expected Product version, decision, reason and timestamp must remain auditable.

## 4. Authority options

| Option | Rule | Advantages | Costs / risks | Assessment |
|---|---|---|---|---|
| A. Product Member authority | Any active Product Member (Owner or Member) may approve/reject and publish; human-only | Matches existing Product role semantics; simple; no new grant model; avoids Project authority leakage | A Member can approve high-impact Product cognition changes; relies on explicit membership governance | **Recommended V1** |
| B. Product Owner only | Only Product Owner may approve/reject and publish | Strong central control | Conflicts with current rule that Members hold ordinary business-decision authority; may bottleneck Product work; requires Owner availability | Not recommended as default |
| C. Product Member + explicit PC Approver grant | Members may propose; Product Owner and explicit Product-scoped PC Approvers may approve | Fine-grained delegation, including non-members if explicitly allowed | Adds a new grant aggregate, grant/revoke lifecycle, audit, membership qualification, expiry/revocation and race semantics | Possible later extension |
| D. Risk/governance-level quorum | L1 can be approved by one Member; selected L2/high-risk types require Owner or multiple approvers | Stronger governance for high-impact changes | More complex quorum, abstention, revocation, proposal freeze and partial-decision state machine; current schema assumes one approval row | Future option; not V1 |

## 5. Recommended V1 authority model

### 5.1 Eligible approver

A principal is eligible to approve or reject a Product PC proposal only when all conditions hold:

- `core.principal.kind = 'human'` and the principal is active.
- The principal is an active human member of the Team that owns the Product (`core.team_member` + active principal/Team). A `core.product_member` row is not required for ordinary Product PC governance.
- The Product belongs to the same tenant as the authenticated principal/context.
- The Product lifecycle state permits formal Product changes.
- The action is performed through a trusted human interaction context; API key / agent / service contexts remain denied.

Both Team Owner and Team Member qualify equally for ordinary PC decisions. Product Owner/Member rows remain responsibility and lifecycle metadata, not an additional PC permission gate.

### 5.2 Approval and publication

- Approve/reject: any eligible Product Member may decide a submitted proposal.
- Publish: any eligible Product Member may execute the publication transaction after the proposal has an approved decision and all hash/version/closure checks pass.
- The approver and publisher may be the same or different eligible Team Members.
- One approved decision is sufficient in V1; no multi-approver quorum is introduced.
- Owning-Team membership and active Team/principal state are rechecked at the time of each formal action. A person removed from the Team cannot perform a later action.
- A completed approval remains a historical fact if the approver is later removed or changes role.
- Existing proposal hash, expected-version CAS, approval immutability, pending uniqueness, conflict freeze and publication transaction safeguards remain mandatory.

### 5.3 Product lifecycle gate

The Product aggregate's lifecycle/state gate must be evaluated independently from membership:

- A principal may be a valid Product Member and still be blocked if the Product is not in a state that accepts new formal cognition decisions.
- The Product PC service must not infer Product state from the state of any linked Project.
- Historical PC reads remain available subject to normal visibility rules.
- Exact allowed Product states for draft, submit, approve, reject and publish must match the canonical Product lifecycle contract; do not invent a second PC-specific lifecycle.

### 5.4 AI and service principals

- AI may create draft cognition objects/revisions and submit proposals only through explicitly authorized capabilities.
- AI cannot approve, reject, publish, resolve a formal Product cognition conflict or impersonate a Product Member.
- Service principals cannot substitute for human approval.
- An AI-generated proposal must retain its agent/source provenance even after a human approves it.

### 5.5 Delegation and non-member reviewers

V1 does not add a Product PC Approver grant table or require Product Member membership. Any active human Team Member in the owning Team is eligible; no external delegated-reviewer grant is needed.

If a future Product needs an external domain expert who is not a Product Member, the Owner must explicitly decide whether to:
- add that person as a Product Member; or
- introduce a Product-scoped, narrowly scoped PC approval grant.

Do not reuse `core.approver_grant`: it is Project-scoped and its current membership qualification is tied to `core.project_member`.

## 6. What happens to Q-PC-08

Recommended disposition:

- Retire the literal rule “Project Lead OR Project Approver may approve PC” for Product-scoped PC.
- Replace it with “active human Team Member of the Product's owning Team + trusted human interaction context”.
- Preserve the existing Q-PC-08 rule for any remaining Project-scoped domain that still explicitly uses `core.approver_grant`; do not globally rewrite Project governance.
- Project Lead continues to approve Project-owned ProjC assertions only if and when ProjC's own approved governance policy grants that authority.
- A Project Lead who is also a Product Member may approve Product PC in the capacity of Product Member, not because they are Project Lead.

## 7. Data and audit implications

The target approval record should be Product-anchored and retain at least:

- `tenant_id`, `product_id`, `proposal_id`;
- proposal content hash and expected Product version number;
- decision status, `decided_by`, `decided_at`, decision reason;
- an auditable authority basis (for V1: `product_member`) and role snapshot at decision time;
- trusted interaction/client/authentication context through the existing audit mechanism.

The role snapshot is historical audit metadata, not an authorization cache. Current membership must be rechecked for every new formal action.

The same Product authority rule applies to Product-level conflict resolution if conflict resolution changes formal Product cognition. A conflict record may be Project-originated, but its Product-level resolution is governed by Product membership. Project-origin-only conflicts remain within their owning Project domain.

## 8. Security and concurrency requirements

1. Check `principal.kind='human'` from the database, not a caller-supplied claim.
2. Resolve Product tenant and lock/validate Product lifecycle in the same transaction as the decision.
3. Check active `core.product_member` membership for the exact Product in the same transaction; do not authorize from a linked Project.
4. Lock the proposal and pending approval row; re-compute proposal hash and compare proposal/approval/member-set hashes.
5. Enforce expected Product version CAS and one pending approval per proposal.
6. Record decision and audit in one transaction.
7. Publication re-checks Product membership, Product lifecycle, approved decision, expected version, full version-member closure and snapshot hash.
8. Membership removal/revocation and approval must serialize so a removed Member cannot race through a stale pre-transaction authorization check.
9. Keep AI/service principals fail-closed at both application and API interaction layers.
10. Do not permit a caller to choose the authority basis or role snapshot; derive it from locked database state.

## 9. Open questions for Owner

| ID | Question | Recommendation | Status |
|---|---|---|---|
| PC-PROD-14A | Who may approve/reject Product PC? | Any active human Team Member in the Product's owning Team | **SUPERSEDED by Team-wide baseline 2026-12-08** |
| PC-PROD-14B | Who may publish an approved Product version? | Any active human Team Member in the Product's owning Team; Team membership rechecked at publication | **SUPERSEDED by Team-wide baseline 2026-12-08** |
| PC-PROD-14C | Is one human approval sufficient? | Yes for V1; no quorum | **RETAINED and broadened by Team-wide baseline 2026-12-08** |
| PC-PROD-14D | May a proposal author approve their own proposal? | Yes, if they are an active human Team Member in the owning Team; no second-person ceremony in V1 | **CLOSED by Team-wide baseline 2026-12-08** |
| PC-PROD-14E | May Product non-members approve? | Any active Team Member qualifies; people outside the owning Team do not. No delegated grant system | **CLOSED by Team-wide baseline 2026-12-08** |
| PC-PROD-14F | Which Product lifecycle states permit PC draft/submit/approve/publish? | Reuse canonical Product lifecycle; no PC-specific lifecycle | **Design cross-check remains** |

Implementation impact companion: [PC-PROD Consumer Impact Inventory V1](../audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md), including the ProductCognition/ProjectCognition target collision and Project-to-Product context selection requirement.

## 10. Owner decision log

### PC-PROD-14A–14C — Product Cognition V1 approval authority

- **Decision:** APPROVED by Owner on 2026-12-08.
- **Approvers:** Any active human Product Member of the exact Product, including both `owner` and `member` roles, may approve or reject a submitted Product PC proposal.
- **Publishers:** Any active human Product Member of the exact Product may publish an already-approved Product version, with membership and Product lifecycle rechecked at publication.
- **Quorum:** One human approval is sufficient for V1; no multi-member quorum is required.
- **Authority boundary:** Project Lead, Project Approver, Team Owner, repository maintainer, AI Agent and service principal do not gain Product PC approval/publication authority through those roles or identities. AI/service principals remain unable to approve, reject or publish.
- **Approval limit:** This does not decide proposal-author self-approval (14D), non-member delegated reviewers (14E), or exact Product lifecycle states (14F). It does not authorize implementation, schema/API changes, migration, publication of any live data or runtime permission changes.

## 11. Explicit non-authorization

This proposal does not authorize:

- Changing `ensure_formal_authorized` or any AI-PM source code.
- Adding Product PC approval-grant tables or changing Product membership.
- Changing PC proposal/approval schema, API, routes or UI.
- Migrating historical approvals or treating Project approvals as Product approvals.
- Publishing Product Cognition or creating live Product Cognition data.
- Running database inventory or executing migration.

PC-PROD-14A–14C are approved as recorded above. The remaining governance questions are PC-PROD-14D (self-approval), PC-PROD-14E (non-member delegated reviewers) and PC-PROD-14F (exact Product lifecycle states). Implementation remains separately unauthorized.


## 12. Owner direction update — Team-wide PC governance

**Target policy accepted 2026-12-08:** The Owner delegated detailed permission design to the recommended low-friction model. The later [Idevance AI Knowledge and Access Baseline V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md) supersedes the earlier Product-Member-only gate.

- Any active human member of the Product's owning Team may draft, submit, approve/reject and publish ordinary Product PC changes.
- Product membership is not required for these ordinary PC actions. Product Owner/Member remains useful for Product responsibility and lifecycle semantics, not routine knowledge access.
- One human confirmation is sufficient. The same human may author and confirm a proposal.
- No Product-scoped approver grants, delegated reviewer grants, approval quorum or second-person approval is introduced in V1.
- AI/service principals may create candidate drafts/proposals within their assigned execution scope but may not approve, reject or publish as a human.
- Current Product lifecycle constraints, immutable approval facts, version/hash/CAS controls, transaction locks and audit history remain mandatory.
- Current source still uses the old Project Lead / Project Approver gate. This document records target policy only; implementation requires a separate source-backed task and tests.

### Decision history and supersession

The original PC-PROD-14A–14C decision (active Product Member approval) remains part of the historical record. It is superseded as the target permission rule by Team-wide collaboration. PC-PROD-14D is resolved in favor of author self-confirmation. PC-PROD-14E is resolved by Team membership as the sole ordinary collaboration boundary. PC-PROD-14F remains a lifecycle compatibility check, not an Owner policy choice.
