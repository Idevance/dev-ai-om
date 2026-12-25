# DEV-TASK-150 — 全局介入收件箱与项目组消歧（前端增量）

- Status: **Paused（Owner 2026-12-25「收件箱暂停」——主线优先；授权未撤销，恢复待 Owner）**（原：Authorized · Activated，[DEV-决策-026](../决策/DEV-决策-026-全局介入收件箱与双上下文菜单主从-2026-12-25.md)，Owner 2026-12-25「go」）
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`）
- Execution Links: 控制会话派发（2026-12-25）；独立评审线照旧
- 相关：[DEV-决策-026](../决策/DEV-决策-026-全局介入收件箱与双上下文菜单主从-2026-12-25.md)；[DEV-TASK-142](DEV-TASK-142-Product-centric前端IA实现-阶段1骨架-DRAFT未授权.md) 阶段 2（组件纪律与呈现件权威）；`ai-pm` master `f94c6227`（租户级端点已合入）

## 1. Objective

两项：① 全局一级「介入收件箱」（en: Interventions）——消费租户级 `GET /v1/pm/human-attention`，让独立 Project 的介入事项在全局可见（补 D20-6① 的最后缺口）；② projectScoped 组头部携带当前项目名消歧（双上下文并存时两个世界可分辨）。

## 2. Scope

1. **租户级客户端**：`src/api/humanAttention.ts` 增租户级封装（`GET /v1/pm/human-attention`；`reason_class`/`item_type` CSV 白名单防呆、`limit` clamp 1..200 默认 50、`cursor` 透传——逐条沿 142 阶段 2 既有口径）；后端契约以代码实态亲读为准（`apps/pm-api/src/human_attention.rs`），先 fetch ai-pm 最新 master。
2. **介入收件箱视图**：新路由（如 `/interventions`）+ 全局组导航项（i18n zh「介入收件箱」/en「Interventions」）；呈现**复用** 142 阶段 2 既有件（zone-state/ZoneStateBlock、deadline 客户端派生、`inbox-merge` 呈现层归并、`CursorPagination`、needs_approval 治理级披露、回复深链跳 per-project 介入 UI）；出处披露 = Project + Task + Run（+ 所属 Product 若载荷可得，可得性如实）；Product 上下文外 UI 从此存在（142 阶段 2 的「租户级不接线」随本任务解除）。**零 mock**。
3. **消歧标注**：projectScoped 三组（项目总览/开发/知识）头部追加当前项目名（`currentProjectId` → 项目名解析，加载态/失败态诚实降级为纯组名）；i18n 双语；无双上下文时不追加。
4. **回归**：`/notifications` 通知中心零改动；Product Inbox 零改动；深链与 `carryProjectContext` 既有断言全过。

## 3. Non-goals

零后端/协议变更；不改 Product Inbox 语义与组件行为；不做菜单徽标计数（另行裁决）；不动 142 阶段 1/2 已验收件（复用不重写）。

## 4. Gates

基线 = fetch 后最新 origin/main（`02a9897` 或更新）；eslint 变更文件 `--max-warnings 0` + `vue-tsc` + vitest 全量 + `pnpm build` + `check:i18n` 全绿（CI 暂停，本地门为权威）；测试：白名单防呆、四态、归并/游标/披露复用件不回归、消歧标注双态、导航断言随迁；分支 `feat/global-interventions`（并发会话活跃，显式路径 add）。

## Status log

- 2026-12-25: Owner「go」激活 + 实现代理派出（控制会话）。
- 2026-12-25: **Owner「收件箱暂停」→ Paused（主线优先：idevance 可部署 + 自己开发自己）**。实现代理即时停止，交接：分支 `feat/global-interventions` @ `02a9897`（=origin/main 基线，无新提交），worktree `D:/projects/wt-ai-pm-fe-150` clean 零改动；已完成仅调研（租户级端点契约实态：信封无顶层 product_id、卡片 product 字段 skip_serializing_if 缺席、6×3 CSV 白名单、非 TrustedHuman 404；前端消歧最小面=projectScoped 组标题动态化），实现量 0%。调研结论可直接复用为恢复上下文包。Actor：Owner；记录：控制会话。
