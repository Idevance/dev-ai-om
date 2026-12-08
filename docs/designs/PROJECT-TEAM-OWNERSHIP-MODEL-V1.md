# Project Team Ownership Model V1

- Status: **Recommended target model; design only**
- Prepared: 2026-12-08
- Parent: [Idevance AI Knowledge and Access Baseline V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- Audit: [Team-wide Access Gap Audit V1](../audit/IDEVANCE-TEAM-WIDE-ACCESS-GAP-AUDIT-V1.md)
- Implementation plan: [Team-wide Collaboration Implementation Plan V1](IDEVANCE-TEAM-WIDE-COLLABORATION-IMPLEMENTATION-PLAN-V1.md)
- Implementation authority: Idevance/ai-pm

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

Illustrative target shape only; not executable migration SQL:

```sql
ALTER TABLE core.team
  ADD CONSTRAINT uq_team_tenant_id UNIQUE (tenant_id, id);

ALTER TABLE core.project
  ADD COLUMN team_id uuid;

ALTER TABLE core.project
  ADD CONSTRAINT fk_project_team_tenant
  FOREIGN KEY (tenant_id, team_id)
  REFERENCES core.team (tenant_id, id);

CREATE INDEX idx_project_team
  ON core.project (team_id, status);
```

After existing Project ownership is reconciled and backfilled, make team_id NOT NULL for all active Projects. The exact constraint/index design must be reconciled with existing unique constraints, migration ordering and current schema before implementation.

The composite Tenant/Team foreign key prevents a Project from pointing at a Team in another Tenant. Runtime authorization must still check the authenticated human's current Team membership and active principal state.

## 4. Project lifecycle and ownership

### 4.1 Creation

- Project creation must occur in an explicit Team context.
- The server derives Tenant from authentication and validates that the human creator is a current member of the selected Team.
- The server writes tenant_id and team_id together.
- The Project's team_id is the canonical ownership boundary; it must not be accepted as an unchecked client assertion.
- Project Member owner/member records may continue to record responsibility and assignment, but do not define ordinary human read visibility.

Whether Project creation remains Team Owner-only or is opened to all Team Members must be reconciled with the existing Project creation contract before implementation. Recommendation: allow any active human Team Member to create a Project; create a responsibility owner record for traceability, not as an ACL.

### 4.2 Ownership transfer

- Team ownership transfer is a protected administrative operation.
- It must validate both source and destination Team/Tenant membership and preserve audit history.
- Transfer does not rewrite Product–Project links, PC/ProjC ownership or historical evidence.
- A Project transfer can change which Team can read its current Project/ProjC data. The operation must be explicit, audited and transactionally consistent.
- V1 does not support multiple owning Teams or automatic cross-Team sharing.

### 4.3 Archive and deletion

- Archiving a Project does not remove team_id or historical ownership.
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
- No DDL/DML until every active Project has an approved owning-Team mapping.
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

## 7. Product–Project relationship rules

- A Product may link to multiple Projects.
- A Project may link to multiple Products.
- Product–Project link does not determine Project owning Team.
- A Project linked to a Product in another Team does not expose the Project or its ProjC to that Product's Team.
- A user belonging to both Teams may see both domains and their explicit relationship.
- A new Project-originated implementation/evidence assertion must be made by a human authorized in the Project's owning Team and must reference an active Product–Project link. The Product endpoint remains Product-owned.
- If cross-Team product implementation visibility becomes a real requirement, design a dedicated, explicit sharing contract later; do not silently turn the link into an ACL.

## 8. Required tests

1. Project creation requires an explicit Team context.
2. Team Member can create a Project if that creation policy is adopted.
3. Project.team_id must reference a Team in the same Tenant.
4. Human Team Member can read a Project without a Project Member row.
5. Same-Tenant human in another Team cannot read the Project.
6. Human belonging to both Teams can read both independently.
7. Project owner Team transfer is audited and changes visibility atomically.
8. Project archive preserves ownership; deleted Project remains hidden.
9. Product–Project link does not grant access to a different Team's Project.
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
