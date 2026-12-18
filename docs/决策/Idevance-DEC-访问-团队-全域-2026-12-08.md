# IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08 — Team-wide collaboration and Project ownership

- Status: **Owner-directed target decision**
- Decision date: 2026-12-08
- Scope: human collaboration, Product/Project ownership, PC/ProjC/KB access and Product–Project association maintenance
- Supersedes: earlier P4-01 / P4-02 / PA membership-only access assumptions where explicitly listed below
- Implementation: not yet authorized

## 1. Context

The Owner's minimum product requirements are:

1. Ask an LLM about current Product/Project state and business records, including relationships such as contract ↔ invoice.
2. Ask why an architecture decision was made at the time its ADR was written.
3. Keep permissions as permissive and simple as practical for a small AI-development team. Avoid complex authorization and frequent manual grants.

The prior implementation direction had accumulated Product membership, Project membership, Product Owner, Project lifecycle manager, Product–Project dual-side authorization and Project approver gates. These gates were designed under earlier assumptions about product sensitivity and independent Product/Project boundaries. They create routine administrative work that conflicts with the Owner's current low-friction collaboration requirement.

This decision changes the target policy; it does not rewrite the historical record of why earlier decisions were made.

## 2. Decision

### 2.1 Team is the ordinary human collaboration boundary

- An active human principal with a current core.team_member row may read and ordinarily collaborate across every Product and Project owned by that Team.
- Team Owner and Team Member are peers for ordinary collaboration and knowledge confirmation.
- Product Member and Project Member rows remain responsibility, ownership, assignment and reporting metadata. They are not routine read ACLs or prerequisites for ordinary PC/ProjC/KB collaboration.
- No per-object ACL, per-document grant, per-edge grant, per-Product approver grant, per-Project approver grant or approval quorum is introduced for ordinary collaboration.

### 2.2 Product and Project creation

- Any active human Team Member may create a Product or Project in an explicit Team context.
- The creator becomes the initial Product Owner or Project responsibility owner respectively. This owner record is responsibility/lifecycle metadata, not an access grant.
- A human belonging to multiple Teams must explicitly select the Team when creating a Product or Project.
- Product Owner retains Product lifecycle responsibilities.
- Team Owner retains Team administration and protected Team operations, including Project close/delete and Project ownership transfer.

### 2.3 Project ownership

- Each Project has exactly one owning Team in V1.
- Add core.project.team_id as the canonical ownership relation.
- core.project already has UNIQUE(tenant_id,id); core.team and core.product need composite (tenant_id,id) anchors before adding same-Tenant FKs.
- Project ownership is not inferred from Product–Project links at runtime.
- Product–Project links are semantic/business associations, not ownership, read grants or authority delegation.
- Cross-Team sharing and cross-Team Product–Project links are out of V1.

### 2.4 Product–Project association maintenance

- Any active human Team Member of the shared owning Team may create or withdraw a same-Team, same-Tenant Product–Project link.
- The earlier dual authorization intersection (Product Owner ∪ tenant admin) ∧ (Project Owner ∪ tenant admin) is superseded for ordinary link maintenance.
- Preserve active/withdrawn history, immutable link identity, Product lifecycle checks, same-Team validation and audit.
- An active link is required for new Project-originated Product implementation/evidence assertions, but not for Team Members to read Product PC.

### 2.5 Project lifecycle and ordinary metadata

- Any active human Team Member may edit ordinary Project metadata such as name and description.
- Only a Team Owner of the Project's owning Team may close or delete the Project.
- A Product Owner of a linked Product does not gain Project close/delete authority through the association.
- Product lifecycle transitions remain Product Owner-protected.
- Team membership administration, Team ownership transfer, credentials/secrets, external sharing and destructive operations remain protected.

### 2.6 Formal knowledge confirmation

- Any active human Team Member of the owning Team may confirm/publish ordinary PC, ProjC and KB knowledge.
- One human confirmation is sufficient; author self-confirmation is allowed.
- AI/Agent/Service principals may prepare drafts and proposals in explicit execution scope but cannot perform human confirmation or impersonate a human.
- Preserve human identity, actor/time/reason, source and revision provenance, immutable decisions, CAS/expected-version checks, transaction locks and audit/outbox behavior.

### 2.7 Agent isolation

- Team-wide visibility is a human collaboration policy only.
- Agent/Runner access remains explicitly bound to Project assignment, device binding, tool capabilities and execution authorization.
- An Agent assigned to Project A cannot enumerate Project B merely because its human operator belongs to the same Team.
- Service credentials must not widen retrieval beyond the authenticated caller's Team/Tenant scope.

## 3. Explicit supersession of earlier decisions

| Earlier rule / design | New target rule |
|---|---|
| Product list/profile restricted by Product Member or Product Owner | All active human Team Members can read Team-owned Products |
| Product creation restricted to Team Owner | Any active human Team Member may create; creator becomes initial Product Owner |
| Project read requires Project Member | Any active human Team Member of owning Team can read |
| Project owner/member role used as ordinary access gate | Project membership is responsibility/assignment metadata only |
| Project creation has no Team context | Project creation requires explicit owning Team |
| Project close/delete and metadata edit use linked Product Owner | Team Owner protects close/delete; any Team Member edits ordinary metadata |
| Product–Project link changes require Product/Project dual-owner authorization intersection | Any Team Member of the shared owning Team can maintain same-Team links |
| Product Member / Project Lead / Project Approver gates for ordinary cognition | Owning-Team human membership is sufficient |
| Per-Product / per-Project read or approver grants | Not part of V1 ordinary collaboration |

The historical decision documents remain intact as evidence of the prior policy. This record is the current target authority for the superseded points.

## 4. Rationale

1. **Matches the Owner's actual usage.** The Owner wants to ask an LLM about the whole product and project environment, not repeatedly identify which Product or Project membership grants access.
2. **Removes duplicated authorization state.** Automatically adding every Team Member to every Product/Project would create many membership rows and synchronization problems. Team membership should be the single ordinary human collaboration source.
3. **Keeps ownership distinct from access.** Product Owner and Team Owner roles remain meaningful for lifecycle and protected operations without restricting ordinary knowledge.
4. **Preserves real security boundaries.** Tenant and Team isolation remain. Agent execution remains explicitly Project-bound. Credentials, external sharing, destructive operations and formal human decisions retain controls.
5. **Reduces policy and implementation complexity.** One Team membership check replaces several routine role/grant combinations.
6. **Makes cross-domain retrieval coherent.** A human Team Member can follow typed Product, Project, PC, ProjC and KB references without accidental permission holes, while every reference retains its owner and provenance.

## 5. Alternatives considered

### A. Keep Product/Project membership gates

Rejected for V1. It preserves the current administrative friction and prevents the desired LLM-wide understanding.

### B. Automatically materialize Team membership into Product/Project membership rows

Rejected. It duplicates the same authorization fact, creates churn when Team membership changes and risks stale access after removal.

### C. Add a Team-to-Project many-to-many ACL or per-object ACL system

Rejected for V1. The required model is one owning Team per Project, not configurable shared access. Cross-Team sharing can be designed later if a concrete use case appears.

### D. Allow Team-wide access to Agents as well as humans

Rejected. Human collaboration and machine execution are different trust domains. Agent/Runner permissions remain explicitly scoped.

## 6. Consequences and implementation prerequisites

- Add core.project.team_id, backfill every existing Project after explicit ownership reconciliation, then enforce NOT NULL.
- Add missing composite tenant-integrity anchors/FKs: core.team and core.product need (tenant_id,id) unique keys; TeamMember, Product, ProductMember and Product–Project link relationships need same-Tenant composite FK enforcement. core.project already has (tenant_id,id).
- Generate a read-only Project ownership candidate report and a separate same-Tenant integrity report before DDL.
- Update Product list/profile, Product creation, Project creation, Project visibility, Project lifecycle, Product–Project link handlers, PC/ProjC/KB authorization, retrieval and UI.
- Keep Project close/delete as Team Owner-only; Product lifecycle as Product Owner-only.
- Add tests for Team-wide human access, cross-Team denial, cross-Tenant denial, Agent isolation, self-confirmation and concurrent membership revocation.
- Preserve all historical owner/approval/link decisions and audit events; do not rewrite historical actors or decisions.

## 7. Known source gaps

The static source audit at 1e85c77d75cf145838f1068f3c1850fe07261f3d found:
- core.project has no team_id; it does already have UNIQUE(tenant_id,id).
- core.team and core.product lack composite (tenant_id,id) unique anchors.
- Product/Team/Link foreign keys are separate single-column relationships rather than same-Tenant composite relationships.
- Product list/profile currently gate ordinary Team Members by Product Member rows; Product creation is Team Owner-only.
- Project creation currently has no Team context; Project visibility requires Project Member.
- Project close/delete and basic-info updates currently use linked Product Owner as lifecycle manager.
- PC/ProjC/KB formal/read paths still have narrower Project/Product membership or approver checks.
- The source uses ai.project_agent_member for explicit Agent assignment; this boundary must be preserved.

## 8. Non-authorization

This is a target policy decision and design authority only. It does not authorize live database inventory, DDL/DML, backfill, source/API/UI changes, permission rollout, publication or deployment. Those require separately scoped implementation authorization and a fresh source/runtime review.
