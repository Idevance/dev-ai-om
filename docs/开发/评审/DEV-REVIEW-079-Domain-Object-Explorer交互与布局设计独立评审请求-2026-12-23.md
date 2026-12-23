# DEV-REVIEW-079 — Domain Object Explorer 交互与布局设计 V0.1 独立评审请求

- 日期：2026-12-23
- Review ID: `DEV-REVIEW-079`
- Review type: **INDEPENDENT DESIGN REVIEW**
- Target repository: `Idevance/dev-ai-om`
- Target ref: `main` (PR #46 has been merged; review the accepted mainline document)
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

**REQUEST PREPARED — independent review result pending.** The original candidate blob `c303e20d08af5d93e2ccaeaa1466e5464ef243b8` is superseded. The accepted mainline design is pinned above; do not review the stale candidate or a moving branch tip. An author-side self-review is separately recorded as NOT INDEPENDENT and does not satisfy this request. This request does not itself constitute an independent review, Owner design acceptance, API freeze or implementation authorization.

**RESULT (2026-12-23):** Independent review completed by a non-author reviewer session. Verdict **PASS WITH CONDITIONS** (P0 0 / new P1 0 / P2 2 / P3 3) against the pinned blob `ee4b8ac20314f8d26736e9b8bf469879b9837a3e`. Report archived at [DEV-REVIEW-079 独立设计评审报告](../../../result/DEV-TASK-123/DEV-REVIEW-079-独立设计评审报告-2026-12-23.md), with a same-day [post-review drift addendum](../../../result/DEV-TASK-123/DEV-REVIEW-079-补记-主线漂移与候选契约登记-2026-12-23.md) recording the later design revision (`fa18f075…`), the P1-01/P1-02 contract candidates, and the DEV-REVIEW-080 dispatch. P1-01/P1-02 remain open implementation prerequisites; Owner confirmation of the bounded amendments is pending. This result does not constitute Owner acceptance, API freeze or implementation authorization.
