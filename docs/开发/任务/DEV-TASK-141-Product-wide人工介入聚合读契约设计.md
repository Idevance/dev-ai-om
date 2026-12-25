# DEV-TASK-141 — Product-wide 人工介入聚合读契约设计

- Task ID: `DEV-TASK-141`
- Type: **SOURCE AUDIT + READ-CONTRACT DESIGN + DOCUMENTATION**
- Status: **Implemented（后端交付并独立验证 PASS：master `f94c6227` / PR #85 / DEV-REVIEW-147 29/29 独立复跑全过；待 Owner 验收。设计确认 D23-1 生效，delta 核验 PASS 已吸纳）**
- Owner authorization: [DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4（设计任务）；[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-2（Owner 2026-12-25「授权」——后端实现授权生效）
- Last Updated: `2026-12-25`
- Governance repository: `Idevance/dev-ai-om`
- Backend/API repository: `Idevance/ai-pm`（只读审计）
- Frontend repository: `Idevance/ai-pm-frontend`（只读审计）
- Parent design: [DEV-TASK-139 设计基线 V0.2（已验收）](../../设计/Product-centric前端信息架构-设计候选-V0.2.md)（Owner 验收依据 [DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-1）

## 1. Objective

设计 Harness Inbox 的**跨 Project 聚合读面契约**（Product-wide Human Attention），弥合 DEV-TASK-139 已登记的唯一硬缺口：现读面全部按 Project 收口（`GET /v1/pm/projects/{project_id}/waiting`、`/v1/pm/projects/{project_id}/delivery` 等），没有"我需要处理什么"的租户/Product 级聚合端点。回复动作复用既有 `POST /v1/pm/interactions/{interaction_id}/responses`（零改造），本任务只设计**聚合读**契约。

## 2. Scope

1. **可见性枚举谓词设计**：聚合队列的数据集 = 用户可见 Project 的并集。现行授权仅 IV-ACCESS-001（Product membership + 有效关联 = 充分，禁止额外 Project ACL）；Team 全域基线 V1.2 为目标态设计输入（非现行授权来源）；直接 Project 授权为现行第三来源。谓词设计须区分现行授权实现口径与目标态，并给出演进路径。
2. **聚合读端点候选契约**：队列对象模型（Interaction / waiting / approval 等需要人处理的事项类型及来源表）、分页/排序（deadline 升序优先）、payload 字段（Task/Project 出处标识、reason 四分类、deadline_at、状态）、幂等与一致性口径；明确与现有 `delivery.task_interaction` / waiting 投影的派生关系（不新建第二权威）。
3. **回复上下文复用**：从聚合卡片发起回复仍走既有 REST；设计确认该路径在各可见性来源下的授权闭合（跨 Project 卡片直接回复的可见性门语义）。
4. **deadline/超时事实契约**：120s 默认超时（`AI_PM_HUMAN_INTERVENTION_TIMEOUT_SECS`，持久化后不重算不顺延；sweep 在 ai-pm worker）、超时/重试链状态如何进入聚合 payload，支撑"deadline 一级元素"的设计约束。
5. **范围与筛选维度**：租户级 vs Product 级聚合的取舍（或两读面分层）；Project 维度作为筛选器的线协议表达。

## 3. Non-goals

- 不实现任何后端/前端代码；不改 API、DDL、权限、CUT 或协议。
- 不改 Interaction 链写入路径（`pm_report_interaction` / 回复 REST / 命令通道全部不动）。
- 不设计 Execution / Resources / Goal-chat 区域（已由 DEV-TASK-139 基线覆盖其 IA 职责）。
- 不裁决 Product Task 规范集合（§9-④，待 DEV-TASK-140）。

## 4. Required source audit（开工钉 commit）

1. `Idevance/ai-pm`：`delivery.task_interaction` / `task_waiting` / waiting 队列投影与 `execution_read.rs` HumanAttentionQueue 现状（精确 blob）；现有 per-project 端点谓词；`core.project.team_id` 等可用于可见性枚举的字段现状。
2. `Idevance/ai-pm-frontend`：现 Inbox/waiting UI 入口与数据获取路径（精确 blob）。
3. `Idevance/dev-ai-om`：IV-ACCESS-001、Team 全域基线 V1.2、DEV-TASK-139 基线 V0.2（§6/§13）、DEV-TASK-140 当前状态（只影响 §9-④ 引用，用钉时+委托表述）。

每项结论标注：已实现且有证据 / 已定义未实现 / 仅设计候选 / 不支持或未知；引用精确 blob，mock 不作能力证据。

## 5. Acceptance criteria

- AC-01：可见性枚举谓词区分现行授权（IV-ACCESS-001 + 直接 Project 授权）与目标态（Team 基线），无额外 Project ACL。
- AC-02：聚合读端点候选契约含对象模型、分页/排序、payload、幂等、一致性，且不新建第二权威（全部派生自现有表）。
- AC-03：回复路径复用论证成立（既有 REST + 可见性门语义闭合）。
- AC-04：deadline/超时/重试事实进入 payload 的契约明确。
- AC-05：所有现状结论有精确 blob 证据；缺口显式登记。
- AC-06：候选经独立评审 + Owner 确认后方可作为实现授权输入。

## 6. Authorization and gates

- **Authorized**：只读跨仓库审计；在 dev-ai-om 创建本任务设计候选、评审请求与结果归档。
- **Not authorized**：任何实现仓库写操作；API/DDL/协议修订；实现派发；merge/release/deploy。

## 7. Status log

- 2026-12-25: 任务创建，依据 DEV-决策-020 D20-4（Owner「go」）；Ready · Authorized（design only）。Actor：控制会话。
- 2026-12-25: 设计候选 [V0.1](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.1.md) 交付（blob `26044f22205a985b6921a35a1c13455dff0c834f`，提交 `2934b431`；Actor：设计执行会话）。范围：§1 现状核验（per-project 读面/三腿队列投影/`require_project_visible` 谓词原语/回复端点门/deadline 事实，全部 blob 钉 ai-pm `origin/master@277ff0b1` 与 ai-pm-frontend `origin/main@9ce399b0`）、§2 可见性枚举谓词（现行授权 IV-ACCESS-001 ∪ 直接授权 vs 实现谓词 vs Team 基线 V1.2 目标态三层区分；无额外 Project ACL）、§3 聚合读端点候选契约（`GET /v1/pm/products/{product_id}/human-attention` 首选；对象模型三 item_type 全派生自四张源表；键集分页 deadline 升序 NULLS LAST）、§4 回复复用构造性闭合论证、§5 deadline/超时/重试 payload 事实契约、§6 缺口登记 GAP-1…6、§7 开放决策 OD-1…6、§8 评审要求。**重大现状发现（登记于候选 §1.4）**：TEAM-COLLAB Greenfield（`core.project.team_id NOT NULL`、TrustedHuman owning-Team 可见性）已于 2026-12-13 经 PR #55（提交 `44bd2be6`）合入 ai-pm master——Team 全域基线 V1.2 §7/§10 的「无 team_id / 分支未合并」实现状态陈述相对 master 已陈旧（授权语义标注不变）；IV-ACCESS-001 的 Product 成员方向尚未落为谓词分支（候选 GAP-2 + OD-3）。状态：候选 DRAFT，待独立评审 + Owner 确认（AC-06）；实现未授权。
- 2026-12-25: 独立评审 [DEV-REVIEW-145](../评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) 完成，verdict **PASS WITH CONDITIONS**（0 BLOCKER / 0 MAJOR / 2 MINOR / 3 NOTE；Actor：独立评审会话，与候选作者/前序评审会话无关）。要点：候选 §源基线全部 18 后端 + 4 前端 blob 在 ai-pm `origin/master@277ff0b1` / ai-pm-frontend `origin/main@9ce399b0` 精确复核一致；§1.4 重大现状发现（TEAM-COLLAB Greenfield 经 PR #55 / 提交 `44bd2be6`，2026-12-13 合入 master）**独立证实为真**，其对 D20-4 与 V0.2 §13.3-3 注记的影响分级为陈述性陈旧、无设计性错误传播，候选「授权标注不变」边界处理核验恰当；§4 回复闭合论证主体成立但普适命题须收窄——**MINOR-1**：needs_approval 交互卡片受应用服务检查③治理级回复门（interaction.rs blob `baec9949` L1015-1026，Lead/Approver 403）与检查⑤清扫间隙瞬态 Conflict，属继承行为不改零改造结论，V0.2 须披露并收窄命题；**MINOR-2**（移交，不阻塞候选）：Team 全域基线 V1.2 §3.1/§7/§8/§10 与已验收基线 V0.2 §13.3-3 注记的实现状态句陈旧，宜由 Owner/文档维护者下次触碰时订正；NOTE-1 clamp 数值归属、NOTE-2 键集游标 NULL 编码、NOTE-3 TrustedHuman/kind 理论分化点。OD-1…6 维持开放未代决；GAP-1…6 登记如实；实现授权无泄漏核验通过。状态：候选 DRAFT，V0.2 按 §8 修订条件整改后定向复验，Owner 确认前置不变（AC-06）；实现未授权。
- 2026-12-25: **V0.2 条件整改版** [候选 V0.2](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.2.md) 交付（blob `21fb756fadd2788c71a41b93ea7b9c81a57987e1`，提交 `3c29ab02`；Actor：V0.2 整改执行会话；整改对象 V0.1 blob `26044f22` 原文未动）。内容：**MINOR-1（唯一强制整改条件）**按 DEV-REVIEW-145 §4/§8-1 落实——§0/§4「卡片可见 ⇒ 回复授权必然通过其门链」普适命题（按字面为假）收窄为「可见性门（`require_project_visible`）与人工决策通道门（`require_human_decision_context`）按构造必然通过」，如实披露两条**继承性拒绝路径**（① 检查③治理级回复门：needs_approval 非 Project Lead/已授权 Approver 一律 403，`crates/pm-application/src/interaction.rs` blob `baec9949` L1015-1026；② 检查⑤清扫间隙瞬态 Conflict），标注两者均为现行 per-project 面继承行为、「零改造复用既有 REST」结论不变；登记 Inbox UI 呈现含义（呈现设计留前端任务，不属本契约）；NOTE-2 游标 NULL 编码为实现期定义项声明（§3.4）；NOTE-1 clamp 数值归属澄清（§3.2）；NOTE-3 TrustedHuman/kind 分化点并入门链表述（§4-3）；§0 变更摘要逐条对应评审条目；头部状态行注明「V0.1 评审条件整改版；待定向复核与 Owner 确认（OD-1…6）；不构成实现授权」。**零新增字段/端点/授权分支**。MINOR-2 移交项同日落地为三处带日期增注（提交 `423b57ef`，只加不改）：DEV-决策-020 文末「增注（2026-12-25，事实底座更新）」（六项裁决内容不变，谓词设计以复用现行 `project_visibility_predicate` 实际实现为准）、IA 基线 V0.2 §13.3-3 增注（「Team-scoped Project 可见性未实现」陈述性陈旧已确认，约束本体不变）、Team 全域基线 V1.2 §7 实现状态增注（§3.1/§7/§8/§10 陈旧句披露，目标架构基线定位不变）。状态：候选 V0.2 DRAFT，待定向复核（按 DEV-REVIEW-145 §9，定向复验即可，无需整轮重审）+ Owner 确认（OD-1…6，AC-06）；实现未授权。
- 2026-12-25: **V0.2 定向复核 PASS**——[DEV-REVIEW-145](../评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) 追加 §10「定向复核（V0.2）——PASS」（提交 `bc4d55fe`；Actor：V0.2 定向复核会话，fresh session）：MINOR-1 收窄保真 CLOSED（命题收窄/两条拒绝路径 blob `baec9949` L1015-1026·L1059-1064 行号实证/零改造结论保留/diff 44+/15- 全落整改范围零新增字段端点授权分支/R-ACP-10 边界如实）、MINOR-2 三处增注 CLOSED（`423b57ef` 只加不改，引用独立重证）、杂散文件事故 CLOSED（`9a79cfe7`/`0462d3ca`）、状态一致 CLOSED（blob `21fb756f` 三方 pin 与 hash-object 相符）；§10.5 结论：候选 V0.2 可呈 Owner 裁决 OD-1…6。
- 2026-12-25: **六项 OD 全部裁决完毕**——[DEV-决策-021](../决策/DEV-决策-021-DEV-TASK-141聚合读契约OD裁决-2026-12-25.md)（Owner 2026-12-25 会话裁决）：**D21-1** OD-1 租户级读面**立项**（否决候选「本期不交付」建议；纳入契约设计范围，实现交付排期随实现授权任务确定）、**D21-2** OD-2 分页 UI 组件口径（优先复用 `src/components/ui/pagination`，reka-ui ^2.11.0 已在依赖、仓内即已满足；API 键集游标推荐案维持）；[DEV-决策-022](../决策/DEV-决策-022-DEV-TASK-141聚合读契约OD裁决二-2026-12-25.md)（Owner「go」按候选推荐项确认）：**D22-1** OD-3 谓词支与聚合端点同任务落地、**D22-2** OD-4 design approval 入队、**D22-3** OD-5 服务端只给 `backed_by_interaction_id` 链接字段不做语义去重、**D22-4** OD-6 端点命名 `human-attention`。两记录均不构成实现授权。
- 2026-12-25: **V0.3 裁决并入版** [候选 V0.3](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.3.md) 交付（blob `12ad69cf9910834825c5181e8a589791ccce8ef8`，提交 `5d94ad20`；Actor：V0.3 更新执行会话；底稿 = V0.2 blob `21fb756f` 原文不动；**非新条件整改**——前置 = V0.2 定向复核 PASS，其结论被本版显式继承；落笔前 ls-remote 复核两实现仓库远端默认分支 ref 未变 ai-pm master `277ff0b1` / frontend main `9ce399b0`，上表钉值未复检未改动）。内容：并入 [DEV-决策-021](../决策/DEV-决策-021-DEV-TASK-141聚合读契约OD裁决-2026-12-25.md)（**D21-1** → §3.5 由分层取舍建议扩写为租户级端点正式设计节：`GET /v1/pm/human-attention`，数据集 = `Visible(caller)` 全集（无 Product Links 边界）、同一 `project_visibility_predicate` 判定点逐字复用（DEV-REVIEW-145 §5-2 已独立核验复用可行）、同四表投影零新状态、同键集分页三元组 + 游标 NULL 编码实现期定义项、payload 与 Product 级一致并新增 Product 归属派生字段（`product_id`/`product_name`，`core.product` + 既有 Product–Project association 派生、非新状态）、回复路径同 REST 零改造、与 Product 级授权面差异如实列载（§3.5.7）、交付排期随实现授权任务确定（§3.5.8）；**D21-2** → §3.4 前端分页组件口径注记，前端实现约束非 API 契约变更）与 [DEV-决策-022](../决策/DEV-决策-022-DEV-TASK-141聚合读契约OD裁决二-2026-12-25.md)（**D22-1** → §2.4 OD-3 段注记同任务落地；**D22-2**/D22-3 → §3.1 规则 1/2 注记；**D22-4** → §3.2 命名标注 `human-attention` 已确认）；§3.2 OD-1 可选段加 D21-1 立项注记（V0.2 原表述保留为历史）；§7 原 OD 表保留为历史 + 表后裁决标注块（OD-1→D21-1、OD-2→D21-2、OD-3→D22-1、OD-4→D22-2、OD-5→D22-3、OD-6→D22-4，六项全部裁决完毕、无遗留开放决策）；§8 增第 8 项（V0.2 定向复核 PASS 登记；租户节继承已验证机制清单：同谓词复用/同四表投影/同 REST 回复/同分页；delta = 数据集边界、Product 归属派生字段、授权面差异，标注为「实现授权前的定向核验范围」）；§0 变更摘要逐条对应 D21-1/D21-2/D22-1…4。**零新增状态存储/授权分支/回复端点**（Product 归属字段为纯派生展示字段）。状态：候选 V0.3 DRAFT，待 Owner 整体确认（AC-06）+ 租户节 delta 定向核验（§8-8）；实现未授权。
- 2026-12-25: Owner「授权」——[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md)：V0.3（blob `12ad69cf`）确认为契约权威基线（D23-1，delta 核验在途须吸纳）+ 后端实现授权（D23-2：Product 级 + 租户级 human-attention + GAP-2 谓词支同任务）+ 前端阶段 2 授权预告（D23-4，后端合入后派发）；部署不含。Actor：控制会话。
- 2026-12-25: **后端实现交付**（授权 = [DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) **D23-2**；Actor：后端实现会话；仓库 `Idevance/ai-pm`，PR [#85](https://github.com/Idevance/ai-pm/pull/85)，分支 `feat/human-attention-aggregation`（基线 `origin/master 277ff0b1`），实现提交 = merge commit `f94c6227c4b33c1b2c1e37a7a49d2ddc9eca1b02`（本地 fast-forward 合入 master 并 SSH push，CI Tiered run `51715297393` 全绿 9 job 含 4 shard 全量测试 + PA-07 run `51715297268` success 后执行）。范围：① **GAP-2 谓词扩展**——`crates/pm-application/src/authz.rs` `project_visibility_predicate`（L73-120）TrustedHuman 支扩为 owning-Team ∪（Product 有效成员 × 有效关联 `withdrawn_at IS NULL`）并集（整体括号防 OR 优先级绕过外层租户/软删约束；未关联不授权、撤回即失权、显式通道不继承、非人类主体 fail-closed；谓词支内 `kind='human' AND is_active` 查库核验与现行支同款，契约 §2.4 目标 SQL 未明示、实现按 TrustedHuman 通道语义对齐并披露）；② **Product 级端点** `GET /v1/pm/products/{product_id}/human-attention` 与 ③ **租户级端点** `GET /v1/pm/human-attention`（`apps/pm-api/src/human_attention.rs` 路由 L38-47 + `crates/pm-application/src/human_attention.rs` 共用扫描 L331-560）：三类事项四源表纯派生投影（零新表/零迁移/零新状态）、数据集 = Links(P)∩Visible / Visible 全集（同一谓词判定点逐字内嵌）、payload 按 V0.3 §3.3（信封 + 分型扩展 + design approval `task_id=null`）、键集分页 deadline ASC NULLS LAST + `total/truncated/generated_at/project_count`；**实现期定义项**（契约 NOTE-2/§3.5.5 授权定义，代码注释披露）：游标 NULL 编码 = URL-safe base64(JSON `{"d","c","i"}`) + SQL 键集谓词显式「NULL=最大值」（不用 PG 行构造器——含 NULL 结果 unknown，无法表达 NULLS LAST 定位）、租户级多关联归属 = `(product.name, product.id)` 字典序首条单值、waiting 行 `status` 恒 `'active'`（源表无 status 列）、**Product 锚口径** = owning-Team 人类成员 ∪ Product 成员（IV-ACCESS-001 直接推论，防「锚 404 而谓词可见」破窗，已披露）；④ **已知拒绝路径披露**（V0.3 §4）：needs_approval 治理级回复门（Lead/Approver 403）与清扫间隙瞬态 Conflict 如实写入模块文档，读面不做权限过滤字段。测试：`pm-application` 谓词/扫描 **20 例全绿**（三授权来源各自/组合/未关联排除/撤回失权/显式通道隔离/非人类 fail-closed/投影字段/NULL 游标续页/过滤/幂等读，`crates/pm-application/tests/human_attention.rs`）+ `pm-api` 端点契约 **9 例全绿**（三类来源聚合/跨 Product 隔离/未关联排除/租户级信封/Product-only 成员/分页翻页 NULL 尾段/过滤与 400/通道-租户-越界 404/幂等读，`apps/pm-api/tests/human_attention.rs`；本地测试库 aipm-dev-postgres 127.0.0.1:16433，`--test-threads 2`）；四包回归 `--skip q10` 1441 通过 / 4 失败（`org_model_phase1` ×2、`team_device_credential` c4_4、`team_device_credential_migration` s1——四例均已在基线 `origin/master 277ff0b1` worktree 独立复核为**既存失败**（0063 复合外键无 CASCADE 与测试期望建案），与本变更无关，本变更不触碰写入链/DDL/既有端点）；fmt（CI 同款配置仅改动文件）+ clippy（变更文件零新增告警）。零新回复端点/零新授权分支；dev-ai-om 本提交仅动本任务文档。
- 2026-12-25: 后端交付（master `f94c6227`，PR #85，CI Tiered+PA-07 全绿，29/29 新测试）+ [DEV-REVIEW-147](../评审/DEV-REVIEW-147-后端聚合端点实现-独立验证报告-2026-12-25.md) 独立验证 **PASS**（0B/0M/0m/6N）：亲跑 29/29、基线 4 失败独立重证、16 项契约落点全过、5 项偏离全过（OR 括号=必要正确性修复）、越界零 DDL/写入链零 diff。V0.3 §2.4 as-built 增注随迁（谓词收紧口径，D23-1 确认效力不变）。待 Owner 验收。Actor：控制会话登记。
