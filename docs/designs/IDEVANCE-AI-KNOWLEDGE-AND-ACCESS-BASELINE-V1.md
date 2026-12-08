# Idevance AI Knowledge and Access Baseline V1

- Status: **Owner direction accepted; target architecture baseline**
- Version: V1.1
- Date: 2026-12-08
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: `Idevance/ai-pm`

## 1. Owner product requirements

Idevance must let users ask an LLM natural-language questions and receive grounded answers to three needs:

1. **Current product, project and business state.** Understand Products and Projects, their status, progress, risks and next actions; understand business records such as contracts and invoices and the relationships between them.
2. **Decision rationale.** Recover why an architecture or product decision was made at the time, including context, alternatives, constraints, rationale, consequences and later superseding decisions.
3. **Low-friction collaboration.** Permissions should be as broad and simple as practical for a small team. Avoid complex object-level authorization and constant manual grants.

These are target product outcomes, not claims about current implementation.

## 2. Unified AI understanding

The LLM must assemble answers across authoritative domains rather than treating each domain as an isolated search silo.

| Information | Canonical authority | AI answer responsibility |
|---|---|---|
| Product identity and lifecycle | Core Product | Product identity, lifecycle and linked Projects |
| Product meaning and capabilities | Product Cognition (PC) | Vision, domains, capabilities, features, rules and product decisions |
| Project execution state | AI-PM Project / Goal / Requirement / Task / Run / Delivery | Progress, outstanding work, risks, blockers and delivery state |
| Project/repository technical facts | Project Cognition (ProjC) and source repositories | Repositories, architecture, modules, technology and implementation evidence |
| Documents and evidence | KB and source document repositories | Contract text, invoice files, specifications, reports and supporting evidence |
| Business relationships | Owning business-record domain | Contract ↔ invoice, invoice ↔ payment, and typed business relationships |
| Decision rationale | ADR / decision records and linked evidence | Why a decision was made, alternatives rejected, constraints and consequences |

### 2.1 Contracts and invoices

Contracts and invoices must not exist only as unrelated files. The target system must support typed business records and explicit relationships, for example:

- A contract has invoices; an invoice is issued under a contract.
- An invoice covers one or more contract milestones or deliverables.
- An invoice is paid by one or more payments.
- A contract or invoice may relate to a Product, Project, customer or supplier.

Each relationship preserves its source/evidence and relevant time/status. Where structured records do not yet exist, AI may extract candidate facts from KB documents, but must label them as extracted/unconfirmed until confirmed through the owning business workflow. AI must not infer a definitive relationship from similar wording alone.

### 2.2 ADR and decision history

An ADR is not merely a final answer. It should preserve enough contemporaneous context to answer:

- What problem triggered the decision?
- What constraints and assumptions existed at that time?
- Which alternatives were considered?
- Why was the selected option preferred, and why were alternatives rejected?
- What consequences, trade-offs and follow-up actions were accepted?
- Which later decision superseded or amended it?

AI must distinguish recorded rationale from later interpretation. If the original rationale is absent, it must say so rather than reverse-engineer a plausible explanation from today's architecture.

### 2.3 Answer quality

For material factual answers, AI should identify relevant records; cite source documents, records, revisions or events; distinguish current from historical state; distinguish confirmed facts from extracted candidates and inference; explain missing or conflicting evidence; and state the relevant "as of" time/version.

## 3. Collaboration and authorization: simple by default

### 3.1 Default access model

Recommended V1 direction: **Team-wide collaboration by default**. In this architecture, Team is the normal collaboration boundary; Tenant remains the hard security/isolation boundary.

- An active human member of a Team can discover and read all Products, Projects and ordinary collaboration knowledge owned by that Team.
- The same member can participate in ordinary collaborative work across those Products and Projects without separate Product membership, Project membership or document-level grants. Both Team Owner and Team Member have equal ordinary collaboration rights.
- Product/Project membership records remain useful for responsibility, assignment, reporting and aggregate lifecycle semantics, but do not grant or restrict ordinary Team-member access. Product Owner may retain Product lifecycle responsibilities; this is not a general knowledge-access role.
- Product–Project links express business association and implementation contribution; they are not read permissions.
- Each Project must have one explicit owning Team in the target model. The inspected source does not currently store Project.team_id, so the Team-wide Project access policy requires an ownership-model change before implementation. Do not infer Project ownership from Product–Project links.
- Do not introduce per-document, per-cognition-object, per-relationship or per-repository grants in V1.
- Users should not need to understand PC, ProjC or KB boundaries to ask questions.

### 3.2 Small number of protected operations

Keep explicit authorization for meaningful boundaries, such as Team membership/administration, Team or Tenant ownership transfer, tenant deletion, credentials/integration/security configuration, destructive or irreversible operations, and external sharing. Team Owner handles Team administration and protected Team operations; ordinary Team Members collaborate equally.

For ordinary Product/Project knowledge changes, prefer simple human accountability and auditable history over elaborate role matrices. Formal AI-generated proposals must remain attributable; AI/service principals must not impersonate a human decision.

The target is any active human Team Member in the owning Team. One human confirmation is sufficient for ordinary PC/KB formalization, including when the confirmer authored the proposal. No Product-member gate, Project Lead gate, per-Product approver grant, delegated reviewer grant or multi-person quorum is required. Product/Project-specific lifecycle transitions and destructive/security-sensitive actions retain their own aggregate rules. AI/service principals may prepare drafts and proposals but cannot perform the human confirmation.

### 3.3 Non-negotiable security boundary

Broad collaboration is not unrestricted global access:
- Tenant isolation is mandatory.
- Team isolation is the default collaboration boundary: Team Members see Team-owned Products and Projects, not other Teams' data merely because they share a Tenant.
- Authentication identity is trusted and checked server-side.
- AI retrieval and tools must not use a service identity to widen the human's Team or Tenant visibility.
- External sharing, secrets, credentials and protected integration settings remain separately controlled.
- Destructive and formal actions are auditable.

### 3.4 Avoid permission complexity

V1 should not add object-level ACLs, per-document sharing grants, per-edge/reference permissions, Product-to-Project inherited role matrices, delegated reviewer grants for routine cognition work, or approval quorums/multi-stage approvals unless a concrete risk requires them.

## 4. Context and reference behavior

- A Project-bound AI session retains its Project context.
- Product context is a separate optional dimension. Product PC operations carry an explicit Product identity, and the server validates that the caller is an active human member of the Product's owning Team; Product membership is not required.
- If one Product is clearly in context, the UI may preselect it. If multiple Products are relevant, ask the user or clearly explain the selected scope; never silently merge unrelated Product facts.
- Cross-domain references resolve to their true owning domain: Product Cognition to PC, Project Cognition to ProjC, and documents/evidence to KB or their source domain.
- A Product–Project association helps discover relevant context, but is not ownership, proof of implementation or a Team/Tenant access grant.
- Wrong-Team or wrong-Tenant references and unknown domain/type combinations fail closed.

## 5. Implementation principles

1. Reuse existing domain authorities; do not create duplicate Product or Project identity stores.
2. Keep PC Product-scoped, ProjC Project-scoped and KB independent.
3. Keep business records (contract, invoice, payment, customer/supplier) in their owning domain; KB stores documents/evidence and is not a substitute for structured business relationships.
4. Build unified retrieval/context that traverses typed references while preserving provenance and temporal state.
5. Make answers explainable: sources, revisions, relationships and decision history must be inspectable.
6. Prefer Team-wide collaboration and a small set of protected actions over fine-grained RBAC.
7. Before implementation, inspect the current Team membership model, Project ownership relation and authorization checks; do not assume this target policy is already implemented.

## 6. Acceptance scenarios

The architecture should ultimately support questions such as:

- "What is the current state of this Product, and which Projects implement it?"
- "What has this Project completed? What is blocked or at risk?"
- "What does this contract require? Which invoices are related, and which have been paid?"
- "Which contract and milestone does this invoice correspond to, and what is the evidence?"
- "Why was this architecture option chosen? Which alternatives were considered?"
- "Was that decision later changed? Who changed it, when and why?"

Answers must be grounded in source records and show uncertainty when evidence is incomplete.

## 7. Scope and limits

This document establishes target product and architecture direction only. It does not claim that structured contract/invoice records, unified retrieval, Team-wide authorization or ADR rationale retrieval are already implemented. In particular, Project-to-Team ownership is not present in the inspected source baseline and must be designed before Team-wide Project visibility can be implemented. It does not authorize database changes, migration, permission-code changes, publication or deployment. Those require implementation tasks based on a fresh source audit.


## 8. Owner direction update — Team-wide collaboration

On 2026-12-08, the Owner delegated detailed architecture and permission choices to the recommended design and reiterated that permissions must be as permissive and low-friction as practical for a small team. This section is the governing target policy for PC, ProjC, KB and ordinary Project collaboration, and supersedes narrower Product-member-only or Project-member-only access proposals.

- **Access boundary:** active human membership in the owning Team (a current core.team_member row plus an active human principal) is sufficient for ordinary access to Team-owned Products, Projects, PC, ProjC, KB and related collaboration records.
- **Project ownership prerequisite:** every Project has exactly one owning Team in V1. The current core.project table lacks team_id; the target model should add it with same-Tenant integrity. Product–Project links remain semantic associations and do not determine access.
- **No per-Product/per-Project read grant:** Product Member and Project Member rows are not required for ordinary read or ordinary collaboration access. They remain available for responsibility, assignment and ownership semantics.
- **Equal ordinary collaboration:** Team Owner and Team Member have equal ordinary knowledge collaboration and confirmation rights. Team Owner retains Team administration and protected-operation authority.
- **Human confirmation:** any active human Team Member may confirm/publish ordinary PC and KB knowledge changes. One confirmation is enough. The same human may author and confirm a proposal; no second-person ceremony is required in V1.
- **AI boundary:** AI and service principals may prepare drafts/proposals within their execution scope, but cannot impersonate a human or perform formal human confirmation/publication.
- **Project context:** human Team Members can access Projects owned by their Team without Project Member grants. Agent/Runner execution remains scoped to explicit Project assignment/binding and cannot use Team-wide human visibility to expand its own access.
- **Security:** tenant isolation, Team isolation, authentication checks, credential protection, auditability and protected-operation controls remain mandatory.
- **Implementation truth:** this is a target policy, not current behavior. Current AI-PM handlers still contain Project Member and Product Member gates; those must be inventoried and changed through a separate implementation plan.

### Supersession

This policy supersedes the earlier PC-PROD-14A–14C Product-Member-only approval rule and PC-PROD-15B Product-Member-only read rule as target policy. Their historical approval records remain in the decision log for provenance; they must not be treated as the current target access model.
