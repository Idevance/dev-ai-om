# DEV-TASK-160 — 通知列表面契约漂移修复（SDK 裸数组 vs 提供方分页信封）

- Status: **Implemented · Reviewed PASS · Merged（`15c6a85`+`a8635e4`；[DEV-REVIEW-160](../../result/DEV-TASK-160/DEV-REVIEW-160-独立评审-2026-12-26.md) PASS 0 阻断；六门全绿；fast-forward 合并 frontend main `1453c5f..a8635e4` 已推送；随下次前端部署）**
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`；零后端——提供方 infra 侧契约为准）
- Execution Links: 控制会话派发（2026-12-26）；依据 = DEV-REVIEW-159 C-2（评审者四版本服务端源码对照亲证）

## 1. Objective

修复通知**列表面**前端与提供方（LMMS notification-service）契约漂移：SDK 1.10.1 `listNotifications` 声明返回裸数组，而提供方权威契约（[IVP-LMMS-NOTIFICATION-001] 协议记录 → infra main `list_mine`）自 2026-11-29/30 起返回 `PagedAnnouncements` 信封 `{items,total,page,size}`（默认 size 20 上限 100）——运行时 `.map()` 对信封对象必坏（`items.map is not a function`）。159 评审已在服务端四版本源码逐字亲证。

## 2. Scope

1. **消费面收敛**：`/notifications` 列表视图与 store 的列表读取全部按信封形状消费（`res.items` + 分页事实 `total/page/size` 如实呈现；不做越界分页 UI 重造——既有分页面按信封字段适配）。
2. **SDK 层处置**：node_modules 不可改——在 `base/notification.ts` 包装层（或调用点）做信封解包 + 形状防御（裸数组 legacy 形态若服务端仍可能返回则兼容，二者取实态为准——以提供方当前部署版本行为为准）；类型声明与实际形状对齐。
3. **回归**：列表加载/翻页/已读/全部已读/错误路径既有测试零弱化；补信封形状用例。
4. 与 DEV-TASK-159 徽标线零耦合（badgeCount 走 unread-count 端点，不受本任务影响）。

## 3. Non-goals

零后端改动；不改提供方 infra 仓；不重造通知 UI/路由；不做 WS 实时推送；SDK 上游版本升级另案（本任务仓内防御收敛）。

## 4. Gates

五门全绿（eslint --max-warnings 0 / vue-tsc / vitest / build / check:i18n）→ 独立评审 → Owner 验收 → 合并随下次前端部署。

## 5. 协议登记随交付

[IVP-LMMS-NOTIFICATION-001]（若协议记录尚缺列表面分页契约条款，本任务交付时向控制会话回报缺口，由控制会话评估 additive 修订——实现侧不得自行改协议文件）。
