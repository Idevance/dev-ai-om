# DEV-TASK-161 — Harness 闭环纪律强化（bootstrap 模板 MCP 序列显式化 + 模型质量配置）

- Status: **Authorized · Activated（Owner 2026-12-26 主线「go」授权链；来源 = 首链演练终局实测，[DEV-TASK-154](DEV-TASK-154-派发桥实现三工包.md) 断链复走收尾）**
- Type: **IMPLEMENTATION**（`Idevance/smark-window-runner` 单仓：bootstrap 指令模板 + harness 启动模型配置；零 SEM/ai-pm 改动）
- Execution Links: 控制会话派发（2026-12-26）；依据 = 首链演练 attempt 5 终局事实（见 154 任务文件「首链演练终局」节）

## 1. Objective

首链演练实证：技术链全贯通（resolve 元组返回、marker 逐字创建、harness exit 0），但模型未走通「经 MCP 报告完成」账面链（claim→submit，run 留 queued 无租约）。本任务强化 harness 引导使模型自主闭环：把 MCP 序列从泛描述升级为显式步骤指令，并让 harness 使用已配置的高质量模型。

## 2. Scope

1. **模板 MCP 序列显式化**（`src-csharp/WindowRunner.Windows/SemRunner/` 模板渲染面——`SemBootstrapInstructionTemplate.cs` 与 `Templates/opencode-cli-bootstrap-v1.md` 按实态定位）：工作指令改为显式序列——① 调 `pm_resolve_execution(execution_id)` 取授权元组与工作指令（**收到 403/错误时不得反复重试同一工具，换正确工具继续**）；② 调 `pm_get_task_context` 读取工作上下文；③ 按指令完成工作；④ 调 `pm_claim_task(task_id)` 领取租约；⑤ 调 `pm_report_progress`（至少一次 started）；⑥ 调 `pm_submit_result` 提交（提交内容如实：做了什么、产物在哪；工作不可完成时如实说明原因，不得静默结束）。**每步失败如实继续下一步或如实收尾，绝不静默退出**。
2. **模型质量配置**：harness 启动的 opencode 使用正式 deepseek 模型（auth.json 已配 key；模板/启动面按 opencode config 惯例指定 model——以 opencode 实际配置形态为准探查后落位，不加戏）。
3. 测试：模板渲染快照/单测随改；既有测试零弱化。
4. 边界：TB-007 零触碰（模板只加步骤指令，不携带业务内容/凭据/绕行指令）；`bootstrap` wire（PLATFORM-001）零变化（模板体内文字修订，非 wire 字段）。

## 3. Non-goals

零 SEM/ai-pm 改动；不改权限矩阵（通道②命令面 403 是设计正确行为，模板明确告知模型避开）；不做会话身份改造；模型供应商不换（deepseek）。

## 4. Gates

window-runner 门禁（dotnet build Release + 全测零弱化）→ 独立评审 → Owner 验收 → 合并 → 本机 runner 更新 → attempt 6 演练验证闭环（控制会话办理）。
