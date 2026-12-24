# DEV-TASK-116 — HCI-01 Goal-chat 1.0 Alpha 前端实现

- Task ID: `DEV-TASK-116`
- Type: **IMPLEMENTATION + TEST + REVIEW + EVIDENCE**（前端）
- Status: **In Progress — R2 整改执行中（2026-12-24 Owner「GO」：PR #12 沿用 + 整改范围按 R1 审计建议批准派发）**
- Authorization: **未授权实施**。本任务契约经 Owner 指示制定（2026-12-21「goal-chat 前端也需要制定了」），并按 Owner 复审意见修订为 V1.0 候选（同日，处置记录见 §11）；契约存在不等于实施授权。实施派发、分支写入、PR 创建与合并均须 Owner 明确批准。
- Implementation repo: `Idevance/ai-pm-frontend`（Vue 3.5 + vue-router 5 + Pinia 3 + vue-i18n 11 + reka-ui；vitest + happy-dom；Playwright；`@digua/http` 统一客户端，`sessionFetch` 401→refresh→replay；质量门 vue-tsc / eslint --max-warnings 0 / prettier / check:i18n / check:prism-tokens）
- Backend dependency: ai-pm Goal-chat 后端 S1–S5：[PR #81](https://github.com/Idevance/ai-pm/pull/81)（**Open，未合并**；分支 `feat/goal-chat-alpha-s1-foundation` @ `37fbe0f0`，base `master`，2026-12-21 REST 实测；同日 CI 11/11 绿——CI 绿不等于合并或验收）；**补测 PR #82**（Open @ `8c22f543`，base=#81 head；R3 前与 PR #81 一并核实状态）；**OD-02 裁决（DEV-决策-019 D19-2，2026-12-23）**：`GET /goal-chats/{id}/executions/{eid}` 查询路由在 116 R3 联调前由后端任务补齐（路由面登记 IVP-AI-PM-HTTP-001 随迁）；此前前端保持中性「等待回复」兜底（已实现）；产品语义以 DEV-TASK-115 交付包为准；**Domain Context 边界**：Workspace Domain Context（正式领域对象列表/详情/刷新比较、工作认知完整内容）后端数据来自 DEV-TASK-119（ai-pm PR #83，栈式依赖 PR #81，Open 未合并）/DEV-TASK-122（KB/PC/ProjC V1 服务读取契约，Draft）线，不在 PR #81 `/v1/pm/goal-chats*` 内；派发与 R3 前须再次刷新 PR #81/#82、PR #83 及同仓 ai-pm-frontend 在途线（PR #12/#13）实际状态，不得以本文记录值当作届时状态
- 现有候选交付入口: [ai-pm-frontend PR #12](https://github.com/Idevance/ai-pm-frontend/pull/12) — **Open/Draft，未合并，未经独立评审；候选交付入口不构成验收**。分支 `feat/goal-chat-alpha-s6-frontend` @ `765d9aa84bc674f38c4d8158fc0520211d56f5fb`，base `main@d3ae5f0`，11 文件 +1882/-0（2026-12-21 REST 实测刷新；派发前须再次刷新）。是否沿用该分支由 R1 审计结论确定（R1 给出沿用/重开建议，Owner 派发 R2 时确认）；本契约不预先增设分支管理流程。
- Normative baseline: [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)（OWNER-AUTHORIZED DEVELOPER HANDOFF，2026-12-21）——**唯一产品验收基准**
- UI interaction baseline: [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（**OWNER-CONFIRMED，2026-12-22**）——UI 交互语义规范与 AC-UI-01…AC-UI-15 验收项；包含 Workspace 三 Tab、Goal Header 返回（§4）、创建后询问切换（§5.4/AC-UI-06）、§16 Subject 方案探索语义与导航规则；§13「后端未提供的能力必须标记为依赖/未实现、不得伪造」规则在本任务全程适用；不取代 V1.0 唯一产品验收基准地位
- Acceptance supplement: [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md)（Owner 2026-12-22 提供）——V1.0 §5 的证据级集成验收补充（Subject 切换五项统一刷新、十场景 IA-01…IA-10、API/数据库/集成测试证据纪律；Figma 页面跳转不构成通过）；不改变 V1.0 唯一产品验收基准地位
- Governance repository: `Idevance/dev-ai-om`（本文件制定基线 `main@acfa32ea`；V1.0 候选修订基线 `main@8e255e89`；候选修订二基线 `main@de552bfd`）
- Last Updated: 2026-12-23

## 1. Objective

在 `Idevance/ai-pm-frontend` 交付符合 [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) 的 Goal-chat 前端：自然语言优先的讨论入口、Chat + Subject Workspace 双区域工作台、Goal 识别/确认、Subject 创建/切换/派生、Discussion Outputs 保留/详情/跨上下文发现、Completed/Cancelled 终态与发送端候选材料交接，并通过 HCI-01…HCI-24 中前端可观察场景的自动化测试与证据交付。

DEV-TASK-115 与其历史实现计划（S0–S5）均明确将前端列为非目标；本任务补上前端实现的任务契约，并以「先审计、后整改、再联调」的次序处理已存在的候选交付入口 PR #12。

## 2. 上下文基线（认知加载披露）

制定与修订本契约时实际查阅（精确来源）：

| 来源 | 版本/状态 | 用途 |
|---|---|---|
| [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) | OWNER-AUTHORIZED DEVELOPER HANDOFF（2026-12-21） | 产品语义、§3.1–3.10 UX 要求、§4 非目标、§5 HCI-01…HCI-24 验收场景、§6 实现自由度——**规范性优先级第 1，唯一产品验收基准** |
| [Subject Context 与 Output 引用集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) | OWNER-DIRECTED（Owner 2026-12-22 提供） | V1.0 §5 的证据级补充：Subject 切换五项上下文统一刷新（禁止仅前端路由切换）、十场景 IA-01…IA-10、API/数据库/集成测试证据纪律；Figma 跳转不构成通过 |
| [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | **OWNER-CONFIRMED（2026-12-22）** | **UI 交互语义规范（必读）**：AC-UI-01…AC-UI-15、Workspace 三 Tab（Overview/Domain Context/Outputs）、Goal Header 返回（§4）、创建后询问切换（§5.4/AC-UI-06）、Refresh 与比较（§7.2）、§16 Subject 方案探索语义与 Child 状态导航规则；§13 后端未提供能力的依赖/未实现标注纪律（不得伪造） |
| [设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) / [实现准备设计 V0.2](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md) | AI-APPROVED WITH CONDITIONS / OWNER-ACCEPTED WITH CONDITIONS | 上位产品语义与领域模型（规范性优先级 2/3） |
| [DEV-TASK-118 — Domain Object 可视化](DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md) | Active；ai-pm-frontend PR #13 **Draft @ `3f87415`**（代码层验收 ACCEPT，未合并） | 同仓并行线：Domain Object 可视化 MVP；不以 PR #12 为基线，Workspace 正式集成待其产品验收后另定。本任务不改写其范围、不以 PR #13 为实现前置；派发时实测刷新 PR #13 状态与同仓冲突 |
| [DEV-TASK-119 — Domain Context 数据契约与工作认知刷新](DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md) | Active；ai-pm PR #83（栈式依赖 PR #81，Open 未合并） | **Workspace Domain Context 后端数据契约线**（正式领域对象列表/详情/刷新比较、工作认知完整内容、激活持久化）；其数据来自本线，**不在 PR #81 `/v1/pm/goal-chats*` 内** |
| [DEV-TASK-122 — KB/PC/ProjC V1 服务读取契约设计](DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md) | In Progress；读取契约候选 Draft | 正式领域对象（KB/PC/ProjC）权威读取边界与逻辑契约设计线；为 119/118 上游参考，不是本任务实现接口来源 |
| [S0 API/DTO 契约候选 V0.1](../../../result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md) | 技术参考（V1.0 §7.4） | REST 面（`/v1/pm/goal-chats*`，无 SSE/事件流端点；轮询获取团队回复）；不要求照抄 |
| [技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) | 已批准（Owner 批准基线 `main@943a3f34`） | TB-006（协议优先）、TB-008（npm 作用域 idevance）、TB-010（前端令牌）、TB-012（前端部署走 ai-pm-alpha 管道）、TB-014（无已批事件契约）、TB-015（列表-详情分离，富详情必须可独立寻址） |
| ai-pm-frontend 仓库事实 | origin/main `d3ae5f0`；**PR #12（Open/Draft）** head `765d9aa`（11 文件 +1882，base `d3ae5f0`；2026-12-21 REST 刷新）；HCI-01A PoC PR #10（Draft）；`fix/ai-interaction-findings` @ `9f553fc`（未合并，本任务仅参考——见 D-3） | 候选交付入口与工程约定 |
| 状态看板 HCI-01 节 | `main@acfa32ea`（修订时基线 `8e255e89`） | DEV-TASK-114/115/116 状态与门禁 |

认知领域披露：PC（产品认知）目录中尚无 Goal-chat/HCI-01 条目（2026-12-21 核实）；Goal-chat 产品语义以上表 HCI-01 文档链为权威来源。KB/ProjC 与本任务无直接约束对象。

**审计优先声明**：Goal-chat 前端此前无任何评审/审计记录（仓库内无前端方向审计报告）。本任务 R1 即首次审计；此前缺失如实记录，不以「无审计」推定候选实现正确。

## 3. 现状分类（已设计 / 已实现候选 / 缺口）

- **已设计（权威）**：§3.1–3.10 全部 UX 要求与 HCI-01…HCI-24 验收场景（V1.0）；[UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（AC-UI-01…AC-UI-15、三 Tab、Goal Header、创建后询问切换、§16 导航规则）；Subject 可见性服务端强制（[消息追加与 Subject 可见性契约 V0.1](../../设计/HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md)：只在前端过滤消息不合格）；交接发送端边界（§3.9）。
- **已实现候选（未经评审，不构成基线）**：S6 分支（PR #12，Open/Draft）已含列表页、双区域工作台、输出详情页、`src/api/goalchat.ts`（约 22 个 REST 函数，与 S0 契约面一致）、路由/导航/双语 i18n、API 单测 6 例；数据刷新采用 2.5s 全量轮询（**实现观察值，非设计承诺**，见 D-5）；执行中状态的推断式呈现待 R1 核对（修订后要求以后端返回状态为准，见 D-5）。
- **缺口**：组件/视图/e2e 测试为零；共享状态与终态守卫目前以局部 ref 方式实现，是否满足 D-4 状态管理能力要求待 R1 评估；OwnerScope 创建入口为手动 project/product + ID 表单（与 §3.1 自然语言开始的差距见 D-2）；交接「当前不可提交」明确态、失败可理解呈现（HCI-22/23）等尚未对照评审；TB-015 合规性未核（输出详情已独立路由，goal/handoff 详情寻址性待查）。
- **相关未决线**：HCI-01A PoC PR #10 为 Draft，其评审发现 A-1…A-5 的修复分支 `fix/ai-interaction-findings`（`9f553fc`）未合并。该分支对本任务**仅为参考资料**（D-3）；HCI-01 V1.0 是唯一产品验收基准，不构成第二套交互基线。
- **并行/依赖线边界（非本任务实现范围，F-116-R2）**：Workspace Domain Context（§3.5/HCI-24）后端数据来自 DEV-TASK-119（ai-pm PR #83，栈式依赖 PR #81，Open 未合并）与 DEV-TASK-122（KB/PC/ProjC V1 读取契约设计，Draft）线，**不在 PR #81 `/v1/pm/goal-chats*` 内**；前端对该面在未接通时按 UI §13 标记为依赖/未实现，不伪造对象或比较结果。DEV-TASK-118（ai-pm-frontend PR #13，Draft @ `3f87415`，代码层验收 ACCEPT、未合并）为同仓并行可视化线，不以 PR #12 为基线、Workspace 正式集成待产品验收后另定。R1 须将「Domain Context 后端未接通」与「当前候选代码未实现/差距」分开分类；派发与 R3 前须实测刷新 PR #81/#82、PR #83、PR #12/#13 在途状态。

## 4. Scope

按以下次序执行；每步交付独立可验收。

- **R1 候选实现差距审计（只审计，不重新设计产品）**：对 PR #12 当前 HEAD（审计执行前实测刷新，不得沿用本文记录值）全量对照 V1.0 §2 产品原则、§3.1–3.10、§5 HCI-01…HCI-24、§5.1 通用质量项与 TB-015，并对照 [UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（AC-UI-01…AC-UI-15、Workspace 三 Tab、Goal Header/§4、创建后询问切换/§5.4+AC-UI-06、§7.2 Domain Context、§16 导航规则、§13 依赖/未实现纪律），**逐项标注 PASS / GAP / NOT APPLICABLE**。GAP 项必须给出：对应代码或文档证据（精确源 SHA）、简短差距说明、建议整改方向；标注 NOT APPLICABLE 时附一句理由（如属后端/流程侧场景）。产出差距审计报告（发现编号 `R1-116-xx`，避免与契约修订记录 F-116-01…06 混淆；记录精确源 SHA、逐场景结论、与后端 PR #81 的接口一致性核对）。重点核对项：创建入口与 §3.1/HCI-01 的差距（D-2）；执行中状态呈现是否依据后端返回的生命周期/消息状态渲染、有无前端自行推断（D-5）；proposal 卡片仅由真实 `team_reply` envelope 渲染且仅在用户点击后持久化（HCI-03/09/10）；幂等发言与冲突处理（HCI-08，`client_submission_id`，409 `goal_chat_conflict` 不覆盖原内容）；Subject 切换/派生的可见上下文呈现（HCI-05/06/07，服务端强制为前提）；Subject 切换与 Output 三动作的集成验收补遗十场景（IA-01…IA-10：CurrentSubjectId/Workspace/可见消息集/cognition_digest/Outputs 五项统一刷新、父子与兄弟往返隔离、运行中 Execution 上下文保持、Output 引用/保留/采纳跨切换行为、未保留不误认持久化、兄弟 Child 不受其他 Child 的 Output 操作影响；前端只呈现服务端结果，不自行判定可见性）；discovery 最小披露（HCI-14/15）；终态保护（HCI-23）；交接「当前不可提交」明确态（§3.9，接收端未实现不得假装成功）；失败与状态反馈不混淆（HCI-22、§5.1）；UI 不暴露 Execution/Context Manifest/fingerprint/CUT ID 等实现术语（§5.1，含 i18n 文案）；**UI 交互规范核对项（F-116-R1）**：AC-UI-01…AC-UI-15 逐项处置（初始只展示 Conversation、Goal 查看/修改/明确确认且普通认可不算确认、第一个 Subject 确认不额外创建、Goal Header 返回 Root、Subject 创建须用户明确确认、创建成功后询问是否切换且两种选择均正确、切换后 Conversation/输入框/Workspace 同步、Fork 可见历史隔离、工作认知与正式对象权威区分、对象详情只读与权威来源、刷新比较结果及受影响项且不修改权威对象、Outputs 范围、未明确要求保留不产生持久 Output、未采纳不得表述为已接受决定、Workspace 不残留上一 Subject）；Workspace 三 Tab（Overview/Domain Context/Outputs）；Goal Header 返回行为（§4）；创建后询问切换（§5.4/AC-UI-06）；§16 Subject 方案探索语义（Parent=问题主题、Child=候选方向、Child 隔离；§16 末段 Child 状态下 Conversation 导航区域只显示可点击的实际 ParentSubject 入口、不重复显示当前 Child 标题、多层派生指向直接父）；以及 **UI §13 规则：「后端未提供的能力必须标记为依赖或未实现状态，不得伪造成功结果」**（Domain Context 未接通部分须按依赖/未实现分类，不以前端推断或 stub 冒充已接通）。**上报纪律**：只有产品语义冲突或验收基准不明确时才提交 Owner 裁决（V1.0 §6）；普通技术实现选择按实现自由度处理，不升级为产品决策。
- **R2 整改**：按 R1 发现修复候选实现；补齐组件/视图测试（vitest + happy-dom）；按 D-4 状态管理能力要求落实共享状态一致性与终态守卫（实现方式自选）；补齐 TB-015 需要的详情寻址；i18n 双语补齐；如需参考 `fix/ai-interaction-findings` 中的同类修复，仅作参考、不要求复制（D-3）。本任务改动限本任务范围，不修改/并入 DEV-TASK-118（PR #13）、DEV-TASK-119（PR #83）/122 线；涉及 Domain Context 的界面在 119/122 未接通前按 UI §13 实现依赖/未实现态，不伪造数据。
- **R3 联调与 e2e（测试证据分级）**：建立三类证据并区分边界——
  1. **前端组件和视图测试**（vitest + happy-dom）：验证组件行为及页面状态；
  2. **Playwright + HTTP Stub**（route mock，按 S0 参考契约）：验证前端交互、请求与响应处理；**不代表真实后端集成测试**；
  3. **真实后端联调（tier-3）**：对接 ai-pm PR #81（及补测 PR #82、按需的 DEV-TASK-119/PR #83）可运行实例，验证前后端实际接口与数据契约。**tier-3 默认范围 = 非 LLM 段**：创建、发言幂等/冲突（含 409 不覆盖原内容）、Subject 创建/切换/派生操作、终态保护、交接不可提交态、种子数据验证 Output 面等；**完整 LLM 主旅程（真实团队回复）仅在 Owner 单独授权后交付**（§7）。Workspace Domain Context 的正式领域对象列表/详情/刷新比较数据来自 DEV-TASK-119（PR #83）/122 线，未接通前前端以 stub/未实现态验证，不得记为真实后端联调通过、不得伪造结果。

  CI 可重复的 e2e 以 stub 为准；**不得以 stub 全绿宣称真实端到端集成通过**；场景→测试映射表中每个场景标注证据类别（可多类）。完整 LLM 主旅程需 Owner 单独授权（环境与成本），不在默认执行范围（§7）。
- **R4 独立评审与交付**：由未参与 R1–R3 的评审者执行独立评审；评审必须针对本任务契约及实际实现证据（精确源 SHA、测试结果、运行记录）进行，**不得以开发自评代替**。创建/更新 PR 至 `ai-pm-frontend` main（沿用 PR #12 或按 R1 结论另行处理，合并须 Owner 批准）；按 V1.0 §5.2 归档证据至本仓库 `result/DEV-TASK-116/`（README 索引 + 精确 SHA）。

### 4.1 产品与系统边界（实施全程不可弱化）

以下边界在 R1–R4 各阶段均不得删除或弱化；与实现便利冲突时以边界为准：

1. **Subject 可见性由服务端强制执行**（[消息追加与 Subject 可见性契约 V0.1](../../设计/HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md)）；前端过滤只是呈现层，不承担可见性判定职责。
2. **Proposal 只能来源于真实 team reply**；不得由前端合成、模拟或本地构造 team reply 生成 proposal。stub 层模拟服务端响应属合法测试手段，本边界约束运行时行为。
3. **Proposal 必须经过用户主动确认才能持久化**（HCI-09/10）。
4. **409 冲突不得覆盖用户原始内容**（HCI-08）。
5. **Output 独立保留，并支持详情寻址**（TB-015：富详情必须可独立寻址）。
6. **Discovery 遵循最小披露原则**（HCI-15）。
7. **Completed 与 Cancelled 是终态，必须受到保护**（HCI-23）。
8. **接收端尚未实现时，不得伪造交接成功**；明确呈现「当前不可提交」（§3.9）。
9. **不向用户暴露 CUT 等内部实现术语**（§5.1，含 i18n 文案）。
10. **真实 LLM 旅程需要单独授权**，不属于本任务默认执行范围（§7）。
11. **Subject 切换是上下文切换而非路由跳转**（[集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) §2.1/§4）：切换必须统一刷新 CurrentSubjectId、Workspace 当前 Subject、可见消息集合、cognition_digest、Outputs 五项呈现；前端不建立独立 Conversation/Branch 呈现，不做本地可见性判定；IA 场景的通过证据以后端 API/数据库/集成测试为准，前端 stub 证据不得用于宣称 IA 通过。

## 5. Non-goals

- 不实现 SSE/WebSocket/推送：S0 契约未定义事件流，TB-014 无已批事件契约；轮询即 Alpha 契约内选择（D-5）。如未来引入，须先按 TB-006 在 `protocol/` 立协议，另立任务。
- 不设计第二套生命周期状态机：执行中/终态等呈现一律以后端返回状态为准（D-5）。
- 不把轮询优化扩展为独立性能优化项目（D-5）。
- 不实现 Candidate Intake 接收端 UI、CUT 审阅/确认 UI、CUT 状态镜像（§3.9/HCI-20；CUT 权威在 AI-PM 流程）。
- 不实现多人协作、ACL、邀请、知识库/文件夹/标签、工作流/审批引擎、Agent 管理界面、DDD 编辑器（§4 Alpha 明确不做）。
- 不决定 HCI-01A PoC PR #10 及其修复分支的合并去留（属 HCI-01A 任务线；D-3）。
- 不负责 ai-pm 后端 PR #81 的实现/评审/合并；不动部署管道（TB-012 约束下的镜像发布属部署线）。
- 不修改 dev-ai-om 治理文档与本任务基线设计；发现语义缺口走 §8 差异上报。

## 6. 技术决策

- **D-1 以 PR #12 分支为整改基线（建议，R1 结论可推翻）**：以 `feat/goal-chat-alpha-s6-frontend` @ `765d9aa`（PR #12）为基线整改，不重写。依据：API 客户端已与 S0 契约面对齐、体量小（+1882 行）、重写成本高于整改；风险由 R1 全量差距审计把关。R1 审计后确定是否沿用（沿用则在 PR #12 上推进；发现结构性语义偏差时升级 Owner 决策点）；不因 PR 存在而预先增加分支管理流程。
- **D-2 创建入口与 §3.1 的差距处置（R1 审计项，非既定 Owner 裁决）**：§3.1 要求直接自然语言开始、不预填表单、默认 Product scope、创建失败清楚说明原因；S6 列表页现为手动 project/product + ID 表单。R1 按 HCI-01/§3.1 判定差距性质，GAP 整改方向即 §3.1 本身；具体交互由开发在 V1.0 §6 实现自由度内设计。仅当整改需要改变 §3.1 已确认语义或验收基准不明确时，才提交 Owner 裁决；不把交互实现选择升级为产品决策。
- **D-3 `fix/ai-interaction-findings` 仅为参考资料**：HCI-01 V1.0 是唯一产品验收基准。开发可根据当前代码结构自行选择实现方式；不要求复制该分支实现，不依赖该分支合并才能执行本任务；其合并去留属 HCI-01A 任务线，与本任务解耦。
- **D-4 状态管理（能力要求，不绑定具体实现）**：满足以下能力即可，实现方式由开发选择（可用 Pinia，也可沿用项目现有合理的状态管理方式）：① 共享状态保持一致——Chat、Workspace 等多区域视图对同一 Goal-chat 状态呈现一致；② 状态生命周期清晰——加载/提交中/失败/终态可追溯、不混淆；③ 完成、取消等终态操作受到保护（HCI-23）。**不得把某个具体 Store 文件结构（如 `src/stores/goalchat.ts`）作为验收条件。**
- **D-5 轮询与执行中状态**：2.5 秒仅作为当前实现观察值，不是产品设计承诺。Alpha 阶段继续采用现有轮询方案；页面不活跃时不必持续执行全量刷新（具体策略由开发按现有方案自行选择）；轮询失败必须有明确反馈（不与「执行中/成功」混淆——联动 HCI-22）。不引入 SSE 或 WebSocket；不扩展为独立性能优化项目。**执行中状态展示**：以 ai-pm 后端（PR #81）实际返回的 Goal-chat 生命周期状态与消息状态为唯一展示依据（R1 核对 S0 API 参考与实际响应的字段对应）；前端不得自行推断后端正在执行；状态不明确时使用中性文案（如「等待回复」）；不额外设计第二套生命周期状态机。

## 7. Dependencies

- **后端可联调**：ai-pm PR #81（S1–S5，Open @ `37fbe0f0`，未合并）提供 `/v1/pm/goal-chats*` API 的可运行实例；**补测 PR #82**（Open @ `8c22f543`，base=#81 head）须在 R3 前与 PR #81 一并核实状态（合并或 dev 部署均可）；R3 前不阻塞 R1/R2（可依 S0 契约 + stub 先行）。
- **Domain Context 后端依赖线（119/122，F-116-R2）**：Workspace Domain Context（正式领域对象列表/详情/刷新比较、工作认知完整内容）后端数据来自 DEV-TASK-119（ai-pm PR #83，栈式依赖 PR #81，Open 未合并）/DEV-TASK-122（KB/PC/ProjC V1 服务读取契约设计，Draft）线，**不在 PR #81 `/v1/pm/goal-chats*` 内**；未接通前前端按 UI §13 标记为依赖/未实现，不得伪造对象、详情或比较结果。
- **同仓并行线（ai-pm-frontend）**：DEV-TASK-118 / PR #13（Draft @ `3f87415`，代码层验收 ACCEPT，未合并；Domain Object 可视化 MVP，Workspace 正式集成待产品验收后另定）与既有候选入口 PR #12；本任务不修改/并入其范围、不以 PR #13 为实现前置；派发时实测刷新同仓在途线（PR #12/#13）状态与冲突。
- **真实团队回复 = LLM provider 调用**：DEV-TASK-115 授权边界明确排除 provider 调用/成本。本任务 CI e2e 一律 stub；如需真实 LLM 端到端演示，须 Owner 单独授权环境与成本，不在默认执行范围。
- **测试证据分级**：§4 R3 三类证据边界适用于全部测试交付；stub 证据不作为真实后端集成结论。tier-3 默认范围 = 非 LLM 段（创建、发言幂等/冲突、Subject 操作、终态、交接不可提交态、种子数据验证 Output 面）；完整 LLM 主旅程仅在 Owner 单独授权后交付。
- **联调环境**：vite dev :8848（`/api` → `PM_API_URL`）；Worker 激活门在联调环境需开启（生产/共享库不涉及）；本地登录态用 prism_* localStorage 注入；Playwright 定位器点击在该仓库有停滞前科，e2e 用 evaluate JS 点击。
- **部署（信息项）**：前端镜像发布走 ai-pm-alpha 管道（TB-012；full-dev 编排的前端构建路径已死）；本任务不含部署。

## 8. 授权来源、变更控制与证据

- 授权来源：Owner 2026-12-21 指示制定前端任务契约，同日复审修订（F-116-01…05）；2026-12-22 挂接补遗（F-116-06）；2026-12-23 依据 DEV-REVIEW-116 定向修订（F-116-R1…R8，见 §11）；实施以 Owner 对本契约的批准与派发为门禁。
- 变更控制：V1.0 §6 给予技术实现自由度；凡改变用户可观察行为、权限边界、Subject 可见性、Output 语义、Goal-chat 生命周期或 AI-PM/CUT 权威边界的实现差异，先上报 Owner 决定，不得先斩后奏。
- 提交纪律：ai-pm-frontend 走特性分支 + PR（本仓库主线直推规则不适用）；提交前核对实际 diff 清单，不使用 `git add -A`。
- 证据要求（对齐 V1.0 §5.2，归档 `result/DEV-TASK-116/`）：
  1. 可运行 Alpha 环境或可复现启动说明（V1.0 §5.2 第 1 项；含依赖/环境变量/前置数据与启动步骤）；
  2. R1 差距审计报告（HCI-01…HCI-24、UI 交互规范 V1.0 的 AC-UI-01…AC-UI-15 逐项 PASS/GAP/NOT APPLICABLE；GAP 三要素齐全；精确源 SHA）；
  3. HCI-01…HCI-24、AC-UI-01…AC-UI-15 及 IA-01…IA-10 → 测试映射表及结果，**按 §4 R3 三类证据逐场景标注证据类别**（组件/视图测试、Playwright+stub、真实后端联调；多场景合一需显式标注）；真实后端联调证据单独列出，不得由 stub 证据替代或宣称；IA 场景按[集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) §5 以 API/数据库/集成测试为最终通过证据，前端侧仅标注自身可交付的证据类别；
  4. 主要页面与关键状态截图/录屏：首次讨论、Goal 建议/确认、Subject 切换/派生、Output 草稿/保留/详情、Completed/Cancelled、交接（含「当前不可提交」态）；
  5. 未实现项、限制与外部依赖清单（含 119/122 线 Domain Context 未接通按 UI §13 的依赖/未实现标注）；
  6. PR 与精确 commit、CI 全绿证据（vue-tsc / eslint / prettier / check:i18n / check:prism-tokens / vitest 全量 / 相关 playwright 配置）。

### 8.1 当前待 Owner 裁决/确认事项

1. 本契约 V1.0 候选修订二（DEV-REVIEW-116 定向修订完成）的 Owner 审批、实施派发，以及（可选）R1/R2 修订的定向复核确认（常设门禁；授权来源见上）。
2. R1 差距审计报告提交后，是否沿用 PR #12 分支进入 R2（R1 给出沿用/重开建议，Owner 派发 R2 时确认）。
3. 真实 LLM 旅程授权（如需真实团队回复的联调/演示；环境与成本须 Owner 单独批准，不在默认执行范围）。

除上述外，当前无其他已触发、待裁决的产品语义事项；D-2 为条件触发项（仅当 R1 认定创建入口整改与 §3.1 存在语义冲突或基准不明确时上报）。

## 9. Acceptance

- [ ] R1 差距审计报告完成：HCI-01…HCI-24 与 UI 交互规范 V1.0 的 AC-UI-01…AC-UI-15 逐项 PASS/GAP/NOT APPLICABLE，GAP 附证据/差距说明/整改方向，发现（`R1-116-xx`）逐条有处置（修复/接受并说明/上报 Owner）；UI §13「后端未提供的能力须标记依赖/未实现、不得伪造」已导入。
- [ ] 组件/视图测试与 Playwright+HTTP stub e2e 全绿；场景→测试映射建立并按三类证据标注；stub 结果未用于宣称真实端到端集成通过。
- [ ] 真实后端联调按 R3 分级证据交付：tier-3 默认覆盖**非 LLM 段**（创建、发言幂等/冲突、Subject 操作、终态、交接不可提交态、种子数据验证 Output 面等）并在 ai-pm PR #81（补测 PR #82）实例上跑通；**完整 LLM 主旅程仅在 Owner 单独授权后交付**；实例不可用或后端能力未接通（含 119/122 线 Domain Context）须如实披露为依赖/未实现并单独验收，不伪造、不以 stub/前端推断顶替。
- [ ] §5.1 通用质量项核对通过（状态反馈、幂等与刷新恢复、默认拒绝、无实现术语暴露；执行中状态以后端返回为准）。
- [ ] 独立评审（R4）针对本任务契约及实际实现证据执行，PASS 或条件项全部关闭。
- [ ] PR 就绪（合并单独立 Owner 门禁）；证据按 §8 归档 `result/DEV-TASK-116/`。
- [ ] Owner 对前端交付最终验收。

## 10. Execution log

- 2026-12-21：Owner 指示制定 goal-chat 前端任务契约；完成文档面与 ai-pm-frontend 现状面调查（S0–S5 计划无前端步骤；S6 分支 `765d9aa` 为未授权候选实现）；本契约以 Draft 建立，待 Owner 审批与派发。
- 2026-12-21（V1.0 候选修订）：Owner 复审提出 F-116-01…05 与简化要求；本修订逐项落实（见 §11）。现状基线经 REST 实测刷新：ai-pm-frontend PR #12 Open/Draft，head `765d9aa` 未变，base `main@d3ae5f0`；ai-pm PR #81 Open 未合并，head `37fbe0f0`（同日 CI 11/11 绿，不构成合并或验收）。修订基线 `dev-ai-om main@8e255e89`；修订时实际查阅：HCI-01 V1.0 全文、状态看板 HCI-01 节、`docs/认知/README.md`、`docs/认知/加载-策略.md`。契约通过独立复核前不进入实施阶段。
- 2026-12-22：Owner 提供《Subject Context 与 Output 引用集成验收补遗 V0.1》（F-116-06）；本契约挂接该补遗（文件头、§2 基线表、R1 重点核对项、§4.1 边界 11、§8 证据），契约仍处于「待独立复核 + Owner 审批派发」状态，本次挂接不改变该门禁。挂接时实际查阅：补遗 V0.1 全文（含逐字 Owner 原文与基线对照）、HCI-01 V1.0 §7/§8。
- 2026-12-23（独立复核交付）：正式独立复核完成（独立代理 sess_68b934c8，只读；钉契约 blob `10be6264`）= **CHANGES REQUIRED**——F-116-R1/R2 两项 Major（UI 交互规范 V1.0 零挂接；与 118/119/122 线边界零引用）+ R3…R8 Minor/Info。评审结果：[DEV-REVIEW-116 复核结果](../评审/DEV-REVIEW-116-前端实现契约-独立-复核-结果-2026-12-23.md)。契约进入「待定向修订」状态；R1/R2 修订落地并复核确认后，方可提交 Owner 审批与实施派发（R1 差距审计不受后端 PR #81 合并阻塞；R3 联调受其阻塞）。
- 2026-12-23（V1.0 候选修订二：DEV-REVIEW-116 闭环）：逐项落实 F-116-R1…R8（见 §11）：补挂 UI 交互规范 V1.0 到文件头 N/§2/§4 R1/§8/§9 并导入 UI §13 依赖纪律；补 DEV-TASK-118（PR #13）/119（PR #83）/122 线边界与依赖声明；明确 tier-3 默认非 LLM 段；§8 证据补可运行 Alpha 环境/启动说明；R1 发现编号改 F-116-01…06；补 PR #82（Open @ `8c22f543`）；§4.1 边界 2 补 stub 合法说明；§9/§8.1 状态更新为「修订完成待 Owner 审批派发」。修订基线 `main@de552bfd`；修订时查阅：DEV-REVIEW-116 全文、UI 交互规范 V1.0、DEV-TASK-118/119/122 任务文件、本契约全文；PR/US 状态为文档记录值，派发与 R3 前按文件头/§7 实测刷新。未执行实现。
- 2026-12-24（R2 派发授权）：Owner 审阅 R1 差距审计报告（`d0ab9176`/blob `b1017f7c`）后答复「GO」——**R2 整改派发授权成立**：PR #12 分支沿用（审计建议 A 采纳）；R2 范围按审计建议（P1 全部 + 复验 R1-116-01…06 + 测试为零必入；P2/P3 分期）；后端依赖项（引用/采纳 API、Domain Context 数据面）不入 R2 前端范围，按 D18-4/D19-4 处理。R2 执行提示词已交 Owner（新会话在 ai-pm-frontend 执行）。Actor：控制会话。
- 2026-12-24（R2 整改交付）：R2 完成——21 项全处置（复验 01–06 + 新增 07–20），分支 `be250b5` 已推（PR #12 分支更新）；门禁全绿（eslint/vitest 247 文件 1664 测试/vue-tsc/build/check:i18n/check:prism-tokens/隔离 LF prettier）；顺手修 main 既有违规 2 处 + rolldown-vite 盘符门禁阻塞 + RunnerDownloadsCard token。Actor：R2 执行会话。
- 2026-12-24（定向复核通过归档）：修订提交 `a7091ee2`（blob `ce01fbf5`）经全新实例定向复核 = **通过**——F-116-R1…R8 全 CLOSED（file:line 逐项核验），无新问题（N-0）；旧 §4.1 十一条边界/R1–R4/IA 十场景逐字保留，唯一语义变化（旧 R3「跑通主旅程」→ tier-3 默认非 LLM 段）即 F-116-R3 处方修正。复核报告追加于 [DEV-REVIEW-116 复核结果](../评审/DEV-REVIEW-116-前端实现契约-独立-复核-结果-2026-12-23.md) §6。契约 blob `ce01fbf5` 可提交 Owner 审批与实施派发。

## 11. 修订记录（V1.0 候选，2026-12-21）

| 评审项 | 处置 | 主要落点 |
|---|---|---|
| F-116-01 更新现状基线 | 登记并实测刷新 ai-pm-frontend PR #12（Open/Draft @ `765d9aa`，base `main@d3ae5f0`，11 文件 +1882；REST 2026-12-21）；明确「候选交付入口≠已合并/已评审/已验收」；沿用与否由 R1 结论确定，不预先增设分支管理流程；后端依赖 PR #81 状态同步刷新（`37fbe0f0`，CI 11/11 绿） | 文件头；§2；§3；D-1；§10 |
| F-116-02 放宽状态管理约束 | 删除 `src/stores/goalchat.ts` 硬性要求，改为状态管理能力要求（共享一致/生命周期清晰/终态受保护）；不以具体 Store 文件结构作为验收条件 | D-4；§4 R2；§3 缺口 |
| F-116-03 修正执行中状态定义 | 删除「最后一条用户消息后尚无 team reply」推断规则；改为以后端实际返回的生命周期/消息状态为唯一展示依据，前端不自行推断，不明确时用中性文案（如「等待回复」），不设第二套状态机 | D-5；§4 R1 核对项；§3；§5；§9 |
| F-116-04 明确测试证据边界 | 建立三类证据（组件/视图测试；Playwright+HTTP Stub；真实后端联调）并在映射表逐场景标注；禁止以 stub 全绿宣称真实集成通过；真实 LLM 旅程维持单独授权 | §4 R3；§7；§8 证据；§9 |
| F-116-05 调整 D-3 | `fix/ai-interaction-findings` 降为参考资料；HCI-01 V1.0 为唯一产品验收基准；不要求复制其实现、不依赖其合并 | D-3；§4 R2；§3；§5 |
| F-116-06 挂接 Owner 集成验收补遗（2026-12-22） | 登记 Owner 提供的《Subject Context 与 Output 引用集成验收补遗 V0.1》：Subject 切换五项上下文统一刷新（禁止仅前端路由切换）、十场景 IA-01…IA-10、API/数据库/集成测试证据纪律、Figma 跳转不构成通过；R1 审计与场景映射表纳入 IA 场景；不改变 V1.0 唯一验收基准地位与本契约待复核门禁 | 文件头；§2；§4 R1；§4.1（新增边界 11）；§8 证据；§10；§11 |
| Owner 简化：R1 收敛 | R1 只做差距审计（PASS/GAP/NOT APPLICABLE），不重新设计产品；GAP 三要素（证据/说明/整改方向）；仅语义冲突或基准不明才上报 Owner | §4 R1 |
| Owner 简化：D-5 收敛 | 2.5s 降为观察值；轮询保留；页面不活跃不必持续全量刷新；轮询失败必须有明确反馈；不引入 SSE/WebSocket、不扩展为性能优化项目 | D-5；§5 |
| Owner 简化：R4 强化 | 独立评审保留；必须针对任务契约及实际实现证据，不得以开发自评代替 | §4 R4；§9 |

### V1.0 候选修订二（2026-12-23：DEV-REVIEW-116 闭环修订 F-116-R1…R8）

| 评审项 | 处置 | 主要落点 |
|---|---|---|
| F-116-R1（Major）UI 交互规范零挂接 | 文件头新增 UI interaction baseline（OWNER-CONFIRMED 2026-12-22）；§2 基线表新增 UI 交互规范行；§3「已设计（权威）」补挂；§4 R1 审计范围与重点核对项补 AC-UI-01…AC-UI-15、Workspace 三 Tab、Goal Header/§4、创建后询问切换 §5.4/AC-UI-06、§16 导航规则，并导入 UI §13「后端未提供能力须标记依赖/未实现、不得伪造」；§8 证据与 §9 验收同步补挂 | 文件头；§2；§3；§4 R1；§8 证据；§9 |
| F-116-R2（Major）与 118/119/122 线边界缺失 | 文件头/§3/§7 补边界与依赖声明：Workspace Domain Context 数据来自 DEV-TASK-119（ai-pm PR #83，栈式依赖 PR #81，Open 未合并）/DEV-TASK-122（KB/PC/ProjC V1 读取契约，Draft），不在 PR #81 `/v1/pm/goal-chats*` 内；DEV-TASK-118（ai-pm-frontend PR #13 Draft @ `3f87415`，代码层验收 ACCEPT、未合并）为同仓并行线、不得改写/以 PR #13 为前置；§4 R2/R3 与 §7 要求派发时同仓在途线（PR #12/#13）实测刷新、Domain Context 未接通按依赖/未实现处理 | 文件头；§2；§3；§4 R1/R2/R3；§7；§8 证据 |
| F-116-R3（Minor）tier-3 与 LLM 授权张力 | §4 R3 第 3 项明确 tier-3 默认范围 = 非 LLM 段（创建、发言幂等/冲突、Subject 操作、终态、交接不可提交态、种子数据验证 Output 面）；完整 LLM 主旅程仅在 Owner 单独授权后交付；§7 测试证据分级与 §9 验收同步 | §4 R3；§7；§9 |
| F-116-R4（Minor）证据缺可运行环境 | §8 证据清单新增第 1 项「可运行 Alpha 环境或可复现启动说明（V1.0 §5.2 第 1 项；含依赖/环境变量/前置数据与启动步骤）」，原 1–5 顺延 2–6 | §8 证据 |
| F-116-R5（Info）R1 撞号提示过时 | §4 R1「避免与契约修订记录 F-116-01…05 混淆」更新为 `F-116-01…06` | §4 R1 |
| F-116-R6（Info）补测 PR #82 未提及 | 文件头/§7 补 PR #82（Open @ `8c22f543`，base=#81 head），并要求 R3 前与 PR #81 一并核实状态 | 文件头；§7；§9 |
| F-116-R7（Info）stub 与运行时边界 | §4.1 边界 2 末尾补「stub 层模拟服务端响应属合法测试手段，本边界约束运行时行为」 | §4.1 边界 2 |
| F-116-R8（Info）DEV-TASK-119 前缀歧义 | 知悉，契约不另作处理；后续交叉引用使用精确文件名（本文件已指向 `DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md`） | 无（知悉项） |
