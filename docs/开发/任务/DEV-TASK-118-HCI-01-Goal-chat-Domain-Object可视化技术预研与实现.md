# DEV-TASK-118 — HCI-01 Goal-chat Domain Object 可视化技术预研与实现

- Task ID: `DEV-TASK-118`
- Type: **TECHNICAL DESIGN + FRONTEND IMPLEMENTATION (SVG MVP) + TEST**
- Status: **Active — Owner 已下达任务规范（2026-12-22）；按 §4 交付次序执行**
- Authorization: Owner 于 2026-12-22 通过 HCI-01 开发会话下达《HCI-01 — Domain Object Visualization 技术预研与实现规范》（全文精神已登记于 §2/§4，以 Owner 原文为权威任务内容）。该规范自带交付次序：先技术设计与 View Model 契约，随后 SVG Renderer MVP，独立分支和 PR 交付；**PR 合并、产品验收与扩大实现范围均为 Owner 门禁**。
- Implementation repo: `Idevance/ai-pm-frontend`（Vue 3.5 + TS strict + reka-ui + prism tokens 门禁；vitest + happy-dom；质量门 eslint --max-warnings 0 / vue-tsc / prettier / check:i18n / check:prism-tokens）
- Related tasks: [DEV-TASK-116 — 前端实现](DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md)（**相互独立**；MVP 不以 PR #12 为基线，Workspace 正式集成待 MVP 产品验收后另定）；[DEV-TASK-117 — Figma UI 设计](DEV-TASK-117-HCI-01-Goal-chat-1.0-Alpha-Figma-UI设计.md)（视觉细节可对齐 Figma 产出，但本任务视觉语义以 §4 状态映射为准）
- Governance repository: `Idevance/dev-ai-om`
- Last Updated: 2026-12-25

## 1. Objective

为 Goal-chat Workspace 建立统一的 Domain Object 可视化架构：Domain Object 是权威领域对象，Renderer 只是可视化层；SVG / Three.js 不得成为领域对象的数据来源或业务状态管理者。第一阶段交付技术设计 + View Model 契约与 SVG Renderer MVP；Three.js 仅作为独立 Renderer 适配器方案（设计，不实现）。

## 2. 上下文基线（认知加载披露）

制定本契约与技术设计时实际查阅（精确来源，均为 dev-ai-om `main@fccf5433`）：

| 来源 | 版本/状态 | 用途 |
|---|---|---|
| Owner《Domain Object Visualization 技术预研与实现规范》 | 2026-12-22 下达 | **权威任务内容**：四层架构、四态分离、Subject 隔离、Renderer 选择、统一视觉规范、技术边界、8 条验收测试、交付次序 |
| [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | OWNER-CONFIRMED（2026-12-22） | §7.2 Domain Context（工作认知 vs 正式领域对象的权威边界）、§13 后端依赖边界（正式领域对象引用/详情/刷新比较的数据契约尚缺；禁止解析 cognition_digest 猜测正式对象） |
| [HCI-01 Goal-chat 独立领域模型 V0.1](../../设计/HCI-01-Goal-chat-独立领域模型-V0.1.md) | PROPOSED | Subject/GoalChat 语义；**该模型当前没有激活记录实体**——本任务引入的 SubjectId×DomainObjectId 激活记录是新领域概念，后端持久化与 API 属未来独立任务（见 §6） |
| [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) | OWNER-AUTHORIZED DEVELOPER HANDOFF | §6 实现自由度（代码结构/库/测试框架由开发选择；不改产品语义无需重新审批） |
| [技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) | 已批准（`main@395a74bf`） | TB-006（协议优先：未来激活 API 契约须走协议纪律）、TB-015（列表-详情分离：Inspect 详情寻址要求） |
| ai-pm-frontend 仓库事实 | 探查于 2026-12-22（本会话独立核查） | `src/lib/viz/` 已有渲染器插拔层（ADR-VIZ-003「spec 零渲染器专属字段」、`VizGraphRenderer` 契约、G6 5 适配器）；goal-chat S6（PR #12，未合并）无任何 Domain Object/activation 建模；图形渲染现状全走 G6，无 three/d3 直接依赖 |

认知领域披露：PC 目录尚无 Goal-chat/HCI-01 条目；Goal-chat 产品语义以上表 HCI-01 文档链为权威来源。KB/ProjC 与本任务无直接约束对象。

## 3. 现状分类

- **已设计（权威）**：Owner 任务规范全文（架构/状态/隔离/视觉/边界/验收）；UI 交互规范 §7.2B 正式领域对象展示规则与 §13 前端依赖边界。
- **已实现（代码事实）**：ai-pm-frontend 的 viz 插拔层与 G6 渲染器；goal-chat S6 候选分支（未合并、未评审）中 Domain Object 仅以 `WorkspaceView.cognition.objects[]` 匿名内联形状出现（工作认知展示，非权威数据层，不得作为本架构的数据来源）。
- **缺口**：①激活记录（SubjectId×DomainObjectId）无任何持久化与 API；②正式领域对象引用/详情数据契约未提供（UI 规范 §13 已声明）；③可视化 View Model / SVG Renderer 无任何实现。MVP 前端必须以「契约缝隙 + 降级显示」处理 ①②（验收测试 7：缺失权威数据时显示 Unknown / Unavailable，不伪造 Inactive）。

## 4. Scope 与交付次序

- **D1 技术设计 + View Model 契约（本仓库）**：[HCI-01 Goal-chat Domain Object 可视化技术设计与 View Model 契约 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md)。含：四层架构、View Model 类型定义全文、四态（lifecycle/activation/selection/visibility）语义与 Unknown≠Inactive 判定、Subject 隔离与切换流程、Renderer 契约与 SVG MVP 设计、统一视觉规范映射（颜色非唯一提示）、Three.js 适配方案、激活记录后端契约缺口登记、8 条验收测试映射。
- **D2 SVG Renderer MVP（ai-pm-frontend，独立分支 + Draft PR）**：View Model 类型与纯函数（无框架依赖）、SVG 渲染器（零新增依赖、确定性布局）、Vue 包装组件、状态展示示例（demo 路由 + 固定夹具数据）、Subject 切换测试、激活隔离测试、降级显示测试；五项质量门全绿。MVP 不基于 PR #12 分支，不与其耦合。
- **D3 Three.js 适配方案**：仅设计文档章节；不实现代码、不引入 three 依赖（Owner 规范 §四：不为简单状态高亮引入 Three.js）。

### 4.1 技术边界（实施全程不可弱化，源自 Owner 规范 §六）

1. Renderer 不负责业务状态变更；不直接访问数据库；不决定对象是否激活。
2. 不允许通过视觉状态反向修改领域状态；激活操作必须经过应用服务和授权流程。
3. 对象数据与渲染坐标分离；对象身份使用稳定 ID（authority/type/object_id 三元组），不使用 SVG Element ID 或 Three.js Mesh ID 作为领域身份。
4. 禁止通过 cognition_digest 推断正式领域对象或其激活状态。
5. 禁止将 Active 与 Selected 混为一谈；lifecycleStatus / activationState / selectionState / visibilityState 四态互不替代。
6. 不修改正式 Domain Object 的权威数据结构，不擅自引入新的领域生命周期。

## 5. Non-goals

- 不实现 Three.js 代码与依赖；不做 Workspace（S6 工作台）正式集成；不做后端激活 API / 持久化实现（属未来独立后端任务，先在 D1 登记契约缺口与建议形态）。
- 不改 PR #12 / DEV-TASK-116 的范围与结论；不解决其 R1/R2 事项。
- 不实现正式领域对象引用/详情/刷新比较的数据契约本身（后端职责）；MVP 用夹具与降级态覆盖。
- 不引入 SSE/WebSocket、图数据库、图布局重依赖（d3-force 等）；Alpha 保持零新增运行时依赖。
- 不把 Goal/Output/Subject 等 GoalChat 内部对象纳入本 MVP 可视化范围（它们有各自 Workspace 呈现；扩展属「扩大实现范围」，待产品验收）。

## 6. Dependencies

- **后端契约缺口（已披露，不阻塞 MVP）**：激活记录持久化 + 正式领域对象引用 API 均不存在。MVP 通过应用服务接口 + 夹具/降级实现交付；真实后端契约须按 TB-006 协议纪律另立后端任务设计并经 Owner 批准后实施。MVP 中 Activate/Deactivate 意图在后端契约缺失时不得伪造成功。**2026-12-22 更新**：缺口已由 [DEV-TASK-119](DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md) 承接设计（[契约 V0.1](../../设计/HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md)，引用本任务设计文档 §3.3/§10 与 O-2/O-3 提议）；后端实现（ai-pm `feat/goal-chat-domain-context`）按 119 任务推进，前端接入属「扩大实现范围」，待 MVP 验收后另授权。
- **DEV-TASK-116**：独立推进；本任务 MVP 合并不以其为前提；Workspace 集成时机由 Owner 在 MVP 验收时决定。
- **联调环境**：vite dev :8848；MVP 为纯前端组件与 demo，不依赖真实后端。

## 7. Acceptance

- [ ] D1 设计文档交付且 Owner 未提出阻断性异议（含 View Model 契约、四态语义、视觉映射、Three.js 方案、测试映射）。**已交付**：V0.1（`be0b7481`）+ 实现收敛勘误（见执行日志）；Owner 复核待反馈。
- [x] D2 独立分支 + Draft PR：View Model 契约实现与 D1 文档一致；SVG 渲染器 + Vue 组件 + demo 示例可运行。**已交付分支** `3aaa919` 并推送；PR #13 已由 Owner 建立（Draft）。2026-12-23 代码层最终验收 **ACCEPT** @ `3f87415`（见执行日志与 `result/DEV-TASK-118/` 报告）。
- [x] Owner 8 条验收测试逐条映射到测试用例并全绿（第 8 条 Three.js 等价性为设计期契约要求，实际验证随未来 Three.js 适配器任务执行——已作为显式延后登记）：1–7 映射测试全绿，8 显式延后。
- [x] 五项质量门全绿（eslint --max-warnings 0 / vue-tsc / prettier / check:i18n / check:prism-tokens / vitest 全量 1676/1676；prettier 全仓告警为 Windows CRLF 检出存量噪音，与本次改动无关，分支文件单项 `prettier --check` 通过）。
- [ ] PR 合并、产品验收单独立 Owner 门禁；扩大实现范围（Three.js 实现、Workspace 集成、激活后端）待产品验收后另行授权。（2026-12-25 更新：PR #13 已按 Owner「先合并，一次性验收」指令完成 squash 合并入 main @ `91fc2dd`，见执行日志；**产品验收仍待 Owner**，扩大实现范围授权状态不变。）

## 8. Execution log

- 2026-12-22：Owner 下达任务规范；本契约登记（dev-ai-om main @ `a2ea7a81`）；D1 技术设计文档同日交付（`be0b7481`）。
- 2026-12-22（D1 勘误，随 D2 实现收敛，不改产品语义）：设计文档补记五处（DomainObjectData.availability 字段；节点 activation 呈现态并入 "unknown"；InteractionOverlay.pending；rendererSvg.ts 命名遵循仓库惯例；验收测试 6 的 MVP 边界——完整刷新恢复随后端激活契约落地）。
- 2026-12-22（D2 交付）：ai-pm-frontend 分支 `feat/goal-chat-domain-object-viz-svg-mvp`（base `origin/main@d3ae5f0`）提交 `3aaa919`（15 文件 +2877 行）：`src/lib/domain-object-viz/`（types/viewmodel/layout/rendererSvg/service/fixtures + viewmodel/service 测试）、`DomainObjectVizCanvas.vue`（+组件测试）、`DomainObjectVizDemoView.vue`（+流程测试）、路由 `/goal-chat/domain-object-viz-demo`、`locales/{zh-CN,en}/domainViz.yaml`。证据：模块+组件+示例页测试 51/51 绿（Owner 验收测试 1–7 逐条映射）；全量 vitest 1676/1676 绿；vue-tsc / eslint --max-warnings 0 / check:i18n（54 命名空间对齐、无新增硬编码）/ check:prism-tokens 绿。分支已推送 origin；**Draft PR 创建受 PAT 权限限制**（GraphQL `repository.defaultBranchRef` 403；REST POST /pulls 422 "not all refs are readable"——PAT 在 ai-pm-frontend 缺 Contents/PR 创建权限，与既往记录一致），待 Owner 经 https://github.com/Idevance/ai-pm-frontend/compare/main...feat/goal-chat-domain-object-viz-svg-mvp 创建（PR 标题与正文已备妥，见本仓库会话报告）。
- 2026-12-22（PR #13 建立并独立评审 → R1–R5 修复轮）：Owner 建立 [PR #13](https://github.com/Idevance/ai-pm-frontend/pull/13)（Draft @ `3aaa919`）；独立评审提出 5 项 P1（R1 Subject 异步加载竞态、R2 pending 未按 Subject 隔离、R3 availability 与激活通道混合、R4 SVG 根节点 role=img 扁平化交互后代、R5 unknown/pending 被暴露为 inactive）。**同分支单提交 `de9b719`（9 文件 +664/-46）完成全部修复**：R1 请求代次守卫（仅最新加载可提交 VM；切换清空旧 VM + loading 显式呈现）、R2 在途操作按 (subjectId,ref) 隔离且归属在提交时捕获（旧 Subject 完成只落服务权威、不触碰当前视图/错误）、R3 availability 只由对象数据通道+权威显式声明决定（激活通道缺陷仅 activation=unknown）、R4 根节点 role=group+aria-label/desc、R5 aria-pressed 仅对确定 active/inactive 输出 + pending 用 aria-busy。新增确定性测试 17 例（GatedService FIFO 放行，无随机时序/延长 timeout）：模块 68/68、全量 vitest 1693/1693、vue-tsc / eslint --max-warnings 0 / check:i18n（+2 key：canvas.label/description）/ check:prism-tokens 全绿；仓库无 Actions workflow（评审门禁第 9 项 CI = N/A）。PR #13 修复评论已发布（comment `7937696502`，含修复说明/测试/门禁/新 HEAD/未解决事项=无）。停止条件遵守：未合并、未转 Ready、未实现 Three.js/Workspace 集成/后端持久化、未动 DEV-TASK-116/PR #12/`src/lib/viz`、O-1…O-5 未写成既决。设计文档同步勘误⑥（`a77159ed` 后提交）。
- 2026-12-22～23（后续修复轮，提交标签为 "DEV-TASK-120"，编号冲突披露见下）：`d40c3cd` AvailabilityState 收敛为二值 `available | unavailable`（P2 类型收敛，勘误⑦代码侧落地）；`7541cd0` 权威边界收敛 ProjC-only（勘误⑧代码侧落地：`authority="PROJC"`、canonical ref 为 `projc/...`，KB/PC 不再作为并列权威）；`c09d6a8`+`8459cdb` canonical ref 严格解析（拒绝边缘/段内空白，无隐式 trim）；`3f87415` `loadSubject`/`runActivation` Promise 拒绝捕获 + 权威快照恢复（R2 异常处理轮）。全程同分支 fast-forward，PR #13 保持 Draft/OPEN。
- 2026-12-23（代码层最终验收归档）：产品负责人经 ChatGPT 独立最终验收裁定 **ACCEPT —— 代码与设计实现验收通过**，验收 HEAD `3f87415c4b9a4b509778507842c9191bde64750a`。归档核验：GitHub PR #13 OPEN/Draft/未合并，HEAD 与验收 SHA 一致（REST API 核验于 2026-12-23）；未合并、未转 Ready、未清理分支；已验收业务代码零修改。最终验收报告与下一阶段分析：`result/DEV-TASK-118/DEV-TASK-120-FINAL-ACCEPTANCE-AND-NEXT-STAGE.md`（文件名沿用派发名；索引见同目录 README）。
- 2026-12-23（非阻断遗留两项登记，不建 R3、不在本任务内修复）：①`locales/{zh-CN,en}/domainViz.yaml` 的 `notices.activateOpFailed`/`deactivateOpFailed` 文案声称「已重新读取权威激活记录」，但恢复查询本身可能再次失败、文案可能不实——后续按 Owner 建议文案修改（见报告 §3）；②D1 设计文档对 availability 的历史定义存在残留，以当前代码语义为准（`AvailabilityState = available | unavailable`；activation 通道不完整时 `activation = unknown`；激活通道完整性不影响对象 availability），文档清理属 Owner 授权的独立文档勘误，不在本任务内修改设计文档。
- 2026-12-23（编号冲突披露，待 Owner 裁定规范映射）：提交 `7541cd0`…`3f87415` 携带的 "DEV-TASK-120" 提交标签与本仓库登记册 [DEV-TASK-120](DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md)（Cognition Explorer 只读读取契约**设计**任务，独立 In Progress）冲突。PR #13 及其全部修复轮的登记归属是本任务（DEV-TASK-118）；本次归档按登记归属落入 DEV-TASK-118，未触碰登记册 DEV-TASK-120 文档及其 `result/DEV-TASK-120/` 目录。
- 2026-12-25（PR #13 squash 合并入 main——Owner「先合并，一次性验收」指令执行序列）：授权来源为 Owner 合并执行指令（2026-12-25）；合并会话在 ai-pm-frontend 亲跑全序列，事实登记如下。
  - **侦察**：origin/main `b0957268`；分支 tip `3f87415` 与代码层 ACCEPT SHA 一致；merge-base `d3ae5f0`（2026-12-21）；分支无 IA 阶段 1/2 提交（预期）；分支 vs main 变更文件交叠仅 `src/router/index.ts`（符合已知）。
  - **Rebase**：`3f87415` rebase 至 `origin/main@b0957268`，**7/7 提交零冲突自动合并**（router 双侧改动文本区不交叠）；事后核验双方语义共存——main 侧 `/goal-chat/:goalChatId` 参数路由、`/admin/sem-ops/runners/:runnerId` 等与分支侧 `/goal-chat/domain-object-viz-demo` 静态路由同文件并存，无 Goal-chat/IA 语义分歧。rebase 后分支 tip `96706f1`。
  - **合并序列内修复 `d6c3533`（分支文件内，行为变化披露）**：rebase 后首次 `pnpm build` 被 build/release-guard mock 门禁拦截——`DomainObjectVizDemoView` chunk 静态包含 `src/lib/domain-object-viz/fixtures.ts`，命中「发布产物禁止 fixtures/demo 模块」闸（该 gate 在旧基线 `d3ae5f0` 与新 main 同字节存在，即分支原样在旧基线同样过不了发布构建）。修复为 demo 路由注册加 `import.meta.env.DEV` 内联门（同 `fsrRoutesReady` Review-Fix-6 已验证静态折叠形态）：**发布构建下 `/goal-chat/domain-object-viz-demo` 路由不存在（页面为纯 fixture 演示页，按 2026-11-08 发布前端禁止 mock 数据裁决不放行发布产物）；dev server 与单测（vitest DEV=true）行为不变**；已验收组件/测试代码零修改，产物经 grep 校验不含任何 domain-object-viz 模块。
  - **门槛（rebase 后亲跑）**：pnpm install PASS；eslint 分支 13 个代码文件 0 error/0 warning，全量 `lint:eslint` 唯一红为 `src/styles/tokens.test.ts:248` 一处 prettier 格式违规——经三处字节比对（origin/main `b0957268`/分支 tip/工作区一致）确证为 **main 既有债务（#17 token V3 引入，非本分支或 rebase 引入）**，超出「只动本分支文件」授权边界，经合并执行会话 Owner 授权以独立 style 提交 `ef3e65a` 前置修复（3+/3- 纯格式，tokens 测试 13/13）；vue-tsc 0 错误；vitest 全量 **263 文件/1850 用例全绿**；build PASS；check:i18n 55 命名空间/6707 key 对齐、无新增硬编码。
  - **Squash 合并**：`git merge --squash` 干净（14 新文件 + router 修改，与分支变更集一致）；单提交 `91fc2dd`「feat: Domain Object 可视化 SVG MVP（DEV-TASK-118，Owner 终验收 ACCEPT @ 3f87415；一次性验收序列）」推送成功（`ef3e65a..91fc2dd`）。**合并后 main @ `91fc2dd` 六项门槛复跑全绿**（eslint 全量 --no-cache / vue-tsc 0 错误 / vitest 263/1850 / build / check:i18n）。
  - **PR #13 状态注记**：本地 squash 合并已完成（main `91fc2dd`）；GitHub 侧 PR #13 关闭/转由后续处理属 Owner 权限，本会话未操作；rebase 后的分支本地 tip（`d6c3533`）未推送 origin，远端分支仍停在 `3f87415`，分支清理未执行。2026-12-23 登记的两项非阻断遗留（i18n 文案①②）未触碰，仍待后续处理。
