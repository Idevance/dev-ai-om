# DEV-TASK-158 — 自开发链执行事实可视化（Product Execution 区演练面板）

- Status: **Implemented · Reviewed PASS · Merged（分支 `9b32887`→rebase `1453c5f`；[DEV-REVIEW-158](../../result/DEV-TASK-158/DEV-REVIEW-158-独立评审-2026-12-26.md) PASS 0 阻断；六门含新 `check:ui-states` 全绿 1965 tests；fast-forward 合并 frontend main `277d2a5..1453c5f` 已推送；随下次前端部署）**
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`；读面消费，后端零改动——数据源为 141 聚合读契约 + 既有 task-runs 端点）
- Execution Links: 控制会话派发（2026-12-26）；依赖 = [DEV-TASK-141](DEV-TASK-141-Product-wide人工介入聚合读契约设计.md)（聚合读契约已交付 master）、[DEV-TASK-142](DEV-TASK-142-Product-centric前端IA实现-阶段1骨架-DRAFT未授权.md)（Execution 区组件纪律）、首链演练事实（bootstrap_reference=task_run 主键、execution/ticket/observation 生命周期）
- 相关：[DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)；[PLATFORM-001 0.3.1](../../protocol/IVP-SEM-PLATFORM-001.md)（execution 状态语义 §8/§3.3）

## 1. Objective

自开发链「看得见」：Product Execution 区补 SEM 执行事实面板——每个关联 Task/Run 的 SEM 派发生命周期（bootstrap_reference→execution 状态→runner 绑定→observation/退出事实）在四区 UI 可视呈现，演练产物（marker、attempt 序列）可追踪。

## 2. Scope

1. **execution 事实行**：Task/Run 详情或列表行增加 SEM 执行状态段（复用读面：run 详情现有 execution 关联字段/141 聚合快照——以现有 API 实态为准，**不伪造 SEM 侧细节**：只呈现读面已给的事实，缺位显式「读面未覆盖」态——演练发现的 infra_state 只在 snapshot 的边界如实标注）。
2. **bootstrap_reference 展示**：run 上下文出现 `sem_request_id`/execution 关联时展示该标识（只读，可复制），链接语义 = 关联到 SEM 面（SEM ops 控制台既有入口，不新造）。
3. **D28 预留**：DEV-TASK-157 解析工具上线后，harness 侧可经 MCP 拉取——前端只消费既有读面，不新增 MCP 调用。
4. 四态纪律（zone-state）+ i18n 双语；组件面沿 Execution 区既有形状（不加新一级导航）。

## 3. Non-goals

后端/SEM 零改动；不做执行日志流（DATA-001 v1 无该读面）；不做 Product-wide 新聚合端点（141 已交付的用，没有的显式缺口态）。

## 4. Gates

五门全绿（eslint/vue-tsc/vitest/build/check:i18n）→ 独立评审 → Owner 验收 → 合并随下次前端部署。
