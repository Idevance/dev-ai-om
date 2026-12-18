# Idevance 团队全域访问缺口审计 V1

- 状态：**静态源码审计已完成；目标策略已定义；未授权实施**
- 编制日期：2026-12-08
- 仓库：Idevance/ai-pm
- 检查的源码基线：`1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 策略权威：[Idevance AI 知识与访问基线 V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- 范围：Team / Product / Project / PC / ProjC / KB 的人类访问和正式知识确认
- 方法：仅检查仓库源码、migrations 和文档；未检查实时数据库或运行时

## 1. 执行结论

当前实现明显比 Owner 希望的低摩擦协作模型更严格。

建议的目标是**Team 范围的人类协作**：

- 任何具有当前有效 Team Member 记录且 principal 处于 active 状态的人类主体，都可以读取并在 Team 的 Products、Projects、PC、ProjC 和 KB 资产范围内进行常规协作。
- Product Member 和 Project Member 记录仍可用于所有权、责任、分配和报告，但不再作为日常读取 ACL 或知识确认前置条件。
- 一名 active 人类 Team Member 即可确认/发布普通 PC、ProjC 和 KB 知识；允许作者自行确认。
- AI/Agent/Service 主体可以在其明确的执行范围内准备草稿/提案，但不能执行正式的人类确认。
- Team Owner 保留 Team 管理和受保护操作权限；在普通知识协作方面，Team Owner 与 Team Member 平等。
- Tenant 和 Team 隔离仍为强制要求。Agent 执行权限不会继承人类的 Team 全域可见性。

**重要的所有权关联缺失：** 被检查的 `core.project` Schema 没有 `team_id`。`core.product` 由 Team 所有，但 Project 访问当前仍基于 Project Member。因此，Team 范围的 Project 可见性模型需要明确的 Project-to-Team 所有权关联。建议在目标模型中为每个 Project 增加一个 owning `team_id`，而不是从 Product–Project links 推导所有权，也不要增加复杂的共享访问 ACL。

## 2. 来源基线与证据

以下所有源码引用均固定到已检查的 commit，不代表未检查的后续修订。

### 2.1 Team 和 Product 成员关系

- Migration `0038_org_model_phase1.sql` 创建 `core.team`、`core.team_member`、`core.product` 和 `core.product_project_link`。
- `core.team_member` 角色为 owner 和 member；Team Owner 与 Team Member 是 Team 级成员事实。`core.team_member` 当前分别具有指向 Team 和 Tenant 的 FK，而不是复合 `(tenant_id, team_id)` FK。
- `core.team` 在 migration 0038 中仅有以 `id` 为主键，没有 `UNIQUE(tenant_id,id)`。
- `core.product` 要求 `team_id` 和 `tenant_id`，但 Team 与 Tenant 是两个独立 FK；它没有复合 `(tenant_id,id)` 唯一 key，也没有指向 Team 的复合 `(tenant_id,team_id)` FK。
- squash 后的基线中，`core.project` 已有 `UNIQUE(tenant_id,id)`，因此 Project 引用所需的这一前置条件已满足。
- Migration `0040_product_membership.sql` 创建独立的 `core.product_member`，角色为 owner/member；migration 注释明确指出 Team Member 不会自动成为 Product Member。该表同样分别引用 Product/Tenant，没有同 Tenant 复合 FK。
- `core.product_project_link` 是多对多关系并保存 `tenant_id`，但被检查 migration 中的独立外键本身不能证明 Product/Project 所有权在同 Tenant 下保持复合一致性。实施前必须结合全部约束/trigger 重新核验。这也不会使 Project 所有权自动成为 Team 所有的概念。
- Product application service 注释指出，创建 Product 仅允许 Team Owner；Product list/profile 仍将普通 Team Member 限制为只能访问有 Product Member 记录的 Product。这直接偏离 Team 全域读取/协作目标。目标策略：任何 active 人类 Team Member 都可以创建 Product，并成为其初始 Product Owner；Product Owner/Member 保留为生命周期/责任元数据，而非日常读取门禁。

来源：
- [0038 组织模型](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0038_org_model_phase1.sql)
- [0040 Product 成员关系](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0040_product_membership.sql)
- [Product application service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/product.rs)

### 2.2 Project 所有权与可见性

- 被检查的 `core.project` 基线列包括 `tenant_id`、`customer_id`、`code`、`name`、`status` 和 revision/timestamps；没有 `team_id`。它已有 `UNIQUE(tenant_id,id)`。
- `core.project_member` 保留一个包含 Agent 角色字符串的旧 role CHECK，但当前 bootstrap 只在其中写入人类 owner 记录，并将 Agent 执行分配写入 `ai.project_agent_member`。
- `apps/pm-api/src/support.rs::project_visible` 通过 join `core.project` 和 `core.project_member` 检查可见性；同 Tenant 中没有 Project Member 记录的人类主体会得到 not-found 语义。
- `crates/pm-application/src/project_member.rs` 要求被授予 Project membership 的人类目标，必须先是该 Tenant 中某个 Team 的成员。这验证的是被授予资格，并不会自动使所有 Team Member 都成为每个 Project 的成员。
- 因此，Team membership 当前只是被授予 Project membership 的前置条件，并不是 Project 可见性规则本身。
- `bootstrap_inner` 当前只根据 `tenant_id` 创建 Project，没有 Team 上下文；它将调用者插入为 Project `owner`，并单独配置 Agent assignments。目标创建流程必须要求显式 Team 上下文，并验证创建者的 Team membership。任何 Team Member 都可以创建；创建者仍是责任 Owner，而不是读取 ACL。

来源：
- [0001 基线中的 Project Schema](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [Project 可见性 helper](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/support.rs)
- [Project member application service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_member.rs)

### 2.3 Product Cognition 正式治理

- `crates/pm-application/src/pc/mod.rs::ensure_formal_authorized` 首先检查 `core.principal.kind='human'`。
- 随后委托给 `ensure_governance_authorized(pool, project_id, principal_id)`。
- `crates/pm-application/src/approver.rs::ensure_governance_authorized` 授权给 Project Lead（`core.project_member.role='owner'`）或同一 Project 中 active 的 `core.approver_grant` 记录。
- 该 helper 按 Project 范围限定，与已批准的目标 Product 范围 PC Owner 身份，以及新的 Team 全域人类协作策略不兼容。
- PC proposal/approval/publication 生命周期及 hash/CAS/locking 保护已经存在；替换访问资格条件时应保留这些保护。

来源：
- [PC 正式授权](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/mod.rs)
- [Project approver 授权](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/approver.rs)

### 2.4 Project Cognition 正式治理

- `crates/pm-application/src/projc/mod.rs::ensure_formal_authorized` 使用相同的人类主体检查，再加 Project Lead / Project Approver 门禁。
- 这与当前 Project 范围 ProjC Owner 模型一致，但对于目标 Team 全域人类协作规则而言过于严格。
- ProjC 必须继续由 Project 所有；Team 范围访问扩大改变的是谁可以读取/确认普通知识，而不是 ProjC 断言的语义所有者。

来源：
- [ProjC 正式授权](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/mod.rs)

### 2.5 KB Document 确认与读取可见性

- `apps/pm-api/src/kb_memory_api.rs::confirm_document_revision` 要求 Project query context，并调用强制 Project 可见性的 scope helper。
- `crates/pm-application/src/kb_service/document.rs::confirm_revision` 要求 `auth_mode='interactive'`、人类主体、active/writable Project，以及 `project_id` 与请求匹配的 Document/Revision 对。
- 当前代码注释明确说明需要 Project Member；不要求 Project Lead 或 Approver Grant。
- Document list/detail 同样按 Project 范围限定，并记载为 Project Member 可读。
- 目标策略是所属 Team 中任何 active 人类 Team Member 均可访问，不要求 Project Member，也不要求第二人确认。当前实现未达到该目标。

来源：
- [KB document API](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/kb_memory_api.rs)
- [KB document confirmation service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/document.rs)

### 2.6 KB Memory review

- `apps/pm-api/src/knowledge_services.rs::k4_review_memory` 要求 `project_id`，并调用要求 Project 可见性的共享 guard。
- KB service port 将调用方 Tenant、Project 和审计 Actor 绑定在一起。
- `crates/pm-application/src/kb_service/memory.rs::review` 要求人类主体、可写 Project 和 CAS/current-pending-revision 检查。在被检查的 service 中，它没有额外增加 Project Lead / Approver Grant 门禁。
- 因此，当前 Memory review 仅限人类，但仍受 route 的 Project Member 可见性约束。
- 目标 Team 全域访问应移除 Project Member 前置条件，同时保留仅限人类的 review、CAS、pending-revision 检查和审计。

来源：
- [KB/PC service routes 和 K4 review](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/knowledge_services.rs)
- [KB memory review service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/memory.rs)
- [KB service port](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/port.rs)

## 3. 缺口矩阵

| 领域 | 当前源码行为 | 目标策略 | 缺口 |
|---|---|---|---|
| Team membership | `core.team_member` 是权威 Team membership；Owner/Member 两种角色 | 两种角色拥有平等的日常协作权限 | 需要小幅策略对齐 |
| Product read | Product list/profile 将 Team Member 限制为只能访问 Product Member 记录；Team Owner 有更广的列表访问 | 所属 Team 的人类成员可读取该 Team 的所有 Product | 移除 Product Member 作为日常读取门禁 |
| Product create | 仅 Team Owner 可创建；创建者可指定首位 Product Owner | 任何 active 人类 Team Member 都可创建；创建者成为初始 Product Owner | 简化 Team Owner 独占流程，同时保留生命周期 Owner |
| Product–Project link | 当前 P4-02 设计要求 Product 侧和 Project 侧写入权限交集 | 共享所属 Team 的任何 active 人类 Team Member 都可创建/撤销同 Team 关联 | 以新规则取代双 Owner 权限交集；保留同 Team 完整性和关联历史 |
| Project lifecycle | 根据 DR-PA-05，关闭/删除/基本信息变更由关联 Product Owner 控制 | 关闭/删除由 Team Owner 控制；普通名称/描述编辑由任意 Team Member 控制 | 将 Project 生命周期权威转到其所属 Team；Product link 不是授权边 |
| Project ownership | `core.project` 没有 `team_id`；通过 Project Member 控制可见性 | 一个 owning Team；Team Member 可读取其所有 Project | **缺少 Team→Project 所有关联** |
| Tenant integrity | Team/Product/Link 关系使用独立单列 FK；Project 已有 `UNIQUE(tenant_id,id)` | 复合 FK 强制 Team/Product/Project/Link 属于同一 Tenant | 增加 Team/Product 复合唯一 key 和复合 FK；先对账现有违规数据 |
| Project read | 要求 `core.project_member` | 所属 Team membership 即足够 | 替换日常 Project Member 可见性门禁 |
| PC approval/publication | Human + Project Lead 或 Project Approver | 人类 Team Member；一次确认；允许作者自行确认 | 用所属 Team membership 替换 Project 范围 A3 门禁 |
| ProjC approval/publication | Human + Project Lead 或 Project Approver | 所属 Project Team 的人类 Team Member；一次确认 | 替换 Project 范围 A3 门禁 |
| KB Document read | 通过 `project_id` 要求 Project Member | 所属 Team 的人类 Team Member | 需要 Team 所有权和可见性路径 |
| KB Document confirmation | Interactive human + Project Member + writable Project | 人类 Team Member；一次确认；允许作者确认 | 替换 Project Member 门禁；保留人类和生命周期检查 |
| KB Memory review | Human + Project 可见 route + CAS | 人类 Team Member；一次确认；允许作者确认 | 替换 route Project visibility 门禁；保留 CAS |
| Agent/Service | 显式 Project/client auth 和 capability gates | 继续显式绑定 Project；不得继承 Team 全域权限 | 保留并测试隔离 |
| Tenant/Team isolation | 领域行上有 Tenant 检查；存在 Team membership | Tenant 和 owning-Team 边界 | 增加一致的 Team 所有权检查 |

## 4. 推荐的目标访问模型

### 4.1 Team 作为普通人类协作边界

- V1 中每个 Project 恰好有一个 owning Team。当前 Team Schema 没有 Team 生命周期/status 列；membership 有效性由当前 `team_member` 行和 `principal.is_active` 表示。
- 每个 Product 已有一个 owning Team，但当前 Schema 没有通过复合 FK 强制 `product.tenant_id = team.tenant_id`。
- PC 继承其 Product 的 Team 访问边界。
- ProjC 继承其 Project 的 Team 访问边界。
- KB Source/Document/Memory 以 Team 为目标所有权；Project 关联表示使用/溯源，而不是 ACL。
- Active 人类 Team Member 可以读取并常规协作该 Team 所有 Products 和 Projects。
- Team Owner 和 Team Member 拥有平等的普通知识协作与确认权。
- Product Member 和 Project Member 记录继续用于责任、分配、报告和聚合对象特定的生命周期语义，而非日常读取 ACL。

**Project-Team 所有权建议：** 为 `core.project` 增加必填 `team_id`（并保证同 Tenant 复合完整性），作为规范 owning Team。当前 Project Schema 没有此字段。回填前必须对现有 Project 做一次性所有权对账：仅当所有关联 Product Owner 都解析到同一个 Team 时，才可使用 Product links 推导；否则不得猜测，必须要求 Owner 明确映射。不得根据遍历时碰巧遇到的某条 Product link 推断 Project 所有权。Product–Project link 仍是业务关联，本身不授予访问权限。跨 Team 共享不属于 V1；只有出现明确需求时才可后续增加。

### 4.2 普通知识确认

- 所属 Team 中任何 active 人类 Team Member 都可以审批/拒绝并发布普通 PC 变更。
- 所属 Team 中任何 active 人类 Team Member 都可以确认 ProjC revisions/publications、KB Document Revisions，并 review KB Memories。
- 一次人工确认即可。
- 同一人可以编写并确认提案；V1 不要求第二人审批。
- 这些普通知识操作不要求 Product 专属 approver grant、Project approver grant、委派 reviewer grant 或 quorum。
- 保留不可变决策事实、Actor/时间/理由、来源修订/hash、乐观并发/CAS、事务锁、生命周期门禁和审计。

### 4.3 AI 与 Agent 边界

- AI/Agent/Service 可以在明确分配的执行范围内起草、分析和提交候选提案。
- AI/Agent/Service 不能执行正式人工确认、以人类身份发布，或伪造人类交互上下文。
- 人类 Team Member 的广泛可见性不会转移给 Agent。Agent/Runner 访问仍绑定显式 Project assignment、设备绑定和 tool capabilities。
- 不得使用 Service identity 将检索范围扩大到已认证人类的 Team/Tenant 上下文之外。

### 4.4 受保护操作

保留小范围受保护操作：
- Team membership/ownership 管理。
- Tenant/Team 所有权转移和 Tenant 删除。
- 凭据、secrets、集成/安全配置。
- 外部共享和破坏性/不可逆操作。

不要为了普通协作而增加 object-level ACL、per-document grants、per-edge permissions 或 per-Project approver grants。

## 5. 实施顺序建议

1. **所有权基础：** 定义 Project owning Team（`core.project.team_id`）、Team/Product/Project/Link 的同 Tenant 复合 keys/FKs，以及一次性映射/回填计划。明确 Project 创建、转移和归档与 Team 所有权的关系。只读映射查询已准备在 [PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql](PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql)，但尚未运行。
2. **共享授权 helper：** 建立一个用于 active human access 的 Team membership 检查，依据 `core.team_member`、active principal 和 Tenant/Team 所有权校验。不要依赖过期的 token role claims。
3. **人类读取路径：** 更新 Project visibility、Project lists、PC/ProjC reads、KB document/memory reads 和跨领域检索，使用 owning-Team membership。
4. **正式知识路径：** 更新 PC approval/publication、ProjC approval/publication、KB document confirmation 和 memory review，使用相同的 Team human gate。保留仅限人类的交互、生命周期和并发控制。
5. **Agent 隔离：** 即使人类 Team Member 可以查看 Team 的所有 Project，也必须证明 Agent/Runner 的检索和写入仍限制在显式 Project assignment 内。
6. **UI 简化：** 从普通人类知识导航中移除日常 Product/Project membership 提示；保留 membership 视图用于所有权/责任管理。
7. **回归与安全测试：** Team Member 可读取同 Team 的另一个 Project；同 Tenant 但不同 Team 的外部成员不可读取；inactive principal 或缺失/已撤销 Team Member 行必须拒绝；Agent 不得继承 Team 可见性；跨 Tenant 引用必须拒绝；任意 Team Member 可以确认；AI 不可确认；作者自我确认有效；CAS/竞态保护仍然存在。

## 6. 新核验的实现细节

- `core.project` 已在 `migrations/0001_baseline.sql` 中有 `UNIQUE(tenant_id,id)`；不得重复添加约束。
- `core.team` 和 `core.product` 当前缺少 `UNIQUE(tenant_id,id)` 复合锚点。
- `core.product` 对 `team_id` 和 `tenant_id` 使用独立 FK；`core.team_member` 同样使用独立 Team/Tenant FK。
- `core.product_project_link` 使用独立 Product/Project/Tenant FK。Migration 0047 通过 `withdrawn_at` 记录活动关联历史；dry-run 所有权证据必须忽略已撤销的关联行。
- 当前 Product listing/profile 比 Team 全域策略更严格：普通 Team Member 只能看到 Product Members；Team Owner 有更广的列表路径。必须与 Project visibility 一并修改。
- `bootstrap_inner` 接收 `tenant_id` 而非 `team_id`；它将调用者写为 Project owner，并通过 `ai.project_agent_member` 处理 Agent assignments。创建时必须显式指定新的 Team Owner。
- P4-02 曾为 link 变更冻结 Product Owner/Project Owner 双方权限交集。新的 Team 全域协作方向取代普通同 Team 关联变更的该授权规则；仍须保留同 Team 校验、活动关联生命周期、不可变历史和审计。
- 现有 Project close/delete 和基本信息更新 guard 使用关联 Product 的 Owners（`is_project_lifecycle_manager`）。目标策略：Team Owner 是受保护 Project 生命周期操作的权威；任何 Team Member 都可以编辑普通 Project 元数据。Product–Project link 不得转移 Project 生命周期权限。

## 7. 非目标与限制

- 本文是静态源码审计和目标策略提案。未查询实时数据库。
- 本审计不授权 migration、backfill、Schema 变更、API/代码变更、运行时权限变更或部署。SQL 报告已准备，但尚未执行。
- 所有发现均以固定源码 SHA 为基线。实施前必须重新检查默认分支。
- 本审计不定义跨 Team 共享。V1 中每个 Project 和 Product 只有一个 owning Team。
- Product 生命周期所有权仍与普通 PC 知识确认相互独立。
