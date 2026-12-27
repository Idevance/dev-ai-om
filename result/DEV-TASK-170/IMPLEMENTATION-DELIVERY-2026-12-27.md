# DEV-TASK-170 — React Authentication 实施交付报告

日期：2026-12-27
状态：`IMPLEMENTATION_DELIVERED — PENDING CODE ACCEPTANCE`
授权：Owner 2026-12-27 直接实施授权（停止设计评审轮次，按当前后端能力直接实现；不再启动 Round 4 V4.1）
执行：dev-ai-om 会话（实施工程师角色），前端仓库 `Idevance/frontend`

## 1. 实施分支与 HEAD

- 分支：`feat/dev-task-170-auth`（已推送 origin，SSH）
- HEAD：`e13b43c`（完整 SHA 以 `git rev-parse` 为准：见仓库）
- 基线：`origin/feat/dev-task-167-app-shell-release-candidate` @ `68ee9f13`（App Shell PR #7，open）——本分支叠加其上，PR base 应设为该分支。
- PR：**未创建** —— gh PAT 对 `Idevance/frontend` 无 `pull_requests: write`（GraphQL: repository.defaultBranchRef not accessible，与 ai-pm-frontend/window-runner/linux-runner/congition 同类限制）。请 Owner 手动创建：base `feat/dev-task-167-app-shell-release-candidate` ← compare `feat/dev-task-170-auth`（PR 正文草稿已随交付消息给出）。合并不在本任务授权内。

## 2. 主要实现文件

```
src/auth/
  contracts/types.ts        wire 类型（LoginResponse/UserResponse/UserInfo/ApiErrorBody）
  contracts/errors.ts       ApiError 分类（invalid_credentials/refresh_rejected/unauthenticated/…；ambiguous 标志）
  contracts/parse.ts        严格运行时校验（refresh 必须轮换；expires_in 整数 1..3600；token_type==="Bearer"）
  api/httpClient.ts         /gw 基址、credentials:"omit"、15s AbortController 超时、三种错误体归一、零重试
  api/iamApi.ts             login/refresh/logout/changePassword/getMe/updateMe/forgot/reset 端点适配
  session/tokenStore.ts     内存闭包凭据 store（无任何持久化适配器）
  session/sessionMachine.ts 纯状态机（anonymous/authenticating/authenticated/reauth_required/signing_out/unavailable；epoch）
  session/logoutTransaction.ts V0.6 §5 结构化登出结果 + 私有快照事务（handoff 支持）
  session/sessionService.ts 单飞刷新协议/不确定处理/best-effort logout/广播接线/profile 与改密编排
  session/broadcast.ts      BroadcastChannel 非密 session-ended（降级安全）
  session/noticeCopy.ts     诚实的会话文案（不宣称全设备失效）
  state/AuthContext.tsx     AuthProvider（useSyncExternalStore）+ useAuth；context 不含 token
  routes/RequireAuth.tsx    保护门（signing_out 隐藏受保护 UI；unavailable 重试屏）
  routes/RequireAnonymous.tsx / redirect.ts   登录门 + 同源回跳校验（开放重定向防护）
  pages/LoginPage.tsx / ForgotPasswordPage.tsx / ResetPasswordPage.tsx
  recoveryFlag.ts           VITE_AUTH_RECOVERY_ENABLED（默认 false）
  index.ts                  公共 barrel（仅组件/hooks/类型；不导出 token）
src/features/account/       AccountMenu / ProfileSummary / ProfileEditForm / ChangePasswordForm
src/auth/noStorage.test.ts  源码级存储禁令扫描
src/test/authTestHarness.tsx 测试装置（假 API + 预认证服务）
src/app/router.tsx / main.tsx / AppShell.tsx / pages/SettingsPage.tsx   接线（Shell 仅替换账户存根）
```

## 3. API 契约核对结果（以 infra 源码为准 @ e60c2012）

| 端点（经网关） | 方法 | 鉴权 | 成功 | 失败实测形状 |
|---|---|---|---|---|
| `/v1/iam/auth/login` | POST | public | 200 `LoginResponse{access_token,refresh_token,token_type:"Bearer",expires_in,user}` | 401 **纯文本** `invalid credentials`（禁用/过期密码同样归此） |
| `/v1/iam/auth/refresh` | POST | public | 200 `LoginResponse`（**含轮换后的新 refresh_token 与 user**） | 401 纯文本 `token expired`；**重放/并发消费 → 撤销该用户全部 refresh 行 + 401**（auth_svc.rs 已核实） |
| `/v1/iam/auth/logout` | POST | Bearer | 204 | 401 空体（Principal 提取器）；500 纯文本；**撤销该用户全部 refresh 行**；当前 jti Redis 拉黑为 best-effort |
| `/v1/iam/auth/password` | POST/PUT | Bearer | 200 空体 | 400 纯文本 `invalid request`；401 纯文本 `invalid credentials`（旧口令错）；成功**撤销全部 refresh 行 + perm_epoch** |
| `/v1/iam/users/me` | GET | Bearer | 200 `UserResponse`（无 roles/permissions） | 401 空体；404 AppError JSON `{code,message,request_id?}` |
| `/v1/iam/users/me` | PUT | Bearer | 200 `UserResponse` | 同上；**merge 语义**：缺省字段保留旧值，无 NULL 清除路径（user_svc.rs `or(existing)`） |
| `/v1/iam/auth/forgot-password` | POST | public | 204（已知/未知地址均 204，防枚举） | 400/500/502 AppError JSON（邮件未配置/投递失败） |
| `/v1/iam/auth/reset-password` | POST | public | 204 | 400 `{code:"IAM_AUTH_1009"}` 无效/过期票据 或 `{code:"IAM_SYS_9005"}` 校验 |

网关路由表核实：login/register/refresh/setup-status/forgot/reset/invitations 为 `public=true`，其余 `/v1/iam/auth/*` 需 JWT。iam-service 内部无 `/v1` 前缀，由网关改写 `/v1/iam/... → /iam/...`。

**Vue 参考实现中的一处过时注释已被纠正**：`ai-pm-frontend/src/api/base/session.ts` 注释称「iam 登录链路不轮换 refresh token」，与当前 infra 源码（单次轮换 + 重放撤销）不符。本实施按 infra 现状实现（强制轮换校验），这也是任务简报明确要求的。

## 4. 测试结果与执行命令

环境：Windows（Git Bash）、Node 24.16.0（仓库 `.node-version`=22.12.0 本机未装，engines 允许 `>=24`；CI Node 22 由 workflow 覆盖）、`npm ci --ignore-scripts`。

| 门 | 命令 | 结果 |
|---|---|---|
| Unit/Component | `npm run test`（vitest run） | **151/151 通过，15 文件** |
| Type Check | `npm run typecheck`（tsc -b） | 0 错误 |
| Lint | `npm run lint`（biome lint .） | 0 错误 0 警告（biome.json 增加 `!dist` 忽略） |
| Build | `npm run build`（tsc -b && vite build） | 成功（137 模块；dist 323.72 kB JS / 18.83 kB CSS） |

覆盖范围（对应任务简报 §六）：登录成功/失败（401/429/网络/超时文案映射）；token 过期（主动刷新定时器 + 401 唤醒）；刷新成功/拒绝（终态、无重试）/不确定（fail-closed + best-effort logout，旧 token 拉黑方向）；**刷新×登出并发**（epoch 隔离 + 私有移交，断言不安装/不落盘/结果仍 204）；登出后状态清理（store null、shell 卸载、广播、login 页通知）；页面刷新会话行为（内存基线 → 匿名）；受保护路由（深链保留目标）；未认证访问（重定向 `/login`）；资料读取/更新（PUT 反映到菜单与资料区）；修改密码（成功结束会话/旧口令错保留会话/客户端校验）；忘记+重置（默认关闭：零请求、中性文案、URL token 剥离）；API 错误与网络异常；开放重定向防护（URL/`//`/反斜杠/编码/控制字符/保留前缀矩阵）；**不落盘 Web Storage**（源码扫描 + 运行时断言 localStorage/sessionStorage 为空）。

## 5. 尚未解决的问题与后端依赖

1. **PR 创建**：需 Owner 手动（gh PAT 权限缺失）。
2. **会话恢复**（B-01/B-03/G-01/02/03）：后端无 Cookie Refresh/幂等/grace，前端只能内存基线——刷新页面即要求重新登录。属后端任务范围。
3. **刷新不确定性自动恢复**（G-04/05/07）：无服务端 fencing/refresh 认证登出/区分错误码，客户端只能 fail-closed。
4. **Forgot/Reset 上线**（B-04/OD-AUTH-05）：后端防枚举一致性（邮件未配置→500、投递失败→502、时序差）与 SMTP 部署未闭环；页面已实现但构建旗标默认关闭。
5. **网关 401 形状**：无 WWW-Authenticate/challenge 区分，过期与无效不可辨 → 统一会话结束处理（如实降级）。
6. **UI 文案语言**：Shell 既有文案为英文，本实现沿用英文（计划 WP-08 中文文案未采用）；如 Owner 要求中文可在验收时调整。

## 6. 已知安全限制（诚实声明）

- Token 仅存内存 ⇒ 刷新/新标签页必然重新登录；这是当前后端能力下的**最小安全实现**，不是生产级会话体验承诺。
- Logout 204 仅证明 refresh 凭证行撤销：当前设备已签发 Access JWT 可能存活至自然过期（Redis 拉黑 best-effort）；**其他设备**的既有 Access JWT 不受影响。UI 文案与结构化结果均如实披露。
- Refresh 不确定（超时/网络/5xx）时客户端丢弃会话并尽力 logout（只能缩小服务端存活凭证集）；成功后新 refresh token 被客户端弃用、可能短期孤儿存活（登出未确认时 UI 明示该风险）。
- 修改密码成功后当前 Access JWT 仍有效至自然过期（后端不拉黑 jti）。
- 登出/不确定刷新会**用户级**撤销全部 refresh 行（后端行为如此）——多设备场景下会在其他设备触发下次刷新失败；这是后端语义，前端如实呈现。
- 无 CSP 后端头部验证（WP-12 staging 环节未执行——无授权的 staging 环境）；前端代码无 inline script/eval/dangerouslySetInnerHTML。

## 7. PR 链接

未创建（权限缺失）。compare 视图：
`https://github.com/Idevance/frontend/compare/feat/dev-task-167-app-shell-release-candidate...feat/dev-task-170-auth`

## 8. 与 Vue 实现（ai-pm-frontend）的行为差异

| 维度 | Vue（参考） | React（本实施） |
|---|---|---|
| Token 存储 | localStorage（prism_* 四键） | 仅内存；刷新即重新登录 |
| 刷新轮换 | 注释称不轮换（已过时）；代码 `result.refresh_token ?? refreshToken` 兼容轮换 | 强制轮换校验；不轮换视为协议错误 |
| 刷新失败 | 网络失败静默返回 undefined，仅通知登出 | 明确区分 rejected（终态）/uncertain（fail-closed + best-effort logout + 专属文案）；永不盲重试 |
| 刷新×登出并发 | 无 epoch/事务机制 | epoch 隔离 + LogoutTransaction 私有移交 |
| 登出语义 | 清 localStorage，UI 无结构化结果 | 结构化结果（204/未确认/orphan 风险）+ 诚实文案 |
| 跨标签页 | 共享 localStorage（双标签共用会话） | 各标签独立会话；仅非密 session-ended 广播 |
| 会话恢复 | 刷新页面保持登录（localStorage） | 不恢复（安全基线） |
| 401 处理 | 全局拦截 + 单飞刷新 + 白名单 | 同语义但白名单收窄为端点适配层内建；unsafe 方法（PUT）不自动重放 |
| 邀请接受/Setup | 已实现 | 未实现（超出本任务范围，Owner 简报未列） |

## 附：来源修订记录

- `Idevance/frontend` 基线：`origin/feat/dev-task-167-app-shell-release-candidate` @ `68ee9f13`
- `Idevance/infra` 契约源码：本地 checkout @ `e60c2012a80011b8d422ab96e1eebd3b7d9a27d1`（含 routes/dto/service/libs 与网关路由表）
- `Idevance/ai-pm-frontend` 行为参考：本地 checkout @ `491f8e3c`（src/api/auth.ts、src/api/base/{session,token-storage}.ts、src/router/session-guard.ts）
- 设计约束参考：DEV-TASK-170 计划 V1.4 / 设计 V0.6 §4–§8 / 登记册 V1.4（分支 `docs/dev-task-170-auth-session-r4-v41` 工作区，未合并 main；其治理门禁状态由该分支文档自身标注，本实施按 Owner 直接授权执行）

## 附：真实后端冒烟测试（2026-12-27，10.1.1.20 测试环境）

实施分支追加 `f62e786`（vite dev 同源 `/gw` 代理 → `http://10.1.1.20:8092`，仅 dev 生效；四门重跑仍全绿）。

| 验证项 | 结果 |
|---|---|
| 匿名访问 `/` | ✅ 重定向 `/login` |
| 登录页渲染/autoComplete/忘记口令中性脚注 | ✅（恢复旗标默认关闭） |
| 错误口令（真实 IAM） | ✅ 401 → 诚实文案「Incorrect username or password…」，留在表单，不自动重试 |
| 前端传输链（vite `/gw` 代理 → 网关 → iam → PG） | ✅ 与 curl 直连行为逐字节一致 |
| 匿名深链 `/resources` | ✅ → `/login?redirect=%2Fresources`（目标保留） |
| 真实登录 | ⛔ 被后端拒绝 |

**真实登录被拒的根因定位（服务端证据）**：Owner 提供的口令经 curl 直连与前端代理均 401；iam 库 `iam_login_logs` 全部记为 `bad_password`（用户存在、id `a1sRK9ZectDGaM26q7F4I` 匹配、tenant 1/default active、最近成功登录 2026-12-26）。即：账号、租户、传输链全部正确，**口令值与存储哈希不匹配**（疑似再次轮换或聊天传输变形）。成功登录后的 profile/登出/会话路径待 Owner 确认现行口令后补测；等价路径已由 151 项单测/组件测试覆盖。

## 附：R1 定向安全修复（2026-12-27）

**状态：`R1 REMEDIATED — PENDING RE-REVIEW`**

- 修复前 HEAD：`f62e786`（= e13b43c + dev 代理提交）；期间 Owner 直推 `9b9b34b`（frontend AGENTS.md）。
- 修复后 HEAD：`7419a4a`（rebase 到 9b9b34b 之上，已推送）。
- 变更：`src/auth/session/{sessionMachine,sessionService}.ts` + 两个测试文件，+391/−18。
- 修复内容（四处不一致窗口）：
  1. 登录失败 × token store：`LOGIN_START` 同步清 store、失败再清；`requireCredentials` 拒绝在非 authenticated 状态发放凭据 → `unavailable` 重登录失败后机器=anonymous 且 store=空。
  2. 登录允许状态矩阵：仅 anonymous / reauth_required / unavailable 可发起；authenticating / authenticated / signing_out 一律忽略或抛专用错误（SignInInProgressError / SignInBlockedError / SessionEndedError）。
  3. 登录×登出竞态：登录结果在机器已离开 authenticating 时整体丢弃（永不安装），并对刚铸造的服务端凭证补一次 best-effort、仅撤销方向的 logout。
  4. 失败副作用 epoch 归属：`fetchProfile`/`updateProfile`/`changePassword`/`performRefresh` 的终态 endSession 与不确定路径 best-effort logout 均绑定发起时的 epoch —— 延迟返回的旧刷新既不能终止新会话，也不能用旧 token 撤销新会话凭证。
- 测试：新增 8 项（机器 LOGIN_START 矩阵 + 7 项服务层场景），全量 **159/159（15 文件）**；lint 0/0、tsc -b 干净、build 成功。
- 契约与安全基线未动：无任何存储 API/Cookie/跨 tab 共享；IAM API 形状不变。

## 附：R1.1 复审整改（2026-12-27，响应 R1 NOT ACCEPTED）

- **复审发现成立**：R1 修复的成功路径有 epoch 归属校验，但 catch 中的失败清理（store.clear + LOGIN_FAILURE）无条件执行。旧登录 A 迟到失败时：(a) 若新登录 B 在飞，LOGIN_FAILURE 把 B 的 authenticating 打回 anonymous，B 随后被误判 stale 丢弃；(b) 若 B 已成功，store.clear 清掉 B 凭据却留下 authenticated 空壳会话。
- **修复**（frontend `4962b2f`）：失败清理与成功路径同样绑定 epoch 归属——仅当机器 epoch 未变且仍处 authenticating（即本登录仍拥有流程）时才执行 store.clear + LOGIN_FAILURE；否则零副作用（既不清 store 也不动机器状态）。
- **测试 +3 并做了失效性反跑验证**：三项新测试对修复前实现（7419a4a）全部失败、对修复后实现全部通过——A 迟到失败×B 在飞（B 存活并完成）/ A 迟到失败×B 已成功（会话、凭据、profile 读取完好）/ A 迟到**成功**×B 已成功（结果丢弃不安装 + best-effort 撤销 A 新铸凭证）。
- **四门**：vitest **162/162**（15 文件 = 151 原始 + 8 R1 + 3 R1.1）、biome 0/0、tsc -b 干净、build 成功。
- **HEAD 链**：e13b43c（实施）→ f62e786（dev 代理）→ 9b9b34b（Owner 直推 AGENTS.md）→ 7419a4a（R1）→ **4962b2f（R1.1，已推送）**。

### 变更清单澄清（响应复审两项记录疑问）

1. **`vite.config.ts`（f62e786，在 R1 报告基线 e13b43c 之后、R1 之前追加）**：dev-server-only 的同源 `/gw` 代理（→ `http://10.1.1.20:8092`，Owner 声明的 TEST 环境网关），用途是让本地 dev server 能直连真实 IAM 做冒烟测试（复现生产 nginx 拓扑，避免 CORS 改造）；对 build/CI 零影响。**不属 R1 修复内容**——它先于 R1 提交进入分支，GitHub compare 因此将其计入。是否保留在共享分支属 Owner 决定：保留理由是任何开发者可用同一拓扑连真实后端；如要求移除或改为环境变量门控，可在验收时提出，我另行提交。
2. **`AGENTS.md`（9b9b34b）**：Owner 本人在 R1 期间直推该分支的提交（author leo.lu），非本任务变更，compare 范围将其计入而已。

当前状态：`R1.1 REMEDIATED — PENDING RE-REVIEW`。

## 附：真实登录链路贯通（2026-12-27 13:5x，Owner 指令「你来操作」）

- **解锁方式**：admin 旧口令不可恢复（12-20 轮换值与聊天传入值均不匹配，DB updated_at/last_login_at 同微秒证明 12-26 后未改密）。按 infra `iam_reset_password` CLI 的语义手工等价执行（argon2id PHC m=19456 + UPDATE + 撤销全部 refresh row），新口令已交接 Owner（8524efdac8b1a2f85f8451e8，登录 curl 200）。
- **浏览器实测全链路 PASS**（vite dev /gw 代理 → 10.1.1.20 alpha）：登录 200 → Overview 渲染 + AccountMenu 显示真实账号（admin/tenant_admin）→ Settings 拉取真实 profile（GET /v1/iam/users/me 200：email、status active、last sign-in、47 项权限 chips）→ Sign out → 受保护 UI 即时隐藏 → /login 显示 204 结构化通知（「服务器已撤销 refresh 凭证；已签发 access token 不保证立即失效」）。
- **发现 infra 缺陷 A（CLI 在 PG 部署损坏）**：`services/iam-service/src/bin/reset-password.rs` 按 `(String,String)` 解码 `(id, tenant_id)`，而 tenant_id 列为 BIGINT → 直接解码失败，CLI 在 Postgres 部署完全不可用。未修改 infra，仅报告。
- **发现 infra 缺陷 B（部署级，Vue/React 同时受影响）**：本部署 token-service 签发的登录 JWT **不含 `iat`**；网关 `middleware/mod.rs:117` `claims["iat"].as_i64().unwrap_or(0)` + `perm_epoch::is_revoked(epoch, iat)` → 只要该用户存在 perm_epoch 条目（任意权限变更盖章，15 分钟 TTL），**所有业务端点 401 "permissions changed, re-authenticate"**，刚重新登录也一样。实测：登录 200 → users/me 401 → 客户端 refresh 200 → 重放仍 401。清除该 Redis 标记后同一 token 立即 200。修复属 infra（token-service 补 iat 或网关改缺失语义），已报告不代改。
- **前端小修 @ `162aa6d`**：按 WP-05.9（最多一次重放；第二次 401 即终态）——refresh 成功后重放仍 401 时端ownership 本会话（epoch 绑定）并抛 SessionEndedError，不再停留半认证态。+1 测试，全量 **163/163**，四门绿。已推送 feat/dev-task-170-auth。
- **分支状态**：共享 checkout 已被并行会话切至 `feat/dev-task-175-button-system`（基于 7419a4a，不含 R1.1+）；本任务后续工作经 worktree 在 `feat/dev-task-170-auth` 上进行，现 HEAD `162aa6d`。合并时需与 175 的按钮迁移协调（auth 页面使用原生 button class，AGENTS.md 新规要求共享 Button——届时一并整改）。

## 附：infra 两缺陷修复已交付（2026-12-27，Owner 指令「infra 一起 fix」）

- **PR**：[Idevance/infra#97](https://github.com/Idevance/infra/pull/97)（`fix/auth-jwt-iat-and-reset-cli-pg`，基于 main @ 2f5057a6 = 部署镜像同源提交；单 commit，含 spec 文档；合并归 Owner）
- **缺陷 1（P1）修复**：`token-service/src/issuer.rs` 四个签发方法统一补 `issued_at`（`iat`）——网关 perm_epoch 检查不再把缺失 iat 当 0 拒绝；新增回归测试 `every_issuance_path_stamps_iat`（四路径验签断言）；`routes/refresh.rs` 过时注释更新（代码 `exp - now` 不变）。兼容：旧无 iat token 在剩余 TTL 内仍可能 401（≤15 分钟自然过渡）；旧网关不受影响。
- **缺陷 2（P2）修复**：`iam-service/src/bin/reset-password.rs` 解码元组 `(String,String)` → `(String,i64)`，CLI 在 PG 部署恢复可用。
- **验证**：`cargo test -p token_service --lib` 127 passed；`cargo check -p iam_service --bins` 通过；rustfmt --check（改动文件）干净；clippy -p token_service -D warnings 干净；仓库门禁脚本（service-standard/spec/contracts/db-naming/openapi drift）全过。
- **生效条件**：Owner 合并 #97 并重新部署 token-service 镜像；此后改密/权限变更 → 重新登录 → 业务端点立即可用，不再有 15 分钟窗口。

## 附：frontend 转入 main 直接开发（2026-12-27，Owner 指令）

- Owner 已在 GitHub 将三分支合入 main：App Shell（537e4e5）+ 认证至 R1.1（9a87b18）+ 按钮系统 DEV-TASK-175（da43974，PR #9 squash）。
- 本会话补合并 `162aa6d`（replay-401 fail-closed，Owner 合并时未包含的最新 auth 修复）→ **main @ `5035a7d`**，已推送。
- **合并态四门全绿**：vitest **186/186（18 文件，auth 162 + button 24）**、biome 0/0、tsc -b 干净、build 成功。
- **main 态浏览器冒烟 PASS**：admin 登录 → Overview/AccountMenu → Settings 真实 profile（users/me 200，status active，last sign-in = 本次登录）→ 截图留证。中途排障：按钮分支曾删除 `vite.config.ts` 导致运行中的 dev server 丢失 `/gw` 代理（404），重启恢复（僵尸 vite 进程 61072/17488 已 taskkill）。
- **开发模式变更（Owner 指令）**：frontend 自此全部直接在 main 开发，不再开功能分支；checkout 已切至 main。待办遗留：auth 页面按钮按新 AGENTS.md 规范迁移到共享 Button（后续任务）；旧功能分支（167-shell/170-auth/175-button）已全部被 main 包含或 squash 覆盖，清理归 Owner。

## 附：账户入口迁至左上角下拉（2026-12-27，frontend main @ `e2eeb3c`）

- Owner 指令：用户 setting 放到左上角、下拉菜单；且 frontend 自此全部直接在 main 提交（本改动即直接提交 main）。
- `AccountMenu` 重写为顶栏最左下拉：触发器 = 头像+昵称+箭头（aria-haspopup/expanded），面板含账号标识 + Settings + Sign out；Escape/外点/导航/登出均关闭。按钮遵循 main 新规走共享 `Button`（bare 变体，复合控件自持皮肤）。
- `AppShell`：侧栏底部账户入口移除（保留 Settings 导航链接）。
- 测试 +4（下拉开合/Escape/外点/Settings 导航/匿名不渲染）+ 2 处 sign-out 测试适配（先开下拉、按 menuitem 角色查询）。全量 **190/190（19 文件）**，四门绿。
- 浏览器实测（真实 IAM）：登录 → 左上下拉展开（截图留证）→ Settings → Sign out 全通。
