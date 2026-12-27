# DEV-TASK-174 Result Archive

- Task: [DEV-TASK-174](../../docs/开发/任务/DEV-TASK-174-HCI-01-V0.4实现就绪设计-物理模型API与UI契约.md)
- Governance issue: [#66](https://github.com/Idevance/dev-ai-om/issues/66)
- Created: 2026-12-27
- Status: **Executor delivery complete → 项目控制会话评审提出 R1–R8 → 修订轮 1 已交付 → 项目控制会话复审 NEEDS REVISION（B1/B2/B3）→ 修订轮 2 已交付 → 项目控制会话第二轮复审 NEEDS REVISION（B2/B3）→ 修订轮 3 已交付 → 项目控制会话第三轮复审 NEEDS REVISION（B2-1/B2-2/B3-1）→ 修订轮 4 已交付（2026-12-27）→ 项目控制会话复审 NEEDS REVISION（B2-1/B3-1）→ 修订轮 5 已交付（2026-12-27）→ 状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`；待控制会话复审与 Owner 设计验收**
- Authority: Owner instruction 2026-12-27; scope restricted to read-only source audit and technical/documentation design（修订轮 1 授权边界同原任务：仅 `result/DEV-TASK-174/**`）.
- Source baseline at handoff preparation: dev-ai-om main `bb81434ad5b7c61b2844c1ce0031cb055464f837`; ai-pm master `05cbe10f7d5f5ba563361345653bb682d8cdc5db`; frontend main `1943af3de255cc8d052484d6cfa2ec4a38880a7e`; React PR #7 `68ee9f13d7ab2f05ce59e9adb5e60d446f71f140`; pc-platform main `5c623372496fa97e7eebe88aea4297ef202d4ab3`.
- Verification: handoff prompt checked against DEV-PLAN-009 active manual handoff template and the DEV-TASK-174 contract. Executor ran 2026-12-27 from dev-ai-om main `27e8b142` — **all pinned baselines re-verified zero drift**（见执行报告 §2）；no source repository modified.
- 修订轮 1 基线（2026-12-27）：dev-ai-om `origin/main=50a449d0`（自 `f44ef2b4` 前进 5 提交：DEV-TASK-175 登记 5 提交 + DEV-TASK-170 R1.1 记录；**result/DEV-TASK-174/** 内容零变化，无基线漂移）；ai-pm 代码证据基线 `05cbe10f`（另以本地 HEAD `a226774d` 全量复核 inactive 写入点，两版结论一致）。修订轮 1 最终提交 `faf20d4388a34e9b60237fcf3d7b7098b852e667`。
- **修订轮 2 基线（2026-12-27）**：主工作区 `C:\projects\idevance\dev-ai-om` 当时被另一会话占用（分支 `docs/dev-task-170-auth-session-remediation`，工作区干净），本轮使用独立 worktree（分支 `main`）操作；实际基线 `origin/main=2bdf78726055d0568fd07983f67e54baabd70cd4`（已确认修订轮 1 最终提交 `faf20d43` 为其祖先；`result/DEV-TASK-174/` 与修订轮 1 交付零漂移）。**本轮实际基线 SHA 记为 `2bdf78726055d0568fd07983f67e54baabd70cd4`。**
- 修订轮 2 提交链与最终 HEAD SHA 见 **[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)** §0（交付末端 HEAD 以 `git log -1` 为准）。
- **修订轮 3 基线（2026-12-27）**：主工作区 `D:\projects\dev-ai-om` 被另一会话占用（`docs/dev-task-170-auth-session-r4-v41` 且工作区有未提交改动），本轮使用独立 worktree `D:\projects\dev-ai-om-wt174-r3`（分支 `docs/dev-task-174-revision-round-3`）；实际基线 `origin/main=1e7dbef6adb8f6fba552983e711c8888f9920d63`（已确认修订轮 2 交付 `1e7dbef6` 为主线 HEAD；`result/DEV-TASK-174/` 与修订轮 2 交付零漂移）。**本轮实际基线 SHA 记为 `1e7dbef6adb8f6fba552983e711c8888f9920d63`。** 提交链与最终 HEAD SHA 见 **[REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)** §0/§1。
- **修订轮 4 基线（2026-12-27）**：本机独立 worktree `C:\projects\idevance\wt-174-r2`（分支 `main`，因主工作区 `C:\projects\idevance\dev-ai-om` 被另一会话占用在 `docs/dev-task-170-auth-session-remediation`）；已 `git fetch origin` 并 fast-forward 至 `origin/main=118e9f628c90a2a0b44314ee514e2ec1a1149dfb`（确认其为修订轮 3 最终提交且属于最新 `origin/main` 历史）。**本轮实际工作基线 SHA 记为 `118e9f628c90a2a0b44314ee514e2ec1a1149dfb`。** 提交链、最终 HEAD SHA 与修改清单见 **[REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)** §1/§3。
- **修订轮 5 基线（2026-12-27）**：同机 worktree `C:\projects\idevance\wt-174-r2`（分支 `main`）；已 `git fetch origin`，任务书指定修订轮 4 最终提交 `6f66c44951bd74df86a8104adc8fd35b819a4610` 属于最新 `origin/main` 历史；开工实际工作基线为最新 `origin/main=b998e2530e1c59ddce36520f8ce1445736c512ab`（较轮 4 前进 2 个 DEV-TASK-178 提交，`result/DEV-TASK-174/**` 零漂移）。推送前其他会话再推进 2 个 DEV-TASK-178 提交至 `origin/main=52c8ccee069ed9fc5b51a6a28ec3fcd9c3fcbda8`（`result/DEV-TASK-174/**` 仍零漂移），本轮 2 个提交已无冲突 rebase 到该最新主线。**开工实际基线 SHA 记为 `b998e2530e1c59ddce36520f8ce1445736c512ab`；rebase 后最终基线 `52c8ccee069ed9fc5b51a6a28ec3fcd9c3fcbda8`。** 提交链、最终 HEAD SHA 与修改清单见 **[REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md)** §1/§3。

## 修订轮 1（2026-12-27，R1–R8）

按项目控制会话直接评审的六项阻塞问题（R1 恰好一个 / R2 Root Subject 迁移 / R3 锁序 / R4 指针约束覆盖转换 / R5 引用可见性-排序-分页-UI 一致 / R6 inactive 证据化）与两项一般修订（R7 SQL/API 细节 / R8 旧文档全文审计）完成修订；逐项处理结果、证据与遗留风险见 **[REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)**。全部关联交付物已同步修订（物理模型 PM-13/PM-14/PM-10-B/§4 重写；HTTP 契约统一时间线+命名信任修正；UI 规范 §5/AC-UI-206；修订候选 §A/§B；冲突矩阵 U 矩阵分类化+§5 审计附录；追溯矩阵 §6；任务拆分编号修正 176/177）。本轮不创建/激活任何 Task，不改中央协议、V0.4/ODR/历史候选，不进实现仓库。

## 修订轮 2（2026-12-27，B1–B3）

按项目控制会话直接复审结论 **NEEDS REVISION**（仅三个阻塞：B1 Root Subject 迁移列创建/使用顺序错误；B2 旧 inactive 分诊在旧 `CHECK (status IN ('active','inactive'))` 下不可执行；B3 统一时间线缺少数据库级跨类型序号唯一性）完成修复；**不重新设计系统、不修改 HCI-01 V0.4 已接受语义、不重新打开修订轮 1 已通过项（R1/R3/R4/R7/R8、U-1…U-6 分类原则）**。逐项处理、SQL 摘要、测试设计（全部标注为「已定义、尚未执行」，本轮未连接数据库/未执行迁移）与跨文档一致性核对见 **[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)**；完整可执行 SQL 见 **[MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)**。

- **B1**：正式迁移重排为单一事务 S0–S12（先建列/改名→回填→约束→触发器；先拆旧引用再删 root）；阶段 A 迁移 `0084_goal_chat_inactive_triage_prep.sql` 与阶段 C 正式迁移 `0085_goal_chat_v04_discussion_model.sql`（原任务书所称正式 Migration 0084，因阶段 A 须独立先提交且 sqlx 版本号纯数字而顺延）分离。
- **B2**：阶段 A（0084，additive 分诊台账表/视图/受控函数，不改旧表旧 CHECK）→ 阶段 B（Owner 逐行分诊 `record_subject_legacy_triage`，记录 subject/原状态/outcome/decided_by/decided_at/rationale/批次）→ 阶段 C（0085 G-2 只拒未分诊/快照过期行；`abolished_at=decided_at` 不伪造；`legacy_inactive` 独立只读保留态，SD archived）→ 阶段 D（后核验 SQL）。
- **B3**：新增 `goal_chat.discussion_timeline_entry` 统一登记表（PM-15），`UNIQUE (tenant_id, discussion_kind, discussion_id, sequence)` 数据库级跨类型唯一；Message/ContextReference 通过延迟复合 FK + UNIQUE + CHECK 与登记行 1:1 恰好一个；`next_sequence` 在 Discussion 行锁下递增、回滚不留空洞；`context_reference.target_sequence` 统一更名 `sequence`；HTTP timeline 游标编码/解码、kind 过滤与 `invalid_cursor`、UI §5/AC-UI-221/222、IVP 增量提案同步。
- 同步修正的既有缺陷：PM-3 `chk_subject_legacy_inactive_shape` 逻辑错误（已废止并改为 `(status='abolished') = (abolished_at IS NOT NULL)` + 状态 CHECK）、PM-13 `fk_goal_chat_goal_discussion` FK 列数错误、PM-3 补 `subject.client_request_id` 幂等列。

## 修订轮 3（2026-12-27，B2/B3）

按项目控制会话第二轮直接复审结论 **NEEDS REVISION**（仅两个阻塞：B2 inactive 分诊的 Owner 授权可信性与分诊快照完整性；B3 统一 Timeline 严格追加、不可变性及 keyset pagination 稳定性）完成修复；**B1 已通过静态审查不重新打开，其他冻结内容保持不变，U-5/U-6 仍为待 Owner 决策事项**。逐项设计、权限矩阵、快照比较矩阵、事务流程、测试定义与执行分级、跨文档一致性核验见 **[REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)**。

- **B2**：复用 `core.principal`（human + is_active）与 JWT/OwnerScope 身份链；能力角色 `aipm_triage_verifier`/`aipm_triage_authorizer` 收敛受控函数权限；`authorization_ref` → 持久化的外部 Owner Decision Record 验证结论（git commit SHA + 文件 SHA-256 + 验证人/时间，外部文件由可信服务验证）；`decided_by` 从可信会话身份由 DB 派生，函数无 `p_decided_by` 参数；授权撤销与批次关闭 append-only；13 项完整快照 + SHA-256 摘要在 G-2/S3-7/S12 逐字段复核，S0 锁 `goal_chat`+全部 inactive `subject` 行至 COMMIT。
- **B3**：`append_discussion_timeline_entry` 为运行期唯一合法取号入口（仅分配 `next_sequence+1`）；应用角色撤销 entry 直接 INSERT/UPDATE/DELETE 与 `next_sequence` 列 UPDATE；BEFORE 触发器强制 `sequence = next_sequence` 且禁止已登记条目 UPDATE/DELETE，子表身份锚不可变；排序键仅 `sequence ASC`，游标 `{v,g,d,s,k}` 绑定 GoalChat/Discussion/生效 kind；HTTP/UI/IVP/追溯矩阵同步。

## 修订轮 4（2026-12-27，B2-1 / B2-2 / B3-1）

按项目控制会话第三轮直接复审结论 **NEEDS REVISION**（仅三个阻塞：B2-1 分诊与 Owner Decision 撤销/批次关闭的并发竞争；B2-2 Subject 归属首次读取与加锁之间的 TOCTOU；B3-1 Timeline Entry 严格追加依赖可伪造 GUC）完成修复；**不重新打开 B1、R1/R3/R4/R7/R8、HCI-01 V0.4 已接受产品语义、Timeline 跨类型唯一性、keyset pagination `{v,g,d,s,k}` 契约、U-5/U-6 Owner 决策状态**。逐项说明、锁序/权限矩阵、测试定义（全部「已定义、尚未执行」）与执行分级见 **[REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)**。

- **B2-1**：`record_subject_legacy_triage` 对 `subject_triage_batch`/`subject_triage_owner_decision` 取 `FOR SHARE` 并在锁后重检关闭/撤销；`revoke_owner_decision` 对决策行取 `FOR UPDATE`、`close_triage_batch` 对批次行取 `FOR UPDATE`、`open_triage_batch` 对决策行取 `FOR SHARE`；先取锁方决定先后；已提交分诊行不删除，撤销后由 0085 G-2/S3-7/A10 拒绝；治理锁序在 PM-14 域锁之前且无环。
- **B2-2**：初次读取 Subject 仅确定候选 GoalChat 锁对象；锁定 GoalChat+Subject 后重新比较 `id`/`tenant_id`/`goal_chat_id`，并复核 Subject tenant = 批次 tenant、决策 tenant/purpose/target_migration、`status='inactive'`；不一致 fail-closed `triage_subject_ownership_changed` 并要求 ROLLBACK 后新事务重试；快照取自锁定行（不依赖 `updated_at`）；失败路径零台账行。
- **B3-1**：废弃可伪造 GUC `goal_chat.timeline_allocated`；新增专用函数执行角色 `aipm_timeline_fn`（NOLOGIN/NOINHERIT/非特权，非 app/分诊成员），`append_discussion_timeline_entry` 由其持有（SECURITY DEFINER + 锁定 search_path）；触发器以 `current_user='aipm_timeline_fn'` 验证可信能力；`next_sequence` INSERT 仅 0 / UPDATE 仅函数精确 +1；应用角色无 entry 直写与 `next_sequence` 更新权限且不能 `SET ROLE`；表属主/迁移角色与 DBA/超级用户属受信边界，不声称防御超级用户。
- **测试分级**：本轮**未连接任何 PostgreSQL、未执行任何迁移或 SQL 测试**；BT-TXN-01…05、BT-TOCTOU-01…06、BT-CAP-01…06 及既有 BT-AUTH/BT-SNAP/BT-MIG/BT-TL/CT-TL/FT 全部为「已定义但尚未执行」，需 Backend/React 实现任务阶段执行；属主/DBA 负向用例显式标注管理员信任边界。

## 修订轮 5（2026-12-27，B2-1 / B3-1）

按项目控制会话第四轮直接复审结论 **NEEDS REVISION**（仅两个阻塞：B2-1 并发控制依赖 READ COMMITTED 但未强制/验证隔离级别；B3-1 专用函数执行角色 `aipm_timeline_fn` 缺显式 schema USAGE 与部署断言）完成修复；**不重新打开 B1 Root Subject 迁移顺序、B2-2 Subject 归属二次验证、R1/R3/R4/R7/R8、HCI-01 V0.4 已接受语义、Timeline 跨类型唯一性、严格追加总体架构、`{v,g,d,s,k}` 游标契约、U-5/U-6 Owner 决策状态**。逐项说明、隔离入口覆盖清单、schema 权限矩阵、权限断言及 catalog 检查说明、测试定义（全部「已定义、尚未执行」）与执行分级见 **[REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md)**。

- **B2-1**：0084 §1.11.0 新增 `goal_chat.assert_triage_transaction_isolation(entry)`（SECURITY INVOKER，读 `current_setting('transaction_isolation')`）；五个受控写入入口（`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage`）在 BEGIN 后第一条执行语句调用它；非 `read committed` 立即抛 `triage_transaction_isolation_unsupported` 并在任何业务写入前 fail-closed；不依赖文档约定、不在函数内切换隔离级别、不假定 SECURITY DEFINER 改变隔离级别；既有行锁序/锁后重检与 append-only 不变。
- **B3-1**：0085 S9-5 显式 `GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn` 与 `GRANT USAGE ON SCHEMA core TO aipm_timeline_fn`（不扩大 PUBLIC、不授予 app/分诊角色成员资格、不可 SET ROLE）；明确函数实际访问 schema/对象；S12 A11 与 D-7 扩展为基于真实 `pg_catalog`/ACL 的权限断言（NOLOGIN 角色属性、schema USAGE、成员资格、app 无 entry 四类写权限与 `next_sequence` 更新、app 可 EXECUTE append、函数属主/SECURITY DEFINER/固定 search_path/无废弃 GUC 依赖、fn 最小权限与无多余权限）；保留跨类型唯一、取号/回滚、不可变性与禁止物理删除规则；DBA/超级用户属受信边界不防御。
- **测试分级**：本轮**未连接任何 PostgreSQL、未执行任何迁移或 SQL 测试**；新增 BT-ISO-01…08、BT-CAP-07…12 均为「已定义、尚未执行」，并新增可执行测试脚本 `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh` / `.sql`（标注环境前置与管理员信任边界），需后续 Backend 实现任务在隔离测试 PostgreSQL 上执行；既有 BT 项保持「已定义、尚未执行」。
- **边界遵守**：写入严格限于 `result/DEV-TASK-174/**`；未改任何实现仓库、中央协议、HCI-01 V0.4、ODR、Task Register、Status Board；未创建/激活 DEV-TASK-176/177；未执行迁移或连接数据库；未合并/部署/发布；未自行宣布 PASS/ACCEPT/COMPLETED。本轮交付状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。

## Artifacts

| Artifact | Purpose | Provenance / status |
|---|---|---|
| [DISPATCH-PROMPT.md](DISPATCH-PROMPT.md) | Complete manual execution handoff for an Owner-selected external executor | Project Control Session authored 2026-12-27; dispatched to executor session 2026-12-27 |
| [EXECUTION-REPORT-2026-12-27.md](EXECUTION-REPORT-2026-12-27.md) | Full executor execution report（基线核验/认知加载/共享能力/审计发现/交付清单/未决项；§11 为修订轮 1 附记） | Executor 2026-12-27；修订轮 1 同日增补 |
| [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md) | 修订轮 1 报告（R1–R8 逐项处理结果、证据、修改文件、遗留风险、未决事项；历史记录保持不重写） | Executor 2026-12-27 |
| [REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md) | 修订轮 2 报告（B1/B2/B3 逐项修复、关键 SQL、迁移阶段与事务边界、并发完整性论证、BT-MIG/BT-TL 测试设计及执行分级、跨文档一致性、权限边界；状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`） | Executor 2026-12-27；修订轮 2 新增 |
| [REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md) | **修订轮 3 报告（B2 授权机制与权限矩阵、快照比较矩阵、G-2/迁移事务二次验证、B3 序号分配事务、不可变性与删除策略、Keyset Pagination 完整契约、测试定义与执行分级、跨文档一致性、HCI-01 V0.4 核验、冻结范围与未解决事项；状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`）** | Executor 2026-12-27；历史记录不重写 |
| [REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md) | **修订轮 4 报告（实际基线 SHA、最终 HEAD SHA、提交列表、修改文件清单、B2-1/B2-2/B3-1 修复说明、关键事务锁序与权限矩阵、测试实际执行情况=未执行、未解决事项、冻结内容未修改证据；状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`）** | Executor 2026-12-27；历史记录不重写 |
| [REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md) | **修订轮 5 报告（实际基线 SHA、最终 HEAD SHA、提交列表、修改文件清单、B2-1 事务隔离保证及入口覆盖清单、B3-1 schema 权限矩阵、权限断言及 catalog 检查说明、测试实际执行情况=未执行、未解决事项、冻结内容未修改证据；状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`）** | Executor 2026-12-27；本轮新增 |
| [TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh](TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh) / [.sql](TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql) | 修订轮 5 可执行 PostgreSQL 测试脚本（BT-ISO-01…08 隔离级别双事务并发/拒绝 + BT-CAP-07…12 schema USAGE 与权限拦截/负向/恢复；标注环境前置与管理员信任边界；**已定义、尚未执行**） | Executor 2026-12-27；本轮新增（未执行） |
| [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md) | **完整可执行迁移 SQL：阶段 A（0084 授权/分诊准备 DDL 与角色权限收敛；B2-1 行锁串行化/B2-2 归属二次验证）/阶段 B（可信 Owner 分诊 runbook + 并发重试规则）/阶段 C（0085 S0–S12 单事务 DDL+DML，含 B3-1 专用函数执行角色所有权与能力守卫触发器、S12 A1–A11）/阶段 D（后核验 SQL）+ 顺序依赖核对表** | Executor 2026-12-27；修订轮 1/2/3/4/5 更新（本轮：B2-1 隔离断言、B3-1 schema USAGE 与 catalog 断言；未执行） |
| [SOURCE-AUDIT-BASELINES-2026-12-27.md](SOURCE-AUDIT-BASELINES-2026-12-27.md) | ai-pm/frontend/PR/CI 源码与验证基线审计（零漂移矩阵、27 路由面、能力分级、PR#82 内容包含证明、T4-b 残余登记） | Executor 2026-12-27；只读审计（未因修订轮变更；inactive 代码证据增补见物理模型 §4.1 与修订轮报告） |
| [V04-CONFLICT-MATRIX.md](V04-CONFLICT-MATRIX.md) | V0.4 × 既有权威文档冲突矩阵（13 冲突处置 + 9 兼容 + 未决 U-1…U-6 分类化；§5 全文审计附录；§6 修订轮 2 附记；§7 修订轮 3 附记 B2/B3；§8 修订轮 4 附记 B2-1/B2-2/B3-1） | Executor 2026-12-27；修订轮 1/2/3/4/5 更新 |
| [V04-REVISION-CANDIDATES.md](V04-REVISION-CANDIDATES.md) | 消息可见性/执行模型/执行持久化/Output/交付要求/集成验收/设计基线 修订候选（§A–§H；§A/§B 为 R5/B3 统一序列语义、`legacy_inactive` 仅迁移存量只读） | Executor 2026-12-27；修订轮 1/2 更新（修订轮 3 核验无语义冲突，未改） |
| [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md) | React UI 交互规范 V2.0 候选（对齐 V0.4；AC-UI-201…222；§5 单 `sequence ASC` 与游标绑定语义、§13 legacy_inactive、AC-UI-221/222） | Executor 2026-12-27；修订轮 1/2/3 更新 |
| [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) | 物理数据模型 + Migration 策略候选（PM-1…PM-15：PM-15 B3-1 函数能力隔离/角色所有权矩阵、授权可信性与完整快照、B2-1 并发串行化与 B2-2 归属二次验证、恰一互指 FK、废除侧触发器、全局锁序、阶段 A/C 迁移摘要） | Executor 2026-12-27；修订轮 1/2/3/4 重大更新 |
| [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) | HTTP API 契约候选（统一 timeline 读面 + `{v,g,d,s,k}` 游标编码/解码、单 `sequence ASC`、kind 过滤、`invalid_cursor`、ReferenceView `sequence`、DTO/错误码/授权/幂等/终态矩阵；同步 B3-1 能力隔离与 B2 内部并发说明，HTTP 语义不变） | Executor 2026-12-27；修订轮 1/2/3/4/5 更新 |
| [IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md](IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md) | `IVP-AI-PM-HTTP-001` §9 精确增量提案（PROPOSAL/Draft；严格追加/不可变性、游标与分页契约、`invalid_cursor`、`ReferenceView.sequence`、`legacy_inactive` 只读；含 §8 勘误建议） | Executor 2026-12-27；修订轮 1/2/3 更新；中央文件由控制会话整合 |
| [TRACEABILITY-MATRIX-OQ-I-AC.md](TRACEABILITY-MATRIX-OQ-I-AC.md) | OQ-01…11 / I-01…28 / AC-01…32 全覆盖追溯矩阵（含 §6 修订轮 1 断言、§7 修订轮 2 BT-MIG/BT-TL、§7.4 BT-AUTH/BT-SNAP、§7.5 B3 16 项严格追加/不可变/分页断言、§7.6 修订轮 4 BT-TXN/BT-TOCTOU/BT-CAP 与既有项重标注；全部已定义未执行） | Executor 2026-12-27；修订轮 1/2/3/4/5 更新 |
| [FOLLOWUP-TASK-DECOMPOSITION.md](FOLLOWUP-TASK-DECOMPOSITION.md) | Backend / React Frontend 后续实现 Task 拆分提案（建议号 176/177 仅为候选不激活；能力角色含 `aipm_timeline_fn` 与可信 ODR 验证服务、两阶段迁移、BT-AUTH/BT-SNAP/BT-MIG/BT-TL/BT-TXN/BT-TOCTOU/BT-CAP 套件、UI 断言、Owner 决策点、§4 修订轮 4 增量） | Executor 2026-12-27；修订轮 1/2/3/4 更新；未创建/激活任何 Task |

Executor commits（原轮，rebase 到主线 `907b124a` 后最终链）：`e2ffe9a1`（冲突矩阵）→ `2d8bd4bb`（UI V2.0）→ `96420349`（修订候选）→ `18c2e2e8`（物理模型）→ `4e1214cc`（追溯矩阵）→ `b167fa12`（HTTP 契约）→ `e980f9f6`（IVP 增量）→ `eed98b5d`（契约修正+任务拆分）→ `f93c390c`（审计报告）→ `b91e34e6`（README+执行报告）。执行中曾因他会话推进主线 rebase 一次（原链 85961aa4…2b72be06，零冲突）。修订轮 1 提交链见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md) §9（基线 `50a449d0`）。


## Owner direction update — 2026-12-27

- [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md) is the project-level authority for HCI-01: Vue 3 `Idevance/ai-pm-frontend` is the sole planned frontend direction; U-5 uses Alpha data mapping/retention; U-6 means Alpha has no Context Reference removal capability.
- The historical React Frontend implementation proposal in [FOLLOWUP-TASK-DECOMPOSITION.md](FOLLOWUP-TASK-DECOMPOSITION.md) is superseded for HCI-01. Its historical wording is retained as provenance and must not be used as current direction.
- **DEV-TASK-177 — HCI-01 V0.4 Goal-chat Vue 3 Frontend Implementation** has been formally registered as **Proposed / Not Authorized**: [Task contract](../../docs/开发/任务/DEV-TASK-177-HCI-01-V0.4-Goal-chat-Vue3前端实现.md), [Governance Issue #71](https://github.com/Idevance/dev-ai-om/issues/71).
- DEV-TASK-174 static design review PASS does not equal complete Owner design acceptance. The Vue 3 UI specification and provider-owned HTTP contract also remain acceptance gates. No implementation, database migration, backend/API change, merge, release or deployment is authorized by this registration.
