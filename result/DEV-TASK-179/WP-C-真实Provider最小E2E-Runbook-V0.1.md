# DEV-TASK-179 WP-C — 真实 Provider 最小 E2E Runbook（V0.1）

- 状态：**Runbook 已备，执行待环境确认（pending）**
- 适用任务：`DEV-TASK-179` WP-C（关闭 AC-179-02 真实 provider E2E 证据）
- 基线事实：
  - `ai-pm master@601d8205`（含 G-01 `ROLE_KEYS` 11 值修复与 PR #90 测试/告警收口）
  - `ai-pm-frontend main@4ff76d9`（G-06 角色词表 + G-05 成员参与视图）
  - 迁移 `0083_goal_chat_member_collaboration.sql` 已存在，提供 `collaboration_mode`、`goal_chat.team_member` 三行种子（PM / 架构师 / QA）、`goal_chat.member_assignment`、`goal_chat.context_manifest` 记账扩列
- 原则：**一次 execution、隔离项目、非生产 Provider、最便宜模型、脱敏归档、不记录 API Key**

## 0. 执行前必须由 Owner 确认的三个选择（OD-2 A）

| 项 | 待确认值 | 约束 |
|---|---|---|
| 隔离测试项目 | `<PROJECT_ID>`（建议新建专用项目，如 `goal-chat-wp-c-e2e-2026-12-28`） | 不得复用生产/共享项目；项目归属 Team `<TEAM_ID>` |
| 非生产 Provider | `<PROVIDER_ID>` / `<PROVIDER_NAME>` / `<ENDPOINT>` | Team 级新建独立 Provider（如 `wp-c-e2e-nonprod`）；不复用生产 Provider；仅启用本次 E2E |
| 最便宜模型 | `<MODEL_ID>`（如非生产账号可用的最低价 chat 模型，例如 `deepseek-chat`，以实际可用为准） | 单一模型，四角色均映射到同一模型行，只发起 1 次 execution |
| 凭证 | `<NONPROD_API_KEY>` | 只在隔离环境配置，用于 Provider credential；归档文件禁止出现明文/末四位 |

若 Owner 已提供可用环境，只需确认上述四个占位值并执行 §1–§8；未确认前 **不得发起真实计费调用**。

## 1. 隔离环境与迁移前置检查

1. 确认隔离环境 `pm-api` 与 `ai-pm-worker` 均部署/指向隔离数据库，且 `ai-pm-worker` 镜像/代码包含 `ai-pm master@601d8205`。
2. 确认迁移 0083 已应用、三成员种子存在（只读查询）：

```sql
SELECT version, success FROM _sqlx_migrations WHERE version = 83;
SELECT member_key, display_name, enabled, participation
FROM goal_chat.team_member
ORDER BY member_key;
-- 预期：goal_chat_member_architect / goal_chat_member_pm / goal_chat_member_qa 三行，enabled=true
```

3. 确认 Goal-chat 执行开关当前状态（默认关闭，避免提前消费）：

```powershell
# 隔离环境 ai-pm-worker 启动日志应含：
# goal-chat execution loop (AI_PM_GOAL_CHAT_EXECUTION=off|on, default off)
# 执行本 E2E 时该日志 enabled=true；测试结束恢复 off
```

## 2. 配置非生产 Provider 与模型（隔离 Team）

优先在隔离环境前端 Settings → AI（团队 AI 设置）按顺序操作；API 参考如下（`Authorization: Bearer <TEST_TOKEN>`，均为 Team Owner/Admin 权限）：

1. **创建 Provider**（`POST /v1/pm/teams/{team_id}/llm-providers`）：

```json
{
  "name": "wp-c-e2e-nonprod",
  "provider_type": "openai_compatible",
  "endpoint": "<NONPROD_ENDPOINT>",
  "api_key": "<NONPROD_API_KEY>",
  "configuration": {},
  "timeout_secs": 60
}
```

记录响应中的 `id`（`<PROVIDER_ID>`）与 `revision`。调用连通性测试 `POST /v1/pm/teams/{team_id}/llm-providers/{provider_id}/test`，确认 `ok=true`；再调用 `POST .../status`：

```json
{ "action": "enable", "expected_revision": "<创建响应 revision>" }
```

2. **登记最便宜模型**（`POST /v1/pm/teams/{team_id}/llm-models`）：

```json
{
  "provider_id": "<PROVIDER_ID>",
  "model_id": "<MODEL_ID>",
  "display_name": "<MODEL_ID>",
  "capabilities": ["text_generation", "structured_output"],
  "context_window": 32000
}
```

记录响应中的模型行 `id`（`<MODEL_ROW_ID>`）。注意：授权与策略里的 `model_id` 均为该**模型行 ID**，不是供应商模型名。

3. **Team 范围授权**（`PUT /v1/pm/teams/{team_id}/llm-model-authorizations`）：

```json
{ "items": [ { "model_id": "<MODEL_ROW_ID>", "action": "grant" } ] }
```

4. **角色策略**（`PUT /v1/pm/teams/{team_id}/llm-model-policies`）：

```json
{
  "items": [
    { "role_key": "general", "model_id": "<MODEL_ROW_ID>" },
    { "role_key": "goal_chat_team_lead", "model_id": "<MODEL_ROW_ID>" },
    { "role_key": "goal_chat_member_pm", "model_id": "<MODEL_ROW_ID>" },
    { "role_key": "goal_chat_member_architect", "model_id": "<MODEL_ROW_ID>" },
    { "role_key": "goal_chat_member_qa", "model_id": "<MODEL_ROW_ID>" }
  ]
}
```

> `goal_chat_team_lead` 负责 plan/synthesis，三个 `goal_chat_member_*` 负责成员调用；均显式映射可同时验证 G-01 的 role_key 写入与解析路径。

5. **隔离项目 Provider 约束**（可选但推荐，`GET /v1/pm/projects/{project_id}/ai-model-policies` 取当前 `revision` 后 `PUT`）：

```json
{ "provider_id": "<PROVIDER_ID>", "expected_revision": 1 }
```

确认隔离项目解析就绪：`GET /v1/pm/projects/{project_id}/ai-readiness` 返回无缺口（或前端横幅消失）；并确认所有被选模型均属于 `<PROVIDER_ID>`（项目约束校验会拒绝跨 Provider 模型）。

## 3. 临时开启 worker 执行循环

在执行目标的隔离 worker 上设置环境变量并重启：

```text
AI_PM_GOAL_CHAT_EXECUTION=on
```

启动日志确认 `goal-chat execution loop ... enabled=true`。记录执行前后 worker 状态；测试完成后恢复 `AI_PM_GOAL_CHAT_EXECUTION=off`（或恢复原值）并重启。

## 4. 创建 member_team Goal-chat（一次）

```powershell
$body = @{
  owner_scope        = @{ kind = "project"; id = "<PROJECT_ID>" }
  collaboration_mode = "member_team"
} | ConvertTo-Json -Depth 5

# POST /v1/pm/goal-chats
```

记录响应 `goal_chat.id`（`<GOAL_CHAT_ID>`）与 `goal_chat.current_subject_id`（`<SUBJECT_ID>`）。若误用 `single_lead` 创建，可 `PATCH /v1/pm/goal-chats/{id}/collaboration-mode` 传 `{"mode":"member_team"}`；**不得重复发送消息**。

## 5. 发送 1 条触发消息

```json
POST /v1/pm/goal-chats/<GOAL_CHAT_ID>/messages
{
  "subject_id": "<SUBJECT_ID>",
  "client_submission_id": "<UUID_V4>",
  "content": "请评估“导出功能”的最小可行方案：给出范围、技术方案对比与验收要点。",
  "metadata": {},
  "attachments": []
}
```

记录响应 `execution.id`（`<EXECUTION_ID>`）与 `message.id`。**只发送一次**；执行失败不重发第二条消息，保留失败证据后按 §8 决定是否另行申请。

## 6. 轮询采集（2.5s 节奏，上限 deadline 900s）

1. `GET /v1/pm/goal-chats/<GOAL_CHAT_ID>/executions/<EXECUTION_ID>`
   - 记录首次 `running` 快照与终态快照：`status`、`collaboration_mode`、`attempt_count`、`failure_code`、`failure_detail`、`deadline_at`、`created_at`、`updated_at`。
   - 预期终态：`completed`；若失败/超时/取消，如实保留，不得手改状态。
2. `GET /v1/pm/goal-chats/<GOAL_CHAT_ID>/executions/<EXECUTION_ID>/assignments`
   - 记录执行中快照（`summary=null`）与终态快照：`seq_no`、`member_key`、`display_name`、`status`、`summary`、`failure_code`（安全子集，无 instruction）。
3. `GET /v1/pm/goal-chats/<GOAL_CHAT_ID>/subjects/<SUBJECT_ID>/messages?limit=50`
   - 找到 `message_kind=team_reply` 的回复；记录 `content` 摘要与 `metadata.goal_chat_envelope.participation`（member_key/display_name/status/summary）。
4. 如需提前中止：`POST /v1/pm/goal-chats/<GOAL_CHAT_ID>/executions/<EXECUTION_ID>/cancel`（仅 queued/running）；记录返回 execution 与取消后 assignments。

## 7. 数据库事实核验（隔离库只读查询；脱敏后归档）

```sql
-- Execution 总账
SELECT e.id, e.status, gc.collaboration_mode, e.attempt_count, e.failure_code,
       e.deadline_at, e.created_at, e.finished_at
FROM goal_chat.goal_chat gc
JOIN goal_chat.execution e ON e.tenant_id = gc.tenant_id AND e.goal_chat_id = gc.id
WHERE e.id = '<EXECUTION_ID>';

-- 成员 assignment（逐成员 provider/model/usage/latency）
SELECT seq_no, member_key, status, failure_code, attempt_count,
       provider_name, model_name,
       usage_prompt_tokens, usage_completion_tokens, latency_ms,
       length(result_findings) AS findings_len,
       result_findings IS NOT NULL AS has_findings
FROM goal_chat.member_assignment
WHERE execution_id = '<EXECUTION_ID>'
ORDER BY seq_no;

-- context_manifest（plan / member / synthesis 三段 + usage/latency）
SELECT call_no, member_key, provider_name, model_name, status,
       usage_prompt_tokens, usage_completion_tokens, latency_ms,
       manifest->>'phase' AS phase
FROM goal_chat.context_manifest
WHERE execution_id = '<EXECUTION_ID>'
ORDER BY call_no;
-- 预期：call_no 1 = plan（member_key NULL），后续 member 行带 member_key，
--       最后 synthesis（member_key NULL）；provider/model/usage/latency 非空

-- 最小审计事件（Project scope 落 project_id；Product scope project_id NULL）
SELECT action, target_type, target_id, project_id, tenant_id, created_at
FROM governance.audit_log
WHERE target_id IN (
  SELECT id::text FROM goal_chat.execution WHERE id = '<EXECUTION_ID>'
)
ORDER BY created_at;
```

## 8. 证据归档与收尾

在 `result/DEV-TASK-179/` 新增执行记录（如 `WP-C-真实Provider最小E2E-执行记录-2026-12-28.md`），内容必须包含：

- 环境基线：`ai-pm` commit SHA、镜像/部署方式、隔离项目 ID、Provider 名称/类型/endpoint（**不含 API Key/末四位**）、模型 ID、worker 开关值与时间段；
- 原始脱敏 JSON：Execution 快照、Assignments 快照、team_reply `participation`、`context_manifest` 三段摘要（call_no/phase/member_key/provider/model/usage/latency/status）、审计行；
- 断言结果逐项：plan/member/synthesis 调用均落 manifest、成员 assignment 终态、回复 participation 与 assignments 一致、无 `failure_code`（或有则如实记录失败原因并停止，不重发）；
- 收尾动作：恢复 `AI_PM_GOAL_CHAT_EXECUTION=off`（或原值）、停用/清理非生产 Provider 或保留隔离标记、确认未改生产/共享环境；
- 结论：仅当以上证据齐全且 1 次 execution 成功时，才可将 AC-179-02 勾选并回写 DEV-TASK-179 状态（由 Owner 验收）。

## 9. 当前阻塞（如实记录）

- 本地 Windows 无运行中的 Docker/PostgreSQL/worker，且无隔离测试环境配置与 Provider 凭证；
- 线上/共享环境不在本任务授权范围（不得发起真实计费调用、不得部署/修改共享环境）；
- 因此本 Runbook 执行状态为 **pending Owner 确认 §0 的四项值并提供隔离环境访问后执行**；AC-179-02 保持未完成。