# DEV-REVIEW-067 — PC V1 Service Design Candidate Review Report

- Review ID: DEV-REVIEW-067
- Review mode: Adversarial evidence-based review by Project Control Session
- Independence: **NOT INDEPENDENT**. Reviewer participated in earlier design coordination and task preparation. This is a fresh challenge review, not an independent third-party review.
- Verdict: **CHANGES REQUIRED**
- Candidate: Idevance/dev-ai-om/main@1ad6a624914701d69ea2e87f398482c6581e4893
- Candidate blob: a2a80961fb891ba31b26bb786573a01ce11d8a05
- Source baseline reviewed: Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5
- Original candidate source baseline: fe8f7001337ae21cdddd2f89ca8a82a86fb49002
- Governing IV-COG-REWRITE-001 blob: f44c50c93293623b176205a1cb29bfe6253b12e5
- Governing IV-COG-REWRITE-002 blob: 642276b31242fec6fcceee7f53faaa4461e40ab9
- Approved WP-0 blob: ebe4c0dff95e782d01a92e84b0b010fcc1e5b88d
- CUT baseline blob: 8ad09c7ef54455652bf5aab6e584f4e1d362e4e4
- Date: 2026-12-23

## 1. Executive conclusion

The candidate has the correct architectural direction. It preserves Product-owned PC semantics, independent PC/ProjC/KB authority, Markdown + Git as the sole canonical content/history authority, Product rather than Project ownership, ProjC ownership of implements, protected human approval/publication and independent CUT consumption. It correctly rejects legacy pcprod.* as a porting target and does not select a database.

However, it is not ready for Owner design acceptance as a complete PC V1 service design. The main issue is the lack of a closed, internally consistent mechanism for proving immutable Product publication membership and exact Git revision identity. Material gaps also remain in proposal/manifest hash canonicalization, Product/object lifecycle, authorization race handling and CUT completion while protected approval is pending.

**Verdict: CHANGES REQUIRED.** Keep fixed architecture and WP-0 decisions unchanged. Resolve the findings below as service-specific design details or explicitly split them into later pre-implementation contracts. This report does not authorize implementation.

## 2. Findings

| ID | Severity | Candidate location | Finding | Required disposition |
|---|---|---|---|---|
| F-01 | BLOCKER | §§4.3, 5.5 | A revision reference/manifest can become self-referential if a manifest written in a publication commit embeds that same commit SHA. The commit SHA depends on the tree containing the manifest, so it cannot be embedded in that tree before the commit exists. | Define a non-circular scheme. E.g. object revisions use blob SHA + path plus a known content commit, or manifest references blob/tree identities and its containing commit is an external publication anchor. Explain same-commit content changes and verification. |
| F-02 | MAJOR | §§5.4–5.5, 6.3 | Proposal and manifest hashes are approval/integrity anchors, but their hash preimages are undefined: canonical serialization, included/excluded fields, member ordering, path normalization, encoding/line endings and self-hash exclusion. | Specify deterministic hash preimages for proposal and manifest, including Product identity, expected version, frozen member set, exact object/relationship revisions and governance references. Define self-hash exclusion and verification. |
| F-03 | MAJOR | §§3.2–3.3, 5.5, 12 | Full immutable Product snapshots are proposed, but object removal/retirement/tombstone semantics, omission from later snapshots and Product archive/deletion/retention behavior are not defined. WP-0 O-4/O-5 explicitly require version ordering/archive semantics and Product lifecycle alignment. | Add object retirement/removal, supersession, Product archive/deletion and historical retention rules. Identify Owner-controlled choices and ensure old snapshots remain resolvable. |
| F-04 | MAJOR | §§6.1–6.3 | Human authority is repeated correctly, but authorization TOCTOU is unresolved: when Team membership is checked (decision, publication or both), how revocation races with publication, and how Product owning-Team changes affect pending proposals. WP-0 O-8 explicitly leaves membership-race mechanics to design. | Define trusted identity/Product-Team lookup, membership snapshot/revalidation, revocation behavior and the serialization point for protected decision/publication. Preserve any active owning-Team human member, one confirmation, author self-confirmation, and no AI/service human impersonation. |
| F-05 | MAJOR | §8 steps 5–10; §10 | CUT flow says to wait for protected human decision but does not define the service-request lifecycle while waiting: when it remains submitted, what permits accepted, how human rejection maps to discarded/PC workflow, and how an indefinitely pending proposal is handled without inventing a new CUT terminal state. | Define mapping consistent with CUT V1: no accepted before resulting authoritative PC update is committed and final result durable; no false failed for pending human decision; no new global/partial outcome. Define PC-local follow-up/reconciliation for rejected or abandoned proposals. |
| F-06 | MAJOR | §§8, 10–12 | PC-initiated AI-PM Task behavior from CUT V1 §11 is absent. CUT V1 permits a service to request a Task and requires service-local todo.md tracking while AI-PM remains Task authority. | Include the optional PC-to-AI-PM Task request, stable idempotency key, recovery and local tracking boundary, or explicitly mark this as an inherited CUT V1 requirement. todo.md must not become Task authority. |
| F-07 | MAJOR | Candidate header; §§5.1, 10, 12 | Candidate still records source baseline fe8f7001. Current source is 3cb4b9b8, seven commits ahead. The delta changes cognition-fs permit binding, mutation/audit serialization, revision-token security/session behavior and write/move recovery. It does not change PC domain ownership, but constrains the adapter boundary and durability meaning of file-layer revisions. | Update source-evidence metadata and add impact assessment. Explicitly state cognition-fs revision/cursor tokens are adapter/session capabilities, not durable PC revision identity; Git commit/blob evidence remains canonical. Record single-Writer/audit-context permit discipline as adapter constraint, not PC domain authority. |

## 3. Fixed-decision consistency matrix

| Fixed invariant | Result | Assessment |
|---|---|---|
| PC owns Product meaning; ProjC owns Project/repository technical facts | PASS | §§1–4 and §7 preserve the boundary. |
| PC scope is (tenant_id, product_id); no anchor Project or Project overlay | PASS | §§1, 3.2, 7.2 align with WP-0. |
| KB, PC and ProjC remain independent authorities | PASS | No shared cognition model or lifecycle is introduced. |
| Markdown + Git is sole canonical PC content/history authority | PASS | §§1, 5, 9 reject DB-primary and dual-primary. |
| Separate Git repository per cognition service | PASS | §5.1 aligns with architecture and AGENTS.md. |
| implements is ProjC-owned and ProjC-confirmed | PASS | §7.2 aligns with WP-0 §5. |
| DomainRef is identity, not authorization; no cross-domain fallback | PASS | §7.3 preserves typed identity and owner resolution. |
| Human authority; no AI/service impersonation | PASS WITH DETAIL GAP | §6 preserves the fixed rule; F-04 remains open. |
| CUT independently evaluated by PC | PASS | §8 aligns with CUT §§2–4. |
| accepted only after canonical Git commit and durable result | PASS WITH DETAIL GAP | §8 states ordering; F-05 requires pending-gate mapping. |
| No legacy schema/API port | PASS | §§9.3 and 11 correctly reject legacy physical schema as requirement. |
| No implementation authorization | PASS | Candidate and task boundaries remain design-only. |

## 4. Source-baseline delta assessment

Compare result: 7 ahead / 0 behind from fe8f7001 to 3cb4b9b8. The changed-file inventory includes AGENTS.md, Cargo metadata, cognition-fs source and tests; no PC, KB or ProjC service implementation appears in the changed-file list.

Relevant implications:
1. cognition-fs now rejects permits issued by another Workspace. PC adapter permits must remain bound to their issuing Workspace and are not transferable authority.
2. Audit-context set/clear requires the exclusive mutation permit. The adapter must preserve single-Writer discipline when associating mutations with CUT/Writer audit context.
3. Revision-token and cursor keys are OS-CSPRNG-backed and process-local; tokens do not survive adapter restart. They cannot be canonical cross-restart PC revision IDs.
4. The candidate's Git commit/blob direction is correct, but it must explicitly distinguish cognition-fs adapter revisions from durable PC/Git revision references.
5. These changes do not create PC domain lifecycle, proposal, publication or authorization semantics.

The source delta does not invalidate the domain model, but requires F-07. The seven-commit diff, current README and AGENTS instructions were inspected; no PC service code was found at the reviewed baseline.

## 5. Positive findings

- First-principles direction avoids legacy-schema anchoring.
- Product/Project distinction is clear.
- ProjC implements remains outside PC's writable relation store.
- Git-only-first recommendation avoids premature database selection.
- Draft/proposal, human decision and publication are distinct.
- Product–Project association is neither ownership transfer nor authorization.
- Caller-supplied actor identity is not treated as proof of human authority.
- No-force-push/no-reset and independent-service failure rules align with central architecture.

## 6. Owner-controlled decisions / deferred contracts

This review does not decide:
- Final page, interaction and domain_object classification (WP-0 O-3).
- Stable object ID encoding/issuing authority.
- Canonical Markdown layout and rename/move policy.
- Exact non-circular revision-reference/publication-manifest scheme.
- Proposal/manifest hash canonicalization.
- Product version total order, archive participation, member omission and duplicate rules (WP-0 O-4).
- Product archive/deletion/retention behavior (WP-0 O-5).
- Product context selection behavior (WP-0 O-6), where relevant to PC read context.
- Trusted Team/Tenant authorization integration and membership race semantics (WP-0 O-8).
- Evidence representation.
- Git-only versus optional rebuildable projection and minimum runtime persistence.
- CUT transport binding and exact service-to-AI-PM Task contract.

No fixed architecture decision is reopened.

## 7. Required next action

Revise the candidate to address F-01–F-07, or split unresolved items into a bounded follow-up design contract with explicit pre-implementation blockers and Owner decisions. Then obtain a genuinely independent review if the formal independent-review gate remains required. This report cannot satisfy that gate because of the disclosed participation conflict.

## 8. Scope and authorization

No source code, tests, schema, DDL, migration, API, configuration, deployment or canonical cognition content was changed. No branch or PR was created; no merge, release or deployment occurred. This report is a review finding document, not Owner acceptance and not implementation authorization.
