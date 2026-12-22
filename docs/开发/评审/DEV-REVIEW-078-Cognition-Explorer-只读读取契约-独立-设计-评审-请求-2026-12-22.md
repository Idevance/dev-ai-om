# DEV-REVIEW-078 — Cognition Explorer V1 只读读取契约候选 V0.1 独立设计评审请求

- Review ID: `DEV-REVIEW-078-IND`
- Parent Task: [DEV-TASK-120](../任务/DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md)
- Exact target: [Cognition Explorer V1 — 只读读取契约候选 V0.1](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.1.md)，Git blob SHA `373ed3f1db492121e23bee9c10b85e7acf420eba`
- Target repository/ref: `Idevance/dev-ai-om` / `main`（目标以 blob SHA 为准，不以可变分支名为准）
- Parent Task source snapshot: `Idevance/dev-ai-om/main@2353e0a4f00ad3391a14315d2c5cae781eb0f21e`
- Domain implementation snapshot: `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`
- Figma: `ai-pm`, page `385:3689`; accepted frames `385:3690`, `385:3722`, `385:3761`, `385:3800`
- Status: **REQUEST PREPARED — NOT DISPATCHED; independent review result pending**
- Authorization: DEV-TASK-120 permits preparation of an independent review request and central documentation only. This record does not authorize code/API/schema changes, CUT execution, PR operations, implementation Task creation or Figma edits.

## 1. Independence and exact-target rules

1. Reviewer must not be the candidate author or the coordinating session that produced D1. The reviewer must conduct a fresh, adversarial read of the exact target blob and independently inspect cited governing sources.
2. The reviewer must record their identity/role, tools and inspection method. If independence cannot be established, label the work `NOT INDEPENDENT`; do not report it as an independent PASS.
3. Review only the exact candidate blob above. If the target changes, stop and request a new review anchor or explicit re-anchoring; do not silently review a newer version.
4. Candidate-author self-checks, coordinator spot-checks, and the Figma visual acceptance are not substitutes for this review.
5. The reviewer may produce a review report only. No edits to the candidate, source repositories, service content, API, schema, tests, Figma, PRs or runtime state.

## 2. Governing sources to reload

Read the current content and record exact blob/commit revisions for each source. Preserve its authority/status classification; do not promote Draft/Proposed material into approved requirements.

1. `AGENTS.md` — repository contribution, documentation and review constraints.
2. `docs/认知/README.md`, `docs/认知/加载-策略.md`.
3. `docs/认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md` — `IV-COG-REWRITE-001`.
4. `protocol/CUT-PROTOCOL-BASELINE-V1.md` — `IVP-AI-PM-COGNITION-CUT-001`; verify its status and open wire-level TBDs.
5. `docs/认知/KB-V1-设计-基线.md`.
6. `docs/认知/PC-V1-服务-设计-候选-2026-12-17.md` — currently DRAFT unless current source proves a later accepted replacement.
7. `docs/认知/PROJC-数据-模型-与-治理-基线-V1.md`.
8. `docs/认知/产品-认知.md`, `docs/认知/项目-认知.md`, and `docs/认知/KB-PC-PROJC-使用-文档-V1.md` (check status).
9. `docs/治理/技术-决策-基线-登记册.md`, `docs/治理/功能-开发-工作流.md`, `docs/开发/任务/任务-模板.md`.
10. Parent Task DEV-TASK-120 and accepted Figma page/frames listed above.
11. Read-only source audit: `Idevance/congition` exact pinned commit `3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`, especially `README.md`, `AGENTS.md`, workspace manifests and `crates/cognition-fs`. Re-check current default-branch head; if it has drifted, record both the pinned evidence and current head, then assess whether the drift affects conclusions. Do not modify or run services.

## 3. Binding premises — verify against sources, do not reinterpret casually

- KB, PC and ProjC are three independent cognition authorities with distinct ownership, models, Git histories, decisions and lifecycles. No shared cognition object schema or fourth authority.
- PC is Product Cognition and Product-scoped. ProjC is Project Cognition and owns technical/project/repository facts. KB owns reusable Markdown Documents, their Tags and in-document provenance references.
- Canonical content is Markdown in each service's own Git repository; Git commit history is content-history authority. Search/index/graph/database projections are derived and non-authoritative.
- Cross-domain references do not transfer ownership or grant access. Each owner service must independently authorize and resolve its content.
- Frontend must not read Git repositories, service worktrees, databases or low-level file adapters directly.
- Every user-confirmed CUT is broadcast to KB, PC and ProjC; AI-PM/LLM must not pre-classify or filter target domains. Each domain independently accepts, discards or terminally fails.
- CUT confirmation does not replace PC/ProjC protected human decision/publication gates.
- CUT V1 is a Proposed behavioral baseline; transport, authentication, schema, digest serialization, reservation expiry, callbacks and conformance remain TBD unless an authoritative later decision is found.
- Cognition Explorer is a read-only consumer by architecture. No direct domain mutation API or Explorer controls for edit/delete/approve/publish/CUT confirm/dispatch.
- `cognition-fs` write/edit/diff/move/delete primitives, if present, are internal adapters only. They are not Explorer APIs. Domain Writer usage is constrained to authorized confirmed-CUT processing under service-owned rules.

## 4. Required adversarial review questions

### A. Authority separation and model boundaries

- A1. Does each KB/PC/ProjC responsibility in the candidate belong to the correct authority? Identify any leakage, duplication, or implied ownership transfer.
- A2. Does the candidate accidentally create a shared domain object model, shared lifecycle, global version/history, global conflict resolver, or cross-domain transaction?
- A3. Are PC Product scope and ProjC Project/Repository scope consistently distinguished? Are PC references to ProjC objects resolved by ProjC rather than copied/redefined by PC?
- A4. Is KB correctly limited to Documents/Tags/navigation and in-document provenance rather than independent Source/Evidence/Revision objects?

### B. Read-only architecture and CUT boundary

- B1. Is read-only enforced at the architecture/API boundary, not merely by hiding UI controls?
- B2. Does the candidate clearly prohibit frontend Git/worktree/database/cognition-fs access and avoid wrapping low-level write primitives as frontend APIs?
- B3. Does the CUT description preserve user confirmation, immutable candidate dispatch to all three domains, independent service decisions, and protected PC/ProjC decision/publication gates?
- B4. Does it avoid inventing CUT wire behavior or implying that CUT confirmation is formal domain acceptance/publication?

### C. Authorization, tenant isolation and cross-domain references

- C1. Are Tenant/Team, PC Product scope, ProjC Project/Repository scope and KB service authorization expressed without assuming a common ACL?
- C2. Is it explicit that relationships/references are not authorization? Can cached/search/graph/Overview data bypass a source service's denial?
- C3. Are machine identities, human authorization context, and authorization propagation correctly left to service contracts where not yet designed?
- C4. Are partial failures and unresolved references represented without leaking data from another domain?

### D. Overview composition and consistency

- D1. Does Overview remain a composition of independently authorized domain results rather than a new global authority?
- D2. Is the choice of AI-PM BFF/application aggregation versus controlled client fan-out appropriately left open pending evidence?
- D3. Are no cross-service atomic snapshot, global freshness SLA, unified revision or global “latest update” guarantees implied?
- D4. Are partial availability, source provenance, derived summaries and freshness limitations honestly represented?

### E. Logical capability sufficiency and over-design

- E1. Are the minimum read capabilities sufficient to support all four accepted Figma frames without prematurely specifying wire-level routes/DTOs/fields?
- E2. Does each proposed capability have a clear source owner and user-visible purpose?
- E3. Is anything redundant, speculative, over-generalized, or more complex than V1 requires?
- E4. Are pagination/search/graph/navigation descriptions logical capabilities rather than accidental API commitments?

### F. Source evidence and implementation reality

- F1. Independently verify the cognition repository's actual code and distinguish `cognition-fs` primitives from service-level KB/PC/ProjC read APIs.
- F2. Check that current implementation statuses are supported by exact source evidence; flag any stale baseline, false certainty or unsupported “not implemented” assertion.
- F3. Verify the PC DRAFT status, ProjC Markdown/Git authority migration gap, KB API absence and CUT wire-level TBDs against current governing documents.
- F4. Distinguish accepted Figma visual design, logical design candidate, proposed protocol behavior and implemented code.

### G. Traceability, open decisions and readiness

- G1. Does each of the four Figma frames map to source-owned read responsibilities and clearly identify illustrative data?
- G2. Are all blocking prerequisites and open decisions recorded with owners/evidence needed to resolve them?
- G3. Does the candidate avoid presenting unresolved decisions as settled and avoid authorizing API freeze or implementation?
- G4. Are citations, relative links, paths, source revisions and status labels accurate and internally consistent?

## 5. Required output

Produce a durable report with:

1. Exact target blob SHA and source snapshot revisions.
2. Reviewer identity/independence declaration and inspection method.
3. A1–G4 disposition matrix: PASS / PARTIAL / FAIL / NOT VERIFIED, with evidence and exact source locations.
4. Findings with unique IDs, severity and evidence:
   - P1: invalidates the logical boundary or creates a critical authority/security bypass.
   - P2: must be resolved before Owner can accept the candidate as a V1 logical design baseline.
   - P3: non-blocking clarity, traceability or future follow-up.
5. Verdict: `PASS`, `PASS WITH CONDITIONS`, or `CHANGES_REQUIRED`. Explain conditions and residual risks.
6. Explicit statement whether any finding changes the architecture premises or merely requires bounded wording/traceability correction.
7. Explicit statement that review verdict is advisory evidence only: it is not Owner acceptance, API freeze, implementation authorization, CUT authorization or release approval.

If a claim cannot be verified, mark it `NOT VERIFIED` and state what evidence is missing. Do not fill gaps by inference.

## 6. Review scope and prohibitions

- Read-only inspection only.
- No candidate or source file modifications; no commits, pushes, PR creation/update/approval/merge.
- No code/API/DTO/schema/migration/test implementation.
- No Figma edits.
- No KB/PC/ProjC authoritative-content writes.
- No CUT creation, confirmation, dispatch, consumption or service write operations.
- No deployment, release, production/shared database access or destructive operation.
- Do not create or activate implementation Tasks.
- Stop and report if a required conclusion would need a new Owner decision or any prohibited action.

## 7. Handoff and next gate

The review report should be returned to the coordinating Owner workflow and linked from the DEV-TASK-120 record and review index. Do not modify the candidate in response to findings. The coordinating workflow will classify findings, prepare bounded remediation if needed, and request Owner disposition.

After review:
1. Record the review result and exact target blob.
2. If CHANGES_REQUIRED or conditions require changes, keep the candidate DRAFT and prepare a separately bounded remediation proposal; do not self-close findings.
3. If PASS/PASS WITH CONDITIONS, present the report and residual conditions to the Owner.
4. Only after explicit Owner acceptance may the next design/task decomposition be proposed. Implementation remains separately unauthorized until an explicit Owner decision.

---

## Erratum — Figma status wording (2026-12-22)

This addendum preserves the original request as a historical record and corrects the interpretation of its Figma metadata and shorthand references.

- The four node IDs `385:3690`, `385:3722`, `385:3761`, and `385:3800` identify the four Cognition Explorer design frames inspected during author-side visual self-check.
- The word `accepted` in the original metadata line (“accepted frames”), and the phrases “Figma visual acceptance”, “accepted Figma page/frames”, “accepted Figma frames”, and “accepted Figma visual design” in the original request, were inaccurate shorthand. They must be read as **Figma design frames / visual self-check artifacts only**.
- No Owner formal design acceptance is evidenced by those frame IDs or by the original request. The current status is **Owner design acceptance pending**.
- The original DEV-REVIEW-078 review verdict concerns the logical read-contract candidate only. It is not Owner acceptance of the Figma design, not API freeze and not implementation authorization.

This erratum does not alter the original review target or the historical review scope. For any apparent conflict, this erratum and the current DEV-TASK-120 status govern.
