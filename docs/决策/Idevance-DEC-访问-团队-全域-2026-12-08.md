# IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08 — 团队全域协作与 Project 归属

- 状态：**Owner 指定的目标决策**
- 决策日期：2026-12-08
- 范围：人类协作、Product/Project 归属、PC/ProjC/KB 访问，以及 Product–Project 关联维护
- 取代：下文明确列出的早期 P4-01 / P4-02 / PA 仅基于成员身份的访问假设
- 实施：尚未获得授权

## 1. 背景

Owner 提出的最低产品要求：

1. 能够向 LLM 查询当前 Product/Project 状态和业务记录，包括合同 ↔ 发票等关系。
2. 能够询问某项架构决策在其 ADR 编写时为何作出。
3. 权限应尽可能宽松、简单，以适应小型 AI 开发团队。避免复杂授权和频繁的人工授权操作。

此前的实现方向逐渐累积了 Product 成员、Project 成员、Product Owner、Project 生命周期经理、Product–Project 双侧授权以及 Project 审批人门禁。这些门禁基于早期对 Product 敏感性和 Product/Project 独立边界的假设而设计。它们带来了日常管理负担，与 Owner 当前要求的低摩擦协作模式冲突。

本决策改变目标策略，但不改写此前决策为何作出的历史记录。

## 2. 决策

### 2.1 Team 是普通人类协作边界

- 具有当前有效 `core.team_member` 记录的活跃人类主体，可以读取并在普通协作范围内访问该 Team 拥有的全部 Product 和 Project。
- 对普通协作和知识确认而言，Team Owner 与 Team Member 具有同等权限。
- Product Member 和 Project Member 记录继续作为职责、归属、分配和报告元数据保留；它们不再是日常读取 ACL，也不是普通 PC/ProjC/KB 协作的前置条件。
- 普通协作不引入逐对象 ACL、逐文档授权、逐关系边授权、逐 Product 审批人授权、逐 Project 审批人授权或审批人数门槛。

### 2.2 Product 和 Project 创建

- 任意活跃的人类 Team Member 均可在明确指定的 Team 上下文中创建 Product 或 Project。
- 创建者分别成为初始 Product Owner 或 Project 责任 Owner。该 Owner 记录属于职责/生命周期元数据，不是访问授权。
- 属于多个 Team 的人类用户创建 Product 或 Project 时，必须明确选择 Team。
- Product Owner 保留 Product 生命周期职责。
- Team Owner 保留 Team 管理及受保护的 Team 操作权限，包括关闭/删除 Project 和转移 Project 归属。

### 2.3 Project 归属

- V1 中每个 Project 恰好归属于一个 Team。
- 增加 `core.project.team_id` 作为规范归属关系。
- `core.project` 已有 `UNIQUE(tenant_id,id)`；添加同 Tenant 外键前，`core.team` 和 `core.product` 需要复合键 `(tenant_id,id)` 锚点。
- 运行时不得根据 Product–Project 关联推断 Project 归属。
- Product–Project 关联表达语义/业务关联，不代表归属、读取授权或权力委托。
- 跨 Team 共享和跨 Team Product–Project 关联不纳入 V1。

### 2.4 Product–Project 关联维护

- 共同归属 Team 中的任意活跃人类 Team Member，均可创建或撤销同 Team、同 Tenant 的 Product–Project 关联。
- 早期双重授权交集规则（Product Owner ∪ Tenant 管理员）∧（Project Owner ∪ Tenant 管理员）对普通关联维护不再适用。
- 保留 active/withdrawn 历史、不可变关联身份、Product 生命周期检查、同 Team 校验和审计。
- 新的 Project 来源 Product 实现/证据声明必须存在 active 关联；但 Team Member 读取 Product PC 不以该关联为前提。

### 2.5 Project 生命周期与普通元数据

- 任意活跃人类 Team Member 均可编辑普通 Project 元数据，例如名称和描述。
- 只有 Project 所属 Team 的 Team Owner 可以关闭或删除 Project。
- 已关联 Product 的 Product Owner 不会因此获得 Project 关闭/删除权限。
- Product 生命周期转换仍受 Product Owner 保护。
- Team 成员管理、Team 归属转移、凭据/密钥、外部共享和破坏性操作仍属于受保护操作。

### 2.6 正式知识确认

- 所属 Team 的任意活跃人类 Team Member 均可确认/发布普通 PC、ProjC 和 KB 知识。
- 一名人类确认即可；允许作者自行确认。
- AI/Agent/Service 主体可以在明确的执行范围内准备草稿和提案，但不能执行人类确认，也不能冒充人类。
- 保留人类身份、执行者/时间/原因、来源与修订溯源、不可变决策、CAS/预期版本校验、事务锁以及审计/outbox 行为。

### 2.7 Agent 隔离

- Team 全域可见性仅适用于人类协作策略。
- Agent/Runner 访问仍必须明确绑定 Project 分配、设备绑定、工具能力和执行授权。
- 被分配到 Project A 的 Agent，不能仅因其人类操作者属于同一 Team，就枚举 Project B。
- Service 凭据不得扩大检索范围，使其超出已认证调用方的 Team/Tenant 范围。

## 3. 明确取代的早期决策

| 早期规则/设计 | 新目标规则 |
|---|---|
| Product 列表/资料受 Product Member 或 Product Owner 限制 | 所有活跃人类 Team Member 均可读取 Team 拥有的 Product |
| 只有 Team Owner 可以创建 Product | 任意活跃人类 Team Member 均可创建；创建者成为初始 Product Owner |
| 读取 Project 必须是 Project Member | 所属 Team 的任意活跃人类 Team Member 均可读取 |
| 使用 Project Owner/Member 角色作为普通访问门禁 | Project 成员身份仅作为职责/分配元数据 |
| 创建 Project 时不要求 Team 上下文 | 创建 Project 必须明确指定归属 Team |
| Project 关闭/删除和元数据编辑由关联 Product Owner 控制 | 关闭/删除由 Team Owner 保护；普通元数据可由任意 Team Member 编辑 |
| 修改 Product–Project 关联需要 Product/Project 双 Owner 授权交集 | 共同归属 Team 的任意 Team Member 均可维护同 Team 关联 |
| 普通认知操作需要 Product Member / Project Lead / Project Approver 门禁 | 所属 Team 的人类成员身份已足够 |
| 逐 Product / 逐 Project 的读取授权或审批人授权 | 不属于 V1 普通协作模型 |

历史决策文档保持原样，作为此前策略的证据。本记录是上述被取代事项的当前目标权威来源。

## 4. 理由

1. **符合 Owner 的实际使用方式。** Owner 希望向 LLM 查询整个 Product 和 Project 环境，而不是反复确认哪个 Product 或 Project 成员身份允许访问。
2. **消除重复授权状态。** 自动将每位 Team Member 添加为每个 Product/Project 的成员会产生大量成员记录和同步问题。Team 成员身份应成为普通人类协作的单一来源。
3. **保持归属与访问的区分。** Product Owner 和 Team Owner 对生命周期及受保护操作仍有明确职责，但不再限制普通知识访问。
4. **保留真正的安全边界。** Tenant 和 Team 隔离仍然有效。Agent 执行仍明确绑定 Project。凭据、外部共享、破坏性操作和正式人类决策仍受控制。
5. **降低策略与实现复杂度。** 一次 Team 成员校验即可替代多种日常角色/授权组合。
6. **使跨领域检索保持一致。** 人类 Team Member 可以沿着有类型的 Product、Project、PC、ProjC 和 KB 引用进行检索，同时每个引用仍保留其 Owner 和来源信息。

## 5. 已考虑的替代方案

### A. 保留 Product/Project 成员门禁

V1 不采用。它会保留当前管理摩擦，无法满足 LLM 全域理解的需求。

### B. 将 Team 成员身份自动物化为 Product/Project 成员记录

不采用。它会重复存储同一授权事实；Team 成员变更时会造成大量记录变动，并在成员移除后产生访问残留风险。

### C. 增加 Team-to-Project 多对多 ACL 或逐对象 ACL 系统

V1 不采用。所需模型是每个 Project 归属一个 Team，而不是可配置的共享访问。若未来出现明确场景，再单独设计跨 Team 共享。

### D. 允许 Agent 与人类一样获得 Team 全域访问

不采用。人类协作和机器执行属于不同信任域。Agent/Runner 权限仍需明确限定范围。

## 6. 后果与实施前置条件

- 增加 `core.project.team_id`；经明确归属对账后为所有现有 Project 回填，再施加 NOT NULL。
- 增加缺失的 Tenant 完整性复合键/外键：`core.team` 和 `core.product` 需要 `(tenant_id,id)` 唯一键；TeamMember、Product、ProductMember 和 Product–Project 关联需要同 Tenant 复合外键约束。`core.project` 已有 `(tenant_id,id)`。
- 在 DDL 之前生成只读 Project 归属候选报告，以及独立的同 Tenant 完整性报告。
- 更新 Product 列表/资料、Product 创建、Project 创建、Project 可见性、Project 生命周期、Product–Project 关联处理器、PC/ProjC/KB 授权、检索和 UI。
- Project 关闭/删除继续限定为 Team Owner；Product 生命周期继续限定为 Product Owner。
- 增加 Team 全域人类访问、跨 Team 拒绝、跨 Tenant 拒绝、Agent 隔离、自我确认和并发撤销成员身份等测试。
- 保留所有历史 Owner/审批/关联决策和审计事件；不得改写历史执行者或决策。

## 7. 已知来源缺口

在源提交 `1e85c77d75cf145838f1068f3c1850fe07261f3d` 上进行的静态源代码审计发现：

- `core.project` 没有 `team_id`；但它已经具有 `UNIQUE(tenant_id,id)`。
- `core.team` 和 `core.product` 缺少复合 `(tenant_id,id)` 唯一锚点。
- Product/Team/Link 外键是分离的单列关系，而不是同 Tenant 复合关系。
- Product 列表/资料目前通过 Product Member 记录限制普通 Team Member；Product 创建目前仅允许 Team Owner。
- Project 创建目前没有 Team 上下文；Project 可见性要求 Project Member 身份。
- Project 关闭/删除和基本信息更新目前使用关联 Product Owner 作为生命周期管理者。
- PC/ProjC/KB 正式操作和读取路径仍存在更严格的 Project/Product 成员或审批人校验。
- 来源代码使用 `ai.project_agent_member` 进行明确的 Agent 分配；必须保留这一边界。

## 8. 非授权声明

本文件仅是目标策略决策和设计权威，不授权实时数据库盘点、DDL/DML、数据回填、源代码/API/UI 变更、权限推广、发布或部署。上述工作均须另行明确实施授权，并重新审查最新源代码/运行时状态。
