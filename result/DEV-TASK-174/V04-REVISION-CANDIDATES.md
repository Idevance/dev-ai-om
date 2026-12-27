# DEV-TASK-174 — 既有 HCI-01 规范 V0.4 对齐修订候选

- 日期：2026-12-27（修订轮 1：R5/R7；**修订轮 2：B3 统一时间线登记表与游标语义、B2 `legacy_inactive` 仅迁移存量只读**；**修订轮 6：同步 DEV-决策-032 D32-1/D32-2（U-5 Option A 映射保留、迁移前盘点与可恢复备份及恢复验证证据、legacy_inactive 只读保留；Alpha 不提供引用移除）**；记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)、[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)、[REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 6）；各文档的新版本正文以本文件为底稿，待项目控制会话评审与 Owner 设计验收后由控制会话按 dev-ai-om 规则整合落位；历史版本字节不变**
- 语义权威：HCI-01 V0.4 accepted candidate + ODR（见[冲突矩阵](V04-CONFLICT-MATRIX.md)头部引用）+ [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（U-5/U-6 已决）
- 每节对应冲突矩阵 C-xx 行；「重锚定」= 保留原规范约束力，仅替换消息流/归属/可见性载体。

## §A 独立领域模型候选要点（取代《独立领域模型 V0.1》，冲突 C-01）

核心对象集改为（物理承载见物理模型候选）：

1. **GoalChat**（聚合根）：OwnerScope（Product/Project XOR）+ OwnerId + Status（Active/Completed/Cancelled）+ WriteEpoch（异步写入栅栏代次，继承执行持久化契约 §5）。**无 CurrentSubjectId**；GoalChat 级不再持久化"当前 Subject"。
2. **GoalDiscussion**：GoalChat 一对一拥有；独立持久身份；不依附任何 Subject；**无 member_team**（OQ-05）；拥有自身 DiscussionSequence 空间。
3. **Subject**：属一个 GoalChat；`derived_from_subject_id` 可空（仅来源关系，无 fork 锚点，OQ-11）；Status 的 V0.4 生命周期仅 `active`/`abolished`；**迁移存量额外保留 `legacy_inactive`**——仅由 Owner 分诊台账（阶段 B，迁移 0084）对旧 `inactive` 行决策产生，是只读历史保留态，不是 V0.4 生命周期状态，不可被指针引用/不可废除/不可追加消息；不伪造 `abolished_at`（DEV-决策-032 D32-1：映射保留；逐行结果由 Owner 授权分诊决定，不由系统推断）；两个可为空的用户指针 `current_direction_child_subject_id` / `final_conclusion_child_subject_id`（仅指向本 GoalChat 内自己的 active 直接子分支，§5.4.3）；无 Root Subject；Name 用户控制（OQ-03）。
4. **SubjectDiscussion**：Subject 一对一拥有；Status 仅 `active`/`archived`；archived 事件 = 所属 Subject 成功废除，或迁移时 Owner 将旧 inactive 分诊为 `abolished`/`legacy_inactive`（`archived_at = 分诊 decided_at`，两类均为只读历史）。
5. **Message**：恰属一个 Discussion（goal 或 subject 二选一，物理上单表单归属列）；作者 User/Team/System；写入权威 Discussion 的统一 Sequence 空间（通过 `discussion_timeline_entry` 登记行分配；归属写入后不可变）。
6. **Explicit Context Reference**：来源 Discussion+Message 身份 → 目标 Discussion 的显式引用记录；不复制正文、不转移所有权；引用范围仅限同一 GoalChat 内（Alpha 边界，跨 GoalChat 引用仍走既有发现/授权契约）；引用条目在目标 Discussion 的**统一序列空间**中占号（与消息共用统一登记表 `discussion_timeline_entry` 的数据库级跨类型唯一序号，R5/B3，物理承载见 PM-15）；引用记录字段 `sequence` 与消息同义；引用创建后持续保留（DEV-决策-032 D32-2：Alpha 不提供引用移除/撤销/删除；不改变来源对象或消息所有权；不提供删除状态、端点或等价隐式清理）。
7. **Execution / Model Execution / Tool Invocation / Context Manifest / Output**：语义不变（执行模型与技术契约保留），归属键重锚定（见 §C/§D）。
8. **Goal**：五字段 + pending/confirmed 不变；与 GoalDiscussion 不建归属 FK（V0.4 §3.2）。

不变量映射：V0.4 I-01…I-28 逐条进入本候选与物理模型候选的约束列（见追溯矩阵）。

## §B 消息追加与 Discussion 可见性契约 V0.2 候选（取代 V0.1 正文，冲突 C-02）

以下为获接受后生效的规范语句（编号尽量沿用 V0.1 节位）：

**§1 原则**：保留 V0.1 §1 五项保证，替换表述：①每条原始消息只保存一份且产生时的 **Discussion** 归属不可变；②每个 Discussion 的可见历史 = 自有消息 + 被显式批准引用的来源条目，由服务端唯一确定；③引用边界稳定可验证，不依赖时间戳/随机 ID 推断；④消息写入、引用创建、Discussion 切换有明确一致性边界；⑤异步回复、工具调用、执行恢复始终绑定触发消息与源 Discussion；⑥UI、读取、模型上下文、工具执行共用同一服务端规则。

**§2 追加契约**：
- 2.1 权威来源：只有 GoalChat 服务端领域操作可向目标 Discussion 追加权威 Message；写入请求必须显式携带目标 Discussion 身份；客户端"当前 Discussion"只是交互状态，不是授权或归属依据；**不再要求绑定 SubjectId，改为绑定 DiscussionId**。
- 2.2 原子结果：①GoalChat 为 Active；②目标 Discussion 属于该 GoalChat 且可写（SubjectDiscussion 须 active 且所属 Subject 为 active；archived / `legacy_inactive` 对应 Discussion 拒绝；GoalDiscussion 随 GoalChat 终态关闭）；③分配该 Discussion 内唯一严格递增 Sequence（统一登记表 `discussion_timeline_entry`，在 Discussion 行锁下递增 `next_sequence`，同事务写登记行与消息行；跨类型唯一由数据库唯一约束保证）；④创建唯一 Message 并持久化；⑤需要 LLM 处理的用户消息在同一原子结果内建立 Execution。禁止部分成功（沿用 V0.1 §2.2 列表，替换载体）。
- 2.3 切换竞态：客户端提交携带其目标 Discussion 身份；服务端校验该 Discussion 仍有效可写；不匹配返回可恢复冲突，由用户重新提交；不得静默写入其他 Discussion（语义沿用，载体由 Subject 改 Discussion；旧 CurrentSubjectId 线性化检查随 U-1 决议取消持久化指针后不再需要）。
- 2.4 幂等：同一幂等身份+相同内容重试返回原成功结果；不同内容拒绝；失败不留半条消息或孤立执行；幂等键格式见 HTTP 契约候选。

**§3 Sequence**：Sequence 在**单个 Discussion 内**跨条目类型唯一严格递增不可复用（`message` 与 `context_reference` 两类条目共用一个数据库级唯一序号空间，由 `discussion_timeline_entry` 的 `(tenant_id, discussion_kind, discussion_id, sequence)` 唯一约束强制；只读登记不复制正文）；是服务端接受顺序的权威表达；因果仍靠 Execution 关联表达（保留 V0.1 §3.2 全部要求）。

**§4 可见性（整节替换；R5 修订；B3 同步）**：
- Discussion D 的可见集 `V(D) = Own(D) ∪ Refs(D)`；`Own(D)` 为 discussion_id=D 的全部消息；`Refs(D)` 为用户显式创建的引用记录所指向的来源消息条目，呈现时必须保留来源 Discussion/Message 身份，引用条目的序号字段为 `sequence`（目标 Discussion 统一序号）。引用记录**创建后持续保留**（DEV-决策-032 D32-2：Alpha 不提供引用移除/撤销/删除，不改变来源对象或消息所有权；来源不可删除，故 Refs(D) 无失效成员）。
- **无递归、无 Fork 截断、无 lineage 可见性**；派生边不产生任何可见性（V0.4 I-04/§5.1）。
- 同一消息可被多个 Discussion 显式引用，但原始记录只有一份，归属不变（V0.1 §4.2.6 语义在引用语境下保留）。
- 引用创建校验：来源与目标 Discussion 必须属于同一 GoalChat；来源消息已提交且确定 Sequence；引用记录创建后其来源身份不得被静默改写；引用只能由用户显式发起（或用户确认后由 AI 整理，范围不超出用户确认内容，V0.4 §4.3）。
- 旧 §4.4 Fork 创建校验整体删除（OQ-11）。

**§5 同一可见性规则（R5 修订；B3 同步）**：保留 V0.1 §5 全部「同一权威语义、禁止前端隐藏/混合读取/Worker 绕过」要求，适用对象改为 Discussion。分页在确定可见集上进行：**自有消息与引用条目共用同一 Discussion 统一序号空间**（两类条目均登记于 `discussion_timeline_entry`，数据库级跨类型唯一；排序键 `sequence ASC`），单一稳定序号游标覆盖两类条目（不透明游标编码/解码与 `kind` 过滤绑定见 HTTP 契约 §3.1）；呈现序 = 统一序号序（物理取号与唯一性见物理模型候选 PM-15）；并发新增只出现在游标之后，已返回页永不重排；按 `kind` 过滤后继续分页仍使用同一序号键集，不产生跳号/漏项。

**§6 Discussion 切换**：切换只改变客户端当前阅读/写入目标；验证目标 Discussion 属当前 GoalChat 且可访问；不修改任何既有 Message 归属/Sequence；不改变 Subject/Discussion 生命周期；不复制历史（保留 V0.1 §6.1/6.2 线性化要求）。

**§7 异步执行绑定**：触发绑定集合改为 GoalChatId + **SourceDiscussionId** + SourceUserMessageId + SourceMessageSequence + 执行开始时解析的可见集边界（**源 Discussion 统一 Sequence 上界——R5 统一序列空间下单一序号同时覆盖自有消息与引用条目**）+ Manifest 身份；Worker 不得重读"当前 Discussion"替换 SourceDiscussionId。回复归属源 Discussion；GoalChat 终态后不得写入（保留 V0.1 §7.2/7.3）。§7.4 同一 Subject 串行 → **同一 Discussion 串行**（沿用 V1 刻意简化，见冲突矩阵 U-2）。

**§8 失败重试**：重试沿用同一源消息与源 Discussion 及原上下文快照；GoalChat 终态后禁止恢复旧 Worker 追加讨论消息（保留）。

**§9 安全隔离**：Discussion 可见性是服务端强制领域边界；A 的私有消息不得经列表/搜索/摘要/上下文/工具结果/缓存泄漏到 B；跨 Discussion 显式引用不改变归属、不绕过授权；日志诊断不泄漏（保留全部要求，载体替换）。

**§10 不变量**：V0.1 十二条不变量按 §B 各节替换载体后全部保留；删除原不变量 4/5/7（Fork/lineage），替换为：引用记录的来源身份不可变且目标可验证；可见集由自有+显式引用唯一确定。

**§11 后续设计事项**：保留清单，删除「跨 Subject Explicit Adoption 完整交互」中已被 Output 补遗覆盖部分；新增「引用的分页/游标物理细节」指向物理模型候选。

## §C 独立交互执行模型 V0.2 候选要点（冲突 C-03）

- 保留：Execution=一条已追加用户消息触发的一轮团队处理；原子建立；一对一因果；Team Lead 统一协调；八角色职责契约；内部分析不进消息流；唯一最终团队回复；状态机（Queued/Running/Completed/Failed/Cancelled + Failed 限窗恢复）；取消语义；同 Discussion 串行；GoalChat 终态栅栏。
- 重锚定：§2.2 绑定集合 MainConversationId/SourceSubjectId → **SourceDiscussionId**（GoalDiscussion 或 SubjectDiscussion 皆可发起；GoalDiscussion 发起的 Execution 不属于任何 Subject，V0.4 §6.1）；§6 最终回复追加**源 Discussion**、归属源 Discussion、分配该 Discussion 的 Sequence；「Source Subject 已 Inactive 仍可追加」改为「**源 SubjectDiscussion 已 archived 仍可追加**——这是完成已接受交互的结果，不是向归档 Discussion 接受新用户输入；前提 GoalChat Active 且 Execution 未取消」。
- 新增（V0.4 §6.1）：废除守卫的判定对象 = 该 **Subject 所对应 SubjectDiscussion 关联**的在途 Execution（queued/running），详见物理模型候选废除事务。
- §8.4 旧实现禁用条款保留。

## §D 执行持久化与上下文清单技术契约 V0.2 候选要点（冲突 C-04）

- 保留全部：Execution 最小持久化字段表（载体列名替换：MainConversationId → SourceDiscussionId；SourceSubjectId → 并入 SourceDiscussionId 语义）、Model Execution/Tool Invocation 子记录、无事件溯源、原子接受、Worker 唤醒非权威、条件转换取得执行权、状态转换表、恢复规则、**WriteEpoch 终态写入栅栏（逐条保留）**、Context Manifest 定义/最小内容/不可变/重试/完整性。
- 重锚定：§1 「一个 GoalChat 只有一个 MainConversation」→ 「一个 GoalChat 恰有一个 GoalDiscussion，每个 Subject 恰有一个 SubjectDiscussion；Execution 绑定唯一源 Discussion」；§6.3 「消息集合必须遵循 Subject 可见性契约」→ 「遵循 Discussion 可见性契约 V0.2 §B（自有 + 显式引用）」；Manifest 的「跨 Subject 材料」→ 「跨 Discussion 引用材料：记录来源 Discussion/Message 身份及引用依据」。
- 新增（对齐 V0.4 §3.2 Context Manifest 行）：Manifest 记录所用 Discussion 消息引用与外部引用条目；保持不可变调用审计语义（原有要求已覆盖，仅术语统一）。
- DEV-TASK-168 已合并实现的 claim/lease/generation/budget/usage 挂 manifest/取消/唯一最终回复不变式保持；物理模型候选给出与 WriteEpoch 的兼容边界（同一 GoalChat 栅栏 + Execution 级 claim generation 双层）。

## §E Discussion Output 归属与生命周期补遗 V0.2 候选要点（冲突 C-06）

- 保留全部核心规则：owner 恒为 GoalChat；来源（provenance）不承担所有权；Goal-chat 终态不影响 Output；引用不复制不转移；四动作边界；跨 GoalChat 引用授权边界；不建立全局管理中心。
- 修订：
  1. §2「每个 Output 记录其来源 Subject，以及相关源 Message 引用」→「每个 Output 记录其来源 provenance：**来源 Discussion（GoalDiscussion 或 SubjectDiscussion）和/或来源 Subject**，以及相关源 Message 引用；provenance 不改变 owner（V0.4 §6.2，I-09）」。
  2. §3/§2 中 Subject「Active/Inactive」用语 → Subject「active/abolished」；「Subject 变为 Inactive 不删除…」→「Subject 被废除（abolished）或分支未被选择，均不删除、不隐藏、不转移其历史 Outputs；owner 仍为 GoalChat（V0.4 §6.2/AC-25）」。
  3. §5 首条「Subject fork 继承的是按 ForkMessageId 规则可见的 Message 历史；不自动复制 Outputs」→「**新建 Subject（含分支）零历史继承（OQ-02/OQ-11）；跨 Discussion 内容只能显式引用；派生不复制 Outputs**」。
  4. §5「来源归当前 Subject」→「来源 provenance 归当前 Discussion/Subject；owner 归当前 GoalChat」。
  5. AC 编号冲突处置：本补遗 AC-23…AC-27 在 V0.4 验收体系（AC-01…AC-32）中重排为 E-AC-01…E-AC-05（映射：AC-23→E-AC-01 Subject 废除不影响 Output；AC-24→E-AC-02 终态不失效；AC-25→E-AC-03 跨 GoalChat 引用不转移；AC-26→E-AC-04 新综合成果独立保留；AC-27→E-AC-05 派生不复制 Output），避免与 V0.4 AC-23（命名确认）撞号。
- 验收对齐：废除场景 owner 断言由 V0.4 AC-14/AC-25 承载（引用即可，不重复定义）。

## §F 开发交付要求与验收标准 V1.1 候选修订要点（冲突 C-09）

保持 V1.0 结构与验收基准定位，仅以下条款按 V0.4 修订（修订处标注）：

1. §1 交付目标「Subject Workspace」表述 → 「Goal-chat 工作区（当前 Discussion + 固定三区 Context Panel + Subject 详情抽屉，UI V2.0 候选）」。
2. §3.1 「系统自动创建 Goal-chat、MainConversation 和初始 Root Subject」→「系统自动创建 Goal-chat 及其唯一 GoalDiscussion（不创建任何 Root Subject）」。
3. §3.4 整节重写要点：Root Subject 自动建立 → 删除；派生 = 创建分支 Subject（来源关系，零继承）；「可见上下文」= 自有消息 + 显式引用；切换 = Discussion 切换；分支选择/恢复/废除交互遵循 UI V2.0 §6–§9。
4. §3.5 「Chat 与 Subject Workspace」→「当前 Discussion 时间线与 Context Panel/详情抽屉」；Domain Context/刷新语义原样保留（容器更换）。
5. §5 验收表重锚定：HCI-05（Subject 创建与切换 → Subject/分支创建与 Discussion 切换）；HCI-06（fork 边界 → 零继承 + 显式引用来源标识）；HCI-07（执行上下文固定 → SourceDiscussionId 固定）；HCI-08/09…13/14…24 原样保留；新增分支/废除/命名验收映射指向 V0.4 AC-19…AC-32 与 UI V2.0 AC-UI-2xx。
6. §7 规范性文档优先级追加：HCI-01 V0.4（accepted）+ ODR 为产品语义最高权威；本文与 V0.4 冲突时以 V0.4 为准。
7. 5.1 通用质量验收「历史、Subject 切换、分页」→「历史、Discussion 切换、分页」。

## §G Subject Context 与 Output 引用集成验收补遗 V0.2 候选要点（冲突 C-10）

- 保留：证据纪律三类证据（API/数据库/集成测试）、Figma 跳转不构成证据、十场景框架、合并门禁要求。
- §2.1 五项统一刷新重锚定：CurrentSubjectId → 当前 Discussion 身份（GoalDiscussion 或 SubjectDiscussion ID）；MainConversation 当前可见消息集合 → 当前 Discussion 可见集（自有 + 显式引用）；cognition_digest/Outputs/Workspace 三项保留（仅当当前为 SubjectDiscussion 时适用 cognition_digest；GoalDiscussion 时不适用，如实留空/隐藏）。
- §2.2 重写：删除 ParentSubjectId/ForkMessageId 边界表述 → 「每条消息恰属一个 Discussion；切换 Discussion 只呈现该 Discussion 自有消息与显式引用；引用条目保留来源标识」。
- IA 场景矩阵重排（IA 编号保留、语义重锚定）：
  - IA-01 Parent→Child→Parent → GoalDiscussion ↔ SubjectDiscussion 往返：各自只呈现自有+引用，互不含对方自有消息；
  - IA-02 ChildA→ChildD→ChildA → 两个 SubjectDiscussion 往返互不包含对方消息；
  - IA-03 派生前后的可见性 → 新建分支 Subject 零继承：读取其 Discussion 不含 GoalDiscussion/父 Discussion 任何历史（无自动继承）；显式引用后引用条目带来源标识且原归属不变；
  - IA-04 消息隔离 → 任意两个 Discussion 的自有消息集互斥；一消息仅归属一个 Discussion（DB 层 discussion 唯一归属约束证据）；
  - IA-05 保留：Execution SourceDiscussionId + 可见集边界在切换前后不变；回复仍写回源 Discussion；
  - IA-06…IA-10 保留原语义（Output 引用/保留/采纳/未保留不持久化/兄弟隔离），呈现容器按 Subject 详情抽屉。
- 证据映射补充：数据库证据字段名按物理模型候选（discussion 归属列、引用表、execution 源绑定列）。

## §H 设计基线 V0.2 候选修订要点（冲突 C-11）

1. §2.3 Subject 与上下文：派生可见性/fork 表述整节替换为 V0.4 §5.4 语义摘要（分支选择/恢复/指针）。
2. §2.4 Message 与派生可见性：整节替换为「Message 恰属一个 Discussion；无 lineage 可见性；显式引用规则」。
3. §2.6 团队协作：Subject 归属表述 → Discussion 归属表述。
4. 其余（Goal-chat 生命周期、Goal、跨 Subject 引用与采用、Workspace 与工作认知、Execution、OwnerScope、CUT、Outputs、跨 Goal-chat 发现、AC-35…37）保留；AC-04/AC-05 等含 fork 字样的场景按 V0.4 AC 对应项重写（详见追溯矩阵「设计基线 AC × V0.4 AC」对照）。

## 附：候选版本与落位建议（供控制会话整合时参考）

| 候选 | 建议落位 | 版本命名 |
|---|---|---|
| §A | docs/设计/ 新文档《HCI-01-Goal-chat-Domain-Model-领域模型-V0.2》或直接并入物理模型候选权威化 | V0.2 |
| §B | docs/设计/《HCI-01-Goal-chat-消息追加与Discussion可见性契约-V0.2》 | V0.2 |
| §C | docs/设计/《HCI-01-Goal-chat-独立交互执行模型-V0.2》 | V0.2 |
| §D | docs/设计/《HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.2》 | V0.2 |
| §E | docs/设计/《HCI-01-Discussion-Output归属与生命周期补遗-V0.2》 | V0.2 |
| §F | docs/设计/《HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.1》 | V1.1 |
| §G | docs/设计/《HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.2》 | V0.2 |
| §H | docs/设计/《HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.2》 | V0.2 |
| UI | result/DEV-TASK-174/UI-INTERACTION-SPEC-V2.0-CANDIDATE.md → docs/设计/ V2.0 | V2.0 |
