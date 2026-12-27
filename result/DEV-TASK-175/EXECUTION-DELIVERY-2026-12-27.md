# DEV-TASK-175 — 实施交付报告（执行体原文）

> **来源：** DEV-TASK-175 执行智能体（由 Project Control Session 于 2026-12-27 按 Owner「go」授权派发）。
> **执行基线：** Idevance/frontend `feat/dev-task-170-auth` @ `7419a4ac75dd0164335542a89e50f7f7e7c5d6c7`；**最终 HEAD：`abe2be1b520c78aa0a83fb19f5c8bb7bcf3d98d1`**（origin/feat/dev-task-175-button-system，已推送）。
> **验证状态：** 执行体自报 **PASS**；控制会话独立复核通过（见 [COORDINATOR-VERIFICATION-2026-12-27.md](COORDINATOR-VERIFICATION-2026-12-27.md)）。**待 Owner 验收；验收前不得视为任务完成。**

---

## 1. Task ID 与结果

**DEV-TASK-175 — React 前端统一 Button / IconButton 公共组件实施。结果：PASS**（全部 10 项验收判据均有可核查证据；实施、验证、文档均在授权范围内完成）。

## 2. 仓库、分支、基线与最终状态

- 仓库：`https://github.com/Idevance/frontend`（本地 `D:/projects/frontend`，SSH remote）
- 固定基线：`feat/dev-task-170-auth` @ `7419a4ac75dd0164335542a89e50f7f7e7c5d6c7`（checkout 自 origin/feat/dev-task-175-button-system，该分支建分支时恰好停在基线、0 提交）
- **最终 HEAD：`abe2be1b520c78aa0a83fb19f5c8bb7bcf3d98d1`**（= origin/feat/dev-task-175-button-system，已推送 `7419a4a..abe2be1`，无 force）
- 工作区：干净（`git status --porcelain` 空）
- 提交链（4 个，conventional commits）：
  1. `75f6aa7` feat(ui): add shared Button and IconButton primitives
  2. `f0d25f2` feat(ui): migrate all production buttons to shared components
  3. `e282643` test(ui): add goal-chat composer migration regression
  4. `abe2be1` docs: mandate shared Button/IconButton usage in AGENTS.md

**Pinned blob 核验**（`git rev-parse HEAD:<path>`，8/8 全部与派发提示词一致）：AGENTS.md `9c1e333a` ✓、phase-1-decisions.md `02985cbc` ✓、styles.css `352b196a` ✓、AppShell.tsx `77a50b54` ✓、router.tsx `886f3cdd` ✓、LoginPage.tsx `c3549d37` ✓、RequireAuth.tsx `86021ec4` ✓、package.json `61c8721d` ✓。

**dev-ai-om 上下文读取**（`git fetch origin` 后 `origin/main` @ `50a449d0e041bb3115e9c006e4b44b9692524c14`，以 `git show origin/main:<path>` 实际读取）：DEV-TASK-165（In Progress，仅设计权威）、result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md（设计候选，未见 Button 专属已接受裁决）、DEV-TASK-167（有边界决策：CSS Custom Properties、不过早锁定组件库）、DEV-TASK-169（In Review，OD-01…04 已裁决但架构候选未经 Owner 接受）、result/DEV-TASK-170/IMPLEMENTATION-DELIVERY-2026-12-27.md（认证已交付待验收；含同类 PAT PR 限制先例）、DEV-TASK-175 任务定义。**Issue #67 实读状态：OPEN**（标题/范围与派发一致）。

## 3. PR URL 与状态

**未创建成功。** 按派发提示词尝试了一次：`gh pr create --repo Idevance/frontend --draft --base feat/dev-task-170-auth --head feat/dev-task-175-button-system`，失败于 `GraphQL: Resource not accessible by personal access token (repository.defaultBranchRef)` —— 与 DEV-TASK-170 交付报告记录的同类 PAT 限制（对 Idevance 系仓库无 `pull_requests: write`）一致。分支已推送；PR 正文草稿已存档为 [PR-BODY-DRAFT.md](PR-BODY-DRAFT.md)，请协调会话/Owner 手动创建（base `feat/dev-task-170-auth` ← head `feat/dev-task-175-button-system`）。

## 4. 改动文件清单与 diff 摘要

23 files changed, 539 insertions(+), 82 deletions(-)，严格限定于授权文件：

**新增（6）**：`src/components/Button.tsx`、`src/components/IconButton.tsx`、`src/components/index.ts`（稳定公共导出）、`src/components/Button.test.tsx`、`src/components/IconButton.test.tsx`、`src/pages/GoalChatPage.test.tsx`。

**修改（17）**：`AGENTS.md`（+13 行强制规则）、`src/styles.css`（+tokens/共享皮肤，−局部按钮皮肤）、迁移 15 个生产 TSX（AppShell.tsx、ContextPanel.tsx、ChatHistoryList.tsx、ScopeChooserForm.tsx、ActiveChatView.tsx、AccountMenu.tsx、ProfileEditForm.tsx、ChangePasswordForm.tsx、AiChatPage.tsx、GoalChatPage.tsx、SettingsPage.tsx、LoginPage.tsx、ForgotPasswordPage.tsx、ResetPasswordPage.tsx、RequireAuth.tsx）。

**未触碰**：package.json/package-lock.json、全部 auth/session/API/路由/权限逻辑文件、.github、tsconfig、vite.config、index.html、父分支、任何其他仓库。

## 5. Button / IconButton 契约摘要

- **Button**（`ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement>` + ref 转发，React 19 ref-as-prop）：
  - `variant: "primary" | "secondary" | "bare"`（**必填**，强类型；bare 仅为复合控件保留：region toggle / ARIA tabs / history item）
  - `type` 默认安全值 `"button"`（覆盖原生隐式 submit 默认；显式 `type="submit"` 透传并真实提交表单——有测试）
  - `fullWidth`（承接原 `.auth-submit width:100%`）
  - `loading`：`disabled` + `aria-busy="true"` + 阻止激活/表单提交，children（可访问名称）保持渲染
  - 原生属性/事件全量透传（aria-expanded/aria-controls/aria-pressed/role/tabIndex/onKeyDown/ref 均实测可用）
- **IconButton**：类型级强制可访问名称 —— `Omit<…, "aria-label"|"aria-labelledby"> & ({ "aria-label": string } | { "aria-labelledby": string })`，无名称不得编译（`@ts-expect-error` 类型测试 + tsc 双重验证）；children 包裹在 `aria-hidden` span 内，装饰性图标不重复读屏；键盘/focus 保持原生 `<button>`。
- **样式**：窄范围 tokens `--button-*`（15 个）+ `--icon-button-*`（5 个），值 1:1 源自既有规则；`.app-button(--primary/--secondary/--full-width)` 与 `.app-icon-button` 皮肤由共享组件持有；无新色板/圆角/字号决策。

## 6. 已迁移控件完整清单（19 处原生 button → 0 残留）

| 用法（文件） | 迁移后 |
|---|---|
| Shell region toggles（AppShell，aria-expanded/controls/title） | `Button variant="bare"` |
| Context Panel ARIA tabs（ContextPanel，role/aria-selected/roving tabIndex/ref/键盘） | `Button variant="bare"` |
| AI Chat history items（ChatHistoryList，aria-pressed/is-active） | `Button variant="bare"` |
| Sign out（AccountMenu） | `Button variant="secondary"` |
| Settings 导航（AccountMenu，原为 Link） | **保持 `<Link>`**（语义化导航，仅换用共享视觉 class `app-button app-button--secondary`） |
| Start AI Chat 预览禁用 + 表单 submit（ScopeChooserForm ×2） | `Button primary`（disabled / type="submit"） |
| 发送预览 ↑（ActiveChatView、GoalChatPage） | `IconButton aria-label="Send message unavailable" disabled` |
| New AI Chat（ActiveChatView） | `Button secondary` |
| Open AI Chat panel / Start a new AI Chat ×2（AiChatPage） | `Button primary ×2 / secondary ×1` |
| Retry（SettingsPage） | `Button secondary` |
| Retry（RequireAuth unavailable 屏） | `Button primary` |
| Sign in / Send reset link / Set password（三个 auth 页） | `Button primary type="submit" fullWidth loading={submitting}` |
| Save profile / Change password（两个 account 表单） | `Button secondary type="submit" loading={submitting}` |

**残留原生 button 例外：无。** 生产代码中原生 `<button>` 仅存在于 `src/components/Button.tsx` 与 `src/components/IconButton.tsx` 实现内部（grep 验证）。无需记录例外。

## 7. 基线与最终门禁（执行体本机实测，非引用他人声明）

环境：Node **24.16.0** / npm 11.13.0（无 Node 22，见偏差 1）。工作目录 `D:/projects/frontend`。

| 命令 | 基线 7419a4ac | 最终 HEAD abe2be1 |
|---|---|---|
| `npm ci --ignore-scripts` | exit 0 | —（不改依赖，未重复） |
| `npm run lint`（biome） | exit 0，78 files 无告警 | exit 0，**84 files** 无告警 |
| `npm run typecheck`（tsc -b --pretty） | exit 0 | exit 0 |
| `npm run test`（vitest run） | exit 0，15 files / **159 passed**（本机自测，未引用 DEV-TASK-170 报告） | exit 0，18 files / **182 passed**（159 既有全部原样通过 = 迁移回归 + 23 新增） |
| `npm run build`（tsc -b && vite build） | exit 0 | exit 0（137 modules，93ms） |

## 8. 可访问性与状态覆盖（均有测试）

- 变体渲染与 class 合并（primary/secondary/bare/fullWidth/自定义 class）：5 测试
- 安全 type 默认 + 显式 submit 真实提交表单 + loading 阻止 submit：3 测试
- disabled 阻止点击；loading = disabled + `aria-busy="true"` + 名称保留 + 阻止重复激活；非 loading 时无 aria-busy：4 测试
- 原生契约（aria-expanded/controls 透传、ref 转发、原生 focus）：3 测试
- IconButton：aria-label 名称、aria-labelledby 替代、图标 `aria-hidden` 不重复读屏、类型级名称强制、disabled 阻止、默认 type、class 合并、ref/focus：8 测试
- 页面迁移回归（GoalChatPage 发送控件）：1 测试
- 既有 159 测试（region toggles、tabs 键盘、scope 流程、"Signing in…" 禁用态等）零改动通过。

## 9. 逐判据证据映射

| ID | 判据 | 证据 |
|---|---|---|
| AC-175-01 | 强类型公共组件 + 稳定导出 | `src/components/Button.tsx`/`IconButton.tsx`（prop 类型见第 5 节）；导出入口 `src/components/index.ts`；commit `75f6aa7` |
| AC-175-02 | 视觉默认值派生自既有 CSS | tokens 1:1 映射：`--button-min-height:36px`←`.primary-button{min-height:36px}`、`--button-primary-bg:#465f9c`←`.primary-button{background:#465f9c}`、`--button-primary-disabled-*`←`.primary-button:disabled`、`--button-secondary-border:var(--line-strong)`←`.secondary-button`、`--button-secondary-hover-border:#b9c4d8`←hover、`--icon-button-*`←`.composer-preview button`（styles.css diff @ `f0d25f2`，基线 blob 352b196a 对比可查） |
| AC-175-03 | 变体/尺寸 + 安全 type 语义 | 3 变体全部有组件测试（Button.test.tsx describe "variants"）；无尺寸变体——所有现行 action 按钮同一尺寸（36px），按"不为无需求堆叠 variant"未新增；type 默认/submit 测试 2 个 |
| AC-175-04 | disabled/loading 语义 | 4 测试（disabled 阻止、loading aria-busy+阻止+名称保留、非 loading 无 aria-busy、loading 阻止 submit） |
| AC-175-05 | IconButton 可访问名称 + 原生键盘/focus | 8 测试 + tsc 类型强制（无名称编译失败）+ 原生 `<button>` 元素保证键盘行为 |
| AC-175-06 | 全部生产按钮迁移 | 第 6 节清单 + grep 证据（`<button` 仅在 components/ 两文件；`primary-button|secondary-button` 仅剩注释引用） |
| AC-175-07 | AGENTS.md 阻止本地换肤 | AGENTS.md 新节 "Shared Button and IconButton (mandatory)" 6 条规则；最终文件 blob 可在 commit `abe2be1` 查验 |
| AC-175-08 | 门禁通过 | 第 7 节表格（命令/退出码/计数/版本） |
| AC-175-09 | 无无关行为变更 | diff --stat：23 文件全部在授权清单内；auth/session/API/路由逻辑文件零改动；159 既有测试零改动通过 |
| AC-175-10 | 报告完整 | 本报告（含分支/HEAD/PR 状态/矩阵/风险） |

## 10. 偏差、残余风险与后续建议

**偏差（均已如实处理）**：
1. **Node 24.16.0 而非 22**：`package.json engines` 为 `^22.12.0 || >=24.0.0`，合规；全部门禁在 24 下绿。
2. **nvm shim 间歇失效**（新 shell 报 "Node.js v22.12.0 is not installed"）：改为每条命令显式将 `nvm/installs/v24.16.0` 前置 PATH——同一 24.16.0 安装，未切换全局版本。
3. **PR 创建被 PAT 阻止**（精确错误见第 3 节）；分支已推送，PR 正文草稿已备好。
4. **父分支已前进**：`feat/dev-task-170-auth` 现为 `4962b2f`（"fix(auth): R1.1 — bind sign-in failure cleanup to epoch ownership"，`7419a4ac` 是其祖先）。严格按派发基于 `7419a4ac` 工作，未 rebase/merge；合并顺序（先 PR#170 再本 PR，或反之）由协调会话决定。
5. **loading 语义升级**：5 个 submit 按钮 `disabled={submitting}` → `loading={submitting}`，新增 `aria-busy`；交互行为不变（提交中仍禁用+阻止重复提交，处理器内既有 guard 未动），这是任务第 5 条明确要求的状态暴露，非行为变更。
6. **组件 API 取舍**：`variant` 设为必填（强类型显式声明）；未添加臆测性 size/leading/trailing-icon props（无真实用例）——AC-175-03 中"尺寸"按"仅在有真实用例时提供"执行并在此披露。

**残余风险**：
- `bare` 变体允许复合控件自带 class（region-toggle/context-tab/history-item 视觉仍为 widget 专属 CSS）——这是为保留行为与布局的最小迁移方案；AGENTS.md 规则 6 已限定其用途，防滥用约束落在文档层。
- IconButton 的启用态视觉（cursor:pointer）当前无任何 UI 实例（两处用法均为禁用预览），属未验证设计面。
- AccountMenu 的 Settings `<Link>` 消费共享视觉 class：皮肤变更会随之联动（这正是单一入口的意图），但它是本仓库唯一"按钮外观的锚点"。
- 若 CI 在 Node 22 下跑（仓库 CI 定义 Node 22），本机 24 结果与其可能有工具链版本差异，建议以 CI 结果为最终准。

**后续建议**：手动创建 Draft PR（正文见 [PR-BODY-DRAFT.md](PR-BODY-DRAFT.md)）；合并顺序与 `4962b2f` 的集成决策交协调会话；DEV-TASK-175 result 归档与 Task 状态更新由协调会话执行（本智能体未触碰）。

## 11. 禁止动作确认

确认未发生任何禁止动作：未改父分支或其他分支；未改 dev-ai-om 及任何其他仓库（仅在 dev-ai-om `.zcode/tmp/` 写入 PR 正文临时文件）；未改依赖/lockfile；未改 auth/session/API/权限语义；未合并/发布/部署；未 force-push；未访问生产/共享数据；推送仅经 SSH `git push origin feat/dev-task-175-button-system`；未自行标记任务 Completed 或批准自身工作。
