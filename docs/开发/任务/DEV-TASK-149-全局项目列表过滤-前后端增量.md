# DEV-TASK-149 — 全局项目列表过滤（前后端最小增量）

- Status: **Authorized · Activated（[DEV-决策-025](../决策/DEV-决策-025-全局项目列表过滤与产品列表口径-2026-12-25.md) §2，Owner 2026-12-25 明文方向）**
- Type: **BACKEND + FRONTEND IMPLEMENTATION**（`Idevance/ai-pm` + `Idevance/ai-pm-frontend`）
- Execution Links: 控制会话派发（2026-12-25 授权直接启动）；独立评审线照旧
- 相关：[DEV-决策-025](../决策/DEV-决策-025-全局项目列表过滤与产品列表口径-2026-12-25.md)（裁决权威）；[DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)；Owner 亲归提交 `483a8e4`（切换器移除）

## 1. Objective

让全局「项目」列表按 D25-1 呈现：只列**无 Product 关联**或**关联 >1 个 Product** 的 Project；单关联 Project 退出全局列表（唯一常规入口 = 其 Product）。

## 2. Scope

1. **后端（ai-pm）**：`GET /v1/pm/projects` 列表载荷补 Product 关联摘要——每行 `product_links: [{product_id, product_name}]`（含名称便于前端直显分组），关联查询沿现行项目可见性谓词口径（IV-ACCESS-001 / `project_visibility_predicate` 复用，不得引入新权限门）；分页语义不变（过滤在**前端**做，后端不改集合语义——列表仍返回全部可见项目，避免服务端分页×过滤的语义纠缠；载荷字段为过滤提供数据）。测试：关联摘要正确性（0/1/多关联三态）、可见性不回归、既有列表断言随迁。
2. **前端（ai-pm-frontend）**：`ProjectListView` 按 `product_links.length` 过滤 = **0 或 >1** 出列；两组呈现（「未关联产品的项目」「属于多个产品的项目」，多产品行展示产品名 chips）；单关联项目不出列但行级说明文案指引「经其 Product 访问」；空态诚实。命令面板「打开项目」**检索口径不变**（全部可见项目——D25 §2 开放随记①的控制会话口径，Owner 可改）。类型/API 层随新载荷同步。测试：过滤规则 0/1/多三态、分组与空态、面板口径断言。
3. **深链与回归**：`/project/*` 全部路由不动；`carryProjectContext` 行为回归。

## 3. Non-goals

不改关联写面/产品域其他读面；不做服务端过滤分页；不动双上下文菜单主从（开放随记②）与租户级介入面（随记③）；不改 Product 全局列表（D25-2 维持现状）。

## 4. Gates

- ai-pm：workspace `cargo test` + fmt + clippy（Linux 容器配方）全绿；新增/随迁断言列明。
- ai-pm-frontend：eslint 变更文件 `--max-warnings 0` + `vue-tsc` + vitest 全量 + `build` + `check:i18n` 全绿（CI 仍暂停，本地门为权威证据）；基线 = fetch 后最新 origin/main（`02a9897` 或更新）。
- 交付：两仓分支 + 测试数字 + 载荷样例（脱敏）；合并 = 独立评审 → Owner 验收 → 手动 squash（gh 不可用）。
