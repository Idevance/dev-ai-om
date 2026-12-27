# DEV-TASK-174 — 源码与验证基线审计报告

> **修订轮 6 历史状态标注（2026-12-27）**：本文件为原轮只读源码审计基线，保留作历史证据，不重写审计结论。其中 `Idevance/frontend` React/PR #7/DEV-TASK-165/167 相关基线仅为当时历史背景，已被 DEV-决策-031/032 supersede，不得列为 Vue 3 `Idevance/ai-pm-frontend` 实现依赖或能力证据。当前前端方向项目级权威为 DEV-决策-032 D32-3。

- 日期：2026-12-27
- 状态：**DRAFT — DEV-TASK-174 交付候选（历史审计基线；修订轮 6 加注）**
- 审计方式：只读（`git show/ls-tree/grep <sha>` + `gh` 只读查询 + 审计子代理×3）；未修改任何实现仓库；未 checkout 未建分支。
- 结论速览：任务契约 §4 全部钉定基线**零漂移**；Goal-chat 实现面已完整定位；PR #82 陈旧 OPEN（内容已全量在 master）；frontend PR #7 Draft 未合并；CI 绿基线三条全部复核一致。

## 1. 基线核验矩阵（任务契约 §6 要求的开局核验）

| 基线项 | 契约钉定值 | 实测值 | 漂移 |
|---|---|---|---|
| dev-ai-om main（准备时） | `bb81434ad5b7c61b2844c1ce0031cb055464f837` | 提交在库（本地执行分支快进至 `27e8b142c023dfb800d291534de1ffc99dd708be`，含任务契约与 174 归档创建提交） | 无（任务契约本身即权威；main 后续推进均为他任务文档，174 相关文件与本任务钉定对象无变化） |
| V0.4 accepted candidate | blob `c7a42492…` @ commit `a9b115f9…` | 提交在库；accepted blob 经 PR #65 分支对象验证 | 无 |
| V0.4 当前 live blob | blob `331f752224e0f5ac849b6ea21ef606473287f8d4` @ `35cc5316…` | `git show 35cc5316:<V0.4 路径>` 提取后 `git hash-object` = `331f7522…` 逐字节一致 | 无 |
| ODR | blob `cce8a78c…` @ `e3f1b8f4…` | 同法验证 = `cce8a78c…` 一致 | 无 |
| PR #65（V0.4 载体） | OPEN / Draft / unmerged，head `e3f1b8f4` | gh：OPEN/draft:true，headRef `docs/dev-task-173-minor-remediation`@`e3f1b8f4` | 无 |
| ai-pm master | `05cbe10f7d5f5ba563361345653bb682d8cdc5db` | `origin/master` = `05cbe10f`（rev-list 0 漂移）；该提交 = merge of PR #87 | 无 |
| ai-pm PR #87 | MERGED；CI `52017888341` 8/8 绿 | gh：MERGED 2026-12-26T22:25Z；run `52017888341` = completed/success @ head `05cbe10f`（本次实核） | 无 |
| ai-pm PR #82 | OPEN legacy stacked；不得作为基线 | gh：OPEN，head `8c22f543`（base `feat/goal-chat-alpha-s1-foundation`）；**本地历史核验：head 为 master 祖先**（见 §6） | 无（状态与契约一致；内容包含关系为本审计新证） |
| frontend main | `1943af3de255cc8d052484d6cfa2ec4a38880a7e`（README-only） | `origin/main` = `1943af3d`（0 漂移）；树内容=README-only（子代理核验） | 无 |
| frontend PR #7 | OPEN / Draft @ `68ee9f13…`；CI 两 run 绿 | gh：OPEN/draft:true，base main；runs `52026732751`/`52026726757` = success @ head `68ee9f13`（本次实核） | 无 |
| HTTP 协议 blob | `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c` | `main:protocol/IVP-AI-PM-HTTP-001.md` = `8dd62214…` | 无 |
| pc-platform main | `5c623372496fa97e7eebe88aea4297ef202d4ab3` | 本地锚仓库 HEAD = `5c623372`，工作树干净；`objects/` 15 条正式条目在位 | 无 |

## 2. ai-pm 工作区与 Goal-chat 代码面（@ `05cbe10f`）

- 布局：`crates/{pm-domain, pm-application, pm-infrastructure, pm-ai, pm-mcp, idevance-sem-sdk, idevance-artifact-client}` + `apps/{pm-api, pm-worker, ai-pm-worker, ai-pm-runner}`。
- **Goal-chat 全部落在 `crates/pm-application/src/goal_chat/`（服务层裸 SQL，无独立 repo 层；workspace 禁 `query!` 宏）+ REST 面 `apps/pm-api/src/pm_goal_chat.rs`（router 挂载于 `routes.rs:399`）+ worker 循环 `apps/ai-pm-worker/src/main.rs:388–448`（env 门 `AI_PM_GOAL_CHAT_EXECUTION` / `AI_PM_GOAL_CHAT_COGNITION_REFRESH`）。`pm-domain`/`pm-infrastructure` 零 goal-chat 代码。**
- 模块：mod.rs（聚合/归属/追加/fork/可见性 resolver）、execution.rs（claim/lease/fencing/finalize）、orchestration.rs（单/多成员编排、TeamEnvelope、manifest 落账）、member.rs（member_team DAG）、workspace.rs（Goal/Output）、cognition.rs / refresh.rs / domain_object.rs / activation.rs / discovery.rs / lifecycle.rs（complete/cancel/handoff）/ ops.rs（★4 读/取消/协作模式）/ fingerprint.rs（RFC 8785 JCS SHA-256 指纹 + 8 单测）。

## 3. 数据库迁移（goal-chat 相关 4 个；总链 0001–0083）

| 迁移 | 内容要点（本设计处置） |
|---|---|
| `0076_goal_chat.sql` | schema goal_chat + 10 表：goal_chat（current_subject_id NOT NULL + deferred FK；owner XOR；status CHECK）、main_conversation（one-per-goal-chat UNIQUE + next_sequence）、subject（parent+fork 成对 CHECK；`uq_subject_single_root` 部分唯一索引；status active/inactive）、goal（五字段 pending/confirmed）、message（conversation_id+subject_id 双 NOT NULL；`uq_message_sequence`；user/team_reply CHECK 矩阵；`uq_message_client_submission`；`uq_message_one_team_reply_per_execution`）、execution（conversation+source_subject+source_message 锚；claim_generation/lease 四元组；status CHECK 矩阵；`uq_execution_one_per_source_message`；`uq_execution_one_active_per_subject`）、context_manifest（call_no 唯一 + fingerprint 32B）、output（source_subject_id NOT NULL；maturity draft/confirmed）、output_source、handoff（fingerprint + state prepared/submitted）→ **本设计全部重锚定/替换（物理模型候选 §2/§4）** |
| `0077` / `0078` | subject.cognition_digest(+version)、subject_domain_object_activation、cognition_refresh（独立 claim/lease）→ **保留；FK 随 subject 列改名随迁** |
| `0083_goal_chat_member_collaboration.sql` | ai 系 role_key 词汇扩 4 个 goal_chat 键；`goal_chat.team_member` 种子 3 行（**无管理 API，设计 §5.1 明示**）；goal_chat.collaboration_mode；execution.deadline_at；member_assignment（DAG depends_on/status/usage）；manifest 用量列 → **全保留（物理模型候选 §3 兼容边界）** |
| `0079_task_owner_execution_context.sql` | Task 域 owner XOR（delivery.task）——非 goal-chat 表，**零触碰**（本设计边界声明） |

## 4. Goal-chat REST 面（27 路由 @ `pm_goal_chat.rs`；★ = PR #87 新增）

创建/聚合：`POST /v1/pm/goal-chats`、`GET /v1/pm/goal-chats`、`GET /v1/pm/goal-chats/{id}`；
Subject：`GET .../subjects`、`POST .../subjects`（fork 语义）、`POST .../subjects/{sid}/select`（current-subject 切换）、`GET .../subjects/{sid}/messages`；
消息：`POST .../messages`（body 含 subject_id）；
Goal：`GET/POST .../goals`、`PUT .../goals/{gid}`、`POST .../goals/{gid}/confirm`；
Output：`POST .../outputs`、`GET/PUT .../outputs/{oid}`、`POST .../outputs/{oid}/retain`、`GET /v1/pm/goal-chat-outputs/discover`；
Workspace/Domain Context：`GET .../subjects/{sid}/workspace`、domain-objects 列表/详情/activate/deactivate/activations、cognition get/refresh（POST/GET list/GET detail）；
Execution/生命周期：★`GET .../executions/{eid}`、★`GET .../executions/{eid}/assignments`、★`POST .../executions/{eid}/cancel`、★`PATCH .../collaboration-mode`、`POST .../complete`、`POST .../cancel`、`POST/GET .../handoffs`、`POST .../handoffs/{hid}/mark-submitted`。

- 错误信封：`ApiError`（support.rs）→ body `{"message": "<machine code>"}`；GoalChatError→404/409/400/403/500。既有码：`goal_chat_not_found`/`owner_scope_not_found`/`goal_chat_not_active`/`goal_chat_conflict`/`goal_chat_execution_not_active`/`goal_chat_requires_active_human_principal`/`product_goal_chat_requires_interactive_human`/`goal_chat_handoff_requires_completed`/`invalid_collaboration_mode` + worker 失败码族。
- 认证：`require_bearer` 中间件（JWT/JWKS；purpose claim 权威 → auth_mode）；`cpk_` 设备凭据仅 `/mcp`。
- 授权：每入口 `load_goal_chat` → `ensure_scope_access`（Project：TrustedHuman=owning-Team 活跃人类成员 / ExplicitGrant=显式 project_member 行；Product：TrustedHuman + product_member owner|member + product normal）；`is_active_human` DB 实核（token claims 不信任）；全部失败折叠 404 fail-closed 无存在性泄露；TOCTOU 授权锁明确豁免（开发交付要求 §3.10）。

## 5. 执行子系统 / Manifest / Output / 审计（@ `05cbe10f`）

- **Execution**：queued→running→completed/failed/cancelled；claim=候选预扫 + 逐候选事务（GoalChat FOR UPDATE → Execution FOR UPDATE SKIP LOCKED → fencing 重验 → generation+1 + lease 300s/心跳 60s）；写栅栏=四元组条件 UPDATE（零行=StaleClaim）；`Superseded`=GoalChat 终态拒写；attempt 预算 5（`attempt_budget_exhausted`）、执行 deadline 900s、成员调用预算 12/非合成下限 11（`call_budget_exhausted`，0083 用量列经修复轮 2 落账）；重试退避上限 300s；`finalize_completed` 单事务（GoalChat 锁 + fencing 重验 + sequence 分配 + 可选 retain/digest + INSERT team_reply + completed）；唯一最终回复由 DB 部分唯一索引兜底。
- **member_team**（PR #87）：plan（≤4 分派，≤2 重试）→ DAG 波次并发（≤2）→ synthesis；成员输出不进 MainConversation；in-flight 按 claim 值走完（TOCTOU 收敛：ClaimedExecution 携带 collaboration_mode）；审计 `goal_chat_member_plan_created` / `goal_chat_member_assignment_failed`。
- **Manifest**：每次模型调用一行不可变账本（call_no 递增，重试不覆盖）；`append_context_manifest_gated` 门控插入（预算熔断）；0083 用量三列 + member_key/status。
- **Output**：owner=GoalChat 聚合 OwnerScope（无 per-output owner 列）；source_subject_id + output_source 消息 junction（创建时校验来源消息在可见 lineage——V0.4 语义下重锚定为 Discussion 归属，见物理模型 PM-8）；retain 后 discovery 候选（160 字符最小披露 + SQL 内谓词过滤）。
- **审计**：governance.audit_log 记录执行级取消与成员事件；**create/complete/cancel 聚合生命周期、goal/output 写、消息追加未入 audit_log**（靠表内 revision/时间戳追溯）——与 DEV-决策 OD-04=B（接受缺口、另立任务）一致；命名审计同属该缺口（V0.4 §3.4 明示不在 V0.4 定义）。

## 6. PR #81/#82/#83/#87 合并链（Goal-chat alpha S 栈）

| PR | gh 状态 | 本地历史事实 | 结论 |
|---|---|---|---|
| #81 | MERGED 2026-12-25T04:40Z | feat/goal-chat-alpha-s1-foundation（S1–S5 后端主体） | 已合并 |
| #82 | **OPEN（陈旧）** | head `8c22f543` 是 master@05cbe10f 的**祖先**（经合并 `4dd73646` 进入；内容=测试 A–F 补测 +251/+53/+247 行 + ci.yml 触发配置；`git diff --stat 8c22f543..05cbe10f` 的 226 文件差异全部为 master 后续工作） | **内容已全量在 master；OPEN 为陈旧登记；建议关闭留档（Owner 裁决）** |
| #83 | CLOSED 未合并 | feat/goal-chat-domain-context；其 Domain Context 内容经一次性验收序列另行进入 master（merge `86b72450`/`58954890` 线） | 已并入（非 PR 路径） |
| #87 | MERGED 2026-12-26T22:25Z | feat/dev-task-168-t0-t1 @ `7f55136f` → merge `05cbe10f` | 已合并（DEV-TASK-168 T0–T4） |

- **DEV-TASK-168 T4-b 残余（不得标记已完成；逐字登记）**：★4 路由的 HTTP-level 契约测试、Product-scope 审计断言、R-07（usage 非空断言，stub 仍 None）/R-08/R-09、N-05 断言批（波次并行断言、BudgetExhausted 就地 skip 专项用例）、既有 4 条编译告警（来源：DEV-REVIEW-168-T3T4-修复轮定向复核 §N-05 / 任务状态日志 2026-12-27 条目）。**与本设计直接相关**：★4 路由契约测试正是 Backend Task CT 套件类型 → 建议随 DEV-TASK-175 T-B5 一并补齐（任务拆分已登记）。
- 修复申报留痕（N-04，不删不瞒）：`2b75139c` message 5 处过度申报已由复核代理以 git 证据更正留痕——作为证据纪律先例记录。

## 7. 能力分级表（Implemented / Partially / Designed / Proposed / Unknown）

| 能力 | 级别 | 证据（@ 05cbe10f，除注明外） |
|---|---|---|
| GoalChat 聚合/OwnerScope/创建/生命周期 | **Implemented** | mod.rs + 0076 + REST 路由 + 测试 |
| MainConversation + Subject 可见性（fork lineage 递归 CTE） | **Implemented（V1 语义；被 V0.4 取代）** | `message_visible_in_subject`（mod.rs:640–676）+ 0076 |
| Root Subject + current_subject_id + select 切换 | **Implemented（V1 语义；被 V0.4 取代）** | `uq_subject_single_root`、create 事务、`POST subjects/{sid}/select` |
| 消息追加原子性/幂等/指纹重放 | **Implemented** | AppendOutcome 201/200 replay、client_submission 唯一、JCS 指纹 8 单测 |
| Execution claim/lease/fencing/预算/取消/唯一最终回复 | **Implemented** | execution.rs/orchestration.rs + 12+15 集成测试；DEV-REVIEW-168 全链闭环 |
| member_team 编排 + 用量记账 | **Implemented（残差 T4-b 测试断言类）** | 0083 + member.rs + 15 用例；残差见 §6 |
| Workspace/Goal/Output/discovery/handoff | **Implemented** | workspace.rs/discovery.rs/lifecycle.rs + 路由 + 测试 |
| Domain Context / cognition digest / refresh | **Implemented** | 0077/0078 + cognition.rs/refresh.rs + 20 用例（DEV-TASK-119 线） |
| 一等 Discussion / 双指针 / 废除守卫 / 显式引用 | **Designed（本任务候选）** | 物理模型候选 + HTTP 契约候选；无实现 |
| GoalDiscussion 无 member_team | **Designed**（成员关系走 GoalChat 级 collaboration_mode + Subject/执行对象——与已实现 member_team 正交） | V0.4 §6.1；物理模型 PM-1 |
| React Goal-chat UI | **Proposed**（占位页） | frontend PR #7 Draft：`/goal-chat` 静态占位 + 禁用 composer，无 API client |
| React app shell（四区/路由/状态/32 测试） | **Proposed（Draft PR #7，CI 绿未合并）** | 68ee9f13（子代理全量清单：React 19.3.1/Vite 8.4.6/react-router 8.5.5/TS strict/Biome/Vitest；无网络/auth 代码） |
| Vue（ai-pm-frontend）Goal-chat 面 | **Implemented（遗留；OQ-04 已放弃方向，无新增投入）** | DEV-TASK-116 线 + IA 补遗（§5 引用） |
| alpha 部署态 goal-chat 运行数据 | **Unknown（不检生产/共享库——本任务边界）** | 10.1.1.20 = Owner 声明 TEST 环境（部署登记）；迁移策略按知情点处理 |

## 8. 测试与 CI 基线

- ai-pm（@ 05cbe10f）：goal-chat 测试 ≈88（member_team 15、execution 12、domain_context 11、cognition_refresh 20、pm-api 7+5+5+5、fingerprint 8）；命令：CI tiered `cargo nextest run --archive-file … --test-threads 2 --no-fail-fast`（postgres:16 service）+ `cargo test --doc`；PA-08 四分片全量 + windows mirror lock + public-registry build；最后已知绿基线 = run `52017888341`（completed/success，本次实核）——**该绿不验证本设计**。
- frontend（PR #7 @ 68ee9f13）：`npm test`（Vitest，32 用例：scope 12/AppShell 13/router 4/workspaceState 3）；CI `Frontend CI` verify（lint/typecheck/test/build）；runs `52026732751`/`52026726757` success（本次实核）——**Draft 绿不等于 main 能力**。
- 本任务未运行任何实现仓库测试/构建（设计任务边界；命令与 fixtures 清单如实登记供 175/176 使用）。

## 9. 审计局限

1. ai-pm 非 goal-chat 模块的 45+ 路由面为机械提取（方法/路径/文件可信；个别闭包 handler 行号未逐一复核）。
2. cognition.rs/refresh.rs DTO 未逐结构枚举（路由/worker 循环已确认）。
3. ai-pm 迁移台账 `docs/reference/ai-pm-migration-ledger.md` 在该提交只登记到 ~0027，0076–0083 未见登记（疑滞后）——已在冲突矩阵外单独提请控制会话注意（不影响本设计）。
4. CI 结论以 run 级 success 为准，未逐 job 深读日志。
5. dev/alpha 数据库实际数据未检查（禁止触库边界；以迁移知情点方式处理）。
