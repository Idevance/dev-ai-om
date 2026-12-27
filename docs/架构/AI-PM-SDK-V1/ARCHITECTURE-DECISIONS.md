# AI-PM SDK V1 — 架构决策与 Owner 决策记录

- 文档状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权）**
- 日期：2026-12-27
- 说明：Owner 已接受目标架构（Q1）；Q1–Q10 的最终答复见 §0 与 §2。架构接受不等同于任何 Phase 的代码实施授权。

## 0. Owner 已确认决定（2026-12-27 补充）

以下方向由 Owner 在本轮对话中明确，作为后续文档与实施规划输入（仍未授权任何代码迁移/发布）：

1. **契约包加领域前缀**：区分 AI-PM 与 Infra，采用 `@idevance/ai-pm-contracts` / `@idevance/infra-contracts`（统一复数 `contracts`；不使用共享 `@idevance/contracts` 作为新契约包）。
2. **废弃 `@idevance/contracts@1.9.0`**：不再作为发布/消费目标。处置方式为停止继续发布、由新包替代并在 registry 标记 deprecated（实际 `npm deprecate` 属发布执行动作，需 registry 凭据与发布流程单独执行，本文档不声称已执行）；已发布版本保留可读、不覆盖删除。前端现有 workspace 快照 `@idevance/contracts@1.8.1` 同步淘汰。
3. **Infra npm 包从 `Idevance/infra` 迁移到 `Idevance/ai-pm-frontend` 项目**：infra 仓库不再发布 TypeScript npm 包；其 npm 包源码迁入 `ai-pm-frontend` workspace，由目标 `infra-contracts` / `infra-sdk`（以及内部 `@idevance/http` 合并）承接；infra 仓库继续保留服务实现、服务 OpenAPI 与 `contracts/*.yaml` 等 provider 契约真源。

上述第 1、2 条已解决原 `SDK-AD-003`/`SDK-AD-010` 中的命名冲突方向；第 3 条改变 `SDK-AD-009` 的既有包依赖前提，并同步更新本文档、`PACKAGE-BOUNDARIES.md`、`TARGET-ARCHITECTURE.md`、`MIGRATION-ROADMAP.md` 与 `BACKEND-CAPABILITY-MAPPING.md`。

**Q1–Q10 最终答复（Owner，2026-12-27）**：

1. **Q1 接受**：接受目标架构与 5 包边界；Phase 1+ 实施仍需单独授权。
2. **Q8 CI 保持暂停**：继续使用本地全量门禁 + exact SHA，等待后续重启决定。
3. **Q6 扩展**：`Idevance/infra` 的所有 npm package 全部迁入 `ai-pm-frontend`（含发布包与 private workspace 包；保持 private 包不发布）。
4. **Q7 按推荐推进**：AI-PM 后端产出 provider-owned OpenAPI（或等价 schema）+ 生成脚本，项目控制会话登记协议增量，作为独立后端任务尽快启动。
5. **其余（Q2/Q3/Q4/Q5/Q9/Q10）全部按推荐执行**：详见 §2 决策记录。

## 1. 关键决策（提案，含已确认项修订）

### SDK-AD-001 — 规划文档权威落盘于 `dev-ai-om`，实施事实留在各实现仓库

- **决定**：AI-PM SDK 目标架构与跨仓库边界作为项目级架构，写入 `Idevance/dev-ai-om` `main` 的 `docs/架构/AI-PM-SDK-V1/`；`ai-pm-frontend`、`ai-pm`、`infra` 仅作为实现证据权威。不把同一套架构复制进 `ai-pm-frontend/docs` 形成第二权威。
- **理由**：`AGENTS.md` 规定项目级架构、跨仓库设计、Owner 决策集中在 `dev-ai-om`；实现仓库只对其源码/测试/CI/运行时事实权威。
- **备选**：文档放 `ai-pm-frontend/docs/architecture/`（与实现同仓，便于前端开发者查阅）；代价是跨仓库架构出现双权威/迁移登记负担。
- **状态**：本次已按此落盘；Q1 架构接受确认该权威安排。

### SDK-AD-002 — 目标包保持 5 个，不额外拆包，也不制造空包

- **决定**：最终为 `apps/web` + `packages/{ai-pm-contracts, ai-pm-sdk, ai-pm-vue, infra-contracts, infra-sdk}`；不为"看起来整洁"新增包（例如单独的 transport、auth、http 包暂不进入公开五包）。
- **理由**：目标用户需求已给出 5 包边界；现有前端仅 3 个旁路包、业务集中在根应用，拆得过细会增加版本/发布耦合而无收益。
- **备选**：拆分 `ai-pm-transport`/`ai-pm-auth` 等基础包；V1 需求不足，暂不采用。
- **备注**：现有 `@idevance/http` 作为过渡资产保留在 `apps/web`（见 SDK-AD-004），不强迫并入五包。

### SDK-AD-003 — 契约包按领域拆分：`ai-pm-contracts` 与 `infra-contracts` 分立

- **决定（Owner 已确认，2026-12-27）**：
  - 契约包按领域加前缀：`@idevance/ai-pm-contracts` 与 `@idevance/infra-contracts` 分立（统一复数 `contracts`）。
  - `infra-contracts` 只承载 infra 域错误码/权限码与 IAM/Audit/Notification/File 契约；契约真源仍为 infra 仓库 `contracts/` + 服务 OpenAPI，`ai-pm-frontend` 负责生成/同步与包构建发布。
  - `ai-pm-contracts` 承载 AI-PM 域公开类型/DTO/错误/状态模型；不混入 infra 错误码。
  - **废弃 `@idevance/contracts@1.9.0`**（不再发布/消费，registry 标记 deprecated 需发布流程执行）；前端现有 `@idevance/contracts@1.8.1` 快照同步淘汰，不直接改名。
- **理由**：同名 `@idevance/contracts` 在 infra 与前端仓库各自存在不同版本与内容，作为公共包会冲突；AI-PM 与 Infra 的契约域与版本节奏不同；统一领域前缀后 owner 与消费方关系清晰。
- **备选**：合并为单一 `@idevance/contracts`；已被 Owner 决定排除。

### SDK-AD-004 — SDK 传输以默认 `fetch` + 可注入 transport 为准；`@idevance/http` 保留为 web 过渡适配器

- **决定**：
  - `ai-pm-sdk`/`infra-sdk` 默认使用标准 `fetch`，允许 `transport`/`fetch` 注入；不把 axios 作为必需依赖。
  - `apps/web` 继续使用 `@idevance/http` + `session.ts` 实现 token 存储、单飞刷新与错误文案，并通过 `AuthProvider` 与可选 transport 适配接入 SDK。
  - V1 中 `ai-pm-sdk` **不直接依赖 `infra-sdk`**；保留"允许单向依赖"原则供未来需要时决策。
- **理由**：外部消费者只安装 SDK 即可运行（浏览器 + Node ≥ 18）；现有单飞刷新逻辑已被多套请求共享，强行搬入 SDK 会引入 Vue/浏览器/axios 耦合；`ai-pm-sdk` 不依赖 `infra-sdk` 可减小安装面并保持 AI-PM 业务边界清晰（鉴权由 `authProvider` 抽象）。
- **备选**：
  - A. SDK 硬依赖 `@idevance/http`：复用多但外部消费者被 axios 与包发布链绑定。
  - B. `ai-pm-sdk` 直接依赖 `infra-sdk` 使用 IAM：耦合两个发布节奏；V1 不需要，鉴权抽象足够。
- **已确认（Owner，2026-12-27）**：`@idevance/http` 合并为 `ai-pm-frontend` 内部包，V1 不列入公开五包；Phase 7 再评估是否公开（见 Q6）。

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

- **决定**：在 V0.4 领域语义已接受（accepted candidate）、V0.4 HTTP 契约修订轮 6 accepted baseline blob 已获 Owner 接受且其 `IVP-AI-PM-HTTP-001` 增量完成整合/登记、并进入 `ai-pm` 实现前，不将 Goal Chat 当前 MainConversation/Subject 过渡模型冻结为 `ai-pm-sdk` 稳定 API；如需先交付，只能放 `/experimental` 子路径并明确可能破坏性变更。
- **理由**：截至 2026-12-27 最新主线，DEV-TASK-177 的四道门中：V0.4 领域语义已 Owner ACCEPT（accepted candidate，尚未合入 main）、Vue 3 UI 规范已 Owner-accepted 并合并入 main（PR #70，`dc50bd8e`）；**HTTP 契约修订轮 6 accepted baseline blob `ba3af590…` 已由 Owner 接受（替换 `fae469d8…`；候选文档自身仍标 DRAFT），中央 IVP 增量仍为 PROPOSAL/DRAFT、DEV-TASK-174 完整设计包未 COMPLETED**；`DEV-TASK-176` 已激活，`DEV-TASK-177` 仍 `Proposed / Not Authorized`；当前 `ai-pm` master 仍是过渡实现，V0.4 将改变物理模型与 API。
- **备选**：先按当前主线固化 Goal Chat SDK，等 V0.4 再出 breaking major；会造成已发布公共 SDK 返工与外部消费者破坏，不推荐。
- **关联**：Phase 3 拆分 3A（稳定域）/3B（Goal Chat）。

### SDK-AD-008 — 安全边界：SDK 只表达操作/状态/错误，Human Gate 由后端强制

- **决定**：SDK 不实现权限码判断、不决定 Proposal 能否批准、不实现 Goal Chat 只读/使用记录冻结规则；仅透传后端 401/403/404/409/422 及状态。前端可做体验性禁用提示，但不得作为安全边界。
- **理由**：后端已有 `require_human`/`require_human_conn`/`require_human_decision_context`、Goal Chat `is_active_human`、`ensure_scope_access`、交互回复 human 校验等强制点；产品约束明确 Human Gate 必须由后端强制执行。
- **缺口注明**：部分审批路由尚未逐条确认复用同一入口；Goal Chat"使用记录触发只读"后端未实现（见 `BACKEND-CAPABILITY-MAPPING.md` §3.2）。这两项均不得由 SDK 补造。

### SDK-AD-009 — Infra npm 包迁入 `ai-pm-frontend`，保持既有客户端行为合并进 `infra-sdk`

- **决定（Owner 已确认迁移范围，2026-12-27）**：
  - **Infra 仓库所有 npm package 从 `Idevance/infra` 迁移到 `Idevance/ai-pm-frontend` workspace**（含 public 与 private workspace 包，Q6），infra 仓库不再作为 npm 发布源；infra 仓库保留服务实现、OpenAPI、`contracts/*.yaml` 等 provider 契约真源（非 npm 资产如 Go/Rust 服务、`sdk/java`、`sdk/rust` 不在此次迁移，除非另行决定）。
  - 既有 infra npm 包映射如下：
    - `@idevance/contracts@1.9.0`：**废弃**，内容按域重建到 `@idevance/infra-contracts` / `@idevance/ai-pm-contracts`。
    - `@idevance/iam-services@1.9.0`、`@idevance/audit-services@1.9.0`、`@idevance/notification-services@1.9.0`、`@idevance/file-services@1.9.0`：源码迁入 `packages/infra-sdk`，统一由 `@idevance/infra-sdk` 的 `iam`/`audit`/`notifications`/`file` 命名空间导出（`file` 仅 Node 服务端子路径）；保留既有服务客户端行为与安全约束，**不重写业务逻辑**。旧包名停止作为主发布目标（是否发布 deprecated 兼容转发包见 Q5-1）。
    - `@idevance/http@1.9.0`：迁入 `ai-pm-frontend`，与现有 `@idevance/http@1.8.1` 合并为单一内部 `@idevance/http`（V1 不进入公开 SDK 五包；是否公开发布见 Q6）。
    - `@idevance/cli@0.0.0`（private）：**Owner 2026-12-27 扩大迁移范围为 infra 所有 npm package**，因此 CLI 源码也迁入 `ai-pm-frontend`，保持 private，不发布；infra 仓库中其他 private workspace 包（如 `docs-site`、`token-server`、`e2e` 等带 `package.json` 的包）同样纳入迁移范围，具体落点与保留形态在实施阶段确定。
    - **迁移总范围**：infra 仓库全部 npm packages（公开发布包与 private workspace 包）均迁入 `ai-pm-frontend`；非 npm 资产（Go/Rust 服务、Java/Rust SDK 等）不迁移，除非另行决定。
    - 前端现用无 scope `config-services`/`prue-services@1.10.1`：在 infra 迁移清单中未找到对应源码，继续查明归属与源，不在 V1 `infra-sdk` 中虚构实现（见 Q5-2）。
- **理由**：Owner 明确要求 infra npm 包统一由 `ai-pm-frontend` workspace 管理，避免 infra 与前端两套包/版本分裂；保留既有客户端实现与协议约束（尤其 `file-service` 安全边界）可降低重写风险；infra 继续拥有 API/契约真源，符合 provider-owned 原则。
- **备选**：继续在 infra 仓库维护并发布独立 `@idevance/*-services`，`infra-sdk` 仅做外部依赖包装；已被 Owner 迁移决定取代，仅作为过渡期兼容方案评估。
- **实施前置（已决策，待执行）**：Q5 按推荐确认不新增兼容转发包；以行为差异审查后确定的 canonical 行为为准；`config/prue` 先保持现状并查明归属；registry deprecated 由 infra/发布 owner 按发布流程执行。迁移前仍需实际完成 `*-services@1.10.1` 与 infra `1.9.0` 的 diff/契约测试。
- **范围边界**：Organization 映射为 IAM org-units/tenants（不新建服务）；Membership 不暴露 `membership-bootstrap`，不定义通用 membership API；Storage 无独立服务，不自造；`config/prue` 按 Q5 先保持现状并查明归属，查明前不纳入 V1 `infra-sdk`。

### SDK-AD-010 — 包命名统一 `@idevance/` 领域前缀；废弃 `@idevance/contracts@1.9.0`

- **决定（Owner 已确认，2026-12-27）**：
  - 目标五包统一 `@idevance/` scope（TB-008）并使用领域前缀：`@idevance/ai-pm-contracts`、`@idevance/ai-pm-sdk`、`@idevance/ai-pm-vue`、`@idevance/infra-contracts`、`@idevance/infra-sdk`；契约类统一复数 `-contracts`，命名模式固定为 `@idevance/<domain>-<kind>`。
  - **`@idevance/contracts@1.9.0` 废弃**：不再发布新版本/不继续作为消费目标；registry deprecated 标记与旧版本保留按发布流程处理（实际 `npm deprecate` 需 registry 凭据与单独发布执行，本规划未执行）。前端 `@idevance/contracts@1.8.1` workspace 快照同步停止使用并由新包替代。
  - `@cognivance-sem/ops-client` 不纳入 V1 五包，另行按治理处理。
- **理由**：Owner 决定以领域前缀区分 AI-PM 与 Infra 契约；旧 `@idevance/contracts` 同名不同内容/版本冲突，必须退出；前端无 scope 包 `*-services@1.10.1` 与 infra `@idevance/*@1.9.0` 的命名/版本漂移在 infra npm 包迁移中收敛。
- **已确认（Owner，2026-12-27）**：旧包不发布 deprecated 兼容转发包；registry 归属与发布流程在发布任务中执行；`config/prue` 先保持现状并查明归属（见 Q5）。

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

- **决定（Owner 已确认，2026-12-27）**：当前 `ai-pm-frontend` CI 保持暂停（`.github/workflows-paused`），等待后续重启决定；本规划不启用 CI、不新建 workflow。暂停期间以"本地全量门禁 + 记录 exact SHA"作为各阶段验收方式；SDK 包测试、契约测试与发布验证的自动化管道待 CI 重启后再纳入。
- **理由**：`AGENTS.md` 明确不得因文件存在就宣称 CI 已启用/通过；启用需单独核对 registry、runner、fork PR 安全和 exact-head 测试。
- **风险**：无 CI 时多包独立验证依赖手工执行，回归发现延迟；建议尽早单独决策 CI 启用。

## 2. 产品负责人决策记录（2026-12-27）

| 编号 | 决策 | Owner 最终答复 | 影响 / 后续 |
|---|---|---|---|
| Q1 | 是否接受目标架构与 5 包边界，转为"架构接受"后另行授权 Phase 1？ | **接受架构**；Phase 1+ 实施另行授权 | 架构状态转为 Accepted；未授权任何代码实施，实施前需单独"go" |
| Q2 | Goal Chat SDK 先出 `/experimental` 还是等 V0.4 后稳定版；是否确认不复用旧项目 Conversation、不暴露 `goalChats.conversationId`？ | **按推荐**：等中央 `IVP-AI-PM-HTTP-001` 增量登记 + V0.4 后端实现可验证后做稳定版；期间如需可先 `/experimental`；确认不复用旧项目 Conversation、不提供 `conversationId` | Phase 3B 等待 V0.4；不把旧项目 Conversation 当 Goal Chat |
| Q3 | "未产生 KB/PC/ProjC 或开发管理使用记录前可写"由谁实现？ | **按推荐**：另立 AI-PM 后端任务 + 产品给出使用记录清单/冻结语义；SDK 仅透传 | 在该后端约束落地前，SDK 不承诺该规则 |
| Q4 | AI Agent 通过 SDK 使用 AI-PM 的边界 | **按推荐**：V1 SDK 不绕过 human gate；如要 Agent 使用 Goal Chat，先做身份/审计设计 | 影响对外承诺与后续协议；当前 human-only 入口保持 |
| Q5 | 剩余项：旧包兼容转发；`1.10.1` vs `1.9.0` 行为基准；`config/prue` 归属；registry deprecate 执行 | **按推荐**：不新增兼容转发包（旧包 deprecated 指向新包）；以行为差异审查后确定的 canonical 行为为准；`config/prue` 先保持现状并查明归属；registry deprecated 标记由 infra/发布 owner 按发布流程执行 | Phase 4 按此执行；实际 registry 操作与源码迁移尚未执行 |
| Q6 | `@idevance/http` 长期定位；infra npm 包迁移范围 | **所有 infra npm package 全部迁入 `ai-pm-frontend`**（含 private workspace 包）；`@idevance/http` 合并为 `ai-pm-frontend` 内部包，V1 不列入公开五包，Phase 7 再评估是否公开 | 迁移范围扩大；private 包保持 private 不发布；具体落点实施阶段确定 |
| Q7 | AI-PM provider 契约源由谁产出、格式与启动方式 | **按推荐推进**：由 AI-PM 后端产出 OpenAPI（或等价 schema）+ 生成脚本，项目控制会话登记协议增量；作为独立后端任务尽快启动 | 解阻 Phase 2；任务创建/授权另行执行 |
| Q8 | CI 启用或维持本地门禁 | **保持暂停，等待重启** | 继续本地全量门禁 + exact SHA；后续重启另议 |
| Q9 | 旧 Alpha Goal Chat 前端与 V0.4（DEV-TASK-177）关系 | **按推荐**：中央协议增量登记、DEV-TASK-176 API 落地且 DEV-TASK-177 激活门满足后，由相应实现任务统一受理 Goal Chat 前端与 SDK 3B；SDK 化仅覆盖稳定域 | 避免重复实现/冲突 |
| Q10 | 发布目标、流水线、包 owner、Phase 7 前是否不发布 | **按推荐**：先本地打包验证，后续私有 registry；发布另行授权；Phase 7 前不实际发布 | 本规划不执行任何发布；包 owner/流水线在发布任务中明确 |

## 3. 状态与边界声明

- 架构已被 Owner 接受（Q1）；**未授权 Phase 1+ 代码实施**，每个 Phase 仍需另行明确授权。
- 未修改产品定义；Q2/Q3 产品边界按决策记录保留。
- 未修改 `protocol/**` 或任何跨仓库协议状态。
- 已记录 Owner 对命名、`@idevance/contracts@1.9.0` 废弃、全部 infra npm 包迁入 `ai-pm-frontend` 的决策；但未在 infra/ai-pm-frontend 仓库执行任何源码迁移、包发布、registry deprecated 标记或数据库改动。
- 未对 `ai-pm` / `infra` 提出任何代码/数据库改动。

**状态：`ARCHITECTURE ACCEPTED (2026-12-27) / PHASE IMPLEMENTATION NOT YET AUTHORIZED`**