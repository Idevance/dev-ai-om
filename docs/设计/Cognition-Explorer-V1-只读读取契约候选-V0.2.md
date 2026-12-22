# Cognition Explorer V1 — 只读读取契约候选 V0.2

- 文档 ID：`COGNITION-EXPLORER-READ-CONTRACT-001`
- 日期：2026-12-22
- 状态：**DRAFT — DEV-TASK-120 设计候选 V0.2；待 Owner 设计接受；不构成 API 冻结或实现授权**
- 关联任务：[DEV-TASK-120](../开发/任务/DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md)
- Figma：`ai-pm` / `Cognition Explorer · Read-only`，page `385:3689`
- 上位架构： [IV-COG-REWRITE-001](../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- 修改工作协议： [CUT Protocol V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)，`IVP-AI-PM-COGNITION-CUT-001`
- 实现目标：`Idevance/congition`；UI 消费方：AI-PM

> 本文定义 Cognition Explorer 的**逻辑读取边界**，不定义尚未设计的 HTTP 路由、DTO、字段、鉴权 token、分页协议或部署拓扑。所有具体线路绑定保持 TBD，直到各服务提供方完成自己的契约设计并通过评审。

## 1. 设计结论

Cognition Explorer 是 AI-PM 中统一的只读浏览功能。它通过服务提供方的读取契约分别读取 KB、PC、ProjC 的权威内容或派生读取模型；不直接访问任何 Git 仓库，不把三个领域转换成一个通用领域对象模型，也不提供任何直接修改认知事实的能力。

**对 PC、ProjC、KB 的所有内容变更，唯一受支持的入口是 AI-PM CUT 工作流。** 用户逐条确认 CUT 后，AI-PM 冻结并分发同一不可变候选给 KB、PC、ProjC；三个领域独立判断是否接受、丢弃或终态失败。Explorer 不创建、编辑、确认、分发或执行 CUT。

Explorer 的“只读”是架构约束，不是暂时隐藏按钮：
- 不定义 Explorer 写入/编辑/删除 API。
- 不把服务内部文件工具暴露给前端。
- 不提供批准、发布或 CUT 确认控件。
- 任何绕过 CUT 的领域内容写入路径都不属于本功能。

## 2. 权威边界与责任分工

| 领域 | 读取权威 | Explorer 可读取的内容 | Explorer 不拥有/不决定 |
|---|---|---|---|
| KB | KB 自己的 Markdown Documents 与 Git 历史 | 文档导航/搜索、正文、Tags、正文内 provenance/evidence references、Git 历史引用 | 产品事实、项目技术事实、独立 Source/Evidence/Revision 对象、Task 生命周期 |
| PC | PC 自己的 Product 语义与 Markdown/Git 内容 | Product 范围结构、能力/模块/功能、业务规则/决策、PC 所有关系及服务定义的状态/修订信息 | 仓库模块、技术栈、ProjC DomainObject 定义、PC 正式审批/发布决定 |
| ProjC | ProjC 自己的 Project/Repository 技术事实与 Markdown/Git 内容 | Repository、技术栈、repository module、技术 DomainObjects、技术关系、实现证据与 Git 历史引用 | Product 语义、PC 对象定义、KB 文档、PC 端点的权威内容 |

约束：
- PC = Product Cognition；ProjC = Project Cognition。不得混用。
- PC 按 Product 范围；ProjC 按 Project/Repository 技术范围。
- PC 引用 ProjC 技术对象时，端点详情必须由 ProjC 解析；PC 不复制或重新定义该对象。
- KB 可以解释/引用 PC 或 ProjC 事实，但不能成为这些事实的权威方。
- 跨领域引用是身份/修订指针，不是读取授权。目标服务必须独立执行自己的访问控制。
- 三个服务各自拥有 Git 历史；任何统一展示都不能创建全局内容历史或跨服务事务。

## 3. 逻辑读取能力

### 3.1 KB Explorer

最小逻辑能力：
1. **Document discovery**：读取 KB 导航索引和 Document 元数据，支持有界列表/分页。
2. **Document search**：在 KB 自己定义的可检索范围内返回候选 Document 引用；索引/搜索结果仅用于发现，不是知识证据。
3. **Document read**：读取被授权 Document 的 Markdown 正文。
4. **Document metadata**：读取 KB 定义的标题、摘要、Tags 等导航元数据。
5. **Provenance**：从 Document 正文中呈现来源/证据引用及其定位；不创建独立 Source/Evidence 领域对象。
6. **Git history reference**：呈现服务提供的精确 commit/path 等来源引用；Git commit history 是内容历史权威。

KB V1 已确认：唯一知识对象是 Document；Tags 由 KB LLM 管理；正常读取直接以 Markdown 为证据，INDEX.md 是可重建导航索引。Explorer 不得把索引摘要当作正文事实。

### 3.2 PC Explorer

最小逻辑能力：
1. **Product context**：在已授权范围内选择/识别 Product；Product 身份由既有 Product 权威提供，PC 不创造第二套 Product 身份。
2. **Product structure**：读取 Product 范围的 PC 结构与导航关系。
3. **Object detail**：读取 PC 所有对象的权威详情、精确修订引用及服务定义的治理/发布状态。
4. **PC relationships**：读取 PC 自己拥有的关系；每个端点仍按其所有者服务解析。
5. **Cross-domain reference resolution**：遇到 ProjC 引用时，通过 ProjC 所有者能力解析；失败/未授权时保留为不可解析引用，不以 PC 副本补齐。

**状态语义未冻结：** PC V1 服务设计目前是 DRAFT。对象修订、提案、正式人类决策和已发布 Product 版本的读取呈现必须等待 PC 提供方完成设计；Explorer 不自行推断 `draft`、`published` 或 `current` 字段。

### 3.3 ProjC Explorer

最小逻辑能力：
1. **Project context**：读取已授权 Project/Repository 身份与范围。
2. **Technical structure**：读取 Repository、技术栈、repository modules 与服务已定义的技术 DomainObjects。
3. **Relationship graph**：读取 ProjC 所有的技术关系；图形布局/邻接视图是派生呈现，不是新权威模型。
4. **Object detail**：读取技术对象详情、精确来源/修订和状态信息。
5. **Git evidence/history**：读取服务提供的仓库、路径、commit 和其他精确实现证据引用。

ProjC 端点、关系分类和状态呈现以 ProjC 新服务契约为准。旧 `projc.*` API/schema 和历史实现只作为审计证据，不自动成为新服务 API。

### 3.4 Overview

Overview 只做三个领域的只读状态汇总：
- KB：Document/知识导航摘要及最近的 KB 内容变更引用。
- PC：Product 认知结构摘要及最近的 PC 内容变更引用。
- ProjC：Project 技术认知摘要及最近的 ProjC 内容变更引用。
- 每条“最近更新”记录至少必须呈现：**来源领域（KB/PC/ProjC）、来源对象身份、该来源服务提供的精确修订标识**。若权威内容以 Git 管理，精确修订应包含可追溯的 commit；需要定位具体内容时同时提供 path 或等价对象定位。不得仅显示“最近更新”、模糊时间或跨域合并版本。
- 更新时间/刷新时间只能使用来源服务实际提供的时间语义；不得把聚合时间冒充内容提交时间。
- 明确标注每一项来自哪个领域、哪个精确来源/修订，以及是否为派生摘要。派生摘要必须可回溯到其来源记录。

Overview 不建立统一认知对象，不合并三个领域的生命周期，也不创造“全局最近一次认知更新”权威。若一个领域暂不可用，必须呈现该领域的不可用/未知状态；不能用另一个领域的数据填补。

## 4. 读取聚合与前端边界

逻辑数据流：

```
Cognition Explorer UI
        |
        v
AI-PM read composition / authorized client boundary (placement TBD)
        |
        +------> KB read contract -----> KB Markdown/Git authority
        |
        +------> PC read contract -----> PC Markdown/Git authority
        |
        +------> ProjC read contract --> ProjC Markdown/Git authority
```

原则：
- 前端不直接访问 Git、服务工作树、RoomKit 文件系统工具或数据库。
- KB/PC/ProjC 分别定义其读取语义和授权；AI-PM 的聚合层只组合已授权结果，不重新解释或覆盖领域事实。
- 是否由 AI-PM BFF/应用服务聚合，还是由前端通过受控 API 分别请求三个服务，**暂不冻结**。必须基于认证传播、授权一致性、可用性和现有 AI-PM API 能力审计后决定。
- 即使存在统一入口，也不得将其变成共享认知权威或通用可写 API。
- 每个响应/片段必须保留来源领域和精确来源引用；不能只返回失去来源信息的合并文本。
- 不承诺跨 KB/PC/ProjC 的原子快照、一致提交或统一版本号。三个服务是独立权威，Overview 是按来源组合的读取视图。

## 5. 授权与安全约束

- 每个服务在其服务边界执行授权；不能只依赖前端隐藏视图或控件。
- Tenant 隔离和所属 Team 边界必须遵守中央访问策略。
- PC 读取按 Product 权威范围处理；ProjC 读取按 Project/Repository 权威范围处理；KB 按其已批准的 KB 服务访问策略处理。
- Product–Project 关联和 PC↔ProjC 关系都不是 ACL，不授予读取对方内容的权限。
- AI/服务身份不得自动继承人类 Team-wide 可见性；机器调用遵循其明确授权上下文。
- 一个服务拒绝读取或引用解析失败，不得通过另一服务的缓存、副本或 Markdown 摘要绕过拒绝。
- 搜索索引、图投影、缓存和 Overview 汇总都必须服从其来源领域授权；派生数据不扩大访问范围。

## 6. CUT 唯一变更通道

| 阶段 | 权威方 | Explorer 行为 |
|---|---|---|
| 候选讨论/整理 | AI-PM + 用户；LLM 辅助 | 不参与写入；可以显示 CUT 工作流的外部入口说明，但不提供确认控件 |
| 单条 CUT 审查与用户确认 | 用户最终确认；AI-PM 管理生命周期 | 不代替用户确认 |
| 冻结与分发 | AI-PM | Explorer 不冻结、不分发 |
| KB 消费 | KB 独立判断 | 只读展示最终已提交的 KB 内容及其来源 |
| PC 消费 | PC 独立判断 | 只读展示 PC 自己的结果；保留 PC 正式决策/发布关口 |
| ProjC 消费 | ProjC 独立判断 | 只读展示 ProjC 自己的结果；保留 ProjC 正式决策/发布关口 |

必须保留的 CUT 语义：
- 每条经用户确认的 CUT 分发给 KB、PC、ProjC 全部三个服务；AI-PM/LLM 不预分类目标服务。
- 三个服务分别决定接受、丢弃或终态失败；不存在全局接受投票、跨服务事务、全局回滚或 `partially_accepted`。
- CUT 确认只授权各领域评估/处理候选内容，不等于 PC/ProjC 正式决策或发布批准。
- CUT V1 的 transport/auth/schema/digest/reservation/callback/conformance 细节仍 TBD；Explorer 设计不得补写这些线路语义。

### 关于文件写工具的边界

`cognition-fs` 当前提供受限的 read/search 与 write/edit/diff/move/delete 文件操作原语。它是认知服务内部的文件系统适配器，不是 Explorer API，也不拥有 CUT 生命周期或领域授权。

服务内部 Writer 只有在处理经过 AI-PM 确认并分发的 CUT 时，才可在服务自身授权 Workspace 中按领域规则使用文件操作能力。Explorer 不得直接调用这些变更原语，也不得把它们包装成前端编辑能力。Git staging/commit/accepted 仍由各服务 Worker 负责。

## 7. 读取一致性、来源与可用性

- 每个服务独立返回自己的权威内容/修订来源；不假设三服务共享事务或全局一致性时间点。
- 对每个内容片段及 Overview 最近更新记录保留服务名/来源领域、对象/Document 身份、精确修订/commit/path（由该服务契约提供）和权威状态；缺少精确修订时必须显式显示未提供，不得伪造或以聚合版本替代。
- 只有服务能够证明的状态才可显示；未知状态应显示 Unknown/Not supplied，不得推断。
- 若 Overview 部分服务失败，其他服务的成功结果仍可显示，但必须明确标识缺失来源，不能宣称汇总完整。
- 读取失败、未授权、对象不存在、引用无法解析、服务暂不可用等错误类别和重试语义由各提供方 API 契约定义；本候选稿不发明错误码。
- 搜索、索引、图布局与缓存都可能滞后于 Git 内容；必须能显示来源/刷新信息，具体 freshness SLA 由各服务提供方决定。

## 8. 四个 Figma 页面映射

| Figma frame | 主要读取来源 | 映射能力 | 当前示例数据处置 |
|---|---|---|---|
| `385:3690` Overview | KB + PC + ProjC | 三领域摘要、最近更新引用、权威边界 | 所有数字/最近更新示例必须替换为来源可追溯数据 |
| `385:3722` PC Explorer | PC；必要时由 ProjC 解析技术引用 | Product 选择、PC 结构、对象详情、关系 | 示例 Product/Feature/规则须由 PC 数据替换 |
| `385:3761` ProjC Explorer | ProjC；PC 端点引用由 PC 解析 | Project/Repository 树、技术关系图、对象检查器、Git 证据 | Repository/Module/DomainObject 和关系均为示例，不是实际仓库数据 |
| `385:3800` KB Explorer | KB | 文档导航、Markdown 正文、Tags、Provenance、Git history | 示例文档/Tags/来源须由 KB 正文和实际 Git 历史替换 |

所有页面继续显示只读边界和 CUT 治理说明。不得因 API 接入而添加编辑、删除、审批、发布或 CUT 确认/派发控件。

## 9. 当前实现与设计状态

| 项目 | 状态 | 证据/限制 |
|---|---|---|
| Cognition Explorer Figma 四页 | **DESIGNED — Owner design acceptance pending** | `ai-pm` page `385:3689`；候选稿作者完成四页视觉自检；未发现 Owner 正式设计接受记录，本状态不代表 Owner 验收 |
| `Idevance/congition` 服务仓库骨架 | **IMPLEMENTED — skeleton only** | main `3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` |
| cognition-fs 文件操作适配器 | **IMPLEMENTED** | workspace Cargo manifest 仅有 `crates/cognition-fs`；`lib.rs` 提供文件系统工具；它不是领域服务 API |
| KB 服务只读 API | **NOT ESTABLISHED** | KB 服务本体尚未实现；KB V1 领域设计已确认，API 细节开放 |
| PC 服务只读 API | **NOT ESTABLISHED** | PC V1 服务设计仍为 DRAFT |
| ProjC 服务只读 API | **NOT ESTABLISHED** | 新服务 API 未建立；历史模型不是新 API 契约 |
| CUT 线路契约 | **PROPOSED / TBD** | CUT V1 行为已确认，线路级绑定仍未解决 |
| Overview 聚合 API | **NOT ESTABLISHED** | 聚合位置/契约尚未决定 |

## 10. 未决事项与实施前置

以下事项均未在本候选稿中预先决定具体 API 或实现方案；责任角色用于后续决策归口，不代表已任命具体个人或已创建后续任务。

| # | 未决事项 | 后续责任角色 | 必需证据/决策 |
|---|---|---|---|
| 1 | KB 服务级读取契约、授权上下文和精确错误语义 | KB 服务负责人 | KB 服务设计、读取语义与授权/错误契约 |
| 2 | PC 服务级读取契约，以及对象修订、提案、人类决策、发布版本的可见状态语义 | PC 服务负责人 | PC V1 服务设计及 Owner 对受保护决策/发布语义的确认 |
| 3 | ProjC 技术对象/关系、Git 来源读取语义及 PostgreSQL → Markdown/Git 权威迁移 | ProjC 服务负责人 | ProjC 新服务设计、迁移方案与权威性证据 |
| 4 | Overview 聚合由 AI-PM BFF/应用层执行，还是由受控客户端分别请求服务 | AI-PM 前端/应用架构负责人 | 现有 API、认证传播、授权一致性、可用性审计 |
| 5 | KB 搜索/索引分页、Document 正文读取和 provenance 表示 | KB 服务负责人 | KB 提供方契约 |
| 6 | freshness、分页、超时、部分可用和缓存策略 | 各服务负责人；AI-PM 聚合负责人协调 | 提供方能力与聚合消费要求；不得由 UI 猜测 |
| 7 | 服务身份/人类身份在 AI-PM 聚合调用中的传递与审计 | Cognition 服务安全/身份负责人；AI-PM 安全/身份负责人 | 明确的身份传播、授权范围、审计与撤销设计 |
| 8 | CUT V1 12 项线路级 TBD | CUT 协议负责人（AI-PM） | 独立 CUT 协议设计与后续决策；本任务不代替协议冻结 |
| 9 | 机器身份是否允许任何 Team 级凭据/授权放宽 | Cognition 服务安全/身份负责人提出方案；Owner 决策 | 必须由未来服务契约明确提出并记录 Owner 决策；当前不得推断允许放宽，默认遵循明确授权上下文 |

责任角色是后续工作归口，不等于已经指定人员、已建立服务组织或已批准权限变更。尤其是 Team-level machine credential 的任何放宽，不得由实现者或单个服务自行默认为成立。

### 10.1 DEV-REVIEW-078 P3 findings disposition

- **P3-01 — ProjC spelling:** CLOSED in the prior documentary correction.
- **P3-02 — follow-up ownership:** CLOSED in this V0.2 candidate by assigning each open item to a responsible service/architecture/security/protocol role in §10. Roles are functional responsibilities, not invented named assignees.
- **P3-03 — Overview recent-update provenance:** CLOSED in this V0.2 candidate by requiring source domain, source object identity and exact source revision for every recent-update row in §3.4; missing revision must be shown as unavailable, never synthesized.
- **P3-04 — machine identity / Team-level credentials:** DEFERRED as a future explicit service-contract and Owner decision. No credential relaxation is authorized or implied by this candidate.

## 11. Owner 设计接受判断

请 Owner 基于原 DEV-REVIEW-078 的 PASS WITH CONDITIONS 评审结果、已完成的 P2-01 文档修正，以及本 V0.2 对 P3-01…P3-04 的明确处置，判断是否接受本逻辑读取边界设计。判断重点：
- 是否严格保持 KB/PC/ProjC 独立权威与不同读取语义；
- 是否正确把 Explorer 限定为只读消费者，并将领域修改限制在 CUT；
- 是否避免提前冻结 API 路由、DTO、身份、状态和部署细节；
- 是否正确表达 PC/ProjC 受保护人类决策与 CUT 确认之间的区别；
- 是否将当前实现证据、设计候选和未知事项清晰分开。

**当前建议：V0.2 提交 Owner 进行逻辑设计接受判断；本候选稿仍为 DRAFT，未获得 Owner 接受。不批准 API 冻结，不授权实现。**

## 12. 来源基线

- `Idevance/dev-ai-om/main@7ebfddfede4f81165580575603f3463b6f68fcb6`：IV-COG-REWRITE-001、CUT V1、KB V1、PC/ProjC 领域文档、任务/治理/技术基线。
- `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`：README、AGENTS、Cargo workspace、`crates/cognition-fs` manifest 与 `src/lib.rs`。
- Figma file `ai-pm` / page `385:3689` / frames `385:3690`, `385:3722`, `385:3761`, `385:3800`.

本文 V0.2 为候选设计，不改变任何 Owner 决策或协议状态。P3-01 至 P3-03 已作文档处置；P3-04 保留为明确的未来决策项。Owner 接受设计不等于 API 冻结或实现授权。后续修订必须重新核对上位来源及精确 revision。
