# Project Team Ownership Model V1

- Status: **已实施（Greenfield 路径，2026-12-09）；§5 存量对账/回填流程随 Greenfield 废止，正文保留为设计存档**
- Prepared: 2026-12-08
- Implemented: 2026-12-09（迁移 `0063_team_project_ownership.sql` + `pm-application/src/authz.rs` 统一授权原语；分支 `feat/team-wide-collaboration-greenfield`）
- Parent: [Idevance AI Knowledge and Access Baseline V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- Audit: [Team-wide Access Gap Audit V1](../audit/IDEVANCE-TEAM-WIDE-ACCESS-GAP-AUDIT-V1.md)
- Implementation plan: [Team-wide Collaboration Implementation Plan V1](IDEVANCE-TEAM-WIDE-COLLABORATION-IMPLEMENTATION-PLAN-V1.md)
- Implementation report: [TEAM-COLLAB Greenfield Implementation Report 2026-12-09](../reviews/TEAM-COLLAB-GREENFIELD-IMPLEMENTATION-REPORT-2026-12-09.md)
- Implementation authority: Idevance/ai-pm

## 0. Greenfield implementation record（2026-12-09）

**Owner 任务书 TEAM-COLLAB-GREENFIELD-001 裁决：项目无历史生产数据，§5「Existing
Project reconciliation and backfill」整体废止**——不做事前只读盘点/候选映射/回填
DDL，`core.project.team_id` 以 `NOT NULL` 直接落地（迁移 0063），空库可完整初始化
（sqlx::test 全量隐式验证）。其余模型要点与 §2/§3/§4/§6/§7 一致：

- `team_id NOT NULL` + `(tenant_id, team_id) → core.team(tenant_id, id)` 复合外键
  （比设计稿的「先可空回填再 NOT NULL」更直接；跨租户归属被 DB 拒绝）。
- Team/Product 补 `(tenant_id, id)` 复合锚；Product/TeamMember/ProductMember/
  ProductProjectLink 补同租户复合外键；既有单列 FK（CASCADE）保留。
- 创建（§4.1）：`bootstrap` 校验「调用者是 owning Team 有效人类成员」；创建者写
  `project_member(owner)` 责任记录；多 Team 用户须显式选 Team（REST `team_id`
  必填；前端创建页 Team 下拉）。
- close/delete/reopen（§4.3）：owning Team Owner（`is_project_team_owner`）；
  普通元数据编辑 = Team 任意成员；归档不改 `team_id`。
- Project Team 转移（§4.2）：**API 未实现**——字段与受保护语义已预留，独立任务
  落地两阶段确认协议。
- §8 验收测试 1~11 已落 `apps/pm-api/tests/team_project_ownership.rs`；
  测试 12（ambiguous backfill）随 §5 废止不再适用。

## 1. Problem

The current Product aggregate is Team-owned through core.product.team_id. The current Project aggregate is Tenant-owned and has Project Member visibility, but the inspected core.project table has no team_id.

This prevents the platform from implementing the Owner's requested simple rule: a human Team Member can read and collaborate across all Projects belonging to that Team without manually granting Project membership.

Do not solve this by automatically inserting one project_member row for every Team Member. That duplicates authorization state, creates churn when Team membership changes and preserves a per-Project grant model.

## 2. Recommended V1 ownership rule

**Each Project has exactly one owning Team.**

- Add required core.project.team_id.
- Project and Team must belong to the same Tenant.
- Project ownership is independent from Product–Project association.
- Product–Project links remain many-to-many semantic/business relationships.
- A link does not change the Project's owning Team and does not grant access to the linked Product's Team.
- Cross-Team sharing is out of V1. A person who belongs to both Teams can access each side through their independent Team memberships.

A single owning Team is preferred over a team_project membership table because V1 does not need configurable shared ownership or per-Team grants.

## 3. Target schema shape

The following is a target shape, not executable migration SQL. It reflects the actual baseline: `core.project` already has `UNIQUE(tenant_id,id)`, while `core.team` and `core.product` do not. Do not add a duplicate Project unique constraint.

```sql
-- Composite anchors (Team and Product currently lack these).
ALTER TABLE core.team
  ADD CONSTRAINT uq_team_tenant_id UNIQUE (tenant_id, id);

ALTER TABLE core.product
  ADD CONSTRAINT uq_product_tenant_id UNIQUE (tenant_id, id);

-- Enforce Product's Team and Tenant as one relationship.
ALTER TABLE core.product
  ADD CONSTRAINT fk_product_team_tenant
  FOREIGN KEY (tenant_id, team_id)
  REFERENCES core.team (tenant_id, id);

-- Project already has UNIQUE (tenant_id, id).
ALTER TABLE core.project
  ADD COLUMN team_id uuid;

ALTER TABLE core.project
  ADD CONSTRAINT fk_project_team_tenant
  FOREIGN KEY (tenant_id, team_id)
  REFERENCES core.team (tenant_id, id);

-- Team and Product membership rows must not mix tenants.
ALTER TABLE core.team_member
  ADD CONSTRAINT fk_team_member_team_tenant
  FOREIGN KEY (tenant_id, team_id)
  REFERENCES core.team (tenant_id, id);

ALTER TABLE core.product_member
  ADD CONSTRAINT fk_product_member_product_tenant
  FOREIGN KEY (tenant_id, product_id)
  REFERENCES core.product (tenant_id, id);

ALTER TABLE core.product_project_link
  ADD CONSTRAINT fk_product_project_link_product_tenant
  FOREIGN KEY (tenant_id, product_id)
  REFERENCES core.product (tenant_id, id),
  ADD CONSTRAINT fk_product_project_link_project_tenant
  FOREIGN KEY (tenant_id, project_id)
  REFERENCES core.project (tenant_id, id);

CREATE INDEX idx_project_team
  ON core.project (team_id, status);
```

The exact migration must first inspect existing constraints, remove/replace redundant single-column FKs where appropriate, validate current rows, and avoid duplicating equivalent constraints. `core.project_member` already has a composite `(tenant_id, project_id)` reference in the current baseline and should be verified/reused rather than duplicated. The dry-run ownership report is separate from a same-Tenant integrity report; both are required before DDL.

After ownership reconciliation and backfill, make `team_id` NOT NULL for every Project row, including closed/deleted historical Projects, so historical ownership remains unambiguous. The composite Tenant/Team FK prevents cross-Tenant ownership; runtime authorization must still check current human Team membership and active principal state.

## 4. Project lifecycle and ownership

### 4.1 Creation

- Project creation must occur in an explicit Team context; a user who belongs to multiple Teams must select one.
- The server derives Tenant from authentication and validates that the human creator is a current member of the selected Team.
- The server writes tenant_id and team_id together; the client cannot assert an unchecked Team/Tenant pair.
- Recommendation: any active human Team Member may create a Project. The creator is written as the initial Project `owner` for responsibility and lifecycle traceability, not as a read ACL.
- Project Member rows remain useful for responsibility, assignment and reporting, but do not define ordinary human read visibility.
- Agent assignments remain in `ai.project_agent_member`; do not recreate Agent membership as human Team ACL rows.

### 4.2 Ownership transfer

- Team ownership transfer is a protected administrative operation. It is not part of ordinary collaboration.
- It must validate source and destination Team/Tenant membership and preserve audit history. The source Team Owner initiates; the destination Team Owner must confirm before the transfer commits.
- Transfer does not rewrite Product–Project links, PC/ProjC ownership or historical evidence.
- A Project transfer can change which Team can read its current Project/ProjC data. The operation must be explicit, audited and transactionally consistent.
- V1 does not support multiple owning Teams or automatic cross-Team sharing.

### 4.3 Archive and deletion

- Archiving a Project does not remove team_id or historical ownership.
- Close/delete are Team Owner-protected operations on the owning Team. A Product Owner of a linked Product does not gain Project close/delete authority through the association.
- Ordinary name/description edits are available to any active human Team Member of the owning Team.
- A deleted Project is not visible through ordinary reads, regardless of Team membership.
- Team deletion/ownership lifecycle must not orphan Projects; Team deletion should be blocked while owned Projects or Products remain, or require an explicit transfer/archive workflow.

## 5. Existing Project reconciliation and backfill

No live database was queried. Do not perform a migration until a dry-run mapping report has been reviewed.

### 5.1 Candidate mapping

For each existing Project:

1. Collect active Product–Project links.
2. Resolve the owning Team for each linked Product.
3. If all linked Products point to the same Team, that Team is a candidate.
4. If linked Products point to different Teams, mark the Project ambiguous; do not select the first link.
5. If no active Product link exists, inspect the Project's human owner and their current Team memberships. A single candidate Team may be proposed, but must not be silently accepted.
6. If evidence is absent or multiple candidates remain, require explicit Owner mapping.

### 5.2 Backfill controls

- Produce a report with project_id, current Tenant, current Project Owner, active Product links, candidate Team(s), evidence and ambiguity reason.
- No DDL/DML until every Project row, including closed/deleted historical Projects, has an approved owning-Team mapping.
- Backfill must be idempotent, auditable and transactionally safe.
- Validate that each assigned Team belongs to the same Tenant.
- Preserve Project Member rows and historical Project ownership records; do not reinterpret them as Team membership.
- Add NOT NULL only after the backfill and integrity validation pass.

## 6. Authorization consequences

| Actor | Project read | PC read | ProjC read | Ordinary knowledge confirmation |
|---|---|---|---|---|
| Active human Team Owner | All Projects owned by Team | Products owned by Team | Projects owned by Team | Allowed |
| Active human Team Member | All Projects owned by Team | Products owned by Team | Projects owned by Team | Allowed |
| Human in same Tenant, different Team | Denied unless also a member of owning Team | Denied unless Product Team member | Denied unless Project Team member | Denied |
| Human in another Tenant | Denied | Denied | Denied | Denied |
| Agent/Runner | Only explicit Project binding/assignment | Only explicit tool/context access for its assigned work; no Team enumeration | Only explicit Project binding/assignment | Never allowed |
| Service principal | Only explicit service capability and tenant scope | No human-equivalent visibility | No human-equivalent visibility | Never allowed |

Membership and principal state are checked server-side on each request. Formal confirmation rechecks membership inside the transaction so removal cannot race through a stale authorization check.

## 7. Product, Product creation and Product–Project relationship rules

- A Product may link to multiple Projects within its owning Team.
- A Project may link to multiple Products within its owning Team.
- New links must be same-Tenant and same-Team; V1 does not create cross-Team associations.
- Recommendation: any active human Team Member may create or withdraw a same-Team Product–Project link. Remove the old Product Owner ∩ Project Owner dual-authorization ceremony; keep membership, tenant, lifecycle and audit checks.
- Product creation should likewise be available to any active human Team Member; the creator becomes initial Product Owner for lifecycle responsibility. Product Owner remains responsible for protected lifecycle actions.
- Product–Project link does not determine Project owning Team.
- Existing links whose Product Team differs from the Project's proposed owning Team are data conflicts to reconcile; they do not expose either side to the other Team.
- A user belonging to both Teams may see both domains and their explicit relationship.
- A new Project-originated implementation/evidence assertion must be made by a human authorized in the Project's owning Team and must reference an active Product–Project link. The Product endpoint remains Product-owned.
- If cross-Team product implementation visibility becomes a real requirement, design a dedicated, explicit sharing contract later; do not silently turn the link into an ACL.

## 8. Required tests

1. Project creation requires an explicit Team context, including when the caller belongs to multiple Teams.
2. Any active human Team Member can create a Project; creator becomes responsibility owner.
3. Project.team_id must reference a Team in the same Tenant.
4. Human Team Member can read a Project without a Project Member row.
5. Same-Tenant human in another Team cannot read the Project.
6. Human belonging to both Teams can read both independently.
7. Project owner Team transfer is audited and changes visibility atomically.
8. Project archive preserves ownership; deleted Project remains hidden.
9. Product–Project links require the same owning Team and do not act as ACLs; a cross-Team legacy link is flagged for reconciliation.
10. Agent assigned to Project A cannot read sibling Project B.
11. Team removal during a formal write serializes correctly; removed user cannot commit a later write.
12. Ambiguous backfill mappings fail closed and require explicit reconciliation.

## 9. Non-authorization

This design does not authorize:
- schema migration, DDL/DML or backfill;
- changing Project creation or ownership-transfer APIs;
- changing Project visibility or Team authorization code;
- automatic Product–Project link rewrites;
- deployment or runtime permission changes.

A later implementation task must include current source re-audit, dry-run mapping evidence, migration plan, rollback strategy and tests.


## 10. Owner direction update — Team-wide collaboration (2026-12-08)

The Team-wide baseline supersedes earlier Product/Project membership gates and the P4-02 dual-owner permission intersection for ordinary same-Team collaboration. The target rules are:

- Team Member is sufficient for ordinary read and collaboration across all Team-owned Products and Projects.
- Team Member may create Projects and Products. The creator becomes the initial responsibility/lifecycle owner; this does not create a separate read grant.
- Team Member may create/withdraw a Product–Project association when both aggregates belong to the same Team and Tenant. Keep the active/withdrawn history model and require an active link for new Project-originated implementation/evidence assertions.
- Cross-Team Product–Project links are not supported in V1. Existing cross-Team links must be reported and explicitly reconciled, not used to infer ownership.
- Product/Project lifecycle transitions, Team membership administration and Team ownership transfer remain protected operations.

This update is target policy only. It does not authorize migration, backfill, source changes or live permission changes.
