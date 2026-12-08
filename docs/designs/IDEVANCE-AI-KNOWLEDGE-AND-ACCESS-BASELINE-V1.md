# Idevance AI Knowledge and Access Baseline V1

- Status: **Owner direction accepted; target architecture baseline**
- Version: V1.2
- Date: 2026-12-09（V1.1 → V1.2：Greenfield 实施记录并入 §10）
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
- Any active human Team Member may create a Project or Product in the selected Team. The creator becomes the initial responsibility/lifecycle owner; this is not an access grant.
- Product–Project associations may be created or withdrawn by any active human Team Member when both aggregates belong to the same Team and Tenant. Cross-Team links are not supported in V1; links do not grant access.
- Do not introduce per-document, per-cognition-object, per-relationship or per-repository grants in V1.
- Users should not need to understand PC, ProjC or KB boundaries to ask questions.

### 3.2 Small number of protected operations

Keep explicit authorization for meaningful boundaries, such as Team membership/administration, Team or Tenant ownership transfer, tenant deletion, credentials/integration/security configuration, destructive or irreversible operations, and external sharing. Team Owner handles Team administration and protected Team operations, including Project close/delete and Project ownership transfer; Product Owner handles Product lifecycle transitions. Any Team Member may perform ordinary Project metadata edits and ordinary same-Team Product–Project association changes.

For ordinary Product/Project knowledge changes, prefer simple human accountability and auditable history over elaborate role matrices. Formal AI-generated proposals must remain attributable; AI/service principals must not impersonate a human decision.

The target is any active human Team Member in the owning Team. One human confirmation is sufficient for ordinary PC/ProjC/KB formalization, including when the confirmer authored the proposal. No Product-member gate, Project Lead gate, per-Product approver grant, delegated reviewer grant or multi-person quorum is required. Product/Project-specific lifecycle transitions and destructive/security-sensitive actions retain their own aggregate rules. AI/service principals may prepare drafts and proposals but cannot perform the human confirmation.

### 3.3 Non-negotiable security boundary

Broad collaboration is not unrestricted global access:
- Tenant isolation is mandatory.
- A Team currently has no separate active/suspended lifecycle flag; membership is the current core.team_member row plus active human principal. Removing the membership row revokes ordinary Team access.
- Team isolation is the default collaboration boundary: Team Members see Team-owned Products and Projects, not other Teams' data merely because they share a Tenant.
- Composite database constraints must prevent Team, Product, Project and Product–Project link rows from mixing Tenant identities. The inspected source has some separate single-column FKs; these need integrity review and composite constraints.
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

This document establishes target product and architecture direction only. It does not claim that structured contract/invoice records, unified retrieval, Team-wide authorization or ADR rationale retrieval are already implemented. In particular, Project-to-Team ownership is not present in the inspected source baseline and must be designed before Team-wide Project visibility can be implemented. Product list/profile, Product creation, Project visibility, Project lifecycle and Product–Project link operations also require alignment with this target. It does not authorize database changes, migration, permission-code changes, publication or deployment. Those require implementation tasks based on a fresh source audit.


## 8. Owner direction update — Team-wide collaboration

On 2026-12-08, the Owner delegated detailed architecture and permission choices to the recommended design and reiterated that permissions must be as permissive and low-friction as practical for a small team. This section is the governing target policy for PC, ProjC, KB and ordinary Project collaboration, and supersedes narrower Product-member-only or Project-member-only access proposals.

- **Access boundary:** active human membership in the owning Team (a current core.team_member row plus an active human principal) is sufficient for ordinary access to Team-owned Products, Projects, PC, ProjC, KB and related collaboration records.
- **Project ownership prerequisite:** every Project has exactly one owning Team in V1. The current core.project table lacks team_id; the target model should add it with same-Tenant integrity. Product–Project links remain semantic associations and do not determine access.
- **Creation and ordinary collaboration:** any active human Team Member may create a Product or Project in an explicit Team context; the creator becomes initial Product/Project responsibility owner. Any Team Member may maintain same-Team Product–Project links. Product/Project Member rows are not required for routine reads or collaboration.
- **No per-Product/per-Project read grant:** Product Member and Project Member rows are not required for ordinary read or ordinary collaboration access. They remain available for responsibility, assignment and ownership semantics.
- **Equal ordinary collaboration:** Team Owner and Team Member have equal ordinary knowledge collaboration and confirmation rights. Team Owner retains Team administration, Project close/delete and protected ownership-transfer authority. Product Owner retains Product lifecycle authority. Ordinary Project metadata edits are available to all Team Members.
- **Human confirmation:** any active human Team Member may confirm/publish ordinary PC, ProjC and KB knowledge changes. One confirmation is enough. The same human may author and confirm a proposal; no second-person ceremony is required in V1.
- **AI boundary:** AI and service principals may prepare drafts/proposals within their execution scope, but cannot impersonate a human or perform formal human confirmation/publication.
- **Project context:** human Team Members can access Projects owned by their Team without Project Member grants. Agent/Runner execution remains scoped to explicit Project assignment/binding and cannot use Team-wide human visibility to expand its own access.
- **Security:** tenant isolation, Team isolation, same-Tenant composite FK integrity, authentication checks, credential protection, auditability and protected-operation controls remain mandatory.
- **Implementation truth:** this is a target policy, not current behavior. Current AI-PM handlers still contain Project Member and Product Member gates; those must be inventoried and changed through a separate implementation plan.

### Supersession

This policy supersedes the earlier PC-PROD-14A–14C Product-Member-only approval rule and PC-PROD-15B Product-Member-only read rule as target policy. Their historical approval records remain in the decision log for provenance; they must not be treated as the current target access model.


## 9. Source findings incorporated into the target

The source audit verified the following prerequisites and gaps:

- `core.project` already has `UNIQUE(tenant_id,id)`; `core.team` and `core.product` do not have the corresponding composite unique anchors.
- `core.product` and `core.team_member` currently use separate Team/Tenant foreign keys. `core.product_project_link` uses separate Product/Project/Tenant foreign keys. Composite same-Tenant constraints must be added after a read-only integrity report.
- Product list/profile currently require Product Member for ordinary Team Members; Product creation is Team Owner-only. Both conflict with the Team-wide target.
- Project creation currently has no Team context; Project visibility requires Project Member. Project close/delete and basic-info updates currently use linked Product Owner as lifecycle manager. Target Project close/delete authority moves to the owning Team Owner; Product–Project association is not an authority edge.
- Existing Product–Project links have `withdrawn_at` history. Only active links are evidence for proposed Project ownership; historical rows remain preserved and tenant-consistent.

The ownership and integrity SQL reports are prepared in `docs/audit/` but have not been executed. No live database inventory, migration or source implementation is authorized by this baseline.


## 10. Greenfield implementation record — Team-wide collaboration（2026-12-09）

Owner 任务书 TEAM-COLLAB-GREENFIELD-001 将 §8 目标策略按 Greenfield 原则直接实施
（`Idevance/ai-pm` 分支 `feat/team-wide-collaboration-greenfield`，基于
`master@1e85c77d`；**未合并**）。实施原则与结果：

- **直接重构，无兼容**：无历史生产数据——不做归属推断/回填/双写/旧权限兼容层/
  过渡开关。`core.project.team_id NOT NULL` 直接落地（迁移 0063），Team/Product
  复合锚与全链同租户复合外键同步建立；旧 `core.approver_grant` 授权面删表退役
  （迁移 0064）。
- **统一服务端执法点**：可见性 = `CallerScope`（`interactive`/`off` 交互人类 →
  owning Team 有效成员；`api_key`/`client_credential`/`service` → 显式
  `project_member` 行）。全站列表/详情/知识/检索/AI 调用面共用同一 SQL 谓词。
- **正式确认降门槛**：`ensure_governance_authorized` 统一为 owning Team 有效
  人类成员；一名确认、作者自认允许；AI/服务/设备凭据主体与 API Key 通道恒拒。
- **受保护面保持窄**：Team 行政、Project close/delete/reopen（owning Team
  Owner）、Product 生命周期（Product Owner）、凭据/集成配置、成员管理。
- **AI 边界不变**：Agent/Runner/Service 不继承 Team-wide 可见性；MCP 工具层与
  检索验证器按调用通道分流；设备绑定/显式 Project 指派原样保留。
- **遗留**（详见实施报告 §9）：Project Team 转移 API 未实现（预留）；KB
  Team 化存储迁移与 PC Product-scoped 落库为独立后续迁移（可见性/确认已先按
  owning Team 放开）；三个既有租户级守卫缺口（update_task / audit SSE /
  docproc 读取）登记待独立安全收口。

状态词汇：本节所列为 **IMPLEMENTED（分支级，未合并）**；测试证据见
[TEAM-COLLAB Greenfield Implementation Report 2026-12-09](../reviews/TEAM-COLLAB-GREENFIELD-IMPLEMENTATION-REPORT-2026-12-09.md) §7。
