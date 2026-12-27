# DEV-TASK-178 — shadcn/ui + Base UI 公共组件体系实施报告

- 日期：2026-12-27
- 执行人：Idevance Frontend 实施 Agent（高级前端工程师角色）
- 状态：**DELIVERED — 实施完成，全部本地/CI 门禁绿；待项目控制会话验收**（本报告不自行宣布验收）
- 治理依据：`docs/开发/任务/DEV-TASK-178-React前端第二批公共UI组件实施.md` §13（Owner amendment）；治理 Issue [Idevance/dev-ai-om#68](https://github.com/Idevance/dev-ai-om/issues/68)；Owner 批准原文「可以引入，尽量采用成熟的第三方库解决。尽量不要自己写。」
- 被取代方案：PR [#10](https://github.com/Idevance/frontend/pull/10)（手写组件路线）已关闭（HOLD / SUPERSEDED APPROACH），未合并，其代码未迁移。

## 1. 仓库与基线

| 项 | 值 |
|---|---|
| 仓库 | https://github.com/Idevance/frontend |
| 目标分支 | `feat/dev-task-178-shadcn-base-ui` |
| 起始基线 | `main @ 2c371ad94a7f8a89be726ef42d6ea7c765fc587d`（任务固定基线，与调度时 origin/main 一致，无漂移） |
| 最终 HEAD | `3ea874d`（fix(ci): keep lockfile tarball URLs on registry.npmjs.org） |
| 提交序列 | `3d1310e` Phase A+B → `3ede558` Phase C+D → `e6db07a` Phase E+F → `40ceaa1` Badge 变体收敛 → `3ea874d` lockfile 修复 |
| Draft PR | **[PR #11](https://github.com/Idevance/frontend/pull/11) 已由 Owner 在 UI 创建**（2026-12-27；head=`3ea874d`，base=`main`；正文采用本目录 `PR-BODY.md` 材料）。gh PAT 事后修正：标题黏连与正文 HEAD 过期已通过 `gh pr edit` 修复（2026-12-27，edit 对 frontend 有效）；`pr ready --undo` 转 Draft 为 403（convertPullRequestToDraft 权限缺失）——**PR 当前为 Ready 状态，按任务纪律应保留 Review 状态直至控制会话验收，请 Owner 酌情在 UI 转为 Draft 或直接评审**。 |

## 2. 技术栈与版本（实际落地）

| 组件 | 版本 | 用途 |
|---|---|---|
| shadcn CLI | 4.24.1（`shadcn@latest`） | init + add，`-b base`（Base UI 基座）、`base-nova` style、CSS variables |
| @base-ui/react | ^1.10.0（runtime 依赖，locked 1.10.0） | 交互原语（menu/tabs/button/input） |
| tailwindcss / @tailwindcss/vite | ^4.3.5 | 组件样式工具层（Vite 官方插件） |
| class-variance-authority | ^0.7.1 | 生成组件 variant 引擎 |
| cn | ^0.5.2 | shadcn 4.x 的 cn 实现（cn 包，非 clsx+tailwind-merge 双件） |
| lucide-react | ^1.96.0 | 生成 dropdown-menu 的图标依赖（上游组件自带必需） |
| tw-animate-css | ^1.5.0 | 生成组件动画 class 基座 |
| shadcn（运行时包） | ^4.24.1 | 提供生成组件依赖的 CSS 基座（custom variants/keyframes）；`@fontsource-variable/geist` 已卸载（Phase B 淘汰 Geist 字体） |

初始化命令记录（实际执行）：

```
npx -y shadcn@latest init -y -b base -p nova --css-variables
npx -y shadcn@latest add button input card badge tabs alert dropdown-menu -y
```

> CLI 交互提示 preset 选择；`-p custom` 非 preset（报错后用官方默认 `nova`；Phase B 将其产生的默认主题完全替换为 Idevance tokens，nova 残留为零）。
> TS 7.1.2 移除了 `baseUrl`——路径别名仅用 `paths`（相对 tsconfig 解析），`@/*` → `./src/*`。

## 3. Design Tokens 映射（Phase B）

- Idevance 语义层继续以 `src/styles.css` 的 CSS Custom Properties 为权威：`--ink/--ink-soft/--ink-muted/--line/--line-strong/--brand/--accent-soft/--radius/--radius-control/--shadow-soft` 及 `--button-*/--icon-button-*` 全部保留原值。
- shadcn 语义 token（`--background/--foreground/--card/--popover/--primary/--secondary/--muted/--accent/--destructive/--border/--input/--ring`）**全部映射到既有 Idevance 值**（1:1，例：`--primary: var(--brand)`、`--border: var(--line)`）；nova 预设写入的 oklch 色板全部替换；chart-*/sidebar-* tokens 无调用点，未保留。
- **Tailwind Preflight 有意不加载**（granular import：`tailwindcss/theme.css` + `tailwindcss/utilities.css`）——Idevance 基线样式仍是页面视觉唯一权威；构建产物已验证不含 Preflight 重置。
- `.dark` 机制已接线（`@custom-variant dark`），但未发布任何暗色值（等待 Owner 批准的视觉设计）；扩展点在源码注释中写明。
- **命名冲突治理**：Idevance `--accent` → 改名 `--brand`（shadcn 语义 token 拥有该名字，且映射到 `--accent-soft`）；`--radius-sm` → 改名 `--radius-control`（成为 Tailwind theme key）。仅值引用改写，值本身不变。
- `@theme inline` 桥接：18 个颜色 utilities + 半径刻度**钉死 Idevance 值**（8px / 10px 控件 / 16px 卡片 / 999px pill），替换 nova 的 calc 比例体系。删掉 init 追加的 `@layer base` 覆盖块（它会把 body 背景改成白、字体改成 Geist）。

## 4. 组件体系（Phase C/D）

### 生成的上游原语（`src/components/ui/`，保持上游代码原样）

`button.tsx / input.tsx / card.tsx / badge.tsx / tabs.tsx / alert.tsx / dropdown-menu.tsx`（7 个，经 shadcn CLI 生成 + `biome lint --write` 类型导入修正 + 手工补 `DropdownMenuLinkItem` part——Base UI `Menu.LinkItem`，按上游官方模式）

### Idevance 薄封装（`src/components/`，经 `src/components/index.ts` 公共入口导出）

| 组件 | 职责 |
|---|---|
| `Button`（重写） | 内部改用生成 Base UI button（cva + 原语）；**公共契约不变**：variant(primary/secondary/bare)、fullWidth、loading(=disabled+aria-busy)、type 默认 button、ref；bare 变体直接渲染纯 `<button>`+调用方 classes。以覆盖 utilities 中和生成件的 press-move/focus-ring/disabled 变暗/色彩过渡，legacy `.app-button*` 类保留（已验收契约与页面局部布局规则仍生效） |
| `IconButton`（未改） | 类型级可访问名称契约是其自有价值，不迁移 |
| `Input` | 包装生成 input；`.app-input` 皮肤（40px 高、--line-strong 边、--radius-control、brand 聚焦描边）；原生 input 语义直接透传 |
| `Card` | 包装生成 card；unlayered `.app-card` 恢复 Idevance 边框/圆角/白底；`:where()` 零特异性允许调用方类覆盖；`py-0 ring-0` 中和生成件的布局阴影；结构子件（Header/Title/…）从原语透出 |
| `Badge` | 单一证据变体 `chip`（账号角色/权限 chip）；top-bar scope/preview pill 等布局纠缠模式留页面所有，待设计统一（调用点纪律） |
| `Alert` | 二语义变体：`error`（role=alert，原 `.auth-error` 视觉）、`info`（role=status，原 `.auth-notice` 视觉）；`:where()` + `mt-1 mb-3` utility |
| `Tabs` (+List/Trigger/Content) | 包装 Base UI tabs；`.app-tabs/.app-tab` 皮肤 1:1 迁移原 `.context-tabs/.context-tab`；wrapper 固定 `activateOnFocus=true` 保持「箭头即激活」基线 |
| `DropdownMenu` (+Trigger/Content/Item/LinkItem) | 包装 Base UI menu；Content 默认 align=start sideOffset=8（原账号菜单定位）；Item 支持 destructive 变体 |
| `StatusNotice` | 不变；新增从公共入口导出（原先按路径 import） |

**皮肤层原理**：`.app-*` 皮肤是 **unlayered** CSS 规则，按 CSS Cascade Layer 规则稳定压过 `@layer utilities` 的生成 stock 皮肤——生成件任何 stock 视觉都无法渗入产品基线；开容器（Card/Badge/Alert）用 `:where()` 零特异性让调用方布局自由组合。

## 5. 业务页面迁移清单（Phase E）

| 页面/组件 | 迁移内容 | 行为保持 |
|---|---|---|
| LoginPage / ForgotPasswordPage / ResetPasswordPage | bespoke auth-card → `Card` + `Input` ×5 + `Alert`(info/error)；native `<input>` 全属性透传 | 原生表单提交、autocapitalize、autofill 提示、role=alert/status 完整保留 |
| ChangePasswordForm / ProfileEditForm | Card + Input + Alert | 校验/提交/错误分类逻辑零改动 |
| ProfileSummary | `account-section` → Card；角色/权限 chip → `Badge chip` | 只读事实与 chip 数据不变 |
| SettingsPage | Card/Alert；StatusNotice 改公共入口导入 | profileError 重试流、loading 状态不变 |
| ContextPanel | 手写 tablist/tab/tabpanel + 手写键盘循环 → shared Tabs | ARIA、roving tabindex、**Home/End/循环**由 Base UI 原生支持；单 tabpanel DOM（keepMounted=false）满足既有断言 |
| AccountMenu | 手写 dropdown（outside-click/Escape/location 三套 effect）→ shared DropdownMenu | Base UI 接管 portal/定位/焦点/键盘/关闭；**顺带修复 main 上既有的 biome useExhaustiveDependencies lint 失败**（基线 CI 红的直接原因） |
| Overview / Inbox / Execution / Resources | StatusNotice 公共入口导入 | 无逻辑变化 |

不可归一化保留：`IconButton`（契约自有）、GoalChatPage/ActiveChatView 的 composer-preview（IconButton 组合态，语义正确）、AppShell region-toggle（bare 组合件）。

## 6. 工程规范（Phase F，frontend AGENTS.md）

- 原「Shared Button and IconButton (mandatory)」段升级为「Shared components (mandatory)」：12 条规则——公共入口导入、禁止页面 import `src/components/ui/*`、禁止页面重定义皮肤、bare 语义、可访问名称、**组件采源政策**（新原语必须优先 shadcn registry + Base UI、薄封装加产品皮肤；自有实现须记录技术理由；禁并行组件库；按调用点添加；tokens 保持权威）。
- `biome.json`：CSS linter 对 `**/*.css` 关闭（biome 2.6.12 误读 Tailwind v4 `@custom-variant`/`@theme` at-rules；JS/TS lint 不受任何影响），并附注释。

## 7. 验证与证据

### 本地（最终 HEAD `3ea874d`，Node v24.16.0 / Windows）

| 命令 | 结果 |
|---|---|
| `npm run lint` | ✅ 0 错误（100 files） |
| `npm run typecheck`（`tsc -b`） | ✅ 0 错误 |
| `npm test`（vitest） | ✅ **198 / 198**（20 文件；基线 190 + SharedComponents 8 新增） |
| `npm run build`（tsc -b && vite build） | ✅ 成功；CSS 61.5 kB（gzip 11.2），JS 511.3 kB（见已知限制） |

新增测试覆盖：Input 原生 label/autocomplete/required/受控值/**form submit 回归**/ref；Alert assertive vs passive 角色；Badge chip 类名；DropdownMenu 打开/Escape 关闭。既有 190 测试零改动通过（除 ContextPanel 键盘测试**断言语义不变**、等待方式由同步改为 `waitFor`——Base UI 将焦点迁移排入 microtask，见 `AppShell.test.tsx` 注释）。

### CI（GitHub Actions，Frontend CI）

| Run | 结果 | 提交 |
|---|---|---|
| [52087457002](https://github.com/Idevance/frontend/actions/runs/52087457002) | ❌→❌ rerun（npm ci 崩溃） | `40ceaa1`（见 §8 事件） |
| **[52091062060](https://github.com/Idevance/frontend/actions/runs/52091062060)** | ✅ **SUCCESS**（Install / Lint / Typecheck / Test / Build 全过，42s） | `3ea874d` 最终 HEAD（push 事件） |
| [52091500918](https://github.com/Idevance/frontend/actions/runs/52091500918) | ✅ **SUCCESS**（pull_request 事件，60s） | PR #11（同 HEAD） |

### 事件记录：lockfile 内网 registry 指针

- 现象：分支两次 CI 在 `npm ci` 步骤 2.5 分钟后崩（npm "Exit handler never called"）。
- 定位：宿主 `~/.npmrc` 将 registry 指向内网 Verdaccio（`http://npm.kudi.inter/`），npm 默认 `replace-registry-host=npmjs` 把 lockfile 中 251 个包的 `resolved` URL 改写为内网地址；GitHub runner 不可解析 → npm 反复重试后进程崩溃退出。用本地 Docker（10.1.1.182:8000/builder/rust 镜像 + node 环境）复现到同一错误串。
- 修复（`3ea874d`）：lockfile 251 个 resolved URL 改回 `https://registry.npmjs.org/`；新增仓库级 `.npmrc`：`replace-registry-host=never`（lockfile 保持 npmjs host 可移植，本地 install 继续走内网代理解析；与 docs 仓库 DOCS-CLIENT-BUILD-01 的 portable-lockfile 模式同源）。
- 遗留提醒：任何会话在本仓库执行 `npm install` 前，请先确认拉取了含 `.npmrc` 的版本；`.npmrc` 已入库生效。

## 8. 精确文件变更清单

```
components.json                     +23（新增，shadcn 配置）
.npmrc                              +1（replace-registry-host=never）
package.json / package-lock.json    依赖变更（lockfile 修复 251 URL）
vite.config.ts                      tailwindcss 插件 + @/ alias
tsconfig.json / tsconfig.app.json   @/ paths（TS7：无 baseUrl）
biome.json                          css linter 关闭（tailwind v4 at-rules）
AGENTS.md                           Shared components 治理段重写
src/styles.css                      tailwind import 块 + 语义 token 映射 + @theme 桥接
                                    + .app-* 皮肤层（-legacy 块清理）
src/lib/utils.ts                    cn 导出（CLI 生成）
src/components/index.ts             公共入口扩展
src/components/{Input,Card,Badge,Alert,Tabs,DropdownMenu}.tsx  新增薄封装
src/components/Button.tsx           内部重写，公共契约保持
src/components/ui/{7 个}.tsx        CLI 生成物（+LinkItem part +类型导入 lint 修正）
src/components/SharedComponents.test.tsx  新增 8 测试
src/app/AppShell.test.tsx           键盘测试异步等待（断言不变）
src/app/ContextPanel.tsx            Tabs 迁移
src/features/account/AccountMenu.tsx        DropdownMenu 迁移（含基线 lint 修复）
src/features/account/{ChangePasswordForm,ProfileEditForm,ProfileSummary}.tsx
src/pages/{SettingsPage,OverviewPage,InboxPage,ExecutionPage,ResourcesPage}.tsx
src/auth/pages/{LoginPage,ForgotPasswordPage,ResetPasswordPage}.tsx
```

## 9. 验收标准对照

| AC | 结论 | 证据 |
|---|---|---|
| AC-178-01 shadcn/ui + Base UI 正确初始化 | ✅ | components.json（base-nova）、@base-ui/react@1.10.0 锁定、init/add 命令记录 §2 |
| AC-178-02 Tailwind v4 正确集成 | ✅ | @tailwindcss/vite 接入、granular import、构建产物 utilities 生效（CI Build 全过） |
| AC-178-03 既有 Tokens 保留与映射 | ✅ | §3；`--button-*/--icon-button-*` 原值未动；半径刻度钉死 Idevance 值；Preflight 不载入 |
| AC-178-04 Button/IconButton 向后兼容 | ✅ | Button.test(14)/IconButton.test(8) 零改动全过；公共 API 签名与 DEV-TASK-175 验收契约一致 |
| AC-178-05 第一批公共组件经公共入口使用 | ✅ | src/components/index.ts 导出 8 组件族；页面 import 全部来自 `../components` |
| AC-178-06 现有页面完成迁移 | ✅ | §5 迁移清单（11 页面/组件 + 4 页 StatusNotice 导入面） |
| AC-178-07 页面不再自行实现基础组件 | ✅（有记录的保留项） | 保留项均在 §5 末段列明理由（IconButton/composer/region-toggle 属组合部件） |
| AC-178-08 AGENTS.md 约束更新 | ✅ | frontend AGENTS.md 12 条规则 + 采源政策 |
| AC-178-09 测试/Lint/Typecheck/Build 全过 | ✅ | 本地 198/198 + CI 52091062060 SUCCESS @ 3ea874d |
| AC-178-10 无未授权业务行为变更 | ✅ | diff 仅布局/样式/组件内部与测试；auth/session/route/API 语义零改动；lockfile registry 修复属 CI 基建修复（附 §7 事件定位链） |

**附加项（任务提示词 §9 要求）**：CLI/依赖版本 §2；tokens 映射 §3；文件清单 §8；报告即交付物。

## 10. 已知限制与待办

1. **PR #11 已创建（Owner，UI）但为 READY 非 Draft**——`convertPullRequestToDraft` 对 PAT 为 403，转 Draft 需 Owner 在 UI 操作；标题/正文修正（HEAD 过期）已由 `gh pr edit` 完成。
2. **Bundle +50%**（325.7→511.3 kB，gzip ≈100→152 kB）：Base UI menu/card/tabs 原语 + lucide-react 全量 icon 包（生成组件直接 `import { Icon } from "lucide-react"`，tree-shaking 在 rolldown 下未完全生效）。建议后续任务做按需 icon 引入/vendor 拆分；build 有 chunk-size 警告（非错误）。
3. **Badge 仅 chip 一个变体**——top-bar scope、preview pill 未并入公共组件（调用点纪律；需设计决定后再扩 variant）。
4. **`cn` 包**（^0.5.2）是 shadcn 4.x 生成件的选择；与经典 `clsx + tailwind-merge` 双件方案不同，如对 merge 语义有要求需单一决定后统一。
5. **未做视觉截图走查**——键盘/焦点/表单/A11y 语义已由测试覆盖；像素级对比建议在验收环节于 dev server 进行。
6. 后续批次组件（Dialog/Sheet/Popover/Select/Combobox/Tooltip/Separator/Skeleton 等）按 §13.2 政策在真实调用点出现时经 CLI 生成（Phase G 将是第一批直接受益者）。

## 11. Phase G（Application Shell 重构）前置条件核对

按 Phase G 指令 §2 的门槛逐项核对（截至本报告）：

| 前置条件 | 状态 |
|---|---|
| fetch 最新远端、目标分支含已实施公共组件 | ✅ `3ea874d` 就绪 |
| **DEV-TASK-178 实施已完成并经过项目控制验收** | ⛔ **未成立** —— PR #11 已就绪（CI 绿），但**验收记录尚未产生**（控制会话未评审/Owner 未确认接受；Issue #68 未更新）。按 Phase G 指令「如果公共组件实施尚未验收，停止执行，不要提前在旧组件体系上实施」**已暂停实施** |
| main / 目标分支未预期变化 | 无（基线→最终 HEAD 提交链均为本任务授权内容；main 基线 CI 红问题源自 e2eeb3c8 的 AccountMenu lint，本分支已随迁移修复，但 main 本身未动） |

**结论**：Phase G 需在项目控制会话完成对 DEV-TASK-178 的代码验收（建议以 Owner 创建 Draft PR → 控制会话评审 → Owner 确认接受为链条）之后启动。
