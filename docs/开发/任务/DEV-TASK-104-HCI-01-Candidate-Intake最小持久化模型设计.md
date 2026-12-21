# DEV-TASK-104 — HCI-01 Candidate Intake 最小持久化模型设计

- Task ID: `DEV-TASK-104`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DESIGN + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: **Owner “go”**, 2026-12-21; scope limited to persistence model design and related governance documentation.
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repositories: `Idevance/dev-ai-om` (documentation only); prior source evidence from `Idevance/ai-pm`
- Result Directory: `result/DEV-TASK-104/`
- Related: DEV-TASK-101, DEV-TASK-102, DEV-TASK-103; Candidate Intake Protocol Draft 0.2.6

## 1. Objective

Define the minimum durable persistence model for Candidate Intake using the source-audited AI-PM application boundary. Decide whether candidate package and receipt need separate aggregates/tables; specify identity, uniqueness, immutable payload, retry/conflict behavior, transaction atomicity and scope-specific audit.

## 2. Scope

- Define the logical aggregate and minimum persisted fields.
- Define the database uniqueness and idempotency key.
- Define same-request retry, changed-request conflict and concurrent duplicate behavior.
- Define atomic persistence of candidate package, receipt and audit for Project and Product OwnerScopes.
- Define only the retention and operational questions that materially affect correctness; mark implementation-specific unknowns explicitly.
- Update Candidate Intake Protocol and task/evidence registers.

## 3. Non-goals

- No source code, tests, API/DTO implementation, migrations, database/schema changes or runtime probes.
- No new service, crate, repository framework, generic workflow, Outbox or event bus.
- No CUT creation, confirmation, freeze, dispatch or formal Task implementation.
- No PR, merge, release or deployment.
- This Task does not authorize implementation.

## 4. Inputs and constraints

- DEV-TASK-101: Goal-chat is an independent domain module inside AI-PM, not a separately deployed service.
- DEV-TASK-102: in-process application contract, explicit consent, trusted human context, exact OwnerScope authorization, durable receipt and idempotent handoff.
- DEV-TASK-103: source audit confirms existing human decision gate, Project/Product owning-Team active-human authorization, and distinct Project/Product audit pipelines.
- AI-PM application modules commonly use SQLx directly; no universal repository-port abstraction is required.
- Candidate Intake is one narrow application capability; receipt is AI-PM authority, while Goal-chat retains source facts and its own handoff identity.

## 5. Design decisions

### 5.1 One persistence aggregate, not two independently managed objects

Use one AI-PM-owned **Candidate Handoff Receipt aggregate** as the durable acceptance record. The aggregate contains an immutable snapshot of the accepted candidate package (or a single canonical payload field/reference within the same persistence boundary), its content fingerprint, exact scope and actor binding, and receipt metadata.

For Alpha, do not introduce a separately managed CandidatePackage table/aggregate. A package cannot be accepted independently of its receipt, and receipt cannot exist without the exact accepted package. Splitting them would add lifecycle and transaction coordination without a demonstrated query or retention need.

This is a logical aggregate decision, not a frozen physical table layout. The implementation may use one row with a JSON payload or a narrowly justified same-transaction child representation if database limits require it; it must preserve the single aggregate and atomicity.

### 5.2 Minimum persisted information

The durable record must preserve enough information to:
- recover the exact accepted package;
- identify the same logical handoff on retry;
- detect a changed or rebound replay;
- establish who submitted it and under which exact OwnerScope;
- return the same receipt after an uncertain client outcome;
- audit the acceptance.

Minimum semantic fields:

| Field | Purpose |
|---|---|
| `receipt_id` | AI-PM-generated stable receipt identity; primary identity of the aggregate |
| `tenant_id` | Tenant isolation and uniqueness namespace |
| `handoff_id` | Goal-chat-generated stable logical handoff identity |
| `source_goal_chat_id` | Source instance binding |
| `owner_scope_kind` | Exact discriminator: Project or Product |
| `owner_scope_id` | Exact Project/Product identity; never infer or expand to linked scope |
| `actor_principal_id` | Server-derived delegating human identity |
| `submit_operation` | Explicit operation binding; Alpha has one operation |
| `contract_version` | Interpretability of the accepted package |
| `content_fingerprint` | Fingerprint of canonical submitted package bytes/representation |
| `package_payload` | Immutable accepted candidate package snapshot, including selected outcomes, candidate materials, provenance and selection-evidence reference |
| `accepted_at` | AI-PM durable acceptance time |

Physical types, payload encoding, fingerprint algorithm, index names and timestamp precision remain implementation-level choices. Do not persist redundant status fields: a successfully committed receipt is accepted; CUT lifecycle is separate and is not mirrored here.

### 5.3 Uniqueness and idempotency

- Enforce a database unique constraint on **(`tenant_id`, `handoff_id`)**. This is the concurrency backstop and defines handoff identity within a tenant.
- `receipt_id` is independently unique and AI-PM-generated.
- The idempotency comparison binding is: tenant + handoff_id + source_goal_chat_id + actor_principal_id + exact OwnerScope kind/id + submit_operation + contract_version + content_fingerprint.
- Same binding and same fingerprint: return the original receipt and accepted timestamp; do not create a second aggregate or a second logical acceptance.
- Same tenant + handoff_id but any changed binding or fingerprint: return a conflict; never overwrite the accepted package or rebind the receipt.
- A handoff_id reused in another tenant is a distinct tenant-scoped identity. Tenant isolation and exact scope authorization still apply.
- Do not rely on an application-level “check then insert” alone. Concurrent first submissions race on the unique constraint; the loser re-reads the winner and applies the same binding comparison. If the winning transaction is not yet visible or its outcome is unresolved, return retryable/outcome-unknown semantics, not false success.

### 5.4 Atomic transaction and audit

One database transaction must include:
1. authoritative tenant/scope resolution and current trusted-human owning-Team eligibility check within the operation's required consistency boundary;
2. insert of the immutable receipt aggregate/package;
3. the matching scope-specific audit record.

Project scope writes its audit through the existing Project audit pipeline (`governance.audit_log` / `pm_write::append_audit`). Product scope writes through the existing Product tenant audit pipeline (`governance.tenant_audit_log` / Product module helper). These paths must remain distinct; no fake Project anchor for Product.

Commit success is the acceptance point. Return a receipt only after commit. If any insert/audit step fails, roll back the whole transaction. If the client cannot know whether commit succeeded, it retries with the identical request and receives either the durable original receipt or a retryable unresolved result.

### 5.5 Audit contents

Audit should identify the action (Candidate Handoff accepted), tenant, actor, receipt/handoff identity, exact OwnerScope and relevant fingerprint, with timestamp and existing correlation metadata where available. Avoid duplicating the entire package into audit; the immutable receipt aggregate is the payload authority. Do not log sensitive or full candidate payload content merely for convenience.

### 5.6 Retention and deletion

The receipt must remain available for at least the supported idempotency/recovery window and any applicable audit retention requirement. Exact duration, legal deletion behavior, payload minimization and archival policy are not established by current evidence and remain explicit implementation/Owner policy decisions. Do not silently delete the receipt while clients may still retry the handoff. Audit retention may outlive payload retention only if the resulting receipt semantics and recovery limits are explicit.

## 6. Failure and retry matrix

| Situation | Required behavior |
|---|---|
| First valid submission | Persist receipt/package + scope-specific audit atomically; return receipt after commit |
| Same request repeated after success | Return original receipt; no duplicate aggregate |
| Same handoff_id, changed package | Conflict; preserve original |
| Same handoff_id, changed actor/scope/source/operation/version | Conflict; do not rebind |
| Two concurrent identical first submissions | One commit wins; other resolves to same receipt |
| Two concurrent submissions with different content | One wins; other conflicts after reading winner |
| Transaction fails before commit | Roll back; no receipt success |
| Audit insert fails | Roll back receipt/package |
| Commit outcome unknown to caller | Caller retries identical request; server resolves through unique key and binding comparison |
| Scope membership revoked before acceptance | Reject; no receipt |
| Receipt exists but caller no longer eligible | Do not disclose receipt/package unless current read authorization permits; retry semantics must not bypass access control |

## 7. Boundaries and unresolved implementation details

- This model does not prove SEL-01 UI/source semantic correspondence; fingerprint only binds the package bytes/representation.
- Exact canonicalization and fingerprint algorithm, maximum payload size, JSON/relational representation, database isolation/locking details, error envelope and retention duration require implementation-specific evidence.
- The audit helpers' transaction participation must be verified for both Project and Product paths at implementation time.
- The authorization check and insert must be arranged so eligibility cannot be bypassed by a race with scope/team/principal deactivation; exact locking/isolation approach is not selected here.
- A later need for package-level independent lifecycle, partial package reads, large-object storage or separate retention may justify decomposition, but none is established for Alpha.

## 8. Acceptance criteria

- [x] One-aggregate vs separate-package decision documented with rationale.
- [x] Minimum semantic persistence fields identified without freezing physical schema.
- [x] Tenant-scoped uniqueness and immutable replay/conflict rules defined.
- [x] Concurrent duplicate and unknown-commit recovery behavior defined.
- [x] Project/Product audit atomicity and distinct pipelines specified.
- [x] Retention and implementation-level unknowns explicitly bounded.
- [x] Protocol and evidence records aligned.
- [x] No code, tests, schema, migration, runtime, PR, merge, release or deployment performed.

## 9. Review outcome

**Completed · AI-approved with conditions; design consistency PASS WITH CONDITIONS.** The minimum Alpha model is one AI-PM-owned receipt aggregate containing the immutable accepted package snapshot, protected by unique (`tenant_id`, `handoff_id`) and committed atomically with the appropriate Project or Product audit record.

Conditions: physical representation, canonical fingerprinting, retention, exact concurrency/isolation behavior and atomic transaction participation of both audit helpers must be verified during a separately authorized implementation design/review. No implementation authority is granted.

## 10. Execution log

| Date | Activity | Evidence |
|---|---|---|
| 2026-12-21 | Owner “go”; bounded persistence-model design using DEV-TASK-103 source findings | `result/DEV-TASK-104/`; Candidate Intake Protocol Draft 0.2.7 |

## 11. Status log

- 2026-12-21: Created and started under Owner “go”; bounded persistence-model design/documentation only.
- 2026-12-21: **In Progress → Completed**; design consistency PASS WITH CONDITIONS. No independent reviewer review was performed.

## 12. Authorization boundary

Authorized: design analysis and documentation updates in `Idevance/dev-ai-om`. Prohibited: source/API/DTO/schema/migration/test changes, DB/runtime probes, credentials, PR/merge/release/deployment and CUT/Task implementation. Design completion does not activate or authorize implementation.
