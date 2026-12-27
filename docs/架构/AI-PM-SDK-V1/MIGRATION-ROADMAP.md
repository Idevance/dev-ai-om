# AI-PM SDK V1 — 实施路线图

- 文档状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权，本文档本身不授权任何 Phase）**
- 日期：2026-12-27
- 重要：本文件只做实施规划。**Phase 0 之外均未获实施授权；不得将本路线图视为已批准的代码迁移计划。**
- 所有阶段遵循：先有输入条件与契约，再实施；每阶段可独立验收、独立回滚；不跨阶段搭车扩展范围。
- 工作量数值为**粗略估算（人日，含评审/测试，不含跨团队等待）**，不是承诺；实际以任务契约评估为准。

## 1. 路线总览与依赖

| 阶段 | 名称 | 前置依赖 | 估算（人日） | 可独立验收 | 当前状态 |
|---|---|---|---|---|---|
| Phase 0 | Architecture & Backend Capability Assessment | — | 已完成（本次） | 是（文档评审） | **已完成：Owner 2026-12-27 接受架构（Q1）** |
| Phase 1 | pnpm Workspace Foundation | Phase 0 接受；CI/本地门禁口径确认 | 2–4 | 是 | 未授权 |
| Phase 2 | Contracts Extraction | Phase 1；AI-PM provider 契约源；infra 契约生成源与迁移清单确认 | 5–10（不含后端补契约工时） | 是 | 未授权 |
| Phase 3 | AI-PM Core SDK | Phase 2（至少稳定域契约）；Phase 3B Goal Chat 另需 V0.4 HTTP 契约接受 | 8–15（3A 稳定域 5–8；3B Goal Chat 3–7） | 是（3A/3B 可拆分验收） | 未授权 |
| Phase 4 | Infra SDK（含 infra npm 包迁入） | Phase 1；infra 提供 npm 源码与行为基线；`config/prue` 归属可暂不阻塞 | 6–10 | 是 | 未授权 |
| Phase 5 | Vue SDK | Phase 3A（3B 可后补）+ Phase 4（若同时包装 infra UI 才需要） | 4–7 | 是 | 未授权 |
| Phase 6 | Official Web Client Migration | Phase 3、4、5；apps/web 已在 Phase 1 就位 | 10–20（按域分批） | 是（按域） | 未授权 |
| Phase 7 | Independent Package Build & Release Validation | Phase 2–5 包可用；CI 或本地等价门禁；发布 dry-run 授权 | 3–5 | 是 | 未授权 |

关键顺序调整（相对任务推荐顺序）：

- **Phase 3 拆为 3A（稳定域：Projects/Products/Teams/旧项目 Conversation/Context/Actions）与 3B（Goal Chat）**：Goal Chat 等 V0.4 契约接受后再稳定，避免在过渡物理模型上返工。
- **Phase 4 可与 Phase 3 并行**：`infra-sdk` 不依赖 AI-PM，只需 infra 提供 npm 源码与行为基线；但不得因并行削弱各包独立验收。
- Phase 2 的 AI-PM 契约生成依赖后端契约源，属于跨仓库前置条件；若后端未提供，应在 Phase 2 任务中明确"仅先建立 infra-contracts + 稳定子域手写公开投影并标注非权威"或暂停，不得悄悄手写全部 DTO。

## 2. Phase 0 — Architecture & Backend Capability Assessment

- 输入条件：`dev-ai-om` 治理文档、三仓基线 SHA、协议目录与登记册。
- 工作范围：现状调查、目标架构、包边界、SDK API 设计、后端能力映射、迁移路线、架构决策与待决问题。
- 不包含：任何代码/配置/依赖/API/数据库修改；不发布包；不修改 `protocol/**`。
- 交付物：`docs/架构/AI-PM-SDK-V1/` 下 6 份文档 + `README.md` 索引 + `docs/架构/README.md` 链接更新。
- 测试要求：文档交叉引用完整；SHA、文件路径、状态标签可核对；不出现"已实现"但无源码证据的断言。
- 验收标准：6 份文档经产品负责人审阅并接受；Q1–Q10 已获 Owner 答复并记录；架构状态为 `ARCHITECTURE ACCEPTED (2026-12-27)`；Phase 1+ 尚未授权。
- 回滚策略：文档提交可整体 revert；不影响任何运行时。

## 3. Phase 1 — pnpm Workspace Foundation

- 输入条件：Phase 0 接受（已完成）；**Owner 已决定 CI 保持暂停、等待重启（Q8）**，本阶段及后续阶段采用"本地全量门禁 + exact SHA"验收，不启用/不新建 workflow；`ai-pm-frontend` 最新 main；Phase 1 需另行授权。
- 工作范围：
  1. 将根 Vue 应用迁入 `apps/web`（Vite 根、`index.html`、`src/`、`public/`、`build/`、`docker/`、`scripts/` 中仅 web 相关的部分、`e2e/` 等按依赖明确归属），根 `package.json` 改为 workspace 根脚本与公共 devDependencies。
  2. `pnpm-workspace.yaml` 改为 `apps/*`、`packages/*`（过渡期保留现有 3 个包位置或一并归位，需在任务中选定并一次完成）。
  3. 建立共享 `tsconfig.base.json`、统一构建/类型/测试脚本、包依赖边界规则（ESLint/脚本/依赖图检查）。
  4. 在 `apps/web` 保留原有 `@/` 别名、Vite 配置、环境变量与构建产物路径或更新部署配置引用（需核对 `docker/` 与外部部署脚本）。
  5. 建立 `docs/{architecture,sdk,integration}` 占位与 README（不复制 `dev-ai-om` 权威内容）。
- 不包含：不提取契约/SDK 代码；不改页面行为、路由、状态、API 调用、UI 样式；不升级依赖（除非构建必需且单列说明）；不启用/修改语义化发布。
- 交付物：可运行的 workspace 结构；成功的 `pnpm install`、`typecheck`、`build`、`test:unit`、`lint`、`check:ui-*`；迁移说明与部署路径核对表。
- 测试要求：
  - 全部现有门禁与 Phase 0 基线一致通过：`pnpm typecheck`、`pnpm test:unit`（基线 275 文件 / 1974 用例，零回归）、`pnpm lint`、`check:ui-states/buttons/inputs/tables`、`check:prism-tokens`、`check:i18n`、`pnpm build`。
  - 包构建顺序验证（`build:packages` 等）；对 `apps/web` 启动 dev 做冒烟（登录/首页/一个 API 页面）。
- 验收标准：目录符合目标 workspace 顶层结构；无业务逻辑 diff（除路径/配置）；所有本地门禁通过并记录 exact HEAD；`docker` 构建上下文与镜像构建说明核对通过（如可本地验证）。
- 回滚策略：单提交/独立 PR 可 revert 回根应用结构；因无行为改动，回滚风险低；保留迁移前后脚本对照。

## 4. Phase 2 — Contracts Extraction

- 输入条件：
  - Phase 1 完成。
  - AI-PM 后端提供或确认 provider-owned 契约源（OpenAPI 3.1 / JSON Schema + 生成脚本）；若未提供，本阶段对 AI-PM 部分只允许先落"已冻结的稳定子域投影 + 明确 TODO"，或等待后端任务。
  - Infra 契约来源与生成输入可用（infra 仓库 `contracts/*.yaml` 与服务 OpenAPI 作为 provider 真源，不再由 infra 发布 npm 包）；`@idevance/contracts@1.9.0` 废弃与 registry deprecated 标记的执行责任/发布流程明确；`config/prue` 归属确认（不阻塞 iam/audit/notification/file 部分）。
  - 目标包名已由 Owner 确认：`@idevance/ai-pm-contracts`、`@idevance/infra-contracts`（复数 `contracts`，领域前缀区分）。
- 工作范围：
  1. 建立 `packages/infra-contracts`（在 `ai-pm-frontend` workspace）：从 infra 仓库 `contracts/`（error-codes/permissions/events）与各服务 OpenAPI 同步/生成类型、错误码、权限码；提供漂移检查脚本；infra 保留契约真源，前端不再依赖旧 `@idevance/contracts@1.9.0`。
  2. 建立 `packages/ai-pm-contracts`：先落稳定域（已确认的 `projects/products/teams` 等公开模型、错误基础类型、分页模型）；Goal Chat 模型仅在 V0.4 HTTP 契约接受/登记后进入（或先放 `/experimental` 子路径并标注不稳定）。
  3. 处理旧 `packages/contracts`（`@idevance/contracts@1.8.1`）与 infra `@idevance/contracts@1.9.0`：Owner 已决定废弃 infra 1.9.0；将现有引用逐步切换到新包（或临时再导出层）；不得保留两份互相竞争的同名 `@idevance/contracts` 生成源；不发布新的 `@idevance/contracts` 版本。
  4. 建立契约测试基线：schema 校验样例、版本映射说明。
- 不包含：不实现 HTTP SDK 逻辑；不改页面；不发布包（包括不实际执行 registry `npm deprecate`，该动作由发布流程在获得凭据/授权后执行）；不修改后端仓库；不迁移非 npm 资产（Go/Rust 服务、Java/Rust SDK 等）；infra 的 private workspace 包按 Owner 决定纳入 `ai-pm-frontend` 迁移范围（不属于公开 SDK 五包，具体落点在实施阶段确定）。
- 交付物：`ai-pm-contracts`、`infra-contracts` 两个可独立 `typecheck/build/test` 的包；生成/漂移检查脚本与文档；旧包去留决策落地记录。
- 测试要求：包构建生成 `.d.ts` 且 `exports` 可解析；漂移检查在人为改动生成物时失败；消费样例（类型级）编译通过；禁止依赖检查通过（contracts 无 SDK/Vue 依赖）。
- 验收标准：新契约包可独立构建测试；旧 `@idevance/contracts`（前端 1.8.1 与 infra 1.9.0）不再作为生成真源/消费目标，替代指引清晰；无 provider 契约支撑的类型未冒充权威（有显式标记与缺口记录）。
- 工作量：5–10 人日（不含后端补契约工时）。

## 5. Phase 3 — AI-PM Core SDK

### Phase 3A — 稳定域 SDK

- 输入条件：Phase 2 完成（至少稳定域契约与 `ai-pm-contracts` 可用）；`ai-pm` 契约源确认；apps/web 认证适配方案确认（`AuthProvider` 接口冻结）。
- 工作范围：
  1. 建立 `packages/ai-pm-sdk`：`createAiPmClient`、`AuthProvider`、transport（默认 fetch + 可注入）、错误归一化、请求生命周期、Abort、分页、幂等键透传。
  2. 实现稳定域资源：`projects`、`products`、`teams` 读能力（按契约范围）；旧项目 `projectConversations`、`contextItems`、`interactions`、`contextCandidates`（读+经确认的写）；`approvals`/`interactions.respond` 等 human-gated 操作入口（如契约已确认）。
  3. 单元测试与契约测试：错误信封双兼容、401 单次刷新、幂等、Abort、分页游标；consumer-driven 契约校验。
  4. `apps/web` 中先以**不改页面**的适配层试点 1–2 个低风险域（如 projects 列表或 contextItems），`src/api/*` 内部转发 SDK，对比响应等价。
- 不包含：不实现 Goal Chat 稳定域（3B）；不实现 Vue composables；不删除现有 `src/api` 模块；不重写 Pinia store；不改后端。
- 交付物：`@idevance/ai-pm-sdk` 包（3A 范围）+ 测试 + `docs/sdk/` 初始使用说明 + web 试点适配提交。
- 测试要求：包单测/契约测试通过；`pnpm why`/静态扫描确认无 Vue/Pinia/DOM/axios 硬依赖；web 试点域现有单测与全量门禁通过（若涉及）。
- 验收标准：外部最小 TS 示例仅安装该包即可编译并调用（mock server 验证）；SDK 能正确暴露后端 401/403/404/409；web 试点无行为回归。
- 工作量：5–8 人日（不含后端契约源开发）。

### Phase 3B — Goal Chat SDK（实验→稳定）

- 输入条件（硬门禁）：
  - V0.4 领域语义已获 Owner 接受（accepted candidate，2026-12-27；当前保存在 `docs/dev-task-173-minor-remediation` 分支，合入 main 的状态以任务登记为准）；Vue 3 UI 规范 V2.1 已 Owner-accepted 并合并入 main；
  - **V0.4 HTTP 契约修订轮 6 的 accepted baseline blob `ba3af590…` 已获 Owner 接受（候选文档自身仍标 DRAFT）；中央 `IVP-AI-PM-HTTP-001` 增量完成整合/登记（当前 PROPOSAL/DRAFT）；`ai-pm` 侧（DEV-TASK-176 已激活）落地相应 API 或提供可验证测试实例**；
  - `DEV-TASK-177` 的激活门满足（当前仍 `Proposed / Not Authorized`；或明确由本任务承担 SDK 侧契约验证）。
  - 此前不得启动 3B 稳定实现；如业务急切，只能以 `/experimental` 子路径按当前主线实现并明确"可能随 V0.4 破坏性变更"。
- 工作范围：
  1. 依据 V0.4 正式 HTTP 契约实现 `goalChats` 资源（讨论/主体/消息/当前方向/最终结论/显式引用/输出/执行等以契约为准），不再以当前 MainConversation/Subject 过渡模型硬编码为稳定 API。
  2. 幂等键、并发冲突、只读/废除状态、human-only 错误的 SDK 表达（不自行判定安全）。
  3. 契约测试覆盖：创建 scope 二选一、非 active 写拒绝、completed handoff 前置、human gate 403、游标/分页、幂等重放。
  4. 对 3A 已发布接口保持向后兼容；若与 3A 中 `projectConversations` 有交集，保持两个资源域分离。
- 不包含：不实现后端 V0.4；不修改协议文件（增量由项目控制会话整合）；不实现前端 Goal Chat V0.4 UI（属 DEV-TASK-177 或独立任务）；不虚构 Conversation 统一层。
- 交付物：Goal Chat SDK 稳定入口（在 V0.4 契约接受后）+ 契约/集成测试 + 文档；若走实验路径则交付 experimental 入口与风险声明。
- 测试要求：对 V0.4 测试实例（或提供方契约样例）跑通 Goal Chat 核心路径与拒绝路径；类型与契约零漂移。
- 验收标准：SDK 使用示例与正式契约一致（包括不再出现不存在的 `subject` 创建字段/`conversationId`）；只读与 human gate 行为由后端错误如实呈现；文档明确安全边界。
- 工作量：3–7 人日（取决于 V0.4 契约复杂度；迁移旧模型返工风险已通过门禁规避）。
- 回滚策略：3B 独立子路径/版本发布；未稳定前可整体撤回 experimental 导出；3A 不受影响。

## 6. Phase 4 — Infra SDK（含 infra npm 包迁入）

- 输入条件：
  - Phase 1；**Owner 已决定 infra 仓库所有 npm package 从 `Idevance/infra` 迁入 `Idevance/ai-pm-frontend`**（公开发布包：`@idevance/iam-services`、`audit-services`、`notification-services`、`file-services@1.9.0`、`@idevance/http@1.9.0`、`@idevance/contracts@1.9.0`（废弃）；private workspace 包：`@idevance/cli`、`docs-site`、`token-server`、`e2e` 等；保持 private 包不发布）。
  - infra 提供 npm 源码迁移清单与行为基线；确认无 scope `*-services@1.10.1` 与 infra `@idevance/*@1.9.0` 的差异基线（以哪一版行为为准）；确认 `config-services`/`prue-services` 归属；`infra-contracts`（Phase 2）可用。可与 Phase 3 并行。
- 工作范围：
  1. 建立 `packages/infra-sdk`（在 `ai-pm-frontend` workspace）：将迁入的 iam/audit/notification/file 客户端源码整合为命名空间 `iam`/`audit`/`notifications`/`file`，提供 `createInfraClient`、`AuthProvider` 适配、统一错误类型（保留服务 `code`/`request_id`）；**保留既有客户端行为与安全边界，不重写业务逻辑**；不把旧 npm 包名作为运行期依赖。
  2. 合并 `@idevance/http`：将 infra `@idevance/http@1.9.0` 与前端 `@idevance/http@1.8.1` 合并为单一内部包（差异核对后择一/兼容），供 `apps/web` 与 SDK transport 适配使用；V1 不作为公开 SDK 五包之一（是否公开发布另行确认）。
  3. `file` 仅 Node 服务端子路径导出，保留既有协议限制（`aud=file-service` service-jwt、Node 22+），明确浏览器 import 禁止策略。
  4. 不暴露 `membership-bootstrap` 内部接口；不新增 Organization/Membership/Storage 假服务。
  5. 处理旧 npm 包收口：infra 停止发布 TS npm 包；旧包名是否发布 deprecated 兼容转发包按 Owner 决策（Q5-1）；若不发布，文档给出迁移指引；如发布，转发包只做 re-export 并标记 deprecated。
  6. 前端 IAM/audit/notification 包装层试点切换至 `infra-sdk`（先并行验证再替换无 scope `*-services@1.10.1`）；`config/prue` 未确认前保持现状。
- 不包含：不重写 infra 服务或既有客户端业务逻辑；`config/prue` 保持现状并查明归属前不纳入；不改 infra 服务源码/数据库（只迁出 npm 包源码并调整 manifest/ownership；非 npm 资产不迁移）；不发布 npm（除非单独授权）；不迁移 Java/Rust SDK；不发布旧包名的兼容转发包（Owner 按推荐确认）。
- 交付物：`@idevance/infra-sdk` 包 + 命名空间导出 + `file` 子路径环境守卫 + 测试 + 文档；合并后的内部 `@idevance/http`；旧包 deprecated/迁移指引；前端试点提交。
- 测试要求：包单测/类型构建；浏览器构建产物静态检查不包含 `file` Node 专属模块；禁止依赖检查（无 AI-PM/Vue）；与现有 web 认证单飞刷新协同冒烟（401 刷新一次）；对 1.10.1 vs 1.9.0 行为差异做回归测试/清单确认。
- 验收标准：外部 Node/浏览器消费者可独立导入 `iam/audit/notifications`；`file` 仅服务端可用且鉴权语义与现有 SDK 一致；`infra-sdk` 不再依赖旧 `@idevance/*-services` 运行期包；`@idevance/http` 合并后 web 行为一致；旧包退出路径/迁移指引明确。
- 工作量：6–10 人日（含源码迁入、行为差异核对与合并；不含 infra 服务侧改动）。
- 回滚策略：迁移按客户端分批，旧前端无 scope 依赖与新包并行验证，可逐域切回；旧包停止发布前保留现有 lockfile 可构建；`@idevance/http` 合并先并行比较再切换。

## 7. Phase 5 — Vue SDK

- 输入条件：Phase 3A 稳定 SDK 可用（3B 可随后补 Goal Chat composables）；Phase 1 的 Vue 3 版本与兼容范围确认；是否保留 Pinia 仅作为 web 侧状态层已明确。
- 工作范围：
  1. 建立 `packages/ai-pm-vue`：`createAiPmVue({client})` 插件 + injection key；`useAiPmClient`；`useAiPmQuery`/`useAiPmMutation` 基础组合式函数；按域 composables（projects/products/teams/projectConversations/contextItems/approvals 等；3B 后补 goalChats）。
  2. 生命周期：组件卸载 abort、响应式状态、显式 refresh/abort；错误保留 `AiPmError` 类型；不隐式轮询/缓存。
  3. 单元测试（Vue Test Utils 或等价）+ 在 `apps/web` 一个页面试用并保持原行为。
- 不包含：不引入/复制业务规则；不强制 Pinia；不包含页面级 UI/设计 Tokens；不替换公共组件体系；不改 Goal Chat UI（V0.4 任务另属）。
- 交付物：`@idevance/ai-pm-vue` 包 + composables + 测试 + 使用文档；web 试点示例。
- 测试要求：`vue` 为 peer 依赖；包单测覆盖 loading/error/abort/refresh/并发切换；web 全量门禁通过（若合并试点）。
- 验收标准：composables 仅调用 SDK；注入缺失有明确错误；web 试点行为等价且可卸载取消在途请求。
- 工作量：4–7 人日。
- 回滚策略：独立包；web 试点单提交可回退到直接调用 SDK 或旧 API。

## 8. Phase 6 — Official Web Client Migration

- 输入条件：Phase 1（apps/web）、Phase 3A/3B、Phase 4、Phase 5 完成；各域契约测试通过；Owner 批准迁移范围与批次。
- 工作范围（按域分批，建议顺序）：
  1. 基础设施与认证：确认 `apps/web` 的 `AuthProvider` 适配复用现有 `session.ts` 单飞刷新；错误提示映射保留 web 侧中文文案。
  2. 稳定读域：`projects`、`products`、`teams` → `src/api/*` 适配层改调 `ai-pm-sdk`；页面不变。
  3. Context/Actions：`contextItems`、`interactions`、`contextCandidates`、审批 decide 入口 → SDK；UI 中人工门提示只依据后端错误。
  4. Goal Chat：在 V0.4 正式契约与对应前端/模块边界确定后迁移；旧 Alpha Goal Chat 实现不得在无批准迁移方案下直接删除（遵守 `DEV-TASK-177` 约束）。
  5. Infra 包装：`src/api/base/iam|file|audit|notification|config` 按 Phase 4 结果切换；`config/prue` 未确认前保持不动。
  6. 清理：域迁移验收后删除 `src/api/*` 中重复业务规则与直接 URL 拼接（仅保留必要适配）；任何删除在对应域全量测试通过后单独提交。
- 不包含：不改 UI 设计/公共组件；不改后端；不改变现有路由/IA（UI 架构变更另属任务）；不一次性删除所有旧 API 模块；不处理 Goal Chat V0.4 新 UI（属 DEV-TASK-177 等）。
- 交付物：按域的迁移提交（每个提交可用；建议每域独立），`docs/integration/` 迁移记录，更新 `src/api` 适配说明。
- 测试要求：每域迁移前后：该域相关单测 + 全量 `test:unit`、`typecheck`、`lint`、`check:ui-*`、`build`；涉及 API 语义的域（Goal Chat/审批/Context）跑契约/集成冒烟（如有测试环境授权）；e2e smoke（如可运行）。
- 验收标准：每个域页面行为无回归；`apps/web` 页面源码无新增直接 HTTP；`src/api` 之外 0 处直接 HTTP；迁移记录可追溯；未迁移域仍保持原状可用。
- 工作量：10–20 人日（取决于批次数与 Goal Chat V0.4 落地时间；不含 V0.4 UI 重写）。
- 回滚策略：按域拆提交/开关；适配层保留旧实现一个验收周期后可回退；不一次性删除原模块直到该域验证通过。

## 9. Phase 7 — Independent Package Build & Release Validation

- 输入条件：Phase 2–5 完成；各包 API 稳定（Goal Chat 稳定导出需 3B 完成）；发布流程与 registry 归属由 Owner 确认；是否启用 CI 决定已记录。
- 工作范围：
  1. 独立构建：每包 `pnpm --filter <pkg> build` 产出 ESM + `.d.ts`；检查 `exports`/`types`/`files`/`sideEffects`。
  2. 独立测试：包内单测/契约测试不依赖其他包源码（或按声明的 workspace 依赖构建产物）。
  3. 外部消费者验证：在仓库外临时目录 `pnpm pack` 安装各包（npm/私有 registry dry-run 或本地 tarball），用最小 TS 工程（浏览器 SDK + Node 服务端 file 子路径）类型检查和 smoke。
  4. 发布验证（不实际公开发布，除非另行授权）：版本号、变更日志、发布顺序（contracts → sdks → vue）、registry 认证流程演练；tree-shaking 产物大小/内容检查（core SDK 无 Vue/DOM）。
  5. 更新发布 runbook 与 SemVer 策略文档。
- 不包含：不实际发布到 npm/私有 registry（需单独授权）；不为发版更改业务 API；不绕过 CI/门禁；不将实验性 Goal Chat 入口冒充稳定版。
- 交付物：独立构建/测试/打包验证报告（含 exact SHA、产物清单、安装验证命令与结果）；发布 runbook；各包初始版本号表。
- 测试要求：仓库外最小消费者编译通过并运行 mock 调用；`npm pack` 产物清单无内部文件泄漏；Node/browser 条件导出验证；边界扫描通过。
- 验收标准：所有目标包可脱离 `ai-pm-frontend` 仓库安装使用（本地 tarball 或私有 registry dry-run）；版本与依赖声明正确；无循环/禁止依赖；发布前检查清单全部通过。
- 回滚策略：未真正发布前无运行时回滚需求；如已授权发布，按 SemVer 发布新 patch/minor 或 deprecate，不覆盖已发布版本。

## 10. 跨阶段风险与缓解

| 风险 | 影响 | 缓解 |
|---|---|---|
| Goal Chat V0.4 HTTP 契约/协议增量未定（领域语义已 Owner-accepted candidate） | 3B 返工、错误契约固化 | Phase 3 拆分 3A/3B；3B 硬门禁（HTTP 契约复核接受/登记 + DEV-TASK-176 API 落地 + DEV-TASK-177 激活门）；先 `/experimental` |
| AI-PM 无 provider 契约源 | contracts 手写漂移、SDK 错误 | Phase 2 先补契约源或只做可验证子域；契约/漂移测试；不将手写类型称权威 |
| `@idevance/contracts` 同名冲突与版本漂移（Owner 已决定废弃 1.9.0） | 发包失败/消费者装错包 | 停止向 `@idevance/contracts` 发布新版本；`ai-pm-contracts`/`infra-contracts` 分立；registry deprecated 标记由发布流程执行；前端旧 1.8.1 快照替换后删除 |
| 前端无 scope 依赖 1.10.1 与 infra 1.9.0 差异（Owner 已决定迁入 `ai-pm-frontend`） | infra-sdk 行为回退或前端回归 | Phase 4 先 diff/行为基线确认，迁入源码保留行为，分批替换并并行验证；旧包名兼容策略由 Owner 确认 |
| CI 暂停（Owner 决定保持暂停待重启） | 回归难以及时发现 | 继续"本地全量门禁 + exact SHA"；每阶段固定 exact SHA 跑全量脚本；CI 重启另议 |
| 产品约束"使用记录冻结"缺失 | SDK 承诺超出后端能力 | 映射文档明确 `未实现`；在契约/文档中不承诺；由产品裁决后另立后端任务 |
| Agent 定位与 human-only 冲突 | 对外承诺无法落地 | Owner 已按推荐决策（Q4）：V1 SDK 不绕过 human gate；如要 Agent 使用 Goal Chat，先做身份/审计设计 |
| 迁移批次过大 | 页面回归难定位 | 按域小步、保持页面导入不变、每域独立验证与回滚 |
| 文档/契约与实现漂移 | 长期维护成本 | provider-owned + 生成 + 漂移检查；`docs/sdk` 尽量由类型生成 |

## 11. 进入实施的硬门禁（汇总）

在 Owner 明确接受本规划并单独授权具体任务之前，**不得**：

- 创建 Phase 1 的目录/依赖变更提交或移动 `apps/web`；
- 新建任何目标 `packages/*`（空包或代码）；
- 修改现有页面、API 模块、Vue 3 技术栈、公共组件体系；
- 修改 `ai-pm`/`infra` 仓库代码或 `protocol/**`；
- 启用 CI、发布 npm/私有 registry、删除旧包。

**状态：Accepted（Owner 2026-12-27 接受目标架构与 5 包边界）；Phase 1+ 实施另行授权。**