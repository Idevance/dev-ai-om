# DEV-TASK-152 — 团队业务渠道打通：申请加入与自建团队双路径

- Status: **Implemented · Reviewed PASS · Merged（B1 后端 `4796713` + Phase B 残留清偿 rebase `ff8f7ed` 合并 frontend main 已推；[DEV-REVIEW-152-B](../../result/DEV-TASK-152/DEV-REVIEW-152-B-独立评审-2026-12-26.md) PASS 双向红验；自建路径全链闭环，申请路径待 B2）**
- Phase B 收口（2026-12-26）：mock 三旧锚迁移（tenants→teams 档案/members/PATCH，旧锚必红断言）+ 成员页无团队空态引导（create/join 双入口，零误加载）+ bob 种子 role 词表对齐；rebase `a8635e4` 后 vitest 1978 / i18n 6850 闭算吻合六门绿；LLM tenants 锚实为 fixtures 内部复用别名（对外契约=teams 与后端一致，评审 O-2 勘误）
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

## Status log

- 2026-12-25: 立项激活 + Phase A 审计代理派发（控制会话）。
- 2026-12-25: **Phase A 审计完成**（后端 `84aaefca`/前端 `02a9897` 同线上构建亲读 + 线上只读探针）。**核心结论：后端双路径完整自洽、零后端改动必要**；admin 建队路径实测前置全绿（self-service 建团=认领制一租户一团）。**断点清单**：B1（阻断，前端锚错位——Onboarding 两视图把 tenant_id 当 teamId 传邀请/链接 API → 建团后邀请/链接必炸 404；P4-ORG Phase 2 锚切换漏改）；B2（身份死锁，lmms 侧——register 403 closed + pm 邀请不建号 + 接受需同租户既有 principal → 无账号受邀者结构性走不通；第二主体须经 lmms 管理面供给，**交 Owner 裁决**，lmms 仓不在本机无法代码级核验——审计局限如实披露）；B3（邀请运营 UI 零调用点）；D1（Team AI 页无团队裸 404）/D2（无团队用户滞留无路回 onboarding）/D3（网关统一鉴权覆盖 pm 公开路径——部署面核对）；G1–G4 缺口。**下游激活清单确认**：admin 入队即解锁建项目（`core.project`=0 卡死面开闸）/owning-Team 读面/Team AI 全家桶/通道③ 团队凭据/工作区正常态。Phase B 前端修复轮已派（B1 最小面 1–2 文件 + G3/G4/D1/B3 最小版/D2 最小版）。Actor：审计代理；记录：控制会话。
- 2026-12-25: **Phase B 前端修复轮交付**（分支 `feat/team-channel-b1-fix` @ `4796713`，基线 `02a9897`，6 提交 20 文件 +1368/−191，worktree `wt-ai-pm-fe-152`，未 push）：B1 两视图锚修正（memberships[0].team_id 优先序 + 防回归测试钉 tenant_id≠team_id）+ G4 去 ADMIN 选项（死键清理）+ G3 mock 正锚与回归断言 + D1 Team AI 无团队引导态 + B3 成员页邀请管理卡（最小版）+ D2 TeamSwitcher 入口。门禁：eslint 12 文件 0 / vue-tsc 0 / vitest **269 文件 1895 用例全绿**（基线 265/1877）+ build + check:i18n 6745 对齐。登记遗留：fixtures 三处相邻端点旧锚（下轮同法迁移）、mock 种子 bob role=admin（种子对齐边界未动）、B3 accept_path 复制仅创建时刻（契约一致）。独立评审已派。Actor：修复代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-152 Phase B 独立评审 PASS（零条件）**，报告入档 dev-ai-om `828cab67`（六项声明逐条核证：B1 根修有效 + 锚回退必红测试、G4 契约一致、G3 评审亲做反向验证改回旧锚立红、D1/B3/D2 语义与守卫对齐、五门亲跑 269 文件 1895 用例全绿、边界 20 文件精确吻合）。**合并**：前端 main `02a9897` → **`4796713`**（快进推送，六提交各自锚定 DEV-TASK-152）。待部署 + 端到端。Actor：独立评审代理 + 控制会话；记录：控制会话。
- 2026-12-25: **部署 + 端到端完成（部署端到端代理执行至补核步时连接中断——六步核心全绿，控制会话已在宿主机/DB 逐项补核完成收口）**。① **部署**：前端 `aipm/ai-pm-frontend:git-4796713` 上线 healthy（`docker ps` 实测）。② **自建路径端到端全绿**（admin API 视角，bootstrap JWT 一次性使用零明文）：建队 `POST /v1/pm/teams` **201** → 团队 **`276ff230`「Idevance」落 admin 租户 `38c340be`**（DB 直查确认，非种子租户）；`/me` → team 非空 + owner；邀请链接 **201 + preview 200**；**建项目 201** → **`9388dfaa`「Idevance-Platform」team_id=276ff230**，`core.project` **0→1**——主线数据面开闸（bootstrap.rs 团队归属 + 5 编制 + AI 配置事务内自动生成，201 即事务成功；编制/AI 配置明细与审计行补核因代理中断未完成——低风险登记待后续走查）。③ **B1 修复上线生效**：邀请/链接经真实 team id 调用不再 404。④ **申请路径**：后端面全通，唯 B2（lmms 第二主体账号供给）待 Owner 裁决——受邀者链接已可生成与预览。**任务状态：自建路径 CLOSED（端到端实证）；申请路径待 B2**。Actor：部署端到端代理 + 控制会话；记录：控制会话。
- 2026-12-25: **Product 侧数据面补全完成（主线数据准备代理；控制会话已核证 DB 行/审计/四步探针）**。产品 **`ce0f5f60`「Idevance」**（key=IDEVANCE，status=normal，team=276ff230）**201** 建立于 admin 租户；关联 **`a59e73ff`** product↔project `9388dfaa` **201**（created_by=admin，撤链端点 `/product-links/{id}/end` 另存）。四步验证全 200：团队产品列表/项目产品列表（task_count:0）/产品 profile/links。DB 核对：`core.product` 0→1、`product_project_link` 1 行、`product_member` owner=admin、`governance.tenant_audit_log` 两行（product.created + product_link.created，interactive）。**下游状态：产品/项目/团队/成员四层齐备——Product 工作区四区（Goal-chat/Harness Inbox/Execution/Resources）自此有真实数据可走查，自开发演练数据面完备**。API 实态登记：建产品 `POST /gw/v1/pm/teams/{team_id}/products`（TrustedHuman + active member）；关联 `POST /gw/v1/pm/products/{id}/links`（product normal + 双端同 Team）。披露：代理会话输出曾一次性出现 bootstrap 口令（打码 sed 未命中所致；未落任何文件/仓库/报告，后续零回显）——与前次 service.json 披露同性质，备知。Actor：数据面代理；记录：控制会话。
