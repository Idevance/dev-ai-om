# AI-PM SDK V1 — 架构决策与待确认问题

- 文档状态：**Proposed（全部决策均为提案，待产品负责人确认）**
- 日期：2026-12-27
- 说明：这里的"决策"是**推荐方案**，用于让 Owner 明确接受/修改/拒绝；任何一条在被接受前不产生实施授权，也不得对外表述为已批准架构。

## 1. 关键决策（提案）

### SDK-AD-001 — 规划文档权威落盘于 `dev-ai-om`，实施事实留在各实现仓库

- **决定**：AI-PM SDK 目标架构与跨仓库边界作为项目级架构，写入 `Idevance/dev-ai-om` `main` 的 `docs/架构/AI-PM-SDK-V1/`；`ai-pm-frontend`、`ai-pm`、`infra` 仅作为实现证据权威。不把同一套架构复制进 `ai-pm-frontend/docs` 形成第二权威。
- **理由**：`AGENTS.md` 规定项目级架构、跨仓库设计、Owner 决策集中在 `dev-ai-om`；实现仓库只对其源码/测试/CI/运行时事实权威。
- **备选**：文档放 `ai-pm-frontend/docs/architecture/`（与实现同仓，便于前端开发者查阅）；代价是跨仓库架构出现双权威/迁移登记负担。
- **状态**：本次已按此落盘，等待 Owner 确认。

### SDK-AD-002 — 目标包保持 5 个，不额外拆包，也不制造空包

- **决定**：最终为 `apps/web` + `packages/{ai-pm-contracts, ai-pm-sdk, ai-pm-vue, infra-contracts, infra-sdk}`；不为"看起来整洁"新增包（例如单独的 transport、auth、http 包暂不进入公开五包）。
- **理由**：目标用户需求已给出 5 包边界；现有前端仅 3 个旁路包、业务集中在根应用，拆得过细会增加版本/发布耦合而无收益。
- **备选**：拆分 `ai-pm-transport`/`ai-pm-auth` 等基础包；V1 需求不足，暂不采用。
- **备注**：现有 `@idevance/http` 作为过渡资产保留在 `apps/web`（见 SDK-AD-004），不强迫并入五包。

### SDK-AD-003 — 契约包按领域拆分：`ai-pm-contracts` 与 `infra-contracts` 分立

- **决定**：
  - `infra-contracts` 只承载 infra 域错误码/权限码与 IAM/Audit/Notification/File 契约，由 infra `contracts/` + OpenAPI 生成/同步。
  - `ai-pm-contracts` 承载 AI-PM 域公开类型/DTO/错误/状态模型；不混入 infra 错误码。
  - 现有前端 `@idevance/contracts@1.8.1`（混放 infra 生成客户端 + PM 权限快照，版本落后 infra `@idevance/contracts@1.9.0`）在迁移中拆分/替代，不直接改名。
- **理由**：同名 `@idevance/contracts` 在 infra 与前端仓库各自存在不同版本与内容，作为公共包会冲突；AI-PM 与 Infra 的发布节奏与 owner 不同。
- **备选**：合并为单一 `@idevance/contracts`（由 infra 统一拥有）；无法表达 AI-PM 域模型与独立版本节奏，且当前 AI-PM 无契约源，不推荐。

### SDK-AD-004 — SDK 传输以默认 `fetch` + 可注入 transport 为准；`@idevance/http` 保留为 web 过渡适配器

- **决定**：
  - `ai-pm-sdk`/`infra-sdk` 默认使用标准 `fetch`，允许 `transport`/`fetch` 注入；不把 axios 作为必需依赖。
  - `apps/web` 继续使用 `@idevance/http` + `session.ts` 实现 token 存储、单飞刷新与错误文案，并通过 `AuthProvider` 与可选 transport 适配接入 SDK。
  - V1 中 `ai-pm-sdk` **不直接依赖 `infra-sdk`**；保留"允许单向依赖"原则供未来需要时决策。
- **理由**：外部消费者只安装 SDK 即可运行（浏览器 + Node ≥ 18）；现有单飞刷新逻辑已被多套请求共享，强行搬入 SDK 会引入 Vue/浏览器/axios 耦合；`ai-pm-sdk` 不依赖 `infra-sdk` 可减小安装面并保持 AI-PM 业务边界清晰（鉴权由 `authProvider` 抽象）。
- **备选**：
  - A. SDK 硬依赖 `@idevance/http`：复用多但外部消费者被 axios 与包发布链绑定。
  - B. `ai-pm-sdk` 直接依赖 `infra-sdk` 使用 IAM：耦合两个发布节奏；V1 不需要，鉴权抽象足够。
- **待确认**：`@idevance/http` 长期是否成为独立公共包或最终并入 `apps/web`（见 Q8）。

### SDK-AD-005 — 统一错误模型兼容两种后端信封，不静默重试写请求

- **决定**：`AiPmError` 同时解析 infra 统一信封 `{code, message, data, request_id}` 与 AI-PM 当前 `{message}` 响应；仅在 401 且宿主提供 `refreshAccessToken` 时重试一次；不自动重试写请求、不自动重试网络错误/5xx；不内置中文文案（留在 web）。`infra-sdk` 提供 `InfraError` 保留 `code/request_id`。
- **理由**：静态证据显示两类服务信封不同；自动重试可能重复提交（Goal Chat 消息虽有 `client_submission_id` 幂等，但并非所有写接口都有幂等保证，需由契约逐个确认）。
- **待后端配合**：AI-PM 契约源应逐步提供稳定 `code` 与 `request_id`（建议，不在本任务实施）。

### SDK-AD-006 — Goal Chat 与项目 Conversation 分设资源域，不伪造 `conversationId`

- **决定**：`ai-pm-sdk` 暴露 `goalChats`（`/v1/pm/goal-chats*`）与 `projectConversations`（`/v1/pm/projects/{projectId}/conversations*` 及其 `contextItems/interactions/contextCandidates`）两个独立域；**不提供** `aiPm.conversations.get(goalChat.conversationId)`，`goalChats.create` 只接受 `ownerScope`（+可选 `collaborationMode`），不接收 `subject`/`title`。
- **理由**：`ai-pm` 迁移 `0076` 明确 Goal Chat 独立建模、不复用旧 `ai.conversation`；`GoalChatView` 无 `conversationId`；`CreateGoalChatRequest` 无标题字段；前端两套 API 客户端独立。强制加统一层会让 SDK 契约与后端事实脱节。
- **备选**：SDK 内部为 Goal Chat 造统一 `Conversation` 外观（需要前端存储映射 id 或等后端暴露主会话 id）；当前缺乏后端契约与稳定 id 依据，不采用；若 V0.4 后端正式提供统一会话读模型，再按契约调整。
- **与产品原句的关系**：产品约束"Goal Chat 与 Conversation 不应被简单视为同一个业务对象"与本决定一致；"是否复用 Conversation" 在当前主线的结论是**不复用旧项目 Conversation，Goal Chat 自有会话存储**；如果产品希望统一使用体验，属于 V0.4 后端口径问题（见 Q2）。

### SDK-AD-007 — Goal Chat SDK 稳定化受 V0.4 契约门禁约束

- **决定**：在 V0.4 领域语义已接受（accepted candidate）、V0.4 HTTP 契约修订候选完成项目控制会话/Owner 复核并接受/登记（`IVP-AI-PM-HTTP-001` 增量）且进入 `ai-pm` 实现前，不将 Goal Chat 当前 MainConversation/Subject 过渡模型冻结为 `ai-pm-sdk` 稳定 API；如需先交付，只能放 `/experimental` 子路径并明确可能破坏性变更。
- **理由**：截至 2026-12-27 最新主线，DEV-TASK-177 的四道门中：V0.4 领域语义已 Owner ACCEPT（accepted candidate，尚未合入 main）、Vue 3 UI 规范已 Owner-accepted 并合并入 main（PR #70，`dc50bd8e`）；但**HTTP 契约修订候选（blob `ba3af590…`）仍为 DRAFT，中央 IVP 增量仍为 PROPOSAL/DRAFT，DEV-TASK-174 完整设计包未 COMPLETED**；`DEV-TASK-176` 已激活，`DEV-TASK-177` 仍 `Proposed / Not Authorized`；当前 `ai-pm` master 仍是过渡实现，V0.4 将改变物理模型与 API。
- **备选**：先按当前主线固化 Goal Chat SDK，等 V0.4 再出 breaking major；会造成已发布公共 SDK 返工与外部消费者破坏，不推荐。
- **关联**：Phase 3 拆分 3A（稳定域）/3B（Goal Chat）。

### SDK-AD-008 — 安全边界：SDK 只表达操作/状态/错误，Human Gate 由后端强制

- **决定**：SDK 不实现权限码判断、不决定 Proposal 能否批准、不实现 Goal Chat 只读/使用记录冻结规则；仅透传后端 401/403/404/409/422 及状态。前端可做体验性禁用提示，但不得作为安全边界。
- **理由**：后端已有 `require_human`/`require_human_conn`/`require_human_decision_context`、Goal Chat `is_active_human`、`ensure_scope_access`、交互回复 human 校验等强制点；产品约束明确 Human Gate 必须由后端强制执行。
- **缺口注明**：部分审批路由尚未逐条确认复用同一入口；Goal Chat"使用记录触发只读"后端未实现（见 `BACKEND-CAPABILITY-MAPPING.md` §3.2）。这两项均不得由 SDK 补造。

### SDK-AD-009 — `infra-sdk` 推荐"薄聚合既有 SDK"，不重写四个服务客户端

- **决定**（推荐）：`infra-sdk` 作为统一入口/命名空间聚合 `@idevance/iam-services`、`@idevance/audit-services`、`@idevance/notification-services` 与 `file`（Node 子路径），统一初始化、AuthProvider、错误类型与类型导出；其契约来自 `infra-contracts`。不复制/重写服务逻辑。
- **理由**：`infra/sdk` 已有成熟实现与协议约束（尤其 file-service 的安全边界），重写风险高且无收益；外部消费者需要的是统一包入口与类型。
- **备选**：在 `infra-sdk` 内重写全部客户端（仅依赖 fetch）；工作量大、需重新验证全部服务行为与安全边界，不推荐。
- **前置**：必须先解决无 scope `*-services@1.10.1` vs `@idevance/*@1.9.0` 的 canonical 归属；否则不得固化聚合目标版本。
- **范围边界**：Organization 映射为 IAM org-units/tenants（不新建服务）；Membership 不暴露 `membership-bootstrap`，不定义通用 membership API；Storage 无独立服务，不自造；`config/prue` 待确认归属前不纳入。

### SDK-AD-010 — 包命名统一 `@idevance/`，解决同名冲突后再发布

- **决定**：目标五包统一 `@idevance/` scope（TB-008）：`@idevance/ai-pm-contracts`、`@idevance/ai-pm-sdk`、`@idevance/ai-pm-vue`、`@idevance/infra-contracts`、`@idevance/infra-sdk`。在前端 `@idevance/contracts@1.8.1` 与 infra `@idevance/contracts@1.9.0` 冲突解决前，不向同一 registry 发布任一 `@idevance/contracts` 新版本；`@cognivance-sem/ops-client` 不纳入 V1 五包，另行按治理处理。
- **理由**：同名不同内容/版本无法在同一 registry 共存；前端依赖的无 scope 包 1.10.1 与 infra 1.9.0 名称不一致，贸然发布会造成消费者安装错配。
- **待 Owner 确认**：最终 package 名与 registry 归属（见 Q5）。

### SDK-AD-011 — 独立版本、ESM-only 输出、发布前必须先通过外部消费者验证

- **决定**：五包各自独立 `package.json`/SemVer/版本；`type: module` + `exports` + `.d.ts`；`ai-pm-vue` 的 `vue` 为 peer；SDK 稳定前用 `0.x`，Goal Chat 实验入口不承诺兼容。Phase 7 先本地 `pnpm pack` + 仓库外最小消费者编译/冒烟，再评估私有 registry/npm 发布；本规划不授权实际发布。
- **理由**：需求明确"Workspace 内部使用、独立构建/测试/版本管理、外部消费者安装后使用不依赖 ai-pm-frontend 仓库"；CI 当前暂停，需以本地等价门禁+打包验证补足，发布是独立高风险动作。
- **备选**：workspace 内永远 `workspace:*` 不发布；不满足外部消费者目标。强制 CJS 输出；当前目标消费者（现代浏览器 + Node ≥ 18）无需，暂不采用。

### SDK-AD-012 — 协议治理：本规划不修改 `protocol/**`，实施前按 TB-006 评估增量

- **决定**：SDK 消费的 HTTP 边界涉及 `IVP-AI-PM-HTTP-001`（现有 API，待路由级提取）与 `IVP-LMMS-SERVICE-APIS-001` 及 IAM/Audit/Notification/File 子协议；实施 SDK 前/时由项目控制会话评估是否需要协议增量或新协议登记；Goal Chat V0.4 的 HTTP 契约增量按 DEV-TASK-174 §2.5 流程处理，执行者不得自改中央协议文件。
- **理由**：AGENTS 1.3 跨仓库协议优先（TB-006）；`protocol/` 状态显示这些协议并非全部达到路由级精确规范；`IVP-AI-PM-CANDIDATE-INTAKE-001` 仍是 Draft 未启用。
- **备注**：本规划不宣称任何协议已升级/已批准；制定 SDK 公共契约不等于自动修改现有协议。

### SDK-AD-013 — 迁移采用适配层渐进替换，不动 UI 体系与 Vue 3 主线

- **决定**：保持 Vue 3 唯一主线（DEV-决策-031/032）与现有自研公共组件体系；`apps/web` 页面继续从 `@/api/*` 导入，迁移发生在 `src/api/*` 内部（改调 SDK），按域小步提交、逐域验收/回滚。不因 SDK 化重写页面，不引入 React，不替换 shadcn-vue。
- **理由**：调查显示 `src/api` 之外无业务 raw HTTP，API 层已集中（327 处调用位于 `src/api` 顶层模块）；这是低风险 strangler 路径；公共组件回归刚收敛不整体替换 shadcn-vue。
- **备选**：页面直接 import SDK 并一次性删 `src/api`；改动面与回归风险大，不推荐作为首轮策略。

### SDK-AD-014 — CI 启用与发布流水线作为独立前置决策，不在本规划默认开启

- **决定**：当前 `ai-pm-frontend` CI 暂停（`.github/workflows-paused`）；本规划不启用 CI、不新建 workflow；Phase 1 需在 Owner 决策后选择启用 CI 或维持"本地全量门禁 + 记录 exact SHA"并在阶段验收中明确。SDK 包测试、契约测试与发布验证的自动化管道待 CI 决策后纳入。
- **理由**：`AGENTS.md` 明确不得因文件存在就宣称 CI 已启用/通过；启用需单独核对 registry、runner、fork PR 安全和 exact-head 测试。
- **风险**：无 CI 时多包独立验证依赖手工执行，回归发现延迟；建议尽早单独决策 CI 启用。

## 2. 尚待产品负责人确认的问题

| 编号 | 问题 | 推荐答案 | 影响 / 若不决的后果 |
|---|---|---|---|
| Q1 | 是否接受本规划的全部目标架构与 5 包边界，将状态从"待接受"转为"架构接受"后另行授权 Phase 1？ | 接受架构，分阶段单独授权 | 未接受前不能创建目录/改 workspace/写代码 |
| Q2 | Goal Chat 的 SDK 会话体验：是否允许按当前主线先出 `/experimental` Goal Chat SDK，还是等 V0.4 HTTP 契约接受后再做稳定版？"Conversation 是否复用"按当前结论（不复用旧项目 Conversation、Goal Chat 自有 main_conversation 且不对外暴露 id）是否确认？若希望统一 `aiPm.conversations`，是否作为 V0.4 后端契约需求提出？ | 等 V0.4 后稳定；如业务需要可先 experimental；不把旧项目 Conversation 当 Goal Chat | 决定 Phase 3B 时间与返工风险；影响前端 Goal Chat 模块边界 |
| Q3 | "未产生 KB/PC/ProjC 或开发管理使用记录（如 Work Package、Task）的 Goal Chat 才可继续写入"由谁实现？当前后端仅有 active 守卫、无使用记录联动。是否另立后端任务补齐（含错误码/事务/入口清单），在补齐前 SDK 不承诺该约束？ | 另立 AI-PM 后端任务 + 产品给出使用记录清单/冻结语义；SDK 仅透传 | 不决则 SDK 无法向消费者表达该产品规则，且与当前说明不一致 |
| Q4 | 产品定位提到"未来其他产品、第三方、AI Agent 可通过 SDK 使用 AI-PM"，但 Goal Chat/人工决策入口当前要求 active human，Product-scope 还要求交互人类通道；Agent 是否只需使用 MCP/其他业务 API，还是需要后端设计 agent 可用的 Goal Chat 身份与审计？ | 明确 Agent 使用边界：V1 SDK 不绕过 human gate；如要 Agent 用 Goal Chat，先做身份/审计设计 | 影响 SDK 对外承诺、安全模型与后续协议 |
| Q5 | `infra-sdk` 采用薄聚合现有 `@idevance/*-services` 还是重写？canonical 包名/版本以 infra `@idevance/*@1.9.0` 为准还是前端无 scope `*-services@1.10.1`？`config-services`/`prue-services` 归属谁？`@idevance/contracts` 同名冲突如何处置？ | 薄聚合；以 infra 侧 canonical 更新后的 `@idevance/*` 为准；`config/prue` 先保持现状并查明归属；`infra-contracts`/`ai-pm-contracts` 分立 | 决定 Phase 4 成本、发布可行性与前端依赖治理 |
| Q6 | `@idevance/http` 长期定位：保留为公共包、仅 `apps/web` 内部使用，还是最终并入 `infra-sdk`/web？ | 过渡期保留在 web；Phase 7 再评估，V1 不公开 | 影响外部消费者依赖面与单飞刷新共享方式 |
| Q7 | AI-PM provider 契约源由谁产出、采用何种格式（OpenAPI 3.1 / JSON Schema/其他）？是否作为独立后端任务尽快启动，以解阻 Phase 2？ | 由 AI-PM 后端产出 OpenAPI（或等价 schema）+ 生成脚本，项目控制会话登记协议增量 | 不产出则 `ai-pm-contracts`/SDK 只能手写投影或有漂移风险 |
| Q8 | 是否在 Phase 1 前/同时决定启用 GitHub Actions CI（当前 workflows-paused），还是接受本地全量门禁+exact SHA 作为阶段验收？ | 建议另立任务评估并启用 CI；在此之前本地全量门禁 | 影响多包测试/发布验证的可靠性与人工成本 |
| Q9 | 旧 Alpha Goal Chat 前端实现与 V0.4 新 UI（DEV-TASK-177）的关系：SDK 化范围是否仅覆盖稳定域，Goal Chat 前端/SDK 协同由 V0.4 实现任务统一受理？ | V0.4 HTTP 契约复核接受/登记、`DEV-TASK-176` API 落地与 `DEV-TASK-177` 激活门满足后，由相应实现任务统一受理 Goal Chat 前端与 SDK 3B | 避免本次 SDK 迁移与 V0.4 UI 重写冲突或重复实现 |
| Q10 | 发布目标：仅私有 registry 还是未来 npm 公开？发布流水线与包 owner 由谁承担？是否同意在 Phase 7 前不实际发布任何包？ | 先本地打包验证，后续私有 registry；发布另行授权 | 影响包所有权、版本与外部可用性承诺；本规划默认不发布 |

## 3. 本规划未替 Owner 决定的事项（再次声明）

- 未宣布架构已获批准，未宣布任何 Phase 1+ 已授权。
- 未修改产品定义（包括"Conversation 是否复用"与"使用记录触发只读"仍按产品原约束记录；当前实现差异已如实披露，不擅自改写产品定义）。
- 未修改 `protocol/**` 或任何跨仓库协议状态。
- 未对 `ai-pm` / `infra` 提出任何代码/数据库改动。

**状态：`ARCHITECTURE PLANNING COMPLETE / PENDING PRODUCT OWNER ACCEPTANCE`**