# Idevance 产品认知架构 V1

- 状态：**架构方向部分获批——详细模型和治理仍在完善中**
- 版本：V1.0-draft
- 范围：Idevance 全域的 Product / Product Cognition (PC) / Project Cognition (ProjC) / Knowledge Base (KB) 边界
- 文档权威来源：`Idevance/dev-ai-om`
- 实现权威来源：`Idevance/ai-pm`
- 来源基线：AI-PM `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 编制日期：2026-12-08

> 本文档记录已核实的当前实现事实和已批准的 PC/Product 范围边界，同时保留仍需完成设计闭环的提议细节。批准 PC-PROD-01 并不代表批准模式变更、迁移、API 变更、权限策略或实施任务。

## 1. 执行摘要

Idevance 被建模为一个 Product，包含五个受管理的 Projects：

1. AI-PM
2. SEM
3. Artifact
4. Runner（一个 Project，包含 Windows 和 Linux Runner 仓库）
5. LMMS

当前 AI-PM 实现已经具有一等 Product 聚合对象以及 Product–Project 关联。不得再创建第二套 Product 身份模型。

架构缺口在其他方面：

- `core.product` 表示 Product 身份、Team 所有权、成员资格和生命周期。
- `core.product_project_link` 将一个 Product 与一个或多个 Projects 关联起来。
- PC 包含 Product Profile、Product Vision、Business Domain、Business Capability 和 Feature Module 等产品语义对象类型，但当前 PC 持久化模型仍然是 Project 范围：其对象、修订、文档、版本和提案都要求 `project_id`，且不携带 `product_id`。
- ProjC 正确地保持 Project 范围，并表示仓库/技术事实。
- 因此，当前 PC 还无法在不产生重复或依赖人为指定的锚点 Project 的情况下，表示由多个 Projects 共享的一份规范 Product Cognition。

**建议：** 保留 `core.product` 作为 Product 身份；将 PC 的语义权威范围调整为 Product；保持 ProjC 为 Project/仓库范围；通过明确且带有证据的关系连接二者。这是目标设计建议，并非对当前实现状态的声明。

## 2. 已核实的当前实现

### 2.1 Product 身份与 Product–Project 关联

AI-PM 已实现：

- `core.product`：Product 身份，包含 `tenant_id`、`team_id`、名称和描述（迁移 `0038_org_model_phase1.sql`）。
- `core.product_member`：Product Owner/Member 成员关系（迁移 `0040_product_membership.sql`）。
- `core.product_project_link`：Product–Project 关联，具有 Tenant 一致性约束，并保证一个 Product/Project 对只有一条有效关联（迁移 `0038_org_model_phase1.sql`）。
- 链接撤销采用历史记录/软删除方式：使用 `withdrawn_by` 和 `withdrawn_at`；已撤销的关联对可以通过新行再次建立链接（迁移 `0047_product_link_withdraw.sql`）。
- 除内部 ID 外，Product 还有稳定的业务键（迁移 `0049_product_key.sql`）。
- 应用服务在 `crates/pm-application/src/product.rs` 中提供 Product 创建、成员管理和 Product–Project 链接操作。

这足以作为一个 Idevance Product 及其五个 Projects 的身份/关联基础。这些表的存在并不能证明实时数据库中已经创建了相应 Product 行；本次未检查运行时数据。

### 2.2 当前 PC 是 Project 范围

当前 PC 类型注册表包含 Product Profile、Product Vision、Business Domain、Business Capability、Feature Module、Feature、Actor、Scenario、Business Process、Page、Interaction、Domain Object、Business Rule 和 Product Decision。

但是，当前模式是 Project 范围：

- `pc.cognition_object.project_id` 为必填。
- `pc.cognition_revision.project_id` 为必填。
- `pc.cognition_version.project_id` 为必填。
- PC 文档、提案、关系、证据和写操作记录也使用 Project 范围。
- 对象身份和单例约束均以 Project 为键；因此 Product Profile 和 Product Vision 当前被建模为每个 Project 一个单例，而不是整个 Product 只有一个单例。
- `crates/pm-application/src/pc/object.rs` 通过 `core.project` 解析 Tenant，并使用 `project_id` 对对象执行 upsert。

PC-01B V1.2 设计明确描述了 Project 级复合键和 Project 范围隔离。它是当前 PC 设计基线，但早于组织模型中引入的 Product 聚合，也没有将 `product_id` 集成到 PC 持久化中。

### 2.3 ProjC 是 Project 范围

ProjC 拥有自己的模式和独立权威性。其核心对象类型包括：

- `repository`
- `tech_stack`
- `repository_module`

ProjC 对象和关系要求提供 `project_id`。ProjC 正式关系迁移定义了一种 `implements` 关系：从 ProjC 的 `repository_module` 指向外部 PC 的 `feature_module`；该关系的确认权仍属于 ProjC（`owner_domain='project_cognition'`）。

这是正确的概念分离：

- PC Feature Module：产品语义上的模块/能力结构。
- ProjC Repository Module：特定仓库中的技术模块/组件。

不得将二者合并或重命名为同一种对象类型。

### 2.4 KB 仍是独立知识领域

KB 拥有由来源支撑的知识文档、修订、记忆和检索证据。它不拥有 Product 身份、Project 身份或 Product 能力语义。

当前 KB 设计记录了一项已知实现缺口：Document 和 Memory 仍要求单一的 `project_id`，尽管预期所有权模型包含 Team 级共享资产。该问题与 Product Cognition 范围决策有关联，但属于独立问题。

### 2.5 来源引用

以下所有来源链接均固定到本文档记录的 AI-PM 来源基线：

- [Product / Team / Product–Project 模型 — 迁移 0038](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0038_org_model_phase1.sql)
- [Product 成员资格 — 迁移 0040](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0040_product_membership.sql)
- [Product–Project 链接撤销 — 迁移 0047](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0047_product_link_withdraw.sql)
- [Product 稳定键 — 迁移 0049](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0049_product_key.sql)
- [PC 模式和对象分类 — 基线迁移](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [PC 对象 upsert 服务](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/object.rs)
- [Product 应用服务](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/product.rs)
- [ProjC 领域服务](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/mod.rs)
- [ProjC 引导模式 — 迁移 0025](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0025_projc_domain_bootstrap.sql)
- [ProjC 正式关系 — 迁移 0026](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0026_projc_formal_chain.sql)
- [PC-01B V1.2 概览与决策](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3/result/架构/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md)
- [PC-01B V1.2 核心表](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3/result/架构/product-cognition/pc-01b/pc-01b-02-core-tables-object-relationship-v1.1.md)

## 3. 目标领域边界

| 概念 | 所属领域 | 范围 | 职责 |
|---|---|---|---|
| Product 身份 | Core Product (`core.product`) | Team / Tenant | 稳定的 Product 身份、键、成员资格和生命周期 |
| Product–Project 成员关系 | Core Product link | Product ↔ Project | 哪些 Projects 属于某个 Product 或为其作出贡献 |
| Product Cognition | PC | Product | Product 档案、愿景、领域、能力、功能模块、参与者、场景、流程、规则和决策 |
| Project Cognition | ProjC | Project | 仓库身份、技术栈、仓库模块和技术证据 |
| 知识资产 | KB | 根据 KB 所有权策略关联 Team/Project | 可复用文档、记忆、修订和检索证据 |
| Project 执行管理 | Project / Goal / Requirement / Task / WorkPackage / Milestone / Run / Delivery | Project 或其自身聚合范围 | Project 规划、执行、交付和验收 |

Product 身份与 Product Cognition 相关，但并不是同一个聚合对象。`core.product` 不得变成自由格式的能力文档，PC 也不得变成第二张 Product 身份表。

## 4. 推荐的目标关系模型

### 4.1 Product 与 Projects

- 一个 Product 可以关联多个 Projects。
- 当一个仓库/项目确实为多个产品作出贡献时，一个 Project 可以关联多个 Products；有效关联必须明确且可审计。
- Product–Project 链接只记录关联关系，不证明该 Project 实现了任何特定 Product 能力。
- Idevance Product 计划关联 §1 列出的五个 Projects。Runner 仍是一个包含两个平台仓库的 Project。

### 4.2 Product 能力与实现

推荐的语义链如下：

```text
Product (core.product)
  └── Product Cognition (PC, product-scoped)
        ├── Product Vision
        ├── Business Domains
        ├── Business Capabilities
        ├── Product Feature Modules
        └── Product Features / Rules / Decisions
                  ▲
                  │ ProjC implements 关系及其证据
                  │
Project (core.project)
  └── ProjC (project-scoped)
        └── Repository
              └── Repository Modules
```

- Product Capability 属于 PC，而不是 ProjC。
- Repository Module 属于 ProjC，而不是 PC。
- Product Feature Module 是产品语义结构；Repository Module 是代码结构。
- 一个 Product Capability 可以由多个 Product Feature Modules 和多个 Projects 实现。
- 一个 Project 可以为多个 Product Capabilities 作出贡献。
- 每条实现链接都必须标明精确的 ProjC repository module、PC 目标对象、来源修订/证据以及关系修订。
- 现有 ProjC `implements` 关系是一个有用的起点，但其目标必须解析为 Product 范围的 PC 对象，而不是重复的 Project 范围 PC 对象。

### 4.3 KB 作为证据与知识服务

KB 可以向 PC/ProjC 提供文档、记忆和证据。它不决定某项能力是否存在、某个仓库是否实现了该能力，也不决定某项 Product 决策是否获批。KB 确认/发布仍由 KB 生命周期治理；PC 审批/发布仍由 PC 治理。

## 5. 推荐架构方向

**R1 — 复用现有 Product 聚合。** 不要在 PC 中增加另一套 Product 身份或 Product Registry。

**R2 — 将 Product 语义 PC 权威范围调整为 Product。** Product Profile/Vision 以及所有 Product 能力对象都应具有一个规范 Product 身份。目标 PC 身份、修订、关系、提案和已发布版本模型必须以 `product_id`（加 `tenant_id`）为范围，而不是在每个关联 Project 中复制一份。

**R3 — 保持 ProjC 为 Project 范围。** ProjC 继续表示特定 Project 及其仓库的技术事实。不得向 ProjC 添加 Product 语义。

**R4 — 使用明确的跨领域关系。** PC 描述预期的 Product 语义；ProjC 描述观察到的技术实现。二者之间的关系必须保留端点身份、修订、来源证据、确认权和生命周期。

**R5 — 不得将锚点 Project 作为变通方案。** 仅用于承载 Product 级 PC 的虚拟或指定 Project，会混淆 Product 与 Project 身份、扭曲 Project 报告，并造成误导性的 Project Goal/Repository 关系。

**R6 — 将所有权与协作访问分开。** PC 仍归 Product 所有，ProjC 仍归 Project 所有，但普通人类读取/协作访问遵循所属 Team。Product Member 和 Project Member 行不是日常 ACL。跨领域引用不会转移语义所有权或实现确认权。

## 6. 需要完成设计闭环的治理影响

当前 PC 设计使用 Project 范围授权（Project Lead / 获授权审批者）。Product 范围的 PC 不能简单地原样保留该规则。

目标授权模型遵循 Team 范围协作基线：

- 所属 Team 中的任何有效人类 Team Member，无需单独授予 Product/Project 成员资格，即可读取并协作 Product PC 和 ProjC。
- 任何有效人类 Team Member 都可以批准/拒绝并发布普通 Product PC 变更；一次确认即足够，允许作者本人确认。
- AI/服务主体可以准备草稿/提案，但不能执行人类确认或发布。
- Team Owner 保留 Team 管理和受保护操作权限；Product Owner 保留 Product 生命周期职责。二者都不构成一般知识访问边界。
- Product/Project 成员行保留为责任归属、分派和生命周期元数据，而不是普通读取 ACL。
- 人类 Team 范围可见性不会扩大 Agent/Runner 的执行范围；其执行范围仍绑定明确的 Project 分配。

**治理决策更新（2026-12-08）：** 早期 PC-PROD-14A–14C“仅 Product Member 可审批”规则已被 Team 范围基线取代。Product 所属 Team 中的任何有效人类成员都可以批准/拒绝并发布普通 Product PC；一次人类确认即足够，允许作者本人确认。Project Lead / Project Approver 和 Product Member 身份不再构成额外权限门槛。AI/服务主体仍不得执行正式确认和发布。Product 生命周期约束仍然适用。本记录仅确立目标策略；未授权任何实现。参见 [Product 范围 PC 治理与审批 V1](PC-生产-治理-与-审批-V1.md)、[PC-PROD 上下文与引用契约 V1](PC-生产-上下文-与-REFERENCE-契约-V1.md) 和 [PC-PROD 消费者影响清单 V1](../audit/PC-生产-消费者-影响-清单-V1.md)。

## 7. 已考虑的备选方案

| 方案 | 描述 | 评估 |
|---|---|---|
| A. Product 范围 PC | 使用 `core.product` 作为身份；PC 对象/修订/版本以 Product 为范围；ProjC 保持 Project 范围 | **推荐** — 符合 Product Cognition 语义，并支持跨 Project 的能力实现 |
| B. 保持 PC 为 Project 范围 | 每个关联 Project 都拥有自己的 Product Profile/Vision/Capability 副本 | 不推荐 — 重复 Product 事实，造成漂移，并使 Product 级决策变得含糊 |
| C. 虚拟锚点 Project | 将所有 Product PC 对象存储在一个指定 Project 下，让其他 Projects 引用它 | 不推荐 — 混淆 Product 与 Project 身份，产生误导性的项目级语义 |
| D. 仅使用 Markdown 管理 Product Cognition | 将 Product 级认知保留在 Git 文档中，同时保留 Project 范围的 PC 数据库对象 | 仅可作为临时文档桥接 — 除非明确设计为过渡契约，否则会产生两套不同的权威/检索路径 |

## 8. 待决事项

| ID | 决策 | 建议 | 状态 |
|---|---|---|---|
| PC-PROD-01 | PC 的规范范围是否应为 Product 而不是 Project？ | 是；PC 采用 Product 范围（`product_id`），ProjC 采用 Project 范围（`project_id`），KB 保持独立 | **已批准 — Owner，2026-12-08** |
| PC-PROD-02 | 谁正式批准 Product Cognition 发布？ | Product 所属 Team 中的任何有效人类 Team Member；一次确认，作者可以自行确认 | **2026-12-08 Team 范围基线；取代 PC-PROD-14A–14C** |
| PC-PROD-03 | 一个 Project 能否为多个 Products 作出贡献？ | 保留当前多对多 Product–Project 关联；要求明确链接和证据 | **当前模式支持关联；产品策略待定** |
| PC-PROD-04 | Product Feature Module 是否应与 Repository Module 保持区分？ | 是；PC 和 ProjC 类型保持独立 | **建议** |
| PC-PROD-05 | Product 级 PC 应如何关联 Project Goal 和项目特定 Requirements？ | 使用带明确修订/证据的跨领域引用，不转移权威性 | **设计待定** |
| PC-PROD-06 | 共享 KB Documents 和 Memories 未来应采用什么所有权范围？ | 作为独立 KB 决策处理；不要通过修改 PC 范围来解决 | **不在本决策范围内** |

## 9. 非目标与安全边界

本提案不执行以下事项：

- 修改 `core.product`、`core.product_project_link` 或任何现有 Product 生命周期行为。
- 修改 PC/ProjC 迁移、API 路由、应用服务或授权检查。
- 创建或修改实时 Product/Project 行或 Product–Project 链接。
- 发布 PC cognition version 或 KB revision。
- 将 Project 范围的 PC 记录转换为 Product 范围记录。
- 更改 Task、WorkPackage、Milestone、Run、Delivery、Review 或 Acceptance 语义。
- 授权实施、迁移、创建 PR、合并、发布或部署。

任何实现都必须先有单独获批的设计、精确迁移计划、授权审查和 Owner 激活。

## 10. 后续工作

1. ~~Owner 确认或修改 PC-PROD-01。~~ **已完成：** Owner 于 2026-12-08 批准 Product 范围 PC（`product_id`）、Project 范围 ProjC（`project_id`）和独立 KB。
2. 使 PC-01B V1.2 与现有 Core Product 聚合保持一致，并定义 Product 范围 PC 身份/修订/版本模型。
3. 完成剩余 Product PC 治理细节：提案作者自行审批、非成员委派评审者以及精确 Product 生命周期门槛。
4. 完成 PC-PROD-15 上下文/引用策略：PC 操作明确指定 Product 上下文、Product/Project 访问彼此独立、不隐式扇出到多个 Products、project_cognition 仅由 ProjC 解析、事件明确携带 Product 地址，以及 Product–Project 链接仅表示关联。
5. 定义 PC↔ProjC 关系契约，以支持多个 Projects 实现同一 Product 能力。
6. 根据当前 Idevance 仓库刷新 `result/认知/产品-认知.md`、`result/认知/project-认知.md` 和受管理项目注册表。
7. 只有在上述决策完成后，才在 AI-PM 中准备实施任务以及迁移/API 变更。

## 11. Owner 决策日志

### PC-PROD-01 — PC 的规范所有权范围

- **决策：** Owner 于 2026-12-08 批准。
- **决策：** Product Cognition 的规范所有权范围为 `product_id`，引用现有的 `core.product` 聚合。
- **边界：** ProjC 继续以 `project_id` 为范围；KB 保持独立的知识/证据领域。
- **理由：** 跨多个关联 Projects 的 Product 语义必须具有一个规范身份。Project 是实现/执行上下文，而不是 Product 的身份。
- **审批范围限制：** 此决策仅批准领域所有权边界。不批准详细表设计、迁移策略、API 变更、授权策略、数据转换、发布或实施。

### PC-PROD-13 — 重新开启历史 PC 迁移设计

- **决策：** Owner 于 2026-12-08 选择方案 B：重新开启历史迁移问题，并在决定是否执行之前准备迁移计划。
- **范围：** 仅限设计/规划。这不会取代 PC-01A §6.7；在另行获得 Owner 明确批准之前，PC-01A §6.7 仍然有效。
- **提议策略：** 分阶段、保留来源信息地导入新的 Product 范围候选对象；原样保留旧的 Project 范围记录和 Git 历史；通过人工评审解决歧义和冲突；仅通过正常 Product Cognition 治理流程发布。
- **未授权事项：** 实时数据库盘点/访问、DDL/DML、迁移、回填、双写、兼容性部署、Product 发布或消费者切换。
- **设计产物：** [PC-PROD 遗留迁移计划 V1](PC-生产-遗留-迁移-计划-V1.md)。
- **审批范围限制：** Owner 仅批准重新考虑该问题并准备计划。该策略本身是建议，尚未获准执行。

### PC-PROD-14A–14C — Product Cognition V1 审批权

- **历史决策：** Owner 于 2026-12-08 根据早期“仅 Product Member”策略批准。
- **原始规则：** 有效人类 Product Members 可以批准/拒绝并发布；一次人类审批即足够。
- **取代情况：** Team 范围协作基线现在允许所属 Team 中的任何有效人类 Team Member 确认并发布普通 Product PC，包括自行确认。
- **保留的边界：** AI/服务主体不能执行人类确认。Product 生命周期和审计控制仍然有效。未授权任何运行时权限变更。

## 12. Owner 方向更新——Team 范围协作

[Idevance AI 知识与访问基线 V1.1](Idevance-AI-知识-与-访问-基线-V1.md) 是约束性的目标权限模型。

- Team 成员资格是常规人类协作边界。有效人类 Team Members 可以读取并协作其 Team 拥有的所有 Products 和 Projects。
- 普通读取、认知检索或知识协作不要求 Product Member 和 Project Member 记录。
- Product PC 审批/发布对所属 Team 中的任何有效人类 Team Member 开放。一次确认即足够；允许作者本人确认。
- AI/服务主体不能正式确认或发布。其检索和写入仍受明确执行范围和工具能力限制。
- Team Owner 负责 Team 管理和受保护操作；Product Owner 保留 Product 生命周期职责。Team Owner 与 Team Member 之间的普通知识访问和确认不受角色门槛限制。
- Tenant 和 Team 隔离仍是强制要求。不能仅因属于同一 Tenant 就推定可以跨 Team 访问。
- 这取代了 PC-PROD-14/15 中早期“仅 Product Member 可审批/读取”的假设。当前源代码仍然是 Project 范围，并保留 Project Lead/Approver 门槛；本文不声称运行时权限已经变更。
