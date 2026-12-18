# Idevance Team-wide Collaboration Implementation Plan V1

- Status: **已实施（Greenfield 直接实施，2026-12-09）；本节顶部状态段为实施事实，正文保留原设计**
- Prepared: 2026-12-08
- Implemented: 2026-12-09（`Idevance/ai-pm` 分支 `feat/team-wide-collaboration-greenfield`，基线 `master@1e85c77d`）
- 实施报告: [TEAM-COLLAB Greenfield Implementation Report 2026-12-09](../reviews/TEAM-COLLAB-GREENFIELD-IMPLEMENTATION-REPORT-2026-12-09.md)
- Policy baseline: [Idevance AI Knowledge and Access Baseline V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- Source audit: [Team-wide Access Gap Audit V1](../audit/IDEVANCE-TEAM-WIDE-ACCESS-GAP-AUDIT-V1.md)
- Implementation authority: Idevance/ai-pm

## 0. Implementation record（2026-12-09，Greenfield 直接实施）

> 2026-12-09 Owner 以 TEAM-COLLAB-GREENFIELD-001 任务书将本计划从 design-only 转为直接实施。
> Greenfield 规则：无历史生产数据——不做历史归属推断、不做数据回填、不做双写、
> 不保留旧权限兼容层/过渡开关；直接重构领域模型、数据库结构与 API 契约。

| Phase | 状态 | 实施事实 |
|---|---|---|
| Phase 0 源码与 schema 对账 | 已完成 | 阶段 A 源码审计以 `master@1e85c77d` 复核（DB/服务端授权矩阵/前端三路盘点）；`core.project` 确无 `team_id`，`core.team/product` 确无复合锚 |
| Phase 1 Project ownership model | 已实施 | 迁移 `0063_team_project_ownership.sql`：`team_id NOT NULL` + 同租户复合外键 + Team/Product 复合锚 + 索引；**无回填**（Greenfield 直接 NOT NULL，原 §3.2 存量对账流程废止） |
| Phase 2 共享 Team 授权原语 | 已实施 | `pm-application/src/authz.rs`：`CallerScope` + `project_visibility_predicate` + `ensure_active_human_team_member` / `is_project_team_owner`；约 40 处内联可见性 SQL 统一替换 |
| Phase 3 人类读可见性 | 已实施 | Project 列表/详情/任务/Run/验收/客户/知识/检索全链 Team 口径（交互人类=owning Team 有效成员；api_key/client_credential/service=显式 project_member 行，Agent/Service 不继承） |
| Phase 4 人类知识写/确认 | 已实施 | `approver.rs::ensure_governance_authorized` 统一改为 owning Team 有效人类成员（requirement/interaction/PC/ProjC 一处换闸全生效）；一名确认、作者自认允许；`core.approver_grant` 删表（迁移 0064）+ REST 面删除 |
| Phase 5 KB Team 化存储迁移 | **未实施** | KB document/memory 保持项目绑定存储；读/确认已随 Project owning Team 放开。Team-owned 存储迁移仍为独立任务（本批不静默重解释 project_id） |
| Phase 6 AI 上下文与检索 | 已实施（授权面） | `retrieval/validator.rs` 按调用通道分流：AI 检索使用当前人类身份的 Team/Tenant 范围；跨域遍历边界不变 |
| Phase 7 Agent 隔离与 UI 简化 | 已实施 | MCP `ensure_member/authorize` 按通道分流（cpk 设备凭据保持显式成员行）；前端 Project 创建必选 Team、Product 创建放开给全体成员（创建者即 Owner）、Approver/Member 读取门槛表述移除 |

验收矩阵（§5）逐项落点见实施报告 §3/§4/§7；测试证据以实施报告 §7 为准。
**合并状态：未合并**——分支与 PR 待 Owner 评审授权。

## 1. Objective

Implement the low-friction Team-wide human collaboration model without building a fine-grained ACL system.

A human who belongs to a Team can read and ordinarily collaborate across all Products and Projects owned by that Team. Product/Project membership remains responsibility and lifecycle metadata, not routine access control. AI/Agent/Service execution remains explicitly scoped and cannot inherit the human's broad visibility.

This plan is design-only. It does not authorize source changes, migrations, backfills, deployment or live permission changes.

## 2. Target ownership and access model

### 2.1 Canonical ownership

| Domain/object | Canonical owner | Human visibility |
|---|---|---|
| Product | One Team (core.product.team_id, already exists) | Active human members of that Team |
| Product Cognition | Product (product_id) | Inherits the owning Product's Team |
| Project | One Team (core.project.team_id, target field; absent in inspected source) | Active human members of that Team |
| Project Cognition | Project (project_id) | Inherits the owning Project's Team |
| KB Source / Document / Memory | Team (target owner scope) | Active human members of owning Team |
| Contract / Invoice / Payment | Owning business Team / business aggregate | Active human members of owning Team |
| ADR / Design / Requirement / Task | Owning Product or Project Team according to the parent aggregate | Active human members of owning Team |

Product–Project links remain many-to-many semantic/business associations. They do not assign Project ownership, transfer authority or grant access. Every Project has one owning Team in V1. Cross-Team sharing is not part of V1.

### 2.2 Human authorization rule

For ordinary read, discovery, collaboration and knowledge changes, the server checks:
1. authenticated principal belongs to the request Tenant;
2. principal is an active human;
3. a current Team Member row exists for the object's owning Team;
4. the object and owning Team satisfy lifecycle/tenant integrity constraints.

Team Owner and Team Member are equal for ordinary knowledge collaboration and confirmation. Team Owner retains Team membership administration and protected Team operations, including Project close/delete for Projects owned by that Team. Product Owner retains Product lifecycle responsibilities; Product Member remains responsibility metadata, not an access gate. A Product–Project link does not transfer Project lifecycle authority.

No Project Member or Product Member grant is required for ordinary human read or collaboration. No per-object ACL, per-document grant, per-edge permission, Product approver grant, Project approver grant or quorum is introduced for ordinary PC/KB confirmation.

### 2.3 Formal knowledge confirmation

- Any active human Team Member of the owning Team may approve/reject and publish ordinary PC changes.
- Any active human Team Member of the owning Team may confirm ProjC revisions/publications, KB Document Revisions and review KB Memories.
- One human confirmation is sufficient; author self-confirmation is allowed.
- A trusted interactive human context is required for formal confirmation. An API key, Agent, Runner or Service identity cannot impersonate a human.
- Preserve immutable decisions, actor/time/reason, proposal/content hashes, expected-version checks, CAS, locks, lifecycle gates and audit/outbox transactions.

### 2.4 Agent/Runner access

Human Team-wide access does not apply to Agents:
- Agent/Runner access remains bound to explicit Project assignment, device binding, tool capability and execution authorization.
- An Agent cannot enumerate sibling Projects merely because its human operator belongs to the Team.
- Agent-generated PC/KB content remains draft/proposal until a human Team Member confirms it.
- Service credentials cannot be used as a broader retrieval principal.

## 3. Project owning-Team foundation

### 3.1 Required target change

The inspected core.project schema has no team_id. It already has `UNIQUE(tenant_id,id)`. Add one canonical owning Team relation in the target model. Also add missing composite tenant-integrity anchors/FKs: `core.team` and `core.product` lack `UNIQUE(tenant_id,id)`; Product→Team, TeamMember→Team and ProductProjectLink→Product/Project currently use separate single-column FKs and do not enforce same-Tenant pairing.

- core.project.team_id is required for active Projects.
- Team and Project must share the same tenant.
- Ownership is assigned at Project creation and changed only through an explicit protected ownership-transfer operation.
- Any Team Member may edit ordinary Project name/description; only an owning-Team Owner may close/delete a Project.
- Project Member rows continue to identify responsibility/assignment; they do not determine read visibility.
- Project archive/deletion does not erase its owning-Team provenance.

A direct team_id field is preferred over a many-to-many team_project ACL table because V1 needs one owner, not configurable cross-Team sharing.

### 3.2 Existing Project reconciliation

Do not guess the owner Team from the first Product link.

Recommended deterministic mapping:
1. If every active Product linked to a Project belongs to the same Team, that Team is a candidate.
2. If the Project has no active Product link, or linked Products span multiple Teams, do not infer ownership.
3. If there is one unambiguous candidate, prepare a proposed backfill mapping with evidence.
4. Ambiguous/unlinked Projects require a one-time human Owner mapping.
5. Apply backfill only after the mapping report is reviewed and a separate migration authorization is granted.

A Project linked to Products in another Team remains an association only; it does not give that Team access to the Project. Cross-Team collaboration requires an explicit future sharing design and is out of V1.

## 4. Implementation phases

### Phase 0 — Fresh source and schema reconciliation

- Re-read the current ai-pm default branch and identify the actual HEAD SHA.
- Reconcile the static audit with current migrations, services, routes, UI and tests.
- Inventory every Project visibility check and every Product/Project membership authorization check.
- Inventory all Team-owned and Project-owned data domains, including Design/ADR, Requirements, Tasks, Analysis and delivery.
- Produce a complete consumer/test matrix before changing common authorization helpers.

Exit: source audit is current and all authorization consumers are classified.

### Phase 1 — Project ownership model

- Add Team/Product composite unique anchors and same-Tenant FKs for Product, TeamMember, ProductMember and Product–Project link; reuse Project's existing `UNIQUE(tenant_id,id)` and existing ProjectMember composite FK.
- Design the Project team_id column, composite tenant FK and indexes.
- Define create/transfer/archive semantics.
- Produce a dry-run ownership mapping for all existing Projects using [PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql](../audit/PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql); this report is prepared but has not been executed.
- Produce a separate same-Tenant integrity report for existing Team/Product/Link rows.
- Resolve ambiguous/unlinked Projects before migration.
- Add DB integrity tests and migration rollback strategy.

Exit: reviewed Project→Team mapping and approved physical schema/migration design.

### Phase 2 — Shared Team authorization primitive

- Add one server-side helper for active human Team membership.
- Resolve ownership from the authoritative aggregate, never from client-supplied team_id alone.
- Check principal kind/active state and membership from the database.
- Keep Team Owner-only protected operations separate.
- Avoid copying the same authorization SQL into each domain.

Exit: common authorization contract and tests, with no consumer migrated yet.

### Phase 3 — Human read visibility

- Project list/detail/visibility use owning-Team membership for human callers.
- Project ordinary metadata edits use owning-Team membership; close/delete use owning-Team Owner, not linked Product Owner.
- PC read uses Product owner Team.
- ProjC read uses Project owner Team.
- KB document/memory read uses KB owner Team.
- Retrieval, visualization, cross-domain reference resolution and search apply Team boundary at every hop.
- Preserve not-found semantics where existence leakage matters.

Exit: a human Team Member can read all Team-owned Products/Projects/knowledge, and another Team/Tenant cannot.

### Phase 4 — Human knowledge write/confirmation

- PC proposal approval/rejection/publication use owning-Team human membership.
- ProjC proposal approval/rejection/publication use Project owning-Team human membership.
- KB Document confirmation and Memory review use owning-Team human membership.
- Allow author self-confirmation; one human confirmation; no approval grant/quorum.
- Preserve formal human interaction context, lifecycle rules, proposal/version hashes, CAS, locking and audit.
- Keep Product lifecycle and Team protected operations under their existing owners.

Exit: one human Team Member can complete ordinary PC/ProjC/KB knowledge publication without Product/Project grants; Agent/Service cannot confirm.

### Phase 5 — KB Team ownership and Project associations

Current KB Document and Memory rows remain Project-bound in the inspected schema. The target design should:
- make Source, Document and Memory Team-owned;
- retain optional Project associations as usage/provenance/context;
- permit one knowledge asset to be reused by multiple Projects in the same Team;
- keep immutable revisions and published-only formal retrieval;
- preserve existing source references and revision history.

This phase needs a separate table-by-table migration and retrieval impact design. Do not silently reinterpret current project_id as team_id.

### Phase 6 — AI context and retrieval

- Assemble context using explicit tenant, owning Team, optional Product and bound Project dimensions.
- PC retrieval filters by tenant_id + product_id and validates Product owning Team.
- ProjC retrieval filters by tenant_id + project_id and validates Project owning Team.
- KB retrieval follows Team-owned KB policy and includes source/revision/authority evidence.
- Cross-domain traversal preserves typed owner, tenant, Team, revision and publication state at every hop.
- Contracts/invoices/payments remain structured business records; KB supplies source documents/evidence.
- ADR retrieval returns contemporaneous rationale and clearly labels missing historical context rather than inventing it.

Exit: acceptance scenarios in the AI Knowledge and Access Baseline pass end-to-end with evidence citations.

### Phase 7 — Agent isolation and UI simplification

- Prove Agent/Runner cannot inherit Team-wide human access.
- Keep device/project binding and task/run authorization explicit.
- Remove routine human Project/Product membership prompts from knowledge navigation.
- Allow any active human Team Member to create Projects and Products; creator becomes initial responsibility/lifecycle owner.
- Allow any active human Team Member to create/withdraw same-Team Product–Project links; preserve audit/history and prohibit cross-Team links in V1.
- Keep membership UI for ownership, responsibility and task assignment.
- Keep Team Owner controls for Team administration, Project close/delete and protected ownership transfer.
- Keep Product Owner controls for Product lifecycle transitions.

Exit: ordinary human collaboration is simple while Agent scope and protected actions remain enforced.

## 5. Minimum acceptance matrix

| Scenario | Expected result |
|---|---|
| Human Team Member reads another Project owned by same Team, without Project Member row | Allow |
| Human Team Member reads Product PC owned by same Team, without Product Member row | Allow |
| Human Team Member reads ProjC of a Project owned by same Team, without Project Member row | Allow |
| Human Team Member confirms own PC proposal | Allow; immutable human decision recorded |
| Human Team Member edits Project name/description | Allow |
| Human Team Member closes/deletes Project | Deny; owning-Team Owner required |
| Product Owner of linked Product closes Project in another owning Team | Deny; link is not authority |
| Human Team Member confirms KB Document Revision / reviews KB Memory | Allow; audit and CAS preserved |
| Active human from another Team in same Tenant reads private Team data | Deny |
| Principal from another Tenant reads data | Deny |
| Inactive human principal attempts read/write | Deny |
| Agent assigned to Project A tries to enumerate Project B in same Team | Deny |
| Agent attempts formal PC/ProjC/KB confirmation | Deny |
| Team Member is removed during a concurrent confirmation | Serialize; removed member cannot commit a later confirmation |
| Project has ambiguous Product-Team backfill candidates | No automatic mapping; require explicit reconciliation |

## 6. Risks and safeguards

- **Missing Project owner Team:** the largest prerequisite; do not enable broad Project reads before every active Project has a validated Team owner.
- **Cross-Team Product–Project links:** association must not become an implicit data-sharing grant.
- **Stale authorization snapshots:** recheck Team membership inside the transaction for formal confirmation and protected writes.
- **Agent privilege expansion:** separate human read policy from Agent execution policy in both application and API layers.
- **KB migration:** preserve immutable revisions, document identity, evidence and retrieval authority; avoid destructive in-place reinterpretation.
- **Historical approval semantics:** retain original approver identity and decision facts; do not rewrite historical Project approvals as Team approvals.
- **Product lifecycle:** broad knowledge collaboration must not bypass Product abandonment/suspension or Team ownership controls.

## 7. Explicit non-authorization

This plan does not authorize:
- DDL/DML, backfill or data migration;
- changing PC/ProjC/KB or Project authorization code;
- modifying Product/Project membership records;
- changing APIs, UI, retrieval or event contracts;
- deployment, publication or live permission changes.

Each implementation phase requires a separately scoped task, current source audit and explicit execution authorization. The plan's purpose is to make that work simple, ordered and auditable.
