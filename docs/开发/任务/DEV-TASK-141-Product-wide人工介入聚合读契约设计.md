# DEV-TASK-141 — Product-wide 人工介入聚合读契约设计

- Task ID: `DEV-TASK-141`
- Type: **SOURCE AUDIT + READ-CONTRACT DESIGN + DOCUMENTATION**
- Status: **Ready · Authorized（仅设计与文档；前端/后端实现未授权）**
- Owner authorization: [DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4（Owner 2026-12-25「go」）——批准 Product-wide 人工介入聚合读面**设计任务**；实现另行授权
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
