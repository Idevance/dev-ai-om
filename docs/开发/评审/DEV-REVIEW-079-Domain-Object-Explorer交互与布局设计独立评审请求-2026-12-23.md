# DEV-REVIEW-079 — Domain Object Explorer 交互与布局设计 V0.1 独立评审请求

- 日期：2026-12-23
- Review ID: `DEV-REVIEW-079`
- Review type: **INDEPENDENT DESIGN REVIEW**
- Target repository: `Idevance/dev-ai-om`
- Target branch: `docs/hci-01-domain-object-explorer-layout-v0.1`
- Target document: `docs/设计/HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md`
- Exact target blob SHA: `ee4b8ac20314f8d26736e9b8bf469879b9837a3e`
- Related task: [DEV-TASK-123](../任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md)
- Supporting evidence: [Source Contract Reconciliation Report](../报告/DEV-TASK-123-Domain-Object-Explorer-源契约核验报告-2026-12-23.md)

## 1. Review objective

Independently assess whether the candidate design is internally coherent, aligned with the existing HCI-01 Domain Object technical/View Model contract, and sufficiently explicit for a later implementation task without inventing unavailable service or ProjC capabilities.

## 2. Required review questions

1. **Goal-chat object-set semantics**: Is the invariant that the Domain Object set belongs to Goal-chat (not individual Subjects) stated precisely? Does the design correctly identify the current DEV-TASK-119 active-only, Subject-scoped endpoint as insufficient?
2. **Activation semantics**: Are current Subject Active, inactive-but-active-elsewhere, inactive-everywhere, Pending, Unknown and Unavailable distinguishable without inferring unavailable cross-Subject data?
3. **Authority boundary**: Is ProjC-only object authority preserved? Are Subject activation, selection, layout coordinates and lock preferences correctly separated?
4. **UML-inspired relations**: Are Association, Dependency, direction, Aggregation, Composition and endpoint multiplicity expressed only when supported by authoritative relation contracts? Are unknown relation kinds treated safely?
5. **Multiplicity correctness**: Are endpoint annotations (including `1..*`) explained correctly and not reversed? Does the document avoid assuming production fields exist?
6. **Activation-centered layout**: Are layout priorities deterministic, stable and compatible with the same object set across Subject switches?
7. **Manual layout**: Are drag-to-lock, unlock, reset, collision handling and session-only persistence sufficiently defined? Are locked nodes protected from automatic movement?
8. **Transition and collision behavior**: Does the design avoid sudden jumps, node overlap, obscured labels and edge-label collisions while preserving user locks?
9. **Accessibility and state communication**: Is opacity never the sole state cue? Are Unknown / Unavailable and pending semantics preserved?
10. **Scope and governance**: Does the design avoid direct Domain Object editing, CUT actions, backend/API/schema changes, PR #13 lifecycle changes and premature Workspace integration?
11. **Contract gaps**: Are the Goal-chat-scoped object membership source, cross-Subject activation summary, ProjC relation DTO/direction/multiplicity and ProjC read-side service protocol correctly recorded as blockers/TBDs rather than silently assumed?

## 3. Review boundaries

- Review the exact target blob above, not a moving branch tip.
- Use current governing sources and cite exact repository revisions/paths for any contradiction.
- Do not modify source code, API, schema, migrations, ProjC/PC/KB authoritative content, PR #13, or any production state.
- Do not treat HTML fixture data as production contract evidence.
- Do not infer that historical ProjC relationship model details automatically apply to the clean rewrite in `Idevance/congition`.
- Record each finding with severity (P0/P1/P2/P3), exact section, evidence and required disposition.
- Distinguish independent review from author self-check or same-reviewer targeted recheck.

## 4. Expected verdict

One of:
- **PASS** — no blocking design issue.
- **PASS WITH CONDITIONS** — only bounded non-blocking corrections remain.
- **FAIL** — material semantic, authority, contract or interaction design defect.

The review must explicitly state whether the design is suitable for Owner design acceptance and whether any unresolved item blocks future implementation.

## 5. Status

**READY FOR ASSIGNMENT — independent review result pending.** The Owner has conditionally accepted the design (ACCEPT WITH CONDITIONS); see the separate Owner decision record. An author-side self-review is recorded as NOT INDEPENDENT and does not satisfy this request. No independent reviewer identity is currently assigned. This request does not constitute an independent review, API freeze or implementation authorization.

The independent reviewer must not be the design author or the author-side reviewer. Review the exact blob above, not a moving branch tip. The two P1 implementation prerequisites remain open irrespective of the design verdict.
