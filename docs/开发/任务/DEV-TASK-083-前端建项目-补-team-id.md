# DEV-TASK-083 — 前端建项目补 `team_id`

- Task ID: `DEV-TASK-083`
- Goal: `DEV-GOAL-001`
- Requirement: [DEV-REQ-004](../需求/DEV-REQ-004-1.0-alpha-自举.md) B-1、B-2、B-3
- Plan: [DEV-计划-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) §3.1 W2
- Type: IMPLEMENTATION + VALIDATION
- Status: **In Progress**
- Authorization: **Authorized**（Owner 2026-12-19「ok。同意」；范围为本契约 §2 全部，PR 合并仍需 Owner 批准）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Agent Assignment: 未分派
- Source baseline: `Idevance/ai-pm-frontend` main `4712ff2`；`Idevance/ai-pm` master `882e28c7`（建项目接口）；激活时重新核对
- Result Directory: `result/DEV-TASK-083/` —— 协调会话管理；执行者未经明确授权不得写入

## 1. Objective

让 ai-pm-frontend 的建项目页恢复可用：请求体携带所属团队 `team_id`，满足 DEV-REQ-004 的 B-1、B-2、B-3。

## 2. Scope

- `src/api/projects.ts` 的 `createProject` 请求体增加 `team_id`。
- 建项目页（`src/views/project/create/ProjectCreateView.vue`）按 DEV-REQ-004 的 B-1、B-2 取得或选择团队。实现沿用前端现有的团队上下文机制（`teamStore`），不新增第二套团队选择状态；具体取法由执行者阅读现有代码后确定。
- 补充或更新组件测试。

## 3. Non-goals

- 不改后端。`POST /v1/pm/projects` 已要求 `team_id`，并校验创建者是该团队的有效成员（`apps/pm-api/src/pm_lists.rs`）。
- 不处理 B-3 以外的权限逻辑；不做 TEAM-COLLAB 的其余前端迁移。

## 4. Acceptance criteria

- [ ] B-1 — 只属于一个团队的用户建项目，项目自动归属该团队。
- [ ] B-2 — 属于多个团队的用户建项目，必须选择团队才能提交。
- [ ] B-3 — 非团队有效成员在该团队下建项目被拒绝，状态不变。
- [ ] 既有测试通过，CI 通过。
- [ ] Owner 验收。

## 5. Dependencies and risks

- **Dependencies**：无。可与 W1（DEV-TASK-082）并行。
- **Risks**：前端其余页面是否同样缺少团队字段尚未核对；修复后可能暴露其他问题。发现时如实记录，不在本任务扩大范围。

## 6. 影响和可逆性

只改前端两个文件及其测试；可通过还原提交撤销。

## 7. 允许的操作与禁止事项

- **允许**（激活后）：在 ai-pm-frontend 仓库的功能分支上修改 §2 所列文件并提交 PR。
- **禁止**：修改后端；合并 PR；改动无关页面。

## 8. Authorization boundary

契约依据 Owner 2026-12-19 的确认建立（DEV-REQ-004 的细化范围包含 W2）。契约的建立不等于激活；激活与合并需 Owner 明确授权。

## 9. Status log

- 2026-12-19: Created as **Proposed / Not Authorized**。来源：DEV-REQ-004 B 组规则。
- 2026-12-19: Owner「ok。同意」——激活。由项目控制会话在 ai-pm-frontend 仓库的功能分支上执行，交付 Draft PR；合并需 Owner 批准。
