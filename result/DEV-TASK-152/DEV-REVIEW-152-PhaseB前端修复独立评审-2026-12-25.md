# DEV-REVIEW-152 — DEV-TASK-152 Phase B 前端修复轮独立评审（2026-12-25）

- Status: **已完成（独立评审，判定 PASS）**
- 评审对象：`Idevance/ai-pm-frontend` 分支 `feat/team-channel-b1-fix` @ **`4796713`**（基线 `origin/main` `02a9897`，6 提交，20 文件 +1368/−191），worktree `D:/projects/wt-ai-pm-fe-152`（评审时工作树干净）
- 契约权威：`Idevance/ai-pm` master **`84aaefca`**——`apps/pm-api/src/team_onboarding.rs`、`apps/pm-api/src/team_members.rs` 亲读；已验证该两文件自 `84aaefca` 至当前 master `5be8ccd8` **零漂移**（`git diff --stat 84aaefca master -- <两文件>` 为空）
- 评审人：独立评审代理（全新会话，未参与修复）；评审门禁全部亲跑于独立 worktree
- 任务档：[DEV-TASK-152](../../docs/开发/任务/DEV-TASK-152-团队业务渠道打通-申请与自建双路径.md)（Phase A 审计结论见其 Status log 2026-12-25 两条）

## 1. 判定

**PASS**——六项声明（B1/G4/G3/D1/B3/D2）逐条核证属实，五门数字与声明逐一相符，边界声明全部成立；另完成 G3 回归断言反向验证（改回旧锚确证变红）。无阻断项、无弱化项。遗留项均为修复方已登记的既知边界，不阻断本轮。

## 2. 逐项核证

### 2.1 B1 — 邀请/链接端点锚根修（阻断级，根修有效）

**旧锚确认（基线 diff 亲读）：** 两视图基线均为 `const tenantId = computed(() => teamStore.context?.tenant_id ?? "")`，且守卫与调用全部用 `tenantId.value`——Phase A 判定的锚错位实态属实。

**根修落地（4796713 亲读）：**
- `OnboardingInviteMembersView.vue:55-57` 与 `OnboardingInvitationLinkView.vue:55-57`：`teamId = computed(() => teamStore.memberships[0]?.team_id ?? teamStore.currentTeam?.id ?? "")`——主锚 `memberships[0].team_id` 与 `api/llm.ts:47 resolveTenantId()`（`me.memberships?.[0]?.team_id ?? me.tenant_id`）优先序一致；回退臂取 `currentTeam.id`（同为 core.team.id，比 resolveTenantId 的 tenant 回退更保守），注释已如实说明。
- 守卫：`submitInvitations` `if (!teamId.value || validRows.length === 0) return`；`createLink` `if (!teamId.value || creating.value) return`——两处均已换 teamId。
- 调用：`createTeamInvitation(teamId.value, …)`、`createInvitationLink(teamId.value, …)`——两处均已换。
- 全文件 grep：两视图残余 `tenant_id` 字样仅存于教训注释，无任何把 tenant_id 当 teamId 的调用点。邀请域 7 个生产调用点（2 onboarding + 5 members 页）全部为 `teamId.value`/`context.team.id`，无残余。

**防回归测试有效性（亲读 + 语义推演）：** 两新测试（`OnboardingInviteMembersView.test.ts`、`OnboardingInvitationLinkView.test.ts`）注入 `tenant_id: "tenant-not-a-team-id"` 与 `team_id: "00000000-…0001"` **不同值**的 Owner 上下文，断言第一参数 `toBe(TEAM_ID)` 且 `not.toBe(TENANT_ID)`。若锚回退为 `context.tenant_id`，`toHaveBeenCalledWith(TEAM_ID,…)` 与 `not.toBe(TENANT_ID)` 双双变红——回归确实被钉住。

**后端契约对照（84aaefca 逐字）：** 前端 `api/team.ts` 六条邀请域路径与后端 `team_onboarding.rs` 路由表逐一匹配：`GET/POST /v1/pm/teams/{team_id}/invitations`、`POST …/invitations/{invitation_id}/revoke`、`GET/POST /v1/pm/teams/{team_id}/invitation-links`、`POST …/invitation-links/{link_id}/revoke`。请求体 `{email, role}` 对 `CreateInvitationRequest {email, role}`；`{expires_at, max_uses}` 对 `CreateLinkRequest`（serde default，兼容）。

### 2.2 G4 — ADMIN 角色选项移除（与后端 member-only 契约对齐）

- 后端强制（`crates/pm-application/src/team_onboarding.rs:595-599`）：`role != "member"` → 400 `"invitation role must be member"`（Owner 只能经继任产生）。
- 前端：`roleOptions` 仅剩 member；`DraftRow.role` 类型收窄为 `"member"`；提交体 role 固定 member。
- 死键清理：`locales/{en,zh-CN}/team/onboarding.yaml` 各删 `role.admin` 一行；全仓 grep 无 `onboarding.role.admin` 残余引用。
- mock 同步：fixtures 创建邀请 role 强制 `"member"`（契约一致，不再吃 admin 入参）。

### 2.3 G3 — mock 撤旧锚 + 回归断言（反向验证闭环）

- `fixtures.ts` 六处锚 `tenant→teams`：创建邀请、邀请 revoke、GET 邀请、创建链接、链接 revoke、GET 链接——与真后端路由及 `api/team.ts` 三方一致。
- `fixtures.test.ts`（新，7 用例）：6 条经 `@/api/base` 替身走**真实 api/team.ts 函数**钉每条路由可被 resolveMock 命中（miss/4xx 抛错）；第 7 条断言 6 条旧 `/v1/pm/tenants/…` 锚 resolveMock 返回 undefined（保持失效）。
- **评审反向验证（亲做）：** 临时将创建邀请锚改回 `/v1/pm/tenants/` → `fixtures.test.ts` 立红 **2 failed | 5 passed**（createTeamInvitation 命中断言 + 旧锚失效断言双双抓住）；`git checkout` 恢复后复跑 7/7 绿。断言面确实能抓锚错位复发。

### 2.4 D1 — Team AI 页无团队引导态

- `SettingsTeamAiView.load()`：先 `teamStore.load()`，`noTeam = ctx !== null && memberships.length === 0`，noTeam 时**早退**——不再拿镜像 tenant_id 硬打 `/v1/pm/teams/{id}/llm-providers` 吃 404；`/me` 失败仍走旧错误路径。
- 模板：`v-if="noTeam"` 引导区（noTeamTitle/Desc/Create，`data-test='no-team-guide'/'no-team-create'`），Provider 全量面收进 `v-else`；`add-provider` 按钮在 noTeam 时隐藏；`no-team-create` → `/onboarding/create`。
- i18n：`locales/{en,zh-CN}/settings.yaml` 各 3 新键，双语齐。
- 测试：memberships 空 + team null 上下文断言引导态可见、`listLlmProviders` **未**被调用、add-provider 不渲染、点击跳转 `/onboarding/create` 成功。
- 大 diff（+232/−169）核验：删除行全部为模板/样式重构（原 Provider 面整体移入 `v-else`），被移块（provider-filters/provider-count/securityNote/create-form 等）在新结构中全部存活；对应测试文件 +65/−0 纯增。

### 2.5 B3 — 成员页 Owner 邀请管理卡（最小版）

- 卡片 `v-if="isOwner"`（`teamRole === "owner"`）；`loadInvitations()` 仅在 `isOwner` 时追加调用——非 Owner 不暴露入口、不打 Owner-only 端点。后端对照：邀请列表/创建/撤销与链接列表/创建/撤销 handler 均有 `guard_team` + `caller.is_admin`（"team owner required"）双守卫——UI 暴露面与后端矩阵一致，测试断言 plain member 卡隐藏**且**跳过邀请加载。
- 功能面：邮箱邀请（role 固定 member）、生成加入链接、PENDING 邀请与 ACTIVE 链接列表、逐一撤销、撤销后重载；错误落卡内错误位不阻塞成员表。
- `accept_path` 复制仅创建响应时刻：`issuedUrl` 只在 create 响应赋值；列表类型 `TeamInvitation`/`InvitationLink` 无 token/accept_path 字段——与后端「明文 token 只在创建响应出现（库存 SHA-256）」契约一致。
- 锚：复用该页基线已有 `teamId = context?.team?.id`（e6cfdb7 引入、在基线内），正确（core.team.id）。
- i18n：`team.members.*` 新键 en 17 / zh-CN 17，双语齐。

### 2.6 D2 — TeamSwitcher noTeam 入口

- `noTeam = memberships.length === 0` 时渲染整宽 secondary 按钮「创建/加入团队」→ 关浮层并 `router.push("/onboarding/create")`；i18n `team.switcher.createOrJoin` en+zh。
- 测试 2 条：无团队态出现入口并导航成功；已加入团队不出现。两态齐备。

## 3. 门禁亲跑（全部评审人亲跑，非转述）

| 门禁 | 命令/范围 | 结果 | 声明对照 |
|---|---|---|---|
| eslint | 12 个变更 src 文件 | **0 problems**（exit 0） | 与声明一致 |
| vue-tsc | `vue-tsc --noEmit --skipLibCheck` | **0 错误**（exit 0） | 与声明一致 |
| vitest 全量 | `vitest run` | **269 files passed / 1895 tests passed** | 声明 269/1895 ✓；基线 265/1877 → **+4 文件 +18 用例**（新文件 fixtures 7 + TeamSwitcher 2 + LinkView 1 + InviteMembersView 3 = 13；修改文件 +5：D1 1 + members 页 4）✓ |
| build | `pnpm run build` | **exit 0**（built in 3.14s） | 与声明一致 |
| check:i18n | 两脚本 | **zh-CN 55 命名空间 / 6745 key = en 6745 key** 对齐；695 源文件无新增硬编码（豁免存量 95） | 声明 6745=6745 ✓ |

## 4. 边界核证

- **20 文件面：** numstat 精确 20 个文件（8 locale yaml + 12 src），+1368/−191 与声明一致；6 提交清单与声明逐条对应（129d5e4 B1+G4 / 2c7bfae B1 测试修正 / 1e69d3e G3 / e84e744 D1 / bce96cb B3 / 4796713 D2）。
- **零后端改动：** 变更全部在 ai-pm-frontend；`ai-pm` 仓未被本轮触碰（契约两文件 84aaefca→master 零漂移亦核验）。
- **种子 mock 未改：** fixtures.ts 中 bob 种子行（team_members，`role: "admin"`，行 1006-1011）原样未动；fixtures.ts 的 8 处删除行全部为 G3 锚变更 + 创建 role 固定，无种子改动。
- **TB-013 无涉：** diff 中零 TB-013 引用与足迹。
- **未 push：** `origin/main` 仍在基线 `02a9897`；远端无 `feat/team-channel-b1-fix` 分支——「合并为控制会话动作」的前提成立。
- **既有测试无弱化（逐个 diff 亲核）：** 唯一被修改的既有测试为 `SettingsTeamMembersView.test.ts`（+127/−1）与 `SettingsTeamAiView.test.ts`（+65/−0）：前者 −1 行是 `vi.mock` 工厂行扩展（原行带逗号重出现 + 新增 7 个邀请域 mock），后者纯增；其余 4 个测试文件全新。断言无删减、无放宽。

## 5. 发现与局限（均不阻断）

1. **fixtures 残余 tenants 锚范围确认：** fixtures.ts 仍存 17 处 `/v1/pm/tenants/…` mock 锚点。其中 LLM 族（providers/models/authorizations 等 9 处）由 fixtures.ts:1431-1438 显式归一垫片（`/v1/pm/teams/{id}/(llm-.+) → /v1/pm/tenants/$1/$2`，注释声明 Team≡tenant 有意为之）承接，团队锚请求可解析、非死锚；其余（如团队资料 PATCH 等族）为 mock 内部锚。生产 API 层（src/api/ 非 mock）经 grep **零** `/v1/pm/tenants` 引用。修复方登记的「三处相邻端点旧锚下轮同法迁移」方向正确；本轮 G3 已把邀请域全部撤净并有断言钉死，LLM/其他族迁移属下轮范围，评审认可其不阻断。
2. **锚回退臂差异：** 两 onboarding 视图回退臂为 `currentTeam?.id`，而 `resolveTenantId()` 回退 `me.tenant_id`——主锚优先序一致（声明如实），回退臂取值更保守（同为 team id），已在代码注释说明，不构成问题。
3. **B2 未决（任务档既有）：** lmms 注册关闭 + 邀请不建号 → 无账号受邀者结构性走不通，交 Owner 裁决；本轮不涉，前端接受流（preview/accept 路径与后端契约一致）已就绪待 B2 解锁。
4. **端到端走查待部署轮：** Phase B 验收标准（admin 建队→邀请→第二主体入队→解锁建项目/Team AI）的线上双路径走查属部署轮动作，本轮静态/测试面评审不替代。

## 6. 来源与证据清单（评审实际查阅）

- 前端：`ai-pm-frontend` @ `4796713` 全量 diff（`git diff 02a9897..4796713`，numstat/diffstat 亲核）；亲读文件：`OnboardingInviteMembersView.vue(.test.ts)`、`OnboardingInvitationLinkView.vue(.test.ts)`、`api/team.ts`、`api/llm.ts`（resolveTenantId）、`stores/team.ts`、`SettingsTeamMembersView.vue(.test.ts)`、`SettingsTeamAiView.vue(.test.ts)`、`TeamSwitcher.vue(.test.ts)`、`api/mock/fixtures.ts(.test.ts)`、8 个 locale yaml diff。
- 后端：`ai-pm` `84aaefca`（存在性 + `apps/pm-api/src/team_onboarding.rs` 路由与守卫、`crates/pm-application/src/team_onboarding.rs` role 强制与请求结构亲读）；`git diff --stat 84aaefca master` 契约文件零漂移验证。
- 门禁日志：eslint/vue-tsc/vitest（269/1895 摘要行）/build/check:i18n 均为评审会话在 `wt-ai-pm-fe-152` 的直接执行输出；G3 反向验证（红→恢复→绿）全程在该 worktree 内完成并已复原（`git status` 干净）。
