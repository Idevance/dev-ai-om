# DEV-TASK-174 — OQ / I / AC 完整追溯矩阵

- 日期：2026-12-27（修订轮 1：PM-13/14/10-B、API-1 统一时间线、§6 断言登记；修订轮 2：B1/B2/B3——PM-15 统一时间线登记表、迁移阶段 A/B/C（0084/0085）、§7 BT-MIG / BT-TL / BT-CONC-09；修订轮 3：B2 授权可信性/完整快照与 B3 严格追加/不可变性/分页契约测试断言登记（BT-AUTH / BT-SNAP / BT-TL-12…21）；**修订轮 4：B2-1 并发串行化 BT-TXN-01…05、B2-2 归属二次验证 BT-TOCTOU-01…06、B3-1 函数能力隔离 BT-CAP-01…06（§7.6）**；**修订轮 5：事务隔离级别保证 BT-ISO-01…08、schema USAGE 与权限闭环 BT-CAP-07…12（§7.7）**；**修订轮 6：DEV-032 同步——U-5/U-6 已决、Vue 3 唯一规划前端、HTTP/IVP 状态分层（不新增/修改测试断言语义）**；记录见 [REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)、[REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md)、[REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 6）**（Backend baseline 已由 Owner 于 `131bfa03` 按 blob `5a384678` 接受；修订轮 6 文本对齐产生新 blob，待项目控制会话/Owner 核对后重新固定，不声称已获 Owner 接受新 blob）
- 基线：修订轮 4 最终提交 `6f66c44951bd74df86a8104adc8fd35b819a4610`；修订轮 5 实际工作基线为最新 `origin/main`（见 [REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md) §1）；修订轮 6 实际工作基线与最终 HEAD 见 [REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)。本矩阵所有 BT/CT/FT 断言均为**已定义、尚未执行**（需实现任务阶段在真实环境执行）。
- 语义来源：HCI-01 V0.4 accepted candidate（I-01…I-28、AC-01…AC-32、§14 OQ 归档）+ [ODR](../../result/DEV-TASK-173/OWNER-DECISION-RECORD.md)（OQ-07…OQ-11 + 跨域要求 + MINOR-2 澄清）
- 设计元素代号：
  - **PM-x** = [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) 章节元素（PM-1 goal_discussion；PM-2 subject_discussion；PM-3 subject+双指针+legacy 留痕列（B2 修正状态/形状 CHECK + client_request_id）；PM-4 message 恰属一个 Discussion + timeline_entry 锚定（B3）；PM-5 context_reference（统一序列 `sequence`、1:1 绑定登记表，B3）；PM-6 execution 源绑定（归一化源 Discussion）；PM-7 manifest 引用条目；PM-8 output provenance；PM-9 goal_chat 行（WriteEpoch、无 current_subject_id、goal_discussion_id 反向列）；PM-10 直接子级 FK+active 目标触发器；**PM-10-B 废除侧反向触发器（R4）**；PM-11 废除事务（R3 显式锁序）；PM-12 其他写路径事务（含统一时间线取号配方，B3）；**PM-13 1:1 恰好一个互指 FK（R1，B1 修正 FK 列）**；**PM-14 全局锁序与并发交错矩阵（R3）**；**PM-15 discussion_timeline_entry 统一登记表（B3）**）
  - **API-x** = [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 路由族（API-1 Discussion 读面：**统一时间线 timeline（R5）**+引用投影；API-2 消息追加；API-3 显式引用创建；API-4 Subject 创建/派生（client_request_id 幂等，R7-5）；API-5 当前方向/最终结论指针；API-6 废除；API-7 正式命名（服务端确认事实，R7-2）；API-8 Execution 族（既有兼容）；API-9 Output 族；API-10 Goal 族；API-11 错误信封与幂等）
  - **UI-§x** = 当前 Vue 3 UI 规范候选 `UI-INTERACTION-SPEC-V2.1-CANDIDATE.md`（PR #70 分支候选，**未合并、未获 Owner 接受，待复核**；按修订轮 6 复核建议引用 DEV-032）章节（§5 为统一时间线呈现，R5）；历史 React 候选 `UI-INTERACTION-SPEC-V2.0-CANDIDATE.md` 保留作历史，已被 DEV-031/032 supersede，不再作为当前规范依据
  - **RC-§x** = [V04-REVISION-CANDIDATES.md](V04-REVISION-CANDIDATES.md) 节（§B §4/§5/§7 为 R5 统一序列语义）
  - 后续测试代号：**BT-xx**（ai-pm 集成/领域测试，Backend Task 交付）、**CT-xx**（API 契约测试）、**FT-xx**（frontend vitest 交互测试）；具体测试标识符由实现 Task 定义，本矩阵锁定「必须覆盖的断言」。

## 1. OQ-01…OQ-11 → 设计元素

| OQ | 裁决要点 | 物理模型 | API | UI | 规范候选 | 后续测试断言（BT/CT/FT） |
|---|---|---|---|---|---|---|
| OQ-01 | 一等 Discussion；GoalChat↔GoalDiscussion 1:1；Subject↔SubjectDiscussion 1:1；Message 恰属一个 Discussion；不复用 Root Subject | PM-1/PM-2 + **PM-13（双向互指 FK「恰好一个」，R1）**；PM-4（XOR CHECK） | API-1/2 | UI-§2/§4 | RC-§A/§B | BT：建 GoalChat 必产生唯一 GoalDiscussion、建 Subject 必产生唯一 SubjectDiscussion、双 Discussion 写入互斥（BT-GC-02/03、BT-SJ-03，R1）；CT：路由存在性与 404 口径；FT：初始态无 Root 概念（AC-UI-201） |
| OQ-02 | 新 Subject 零继承；显式引用保留所有权；区分自有/引用 | PM-5（引用表，无正文复制，统一序列占号 R5）；PM-4 | API-3；API-4（创建无引用副作用） | UI-§5.2/§6 | RC-§B§4/RC-§F3 | BT：新 SubjectDiscussion 消息数为 0、无自动引用行；引用后源消息 discussion 归属不变；引用实时读取全量正文（无快照列）；CT：引用创建/校验/错误码 + timeline 双类条目同序列（R5）；FT：来源标识与状态徽标呈现（AC-UI-206 修订版/203） |
| OQ-03 | Name 用户控制；AI 建议须确认；直接输入即确认 | PM-3（name 列 + 确认来源字段） | API-7（用户确认事实；AI/Worker 拒绝） | UI-§9 | RC-§F/RC-§A | BT：AI 身份提交改名 403、无确认事实 4xx；FT：建议不预填不自动提交（AC-UI-215） |
| OQ-04 | 前端方向：**Vue 3 为主且为唯一规划方向**（DEV-032 D32-3；旧「Vue 放弃、React 唯一方向」裁决已被 supersede） | N/A（无后端影响） | N/A | 当前 Vue 3 UI 候选（V2.1，PR #70 待复核）；V2.0 为历史 React 候选 | RC-§F；DEV-决策-032（项目级权威） | N/A 设计断言；后续实现 Task 落位 `Idevance/ai-pm-frontend`（Vue 3；DEV-TASK-177 Proposed / Not Authorized）；React 线（DEV-TASK-165/167/PR #7）仅历史背景，不作依赖或能力证据 |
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
| AC-26 | 前端方向声明（V0.4 原文为「React 唯一方向声明」，已由 DEV-032 D32-3 supersede：Vue 3 为主且唯一规划方向） | 文档层断言；不触发仓库删除；按 DEV-032 以 Vue 3 `Idevance/ai-pm-frontend` 为唯一规划前端 | N/A（治理检查项；无测试） |
| AC-27 | 双指针独立 | 互不干扰；均可空 | BT-PTR-06 |
| AC-28 | 多层指针隔离 | P→B→C 各层独立 | BT-PTR-07 |
| AC-29 | 恢复保留内部指针 | B 内部指针不变；P 指针不变 | BT-RST-02 |
| AC-30 | 废除清指针 | 仅对应指针；双指则双清；无替代 | BT-ABS-06 |
| AC-31 | 不级联 | 多层废除/选择不越层改写 | BT-ABS-07 |
| AC-32 | 无 fork 锚点 | 只记录来源；引用走显式机制 | BT-DB-03 |

## 4. N/A 声明

- AC-26：纯文档/治理断言，无运行时可测行为；以 DEV-决策-032 D32-3（Vue 3 唯一规划方向）为当前权威，由 Owner 验收与文档检查承载（历史 React 表述仅保留为追溯原文）。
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
| R5 统一时间线（B3 修订轮 3 更新） | CT：timeline 双类条目同序列返回、单 `sequence ASC` 排序键、游标 `{v,g,d,s,k}` keyset + `kind` 绑定、并发追加稳定（BT-CONC-09 序号互斥）；DB 级 `uq_timeline_entry_discussion_sequence` 拒绝跨类型重复、`append_discussion_timeline_entry` 严格追加与不可变（BT-TL-12…21）；引用字段 `sequence`；BT-TL-01…21 全绿；FT：统一时间线呈现、引用条目带来源标识与状态徽标、分页/过滤/刷新稳定（AC-UI-205/206/221 修订版） | PM-15/PM-4/PM-5/API-1/UI §5 |
| R6 inactive fail-closed（B2 修订轮 3 更新） | 移入 §7 BT-MIG / BT-AUTH / BT-SNAP：BT-MIG-02、BT-MIG-03、BT-MIG-04、BT-MIG-05；BT-AUTH-01…12（授权可信性）；BT-SNAP-01…07（完整快照与迁移二次验证）；分诊路径为 Owner 显式授权操作（测试 fixtures 仅模拟已认证 Owner 主体调用受控函数，迁移永不伪造 decided_by/abolished/abolished_at） | PM-12 §4.1/§4.5、MIGRATION-0084-0085-EXECUTABLE-SQL |
| R7 命名信任 | CT：命名请求携带 `name_confirmed_by_user` 字段被忽略（不参与判定）；active-human 才可命名；服务端写入 `official_name_confirmed_by/at`；BT-NAME-01 原断言保留（AI 403、无服务端确认不生效） | API-7/PM-12 |
| R8 文档审计 | 非测试项；落点=冲突矩阵 §5 附录 + 后续文档修订任务清单（5.2） | V04-CONFLICT-MATRIX §5 |

- U-1…U-6 逐项性质分类见 [V04-CONFLICT-MATRIX.md §3](V04-CONFLICT-MATRIX.md)（修订轮 6 更新版）；其中 **U-5/U-6 已由 DEV-决策-032 D32-1/D32-2 裁决**（U-5 = Option A 映射保留 + 盘点/可恢复备份及恢复验证证据 + 旧 inactive 逐行 Owner 授权分诊 + legacy_inactive 只读/不伪造 abolished_at；U-6 = Alpha 不提供引用移除/撤销/删除，引用持续保留），分类不改变本表其余断言落点；历史「待 Owner 决策」表述见冲突矩阵 §6–§9 历史附记，不再有效。

## 7. 修订轮 2 测试断言登记（B1/B2/B3；全部为「已定义、尚未执行」——需实现任务阶段在真实 PostgreSQL 落地）

> 本任务未连接任何数据库、未执行迁移；以下仅设计断言。执行责任：Backend 实现 Task（迁移/仓储/并发；DEV-TASK-176 已由独立 Owner 决定激活，不属本轮）与 Vue 3 实现 Task（UI 语义；DEV-TASK-177，Proposed / Not Authorized）；BT 类由实现 Task 在真实 PostgreSQL 上执行并回填结果。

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
| BT-TL-09 exactly-one 数据库拒绝 | 直接 SQL 尝试：①仅插 entry(message kind) 不插 message → 提交被延迟 FK 拒绝；②仅插 message 不插 entry → NOT NULL/FK 拒绝；③entry 同时带 message_id 与 context_reference_id 或都不带 → CHECK 拒绝；④两个 message 指向同一 entry（或 message 指向别的 message 的 entry）→ UNIQUE/复合 FK 拒绝；⑤entry.sequence 与 message.sequence 不一致或 Discussion 不一致 → `fk_message_timeline_entry_anchor` 拒绝；⑥kind 与子表不匹配 → 复合 FK 拒绝；⑦应用角色直接插入 entry（任意 sequence）→ 表权限 REVOKE 拒绝；⑧属主级直插且 sequence ≠ discussion.next_sequence → `trg_timeline_entry_strict_append` 拒绝 |
| BT-TL-10 删除/归档行为 | 归档/废除（status 翻转）不删除任何 entry/message/reference，读取完整（NIT-4）；应用角色 DELETE entry/message/reference 被 REVOKE 拒绝；属主级 DELETE 被 `timeline_entry_immutable` / `timeline_child_immutable` 触发器拒绝；归档后追加被 `append_discussion_timeline_entry` 拒绝（409 `discussion_archived`）；已发出游标在归档后仍可读 |
| BT-TL-11 并发与全局锁序组合 | BT-CONC-09：Message 追加 vs Reference 创建并发（含同源消息/同目标/不同目标）无死锁、序号唯一连续；BT-CONC-10 全矩阵回归，断言无 entry 与子行失配、无跨类型重号；Worker finalize 取号与用户追加/引用并发同序 |

### 7.3 路径 B3 API/UI/IVP 一致性断言

| ID | 断言 |
|---|---|
| CT-TL-01 | `GET .../timeline` 响应 `entries` 按 `sequence` 严格升序、`next_cursor` 为 base64url 不透明串；`kind`/`cursor` 交互与 §3.1 编码解码一致；ReferenceView 字段为 `sequence`（无 `target_sequence`）；来源消息实时读取（不复制列）。 |
| FT-TL-01（AC-UI-221） | 加载更多原样使用 `next_cursor`；同游标重复请求幂等合并（按 `entry_kind+sequence`）；kind 过滤切换从头加载、不跨过滤复用游标；`invalid_cursor` 回退首屏；并发新增仅在后续页/刷新后出现；不本地排序/自造序号（Vue 3 实现 Task `Idevance/ai-pm-frontend` 阶段执行）。 |
| FT-LI-01（AC-UI-222） | `legacy_inactive` Subject/Discussion 只读浏览、无写入/指针/废除入口、不显示 abolished 语义；历史引用实时渲染带「历史保留（legacy_inactive）」标识（Vue 3 实现 Task `Idevance/ai-pm-frontend` 阶段执行）。 |

**执行分级**：上述 BT-MIG / BT-TL / CT-TL / FT 全部为**已定义但尚未执行**；BT 类归实现任务阶段（真实 PostgreSQL + 并发连接）；FT 类归 Vue 3 实现任务阶段（`Idevance/ai-pm-frontend`，开工时重新核验仓库基线）。本轮仅完成静态设计与 SQL 顺序审查（见 [REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)），不得表述为测试已通过。

### 7.4 修订轮 3 B2 授权可信性与分诊快照测试（BT-AUTH / BT-SNAP；全部「已定义、尚未执行」）

> 类别缩写：**DB-约束** = 数据库约束测试；**DB-权限** = 数据库函数权限测试；**服务端集成** = 服务端集成测试；**PG-并发** = 真实 PostgreSQL 并发测试。所有用例必须在完成角色分离（0084 角色前置）的 PostgreSQL 上以真实角色 `aipm_app` / `aipm_triage_verifier` / `aipm_triage_authorizer` / `aipm_migrator` 执行；**不得将尚未执行的测试写成通过**。

| ID | 场景（任务书必测项） | 类别 | 断言（通过条件） |
|---|---|---|---|
| BT-AUTH-01 | 无授权角色创建分诊批次 | DB-权限 | `aipm_app` / PUBLIC 调用 `open_triage_batch` 与直插 `subject_triage_batch` 均被拒（permission denied）；仅 `aipm_triage_authorizer` 且带有效 Owner 决策时可创建 |
| BT-AUTH-02 | 无授权角色执行分诊 | DB-权限；服务端集成 | `aipm_app` / PUBLIC 调用 `record_subject_legacy_triage` 与直插 `subject_legacy_triage` 均被拒；普通 REST/服务调用无法进入分诊函数 |
| BT-AUTH-03 | 普通用户伪造 `decided_by` | DB-权限；服务端集成 | 函数签名不存在 `p_decided_by` 参数；`aipm_app` 直插台账伪造 `decided_by` 被权限拒绝，即使用 `SET LOCAL app.owner_principal_id` 伪造 GUC 仍因无 EXECUTE 与 `core.principal` 实核被拒；`decided_by` 恒等于已认证 Owner/受托 principal 且 `REFERENCES core.principal(id)` |
| BT-AUTH-04 | 授权被撤销后继续分诊 | DB-权限；服务端集成；PG-并发 | `revoke_owner_decision` 后（`aipm_triage_verifier`），`record_subject_legacy_triage` 在决策行 `FOR SHARE` 锁后重检撤销行抛 `triage_authorization_revoked`；并发撤销先持决策行 `FOR UPDATE` 时，分诊等待其提交后读到撤销行失败且无台账行；分诊先持 `FOR SHARE` 提交后撤销生效，已提交行保留（append-only）并由 G-2 抛 `migration_0085_triage_authorization_revoked` 全回滚（另见 §7.6 BT-TXN-01/02） |
| BT-AUTH-05 | 重复提交同一决策 | DB-约束；服务端集成 | 相同 outcome/decided_by/decided_at/rationale/batch/snapshot_digest 重复调用返回既有 revision，台账行数不增；改判或快照变更后追加新 revision 且 effective 视图取最新；并发重复提交由 `(subject_id, decision_revision)` 唯一约束与锁定保证无重复行 |
| BT-AUTH-06 | 批次关闭后新增分诊 | DB-权限；服务端集成 | `close_triage_batch` 后新分诊调用抛 `triage_batch_closed`；既有已提交决定继续有效（未被撤销前提） |
| BT-AUTH-07 | 授权来源追溯与 append-only | DB-约束；DB-权限 | 每行 `decided_by` FK `core.principal(id)`、`migration_batch` → `authorization_ref` → `subject_triage_owner_decision`（git commit SHA + 文件 SHA-256 + `verified_by`）；所有 6 张治理表 UPDATE/DELETE/TRUNCATE 被 `subject_legacy_triage_append_only` 拒绝；DB 不读取外部文件（由可信服务侧验证） |
| BT-AUTH-08 | 外部 ODR 验证伪造 | DB-权限；服务端集成 | 非 `aipm_triage_verifier` 角色无法调用 `record_owner_decision_verification`；非法 SHA-256/git SHA 格式被 CHECK 拒绝；`owner_principal_id` 非 active human 被拒绝 |
| BT-SNAP-01 | 修改 `title` 后快照校验失败 | DB-约束；服务端集成 | 分诊后更新 `subject.title`（即使 `updated_at` 有意保持原值）→ `subject_triage_snapshot_matches` 返回 false、pending 列出 `changed_fields` 含 `title`、0085 G-2 抛 `migration_0085_triage_snapshot_conflict` 全回滚 |
| BT-SNAP-02 | 修改父级关系后快照校验失败 | DB-约束；服务端集成 | 修改 `parent_subject_id` / `fork_message_id`（含 `is_root` 重算）→ G-2 拒绝并列出 `parent_subject_id`/`fork_message_id`/`is_root` 变更 |
| BT-SNAP-03 | 修改 `status` 后快照校验失败 | DB-约束；服务端集成 | 分诊后 `status` 不再为 `inactive` → G-2 抛 `migration_0085_stale_triage_decision` 全回滚（不静默按旧决定映射） |
| BT-SNAP-04 | 修改 `tenant_id` / `goal_chat_id` 归属后校验失败 | DB-约束；服务端集成 | 归属任一变化 → 逐字段比较与 `snapshot_digest` 同时失败，G-2 拒绝；授权决策 tenant 与 subject tenant 不一致亦拒绝 |
| BT-SNAP-05 | 分诊完成后、正式迁移前数据发生变化 | PG-并发；服务端集成 | 在阶段 B 与阶段 C 之间并发更新 description / cognition_digest / digest_version / created_at / title → pending 视图准确标记 `snapshot_changed_retriage_required`；重新分诊追加 revision 后 0085 成功且映射使用新快照，`abolished_at` 仍取新 `decided_at` |
| BT-SNAP-06 | 正式迁移事务中出现快照冲突 | PG-并发 | 0085 S0 持 `goal_chat` 与 inactive `subject` 行锁期间，另一连接尝试修改 `title`/`parent_subject_id` 被阻塞至 0085 COMMIT/ROLLBACK；若通过竞争窗口先提交变更，S0 G-2 或 S3-7 二次验证抛 `migration_0085_triage_snapshot_conflict` / `migration_0085_triage_secondary_verification_failed` 并整体回滚 |
| BT-SNAP-07 | 迁移回滚后重新执行 | 服务端集成；PG-并发 | 在 S5 后注入错误（或 BT-SNAP-06 冲突）→ 0085 DDL/DML 全回滚至「旧 schema + 0084 台账」；台账与授权决策保留、快照一致；修正后重跑 0085 成功，A1–A10 断言全绿，无重复/半迁移对象 |
| BT-SNAP-08 | 仅 `updated_at` 不变的其他字段变化 | DB-约束 | 显式绕过 `updated_at` 更新 `title`/`description`/`cognition_digest` 等 → 摘要与逐字段比较仍检出（证明不依赖 `updated_at`） |

### 7.5 修订轮 3 B3 严格追加与不可变性测试映射（16 项必测项逐项落点；全部「已定义、尚未执行」）

> 类别：**DB-约束** / **DB-权限** / **服务端集成** / **PG-并发**。所有用例必须证明**数据库约束与函数权限有效**，不能只证明应用服务使用正确；例如 BT-TL-13/14 需以能直接持有表权限的角色（如属主/测试提权角色）验证触发器严格相等守卫，同时以 `aipm_app` 验证表权限 REVOKE。

| # | 任务书必测场景 | 用例 ID | 类别 | 断言要点 |
|---|---|---|---|---|
| 1 | 正常追加 | BT-TL-12 | DB-权限；服务端集成 | 通过 `append_discussion_timeline_entry` 取得 `next_sequence+1`，登记行与 Message/Reference 同事务提交，1:1 互指，`next_sequence=max`，`has_more`/`next_cursor` 与序号一致 |
| 2 | 直接 SQL 插入旧 sequence | BT-TL-13 | DB-权限；DB-约束 | `aipm_app` 直插 entry 被 REVOKE 拒绝；属主级绕过权限直插 `sequence=7`（`next_sequence=10`）被 `timeline_entry_direct_insert_forbidden` / `timeline_entry_sequence_must_equal_next_sequence` 拒绝 |
| 3 | 直接 SQL 插入大于 next_sequence 的 sequence | BT-TL-14 | DB-权限；DB-约束 | 同上，`sequence=11`（`next_sequence=10`）被严格相等守卫拒绝；直接 `UPDATE next_sequence` 被权限与 `timeline_next_sequence_write_forbidden` 拒绝 |
| 4 | 两个并发 Message 追加 | BT-TL-01 | PG-并发 | 真实并发连接 ≥50 次/例，序号 1..n 无重无漏无空洞，`next_sequence=max` |
| 5 | 两个并发 Reference 追加 | BT-TL-02 | PG-并发 | 同上；每条 reference 恰 1 条 `context_reference` entry |
| 6 | Message 与 Reference 并发追加 | BT-TL-03 | PG-并发 | 混合序号 1..(N+M) 无重无漏，跨类型不撞号 |
| 7 | 分配序号后事务回滚 | BT-TL-04 | PG-并发；DB-约束 | 取号后回滚释放序号，后续事务复用该序号，已提交序列连续无空洞、无孤儿 |
| 8 | 修改已登记条目的 sequence | BT-TL-15 | DB-约束；DB-权限 | `aipm_app` 更新被权限拒绝；属主级更新被 `timeline_entry_immutable` 拒绝；子表 `sequence` 修改被 `timeline_child_identity_immutable` 与列权限拒绝 |
| 9 | 修改已登记条目的 Discussion 归属 | BT-TL-16 | DB-约束；DB-权限 | 更新 entry 的 `discussion_kind`/`discussion_id`/锚列或子表 Discussion 锚被触发器与复合 FK 拒绝 |
| 10 | 修改 entry_kind | BT-TL-17 | DB-约束；DB-权限 | 更新 `entry_kind` 或替换 `message_id`/`context_reference_id` 被不可变触发器、CHECK 与复合 FK 拒绝 |
| 11 | 删除已登记条目 | BT-TL-18 | DB-约束；DB-权限 | `aipm_app` DELETE 被 REVOKE 拒绝；属主级 DELETE 被 `timeline_entry_immutable` 拒绝；序号不回收不复用 |
| 12 | 删除关联 Message / Reference | BT-TL-19 | DB-约束；DB-权限 | 单删任一子行被 REVOKE + `timeline_child_immutable` + 延迟 FK 拒绝；来源消息无删除路径，引用永不断链 |
| 13 | Discussion 归档后追加 | BT-TL-20 | DB-约束；服务端集成 | `append_discussion_timeline_entry` 检测 `sd.status='archived'` 或 `subject.status<>'active'` 抛 `discussion_archived`（409）；历史 entry 与既有游标读取仍完整 |
| 14 | 分页过程中持续新增条目 | BT-TL-05 | PG-并发；服务端集成 | 原 `next_cursor` 继续分页时已返回前缀不变、无遗漏旧序号，新增仅以更大 `sequence` 出现于后续页 |
| 15 | kind 过滤后继续分页 | BT-TL-06 | DB-约束；服务端集成 | 过滤游标 `{v,g,d,s,k}` 携带真实 `sequence` 与 `k`；请求 `kind` 与 `k` 不一致→400 `invalid_cursor`；过滤续页无跳号漏项 |
| 16 | 重复请求同一游标 | BT-TL-07 | 服务端集成 | 无并发变化时字节等价；非法/跨 Discussion/跨 GoalChat/错 kind 游标→400 `invalid_cursor`；`limit` 越界→400 `invalid_limit` |

**执行分级（修订轮 3）**：BT-AUTH-01…08、BT-SNAP-01…08、BT-TL-01…21、BT-MIG-01…11、CT-TL-01、FT-TL-01、FT-LI-01 全部为**已定义但尚未执行**。本轮**未连接任何 PostgreSQL、未执行任何迁移或 SQL 测试**；BT 类由 Backend 实现任务在真实 PostgreSQL + 并发连接下执行，FT 类由 Vue 3 实现任务（`Idevance/ai-pm-frontend`）执行；历史 React 实施责任表述已按 DEV-031/032 标记为 supersede，仅作历史追溯。

### 7.6 修订轮 4 B2-1 / B2-2 / B3-1 测试登记（全部「已定义、尚未执行」）

> 环境与角色：真实 PostgreSQL + 独立连接（每用例 ≥50 次交错/可重复）；必须完成 0084 角色前置（5 个角色已分离，`aipm_app` 非超级用户且非 `aipm_timeline_fn` 成员）。**双事务测试**用两个独立数据库会话（session A/B）以显式 `BEGIN; ...` 控制持锁与 COMMIT/ROLLBACK，通过 `pg_locks`/`pg_stat_activity` 确认等待关系，不得用单连接模拟。**不得将尚未执行的测试写成通过**；涉及属主/DBA 构造权限的断言必须标注「属主/管理员信任边界」。

#### 7.6.1 B2-1 分诊与撤销/批次关闭并发（PG-并发；双事务）

| ID | 场景 | 断言（通过条件） |
|---|---|---|
| BT-TXN-01 | 分诊先取得锁，撤销随后发生 | Session A `BEGIN` 调 `record_subject_legacy_triage` 成功（已持 batch/decision SHARE + subject 行锁，暂不 COMMIT）；Session B `BEGIN` 调 `revoke_owner_decision` → 在决策行 `FOR UPDATE` 上阻塞（`pg_locks` 可见 granted=false）；A COMMIT（台账 revision n 落库）→ B 取得锁、插入撤销、COMMIT；验证台账行仍存在未被删除、`subject_legacy_triage_pending.pending_reason='authorization_revoked'`；随后 0085 S0 G-2 抛 `migration_0085_triage_authorization_revoked` 并整体回滚 |
| BT-TXN-02 | 撤销先取得锁，分诊随后发生 | Session A `BEGIN` 调 `revoke_owner_decision`（持决策行 `FOR UPDATE`，暂不 COMMIT）；Session B `BEGIN` 调 `record_subject_legacy_triage` → 在决策行 `FOR SHARE` 上阻塞；A COMMIT 后 B 取得锁，锁后重检撤销行抛 `triage_authorization_revoked`，B ROLLBACK；断言 `subject_legacy_triage` 该 Subject 无新增行 |
| BT-TXN-03 | 批次关闭与分诊并发（双向） | (a) A 分诊持 batch SHARE 未提交；B `close_triage_batch` 在 batch 行 `FOR UPDATE` 阻塞；A COMMIT（分诊行有效）→ B COMMIT（关闭事件落库）；已提交分诊仍有效且 pending 非 closed；(b) A `close_triage_batch` 持 batch `FOR UPDATE` 未提交；B 分诊在 batch `FOR SHARE` 阻塞；A COMMIT 后 B 重检 closure 抛 `triage_batch_closed` 且无台账行 |
| BT-TXN-04 | 多个分诊请求并发 | (a) 同批次不同 Subject 的 N=8 个分诊事务并发（均可持 batch/decision SHARE）全部成功，无阻塞/死锁，无丢行；(b) 同一 Subject 的 N 个分诊并发（不同 decided_at/outcome）由 `subject` 行锁串行化：revision 连续 1..k、无重复无空洞、唯一约束无冲突、effective 仅取最新且无死锁；观察期内 `pg_stat_activity wait_event='deadlock'` 零、锁等待结束后全部完成 |
| BT-TXN-05 | 事务回滚后重试 | (a) A 分诊取号/持锁后未提交即 ROLLBACK → 无台账行、无 revision 消耗；B（等待撤销/关闭）随后继续；新事务重试分诊成功且 revision 从同一号开始；(b) A `revoke_owner_decision` 插入后 ROLLBACK → 无撤销行；随后分诊成功（未撤销）；重复撤销测试：已提交撤销后再次撤销抛 `triage_decision_already_revoked` 且不产生第二行；`open_triage_batch` 在撤销提交后调用抛 `triage_authorization_revoked` |

#### 7.6.2 B2-2 Subject 归属二次验证 / TOCTOU（PG-并发 + DB-约束；双事务）

> 注入方式：在 A 会话执行「初次读取候选」与「锁定 GoalChat/Subject」之间，由 B 会话提交对 Subject 的修改（可通过在测试事务中先对 `goal_chat` 或 `subject` 行施加竞争锁让 A 等待来实现确定性交错；或使用测试专用执行顺序钩子，但不得修改被测函数逻辑）。

| ID | 场景 | 类别 | 断言（通过条件） |
|---|---|---|---|
| BT-TOCTOU-01 | Subject `tenant_id` 在首次读取后变化 | PG-并发；DB-约束 | A 初读候选 (T1,G1)；B 将 Subject 归属改为 T2（若 FK 允许须同步改 `(tenant_id, goal_chat_id)` 或使用同租户新 GoalChat 子场景）；A 锁旧 GoalChat+Subject 后比较失败 → 抛 `triage_subject_ownership_changed`（或 `triage_tenant_mismatch`），A 回滚；`subject_legacy_triage` 零新增行 |
| BT-TOCTOU-02 | Subject `goal_chat_id` 在首次读取后变化 | PG-并发；DB-约束 | A 初读候选 G1；B 将 Subject 移至同租户 G2 并提交；A 按候选锁定 G1 后锁 Subject 发现 `goal_chat_id=G2<>G1` → `triage_subject_ownership_changed`（明确不是仅有 `triage_tenant_mismatch`）；不得在锁定 G1 后静默接受归属 G2；零台账行 |
| BT-TOCTOU-03 | Subject 状态变化 | PG-并发；DB-约束 | B 在 A 初读后把 Subject 从 `inactive` 改为 `active` 并提交；A 锁定后 `s.status<>'inactive'` → `triage_subject_not_inactive`；零台账行 |
| BT-TOCTOU-04 | Subject 父级关系变化 | PG-并发；DB-约束 | B 在 A 初读后修改 `parent_subject_id`/`fork_message_id`（保持 `updated_at` 不变）并提交；A 锁定后所有权三元组（id/tenant/goal_chat）不变但快照由锁定行重算：`snapshot_digest` 包含新父级关系（非陈旧值）；若已有旧 revision 且摘要不同则追加新 revision（不静默复用旧摘要）；若同时触发状态/归属校验失败则零台账行。另断言：旧 revision 的 `snapshot_digest` 与修改后 Subject 不匹配，G-2 拒绝 `migration_0085_triage_snapshot_conflict` |
| BT-TOCTOU-05 | 快照变化但 `updated_at` 不变 | PG-并发；DB-约束 | B 在 A 初读后更新 title/description/cognition_digest 等但显式保持 `updated_at` 原值；A 锁定行后摘要反映新内容（不依赖 `updated_at`）；若与既有 revision 的幂等六元组不匹配且摘要不同 → 追加新 revision；若本次验证失败（如同时状态变化）零台账行；G-2 对旧摘要拒绝 |
| BT-TOCTOU-06 | 锁定期间另一事务尝试修改归属 | PG-并发 | A 持 GoalChat `FOR UPDATE` + Subject `FOR UPDATE`（暂停在写入台账前）；B 尝试 UPDATE Subject 的 `tenant_id`/`goal_chat_id`/`status`/`parent_subject_id` → B 阻塞在 Subject 行锁直至 A COMMIT/ROLLBACK，无脏写/无写偏斜；A COMMIT 后 B 基于新版本执行（若无 WHERE 失配）；B 随后对同一 Subject 的归属修改不得使 A 已写台账快照被静默接受：后续分诊/0085 G-2 检出冲突并 fail-closed；所有失败路径零新增行、无死锁 |

#### 7.6.3 B3-1 Timeline 函数能力隔离（DB-权限 / DB-约束 / PG-并发）

> **信任边界标注**：BT-CAP-01/02/04 为「普通应用角色（aipm_app）」测试；BT-CAP-03 为「普通非授权角色（aipm_app 或测试用无授予角色）」测试；需要表属主/测试提权角色绕过表权限以触及触发器的用例（如 BT-TL-13/14/15/18 的属主侧）标注为「**属主/管理员信任边界测试**」——它们证明防御纵深，不得冒充普通角色隔离证据；超级用户可 DISABLE TRIGGER/改属主，**明确不防御**，不构造「阻止超级用户」的通过声明。

| ID | 场景 | 类别 | 断言（通过条件） |
|---|---|---|---|
| BT-CAP-01 | `aipm_app` 直接 INSERT Entry 被拒绝 | DB-权限 | `aipm_app` 执行 `INSERT INTO goal_chat.discussion_timeline_entry ...` 被 `permission denied`（REVOKE INSERT）；且 `has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'INSERT')` = false |
| BT-CAP-02 | `aipm_app` 直接 UPDATE `next_sequence` 被拒绝 | DB-权限 | `aipm_app` 对 `goal_discussion`/`subject_discussion` 执行 `UPDATE ... SET next_sequence = next_sequence + 1` 被 `permission denied`（列级 REVOKE）；`has_column_privilege(... 'next_sequence','UPDATE')` = false；`UPDATE subject_discussion SET status='archived', archived_at=now()` 仍允许（列权限保留） |
| BT-CAP-03 | 非授权角色自行设置原 GUC 后直接 INSERT 仍被拒绝 | DB-权限；DB-约束 | 普通角色会话执行 `SET LOCAL goal_chat.timeline_allocated='1'` 后直接 INSERT entry：被表权限拒绝；若以「属主/管理员边界」角色持表权限直插，仍被触发器 `timeline_entry_direct_insert_forbidden` 拒绝（current_user 非 aipm_timeline_fn）；证明 GUC 不再是凭据、放置 GUC 无效 |
| BT-CAP-04 | 非授权角色不能 `SET ROLE` 到函数执行角色 | DB-权限 | `aipm_app`/分诊角色执行 `SET ROLE aipm_timeline_fn` 被拒（`permission denied to set role`）；`pg_auth_members` 中 `aipm_timeline_fn` 无可授予成员为 app/分诊角色；0084 角色前置与 0085 S12 A11/D-7 对该违规 fail-closed |
| BT-CAP-05 | 只有统一追加函数能够通过正常运行期写入路径 | DB-权限；服务端集成 | `aipm_app` `EXECUTE append_discussion_timeline_entry(...)` 成功（函数属主 aipm_timeline_fn，SECURITY DEFINER；函数内 current_user=aipm_timeline_fn 通过触发器），返回 entry 与 `next_sequence+1`，同事务 Message/Reference 提交成功；同一会话直接 INSERT entry / UPDATE next_sequence 均失败；`aipm_app` 无其他可写入 entry 的函数 EXECUTE（目录检查） |
| BT-CAP-06 | 函数所有权/安全属性目录断言（含 A11/D-7） | DB-约束；DB-权限 | `pg_proc.proowner` → `aipm_timeline_fn` 且 `rolcanlogin=false, rolsuper=false, rolcreatedb=false, rolcreaterole=false, rolbypassrls=false`；`proconfig` 含显式 `search_path=`（锁定 goal_chat, core, pg_temp）；`aipm_timeline_fn` 非 app/分诊成员；`aipm_app` 无 entry INSERT/UPDATE/DELETE 与 next_sequence UPDATE；`aipm_timeline_fn` 无 entry UPDATE/DELETE、无 schema CREATE；`trg_timeline_entry_strict_append` 与两个 next_sequence 守卫 trigger `tgenabled='O'`；0085 S12 A11 与 §4 D-7 查询返回 0 违规 |

**既有 BT-TL 项在修订轮 4 能力隔离下的重标注（不改变原断言，仅明确角色/边界）**：

| 既有 ID | 修订轮 4 重标注 |
|---|---|
| BT-TL-01…04（双消息/双引用/混合并发/回滚） | 并发连接以 `aipm_app` 执行 `append_discussion_timeline_entry` + 子行写入；断言序号连续、无空洞、`next_sequence=max`；回滚后 `next_sequence` 与 entry 均回到回滚前值（无错误递增） |
| BT-TL-12（正常追加） | 普通路径经统一函数；`aipm_app` 成功且 `current_user` 触发器校验通过 |
| BT-TL-13/14（旧/超前 sequence 直插） | `aipm_app` 直插先被权限拒绝（普通角色证据）；「属主/管理员边界」持表权限直插被 `timeline_entry_direct_insert_forbidden`（能力守卫）或（若由 fn 角色测试）`timeline_entry_sequence_must_equal_next_sequence` 严格相等拒绝——需分别记录两类断言结果，不混写 |
| BT-TL-15/16/17/18（已登记 Entry UPDATE/DELETE） | `aipm_app` UPDATE/DELETE 先被权限拒绝；属主/管理员边界触发 `timeline_entry_immutable` 拒绝；已登记条目不可变、无物理删除、序号不回收 |
| BT-TL-05/06/07（分页游标稳定/kind 过滤/重复游标） | 历史分页游标 `{v,g,d,s,k}` 与既有 entry 不变性在能力隔离后保持不变（入口查询权限只读 SELECT 未收紧） |
| BT-TL-20（归档后追加） | 函数检测 Discussion/Subject 归档抛 `discussion_archived`（409），不分配 `next_sequence`；既有 entry 与游标读取仍可 |
| BT-TL-21（同目标引用重复） | 仍由 `uq_context_reference_unique_pair` 拒绝，且不消耗序号（函数调用顺序先检查重放） |

### 7.7 修订轮 5 B2-1 事务隔离保证 / B3-1 schema USAGE 权限闭环测试登记（全部「已定义、尚未执行」）

> **状态**：本轮未连接任何 PostgreSQL、未执行迁移或测试；以下全部为「已定义、尚未执行」。截至修订轮 5 时，DEV-TASK-176 尚未激活，因此当时要求由后续 Backend 实现任务（建议 DEV-TASK-176）在隔离测试 PostgreSQL 上实际执行。此后 DEV-TASK-176 已由 Owner 另行注册、接受并激活。数据库测试是否实际执行，仍须以 DEV-TASK-176 的真实测试证据为准。
> **可执行脚本**：`result/DEV-TASK-174/TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh`（驱动 + 环境前置检查 + 双会话并发交错的 psql 编排）与 `result/DEV-TASK-174/TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql`（单用例 SQL 断言主体，使用 psql 变量注入测试环境 fixture ID/DSN）。脚本头部注明环境前置：独立测试库、已应用 0076–0083 旧 schema + 0084 + 分诊 fixture + 0085 的测试实例或按段落分别执行；`dblink` 扩展可用（用于脚本内单连接发起第二会话）或由 shell 启动独立 psql 会话；测试账户具有管理员/bootstrap 权限仅用于构造 fixture 和负向权限条件（显式标注管理员信任边界，不声称防御超级用户）。
> **信任边界**：BT-ISO-01…08 的受控入口调用分别以 `aipm_triage_verifier`/`aipm_triage_authorizer` 运行期角色连接（或 SET LOCAL ROLE 已被授予的能力角色）；G-2 以 `aipm_migrator` 在测试库事务中验错后 ROLLBACK；需要 `REVOKE USAGE`/`REVOKE INSERT`/修改角色成员关系的负向用例由测试管理员执行，**标注为管理员信任边界**；超级用户/属主可绕过一切约束，不纳入防御声明。

#### 7.7.1 B2-1 事务隔离级别（真实 PostgreSQL 双事务；验证数据库实际行与异常结果）

| ID | 场景 | 期望（通过条件） |
|---|---|---|
| BT-ISO-01 | READ COMMITTED：分诊先取得锁，撤销随后发生 | 会话 A `BEGIN ISOLATION LEVEL READ COMMITTED` 调 `record_subject_legacy_triage` 成功持 batch/decision SHARE 与 subject 锁未提交；会话 B `BEGIN ISOLATION LEVEL READ COMMITTED` 调 `revoke_owner_decision` 阻塞于决策行 `FOR UPDATE`；A COMMIT（台账 revision 落库）→ B 取得锁插入撤销并 COMMIT；验证台账行仍存在（append-only 未删除）、G-2 在独立事务中抛 `migration_0085_triage_authorization_revoked` 且 0085 回滚（无 goal_discussion / 旧 schema 仍在） |
| BT-ISO-02 | READ COMMITTED：撤销先取得锁，分诊随后发生 | 会话 A `BEGIN ISOLATION LEVEL READ COMMITTED` 调 `revoke_owner_decision` 持锁未提交；会话 B `BEGIN ISOLATION LEVEL READ COMMITTED` 调 `record_subject_legacy_triage` 阻塞于决策行 `FOR SHARE`；A COMMIT 后 B 继续、锁后重检读新快照见撤销行并抛 `triage_authorization_revoked`，B ROLLBACK；断言该 Subject 台账无新增行、撤销表恰 1 行 |
| BT-ISO-03 | READ COMMITTED：批次关闭与分诊并发（双向） | (a) A 分诊持 batch SHARE 未提交；B `close_triage_batch`（READ COMMITTED）阻塞于 batch `FOR UPDATE`；A COMMIT → B COMMIT；断言台账行存在且关闭事件 1 行、pending 视图该行非 closed；(b) A `close_triage_batch` 持 batch `FOR UPDATE` 未提交；B 分诊阻塞于 batch `FOR SHARE`；A COMMIT 后 B 重检读新快照抛 `triage_batch_closed`，B ROLLBACK、台账零新增行 |
| BT-ISO-04 | REPEATABLE READ：各受控入口明确拒绝 | 在 `BEGIN ISOLATION LEVEL REPEATABLE READ` 下分别调用 `record_subject_legacy_triage`、`revoke_owner_decision`、`close_triage_batch`、`open_triage_batch`（以及 `record_owner_decision_verification`）→ 均在写入任何业务记录前抛 `triage_transaction_isolation_unsupported`（含 `actual=repeatable read`）；事务回滚后对比各业务表行数/revocation/closure/batch/decision/ledger 均与调用前完全一致（零新增、无部分写入） |
| BT-ISO-05 | REPEATABLE READ 并发下的拒绝不被锁等待绕过 | 会话 A `BEGIN ISOLATION LEVEL REPEATABLE READ`；会话 B 先提交撤销；A 再调用分诊入口（含在持有行锁/等待锁之后）仍必须先因隔离级别拒绝，而非基于陈旧快照放行；断言零台账行；同时覆盖 A 先取锁再进入函数首句的调用顺序时隔离检查先于一切业务读取与写入 |
| BT-ISO-06 | SERIALIZABLE：所有受控入口按明确策略拒绝 | 在 `BEGIN ISOLATION LEVEL SERIALIZABLE` 下对五个受控写入入口逐一调用：全部抛 `triage_transaction_isolation_unsupported`（`actual=serializable`），零业务行变化；不提供替代并发机制（策略为仅支持 READ COMMITTED） |
| BT-ISO-07 | 多个分诊请求并发（READ COMMITTED） | 同批次不同 Subject 的 N=8 个 `BEGIN ISOLATION LEVEL READ COMMITTED` 会话并发调用 `record_subject_legacy_triage` 全部成功、无死锁、台账行数恰 +8、revision 各为 1；同 Subject 的并发调用由 subject 行锁串行化、revision 连续无重复无空洞；`pg_stat_activity` 无死锁残留 |
| BT-ISO-08 | 回滚后重试 + 撤销/关闭已提交后的 G-2 行为 | (a) `BEGIN ISOLATION LEVEL READ COMMITTED` 调用分诊后 ROLLBACK → 零台账行；新事务重试成功且 revision 从同一号开始；撤销入口插入后 ROLLBACK → 无撤销行，随后分诊成功；(b) 撤销已提交后新事务分诊被拒；独立事务运行 0085 G-2 抛 `migration_0085_triage_authorization_revoked` 并整体回滚；(c) 关闭已提交后新事务分诊抛 `triage_batch_closed` 零台账行；关闭前已提交分诊记录仍保留且按既有已接受语义被 G-2 接受（若控制会话/Owner 后续裁决改变关闭语义，则由新修订轮更新此断言，本轮不擅自改语义） |

> 对应既有 BT-TXN-01…05 的并发交错断言在修订轮 5 下必须补充「会话显式 `BEGIN ISOLATION LEVEL READ COMMITTED` 且隔离断言生效」的前置条件；BT-TXN 序号与断言本身不回退。

#### 7.7.2 B3-1 schema USAGE 与权限闭环（真实 PostgreSQL catalog/ACL + 行为测试）

| ID | 场景 | 类别 | 期望（通过条件） |
|---|---|---|---|
| BT-CAP-07 | `aipm_app` 调用统一追加函数成功，函数以 `aipm_timeline_fn` 身份访问所需 schema 和表成功 | DB-权限；服务端集成 | `aipm_app` 连接 `BEGIN ISOLATION LEVEL READ COMMITTED` 调用 `goal_chat.append_discussion_timeline_entry(...)` 成功返回 entry 与递增 sequence；同事务可在对应 Discussion 的 `goal_discussion`/`subject_discussion` 写入；`SELECT current_user` 在函数内为 `aipm_timeline_fn`（通过触发器验证且无 `permission denied for schema goal_chat` / `core`）；`next_sequence` 精确 +1 |
| BT-CAP-08 | `aipm_app` 直接 INSERT Timeline Entry 失败 | DB-权限 | `aipm_app` 直接 `INSERT INTO goal_chat.discussion_timeline_entry ...` 失败（`permission denied`）；`has_table_privilege('aipm_app', ..., 'INSERT')`=false；表行数不变 |
| BT-CAP-09 | `aipm_app` 直接 UPDATE `next_sequence` 失败 | DB-权限 | `aipm_app` 直接 `UPDATE goal_chat.goal_discussion SET next_sequence = next_sequence + 1` 与 subject_discussion 同语句均 `permission denied`；`has_column_privilege(... 'next_sequence','UPDATE')`=false；`next_sequence` 值不变；`aipm_app` 保留 `subject_discussion(status, archived_at)` 更新能力 |
| BT-CAP-10 | 普通非授权角色自行设置旧 GUC 后直接 INSERT 仍失败；`aipm_app` 无法 `SET ROLE aipm_timeline_fn` | DB-权限；DB-约束 | 普通角色会话 `SET LOCAL goal_chat.timeline_allocated='1'` 后直接 INSERT entry 被表权限拒绝；`aipm_app` 与分诊角色执行 `SET ROLE aipm_timeline_fn` 被拒（`permission denied to set role`）；`pg_auth_members` 无授权给 app/分诊角色的成员行；若以管理员边界表属主会话设 GUC 直插，仍被触发器 `timeline_entry_direct_insert_forbidden` 拒绝（标注管理员信任边界测试） |
| BT-CAP-11 | 缺少 schema USAGE 时权限断言能够发现问题 | DB-权限；管理员信任边界（构造负向） | 测试管理员在测试库事务内 `REVOKE USAGE ON SCHEMA goal_chat FROM aipm_timeline_fn`（或 `core`）后执行 0085 S12 A11 逻辑 / §4 D-7 查询：A11 抛 `assert_failed[A11-2]: aipm_timeline_fn lacks USAGE on goal_chat/core schema`、D-7 返回 `timeline_fn_missing_schema_usage` 行；ROLLBACK 恢复后断言通过（零违规）；`has_schema_privilege('aipm_timeline_fn','goal_chat','USAGE')` 实际 catalog 结果与断言一致 |
| BT-CAP-12 | 移除函数执行角色必要权限后测试明确失败；恢复权限后完整调用路径成功 | DB-权限；管理员信任边界（构造负向） | 测试管理员在测试库中 `REVOKE INSERT ON goal_chat.discussion_timeline_entry FROM aipm_timeline_fn`（或 `REVOKE USAGE ON SCHEMA goal_chat` / `REVOKE UPDATE(next_sequence)`）：`aipm_app` 调 append 明确失败（`permission denied`），A11/D-7 断言失败；随后 `GRANT` 恢复并重跑 A11/D-7 零违规，`aipm_app` 调 append 完整成功且 sequence 连续；恢复动作记录为管理员信任边界操作 |

## 8. 修订轮 6 附记（2026-12-27；DEV-决策-031/032 同步，全部测试仍未执行）

- **U-5（DEV-032 D32-1）**：旧 Alpha 数据采用 Option A 映射保留；迁移前必须盘点并形成可恢复备份及恢复验证证据；旧 `inactive` Subject 逐行取得 Owner 授权分诊；不得从旧状态或间接信号推断 abolished；批次关闭不使既有有效分诊失效，授权撤销使相关分诊失效；`legacy_inactive` 保持只读、不伪造 `abolished_at`。对应 BT-MIG/BT-AUTH/BT-SNAP/BT-TXN/BT-ISO 断言继续有效，**全部仍为已定义、尚未执行**。
- **U-6（DEV-032 D32-2）**：Alpha 不提供 Context Reference 移除/撤销/删除能力；无相应 API、UI 入口或等价隐式清理；引用创建后持续保留；引用不改变来源对象或消息所有权；不新增引用删除状态或删除端点。FT/CT 断言（包括 AC-UI-206 无移除入口/无移除暗示、引用持续可读）继续适用，**全部仍为已定义、尚未执行**。
- **前端方向（DEV-032 D32-3）**：Vue 3 `Idevance/ai-pm-frontend` 为 HCI-01 唯一规划前端仓库；FT 执行责任归 Vue 3 实现 Task（DEV-TASK-177，当前 Proposed / Not Authorized）。React 仓库、PR #7、DEV-TASK-165/167 仅保留为历史背景，不作为 Vue 3 实现依赖或能力证据；本文件历史行中的 React 表述已显式标注 supersede。
- **契约与协议状态**：HTTP 契约候选仍为 `DRAFT`（其既有 Owner 接受 Backend baseline 为 blob `fae469d8`；修订轮 6 新 blob 待核对）；中央 `protocol/IVP-AI-PM-HTTP-001.md` 未修改；增量提案仍为 `PROPOSAL / DRAFT`。
- **验证声明**：本轮未连接任何数据库、未执行任何迁移/SQL/API/前端测试；不得将本静态追溯矩阵表述为测试通过或 Owner 对修订轮 6 文本的最终接受。


## Owner greenfield correction — migration test scope (2026-12-29)

AI-PM is pre-production, has no users and has no historical data. The historical-data migration and per-row inactive-Subject triage workflow is cancelled for DEV-TASK-176. Therefore BT-MIG-01…11, BT-AUTH-01…12, BT-SNAP-01…08, BT-TOCTOU-01…06 and BT-ISO-01…08 insofar as they test migration-wide triage authorization, snapshot revalidation, historical mapping, backup/restore or migration-wide locking are withdrawn from the implementation acceptance set. Do not execute or report these as missing blockers. Replace the migration acceptance evidence with: (1) successful initialization of the V0.4 schema from an empty database; (2) schema/catalog/ACL assertions for the final target model; (3) migration transaction failure/rollback; and (4) ordinary runtime concurrency tests for actual application operations. The accepted V0.4 domain invariants, Discussion timeline, context-reference persistence, Subject pointers/abolish semantics, authorization, Execution fencing, and Output provenance remain in scope. This is an Owner-authorized scope correction, not a claim that any test has passed.
