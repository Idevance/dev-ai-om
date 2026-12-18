# Idevance Team 范围协作实施计划 V1

- 状态：**已实施（Greenfield 直接实施，2026-12-09）；本节顶部状态段记录实施事实，正文保留原设计**
- 编制日期：2026-12-08
- 实施日期：2026-12-09（`Idevance/ai-pm` 分支 `feat/team-wide-collaboration-greenfield`，基线 `master@1e85c77d`）
- 实施报告：[TEAM-COLLAB Greenfield 实施报告 2026-12-09](../reviews/TEAM-COLLAB-GREENFIELD-IMPLEMENTATION-REPORT-2026-12-09.md)
- 策略基线：[Idevance AI 知识与访问基线 V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- 来源审计：[Team 范围访问缺口审计 V1](../audit/IDEVANCE-TEAM-WIDE-ACCESS-GAP-AUDIT-V1.md)
- 实施权威来源：Idevance/ai-pm

## 0. 实施记录（2026-12-09，Greenfield 直接实施）

> 2026-12-09，Owner 通过 TEAM-COLLAB-GREENFIELD-001 任务书，将本计划从仅设计状态转为直接实施。
> Greenfield 规则：没有历史生产数据——不推断历史归属、不做数据回填、不做双写、不保留旧权限兼容层/过渡开关；直接重构领域模型、数据库结构和 API 契约。

| 阶段 | 状态 | 实施事实 |
|---|---|---|
| Phase 0 源代码与 schema 对账 | 已完成 | 阶段 A 源代码审计以 `master@1e85c77d` 复核（DB/服务端授权矩阵/前端三路盘点）；确认 `core.project` 确实没有 `team_id`，`core.team/product` 确实没有复合锚点 |
| Phase 1 Project 所有权模型 | 已实施 | 迁移 `0063_team_project_ownership.sql`：`team_id NOT NULL` + 同 Tenant 复合外键 + Team/Product 复合锚点 + 索引；**无回填**（Greenfield 直接 NOT NULL，原 §3.2 存量对账流程废止） |
| Phase 2 共享 Team 授权原语 | 已实施 | `pm-application/src/authz.rs`：`CallerScope` + `project_visibility_predicate` + `ensure_active_human_team_member` / `is_project_team_owner`；约 40 处内联可见性 SQL 统一替换 |
| Phase 3 人类读取可见性 | 已实施 | Project 列表/详情/任务/Run/验收/客户/知识/检索全链采用 Team 口径（交互人类=owning Team 有效成员；api_key/client_credential/service=显式 project_member 行，Agent/Service 不继承） |
| Phase 4 人类知识写入/确认 | 已实施 | `approver.rs::ensure_governance_authorized` 统一改为 owning Team 有效人类成员（requirement/interaction/PC/ProjC 一处换闸，全链生效）；允许一人确认和作者自认；删除 `core.approver_grant` 表（迁移 0064）并删除 REST 接口 |
| Phase 5 KB Team 化存储迁移 | **未实施** | KB document/memory 保持项目绑定存储；读取/确认已随 Project owning Team 放开。Team-owned 存储迁移仍是独立任务（本批不静默重新解释 project_id） |
| Phase 6 AI 上下文与检索 | 已实施（授权面） | `retrieval/validator.rs` 按调用通道分流：AI 检索使用当前人类身份的 Team/Tenant 范围；跨域遍历边界不变 |
| Phase 7 Agent 隔离与 UI 简化 | 已实施 | MCP `ensure_member/authorize` 按通道分流（cpk 设备凭据保持显式成员行）；前端 Project 创建必须选择 Team、Product 创建向全体成员开放（创建者即 Owner）、移除 Approver/Member 读取门槛相关表述 |

验收矩阵（§5）的逐项落实位置见实施报告 §3/§4/§7；测试证据以实施报告 §7 为准。
**合并状态：未合并**——分支和 PR 等待 Owner 评审授权。

## 1. 目标

实施低摩擦的 Team 范围人类协作模型，而不构建细粒度 ACL 系统。

属于某个 Team 的人类用户，可以读取该 Team 拥有的所有 Products 和 Projects，并在其中进行普通协作。Product/Project 成员资格保留为责任归属和生命周期元数据，而不是日常访问控制。AI/Agent/Service 执行仍然具有明确范围，不能继承人类用户的广泛可见性。

本计划仅用于设计，不授权源代码变更、迁移、回填、部署或实时权限变更。

## 2. 目标所有权与访问模型

### 2.1 规范所有权

| 领域/对象 | 规范所有者 | 人类可见性 |
|---|---|---|
| Product | 一个 Team（`core.product.team_id`，已存在） | 该 Team 的有效人类成员 |
| Product Cognition | Product（`product_id`） | 继承所属 Product 的 Team |
| Project | 一个 Team（`core.project.team_id`，目标字段；检查的源代码中尚不存在） | 该 Team 的有效人类成员 |
| Project Cognition | Project（`project_id`） | 继承所属 Project 的 Team |
| KB Source / Document / Memory | Team（目标所有权范围） | 所属 Team 的有效人类成员 |
| Contract / Invoice / Payment | 所属业务 Team / 业务聚合 | 所属 Team 的有效人类成员 |
| ADR / Design / Requirement / Task | 根据父聚合归属 Product 或 Project 所属 Team | 所属 Team 的有效人类成员 |

Product–Project 链接仍然是多对多语义/业务关联。它们不会分配 Project 所有权、转移权威或授予访问权限。V1 中每个 Project 只有一个所属 Team。V1 不包含跨 Team 共享。

### 2.2 人类授权规则

对于普通读取、发现、协作和知识变更，服务端检查：

1. 已认证主体属于请求中的 Tenant；
2. 主体是有效人类；
3. 对象所属 Team 存在当前有效的 Team Member 记录；
4. 对象及其所属 Team 满足生命周期/Tenant 完整性约束。

对于普通知识协作和确认，Team Owner 与 Team Member 权限相同。Team Owner 保留 Team 成员管理和受保护 Team 操作权限，包括关闭/删除该 Team 所属的 Projects。Product Owner 保留 Product 生命周期职责；Product Member 仍是责任归属元数据，而不是访问门槛。Product–Project 链接不会转移 Project 生命周期权限。

普通人类读取或协作不需要 Project Member 或 Product Member 授权。普通 PC/KB 确认不引入逐对象 ACL、逐文档授权、逐关系边权限、Product 审批者授权、Project 审批者授权或法定人数要求。

### 2.3 正式知识确认

- 所属 Team 中的任何有效人类 Team Member 都可以批准/拒绝并发布普通 PC 变更。
- 所属 Team 中的任何有效人类 Team Member 都可以确认 ProjC revisions/publications、KB Document Revisions，并审核 KB Memories。
- 一次人类确认即足够；允许作者本人确认。
- 正式确认必须处于可信的交互式人类上下文中。API key、Agent、Runner 或 Service 身份不能冒充人类。
- 保留不可变决策、执行者/时间/原因、提案/内容哈希、expected-version 检查、CAS、锁、生命周期门槛以及 audit/outbox 事务。

### 2.4 Agent/Runner 访问

人类的 Team 范围访问不适用于 Agent：

- Agent/Runner 访问仍绑定于明确的 Project 分配、设备绑定、工具能力和执行授权。
- Agent 不能仅因其人类操作者属于某个 Team，就枚举同 Team 的其他 Projects。
- Agent 生成的 PC/KB 内容在由人类 Team Member 确认之前，仍然是草稿/提案。
- Service 凭据不能用作权限范围更广的检索主体。

## 3. Project 所属 Team 基础

### 3.1 必需的目标变更

检查过的 core.project schema 没有 team_id。它已经具有 `UNIQUE(tenant_id,id)`。目标模型中应增加一个规范的所属 Team 关系。同时，还要增加缺失的 Tenant 完整性复合锚点/外键：`core.team` 和 `core.product` 缺少 `UNIQUE(tenant_id,id)`；Product→Team、TeamMember→Team 和 ProductProjectLink→Product/Project 当前使用独立的单列外键，不能保证配对双方属于同一个 Tenant。

- 对有效 Project，core.project.team_id 必须存在。
- Team 和 Project 必须属于同一个 Tenant。
- Project 创建时分配所有权；只有通过明确的受保护所有权转移操作才能变更。
- 任何 Team Member 都可以编辑普通 Project 名称/描述；只有所属 Team 的 Owner 可以关闭/删除 Project。
- Project Member 行继续标识责任/分派关系；不决定读取可见性。
- Project 归档/删除不得抹去其所属 Team 的来源信息。

优先采用直接的 team_id 字段，而不是多对多 team_project ACL 表，因为 V1 需要一个所有者，而不是可配置的跨 Team 共享。

### 3.2 现有 Project 对账

不得根据第一个 Product 链接猜测所属 Team。

建议采用确定性映射：

1. 如果某个 Project 的所有有效 Product 链接都属于同一个 Team，则该 Team 是候选项。
2. 如果 Project 没有有效 Product 链接，或者关联的 Products 跨越多个 Teams，则不得推断所有权。
3. 如果只有一个明确无歧义的候选项，则准备带证据的拟议回填映射。
4. 有歧义或未关联的 Projects 需要人类 Owner 一次性映射。
5. 只有在映射报告经过评审并获得单独迁移授权后，才能执行回填。

关联到其他 Team 的 Products 的 Project 仍然只是关联关系；这不会授予该 Team 对 Project 的访问权。跨 Team 协作需要未来另行设计明确的共享机制，不属于 V1。

## 4. 实施阶段

### Phase 0 — 最新源代码与 schema 对账

- 重新读取当前 ai-pm 默认分支，并确定实际 HEAD SHA。
- 将静态审计与当前迁移、服务、路由、UI 和测试进行对账。
- 盘点每一处 Project 可见性检查，以及每一处 Product/Project 成员授权检查。
- 盘点所有 Team-owned 和 Project-owned 数据领域，包括 Design/ADR、Requirements、Tasks、Analysis 和交付。
- 在修改公共授权 helper 之前，先生成完整的消费者/测试矩阵。

退出条件：源代码审计是最新的，且所有授权消费者均已分类。

### Phase 1 — Project 所有权模型

- 为 Product、TeamMember、ProductMember 和 Product–Project link 增加 Team/Product 复合唯一锚点及同 Tenant 外键；复用 Project 现有的 `UNIQUE(tenant_id,id)` 和现有 ProjectMember 复合外键。
- 设计 Project team_id 字段、Tenant 复合外键和索引。
- 定义创建/转移/归档语义。
- 使用 [PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql](../audit/PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql) 为所有现有 Projects 生成 dry-run 所有权映射；该报告已准备，但尚未执行。
- 为现有 Team/Product/Link 行生成独立的同 Tenant 完整性报告。
- 在迁移前解决有歧义/未关联的 Projects。
- 增加 DB 完整性测试和迁移回滚策略。

退出条件：Project→Team 映射已评审，物理 schema/迁移设计已获批准。

### Phase 2 — 共享 Team 授权原语

- 增加一个服务端 helper，用于检查有效人类 Team 成员资格。
- 从权威聚合对象解析所有权，绝不能仅依赖客户端提供的 team_id。
- 从数据库检查主体类型/有效状态及成员资格。
- 将仅限 Team Owner 的受保护操作单独处理。
- 避免在每个领域复制相同的授权 SQL。

退出条件：公共授权契约和测试完成，但尚未迁移任何消费者。

### Phase 3 — 人类读取可见性

- Project 列表/详情/可见性对人类调用者使用所属 Team 成员资格。
- Project 普通元数据编辑使用所属 Team 成员资格；关闭/删除使用所属 Team Owner，而不是关联 Product Owner。
- PC 读取使用 Product 所属 Team。
- ProjC 读取使用 Project 所属 Team。
- KB document/memory 读取使用 KB 所属 Team。
- 检索、可视化、跨领域引用解析和搜索在每一跳都应用 Team 边界。
- 在存在对象时可能泄露信息的场景中，保留 not-found 语义。

退出条件：人类 Team Member 可以读取该 Team 拥有的所有 Products/Projects/知识，其他 Team/Tenant 则不能。

### Phase 4 — 人类知识写入/确认

- PC 提案审批/拒绝/发布使用所属 Team 人类成员资格。
- ProjC 提案审批/拒绝/发布使用 Project 所属 Team 人类成员资格。
- KB Document 确认和 Memory 审核使用所属 Team 人类成员资格。
- 允许作者本人确认；一次人类确认即可；不需要审批授权记录/法定人数。
- 保留正式人类交互上下文、生命周期规则、提案/版本哈希、CAS、锁和审计。
- Product 生命周期和 Team 受保护操作继续由各自现有所有者负责。

退出条件：一个人类 Team Member 无需 Product/Project 授权即可完成普通 PC/ProjC/KB 知识发布；Agent/Service 不能确认。

### Phase 5 — KB Team 所有权与 Project 关联

在检查过的 schema 中，当前 KB Document 和 Memory 行仍绑定 Project。目标设计应当：

- 使 Source、Document 和 Memory 归 Team 所有；
- 将可选 Project 关联保留为使用情况/来源信息/上下文；
- 允许同一个 Team 中的多个 Projects 复用一项知识资产；
- 保留不可变修订和仅正式发布内容可参与检索的规则；
- 保留现有来源引用和修订历史。

此阶段需要单独进行逐表迁移和检索影响设计。不得悄悄将当前 project_id 重新解释为 team_id。

### Phase 6 — AI 上下文与检索

- 使用明确的 tenant、所属 Team、可选 Product 和绑定 Project 维度组装上下文。
- PC 检索按 tenant_id + product_id 过滤，并验证 Product 所属 Team。
- ProjC 检索按 tenant_id + project_id 过滤，并验证 Project 所属 Team。
- KB 检索遵循 Team-owned KB 策略，并包含来源/修订/权威性证据。
- 跨领域遍历在每一跳保留类型化所有者、tenant、Team、修订和发布状态。
- Contracts/invoices/payments 仍然是结构化业务记录；KB 提供来源文档/证据。
- ADR 检索返回同期决策理由；如果缺少历史上下文，应明确标记，而不是编造。

退出条件：AI Knowledge and Access Baseline 中的验收场景端到端通过，并附有证据引用。

### Phase 7 — Agent 隔离与 UI 简化

- 证明 Agent/Runner 不能继承 Team 范围的人类访问权限。
- 明确保留设备/Project 绑定和 task/run 授权。
- 从知识导航中移除日常人类 Project/Product 成员资格提示。
- 允许任何有效人类 Team Member 创建 Projects 和 Products；创建者成为初始责任/生命周期负责人。
- 允许任何有效人类 Team Member 创建/撤销同 Team 的 Product–Project 链接；保留审计/历史，并在 V1 禁止跨 Team 链接。
- 保留用于所有权、责任归属和任务分派的成员管理 UI。
- 保留 Team Owner 对 Team 管理、Project 关闭/删除和受保护所有权转移的控制。
- 保留 Product Owner 对 Product 生命周期转换的控制。

退出条件：普通人类协作足够简单，同时 Agent 范围和受保护操作仍得到强制执行。

## 5. 最低验收矩阵

| 场景 | 预期结果 |
|---|---|
| 人类 Team Member 在没有 Project Member 行的情况下读取同 Team 拥有的另一个 Project | 允许 |
| 人类 Team Member 在没有 Product Member 行的情况下读取同 Team 拥有的 Product PC | 允许 |
| 人类 Team Member 在没有 Project Member 行的情况下读取同 Team 所属 Project 的 ProjC | 允许 |
| 人类 Team Member 确认自己的 PC 提案 | 允许；记录不可变的人类决策 |
| 人类 Team Member 编辑 Project 名称/描述 | 允许 |
| 人类 Team Member 关闭/删除 Project | 拒绝；必须由所属 Team Owner 执行 |
| 关联 Product 的 Product Owner 关闭另一个所属 Team 的 Project | 拒绝；链接不代表权限 |
| 人类 Team Member 确认 KB Document Revision / 审核 KB Memory | 允许；保留审计和 CAS |
| 同一 Tenant 中另一个 Team 的有效人类读取私有 Team 数据 | 拒绝 |
| 来自另一个 Tenant 的主体读取数据 | 拒绝 |
| 无效人类主体尝试读取/写入 | 拒绝 |
| 被分配到 Project A 的 Agent 尝试枚举同 Team 的 Project B | 拒绝 |
| Agent 尝试正式确认 PC/ProjC/KB | 拒绝 |
| 并发确认期间移除 Team Member | 串行化；被移除成员不能提交之后的确认 |
| Project 的 Product-Team 回填候选项存在歧义 | 不自动映射；要求明确对账 |

## 6. 风险与防护措施

- **缺少 Project 所属 Team：** 最大的前置条件；在每个有效 Project 都有经过验证的 Team Owner 之前，不得启用广泛的 Project 读取权限。
- **跨 Team Product–Project 链接：** 关联不得变成隐式数据共享授权。
- **授权快照过期：** 正式确认和受保护写入必须在事务内部重新检查 Team 成员资格。
- **Agent 权限扩张：** 在应用层和 API 层都要分离人类读取策略与 Agent 执行策略。
- **KB 迁移：** 保留不可变修订、文档身份、证据和检索权威；避免破坏性原地重新解释。
- **历史审批语义：** 保留原始审批者身份和决策事实；不得将历史 Project 审批改写为 Team 审批。
- **Product 生命周期：** 广泛知识协作不得绕过 Product 废弃/暂停或 Team 所有权控制。

## 7. 明确不构成授权

本计划不授权：

- DDL/DML、回填或数据迁移；
- 修改 PC/ProjC/KB 或 Project 授权代码；
- 修改 Product/Project 成员记录；
- 修改 API、UI、检索或事件契约；
- 部署、发布或实时权限变更。

每个实施阶段都需要单独定义范围的任务、最新源代码审计和明确的执行授权。本计划的目的，是让这些工作简单、有序且可审计。
