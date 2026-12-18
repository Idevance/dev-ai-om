# 产品认知上下文与引用契约 V1

- 状态：**经 Owner 委托采纳的目标上下文/引用基线；实施仍需单独授权**
- 版本：V1.1-draft
- 源码基线：AI-PM master @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 编制日期：2026-12-08
- 上级：[Idevance 产品认知架构 V1](IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md)
- 相关：[Product 范围 PC 数据模型 V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
- 跨领域关系详情：[PC↔ProjC implements 端点闭环契约 V1](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-CONTRACT-V1-PROPOSAL.md)（Owner 已批准设计，2026-12-16）
- Owner 决策记录：[PC↔ProjC implements 端点闭环 — Owner 决策记录](../governance/decisions/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)（D-1 至 D-5 已于 2026-12-16 批准）
- 物理/API 就绪审查：[PC↔ProjC implements 物理/API 契约 — 设计就绪审查 V1](PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md)（P-1 至 P-5 方向已批准；物理/API 规范仍在定稿；实施被阻止）
- 物理/API Owner 决策：[PC↔ProjC implements 物理/API 契约 — Owner 决策记录](../governance/decisions/PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md)（P-1 至 P-5 于 2026-12-16 获批，仅限设计定稿）
- 消费者证据：[PC-PROD 消费者影响清单 V1](../audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md)

> **决策边界：**本文依据固定 AI-PM 源码基线定义拟议请求/上下文和引用解析契约。记录了 PC-PROD-01 和历史 PC-PROD-14A–14C 决策。后续 Team-wide 协作基线已取代仅 Product Member 访问规则。下文 PC-PROD-15A–15F 是设计建议；Team-wide 访问规则现为目标策略。本文不授权 API、Schema、服务、检索、UI、事件或授权变更。

## 1. 问题陈述

AI-PM 当前有多个绑定 Project 的服务也使用 `project_id` 读写 Product Cognition。这符合旧 Project 范围 PC 模型，但 PC 改为 Product 范围后就不安全，因为：

- 一个 Product 可以关联多个 Project；
- 一个 Project 可以关联多个 Product；
- Product 成员资格独立于 Project 成员资格；
- Product–Project link 记录的是关联，不是 Product PC 所有权或实施事实；
- 绑定 Project 的 AI session 可能没有唯一 Product 上下文。

目标契约必须保留现有 Project 范围执行模型，同时为 Product Cognition 操作增加独立 Product 上下文。

## 2. 已核验的当前引用模型

### 2.1 DomainRef

现有 `kb-pc-contracts::DomainRef` 是四元组：

- `target_domain`
- `target_type`
- `target_id`
- `target_revision_id`

这是稳定的跨领域身份/引用结构，不包含 Product 或 Project 所有权。因此 Resolver 必须加载目标记录，并在授权访问前确定其真实所有者范围。

### 2.2 当前目标解析冲突

在固定源码基线上，`crates/pm-application/src/reference_targets.rs` 的映射为：

- `TargetDomain::ProductCognition` → `pc.cognition_object`；
- `TargetDomain::ProjectCognition` → 仅当类型为 `cognition_item` 时映射到 `ai.cognition_item`，否则映射到 `pc.cognition_object`；
- `pc.source.source_kind='project_cognition'` 同样回退到 `pc.cognition_object`；
- `pc.source.source_kind='product_cognition'` → `pc.cognition_object`。

这存在歧义：同一物理 PC object 表当前同时表示 Product Cognition 和部分 Project Cognition 引用。Product 范围模型必须消除该回退。

### 2.3 ProjC 已是独立 Project 所有 Schema

固定迁移建立：

- `projc.cognition_object` 及其 revisions/documents/versions/proposals/evidence 均为 Project 范围；
- `projc.relationship` 和 `projc.relationship_revision` 也是 Project 范围；
- `projc.relationship_type.implements` 表示 ProjC `repository_module` 实现 PC `feature_module`；
- `implements` 断言的确认权属于 ProjC/Project，即使目标端点属于 Product PC。

因此，目标 Resolver 应将当前正式 Project Cognition 对象映射到 ProjC；只有在确有历史兼容需求时，才保留显式类型化的旧 `ai.cognition_item` 引用。Project Cognition 绝不能路由到 Product PC。

## 3. 推荐上下文契约

### 3.1 三种不同身份

命令/查询上下文必须分开保存：

| 字段 | 含义 | 权威来源 |
|---|---|---|
| `tenant_id` | 已认证 Tenant 边界 | 已认证主体/上下文 |
| `product_id` | 正在读取/修改 PC 的选定 Product | 显式 Product 上下文；对照 `core.product` 验证 |
| `project_id` | 选定的 Project 执行/Repository 上下文 | Project 范围 Workspace/session |
| `origin_project_id` | 产生特定来源/证据观察的 Project | 来源/证据 provenance；可空 |

绝不能把 `product_id` 填进名为 `project_id` 的字段，也不能把 `project_id` 当作 Product 别名。

### 3.2 绑定 Project 的 AI session

保留 AI Collaboration Workspace 的 V1 对话绑定 Project 规则，同时增加可选的 Product 上下文：

- Project-bound session 可以不选择 Product。
- 如果 session 调用 Product PC retrieval、proposal 创建、审批、发布或 Product PC 工具，必须有选定的 `product_id`。
- 只有当绑定 Project 恰好有一个有效 Product link，且该 Product 属于相同 Team 上下文时，UI 才可以预选 Product。请求仍必须携带解析后的 `product_id`；服务端验证 Team 成员资格，不能根据 UI 推断授权。
- 如果 Project 关联多个可访问 Product，必须显式选择 Product。
- 如果没有关联 Product，则该 Project 上下文不可用 Product PC 操作；Project/ProjC 工作流继续可用。
- 如果 Project 关联 Product，且调用方是该 Product owning Team 的有效人类成员，则可访问 Product PC。Product membership 和 Project membership 不再是额外门禁。
- 可单独支持不锚定 Project 的 Product workspace；它不改变 Project-bound conversation 规则。

### 3.3 服务端验证

Product PC 操作时，服务端必须：

1. 从可信认证上下文解析 `tenant_id`。
2. 按 `product_id` 和 Tenant 加载 `core.product`；缺失或 Tenant 不匹配时 fail closed。
3. 验证 owning Team 的有效人类成员资格，用于普通读取/协作和正式人工确认；不要求 Product membership。生命周期敏感操作另应用 Product lifecycle 门禁。
4. 根据请求操作验证 Product 生命周期状态。
5. 如果提供 `project_id` 作为活动 Project 上下文，验证该 Project 属于同一 Tenant。若操作声称具有 Project 专属实施/来源 provenance，则按下述策略验证 Product–Project 关联。
6. 在每个查询、审计记录、outbox event 和引用解析结果中区分 Product owner 与来源 Project。

应用服务必须将 `product_id` 作为 Product PC 操作必需参数，不得从任意 Project link 推导 Product。

## 4. Product–Project 关联策略

### 4.1 关联是路由/上下文关系，不是语义所有权

有效的 `core.product_project_link` 可以用于：

- 为 Project-bound UI 选择 Product 上下文；
- 从 Product 导航到贡献项目；
- 允许 Project 来源观察作为 Product 证据候选；
- 验证 ProjC implementation relationship，即 Project repository module 与 Product PC object 之间的关系。

它不能证明：

- Project 中每个 PC object 都属于该 Product；
- Project 实现该 Product 的每项能力；
- 仅有 Project Member 身份就能获得 Product PC 读取/审批权；
- Project 本地事实应复制到 Product PC。

### 4.2 Link 有效性与历史 provenance

新的 Project 来源 implementation/evidence assertion 必须在断言时有有效 Product–Project link。V1 中 Product 和 Project 必须属于同一 Team 和 Tenant。该 owning Team 的任何有效人类 Team Member 都可以创建或撤回关联；Product Owner ∩ Project Owner 双重授权已被 Team-wide 协作基线取代。Link 仍须审计和保留历史，但不是访问授权。

历史导入证据必须：
- 保留源 Project 和源事件时间；
- 如果历史证据存在，保留当时 Product–Project link 是否有效；
- 不得用当前有效 link 证明历史关联；
- 后续撤回 link 不会删除已发布 Product Cognition 或历史证据，但可能使当前实施 coverage 过期或无效。

物理设计前必须依据精确固定迁移检查当前 link Schema 和撤回历史；不得仅凭 active link 布尔值推断有效时间语义。

## 5. Domain reference 解析

### 5.1 目标注册表分离

建议解析矩阵：

| DomainRef target domain | 规范领域 | 正式目标/读取端口 | 所有者范围 | 授权边界 |
|---|---|---|---|---|
| `pc` | Product Cognition | Product PC read port（暂定 `pcprod.*`；绝不是当前 Project 范围 `pc.*`） | Product（`product_id`） | Product 读取/审批策略 |
| `projc` | Project Cognition | `projc.cognition_object` | Project（`project_id`） | Project/ProjC 策略 |
| legacy `projc/cognition_item` | 旧 Project Cognition 对象 | `ai.cognition_item` | Project | 仅显式、类型受限的旧策略 |
| `knowledge_base` | KB | KB 所有目标表 | KB 所有权策略 | KB 策略 |
| `requirement` | Requirement | `delivery.requirement` / revision | Project | Requirement 策略 |
| `project_goal` | Project Goal | Project Goal document/aggregate | Project | Project 策略 |
| `design` / `adr` | Design / ADR | Design 领域 | Project 或 Design 规范所有者 | Design 策略 |

规范 Cognition DomainRef 值为 `pc`（Product Cognition）和 `projc`（Project Cognition）。任一领域都不得回退到另一领域的存储。旧 `product_cognition` / `project_cognition` target 标签已被 [PC / ProjC Domain 命名 Owner 决策记录](../governance/decisions/PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md)中的规范值取代。

### 5.2 Resolver 输出

Resolver 应返回类型化目标结果，而不只是表名：

- target domain/type/ID/revision；
- owner kind（`product`、`project`、`team` 或明确的 external）；
- owner ID（`product_id` 或 `project_id`）；
- tenant ID；
- lifecycle/publication 状态；
- authority domain；
- 可用时的 origin metadata。

Resolver 必须在任何写入前拒绝 owner-kind 不匹配、跨 Tenant 引用和错误领域类型组合。

### 5.3 PC ↔ ProjC implementation relationship

`implements` 关系仍归 ProjC 所有：

- 源端点：Project 范围 ProjC `repository_module`；
- 目标端点：Product 范围 PC `feature_module`；
- 关系权威：ProjC/Project；
- Product 语义权威：PC/Product；
- 证据：Repository、commit、代码定位、test/build 结果和精确目标 PC revision；
- Product–Project association：声称 Project 为该 Product 贡献实施时必需。

ProjC approver 确认实施事实，不批准或修改 Product PC 目标。Product PC approver 可以改变 Product 概念，但不能改写 Project 的实施事实。

## 6. Retrieval、AI 上下文和 Visualization

### 6.1 独立范围过滤

- PC retrieval：`tenant_id + product_id`，并要求 Product owning Team 的有效人类成员资格。
- ProjC retrieval：`tenant_id + project_id`，并要求 Project owning Team 的有效人类成员资格。
- KB retrieval：遵循 KB 所有权（目标 Team 范围）和 owning Team 的有效人类成员资格；当前 Project-bound 存储限制仍是实施缺口。
- Project execution/Requirements/Tasks/Analysis：继续按 Project 范围。

跨领域遍历必须保留两个范围和每一跳的权威。Project→Product link 可以让 Product 候选可被发现，但仍须检查 owning-Team 成员资格/可见性。

### 6.2 AI 上下文组装

对于选定 Product 的 Project-bound session：

- 只加载选定 Product 的 Product PC；
- 只加载绑定 Project 的 ProjC；
- 按 KB 策略加载 KB 证据；
- 明确标记 Product 语义、Project 技术事实和 KB 证据；
- 每条实施断言保留来源 Project 和精确 revision/commit。

如果选定 Product 缺失或不可访问，则省略 Product PC 并返回清晰的 context-unavailable 状态。绝不替换成其他关联 Product。

### 6.3 Visualization 与可见性

- Product PC 节点对 Product owning Team 的有效人类成员可见；不要求 Product Member 身份。
- ProjC 节点对 Project owning Team 的有效人类成员可见；不要求 Project Member 身份。
- 跨 Product↔Project 领域的可视化边必须独立验证两个端点。
- Product membership 不授予所有关联 Project 的访问权；Project membership 不授予 Product PC 访问权。
- 任一侧不可访问时，跨领域可视化不得泄露端点存在性。

## 7. 事件和 API 影响

### 7.1 以 Product 为地址的 PC events

PC proposal-created、conflict-detected 和 cognition-version-published 等事件必须标识 Product aggregate 为 owner。当前面向 Project 的 outbox envelope 不能继续暗示 Product version 属于任意 Project。

建议事件身份：
- 必需：tenant + Product reference/ID + aggregate type/ID；
- 可选：操作从 Project 发起时的 origin Project reference/ID；
- 可选：source/implementation evidence refs；
- Product cognition object/revision/version/proposal 的版本化 DomainRef。

Event Schema 变更必须遵循事件契约的 additive/versioning 策略，并更新所有消费者。

### 7.2 API 形态

Product PC routes/commands 应在路径或请求上下文中使用 Product 身份。Project 来源操作可以额外携带 `origin_project_id`。不得仅因为旧 PC route 将其用作 owner key，就继续要求 `project_id`。

精确路由布局延后至 API 设计。本文只确定 owner/context 语义。

## 8. 必需测试

至少增加或调整以下测试：

1. Project 关联零个 Product：没有 Product PC 上下文。
2. Project 关联恰好一个同 Team Product：Team Member 可预选唯一 Product，不论是否有 Product/Project Member 行。
3. 不是 Project Member 的 Team Member，在 Product 属于同一 Team 时可读取该 Project 的 Product PC。
4. Project 关联多个同 Team Product：不得隐式选择或扇出。
5. Product A owning Team 的 Team Member 无需 Product Member 身份即可读取 Product A PC；其他 Team 成员不能读取。
6. 仅有 Project Member 身份、但不属于 Product owning Team 时，不授予 Product PC 访问权。
7. Project owning Team 的 Team Member 无需 Project Member 身份即可读取其 ProjC；Team 外人员不能读取。
8. Product PC reference 仅解析到 `pc.cognition_object`（目标模型中通过 Product PC 读取端口解析）。
9. Project Cognition reference 解析到 ProjC 或显式旧 `ai.cognition_item`，绝不解析到 PC。
10. ProjC `implements` edge 不能修改 Product PC 或绕过 Product 审批。
11. Product–Project link 撤回阻止新的实施断言，但保留历史证据。
12. 跨 Tenant Product/Project/DomainRef 引用 fail closed。
13. Product-addressed outbox events 标识 Product，并保留可选 Project origin。
14. Retrieval 和 Visualization 不返回 sibling Product 数据。

## 9. Owner 决策需求

以下为建议的 V1 策略包，是 Owner 决策建议，不是实施指令。

| ID | 决策 | 建议 | 状态 |
|---|---|---|---|
| PC-PROD-15A | 每个 Project-bound PC 操作是否要求显式 Product 上下文？ | Product PC 操作要求显式 `product_id`；非 PC Project 操作不要求。仅当同 Team 下恰好一个有效关联 Product 时 UI 可预选；服务端验证 | **目标基线 — Owner 委托，2026-12-08** |
| PC-PROD-15B | 什么授予普通 Product PC 读取权？ | Product owning Team 的有效人类成员资格；不要求 Product Member 或 Project Member 授权 | **已被 2026-12-08 Team-wide 基线取代** |
| PC-PROD-15C | Project 关联多个 Product 怎么办？ | 在同 Team 关联 Product 中显式选择；不选首个、不合并、不扇出。若恰有一个同 Team 有效 Product，可由 UI 预选 | **目标基线 — Owner 委托，2026-12-08** |
| PC-PROD-15D | ProjC 应解析到哪里？ | DomainRef `projc` 解析到 ProjC；旧 `ai.cognition_item` 只允许显式、类型受限的旧路径；绝不回退 | **目标基线 — Owner 委托，2026-12-08** |
| PC-PROD-15E | Product PC events 如何标识所有权？ | Product-addressed aggregate identity（tenant_id、product_id、aggregate type/ID）；origin_project_id 仅为可选来源，不是 owner | **目标基线 — Owner 委托，2026-12-08；仍需事件 Schema 设计** |
| PC-PROD-15F | 所有 Product PC 读取是否要求有效 Product–Project link？ | 不要求。Team Member 可独立读取 Product PC；新的 Project 来源实施/证据断言必须有有效 link | **目标基线 — Owner 委托，2026-12-08** |

### 9.1 建议策略语义

**上下文选择**
- V1 AI Collaboration Workspace 对话仍绑定 Project。
- Product 选择是独立上下文维度，不替代绑定 Project。
- 只有 Product PC 操作要求选定 Product。普通 Project tasks、Requirements、delivery 和 ProjC 操作无需 Product。
- UI 默认值仅为便利。每次 Product PC API/service 调用都携带 product_id；服务端从可信认证推导 Tenant 和主体。

**读取和写入授权**
- V1 Product PC 读取和普通协作对 Product owning Team 的有效人类成员开放。不要求 Product Member 或 Project Member 行。
- Team Owner 和 Team Member 对普通知识协作/确认拥有相同权利；Team Owner 保留 Team 管理和受保护操作权。
- Product/Project membership 角色不授予或限制普通 Team 成员可见性；它们仍是责任/指派/生命周期元数据。
- 任何有效人类 Team Member 都可批准/拒绝并发布普通 Product PC proposal；一次人工确认足够，允许作者自我确认。
- AI retrieval 必须在调用方已验证的 Team/Tenant 上下文中执行；Agent service identity 不得扩大可见性。Agent 执行仍单独绑定 Project assignment。

**多个 Product 关联**
- 一个 Project 关联多个 Product 时，绝不隐式扇出、跨 Product 合并或“first link wins”。
- 用户必须为 Product PC 操作显式选择一个可访问 Product。
- 若当前人类仅有一个有效关联 Product 可访问，UI 可预选，但服务端仍须验证。
- 若没有同 Team Product link，则该 Project session 不提供 Product PC；若有多个同 Team Product link，则必须选择。
- Product PC 结果集始终按单一 `tenant_id + product_id` 过滤，绝不包含 sibling Product 记录。

**Domain reference 解析**
- `pc` 仅通过 Product PC read port 解析 Product 所有的 Product Cognition 记录。
- `projc` 仅通过 ProjC read port 解析 Project 所有的 ProjC 记录。
- 历史 `ai.cognition_item` 路径是独立显式旧目标，仅允许精确旧 target type 和兼容路由，不是通用回退。
- 未知 domain/type 组合、错误 owner kind、Tenant mismatch、revision mismatch 和目标缺失都 fail closed。Resolver 输出包括类型化 owner kind/ID、Tenant、生命周期/发布状态和 authority domain。
- ProjC implements edge 是 Project 所有的 `repository_module` → Product PC `feature_module` 断言，不能修改或批准 Product endpoint。

**Product–Project link 语义**
- Product–Project link 是关联和 provenance，不是访问授权、所有权转移或 Project 所有事实属于 Product 的证明。
- V1 中 Product 和 Project 必须属于同一 owning Team。跨 Team 旧 link 是协调冲突，不是授权桥梁。
- 同一 owning Team 的任何有效人类 Team Member 都可以创建/撤回 link。此前 P4-02 普通关联维护的双 Owner 写入授权交集已被取代；Team/Tenant 完整性、Product 生命周期、有效 link 状态、不可变历史和审计仍保留。
- Product PC 读取归 Product 所有，不要求有效 Project link。
- 新的 Project 来源 evidence 或 implements assertion 要求断言时 link 有效。
- Link 撤回阻止通过该 link 创建新贡献断言；不删除已发布 Product Cognition 或历史证据。当前 coverage 可以标为 stale/inactive。
- 历史证据迁移保留源时间和可得 link 历史；不得把当前 link 倒推为历史证明。

**事件身份**
- Product PC events 以 Product aggregate 为地址：必须有 Tenant、Product ID 和 Cognition aggregate identity。
- origin_project_id 是可选来源信息，不是 Product aggregate owner。
- Event payload 携带受影响 Product PC objects、revisions、proposals 和 versions 的类型化/版本化 DomainRefs。
- Consumer 必须针对 Product aggregate 授权，不能从 origin Project 推断 Product 所有权。事件 Schema 演进仍须 additive/versioned，并在实施前盘点消费者。

## 10. 明确不构成授权

本提案不授权：

- 修改 `reference_targets.rs`、DomainRef、API、retrieval、AI context、visualization 或 outbox 代码；
- 修改 Product–Project links 或 Product membership；
- 执行数据库查询或数据盘点；
- 迁移历史 PC 数据或重写 ProjC 引用；
- 发布 Product Cognition 或批准实施关系。

历史 Product 审批权决策 PC-PROD-14A–14C 是在早期仅 Product Member 模型下批准的，作为目标访问规则已被 Team-wide 基线取代。PC-PROD-15A–15F 上下文/引用建议已在 Owner 委托下采纳为目标设计。下一设计阶段是物理/API/event 契约，仍不含实施授权。

## 11. Owner 方向更新 — Team-wide 上下文与访问

[Idevance AI 知识与访问基线 V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md) 是目标访问策略权威。

- Team 是普通协作边界。有效人类 Team Member 可跨该 Team 所有的 Products 和 Projects 读取/协作。
- 普通 PC/ProjC/KB 读取或普通人工协作不要求 Product Member 或 Project Member。
- PC 操作仍要求显式 `product_id`，以明确语义所有者。服务端验证调用方属于 Product owning Team。
- Project-bound AI session 只有在恰好一个有效关联 Product 属于同一 Team 时才可预选。多个 Product 必须显式选择；不扇出或隐式合并。
- Product PC 审批/发布对 owning Team 的任何有效人类 Team Member 开放。一次人工确认足够；允许作者自我确认。AI/service principal 不能执行正式人工确认。
- Product–Project links 仍是关联/provenance，不是读取授权或所有权。新的 Project 来源实施/证据断言需要有效 link；Team Member 读取 Product PC 不需要。
- ProjC 仍归 Project 所有。该 Project owning Team 的 Team Member 可以读取；Project 角色不构成第二道访问门槛。
- KB 的目标 owner scope 是 Team。现有 `kb.document` / `kb.memory` Project 范围持久化和 Project Member 可见性是需要在源码审计中解决的实施缺口。

### 已取代的提案项

PC-PROD-15B 的仅 Product Member 读取限制已被取代。15A/15F 中此前 Product-Member 资格要求由 owning-Team 成员资格替换。PC-PROD-15C 多 Product 显式选择、15D 类型化领域解析、15E Product-addressed events，以及 15F 的关联/证据语义仍是有效目标设计约束。

## 12. Owner 方向记录 — PC-PROD-15 上下文/引用基线

2026-12-08，Owner 将详细上下文/引用设计委托给建议方案。因此目标策略已用于设计：

- 15A：Product PC 操作显式使用 Product identity；仅 Project 操作无需 Product 选择。
- 15B：可见性遵循 Team-wide 基线；Product Member/Project Member 不作为普通读取授权。
- 15C：多 Product Project 必须显式选择；不使用 first-link-wins、扇出或跨 Product 合并。
- 15D：Product Cognition 只解析到 Product 所有 PC；Project Cognition 解析到 Project 所有 ProjC；仅允许显式类型化旧兼容，不回退。
- 15E：Product PC events 以 Product 为地址；来源 Project 仅为 provenance。
- 15F：Product–Project links 是关联/provenance，不是访问授权；新的 Project 来源实施/证据断言要求有效 link，但 Team Member 读取 Product PC 不要求 link。

这只是目标设计基线。它取代普通同 Team link 维护此前 P4-02 双 Owner 写入授权交集，但保留同 Team 边界和不可变 link 历史。不授权 API/Schema/event 变更、数据库盘点、迁移、源码实施、发布或部署。
