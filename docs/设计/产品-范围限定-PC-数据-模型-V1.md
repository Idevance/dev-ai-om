# Product 作用域的 Product Cognition 数据模型 V1

- 状态：**历史 V1 草案输入——其中 Product 所有权原则仍然相关；当前整合后的逻辑权威以本文下方链接的 WP-0 契约为准**
- 版本：V1.0-draft
- 上位文档：[Idevance 产品 Cognition 架构 V1](Idevance-产品-认知-架构-V1.md)
- 文档权威仓库：`Idevance/dev-ai-om`
- 实现权威仓库：`Idevance/ai-pm`
- 编制日期：2026-12-08
- 范围决策：Owner 于 2026-12-08 批准 PC-PROD-01

> 本文将已批准的 Product 所有权边界转化为拟议逻辑模型。它不是物理 DDL、迁移、API 契约或实施授权。与之兼容的既有 PC-01B V1.2 设计决策予以保留，但其中基于 Project 作用域的假设必须重新评估。

当前整合契约：[Product PC 逻辑模型与 DomainRef 契约 V1——WP-0](产品-PC-逻辑-模型-与-领域引用-契约-V1-2026-12-16.md)。本文保留为历史详细设计输入；若其措辞与 2026-12-16 的规范双领域方向或 WP-0 契约冲突，以更新的 Owner 指示契约为准。

配套设计输入：[PC-PROD 表迁移映射 V1](../audit/PC-生产-数据表-迁移-映射-V1.md)、[PC-PROD 消费者影响清单 V1](../audit/PC-生产-消费者-影响-清单-V1.md)、[Product 作用域 PC 治理与审批 V1](PC-生产-治理-与-审批-V1.md) 和 [PC-PROD 上下文与引用契约 V1](PC-生产-上下文-与-REFERENCE-契约-V1.md)。这些均为设计工件，任何一份都不授权实施。

## 1. 目的与已批准边界

PC 是 **Product Cognition**。其规范 owner 是现有 Core Product 聚合，通过 `product_id` 引用。

| 领域 | 规范 owner | 所有权范围 |
|---|---|---|
| Core Product | `core.product.id` | Product 身份、稳定 key、Team 所有权、成员资格和 Product–Project 关联 |
| PC | `product_id` | Product 语义：愿景、领域、能力、产品模块、功能、角色、场景、流程、UX 语义、规则和决策 |
| ProjC | `project_id` | Project/仓库事实：仓库、技术栈、仓库模块和技术观察 |
| KB | 独立知识领域 | 文档、记忆、修订、来源材料和检索证据 |

Owner 已批准的边界刻意保持狭窄：

- PC 属于 Product 作用域，而不是 Project 作用域。
- ProjC 仍属于 Project 作用域。
- KB 保持独立。
- 现有 `core.product` 是唯一的 Product 身份权威。
- 一个 Product 可以关联多个 Project。根据 Product 策略明确允许的情况，一个 Project 也可以关联多个 Product。
- Product–Project 关联本身并不声明某个 Project 实现了某项 Product 能力。

本次批准**不**代表批准表设计、权限模型、数据转换、API、迁移或实施。

## 2. 建模原则

1. **一个规范 Product 语义。** 不得将一个 Product 的 Vision 或 Capability 复制到每个关联 Project 中，形成多个权威 PC 对象。
2. **Project 事实留在本地。** 仓库和实现观察属于其 Project 下的 ProjC。
3. **引用不等于所有权。** PC 对象可以引用特定 Project 的 ProjC 证据，但不会因此变为 Project 所有。
4. **版本历史不可变。** 除非单独评审证明必须修改，否则保留 PC-01B 的只追加修订和完整版本原则。
5. **审批权跟随聚合。** Product Cognition 审批必须属于 Product 作用域；仅有 Project 角色并不授予 Product 决策权。
6. **证据不等于确认。** 代码、测试、提交、KB 来源和 AI 分析可以支持提案，但不能批准 Product 语义。
7. **不得静默迁移。** 作用域转换期间，不得自动提升、合并、复制或发布旧的 Project 作用域 PC 数据。
8. **不设置锚点 Project。** 绝不能把某个关联 Project 当作 Product-wide PC 的存储替代物。

## 3. Product 作用域对象模型

### 3.1 对象分类与作用域处置

既有 PC-01B 分类包含 14 种类型。下表给出拟议的 Product 作用域处置；这不是要求再增加一套 Project 作用域 PC。

| 既有类型 | 拟议 owner | 作用域说明 |
|---|---|---|
| `product_profile` | PC | 每个 Product 一个规范 Product Profile |
| `product_vision` | PC | 每个 Product 一个规范 Product Vision；保留 L2 治理 |
| `business_domain` | PC | Product 业务领域分类体系 |
| `business_capability` | PC | Product 能力模型；可由多个 Project 实现 |
| `feature_module` | PC | Product Feature Module；不是代码/仓库模块 |
| `feature` | PC | Product 功能语义与生命周期 |
| `actor` | PC | Product 角色/persona/系统角色语义 |
| `scenario` | PC | Product 使用/业务场景 |
| `business_process` | PC | Product 业务流程；保留 L2 治理 |
| `page` | PC，需澄清边界 | Product UX 页面/屏幕语义。不得将内部项目工具页面误分类为 Product UX |
| `interaction` | PC，需澄清边界 | Product UX 交互语义，而非代码级 UI 实现细节 |
| `domain_object` | PC，需澄清边界 | 业务/领域语言对象。持久化 Schema 和代码 struct 仍是技术 ProjC 证据 |
| `business_rule` | PC | Product/业务规则；保留 L2 治理 |
| `product_decision` | PC | Product 决策记录；ADR 仍由 Design/ADR 领域持有 |

**重要区别：**此表描述对象的语义 owner，而不是每一项观察的存储位置。例如，Product Feature Module 是 PC 对象；Rust crate 或仓库模块是 ProjC 对象。Product Domain Object 描述业务含义；Rust struct 或 SQL table 是技术证据，不会自动成为 PC Domain Object。

标记的三种类型需要后续分类边界评审，但当它们描述客户/Product 语义时，拟议默认 owner 仍为 PC。项目内部工程 UI 或代码级交互属于相关项目/技术领域，而非 Product Cognition。

### 3.2 V1 不建立 Project 所有的 PC 覆盖层

V1 不应引入一套平行的、由 `project_id` 持有的 PC 对象。Project 特定的实现事实应建模在 ProjC 中；项目计划和执行事实仍属于 Project/Goal/Requirement/Task/WorkPackage 领域。

如果未来用例需要对 Product 概念作 Project 特定解释，应先将其建模为所属领域中的上下文引用、证据或显式 Project 所有扩展。不得拆分规范 PC 对象，也不得静默创建第二套权威数据。

## 4. 逻辑聚合与表映射

当前 PC-01B V1.2 设计包含稳定的 Cognition Object 和 Relationship identity、只追加修订、完整已发布版本、提案/审批治理、来源/证据记录、PC 文档，以及 Git/PostgreSQL 写操作账本。改变其 owner key，从 Project 改为 Product 时，应保留这些聚合边界。

| 当前 PC-01B 实体 | 拟议 V1 逻辑 owner | Key 作用域变化 |
|---|---|---|
| `pc.cognition_object` | Product | `project_id` → `product_id` |
| `pc.cognition_revision` | 通过 Object 归属 Product | 修订 identity 受其 Product-owned Object 约束 |
| `pc.relationship` | PC↔PC 关系归属 Product | 除非引入单独治理的跨 Product 关系，否则 PC 端点必须属于同一 Product |
| `pc.relationship_revision` | 通过 Relationship 归属 Product | 保留不可变端点 identity/修订快照 |
| `pc.cognition_version` | Product | 每个 Product 一条版本序列和完整快照 |
| `pc.version_member` | 通过 Version 归属 Product | 每个对象/关系修订成员必须属于同一 Product |
| `pc.proposal` | Product | 预期版本和审批锚点均为 Product-wide |
| `pc.proposal_member` | 通过 Proposal 归属 Product | 提议的对象/关系成员必须属于同一 Product |
| `pc.approval` | 通过 Proposal 归属 Product | 在 Product 作用域评估审批者资格 |
| `pc.conflict` / `pc.conflict_object` | Product | 冻结/冲突作用域不得是 Project 作用域 |
| `pc.document` / `pc.document_revision` | Product | PCGIT 文档 identity 和修订采用 Product 命名空间 |
| `pc.source` / `pc.evidence` | 附着于 Product PC 修订的 PC 证据 | 来源可以来自任一关联 Project 或 KB；来源信息保留实际来源 |
| `pc.write_operation` | Product | 幂等 key 和恢复账本属于 Product 作用域 |
| `pc.object_type` / `pc.relationship_type` | 平台级 registry | 保持为全局受控 registry，而非 Product-owned 行 |

这是逻辑映射，不是要求逐字重命名列。详细物理设计必须确定精确 FK 名称、唯一性、索引、分区（如有）和兼容视图。

### 4.1 Product 身份与 Tenant 完整性

- `product_id` 引用 `core.product.id`。
- 每个 Tenant-owned PC 行还携带 `tenant_id`，用于显式租户隔离和审计过滤。
- 数据库必须强制验证 `tenant_id` 与所引用 Product 的 Tenant 一致；不得只依赖应用层过滤。
- 已检查的 Product migration `0038_org_model_phase1.sql` 将 `core.product.id` 定义为主键，并单独定义 `tenant_id`；该迁移未添加 `(tenant_id, id)` 候选键。Product 审计基线要求采用这种复合键模式以实现租户安全引用，因此物理设计必须核验完整的当前迁移链；如果该候选键仍不存在，则必须添加。
- 不得仅依赖彼此独立的 `tenant_id` 和 `product_id` 外键：数据库必须证明二者指向同一 Product 的 Tenant。
- 除非有已证明的查询或完整性需求，否则不要将 `team_id` 复制到每一条 PC 行；应从 `core.product` 推导 Team 所有权。
- Product 删除/归档行为不得级联删除已发布 Cognition 历史。Product 生命周期与 PC 保留策略需要明确的 FK/删除策略。

### 4.2 Product-wide identity 与 singleton 规则

- `product_profile` 和 `product_vision` 是每个 Product 的 singleton 对象类型，而非每个 Project 一个。
- 其唯一性 key 必须限定在 Product 作用域，例如对活动/非 superseded singleton 对象使用 `(tenant_id, product_id, object_type)` 部分唯一约束。
- 其他对象 key 在 Product 内唯一，具体取决于该类型的 identity 策略。
- 修订编号按稳定对象 identity 编排。
- Product 版本编号是每个 Product 一条序列。
- Project link 撤回不会删除、拆分或重写 Product Cognition。

### 4.3 文档与 Git 命名空间

PC-01B V1.2 使用每个 Cognition Object 对应一个 Markdown 文档，Object Revision 与文档修订一一映射，Git 是正文权威。保留该契约，但文档应按稳定 Product key 命名空间组织。

拟议路径格式：

```text
products/{product_key}/pc/{object_type}/{object_key}.md
```

拟议文档 key：

```text
pc:{product_key}:{object_type}:{object_key}
```

最终路径/key 语法必须在实施前与现有 PCGIT 路径约束及允许字符核对。Product 重命名不得静默改变稳定 Product key 或重写历史路径。

## 5. Product Cognition 关系

### 5.1 PC-to-PC 关系

PC-to-PC 关系归 Product 所有。V1 中两个端点对象必须属于同一个 Product。关系修订保留不可变的端点 identity 和端点修订引用，遵循 PC-01B 的端点闭包规则。

不隐式允许跨 Product 关系。若未来需要，必须单独定义关系类别，并明确获得两个 Product owner 的授权。

### 5.2 PC-to-ProjC 实现关系

不得在 PC 内复制 ProjC 事实。使用既有 ProjC 实现关系，作为项目实现事实的权威 assertion，其语义如下：

- PC 端点：Product 作用域的 PC 对象，通常为 Product Feature Module 或 Business Capability。
- ProjC 端点：Project 作用域的 repository module。
- 关系：`implements`（或未来需要时注册更精确的子类型）。
- 确认权威：对于“某个 repository module 实现某个 Product 概念”这一事实主张，由 ProjC / Project 权限负责确认。
- Product 语义权威：PC 端点的含义和生命周期由 Product Owner / 获授权的 Product 审批者负责。
- 证据：精确的仓库、commit、代码位置、测试/构建证据，以及被引用的 PC 修订。
- 版本化：ProjC 关系修订不可变，并绑定其所断言的精确 PC 端点 identity/修订。
- 撤回或替换 Project–Product link 不得抹除历史实现证据；应使当前关联失效，同时保留审计轨迹。

这保留了既有 ProjC 原则：`owner_domain='project_cognition'` 控制实现事实的确认。它不会授予 Project Lead 修改 Product Vision 或批准 Product Capability 的权限。

Product 级检索/读取模型可以汇总所有关联 Project 的实现覆盖情况，但它是派生视图，不得成为第二个可写关系存储。

### 5.3 Product–Project link 不等于实现边

这是两种不同事实：

1. `core.product_project_link`：Project 与 Product 相关联。
2. ProjC `implements` 关系：某个具体 repository module 实现某个具体 Product PC 对象。

第一种事实不蕴含第二种事实。Product 可以在实现开始前关联 Project；Project 可能只实现某项能力的一部分；一项能力也可能跨越多个 Project。

## 6. 修订、版本与发布模型

除非另行重新批准，否则保留 PC-01B V1.2 不变量：

- Object 和 relationship 修订只追加。
- 一个 Object Revision 对应一个 PC 文档修订。
- 已发布 Cognition Version 不可变。
- Version Member 是完整快照，而非增量。
- Product Version 包含完整的、选定的 Product Object Revision 和 Product-owned Relationship Revision 集合。
- 一个版本中的每个 relationship revision，其端点修订都必须在同一个 Product 版本内闭包。
- 外部 ProjC relationship revision 不会被静默插入为 PC-owned version member。它们在各自领域/版本边界作为外部证据/覆盖引用。
- Product version 发布在 PC 数据库事务内原子完成，并将既有 Git/PostgreSQL 幂等与协调协议调整为 Product 作用域。

因此，Product Version 回答的是：“在这一时点，正式发布的 Product Cognition 是什么？”它不声称所有关联 Project 的代码都处于相同版本。技术实现状态由 ProjC 和源代码管理独立版本化。

## 7. 提案、审批与授权

### 7.1 提案生命周期

保留 PC-01B 中 PC 专用的 proposal/approval 聚合。提案锚定：

- `tenant_id`
- `product_id`
- 预期 Product Cognition version
- 提案内容 hash
- 提议的 object/relationship revision members
- 来源/证据引用
- 提案人和时间戳

审批决策不可变，并锚定提案 hash 和预期 Product version。过期提案必须被拒绝或 rebase；不得覆盖更新的 Product version 进行发布。

### 7.2 审批策略——Owner 已批准的 V1 权限边界

当前 Owner 已批准的 Team-wide 协作基线（2026-12-08 更新；见 [Product 作用域 PC 治理与审批 V1](PC-生产-治理-与-审批-V1.md)）：

- `core.product_member` 具有 `owner` 和 `member` 角色；Team 成员资格不会自动授予 Product 成员资格。
- Product Owner 拥有生命周期和 Owner 继任权限。Product Members 拥有普通 Product 管理和业务决策权限；对于普通决策，Owner 与 Member 是平等角色。
- 当前 Owner 已批准的 Team-wide 协作基线取代了早先仅限 Product Member 的策略：Product 所属 Team 中任何有效的人类 Team Member，都可以审批/拒绝并发布普通 Product PC，但必须遵循仅人类决策上下文和 Product 生命周期控制。
- 普通 Product PC 读取、协作或确认不要求存在 Product Member 行。
- Project Lead 和 Project Approver 不会因为 Project 角色或 Product–Project link 而获得 Product PC 权限。
- Team Owner 的恢复/初始任命权限不会自动授予受保护的 Product 生命周期权限。
- 在允许的范围内，AI agent 可以起草并提交提案；不能审批、拒绝或发布。
- 所属 Team 中任何有效的人类 Team Member 都可以审批/拒绝已提交的 Product PC 提案，并发布获批的 Product version；一次人类确认即足够，允许作者自行确认。
- AI/service principal 和仅具有 Project 角色的主体不得审批、拒绝或发布 Product PC。

Team-wide 人类确认边界取代早先 PC-PROD-14A–14C 仅限 Product Member 的规则。其余 PC-PROD-14D–14F 项目及精确 Product 生命周期状态仍需各自评审。现有 `core.approver_grant` 属于 Project 作用域，不得复用于 Product PC。

### 7.3 待关闭的审批矩阵

| 操作 | 拟议权限 | 状态 |
|---|---|---|
| 创建/编辑提案草稿 | Product Member 或具有明确能力授权的 AI proposer | 提议中 |
| 提交提案 | Product Member 或具有明确能力授权的 AI proposer | 提议中 |
| 审批/拒绝 Product PC 提案（L1/L2） | Product 所属 Team 中任何有效的人类 Team Member | **Owner 已批准 Team-wide 基线；允许作者自行确认** |
| 发布 Product Cognition version | 提案获批后，由 Product 所属 Team 中任何有效的人类 Team Member 执行 | **Owner 已批准 Team-wide 基线；一次确认即足够** |
| 确认 ProjC `implements` 事实 | ProjC 确认权限 | 既有领域边界；Product 策略不得覆盖 |

## 8. KB 与证据集成

KB 保持独立，可以向 PC 提供证据：

- KB 文档修订或记忆修订通过稳定 identity 加精确修订引用。
- source/evidence 记录来源领域、类型、ID、修订、locator，以及可用时的内容 hash。
- KB review approval 不等于 PC 语义审批。
- PC 提案可以引用 KB 证据，但 PC 发布仍由 PC 审批治理。
- 项目特定的代码/测试/commit 证据来自 ProjC 或源代码管理证据，不由 KB 重新持有。
- 证据验证状态（verified/refuted/conflicted/unverified）与 Product Cognition 生命周期状态和提案审批相互独立。

KB Team-shared Document/Memory 所有权缺口仍是独立的 KB 设计问题。Product 作用域 PC 不得通过向 KB 添加所有权列或将 KB 内容复制进 PC 来解决它。

## 9. 检索与读取模型影响

检索契约应区分 Product 语义作用域和 Project 技术作用域：

1. Product PC 检索按 `tenant_id + product_id` 过滤。
2. Project ProjC 检索按 `tenant_id + project_id` 过滤。
3. Product-to-Project 遍历遵循有效的 `core.product_project_link` 记录；仅在显式请求时才提供历史 link。
4. PC↔ProjC 遍历遵循显式、版本化关系引用；不得根据 Product–Project 关联本身推断实现关系。
5. 检索结果保留权威状态标签：current published、historical published、draft candidate、superseded 或 speculative。
6. 证据和关系路径必须区分直接支持与间接支持。
7. 每一跳都必须执行 Tenant 隔离；Product link 不得允许检索其他 Tenant 的无关记录。
8. Product-wide 覆盖情况是由 PC + 关联 ProjC + evidence 汇总出的派生读取模型，不是新的领域权威。

## 10. Project 作用域转换与旧数据

这是一个重大的实施风险，不得视为简单的列重命名。

当前 PC-01B V1.2 Schema 和实现均为 Project 作用域。本架构工作尚未确认线上数据库内容，也未确认现有 PC 行的数量和含义。因此：

- 不要假设不存在 PC 记录。
- 不要假设每条 Project 作用域 PC 行都能被分配给唯一 Product。
- 不要将每个关联 Project 中的 Product Profile/Vision/Capability 对象自动复制到新的 Product 作用域。
- 不要随意选择一个锚点 Project。
- 不要自动发布转换后的数据。
- 如果未来批准转换，应保留旧 ID 和来源信息。

建议的转换顺序：

1. **盘点：**检查每张现有 PC 表、行数、FK、文档路径、已发布版本、提案、证据和运行时消费者。必须针对目标环境和固定的源码 commit 执行。
2. **分类：**将记录识别为 Product 语义、Project 特定、重复、过时、冲突或无法解析。
3. **映射：**只有在 Product–Project 关联和语义所有权明确且有证据支持时，才将旧记录分配给 Product。
4. **协调：**冲突重复项和不明确的多 Product 所有权需要人工决策。不得由 AI 自动合并。
5. **规划：**Owner 于 2026-12-08 通过 PC-PROD-13 option B 重新开放历史迁移设计。见 [PC-PROD 旧数据迁移计划 V1](PC-生产-遗留-迁移-计划-V1.md)。拟议方向是在保持旧 Project 作用域行和 Git 历史不可变的前提下，分阶段、保留来源信息地导入新的 Product 作用域候选项。这**不**取代 PC-01A §6.7，也不授权执行盘点、迁移、回填、双写、发布或切换。要取代“零历史数据迁移”规则，必须另行获得 Owner 明确批准。
6. **执行：**只有在迁移计划、备份、dry run、回滚计划、数据不变量和验收测试均获批准并准备就绪后，才可执行。
7. **验证：**证明对象/修订/版本数量、文档 hash 连续性、关系端点闭包、提案/审批历史、Tenant 隔离和检索一致性。

**本文不批准任何迁移策略。** 在授权任何转换工作之前，必须明确协调当前 PC-01B 的零历史迁移边界。

## 11. 未决设计决策

| ID | 决策 | 建议 | 状态 |
|---|---|---|---|
| PC-PROD-01 | PC 规范作用域 | Product `product_id`；ProjC `project_id`；KB 独立 | **已批准——Owner，2026-12-08** |
| PC-PROD-02 | Product PC 审批权限 | Product 所属 Team 中任何有效的人类 Team Member；一次人类确认，作者可自行确认 | **已批准——Team-wide 协作基线取代早先仅限 Product Member 的规则** |
| PC-PROD-03 | 多 Product Project 策略 | 保留显式多对多 link；定义跨 Product 语义隔离 | 策略待定 |
| PC-PROD-04 | Product Feature Module 与 Repository Module | 保持 PC 和 ProjC 类型分离 | 建议；详细契约待定 |
| PC-PROD-05 | Product PC 到 Project Goal/Requirement | 显式版本化引用/证据；不转移权威 | 设计待定 |
| PC-PROD-06 | 共享 KB Document/Memory 所有权 | 单独作出 KB 决策 | 超出范围 |
| PC-PROD-07 | `page` / `interaction` / `domain_object` 分类 | 保留 Product 语义默认归属；澄清与工程/项目本地工件的边界 | 设计待定 |
| PC-PROD-08 | PCGIT Product 命名空间 | 使用稳定 Product key 命名空间 | 设计待定 |
| PC-PROD-09 | 旧 Project 作用域 PC 转换 | 先盘点；不得盲目迁移或发布 | 设计待定 |
| PC-PROD-10 | Product 作用域 approver grant 模型 | V1 不单独设置 grant；只有需要非成员 reviewer 时再评估 | **按建议 V1 不需要；等待 Owner 决策** |
| PC-PROD-11 | Product version 与外部 ProjC 覆盖快照 | PC version 持有 PC 对象/边；ProjC 引用仍独立版本化 | 设计待定 |
| PC-PROD-12 | Product PC 审批法定人数 | V1 由一名符合资格的 Product Member 审批；不要求多成员法定人数 | **2026-12-08 已批准（PC-PROD-14C）** |
| PC-PROD-13 | 旧 PC 迁移策略 | Owner 重新开放设计；拟议分阶段、保留来源信息导入，但在单独取代前 PC-01A §6.7 仍有效 | **设计进行中；禁止执行** |
| PC-PROD-14 | 协调 PC-01B Q-PC-08 与 Product 作用域 PC 授权 | 应用 Team-wide 人类协作基线；保留 Product 生命周期和受保护操作控制 | **Team-wide 基线取代 14A–14C；仍适用的 14D–14F 需单独评审** |

## 12. 非目标与实施门禁

本文不授权：

- 任何 SQL migration 或 Schema 修改。
- 修改 `ai-pm` 应用服务、API 路由、检索或授权代码。
- 任何线上数据库查询或数据变更。
- 任何 Product/Project 关联变更。
- 对现有 PC 数据进行任何自动转换、合并或发布。
- 任何 Product Cognition 审批或 KB 发布。
- 修改 Task、WorkPackage、Milestone、Run、Delivery、Review 或 Acceptance 语义。

实施前，Owner 必须批准详细逻辑模型、Product 授权模型、分类处置、PC↔ProjC 关系契约、检索行为和旧数据转换计划。之后再准备独立的物理 Schema/API 设计和实施任务集。

## 13. 源码基线

本模型参考现有 AI-PM 实现和 PC-01B V1.2 设计。物理设计前必须结合阅读以下规范源文档：

- [PC-01B 概览与决策](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md)
- [PC-01B 领域模型与生命周期](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-01-domain-model-and-lifecycle-v1.1.md)
- [PC-01B 核心表](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-02-core-tables-object-relationship-v1.1.md)
- [PC-01B 版本成员与端点闭包](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-03-version-member-and-closure-v1.1.md)
- [PC-01B 治理与可追溯性](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-04-governance-traceability-v1.1.md)
- [PC-01B 存储与跨领域集成](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-05-storage-cross-domain-v1.1.md)
- [PC-01B 约束与实施验证](https://github.com/Idevance/ai-pm/blob/master/result/架构/product-cognition/pc-01b/pc-01b-06-constraints-and-implementation-v1.1.md)
- [Product 聚合与 Product–Project 关联——migration 0038](https://github.com/Idevance/ai-pm/blob/master/migrations/0038_org_model_phase1.sql)
- [Product 成员资格——migration 0040](https://github.com/Idevance/ai-pm/blob/master/migrations/0040_product_membership.sql)
- [Product link 撤回——migration 0047](https://github.com/Idevance/ai-pm/blob/master/migrations/0047_product_link_withdraw.sql)
- [Product 稳定 key——migration 0049](https://github.com/Idevance/ai-pm/blob/master/migrations/0049_product_key.sql)

### 13.1 PC-01B V1.2 兼容性与取代关系

七份 PC-01B 源文件已在 `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42` 完成审查。其源 blob 记录在中央迁移评审中。PC-01B 仍是详细的历史设计输入，而非当前目标物理 Schema：

- **已被取代：**其中 PC 对象、修订、关系、版本、提案、文档和写入账本采用 Project 作用域的 `project_id` 所有权。Owner 决策 PC-PROD-01 将 PC 改为由 `product_id` 确定的 Product 作用域；ProjC 仍为 Project 作用域。
- **保留为兼容设计原则：**稳定对象/关系 identity、只追加修订、完整不可变的已发布快照、端点闭包、提案/成员锚定、不可变审批事实、来源/证据分离、Git/PostgreSQL 幂等和协调、同事务 audit/outbox、确定性 CAS 以及 Tenant 隔离。
- **需要调整：**所有复合 key/FK 和唯一性作用域都必须改为 Product 作用域；PC↔ProjC 关系跨越 Product/Project 作用域，必须验证 Product–Project 关联而不转移所有权；文档/Git 命名空间必须按 Product 寻址。
- **已被取代的治理假设：**不沿用 PC-01B 的 Project Lead/Approver 门禁。当前 Team-wide 协作基线允许所属 Team 中任何有效的人类 Team Member 确认并发布普通 Product PC，包括作者自行确认；AI/service principal 仍被禁止。
- **不因迁移而获批：**PC-01B V1.2 本身记录了待 Product Owner 最终评审及历史 R1–R5 后续事项。其 DDL、迁移顺序、表数量和 Project 作用域 FK 矩阵，不作为 Product 作用域实施指令采用。

因此，源基线是存在作用域冲突的兼容性来源，而不是可以机械移植的规范。任何物理 Schema、迁移、API 或消费者切换，都需要单独批准的 Product 作用域设计和实施授权。

## 14. PC-PROD-13 迁移设计补充

Owner 于 2026-12-08 选择 PC-PROD-13 option B：重新考虑历史迁移并准备计划，但不执行。详细提案单独维护在 [PC-PROD 旧数据迁移计划 V1](PC-生产-遗留-迁移-计划-V1.md)。原建议规划基线为 Strategy C：不可变的旧 Project 作用域来源，加上保留来源信息的 Product 作用域导入候选项，之后进行显式人工协调，并遵循正常 Product 发布治理。

这一历史建议已被 Owner 于 2026-12-16 确认的当前规划事实取代：系统尚未发布，且没有需要保留的历史业务数据。除非发现新证据且 Owner 明确重新开放此事项，否则不得执行其分阶段导入策略。本文不授权运行时盘点、数据库访问、Schema/代码变更、迁移、回填、双写、发布或切换。
