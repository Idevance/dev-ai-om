# Task Execution Handoff — DEV-TASK-174

> **修订轮 6 历史状态标注（2026-12-27）**：本文件为原轮派发任务书（历史记录），不重写原文。其中 React Frontend 方向、PR #7/DEV-TASK-165/167 相关表述已被 DEV-决策-031/032 supersede；当前 HCI-01 唯一规划前端方向为 Vue 3 `Idevance/ai-pm-frontend`（DEV-032 D32-3），U-5/U-6 已由 DEV-032 D32-1/D32-2 裁决。历史记录不得作为 Vue 3 实现依赖或能力证据。

## 1. Task identity and authority

- Task ID / title: DEV-TASK-174 — HCI-01 V0.4 实现就绪设计：物理模型、API 与 UI 契约收敛
- Task contract: https://github.com/Idevance/dev-ai-om/blob/main/docs/%E5%BC%80%E5%8F%91/%E4%BB%BB%E5%8A%A1/DEV-TASK-174-HCI-01-V0.4%E5%AE%9E%E7%8E%B0%E5%B0%B1%E7%BB%AA%E8%AE%BE%E8%AE%A1-%E7%89%A9%E7%90%86%E6%A8%A1%E5%9E%8BAPI%E4%B8%8EUI%E5%A5%91%E7%BA%A6.md
- Governance Issue: https://github.com/Idevance/dev-ai-om/issues/66
- Task type: SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION
- Current Task status: Ready
- Authorization: Authorized — read-only source audit, technical design and documentation candidates only
- Authorization source/date: Owner instruction on 2026-12-27: “给出提示词，执行就可以” and “我认为你应该按照 dev-ai-om 的规范派发任务”
- Authorized scope: execute only DEV-TASK-174 §2 and §9. This is a design-only prerequisite; no implementation is authorized.
- Goal: DEV-GOAL-001
- Coordinator / integration owner: Project Control Session
- Executor / Agent instance: Owner-selected execution client; not assigned yet. Do not assume an Agent identity or version.
- Dependencies: accepted HCI-01 V0.4; ai-pm DEV-TASK-168 backend merged; DEV-TASK-165 architecture design and DEV-TASK-167 React app shell are active/in progress as detailed in the Task contract.

## 2. Intended outcome

Produce a complete, source-grounded implementation-readiness design package that converts accepted HCI-01 V0.4 semantics into:
1. a concrete backend physical data model and migration strategy;
2. a precise provider-owned HTTP/API contract and a proposed IVP-AI-PM-HTTP-001 delta;
3. revised UI / message-visibility / Execution / Output specification candidates consistent with V0.4;
4. a traceability matrix from V0.4 decisions/invariants/acceptance scenarios to model, API, UI and future tests;
5. separate, independently dispatchable Backend and React Frontend implementation Task proposals with pinned baselines and acceptance criteria.

Do not implement any of these proposals in this Task.

## 3. Mandatory context packet

Read the complete DEV-TASK-174 contract first. Then load and cite the exact revisions of:

- HCI-01 V0.4 accepted semantic candidate: blob c7a42492b93a0b3c5539c52626ba736a57320341 at commit a9b115f94452170d81f761425f79fe93c5af2228.
- Current V0.4 document blob 331f752224e0f5ac849b6ea21ef606473287f8d4 at commit 35cc5316517ffb7e487131a94d96d94a15c88118; this is a post-acceptance status/checklist-only update. Owner Decision Record blob cce8a78c94b18f0c20174a2ff8044e0a46aa8b20 at commit e3f1b8f4727a02f97f5ffd33482a841a7beef812.
- DEV-TASK-173 Issue #63 and PR #65. PR #65 is OPEN / Draft / unmerged; Owner acceptance is design-only.
- HCI-01 UI interaction spec V1.0, Goal-chat development acceptance V1.0, message-visibility contract, domain-model / implementation-preparation docs, Execution and Output supplements. V0.4 §15 explicitly requires relevant existing specifications to be reconciled in a follow-up design task.
- DEV-TASK-168 final record and ai-pm PR #87 merge. Preserve member collaboration, OwnerScope, execution fencing/lease/generation, budget, cancellation/retry, audit and unique final reply unless an explicit V0.4 rule requires a change.
- DEV-TASK-165 and DEV-TASK-167, including current React architecture/app-shell states and PR #7.
- dev-ai-om root AGENTS.md, cognition loading policy, KB / PC / ProjC indexes, task template/status model, DEV-PLAN-009 and active Project Control Session handoff template.
- TB-006 / TB-016, protocol README/catalog and exact IVP-AI-PM-HTTP-001.
- Shared capability catalog: Idevance/pc-platform main@5c623372496fa97e7eebe88aea4297ef202d4ab3; INDEX blob 8d6ef6873d8b96ede10f8f0db4cc0ea6e814e247. Inspect the full catalog and record actual reuse / N/A decisions. Relevant known entries: cap-90d6c534 (protocol-first, mandatory); cap-9f21a3d5 (idevance_http_client, mandatory when applicable); cap-2e84b7c1 (idevance_file_sdk, mandatory when applicable); cap-b5a3f2c7 (service JWT, mandatory when applicable); PostgreSQL and vditor are optional, not mandatory.

Mandatory cognition domains:
- KB: read its index and relevant entries; if no applicable HCI-01 knowledge is found, record the exact search and N/A reason.
- PC: read Product Cognition index and relevant product entries; do not confuse PC with ProjC.
- ProjC: read Project Cognition index and relevant project/repository entries.
Never claim an index or source was inspected unless you actually read it. Distinguish facts, Owner decisions, proposals, assumptions and unknowns.

## 4. Exact starting baseline

Verify all of these at task start; do not assume the following values remain current:

- dev-ai-om main at handoff preparation: bb81434ad5b7c61b2844c1ce0031cb055464f837. Task contract / issue are authoritative for this dispatch.
- Accepted design PR #65: OPEN / Draft / unmerged, head e3f1b8f4727a02f97f5ffd33482a841a7beef812.
- Backend source: Idevance/ai-pm master@05cbe10f7d5f5ba563361345653bb682d8cdc5db. DEV-TASK-168 PR #87 merged; CI run 52017888341 passed 8/8 checks.
- React source: Idevance/frontend main@1943af3de255cc8d052484d6cfa2ec4a38880a7e (README-only at baseline). DEV-TASK-167 PR #7 OPEN / Draft at 68ee9f13d7ab2f05ce59e9adb5e60d446f71f140; CI runs 52026732751 and 52026726757 passed; PR not merged.
- HTTP protocol: IVP-AI-PM-HTTP-001 at dev-ai-om main blob 8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c; §8 includes DEV-TASK-168 REST delta; route-level canonicalization gaps remain.
- AI-PM PR #82 is an open legacy stacked branch, not the master baseline. Inspect exact current head/base and report its relevance; do not use it as the baseline or modify it.
- DEV-TASK-165 is In Progress / authorized for architecture design only. DEV-TASK-167 is Phase 1 app shell; PR #7 is Draft and unmerged.

If any baseline materially differs, stop and report the exact delta to the coordinator before continuing.

## 5. Verification baseline

This is a DESIGN task. Do not run implementation migrations or modify any source.

- Inspect the existing Goal-chat test suites and record exact commands, fixtures, current coverage and known gaps for the future implementation Tasks.
- Record ai-pm master CI run 52017888341 as the last known green baseline (8/8 checks); it does not validate the proposed V0.4 design.
- Record React PR #7 CI runs 52026732751 / 52026726757 as green Draft-branch evidence; they do not mean PR #7 is merged or Owner-accepted.
- Map all V0.4 acceptance scenarios AC-01…AC-32, invariants I-01…I-28 and decisions OQ-01…OQ-11 to future DB/API/UI tests.
- Coverage must explicitly include normal paths, invalid requests, state transitions, stale/concurrent updates, human-vs-AI authorization, OwnerScope/tenant isolation, async reply routing, Output owner/provenance, integration contracts and migration safety.
- Build/release/runtime/deployment checks are N/A for this Task because no implementation or deployment is authorized; state that reason.

## 6. Scope

### In scope
- Read-only source audit of ai-pm and frontend repositories and their relevant PRs/tests/CI.
- Reconcile existing HCI-01 design/interaction/visibility/Execution/Output specifications with accepted V0.4; preserve prior versions.
- Design exact physical schema, constraints, indexes, transactions, concurrency, authorization and migration strategy.
- Design exact HTTP routes, DTOs, errors, authorization, idempotency and concurrency semantics.
- Produce an exact proposed IVP-AI-PM-HTTP-001 delta; the central protocol file itself is maintained by the Project Control Session.
- Produce React UI specification candidates aligned with V0.4 and identify DEV-TASK-165/167 dependencies.
- Produce full OQ/I/AC traceability and Backend / React Frontend implementation Task proposals.
- No independent review is required. The Project Control Session will directly review the candidate and evidence.

### Explicit non-goals
- No code, SQL, Migration, API, DTO, tests, dependency, configuration or workflow changes in ai-pm, frontend, ai-pm-frontend or other implementation repositories.
- No edits to V0.4, ODR, V0.1/V0.2/V0.3 history, central protocol files, Task definitions, governance indexes or status board.
- No implementation branches/PRs, no merge, release, deployment or production/shared database access.
- Do not create or activate implementation Tasks.
- Do not change product semantics or invent decisions absent from V0.4 / Owner decisions.

### Allowed write boundary
- Write durable artifacts only under `Idevance/dev-ai-om/result/DEV-TASK-174/**`.
- Create `README.md` as the artifact index and include provenance, exact commits, verification state and links.
- If direct write access is unavailable, return the complete artifacts to the coordinator; do not write elsewhere.
- Do not change the DEV-TASK-174 contract or update Task status/acceptance.

## 7. Required execution plan

1. Verify Task authorization, current source baselines, repository instructions, worktree and PR states.
2. Load the mandatory KB / PC / ProjC context and shared-capability catalog; record exact revisions and applicability.
3. Audit the current ai-pm Goal-chat backend and React frontend sources; identify implemented behavior vs branch-only proposals vs unknowns.
4. Build a V0.4-to-existing-document conflict matrix; do not resolve product ambiguity by inference.
5. Produce the physical model, migration strategy and HTTP contract candidates.
6. Produce the UI / message visibility / Execution / Output specification candidates required by V0.4 §15.
7. Build the OQ/I/AC traceability matrix and future implementation Task decomposition.
8. Review the final artifact set for internal consistency, exact citations, scope compliance and no source-code modifications.
9. Return the complete execution report to the Project Control Session. Do not mark this Task Completed.

## 8. Acceptance criteria

- Exact source heads, PR states, test inventory and CI evidence are recorded.
- All V0.4 semantics are preserved, including independent GoalDiscussion / SubjectDiscussion, exclusive Message ownership, explicit references, independent direction/conclusion pointers, restore/select separation, non-cascading abolishment, user-only confirmation and GoalChat Output ownership.
- All legacy document conflicts are explicitly resolved in new candidates or marked superseded; historical versions remain unchanged.
- Physical schema and API contracts are detailed enough for implementation without guessing.
- IVP-AI-PM-HTTP-001 delta is exact and correctly labeled as a proposal until accepted.
- React UI specification is aligned with V0.4 and dependencies on DEV-TASK-165/167 are explicit.
- OQ-01…OQ-11, I-01…I-28 and AC-01…AC-32 have complete traceability; every N/A has a reason.
- Backend and React Frontend implementation Task proposals are independently dispatchable and contain their own baselines and acceptance criteria.
- No implementation repository files or central governance/protocol files were modified.
- All unresolved product/architecture/security decisions are listed for Owner; no hidden assumptions.

## 9. Authorization boundary and stop conditions

Stop and contact the Owner / Project Control Session if:
- the source baseline differs materially from the pinned baseline;
- V0.4 conflicts with another accepted Owner decision or a required product behavior is undefined;
- an API/security/protocol decision changes observable behavior beyond V0.4;
- a required source, permission or capability is unavailable;
- any action would exceed the result-directory write boundary.

No implementation, merge, deployment, release or production/shared database authority is granted by this handoff.

## 10. Required execution report

Return:
1. Task ID and actual executor / model / version / session identifier (if known).
2. Exact source baselines actually inspected and any drift from §4.
3. KB / PC / ProjC sources actually read, revisions, relevant findings and N/A explanations.
4. Shared capability entries actually inspected and reuse / non-reuse decisions.
5. Source audit findings with file paths, symbols and exact commits.
6. Deliverable artifact paths and checksums / commit SHAs.
7. OQ/I/AC traceability completeness and all unresolved decisions.
8. Test/CI evidence inspected; commands not run and why.
9. Confirmation of no out-of-scope writes, migrations, branches, PRs, merges or deployments.
10. Risks, limitations, failures and recommended next gate.

Return the report to the coordinating Project Control Session. Do not self-approve or mark Completed.