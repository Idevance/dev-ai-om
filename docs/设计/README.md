# Idevance 设计基线

本目录包含已批准或提议中的详细设计基线。每份文档都必须明确说明自身状态，且不得暗示相关实现已经完成。

## 当前设计

- [Product-owned WorkPackage 领域与持久化修订候选 V0.15 Alpha](Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md) — **DRAFT / 待有界复审；尚未 Owner Acceptance；实现未授权**（DEV-TASK-140；V0.15 已记录 Owner 确认：当前无真实用户、仍处于开发阶段，任何历史应用业务数据均无需保留，Product–Project link 撤回只阻止新绑定，既有绑定保留且仍逐次执行 Project 授权）。
- [Product-owned WorkPackage 领域与持久化修订候选 V0.14 Alpha](Product-owned-WorkPackage领域与持久化修订候选-V0.14-Alpha.md) — **历史候选 / NEEDS REVISION**；详见 [V0.14 有界独立评审报告](../开发/评审/DEV-REVIEW-140-V0.14-Alpha有界独立评审报告-2026-12-25.md)。

- [Product-wide 人工介入聚合读契约设计候选 V0.3](Product-wide人工介入聚合读契约-设计候选-V0.3.md) — **DRAFT — OD 裁决并入版：六项 OD 已全部裁决（[DEV-决策-021](../开发/决策/DEV-决策-021-DEV-TASK-141聚合读契约OD裁决-2026-12-25.md) D21-1 租户级读面立项 / D21-2 分页 UI 组件口径；[DEV-决策-022](../开发/决策/DEV-决策-022-DEV-TASK-141聚合读契约OD裁决二-2026-12-25.md) D22-1 谓词支同任务落地 / D22-2 design approval 入队 / D22-3 链接字段不去重 / D22-4 命名 `human-attention`）；待 Owner 整体确认（AC-06）后作为实现授权任务输入；不构成实现授权**（DEV-TASK-141，授权依据 [DEV-决策-020](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4 design-only；候选 blob `12ad69cf`，交付提交 `56d48a2e`，过程见 result/DEV-TASK-141）；底稿 = V0.2 blob `21fb756f`（原文不动；V0.2 已定向复核 PASS，[DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) §10；本版为裁决并入、非新条件整改）：**D21-1 核心**——§3.5 由分层取舍建议扩写为租户级端点正式设计节（`GET /v1/pm/human-attention`：数据集 = `Visible(caller)` 全集无 Product Links 边界、同一 `project_visibility_predicate` 判定点逐字复用（DEV-REVIEW-145 §5-2 已验证复用可行）、同四表投影零新状态、同键集分页三元组、payload 与 Product 级一致并新增 Product 归属派生字段（`product_id`/`product_name`，`core.product` + 既有 Product–Project association 派生非新状态）、回复路径同 REST 零改造、与 Product 级授权面差异如实列载（§3.5.7）、交付排期随实现授权任务确定）；§3.4 D21-2 前端分页组件口径注记（优先复用 `src/components/ui/pagination`，reka-ui/shadcn-vue 已在依赖；前端实现约束非 API 契约变更）；§2.4/§3.1/§3.2 裁决同步注记；§7 原 OD 表保留历史 + 表后裁决标注块；§8 增第 8 项（租户节继承已验证机制；delta = 数据集边界/Product 归属派生字段/授权面差异，标注为「实现授权前的定向核验范围」）；零新增状态存储/授权分支/回复端点。
- [Product-wide 人工介入聚合读契约设计候选 V0.2](Product-wide人工介入聚合读契约-设计候选-V0.2.md) — 历史候选（V0.3 裁决并入版的底稿，blob `21fb756f` 未改动，交付提交 `3c29ab02`）— V0.1 评审条件整改版；已定向复核 **PASS**（2026-12-25，[DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) §10）；六项 OD 裁决后由 [V0.3](Product-wide人工介入聚合读契约-设计候选-V0.3.md) 取代（DEV-TASK-141，授权依据 [DEV-决策-020](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4 design-only）；按 [DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md)（PASS WITH CONDITIONS）§8 条件整改：MINOR-1（强制）§0/§4「卡片可见 ⇒ 回复授权必然通过其门链」普适命题收窄为「可见性门 + 人工决策通道门按构造必然通过」并披露两条继承性拒绝路径（检查③ needs_approval 治理级回复门 403、检查⑤清扫间隙瞬态 Conflict；零改造复用既有 REST 结论不变）+ Inbox UI 呈现含义登记；NOTE-1/2/3 一句话级落实；零新增字段/端点/授权分支；设计内容主体（可见性谓词设计/端点契约/GAP-1…6/OD-1…6）与 V0.1 一致。
- [Product-wide 人工介入聚合读契约设计候选 V0.1](Product-wide人工介入聚合读契约-设计候选-V0.1.md) — 历史候选（blob `26044f22` 未改动，交付提交 `2934b431`）；经 [DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) 独立评审 PASS WITH CONDITIONS（0 BLOCKER / 0 MAJOR / 2 MINOR / 3 NOTE）后由 [V0.2](Product-wide人工介入聚合读契约-设计候选-V0.2.md) 条件整改版取代；落实 V0.2 IA 基线 §13.3-2/3/4 三约束：服务端聚合只读端点候选契约（首选 `GET /v1/pm/products/{product_id}/human-attention`）、可见性枚举谓词（现行授权 IV-ACCESS-001 ∪ 直接授权 vs 实现谓词 vs Team 基线 V1.2 目标态三层；无额外 Project ACL）、回复链零改造复用论证、deadline 事实契约；含现状更正：TEAM-COLLAB Greenfield（`core.project.team_id`）已于 2026-12-13 合入 ai-pm master（PR #55），IV-ACCESS-001 Product 成员谓词支未实现（GAP-2/OD-3）；缺口 GAP-1…6、开放决策 OD-1…6 待 Owner。
- [Product-owned WorkPackage 领域与持久化修订候选 V0.13](Product-owned-WorkPackage领域与持久化修订候选-V0.13.md) — **DRAFT / NOT OWNER-ACCEPTED；V0.13 定向独立评审 PASS WITH CONDITIONS（0 Critical / 0 Major / 0 Minor / 0 Observation）**；已针对 V0.12 M-01 明确新验收非空精确 Revision、tenant+Task+Revision 复合 FK、当前 Revision 专属门禁、legacy null Revision 排除及 Task-first 并发契约；O-01 Option A 已由 Owner 决定。V0.12 历史评审为 NEEDS REVISION，V0.12 的 M-01/m-01/m-02 已在定向范围内关闭；现有实现仍未满足 Revision gate/write 契约，属于实现门禁；详见 [V0.13 独立评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.13.md)。 C-1 / Evidence Contract Drift 第一轮只读预盘点已提交（非完整 census，条件仍 OPEN），详见 [预盘点报告](../开发/评审/DEV-TASK-140-C1与Evidence-Contract-Drift只读预盘点-2026-12-25.md)。 第二轮源码盘点已补充确认 23 张 WorkPackage Project-scoped 表、三类 Task 创建路径及 Evidence 运行时偏差；第三轮补齐 Product Acceptance / Task Revision 的 schema→REST→writer→gate→reader 纵向链，确认 exact-Revision、Task-first lock、actor identity 与 traceability 投影差距；C-1 / Evidence Contract Drift 仍 OPEN。详见[第二轮报告](../开发/评审/DEV-TASK-140-C1第二轮源码盘点与Evidence-Contract-Drift核验-2026-12-25.md)及[第三轮报告](../开发/评审/DEV-TASK-140-C1第三轮Product-Acceptance与Task-Revision读写链盘点-2026-12-25.md)。 第四轮核对 75 个 migrations、Task/Run Project 依赖、主要 Product/WP/Requirement/Milestone/Defect REST 路由与应用服务；确认无 RLS policy、Product Membership 不等于 Project access，C-1 仍开放。详见[第四轮报告](../开发/评审/DEV-TASK-140-C1第四轮Migration与领域路由消费者盘点-2026-12-25.md)。
- [Product-owned WorkPackage 领域与持久化修订候选 V0.11](Product-owned-WorkPackage领域与持久化修订候选-V0.11.md) — 历史候选；定向独立评审 PASS WITH CONDITIONS；O-01 当时尚未裁决，现已由 V0.12 记录 Owner 决策。
- [Product-owned WorkPackage 领域与持久化修订候选 V0.10](Product-owned-WorkPackage领域与持久化修订候选-V0.10.md) — **历史候选；独立评审 NEEDS REVISION（0 Critical / 1 Major / 0 Minor / 0 Observation）**；V0.9 三项命名遗漏已定向补正，但仍漏列 acceptance_criterion_verdict.decided_by 的 principal FK 及两张 review 表的 immutable-update triggers；详见 [V0.10 独立评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.10.md)；C-1…C-5/evidence contract drift 仍开放，O-01 待 Owner 裁决。
- [Product-owned WorkPackage 领域与持久化修订候选 V0.9](Product-owned-WorkPackage领域与持久化修订候选-V0.9.md) — 历史候选；独立评审 NEEDS REVISION（0 Critical / 1 Major / 1 Minor / 2 Observation），详见 [V0.9 独立评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.9.md)。
- [Product-owned WorkPackage 领域与持久化修订候选 V0.8](Product-owned-WorkPackage领域与持久化修订候选-V0.8.md) — 历史候选；独立评审 NEEDS REVISION（0 Critical / 2 Major / 1 Minor / 2 Observation），详见 [V0.8 独立评审报告](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.8.md)。
- [Product-centric 前端信息架构设计候选 V0.2](Product-centric前端信息架构-设计候选-V0.2.md) — **已接受（Owner 2026-12-25「go」，[DEV-决策-020](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-1）——Product-centric 前端 IA 设计基线；设计接受 ≠ 实现授权**（DEV-TASK-139 Completed；验收对象 blob `dfef1739`，注记版 `23ec8582`）；V0.1 独立评审 [DEV-REVIEW-144](../开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)：PASS WITH CONDITIONS（0 BLOCKER / 0 MAJOR / 4 MINOR / 4 NOTE）；V0.2 完成 MINOR-1/2/3 条件整改 + 定向复核全闭环（过程详情见 result/DEV-TASK-139）；[V0.1](Product-centric前端信息架构-设计候选-V0.1.md) 保留为历史；§9 裁决：②③确认（D20-2/3）、①落地 [DEV-TASK-141](../开发/任务/DEV-TASK-141-Product-wide人工介入聚合读契约设计.md)（D20-4）、④开放待 DEV-TASK-140（D20-5）。

- [仓库 / 任务工作区生命周期设计 V1](仓库-任务-工作区-生命周期-设计-V1.md) — 定义 Workspace、Worktree、Run Attempt 的隔离、交接及清理责任归属。
- [运行器清理授权协议设计 V1.3.1](运行器-清理-授权-PROTOCOL-设计-V1.3.1.md) — 对受限清理授权所作的修订。
- [AI 协作工作区交互基线 V1](AI-协作-工作区-交互-基线-V1.md) — 迁移 DR-C1…C8 交互决策，涵盖四栏布局、Context Panel、审批安全及绑定 Project 的 Conversation。
- [Idevance 产品认知架构 V1](Idevance-产品-认知-架构-V1.md) — 定义 Product Cognition 的范围与边界。
- [Idevance AI 知识与访问基线 V1](Idevance-AI-知识-与-访问-基线-V1.md) — 定义团队范围内的人类协作和 Agent 访问边界。
- [KB Markdown + Git 存储拓扑 V1](KB-Markdown-Git-存储-拓扑-V1.md) — 提议的 KB 存储拓扑。
- [KB 记忆新鲜度与上下文组装 V1](KB-记忆-新鲜度-与-上下文-组装-V1.md) — 提议的新鲜度与上下文组装模型。
- [需求澄清收敛与修订内容结构设计 V1](需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) — 已接受（Owner 2026-12-18 验收，DEV-TASK-071 Completed）；定义 Requirement 内的澄清项、机械化收敛检查及 Requirement Revision 内容结构；方向见 DEV-决策-009。
- [标准级追溯与覆盖检查设计 V1](标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) — 已接受（Owner 2026-12-18 验收，DEV-TASK-072 Completed，DEV-决策-010）；定义 Requirement 验收标准、WorkPackage 结果标准、Task 验收标准与证据之间的逐条指向、机械覆盖检查及按编号查影响的方法。
- [缺陷分流设计 V1](缺陷分流-设计-V1-2026-12-18.md) — 已接受（Owner 2026-12-18 验收，DEV-TASK-073 Completed，DEV-决策-011）；定义缺陷的类型化引用、三次对照（行为、转写、意图）与五类判定（规格缺口、规格缺陷、任务书缺陷、实现偏离、非缺陷）及其既有路由；OD-01 至 OD-06 已经 Owner 裁决（DEV-决策-011）。
- [前端建项目团队归属设计 V1](前端-建项目-团队归属-设计-V1-2026-12-19.md) — Proposed（独立设计评审 DEV-REVIEW-074 最终 PASS @ blob `186a2b67`；待 Owner 确认；DEV-TASK-083）；规定 ai-pm-frontend 建项目页「所属团队」字段的取法：单团队自动归属、多团队必须选择、无团队或团队上下文不可用时拦下提交；请求体带必填 `team_id`；不改后端。
- [团队级 Harness 凭据设计 V1](团队级-Harness-凭据-设计-V1-2026-12-19.md) — Draft（独立评审 DEV-REVIEW-075 最终 PASS @ blob `985c4d7d`；待 Owner 确认；DEV-TASK-084 增量 1）；在既有 Client Registry（`devenv.device` 上的 `cpk_` 凭据）上增加「团队归属」一种归属种类，满足 DEV-REQ-004 C-3 至 C-7：团队名下签发与撤销、不依赖个人在用状态、可见范围为所属团队的项目、不能执行正式人工决策、只能访问 `/mcp`；OD-02/03/07 待 Owner 裁决，其余 OD 评审者建议工程默认。
- [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) — **Owner 已确认（2026-12-22）**；定义 Goal-chat 内部 Conversation + Subject Workspace、Goal Header、Subject 创建/切换、Domain Context 和 Outputs 的用户可见交互；不包含代码实施授权。
- [HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1](HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md) — P1-01 DRAFT；定义 ProjC 权威对象集合与 Subject activation 分离、scope/完整性语义；待 DEV-REVIEW-080 与 Owner 接受，不冻结 API 或授权实现。
- [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) — **Owner 提供（2026-12-22）**；Subject 切换五项上下文统一刷新（禁止仅前端路由切换）、父子/兄弟消息历史边界、Execution 上下文保持、Output 引用/保留/采纳三动作独立与跨 Subject 切换行为；十场景集成验收（IA-01…IA-10）与「API + 数据库记录 + 集成测试」证据纪律（Figma 跳转不构成通过）；作为开发交付验收标准 V1.0 §5 的证据级补充。
- [HCI-01 Goal-chat 1.0 Alpha Figma 前端实现准备 V0.1](HCI-01-Goal-chat-1.0-Alpha-Figma-前端实现准备-V0.1.md) — Draft（2026-12-22，Owner 指示的实现准备；不构成实施授权，DEV-TASK-116 门禁不变）；基于 Figma 三画板（Main Workspace / 创建后切换询问弹层 / Child B Active）与实测后端路由面（ai-pm `8c22f543`，PR #81/#82 Open）交付组件划分、状态管理设计与 API 对接清单；登记设计-规范差异（页签集合 DIF-01…03）、原型不一致项与后端缺口（GAP-API-01…04，仅登记不增后端实体/API）。
- [HCI-01 人机交互与目标驱动协作架构 V0.3](HCI-01-人机交互与目标驱动协作架构-V0.3.md) — Proposed；整合四个连续讨论串中的协作原则、Goal-Centric Multi-Subject、认知/证据/论证、澄清策略和 Goal Synthesis/Assessment；待独立设计评审与 Owner 最终确认。
- [HCI-01 决策登记册 V0.3](HCI-01-决策登记册-V0.3.md) — 区分用户已确认原则、待裁决 TM 时间/版本提案和 Context Orchestration 提案。

## 规则

- Owner 决策和架构基线优先于从属设计。
- Draft/Proposed 文档不构成实施授权。
- 平台特定的实现事实应保留在实现仓库中，并在此处建立链接。
- 在[中央迁移登记册](../治理/跨-仓库-文档-迁移-登记册.md)中跟踪来源迁移及冲突。


- **Product-owned WorkPackage V0.15 Alpha（2026-12-25）**：已由 Product Owner 接受为 DEV-TASK-140 Alpha 设计基线（WITH CONDITIONS）；精确候选 blob `d4489ad061da89bac3bccd18d1827322f0705107`。允许进入有界实现规划，尚未授权实现。历史业务数据无需保留；V0.14 保留为 NEEDS REVISION 的历史候选及评审证据。

## DEV-TASK-140 — V0.15 Alpha review

- [V0.15 Alpha 有界复审报告](../开发/评审/DEV-REVIEW-140-V0.15-Alpha有界复审报告-2026-12-25.md) — **PASS WITH CONDITIONS** (0 Critical / 0 Major / 2 Minor / 2 Observation), exact candidate blob `d4489ad061da89bac3bccd18d1827322f0705107`. Same-assistant bounded consistency review only; external independent review remains pending. V0.15 is not Owner-accepted; implementation is not authorized.


- [V0.15 Alpha 设计基线 Owner Acceptance](../治理/DEV-DECISION-140-V0.15-Alpha设计基线Owner-Acceptance-2026-12-25.md) — **OWNER ACCEPTED AS ALPHA DESIGN BASELINE WITH CONDITIONS**；允许聚焦实现规划，不授权源码、Schema、Migration、API、测试或运行数据修改。
