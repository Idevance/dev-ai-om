# DEV-TASK-174 — 修订轮 1 报告（R1–R8 技术设计修订）

- 日期：2026-12-27
- 状态：**REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW**（本报告不自行宣布 PASS/ACCEPT/COMPLETED；复审由项目控制会话直接执行，其后交 Owner 设计验收）
- 性质：技术设计修订（DESIGN REMEDIATION）；授权边界与原任务一致（只写 `result/DEV-TASK-174/**`；不创建/激活实现 Task；不改中央协议、V0.4/ODR/历史候选；不进实现仓库；不合并/发布/部署/触库）
- 本轮基线：`Idevance/dev-ai-om` `origin/main=e333ef105ed5f34a3728daac0fdd8292b58dd93f`（自任务书所载 `f44ef2b4` 经 `50a449d0` 前进 6 提交；逐次核验 **`result/DEV-TASK-174/` 内容零漂移**，漂移均为他任务文档：DEV-TASK-175 登记与交付存档、DEV-TASK-170 R1.1 记录）；HCI-01 V0.4 accepted 语义基线不变（blob `c7a42492…` + ODR `cce8a78c…`）；ai-pm 代码证据基线 `origin/master=05cbe10f`（另以本地 HEAD `a226774d` 全量复核，结论一致）
- 执行方式：独立 git worktree（不触碰主工作区另一会话的 DEV-TASK-170 在途分支与未跟踪文件）；主会话直执 + 2 个只读证据子代理（R6 ai-pm inactive 代码审计；R8 docs 七类旧概念全文审计）
- 权威纪律：U-1…U-6 与本轮全部技术选择仍为**候选/技术默认**，未伪装成 Owner 已批准决策；Owner 已接受的 V0.4 九项语义（归属关系、无 Root/fork、零继承、双独立指针、直接子级、废除确认/守卫/不可逆/不级联、Output owner、用户命名权）逐条未动

## 0. 开局核验与本轮结构性发现

| 核验项 | 结果 |
|---|---|
| main HEAD | 本地 main=`f44ef2b4` 落后 origin/main（merge-base 即 f44ef2b4，纯快进）→ 本轮直接基于 origin/main 最新值执行（先 50a449d0，推送前再对齐 e333ef10） |
| 原交付物 | `result/DEV-TASK-174/` 12 文件在 origin/main 在位（主工作区因另一会话分支早于 174 提交而不可见——以独立 worktree 解决，零扰动） |
| HCI-01 V0.4 / ODR | accepted blob `c7a42492…`/`cce8a78c…` 语义全文重读（引用 §4.3/§4.4.3、废除 §7.4/§7.6、指针 §5.4、命名 §3.4/§9.7 精确引用） |
| **发现 1（编号冲突）** | 任务书「保留 DEV-TASK-175（Backend）/176（React Frontend）建议号」与主线实况冲突：`DEV-TASK-175` 已被 [React 前端统一 Button/IconButton 公共组件实施]（Owner 2026-12-27「go」，Issue #67）占用并在途交付 → 拆分文档改为**建议号 176（Backend）/177（React）**，原建议号废止留痕 |
| **发现 2（迁移取号）** | ai-pm `migrations/` 实况 = 本地最高 0082 + origin 追加 0083 → **下一个编号 = 0084**，与任务书指定的 Migration 0084 一致（复核留痕于物理模型 §4.0） |
| **发现 3（inactive 证据）** | 旧 `inactive` 在 ai-pm **无任何代码写入点**（详见 §6）→ 迁移映射从「inactive→abolished」改为证据化 fail-closed |

## 1. R1 — 1:1 关系「恰好一个」（已完成）

- **方案**：双向互指 + 双 NOT NULL 的声明式闭环（物理模型 **PM-13**）：`goal_chat.goal_discussion_id NOT NULL + UNIQUE + DEFERRABLE FK` ↔ `goal_discussion` 正向 FK（改 DEFERRABLE INITIALLY DEFERRED）；Subject↔SubjectDiscussion 同构（`subject.subject_discussion_id`，PM-2 正向 FK 改 DEFERRABLE）。「至少一个」由反向列 NOT NULL 承担、「至多一个」由正向 UNIQUE 承担、提交边界由延迟 FK 统一校验。
- **DDL 可执行性**：全部语句为有效 PostgreSQL（ALTER/ADD CONSTRAINT/CREATE UNIQUE INDEX 逐条给出；NOT NULL 无 DEFERRABLE 形态 → 创建事务预生成双 id，PM-13 表格逐问项论证：为何不用延迟约束触发器（可被 `DISABLE TRIGGER` 旁路）、创建顺序（延迟 FK 顺序不敏感）、并发防重（UNIQUE 即时索引 + API 幂等键）、删除/归档红线（Alpha 无 DELETE 路径；未来删除须单事务同删两行）、迁移自检（约束即断言））。
- **修改文件**：物理模型（PM-1/PM-2 注记、PM-3 第 4 项、PM-9 第 2 项、PM-13 新增、§4.4 S9/S10、§4.5.2 断言 1）；追溯矩阵（OQ-01 行、§6 新增 BT-GC-02/03、BT-SJ-03、BT-MIG-04）。
- **遗留**：无阻塞；BT-GC 系列断言由实现任务交付。

## 2. R2 — 旧 Root Subject 迁移（已完成，方案重设计）

- **方案**：root 行**整行迁出** `goal_chat.subject`，不再以 abolished 行形式留表（原稿方案与 R1「恰好一个」直接冲突，评审正确）：新建 `goal_chat.subject_legacy_root` 归档表（保留原 id/title/description/cognition/status_old/时间戳 + `archived_at`+`migrated_by` 留痕）；root 的 `subject_domain_object_activation` 与 `cognition_refresh` 行随行迁入两张 legacy 表（FK 不可悬空、历史不丢，提供只读 UNION 视图）；root 的直接子行 `derived_from_subject_id` 置 NULL 并写新增 `legacy_root_subject_id` 留痕列（FK→归档表锚）保留「派生自旧根」provenance；root 消息 → GoalDiscussion、Output provenance → goal_discussion（owner 恒 GoalChat 不变）、Execution 经源消息新锚重锚定。
- **逐表映射矩阵**：物理模型 §4.3（12 行，含 goal/handoff/manifest/member 等非重锚定表的「行不动、锚重建」显式行）；**Migration 0084 确定性执行顺序** §4.4（G-1/G-2 守卫 → S1–S15 单事务步骤序列，含「先回填后删旧列再删根行」的 FK 安全顺序）；事务边界=单事务整体回滚；失败恢复=无 journal、事务原子性保证无中间态 + `pg_dump` 前置备份（§4.6）；**验证 SQL** §4.5（迁移前盘点 8 项计数、事务尾 8 条不变量断言（root 清零/归档计数相等/序列 1..n 无空洞/恰一/XOR/旧列不存在）、迁移后只读核验）。
- **不丢失/不孤儿/不改 owner 的保证**：S4 归档复制先于删除；S8 删根行前所有引用列已移除或改指；事务尾断言逐项 RAISE；Owner 知情点 ①–⑥ 更新（含 root 迁出、`official_name_confirmed_by` 存量置 NULL、备选 B 仍开放）。
- **修改文件**：物理模型（PM-3 legacy 留痕列、§4 全节重写）；追溯矩阵（§6 BT-MIG-01…06、AC-18 并入 schema 断言）。
- **遗留**：归档表为永久只读遗留物（读路径=UNION 视图+审计查询）；备选 B（清空重建）保留为 Owner 验收选项。

## 3. R3 — 全局锁序（已完成，可论证化）

- **方案**：物理模型 **PM-14**——全局锁序 `goal_chat 行（普适首锁）→ 直接父 subject → 目标子 subject → subject_discussion → goal_discussion/message/execution/member_assignment/output/context_reference`；**逐路径锁矩阵**（11 条写路径 × 显式取锁顺序 × FK 隐式锁（FOR KEY SHARE）× 串行化点，含 Worker claim/finalize/终态——claim/finalize 以 goal_chat 行为首锁为**现行代码事实**（审计 §5），非文档声明）；**死锁自由三段论证**（普适首锁串行化 / 跨聚合锁集不相交 / FK KEY SHARE 等待图无环）。
- **废除事务 PM-11 重写**：父行锁定由「步骤 7 隐式 UPDATE 取锁」提前为显式步骤 2（与指针写入事务完全同序，消除反转可能）；步骤 6/7 固定「先清指针后翻状态」。
- **并发交错测试**：PM-14 BT-CONC-01…10 矩阵（指针 vs 废除、双指针 vs 废除、消息/执行创建 vs 废除、claim vs 废除、双废除、最终回复 vs 终态、引用 vs 追加、组合回归），真实并发连接、每例 ≥50 次交错、死锁=设计缺陷返工义务。
- **失效指针不可能提交的四层论证**：同事务原子序 → PM-10-B 触发器 → goal_chat 首锁串行化 → PM-10 写入侧再校验（PM-11 末尾）。
- **修改文件**：物理模型（PM-11 重写、PM-14 新增）；追溯矩阵（§6 R3 行）。
- **遗留**：BT-CONC 套件实现成本（真实并发 harness）归实现任务；PostgreSQL 16 行为验证在实现任务验收（设计按标准语义论证）。

## 4. R4 — 指针约束覆盖状态转换（已完成）

- **方案**：物理模型 **PM-10-B**——`BEFORE UPDATE OF status` 触发器：active→abolished 翻转时校验不存在任何父指针指向本行（`goal_chat_abolish_leaves_pointer` 异常）。配合 PM-10（写入侧 active 校验）形成双向闭环：错误顺序/遗漏清指针/直连 SQL/手工操作一律数据库拒绝；并发正确性由 PM-14 首锁承担（触发器只做不变量断言，不做并发控制——职责分离已写明）。
- **应用事务与 DB 的配合**：PM-11 正常顺序（步骤 6 清指针→步骤 7 翻状态）同事务内触发器可见自身变更、一次通过；异常路径在步骤 7 被拦截整体回滚。
- **测试**：BT-ABS-08（违例顺序必败）、BT-ABS-09（正确顺序通过）、BT-PTR-08=BT-CONC-01（并发交错无失效指针）；新增两个指针反查索引（§5）保证触发器成本可忽略。
- **修改文件**：物理模型（PM-10-B 新增、§5 索引两行）；追溯矩阵（§6 R4 行）。
- **遗留**：无。

## 5. R5 — 引用可见性/排序/分页/UI 统一（已完成，四处矛盾收敛为一套模型）

- **唯一消息呈现模型**：Discussion 可见集 = 自有消息 ∪ 显式引用条目；**两类条目共用同一 Discussion 序号空间**（消息 sequence 与引用 target_sequence 由同一 `next_sequence` 在目标 Discussion 行锁下取号，Discussion 内跨类唯一严格递增）；排序键 `(sequence, id)`；分页=统一序号 keyset 游标（并发新增只出现在游标后、已返回页永不重排）；Execution 可见集快照简化为「源 Discussion 统一 sequence 上界」（单一序号覆盖两类）。
- **矛盾的四处收敛**：① 修订候选 §B §4/§5 改为统一序列语义（原「呈现序=引用创建序或独立游标，物理细节见物理模型」的二义句删除；「仍存在的显式引用」改为「创建后持久存在」）；② HTTP 契约 §3.1 重写——自有消息分页端点升级为 `GET .../discussions/{did}/timeline`（TimelineEntryView 双类条目 + `kind` 过滤），`context-references` 降级为只读投影（非第二可见性面）；③ UI 规范 §5.1 从「仅显示自有消息」改为统一时间线消费，§5.2 增加排序/实时读取/状态徽标规则；④ **AC-UI-206 与 U-6 矛盾消除**：AC-UI-206 原「移除引用不影响来源」措辞废止（暗示可移除），改为「持久存在、无移除入口（U-6）」——Alpha 不提供引用移除，三份文档（物理模型 PM-5/HTTP §3.3/UI §5.2+AC-UI-206）统一写明，未决移除语义留 Owner。
- **复制/快照/实时**：裁定**实时读取**——V0.4 §4.3「不复制消息正文」+ 消息不可变且无删除路径 ⇒ 实时读取永远稳定且合规；任何快照列/复制表违反裁决（PM-5 明文）。来源 abolished/archived：正文照常渲染 + 来源状态标识（NIT-4 历史可读）；引用永不断链（FK + 无删除路径）。
- **修改文件**：物理模型（PM-5 重写、PM-4 第 6 项）；HTTP 契约（§3.1/§3.3/§6/§7）；UI 规范（§5.1/§5.2/AC-UI-206）；修订候选（§A6/§B4/§B5/§B7）；IVP 增量（路由表/不变式）；追溯矩阵（API-1 登记、OQ-02 行、§6 R5 行）。
- **遗留**：统一序列使引用创建参与 Discussion 取号（不触发 Execution 串行守卫，语义已写明）；timeline 响应形状为新增面，无旧消费方兼容负担。

## 6. R6 — 旧 inactive 不得未经证明映射（已完成，改为 fail-closed + Owner 分诊）

- **证据（新采集，本轮审计子代理 + 主会话复核）**：ai-pm 中 `goal_chat.subject.status='inactive'` **无任何写入点**——唯一定义在 `migrations/0076_goal_chat.sql:99,104`；仅有的两条 subject INSERT（`mod.rs:373-376` 根创建、`:536-539` fork 创建）均写 `'active'`；全库仅有的两条 `UPDATE goal_chat.subject`（`cognition.rs:203-208/:233-240`）只动 cognition 列；切换路径明确不改状态（`mod.rs:563-609`，其 `subject_inactive` 守卫无任何可触发路径）；无回填迁移。同名异义三处（`subject_domain_object_activation.state`、0019 context-item lifecycle、`core.principal.is_active`）已显式排除混淆。设计侧：旧设计基线 §6.2 开放问题 5 自己将 Inactive 语义列为未决——**旧 inactive 与新 abolished 无等价性证明**（后者=用户二次确认+不可逆+清指针+守卫）。证据基线：本地 HEAD `a226774d` 全量 + `origin/master@05cbe10f` 复核一致；**数据库实际行分布未核验（无 alpha 数据访问权限，如实声明，不假称已核验）**。
- **方案（物理模型 §4.1/§4.5.3）**：① 迁移内置 G-2 守卫：`count(status='inactive') ≠ 0` 即 RAISE 整体中止（预期 0）；② 中止后分诊程序=逐行盘点 SQL + Owner 显式决策：(a) Owner 确认等价废除才可预置 abolished（留改判依据，属 Owner 授权的显式改判，非迁移自动行为）；(b) 不可判定 → `legacy_inactive` 保留态（CHECK 预留第三值，只读、不可指针引用、不可废除、不可追加，处置归 Owner）；③ 迁移**永不伪造 abolished_at**（废除时间只能来自废除事务 now()）。未改变 V0.4 已接受的废除语义——`legacy_inactive` 只为存量保留，不进入任何新写路径。
- **修改文件**：物理模型（PM-3 CHECK/形状约束、§4.1 证据表、§4.4 G-2、§4.5.3 分诊 SQL、§4.6 BT-MIG-02、知情点⑥）；追溯矩阵（§6 R6 行）。
- **遗留**：`legacy_inactive` 行的最终处置（保留/清理/改判）为 Owner 未决项（U-5 关联）；分诊 SQL 已备。

## 7. R7 — SQL 与 API 细节（已完成，5 项全处理）

1. **PM-5 表达式唯一索引**：`uq_context_reference_unique_pair` 改为有效 `CREATE UNIQUE INDEX ... (COALESCE(...))` 语句（原稿表级 UNIQUE 约束写法无效——COALESCE 表达式不能进表级约束，评审正确）；同节补两个 target_sequence 唯一索引。**文件**：物理模型 PM-5。
2. **命名确认不信任客户端**：`PUT .../subjects/{sid}/name` Body 改为 `{title}`（删除 `name_confirmed_by_user`）；确认事实=专用命名路由 × 服务端 `is_active_human` 实核 × 服务端落 `official_name_confirmed_by/at`（subject 新增两列，迁移存量置 NULL 不伪造）；`400 name_not_confirmed` 错误码删除；Goal 命名沿用既有 confirm 路由。`confirm_abolish` 保留并写明保留理由（两步 UX 的显式同意绑定 + 同一身份闸门兜底），供复审复核。**文件**：HTTP §3.7/§4、物理模型 PM-3/PM-12/§4.3、IVP §9。
3. **GoalChat 终态统一**：新增终态行为矩阵（全部用户写 409 `goal_chat_not_active`、读取全放行、Worker 写由 write_epoch 拒绝、complete/cancel 前置不变）——命名/指针/消息/引用/废除/历史读取逐类写明。**文件**：物理模型 PM-12、HTTP §5。
4. **审计覆盖边界如实**：现行缺口（聚合生命周期/goal/output 写/消息追加/命名均未接 `governance.audit_log`，OD-04=B 另立任务）保留并在命名节明示「行内确认证据不替代审计事件」；本候选未暗示任何未实现审计事件已完整。**文件**：HTTP §3.7（源审计报告 §5 原有事实未改动）。
5. **错误码/幂等/并发一致性**：幂等总表重写为 10 行（补 GoalChat 创建、Subject `client_request_id` 新幂等键、引用创建锁序/幂等、命名），锁列全部对齐 PM-14；`name_not_confirmed` 移除；SubjectView 增 `legacy_inactive`/`official_name_confirmed_at`/`legacy_root_subject_id` 字段；终态矩阵挂接全部前置列。**文件**：HTTP §3.4/§4/§5、物理模型 PM-12。
- **遗留**：GoalChat 创建无幂等键（沿用现行行为，未新增——非本轮授权引入新语义，已在总表如实标注）。

## 8. R8 — 旧文档语义冲突全文审计（已完成，结构性补强）

- **方法与覆盖**：独立审计子代理对权威快照（origin/main worktree）`docs/**` 全量 **699 个 markdown** 做七类旧概念（Root Subject/主对话、MainConversation、Fork/fork_anchor/分叉、CurrentSubject/当前主题、inactive、旧消息归属、旧 Output provenance）定向全文搜索 + 逐命中语义分类；根级 md 零命中；`result/**` 按仓库约定属历史归档不入扫描面（已声明）。
- **产出（冲突矩阵 §5 新增附录）**：① 处置修正对照表——原 §1.2/§1.3 的 5 处判定被全文证据升级（K-01 登记册需 V0.4 轮修订、K-02/K-07 升级 Revise、设计整合基线升级 Supersede、总架构协调修订新增 Supersede、人机交互架构 V0.3 升级 Revise/Supersede）；② 新发现需修订文档清单（React 原生交互 V0.2、React 核心线框 V0.2、**DEV-TASK-166 仍锚定旧 UI 规范**、Figma 交付族等）→ 后续文档修订任务建议；③ 历史记录类/同名噪声（fork=git/进程分叉、inactive=principal/activation/context-item）无动作声明；④ 概念⑦（Output 归属 Subject）**全文零活跃命中**。
- **结构事实**：accepted V0.4 文件本体在未合并的 PR #65 分支（docs/ 无 V0.4 文件）；docs/ 全域无「已被 V0.4 取代」标注——supersede 落位属控制会话在 Owner 验收后的整合动作（本任务不改 docs/）。
- **完备性声明更新**（冲突矩阵 §4）：七类概念族的原「结构级核对」局限已由全文审计补齐；非概念性语义漂移仍以结构核对为准（已声明剩余局限）。
- **修改文件**：冲突矩阵（§4 更新、§5 新增三小节）；FOLLOWUP 拆分（§3 文档修订欠账行）；追溯矩阵（§6 R8 行）。
- **遗留**：文档修订欠账为一组后续文档任务建议（登记/激活归控制会话/Owner）；DEV-TASK-166 的重对齐属该任务责任会话。

## 9. U-1…U-6 逐项处理（冲突矩阵 §3 重写为分类化矩阵）

| # | 性质裁定 | 本轮动作 | Owner 决策需求 |
|---|---|---|---|
| U-1 当前 Discussion 持久化 | 产品行为 + 可作 Alpha 技术默认 | 维持默认不持久化；DB/API/UI 影响列明（无列/无端点/URL 恢复） | 验收确认默认即可；改行为才需决策 |
| U-2 同 Discussion 串行 | 技术默认（沿用已实现行为） | 重锚定到 Discussion（per-Discussion 部分唯一索引 + 409 码 + UI 禁用）；放宽属产品行为 | 同上 |
| U-3 用户专属操作身份口径 | 技术默认（复用先例） | 逐端点授权列沿用 OwnerScope+active human | 无需单独决策 |
| U-4 abolished 只读入口 | 技术默认 | 同一读端点按 archived 放行只读（NIT-4） | 无需 |
| U-5 alpha 数据处置 | Owner 知情点/决策（R6 后规则收紧） | 映射保留方案 + fail-closed 守卫 + 分诊程序 + 备份回滚；备选 B 保留 | **是**（方案二选一 + 若 G-2 触发的分诊改判授权） |
| U-6 引用移除 | **产品决策（未决）**；Alpha 默认=不提供 | 三文档统一「持久存在、无移除入口」；AC-UI-206 修订；增量补充路径写明 | **是**（Alpha 默认知情确认；移除语义属新增产品行为） |

- 全部六项均**未**写成 Owner Decision Record；矩阵逐项标注「性质分类 / API-DB-UI 影响 / 推荐 / 是否需 Owner 决策」。

## 10. 关联交付物同步清单（修订轮 1 实改 10 文件 + 新增 1 文件）

| 文件 | 修订要点 |
|---|---|
| BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md | PM-1/2/3/4/5/9/10 修订；PM-10-B/PM-13/PM-14 新增；PM-11/PM-12 重写；§4 全节重写（R2/R6）；§5/§6 更新 |
| HTTP-API-CONTRACT-CANDIDATE.md | §3.1 timeline 重写；§3.3/§3.4/§3.7/§4/§5/§6/§7 修订 |
| V04-REVISION-CANDIDATES.md | §A6/§B4/§B5/§B7 统一序列语义 |
| UI-INTERACTION-SPEC-V2.0-CANDIDATE.md | §5 统一时间线；AC-UI-206 修订 |
| V04-CONFLICT-MATRIX.md | §3 U 矩阵分类化重写；§4 完备性更新；§5 R8 审计附录新增 |
| TRACEABILITY-MATRIX-OQ-I-AC.md | 元素登记扩充；OQ-01/02 行更新；§6 新增断言登记 |
| FOLLOWUP-TASK-DECOMPOSITION.md | 建议号 176/177（175 撞号修正）；验收增项（BT-CONC/BT-MIG/恰一/触发器）；依赖面（175 Button 正交）；文档欠账行 |
| IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md | timeline 路由、命名 DTO、不变式同步 |
| README.md | 修订轮 1 章节、基线更新、Artifacts 表全量更新（顺带修复原表 BACKEND-Physical-… 断链） |
| EXECUTION-REPORT-2026-12-27.md | §11 修订轮附记 |
| REVISION-ROUND-1-REPORT.md | 本报告（新增） |

所有文件引用同一套物理模型/API 行为/UI 呈现语义（统一序列时间线、恰一互指 FK、PM-14 锁序、fail-closed 迁移）；追溯矩阵与任务拆分同步更新，未只改主文档。

## 11. 本轮提交链（修订轮 1；base=`e333ef10`，9+1 提交直上 main）

| 提交 | 内容 |
|---|---|
| `47af3e95` | 物理模型（R1/R2/R3/R4/R6/R7） |
| `485c6b42` | HTTP 契约（R5/R7） |
| `b5554f1e` | 修订候选 §A/§B（R5） |
| `be944ee0` | UI 规范（R5） |
| `7a60eb96` | 冲突矩阵（R8+U 矩阵） |
| `95e930fd` | 追溯矩阵同步 |
| `2d509de7` | 任务拆分（176/177 重编号+验收增项） |
| `8d164c42` | IVP §9 增量同步 |
| `b4a157d2` | README+执行报告附记 |
| （本提交） | 本报告——链尾；推送后以 `git log origin/main` 核验最终链 |

执行中他会话推送使 origin/main 自 50a449d0 前进至 e333ef10（仅 result/DEV-TASK-175/ 文件，与本报告覆盖文件零重叠）；提交后 rebase 一次（零冲突），报告内 SHA 为 rebase 后最终值。按仓库仅主线规则小步提交、显式路径暂存（未 `git add -A`）、每次提交前核验主线内容。

## 12. 完成标准对照（任务书 §九 1–10）

| # | 标准 | 状态 |
|---|---|---|
| 1 | R1–R6 全部有明确可执行修订方案 | ✅（§1–§6；DDL/迁移/锁序/触发器/统一模型/fail-closed 全落地） |
| 2 | R7–R8 全部处理或说明无法处理原因 | ✅（R7 五项全处理；R8 全文审计完成，遗留=后续文档任务建议） |
| 3 | SQL DDL 可执行且约束逻辑闭合 | ✅（PM-13/PM-5/PM-3 全部有效语句；闭合论证在 PM-13 表格与 PM-11 四层论证） |
| 4 | 迁移不将旧 Root Subject 错误保留为新 Subject | ✅（整行迁出 legacy 表；事务尾断言「双 NULL 行数=0」+ BT-MIG-05） |
| 5 | 并发锁序与指针约束有完整说明及测试设计 | ✅（PM-14 十路径矩阵 + 三段死锁自由论证 + BT-CONC-01…10；PM-10-B + BT-ABS-08/09） |
| 6 | 消息与引用可见性/排序/分页/UI 一致 | ✅（统一序列模型贯穿 PM-5/§B/API/UI/IVP 四层） |
| 7 | 旧 inactive 映射有证据或明确保守处理 | ✅（代码证据齐备；fail-closed + Owner 分诊；数据库行分布未核验已如实声明） |
| 8 | 设计文档与追溯矩阵一致 | ✅（§10 清单；PM/API/UI/RC 代号表同步） |
| 9 | 提交完整修订报告及 commit SHA | ✅（本报告 + §11 链） |
| 10 | 不越过原任务授权边界 | ✅（仅 result/DEV-TASK-174/**；无实现仓库/协议/治理/V0.4 改动；未创建激活任何 Task；未触库未部署） |

## 13. 遗留风险与未决事项汇总

1. **Owner 决策项**：U-5 数据处置方案（保留映射 vs 备选 B）+ inactive 分诊授权（若触发）；U-6 引用移除语义（Alpha 默认仅知情确认）；备选 B 取舍；两条实现线（176/177）登记与排期；PR #82 陈旧 OPEN 处置；PR #7 验收时点。
2. **实现期风险**：迁移 0084 仍是最大单项（守卫/归档/重编号已在设计层闭合，BT-MIG 套件为验收门）；PM-14 BT-CONC 需真实并发 harness；统一序列为引用创建引入 Discussion 取号路径（已在 PM-12 锁序内）。
3. **文档欠账**：冲突矩阵 §5.2 清单（含 DEV-TASK-166 重对齐）待控制会话整合排期。
4. **未核验声明**：alpha/本地库实际数据未检（边界禁令）；PostgreSQL 16 触发器/FK 具体行为在实现任务验证（设计按标准语义）。

—— 交付状态：**REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW**（不自行宣布 PASS/ACCEPT/COMPLETED；本轮不要求独立复审，由项目控制会话直接复审）。

---

**修订轮 6 附记（2026-12-27；仅追加，不改写上文历史结论）**：本报告形成于 DEV-决策-031/032 之前，其中「U-5/U-6 未决/待 Owner 决策」「清空重建仍为候选」以及 React 前端方向 / Idevance/frontend / PR #7 / DEV-TASK-165/167 / OD-01…OD-04 相关表述，均已被 main 上的 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留 + 迁移前盘点/可恢复备份及恢复验证证据；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 Idevance/ai-pm-frontend 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) supersede。本报告保留为历史记录；当前状态与交付结论以修订轮 6 报告及候选文档为准；本轮未执行任何数据库/SQL/迁移/前端测试。
