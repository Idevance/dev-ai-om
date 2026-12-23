# ProjC V1 服务读取契约候选 V0.1

- 文档 ID：PROJC-V1-READ-CONTRACT-001
- 日期：2026-12-23
- 状态：**DRAFT — DEV-TASK-122 逻辑服务读取契约候选；待独立评审与 Owner 接受**
- 关联任务：[DEV-TASK-122 — KB / PC / ProjC V1 服务读取契约设计](../开发/任务/DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md)
- 上位架构：[IV-COG-REWRITE-001](./KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- Owner 裁决：[DEV-决策-015](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)，D15-1…D15-8
- 服务设计输入：[ProjC V1 服务设计——派发输入候选](./ProjC-V1-服务-设计-输入-候选-2026-12-23.md)，DRAFT
- 关系子契约：[ProjC 技术关系逻辑与读取契约 V0.1](./ProjC-技术关系逻辑与读取契约-V0.1.md)，blob aad3865cf686e16ce208663f872fccb8dbf9b1e5，DRAFT
- 消费方：[Cognition Explorer V1 D1 V0.2](../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)，Owner 已接受逻辑边界
- 实现目标：Idevance/congition
- 当前实现状态：**NOT ESTABLISHED**；当前 clean rewrite baseline 没有 ProjC 服务/API

> 本文是 ProjC 服务向只读消费者提供读取能力的逻辑契约候选，不是完整 ProjC V1 领域服务设计，也不冻结 API/DTO/schema/线路或部署。DomainObject 存储格式、对象/关系类型注册表、服务对象建模等事项仍须由 ProjC 专属设计决定；该任务的建立与激活遵循 Owner 单独决定。

## 1. 设计目标与权威边界

ProjC 是 Project/Repository 范围内技术认知的唯一权威方。Cognition Explorer 读取 ProjC 提供的技术事实、对象、关系和实现来源；不复制、不重新定义、不推断 ProjC 权威内容。

必须保持：

1. **DomainObject 唯一权威 = ProjC**。DomainObject 指技术 DomainObject；PC 不定义、复制或重定义。
2. ProjC 以 Project / Repository 技术范围拥有技术事实；Product 级使用语义归 PC。
3. ProjC 自己拥有技术关系及其正式修订；关系所有权不转移端点对象所有权。
4. wire 契约权威属于 Idevance/dev-ai-om/protocol/；ProjC 记录协议 ID/契约引用和项目实现证据，不重定义线路语义。
5. Markdown/Git 是认知服务规范内容与历史的上位架构约束；ProjC 的具体对象存储格式仍是开放决策，不在本文预设为某一种。
6. 每个服务独立执行授权；DomainRef、关系、Product–Project association、已知 object ref 或缓存都不授予访问权。
7. Explorer 是只读消费者，不创建/编辑/删除/审批/发布 ProjC 内容，不操作 CUT。

## 2. 范围与逻辑身份

### 2.1 Project / Repository context

ProjC 读取必须在明确授权的 Project 范围内执行，并保留 Repository 身份及其归属关系。Project 身份来自平台既有 Project 权威，ProjC 不创建第二套 Project 身份。

- 读取请求的 Project scope 必须由 ProjC 服务端验证，不信任客户端传入的 scope 声明。
- Repository 属于 Project 技术认知范围；Repository identity、路径/远端引用的规范化和多个仓库的身份关系由 ProjC 设计明确。
- Product–Project 关联不是 ACL。D15-1/D15-3 所涉及的 PC↔ProjC 引用必须遵守各自服务的授权边界。
- 不得从一个已授权 Project 自动扩展到其他 Project；跨 Project 查询必须由明确的独立授权/契约决定。

### 2.2 技术对象身份

- ProjC 是技术 DomainObject 身份、定义、正式修订和技术关系的唯一权威。
- 对象的 canonical identity 必须由 ProjC 提供；消费者不得以显示名称、路径、数据库行号或对象类型猜测替代。
- 对象类型注册表、ID 格式、跨 Project 唯一性和对象修订编码尚未冻结。
- 相同 object ID 字符串不足以证明不同 Project 的对象是同一对象；跨 Project 去重只能基于 ProjC 提供方证明的稳定身份语义。
- 公开服务、SDK、共享组件、第三方组件采用及已部署基础设施的技术提供方事实属于 ProjC 方向，但对象分类和具体表示仍由 ProjC 服务设计决定；本候选不提前创建 service 或其他对象类型。

### 2.3 关系身份

关系由 ProjC 拥有，稳定关系身份与关系修订身份分离。关系 canonical ref 不能仅以 source + target + kind 拼接。正式关系修订必须保留其精确、不可变 kind-definition revision 和来源 Git 修订。

关系详细语义继续由 [ProjC 技术关系逻辑与读取契约 V0.1](./ProjC-技术关系逻辑与读取契约-V0.1.md) 约束；该子契约的 R-01…R-11 仍开放，不因本文引用而关闭。

## 3. 最小逻辑读取能力

以下名称仅为逻辑能力标签，不是 API 路由或工具名。

### 3.1 Project / Repository Discovery

目的：在调用者已获授权的 Project scope 内发现 ProjC 管理的 Repository 与技术认知入口。

逻辑输出可包含 Project / Repository canonical identity、ProjC 实际提供的导航元数据、结果完整性/分页状态和来源修订（若提供方可证明）。

约束：
- Project scope 必须在 ProjC 服务端校验。
- 不得返回其他 Project 的 Repository 或以全局搜索旁路 scope。
- 当前候选不规定 Repository 字段、远端 URL、排序或分页格式。

### 3.2 Technical Object Discovery / Inventory

目的：发现当前 Project scope 内由 ProjC 拥有的技术 DomainObjects。

逻辑输出可包含 ProjC canonical object identity、对象类型及其 ProjC 定义的导航元数据、精确来源修订/commit 和内容定位（若提供）、集合完整性及 scope。

关键区分：
- ProjC inventory 是提供方的对象发现/读取能力，不等同于 Goal-chat 或 Explorer 的产品 membership。
- 任何 inventory 结果都不会自动成为 Explorer 成员；消费方 membership 策略必须由独立 Owner 接受的契约决定。
- 不得因 Subject activation、CUT、Project inventory 或 Product–Project association 自动推断 Explorer membership。
- 若 membership 契约未提供或读取不完整，消费方不得以全量 inventory 静默回填集合。

### 3.3 Technical Object Read

目的：读取指定 ProjC 技术对象的当前或精确历史内容。

逻辑结果必须保留 canonical object identity 和类型、ProjC 实际定义的对象内容、当前/历史修订语义、Git commit + 内容定位或等价精确来源，以及对象正式状态（仅当 ProjC 提供方已定义并能证明）。

约束：
- 不得由消费者推断对象类型、状态、修订或来源。
- 指定历史修订不可用时，不得静默退回当前内容。
- ProjC 未提供的字段必须表现为 unknown / not supplied，而不是从 PC、KB、旧数据库或前端示例补齐。
- Markdown/Git 内容存储格式和 Front Matter 仍由 ProjC 专属服务设计决定。

### 3.4 Relationship Read

目的：读取 ProjC 拥有的正式技术关系及其端点语义。

按关系子契约，逻辑结果需要保留关系 canonical identity 与精确修订、kind key 和不可变 kind-definition revision、端点角色与 canonical refs、Directed / Explicitly Undirected / Unknown、明确声明的 multiplicity 语义、aggregation/composition（仅在 ProjC 明确声明时）、正式状态、来源 commit/内容定位、结果完整性和 Project scope。

安全规则：
- 任一端点不可见、无权访问、缺失、退役、解析失败或可见性无法确认时，默认不返回整条关系。
- 调用方不得通过关系详情、来源节点、计数、筛选、搜索、排序、分页、缓存或错误差异推断受保护端点/关系存在性。
- ProjC 内部可保留诊断分类，但不得把内部失败分类暴露为调用方可枚举信号。
- PC 端点由 PC 独立定义/授权；ProjC 关系不复制 PC 内容，也不替 PC 执行授权。
- Goal-chat membership 是消费方过滤规则，不是 ProjC ACL；消费方如有 membership 限制，必须在任何外部可观察的聚合/排序/分页/缓存投影之前执行过滤。此处不把 P1-01 DRAFT 消费契约提升为 ProjC 服务授权规则。

### 3.5 Implementation Evidence / Git Provenance

目的：读取 ProjC 对象与关系实际提供的实现证据、Git 来源和协议引用。

约束：
- ProjC 可提供 Repository、路径、commit、对象定位、协议 ID 等精确来源信息，具体内容以 ProjC 服务设计为准。
- 环境相关绝对 URL 不属于认知内容；使用路由模式、协议 ID 或契约对象引用，环境绑定值属于部署配置。
- 实现证据不自动等同于产品使用语义；PC 负责 Product 层使用关系。
- Git history reference 不创建独立 Revision 领域对象。
- 不得把历史 projc.* schema/API 或旧数据库行当作新服务读取能力已存在的证据。

## 4. 授权、可见性与跨域引用

- ProjC 服务端独立验证 Tenant、调用者身份和 Project/Repository scope；默认拒绝未明确授权的读取。
- Product membership + 有效 Product–Project association 在 Owner 已批准的 Product-scoped 上下文中可构成关联 Project 资源访问条件；这不意味着 ProjC 可忽略服务端验证，也不授权未关联 Project。任何调用者 scope 传递必须遵循已批准的访问决策和实际身份契约。
- PC、KB、ProjC 的身份与授权模型不得因 Explorer 聚合而合并。机器身份是否可使用 Team 级凭据仍是单独 Owner 决策，不在本候选中放宽。
- 引用只表达身份/修订指针，不是 ACL；目标服务必须独立解析并授权。
- 关系返回不得扩大任一端点内容可见性。
- 缓存、索引、图投影和预取必须保留 Project scope 与授权边界；不得复用其他调用主体或其他 Project 的受保护数据。

## 5. 完整性、错误与一致性

以下是逻辑要求，不规定 wire error code：

| 情况 | 逻辑要求 |
|---|---|
| 完整成功 | 明确标识 Project scope、结果完整性和来源修订 |
| 空结果 | 仅当授权查询完整成功时，才可解释为该 scope 无匹配对象/关系 |
| Partial | 明确标记 partial；不能声称对象集合或关系图完整 |
| Unavailable / timeout | 明确标记不可用；不能由其他领域或旧缓存伪装为当前权威结果 |
| Forbidden | ProjC 服务端拒绝；不得用关系、已知 ref、PC/KB 摘要或缓存绕过 |
| Not found / stale revision | 具体外部错误区分由 ProjC 安全契约决定；指定历史修订不得静默回退 |
| Endpoint unresolved / not visible | 对关系调用方统一采用默认整条关系不返回；不暴露内部失败类别 |
| Unknown semantic field | 显式标记未知/未提供，不猜测方向、基数、kind 或状态 |

其他约束：
- 不承诺 PC、KB、ProjC 的跨服务原子快照或全局 revision。
- 不承诺全局 freshness SLA；每个来源服务的时间语义必须单独标注。
- 不得将聚合刷新时间冒充 ProjC 内容提交时间。
- 搜索/图投影/缓存的 freshness、分页、快照、超时、重试和失效语义仍由 ProjC 与消费方后续契约决定。

## 6. 与 Cognition Explorer 的映射

| Explorer 视图 | ProjC 读取能力 | 约束 |
|---|---|---|
| Overview | Project/Repository 技术认知摘要、最近 ProjC 更新引用 | 每项保留 ProjC 来源域、对象身份、精确修订；缺失修订不得合成 |
| PC Explorer | 仅通过 PC 提供的类型化引用呈现 ProjC 端点 | PC 不复制 ProjC 对象；ProjC 端点详情由 ProjC 授权读取 |
| ProjC Explorer | Project/Repository discovery、object discovery/detail、relationship read、Git provenance | 仅展示消费方已授权且 membership 策略允许的对象；端点可见性与 membership 双门槛独立 |
| KB Explorer | 不直接读取 ProjC 权威内容 | KB Document 可解释/引用 ProjC，但不成为 ProjC 事实权威 |

## 7. 未决事项与实施前置

以下事项保持开放，不因本候选交付而关闭：

| ID | 未决事项 | 责任方 | 阻塞范围 |
|---|---|---|---|
| PCJ-R-01 | DomainObject 类型/分类与关系 kind 注册表共同演进 | ProjC | 对象/关系读取 |
| PCJ-R-02 | DomainObject 稳定身份、跨 Project 唯一性与精确修订编码 | ProjC | discovery/detail/provenance |
| PCJ-R-03 | DomainObject Markdown/Git 文件格式、Front Matter、目录和投影 | ProjC | 规范内容读取 |
| PCJ-R-04 | 公开服务、SDK、共享组件、第三方组件采用及部署基础设施的对象表示 | ProjC | 技术能力/证据读取 |
| PCJ-R-05 | 关系 kind 初始集合、端点角色/方向、二元/多元范围 | ProjC | relationship read |
| PCJ-R-06 | multiplicity、aggregation/composition 语义与不可变定义修订 | ProjC | relationship semantics |
| PCJ-R-07 | PC 端点引用、Product scope、修订 pin 和跨 Tenant 授权协调 | ProjC + PC | cross-domain relationship |
| PCJ-R-08 | 端点解析、外部统一隐藏、内部诊断/审计和一致性语义 | ProjC + PC + AI-PM security | relationship visibility |
| PCJ-R-09 | Project/Repository discovery、对象查询过滤/排序/分页/完整性 | ProjC | discovery/inventory |
| PCJ-R-10 | 当前/历史/退役对象语义与 Git provenance 保证 | ProjC | detail/history |
| PCJ-R-11 | 认证传播、缓存隔离、freshness、错误、重试及观测语义 | ProjC + AI-PM | service integration |
| PCJ-R-12 | Goal-chat membership 来源、生命周期、组合规则与跨 Project 去重 | AI-PM / Goal-chat Owner | Explorer consumer membership；不是 ProjC ACL |
| PCJ-R-13 | ProjC 服务设计任务的建立、编号和激活 | Owner | 完整 ProjC V1 服务设计；本文不替代该任务 |

## 8. 明确非目标与授权边界

本文不定义或授权 ProjC DomainObject/Service 对象物理 schema、数据库表、迁移或代码类型；HTTP/RPC/MCP 路由、DTO、JSON Schema、token、错误码或协议冻结；Idevance/congition 服务实现、测试、部署、迁移或生产数据操作；任何 KB/PC canonical content 写入；CUT 创建、确认、分发、消费或终态回调；Explorer 前端实现、发布或部署；将历史 ProjC 18 表模型或旧 projc.* API 直接移植。

未来跨服务线路必须按 /protocol/ 建立并评审对应协议草案；当前 IVP-PROJC-SERVICE-001 只是预留位置，不是已批准/可调用协议。

## 9. 验收矩阵

| # | 检查项 | 通过条件 |
|---|---|---|
| P1 | ProjC 权威边界 | DomainObject/技术关系由 ProjC 唯一拥有；PC 只引用 |
| P2 | Project scope | 服务端强制授权 Project/Repository scope；不隐式跨 Project |
| P3 | Inventory vs membership | ProjC inventory 不自动成为 Explorer membership |
| P4 | 对象身份/修订 | canonical identity、精确修订与 Git 来源可追溯；缺失不合成 |
| P5 | 关系语义 | 严格遵循 ProjC 关系子契约；未知语义不猜测 |
| P6 | 端点防泄露 | 任一端点不可见/不确定时整条关系默认不返回 |
| P7 | 跨域引用 | 引用不转移权威或授权；目标服务独立解析 |
| P8 | 完整性/失败 | 空、partial、unavailable、forbidden 语义不混淆 |
| P9 | 只读边界 | 不暴露写入、审批、发布或 CUT 生命周期能力 |
| P10 | 不冻结线路 | 不把逻辑能力标签变成 API/DTO/Schema/Protocol |

## 10. 来源与版本记录

- Idevance/dev-ai-om：DEV-决策-015 @ blob 8122b405b130209963586a1a7892871b0fad9989；ProjC 服务设计输入候选 @ blob 53e3b089b14c35b40f95451da0e50a7e87fe304a；ProjC 关系子契约 @ blob aad3865cf686e16ce208663f872fccb8dbf9b1e5；Explorer D1 V0.2 @ blob 3ed4e5713b4060f16e76492e1b73c813d90eddd1。
- Idevance/congition clean rewrite baseline 目前仅有 cognition-fs；具体 source HEAD 必须在后续 dispatch/readiness gate 重新核验。
- 未进行数据库访问、代码实现、API 运行时验证或生产数据读取。
- 2026-12-23 V0.1：在 DEV-TASK-122 范围内形成 ProjC 逻辑读取契约候选；完整 ProjC V1 服务设计任务仍须 Owner 单独决定，所有开放事项保持开放。
