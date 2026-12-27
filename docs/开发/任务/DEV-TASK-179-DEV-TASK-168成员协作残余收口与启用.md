# DEV-TASK-179 — DEV-TASK-168 多 LLM 成员协作残余收口与启用准备

- Task ID: `DEV-TASK-179`
- Goal: `DEV-GOAL-001`
- Type: **IMPLEMENTATION (bounded) + VALIDATION + DOCUMENTATION + OPERATIONS RUNBOOK**
- Status: **Proposed**
- Authorization: **Not Authorized** — 仅任务契约登记；激活须 Owner 明确决定（本文档提交不等于授权）
- Last Updated: `2026-12-27`
- Owner: Idevance Project Owner
- Governance Issue: 尚未创建（激活前由 Owner / 控制会话建单并回填）
- Result Directory: `result/DEV-TASK-179/`（激活后创建 README 索引）
- Related: [DEV-TASK-168](DEV-TASK-168-Goal-chat-多LLM成员协作架构与交互设计.md)（来源设计 / 实现）；[残余收口设计 V0.1](../../设计/HCI-01-Goal-chat-多LLM成员协作-实现现状与残余收口设计-V0.1.md)（本任务的设计输入与缺口登记）；[DEV-决策-030](../决策/DEV-决策-030-DEV-TASK-168设计验收OD裁决与后台实现派发-2026-12-26.md)；DEV-TASK-174（V0.4 设计）；DEV-TASK-177（Vue 3 前端线，Proposed）；DEV-决策-031（React 线暂停）
- Source baseline（2026-12-27）：
  - `Idevance/ai-pm` `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 merge；T0–T4 提交链 `26878dbc`…`7f55136f`）
  - `Idevance/dev-ai-om` `main@6f8ea2e99e3fdc0d4fb0dd54981fbc5a54be4a04`（登记时 HEAD）
  - `Idevance/ai-pm-frontend` 本地检出 `main@70f01f4`（仅静态检索）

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
- [ ] AC-179-03：WP-B 测试残差逐项关闭，与 DEV-REVIEW-168 修复轮 3 闭环复核残差清单一一对应。
- [ ] AC-179-04：文档回写与源码事实、评审事实一致（任务 / 索引 / 看板 / 协议）。
- [ ] AC-179-05：不越权（不合并其他 PR、不部署、不改 168 设计语义）。

## 5. Dependencies and risks

- 依赖：Owner 激活与 OD-1…OD-5 裁决；`ai-pm` / `ai-pm-frontend` 写入授权；真实 provider 的环境与费用授权（OD-2）。
- 风险：G-01 修复后成员首次真实调用可能暴露 prompt / 解析新问题（WP-C 保留重试与失败隔离证据）；主线并发（其他任务在改 Goal-chat 路由，每次写入前同步 main）；前端归属（WP-D 可能与 DEV-TASK-177 重叠，按 Owner 划界）。

## 6. Authorization boundary

- 本文件为 **Proposed 登记**：未授权任何代码 / 迁移 / 测试 / 文档状态变更、部署或真实 LLM 调用。
- 激活后允许：各 WP 列明的 `ai-pm` / `ai-pm-frontend` / `dev-ai-om` 变更；禁止：合并未授权 PR、部署共享 / 生产环境、真实计费调用（除非 OD-2 单独授权）、修改已验收设计语义。
- 授权来源：Owner 激活指令 + 本任务文件修订记录。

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