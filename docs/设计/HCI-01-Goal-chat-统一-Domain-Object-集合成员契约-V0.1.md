# HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1

- 契约 ID：`HCI-01-DO-MEMBERSHIP-001`
- 状态：**DRAFT — 逻辑服务契约候选；待独立评审与 Owner 接受**
- 版本：`0.1`
- 日期：2026-12-23
- 领域负责人：AI-PM（Goal-chat Subject 激活与 Explorer 组合）；ProjC（技术 DomainObject 身份、内容与集合成员）
- 关联任务：[DEV-TASK-120](../开发/任务/DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md)、[DEV-TASK-123](../开发/任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md)
- 上位决策：[IV-COG-REWRITE-001](../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)、[Cognition Explorer V1 只读读取契约 V0.2](Cognition-Explorer-V1-只读读取契约候选-V0.2.md)、[Domain Context 数据契约 V0.1](HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md)
- 实现状态：**NOT IMPLEMENTED；本文不冻结 HTTP/API/DTO，也不授权实现**

## 1. 目的

定义 Goal-chat Domain Object Explorer 的统一对象集合成员语义，使对象节点集合不随 Subject 切换而改变；Subject activation 作为独立的 AI-PM 关系/视图状态叠加到该集合上。

本契约只定义逻辑职责和可观察语义，不规定线路、路由、字段命名、数据库表或部署拓扑。

## 2. 权威边界

1. **ProjC 是技术 DomainObject 身份、定义、正式修订及技术关系的唯一权威。**
2. Goal-chat / AI-PM 拥有 Subject 与 DomainObject 之间的 activation 关系，以及 Goal-chat 对象集合的读取编排；不得复制或重新定义 ProjC 对象事实。
3. KB 文档可以引用 ProjC 对象，但 KB 不是 DomainObject 注册表。
4. PC 拥有 Product 语义；PC 对象不是本 Explorer 技术 DomainObject 节点集合的并列成员来源。PC 与 ProjC 的跨域关系仍按各自所有权解析。
5. 前端只消费 AI-PM/服务提供的只读结果，不直接读取 Git、数据库、ProjC 工作树或 cognition-fs。

## 3. 集合定义

对一个经过服务端授权的 Goal-chat 读取上下文，Explorer 的逻辑成员集合为：

**在该 Goal-chat 的有效 Project scope 集合内，由 ProjC 权威登记且可供该调用主体读取的技术 DomainObjects 的并集。**

该集合具有以下不变量：

- 集合成员资格由 ProjC 对象权威与 Goal-chat 已授权 Project scope 决定，不由当前 Subject 的 active refs 决定。
- 切换 Subject、切换回此前 Subject、创建/删除 activation 记录，不改变集合成员身份。
- 同一 ProjC canonical object ref 在集合中最多出现一次；跨 Project 的对象身份必须保持可区分。
- 不因对象被当前 Subject 激活而创建对象；不因未被任何 Subject 激活而移除对象。
- 不从 cognition_digest、LLM 推断、KB 文档、PC 对象或 HTML fixture 推导正式 DomainObject。
- 未经 ProjC 权威提供的对象类型、对象状态、关系或修订不得由 AI-PM/前端补造。

### 3.1 Project scope

- Project-scoped Goal-chat：使用其服务端已授权的 Project scope。
- Product-scoped Goal-chat：只能使用 AI-PM 现有权威上下文解析出的 Project scope 集合；不能由前端根据 Product–Project 链接自行扩展。Product–Project 关联本身不是 ACL，读取仍须先通过服务端 Tenant/Team/主体授权。
- 若 Goal-chat 上下文不能确定有效 Project scope，必须明确返回 scope 不完整/不可用；不得退化为全 ProjC 仓库扫描或使用 Subject active refs 猜测范围。
- 多 Project 并集的具体 scope 解析规则必须与 AI-PM 已批准的授权/上下文契约保持一致；本文不新增权限。

### 3.2 ProjC 成员资格

ProjC 提供方应能在指定 Project scope 下表达其正式 DomainObject 集合及集合完整性。其规范内容权威仍为 ProjC 自有 Markdown/Git；数据库、索引、缓存或图投影只能作为可重建读取投影，必须可追溯到 ProjC 对象身份和精确来源修订。

旧 ProjC V1 基线列出的 `repository`、`tech_stack`、`repository_module` 是历史模型证据，不自动冻结为新重写的完整对象类型注册表。新服务对象类型与正式状态由 ProjC 专属设计另行确定。

## 4. Subject activation 叠加

- activation 是 AI-PM/Goal-chat 所有的关系，不是 ProjC DomainObject 的生命周期或属性。
- 当前 Subject 的 activation 快照只决定该 Subject 的状态呈现；不得反向过滤对象成员集合。
- 同一对象可被多个 Subject 独立激活；一条 Subject 的激活/取消激活不得传播到其他 Subject。
- 当前 Subject 的完整 activation 结果可标示 Active / Inactive；若 activation 通道不可用或不完整，则呈现 Unknown / Unavailable，而不是推断 Inactive。
- “其他 Subject 已激活”或“所有 Subject 均未激活”等跨 Subject 摘要，只有在 AI-PM 能证明其覆盖了该 Goal-chat 的完整 Subject 集合和完整 activation 数据时才可提供。部分数据不得被解释为全局 Inactive；覆盖不完整时必须保持 Unknown/Unavailable。
- 跨 Subject 摘要是独立的 AI-PM 视图数据，不改变 ProjC 对象成员资格，也不得成为新的全局领域权威。

## 5. 完整性、来源与一致性语义

提供方/组合层至少需要在逻辑上区分：

- **complete**：所声明 scope 的对象集合已完整读取；
- **partial**：已返回部分对象，但明确知道覆盖不完整；
- **unavailable**：无法取得可用集合；
- **unknown**：无法证明完整性或来源状态。

以上是逻辑语义标签，不是冻结的 DTO 枚举或线路字段。精确表示、分页游标、快照令牌、错误模型与刷新策略仍 TBD。

约束：

1. 缺失对象只有在完整集合读取成功时，才可解释为不属于该集合；partial/unavailable/unknown 下不得推断不存在。
2. 每个对象必须保留 ProjC canonical identity、所属 Project 和 ProjC 提供的精确来源修订/定位；无法提供时明确标注缺失，不合成版本。
3. 多 Project 组合不承诺跨 Project 原子快照；每个来源片段保留各自来源/修订和完整性。
4. 同一对象在重复请求或 Subject 切换中保持相同 canonical identity；显示名称、布局坐标、选择态不是身份。
5. 读取拒绝不得通过缓存、副本、关系引用或其他 Subject 的数据绕过。

## 6. 与现有能力的边界

- DEV-TASK-119 的现有 Subject domain-object 列表以该 Subject 的 active refs 为入口；它不等价于本契约定义的统一集合。
- 该 Subject-scoped activation 读取可以继续作为独立叠加通道，但不能被标记为统一集合的权威来源。
- 当前 Cognition Explorer 逻辑读取边界已由 DEV-TASK-120 V0.2 接受；该接受不表示 ProjC 集合读取 API 已存在。
- 当前 `Idevance/congition` 是 clean rewrite skeleton，不能宣称已有生产 ProjC inventory/read API。
- 本契约不新增 KB/PC/ProjC 全局聚合服务、不引入第四认知权威，也不把关系投影/搜索索引提升为权威。

## 7. 只读与安全

- 查询始终由服务端依据 Tenant、Team、Goal-chat 和有效 Project scope 执行授权；对象 ref、Product–Project 关系或 ProjC 关系都不是访问凭据。
- Explorer 不提供创建、修改、删除、审批、发布或 CUT 确认/派发能力。
- 任何正式认知变更仍通过用户确认 CUT 分发；ProjC 独立决定是否接收，并保留其正式人类治理/发布关口。
- AI-PM 不预先筛选 CUT 目标；本只读契约不改变 CUT 全量分发语义。

## 8. 验收矩阵

| 场景 | 预期 |
|---|---|
| 同一 Goal-chat 切换 Subject | 对象 canonical ref 集合不变 |
| 两个 Subject 对同一对象状态不同 | 节点只出现一次，各 Subject activation 独立 |
| 对象未被任何 Subject 激活 | 只要 ProjC 集合完整且对象属于 scope，仍保留节点 |
| 当前 Subject activation 通道失败 | 集合仍可独立呈现；activation 显示 Unknown/Unavailable |
| ProjC 集合读取 partial | 已知对象可显示，但不得将缺失对象判为不存在或 Inactive |
| ProjC 集合读取 unavailable | 不以 active refs、KB/PC 或 fixture 回填 |
| Product-scoped Goal-chat | scope 由服务端授权上下文解析；Product–Project 链接不单独授予访问权 |
| 同一对象来自多个 Subject | canonical ref 去重；不得复制节点 |
| 关系指向集合外/不可读对象 | 不伪造节点；按 P1-02 的端点可见性规则处理 |
| 对象身份/修订缺失 | 明确缺失，不合成 canonical ref 或版本 |

## 9. 未决事项（实现前阻塞）

| ID | 未决事项 | 责任方 | 处理要求 |
|---|---|---|---|
| M-01 | Product-scoped Goal-chat 的 Project scope 集合是否以及如何支持多 Project | AI-PM | 依据当前 Goal-chat 授权上下文/业务模型作出明确决定 |
| M-02 | ProjC 新重写的对象类型注册表、对象正式状态与退役可见性 | ProjC | 由 ProjC 服务设计定义；旧分类表仅作历史证据 |
| M-03 | ProjC 集合读取完整性、分页、快照/修订与 freshness 语义 | ProjC + AI-PM 消费方 | 提供方定义并由消费者审查；不在本候选冻结线路 |
| M-04 | 跨 Subject activation 完整摘要的读取来源与覆盖证明 | AI-PM | 与 Subject 集合读取/授权边界协调；不完整时保持 Unknown |
| M-05 | 认证传播、服务身份、错误、超时与重试 | AI-PM + ProjC | 依据未来批准的服务协议另行设计；当前不得猜测 |
| M-06 | Git/Markdown 规范内容到 ProjC 读取投影的权威恢复/一致性 | ProjC | 先解决 ProjC Markdown/Git 权威迁移设计；投影不得成为双主权威 |

## 10. 明确非目标与授权边界

本文不定义或授权：

- HTTP 路由、REST 方法、DTO 字段、JSON Schema、数据库表/索引、事件主题、MCP 工具或服务部署拓扑；
- 修改 DEV-TASK-119 已实现的后端代码、迁移或 API；
- 修改 ProjC/PC/KB 权威 Markdown、Git 或数据库；
- 冻结/修改 CUT 线路协议，创建、确认、分发或消费 CUT；
- 前端实现、PR #13 合并、Workspace 集成或发布。

后续若需跨独立服务通信，必须先依据中央 Protocol Registry 为提供方契约建立/修订协议草案并完成审查；当前协议目录中的 `IVP-PROJC-SERVICE-001` 仍只是未来位置预留，不是可调用 API。

## 11. 来源与状态披露

已核对的中央来源：

- `Idevance/dev-ai-om`：IV-COG-REWRITE-001 blob `f44c50c93293623b176205a1cb29bfe6253b12e5`。
- ProjC 历史数据模型/治理基线 blob `1a58e5bf2bdf75b5549b431b80f02c54817da1b8`；其明确要求不得将旧 schema/API 直接视为新重写契约。
- Cognition Explorer V1 只读逻辑读取候选 V0.2：Owner 已接受；不冻结 API。
- DEV-TASK-119 / Domain Context V0.1：Subject active-only 列表和 activation 读取；`relations` 未提供。
- `Idevance/congition` README 与 AGENTS：clean rewrite skeleton；服务设计与 API 未建立；项目级设计只维护于 dev-ai-om。
- `Idevance/dev-ai-om/protocol/catalog/README.md`：`IVP-PROJC-SERVICE-001` 为未来位置预留。

本契约的 P1-01 逻辑语义已形成候选；M-01…M-06 尚未关闭。本文不是独立评审结论，不代表 Owner 接受，不是 API 冻结或实现授权。

## 12. 版本记录

- 2026-12-23 V0.1：首次形成统一集合成员逻辑候选；明确 ProjC 对象权威、Goal-chat scope 与 Subject activation 分离、完整性/Unknown 语义、只读边界及实现前置问题。
