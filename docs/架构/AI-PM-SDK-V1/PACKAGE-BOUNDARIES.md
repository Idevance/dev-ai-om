# AI-PM SDK V1 — Package 边界

- 文档状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权）**
- 日期：2026-12-27
- 配套文档：`TARGET-ARCHITECTURE.md`、`SDK-API-DESIGN.md`、`BACKEND-CAPABILITY-MAPPING.md`

## 1. 总览矩阵

| Package（目标名） | 类型 | 可否发布 | 运行环境 | 允许依赖 | 明确禁止依赖 |
|---|---|---|---|---|---|
| `@idevance/ai-pm-contracts` | 契约/类型库 | 私有 registry 或 npm（后续授权） | 任意 TS 环境 | 无运行期依赖（可 devDepend on typescript） | 任何 SDK、Vue、Pinia、axios、DOM、Node 专属模块 |
| `@idevance/ai-pm-sdk` | 框架无关 SDK | 同上 | 浏览器 + Node ≥ 18（默认 `fetch`） | `@idevance/ai-pm-contracts`；可选注入外部 transport | Vue、Pinia、`@idevance/ai-pm-vue`、`apps/web`、DOM/localStorage；V1 不依赖 `infra-sdk` |
| `@idevance/ai-pm-vue` | Vue 3 集成 SDK | 同上 | 浏览器 / Vue 3 应用 | `@idevance/ai-pm-sdk`、`@idevance/ai-pm-contracts`；`vue` 作为 peer | `@idevance/infra-sdk`（除非未来明确需要且经决策）、`apps/web`、页面组件/样式 |
| `@idevance/infra-contracts` | 契约/类型库 | 同上（由 `ai-pm-frontend` 仓库构建/发布；契约真源为 infra） | 任意 TS 环境 | 无运行期依赖 | Vue、AI-PM 任何包、SDK 实现 |
| `@idevance/infra-sdk` | 框架无关 SDK | 同上 | 浏览器（iam/audit/notifications）；`file` 子路径仅 Node ≥ 22 服务端 | `@idevance/infra-contracts`；内部由迁入的 infra npm 包源码合并（不依赖旧 npm 包名） | AI-PM 任何包、Vue、Pinia、`apps/web` |
| `apps/web` | 官方 Vue 3 应用（private） | 否 | 浏览器 | 上述全部目标包 + 过渡期内部包 `@idevance/http`、`@cognivance-sem/ops-client` | 跨仓库相对路径导入后端源码；从 `ai-pm-sdk` 反向导入 web 内容 |

> 目标包名统一使用 `@idevance/` scope（TB-008）与领域前缀；契约包统一复数 `-contracts`。**Owner 已确认（2026-12-27）**：废弃 `@idevance/contracts@1.9.0`；**Infra 的所有 npm package 从 `Idevance/infra` 迁入 `Idevance/ai-pm-frontend`**（含 private workspace 包），由 `infra-contracts` / `infra-sdk`（及内部 `@idevance/http`）承接；infra 仓库保留服务实现与 `contracts/*.yaml`/OpenAPI provider 契约真源。现状 `@cognivance-sem/ops-client` 属于 vendored 过渡资产，不纳入本 V1 五包，另行治理。

## 2. 各 Package 职责边界

### 2.1 `ai-pm-contracts`

**拥有（Public）**

- 公开 Domain Types：`OwnerScopeRef`、`GoalChat`、`Subject`、`Goal`、`GoalChatMessage`、`GoalChatExecution`、`Output`/`OutputSourceRef`、`WorkspaceView`、`HandoffView`、`Project`、`Product`、`Team` 等 SDK 暴露的资源模型（以 provider 契约为准，按域逐步补齐）。
- Request / Response DTO、分页与游标模型（不透明游标类型）、枚举与字面量联合（如 `GoalChatStatus`、`OutputMaturity`、`CollaborationMode`）。
- 公共错误契约：错误码/错误类别/字段校验结构（AI-PM 域自己的错误字典，不吞并 infra 错误字典）。
- 事件类型（若后端存在可对外的事件契约；否则不虚构）。
- 纯类型工具（`DeepReadonly` 等）与不依赖运行环境的小型常量（若确需，须在 `exports` 拆子路径）。

**不拥有（Internal / 禁止）**

- 不包含 HTTP 客户端、URL 拼接、重试、鉴权、状态管理、缓存、校验执行逻辑、Vue 代码。
- 不包含 Rust/SQL 行模型、内部 lease/fencing token、内部表结构字段。参考：`GoalChatView` 仅暴露 `id/owner_scope/status/current_subject_id/collaboration_mode/revision/created_at/updated_at`；`ExecutionView` 明确不暴露租约 token/hash/owner，SDK 契约不得扩大内部字段。
- 不手写 provider 未提供的字段；V0.4 变更前，Goal Chat 相关类型只能标记为 unstable/experimental（若先落包，须在子路径导出并注明）。

**真源与生成**：AI-PM 后端提供机器可读契约（OpenAPI/JSON Schema/JSON-RPC 描述等）后，本包由生成/同步脚本产出并做漂移检查。当前基线 `ai-pm` 仓库没有 `contracts/` 目录与生成器，属于 Phase 2 前置缺口，不用手写类型掩盖。

### 2.2 `ai-pm-sdk`

**拥有（Public）**

- `createAiPmClient(options)` 与客户端实例类型 `AiPmClient`。
- 资源命名空间：`projects`、`products`、`teams`、`goalChats`、`projectConversations`、`contextItems`、`approvals`（V1 范围见 `SDK-API-DESIGN.md`，每一项都必须对应已存在的后端路由）。
- 统一错误模型 `AiPmError`（`code/status/message/requestId/details/retryable`）与错误归一化。
- 请求生命周期：`AbortSignal` 透传、单次请求钩子、响应解析、分页辅助、幂等键约定（尤其 Goal Chat 消息的 `client_submission_id`）。
- 认证上下文集成接口 `AuthProvider`（取 token / 可选刷新），但不实现登录、不持久化 token。
- 只读/写操作类型分级（如 `retryable` 仅对安全读请求/幂等请求有意义），不承诺自动重试写操作。

**不拥有 / 禁止**

- 不包含 Vue 组件、composables、Pinia store、路由、页面布局、CSS/design tokens。
- 不包含浏览器专属 API（`window`、`localStorage`、`document`）；不内置 token 存储；不假设 `import.meta.env`。
- 不实现授权、权限码判断作为安全边界、不决定 Human Gate 是否通过；只把后端的 401/403/404/409/422 等如实暴露。
- 不直接访问数据库/后端仓库源码；只通过 HTTP 契约。
- 不在客户端重算 Goal Chat 业务规则（例如不在客户端推断"有使用记录就冻结"），只透传服务端状态/错误。
- **不直接用旧项目 `Conversation` 冒充 Goal Chat 的对话存储**（见 §4）。

**依赖**：`@idevance/ai-pm-contracts`。传输默认使用全局 `fetch`，`options.transport` / `options.fetch` 可注入（便于 `apps/web` 复用 `@idevance/http` 现有的单飞刷新与错误文案适配，而不把 axios 变成 SDK 硬依赖）。

### 2.3 `ai-pm-vue`

**拥有（Public）**

- `createAiPmVue({ client })`：返回 Vue 插件（`install`）与 injection key，提供 `useAiPmClient()`。
- 组合式函数（按域拆分，全部薄封装 SDK 调用 + Vue 响应式状态）：
  - `useGoalChat(id)` / `useGoalChatWorkspace(id, subjectId)` / `useGoalChatMessages(...)`
  - `useProjects()` / `useProducts()` / `useProjectConversations(projectId)` / `useContextItems(conversationId)`
  - 通用 `useAiPmQuery` / `useAiPmMutation`（加载、错误、取消、刷新、乐观更新的最小约定）。
- 生命周期集成：组件卸载时取消在途请求（AbortController），响应式缓存只在实例作用域内（默认不建全局单例 store）。

**不拥有 / 禁止**

- 不重写 API 请求/错误解析/重试/幂等逻辑；必须调用 `ai-pm-sdk`。
- 不包含页面级业务规则、路由守卫、UI 组件、样式、Token 存储。
- 不强制消费者安装 Pinia；`apps/web` 可以在 Pinia store 中包装 composables，但 `ai-pm-vue` 本身只依赖 `vue`（peer）与 `ai-pm-sdk`。
- 不反向被 `ai-pm-sdk` 依赖。

### 2.4 `infra-contracts`

**拥有（Public）**

- Infra 错误码/错误消息与权限码（**生成源**为 infra `contracts/error-codes.yaml`、`contracts/permissions.yaml` 与 `codegen`；包目录/构建/发布在 `ai-pm-frontend` workspace，infra 不再发布 npm 包）。
- IAM、Audit、Notification、File 等服务的公开请求/响应类型与枚举（由 infra 各服务 `openapi.yaml` 生成/同步）。
- 统一响应信封类型 `{ code: "OK", message, data, request_id }`、分页 `{items,total,page,size}` 等约定类型（作为类型，不强制其他服务运行时使用）。

**不拥有 / 禁止**

- 不包含 AI-PM 域错误码/权限码（如 `PM_*`）——它们属于 AI-PM 契约域；当前前端 `packages/contracts` 混放两类，要在迁移中拆分，不做简单改名。
- 不包含 SDK 客户端实现；不依赖 AI-PM 或 Vue。
- 不虚造 Organization/Membership/Storage 服务接口：以 infra 真实服务为准（见 `BACKEND-CAPABILITY-MAPPING.md` §4）。
- 不承接已废弃的 `@idevance/contracts@1.9.0` 旧包名；不把 infra `packages/contracts` 原快照直接搬到新包（由 provider 真源重新生成/拆分）。

### 2.5 `infra-sdk`

**拥有（Public）**

- `createInfraClient({ baseUrl, authProvider, transport?, fetch? })`，返回 `InfraClient`。
- 源码由 infra 迁移的 `@idevance/iam-services`、`@idevance/audit-services`、`@idevance/notification-services`、`@idevance/file-services@1.9.0` 合并而来（保留既有行为/安全约束，不重写业务逻辑）。
- 按服务域名组织的命名空间（TypeScript `exports` 子路径 + 主入口聚合）：
  - `iam`：`auth`（login/refresh/logout/setupStatus/register/changePassword/sessions）、`users`、`roles`、`permissions`、`orgUnits`、`tokens`、`apiKeys`（以现有 `@idevance/iam-services` 已实现能力为上限）。
  - `audit`：登录/操作日志查询、导出、保留策略与统计。
  - `notifications`：公告列表/创建/发布/撤回/已读/未读数（不含 WebSocket）。
  - `file`：**仅 Node ≥ 22 服务端子路径**（如 `@idevance/infra-sdk/file`）复用现有 multipart/list/info/download/presign 能力，强制只接受 `aud=file-service` 的 service-jwt；禁止浏览器导入（可用 `exports` + 环境检查/文档约束）。
- 统一错误类型 `InfraError`（保留服务 `code`、`request_id`、HTTP 状态）。
- 统一认证注入与 401 处理语义；不持久化 token。

**不拥有 / 禁止**

- 不依赖 AI-PM 任何包；不包含 Team/Product/Project membership、Goal Chat、Task、Work Package 等 AI-PM 业务。
- 不把 IAM `membership-bootstrap`（内部投影接口）包装成公共 membership API；不新增组织/成员服务。
- 不重新实现业务规则；迁入源码后保留既有客户端行为，不复制/重写第二份实现。
- 不包含 AI-PM 专属审批/人工门；不以旧 npm 包名作为运行期依赖（旧名是否发布兼容转发包见决策 Q5-1）。

**现状差距与迁移基线**：`@idevance/iam-services` 等四包在 `infra/sdk` 为 `@idevance/*@1.9.0`，前端现用无 scope 的 `*-services@1.10.1`；`config-services`、`prue-services` 在 `infra/sdk` 中找不到源。Owner 已决定将 infra npm 包迁入 `ai-pm-frontend`；Phase 4 需先核对 1.10.1 与 1.9.0 行为差异、确定 canonical 行为，再迁移合并到 `infra-sdk`，并处理 `config/prue` 归属。

### 2.6 `apps/web`

**拥有**

- 全部页面、组件、路由、导航、i18n、页面级 Pinia store、官方 UX。
- 认证会话运行时（token 存储、单飞刷新、`session.ts`）、作为 `AuthProvider` 适配器接入 SDK。
- `src/api/*` 的渐进替换层：页面仍从 `@/api/*` 导入，`@/api/*` 内部改调 SDK（strangler/adapter），避免一次性改页面。
- `@idevance/http` 在过渡期继续承担 web 侧 HTTP 基础设施与单飞刷新。

**禁止**

- 页面/组件不得新增直接 `fetch`/`axios` 业务调用（保留现有静态资源 fetch 例外）。
- 不得在 web 中实现第二套业务 SDK 或复制 SDK 业务逻辑。
- 不得把 web 专属依赖（Vue、Pinia、localStorage、路由）泄漏进 SDK 包。

## 3. 过渡资产处置边界

| 现有资产 | 处置方向 | 约束 |
|---|---|---|
| `packages/contracts` (`@idevance/contracts@1.8.1`) | 旧快照：Phase 2 拆分为 `infra-contracts` / `ai-pm-contracts` 后淘汰；infra 同名 `@idevance/contracts@1.9.0` 按 Owner 决定**废弃**（不再发布/消费，registry deprecated 标记由发布流程执行） | 不得继续手改生成物；不得让前端快照或 infra 旧快照冒充 provider 真源；不再向 `@idevance/contracts` 发布新版本 |
| `packages/http` (`@idevance/http@1.8.1`) + infra `@idevance/http@1.9.0` | Owner 决定将 infra npm 包迁入 `ai-pm-frontend`：与前端 `packages/http` 合并为单一内部 `@idevance/http`；Phase 3 以 `transport` 适配器形式供 SDK 使用；是否公开见 Q6 | 不得让 `ai-pm-sdk`/`infra-sdk` 硬依赖 axios；不得要求外部消费者安装它；合并前先核对 1.8.1/1.9.0 行为差异 |
| 前端无 scope `*-services@1.10.1` + infra `@idevance/*-services@1.9.0`（iam/audit/notification/file） | Phase 4：infra 源码迁入 `packages/infra-sdk` 并统一命名空间导出；旧包名停止作为主发布目标；确认行为基线后替换前端无 scope 依赖；是否发布 deprecated 兼容转发包见 Q5-1 | 不得未经核实直接改依赖版本；须保留 `file` 仅 Node 服务端/service-jwt 安全边界；`config/prue` 无源前不假装已迁移 |
| `@idevance/cli@0.0.0`（infra，private） | Owner 2026-12-27 决定 infra 所有 npm package 全部迁入 `ai-pm-frontend`：CLI 源码迁入并保持 private，不发布；其他 private workspace 包（`docs-site`、`token-server`、`e2e` 等）同样纳入迁移范围，落点实施阶段确定 | 不发布；不进入公开 SDK 五包 |
| `packages/sem-ops-client` (`@cognivance-sem/ops-client@0.1.0`) | 不进入 V1 五包；保留 vendored 同步流程与协议 `IVP-SEM-OPS-001` | 不发布；scope/命名统一问题另行治理（TB-008） |

## 4. 跨包领域边界规则

1. **Goal Chat vs Conversation**
   - `goalChats` 域：管理 `/v1/pm/goal-chats*`，包含 Goal Chat 自己的 `subjects`、`goals`、`messages`（内部由 `goal_chat.main_conversation` 支撑，但 API 不暴露 `conversationId`）与 `workspace/outputs/handoffs`。
   - `projectConversations` 域：管理 `/v1/pm/projects/{project_id}/conversations*`、其 `context-items`、`interactions`、`context-candidates`。与 Goal Chat 是不同业务对象，禁止互相嵌套伪造。
2. **Context / Sources / Results**
   - Goal Chat 内：Context 读模型入口为 `goalChats.getWorkspace(goalChatId, subjectId)`（返回 `outputs/cognition/goals`）与 subject messages / 后续 V0.4 Context Reference；Outputs 的 `sources` 表示来源引用。
   - 项目 Conversation 内：`contextItems` 表示附着到该 Conversation 的对象（版本/双轴状态/read_only），`interactions` 是 Actions/History 的权威读源。
   - V1 不提供一个跨两域的"全局 Context 容器"或跨域统一上下文 API；跨域关系由后端未来契约决定。
3. **Actions / Human Gate**
   - 属于 AI-PM 业务域；SDK 暴露动作入口（如审批决定、交互回复），后端强制 human 校验与状态机。
   - `infra-sdk` 的 audit 仅记录/查询审计事实，不充当审批 gate。
4. **身份 vs 成员**
   - `infra-sdk.iam`：登录、用户、角色、权限、组织单元、租户内身份；`membership-bootstrap` 不作为公共 API。
   - `ai-pm-sdk`：Team/Product/Project 及其成员、owner、lifecycle、产品-项目链接。两者不得互相定义。

## 5. 依赖矩阵（必须保持无环）

| 依赖方 → 被依赖方 | ai-pm-contracts | ai-pm-sdk | ai-pm-vue | infra-contracts | infra-sdk | apps/web |
|---|---|---|---|---|---|---|
| ai-pm-contracts | — | 禁止 | 禁止 | 禁止 | 禁止 | 禁止 |
| ai-pm-sdk | 允许 | — | 禁止 | 禁止（V1） | 暂不（V1 禁止） | 禁止 |
| ai-pm-vue | 允许 | 允许 | — | 禁止 | 禁止 | 禁止 |
| infra-contracts | 禁止 | 禁止 | 禁止 | — | 禁止 | 禁止 |
| infra-sdk | 禁止 | 禁止 | 禁止 | 允许 | — | 禁止 |
| apps/web | 允许 | 允许 | 允许 | 允许 | 允许 | — |

> 说明：用户目标文字允许"AI-PM SDK 可以依赖 Infra SDK"，本规划保留该方向为**未来可选单向量**，但 V1 不建议启用；若未来启用，必须重新审查依赖矩阵并在 `ARCHITECTURE-DECISIONS.md` 登记决策。

## 6. 边界执行与门禁（规划，Phase 1+ 落地）

- **包级**：每个包独立 `package.json`（`name/version/type:module/exports/types/files/sideEffects`）、独立 `tsconfig.json` 与构建脚本、独立测试命令；`exports` 仅暴露公开入口，内部目录不导出。
- **依赖守卫**：
  - ESLint `import/no-restricted-paths` 或等价脚本：禁止跨包相对路径导入、禁止 `ai-pm-sdk` 导入 `vue`/`pinia`/`window`/`document`、禁止 `infra-sdk` 导入 `ai-pm-*`、禁止 contracts 包导入 SDK。
  - 依赖图检查（脚本或 `dependency-cruiser`/`madge`，Phase 1 选型）：检测 workspace 依赖环与非法边。
  - `pnpm --filter <pkg> typecheck/test/build` 作为包边界最低验收。
- **契约守卫**：contracts 包与 provider schema 的漂移检查（生成后 `git diff --exit-code`）；consumer 侧 contract tests 以后端已提交契约/示例为基础。
- **运行时守卫**：`infra-sdk/file` 在非 Node 或未配置 service-jwt 时明确失败而非静默降级；`ai-pm-sdk` 不读取 `localStorage`（由 `apps/web` 注入 `AuthProvider`）。

## 7. 验收检查清单

- [ ] 任一公开入口的导出都能在 `exports` 中找到，且 SDK 包内不含 Vue/DOM 依赖（构建产物静态检查）
- [ ] `pnpm why`/依赖图无环，且无禁止依赖边
- [ ] `apps/web` 页面源码 0 处新增直接 HTTP；`src/api/*` 仅在适配层调用 SDK
- [ ] contracts 包所有生成物可由 provider 真源重建并通过漂移检查
- [ ] 外部最小消费者可从打包产物安装并完成类型编译（Phase 7）

**状态：Accepted（Owner 2026-12-27 接受目标架构与 5 包边界）；Phase 1+ 实施另行授权。**