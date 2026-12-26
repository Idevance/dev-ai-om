# DEV-TASK-163 — 断点 H 修复：SEM run 的 harness 认领放行（claim 谓词扩）

- Status: **Authorized · Activated（[DEV-决策-029](../决策/DEV-决策-029-断点H裁决-SEM-run的harness认领放行.md) D29-1 已批，Owner 2026-12-26「继续」按推荐；实现代理已派）**
- Type: **IMPLEMENTATION**（`Idevance/ai-pm` 单仓：claim 候选谓词扩 + 测试；协议注记随交付）
- Execution Links: 控制会话拟派（2026-12-26）；依据 = attempt 5/6 双实证（154 任务文件「attempt 6 终局与断点 H 定案」节）
- 相关：[IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md) 0.2.0（`pm_claim_task` 语义注记随交付）；[DEV-TASK-154](DEV-TASK-154-派发桥实现三工包.md)

## 1. Objective

打通 SEM run 的 harness 认领：`pm_claim_task` 对 `executor_kind='sem' AND status='queued'` 的 run 放行（签发真租约），使 harness 六步闭环的 4→6 步（claim→progress→submit）在平台账面成立——首链的最后一环。

## 2. Scope

1. `claim.rs` 候选查询扩：SEM queued run 纳入（`task_filter` 与项目扫描两路径），保留既有排除意图的注释口径改写（防自有 runner 抢占的语义移到 dispatch/worker 面——该面候选本要求 `executor_kind IS NULL`，行为不变）。
2. 认领安全：复用 `ensure_member` 可见性（resolve 同款）；`FOR UPDATE SKIP LOCKED` 抢占语义不变；认领后 run 走既有租约生命周期（续租/恢复/超时回收零新面）。
3. `sync_round` 并存核验：MarkClaimed/MarkRunning 与租约账面的互动测试（sync 不覆盖已 claimed 状态的租约字段——现状已如此，补断言）。
4. 测试：SEM queued run 经 `pm_claim_task` 认领成功（通道②/③用例）→ progress 续租 → submit 闭环；非 queued/非可见 SEM run 拒绝；既有非 SEM 认领零弱化。
5. 协议注记随交付（MCP-001 0.2.1 additive 一行：claim 候选语义），控制会话整合。

## 3. Non-goals

sync_round/dispatch_round 零改动；租约签发机制零改动；权限矩阵零变化（claim 仍属 PM_MCP_READ 族）；162/sem 侧零依赖（可并行部署）。

## 4. Gates

ai-pm 门禁（workspace 全测 + fmt CI 同参 + clippy 变更包）→ 独立评审 → Owner 验收 → 合并部署 → attempt 7 全链验证（claim 账面闭环 + 162 已部署的自愈状态机 = 首链完整终局）。
