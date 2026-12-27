# DEV-TASK-174 — OQ / I / AC 完整追溯矩阵

- 日期：2026-12-27（修订轮 1：PM-13/14/10-B、API-1 统一时间线、§6 断言登记；**修订轮 2：B1/B2/B3——新增 PM-15 统一时间线登记表、迁移阶段 A/B/C（0084/0085）、§6 R5/R6 更新、新增 §7 修订轮 2 测试断言登记（BT-MIG / BT-TL / BT-CONC-09）**；记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)、[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 2）**
- 基线：本轮实际基线 `origin/main=2bdf78726055d0568fd07983f67e54baabd70cd4`（修订轮 1 交付 `faf20d4388a34e9b60237fcf3d7b7098b852e667` 已包含在当前主线历史中）。本矩阵所有 BT/CT/FT 断言均为**已定义、尚未执行**（需实现任务阶段在真实环境执行）。
- 语义来源：HCI-01 V0.4 accepted candidate（I-01…I-28、AC-01…AC-32、§14 OQ 归档）+ [ODR](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md)（OQ-07…OQ-11 + 跨域要求 + MINOR-2 澄清）
- 设计元素代号：
  - **PM-x** = [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) 章节元素（PM-1 goal_discussion；PM-2 subject_discussion；PM-3 subject+双指针+legacy 留痕列（B2 修正状态/形状 CHECK + client_request_id）；PM-4 message 恰属一个 Discussion + timeline_entry 锚定（B3）；PM-5 context_reference（统一序列 `sequence`、1:1 绑定登记表，B3）；PM-6 execution 源绑定（归一化源 Discussion）；PM-7 manifest 引用条目；PM-8 output provenance；PM-9 goal_chat 行（WriteEpoch、无 current_subject_id、goal_discussion_id 反向列）；PM-10 直接子级 FK+active 目标触发器；**PM-10-B 废除侧反向触发器（R4）**；PM-11 废除事务（R3 显式锁序）；PM-12 其他写路径事务（含统一时间线取号配方，B3）；**PM-13 1:1 恰好一个互指 FK（R1，B1 修正 FK 列）**；**PM-14 全局锁序与并发交错矩阵（R3）**；**PM-15 discussion_timeline_entry 统一登记表（B3）**）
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
| I-03 | Message 恰属一个 Discussion；归属不可变 | PM-4（XOR CHECK + `timeline_entry` 复合延迟 FK 锚定 Discussion/序号；无归属更新端点） | API-2 | BT：CHECK 违例/跨 Discussion 锚错配拒绝（BT-TL-09）；无任何归属写路径 |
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
| R1 恰好一个 | BT-GC-02 聚合互指成立+拆对提交失败；BT-GC-03 并发 8 事务聚合创建全成功且互指完整；BT-SJ-03 同 Subject 重复 SD 被拒；BT-MIG-07 迁移后 NOT NULL/DEFERRABLE FK 生效 | PM-13 |
| R2 Root 迁出 | BT-MIG-01 迁移确定性 + 每条 message 对应 1 条 timeline entry；BT-MIG-08 root 归档完整性（计数+字段抽样+legacy 行=预检数）；迁移后 schema 断言：subject 无双 NULL 行、无 `uq_subject_single_root`、无 fork/current_subject 列（并入 AC-18 的 BT-DB-01） | PM-12 §4 |
| R3 锁序 | BT-CONC-01…10 交错矩阵全绿（≥50 次重复/例，真实并发连接）；死锁=设计缺陷返工 | PM-14 |
| R4 指针约束覆盖转换 | BT-ABS-08 翻状态不清指针→数据库异常回滚；BT-ABS-09 同事务先清后翻→通过；BT-PTR-08 并发指针 vs 废除无失效指针（=BT-CONC-01） | PM-10-B/PM-11 |
| R5 统一时间线（B3 更新） | CT：timeline 双类条目同序列返回、统一游标 keyset + `kind` 绑定、并发追加稳定（BT-CONC-09 序号互斥）；DB 级 `uq_timeline_entry_discussion_sequence` 拒绝跨类型重复；引用字段 `sequence`；BT-TL-01…11 全绿；FT：统一时间线呈现、引用条目带来源标识与状态徽标、分页/过滤/刷新稳定（AC-UI-205/206/221 修订版） | PM-15/PM-4/PM-5/API-1/UI §5 |
| R6 inactive fail-closed（B2 更新） | 移入 §7 BT-MIG：BT-MIG-02（无 inactive / 全部已分诊）、BT-MIG-03（部分未分诊→G-2 中止全回滚）、BT-MIG-04（分诊中断重试/幂等/改判）、BT-MIG-05（正式迁移中断重试）；分诊路径为 Owner 显式授权操作（测试 fixtures 仅模拟 Owner 调用函数，迁移永不伪造 abolished/abolished_at） | PM-12 §4.1/§4.5、MIGRATION-0084-0085-EXECUTABLE-SQL |
| R7 命名信任 | CT：命名请求携带 `name_confirmed_by_user` 字段被忽略（不参与判定）；active-human 才可命名；服务端写入 `official_name_confirmed_by/at`；BT-NAME-01 原断言保留（AI 403、无服务端确认不生效） | API-7/PM-12 |
| R8 文档审计 | 非测试项；落点=冲突矩阵 §5 附录 + 后续文档修订任务清单（5.2） | V04-CONFLICT-MATRIX §5 |

- U-1…U-6 逐项性质分类见 [V04-CONFLICT-MATRIX.md §3](V04-CONFLICT-MATRIX.md)（修订轮 2 更新版）；分类不改变本表断言落点。

## 7. 修订轮 2 测试断言登记（B1/B2/B3；全部为「已定义、尚未执行」——需实现任务阶段在真实 PostgreSQL 落地）

> 本任务未连接任何数据库、未执行迁移；以下仅设计断言。执行责任：Backend 实现 Task（迁移/仓储/并发）与 React 实现 Task（UI 语义）；BT 类由实现 Task 在真实 PostgreSQL 上执行并回填结果。

### 7.1 B1/B2 迁移与分诊（BT-MIG，fixtures 在 0076–0083 旧 schema 上按顺序实际执行 0084→分诊→0085 文件）

| ID / 场景 | 断言（通过条件） | 对应验收要求 |
|---|---|---|
| BT-MIG-01 无 inactive（正常路径 + 实际 DDL/DML 顺序） | 0084+0085 单事务全绿；从旧 schema 直接执行文件无「先使用后创建」错误（丰富 fixture：root、root 直接子行、多层派生、多 subject 消息、execution、output、activation/refresh、member_assignment）；同 dump 两次迁移结果逐表一致（确定性）；每条历史 message 恰有 1 条 entry 且 1:1 互指 | B1 可执行顺序；无 inactive 场景 |
| BT-MIG-02 全部 inactive 已分诊（部分 abolished / 部分 legacy_inactive） | 0085 成功；每行 status 与台账 outcome 一致；`abolished_at = decided_at`（≠ updated_at、≠ 迁移 now()）；`legacy_inactive` 的 `abolished_at IS NULL`；两类 SD 均 `archived` 且 `archived_at=decided_at`；legacy_inactive 行被指针 FK/触发器/写入路径拒绝；新状态 CHECK 仅允许 active/abolished/legacy_inactive | B2 全部已分诊；Owner 两类映射 |
| BT-MIG-03 部分 inactive 未分诊 | 0085 在 S0 G-2 RAISE `migration_0085_inactive_untriaged`；事务全回滚：旧 schema 完整（main_conversation 在、无 goal_discussion、无 timeline entry、无新 CHECK）；0084 台账保留；pending 视图列出未决行 | B2 部分未分诊 fail-closed |
| BT-MIG-04 分诊中断后重试 | 分诊中途 Ctrl-C/断连后：已提交调用保留、未提交不产生记录；pending 视图准确列出剩余行；0085 仍被 G-2 阻止；重试同一决定：幂等（无新 revision、返回既有）；改判：追加 revision 且 effective/pending 按最新 revision 生效；Batch 需 Owner 授权且 target_migration 匹配、decided_at ∈ [authorized_at, now()]；直接 UPDATE/DELETE/TRUNCATE 台账/批次行被触发器拒绝 | B2 中断重试；审计留痕；Owner 授权不伪造 |
| BT-MIG-05 正式迁移中断后重试 | 在 S5 后注入错误：0085 事务整体回滚（DDL 全部撤销、回旧 schema + 0084 台账）；无半迁移对象；修正后重跑 0085 成功 | B1/B2 正式迁移中断重试 |
| BT-MIG-06 非静止前置 | 非终态 execution / cognition_refresh / member_assignment 种子 → G-1 RAISE `migration_0085_not_quiescent`；版本不符 → G-0 拒绝；全部回滚 | 迁移前置守卫 |
| BT-MIG-07 迁移后约束生效 | PM-13 双向 NOT NULL + DEFERRABLE FK（拆对提交失败）；PM-10/PM-10-B 触发器；直接子级 FK；新 `uq_timeline_entry_*`；延迟 FK 在提交边界拒绝孤儿 entry/错配子行 | 约束建立时点与生效 |
| BT-MIG-08 Root 归档与无孤儿 | `subject_legacy_root` 计数=旧 root 计数、字段抽样一致；legacy activation/refresh 计数一致且 live 中已删除；live root=0；`uq_subject_single_root` 不存在；root 直接子行 `derived_from_subject_id IS NULL` 且 `legacy_root_subject_id=旧 root id`；全库派生边无悬空引用（原历史关联无孤儿） | B1 Root 整行迁出、保留历史关联 |
| BT-MIG-09 历史序列确定性 | 按目标 Discussion 以 `(旧 sequence ASC, 旧 id ASC)` 重编号后每 Discussion 统一序列 1..n 连续、无重复无遗漏、保序；`next_sequence=max(sequence)`；无空 Discussion 时 next_sequence=0；旧 `uq_message_sequence`/conversation/subject 归属列已不存在 | B3 迁移历史确定性排序；无重复无遗漏 |
| BT-MIG-10 Output owner 不变 | 迁移前后 `output` 计数与 `(id, goal_chat_id, ...)` 行签名 md5 一致；`provenance_goal/subject_discussion_id` XOR 恰一且映射正确；`source_subject_id` 已删除；废除/归档操作不触碰 output | 迁移前后 Output owner 不发生变化；V0.4 I-09 |
| BT-MIG-11 后核验 SQL 可执行 | 阶段 D 全部核验查询可执行且返回预期零异常：abolished/legacy_inactive 计数=台账分诊计数；无旧 status='inactive' 残留；非 active SD 必 archived；双指针全 NULL；结构残留为零；历史引用读取不变 | 迁移完成后数据一致性核验 |

### 7.2 B3 统一时间线（BT-TL；真实并发连接、≥50 次重复/例；同时落 API 契约 §3.1 与 UI AC-UI-221）

| ID / 场景 | 断言（通过条件） |
|---|---|
| BT-TL-01 同一 Discussion 并发新增 Message | N 个并发事务追加 user 消息（无在途 execution 场景用 system/team 或分 Discussion 批量直写仓库层）：每个提交均成功、序号互不重复、最终 `SELECT sequence ... ORDER BY sequence` 为 1..n 连续无空洞、`next_sequence=max`；`message` ↔ `timeline_entry` 1:1 无失配 |
| BT-TL-02 同一 Discussion 并发新增 Reference | M 个并发事务创建引用：序号互不重复、与消息共享同一序列、无空洞；每条 reference 恰 1 条 `entry_kind='context_reference'` entry 并 1:1 互指；无重复对（`uq_context_reference_unique_pair` 幂等） |
| BT-TL-03 Message 与 Reference 并发新增 | 同一 Discussion 内 N 写 Message 与 M 写 Reference 同时并发：全部成功；合并序列 1..(N+M) 无重复无遗漏（数据库唯一约束 `uq_timeline_entry_discussion_sequence` 无冲突错误）；两类数量=各自子表计数 |
| BT-TL-04 并发请求发生事务回滚 | 并发事务在取号后、提交前注入失败回滚：其取得的序号被释放并可由后续事务重新使用；已提交序列最终 1..n 连续无空洞；不存在孤儿 entry（延迟 FK + 回滚）；`next_sequence=max` |
| BT-TL-05 分页期间持续新增条目 | 读页 1（limit=k）恰在游标处；并发追加 ≥N 条后继续用原 `next_cursor` 分页：已返回前缀完全不变不重复，新条目仅以更大序号出现在后续页；遍历全部页得到最终完整序列无漏项；相同游标重复请求（无新增）返回相同页，有新增时前缀相同仅后续追加 |
| BT-TL-06 按 kind 过滤后继续分页 | 交替消息/引用序列中用 `kind=message` / `context_reference` 分页：每页仅含目标 kind、序保持递增、`next_cursor` 携带真实 sequence 与 `k`；继续分页续上后续匹配项无跳号漏项；携带 `cursor.k` 与请求 `kind` 不一致 → 400 `invalid_cursor`；切换过滤从头加载结果正确 |
| BT-TL-07 相同游标重复请求 | 同一有效 cursor 重复调用返回字节等价页（无并发变化时）；malformed/坏版本/跨 Discussion/非正整数 sequence/非法 kind cursor → 400 `invalid_cursor`；`limit` 越界 → 400 `invalid_limit` |
| BT-TL-08 迁移历史记录无重复无遗漏 | 迁移后每 Discussion 的 entry 数=旧消息数，sequence 1..n 连续，无重复无遗漏；`next_sequence=max`；重复执行迁移（失败重试）不产生重复 entry 或重复序号（迁移前回滚保证） |
| BT-TL-09 exactly-one 数据库拒绝 | 直接 SQL 尝试：①仅插 entry(message kind) 不插 message → 提交被延迟 FK 拒绝；②仅插 message 不插 entry → NOT NULL/FK 拒绝；③entry 同时带 message_id 与 context_reference_id 或都不带 → CHECK 拒绝；④两个 message 指向同一 entry（或 message 指向别的 message 的 entry）→ UNIQUE/复合 FK 拒绝；⑤entry.sequence 与 message.sequence 不一致或 Discussion 不一致 → `fk_message_timeline_entry_anchor` 拒绝；⑥kind 与子表不匹配 → 复合 FK 拒绝；⑦直接插入 entry 且 sequence > discussion.next_sequence → 守卫触发器拒绝 |
| BT-TL-10 删除/归档行为 | 归档/废除（status 翻转）不删除任何 entry/message/reference，读取完整（NIT-4）；Alpha 无 DELETE 路径回归；若事务内单删 child 或 entry 未清对侧 → 提交被延迟/立即 FK 拒绝 |
| BT-TL-11 并发与全局锁序组合 | BT-CONC-09：Message 追加 vs Reference 创建并发（含同源消息/同目标/不同目标）无死锁、序号唯一连续；BT-CONC-10 全矩阵回归，断言无 entry 与子行失配、无跨类型重号；Worker finalize 取号与用户追加/引用并发同序 |

### 7.3 路径 B3 API/UI/IVP 一致性断言

| ID | 断言 |
|---|---|
| CT-TL-01 | `GET .../timeline` 响应 `entries` 按 `sequence` 严格升序、`next_cursor` 为 base64url 不透明串；`kind`/`cursor` 交互与 §3.1 编码解码一致；ReferenceView 字段为 `sequence`（无 `target_sequence`）；来源消息实时读取（不复制列）。 |
| FT-TL-01（AC-UI-221） | 加载更多原样使用 `next_cursor`；同游标重复请求幂等合并（按 `entry_kind+sequence`）；kind 过滤切换从头加载、不跨过滤复用游标；`invalid_cursor` 回退首屏；并发新增仅在后续页/刷新后出现；不本地排序/自造序号（React 实现 Task 阶段执行）。 |
| FT-LI-01（AC-UI-222） | `legacy_inactive` Subject/Discussion 只读浏览、无写入/指针/废除入口、不显示 abolished 语义；历史引用实时渲染带「历史保留（legacy_inactive）」标识（React 实现 Task 阶段执行）。 |

**执行分级**：上述 BT-MIG / BT-TL / CT-TL / FT 全部为**已定义但尚未执行**；BT 类归实现任务阶段（真实 PostgreSQL + 并发连接）；FT 类归 React 实现任务阶段。本轮仅完成静态设计与 SQL 顺序审查（见 [REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)），不得表述为测试已通过。
