# DEV-TASK-139 — Product-centric 前端信息架构与人机协作入口设计

- Task ID: `DEV-TASK-139`
- Goal: `DEV-GOAL-001`
- Type: **SOURCE AUDIT + ANALYSIS + PRODUCT DESIGN + INFORMATION ARCHITECTURE + DOCUMENTATION**
- Status: **Completed（设计交付、独立评审、条件整改、定向复核、Owner 验收全闭环；实现仍未授权）**
- Authorization: **Authorized（仅设计与文档；前端/后端实现未授权）**
- Owner authorization: Owner 2026-12-24「go」——推进 Product-centric 前端方向，先形成设计，不直接修改现有实现；Owner 2026-12-25「go」——[DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)：V0.2 验收为设计基线（D20-1）+ §9 ②③按推荐项确认（D20-2/D20-3）+ ①落地 DEV-TASK-141（D20-4）；④维持开放（D20-5）
- Governance repository: `Idevance/dev-ai-om`
- Frontend repository: `Idevance/ai-pm-frontend`
- Backend/API repository: `Idevance/ai-pm`
- Related design: HCI-01 Goal-chat 1.0 Alpha；IV-ACCESS-001；DEV-TASK-122（KB/PC/ProjC 读取契约）；DEV-TASK-126（Goal-chat Product 授权一致性）；DEV-TASK-138（Runner Harness 盘点/引导）
- Last Updated: `2026-12-24`
- Governance issue: [dev-ai-om#50](https://github.com/Idevance/dev-ai-om/issues/50)
- Design candidate: [Product-centric 前端信息架构设计候选 V0.2](../../设计/Product-centric前端信息架构-设计候选-V0.2.md)（当前；DRAFT — V0.1 评审条件整改版；[V0.1](../../设计/Product-centric前端信息架构-设计候选-V0.1.md) 保留为历史）
- Independent review: [DEV-REVIEW-144](../评审/DEV-REVIEW-144-Product-centric前端信息架构设计-评审-请求.md)（**Completed 2026-12-24 — PASS WITH CONDITIONS**；报告：[独立评审报告](../评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)，0 BLOCKER / 0 MAJOR / 4 MINOR / 4 NOTE；V0.2 条件整改已交付；V0.2 定向复核 MINOR-2/3 闭环、MINOR-1 单句已按复核修法落地（见 DEV-REVIEW-144 报告定向复核节）；Owner 开放决策确认仍待完成。原编号 DEV-REVIEW-139 与 DEV-TASK-136 PC 服务实现评审撞号，2026-12-24 控制会话改号为 DEV-REVIEW-144，处置记录见评审请求）
- Result index: [result/DEV-TASK-139](../../../result/DEV-TASK-139/README.md)
- Execution Links: [source branch](https://github.com/Idevance/dev-ai-om/tree/docs/dev-task-139-product-centric-frontend-ia) (working history retained); documentation is published directly to `main`; accidental PR #51 was closed unmerged per Owner authorization; [issue #50](https://github.com/Idevance/dev-ai-om/issues/50)

## 1. Objective

设计 AI-PM 前端从 **Project-centric** 向 **Product-centric** 的信息架构调整，使 Product 成为用户组织工作和观察执行状态的主要入口。

本任务只定义用户可见的信息架构、核心页面职责、导航/上下文关系、跨领域交互和能力缺口；不直接实现页面，不修改 API、数据库、权限、CUT 或其他领域协议。Owner 已确认 WorkPackage 属于 Product 且允许跨 Project Tasks；WorkPackage 的领域/持久化兼容修订另由 DEV-TASK-140 负责。

设计必须围绕四个主要人机协作区域：

1. **Goal-chat**：人和 LLM 围绕 Product 目标、需求、讨论与决策协作。
2. **Harness Inbox**：呈现执行过程中需要人介入的 Harness 反馈、阻塞和待处理事项。
3. **Execution**：从 Product 视角查看该 Product 下全部 Task 的执行情况，跨 Project 汇总。
4. **Resources**：让人查看 Product 当前拥有/可访问的 KB、PC、ProjC 资源及其基本状态。

## 2. Design principles and authoritative boundaries

### 2.1 Product-centric, not Project deletion

- Product 是主要工作入口和默认信息组织上下文。
- Project 保留为 Product 下可选的组织/过滤/分组维度，不再要求用户先进入 Project 才能查看整个 Product 的执行情况。
- 不在本任务中预设每个 Task 必须隶属于 Project，也不预设 Task 可直接归属 Product；必须先核对现有领域模型、API 和协议，明确已支持事实与待决事项。
- Project 列表、Project 详情和 Project-scoped 访问继续保留；不得把 Product UI 简化为改名后的 Project UI。

### 2.2 Product and Project authorization

- 严格遵循 Owner 已批准的 IV-ACCESS-001 与 dev-ai-om AGENTS.md §1.5。
- Product 成员在 Product 上下文中访问目标 Project，必须验证有效 Product membership 与目标 Project 和 Product 的有效关联；两者成立即授权。
- 不得在 Product 上下文中额外要求独立 Project membership / Project ACL。
- Product membership 不授权未关联该 Product 的 Project。
- 非 Product 上下文的 Project-scoped 访问继续遵循其自身授权契约。
- 前端菜单/路由可见性不是授权；服务端仍是授权权威。不得由前端自行推导或放宽权限。

### 2.3 Goal-chat boundary

- Goal-chat 保持 HCI-01 既有独立领域模型和 1.0 Alpha 设计/验收标准；本任务只设计其在 Product-centric 导航中的入口、默认 OwnerScope 上下文和跨页面回流。
- Goal-chat 可有 Product 或 Project OwnerScope；用户进入 Product 后启动的 Goal-chat 应明确绑定 Product OwnerScope，不能因当前选中某 Project 而静默变成 Project OwnerScope。
- Goal-chat 独立建模，不复用旧 AI-PM Conversation 业务实现。
- Goal-chat 不创建/管理/确认 CUT，不管理正式 Task 生命周期。完成后只有用户明确选择并确认交接，才向 AI-PM Candidate Intake 提交候选材料；AI-PM 仍是 Receipt、CUT 和正式 Task 生命周期权威。
- 不修改 Goal-chat 生命周期、Subject、Output、交接、授权协议或 API wire contract。

### 2.4 Harness boundary

- Harness Inbox 是面向人的反馈与介入工作入口，不是 Harness 安装/检测页面，也不是第二套 Task/Job 系统。
- 区分执行反馈、需要人决策/补充信息/确认的事项、一般运行状态和可自动恢复事件。
- DEV-TASK-138 的 Runner Harness 盘点、MCP 注册检测和安装引导属于机器准备/运维能力，不等同于任务执行期间的人工介入反馈。
- 必须审计现有 Harness、Runner、AI-PM 执行事件和通知能力；没有后端事件/状态/操作契约支撑的 UI 能力应标记为设计缺口，不得伪造可操作状态。
- 人工处理后的反馈应能关联原始执行上下文，并在后端契约允许时回到原执行流程；不得假定前端可以直接恢复/重试执行。

### 2.5 Execution and Task authority

- Execution 页面按 Product 汇总该 Product 下可见的全部正式 Task，允许按 Project 分组/过滤；同时展示不属于任何 Project 的 Task（仅当权威模型确实支持此类 Task）。
- 明确区分 Task 生命周期状态、Harness/Runner 执行状态、人工介入状态和交付/验收状态，不得压成一个含糊状态。
- 任务依赖、重试、取消、恢复、批准等操作只呈现后端已有契约明确支持的能力。
- 不创建第二套 Task、Execution 或 Job 权威模型；以 AI-PM 现有权威对象及协议为准。

### 2.6 Resources boundary

- Resources 首先是 Product 资源清单/可见性入口，不预设为完整资源编辑器或知识管理系统。
- KB、PC、ProjC 分别遵循其权威服务与读取契约；不可用、尚未实现、无权限和空集合必须区分。
- DEV-TASK-122 的 KB/PC/ProjC 读取契约设计状态、DEV-TASK-127 的 PC catalog library、DEV-TASK-136 的 PC service 实现状态、DEV-TASK-131/137 的 ProjC 设计/实现状态，均须按精确当前 HEAD 重新核实，不能把 catalog、service、provider contract 和可读取资源列表混为一谈。
- 展示资源摘要、类型、来源/归属、可用状态和必要关联；完整详情/写入/治理动作超出本任务范围，除非现有契约明确支持且仅作为导航链接说明。

## 3. Required source audit

开工时钉住精确 commit/ref，并核对：

1. `Idevance/ai-pm-frontend`：当前导航树、Product 列表/详情、Project switcher、Project 页面、Task/Execution 页面、Goal-chat 页面、通知/审核中心、资源相关页面、路由守卫和 stores。
2. `Idevance/ai-pm`：Product / Project association、Task 查询、执行状态、Harness/Runner 反馈、通知、Goal-chat、Candidate Intake、CUT 的当前 API 和服务端权威边界。
3. `Idevance/dev-ai-om`：HCI-01、IV-ACCESS-001、IVP 协议目录、DEV-TASK-122/126/128/131/136/137/138 当前状态，以及 DEV-DECISION-003 / DEV-PLAN-002 / DEV-PLAN-006 / DEV-TASK-075 的 WorkPackage 归属与实现基线（由 DEV-TASK-140 做专项修订设计）。
4. `Idevance/congition`：KB/PC/ProjC 服务实际可读能力和当前契约；只读审计，不修改服务实现。
5. Figma：既有应用壳与 Product 相关页面。只检查与本任务直接相关的画板；不覆盖 Goal-chat 当前已交付设计，不修改现有画板。

每个能力结论必须标注为：**已实现且有证据 / 已定义但未实现 / 仅设计候选 / 不支持或未知**。引用精确 API、协议版本、文件路径和 commit；不得以导航占位页或 mock fixture 证明后端能力已实现。

## 4. Deliverables

1. **Product-centric IA design**：全局导航、Product 选择/上下文、Product 内导航、Project 作为组织维度的呈现方式。
2. **Four-area interaction design**：Goal-chat、Harness Inbox、Execution、Resources 的页面职责、主要信息、关键状态和用户操作。
3. **Product / WorkPackage / Project / Task relationship decision matrix**：列出现有 Product–Project、Product–Task、WorkPackage–Task 关系和规范目标；准确区分已实现事实与 Owner 已确认但尚未实现的 Product-owned WorkPackage 边界，并关联 DEV-TASK-140。
4. **Cross-area flow**：从 Goal-chat 讨论到候选交接、Task 执行、Harness 人工介入、Execution 状态回看、Resources 引用的端到端流程；只画出现有契约支持的链路，缺口显式标注。
5. **Capability and contract gap register**：前端所需能力与现有 API/协议逐项对照，注明责任仓库、依赖任务和建议后续任务，不自行扩大实现范围。
6. **Migration strategy**：Project-centric 现有入口如何逐步迁移到 Product-centric，哪些页面保留、下沉、汇总或仅作为深链，不破坏现有 Project 工作流。
7. **Acceptance criteria and Figma handoff**：可观察验收场景、必要页面/状态清单和 Figma 补充设计边界。

## 5. Non-goals

- 不修改 `ai-pm-frontend`、`ai-pm`、`congition` 的源码、测试、API、数据库或配置。
- 不实现 Product 首页、Harness Inbox、Product-wide Execution 或 Resources 页面。
- 不变更 IV-ACCESS-001、Goal-chat OwnerScope、CUT、Task、Harness/Runner、KB/PC/ProjC 的权威模型或协议；WorkPackage Product ownership 的持久化/API 设计由 DEV-TASK-140 单独处理。
- 不把 Harness 安装/检测/注册页面并入 Harness Inbox。
- 不重新设计 Goal-chat 1.0 Alpha，也不覆盖既有 Figma Goal-chat 画板。
- 不把尚未实现的 KB/PC/ProjC provider read APIs 描述为已可用。
- 不授权发布、部署、合并任何实现 PR。

## 6. Acceptance criteria

- AC-01：Product 被定义为主要工作入口；Project 不再是查看 Product 全局执行情况的前置条件。
- AC-02：四个主要区域的职责、边界、信息内容和主要交互均明确。
- AC-03：Goal-chat 保持独立领域模型、OwnerScope 和 CUT/Task 权威边界。
- AC-04：Harness Inbox 与 Harness 安装/检测/运维能力明确区分。
- AC-05：Execution 汇总范围、状态维度和可执行操作均由权威 Task/Execution 契约支撑。
- AC-06：Product–Project 授权严格符合 IV-ACCESS-001；UI 不被误认为安全边界。
- AC-07：KB/PC/ProjC 的展示能力不超出现有服务与读取契约；不可用/未实现/无权限/空数据可区分。
- AC-08：Task 是否可直接归属 Product、跨 Project 列表能力等未决事项均有源码/契约证据，不凭 UX 偏好推断领域事实。
- AC-09：迁移策略保留现有 Project 入口和深链，不引入无关页面重构。
- AC-10：所有实现状态结论有精确 commit/API/协议证据；mock/占位页不作为运行能力证据。
- AC-11：独立设计评审完成，BLOCKER/MAJOR 闭环；Owner 对开放决策作出确认后设计基线方可接受。

## 7. Authorization and gates

- **Authorized**：只读跨仓库源码/契约/协议/Figma 审计；在 `Idevance/dev-ai-om` 创建本任务设计候选、验收标准、评审请求和结果归档；为设计评审创建必要的治理 issue。
- **Not authorized**：任何实现仓库写操作；Figma 现有文件写操作；API/wire/DDL/协议修订；实现任务派发；merge/release/deployment。
- 本任务的交付是设计候选，不等于 Owner 接受的最终设计，也不构成实现授权。
- 若发现现有契约无法支持四区域中的关键能力，应记录缺口并提出独立任务建议，不在本任务内修补。

## 8. Status log

- 2026-12-24: Owner「go」授权启动 Product-centric 前端方向的设计推进；创建任务与只读审计窗口。Ready · Authorized（design/documentation only）。Actor：控制会话。
- 2026-12-24: **Ready → In Review**——完成首轮前端/后端源码与协议只读核验，交付 Product-centric IA 设计候选 V0.1、DEV-REVIEW-139 请求和 result 索引；独立评审与其余开放决策仍待完成。Actor：控制会话。
- 2026-12-24: Owner 明确确认 WorkPackage belongs to Product 且可跨 Project 组织 Tasks；发现 DEV-PLAN-002 V1.1 / DEV-TASK-075 为历史 Project-scoped 物理实现。建立 DEV-TASK-140 专项领域/持久化兼容设计；DEV-TASK-139 候选已更新为遵循该原则，未改实现/API/DDL。
- 2026-12-24: Owner 会话方向输入登记于[设计候选 §13](../../设计/Product-centric前端信息架构-设计候选-V0.1.md)——①用户不需在前端区分 Project，权限（直接或经 Product 关联）驱动全局聚合可见；②两大核心参与方式 = Goal-chat + 协助 Harness 处理 Task 中断。含义：Project 降级为筛选器/下钻；聚合读面（可见性枚举 + 跨 Project 介入队列）为唯一硬缺口，回复链零改造。候选保持 DRAFT；DEV-REVIEW-139 评审范围已纳入 §13 一致性检查。Actor：控制会话。
- 2026-12-24: **独立评审完成（PASS WITH CONDITIONS），In Review 维持，评审完成待 Owner 确认**——独立评审报告（0 BLOCKER / 0 MAJOR / 4 MINOR / 4 NOTE）：候选领域语义、IV-ACCESS-001 表达、聚合缺口登记、§13 一致性与实现授权无泄漏均经独立源码核验成立；V0.2 修订条件：§11 DEV-TASK-140 状态引用更新（评审期间该任务已并发推进至「V0.6 评审 NEEDS REVISION / V0.7 待整改」）、§6 Goal-chat OwnerScope 后端能力分支栈 provenance 披露、§13.2/§13.3-3 Team 全域基线 V1.2「目标架构未实现」状态标注；另评审 ID 与同日 PC 服务实现评审撞号，移交控制会话处置。§9 四项 Owner 决策维持开放。Actor：独立评审会话（commit `618ffbad`/`7ca2aac9`）。
- 2026-12-24: **MINOR-4 撞号结案（控制会话）**——本线评审改号 **DEV-REVIEW-139 → DEV-REVIEW-144**（142/143 已占用或保留；DEV-TASK-136 PC 服务实现线保留 139）；请求/报告文件改名，任务文档、候选 §13、result 索引引用随迁；git 历史提交信息中的 DEV-REVIEW-139 字样按父任务区分（136=PC 服务实现；139=本线现 144）。Actor：控制会话。
- 2026-12-25: **Owner「go」验收（控制会话登记 [DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)）——In Review/评审闭环 → Completed**：V0.2（验收对象 blob `dfef1739`，状态注记版 `23ec8582`）接受为 Product-centric 前端 IA 设计基线（D20-1）；§9-②③按候选推荐项确认（D20-2/D20-3）；§9-①确认并落地 [DEV-TASK-141](DEV-TASK-141-Product-wide人工介入聚合读契约设计.md) Product-wide 人工介入聚合读契约设计（D20-4，design-only 授权）；§9-④维持开放待 DEV-TASK-140（D20-5）；§13 方向输入正式化（D20-6）。实现未授权。Actor：控制会话。
- 2026-12-24: **V0.2 条件整改交付（MINOR-1/2/3）**——按 DEV-REVIEW-144 报告 §9 新建[设计候选 V0.2](../../设计/Product-centric前端信息架构-设计候选-V0.2.md)（DRAFT — V0.1 评审条件整改版；V0.1 原文件未改动）。① **MINOR-1** §11 改写为 DEV-TASK-140 当前 main 实态：多轮源码审计已完成；V0.1–V0.7 多轮定向独立评审已完成，V0.7 结论 NEEDS REVISION（0C/2M/1m/2O，[DEV-REVIEW-140 V0.7 报告](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md)）；当前候选 [V0.8](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md)（V0.7 整改轮）已交付、定向评审待执行；未 Owner 接受；引用改指 V0.8；② **MINOR-2** §6「Product-scoped Goal-chat」行披露后端 `OwnerScope::Product` 位于未合入 master 的 goal-chat 分支栈（ai-pm 本地 HEAD `7aa72993` / `feat/goal-chat-alpha-*`；`origin/master@277ff0b1` 无该后端代码），master 合入前属「已实现未合入默认分支」；③ **MINOR-3** §13.2/§13.3-3 标注 Team 全域基线 V1.2「Owner 方向已接受；目标架构基线；Team-scoped Project 可见性未实现」，并集口径明确为目标态设计输入——聚合队列范围谓词不得把它当作现行授权来源，现行授权仅 IV-ACCESS-001（已批准生效）。候选 blob（`git hash-object`）= `2a47136a151f39e40d49fe429147a691885352e3`；候选交付提交 `49808c78`。按报告 §9 待定向复验；In Review 维持；候选保持 DRAFT，实现未授权。Actor：整改执行会话。
- 2026-12-24: **MINOR-1 定向复核整改落地**——DEV-REVIEW-144 报告[§11 定向复核（V0.2）](../评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)（verdict **NEEDS REVISION**，复核基线 main `286bee1a`）：MINOR-2/3 **CLOSED**；MINOR-1 **NOT CLOSED**——V0.2 §11「V0.8 已交付、定向独立评审待执行」进度句被 DEV-TASK-140 并发推进超越（复核时实态：V0.8 评审已执行 NEEDS REVISION、V0.9 文档整改待执行）。按复核修法（单句级）将 §11 进度句刷新为落笔时核实的 main 实态：V0.8/V0.9 均已交付并经定向独立评审、结论均 **NEEDS REVISION**（V0.9：0 Critical / 1 Major / 1 Minor / 2 Observation，[DEV-REVIEW-140 V0.9 报告](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.9.md)）；V0.10 文档整改待执行；O-01 与 Owner 接受仍待；时间钉与「最新状态以其任务文档为准」委托句保留，候选其余内容不动；候选 §0 变更摘要追加第 4 条、头部更新行注明本次微整改。候选 V0.2 新 blob（`git hash-object`）= `dfef1739e25a9e61fff2cab5f0d73d30b1f2d035`；交付提交 `ab1aec00`。pin 随迁：本任务文档（头部 Independent review 行 + 本条目）、[result/DEV-TASK-139/README.md](../../../result/DEV-TASK-139/README.md)（V0.2 行括注 + Verification status）、[docs/设计/README.md](../../设计/README.md)。In Review 维持；候选保持 DRAFT，实现未授权。Actor：DEV-TASK-139 微整改执行会话。
