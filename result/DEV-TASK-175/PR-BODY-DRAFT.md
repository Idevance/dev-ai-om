# DEV-TASK-175 — Draft PR 正文草稿

> 用途：PAT 无法在 Idevance/frontend 创建 PR（无 `pull_requests: write`），创建动作需 Owner/有权限者在 GitHub UI 完成。本文为准备好的 PR 描述，可直接粘贴。执行体生成于 2026-12-27，控制会话归档。

---

## DEV-TASK-175 — React 前端统一 Button / IconButton 公共组件实施

Draft（base: `feat/dev-task-170-auth` @ `7419a4ac` ← head: `feat/dev-task-175-button-system` @ `abe2be1`）。授权来源：dev-ai-om Governance Issue #67；Owner 2026-12-27「go」。基线严格为 `7419a4ac75dd0164335542a89e50f7f7e7c5d6c7`（父分支 `feat/dev-task-170-auth` 后续前进的 `4962b2f` 未包含，合并顺序由 Project Control Session 决定）。

### 变更

- **新增共享组件**（`src/components/`）：
  - `Button.tsx`：强类型 `ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement>`；必填 `variant: "primary" | "secondary" | "bare"`；`fullWidth`；`loading`（禁用交互 + `aria-busy="true"` + 保留可访问名称）；`type` 默认安全值 `"button"`（原生默认 submit，需显式 opt-in submit/reset）；ref 转发（React 19 ref-as-prop）；`bare` 仅为复合控件（region toggle / ARIA tabs / history item）保留。
  - `IconButton.tsx`：类型级强制可访问名称（`aria-label` 或 `aria-labelledby`，`Omit` + 联合类型约束，`@ts-expect-error` 测试验证）；装饰性图标内容包在 `aria-hidden` span 内，不重复读屏；键盘/焦点保持原生。
  - `index.ts`：稳定公共导出入口。
- **样式（`src/styles.css`）**：新增窄范围 `--button-*` / `--icon-button-*` tokens，值 1:1 源自既有按钮规则；`.app-button`/`--primary`/`--secondary`/`--full-width`、`.app-icon-button` 由共享组件持有；移除 `.primary-button`/`.secondary-button`/`.composer-preview button` 局部皮肤与 `.auth-submit` 的 `width:100%`（改由 `fullWidth` 提供）。
- **迁移**：src/ 下全部 19 处生产 `<button>` 迁移完成；原生 `<button>` 仅存在于共享组件实现内部。AccountMenu 的 Settings 保持 `<Link>`（语义化导航），仅消费共享视觉 class。
- **AGENTS.md**：新增 "Shared Button and IconButton (mandatory)" 强制规则（禁止页面本地重定义按钮外观/交互；新语义必须扩展共享契约）。
- **测试**：`Button.test.tsx`（14）、`IconButton.test.tsx`（8）、`GoalChatPage.test.tsx`（1）新增 23 个；既有 159 个测试全部原样通过。

### 验证（本机 Node 24.16.0 / npm 11.13.0；仓库 engines 允许 `>=24.0.0`）

- 基线 7419a4ac 与最终 HEAD abe2be1 上均为：`npm run lint` exit 0（84 files）；`npm run typecheck` exit 0；`npm run test` exit 0（基线 159 passed / 最终 182 passed）；`npm run build` exit 0。
- diff 严格限定：AGENTS.md、16 个生产 TSX、styles.css、6 个新文件；无 package.json/lock/auth-session/路由/权限行为变更。

### 边界遵守

不新增依赖、不用组件库/CSS-in-JS、不改 auth/session/API/路由语义、不改父分支、不合并/发布/部署、不 force-push。
