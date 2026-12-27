# DEV-TASK-165 — Idevance React 前端架构与 Vue 迁移设计

- Task ID: `DEV-TASK-165`
- Goal: `DEV-GOAL-001`
- Type: **SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION**
- Status: **Paused — Blocked（Owner 前端线暂停令，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27）**
- Authorization: **Suspended — Owner 暂停令（DEV-决策-031，2026-12-27）**；原授权 2026-12-26「好的，我授权你执行」仅限只读审计、架构设计、任务/治理文档与结果归档。恢复须 Owner 明确决定，恢复时按 D31-4 先重新评估基线
- Last Updated: `2026-12-27`
- Owner: Idevance Frontend Owner；协调角色：项目控制会话
- Execution Links: [Governance issue #54](https://github.com/Idevance/dev-ai-om/issues/54)；[Result archive](../../../result/DEV-TASK-165/README.md)；[Harness dispatch prompt](../../../result/DEV-TASK-165/DISPATCH-PROMPT.md)；新前端实现另属 DEV-TASK-167；当前 Draft PR #7，不在本 Task 范围
- Result Directory: `result/DEV-TASK-165/`
- Related: DEV-TASK-139 / DEV-决策-020（Product-centric IA）；DEV-TASK-141 / DEV-决策-023（Product-wide Human Attention）；DEV-TASK-142（旧 Vue 前端 IA 阶段 1/2）；HCI-01 Goal-chat 1.0 Alpha；ADR-FE-001 / FSR V0.1（旧 Vue 前端局部架构）
- Source baseline:
  - `Idevance/dev-ai-om/main@0fdc63939f8dd8f1b9e8de733515eb6d6f1f8224`（审计启动基线；候选文件在后续提交创建，2026-12-26）
  - `Idevance/ai-pm-frontend/main@0d314bfbf97491f30b6f740fa915785c638d4109`（2026-12-26）
  - `Idevance/ai-pm/master@0c4157dfd75345ffd0945e98ca2953529497b68d`（2026-12-26）
  - `Idevance/pc-platform/main@5c623372496fa97e7eebe88aea4297ef202d4ab3`（共享能力目录，2026-12-26）
  - `Idevance/frontend/main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`（README-only）；DEV-TASK-167 Draft PR #7 HEAD `4182394dd457aabf7ac0ce89745a38639c5024da`（不属于本 Task）

## 1. Objective

为新仓库 `Idevance/frontend` 设计下一代 Idevance AI-PM 前端的 React + TypeScript 技术架构，并制定从现有 `Idevance/ai-pm-frontend`（Vue 3）渐进迁移的实施路线。

目标不是逐文件翻译 Vue 组件，也不是重新设计已经验收的产品信息架构；而是建立适合 LLM 原生交互的 React 应用基础，使 Conversation / Goal-chat、Task、Harness Inbox、Execution、Domain Object、人工审批与结果展示共享清晰、可测试、与具体 LLM SDK 解耦的交互运行时。

本 Task 必须由设计团队自主比较并决定 React 生态的具体依赖和组织方式。Owner 已确定 React + TypeScript；除这两项外，不预先指定 Router、状态管理、数据请求、AI SDK、组件库或状态机库。

## 2. Scope

### 2.1 现状与约束审计

1. 只读检查 `Idevance/frontend` 当前空仓库状态、默认分支和仓库策略。
2. 钉住并审计 `Idevance/ai-pm-frontend` 精确 HEAD：应用壳、路由/导航、API/contracts/http packages、会话与认证、stores、AI Collaboration / Goal-chat、Human Gate、Product 四区、测试、构建和 CI。
3. 审计 `Idevance/ai-pm` 精确 HEAD 中与前端直接相关的 HTTP API、错误/权限契约、AI Response Envelope、MCP/Tool Calling 相关读面。后端是 API、错误码和权限契约的权威源；前端不得建立竞争性 DTO/权限码/错误码真源。
4. 阅读并对照以下现行治理/设计输入：
   - Product-centric IA V0.2（Owner 已验收）：四区 Goal-chat / Harness Inbox / Execution / Resources；Product Overview 默认入口；Resources 初期只读。
   - DEV-TASK-141 / Product-wide Human Attention V0.3 与 DEV-决策-023：人工介入聚合读面与授权边界。
   - HCI-01 Goal-chat 1.0 Alpha 设计与 DEV-TASK-111/114：Goal-chat 独立领域模型、Subject/Output/Execution/Candidate Handoff 边界；不得复用旧 `ai_conversations` 领域语义。
   - DEV-决策-020/024 与 DEV-TASK-142：Goal-chat 入口上下文派生、已验收四区 IA 与旧前端阶段 1/2 实际交付。
   - `Idevance/dev-ai-om/AGENTS.md`、协议注册表、技术决策基线登记册及本 Task 引用的 Owner 决策。
5. 审计旧前端 FSR：`ADR-FE-001`、`frontend-simulation-runtime.md`、`FSR-phase1-current-state-audit.md`。明确哪些是框架无关原则（Provider contracts、Standalone/Connected/Degraded、场景确定性、服务端权威）以及哪些是 Vue/Pinia 特定实现；不得直接复制旧目录结构或假设旧 ADR 自动成为新仓库的批准架构。
6. 检查共享能力目录（TB-016）并记录实际可访问的条目、状态与复用决定。若目录当前不可访问，披露证据缺口；不得声称已完成全量复用核查，也不得擅自实现命中 designated 的能力。

### 2.2 React 应用架构

设计并说明至少以下边界及依赖方向：

- Application Shell / navigation / route-level deep links；
- Feature modules 与页面组合；
- Presentation components / design system；
- AI Interaction Runtime（流式生成、消息/事件、Tool Calling 状态、取消/重连、错误与部分结果）；
- Application use cases / domain-facing client contracts；
- API / generated contracts / auth-session adapters；
- Client state、server state、ephemeral UI state 的所有权；
- Schema-driven / typed renderer（AI Response Envelope、结构化卡片、Domain Object 与操作反馈）；
- Human Gate / protected action 的展示、确认与服务端结果回写；
- telemetry / diagnostics / test seams。

明确哪些状态由组件局部持有、哪些跨页面共享、哪些属于服务端缓存、哪些是运行时会话状态。不得把所有状态塞进一个全局 store，也不得由页面直接耦合具体 LLM SDK 的内部消息结构。

### 2.3 LLM 原生交互运行时

针对真实 AI 工作流定义最小、可演进的事件与状态模型，至少覆盖：

1. User Message / Assistant Message 与流式增量；
2. Generation 生命周期（queued / streaming / completed / failed / cancelled 等；具体状态由设计团队根据来源契约确定）；
3. Tool Call 请求、执行中、结果、失败、超时与关联消息；
4. Task / Execution 进度与后台状态刷新；
5. Proposal、Question、Decision、Artifact、Action Request、Execution Result 等结构化结果；
6. Human approval / rejection / clarification 等受保护人类决策；
7. 页面切换、刷新、断网、重连和迟到事件；
8. 同一会话中多个活动/多个工具的并发呈现及顺序保证；
9. 不完整、未知或版本不兼容的事件如何 fail-closed 或降级显示。

现有 AI-PM 后端 Response Envelope 的八种类型（informational、recommendation、proposal、question、decision、artifact、action-request、execution-result）是兼容输入；它是展示契约，不等同于通用业务命令引擎。不得自行改变其语义或在前端假设自由文本可自动转成受信任结构化操作。

### 2.4 安全、授权与人工决策边界

- 服务端是认证、授权、审批、审计与领域状态的最终权威；前端可隐藏/禁用控件，但不能构成安全边界。
- 未知写操作、未知事件和不完整授权默认拒绝（default-deny）；不能因 UI 状态、LLM 置信度或 Tool Call 文本而产生权限。
- AI/Agent 不得批准自己的受保护提议，不得绕过 Human Gate；任何 AutoApply/自动执行语义必须严格遵循已批准规则，不得由前端自行发明或扩大。
- Tool Calling 的展示与执行授权分离；显示工具调用不代表有权执行。
- 保护现有权限通道、OwnerScope、Project/Product 上下文和租户隔离；不要把 Project ID / Product ID 从不可信消息内容中推断为授权范围。
- 真实审批结果必须来自后端确认；本地演示/Standalone 场景不得伪装为真实审批、审计或外部副作用。

### 2.5 UI / Design System 与产品 IA

- 承接 DEV-TASK-139 V0.2 / DEV-决策-020 的 Product-centric 四区 IA，不在本 Task 重开产品导航决策。
- 继承现有 AI R&D Workspace High-Fidelity Design System V1.0 的视觉原则和已确认交互规则；评估 React 侧组件库实现策略，不复制 Vue 组件实现。
- 遵守 TB-015：富详情需可独立寻址；URL 只放稳定标识符，刷新/直开可恢复详情。
- 保留 Goal-chat、Harness Inbox、Execution、Resources 的既定职责和后端能力状态；不得将未实现 provider/read API 渲染成真实数据能力。
- 明确键盘可访问性、焦点管理、加载/空/无权限/未实现/失败/部分可用等状态，以及暗色/亮色主题和 i18n 方案。

### 2.6 迁移与交付路线

给出旧 Vue 与新 React 的并行期策略：

- 新旧应用如何并存、分别部署/访问、如何切换入口；
- API 与认证会话兼容性；
- 可复用资产清单（协议、生成契约、设计 tokens、图标/文案、业务规则、测试样例）及不可直接复用清单（Vue SFC、Pinia stores、Vue Router、Vue-specific composables）；
- 按垂直切片迁移，而非大爆炸重写；
- 旧前端在新前端达到 Owner 验收前继续作为现行应用，不删除、不停服、不改生产路由；
- 迁移顺序、回滚点、双端行为一致性验证与旧前端最终退役条件；
- 新仓库所需 README / AGENTS.md / CI / local dev / test / build / security baseline 的建议。

### 2.7 技术选型决策

对具体 React 生态依赖进行有证据的比较和推荐，至少覆盖：

- 构建/开发服务器与打包；
- Router；
- Server-state/data fetching；
- Client/global state；
- State machine / event orchestration（是否需要、在哪一层）；
- AI streaming / Tool Calling SDK（是否采用、适配边界与供应商锁定风险）；
- UI primitives / component library；
- Forms / schema validation；
- Markdown / rich content rendering；
- Unit / component / browser testing；
- lint / format / typecheck / CI。

每项必须记录：候选、推荐、选择理由、未选方案及原因、版本/维护状态核验日期、迁移/测试成本。不要为了技术完整性堆叠多个重叠库；优先最小可交付组合。

## 3. Non-goals

- 不修改 `Idevance/frontend`、`Idevance/ai-pm-frontend`、`Idevance/ai-pm`、`Idevance/congition` 的任何源码、依赖、配置、测试、API、数据库或协议。
- 不实现 React app shell、页面、组件、Interaction Runtime 或 API client。
- 不创建 npm package、抽取共享库、迁移 tokens 或复制旧 Vue 代码。
- 不修改后端 HTTP/DTO/Response Envelope、MCP 工具、认证/授权或人工审批语义。
- 不修改、合并、关闭或部署现有 Vue 前端分支/PR；不改现行生产入口。
- 不创建实现分支/PR，不做 release/deployment。
- 不在设计任务中创建未获 Owner 单独授权的实现 Task；只给出建议的后续 Task 切片与依赖。

## 4. Inputs and constraints

### 4.1 中央治理与已验收设计

- `Idevance/dev-ai-om/main@785e4f39b0d2f3de9bf847e9b154027d0e4128a2`：
  - `AGENTS.md`：认知优先、设计优先、协议优先、技术基线优先、任务与授权边界；
  - `docs/设计/Product-centric前端信息架构-设计候选-V0.2.md`：blob `23bbce150cb7617e16231e6ca7d8d9883fb1bf9a`；
  - `docs/开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md`；
  - `docs/开发/决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md`；
  - `docs/开发/决策/DEV-决策-024-GoalChat入口方向与前端合并序列-2026-12-25.md`；
  - `docs/开发/任务/DEV-TASK-139-Product-centric前端信息架构与人机协作入口设计.md`；
  - `docs/开发/任务/DEV-TASK-141-Product-wide人工介入聚合读契约设计.md`；
  - `docs/开发/任务/DEV-TASK-142-Product-centric前端IA实现-阶段1骨架-DRAFT未授权.md`；
  - `docs/开发/任务/DEV-TASK-111-HCI-01-Goal-chat实现前架构设计.md` 与 `DEV-TASK-114`。
- 任务必须遵守 TB-015 / TB-016；跨仓库交互须遵守 protocol-first。现有 HTTP 契约以 `protocol/catalog/README.md` 与提供方实现为准。

### 4.2 旧前端审计基线

- `Idevance/ai-pm-frontend/main@0d314bfbf97491f30b6f740fa915785c638d4109`。
- `package.json` blob `88015a8aa3b397adbdb0ee4442a93df9980337f2`：Vue 3.5.35 / Pinia 3.0.4 / Vue Router 5.1 / Vite 8.0.10 / TypeScript 6.0.3 / Vitest 2.1.9 / pnpm 11.29.1；依赖含仓内 workspace packages `@idevance/contracts`、`@idevance/http`、`@cognivance-sem/ops-client`。
- `docs/architecture/ADR-FE-001-frontend-independent-interaction.md`（Accepted，blob `b24113a03e55e24b5b0542902227351abcbcd610`）：范围仅为旧 `ai-pm-frontend`；定义 Frontend Independent Interaction / FSR。
- `docs/architecture/frontend-simulation-runtime.md`（V0.1，blob `0f428ed47a2d1d79b22a6d8e6cf1cec851d5f038`）：Provider / Use Case / Scenario Engine / Standalone-Connected-Degraded 等边界。
- `docs/architecture/FSR-phase1-current-state-audit.md`（blob `a99a27be5e1af3ebeef57f568888ef1225cc1795`）：旧前端静态现状审计；必须区分报告当时结论与当前 main 实态。
- 旧前端 README 说明其 CI workflow 当前暂停（私有 Verdaccio registry + self-hosted runner 依赖）；不得把暂停 workflow 描述为绿色 CI。

### 4.3 后端与交互协议基线

- `Idevance/ai-pm/master@0c4157dfd75345ffd0945e98ca2953529497b68d`（2026-12-26）。
- 后端 AI Response Envelope：`crates/pm-application/src/ai_interaction_envelope.rs`；八类 response type 是既有展示契约，须只读核对当前定义与前端消费映射。
- 现有 API / auth / error / Tool Calling / Goal-chat / Human Attention 的精确行为必须以当前后端源码和已批准协议为准；不得从旧前端 mock 或历史设计推断为已实现。

### 4.4 新仓库状态

- `Idevance/frontend`：Private，默认分支 `main`，仓库大小 0，无 README、AGENTS、代码、依赖或首提交（2026-12-26 核验）。
- 该仓库目标是新 React + TypeScript 前端，不是旧 Vue 仓库的分支；不得把 Vue 代码复制后机械转换作为架构交付。

### 4.5 已确认的安全/产品不变量

- Product-centric 四区 IA 已验收；Product 是主要入口，Project 作为筛选/分组/下钻维度；Resources 初期只读。
- Goal-chat 保持独立领域模型；Conversation 仅可在其自身语义与存储职责兼容时复用，不得因此复用旧 `ai_conversations` 领域语义。
- AI 可提出、解释和准备候选；受保护的正式确认/审批由授权人类完成；默认拒绝未知写操作；服务端执行最终授权。
- Response Envelope 是展示协议，不是通用业务命令或权限授予机制。
- Task / Run / Execution / Human Attention / Delivery / Review 各自保持权威边界，不在前端创建第二套业务状态权威。

### 4.6 Shared capability catalog (TB-016)

已核验 `Idevance/pc-platform/main@5c623372496fa97e7eebe88aea4297ef202d4ab3`：`INDEX.md` 含 15 条正式共享能力条目。与 React 前端直接相关的条目：
- `cap-e0729d5b` 用户显示名组件：available / prefer_reuse；实现位于旧 Vue 仓库，输入语义为 PM `principal_id`。React 侧必须给出合规复用/跨框架适配方案；若无法直接复用，按 TB-016 / DEV-决策-018 提交澄清，不得静默另造同类组件。
- `cap-6d5f41aa` Markdown 呈现：available / optional；Vditor 可评估但不强制。
- `cap-90d6c534` 跨程序通信协议优先：available / mandatory（TB-006）。
- `cap-46c5a873` API 网关、`cap-d4a62b08` 用户与身份：available / prefer_reuse；遵循其权威来源与 ID 空间边界。
- 当前目录没有已登记的 React UI primitives / React AI Interaction Runtime 条目；此项仅说明目录检索结果，不构成自行实现受限能力的授权。

## 5. Deliverables

1. **React Frontend Architecture Design V0.1**：目标架构、分层图、依赖方向、模块边界、关键运行时流程与决策记录。
2. **React Ecosystem Selection Matrix**：依赖候选/推荐/替代方案/维护状态/成本/供应商锁定评估；由设计团队作出推荐。
3. **AI Interaction Runtime Design**：消息/事件/流式生命周期/Tool Call/取消重连/错误/结构化响应/Human Gate 状态模型与渲染边界。
4. **Old-to-New Architecture Mapping**：旧 Vue 代码、FSR、API packages、状态、设计 tokens、测试能力到新 React 架构的可复用/不可复用映射。
5. **Incremental Migration Plan**：新旧并行策略、最小垂直切片、依赖顺序、回滚和旧前端退役条件。
6. **Implementation Task Breakdown**：建议的 P1/P2…切片、各自目标/边界/验收/依赖；仅作为建议，不创建或激活实现 Task。
7. **Source Audit & Decision Evidence**：精确 repo/ref/path/blob SHA；把已验证事实、推荐、假设、未知和待 Owner 决策分开。
8. 更新本 Task、Task Register、Status Board、项目仓库登记；在 `result/DEV-TASK-165/README.md` 建立证据索引。

## 6. Verification baseline

- 这是只读源码审计 + 架构设计 + 文档任务；不要求运行旧前端或后端，不得把未运行的测试描述为通过。
- 对每个技术选型核验当前维护状态、版本兼容和官方文档；记录核验日期与链接。
- 对关键架构决定给出至少两个可行候选和比较依据；对不需要抽象/状态库的地方也可明确推荐不引入。
- 结构化交互模型必须映射到现有 Response Envelope 八类类型，并列出未知/不兼容版本行为。
- 对每个跨仓库数据/事件/操作流，引用对应协议 ID 或现有 API 契约；不存在的协议/端点明确标记缺口，不得补造线路语义。
- 迁移计划必须覆盖旧 Vue 前端继续运行、React 新应用独立构建/验证、路由/入口切换、回滚与最终退役门。
- 记录 `Idevance/frontend` 仍为空仓库；不得声称已完成构建、测试、CI 或运行验证。

## 7. Acceptance criteria

- [ ] AC-164-01：明确新 React 仓库的产品范围与非目标；不重复设计 Product-centric 四区 IA。
- [ ] AC-164-02：完成旧 Vue 前端、后端相关契约和新空仓库的精确基线审计，所有关键事实带 commit/path/blob provenance。
- [ ] AC-164-03：评估旧 FSR / ADR-FE-001 的框架无关价值与 Vue-specific 部分；说明哪些复用、重写或不采用及原因。
- [ ] AC-164-04：React 分层、模块边界、依赖方向、运行时生命周期、状态所有权和测试 seams 清晰且无循环依赖。
- [ ] AC-164-05：AI Interaction Runtime 覆盖 streaming、Tool Calling、结构化响应、错误、取消/重连、后台 Task/Execution、Human Gate；不把 SDK 类型或前端 UI 当权威。
- [ ] AC-164-06：八类 AI Response Envelope 的消费/渲染映射与未知版本策略明确；没有重新定义后端契约。
- [ ] AC-164-07：认证、权限、Human Gate、默认拒绝和服务端权威边界得到保留；无 AI 自我审批或前端假成功路径。
- [ ] AC-164-08：具体技术栈选择有比较矩阵和维护状态证据；避免无依据堆叠库。
- [ ] AC-164-09：Product-centric 四区 IA、设计系统、TB-015 深链与现有已实现/未实现能力状态均被正确承接。
- [ ] AC-164-10：渐进迁移计划可执行，旧 Vue 应用在 React 达到 Owner 验收前保持运行；明确切换、回滚、退役门。
- [ ] AC-164-11：给出最小垂直切片和后续实现 Task 建议，但没有越权创建/激活实现 Task。
- [ ] AC-164-12：完成独立架构评审；BLOCKER/MAJOR 关闭，条件项处理后提交 Owner 验收。
- [ ] AC-164-13：任务、索引、状态看板、项目仓库登记与结果索引一致。

## 8. Dependencies and risks

- Dependencies: DEV-TASK-139 / DEV-决策-020（已验收 IA）；DEV-TASK-141 / DEV-决策-023（Human Attention）；DEV-TASK-142（旧前端阶段 1/2 as-built）；HCI-01 Goal-chat 设计。
- Risks:
  - 把 Vue/Pinia 特定实现误当作通用架构；
  - 重新设计已验收 IA 或误读后端尚未实现的能力；
  - React AI SDK 内部类型渗入领域 UI，导致供应商锁定；
  - 把 LLM 生成内容当作授权命令；
  - 一次性大爆炸迁移导致现有前端不可用；
  - 新仓库依赖/CI 方案与私有 registry/self-hosted runner 的现实不兼容；
  - 共享能力目录当前 GitHub 可访问性有限，复用审计可能无法完全闭环。

## 9. Authorization boundary

- Authorized actions:
  - 对 `Idevance/frontend`、`Idevance/ai-pm-frontend`、`Idevance/ai-pm`、`Idevance/congition` 及 `Idevance/dev-ai-om` 相关文件进行只读审计；
  - 在 `Idevance/dev-ai-om` 修改本 Task、设计候选、评审请求、索引与 `result/DEV-TASK-165/` 归档；
  - 创建本 Task 的治理 issue（已创建 #54）。
- Prohibited actions:
  - 对任何实现仓库进行源码、依赖、配置、测试、API、schema、protocol 写入；
  - 创建实现分支/PR、merge、release、deployment；
  - 更改现有 Vue 应用的运行入口、部署、生产路由或服务；
  - 运行可能产生真实 LLM/provider 费用、外部副作用或生产/共享数据变更的操作；
  - 将本设计交付视为实现授权。
- Authorization source: Owner 2026-12-26 当前会话明确授权执行 P0 React 前端架构设计。
- Stop conditions: 发现与已验收 IA/HCI-01/后端协议的实质冲突；必须修改 API/wire/授权语义才能实现；需要更改生产路由/部署；需要访问不可用的共享能力目录并因此影响强制复用；或任何要求扩大到实现阶段的事项。记录证据并请求 Owner 决策。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-26 | 项目控制会话 | 核验新仓库为空、旧 Vue 仓库与后端基线、DEV-TASK-139/141/142、HCI-01、FSR 与治理约束；创建治理 Issue #54 | GitHub 精确基线见头部与 §4；[Issue #54](https://github.com/Idevance/dev-ai-om/issues/54) |
| 2026-12-26 | 项目控制会话 | 创建并核验 Task/索引/状态看板/项目仓库登记与初始结果归档；补充 TB-016 目录核查 | Task `cb2375d`→`c2469b1`；Task Register `5f60e54`；Status Board `acf263b`；Project Registry `f569c69`；Archive `19e630e`；Dispatch Prompt `ede5c64`；PC catalog `5c623372` |

## 11. Status log

- 2026-12-26: Created as **Ready / Authorized** — Owner 明确授权执行 P0 架构设计；授权仅覆盖审计、设计、治理文档和结果归档，不含实现。Actor：项目控制会话。

## 12. Completion / closure

只有完成 §7 全部验收标准、独立架构评审及 Owner 验收后，才可标记 Completed。设计接受不自动授权任何实现；后续每个实现切片均须独立 Task 和明确授权。


## 5. Execution update — 2026-12-26

- Current source baselines were rechecked. The earlier empty-repository description is superseded: frontend main is README-only, while DEV-TASK-167 Draft PR #7 contains the App Shell candidate. Its CI runs 51928096855 and 51928100367 passed; independent code review and Owner acceptance remain pending.
- Delivered architecture candidate: [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](../../../result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md).
- Delivered ecosystem selection: [REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md](../../../result/DEV-TASK-165/REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md).
- Delivered runtime design: [AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](../../../result/DEV-TASK-165/AI-INTERACTION-RUNTIME-DESIGN-V0.1.md).
- Delivered Vue-to-React mapping: [OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](../../../result/DEV-TASK-165/OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md).
- Delivered migration plan: [INCREMENTAL-MIGRATION-PLAN-V0.1.md](../../../result/DEV-TASK-165/INCREMENTAL-MIGRATION-PLAN-V0.1.md).
- Candidate status only: independent architecture review and Owner acceptance are not complete. DEV-TASK-166 independent UX review remains a separate gate.
- No source implementation, dependencies, backend API, protocol, deployment, merge or production route was changed by DEV-TASK-165.


## Status log — 2026-12-26

- Ready → In Progress: source audit and architecture design started under the existing design-only authorization.
- Five architecture candidate artifacts delivered under result/DEV-TASK-165.
- Independent architecture review, UX independent review and Owner acceptance remain pending.
- DEV-TASK-167 is a separate implementation task. Its Draft PR #7 CI passed, but this does not change the scope or acceptance status of DEV-TASK-165.

## Status log — 2026-12-26 (independent architecture review round)

- Independent architecture review **completed**: verdict **NEEDS REVISION** — 0 BLOCKER / 6 MAJOR (R-01…R-06) / 9 MINOR (R-07…R-14, R-20) / 5 NOTE (R-15…R-19). Report archived: [INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md](../../result/DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md)（blob `c35c3a9c`，commit `9da9ca7f`）。
- 评审对象核验：五份候选 blob 在评审时（dev-ai-om main `ec9a90e3`）与归档时（`eeaa45a0`）均与评审 Brief 表格逐项一致，候选文档未被评审或归档改动。
- Reviewer independence: fresh LLM reviewer context（未参与候选撰写）；两名独立取证员仅编制事实卷宗（E1 后端/协议、E2 产品约束/复用），未读候选；控制会话做完整性抽查（不改 finding）并提出一处安全面，由评审人独立裁定为 R-20（MINOR，八类 Envelope 唯一写回端点未受统一人工决策门保护）。
- MAJOR 摘要：R-01 Goal-chat 结构化响应契约错配（实际载荷 `metadata.goal_chat_envelope`，候选按旧域八类 `InteractionEnvelope` 设计）；R-02 REST-first 缺显式 Alpha 设计（完成检测/失败不可见/409 一码多义/刷新后在途态）；R-03 路由无 Product 标识与全局层、已批准 DEV-决策-025/026 未反映或标记；R-04 认证/令牌模型自相矛盾（后端 Bearer-only、现有会话 localStorage、候选禁持久化）；R-05 把未验收的 DEV-TASK-166 V0.2 当已接受约束并宣称 Owner 已确认 V1 Shell 基线被取代；R-06 i18n/主题缺失。R-02/R-04/R-05 含需 Owner 裁决事项。
- 按任务 §9：本轮仅交付修复清单（报告 §16.2），不自行修改候选设计；整改后须由独立评审人复核（R-01/R-02 定向复核 + R-20 随检）。报告 §16.5：暂不提交 Owner 验收，须待 MAJOR 整改与独立复核关闭、且与 DEV-TASK-166 独立 UX 评审完成联合一致性核对后进行。本评审不是 Owner 验收，不构成实现授权。

## Status log — 2026-12-27（暂停登记）

- **Paused by Owner decision**：Owner 2026-12-27 明示「frontend 项目暂停，重新以 ai-pm-frontend 为主流开发」（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) D31-1/D31-3）。Status In Progress → **Paused / Blocked**；Authorization → **Suspended**；恢复须 Owner 单独明确决定。
- 冻结内容：R-01…R-06 整改（R-02/R-04/R-05 Owner 裁决项）、独立复核、与 DEV-TASK-166 独立 UX 评审的联合一致性核对、Owner 架构验收，全部随暂停令冻结；已交付五份候选与独立评审报告保留为证据（result/DEV-TASK-165/）。暂停时点冻结见 DEV-决策-031 §2。
- Actor: 项目控制会话（治理登记；本条不产生实现授权）。
