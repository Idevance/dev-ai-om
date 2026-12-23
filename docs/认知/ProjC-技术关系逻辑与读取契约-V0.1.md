# ProjC 技术关系逻辑与读取契约 V0.1

- 契约 ID：`PROJC-RELATIONSHIP-READ-001`
- 状态：**DRAFT — ProjC 服务专属逻辑契约候选；待独立评审与 Owner 接受**
- 版本：`0.1`
- 日期：2026-12-23
- 领域负责人：**ProjC**（技术关系语义、身份、修订、治理与读取）；PC 仅负责其 Product 端点的权威事实
- 消费方：AI-PM / Goal-chat Domain Object Explorer（只读消费者）
- 关联任务：[DEV-TASK-120](../开发/任务/DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md)、[DEV-TASK-123](../开发/任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md)
- 上位基线：[IV-COG-REWRITE-001](../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)、[ProjC 数据模型与治理基线 V1](../认知/PROJC-数据-模型-与-治理-基线-V1.md)、[Cognition Explorer V1 只读读取契约 V0.2](Cognition-Explorer-V1-只读读取契约候选-V0.2.md)
- 实现状态：**NOT IMPLEMENTED；本文不冻结 API/DTO/schema，也不授权实现**

## 1. 目的与范围

为 ProjC 拥有的技术关系定义最小、可审查的逻辑契约，支持 Explorer 在不猜测语义的前提下读取并呈现关系。

本契约覆盖：

- 关系身份及修订身份；
- 关系类型（kind）及其语义定义；
- 端点身份、角色和方向；
- 端点多重性；
- aggregation / composition 等整体-部分语义的显式表达；
- 关系权威、证据、正式状态、读取完整性和授权边界。

本文是领域逻辑契约候选，不定义 HTTP 路由、DTO、JSON Schema、数据库结构、查询语言或部署拓扑。

## 2. 权威与治理边界

1. ProjC 拥有 Project/Repository 技术事实、技术 DomainObjects、技术关系及关系正式修订。
2. 关系的 ProjC 所有权/确认权与端点对象的所有权是不同概念。关系指向 PC 对象，不会使 ProjC 获得该 PC 对象的定义权或发布权。
3. 每个端点仍由其原领域权威定义；跨领域关系不得复制端点对象正文、生命周期或版本权威。
4. 关系或 DomainRef 不授予读取端点或跨 Project 内容的权限；各所有者服务独立执行 Tenant/Team/Product/Project 授权。
5. 正式关系的接受、提案、审批和发布遵循 ProjC 自身治理。CUT 确认不替代 ProjC 受保护的人类决策/发布关口。
6. Explorer 只读，不提供关系创建、编辑、删除、审批、发布或 CUT 操作。

## 3. 关系身份与修订

每条关系必须具备与端点显示名称、布局坐标和当前视图无关的稳定身份。

逻辑要求：

- 关系身份在所属 Project 范围内稳定；跨 Project 引用必须可区分。
- 关系 canonical ref 必须能唯一定位一条 ProjC 所有的关系，不得仅用 `source + target + kind` 拼接作为身份，因为同端点之间可能存在不同关系实例或多条证据/语义不同的关系。
- 关系修订身份与稳定关系身份分离；修改 kind 语义、端点、角色、多重性或其他正式语义时，产生可追溯的新修订，不静默改写历史。
- 每个正式关系修订必须引用其使用的**精确、不可变 kind-definition revision**。kind 定义更新产生新修订，不得改变既有关系修订的历史解释；若需将既有关系迁移到新 kind 定义，必须产生新的关系修订并保留迁移来源。
- 每条正式关系修订必须能追溯到 ProjC 的精确权威来源修订；在 Markdown/Git 权威模型下，来源需能追溯到 Git commit 和关系内容定位。
- 数据库、关系索引、图投影和缓存仅为派生读取模型，不是关系定义或修订历史的第二权威。
- 稳定 ID 格式、修订 ID 格式、commit/文件定位及不可变历史的精确序列化方式由 ProjC 后续设计决定；本文不规定物理格式。

## 4. 关系类型注册表（kind）

每一种可用关系 kind 必须由 ProjC 的显式类型定义登记，至少定义：

| 语义维度 | 必须明确的内容 |
|---|---|
| 身份 | 稳定 kind key、显示名称/说明及不可变语义定义修订 |
| 关系形态 | 二元或多元关系；允许的端点角色集合 |
| 方向 | 明确有向、明确无向，或未知/未提供；有向关系的 source/target 或角色方向含义 |
| 端点约束 | 每个角色允许的对象权威域与对象类型 |
| 多重性 | 每个端点角色的下界与上界；上界是否无界 |
| 整体-部分语义 | 是否明确声明 aggregation 或 composition；若没有则不得推断 |
| 关系权威 | 负责定义、确认、审批和发布该关系的领域（本候选中为 ProjC） |
| 证据 | 关系正式化所需的证据类别/来源约束 |
| 生命周期 | 草稿、提案、已发布、被取代/退役等语义由 ProjC 正式定义 |
| 跨域规则 | 是否允许引用其他领域端点，以及端点解析/授权责任 |

未知的 kind 不能由消费者按名称猜测。未知 kind 可作为未知关系元数据保留，但 UI 不得擅自赋予 UML 语义或图标。

## 5. 端点模型

每个关系实例必须显式列出其端点；每个端点至少在逻辑上包含：

- 端点角色（role）；
- 所属权威域（例如 ProjC 或 PC）；
- canonical object ref；
- 可选的精确目标修订引用（若关系语义要求固定修订）；
- 该端点在当前读取主体/Project scope 下的可解析与可见性结果。

约束：

- 端点身份必须使用目标权威提供的 canonical ref，不得使用显示名称或数据库行号作为跨服务身份。
- ProjC 内部关系的端点由 ProjC 自己解析。
- 指向 PC 的跨领域端点由 PC 保持定义权；ProjC 关系记录可保存类型化引用，但不得复制 PC 对象内容。
- 跨领域端点的 Product 范围、Project 关联语义、精确修订固定和 Tenant 校验仍须与 Owner 已批准的 PC↔ProjC 契约协调；Product–Project 关联本身不是 ACL。
- 端点无法解析、不可见或已被取代时，不得伪造目标对象；不得通过关系返回绕过目标服务的拒绝。
- 若任一端点不可见、无权访问、缺失、已退役或解析失败，默认隐藏整条关系；仅当安全审查与 Owner 明确批准不泄露存在性的匿名表示时，才可采用例外。具体内部失败分类不应转化为可区分的外部信号。

## 6. 方向与端点多重性

### 6.1 方向

方向信息必须区分以下三种语义状态，不能把“未提供”合并为“明确无向”：

- **Directed（明确有向）**：kind 定义明确声明方向及端点角色语义；展示箭头必须严格依据该定义。
- **Explicitly Undirected（明确无向）**：kind 定义明确声明无向；不显示语义箭头。布局算法为避让选择的绘制方向不得变成业务语义。
- **Unknown / Not Provided（未知/未提供）**：权威定义缺失、无法解析或未返回方向信息。可为保持视觉简洁而不画箭头，但必须在关系详情/辅助文本中标记“方向未知/未提供”；不得称为无向，也不得推断其语义。

消费者不得根据 kind 名称、创建顺序、端点排列、历史惯例或图布局推断方向。反向查询/布局只改变读取视角，不得改写关系的权威端点/角色语义。

### 6.2 多重性

“端点多重性”必须先声明其语义类型，不能混用以下两种不同含义：

1. **实例参与者基数（per-instance participant cardinality）**：约束一条关系实例中某个角色可以/必须出现多少个参与者。例如一个三元 `deployment` 关系实例可以规定 `release=1`、`environment=1`、`target=1..*`。这是该关系实例内部的角色基数。
2. **对象参与关系数量约束（object participation constraint）**：约束一个对象可参与多少条该 kind 的关系实例。例如一个 `repository` 对象可参与 `0..*` 条 `deployment` 关系。这是跨关系实例的参与约束，不等同于单条关系实例内角色人数。

每个 kind 必须明确其支持哪一种或是否分别支持两种，并明确基数适用范围、角色方向/角色名、下界、有限上界或无界。若未声明语义类型，消费者不得将数字解释为任一类约束。

UML 端点标注只有在 kind 定义明确指定可视化语义后才可显示；不能由 UI 默认填入 `1`、`0..*` 或其他常见值。未提供、未知或不适用必须明确区分，不得推断默认值。

多重性的精确序列化、边界值、无界标记和校验时机仍由 ProjC 提供方设计决定；本节定义语义区分，不冻结字段格式。

## 7. Aggregation / Composition

- aggregation 和 composition 是显式的整体-部分语义，不等价于一般关联、depends_on 或 implements。
- 只有 kind 定义明确声明时，Explorer 才可使用 UML aggregation/composition 符号。
- composition 必须由 ProjC 定义其整体与部分角色、生命周期/排他性语义，以及是否允许部分脱离/重新归属；不得仅凭菱形符号暗示未定义的生命周期约束。
- aggregation 必须由 ProjC 定义其弱整体-部分语义；不得把普通引用自动提升为 aggregation。
- 若 ProjC 未定义上述语义，Explorer 只显示普通关系或不显示特定 UML 符号。

## 8. 历史类型与迁移边界

ProjC 历史模型基线记载过：

- `depends_on`：ProjC 内部关系；
- `implements`：由 ProjC 拥有的关系，历史端点为 ProjC `repository_module` → PC `feature_module`。

这些条目是历史模型语义证据，不自动成为新重写的已批准 kind 注册表。特别是 PC 已从历史 Project 范围调整为 Product 范围，`implements` 的目标类型、Product–Project 关联、精确修订固定、跨 Tenant 校验和授权必须重新协调。

因此：

- 本文不冻结任何关系 kind 的可用清单；
- 不把历史 `depends_on` / `implements` 直接标记为新服务可用；
- 不推断旧 ProjC PostgreSQL 表/关系服务/API 已迁移到新 ProjC；
- 新 ProjC 应先完成 kind 注册表和跨域端点设计，再决定初始支持哪些关系类型。

## 9. 正式关系读取语义

Explorer 的默认关系视图只消费 ProjC 明确标记为正式可见的关系修订；提案/草稿不得伪装为正式关系。是否提供显式的提案预览属于未来独立产品决定，不在本契约范围。

读取结果在逻辑上必须保留：

- 关系 canonical identity 与精确修订；
- kind key 及其精确、不可变的 kind-definition revision；
- 全部端点的角色和 canonical refs；
- 方向和每端多重性；
- 明确的 aggregation/composition 语义（若存在）；
- 关系正式状态/有效性；
- 来源 commit/内容定位；
- 结果完整性与读取 scope。

若某项语义缺失，消费者必须标记未提供/未知，不得补默认值。若关系集合读取不完整，不能把缺失关系解释为不存在。

## 10. 完整性与安全

- 关系集合查询必须明确其 Project scope 和完整性；partial/unavailable/unknown 不能被解释为完整关系图。
- 关系和端点读取均需服从各自权威域授权。关系可见性不得扩大端点内容可见性。
- **默认防泄露规则**：若任一端点因无权访问、跨 Project/跨 Tenant scope 不匹配或目标权威拒绝而不可见，默认不向调用方返回该关系；不得泄露受保护端点是否存在、关系 kind、角色数、关系标签、其他端点 ref 或可用于枚举的元数据。
- 对调用方可见的关系，如果端点缺失、已退役、解析失败或暂时不可用，也不得把这些状态与“无权访问”混为可区分的外部信号；除非安全审查和 Owner 明确批准某种不泄露存在性的匿名呈现，否则采用关系整体隐藏。不得通过错误差异、计数、分页边界或缓存命中间接泄露。
- 不允许通过 PC 引用、缓存、图投影或已知 ref 绕过 PC/ProjC 授权。
- ProjC 不能将跨领域端点内容作为本地副本长期维护，以规避目标领域可用性或授权。
- 读取投影必须可追溯到 ProjC Markdown/Git 规范来源；在 Git 权威迁移未设计/实现前，不能宣称该读取契约已具备生产依据。
- 不承诺 PC 与 ProjC 的跨服务原子快照；跨域端点各自携带来源/修订上下文。
- 错误、重试、分页、快照、freshness、认证传播和缓存失效的具体行为仍 TBD。

## 11. 对 Explorer 的表达约束

| ProjC 权威信息 | Explorer 表达 |
|---|---|
| 明确有向 | 按定义显示箭头 |
| 明确无向 | 不显示语义箭头 |
| 明确端点角色与多重性 | 在对应端点显示权威基数 |
| 明确 aggregation | 使用 aggregation 表达 |
| 明确 composition | 使用 composition 表达 |
| 普通关联/未声明整体-部分语义 | 不使用 aggregation/composition 符号 |
| 未知 kind/方向/多重性 | 显示未知/未提供，不猜测；方向未知不等于明确无向 |
| 端点不可见/无权访问/缺失/退役/解析失败 | 默认隐藏整条关系，不泄露端点存在性、kind、角色数或其他关系元数据；匿名表示须另行批准 |
| partial 关系集合 | 显示不完整状态，不声称图完整 |

布局、边线避让、曲线、颜色、选择态和节点位置均属于前端呈现，不得改变关系语义或身份。

## 12. 实现前未决事项

| ID | 未决事项 | 责任方 | 阻塞范围 |
|---|---|---|---|
| R-01 | 新 ProjC 的对象类型注册表与关系 kind 注册表如何共同演进 | ProjC | 任何生产关系展示 |
| R-02 | 初始 kind 集合及每个 kind 的端点角色/方向语义 | ProjC | 关系箭头/标签 |
| R-03 | 二元/多元关系支持范围及端点角色约束 | ProjC | 关系 DTO 与渲染 |
| R-04 | 各 kind 的多重性语义类型（实例参与者基数/对象参与关系数量约束）、上下界及无界编码 | ProjC | multiplicity 展示/校验；未选定语义类型前不得显示数值 |
| R-05 | aggregation/composition 初始是否支持及其完整语义 | ProjC | UML 符号 |
| R-06 | 跨域 `implements` 端点与 Product 范围 PC 契约协调 | ProjC + PC | 跨域关系展示 |
| R-07 | 不可见/缺失/退役端点时的安全返回与悬空关系表示 | ProjC + PC + AI-PM 安全/消费方 | 默认隐藏涉及不可见端点的整条关系；任何匿名悬空呈现须另经安全审查与 Owner 批准 |
| R-08 | Markdown/Git 规范关系内容、修订和可重建读取投影 | ProjC | 生产读取实现 |
| R-09 | 正式关系状态、历史版本、退役和提案可见性 | ProjC | 默认关系集合 |
| R-10 | 完整性、分页、快照、freshness、错误与认证传播 | ProjC + AI-PM | 任何跨服务协议冻结 |
| R-11 | kind-definition revision 的不可变存档、关系修订引用与迁移规则 | ProjC | 正式关系历史解释和读取；不得以最新 kind 定义静默重解释旧关系 |

## 12.1 ProjC 历史开放事项处置（仅对本候选范围）

本节对 ProjC 数据模型/治理基线中与关系读取直接相关的开放事项作显式处置。这里的“DEFERRED”表示本候选不关闭该事项，且不得据此实施：

| 历史开放项 | 本候选处置 | 依据/后续门槛 |
|---|---|---|
| O-01 — 完整跨 schema 解析器与校验行为 | **DEFERRED** | 本文定义类型化端点逻辑要求，但不设计/实现通用跨 schema resolver；需由 ProjC 与目标领域提供方另行设计。 |
| O-02 — 引用完整性与失败语义 | **DEFERRED** | 本文明确端点不可解析/不可见时不得泄露或伪造，但具体失败分类、拒绝/匿名悬空策略及一致性语义仍待提供方契约。 |
| O-07 — 统一检索集成 | **OUT OF SCOPE / DEFERRED** | 本文只定义 ProjC 自有关系读取逻辑，不建立跨 KB/PC/ProjC 统一检索或全局图服务；Explorer 聚合位置仍由 DEV-TASK-122 决策。 |
| O-09 — revision_context 与 target_revision_id 命名/语义协调 | **DEFERRED** | 本文要求端点可携带精确修订引用，但不冻结字段名、序列化或映射；必须在 ProjC/PC 端点契约协调时解决。 |

上述事项保持开放，不因本文候选交付而视为关闭。若后续设计选择改变这些处置，必须记录来源证据、影响范围和 Owner 决策。

## 13. 明确非目标与授权边界

本文不定义或授权：

- 关系数据库表、迁移、Rust 类型、服务 API、HTTP 路由、DTO、JSON Schema、MCP 工具或部署配置；
- 变更 `Idevance/congition`、`Idevance/ai-pm` 中任何源代码/测试/Schema；
- 写入或迁移 ProjC/PC/KB 权威 Markdown/Git/数据库；
- 执行 CUT 或修改 CUT Protocol；
- 直接复活旧 ProjC 数据模型或声称旧关系 API 已经存在；
- 前端生产关系图实现或 PR #13 合并。

未来如形成独立服务间线路，必须先依据 Protocol Registry 建立/审查 ProjC 提供方协议草案；当前 `IVP-PROJC-SERVICE-001` 仅是未来位置预留，不能作为可调用协议。

## 14. 来源基线与证据限制

- `Idevance/dev-ai-om`：IV-COG-REWRITE-001 blob `f44c50c93293623b176205a1cb29bfe6253b12e5`。
- ProjC 历史数据模型/治理基线 blob `1a58e5bf2bdf75b5549b431b80f02c54817da1b8`，尤其 §2–§4、§8–§10：历史对象类型、关系语义、关系 owner_domain 与 PC Product 范围协调缺口。
- Cognition Explorer V1 只读读取契约 V0.2：Owner 已接受逻辑只读边界，ProjC 关系读取仍为未来服务设计。
- DEV-TASK-119 / Domain Context V0.1：明确 `relations` 未提供。
- `Idevance/congition` README/AGENTS：clean rewrite；当前没有已建立的 ProjC 服务 API/schema。
- Protocol Catalog：`IVP-PROJC-SERVICE-001` 仍是未来位置预留。

未进行数据库访问、代码实现、迁移、运行时测试或 ProjC API 验证。本文不得被引用为生产关系能力已存在的证据。

## 15. 版本记录

- 2026-12-23 V0.1：首次形成 ProjC 技术关系逻辑/读取契约候选；明确关系身份、修订、kind 注册表、端点角色、方向、多重性、aggregation/composition、跨域所有权、安全与实现前置事项。
- 2026-12-23 V0.1 修订：依据 DEV-REVIEW-080 作者侧审查，区分 Directed / Explicitly Undirected / Unknown；区分关系实例内参与者基数与对象跨关系参与数量约束；要求关系修订绑定不可变 kind-definition revision；默认隐藏涉及不可见端点的整条关系以避免存在性泄露。
