# PC-PROD 消费者影响清单 V1

- 状态：**静态源码消费者清单 — 仅作为设计输入**
- 版本：V1.0-draft
- 编制日期：2026-12-08
- AI-PM 来源基线：`1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 上级文档：[PC-PROD 静态 Schema 清单 V1](PC-生产-静态-模式-清单-V1.md)
- 相关文档：[PC-PROD 数据表迁移映射 V1](PC-生产-数据表-迁移-映射-V1.md)
- 治理文档：[Product 范围限定 PC 治理与审批 V1](../../设计/PC-生产-治理-与-审批-V1.md)

> **授权边界：** 本文基于固定来源进行静态搜索和定向源码审查。未查询数据库。本文不授权运行时盘点、数据导出、DDL/DML、代码变更、migration、双写、部署、发布或切换。该清单覆盖面较广，但在物理迁移获批前，必须在实施提交上刷新，并由每个 Owner 模块审查。

## 1. 执行摘要

Product 范围变更影响的不只是 PC 写入服务。针对全部 18 个 PC 表名和 Project 范围谓词进行静态搜索，识别出 **50 条源码/测试/脚本路径**：22 个生产模块/示例、两个跨领域契约文件和 26 个测试/脚本。对生产路径进行定向审查后，确认以下高影响发现。

### 1.1 Product Cognition 和 Project Cognition 共用存在歧义的物理目标映射

在 `crates/pm-application/src/reference_targets.rs` 中：

- `TargetDomain::ProjectCognition` 将 `cognition_item` 映射到 `ai.cognition_item`，但将其他目标类型映射到 `pc.cognition_object`。
- `TargetDomain::ProductCognition` 也映射到 `pc.cognition_object`。

因此，四元组目标解析器目前允许同一张物理 PC 表同时代表 Product Cognition 和部分 Project Cognition。这是必须在 Product 范围目标模型中消除的语义冲突。Product PC 引用只能解析到 Product 所有的 PC 对象；Project Cognition 引用必须解析到 ProjC 所有对象，或明确保留的旧目标。不能只通过修改 `project_id` 谓词来解决。

### 1.2 在多对多模型中，绑定 Project 的 AI 上下文无法安全选择 Product

以下服务在加载 Product Cognition 时只接收 `project_id`：

- `crates/pm-ai/src/capability_projection.rs`
- `crates/pm-ai/src/discovery_context.rs`
- `crates/pm-ai/src/discovery_writeback.rs`
- `crates/pm-application/src/retrieval/channels.rs`
- `crates/pm-application/src/retrieval/traversal.rs`
- `crates/pm-infrastructure/src/repo_kb_pc_query.rs`

一个 Project 可能关联多个 Product。这些服务必须接收显式 Product 上下文，或按照单独批准的选择规则解析出唯一 Product。它们绝不能选择第一个/当前观察到的唯一关联、向所有关联 Product 扇出，或泄漏同级 Product 的 PC 数据。

### 1.3 身份合成仍然是 Project 范围

`crates/pm-application/src/identity.rs` 通过 `project_id` 合成 Product Profile 和 Product Vision，在该 Project 下读取 PC evidence/revisions/documents，并使用带 Project 范围幂等 key 的 `pc.write_operation`。

PC 改为 Product 范围后，身份合成必须绑定显式的 `product_id`。同时必须保留下列区分：

- Product 语义身份/愿景（PC，归 Product 所有）；
- Repository 和技术事实（ProjC，归 Project 所有）；
- 产生证据的 Project/repository（来源溯源）。

不得将现有按 Project 的单例行为静默复制到该 Project 关联的每个 Product。

### 1.4 Repository 分析管线现由 ProjC 所有，但仍会注册 PC source

`crates/pm-infrastructure/src/kb_pc_analysis.rs` 和 `kb_pc_handlers.rs` 表明，repository 快照分析现在通过 ProjC 写入 repository/tech-stack/repository-module 对象和 proposals。该管线仍会为独立的身份合成通道注册一条 `pc.source` 记录。

不能仅因为 handler 历史名称为 `PcAnalyzeRequestedHandler`，或因为它注册了 `pc.source`，就将整条管线重新归类为 Product PC。Repository 事实必须继续归 ProjC/Project 所有；只有当身份合成主题确实具有 Product 语义，且已选定 Product 时，才将 PC source 注册映射到明确的 Product。

### 1.5 Project 可见性不等于 Product 可见性

`crates/pm-application/src/visualization/resolver.rs` 当前将 PC 对象解析到 `project_id`，并通过 `core.project_member` 过滤可见性。

一个 Product 所有的 cognition 对象可能同时与多个 Project 相关，而 Product Member 不一定是每个关联 Project 的成员。目标读取/可视化策略必须对 Product PC 使用 Product 可见性，对 ProjC 使用 Project 可见性。Project 关联不能自动授予 Product 访问权；Product 成员身份也不能自动授予 Project 访问权。

### 1.6 索引、检索和 outbox 需要显式 Product 范围

- `crates/pm-application/src/kb_service/indexer.rs` 按 Project 更新 PC document-revision search vector。
- Retrieval channels 和 traversal 按 Project 过滤 PC 行。
- `repo_kb_pc_query.rs` 在 Project 范围下连接 evidence、revisions、objects、documents 和 versions。
- PC 发布通过现有 outbox/event 契约发出 `pc.cognition.version_published`。当前应用 outbox envelope 以 Project 为中心，事件契约未声明 Product Owner 字段。

Product 迁移必须定义 Product 范围的索引/检索，以及能够标识 Product 所有权、并在适用时保留可选 Project 来源信息的事件 envelope。不得让 Product 事件看起来属于任意一个关联 Project。

## 2. 生产源码影响矩阵

| 源码模块 | 当前 Project 耦合/PC 用途 | Product 范围所需处置 |
|---|---|---|
| `crates/pm-application/src/pc/object.rs` | Object upsert、revision、document 和 singleton 查找使用 `tenant_id + project_id` | Owner 上下文改为 `tenant_id + product_id`；singleton/object-key 唯一性提升到 Product 范围；单独保留来源 Project |
| `crates/pm-application/src/pc/relationship.rs` | PC 端点解析和关系身份按 Project 过滤；外部 ProjC 端点检查使用 Project 上下文 | 区分 Product 本地 PC 端点与带类型的 ProjC 外部端点；在其所属 Project 中校验 ProjC 端点 |
| `crates/pm-application/src/pc/evidence.rs` | Source 注册和 Evidence 在 Project 下关联 PC 修订；外部目标探测可能需要 Project | Product 所有的 source/evidence 根记录，可选携带来源 Project 和精确外部来源溯源 |
| `crates/pm-application/src/pc/proposal.rs` | Proposal、成员集合、当前版本和授权均为 Project 范围 | Product proposal/version CAS；Product Member 授权；不得继承 Project Lead/Approver 权限 |
| `crates/pm-application/src/pc/publish.rs` | 发布、版本编号、write-operation 幂等性和 outbox 事件均为 Project 范围 | Product 全局版本序列和幂等命名空间；Product Member 人类门禁；事件以 Product 为地址 |
| `crates/pm-application/src/pc/mod.rs` | `ensure_formal_authorized(project_id)` 委托给 Project Lead / `core.approver_grant` | 替换为 Product 范围的人类 + active Product Member 门禁；增加 Product 生命周期门禁 |
| `crates/pm-application/src/identity.rs` | Product Profile/Vision 合成、Evidence 查询和 write-operation 账本使用 Project | 要求显式绑定 Product；不得自动将 Project 身份复制到所有关联 Product |
| `crates/pm-application/src/analysis_report.rs` | 分析报告归 Project/repository 所有；通过 Project 查找 `pc.source` 以连接身份合成 | 报告仍归 Project 所有；source 查找必须包含显式 Product 映射，并保留报告 Project 作为来源 |
| `crates/pm-application/src/reference_targets.rs` | ProjectCognition 和 ProductCognition 都可能解析到 `pc.cognition_object` | 拆分目标注册表；ProjC 必须解析到 ProjC 表，PC 只解析到 Product 所有的 PC |
| `crates/pm-application/src/retrieval/channels.rs` | PC 结构化/全文通道使用 Project 过滤；KB 通道也使用 Project | PC Product 过滤与 KB 当前所有权契约分离；要求显式选择 Product |
| `crates/pm-application/src/retrieval/traversal.rs` | PC 关系图和端点检查要求同 Project | Product 图只遍历同 Product PC 边；外部 ProjC 跳转仍需 Project 限定并单独授权 |
| `crates/pm-application/src/kb_service/indexer.rs` | PC `search_tsv` 更新/重建谓词使用 Project | 按 Product 重建/更新 PC 搜索索引；KB 索引器仍保持独立所有权 |
| `crates/pm-infrastructure/src/repo_kb_pc_query.rs` | 跨领域查询按 Project 读取 proposals、evidence、revisions 和当前 cognition | 按显式 Product ID 查询 Product PC，并通过显式实现/证据关系连接 ProjC 事实 |
| `crates/pm-infrastructure/src/kb_pc_analysis.rs` | Repository 分析生成 ProjC 对象；同时为身份合成注册 PC source | Repository 事实留在 ProjC；只有 PC 身份来源分支需要显式选择 Product |
| `crates/pm-infrastructure/src/kb_pc_handlers.rs` | Handler 编排从 Project intake 开始并调用 ProjC 分析 | 保留 Project intake/ProjC 路径；存在多 Product 关联时，不得从 intake Project 推断 Product |
| `crates/pm-ai/src/capability_projection.rs` | AI capability 上下文按 Project 读取 PC object/revision 摘要 | 解析已选 Product 上下文；当前 Project 的 ProjC 事实单独投影 |
| `crates/pm-ai/src/discovery_context.rs` | Product Cognition 上下文按 Project 加载；source/document 查找使用 Project | 增加显式 Product 上下文，并区分 Project/ProjC 事实 |
| `crates/pm-ai/src/discovery_writeback.rs` | Discovery writeback 携带 Project ID，并写入/读取 PC object 上下文 | Product 目标写回必须要求显式选择 Product；不得隐式选择第一个关联 Product |
| `crates/pm-application/src/visualization/resolver.rs` | PC object 查找返回 `project_id`；可见性按 Project Member 过滤 | PC 可见性必须使用 Product membership；ProjC 可见性仍使用 Project membership |
| `crates/pm-application/src/outbox.rs` | PC version-published event 使用以 Project 为中心的 outbox envelope | 在事件契约/envelope 中增加 Product aggregate identity；适用时将来源 Project 保留为可选元数据 |
| `apps/pm-api/src/knowledge_services.rs` | KB 服务端点要求 Project 上下文；跨领域引用会创建 ProductCognition DomainRefs | 适当情况下 KB API 仍按 Project 范围；不得假定 Project 可见性已覆盖 PC DomainRef 授权 |
| `crates/pm-application/examples/retrieval_eval.rs` | 检索评估 harness 使用 PC/Project 上下文和索引 cognition fixture | 更新评估数据集和预期范围，区分 Product PC 与 Project ProjC |

## 3. 测试、脚本和 fixture 影响

以下 26 条路径由 PC 表引用和/或 Project 范围 PC 谓词的静态代码搜索得出。实施规划时，必须将每项归类为目标回归、兼容性、迁移或无关领域测试。

| 路径 | 测试/用途 |
|---|---|
| `apps/pm-api/tests/analysis_reports.rs` | 分析报告生命周期和 PC source 链接 |
| `apps/pm-api/tests/pc_proposals.rs` | PC proposal API 和人类门禁 |
| `apps/pm-api/tests/v2_tenant_isolation.rs` | Tenant 隔离和跨范围引用 guard |
| `crates/pm-ai/src/discovery_orchestrator/tests/dke.rs` | Discovery 上下文/写回集成 |
| `crates/pm-application/tests/analysis_ledger_idempotency.rs` | 分析幂等性和写入账本 |
| `crates/pm-application/tests/batch5_gates_and_draft.rs` | Draft/审批门禁行为 |
| `crates/pm-application/tests/gap38b_foreign_keys.rs` | 复合 FK 隔离 |
| `crates/pm-application/tests/identity_synthesis.rs` | Product Profile/Vision 身份合成 |
| `crates/pm-application/tests/pc_model.rs` | PC Schema/模型约束 |
| `crates/pm-application/tests/pc_proposal.rs` | Proposal/approval/publication 生命周期 |
| `crates/pm-application/tests/projc_mirror_guards.rs` | PC↔ProjC 权威边界 |
| `crates/pm-application/tests/projc_model.rs` | Project Cognition/ProjC 模型 |
| `crates/pm-application/tests/q10_classify_matrix.rs` | 范围/分类矩阵 |
| `crates/pm-application/tests/q10_r3_snapshot_check.rs` | 快照完整性 |
| `crates/pm-application/tests/q10_race_closure.rs` | 并发和端点闭包 |
| `crates/pm-application/tests/retrieval_index.rs` | PC/KB 索引 |
| `crates/pm-application/tests/retrieval_negative_matrix.rs` | 检索隔离/负向用例 |
| `crates/pm-application/tests/retrieval_service.rs` | 检索通道 |
| `crates/pm-application/tests/retrieval_traversal.rs` | 关系遍历和端点范围 |
| `crates/pm-application/tests/viz_artifact_service.rs` | 可视化和目标可见性 |
| `crates/pm-infrastructure/tests/intake_flows.rs` | Intake 和分析编排 |
| `crates/pm-infrastructure/tests/kb_pc_repo_flows.rs` | KB/PC/Repo 跨领域流程 |
| `crates/pm-infrastructure/tests/migration_0064.rs` | PC 正式模型 DDL 断言 |
| `crates/pm-infrastructure/tests/projc_derive_switch.rs` | ProjC 派生和权威划分 |
| `scripts/checkpoint1-e2e.sh` | 端到端验收流程 |
| `scripts/reconciliation/write_operation_consistency.sql` | Write-operation 一致性对账 |

额外跨领域契约文件（计入 50 条路径）：

- `crates/kb-pc-contracts/src/domain_ref.rs`
- `crates/kb-pc-contracts/src/events.rs`

测试/脚本列表是搜索结果，并不保证测试覆盖完整。完整测试清单还必须包含模块本地单元测试、fixtures 和 CI workflows。

## 4. 消费者揭示的其他所有权与范围决策

| ID | 问题 | 建议 | 状态 |
|---|---|---|---|
| CON-01 | ProductCognition 和 ProjectCognition 共用 `pc.cognition_object` 目标解析 | 拆分领域目标注册表，停止将 PC 物理表用作 ProjC 目标 | 阻塞设计 |
| CON-02 | Project 绑定的 AI session 可能关联零个、一个或多个 Product | 绑定显式 Product 上下文；若为零个或多个，要求显式选择，不得猜测 | 阻塞设计 |
| CON-03 | Product PC 可见性与 Project 可见性 | Product PC 读取要求 Product membership；ProjC 读取要求 Project membership；权限不得隐式转移 | 阻塞治理/读取策略 |
| CON-04 | 身份合成使用 Project 上下文写入 Product Profile/Vision | 将合成目标迁移到 Product；保留来源 Project/repository 证据 | 阻塞设计 |
| CON-05 | Repository 分析管线当前生成 ProjC，并注册 PC identity-source | 保留两个独立分支；只有 PC 分支获得选定的 Product Owner | 必需边界 |
| CON-06 | PC version-published outbox event 以 Project 为中心 | 事件 aggregate 改为 Product 地址；仅在相关时包含来源 Project | 阻塞事件契约 |
| CON-07 | 四元组 DomainRef 本身没有 Product Owner | 保持引用简洁，但从目标记录解析 Product 所有权/授权；测试跨 Product 拒绝 | 必需安全契约 |
| CON-08 | PCGIT 未接通，文档正文由 PostgreSQL 掌握权威 | 保留来源 content/hash；Product Git 权威属于单独的未来决策 | 现有限制 |
| CON-09 | PC source/evidence 行在一个 Project 范围中混合 Product subject 和 Project origin | 在目标模型中拆分规范 Owner Product 与 source/origin Project | 必需物理模型 |
| CON-10 | Analysis report 和 Tasks 仍归 Project 所有 | 保持其身份和生命周期为 Project 范围；只有其 Product PC 引用改为显式 Product 引用 | 必需领域边界 |

## 5. 建议的目标请求/上下文契约

每个 Product PC command 或 query 都应接收：

- 从认证上下文取得的 `tenant_id`；
- 从绑定 Product 上下文取得的显式 `product_id`；
- 仅当操作由 Project/repository 工作流发起时才提供可选的 `origin_project_id`；
- 目标 Product 的 membership/visibility 授权；
- 精确的 Product 生命周期状态门禁。

只有当调用方或工作流显式选择了一个 Product 时，Project 绑定请求才可以解析 Product 上下文。如果一个 Project 关联多个 Product，系统不得静默选择或扇出。如果 Project 没有关联 Product，则该 Project 上下文不可执行 Product PC 操作，但 ProjC 和其他 Project 领域仍可正常工作。

Command context 必须将 Product 和 Project 保留为不同标识符。如果共享请求结构还服务于 KB、ProjC、Analysis、Requirement、Task 或 Run，不得将其中的 `project_id` 简单重命名为 `product_id`。

## 6. 就绪情况与后续步骤

静态消费者覆盖现已足以定义主要迁移/切换工作流，但**尚未构成穷尽的实施清单**。

批准物理 DDL 或实施前：

1. 由各 Owner 团队审查 22 个生产模块，并固定新的源码提交。
2. 解决 CON-01 和 CON-02（领域目标拆分及显式 Product 上下文）。
3. 批准 Product PC 可见性和授权策略（PC-PROD-14）。
4. 定义以 Product 为地址的 outbox/event envelope 和版本策略。
5. 定义 Product source/evidence 来源模型。
6. 根据新的 Product 上下文，盘点所有 API routes、MCP tools、外部消费者和前端引用。
7. 将所列测试转化为明确的 Product-vs-Project 隔离用例，包括一个 Project 关联多个 Product 的情况。
8. 只有完成以上步骤后，才能最终确定物理 DDL、只读运行时盘点请求和单独的迁移执行任务书。

本文不授权任何实施、运行时数据库盘点或迁移。
