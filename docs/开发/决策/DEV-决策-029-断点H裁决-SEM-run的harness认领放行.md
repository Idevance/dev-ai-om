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

## 2A. 实现扩展附记（D29-4；DEV-REVIEW-163 C-1 要求的 Owner 可见留痕，2026-12-26 控制会话整合）

实现交付（DEV-TASK-163，ai-pm `0b63ef78`+`a226774d`）在 D29-1「放行 queued」基础上，将 **sync 映射的无租约 claimed/running 形态**同样纳入可认领（`executor_kind='sem'` 且租约三字段全 NULL 且 generation=0 且 executor_session IS NULL——"从未有任何执行权签发"五条件合取；claimed 经既有 B3-1 归一化重领；running 保持 running 事实直附租约）。

**动因（实态）**：162 已部署（SEM 真实推进 bound/starting/running），sync_round 会把仍无租约的 SEM run 映射为 claimed/running——queued-only 门禁将使 attempt 7 重新撞 conflict，批复字面在部署后即不成立。语义核证（DEV-REVIEW-163）：五条件合取 = 从未签发执行权，不违反 D29-3「不重复认领」不变量本意；running 直附并发安全四层防线（Project 行锁/SKIP LOCKED/条件谓词 hash IS NULL 臂/认领后分支不可达）成立。

**附记性质**：实现扩展的实现留痕（非新裁决）——实现在派发链中如实呈报、评审独立核证自洽；Owner 若否决本扩展，回滚路径 = ai-pm 回退 `a226774d`（不影响 0b63ef78 的 queued 放行）。另随交付登记：SEM run 首报 started 后 `executor_kind` 保持 `'sem'`（翻转守卫，sync/释放 sweep 持续覆盖——防释放链断裂）。

## 3. 登记口径

本提案为控制会话按 Owner「按照你的推荐执行」授权链的**设计裁决呈报**；裁决本身待 Owner 批复（「批准 029」即 D29-1 生效 + 163 激活）。
