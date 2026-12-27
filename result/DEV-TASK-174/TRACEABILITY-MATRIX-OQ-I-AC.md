# DEV-TASK-174 — OQ / I / AC 完整追溯矩阵

- 日期：2026-12-27（修订轮 1：同日按项目控制会话评审同步——PM 元素登记扩充 PM-13/PM-14/PM-10-B、API-1 改为统一时间线读面、新增 §6 修订轮新增断言登记；修订记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 1）**
- 语义来源：HCI-01 V0.4 accepted candidate（I-01…I-28、AC-01…AC-32、§14 OQ 归档）+ [ODR](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md)（OQ-07…OQ-11 + 跨域要求 + MINOR-2 澄清）
- 设计元素代号：
  - **PM-x** = [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) 章节元素（PM-1 goal_discussion；PM-2 subject_discussion；PM-3 subject+双指针+legacy 留痕列；PM-4 message XOR 归属；PM-5 context_reference（统一序列空间，R5）；PM-6 execution 源绑定；PM-7 manifest 引用条目；PM-8 output provenance；PM-9 goal_chat 行（WriteEpoch、无 current_subject_id、goal_discussion_id 反向列）；PM-10 直接子级 FK+active 目标触发器；**PM-10-B 废除侧反向触发器（R4）**；PM-11 废除事务（R3 显式锁序）；PM-12 migration 重建（R2/R6 修订：root 迁出 + inactive fail-closed）；**PM-13 1:1 恰好一个互指 FK（R1）**；**PM-14 全局锁序与并发交错矩阵（R3）**）
  - **API-x** = [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 路由族（API-1 Discussion 读面：**统一时间线 timeline（R5）**+引用投影；API-2 消息追加；API-3 显式引用创建；API-4 Subject 创建/派生（client_request_id 幂等，R7-5）；API-5 当前方向/最终结论指针；API-6 废除；API-7 正式命名（服务端确认事实，R7-2）；API-8 Execution 族（既有兼容）；API-9 Output 族；API-10 Goal 族；API-11 错误信封与幂等）
  - **UI-§x** = [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md) 章节（§5 为统一时间线呈现，R5）
  - **RC-§x** = [V04-REVISION-CANDIDATES.md](V04-REVISION-CANDIDATES.md) 节（§B §4/§5/§7 为 R5 统一序列语义）
  - 后续测试代号：**BT-xx**（ai-pm 集成/领域测试，Backend Task 交付）、**CT-xx**（API 契约测试）、**FT-xx**（frontend vitest 交互测试）；具体测试标识符由实现 Task 定义，本矩阵锁定「必须覆盖的断言」。

## 1. OQ-01…OQ-11 → 设计元素

| OQ | 裁决要点 | 物理模型 | API | UI | 规范候选 | 后续测试断言（BT/CT/FT） |
|---|---|---|---|---|---|---|
| OQ-01 | 一等 Discussion；GoalChat↔GoalDiscussion 1:1；Subject↔SubjectDiscussion 1:1；Message 恰属一个 Discussion；不复用 Root Subject | PM-1/PM-2 + **PM-13（双向互指 FK「恰好一个」，R1）**；PM-4（XOR CHECK） | API-1/2 | UI-§2/§4 | RC-§A/§B | BT：建 GoalChat 必产生唯一 GoalDiscussion、建 Subject 必产生唯一 SubjectDiscussion、双 Discussion 写入互斥（BT-GC-02/03、BT-SJ-03，R1）；CT：路由存在性与 404 口径；FT：初始态无 Root 概念（AC-UI-201） |
| OQ-02 | 新 Subject 零继承；显式引用保留所有权；区分自有/引用 | PM-5（引用表，无正文复制，统一序列占号 R5）；PM-4 | API-3；API-4（创建无引用副作用） | UI-§5.2/§6 | RC-§B§4/RC-§F3 | BT：新 SubjectDiscussion 消息数为 0、无自动引用行；引用后源消息 discussion 归属不变；引用实时读取全量正文（无快照列）；CT：引用创建/校验/错误码 + timeline 双类条目同序列（R5）；FT：来源标识与状态徽标呈现（AC-UI-206 修订版/203） |
| OQ-03 | Name 用户控制；AI 建议须确认；直接输入即确认 | PM-3（name 列 + 确认来源字段） | API-7（用户确认事实；AI/Worker 拒绝） | UI-§9 | RC-§F/RC-§A | BT：AI 身份提交改名 403、无确认事实 4xx；FT：建议不预填不自动提交（AC-UI-215） |
| OQ-04 | Vue 放弃；React 唯一方向 | N/A（无后端影响） | N/A | UI-§1/§14 | RC-§F | N/A 设计断言；实现 Task 落位 frontend 仓库（见任务拆分） |
| OQ-05 | GoalDiscussion 不设 member_team；无层级团队权限继承 | PM-1（无 member 列）；与 GoalChat 级 collaboration_mode（DEV-TASK-168）明确分层 | API-1（GoalDiscussion 读面无 member 字段） | UI-§2.2 | RC-§A | BT：goal_discussion schema 无 member 列；member_team 行为仍为 GoalChat 级（回归既有测试）；CT：GoalDiscussion DTO 无 member_team 字段 |
| OQ-06 | 分支选择/恢复独立于生命周期；未选分支保留可恢复；无新生命周期状态 | PM-3（指针列，非状态列）；PM-2 | API-5；API-1（恢复=读原 Discussion，无状态端点） | UI-§6/§7 | RC-§B/§C | BT：选择/恢复前后 subject/discussion 状态不变、消息归属不变；FT：未选分支可见可恢复（AC-UI-210/211） |
| OQ-07 | 最终结论用户明确选择并持久化；可空可改选；abolished 不可为目标；最多一个；与当前方向独立 | PM-3（final_conclusion 列 + active 目标触发器 PM-10） | API-5 | UI-§7.1/7.2 | RC-§A | BT：非 active 目标写入被拒；改选不废除旧分支；CT：400/409/422 错误码；FT：独立控件互不影响（AC-UI-208） |
| OQ-08 | 当前方向持久化：仅指向自己直接子分支或空；切换/清空不动其他维度 | PM-3（current_direction 列 + PM-10 直接子级 FK） | API-5 | UI-§7 | RC-§A | BT：跨 GoalChat/后代/兄弟目标被 FK 或触发器拒绝；清空不影响 final_conclusion；FT（AC-UI-208/209） |
| OQ-09 | 废除当前方向所指分支 → 清除指针；不自动改指；兼为最终结论则双清 | PM-11（废除事务清除直接父两指针） | API-6 | UI-§8（六项确认信息第④⑤项） | RC-§A | BT：废除后父指针为 NULL、兄弟指针不变、无自动改选；FT（AC-UI-214） |
| OQ-10 | 多层嵌套各层独立；父切换不改子级；恢复保留内部指针；废除清理仅直接父 | PM-10（FK 表达直接子级）；PM-3；PM-11（仅直接父） | API-5/6 | UI-§7.2（多层呈现） | RC-§A | BT：P→B→C 嵌套各层指针互不覆盖；废除 C 仅清 B 的指针；FT（AC-UI-208 嵌套场景） |
| OQ-11 | fork_anchor 放弃；派生只表达来源 Subject；引用走显式机制 | PM-3（无 fork_message_id 列）；PM-5 | API-4（无锚点参数） | UI-§6.3 | RC-§A/§B/§E | BT：schema 无 fork 列（migration 重建验证）；CT：派生请求无 anchor 字段 |

## 2. I-01…I-28 → 设计元素

| 不变量 | 要点 | 设计落点（主） | 次要落点 | 后续测试断言 |
|---|---|---|---|---|
| I-01 | GoalChat 恰一个 GoalDiscussion | PM-1（UNIQUE(goal_chat_id)） | API-1 | BT 断言唯一性；CT 404 口径 |
| I-02 | Subject 恰一个独立 SubjectDiscussion | PM-2（UNIQUE(subject_id)） | API-4 | BT 唯一性 |
| I-03 | Message 恰属一个 Discussion；归属不可变 | PM-4（XOR CHECK；无归属更新端点） | API-2 | BT：CHECK 违例拒绝；无任何归属写路径 |
| I-04 | 派生不决定 Discussion 身份/归属/合并 | PM-3（derived_from 仅来源） | API-4 | BT：派生后两 Discussion 消息互不串扰 |
| I-05 | 不同 SubjectDiscussion 历史独立 | PM-2/PM-4 | API-1 | BT：并行写入两 Discussion 序列独立 |
| I-06 | 引用不得伪装自有消息 | PM-5（source 身份保留） | API-1（读取返回引用条目带来源）；UI-§5.2 | CT：读响应引用条目字段；FT 来源标识 |
| I-07 | 零继承；仅显式引用；不复制不转移 | PM-5；API-4 | RC-§B | BT：新 SubjectDiscussion 空历史 |
| I-08 | Execution 回复回源 Discussion | PM-6（源绑定不可变） | API-8；RC-§C/§D | BT：切换后回复仍写源 Discussion |
| I-09 | Output owner 恒 GoalChat；provenance 不变 | PM-8 | API-9；RC-§E | BT：废除/选择/恢复全流程后 owner 列不变 |
| I-10 | abolished 与 archived 分离 | PM-3/PM-2（两实体两状态） | API-6 | BT：废除后 subject=abolished 且 discussion=archived；分支选择不产生状态变化 |
| I-11 | queued/running 时拒废除且不取消 | PM-11（守卫） | API-6（409） | BT：守卫原子性（并发窗口无逃逸）；不产生 cancelled 副作用 |
| I-12 | 废除仅用户二次确认后执行 | API-6（确认事实 + active human） | UI-§8.1 | CT/BT：AI/Worker 身份 403；无确认事实拒绝 |
| I-13 | abolished 不可逆；重探索新建 | PM-3（CHECK 终态） | API（无恢复端点） | BT：abolished→active 无路径 |
| I-14 | 废除保留全部历史；owner 不变 | PM-11（无删除）；PM-8 | API-9 | BT：废除后消息/执行/manifest/output 全可读 |
| I-15 | 最终结论用户选择持久化；可空可改选；至多一个；改选不废除 | PM-3 | API-5 | BT/FT 同 OQ-07 |
| I-16 | Context Panel 固定三区；详情抽屉 | UI-§2 | — | FT 布局断言（AC-UI 系列） |
| I-17 | 两类 Discussion 上下文/时间线/输入目标区分 | UI-§4/RC-§B | API-1 | FT：切换四项同步 |
| I-18 | 指针操作/恢复不产生生命周期转换 | PM-3（无状态写入）；API-5 | UI-§7 | BT：指针操作后状态字段逐字节不变 |
| I-19 | 未选分支全历史保留可恢复 | PM-2/PM-4（无隐藏/删除） | API-1 | BT：未选分支历史完整可读 |
| I-20 | 指针/恢复/废除仅用户执行 | API-5/6 授权列 | UI-§7.3/§8 | CT/BT：非人类身份全端点拒绝 |
| I-21 | 正式名称仅用户确认 | API-7 | UI-§9 | 同 OQ-03 |
| I-22 | GoalDiscussion 无 member_team | PM-1 | API-1 | 同 OQ-05 |
| I-23 | 引用保留来源标识；不复制不转移 | PM-5 | API-1/3 | 同 OQ-02 |
| I-24 | 双指针独立持久化；仅 active 直接子分支；可空；abolished 不可目标 | PM-3/PM-10 | API-5 | BT：目标状态/层级校验全矩阵（同 GC/跨 GC/后代/兄弟/abolished） |
| I-25 | 恢复不改变指针；变更须独立用户操作 | API（恢复无写）；API-5 | UI-§7.2 | BT：恢复调用后指针值不变 |
| I-26 | 双指针互不隐式同步 | API-5（单维度事务） | UI-§7.2 | BT：set current 后 final 不变，反之亦然 |
| I-27 | 废除仅清直接父对应指针；无级联 | PM-11 | API-6 | BT：多级嵌套清理范围精确 |
| I-28 | 派生不记录 fork 锚点 | PM-3（无列） | API-4 | 同 OQ-11 |

## 3. AC-01…AC-32 → 场景/断言/测试

| AC | 场景 | 关键断言 | 后续测试（BT=ai-pm 集成；CT=契约；FT=frontend vitest） |
|---|---|---|---|
| AC-01 | 创建 GoalChat | 唯一 GoalDiscussion 存在；无 Root Subject | BT-GC-01；FT 初始态 |
| AC-02 | 创建 Subject | 独立 SubjectDiscussion；不复用他者 | BT-SJ-01 |
| AC-03 | 派生后历史独立 | B 有自己历史；A 消息仍属 A | BT-SJ-02 |
| AC-04 | 来源引用 | 引用带来源标识；不成为 B 新消息 | BT-REF-01；FT-REF |
| AC-05 | 消息写入 | 只写入目标 Discussion | BT-MSG-01；CT-APPEND |
| AC-06 | 异步回复 | 切走后回复写回源 | BT-EXE-01 |
| AC-07 | 零继承 + 显式引用 | 新 Subject 空历史；引用带来源、归属/正文不变；自有/引用可区分 | BT-REF-02（+DB 证据）；FT-REF |
| AC-08 | 最终结论明确选择 | 用户写入；AI 不可写入/推断 | BT-PTR-01；CT 授权拒绝 |
| AC-09 | 改选/未定 | 可改选 active；abolished 拒绝；至多一个；旧分支保留 | BT-PTR-02/03 |
| AC-10 | 废除权限 | AI/Worker/自动化不能废除 | BT-ABS-01 |
| AC-11 | 废除二次确认 | 六项信息展示；无确认不废除 | CT-ABS-01；FT-ABS |
| AC-12 | 在途守卫 | queued/running 拒绝；不取消；状态不变 | BT-ABS-02（含并发窗口注入） |
| AC-13 | 无在途废除 | abolished + archived | BT-ABS-03 |
| AC-14 | 历史保留 + owner 不变 | 全历史可追溯；owner=GoalChat；provenance 不变 | BT-ABS-04（Output 断言） |
| AC-15 | 不可逆 | 无恢复路径；新建 Subject | BT-ABS-05 |
| AC-16 | Workspace 三区+抽屉 | 详情不入消息流 | FT-UI-201 |
| AC-17 | 上下文隔离 | 时间线/输入目标/身份区分 | FT-UI-204/205 |
| AC-18 | Root 退役 | 无 Root/兼容层/双模型 | BT-DB-01（schema 断言） |
| AC-19 | 分支选择 | 状态不变；兄弟历史完整；无新状态值 | BT-PTR-04 |
| AC-20 | 清空当前方向 | 分支原状；结论不变；可再选 | BT-PTR-05 |
| AC-21 | 恢复不隐式选择 | 原 Discussion 续写；指针原值；零复制 | BT-RST-01；FT-UI-210 |
| AC-22 | 分支操作权限 | AI/Worker 不能设置/改选/清空/恢复/废除 | CT/BT 授权矩阵 |
| AC-23 | 命名确认 | 建议不生效；确认生效；直接输入生效；AI 无改名 | BT-NAME-01；FT-UI-215 |
| AC-24 | 无 member_team | Goal 层无该维度；解析来自 Subject/执行对象 | BT-DB-02；CT DTO 断言 |
| AC-25 | Output 所有权全场景 | Setup：P 下 S/T 两 active 子分支、S 有 Output、无在途；清空→恢复→切方向至 T→设 S 为结论→废除 S；每步 owner/provenance 不变；废除后结论指针（指向 S）清除、方向指针（指向 T）保持；无自动改选 | BT-OUT-01（全序列长用例） |
| AC-26 | React 唯一方向声明 | 文档层断言；不触发仓库删除 | N/A（治理检查项；无测试） |
| AC-27 | 双指针独立 | 互不干扰；均可空 | BT-PTR-06 |
| AC-28 | 多层指针隔离 | P→B→C 各层独立 | BT-PTR-07 |
| AC-29 | 恢复保留内部指针 | B 内部指针不变；P 指针不变 | BT-RST-02 |
| AC-30 | 废除清指针 | 仅对应指针；双指则双清；无替代 | BT-ABS-06 |
| AC-31 | 不级联 | 多层废除/选择不越层改写 | BT-ABS-07 |
| AC-32 | 无 fork 锚点 | 只记录来源；引用走显式机制 | BT-DB-03 |

## 4. N/A 声明

- AC-26：纯文档/治理断言，无运行时可测行为；由 Owner 验收与文档检查承载。
- Build/release/runtime/deployment 类验证：本任务为设计任务，无实现与部署授权（任务契约 §6 覆盖矩阵已声明 N/A）——实现 Task 的验证基线中重新声明。
- 其余 31 项 AC 全部 Applicable，均有测试落点。

## 5. 完备性声明

- OQ 11/11、I 28/28、AC 32/32 全覆盖；每行给出≥1 个物理/API/UI/规范落点与测试断言；无隐藏 N/A。
- 本矩阵为设计期锁定「断言」，不预写测试代码；测试标识符（BT/CT/FT-xx）由后续实现 Task 命名并回填映射。

## 6. 修订轮 1 新增断言登记（R1–R6 闭环测试落点；物理模型 PM-13/PM-14/§4 已定义用例细节）

| 修订项 | 新增断言（落点） | 承接 |
|---|---|---|
| R1 恰好一个 | BT-GC-02 聚合互指成立+拆对提交失败；BT-GC-03 并发 8 事务聚合创建全成功且互指完整；BT-SJ-03 同 Subject 重复 SD 被拒；BT-MIG-04 迁移后 NOT NULL/FK 生效 | PM-13 |
| R2 Root 迁出 | BT-MIG-01 迁移确定性；BT-MIG-05 root 归档完整性（计数+字段抽样+legacy 行=预检数）；迁移后 schema 断言：subject 无双 NULL 行、无 `uq_subject_single_root`、无 fork/current_subject 列（并入 AC-18 的 BT-DB-01） | PM-12 §4 |
| R3 锁序 | BT-CONC-01…10 交错矩阵全绿（≥50 次重复/例，真实并发连接）；死锁=设计缺陷返工 | PM-14 |
| R4 指针约束覆盖转换 | BT-ABS-08 翻状态不清指针→数据库异常回滚；BT-ABS-09 同事务先清后翻→通过；BT-PTR-08 并发指针 vs 废除无失效指针（=BT-CONC-01） | PM-10-B/PM-11 |
| R5 统一时间线 | CT：timeline 双类条目同序列返回、统一游标 keyset、并发追加稳定（BT-CONC-09 序号互斥）；引用 target_sequence 唯一索引生效；FT：统一时间线呈现、引用条目带来源标识与状态徽标（AC-UI-205/206 修订版） | PM-5/API-1/UI §5 |
| R6 inactive fail-closed | BT-MIG-02 inactive 种子→G-2 中止且全库回滚；BT-MIG-03 非终态 execution 种子→G-1 中止；分诊路径为 Owner 显式操作（无自动测试路径——设计断言：迁移永不伪造 abolished） | PM-12 §4.1/§4.5 |
| R7 命名信任 | CT：命名请求携带 `name_confirmed_by_user` 字段被忽略（不参与判定）；active-human 才可命名；服务端写入 `official_name_confirmed_by/at`；BT-NAME-01 原断言保留（AI 403、无服务端确认不生效） | API-7/PM-12 |
| R8 文档审计 | 非测试项；落点=冲突矩阵 §5 附录 + 后续文档修订任务清单（5.2） | V04-CONFLICT-MATRIX §5 |

- U-1…U-6 逐项性质分类见 [V04-CONFLICT-MATRIX.md §3](V04-CONFLICT-MATRIX.md)（修订轮 1 更新版）；分类不改变本表断言落点。
