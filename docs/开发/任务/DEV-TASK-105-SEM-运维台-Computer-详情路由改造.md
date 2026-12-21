# DEV-TASK-105 — SEM 运维台 Computer 详情路由改造（列表-详情分离）

- Task ID: `DEV-TASK-105`
- Goal: —（SEM 运维台程序增量；随 `DEV-计划-012`）
- Type: `IMPLEMENTATION + VALIDATION`（前端）
- Status: **Completed**（2026-12-21；实施 `1dc7f4f` 经 Owner 合并指令以 merge `7592869` 入 ai-pm-frontend main，分支已删）
- Authorization: **Owner 2026-12-21「激活，go」**（实现）；合并由 Owner 合并指令落地（并发会话执行）
- Last Updated: `2026-12-21`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm-frontend `origin/main` `7592869`（实施 `1dc7f4f`；分支已删）
- Result Directory: `result/DEV-TASK-105/` — 产生持久执行证据时创建；本任务为代码变更，须保留精确源 SHA
- Related: [DEV-TASK-091](DEV-TASK-091-SEM-运维台-前端页面.md)（运维台页面交付）、[DEV-TASK-092](DEV-TASK-092-SEM-OPS-IAM-链路与alpha部署.md)（部署与修复轮）、[TB-015](../../治理/技术-决策-基线-登记册.md#tb-015-前端列表-详情分离富详情必须可独立寻址详情路由)（前端列表-详情分离强制项）、协议 `IVP-SEM-OPS-001`（已批准）
- Source baseline: `Idevance/ai-pm-frontend` `origin/main` `7b2e7b4`（登记时实核；激活时按 §6 前移核验更新为 `e62f844`——089b 六维增量，不触本任务面；已部署镜像 `aipm/ai-pm-frontend:git-7b2e7b4`）

## 1. Objective

Computers 页签的审计时间线从「列表行内展开」改为「独立详情路由」：详情 URL 可深链、可分享、刷新/直开可直达，满足 TB-015（富详情必须可独立寻址）。

背景：Owner 验收轮反馈（2026-12-21，10.1.1.20 已部署运维台实测）——列表与富详情同页不合理。审计时间线是自带表头/多列/游标分页/记录级操作（撤销此码）的完整二级表格，当前被塞进 Computers 列表的一格 `<TableRow>` 内展开（`ComputersPanel.vue` `auditComputerId` + 内嵌 `AuditTimelinePanel`），破坏列表布局、挤压列宽、且无深链。Owner 裁决方向：**详情路由**（理由：URL 便于分享给同事协助）。该裁决已登记为强制项 TB-015。

## 2. Scope

- 新增 Computer 详情路由（建议 `/admin/sem-ops/computers/:computerId`；最终落位按前端既有路由/导航结构，偏差记入交付说明）：
  - 身份头部：display_name（computer UUID 作副行）、state、当前 runner、key_version、last_authenticated_at、未消费码数；
  - 审计时间线：复用/迁移既有 `AuditTimelinePanel`，游标分页语义不变（协议 `IVP-SEM-OPS-001`）；
  - 记录级操作：撤销此码（沿用既有 409 如实展示语义，091 errata 已定稿）。
- Computers 列表页：移除行内展开详情行（`auditComputerId` 切换 + 表格内嵌面板）；「审计」动作改为跳转详情路由。
- 详情页错误处理：401/403/404/429（`Retry-After` 提示）/503 分类反馈，沿用 091 §2 约定与 sessionFetch 链路（092 已定，不得回退为裸 fetch）。
- 深链与刷新：详情页仅凭 `computerId` 从 API 重建视图；URL 不得携带业务数据。

## 3. Non-goals

- 不改协议 `IVP-SEM-OPS-001` 与 sem-server。
- 不改 Runners 页签（六维 Runner 详情为已延期的独立增量；实施时按 TB-015 同规则另行立项）。
- 不改注册签发向导与令牌链路（sessionFetch/TokenProvider 维持 092 交付形态）。
- 不改部署管道本体；本任务交付代码与门禁证据，部署到 10.1.1.20 与浏览器验收随 092 验收轮另行授权。
- 一次性码展示纪律不变（协议 §5.4：单次展示、不落 localStorage/日志/路由参数）。
- 列表页的分页/筛选状态在详情往返后的保留行为不在本任务范围（如需另立项）。

## 4. Inputs and constraints

- TB-015（Owner 2026-12-21 裁决，强制项）：富详情（自有表格/分页/操作集/独立刷新语义任一命中）必须路由级可独立寻址；路由只带 ID。
- `ai-pm-frontend` @ `7b2e7b4`：`src/views/admin/semops/`（`SemOpsConsoleView` tab 壳、`ComputersPanel`、`AuditTimelinePanel` 等）、`src/router/navigation.ts`、`src/api/semops/`（sessionFetch + TokenProvider）。
- 协议 `IVP-SEM-OPS-001`（已批准 v0.2.0）：审计时间线游标分页（`after`/`limit`）、撤码已撤销 → 409 非幂等、§5.4 一次性码展示纪律。
- 门禁约束（仓库既有惯例）：eslint `--max-warnings 0`、vitest、vue-tsc、build、prettier 须在隔离 LF 克隆验证（主树 autocrlf 假阳性）；pnpm 需 `--registry=Verdaccio`（config-dep bootstrap）；**禁止 `git add -A`**（CI fmt 只查 PR 变更文件，推送前核对 base..HEAD diff 清单）。

## 5. Deliverables

1. Computer 详情路由 + 详情视图组件 + Computers 列表改造（含组件/路由测试）。
2. 门禁证据：eslint / vitest / vue-tsc / build / 隔离 LF 克隆 prettier 全绿输出。
3. 验收走查记录：本地 fixture 或经授权测试环境的「列表 → 详情 → 返回 → 深链直达」走查与截图/文本记录，归档 `result/DEV-TASK-105/`。
4. base..HEAD 精确 diff 清单（证明无无关文件混入）。

## 6. Verification baseline

- Source baseline: `Idevance/ai-pm-frontend` `origin/main` `7b2e7b4`（2026-12-21 核验；激活时执行方复核 origin/main 是否前移，前移则向控制会话报告后更新基线）。
- Behavior/contract baseline: 审计时间线游标分页、撤码 409 如实展示、一次性码单次展示、401→刷新→重放链路（092 交付）为不变量；当前违例现状 = 时间线行内展开于列表 `<TableRow>`。
- Test baseline: 仓库 vitest 全量基线（092 修复轮后主干全绿）；执行方开工前先跑一遍全量确认起点绿。
- Coverage matrix: 正常路径（列表→详情→返回；深链直达；时间线分页「从头加载/下一页」）；错误路径（无效/不存在 computerId、401/403/429/503、撤码 409）；边界（UUID 特殊字符路由转义、刷新直达、直开无列表上下文）；权限（无 ops 权限访问详情）；并发/集成 N/A（纯前端）；构建检查（vue-tsc/build/prettier 隔离克隆）。
- Exit criteria: §7 全部满足；残留在「列表分页状态保留」等显式非目标内。
- Baseline provenance: 来源见 §4，2026-12-21 控制会话实核；协议语义为已批准事实，路由落位惯例为仓库事实（待执行方实读确认）。

## 7. Acceptance criteria

- [x] A1 深链：详情 URL 直接打开/刷新可达，凭 `computerId` 重建完整视图；无效/不存在 ID 与 401/403/429（Retry-After）/503 均有用户可见分类反馈。——测试 + fixture 浏览器走查（刷新重建、未知 ID 404 分类反馈、不伪造对象）
- [x] A2 分离：Computers 列表不再有行内展开详情行；「审计」动作跳转详情路由。——测试 + 浏览器走查（返回后列表无时间线）
- [x] A3 只带 ID：URL 仅含稳定标识符，不含业务数据（display_name 等）。——测试断言 fullPath/query + 走查 URL
- [x] A4 语义不变：游标分页、撤销此码（含 409 如实展示）、一次性码纪律、错误分类与 091/092 基线一致；既有相关测试迁移/新增后全量绿。——AuditTimelinePanel 本体零改动（其 6 用例原样绿），全量 1627/1627
- [x] A5 门禁全绿（eslint/vitest/vue-tsc/build/隔离 LF prettier）；base..HEAD diff 核对无无关混入。——实施 `1dc7f4f`，9 文件 +498/−46，diff 逐文件核对
- [x] A6 浏览器走查：列表 → 详情 → 返回 → 深链直达全链路，证据归档 `result/DEV-TASK-105/`。——本地 fixture（Node mock SEM，未入仓，091 同例）+ 真实浏览器；截图 2 张；**真后端复核随 092 下一轮部署验收**（非残留义务，091 先例口径）
- [x] 证据链到精确 commit/SHA；残留未知显式列出（无任务级残留；RunnersPanel 内嵌详情同属 TB-015 违例，归 Runners 详情增量另行处理）。

## 8. Dependencies and risks

- Dependencies: DEV-TASK-091/092 已交付；TB-015 已登记。无未满足前置。
- Risks / blockers: 详情路由与 `SemOpsConsoleView` tab 型页面导航的共存方式（子路由 vs 独立路由 + 返回）取决于前端既有导航惯例——按惯例实现，无惯例可循时停下报 Owner（见 §9 Stop conditions）。

## 9. Authorization boundary

- Authorized actions: `ai-pm-frontend` 内新增/修改 semops 视图/路由/相关 SDK 调用与测试；分支建议 `feat/sem-ops-computer-detail-route`。
- Prohibited actions: 协议/sem-server/部署管道/其他页面改动；合并须 Owner 批准（PAT 无 PR-create：沿用 091 惯例手工 merge + SSH push 并如实记录）；禁止部署/发布；禁止 `git add -A`；不碰 `10.1.1.20`。
- Authorization source: Owner 2026-12-21 方向裁决「详情路由」（记录于 TB-015 与本契约状态日志）；本契约为 Proposed，激活须 Owner 明确指令。
- Stop conditions: 路由结构与既有导航冲突且无惯例可循；基线前移或与 §6 不符；发现需要协议/SEM 侧变更才能完成。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-21 | 控制会话 | 契约登记（Proposed / Not Authorized） | 本文件；dev-ai-om main 提交 |
| 2026-12-21 | 控制会话 | TB-015 登记 + 本任务看板/索引登记行入主线 | dev-ai-om main `b00ba15c`（见状态日志竞合说明） |
| 2026-12-21 | 控制会话（Owner「激活，go」） | 激活 + 基线前移核验（→`e62f844`）+ 实现/门禁/A6 走查 | ai-pm-frontend `1dc7f4f`（分支 feat/sem-ops-computer-detail-route） |
| 2026-12-21 | 并发会话（Owner 合并指令） | merge 入 main，分支删除 | ai-pm-frontend `origin/main` `7592869`（父 `d44606d`+`1dc7f4f`）；合并头 semops+router 97/97 复跑 |

## 11. Status log

- 2026-12-21: Created as **Proposed / Not Authorized**。来源：Owner 验收轮反馈「列表与详情同页不合理」→ 方向裁决「详情路由」（理由：URL 分享给同事协助）；规则登记 TB-015（技术决策基线登记册，同日）。同屏次要发现 F-2/F-3/F-4 未入核心范围，待 Owner 裁决（见 §13）。
- 2026-12-21: **登记竞合留痕**——共享检出上并发会话先于本会话提交，TB-015 登记册条目与本任务在看板/README 索引中的登记行，被并入并发提交 `b00ba15c`（「docs(任务,092) 089b /runners 增量交付入档」）随 origin/main 推送；逐文件 diff 核验 +9/+1/+1 与本会话编辑内容一致，无丢失无冲突。历史不作重写（避免 force-push 碰撞并发会话）；提交归属以此说明为准。本契约文件随后单独提交。
- 2026-12-21: Owner「激活，go」→ **In Progress**。激活前置核验：origin/main 前移至 `e62f844`（089b 六维增量；差集不触本任务面），基线按 §6 更新；控制会话直接执行（089/090/092 修复轮先例）。分支 `feat/sem-ops-computer-detail-route` @ `1dc7f4f`（9 文件 +498/−46，diff 逐文件核对无无关混入）。
- 2026-12-21: **交付** → 门禁：eslint `--max-warnings 0`（变更路径）/ vitest 全量 **1627/1627**（245 文件；基线 1619，净增 8）/ vue-tsc / build / 隔离 LF 克隆 prettier（9 变更文件全过）。A6 本地 fixture 浏览器走查全链路：`?tab=computers` 深链直达（页签选中）、审计→详情路由（URL 只带 computerId）、深链硬刷新重建（h1=display_name + 身份/时间线齐全）、返回列表落 Computers 页签（列表无内嵌时间线）、未知 ID 深链 404 分类反馈（无伪造对象、不请求时间线）；截图 2 张归档 `result/DEV-TASK-105/`。附带核验发现：RunnersPanel 同样存在内嵌详情（`selectedId`+`RunnerDetailCard`）——TB-015 违例现状，归 Runners 详情增量（本任务 Non-goal）。
- 2026-12-21: **合并 + Completed**——并发会话按 Owner 合并指令执行 merge：`7592869`（父 `d44606d` + `1dc7f4f`）推 origin/main，本地/远端分支已删；合并头复跑 semops+router 97/97。状态 Proposed → In Progress → **Completed**（真后端浏览器复核随 DEV-TASK-092 下一轮部署验收，非本任务残留义务；091 fixture 走查同口径）。

## 12. Completion / closure

不得在 §7 全部满足且 Owner 验收记录在案之前标记 Completed。验收决策与证据链接随状态转换记录。

## 13. 附：待 Owner 裁决的次要发现（未入本轮核心范围）

- **F-2** 审计时间线「明细」列直接渲染原始 JSON（如 `{"expires_at":...}`）——面向操作员应渲染为可读文案（如「过期于 2026-12-20 10:01」），原始值收 tooltip/展开。
- **F-3** 审计时间线标题用裸 computer UUID——详情路由落地后详情头部以 display_name 为主标题（UUID 作副行）即可自然解决；Owner 可批准将其转为 A1 验收项的一部分。
- **F-4** Computers tab 内「注册签发」按钮与顶部 tab 同名，易误认跳转——建议按钮改名「签发注册码」。
