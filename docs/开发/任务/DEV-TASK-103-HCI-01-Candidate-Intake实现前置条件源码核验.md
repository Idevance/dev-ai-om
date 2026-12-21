# DEV-TASK-103 — HCI-01 Candidate Intake 实现前置条件源码核验

- Task ID: `DEV-TASK-103`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DISCOVERY + SOURCE AUDIT + DESIGN + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: **Owner “go”** — design/documentation and read-only source inspection only
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repositories: `Idevance/ai-pm` (read-only source); `Idevance/dev-ai-om` (documentation)
- Result Directory: `result/DEV-TASK-103/`
- Related: DEV-TASK-101, DEV-TASK-102; Candidate Intake Protocol Draft 0.2.5

## 1. Objective

Verify whether the DEV-TASK-102 Candidate Intake contract can be placed in existing AI-PM application boundaries and reuse current human authentication, OwnerScope authorization, transaction and audit infrastructure. Correct any unsupported assumptions before a future implementation task.

## 2. Scope

- Read-only inspection of authentication middleware, human decision gate, CallerScope, Project/ Product ownership membership queries, application module conventions, transaction/idempotency and audit pipelines.
- Verify whether Product identity and owning-Team authorization are in fact available.
- Determine the appropriate logical module boundary and what is new vs reusable.
- Update Candidate Intake Protocol and evidence documents only where source evidence supports it.

## 3. Non-goals

- No source code, tests, API/DTO, migrations, database or schema changes.
- No runtime probes, credentials, PR, merge, release or deployment.
- No CUT/Task implementation.
- No independent service, service-JWT, HTTP endpoint, message bus or generic workflow.

## 4. Source baseline inspected (read-only)

Repository ref used: `master`. GitHub file-content API returned per-file blob SHA; no exact branch head SHA was independently established.

| File | Blob SHA | Relevance |
|---|---|---|
| `apps/pm-api/src/auth.rs` | `ddb8348655d720be34d44ab36175d26c77123e10` | Authentication purpose/auth_mode, AuthedPrincipal production, CPK and dev-off behavior |
| `apps/pm-api/src/support.rs` | `e37d4d83c0b9f748cf3c786456dca9daddf931e0` | `require_human_decision_context`, project visibility |
| `crates/pm-application/src/caller.rs` | `ee4676ec82072511d3a8275dc8657f3ced79bb4b` | HumanActor and caller types |
| `crates/pm-application/src/authz.rs` | `db90d6852dd5529547ba144fd6d02acd3d58cc8b` | CallerScope and active human Team membership |
| `crates/pm-application/src/project_member.rs` | `3016131a460978db86265f60ab66fe0d2c53e1a4` | Project authorization and membership distinction |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | Product identity, Team membership visibility, Product audit |
| `crates/pm-application/src/lib.rs` | `b52d5bf871e80adce8e4375e1d1b9817755c551d` | Application module registry and domain grouping |
| `crates/pm-application/src/pm_write/audit.rs` | `0e3b2114850a3584b8c0052eb70cc6aca72d856c` | Project-scoped audit helper |
| `crates/pm-application/src/interaction.rs` | `baec99495d5b52a94489a5103b3117cd6618b1bb` | Transaction/idempotency/audit example |
| `crates/pm-application/src/discovery/mod.rs` | `993c258467eadb0c5f05e51f715e1616854de565` | Domain module organization pattern |
| `crates/pm-application/src/ai_context_items.rs` | `0a4bc4a64764ad215b12d296a169e7bf425a5f86` | Application service with direct SQL and transaction-bound audit |
| `docs/audit/kb-analysis-pc-2026-11-15/proj-cognition-human-gate-fix-taskbook-v1.md` | `ab4066f5737469951c1209ec27f1b2ed3f786c0c` | Historical rationale for human gate |

## 5. Findings

### 5.1 Authentication: reusable, but only after the decision gate

- `AuthedPrincipal` is produced by the pm-api authentication layer and contains `auth_mode`, tenant and principal identifiers; it does not itself carry a principal-kind field.
- `HumanActor` also lacks principal kind and is not by itself proof of interactive human authority. Personal CPK can produce an AuthedPrincipal/HumanActor with `auth_mode=client_credential`; team CPK produces a distinct TeamCredentialActor and no personal principal.
- Existing `require_human_decision_context(pool, principal)` is the correct first gate: accepts only `interactive` or `off`, then queries `core.principal.kind='human'`. Inactive principals are rejected by the existing `require_active` middleware. `off` is restricted to explicit dev/test environment at startup.
- Therefore Candidate Intake must call the existing gate at the authenticated application adapter before entering the business operation. It must not accept a freely constructed HumanActor or caller-supplied `auth_mode` as a credential. The app service should receive a narrow, server-derived actor/context only after the gate.

### 5.2 Project OwnerScope: existing authorization primitive is sufficient

- `CallerScope::from_auth_mode` maps only `interactive/off` to `TrustedHuman`; all other channels are `ExplicitGrant`.
- `authz::is_active_human_team_member(pool, tenant_id, team_id, principal_id)` checks same tenant, active principal, `kind='human'` and actual `core.team_member` row.
- `project_visibility_predicate(TrustedHuman)` and `project_member::caller_can_see_members` also use owning-Team membership; Project Member Owner/Member rows are not the Team-wide trust source.
- Candidate Intake Project scope should resolve the Project and its `team_id` under the authenticated tenant, then verify the same active human owning-Team membership. Project Member Owner rows must not independently grant intake authority. No new authorization model is needed.

### 5.3 Product OwnerScope: source capability exists; previous fail-closed assumption is superseded

- Product identity is `core.product.id`, with `team_id` and `tenant_id`.
- `product::product_profile(pool, product_id, principal_id, scope)` returns a Product only for `CallerScope::TrustedHuman` and an active human member of its owning Team (joined through `core.team_member` and `core.principal.kind/is_active`).
- `product_member` rows are responsibility/role records; the Product read gate is owning-Team active human membership, not Product Member Owner.
- Product audit is already supported by `governance.tenant_audit_log` through the Product module's transaction-bound audit helper. The project-scoped `pm_write::append_audit` helper must not be reused for Product receipts because it derives tenant from a Project and writes `governance.audit_log`.
- Consequently Product scope does not need to remain blocked merely because it lacks a separate Product Member ACL. Candidate Intake can use Product identity + owning-Team membership + tenant audit pipeline. This supersedes the DEV-TASK-102 condition that Product authorization capability was unproven, subject to the same exact trusted-human gate and source-aware integration.

### 5.4 Application boundary and conventions

- `pm-application` is the use-case/application-service crate; `lib.rs` exposes domain modules such as `discovery`, `product`, `project_member`, `interaction` and `ai_context_items`.
- Existing domain modules commonly implement application operations with SQLx directly in `pm-application`; a universal repository-port layer is not an established requirement. The Discovery module demonstrates a focused submodule layout; Product and AI Context Items demonstrate transaction-bound audit.
- Recommended location: a new focused `pm-application::candidate_intake` domain module, with the authenticated adapter in `pm-api` or the Goal-chat composition layer. Avoid introducing a new service crate or generic repository abstraction.
- The application operation should accept a server-derived actor/context explicitly (matching the existing explicit `AuditActor` convention), and independently validate tenant + exact scope in its own transaction. The adapter's human gate is not a replacement for business OwnerScope authorization.

### 5.5 Transaction / idempotency / audit

- Existing `interaction::report_interaction` demonstrates transaction-scoped idempotency lookup, replay audit and commit; new row writes, state changes and audit occur in one transaction.
- Existing application modules use database unique constraints as concurrency backstops and append audit in the same transaction.
- Project receipt audit must use Project audit pipeline; Product receipt audit must use tenant audit pipeline. Both must share the receipt/package transaction.
- Handoff package and receipt persistence remain new capabilities; no existing Candidate Intake implementation was found by repository search.
- Candidate Intake is not an external dispatch event. No Outbox is required for the acceptance transaction unless a later concrete asynchronous consumer is introduced.

## 6. Recommended implementation shape (not authorized)

1. Add one `pm-application::candidate_intake` module (no new crate).
2. Add one narrow authenticated adapter that calls `require_human_decision_context`, then creates a server-derived context from `AuthedPrincipal` / `AuditActor`; do not expose arbitrary context construction to UI or LLM payloads.
3. In the application operation, resolve exact Project or Product identity within `tenant_id`; validate `CallerScope::TrustedHuman` and owning-Team active human membership using existing query semantics.
4. Persist candidate package + receipt + audit atomically. Select Project vs Product audit pipeline based on the exact OwnerScope; do not invent a fake Project anchor for Product.
5. Enforce `(tenant_id, handoff_id)` uniqueness and compare canonical fingerprint + actor + scope + operation on replay. Same request returns existing receipt; changed binding/content conflicts.
6. Keep Goal-chat as an internal module calling this application interface. Do not add a public route or service identity solely for the handoff.
7. Keep CUT drafting, confirmation, freeze, dispatch and formal Task lifecycle in AI-PM Core.

## 7. Conditions / implementation gates

- Product authorization capability is now evidenced and no longer an intrinsic blocker; implementation must still use Product's owning-Team active-human rule, not `product_member.role`.
- The authenticated adapter and application operation boundary must be designed so only the existing auth middleware + human decision gate can create the trusted actor/context. A public struct with freely constructible fields is not a security boundary.
- Exact schema/migration, receipt aggregate, fingerprint canonicalization, unique index and retention still need implementation-specific design and tests.
- Project and Product audit paths differ; atomicity must be proven for both.
- UI selection/provenance fidelity remains the SEL-01 trust boundary.
- No implementation authorization is granted by this Task.

## 8. Acceptance criteria

- [x] Authentication source and human decision gate inspected.
- [x] Project owning-Team authorization inspected.
- [x] Product identity, owning-Team authorization and tenant audit pipeline inspected.
- [x] Application module and transaction/idempotency patterns inspected.
- [x] Reuse/new capability boundaries documented.
- [x] Protocol Draft 0.2.6 and evidence record aligned with source findings; protocol blob SHA `db08dbdc9918573e8354cf0192fae204b73c7689`.
- [x] No code/tests/schema/runtime/PR/merge/release/deployment performed.

## 9. Review outcome

**Completed · AI-approved with conditions; source consistency PASS WITH CONDITIONS.** The read-only source audit supersedes the prior assumption that Product authorization was unproven. Project and Product owning-Team membership authorization are evidenced; Project and Product audit pipelines differ and must remain separate. This was a coordinating review in the same design-control conversation, not an independent reviewer review.

Conditions: trusted context must be created only by the controlled authenticated adapter; both scope-specific audit paths must be atomic with package/receipt; schema/fingerprint/retention/concurrency implementation details and SEL-01 remain future gates. No implementation authorization is granted.

## 10. Execution log

| Date | Activity | Evidence |
|---|---|---|
| 2026-12-21 | Owner “go”; read-only source audit of auth, authz, Project/Product, application modules, audit and transaction patterns | Source blob SHAs in §4 |
| 2026-12-21 | Recorded recommended application shape and conditions; updated Candidate Intake Protocol Draft 0.2.6 | `result/DEV-TASK-103/`; protocol blob `db08dbdc9918573e8354cf0192fae204b73c7689` |

