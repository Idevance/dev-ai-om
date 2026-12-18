# PC-PROD 数据表迁移映射 V1

- 状态：**静态设计材料——拟议映射，尚未批准执行**
- 版本：V1.0-draft
- 编制日期：2026-12-08
- 来源仓库：`Idevance/ai-pm`
- 固定来源基线：`1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 物理基线：`migrations/0001_baseline.sql` @ blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`
- 上级文档：[PC-PROD 静态 Schema 清单 V1](PC-生产-静态-模式-清单-V1.md)
- 迁移计划：[PC-PROD 遗留迁移计划 V1](../../designs/PC-生产-遗留-迁移-计划-V1.md)

> **授权边界：** 仅限仓库静态分析。未查询运行时数据库。本文不授权数据盘点、导出、DDL/DML、迁移、回填、双写、部署、发布或切换。除非 Owner 明确取代，PC-01A §6.7 继续有效。

## 1. 执行结论

固定物理基线包含 18 张 PC 表（16 张 Tenant 所有的业务表和两个全局字典）、一个派生视图、79 个外键约束、35 个 UNIQUE 约束、18 个主键以及 17 个 PC trigger 声明。

79 个外键分为：

- **39 个 PC 内部外键**：将 PC 业务表连接到其他 PC 表或全局 PC 类型字典。
- **40 个平台/外部外键**：将 PC 行连接到 `core.tenant`、`core.project` 和 `core.principal`。

39 条内部边构成核心迁移依赖图。40 条外部边不能一概而论：Tenant 引用仍是 Tenant 引用；Actor 引用仍是 Principal 引用；对于 Product 所有的记录，Project 所有权引用必须改为 Product 所有权引用，而来源于 Project 的引用则必须作为溯源信息继续保留为 Project 引用。

本文是逻辑映射和依赖清单，不是最终物理 DDL 提案。

## 2. 规范表处置

处置术语：

- **导入候选**——只有在完成对象级所有权映射并获批后，才能复制到新的 Product 所有目标。
- **重建/播种**——根据获批语义重新创建目标注册表或派生结构，而不是逐行复制历史记录。
- **仅归档遗留记录**——作为不可变溯源/历史予以保留；不得插入活动 Product 业务表。
- **有条件导入**——只有满足所述语义或 Schema 门槛后才能导入。
- **派生**——根据目标权威记录重新构建。

| 当前 PC 表 | 数量类别 | 拟议处置 | Product 范围处理与迁移规则 |
|---|---|---|---|
| `pc.object_type` | 全局字典 | 重建/播种 | Product PC 注册表仅保留规范 Product 语义类型。四个 `layer='snapshot'` 类型（`repository`、`tech_stack`、`delivery_activity`、`module`）不是 Product 概念；在消费者审查后，将其转入 ProjC/Project 快照语义，或从 Product PC 注册表中退役。不得将字典行 ID 作为历史记录迁移。 |
| `pc.relationship_type` | 全局字典 | 重建/播种 | 仅播种 17 个 PC 权威关系类型。三个 KB 权威类型仍由 KB 所有；ProjC 实现关系类型仍由 ProjC 所有。若注册表共享，保留 `owner_domain` 区分。 |
| `pc.cognition_object` | Product 身份根 | 导入候选 | 创建新的目标对象 ID；增加 `product_id`；将每个来源对象分类为 Product 候选 / Project 本地 / 共享 / 未分配 / 排除。重新计算 Product 全局单例和 object-key 冲突；绝不能自动将所有关联 Project 中的每个对象分配进来。 |
| `pc.cognition_revision` | 不可变对象历史 | 有条件导入 | 仅导入属于已接受 Product 对象的修订。保留来源修订 ID/编号/hash/时间/作者作为溯源信息；目标修订使用新身份和实际导入时间。维持修订序列，不得回填伪造历史时间。 |
| `pc.document` | PC 文档身份 | 有条件导入 | 仅导入已接受 Product 对象所需的文档。创建新的 Product 范围文档身份；保留旧 document ID、doc_key/path 和来源 Project 作为溯源信息。解决不同来源 Project 之间的 key/path 冲突。 |
| `pc.document_revision` | 权威 Markdown 正文历史 | 有条件导入 | 精确保留 PostgreSQL 的 `content` 和 `content_hash`；固定基线中 PCGIT 尚未接通，`git_commit_sha` 为 NULL。创建新的目标修订身份和导入事件；不得虚构 Git commit 溯源。重建 FTS。 |
| `pc.relationship` | PC 关系身份 | 有条件导入 | 仅导入两端均映射到同一 Product 的 PC 权威关系，或外部端点契约已明确获批的关系。必须重新计算 Product 范围身份/唯一性。不得将 ProjC 权威的 `implements` 关系作为 PC 关系导入。 |
| `pc.relationship_revision` | 不可变关系历史 | 有条件导入 | 仅导入已接受关系的修订；保留端点身份/修订溯源和来源 Project。目标 ID 映射后验证端点快照。外部 ProjC 引用继续作为显式且带 Project 限定的引用。 |
| `pc.cognition_version` | Project 范围已发布快照 | 仅归档遗留记录 | 绝不将 Project 版本转换为历史 Product 版本。保留版本元数据作为来源溯源。Product 版本必须在 Product 治理批准后创建为新的、经过策划的快照。 |
| `pc.version_member` | 快照成员 | 仅归档遗留记录 | 保留来源成员关系和端点闭包作为溯源。不得将旧成员批量插入新的 Product 版本。新的 Product 版本成员应从已接受的 Product 对象/关系修订中策划生成。 |
| `pc.proposal` | Project 范围治理提案 | 仅归档遗留记录 | 保留提案正文/hash/状态/预期版本/来源和时间戳。不得延续活动状态，也不得暗示获得 Product 审批。任何需要发布的导入候选都应创建新的 Product 范围提案。 |
| `pc.proposal_member` | 提案变更集 | 仅归档遗留记录 | 精确保留来源目标 ID/修订/变更类型。仅作为迁移沿袭证据；不得在未重新构建提案的情况下，将旧成员挂接到新的 Product 提案。 |
| `pc.approval` | Project 权限域决策事实 | 仅归档遗留记录 | 保留不可变决策事实和 Actor ID。绝不将 Project 范围审批视为 Product 审批；必须根据获批的 Product 权限模型重新审批。 |
| `pc.conflict` | 冲突记录 | 有条件导入 | 在归档中保留所有来源冲突。只有在映射后底层 Product 候选仍然冲突时，才重新创建 Product 冲突；使用新的冲突身份并明确记录来源沿袭。 |
| `pc.conflict_object` | 冲突目标集合 | 有条件导入 | 只有每个目标端点都已获得明确 Product 处置后才能映射。未解决或跨 Product 目标保留在归档/审查队列；绝不创建悬空的 Product 冲突成员。 |
| `pc.source` | 来源注册 | 有条件导入 | 为导入的 Product 候选重新注册所需来源，使用新的 Product Owner 范围，并保留来源 domain/type/id/revision 以及来源 Project 起点。KB 仍是来源权威；不得复制 KB 正文内容。 |
| `pc.evidence` | 附加到修订的证据 | 有条件导入 | 只有在其主体修订和来源都已映射、且目标证据契约有效时才导入。保留来源 Project/repository/commit/locator/hash 和验证状态。目标 DDL 设计前必须解决当前物理 Schema 的 NOT NULL/XOR 不匹配。 |
| `pc.write_operation` | Project 范围幂等/恢复账本 | 仅归档遗留记录 | 为审计保留 operation ID、request fingerprint、command/status/error/output 引用。不得将 pending/failed/git_committed 操作重放或导入活动 Product 账本；operation ID 和请求语义均属于 Project 范围。 |

### 2.1 非表类产物

| 产物 | 处置 | 规则 |
|---|---|---|
| `pc.v_revision_versioned` | 派生 | 目标 object/revision/version member 模型获批后重新创建。绝不迁移视图行。 |

## 3. 外键依赖图

### 3.1 PC 内部依赖矩阵（39 个 FK 约束）

下表列出每张业务表所连接的所有目标表族。确切的来源列元组和目标 key 元组由固定基线中具名约束定义；当前所有带 Owner 的复合引用均包含 `tenant_id, project_id`。

| 来源表 | 内部 FK 目标 | 目标设计规则 |
|---|---|---|
| `approval` | `proposal`（1 个） | 重新设置为 `tenant_id, product_id, proposal_id`；审批行本身仍仅作为遗留溯源，不是 Product 决策。 |
| `cognition_object` | `cognition_revision`（当前指针）、`cognition_object`（取代关系）、`object_type` | 当前修订和取代引用改为同一 Product 的复合 FK；类型注册表重新播种。 |
| `cognition_revision` | `document`、`document_revision`、`cognition_object` | 所有 object/document/revision 引用均改为同一 Product 的复合 FK；保留文档/修订溯源。 |
| `cognition_version` | `proposal` | 历史版本仍仅归档；任何新 Product 版本都指向新的 Product 提案。 |
| `conflict_object` | `conflict`、`cognition_object`、`relationship` | Product 冲突目标要求端点闭包位于同一 Product；未解决目标仍仅归档。 |
| `document_revision` | `document` | Product 文档修订必须引用同一 Product 的文档。 |
| `evidence` | `cognition_revision`、`relationship_revision`、`source` | Evidence 主体和来源引用必须在 Product 目标模型内解析；单独保留 Project 来源。 |
| `proposal_member` | `proposal`、`cognition_object`、`cognition_revision`、`relationship`、`relationship_revision` | 旧成员保留在归档；新建 Product 提案成员要求所有 Product 范围端点和修订均能解析。 |
| `proposal` | `source` | 新 Product 提案的来源引用必须指向 Product 范围来源注册，或明确支持的外部来源引用。 |
| `relationship` | `cognition_object`、`relationship_revision`、`relationship`（取代关系）、`relationship_type` | PC 内部关系改为 Product 本地；ProjC 权威关系仍留在 ProjC。 |
| `relationship_revision` | `relationship`、`document`、`document_revision`、`cognition_object`、`cognition_revision` | 使用 Product Owner key 重建端点和文档复合 FK；外部 Project/ProjC 引用保留为带类型的外部锚点。 |
| `version_member` | `cognition_version`、`cognition_object`、`cognition_revision`、`relationship`、`relationship_revision` | 新 Product 版本成员必须属于同一 Product，并满足端点闭包 trigger。旧成员关系仅归档。 |
| `proposal` / `source` / `write_operation` | — | 除上述目标外，没有其他 PC 内部 FK 目标。 |

**数量核对：** 矩阵涵盖 39 个 PC 内部 FK 约束。两个全局字典是目标，而非 Product 所有的迁移记录。派生视图不属于 FK 图。

### 3.2 平台/外部依赖矩阵（40 个 FK 约束）

| 被引用的平台表 | 当前 FK 角色 | Product 目标处理 |
|---|---|---|
| `core.tenant` | 在 approval、cognition_version、conflict/conflict_object、document/document_revision、proposal/proposal_member、relationship/relationship_revision、version_member 和 write_operation 上提供 Tenant 隔离锚点 | 保留 `tenant_id`；必须与 `core.product.tenant_id` 核验 Tenant 一致性。不得放宽 Tenant 隔离。 |
| `core.project` | 当前所有 Project 范围业务根记录及若干子表上的 PC Owner FK | 对 Product 所有的 PC 记录，替换为 `core.product(tenant_id,id)`。仅当来源/evidence/实现事实确实起源于 Project 时，才保留 nullable `origin_project_id` 或带类型的 Project 引用。 |
| `core.principal` | created_by / updated_by / collected_by / confirmed_by / decided_by / resolved_by Actor 引用 | 将 Actor 溯源保留为 Principal 引用。必须根据 Product 策略重新评估授权；不得改写 Actor 历史。 |

### 3.3 按来源表列出的完整内部边清单

以下是明确的 PC 到 PC 边清单（39 个约束）。保留约束名称，以便未来迁移逐一核对每条边：

| 来源表 | 约束 | 来源列 → 目标列 |
|---|---|---|
| approval | `approval_tenant_id_project_id_proposal_id_fkey` | `(tenant_id,project_id,proposal_id) → proposal(tenant_id,project_id,id)` |
| cognition_object | `cognition_object_current_revision_fkey` | `(tenant_id,project_id,id,current_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)` |
| cognition_object | `cognition_object_object_type_fkey` | `object_type → object_type(type_key)` |
| cognition_object | `cognition_object_superseded_by_fkey` | `(tenant_id,project_id,superseded_by_id) → cognition_object(tenant_id,project_id,id)` |
| cognition_revision | `cognition_revision_document_fkey` | `(tenant_id,project_id,document_id) → document(tenant_id,project_id,id)` |
| cognition_revision | `cognition_revision_document_revision_fkey` | `(tenant_id,project_id,document_id,document_revision_id) → document_revision(tenant_id,project_id,document_id,id)` |
| cognition_revision | `cognition_revision_object_composite_fkey` | `(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)` |
| cognition_version | `cognition_version_tenant_id_project_id_source_proposal_id_fkey` | `(tenant_id,project_id,source_proposal_id) → proposal(tenant_id,project_id,id)` |
| conflict_object | `conflict_object_tenant_id_project_id_conflict_id_fkey` | `(tenant_id,project_id,conflict_id) → conflict(tenant_id,project_id,id)` |
| conflict_object | `conflict_object_tenant_id_project_id_object_id_fkey` | `(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)` |
| conflict_object | `conflict_object_tenant_id_project_id_relationship_id_fkey` | `(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)` |
| document_revision | `document_revision_tenant_id_project_id_document_id_fkey` | `(tenant_id,project_id,document_id) → document(tenant_id,project_id,id)` |
| evidence | `evidence_object_revision_fkey` | `(tenant_id,project_id,object_revision_id) → cognition_revision(tenant_id,project_id,id)` |
| evidence | `evidence_relationship_revision_fkey` | `(tenant_id,project_id,relationship_revision_id) → relationship_revision(tenant_id,project_id,id)` |
| evidence | `evidence_source_composite_fkey` | `(tenant_id,project_id,source_id) → source(tenant_id,project_id,id)` |
| proposal_member | `proposal_member_tenant_id_project_id_object_id_fkey` | `(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)` |
| proposal_member | `proposal_member_tenant_id_project_id_object_id_object_revi_fkey` | `(tenant_id,project_id,object_id,object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)` |
| proposal_member | `proposal_member_tenant_id_project_id_proposal_id_fkey` | `(tenant_id,project_id,proposal_id) → proposal(tenant_id,project_id,id)` |
| proposal_member | `proposal_member_tenant_id_project_id_relationship_id_fkey` | `(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)` |
| proposal_member | `proposal_member_tenant_id_project_id_relationship_id_relat_fkey` | `(tenant_id,project_id,relationship_id,relationship_revision_id) → relationship_revision(tenant_id,project_id,relationship_id,id)` |
| proposal | `proposal_tenant_id_project_id_source_id_fkey` | `(tenant_id,project_id,source_id) → source(tenant_id,project_id,id)` |
| relationship | `relationship_current_revision_fkey` | `(tenant_id,project_id,id,current_revision_id) → relationship_revision(tenant_id,project_id,relationship_id,id)` |
| relationship | `relationship_relationship_type_key_fkey` | `relationship_type_key → relationship_type(type_key)` |
| relationship | `relationship_tenant_id_project_id_source_object_id_fkey` | `(tenant_id,project_id,source_object_id) → cognition_object(tenant_id,project_id,id)` |
| relationship | `relationship_tenant_id_project_id_superseded_by_id_fkey` | `(tenant_id,project_id,superseded_by_id) → relationship(tenant_id,project_id,id)` |
| relationship | `relationship_tenant_id_project_id_target_object_id_fkey` | `(tenant_id,project_id,target_object_id) → cognition_object(tenant_id,project_id,id)` |
| relationship_revision | `relationship_revision_relationship_type_key_fkey` | `relationship_type_key → relationship_type(type_key)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_document_id_doc_fkey` | `(tenant_id,project_id,document_id,document_revision_id) → document_revision(tenant_id,project_id,document_id,id)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_document_id_fkey` | `(tenant_id,project_id,document_id) → document(tenant_id,project_id,id)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_relationship_id_fkey` | `(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_source_object__fkey1` | `(tenant_id,project_id,source_object_id,source_object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_source_object_i_fkey` | `(tenant_id,project_id,source_object_id) → cognition_object(tenant_id,project_id,id)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_target_object__fkey1` | `(tenant_id,project_id,target_object_id,target_object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)` |
| relationship_revision | `relationship_revision_tenant_id_project_id_target_object_i_fkey` | `(tenant_id,project_id,target_object_id) → cognition_object(tenant_id,project_id,id)` |
| version_member | `version_member_tenant_id_project_id_object_id_fkey` | `(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)` |
| version_member | `version_member_tenant_id_project_id_object_id_object_revis_fkey` | `(tenant_id,project_id,object_id,object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)` |
| version_member | `version_member_tenant_id_project_id_relationship_id_fkey` | `(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)` |
| version_member | `version_member_tenant_id_project_id_relationship_id_relati_fkey` | `(tenant_id,project_id,relationship_id,relationship_revision_id) → relationship_revision(tenant_id,project_id,relationship_id,id)` |
| version_member | `version_member_tenant_id_project_id_version_id_fkey` | `(tenant_id,project_id,version_id) → cognition_version(tenant_id,project_id,id)` |

### 3.4 按来源表列出的外部 FK 清单

| 来源表 | 外部 FK 目标 |
|---|---|
| approval | `core.principal`（decided_by）、`core.tenant`、`core.project` |
| cognition_object | `core.principal`（created_by、updated_by）、`core.project` |
| cognition_revision | `core.project` |
| cognition_version | `core.principal`（confirmed_by）、`core.tenant`、`core.project` |
| conflict | `core.principal`（created_by、resolved_by）、`core.tenant`、`core.project` |
| conflict_object | `core.tenant` |
| document | `core.tenant`、`core.project` |
| document_revision | `core.principal`（created_by）、`core.tenant`、`core.project` |
| evidence | `core.principal`（created_by）、`core.project` |
| proposal | `core.principal`（created_by）、`core.tenant`、`core.project` |
| proposal_member | `core.tenant`、`core.project` |
| relationship | `core.principal`（created_by）、`core.tenant`、`core.project` |
| relationship_revision | `core.principal`（created_by）、`core.tenant`、`core.project` |
| source | `core.principal`（collected_by）、`core.project` |
| version_member | `core.tenant`、`core.project` |
| write_operation | `core.principal`（created_by）、`core.tenant`、`core.project` |

## 4. 约束与 trigger 迁移要求

### 4.1 主键与唯一约束

固定基线有 18 个主键和 35 个 UNIQUE 约束。Product 范围变更的关键点：

- 在仍有用的情况下保留 Tenant 级稳定 ID，同时为每个由同 Product FK 引用的目标增加带 Product 限定的复合 key。
- 对象 key 唯一性从 `(tenant_id, project_id, object_key)` 重新设置为 `(tenant_id, product_id, object_key)`。
- 对象修订唯一性从 `(tenant_id, project_id, object_id, revision_no)` 重新设置为 Product 范围；关系修订编号也同样处理。
- Product 版本编号从 `(tenant_id, project_id, version_no)` 重新设置为 `(tenant_id, product_id, version_no)`。
- Product Profile/Vision 单例唯一性提升到整个 Product 范围，而非原先每个 Project 一个。
- 按 Product 重新设置待审批唯一性、提案成员目标唯一性、关系身份唯一性、证据身份唯一性和版本成员唯一性。
- 保留有意设置的部分索引谓词（仅 pending、活动单例、成员目标类型、pending/recovery write-operation 状态）；不得意外扩大其适用范围。
- 单独解决 source-key 唯一性：来自两个 Project 的相同来源引用，可能代表一个共享外部来源、两条溯源观察，或相互冲突的记录。不得预先假定其中任何一种。

物理设计期间必须重新读取完整 UNIQUE 约束和部分索引 DDL；本文记录的是迁移维度，不是替代 SQL。

### 4.2 Trigger 与状态机要求

固定基线包含 17 个 PC trigger 声明。必须保留其不变量意图，但不能机械地将 Project 谓词复制到 Product SQL：

| 表 | 现有 trigger/不变量 | Product 目标要求 |
|---|---|---|
| approval | 不可变审批锚点；pending → approved/rejected 仅允许一次 | 遗留审批仅归档；任何新的 Product 审批都必须绑定 Product 提案 hash/version 和获授权的 Product 审批人 |
| cognition_object | 仅允许身份记录删除；终态生命周期；取代关系必须有后继对象 | Product 本地生命周期和后继引用 |
| cognition_revision | 仅追加 | Product 修订历史仅追加 |
| document_revision | 正文历史仅追加 | 导入后正文/hash 精确且不可变 |
| proposal | 离开 draft 后冻结提案内容锚点 | Product 提案提交后，其 hash/expected-version 锚点不可变 |
| proposal_member | 提案离开 draft 后冻结成员 | 新 Product 提案成员在同一状态转换时冻结 |
| relationship | 端点锚点不可变；终态生命周期；仅允许身份记录删除 | Product 本地端点或明确标记类型的外部 ProjC 引用；保留生命周期 |
| relationship_revision | 端点身份必须匹配关系；仅追加 | 插入前验证映射后的端点和修订 ID；仅追加 |
| cognition_version | 版本锚点不可变；仅允许 published → archived；禁止删除 | 新 Product 版本发布后不可变 |
| version_member | 成员关系不可变；关系端点闭包 | Product 版本成员不可变且满足端点闭包 |
| write_operation | completed/abandoned 为终态 | 活动 Product 账本使用 Product 范围幂等性；遗留操作仅归档 |

另有一组 trigger 以 **constraint trigger** 形式安装在 `proposal_member` 上，覆盖 insert 和 mutation/delete 路径；无论 trigger 的具体 DDL 形式如何，目标都必须保留提案成员锚定保护。`version_member` 上的端点闭包 trigger 延迟到事务结束执行，必须使用 Product key 重建。

### 4.3 保留为阻塞门槛的已知 Schema 不匹配

物理基线将 `pc.evidence.object_revision_id` 标记为 NOT NULL，而其 XOR 检查在逻辑形式上也允许 relationship-revision 分支。当前物理 Schema 无法插入仅关联 relationship 的 Evidence。冻结 Evidence 映射前，Product 目标 DDL 必须明确选择预期契约并通过测试验证。

## 5. 未来目标构建的依赖顺序

这是拟议的目标构建顺序，不是执行计划：

1. Product 所有权根和获批的 Product 类型注册表。
2. Product 范围文档身份和文档修订。
3. Cognition 对象身份和对象修订。
4. 在端点映射规则确定后，创建关系身份和关系修订。
5. 在来源/修订契约确定后，创建 Product 来源注册和 Evidence。
6. 在 Product 权限模型获批后，创建 Product proposal/member 和 approval Schema。
7. 在 Product 快照语义获批后，创建 Product cognition version 和成员。
8. 在 object/relationship 映射闭包确定后，创建 conflict 记录和 conflict member。
9. Product 范围幂等账本、API/service guards 和消费者投影。
10. 根据目标权威数据重建派生 FTS、视图和检索索引。

最终物理顺序可能需要为满足延迟 FK 环而调整（尤其是 object current-revision 和 relationship current-revision 指针）。这些环需要延迟约束或受控的两阶段目标插入；不得削弱约束。

## 6. 迁移映射账本契约

任何 dry run 开始前，每条拟导入的来源记录都必须有账本条目，至少包含：

- 来源仓库 commit 和 Schema 基线；
- 来源表、tenant ID、Project ID、来源主键；
- 来源 object key/type，以及适用时完整的来源 revision/version 沿袭；
- 来源 document key/path/content hash 和精确内容快照引用；
- 来源 Product–Project 关联证据及其有效时间评估；
- 语义处置及理由（`product_candidate`、`project_local`、`shared_candidate`、`unassigned`、`excluded`）；
- 目标 Product ID（决定前可为空）、目标表/type 和目标 ID（创建前可为空）；
- 每个内部 FK 端点的来源到目标 ID 映射；
- 保留的来源 Project 溯源和外部领域引用；
- 冲突/重复决策、审查人、审批引用和时间戳；
- 确定性转换版本、来源 hash 和目标 hash；
- 导入批次 ID、幂等 key、结果和对账状态。

该账本不能替代 Product 治理，也不能自行发布 cognition。

## 7. 阻塞设计决策与未解决问题

| ID | 问题 | 阻塞原因 | 必需后续行动 |
|---|---|---|---|
| MAP-01 | Product Owner / 委派审批人权限和法定人数 | 缺少有效权限模型，无法最终确定 Approval、Proposal 和 Version 语义 | 完成 PC-PROD-14 治理设计并由 Owner 决策 |
| MAP-02 | Product 全局单例冲突处理 | 原 Project 单例可能存在分歧或重复 | 定义候选选择、合并/改写和拒绝工作流 |
| MAP-03 | 多 Product 的 Project 映射 | 一个 Project 可以关联多个 Product；关联本身不能证明记录所有权 | 要求逐记录语义映射；决定共享内容策略 |
| MAP-04 | Product/ProjC 外部端点契约 | 当前 PC 关系模型具有带类型的外部端点，而实现断言由 ProjC 所有 | 定义稳定的 ProjC 目标身份/修订引用及来源 Project 权威 |
| MAP-05 | Evidence 主体可空性 | 物理基线与逻辑 XOR 模型冲突 | 决定是否支持 relationship-revision Evidence；对齐 DDL、service 和测试 |
| MAP-06 | 跨 Project 的 Source/Evidence 身份 | 共享来源注册和溯源观察可能不同 | 决定规范来源身份与每 Project 观察身份 |
| MAP-07 | Write-operation 保留策略 | 历史操作属于 Project 范围，且可能包含非终态恢复状态 | 定义归档格式/保留策略；绝不将旧操作重放到活动 Product 账本 |
| MAP-08 | PCGIT 和文档权威 | 当前 PC 正文是 PostgreSQL content，而非 Git | 单独决定未来 Product PC Markdown/Git 权威；不得改写历史溯源 |
| MAP-09 | 分类体系和关系注册表拆分 | 4 个 snapshot 对象类型和 3 个 KB 关系类型不得泄漏到 Product PC | 确认注册表所有权及 ProjC/KB 消费者替代方案 |
| MAP-10 | PC-01B 物理表数量差异 | PC-01B 数量文本仍写 17，而当前具名物理清单为 18 | 在独立文档对账任务中修正规范 PC-01B 文档 |

## 8. 就绪度评估

**静态映射覆盖：表/FK 处置基本完整；尚未达到执行或最终物理 DDL 就绪状态。**

申请只读运行时盘点授权前，必须完成：

1. 在新的固定 AI-PM commit 上完成完整的当前源码消费者搜索。
2. Product 审批权限和委派角色模型。
3. Product–Project 历史关联策略。
4. 对象类型分类以及 ProjC/KB 注册表所有权。
5. Evidence/Source 身份契约。
6. 物理目标模型，以及对延迟 FK 环的明确处理。
7. 精确的只读盘点 SQL、环境身份核验和输出最小化方案。

本文不授权运行时盘点或迁移。
