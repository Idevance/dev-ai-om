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

## Status log

- 2026-12-25: Owner 方向裁决（D25）立项 + 实现代理派发（控制会话）。
- 2026-12-25: **实现交付**（ai-pm `feat/project-list-product-links` @ `08e299ba`、ai-pm-frontend `feat/global-projects-filter` @ `e88cfe5`，基线 `84aaefca`/`02a9897` 零漂移；双仓门禁全绿未 push）。Actor：实现代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-149 独立评审 PASS WITH CONDITIONS**（报告入档 `7804776a`：D25-1 三态语义逐字一致、单条 SQL 关联子查询真无 N+1、可见性谓词逐字符零变更、非成员可见行摘要完整、防呆两态、命令面板口径不变；门禁亲跑前端五门 265/1884 + ai-pm Windows 1591 通过）。条件（随验收落地）：**C-1 门禁口径勘误**（fmt/clippy「全绿」仅变更面/暖缓存口径成立，全 workspace 冷跑口径基线自身不绿）；**C-2 基线债登记**（ai-pm 基线 fmt 10 处 + clippy error 1 + warn 18——清理后续项非本分支范围）；附注 F-4（AGENTS.md 规则 6 q10 目标已不存在，验收后顺手修订）。
- 2026-12-25: **合并**：ai-pm master `84aaefca` → **`08e299ba`**（快进）；ai-pm-frontend main 已被 152 推进至 `4796713` → 149 分支 rebase（locales 零碰撞）→ **`6c7568c`** 快进推送；**组合树五门亲跑**（vitest **1902/1902** + typecheck/build/check:i18n 全绿）。**部署态**：pm-api 线上仍 `84aaefca`（无 product_links 载荷）——前端防呆按 legacy 全量呈现（诚实降级，符合设计）；过滤器激活 = 下次 pm-api 部署（`08e299ba` 载荷字段上线即生效，待部署窗口）。待 Owner 验收。Actor：独立评审代理 + 控制会话；记录：控制会话。
- 2026-12-25: **pm-api 重部署完成——过滤器正式激活**（部署代理全绿，控制会话登记）。镜像 `aipm/pm-api:git-08e299ba`（三枚随配方构建，worker 两枚未部署留对齐）；`IMAGE_PM_API` 钉定切换（env 备份时间戳后缀）；**零迁移**（台账 81/81 不变）、healthy、RestartCount=0、ERROR=0。**激活探针**：带令牌 `GET /v1/pm/projects` 200 → 行键集含 **`product_links`**；Idevance-Platform 行 `product_links len=1`（{product_id,product_name}——与 152 建立的活跃关联一致，撤回不计入由测试保障）；零令牌 401 双路（:3000/:8092）边界保留。回滚预案落纸（env 备份恢复 → 回 `84aaefca`，无数据回滚需求）。D25-1 规则自此全链生效。异常如实：SEM 心跳停滞为本机 runner 进程消失（18:31 CST 起，先于本次部署全部动作、sem-server 零触碰）——已由控制会话即时恢复（见 135 线登记），与本次变更无因果。Actor：部署代理 + 控制会话；记录：控制会话。
- 2026-12-25: **C-2 基线债清理落地**（清理代理；ai-pm master `08e299ba` → **`be7f88f0`** 快进合入，CI PA-07/PA-08 触发核验中）：fmt 8 处修复（pm-ai 豁免区 2 处移交）+ clippy 全 workspace 冷跑 **EXIT=0**（登记 1 处为早停工件——全量债实测 ~66 处 12 轮迭代全修）+ rustc warn **38 处**（登记 18 为欠计）全量消除；零行为变更逐 hunk 审计（Windows 1966 通过/Linux 容器 1967 通过，失败集=已知环境工件逐名同位）。**C-2 核心验收达成：全 workspace 冷跑口径 clippy 全绿**。登记移交 5 项（pm-ai 豁免区漂移/await_holding_lock ×3 有意模式/no_effect_replace ×1/休眠测试 fn 激活属行为面留 Owner）。合并 WP-A 时 rebase 协调归控制会话。Actor：清理代理；记录：控制会话。
