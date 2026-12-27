# HCI-01 Goal-chat / Discussion 领域模型与交互协调设计 V0.4

- 日期：2026-12-27
- 状态：**DESIGN CANDIDATE V0.4 — ChatGPT 直接设计评审完成（PASS WITH CONDITIONS）；待 Owner Design Acceptance；不构成实现授权**
- 任务：DEV-TASK-173（[GitHub Issue #63](https://github.com/Idevance/dev-ai-om/issues/63)）
- 精确来源基线：V0.3 accepted candidate commit `236a6153203aab8647ac760277f4fdefaad18d23`；V0.3 blob `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`（不可变）
- V0.2 source blob：89d982c169cf58de893a82864d95787ec4dd2252（不可变历史候选）
- V0.1 source blob：940db5e00603741988ac1a478728a66342f6c3c6（不可变历史候选）
- Owner 决策记录（DEV-TASK-173）：[OWNER-DECISION-RECORD.md](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md)
- 前序独立复审：DEV-TASK-171 **PASS**（0 BLOCKER / 0 MAJOR / 2 MINOR / 4 NIT），[报告](../../result/DEV-TASK-171/INDEPENDENT-DESIGN-REVIEW-REPORT.md)
- 追溯矩阵：[OQ-01…OQ-11 → 原始 ODC-01…ODC-12](../../result/DEV-TASK-173/OQ-TO-ODC-TRACEABILITY-MATRIX.md)

> **版本与权威性声明**：V0.4 是基于已接受 V0.3 形成的独立新候选，不覆盖、不改写 V0.1、V0.2 或 V0.3。V0.4 继承 V0.3 已落实的 OQ-01…OQ-06，并落实 [DEV-TASK-173 Owner Decision Record](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md) 对 OQ-07…OQ-11 的五项裁决；修复 DEV-TASK-172 MINOR-1，并处理 NIT-1/NIT-2。本文不授权任何实现、迁移、代码、API、协议或部署工作。文中设计候选、建议、假设均不等同于 Owner 决策。本文不授权修改任何实现仓库、代码、数据库、Migration、API 实现、协议、Prompt、Worker、Provider、配置或 Runtime，不授权实现任务、合并、发布或部署，也不授权删除 Vue 仓库或任何前端代码变更。

## 0. 阅读指引与证据纪律

### 0.1 本版解决的问题

V0.2 完成 Root Subject 退役、一等 Discussion 实体、独立历史与废除语义的统一建模，并将 OQ-01…OQ-06 提交 Owner。DEV-TASK-171 独立复审 PASS 后，Owner 于 2026-12-27 对六项问题逐项裁决（记录于 DEV-TASK-172 Owner Decision Record）：

1. OQ-01（原 ODC-01）：一等 Discussion 模型正式接受，关闭。
2. OQ-02（原 ODC-05）：新 Subject 不自动继承 GoalDiscussion 历史；显式引用保留所有权。
3. OQ-03（原 ODC-10）：Goal/Subject Name 由用户最终控制，AI 建议须确认后才能成为正式名称。
4. OQ-04（原 ODC-11）：Vue 前端放弃；React 是唯一后续前端方向。
5. OQ-05（原 ODC-12）：GoalDiscussion 不设置 member_team。
6. OQ-06：Subject 分支选择与恢复——选择是独立于生命周期的用户维度，未选分支保留且可恢复。

V0.3 已落实 OQ-01…OQ-06。V0.4 在此基础上落实 Owner 对 OQ-07…OQ-11 的裁决，并修复 DEV-TASK-172 独立复审 MINOR-1、澄清 NIT-1/NIT-2；所有裁决进入规范正文、状态/关系定义、交互规则、验收标准及追溯矩阵。

### 0.2 证据标签

| 标签 | 含义 |
|---|---|
| 【Owner 已确认】 | Owner Decision Record（DEV-TASK-172/173）或前序决策记录明确记载的裁决；按原意落实 |
| 【Owner 已表达·边界未定】 | Owner 已表达方向或结果，但细节没有被明确回答；不得扩大解释 |
| 【设计候选】 | 为使领域描述可读而提出的模型表达；不自动成为产品决策 |
| 【设计假设】 | 当前用于说明概念的假设；需要 Owner 确认后方可成为约束 |
| 【待 Owner 决定】 | 现有证据不足，保留问题，不以推荐方案替代裁决 |
| 【非本任务范围】 | 实现、迁移、协议落地或运行时细节；不得在本任务执行 |

### 0.3 标识符规则

- D-01…D-12 仅表示 DEV-TASK-171 轮 Owner Review 聊天决策编号。
- ODC-01…ODC-12 仅表示 HCI-01 V0.1 §14 原始设计决策编号。两组编号不可互换；原始 ODC 的标题、问题和编号保持不变，本版只更新其处置状态。
- Owner 在 DEV-TASK-172 轮裁决的 **OQ-01…OQ-05** 与 V0.2 §14 提出的 OQ-01…OQ-05 主题一一对应（Owner 回答沿用了 V0.2 的问题编号）。
- **OQ-06 编号冲突警示**：V0.2 §14 OQ-06 的主题是"'最终只有一个结论'的产品表达"，Owner 未回答该问题，本版将其承继为新编号 OQ-07；Owner 在 DEV-TASK-172 轮裁决的 OQ-06 是一个**不同问题**——"Subject 分支选择与恢复"。两个 OQ-06 不得混淆，详见 §14。
- 本版新增问题编号从 OQ-07 起；OQ-07…OQ-11 已由 Owner 裁决并在 V0.4 中关闭。
- 原始 ODC-05、ODC-10、ODC-11、ODC-12 由 Owner 裁决正式关闭；关闭仅依据 DEV-TASK-172 Owner Decision Record 的精确语义，不引入该记录之外的推论。

## 1. 目标、范围与非目标

### 1.1 目标

1. GoalChat 拥有独立的 GoalDiscussion；GoalDiscussion 与 GoalChat 为一对一关系【Owner 已确认，OQ-01】。
2. 每个 Subject 拥有自己的 SubjectDiscussion；不同探索方向的消息历史互相独立【Owner 已确认，OQ-01】。
3. 每条 Message 在物理上且仅归属于一个 Discussion【Owner 已确认，OQ-01】。
4. 新建 Subject（含分支 Subject）不自动继承 GoalDiscussion 历史；GoalDiscussion 消息只能以显式引用进入 Subject 上下文，所有权不转移【Owner 已确认，OQ-02】。
5. 正式 Goal/Subject Name 只能经用户确认建立或变更；AI 建议不自动生效【Owner 已确认，OQ-03】。
6. 前端方向为 React 唯一；Vue 已放弃【Owner 已确认，OQ-04】。
7. GoalDiscussion 不设置 member_team；团队成员关系由具体 Subject 或执行工作对象管理【Owner 已确认，OQ-05】。
8. Subject 分支选择与恢复是用户控制、独立于生命周期的维度；未选分支保留且可恢复【Owner 已确认，OQ-06】。
9. Subject abolished 与 SubjectDiscussion archived 建模为不同实体的不同状态；废除操作保持用户权限、二次确认、在途 Execution 守卫、不可逆和历史保留规则【Owner 已确认，D-07…D-11，本版不变】。
10. Workspace 保持固定三区 Context Panel，Subject 详情通过抽屉/子面板展示【Owner 已确认，D-06，本版不变】。
11. Output 权威归属始终为 GoalChat；Subject 选择、取消选择、分支恢复或废除均不改变 Output 所有权【Owner 已确认；MINOR-2 强制整改】。
12. 对 Execution、状态机、时序和验收使用同一套 Discussion 与分支选择语义。

### 1.2 非目标

- 不定义 GoalChat 自身 Active / Completed / Cancelled 生命周期的新规则。
- 不定义 CUT 交接、跨 GoalChat 发现/复用或全局 Shell 的新契约。
- 不定义移动端。
- 不定义分支选择的自动级联、自动废除、自动恢复或跨层级推导规则；OQ-09/OQ-10 已裁决不级联，具体规则见 §5.4 与 §14.2。
- 不提供数据库 Migration、可执行 API Schema、代码、协议或部署方案。
- 不授权删除 Vue 仓库、修改任何前端实现或执行前后端代码变更（OQ-04 是产品方向决策）。
- 不定义具体数据库字段、表结构、Migration、HTTP 路径或可执行 API Schema；只定义领域语义与可验证契约。

## 2. Owner 决策落实摘要

### 2.1 DEV-TASK-171 轮聊天决策（D-01…D-12，V0.2 已落实，本版保持）

| 聊天决策 | 落实要点 |
|---|---|
| D-01 | 一等 Discussion；GoalDiscussion 与 GoalChat 1:1；Message 由 Discussion 拥有（经 OQ-01 正式关闭） |
| D-02/D-03 | 无历史数据、无迁移；Root Subject 整体退出目标模型 |
| D-04 | 保留 Subject 派生；只表示来源关系 |
| D-05 | 不同探索方向独立讨论历史；可引用来源 Subject 讨论作为上下文；不合并消息历史 |
| D-06 | Context Panel 固定三区；Subject 详情抽屉/子面板 |
| D-07 | queued/running Execution 阻止废除；不自动取消 |
| D-08 | Subject abolished 与 SubjectDiscussion archived 分离 |
| D-09 | abolished 不可逆；重新探索新建 Subject |
| D-10 | 只有用户可废除；AI 只能建议 |
| D-11 | 二次明确确认；界面展示不可逆、历史保留、在途限制 |
| D-12 | 最终 Subject 由用户选择；AI 可比较、推荐、整理；选择不自动废除其他 Subject（表达方式已由 OQ-07 后续裁决明确，见 §5.2/§14.2） |

### 2.2 DEV-TASK-172 轮 Owner 裁决（OQ-01…OQ-06，本版新落实）

| Owner 裁决 | 决定 | 本版落实 |
|---|---|---|
| OQ-01（原 ODC-01） | ACCEPT — CLOSED：一等 Discussion 实体；GoalChat↔GoalDiscussion 1:1；Subject↔SubjectDiscussion 1:1；每条 Message 恰属一个 Discussion；不复用 Root Subject 作 Goal 级锚点 | §3、§4.1；D-01 Option A 映射保留说明就此解除（§4.1） |
| OQ-02（原 ODC-05） | ACCEPT — CLOSED：新建 Subject 不自动继承 GoalDiscussion 历史；允许显式引用；引用不复制、不转移所有权；UI/上下文区分自有消息与外部引用；Subject 创建不静默扩大上下文范围 | §4.3、§4.4、§9.6、I-07/I-23、AC-07 |
| OQ-03（原 ODC-10） | ACCEPT — CLOSED：Goal Name 与 Subject Name 由用户最终控制；AI 可建议；正式名称建立/修改须用户确认；AI 不得自行将建议变为正式名称 | §3.4、§8.5、§9.7、I-21、AC-23 |
| OQ-04（原 ODC-11） | ACCEPT — CLOSED：Vue 前端放弃；React 是唯一后续前端方向；不设计 Vue 冻结维护、双端兼容或双端迁移策略；不授权删除仓库或代码变更 | §1.1 目标 6、§8.6、AC-26 |
| OQ-05（原 ODC-12） | ACCEPT — CLOSED：GoalDiscussion 不设置 member_team；团队成员关系由具体 Subject 或执行工作对象管理；不引入 GoalDiscussion 层级团队权限继承 | §6.1、§11.1、I-22、AC-24 |
| OQ-06 | ACCEPTED：Subject 可有多个子分支；用户可选择子分支为当前探索方向；选择不永久废除其他同级分支；未选分支保留并可恢复沿用原 Subject 与原 Discussion；不新增 Subject 生命周期状态表示分支选择；分支选择与生命周期/废除是独立维度；选择与恢复仅由用户执行；不推导自动级联 | §5.4、§7.7、§8.5、§9.4/9.5、I-18/I-19/I-20、AC-19…AC-22；当前方向、最终结论、废除清理与多层嵌套的进一步裁决见 OQ-07…OQ-10（§5.4、§14.2） |

## 3. 领域实体与关系

### 3.1 目标模型

~~~mermaid
erDiagram
    GOAL_CHAT ||--|| GOAL_DISCUSSION : owns
    GOAL_CHAT ||--o{ GOAL : contains
    GOAL_CHAT ||--o{ SUBJECT : contains
    SUBJECT ||--|| SUBJECT_DISCUSSION : owns
    SUBJECT o|--o{ SUBJECT : derives_from
    GOAL_DISCUSSION ||--o{ MESSAGE : owns
    SUBJECT_DISCUSSION ||--o{ MESSAGE : owns
    GOAL_DISCUSSION ||--o{ EXECUTION : source_of
    SUBJECT_DISCUSSION ||--o{ EXECUTION : source_of
    GOAL_CHAT ||--o{ OUTPUT : owns
    EXECUTION o|--o{ OUTPUT : produces
    GOAL_DISCUSSION o|--o{ OUTPUT : provenance
    SUBJECT_DISCUSSION o|--o{ OUTPUT : provenance
    SUBJECT o|--o{ OUTPUT : provenance
~~~

图中分别列出 GoalDiscussion 与 SubjectDiscussion；每条 Message 在两类 Discussion 中择一归属，不存在第三种可实例化的通用 Discussion 记录。本版按 DEV-TASK-171 NIT-1 处置补充 SUBJECT→OUTPUT 的 provenance 边，使图示与 §3.2/§11.1"来源可为 Subject"的正文一致；EXECUTION→OUTPUT 基数仍为示意，精确基数按既有 Output 权威文档核对（NIT-2 处置，见 §6.2）。

**分支选择不在本图新增实体或边**：分支 Subject 是经既有 derives_from 派生边的子 Subject（§5.4），"当前方向"是父 Subject 范围内的选择维度，不是新的领域实体；当前方向与最终结论的独立持久化已由 OQ-07/OQ-08 裁决并规范于 §5.4.3。本图是概念 ER 图，不绘制这两个选择维度的指针属性。

### 3.2 实体职责

| 实体 | 职责 | 身份与关系 |
|---|---|---|
| GoalChat | Goal 讨论空间聚合根，承载 Goal 与多个探索 Subject | 与唯一 GoalDiscussion 一对一；Output 的权威 owner |
| Goal | GoalChat 内部目标对象，沿用既有五字段及 pending/confirmed 语义；一个 GoalChat 可有关联 Goal 记录，Goal 与 GoalDiscussion 不建立归属 FK，多个 Goal 记录共享该 GoalChat 的 GoalDiscussion | 关系语义沿用 V0.1 §5.3 A4；本版不修改 Goal 字段或生命周期；Goal Name 用户控制（§3.4） |
| GoalDiscussion | Goal 层面的讨论历史与上下文边界 | 由 GoalChat 拥有；不属于任何 Subject；**不设置 member_team**（OQ-05） |
| Subject | 一个探索方向/解决问题的方法 | 属于一个 GoalChat；可记录来源 Subject；派生不是 Discussion 关系；可为父 Subject 提供子分支（§5.4）；Name 用户控制（§3.4） |
| SubjectDiscussion | 一个 Subject 自己的讨论历史 | 与一个 Subject 一对一；拥有该方向的消息 |
| Message | 用户、AI 或协作成员产生的讨论消息 | 必须且仅属于一个 Discussion；归属写入后不可因切换视图而改变 |
| Execution | 由某条 Discussion 中的源消息触发的执行 | 绑定源 Discussion 与源消息；结果回到源 Discussion |
| Output | GoalChat 范围内保留的成果 | GoalChat 是权威 owner；来源 Discussion/Subject 是 provenance，不改变 owner（§6.2，MINOR-2 整改） |
| Context Manifest | 一次模型调用实际使用的上下文清单 | 记录所用 Discussion 消息引用与外部引用条目；保持不可变调用审计语义 |

### 3.3 Root Subject 的目标模型处置

【Owner 已确认，D-02/D-03】

- 新模型不创建 Root Subject。
- Goal 级讨论由 GoalDiscussion 承担。
- 目标模型不保留 Root Subject 兼容实体、适配/映射层或双模型机制。
- 没有历史数据，因此不设计历史数据迁移。
- 这是目标模型决定，不是当前执行数据库删除或实现改造的授权。

### 3.4 Name 所有权与命名确认

【Owner 已确认，OQ-03 / 原 ODC-10】

- Goal Name 与 Subject Name 均由用户最终控制。
- AI 可以提出命名建议；建议仅以建议形态存在，标识为建议。
- 创建或修改正式名称必须获得用户确认；用户本人直接输入的名称即用户确认。
- AI 不得自行将建议名称变成正式名称，不得在未经用户确认的情况下修改既有 Goal/Subject 的正式名称。
- AI 建议被用户采纳时，由用户执行确认动作后生效；生效来源是用户确认，不是 AI 建议。
- 命名确认的交互时序见 §9.7；呈现边界见 §8.5。
- 命名操作的审计记录属于既有审计任务范围（V0.1 §14 非 ODC 动作 1），本版不定义审计 schema。

## 4. Discussion 身份、消息归属与上下文边界

### 4.1 Discussion 身份

【Owner 已确认，OQ-01 / 原 ODC-01 正式关闭】

- 一个 GoalChat 对应且仅对应一个 GoalDiscussion。
- 一个 Subject 对应且仅对应一个 SubjectDiscussion。
- 每个 Discussion 有独立持久身份。
- 每条 Message 物理归属于且仅归属于一个 Discussion。
- GoalDiscussion 与 SubjectDiscussion 不共享消息时间线。
- 切换当前 Discussion 只改变当前阅读/写入目标，不改变任何既有消息归属。

**D-01 Option A 映射保留说明的解除**：V0.2 曾保留"先前助手将选项映射描述为待确认"的注记，并因此不将原始 ODC-01 登记为无条件关闭。Owner 在 DEV-TASK-172 轮以 OQ-01 明确裁决 **ACCEPT — CLOSED**（一等 Discussion 实体、两组一对一、每条 Message 恰属一个 Discussion、不复用 Root Subject 作 Goal 级锚点），该映射保留说明就此解除。原始 ODC-01 的处置更新见 §13 与追溯矩阵；DEV-TASK-171 轮的决策补充记录作为历史证据保持不变。

### 4.2 消息写入和读取

【Owner 已确认 + 设计候选】

- 写入请求必须在服务端解析并绑定目标 Discussion。
- 用户消息写入哪个 Discussion，后续 AI/团队回复就归属于该源 Discussion。
- Execution 完成时，回复不得因用户已经切换到另一个 Discussion 而写入当前可见 Discussion。
- Discussion 内消息顺序独立；不同 Discussion 的序号空间不构成共享时间线。
- 不允许通过前端隐藏消息来模拟 Discussion 隔离；读取和模型上下文均必须遵守同一边界。
- 不复制消息正文以制造"继承历史"；跨 Discussion 内容只能以明确引用/上下文引用进入，并保留来源身份。

### 4.3 GoalDiscussion 与 SubjectDiscussion 的上下文边界

【Owner 已确认，OQ-02 / 原 ODC-05 正式关闭 + D-05】

- GoalDiscussion 保存 Goal 层讨论历史。
- SubjectDiscussion 保存该 Subject 探索方向自己的讨论历史。
- **新建 Subject（含分支 Subject）不自动继承 GoalDiscussion 历史消息**；Subject 创建/派生不会静默扩大上下文范围。
- 派生 Subject 不自动继承父 SubjectDiscussion 的消息，也不将父历史转移到子 Discussion（D-05，保持不变）。
- 允许显式引用：用户可将 GoalDiscussion 或来源 SubjectDiscussion 的相关消息显式选为 Subject 讨论的上下文。
- 引用不复制消息正文，不转移消息所有权；被引用消息仍归属其原 Discussion（GoalDiscussion 或来源 SubjectDiscussion）。
- UI 呈现与模型上下文必须区分 Subject 自有消息与外部引用内容；引用内容不得伪装成本 Discussion 消息。
- Subject 创建或派生时不自动建立对 GoalDiscussion 的引用；引用只能由用户显式发起（或用户确认后由 AI 整理引用清单，但引用范围不得超出用户确认的内容）。
- 显式引用的交互时序见 §9.6；上下文清单语义见 §3.2 Context Manifest 行。

### 4.4 讨论可见性不变量

1. Message.discussion_id 在消息创建时确定且不可变。
2. 每条消息恰属一个 Discussion。
3. Discussion 读取只返回该 Discussion 自己的消息，以及经明确上下文引用获准呈现的来源内容；引用内容必须保留来源标识，不得伪装成本 Discussion 消息。
4. Subject 派生边不能作为消息授权或可见性规则。
5. GoalDiscussion 与任一 SubjectDiscussion 不因同属 GoalChat 而共享消息历史；新 Subject 创建不自动继承 GoalDiscussion 历史（OQ-02）。
6. REST 读取、模型上下文组装、Execution 回复追加必须遵守同一 Discussion 边界。
7. 被归档的 SubjectDiscussion 只读；历史内容仍可追溯。

## 5. Subject 派生与多方向探索

### 5.1 派生关系的含义

【Owner 已确认，D-04/D-05】

Subject 派生关系只表达"此探索方向源自哪个 Subject/方向"的来源关系。它：
- 不创建、复用或决定 Discussion 身份；
- 不决定 Message 的物理归属；
- 不合并父子或兄弟 Subject 的消息历史；
- 不自动继承父 Discussion 的全部上下文；
- 不自动使父 Subject 或其他 Subject 失效。

派生 Subject 创建时拥有自己的 SubjectDiscussion。来源 SubjectDiscussion 可被显式引用为上下文，但被引用的消息仍归属于来源 Discussion。

### 5.2 一个结论与多个探索方向

【Owner 已确认，OQ-07】

- 派生 Subject 表示用户尝试不同方向解决问题的方法。
- Owner 表达最终只有一个结论；最终 Subject 由用户选择。
- AI 可以比较方向、说明利弊、推荐方向和整理成果。
- AI 不得自行宣布某个 Subject 为最终方向。
- 选择最终方向不自动废除、关闭、合并或淘汰其他 Subject。
- 被放弃方向的 Subject、Discussion、Message、Execution 和 Output 历史仍然保留。
- 本版不定义"必须收敛"状态，不增加 converging、selected_final、superseded_by_final 等状态，也不规定自动完成/淘汰时机。
- **最终结论（Final Conclusion）**是用户在某一 Subject 的直接子分支中明确持久化确认的最终选择；允许为空，也允许用户改选其他仍处于 `active` 状态的直接子分支；`abolished` Subject 仅作为历史记录保留，不属于可选择目标。它与当前方向（Current Direction）是两个独立持久化维度：一个表达正在推进的分支，一个表达用户明确确认的最终结论。二者不得互相推断、自动同步或相互替代。最终结论不废除其他分支；旧分支仍保留且可恢复。

### 5.3 重新探索

若 Subject 已为 abolished，不得恢复原 Subject。用户再次探索相同或相近方向时创建新 Subject；新 Subject 可以保留指向原 Subject 的来源关系。原 Subject 及其历史继续保留。

### 5.4 Subject 分支选择与恢复

【Owner 已确认，OQ-06/OQ-07…OQ-10；本节相关分支规则已全部裁决】

#### 5.4.1 概念

- **分支 Subject（Branch Subject）**：在既有 derives_from 派生边下，作为某父 Subject 的子 Subject 存在的探索方向。一个 Subject 可以有多个子分支 Subject。分支 Subject 不是新的实体类型，不引入新的 Discussion 种类。
- **分支选择（Branch Selection）**：用户在父 Subject 范围内选择其中一个子分支作为**当前探索方向**。这是一个独立于 Subject 生命周期的用户维度。
- **未选分支（Unselected Branch）**：未被选为当前方向的同级子分支。
- **恢复（Recovery）**：用户重新打开/继续某个未选分支，沿用该分支原有的 Subject 与 SubjectDiscussion 继续讨论。恢复是访问/继续操作，不等同于选择当前方向或确认最终结论；恢复本身不改变任何方向或结论指针。

#### 5.4.2 规范规则（Owner 已确认）

1. 用户可以选择父 Subject 下的一个子分支作为当前探索方向。
2. 选择一个子分支**不等于**废除其他同级分支；选择不产生任何 Subject 或 SubjectDiscussion 的生命周期状态转换。
3. 未选分支必须保留原有 Subject、SubjectDiscussion、Message、Execution、Context Manifest 与 Output 历史；不删除、不归档、不隐藏其存在。
4. 用户可以恢复未选分支：沿用原 Subject 与原 SubjectDiscussion 继续讨论；恢复不创建新 Subject、不新建 Discussion、不复制或迁移历史，且**不得隐式改变当前方向或最终结论**。
5. 用户可以清除当前方向；清除后进入“无当前方向”状态，各分支的 Subject 与 Discussion 保持原状，均可再次被选择；清除当前方向不清除最终结论。
6. **不新增 Subject 生命周期状态来表示分支选择**（不引入 selected/current/active_branch 等状态值）；分支选择与 Subject 生命周期是两个独立维度（§7.7）。
7. 分支选择与显式废除是两个不同操作：只有用户明确执行废除操作并满足 §7.4 守卫，Subject 才进入既有 abolished 不可逆终态；未选≠abolished，恢复≠abolished→active。
8. 当前方向与最终结论的设置、改选、清空，以及恢复分支，均仅由用户执行；AI 可以比较分支、说明利弊、给出建议，但**不得自行选择、改选、清空、恢复或废除任何分支**。
9. 不推导自动级联规则：当前方向或最终结论的选择、改选、清空均只作用于该 Subject 的直接子分支指针，不级联到后代、祖先、无关 Subject 或其他层级；也不存在自动废除或自动恢复（OQ-10）。
10. 分支选择不改变消息归属：各分支的消息继续归属各自的 SubjectDiscussion；选择切换不产生任何 Message 迁移。
11. 分支选择不改变 Output 所有权：Output 的权威 owner 始终是 GoalChat（§6.2，MINOR-2 整改）。

#### 5.4.3 当前方向与最终结论的独立持久化

【Owner 已确认，OQ-07/OQ-08】

- 每个 Subject 独立持久化两个可为空的选择维度：`current_direction_child_subject_id`（当前方向）与 `final_conclusion_child_subject_id`（最终结论）。此处名称仅为领域概念标识，不规定数据库列名或物理 Schema。
- 两者均只能指向该 Subject 自己的**直接子分支 Subject**，且目标 Subject 必须处于 `active` 状态；不得指向后代、祖先、兄弟层级或其他 Subject。
- 本节所称可被指针引用的“仍存在”子分支，专指当前状态为 `active` 的 Subject。`abolished` Subject 虽作为历史记录保留，仍可被追溯，但不再是有效指针目标；选择请求若目标非 `active`（包括 `abolished`）必须被拒绝，不得写入指针。
- 当前方向表达正在推进的分支；最终结论表达用户明确确认的最终选择。两者可同时指向同一分支，也可分别指向不同分支，任一项均可为空。
- 当前方向切换/清空只改变当前方向；最终结论选择/改选/清空只改变最终结论。任何一项操作均不得隐式修改另一项。
- 当前方向与最终结论均由用户明确操作。AI 可比较、建议或解释，但不得写入、改选、清空或推断这两个持久化值。
- 选择、改选或清空不改变任何 Subject、SubjectDiscussion、Message、Execution、Context Manifest 或 Output 的生命周期、归属与历史。
- 恢复分支只恢复对原 Subject/Discussion 的访问与继续讨论；恢复本身不写入上述任一选择值。
- 两个选择维度都不是 Subject 生命周期状态，不进入 §7.2/§7.3 状态机。具体存储表、列、索引及 API 仍属于后续实现设计。

#### 5.4.4 与废除的关系

- 废除流程（§7.4/§9.3）完全独立于当前方向与最终结论：废除守卫、二次确认、不可逆与历史保留规则不因分支被选、未选或被标记为最终结论而改变。
- 当前方向或最终结论所指向的直接子分支被用户明确废除时，系统清除父 Subject 中指向该分支的对应指针；若两者均指向该分支，则两者均清除。
- 清除指针后不自动选择、改选或恢复任何其他分支；父 Subject 进入相应的“无当前方向”和/或“无最终结论”状态，等待用户明确操作。
- 废除不自动级联到该分支的后代或其他层级；各层级只清除其自身直接指向被废除 Subject 的指针，不推断其他选择状态。

## 6. Execution、Output 与 Discussion

### 6.1 Execution

【设计候选，承接 V0.1/V0.2 的执行绑定不变量；OQ-05 关闭 member_team 问题】

- Execution 绑定触发它的源 Discussion 和源 Message。
- Execution 的最终回复归属于源 Discussion，而不是完成时用户正在查看的 Discussion。
- GoalDiscussion 发起的 Execution 不属于任何 Subject；SubjectDiscussion 发起的 Execution 属于该 Subject 的讨论语境。
- 同一 Subject 的 queued/running Execution 是废除守卫的判定对象；判定必须覆盖该 SubjectDiscussion 关联的在途 Execution。
- 既有 Execution 的 fencing、lease、claim generation、唯一最终回复、重试、取消、预算和审计不变量不因本次领域模型修订而被重新定义。
- **GoalDiscussion 不设置 member_team**（OQ-05）：Goal 级 Discussion 不存在 member_team 维度；团队成员关系由具体 Subject 或执行工作对象管理；不引入 GoalDiscussion 层级的团队权限继承机制。

### 6.2 Output

【Owner 已确认 + 设计候选；DEV-TASK-171 MINOR-2 正式整改】

- **Output 的权威归属始终是 GoalChat。**这一归属不因任何 Subject 操作而改变。
- **Subject 选择、取消选择、分支恢复或 Subject 废除均不改变 Output 所有权**：上述任一操作发生后，历史 Output 的 owner 仍为 GoalChat，来源（provenance）记录保持不变，不发生复制、转移或重挂。
- Output 来源 Discussion / Subject 是来源追溯信息，只表达上下文或溯源，**不转移 Output 所有权**。
- Subject 被废除不删除、不转移其历史 Output；未选分支的历史 Output 同样完整保留且 owner 不变。
- Output 与 Execution 的具体基数、GoalDiscussion 来源 Output 的字段空值规则、跨 Subject 引用与采纳的精确契约，若超出既有已批准补遗，均不在本任务扩大定义；应按既有 Output 权威文档（[HCI-01 Discussion Output 归属与生命周期补遗 V0.1](HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md)）核对。
- 本版不授权变更 Output schema 或 API。
- 验收覆盖见 AC-14（废除场景 owner 断言）与 AC-25（选择/取消/恢复/废除全场景 owner 不变量）。

### 6.3 历史保留

Subject 废除不删除或清理：SubjectDiscussion 及其 Message；历史 Execution 及 Context Manifest；已产生的 Output 与 provenance（owner 保持 GoalChat 不变）；来源 Subject/Discussion 引用关系。未选分支的保留见 §5.4.2 规则 3。

## 7. Subject 与 SubjectDiscussion 生命周期

### 7.1 状态分离

【Owner 已确认，D-08/D-09】

| 实体 | 状态 | 含义 |
|---|---|---|
| Subject | active | 探索方向仍存在，可按权限继续讨论（含被选与未选的分支 Subject——分支选择不产生独立状态值） |
| Subject | abolished | 用户已废除该探索方向；不可恢复 |
| SubjectDiscussion | active | 该 Subject 的讨论可写 |
| SubjectDiscussion | archived | 讨论已归档，只读 |

abolished 是 Subject 状态；archived 是 SubjectDiscussion 状态。二者不能合并为一个字段或一个实体状态。分支选择维度不引入任何新的状态值。

### 7.2 Subject 状态转换

~~~mermaid
stateDiagram-v2
    [*] --> active
    active --> abolished: 用户二次确认且无 queued/running Execution
    abolished --> [*]
    note right of abolished
      不可逆终态
      不允许恢复原 Subject
      重探索需创建新 Subject
      分支选择/取消/恢复不是本图转换
    end note
~~~

禁止 abolished → active。 不定义由 AI、Worker、定时任务或自动化流程触发的废除转换。分支选择、取消选择与恢复不出现为本图的任何转换（§7.7）。

### 7.3 SubjectDiscussion 状态转换

~~~mermaid
stateDiagram-v2
    [*] --> active
    active --> archived: 所属 Subject 成功废除
    archived --> [*]
    note right of archived
      只读；保留全部历史
      不因新 Subject 创建而恢复
      不因分支取消选择或恢复而改变
    end note
~~~

Subject 成功废除时，其 SubjectDiscussion 同步归档。归档不是删除，归档也不代表 Subject 本身的 abolished 状态。分支选择/取消/恢复不改变任何 SubjectDiscussion 状态；未选分支的 SubjectDiscussion 保持 active。

### 7.4 废除转换守卫

废除必须同时满足：

1. 发起者是用户本人，且具备该 Subject 的操作权限。
2. 用户已经看到后果说明，并完成第二次明确确认。
3. Subject 当前为 active。
4. 该 Subject 不存在状态为 queued 或 running 的 Execution。

若存在 queued/running Execution：
- 废除请求必须被拒绝；
- 不自动取消 Execution；
- 不将 Execution 状态改为 cancelled；
- 不改变 Subject 或 SubjectDiscussion 状态；
- 向用户说明存在在途 Execution，用户需按独立的既有流程处理后再发起废除。

无 queued/running Execution 时，废除可以继续。Subject 变为 `abolished`、其 SubjectDiscussion 变为 `archived`，以及清除其直接父 Subject 中指向该目标的当前方向和/或最终结论指针，应作为同一领域操作完成；若两个指针均指向该目标则均清除，其他指针保持不变，且不自动选择替代分支。具体事务/存储实现属于实现设计。

### 7.5 废除权限与自动化边界

- 只有用户能执行废除。
- AI 可以建议废除并给出理由、影响分析。
- AI 不得直接调用废除动作或替用户确认。
- Worker、自动化流程、计划任务、工具调用不得绕过用户二次确认。
- 任何"用户授权 AI 自动管理 Subject"的泛化授权都不能替代本次废除操作的明确确认。
- 同一边界延伸到分支操作：AI 不得自行执行分支选择、取消选择或恢复（§5.4.2 规则 8）。

### 7.6 二次确认 UI 最低信息

确认界面必须明确展示：
1. 此操作不可逆，原 Subject 不能恢复。
2. 该 Subject 的 SubjectDiscussion 将变为 archived / 只读。
3. 历史消息、Execution、Output 将保留，不会因废除而删除。
4. 若被废除 Subject 是其直接父 Subject 的当前方向和/或最终结论目标，废除成功时清除指向该 Subject 的对应指针；若当前方向与最终结论两个指针均指向该 Subject，则两个指针均清除。
5. 指针清除后系统不会自动选择或改选其他分支作为替代；未指向被废除 Subject 的其他指针、其他分支及其历史保持不变。
6. 若存在 queued/running Execution，操作会被拒绝，且系统不会自动取消这些 Execution。

确认按钮应表达明确的废除意图；普通关闭弹窗、切换 Subject 或 AI 建议均不构成确认。

### 7.7 分支选择维度与生命周期的正交性

【Owner 已确认，OQ-06】

- 当前方向与最终结论是独立于 Subject / SubjectDiscussion 生命周期的两个用户维度；恢复是访问/继续操作，不是选择操作。
- 当前方向/最终结论的选择、改选、清空及分支恢复均不产生 §7.2/§7.3 中的任何状态转换；被选、未选或作为最终结论的分支 Subject 均为 active，其 SubjectDiscussion 均为 active。
- 唯一能将 Subject 送入 abolished 的路径是 §7.4 守卫下的用户显式废除；唯一能将 SubjectDiscussion 送入 archived 的事件是其所属 Subject 成功废除。
- abolished 与"未被选为当前方向"是不同概念：前者不可逆终态，后者可逆的用户焦点表达。不得将分支选择建模为 abolished、archived、删除或永久失效，也不得将恢复建模为 abolished→active。

## 8. Workspace 与 Context Panel

### 8.1 固定三区

【Owner 已确认，D-06】

Context Panel 保持固定三区，不增加第四个区域。Subject 详情不改变这三个区域的顶层结构。

### 8.2 Subject 详情

用户从 Subjects 区域的 Subject 条目打开抽屉或子面板。该详情承载 Overview、Domain Context、Outputs。这些内容属于 Subject 详情，不是新增的第四个 Context Panel 区域，也不进入 Chat 消息流。

### 8.3 GoalDiscussion / SubjectDiscussion 上下文边界

- 当前 Chat 主时间线始终对应一个明确 Discussion。
- 当前为 GoalDiscussion 时，标题和上下文明确标识为 Goal 层讨论；Subjects 区域呈现 Subject 导航。
- 当前为 SubjectDiscussion 时，标题和上下文明确标识对应 Subject；消息流只写入该 SubjectDiscussion。
- 打开 Subject 详情抽屉不改变当前 Discussion，不隐式切换消息流。
- 点击 Subject 导航项才切换到该 SubjectDiscussion；切换时标题、消息流、输入目标和 Panel 当前项同步更新。
- Subject 详情与 Chat 消息流分离；详情内容不作为伪造的 Chat 消息插入时间线。
- GoalDiscussion 的讨论上下文不能因查看 Subject 详情而被误认为 SubjectDiscussion 历史。

### 8.4 交互结构示意

~~~text
Goal-chat Workspace
┌──────────────────────────────────┬──────────────────────────────┐
│ 当前 Discussion                  │ Context Panel（固定三区）    │
│                                  │                              │
│ GoalDiscussion 或                │ 1. Goal                      │
│ 某一个 SubjectDiscussion         │ 2. Subjects                  │
│                                  │ 3. 待用户处理事项            │
│                                  │                              │
│ 消息时间线                       │ Subject 条目可打开详情抽屉   │
│                                  │   ├─ Overview                │
│                                  │   └─ Domain Context / Outputs│
│ 输入框                           │                              │
└──────────────────────────────────┴──────────────────────────────┘
~~~

### 8.5 分支选择、恢复、引用与命名的呈现边界

【Owner 已确认，OQ-02/OQ-03/OQ-06；呈现细节属 UI 规范修订范围】

- 分支选择、取消选择与恢复是用户在 Subjects 区域或父 Subject 详情内执行的操作；AI 不得触发这些操作（§5.4.2 规则 8）。
- 设置当前方向或最终结论与 §8.3 的 Discussion 导航切换是不同操作：设置方向/结论本身不隐式切换当前消息流；用户显式打开某分支讨论时，按 §8.3/§9.1 切换。恢复只重新打开原分支，不构成方向或结论选择。
- 未选分支在 Subjects 区域保持可见（其 Subject 仍为 active 且历史完整保留，§5.4.2 规则 3）；不得将未选分支呈现为已废除、已归档或已删除。
- 外部引用内容（GoalDiscussion 或来源 SubjectDiscussion 的消息）呈现时必须携带来源标识，与当前 Discussion 自有消息在视觉与语义上区分（§4.3/§4.4.3）。
- AI 命名建议仅以建议形态呈现：不预填正式名称输入框为已确认状态，不自动提交；正式名称变更必须经用户确认动作（§9.7）。
- 以上均不增加第四个 Context Panel 区域，不将详情或引用内容伪造为 Chat 消息。

### 8.6 前端方向（OQ-04）

【Owner 已确认，OQ-04 / 原 ODC-11 正式关闭】

- Vue 前端已放弃；**React 是唯一后续前端方向**。
- 不再设计 Vue 冻结维护、双端兼容或双端迁移策略；本文的 UI 协调流程均以 React 为目标前端描述。
- 本决策是产品方向决策，**不授权删除 Vue 仓库、修改任何前端实现或执行代码/部署变更**；此类工作需另行立项与授权。
- 既有 V0.1 §14 ODC-11 的"冻结 vs 同步"备选框架随本裁决失效，不再作为待决问题保留。

## 9. 交互时序

### 9.1 切换 Subject Discussion

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant API as Domain API
    User->>UI: 选择 Subject S
    UI->>API: 读取 S 的 SubjectDiscussion
    API->>API: 校验 S 属于当前 GoalChat 且可访问
    API-->>UI: Discussion 元数据与该 Discussion 消息
    UI->>UI: 原子更新标题、消息流、输入目标、Panel 高亮
    User->>UI: 发送新消息
    UI->>API: 写入当前 SubjectDiscussion
    API->>API: 将 Message 绑定到该 Discussion
    API-->>UI: 返回已归属的 Message
~~~

### 9.2 Execution 完成时用户已切换 Discussion

~~~mermaid
sequenceDiagram
    participant User
    participant UI as Workspace
    participant API as Domain API
    participant Worker
    User->>UI: 在 Discussion A 发送消息
    UI->>API: 创建 Message A / Execution A
    API->>Worker: 调度 Execution A（source=A）
    User->>UI: 切换到 Discussion B
    UI->>API: 读取 Discussion B
    Worker->>API: 完成 Execution A
    API->>API: 将回复追加到源 Discussion A
    Note over API,UI: 不向当前可见的 B 写入 A 的回复
    UI-->>User: A 的历史在重新打开 A 时可见
~~~

### 9.3 Subject 废除

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant Domain as Domain Service
    User->>UI: 请求废除 Subject S
    UI->>Domain: 获取 S 与在途 Execution 摘要
    Domain-->>UI: S 状态、queued/running 检查结果
    UI-->>User: 展示不可逆、历史保留、在途限制
    User->>UI: 二次明确确认
    UI->>Domain: 提交废除确认
    Domain->>Domain: 再次校验用户权限与 queued/running 守卫
    alt 存在 queued/running Execution
        Domain-->>UI: 拒绝；不取消 Execution；状态不变
    else 无在途 Execution
        Domain->>Domain: Subject=abolished
        Domain->>Domain: SubjectDiscussion=archived
        Domain->>Domain: 清除直接父 Subject 中指向 S 的当前方向和/或最终结论指针
        Domain-->>UI: 废除成功；不自动改选；历史保留；Output owner 仍为 GoalChat
    end
~~~

### 9.4 当前方向与最终结论的独立选择

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant API as Domain API
    User->>UI: 在父 Subject P 下将子分支 B 设为当前方向
    UI->>API: 提交当前方向选择（P, B，用户身份）
    API->>API: 校验 B 是 P 的 active 直接子分支且属于当前 GoalChat
    API->>API: 仅更新 P 的 current_direction 指针（§5.4.3）
    Note over API: 不改变任何 Subject/SubjectDiscussion 生命周期状态
    API->>API: 兄弟分支的 Subject、Discussion、历史与 Output 原样保留
    API-->>UI: 选择成功
    UI->>UI: 更新分支导航的当前方向标识
    User->>UI: （独立操作）将子分支 C 设为最终结论
    UI->>API: 提交最终结论选择（P, C，用户身份）
    API->>API: 校验 C 是 P 的 active 直接子分支且属于当前 GoalChat
    API->>API: 仅更新 P 的 final_conclusion 指针
    Note over API: 不隐式修改 current_direction
    User->>UI: （可选）分别清空当前方向或最终结论
    UI->>API: 提交对应指针清空（用户身份）
    API-->>UI: 只清空指定维度；另一维度保持不变
~~~

当前方向与最终结论的选择、改选、清空均不触发生命周期转换；每次操作只更新指定指针。AI 身份不得提交此请求（§5.4.2/§5.4.3）。

### 9.5 分支恢复

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant API as Domain API
    User->>UI: 请求恢复未选分支 B
    UI->>API: 读取 B 的 Subject 与 SubjectDiscussion
    API-->>UI: B 仍为 active；原 Discussion 与全部历史返回
    Note over API,UI: 恢复不创建新 Subject、不新建 Discussion、不复制或迁移历史
    UI-->>User: 呈现原历史；可继续讨论
    User->>UI: 在 B 中发送新消息
    UI->>API: 写入 B 的原 SubjectDiscussion
    API-->>UI: 新消息归属原 Discussion；历史连续
~~~

恢复不需要状态复原操作：未选分支从未离开 active（§7.7）；恢复只重新打开原有 Subject 与原 Discussion，不改变父级或该分支内部的当前方向/最终结论。

### 9.6 GoalDiscussion 消息显式引用

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant API as Domain API
    User->>UI: 在 SubjectDiscussion X 的上下文中显式选择 GoalDiscussion 消息 M
    UI->>API: 创建上下文引用（来源=GoalDiscussion，消息=M）
    API->>API: 校验 M 属于当前 GoalChat 的 GoalDiscussion
    API->>API: 记录引用；不复制正文；不改变 M 的归属
    API-->>UI: 引用成立；M 仍归属 GoalDiscussion
    UI->>UI: 以外部引用形态呈现，携带来源标识（§8.5）
    Note over UI,API: 模型上下文组装必须区分 X 自有消息与外部引用（§4.4.3）
~~~

引用只能由用户显式发起；新建 Subject 不自动产生引用（§4.3）。对来源 SubjectDiscussion 的引用沿用同一语义。

### 9.7 正式命名确认

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant AI as AI 成员
    participant API as Domain API
    AI->>UI: 提出命名建议（标识为建议）
    UI-->>User: 展示建议；不预填为正式名称；不自动提交
    alt 用户采纳
        User->>UI: 确认采纳该名称
        UI->>API: 提交正式名称建立/变更（携带用户确认事实）
        API->>API: 校验用户身份与确认事实
        API-->>UI: 正式名称生效
    else 用户不采纳
        User->>UI: 忽略或另行修改
        Note over API: 无正式名称变更；建议不产生持久名称
    end
    User->>UI: （独立路径）用户直接输入/修改名称
    UI->>API: 提交名称变更（用户本人输入即确认来源）
    API-->>UI: 正式名称生效
~~~

AI 不得绕过确认直接应用建议名称；AI/自动化身份不能满足正式名称变更的授权条件（§3.4）。

## 10. 状态转换与不变量汇总

| 编号 | 不变量 |
|---|---|
| I-01 | 每个 GoalChat 恰有一个 GoalDiscussion。 |
| I-02 | 每个 Subject 恰有一个独立 SubjectDiscussion。 |
| I-03 | 每条 Message 恰属于一个 Discussion；消息归属不可因切换改变。 |
| I-04 | Subject 派生关系不决定 Discussion 身份、消息归属或历史合并。 |
| I-05 | 不同 SubjectDiscussion 的新消息历史相互独立。 |
| I-06 | 来源 Discussion 内容只能以显式上下文引用进入，不能伪装成本 Discussion 消息。 |
| I-07 | 新 Subject（含分支 Subject）不自动继承 GoalDiscussion 历史；GoalDiscussion 消息仅能经用户显式引用进入 Subject 上下文；引用不复制、不转移所有权（OQ-02）。 |
| I-08 | Execution 的回复必须回到其源 Discussion。 |
| I-09 | Output 的权威 owner 恒为 GoalChat；Subject 选择、取消选择、分支恢复与废除均不改变 Output 所有权；Discussion/Subject 来源关系仅为 provenance，不改变 owner（OQ-06 + MINOR-2 整改）。 |
| I-10 | Subject abolished 与 SubjectDiscussion archived 是不同实体状态。 |
| I-11 | 存在 queued/running Execution 时不得废除 Subject，且不得自动取消 Execution。 |
| I-12 | 废除只由用户在二次确认后执行；AI/自动化不能代行。 |
| I-13 | abolished 不可逆；重探索必须创建新 Subject。 |
| I-14 | 废除保留消息、Execution、Manifest、Output 和来源追溯；Output owner 保持 GoalChat。 |
| I-15 | 每个 Subject 的最终结论由用户明确选择并持久化；允许为空、允许改选；同一 Subject 同时最多一个直接子分支作为最终结论；改选不废除旧分支（OQ-07）。 |
| I-16 | Context Panel 固定三区；Subject 详情通过抽屉/子面板展示。 |
| I-17 | GoalDiscussion 与 SubjectDiscussion 的上下文、消息时间线和输入目标明确区分。 |
| I-18 | 当前方向与最终结论是独立于生命周期的用户维度；设置、改选、清空及恢复均不产生 Subject 或 SubjectDiscussion 生命周期转换（OQ-06/OQ-07/OQ-08）。 |
| I-19 | 未选分支完整保留 Subject、SubjectDiscussion、Message、Execution、Manifest 与 Output 历史，且可由用户恢复沿用原 Discussion 继续（OQ-06）。 |
| I-20 | 当前方向/最终结论的设置、改选、清空及分支恢复仅由用户执行；AI/自动化不得代行这些操作或废除分支（OQ-06/OQ-07/OQ-08）。 |
| I-21 | 正式 Goal/Subject Name 只能经用户确认建立或变更；AI 建议不产生正式名称变更（OQ-03）。 |
| I-22 | GoalDiscussion 不设置 member_team；不引入 GoalDiscussion 层级的团队权限继承；团队成员关系由具体 Subject 或执行工作对象管理（OQ-05）。 |
| I-23 | 显式引用内容必须保留来源标识并与自有消息区分；引用不复制正文、不转移消息所有权（OQ-02）。 |
| I-24 | 每个 Subject 的当前方向与最终结论分别独立持久化；各自只能指向该 Subject 的 `active` 直接子分支，且均允许为空；`abolished` 历史 Subject 不可作为指针目标（OQ-07/OQ-08/OQ-10）。 |
| I-25 | 恢复分支只恢复对原 Subject/Discussion 的访问与继续讨论，不改变当前方向或最终结论；任何方向/结论变更必须由用户通过独立操作明确完成（MINOR-1 修复）。 |
| I-26 | 当前方向与最终结论互不隐式同步；改选/清空其中一项不改变另一项。 |
| I-27 | 若当前方向或最终结论所指向的直接子分支被明确废除，只清除指向该分支的对应指针，不自动选择替代分支；不发生跨层级自动级联（OQ-09/OQ-10）。 |
| I-28 | Subject 派生关系只表达来源 Subject；不记录或要求来源消息锚点（fork_anchor）（OQ-11）。 |

## 11. API 与数据契约描述（非实现规格）

### 11.1 概念数据关系

| 概念 | 逻辑约束 | 备注 |
|---|---|---|
| GoalDiscussion | GoalChat 一对一 | 不依附 Root Subject；**无 member_team 维度**（OQ-05） |
| SubjectDiscussion | Subject 一对一 | 每个探索方向独立 |
| Message | 必须关联一个 Discussion | 不再以共享 MainConversation + SubjectId 组合表达消息归属 |
| Subject derivation | Subject 到 Subject 的来源引用 | 不建立 Discussion 父子身份；分支 Subject 经此边表达（§5.4.1） |
| Current direction | 每个 Subject 独立持久化的当前方向指针；仅指向同一 GoalChat 内该 Subject 的 `active` 直接子分支；可为空 | 与最终结论独立；用户操作；非生命周期状态；`abolished` 目标不可选（OQ-07/OQ-08/OQ-10） |
| Final conclusion | 每个 Subject 独立持久化的最终结论指针；仅指向同一 GoalChat 内该 Subject 的 `active` 直接子分支；可为空、可改选 | 必须由用户明确确认；与当前方向独立；非生命周期状态；`abolished` 目标不可选（OQ-07） |
| Subject derivation anchor | 不建模 fork_anchor | 派生关系只表达来源 Subject；历史消息通过显式上下文引用（OQ-11） |
| Explicit context reference | 引用保留来源 Discussion 与消息身份 | 引用不复制正文、不转移所有权；区分自有与引用（OQ-02） |
| Formal name change | 正式名称建立/变更需携带用户确认事实 | AI 建议请求不产生正式名称变更（OQ-03） |
| Execution | 绑定 source Discussion + source Message | 回复回到源 Discussion |
| Output | 归属 GoalChat，来源 Discussion/Subject 可追溯 | owner 不因选择/恢复/废除改变（I-09）；具体字段形态仍需后续设计核对 |

### 11.2 读写契约

- 读取消息时，调用方必须明确目标 Discussion；服务端验证该 Discussion 属于当前 GoalChat 且调用者有权访问。
- 写入消息时，服务端绑定 Discussion 身份；客户端不能通过传入任意 Subject lineage 来改变消息归属。
- Execution 创建时固定源 Discussion 与源消息；用户切换 Discussion 不影响 Execution。
- Execution 完成追加回复时使用固定源 Discussion，不使用客户端当前选择。
- 当前方向与最终结论的选择、改选、清空请求必须携带用户身份；服务端校验目标为同一 GoalChat 内该 Subject 的直接子分支且 `Subject.state=active`；目标非 `active`（包括 `abolished`）时必须拒绝请求，不得写入指针。一次请求只改变指定维度，不触发另一维度或任何生命周期转换（I-18/I-24/I-26）；AI/自动化身份不能满足该授权条件。
- 恢复分支只验证用户对原 Subject/Discussion 的访问权限并继续使用原 Discussion；不得借恢复请求更新当前方向或最终结论（I-25）。
- 若被废除 Subject 是某父 Subject 的当前方向或最终结论目标，清除对应指针；不得自动改选替代分支（I-27）。
- 正式名称变更请求必须携带用户确认事实；AI 建议类请求不得直接产生正式名称变更（I-21）。
- 显式引用创建时保留来源身份；引用记录不得改变源消息归属；上下文组装必须区分自有与引用条目（I-23）。
- GoalDiscussion 读取面不提供 member_team 维度；团队成员关系解析来自具体 Subject 或执行工作对象（I-22）。
- Subject 废除动作必须包含用户发起身份与二次确认事实；AI/自动化身份不能满足该授权条件。
- 废除服务端必须检查 Subject 关联的 queued/running Execution；检查失败即拒绝，不能隐式取消。
- 详情抽屉读面与 Chat 消息读面分离；打开详情不产生消息写入或 Discussion 切换。

### 11.3 端点与 Schema 的边界

本版只描述语义级契约，不给出可执行 OpenAPI、数据库列清单、Migration 顺序、具体 HTTP 路径、错误码或协议版本。V0.1 中的 API/Schema 片段仅是旧候选，不因本版引用而成为实现要求。精确 API/数据模型需要在后续获授权的设计任务中结合权威协议和 Owner 决策制定。

## 12. 验收场景

| ID | 场景 | 通过条件 |
|---|---|---|
| AC-01 | 创建 GoalChat | 创建 GoalChat 时存在其唯一 GoalDiscussion；不创建 Root Subject。 |
| AC-02 | 创建 Subject | 新 Subject 有独立 SubjectDiscussion；不复用 GoalDiscussion 或其他 SubjectDiscussion。 |
| AC-03 | 多方向探索 | 从 Subject A 派生 Subject B 后，B 有自己的讨论历史；A 的消息仍归属 A。 |
| AC-04 | 来源上下文引用 | B 可引用 A 的讨论作为上下文；引用内容仍标识来源 A，不成为 B 的新消息。 |
| AC-05 | 消息写入 | 用户在 B 发送消息，只写入 B 的 SubjectDiscussion。 |
| AC-06 | 异步回复 | 在 A 发起 Execution 后切换到 B；A 的回复仍写回 A。 |
| AC-07 | Goal 历史不自动继承 | 新建 Subject 后读取其上下文：不含 GoalDiscussion 历史消息（无自动继承）；用户显式引用 GoalDiscussion 消息后，引用条目保留来源标识、原消息归属不变、正文不复制；自有消息与外部引用在 UI 与模型上下文中可区分。 |
| AC-08 | 最终结论的明确选择 | 最终结论必须由用户明确选择并持久化；AI 可比较/推荐，但不得写入或推断最终结论。 |
| AC-09 | 最终结论改选与未定 | 用户可改选其他仍处于 `active` 状态的直接子分支，也可暂不选择；`abolished` Subject 虽保留为历史记录，但不得作为选择目标；同一 Subject 同时最多一个最终结论；旧分支不被废除、关闭、合并或淘汰。 |
| AC-10 | 废除权限 | AI、Worker、自动化流程不能自行废除 Subject。 |
| AC-11 | 废除二次确认 | 确认前展示不可逆、历史保留和在途 Execution 限制；无二次确认不得废除。 |
| AC-12 | 在途执行守卫 | 存在 queued/running Execution 时拒绝废除，不自动取消，Subject/Discussion 状态不变。 |
| AC-13 | 无在途执行废除 | 无 queued/running Execution 且用户二次确认后，Subject=abolished，SubjectDiscussion=archived。 |
| AC-14 | 历史保留与 owner 不变 | 废除后历史 Message、Execution、Manifest、Output 均可追溯；**所有历史 Output 的 owner 仍为 GoalChat，provenance 保持不变，无转移或重挂**。 |
| AC-15 | 不可逆 | 已 abolished Subject 不可恢复；重新探索创建新 Subject。 |
| AC-16 | Workspace | Context Panel 固定三区；Subject 详情在抽屉/子面板内；不进入 Chat 消息流。 |
| AC-17 | 上下文隔离 | GoalDiscussion 与 SubjectDiscussion 的消息时间线、输入目标和上下文身份清晰区分。 |
| AC-18 | Root Subject 退役 | 目标模型无 Root Subject、无兼容实体、无映射层、无双模型。 |
| AC-19 | 分支选择 | 用户在父 Subject P 下选择子分支 B 为当前方向：B 与兄弟分支的 Subject/SubjectDiscussion 状态均不变；兄弟分支历史完整；不新增生命周期状态值。 |
| AC-20 | 清空当前方向 | 用户清空当前方向后，各分支 Subject/Discussion 保持原状；最终结论不变，任一分支可再次被选择。 |
| AC-21 | 分支恢复不隐式选择 | 用户恢复未选分支 B：沿用原 Subject 与原 SubjectDiscussion，历史完整连续；不创建新 Subject、不新建 Discussion、不复制历史；新消息写入原 Discussion；当前方向与最终结论指针均保持原值。 |
| AC-22 | 分支操作权限 | AI、Worker、自动化流程不能自行设置/改选/清空当前方向或最终结论，也不能自行恢复/废除分支；AI 建议不产生持久化状态变化。 |
| AC-23 | 正式命名确认 | AI 命名建议未经用户确认不成为正式名称；用户确认采纳后生效；用户直接输入的名称即生效来源；AI 不能在无确认的情况下修改既有正式名称。 |
| AC-24 | GoalDiscussion 无 member_team | Goal 层讨论上下文不含 member_team 维度；团队成员关系解析来自具体 Subject 或执行工作对象；不存在 GoalDiscussion 层级的团队权限继承。 |
| AC-25 | Output 所有权不变量 | **Setup：** 父 Subject P 下至少有两个 active 子分支 S 与 T；S 当前方向已选中；S 拥有历史 Output（owner=GoalChat，provenance=Subject S）；无 queued/running Execution。依次清空当前方向、恢复 S、将当前方向切换至 T、将最终结论设为 S 后再废除 S。每一步之后 Output owner 仍为 GoalChat、provenance 不变、无复制或转移；废除 S 后，最终结论指针（指向 S）清除，当前方向指针（此时指向 T）保持不变；不自动改选或清空其他指针。 |
| AC-26 | 前端方向声明 | 设计口径中 React 是唯一后续前端方向；不存在 Vue 冻结维护、双端兼容或双端迁移策略条目；本声明不触发任何仓库删除或代码变更。 |
| AC-27 | 当前方向与最终结论独立 | 对同一父 Subject 分别设置当前方向 B、最终结论 C；切换或清空任一项后，另一项保持不变；两项均可为空。 |
| AC-28 | 多层分支指针隔离 | 对 P→B→C 的嵌套分支，P 的当前方向/最终结论与 B 的当前方向/最终结论可同时存在；切换 P 的指针不改变 B 的指针。 |
| AC-29 | 恢复保留内部指针 | 恢复 B 时，B 内部原有当前方向与最终结论保持不变；恢复不隐式设置 P 的当前方向或最终结论。 |
| AC-30 | 废除清理指针 | 废除被 P 当前方向或最终结论指向的 B 后，仅清除指向 B 的对应指针；若两者均指向 B 则均清除；不自动选择替代分支。 |
| AC-31 | 不自动级联 | 对多层嵌套分支废除或选择，不自动改写祖先、后代、兄弟或无关 Subject 的指针；仅按直接父子关系清除指向被废除目标的指针。 |
| AC-32 | 放弃 fork_anchor | 创建派生 Subject 时只记录来源 Subject 关系，不要求来源消息锚点；需要引用消息时必须走显式上下文引用机制。 |

## 13. 原始 ODC 处置状态（经 OQ-01…OQ-06 裁决后的终态）

以下 ODC 名称和原始问题保持 V0.1 §14 原义；本版仅更新处置状态，不改变编号与原义。OQ-01…OQ-06 的历史映射见 [DEV-TASK-172 追溯矩阵](../../result/DEV-TASK-172/OQ-TO-ODC-TRACEABILITY-MATRIX.md)，OQ-07…OQ-11 的扩展映射见 [DEV-TASK-173 追溯矩阵](../../result/DEV-TASK-173/OQ-TO-ODC-TRACEABILITY-MATRIX.md)。

| 原始编号 | V0.1 §14 原始问题（摘要） | 处置 | 依据 |
|---|---|---|---|
| ODC-01 | 一等 Discussion 实体 vs 复用 Root Subject 作 Goal 级锚点 | **CLOSED — 一等 Discussion（ACCEPT）** | OQ-01：一等实体、GoalChat↔GoalDiscussion 1:1、Subject↔SubjectDiscussion 1:1、每条 Message 恰属一个 Discussion、不复用 Root Subject。D-01 Option A 映射保留说明解除（§4.1）。 |
| ODC-02 | 存量 Root Subject 处置 | 不适用 / 由新前提解决（无历史数据、无 Root Subject 目标模型） | D-02/D-03；维持 V0.2 处置 |
| ODC-03 | 迁移策略 | 不适用 / 明确无需迁移 | D-02/D-03；维持 V0.2 处置 |
| ODC-04 | 是否保留 Subject→Subject 派生 | 已回答：保留，仅来源关系 | D-04；维持 V0.2 处置 |
| ODC-05 | 新 Subject 是否继承 Goal 级历史 | **CLOSED — 不自动继承（ACCEPT）** | OQ-02：不自动继承 GoalDiscussion 历史；显式引用允许；引用保留所有权；区分自有与引用；创建不静默扩大上下文（§4.3、I-07/I-23、AC-07）。 |
| ODC-06 | Workspace 三 Tab 承载位置 | 已回答：方案 A（固定三区 + 抽屉/子面板） | D-06；维持 V0.2 处置 |
| ODC-07 | 废除与在途执行的守卫 | 已回答：queued/running 阻断、不自动取消 | D-07；维持 V0.2 处置 |
| ODC-08 | Subject 状态值：abolished vs inactive | 已回答：abolished；与 archived 分离 | D-08；维持 V0.2 处置 |
| ODC-09 | 是否提供废除恢复 | 已回答：不可恢复 | D-09；维持 V0.2 处置 |
| ODC-10 | Name 所有权细节 | **CLOSED — 用户控制 + AI 建议须确认（ACCEPT）** | OQ-03：Goal Name 与 Subject Name 用户最终控制；AI 可建议；正式名称建立/修改须用户确认；AI 不得自行定名或改名（§3.4、I-21、AC-23）。 |
| ODC-11 | Vue 生产端协调策略 | **CLOSED — Vue 放弃、React 唯一方向（ACCEPT）** | OQ-04：无冻结维护、无双端兼容/迁移策略；不授权仓库删除或代码变更（§8.6、AC-26）。"冻结 vs 同步"备选框架失效。 |
| ODC-12 | member_team 是否允许 Goal 级 Discussion 开启 | **CLOSED — 不设置（ACCEPT）** | OQ-05：GoalDiscussion 无 member_team；团队成员关系由具体 Subject 或执行工作对象管理；无 GoalDiscussion 层级权限继承（§6.1、I-22、AC-24）。 |

## 14. 已决问题归档

### 14.1 已决归档（本轮 OQ-01…OQ-06）

- **OQ-01（原 ODC-01）— CLOSED**：一等 Discussion 模型。见 §3、§4.1。
- **OQ-02（原 ODC-05）— CLOSED**：GoalDiscussion 历史不自动继承；显式引用保留所有权。见 §4.3。
- **OQ-03（原 ODC-10）— CLOSED**：Name 用户控制；AI 建议须确认。见 §3.4。
- **OQ-04（原 ODC-11）— CLOSED**：Vue 放弃；React 唯一方向。见 §8.6。
- **OQ-05（原 ODC-12）— CLOSED**：GoalDiscussion 无 member_team。见 §6.1。
- **OQ-06 — ACCEPTED**：Subject 分支选择与恢复的基础语义已固定；V0.4 将 OQ-07…OQ-10 对当前方向、最终结论、废除清理与多层嵌套的进一步裁决落实为完整规则（§5.4、§7.7、§9.4/9.5）。

### 14.2 已裁决问题归档（OQ-07…OQ-11）

#### OQ-07 — “最终只有一个结论”的产品表达：CLOSED

- 最终结论必须由用户明确选择并持久化；不得根据最近活动、Execution 结果或 AI 判断推断。
- 用户可改选其他仍处于 `active` 状态的直接子分支；`abolished` Subject 仅作为历史记录保留，不属于可选择目标。旧的未废除分支、Discussion、Execution、Output 与历史均保留。
- 允许没有最终结论；不强制收敛，不由 AI 自动选定。
- 同一 Subject 同一时刻最多一个最终结论目标；新选择替代旧标记，不废除旧分支。
- 最终结论与当前方向是两个独立维度。

#### OQ-08 — 当前方向的持久化形态：CLOSED

- 每个 Subject 独立持久化当前方向；只允许指向自己的一个直接子分支，或为空。
- 用户可切换或清空当前方向；切换/清空不改变最终结论、分支生命周期、Discussion、Execution、Output 或历史。

#### OQ-09 — 当前方向目标被废除：CLOSED

- 用户明确废除当前方向所指分支后，清除该父 Subject 的当前方向指针；不自动改指其他分支。
- 若该分支同时是最终结论，也清除最终结论指针；其他分支及历史不受影响。

#### OQ-10 — 多层分支嵌套：CLOSED

- 每个 Subject 独立维护自己的当前方向与最终结论；每个指针只指向自己的直接子分支。
- 多层嵌套时各层指针可同时存在、互不覆盖；父级切换不改变子级指针。
- 恢复某分支保留其内部既有方向与最终结论；不从祖先、后代或兄弟分支推断其他层级状态。
- 对被废除分支的清理仅作用于直接指向该 Subject 的相应父级指针，不自动级联到其他层级。

#### OQ-11 — fork_anchor：CLOSED — 放弃，不恢复

- Subject 派生关系只表达来源 Subject，不记录或强制绑定派生时的来源消息锚点。
- 需要引用历史消息时，使用既有显式上下文引用机制；消息引用不改变派生关系。

以上五项裁决依据 DEV-TASK-173 Owner Decision Record，已落实于规范正文、关系/状态定义、交互规则、读写契约、不变量与验收场景；不再保留为待裁决问题。

## 15. 修订影响与后续边界

- V0.4 是基于已接受 V0.3 的下一版独立设计候选；V0.1、V0.2 与 V0.3 文件及 Blob 均保持不变（字节级不可变历史候选）。
- DEV-TASK-171 MINOR-2 已按复审处置要求正式解决：I-09 扩展为显式所有权不变量，AC-14 增加 owner 断言，新增 AC-25 全场景验证（§6.2、§10、§12）。
- DEV-TASK-172 复审 NIT 处置：NIT-1 已修复（AC-25 明确 Setup 前置条件）；NIT-2 已修复（DEV-TASK-173 追溯矩阵收窄 OQ-06 指针，仅指向分支规范本体）；原 DEV-TASK-171 NIT-3（fork_anchor）经 OQ-11 裁决为放弃，不恢复；NIT-4 仍为实现阶段验收核对项（abolished Subject 的归档 Discussion 历史读取路径在 UI 规范 V1.0 基线下确认存在且只读）。
- 本版不修改 UI 交互规范 V1.0、独立领域模型、消息可见性契约、Execution/Output 补遗或其他权威文档；这些文档与本文的统一修订需在 Owner 验收后由独立授权的规范修订任务处理。
- OQ-04 的前端方向裁决不触发任何仓库删除、代码修改或部署变更；实现类工作需另行立项与授权。
- OQ-07…OQ-11 已由 Owner 裁决并在 V0.4 正文落实；任何超出这些裁决的新行为仍须另行提交 Owner 决定。
- 本版不授权数据库/API/协议/代码实现、数据删除、迁移或任何双端策略执行。

## 16. V0.4 自检状态

- [x] OQ-01：一等 Discussion 正式关闭；Option A 映射保留说明解除；Root Subject 退役维持。
- [x] OQ-02：GoalDiscussion 历史不自动继承；显式引用保留所有权；自有/引用区分进入模型与 UI 语义。
- [x] OQ-03：Name 用户控制与确认流程进入实体职责、交互时序、读写契约与验收场景。
- [x] OQ-04：Vue 放弃、React 唯一方向；无冻结维护/双端策略条目；明确不授权仓库删除。
- [x] OQ-05：GoalDiscussion 无 member_team；无层级权限继承。
- [x] OQ-06：分支选择/恢复与生命周期正交；其细化规则由 OQ-07…OQ-10 的已决裁决补齐。
- [x] MINOR-2：Output 所有权不变量进入规范性条款（I-09）与验收场景（AC-14/AC-25）。
- [x] 分支选择与 abolished 严格分离；未选分支保留恢复能力。
- [x] 状态机、时序图、UI 边界、数据契约描述与验收场景按同一语义修订并相互一致。
- [x] Owner 已确认决策与设计候选以证据标签显式区分；OQ-07…OQ-11 均已关闭。
- [x] V0.1、V0.2 与 DEV-TASK-171 归档未被修改。
- [x] OQ-07…OQ-11：全部按 Owner Decision Record 关闭并进入规范正文、读写契约、不变量与验收标准。
- [x] DEV-TASK-172 MINOR-1：恢复与选择独立；恢复不改变当前方向或最终结论，选择必须由独立用户操作完成。
- [x] DEV-TASK-172 NIT-1：AC-25 补充 Setup 前置条件。
- [x] DEV-TASK-172 NIT-2：追溯矩阵中 OQ-06 行只引用分支选择规范本体，不再将 §15 作为宽泛指针证据。
- [x] DEV-TASK-173 ChatGPT 直接设计评审完成：PASS WITH CONDITIONS（0 BLOCKER / 0 MAJOR / 3 MINOR / 2 NIT）；不以独立复审作为前置条件。
- [ ] Owner 对 V0.4 设计验收完成。

**最终状态：V0.4 设计候选已完成 ChatGPT 直接设计评审，等待 Owner Design Acceptance；不构成任何实现授权。**
