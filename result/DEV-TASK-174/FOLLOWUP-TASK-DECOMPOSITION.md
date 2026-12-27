> **Owner direction supersession notice — 2026-12-27（修订轮 6 更新）:** This decomposition was authored before DEV-决策-031/032. Its historical references to a React Frontend implementation, `Idevance/frontend`, DEV-TASK-167/PR #7 as a frontend prerequisite, DEV-TASK-165/167 architecture prerequisites, OD-01…04 and React-shell technical assumptions are superseded for HCI-01 and are retained only as historical proposal/provenance. The sole planned frontend direction is Vue 3 `Idevance/ai-pm-frontend` (DEV-032 D32-3). DEV-TASK-177 is formally registered for the Vue 3 implementation as **Proposed / Not Authorized** ([Task](../../docs/开发/任务/DEV-TASK-177-HCI-01-V0.4-Goal-chat-Vue3前端实现.md), [Issue #71](https://github.com/Idevance/dev-ai-om/issues/71)). DEV-TASK-176 Backend has since been separately registered and activated by Owner decision ([OWNER-DESIGN-ACCEPTANCE-2026-12-27.md](OWNER-DESIGN-ACCEPTANCE-2026-12-27.md)); this revision round does not activate or change any Task status. UI V2.1 remains a PR #70 branch candidate (not merged, not Owner-accepted); the provider-owned HTTP API candidate remains DRAFT; the central IVP protocol is unchanged. This notice does not accept the HCI-01 design or authorize implementation. Historical text below is retained as provenance, not current direction.

---

# DEV-TASK-174 — 后续实现 Task 拆分提案（历史记录：Backend / React Frontend；当前 Vue 3 方向见 DEV-032）

- 日期：2026-12-27（修订轮 1：编号冲突修正、R1–R8 验收增项；修订轮 2：B1/B2/B3——两阶段迁移 0084+0085、Owner 分诊 runbook、统一时间线登记表、BT-MIG/BT-TL 套件；修订轮 3：B2 能力角色与可信 ODR 验证服务、完整快照摘要、B3 严格追加写入函数/不可变性/新游标契约与 BT-AUTH/BT-SNAP/BT-TL-12…21 测试套件；**修订轮 4：B2-1 并发串行化、B2-2 Subject 归属二次验证、B3-1 专用函数执行角色 aipm_timeline_fn 与 BT-TXN/BT-TOCTOU/BT-CAP 测试套件**；**修订轮 6：按 DEV-031/032 标记 React 拆分与测试责任为历史提案、同步 U-5/U-6 已决与 Vue 3 方向；不重写历史正文**；记录见 [REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)、[REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)）
- 状态：**历史拆分提案（DRAFT 历史记录，修订轮 6 标记 superseded 的部分不再作为当前实现方向；不创建/激活任何 Task；当前方向与任务状态以 DEV-决策-032 及任务登记册为准）**
- 前置依赖（验收门）：本目录全部设计候选获 Owner 接受；冲突矩阵处置方案（含既有文档新版本落位）经控制会话整合。**当前已确认事实：** Backend baseline 已由 Owner 于 `131bfa03` 接受并另行激活 DEV-TASK-176；Vue 3 UI 规范（main 上、Owner 接受）、provider-owned HTTP 契约接受版本及中央协议整合仍是未完成门；DEV-TASK-177 保持 Proposed / Not Authorized。
- **Task 编号（修订轮 1 修正；修订轮 6 注）**：原建议号 **DEV-TASK-175 已被占用**——[DEV-TASK-175 — React 前端统一 Button / IconButton 公共组件实施] 按 DEV-031 已暂停，属历史背景；当时建议号为 **DEV-TASK-176（Backend）/ DEV-TASK-177（React Frontend）**。**当前实际登记：** DEV-TASK-176 = Goal-chat V0.4 Backend 实现（已由 Owner 接受并单独激活）；DEV-TASK-177 = HCI-01 V0.4 Goal-chat **Vue 3** 前端实现（Proposed / Not Authorized）。下方 §0/§2 中 React Frontend/`Idevance/frontend`/PR #7/DEV-TASK-165/167/OD-01…04 内容均为历史提案，已被 DEV-031/032 supersede，不得作为 Vue 3 实现依赖或能力证据。

## 0. 依赖与排序总览（【历史提案 — 已被 DEV-031/032 supersede】以下为 React 方向旧依赖图，仅保留作历史证据）

```text
DEV-TASK-174 设计候选 ──Owner 验收──┐
                                    ├─→ [176 Backend 实现]（ai-pm）──→ [协议 §9 随合并落中央文件（控制会话）]
DEV-TASK-165 架构候选修订闭环 ──────┤                                        │
DEV-TASK-167 PR #7 验收合并 ────────┴─→ [177 React Frontend 实现]（frontend）←┘（消费被接受 API 契约）
并行项：PR #82 处置裁决（Owner）；alpha 数据处置知情点（Owner）；
        DEV-TASK-175（Button 公共组件，已授权在途）= frontend 基础设施，与 177 正交（可被 177 复用，非阻塞前置）
```

- **先后依赖（历史）**：177 的 API 消费以被接受的 [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 为准；176 先行或与 177 的契约无关部分（shell 内交互框架/无 API 部分）并行，集成联调依赖 176 合并。**当前：** 177 为 Vue 3 `Idevance/ai-pm-frontend` 实现（Proposed / Not Authorized），不依赖 React PR #7/DEV-TASK-165/167，不得引用 React app shell、组件或测试作为能力证据。
- **DEV-TASK-175（Button 组件，修订轮 1 新登记事实；历史）**：原属 React 前端基础设施；按 DEV-决策-031 已暂停，不得继续推进或假定其产物可被 Vue 3 `ai-pm-frontend` 复用。
- **DEV-TASK-165 处置（历史，已被 supersede）**：React 架构候选/OD-01…04 仅为历史背景，不作为 Vue 3 实现前置或能力证据；Vue 3 实现须在开工时独立审计 `ai-pm-frontend`。
- **DEV-TASK-167 / PR #7 处置（历史，已被 supersede）**：React PR #7 未合并且不构成 Vue 3 实现前置；不得把 React Draft PR 内容当作 `ai-pm-frontend` 能力或 Vue 3 测试基线。

## 1. DEV-TASK-176（建议号，修订轮 1 改）— Goal-chat V0.4 后端实现

| 项 | 内容 |
|---|---|
| 仓库 | `Idevance/ai-pm`（遵循其自身已批准分支/PR 工作流；非 dev-ai-om 主线规则） |
| 基线（派发时核验） | `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 已合并；CI run `52017888341` 8/8 绿为最后已知绿基线——不验证新设计） |
| Goal | 实现被接受的物理模型候选（修订轮 3）+ **两阶段迁移 `0084_goal_chat_inactive_triage_prep.sql`（阶段 A 分诊准备与角色/权限收敛）+ `0085_goal_chat_v04_discussion_model.sql`（阶段 C 正式 V0.4，任务书原称正式 Migration 0084）** + HTTP 契约候选（修订轮 3，含 `{v,g,d,s,k}` 游标编码/解码、单 `sequence ASC` 排序、`invalid_cursor`、`ReferenceView.sequence`）；V0.4 全部 I-01…I-28 数据库/事务级保证；**B2 可信授权与完整快照、B3 `append_discussion_timeline_entry` 严格追加与不可变性（PM-15）** |
| 权威输入 | 本目录：物理模型候选（表/约束/**PM-15 统一时间线登记表**/**PM-13 恰一互指 FK**/**PM-14 全局锁序与交错矩阵**/**PM-10-B 废除侧触发器**/废除事务/迁移 §4 全节）、**[MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)（完整可执行 DDL/DML 顺序、阶段 B Owner 分诊 runbook、事务尾断言、阶段 D 后核验）**、HTTP 契约候选（统一时间线/DTO/错误码/幂等/授权矩阵/终态矩阵）、修订候选 §A–§D（行为契约）、追溯矩阵（BT/CT 断言 + §6/§7 修订轮断言登记）、冲突矩阵（退役清单 + U 矩阵分类） |
| 文件/模块边界 | `infrastructure/`（先建 `aipm_migrator`/`aipm_app`/`aipm_triage_verifier`/`aipm_triage_authorizer`/`aipm_timeline_fn` 能力角色并拆分运行时连接，**硬前置**；`aipm_timeline_fn` 必须 NOLOGIN 非特权且非 app/分诊成员，仅 migrator 在搬迁函数属主时可持有成员资格）；可信 ODR 验证服务组件（核验外部 Owner Decision Record 的 git commit SHA + 文件 SHA-256，经 `record_owner_decision_verification` 落库；不得由普通 REST 暴露）；`migrations/0084_goal_chat_inactive_triage_prep.sql`（阶段 A：授权/撤销/批次/关闭/分诊台账表 + 快照摘要函数 + 角色权限收敛 + 受控 SECURITY DEFINER 函数，additive，不改旧表/旧 CHECK；B2-1 决策/批次行锁串行化与 B2-2 归属二次验证）；`migrations/0085_goal_chat_v04_discussion_model.sql`（阶段 C：单事务 V0.4 迁移，S0–S12，含锁行 + 完整快照 G-2、S3-7 二次验证、`append_discussion_timeline_entry` 属主 `aipm_timeline_fn` 与严格追加/不可变/能力守卫触发器、S12 A1–A11 断言）；`crates/pm-application/src/goal_chat/*`（归属/可见性/subject/指针/废除/引用重写；消息/引用/Worker 最终回复全部改走统一取号函数；execution/orchestration/member 锚重锚定）；`apps/pm-api/src/pm_goal_chat.rs`（路由/DTO/`{v,g,d,s,k}` 游标编解码）；worker `apps/ai-pm-worker/src/main.rs` 不变或仅锚适配；**不触碰**非 goal-chat 域、`pm-domain`/`pm-infrastructure`、前端仓库 |
| 拆片建议 | T-B0 能力角色拆分 + 可信 ODR 验证服务（外部 git commit SHA/文件 SHA-256 验证并落 `subject_triage_owner_decision`；`SET LOCAL app.owner_principal_id` 仅在 JWT/OwnerScope 实核后设置；**BT-AUTH-01…08**）；T-B1 两阶段迁移 + schema/触发器/索引（0084 授权/分诊台账与快照摘要函数；0085 G-0/G-1/G-2 锁行 + 完整快照与授权检查、S3-7 二次验证、root 迁 legacy 三表、统一时间线历史重编号与 `next_sequence`、S9 严格追加函数/不可变触发器/权限收敛、事务尾 A1–A10 断言；**BT-MIG-01…11 + BT-SNAP-01…08** fixtures 套件）；T-B2 Discussion 读面（单 `sequence ASC` keyset + `{v,g,d,s,k}` 游标 + kind 过滤）+ 消息追加 + 显式引用（均经 `append_discussion_timeline_entry` 取号；**BT-TL-01…21**）；T-B3 Subject/指针/废除/命名路由 + 守卫（含 PM-10/PM-10-B 双触发器与废除事务 PM-11 锁序）；T-B4 worker 源锚重锚定 + write_epoch 双层栅栏 + 最终回复走同一取号函数；T-B5 既有 ~88 测试重锚定 + 新 BT/CT 套件（按追溯矩阵逐断言落名，**含 BT-CONC-01…10 真实并发交错套件、BT-GC-02/03/BT-SJ-03 恰一断言、BT-AUTH/BT-SNAP/BT-TL 全套件**） |
| 测试基线 | 既有命令：`cargo nextest run`（tiered CI：affected closure + PA-08 四分片 + doctests；本地需 DATABASE_URL 可达 Postgres）；已知本地环境事实（多套 dev 库，开工时探针确认在位容器）；BT-CONC / BT-TL 套件要求真实并发连接（非模拟）；BT-MIG 套件在 0076–0083 旧 schema fixtures 上按序执行 0084→分诊→0085 文件 |
| 验收标准 | ① 追溯矩阵 BT/CT 断言全覆盖且绿（含 §6 修订轮 1 与 **§7 修订轮 2/3/4 断言登记全表：BT-MIG-01…11、BT-AUTH-01…08、BT-SNAP-01…08、BT-TL-01…21、BT-TXN-01…05、BT-TOCTOU-01…06、BT-CAP-01…06、CT-TL-01**）；② DEV-TASK-168 既有 member_team/execution/domain_context 测试零回归绿（兼容边界 §3 逐项核对）；③ CI tiered + PA-08 全绿；④ `goal_chat` schema 无 Root/fork/current_subject 残留 + PM-13 双向 NOT NULL/互指 FK 在位 + `uq_timeline_entry_discussion_sequence` 跨类型唯一约束 + `append_discussion_timeline_entry`（owner=`aipm_timeline_fn`，search_path 锁定，无 GUC 凭据）与严格追加/不可变/能力守卫触发器 + 应用角色权限收敛且不可 SET ROLE 到函数执行角色（§4 D-7 / S12 A11）+ 分诊/撤销/关闭真实双事务并发串行化 + Subject 归属二次验证 fail-closed + `chk_subject_status_v04` 仅允许 active/abolished/legacy_inactive；⑤ 两阶段迁移在种子化旧数据 fixtures 上确定性重建验证（0084 独立提交且旧应用读取不变；角色分离前置；无 inactive / 全部已分诊 / 部分未分诊、快照冲突、授权撤销均 G-2 中止且全回滚；Owner 两类映射；`abolished_at=decided_at` 不伪造；分诊与迁移中断重试幂等；非终态→G-1 中止；root 归档完整性与无孤儿；output owner 不变；台账签名不变）；⑥ 死锁零发生（BT-CONC/BT-TL/BT-TXN 证明义务）；⑦ 无实现仓库外写入；⑧ 管理员信任边界明示：属主/DBA 负向用例标注边界，不宣称防御超级用户 |
| 风险/回滚 | 迁移风险=最大项：0084（additive，可回滚）+ 0085（单事务）+ 双守卫 + legacy archive + 分诊台账 append-only + TEST 环境先行；分诊需要 Owner 逐行授权并执行（Backend 实现不得代 Owner 决定）；fork 路由退役需与 177/ai-pm-frontend 消费方协调节奏；write_epoch + PM-14 锁序需按交错矩阵证明无死锁（首锁串行化论证在案）；统一时间线登记表取号事务需按 BT-TL 并发矩阵验证 |
| 禁止 | 不改中央协议文件（§9 由控制会话随合并落）；不部署/不触生产库；不碰 PR #82 分支；不代 Owner 处置 PR #82；**不得在角色未分离/无可信 ODR 验证服务时启用分诊；不得由实现方自行决定 outcome、伪造 `decided_by`、外部 ODR 哈希/验证结论或决策时间——分诊仅由 Owner 按阶段 B runbook 经能力角色执行，触发即上报 Owner；不得将 legacy_inactive 作为新建/写入/指针目标；不得通过直接 SQL 或新建旁路函数绕过 `append_discussion_timeline_entry` 取号** |
| 交付报告 | DEV-PLAN-009 §7 结构（精确分支/commit/PR、验收矩阵映射、测试命令与结果、迁移演练证据：0084/分诊/0085 各阶段日志与后核验结果） |

**Owner 决策点（登记时需裁决）**：
1. **PR #82 处置**：GitHub 上 OPEN 的 stacked 分支 `feat/goal-chat-alpha-subject-adjustments`（head `8c22f543`，base `feat/goal-chat-alpha-s1-foundation`）经审计确认其头提交**已通过合并 `4dd73646` 完全进入 master**（内容=测试 A-F 补测 + CI 触发配置，零产品代码差异；`git merge-base 05cbe10f 8c22f543` = `8c22f543` 本身）——PR OPEN 状态为陈旧登记。建议=关闭并留档（contained-in-master），须 Owner 裁决；176 不涉该分支。
2. **alpha 数据处置与 inactive 分诊授权（DEV-决策-032 D32-1 已决；修订轮 6 同步）**：U-5 已裁决采纳 **Option A（旧 Alpha 数据映射保留）**，不再保留「清空重建」作为候选/验收选项。物理模型候选 §4 映射保留方案为唯一当前方案；迁移前必须盘点并形成**可恢复备份及恢复验证证据**；若库中存在旧 `inactive` 行——Owner 必须先裁决能力角色拆分与可信 ODR 验证服务载体（外部 Owner Decision Record 的受控仓路径、commit SHA、文件 SHA-256、Owner `core.principal.id`），随后在 TEST/升级环境按阶段 A（0084）→ 阶段 B runbook **逐行**决定 outcome（`abolished` 或 `legacy_inactive`）、由可信会话记录 `decided_by`/`decided_at`/`rationale` 并授权分诊批次（批次 tenant/purpose/target/authorized_by/authorization_ref 由 DB 从持久化 Owner 决策派生），然后才允许执行阶段 C（0085）；未分诊、快照冲突或授权撤销行 fail-closed 阻止 0085；批次关闭不使既有有效分诊失效，授权撤销使相关分诊失效；`legacy_inactive` 保持只读、不伪造 `abolished_at`。系统不推断 Owner 授权；Backend 实现 Task 只交付角色/服务/runbook/函数与演练证据，不代决定。
3. T-B 拆片为一次派发还是逐片派发（DEV-PLAN-009 并行/串行规则）。

## 2. DEV-TASK-177（建议号，修订轮 1 改）— Goal-chat React 前端实现【历史提案 — 已被 DEV-031/032 supersede；当前为 Vue 3 实现，见 DEV-TASK-177 正式任务契约】

> 以下表格保留当时的 React 拆分/测试责任原文作为历史记录；**不得作为 Vue 3 实现依赖、技术选型或测试能力证据**。当前方向：目标仓库 `Idevance/ai-pm-frontend`，Vue 3 唯一规划方向；UI V2.1 为 PR #70 候选（未合并、未获 Owner 接受）；测试基线须在开工时对 `ai-pm-frontend` main 重新审计。

| 项 | 内容 |
|---|---|
| 仓库（历史提案） | `Idevance/frontend`（React 唯一方向，OQ-04；已被 DEV-032 D32-3 supersede）；当前唯一规划前端仓库为 `Idevance/ai-pm-frontend`（Vue 3） |
| 基线（派发时核验） | `main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`（README-only）+ DEV-TASK-167 PR #7 状态；**开工前置：PR #7 已验收合并或 Owner 明确续作指示** |
| Goal | 按 [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md)（修订轮 3）实现 Goal-chat 工作区（双 Discussion 导航 + 固定三区 Context Panel + Subject 详情抽屉 + **统一时间线**/引用呈现/分支指针/废除/命名/执行轮询交互）；时间线消费不透明 `next_cursor`（绑定 GoalChat/Discussion/生效 kind；加载更多/刷新/并发新增/kind 过滤/`invalid_cursor` 回退首屏），排序与身份完全以服务端单 `sequence ASC` 为准，条目身份=`entry_kind+sequence`，引用字段 `sequence`；`legacy_inactive` 仅只读历史展示（AC-UI-221/222） |
| 权威输入 | UI V2.0 候选（修订轮 2：§5 统一时间线分页/过滤/刷新语义、§13 legacy_inactive、AC-UI-206/221/222）；HTTP 契约候选（被接受版：timeline 读面与游标 §3.1、`ReferenceView.sequence`、`invalid_cursor`/`invalid_limit`、`client_request_id` 幂等、命名无客户端确认标记）；DEV-TASK-165 被接受架构（状态归属/API client/错误边界）；OD-01…04（REST-first 条件轮询 2500ms、Bearer 会话延续、shell 基线、审计缺口边界）；追溯矩阵 FT 断言（AC-UI-201…222 修订版 + §7 FT-TL-01/FT-LI-01） |
| 文件/模块边界 | `src/pages/GoalChatPage.tsx` 及 `src/features/goal-chat/*`（新建）；API client 层（按 165 架构）；shell 侵入最小化（复用 AppShell/router/navigation，不改四区结构；可复用 DEV-TASK-175 Button 公共组件产物，若已合并）；**不发明** SSE/流式端点；不连后端未提供的能力（缺能力如实标注）；**不解析/构造游标，不在前端本地排序或自造序号** |
| 拆片建议 | T-F1 Discussion 导航 + 统一时间线（消息+引用混合序列、`next_cursor` 分页、加载更多/刷新/并发新增/kind 过滤/`invalid_cursor` 处理、幂等/重放/冲突呈现）；T-F2 Subject 树 + 详情抽屉（Overview/Domain Context/Outputs；legacy_inactive 只读展示）；T-F3 指针双控件 + 恢复 + 废除流程（六项确认 + 409 呈现）；T-F4 命名确认 + 引用呈现/创建（无移除入口，U-6）；T-F5 执行轮询与等待语义（OD-01=A）+ i18n + FT 套件（AC-UI-201…222） |
| 测试基线（历史 React 提案；已被 supersede） | 原 `npm test`（Vitest 5.1.2 + RTL，jsdom）/`npm run lint`（Biome）/`typecheck`/`build` 及 PR #7 既有 32 用例仅属 React 历史基线，不得作为 Vue 3 能力证据；Vue 3 须使用开工时对 `Idevance/ai-pm-frontend` main 重新核验的包管理/脚本/CI/测试工具链 |
| 验收标准 | ① AC-UI-201…222 FT 断言全覆盖绿（含 AC-UI-206 修订版：无移除暗示 + 来源状态徽标；**AC-UI-221 时间线分页/过滤/刷新/并发新增/重复游标稳定；AC-UI-222 legacy_inactive 只读**；FT-TL-01、FT-LI-01）；② 工程四门（lint/typecheck/test/build）绿；③ URL 方案满足 TB-015（discussion/subject 可寻址、刷新重建）；④ 对后端契约的消费与被接受版一致（集成联调随 176 合并进行，冲突以被接受契约为准返工）；⑤ 无对未合并分支能力的依赖声明残留；⑥ 不出现引用 `target_sequence` 字段或「引用失效/移除」暗示 |
| 风险/回滚 | PR #7 未合并为最大排期风险；165 架构修订未闭环则技术栈悬置（交互层不悬置）；abolished 历史只读与灰显细节需与 NIT-4 断言对齐；与 DEV-TASK-175（Button）合并顺序的协调（正交，非阻塞） |
| 禁止 | 不改 ai-pm 后端/迁移；不自建授权逻辑（后端权威）；不引入 V0.4 之外交互（无移除引用、无自动恢复/改选）；不把 Draft/候选描述为已接受 |
| 交付报告 | 同 DEV-PLAN-009 §7；附截图/录屏关键状态（首次讨论、切换、统一时间线引用呈现、分支选择、废除确认、命名确认） |

**Owner 决策点（登记时需裁决）**：177 与 176 的串/并行排期（推荐：176 先行 ≥T-B2 合并后 177 集成联调，交互开发可先行）；PR #7 验收时点；177 与 DEV-TASK-175（Button）的合并顺序。

## 3. 两条实现线的共同边界

- 均以**被接受的候选**为唯一实现依据；候选在验收前的任何修订由控制会话整合并记录版本。
- 均不修改 `Idevance/dev-ai-om` 的 docs/设计/、protocol/、任务/治理文件（整合由控制会话执行）。
- 均不做部署/生产操作；alpha 升级（含阶段 A 迁移 0084、Owner 分诊阶段 B、阶段 C 迁移 0085 执行）另立部署 Task 并单独授权（TB-012 管道）。
- **文档修订欠账（修订轮 1 R8 新增，独立于两条实现线）**：冲突矩阵 §5.2 登记的旧概念含留文档（决策登记册 V0.3、人机交互架构 V0.3、React 原生交互 V0.2、React 核心线框 V0.2、Figma 交付族、外部集成边界契约、软件团队定义、设计整合基线、总架构协调修订、接收契约等）需在 Owner 设计验收后由控制会话整合落位/另立文档修订任务；DEV-TASK-166（In Progress）需由其责任会话按被接受的 UI 候选重对齐。两条实现线不得以这些文档为依据（一律以被接受的本目录候选为准）。
- **旧 React 设计与实现文档（含 React 前端方向）按 DEV-决策-031 暂停并保留为历史/独立范围**；HCI-01 Goal-chat 后续 UI 设计与实现统一以 Vue 3 `Idevance/ai-pm-frontend` 为目标（DEV-032 D32-3）。不得将 React 任务的技术债、PR 状态、OD-01…04 或测试基线移植为 Vue 3 前置或能力证据。

## 4. 修订轮 4 拆分增量（B2-1 / B2-2 / B3-1；不改变建议编号 176/177）

- T-B0（能力角色前置）新增 `aipm_timeline_fn`：NOLOGIN/NOINHERIT/非特权专用函数执行角色；仅 `aipm_migrator` 在搬迁函数属主时可持有成员资格；**禁止**授予 `aipm_app`/分诊角色；部署必须验证 `pg_auth_members` 与角色属性（BT-CAP-04/06）。管理员/属主信任边界写入实现与测试说明，不以超级用户测试伪装普通角色隔离。
- T-B1（两阶段迁移）新增：0084 分诊函数 B2-1 行锁串行化（batch/decision SHARE vs FOR UPDATE）与 B2-2 归属二次验证（锁定后比较三元组、复核 tenant/purpose/target、状态、快照取自锁定行、失败要求回滚重开事务）；0085 S9 函数 owner=`aipm_timeline_fn`、移除 GUC 凭据、触发器 `current_user` 能力校验、`next_sequence` INSERT 初值 0/UPDATE 仅 +1、权限收敛与 A11。
- T-B2/T-B5（测试）新增 BT-TXN-01…05（真实双事务并发 + 回滚重试）、BT-TOCTOU-01…06（归属/状态/父级/快照发生但 updated_at 不变/锁定期间改写）、BT-CAP-01…06（能力隔离目录与权限断言）；既有 BT-TL-01…21 按 §7.6 重标注普通角色 vs 属主/管理员边界。
- 本增量仅更新 `result/DEV-TASK-174/**` 候选；不创建/激活 176/177。

## 5. 修订轮 5 拆分增量（B2-1 事务隔离 / B3-1 schema USAGE 权限闭环；不改变建议编号 176/177）

- **T-B0（部署能力角色前置）**：`aipm_timeline_fn` 必须由部署 bootstrap 确保对 `goal_chat` 与 `core` schema 具有 USAGE（由 0085 S9-5 显式 GRANT，不以 PUBLIC 授权替代）；部署后必须实际运行 0085 S12 A11 / §4 D-7 的 catalog/ACL 断言，任何 schema USAGE / 最小对象权限缺失或多余权限都必须 fail-closed。
- **T-B1（迁移与分诊服务实现）**：所有受控写入事务（`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage`）必须在 `BEGIN` 后第一条语句前以 `READ COMMITTED` 开启并在函数内首句断言隔离级别；可信服务连接池不得把默认隔离级别改为 REPEATABLE READ/SERIALIZABLE；撤销/关闭/批次/分诊入口对 `triage_transaction_isolation_unsupported` 一律 ROLLBACK 并以 READ COMMITTED 新事务重试（禁止原事务继续）。既有 B2-1 行锁重检、B2-2 归属二次验证与 B3-1 `aipm_timeline_fn` 能力隔离设计不变。
- **T-B2/T-B5（测试执行）**：在隔离测试 PostgreSQL 上执行新增可执行脚本 `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh` / `.sql`，覆盖 BT-ISO-01…08（READ COMMITTED 双向并发与批次关闭、REPEATABLE READ/SERIALIZABLE 拒绝、多分诊并发、回滚重试、撤销/关闭提交后 G-2 行为）与 BT-CAP-07…12（统一函数成功路径、app 直写/旧 GUC/SET ROLE 拒绝、缺 schema USAGE 断言检出、移除/恢复 `aipm_timeline_fn` 权限的负向与恢复测试）；同时重跑既有 BT-TXN/BT-CAP/BT-TL 回归。需要管理员/bootstrap 权限构造负向条件的用例必须标注管理员信任边界，不冒充普通角色隔离证据；当前状态全部「已定义、尚未执行」。
- 本增量仅更新 `result/DEV-TASK-174/**` 候选；不创建/激活 176/177。

## 6. 修订轮 6 附记（2026-12-27；DEV-决策-031/032 同步；不重写历史 React 提案）

- **U-5（DEV-032 D32-1）**：Option A 映射保留为唯一当前方案；迁移前盘点并形成可恢复备份及恢复验证证据；旧 `inactive` 逐行取得 Owner 授权分诊；legacy_inactive 只读、不伪造 abolished_at；批次关闭不使既有有效分诊失效，授权撤销使相关分诊失效；删除「清空重建仍为候选」表述。
- **U-6（DEV-032 D32-2）**：Alpha 不提供引用移除/撤销/删除能力；无相应 API、UI 入口或等价隐式清理；引用创建后持续保留且不改变来源对象/消息所有权；不新增引用删除状态或删除端点。
- **前端方向（DEV-032 D32-3）**：Vue 3 `Idevance/ai-pm-frontend` 为唯一规划前端；原 §0/§2 的 React Frontend 拆分、`Idevance/frontend` 基线、PR #7/DEV-TASK-165/167 依赖、OD-01…04、React 测试责任与 `npm`/RTL/Biome 基线均标记为**历史提案/superseded 历史背景**，不得作为 Vue 3 实现依赖或能力证据。当前 Vue 3 UI 候选 `UI-INTERACTION-SPEC-V2.1-CANDIDATE.md` 仅存在于 PR #70 分支，未合并、未获 Owner 接受，待项目控制会话复核；本轮仅提交修订建议与精确差异。
- **任务状态事实（只读引用，不修改登记）**：DEV-TASK-176 已由 Owner 于 `131bfa03` 接受 Backend baseline 并另行激活；DEV-TASK-177 正式登记为 Vue 3 实现，状态 Proposed / Not Authorized。本轮未创建/激活/变更任何 Task。
- **验证状态**：本轮未连接数据库、未执行任何 SQL/迁移/API/前端测试；全部 BT/CT/FT 断言保持「已定义、尚未执行」。
