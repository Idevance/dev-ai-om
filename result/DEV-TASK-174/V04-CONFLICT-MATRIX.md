# DEV-TASK-174 — V0.4 与既有权威文档冲突矩阵

- 日期：2026-12-27
- 状态：**DRAFT — DEV-TASK-174 交付候选；待项目控制会话评审与 Owner 设计验收**
- 产品语义权威：HCI-01 V0.4 accepted candidate（blob `c7a42492b93a0b3c5539c52626ba736a57320341` @ commit `a9b115f94452170d81f761425f79fe93c5af2228`；现 live blob `331f752224e0f5ac849b6ea21ef606473287f8d4` @ `35cc5316517ffb7e487131a94d96d94a15c88118` 仅为验收后状态/清单更新）+ [Owner Decision Record](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md)（blob `cce8a78c94b18f0c20174a2ff8044e0a46aa8b20` @ `e3f1b8f4727a02f97f5ffd33482a841a7beef812`）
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
| C-05 | [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | OWNER-CONFIRMED，2026-12-22（实现授权不含） | §4 Goal Header「返回 Root Subject」；§5.1/§5.2/§6.2 MainConversation 共用 + Fork 可见性；§2.2 Workspace 三 Tab 绑定当前 Subject（V0.4/D-06 为固定三区 Context Panel + Subject 详情抽屉）；Active/Inactive 表述 | **Revise**（自然语言优先、Goal 确认、Subject 创建确认、创建后询问切换、Workspace 权威边界、Output 交互等保留；结构改为 V0.4 §8 固定三区 + 双 Discussion 导航 + 分支选择/恢复/废除/命名确认新交互） | [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md) |
| C-06 | [HCI-01 Discussion Output 归属与生命周期补遗 V0.1](../../docs/设计/HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md) | AI-APPROVED WITH CONDITIONS（DESIGN ONLY），2026-12-21 | §2/§5 「来源 Subject」单一定位；§5 首条「Subject fork 继承 ForkMessageId 规则可见历史」；In active/inactive 用语；AC-23 编号与 V0.4 AC-23（命名确认）撞号 | **Revise**（owner=GoalChat、provenance、引用不复制、四动作区分、生命周期解耦全部保留——与 V0.4 I-09 同向且被 V0.4 强化；fork 继承表述删除、来源扩展为 Discussion/Subject） | V04-REVISION-CANDIDATES.md §E Output 归属与生命周期补遗 V0.2 候选要点 |
| C-07 | [HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md) | Owner 已接受其产品语义（技术参考），2026-12-21 | §3 物理模型基于 main_conversation/current_subject_id/fork_message_id；§3.8 Goal 持久化、§4 可见性按 lineage | **Supersede**（作为技术参考被本任务物理模型候选取代；其 G-4 durable execution、G-5 provenance、G-6 handoff receipt 原则由新候选继承） | [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) |
| C-08 | DEV-TASK-115 S0 技术参考三件套：[S0-物理契约候选 V0.3](../DEV-TASK-115/S0-物理契约候选-V0.3.md)、[S0-API-DTO 契约候选 V0.1](../DEV-TASK-115/S0-API-DTO契约候选-V0.1.md)、[S0-postgresql-ddl-candidate V0.1](../DEV-TASK-115/S0-postgresql-ddl-candidate-V0.1.sql) | 设计参考（开发交付要求 §7 明示不要求照抄） | goal_chat schema（main_conversation 表、subject.fork_message_id、goal_chat.current_subject_id、status active/inactive）、旧 API 面 | **Supersede**（由本任务物理模型 + HTTP 契约候选取代；保留为历史参考） | 同上 + [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) |
| C-09 | [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) | OWNER-AUTHORIZED DEVELOPER HANDOFF，2026-12-21 | §3.1 「自动创建 MainConversation 和初始 Root Subject」；§3.4 Root Subject 自动建立 + fork 边界可见性；HCI-06 fork 表述；§5 HCI-06 验收按 fork | **Revise**（产品原则/Goal 确认/Output/交接/OwnerScope/质量验收保留；3.1/3.4/HCI-05/06/07 重锚定为 V0.4 Discussion 语义；验收矩阵由本任务追溯矩阵给出 V0.4 版映射） | V04-REVISION-CANDIDATES.md §F 开发交付要求 V1.1 候选修订要点 |
| C-10 | [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](../../docs/设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) | OWNER-DIRECTED，2026-12-22 | §2.1 CurrentSubjectId/MainConversation 可见集五项；§2.2 ParentSubjectId/ForkMessageId 边界；IA-01…IA-04 按 fork lineage 设计 | **Revise**（切换统一刷新五项 → 当前 Discussion 统一刷新；IA-01…IA-04 改为 Discussion 专属历史隔离场景；IA-05…IA-10 保留） | V04-REVISION-CANDIDATES.md §G 集成验收补遗 V0.2 候选要点 |
| C-11 | [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) | 上位产品基线（Owner 确认），2026-12-20 | §2.3/§2.4 Subject 派生 fork 可见性；§2.6 团队协作中 Subject 归属表述 | **Revise**（生命周期/Goal/Output/跨上下文发现/OwnerScope/AC-35…37 保留；派生可见性节由 V0.4 取代） | V04-REVISION-CANDIDATES.md §H 设计基线 V0.2 候选修订要点 |
| C-12 | [HCI-01 Goal-chat 桌面端交互讨论收敛补充 V0.1](../../docs/设计/HCI-01-Goal-chat-桌面端交互讨论收敛补充-V0.1.md) | 设计补充，2026-12-2x | §3.1 Goal-level Discussion 表述早于 V0.4 一等 Discussion 定名；§5 Discussion 导航含旧切换语义 | **Revise（轻）**（桌面布局/收起/Chat 交互保留；导航与 Goal 级讨论表述对齐 V0.4 §8.3） | UI-INTERACTION-SPEC-V2.0-CANDIDATE.md 附录：桌面端差异清单 |
| C-13 | [HCI-01 Goal-chat 1.0 Alpha Figma 设计交付 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md) + [前端实现准备 V0.2](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-Figma-前端实现准备-V0.2.md) | Owner 裁定 Frame 暂缓、规格直供 Alpha 实现（2026-12-23） | Frame 规格（如「15 - Context switch · Fork visibility boundary」）基于 fork 可见性/Root Subject/三 Tab | **Revise**（V0.4 对齐的交互规格以本任务 UI 候选为准；Figma Frame 落地需按 UI V2.0 候选重新对齐后另行授权） | UI-INTERACTION-SPEC-V2.0-CANDIDATE.md §14 Figma 影响说明 |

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
| K-09 | `protocol/IVP-AI-PM-HTTP-001.md` blob 8dd62214 | Existing-implementation inventory / 待路由级提取 | **Keep + 精确增量提案** | 本任务产出 §9 增量提案（Draft），不改中央文件；§8 注记「分支未合并前为分支态登记」已过时（PR #87 已于 2026-12-26 合并）——提请控制会话随增量提案一并修订 |

### 1.3 明确不受 V0.4 影响的文档

[实现准备设计 V0.1](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.1.md)（被 V0.2 取代的旧版）、[实现前架构设计 V0.1]、[设计整合基线 V0.1]、[跨文档一致性审查 V0.1 及各审查报告]、[Domain Context/Domain Object 可视化系列]、[Cognition 兼容性审查]、[认知变更候选材料接收契约]、[统一 Domain Object 集合成员契约]、[跨 Goal-chat 成果发现与复用交互补遗]、[内部模块部署边界决策补遗]、[人机交互与目标驱动协作架构 V0.3]（全局架构层）：**Keep / 历史层**，未发现与 V0.4 十二项裁决语义的正面冲突；其中含旧术语的措辞在各自文档下一次实质修订时统一，不在本任务逐份改写。

## 2. 跨文档裁决落实核对表

| V0.4/OQ 裁决 | 冲突处置编号 | 落点 |
|---|---|---|
| OQ-01 一等 Discussion / 三组 1:1 / Message 恰属一个 Discussion | C-01/C-02/C-05/C-07/C-08 | 物理模型 §表设计；可见性契约 V0.2 |
| OQ-02 不自动继承 + 显式引用保留所有权 | C-02/C-06/C-09/C-10/C-11 | 可见性契约 V0.2 §引用；API 引用端点；UI 引用呈现 |
| OQ-03 命名用户控制 | C-05/C-09 | UI V2.0 §命名确认；API 确认事实参数 |
| OQ-04 React 唯一方向 | C-05/C-13 | UI V2.0；后续 React 实现 Task |
| OQ-05 GoalDiscussion 无 member_team | C-01/C-02（K-03 边界澄清） | 物理模型（goal_discussion 无 member 列）；API 读面 |
| OQ-06 分支选择/恢复与生命周期正交 | C-02/C-05/C-10 | 物理模型（双指针列）；API 指针端点；UI 分支导航 |
| OQ-07 最终结论独立持久化 | 同上 | 同上 |
| OQ-08 当前方向持久化形态 | 同上 | 同上 |
| OQ-09 废除清除指针 | C-01/C-05 | 物理模型废除事务；UI 二次确认信息六项 |
| OQ-10 多层嵌套隔离 | 同上 | 物理模型（直接子级 CHECK/触发校验）；API 校验规则 |
| OQ-11 fork_anchor 放弃 | C-01/C-02/C-07/C-08 | 物理模型无 fork 列；派生 API 无锚点参数 |

## 3. 未决事项（Unresolved — 须 Owner/控制会话裁决，不得由本任务推断）

| # | 缺口 | 现状 | 影响 | 建议 |
|---|---|---|---|---|
| U-1 | 「当前 Discussion」是否需要服务端持久化（如 GoalChat 级 current_discussion_id，供重进恢复） | V0.4 仅定义交互目标概念（§4.1/§8.3）；旧模型有持久化 CurrentSubjectId；React shell 会话态为客户端态 | 物理 schema 是否含该列、API 是否暴露切换写端点 | 物理模型候选按「不持久化、写请求显式携带目标 Discussion、UI 客户端态记忆」设计；若 Owner 要求重进恢复再补列（增量迁移，低风险） |
| U-2 | 同一 Discussion 并发串行（每 Discussion 至多一个未完成 Execution）是否沿用旧「同一 Subject 串行」V1 简化 | 消息可见性 V0.1 §7.4/执行模型 §7.4 为 V0.1 刻意简化；V0.4 未重定义 | API 409 语义与 UI 发送禁用 | 候选按「沿用串行简化、重锚定到 Discussion」设计并显式标注为 V1 简化沿用；若 Owner 要并发再改 |
| U-3 | 废除/分支操作等用户专属操作的 REST 身份判定口径：人类 active 身份（DEV-TASK-168 cancel 先例 = OwnerScope + active human）是否直接复用 | DEV-TASK-168 取消端点已确立「OwnerScope + active human」先例 | API 授权列 | 候选沿用该先例并逐端点列明；不新增身份机制 |
| U-4 | abolished Subject 的归档 Discussion 历史读取入口形态（V0.4 NIT-4 要求只读历史可追溯） | V0.4 §4.4.7 只定义只读性 | UI/API 读面 | 候选按「同一 Discussion 读端点按 archived 状态只读放行」设计；满足 NIT-4 |
| U-5 | 10.1.1.20 alpha 环境 goal-chat 旧表（0076–0078/0083）中是否存在需保留的业务数据 | alpha 为 Owner 声明 TEST 环境（部署登记）；V0.4 D-02/D-03 声明无历史数据迁移需求 | Migration 重建策略的数据处置 | 物理模型候选提供 rebuild 方案 + 明确「丢弃 alpha goal-chat 测试数据」为 Owner 知情点；不自行执行 |
| U-6 | 显式引用的移除/撤销语义 | V0.4 仅定义引用由用户显式发起、保留来源身份；未定义移除 | 引用表是否含 removed_at、UI 是否提供移除入口、模型上下文是否还纳入已移除引用 | 候选按「创建后持久存在」设计；移除能力须 Owner 决策后增量补充 |

## 4. 矩阵完备性声明

- 覆盖：docs/设计/ 下 HCI-01 全部 45 份文档按标题逐一经 §1.1/§1.2/§1.3 三类归类（1.1 十三类冲突逐条实读正文；1.2/1.3 至少实读标题结构+关键节）；DEV-TASK-115/165/168 result 交付物按引用关系核对。
- 局限：§1.3 类文档为结构级核对（标题+抽样节），未逐字通读；如后续评审发现其中某份含实质 V0.4 冲突，按本矩阵同规则补录处置行即可，不构成方法缺陷。
