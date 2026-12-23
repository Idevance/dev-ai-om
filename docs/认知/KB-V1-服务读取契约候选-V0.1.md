# KB V1 服务读取契约候选 V0.1

- 文档 ID：`KB-V1-READ-CONTRACT-001`
- 日期：2026-12-23
- 状态：**DRAFT — DEV-TASK-122 逻辑服务读取契约候选；待独立评审与 Owner 接受**
- 关联任务：[DEV-TASK-122 — KB / PC / ProjC V1 服务读取契约设计](../开发/任务/DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md)
- 上位设计：[KB V1 服务设计基线](./KB-V1-设计-基线.md)，blob `41e75aa39d05f3a35bc3e1d97713aacf8d479727`
- 上位架构：[IV-COG-REWRITE-001](./KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- 消费方：[Cognition Explorer V1 D1 V0.2](../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)，Owner 已接受逻辑边界；不构成 API/DTO/线路冻结
- 实现目标：`Idevance/congition`
- 当前实现状态：**NOT ESTABLISHED**；本文不声称 KB 服务或读取 API 已实现

> 本文只定义 KB 服务作为权威方应提供的逻辑读取能力和语义边界。它不定义 HTTP/RPC 路由、DTO 字段、JSON Schema、认证 token、数据库结构、分页游标编码、部署拓扑或性能 SLA。所有未由 Owner 确认的细节均显式保留为 TBD。

## 1. 设计目标与不变量

Cognition Explorer 的 KB Explorer 读取 KB 自己拥有的 Documents、导航元数据、Markdown 正文及其 Git 来源引用。KB 是唯一权威方；Explorer 是只读消费者。

必须保持以下不变量：

1. V1 唯一 KB 知识对象是 **Document**。不引入独立 Source、Evidence、Memory 或 Document Revision 领域对象。
2. Document 正文是 Markdown；KB 自己的 Git 仓库及 commit history 是规范内容和历史权威。
3. Document Front Matter 的 `id`、`title`、`tags`、`summary`、`keywords` 是导航/发现元数据；元数据和 `INDEX.md` 均不能替代正文证据。
4. Tags 由 KB LLM 管理，仅用于发现，不表达审批、权威或发布状态。
5. 来源/证据引用直接保留在 Document Markdown 正文中；读取结果可以呈现这些引用，但不能把它们升级为独立 KB 对象。
6. 搜索和索引结果用于发现候选文档。实质性知识读取必须取得对应 Document 正文及必要上下文。
7. Explorer 不提供创建、编辑、删除、审批、发布、CUT 确认或派发能力；只读边界必须在服务端成立。
8. 任何 KB 引用都不授予 PC、ProjC 或其他领域的读取权限；跨域引用必须由目标权威独立解析和授权。

## 2. 权威数据与逻辑身份

### 2.1 Document 身份

- Document 的稳定身份由 KB Front Matter 的 `id` 表达。
- `title`、`summary`、`tags`、`keywords` 和文件路径均不得单独充当稳定身份。
- 目录/文件重组不应仅因路径改变而被解释为创建了新的知识对象；实际 ID 保留/迁移规则由 KB 提供方设计。
- 当前候选不规定 ID 的语法、大小写、命名空间或全局唯一性范围。读取契约必须明确其唯一性范围和冲突处理后，才能冻结消费者可用的身份格式。

### 2.2 精确内容修订

- Git commit 是内容历史的权威修订锚点；必要时结合仓库内路径或等价内容定位符定位 Document 在该 commit 中的内容。
- 读取响应必须区分「当前 Document 内容」与「指定历史 commit 下的 Document 内容」。
- 不得将更新时间、索引更新时间、数据库行版本、缓存版本、RoomKit 文件 revision 或聚合层时间戳伪装为规范内容修订。
- 若服务无法提供精确 commit/内容定位，应明确标记 revision unavailable；不得由 Explorer 合成 revision。
- Document 的精确历史定位、路径迁移和已删除 Document 的历史读取/当前不可用语义仍需 KB 提供方决定。

### 2.3 导航索引与派生数据

- 仓库级 `INDEX.md`、Document 元数据扫描结果、全文检索索引、缓存和其他查询投影均为可重建派生数据。
- 索引缺失或过期时，KB 必须以 Markdown 语料库为事实来源；索引命中不能被当作正文证据。
- 派生读取模型必须能追溯到其 KB Git 来源，并服从与来源内容相同的授权范围。
- 不得因为索引、缓存或摘要可用而绕过 Document 正文读取授权。

## 3. 最小逻辑读取能力

下列名称仅为本文中的逻辑能力标签，不是 API 路由或工具名。

### 3.1 Document Discovery

目的：在授权 KB 范围内发现 Document 候选。

逻辑输入：
- 可选的导航范围/主题过滤；
- 可选的标签或元数据过滤；
- 有界分页请求。

逻辑输出：
- Document 稳定身份；
- 标题、摘要、Tags、Keywords 等 KB 提供的导航元数据；
- 当前可用的 canonical path 或等价定位提示；
- 结果完整性/分页状态，以及来源或索引刷新信息（若提供方实际提供）。

约束：
- Discovery 结果只是候选列表，不构成正文证据。
- `INDEX.md` 可以支持导航，但不能被视为唯一权威或完整性证明。
- 过滤、排序、分页和结果上限的具体语义尚未冻结。

### 3.2 Document Search

目的：按 KB 自己定义的可检索范围发现候选 Documents。

逻辑输入：
- 搜索文本；
- 可选的 KB 支持过滤；
- 有界分页请求。

逻辑输出：
- 候选 Document 身份及导航元数据；
- 可选的匹配摘要/定位提示；
- 结果完整性与索引/刷新状态（若提供方实际提供）。

约束：
- 搜索命中、排名、摘要或 snippet 不是知识证据，不能单独支持实质性回答。
- 不得将搜索范围扩展到未授权的 KB 内容。
- 搜索实现可以使用可重建索引，但不能改变 Markdown/Git 权威。
- 相关性算法、排序稳定性、搜索语法和索引 freshness SLA 均 TBD。

### 3.3 Document Read

目的：读取当前或精确历史修订的规范 Markdown 正文。

逻辑输入：
- Document 稳定身份；
- 可选的精确历史修订锚点（Git commit + 必要的内容定位）。

逻辑输出：
- Document 身份；
- 正文 Markdown；
- KB 实际提供的 Front Matter/导航元数据；
- 精确 Git commit 和内容定位（若可用）；
- 当前/历史语义及读取完整性。

约束：
- 正文必须来自 KB 权威内容或可证明等价的只读投影。
- 读取当前版本与读取指定历史版本必须有明确区分。
- 不得将 Document 的来源引用解析结果当作 KB 自有 Source/Evidence 对象。
- 若指定 revision 不存在、不可用或不再能定位，必须按 KB 定义的错误语义返回，不得静默退回当前版本。

### 3.4 Document Provenance Presentation

目的：在正文阅读上下文中呈现 Document 已记录的来源/证据引用。

约束：
- provenance 内容来自 Document Markdown 正文。
- 可呈现 CUT ID、仓库/路径、URL、commit SHA、章节、行范围或引用摘录等正文中实际记录的信息。
- 仅展示引用，不代表目标来源已被当前调用者授权或已被验证为支持该声明。
- 目标是 PC/ProjC/外部来源时，必须通过目标权威或受控外部链接处理；KB 不得复制目标领域正文来替代其权威读取。

### 3.5 Git History Reference

目的：为用户提供 KB Document 的精确内容历史定位。

约束：
- 读取能力至少应能保留服务实际提供的 commit/path 或等价精确来源引用。
- 本文不要求 Explorer 暴露完整 Git log、diff 或任意仓库查询 API；是否提供历史列表/差异浏览属于额外能力，须另行设计。
- Git history reference 不创建独立 Revision 领域对象。

## 4. 授权与隔离

- KB 提供方必须在服务边界验证调用主体和其 KB 读取范围；前端隐藏入口不构成授权。
- KB V1 基线尚未完整冻结 Explorer 所需的 Tenant/Team/用户/服务身份映射、共享范围及拒绝语义。本文不推断 KB 与 PC 的授权规则相同，也不把 Product membership 或 Project association 当作 KB ACL。
- 默认拒绝未明确授权的读取；搜索、导航索引、摘要、缓存、历史 revision 和 provenance 均不得扩大调用者可见范围。
- 引用某个 Document 的已知 ID、路径或 URL 不构成访问许可。
- AI/服务身份不得自动继承人类 Team-wide 可见性；机器身份及其授权上下文仍需独立服务契约决定。不得借本契约放宽 DEV-TASK-120 P3-04 的机器身份边界。
- 当一个 Document 包含其他领域的引用时，KB 的授权只覆盖 KB Document 本身；目标对象正文/详情必须由其所属服务独立授权。

## 5. 完整性、失败与一致性

以下是必须由 KB 服务契约明确的逻辑结果类别，不规定具体错误码：

| 情况 | 逻辑要求 |
|---|---|
| 正常完整结果 | 明确返回成功及其来源/完整性信息 |
| 空结果 | 只有在该授权范围内查询成功且结果完整时，才可解释为没有匹配 Document |
| 部分结果 | 明确标记 partial；不得让 Explorer 声称结果完整 |
| 服务不可用/超时 | 标记 unavailable；不得用缓存或其他领域内容冒充当前 KB 权威结果 |
| 未授权 | 由 KB 服务拒绝；不得通过索引/缓存/已知引用绕过 |
| Document 不存在 | 与 forbidden、解析失败等情况的外部可观察区分由 KB 安全契约决定 |
| 指定历史修订不可用 | 不得静默退回当前正文；按提供方明确语义返回 |
| 索引过期/缺失 | 可以影响发现/搜索能力；正文读取仍以规范 Markdown 为准 |

其他约束：
- 不承诺 KB、PC、ProjC 的跨服务原子快照。
- 不得将聚合层读取时间冒充 KB 内容提交时间。
- 当前 KB 基线接受查询直接读取 Markdown；查询可能观察到正在处理 CUT 的未提交/中间状态，V1 不提供快照隔离。Explorer 必须忠实呈现服务实际保证，不得擅自承诺事务性快照。
- 缓存策略、超时、重试、速率限制、freshness、错误分类和可观察性字段由 KB 提供方定义；在这些定义完成前不得冻结 wire contract。

## 6. 与 Cognition Explorer 四视图的映射

| Explorer 视图 | KB 读取能力 | 呈现要求 |
|---|---|---|
| Overview | KB 导航摘要、最近 KB 内容变更引用 | 每条最近更新保留 KB 来源域、Document 身份及精确 commit/内容定位；revision 不可用时明确标记 unavailable |
| PC Explorer | 无 KB 权威读取；仅可呈现 PC 提供的 KB 引用 | KB 引用不成为 PC 对象，也不授权读取 KB 正文 |
| ProjC Explorer | 无 KB 权威读取；仅可呈现 ProjC 提供的 KB 引用（如未来契约允许） | 不复制 KB 正文或把 KB 引用解释为 ProjC 技术事实 |
| KB Explorer | Discovery、Search、Read、Provenance、Git History Reference | 正文为证据；索引/摘要只用于发现；只读 |

## 7. 对 DEV-TASK-121 的依赖

本候选交付后，DEV-TASK-121 仍不能仅凭 KB 逻辑契约进入实施。至少还需要：

1. KB 独立评审与 Owner 接受；
2. KB 服务身份、读取范围、错误/拒绝语义及精确历史定位的提供方决策；
3. PC 与 ProjC 各自的服务读取契约及授权语义完成独立评审/Owner 接受；
4. AI-PM 聚合位置与身份传播方案完成源审计和 Owner 决策；
5. 新鲜的实现仓库基线与服务可用性核验；
6. Owner 对命名实施范围的单独激活。

## 8. 未决事项

| ID | 未决事项 | 责任方 | 影响 |
|---|---|---|---|
| KB-R-01 | Document ID 格式、唯一性范围、冲突/迁移语义 | KB | 稳定引用 |
| KB-R-02 | Tenant/Team/人类/机器身份映射及 KB 读取 scope | KB + AI-PM 安全/身份 | 所有读取能力 |
| KB-R-03 | 当前与历史 Document 读取、删除/退役后的可见性及精确定位 | KB | Document Read / Overview |
| KB-R-04 | Discovery/Search 过滤、排序、分页、游标和完整性语义 | KB | 列表/搜索 |
| KB-R-05 | 搜索索引 freshness、缓存、超时、重试和服务可用性 | KB + AI-PM | Search / Overview |
| KB-R-06 | provenance 引用的规范语法、定位符和目标权威链接 | KB；目标领域服务 | Provenance |
| KB-R-07 | Git commit/path 读取能力、历史 revision 访问和精确定位保证 | KB | 历史读取/可追溯性 |
| KB-R-08 | 查询观察到未提交/处理中 CUT 内容时的状态提示和消费语义 | KB + AI-PM | 正文读取一致性 |
| KB-R-09 | 读取调用审计、缓存授权重验与撤销生效语义 | KB + AI-PM 安全/身份 | 安全/运维 |

## 9. 明确非目标与授权边界

本文不定义或授权：
- HTTP/RPC/MCP 路由、DTO、字段名、JSON Schema、错误码、token 格式或协议版本；
- 数据库表、迁移、全文搜索/向量数据库、索引服务或部署拓扑；
- KB 服务、Worker、Writer、Git 操作或任何 `Idevance/congition` 代码实现；
- 直接读取/写入 KB 规范仓库或其他认知服务的 canonical content；
- CUT 创建、确认、分发、消费或终态回调实现；
- 对 PC/ProjC 的内容模型、授权或生命周期作出决定；
- Cognition Explorer 前端实现、发布或部署。

若后续需要跨仓库服务间通信，必须先按 `protocol/` 规则建立并审查对应协议草案；本文不是协议草案，也不能作为可调用 API 的证据。

## 10. 验收矩阵

| # | 检查项 | 通过条件 |
|---|---|---|
| K1 | KB 权威与对象模型 | Document 是唯一 KB 知识对象；不引入 Source/Evidence/Memory/Revision 对象 |
| K2 | Markdown/Git 来源 | 正文与历史权威归 KB 自己的 Git；commit/path 精确引用不伪造 |
| K3 | Discovery/Search | 仅用于发现；索引/摘要不被当作正文证据 |
| K4 | Document Read | 当前/历史语义明确；指定 revision 不可用时不静默退回当前 |
| K5 | Provenance | 来源引用来自 Document 正文；不产生第二套证据权威 |
| K6 | 授权 | KB 服务端独立授权；缓存/索引/已知引用不能旁路 |
| K7 | 完整性/失败 | 空、partial、unavailable、forbidden 等语义明确且不误报完整 |
| K8 | Explorer 边界 | 只读；不暴露文件写工具、CUT 生命周期或领域变更操作 |
| K9 | 跨域独立性 | KB 引用不转移 PC/ProjC 所有权或授权 |
| K10 | 不冻结线路 | 未经单独协议设计/Owner 决策，不产生路由/DTO/token/schema 冻结 |

## 11. 来源与版本记录

- `Idevance/dev-ai-om`：KB V1 设计基线 @ blob `41e75aa39d05f3a35bc3e1d97713aacf8d479727`；Cognition Explorer D1 V0.2 @ blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`；DEV-TASK-122 当前主线 Task 文件。
- `Idevance/congition`：clean rewrite skeleton；当前未建立 KB 服务/读取 API。具体 source HEAD 必须在后续 dispatch/readiness gate 重新核验。
- 未进行数据库访问、代码实现、API 运行时验证或生产数据读取。
- 2026-12-23 V0.1：依据 Owner 已确认 KB V1 基线与 Explorer D1 V0.2，形成 KB 服务逻辑读取契约候选；所有身份、授权、历史读取、分页/错误及 freshness 线路细节继续开放。
