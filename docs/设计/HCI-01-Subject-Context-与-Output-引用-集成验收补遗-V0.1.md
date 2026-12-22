# HCI-01 Goal-chat Subject Context 与 Output 引用集成验收补遗 V0.1

- 日期：2026-12-22
- 来源：Owner 于 2026-12-22 提供的验收补充要求（原文见 §2，逐字登记）
- 关联任务：DEV-TASK-115（开发交付包）、DEV-TASK-116（前端实现）、DEV-TASK-117（Figma UI 设计）；ai-pm 后端 S1–S5（PR #81，Open；补测 PR #82，Open）
- 状态：**OWNER-DIRECTED — 集成验收补充；AI 登记整理，不改写上位验收基准**
- 上位基线：[HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)（OWNER-AUTHORIZED DEVELOPER HANDOFF，2026-12-21）
- 适用范围：Goal-chat 1.0 Alpha 全部实现与验收线（后端、前端、UI 设计）

## 1. 目的与地位

本补遗登记 Owner 对 HCI-01 Goal-chat 1.0 Alpha 的集成验收补充要求，覆盖三块：

1. **Subject 切换的统一上下文更新语义**：切换必须作为一个操作统一更新当前 Subject 的全部工作面状态，禁止仅执行前端路由切换。
2. **消息历史边界与 Execution 上下文固定的重申**：既有领域契约的强制语义，作为集成验收证据项逐场景核验。
3. **Output 引用/保留/采纳三动作独立性与跨 Subject 切换行为**，以及十个强制集成验收场景与证据纪律。

与 V1.0 的关系：**V1.0 §5（HCI-01…HCI-24）仍是唯一产品验收基准，其「以用户可观察行为判断通过标准」的定位不变；本补遗不改变任何通过标准，而是在证据侧叠加要求**——集成验收必须以 API 响应、数据库记录及集成测试为证据；Figma 页面跳转/原型交互不构成验收证据。V1.0 §5.2 的自动化测试、可运行演示与截图证据要求继续适用，并被本补遗的 API/数据库级证据要求细化。

## 2. Owner 原文（逐字登记，2026-12-22）

以下为 Owner 提供的补充要求原文，逐字保留，未作改写：

### 2.1 Subject 切换

每次切换必须统一更新当前 Subject 上下文：

- CurrentSubjectId
- Workspace 当前 Subject
- MainConversation 当前可见消息集合
- 当前 Subject 的 cognition_digest
- 当前 Subject 的 Outputs

不得仅执行前端路由切换。

### 2.2 消息历史边界

派生 Subject 必须遵循 ParentSubjectId 和 ForkMessageId：

- 派生时继承 ForkMessageId（含）之前按 lineage 可见的上下文。
- 派生后的消息只归属于派生后的 Subject。
- 切换回 Parent 时不得显示 Child 派生之后的消息。
- 切换到兄弟 Child 时不得显示其他 Child 的派生后消息。

所有消息仍属于同一个 MainConversation，不建立独立 Conversation 或 Branch 实体。

### 2.3 Execution 上下文

已启动 Execution 必须保留启动时绑定的：

- SourceSubjectId
- 可见历史边界

切换 CurrentSubjectId 不得改变运行中 Execution 的上下文。

### 2.4 Output 动作

引用、保留、采纳必须是三个独立动作。

- 引用：建立当前讨论对 Output 的引用关系。
- 保留：建立当前 Subject 对 Output 的明确保留关系。
- 采纳：记录用户对 Output 的采用意图及归属 Subject。

不得因引用、保留或采纳而自动复制 Output 到 Parent 或其他 Child。

Subject 派生也不得自动复制 Outputs。

### 2.5 验收要求

至少覆盖：

1. Parent → Child A → Parent。
2. Child A → Child D → Child A。
3. Parent 在 Child 派生前后的消息可见性。
4. Child A 与 Child D 的消息隔离。
5. 切换 Subject 时运行中 Execution 的上下文保持。
6. Output 引用后切换 Subject。
7. Output 保留后切换 Subject。
8. Output 采纳后切换 Subject。
9. 未保留的 Output 不得被误认为持久化。
10. 兄弟 Child 不得因一个 Child 的 Output 操作而发生状态变化。

验收必须以 API、数据库记录及集成测试为证据，不能仅凭 Figma 页面跳转通过。

## 3. 与既有设计基线的对照分类（AI 登记整理）

本节为 AI 依据现有权威文档逐条核对后的分类，供实现与测试定位；权威语义以所引文档为准。

| 补充条款 | 分类 | 权威依据 |
|---|---|---|
| §2.1 切换统一更新五项上下文；不得仅前端路由切换 | 语义已设计；**「五项作为一个切换操作统一刷新」为新增集成验收要求** | [消息追加与 Subject 可见性契约 V0.1](HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md) §6（切换行为与线性化；切换不复制历史）；[UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) §7.2（Workspace 数据源为 cognition_digest）；V1.0 §3.5/§3.6；HCI-05/11。可见性契约 §5 已禁止「仅在前端隐藏/过滤」，本补充将「切换 = 服务端状态 + Workspace/消息集/cognition_digest/Outputs 全面呈现刷新」明确为验收项 |
| §2.2 消息历史边界（ParentSubjectId/ForkMessageId、派生后归属、回 Parent 不见 Child 派生后消息、兄弟隔离、单一 MainConversation） | **已设计（重申为验收证据项）** | 可见性契约 §4（V(S) 递归规则）、§4.2 解释 3/5、§10 不变量 1/7；V1.0 §3.4；HCI-05/06。「不建立独立 Conversation 或 Branch 实体」与领域模型一致（Subject 不是 Conversation/Branch） |
| §2.3 Execution 上下文绑定（SourceSubjectId + 可见历史边界；切换不影响运行中 Execution） | **已设计（重申为验收证据项）** | 可见性契约 §7.1（触发绑定）、§7.2（回复归属）、§7.3（历史快照）；V1.0 §3.4；HCI-07 |
| §2.4 Output 三动作独立；不自动复制到 Parent 或其他 Child；派生不复制 Outputs | **已设计（重申为验收证据项）** | [Discussion Output 归属与生命周期补遗 V0.1](HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md) §4/§5/§6 + AC-25/26/27；[Workspace 交互设计补遗 V0.1](HCI-01-Discussion-Output-Workspace交互设计补遗-V0.1.md) §4；V1.0 §3.6/§3.7；HCI-12/13 |
| §2.5 十场景 + 证据纪律（API/数据库/集成测试；Figma 跳转不算） | **新增（集成验收场景集与证据纪律）** | 本补遗新增。V1.0 §5.2 已要求自动化测试与演示证据；本补充将其细化为 API/数据库级证据，并明确 Figma 原型跳转不构成验收证据 |

结论：**本补遗与现有基线无语义冲突**，属「已设计语义的验收证据化 + 十个显式集成场景 + 证据纪律收紧」。实现不需要新增产品语义，只需要按 §4 场景补齐集成级证据。

## 4. 集成验收场景矩阵（AI 整理，标识符 IA-01…IA-10 为登记用途新分配）

Owner 原文未编号；为满足可追溯与测试映射要求，按原文顺序分配 IA-01…IA-10 标识。每个场景的证据必须同时包含三类：**(a) API 响应证据**（切换/读取接口实际返回）、**(b) 数据库记录证据**（消息 SubjectId/Sequence、Subject lineage 的 ParentSubjectId/ForkMessageId、Output 引用/保留/采纳关系记录、Execution 绑定字段）、**(c) 集成测试**（可重复执行的自动化测试）。仅前端路由跳转或 Figma 原型点击不构成任一场景的通过证据。

| ID | 场景（Owner 原文） | 必须证明的领域事实 | 既有验收映射 |
|---|---|---|---|
| IA-01 | Parent → Child A → Parent | 切回 Parent 后，Child A 派生之后追加的消息不出现在 Parent 的可见消息集合；Parent 自身消息与可见集不受派生/回切影响 | 可见性契约 §4.2.3/§6；HCI-06 延伸（往返） |
| IA-02 | Child A → Child D → Child A | A、D 互为兄弟（均为 Parent 的子 Subject，见注）时，双向切换往返后两者的可见消息集合互不包含对方的派生后消息 | 可见性契约 §4.2.5；HCI-06 延伸（兄弟往返） |
| IA-03 | Parent 在 Child 派生前后的消息可见性 | Parent 派生前后持续可见自身全部消息；Child 仅可见 ForkMessageId（含）之前的 Parent 可见历史 | 可见性契约 §4.1/§4.2；HCI-06 |
| IA-04 | Child A 与 Child D 的消息隔离 | A 的消息不出现在 D 的可见集合，反之亦然；一条消息仅归属一个产生时 Subject | 可见性契约 §4.2.5、§9、§10 不变量 1；HCI-06 |
| IA-05 | 切换 Subject 时运行中 Execution 的上下文保持 | Execution 记录的 SourceSubjectId 与启动时可见历史边界字段在切换前后不变；回复仍归属原 Subject | 可见性契约 §7.2/§7.3；HCI-07 |
| IA-06 | Output 引用后切换 Subject | 引用关系记录持久且归属正确；切换后原 Subject 与目标 Subject 各自的 Workspace 呈现符合各自可见性；引用不复制 Output、不改变归属 | Output 补遗 §4/§6；Workspace 补遗 §4；HCI-11/12 延伸 |
| IA-07 | Output 保留后切换 Subject | 保留关系持久；切换后保留关系仍归来源 Subject，目标 Subject 不因切换获得该 Output 的保留关系 | Output 补遗 §2/§3；V1.0 §3.6；HCI-11 延伸 |
| IA-08 | Output 采纳后切换 Subject | 采纳记录（用户采用意图及归属 Subject）持久且 Subject 归属正确；切换不传播采纳状态 | Output 补遗 §6.3；Workspace 补遗 §4；HCI-12 延伸 |
| IA-09 | 未保留的 Output 不得被误认为持久化 | 仅被引用/草稿态的 Output 不产生保留关系记录；Workspace/API/数据库三层均不得将其呈现或存储为已保留 Output | Workspace 补遗 §2.5 + AC-18；HCI-09 |
| IA-10 | 兄弟 Child 不因一个 Child 的 Output 操作而发生状态变化 | 对 Child A 的引用/保留/采纳操作在数据库与 API 层面不产生任何作用于 Child D 的记录或状态变化 | Output 补遗 §4/§5 + AC-25/27 延伸 |

**注（IA-02/IA-04/IA-10 中 Child D 的地位）**：Owner 原文未定义 D 的派生关系；按场景 10「兄弟 Child」的语境，测试设计应将 Child D 固定为与 Child A 同属 Parent 的兄弟 Subject（Parent → {Child A, Child D}）。测试计划落地时如采用其他 lineage（如 D 为 A 的子代），须在测试设计中显式标注并说明仍满足本补遗语义。

## 5. 证据纪律（对实现线的适用）

1. **后端（ai-pm PR #81 及其后续）**：IA-01…IA-10 的 API 与数据库证据以 PR #81（及补测 PR #82）的可运行实例 + 迁移后数据库为准；集成测试须可在本地/CI 重复执行。PR #82 已有的 26 例覆盖若未触及十场景，须增补对应集成测试；已覆盖项须在映射表中显式对应。
2. **前端（DEV-TASK-116）**：R1 差距审计与场景→测试映射表必须覆盖 IA-01…IA-10 中前端可观察面（切换五项统一刷新、呈现层不自行过滤、状态以后端返回为准）；证据类别按 DEV-TASK-116 §4 R3 三级标注。前端不得以组件测试或 stub 证据替代后端集成证据（IA 场景的通过证据以 (a)(b)(c) 三类齐全为准）。
3. **Figma（DEV-TASK-117）**：Figma 页面跳转、可点击原型与原型内模拟成功，不构成 IA-01…IA-10 或 HCI-01…HCI-24 的任何验收证据；DEV-TASK-117 交付物的用途是交互表达与评审，不是验收。
4. **合并与验收门禁**：PR #81、PR #82、前端 PR 的合并评审与 Owner 最终验收，应核对十场景映射表及三类证据；映射缺失或证据类别不齐的项不得标注为通过。

## 6. 非目标

- 不改变 V1.0 §5 任何通过标准、产品语义或 Alpha 范围；不引入第二套验收基准。
- 不定义物理 schema、API 路由或测试框架选型；数据库记录证据指「可从权威持久化层查询到对应关系/字段」，不规定表名或结构。
- 本补遗本身不构成新的实现授权；对在途交付（PR #81/#82、DEV-TASK-116）它收紧证据要求，不扩大范围。
- 不为 Alpha 增加引用/保留/采纳之外的新 Output 动作（如版本、审批、同步）。
