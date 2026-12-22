# HCI-01 Goal-chat 1.0 Alpha — 开发交付要求与验收标准 V1.0

- 日期：2026-12-21
- 关联任务：DEV-TASK-115
- 产品基线：[HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)
- 设计补充：[Goal-chat 实现准备设计 V0.2](HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md)
- 状态：**OWNER-AUTHORIZED DEVELOPER HANDOFF**
- 本文目的：向开发团队说明用户体验应实现什么、必须遵守哪些产品语义，以及如何验收。本文不规定具体代码、数据库实现、框架、文件结构或开发步骤。

## 1. 交付目标

交付一个自然语言优先的 Goal-chat 工作空间。用户围绕一个 Idea、问题或目标与固定的 LLM 软件团队持续讨论；系统理解讨论内容、逐步整理 Goal 和 Subject，并帮助用户形成可独立保留的 Discussion Outputs。

用户不需要先填写 Goal、Subject、Project 归属、Agent 或执行参数。系统主动理解和组织；重要决定由用户作出。

**核心体验：用户只与一个团队界面交互。Chat 负责讨论，Subject Workspace 展示当前主题的工作认知和已保留成果。**

## 2. 产品原则（必须遵守）

1. **自然语言优先**：用户通过正常对话表达意图，不强制使用内部对象名、ID 或复杂表单。
2. **LLM 主动结构化**：LLM 可识别 Goal、Subject、成果和下一步建议，但建议不等于用户决定。
3. **用户掌握重要决定**：Goal 确认、Subject 创建/切换/派生、成果保留/采纳、Goal-chat 完成/取消、成果交接均由用户明确决定。
4. **单一团队界面**：八种专业职责是团队内部协作分工，不向用户展示 Agent 管理、工作流编排或八条独立回复。
5. **上下文清晰隔离**：Subject 切换改变当前讨论上下文；派生 Subject 继承明确的历史边界，不读取父 Subject 后续内容。
6. **保留不等于采纳**：Discussion Output 被保留、查看、引用，不代表当前 Subject 已接受其观点。
7. **交接不等于正式变更**：Goal-chat 交接候选材料不创建 CUT；正式 CUT 由 AI-PM 管理并由用户在 AI-PM 流程中确认。
8. **最小闭环**：不为 Alpha 引入通用知识库、复杂审批、通用工作流、多人协作 ACL 或完整编辑器。

## 3. 用户体验与功能要求

### 3.1 开始讨论

- 用户可以直接输入自然语言开始讨论。
- 系统自动创建 Goal-chat、MainConversation 和初始 Root Subject。
- 不要求用户预先填写 Goal 或 Subject。
- 默认 Owner Scope 为 Product；只有主要目标明确属于一个 Project 时才归属该 Project。
- 创建失败时清楚说明原因，不创建半成品工作空间。

### 3.2 团队回复

- Team Lead 统一组织团队，按问题需要调用专业职责。
- 用户每次看到一条统一团队回复。
- 回复应区分事实、推测、假设、未知和建议；出现实质分歧时简要说明分歧和依据。
- 不要求每轮八个角色全部发言，也不向用户暴露 Agent 调度细节。
- 用户决定方向；团队可以纠正事实错误，不得为了迎合而改变事实。

### 3.3 Goal 识别与确认

- LLM 可以从讨论中提出 Goal 草稿，字段为 Title、Description、Background、Expected Outcome。
- Goal 状态只有 Pending / Confirmed；字段允许为空。
- LLM 的识别、建议或用户普通对话认可，不自动确认 Goal。
- 只有用户明确确认后，Goal 才变为 Confirmed。
- 用户修改已确认 Goal 的内容后，Goal 回到 Pending，等待再次确认。
- Goal 确认不结束 Goal-chat，不创建 CUT、Task 或正式 Product/Project Goal。

### 3.4 Subject 与上下文

- Root Subject 自动建立。
- LLM 可以识别新主题并提出创建/派生建议；用户决定是否创建、切换、派生、拆分或合并。
- Subject 是讨论主题和上下文边界，不是 Task、独立 Conversation 或 Branch。
- 用户切换 Subject 后，新的讨论使用新 Subject 的可见上下文。
- 从父 Subject 的某条可见消息派生子 Subject 时，子 Subject 可见父 Subject 在该消息（含）之前的可见历史，以及自己的后续消息；不可见父 Subject 在该边界之后的消息。
- 派生不复制消息正文；父子 Subject 后续独立演进。
- 已开始处理的用户消息固定属于提交时的 Subject；用户之后切换 Subject，不得改变该次处理的上下文或回复归属。
- Subject 数量超过 20 时可以提醒用户考虑拆分 Goal-chat；20 是建议阈值，不是限制。

### 3.5 Chat 与 Subject Workspace

- 采用 Chat + Subject Workspace 双区域体验。
- Chat 是自然语言讨论、提出建议、修改和保留成果的主要界面。
- Workspace 展示当前 Subject 的持续工作认知和相关领域对象；它不是第二条聊天记录。
- Domain Object 默认展示摘要；用户主动打开时可查看完整对象。
- 正式 Domain Object 仍由其权威领域管理；Workspace 中的工作认知不得伪装成正式定义。
- 用户可主动刷新当前 DDD 设计；系统比较权威对象与当前工作认知，提示受影响内容。刷新不等于修改权威对象。
- 不要求 Alpha 实现完整 DDD 编辑器或自动同步系统。

### 3.6 Discussion Outputs（讨论成果）

- Output 是讨论中形成、可独立理解和复用的认知成果；不是每条消息副本，也不是 Goal、正式 Domain Object、CUT 或 Task。
- LLM 可以识别有价值内容并提出 Output 草稿；草稿本身不持久保留。
- 只有用户明确要求保留/确认后，才形成持久 Output。用户可以自然语言要求修改、保留、暂不保留或继续讨论。
- Output 最少包含标题、内容/摘要、来源 Subject 和相关源 Message。
- Output 可标记 Draft / Confirmed 等成熟度；成熟度不表示权限、正式批准或采纳。
- 用户可保留正面结论、被否定方案、反例和否定原因；保留只表示有参考价值，不表示认可。
- 当前 Subject Workspace 的“讨论成果”区域只列出当前 Subject 自身形成的已保留 Outputs，以及按规则明确引用/提供给当前 Subject 的成果。
- 列表显示标题、简短摘要、来源 Subject 和必要成熟度提示；完整内容和来源消息按需查看。
- 修改 Output 内容不得改变原始来源关系。实质不同的新综合成果由用户明确要求保留时，创建新 Output 并保留来源引用，不覆盖旧 Output。
- Goal-chat Completed 或 Cancelled 后，已保留 Outputs 继续存在；不要求用户整理全部临时草稿。

### 3.7 跨 Subject / Goal-chat 发现与引用

- 用户可用自然语言要求查找、比较或参考旧成果，不要求知道内部 ID 或填写搜索表单。
- 发现只在用户当前有权发现的范围内进行；跨 Subject 遵守 Public Output 规则，跨 Goal-chat 还需通过对应 OwnerScope 授权。
- 用户只说“找一下/有没有”时，只展示完成匹配所需的最小信息，例如标题、摘要、来源和匹配理由；不自动读取完整正文。
- 用户明确要求查看详情或参考/使用/比较/分析后，才在权限允许范围内读取所需内容。
- 多个实质候选且歧义会影响结论时，只提出一个聚焦澄清问题；匹配明确时直接继续。
- 引用必须保留来源身份；引用不等于采纳。要把来源观点作为当前 Subject 已接受结论或决定，必须由用户明确确认。
- 新综合成果只有用户明确要求保留，才创建当前 Goal-chat/Subject 的新 Output，并记录来源 Output；不改变原 Output 所有权。
- 权限无法验证或访问被拒绝时，不读取、不泄露受限内容或其存在性。

### 3.8 Goal-chat 完成与取消

- Goal-chat 状态只有 Active、Completed、Cancelled。
- 只有用户可以确认 Completed 或 Cancelled；LLM 只能建议。
- Completed / Cancelled 是终态，不重新打开。继续探索时创建新的 Goal-chat，可选择引用旧成果。
- Cancelled：保留讨论历史和此前已保留的 Outputs；不要求最终整理、不进入交接、不创建 CUT。
- Completed：允许用户整理成果并选择零项或多项 Outputs 进入交接；用户可以选择不交接任何内容。
- Completed 不强制创建 Goal、CUT、Task 或正式认知变更。

### 3.9 候选材料交接与 AI-PM 边界

- 只有 Goal-chat 已 Completed 且用户明确选择成果并确认交接时，才进入交接流程。
- Goal-chat 提交的是认知变更候选材料及来源关系，不是 CUT。
- AI-PM 接收端负责受理记录、正式 CUT 草案及其生命周期；CUT 可以为零、一条或多条。
- Goal-chat 不生成 CUT ID、不确认 CUT、不冻结 CUT、不镜像 CUT 状态，也不等待 CUT 下游处理完成。
- 用户在 Goal-chat 选择成果，不替代其在 AI-PM 中逐条审阅和确认 CUT。
- Candidate Intake 接收端若尚未实现或未获批准，不得假装交接成功；应明确告知用户当前不可提交。

### 3.10 访问边界

- Goal-chat 有且仅有一个 Owner Scope：Project 或 Product。
- Product-scoped 访问要求当前 active human 是该 Product 的有效 Product Member（Owner 或 Member），且 Product 状态为 normal；owning Team membership 本身不授予访问权。
- Project-scoped interactive/off 人类访问按 Project 当前 owning Team 的有效成员关系；其他通道必须有显式 Project Member 授权。
- 所有读取、写入、列表、发现、详情和交接均按请求处理时的当前 principal、tenant 和 OwnerScope 进行普通授权检查。
- 本 Alpha 不要求权限撤销、用户停用、OwnerScope 生命周期变化与在途请求之间的严格并发排序、授权锁或 TOCTOU fencing。已通过请求时授权检查的请求可能继续完成。
- 上述简化不影响普通数据完整性、消息幂等、Subject 上下文隔离和 Execution 正确性。

## 4. Alpha 明确不做

- 八个独立运行时 Agent、用户可管理 Agent 或复杂 Agent 编排界面。
- 多人共同编辑、通用 ACL、邀请和角色管理。
- 完整知识库、文件夹、标签、评分、复杂筛选、自动推荐或后台订阅。
- 通用 Workflow/审批/规则引擎、第二套 Job 系统或独立微服务。
- Goal-chat 自动创建或同步正式 Product Goal / Project Goal。
- 自动把 LLM 建议当成用户决定。
- 自动把引用内容当作当前结论。
- 自动拆分/合并 CUT，或在 Goal-chat 中管理 CUT/Task 生命周期。
- 对权限变更与在途请求提供严格竞态保证。

## 5. 验收标准

每项验收均从用户可观察行为判断，不以内部类名、表名、API 路径或代码组织作为产品验收标准。开发团队应为下列场景提供自动化测试，并在适用时提供可运行演示或界面截图。

| ID | 场景 | 通过标准 |
|---|---|---|
| HCI-01 | 自然语言开始 | 用户直接输入即可开始；不先填写 Goal/Subject 表单；系统自动建立工作空间 |
| HCI-02 | 单一团队回复 | 用户看到一条协调后的团队回复；不需要管理 Agent |
| HCI-03 | Goal 建议 | LLM 可提出 Goal 草稿，但不擅自确认 |
| HCI-04 | Goal 确认 | 只有明确用户确认才变为 Confirmed；修改后回到 Pending |
| HCI-05 | Subject 创建与切换 | 用户决定重要 Subject 操作；切换后上下文边界正确 |
| HCI-06 | Subject 派生 | 子 Subject 继承 fork 边界（含）以前可见历史，不看到父 Subject 后续消息 |
| HCI-07 | 执行上下文固定 | 切换 Subject 不改变已提交请求的 Subject、上下文或回复归属 |
| HCI-08 | 消息重试 | 网络重试不产生重复用户消息或重复执行；冲突提交不覆盖原内容 |
| HCI-09 | Output 草稿 | LLM 提出草稿但用户未要求保留时，不出现在持久成果列表 |
| HCI-10 | 自然语言保留 | 用户说“保留这个”等明确表达后形成 Output，无需结构化表单 |
| HCI-11 | Output 工作区 | 当前 Subject 列出自身可见的 retained Outputs；展示标题、摘要、来源；详情按需打开 |
| HCI-12 | 保留与采纳分离 | 查看、保留、修改、引用均不自动成为已接受结论 |
| HCI-13 | Output 来源保持 | 修改内容不改变原始来源；新综合成果保留来源引用，旧成果不被覆盖 |
| HCI-14 | 跨上下文发现 | 自然语言发现只使用授权且可见的 Outputs；不要求用户输入内部 ID |
| HCI-15 | 最小披露 | “找一下”只返回必要摘要；详情需明确请求；无权内容及其存在性不泄露 |
| HCI-16 | 歧义澄清 | 只有多个实质候选且会影响判断时，提出一个聚焦问题 |
| HCI-17 | 完成但不交接 | 用户完成 Goal-chat 后可选择零项成果；不因此创建 CUT |
| HCI-18 | 取消 | 取消后保留历史和已保留 Outputs，不进入交接 |
| HCI-19 | 交接权限 | 只有 Completed + 用户明确选材并确认时才提交候选材料 |
| HCI-20 | CUT 权威边界 | CUT 由 AI-PM 创建和管理；Goal-chat 不伪造 CUT ID 或确认状态 |
| HCI-21 | OwnerScope | 无权、跨 tenant、生命周期不可用或授权无法验证时拒绝访问且不泄露资源 |
| HCI-22 | 用户可理解的失败 | 执行失败、不可访问、无法交接等状态有清晰说明和可恢复指引，不伪报成功 |
| HCI-23 | 终态保护 | Completed/Cancelled 后不再追加讨论消息；继续探索需新建 Goal-chat |
| HCI-24 | 工作区权威边界 | DDD 摘要/详情与刷新不创建或修改第二份权威领域对象 |

### 5.1 通用质量验收

- 主要用户旅程可从新建 Goal-chat 完整走到讨论、保留成果、完成/取消。
- 关键操作有明确状态反馈；提交中、执行中、失败和完成状态不混淆。
- 历史、Subject 切换、分页和执行恢复遵守同一可见性边界。
- 重复提交、网络超时和页面刷新不会造成重复消息、重复执行或错误显示成功。
- 访问控制失败时默认拒绝；不能验证权限时不回退开放访问。
- UI 不要求用户理解数据库、Execution、Context Manifest、fingerprint、CUT 内部 ID 等实现术语。
- 不因实现便利新增本文件明确排除的复杂机制或用户操作负担。

### 5.2 验收证据

开发团队提交：
1. 可运行的 Alpha 环境或可复现启动说明；
2. HCI-01 至 HCI-24 对应的测试结果（允许多个场景由一个集成测试覆盖，但需明确映射）；
3. 主要页面和关键状态截图/录屏：首次讨论、Goal 建议/确认、Subject 切换/派生、Output 草稿/保留/详情、Completed/Cancelled、交接；
4. 对未实现项、限制和外部依赖的明确清单；
5. 实现分支/PR 与精确 commit、CI 结果。

## 6. 给开发团队的实现自由度

- 开发团队负责选择代码结构、数据库实现、API/DTO、库、测试框架和实施顺序。
- 本文件和上位产品基线规定用户可观察行为、领域边界和验收结果，不规定具体代码写法。
- S0 物理契约 V0.3、API/DTO V0.1 和 DDL 草案是设计讨论产生的技术参考资料，不要求开发团队照抄其表名、列名、SQL 或路由。
- 开发团队可提出更简单的技术实现。只要不改变本文件的产品语义和验收结果，无需重新进行产品设计审批。
- 如果实现确实需要改变用户可观察行为、权限边界、Subject 可见性、Output 语义、Goal-chat 生命周期或 AI-PM/CUT 权威边界，应先提交差异和影响，由 Owner 决定。
- 不以预先完成全部技术细节设计为开工条件；工程可行性由开发团队在实现和测试中验证。

## 7. 规范性文档与参考资料

按以下优先级使用：

1. **本文件**：开发交付要求与验收标准，面向实现和产品验收。
   - 补充（Owner 2026-12-22）：[HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md)——§5 验收的集成场景与证据纪律补充（十场景 IA-01…IA-10；验收证据必须包含 API、数据库记录及集成测试；Figma 页面跳转不构成通过）。不改变本文件任何通过标准。
2. [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)：上位产品语义、核心旅程、领域边界和原始验收场景。
3. [Goal-chat 实现准备设计 V0.2](HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md)：领域与工程设计参考，Owner 已接受其产品语义，但不要求开发团队逐字照搬技术方案。
4. [S0 物理契约 V0.3](../../result/DEV-TASK-115/S0-物理契约候选-V0.3.md)、[API/DTO 候选 V0.1](../../result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md)、[PostgreSQL DDL 候选](../../result/DEV-TASK-115/S0-postgresql-ddl-candidate-V0.1.sql)：技术参考；开发团队可在不改变产品语义的前提下采用更简单或更适合现有代码库的方案。
5. DEV-TASK-093–114 的设计记录、决策登记册、Output/Subject 交互设计和独立复审报告：用于追溯讨论过程、证据和历史决定；与以上规范性文件冲突时，以 Owner 最新明确决定和本文件为准。

## 8. 修订记录

- 2026-12-21 V1.0：将已有 Goal-chat 设计与用户讨论决定整理为开发交付要求和用户可观察验收标准；明确开发团队拥有技术实现选择权；明确 AI 侧交付设计、需求和验收文档，不代替开发团队编写实现代码。
- 2026-12-22：登记 Owner 提供的《Subject Context 与 Output 引用集成验收补遗 V0.1》为 §7 规范性文档第 1 项的证据级补充（十场景 IA-01…IA-10 + API/数据库/集成测试证据纪律；Figma 页面跳转不构成通过）；§5 正文与通过标准不变。
