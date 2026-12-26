# DEV-TASK-157 — MCP 执行引用解析工具（断点 D 候选 b 实现）

- Status: **Implemented · Reviewed PASS · Merged（ai-pm master `0c4157df`；[DEV-REVIEW-157](../../result/DEV-TASK-157/DEV-REVIEW-157-独立评审-2026-12-26.md) PASS 5 观察无条件项 2026-12-26；IVP-AI-PM-MCP-001 0.2.0 26→27 additive 已登记；待 pm-api 部署激活 + 断链复走）**
- Type: **IMPLEMENTATION**（`Idevance/ai-pm` 单仓：crates/pm-mcp 工具 + 应用层解析 + 协议登记随交付）
- Execution Links: 控制会话派发（2026-12-26）；契约 = [DEV-决策-028](../决策/DEV-决策-028-断点D裁决-MCP执行解析工具-2026-12-26.md) + [PLATFORM-001 0.3.1](../../protocol/IVP-SEM-PLATFORM-001.md) §3A/§11.1 + [IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md)（工具家族惯例）
- 相关：[DEV-TASK-154](DEV-TASK-154-派发桥实现三工包.md)（bootstrap_reference=execution_id 首战实证；harness 经 /gw/mcp 鉴权全过但无解析路径——断点 D 实测记录）

## 1. Objective

ai-pm `/mcp` 新增**执行引用解析工具**：入参 `execution_id`（bootstrap_reference），在 caller 凭据可见性谓词下返回授权的 `(project_id, task_id, run_id, attempt)` + 任务工作上下文（title/description）——harness 由此取得 project_id 与工作指令，闭合自开发链最后一环（D28-1）。

## 2. Scope

1. **工具实现**（crates/pm-mcp）：工具名沿家族惯例（如 `pm_resolve_execution`）；入参 `execution_id: UUID`（唯一必填）；输出 = `{project_id, task_id, run_id, attempt, task: {title, description}, project_name}`（字段以既有 task context 工具家族形状对齐）。可见性 = run 所属 project 在 caller 授权下的可见性（设备凭据团队作用域 → owning-team 支，`project_visibility_predicate` 家族复用，**不引入新权限语义**——D28-3）；不可见/不存在 → 404 语义诚实拒绝（无存在性泄漏）。`team_credential`（通道③ TeamCredentialActor）下可用（既有三层识别放行零弱化）。
2. **应用层解析查询**：execution_id（= task_run 主键）→ run → project → 谓词过滤 → 元组 + task 字段；测试：可见（团队 owner 成员）/不可见（他团队）/不存在三分支 + team_credential 通道用例。
3. **协议登记随交付**：[IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md) additive（26→27 工具：工具条目/描述/权限映射/输入输出 schema；中心记录修订为控制会话整合或随任务交付按仓内惯例）。
4. 测试面：单测 + /mcp 端到端（device 凭据调用解析 → 返回元组 → 接既有 pm_get_task_context 完成取上下文闭环）。

## 3. Non-goals

bootstrap 模板 v1 零改动（D28-4 候选 a/c 否决）；/mcp 会话模型零改动；既有 26 工具零改动；回调面（T-11）另立。

## 4. Gates 与流程

ai-pm 门禁（workspace 全测 no-fail-fast——注意基线债已清零后冷跑口径应全绿 + fmt CI 同参 + clippy 变更包）→ 独立评审 → Owner 验收 → 合并部署（pm-api 镜像）→ 断链复走（演练 Run `f0c13796`/delivery `ed4c5f3a` 现存 queued/bound 态处置：部署后重臂或新 Run 由控制会话按实态定）。
