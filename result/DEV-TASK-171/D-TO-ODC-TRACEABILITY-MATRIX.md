# DEV-TASK-171 — D-01…D-12 → 原始 ODC-01…ODC-12 追溯矩阵

- 日期：2026-12-27
- 源 commit：ff23d3a487382a44e794520f223fb2ef1d45101c
- 原始设计：HCI-01 V0.1 §14，blob 940db5e00603741988ac1a478728a66342f6c3c6
- Owner 决策补充：blob cc798c1fd8e61c13995a6e8895ca3171a90da07f
- 本矩阵是独立追溯工件；不改写任何原始 ODC 编号或决策登记。

## 1. 编号纪律

D-01…D-12 是 2026-12-27 Owner Review 聊天决策编号；ODC-01…ODC-12 是 HCI-01 V0.1 §14 原始问题编号。编号相似不构成语义对应，也不构成问题已回答的证据。D-01 Option A 保留决策补充记录中的映射保留说明。

## 2. 聊天决策到设计章节及原始 ODC 的映射

| 聊天决策 | Owner 决策要点 | V0.2 章节 | 对应原始 ODC | 处置与证据状态 |
|---|---|---|---|---|
| D-01 | 一等 Discussion；GoalDiscussion 与 GoalChat 1:1；Message 由 Discussion 拥有 | §3.1–3.2、§4、§11 | ODC-01 | **部分回答 / 映射保留**。方向与 ODC-01 的一等 Discussion 选项语义一致；决策补充仍要求保留 Option A 映射待确认注记，故不标记原始 ODC-01 无条件关闭。 |
| D-02 | 无历史数据，无需迁移 | §3.3、§11、§13 | ODC-02、ODC-03 | **解决原问题的前提**。存量 Root Subject 处置和迁移方案在无历史数据前提下不再适用；不设计迁移。 |
| D-03 | 新模型直接采用；Root Subject 整体退出目标模型，无兼容/映射/双模型 | §1.1、§3.3、§11、§12 AC-01/18 | ODC-02、ODC-03 | **目标模型已明确**。没有 legacy_root、适配层或双轨；不等于授权当前删除数据库/代码。 |
| D-04 | 保留 Subject 派生；只表达来源关系，不决定 Discussion 身份或消息归属 | §3.2、§4.3–4.4、§5.1 | ODC-04 | **已回答**：保留派生，且限定语义。 |
| D-05 | 不同探索方向有独立讨论历史；可引用来源 Subject 讨论作为上下文；最终只有一个结论 | §4.3、§5.1–5.3、§10、§12 | ODC-04（相关）；ODC-05 不由此回答 | **部分回答**。独立 SubjectDiscussion 与来源引用落实；不回答 GoalDiscussion 历史继承。不得将 D-05 当作 ODC-05 的答案。 |
| D-06 | Context Panel 固定三区；Subject 详情抽屉/子面板；不增加第四区、不混入 Chat | §8、§12 AC-16 | ODC-06 | **已回答：方案 A**。 |
| D-07 | queued/running Execution 阻止废除，不自动取消；无在途执行允许废除 | §7.4、§9.3、§10、§12 AC-12/13 | ODC-07 | **已回答并细化**：阻断且不自动取消。 |
| D-08 | Subject abolished 与 SubjectDiscussion archived 是不同实体状态；废除时同步归档 | §7.1–7.3、§7.4 | ODC-08（并涉及 ODC-07） | **已回答**：状态语义分离。 |
| D-09 | 废除不可逆；重新探索新建 Subject，可保留来源关系 | §5.3、§7.2、§12 AC-15 | ODC-09 | **已回答**：不恢复原 Subject。 |
| D-10 | 只有用户可废除；AI 仅建议；自动化不得绕过用户 | §7.5、§9.3、§12 AC-10 | 原始 ODC-07 相关但不等价；无直接 ODC 项 | **Owner 已确认，落实**。不得将 D-10 错配成 ODC-10。 |
| D-11 | 废除需要明确二次确认；展示不可逆、历史保留、在途限制 | §7.6、§9.3、§12 AC-11 | 原始 ODC-07 相关但不等价；无直接 ODC 项 | **Owner 已确认，落实**。不得将 D-11 错配成 ODC-11。 |
| D-12 | 最终 Subject 由用户选择；AI 可比较/推荐；选择不自动废除其他 Subject | §5.2、§10、§12 AC-08/09 | ODC-04/05 语义相关但不构成回答；无直接 ODC 项 | **Owner 已确认，落实**。不得将 D-12 错配成 ODC-12。 |

## 3. 原始 ODC-01…ODC-12 逐项处置

以下 ODC 名称和原始问题保持 V0.1 §14 原义。

| 原始编号 | V0.1 §14 原始问题 | 当前处置 | 依据/说明 |
|---|---|---|---|
| ODC-01 | Schema 策略：一等 Discussion 实体 vs 复用 Root Subject 作 Goal 级锚点 | **部分回答；保留映射确认** | D-01 明确一等 Discussion 方向，但 Owner Decision Record 保留 Option A 映射注记。V0.2 采用一等 Discussion 候选，不把原始 ODC-01 记为无条件关闭。 |
| ODC-02 | 存量 Root Subject 处置 | **不适用 / 由新前提解决** | D-02 无历史数据、无迁移；D-03 目标模型无 Root Subject，不保留 legacy_root。没有存量实体需要标记、展示或迁移。 |
| ODC-03 | 迁移策略 | **不适用 / 明确无需迁移** | D-02/D-03 明确无历史数据，不做 M1/M2/M3；不保留双模型。 |
| ODC-04 | 是否保留 Subject→Subject 派生 | **已回答** | D-04 保留派生；派生仅表达来源关系。D-05/D-12 不引入自动收敛。 |
| ODC-05 | 新 Subject 是否继承 Goal 级历史 | **未决，保持 OPEN** | Owner Decision Supplement §3 明确指出该问题未被回答。来源 SubjectDiscussion 的显式引用不是 GoalDiscussion 历史继承决策。 |
| ODC-06 | Workspace 三 Tab 承载位置 | **已回答：方案 A** | D-06 明确固定三区，Subject 详情抽屉/子面板承载 Overview、Domain Context、Outputs。 |
| ODC-07 | 废除与在途执行的守卫 | **已回答** | D-07：queued/running 阻断，不自动取消；无在途 Execution 可废除。 |
| ODC-08 | Subject 状态值：新增 abolished vs 复用 inactive | **已回答：abolished** | D-08：Subject 使用 abolished；SubjectDiscussion 使用 archived；两者不同。 |
| ODC-09 | 是否提供废除恢复 | **已回答：不可恢复** | D-09：abolished 不可逆；重探索创建新 Subject。 |
| ODC-10 | Name 所有权细节 | **未决，保持 OPEN** | 原始问题关于提议接受后 Subject Name 控制权及 Goal Name 规则；D-10 是废除权限，不是 Name 所有权。 |
| ODC-11 | Vue 生产端协调策略 | **未决，保持 OPEN** | D-11 是废除二次确认，不是 Vue 策略。 |
| ODC-12 | member_team 是否允许 Goal 级 Discussion 开启 | **未决，保持 OPEN** | D-12 是最终 Subject 选择权，不是 Goal 级 member_team。 |

## 4. 明确禁止的错误映射

- 聊天 D-10 ≠ 原始 ODC-10（Name 所有权）。
- 聊天 D-11 ≠ 原始 ODC-11（Vue 生产端策略）。
- 聊天 D-12 ≠ 原始 ODC-12（Goal 级 member_team）。
- 聊天 D-05 ≠ 原始 ODC-05（GoalDiscussion 历史继承）。
- D-05 的“最终只有一个结论”不得解释为强制收敛、自动选择、自动淘汰或自动废除。
- 设计团队推荐方案不等于 Owner 决策。

## 5. Owner 待答问题

1. D-01 Option A 的选项映射是否可正式视为原始 ODC-01 Option A 裁决？
2. 原始 ODC-05：新 Subject 是否继承 GoalDiscussion 历史？若是，继承边界和呈现方式是什么？
3. 原始 ODC-10：Subject/Goal Name 所有权规则是什么？
4. 原始 ODC-11：Vue 生产端采用冻结还是同步策略？
5. 原始 ODC-12：GoalDiscussion 是否允许 member_team？
6. “最终只有一个结论”是否需要额外持久化表达？若需要，具体语义由 Owner 决定；当前不设强制收敛状态机。

## 6. 追溯结论

矩阵保留了 D 与 ODC 两套编号的原始语义。原始 ODC-05、10、11、12 均明确 OPEN；ODC-01 保留映射确认；ODC-02/03 按无历史数据的新前提标记不适用/无需迁移；其余已回答项均附有明确决策来源。此矩阵不授权实现。
