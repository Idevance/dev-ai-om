# PC-PROD 静态 Schema 清单 V1

- 状态：**静态源码/Schema 审计 — 仅作为设计输入**
- 版本：V1.0
- 编制日期：2026-12-08
- 目标架构：PC 按 Product 范围限定（`product_id`）；ProjC 仍按 Project 范围限定（`project_id`）
- AI-PM 来源基线：`1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 上级文档：[PC-PROD 遗留迁移计划 V1](../designs/PC-生产-遗留-迁移-计划-V1.md)
- 相关文档：[Product 范围限定 PC 数据模型 V1](../designs/产品-范围限定-PC-数据-模型-V1.md)

> **授权边界：** 本文仅静态审查仓库 migration、设计 DDL、源码引用和有日期的审计材料。未查询任何数据库。本文不授权运行时盘点、导出、DDL/DML、回填、迁移、双写、部署、发布或切换。除非 Owner 另行明确取代，PC-01A §6.7 继续有效。

详细映射见：[PC-PROD 数据表迁移映射 V1](PC-生产-数据表-迁移-映射-V1.md) — 包含逐表处置、全部 39 条 PC 内部 FK 边、外部 FK 家族，以及目标约束/触发器要求。

## 1. 执行摘要

1. 从 Project 范围迁移到 Product 范围是一次**整个领域的所有权迁移**，而不是将 `project_id` 列重命名为 `product_id`。
2. 固定来源和审计材料所代表的 PC Schema 清单包含 **18 张表和一个派生视图**。PC-01B V1.2 仍包含较早的数量表述（“15 → 17”/“17 张新表”），与其清单矩阵及有日期的数据库清单所列 18 张表不一致。批准物理 DDL 前，必须根据完整 migration 链解决这一差异。
3. 清单由 **两个平台级类型字典和 16 张 Tenant 所有的业务表**组成。当前模型中的业务表均按 Project 范围限定；类型字典为全局表。
4. Product 范围限定必须同时覆盖身份、修订、关系、版本/成员、提案/成员、审批、冲突范围、文档正文、来源/证据和幂等账本。
5. 不能简单地从每条记录中删除 `project_id`。它仍是特定 Project 产生的证据和跨领域链接的重要**来源/实现溯源信息**，必须与规范 Owner key 区分。
6. 类型数量可以对账：18 条对象类型记录 = 14 个规范语义类型 + 4 个保留的 snapshot 类型；20 条关系类型记录 = 17 个 PC 权威类型 + 3 个 KB 权威类型。这不是数量不一致，但必须保留 Product/ProjC/KB 的权威划分。
7. 历史迁移不能安全地将某 Project 范围记录分配给所有关联到该 Project 的 Product。分配必须有语义所有权证据，并审查带时间维度的 Product–Project 关联。

## 2. 静态来源依据与证据质量

审查基于 AI-PM 提交 `1e85c77d75cf145838f1068f3c1850fe07261f3d`：

- `migrations/0001_baseline.sql` — 由 2026-11-09 对旧 migration 链 0001–0065 进行 squash 后生成的最终 Schema 快照（记录的 Schema/data dump 等价性差异为零）；squash 后的新 migration 链从 0002 重新开始。
- `result/reference/ai-pm-migration-ledger.md` — squash 边界和基线之后 migration 编号的权威记录。
- `migrations/0007_relationship_owner_domain_seeds.sql` — 在 `pc.relationship_type` 中增加 `owner_domain`，约束为 `pc|kb`。
- `migrations/0009_pc_revision_fts.sql` — 增加派生 PostgreSQL 全文检索列/索引，并替换 document-revision guard。
- `migrations/0029_cognition_revision_no_unique.sql`、`0031_proposal_expire_columns.sql`、`0032_write_operation_request_fingerprint.sql`、`0033_pc_propose_identity_command.sql`、`0034_proposal_transition_guard.sql` — 基线之后 PC 约束、状态和账本的演进。
- `result/acceptance/kp1-pc01b-acceptance-record-v1.md` 与 `crates/pm-infrastructure/tests/migration_0064.rs` — 证明历史 PC 正式模型 migration 已被吸收到基线，且其 DDL 断言仍保留在测试中。
- `result/架构/product-cognition/pc-01b/` — PC-01B V1.2 逻辑 DDL、隔离矩阵、生命周期、append-only 和发布约束。
- `result/审计/kb-analysis-pc-2026-11-15/01_database_inventory.md` 与 `04_pc_domain_audit.md` — 有日期的 Schema/运行时审计证据。
- `result/审计/four-domain-2026-11-15/00_evidence_baseline.md` — 有日期的行数证据。
- 对 PC 应用服务和消费者进行了静态代码搜索。

### 2.1 发现的 squash 后 PC DDL 变更

| Migration | 已核验变更 | 对 Product 范围的影响 |
|---|---|---|
| `0007_relationship_owner_domain_seeds.sql` | 增加 `owner_domain`（`pc|kb`）和八个关系 seed；最终 20 项目录包含 17 个 PC 权威类型 + 3 个 KB 权威类型 | 保留权威归属；不得将 KB 所有关系类型导入 Product PC |
| `0009_pc_revision_fts.sql` | 增加 `pc.document_revision.search_tsv`、GIN 索引和触发器；允许派生 FTS 更新，同时保持正文列不可变 | Product 范围切换后重建该派生索引 |
| `0029_cognition_revision_no_unique.sql` | 为 PC 和 ProjC cognition revision 增加 `(object_id, revision_no)` 唯一约束 | 按 Product 重新设置 PC 唯一约束，同时保留对象本地修订编号 |
| `0031_proposal_expire_columns.sql` | 为 PC/ProjC proposal 增加 `expired_at` 和 `expired_reason` | 保留历史提案终态事实 |
| `0032_write_operation_request_fingerprint.sql` | 增加 `request_fingerprint`，并扩展 write-operation command CHECK | Product 范围幂等账本必须保留请求指纹和命令兼容语义 |
| `0033_pc_propose_identity_command.sql` | 将 `pc_propose_identity` 加入 PC write-operation command CHECK | 若目标设计保留该命令，必须保留身份引导的幂等语义 |
| `0034_proposal_transition_guard.sql` | 增加数据库 trigger/function，强制执行 PC proposal 状态转换白名单 | 在 Product 所有权下重建状态 guard；导入时不得弱化状态转换 |

旧 PC 正式模型 migration（`0064_pc_formal_model.sql`）已不是当前增量 migration 文件：其 Schema 已被吸收到 2026-11-09 的 `0001_baseline.sql` squash 中。`migration_0064.rs` 仍作为全新 Schema 的 DDL 断言测试存在，并非当前 migration 链中的活动步骤。

**证据区分：** `0001_baseline.sql` 是 squash 前 migration 链的最终快照，不是旧增量 migration `0001`。固定来源基线的有效 Schema = 该快照 + 当前链中的 squash 后 migrations。DDL 文档和有日期的审计文件描述设计/Schema 历史及特定过去环境/时间，不能证明当前生产行数或当前运行时状态。

## 3. 表清单与目标处置

### 3.1 平台级字典（2 张）

| 当前表 | 当前范围 | Product 范围处置 |
|---|---|---|
| `pc.object_type` | 平台/全局；无 tenant 或 project owner | 保持全局。18 条记录由 14 个规范语义类型和四个保留的 `snapshot` 类型（`repository`、`tech_stack`、`delivery_activity`、`module`）组成。四个 snapshot 类型是 Project/Repository 事实，不得提升为 Product PC。 |
| `pc.relationship_type` | 平台/全局；包含 `owner_domain` 分类 | 仅对真正全局的关系语义保持全局。20 条记录由 17 个 PC 权威关系类型和 3 个 KB 权威关系类型组成（`owner_domain` 区分 `pc|kb`）。Project 实现关系仍由 ProjC 掌握权威，不得移入 PC 注册表。 |

### 3.2 PC 身份、修订和正文（4 张）

| 当前表 | 当前 Owner key | 目标设计影响 |
|---|---|---|
| `pc.cognition_object` | `tenant_id, project_id` | 增加规范 `product_id`；按 Product 重新设置稳定身份、object-key 唯一性、current-revision 和 supersession 引用。Product Profile/Vision 单例唯一性提升为 Product 范围。 |
| `pc.cognition_revision` | `tenant_id, project_id, object_id` | 增加 `product_id`；保留 append-only 修订链和 content hash；按 Product 重新设置 object 和 document 复合 FK。 |
| `pc.document` | `tenant_id, project_id` | PC 所有正文身份改为 Product 范围。保留 document key/path 身份，并显式映射每份来源文档。 |
| `pc.document_revision` | `tenant_id, project_id, document_id` | 修订历史改为 Product 范围。在固定来源基线中，PostgreSQL 的 `content` 是实际正文权威，`git_commit_sha` 记录值始终为 NULL（PCGIT 尚未接通）；必须保留精确内容和 content hash，不得虚构 Git 溯源。Search vector/FTS 是派生数据，应重建。 |

### 3.3 关系与版本快照（4 张）

| 当前表 | 当前 Owner key | 目标设计影响 |
|---|---|---|
| `pc.relationship` | `tenant_id, project_id` | PC 所有关系身份改为 Product 范围。保留 Project 范围的 ProjC 端点作为显式外部引用；不得重新拥有 ProjC 事实。 |
| `pc.relationship_revision` | `tenant_id, project_id, relationship_id` | Product 范围的不可变关系历史。保留端点身份和端点修订快照，包括外部 Project 来源信息。 |
| `pc.cognition_version` | `tenant_id, project_id` | Product 范围的版本序列和前驱链。不得把历史 Project 版本合并成虚构的 Product 版本。 |
| `pc.version_member` | `tenant_id, project_id, version_id` | Product 范围的成员集合；保留 object/relationship XOR、复合端点 FK、成员不可变性和端点闭包校验。 |

### 3.4 治理与冲突（5 张）

| 当前表 | 当前 Owner key | 目标设计影响 |
|---|---|---|
| `pc.proposal` | `tenant_id, project_id` | Product 范围提案和 expected-version CAS。旧审批不能视为 Product 审批。 |
| `pc.proposal_member` | `tenant_id, project_id, proposal_id` | Product 范围目标/成员 FK；保留精确的 change-kind 和目标修订语义。 |
| `pc.approval` | `tenant_id, project_id, proposal_id` | Product 范围不可变审批事实。必须在 Product 权威下重新评估授权审批人身份；不得自动继承 Project Lead 权限。 |
| `pc.conflict` | `tenant_id, project_id` | Product 范围语义冲突。保留检测来源和源 Project 溯源。 |
| `pc.conflict_object` | `tenant_id, project_id, conflict_id` | Product 范围冻结目标集合；保留 object/relationship XOR 和复合 FK 闭包。 |

### 3.5 溯源与写入账本（3 张）

| 当前表 | 当前 Owner key | 目标设计影响 |
|---|---|---|
| `pc.source` | `tenant_id, project_id` | 当来源注册服务于 Product Cognition 时，归属 Product PC；但来源本身仍可能来自 Project、KB、Requirement 或外部领域。必须区分 Product Owner 与来源起点 Project。 |
| `pc.evidence` | `tenant_id, project_id` | 附加到 Product 修订的证据需要 Product 范围及明确的来源元数据（如来源 Project、repository、commit、test run）。保留 evidence hash 和验证状态；验证不等于正式 Product 审批。 |
| `pc.write_operation` | `tenant_id, project_id, operation_id` | 幂等账本改为 Product 范围。保留 operation ID、command、expected hash、commit SHA、输出引用和恢复状态。 |

### 3.6 派生视图（1 个）

- `pc.v_revision_versioned` 用于派生某修订是否包含在已发布版本中。应根据 Product 范围 key 重建；它不是独立的 migration 来源。

### 3.7 物理 Schema 不匹配：Evidence 主体可空性

PC-01B 逻辑 DDL 将 `object_revision_id` 和 `relationship_revision_id` 均声明为 nullable，并通过 XOR CHECK 允许 Evidence 关联其中任一类修订。但 squash 后物理基线和有日期的 `inv_columns.tsv` 均报告 `pc.evidence.object_revision_id` 为 **NOT NULL**，而 `relationship_revision_id` 为 nullable。因此，尽管逻辑设计和服务结构暴露了该分支，XOR CHECK 在该物理 Schema 下仍使仅关联 relationship 的 Evidence 无法插入。

这是 Schema/设计不匹配，不是运行时数据声明。批准 Product 物理 DDL 前，必须决定 relationship-revision Evidence 是否属于必须支持的能力。若是，目标 Schema 必须明确允许预期的 XOR 结构，并由测试证明两个分支；若否，则收窄逻辑契约和服务 API。不得假设旧物理数据库已支持完整逻辑契约。

## 4. 必须保留的现有关联不变量

PC-01B V1.2 模型依赖复合所有权 key，而非仅依赖应用层过滤。物理设计审查必须在改变 Owner 维度时保留不变量模式：

1. 当前 Owner 对 `(tenant_id, project_id)` 引用 `core.project(tenant_id,id)`；PC 行暴露 `UNIQUE(tenant_id,project_id,id)`，以便同范围复合 FK 强制隔离。
2. Product 目标应使用 `(tenant_id, product_id)` → `core.product(tenant_id,id)`，并在 Product 所有实体上增加 `UNIQUE(tenant_id,product_id,id)`。
3. Object 的 current-revision 和 supersession 指针必须继续引用同一 Product。
4. Cognition Revision 必须指向属于同一 Product、同一 Document 的 Object 和 Document Revision。
5. Relationship 内部端点及端点修订必须属于同一 Product；外部 ProjC 端点必须根据 Project/ProjC 权威校验，并保留来源 Project 身份。
6. Version member 必须指向同一 Product 的 object/relationship revision；保留 XOR 和延迟执行的端点闭包校验。
7. Proposal member 和 approval 必须锚定到同一 Product 的 proposal/revision/version 状态。
8. Conflict 冻结目标必须是同一 Product 的 PC 对象/关系。
9. 指向 KB 或其他领域的 source/evidence 引用仍是服务边界引用（domain/type/id/revision）；不得引入跨服务外键。
10. 对修订、版本、成员、审批、来源和证据等，继续执行适用的 append-only 与历史不可变保护。

Product 范围实现不得为了简化迁移而削弱这些保证。

## 5. 重要的所有权区分：Owner Product 与来源 Project

当前 `project_id` 同时承担多个概念职责，因为它也是唯一的 PC Owner 范围。目标模型必须拆分这些语义：

- **Owner Product：** 该 PC 对象/修订/提案/版本所归属的 Product 规范含义。
- **来源 Project：** 产生某项观察、来源或证据的 Project、repository 或执行环境。
- **实现 Project：** 其 ProjC 记录证明某项 Product 能力/模块已实现的 Project。

建议的设计方向（尚未批准的物理 Schema）：

- Product 所有的 PC 根记录携带 `product_id`。
- 在来源信息属于特定 Project 时，Evidence/source 行可以额外携带 nullable 的 `origin_project_id`。
- PC↔ProjC 关系保留显式外部 Project/ProjC 标识符和修订锚点。
- Project 与 Product 建立关联，不足以证明应填充 `origin_project_id`，也不足以将该 Project 的所有历史 PC 对象分配给该 Product。
- 如果一个旧来源对象曾被多个 Product 共享，应创建经人工审查的共享内容处置记录；不得自动复制。

## 6. 对迁移敏感的类型与语义差异

### 6.1 对象分类

PC-01B §3.3 定义了 14 个规范语义对象类型：`product_profile`、`product_vision`、`business_domain`、`business_capability`、`feature_module`、`feature`、`actor`、`scenario`、`business_process`、`page`、`interaction`、`domain_object`、`business_rule`、`product_decision`。

有日期的 2026-11-15 清单中 18 条记录，可由 KP-1 验收记录解释：14 个规范类型，加上四个保留的 `layer='snapshot'` 类型（`repository`、`tech_stack`、`delivery_activity`、`module`）。后四者用于支持 repository 分析快照，不属于 Product 语义。必须将它们分类为 Project/ProjC 所有，或从 Product 范围 PC 注册表中退役；不能仅因它们出现在当前字典中就复制到 Product PC。

### 6.2 关系分类

PC-01B 的 17 个 PC 权威关系类型和 3 个 KB 权威关系类型，解释了有日期清单中的 20 条记录。Migration 0007 引入 `owner_domain`，明确该权威区分（`pc` 或 `kb`）。Product 范围 PC 目标只能保留 PC 权威关系；KB 权威关系仍由 KB 所有，ProjC 实现关系仍由 ProjC 所有。不能仅因为关系两端都能表示为 UUID 就迁移该关系。

## 7. 已知来源/文档差异及后续处理

| ID | 发现 | 影响 | 必需处置 |
|---|---|---|---|
| SCHEMA-01 | PC-01B 概述称表数量为“15 → 17”，§14.2 称新增 17 张表，但具名清单和有日期审计列出 18 张 PC 表 | 可能低估物理表数量和 migration 完整性 | 对完整 migration 链中的所有 PC CREATE/ALTER/VIEW 语句进行对账，并更新规范清单 |
| SCHEMA-03 | 当前 `project_id` 表示 PC 所有权，但部分 evidence/relationship 事实天然来源于 Project | 盲目替换会丢失溯源信息或造成错误 Product 归属 | 在逻辑和物理模型中拆分 Owner Product 与来源/实现 Project |
| SCHEMA-04 | 2026-11-09 的 `0001_baseline.sql` 是 squash 后的最终快照，之后从 0002 开始新的 squash 后 migration 链 | 只读取旧 migration 编号，或将基线视为整个当前 Schema，可能漏掉 squash 后变更 | 将有效 Schema 重建为基线加所有 squash 后 migrations，并与 PC-01B 和有日期的目录材料比较 |
| SCHEMA-05 | Product–Project 链接是多对多的，并且可以撤销/重新关联 | 当前链接不能证明创建 PC 记录时的历史所有权 | 每次分配都要求带时间信息的链接证据和语义 Owner 审查 |
| SCHEMA-06 | 固定来源基线中尚未实现 PCGIT：`pc.document_revision.content` 由 PostgreSQL 掌握权威，`git_commit_sha` 始终为 NULL | 迁移不能假设存在 Git commit 溯源，或使用不存在的 PC Git 历史作为事实来源 | 保留数据库内容/hash 作为来源证据；除非单独授权的盘点中发现实际填充的锚点，否则将 Git 溯源标记为 unavailable |
| SCHEMA-07 | 物理基线/目录中的 `pc.evidence.object_revision_id` 为 NOT NULL，而 PC-01B 逻辑 DDL 为 object-revision XOR relationship-revision 主体将其声明为 nullable | 尽管逻辑/服务契约如此，物理 Schema 无法插入仅关联 relationship revision 的 Evidence | 确定 relationship Evidence 是否为必需能力；在冻结迁移设计前对齐目标 DDL、服务校验和测试 |

### 7.1 PC 正文权威与 PCGIT 状态

2026-11-15 存储权威审计和 KP-1 验收记录明确指出，`pc.document_revision.content` 是当前 PC 正文权威；`git_commit_sha` 仍为 NULL，PCGIT 写入路径尚未接通。`pc.write_operation` Schema 包含面向 commit 的命令/状态字段，但审计过的实现将其用于发布幂等性，并不会进入 `git_committed`。因此：

- 旧 PC Markdown 的事实来源是 PostgreSQL content 及其记录的 `content_hash`，而不是 PC Git 仓库。
- 迁移备份要求必须包含精确的 PostgreSQL PC 正文/修订状态。不得要求或假设 PC Git 仓库是来源材料。
- 只有存在具体且已填充的 source/evidence 引用时，才可保留来源 Git SHA；否则应将溯源字段记录为 unavailable，不得编造。
- Product 范围 PC 未来可以通过独立设计/实施决策引入 Git 权威；不得将其追溯写入导入的历史记录。

## 8. 建议的后续设计步骤（不访问运行时）

1. 根据固定 AI-PM 来源建立逐 migration 的 PC DDL 账本：涵盖每一条 CREATE TABLE、ALTER TABLE、index、FK、CHECK、trigger、function、view 和 seed insert。
2. 将最终静态 migration 模型与 PC-01B V1.2 及有日期的目录清单比较，记录每一项差异。
3. 从 migrations 和代码常量中枚举全部对象及关系类型 key，再分类为 Product / ProjC / KB / deprecated / manual。
4. 为所有 PC FK 和 trigger 建立依赖图，识别所有必须改为 Product 范围的 Owner-key 复合约束。
5. 将表/列级查询引用和 API/DTO 边界纳入来源消费者清单。
6. 只有步骤 1–5 完成后，才能设计来源到目标映射和溯源账本。
7. 将只读运行时盘点请求作为独立材料准备，但未经单独 Owner 授权不得执行。

## 9. 明确不授权事项

本审计不授权：

- 连接任何数据库或执行只读 SQL；
- 导出或复制运行时数据；
- Schema DDL/DML、migration、回填、修复或数据删除；
- 双写、兼容部署、消费者切换或发布；
- 修改 AI-PM 源码、Git 历史或生产 PC/KB/ProjC 数据；
- 发布 Product 或批准导入的 cognition。

PC-PROD-13 option B 仅重新开放设计工作。PC-01A §6.7 在 Owner 作出单独决策前继续有效。
