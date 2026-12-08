# Idevance AI Knowledge and Access Baseline V1

- Status: **Owner direction accepted; target architecture baseline**
- Version: V1.0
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

Recommended V1 direction: **tenant-wide collaboration by default**.

- An active human member of a tenant can discover and read that tenant's Products, Projects and ordinary collaboration knowledge.
- The same member can participate in ordinary collaborative work across those Products and Projects without separate Product membership, Project membership or document-level grants.
- Product/Project membership records remain useful for responsibility, ownership, assignment, reporting and lifecycle semantics, but should not routinely block reading and collaboration.
- Product–Project links express business association and implementation contribution; they are not required as read permissions.
- Do not introduce per-document, per-cognition-object, per-relationship or per-repository grants in V1.
- Users should not need to understand PC, ProjC or KB boundaries to ask questions.

### 3.2 Small number of protected operations

Keep explicit authorization for meaningful boundaries, such as tenant membership/administration, tenant deletion or ownership transfer, credentials/integration/security configuration, destructive or irreversible operations, and external sharing.

For ordinary Product/Project knowledge changes, prefer simple human accountability and auditable history over elaborate role matrices. Formal AI-generated proposals must remain attributable; AI/service principals must not impersonate a human decision.

The target is the broadest practical human approval set consistent with the owning aggregate. Do not add a per-Product approver-grant subsystem in V1. If Product Member-only approval creates recurring administrative friction, prefer a tenant-member-based human approval rule over adding more roles, subject to source and lifecycle compatibility checks before implementation.

### 3.3 Non-negotiable security boundary

Broad collaboration is not cross-tenant access:
- Tenant isolation is mandatory.
- Authentication identity is trusted and checked server-side.
- AI retrieval and tools must not use a service identity to widen the human's tenant visibility.
- External sharing, secrets, credentials and protected integration settings remain separately controlled.
- Destructive and formal actions are auditable.

### 3.4 Avoid permission complexity

V1 should not add object-level ACLs, per-document sharing grants, per-edge/reference permissions, Product-to-Project inherited role matrices, delegated reviewer grants for routine cognition work, or approval quorums/multi-stage approvals unless a concrete risk requires them.

## 4. Context and reference behavior

- A Project-bound AI session retains its Project context.
- Product context is a separate optional dimension. Product PC operations carry an explicit Product identity, but selecting a Product must not require proving Product membership when the caller is already an active member of the same tenant.
- If one Product is clearly in context, the UI may preselect it. If multiple Products are relevant, ask the user or clearly explain the selected scope; never silently merge unrelated Product facts.
- Cross-domain references resolve to their true owning domain: Product Cognition to PC, Project Cognition to ProjC, and documents/evidence to KB or their source domain.
- A Product–Project association helps discover relevant context, but is not ownership, proof of implementation or a tenant access grant.
- Wrong-tenant references and unknown domain/type combinations fail closed.

## 5. Implementation principles

1. Reuse existing domain authorities; do not create duplicate Product or Project identity stores.
2. Keep PC Product-scoped, ProjC Project-scoped and KB independent.
3. Keep business records (contract, invoice, payment, customer/supplier) in their owning domain; KB stores documents/evidence and is not a substitute for structured business relationships.
4. Build unified retrieval/context that traverses typed references while preserving provenance and temporal state.
5. Make answers explainable: sources, revisions, relationships and decision history must be inspectable.
6. Prefer tenant-wide collaboration and a small set of protected actions over fine-grained RBAC.
7. Before implementation, inspect the current tenant membership model and authorization checks; do not assume this target policy is already implemented.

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

This document establishes target product and architecture direction only. It does not claim that structured contract/invoice records, unified retrieval, tenant-wide authorization or ADR rationale retrieval are already implemented. It does not authorize database changes, migration, permission-code changes, publication or deployment. Those require implementation tasks based on a fresh source audit.
