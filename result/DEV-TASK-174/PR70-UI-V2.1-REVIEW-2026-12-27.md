# PR #70 UI-INTERACTION-SPEC-V2.1-CANDIDATE.md — 修订轮 6 复核意见与精确差异

- 日期：2026-12-27
- 复核任务：DEV-TASK-174 修订轮 6（R6-5）
- 复核对象：PR #70 分支 `docs/dev-task-174-owner-decisions-vue3-mainline` @ `c6cc9bb70df60d86ff69791f49d04ebd1991af89`（base `main`；merge-base `c20b66dc`）
- 复核文件：`result/DEV-TASK-174/UI-INTERACTION-SPEC-V2.1-CANDIDATE.md`，blob `b3b5a64414327bbabf2dd4086c619938c8d3c433`
- 项目级权威（main）：[DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1/D32-2/D32-3）、[DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)；HCI-01 V0.4 accepted candidate（blob `c7a42492b93a0b3c5539c52626ba736a57320341`）保持领域语义权威
- 复核结论：**CHANGES REQUESTED（需按本意见修订后方可进入控制会话复审；当前不构成可接受输入）**
- 合并/修改状态：**未合并 PR #70；未修改 PR #70 分支；未修改任何前端实现仓库；仅在 main 的 `result/DEV-TASK-174/**` 提交本复核意见与精确差异**

## 1. 通过项（UI V2.1 语义方向正确）

- **U-5/U-6**：§16 已写明 U-5 = 映射保留、`legacy_inactive` 只读、不呈现为 abolished/不伪造 `abolished_at`、Owner 逐行分诊；U-6 = Alpha 不提供引用移除/撤销/删除，引用创建后持续保留。AC-UI-206 明确无移除入口、无移除暗示，符合 DEV-032 D32-1/D32-2。
- **V0.4 权威**：保留 HCI-01 V0.4 作为产品语义权威，未引入 V0.4 之外的产品语义。
- **Vue 3 方向语义**：目标仓库指向 `Idevance/ai-pm-frontend`，声明不规划双前端；§12 引用追溯列已声明 DEV-TASK-165/167 为历史、不是 Vue 3 前置。
- **状态表述**：标注 `DRAFT`，未声称已进入 main 或已获 Owner 接受。

## 2. 必须修订项（Findings）

| ID | 严重度 | 位置 | 问题 | 必须修订 |
|---|---|---|---|---|
| F-1 | High | 标题/L3/L6（原 L3/L6） | 把 **非 canonical、且不在 main 上** 的 `OWNER-DECISION-ADDENDUM-2026-12-27.md` 与《前端方向与实现就绪决策补遗 V0.1》列为“产品语义权威”，未以 DEV-032 为项目级权威 | 改为：领域语义权威 = V0.4 accepted candidate + ODR；U-5/U-6/Vue 3 方向项目级权威 = **DEV-决策-032 / DEV-决策-031**（main）；Addendum/补遗仅历史参考、不得替代 DEV-032 |
| F-2 | High | §2.4 标题/L41–L45（原 L41–L45） | 标题仍写“DEV-TASK-165/167 依赖”；正文以 **React PR #7** 的 Shell 分区（“四区”）和“PR #7 已有分离测试基线”作为 Vue 3 实现前提/测试能力证据；并引用 React 线 `OD-01…OD-04` 作为执行依据 | 标题改为“Vue 3 基线；不依赖 React 任务”；删除 PR #7 四区/测试基线作为前提；OD-01…04 仅标注为历史背景，不作为 Vue 3 依赖或能力证据；Vue 3 路由/Shell/认证/轮询机制以 `ai-pm-frontend` 开工时源码审计及被接受 HTTP 契约/V0.4 为准 |
| F-3 | Medium | §5.3 标题（原 L107） | 以 React 线 `OD-01=A` 作为条件轮询权威来源 | 改为“REST-first 条件轮询；以被接受 HTTP 契约/V0.4 为准”（OD-01=A 仅可作历史出处，不作为 Vue 3 权威） |
| F-4 | Medium | §1 / L14（原 L14） | “API 消费以 HTTP-API-CONTRACT-CANDIDATE.md 被接受版本为准”未说明该候选当前仍为 DRAFT、且其修订轮 6 Consumer/U-6 对齐后的 blob 尚待控制会话/Owner 核对 | 明确“以被 Owner 接受并登记的 provider-owned HTTP 契约版本为准；该候选当前仍为 DRAFT，不得把 Draft 当作已接受契约；修订轮 6 新 blob 待核对” |
| F-5 | High | §16 标题/正文（原 L226–L231） | 标题与正文以 `Owner Decision Addendum` 为对齐基准；未明确 DEV-032 对旧 React 前端方向的 supersession，未明确 V0.4 保持领域语义权威，未明确 PR #70 候选未进入 main/未获接受 | 标题改为“DEV-决策-032 对齐（V2.1；项目级权威）”；逐条引用 D32-1/D32-2/D32-3；写明 V0.4 保持领域语义权威、DEV-031/032 supersede 旧 React 方向；写明 PR #70 `DRAFT` 候选未进入 main、未获 Owner 接受、不构成实现授权 |
| F-6 | Low | 状态行 L4（原 L4） | 仅写“待项目控制会话直接复审”，未明确分支候选身份与未进入 main/未获 Owner 接受 | 改为“PR #70 分支候选，未合并、未进入 main、未获 Owner 接受；待项目控制会话复审；不构成实现授权” |

## 3. 精确差异（已生成并验证）

- 差异文件：[PR70-UI-V2.1-REVISION-SUGGESTION.diff](PR70-UI-V2.1-REVISION-SUGGESTION.diff)（unified diff，目标路径 `result/DEV-TASK-174/UI-INTERACTION-SPEC-V2.1-CANDIDATE.md`，16 insertions / 16 deletions）
- 修订前 blob：`b3b5a64414327bbabf2dd4086c619938c8d3c433`
- 修订后 blob：`c2176f441af8c2ad3bb818f0e64674d085d2d2f3`
- 干净应用验证：在临时目录对 PR #70 原文件执行 `git apply --check` 退出码 0，应用后 `git hash-object` 与修订后 blob 一致。
- 建议应用方式（由 PR #70 责任会话/控制会话执行，本轮不执行）：在 PR #70 分支工作区运行 `git apply result/DEV-TASK-174/PR70-UI-V2.1-REVISION-SUGGESTION.diff`，提交到 PR #70 分支后再请求复审；不得由本轮合并 PR #70。

## 4. PR #70 关联文件的同源问题（需一并处理，本轮不修改该分支）

PR #70 除 UI V2.1 外的以下文件仍把非 canonical `OWNER-DECISION-ADDENDUM-2026-12-27.md` / 《前端方向与实现就绪决策补遗 V0.1》当作权威，或仍将补遗作为 verdict 依据，需在合并前改为引用 main 上的 DEV-决策-032/031：

- `README.md`：L76 写“Owner 决策补遗后更新”、L83 列 Addendum 为权威、L85 列前端方向补遗 V0.1 —— 应改为以 DEV-032/031 为当前权威，Addendum/补遗仅列历史材料。
- `V04-CONFLICT-MATRIX.md`：L72 OQ-04 行“被 2026-12-27 Owner 补遗 supersede” —— 应改为“被 DEV-决策-032 D32-3（及 DEV-031）supersede”。
- `TRACEABILITY-MATRIX-OQ-I-AC.md`：L21 OQ-04 证据列“前端方向补遗 V0.1”、§8 L305–L310“Owner Decision Addendum 对齐/权威记录为 Addendum” —— 应改为 DEV-032 D32-3 及 DEV-032 文档，删除“Addendum 为权威记录”表述。
- `FOLLOWUP-TASK-DECOMPOSITION.md`：L51 权威输入含“前端方向补遗 V0.1”、§5 L85–L91 以 Addendum 为对齐/权威记录 —— 应改为 DEV-032/031；并注意 DEV-TASK-176 现已登记/激活、DEV-TASK-177 为 Proposed / Not Authorized（不得再写“仅是拆分提案不登记”）。
- 若 PR #70 的 `OWNER-DECISION-ADDENDUM-2026-12-27.md` 与《前端方向与实现就绪决策补遗 V0.1》仍保留在分支，必须在文中显著标注“非 canonical、已被 main 的 DEV-决策-032/031 取代，不得作为权威依据”，且不得在 main 新增这些文件作为权威来源。

## 5. 边界声明

本轮未合并 PR #70，未修改 PR #70 分支，未修改 `Idevance/ai-pm-frontend` 或其他前端实现仓库，未运行前端测试，未声明 UI V2.1 已进入 main 或已获 Owner 接受。UI V2.1 的接受门仍为：PR #70 修订 → 项目控制会话复核 → 进入 main → Owner 接受（见 [DEV-TASK-177](../../docs/开发/任务/DEV-TASK-177-HCI-01-V0.4-Goal-chat-Vue3前端实现.md) 开工条件）。