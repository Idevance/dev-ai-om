# AI-PM SDK V1 — 目标架构

- 文档状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权）**
- 阶段：架构规划（不构成 Phase 1 实施授权）
- 日期：2026-12-27
- 范围：`Idevance/ai-pm-frontend`、`Idevance/ai-pm`、`Idevance/infra` 的跨仓库架构规划
- 证据标签：`IMPLEMENTED` / `PARTIALLY_IMPLEMENTED` / `DESIGNED` / `PROPOSED` / `UNKNOWN` / `DEPRECATED`

> 本文只描述目标架构与规划结论，不迁移任何业务代码、不修改 API 或后端实现。所有"现状"结论均来自 §2 固定提交的静态源码/迁移/配置检查，不是运行时验收。

## 1. 结论摘要

1. **目标形态**：`ai-pm-frontend` 从「单一 Vue 3 前端 + 3 个工作区旁路包」演进为 pnpm workspace 下的 **AI-PM Official SDK & Web Client**：`apps/web` + 5 个目标包（`ai-pm-contracts`、`ai-pm-sdk`、`ai-pm-vue`、`infra-contracts`、`infra-sdk`）。
2. **依赖方向**：`apps/web → ai-pm-vue → ai-pm-sdk → ai-pm-contracts`；`apps/web → infra-sdk → infra-contracts`。`infra-sdk` 不依赖任何 AI-PM 包；`ai-pm-contracts` 不依赖任何 SDK；`ai-pm-sdk` 不依赖 Vue。V1 建议 `ai-pm-sdk` 也**不直接依赖 `infra-sdk`**（鉴权通过 `authProvider` 抽象），保持最小安装面。
3. **Owner 已确认的命名与包归属方向（2026-12-27）**：
   - 契约包按领域加前缀区分：`@idevance/ai-pm-contracts` 与 `@idevance/infra-contracts`（统一复数 `contracts`）。
   - **废弃 `@idevance/contracts@1.9.0`**（不再发布/消费，registry deprecated 标记需发布流程执行）；前端旧 `@idevance/contracts@1.8.1` 快照同步淘汰。
   - **Infra npm 包从 `Idevance/infra` 迁入 `Idevance/ai-pm-frontend`**：infra 不再发布 TypeScript npm 包；`@idevance/iam-services`/`audit-services`/`notification-services`/`file-services@1.9.0` 源码迁入 `packages/infra-sdk` 并统一命名空间导出；`@idevance/http@1.9.0` 与前端 `@idevance/http@1.8.1` 合并为单一内部包；infra 仓库保留服务实现与 `contracts/*.yaml`/OpenAPI 等 provider 契约真源。
4. **现有资产可复用但需重组**：当前 `@idevance/http`（axios、token 注入、单飞刷新、错误文案）与 `packages/contracts`（1.8.1 契约快照）是重要过渡资产；但它们与目标五包不是一一对应关系，不能简单改名。
5. **后端不是"缺接口"，而是"契约源缺失 + 领域仍在演进"**：
   - AI-PM 后端已有大量真实 HTTP 路由（`pm-api` 共抽取 363 条，其中 Goal Chat 30 条），但目标基线上**未找到可提交的 OpenAPI/机器可读契约源**；前端 `packages/contracts` README 指向的 `ai-pm/contracts/` 在当前 `ai-pm` 基线已不存在。
   - Goal Chat 正处在 V0.4 物理模型重设计窗口：V0.4 领域语义已由 Owner 于 2026-12-27 接受（accepted candidate blob `c7a42492…`，尚保存在 `docs/dev-task-173-minor-remediation` 分支、未合入 main）；Vue 3 UI 交互规范 V2.1 已由 Owner 接受并合并入 main（PR #70，merge `dc50bd8e`）；DEV-TASK-174 的 Backend baseline 已获 Owner 接受、DEV-TASK-176 已激活；Owner 已于 2026-12-27 接受修订轮 6 的 HTTP 契约 accepted baseline blob `ba3af590…`（替换 `fae469d8…`；候选文档自身仍标 DRAFT），中央 `IVP-AI-PM-HTTP-001` 增量仍为 PROPOSAL/DRAFT、DEV-TASK-174 完整设计包尚未 COMPLETED、DEV-TASK-177 仍为 `Proposed / Not Authorized`；当前 `ai-pm` 主线仍是 `goal_chat.main_conversation + subject` 模型。**V1 不应在中央协议增量登记且 V0.4 后端实现可验证前冻结稳定的 Goal Chat 公共 DTO**。
6. **必须纠正目标示例中的两处现实偏差**（详见 `SDK-API-DESIGN.md`、`BACKEND-CAPABILITY-MAPPING.md`）：
   - `aiPm.goalChats.create({ projectId, subject })` 当前后端不支持：创建请求只接受 `owner_scope {kind, id}` 与可选 `collaboration_mode`，且 DB CHECK 强制 Project/Product 二选一。
   - `aiPm.conversations.get(goalChat.conversationId)` 当前后端不存在这种关系：`GoalChatView` 不暴露 `conversationId`；Goal Chat 使用独立 schema 的 `goal_chat.main_conversation`，项目 `Conversation` 是另一套 `/v1/pm/projects/{project_id}/conversations` 业务对象。
7. **安全边界**：Goal Chat 全部入口与审批决定入口由后端强制校验 active human / human principal；SDK 只提供操作、状态与错误表达，不承担权限、审批或只读边界。

## 2. 调查基线（Git SHA）

| 仓库 | 分支 / 提交 | 说明 |
|---|---|---|
| `Idevance/ai-pm-frontend` | `main` @ `70f01f4ecc8886e5177a449f2e7b295be2f65f21` | 工作区仅未跟踪 `dev.log`；前端唯一主线（DEV-决策-031） |
| `Idevance/ai-pm` | `origin/master` @ `05cbe10f7d5f5ba563361345653bb682d8cdc5db` | 最新提交 `Merge pull request #87 ... feat/dev-task-168-t0-t1`；共 83 个迁移，最新 `0083_goal_chat_member_collaboration.sql` |
| `Idevance/infra` | `main` @ `2f5057a6304d24be6f190429f03da6c644a07299` | 浅克隆；2026-12-23 最新提交 |
| `Idevance/dev-ai-om` | `main` @ `419c8a9edcb051b6558e6ecc3f22aa56c4f6acb5` | 本次调查初始基线；推送前核对 `origin/main` 已前进到 `8614b89c`（UI V2.1 接受状态同步），已 rebase 并同步相关状态；本规划文档落盘于该 main |

治理/设计输入：`AGENTS.md`、`docs/认知/README.md`、`docs/认知/加载-策略.md`、`docs/治理/技术-决策-基线-登记册.md`、`docs/治理/功能-开发-工作流.md`、`protocol/catalog/README.md`、`DEV-TASK-174/176/177`、`DEV-决策-031/032`、`result/DEV-TASK-174/README.md`（最新主线状态：Backend baseline accepted、Vue 3 UI V2.1 Owner-accepted/merged、HTTP 契约修订轮 6 accepted baseline blob `ba3af590…`（候选文档仍标 DRAFT）、中央 IVP 增量仍 PROPOSAL/DRAFT、DEV-TASK-177 Proposed/Not Authorized）。

## 3. 现状概要

### 3.1 前端（`ai-pm-frontend` @ `70f01f4`）

- **技术栈** `IMPLEMENTED`：Vue `^3.5.35`、Vue Router `^5.1.0`、Pinia `^3.0.4`、reka-ui、lucide-vue-next、@vueuse/core、vue-i18n、axios；无 Tailwind、无 shadcn-vue、无 `components.json`。公共组件为自研 `src/components/ui`（53 个目录，reka-ui + scoped CSS + design tokens）。
- **workspace 现状** `IMPLEMENTED`：`pnpm-workspace.yaml` 已包含 `.`（根应用）、`packages/contracts`、`packages/http`、`packages/sem-ops-client`；`packageManager: pnpm@11.29.1`，ESM，`shamefullyHoist: true`，`enablePrePostScripts: false`。
- **现有包**：
  - `@idevance/contracts@1.8.1`：13 个源文件，含 error-codes/permissions 与 audit/config/file 三个 infra OpenAPI 客户端产物；scope 非 private，声明发布到私有 registry。
  - `@idevance/http@1.8.1`：4 个源文件，框架无关 axios 封装（token 注入、单飞刷新、401、错误码转中文文案）。
  - `@cognivance-sem/ops-client@0.1.0`：vendored SEM ops 客户端，不发布。
- **应用规模**：`src/views` 258 个 `.vue`，`src/components` 174 个 `.vue`；`src/api` 顶层 45 个非测试 API 模块 + `base(12)/mock(7)/semops(4)/types(1)`；单测 272 个 `src/**/*.test.ts` + 1 个包测试，e2e 26 个 spec。
- **API 调用分布** `IMPLEMENTED`：`src/api` 顶层模块内共 327 处 `http.get/post/put/patch/delete/request`；`src/api` 之外没有直接调用 `@/api/base/client` 或 `http.*` 的源码（仅 `fetch("/download/manifest.json")` 与模型源加载两处静态资源/非业务请求）。**页面绝大多数已通过 `@/api/*` 函数间接访问 HTTP**，这是 SDK 渐进替换的有利条件。
- **认证集成** `IMPLEMENTED`：`src/api/base/token-storage.ts` 使用 localStorage（`prism_*` keys）；`src/api/base/session.ts` 单飞刷新 `/gw/v1/iam/auth/refresh` 并广播失效；`src/api/base/client.ts` 把 token/refresh/error translate 注入 `@idevance/http`；`src/stores/auth.ts` 是 Pinia 认证唯一状态源；IAM 等通过外部 `iam-services/file-services/audit-services/notification-services/config-services/prue-services@1.10.1`（**无 scope**）包装。
- **CI** `DEPRECATED/暂停`：`.github/workflows-paused/`，不存在 `.github/workflows/`；本地门禁为 `typecheck`、`test:unit`（全量 275 文件 / 1974 用例曾通过）、`lint`、`check:ui-*`、`check:prism-tokens`、`check:i18n`、`build`。
- **认证/权限**：`StoredUser.permissions` 存在，但未发现统一的前端权限判断工具；页面与路由主要依赖后端响应与路由守卫。

### 3.2 后端 `ai-pm` @ `05cbe10f`

- Rust workspace，apps：`pm-api`、`pm-worker`、`ai-pm-worker`、`ai-pm-runner`；services：`notification-service`、`token-service`；crates：`pm-domain`、`pm-application`、`pm-infrastructure`、`pm-ai`、`pm-mcp`、`idevance-sem-sdk`、`idevance-artifact-client`。
- `pm-api` 模块包含：`pm_goal_chat`、`ai_conversations`、`ai_context_items`、`pm_interactions`、`products`、`project_info`、`project_members`、`team_members`、`team_llm_*`、`pm_work_packages`、`pm_writes`、`pm_reviews`、`human_attention`、`runs` 等。
- 业务前缀统一经 api-gateway：`/v1/pm/...`；`pm-api` 直接返回 `{"message": ...}` 形态错误，而 infra 服务统一 `{code:"OK", message, data, request_id}` —— **两类服务错误信封不同**。
- Goal Chat 独立 schema `goal_chat`（迁移 `0076`–`0083`，注释明确"不采用旧 `ai.conversation` 业务实现"）；V0.4 目标设计（DEV-TASK-174）提出 GoalDiscussion / SubjectDiscussion 等新物理模型，其领域语义 Owner 已接受（accepted candidate 尚未合入 main；见 `result/DEV-TASK-174/README.md`），但**目标模型尚未进入 `ai-pm` master（仍为 MainConversation/Subject）；V0.4 HTTP 契约修订轮 6 baseline blob 已获 Owner 接受（文档仍标 DRAFT），中央协议增量尚未接受/登记**。
- **契约源缺口**：`ai-pm` @ `05cbe10f` 仓库根无 `contracts/` 目录、无 `gen-ts.js`、无 `libs/common-error`；没有可提交的 OpenAPI 文件。前端 `packages/contracts` 仍是旧契约编译产物快照。
- **MCP**：`pm-mcp` 未发现 Goal Chat 工具；外部 Agent 当前经内嵌 `/mcp` 与 `pm_*` 工具接入（`protocol/IVP-AI-PM-MCP-001` 草案 V0.2）。

### 3.3 Infra @ `2f5057a6`

- services：`api-gateway`、`audit-service`、`file-service`、`iam-outbox-publisher`、`iam-service`、`notification-service`、`token-service`。**没有独立 storage / organization / membership 服务**：组织单元、角色、权限在 `iam-service`；`membership-bootstrap` 是 IAM 内部投影；Team/Product/Project membership 属于 AI-PM。
- 目标（Owner 已确认，2026-12-27）：Infra 的 TypeScript npm 包从 infra 迁入 `ai-pm-frontend`；infra 仓库继续保留 `contracts/`（`error-codes.yaml`、`permissions.yaml`、`events.yaml`、`tool-codes.yaml`、`http-conventions.md`、`db-conventions.md` + `codegen`）作为 provider 契约真源，但不再作为 npm 发布源。
- 现状事实（迁移前基线）：`packages/contracts` 为 `@idevance/contracts@1.9.0` 编译快照（**Owner 已决定废弃**）；`sdk/` 有 `@idevance/iam-services@1.9.0`、`@idevance/audit-services@1.9.0`、`@idevance/notification-services@1.9.0`、`@idevance/file-services@1.9.0`（仅 Node 22+ 内部服务端，只接受 `aud=file-service` 的 service-jwt，禁止浏览器直连）；`packages/http` 为 `@idevance/http@1.9.0`；另有 Java/Rust SDK 与 `sdk/openapi/*.json`（非 npm，不纳入本次迁移）。**未找到 `config-services` / `prue-services` 源**。
- 迁移映射（Owner 已确认 2026-12-27）：**infra 仓库所有 npm package 全部迁入 `ai-pm-frontend`**（含 private workspace 包，保持 private 者不发布）；上述 4 个 `@idevance/*-services` 源码迁入 `packages/infra-sdk`（保留行为，不重写逻辑）；`@idevance/http@1.9.0` 迁入并与前端 `@idevance/http@1.8.1` 合并为内部包；`@idevance/contracts@1.9.0` 废弃，infra 域内容重建为 `@idevance/infra-contracts`；非 npm 资产（Go/Rust 服务、Java/Rust SDK）不迁移。迁移前需核对前端无 scope `*-services@1.10.1` 与 infra `@idevance/*@1.9.0` 的行为差异（以差异审查后确定的 canonical 行为为准）。

## 4. 目标 Workspace 结构

```text
ai-pm-frontend/
├── apps/
│   └── web/                         # 官方 AI-PM Web Client（Vue 3）
├── packages/
│   ├── ai-pm-contracts/             # @idevance/ai-pm-contracts
│   ├── ai-pm-sdk/                   # @idevance/ai-pm-sdk
│   ├── ai-pm-vue/                   # @idevance/ai-pm-vue
│   ├── infra-contracts/             # @idevance/infra-contracts
│   └── infra-sdk/                   # @idevance/infra-sdk
├── docs/
│   ├── architecture/                # 本仓库前端本地实现说明（非项目级权威）
│   ├── sdk/                         # SDK 使用/接口文档（后续阶段）
│   └── integration/                 # 集成说明（后续阶段）
├── pnpm-workspace.yaml
├── package.json
└── pnpm-lock.yaml
```

过渡期兼容说明（不要求为了目录结构强行拆分）：

- 现状根应用暂位于仓库根；Phase 1 再迁入 `apps/web`，在此之前不得伪称结构已完成。
- 现有 `packages/contracts`、`packages/http`、`packages/sem-ops-client` 为过渡资产：
  - `packages/contracts`（`@idevance/contracts@1.8.1`）为旧快照，Phase 2 由 `infra-contracts` / `ai-pm-contracts` 取代并淘汰；infra 同名 `@idevance/contracts@1.9.0` 已由 Owner 决定废弃。
  - `packages/http` 保留为 `apps/web` 的**可选内部适配器**（用于复用现有单飞刷新/错误文案），不进入公开 SDK 的必需依赖；Phase 1/4 合并 infra `@idevance/http@1.9.0` 与前端 `@idevance/http@1.8.1` 为单一内部包，是否最终公开发布另行确认。
  - `infra/sdk` 的 4 个 `@idevance/*-services@1.9.0` 按 Owner 决定迁入 `packages/infra-sdk`（命名空间导出），infra 所有 npm package 迁入 `ai-pm-frontend`；旧包名不发布兼容转发包（Owner 已按推荐确认），仅 deprecated 指向新包。
  - `packages/sem-ops-client` 是协议 `IVP-SEM-OPS-001` 的 vendored 客户端，暂不纳入本次 5 包；是否统一到 `@idevance/` scope 另行治理。
- `docs/` 新目录在 Phase 1 引入；本规划文档按治理规则落在 `dev-ai-om` 中央架构目录，不复制到前端仓库形成第二权威。

## 5. Package 职责（概要）

| Package | 核心职责 | 关键约束 |
|---|---|---|
| `ai-pm-contracts` | AI-PM 公开 Domain Types、请求/响应 DTO、枚举、错误契约、状态模型、事件类型（若有） | 纯 TypeScript；无 Vue、无 HTTP、无运行期业务逻辑；不得暴露后端内部实现类型；以 ai-pm provider 契约为真源 |
| `ai-pm-sdk` | 框架无关 AI-PM API Client：Projects/Products/Teams、Goal Chat、项目 Conversation/Context/带人类门的动作、错误模型、请求生命周期、幂等与取消 | 不依赖 Vue/Pinia/DOM/localStorage；不做授权与审批安全判断；不包含 UI/样式；V1 不依赖 `infra-sdk` |
| `ai-pm-vue` | Vue 3 集成：plugin、provide/inject、composables、响应式状态与生命周期桥接 | 只依赖 `ai-pm-sdk`/`ai-pm-contracts` + `vue` peer；不得复制业务规则；不得强制 Pinia |
| `infra-contracts` | Infra 公开契约：Identity/Authorization/Org Units/Roles/Permissions/Audit/Notification/File 及错误码 | 契约真源为 infra `contracts/` 与 OpenAPI；包构建/版本/发布归 `ai-pm-frontend` workspace；不得依赖 AI-PM |
| `infra-sdk` | 框架无关 Infra 集成：`iam`、`audit`、`notifications`、`file`（仅 Node 服务端子路径）等命名空间 | 源码由 infra npm 包迁入，保留既有行为与安全边界；独立于 AI-PM；不得反向依赖；IAM 身份/组织/角色可复用，membership 不冒充 AI-PM 的 Team/Product/Project 成员 |
| `apps/web` | 官方 Vue 3 Web Client：页面、组件、路由、交互、页面级状态 | 业务 HTTP 逐步经 SDK 完成；保留现有 Vue 3 与自研公共组件决策；不引入 React |

领域边界与禁止依赖详见 `PACKAGE-BOUNDARIES.md`。

## 6. 最终依赖关系

```text
                         apps/web
                  ┌─────────┼─────────────┐
                  ▼         ▼             ▼
             ai-pm-vue   infra-sdk   (可选) @idevance/http 适配器
                  │         │
                  ▼         ▼
              ai-pm-sdk  infra-contracts
                  │
                  ▼
          ai-pm-contracts

其他应用 ──► ai-pm-sdk ──► ai-pm-contracts
AI Agent ──► ai-pm-sdk ──► ai-pm-contracts        （受后端 principal 能力限制，见后端映射）
其他 Idevance 产品 ──► infra-sdk ──► infra-contracts
```

硬性规则：

1. `ai-pm-contracts` 不依赖任何 SDK（也不依赖 `infra-sdk`）。
2. `ai-pm-sdk` 不依赖 Vue / Pinia / 浏览器专属 API；可在 Node ≥ 18 与浏览器运行。
3. `ai-pm-vue` 必须以 `ai-pm-sdk` 为基础，不得重新实现一套 AI-PM 业务逻辑。
4. `infra-sdk` 不依赖 AI-PM 任何包；如未来 `ai-pm-sdk` 需要直接复用 infra 能力，只能 `ai-pm-sdk → infra-sdk` 单向，且需重新评估安装体积与版本耦合（V1 不启用）。
5. `apps/web` 可依赖 `ai-pm-vue`、`ai-pm-sdk`、`ai-pm-contracts`、`infra-sdk`、`infra-contracts` 与过渡期内部适配器。
6. 禁止循环依赖；`packages/*` 之间的依赖只能通过 `package.json` 的 `workspace:*` 与 `exports` 公开入口，不允许跨包相对路径 `../../packages/...`。
7. 后端内部 Rust 类型、内部表结构、SQL 行模型不得直接成为公开契约；公开契约必须由 provider 的正式 API 契约支撑，并经 consumer 侧契约测试验证。

## 7. 必须继承的 AI-PM 领域约束（与现状交叉核验）

| 领域约束 | 目标架构中的表达 | 后端核验结论（@ `05cbe10f`） |
|---|---|---|
| Goal Chat 必须选择 Project 或 Product | `GoalChatCreateInput.ownerScope: { kind: 'project' \| 'product'; id: string }`，SDK 不做自动推断 | `IMPLEMENTED`：DB CHECK `(owner_project_id IS NOT NULL) <> (owner_product_id IS NOT NULL)`；`ensure_scope_access` 按 scope 鉴权；Product-scope 仅允许交互人类通道 + active human + Product Member |
| Goal Chat 与 Conversation 不是同一业务对象 | SDK 分设 `goalChats` 与 `projectConversations` 两个资源域；不提供 `goalChats.conversationId` 假关联 | `IMPLEMENTED`：Goal Chat 独立 schema `goal_chat`，注释明确不采用旧 `ai.conversation`；项目 `Conversation` 走 `/v1/pm/projects/{project_id}/conversations` 且归属创建 principal |
| 已关闭 Goal Chat 只读 | SDK 仅暴露状态与服务端错误，不缓存"可写"判断作为安全依据 | `PARTIALLY_IMPLEMENTED`：多数写入口校验 `status == active`，否则 409 `goal_chat_not_active`；`retain_output` 仅拒绝 `cancelled`（允许 `completed`）；`create_handoff` 要求 `completed` |
| 未产生 KB/PC/ProjC 或使用记录（WP/Task）才可继续写入 | 作为产品约束记录在契约与文档；SDK 无本地判定 | **未实现 / 未接线**：`mark_handoff_submitted` 只更新 handoff `state='submitted'`；未发现 Goal Chat 与 Work Package/Task/KB/PC/ProjC 使用记录联动或自动冻结；Candidate Intake 接收端未实现 |
| Context Panel 是本次 Goal Chat 上下文 | Goal Chat 通过 `workspace`/`messages`/输出来源表达；不提供跨 Goal Chat 的全局上下文容器 | Goal Chat 有 `subjects`、`workspace(outputs,cognition,goals)`、输出 `sources: string[]`；V0.4 方向为显式 Context Reference / Context Manifest。项目 Conversation 的 `context-items` 是另一套附着对象读面，当前与 Goal Chat 无绑定端点 |
| AI 不能批准自己的 Proposal；Human Gate 由后端强制 | SDK 仅提供操作方法与错误/状态表达；UI 不做授权兜底 | `IMPLEMENTED`（抽查）：`require_human` / `require_human_conn` 按 `core.principal.kind='human'` 判定，`pm_writes::decide_handler`（审批决定）调用 `require_human_decision_context` 且先于写入；交互回复要求 human principal；Goal Chat 入口要求 DB 核验 active human |

## 8. 契约、版本与发布目标

- **契约真源**：provider-owned。`infra-contracts` 以 infra `contracts/*.yaml` + 服务 OpenAPI 为真源，但 TS 包构建/同步/发布统一在 `ai-pm-frontend` workspace（infra 不再发布 TS npm 包）；`ai-pm-contracts` 需先由 AI-PM 后端补齐可提交的契约源（OpenAPI 或等价的 provider-owned schema），在此之前只能先覆盖已有稳定、代码证据充分的子集，不得把前端手写类型冒充权威。
- **旧包处置**：`@idevance/contracts@1.9.0` 按 Owner 决定废弃；`@idevance/contracts@1.8.1` 前端快照同步淘汰；`@idevance/iam-services`/`audit-services`/`notification-services`/`file-services@1.9.0` 作为 infra npm 包迁入 `ai-pm-frontend` 并归并到 `@idevance/infra-sdk`（保留行为），旧包名停止作为主发布目标（兼容转发策略待 Q5 确认）。
- **版本**：5 个包独立 `package.json`、独立 SemVer；ESM + `exports` + `types` 声明输出；`ai-pm-vue` 的 `vue` 为 `peerDependencies`；各包 `sideEffects: false`（除确有副作用的入口）以支持 tree-shaking。
- **发布**：先支持 workspace 内使用与独立构建/测试；Phase 7 通过 `pnpm pack` + 仓库外最小消费者安装验证，再评估私有 registry / npm 发布，发布前需单独授权。当前 Phase 0 不发布、不实际发包、不执行 registry deprecated 标记操作。
- **协议治理（TB-006）**：SDK 对外的 HTTP 消费边界目前对应 `IVP-AI-PM-HTTP-001`（现有 API，待提取到路由级）与 `IVP-LMMS-SERVICE-APIS-001` / IAM/Audit/Notification/File 子协议；若 SDK 形成新的对外可观察契约，须由项目控制会话评估是否升级/新增协议。本规划不改 `protocol/**`，也不声称相关协议已批准新版本。

## 9. 不在本次范围内

- 不迁移任何页面/API 实现，不创建空 Package 作为架构成果。
- 不修改 `ai-pm` / `infra` / `ai-pm-frontend` 的业务代码、API、迁移、运行时。
- 不改变 Vue 3 作为唯一主线前端（DEV-决策-031/032），不引入 React。
- 不裁定 V0.4 Goal Chat 物理模型/HTTP 契约，不替产品负责人批准任何待决项。
- 不启用 CI、不发布 npm/私有 registry 包。

## 10. 完成判据

- [x] 完成三仓现状调查并固定基线 SHA、分支与证据文件路径
- [x] 给出目标 Workspace 结构、Package 职责与单向依赖
- [x] 将 Goal Chat / Conversation / Context / Human Gate 约束逐条与后端源码交叉核验并记录差异
- [x] 交付 6 份规划文档及索引（见 `README.md`）
- [x] 产品负责人接受架构与关键决策（Owner 2026-12-27，Q1）
- [ ] 另行授权 Phase 1 实施（尚未授权）

**最终状态：`ARCHITECTURE ACCEPTED (2026-12-27) / PHASE IMPLEMENTATION NOT YET AUTHORIZED`**