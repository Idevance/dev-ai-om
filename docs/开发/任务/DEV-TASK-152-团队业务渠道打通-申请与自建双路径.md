# DEV-TASK-152 — 团队业务渠道打通：申请加入与自建团队双路径

- Status: **Authorized · Activated（Owner 2026-12-25「主要要把这个业务渠道打通；可以申请 team，也可以自建团队」）**
- Type: **SOURCE AUDIT + END-TO-END CHANNEL VERIFICATION + FIX（按审计结果定面）**
- Execution Links: 控制会话派发（2026-12-25；Phase A 审计代理已派）；[DEV-决策-025](../决策/DEV-决策-025-全局项目列表过滤与产品列表口径-2026-12-25.md) 同日上下文
- 背景事实（控制会话已核实）：10.1.1.20 线上后端 = master `84aaefca`、前端 = `02a9897`（均含 Team Onboarding 面）；库内唯一团队「System Team」属种子租户（`…0010`）且 owner 为无登录种子幽灵 `dev-off`——对真实用户结构性不可达（`guard_team` 租户比对直接 team not found）；admin（租户 `38c340be` owner）**当前无团队**；`core.project.team_id NOT NULL`（迁移 0063）→ 无团队 = 建不了项目/产品，主线数据面被此卡住
- 种子团队处置：**不动**（Owner「先不动」）

## 1. Objective

团队业务渠道双路径端到端可用：
1. **自建路径**：登录用户 → 建队（`POST /v1/pm/teams`，创建者=owner）→ 成员/角色/邀请管理 → 下游（Team 设置页、Team AI 配置、建项目时团队归属）。
2. **申请路径**：已有团队 → 邀请（定点邀请或邀请链接）→ 受邀者接受入队；以及无团队用户的「申请加入」体验（邀请链接如何到达与被接受）。

## 2. Phase A — 渠道审计（已派，只读）

- 后端面：team 建队/邀请/链接/接受/成员/角色/退出全端点清单与守卫（`team_onboarding.rs`/`team_members.rs`/`team_llm_guard.rs`，master `84aaefca` 亲读）；**受邀者接受流**（接受端点、身份要求——注册关闭（lmms register closed）背景下受邀者账号从何而来：既有用户？邀请建号？）。
- 前端面（`02a9897`）：建队入口存在性（Settings 域/引导页）、邀请管理 UI、**受邀者落地面**（链接打开后接受交互）、成员管理 UI。
- 数据/部署面：线上库团队/成员/邀请表现状；`core.project` 建队前置的实际接线（建项目请求的 team_id 从哪来）。
- 输出：渠道断点清单（端点缺失/UI 缺口/身份死锁/下游断链四类），修复面建议。

## 3. Phase B — 修复与端到端验证（面由 Phase A 定）

- 修复实现（仓别按断点定）→ 双平台门禁 → 独立评审 → 线上部署（测试环境授权）→ **端到端双路径走查**（自建 + 申请，admin + 第二真实主体）。
- 验收标准：admin 登录建队成功且 UI 可管理；第二条真实路径（邀请链接/邀请）让一个非成员主体成为 active 成员；成员身份解锁建项目/Team AI 配置页。

## 4. Non-goals

种子团队及其租户不清理不改写；lmms 注册开放策略不属本任务（若受邀者账号问题是死锁点，登记缺口交 Owner 裁决）；SEM 侧零改动。
