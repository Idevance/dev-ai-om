# HCI-01 — Goal-chat 多 LLM 成员协作：实现现状核实与残余收口设计 V0.1

- 状态：**DRAFT — 现状核实 + 残余收口设计候选；待 Owner 审阅；不构成任何实现、合并或部署授权**
- 日期：2026-12-27
- 设计来源：[HCI-01 Goal-chat 多 LLM 成员协作架构与交互设计 V0.1](HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md)（Owner 验收：DEV-决策-030，验收对象 blob `b85067b426b50001bc9bed3a02230442cb82febb`）
- 对应任务：DEV-TASK-168（原设计 / 实现任务）、[DEV-TASK-179](../开发/任务/DEV-TASK-179-DEV-TASK-168成员协作残余收口与启用.md)（本设计建议的残余收口任务，**Proposed / Not Authorized**）
- 证据基线（本次实读）：
  - `Idevance/ai-pm` `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 merge commit；T0–T4 提交链 `26878dbc`…`7f55136f`）
  - `Idevance/dev-ai-om` `main@6f8ea2e99e3fdc0d4fb0dd54981fbc5a54be4a04`（写作时 HEAD；写作期间主线有 DEV-TASK-176 等任务并发推进）
  - `Idevance/ai-pm-frontend` 本地检出 `main@70f01f4`（只做静态检索，未审计，工作树不干净）
  - 评审证据：`result/DEV-TASK-168/`（T0T1 独立评审 PASS；T2 修复 → 定向复核；T3/T4 修复轮 3 闭环复核 PASS，2026-12-27）
  - 上游登记：DEV-TASK-168 任务文件、DEV-决策-030、DEV-TASK-174 任务文件（记录 PR #87 merged、CI run `52017888341` 8/8）

> 本文只做现状核实、缺口登记与候选处置建议。**不改变 DEV-TASK-168 的任务状态**（状态回写归该任务线 / Owner 验收）；不授权任何代码修改、迁移、合并、部署或真实 LLM 计费调用。

> **执行进展（2026-12-28）**：Owner 2026-12-27「按推荐」激活 DEV-TASK-179（OD-1…OD-5）。**G-01 已关闭** — [PR #88](https://github.com/Idevance/ai-pm/pull/88) 合并入 `ai-pm master@a47db0d5`（`ROLE_KEYS` 8→11 + 成员 role_key 策略/解析测试；CI tier 2 全绿 @ `67c6438f`）；**G-06 已关闭** — 前端 `LLM_ROLE_KEYS` 7→11 + i18n 合入 `ai-pm-frontend main@9e581c1`；**G-10 已关闭** — 168 任务/索引/看板/设计头/协议 §8 回写；**G-08 协议 §8 回写已完成**；**G-03 / G-09 已关闭** — [PR #90](https://github.com/Idevance/ai-pm/pull/90) 合并入 `ai-pm master@601d8205`（merge commit `601d820522e7efffe94eda345f06b07d75a44882`，CI tier 2 全绿 @ `6b272e8f` run `52207351137`，2026-12-28）——WP-B 关闭 T4-b 测试残差、WP-F 清理 4 条编译告警；**G-05 已关闭** — 前端成员协作 UI 合入 `ai-pm-frontend main@4ff76d9`（2026-12-28：协作模式开关、member_team 轮询进度、取消本轮、失败诚实态、回复 chips + 抽屉、创建支持 member_team）。其余 G-02 / G-04 / G-07 / G-11 仍按 DEV-TASK-179 跟踪（WP-C 真实 provider E2E 未开始）。

## 1. 目的

回答两个问题：

1. DEV-TASK-168 是否真正接入了 LLM provider？（§2）
2. 还有哪些没有完善？（§3 关键缺陷 + §4 Gap Register G-01…G-11 + §5 候选处置 + §6 Owner 决策点）

## 2. 已核实的实现现状

### 2.1 已实现并已合入 `ai-pm master@05cbe10f`（IMPLEMENTED：代码 + 测试证据）

| # | 能力 | 证据（ai-pm master@05cbe10f） |
|---|---|---|
| 1 | `collaboration_mode ∈ {single_lead, member_team}` 默认 `single_lead`；`PATCH /v1/pm/goal-chats/{id}/collaboration-mode`；create body 可选 `collaboration_mode` | `migrations/0083_goal_chat_member_collaboration.sql`；`crates/pm-application/src/goal_chat/ops.rs:17,221`；`apps/pm-api/src/pm_goal_chat.rs:556,718` |
| 2 | schema 0083：DB `role_key` CHECK 扩为 11 值（含 `goal_chat_team_lead` + 3 个成员键）；`goal_chat.team_member` 目录 + 3 行种子（pm / architect / qa 的 role_contract JSON）；`goal_chat.member_assignment`（assignment DAG 表）；`goal_chat.execution.deadline_at`；`context_manifest` usage/latency 记账列 | `migrations/0083_goal_chat_member_collaboration.sql` |
| 3 | 三段编排 plan → members → synthesis：DAG 按 `depends_on` 串行 / 波次并行（成员并发 2、≤4 成员）；deadline 900s；生命周期调用预算 12（非 synthesis 预检 floor 11）；成员失败隔离（失败 → failed/skipped → 下游 skip → synthesis 继续并如实说明缺席） | `crates/pm-application/src/goal_chat/orchestration.rs:648-`（`run_member_execution` 等）；`member.rs`；`crates/pm-application/tests/goal_chat_member_team.rs`（15 用例，闭环复核实跑绿） |
| 4 | Worker 路由：`claimed.collaboration_mode == "member_team"` → `run_member_execution` + `CatalogMemberTeamPorts`（按成员 role_key 走与 Team Lead 相同的 OwnerScope 严格解析链）；`GoalChatModelPort` → `pm_ai::conversation_model::complete_raw`（全仓唯一 OpenAI 兼容 chat-completions HTTP 端点） | `apps/ai-pm-worker/src/main.rs:734-788`（port）、`:803-895`（路由）、`:898-960`（`CatalogMemberTeamPorts`） |
| 5 | usage 透传与落账（prompt/completion tokens、latency、provider_name、model_name）+ 最小审计三事件 | `ModelCompletion` usage；`execution.rs` `append_context_manifest` / `append_context_manifest_gated`；orchestration.rs 各调用点 |
| 6 | REST 四端点：Execution 详情、成员参与视图（assignments）、Execution 级取消、协作模式切换 | `apps/pm-api/src/pm_goal_chat.rs:705-718`；`protocol/IVP-AI-PM-HTTP-001.md` §8 |
| 7 | 评审链：T0+T1 PASS；T2 修复 → 定向复核 RC-01 CLOSED；T3/T4 首轮 NEEDS REVISION → 修复轮 1/2 → PASS WITH CONDITIONS → 修复轮 3 → 闭环 PASS；PR #87 合并 + CI 8/8 | `result/DEV-TASK-168/` 各评审报告；DEV-TASK-174 任务文件 |

### 2.2 「有没有真正接入 provider」的准确回答（按 `05cbe10f` 源码）

- **Team Lead 的 plan 与 synthesis 两次调用：是真实 provider 调用。** `goal_chat_team_lead` 在 Rust `ROLE_KEYS` 白名单内；worker 开关打开且 Goal-chat 为 `member_team` 时，解析成功即经 `GoalChatModelPort` 走真实 chat-completions HTTP 端点。
- **成员调用：装配在位，但运行时必被拒。** 成员 `role_key`（`goal_chat_member_pm` / `goal_chat_member_architect` / `goal_chat_member_qa`）**不在** Rust `ROLE_KEYS`（`[&str; 8]`），`resolve_model_for_role*` 在发起 HTTP 之前返回 `Configuration("unknown role_key")`；成员分派被记为 `failed(model_configuration)` 并隔离，最终回复如实说明成员未参与。**即：当前代码上成员不会真正调用 provider（详见 §3 G-01）。**

### 2.3 未实现 / 未发生（NOT IMPLEMENTED / NO EVIDENCE）

- 真实 provider 端到端验证（设计非目标；测试全部使用 `ScriptedModel` / `StubPorts`）；
- 前端消费（协作模式开关、成员参与视图、失败诚实态）；
- 部署启用（worker 开关默认 off；无部署 / 迁移 0083 上线记录）；
- Team / Project AI 设置页角色词表包含 `goal_chat_team_lead` 与 3 个成员键。

## 3. 关键缺陷 G-01（P0）：成员 role_key 未进入 Rust `ROLE_KEYS` 白名单

### 3.1 事实（源码可复核）

- `crates/pm-application/src/team_llm_catalog.rs:32`：`pub const ROLE_KEYS: [&str; 8] = ["general", "ai_pm_lead", "requirement_analysis", "task_analysis", "risk_analysis", "architecture_analysis", "knowledge_management", "goal_chat_team_lead"]` —— **不含三个成员键**（迁移 0083 只扩了 DB CHECK 到 11 值，Rust 常量未同步）。
- 解析入口首行即白名单判断：`resolve_model_for_role`（`team_llm_catalog.rs:960-967`）与 `resolve_model_for_role_tenant_scoped`（`:1040-1047`）→ `Err(ModelResolutionError::Configuration { reason: "general_policy_missing", detail: "unknown role_key \"goal_chat_member_pm\"" })`。
- 策略写入口同样被拒：`set_team_policies`（`:702`）与 `set_project_overrides`（`:853`）遇到词表外 `role_key` 返回 `TeamLlmError::Validation("unknown role_key")`；`list_team_policies` 的缺省行只按 8 个 `ROLE_KEYS` 生成（`:666`）。
- 成员任务调用链：worker `CatalogMemberTeamPorts::resolve`（`apps/ai-pm-worker/src/main.rs:906-960`）→ 上述解析函数 → 失败即 `ModelFailure::Configuration`；orchestration 成员任务在 `orchestration.rs:1247-1276` 将 `fail_assignment_tx(model_configuration)` 并 continue。
- 为什么评审与测试没抓到：
  - `crates/pm-application/tests/team_llm_role_keys_t1.rs:69` 只用裸 SQL `INSERT INTO ai.team_llm_model_policy` 验证 DB CHECK 可写三个成员键（不经 Rust 白名单）；
  - `goal_chat_member_team.rs` 15 个用例全部注入 `StubPorts` / `ScriptedModel`，不经 `CatalogMemberTeamPorts` → **真实装配路径零覆盖**。

### 3.2 影响

1. 即使打开 worker 开关（`AI_PM_GOAL_CHAT_EXECUTION=on`）并把 Goal-chat 切到 `member_team`：plan、synthesis 两次 Team Lead 调用会真实发生；三名成员在调 provider 前全部 `model_configuration` 失败并被 D7 隔离，最终回复带「成员未参与」说明 → **多成员协作实际上不会发生**。
2. 通过 REST 为三个成员键配置模型策略也会被拒（`unknown role_key`）；直接写 DB 虽能落行，但解析仍在白名单处被拒。
3. 与「每名成员可使用独立模型配置」的设计目标（设计 §9.1 / OD-4）不符。

### 3.3 候选修法（FIX-01，未实现）

- `ROLE_KEYS` 扩为 11：追加 `goal_chat_member_pm`、`goal_chat_member_architect`、`goal_chat_member_qa`（顺序与迁移 0083 CHECK 对齐）；
- 新增测试：用真实 `resolve_model_for_role*` 解析三个成员键（有专用策略 → 命中该模型；无策略 → 按既有链落 Team `general`）；REST `PUT .../llm-model-policies` 与项目覆盖端点可写入并在列表返回成员键；非法键仍被拒；
- 核对依赖 `ROLE_KEYS` 长度或列表的既有断言；
- 前端同步：`ai-pm-frontend/apps/web/src/api/llm.ts:305-313` 的 `LLM_ROLE_KEYS` 目前只有 7 个旧键（`general`…`knowledge_management`），缺 `goal_chat_team_lead` 与 3 个成员键；需同步词表 + `settings.yaml` i18n 标签，否则成员只能落 Team `general`（同一模型），Team Lead 也无法在 UI 配置专属模型。

## 4. 未完善项清单（Gap Register）

| 编号 | 优先级 | 未完善项 | 现状证据 | 影响 | 候选处置 |
|---|---|---|---|---|---|
| G-01 | P0 | 成员 role_key 未进 Rust `ROLE_KEYS`（§3） | `team_llm_catalog.rs:32,960,1040,702,853` | 成员真实调用与策略配置均被拒 | FIX-01（179 WP-A） |
| G-02 | P0 | 无真实 provider 端到端验证；测试全部 StubPorts/ScriptedModel；168 设计非目标明示不做真实 provider E2E | 设计 §3；`tests/goal_chat_member_team.rs` | 运行时证据为零；G-01 正说明缺这一层 | 修 G-01 后做最小 E2E（179 WP-C，需费用/环境授权） |
| G-03 | P1 | T4-b 残差测试未补：HTTP 层四路由契约测试、Product-scope 审计断言、R-07/R-08/R-09、N-05 断言批（矩阵并行断言、BudgetExhausted 专项） | `DEV-REVIEW-168-修复轮3-闭环复核-2026-12-27.md`；任务文件 2026-12-27 条目 | 路由 / 审计仅有应用层测试证据 | 179 WP-B |
| G-04 | P1 | 未部署启用：worker 循环开关 `AI_PM_GOAL_CHAT_EXECUTION=off\|on` 默认 off（`apps/ai-pm-worker/src/main.rs:386-395`）；无迁移 0083 上线 / 部署记录 | 源码 + 无部署证据 | 默认不可用 | 179 WP-C / runbook（需单独授权） |
| G-05 | P1 | 前端未承接：协作模式开关、成员参与 chips/抽屉、失败诚实态（OD-2 前端呈现）。`ai-pm-frontend` 当前 main 静态检索无 `collaboration_mode` / `member_team` / `participation` 相关代码；React 线已暂停（DEV-决策-031），Vue 3 线 DEV-TASK-177 仍 Proposed | `ai-pm-frontend main@70f01f4`；DEV-决策-031；DEV-TASK-177 | 用户无法从界面开启 / 看见成员参与 | 179 WP-D 或并入 DEV-TASK-177（按设计 §11 契约 + §12.4 规格） |
| G-06 | P2 | AI 设置角色词表滞后：前端 `LLM_ROLE_KEYS` 只有 7 键；后端 `ROLE_KEYS` 8 键（含 team lead、缺 3 成员键） | `ai-pm-frontend/apps/web/src/api/llm.ts:305-313`；`team_llm_catalog.rs:32` | `goal_chat_team_lead` 与成员键无法在 UI 配置策略 → 恒落 `general` | FIX-01 后端 + 前端词表 / i18n 同步 |
| G-07 | P2 | 成员目录与 plan 提示词双源：`GOAL_CHAT_PLAN_SYSTEM_PROMPT`（`orchestration.rs:674-696`）硬编码三成员 key 与职责描述；`goal_chat.team_member` 目录只用于服务端校验 `enabled` 与注入 role_contract（`member.rs:646`）。新增 / 调整成员需同时改：迁移 CHECK（role_key 枚举）、seed 行、代码常量、ROLE_KEYS、前端词表；无成员管理 API（Alpha 设计即如此） | 源码；设计 §5.1 / §9.2 | 目录与提示词可漂移（改 DB 不改变 plan 可见成员）；新增成员成本高 | FIX-03：由目录生成 plan 提示词成员清单（候选改造，需设计评审）；或在文档明文规定变更清单 |
| G-08 | P2 | 协议登记仍为分支态口径：`protocol/IVP-AI-PM-HTTP-001.md` §8 标题写「分支 feat/dev-task-168-t0-t1 @ d94c356b，base master @ a226774d」、文末「分支未合并前为分支态登记」；合并后未回写 | protocol §8 | 消费方按分支态读数；契约测试缺位（G-03） | FIX-05 文档回写（179 WP-E）；契约测试 179 WP-B |
| G-09 | P2 | 4 条既有编译告警：`member.rs:100`（`PlanWire.reason`）、`member.rs:177`（`display_name_en`）、`member.rs:186`（`product_id`）、`orchestration.rs:660`（`MEMBER_LIFETIME_CALL_BUDGET`） | 修复轮 3 复核 §1 N-03 | 噪声；无功能影响 | 179 WP-F |
| G-10 | P2 | 文档状态口径滞后（多处停在合并前）：DEV-TASK-168 任务文件头 Status 仍为「实现已授权（T0+T1 已派发提示词交 Owner，低价模型执行）…实现分支待实现会话交回」、Authorization 仍写「不合并、不部署」；`docs/开发/任务/README.md:335` 与 `docs/开发/任务/状态-看板.md:286` 行仍为「In Review · Authorized（design only）… T2 应用层续做中」；`docs/设计/README.md:15` 与设计文档头仍为「DESIGN CANDIDATE…待 Owner 验收；实现未授权」。实际：DEV-决策-030 已验收、PR #87 已合并（`05cbe10f`）、T2–T4 评审闭环 PASS、CI run `52017888341` 8/8。168 未标 Completed，也无 Owner 验收记录 | 上述文件与行；DEV-TASK-174 任务文件 | 治理读数失真；后续任务可能基于过期状态决策 | 179 WP-E：由 168 任务线 / 控制会话回写状态并补 Owner 验收记录；本文不代改 |
| G-11 | P3 | 无运行时样本证据：真实 execution 的 context_manifest / member_assignment / participation 输出尚未采集 | 无 | 无运行证据 | 随 179 WP-C 采集 |

## 5. 建议推进顺序（候选，未授权）

1. FIX-01（G-01 / G-06 后端）→ 179 WP-A；
2. 最小真实 provider 端到端验证（G-02 / G-04 / G-11）→ 179 WP-C（依赖 WP-A；涉及费用需 Owner 授权）；
3. T4-b 测试残差（G-03）+ 协议回写（G-08）→ 179 WP-B / WP-E；
4. 前端承接（G-05 / G-06 前端）→ 179 WP-D 或 DEV-TASK-177；
5. 成员目录驱动 plan 提示词（G-07）→ 作为设计候选另行评审；
6. 告警清理与文档回写（G-09 / G-10）→ 179 WP-F / WP-E。

## 6. 需 Owner 决策 / 授权（OD）

- **OD-1**：是否激活 [DEV-TASK-179](../开发/任务/DEV-TASK-179-DEV-TASK-168成员协作残余收口与启用.md)（Proposed），按 WP-A → WP-B → WP-C 顺序推进？
- **OD-2**：真实 provider E2E 是否允许产生实际调用费用？使用哪个 Project / Provider / 模型？（建议：独立测试项目 + 最低价模型 + 单次 execution）
- **OD-3**：成员（及 `goal_chat_team_lead`）模型策略是否本轮就做进前端的 Team / Project AI 设置页（含 i18n）？
- **OD-4**：新增成员（例如 design / task 等）是否走独立任务，以及是否采用「`team_member` 目录驱动 plan 提示词」消除双源？
- **OD-5**：DEV-TASK-168 的状态回写与 Owner 验收记录由谁落（168 任务线自行收尾，或由控制会话代写）？

## 7. 权威性与限制

- 本文是 DRAFT 候选：基于静态读码（`ai-pm master@05cbe10f`、`dev-ai-om main@6f8ea2e`）与已归档评审报告；本次**未运行 ai-pm 测试、未连数据库、未发真实 LLM 请求**。
- G-01 为源码事实；复核路径：`team_llm_catalog.rs:32` 的 `ROLE_KEYS` 与 `:960` / `:1040` 的白名单检查，以及在带 DB 的环境运行一条使用真实 `CatalogMemberTeamPorts` 的解析测试。
- 本文不修改 DEV-TASK-168 任务状态，不构成实现授权。
- 状态口径参照 `docs/认知/README.md`（IMPLEMENTED / PARTIALLY_IMPLEMENTED / DESIGNED / PROPOSED / UNKNOWN）。