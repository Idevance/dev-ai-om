# DEV-TASK-104 — Candidate Intake 最小持久化模型设计记录

- Date: 2026-12-21
- Status: **Completed · AI-approved with conditions**
- Review: **Design consistency PASS WITH CONDITIONS**
- Scope: design/documentation only; no implementation authority

## Conclusion

Alpha should use one AI-PM-owned **Candidate Handoff Receipt aggregate** containing the immutable accepted candidate package snapshot and receipt metadata. Do not create separately managed CandidatePackage and HandoffReceipt aggregates/tables without a demonstrated independent lifecycle or query need.

The database uniqueness backstop is `(tenant_id, handoff_id)`. A repeated identical request resolves to the original receipt. Reuse of that key with changed content, actor, source Goal-chat, scope, operation or contract version conflicts; accepted content is never overwritten.

The acceptance transaction includes the receipt/package and the audit row. Project and Product use their existing, distinct audit pipelines. Any failure rolls back both; success is returned only after commit. Unknown commit outcome is recovered by retrying the identical request.

## Minimum semantic fields

`receipt_id`, `tenant_id`, `handoff_id`, `source_goal_chat_id`, `owner_scope_kind`, `owner_scope_id`, `actor_principal_id`, `submit_operation`, `contract_version`, `content_fingerprint`, immutable `package_payload`, `accepted_at`.

This is a semantic field inventory, not a physical schema. No SQL types, migration, index DDL, JSON schema, fingerprint algorithm or API DTO is frozen.

## Critical safeguards

- Trusted-human gate and exact owning-Team authorization remain mandatory.
- Project audit: `governance.audit_log` / `pm_write::append_audit`.
- Product audit: `governance.tenant_audit_log` / Product module audit helper.
- No fake Project anchor for Product.
- Unique constraint, not check-then-insert alone, resolves concurrent first submissions.
- Existing receipt read/replay must not leak package contents to an actor who is no longer authorized.
- Fingerprint binds payload integrity/retry identity; it does not prove UI/source semantic correspondence (SEL-01).

## Remaining conditions

1. Verify transaction-bound behavior of both audit helpers in implementation.
2. Decide canonical serialization and fingerprint algorithm.
3. Decide physical payload representation, limits and retention.
4. Select transaction isolation/locking strategy for concurrent scope deactivation and acceptance.
5. Define precise error/retry envelope and read authorization behavior.

## Scope confirmation

No source code, tests, API/DTO, database schema, migrations, runtime probes, credentials, PR, merge, release, deployment or CUT/Task implementation were performed. Design completion does not authorize implementation.
