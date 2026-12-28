# DEV-TASK-181 — CUT 创建/分发与 AI 团队认知角色源码分析（Idevance/ai-pm）

- Task ID: `DEV-TASK-181`
- Goal: `DEV-GOAL-001`
- Type: **ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW**（分阶段；设计须经独立评审与 Owner 批准后才进入实现）
- Status: **In Progress**（WP-A 设计基线已获 Owner 批准；D34-3 授权 WP-B / WP-C 实现）
- Authorization: **Owner Authorized — WP-A 已完成；WP-B/WP-C 实现授权（[DEV-决策-034](../决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md) D34-2 / D34-3）**；全程仅实现分支 + Draft PR，不合并、不部署（D34-5）；AMP-1 已按 D34-4 冻结（CUT 基线 §15）
- Last Updated: `2026-12-28`
- Owner: Idevance Project Owner
- Target repository: [`Idevance/ai-pm`](https://github.com/Idevance/ai-pm)
- Governance Issue: [#74](https://github.com/Idevance/dev-ai-om/issues/74)
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-181/`（激活后创建 README 索引）
- Related: [CUT 协议基线 V1](../../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（`IVP-AI-PM-COGNITION-CUT-001`）· [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md)（**已批准 0.1.1**）· [IVP-AI-PM-PROJC-CUT-001](../../../protocol/IVP-AI-PM-PROJC-CUT-001.md)（**已批准 0.1.0**）· [IVP-AI-PM-CANDIDATE-INTAKE-001](../../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md)（Draft 0.2.7，未启用）· 姊妹任务 [DEV-TASK-180](DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)（congition 侧 CUT 客户端 SDK 与 KB/ProjC CUT 消费）
- Source baseline（2026-12-27 实读）：
  - `Idevance/ai-pm` `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`
  - `Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`
  - `Idevance/dev-ai-om` `main@067b4ffda41f65919aa76af1e809471461cfef7d`（登记时 HEAD）

> **Owner 方向（2026-12-27 会话记录）：**「路径应该是 ai 团队的某个角色，分析源码，生成 CUT 然后调用 congition 项目的 sdk 通知 kb/pc/projC 的服务」；「CUT 是 congition 的通信模式，就是 client 发起 cut（Cognition Update Task），用于通知 PC/KB/ProjC 需要更改了」。Owner 对「一条 congition（CUT SDK + ProjC CUT 消费 + KB 服务）+ 一条 ai-pm（CUT 创建/分发 + 认知角色源码分析出 CUT）」两线立项方案答复「同意」。

> **登记状态说明（2026-12-27）：** 本次仅登记任务契约，未收到设计派发或实现授权；保持 `Proposed / Not Authorized`。登记、Issue 创建与文档提交均不构成代码实施授权。

> **激活记录（2026-12-28）：** Owner 会话回复「授权」：任务激活，派发 WP-A 设计前置（设计候选 + 独立评审请求），Governance Issue [#74](https://github.com/Idevance/dev-ai-om/issues/74)。实现（WP-B/WP-C）不在本次授权内。

> **批准记录（2026-12-28）：** Owner 正式批准设计候选 V0.2 为设计基线（[DEV-决策-034](../决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md) D34-2，批准对象为 DEV-REVIEW-152 确认的最终候选 blob `d3490b00`）；同时确认三服务共用同一套 CUT 通信机制、差异仅在域内处理（D34-1）。批准不等于实现授权；D34-3 已由 Owner 确认「一起实施」：授权 **WP-B（CUT 领域与分发实现）** + **WP-C（AI 团队 `project_cognition` 角色与源码分析出 CUT 草案）**；AMP-1 按 D34-4 冻结；合入门禁仅实现分支 + Draft PR，不合并、不部署（D34-5）。

> **权威边界提醒：** `CUT-PROTOCOL-BASELINE-V1` 规定 CUT 身份/内容生命周期、用户确认记录、冻结、分发跟踪归 AI-PM；KB / PC / ProjC 各自独立决策与消费；AI-PM 不预选目标服务。若 Owner 的方向意在调整该权威划分，应先以决策记录变更，不在本任务中私改基线。CUT 的客户端 SDK 与三服务消费端由 congition 提供（见 DEV-TASK-180）；本任务是 AI-PM 侧的 CUT 权威方与发起方。

## 1. Objective

在 `Idevance/ai-pm` 补齐「AI 团队认知角色分析源码 → 产出 CUT 草案 → 用户逐条确认/冻结 → AI-PM 向 KB / PC / ProjC 全量分发（调用 congition CUT 客户端 SDK）→ 终态回调与跟踪」整条链路：落地 CUT 领域对象与生命周期，并让 13 角色目录中的认知角色（`project_cognition` / `product_cognition` / `knowledge_manager` 之一，设计阶段定）具备源码分析并产出带证据 CUT 草案的执行能力。

## 2. Current state（2026-12-27 实读核查）

- `ai-pm/master@05cbe10` **没有任何 CUT 代码**：migrations 无 CUT 表；无 CUT 领域对象、创建/确认/冻结/分发/回调接收/Task 请求接收实现；无 cognition SDK/client 调用代码。
- Goal-chat handoff：`cut_id` 恒为 null（`crates/pm-application/src/goal_chat/lifecycle.rs:11`；`apps/pm-api/tests/pm_goal_chat_s45.rs:380`）；Candidate Intake receiver 不在 Alpha（`migrations/0076_goal_chat.sql:24,390`；协议 Draft 0.2.7 未启用）。
- AI 团队角色：13 角色目录含 `product_cognition` / `project_cognition` / `knowledge_manager`（`docs/project-ai-team-v2/ai-pm-project-ai-team-v1-review-draft-01-boundary-positioning-organization.md:197-203`），但种子只有 5 个 `role_key`：`project_manager` / `requirement_analyst` / `architect` / `developer` / `tester`（`crates/pm-domain/src/ai_role.rs:59-65`）；认知角色无模板、无启用行、无执行体。
- 旧「读仓库快照 → 生成 KB digest / PC / ProjC 提案」实现（`crates/pm-ai/src/snapshot_model.rs`、`crates/pm-application/src/analysis_report.rs` 等）已于 2026-12-17 退役提交 `194f2b4` 与迁移 `0067_retire_kb_pc_projc.sql` 删除（`kb` / `pc` / `projc` / `platform` schema 物理删除）；不得复活旧 schema。
- congition 侧现状：无 CUT 客户端 SDK；仅 `pc-service` 有 CUT 消费 HTTP 面（且域处理为接缝）；`projc-service` 无 CUT 消费；无 `kb-service`（详见 DEV-TASK-180 §2）。

## 3. Scope

### WP-A（设计前置，先行）

1. **CUT 领域对象与生命周期设计**：CUT 身份与不可变内容、草案 → 用户逐条确认 → 冻结 + SHA-256 payload digest（与已批准 PC / ProjC 线路契约同一摘要口径）→ 向三服务逐服务 reserve / submit 的分发编排 → 终态回调接收（幂等）→ 服务发起 Task 请求接收；审计、可观测性与状态边界（AI-PM 不管理服务内部 processing 进度）。
2. **「AI 团队认知角色 + 源码分析 → CUT 草案」设计**：
   - 角色取用：13 角色目录中的 `project_cognition` / `product_cognition` / `knowledge_manager`（选型与是否需要扩展 Role Catalog / seed 角色）；
   - 执行载体：在何种运行单元中做源码分析并产出 CUT 草案（例如项目 AI 团队 Task 执行 / Goal-chat 讨论 / Harness-via-MCP），与现有 Role Catalog / V2 启用机制的接入；
   - 证据约束：草案须带证据引用（仓库/提交/文件/行），证据必须可核验，不得虚构；
   - 用户确认门：LLM / 角色产出仅为草案，必须用户逐条确认；LLM 不得代为确认。
3. **边界设计**：与 Goal-chat 候选材料交接 / Candidate Intake 的关系（是否纳入本任务、何时启用）；与 `ai.cognition_*` / `discovery` 等遗留认知机制的关系（不得写已删 schema）；与 DEV-TASK-180 SDK 的调用接口。
4. 产出：设计候选 → 独立评审 → Owner 批准。**批准前不进入实现。**

### WP-B（设计批准后另授权）CUT 领域与分发实现

- `ai-pm` 内 CUT 持久化（迁移）、领域服务、应用接口；用户确认门；冻结 payload 与 digest；全量分发三服务（不预选、不过滤；`discarded` 是正常结果）；分发状态跟踪；终态回调接收幂等；Task 请求接收（协议双方已定部分）；审计与 worker 运行（沿用 worker 既有模式）。
- 分发客户端接线：调用 congition 的 CUT 客户端 SDK（DEV-TASK-180 交付后接线；此前使用测试替身，不得手写协议偏离已批准契约）。

### WP-C（设计批准后另授权）AI 团队认知角色与源码分析出 CUT 草案

- 角色接入：`role_key` 进入种子 / Rust 白名单 / 能力目录（`ai.ai_executor_capability` ∩ `ai.project_agent_member` 解析口径不变）。
- 源码分析执行：分析仓库源码 / 仓库事实，产出带证据的 CUT 草案（候选，不自动确认）；证据过滤与事实边界（对齐旧 snapshot 分析的 evidence 过滤教训）。

## 4. Non-goals

- 不修改 `congition` 仓库代码（CUT SDK、KB/ProjC 消费端归 [DEV-TASK-180](DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)）；
- 不写 KB / PC / ProjC 权威 Markdown/Git 事实，不做领域决策、去重、冲突解决；
- 不预选 / 过滤目标认知服务；不自动确认 CUT；不跳过用户确认门；
- 不修改已批准协议语义（如需修订走协议修订提案）；
- 不复活旧 `kb` / `pc` / `projc` schema 或旧快照分析链；
- 不合并未授权 PR、不部署、不操作生产数据。

## 5. Deliverables

1. WP-A：CUT 领域/生命周期设计候选；AI 团队认知角色 + 源码分析出 CUT 草案的设计候选；独立评审与 Owner 批准记录。
2. WP-B / WP-C 实现分支（迁移 + 领域 + 应用 + API + worker + 角色接入）+ 对话/任务链路测试与证据。
3. `result/DEV-TASK-181/` 证据归档（README 索引、精确 commit、测试/CI 结果）。
4. 独立评审报告与 Owner 验收记录。

## 6. Verification baseline

- **Source baseline**：`Idevance/ai-pm` `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（登记时实读）；激活时须重新核验并钉住当时精确 HEAD。
- **Behavior / contract baseline**：`CUT-PROTOCOL-BASELINE-V1`（Proposed 行为基线）、`IVP-AI-PM-PC-CUT-001 0.1.1`、`IVP-AI-PM-PROJC-CUT-001 0.1.0`；不变量：CUT 身份/内容生命周期与用户确认归 AI-PM；每条 CUT 由用户逐条确认；确认后冻结并计算摘要；向三服务全量分发；三服务各自独立决策；无跨服务事务/全局回滚。
- **Test baseline**：ai-pm workspace 现有相关测试与迁移测试（激活时核实命令与基线）；新增 CUT / 角色 / 源码分析链路的单元、集成、契约与迁移测试。
- **Coverage matrix**：正常路径 / 未确认不可分发 / 摘要不一致 / 幂等回调 / 重试 / 权限与租户隔离 / 并发 / 迁移兼容 / 角色解析与启用；逐项在激活时标记 Applicable 或 N/A 并给理由。
- **Exit criteria**：设计经独立评审 + Owner 批准；实现经独立评审闭环 + 测试绿 + Owner 验收。
- **Baseline provenance**：2026-12-27 实读 `ai-pm/master@05cbe10`、`congition/main@f8b748b`、`dev-ai-om/main@067b4ffd`；未执行运行态验证，均为源码/文档证据。

## 7. Acceptance criteria

- [ ] WP-A 设计候选经独立评审并获 Owner 批准（含角色选型、执行载体、证据约束、与 Goal-chat/Candidate Intake 的边界）。
- [ ] CUT 领域对象与生命周期完整：用户逐条确认门、冻结与 digest、三服务全量分发（不预选）、回调幂等接收、Task 请求接收，测试证据齐全。
- [ ] 至少一个 AI 团队认知角色具备源码分析能力并可产出带证据的 CUT 草案（不自动确认），有端到端测试/演示证据。
- [ ] 分发客户端按 congition SDK 契约接线（SDK 交付前不得自造协议偏离）。
- [ ] 独立评审完成且 BLOCKER/MAJOR 闭环；测试证据、结果归档、任务状态同步。
- [ ] 残留未知、限制与后续工作显式记录。

## 8. Dependencies and risks

- **Dependencies**：[DEV-TASK-180](DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)（congition CUT 客户端 SDK + KB/ProjC 消费端）；Owner 对 WP-A 设计的批准；`IVP-AI-PM-PC-CUT-001` / `IVP-AI-PM-PROJC-CUT-001` 已批准；KB 边界协议若未就绪，KB 分发可用契约替身验证但不得伪称已联调。
- **Risks / blockers**：KB CUT 契约与 KB 服务尚不存在（KB 边只能后置）；AI 角色执行载体与现有 Role Catalog / Goal-chat / Task 执行的边界未定；`ai-pm` 正处 Goal-chat V0.4 迁移窗口（DEV-TASK-176），并行改动冲突需协调；不得复活已退役 `kb`/`pc`/`projc` schema。

## 9. Authorization boundary

- **Authorized actions（2026-12-28 起，DEV-决策-034 D34-3）**：
  - dev-ai-om：治理/协议/设计登记提交（main 直推）。
  - `Idevance/ai-pm`：**WP-B** 实现 CUT 持久化（迁移 ≥ 开工时最大编号）、领域服务、应用接口、用户确认门（LLM 严格版本守卫）、冻结 payload 与 digest、三服务全量分发、worker、回调接收幂等、Task 请求接收与承接 Project 解析、审计（按 V0.2 与 AMP-1；SDK 交付前用测试替身 Transport，不手写偏离已批准协议的线路）；**WP-C** 实现 `project_cognition` 角色接入（模板行 + `AI_ROLE_TEMPLATE_SEED_KEYS` + 下游 role_key CHECK + `ensure_project_ai_roles` 回填 + `default_definition`）与 worker 侧 `git_access`/`repo_facts` + 每成员独立 LLM 的只读源码分析出 CUT 草案（证据五态校验、quote 规范化 golden vectors、不自动确认）。
  - 仅实现分支 + Draft PR，保留测试/CI 证据；不合并、不部署（D34-5）。
- **Prohibited actions**：合并任何 PR；部署/发布；操作生产数据；修改已批准协议语义（PC 0.1.1 / ProjC 0.1.0 / KB 0.1.1 与 CUT 基线已批准语义）；复活旧 `kb` / `pc` / `projc` schema 或旧快照分析链；写 KB / PC / ProjC 权威事实；实现 DEV-TASK-180 的 WP-D（KB 服务）——本轮仅设计；不自动确认 CUT、不跳过人类确认门。
- **Authorization source**：Owner 2026-12-28「授权」（WP-A 设计前置）；Owner 2026-12-28 批准 V0.2（D34-2）并确认实施授权选项（DEV-决策-034 D34-3：ai-pm WP-B+WP-C；D34-4 AMP-1 冻结；D34-5 仅分支+Draft PR）。
- **Stop conditions**：发现与 CUT 基线或已批准协议语义冲突无法在任务内消化；需要变更 Owner 已批准决定；发现涉及其他仓库写权限边界。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | 控制会话 | 任务立项登记（Proposed / Not Authorized） | 本文件；dev-ai-om main 提交 |
| 2026-12-28 | 控制会话 | Owner「授权」→ 激活并进入 WP-A 设计前置（In Progress）；Governance Issue 建单 | Issue [#74](https://github.com/Idevance/dev-ai-om/issues/74)；激活登记提交 |
| 2026-12-28 | 控制会话（WP-A 设计候选稿） | WP-A 产出：CUT 创建/分发与认知角色源码分析设计候选 V0.1（含 AMP-1 payload 内容模型候选文本）；设计索引登记 | `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.1.md`；`docs/设计/README.md`；提交 `bb1c4b88` |
| 2026-12-28 | 控制会话（WP-A 自检修订 + 评审请求） | 自检修订：ai-pm 基线刷新为 `origin/master@a47db0d5`（PR #88 已合入；迁移 `0082`/`0083` 进主线，`role_key` 无枚举 CHECK / `category` 8 枚举 CHECK，种子仍 5 个）；`cut_dispatch` 状态表述改「基线 §7 五态 + 本地前置态」；角色目录证据改为完整文件名与行号；登记独立评审请求 `DEV-REVIEW-149`（目标 blob `af04a5d4` @ 自检修订 `8321a948`）并建结果归档索引 | 提交：自检修订 `8321a948` + 评审请求登记提交；`docs/开发/评审/DEV-REVIEW-149-CUT-SDK与KB-CUT及ai-pm-CUT设计候选-独立评审-请求-2026-12-28.md`；`result/DEV-TASK-181/README.md`；待独立评审方执行 |
| 2026-12-28 | 控制会话（评审归档） | 独立评审报告归档：本任务设计候选裁决 **CHANGES REQUIRED**（AI-MAJOR-1 Task 落库/承接 Project 缺口、AI-MAJOR-2 回执唯一首终态与追加日志矛盾、AI-MAJOR-3 LLM 复核无强制守卫、AI-MAJOR-4 角色接入遗漏下游 role_key CHECK/项目引导/定义载体；6 MINOR + AMP 4 项）；作者抽验关键事实成立 | `result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`；提交 `bccfa8d6` |
| 2026-12-28 | 控制会话（WP-A 修订轮 1） | 按评审处方出修订轮 1（**V0.2**）：§2.5 新增服务发起 Task 承接 Project 落库模型（复用 `delivery.task`、三级解析、fail-closed 403、Q-11）；`cut_dispatch` 条件 UPDATE 首终态 + 追加式 `cut_callback_delivery`；`draft_revision`/`user_edited_revision`/`llm_reviewed_revision` LLM 复核守卫；角色接入 4 项清单（下游 role_key CHECK、`ensure_project_ai_roles` 回填、`default_definition`）；各表 `tenant_id`；证据五态+quote 规范化+override 审计；执行载体能力缺口二选一；事实归因纠正（s45:381、`f4b990cc`、`0001:3542-3546`、fencing 三元）；AMP-MINOR 1–4 | 修订提交 `2e1c2a12`（索引 `a71bb75d`）；`docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`；`result/DEV-TASK-181/README.md`；登记**定向复核请求 `DEV-REVIEW-150`**（目标 blob `d7f8b56f` @ `2e1c2a12`）；待独立评审方**定向复核** + Owner 批准 |
| 2026-12-28 | 控制会话（复核归档） | 独立评审方交付 DEV-REVIEW-150 定向复核报告并归档：本任务设计候选 V0.2 裁决 **CHANGES REQUIRED**（AI-MAJOR-3 守卫用 `llm_reviewed_revision >= user_edited_revision` 未严格等于 `draft_revision`；`unable` 拼写应为 `unverifiable`；0082 迁移归因应为 DEV-TASK-156 `3bf5ffe1`；AI-MINOR-3 执行载体仍待二选一） | `result/DEV-TASK-180/DEV-REVIEW-150-独立评审复核报告-2026-12-28.md`（blob `2b138602`）；归档提交 `03b6cef8`；复核建议非 Owner 批准、非实现授权 |
| 2026-12-28 | 外部会话 + 控制会话（判后定向修订轮 2） | 按 DEV-REVIEW-150 处方定向修订 V0.2（仅本文件）：外部授权会话提交 `81e553cf` 把 confirm/CHECK 守卫改为严格 `llm_reviewed_revision = draft_revision`、`unable`→`unverifiable`、§1 归因分开；控制会话核验发现并补全遗留：§6 Q-6 迁移归因、§5 WP-B 守卫测试用例（旧复核不得确认新版本/刷新递增即失效）、`llm_reviewed_revision <= draft_revision` 一致性 CHECK、§8 变更历史记注 | `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`（blob `8611b7ef`）；提交 `81e553cf` + `03b6cef8`；待独立评审方**短轮复核**（仅 AI-MAJOR-3 + 新增事实错误）+ Owner 批准 |
| 2026-12-28 | Owner + 控制会话（Q-3/Q-11 裁决记录） | **Owner 裁决（DEV-决策-033，Owner 会话回复「3./4. 按照你推荐」）**：D33-3 **Q-3 执行载体采用 (a) ai-pm worker 侧 `git_access`/`repo_facts` + 每成员独立 LLM 分析**（不采用 pm-mcp 暴露；外部 Harness 不承担）；D33-4 **Q-11 承接 Project 采用 §2.5 选项 a**（复用 `delivery.task` 不放宽约束；`project_id` > `product_id` 映射 > `(tenant, service)` 默认承接配置；fail-closed 403；初始 `draft`；默认配置并入 Q-8「服务 × 租户」配置模型，管理面随 WP-B 设计评审）。同步更新 §2.5、§3.2、§6 Q-3/Q-11 与变更历史 | [DEV-决策-033](../决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md)（blob `f3cc9732`）；提交 `102c1890`；V0.2 新 blob `c1c2a4c5`；WP-B/WP-C 实现仍未授权；AMP-1 仍未冻结 |
| 2026-12-28 | 控制会话（短轮复核归档 + AI-MINOR-151-1 修正） | 独立评审方交付 **DEV-REVIEW-151** 短轮复核报告并归档：AI-MAJOR-3 / AI-MINOR-NEW-1 / AI-MINOR-NEW-2 均 **CLOSED**；D33-3/Q-3、D33-4/Q-11 与 DEV-决策-033 一致；AMP-1/WP-B/WP-C 边界符合；总体 **CHANGES REQUIRED** 仅因新发现 **AI-MINOR-151-1**（MINOR，非阻断：标题仍「修订轮 1」、§7 仍写 KB-CUT Draft 0.1.1）。控制会话按处方修正 V0.2：标题修订轮 1→2；§7 配套协议状态更新为 KB-CUT = **Approved 0.1.1**（D33-1）、SDK V0.2 = Owner 已接受设计基线（D33-2）；状态头与 §8 变更历史补记；不改设计语义与协议正文 | `result/DEV-TASK-180/DEV-REVIEW-151-独立评审复核报告-2026-12-28.md`（blob `219542b2`）；评审钉 `e3743d3b`（V0.2 blob `c1c2a4c5`）；归档与修正提交 `013192c7`；V0.2 新 blob `d3490b001b8cc8a04d87899b21025d26c2e0e568`（短 `d3490b00`）；**待独立评审方确认最终 blob 后报 Owner 批准**；WP-B/WP-C 实现仍未授权；AMP-1 仍未冻结 |
| 2026-12-28 | 控制会话（DEV-REVIEW-152 归档） | 独立评审方交付 **DEV-REVIEW-152 最终 blob 确认报告**并归档：**APPROVE — ALL CHECKS PASS**；目标 blob `d3490b001b8cc8a04d87899b21025d26c2e0e568` 与期望一致；`013192c7` 相对 `e3743d3b` 仅改目标设计文件（5+/4−：标题、状态记录、§7 配套协议状态、变更历史）并新增 151 归档报告，设计正文与守卫语义未变；AI-MINOR-151-1 两处闭环；AMP-1 未冻结、WP-B/WP-C 未授权、未复活旧 `integration.intake_task`、Q-3/Q-11 裁决一致。报告状态：`APPROVE — FINAL BLOB CONFIRMED — PENDING OWNER APPROVAL` | `result/DEV-TASK-180/DEV-REVIEW-152-最终blob确认-2026-12-28.md`（blob `721fa13e`）；归档提交 `dbd67edd`；**ai-pm 候选 V0.2 仍为 Draft，待 Owner 正式批准**；评审确认不构成 Owner 批准或实现授权；AMP-1 未冻结、WP-B/WP-C 未授权 |
| 2026-12-28 | Owner + 控制会话（设计基线批准） | **Owner 正式批准 ai-pm CUT 设计候选 V0.2 为设计基线（DEV-决策-034 D34-2）**：批准对象为 DEV-REVIEW-152 确认的最终候选 blob `d3490b00`；同时确认三服务共用同一套 CUT 通信机制、差异仅在收到 CUT 后的域内处理（D34-1）；原则同意「一起实施」（D34-3，精确实施授权范围/AMP-1 处置待 Owner 确认后另记）。V0.2 状态头、§7、§8 与索引更新为 DESIGN BASELINE APPROVED，设计正文与守卫语义未改 | [DEV-决策-034](../决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md)（blob `49c55250`）；`docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`（批准后 blob `caeecebb`）；提交 `e049ac3e`（已推 main）；**批准 ≠ 实现授权**（WP-B/WP-C 实施授权待登记）；AMP-1 未冻结 |
| 2026-12-28 | Owner + 控制会话（实施授权确认） | Owner 通过选项确认：**授权 ai-pm WP-B + WP-C 实现**；AMP-1 按 V0.2 §4 冻结；合入门禁仅实现分支 + Draft PR，不合并、不部署。登记为 **DEV-决策-034 D34-3/D34-4/D34-5**；同步更新本任务授权边界与 `protocol/CUT-PROTOCOL-BASELINE-V1.md` §15（AMP-1 V1.0） | [DEV-决策-034](../决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md)；`protocol/CUT-PROTOCOL-BASELINE-V1.md` §15；本任务授权边界已更新；**不合并、不部署** |

## 11. Status log

- 2026-12-27: Created as **Proposed / Not Authorized**。Owner 同意两线立项（congition / ai-pm），仅登记任务契约，未授权执行。Actor：控制会话。
- 2026-12-28: **In Progress（WP-A 设计前置）**。Owner「授权」激活任务并授权 WP-A 设计候选产出；实现（WP-B/WP-C）未授权。Actor：控制会话 / Owner。
- 2026-12-28: WP-A 设计候选已产出，完成作者自检修订并登记**独立评审请求 DEV-REVIEW-149**（目标 blob `af04a5d4`，钉定于自检修订提交 `8321a948`）；待独立评审报告 → 按结论修订 → 报 Owner 批准。Actor：控制会话。
- 2026-12-28: DEV-REVIEW-150 定向复核报告归档：本任务设计候选 V0.2 裁决 **CHANGES REQUIRED**（AI-MAJOR-3 守卫未严格等于 `draft_revision`；`unable` 拼写；0082 归因；AI-MINOR-3 仍待 Owner 选执行载体）；按处方完成**定向修订轮 2**（`81e553cf` + 控制会话补全 `03b6cef8`，blob `8611b7ef`），**待独立评审方短轮复核 + Owner 批准**；实现仍未授权。Actor：控制会话。
- 2026-12-28: **Owner 裁决 Q-3 / Q-11（DEV-决策-033 D33-3/D33-4）**：执行载体采用 (a) worker 侧 `git_access`/`repo_facts` + LLM；承接 Project 采用 §2.5 选项 a、默认配置并入 Q-8 配置模型、管理面随 WP-B 设计评审。V0.2 记录更新（提交 `102c1890`，blob `c1c2a4c5`）；仍为 **Draft 设计候选，待短轮复核 + Owner 批准**；WP-B/WP-C 实现未授权；AMP-1 仍未冻结。Actor：控制会话 / Owner。
- 2026-12-28: **DEV-REVIEW-151 短轮复核**：三项定向修订全部 CLOSED、Owner 裁决 Q-3/Q-11 记录一致、无越界；仅新发现 AI-MINOR-151-1（MINOR：标题「修订轮 1」、§7 KB-CUT 仍写 Draft 0.1.1）→ 总体 CHANGES REQUIRED。控制会话已按处方修正（提交 `013192c7`，最终候选 blob `d3490b00`）并归档报告（`219542b2`）；**待独立评审方确认最终 blob 后由 Owner 决定是否批准**；WP-B/WP-C 实现仍未授权；AMP-1 仍未冻结。Actor：独立评审方 / 控制会话。
- 2026-12-28: **DEV-REVIEW-152 最终 blob 确认报告归档：APPROVE — ALL CHECKS PASS**（目标 blob `d3490b00` 一致；AI-MINOR-151-1 闭环；语义与授权边界无回归）；报告状态 `APPROVE — FINAL BLOB CONFIRMED — PENDING OWNER APPROVAL`；ai-pm 候选 V0.2 仍为 **Draft**，**待 Owner 正式批准**；WP-B/WP-C 实现未授权；AMP-1 未冻结。Actor：独立评审方 / 控制会话。
- 2026-12-28: **Owner 正式批准 ai-pm CUT 设计候选 V0.2 为设计基线（DEV-决策-034 D34-2）**；D34-1 确认三服务共用同一套 CUT 通信机制、差异仅在域内处理；D34-3 原则同意「一起实施」，精确实施授权范围/AMP-1 处置待 Owner 确认后另记。批准记录仅更新状态头/§7/§8/索引，设计正文未改；**批准 ≠ 实现授权**，WP-B/WP-C 实施授权生效前不得启动实现；AMP-1 仍未冻结。Actor：Owner / 控制会话。
- 2026-12-28: **Owner 确认实施授权（DEV-决策-034 D34-3/D34-4/D34-5）**：授权 ai-pm **WP-B（CUT 领域与分发）+ WP-C（project_cognition 角色与源码分析）** 实现；AMP-1 按 V0.2 §4 冻结（CUT 基线 §15）；仅实现分支 + Draft PR，不合并、不部署。Actor：Owner / 控制会话。

## 12. Completion / closure

实现经独立评审闭环 + 测试/CI 证据 + Owner 验收后标记 Completed；任何代码实现须在 Owner 明确授权及 WP-A 设计批准后开始。