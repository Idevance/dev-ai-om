# DEV-TASK-155 — 团队自助三面：创建团队 / 申请加入 / 团队基本编辑（前端）

- Status: **Authorized · Activated（Owner 2026-12-25「用户创建团队，或者用户申请加入团队，用户对自己的团队基本编辑。前端好像都没有，我认为是要添加的」）**
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`；后端零改动——Phase A 审计已证后端双路径面齐备）
- Execution Links: 控制会话派发（2026-12-25）；依赖事实 = [DEV-TASK-152 Phase A 审计](DEV-TASK-152-团队业务渠道打通-申请与自建双路径.md)（端点/守卫/身份流）+ Phase B 已合并件（`4796713`：B1 锚修正/B3 邀请管理卡/D2 noTeam 入口）
- 相关：[DEV-决策-025](../决策/DEV-决策-025-全局项目列表过滤与产品列表口径-2026-12-25.md)；认领制语义（一租户一团，409 `team_already_exists`）

## 1. Objective

团队自助三面在 UI 完整可达可用：
1. **创建团队**：真实入口 + 完整表单（name 必填 / slug / description）+ 诚实结果态（409 `team_already_exists` → 「本工作空间已有团队，转加入」引导；201 → 进入团队上下文）。
2. **申请加入（受邀者接受面）**：用户侧粘贴邀请链接/token → **preview**（团队名/邀请人/角色/有效期，`GET /v1/pm/invitations|invitation-links/preview`）→ **accept**（`POST /v1/pm/invitations|invitation-links/accept`）→ 已是成员幂等提示 / 成功进入团队上下文；`/join?token=` 与 `/join`（手动粘贴）双入口；TeamSwitcher/设置页可达。
3. **团队基本编辑**：Owner 对本队档案编辑（name/description；slug 服务端同步）——`PATCH /v1/pm/teams/{id}`，落 `SettingsTeamGeneralView`（或其团队档案区），非 Owner 只读展示。

## 2. Scope 要点

- 建队表单与 onboarding 流的复用/整理（`/onboarding/create` 保留为引导流；新增/强化入口：TeamSwitcher「创建团队」、设置域空态）。
- 受邀者接受面为**新建**（现无页面）；email 邀请与链接两源统一到 token 语义（后端两 accept 端点）；`already_member` 幂等态、`invitation_tenant_mismatch`/REVOKED/EXPIRED/EXHAUSTED 错误态诚实呈现（引导找邀请人，不伪装）。
- 编辑面：Owner-only（后端 `is_admin` 守卫）写、成员只读；slug 编辑项按后端行为（slug 同步 tenant 档案）如实呈现或收进高级项。
- B2 边界：受邀者**必须已有同租户账号**（lmms 供给，Owner 裁决线）——接受面在有账号前提下实现，登录墙后逻辑；未登录 → 先登录再回跳（携带 token）。
- i18n 双语全键；四态纪律（loading/ready/empty/failed + 业务错误分型）；零 mock 进生产路径（dev-mock 走既有 plugin 模式）。

## 3. Non-goals

零后端改动；不做「主动申请入队」（后端无该端点——现模型为邀请制，如需申请制另立裁决）；不做 SMTP 邮件送达（G2 已裁决复制分享）；B2 账号供给。

## 4. Gates 与流程

eslint 变更文件 `--max-warnings 0` + `vue-tsc` + vitest 全量 + `pnpm build` + `check:i18n`；测试：三面各自正反例（建队 201/409、join preview→accept→幂等/错误态、编辑 Owner 写/非 Owner 只读）+ 导航断言；独立评审 → Owner 验收 → 合并部署。

## Status log

- 2026-12-25: Owner 方向立项 + 实现代理派发（控制会话）。
- 2026-12-25: **实现交付**（分支 `feat/team-self-service` @ `0f37bef`，基线 `6c7568c` = 现行 main，5 提交 30 文件 +1787/−180，未 push）：面 1 创建团队（`/onboarding/create` 复用强化 + 409 认领制诚实结果面 + TeamSwitcher/AI 页/General 页三处入口 + 201 分流）；面 2 申请加入（**新建 `/join`**：单输入框双格式自适应——链接参数截取 + invitations/links preview 自动回退锁定 accept 端点；深链未登录 redirect 带 token；七态诚实分型；`/invitation/accept` 保留 accept_path 兼容）；面 3 基本编辑（Owner PATCH name/description，**slug 只读化**——旧实现 PATCH 下发 slug 会置空覆盖服务端同步值，修正；非 Owner 禁用只读）。顺带修复三处既有缺陷（错误对象直传 translateError 退化 / AuthLoadingView 深链吞没）。门禁：eslint 17 文件 0 / vue-tsc 0 / vitest **271 文件 1924 用例**（基线 269/1902）+ build + check:i18n 6771 对齐。独立评审已派。Actor：实现代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-155 独立评审 PASS（零条件，4 非阻断观察 O-1..O-4）**，报告入档 dev-ai-om `a56d36f9`（O-1 slug 置空机理更正为 stale 回显风险——方向正确留档；O-2 description 无法经 UI 清空=基线既有；O-3 onboarding 门分支无专测=既有缺口；O-4 invite-error 依赖 pm-api 错误体无 code 字段——协议演进需复评）。**合并**：前端 main `6c7568c` → **`0f37bef`**（快进）。**156（申请+批准流）随即派发**。Actor：独立评审代理 + 控制会话；记录：控制会话。
- 2026-12-25: **合并**：评审期间 origin/main 被并发推进（`2f7656aa`：顶栏项目切换器导航式恢复/个人工作区重排/按钮描边等 4 提交 24 文件）→ 155 分支 rebase（**零冲突**）→ 组合树五门重跑全绿（vitest **273 文件 1933**/typecheck/build/i18n）→ 快进合入 main **`5108b74`**。TeamSwitcher 交互风险点经全量测试覆盖证实无碍。Actor：控制会话；记录：控制会话。
