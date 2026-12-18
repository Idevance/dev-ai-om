# P4-03 DR-02 §2.4——DomainRef 协议标识符负责人决策

- 日期：2026-12-16
- 状态：**已被取代——保留历史批准记录；规范命名已由 PC / ProjC 领域命名负责人决策记录替代**
- 权威文档仓库：`Idevance/dev-ai-om`
- 来源设计：`Idevance/ai-pm`，P4-03 Cognition 所有权边界设计 V1.1，§2.4
- 相关决策：
  - [PC↔ProjC 端点闭环负责人决策记录](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)
  - [PC↔ProjC 物理/API 负责人决策记录](PC-PROJC-IMPLEMENTS-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md)
  - [实施就绪与工作包](../../designs/PC-PROJC-IMPLEMENTS-IMPLEMENTATION-READINESS-AND-WORK-PACKAGES-V1-2026-12-16.md)

> 负责人于 2026-12-16 给出的“go”，批准了紧邻此前提出的建议，即选择 P4-03 §2.4 的 option α。这是一项有意限定范围的决策：仅确定 L2 DomainRef 协议标识符，不批准 P4-03 DR-02 更大条目中归纳的其他所有事项。

## 决策

**选择 option α——为 Product 范围的 PC-P 与 Project 范围的 PC-J 使用不同的协议领域值。**

| Cognition 家族 / 范围 | L2 DomainRef `target_domain` 值 | 含义 |
|---|---|---|
| PC-P | `pc_product` | Product 范围的 Product Cognition；规范所有者锚点为 `(tenant_id, product_id)` |
| PC-J | `pc` | Project 范围的 Product Cognition；规范所有者锚点为 `(tenant_id, project_id)` |

采用字面值 `pc_product` 作为 PC-P 的协议标识符。现有的 `pc` 保留给 PC-J，不得静默地将其解析为 Product PC。

## 必须落实的契约后果

1. DomainRef 现有的四字段结构保持不变：`target_domain`、`target_type`、`target_id`、`revision_context`。本决策仅新增一个已注册的枚举值，不增加 scope 字段，也不复用其他字段承载范围信息。
2. 领域注册表必须将 `pc_product` 注册为 Product 范围，将 `pc` 注册为 Project 范围，并配置不同的解析器/读取端口路由。
3. 解析器授权必须根据已注册的领域身份推导所需的所有者范围。调用方不得将 `pc` 重新解释为 `pc_product`，反之亦然。
4. 全局引用身份和唯一性必须包含协议领域值，确保本地 ID 相同的 PC-P 对象和 PC-J 对象不会发生冲突。
5. 固定版本查找、引用缺失行为、可见性检查和历史追溯能力，必须针对每个领域值分别定义。
6. 现有 `target_domain='pc'` 的引用继续保留 PC-J 语义。不得自动重写、推断、升级或重新解释旧引用。
7. PC-J → PC-P 等跨领域引用使用 `target_domain='pc_product'`；DomainRef 用于标识被引用的对象家族，不转移所有权或读取权限。

## 范围边界——本决策未批准的事项

本决策**不**批准 P4-03 DR-02 更大范围内的其他事项，包括：

- 完整的三家族对象分类及身份锚点模型；
- 所有 `allowed_scopes` / `default_scope` 字典分配；
- §7.5 中所有身份创建路由和生命周期变更；
- 最终物理数据表设计、精确 Schema/表名或迁移；
- 完整的 Product PC 详细逻辑模型；
- 消费方切换、历史数据迁移、回填或双写；
- 实施、测试、部署或 PR 合并。

P-1 单独的 Product PC 物理命名空间方向仍由其他决策独立批准；其精确物理 Schema 和 DDL 仍属于设计工作。

## 后续必须完成的工作

后续设计工作必须：

1. 更新中央 DomainRef/注册表契约，使其识别 `pc_product`，并将 `pc` 保留为 PC-J；
2. 完成 Product PC 详细逻辑模型，并将每个聚合、版本修订、版本集、提案、审批、授权和事件映射到 Product 所有权；
3. 验证全局身份唯一性、解析器路由、授权范围可恢复性、注册表注册，以及固定引用不会发生混淆；
4. 对 P4-03 DR-02 的其余主题逐项对账，不得将本次有限范围的批准视为对整个 DR-02 的批准。

## 批准与核验

**已记录负责人批准——2026-12-16。** 负责人针对 P4-03 §2.4 中选择 option α 的明确建议回复了“go”，未提出任何变更或例外。

该批准仅适用于 L2 DomainRef 标识符决策和设计定稿，不构成实施授权。本决策记录未修改或执行任何源代码、Schema、迁移、运行时数据或测试。

## 取代声明——2026-12-16

本记录作为历史决策证据保留；凡其中 PC-P / PC-J 的拆分以及 `pc_product` / `pc` 协议映射与[PC / ProjC 认知领域命名负责人决策记录](PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md)冲突之处，均以新记录为准。

当前规范映射为：`pc` = Product Cognition，`projc` = Project Cognition。原 PC-J 家族标签已废弃。当前 Project 范围的物理实现 `pc.*` 必须视为 Project Cognition，不得重新解释为 Product Cognition。无需仅为这项已被取代的发布前决策保留永久兼容别名。

上文原始批准文本予以保留，以准确记录当时获批的内容。本次取代仅改变当前有效的设计方向，不授权实施、DDL、迁移、测试或部署。
