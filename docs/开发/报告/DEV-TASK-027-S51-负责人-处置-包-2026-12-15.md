# DEV-TASK-027 §51 Owner Disposition — KB / PC / ProjC Schema-to-Rust Deep Audit

- Decision date: 2026-12-15
- Decision authority: Project Owner
- Related audit: [KB / PC / ProjC Schema-to-Rust Deep Audit (Phase 2)](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-TO-RUST-DEEP-AUDIT-2026-12-15.md)
- Independent review: [DEV-REVIEW-015 §51 Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-kb-pc-projc-schema-rust-independent-review-result-2026-12-15.md)
- Fixed AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Independent-review result blob: `e71f47477515e138a92ef12c16289eee852b02a4`

## 1. Owner decision

The Owner approves the independent review's severity recalibration and the bounded textual errata E-1 through E-4. This is a documentation and disposition decision only.

| Item | Owner disposition | Boundary |
|---|---|---|
| SR-01 — `owner_domain` enforcement | Accept independent-review calibration from P2 to **P3**. Do not implement now. | The source-level absence of an executable guard is recorded. The claimed PC draft→proposal→publish consequence is not reachable at the fixed baseline because the relationship draft and relationship-bearing proposal production surfaces have no production callers, and the seeded type-set notation does not match the runtime wire key. Before any such surface is wired or IR-C is corrected, a separate design decision must establish the enforcement boundary (DB guard, application gate, or an explicit wiring-time hard gate). |
| SR-02 — KB relationship `ext_id` semantics | Accept independent-review calibration from P2 to **P3**. Do not implement now. | The probe/write-path semantic mismatch is retained as a latent design defect, not as a currently producible active-edge traversal failure. The meaning of `ext_id` for revision-level KB endpoints must first be specified (document ID or revision ID), then the write-side and traversal-side contracts must be aligned before a production relationship writer is connected. |
| IR-C — 0007 registry endpoint notation | Do not change the registry or wire vocabulary in this tranche. Design jointly with SR-01 and SR-02. | Do not repair the notation in isolation: doing so before the owner-domain enforcement and endpoint-ID semantics are settled could make previously undraftable relationship types usable and open the path described by the original author report. |
| E-1 | Approve bounded correction: ProjC table count **19 → 18**. | Correct the audit report and current task/index references; do not rewrite historical commit messages. |
| E-2 | Approve bounded correction to the KB production-writer inventory. | Record `pm-infrastructure/src/kb_pc_analysis.rs:507/695` as production writes; note the `kb.document` upsert's `ON CONFLICT DO UPDATE`; correct the table row and any blanket single-writer wording. |
| E-3 | Approve bounded correction to SR-01/SR-02 consequence wording and severity. | Preserve the confirmed code facts while replacing unproven/rebutted reachability claims with the independent review's three-gate and `ext_id`-semantics analysis; set both findings to P3. |
| E-4 | Approve bounded calibration additions. | Record IR-C and the two ProjC mirror micro-deltas: ProjC-only `conflict.rs` service surface, and the different canonical KB-shadow `doc_key` formats. |

## 2. Accepted independent-review conclusions

- The independent review re-fetched all 33 author-cited source blobs at the fixed AI-PM pin; all 33 matched.
- SR-01's missing executable `owner_domain` enforcement is confirmed, but the claimed production consequence is not reachable at this pin: the relationship draft service and relationship-bearing proposal creation path have no production callers, and the seeded endpoint type-set keys do not match runtime wire-domain keys.
- SR-02's `endpoint_in_scope` probe/write-path incoherence is confirmed as a latent contract defect. The claim that all active KB revision-ext edges are silently dropped is not supported: `ext_id` is caller-supplied and not validated as the revision ID; document-ID endpoint fixtures traverse; no production writer currently produces KB-ext relationship rows.
- The author report's ProjC table count is 18, not 19. Its KB writer inventory also misclassified production code at `kb_pc_analysis.rs:507/695` as test fixtures.
- The independent review also identified the IR-C endpoint-notation defect and two small ProjC-vs-PC mirror deltas. These are design inputs, not implementation authorization.

## 3. Authorization and lifecycle

This decision authorizes only:
1. Textual errata E-1 through E-4 in the existing audit report.
2. Synchronization of the DEV-TASK-027 progress record and relevant audit index wording.
3. This Owner disposition record.

It does **not** authorize:
- Any change to `Idevance/ai-pm`, `Idevance/sem`, or `Idevance/artifact-service`.
- Schema, migration, Rust, API, MCP, SDK, event, registry, or runtime changes.
- Creation or activation of implementation/remediation Tasks, including DEV-TASK-020, DEV-TASK-031, or DEV-TASK-036.
- Runtime reproduction, test execution, database access, service execution, or CI execution.
- Acceptance or closure of DEV-TASK-027.

DEV-TASK-027 remains **In Progress / Authorized** under its existing pinned read-only source-audit and `dev-ai-om` documentation-only authorization. §51 independent review is closed; the parent audit remains open.
