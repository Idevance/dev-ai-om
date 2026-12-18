# KB Markdown + Git 存储拓扑与 Front Matter 设计 V1

- 状态：**提议中的设计基线——尚未批准实施**
- 日期：2026-12-09
- Owner：AI-PM 产品治理
- 范围：KB 规范内容存储、Markdown 元数据、Git 仓库拓扑及 PostgreSQL 投影
- 相关文档：[KB 认知基线](../cognition/KB.md)、[KB 记忆新鲜度与上下文组装设计 V1](./KB-记忆-新鲜度-与-上下文-组装-V1.md)、[KB 历史对账](../capabilities/audits/Idevance-KB-历史-与-实施-对账-2026-12-09.md)、[DEV-TASK-035](../dev/tasks/DEV-TASK-035-知识-base-权威-与-团队-共享-设计.md)
- 查阅的来源基线：
  - `Idevance/dev-ai-om` main：`KB.md@ce77dfc5829483a3aa994ce5b5ca94dbab7fdae9`、`Idevance-KB-历史-与-实施-对账-2026-12-09.md@42f2e932f0c5182519bcb423de53aa3f21bfa02f`、`Idevance-AI-知识-与-访问-基线-V1.md@23a3dca27d618621793bc297e9476455949d52f4`
  - `Idevance/ai-pm` main 检查基线：`1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - 历史 KB 方案选择记录：`result/架构/knowledge-services/kb-pc-knowledge-layer-model-selection-v1.md`（2026-11-09；方案选择草案，不是实施契约）

## 1. 目的与约束原则

本文档推进 KB 设计，但不激活 DEV-TASK-035，也不授权代码或 schema 变更。

设计必须保留以下约束：

1. **Markdown + Git 是 KB 规范内容的目标唯一权威来源。** Markdown 正文与规范语义元数据必须一起版本化。
2. **PostgreSQL 是辅助系统。** 它提供快速查找、解析后元数据投影、工作流协调、审计/事件状态以及可重建的检索索引。它不能成为与 KB 规范内容竞争的权威来源。
3. **LLM 采用选择性读取。** 模型可以先检查精简的 Front Matter 头部，以识别文档、范围和相关性，再读取精确的 Markdown 修订版本/正文及有界证据。无需将所有 KB 正文载入 PostgreSQL 或上下文。
4. **KB 资产归 Team 所有，而非 Product 或 Project 所有。** Projects 和 Products 可以作为关联/适用范围上下文。一个跨多个 Products 的 Project 不应迫使 KB 资产归属于其中某一个 Product。
5. **PC 和 ProjC 引用 KB 证据；它们不复制 KB 正文，也不取得 KB 所有权。**
6. **历史修订必须始终可寻址。** 常规检索优先选择当前已发布内容；历史检索必须明确标识所选修订及其权威状态。
7. **禁止 PG/Git 双主写入。** 当前 `kb.document_revision.content` PostgreSQL 正文存储是已知实现偏差，不是已批准的权威性变更。
8. **授权由服务强制执行。** Front Matter 引用和 Git 路径不是 ACL 授权。人类 Team 访问与 Agent/Runner 的 Project 范围访问必须保持区分。
9. 没有经过测量的语料/工作负载证据，不得决定分区、保留层级、归档或启用向量检索。

历史限定：Phase 3 台账将 Git-backed 方向记录为目标/演进路径，同时承认当时 Document Revision 正文存储在 PostgreSQL 中，Git 迁移并非该阶段的关键路径。本设计保留目标方向，不改写这一历史实现事实。

## 2. 逻辑内容模型

| 逻辑项 | 规范表示（目标） | 说明 |
|---|---|---|
| Source | 经批准的来源/Artifact 存储中的不可变原件，并具有稳定 KB Source 身份 | PDF、图片、音频、视频和原始 Office 文件仍是二进制资产；不要强行将二进制字节放入 Markdown/Git |
| Document | Front Matter 中的稳定身份；一个规范 Markdown 文件族 | 重命名/移动不得改变身份 |
| Document Revision | Markdown 文件不可变 Git blob/tree/commit 状态 | 修订引用必须解析到精确内容，而不只是当前路径 |
| Knowledge Extraction | 位于规范文档正文之外的可追溯流程记录，并固定到精确 Document Revision | Extraction 不是 Memory，也不能确认知识 |
| Memory | 精简、具有时效性的工作上下文摘要，具有稳定身份、明确范围、新鲜度，以及指向权威来源的链接 | 主要用于帮助 AI 快速理解与当前工作相关的现状；它不是 Project/Task 状态或持久领域知识的第二权威来源 |
| Memory Revision | Memory Markdown 的不可变 Git-backed 快照 | 每次内容变更都创建新修订；只有正式确认并发布的修订才成为当前版本，之前的当前版本转为 superseded |
| PC / ProjC 证据引用 | 指向 KB 身份、精确修订和来源/证据定位器的类型化引用 | 引用不转移所有权或授权 |

Document 发布不会自动发布 Memory。Extraction 必须固定到精确 Document Revision；其输出可以为 Memory 候选提供信息，但本身不会创建或确认 Memory。Memory 的主要用途是简洁且对新鲜度敏感的工作上下文快照（例如恢复工作所需的当前开发状况），而不是所有持久事实的通用容器。Memory 中的陈述应指向权威 Task/Delivery、ProjC、PC、Requirement、ADR 或 Document 来源，而不是复制这些来源的权威性。Extraction 输出和生成的摘要在完成适用的人类审查/确认流程之前，始终只是候选内容。

## 3. Front Matter 设计

### 3.1 设计目标

Front Matter 应当：
- 精简、稳定且可由机器解析。
- 独立于应用发布节奏进行版本化。
- 足以在读取正文之前识别资产并分类其语义上下文。
- 明确表达所有权、关联和适用性，但不暗示权限。
- 在重命名/移动后仍能保留稳定身份。
- 谨慎处理可变工作流字段和派生值。

不要将整个 PostgreSQL 行序列化为 YAML。避免大型 ACL 矩阵、高频变化的遥测、索引检查点、重试计数器及其他运维数据。

### 3.2 候选通用字段

以下是**候选 schema**，不是冻结契约。

| 字段 | 必填 | 含义 | 权威性 |
|---|---:|---|---|
| `kb_schema` | 是 | Front Matter schema 版本 | 规范元数据 |
| `id` | 是 | 全局稳定的 KB 资产 ID | 规范身份 |
| `kind` | 是 | `document` 或 `memory` | 规范分类 |
| `title` | 是 | 人类可读标题 | 规范元数据 |
| `owner_team_id` | 是 | 所属 Team 身份 | 规范所有权元数据 |
| `created_at` | 是 | 首次创建时间戳 | 规范来源信息 |
| `source_refs` | 否 | 支撑该资产的 Source 身份 | 规范关系元数据 |
| `project_refs` | 否 | 与该资产关联或使用该资产的 Projects | 规范关联元数据 |
| `product_refs` | 否 | 内容适用的 Products | 规范适用性元数据 |
| `tags` | 否 | 受控或自由形式的发现标签 | 规范语义元数据 |
| `language` | 否 | 主要内容语言 | 规范语义元数据 |
| `canonical_uri` | 否 | 独立于文件路径的稳定逻辑 URI | 候选身份定位器 |

避免在每个历史文件中嵌入可变的 `current_revision` 指针。除非未来 Git 发布协议确立规范 manifest，否则当前修订应作为文件族级查找结果派生/索引。同样，不要将任意正文 Front Matter 中的 `status: published` 视为发布证明：发布必须由获批的人类治理工作流和可验证来源信息支撑。

### 3.3 Document 专属候选字段

- `document_family_id`：如果所选文件/修订布局要求将文件族身份与 `id` 区分，则使用稳定的文件族身份。
- `document_type`：来自获批分类体系的类别。
- `source_revision_refs`：准备该文档时使用的精确来源修订/版本。
- `supersedes` / `superseded_by`：适用时显式记录历史关系；不得仅根据文件名或时间戳推断。
- `effective_from` / `effective_until`：仅适用于领域语义确实定义生效期间的文档。

### 3.4 Memory 专属候选字段

- `memory_type`：初期以 `current_state_context` 为中心；任何额外分类都需要证据和单独设计决策。
- `applicability`：明确的 Project/工作流/上下文范围；它描述相关性，不表示所有权或授权。
- `observed_at` / `refreshed_at`：所摘要状态的观察时间或最近对账时间。
- `valid_until` 或新鲜度策略引用：可选的新鲜度边界；此处不选择统一 TTL。
- `evidence_refs`：指向精确权威来源对象/修订的类型化引用（例如 Task/Delivery 状态、ProjC 修订、PC 修订、Requirement/ADR 或 KB Document Revision）。
- `supersedes` / `superseded_by`：Memory 修订之间受治理的替代关系。

Memory 审查决策和审查者身份必须可归因于正式工作流。不得让 LLM 在 Markdown 中自行声明确认字段。不要将可变 Task 状态复制到 Memory 并形成竞争性的状态权威；Memory 可以附带来源引用和观察时间来概述该状态。

### 3.5 示例

```yaml
---
kb_schema: "1"
id: "kbdoc_01J..."
kind: "document"
title: "OAuth 2.0 Integration Guide"
owner_team_id: "team_..."
created_at: "2026-12-09T08:00:00Z"
source_refs:
  - "kbsource_..."
project_refs:
  - "project_..."
product_refs:
  - "product_identity_..."
  - "product_provider_management_..."
tags:
  - identity
  - oauth
language: "en"
---
```

多个 Product 引用是有意设计的：它们表达适用性，而不是所有权。一个跨 Product 的 Project 可以关联同一份 Team-owned 文档，而无需选择一个唯一的 Product KB。

### 3.6 Memory 语义与权威边界（Owner 于 2026-12-09 确认的方向）

Owner 澄清，“Memory”主要指**与当前开发状况一致的浅层、短周期工作记忆**：一种精简快照，使 AI 无需重新阅读大型语料即可恢复或协调当前工作。这比通用长期知识库的范围更窄。

应用以下边界：

- **当前状况/执行进度：** Task、WorkPackage、Delivery 和 Run 状态仍由 AI-PM 执行领域负责。Memory 可以为上下文概述相关状态，但必须引用来源和观察时间；它不能成为第二套状态台账。
- **Project 技术现实：** ProjC 拥有受治理的 Project/Repository 技术事实及其修订。Memory 可以指向相关 ProjC 修订，而不能取代它。
- **Product 含义：** PC 拥有 Product 级认知。Memory 在相关时可以引用 PC 证据，但不能吸收 Product 认知。
- **持久、可复用材料：** KB Documents 仍是持久指南、规范、历史记录和可复用知识的自然归属。Requirements 和 ADR 保留各自领域权威。
- **工作上下文：** Memory 仅选择并压缩当前有用的信息，携带明确范围/新鲜度，并链接回精确的权威来源。过时上下文必须可检测、可刷新。

这并未选定固定 TTL、自动过期计划、超出初始 current-state-context 范围的分类体系，也未决定所有临时 Agent/Session 上下文是否都应放入 KB Memory，而非独立的运行时上下文缓存。这些仍是开放设计问题。正式 Memory 发布仍必须经过现有的人类确认门槛。

## 4. 规范元数据、数据库投影与运维状态

| 数据类别 | 示例 | 规范位置 | DB 处理方式 |
|---|---|---|---|
| 稳定身份 | KB 资产 ID、kind | Front Matter | 唯一查找投影 |
| 语义元数据 | title、tags、language、type | Front Matter | 可解析/可筛选列 |
| 所有权 | 所属 Team ID | Front Matter，需进行身份校验 | 索引投影；依据 Core Team/Tenant 权威校验 |
| 关联/适用性 | Project/Product refs | Front Matter 或规范 Markdown 关系记录 | 关系投影；绝不是 ACL 授权 |
| 正文 | Markdown 文本 | Markdown + Git | Hash、blob/commit 引用、章节投影 |
| 修订历史 | 精确内容修订 | Git 历史 + 稳定修订身份 | 修订查找/来源投影 |
| 发布/审查决策 | 人类决策和授权转换 | 获批治理记录/协议；精确规范表示仍待设计 | 事务性工作流/审计/事件投影 |
| 摄取/提取进度 | Parser 状态、重试、Worker lease | 运维工作流存储 | 可变运维行 |
| 搜索 | FTS、BM25、PageIndex 章节、未来 Embeddings | 可重建索引 | 派生索引表 |
| 授权 | Team 成员资格、调用方类型、显式 Agent Project 绑定 | 身份/授权领域 | 服务端评估；绝不信任 Front Matter 中的声明 |

重要区别：PostgreSQL 可以对工作流执行拥有运维权威（例如 Worker lease 或 Delivery Attempt），同时不成为 KB 正文的权威来源。未来设计必须明确分类每种非内容状态，并定义它与 Git-backed 发布记录之间的关系。

## 5. Git 仓库拓扑：选项与暂定方向

Git 仓库是物理存储和并发边界，不是 KB 所有权的定义。所有权仍归 Team。拓扑必须支持跨 Product、跨 Project 共享模型，且不得默认使用 Product 或 Project 作为分区键。

| 方案 | 优点 | 成本/风险 | 评估 |
|---|---|---|---|
| 所有 Team 共用一个全局仓库 | 仓库少；全局维护和索引简单 | 仓库级隔离弱；Clone/Fetch/历史体量大；跨 Team 提交噪声；Team 级备份/恢复和凭据范围困难 | 不作为首选默认方案 |
| 每个 Team 一个仓库 | 仓库边界与 KB 所有者及 Team 隔离一致；备份/恢复和访问策略独立；Project/Product 关联保留在同一 Team 语料中 | 仓库数量及配置/凭据生命周期；大型 Team 可能超出单仓库承载能力；Git Provider 限制和索引扇出 | **作为评估的首选逻辑默认方案**，尚未批准 |
| 每个 Project 或 Product 一个仓库 | 某些情况下仓库更小 | 破坏共享所有权；重复跨 Product 知识；跨 Product Project 无法选择正确所有者；来源信息和修订历史碎片化 | 拒绝作为默认方案 |
| 每个 Team 多个仓库（按语料/安全/规模分片） | 支持超大语料、不同保留策略或运维边界 | 需要稳定的逻辑 KB Catalog 将资产映射到仓库；跨分片引用、事务和检索更复杂 | 有效的未来扩展选项 |
| 每份文档一个仓库 | 隔离写入 | 仓库/凭据/元数据开销过大，失去自然语料导航能力 | 运维成本不成比例，拒绝 |

### 5.1 暂定建议

采用 **Team-owned 逻辑 KB 语料** 作为稳定产品抽象。评估每个 Team 一个 Git 仓库作为初始物理映射，同时设计 Repository Locator/Registry，使未来一个 Team 语料可以映射到多个物理仓库，而无需改变 KB 资产 ID 或 PC/ProjC 引用。

这是下一轮设计的建议，不是冻结决策。选定之前，必须测量/核实：
- 预期 Team 数量和活跃语料规模分布。
- 文档数量、Markdown 大小的中位数/p95/最大值，以及二进制资产分布。
- 每日 Commit/写入速率和并发编辑模式。
- 典型 Clone/Fetch 和历史 Diff 成本。
- Git Provider 的仓库、API、存储、LFS 和速率限制。
- 所需 Tenant/Team 隔离、备份/恢复及数据导出边界。
- 所选 Git 服务是否支持服务端 Commit 操作、条件更新和审计身份。
- 如何对凭据进行范围限制和轮换，同时不向 Agent 授予不受限 Git 访问权。

### 5.2 仓库布局候选方案

不要将 Project 或 Product 编码为顶层所有权目录。Team 语料中的候选布局：

```text
kb/
  documents/
    <stable-document-id>/
      document.md
  memories/
    <stable-memory-id>/
      memory.md
  manifests/
    schema/
    catalog/
  sources/
    <source-id>.md
```

二进制原件应保留在获批的 Artifact/Source 存储中，并通过稳定 ID/校验和引用。默认不要将大型二进制文件放入普通 Git 历史；只有在实际文件大小和保留期限测量后，才评估 Git LFS 或外部对象存储。

目录结构用于导航，不是权威身份。即使文件被移动或重命名，Front Matter ID 仍保持稳定。

## 6. 读取与检索流程

目标读取路径应当具有选择性，并优先进行授权：

1. 对调用方进行身份认证，并确定 Tenant、所属 Team 和调用渠道。
2. 在暴露元数据或内容之前先授权操作。人类 Team 成员资格与 Agent/Runner 显式 Project 范围必须分别评估。
3. 查询 DB 投影，按过滤条件、标签、关联、权威状态和新鲜度筛选候选 ID。
4. 获取候选资产的规范 Markdown Front Matter；根据请求 ID 校验 schema 版本和身份。
5. 使用精确 Commit/Blob 或不可变修订定位器，从 Git 读取所需正文/修订。
6. 检索有界章节/证据；保留精确修订、来源锚点和来源信息。
7. 返回引用，标明 KB 资产 ID、精确修订、Git 定位器和权威状态。
8. 记录检索/审计遥测，但不得让遥测成为内容权威。

LLM 可以使用 Front Matter 判断相关性以及需要请求哪个正文，但不能使用 Front Matter 判断自己是否有权读取正文。

## 7. 写入、发布与投影一致性

精确的 Git/数据库提交协议仍未确定。必须保持的原则是：只有一条规范内容写入路径，禁止双主写入。

未来设计的候选顺序：

1. 人类/Agent 在授权操作下创建 Draft 候选。
2. 校验内容（Front Matter schema、稳定 ID、引用、内容 Hash、大小/类型规则）。
3. 通过正式 KB 治理门禁进行人类审查/确认；Agent/Service 不得冒充人类。
4. 通过一条受控 Git 写入路径提交规范 Markdown 修订和发布记录，并记录可归因的 Actor/来源信息。
5. 通过 Event/Outbox 或持久化对账队列通知 DB 投影 Worker。
6. Worker 解析 Front Matter/正文章节，并使用 Commit/Blob 身份及内容 Hash，以幂等方式更新 DB 投影。
7. 如果 Git 成功而投影失败，规范内容仍视为已提交；运维状态将资产标记为投影过期，并进行重试/对账。检索可以采用安全回退或报告临时不可用；不得将过期投影作为当前内容返回。
8. 如果 Git 写入失败，任何 DB 投影都不得晋升为规范内容。Draft 工作流状态可以记录失败尝试，但不得创建已发布正文。
9. 定期 Reconciler 对比 Git 语料与 DB 投影，检测缺失/多余/过期行并修复派生状态。
10. 必须能够从 Git 规范内容以及明确分类的外部工作流/审计事件执行完整重建。

这是候选故障模型，不是已选定的实施协议。设计仍需选择事件持久性、提交顺序、幂等键、发布 Manifest/Ledger、回滚/撤回语义和重建切换行为。

## 8. PC 与 ProjC 引用契约

PC 和 ProjC 应存储类型化 KB 引用，而不是复制 KB 正文。引用至少应能解析出：

- KB 领域标识符。
- 资产 kind 和稳定资产 ID。
- 精确 Document Revision 或 Memory Revision 标识符。
- Git Commit/Blob 定位器或规范不可变修订 URI。
- 证据定位器（适用时为章节/标题/锚点/页码/段落）。
- 引用时的权威状态（当前已发布、历史已发布、已被取代、Draft 候选、已撤回、推测）。
- 来源信息和来源链。

即使发布了更新修订，旧修订引用仍必须可以按历史方式解析。当前上下文检索默认跟随当前已发布版本；历史决策或主张可以有意固定到较早修订。读取被引用资产的权限应根据 KB 所属 Team 和调用方渠道进行检查；PC/ProjC 关系的存在不会授予访问权。

## 9. 开放决策与证据门槛

| ID | 问题 | 所需证据/决策 |
|---|---|---|
| KB-GIT-01 | 从第一天起采用每 Team 一个仓库，还是多个仓库？ | 语料规模、Team 数量、Git Provider 限制、隔离/备份需求 |
| KB-GIT-02 | 使用哪种 Git 服务/存储 Provider 及服务端写入机制？ | 现有 Idevance 基础设施和运维约束 |
| KB-FM-01 | 最终 Front Matter schema 和分类体系是什么？ | 字段注册表、校验/版本策略、真实语料样本 |
| KB-FM-02 | 发布状态和修订身份应存储在 Front Matter、Git Manifest，还是独立的签名/可归因治理记录中？ | 正式生命周期和审计设计 |
| KB-PROJ-01 | 投影 schema 和重建协议是什么？ | 现有 kb.* 表、Outbox 行为、事件重放和幂等性证据 |
| KB-REF-01 | 稳定的跨领域 KB 修订/证据引用契约是什么？ | PC/ProjC 当前 Resolver、删除/撤回/权限变更语义 |
| KB-ACL-01 | 正式 Team 可见性策略的状态和调用渠道强制执行情况如何？ | 规范决策记录和安全审计；关联绝不是授权 |
| KB-SCALE-01 | 何时分片、归档或启用向量检索？ | 实测语料/查询负载和验收阈值 |

## 10. Memory 修订生命周期（Owner 于 2026-12-09 确认的策略 C）

对于稳定的 Memory 身份，每次内容变更都会创建新的不可变修订。已发布的 Memory 正文禁止原地修改。

1. 提议的变更会创建新的候选修订；不会改变当前已发布修订。
2. 候选修订由仅限人类的治理门禁进行审查和正式确认。AI/Agent/Service 可以准备或推荐候选，但不能确认或发布。
3. 成功发布后，新修订成为当前已发布修订。
4. 只有在该发布时点，之前的当前已发布修订才转为 `superseded`；它仍可供历史检索和证据引用。
5. 如果候选被拒绝、放弃或发布失败，之前的当前修订保持当前状态且不变。
6. 默认检索选择当前已发布修订。历史检索必须明确标识请求的修订及其权威状态。

“Superseded”是一种生命周期关系，不是删除。新建候选或候选日期更新，并不会仅因其存在而取代当前修订。修订状态和当前指针的精确持久化表示仍取决于 Git 发布/投影协议；Front Matter 本身不能声明已获人类批准。

## 11. 明确未作出的决策

本文档不：
- 批准将每个 Team 一个 Git 仓库作为最终架构决策。
- 冻结 Front Matter 字段名、schema 或生命周期语义。
- 决定 Git Hosting Provider、对象存储、LFS 策略或仓库分片阈值。
- 授权 PG-to-Git 迁移、数据复制、双写、schema 变更或代码变更。
- 通过推断解决任何历史可见性决策尚未明确的正式状态。
- 激活 DEV-TASK-035 或更改任何 Task/Authorization 状态。

## 12. 后续设计顺序

1. 根据完整的规范 Phase 3/Phase 4 台账，对账 KB 历史权威性和可见性决策。
2. 盘点现有 Git-backed 和 PG-backed 内容路径，在不移动数据的前提下确定规范迁移边界。
3. 定义 Front Matter Schema Registry，以及规范字段/投影字段/运维字段矩阵。
4. 定义 Team 语料/仓库 Registry 抽象，并评估 Provider 约束。
5. 规定 Git Commit/发布协议、Outbox/对账和故障恢复。
6. 定义 PC 和 ProjC 消费的不可变 KB 修订/证据引用。
7. 在冻结存储和索引选择之前，使用代表性历史文档进行验证（包括版本链、PDF、图片和由 XLSX 派生的 Markdown）。
8. 定义工作上下文 Memory 新鲜度模型，并决定哪些临时上下文属于 KB Memory，哪些属于运行时上下文缓存，同时避免重复 Task/ProjC/PC 权威。

所有步骤仍属于设计/研究工作。实施仍受 DEV-TASK-035 记录的依赖项和单独授权约束。

## CUT 协议依赖

[CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) 为 KB 消费确立了一项具体完成要求：只有在 KB 所有的 Markdown 内容已提交到其权威 Git 历史、Commit SHA/更新定位器已记录，并且在回调 AI-PM 之前最终结果已持久化保存后，KB 才能返回 `accepted`。

这并不批准本设计中的仓库拓扑，也不冻结候选 Front Matter schema。但它明确了实现 CUT `accepted` 契约所依赖的 Git-canonical 写入路径、Commit 证据、结果持久化记录、回调恢复和 DB 投影对账。在这些依赖项实现之前，当前 PostgreSQL-backed 内容路径仍是已记录的迁移缺口，不得报告为满足 CUT V1。
