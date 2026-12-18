# 知识库（KB）

- 状态：**基线已整合；实现细节仍需持续刷新证据**
- 规范实现域：`kb.*`
- 源码基线：[AI-PM 当前源码](https://github.com/Idevance/ai-pm/tree/1e85c77d75cf145838f1068f3c1850fe07261f3d)

> **独立重写优先原则（2026-12-16）：** 对于在 [`Idevance/congition`](https://github.com/Idevance/congition) 中进行的全新实现，具有约束力的架构是 [KB / PC / ProjC 独立重构架构基线 V1](KB-PC-PROJC-独立-重构-架构-基线-V1.md)。本文档保留为领域、历史和设计证据。除非某项细节经过单独重新验证，并被纳入新的服务专属契约，否则本文档中的遗留实现细节、模式、API、存储拓扑、物理模型和迁移计划均不约束新实现。当前由 Owner 确认的领域边界、安全策略和 CUT 行为仍是具有约束力的输入。下文的状态和实现引用描述的是本文档的历史范围，不代表新重写项目的状态。

## 目的

KB 管理知识资产及其来源溯源。其概念范围包括 Source、Document 及不可变的 Document Revision、工作上下文 Memory 及不可变的 Memory Revision/Reference、索引状态，以及与使用知识的 Project 之间的链接。Document 保存持久知识；Memory 主要提供简洁、对新鲜度敏感的持续工作上下文。

KB 不等同于产品认知（PC）或项目认知（ProjC）。产品能力属于 PC；仓库和技术事实属于 ProjC；可复用文档和记忆属于 KB。即使 Requirements、ADR 和 Tasks 被 KB 索引或引用，它们仍由各自领域所有。

## 运行特征与规模

**Owner 提供的工作原则（2026-12-09；这是待验证的设计输入，尚未冻结为存储决策）：**

- KB 是**读取密集、追加密集、修改相对较少**的领域。预计它会增长为大型、长期存在的历史知识语料库。
- PC 和 ProjC 属于**新增 / 修订 / 读取**领域：随着产品意图和项目技术现实演进，其结构化认知会更频繁地变化。
- KB 必须优先优化历史的保留、定位、引用和比较。更正或新的理解通常应新增 Source/Document Revision/Memory Revision，或建立明确的取代关系，而不是删除或静默改写既有知识。
- PC 和 ProjC 必须通过不可变修订、提案、人类决策和已发布快照支持频繁的受治理变更。“频繁修改”意味着频繁创建新修订，而不是原地修改已发布事实。
- KB 的规模意味着检索、索引、去重、摄取幂等性、保留、权威性过滤，以及历史/当前内容区分，都是一等架构关注点，而不是后续 UI 增强项。

该运行特征**尚未**决定分区、归档层级、保留/删除策略、向量能力启用或具体数据库/存储引擎。这些决策需要语料库规模、文件大小分布、查询模式、保留/法律要求和运维证据。

## 历史架构：从 llm_wiki 到当前混合方案

KB 最初的方向受到 **llm_wiki** 启发。2026-11-09 的 AI-PM 历史设计记录显示，架构逐步演化为混合方案，而非照搬 llm_wiki：

1. **知识生产借鉴 llm_wiki 的运行循环：** 摄取、索引和 lint；保留不可变原始来源；依据内容哈希增量处理；生成可导航知识，并检测过期、孤立或冲突内容。
2. **检索借鉴 PageIndex 的层级导航模型：** 文档/章节层级、锚点和有界证据检索，并结合关键词/全文检索以及后续可选的向量通道。
3. **治理保留 AI-PM 原生方式：** 生成内容进入草稿/候选修订和提案，然后经过人工确认；LLM 不得直接覆盖源文件或发布正式认知。
4. **版本历史是有意设置的差异化能力：** 设计明确拒绝把政策/指令的多个连续版本压平为一个 Wiki 页面。稳定的文档/文档族身份和只追加修订可保留被取代的历史；普通当前检索应优先使用当前已发布修订，而在明确请求时仍可检索历史版本。
5. **结构化认知保持独立：** KB 保留来源、提取文档和可复用记忆；产品含义和技术项目事实分别作为候选内容提交到 PC 和 ProjC，并由各自的生命周期和权威规则管理。

历史参考：AI-PM `result/架构/knowledge-services/kb-pc-knowledge-layer-model-selection-v1.md`（2026-11-09；记录为选型/决策草案，并不能证明其中所有拟议操作都已实现）。该设计预期的映射是：原始来源 → `kb.source`，提取后的 Wiki 类内容 → `kb.document_revision`，结构化知识 → `kb.memory` 以及受治理的 PC/ProjC 候选内容。它还要求索引/目录视图和 lint 操作；当前代码证据并不能证明完整的 llm_wiki 风格摄取/索引/lint 循环或完整 Wiki 页面/目录工作流已经投入运行。

### 实现中的变化

后续实现落地了该设计的重要部分：
- `kb.source` / `kb.source_project`：来源身份和 Project 关联。
- `kb.document` / `kb.document_revision`：文档身份、修订生命周期和解析/整理后的内容；当前 `kb.*` 在 PostgreSQL 中存储内容，这是相对于 Markdown + Git 目标的已知偏差。
- `kb.memory` / `kb.memory_revision` / `kb.memory_ref`：结构化记忆提案、人工评审和类型化引用。
- Section FTS 和 RetrievalPort 基础能力：可搜索的派生投影及感知证据的检索。

但原始目标并未端到端完成。尤其是，遗留的 Git 支撑的 `ai.project_document` 技术栈与较新的 PostgreSQL 内容支撑的 `kb.document` 技术栈并存；从提取内容到生成 Memory 的流程，以及完整的 lint/目录循环，都有已记录缺口；在检查的 master 中，当前 KB Document/Memory 存储仍绑定到 Project。当前 Section FTS 实现不得描述为完整的 PageIndex 或完整 llm_wiki 替代品。

## 核心模型与权威性

| 概念 | 职责 | 权威规则 |
|---|---|---|
| Source | 知识的来源和溯源 | 保留来源身份及可追溯性 |
| Document | 稳定的知识/文档身份 | 文档元数据和文档族身份与修订内容相互独立 |
| Document Revision | 版本化正文及生命周期 | 修订内容是权威内容；搜索索引属于派生数据 |
| Memory | 与当前情况一致的简洁、短期工作上下文摘要 | 必须标明范围、新鲜度和权威来源引用；不能成为第二套 Task/ProjC/PC 状态或事实权威 |
| Memory Revision / Reference | 不可变上下文快照，以及指向精确证据的类型化引用 | 每次内容变化都创建新修订；人工确认/发布决定哪个修订为当前版本；被取代修订仍可按历史地址访问 |
| Index / Section / Retrieval projection | 搜索和导航加速 | 属于派生、可重建数据；永远不能替代权威正文或生命周期状态 |

KB 内容权威目标是 **Markdown + Git**，Markdown Front Matter 承载规范文档元数据。PostgreSQL 是辅助性的派生查询/运行投影：可以保存解析后的元数据、标识符、哈希、Git 引用、工作流投影和可重建索引，但不得独立重新定义 KB 规范内容。检查到的 `kb.*` 实现将修订内容物理存储在 PostgreSQL 中；这是已知且已承认的偏差，不代表决定将 PostgreSQL 作为 KB 内容权威。PageIndex、BM25/tsvector 和 embeddings 都是派生检索结构，不得成为相互竞争的内容存储。

## Markdown 权威性与 Front Matter

**Owner 澄清（2026-12-09）：Markdown 是 KB 内容的唯一权威；数据库是用于查询的辅助层。** 规范 Markdown 文档应携带精简、带版本的 YAML Front Matter，用于描述其身份、类型和语义元数据。LLM 或服务可以先检查该头部，理解文档是什么以及是否相关，然后在需要时读取 Markdown 正文和精确修订。不应要求每篇文档的正文都提升为数据库权威记录。

数据库仍是有用且必要的派生查询/运行层：解析后的元数据、稳定查找键、Git commit/blob 标识符、哈希、当前版本指针、处理/工作流投影、权限评估输入，以及可重建的章节/搜索索引。DB 投影必须能够依据规范 Markdown + Git 及明确的外部工作流事件进行协调/重建。它不得静默覆盖 Markdown 内容，也不得成为第二个主要权威。

Front Matter 本身不是授权机制。Project/Product 引用描述关联或适用范围，而不是所有权或访问授权；服务在返回文档前必须执行访问控制。二进制原件仍是 Source/Artifact 资产，应由 Markdown 引用，而不是用 Markdown 文本替代。

仅供说明（模式和字段尚未冻结）：

```yaml
---
kb_schema: "1"
id: "kbdoc_..."
kind: "document"
tenant: "tenant_..."
title: "OAuth 2.0 Integration Guide"
source_refs: ["kbsource_..."]
project_refs: ["project_..."]
product_refs: ["product_..."]
tags: [identity, oauth]
---
```

在 Front Matter 中保留稳定的语义元数据；不要把每个可变运行字段或大型 ACL 矩阵都复制进 YAML。将规范元数据与派生索引列及高频变化的运行状态分开。Git 迁移不在 Phase 3 的关键路径中，但这不意味着放弃 Markdown + Git 目标，也不允许 PG/Git 双主写入。

## 确认与发布

具有约束力的规则是：**AI 可以准备候选知识，但不能自行使其成为正式权威内容。**

- 草稿摄取/分析与确认、发布是不同环节。
- **目标策略：** 所属 Team 的任何活跃人类成员都可以确认 Document Revision 或评审 Memory；一次人类确认即可，作者可以确认自己的候选内容。
- AI/Agent/Service 主体可以准备或摄取候选内容，但不能执行正式的人类确认。
- Team Owner 和 Team Member 享有相同的普通知识确认权限；仅 Team Owner 可执行的控制仅保留给 Team 管理和受保护操作。
- **已在合并源码中实现（PR #55，2026-12-13；合并提交 `44bd2be64838032f409708d817d80c7959c0ded3`）：** 确认关口不再要求 Project 成员资格——Project 所属 Team 的任何活跃人类成员均可确认（统一关口 `ensure_governance_authorized`；要求交互式人类上下文；保留 CAS/待确认修订/审计）。KB Document/Memory **存储**仍绑定 Project；迁移到 Team 所有的存储仍是实现缺口，而非已实现能力。DEV-TASK-027 审计基线 `1e85c77d` 早于此次合并，其历史发现仍固定在该基线上。
- 已发布修订及其事件驱动下游索引。
- 除非单独授权的草稿检查模式明确另有规定，否则检索正式答案时必须排除草稿。
- 证据必须保留领域、对象身份、修订、权威状态和来源溯源信息。

代码/领域审计将 KB 文档确认路径和 Memory 评审路径记录为有人类关口。上述 Team 全域目标规则取代当前仅 Project Member 可确认的关口，但不会自动改变运行时行为。参见[领域模型审计](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/result/审计/ia-2026-11-16/P3-D04-01-%E9%A2%86%E5%9F%9F%E6%A8%A1%E5%9E%8B%E7%8E%B0%E7%8A%B6%E8%B0%83%E6%9F%A5%E6%8A%A5-v1.1.md)。

## 所有权范围：目标与已观察到的实现

必须明确保留以下重要差异：

- 架构/领域决策：KB Source、Document 和 Memory 预期是 Team 级共享知识资产；Project 是关联/使用上下文，而不是资产所有者。
- 引用审计中观察到的模式：`kb.source` 支持 Team 级所有权和 Project 关联，而 `kb.document` 与 `kb.memory` 仍要求单一的 `project_id`。
- 因此，在模式和服务路径证明之前，不得将完整的 Team 级、多 Project Document/Memory 所有权描述为已实现。应将其跟踪为实现缺口，而不是新的设计选择。

## 检索契约

统一检索设计涵盖：

1. 感知意图的查询规划和确定性策略校验。
2. 仅 PC、仅 KB、PC+KB 组合以及跨领域检索模式。
3. 结构化实体/关系检索、关键词/BM25、PageIndex 导航和受门控的向量检索。
4. 受控多跳遍历，遵守 Tenant/Team 边界、已注册关系类型、循环检测，以及跳数/候选项/时间预算。
5. RRF 融合、去重和重排序。
6. 感知权威性和版本的上下文组装，并携带证据引用。

实现任务手册记录了已完成的工作包及后续受门控能力。当前文档基线不得暗示所有检索通道都已启用：向量/embedding 及其他明确受门控的工作，在源码、迁移和 CI 提供证据并解除门控之前，仍保持受限状态。

规范设计参考：
- [认知检索架构基线 V1](../architecture/认知-检索-架构-基线-V1.md) — PC、KB 和 S02 之间的项目级核心检索契约。
- [PC / KB 检索技术设计基线](https://github.com/Idevance/ai-pm/blob/master/result/架构/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md) — 源设计和实现细节；仍在本地保留。
- [统一检索实现任务手册](https://github.com/Idevance/ai-pm/blob/master/result/架构/knowledge-services/pc-kb-unified-retrieval-implementation-taskbook-v1.md) — 源码级 WP、代码和测试细节；实施前应针对当前代码重新验证。

## 当前能力状态

| 能力 | 状态 | 限定说明 |
|---|---|---|
| KB source/document/memory 领域模型 | `IMPLEMENTED` | 领域/模式/服务结构已存在；具体功能完整性必须与当前测试证据对应 |
| 具有人类关口的文档修订确认 | `IMPLEMENTED`（合并源码） | 所属 Team 人类确认已通过 ai-pm PR #55 于 2026-12-13 合并（`44bd2be6`）；保留交互式人类 + CAS 保护；DEV-TASK-027 固定的 `1e85c77d` 基线早于此次合并 |
| 具有人类关口的 Memory 评审 | `IMPLEMENTED`（合并源码） | 交互式人类的路由可见性现已覆盖 Team 全域；保留仅人类可评审、CAS 和待处理修订检查；通过 ai-pm PR #55 于 2026-12-13 合并（`44bd2be6`） |
| 已发布修订索引流水线 | `PARTIALLY_IMPLEMENTED` | 检索任务手册记录了事件/索引流水线工作；作出更强声明前应刷新精确的默认分支 CI 证据 |
| Team 级多 Project Document/Memory 关联 | `PARTIALLY_IMPLEMENTED` | 读取/协作访问现遵循 Project 所属 Team；Team 所有的**存储**迁移（Source/Document/Memory 脱离单 Project 绑定）仍待完成 |
| 向量/embedding 检索 | `PROPOSED` / 受门控 | 门控明确解除前，不得声称可用 |
| 感知统一权威/版本/证据的检索 | `PARTIALLY_IMPLEMENTED` | 已有设计和实现工作包；检索校验器现按调用通道强制 Team 边界（2026-12-09）；各路径及端到端行为仍需独立验证 |

## 非目标与不变量

- 不要将 KB 变成所有业务对象的通用存储桶。
- 不要把搜索索引、embeddings 或 PageIndex 视为权威内容。
- 不允许 AI/worker 输出绕过人工确认。
- 不要混淆 Project 关联与授权或所有权。
- 不要把 PC 和 ProjC 的所有权合并到 KB。

## Team 全域访问目标

根据 [Idevance AI 知识与访问基线 V1.1](../designs/Idevance-AI-知识-与-访问-基线-V1.md)，KB 是 Team 共享知识。Team 的任何活跃人类 Team Member 都可以读取并协作处理该 Team 所有的 KB 资产，无需 Project Member 授权。Project 关联用于标识用途/上下文和来源，而不是 ACL。

**已实现的访问路径（2026-12-09）：** KB Document/Memory 可见性和确认遵循绑定 Project 的所属 Team（`feat/team-wide-collaboration-greenfield` 上的 `CallerScope` 谓词 + 统一治理关口）。**存储**迁移——Team 所有的 Source/Document/Memory，并支持可选 Project 关联——仍是已设计目标，而不是已实现模式；不得将其描述为已经可用。继续保留草稿/已发布权威状态、修订不可变性、证据溯源、CAS 和人工确认保护。

## Markdown/Git 存储拓扑

下一阶段存储和 Front Matter 提案维护在 [KB Markdown + Git 存储拓扑与 Front Matter 设计 V1](../designs/KB-Markdown-Git-存储-拓扑-V1.md)。Memory 新鲜度、来源变化失效、刷新和跨领域上下文组装则在 [KB 记忆新鲜度与上下文组装设计 V1](../designs/KB-记忆-新鲜度-与-上下文-组装-V1.md) 中单独规定。该方案将 Team 所有的逻辑 KB 语料库视为稳定抽象，将每个 Team 一个仓库评估为暂定物理方案，并在等待证据期间保留仓库分片、最终 Front Matter 字段、发布协议和投影恢复等开放问题。该提案不是实现授权，也不是已冻结的架构决策。

## Memory 语义：工作上下文，而非第二个知识权威

**Owner 澄清（2026-12-09）：** Memory 主要指与当前开发情况一致的浅层、短期工作记忆。其目的是让 AI 快速恢复继续当前工作所需的上下文，而不是把每个持久事实或历史记录都变成 Memory。

预期分工如下：

- **Memory：** 简洁的当前状态上下文，限定在相关 Project/工作流范围内，并携带观察/新鲜度信息及指向来源证据的链接。
- **Task / WorkPackage / Delivery：** 权威的执行进度、状态、分配和运行结果。Memory 可以总结这些信息，但不得维护一套竞争性的状态台账。
- **ProjC：** 权威且受治理的项目/仓库技术认知。Memory 应指向相关 ProjC 对象/修订，而不是将其复制成独立事实。
- **PC：** 权威的产品认知。Memory 可以包含相关 PC 引用，但不能吸收 Product 所有的含义。
- **Document / Requirement / ADR：** 持久指南、规范、决策和历史知识仍保留在各自权威领域。不能仅因 AI 可能需要它们作为上下文，就将其重新归类为 Memory。

因此，Memory 应当有选择且简洁：当前什么最重要、为何重要、何时观察到，以及权威证据存放在哪里。过期上下文必须可检测、可刷新。这是工作上下文层，不是对完整 KB 语料库检索的替代。

### Memory Revision 策略——已确认选项 C（2026-12-09）

对于一个稳定的 Memory 身份：

1. 每次内容变化都创建新的不可变 Memory Revision。已发布修订正文绝不原地编辑。
2. 新修订从候选状态开始，不改变当前已发布修订。
3. 正式确认和发布必须经过现有的仅限人类治理关口。AI/Agent/Service 可以准备候选内容，但不能批准或发布。
4. 新修订成功发布后，它成为当前版本，之前当前已发布的修订变为 **Superseded（已取代）**。
5. 被拒绝、放弃或失败的候选修订不会取代当前修订。
6. 默认检索使用当前已发布修订。历史检索可以显式访问任何保留的修订。

Superseded 表示不再是当前版本，不表示已删除或无法解析。候选内容的存在或较新的时间戳本身，永远不会改变当前权威版本。

### 新鲜度与未解决的设计问题

短期语义本身并不能确立固定 TTL 或自动过期策略。以下问题仍留待后续设计：

- 如何表示和评估新鲜度（observed-at、refreshed-at、valid-until 或基于策略）。
- 过期 Memory 应被隐藏、标记为过期，还是按需刷新。
- 哪些临时 Agent/Session 上下文应属于 KB Memory，哪些应放在独立的运行时上下文缓存中。
- 除最初聚焦的当前状态上下文外，是否有必要增加其他 Memory 类型。

此语义澄清不授权任何代码/模式迁移或 Task 启动。

### 新鲜度与上下文组装基线

具有约束力的区别是：**Context Package（上下文包）** 是每次操作临时组装的内容，而 **KB Memory** 是持久、经人类发布的短期快照。上下文组装不会自动创建 Memory。

Memory 修订生命周期和新鲜度彼此独立：
- 修订生命周期：Candidate / Current Published / Superseded / Withdrawn。
- 新鲜度评估：Fresh / Stale / Unknown / Expired。

如果支持它的 Task/Delivery、ProjC、PC、Requirement、Design/ADR 或 KB 证据已发生变化或无法检查，那么 Current Published Memory 也可能是 Stale 或 Unknown。来源领域仍是权威方；不得静默地将过期 Memory 呈现为当前信息。

优先通过类型化证据依赖进行事件驱动失效，并以按需版本检查和定期协调作为后备。过期标记不会编辑 Memory，也不会发布替代版本。只有当有用内容发生实质变化时，刷新才会创建候选修订；现有人工确认/发布关口仍然强制适用。不选择通用 TTL。

参见 [KB 记忆新鲜度与上下文组装设计 V1](../designs/KB-记忆-新鲜度-与-上下文-组装-V1.md)，了解拟议的来源引用契约、新鲜度评估、刷新顺序、授权优先的上下文组装和失败行为。

### 新鲜度来源契约审计

源码级契约矩阵记录在 [KB 记忆新鲜度来源契约审计 — 2026-12-09](../capabilities/audits/KB-记忆-新鲜度-来源-契约-审计-2026-12-09.md)。关键规则：当前上下文的正确性来自直接读取各所有者领域的 source token；只有在生产方、载荷和消费方覆盖均得到证明时，Outbox 事件才可作为提前失效提示。

该审计还记录了不得误认为已完成能力的实现缺口：当前 KB Memory 仍使用遗留的六值分类体系和 Project 范围，其正文由 PostgreSQL 支撑；被检查实现中的 PC 仍是 Project 范围；跨领域引用解析仍不完整。这些缺口不改变已批准的概念方向，但需要单独授权实现工作。

## 可复用的执行架构知识

外部 Task 执行的职责边界记录在 [Idevance 执行边界：SEM、Runner、Harness 与 MCP](执行-边界-SEM-运行器-执行框架-MCP.md)。这是一份可复用的 KB 架构记录：SEM 管理 Runner；Runner 启动/监督 Harness；Harness 通过 MCP 获取 Task/上下文并提交结果；MCP 根据 AI-PM Delivery 契约决定是否接受结果提交。必须将进程退出、Delivery 提交被接受和人工评审/验收视为不同事实。PC 拥有产品含义，ProjC 拥有 AI-PM 的实现专属技术证据；KB 保存跨产品解释和来源溯源。

## MCP 调用方身份与人类决策通道

**相关实现证据（DEV-TASK-038-SECURITY-05，ai-pm PR #55 于 2026-12-13 以 `44bd2be6` 合并）：** MCP 请求路径携带由服务端根据 Bearer 凭证和主体解析推导出的认证调用方上下文。凭证所有者的主体身份不得被解释为当前操作是通过交互式人类通道发起的证明。特别是，Runner/Harness 使用的 CPK 即使解析到凭证所有者的主体，也仍然是机器凭证。

KB 治理操作必须保留下列区别：
- 机器撰写的候选工作（例如提出或提交普通知识变更）；以及
- 受保护的人类决策（例如确认或否决受治理修订），此类操作要求经过认证的交互式人类决策通道。

DEV-TASK-038 分支增加了与 REST 人类决策边界一致的 MCP 通道关口。据报告，其测试覆盖了 Owner/Agent CPK 对受保护决策的拒绝、交互式人类成功、伪造 Actor 参数，以及普通 MCP 文档提案/提交仍然可用。该工作现已成为 PR #55 最终 HEAD `9be98170` / 合并提交 `44bd2be6` 的**合并源码证据**。它不会改写历史 DEV-TASK-027 源码基线 `1e85c77d`；该基线早于此次合并，固定在该基线上的任何审计结论仅对那个精确的旧基线有效。

## CUT 消费与 KB 权威性

KB 是参与 [CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) 的三个独立认知权威之一。

- AI-PM 将每个经用户确认的 CUT 分发给 KB；AI-PM 和 LLM 不预先过滤 KB 相关性。
- 只有 KB 自行决定 CUT 是否具有知识价值并属于 KB。它可以返回 `accepted` 或 `discarded`；`discarded` 是正常完成结果。
- 如果 KB 接受，必须完成 KB 所有的 Markdown 变更，将其提交到 KB 的权威 Git 历史，记录 commit SHA 和更新定位信息，持久记录结果，然后才能向 AI-PM 回调 `accepted`。
- 如果 KB 不吸收候选内容，可以返回 `discarded`，无需创建 Git commit。
- 临时故障由 KB 内部恢复。只有 KB 判定无法完成请求时，才使用终态 `failed`。
- KB 可以独立请求 AI-PM 创建后续 Task。KB 在自己的 `todo.md` 中记录返回的 Task ID、来源 CUT ID 和完成跟踪。Task 身份及生命周期仍由 AI-PM 负责；`todo.md` 是 KB 所有的跟踪清单，可以重建。

**内容权威性对齐：** Owner 的方向明确规定，Markdown + Git 是 KB 知识内容的规范权威。PostgreSQL 可以保留身份查找、生命周期/审批/审计记录、请求协调和可重建搜索/索引投影，但不得成为与知识正文竞争的权威。当前由 `kb.*` PostgreSQL 内容支撑的文档/记忆路径是已知的实现/迁移缺口，不证明 Git 规范存储已经投入运行。必须先完成 KB Markdown/Git 拓扑及 commit/发布协议，之后实现才能声称满足 CUT `accepted` 保证。

确认 CUT 并不能替代 KB 自身要求的人工确认/发布治理。CUT 协议不授权 AI/服务主体冒充人类，也不允许绕过 KB 受保护的状态转换。
