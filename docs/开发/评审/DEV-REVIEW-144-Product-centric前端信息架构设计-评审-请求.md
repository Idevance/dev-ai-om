# DEV-REVIEW-144 — Product-centric 前端信息架构设计候选独立评审请求

- Review ID: `DEV-REVIEW-144`（**改号处置见下行**）
- Parent Task: [DEV-TASK-139](../任务/DEV-TASK-139-Product-centric前端信息架构与人机协作入口设计.md)
- Review Type: **Independent Product / Information Architecture / Cross-Repository Contract Review**
- Status: **Completed — PASS WITH CONDITIONS（2026-12-24；独立评审报告：[DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24](DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)——0 BLOCKER / 0 MAJOR / 4 MINOR / 4 NOTE；V0.2 修订条件与开放 Owner 决策见报告 §6/§7/§9）；V0.2 定向复核：NEEDS REVISION（2026-12-24；MINOR-2/3 闭环，MINOR-1 §11 单句陈旧未闭环，见报告 §11）**
- **编号处置（2026-12-24，控制会话；MINOR-4 结案）**：本评审原编号 `DEV-REVIEW-139`，与同日 PC V1 服务实现评审（DEV-TASK-136 线，`DEV-REVIEW-139-PC-服务实现-独立评审-请求-2026-12-24.md`）撞号——两个会话同日各自启用了同一 ID。为消除双义：**本线（Product-centric IA）改号为 `DEV-REVIEW-144`**（142/143 已被占用或保留），DEV-TASK-136 线保留 `DEV-REVIEW-139`。git 历史提交信息中的 `DEV-REVIEW-139` 字样按父任务区分：DEV-TASK-136 = PC 服务实现评审；DEV-TASK-139 = 本线（现 DEV-REVIEW-144）。
- Candidate: [Product-centric 前端信息架构设计候选 V0.1](../../设计/Product-centric前端信息架构-设计候选-V0.1.md)
- Candidate source branch: `docs/dev-task-139-product-centric-frontend-ia`
- Review scope: design candidate and its cited frontend/backend source evidence; no implementation review is implied. Scope includes candidate §13 Owner direction input (2026-12-24; global permission-driven visibility + two primary participation modes Goal-chat / Harness-intervention response) — the reviewer must check candidate conclusions against it per §12, without treating §13 itself as an approved decision.

## 1. Review objective

Independently assess whether the Product-centric information architecture accurately reflects current Idevance domain boundaries and existing capabilities, and whether it can serve as a safe, minimal design baseline for later Figma supplementation and frontend implementation planning.

The reviewer must be independent of the candidate author and use a fresh review session. Re-read the exact candidate and verify material claims against the referenced source blobs/current source as appropriate.

## 2. Required review questions

1. **Product / WorkPackage / Project / Task semantics**
   - Does the candidate correctly record Owner-confirmed Product ownership of WorkPackage and cross-Project Task membership?
   - Does it distinguish Product–Project association, Task `project_id`, Product–Task `task_product`, and WorkPackage–Task primary assignment?
   - Does it accurately describe the existing Project-scoped persistence implementation as historical/current implementation rather than target domain truth?
   - Does Product Execution avoid including every Task from every associated Project?

2. **Authorization**
   - Does the candidate follow IV-ACCESS-001 exactly?
   - Does it avoid conflating Product membership with owning-Team membership?
   - Does it avoid introducing an additional Project membership / Project ACL gate for Product-context access?
   - Is the Product Task read endpoint's current Team-member predicate correctly surfaced as a contract/authorization discrepancy requiring reconciliation?

3. **Goal-chat / CUT boundary**
   - Does the Product context default OwnerScope to Product without changing an existing Goal-chat's immutable OwnerScope?
   - Are Goal-chat completion, Candidate Handoff, Receipt, CUT and formal Task authority boundaries preserved?

4. **Harness Inbox / Execution**
   - Does the candidate correctly distinguish machine readiness/installation from execution-time human intervention?
   - Does it avoid presenting Project-scoped waiting/Run endpoints as Product-wide?
   - Are response, continuation and approval operations grounded in existing contracts?
   - Are Task, Run, Agent, Delivery, Review and human acceptance states kept distinct?

5. **Resources**
   - Does the candidate distinguish KB/PC/ProjC catalog, service, provider read contract and runtime availability?
   - Are unavailable, not configured, no access, empty and error states separated?

6. **WorkPackage dependency**
   - Does the IA correctly depend on DEV-TASK-140 for Product-owned WorkPackage persistence, authorization and compatibility design?
   - Does it avoid implying that cross-Project WorkPackage support is already implemented?

7. **Migration and Figma scope**
   - Does the candidate preserve current Project workflows and deep links?
   - Does it avoid changing existing Goal-chat Figma frames?
   - Is the proposed Product navigation coherent and minimal?

## 3. Required reviewer output

- Verdict: PASS / PASS WITH CONDITIONS / CHANGES REQUIRED.
- Findings classified BLOCKER / MAJOR / MINOR / NOTE, each with exact section and evidence.
- Explicit confirmation of source claims that were independently verified.
- Explicit list of Owner decisions still required; reviewer must not decide them on Owner's behalf.
- Check that no implementation/API/protocol change is accidentally authorized by the design.
- If changes are required, provide actionable corrections and perform a targeted re-review after remediation.

## 4. Non-goals

- No source code changes.
- No Figma edits.
- No API, DDL, protocol or authorization policy changes.
- No implementation-task activation, merge, release or deployment authorization.

