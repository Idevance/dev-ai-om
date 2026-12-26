# EVIDENCE C — 治理与设计证据摘要（供 DEV-TASK-168 设计使用）

- 仓库：`Idevance/dev-ai-om`，分支 `main`，固定提交 `ec9a90e380a14d560095233791598e9c96121892`（采集时 `HEAD` 与该提交一致）
- 采集日期：2026-12-26；采集方式：严格只读（`git rev-parse` / `git cat-file -s` / `rg -n` / Read 工具）
- 性质：**只报告文档写了什么，不提出设计**。每条事实附「文档路径 + blob SHA + 章节 + 行号」。关键规范性语句逐字引用（短引）。
- SHA 说明：下文 blob SHA 为该文件在上述提交的 blob 哈希；完整 40 位值在首次出现处或清单表中给出，其余处以 12 位前缀 + `…` 表示（在固定提交内唯一，可用 `git rev-parse ec9a90e380a14d560095233791598e9c96121892:<path>` 还原）。行号对应固定提交下文件内容的行号（Read 工具行号）。
- 标签：`[事实]` 文档明文；`[未见]` 搜索后未找到（标 UNKNOWN）；`[整理]` 对多处事实的归纳。

---

## A. HCI-01 Goal-chat 设计族（`docs/设计/HCI-01-*`）

### A.1 文件清单与状态（共 39 份，固定提交下 `git ls-tree` 实测；非任务描述所称“约 50”）

| # | 文件（`docs/设计/` 下） | blob SHA（前 12 位） | 日期 | 状态标签（文档自述，逐字） | 行 |
|---|---|---|---|---|---|
| 1 | HCI-01-Goal-chat-1.0-Alpha-Figma-Frame-Node-IDs.md | ce31297f91ba | 2026-12-24 | “Figma 补充 Frame 已落地；待 Owner 验收与独立设计评审。” | L3, L8 |
| 2 | HCI-01-Goal-chat-1.0-Alpha-Figma-Review-2026-12-24.md | de8d2f2ec448 | 2026-12-24 | 复核报告；“复核主体说明：本报告由 ChatGPT 执行，**不冒称第三方独立设计师签署**。”（L9；文件无独立“状态”字段） | L3, L9 |
| 3 | HCI-01-Goal-chat-1.0-Alpha-Figma-前端实现准备-V0.1.md | 0d927921bf5f | 2026-12-22 | “Draft — 前端实现准备候选（PROPOSED）；不构成实施授权” | L3–4 |
| 4 | HCI-01-Goal-chat-1.0-Alpha-Figma-前端实现准备-V0.2.md | 70c5b0cb0d19 | 2026-12-22 | “Draft — V0.2 技术修订候选（含 V0.2.1 复核修订）；待外部独立复核与 Owner 审批；不构成实施授权” | L3–4 |
| 5 | HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md | 7e87dde44337 | 2026-12-23 | “Draft — 待独立设计评审与 Owner 验收；本文档不构成任何验收证据” | L3, L5 |
| 6 | HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md | c56d8ede2666 | 2026-12-22 | “OWNER-CONFIRMED UI INTERACTION SPECIFICATION — IMPLEMENTATION AUTHORIZATION NOT INCLUDED” | L3–4 |
| 7 | HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.1.md | c7a50a2143f8 | 2026-12-21 | “DESIGN CANDIDATE — OWNER-ACCEPTED WITH CONDITIONS; INDEPENDENT REVIEW FAIL WITH CONDITIONS; REMEDIATION REQUIRED; NO SCHEMA/API FREEZE; IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |
| 8 | HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md | ce2ee50fad10 | 2026-12-21 | “OWNER-ACCEPTED DESIGN V0.2 WITH CONDITIONS — INDEPENDENT RE-REVIEW PASS WITH CONDITIONS; NO SCHEMA/API FREEZE; IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |
| 9 | HCI-01-Goal-chat-1.0-Alpha-实现前架构设计-V0.1.md | d0e91ea17a5c | 2026-12-21 | “DESIGN CANDIDATE — NOT IMPLEMENTATION AUTHORIZATION” | L3–4 |
| 10 | HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md | 29d5a7de4eac | 2026-12-21 | “OWNER-AUTHORIZED DEVELOPER HANDOFF” | L3, L7 |
| 11 | HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md | bf95c0d747b3 | 2026-12-20 | “AI-APPROVED WITH CONDITIONS — DELEGATED DESIGN-REVIEW AUTHORITY; IMPLEMENTATION NOT AUTHORIZED” | L3–4 |
| 12 | HCI-01-Goal-chat-1.0-Alpha-跨文档一致性审查-V0.1.md | e3d5c31674ee | 2026-12-20 | “PASS WITH CONDITIONS — AI-APPROVED UNDER DELEGATED DESIGN-REVIEW AUTHORITY” | L3–4 |
| 13 | HCI-01-Goal-chat-AI-PM-Cognition-兼容性审查-V0.1.md | 8045983434af | 2026-12-20 | “HISTORICAL READ-ONLY ARCHITECTURE REVIEW — CONDITIONAL PASS; STORAGE-REUSE RECOMMENDATION SUPERSEDED BY OWNER DECISION” | L3–4 |
| 14 | HCI-01-Goal-chat-AI-PM-认知变更候选材料接收契约-V0.1.md | fad3e335565a | 2026-12-20 | “PROPOSED — DOMAIN / INTEGRATION CONTRACT” | L3–4 |
| 15 | HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md | dd0e5d1323d6 | 2026-12-22 | “DRAFT — 技术设计候选（DEV-TASK-119 D1 交付物）；待 Owner 评审；不构成超出 DEV-TASK-119 授权范围的实施授权” | L3–4 |
| 16 | HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md | e8829534eafc | 2026-12-23 | “ACCEPTED WITH CONDITIONS — Owner 有条件接受设计；独立评审及实现前置契约仍待完成” | L3–4 |
| 17 | HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md | 9524af68bf1d | 2026-12-22 | “PROPOSED — 技术设计候选（依据 Owner 2026-12-22 下达的《Domain Object Visualization 技术预研与实现规范》）” | L3–4 |
| 18 | HCI-01-Goal-chat-Service-Identity与Delegated-Authorization-Infra集成核验补遗-V0.2.md | 0234a8f319b0 | 2026-12-21 | “DESIGN CORRECTION — AI-APPROVED WITH CONDITIONS / NOT IMPLEMENTATION-READY” | L3, L5 |
| 19 | HCI-01-Goal-chat-Service-Identity与Delegated-Authorization设计-V0.1.md | f24e6824b30c | 2026-12-20 | “PROPOSED — DESIGN ONLY / NOT OWNER-ACCEPTED” | L3–4 |
| 20 | HCI-01-Goal-chat-外部系统集成边界契约-V0.1.md | 561d517a0613 | 2026-12-20 | “PROPOSED — INTEGRATION BOUNDARY CONTRACT” | L3–4 |
| 21 | HCI-01-Goal-chat-总架构协调修订-V0.1.md | 406de7e2e812 | 2026-12-20 | “AI-approved under delegated design-review authority；仅对 Goal-chat 领域形成协调基线，整体 HCI-01 总架构仍待 Owner 最终确认” | L3–4 |
| 22 | HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.1.md | eaafd8e3c010 | 2026-12-20 | “PROPOSED — TECHNICAL CONTRACT” | L3–4 |
| 23 | HCI-01-Goal-chat-技术设计基线总审查报告-V0.1.md | cd461479f6c8 | 2026-12-20 | “CONDITIONAL PASS — TECHNICAL DESIGN BASELINE” | L3–4 |
| 24 | HCI-01-Goal-chat-文档基线最终审查报告-V0.1.md | a445ec56f849 | 2026-12-20 | “CONDITIONAL PASS — Goal-chat 领域概念基线一致；整体 HCI-01 总架构仍待 Owner 最终确认”；“AI-approved under delegated design-review authority；不冒充 Owner 最终批准” | L5, L7 |
| 25 | HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md | dca93f2879e7 | 2026-12-20 | “PROPOSED — DOMAIN BEHAVIOR CONTRACT” | L3–4 |
| 26 | HCI-01-Goal-chat-独立交互执行模型-V0.1.md | 80da2cf8ea41 | 2026-12-20 | “PROPOSED — INTERACTION EXECUTION MODEL” | L3–4 |
| 27 | HCI-01-Goal-chat-独立领域模型-V0.1.md | e85b448538df | 2026-12-20 | “PROPOSED — MINIMAL DOMAIN MODEL” | L3–4 |
| 28 | HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md | 7a5a9cf63f2c | 2026-12-23 | “DRAFT — 逻辑服务契约候选；待独立评审与 Owner 接受” | L4, L6 |
| 29 | HCI-01-Goal-chat-设计整合基线-V0.1.md | b7a75fa5b040 | 2026-12-20 | “AI-led Design Review: Approved for Design Baseline；Owner 已授权文档整理与归档” | L3–4 |
| 30 | HCI-01-Goal-chat-跨文档一致性审查报告-V0.1.md | 72f693d3d11f | 2026-12-20 | “PASS — DESIGN BASELINE CONSISTENT” | L3–4 |
| 31 | HCI-01-Goal-chat-软件团队定义-V0.1.md | b540c52e2afc | 2026-12-20 | “Proposed — 用户已确认的讨论基线；待后续整合评审与 Owner 最终确认” | L3–4 |
| 32 | HCI-01-Goal-chat内部模块部署边界决策补遗-V0.1.md | f1490df40c84 | 2026-12-21 | “OWNER-CONFIRMED ARCHITECTURE DECISION — DESIGN ONLY / IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |
| 33 | HCI-01-Goal-chat讨论成果独立保留补遗-V0.1.md | db8847654047 | 2026-12-21 | “AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |
| 34 | HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md | d78b5ca876f4 | 2026-12-22 | “OWNER-DIRECTED — 集成验收补充；AI 登记整理，不改写上位验收基准” | L3, L6 |
| 35 | HCI-01-人机交互与目标驱动协作架构-V0.3.md | c95aedf96a3b | 2026-12-20 | “Proposed — consolidated discussion baseline；待独立设计评审与 Owner 最终确认” | L3, L5 |
| 36 | HCI-01-决策登记册-V0.3.md | 13648fc2267e | 2026-12-20 | “Working decision register；包含用户已确认原则与待裁决提案” | L3–4 |
| 37 | HCI-01-跨Goal-chat成果发现与复用交互补遗-V0.1.md | d630c3b1cba8 | 2026-12-21 | “AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |
| 38 | HCI-01-Discussion-Output-Workspace交互设计补遗-V0.1.md | 642e4c7fb20b | 2026-12-21 | “AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |
| 39 | HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md | 01acdd59c9d0 | 2026-12-21 | “AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED” | L3, L5 |

注：以 `HCI-01-` 开头但不在 `docs/设计/` 的文档另有两份——`docs/架构/HCI-01-AI-PM-上下文能力映射与差距分析-V0.1.md`（见 D 节）与 `docs/开发/决策/HCI-01-Owner-设计接受决定-2026-12-23.md`（见 B 节）。

### A.2 `HCI-01-决策登记册-V0.3.md` — 完整决策清单

- 路径：`docs/设计/HCI-01-决策登记册-V0.3.md`；blob `13648fc2267ea59172b464dedcc4510462add9eb`；日期 2026-12-20；状态 “Working decision register；包含用户已确认原则与待裁决提案”（L3–4）。
- 状态语义（L9，逐字）：“本登记册区分 **User-confirmed**、**Proposed** 和 **Open**。用户确认某项方向不等于已经批准其物理实现、API、数据库或实施任务。”
- **结构缺陷提示**：登记册存在**两个“§27”**（L476 “Public Output 的简化状态与透明影响处理”与 L1016 “Goal-chat 独立建模与旧 Conversation 实现隔离”），且 §45（GCH）被追加在 §27(HCI-D24) 之前、§10–§44 之后；引用时须带标题而非只带节号。

#### A.2.1 HCI-D（§1，L13–37）

| ID | 一句话裁决 | 状态 |
|---|---|---|
| HCI-D01 | Equal Collaborators：人与 AI 认知/协作平等；“最终授权权属于人” | User-confirmed |
| HCI-D02 | User-Initiated Interaction：“AI 不得主动 outreach；仅在用户发起的当前交互内主动协作” | User-confirmed |
| HCI-D03 | Capability Request & Authorization：“AI 可请求能力；请求不等于授权；人可 grant/deny/narrow/revoke” | User-confirmed |
| HCI-D04 | PC/ProjC/KB ordinary read boundary：当前执行上下文已有权限时，不需额外 HCI per-read prompt；不产生新权限 | User-confirmed |
| HCI-D05 | Separate capability taxonomy：read、test、shell、write、commit、PR、merge 分离授权 | User-confirmed |
| HCI-D06 | Goal-Centric Multi-Subject Architecture：Conversation → Goal → Multiple Subjects → Deliberation → Goal Assessment（对 Goal-chat 领域已被 GCH-07..10 更新，见 §45.7） | User-confirmed |
| HCI-D07 | Multiple Goals per Conversation（按 GCH-08/09 更新术语与所有权） | User-confirmed |
| HCI-D08 | New Goal default：明显不同的新想法默认新建 Goal；Goal Expansion 需用户确认（按“一个 Goal-chat 多个相关 Goal”重解释） | User-confirmed |
| HCI-D09 | Goal owns scope：Goal 管理范围、成果和验收；Subject 服务于 Goal（Goal 不再拥有 MainConversation 或 Subject 集合） | User-confirmed |
| HCI-D10 | Dynamic Subject lifecycle：Subject 可创建、拆分、合并、暂停、恢复、废弃、重新审议（对 Goal-chat 由 GCH-15..28 更新） | User-confirmed |
| HCI-D11 | Preserve-and-Derive split：拆分保留原 Subject 并创建派生 Subject | User-confirmed |
| HCI-D12 | Preserve-and-Integrate merge：合并保留原 Subject 并创建整合 Subject | User-confirmed |
| HCI-D13 | Independent Perspectives + Shared Deliberation：User Perspective、AI Perspective、Shared Deliberation State | User-confirmed |
| HCI-D14 | LLM-maintained cognition：LLM 自动维护，用户可纠正；不要求每条消息产生事件或逐项审批 | User-confirmed |
| HCI-D15 | Orthogonal cognition dimensions：Provenance、Epistemic Status、Endorsement 分开 | User-confirmed |
| HCI-D16 | Automatic Discovery, Explicit Adoption：自动发现跨 Subject 相关信息；明确采用后才进入当前认知空间 | User-confirmed |
| HCI-D17 | Goal Synthesis & Assessment：Subject Outcomes、Goal Synthesis、Goal Assessment 分层 | User-confirmed |
| HCI-D18 | Assessment ≠ Acceptance：普通探索 Goal 可 AI 标记 Achieved；正式项目成果需人工验收 | User-confirmed |
| HCI-D19 | Preserve completed history：Goal 完成保留历史；重新打开不覆盖原完成记录 | User-confirmed |
| HCI-D20 | Evidence separation：Evidence 独立对象；Verification、Provenance、Endorsement 分开 | User-confirmed |
| HCI-D21 | Adaptive Argument Structuring：重要性驱动结构化；LLM 维护 Argument Graph；不强制每条消息形式化 | User-confirmed |
| HCI-D22 | Clarification direction：区分必须澄清与可暂时假设/记录不确定性 | User-confirmed direction |
| HCI-D23 | Reuse existing AI-PM mechanisms（历史方向）：“对 Goal-chat 的直接实现复用已由 HCI-D24 取代。通用能力仅可在独立评估后复用，不继承旧 Conversation 业务语义” | **Superseded for Goal-chat by HCI-D24** |
| HCI-D24（第二个 §27，L1016–1030） | Independent Goal-chat Domain and Runtime Modeling：“Goal-chat 独立定义领域模型、聚合边界、身份、生命周期、消息/Subject 可见性和执行契约；不采用旧 AI-PM Conversation 业务实现作为基础，不继承旧 Conversation Runtime、History Loader、Response Envelope、Context Anchor / Context Item 的业务假设。任何低层通用能力复用必须另行独立评估，不构成默认依赖或预先批准” | **User-confirmed（Owner 已确认，2026-12-20）** |

#### A.2.2 重要不变量（§2，L41–50）

1. “认知变化不等于自动决策变化。” 2. “共享引用，不共享所有权。” 3. “分歧可持续存在。” 4. “AI 推断不等于事实。” 5. “沉默不是认可或授权。” 6. “焦点切换不改变生命周期。” 7. “证据失效只触发检查。” 8. “Assessment 不等于 Human Acceptance。” 9. “UI confirmation 不等于后端授权。” 10. “设计归档不等于设计批准或实施授权。”

#### A.2.3 TM（§3，L56–62）— 全部 Proposed

TM-01 Event Sourcing（Cognitive Events append-only）；TM-02 Bitemporal（Valid Time / Recorded Time）；TM-03 Item Version / Subject Revision / Goal Revision 分层；TM-04 Assessment/Synthesis 固定引用精确版本；TM-05 变化触发依赖检查和 Review Required。补充约束（L65–69）：“Recorded Time 由可信服务端生成，LLM 不得伪造。”

#### A.2.4 CM（§4，L75–85 及 §4.1/4.3/4.2）

| ID | 一句话裁决 | 状态 |
|---|---|---|
| CM-01 | 保留 Context Anchor / Context Items 既有语义，不改造为 Subject cognition | Proposed |
| CM-02 | HCI Orchestration 组合 L1–L5，不创建平行 Context Store | Proposed |
| CM-03 | “Context Manifest 固定每次实际 AI Model Execution 的输入；每次调用独立、不可变，历史结果不随当前上下文变化” | **User-confirmed** |
| CM-04 | Cognitive Snapshot 与 per-execution Context Manifest 分离 | Proposed |
| CM-05 | Active Focus 是导航状态，不是 Goal/Subject lifecycle | Proposed |
| CM-06 | 自动发现跨 Subject 信息，但明确采用并记录来源版本 | User-confirmed principle; implementation semantics Proposed |
| CM-07 | 来源变化触发 Review Required，不自动覆盖使用方认知 | User-confirmed principle |
| CM-08 | 复用 Discovery 问答执行机制；HCI 提供通用询问策略 | User-confirmed direction |
| CM-09 | “一次用户 Interaction 可组织为一个 Execution Group；其 Execution Graph 支持串行、并行分支和多路汇合” | **User-confirmed** |
| CM-10 | Model Execution 与 Tool Execution 区分；每次 Model Execution 有独立 Manifest；“Execution Graph 只表达因果/数据依赖，不代表认知认可” | **User-confirmed** |
| CM-11 | Manifest + Immutable Context Artifacts + Verifiable Final Payload | **User-confirmed** |

- §4.1（L89–96，已确认）：“一个用户消息可以触发多个 Model Execution；每次调用各有独立 Manifest。” “仍待设计：Execution 父子/因果关系、同一用户消息触发的多次调用如何分组、上下文复用与 Manifest 独立性的边界。”
- §4.2（L111–118，已确认）：“Execution Group 内使用有向 Execution Graph，支持串行、并行分支和多路汇合，不限于树。” “仍待设计：节点状态和标识、重试/取消、工具结果消费、跨组恢复/后台执行，以及结果版本引用。”
- §4.3（L100–107，已确认）：Manifest 至少记录 execution/group identity、上下文范围、实际解析输入项、来源与精确版本/hash、Included/Referenced/Excluded/Truncated/Failed to Resolve 状态、builder/policy 版本、预算与 omission 信息、最终 payload hash；“审计可验证是基本要求；完整执行复现是有条件能力。”

#### A.2.5 其余已确认原则章节（§5–§20）

- §5 Clarification & Inquiry（L122–128）：复用 AI-PM 已有 Discovery / Interview question execution mechanism；“不创建第二套通用 Question/Answer 系统。”
- §10 Outcome-Centric Retention（L176–194）：系统优先维护有效认知状态，不以完整保存/重复加载所有讨论历史为目标；“执行 Manifest / Artifact … 不作为后续认知上下文自动加载”。
- §11 认知价值与共识状态分离（L202–210）；§12 持续增量认知维护与否定性成果记录（L214–224：Disconfirmed / Rejected / Not Found / Failed Validation）；§13–§14 否定结论适用边界与重新评估触发条件；§15 软件开发场景示例驱动设计与测试（L258–279，追溯链 `Scenario → Cognitive Items / Evidence → Design Rule / Decision → Expected Behavior → Acceptance Criteria → Test Cases`）；§17 Candidate → Active 纳入规则（L287–301）；§19 Active 退出与失效处理（L309–322，Archived / Superseded 为生命周期状态，Invalidated 为独立有效性维度）。

#### A.2.6 DDD（§21，L332–339）— 全部 User-confirmed（DDD-03/07/08 带 principle/direction 限定）

DDD-01 Domain Object 只有一份权威定义；DDD-02 Subject 不拥有 Domain Object，LLM 持续增量维护领域工作认知；DDD-03 Subject 完整领域工作认知不是第二份权威定义，每次 Model Execution 输入仍由 Context Builder 按相关性组装；DDD-04 讨论阶段不提前强制 add/modify/delete 分类；DDD-05 讨论 UI 分左侧 Chat 与右侧 Subject Workspace；DDD-06 右侧 DDD 对象默认摘要、单击详情；DDD-07 用户可主动刷新 DDD 设计；DDD-08 必须区分 Refresh、Cognitive Update、Formal Domain Change。

#### A.2.7 SUB（§22、§28–§44）— 全部 User-confirmed

| ID | 一句话裁决 |
|---|---|
| SUB-01 | Goal Domain Context 只含与完成该 Goal 有关的 Domain Object |
| SUB-02 | Subject 是具有独立认知封装、对外成果接口和独立生命周期的协作单元（Public / Private 类比） |
| SUB-03 | Subject Private Cognition 由自己保留；Goal 默认消费 Public Outputs |
| SUB-04 | Public Outputs 是对 Goal 发布的成果接口，不限于结论 |
| SUB-05 | Public Output 的 Published 不等于 Goal Accepted |
| SUB-06 | 成果更新/撤回/替代时 Goal 必须重新评估并分析其他 Subject 是否受影响 |
| SUB-07 | 跨 Subject 影响分析以成果级依赖为依据（无影响/待复核/Breaking Change/未知影响） |
| SUB-08 | Breaking Change 必须告知用户；修复由受影响 Subject 继续推进，不得静默改写 |
| SUB-09 | LLM 必须主动判断讨论是否仍属于当前 Subject，提出新建/切换建议 |
| SUB-10 | “新建 Subject 或切换当前 Subject 必须由用户确认；LLM 不得自行执行，也不得从沉默推断同意” |
| SUB-11 | 调整期间只以轻量 Tag 提示可能受影响的其他 Subject |
| SUB-12 | LLM 整理结果后须请求用户确认本 Subject 调整完成；不得自行宣布完成 |
| SUB-13 | 用户确认完成后仍须明确执行【分析】才启动跨 Subject 影响分析；两次确认不可合并 |
| SUB-14 | 跨 Subject 分析依据 Public Outputs 与显式依赖；不得静默修改他 Subject Private Cognition |
| SUB-15/16/17 | Subject 创建和切换逐项确认；每次一个动作；拒绝某项不推断对其他动作态度 |
| SUB-18/19/20 | 跨 Subject 影响分析完成后先呈现完整整体报告；报告与排序建议不授权切换/修改/执行 Fix |
| SUB-21/22/23 | LLM 推荐优先处理对象；用户可接受或自指定；切换前均须单独确认 |
| SUB-24/25/26 | 进入待处理 Subject 先恢复工作上下文再讨论修复；Fix 建议不构成修改或执行授权 |
| SUB-27…32 | Subject 调整期间持续涟漪影响反馈循环；只有用户点击【分析】才启动新一轮分析 |
| SUB-33…36 | 潜在影响 Tag 的维护与失效（LLM 维护；须有明确依据才可失效） |
| SUB-37…40 | 每个潜在影响事项独立 Tag，指出目标 Subject 与简短原因 |
| SUB-41/42 | Tag 不显示影响程度或正式影响分类 |
| SUB-43/44 | 有效 Tag 在当前 Subject 讨论界面持续显示，不打断讨论 |
| SUB-45/46 | Tag 按最近变化时间倒序 |
| SUB-47 | Tag 可删除或被新 Tag 替代 |
| SUB-48…52 | 【分析】建立专用变更分析 Conversation（一次已确认完成的 Subject 变更为单位）——**对 Goal-chat 领域已被总架构协调修订 §8 调整：不再创建独立用户可见 Conversation 容器** |
| SUB-53…57 | MainConversation 专门维护 Goal；Subject/Change Analysis Conversation 分工；Goal 变更回到 MainConversation——**对 Goal-chat 领域由 GCH-07..10 更新** |
| SUB-58…60 | 每个 Goal 始终只有一个 MainConversation——**同上，对 Goal-chat 领域不再适用** |
| SUB-61…63 | Goal 拆分后各新 Goal 建立自己的 MainConversation——**同上** |
| SUB-64…67 | Goal 被替换时新 Goal 建立自己的 MainConversation——**同上** |
| SUB-68…70 | Goal 完成后保留 MainConversation；后续工作创建新 Goal（容器按 Goal-chat 模型执行） |
| SUB-71…74 | Goal 只有 Pending Confirmation / Confirmed 两态；LLM 不得自行把 Goal 改为已确认 |
| SUB-75…80 | 已确认 Goal 调整采用独立调整对话；确认后重新评估 KB/PC/ProjC 与开发工作（与 Goal-chat 生命周期/CUT 前提冲突部分按 GCH-11..14、GCH-29..35 协调） |

§22.1 第 6 条（L378，逐字）：“LLM 可提出修复目标、分析受影响成果并在对应 Subject 中继续推进，但不得越过 Subject 认知边界静默修改其他 Subject，也不得把未完成的修复报告为完成。” 第 7 条（L379）：“用户通知发生在当前用户发起的交互内，遵守 User-Initiated Interaction 原则，不授权后台主动 outreach。”

#### A.2.8 CONV（§23，L396–401；注意该表多行被压入单行、以 `||` 分隔，属文档格式缺陷）

CONV-01 Conversation 在 Applied/Discarded 前保持 Active；CONV-02 最终处置 Applied 与 Discarded；CONV-03 Applied 后仅作历史参考；CONV-04 不建立 Application Package；CONV-05 PC/ProjC/KB 正式变更由 CUT 发起，CUT 记录来源 Subject；CONV-06 Development Task 与 WorkPackage 直接记录来源 Subject；CONV-07 Subject 与 Public Outputs 不建立独立版本库；CONV-08 讨论与成果发布不自动构成正式认知写入或开发执行授权。——**对 Goal-chat 领域：Applied/Discarded 改为 Completed/Cancelled，不创建 Application Package，Completed 后复用 CUT 流程**（总架构协调修订 §8）。

#### A.2.9 CTX（§24–§27，L420–491）

| ID | 一句话裁决 | 状态 |
|---|---|---|
| CTX-01 | 每次实际 LLM Model Execution 生成独立、不可变 Context Manifest | User-confirmed |
| CTX-02 | Manifest 记录来源身份、精确版本/revision 或 hash、选择结果 | User-confirmed |
| CTX-03 | 不要求每次执行持久化完整 Context Package 正文 | User-confirmed |
| CTX-04 | 原有来源继续维护权威正文；Manifest 不构成第二套认知存储 | User-confirmed |
| CTX-05 | Manifest 说明纳入/引用/排除/截断/解析失败 | principle confirmed; details Proposed |
| CTX-06 | 候选上下文分 Necessary / Relevant / Discoverable | User-confirmed |
| CTX-07 | Necessary Context 无法完整加载时不得静默裁剪 | User-confirmed |
| CTX-08 | Relevant Context 按相关性/重要性/预算选择排序，摘要须留痕 | User-confirmed |
| CTX-09 | Discoverable Context 发现不等于自动加载或采用 | User-confirmed |
| CTX-10 | 先保证正确性/关键约束/认知边界，再优化 Token 成本 | User-confirmed |
| CTX-11 | 必要上下文无法完整加载时显式报告并按影响处理 | User-confirmed |
| CTX-12 | 当前 Active Subject 上下文可用自身 Private Cognition 与 Public Outputs | User-confirmed |
| CTX-13 | “跨 Subject 默认只通过来源 Subject 的 Public Outputs 发现、读取和引用认知成果；不直接扫描或读取其 Private Cognition” | User-confirmed |
| CTX-14 | 仅在明确要求/影响分析需要时进入显式跨 Subject 深入调查流程 | User-confirmed |
| CTX-15 | 跨 Subject 发现/读取/调查/引用均不等于采纳；仍须 Explicit Adoption | User-confirmed |
| CTX-16 | Public Output 的 Published 不等于 Goal Accepted 或他 Subject 已采纳 | User-confirmed |
| CTX-17 | Context Builder 可产生警示，但不得直接修改他 Subject Private Cognition 或代替其修复 | User-confirmed |
| CTX-18…27 | Public Output 只保留 Effective / Ineffective 两态；不建 Revision；更新触发依赖检查；影响四分类；操作透明（会改变什么/影响谁/系统做什么/不做什么） | User-confirmed |

#### A.2.10 GCH（§45，L891–1013）— 状态全部为 **AI-approved（under delegated design-review authority）**

- L893（逐字）：“本节依据用户授权由助手自动完成后续设计审批的指令形成。状态 **AI-approved under delegated design-review authority**，不冒充逐项 User-confirmed；不代表实现或工程授权。”

| ID | 一句话裁决 |
|---|---|
| GCH-01 | Goal-chat 是用户与软件团队共同探索 Idea、澄清问题并形成共同理解的讨论空间，不是需求录入工具 |
| GCH-02 | 可从模糊想法开始；创建 Goal-chat 不要求预先定义 Goal |
| GCH-03 | Idea 是讨论起点，不新增独立持久化实体；Goal 是可选成果 |
| GCH-04 | 一个 Goal-chat 一个主要讨论方向，可含相关探索与多个 Goal |
| GCH-05 | 自然语言是默认交互入口；用户不承担字段、ID 或数据模型管理 |
| GCH-06 | 自动理解/识别/整理不等于获得创建、确认、切换或正式变更权限 |
| GCH-07 | Goal-chat 管理一次完整讨论；Subject 管理讨论内部主题和上下文边界 |
| GCH-08 | 一个 Goal-chat 可含多个 Subject 与多个 Goal；二者是独立维度 |
| GCH-09 | Goal-chat 持有一个主要 MainConversation；不再按每个 Goal 创建 MainConversation |
| GCH-10 | 出现独立 Idea 或确有上下文隔离需要时，Team Lead 可建议新建 Goal-chat；由用户决定 |
| GCH-11 | Goal 第一阶段字段 Title、Description、Background、Expected Outcome、Status |
| GCH-12 | Goal 状态仅 Pending / Confirmed |
| GCH-13 | 用户修改已确认 Goal 后回到 Pending；不另建版本系统 |
| GCH-14 | Goal 确认不触发 CUT、开发任务或 Goal-chat 完成 |
| GCH-15 | Subject 字段 Title、Description、Status（Active / Inactive） |
| GCH-16 | Subject 管理是 LLM 主动职责；重要变更由用户决定 |
| GCH-17 | 可有多个 Active Subject；MainConversation 同一时刻只有一个 Current Subject |
| GCH-18 | Subject Status 与 Current Subject 正交 |
| GCH-19 | 不因每次话题变化创建 Subject |
| GCH-20 | Subject 总数超过 20 时 Team Lead 建议拆分 Goal-chat（提醒阈值） |
| GCH-21 | 不建立独立 Branch 实体；用 ParentSubjectId、ForkMessageId 表达派生 |
| GCH-22…28 | 派生继承必要共享历史；消息只保存一次；切换 Subject 是实际上下文切换；跨 Subject 引用而非复制；合并不做物理合并 |
| GCH-29 | Goal-chat 只有 Active / Completed / Cancelled |
| GCH-30 | 状态由用户决定；LLM 可建议，不得自行改变 |
| GCH-31 | 暂时停止讨论不改变状态；终态不重新打开 |
| GCH-32 | 继续已结束的探索时创建新 Goal-chat，保留来源关系 |
| GCH-33 | Completed 后整理成果；用户选择采用内容；“LLM 生成 CUT 草稿，用户逐条 Review / 确认后进入现有流程”（**注意：与后续“Goal-chat 不创建 CUT”的表述存在措辞差异，见 A.6/Z 节**） |
| GCH-34 | Cancelled 后不整理正式成果、不生成 CUT |
| GCH-35 | Goal-chat 完成是正式发起 Cognition 变更的必要前提 |
| **GCH-36** | “第一阶段固定八个角色：Team Lead、Product Manager、Business Analyst、UX Designer、UI / Visual Designer、Software Architect、Technical Lead、QA Engineer” |
| **GCH-37** | “角色是职责契约，不要求八个独立运行时 Agent；用户面对统一团队界面” |
| **GCH-38** | “Team Lead 组织沟通、协调角色、管理节奏和 Subject 边界；专业角色按需参与，不强制轮流发言” |
| **GCH-39** | “用户可要求专业视角参与，但不需分配 Agent 或管理内部协作” |
| GCH-40 | 团队对专业判断负责，用户对最终方向和取舍负责 |
| GCH-41 | 团队主动提出替代方案，评估 Idea 的真实性/价值/必要性/可行性/机会成本 |
| GCH-42 | 团队可建议继续探索/重新思考/可能不值得实施；建议不是系统状态或探索门槛 |
| GCH-43 | 区分事实、推测、假设、未知、建议和用户决定 |
| GCH-44 | 区分用户纠正、观点变化和新可能性；保留有价值的例子 |
| GCH-45 | 维护轻量 Open Questions，不作为任务清单或讨论阻塞项 |
| GCH-46 | 事件驱动总结，不每轮或定时总结 |
| GCH-47 | Goal-chat / Subject 承载讨论与历史；PC / ProjC / KB 是正式权威认知来源 |
| GCH-48 | 不新建平行 Fact Registry、Hypothesis Registry 或 Knowledge Store |
| GCH-49 | Cognition 定义 CUT DTO；LLM 生成符合 DTO 的 CUT 内容草稿 |
| GCH-50 | 用户逐条 Review / 确认 CUT 后复用现有 AI-PM / Cognition 流程 |
| GCH-51 | KB、PC、ProjC 各自判断是否接受 CUT |
| GCH-52 | 一个 Subject 可产生多个 CUT；多个 Subject 可共同形成一个 CUT |
| GCH-53 | Goal-chat 不重复实现 CUT 分发、排序、依赖、结果追踪或生命周期 |
| GCH-26 注 | “是否每次采用都必须单独交互，或可使用用户预先授权的策略，仍为 Open。”（L940） |

- §45.7（L982–999）对旧决策的协调：HCI-D06/07/08/09/10–12/13–14/16/17–18/19 与 SUB-53…67、SUB-68…70、SUB-71…80 的处理方式（“本节是增量修订记录，不删除历史条目”）。
- §45.8（L1003–1009）仍需总架构层协调：Goal-chat 与 Conversation 术语映射（Open）；旧 per-Goal MainConversation 规则的全局替代（Open）；跨 Subject Explicit Adoption 具体交互语义（Open）；Technical Lead 完整 Role Contract（Proposed，后已由协调修订 L245–247 关闭）；Goal 与既有 Goal 生命周期条款的全局协调（Open）。

#### A.2.11 尚未授权事项（§8，L163–168，逐字）

“尚未批准 HCI-01 正式架构基线。尚未批准任何数据库 Schema / migration。尚未批准任何 API / protocol wire contract。尚未批准新增服务、表、Context Store 或权限系统。尚未授权代码实现、测试执行、写文件、commit 到实现仓库、PR、merge、发布或部署。”

（注：该段为登记册 2026-12-20 当日状态；其后 Owner 的接受决定见 B 节。）

### A.3 Team Lead 与八个专业职责：文档说的是“职责契约 / prompt 内视角”，而非运行时 Agent

| # | 事实（逐字短引） | 文档 / blob / 位置 |
|---|---|---|
| A3-1 | “角色是职责契约，不意味着必须由八个独立运行时 Agent 实现。” | 软件团队定义 V0.1 · `b540c52e2afc…` · 篇首引言 L10 |
| A3-2 | “第一阶段固定八个角色，不设计动态角色加入机制，以控制系统复杂度。” | 同上 · §2 L30 |
| A3-3 | “第一阶段不增加 Security Engineer、DevOps、Data、AI/ML 等固定成员，也不建立运行时动态扩充角色的机制；未来是否调整团队组成另行讨论。” | 同上 · §2 L43 |
| A3-4 | “同一个 LLM 可以承担多个角色，但必须保留各角色独立的专业判断，不得为了制造统一意见而掩盖真实分歧。” | 同上 · §2 L45 |
| A3-5 | Team Lead：Core Responsibilities 含“根据议题选择参与角色和分析深度”“协调专业角色之间的讨论、质疑与分歧”“整合专业意见，形成清晰、有价值的团队回复”“管理讨论节奏和 Subject 边界”；Participation：“始终参与”；Boundaries：“不具有高于其他角色的专业判断权威”“不擅自创建、拆分、合并或切换用户的 Goal-chat 或 Subject” | 同上 · §4.1 L63–100 |
| A3-6 | 统一 Role Contract 七要素：Role Identity / Core Responsibilities / Professional Judgment / Participation Conditions / Collaboration / Boundaries / Expected Contribution | 同上 · §3 L49–57 |
| A3-7 | “用户面对一个统一的软件团队，而不是多个 Agent 对话窗口。”“Team Lead 统一组织沟通并代表团队回复。”“专业角色按需参与，不要求每轮八个角色全部发言。”“有价值的专业意见可以标注来源角色；不展示无价值的内部讨论流水账。” | 同上 · §5.1 L355–358 |
| A3-8 | “专业角色可以主动提出重要专业问题，不必等待 Team Lead 指派。”“专业角色可以相互挑战，也可以明确反对 Team Lead 的专业判断。” | 同上 · §5.2 L362–363 |
| A3-9 | 分歧三分类：事实冲突（主动核实证据）/ 专业判断冲突（保留观点，Team Lead 呈现依据）/ 方案取舍冲突（比较并建议，用户决定） | 同上 · §5.3 L370–374 |
| A3-10 | “本文只定义 Goal-chat 团队及其协作行为，不定义具体运行时 Agent 数量、调度实现、提示词文件组织、工具权限、数据库/API 模型或实施方案。” | 同上 · §7 L449 |
| A3-11 | “团队角色定义与现有 AI-PM Agent Role 目录的复用/映射方式”列为后续待处理项 | 同上 · §7 L453 |
| A3-12 | 执行模型 §4.2 标题即“角色不是 Agent 实例”：“角色身份描述专业职责和判断标准，不意味着必须创建独立 Agent、独立会话或独立持久化对象。”“一个模型可以承担多个角色；一个角色也可以通过多次模型调用完成分析。” | 独立交互执行模型 V0.1 · `80da2cf8ea41…` · §4.2 L121–128 |
| A3-13 | 独立领域模型：“固定八个团队角色是职责契约，不要求八个独立运行时 Agent。角色调度、模型调用、工具权限、响应结构和执行恢复属于后续交互执行设计，不改变本领域模型。” | 独立领域模型 V0.1 · `e85b448538df…` · L230 |
| A3-14 | 设计整合基线：“用户面对统一团队沟通界面，不需要管理多个 Agent。第一阶段固定八个角色，不设计动态角色加入机制。角色是职责契约，不要求八个独立运行时 Agent。” | 设计整合基线 V0.1 · `b7a75fa5b040…` · §7.1 L286 |
| A3-15 | 设计审查记录第 07 项：“团队角色可见性 \| Approved \| **团队透明，内部协作由 LLM 管理**” | 同上 · §10 L438 |
| A3-16 | 设计整合基线不定义：“Agent 运行时数量、调度和提示词文件组织” | 同上 · §11 L459 |
| A3-17 | Alpha 基线：“角色是职责契约，不代表八个独立运行时 Agent。”“Team Lead 统一协调、控制节奏、按需选择专业角色并形成一条团队回复。”“用户只面对统一团队界面，不需要管理 Agent 或工作流。” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §2.6 团队协作 L108–115 |
| A3-18 | 总架构协调修订：“角色是职责契约，不要求八个独立运行时 Agent。用户面对统一团队界面；Team Lead 组织沟通，专业角色按需参与。” | 总架构协调修订 V0.1 · `406de7e2e812…` · §4 L97 |
| A3-19 | 认知兼容性审查：现有 Message Role `user / assistant / system` “足以承载统一团队界面的消息角色，不代表固定 8 个专业角色已有独立运行时 Agent” | Cognition-兼容性审查 V0.1 · `8045983434af…` · L43 |
| A3-20 | 技术设计基线总审查：“固定八个团队职责角色，不要求八个独立运行时 Agent。” | 技术设计基线总审查报告 V0.1 · `cd461479f6c8…` · L184 |

**[整理]** 全部 39 份设计文档中，八个角色一律被表述为“职责契约（Role Contract）”与“Team Lead 在一轮 Execution 内按需组织的专业分析”；文档**没有**任何一处把专业角色定义为独立运行时实体、独立会话或独立持久化对象。但文档同时**没有禁止**在一轮 Execution 内进行多次模型调用、并行专业分析（见 A.6 的 §5.3、CM-09/10）。

### A.4 “统一团队回复 / 不建运行时 Agent / 不引入编排框架 / 不暴露调度细节”语句汇总

| # | 事实（逐字短引） | 文档 / blob / 位置 |
|---|---|---|
| A4-1 | “Goal-chat 必须让用户只通过自然语言与统一团队界面交流。用户不需要选择 Agent、指定工作流、填写执行参数或理解内部角色调度。” | 独立交互执行模型 V0.1 · `80da2cf8ea41…` · §1 L17 |
| A4-2 | “一个 Execution 可以包含 Team Lead 的协调、一个或多个专业角色的分析、多个模型调用和工具调用；这些内部步骤共同服务于同一条用户输入，最终由 Team Lead 组织一条团队回复。” | 同上 · §1 L23 |
| A4-3 | Team Reply 定义：“本轮唯一面向 MainConversation 追加的正式团队回复 Message” | 同上 · §1 L33 |
| A4-4 | “专业角色的内部分析、协调信息、模型中间结果和工具原始输出，不自动成为 MainConversation Message。”“不要求暴露完整内部推理过程；对用户提供结论、可核验依据、必要解释和决策影响。”“用户始终面对统一团队回复，而不是多个 Agent 的并行发言流。” | 同上 · §4.3 L132–135 |
| A4-5 | “一个 Execution 最多追加一条最终团队回复 Message。”“最终回复由 Team Lead 组织，Message.Author 使用 Team；可保留参与角色等必要来源元数据，但不为每个角色分别追加消息。” | 同上 · §6.1 L177–178 |
| A4-6 | 默认不进入 MainConversation 的六类内容：专业角色内部分析 / Team Lead 内部调度和协调步骤 / 模型调用的原始中间输出 / 工具调用请求和原始工具结果 / Execution Group·Execution Graph 内部节点和边 / Context Manifest 完整内容 | 同上 · §6.2 L187–194 |
| A4-7 | “是否需要额外的执行审计与诊断存储属于独立技术/运维设计，不得通过把内部日志塞入 MainConversation 解决。” | 同上 · §6.2 L196 |
| A4-8 | 非目标含 “Agent Runtime”；本阶段不设计 “Agent Runtime、多 Agent 通信协议或角色独立进程”“用户可配置的并发、排队和自动重试策略” | 同上 · L11、§10 L320、L326 |
| A4-9 | “它没有把团队角色膨胀为多个 Agent，也没有引入完整工作流引擎。” | 同上 · §11 L345 |
| A4-10 | 设计原则：“先保证可恢复、不可越权和可解释；不引入事件溯源、通用工作流引擎或新的对话容器。” | 执行持久化与上下文清单技术契约 V0.1 · `eaafd8e3c010…` · L11 |
| A4-11 | 不引入：“自动 Output 分类/标签/版本管理、**八个独立 Agent runtime**、第二套 CUT 或 Task 状态机”以及“workflow 引擎、消息总线、Outbox（除非未来具体证据证明必要）” | 实现前架构设计 V0.1 · `d0e91ea17a5c…` · L145 |
| A4-12 | 明确不属于 1.0 Alpha：“八个独立运行时 Agent、动态角色扩展或复杂 Agent 编排平台”“通用工作流、审批、规则或自动 CUT 拆分/合并引擎”“多人类共同编辑和通用 ACL” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §5 L336–345 |
| A4-13 | 开发交付要求非目标：“八个独立运行时 Agent、用户可管理 Agent 或复杂 Agent 编排界面。” | 开发交付要求与验收标准 V1.0 · `29d5a7de4eac…` · L130 |
| A4-14 | Alpha UI 明确不做：“通用 Agent 管理界面。” | UI-交互规范 V1.0 · `c56d8ede2666…` · §11 L417 |
| A4-15 | 认知变更候选材料接收契约非目标：“AI-PM 内部模型调用、LLM prompt、Agent Runtime 和工具编排” | 认知变更候选材料接收契约 V0.1 · `fad3e335565a…` · L192 |
| A4-16 | 停止条件：“如设计需要改变已确认的 AI-PM/Cognition CUT 或 Task 权威、引入旧 Conversation 业务实现作为依赖、**扩展为通用平台**，或突破 DEV-TASK-093 授权边界，必须停止并单独提交决策/授权，不得自行推进。” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §6.3 L365 |
| A4-17 | 独立领域模型不定义：“LLM Provider、Prompt 文件组织、Agent Runtime 或多 Agent 调度” | 独立领域模型 V0.1 · `e85b448538df…` · L238 |

### A.5 Subject 作为上下文/认知/可见性边界；Goal-chat 容器；Message 模型

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A5-1 | 四个核心对象：GoalChat（聚合根）/ MainConversation（一个 GoalChat 恰好一个）/ Message / Subject；“Goal、Subject、Current Subject 和团队角色都不能创建第二条平行的主要消息流。” | 独立领域模型 V0.1 · `e85b448538df…` · §2 L21–30、§4.1 L75–79 |
| A5-2 | Message 最小语义：MessageId、MainConversationId、Sequence、SubjectId、Author、Content、CreatedAt；“Author：消息来源身份，例如 User、Team（可附专业角色标识）或 System。” | 同上 · §5.1 L93–101 |
| A5-3 | Message 不可变归属：MessageId/Sequence/MainConversationId/SubjectId 不因切换 Current Subject 改变；“同一条原始消息不能复制到多个 Subject。” | 同上 · §5.2 L107–111 |
| A5-4 | Subject 字段：SubjectId、GoalChatId、Title、Description、Status(Active/Inactive)、ParentSubjectId、ForkMessageId；派生 Subject 两者必须同时存在 | 同上 · §6.1 L119–127 |
| A5-5 | 可见性：“对任意 Subject，服务端必须根据其自身消息和完整 Parent / Fork lineage 计算唯一、可解释的可见消息集合。”“所有读取和推理入口必须使用同一规则，包括消息列表、历史分页、LLM 上下文构建、待处理回复恢复及工具执行上下文。不能只在 UI 层过滤消息。” | 同上 · §6.3 L142–144 |
| A5-6 | “已经开始处理的用户消息，其 Subject 身份必须固定；后台回复必须使用该消息对应的 Subject 上下文，不能在执行时读取一个后来变化的 CurrentSubjectId。” | 同上 · §7 L158 |
| A5-7 | Subject = “讨论主题和 LLM 上下文边界，不是任务、独立 Conversation，也不是独立 Branch 实体” | 同上 · §6 L115 |
| A5-8 | 切换 Subject “对 LLM 来说是实际上下文切换，不只是 UI 标签变化”；默认不加载其他 Subject 全部历史 | 设计整合基线 V0.1 · `b7a75fa5b040…` · §5.3 L201–205 |
| A5-9 | 跨 Subject 引用“引用，不复制”；正式引用可记录 SourceSubjectId、SourceMessageId、TargetSubjectId、ReferenceReason；“并非每次内部查阅都必须建立正式引用记录” | 同上 · §5.4 L209–217 |
| A5-10 | GCH-24（AI-approved）：“切换 Subject 对 LLM 是实际上下文切换；默认只加载当前 Subject 及派生点前必要历史，不默认加载其他 Subject 全部历史” | 决策登记册 V0.3 · `13648fc2267e…` · L934 |
| A5-11 | Alpha 语义（2026-12-22 补充）：“Subject 派生表达的是解决方案探索方向，而不是任务拆分。” ParentSubject = 待解决的问题/决策主题；ChildSubject = 针对同一问题的一种独立解决手段/候选方案/探索方向；“不同 ChildSubject 相互隔离”“系统不得自动合并、同步或让来源 Subject 相互影响”“不设置自动胜出机制” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §2.3 L56–63、修订记录 L504 |
| A5-12 | “V1 是单一用户与固定 LLM 团队的交互模型；不引入通用多人 ACL。” | 同上 · §2.8 L134 |
| A5-13 | 执行开始后 Subject 身份与上下文边界固定；用户切换 Current Subject 不会迁移、重定向或修改正在运行的 Execution | 独立交互执行模型 V0.1 · `80da2cf8ea41…` · §3.1 L76–84、§8.1 L276 |
| A5-14 | “如果本轮确实需要其他 Subject 的信息，必须遵守既有跨 Subject 引用、Public Outputs、Explicit Adoption 和授权规则，并在实际使用它的 Model Execution Manifest 中保留来源。” | 同上 · §3.3 L103 |

### A.6 Execution 模型：状态、lease/generation/fencing、重试、取消、超时、Context Manifest、调用计量

**A.6.1 领域层契约（PROPOSED）**

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A6-1 | 最小对象：Execution / Execution Context / Model Execution / Tool Invocation / Team Reply；“Execution 是本阶段唯一新增的核心领域对象” | 独立交互执行模型 V0.1 · `80da2cf8ea41…` · §1 L25–35 |
| A6-2 | “每条需要团队处理的用户消息对应一个 Execution。”“一个 Execution 只能有一个 SourceUserMessageId。不得将多条用户消息合并为同一个 Execution，也不得让一个用户消息在正常提交路径上触发多个独立 Execution。” | 同上 · §2.1 L43、§2.2 L58 |
| A6-3 | 结束结果：Completed / Failed / Cancelled；“Execution 结束不改变 Goal-chat、Goal 或 Subject 的生命周期与状态。” | 同上 · §2.3 L64–70 |
| A6-4 | 每次实际模型调用绑定所属 Execution 和自己的 Context Manifest；“同一 Execution 内后续模型调用可以使用前序步骤产生且允许共享的结果，但必须形成新的 Manifest；不得回写或修改已经执行过的 Manifest。” | 同上 · §3.2 L90–94 |
| A6-5 | Model Execution：“模型输出只有在经过当前执行流程的校验和协调后，才能影响后续步骤或最终回复。”“模型输出本身不自动成为权威领域事实、用户决定或正式 Goal / Subject 变更。” | 同上 · §5.1 L145–146 |
| A6-6 | Tool Invocation：“模型生成工具参数不等于获得执行授权。”“Goal-chat 的 OwnerScope、Subject 可见性或 Context Manifest 均不能替代工具授权。”“工具注册、参数 schema、沙箱、超时、重试策略和各类工具的人类确认策略留待后续能力与安全设计。” | 同上 · §5.2 L153–160 |
| A6-7 | **执行组织方式**：“Execution 内部可以按需采用顺序步骤、并行专业分析或工具调用依赖关系。” Execution Group = 组织同一 Execution 中一组有共同目标的模型/工具步骤；Execution Graph = 在确有依赖或并行关系时表达先后和依赖；“简单问题可以只有一次模型调用，不必创建复杂执行图。第一阶段不要求所有 Execution 都持久化为复杂 DAG，也不预设固定流水线。” | 同上 · §5.3 L164–171 |
| A6-8 | 状态集合 Queued / Running / Completed / Failed / Cancelled；转换含 `Failed → Running（…恢复/重试，且满足下述重试窗口）`；“Completed 和 Cancelled 是终态；不得重新打开。” | 同上 · §7 L204–223 |
| A6-9 | Failed 重试窗口：“只有同一 Subject 尚未接受后续用户消息时，才允许将该 Failed Execution 恢复为 Running。” | 同上 · §7.3 L245 |
| A6-10 | 并发：“同一 Subject 同一时刻最多一个未完成 Execution。”“不同 Subject 的 Execution 可以并行。”“不引入同一 Subject 的消息排队、并发回复排序或多轮交错协调机制。”“此约束是 V0.1 的有意简化；未来若真实使用场景证明需要更高并发，再单独设计。” | 同上 · §7.4 L254–259 |
| A6-11 | 取消：用户可取消 Queued 或 Running 的 Execution；“取消是对本轮处理的控制，不是删除用户消息，也不等于取消或终止 Goal-chat。”“取消确认后，不得再追加该 Execution 的最终团队回复。” | 同上 · §7.2 L236–240 |
| A6-12 | 关键不变量 14 条（每 Execution 恰好绑定一条源消息；固定 SourceSubjectId；独立不可变 Manifest；可追溯；工具权限独立校验；至多一条最终回复且归属源 Subject；等） | 同上 · §9 L298–311 |
| A6-13 | 设计结论：“Team Lead 根据问题复杂度组织固定团队角色，按需进行模型和工具调用。”“Execution Group / Execution Graph 仅在需要时组织内部步骤，不构成新的对话容器。” | 同上 · §11 L336–338 |

**A.6.2 持久化/恢复/fencing 技术契约（PROPOSED — TECHNICAL CONTRACT）**

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A6-14 | Execution 最小持久化字段：ExecutionId、GoalChatId、MainConversationId、SourceUserMessageId、SourceMessageSequence、SourceSubjectId、AcceptedContextBoundary、Status、CreatedAt/StartedAt/FinishedAt、FinalTeamMessageId、FailureCategory、CancellationReason | 执行持久化与上下文清单技术契约 V0.1 · `eaafd8e3c010…` · §2.1 L40–49 |
| A6-15 | Model Execution 子记录：“记录调用序号、模型/供应商标识（适用时）、开始与结束时间、结果状态，以及输出或错误的受控引用。”“每次真正发起模型调用都创建独立记录；重试模型调用不得覆盖之前的记录。” | 同上 · §2.2 L62–63 |
| A6-16 | “不要求 V0.1 把 Execution 实现成复杂 DAG，也不要求每个 Execution 都有多条 Model Execution 或 Tool Invocation。” | 同上 · §2.2 L71 |
| A6-17 | “V0.1 不规定 Worker lease 的具体时长、心跳协议或调度算法；这些实现必须满足本节的单一有效执行权要求。” | 同上 · §3.3 L114 |
| A6-18 | WriteEpoch fencing：每个 GoalChat 维护单调递增 WriteEpoch；异步 Worker 写入须在最终提交边界同时验证 GoalChat 仍 Active、WriteEpoch 相等、Execution 仍允许写入且持有有效执行权；“WriteEpoch 是并发安全令牌，不是新的领域实体” | 同上 · §5.2 L166–177 |
| A6-19 | “每次实际模型调用必须先形成并持久化一个 Manifest，再发起该模型调用。实际发送的模型输入必须与该 Manifest 所描述的输入一致。” | 同上 · §6.1 L218 |
| A6-20 | Manifest 最小内容含“非消息材料：实际纳入的系统指令、角色契约、工具说明等材料的稳定版本/身份”；“系统指令和固定角色契约必须记录稳定版本或不可变身份；只记录‘使用了最新 Prompt’不够。” | 同上 · §6.2 L230、§6.4 L247 |
| A6-21 | “Manifest 记录上下文材料，不授予模型或工具任何权限。”“供应商密钥、访问令牌和内部凭据不得进入 Manifest。” | 同上 · L250、L301 |
| A6-22 | 留待后续：Worker lease/心跳/超时/故障检测算法；Manifest 最终 schema 与 Token 预算算法；“流式输出的临时 UI 状态，以及何时将最终结果提交为正式 Message” | 同上 · §10 L329–336 |

**A.6.3 实现前架构决策 G-4（DEV-TASK-111；状态 DESIGN CANDIDATE）**

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A6-23 | “Alpha uses durable background Execution through one Goal-chat-specific loop hosted by the existing worker process. No new worker binary or generic job framework. The loop has a dedicated off-by-default activation gate.” | 实现前架构设计 V0.1 · `d0e91ea17a5c…` · §12 L159 |
| A6-24 | “Model provider resolution uses the existing Team LLM catalog/resolution path for the GoalChat OwnerScope's applicable project/tenant context. Persist the resolved model/provider identity and the actual Context Manifest for the call.” | 同上 · §14.2 L219 |
| A6-25 | **“No parallel fan-out of multiple agents in Alpha. One accepted user Message creates one Execution.”** | 同上 · §14.4 L239 |
| A6-26 | “One worker loop and one claim/reclaim path; no separate queue service, outbox or event bus.” | 同上 · §14.4 L238 |
| A6-27 | “Persist enough attempt/provider/model/latency/failure metadata to diagnose execution; do not introduce a generic observability subsystem.” | 同上 · §14.4 L241 |
| A6-28 | “Provider timeout must be bounded against the lease strategy. If model timeout can exceed the lease, either renew the lease while working or choose a safe lease bound; do not allow a second worker to run the same live call.” | 同上 · §14.4 L242 |
| A6-29 | “Cancellation semantics must be explicit: cancellation fences final writes, while provider cancellation/billing may not be guaranteed once the remote call has started.” | 同上 · §14.4 L243 |
| A6-30 | “Alpha therefore promises **at-most-one persisted final team reply**, not exactly-once provider invocation or billing.” | 同上 · §14.5 L258 |
| A6-31 | “Goal-chat must make every worker-owned state transition conditional on the current claim generation/token and expected Execution state … A stale worker must affect zero rows after a newer claim has been issued.” | 同上 · §14.5 L256 |
| A6-32 | team_llm_catalog：“strict model resolution through Project override → Team role policy → Team general, with explicit configuration failure and no silent fallback. Goal-chat must define its role key and project/tenant context; it must not assume the existing analysis role is the team-orchestration role.” | 同上 · §14.3 L231 |
| A6-33 | G-4 disposition：“CLOSED WITH IMPLEMENTATION PREFLIGHT.” | 同上 · §14.6 L264 |

**A.6.4 实现准备设计 V0.2（OWNER-ACCEPTED WITH CONDITIONS，2026-12-21）**

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A6-34 | “**V0.2 Owner disposition（2026-12-21）：ACCEPTED WITH CONDITIONS。** Owner 的本次 ‘go’ 接受 V0.2 设计候选，并接受独立复审报告列明的条件。… 该接受不构成 Schema/API freeze、实现验收或 AI-PM 代码实现授权” | 实现准备设计 V0.2 · `ce2ee50fad10…` · §1 L21 |
| A6-35 | “每条用户 Message 最多一个 Execution；Execution 固定 SourceSubjectId / SourceMessageId；最终最多一条团队回复。” | 同上 · §2 L27 |
| A6-36 | goal_chat.execution 关键字段：claim_generation、lease_token_hash（只存 SHA-256）、lease_owner、lease_expires_at、attempt_count、failure_code、failure_detail；team_reply 对 execution_id 建部分唯一索引 | 同上 · §3.5 L105–114 |
| A6-37 | “每次实际 provider 调用新增一条 Context Manifest，记录 provider/model、call_no、输入消息/Output 引用及顺序、转换/裁剪摘要、fingerprint 和时间。”“Manifest 写入后不可被 UPDATE 覆盖；重试产生新的 call_no/manifest，不伪装成同一次模型调用。” | 同上 · §3.6 L118–119 |
| A6-38 | 固定单一锁序：“GoalChat row → MainConversation row（需要时）→ Execution row → Output/Handoff child rows。” | 同上 · §3.7 L130 |
| A6-39 | 状态转换候选表：queued→running(claim) / running→running(heartbeat) / running→completed / running→queued(retryable failure，按分类退避) / running→failed / queued·running→cancelled / expired running→running(reclaim)；“不提供 Completed/Failed/Cancelled 回到 queued 的状态边” | 同上 · §5.1 L171–181 |
| A6-40 | Claim/fencing 细则：无锁候选预扫描→按 GoalChat→Execution 顺序加锁复验→`claim_generation+1` + 新 token hash；“所有时间判断使用数据库时钟”；heartbeat 只延长 lease，不代表业务进展 | 同上 · §5.2 L185–194 |
| A6-41 | Timeout/lease：“必须证明 timeout + safety margin 小于 lease，或启用 fenced heartbeat。”“模型调用属于外部副作用。… Alpha 只承诺 at-most-one persisted final team reply，不承诺 exactly-once provider invocation 或 billing。”“持久化 call attempt / provider / model / timeout / outcome category / manifest identity；不要记录 secret 或完整敏感凭据。” | 同上 · §5.3 L198–202 |
| A6-42 | Retry 与失败分类六类：Pre-call transient / Provider definitive rejection / Provider transient response / Post-provider uncertain / Stale claim / Cancellation | 同上 · §5.4 L206–213 |
| A6-43 | Worker 开关：“AI_PM_GOAL_CHAT_EXECUTION=off|on，缺省、空值、拼写错误均视为 off”；“Worker loop 即使进程启动也不得在开关 off 时 claim 或调用模型。” | 同上 · §5.5 L218–219 |
| A6-44 | **Model role**：“复用现有 Team LLM catalog 的严格解析路径（Project override → Team role policy → Team general fallback）；不静默回退 Fake。”“Goal-chat 定义专属 orchestration role key；不得复用 general 或把既有 analysis role 直接当作 Team Lead orchestration role。” | 同上 · §5.6 L225–226 |
| A6-45 | 未决项含：“Execution provider timeout、lease duration、heartbeat cadence、max attempts/backoff 和失败码枚举”“Goal-chat role key 及 Product-scoped Team LLM resolver 的最小映射”“Context Manifest 的 canonical serialization / fingerprint / payload size”“是否允许 Failed Execution 的用户显式 retry” | 同上 · §9 L351–357 |
| A6-46 | 授权边界：“本设计仅用于 DEV-TASK-114 的只读源码核验与 dev-ai-om 文档工作。它不授权：… 启动 Goal-chat worker、调用 LLM/provider 或产生计费” | 同上 · §11 L369–373 |
| A6-47 | **文档结构缺陷**：该文件有三个“## 12.”节（版本记录 / Review status correction / V0.2 修订记录），且 §3.4 起正文在 L399 之后整段重复一遍（L399 一行内“…冲突。### 3.4 Message 顺序…”直接拼接）。L388 段在 V0.2 文件内仍写“This V0.1 remains unchanged”。 | 同上 · L379–399、L414–704 |

**[整理] 调用计量（call accounting）**：设计族内没有名为“call accounting/调用记账”的专门机制；最接近的已接受要求是 A6-15（每次实际调用独立 Model Execution 记录）、A6-27（持久化 attempt/provider/model/latency/failure 元数据，但不引入通用可观测子系统）、A6-37（每次调用一条 Manifest，含 provider/model、call_no）与 A6-41（持久化 call attempt…outcome category）。`rg "call.?accounting|调用计量|调用记账|用量|usage"` 在三份 Alpha 文档中 **[未见]** 命中（UNKNOWN：无专门的用量/计费记账设计）。

**[整理] 流式输出**：仅 A6-22 提到“流式输出的临时 UI 状态…留待后续设计”；设计族内没有定义流式呈现、重连或 Execution 进度推送契约（`rg "流式|stream|SSE|WebSocket|重连|reconnect"` 在 Alpha 设计基线/实现前架构/开发交付要求三份文档中 **[未见]** 实质命中）。

### A.7 Output / Artifact / Workspace / proposals / retain 语义

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A7-1 | “Discussion Output 是用户与 LLM 在讨论过程中有意整理并保留的、可独立理解和复用的认知成果；它不是每条 Message 的副本，也不是正式 Domain Object、Goal、CUT 或 Task。” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §2.10 L150 |
| A7-2 | “LLM 可以在讨论过程中识别并起草有价值的 Output；用户可以修改、要求保留或确认。无需等到 Goal-chat Completed 才能形成。”Alpha 最小语义：标题、内容/摘要、来源 Subject、相关源 Message 引用 | 同上 · L151–152 |
| A7-3 | “被否定的方案、反例和否定原因也可以保留；保留只代表有参考价值，不代表认可。” | 同上 · L155 |
| A7-4 | “保留、跨 Subject/Goal-chat 引用、Explicit Adoption 和 Candidate Handoff 是四种独立行为。引用不等于采纳；采纳不等于授权交接。” | 同上 · L156 |
| A7-5 | “LLM 提出草稿不等于持久保留；只有用户明确要求保留或明确确认后，才形成持久 Output。未保留草稿无需出现在 Workspace。” | 同上 · §2.11 L165 |
| A7-6 | 归属：“每个已保留 Discussion Output 归属于且仅归属于一个 Goal-chat；不建立全局独立所有权。”“来源 Subject 记录 Output 形成时的讨论上下文及来源，不是 Output owner，也不决定 Output 生命周期。” | 同上 · §2.12 L176–177 |
| A7-7 | 可见范围：“Subject Workspace 只列出当前 Subject 自身形成的 retained Outputs，以及通过既有授权流程明确引用/提供给当前 Subject 的 Outputs；不得因为 Subject 属于同一 Goal-chat 就自动列出、读取或注入其他 Subject 的全部 Outputs。” | 同上 · §2.14 L198 |
| A7-8 | “保留与 Goal-chat 生命周期解耦”（标题即结论）；Cancelled 时保留此前已明确保留的 Output，不提交 Candidate Intake | 讨论成果独立保留补遗 V0.1 · `db8847654047…` · §1 L10、§3 L24–30 |
| A7-9 | “Alpha 不新增 Output Archived/Transferred 等状态，也不引入级联删除或额外生命周期工作流。” | Discussion-Output归属与生命周期补遗 V0.1 · `01acdd59c9d0…` · §3 L28 |
| A7-10 | “Alpha 不在 Workspace 常驻一个容易与‘保留’混淆的‘提交 CUT’按钮。” | Discussion-Output-Workspace交互设计补遗 V0.1 · `642e4c7fb20b…` · §5 L47 |
| A7-11 | Output 成熟度 Draft/Confirmed “不是 privacy/visibility”；retained Output 才是跨上下文可发现候选；“Do not add a new visibility enum or per-Output permission model in this task.” | 实现前架构设计 V0.1 · `d0e91ea17a5c…` · §13.4 L191 |
| A7-12 | Output 物理规则：`retained_at` 表示保留事实；内容编辑只更新内容与 revision，不更新来源 Subject/Message 关系；Output provenance source rows 禁止 UPDATE/DELETE | 实现准备设计 V0.2 · `ce2ee50fad10…` · §3.6 L120–124 |
| A7-13 | 前端：proposal/Output 草稿“仅由真实 `team_reply` 内容渲染”，“仅在用户点击后持久化（HCI-03/09/10）”；“此处 Draft 指前端从真实 team_reply/proposal 生成的草稿对象；不假定后端存在独立持久化 Draft 实体” | Figma-前端实现准备 V0.2 · `70c5b0cb0d19…` · L82、L353；DEV-TASK-116 · L56 |

**[整理] “proposal”**：设计族中没有名为 proposal 的独立领域对象。与 proposal 最接近的是 (a) LLM 提出的 Output 草稿（不持久化，用户明确要求保留才成为 Output）；(b) LLM 提出的 Goal 草稿 / Subject 创建·切换建议（用户确认才生效）。`rg "proposal"` 命中仅在 Figma 前端实现准备与 DEV-TASK-116，均指“团队回复内由 `team_reply` envelope 携带的卡片”。**[未见]** 正式的 proposal 数据契约（UNKNOWN：proposal 的结构化 envelope schema 未在 dev-ai-om 定义，可能在实现仓库 ai-pm 的 S0-API-DTO 候选中——`result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md` L136 仅规定 “Message speaker/kind pairs: `user/user` or `assistant/team_reply` only. Lifecycle/audit events are not chat Messages.”）。

### A.8 Candidate Handoff 与正式 CUT / Task：谁创建、Human Gate

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A8-1 | “只有 Goal-chat Completed 后，才能向 AI-PM 交接用户选定的认知变更候选材料。AI-PM 基于候选材料创建正式 CUT…Goal-chat 不创建 CUT 对象，不把自己的界面确认记录当作权威凭据，也不重新实现 CUT 分发、排序、依赖、结果追踪或执行状态管理。” | 总架构协调修订 V0.1 · `406de7e2e812…` · §6 L159 |
| A8-2 | Completed 流程 7 步：整理成果→用户选择→未选 Subject 保留→整理候选材料（不是 CUT 对象）→交接 AI-PM 创建并拥有正式 CUT 草案→用户经 AI-PM CUT workflow 逐条 Review（界面可由 Goal-chat 呈现，权威记录属于 AI-PM）→AI-PM 冻结并分发 | 同上 · §3.1 L80–87 |
| A8-3 | “GoalChat 不创建或拥有 CUT，不保存 CUT 状态副本，不负责冻结、分发或跟踪消费结果。” | 独立领域模型 V0.1 · `e85b448538df…` · §10.2 L226 |
| A8-4 | 执行模型 §8.3：“LLM 可协助整理符合 Cognition 所定义 CUT DTO 的候选内容，但该内容在 AI-PM 创建正式 CUT 对象前，不是 CUT 草案对象。”“Execution / Goal-chat 不拥有 CUT 身份、状态、冻结、分发或消费结果跟踪职责。” | 独立交互执行模型 V0.1 · `80da2cf8ea41…` · L282–290 |
| A8-5 | “CUT 消费过程中独立发现的 Task 仍由 AI-PM 创建和管理；Goal-chat 不能创建正式 Task 或接管其生命周期。” | 1.0-Alpha-跨文档一致性审查 V0.1 · `e3d5c31674ee…` · §3.5 L76 |
| A8-6 | 开发交付要求 §3.9：“Goal-chat 提交的是认知变更候选材料及来源关系，不是 CUT。”“Goal-chat 不生成 CUT ID、不确认 CUT、不冻结 CUT、不镜像 CUT 状态，也不等待 CUT 下游处理完成。”“Candidate Intake 接收端若尚未实现或未获批准，不得假装交接成功” | 开发交付要求与验收标准 V1.0 · `29d5a7de4eac…` · L113–117 |
| A8-7 | Owner 部署边界决策：“Goal-chat 1.0 Alpha 是 AI-PM 系统内部的独立领域模块，不是独立微服务。”职责表：Goal-chat module = 生命周期与对话 / MainConversation·Subject·Goal·Workspace / 讨论整理与候选材料准备 / 用户选择交接材料的交互；AI-PM Core = Candidate Intake authority / handoff receipt / CUT identity·lifecycle·user confirmation·freeze·dispatch / Formal Task identity·lifecycle·dispatch | 内部模块部署边界决策补遗 V0.1 · `f1490df40c84…` · §1 L9、§2 L19–24（状态 OWNER-CONFIRMED ARCHITECTURE DECISION） |
| A8-8 | Handoff 仍需五项：用户明确选择并授权本次 handoff / 可信人类认证上下文 / 精确 OwnerScope 当前资格 / 授权证据绑定 Goal-chat instance·handoff_id·内容指纹·允许操作 / 可审计记录 | 同上 · §3 L32–37 |
| A8-9 | 对旧设计的处理：“DEV-TASK-096 的独立 workload identity 方案成为历史候选方案，不再是 Alpha 当前架构。”“DEV-TASK-099 的 D-01 … 服务间身份前提不再适用。” | 同上 · §4 L43–45 |
| A8-10 | 实现前架构 §7：“Goal-chat 不直接创建 CUT/Task，不镜像 CUT 状态，也不等待 Cognition 消费完成。”“协议 Draft 0.2.7 仍是 Draft / 未激活 / 未 implementation-ready” | 实现前架构设计 V0.1 · `d0e91ea17a5c…` · L114–116 |
| A8-11 | GCH-14 / GCH-33 / GCH-34 / GCH-35 / GCH-49…53（AI-approved）：Goal 确认不触发 CUT；Completed 后 LLM 生成 CUT 草稿、用户逐条 Review；Cancelled 不生成 CUT；Goal-chat 不重复实现 CUT 生命周期 | 决策登记册 V0.3 · `13648fc2267e…` · L919、L950–952、L976–980 |

**[整理] 措辞演变（需注意，不是实质冲突）**：早期文档（决策登记册 GCH-33、设计整合基线 §6.3 L260、独立领域模型 §3.3 L67）写“LLM 生成 CUT 草稿”；后续文档（总架构协调修订 §6、执行模型 §8.3、Alpha 基线 §2.9、开发交付要求 §3.9）收紧为“Goal-chat/LLM 只整理**候选材料**，AI-PM 创建并拥有正式 CUT 草案”。现行规范性文件（开发交付要求 V1.0 §7 优先级第 1）采用后者。

### A.9 Domain Context / cognition digest / 刷新；跨 Goal-chat 发现与复用

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A9-1 | 两种数据体系并列：Subject 工作认知（cognition_digest）**非权威、LLM 维护**；正式领域对象（Domain Objects）**权威**、由原权威系统维护 | Domain-Context-数据契约与工作认知刷新 V0.1 · `dd0e5d1323d6…` · §1 L12–17（状态 DRAFT — 待 Owner 评审；DEV-TASK-119 D1 交付物） |
| A9-2 | 四条不变式：禁止从 cognition_digest 推断正式领域对象；不存在正式对象时显式空态；“刷新只更新当前 Subject 的工作认知；失败不覆盖原有有效工作认知；刷新≠正式 Domain Change”；无法读取的对象显式报告缺失 | 同上 · L21–24 |
| A9-3 | authority ∈ {kb, pc, projc, delivery}；alpha 中 kb/pc/projc “显式不可用：availability=unavailable，unavailable_reason=authoritative_source_not_connected”；仅 delivery（requirement / work_package）真实解析 | 同上 · §2.1–2.2 L33–51 |
| A9-4 | “线协议披露（TB-006）：alpha 解析全部在 ai-pm 进程内完成，不发起任何跨仓库调用；未来接入 congition 读侧必须先按 `protocol/` 纪律定案协议（目录预留位 `IVP-KB/PC/PROJC-SERVICE-001`），再实现对应解析器。” | 同上 · L55 |
| A9-5 | 激活记录是「相关领域对象列表」的唯一 alpha 来源；“LLM 输出与 cognition_digest 均不得产生或修改它”；不随 Subject 切换/派生自动传播 | 同上 · §3 L80–85 |
| A9-6 | cognition_digest v2 信封由服务端在写入时包装（“LLM 只声明内容，不声明权威性/版本”）；`authority: non_authoritative_working_cognition`；“归属唯一 Subject…不跨 Subject 共享/同步” | 同上 · §4.1 L91–109 |
| A9-7 | 两条写入路径同事务 fenced：`chat_finalize`（“execution 租约校验内写 digest，version + 1”）与 `cognition_refresh`（CAS on `cognition_digest_version`；冲突→`digest_superseded`，原 digest 保留）；每 Subject 至多一条在途刷新 | 同上 · §4.2 L114–118 |
| A9-8 | **已实现 Alpha 的模型 role key 线索**：刷新 worker “与聊天执行共用 GoalChatModelPort，role 复用 `goal_chat_team_lead`”；独立开关 `AI_PM_GOAL_CHAT_COGNITION_REFRESH` 默认 off；“聊天编排提示词仅增补可选 `summary` 字段说明；`parse_envelope` fail-open 行为不变” | 同上 · §5.1 L125、§4.1 L110 |
| A9-9 | 刷新 LLM 输出“声明 JSON：digest_update{objects[],summary?,notes?} + affected[…]”；“解析失败=刷新失败（fail-closed），digest 不动”；刷新不产生任何正式领域对象写操作 | 同上 · §5.1 L127、§5.2 L133 |
| A9-10 | DDD-07 / DDD-08（User-confirmed）：用户可主动刷新 DDD 设计；须区分 Refresh、Cognitive Update、Formal Domain Change | 决策登记册 V0.3 · `13648fc2267e…` · L338–339 |
| A9-11 | UI 规则：Domain Context Tab 含 A. Subject 工作认知（默认摘要、可展开、允许主动刷新、“明确标识这是 LLM 维护的工作认知”“不得将其表述为正式领域权威对象”）/ B. 相关领域对象 / C. 刷新与比较五步；“如果后端无法提供对象引用、权威版本或比较结果，前端不得自行推断并伪造刷新结果。” | UI-交互规范 V1.0 · `c56d8ede2666…` · §7.2 L226–275 |
| A9-12 | 跨 Goal-chat 发现与复用原则：“用户自然语言提出复用意图，LLM 负责在授权范围内发现旧 Discussion Outputs；不要求用户提供内部 ID，也不建立全局知识库页面。”“LLM 不得把‘找一下’扩大为‘读取并采纳’，也不得把一次请求解释为永久访问授权。” | 跨Goal-chat成果发现与复用交互补遗 V0.1 · `d630c3b1cba8…` · §1 L10–12 |
| A9-13 | “没有用户请求或其他明确权限时，不主动扫描全部历史 Goal-chat。”“所有发现和读取都必须由权威服务端重新验证访问权；同一用户、同一 Product、Subject 派生关系或历史引用本身都不自动证明有权访问。” | 同上 · §3 L32–33 |
| A9-14 | Alpha 非目标：“不建立全局 Output 搜索页、知识库、文件夹、标签或评分。”“不建立独立搜索工作流、后台订阅或自动推荐系统。”“不设计物理索引、向量数据库、API/DTO 或权限缓存策略。” | 同上 · §9 L98–102 |
| A9-15 | G-2 授权映射：跨 Goal-chat 访问按**源 Goal-chat 不可变 OwnerScope** 用既有 AI-PM 可见性规则授权；“no global unscoped search followed by LLM filtering” | 实现前架构设计 V0.1 · `d0e91ea17a5c…` · §13.1–13.3 L169–187 |

### A.10 UX 规则：用户看到什么、能否展开过程、用户干预、用户指定角色

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A10-1 | 产品原则 4：“**单一团队界面**：八种专业职责是团队内部协作分工，不向用户展示 Agent 管理、工作流编排或八条独立回复。” | 开发交付要求与验收标准 V1.0 · `29d5a7de4eac…` · §2 L23 |
| A10-2 | §3.2 团队回复：“用户每次看到一条统一团队回复。”“不要求每轮八个角色全部发言，也不向用户暴露 Agent 调度细节。” | 同上 · L42–44 |
| A10-3 | 验收 HCI-02：“单一团队回复 \| 用户看到一条协调后的团队回复；不需要管理 Agent” | 同上 · §5 L147 |
| A10-4 | §5.1：“UI 不要求用户理解数据库、Execution、Context Manifest、fingerprint、CUT 内部 ID 等实现术语。”“不因实现便利新增本文件明确排除的复杂机制或用户操作负担。” | 同上 · L178–179 |
| A10-5 | HCI-22：“执行失败、不可访问、无法交接等状态有清晰说明和可恢复指引，不伪报成功”；通用质量：“提交中、执行中、失败和完成状态不混淆” | 同上 · L167、L174 |
| A10-6 | AC-02（设计基线）：“用户收到一条统一团队回复；必要的分歧、依据和不确定性被说明；不强制八个角色逐一发言。” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · L237–240 |
| A10-7 | 回复内容规则：先回应用户当前问题，再呈现有价值的專业意见→专业意见；说明重要理由、依据、风险、分歧和不确定性；“不展示重复意见、无实际影响的细节争论或未经整理的内部推演。”“角色没有新判断时可以不发言。” | 软件团队定义 V0.1 · `b540c52e2afc…` · §5.4 L380–384 |
| A10-8 | “有价值的专业意见可以标注来源角色” | 同上 · §5.1 L358 |
| A10-9 | 用户指定角色：“用户可以要求某个专业视角参与；不需要分配 Agent 或安排执行顺序。”（GCH-39：“用户可要求专业视角参与，但不需分配 Agent 或管理内部协作”） | 设计整合基线 V0.1 · `b7a75fa5b040…` · §7.3 L317；决策登记册 V0.3 · L961 |
| A10-10 | 用户干预（设计基线保留问题 4）：“Goal-chat 对用户可见的取消当前 Execution 与取消整个 Goal-chat 的交互差异。”（仍为开放问题） | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §6.2 L360 |
| A10-11 | 开发交付要求：“用户不需要先填写 Goal、Subject、Project 归属、Agent 或执行参数。” | 开发交付要求与验收标准 V1.0 · `29d5a7de4eac…` · L14 |
| A10-12 | **Execution 的前端呈现（Draft 候选）**：提交响应内嵌 `execution`（`queued|running|completed|failed|cancelled`）+ 消息集轮询（`team_reply` 到达即整体替换可见消息集并清除执行中提示）；“实测路由面**没有**独立 execution 查询端点（§7.4 GAP-API-01），因此刷新后无法重查在途 execution——状态不明确时使用中性文案「等待回复」；前端不自行推断执行中” | Figma-前端实现准备 V0.2 · `70c5b0cb0d19…` · §6.3 F-C L184–185、§6.5 L204（状态 Draft — 待外部独立复核与 Owner 审批） |
| A10-13 | “2.5s 为实现观察值，不是产品承诺；继续采用轮询，不引入 SSE/WebSocket（边界；TB-14）。” | 同上 · §6.4 L197 |
| A10-14 | 提交三分支：201 新建（呈现消息 + 内嵌 execution.status 执行中态）/ 200 幂等重放 / 409 `goal_chat_conflict`（活跃执行/绑定冲突）→ 不覆盖 draft，呈现“等待当前处理完成”指引 | 同上 · §6.3 F-C L184 |
| A10-15 | “proposal 卡片仅由真实 `team_reply` envelope 渲染且仅在用户点击后持久化”；“UI 不暴露 Execution/Context Manifest/fingerprint/CUT ID 等实现术语（§5.1，含 i18n 文案）” | DEV-TASK-116 任务文件 · L56 |
| A10-16 | Interaction Intensity 四模式 Conservative / Balanced（默认）/ Collaborative / Expert；“参与积极程度是交互风格配置，不是权限配置。” | 人机交互与目标驱动协作架构 V0.3 · `c95aedf96a3b…` · §3 L48–59 |
| A10-17 | “在用户已经发起的当前交互内，AI 可以：…在已授权任务范围内连续推进，不必每个内部步骤都重新询问。” | 同上 · §2 L34–38 |

**[整理] 关于 “ExecutionView” / “展开过程”**：在 dev-ai-om 全库 `rg "ExecutionView|execution_view"` 只命中 Vue 仓库的 `ProductExecutionView.vue`（Product 区的 Task/Run 视图）与旧 PA-06 的 `CollaborationExecutionView`，**均与 Goal-chat 无关**；Goal-chat 没有“ExecutionView”这一命名对象，也没有“可展开的内部过程/推理过程”UI 规则——现行规则是 A10-1/2/4/7（不暴露调度细节、不展示内部推演、不要求用户理解 Execution）。**[未见]** 任何“展开团队内部协作过程”的已批准交互设计（UNKNOWN：若设计需要此能力，属新增用户可观察行为，按开发交付要求 §6 L196 须先提交 Owner 决定）。

### A.11 Alpha 范围、明确非目标、以及是否承诺过多成员演进

| # | 事实 | 文档 / blob / 位置 |
|---|---|---|
| A11-1 | 1.0 Alpha 最小模型 10 条（一个聚合根；唯一 MainConversation；唯一追加式 Message 历史；多 Subject；零或多 Goal；一个 CurrentSubjectId；一条用户消息触发一个 Execution，“最终最多追加一条团队回复”；每次模型调用独立 Manifest；Completed 后交接候选材料；可逐步形成 Discussion Output） | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · §1 L14–25 |
| A11-2 | 明确不属于 1.0 Alpha 的 8 条（见 A4-12） | 同上 · §5 L336–345 |
| A11-3 | 开发交付要求 “Alpha 明确不做” 9 条：八个独立运行时 Agent/用户可管理 Agent/复杂 Agent 编排界面；多人共同编辑、通用 ACL、邀请和角色管理；完整知识库等；通用 Workflow/审批/规则引擎、第二套 Job 系统或独立微服务；自动创建/同步正式 Product·Project Goal；自动把 LLM 建议当成用户决定；自动把引用内容当作当前结论；自动拆分/合并 CUT 或在 Goal-chat 管理 CUT/Task 生命周期；对权限变更与在途请求提供严格竞态保证 | 开发交付要求与验收标准 V1.0 · `29d5a7de4eac…` · §4 L128–138 |
| A11-4 | UI 规范 “Alpha 明确不做” 13 条：多条独立 Subject Conversation；独立 Branch 实体；完整 DDD 编辑器；自动修改正式领域对象；CUT 生命周期管理；独立知识库页面；通用任务看板；复杂关系图编辑器；**通用 Agent 管理界面**；复杂表单驱动的 Goal-chat；自动创建 Subject；自动采纳 Output；将所有 Subject Outputs 自动注入当前上下文 | UI-交互规范 V1.0 · `c56d8ede2666…` · §11 L407–421 |
| A11-5 | 外部系统边界：“固定 LLM 团队是系统内部职责协作模型，不是额外的人类成员。”“若未来需要多人类共同参与，应单独设计参与者身份、授权、消息作者和并发编辑契约。” | 外部系统集成边界契约 V0.1 · `561d517a0613…` · §2.4 L63–69 |
| A11-6 | 模型供应商边界：“模型供应商是推理能力提供方，不是 Goal-chat 的领域权威，也不是用户授权主体。”“模型供应商切换、模型路由和供应商 SDK 属于后续技术选型，不改变上述领域契约。” | 同上 · §3.1 L97、§3.2 L110 |
| A11-7 | 责任表：Team Lead / LLM 负责“理解用户输入、提出分析计划、组织专业角色、提出工具调用建议”；不负责“自行授予工具权限、确认用户决定、绕过服务端授权” | 同上 · §3.1 L94 |

**[整理] 关于“后续演进 / 演进路线 / Phase 2 / 未来”中对多 Agent、多成员、委派、并行成员、LLM Team 的提及**：对 39 份 HCI-01 设计文档执行 `rg -i "后续演进|演进路线|Phase ?[2-9]|第二阶段|并行成员|LLM Team|多成员|子代理|动态角色|角色加入|多模型|模型路由"`，**没有任何一处承诺未来演进为运行时多成员/多 Agent 团队**。仅有的“未来”语句是：
1. 软件团队定义 L43：“未来是否调整团队组成另行讨论。”（指是否增减固定角色，不是运行时形态）
2. 独立交互执行模型 L259：“未来若真实使用场景证明需要更高并发，再单独设计。”（指同一 Subject 的 Execution 并发，不是成员并行）
3. 实现前架构设计 L145：Outbox “除非未来具体证据证明必要”。
4. 总架构协调修订 §10 开放事项 7：“原 V0.3 中非 Goal-chat 场景是否仍需要 per-Goal MainConversation 或专用 Conversation 类型。”

### A.12 跨文档一致性审查发现与总架构协调修订要点

| 报告 | 状态 / 日期 | 关键发现 |
|---|---|---|
| `HCI-01-Goal-chat-跨文档一致性审查报告-V0.1.md` · `72f693d3d11f…` | “PASS — DESIGN BASELINE CONSISTENT” · 2026-12-20 | 审查中修复三处边界：(1) 工具调用/结果/内部记录与 MainConversation Message 的关系（§3.5）；(2) Failed 重试窗口（§3.6）；(3) GoalChat 终态与未完成 Execution（§3.7）。L176：“本阶段不再建议增加新的核心执行实体或复杂工作流机制。” Open Items 含 “7. 流式回复是否作为临时 UI 状态呈现，以及最终 Message 的提交时机。”“8. Execution 审计、诊断、可观测性与隐私边界。”（L156–157） |
| `HCI-01-Goal-chat-1.0-Alpha-跨文档一致性审查-V0.1.md` · `e3d5c31674ee…` | “PASS WITH CONDITIONS — AI-APPROVED UNDER DELEGATED DESIGN-REVIEW AUTHORITY” · 2026-12-20 · DEV-TASK-093 | 修复三类不一致：(1) 旧 Conversation 复用建议与 Owner 独立建模决定冲突→新增 HCI-D24；(2) 整合基线把 UI 布局整体列为非目标与 Chat+Subject Workspace 双区域方向有歧义→增补交互澄清；(3) Technical Lead Role Contract 陈旧未决项关闭（L16–20）。条件 C-01…C-05（L84–88）：Product 身份与授权接口未证明；Intake wire contract 未验证；跨 Subject Explicit Adoption 粒度未裁决；Subject cognition 持久化未定义；**“当前审查不是独立评审，Owner acceptance 仍待记录”**。L120：“Any subsequent edit invalidates this exact-head review and requires rechecking the changed source.” |
| `HCI-01-Goal-chat-技术设计基线总审查报告-V0.1.md` · `cd461479f6c8…` | “CONDITIONAL PASS — TECHNICAL DESIGN BASELINE” · 2026-12-20 | L13：“未发现必须新增平行 Conversation、事实库、CUT 生命周期或通用工作流引擎的理由。”修复：CUT Intake 不可用时“待提交状态”归属集成适配层（§4.1）。V1 简化决策复核（§5 L177–186）。§7（L206–221）CUT 所有权专项复核：原 PASS 不得被理解为 Goal-chat 可创建 CUT；“后续接口设计必须以‘交接候选材料，由 AI-PM 创建正式 CUT’为唯一正确语义” |
| `HCI-01-Goal-chat-文档基线最终审查报告-V0.1.md` · `a445ec56f849…` | “CONDITIONAL PASS — Goal-chat 领域概念基线一致；整体 HCI-01 总架构仍待 Owner 最终确认” · 2026-12-20 | 识别 V0.3 第 4 / 11 / 23 / 29.9–29.16 节与 Goal-chat 新模型的冲突及处理（§3.1–3.6）；保留的 V0.3 能力（§4 L110–124，含 “Execution Group / Execution Graph 的执行组织语义”“Human Gate、Capability Authorization 和后端权限验证”）；最终判定表：“整体 HCI-01 Owner 最终批准 \| NOT YET APPROVED”（L166） |

**总架构协调修订 V0.1（`406de7e2e812…`）改变早期文档的要点**：
- M1（§2.2 L30–38）：MainConversation 归属于 Goal-chat 而非 Goal；V0.3 的 MainConversation / Subject Conversation / Change Analysis Conversation 细分属旧概念模型，“Goal-chat 第一阶段不据此创建多个用户可见的讨论容器。一次交互内部的分析步骤仍可由 Execution Group / Execution Graph 组织；执行图不是新的讨论空间。”
- M2（§2.3 L42–53）：Goal 五字段、仅 Pending/Confirmed、“Goal 确认不触发 CUT、开发任务或 Goal-chat 完成”、不维护独立版本历史。
- M3（§2.4–2.5 L57–72）：Subject 归属 Goal-chat、Active/Inactive；派生用 ParentSubjectId + ForkMessageId，不建 Branch；合并不做物理合并。
- M4（§3 L76–93）：Goal-chat 生命周期 Active/Completed/Cancelled；Completed 后交接候选材料给 AI-PM 创建 CUT；Cancelled 不交接。
- M5（§4 L97–112）：固定八角色为职责契约；“Subject 管理是 LLM 的主动职责，Subject 的重要变正是用户的决定。”创建和切换逐项确认；Subject > 20 建议拆分。
- M6（§5.1 L118–124）：切换 Subject 是实际上下文切换；Context Manifest / Execution Group / Execution Graph 原则继续有效。
- M7（§6 L149–159）：Cognition/CUT 权责——“Goal-chat 不创建 CUT 对象”。
- M8（§7 L163–181）：V0.3 中继续有效的 13 条原则 + 第 10 条澄清（L176）：“Owner 已明确 Goal-chat 独立建模、不采用之前的 Conversation 实现；该决定优先于本修订中任何可能被理解为旧 Conversation 复用的历史建议。”
- M9（§8 L185–201）：旧条款协调矩阵（含第 29.9 节专用 Change Analysis Conversation “不再创建独立用户可见 Conversation 容器，具体承载方式归入 Goal-chat MainConversation 内部执行组织，接口仍 Open”）。**格式缺陷**：L198–199 表格行内含字面 `\n`，未正确分行。
- M10（§9 L205–211）：Goal-chat 领域文档优先级：①本协调修订 ②设计整合基线 V0.1 ③软件团队定义 V0.1（团队角色与协作契约范围）④决策登记册 V0.3 中 GCH-01…53 及仍有效决策 ⑤总架构 V0.3 兼容原则与历史条款。
- M11（§10 L219–225）：仍然开放的 7 项设计事项。
- M12（L240–247）：Owner decision clarification（独立建模）与 Team role contract closure note（“not a new role or runtime-Agent authorization”）。

**[整理] 早期文档被后续文档取代的关键点（设计师引用时须注意）**：
1. “每 Goal 一个 MainConversation / Subject Conversation / Change Analysis Conversation”（SUB-53…67，V0.3 §29.9–29.14）→ 被 GCH-09 与协调修订 M1 取代。
2. Conversation Applied/Discarded、Application Package（CONV-01…04，V0.3 §23）→ Goal-chat 改为 Completed/Cancelled、不建 Application Package。
3. Goal 生命周期 Proposed/Active/Paused/Achieved/Abandoned/Superseded → Pending/Confirmed。
4. Subject 多状态生命周期 → Active/Inactive。
5. Subject 拆分把原 Subject 标 Superseded → 派生不改变原 Subject。
6. Public Output 的 Draft/Published/Withdrawn/Superseded（V0.3 §20.4）→ 仅 Effective/Ineffective（CTX-25）；Alpha 实现侧又以 `retained_at` + 成熟度 draft/confirmed 表达。
7. “LLM 生成 CUT 草稿” → “LLM 整理候选材料；AI-PM 创建 CUT”。
8. 复用旧 Conversation Runtime / Response Envelope / Context Anchor·Item（V0.3 §14–15、HCI-D23）→ HCI-D24 独立建模。
9. 独立 workload identity / service-JWT / one-time delegation grant（DEV-TASK-096/099）→ in-process Alpha（DEV-TASK-101）。
10. Product 访问 = owning-Team membership（实现前架构 §13.2、Alpha 基线 §13 L452）→ Product membership + Product–Project association（开发交付要求 §3.10、IV-ACCESS-001；见 B 节）。

---

## B. Owner 决定

### B.1 决定文件清单（逐份实读）

| # | 文件 | blob SHA | 状态 / 日期 | 与 Goal-chat 相关的裁决 |
|---|---|---|---|---|
| B1 | `docs/开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md` | `dc6a5fc796d2…` | “CONFIRMED BY PROJECT OWNER”（2026-12-19） | **无 Goal-chat 直接裁决**。对象为 DEV-TASK-082/083/084（单机部署、建项目补 team-id、Harness 接入 MCP 与团队级凭据）。旁及：D14-3 “团队判定只在 `/mcp` 工具层生效”；D14-6 OD-10 “为内嵌 `/mcp` 新建草案协议记录”（即 IVP-AI-PM-MCP-001）；Governance L40 “不授权任何实现、合并、部署或主机操作”（除 D14-12 增量 2） |
| B2 | `docs/开发/决策/DEV-决策-019-HCI-01前端线与立项裁决.md` | `a6c2ff477bac…` | “CONFIRMED BY PROJECT OWNER”（2026-12-23，答复“按照你的推荐执行”） | **D19-1**：Workspace 页签 = Overview / Domain Context / Outputs 三页签；Subjects 树在 Overview；Goal 在 Goal Header。**D19-2（GAP-API-01）**：“`GET /goal-chats/{id}/executions/{eid}` 在 116 R3（真实后端联调）前由后端任务补齐（ai-pm 仓…路由面登记 IVP-AI-PM-HTTP-001 随迁）。前端在此前保持中性「等待回复」兜底”。D19-3 PR 合并时机；**D19-4** “IA-06/08/10 顺延：待后端 PR #81/#82 合并 + 跨 Subject Outputs 引用/采纳的后端 API 面决策后另行立项”；D19-7 ProjC V1 设计任务立项（DEV-TASK-131）。Governance L27：“不授权 116 契约修订之外的前端实现、PC/ProjC 服务实现、协议状态变更或建仓动作” |
| B3 | `docs/开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md` | `a39c10869a42…` | “已批准（Owner 2026-12-25「go」）” | **D20-1** Product-centric 前端 IA 候选 V0.2 接受为设计基线（“设计接受 ≠ 实现授权”）；**D20-2** “Product 工作区以四区（Goal-chat / Harness Inbox / Execution / Resources）为主导航，Product Overview 为 Product 默认工作区入口”；D20-3 Resources 初期只读；D20-4 批准 DEV-TASK-141；**D20-6** Owner 方向输入：“①用户无需在前端区分 Project，权限（直接授予或经 Product 关联，依 IV-ACCESS-001）驱动全局聚合可见；②用户两大核心参与方式 = Goal-chat + 协助 Harness 处理 Task 中断，对应四区前两个一级区。” 边界 L22：“Goal-chat 独立领域模型 / OwnerScope / CUT 与 Task 权威边界、Harness/Runner 执行边界（AGENTS.md §2）均不变。” L15：“现行授权仅 IV-ACCESS-001（已批准生效）…不得引入额外 Project ACL 门。” |
| B4 | `docs/开发/决策/DEV-决策-024-GoalChat入口方向与前端合并序列-2026-12-25.md` | `38515e112997…` | “已批准（Owner 2026-12-25 会话裁决「A」）” | **D24-1**：“先合并 goal-chat-alpha 前端栈（PR #12/#13…）进 `ai-pm-frontend` main；阶段 1 分支随后 rebase 并小修对齐 s6 方向——Product 区 Goal-chat 入口改为纯上下文派生（OwnerScope=Product 由产品上下文派生），移除手选/手填控件”。D24-3 本地门槛纪律；**D24-4**：“不改 Goal-chat 后端、不改 OwnerScope API 语义、不扩大阶段 1 范围…HCI-01 后端线（PR #81/#82）不受本裁决影响” |
| B5 | `docs/开发/决策/DEV-决策-025-全局项目列表过滤与产品列表口径-2026-12-25.md` | `4b94868a0012…` | “已批准（Owner 2026-12-25 口头裁决）” | 无 Goal-chat 专属裁决。D25-3：“「全局当前项目」概念退役”；L23 “IV-ACCESS-001 不变：Product membership + 有效关联 = 充分授权” |
| B6 | `docs/开发/决策/DEV-决策-026-全局介入收件箱与双上下文菜单主从-2026-12-25.md` | `1907517e9dc9…` | “已批准（Owner 2026-12-25「go」）” | 无 Goal-chat 专属裁决。D26-3 命名：“Product 区「Harness Inbox」…全局面用「介入收件箱」” |
| B7 | `docs/开发/决策/HCI-01-Owner-设计接受决定-2026-12-23.md` | `c626d77ec27d…` | “ACCEPT WITH CONDITIONS”（2026-12-23） | **范围陷阱：接受对象仅限 `HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md`**（L5），不是 HCI-01 整体、也不是团队/执行模型。条件：DEV-REVIEW-079 须非作者独立评审；P1-01（Goal-chat-scoped Domain Object membership 契约）；P1-02（ProjC 关系契约）；“本次决定不授权任何代码实现、API/DTO/schema 或 ProjC 数据变更、CUT 操作、PR #13 合并、Workspace 集成或新增运行时依赖。”（L17–20） |
| B8 | `docs/治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md` | `0dc743bab24f…` | “已批准（Approved）”（2026-12-23） | “适用范围：Idevance 全平台；首先适用于 AI-PM 的 Product-scoped Goal-chat 与 Domain Context”。决定：“用户只要是某个 Product 的成员，即有权访问该 Product 关联的全部 Project。”“**Product membership + Product–Project association 即构成该 Product 上下文中的充分授权。** 不需要再单独检查用户是否为关联 Project 的成员，也不需要为此建立第二层 Project ACL 授权门槛。” 规则 4：“Product-scoped Goal-chat、domain-object resolution、list/detail、refresh comparison、worker/background processing 等路径必须一致采用此规则；不得额外要求 Project membership。” 处置：“DEV-TASK-125：取消”“ai-pm PR #84：已由 Owner 关闭，未合并”。L43：“若既有文档、测试或实现仍要求 Product 成员额外通过 Project membership 检查，应将其标记为与本决定冲突并修订” |

未在要求范围内、但同目录存在的较新决定（**未读**，仅登记存在）：`DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md`、`DEV-决策-028-断点D裁决-MCP执行解析工具-2026-12-26.md`、`DEV-决策-029-断点H裁决-SEM-run的harness认领放行.md`。

### B.2 Owner 级对 Goal-chat 团队形态/执行形态的已接受表态（按效力从强到弱）

| # | 事实 | 来源 |
|---|---|---|
| B2-1 | “**单一团队界面**：八种专业职责是团队内部协作分工，不向用户展示 Agent 管理、工作流编排或八条独立回复。” | 开发交付要求与验收标准 V1.0 · `29d5a7de4eac…` · 状态 “OWNER-AUTHORIZED DEVELOPER HANDOFF” · §2 L23 |
| B2-2 | Alpha 明确不做：“八个独立运行时 Agent、用户可管理 Agent 或复杂 Agent 编排界面。” | 同上 · §4 L130 |
| B2-3 | UI 规范 “Alpha 明确不做…通用 Agent 管理界面。” | UI-交互规范 V1.0 · `c56d8ede2666…` · 状态 “OWNER-CONFIRMED UI INTERACTION SPECIFICATION — IMPLEMENTATION AUTHORIZATION NOT INCLUDED” · §11 L417 |
| B2-4 | “V0.2 Owner disposition（2026-12-21）：ACCEPTED WITH CONDITIONS。Owner 的本次 ‘go’ 接受 V0.2 设计候选”；V0.2 “G-4：继续采用 DEV-TASK-111 决定的 durable background Execution”；V0.2 §5.6 仅定义一个 “Goal-chat 专属 orchestration role key” | 实现准备设计 V0.2 · `ce2ee50fad10…` · L17、L21、L226 |
| B2-5 | “Goal-chat 1.0 Alpha 是 AI-PM 系统内部的独立领域模块，不是独立微服务。”（OWNER-CONFIRMED） | 内部模块部署边界决策补遗 V0.1 · `f1490df40c84…` · L9 |
| B2-6 | 决策登记册中与协作形态相关的条目：HCI-D02（AI 不得主动 outreach）、HCI-D03（能力请求≠授权）、HCI-D13（独立视角+共享审议）为 **User-confirmed**；GCH-36…39（八角色/职责契约/Team Lead 组织/用户不需分配 Agent）为 **AI-approved（委托设计审查权限）**，非 Owner 逐项确认 | 决策登记册 V0.3 · `13648fc2267e…` · L16–17、L27、L958–961 |
| B2-7 | Alpha 设计基线的接受状态是 “AI-APPROVED WITH CONDITIONS — DELEGATED DESIGN-REVIEW AUTHORITY”，且其一致性审查自述 “不是独立评审，不冒充独立 reviewer provenance”；条件 C-05：“当前审查不是独立评审，Owner acceptance 仍待记录” | 1.0-Alpha-设计基线 V0.1 · `bf95c0d747b3…` · L4；1.0-Alpha-跨文档一致性审查 V0.1 · `e3d5c31674ee…` · L7、L88 |

**[整理] 在固定提交下，没有找到任何一份文件记录 Owner 对以下各项的“最终接受/批准”**：(i) HCI-01 总架构 V0.3（状态仍为 Proposed；“整体 HCI-01 Owner 最终批准 \| NOT YET APPROVED”）；(ii) 决策登记册 GCH-01…53 的逐项 Owner 确认；(iii) 软件团队定义 V0.1（状态 “Proposed…待后续整合评审与 Owner 最终确认”）；(iv) 独立交互执行模型 / 持久化契约（PROPOSED）。Owner 级已接受的只有 B2-1…B2-5 所列的 Alpha 交付要求、UI 规范、实现准备设计 V0.2、部署边界，以及 B7 的 Domain Object Explorer 设计。**[未见]** 任何 Owner 决定明文批准或明文禁止“Goal-chat 运行时多成员编排”这一具体命题（UNKNOWN：该命题从未作为独立裁决项呈报 Owner；现有约束全部以“Alpha 非目标 / 第一阶段不设计”形式出现）。

### B.3 文档间冲突（实读所见）

| # | 冲突 | A 方 | B 方 | 性质 |
|---|---|---|---|---|
| X1 | **Product-scoped Goal-chat 读取关联 Project 资源的授权前提** | 开发交付要求 V1.0 §3.10 L122–123：“Product-scoped 访问要求当前 active human 是该 Product 的有效 Product Member（Owner 或 Member）…owning Team membership 本身不授予访问权”；外部系统集成边界契约 §2.3 L57 “Product 归属不授予任何关联 Project 的隐式访问权”；Alpha 设计基线 AC-12 L293–296 “Product 归属不授予隐式访问权；授权不确定时拒绝访问”；实现前架构 §13.2 L175 以 owning-Team membership 为 Product 读权限且称 Product Owner/Member “not the Product read ACL” | IV-ACCESS-001（2026-12-23，已批准）：“Product membership + Product–Project association 即构成…充分授权”“不得额外要求 Project membership”；规则 4 点名 “Product-scoped Goal-chat、domain-object resolution、list/detail、refresh comparison、worker/background processing” | **实质性未消解冲突**：IV-ACCESS-001 §5 要求把旧规则“标记为与本决定冲突并修订”，但在固定提交下 Alpha 设计基线 AC-12、外部系统边界契约 §2.3、实现前架构 §13.2 均未修订；开发交付要求 V1.0 §3.10 的 “Product Member” 口径与 IV-ACCESS-001 一致、但同文件未提及关联 Project 访问。对应修复任务 DEV-TASK-126（见 C 节） |
| X2 | **是否存在 Execution 查询端点** | Figma-前端实现准备 V0.2 §6.5 L204：“实测路由面没有独立 execution 查询端点（§7.4 GAP-API-01）” | DEV-决策-019 D19-2（2026-12-23，Owner 确认）：后端补 `GET /goal-chats/{id}/executions/{eid}` | 已由决定消解的方向性冲突（设计文档尚未回写） |
| X3 | Goal-chat↔AI-PM 交接的身份模型 | DEV-TASK-096/099/100：独立 workload identity、service-JWT、one-time opaque delegation grant | DEV-TASK-101 / 内部模块部署边界补遗：in-process，内部应用接口 | 文档已明示取代（补遗 §4），非未消解冲突 |
| X4 | 候选成果由谁形成 CUT | 早期：决策登记册 GCH-33、设计整合基线 §6.3、独立领域模型 §3.3 写 “LLM 生成 CUT 草稿” | 后期：总架构协调修订 §6、执行模型 §8.3、开发交付要求 §3.9 “只交接候选材料，AI-PM 创建 CUT” | 措辞演变；总审查报告 §7 与文档基线最终审查 §10 已作专项复核，现行以开发交付要求为准 |
| X5 | Failed Execution 的恢复路径 | 独立交互执行模型 §7 L221、持久化契约 §4.1 L127：`Failed → Running`（重试窗口内） | 实现准备设计 V0.2 §5.1 L176–181：`running → queued`（retryable failure）；“不提供 Completed/Failed/Cancelled 回到 queued 的状态边”；Failed 是否允许人工 retry 列为未决项 | 待协调（V0.2 自己把它列为未决项 10） |
| X6 | Subject 派生语义 | 决策登记册 HCI-D11 “拆分保留原 Subject 并创建派生 Subject”、总架构协调修订 “拆分是从指定消息节点派生新 Subject” | Alpha 设计基线 §2.3（2026-12-22）、UI 规范 §5.1/§16：ParentSubject = 问题/决策主题，ChildSubject = 候选解决方案方向；“不是任务拆分” | 增量澄清（同向，但语义更窄） |

### B.4 全树关键词检索（`docs/` + `result/` + `protocol/`，排除 HCI-01 设计族）

检索式：`多 ?Agent|多智能体|multi-agent|LLM Team|多成员|成员协作|agent team|并行成员|子代理|sub-?agent|multi-member|多 ?LLM|多个 LLM|多模型|模型路由|model routing|LLM 成员|LLM 团队`。实质命中：

| 命中 | 内容 | 性质 |
|---|---|---|
| `docs/设计/React前端原生交互模型与体验方向-V0.2.md` L18、L27 | “与 LLM 团队围绕 Product 目标讨论、澄清、形成可复用成果”；“**不将 Agent / LLM Team 作为用户需要管理的对象。用户面对统一的 Goal-chat 团队体验。**” | React 前端交互方向（见 F 节） |
| `result/DEV-TASK-111/实现前架构设计与源码核验记录-2026-12-21.md` L104 | “Keep Execution itself as the durable work item. Do not introduce a second generic job entity, new worker binary, broker, outbox, event bus or **multi-agent fan-out**.” | 与实现前架构设计 §14.4 L239 同义 |
| `docs/开发/任务/DEV-TASK-037-AI-协作-任务-执行-工作流-设计.md` L89 | “Multi-Agent coordination and write-conflict protocol, with external execution ownership made explicit.” | 位于某清单内（**未读上下文**，UNKNOWN 其属于非目标还是未来项） |
| `docs/开发/报告/Idevance-0.5-跨-仓库-执行-基线-2026-12-14.md` L43 | “multi-Agent execution as a core requirement;” | 0.5 执行基线的排除项 |
| `docs/开发/计划/DEV-计划-010-…` L28 | “Excluded from this plan: … multi-Agent execution as a core requirement …” | 0.5 计划明确排除 |
| `docs/认知/研究/ORCA-智能体-编排-对比-2026-12-11.md` L18、L130、L336、L370 | “不适合作为 Idevance 的核心编排/执行底座直接替换现有组件”；“**将多 Agent 并行先放在 AI-PM 的 Task 级别**：SEM 在不同 Runner/Computer 间路由多个已授权执行，不承担 Task DAG 或 Agent reasoning”；“下一步若继续推进，应先围绕 Idevance 自己的 Attempt–Workspace–Runner 生命周期做设计对照，而不是直接实现多 Agent 并发。” | **研究文档（非决定）**；其建议是把多 Agent 并行放在 Task/执行层，而不是对话内 LLM 团队 |
| `docs/治理/跨-仓库-文档-迁移-登记册.md` L19 | “PA-07 Agent Team/Runtime”部分迁移到架构基线 V1 | 迁移登记 |
| `result/DEV-TASK-115/README.md` L37 | “One unified LLM team interface; Chat + Subject Workspace; natural language first.” | 交付包索引 |

**[整理] 结论**：整个治理仓库中，“多 Agent / multi-agent”只出现在 (a) 0.5 计划与执行基线的**排除项**，(b) HCI-01 Alpha 的**非目标**，(c) ORCA **研究**文档的建议（放 Task 级），(d) React 前端方向的“不作为用户管理对象”。**没有**任何已批准决定承诺 Goal-chat 演进为运行时多成员 LLM 团队，也**没有**任何 Owner 决定把“对话内多成员协作”列为未来路线项。

---

## E. 协议注册表

### E.1 注册表治理规则（逐字）

| # | 规则 | 来源 |
|---|---|---|
| E1-1 | “任何与其他程序通信的独立运行程序，都必须在此处记录其通信契约，之后才能将该集成视为已具备实施条件。” | `protocol/README.md` · `7f9d28dd86e7…`（状态 “提议中的全仓库协议治理基线”，最后更新 2026-12-15）· L11 |
| E1-2 | 强制规则 1：“所有跨程序通信契约都必须登记在本目录中。” | 同上 · L54 |
| E1-3 | 强制规则 4：“HTTP、RPC、消息总线、Webhook、文件系统交接、进程调用、MCP/工具调用和流式接口，只要跨越独立维护或独立运行的边界，都属于通信协议。” | 同上 · L57 |
| E1-4 | 强制规则 9：“草案/TBD 协议是可见的规划记录，不代表可以基于猜测的语义进行实施。” | 同上 · L62 |
| E1-5 | “同一进程、同一仓库内部的函数调用不需要独立协议文档，除非它们被有意公开为稳定的扩展/插件边界。” | 同上 · L76 |
| E1-6 | “协议变更就是契约变更。每次变更都必须明确兼容性影响、发布顺序、消费者迁移、弃用窗口和回滚行为。” | 同上 · L80 |
| E1-7 | **协议不存在时的规则**：“如果所需协议不存在，必须先根据 `protocol/PROTOCOL-TEMPLATE.md` 添加一份草案规范，并在 `protocol/catalog/README.md` 中登记，然后才能实施集成。未知字段和行为应标记为 TBD；不得猜测线路语义，也不得依据未文档化的契约实施。” | `AGENTS.md` · `4b0eefd8860e…` · §1.3 L46 |
| E1-8 | AGENTS.md §1.3：“不得仅因两个程序都属于 Idevance，就将通信方式视为‘内部通信’。”；“任何对外可观察的契约变更，都必须在同一变更集中更新规范协议文档”；“协议出现在注册表中，不代表它已获批准或已启用。…草案/提议中/TBD 不构成实施授权。” | `AGENTS.md` · `4b0eefd8860e…` · §1.3 |

### E.2 目录现状（`protocol/catalog/README.md` · `249c50e08ebd…`）

- 状态（L3）：“初始清单；协议细节尚未正式批准”；最后更新 2026-12-26。
- L6：“某项关系被列入目录，并不能证明对应 API/事件已经存在，也不代表其契约已获批准。”
- 程序表（§1 L10–18）：KB / PC / ProjC / SEM / Runner / Requirement / AI-PM·应用；其中 AI-PM/应用 “必须先盘点当前集成路径；目标契约为 TBD”。
- 协议状态含义（§5 L87–93）：清单位置 / 草稿 / 提议中 / 已批准 / 已启用 / 已弃用 / 已退役；**“草稿（Draft）：正在编写协议结构；不得据此假设可以实施。”**

### E.3 与 Goal-chat 相关的协议 ID / 版本 / 状态

| 关注边界 | 协议 ID | 版本 | 状态 | 证据 |
|---|---|---|---|---|
| **(a) ai-pm 调用外部 LLM provider** | **无** | — | **不存在** | 在 `protocol/` 全树检索 `LLM\|openai\|模型供应商\|model provider\|ai-pm-worker`：命中仅为 CUT-PROTOCOL-BASELINE-V1 的 LLM 职责表（L26）、CANDIDATE-INTAKE 的 “AI-PM/LLM 创建 CUT 草案” 措辞、RUNNER-INSTALL 的 harness LLM 上下文说明；**没有任何 LLM provider 调用契约**。目录 §2 详细协议记录表（L22–45）与 §3 未来位置预留（L62–67）均无此项 |
| **(b) Goal-chat HTTP API（前端消费）** | `IVP-AI-PM-HTTP-001` | 无语义版本号 | “Existing implementation inventory / full route-level extraction pending” | `protocol/IVP-AI-PM-HTTP-001.md` · `b5f81bb2c6d6…` · L3。§2 “Known API surface”（L20–31）只列 10 个 API family（events / projects / tasks / retrieval / documents / project goal / proposals / discovery / task-runs / delivery），**无 goal-chat 路由**；L33 “This is a partial route inventory…not a complete OpenAPI contract”；§5 列出标记 Approved 前的 6 项待办；§7 只增量登记 DEV-TASK-140 的 Product 面。DEV-决策-019 D19-2 写 “路由面登记 IVP-AI-PM-HTTP-001 随迁”——固定提交下**尚未登记** |
| **(c) ai-pm ↔ ai-pm-worker** | **无** | — | **不存在** | 目录无条目；全树检索 `ai-pm-worker` 无协议命中。属同仓库不同进程（见 D 节执行边界对进程内调用的表述） |
| **(d) 事件 / 流 / webhook** | **无通用协议** | — | **不存在** | 目录无 event/stream/webhook 总括条目；回调仅作为 CUT 线路协议的一部分（IVP-AI-PM-PC-CUT-001 / PROJC-CUT-001）；Runner 数据通道为 HTTP 长轮询。AUTHORING STANDARD §4 对 “流式传输” 的最低要求见 E4-4 |
| MCP（Harness ↔ ai-pm 内嵌 `/mcp`） | `IVP-AI-PM-MCP-001` | `0.2.1` | “草稿（Draft）——未经评审、未经批准、不构成任何实现授权” | `protocol/IVP-AI-PM-MCP-001.md` · `ae8d2988172f…` · L3–4；传输 “MCP Streamable HTTP（无状态 JSON 模式）…`/mcp`”（L9）；与 IVP-MCP-AGENT-001 分工（L27）；与 IVP-AI-PM-HTTP-001 分工（L28）。目录 L29 写 “草稿 V0.2…0.2.0 additive 26→27”（版本号与文件 0.2.1 略有出入） |
| MCP（独立网关） | `IVP-MCP-AGENT-001` | V1 | 提议中；网关暂停 | 目录 L43：“负责人 2026-12-19 决定 1.0 alpha 不实施独立网关、Harness 采用 ai-pm 内嵌 `/mcp`” |
| CUT 行为基线 | `CUT-PROTOCOL-BASELINE-V1` | V1 | “Proposed — Owner-confirmed design baseline; wire-level details remain TBD” | `protocol/CUT-PROTOCOL-BASELINE-V1.md` · `8ad09c7ef544…` · L4 |
| CUT 线路（PC） | `IVP-AI-PM-PC-CUT-001` | 0.1.1 | 已批准（2026-12-23）；Active 待实现+双边验证 | 目录 L24 · `d3c1ea4161c2…` |
| CUT 线路（ProjC） | `IVP-AI-PM-PROJC-CUT-001` | 0.1.0 | 已批准（2026-12-25）；批准≠实现授权 | 目录 L25 · `252b744e7b98…` |
| Goal-chat → AI-PM 候选材料交接 | `IVP-AI-PM-CANDIDATE-INTAKE-001` | `0.2.7` | “Draft 0.2.7 — minimum persistence aggregate and idempotency semantics designed; not activated, not implementation-ready” | `protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md` · `c114f2a4eb5f…` · L3–4；L12 “规范机器可读模式：TBD；本版本只定义最小交互语义，不可直接生成客户端”。**版本漂移**：`protocol/README.md` L16 写 “Draft 0.2.4”，`catalog/README.md` L28 写 “Draft 0.2.2”，文件本身为 0.2.7 |
| 未来 KB/PC/ProjC 服务 | `IVP-KB-SERVICE-001` / `IVP-PC-SERVICE-001` / `IVP-PROJC-SERVICE-001` | — | 仅预留未来位置 | 目录 §3 L60–69：“三个认知服务本体与任何服务端点均尚未实现” |

### E.4 新协议草案必须满足的要求与登记方式

- **E4-1 必需元数据**（`protocol/PROTOCOL-AUTHORING-STANDARD.md` · `55601c527ca6…` · §2 L17–28）：稳定协议 ID；名称与用途；状态（Draft/Proposed/Approved/Active/Deprecated/Retired）；契约版本与生效日期；提供方与消费方负责人；参与的仓库/程序/进程/部署边界；传输方式与协议绑定；机器可读模式位置；兼容性策略与变更历史；相关决策/需求/任务/一致性测试。L30：“没有明确责任负责人或状态的文档，**不得**被视为已批准契约。”
- **E4-2 必需行为内容**（§3 L32–181）：3.1 交互模型；3.2 传输与连接；3.3 数据模型与线路格式（L73 “不得使用‘对象’‘数字’或‘字符串’等含糊类型，却不说明允许的数据结构和语义”）；3.4 身份、权威性与租户（L88 “协议不得暗示仅凭对象 ID 就能获得访问或修改该对象的权限”）；3.5 关联与可观测性；3.6 错误与拒绝语义（L114 “调用方**不得**仅凭通用 5xx 或超时推断重试是否安全。协议必须定义如何判断操作是否已经提交”）；3.7 超时、重试、幂等性与去重（L130 “除非存在精确的端到端保证及证据，否则绝不得声称实现了恰好一次投递”）；3.8 顺序与生命周期；3.9 版本与兼容性；3.10 安全、隐私与资源控制（L56 “绝不得在协议文档中提交密钥、生产令牌、私钥或有效凭据”）；3.11 示例与一致性（L171 “每个已启用协议都**必须**包含…”）。
- **E4-3 各传输最低要求**（§4 L183–211）：HTTP/REST（方法/路径/头/参数/体模式/状态码/分页/条件请求/速率限制/幂等性）；事件/消息总线（主题、封装、生产方、消费组、排序键、投递保证、重试、死信、重放、保留、模式演进）；Webhook；MCP/工具接口（服务器身份、工具名、精确 I/O 模式、主体传播、副作用、错误、超时、取消）；CLI/进程/文件交接。
- **E4-4 流式传输最低要求**（L209–211，逐字）：“记录分帧方式、消息类型、心跳、背压、重连/恢复游标、终止标记、部分结果行为和取消。”
- **E4-5 模板章节**（`protocol/PROTOCOL-TEMPLATE.md` · `e078b9a377da…`）：1 目的与边界 / 2 参与方与信任边界 / 3 交互生命周期 / 4 传输方式与端点 / 5 线路契约 / 6 身份权威性与权限 / 7 错误与拒绝行为 / 8 截止时间重试与幂等性 / 9 顺序与状态机 / 10 版本与兼容性 / 11 可观测性与运维 / 12 一致性与测试 / 13 发布与迁移 / 14 未决问题与决策 / 15 变更历史。
- **E4-6 实施条件定义**（AUTHORING STANDARD §7 L237–247，逐字）：“新的跨程序集成只有在满足以下条件后，才具备实施条件：已指定协议负责人和消费者。已定义请求/响应/事件模式。已定义身份和对象权威性。已在适用情况下定义错误、超时、重试和幂等行为。已定义版本和兼容性策略。已定义一致性示例/测试。已记录必要审批和实施授权。如果任何必需项仍未知，应标记为 TBD，并保持协议处于草稿/提议状态。不得用假设填补缺口。”
- **E4-7 变更流程**（§5 L215–221）：“实现 PR 必须引用协议 ID 和精确协议版本。”“如果实现与规范不一致，应记录差异；不得悄悄将代码视为新的已批准协议。”
- **E4-8 如何在目录登记**（`protocol/catalog/README.md` §4 L73–81，逐字）：“当存在多个独立版本管理的交互时，不要创建宽泛的总括协议。每个通信边界和生命周期都应分配一个稳定的协议 ID。”“发现任何新边界时：1. 确认提供方、消费者、负责人以及仓库/进程边界；2. 分配协议 ID 之前，先检查当前代码和现有模式；3. 使用协议模板创建中心详细规范；4. 链接由提供方负责的机器可读模式和一致性测试；5. 明确标记未知事项，在审查完成之前保留草稿/清单状态。” 并在 `protocol/README.md` “详细协议记录”列表与 `catalog/README.md` §2 表各加一行。

**[整理] 对 DEV-TASK-168 的协议含义（仅陈述事实，不作设计）**：(a) ai-pm 调用外部 LLM provider 目前**无注册协议**——按 E1-7，任何新的对外可观察集成（如新增 provider、改变调用语义）须先立草案；而既有的 “Team LLM catalog 严格解析路径” 只是设计文档引用的实现事实（A6-44），不是协议记录。(b) Goal-chat 的 HTTP 路由面（含 DEV-决策-019 D19-2 批准补齐的 `GET /goal-chats/{id}/executions/{eid}`）尚未登记进 IVP-AI-PM-HTTP-001。(c) 若多成员协作引入 Execution 内多步骤的对外可观察进度/流式接口，AUTHORING STANDARD §4 “流式传输” 与 E1-3 规则 4 适用，且设计族内已把 “流式输出的临时 UI 状态…留待后续设计”（A6-22）；Figma 前端实现准备 V0.2 §6.4 记录的现行边界是 “继续采用轮询，不引入 SSE/WebSocket（边界；TB-14）”（A10-13）。(d) 进程内（同一 ai-pm 进程内 Goal-chat 模块 ↔ `pm-ai` adapter）的函数调用按 E1-5 不需独立协议；`ai-pm-worker` 是另一进程，但其与 ai-pm 的交互目前通过共享 PostgreSQL 的 Execution 行（A6-23、A6-36），目录无对应记录。

---

## D. 治理基线

### D.1 `docs/治理/技术-决策-基线-登记册.md`（`fc7bd5922d8a…`）— 全部 TB 条目

- 状态（L3）：“已批准（Approved）— Owner 批准于 2026-12-21（批准基线 `main@943a3f34`）”；L7：“本登记册是**索引与义务声明层**，不创设新权威。”
- 使用方法（§2 L17–21）：“先查册再动手”“跨程序通信仍先查 `protocol/`”“例外必须显式登记”。
- 条目效力（§6 L153）：“来源 Approved/已采纳/已合并 → 条目可标「已生效」；来源 Draft/Proposed → 条目标「方向已定、待批准」，仅作提醒，不构成实施授权。”
- §4 例外登记：“当前无全局豁免。”其他条目例外 “需 Owner 明确批准并在本册补登一行”。

| ID | 一句话强制规则（摘要） | 权威来源（登记册所记） | 状态/现状 |
|---|---|---|---|
| TB-001 | 服务间/SDK 出站 HTTP 统一使用共享传输 `idevance_http_client`；“不得自建 `reqwest::Client`，不得为个别端点或载荷类型绕过共享传输；缺失能力先补共享传输，再消费” | infra ADR-009（**Proposed**，2026-12-17）；HTTP-01-OWNER-ACCEPTANCE（Owner 已接受设计 v0.2） | “infra 内 Rust SDK = 已强制。ai-pm 已切换文件 SDK 至共享传输（TB-009）。sem / artifact / runner 的推广未强制” |
| TB-002 | 服务间认证：Bootstrap Token → Service JWT + 受众授权；接收侧校验签名、有效期与精确 aud | infra SJA-01/02/03 + grant 控制面 + 审计与设计基线 | infra 侧已实现；跨仓库适用性随集成任务核定 |
| TB-003 | infra 系服务标准基线 8 项必需组件 + 统一环境变量 + CI 三闸门 | infra ADR-002（**已采纳** 2026-06-25） | 已采纳 |
| TB-004 | 服务启动接入：平台定义身份/授权接线；AI-PM/请求方不得传入内部身份或 grant 配置 | infra `docs/bootstrap-deploy.md` | 事实基线 |
| TB-005 | 服务发现：Consul 自注册 | infra `docs/deploy-topologies.md` + ADR-002 | “10.1.1.20 alpha 单机拓扑…是否沿用 Consul 自注册未核验（UNKNOWN）” |
| TB-006 | 跨程序通信协议优先：实施前先查 `protocol/`；协议不存在先补草案并登记目录 | AGENTS.md「跨仓库协议优先」+ `protocol/` | 治理规则，已生效；“目录收录≠批准≠启用” |
| TB-007 | 执行边界：Runner 只启动监督，任务经 idevance-mcp（现阶段 = ai-pm 内嵌 `/mcp`） | AGENTS.md §2 + 执行边界文档 | Owner 已确认基线 |
| TB-008 | 品牌：一律 idevance | infra #93/#94/#95 | 已合并 |
| TB-009 | ai-pm 文件服务访问统一走 `idevance_file_sdk` | ai-pm PR #80（`82529535`） | “来源为会话记录…登记后需现场复核 SHA” |
| TB-010 | 运维面/服务令牌：平台标准令牌 + roles→scope 映射 | dev-ai-om `28587aab` | 协议已定案；两端实现与一致性测试未建立 |
| TB-011 | 认知服务文件系统集成遵循 RoomKit FS V1 V0.5 | RoomKit 集成契约候选 V0.5（Owner 已接受 2026-12-18） | **实现未授权** |
| TB-012 | 部署走既定管道与批准镜像源；不得从 Docker Hub 等未批准源拉取 | 登记记录 + ai-pm `infrastructure/alpha-single-node@ea7fadd4` | 部分为会话记录，需现场复核 |
| TB-013 | `cpk_` 平台 API 密钥仅允许出现在 Harness 的 MCP 配置；Runner 配置不得出现 | alpha 部署登记（2026-12-20，Owner 部署裁决记录） | 生效 |
| TB-014 | 事件发布：跨服务事件经 RabbitMQ；有状态变更+事件路径向事务性 outbox 方向收敛 | 故障闭环登记（2026-12-20）；`protocol/SEM-D1-ADR-001`（**提议中**） | “规则（原则级，方法未完整设计）”；“**统一事件契约/命名/投递语义尚无已批准规范**” |
| TB-015 | 前端列表-详情分离：富详情（自成表格/多列、自带分页、自带记录级操作集、需独立刷新滚动）必须提供可独立寻址的详情路由（可深链、可分享、刷新/直开可直达），不得以列表行内展开承载；详情路由只携带稳定 ID | Owner 裁决（2026-12-21） | 适用 “Idevance 全部前端仓库” |
| TB-016 | 开始设计或实现前必须先查共享能力目录；存在可用且覆盖的条目必须复用；确需新建须在交付说明写明所查条目与新建理由 | DEV-决策-015 D15-7（Owner 2026-12-23 “按照你推荐”） | 规则已批准；目录已建首批 15 条正式条目（2026-12-23，DEV-TASK-129） |

**适用性标注（按任务要求四类）**：

- **(i) Rust 后端发起 LLM provider 调用**：
  - **TB-001** 规则文本适用（“执行出站 HTTP 调用的 Rust SDK 与服务集成，必须使用共享传输”）；但登记册只记载 ai-pm 的**文件 SDK** 已切换，对 `pm-ai` 的 OpenAI-compatible adapter（A6-32 所引 `crates/pm-ai/src/conversation_model.rs`、`openai_adapter.rs`）是否已走共享传输 **[未见] 记载（UNKNOWN）**。执行要点：“凭据获取/刷新/受众语义由凭据提供方负责，传输层不得合并多种凭据体系；认证失败后的恢复重试必须走集中定义的策略”。
  - **TB-006** 适用：若新增 provider 边界或改变对外可观察调用语义，须先查/补协议（见 E 节：LLM provider 协议不存在）。
  - **TB-002** 仅当 provider 是平台内 Service JWT 受众的服务时适用；对公网 LLM 厂商 API key 的管理登记册**无条目**。执行持久化契约另有 “供应商密钥、访问令牌和内部凭据不得进入 Manifest”（A6-21）。
  - **TB-008**（命名）适用；TB-013 仅针对 `cpk_`。
- **(ii) 跨进程 / 跨仓库通信**：**TB-006**（协议优先）、**TB-001**、**TB-002**、**TB-004**、**TB-005**、**TB-010**、**TB-014**（事件；方法未设计，不得据未批准 ADR 实施线路行为）。
- **(iii) 前端富详情 / 深链**：**TB-015**（全文见上表；判定方法 L117：“问一句「同事拿到 URL 能否直接到达该详情并理解上下文」——不能即违反本条。”）。
- **(iv) TB-016 及目录不可用时的过渡规则**（L130，逐字）：“实施过渡执行依据：① 本册 §3 全部条目；② `protocol/catalog/README.md`；③ 提供方仓库的根 `AGENTS.md` 与 SDK 目录（如 infra `sdk/rust/`）；④ deploy 仓库 `scenarios/single-node-all-in-one` 的 compose 服务清单；⑤ ~~设计输入候选 §7 的首批条目清单（DRAFT，仅作线索，逐条以来源为准）~~ **已升级为正式共享能力目录（platform 锚仓库 `objects/` 15 条 + `INDEX.md` 共享能力分区）**。「交付说明写明复用决策」的要求自本条登记起生效；命中「已指定未落地」（designated）条目时的默认动作已由 DEV-决策-018 D18-4 裁决：提交澄清/申请后续 Task 并阻断本任务受影响部分，等待不得自动转为自行实现，临时替代仅凭澄清结论中明确给出的回退方案执行并在交付说明登记。” 目录位置：“platform 锚仓库本地路径 `D:\idevance\pc-platform`、`main@5c62337`（GitHub 远端 `Idevance/pc-platform` 待 Owner 建立后补推）”；“PC/ProjC 服务本体仍未落地…`/mcp` 与 Domain Context 尚未接通 PC/ProjC 源，SC-03 读取路径…属后续读取契约/实现任务。”
- **与 Goal-chat 直接相关的其它 TB 引用**：Domain-Context 契约 L55 引用 TB-006（A9-4）；Figma 前端实现准备 V0.2 §6.4 引用 TB-014 作为“不引入 SSE/WebSocket”的依据（A10-13）；执行边界 2026-12-24 附记引用 TB-013。

### D.2 `docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md`（`abf4eb372123…`）

- 状态（L3–4）：“负责人已确认的架构基线”，确认日期 2026-12-09；范围（L6）：“外部执行与 Task 交付路径”。
- 职责链（L11–30）：AI-PM（创建 Task 并提供执行上下文）→ SEM → Runner（启动并监督选定 Harness）→ Harness（使用 MCP 获取 Task/上下文并提交结果）→ MCP（提供边界并依 AI-PM Delivery 契约决定是否接受）→ AI-PM Delivery/Task/Review。
- 职责表（L34–40）：AI-PM 拥有 “Task 身份及业务生命周期；Delivery 记录；评审与人工验收”；Runner “启动、监督并报告 Harness 进程生命周期”，不拥有 “Task 业务状态、Delivery 接受决定或产品评审”；Harness “在 MCP 契约之外直接修改权威 AI-PM Task/Delivery 状态” 为不拥有项。
- L42：“MCP 不只是被动传输层：它是接受 Harness 结果提交的业务接口决策边界。”
- 2026-12-15 重申七条强制规则（L107–113）：仅 TaskId 引导启动；MCP 是 Task 访问路径；“启动后 Runner 退出业务工作流：Runner 不获取 Task 详情、不解释 Task 内容、不构造提示词、不规划或推理、**不编排工具**、不作出业务重试决定…”；不得暗中中继 Prompt；OpenCode 是首个 Harness 目标；协议字段必须明确；“`taskId` 是选择器，不是授权”。
- 2026-12-19 `/mcp` 所指（L125–128）：“1.0 alpha 的 Harness 采用 ai-pm 内嵌的 `/mcp` 接口获取 Task 与提交结果”；“1.0 alpha 不实施独立 MCP 网关”。
- 2026-12-24 两段附记（L132–154）：Runner 增加机器准备面（一次性安装）；“Runner 不得注入提示词”条款收窄为“不得注入业务 Task 提示词/业务内容”；引导会话“不得成为业务执行循环入口”。
- **与 ai-pm 进程内 LLM 编排的关系**：该文档**[未见]** 任何关于 Goal-chat 或 ai-pm 进程内 LLM 调用/编排的表述；其规范对象是 Task 的外部执行链。可引用的关系性表述只有：(a) AGENTS.md §2 L63、L66：“AI-PM 是项目管理、协作协调和工作编排平台，**不是替代性编码智能体，也不是执行 Harness**。”“专业工程执行通过已批准的 Runner/MCP 集成委派给成熟的外部智能体工具。”（b) 架构基线 V1 §6 L108（见 D.5）。(c) HCI-01 设计族自身把 “Agent Runtime、多 Agent 通信协议或角色独立进程” 列为本阶段不设计项（A4-8），并把 Goal-chat 定位为讨论空间、不创建 Task（A8-5）。**[未见]** 任何文档明文规定“Goal-chat 的 LLM 调用是否/如何受执行边界约束”（UNKNOWN）。

### D.3 角色目录与运行模型：Agent Role / Agent Instance / LLM member

| # | 事实 | 来源 |
|---|---|---|
| D3-1 | “Role 描述工作责任，不是固定组织岗位，也不等于独立运行时 Agent。” 规范角色 9 个：AI Project Manager、AI Planner、Requirement Analyst、Solution Architect、Task Coordinator、Implementer、Validator、Reviewer、Risk Manager | `docs/开发/智能体/角色-目录.md` · `4ba24dbfb1b2…` · L3–15 |
| D3-2 | 共享规则 4：“Implementer 是外部专业执行角色，不是 AI-PM 内部自研编码 Agent。” 规则 6：“Role 可组合或拆分给不同 Instance；按能力、上下文、权限、风险和资源分配，不按固定人头决定。” | 同上 · L21、L23 |
| D3-3 | 独立角色文件仅 `AI-项目-经理.md`、`AI-规划器.md`；“其他 Role 的职责先由 README.md 统一定义；当实际任务需要更细的契约时再拆分独立文件” | `docs/开发/智能体/角色/README.md` · `e2178fdeb6f3…` · L3–6 |
| D3-4 | “Role is a responsibility contract; Instance is an external execution tool/session; Assignment binds an instance to a bounded Task. One instance may perform multiple Roles; one Role may be fulfilled by multiple instances.” “Type describes work contract, not internal Agent species.” | `docs/开发/运行-模型.md` · `7f71e4636b42…` · §5 L37、§4 L34 |
| D3-5 | 运行模型状态：“Active for project-management practice; runtime automation is not implied.”；“This is not a claim that runtime orchestration is implemented.” | 同上 · L3、L43 |

**[整理]** 治理层的三分法是 **Agent Role（职责契约）/ Agent Instance（外部执行工具或会话，即 Harness）/ Assignment（实例与有界 Task 的绑定）**；**没有 “LLM member” 这一概念**（`rg -i "LLM member|LLM 成员|模型成员"` 在 `docs/` 与 `result/` **[未见]** 命中）。Goal-chat 的八个软件团队角色（Team Lead、Product Manager、Business Analyst、UX Designer、UI / Visual Designer、Software Architect、Technical Lead、QA Engineer）**不在**规范角色目录的 9 个 Role 之内；二者的复用/映射在 `软件团队定义 V0.1` §7 L453 被列为“后续待处理”，固定提交下 **[未见]** 任何映射文档（UNKNOWN）。`docs/开发/智能体/README.md`（`e5d0b4d46c65…`）L5：“Role 是职责契约，不意味着要实现独立 Agent、微服务、模型或 Harness。Agent Instance 是实际外部工具/会话。Assignment 将 Role、Task、Instance、授权和执行窗口绑定。同一 Instance 可承担多个 Role；同一 Role 可由多个 Instance 承担。”（仅读了该文件前 12 行）

### D.4 `docs/认知/KB.md` / `产品-认知.md` / `项目-认知.md`

三份索引对 `goal.?chat|HCI-01|multi-agent|多 Agent|LLM team|provider|供应商|模型路由|model routing` 的检索结果：**均未提及 Goal-chat、HCI-01、多 Agent、LLM 团队或模型/provider 路由**。唯一的 “LLM” 出现在 CUT 分发语义（KB.md L235、产品-认知.md L133、项目-认知.md L127：“AI-PM 将每个经用户确认的 CUT 分发给 KB/PC/ProjC；AI-PM 和 LLM 不预先判断…”）与 KB.md 的 llm_wiki 历史段（L27–37）。三份文件均带 “独立重写优先原则（2026-12-16）” 声明：对 congition 的新实现，约束力架构是 `KB-PC-PROJC-独立-重构-架构-基线-V1.md`。
- blob：KB.md `bd1975e8b271…`；产品-认知.md `062054fea6bd…`；项目-认知.md `c6965d9b48b4…`。
- **与授权相关的旁证**：产品-认知.md L101 “Product 成员身份仍有助于表达产品责任和生命周期语义，但它不是读取 ACL，也不是 PC 日常审批的关口。”——与 IV-ACCESS-001 的 “Product membership…充分授权” 是两套并存的口径（见 Z 节 X1）。

### D.5 架构基线 V1 与上下文能力映射

| # | 事实 | 来源 |
|---|---|---|
| D5-1 | 状态：“汇总迁移基线；来源决策保留其原始批准状态”（2026-12-16） | `docs/架构/Idevance-AI-PM-产品-与-系统-架构-基线-V1.md` · `2b21c73d7f45…` · L3–4 |
| D5-2 | **Goal-chat 的位置**：全文检索 `goal.?chat|HCI-01` **[未见]** 命中——架构基线 V1 尚未纳入 Goal-chat | 同上 |
| D5-3 | “PA-07 基线确立一个逻辑上的 Project AI-PM 作为项目工作的协调者。按需调用专业 Agent 能力；它们不会创建第二套平台 Task/Run 生命周期，也不会取得 Project 的独立权威。” | 同上 · §6 L108 |
| D5-4 | “Orchestrator 执行已记录的依赖和准入门禁；它不会臆造业务意图，也不会批准正式业务变更。” | 同上 · §6 L115 |
| D5-5 | 来源文档含 `PA-07-agent-team-and-execution-runtime-v1.0.md`（PA-07 运行时基线补充，2026-11-21：“概述 AI-PM / 专业 Agent / Runner / Harness 的逻辑分离”）——仅概述，详细章节仍待审查 | 同上 · §1 L20–21；§9 L152 |
| D5-6 | “Agent 执行始终绑定到明确授权的 Project 上下文。人类协作可见性遵循当前 Team/Tenant 访问基线，不能从 Product 成员身份推断。” | 同上 · §3 L53 |
| D5-7 | 权限：“有效权限是适用 Team、Project 和 Action 策略的交集；任何明确拒绝均优先。”“AI Agent 不得批准自己的 Proposal，也不得将自己的草稿转为正式批准/发布对象。” | 同上 · §4 L82、L85 |
| D5-8 | Task 权威：“AI-PM 拥有 Task 身份、Task/业务生命周期、正式审批、交付验收和业务完成状态。” | 同上 · §7 L123 |
| D5-9 | CUT 生命周期（§14 L161–197）：“AI-PM 根据对话、Task 执行/完成/验收、人类干预、工程发现和重要技术/环境变化创建并维护 CUT 候选。LLM 协助拟定和审查候选内容…每个 CUT 都必须由用户单独确认”；已确认 CUT 冻结不可变、一次性；AI-PM 拥有 CUT 身份/内容/确认记录/冻结载荷/分派跟踪，“不拥有 KB、PC 或 ProjC 事实的真实性或维护权”；每服务状态 `reserved`→`submitted`→`accepted`/`discarded`/`failed`；“不存在全局 CUT 接受状态、`processing` 状态、部分接受结果、跨服务事务或回滚” | 同上 · L167–179 |
| D5-10 | Task 创建权威：“消费 CUT 时，认知服务可以针对独立问题向 AI-PM 请求创建 Task…AI-PM 仍是 Task 身份和生命周期的权威来源。”（幂等键 `source + source_request_id`） | 同上 · §14.4 L191–193 |
| D5-11 | **Agent identity / principal kinds**：架构基线 V1、角色目录、执行边界文档中 **[未见]** principal 种类的集中定义（`rg -i "principal.{0,12}kind|HumanActor|主体种类"` 无命中）。唯一的 principal kind 证据出现在 HCI-01 Alpha 设计文档对 ai-pm 源码的引用：“`auth_mode ∈ {interactive, off}` 和 DB-verified `core.principal.kind='human'`”（1.0-Alpha-设计基线 §13 L451）；“Goal-chat must not promote a machine caller to TrustedHuman”（实现前架构 §13.2 L178） | 见右列 |
| D5-12 | 上下文能力映射：状态 “Read-only source inspection；architecture mapping proposal；待 Owner 讨论”（2026-12-20）；**[未见]** Goal-chat 字样；L223：“不能据此推定已经存在覆盖所有模型与工具调用的通用 Execution Group / Graph。需要进一步盘点 worker、tool invocation、retry、resume、parallel orchestration 和 run/result identity” | `docs/架构/HCI-01-AI-PM-上下文能力映射与差距分析-V0.1.md` · `f56b546aa86e…` · L4、L223 |

---

## F. 前端方向

### F.1 React 目标如何建模 Goal-chat（均为设计候选，未经独立评审与 Owner 接受）

**F.1.1 `result/DEV-TASK-165/AI-INTERACTION-RUNTIME-DESIGN-V0.1.md` · `feb45f6bdeb…`**
- 状态（L4–7）：“DESIGN CANDIDATE / INTERNAL COORDINATOR DRAFT”；“Independent review: NOT RUN”；“Owner acceptance: PENDING”；2026-12-26。
- 定位（L11）：“The AI Interaction Runtime is a frontend application capability, not an AI model host and not a tool execution engine.” 不拥有（L21–26）：“model/provider execution; tool authorization or tool execution; formal Goal/Subject/Output/Task state; identity, permissions, approvals or audit truth; an invented streaming transport.”
- **后端事实与传输闸（L30–40）**：在 `Idevance/ai-pm master@0c4157df`：“Goal-chat has a distinct REST domain and exact OwnerScope checks.”“Message history is read by Subject with an after_sequence cursor.”“User message submission is idempotent: first submission returns 201; same-key replay returns 200…”“Submission returns message + execution reference.”“**Goal-chat router does not expose a generation SSE/WebSocket subscription route.**”“AI-PM has GET /v1/pm/events/stream for an audit event stream; this is not a Goal-chat generation stream and must not be repurposed.”“GoalChat lifecycle cancel is not cancellation of one model generation.” 结论（L40）：“Therefore V1 runtime must not display token streaming, tool execution progress, or a per-generation Cancel action until a corresponding backend contract is verified.”
- **消息 / 生成生命周期**（§3–§4）：`RuntimePhase = idle | submitting | accepted | awaiting-execution-read | completed | failed | unknown`；区分 Server facts / Client facts / Unknown facts（“never infer completion”）；提交状态机 9 步（幂等键、201/200/conflict/超时同键重试）；排序按后端 sequence；“Execution keeps the original SourceSubjectId/context even if the user switches Subject after submission.”（L97）
- **刷新与重连**（§4.3 L99–108）：“do not poll an invented endpoint”；“When the backend later defines a stream, it must specify event identity, sequence, ordering, replay cursor, retention, heartbeat, authorization, reconnect, duplicate delivery and snapshot reconciliation before the UI adopts it.”
- **工具调用生命周期**（§5 L110–118）：“The frontend is a **viewer of server-owned tool activity**, not the tool dispatcher.”“The UI may show tool name, status, summary and result only when those fields are provided by the server.”“If a future browser-originated tool/action is required, it needs a separate approved API/protocol, authorization gate, idempotency semantics and audit behavior.”
- **结构化结果**（§6 L120–144）：Envelope “stored in message metadata under envelope; it is message-scoped, not thread-scoped”；八类：informational / recommendation / proposal / question / decision / artifact / action-request / execution-result；“Envelope is display metadata, not a command protocol or permission grant.”
- **Human Gate**（§7 L146–156）：“A rendered proposal/decision/action-request card does not grant permission.”“AI cannot approve its own protected proposal.”
- **并发**（§8 L158–165）：“Multiple tool/execution items, when supported by the server, appear as separate activity records; do not serialize unrelated server operations into one fake progress bar.”
- **取消**（§9 L167–175）：“No per-generation cancellation control is approved by current backend evidence.”“Add a generation-cancel UI only after the backend defines operation identity, cancellation authorization, race behavior and terminal result.”
- **上线前必须补齐的后端/API（§11 L192–200）**：1. Execution read endpoint；2. “Polling or event subscription contract for Goal-chat generation/execution updates”；3. “Per-generation cancellation semantics distinct from GoalChat lifecycle cancel”；4. message/Execution correlation、sequence、late-event reconciliation；5. “Tool activity event schema and provenance”；6. Envelope schema/fixtures；7. “Clarify whether user messages can be appended while another generation is active and how concurrent generation order is represented.” L202：“Until these exist, React may build the shell, history/REST UI and honest disconnected states, but must not simulate real-time model output.”

**F.1.2 `result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md` · `5662ed4d4e96…`**
- 状态同上（L4、L7）。
- L18：“Product-centric shell, feature-owned workspaces… The four accepted areas remain Goal-chat, Harness Inbox, Execution and Resources… No global persistent Chat rail. Goal-chat itself owns the HCI-01 Conversation + Subject Workspace two-region layout after Root Subject confirmation.”
- L21：“LLM interaction is a transport-neutral runtime. The UI consumes normalized message/execution/envelope projections, not a vendor SDK internal message model. No AI SDK or streaming claim is justified until the backend provides a verified Goal-chat transport contract.”
- §3.3 L87：“Goal-chat starts Conversation-only. After Root Subject confirmation, Goal Header + Conversation + Subject Workspace appear. Workspace tabs are Overview / Domain Context / Outputs. Subject navigation is lightweight and on demand; it is not a permanent third column.”
- §3.4 L95：Goal-chat feature 拥有 “GoalChat, MainConversation, Subject context, messages, Outputs, runtime presentation”；不拥有 “Old ai_conversations semantics, independent per-Subject Conversations, formal PC/KB/ProjC authority”。
- §3.5 L105–108：服务端事实由后端拥有（TanStack Query cache）；“Goal-chat interaction runtime | One Goal-chat session | Explicit reducer/event journal scoped to that session”。
- §6 L135–137：重复上述传输闸与八类 Envelope。
- §8 L151–159：首个垂直切片建议为 “Harness Inbox read-only Human Attention”，**不是 Goal-chat**（理由含 “without inventing the missing Goal-chat streaming protocol”）。
- §9 开放闸 A-01…A-06（L163–170）：A-01 “Goal-chat execution read/recovery contract after message submit”；A-02 “Per-generation cancel semantics”；A-04 “HTTP contract canonicalization…Complete IVP-AI-PM-HTTP-001 route/schema inventory or backend-owned OpenAPI”。

**F.1.3 `result/DEV-TASK-165/README.md` · `0617dc04344f…`**
- L3：“In Progress / Authorized — source audit and architecture design only”；L8：“This archive is **not** an accepted architecture”。
- 关键发现 1（L50）：“Goal-chat message submission returns a Message and Execution reference, but the current Goal-chat router has no generation SSE/WebSocket subscription route… Per-generation cancel is not established; GoalChat lifecycle cancel is not generation cancel.”
- 源基线（L14–22）：`Idevance/frontend` main 为 README-only，App Shell 在 Draft PR #7；`Idevance/ai-pm-frontend` main@`0d314bfb`（Vue）；`Idevance/ai-pm` master@`0c4157df`；`Idevance/pc-platform` main@`5c62337`。
- 待办（L66–70）：独立架构评审、BLOCKER/MAJOR 整改、DEV-TASK-166 独立 UX 评审、Owner 接受均未勾选。

**F.1.4 `result/DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-BRIEF-V0.1.md` · `a489fae3577d…`**
- 结构（供 G 节参照）：§1 目的 / §2 精确候选 blob 表 / §3 必读来源 11 项 / §4 评审问题 A–F 六组 / §5 发现格式（ID R-01…；severity BLOCKER/MAJOR/MINOR/NOTE；executive verdict PASS / PASS WITH CONDITIONS / NEEDS REVISION / FAIL）/ §6 验收闸。状态 “NOT DISPATCHED / NOT RUN”。

### F.2 Product-centric 四区 IA 与 Goal-chat 的位置

| # | 事实 | 来源 |
|---|---|---|
| F2-1 | D20-2：“Product 工作区以四区（Goal-chat / Harness Inbox / Execution / Resources）为主导航，Product Overview 为 Product 默认工作区入口” | DEV-决策-020 · `a39c10869a42…` · L13 |
| F2-2 | 状态：“已接受（Owner 2026-12-25「go」…D20-1）——Product-centric 前端 IA 设计基线；设计接受 ≠ 实现授权” | `docs/设计/Product-centric前端信息架构-设计候选-V0.2.md` · `23bbce150cb7…` · L5 |
| F2-3 | “**Goal-chat** — 人与 LLM 围绕 Product 目标和工作进行讨论、分析与决策。” | 同上 · L30 |
| F2-4 | “Goal-chat 的独立领域模型、Subject、Output、完成/取消与 Candidate Handoff 边界保持不变；本候选只调整入口和默认上下文。” | 同上 · L52 |
| F2-5 | §4.1 Goal-chat：Product 区内 “Product OwnerScope 的 Goal-chat 列表与自然语言新建入口”；“Goal-chat 仍独立管理自己的 Conversation/Goal/Subject/Output 领域；完成后只有用户明确选择成果并确认交接才提交 Candidate Intake。”“CUT、正式 Task 生命周期由 AI-PM 管理；Goal-chat 不创建或确认 CUT。” | 同上 · L92、L121–127 |
| F2-6 | 后端 provenance 披露：“该后端能力位于未合入 master 的 goal-chat 分支栈（ai-pm 本地 HEAD `7aa72993` / 分支栈 `feat/goal-chat-alpha-*`…），`origin/master@277ff0b1` 全树尚无 `/v1/pm/goal-chats` 后端代码；master 合入前属「已实现未合入默认分支」。前端侧已成立：frontend main `src/api/goalchat.ts`（blob `b8f3fdb0`）与 `GoalChatListView.vue` 均支持 Product scope。” | 同上 · L192（**时点为 2026-12-24/25**；F1.1 所引 `master@0c4157df`（2026-12-26）已描述 Goal-chat REST 域存在——两次观测之间后端已合入 master 的可能性高，但合入提交与 PR 号在本仓库 **[未见]** 明确记录，UNKNOWN） |
| F2-7 | React 原生交互模型核心决定：“React 采用‘意图驱动的 Product 工作台’，而不是‘传统后台 + 永驻聊天侧栏’。”“不将 Agent / LLM Team 作为用户需要管理的对象。用户面对统一的 Goal-chat 团队体验。”“不为了展示‘AI 正在工作’而制造未经服务端/运行时确认的流式状态。” | `docs/设计/React前端原生交互模型与体验方向-V0.2.md` · `874b6eb96ffa…` · L15、L27、L30（状态 “DESIGN CANDIDATE / OWNER 授权下的主设计方向 / 待独立 UX 评审与 Owner 验收”，2026-12-26） |
| F2-8 | 用户心智模型表：“我现在要和团队讨论什么？ \| Goal-chat \| **LLM Agent 编排、OwnerScope**”（用户不需要理解的列） | 同上 · L40 |

### F.3 DEV-决策-024：Goal-chat 入口方向与 Vue/React 合并序列

- 状态（L3）：“已批准（Owner 2026-12-25 会话裁决「A」）”。
- D24-1（L10，逐字）：“先合并 goal-chat-alpha 前端栈（PR #12/#13 对应分支，含 s6 移除手填方向）进 `ai-pm-frontend` main；阶段 1 分支随后 rebase 并小修对齐 s6 方向——Product 区 Goal-chat 入口改为纯上下文派生（OwnerScope=Product 由产品上下文派生），移除手选/手填控件；全部就绪后再合并阶段 1。”
- D24-2：R1-116-07 移除手填是已登记的修复裁决；与 IA 基线同向。
- D24-3：两次合并前各自亲跑本地门槛（eslint / vitest / vue-tsc / build / check:i18n），“该仓 CI 暂停，本地门槛为权威证据”。
- D24-4：“本裁决仅解决 DEV-REVIEW-146 MINOR-1 前置条件与合并序列；不改 Goal-chat 后端、不改 OwnerScope API 语义、不扩大阶段 1 范围…HCI-01 后端线（PR #81/#82）不受本裁决影响。”
- **注意**：D24-1 的合并序列针对的是 **Vue 仓库 `ai-pm-frontend`**（goal-chat-alpha 前端栈 vs Product-centric 阶段 1 分支），不是 Vue→React 的合并；Vue→React 的并行/迁移策略由 DEV-TASK-165 §2.6 与 `INCREMENTAL-MIGRATION-PLAN-V0.1.md`（候选，未读）承载。

### F.4 DEV-TASK-165 / 166 / 167 范围

| 任务 | 状态 / 授权 | 与 Goal-chat 相关的范围 | 非目标 |
|---|---|---|---|
| `DEV-TASK-165-React前端架构与迁移设计.md` · `b8a4aba1bda0…` | “In Progress”；“Authorized — Owner 2026-12-26「好的，我授权你执行」；仅限只读审计、架构设计、任务/治理文档与结果归档” | §2.3 “LLM 原生交互运行时”要求覆盖 9 项，含 “User Message / Assistant Message 与流式增量”“Generation 生命周期（queued / streaming / completed / failed / cancelled 等；具体状态由设计团队根据来源契约确定）”“Tool Call 请求、执行中、结果、失败、超时与关联消息”“Task / Execution 进度与后台状态刷新”“同一会话中多个活动/多个工具的并发呈现及顺序保证”（L61–73）；L75 八类 Response Envelope 是兼容输入 | 不修改任何仓库源码；不实现 app shell/页面/组件/Interaction Runtime/API client；不修改后端 HTTP/DTO/Response Envelope（L124–133） |
| `DEV-TASK-166-React前端交互设计.md` · `82b590d466cd…` | “In Progress”；“Authorized — Owner 2026-12-26 明确确认「可以开始交互设计」；仅限产品交互设计、只读核查、设计文档与评审” | §2：“Goal-chat 是独立领域模型；不能仅因 Conversation 名称相似就复用旧 `ai_conversations` 语义。”“旧 Vue 前端在 React 达到 Owner 验收并完成迁移门禁前继续运行。”（L27、L29）；§3.3 状态真实性：“禁止以按钮可点击、动画结束、LLM 输出或本地乐观状态伪装服务端成功…Tool Call 展示不等于执行授权。”（L69） | 不实现；不改变已验收 IA、Goal-chat 领域模型、Human Gate；不停用 Vue（L104–111） |
| `DEV-TASK-167-React前端第一阶段实现.md` · `349870ea6690…` | “In Progress / Authorized — Phase 1 implementation in Draft PR #7; CI … PASS; independent review and Owner acceptance pending”；Owner 授权 2026-12-26 | **范围 = Bootstrap + App Shell**：含 “Goal-chat initial Conversation-only state, consistent with HCI-01; no fabricated Subject or conversation.”（§2 第 8 项）；L41 “No AI SDK, streaming adapter, event bus or state-machine library until DEV-TASK-165 verifies the actual backend transport and lifecycle contracts.” | “No real backend API calls, authentication implementation, **Goal-chat message POST, SSE/WebSocket, Tool Calling**, Human Attention write actions, approvals or execution controls in this phase.”（L50）；不合并/部署 |

**[整理]** DEV-TASK-167 **不包含** Goal-chat 的任何实际交互（无消息发送、无流式、无工具调用），只包含空初始态。`result/DEV-TASK-166/` 存在（README、API-CAPABILITY-MAP-V0.1、INTERACTION-STATE-MATRIX-V0.1、COORDINATOR-PREFLIGHT-REVIEW-V0.1、INDEPENDENT-UX-REVIEW-BRIEF-V0.1、DISPATCH-PROMPT；README `cf605a34ee3d…`）；`result/DEV-TASK-167/README.md` 存在（`d9672e5e7615…`）。这两份 README 与 STATE-MATRIX、API-CAPABILITY-MAP 本次**未读**（UNKNOWN 其对 Goal-chat 多步骤/多工具呈现的具体规定）。

### F.5 旧 Vue 仓库（`Idevance/ai-pm-frontend`）Goal-chat 工作台的现行实现状态（按文档所述）

| # | 事实 | 来源 |
|---|---|---|
| F5-1 | Figma 前端实现准备 V0.2 §7.1（2026-12-22 时点）：“实测路由面：`apps/pm-api/src/pm_goal_chat.rs`（本地检出 `feat/goal-chat-alpha-subject-adjustments` @ `8c22f543`；PR #81 `37fbe0f0` + PR #82 `cf7f6f9c`/`8c22f543`，**均 Open 未合并**——派发与联调前须刷新实际状态）。”“前端客户端现状：PR #12 `src/api/goalchat.ts` 22 函数与该面一致…**不新增端点**。” | `70c5b0cb0d19…` · L214–215 |
| F5-2 | 组件树含 `AssistantMessageBubble（团队回复；proposal 卡片仅由真实 team_reply 内容渲染）` | 同上 · L82 |
| F5-3 | Product-centric IA V0.2 L192：frontend main `src/api/goalchat.ts`（blob `b8f3fdb0`）与 `GoalChatListView.vue` 均支持 Product scope；“当前 UI 仍手工输入 scope” | `23bbce150cb7…` |
| F5-4 | DEV-决策-024 背景：goal-chat-alpha 前端栈 s6（`origin/feat/goal-chat-alpha-s6-frontend` @ `ce72b5bb`，“待合并的前端 PR #12/#13”）按 R1-116-07 整体移除手动 OwnerScope 表单 | `38515e112997…` · L5 |
| F5-5 | DEV-REVIEW-146（2026-12-25）核验到阶段 1 分支上的 `src/views/goalchat/GoalChatListPanel.vue`、`GoalChatListView.vue` | `docs/开发/评审/DEV-REVIEW-146-前端IA阶段1-独立验证报告-2026-12-25.md` L141 |
| F5-6 | DEV-TASK-165 README：`Idevance/ai-pm-frontend` main@`0d314bfbf97491f30b6f740fa915785c638d4109`（Vue source） | `0617dc04344f…` · L19 |
| F5-7 | “旧前端在新前端达到 Owner 验收前继续作为现行应用，不删除、不停服、不改生产路由” | DEV-TASK-165 · `b8a4aba1bda0…` · §2.6 L102 |

**[整理]** Vue 版 Goal-chat 工作台是现行实现（Alpha 前端线 DEV-TASK-116），其已实现的用户可见形态是：发送→内嵌 execution 状态→轮询等待 `team_reply`→单条团队回复（含 proposal 卡片）；无流式、无逐生成取消、无 Execution 查询端点（D19-2 已批准补齐）。PR #12/#13、#81/#82 在固定提交下的实际合并状态、以及 D24-1 合并序列是否已执行，本摘要未在任务记录外独立核实（见 C 节 DEV-TASK-116/142 的登记）。

---

## G. 仓库约定（供 DEV-TASK-168 交付物遵循）

### G.1 任务登记册 `docs/开发/任务/README.md`（`ab1c6e3c257e…`，353 行）

- 状态模型（L10–42）：Status ∈ `Proposed / Ready / In Progress / Blocked / In Review / Completed / Cancelled / Superseded`；Authorization ∈ `Not Authorized / Authorized / Suspended / Revoked`；规则 1 “Status and Authorization are orthogonal.”；规则 6 “Proposed design Tasks remain `Not Authorized` unless separately activated.”
- 结果归档（L44–54）：`result/<TASK-ID>/` + `README.md` 索引；“Keep the Task file concise: record the outcome, acceptance mapping and relative links to result artifacts.”
- 创建与维护（L56–62）：“Start from [任务-模板.md]；do not invent new status labels or combine Status with Authorization.”；“Every Task must include `Status`, `Authorization`, `Last Updated`, `Execution Links`, and a dated status log.”
- **主表表头（L72–73，逐字）**：`| Task | 类型 | 当前状态 |` / `|---|---|---|`
- **示例行（完整逐字，L156）**：

> `| [DEV-TASK-093 — HCI-01 Goal-chat 1.0 Alpha 设计闭环](DEV-TASK-093-HCI-01-Goal-chat-1.0-Alpha-设计闭环.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — Alpha 基线及 13 个验收场景完成；跨文档审查 PASS WITH CONDITIONS；5 项后续条件保留；实现未授权 |`

- **示例行（带第 4 列“链接/说明”，完整逐字，L177）**：

> `| [DEV-TASK-165 — Idevance React 前端架构与 Vue 迁移设计](DEV-TASK-165-React前端架构与迁移设计.md) | SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION | **In Progress · Authorized（仅架构审计/设计/文档）** — 当前基线已刷新；frontend main README-only，DEV-TASK-167 Draft PR #7（CI 2/2 PASS）独立推进；架构候选 V0.1、生态选型矩阵、Runtime、旧新映射、渐进迁移计划已交付，独立评审待完成 | [Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)；候选归档 result/DEV-TASK-165/README.md；独立架构评审、BLOCKER/MAJOR 整改、DEV-TASK-166 独立 UX 评审及 Owner 接受仍待完成；不授权修改 frontend 代码 |`

- **格式陷阱**：L70 声明“以下按 Task ID 升序排列”，但主表 L72–179 实际并非升序（…110, 105, 082, 083, 084, 165, 167, 166），且**列数不一致**：表头 3 列，多数行 3 列，部分行 4 列（L165、L171、L177–179）或 5 列（L170、L172）。2026-12-21 之后新增任务多以独立小节追加（L298–353），小节表头为 `| Task | Type | Status |`（3 列）或 `| Task | Type | Status / Authorization | Next gate |`（4 列）。
- **登记覆盖缺口（固定提交下实测）**：`DEV-TASK-116/117/118/119/141/142` 未出现在登记册 README（116–119 仅在看板）；`DEV-TASK-141`–`163` 均不在登记册 README（145、149–163 仅在看板）；`DEV-TASK-124`、`164` 在登记册 README / 看板 / 评审 README 中均无任何提及。

### G.2 看板 `docs/开发/任务/状态-看板.md`（`2d31e48d0334…`，278 行）

- L5：“each individual `DEV-TASK-*.md` file is the canonical status record. This board and the Task Register are navigation/read-model documents.”
- 分节：Active execution / In Review / Ready / Cancelled·superseded / Blocked·paused / Proposed·inactive / 1.0 alpha stage A / Recently completed / Operating rules / 各专项小节。
- 列（L10）：`| Task | Status | Authorization | Execution / evidence | Next gate |`。
- HCI-01 专项小节（L227–236）登记 114、115、116、119（Output 跨 Subject）、117、118、111。
- 格式缺陷：L3 在 Purpose/Authority 之前有一行游离表格行；L233 一行内把 DEV-TASK-116 与 DEV-TASK-119 两行用 `||` 拼在同一物理行。

### G.3 任务模板 `docs/开发/任务/任务-模板.md`（`f318f84e0017…`，82 行）

头部字段：Task ID / Goal / Type（八类之一或组合）/ Status（默认 **Proposed**）/ Authorization（默认 **Not Authorized** — “registration is not dispatch authorization”）/ Last Updated / Owner / Execution Links / Result Directory / Related Requirements·Work Items·Milestones·WorkPackages / Source baseline。正文 12 节：1 Objective · 2 Scope · 3 Non-goals · 4 Inputs and constraints · 5 Deliverables · 6 Verification baseline（含 source / behavior-contract / test / coverage matrix / exit criteria / baseline provenance 六要素，并按 Task Type 定制，L37–48）· 7 Acceptance criteria · 8 Dependencies and risks · 9 Authorization boundary（Authorized actions / Prohibited actions / Authorization source / Stop conditions）· 10 Execution and evidence（表）· 11 Status log（append-only）· 12 Completion / closure。

### G.4 设计索引 `docs/设计/README.md`（`7d6d3cfa48a5…`，54 行）

- L3：“本目录包含已批准或提议中的详细设计基线。每份文档都必须明确说明自身状态，且不得暗示相关实现已经完成。”
- “当前设计”列表（L5–37）逐条给出 `[文档名](文件) — **状态** — 一句话 — 关联任务/评审`。HCI-01 相关已索引：UI 交互规范 V1.0（L32，“Owner 已确认（2026-12-22）”）、统一 Domain Object 集合成员契约 V0.1（L33）、集成验收补遗 V0.1（L34）、Figma 前端实现准备 V0.1（L35）、人机交互架构 V0.3（L36）、决策登记册 V0.3（L37）。
- **索引缺口**：1.0 Alpha 设计基线 V0.1、独立领域模型、独立交互执行模型、持久化契约、实现前架构设计、实现准备设计 V0.2、开发交付要求 V1.0、各补遗、Domain-Context 契约、`React前端原生交互模型与体验方向-V0.2.md` 等**均未列入**该索引。规则（L39–44）：“Owner 决策和架构基线优先于从属设计。”“Draft/Proposed 文档不构成实施授权。”

### G.5 独立评审报告的归档位置、命名与结构

- 规则（`docs/开发/评审/README.md` · `c6aaab9d8360…` · L8）：“保存独立审查和阶段验收记录。审查记录应包含审查范围、基线提交、检查方法、发现项（含严重级别和证据）、结论、残余风险及后续行动。实现者自检不能替代明确要求的独立审查。Review 通过也不自动等于人类最终验收或发布批准。”
- **位置**：设计/治理类评审请求与报告在 `docs/开发/评审/`；实现类独立评审近来越来越多放在 `result/DEV-TASK-<ID>/DEV-REVIEW-<NNN>-…`（如 `result/DEV-TASK-163/DEV-REVIEW-163-独立评审-2026-12-26.md`）；Owner 设计接受记录有放在 `docs/开发/评审/` 的先例（`DEV-TASK-120-Owner-设计接受记录-…`）也有放在 `docs/开发/决策/`（`HCI-01-Owner-设计接受决定-2026-12-23.md`）与 `docs/治理/`（`DEV-DECISION-140-V0.15-Alpha设计基线Owner-Acceptance-2026-12-25.md`）的先例。
- **命名**：`DEV-REVIEW-<NNN>-<评审对象>-<类型>-<YYYY-MM-DD>.md`；类型词有 `评审-请求` / `独立评审-请求` / `独立评审-结果` / `独立评审报告` / `独立验证报告` / `作者参与审查报告-NOT-INDEPENDENT` / `定向复核`。
- **近三份结构样本**：
  - `docs/开发/评审/DEV-REVIEW-146-前端IA阶段1-独立验证报告-2026-12-25.md`（`2afadf159aaf…`）：标题 `DEV-REVIEW-146 — DEV-TASK-142 前端 IA 阶段 1 独立验证报告`；头部 Date / Reviewer（含独立性声明）/ Baseline（含授权来源）；§1 Verdict · §2 门槛复跑 · §3 Scope 逐项核验 · §4 纪律核验 · §5 偏离评估 · §6 Findings（MINOR-1/MINOR-2/NOTE-1…3）· §7 合并与并发预警 · §8 证据清单。
  - `docs/开发/评审/DEV-REVIEW-148-前端Inbox阶段2-独立验证报告-2026-12-25.md`（`a34bcef30312…`）：§1 Verdict：PASS · §2 亲跑门槛 · §3 契约落点核验 · §4 四态纪律 · §5 越界检查 · §6 偏离评估 · §7 Findings（NOTE）· §8 诚实性核验 · §9 局限声明。
  - `result/DEV-TASK-163/DEV-REVIEW-163-独立评审-2026-12-26.md`（`39e2e3ba81d1…`）：§0 已读权威与证据来源（精确版本）· §1 提交面核验 · §2–5 评审重点逐项“通过”· §6 测试与门禁亲跑 · §7 协议注记要素 · §8 判定（条件 / 观察记档 / 结论要点）。
- **严重级别词表不统一**：BLOCKER / MAJOR / MINOR / NOTE（DEV-REVIEW-144、146、148；DEV-TASK-165 评审简报 §5）与 Critical / Major / Minor / Observation（DEV-REVIEW-140 系列）并存；早期用 P1/P2/P3（DEV-REVIEW-079）。
- **DEV-REVIEW 编号碰撞**：同一编号多文件极多——DEV-REVIEW-140 有 18 个文件、068 有 16 个、015 有 11 个；DEV-REVIEW-139 因撞号改号为 144（Product-centric IA V0.2 L270：“原编号 DEV-REVIEW-139，因撞号改号”）。

### G.6 结果目录索引样本

- `result/DEV-TASK-165/README.md`（`0617dc04344f…`）结构：标题含 Task ID 与 “Result Archive”；**Status** + **Governance**（任务链接 + Issue）；§1 Scope and current result；§2 Current source baselines（仓库 / ref+SHA / evidence status 三列表）；§3 Architecture input reconciliation；§4 Delivered candidate documents（Artifact / Purpose / Status 表）；§5 Critical findings（编号列表）；§6 Review and acceptance state（勾选清单）；§7 Next step。末行声明 “All documents in this archive are design candidates until independent review and Owner acceptance.”
- 评审简报样本见 F.1.4。

### G.7 编号现状（固定提交实测）

| 项 | 事实 |
|---|---|
| 最高 DEV-TASK（任务文件） | **167**（`DEV-TASK-167-React前端第一阶段实现.md`）；**168 未被占用**（全树无 `DEV-TASK-168`） |
| 最高 DEV-TASK（登记册 README） | 167（L178） |
| **DEV-TASK-164** | **全树不存在**：无任务文件、无 `result/DEV-TASK-164/`、登记册 README / 看板 / 评审 README 均无提及。该编号在固定提交下“空号”——是否已被其他并行会话或 GitHub Issue 预留 **UNKNOWN** |
| 其它空号 | 009、015、143、144、146、147、148 无任务文件（146–148 被 DEV-REVIEW-146/147/148 作为评审编号使用） |
| 最高 DEV-REVIEW | **163**（`result/DEV-TASK-163/DEV-REVIEW-163-独立评审-2026-12-26.md`）；150、153 空号 |
| 数值重号的任务文件 | `DEV-TASK-027`（7 个：027-后续-01…06 + 027-领域-对象-审计）、`DEV-TASK-057`（2）、`DEV-TASK-068`（2）、**`DEV-TASK-119`（2）**、**`DEV-TASK-125`（2）** |
| 列出任务 ID 的登记文件 | `docs/开发/任务/README.md`（Task Register）、`docs/开发/任务/状态-看板.md`（Status Board）；决策类见 `docs/开发/决策/README.md`（`467857ee13f0…`，未读）。**`docs/开发/项目/` 目录在固定提交下不存在**（`git ls-tree` 对该路径无输出；任务 README 中出现的同类登记文件只有 `docs/开发/任务/README.md` 与 `docs/开发/任务/状态-看板.md`；另有 `docs/开发/计划/` 目录，与任务 ID 登记无关） |

---

## C. 任务记录

### C.1 指定任务的状态、授权范围、关键约束与交付物

状态行取自各任务文件头部（固定提交），并对照登记册 README（`ab1c6e3c257e…`）与看板（`2d31e48d0334…`）。**这些任务没有任何一项以“多成员协作”为对象**；与团队形态/模型调用相关的约束已逐条列出。

| 任务文件 · blob（任务文件均位于 `docs/开发/任务/`） | 状态 / 授权（文件自述） | 登记册 / 看板 | 与协作形态、模型调用相关的约束 | 交付物 |
|---|---|---|---|---|
| `DEV-TASK-093-HCI-01-Goal-chat-1.0-Alpha-设计闭环.md` · `3e882337d08b…` | “Completed · AI-approved with conditions under delegated design-review authority”；“Authorized — bounded design and documentation only”；Last Updated 2026-12-20 | README L156（示例行见 G.1） | 交付物 5：“A clear statement of what remains outside 1.0 Alpha and what would require a separate Task and explicit authorization.”（L51） | 1.0 Alpha 设计基线 V0.1；跨文档一致性审查 V0.1（PASS WITH CONDITIONS；5 项残留条件）（L45–51） |
| `DEV-TASK-095-HCI-01-Goal-chat-OwnerScope-身份与授权能力审计.md` · `2d57e6a5934e…` | “Completed · AI-approved with conditions…”；“Authorized — bounded read-only discovery, analysis and documentation only”；2026-12-20 | README L158：“人类身份已实现；Service JWT 被业务 REST 拒绝；Team CPK 仅 /mcp；Product/Project 现有授权不能替代 Goal-chat 用户委托；六项后续裁决保留” | 授权事实来源（已被后续 IV-ACCESS-001 部分改变） | `result/DEV-TASK-095/Goal-chat-OwnerScope-身份与授权能力审计-2026-12-20.md` |
| `DEV-TASK-096-HCI-01-Goal-chat-Service-Identity与Delegated-Authorization设计.md` · `2598f14a1f50…` | “Completed · AI-approved with conditions…”；“Authorized — bounded design and documentation only”；2026-12-20 | README L159 | 对 Alpha 已成为历史候选（内部模块部署边界补遗 §4 L43） | 设计 V0.1 + `result/DEV-TASK-096/…设计审查-2026-12-20.md` |
| `DEV-TASK-111-HCI-01-Goal-chat实现前架构设计.md` · `0c5af8808367…` | “In Progress”；“Authorized — Owner “go” 2026-12-21；仅限现有架构只读核验、模块边界设计及治理文档”；2026-12-21 | README L302（G-2 架构层关闭；G-3/G-5 物理约束仍开放）；看板 L236（文字较旧：“request-bound vs durable Execution choice remains”） | L88：“**Provider call semantics:** guarantee at-most-one persisted final team reply, not exactly-once provider invocation or billing.” L89：“**Timeout/lease:** use the resolved provider's actual whole-request timeout and either prove it fits the lease or renew the lease using a fenced heartbeat.” 对应设计文档 §14.4 L239 “No parallel fan-out of multiple agents in Alpha.”（A6-25） | 实现前架构设计 V0.1；`result/DEV-TASK-111/实现前架构设计与源码核验记录-2026-12-21.md`（L104 同样写 “Do not introduce … multi-agent fan-out”） |
| `DEV-TASK-114-HCI-01-Goal-chat实现准备设计.md` · `66cd3339e05c…` | “In Review — V0.2 Owner Accepted With Conditions; implementation separately gated”；“Authorized — Owner “go” 2026-12-21；仅限 AI-PM 只读源码/迁移约定核验与 dev-ai-om 实现准备设计文档”；2026-12-21 | README L303；看板 L231 | L42（G-4 范围）：“明确取消语义、**模型 orchestration role key**、独立且默认关闭的 Goal-chat worker activation gate。” L63：“不激活/启动 Goal-chat Worker，不调用模型，不产生 provider 费用。” L110 AC-114-03：“…cancellation、model role key 和默认关闭 gate 完整且无 stale-write 缺口。” L137 禁止：“Runtime execution that starts Goal-chat work, calls a model/provider, mutates data or incurs provider cost.” L141 停止条件含 “requirement for new service/framework/job system” | V0.1（历史审查对象）、V0.2、源码核验记录、独立对抗性审查 V0.1（FAIL WITH CONDITIONS；3 P1/2 P2）、独立复审 V0.2（PASS WITH CONDITIONS）、`result/DEV-TASK-114/README.md`（L77–85） |
| `DEV-TASK-115-HCI-01-Goal-chat-1.0-Alpha实现.md` · `2c7676fb8abd…` | “In Review — Developer Handoff Ready”；“Authorized — documentation and requirements handoff only (Owner, 2026-12-21)” | README L304；看板 L232 | L42：“不执行数据库迁移，不启用 Worker/provider，不实现 Candidate Intake receiver。” | 开发交付要求与验收标准 V1.0（HCI-01…HCI-24）、集成验收补遗 V0.1、S0 物理契约 V0.3 / API-DTO V0.1 / DDL 草案（技术参考）（L20–28） |
| `DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md` · `375df17f9f2c…` | Status：“In Progress — R2 整改执行中（2026-12-24 Owner「GO」…）”；**Authorization 行（L6）仍写“未授权实施”**（与 Status 不一致，属头部字段未同步）；Last Updated 2026-12-23 | **未列入登记册 README**；看板 L233：“Implemented / 待 Owner 验收与 R3 派发决策”；R3 前置：“后端 PR #81/#82/#83 合并 + OD-02 路由补齐（D19-2 已裁 R3 前立项）” | L56：R1 审计须核对 “执行中状态呈现是否依据后端返回的生命周期/消息状态渲染、有无前端自行推断（D-5）”；“proposal 卡片仅由真实 `team_reply` envelope 渲染且仅在用户点击后持久化”；“UI 不暴露 Execution/Context Manifest/fingerprint/CUT ID 等实现术语（§5.1，含 i18n 文案）”。L106：“**真实团队回复 = LLM provider 调用**：DEV-TASK-115 授权边界明确排除 provider 调用/成本。本任务 CI e2e 一律 stub；如需真实 LLM 端到端演示，须 Owner 单独授权环境与成本” | `result/DEV-TASK-116/R1-差距审计报告-2026-12-24.md`、`R1与IA-01-IA-10证据审计-2026-12-22.md` |
| `DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md` · `09e6e3b6ba58…` | “Active — Owner 已下达任务契约（2026-12-22）；按 §4 交付，PR 合并与验收为 Owner 门禁”；Type “BACKEND DESIGN + BACKEND IMPLEMENTATION + TEST（ai-pm）” | **未列入登记册 README**；看板仅在 DEV-TASK-118 行内引用（L235），无独立行 | 其交付的 Domain-Context 契约 V0.1（DRAFT）披露了已实现 Alpha 的 role key `goal_chat_team_lead` 与 `chat_finalize` 单写路径（A9-7、A9-8） | Domain-Context 数据契约 V0.1（DRAFT）；migration 0078 摘要；REST 契约（A9） |
| `DEV-TASK-119-HCI-01-Output跨Subject引用与采纳能力.md` · `acdd6dd9df92…` | “Draft — 缺口已确认；等待独立设计复核与 Owner 实施授权”；Type “BACKEND DOMAIN/API DESIGN + IMPLEMENTATION + INTEGRATION TEST”；2026-12-22 | **未列入登记册 README**；看板 L233（与 116 同一物理行）：“Draft — 设计先行 \| 待独立复核 + Owner 授权实施” | L45：“不启用 Worker、真实 Provider 或 LLM。” | 任务契约；`result/DEV-TASK-116/R1与IA-01-IA-10证据审计-2026-12-22.md` |
| `DEV-TASK-125-DEV-REVIEW-080-IR-02-消费侧关系过滤防旁路补充.md` · `36e744156b1b…` | “DISPATCHED — Owner 2026-12-23 批准派发”；Authorization：“Owner-authorized, narrowly bounded P1-01 documentation supplement only” | **登记册 README / 看板均无提及** | 与 Goal-chat 无关（Domain Object Explorer P1-01 文档补充） | P1-01 文档补充 |
| `DEV-TASK-125-HCI-01-Goal-chat-Domain-Context-R3-安全修复.md` · `af6bd9cbfef3…` | “**CANCELLED BY OWNER（2026-12-23）**（原授权模型已被 Owner 撤销；PR #84 已关闭且未合并…）”；Type “BACKEND SECURITY REMEDIATION + TEST（ai-pm）” | README 仅在 126 行内提及 “does not revive cancelled DEV-TASK-125 / PR #84”（L334）；IV-ACCESS-001 §4：“DEV-TASK-125：取消” | 被取消的原因是其 P1-01 以旧授权假设（Product 成员读取关联 Project 须验证 Project membership）为前提 | PR #84（已关闭、未合并） |
| `DEV-TASK-126-HCI-01-Goal-chat-Product成员关联Project授权一致性修复.md` · `8a1bd0bd420c…` | 文件：“**Activated — Owner 2026-12-23「好」批准控制会话建议（派发 124/125 + 激活 126）；实现窗口开启，按 §8 边界执行；合并/发布仍单独把门**” | README L334 写 “**Proposed · Not Activated** — follows Owner decision IV-ACCESS-001; audits PR #81 / #83”（**与任务文件不一致，登记册行过时**）；README L325（122 行内）：“DEV-TASK-126 is Activated but PR #81/#83 remain OPEN/unmerged, so IV-ACCESS-001 runtime alignment is not yet proven on main” | 落实 IV-ACCESS-001 于 Goal-chat 路径（Product membership + association，不额外要求 Project membership） | 审计 PR #81/#83 |
| `DEV-TASK-139-Product-centric前端信息架构与人机协作入口设计.md` · `fddfd7bb5bc3…` | “Completed（设计交付、独立评审、条件整改、定向复核、Owner 验收全闭环；实现仍未授权）”；“Authorized（仅设计与文档；前端/后端实现未授权）”；Owner 2026-12-24「go」、2026-12-25「go」 | README L352 仍写 “In Review · Authorized（仅设计/文档）”（**滞后于任务文件的 Completed**） | L110：“不把尚未实现的 KB/PC/ProjC provider read APIs 描述为已可用。” | Product-centric IA 候选 V0.2（已接受，DEV-决策-020） |
| `DEV-TASK-164-*` | **不存在**（见 G.7） | 登记册 / 看板 / 评审 README 均无 | — | — |
| DEV-TASK-165 / 166 / 167 | 见 F.4 | README L177–179 | — | 见 F.1、F.4 |

### C.2 TASK-ID 数值重号一览（`git ls-tree docs/开发/任务/` 实测）

| 数值 ID | 文件数 | 文件 | 登记册 / 看板的说法 |
|---|---|---|---|
| **DEV-TASK-119** | 2 | ① `DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md`（Active；Owner 2026-12-22 下达契约）② `DEV-TASK-119-HCI-01-Output跨Subject引用与采纳能力.md`（Draft） | 登记册 README **两者均未登记**；看板只有 ② 的独立行（L233：“Draft — 设计先行”），① 仅在 DEV-TASK-118 行内被链接（L235）。**引用 “DEV-TASK-119” 时必须带全名** |
| **DEV-TASK-125** | 2 | ① `DEV-TASK-125-DEV-REVIEW-080-IR-02-消费侧关系过滤防旁路补充.md`（DISPATCHED，与 Goal-chat 无关）② `DEV-TASK-125-HCI-01-Goal-chat-Domain-Context-R3-安全修复.md`（CANCELLED BY OWNER 2026-12-23） | 登记册 README L334 与 IV-ACCESS-001 所说 “DEV-TASK-125 取消 / does not revive cancelled DEV-TASK-125” **仅指 ②**；① 在登记册与看板均无提及。**陷阱：不能把 “DEV-TASK-125 已取消” 套到 ① 上** |
| DEV-TASK-068 | 2 | ① `DEV-TASK-068-RoomKit-认知-服务-集成-契约-设计.md` ② `DEV-TASK-068-V0.5-负责人-范围-修订-2026-12-18.md` | README L139 只登记 ①（“Accepted · Owner accepted V0.5 design 2026-12-18”）；② 是同一任务的修订记录，未单独登记 |
| DEV-TASK-057 | 2 | ① `DEV-TASK-057-ws1-AI-PM-清理-授权-权威.md` ② `DEV-TASK-057-ws1-任务-契约-v0.1.md` | README L128 一行同时链接两者（② 作为 “Task Contract V0.1 … DRAFT / NOT DISPATCHABLE”）；属任务 + 契约的成对文件 |
| DEV-TASK-027 | 7 | `DEV-TASK-027-领域-对象-审计.md` + `DEV-TASK-027-后续-01…06-*.md` | README §“DEV-TASK-027 Delivery lifecycle follow-up series”（L209）登记为后续系列 |

**编号陷阱补充**：(a) 登记册 README L305 明确记载 “原编号 111 因并发会话占用重编”（DEV-TASK-112 曾被编为 111）——并行会话会抢占同一编号；(b) DEV-REVIEW 编号撞号已有先例并改号（139→144，见 G.5）；(c) DEV-REVIEW-146/147/148 与空号的 DEV-TASK-146/147/148 数值重合但指向不同对象；(d) **DEV-TASK-164 在固定提交下完全无痕**——若 168 的交付物需引用 164 或需确认 168 可用，须到 GitHub Issues 与并行会话核实（本摘要无法证明）。

---

## Z. 冲突 / 缺口 / UNKNOWN（汇总）

### Z.1 文档间冲突

| # | 冲突 | 状态 | 证据 |
|---|---|---|---|
| Z1 | **Product-scoped Goal-chat 的授权前提**：IV-ACCESS-001（已批准 2026-12-23）“Product membership + Product–Project association = 充分授权；不得额外要求 Project membership” vs Alpha 设计基线 AC-12（“Product 归属不授予隐式访问权；授权不确定时拒绝访问”）、外部系统集成边界契约 §2.3 L57–58、实现前架构 §13.2 L175（owning-Team membership 为 Product 读权限）、架构基线 V1 L53（“不能从 Product 成员身份推断”）、产品-认知.md L101（“不是读取 ACL”）、KB/PC/ProjC 的 Team 全域基线 | **未消解**。IV-ACCESS-001 §5 要求旧规则“标记为与本决定冲突并修订”，固定提交下上述文档均未修订；修复任务 DEV-TASK-126 已激活但登记册行仍写 Not Activated；README L325 称 “IV-ACCESS-001 runtime alignment is not yet proven on main”。DEV-决策-020 增注 L33–35 明示两套口径并存：“IV-ACCESS-001 的 Product 成员方向未落谓词分支（候选登记为 GAP-2）”“现行代码事实 = owning-Team 可见性已在 master 现行谓词生效” | B.3 X1；D.4；D.5 D5-6 |
| Z2 | **Failed Execution 的恢复路径**：领域/持久化契约 `Failed → Running`（重试窗口内） vs 实现准备设计 V0.2 §5.1 `running → queued`（retryable failure）且“不提供 Completed/Failed/Cancelled 回到 queued 的状态边”，Failed 人工 retry 列为未决项 10 | 待协调（V0.2 自列未决） | B.3 X5 |
| Z3 | **任务状态在登记册/看板与任务文件之间不一致**：DEV-TASK-126（登记册 “Proposed · Not Activated” vs 文件 “Activated”）；DEV-TASK-139（登记册 “In Review” vs 文件 “Completed”）；DEV-TASK-116（文件 Authorization 行 “未授权实施” vs Status “R2 整改执行中（Owner GO）”）；DEV-TASK-111（看板行文字 “request-bound vs durable Execution choice remains” 早于 G-4 已关闭） | 登记滞后 | C.1 |
| Z4 | **协议版本漂移**：IVP-AI-PM-CANDIDATE-INTAKE-001 文件为 `0.2.7`，`protocol/README.md` 写 “Draft 0.2.4”，`catalog/README.md` 写 “Draft 0.2.2”；IVP-AI-PM-MCP-001 文件 `0.2.1` vs 目录 “0.2.0 additive 26→27” | 目录/导航未回写 | E.3 |
| Z5 | **Response Envelope 与 Goal-chat 独立建模**：HCI-D24 规定 Goal-chat “不继承旧 Conversation Runtime、History Loader、Response Envelope…”；而 React 交互运行时候选（2026-12-26）以 “backend eight Response Envelope kinds”“Envelope is stored in message metadata under envelope”（ai-pm `master@0c4157df`）为 Goal-chat 渲染输入；S0-API-DTO 候选只规定 `assistant/team_reply` | 实现事实与设计措辞之间需在 ai-pm 源码核实（本摘要未读实现仓库）：Goal-chat 的 `team_reply` 是否/如何复用八类 Envelope——**UNKNOWN** | A.2.1 HCI-D24；A7-13；F.1.1 §6 |
| Z6 | **精确头评审已失效**：1.0-Alpha 跨文档一致性审查 V0.1 审查的是 Alpha 基线 blob `cfb583dc…`，当前 blob 为 `bf95c0d747b3…`（2026-12-21/22 多次增补）；该审查 L120 自述 “Any subsequent edit invalidates this exact-head review and requires rechecking the changed source.” | 未见对增补部分的再审查记录 | A.12 |
| Z7 | **Owner 接受层级不齐**：开发交付要求 V1.0、UI 规范 V1.0、实现准备设计 V0.2、部署边界为 Owner 级接受；而 HCI-01 总架构 V0.3（Proposed）、决策登记册 GCH-01…53（AI-approved）、软件团队定义 V0.1（Proposed）、独立交互执行模型与持久化契约（PROPOSED）、Domain-Context 契约（DRAFT）、React 交互运行时/架构（DESIGN CANDIDATE，评审未运行）均非 Owner 接受 | 事实状态，非矛盾 | B.2 |

### Z.2 缺口（设计族或治理仓库中不存在的东西）

1. **协议**：(a) ai-pm 调用外部 LLM provider **无注册协议**；(b) Goal-chat HTTP 路由面（含已批准补齐的 `GET /goal-chats/{id}/executions/{eid}`）**未登记**进 IVP-AI-PM-HTTP-001（“full route-level extraction pending”）；(c) 无通用事件/流/webhook 协议，TB-014 “统一事件契约…尚无已批准规范”；(d) ai-pm ↔ ai-pm-worker 无协议记录。（E.3）
2. **后端交互契约**：Goal-chat 无 generation 流式订阅路由、无逐生成取消、Execution 读端点待补——React 运行时候选 §11 列出 7 项前置，开放闸 A-01/A-02/A-04。（F.1）
3. **概念**：治理层无 “LLM member / LLM 成员 / 模型成员” 概念（`rg` 无命中）；Goal-chat 八角色与规范 Agent Role 目录（9 个 Role）之间无映射文档。（D.3）
4. **数据契约**：proposal 卡片/`team_reply` envelope 的 schema 不在 dev-ai-om 定义。（A.7）
5. **Execution 过程可见性**：无“展开团队内部协作过程”的已批准交互；现行规则为不暴露调度细节、不展示内部推演。（A.10）
6. **文档索引**：`docs/设计/README.md` 未索引多数 HCI-01 设计文档与 React 原生交互模型 V0.2。（G.4）
7. **登记**：DEV-TASK-116/117/118/119/141–163 未进登记册 README；124、164 无任何登记。（G.1、G.7）
8. **TB-001 对 ai-pm `pm-ai` provider adapter 的覆盖**：登记册无记载。（D.1）

### Z.3 UNKNOWN（已检索但未找到，或本次未覆盖）

| 项 | 说明 / 已做的检索 |
|---|---|
| Owner 对“Goal-chat 运行时多成员编排”的明文批准或禁止 | **不存在**。已检索全部 39 份 HCI-01 设计文档、`docs/`+`result/`+`protocol/` 全树、8 份指定 Owner 决定；该命题从未作为独立裁决项出现 |
| 任何已承诺的“未来多成员演进” | **不存在**（设计族内）。仅有：团队组成“未来…另行讨论”（A11 第 1 条）、同 Subject 并发“未来…再单独设计”（A11 第 2 条）、ORCA 研究建议“将多 Agent 并行先放在 AI-PM 的 Task 级别”（B.4，非决定） |
| 实现仓库源码 | 未读（本任务只读治理仓库）。因此以下为实现事实但本摘要**无法证明**：Goal-chat 编排提示词与是否单次模型调用；`goal_chat_team_lead` role key 在 Team LLM catalog 的定义；`team_reply` envelope 实际结构；Goal-chat 后端合入 ai-pm master 的提交与 PR；PR #12/#13/#81/#82/#83 合并状态；D24-1 合并序列是否已执行 |
| DEV-TASK-164 | 固定提交下全树无痕；是否被并行会话/GitHub Issue 预留 UNKNOWN |
| `result/DEV-TASK-166/`（README、API-CAPABILITY-MAP、INTERACTION-STATE-MATRIX、PREFLIGHT、UX REVIEW BRIEF）与 `result/DEV-TASK-167/README.md` | 存在但未读 |
| `result/DEV-TASK-165/` 的 MIGRATION-PLAN、OLD-TO-NEW-MAPPING、ECOSYSTEM-SELECTION-MATRIX | 存在但未读 |
| 未通读的 HCI-01 设计文档（仅关键词检索或部分阅读） | Cognition 兼容性审查 V0.1（80KB）、人机交互与目标驱动协作架构 V0.3（105KB，读了 §1–3、§13–18）、认知变更候选材料接收契约 V0.1、Service-Identity 设计 V0.1 及其 Infra 核验补遗 V0.2、消息追加与 Subject 可见性契约 V0.1、Figma 设计交付 V1.0 / Figma Review / Figma 前端实现准备 V0.1（V0.2 读了 §6–7）、Domain-Object Explorer 交互与布局设计 V0.1、Domain-Object 可视化技术设计 V0.1、统一 Domain Object 集合成员契约 V0.1 |
| 未读的治理/决策文件 | DEV-决策-015、018（TB-016 权威来源）、021、022、023、027、028、029；`docs/开发/决策/README.md`；`docs/认知/README.md`、`加载-策略.md`；`docs/认知/研究/ORCA-智能体-编排-对比-2026-12-11.md`（仅读命中行）；DEV-TASK-037 L89 的上下文（“Multi-Agent coordination…” 属非目标还是未来项）；`protocol/CUT-PROTOCOL-BASELINE-V1.md`、`IVP-AI-PM-CANDIDATE-INTAKE-001.md`、`IVP-AI-PM-MCP-001.md` 正文（仅读头部与命中行） |
| `docs/开发/项目/*.md` | **目录不存在** |

### Z.4 引用效力提示（事实陈述）

- 对 Goal-chat 领域，设计文档优先级由总架构协调修订 §9 规定（M10）；面向实现与验收的规范性优先级由开发交付要求 V1.0 §7 规定：① 开发交付要求与验收标准 V1.0（含集成验收补遗）② 1.0 Alpha 设计基线 V0.1 ③ 实现准备设计 V0.2（“Owner 已接受其产品语义，但不要求开发团队逐字照搬技术方案”）④ S0 技术参考 ⑤ DEV-TASK-093–114 设计记录（“与以上规范性文件冲突时，以 Owner 最新明确决定和本文件为准”）。（`29d5a7de4eac…` L201–208）
- 开发交付要求 V1.0 §6 L196：“如果实现确实需要改变用户可观察行为、权限边界、Subject 可见性、Output 语义、Goal-chat 生命周期或 AI-PM/CUT 权威边界，应先提交差异和影响，由 Owner 决定。” 1.0 Alpha 设计基线 §6.3 L365：“如设计需要…扩展为通用平台，或突破 DEV-TASK-093 授权边界，必须停止并单独提交决策/授权，不得自行推进。”
- 登记册 V0.3 §8（2026-12-20）：“尚未批准 HCI-01 正式架构基线。” 文档基线最终审查 L166：“整体 HCI-01 Owner 最终批准 \| NOT YET APPROVED。”

---

*采集方法：`git ls-tree` / `git rev-parse` / `git cat-file -s` / `rg -n` 与 Read 工具，全部只读；未对 `D:/projects/dev-ai-om` 执行任何写操作、checkout、fetch 或分支操作。本摘要只报告文档内容，不含设计建议。*
