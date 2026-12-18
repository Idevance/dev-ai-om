# Product 范围 PC 旧数据迁移计划 V1

- 状态：**拟议迁移策略 — 仅设计；尚未批准执行**
- 版本：V1.0-draft
- 上级：[Product 范围 PC 数据模型 V1](产品-范围限定-PC-数据-模型-V1.md)
- 架构：[Idevance 产品认知架构 V1](Idevance-产品-认知-架构-V1.md)
- 静态 Schema 审计：[PC-PROD 静态 Schema 清单 V1](../审计/PC-生产-静态-模式-清单-V1.md)
- 文档权威：`Idevance/dev-ai-om`
- 实施权威：`Idevance/ai-pm`
- 编制日期：2026-12-08
- Owner 决策：PC-PROD-13 option B — 重新开放历史迁移设计；未授权执行迁移

> **硬性边界：**本文仅授权设计和规划。不授权读取生产或开发数据库、数据导出、数据写入、SQL 迁移、回填、双写、兼容部署、发布或切换。PC-01A §6.7 的零历史迁移决策仍然有效，直到 Owner 明确批准取代它的新决策。

## 1. 目的与背景

Owner 已批准 PC 的规范所有权为 Product 范围（`product_id`）；ProjC 仍为 Project 范围（`project_id`），KB 保持独立。当前 PC 实现和 PC-01B 设计仍是 Project 范围。PC-01A §6.7 此前禁止历史迁移、转换、回填、兼容和双写设计。

2026-12-08，Owner 选择 PC-PROD-13 option B：**重新考虑迁移边界，先设计迁移计划**。这重新开放的是设计问题，不是撤销现有禁令，也不是执行授权。

目标是在安全可行时保留有效的历史 Cognition 及其来源信息，同时建立唯一规范的 Product 所有模型，不静默合并相互冲突的 Project 解释。

## 2. 已确认约束与未知事项

### 2.1 约束

1. Product 身份只来自 `core.product`；Project 关联来自 `core.product_project_link`。
2. 一个 Product 可以关联多个 Project。关联本身不能证明某个 Project 中的每条 PC 记录都属于该 Product。
3. 一个 Project 也可能关联多个 Product；因此不能猜测 Project 范围 PC 记录应归属哪个 Product。
4. ProjC 事实仍归 Project 所有。Product PC 迁移不得将 repository module、technology stack 或技术观察吸收到 PC。
5. PC 历史采用仅追加和版本化。对象身份、Object Revision、Relationship Revision、Cognition Version、Proposal 和 Approval 历史必须保持可区分。
6. 历史 Project 级版本不自动等价于 Product 全局版本。迁移不得声称来自多个 Project 的记录曾经构成一个连贯的 Product 快照。
7. KB 是独立来源/证据领域。迁移 PC 引用不得复制或重新拥有 KB 文档。
8. 现有人工审批和发布门禁仍然强制适用。迁移工具或 AI 不得批准或发布导入内容。

### 2.2 执行提案前必须只读盘点的未知事项

- 生产环境是否存在 PC 对象、修订版、版本、proposal、approval、文档、来源、证据和关系，以及实际数量/状态。
- 当前哪些 Project 关联哪些 Product，包括关联生命周期和生效时间。
- 是否有 Project 关联多个 Product，以及相关 PC 记录究竟是 Product 专属、共享还是 Project 本地内容。
- 是否存在孤儿引用、语义重复对象、过期端点引用或 Tenant 不一致。
- PC 文档/修订版内容及哈希是否一致；固定源码审计报告显示 `git_commit_sha` 始终为 NULL，因此当前实现没有 PC Git 来源信息。
- 现有 PC 记录是否已被 Requirements、retrieval、AI agents、UI、外部集成或报告消费。
- 现有 PC 数据是合成/测试数据，还是 Owner 确认的业务 Cognition。

不能仅根据 Schema 存在或源码内容推断生产数据情况。

### 2.3 源码消费者清单（固定源码基线上的静态搜索）

在 AI-PM 源码 `1e85c77d75cf145838f1068f3c1850fe07261f3d` 上进行静态搜索确认：变更 PC 所有者键不局限于 PC 写服务。未来切换矩阵至少要包含：

| 消费者族 | 源码证据 | 迁移影响 |
|---|---|---|
| PC object/revision/relationship/evidence/proposal 服务 | `crates/pm-application/src/pc/{object,relationship,evidence,proposal,publish}.rs` | Tenant/Project 条件、端点验证、CAS、proposal membership 和发布事务都需改为 Product 范围 |
| Capability projection / AI context | `crates/pm-ai/src/capability_projection.rs`、`discovery_context.rs` | 上下文组装和 Project 过滤必须支持 Product，且不得跨 Product 泄露 |
| Retrieval channels 和 traversal | `crates/pm-application/src/retrieval/{channels,traversal}.rs` | 查询锚点、过滤、遍历和证据来源需要 Product 范围 |
| KB 对 PC 内容的索引 | `crates/pm-application/src/kb_service/indexer.rs` | 索引谓词和重建/重协调语义必须跟随 Product 所有 PC |
| Repository/KB/PC 跨查询 | `crates/pm-infrastructure/src/repo_kb_pc_query.rs` | 证据查询需保留来源 Project，同时解析目标 Product PC |
| Identity 和 analysis report 投影 | `crates/pm-application/src/identity.rs`、`analysis_report.rs` | Analysis report → PC revision/object join 和 Project 本地报告边界需显式映射 |
| Reference target validation | `crates/pm-application/src/reference_targets.rs` | Domain target 解析必须区分 Product 所有 PC 与 Project 所有 ProjC |
| Visualization/UI 投影 | `crates/pm-application/src/visualization/resolver.rs`、`capability_projection.rs` | 现有 Project 上下文和可视化所有权假设需更新 |
| Tests、E2E 和脚本 | PC application tests、`scripts/checkpoint1-e2e.sh`、验收 fixtures | Fixtures、Tenant 隔离、迁移幂等和消费者契约测试需调整 |

这是源码搜索清单，不证明已找到所有消费者。物理设计前必须在新固定的 AI-PM commit 上执行完整 symbol/table/reference 搜索，并由各模块所有者复核。

### 2.4 历史运行时证据 — 不是当前生产状态

仓库中的日期审计材料 `result/审计/four-domain-2026-11-15/00_evidence_baseline.md` 曾报告：该审计快照中核心正式 PC 表（包括 cognition objects/revisions/versions、proposals、approvals、evidence 和 relationships）均为零行，但 `pc.source` 有一行。另一份 checkpoint 验收记录则记录了测试/验收上下文中的八个 draft PC objects 和八个 draft revisions。

这些是**历史且带上下文的观察**。它们不能证明当前生产数量，不能证明当前运行时数据库与审计数据库一致，也不授权现在读取任何数据库。任何执行提案都必须获得单独授权、带环境标识的新只读盘点，并区分 production、staging、development 和 test 数据。

### 2.5 静态 Schema 清单（仅 Repository）

在同一固定 AI-PM 源码基线上，静态审查已编目 18 张 PC 表和一个派生 view：两个全局类型字典加 16 张 Project 范围操作表。覆盖 object/revision/document、relationship/revision、version/member、proposal/member/approval、conflict/conflict_object、source/evidence 和 write_operation。

关键发现：

1. Product 所有权迁移必须重新锚定整个 PC 关系图，而不只是 cognition objects 和 revisions。
2. 目标模型必须将规范 `product_id` 所有权与 Project 来源信息分离。尤其是 evidence 和 PC↔ProjC implementation links：其主体可以归 Product 所有，但仍引用具体 Project。
3. PC-01B 表数量说明（17 与列出的 18 张表）需逐迁移核对。类型数量可解释为 18 个 object types（14 个 canonical + 4 个 snapshot）和 20 个 relationship types（17 个 PC-authority + 3 个 KB-authority）。四种 snapshot type 必须排除在 Product 语义之外；KB 所有关系必须留在 PC 权威范围之外。
4. 固定源码基线中 PCGIT 尚未接通：PostgreSQL `pc.document_revision.content` 是正文权威，`git_commit_sha` 为 NULL。历史导入必须保留数据库正文/哈希，不得臆造 Git commit。
5. 物理基线/catalog 将 `pc.evidence.object_revision_id` 标记为 NOT NULL，而 PC-01B 逻辑 DDL 允许通过 XOR 仅引用 relationship revision 的 Evidence。物理目标设计前必须解决这一不一致；不能假设当前实现支持两种 evidence subject 分支。

逐表处理、不变量清单和差异登记见 [PC-PROD 静态 Schema 清单 V1](../审计/PC-生产-静态-模式-清单-V1.md)。这仍是静态证据；未访问运行时数据库。

### 2.6 PC 正文权威与迁移基线

固定 AI-PM 源码指出，`migrations/0001_baseline.sql` 是 2026-11-09 对旧迁移链 0001–0065 的 squash 快照；squash 后迁移链从 0002 重新开始。旧 PC 正式模型迁移已吸收到 baseline，其 fresh-schema DDL 断言仍位于 `crates/pm-infrastructure/tests/migration_0064.rs`。

PC 正文权威审计也很重要：在固定源码基线上，PostgreSQL 的 `pc.document_revision.content` 是权威，`git_commit_sha` 始终为 NULL，PCGIT 未接通。因此旧 PC 迁移必须保留精确 PostgreSQL 正文/修订版内容和哈希；不得假设存在 PC Git Repository 或合成历史 commit 来源。详见静态 Schema 清单。

物理依赖和逐表处理见 [PC-PROD 表迁移映射 V1](../审计/PC-生产-数据表-迁移-映射-V1.md)，记录 18 表处置、79-FK 依赖图、唯一约束、触发器不变量和目标构建顺序。

源码消费者影响见 [PC-PROD 消费者影响清单 V1](../审计/PC-生产-消费者-影响-清单-V1.md)。跨领域请求与引用解析见 [PC-PROD 上下文与引用契约 V1](PC-生产-上下文-与-REFERENCE-契约-V1.md)。

## 3. 迁移策略备选项

| 策略 | 描述 | 优势 | 风险/成本 | 评估 |
|---|---|---|---|---|
| A. 保留旧数据，Product 全新开始 | 所有 Project 范围 PC 历史原样保留；新建 Product PC，不导入历史 | 数据风险最低；符合当前基线 | 重要 Cognition 需重新编写；历史上下文仍分散 | 安全后备方案 |
| B. 受控原地转换 | 将现有 PC 记录的 `project_id` 重新锚定为 `product_id` | 减少重复存储；可能保留身份 | 多 Product 所有权歧义；FK 和版本语义风险高；难以回滚 | 不推荐 |
| C. 分阶段导入新 Product PC 并保留来源 | 旧 PC 保持不可变/只读；在新 Product 范围创建明确标记为 imported candidate 的记录，保留来源 Project/object/revision/version；人工协调后再发布 | 保留旧来源；避免破坏性重写；支持冲突解决和审计 | 需要映射、重复解决、审查工作和短期双读/引用阶段 | **推荐进入详细设计** |

### 3.1 推荐方向：分阶段、保留来源的导入

以策略 C 作为规划基线，仍须经过详细设计和 Owner 批准。不得修改源 Project 范围 PC 行或 Git 历史。只有在映射和冲突决策获批准后，才在目标模型创建新的 Product 范围身份/修订版。

目标导入应尽可能在字段/声明层保留来源，而不只是存一个源 Project 指针。导入内容一开始是不可信的迁移候选，不自动成为正式 Product Cognition。

无法明确归属单个 Product 的记录应保持未迁移并提交人工处置。不得复制到所有关联 Product。

## 4. 所有权映射与分类

每个源对象必须恰好归入一种处置类别：

- `product_candidate`：有清晰证据表明其表达恰好一个 Product 的 Product 级含义。
- `project_local`：描述 Project 自身计划、实施、架构或 Repository 上下文；留在其所属 Project 领域（通常是 ProjC 或相关 Project 领域）。
- `shared_candidate`：可能适用于多个 Product；需要逐 Product 的明确人工决策，获批后使用独立目标身份。
- `unassigned`：没有可靠 Product 关联或证据；留在旧数据中，不导入。
- `excluded`：测试、重复、无效、已取代或超出范围内容；保留可审计排除理由。

### 4.1 Product 归属规则

只有满足所有适用条件，源记录才能分配给 Product：

1. 源 Project 在相关时间存在有效或历史有效 Product–Project 关联，或存在明确的人工批准映射。
2. 记录语义描述 Product，而不只是 Project。
3. 其他 link 或记录证据没有暗示冲突 Product 归属。
4. Tenant 与目标 Product Tenant 匹配。
5. 源身份和修订版链内部一致。

当前 Product–Project link 不得被倒推为证据，不能证明 Product 在记录创建时拥有该 Project 中所有历史 PC 记录。

### 4.2 Object type 分类

采用 Product 范围 PC 数据模型提出的 taxonomy。特别注意：

- Product Vision、Business Domain、Business Capability、Product Feature Module、Feature、Actor、Scenario、Business Process、Business Rule 和 Product Decision，只有确实表达 Product 语义时才是 Product 候选。
- `page`、`interaction` 和 `domain_object` 需要语义审查。面向客户的 Product UX/业务概念可能符合；内部项目工具、代码级 UI 行为、数据库表和编程语言 struct 不自动符合。
- Repository Module、Technology Stack、Repository 事实和实施观察仍归 ProjC。它们可以成为证据或受治理 PC↔ProjC 关系端点，而不是迁移为 PC 对象。

## 5. 身份、修订版和版本保留

### 5.1 稳定身份

默认不要将旧 Project 范围 object ID 复用为新的 Product 范围 object ID。目标应分配新的 Product 所有身份，并保存不可变迁移来源映射：

- source domain 和 source table/type；
- source tenant ID、source Project ID；
- source object ID 和 stable object key；
- source revision IDs 和 revision numbers；
- source cognition version IDs 和 version numbers；
- source PC document key/path、document/revision IDs 和 content hash；仅当实际存在已填充证据锚点时才保存 source Git SHA（当前 PC 写路径的 `git_commit_sha` 为 NULL）；
- target Product ID 和 target object ID；
- migration batch ID、映射决策、审查者和决策时间戳。

精确物理表示留待后续 Schema 设计。映射必须唯一且可审计。

### 5.2 修订版

每个导入修订版都要将原始 source revision 身份和顺序保留为来源信息。不得重写历史时间戳，也不得声称导入的目标修订版是在原始时间创建。目标修订版应记录导入事件/时间，并指向源修订版。

若规范化后目标内容不同，需同时记录 source content hash、target content hash 和确定性 transformation version。任何语义编辑都产生新的目标修订版，不得重写导入的源快照。

### 5.3 Cognition Version

不得将多个 Project cognition versions 合并成一个伪造的历史 Product version。由导入候选项组装的目标 Product version 是**新策划的 Product 快照**，在实际审批/发布时创建。它可以引用多个旧 Project versions 作为来源，但不得回填时间或冒充旧版本。

### 5.4 Proposals 与 Approvals

旧 proposal/approval 记录保留为不可变源历史。它们不自动算作 Product 级审批，因为其权限和范围原本属于 Project。目标 Product 发布必须创建新的 Product 范围 proposal，并按新批准的 Product 授权模型获得符合条件的人类审批。

## 6. 关系和证据迁移

1. 只有两个端点都被接受到同一目标 Product，且关系含义仍有效时，才迁移 PC↔PC 关系。
2. 保留关系身份/修订版来源和原始端点 ID。
3. 只导入一个端点时，将关系保留为未解决迁移候选；不得发布悬空边。
4. PC↔ProjC implementation relationships 必须引用真实 Project 所有的 ProjC 端点，并保留 ProjC 对实施断言的权威。
5. Repository 证据保留 Project、Repository、commit 和 locator 来源。Commit 引用是证据，不是 Product 所有权证明。
6. KB 证据仍归 KB 所有，并通过稳定 KB ID/revision 引用。不得将 KB 正文复制到 PC 代替 KB 引用。
7. 端点映射到不同 Product 的关系，除非批准单独受治理的跨 Product 关系类型，否则排除在普通 Product 内部关系之外。

## 7. 冲突解决与人工审查

迁移绝不能仅因名称或文本相似就静默合并两个源对象。

每个 Product 候选都执行：

1. 精确身份和来源检查。
2. 语义重复检测（仅生成候选；AI 不得裁决）。
3. 跨源 Project 和修订版的矛盾检测。
4. 依赖和关系端点闭包检查。
5. 证据新鲜度和来源有效性检查。
6. 人工决定：接受为一个 Product 概念、保留为独立概念、作为带明确 lineage 的新概念重写，或拒绝/排除。

高影响对象（Product Vision、Business Domain、Business Capability、Product Feature Module、Business Rule、Product Decision）必须获得明确 Product 权限批准。低风险对象也必须经过 Product 治理策略定义的发布门禁。禁止 AI 自我审批。

## 8. 拟议迁移阶段

| 阶段 | 工作 | 输出/退出门禁 | 执行状态 |
|---|---|---|---|
| M0 — 策略协调 | 明确取代或保留 PC-01A §6.7；批准目标策略、权限和禁止自动发布规则 | Owner 决策记录 | **未批准** |
| M1 — 只读盘点设计/执行 | 定义精确查询、范围、隐私、一致性快照和证据采集；单独授权后执行只读盘点 | 已签署源清单和数据质量报告 | **未开始；本文未授权访问** |
| M2 — 映射和分类 | Project→Product 映射；分类对象、修订版、版本、文档、关系和证据 | 已审查映射 ledger；未解决集合 | **未开始** |
| M3 — 冲突和目标设计 | 解决重复/冲突；定稿源到目标身份映射和转换规则 | 已批准映射规范及物理/API 设计 | **未开始** |
| M4 — Dry-run 导入 | 在隔离非生产环境中对冻结快照执行确定性导入 | Dry-run 报告、协调指标、回滚证明 | **未开始** |
| M5 — 人工审查与发布 | Product 权限人审查候选对象/proposals；仅通过正常 PC 门禁发布 | 已批准 Product Cognition versions | **未开始** |
| M6 — Consumer 切换 | 将消费者迁移到 Product 范围读取；有界过渡期内保留显式旧引用 | Consumer 验收和切换签字 | **未开始** |
| M7 — 旧数据退役决策 | 经保留审查后，决定旧 PC 只读归档还是退役 | 单独 Owner 决策 | **未开始** |

本文未授权任何阶段。M1 本身也需要单独的只读盘点授权。M4–M7 需要明确的执行批准。

## 9. 安全、回滚与完整性要求

未来任何 dry run 或执行前，实施计划必须提供：

- 源 PostgreSQL 状态的不可变、已验证备份，包括精确 PC document/revision 正文和哈希。保留单独验证过的 Git 证据引用，但不要假设 PC 自有 Git 历史存在（固定基线中 PCGIT 未接通）。
- 冻结源快照和确定性 migration batch ID。
- 幂等导入操作，支持续跑并防止重复批次。
- 不更新/删除源行，不重写源 Git 历史。
- 目标隔离和 Tenant 范围复合完整性约束。
- 任何生产写入前必须有完整 dry-run 报告。
- 按 table/type/status/tenant/Project/Product 的协调计数。
- 每个导入 document/revision 的哈希验证。
- relationship、version member、proposal 和 evidence 的引用闭包验证。
- Retrieval parity 和消费者回归测试。
- 回滚计划只能删除或隔离目标导入制品，绝不重写源历史。
- 每个映射、例外、审查者和批准的审计轨迹。
- 对歧义、Tenant 不匹配、源文档/修订版内容缺失、哈希不匹配、存在已填充 Git 证据锚点但外部 Git object 缺失、孤儿端点、意外计数漂移或未批准目标写入，定义明确停止条件。

## 10. 迁移设计验收标准

只有满足以下条件，设计才可提交 Owner 审查：

1. 从固定源码基线盘点当前物理 Schema 和所有 PC 消费者，包括解决 Evidence subject nullability 等已知 Schema/设计差异。
2. 生产数据盘点方法与执行授权分开定义。
3. Project→Product 映射规则覆盖多对多关联和历史 link 有效性。
4. 每个 PC object type 都有明确处置规则。
5. 保留稳定身份、修订版、版本、关系、证据和文档来源。
6. 不从 Project 级快照伪造 Product 全局版本。
7. 明确冲突检测和人工裁决流程。
8. 决定 Product 授权和审批法定人数。
9. 导入确定性、幂等、可测试，且可在不修改源数据的情况下回滚。
10. 消费者切换和旧数据保留计划完整。
11. 执行任何迁移前，Owner 必须明确通过决策取代 PC-01A §6.7。
12. 单独批准实施和执行任务。

## 11. 后续需要 Owner 决策

| ID | 决策 | 当前建议 | 状态 |
|---|---|---|---|
| PC-PROD-13A | 是否取代 PC-01A §6.7，允许受控历史导入 | 仅在详细批准后允许分阶段、保留来源的导入 | **等待 Owner 批准** |
| PC-PROD-13B | 目标迁移策略 | 策略 C：不可变旧源 + Product 范围导入候选 | **建议，未批准** |
| PC-PROD-13C | 未分配/共享记录 | 在明确逐 Product 人工映射前保持未迁移 | **建议** |
| PC-PROD-13D | Product version 构建 | 新策划 Product version；绝不合成历史 Product 快照 | **建议** |
| PC-PROD-13E | 旧数据保留 | 消费者切换和保留审查前将旧记录保持只读 | **建议** |
| PC-PROD-14 | Product 审批权和旧 Q-PC-08 协调 | 提议有效 Product Member 权限；Project Lead 不继承 Product 审批权 | **等待 Owner 决策** |

## 12. 明确不构成授权

本计划不授权：

- 访问或盘点生产/开发数据库。
- 执行任何 SQL migration、DDL、DML、backfill、conversion 或 import。
- 任何 dual-write、兼容 API/view 或部署。
- 修改 AI-PM 代码、API、retrieval 或授权。
- 修改 Product–Project link。
- 批准或发布 Product cognition。
- 修改或删除旧 PC 数据或 Git 历史。
- 切换、发布或部署。

下一安全工作是**仅从源码和 Schema**完成逻辑映射与消费者清单，然后单独申请只读运行时盘点授权。除非 Owner 明确批准 PC-PROD-13A 和详细迁移设计，否则不得开始执行迁移。
