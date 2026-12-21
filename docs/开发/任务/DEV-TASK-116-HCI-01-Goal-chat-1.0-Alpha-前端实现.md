# DEV-TASK-116 — HCI-01 Goal-chat 1.0 Alpha 前端实现

- Task ID: `DEV-TASK-116`
- Type: **IMPLEMENTATION + TEST + REVIEW + EVIDENCE**（前端）
- Status: **Draft — 待 Owner 审批与实施派发**
- Authorization: **未授权实施**。本任务契约经 Owner 指示制定（2026-12-21「goal-chat 前端也需要制定了」）；契约存在不等于实施授权。实施派发、分支写入、PR 创建与合并均须 Owner 明确批准。
- Implementation repo: `Idevance/ai-pm-frontend`（Vue 3.5 + vue-router 5 + Pinia 3 + vue-i18n 11 + reka-ui；vitest + happy-dom；Playwright；`@digua/http` 统一客户端，`sessionFetch` 401→refresh→replay；质量门 vue-tsc / eslint --max-warnings 0 / prettier / check:i18n / check:prism-tokens）
- Backend dependency: ai-pm Goal-chat 后端 S1–S5（PR #81，Open，分支 tip `7a75192b`）；产品语义以 DEV-TASK-115 交付包为准
- 现有候选实现: 分支 `feat/goal-chat-alpha-s6-frontend` @ `765d9aa`（已推送 origin，领先 origin/main `d3ae5f0` 一个提交；**无 PR、未经独立评审、制定时无任务契约覆盖**）
- Normative baseline: [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)（OWNER-AUTHORIZED DEVELOPER HANDOFF，2026-12-21）
- Governance repository: `Idevance/dev-ai-om`（本文件制定基线 `main@acfa32ea`）
- Last Updated: 2026-12-21

## 1. Objective

在 `Idevance/ai-pm-frontend` 交付符合 [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) 的 Goal-chat 前端：自然语言优先的讨论入口、Chat + Subject Workspace 双区域工作台、Goal 识别/确认、Subject 创建/切换/派生、Discussion Outputs 保留/详情/跨上下文发现、Completed/Cancelled 终态与发送端候选材料交接，并通过 HCI-01…HCI-24 中前端可观察场景的自动化测试与证据交付。

DEV-TASK-115 与其历史实现计划（S0–S5）均明确将前端列为非目标；本任务补上前端实现的任务契约，并以「先评审、后整改、再联调」的次序处理已存在的候选分支。

## 2. 上下文基线（认知加载披露）

制定本契约时实际查阅（精确来源）：

| 来源 | 版本/状态 | 用途 |
|---|---|---|
| [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) | OWNER-AUTHORIZED DEVELOPER HANDOFF（2026-12-21） | 产品语义、§3.1–3.10 UX 要求、§4 非目标、§5 HCI-01…HCI-24 验收场景、§6 实现自由度——**规范性优先级第 1** |
| [设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) / [实现准备设计 V0.2](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md) | AI-APPROVED WITH CONDITIONS / OWNER-ACCEPTED WITH CONDITIONS | 上位产品语义与领域模型（规范性优先级 2/3） |
| [S0 API/DTO 契约候选 V0.1](../../../result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md) | 技术参考（V1.0 §7.4） | REST 面（`/v1/pm/goal-chats*`，无 SSE/事件流端点；轮询获取团队回复）；不要求照抄 |
| [技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) | 已批准（Owner 批准基线 `main@943a3f34`） | TB-006（协议优先）、TB-008（npm 作用域 idevance）、TB-010（前端令牌）、TB-012（前端部署走 ai-pm-alpha 管道）、TB-014（无已批事件契约）、TB-015（列表-详情分离，富详情必须可独立寻址） |
| ai-pm-frontend 仓库事实 | origin/main `d3ae5f0`；S6 分支 `765d9aa` diff（11 文件 +1882）；HCI-01A PoC PR #10（Draft）；`fix/ai-interaction-findings` @ `9f553fc`（未合并） | 候选实现现状与工程约定 |
| 状态看板 HCI-01 节 | `main@acfa32ea` | DEV-TASK-114/115 状态与门禁 |

认知领域披露：PC（产品认知）目录中尚无 Goal-chat/HCI-01 条目（2026-12-21 核实）；Goal-chat 产品语义以上表 HCI-01 文档链为权威来源。KB/ProjC 与本任务无直接约束对象。

**审计优先声明**：Goal-chat 前端此前无任何评审/审计记录（仓库内无前端方向审计报告）。本任务 R1 即首次审计；此前缺失如实记录，不以「无审计」推定候选实现正确。

## 3. 现状分类（已设计 / 已实现候选 / 缺口）

- **已设计（权威）**：§3.1–3.10 全部 UX 要求与 HCI-01…HCI-24 验收场景（V1.0）；Subject 可见性服务端强制（[消息追加与 Subject 可见性契约 V0.1](../../设计/HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md)：只在前端过滤消息不合格）；交接发送端边界（§3.9）。
- **已实现候选（未经评审，不构成基线）**：S6 分支已含列表页、双区域工作台、输出详情页、`src/api/goalchat.ts`（约 22 个 REST 函数，与 S0 契约面一致）、路由/导航/双语 i18n、API 单测 6 例；执行中状态以 2.5s 全量轮询模拟（契约内，S0 未定义事件流）。
- **缺口**：组件/视图/e2e 测试为零；无 Pinia store（工作台轮询与多区共享状态用局部 ref）；OwnerScope 创建入口为手动 project/product + ID 表单（疑与 §3.1 自然语言优先冲突，见 §6 D-2）；终态守卫、交接「当前不可提交」明确态、失败可理解呈现（HCI-22/23）等尚未对照评审；TB-015 合规性未核（输出详情已独立路由，goal/handoff 详情寻址性待查）。
- **悬空相关项**：HCI-01A PoC PR #10 为 Draft，其评审发现 A-1…A-5 的修复分支 `fix/ai-interaction-findings`（`9f553fc`）未合并——前端存在两套潜在交互基线，见 §6 D-3。

## 4. Scope

按以下次序执行；每步交付独立可验收。

- **R1 候选实现差距评审（审计）**：对 S6 分支 `765d9aa` 全量对照 V1.0 §2 产品原则、§3.1–3.10、§5 HCI-01…HCI-24、§5.1 通用质量项与 TB-015，产出差距评审报告（发现编号 F-116-xx，精确源 SHA、逐场景结论、与后端 PR #81 的接口一致性核对）。重点核对项：创建入口 OwnerScope 表单 vs §3.1；proposal 卡片仅由最新 `team_reply` envelope 渲染且仅在用户点击后持久化（HCI-03/09/10）；幂等发言与冲突处理（HCI-08，`client_submission_id`，409 `goal_chat_conflict` 不覆盖原内容）；Subject 切换/派生的可见上下文呈现（HCI-05/06/07，服务端强制为前提）；discovery 最小披露（HCI-14/15）；终态保护（HCI-23）；交接「当前不可提交」明确态（§3.9，接收端未实现不得假装成功）；失败与状态反馈不混淆（HCI-22、§5.1）；UI 不暴露 Execution/Context Manifest/fingerprint/CUT ID 等实现术语（§5.1，含 i18n 文案）。
- **R2 整改**：按 R1 发现修复候选实现；补齐 Pinia goalchat store、组件/视图测试（vitest + happy-dom）、TB-015 需要的详情路由、i18n 双语补齐；对照 `fix/ai-interaction-findings` 中与 goalchat 同模式的修复（envelope 字段透传、单一根动作卡、守卫）等价落入 goalchat 视图。
- **R3 联调与 e2e**：对接 ai-pm PR #81 后端跑通主旅程；Playwright e2e 覆盖 HCI-01…HCI-24 中可端到端验证的场景并建立场景→测试映射表；CI 可重复的 e2e 以 HTTP stub（Playwright route mock，按 S0 契约）为准，真实 LLM 主旅程演示另行授权（见 §7 依赖）。
- **R4 独立评审与交付**：由未参与 R1–R3 的评审者对最终 HEAD 做独立实现评审；创建 PR 至 `ai-pm-frontend` main（合并须 Owner 批准）；按 §5.2 归档证据至本仓库 `result/DEV-TASK-116/`（README 索引 + 精确 SHA）。

## 5. Non-goals

- 不实现 SSE/WebSocket/推送：S0 契约未定义事件流，TB-014 无已批事件契约；轮询即 Alpha 契约内选择。如未来引入，须先按 TB-006 在 `protocol/` 立协议，另立任务。
- 不实现 Candidate Intake 接收端 UI、CUT 审阅/确认 UI、CUT 状态镜像（§3.9/HCI-20；CUT 权威在 AI-PM 流程）。
- 不实现多人协作、ACL、邀请、知识库/文件夹/标签、工作流/审批引擎、Agent 管理界面、DDD 编辑器（§4 Alpha 明确不做）。
- 不决定 HCI-01A PoC PR #10 及其修复分支的合并去留（属 HCI-01A 任务线）。
- 不负责 ai-pm 后端 PR #81 的实现/评审/合并；不动部署管道（TB-012 约束下的镜像发布属部署线）。
- 不修改 dev-ai-om 治理文档与本任务基线设计；发现语义缺口走 §8 差异上报。

## 6. 技术决策

- **D-1 续用 S6 分支（建议，R1 结论可推翻）**：以 `feat/goal-chat-alpha-s6-frontend` 为基线整改，不重写。依据：API 客户端已与 S0 契约面对齐、体量小（+1882 行）、重写成本高于整改；风险由 R1 全量对照把关。备选：若 R1 发现结构性语义偏差（如 Subject 上下文呈现违反服务端强制边界），升级为 Owner 决策点。
- **D-2 创建入口的 OwnerScope 交互（待 Owner 裁决候选项）**：§3.1 要求自然语言开始、不预填表单、默认 Product scope；S6 列表页现为手动 project/product + ID 表单，疑违反 HCI-01/§3.1 精神。候选：(a) 去表单化——默认 Product scope，提供「挂到当前项目」轻量选项；(b) 保留轻量选择器。R1 给出差异与影响，按 V1.0 §6 由 Owner 决定后实施。
- **D-3 与 HCI-01A 修复分支的关系**：不等 `fix/ai-interaction-findings` 合并；R2 将其中与 goalchat 同构的交互修复模式直接落地 goalchat 视图。HCI-01A 分支合并决策不阻塞本任务。
- **D-4 状态管理**：引入 `src/stores/goalchat.ts`（Pinia），工作台轮询、Chat 与 Workspace 共享状态、终态守卫集中在 store；视图保持薄。
- **D-5 轮询节奏**：维持 S6 的 2.5s 全量刷新为起点，R2 按 §5.1「状态不混淆」细化（提交中/执行中/失败/完成的判定与呈现；「执行中」= 最后一条用户消息后尚无 team reply）；如性能有问题再优化，不引入事件流。

## 7. Dependencies

- **后端可联调**：ai-pm PR #81（S1–S5）提供 `/v1/pm/goal-chats*` API 的可运行实例（合并或 dev 部署均可）；R3 前不阻塞 R1/R2（可依 S0 契约 + stub 先行）。
- **真实团队回复 = LLM provider 调用**：DEV-TASK-115 授权边界明确排除 provider 调用/成本。本任务 CI e2e 一律 stub；如需真实 LLM 端到端演示，须 Owner 单独授权环境与成本。
- **联调环境**：vite dev :8848（`/api` → `PM_API_URL`）；Worker 激活门在联调环境需开启（生产/共享库不涉及）；本地登录态用 prism_* localStorage 注入；Playwright 定位器点击在该仓库有停滞前科，e2e 用 evaluate JS 点击。
- **部署（信息项）**：前端镜像发布走 ai-pm-alpha 管道（TB-012；full-dev 编排的前端构建路径已死）；本任务不含部署。

## 8. 授权来源、变更控制与证据

- 授权来源：Owner 2026-12-21 指示制定前端任务契约；实施以 Owner 对本契约的批准与派发为门禁。
- 变更控制：V1.0 §6 给予技术实现自由度；凡改变用户可观察行为、权限边界、Subject 可见性、Output 语义、Goal-chat 生命周期或 AI-PM/CUT 权威边界的实现差异，先上报 Owner 决定，不得先斩后奏。
- 提交纪律：ai-pm-frontend 走特性分支 + PR（本仓库主线直推规则不适用）；提交前核对实际 diff 清单，不使用 `git add -A`。
- 证据要求（对齐 V1.0 §5.2，归档 `result/DEV-TASK-116/`）：
  1. R1 差距评审报告（精确源 SHA）；
  2. HCI-01…HCI-24 → 测试映射表及结果（vitest + Playwright；多场景合一需显式标注）；
  3. 主要页面与关键状态截图/录屏：首次讨论、Goal 建议/确认、Subject 切换/派生、Output 草稿/保留/详情、Completed/Cancelled、交接（含「当前不可提交」态）；
  4. 未实现项、限制与外部依赖清单；
  5. PR 与精确 commit、CI 全绿证据（vue-tsc / eslint / prettier / check:i18n / check:prism-tokens / vitest 全量 / 相关 playwright 配置）。

## 9. Acceptance

- [ ] R1 差距评审报告完成且发现逐条有处置（修复/接受并说明/上报 Owner）。
- [ ] HCI-01…HCI-24 前端可观察场景测试映射建立，自动化测试全绿。
- [ ] §5.1 通用质量项核对通过（状态反馈、幂等与刷新恢复、默认拒绝、无实现术语暴露）。
- [ ] 独立评审（R4）PASS 或条件项全部关闭。
- [ ] PR 就绪（合并单独立 Owner 门禁）；证据按 §8 归档 `result/DEV-TASK-116/`。
- [ ] Owner 对前端交付最终验收。

## 10. Execution log

- 2026-12-21：Owner 指示制定 goal-chat 前端任务契约；完成文档面与 ai-pm-frontend 现状面调查（S0–S5 计划无前端步骤；S6 分支 `765d9aa` 为未授权候选实现）；本契约以 Draft 建立，待 Owner 审批与派发。
