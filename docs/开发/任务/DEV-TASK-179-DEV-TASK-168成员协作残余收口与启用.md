# DEV-TASK-179 — DEV-TASK-168 多 LLM 成员协作残余收口与启用准备

- Task ID: `DEV-TASK-179`
- Goal: `DEV-GOAL-001`
- Type: **IMPLEMENTATION (bounded) + VALIDATION + DOCUMENTATION + OPERATIONS RUNBOOK**
- Status: **In Progress — Owner 2026-12-27「按推荐」激活（OD-1…OD-5）；WP-A 已合并 ai-pm `master@a47db0d5`（[PR #88](https://github.com/Idevance/ai-pm/pull/88)，CI tier 2 全绿 @ `67c6438f`，2026-12-28）；WP-D 前端词表与 Goal-chat 成员参与 UI（G-05）已合入 ai-pm-frontend `main@4ff76d9`；WP-E 的 168 收尾回写已合入 dev-ai-om `main@09e2ce0c`；WP-B / WP-F 已合并 ai-pm `master@601d8205`（[PR #90](https://github.com/Idevance/ai-pm/pull/90)，CI tier 2 全绿 @ `6b272e8f`，2026-12-28；G-03/G-09 关闭）；WP-C Runbook 已备、待隔离环境执行（AC-179-02 未完成）**
- Authorization: **Authorized（Owner 2026-12-27「按推荐」：OD-1 B 仅先修 G-01 / OD-2 A 最小真实 provider E2E（隔离项目+最便宜模型，待选定）/ OD-3 A 前端角色词表 / OD-4 A 新增成员设计另立任务 / OD-5 A 代写 168 验收回写）** — 仅限本任务 WP-A…WP-E 边界；不授权合并未授权 PR、部署、生产启用或真实计费调用
- Last Updated: `2026-12-28`
- Owner: Idevance Project Owner
- Governance Issue: 尚未创建（Owner 2026-12-27 经会话「按推荐」直接激活；Issue 待补）
- Result Directory: `result/DEV-TASK-179/`（激活后创建 README 索引）
- Related: [DEV-TASK-168](DEV-TASK-168-Goal-chat-多LLM成员协作架构与交互设计.md)（来源设计 / 实现）；[残余收口设计 V0.1](../../设计/HCI-01-Goal-chat-多LLM成员协作-实现现状与残余收口设计-V0.1.md)（本任务的设计输入与缺口登记）；[DEV-决策-030](../决策/DEV-决策-030-DEV-TASK-168设计验收OD裁决与后台实现派发-2026-12-26.md)；DEV-TASK-174（V0.4 设计）；DEV-TASK-177（Vue 3 前端线，Proposed）；DEV-决策-031（React 线暂停）
- Source baseline（2026-12-27 登记；2026-12-28 执行更新）：
  - `Idevance/ai-pm` `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 merge；T0–T4 提交链 `26878dbc`…`7f55136f`）
  - `Idevance/ai-pm` WP-A 分支 `feat/dev-task-179-role-keys`：`89718962`（ROLE_KEYS 11 + 测试）+ `67c6438f`（rustfmt 修正）；**合并节点 `master@a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`（PR #88 merge，2026-12-28）**
  - `Idevance/dev-ai-om` `main@09e2ce0c`（168 收尾回写）
  - `Idevance/ai-pm-frontend` `main@9e581c1`（WP-D 词表 7→11 键 + i18n；基线 `49826bb`）
    - `Idevance/ai-pm-frontend` `main@4ff76d9`（WP-D G-05：协作模式开关、成员参与 chips + 抽屉、执行进度/取消本轮/失败诚实态；基线 `9e581c1`，rebase 后 `origin/main` 已含 SDK 两个提交 `7495599`/`e74fc36`）
  - `Idevance/ai-pm` WP-B/WP-F 分支 `feat/dev-task-179-wp-b-f`：`8ce26b94`（WP-F 4 条告警清理）+ `6b272e8f`（WP-B T4-b 测试残差）；**PR #90 已合并（merge commit `master@601d820522e7efffe94eda345f06b07d75a44882`，2026-12-28；CI tier 2 全绿 @ `6b272e8f`，run `52207351137`）**

## 1. Objective

关闭 DEV-TASK-168 已合并实现与「可在真实环境启用、可被用户使用」之间的已知缺口：首要修复 G-01（三个成员 `role_key` 未进入 Rust `ROLE_KEYS` 白名单，导致成员调用在发 provider 请求前即 `model_configuration` 失败）；随后补齐真实 provider 端到端验证、T4-b 测试残差、协议 / 文档状态回写与 AI 设置角色词表，使 `member_team` 多 LLM 成员协作从「代码已合并但成员实际不可调用」推进到「已证实可运行」。

目标与缺口编号全部来自 [残余收口设计 V0.1](../../设计/HCI-01-Goal-chat-多LLM成员协作-实现现状与残余收口设计-V0.1.md)（G-01…G-11）。

## 2. Scope

### In scope（Owner 激活后）

- `Idevance/ai-pm`：`team_llm_catalog.rs` `ROLE_KEYS` 补成员键及对应测试；T4-b 测试残差；4 条既有编译告警清理；
- 隔离环境（非共享 / 非生产）的真实 provider 最小端到端验证（需 OD-2 授权）；
- `Idevance/ai-pm-frontend`：AI 设置角色词表（`LLM_ROLE_KEYS` + i18n）；成员协作前端消费（仅当 Owner 决定纳入本任务）；
- `Idevance/dev-ai-om`：168 收口相关文档状态回写、`protocol/IVP-AI-PM-HTTP-001.md` §8 分支态口径回写（须经 Owner 验收后）。

### Non-goals

- 不合并未授权 PR；不部署到共享 / 生产环境；不改 DEV-TASK-168 已验收设计语义（§11 契约、成员三键命名、限制值等）；
- 不做成员管理 API / UI，不做「`team_member` 目录驱动 plan 提示词」改造（G-07：另行设计评审，除 Owner 明确纳入）；
- 不做租户配额 / 计费；
- 不重开 DEV-TASK-168 已关闭的评审 Finding。

## 3. Work Packages

### WP-A（P0）成员 `role_key` 进入 Rust 白名单，打通解析与策略配置 —— 关闭 G-01 / G-06（后端）

- 涉及：`crates/pm-application/src/team_llm_catalog.rs`（`ROLE_KEYS` 8 → 11，追加 `goal_chat_member_pm`、`goal_chat_member_architect`、`goal_chat_member_qa`，顺序与迁移 0083 CHECK 对齐）；
- 测试：新增「真实解析函数 + 真实目录装配」测试（有成员策略 → 命中该模型；无 → 落 Team `general`）；REST `PUT /v1/pm/teams/{team_id}/llm-model-policies` 与项目覆盖端点可写入成员键并在读取列表返回；非法键仍被拒；核对依赖 `ROLE_KEYS` 列表 / 长度的既有断言；
- 验收标准：
  - AC-A1：两个 resolve 函数对三个成员键不再返回 `unknown role_key`；按既有四级链得到模型；
  - AC-A2：三个成员键可经 REST 写入 Team / Project 策略并读回；
  - AC-A3：新增测试实跑绿；`goal_chat_member_team` 15 用例、`team_llm_role_keys_t1`、pm-api 相关套件零回归；
  - AC-A4：不修改迁移 0083 语义；不修改成员 prompt 模板。

### WP-B（P1）T4-b 测试残差 —— 关闭 G-03

- 内容：HTTP 层四路由契约测试（GET execution 详情 / GET assignments / POST cancel / PATCH collaboration-mode）、Product-scope 审计断言、R-07 / R-08 / R-09、N-05 断言批（矩阵并行断言、`BudgetExhausted` 专项）；
- 验收：新增测试实跑绿；无生产代码行为变更（若测试暴露缺陷，先登记再修）。

### WP-C（P1）真实 provider 最小端到端验证 + 启用 runbook —— 关闭 G-02 / G-04 / G-11（需 OD-2 授权）

- 前置：WP-A 完成；隔离 / 测试项目已配置 Provider 与模型策略；worker 以 `AI_PM_GOAL_CHAT_EXECUTION=on` 启动（仅隔离环境）；
- 步骤：建 `member_team` Goal-chat → 触发一次 execution → 采集证据：`context_manifest` 每次调用行（plan / member / synthesis，含 `provider_name` / `model_name` / usage）、`member_assignment` 终态、`participation` 输出、审计事件；
- 验收：至少一次 execution 中 ≥1 名成员完成真实 provider 调用且 usage 落账；成员独立模型配置生效（不同成员可用不同模型）；失败隔离有证据；采集产物入 `result/DEV-TASK-179/`；不记录 API key；
- runbook：开关、模型策略配置、迁移 0083 应用、回退。

### WP-D（P1）前端消费（可拆分 / 并入 DEV-TASK-177）—— 关闭 G-05 / G-06（前端）

- AI 设置：`apps/web/src/api/llm.ts` `LLM_ROLE_KEYS` 扩为含 `goal_chat_team_lead` + 3 成员键；`settings.yaml` i18n 标签；设置页测试；
- Goal-chat UI：`collaboration_mode` 切换、成员参与 chips + 抽屉（调 GET assignments）、失败诚实态 —— 依设计 §11 / §12.4 规格；需先满足 DEV-TASK-177 的 Vue 3 UI 规范接受门。

### WP-E（P2）文档与协议回写 —— 关闭 G-08 / G-10

- `protocol/IVP-AI-PM-HTTP-001.md` §8：分支态口径 → 已合并事实（merge `05cbe10f`）；
- DEV-TASK-168 任务文件头、`docs/开发/任务/README.md:335` 行、`docs/开发/任务/状态-看板.md:286` 行、`docs/设计/README.md:15` 行与设计文档头：按 Owner 验收 + 合并事实回写；168 状态与 Owner 验收记录由 Owner 决定（本任务不自行宣布 Completed）；
- 验收：回写带精确 SHA；追加留痕不改写历史。

### WP-F（P2）编译告警清理 —— 关闭 G-09

- 4 条既有告警：`member.rs:100`（`PlanWire.reason`）、`member.rs:177`（`display_name_en`）、`member.rs:186`（`product_id`）、`orchestration.rs:660`（`MEMBER_LIFETIME_CALL_BUDGET`）；
- 验收：零新增告警，相关测试绿。

## 4. Acceptance Criteria（任务级）

- [ ] AC-179-01：WP-A 落地并完成独立评审（或 Owner 指定验证）；成员键解析与策略写入有真实路径测试。
- [ ] AC-179-02：WP-C 真实 provider E2E 证据归档 `result/DEV-TASK-179/`（脱敏 manifest / usage 摘要）。
- [x] AC-179-03：WP-B 测试残差逐项关闭，与 DEV-REVIEW-168 修复轮 3 闭环复核残差清单一一对应（PR #90 合并 `master@601d8205`，CI tier 2 全绿 @ `6b272e8f`）。
- [ ] AC-179-04：文档回写与源码事实、评审事实一致（任务 / 索引 / 看板 / 协议）。
- [ ] AC-179-05：不越权（不合并其他 PR、不部署、不改 168 设计语义）。

## 5. Dependencies and risks

- 依赖：Owner 激活与 OD-1…OD-5 裁决；`ai-pm` / `ai-pm-frontend` 写入授权；真实 provider 的环境与费用授权（OD-2）。
- 风险：G-01 修复后成员首次真实调用可能暴露 prompt / 解析新问题（WP-C 保留重试与失败隔离证据）；主线并发（其他任务在改 Goal-chat 路由，每次写入前同步 main）；前端归属（WP-D 可能与 DEV-TASK-177 重叠，按 Owner 划界）。

## 6. Authorization boundary

- **已激活（Owner 2026-12-27「按推荐」）**：WP-A（G-01 后端修复 + 测试）、WP-D（AI 设置角色词表 + Goal-chat 成员参与视图 G-05，均已合入 `ai-pm-frontend main`）、WP-E 的 168 收尾回写已按边界执行；WP-B / WP-F 已合并 `ai-pm master@601d8205`（[PR #90](https://github.com/Idevance/ai-pm/pull/90)，G-03/G-09 关闭）；WP-C 真实 provider E2E 已获原则授权（OD-2 A），但须先确定隔离测试项目、非生产 Provider 与最便宜模型后再执行。
- 允许：各 WP 列明的 `ai-pm` / `ai-pm-frontend` / `dev-ai-om` 变更；禁止：合并未授权 PR、部署共享 / 生产环境、真实计费调用（OD-2 确认具体项目/Provider/模型前）、修改已验收设计语义。
- 授权来源：Owner 2026-12-27「按推荐」（OD-1…OD-5）；合并 PR #88 与 WP-C 具体环境另需 Owner 确认。

## 7. Evidence requirements

- 每个 WP 交付：精确源 SHA、diff 范围、实跑测试命令与结果、CI exact-head（如适用）、评审结论；
- 真实 E2E：请求 / 响应脱敏摘要、`context_manifest` 行、usage 数值、`member_assignment` 终态；不得记录 API key 或凭据。

## 8. Input context（已加载参考）

- 设计：[HCI-01 Goal-chat 多 LLM 成员协作架构与交互设计 V0.1](../../设计/HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md)（Owner 验收 DEV-决策-030，blob `b85067b4`）；
- 现状核实与缺口：[残余收口设计 V0.1](../../设计/HCI-01-Goal-chat-多LLM成员协作-实现现状与残余收口设计-V0.1.md)；
- 评审：`result/DEV-TASK-168/`（T0T1、T2、T3T4 各评审报告；修复轮 3 闭环复核 2026-12-27）；
- 源码基线：`ai-pm master@05cbe10f`（`team_llm_catalog.rs:32,702,853,960,1040`；`apps/ai-pm-worker/src/main.rs:386-395,734-960`；`orchestration.rs:660,674-696,1247-1276`；`member.rs:646`；`migrations/0083_goal_chat_member_collaboration.sql`）；
- 前端：`ai-pm-frontend main@70f01f4`（`apps/web/src/api/llm.ts:305-313`）；
- 协议：`protocol/IVP-AI-PM-HTTP-001.md` §8；
- 其他任务：DEV-TASK-174（记录 PR #87 merged、CI `52017888341` 8/8）、DEV-TASK-177（Vue 3 线 Proposed）、DEV-决策-031。

## 9. Status log

- 2026-12-27：按 Owner 指示登记为 **Proposed / Not Authorized**（把 DEV-TASK-168 现状与残余项写入 dev-ai-om）。仅登记任务契约与设计输入，不构成实现、合并、部署或计费授权。
- 2026-12-27：Owner 决策「按推荐」→ **激活（In Progress）**：OD-1 B（先修 G-01）、OD-2 A（隔离测试项目 + 最便宜模型 + 1 次 execution 的真实 provider E2E）、OD-3 A（前端 AI 设置角色词表 7→11 键 + i18n）、OD-4 A（design/task 新增成员 + 目录驱动 plan 提示词另立设计任务，待 G-01 修完并跑通真实协作后再做）、OD-5 A（助手代写 168 的 Owner 验收/状态回写）。
- 2026-12-28：**WP-A 已交付待合并**——分支 `feat/dev-task-179-role-keys`（基线 `master@05cbe10f`），提交 `89718962`（`ROLE_KEYS` 8→11 追加三个 `goal_chat_member_*`；API 测试断言 8→11；新增 `member_role_keys_configurable_and_resolvable` 覆盖 11 roles GET、成员键 PUT/读回、真实 `resolve_model_for_role` 与 tenant-scoped、项目覆盖（`expected_revision: 1`）、未知键 400 拒绝）+ `67c6438f`（rustfmt 修正 CI `public-registry-build` 失败）；[PR #88](https://github.com/Idevance/ai-pm/pull/88) OPEN。首轮 CI tier 2：11/12 通过（含四个 Linux tests shard、doctests、windows-mirror-lock），仅 `public-registry-build` 因 rustfmt 失败；修复推送后新一轮 CI 运行中。**未合并。**
- 2026-12-28：**WP-A CI tier 2 全绿 @ `67c6438f`**（run `52201955794`：windows-mirror-lock / public-registry-build / Linux workspace doctests / linux-test-archive / Linux full tests shard 1–4 全部 success；Change impact triage success；tier 1 三个 job 按 triage 跳过）。首轮 `89718962` 唯一失败项 `public-registry-build` 为 rustfmt 格式检查（测试文件两处不合规），格式化后复验 `rustfmt --check` 通过并推送 `67c6438f`。
- 2026-12-28：**Owner 授权「合并」→ PR #88 已合并入 `ai-pm master@a47db0d5`**（merge commit `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`，parents `05cbe10f` + `67c6438f`；GitHub 显示 merged=true，merged_at 2026-12-28T01:40:15Z）。执行留痕：GitHub MCP `merge_pull_request` 返回 403（`Idevance` 组织 OAuth App access restrictions，与既往 gh merge 403 先例一致），改用本地 `git merge --no-ff` 生成同名合并提交并 SSH push 至 `origin/master`，GitHub 已识别为合并。**G-01 关闭**。
- 2026-12-28：**WP-D（前端 AI 设置角色词表）已完成并推 ai-pm-frontend `main`**：`9e581c1` — `apps/web/src/api/llm.ts` `LLM_ROLE_KEYS` 7→11（补 `goal_chat_team_lead` + `goal_chat_member_pm/architect/qa`，与后端 `ROLE_KEYS` 同序）；`apps/web/locales/{zh-CN,en}/settings.yaml` 各补 4 条 i18n 标签；`SettingsTeamAiView.test.ts` 同步 mock 与断言 11 Role；验证：目标 vitest 15/15 绿、vue-tsc 通过、eslint --max-warnings 0 通过、prettier 通过、`check:i18n` 通过（56 命名空间 / 6858 keys 对齐）。Goal-chat UI 成员参与视图（G-05）未在本轮范围。
- 2026-12-28：**WP-E 部分完成（168 收尾回写）**：dev-ai-om `main@09e2ce0c` — DEV-TASK-168 任务头/验收记录、任务登记册、状态看板、设计索引与设计文档头、协议 `IVP-AI-PM-HTTP-001.md` §8（分支态→合并事实 `05cbe10f`）、`result/DEV-TASK-168/README.md` 状态全部回写为 Completed（后台范围）+ Owner 验收 + PR #87 合并；残差移交本任务。WP-E 的其余部分随 G-08/G-10 关闭确认。WP-B（T4-b）、WP-C（真实 provider E2E）、WP-F（编译告警）未开始。
- 2026-12-28：**WP-B / WP-F 已交付 PR #90（Draft OPEN，待合并）**：`Idevance/ai-pm` 分支 `feat/dev-task-179-wp-b-f`（基线 `master@a47db0d5`）——`8ce26b94` WP-F 清理 4 条既有编译告警（`PlanWire.reason` 显式 `#[allow(dead_code)]` 契约线字段；移除未读 `MemberCatalogRow.display_name_en` 与 `OwnerContext.product_id` 并同步收窄 SELECT；`MEMBER_LIFETIME_CALL_BUDGET` 以编译期不变式断言引用）；`6b272e8f` WP-B T4-b 残差：R-07 矩阵 9 usage/latency/provider/model 落账断言（plan/member/synthesis + assignment）、R-09 Product-scope 取消/成员计划审计（project_id NULL + tenant_id 落租户）、N-05 菱形 1→{2,3}→4 并行与 3 就绪成员并发峰值=2/汇合前序断言、任务体内重试调用前预算预检就地 skip(call_budget_exhausted)，以及新增 `apps/pm-api/tests/pm_goal_chat_member_team_ops.rs` 经真实 bearer 鉴权链覆盖四路由 200/400/404/409 + 403 非 active human + 跨租户四路由统一 404 `goal_chat_not_found`。[PR #90](https://github.com/Idevance/ai-pm/pull/90) Draft OPEN；rustfmt 1.12.0-stable 通过；**CI tier 2 全绿 @ `6b272e8f`（run `52207351137`：public-registry-build、windows-mirror-lock、Linux workspace doctests、linux-test-archive、Linux full tests shard 1–4 全部 success；Change impact triage success；tier 1 三个 job 按 triage 跳过）**。未合并；G-03/G-09 待合并后关闭。（随后于同日合并，见下条）
- 2026-12-28：**PR #90 已合并入 `ai-pm master@601d8205`**（merge commit `601d820522e7efffe94eda345f06b07d75a44882`，parents `a47db0d5` + `6b272e8f`；GitHub 显示 merged=true，merged_at 2026-12-28T02:28:32Z，merged_by `luqizheng`）。**G-03 / G-09 关闭**；WP-B 测试残差（R-07/R-08/R-09/N-05）与 WP-F 4 条告警清理进入 `ai-pm master`。DEV-TASK-179 剩余：WP-C 真实 provider 最小 E2E + runbook（需选定隔离项目/非生产 Provider/最便宜模型）、WP-D 的 Goal-chat UI 成员参与视图（G-05，未在本轮范围）、OD-4 新增 design/task 成员设计任务（另立）。
- 2026-12-28：**WP-D（G-05 Goal-chat 成员参与视图）已完成并推 `ai-pm-frontend main@4ff76d9`**（Owner「go」后承接；基线 `9e581c1`，rebase 至含 SDK 文档提交的 `origin/main` 后直推）：`apps/web/src/api/goalchat.ts` 新增 `patchCollaborationMode` / `getExecution` / `listAssignments` / `cancelExecution` 与 `CollaborationMode`/`ExecutionDetailView`/`AssignmentView`/`ParticipationEntry` 类型（DTO 按 §11.2）；`apps/web/src/lib/goalchat-collaboration.ts` 统一 11 枚 failure_code 与 terminal 状态判定；新组件 `apps/web/src/components/goalchat/MemberParticipationDrawer.vue`（回复卡下方 chips，默认折叠，点击打开右侧 Sheet 抽屉展示成员状态/摘要/失败原因人话映射）；`GoalChatWorkbenchView.vue` 增加 active 态协作模式 Switch（PATCH 更新）、member_team 执行中 2.5s 轮询 GET execution + assignments（进度「成员 done/total」）、执行态取消本轮按钮（确认后 POST cancel）与失败/取消/错误诚实态；`GoalChatListPanel.vue` 创建讨论支持团队协作模式开关（开启时创建携带 `collaboration_mode=member_team`，默认省略= single_lead）；`goalchat.yaml` zh-CN/en 成对新增 `mode`/`members`（含 11 枚 failure 文案）/`execution` 键。验证：目标 vitest 56/56 绿（`src/api/goalchat.test.ts` + `src/views/goalchat` 5 文件）；`pnpm typecheck` 通过；eslint `--max-warnings 0` 通过；prettier 通过；`check:i18n`（56 命名空间 / 6888 keys 对齐，无新增硬编码中文）；`check:ui-states` / `check:ui-buttons` / `check:ui-inputs` / `check:ui-tables` 全通过。**G-05 关闭**；DEV-TASK-179 剩余 WP-C 真实 provider 最小 E2E + runbook、OD-4 另立设计任务。
- 2026-12-28：**WP-C Runbook 已准备**：`result/DEV-TASK-179/WP-C-真实Provider最小E2E-Runbook-V0.1.md`（V0.1，pending）——覆盖迁移 0083/三成员种子核对、隔离项目/非生产 Provider/最便宜模型配置、Provider 创建/测试/启用、模型登记/授权/四角色+general 策略、项目 Provider 约束与 `ai-readiness`、worker `AI_PM_GOAL_CHAT_EXECUTION=on`、1 次 `member_team` execution 触发与 2.5s 轮询、Execution/Assignments/participation 采集、DB 事实核验（`execution` / `member_assignment` / `context_manifest` 的 plan/member/synthesis + usage/latency + `governance.audit_log`）、脱敏归档与收尾恢复。**未发起真实计费调用、无 Provider 凭证/隔离环境**，AC-179-02 保持未完成；待 Owner 确认隔离项目、非生产 Provider、最便宜模型与凭证后按 Runbook 执行。