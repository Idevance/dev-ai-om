# DEV-TASK-174 — HCI-01 V0.4 实现就绪设计：物理模型、API 与 UI 契约收敛

- Task ID: `DEV-TASK-174`
- Goal: `DEV-GOAL-001`
- Type: **SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION**
- Status: **Ready**
- Authorization: **Authorized — read-only source audit, technical design and documentation candidates only**
- Last Updated: `2026-12-27`
- Owner: Idevance Project Owner
- Coordinator: Project Control Session
- Execution Links: [Governance Issue #66](https://github.com/Idevance/dev-ai-om/issues/66); [Result archive](../../../result/DEV-TASK-174/README.md); [Dispatch handoff](../../../result/DEV-TASK-174/DISPATCH-PROMPT.md); no external Assignment, branch or implementation PR yet
- Result Directory: `result/DEV-TASK-174/` — create/populate when durable execution artifacts are produced
- Related Tasks / Decisions / Protocols:
  - [DEV-TASK-173 / Issue #63](https://github.com/Idevance/dev-ai-om/issues/63) — HCI-01 V0.4 design acceptance
  - [DEV-TASK-168 / Issue #57](https://github.com/Idevance/dev-ai-om/issues/57) — Goal-chat multi-LLM backend implementation
  - DEV-TASK-165 — React frontend architecture design (In Progress)
  - DEV-TASK-167 — React frontend Phase 1 app shell (PR #7, Draft)
  - `IVP-AI-PM-HTTP-001` — AI-PM Backend HTTP API and Frontend Consumer Contract
  - DEV-PLAN-009 — active manual Project Control Session operating protocol
  - TB-006 — protocol-first; TB-016 — shared-capability discovery
- Source baseline:
  - `Idevance/dev-ai-om/main@954ad8995706139ffbe157327af5e537f2bc9060`
  - Accepted HCI-01 V0.4 semantic candidate: `a9b115f94452170d81f761425f79fe93c5af2228`, document blob `c7a42492b93a0b3c5539c52626ba736a57320341`
  - Post-acceptance status/checklist-only update: `35cc5316517ffb7e487131a94d96d94a15c88118`, current document blob `331f752224e0f5ac849b6ea21ef606473287f8d4`; the Owner acceptance remains pinned to the preceding semantic candidate
  - Owner Decision Record: commit `e3f1b8f4727a02f97f5ffd33482a841a7beef812`, blob `cce8a78c94b18f0c20174a2ff8044e0a46aa8b20`
  - V0.4 PR #65: OPEN / Draft / unmerged, head `e3f1b8f4727a02f97f5ffd33482a841a7beef812`
  - Backend: `Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`; DEV-TASK-168 PR #87 merged; CI run `52017888341` passed 8/8 checks
  - React: `Idevance/frontend/main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`; DEV-TASK-167 PR #7 OPEN / Draft at `68ee9f13d7ab2f05ce59e9adb5e60d446f71f140`; CI runs `52026732751` and `52026726757` passed; not merged
  - HTTP protocol: `protocol/IVP-AI-PM-HTTP-001.md` at dev-ai-om main blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`

## 1. Objective

将 Owner 已接受的 HCI-01 V0.4 领域语义转化为可直接派发后续实现任务的完整技术契约。完成后端物理模型、Migration 策略与 HTTP API 设计，并协调 UI、消息可见性、Execution / Output 等既有规范，使后续 Backend 与 React Frontend 实现不需要自行猜测产品语义或关键技术契约。

**本 Task 是实现前置设计任务，不是代码实现任务。**

## 2. Scope

### 2.1 认知加载与来源核验

1. 按认知加载策略读取 KB、PC、ProjC 索引及相关条目；对无直接适用来源的领域明确记录 N/A 及检索依据，不得仅凭记忆推断。
2. 阅读 dev-ai-om 根 `AGENTS.md`、任务模板、Task 状态模型、DEV-PLAN-009、认知加载策略、TB-006/TB-016、`protocol/README.md`、`protocol/catalog/README.md` 与本 Task 涉及的精确协议。
3. 按 TB-016 检查共享能力目录：`Idevance/pc-platform/main@5c623372496fa97e7eebe88aea4297ef202d4ab3`。已知相关条目包括：
   - `cap-90d6c534`：跨程序通信协议优先（mandatory / available）。
   - `cap-9f21a3d5`：Rust 出站 HTTP 共享传输 `idevance_http_client`（mandatory / available，适用时）。
   - `cap-2e84b7c1`：文件传输客户端 `idevance_file_sdk`（mandatory / available，适用时）。
   - `cap-b5a3f2c7`：服务间认证（mandatory / available，适用时）。
   - PostgreSQL（`cap-a9c0e713`）与 Markdown 呈现（`cap-6d5f41aa`）为 optional / available，不得擅自升级为强制。
   记录本任务实际命中的条目、复用建议及不适用理由。
4. 读取并核对 HCI-01 V0.4、V0.4 ODR、V0.1/V0.2/V0.3 历史候选及相关 HCI-01 设计、验收、UI、消息可见性、Execution、Output 文档。
5. 读取 DEV-TASK-168 的最终实现记录、PR #87 合并事实、残余项和相关测试；读取 DEV-TASK-165/167 的现状与依赖。
6. 记录所有来源的精确 revision、状态和证据；区分 Owner 已决定语义、技术事实、设计提案、假设和未知项。

### 2.2 源码与验证基线审计（只读）

1. 对 `Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db` 做 Goal-chat 定向源码审计：领域对象、数据库 schema / migrations、Repository、Application Service、REST routes / DTO、OwnerScope / 身份授权、Execution / worker、Context Manifest、Output、审计和相关测试。
2. 刷新相关分支与 PR 状态。PR #82 所在的旧栈式分支不得被误认为当前 master 基线；记录其差异和是否仍有未合并行为，不以其作为本 Task 的实现基线。
3. 对 `Idevance/frontend` 的 main 与 PR #7 做只读审计，记录现有 React app shell、路由、API client、状态管理、测试和仓库护栏。PR #7 未合并，不得把其代码描述为 main 已实现能力。
4. 对每项既有能力标记 Implemented / Partially Implemented / Designed / Proposed / Unknown，并给出源码、测试或 CI 证据。
5. 记录 DEV-TASK-168 T4-b 等已明确延期残余；不得将其静默标记为已完成。仅当某残余与本设计直接相关时，提出纳入后续实现 Task 的建议。

### 2.3 既有规范与 V0.4 的一致性修订

以 Owner accepted V0.4 为产品语义权威，逐项检查并形成新版本候选或明确的 superseded 标记；不得覆盖历史版本：

- HCI-01 UI 交互规范 V1.0；
- 消息追加与 Subject 可见性契约；
- 独立领域模型 / 实现准备设计及开发交付要求中仍有效的部分；
- Execution、Context Manifest、Discussion Output 归属与生命周期补遗；
- 其他被 V0.4 §15 明确指出需要统一的权威文档。

至少保证以下冲突得到明确处置：

- 不再使用 Root Subject 作为 Goal 级讨论锚点。
- 不再以共享 MainConversation + SubjectId / ForkMessageId 模拟 Discussion 隔离。
- GoalChat 一对一拥有 GoalDiscussion；Subject 一对一拥有 SubjectDiscussion；Message 恰属于一个 Discussion。
- 新 Subject 不自动继承 GoalDiscussion 或父 SubjectDiscussion 历史；跨 Discussion 内容只能经显式引用，并保留来源身份，不复制或转移消息所有权。
- 恢复分支不创建新 Subject / Discussion，不隐式改变当前方向或最终结论。
- 当前方向与最终结论是两个独立持久化维度；只指向同一 GoalChat 内 active 的直接子分支。
- 废除仅由用户在二次确认后执行；queued/running Execution 时拒绝且不自动取消；只清除直接父 Subject 指向被废除目标的指针，不自动替代、不级联。
- Subject / Discussion 来源只表示 provenance；Output 权威 owner 始终是 GoalChat。
- GoalDiscussion 不设置 member_team；不得引入 GoalDiscussion 层级的团队权限继承。
- 正式 Goal / Subject 名称由用户控制；AI 建议不得未经确认直接变为正式名称。

### 2.4 后端物理模型与事务契约候选

形成足以让后端实现者直接实施而不猜测的物理设计，至少覆盖：

- GoalChat、GoalDiscussion、Subject、SubjectDiscussion、Message、Execution、Context Manifest / explicit context reference、Output 的身份、所有权和关系。
- 表/列/类型、主外键、唯一约束、检查约束、索引、排序与分页所需字段。
- GoalDiscussion / SubjectDiscussion 的一对一约束及 Message 恰属于一个 Discussion 的数据库级保证。
- 当前方向与最终结论的独立指针、同 GoalChat 直接子级 active 校验，以及并发更新/废除竞争的事务策略。
- Subject abolished 与 SubjectDiscussion archived 的分离；废除与 queued/running Execution 的原子守卫。
- 废除时直接父 Subject 的指针清理、历史保留与 Output owner/provenance 不变。
- 用户确认、AI/Worker 身份区分、OwnerScope、tenant isolation、审计和拒绝路径。
- 与 DEV-TASK-168 成员协作、claim/lease/fencing/generation、预算、取消、重试和唯一最终回复的兼容边界。
- Migration / schema 重建策略。V0.4 已声明无历史数据迁移需求；仍须核对当前工程生命周期策略、迁移现状和非 Goal-chat 表的影响，不得自行删除无关数据或修改无关领域。

### 2.5 HTTP API 与跨仓库协议候选

形成精确、可测试的 provider-owned HTTP 契约，至少覆盖：

- 路由、方法、路径参数、请求/响应 DTO、分页/排序、错误码和错误信封。
- Discussion 读取/写入、消息引用、Subject 派生、当前方向、最终结论、恢复、废除、正式命名确认等操作。
- 每个写操作的调用者身份、OwnerScope 授权、用户确认事实、AI/Worker 拒绝规则。
- 幂等键、并发冲突、状态前置条件、事务边界和错误响应。
- Execution 源 Discussion 固定、异步回复回写原 Discussion，以及 Context Manifest 的审计语义。
- Output owner 与 provenance 的读取/写入约束。
- 兼容 DEV-TASK-168 已合并的成员协作 REST 面；区分本 Task 新增/变更与既有端点。
- 为 `IVP-AI-PM-HTTP-001` 提供逐条精确增量提案。该协议的中央文件由 Project Control Session 按 dev-ai-om 规则维护；执行者不得自行改写中央协议文件或将 Draft 描述为 Approved。

### 2.6 React UI 契约与实现边界

1. 形成与 V0.4 一致的 UI 交互规范新版本候选，保留 V1.0 历史版本。
2. 处理 GoalDiscussion / SubjectDiscussion 的导航、独立消息历史、显式引用、分支浏览、当前方向、最终结论、恢复、废除二次确认和正式命名确认。
3. UI 不得把恢复隐式呈现为选择；不得让 AI / 自动化直接执行用户专属操作。
4. 读取 DEV-TASK-165 当前架构候选与 DEV-TASK-167 PR #7，明确 React API client、路由、状态、测试与仓库护栏依赖；不在本 Task 内替代 DEV-TASK-165 作技术选型裁决。
5. 明确前端实现的阻塞依赖与可并行部分；后续实现必须以被接受的 UI / API 契约为准。

### 2.7 后续实现任务拆分

提出独立的 Backend 与 React Frontend 实现 Task 切分，明确：

- 每个 Task 的独立目标、仓库、精确基线、文件/模块边界。
- Backend API contract 与 Frontend consumer contract 的先后依赖。
- DEV-TASK-165 架构设计、DEV-TASK-167 app shell PR #7 的依赖处置。
- 每个 Task 的验收矩阵、测试命令、CI 门禁、风险、回滚与禁止事项。
- 不创建或激活实现 Task；仅提交拆分建议，待本 Task 设计验收后由 Owner 决定。

## 3. Non-goals

- 不修改 `Idevance/ai-pm`、`Idevance/frontend`、`Idevance/ai-pm-frontend` 或其他实现仓库的源码、Migration、API、DTO、测试、配置、依赖或工作流。
- 不执行数据库迁移，不访问或修改生产/共享数据库。
- 不创建实现分支或实现 PR；不合并、不发布、不部署。
- 不修改或覆盖 HCI-01 V0.4、Owner Decision Record、V0.1/V0.2/V0.3 历史候选。
- 不直接修改 dev-ai-om 中央 `protocol/`、`docs/设计/`、Task 定义或治理文件；先在 Result Directory 交付候选/提案，由 Project Control Session 审阅并整合。
- 不改变任何已接受产品语义，不引入新的自动选择、自动恢复、自动废除、级联或历史继承规则。
- 不要求独立评审；由 Project Control Session 直接评审。Owner 对正式产品/架构/协议决策及最终设计验收保留权威。

## 4. Inputs and constraints

### 4.1 HCI-01 产品语义权威

- [HCI-01 V0.4](https://github.com/Idevance/dev-ai-om/blob/docs/dev-task-173-minor-remediation/docs/%E8%AE%BE%E8%AE%A1/HCI-01-Goal-chat-Discussion-%E9%A2%86%E5%9F%9F%E6%A8%A1%E5%9E%8B%E4%B8%8E%E4%BA%A4%E4%BA%92%E5%8D%8F%E8%B0%83%E8%AE%BE%E8%AE%A1-V0.4.md) — accepted semantic candidate blob `c7a42492...`; current live blob `331f7522...` differs only by post-acceptance status/checklist update.
- [Owner Decision Record](https://github.com/Idevance/dev-ai-om/blob/docs/dev-task-173-minor-remediation/result/DEV-TASK-173/OWNER-DECISION-RECORD.md) — OQ-07…OQ-11 and Owner Design Acceptance.
- DEV-TASK-173 Issue #63 and PR #65 — exact acceptance record and candidate history.
- [UI interaction spec V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md).
- [Output ownership/lifecycle supplement V0.1](../../设计/HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md).
- [Goal-chat development delivery / acceptance V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md).
- Other message-visibility, domain-model, Execution and Output sources discovered from the HCI-01 design index.

### 4.2 Engineering / protocol / cognition

- `Idevance/dev-ai-om/main@954ad8995706139ffbe157327af5e537f2bc9060`: root `AGENTS.md`, task template/register/status board, DEV-PLAN-009, cognition loading policy, PC/ProjC/KB indexes, TB register and protocol catalog.
- `Idevance/pc-platform/main@5c623372496fa97e7eebe88aea4297ef202d4ab3`: shared capability catalog; INDEX blob `8d6ef6873d8b96ede10f8f0db4cc0ea6e814e247`.
- `protocol/IVP-AI-PM-HTTP-001.md` blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`; §8 records DEV-TASK-168 member-collaboration REST delta; §5 still records route-level canonicalization gaps.
- DEV-TASK-008 dispatch-contract document is **In Review**, and its proposed standard activation is separate. Follow the active manual operating protocol DEV-PLAN-009 and the active Project Control Session handoff templates; do not describe the proposed DEV-TASK-008 standard as activated.

### 4.3 Implementation repository baselines

- `Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db` — merged DEV-TASK-168 PR #87. CI run `52017888341`: Linux test shards 1–4, doctests, archive, public-registry build and Windows mirror lock all passed.
- `Idevance/frontend/main@1943af3de255cc8d052484d6cfa2ec4a38880a7e` — README-only main. PR #7 is Draft at `68ee9f13d7ab2f05ce59e9adb5e60d446f71f140`; checks `52026732751` and `52026726757` passed, but the PR is not merged or Owner-accepted.
- DEV-TASK-165 is In Progress / Authorized for architecture design only; DEV-TASK-167 is the React app-shell Phase 1 task. Recheck current states before finalizing dependency claims.
- AI-PM PR #82 is an open legacy stacked branch; it is not the master baseline. Inspect and record its exact current head/base, but do not use it as the implementation or design baseline without explicit reconciliation.

### 4.4 Authority and evidence discipline

- The Owner accepted V0.4 design only. The Owner subsequently instructed on 2026-12-27: “给出提示词，执行就可以” and asked that the work be dispatched according to dev-ai-om norms. This Task records the resulting authorization **only for the bounded implementation-readiness design work above**.
- Design acceptance does not by itself authorize implementation. This Task is the required follow-up design step under V0.4 §11.3 and §15.
- Facts must be tied to source revisions, tests, CI or direct Owner statements. Distinguish assumptions and unknowns.
- If a new product/architecture/security decision is required, stop and ask the Owner rather than inventing a rule.

## 5. Deliverables

1. `result/DEV-TASK-174/README.md` — artifact index with provenance, exact source revisions, verification status and links.
2. Source audit report for ai-pm / React frontend / relevant PRs and CI, with exact file/symbol/test references.
3. V0.4-to-existing-authority conflict matrix, showing keep / revise / supersede / unresolved for each relevant document and rule.
4. Backend physical data model and Migration strategy candidate, precise enough for implementation without guessing.
5. HTTP API / DTO / authorization / errors / idempotency / transaction contract candidate, plus exact `IVP-AI-PM-HTTP-001` delta proposal.
6. React UI interaction specification candidate aligned to V0.4; update candidates for message visibility and Execution/Output supplements where required.
7. Traceability matrix mapping OQ-01…OQ-11, I-01…I-28 and AC-01…AC-32 to physical model, API, UI and future tests.
8. Backend / React Frontend implementation Task decomposition proposal with dependencies and acceptance matrices.
9. Direct-review response / change log for Project Control Session; no independent review report is required.

## 6. Verification baseline

- **Source baseline:** exact repository heads and PR states listed in §4. Recheck them at task start; stop if any material baseline changed.
- **Behavior baseline:** HCI-01 V0.4 accepted semantic candidate and ODR; DEV-TASK-168 merged behavior; current OwnerScope, execution fencing, lease, budget, audit and Output ownership rules.
- **Test baseline:** record existing Goal-chat domain/application/API tests and exact commands from the current ai-pm source. Record PR #87 CI run `52017888341` as the last known green baseline; do not claim it validates the new design.
- **React baseline:** record the test/build commands and PR #7 checks; do not treat a Draft PR's green CI as merged main behavior.
- **Coverage matrix:**

| Area | Applicability | Required design evidence |
|---|---|---|
| Normal flows | Applicable | AC-01…AC-09, AC-16…AC-21, AC-23, AC-25, AC-27…AC-29 |
| Error / invalid requests | Applicable | Invalid Discussion, cross-GoalChat reference, invalid/non-child/abolished pointer, missing user confirmation |
| State transitions | Applicable | active/abolished Subject; active/archived Discussion; independent direction/conclusion; restore; abolish |
| Authorization / security | Applicable | human vs AI/Worker identity; OwnerScope; tenant isolation; explicit user confirmation |
| Concurrency | Applicable | abolition vs queued/running Execution; pointer update vs abolition; async reply after Discussion switch; duplicate requests |
| Integration / protocol | Applicable | provider-owned HTTP contract and frontend-consumer protocol delta |
| Migration / data | Applicable as design only | no historical-data migration assumption; exact schema replacement/rebuild implications; unrelated tables protected |
| Build / release | N/A | no source changes or release artifact in this design Task |
| Runtime / deployment | N/A | no runtime or deployment operation authorized |

- **Exit criteria:** every applicable V0.4 invariant and acceptance scenario is mapped to a precise design element and future test; no unresolved contradiction is hidden; all unknowns and Owner decisions are explicit.
- **Baseline provenance:** dev-ai-om main `954ad899`; accepted V0.4 candidate / ODR as §4.1; ai-pm master `05cbe10`; frontend main / PR #7 as §4.3; pc-platform main `5c623372`; HTTP protocol blob as §4.2.

## 7. Acceptance criteria

- [ ] The source audit pins exact current repository/branch/commit/PR states and identifies the real Goal-chat implementation surfaces.
- [ ] All V0.4 product invariants are preserved; no new product semantics are introduced.
- [ ] Existing HCI-01 documents that conflict with V0.4 are explicitly revised in new candidates or marked superseded with evidence; historical versions remain immutable.
- [ ] Backend physical schema, constraints, indexes, transaction boundaries, concurrency, authorization and Migration strategy are precise enough for direct implementation.
- [ ] HTTP routes, DTOs, errors, auth, idempotency and state transitions are precise enough for backend and frontend contract tests.
- [ ] The `IVP-AI-PM-HTTP-001` delta is exact and does not claim Draft as Approved.
- [ ] React UI candidate aligns with V0.4 and explicitly records DEV-TASK-165/167 dependencies.
- [ ] OQ/I/AC traceability matrix is complete; every N/A has a reason.
- [ ] Follow-up Backend and React Frontend implementation Tasks are independently dispatchable and have pinned acceptance baselines.
- [ ] No implementation repository files, code, migrations, APIs, tests, configuration or dependencies were modified.
- [ ] Project Control Session direct review is complete; Owner design acceptance is recorded before any implementation Task is activated.

## 8. Dependencies and risks

- **Dependencies:** accepted HCI-01 V0.4 / ODR; current ai-pm source and DEV-TASK-168 merged behavior; `IVP-AI-PM-HTTP-001`; React DEV-TASK-165/167 current states.
- **Risks / blockers:**
  - V0.4 is a semantic domain design, not a physical schema/API implementation specification.
  - UI V1.0 and older message visibility / Output documents contain legacy MainConversation, Root Subject or ForkMessageId semantics that may conflict with V0.4.
  - `IVP-AI-PM-HTTP-001` has known route-level canonicalization gaps.
  - React architecture Task 165 is not yet accepted; PR #7 is Draft and unmerged.
  - PR #82 is a legacy stacked branch and may contain behavior absent from master.
  - DEV-TASK-168 has explicitly deferred T4-b residuals; preserve the distinction between completed behavior and deferred evidence.
- **Stop conditions:** baseline mismatch; conflict with an accepted Owner decision; any need to infer product semantics; a protocol/security change that requires Owner decision; inability to inspect a cited source; shared capability marked designated or otherwise not available for the intended use.

## 9. Authorization boundary

- **Authorized actions:**
  - Read-only inspection of `Idevance/ai-pm`, `Idevance/frontend`, `Idevance/dev-ai-om`, `Idevance/pc-platform` and their relevant branches, PRs, tests and CI.
  - Create design/audit candidates and evidence files only under `Idevance/dev-ai-om/result/DEV-TASK-174/**`.
  - Run read-only source/test discovery as needed; no source repository writes.
- **Prohibited actions:**
  - Any implementation code, Migration, API, test, dependency, config or workflow change in implementation repositories.
  - Any edit to V0.4, ODR, V0.1/V0.2/V0.3 historical candidates, central `protocol/`, Task definitions, governance indexes or status board.
  - Creating implementation branches/PRs; merging, releasing, deploying or touching production/shared databases.
  - Expanding scope or making unrecorded product/architecture/security decisions.
- **Authorization source:** Owner instruction in the 2026-12-27 conversation: “给出提示词，执行就可以” and “我认为你应该按照 dev-ai-om 的规范派发任务”. Scope is explicitly narrowed by this Task to implementation-readiness design because V0.4 §11.3 and §15 require a subsequent technical/documentation design step.
- **Stop conditions:** any product semantic gap or contradiction; baseline drift; missing permission; any action outside the authorized read-only/design boundary.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | Project Control Session | Created as **Ready / Authorized (design only)** after verifying V0.4 acceptance, §11.3/§15 prerequisites, source baselines, protocol and shared-capability catalog. No external executor has started. | [Issue #66](https://github.com/Idevance/dev-ai-om/issues/66); source baselines in §4 |

## 11. Status log

Append-only.

- 2026-12-27: Created as **Ready / Authorized**. Owner requested execution through the dev-ai-om dispatch process. Scope is restricted to implementation-readiness design; implementation cannot start until the physical model/API and related authoritative specifications are designed and accepted under V0.4 §11.3/§15.
- 2026-12-27: Backend design slice **accepted** by Owner (“go”) and pinned in [OWNER-DESIGN-ACCEPTANCE-2026-12-27.md](../../../result/DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md). DEV-TASK-176 activated under separate authorization. This combined Task remains **In Review**, because this acceptance does not accept the UI interaction candidate and does not close all DEV-TASK-174 documentation reconciliation items.

## 12. Completion / closure

Do not mark Completed until all §7 criteria are satisfied, Project Control Session direct review is complete, and the Owner's acceptance of the resulting technical/documentation design is recorded. The Backend slice is accepted; UI candidate acceptance and any remaining documentation reconciliation must be closed before this combined Task is Completed. Completion of DEV-TASK-174 does not itself merge or deploy anything; follow-up implementation Tasks must be registered with their own exact scope, verification baseline and authorization record.
