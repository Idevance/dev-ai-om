# 项目认知（ProjC）数据模型与治理基线 V1

- 日期：2026-12-16
- 状态：**已从冻结的源决策迁移为架构基线；仍有详细开放事项**
- 领域：项目认知（ProjC），规范 schema **projc.**
- 范围所有者：**project_id**（Project 范围）
- 文档权威：**Idevance/dev-ai-om**
- 实现权威：**Idevance/ai-pm**
- 源码实现评审基线：**Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42**
- 主要决策来源：[ProjC 对象注册表补充文件 V1.3](https://github.com/Idevance/ai-pm/blob/master/result/架构/four-domain/object-registry-v1.1-projc-addendum.md)，源 blob **d36fdf4c58c1df225a21d853c5381bc39249e1fd**；其底层 P3-11 架构基线于 2026-11-17 冻结，并保留 O-01…O-09 有界开放事项。
- 支持性实现证据：[P3-D04-02 Step 5 Batch 1 实现与验证报告](https://github.com/Idevance/ai-pm/blob/master/result/审计/ia-2026-11-16/P3-D04-02-Step5-Batch1-实施与验证报告-V1.0.md)，blob **3606532976d64508242d5ace474f2f26688db3d4**；[P3-11 代码证据包](https://github.com/Idevance/ai-pm/blob/master/result/审计/phase4-2026-11-16/P4-03-Phase2-V1.1-Independent-Review-Package/05-PC-ProjC-Code-Evidence.md)。
- 本文是领域/数据模型基线，并不声称每个 ProjC 对象族都具有生产入口，也不声称本次迁移重新运行了所有历史测试。

> **独立重写优先原则（2026-12-16）：** 对于在 [`Idevance/congition`](https://github.com/Idevance/congition) 中进行的全新实现，具有约束力的架构是 [KB / PC / ProjC 独立重构架构基线 V1](KB-PC-PROJC-独立-重构-架构-基线-V1.md)。本文档保留为领域、历史和设计证据。除非某项细节经过单独重新验证，并被纳入新的服务专属契约，否则本文档中的遗留实现细节、模式、API、存储拓扑、物理模型和迁移计划均不约束新实现。当前由 Owner 确认的领域边界、安全策略和 CUT 行为仍是具有约束力的输入。下文的状态和实现引用描述的是本文档的历史范围，不代表新重写项目的状态。

## 1. 领域边界与命名

**ProjC 表示 Project Cognition（项目认知）。** 它捕获单个 Project 及其仓库的技术现实和结构。它不是 Product Cognition（PC），两个领域不得合并。

| 领域 | 规范所有者 | 所有内容 |
|---|---|---|
| 产品认知（PC） | product_id（Owner 批准的目标边界） | 产品含义：愿景、能力、Product Feature Modules、产品语义和决策 |
| 项目认知（ProjC） | project_id | Project/仓库事实：仓库、技术栈、仓库模块、技术观察和实现断言 |
| 知识库（KB） | 独立 KB 领域 | Documents、memories、修订、sources 和知识证据 |

PC-PROD-01 于 2026-12-08 批准 PC 采用 Product 范围。ProjC 仍采用 Project 范围。Product–Project 关联不是实现断言，也不会转移任一领域对象的所有权。

在 Product Cognition 被拆分出来之前，历史文档曾使用“PC”表示 Project Cognition。引用旧记录时保留历史术语；所有新文档中，PC 表示 Product Cognition，ProjC 表示 Project Cognition。

## 2. 对象分类体系

冻结的 ProjC 注册表定义三种对象类型：

| 类型键 | 层级 | 含义 |
|---|---|---|
| repository | L1_identity | 仓库身份及仓库级技术事实 |
| tech_stack | L2_structure | 语言、框架、运行时、基础设施和技术选型 |
| repository_module | L2_structure | 仓库内部的技术模块/组件 |

三种类型都采用 Project 范围。V1 注册表将 object_type_singleton() 设为 false；这些不是 Product Profile/Vision 单例对象。

ProjC 的 repository_module 不等于 PC 的 feature_module。前者描述代码/仓库结构；后者描述 Product 能力/模块。不得仅因代码结构、Rust 类型、SQL 表和仓库事实的名称与 Product 分类条目相似，就将其提升为 Product 业务概念。

## 3. 聚合模型

即使实现模式有意保持镜像，逻辑聚合也独立于 PC。

| 聚合 | ProjC 实体 | 职责 |
|---|---|---|
| 对象身份与修订 | cognition_object、cognition_revision | 稳定的 Project 范围对象身份及只追加修订历史 |
| 文档内容 | document、document_revision | Markdown/文档正文和修订内容；当前源补充文件记录 PostgreSQL 内容权威，以及 Git 相对目标状态的偏差 |
| 已发布版本 | cognition_version、version_member | 具有版本序列和快照哈希的不可变完整发布快照 |
| 提案与审批 | proposal、proposal_member、approval | 候选变更集、成员集合、审批锚点和正式决策事实 |
| 来源溯源 | source、evidence | 基于 DomainRef 的来源指针，以及附加到认知修订的证据 |
| 类型化关系 | relationship_type、relationship、relationship_revision | Project 所有的类型化关系和不可变端点语义 |
| 冲突 | conflict、conflict_object | 人工管理的冲突，以及冻结范围内的对象/关系 |
| 幂等写入台账 | write_operation | 命令幂等性、请求指纹和恢复状态 |
| 类型注册表 | object_type | 受控的 ProjC 对象分类体系 |

实现源码描述共有 18 张 ProjC 表：13 张由 migration 0025 创建，另外 5 张由 migration 0026 添加。后续 migrations 增加了约束和保护。这份表清单是所引用源码基线上的实现事实，不是第二套模式权威；精确 DDL 仍以 AI-PM migrations 为准。

## 4. 关系模型与权威性

冻结的 V1 关系注册表包含两种初始关系类型：

- **depends_on**：ProjC 内部关系。
- **implements**：ProjC repository_module 声明其实现了 Product PC feature_module。

implements 关系归 Project 所有。其确认权属于 ProjC / Project 领域，由 `projc.relationship_type.owner_domain = 'project_cognition'` 表示。这与目标对象的所有权领域有意分开。绝不能将关系确认权威和端点对象所有权合并为同一个 Domain 字段。

Product–Project 链接与实现边表达不同事实：

1. Product–Project 关联：该 Project 与该 Product 相关联。
2. ProjC implements：这个特定仓库模块实现了这个特定 Product PC 对象，并由证据和修订引用支持。

Product 链接不意味着已经实现。一个 Product 能力可以由多个 Projects 实现；在策略允许时，一个 Project 也可以为多个 Products 做出贡献。实现断言不会批准、修改或发布被引用的 Product PC 对象。

**PC-PROD 协调依赖：** 旧 ProjC 补充文件的 implements 目标是 pc.feature_module，最初基于 Project 范围的 PC 设计。PC 现已根据 Owner 决策改为 Product 范围。关系语义仍然有效，但在声称端到端契约完整之前，必须依据已批准的 Product 范围 PC 模型协调端点解析、Product–Project 关联检查、修订固定和跨范围 Tenant 校验。

## 5. Source 与 Evidence

- `projc.source` 记录类型化的四字段目标引用：目标领域、类型、ID 和可选的精确目标修订；适当时还带有明确的缺失修订原因。
- `projc.evidence` 针对 ProjC cognition revision 记录证据，并使用稳定的证据身份/唯一性规则。
- Source 和 Evidence 不同：Source 标识信息来源；Evidence 记录针对某个认知修订的具体支持/反驳材料。
- 置信度不等于正式确认。高置信度、成功的分析运行或来源指针都不会发布 ProjC 事实。
- 冻结的补充文件将 SOURCE 评为 **INTEGRATED**，而非 COMPLETE：生产分析路径会注册它，但行级幂等性依赖调用方“每次分析一个 source”的约定，而不是自然键去重保证。
- 冻结的补充文件基于 Evidence 身份唯一性保护，将 EVIDENCE 评为 **COMPLETE**。

跨领域 DomainRef 契约在所有者存储记录上使用目标侧 target_domain / target_type / target_id / target_revision_id，以及 revision_missing_reason。抽象契约中的 revision_context 与存储字段 target_revision_id 命名仍是明确的 O-09 协调事项。引用通道注册表中的条目标记为 ReadOnly，并不意味着所有引用解析或检索能力都已开放。

## 6. 提案、审批与发布生命周期

ProjC 正式化路径如下：

1. 分析或授权调用方创建/更新草稿对象；允许 AI/服务起草，但仍属于非正式内容。
2. 提案捕获拟议对象/关系修订成员、预期当前版本和提案内容哈希。
3. 提交提案；提案成员集合被锚定，提交后不能静默扩展。
4. 当前所属 Team 治理模型授权的人类批准或拒绝提案。
5. 通过 ProjC 发布事务执行发布：校验审批锚点和预期版本（CAS），检查未解决的 L3 冲突，创建不可变版本和完整 version-member 快照，记录审计及 outbox 事实，推进提案/对象生命周期，并完成幂等台账。
6. 使用相同已完成操作身份重放时，返回先前的发布回执；过期的预期版本尝试必须失败，不得覆盖较新版本。

源码实现将发布操作描述为原子数据库事务，其中包含 advisory lock、write-operation 幂等性、proposal/approval 行锁、规范成员哈希、版本/成员插入、端点闭合、同事务 audit/outbox 和提案状态转换。

### 6.1 人类决策关口

早期 P3-11 源文档使用“human + A3”以及较旧的 Project Lead/Approver 角色术语。当前中央 Owner 方向是 Team 全域协作：Project 所属 Team 的任何活跃人类成员都可以创建、评审、确认和发布普通 ProjC 变更，包括作者自行确认。Project Lead/Approver 不再是普通认知流程的额外关口。AI/Agent/Service 主体可以准备提案，但不能执行正式的人类决策或发布。

根据中央认知记录，这是当前中央治理目标，并已通过合并的 AI-PM PR #55 实现（合并提交 44bd2be64838032f409708d817d80c7959c0ded3）。它取代旧的仅限 Project 角色的权限措辞。它不会取消 Tenant/Team 隔离、审计、CAS、生命周期或受保护操作检查。

### 6.2 冲突与 L3 冻结

ProjC 拥有自己的 conflict 和 conflict_object 记录。旧的 pc.conflict 路径属于 Legacy / Not for New Use；不得将其重命名或改作 ProjC 冲突存储。

未解决的冲突会在提案提交、审批和发布时冻结相关范围。人工解决/驳回冲突后，当冲突集合不再包含未解决项时，冻结解除。冲突记录及其范围与提案审批和发布状态相互独立。

## 7. 分析集成与事件边界

P3-11 实现记录定义了双领域分析交接：

- `mark_analyzed` 在同一事务中注册 `pc_source_id` 和 `projc_source_id`。
- 对新的已分析报告而言，缺少 ProjC source 属于硬失败；该失败记录在 `analysis_report.analyze_gate_failed` 中。
- 双来源迁移之前的历史行可以作为显式 Legacy 处理；关闭处理记录 `projc_branch:"legacy_no_source"`，而不是静默假装 ProjC 分支已经运行。
- 报告关闭时，通过独立的发布路径/事务分发已批准的 PC 和 ProjC 提案，并分别跟踪 ProjC applied、withdrawn 和 publish-failed 计数。
- ProjC 事件族包括 `projc.change_proposed` 和 `projc.cognition.version_published`；事件生产方是 ProjC 服务，Platform 消费这些事件以实现可追溯性。

这些契约在分析协调工作流的同时，保留了领域权威的独立性。

## 8. 实现证据与状态

冻结的对象注册表补充文件 V1.3 将架构决策状态与实现状态分开。下表保留其报告状态；本中央重写不会静默提升这些状态。

| 能力 | 源补充文件状态 | 限定说明 |
|---|---|---|
| Object / Revision | COMPLETE | 分析路径创建三种已注册对象类型；记录修订身份和内容哈希 |
| Version / Proposal | COMPLETE | T-2 正式提案/发布路径报告为完成 |
| Source | INTEGRATED | 生产分析调用路径存在；幂等性依赖调用方约定 |
| Evidence | COMPLETE | 已报告 Evidence 身份唯一性 |
| Relationship | IMPLEMENTED | 服务和测试存在；V1.3 中生产起草入口仍待完成 |
| Conflict | IMPLEMENTED | 服务和 L3 冻结消费者存在；V1.3 中生产注册/解决入口仍待完成 |
| Unified retrieval | 补充文件中未实现 | 已分配 P3-10；本基线不开放 ProjC 检索通道 |

后续实现证据必须作为带日期的增量应用，而不是重写历史 V1.3 状态列：

- Migrations 0030 和 0035 为 cognition revisions、version members 和 cognition-version 删除增加 ProjC 不可变保护，并配有相应 mirror-guard 测试。
- Migration 0036 增加 Project 范围的主身份/业务身份约束。
- Migration 0037 增加 79 条外键边和 12 条 FK 引用唯一性约束；应用前预检报告孤儿记录为零。
- `projc_mirror_guards.rs` 记录了覆盖至 0037 的完整迁移测试夹具，并断言相关保护/约束清单。
- 当前源码中存在 ProjC object、proposal、publish、relationship、conflict 和 evidence 服务文件；`projc_formal_chain.rs` 包含提案、审批、发布、关系和冲突流程的集成覆盖。

**验证限制：** 本次迁移检查了当前默认分支文件和历史实现报告；没有运行 Cargo 测试，没有将迁移应用到实时数据库，也没有检查生产运行时状态。2026-11-18 的 PASS/验收声明仍归属于其原始报告和环境。不得将源码文件存在视为新近测试通过。

## 9. 跨领域与检索约束

- ProjC 是 Project 范围，必须按 tenant + Project 过滤。
- 已批准的目标模型中，PC 是 Product 范围；跨领域 implements 引用需要明确的关联感知授权和精确修订语义。
- KB 保持独立；证据引用不会授予 KB 写入或发布权。
- Requirements、Design、ADR、Task、Delivery 和 Analysis 仍由各自领域所有。
- 关系的 owner_domain 标识谁有权确认该关系，不标识端点的所属领域。
- 冻结注册表将 Project Cognition 目标引用通道记录为 ReadOnly。不得仅因存在 DomainRef 值或关系表，就推断一般 ProjC 检索、图扩展或跨 Project 遍历已经启用。
- 完整的跨 schema 引用解析仍处于 O-01 定义的 Partial 状态；O-02 和 O-09 涉及引用语义及命名协调。保留冻结 P3-D04 基线中的 O-01…O-09 开放事项台账。

## 10. 开放事项与非目标

本基线不关闭 P3-D04 的 O-01…O-09 开放事项。尤其包括：
- O-01：完整的跨 schema 解析器及校验行为。
- O-02：引用完整性和失败语义。
- O-05：替换/退役遗留 S01-04 认知通道及其完成条件。
- O-06：生产 ProjC Conflict 注册/解决入口和产品场景。
- O-07：统一检索集成。
- O-09：revision_context ↔ target_revision_id 命名/语义映射。
其他 O 项仍在源决策台账中跟踪；不得假设上述缩略列表取代了该台账。

非目标：
1. 合并 ProjC 和 PC 的 schema 或业务权威。
2. 将 repository_module 视为 Product feature_module。
3. 将 Product–Project 关联视为 implements 关系。
4. 允许 AI/服务主体确认或发布正式 ProjC 认知。
5. 使用 pc.conflict 作为 ProjC 冲突存储。
6. 声称完整跨 schema 解析器或 ProjC 检索通道已经存在。
7. 将旧审计快照视为当前实现事实。
8. 授权 schema/API/代码变更或历史数据迁移。

## 11. 源迁移处置

| 来源 | 材料 | 处置 |
|---|---|---|
| ProjC 对象注册表补充文件 V1.3 | 对象分类体系、owner_domain、DomainRef、R-01…R-10、实现状态标准、O-01…O-09 | 核心领域决策在此重写；保留原始冻结状态和开放事项 |
| P3-11 实现与验收报告 | 0025…0027、正式链路、Worker 交接、关闭拆分、Source/Evidence 集成 | 保留历史验收声明，并标明精确源基线和环境 |
| P3-D04-02 Step 5/6 证据 | 0029…0037 约束/保护/外键及对应测试 | 纳入后续增量；本次迁移未重新执行 |
| P4-03 代码证据包 | 早期 PC/ProjC 代码现实快照 | 仅作为历史证据；若已被 0030…0037 或后续 Owner 决策取代，不得重复描述为当前事实 |
| PC-PROD 中央设计系列 | Product 范围 PC 和 PC↔ProjC 契约 | PC 范围转换及 implements 端点协调仍是跨文档依赖 |

**迁移状态：PARTIAL_MIGRATION。** ProjC 的稳定领域模型和治理边界已集中记录。详细 DDL、API/工具 schema、测试映射、迁移执行日志和未解决的 P3-D04 决策台账仍保留在 AI-PM，作为实现证据和决策历史。

## CUT 消费与规范内容权威

ProjC 作为独立认知权威之一，参与 [CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)。

AI-PM 将每个经用户确认的 CUT 交付给 ProjC。由 ProjC（而不是 AI-PM 或 LLM）决定候选内容是否属于项目认知，以及是否应吸收。ProjC 的最终结果为 `accepted`、`discarded` 或终态 `failed`；这些结果独立于 KB 和 PC。

对于 `accepted`，ProjC 必须将完成的、由 ProjC 所有的 Markdown 更新提交到其权威 Git 历史，保留 commit SHA 和更新定位信息，持久化最终请求结果，然后回调 AI-PM。临时 Git 故障属于内部恢复事项，不应立即判定为 `failed`。`discarded` 不需要 Git commit。

ProjC 可以单独请求 AI-PM 创建后续 Tasks。ProjC 拥有自己的 `todo.md` 跟踪清单；AI-PM 仍是 Task 身份和生命周期的权威方。CUT 消费与后续 Task 创建相互独立。

**权威迁移缺口：** 本基线当前实现证据记录 PostgreSQL 是 `projc.document_revision.content` 的内容存储；仅有 `git_commit_sha` 字段并不能证明 Git 权威。Owner 方向和 CUT V1 要求 Markdown + Git 成为 ProjC 认知事实的规范权威，PostgreSQL 仅限于明确分类的运行/治理状态和可重建投影。必须先完成 Git 写入、commit 证据、协调和恢复设计并执行迁移，才能声称 CUT `accepted` 契约已经实现。这是目标契约，不是迁移已经发生的声明。
