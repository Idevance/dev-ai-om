# DEV-TASK-172 — OQ-01…OQ-06 → 原始 ODC-01…ODC-12 追溯矩阵

- 日期：2026-12-27
- 源 commit：3c1ada59（DEV-TASK-172 任务登记后的 main 基线；V0.3 候选交付前的起点）
- 前序设计：HCI-01 V0.2，blob `89d982c169cf58de893a82864d95787ec4dd2252`（不可变历史候选）
- 原始设计：HCI-01 V0.1 §14，blob `940db5e00603741988ac1a478728a66342f6c3c6`（不可变历史候选）
- 前序追溯矩阵：DEV-TASK-171 [D-TO-ODC-TRACEABILITY-MATRIX.md](../DEV-TASK-171/D-TO-ODC-TRACEABILITY-MATRIX.md)，blob `165af58d00102bac9920388683a2a7dcfd2496d8`（不可变）
- Owner 决策记录（DEV-TASK-172）：[OWNER-DECISION-RECORD.md](OWNER-DECISION-RECORD.md)
- 本矩阵是独立追溯工件；不改写任何原始 ODC 编号、DEV-TASK-171 轮 D/OQ 编号或决策登记。

## 1. 编号纪律

- **D-01…D-12** 是 2026-12-27 Owner Review 聊天决策编号（DEV-TASK-171 轮）。
- **ODC-01…ODC-12** 是 HCI-01 V0.1 §14 原始问题编号；标题、问题与编号不变，本矩阵只更新处置状态。
- **OQ-01…OQ-05（Owner 本轮裁决）** 与 V0.2 §14 提出的 OQ-01…OQ-05 主题一一对应（Owner 回答沿用了 V0.2 的问题编号）。
- **OQ-06 编号冲突警示**：V0.2 §14 OQ-06 的主题是"'最终只有一个结论'的产品表达"，Owner 未回答；该问题在本矩阵与 V0.3 中承继为 **OQ-07**。Owner 本轮裁决的 OQ-06 是一个不同问题——"Subject 分支选择与恢复"。两个 OQ-06 不得混淆。
- 本轮新增未决问题编号为 OQ-07…OQ-11。
- 编号相似不构成语义对应；原始 ODC 的关闭仅依据 DEV-TASK-172 Owner Decision Record 的精确语义。

## 2. Owner 裁决到 V0.3 章节、图示、状态机、时序、UI、契约与验收的映射

| Owner 裁决 | 决定（精确语义） | V0.3 规范条款 | 图示/状态机 | 时序图 | UI 协调 | 数据契约描述 | 不变量 | 验收场景 |
|---|---|---|---|---|---|---|---|---|
| OQ-01（原 ODC-01） | 一等 Discussion；GoalChat↔GoalDiscussion 1:1；Subject↔SubjectDiscussion 1:1；每条 Message 恰属一个 Discussion；不复用 Root Subject 作 Goal 级锚点 | §3.1–3.3、§4.1（含 Option A 映射保留说明解除） | §3.1 ER 图 | §9.1/9.2（沿用） | §8.3（沿用） | §11.1 前四行 | I-01/02/03 | AC-01/02/05/18 |
| OQ-02（原 ODC-05） | 新 Subject 不自动继承 GoalDiscussion 历史；允许显式引用；引用不复制、不转移所有权；区分自有消息与外部引用；创建不静默扩大上下文 | §4.3、§4.4.3/4.4.5、§5.1 | §3.1（无新增实体；引用为上下文语义） | §9.6 | §8.5（引用来源标识） | §11.1 Explicit context reference 行；§11.2 引用三条 | I-07/I-23 | AC-04/07 |
| OQ-03（原 ODC-10） | Goal/Subject Name 用户最终控制；AI 可建议；正式名称建立/修改须用户确认；AI 不得自行定名或改名 | §3.4 | —（无状态机变化） | §9.7 | §8.5（建议形态呈现、不预填） | §11.1 Formal name change 行；§11.2 名称确认条 | I-21 | AC-23 |
| OQ-04（原 ODC-11） | Vue 放弃；React 唯一后续前端方向；无冻结维护/双端兼容/双端迁移策略；不授权删除仓库或代码变更 | §1.1 目标 6、§1.2、§8.6、§15 | — | — | §8.6（UI 协调以 React 为目标前端） | —（产品方向决策，无契约对象） | —（方向声明；AC-26 验证设计口径） | AC-26 |
| OQ-05（原 ODC-12） | GoalDiscussion 不设置 member_team；团队成员关系由具体 Subject 或执行工作对象管理；无 GoalDiscussion 层级权限继承 | §6.1 | — | — | — | §11.1 GoalDiscussion 行注记；§11.2 读取面条目 | I-22 | AC-24 |
| OQ-06 | Subject 可有多个子分支；用户可选子分支为当前方向；选择不永久废除同级分支；未选分支保留并可恢复沿用原 Subject/Discussion；不新增生命周期状态；与生命周期/废除独立；用户专属；不推导自动级联 | §5.4（5.4.1–5.4.4）、§7.7、§15 | §3.1 图注（分支选择不新增实体/边）；§7.2/7.3 图注（不产生转换） | §9.4（选择/取消）、§9.5（恢复） | §8.5（选择与导航分离、未选分支可见、AI 不得触发） | §11.1 Branch selection 行；§11.2 分支请求条 | I-18/I-19/I-20 | AC-19/20/21/22 |
| MINOR-2 强制整改（DEV-TASK-171） | Output 权威归属始终 GoalChat；Subject 选择、取消选择、分支恢复或废除均不改变 Output 所有权；引用与来源关系仅为上下文/溯源 | §6.2 | §3.1（SUBJECT→OUTPUT provenance 边，NIT-1 同步修复）；§9.3 图注 | §9.3（废除成功分支注记 owner 不变） | — | §11.1 Output 行 | I-09（扩展）、I-14（强化） | AC-14（owner 断言）、AC-25（全场景） |

## 3. 原始 ODC-01…ODC-12 逐项处置终态

以下 ODC 名称和原始问题保持 V0.1 §14 原义。

| 原始编号 | V0.1 §14 原始问题（摘要） | 终态处置 | 依据/说明 |
|---|---|---|---|
| ODC-01 | Schema 策略：一等 Discussion 实体 vs 复用 Root Subject 作 Goal 级锚点 | **CLOSED（OQ-01，ACCEPT）** | 一等 Discussion 方向经 Owner 明确接受；V0.2 §4.1 的 Option A 映射保留说明由 OQ-01 裁决解除；DEV-TASK-171 决策补充记录保持历史证据不变。 |
| ODC-02 | 存量 Root Subject 处置 | 不适用 / 由新前提解决 | D-02 无历史数据、D-03 目标模型无 Root Subject；维持 DEV-TASK-171 矩阵处置。 |
| ODC-03 | 迁移策略 | 不适用 / 明确无需迁移 | D-02/D-03；维持 DEV-TASK-171 矩阵处置。 |
| ODC-04 | 是否保留 Subject→Subject 派生 | 已回答：保留，仅来源关系 | D-04；维持 DEV-TASK-171 矩阵处置。 |
| ODC-05 | 新 Subject 是否继承 Goal 级历史 | **CLOSED（OQ-02，ACCEPT）** | 不自动继承 GoalDiscussion 历史；显式引用允许且保留所有权；区分自有与引用；Subject 创建不静默扩大上下文范围。 |
| ODC-06 | Workspace 三 Tab 承载位置 | 已回答：方案 A | D-06 固定三区 + 抽屉/子面板；维持 DEV-TASK-171 矩阵处置。 |
| ODC-07 | 废除与在途执行的守卫 | 已回答 | D-07：queued/running 阻断、不自动取消；维持 DEV-TASK-171 矩阵处置。 |
| ODC-08 | Subject 状态值：abolished vs inactive | 已回答：abolished | D-08：与 SubjectDiscussion archived 分离；维持 DEV-TASK-171 矩阵处置。 |
| ODC-09 | 是否提供废除恢复 | 已回答：不可恢复 | D-09：abolished 不可逆；维持 DEV-TASK-171 矩阵处置。 |
| ODC-10 | Name 所有权细节 | **CLOSED（OQ-03，ACCEPT）** | Goal Name 与 Subject Name 用户最终控制；AI 可建议；正式名称建立/修改须用户确认；AI 不得自行定名或改名。 |
| ODC-11 | Vue 生产端协调策略 | **CLOSED（OQ-04，ACCEPT）** | Vue 前端放弃；React 是唯一后续前端方向；无冻结维护/双端兼容/双端迁移策略；"冻结 vs 同步"备选框架失效；不授权仓库删除或代码变更。 |
| ODC-12 | member_team 是否允许 Goal 级 Discussion 开启 | **CLOSED（OQ-05，ACCEPT）** | GoalDiscussion 不设置 member_team；团队成员关系由具体 Subject 或执行工作对象管理；不引入 GoalDiscussion 层级团队权限继承。 |

## 4. 明确禁止的错误映射

- Owner 本轮 OQ-06（Subject 分支选择与恢复）≠ V0.2 §14 OQ-06（"最终只有一个结论"的产品表达）；后者未回答，承继为 OQ-07。
- 分支选择 ≠ abolished / archived / 删除 / 永久失效；分支恢复 ≠ abolished→active。
- 未选分支 ≠ 被废除分支：未选分支保留 Subject、Discussion 与全部历史并可恢复。
- 分支选择、取消选择与恢复不产生任何 Subject/SubjectDiscussion 生命周期状态转换；不新增生命周期状态值。
- 聊天 D-10 ≠ 原始 ODC-10（Name 所有权）；聊天 D-11 ≠ 原始 ODC-11（Vue 策略）；聊天 D-12 ≠ 原始 ODC-12（member_team）；聊天 D-05 ≠ 原始 ODC-05（历史继承）——继承 DEV-TASK-171 矩阵 §4 全部禁令。
- OQ-04 的"React 唯一方向"不授权删除 Vue 仓库或修改任何前端实现。
- 设计团队推荐方案与 V0.3 设计候选不等于 Owner 决策。

## 5. 剩余未决问题（本轮裁决未覆盖）

| 编号 | 问题 | 来源 | V0.3 承载位置 |
|---|---|---|---|
| OQ-07 | "最终只有一个结论"是否显式持久化、是否允许更改、未选定状态如何表达 | 承继 V0.2 §14 OQ-06（Owner 本轮未回答） | V0.3 §5.2、§14.2 |
| OQ-08 | 分支选择"当前方向"的持久化形态（是否持久化、记录形态、可否为空） | OQ-06 刻意不覆盖的细节 | V0.3 §5.4.3、§14.2 |
| OQ-09 | 当前选中分支被废除时父 Subject 方向指针的处理（不预设自动行为） | OQ-06 刻意不覆盖的细节 | V0.3 §5.4.4、§14.2 |
| OQ-10 | 多层分支嵌套下"当前方向"的呈现与语义边界（不自动级联已定，嵌套呈现未决） | OQ-06 刻意不覆盖的细节 | V0.3 §14.2 |
| OQ-11 | fork_anchor（派生分叉锚点）机制恢复或放弃 | 承继 DEV-TASK-171 NIT-3 | V0.3 §14.2 |

## 6. MINOR-2 整改核验

DEV-TASK-171 独立复审 MINOR-2 要求"增加显式验收条件断言历史 Output 所有权不转移、provenance 完整"。V0.3 整改证据：

- 规范性条款：V0.3 §6.2（显式列出"Output 的权威归属始终是 GoalChat；Subject 选择、取消选择、分支恢复或 Subject 废除均不改变 Output 所有权；来源关系只表达上下文或溯源，不转移所有权"）；不变量 I-09 扩展、I-14 强化。
- 验收场景：AC-14 通过条件显式断言"所有历史 Output 的 owner 仍为 GoalChat，provenance 保持不变，无转移或重挂"；新增 AC-25 对选择/取消/恢复/切换/废除逐场景验证 owner 与 provenance 不变。
- 覆盖面：不仅覆盖废除（MINOR-2 原始证据场景），也覆盖 OQ-06 引入的选择/取消/恢复操作面。

## 7. 追溯结论

- OQ-01…OQ-06 六项裁决全部映射到 V0.3 的规范条款、图示/状态机、时序图、UI 协调、数据契约描述、不变量与验收场景；映射完整性见 §2 表。
- 原始 ODC-01、ODC-05、ODC-10、ODC-11、ODC-12 以 Owner 精确裁决语义正式关闭；编号与原义未复用、未重排、未改写。
- DEV-TASK-171 MINOR-2 的强制整改已进入规范性条款与验收场景（§6）。
- 剩余未决问题 OQ-07…OQ-11 显式登记，等待 Owner；设计候选不得自行解释。
- 本矩阵不授权实现。
