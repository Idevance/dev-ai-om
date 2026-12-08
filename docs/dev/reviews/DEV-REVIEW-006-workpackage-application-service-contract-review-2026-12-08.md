# DEV-REVIEW-006 — WorkPackage Application Service Contract Independent Review

- Review date: 2026-12-08
- Review type: independent application-service / authorization / transaction-contract review
- Reviewed specification: [DEV-PLAN-005 V0.4 — WorkPackage Application Service Contract](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.4.md)
- Domain authority: [DEV-DECISION-003](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md), §§17 and 23–27
- Persistence authority: [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Owner-approved design baseline
- Physical proposals: [DEV-PLAN-003 V0.2](../plans/DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md), [DEV-PLAN-004 V0.2](../plans/DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md)
- Source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d) (`master`)
- Documentation baseline before this review: `Idevance/dev-ai-om main @ 84d4dc6047e18f103f56a2e46cd0d5435892a82d`
- Scope: service boundaries, transaction and retry behavior, project-member authorization, Agent sponsor context, Milestone approval/acceptance/reopen, evidence/outcome handling, Task producer convergence, Git/DB coordination and authority consistency.
- Method: read the required repository/cognition governance context; inspected DEV-PLAN-002 through DEV-PLAN-005 and prior reviews; re-read exact-head Rust service/API/authz source. Read-only review. No source write, SQL execution, migration, test run or production access was performed.

## 1. Executive conclusion

**Disposition: NOT READY FOR APPLICATION SERVICE CONTRACT APPROVAL.**

V0.4 captures the Owner-confirmed small-team authorization model and Milestone approval cardinality, but it is not yet a fully coherent executable service contract. The review found three P1 issues and four P2 issues. The most important is that the proposed reuse of the existing generic approval route does not currently enforce project membership at the approval-decision endpoint, while the Owner's rule requires that any active human *Project Member*—and only such a member—may approve. The generic approval implementation also separates approval-state mutation from command execution, leaving retry/recovery behavior insufficiently specified for immutable Milestone acceptance.

No finding requires adding complex roles, dedicated grants, a second approver or a quorum. The corrections should implement the confirmed membership boundary with the simplest possible service-side check.

## 2. Owner-confirmed rules treated as fixed authority

This review treats the following as closed business decisions, not items to reopen:

- Requirement and WorkPackage have exactly one current active-human Accountable Owner from creation (§23).
- WorkPackage `outcome_achieved` is evidence/revision-pinned; reopening is explicit and history-preserving (§24).
- Any active human Project Member may create/replace responsibility assignments (§25).
- Ordinary project collaboration is broad read/write for active human Project Members; responsibility labels are not access-control tiers; Agent work uses the sponsoring member's project scope (§26).
- Any active human Project Member may approve a Milestone baseline, accept a Milestone, reopen it and reaccept it. One human confirmation is enough; reopening requires a reason; prior acceptance history is immutable (§27).

The review does not recommend adding per-object ACLs, approver grants, Owner-only write restrictions, role tiers, dual control or approval quorums.

## 3. Findings

### P1-01 — V0.4 authority and authorization text still contains stale contradictions

**Locations:** DEV-PLAN-005 V0.4 §§1, 10, 14 and the §11 gate table.

- §1's authority order lists DEV-DECISION-003 §§17, 23–26 but omits §27, even though §6.4 and the §11 gate table rely on §27.
- §10 still says the eligible human approver set “remains subject to the Owner decision in §6.4”; §6.4 is now already Owner-confirmed and defines the eligible set.
- §14 does mention §27, so the document contradicts itself.
- The §11 table's Milestone row is current, but the stale §10 sentence could lead an implementation team to add a narrower approval role or request another Owner decision.

**Required correction:** cite §§17 and 23–27 in the authority order; replace the stale §10 sentence with the exact confirmed rule: any active human Project Member, one human confirmation, mandatory reopen reason, immutable history. Mark the eligible-human-set business question closed everywhere.

### P1-02 — Reusing the existing generic approval endpoint unchanged would violate the membership boundary

**Source evidence at the exact source HEAD:**

- `apps/pm-api/src/pm_writes.rs::decide_handler` loads the approval through `approval_head(tenant_id, approval_id)`, checks pending state and validates the decision/reason, then invokes `decide_approval`. It does not call `require_project_visible` / `require_project_member` for the approval's project.
- `crates/pm-application/src/supervision/approval.rs::decide_approval` loads the proposal/project and performs the pending→decided update, but has no project-member check.
- The caller's authenticated actor is correctly injected by the REST handler, but authenticated tenant membership is not equivalent to membership in the specific Project.
- The existing `require_project_member` helper in `crates/pm-application/src/authz.rs` provides the appropriate simple membership check. The PM API's `require_project_visible` helper also expresses project membership at the adapter boundary.

**Impact:** V0.4 §6.2 proposes reusing `ai.change_proposal` + `governance.approval_request`. If this means routing through the existing decision endpoint unchanged, a same-tenant non-member may be able to decide a project approval, while the Owner's decision requires an active human Project Member. Conversely, implementing a special approver grant would be over-restrictive.

**Required correction:** the Milestone-specific approval/acceptance/reopen service must resolve the target project and require that the authenticated human principal is an active member of that exact project. Derive actor identity from authenticated context, never from a body-supplied principal ID. Reuse the trusted approval ID / audit transport, not the existing route's missing membership guard. Add tests: active member succeeds; same-tenant non-member is denied; cross-tenant caller receives non-disclosing not-found; AI/service principal cannot confirm; any active human member succeeds without an extra grant.

This is a targeted membership boundary, not a new role system.

### P1-03 — Approval decision and protected command execution are separate state changes; retry semantics are incomplete

**Source evidence:** `crates/pm-application/src/supervision/approval.rs::decide_approval` first updates `governance.approval_request` from pending to approved/rejected, then executes the stored command. On command failure it marks `ai.change_proposal` failed and returns an error; the approval request is already decided. These are not one transaction. The executor's domain command itself uses a transaction, but it does not make the prior approval-row update atomic with it.

**Impact:** a transient failure after approval but before Milestone acceptance/baseline/reopen mutation can leave a permanently decided approval with no corresponding domain result. A retry with the same approval ID is rejected as AlreadyDecided. This conflicts with V0.4's requirement for stable approval/operation identity, immutable acceptance records and safe redelivery; it also weakens the §4 requirement that approval replay be recognized before stale-revision checks.

**Required correction:** define a recoverable command lifecycle for protected Milestone operations. Preferred simple contract: persist the approval decision and a stable execution record, then execute idempotently by trusted approval ID; retries resume or return the already committed domain result. Do not mark the request irreversibly completed before the domain command outcome is durably known. Alternatively, if the schema supports it, make approval decision + Milestone state/acceptance write one transaction. Explicitly define failure/retry states and duplicate behavior for baseline approval, acceptance and reopen. No second approver is needed.

### P2-01 — Responsibility assignment row still implies role-specific authorization

**Location:** DEV-PLAN-005 §4 command table, “Add/close Contributor or Domain Reviewer” precondition: “Role-specific eligibility and permission pass”.

This phrase conflicts with §§7 and 10, which say all active human Project Members have broad ordinary write rights and responsibility labels are not permission tiers. It may be interpreted as a requirement for Contributor/Reviewer grants or a role-specific permission matrix.

**Required correction:** use a simple precondition: caller is an active human Project Member of the same Project; target assignee is an eligible active human principal; typed assignment and history constraints pass. Contributor/Reviewer status must not change the caller's ordinary access rights. If a domain-specific qualification is ever required, it must be an explicit business data rule, not a generic authorization grant.

### P2-02 — Agent sponsor authorization and audit attribution are not mapped to current identity structures

**Source evidence:**

- `crates/pm-application/src/caller.rs` defines `HumanActor` as the authenticated human principal and describes `require_project_member` as using that human principal for authorization.
- `resolve_project_executor` resolves the project's `dev_agent` / `ai_pm` execution principal.
- `crates/pm-application/src/actor.rs::AuditActor` stores the execution `principal_id`, `identity_id`, client/auth mode and claimed device, but has no explicit sponsoring human principal ID.
- The current model therefore has a usable human authorization context, but V0.4's promise to persist both Agent identity and sponsoring human identity is not fully mapped to an existing audit field. `identity_id` is the authentication identity row and must not silently be treated as the human principal ID.

**Required correction:** specify that authorization is checked using `HumanActor.principal_id` before resolving the project Agent executor. Define an explicit, queryable audit attribution for both `execution_principal_id` and `sponsoring_human_principal_id` (reuse an existing correctly typed field only if verified; otherwise add the smallest audit field in the later physical design). Do not add a separate Agent grant matrix. Include tests for a sponsor who is a member, a sponsor who is not a member, and an Agent attempting to cross the sponsor's project boundary.

### P2-03 — Baseline proposal transport is recommended but not fully contracted

**Location:** DEV-PLAN-005 §6.2.

The contract recommends `ai.change_proposal` + `governance.approval_request`, but does not define the exact proposal command payload, immutable baseline revision/hash reference, target project/tenant anchors, membership validation point, trusted approval replay lookup, or failure/retry behavior. The source review confirms that the generic approval service executes a deserialized stored `ProjectCommand`; it is not a Milestone baseline domain service by itself.

**Required correction:** specify one typed Milestone baseline approval command and its immutable target reference, validate tenant/project and baseline hash in the execution transaction, and reuse the generic proposal/approval records only as transport. Do not reuse `design.design_approval`, which has a different authority domain.

### P2-04 — Evidence invalidation, outcome snapshots and adapter authority remain unresolved physical/service contracts

**Locations:** DEV-PLAN-005 §§5.2–5.4 and §11.

The business rule that evidence is append-only and invalidation does not rewrite historical outcome is clear. However, the service contract still leaves open: the exact invalidation source/event identity; whether access revocation affects future eligibility only or also current read visibility; deterministic evidence-set canonicalization/hash; evaluator version compatibility; criterion operator schema; and how a source adapter distinguishes inaccessible, revoked, superseded and temporarily unavailable sources.

**Required correction:** define a typed adapter result (eligible / ineligible with stable reason / temporarily unavailable) and deterministic evaluation snapshot serialization. Preserve the existing 14-table approved logical model unless a new physical object is explicitly justified and reconciled with DEV-PLAN-002; do not silently add a second evidence authority. Source-domain visibility remains enforced independently of broad Project membership.

## 4. Additional compatibility observations

1. **Task classification:** keeping delivery/administrative classification separate from `task_type` is correct. Current `task_type` participates in AI team policy composition and dispatch/review, so reusing it would change execution behavior.
2. **Task producer coverage:** the design correctly recognizes multiple writers: REST/Discovery `pm_write::create_task`, single/batch `PgCommandExecutor` paths and direct-SQL TaskPlan materialization. A shared validator/service must be wired into every producer before enforcement.
3. **Git/DB saga:** reusing the Knowledge write coordinator is reasonable, but its session advisory lock and operation ledger do not make Git and PostgreSQL atomic. Draft status must be an explicit adapter parameter; retries, base-revision conflict and reconciliation must be defined and tested.
4. **Milestone acceptance:** keep `ProjectCommand::SignAcceptance` as the only formal acceptance write path, extended in place. Do not reuse Task acceptance tables or Design Approval. The acceptance record/evidence snapshot and Milestone status/audit must commit together.
5. **No extra permission framework:** the only routine authorization predicate should be active human membership in the target Project. Protected Milestone operations add a human-confirmation requirement, not a narrower role. Cross-domain evidence reads continue to honor the source domain's own visibility rules.

## 5. Required revision before approval

Produce DEV-PLAN-005 V0.5 with:
1. P1-01 authority/stale-text corrections.
2. P1-02 explicit member-only approval/acceptance/reopen authorization and no reuse of the existing generic route without a membership guard.
3. P1-03 approval execution recovery/idempotency contract.
4. P2-01 simple member-based responsibility assignment preconditions.
5. P2-02 sponsor identity/audit mapping.
6. P2-03 typed Milestone baseline command/transport contract.
7. P2-04 deterministic evidence adapter/evaluation contract or an explicit bounded open gate with a concrete decision owner and required evidence.

Then perform a focused follow-up review. V0.5 may remain proposed; this review does not approve it.

## 6. Authority and non-actions

- DEV-PLAN-002 V1.1 remains the Owner-approved logical persistence design baseline.
- DEV-DECISION-003 §§17 and 23–27 remain the business authority. No business rule is changed by this review.
- DEV-PLAN-005 V0.4 remains proposed and is **not approved**.
- DEV-PLAN-003 V0.2 and DEV-PLAN-004 V0.2 remain proposed technical designs.
- No AI-PM source, SQL, schema, migration, API, MCP, UI, Outbox runtime, production database or deployment was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
