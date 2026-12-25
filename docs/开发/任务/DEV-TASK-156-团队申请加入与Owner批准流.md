# DEV-TASK-156 — 团队申请加入与 Owner 批准流（前后端）

- Status: **Authorized · Activated（Owner 2026-12-25「申请加入……team owner 是不是要批准才能加入呢？ui 后端都要支持」）**；派发时点 = DEV-TASK-155（受邀者接受面）合并后（前端 /join 页对接依赖）
- Type: **BACKEND + FRONTEND IMPLEMENTATION**（`Idevance/ai-pm` + `Idevance/ai-pm-frontend`）
- Execution Links: 控制会话派发（2026-12-25）；依赖 = [DEV-TASK-152 Phase A 审计](DEV-TASK-152-团队业务渠道打通-申请与自建双路径.md)（现模型=纯邀请制，无申请/审批环节——审计明证）+ [DEV-TASK-155](DEV-TASK-155-团队自助三面-创建加入与基本编辑.md)（/join 接受面对接点）
- 相关：认领制 V1 语义（一租户一团）；TrustedHuman/激活模型（邀请 accept 先例：激活 principal + 落 team_member + granted_by）

## 1. Objective

在邀请制之外增加**申请-审批制**入队路径：无团队用户对「本工作空间团队」（V1 一租户一团，目标无歧义）提交申请 → **Team Owner 批准/拒绝** → 批准即入队（member）。前后端全链。

## 2. Scope

### 后端（ai-pm）
1. 新表 `core.team_application`（迁移）：team_id / principal_id / status（pending|approved|rejected|withdrawn）/ message?（申请留言，可选长度限）/ decided_by / decided_at / created_at / updated_at；**部分唯一索引** `(team_id, principal_id) WHERE status='pending'`（防重复 pending）。
2. 端点（守卫沿既有家族惯例：TrustedHuman + guard 语义）：
   - `POST /v1/pm/teams/apply`——**服务端解析 caller 租户的团队**（V1 一租户一团，无 team 发现问题；租户无团队 → 404 诚实「无可申请团队」→ 前端引导建队路径）；重复 pending → 409 `application_already_pending`；已激活成员 → 409 `already_member`；成功 → pending + 审计。
   - `GET /v1/pm/teams/{team_id}/applications`——Owner 列 pending（+近期已决，分页简单态）。
   - `POST /v1/pm/teams/{team_id}/applications/{id}/approve`——Owner 批准 → 事务内（application→approved + INSERT team_member(role=member, granted_by=owner) + **principal 激活**——镜像邀请 accept 行为）+ 审计；末位 Owner 规则无涉（新成员恒 member）。
   - `POST /v1/pm/teams/{id}/applications/{id}/reject`——Owner 拒绝 → rejected。
   - `POST /v1/pm/applications/{id}/withdraw`——申请人撤回自己 pending。
   - `GET /v1/pm/applications/mine`——申请人查自己申请状态（前端状态展示源）。
3. **V1 租户边界如实条款**：申请仅限同租户（caller.tenant_id == team.tenant_id）——跨租户申请涉及租户模型演进，不在本任务（如需，另立裁决）。
4. 测试：申请提交/重复 pending 409/成员 409/租户无团队 404、approve 全链（team_member 落行 + 激活 + 审计 + 状态迁移）、reject/withdraw、末位与既有守卫回归。

### 前端（ai-pm-frontend）
1. **申请人面**：`/join` 页（155 交付）扩展「申请加入」路径——无邀请 token 时的主路径：展示本工作空间团队（/me 或 apply 端点回带）→ 提交申请（可选留言）→ 状态态（PENDING 等待批准 / 已批准=进入团队 / 拒绝=诚实呈现）。
2. **Owner 面**：成员页（SettingsTeamMembersView）增「加入申请」区——pending 列表（申请人/时间/留言）+ 批准/拒绝按钮 + 操作后刷新；可与 Phase B 邀请管理卡并列。
3. 状态徽标可选（pending 数），非必须。
4. i18n 双语；错误态诚实分型；零 mock 进生产路径。

## 3. Non-goals
跨租户申请；申请制与邀请制的混合策略调整（并存即可）；推送通知（v1 站内列表）；SMTP。

## 4. Gates 与流程
两仓各自门禁（ai-pm workspace 全测+fmt+clippy 容器配方；前端五门）→ 独立评审 → Owner 验收 → 合并部署 → 端到端走查（第二主体由 B2 供给后：申请 → 批准 → 入队 → 建项目验证下游）。

## Status log

- 2026-12-25: 155 合并落地（main `5108b74`，rebase 组合树 1933/1933）→ 本任务派发条件达成，实现代理派出（控制会话；双仓 ai-pm `feat/team-apply-approval` + ai-pm-frontend `feat/team-apply-ui`）。Actor：控制会话；记录：控制会话。
- 2026-12-25: **实现交付**（ai-pm `feat/team-apply-approval` @ `3bf5ffe1`——基线 rebase 到 `be7f88f0`（C-2 清理后 master）零冲突，迁移 0082 + 六端点 + 白名单扩展 + 14 用例；ai-pm-frontend `feat/team-apply-ui` @ `a7caf3c`——基线 `5108b74`，/join 申请主路径五状态态 + 成员页批准区；门禁：ai-pm Windows 2000/0 + 容器（10 失败=已知环境族）+ clippy 全绿、前端五门 1944/1944）。取舍 8 条如实声明（无 tenant_id 列的租户收口/小写枚举/withdraw 不落 decided/approve 幂等/reject 后可重申/machine 403 零副作用/协议清单同待遇留归口/端到端走查待 B2）。独立评审已派。Actor：实现代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-156 独立评审 PASS WITH CONDITIONS**（报告入档 dev-ai-om `ec335fb5`：安全面全过[租户结构不可跨/approve 事务/白名单滥用面三支闭合/Owner 双闸/machine 403 DB 断言]、状态机八行为点全有测试锚、取舍 8 条全成立、门禁亲跑与声明逐位一致）→ 唯一条件 **C-1 落修**（JoinTeamView 重复 h1 删除，tip `4762190`→rebase）→ **合并**：ai-pm master `be7f88f0` → **`3bf5ffe1`**（快进，CI PA-08 触发）；前端 main `5108b74` → **`ba6b050`**（rebase 于并发推进的 `8c54ee3` 零冲突，组合树 1944/1944 + 三门全绿）。非阻断观察 O-1（team_member 无唯一约束家族既有）/O-2（协议登记同族留归口）/O-3（AGENTS 规则 6 q10 已退役，随 149 线登记）。**待部署**：pm-api 已在 `08e299ba`——156 后端需下次 pm-api 部署带上（0082 迁移）；前端 `/join` 申请面已随 `ba6b050` 待部署。端到端走查待 B2。Actor：独立评审代理 + 实现代理 + 控制会话；记录：控制会话。
