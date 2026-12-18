# PC↔ProjC \`implements\` 端点闭环契约 V1

- 日期：2026-12-16
- 状态：**Owner 已批准的设计契约 — 2026-12-16 已批准；实施仍需单独授权**
- 上级基线：[产品认知上下文与引用契约 V1.1](PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md)
- 数据模型：[Product 范围 PC 数据模型 V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
- 触发评审：[PC-PROD-13 implements 跨领域闭环评审](../governance/reviews/PC-PROD-13-IMPLEMENTS-CROSS-DOMAIN-CLOSURE-REVIEW-2026-12-16.md)
- 已审查源码：\`Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42\`
- Owner 决策跟踪：[PC↔ProjC implements 端点闭环 — Owner 决策记录](../governance/decisions/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)（**Owner 已批准；D-1 至 D-5 于 2026-12-16 批准**）

> 本文定义 Owner 已批准的逻辑契约，用于将 ProjC 的 \`implements\` 关系闭环到 Product 范围的 PC。D-1 至 D-5 已于 2026-12-16 明确批准，并记录在关联的 Owner 决策记录中。该批准不授权 API/Schema/服务/迁移变更、历史数据迁移、生产回填或切换。对于固定源码中尚未验证的物理名称，本契约使用逻辑实体名称，不臆造表名或列名。

## 1. 目的与非目标

闭环以下跨领域断言：

\`Project.ProjC.repository_module\` **implements** \`Product.PC.feature_module@exact_revision\`

契约必须证明：

- 源对象属于该关系的 owning Project；
- 目标对象恰好属于一个 Product；
- 在正式断言时，该 Product 与源 Project 存在有效关联；
- 目标修订版属于该精确 Product PC 对象，且符合正式引用资格；
- 两个端点的范围和调用方权限分别有效；
- ProjC 关系权威不能修改或批准 Product PC 端点。

非目标：

- Product–Project 关联不意味着 Project 中的每个对象都属于或实现该 Product。
- 该关联不是访问授权。
- ProjC 不会成为 Product PC 内容的所有者。
- Product PC 不会成为 ProjC 实施观察的所有者。
- 不允许隐式选择 Product、扇出或将 Project 身份替代为 Product 身份。
- 本契约不授权迁移旧的 Project 范围 PC 引用。

## 2. 权威模型

| 关注事项 | 所有者 | 权威 |
|---|---|---|
| 源仓库模块 | ProjC / Project | Project Cognition 生命周期和修订版权威 |
| 目标功能模块 | PC / Product | Product Cognition 生命周期和修订版权威 |
| \`implements\` 关系及其修订版 | ProjC / Project | ProjC 关系 proposal/approval/publication 生命周期 |
| Product–Project 关联 | Core 组织模型 | 同 Tenant、同 owning Team 的关联生命周期 |
| 仓库证据 | 源 Project / Repository | 证据来源信息；不授予目标写入权 |

关系类型的 \`owner_domain\` 仍为 \`project_cognition\`。目标的 owner kind 仍为 \`product\`。这是两个独立维度，绝不能合并为一个 Domain/owner 字段。

ProjC 人类审批者根据 ProjC 治理确认实施断言。该行为不会因此赋予其编辑、提议、批准、拒绝、发布或撤回 Product PC 内容的权限。Product PC 变更继续通过 Product PC 治理生命周期。AI/service 主体只能在现有策略允许的范围内准备草稿；不能越过正式人工审批门禁。

## 3. 逻辑输入与解析结果

### 3.1 命令输入

关系草稿命令提供：

- 已认证主体和可信 Tenant 上下文；
- owning \`project_id\`（来自 ProjC 聚合上下文，不从目标推断）；
- 源端点：ProjC \`repository_module\` 对象 ID 和精确源修订版 ID；
- 目标端点：Product PC \`feature_module\` 对象 ID 和**必填的精确目标修订版 ID**；
- 关系类型 \`implements\`；
- 证据引用和断言元数据。

命令不接受调用方提供的权威 \`product_id\` 作为目标所有权证明。如果为了路由或 UI 选择而携带 Product 上下文，它也只能作为一致性提示；服务端必须从已加载的 PC 对象推导目标 Product，并拒绝不匹配的值。

### 3.2 已解析端点结果

持久化关系之前，Resolver 必须为每个端点返回类型化、由服务端推导的结果：

| 字段 | 源端点 | 目标端点 |
|---|---|---|
| domain | \`project_cognition\` | \`product_cognition\` |
| object type | \`repository_module\` | \`feature_module\` |
| object ID | 已加载的 ProjC 对象 | 已加载的 PC 对象 |
| 精确修订版 ID | 必填，且绑定到对象 | 必填，且绑定到对象 |
| owner kind / ID | \`project\` / owning \`project_id\` | \`product\` / 已加载的 \`product_id\` |
| Tenant ID | 已加载 Project 的 Tenant | 已加载 Product 的 Tenant |
| owning Team ID | 已加载 Project 的 Team | 已加载 Product 的 Team |
| 生命周期状态 | ProjC 对象/修订版状态 | PC 对象/修订版发布状态 |
| 权威 | ProjC | Product PC |

Resolver 输出由服务端推导，并在事务期间保持不变。原始四字段 DomainRef 是标识符查询请求，不是授权决定。

## 4. 解析与验证算法

以下逻辑顺序对本提案具有规范效力；物理查询布局和函数名称仍属于实施设计。

1. **认证。** 从可信认证上下文取得主体、Tenant 和人类/service 分类。绝不信任调用方提供的 Tenant 身份。
2. **加载源 Project。** 在已认证 Tenant 内解析关系所属的 Project。解析源 ProjC \`repository_module\` 和精确修订版；证明该修订版属于该对象和 Project。
3. **加载目标 PC 对象。** 只解析 Product Cognition 注册表路径。目标类型必须为 \`feature_module\`；不得使用旧版 Project Cognition 回退或 \`ai.cognition_item\` 路径。
4. **推导 Product 所有权。** 加载目标 PC 对象的所有者。要求 owner kind 为 \`product\`；从规范 Product 聚合推导 \`product_id\` 和 tenant/team。拒绝缺失所有者、错误 owner kind、Tenant 不匹配或不一致的反规范化所有者值。
5. **解析精确目标修订版。** 修订版 ID 必须非空。证明它属于精确目标 PC 对象和推导出的 Product。要求修订版已正式发布/不可变。可以引用明确指定的历史已发布修订版；草稿、仅 proposal、已拒绝、发布前已撤回或其他未发布候选项都不能作为正式实施目标。后续发布的新修订版不会静默重定向此关系。
6. **验证关联。** 要求推导出的 Product 与源 Project 之间存在当前有效的 Product–Project link。根据当前 V1 策略，两者必须属于同一 Tenant 和同一个 owning Team。此处即使 Project 关联多个 Product，也不存在歧义，因为 Product 是从显式目标对象推导的；绝不能从 Project 的 link 列表中选择 Product。
7. **分别授权两个端点。** 按 Team-wide 协作基线，主体必须是 owning Team 的有效人类成员。检查该操作所需的源 Project ProjC 关系权威；检查目标 Product PC 可见性。关联本身不授予可见性或审批权。Service/AI 身份不能满足正式人工确认门禁。
8. **持久化关系草稿。** 在关系修订版快照中存储类型化源/目标引用、精确修订版和关联来源信息。不得修改 Product PC。
9. **正式发布时重新验证。** ProjC 正式发布/确认关系之前，在发布事务中重新检查源/目标生命周期、精确修订版和当前关联。如果关联已撤回，或任一端点不再符合资格/可见性要求，发布必须 fail closed。草稿可以作为历史草稿保留，但不能使用过期验证结果晋升。
10. **审计。** 在适用的 ProjC audit/event envelope 中记录已解析的 Tenant、Project、Product、源/目标对象及修订版身份、关联身份、主体、决策时间和结果。错误详情不得泄露不可访问目标是否存在。

## 5. 修订版与历史断言语义

### 5.1 目标修订版资格

- 目标修订版必填且必须精确。
- 只有已发布的 Product PC 修订版才符合正式 \`implements\` 断言资格。
- 可以显式固定一个历史已发布修订版；它代表 Project 在当时所针对的功能定义。
- 草稿或 proposal 候选项不是正式目标修订版。
- 断言快照保留精确目标修订版。Product 发布较新修订版时，不得重写该快照。
- 如果 Product 治理取代或撤回目标修订版，历史断言仍可作为历史记录读取；当前 coverage 读取模型可以将其标记为 stale/inactive。不得静默指向替代修订版。

### 5.2 断言时间

正式断言时间是 ProjC 关系成功发布/确认事务的时间，而不是最初创建草稿的时间。草稿创建时间和验证事实也应保留用于审计，但它们不能建立正式实施声明。

发布时，系统必须证明在串行化发布时点 Product–Project 关联处于有效状态。如果 link 在草稿创建后才建立，只要发布时 link 有效且其他检查全部通过，就可以继续发布。如果 link 在发布前被撤回，则必须拒绝发布。

### 5.3 Link 撤回与重新关联

- 撤回会阻止该 Product–Project 配对的新草稿，也会阻止现有草稿正式发布。
- 撤回不会删除或重写已经发布的 ProjC 关系修订版、证据或 Product PC 修订版。
- 关系发布后，如果其关联被撤回，则对于当前 coverage，它变为**历史 / 关联已失效**。历史断言仍是原始时点所作的有效断言，但不能证明当前关联仍存在。
- 重新创建 Product–Project link 不会自动重新激活旧实施 coverage。必须针对当时有效的关联和显式目标修订版创建并发布新的 ProjC 断言。
- 读取模型必须分别暴露历史断言和当前 coverage 状态。不得通过修改不可变关系历史来表达当前状态。

## 6. 事务与并发契约

物理实现必须使关联验证与 link 撤回具备可串行化关系。没有共享锁/串行化屏障的 check-then-write 不足以满足要求。

建议的锁定协议：

1. 关系发布和 Product–Project link 撤回都必须对同一个有效关联行获取行级锁。
2. 两者使用相同的确定性锁顺序：先关联行，再 ProjC 关系/聚合行。任何额外的 Product/Project 行都必须遵循一个有文档记录的全局顺序。
3. 发布锁定并验证有效关联行，然后在同一事务中执行端点/修订版验证和 ProjC 发布写入。
4. 撤回锁定同一个关联行，使用现有软撤回语义将其标记为已撤回，然后提交。
5. 如果发布先获得锁，则可以在 link 有效时提交断言；之后撤回再提交。如果撤回先获得锁，发布会观察到没有有效 link 并失败。
6. 如果不存在有效关联行，则没有可锁定的有效行能够证明资格；必须 fail closed。重新关联会创建独立的关联生命周期实例，不得复用已撤回行作为连续性证明。

最终数据库设计必须验证实际约束/索引和事务隔离级别能够可靠实现此协议。本契约不把尚未验证的物理表名或 SQL 锁子句描述为已实施内容。

## 7. 当前 coverage 投影

必须将不可变断言历史与派生的当前 coverage 分开。

建议的逻辑状态：

- \`current\`：断言已发布，精确目标修订版仍符合资格，且同一个 Product–Project 关联实例仍有效；
- \`association_inactive\`：断言已发布，但其关联后来已撤回；
- \`target_superseded\`：断言引用了历史已发布目标修订版，而该修订版已不再是当前 Product 能力修订版；
- \`target_unavailable\`：根据 Product 生命周期策略，目标已无法正式读取/不再符合资格；
- \`historical_only\`：断言作为历史有效，但已不代表当前实施 coverage；
- \`unresolved_legacy\`：旧引用无法安全映射到 Product 目标。

这些是读取模型解释，不是新的关系生命周期状态，也不是重写不可变修订版的理由。如果多个条件同时适用，投影应保留全部原因，或定义确定性的优先级，同时不得丢失底层事实。

## 8. 失败行为与信息不披露

对于已授权调用方，API 可以暴露稳定错误类别：

- 端点类型无效；
- 源端点/修订版无效；
- 目标端点/修订版无效；
- 目标不是 Product 所有；
- Product–Project 关联无效；
- 端点授权被拒绝；
- 目标修订版尚未正式发布；
- 并发关联撤回 / 验证过期。

对于未认证或未授权调用方，在需要避免端点存在性泄露的情况下，缺失目标和不可访问目标必须在外部表现得无法区分。详细内部原因码应放在受保护的审计日志中。实施前必须将错误类别与已采用的 DomainRef/R37 错误契约协调一致。

## 9. 旧数据迁移规则

- 历史 Project 范围 PC 引用不是 Product PC 引用。
- 绝不能通过标识符替换将 \`project_id\` 改写成 \`product_id\`。
- 绝不能把一个历史关系扇出到其 Project 关联的每个 Product。
- 保留原始端点 domain/type/id/revision 和源 Project 来源信息。
- 迁移候选项必须显式映射到一个 Product PC feature module 和一个精确的已发布 Product PC 修订版，并提供相关 Product–Project 关联在历史断言时点有效的证据。
- 当前有效 link 状态不能证明历史关联。
- 有歧义、多 Product、缺少修订版或无法验证的情况必须保持为 \`unresolved_legacy\`，并要求人工处置；不得静默导入为正式 Product 范围断言。
- 在单独的明确 Owner 决策取代 PC-01A §6.7 之前，禁止历史导入。

## 10. 最低验收矩阵

| 场景 | 预期结果 |
|---|---|
| ProjC 源对象不是 owning Project 中的 repository_module | 拒绝 |
| 源修订版不属于源对象 | 拒绝 |
| 目标不是 Product PC feature_module | 拒绝 |
| 目标 PC 对象缺失或不归 Product 所有 | 拒绝 / 对外返回不泄露信息的错误 |
| 目标修订版缺失或属于其他对象/Product | 拒绝 |
| 目标修订版是草稿/未发布 | 拒绝 |
| 目标修订版是历史已发布版本且被显式固定 | 允许，并保留历史目标状态 |
| Product 和 Project 的 Tenant 或 owning Team 不同 | 拒绝 |
| 不存在有效 Product–Project 关联 | 拒绝 |
| Project 有多个 Product link，但目标对象解析到其中一个 Product | 只验证该 Product 的 link；绝不扇出 |
| 调用方可以访问 Project，但不属于 Product Team | 拒绝 |
| 调用方可以访问 Product Team，但没有该操作所需的 ProjC Project 权限 | 拒绝 |
| AI/service 尝试正式发布关系 | 在人工门禁处拒绝 |
| ProjC 审批者试图通过关系路径修改 Product PC | 拒绝；不存在 PC 写入路径 |
| 正式发布前关联被撤回 | 拒绝发布 |
| 发布先获得共享关联锁，再发生撤回 | 发布断言；后续撤回使当前 coverage 变为 association-inactive |
| 撤回先获得共享锁，再发生发布 | 发布失败 |
| 撤回后重新创建 link | 旧断言保持 inactive；需要新断言 |
| Product 发布了更新的 feature 修订版 | 旧断言仍固定原修订版；coverage 投影可报告 target_superseded |
| 旧 Project 范围 PC 端点没有无歧义的 Product/修订版映射 | 保留 unresolved legacy；不自动导入 |

## 11. Owner 已批准的逻辑设计决策

以下决策已由 Owner 于 2026-12-16 明确批准，对本逻辑设计契约具有规范效力：

1. 历史**已发布** PC 修订版可以作为精确目标；草稿/未发布修订版仍被禁止。
2. 正式断言时间是 ProjC 关系发布/确认时间，并在该边界重新验证有效关联。
3. 关系发布和 Product–Project 撤回共用关联行锁协议及有文档记录的全局锁顺序；精确 SQL/约束仍属于物理设计工作。
4. 当前 coverage 状态是派生读取模型值；不得重写不可变关系历史。
5. 当前已发布的新修订版会立即使旧固定修订版在当前 coverage 中成为 \`target_superseded\`；历史断言仍固定原目标，并作为历史保持有效。

这些决策已纳入逻辑设计契约。物理/API 实施设计和实施就绪状态仍是独立门禁，需要各自的证据和授权。

## 12. 后续物理/API 设计

逻辑决策 D-1 至 D-5 已获 Owner 批准。后续基于源码的物理/API 就绪审查记录在[PC↔ProjC implements 物理/API 契约 — 设计就绪审查 V1](PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md)中。该审查指出：当前 AI-PM PC 表仍然是 Project 范围；Product PC 的详细物理模型尚未获得 Owner 批准；ProjC 发布当前不会重新验证外部目标或关联。物理/API 审查仅限设计，在上游 Owner 门禁解决之前阻止实施。

## 13. 验证边界

- 本契约源自中央 Product 范围 PC/上下文基线、ProjC V1.3 附录，以及关联 PC-PROD-13 评审中记录的静态源码审查。
- 本提案没有执行测试。
- 没有检查生产数据库、运行时状态或行清单。
- 没有修改代码、Schema、迁移、API、测试或部署。
- 没有授权历史数据迁移或切换。
