# DEV-决策-029 — 断点 H 裁决：SEM run 的 harness 认领放行（候选 1）

- 状态：**已批准（Approved）——Owner 2026-12-26「继续」按推荐批复（控制会话登记口径：如实际意图不符，以 Owner 后续更正为准）；D29-1 生效，[DEV-TASK-163](../任务/DEV-TASK-163-SEM-run的harness认领放行.md) 激活**
- 提案日期：2026-12-26
- 提案人：项目控制会话（首链演练 attempt 5/6 两度实证后呈报）
- 背景：`pm_claim_task` 候选谓词排除 SEM run（`claim.rs`：`executor_kind<>'sem' AND sem_request_id IS NULL`——原意防 ai-pm 自有无人值守 runner 通道抢占 SEM 已提交的 Run）。但 SEM 通道的合法执行者正是 harness（经 MCP），attempt 5/6 中模型按模板调 `pm_claim_task` 恒 `conflict`（run 不在候选）→ `pm_report_progress`/`pm_submit_result` 因无租约 blocked → **SEM run 的 claim/租约/submit 账面链不闭合**（`sync_round` 仅映射状态不签租约；`verify_lease` 硬依赖真租约）。
- 关联：[DEV-决策-027](DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md)（D27-2 selector 语义/D27-3 harness 领取租约执行）；[DEV-决策-028](DEV-决策-028-断点D裁决-MCP执行解析工具-2026-12-26.md)（D28-1 resolve）；[DEV-TASK-154](../任务/DEV-TASK-154-派发桥实现三工包.md) attempt 5/6 终局登记；[IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md) 0.2.0

## 1. 裁决清单（候选举证）

- **D29-1（采候选 1：claim 谓词放行 SEM run 的 harness 认领）**：`pm_claim_task` 候选将 `executor_kind='sem' AND status='queued'` 的 run 纳入（签发真租约，租约纪律不变）；放行条件 = caller 经既有可见性谓词（与 resolve 同款 `ensure_member` 家族）——selector never an authorization 不变；**仅放行 `/mcp` 工具层认领**，ai-pm 自有 runner/dispatch 通道的排除语义保留（`dispatch_round`/无人值守 worker 不受影响——它们候选本就要求 `executor_kind IS NULL`）。影响面：`claim.rs` 候选查询 + `sem_dispatch.rs` 注释口径更新 + 测试。
- **D29-2（候选 2 否决）**：`pm_submit_result` 对 SEM run 豁免租约（以 resolve 元组+审计替代）——**否决**：租约纪律是提交面的防伪锚（MCP-001 §9.3），豁免 = 全局弱化，两害相权不可取。
- **D29-3（不变量）**：放行仅对 `queued` SEM run（claimed/running 不重复认领）；一次认领后该 run 与普通 run 同租约生命周期（续租/恢复/提交/超时回收全复用既有机制）；`sync_round` 的状态映射继续并存（SEM 事实仍回填，租约账面优先）。

## 2. 授权边界

- 批准后授权 [DEV-TASK-163](../任务/DEV-TASK-163-SEM-run的harness认领放行.md) 实现（ai-pm 单仓）；MCP-001 0.2.0 additive 注记（`pm_claim_task` 对通道②/③下 SEM run 的可认领语义）随交付由控制会话整合。
- 不变量：既有 27 工具零语义变化（仅 claim 候选扩）；租约签发/验证链零改动；通道矩阵零变化。

## 3. 登记口径

本提案为控制会话按 Owner「按照你的推荐执行」授权链的**设计裁决呈报**；裁决本身待 Owner 批复（「批准 029」即 D29-1 生效 + 163 激活）。
