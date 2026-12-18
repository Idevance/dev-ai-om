# Product 范围 PC 治理与审批 V1

- 状态：**历史 Product-member 审批规则已被 Team-wide 协作基线取代；实现仍待处理**
- 版本：V1.0-draft
- 编制日期：2026-12-08
- 上级文档：[Idevance 产品认知架构 V1](Idevance-产品-认知-架构-V1.md)
- 相关文档：[Product 范围 PC 数据模型 V1](产品-范围限定-PC-数据-模型-V1.md)
- 迁移影响：[PC-PROD 遗留迁移计划 V1](PC-生产-遗留-迁移-计划-V1.md)
- 实现权威来源：`Idevance/ai-pm`

> **决策边界：** PC-PROD-01 已批准 PC 采用 Product 范围所有权。Owner 最初于 2026-12-08 批准 PC-PROD-14A–14C。后续 Team-wide 协作基线取代了 Product Member 资格要求：Product 所属 Team 中任何有效的人类 Team Member 都可以批准/拒绝并发布普通 Product PC；一次人类确认即足够，允许作者自行确认。AI/Service 主体仍被禁止执行人类确认。Product 生命周期门槛继续适用。本文仅记录治理策略，不改变授权代码、schema、API、审批记录或发布行为。

## 1. 目的

PC 正从 Project 所有权转为 Product 所有权。因此，其正式审批门禁必须停止从 Project Lead 或 Project 范围的 `core.approver_grant` 推导权限。

目标治理契约必须回答：

- 谁可以批准或拒绝 Product Cognition 提案？
- 谁可以发布已批准的 Product Cognition 版本？
- Product Owner 是否拥有排他权限，还是 Product Members 共享普通业务决策权？
- Project Leads、Team Owners 和委派审查者保留哪些权限（如有）？
- 范围变更后，如何继续执行仅限人类确认和 AI 仅能提案的规则？

## 2. 已核实的现有权限事实

### 2.1 现有 Product 成员资格语义

在固定的 AI-PM 源代码基线上：

- `core.product_member` 是 Product 成员资格权威来源，`role ∈ {owner, member}`。
- Product Owner 和 Product Member 是两个 Product 本地角色；Team 成员资格不会自动授予 Product 成员资格。
- Product Owner 控制 Product 生命周期决策及受保护的 Owner 继任/恢复规则。
- Product Member 拥有普通 Product 管理和业务决策权限；对于这些普通决策，Owner 与 Member 是平级角色。
- Product Member 不能通过普通成员管理路径任命或降级 Product Owner。
- Team Owner 具有范围狭窄的恢复/初始任命角色；Team Owner 身份不会自动使其成为 Product Member 或 Product Cognition 审批者。

这些语义记录在 `crates/pm-application/src/product.rs` 和 PA Product 访问契约中。它们是 PC 治理的起点；除非 Product 领域作出明确决策，否则 PC 不得另行发明冲突的角色层级。

### 2.2 现有 PC 审批语义

在相同源代码基线上：

- `pc.proposal` / `pc.approval` 构成 PC 专属提案和审批模型。
- Draft/Submit 可以由 AI 或其他获准的提案生产者发起；正式批准/拒绝和发布要求人类主体。
- 当前授权 Helper 要求人类主体，并且满足以下条件之一：Project Lead（`core.project_member.role='owner'`）或存在有效的 `core.approver_grant` 行。
- Project Lead 与明确授权的 Project Approver 具有同等确认权。
- 同一个正式授权门禁同时用于批准/拒绝和发布。
- 当前代码没有将治理级别 L2 定义为仅 Owner 才能审批；同一正式授权门禁适用。
- 当前审批事实固定绑定 Hash/Version，决策后不可变。提案/审批状态转换和发布采用行锁/CAS 及数据库保护机制。

固定来源基线 `1e85c77d75cf145838f1068f3c1850fe07261f3d` 的相关证据：
- `migrations/0040_product_membership.sql`
- `crates/pm-application/src/product.rs`
- `crates/pm-application/src/pc/mod.rs`
- `crates/pm-application/src/pc/proposal.rs`
- `crates/pm-application/src/pc/publish.rs`
- `crates/pm-application/src/approver.rs`
- `result/架构/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md`（Q-PC-08）

### 2.3 范围不兼容性

Q-PC-08 规定：Project Lead 和明确授权的 Project Approver 具有同等 PC 审批权。这仅在 PC 采用 Project 范围时有效。

不能原样沿用，原因如下：

1. 一个 Product 可以关联多个 Projects，且每个 Project 可能有不同的 Project Lead。
2. 一个 Project 可以为多个 Products 作出贡献。
3. Project Lead 权限管理 Project 执行和 Project 所有的事实；它不能建立 Product 决策权。
4. `core.approver_grant` 以 `project_id` 为键，其被授权者资格基于 Project 成员资格。
5. Product 成员资格属于独立聚合，不会由 Product–Project 链接隐式产生。

因此，对于 Product 范围 PC，Q-PC-08 必须被取代。Project Lead 和 Project Approver 不会仅凭 Project 角色获得 Product PC 审批权。

## 3. 治理原则

1. **权限跟随所属聚合。** Product Cognition 归 Product 所有；普通人类访问和确认遵循 Product 所属 Team。
2. **Team 成员资格足够。** 所属 Team 中任何有效的人类 Team Member 都可以执行普通 PC 确认；不要求 Product Member 或 Project Member 记录。
3. **低摩擦确认。** 一次人类确认即足够，包括作者自行确认；V1 不要求额外授权或法定人数。
4. **正式化仅限人类。** Agent 和 Service 主体可以在其能力范围内起草/提交，但不得冒充人类进行批准、拒绝或发布。
5. **不隐式跨 Team 授权。** Team 成员资格不授予其他 Team 的 Product 访问权；Project/Product 关联不会转移 Team 成员资格。
6. **审批不等于发布。** 人类决策仍是不可变事实；发布是单独受保护的事务，用于创建 Product cognition version。
7. **Fail closed。** 缺少 Product、人员/Team 成员资格无效、Tenant 不匹配、Product 生命周期状态无效或授权无法确定时，正式操作必须拒绝。
8. **历史决策保持不可变。** Actor、Team、Product、Proposal Hash、预期 Product Version、决策、理由和时间戳均须可审计。

## 4. 权限方案

| 方案 | 规则 | 优点 | 成本/风险 | 评估 |
|---|---|---|---|---|
| A. 所属 Team 人类权限 | 任何有效人类 Team Member 都可批准/拒绝和发布；一次确认；作者可以确认 | 规则最简单；不需 Product 成员资格检查或额外授权；符合小团队协作 | 任意 Team Member 都能正式化普通 Product 知识；依赖 Team 成员资格和不可变审计 | **推荐的 V1 目标** |
| B. 仅 Product Owner | 只有 Product Owner 可以批准/拒绝和发布 | 集中控制较强 | 对普通知识形成瓶颈和不必要的权限流程 | 不推荐 |
| C. Product Member + 明确 PC Approver 授权 | Product Members 可以提案；Product 范围 PC Approvers 可以审批 | 委派粒度细 | 增加授权生命周期和管理负担 | V1 拒绝 |
| D. 风险/治理级别法定人数 | 指定类型要求 Owner 或多名审批者 | 治理更严格 | 增加法定人数状态机和审批瓶颈 | 没有具体风险依据时，V1 拒绝 |

## 5. 推荐的 V1 权限模型

### 5.1 合格审批者

仅当以下条件全部满足时，主体才有资格批准或拒绝 Product PC 提案：

- `core.principal.kind = 'human'`，且主体有效。
- 主体是拥有该 Product 的 Team 中的有效人类成员（`core.team_member` + 有效 Principal/Team）。普通 Product PC 治理不要求 `core.product_member` 行。
- Product 与经过认证的 Principal/上下文属于同一 Tenant。
- Product 生命周期状态允许正式 Product 变更。
- 操作通过可信的人类交互上下文执行；API Key / Agent / Service 上下文仍然拒绝。

对于普通 PC 决策，Team Owner 和 Team Member 资格相同。Product Owner/Member 行保留为责任归属和生命周期元数据，不构成额外 PC 权限门槛。

### 5.2 审批与发布

- 批准/拒绝：任何合格的人类 Team Member 都可以对已提交提案作出决定。
- 发布：提案已有已批准决策且所有 Hash/Version/闭环检查均通过后，任何合格的人类 Team Member 都可以执行发布事务。
- 审批者与发布者可以是同一人，也可以是不同的合格 Team Members。
- V1 一次已批准决策即足够；不引入多审批者法定人数。
- 每次正式操作时都重新检查所属 Team 成员资格以及 Team/Principal 的有效状态。从 Team 移除的人员不能执行后续操作。
- 如果审批者后来被移除或角色发生变化，已完成的审批仍然是历史事实。
- 现有 Proposal Hash、预期版本 CAS、审批不可变性、待处理唯一性、冲突冻结和发布事务保护仍然是强制要求。

### 5.3 Product 生命周期门禁

Product 聚合的生命周期/状态门禁必须独立于成员资格进行评估：

- Principal 即使是有效 Team Member，如果 Product 状态不接受新的正式认知决策，仍然会被阻止。
- Product PC Service 不得从任何关联 Project 的状态推断 Product 状态。
- 遵循常规可见性规则时，历史 PC 读取仍然可用。
- Draft、Submit、Approve、Reject 和 Publish 所允许的精确 Product 状态必须与规范 Product 生命周期契约一致；不得另造一套 PC 专属生命周期。

### 5.4 AI 和 Service 主体

- AI 只能通过明确授权的能力创建 Draft cognition objects/revisions 和提交提案。
- AI 不能批准、拒绝、发布、解决正式 Product cognition 冲突，也不能冒充人类 Team Member。
- Service 主体不能替代人工审批。
- 即使 AI 生成的提案经人类批准，也必须保留 Agent/来源信息。

### 5.5 委派和非成员审查者

V1 不增加 Product PC Approver 授权表，也不要求 Product Member 成员资格。所属 Team 中任何有效人类 Team Member 都有资格；不需要外部委派审查者授权。

所属 Team 之外的人员不会因 Product 关联而获得访问权。跨 Team 协作不属于 V1；不得添加特殊审查者授权来绕过 Team 边界。

不得复用 `core.approver_grant`：它是 Project 范围的，其当前成员资格要求绑定 `core.project_member`。

## 6. Q-PC-08 的处置

建议处置如下：

- 对 Product 范围 PC，退役“Project Lead 或 Project Approver 可以审批 PC”这一字面规则。
- 替换为“Product 所属 Team 的有效人类 Team Member + 可信的人类交互上下文”。
- 对仍明确使用 `core.approver_grant` 的 Project 范围领域，保留现有 Q-PC-08 规则；不得全局改写 Project 治理。
- 只有在 ProjC 自身获批治理策略授予权限时，Project Lead 才继续批准 Project 所有的 ProjC assertions。
- 同时也是 Product Member 的 Project Lead，可以以 Product Member 身份批准 Product PC，而不是凭 Project Lead 身份批准。

## 7. 数据与审计影响

目标审批记录至少应以 Product 为锚点，并保留：

- `tenant_id`、`product_id`、`proposal_id`；
- Proposal 内容 Hash 和预期 Product Version Number；
- 决策状态、`decided_by`、`decided_at`、决策理由；
- 可审计的权限依据（V1：`product_member`）以及决策时的角色快照；
- 通过现有审计机制记录可信交互/客户端/认证上下文。

Team 成员资格快照是历史审计元数据，不是授权缓存。每次新的正式操作都必须重新检查当前成员资格。

如果冲突解决会改变正式 Product Cognition，同一 Product 权限规则也适用于 Product 级冲突解决。冲突记录可以源自 Project，但其 Product 级解决由 Product 成员资格治理。仅源自 Project 的冲突仍属于其所属 Project 领域。

## 8. 安全与并发要求

1. 从数据库检查 `principal.kind='human'`，不得信任调用方提供的声明。
2. 在决策所在的同一事务中解析 Product Tenant 并锁定/验证 Product 生命周期。
3. 在同一事务中检查精确 Product 的有效 `core.product_member` 成员资格；不得依据关联 Project 授权。
4. 锁定 Proposal 和 Pending Approval 行；重新计算 Proposal Hash，并比较 Proposal/Approval/Member-set Hash。
5. 强制执行预期 Product Version CAS，以及每个 Proposal 仅有一个 Pending Approval。
6. 在同一事务中记录决策和审计信息。
7. 发布时重新检查 Product 成员资格、Product 生命周期、已批准决策、预期版本、完整 Version-member 闭包和快照 Hash。
8. 成员移除/撤权与审批必须串行化，防止已移除 Member 通过事务前过期的授权检查竞争成功。
9. 在应用层和 API 交互层都对 AI/Service 主体执行 fail-closed。
10. 不允许调用方选择权限依据或角色快照；必须从已锁定的数据库状态派生。

## 9. Owner 待决问题

| ID | 问题 | 建议 | 状态 |
|---|---|---|---|
| PC-PROD-14A | 谁可以批准/拒绝 Product PC？ | Product 所属 Team 中任何有效人类 Team Member | **已被 2026-12-08 Team-wide 基线取代** |
| PC-PROD-14B | 谁可以发布已批准的 Product Version？ | Product 所属 Team 中任何有效人类 Team Member；发布时重新检查 Team 成员资格 | **已被 2026-12-08 Team-wide 基线取代** |
| PC-PROD-14C | 一次人类审批是否足够？ | V1 是；不要求法定人数 | **保留，并由 2026-12-08 Team-wide 基线扩大适用范围** |
| PC-PROD-14D | 提案作者能否审批自己的提案？ | 可以，前提是其为所属 Team 中有效的人类 Team Member；V1 不要求第二人流程 | **由 2026-12-08 Team-wide 基线关闭** |
| PC-PROD-14E | Product 非成员能否审批？ | 任何有效 Team Member 均符合资格；所属 Team 外人员不符合。不建立委派授权系统 | **由 2026-12-08 Team-wide 基线关闭** |
| PC-PROD-14F | 哪些 Product 生命周期状态允许 PC Draft/Submit/Approve/Publish？ | 复用规范 Product 生命周期；不建立 PC 专属生命周期 | **仍需进行设计交叉核对** |

实施影响配套文档：[PC-PROD 消费者影响清单 V1](../audit/PC-生产-消费者-影响-清单-V1.md)，其中包括 ProductCognition/ProjectCognition 目标冲突和 Project-to-Product 上下文选择要求。

## 10. Owner 决策日志

### PC-PROD-14A–14C — Product Cognition V1 审批权限

- **历史决策：** Owner 于 2026-12-08 根据早期仅限 Product Member 的策略批准。
- **原始规则：** 精确 Product 的任何有效人类 Product Member 都可以批准/拒绝和发布；一次人类审批即足够。
- **取代情况：** 后续 Team-wide 协作基线取代 Product Member 资格要求。当前目标为所属 Team 中任何有效人类 Team Member；允许作者自行确认。
- **保留的不变量：** AI/Service 主体不能冒充人类执行批准、拒绝或发布。Product 生命周期、不可变决策事实、并发和审计保护继续适用。
- **历史范围：** 本节记录原始决策及其替代关系；不授权运行时权限变更。

## 11. 明确不构成授权

本提案不授权：

- 修改 `ensure_formal_authorized` 或任何 AI-PM 源代码。
- 增加 Product PC 审批授权表或修改 Product 成员资格。
- 修改 PC Proposal/Approval schema、API、路由或 UI。
- 迁移历史审批，或将 Project 审批视为 Product 审批。
- 发布 Product Cognition 或创建实时 Product Cognition 数据。
- 运行数据库盘点或执行迁移。

历史 PC-PROD-14A–14C 审批作为目标访问规则已被 §12 取代。PC-PROD-14D 自我确认和 14E 委派审查者复杂性已由 Team-wide 基线解决；14F 仍是规范 Product 生命周期兼容性检查。实施仍需单独授权。

## 12. Owner 方向更新——Team-wide PC 治理

**目标策略于 2026-12-08 获得接受：** Owner 将详细权限设计委托给推荐的低摩擦模型。后续 [Idevance AI 知识与访问基线 V1.1](Idevance-AI-知识-与-访问-基线-V1.md) 取代早期仅限 Product Member 的门槛。

- Product 所属 Team 中任何有效人类成员都可以起草、提交、批准/拒绝并发布普通 Product PC 变更。
- 普通 PC 操作不要求 Product 成员资格。Product Owner/Member 仍用于 Product 责任归属和生命周期语义，不是日常知识访问门槛。
- 一次人类确认即足够。同一人可以编写并确认提案。
- V1 不引入 Product 范围审批者授权、委派审查者授权、审批法定人数或第二人审批。
- AI/Service 主体可以在分配的执行范围内创建候选 Draft/Proposal，但不得冒充人类批准、拒绝或发布。
- 当前 Product 生命周期约束、不可变审批事实、Version/Hash/CAS 控制、事务锁和审计历史仍是强制要求。
- 当前源代码仍使用旧的 Project Lead / Project Approver 门禁。本文仅记录目标策略；实施需要单独的、有源代码证据支撑的任务和测试。

### 决策历史与取代关系

原始 PC-PROD-14A–14C 决策（有效 Product Member 审批）仍保留在历史记录中。它作为目标权限规则已被 Team-wide 协作取代。PC-PROD-14D 已解决为允许作者自行确认。PC-PROD-14E 已由 Team 成员资格作为唯一普通协作边界解决。PC-PROD-14F 仍是生命周期兼容性检查，而不是待 Owner 选择的策略。
