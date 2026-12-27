# DEV-TASK-174 — V0.4 与既有权威文档冲突矩阵

- 日期：2026-12-27（修订轮 1：R8 全文审计附录；修订轮 2：B1/B2/B3 修复——U-5 分诊方案与迁移编号更新、统一时间线物理承载更新；**修订轮 3：B2 授权可信性与完整快照、B3 严格追加/不可变性/分页契约**；**修订轮 4/5：B2-1/B2-2/B3-1 实现层修复**；**修订轮 6：同步 DEV-决策-031/032——U-5/U-6 已决、Vue 3 唯一规划前端方向、HTTP/IVP 状态分层；不重写历史附记**；记录见 [REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)、[REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 6）；待项目控制会话复审与 Owner 设计验收**（Backend baseline 已由 Owner 于 `131bfa03` 接受，但本文件不在该次接受的 blob 清单内；修订轮 6 为决策同步文本，未声明 Owner 最终接受）
- 产品语义权威：HCI-01 V0.4 accepted candidate（blob `c7a42492b93a0b3c5539c52626ba736a57320341` @ commit `a9b115f94452170d81f761425f79fe93c5af2228`；现 live blob `331f752224e0f5ac849b6ea21ef606473287f8d4` @ `35cc5316517ffb7e487131a94d96d94a15c88118` 仅为验收后状态/清单更新）+ [Owner Decision Record](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md)（blob `cce8a78c94b18f0c20174a2ff8044e0a46aa8b20` @ `e3f1b8f4727a02f97f5ffd33482a841a7beef812`）
- 项目级方向与数据处置权威（2026-12-27）：[DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 `Idevance/ai-pm-frontend` 唯一规划前端）+ [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)（React 线暂停，历史背景）。
- 处置动词定义：
  - **Keep**：与 V0.4 一致或正交，无需修订；
  - **Revise（新候选）**：主体语义仍有效，但含与 V0.4 冲突的表述/规则，需产出新版本候选；历史版本保持不变；
  - **Supersede（标记被取代）**：核心语义已被 V0.4 取代，保留历史文件并标注取代关系，另立新候选承载仍有效部分；
  - **Unresolved**：存在 V0.4 未回答且无法从 Owner 既有裁决推出的产品语义缺口，须升级 Owner（本矩阵逐项列明）。
- 本矩阵不改写任何历史文档；全部修订以本目录候选文档承载。

## 0. V0.4 推翻的旧语义清单（判定基准）

以下 V0.4 裁决语义用于逐条判定（缩写：V0.4 §引用）：

| 旧语义 | V0.4 裁决 |
|---|---|
| Root Subject 作为 Goal 级讨论锚点 | 不创建 Root Subject；Goal 级讨论由 GoalDiscussion 承担（§3.3） |
| 共享 MainConversation + SubjectId 表达消息归属 | 一等 Discussion 实体；GoalChat↔GoalDiscussion 1:1；Subject↔SubjectDiscussion 1:1；Message 恰属一个 Discussion（§3、§4.1，OQ-01） |
| ForkMessageId / fork 边界递归可见性 V(S)=Own∪Parent≤Fork | 派生只表达来源关系；不自动继承任何历史；跨 Discussion 只能显式引用（§5.1、§4.3，OQ-02；fork_anchor 放弃，OQ-11/I-28） |
| Subject Inactive 状态 | Subject 生命周期仅 active/abolished；abolished 不可逆（§7.1/§7.2） |
| GoalChat 级 CurrentSubjectId 持久化指针 | V0.4 实体表中无此概念；「当前 Discussion」是阅读/写入目标（§4.1/§8.3）；Subject 级持久的只有 current_direction / final_conclusion 两个用户指针（§5.4.3） |
| 派生继承 ForkMessageId（含）前历史 | 新 Subject（含分支）零继承（§4.3，I-07） |
| 废除=Inactive | abolished 与 SubjectDiscussion archived 分离；废除需用户二次确认 + queued/running Execution 守卫；仅清除直接父指针（§7，D-07…D-11，OQ-09） |

## 1. 逐文档处置矩阵

### 1.1 直接冲突文档（需要新候选）

| # | 文档 | 版本/状态（实读） | 冲突点 | 处置 | 新候选 |
|---|---|---|---|---|---|
| C-01 | [HCI-01 Goal-chat 独立领域模型 V0.1](../../docs/设计/HCI-01-Goal-chat-独立领域模型-V0.1.md) | PROPOSED，2026-12-20 | §2/§4 MainConversation 唯一消息流；§6 ForkMessageId/ParentSubjectId 派生 + 递归可见性；§3.1 CurrentSubjectId + Root Subject 初始化；§6.1 Status active/inactive | **Supersede**（V0.4 §3/§4/§5 全面取代其对象集与可见性语义） | [V04-REVISION-CANDIDATES.md](V04-REVISION-CANDIDATES.md) §A 新领域模型候选要点；物理承载 = 本任务物理模型候选 |
| C-02 | [HCI-01 Goal-chat 消息追加与 Subject 可见性契约 V0.1](../../docs/设计/HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md) | PROPOSED，2026-12-20 | §3 MainConversation Sequence；§4 V(S) 递归 Fork 规则全文；§4.4 Fork 创建校验；§6 Current Subject 切换；§2.1 「SubjectId 一经写入」 | **Revise**（追加原子性/幂等/线性化/异步绑定/串行执行/服务端强制可见性等骨架全部保留；消息流与可见性规则重锚定到 Discussion） | V04-REVISION-CANDIDATES.md §B 消息追加与 Discussion 可见性契约 V0.2 候选 |
| C-03 | [HCI-01 Goal-chat 独立交互执行模型 V0.1](../../docs/设计/HCI-01-Goal-chat-独立交互执行模型-V0.1.md) | PROPOSED，2026-12-20 | §2.2 绑定 MainConversationId/SourceSubjectId；§6 最终回复追加 MainConversation、归属 SourceSubjectId；§6.1 「Inactive 仍可追加」表述 | **Revise**（Execution=源 Discussion 触发、唯一团队回复、状态机、串行/取消/重试不变；绑定键改为 source_discussion_id + source_message_id） | V04-REVISION-CANDIDATES.md §C 独立交互执行模型 V0.2 候选要点 |
| C-04 | [HCI-01 Goal-chat 执行持久化与上下文清单技术契约 V0.1](../../docs/设计/HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.1.md) | PROPOSED，2026-12-20 | §1 「一个 GoalChat 只有一个 MainConversation」；§2.1/§3/§6 MainConversationId/SourceSubjectId；§6.3 Subject 可见性契约引用 | **Revise**（Execution 持久化/WriteEpoch 栅栏/Manifest 不可变全部保留；归属键与可见性引用重锚定） | V04-REVISION-CANDIDATES.md §D 执行持久化与上下文清单技术契约 V0.2 候选要点 |
| C-05 | [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | OWNER-CONFIRMED，2026-12-22（实现授权不含） | §4 Goal Header「返回 Root Subject」；§5.1/§5.2/§6.2 MainConversation 共用 + Fork 可见性；§2.2 Workspace 三 Tab 绑定当前 Subject（V0.4/D-06 为固定三区 Context Panel + Subject 详情抽屉）；Active/Inactive 表述 | **Revise**（自然语言优先、Goal 确认、Subject 创建确认、创建后询问切换、Workspace 权威边界、Output 交互等保留；结构改为 V0.4 §8 固定三区 + 双 Discussion 导航 + 分支选择/恢复/废除/命名确认新交互） | **当前 Vue 3 候选：** `UI-INTERACTION-SPEC-V2.1-CANDIDATE.md`（PR #70 分支候选，**未合并、未获 Owner 接受，待项目控制会话复核**；需按修订轮 6 建议引用 DEV-032）；`UI-INTERACTION-SPEC-V2.0-CANDIDATE.md` 为**历史 React 候选**（已被 DEV-031/032 supersede，保留作历史） |
| C-06 | [HCI-01 Discussion Output 归属与生命周期补遗 V0.1](../../docs/设计/HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md) | AI-APPROVED WITH CONDITIONS（DESIGN ONLY），2026-12-21 | §2/§5 「来源 Subject」单一定位；§5 首条「Subject fork 继承 ForkMessageId 规则可见历史」；In active/inactive 用语；AC-23 编号与 V0.4 AC-23（命名确认）撞号 | **Revise**（owner=GoalChat、provenance、引用不复制、四动作区分、生命周期解耦全部保留——与 V0.4 I-09 同向且被 V0.4 强化；fork 继承表述删除、来源扩展为 Discussion/Subject） | V04-REVISION-CANDIDATES.md §E Output 归属与生命周期补遗 V0.2 候选要点 |
| C-07 | [HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md) | Owner 已接受其产品语义（技术参考），2026-12-21 | §3 物理模型基于 main_conversation/current_subject_id/fork_message_id；§3.8 Goal 持久化、§4 可见性按 lineage | **Supersede**（作为技术参考被本任务物理模型候选取代；其 G-4 durable execution、G-5 provenance、G-6 handoff receipt 原则由新候选继承） | [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) |
| C-08 | DEV-TASK-115 S0 技术参考三件套：[S0-物理契约候选 V0.3](../DEV-TASK-115/S0-物理契约候选-V0.3.md)、[S0-API-DTO 契约候选 V0.1](../DEV-TASK-115/S0-API-DTO契约候选-V0.1.md)、[S0-postgresql-ddl-candidate V0.1](../DEV-TASK-115/S0-postgresql-ddl-candidate-V0.1.sql) | 设计参考（开发交付要求 §7 明示不要求照抄） | goal_chat schema（main_conversation 表、subject.fork_message_id、goal_chat.current_subject_id、status active/inactive）、旧 API 面 | **Supersede**（由本任务物理模型 + HTTP 契约候选取代；保留为历史参考） | 同上 + [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) |
| C-09 | [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) | OWNER-AUTHORIZED DEVELOPER HANDOFF，2026-12-21 | §3.1 「自动创建 MainConversation 和初始 Root Subject」；§3.4 Root Subject 自动建立 + fork 边界可见性；HCI-06 fork 表述；§5 HCI-06 验收按 fork | **Revise**（产品原则/Goal 确认/Output/交接/OwnerScope/质量验收保留；3.1/3.4/HCI-05/06/07 重锚定为 V0.4 Discussion 语义；验收矩阵由本任务追溯矩阵给出 V0.4 版映射） | V04-REVISION-CANDIDATES.md §F 开发交付要求 V1.1 候选修订要点 |
| C-10 | [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](../../docs/设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) | OWNER-DIRECTED，2026-12-22 | §2.1 CurrentSubjectId/MainConversation 可见集五项；§2.2 ParentSubjectId/ForkMessageId 边界；IA-01…IA-04 按 fork lineage 设计 | **Revise**（切换统一刷新五项 → 当前 Discussion 统一刷新；IA-01…IA-04 改为 Discussion 专属历史隔离场景；IA-05…IA-10 保留） | V04-REVISION-CANDIDATES.md §G 集成验收补遗 V0.2 候选要点 |
| C-11 | [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) | 上位产品基线（Owner 确认），2026-12-20 | §2.3/§2.4 Subject 派生 fork 可见性；§2.6 团队协作中 Subject 归属表述 | **Revise**（生命周期/Goal/Output/跨上下文发现/OwnerScope/AC-35…37 保留；派生可见性节由 V0.4 取代） | V04-REVISION-CANDIDATES.md §H 设计基线 V0.2 候选修订要点 |
| C-12 | [HCI-01 Goal-chat 桌面端交互讨论收敛补充 V0.1](../../docs/设计/HCI-01-Goal-chat-桌面端交互讨论收敛补充-V0.1.md) | 设计补充，2026-12-2x | §3.1 Goal-level Discussion 表述早于 V0.4 一等 Discussion 定名；§5 Discussion 导航含旧切换语义 | **Revise（轻）**（桌面布局/收起/Chat 交互保留；导航与 Goal 级讨论表述对齐 V0.4 §8.3） | UI-INTERACTION-SPEC-V2.1-CANDIDATE.md（PR #70 候选，未合并）附录：桌面端差异清单（V2.0 为历史 React 候选） |
| C-13 | [HCI-01 Goal-chat 1.0 Alpha Figma 设计交付 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md) + [前端实现准备 V0.2](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-Figma-前端实现准备-V0.2.md) | Owner 裁定 Frame 暂缓、规格直供 Alpha 实现（2026-12-23） | Frame 规格（如「15 - Context switch · Fork visibility boundary」）基于 fork 可见性/Root Subject/三 Tab | **Revise**（V0.4 对齐的交互规格以本任务 UI 候选为准；Figma Frame 落地需按被接受的 Vue 3 UI 候选重新对齐后另行授权） | UI-INTERACTION-SPEC-V2.1-CANDIDATE.md（PR #70 候选，未合并）§14 Figma 影响说明；V2.0 为历史 React 候选 |

### 1.2 兼容/正交文档（Keep 或仅需术语对齐）

| # | 文档 | 状态（实读） | 判定 | 说明 |
|---|---|---|---|---|
| K-01 | [HCI-01 决策登记册 V0.3](../../docs/设计/HCI-01-决策登记册-V0.3.md) | 用户确认决策集合（1030 行） | **Keep + 术语对齐** | TM/CM（Manifest 粒度、Execution Group/Graph）、Outcome-Centric Retention、否定性成果、Candidate→Active 纳入、Subject DDD 认知等与 V0.4 正交；个别小节含 MainConversation/Fork 措辞，随各文档新候选统一；不独立改版 |
| K-02 | [HCI-01 Goal-chat 软件团队定义 V0.1](../../docs/设计/HCI-01-Goal-chat-软件团队定义-V0.1.md) | 角色职责契约 | **Keep** | 八角色职责与 V0.4 无冲突；多 LLM 成员协作（DEV-TASK-168）在此之上叠加 member role key，兼容 |
| K-03 | [HCI-01 Goal-chat 多 LLM 成员协作架构与交互设计 V0.1（修订轮 3，blob b85067b4）](../../docs/设计/HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md) | Owner 验收（DEV-决策-030）+ 已实现合并（PR #87） | **Keep + 一致性核对通过** | 协作模式 per-GoalChat 显式开启、成员键 role key、DAG 依赖、fencing 继承父 Execution、usage 挂 context_manifest、参与披露安全子集——与 V0.4 正交；member_team 为 GoalChat 级编排模式，**不是** GoalDiscussion member_team（V0.4 禁止的是 Discussion 层团队权限继承，I-22）；物理模型候选保持其全部已合并行为 |
| K-04 | [HCI-01 Goal-chat讨论成果独立保留补遗 V0.1](../../docs/设计/HCI-01-Goal-chat讨论成果独立保留补遗-V0.1.md) | AI-APPROVED WITH CONDITIONS，2026-12-21 | **Keep** | Output 保留与生命周期解耦，与 V0.4 一致；「来源 Subject」术语随 C-06 候选扩展为 Discussion/Subject provenance |
| K-05 | [HCI-01 Discussion Output Workspace 交互设计补遗 V0.1](../../docs/设计/HCI-01-Discussion-Output-Workspace交互设计补遗-V0.1.md) | 设计补遗 | **Keep + 容器对齐** | 形成保留/引用采纳/交接四动作与 AC-18…22 全部保留；Workspace 呈现容器从「当前 Subject 三 Tab」随 C-05 候选改为「Subject 详情抽屉」，动作语义不变 |
| K-06 | [HCI-01-Goal-chat-Service-Identity 与 Delegated-Authorization 设计 V0.1/核验补遗 V0.2](../../docs/设计/) | 设计/核验 | **Keep** | OwnerScope 服务身份与委派授权与 V0.4 无交集冲突；物理模型候选沿用 ensure_scope_access 链 |
| K-07 | [HCI-01-Goal-chat-外部系统集成边界契约 V0.1](../../docs/设计/HCI-01-Goal-chat-外部系统集成边界契约-V0.1.md)、[CUT 相关各补遗] | 设计 | **Keep** | CUT/Candidate Intake 权威边界与 V0.4 正交 |
| K-08 | DEV-TASK-168 实现记录与评审链（[result/DEV-TASK-168/README.md](../DEV-TASK-168/README.md)） | 实现已合并 PR #87 @ master 05cbe10f | **Keep（行为基线）** | 成员协作、claim/lease/fencing/generation、预算/usage、取消、重试、唯一最终回复不变式为后续实现的强制兼容边界 |
| K-09 | `protocol/IVP-AI-PM-HTTP-001.md` blob 8dd62214 | Existing-implementation inventory / full route-level extraction pending；中央文件本轮未修改 | **Keep + 精确增量提案（未批准）** | 本任务产出 §9 增量提案（`PROPOSAL / DRAFT`，修订轮 6 同步；未批准、未并入中央协议）；§8 注记「分支未合并前为分支态登记」已过时（PR #87 已于 2026-12-26 合并）——提请控制会话随增量提案一并修订；provider-owned HTTP 契约仍为 `DRAFT` 候选（既有接受 baseline blob `fae469d8`，修订轮 6 新 blob 待核对） |

### 1.3 明确不受 V0.4 影响的文档

[实现准备设计 V0.1](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.1.md)（被 V0.2 取代的旧版）、[实现前架构设计 V0.1]、[设计整合基线 V0.1]、[跨文档一致性审查 V0.1 及各审查报告]、[Domain Context/Domain Object 可视化系列]、[Cognition 兼容性审查]、[认知变更候选材料接收契约]、[统一 Domain Object 集合成员契约]、[跨 Goal-chat 成果发现与复用交互补遗]、[内部模块部署边界决策补遗]、[人机交互与目标驱动协作架构 V0.3]（全局架构层）：**Keep / 历史层**，未发现与 V0.4 十二项裁决语义的正面冲突；其中含旧术语的措辞在各自文档下一次实质修订时统一，不在本任务逐份改写。

## 2. 跨文档裁决落实核对表

| V0.4/OQ 裁决 | 冲突处置编号 | 落点 |
|---|---|---|
| OQ-01 一等 Discussion / 三组 1:1 / Message 恰属一个 Discussion | C-01/C-02/C-05/C-07/C-08 | 物理模型 §表设计；可见性契约 V0.2 |
| OQ-02 不自动继承 + 显式引用保留所有权 | C-02/C-06/C-09/C-10/C-11 | 可见性契约 V0.2 §引用；API 引用端点（字段 `sequence`）；UI 引用呈现；物理模型 PM-5/PM-15 |
| OQ-03 命名用户控制 | C-05/C-09 | UI 候选（Vue 3 V2.1，PR #70 待复核；V2.0 为历史）§命名确认；API 确认事实参数 |
| OQ-04 前端方向（旧 React 唯一方向已 supersede） | C-05/C-13 | DEV-032 D32-3：Vue 3 `Idevance/ai-pm-frontend` 唯一规划前端；后续 Vue 3 实现 Task 为 DEV-TASK-177（Proposed / Not Authorized）；React 线（DEV-TASK-165/167/PR #7）仅历史/暂停背景，不作依赖或能力证据 |
| OQ-05 GoalDiscussion 无 member_team | C-01/C-02（K-03 边界澄清） | 物理模型（goal_discussion 无 member 列）；API 读面 |
| OQ-06 分支选择/恢复与生命周期正交 | C-02/C-05/C-10 | 物理模型（双指针列）；API 指针端点；UI 分支导航 |
| OQ-07 最终结论独立持久化 | 同上 | 同上 |
| OQ-08 当前方向持久化形态 | 同上 | 同上 |
| OQ-09 废除清除指针 | C-01/C-05 | 物理模型废除事务；UI 二次确认信息六项 |
| OQ-10 多层嵌套隔离 | 同上 | 物理模型（直接子级 CHECK/触发校验）；API 校验规则 |
| OQ-11 fork_anchor 放弃 | C-01/C-02/C-07/C-08 | 物理模型无 fork 列；派生 API 无锚点参数 |

## 3. 未决事项矩阵（修订轮 1 更新：逐项标注性质分类；技术建议≠Owner 已批准产品决策）

> 项目控制会话提出的 U-1…U-6 技术建议在原轮作为**候选方案分析**采纳/完善；下表区分「产品决策 / 可作 Alpha 技术默认 / 未决」，不得将技术默认误读为 Owner 已批准的产品决定。每项标注：对 API/DB/UI 的影响、是否需 Owner 决策、推荐选项。**修订轮 6 更新：U-5 与 U-6 已由 DEV-决策-032 D32-1/D32-2 裁决（见下表 U-5/U-6 行与 §10）；其余 U 项状态不因本轮改变；§6–§9 的旧「未决」记录为历史。**

| # | 缺口 | 性质分类 | 现状/证据 | 对 API / DB / UI 的影响 | 本轮推荐（候选） | 需 Owner 决策？ |
|---|---|---|---|---|---|---|
| U-1 | 「当前 Discussion」是否服务端持久化（GoalChat 级 current_discussion_id，供重进恢复） | 产品行为（UX 恢复体验）+ 可作 Alpha 技术默认 | V0.4 仅定义交互目标概念（§4.1/§8.3）；旧 CurrentSubjectId 已废除 | DB：无该列（PM-9）；API：无切换写端点，写请求显式携带目标；UI：URL `?discussion=` 恢复（TB-015） | **默认不持久化**，URL/客户端态承担恢复；Owner 若要求再补列（增量迁移无破坏） | 验收时确认默认即可；改行为才需决策 |
| U-2 | 同一 Discussion 串行（至多一个未完成 Execution）是否沿用 V1 简化 | 技术默认（沿用既有已实现行为）；并发放宽属产品行为 | V0.1 §7.4 刻意简化；V0.4 未重定义；DEV-TASK-168 已按聚合级串行实现 | DB：per-Discussion 部分唯一索引（PM-6）；API：409 `discussion_execution_conflict`；UI：在途禁用发送（AC-UI-218） | **沿用串行、重锚定到 Discussion**；放宽需 Owner 决策后改索引/守卫 | 验收确认默认；放宽才需决策 |
| U-3 | 用户专属操作 REST 身份口径 | 技术默认（复用先例，无新语义） | DEV-TASK-168 取消端点先例 = OwnerScope + active human（is_active_human DB 实核） | API：授权列逐端点列明；写类全 active-human-only；DB：无新身份机制；UI：AI 无提交通道 | **沿用先例** | 验收确认；无需单独决策 |
| U-4 | abolished Subject 归档历史读取入口形态 | 技术默认 | V0.4 NIT-4 只定义只读性 | API：同一 timeline/元数据读端点按 archived 放行只读；DB：archived 无写路径；UI：灰显历史条目 + 只读时间线 | **同一端点放行只读**（无独立 archive 端点） | 无需；验收确认 |
| U-5 | Alpha/本地库旧 GoalChat 数据处置（含旧 `inactive` 行分诊） | **OWNER DECIDED（DEV-032 D32-1）— Option A：旧 Alpha 数据映射保留** | 旧 `chk_subject_status CHECK (status IN ('active','inactive'))`：回滚后旧 schema 不允许写 `legacy_inactive`/`abolished`；旧 inactive 无代码写入点（物理模型 §4.1）；`pm-api` 现以单一迁移角色运行（`0066` 已明示），无现成分诊授权服务/角色 | **两阶段迁移（唯一当前决策）**：迁移前必须完成数据盘点并留档、形成**可恢复备份及恢复验证证据**；阶段 A `0084_goal_chat_inactive_triage_prep.sql`（只追加台账/授权/撤销/批次/关闭 + 规范化快照摘要 + 角色权限收敛，不改旧表/旧 CHECK）；阶段 B 旧 `inactive` Subject **必须逐行取得 Owner 授权分诊**（可信验证服务核验外部 ODR 落库 → `open_triage_batch` → Owner 逐行 `record_subject_legacy_triage` → 关闭批次；身份由 DB 派生、快照由锁定行生成）；阶段 C `0085`（S0 锁行 + 完整快照/授权 G-2 + S3-7 二次验证；`abolished_at=decided_at` 仅用于 abolished，不伪造；`legacy_inactive` 保持只读历史保留态） | **已决：映射保留（Option A）；已删除「清空重建」候选表述，不得作为验收/迁移选项**；无法由旧状态或间接信号推断 abolished；批次关闭不使既有有效分诊失效，授权撤销使相关分诊失效；未分诊/快照冲突/授权无效或撤销一律 fail-closed 阻止 0085 | **已由 Owner 决策（DEV-032 D32-1）**；迁移前逐行授权仍需 Owner 在阶段 B 执行；系统不推断授权 |
| U-6 | 显式引用的移除/撤销语义 | **OWNER DECIDED（DEV-032 D32-2）— Alpha 不提供引用移除** | V0.4 仅定义显式发起+保留来源身份；AC-UI-206 原「移除」措辞已废止（R5）；引用序号由统一登记表 `discussion_timeline_entry` 承载（PM-15） | DB：`context_reference` 无 `removed_at` 列、无删除状态（不新增）；API：无移除/撤销/删除端点（不新增）；UI：无移除/撤销入口、无等价隐式清理或可移除暗示 | **已决：引用创建后持续保留；引用不改变来源对象或消息所有权；不得新增引用删除状态或删除端点**；将来如需改变语义，须由 Owner 另行提出并接受新的产品决策 | **已由 Owner 决策（DEV-032 D32-2）**；无须再议 |

## 4. 矩阵完备性声明（修订轮 1 更新）

- 覆盖：docs/设计/ 下 HCI-01 全部 45 份文档按标题逐一经 §1.1/§1.2/§1.3 三类归类（1.1 十三类冲突逐条实读正文；1.2/1.3 至少实读标题结构+关键节）；DEV-TASK-115/165/168 result 交付物按引用关系核对。
- **修订轮 1 补强（R8）**：原「§1.3 结构级核对」局限已针对七类旧概念（Root Subject / MainConversation / Fork·fork_anchor / CurrentSubject / inactive / 旧消息归属 / 旧 Output provenance）以**定向全文审计**补齐——699 个 docs/** markdown 全量 grep 扫描 + 命中语义逐文件分类（§5）。七类概念的「已兼容」判定此后有全文证据支撑；未检查而标记兼容的文档不存在。
- 剩余局限：§5 审计只针对上述七类概念族；非概念性语义冲突（如与 V0.4 无关的其他规则漂移）仍以原结构级核对为准，后续文档修订任务落地时自然消解。

## 5. 修订轮 1 附录（R8）：七类旧概念定向全文审计

- 方法：独立审计子代理在权威快照（origin/main `50a449d0` worktree）上对 `docs/**` 全量 699 个 markdown 做七类概念全文 grep（含中文变体：根主题/主对话/分叉/当前主题/当前 Subject 等）+ 逐命中语义判定；根级 `*.md`（README/AGENTS.md 等）零命中；`result/**` 按仓库约定属历史归档，不入扫描面。
- 结构事实（影响整合落位）：**accepted V0.4 文件本体不在 docs/（位于未合并的 PR #65 分支 `docs/dev-task-173-minor-remediation`）；docs/ 全域无任何文件带「已被 V0.4 取代」标注**——§1.1 全部 Revise/Supersede 处置的落位（新版本文件与 supersede 横幅）属控制会话在 Owner 设计验收后的整合动作，本任务仅在 result/ 交付候选。
- 概念⑦（旧 Output 归属=Subject）**全文零活跃命中**：语料已统一为「owner=GoalChat、Subject 仅为 provenance」（与 V0.4 同向）。

### 5.1 处置修正对照表（对 §1.2/§1.3 原判定的全文审计升级）

| 原矩阵行 | 原处置 | R8 全文审计处置 | 依据（命中/代表行） |
|---|---|---|---|
| K-01 决策登记册 V0.3 | Keep + 术语对齐 | 维持「不独立改版」结论，**但新增**：登记行 GCH-15/18、SUB-53/55、§38 将 MainConversation/CurrentSubject/Active-Inactive 硬编码为 user-confirmed 决策（75 命中）→ 需「V0.4 轮决策登记册修订」后续任务 | L741-747/920/923 |
| K-02 软件团队定义 V0.1 | Keep | **升级 Revise（轻）**：L452/456 把术语锚定到两份已被取代的协调基线并保留 ParentSubjectId/ForkMessageId 表述 | 上游 supersede 后术语失锚 |
| K-07 外部系统集成边界契约 V0.1 | Keep | **升级 Revise（轻）**：L14 MainConversation 实体表述；L196「Subject Inactive…不能替代用户选择」 | ②×2 ⑤×1 |
| §1.3 设计整合基线 V0.1 | Keep / 历史层 | **升级 Supersede**：L116/122-126 以规范口吻定义 CurrentSubject/MainConversation + Active/Inactive（30 命中）——结构级核对漏判 | 全文审计推翻原判定 |
| §1.3 总架构协调修订 V0.1 | 未单列 | **新增 Supersede**：L30「一个 Goal-chat 有一个主要 MainConversation」等 27 命中 | 全文审计新发现 |
| §1.3 人机交互与目标驱动协作架构 V0.3 | Keep / 历史层（全局架构） | **升级 Revise 或 Supersede**：72 命中（②×30 ④×40），§29.10「MainConversation 专门维护 Goal」为 user-confirmed 决策节——须 Owner 层面决定改版或整体取代 | L1263-1267 |
| §1.3 兼容性审查 V0.1 | Keep / 历史层 | 维持 **Historical**（自带 HISTORICAL READ-ONLY 横幅；其存储复用建议已被 Owner 决策取代）——✓ 一致 | 90+ 命中均为历史叙述 |
| §1.3 内部模块部署边界决策补遗 / 跨 Goal-chat 成果发现与复用补遗 | Keep / 历史层 | 部署补遗=Historical（L22 交接表旧词）；发现补遗=Compatible（「当前 Subject 为来源」provenance 与 V0.4 相容） | ✓/轻 |
| §1.3 认知变更候选材料接收契约 V0.1 | Keep / 历史层 | **升级 Revise（轻）**：L110-111「不得复制整段 MainConversation…遵守 ForkMessageId 契约」 | provenance 语义可平移 |
| K-04 独立保留补遗 / K-05 Workspace 交互设计补遗 | Keep（+容器对齐） | 维持 **Compatible**（Output owner 已是 GoalChat 口径；「当前 Subject 可见 Outputs」随 C-05 候选换容器）——✓ 一致 | 逐行复核 |
| K-03 多 LLM 成员协作 V0.1 | Keep + 一致性核对通过 | 维持 Keep，但标注 **Revise（轻，随落位）**：「成员结果永不进 MainConversation」（L23/732）措辞随实现事实失效（行为本身保留） | ②×2 |

### 5.2 全文审计新增的需修订文档（原矩阵未单列；随 Owner 设计验收后由控制会话排期）

| 文档 | 状态（实读） | 命中语义 | 建议处置 | 是否需要后续文档修订任务 |
|---|---|---|---|---|
| `docs/设计/React前端原生交互模型与体验方向-V0.2.md` | 历史 React 线文档（原 LIVE 主设计方向；按 DEV-031 已暂停，历史背景） | L181「点击 Goal Header 返回 Root Subject」 | **历史/暂停（不推进 React 线；仅保留审计记录）**；不得作为 Vue 3 实现依赖或能力证据 | 否（DEV-032 D32-3：Vue 3 为唯一规划前端） |
| `docs/设计/React前端核心页面线框与交互说明-V0.2.md` | 历史 React 线文档（原 LIVE 线框候选；按 DEV-031 暂停） | §3「Root Subject 已确认」、Subject 下拉=Root（25 命中） | **历史/暂停（不推进 React 线；仅保留审计记录）**；不得作为 Vue 3 依赖/证据 | 否（DEV-032 D32-3） |
| `docs/开发/任务/DEV-TASK-166-React前端交互设计.md` | **In Progress（历史记录；React 线按 DEV-031 暂停）** | L143 修订注记仍锚定旧 UI V1.0（Root Subject 确认后结构） | 历史/暂停，不推进 React 线；仅登记审计发现（不改本任务边界外任务文件） | 否（DEV-032 D32-3；历史 React 任务不作为 Vue 3 依赖） |
| `docs/设计/HCI-01-决策登记册-V0.3.md` | Working register | 75 命中（见 5.1） | V0.4 轮登记册修订（新 round，不改历史行） | **是** |
| `docs/设计/HCI-01-人机交互与目标驱动协作架构-V0.3.md` | Proposed 全局架构 | 72 命中；§29.10 旧决策节 | Revise 或 Supersede（Owner 层面定改版策略） | **是** |
| `docs/设计/HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md` + 前端实现准备 V0.1/V0.2 + Review 2026-12-24 + Frame-Node-IDs | Draft/历史 | 31/23/39/19/1 命中（Root Subject 工作区、`active|inactive`、当前主题 chip） | 设计交付 V1.0=Revise（需 V0.4 对齐的 Frame 轮）；准备 V0.1/V0.2=Supersede；Review/Node-IDs=Historical | **是**（Figma 落地本被 Owner 暂缓，压力低） |
| 其余 5.1 表升级行对应的文档 | 见 5.1 | 见 5.1 | 见 5.1 | **是**（同 5.1 处置） |

### 5.3 历史记录类与无关噪声（无动作声明）

- **Historical（命中属历史叙述，不修订）**：Discussion 设计候选 V0.1/V0.2/V0.3（retirement 语言本身）、全部评审报告（跨文档一致性×2、技术设计基线总审查、文档基线最终审查）、Figma Review/Frame-Node-IDs、React 前端交互设计候选 V0.1（自带 SUPERSEDED FOR LAYOUT）、DEV-TASK-093/108/109/110/111/115/116/117/168/171/172 记录、DEV-REVIEW-079/080 系列、DEV-TASK-123 源契约核验。
- **Compatible（同名异义噪声，无动作）**：全部「fork/分叉」命中中非 Goal-chat 语义（git 分叉、进程 fork、CI fork、vendor fork）；全部「inactive」命中中 principal/账号、任务状态、context-item lifecycle（0019 域）、subject_domain_object_activation.state（领域对象绑定，与 subject.status 无关）；Domain-Context/Domain-Object/Explorer 系列（其「当前 Subject」= 工作认知/激活上下文，随 C-05 候选容器平移）；`docs/架构/上下文能力映射` V0.1；`protocol/IVP-AI-PM-HTTP-001.md` L126 的 MainConversation 命中为既有实现 inventory 的**事实描述**（其 §9 增量提案已按 K-09 处置）。

## 6. 修订轮 2 附记（B1/B2/B3；不重新打开 R1–R8 / U-1…U-6 分类）

- **B1（迁移顺序）**：正式迁移按「先建列/改名 → 后建 FK/约束/索引/函数/触发器、先回填后约束、先拆旧引用再删 root」重排为 S0–S12 单事务，完整 SQL 见 [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)；迁移编号为 0084（阶段 A 准备）+ 0085（阶段 C 正式，即任务书所称正式 Migration 0084）。修订轮 1 物理模型 §4.4 的 S4/S9 错序已废止。
- **B2（inactive 分诊）**：见 §3 U-5 行更新。不再要求在执行迁移回滚后改写旧 schema 不允许的新状态值；分诊在旧 schema 之上通过阶段 A 追加台账完成，阶段 C `G-2` 只拒绝未分诊（或快照不一致）的 inactive 行；`abolished_at` 只取 Owner `decided_at`；`legacy_inactive` 为独立只读保留态，不伪装 abolished。本附记不构成 Owner 已授权任何分诊决定。
- **B3（统一时间线）**：新增 `discussion_timeline_entry` 统一登记表（物理模型 PM-15），`(tenant_id, discussion_kind, discussion_id, sequence)` 单条唯一约束跨 `message`/`context_reference` 生效，解决独立唯一索引不能互斥的根因；两类条目以延迟复合 FK + UNIQUE + CHECK 形成 1:1 恰好一个；`context_reference.target_sequence` 统一改名为 `sequence`；HTTP 契约 §3.1 补齐 `cursor` 编码/解码/`kind` 绑定/`invalid_cursor`，UI V2.0 §5/§13/AC-UI-221/222 同步。
- 冻结项核对：R1（1:1 恰一关系）、R3（GoalChat 首锁与全局锁序）、R4（指针/废除完整性）、R7（命名确认/终态矩阵/幂等）未改变语义；R8 的全量审计结论未受影响。U-5 与 U-6 仍为 Owner 决策，未擅自决定。

## 7. 修订轮 3 附记（B2/B3；不重新打开 R1–R8 / U-1…U-6 分类）

- **B2（授权可信性与完整快照）**：见 §3 U-5 行更新。身份复用 `core.principal`（human + is_active）与既有 JWT/OwnerScope 链；能力角色 `aipm_triage_verifier`/`aipm_triage_authorizer` 仅为数据库能力边界，不是第二套用户身份；`authorization_ref` 指向持久化的外部 ODR 验证结论（含 git commit SHA + 内容 SHA-256 + 验证人/时间），外部文件真实性由可信验证服务完成，PostgreSQL 不验证任意外部文件；授权撤销与批次关闭均为 append-only 事件；完整 13 项快照 + 规范化 SHA-256 摘要在 G-2、S3-7 与 S12 逐字段复核，不再只依赖 `updated_at`。现行单角色部署下须先完成角色分离，否则数据库无法阻断开户绕过——已列为实现前置依赖，不虚构已存在接口。
- **B3（严格追加、不可变性与分页契约）**：统一写入函数 `append_discussion_timeline_entry` 是运行期唯一合法序号分配入口（仅分配 `next_sequence+1`）；应用角色撤销对 `discussion_timeline_entry` 的直接 INSERT/UPDATE/DELETE 与 `next_sequence` 列 UPDATE；BEFORE 触发器强制 `sequence == next_sequence` 且禁止已登记条目修改/物理删除；子表身份锚不可变、禁止删除。HTTP/UI/IVP 统一排序键仅 `sequence ASC`、游标 `{v,g,d,s,k}` 绑定 GoalChat/Discussion/生效 kind，已发出游标不会遗漏晚到旧序号。
- 冻结项核对：B1（S0–S12 可执行顺序）、R1（恰一关系）、R3（GoalChat 普适首锁及锁序）、R4（指针/废除保护）、R7（命名确认/终态/幂等）、R8（全量审计与欠账清单）语义未变；U-1…U-6 分类原则不变；**U-5、U-6 仍为待 Owner 决策事项**，未写成已接受决定。

## 8. 修订轮 4 附记（B2-1 / B2-2 / B3-1；不重新打开 R1–R8 / U-1…U-6 分类，不改变已接受产品语义）

- **B2-1（分诊与授权撤销、批次关闭并发串行化）**：属数据库事务实现层修正，不改 U-5 产品分类、不改台账字段语义。`record_subject_legacy_triage` 对批次/决策行取 `FOR SHARE` 并在锁后重检关闭/撤销事件；`revoke_owner_decision` 对决策行取 `FOR UPDATE`；`close_triage_batch` 对批次行取 `FOR UPDATE`；`open_triage_batch` 对决策行取 `FOR SHARE`。先取锁方决定先后；已提交分诊行不删除，撤销后由 G-2/S3-7/A10 拒绝。治理锁序插入 PM-14 域锁之前且无环。
- **B2-2（Subject 归属二次验证）**：初次读取仅确定候选 GoalChat；锁定 GoalChat+Subject 后重新比较 `id`/`tenant_id`/`goal_chat_id` 并复核 Subject tenant = 批次 tenant、决策 tenant/purpose/target_migration、`status='inactive'`；不一致 fail-closed 要求回滚并新事务重试；快照始终取自锁定行，不依赖 `updated_at`。
- **B3-1（Timeline 函数能力隔离）**：撤销「GUC = 合法追加凭据」假设；新增专用函数执行角色 `aipm_timeline_fn`（NOLOGIN/非特权）拥有 `append_discussion_timeline_entry`（SECURITY DEFINER + 锁定 search_path）；触发器验证 `current_user='aipm_timeline_fn'`；`aipm_app` 无 entry 直写/`next_sequence` 更新权限且不可 `SET ROLE`；属主 `aipm_migrator` 与 DBA/超级用户为受信边界（不声称防御超级用户）。HTTP/UI/游标/跨类型唯一性语义不变。
- 冻结项核对：B1 迁移顺序、R1/R3/R4/R7/R8、HCI-01 V0.4 已接受产品语义、Timeline 跨类型唯一性、keyset pagination `{v,g,d,s,k}` 契约、U-5/U-6 Owner 决策状态均未修改；仅更新实现层并发/归属验证与函数所有权/权限设计。**U-5、U-6 仍为待 Owner 决策事项**。

## 9. 修订轮 5 附记（B2-1 事务隔离保证 / B3-1 schema USAGE 权限闭环；不重新打开 R1–R8 / U-1…U-6 分类，不改变已接受产品语义）

- **B2-1（事务隔离级别强制）**：属数据库事务实现层修正，不改 U-5 产品分类、不改台账/撤销/关闭字段与 append-only 语义。五个受控写入入口（`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage`）在事务内第一条执行语句调用 `goal_chat.assert_triage_transaction_isolation`，实际 `current_setting('transaction_isolation') <> 'read committed'` 时于任何业务写入前抛 `triage_transaction_isolation_unsupported` 并整体回滚；仅支持 READ COMMITTED，REPEATABLE READ / SERIALIZABLE 一律 fail-closed，不在函数内切换隔离级别、不假定 SECURITY DEFINER 改变隔离级别。既有行锁序与先取锁方决定先后的规则不变，无新死锁环。B2-2 归属二次验证（冻结项）未改动。
- **B3-1（schema USAGE 权限闭环）**：`aipm_timeline_fn` 显式获得 `goal_chat` 与 `core` schema USAGE（不扩大 PUBLIC、不授予应用/分诊角色成员资格、不可 SET ROLE）；0085 S12 A11 与 §4 D-7 扩展为基于真实 `pg_catalog`/ACL 的权限断言（角色属性、schema USAGE、成员资格、app 写权限/next_sequence/EXECUTE append、函数属主/SECURITY DEFINER/固定 search_path/无废弃 GUC 依赖、fn 最小权限与无多余权限）。Timeline 跨类型唯一性、严格追加总体架构、`{v,g,d,s,k}` 游标、Entry 不可变性与禁止物理删除、next_sequence 取号/回滚语义均未变。
- **未改产品语义/未决项**：HCI-01 V0.4 已接受语义、HTTP API 契约语义（本轮无需修改 HTTP-API-CONTRACT-CANDIDATE.md）、UI 交互语义、ODR、U-5/U-6 Owner 决策状态均未修改；关闭批次的已接受语义（仅阻止后续新增分诊，既有已提交决定继续有效，除非授权被撤销）保持不变，若控制会话/Owner 要改变该语义需另行裁决。**U-5、U-6 仍为待 Owner 决策事项**。

## 10. 修订轮 6 附记（2026-12-27；DEV-决策-031/032 同步，不重写 §6–§9 历史状态）

本节结论优先于 §3 上表修订轮 1–5 的「U-5/U-6 待 Owner 决策」与 OQ-04 的旧 React 唯一方向描述；§6–§9 保留为当时历史记录，不得再作为当前决策依据。权威来源为 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md) 与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)。

- **U-5（D32-1）**：唯一当前决策 = Option A：旧 Alpha 数据映射保留。删除「清空重建仍为 Owner 验收选项」等已失效候选表述；迁移前必须盘点并形成可恢复备份及恢复验证证据；旧 `inactive` Subject 逐行取得 Owner 授权分诊；不由旧状态或间接信号推断 abolished；批次关闭不使既有有效分诊失效，授权撤销使相关分诊失效；`legacy_inactive` 保持只读、不伪造 `abolished_at`。
- **U-6（D32-2）**：唯一当前决策 = Alpha 不提供引用移除、撤销或删除能力；不提供相应 API、UI 入口或等价隐式清理；引用创建后持续保留；引用不改变来源对象或消息所有权；不得新增引用删除状态或删除端点。
- **前端方向（D32-3）**：Vue 3 为唯一规划方向，`Idevance/ai-pm-frontend` 为 HCI-01 唯一规划前端仓库；React 仓库、PR #7、DEV-TASK-165/167 仅保留为历史背景，不得列为 Vue 3 实现依赖或能力证据。历史 React UI V2.0 候选保留并注明 superseded；当前 UI V2.1 候选位于 PR #70 分支（未合并、未获 Owner 接受，待复核），本轮仅提交复核建议与精确差异，不合并 PR #70。
- **契约与协议状态**：provider-owned HTTP 契约候选 = `DRAFT`（修订轮 6）；Owner 已接受 Backend baseline 固定 blob `fae469d8`（见 `OWNER-DESIGN-ACCEPTANCE-2026-12-27.md`），修订轮 6 新 blob 待项目控制会话/Owner 核对；中央 `protocol/IVP-AI-PM-HTTP-001.md` 当前仍为 Existing implementation inventory / route-level extraction pending 且本轮未修改；`IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` 仍为 `PROPOSAL / DRAFT`，未批准、未合并。
- **验证状态**：本轮未连接数据库、未执行任何 SQL/迁移/API/前端测试；全部 BT/CT/FT 断言仍为「已定义、尚未执行」。
