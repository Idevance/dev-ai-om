# DEV-TASK-159 — 通知面收尾：顶栏铃铛未读徽标（前端）

- Status: **Authorized · Activated（Owner 2026-12-26「go」按推荐执行）**
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`；零后端——未读数能力 base/notification SDK 已有）
- Execution Links: 控制会话派发（2026-12-26）；依赖 = `1f7d491`（/notifications 通知中心已接真）+ `base/notification.ts`（lmms notification-service SDK：公告/未读数）

## 1. Objective

顶栏铃铛显示未读数徽标——通知面最后一角：用户不进列表页即可感知未读。

## 2. Scope

1. **未读计数获取**：`base/notification.ts` SDK 未读数能力（自查函数名/返回形状——公告/未读数维度，Phase A 探查确认「不含 WS」）→ 轮询/挂载刷新策略（进入应用时 + 打开面板后刷新；无 WS 不做实时推）。
2. **徽标渲染**：TopBar 铃铛挂未读计数 chip（0 → 不渲染；99+ 封顶）；点击铃铛 → `/notifications`（既有路由不动）。
3. 测试：计数获取/渲染/0 态/错误降级（接口失败徽标隐藏不伪装）+ 既有 TopBar 测试零弱化。

## 3. Non-goals

零后端改动；不做实时 WS 推送；不做 SEM 事件接入通知流（跨域增量另案）；不做 per-item 未读细分导航（列表页已有）。

## 4. Gates

五门全绿（eslint/vue-tsc/vitest/build/check:i18n）→ 独立评审 → Owner 验收 → 合并随下次前端部署。
