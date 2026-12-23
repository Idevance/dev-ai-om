# HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1

- 契约 ID：`HCI-01-DO-MEMBERSHIP-001`
- 状态：**DRAFT — 逻辑服务契约候选；待独立评审与 Owner 接受**
- 版本：`0.1`
- 日期：2026-12-23
- 领域负责人：AI-PM / Goal-chat（Subject activation、Explorer membership 纳入策略与集合编排）；ProjC（技术 DomainObject 身份、定义、正式修订与技术关系）
- 关联任务：[DEV-TASK-120](../开发/任务/DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md)、[DEV-TASK-123](../开发/任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md)
- 上位决策：[IV-COG-REWRITE-001](../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)、[Cognition Explorer V1 只读读取契约 V0.2](Cognition-Explorer-V1-只读读取契约候选-V0.2.md)、[Domain Context 数据契约 V0.1](HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md)
- 实现状态：**NOT IMPLEMENTED；本文不冻结 HTTP/API/DTO，也不授权实现**

## 1. 目的

定义 Goal-chat Domain Object Explorer 的统一对象集合成员语义。按当前已接受的产品设计，单独切换 Subject 不得改变已解析的对象节点集合；Subject activation 作为独立的 AI-PM 关系/视图状态叠加到该集合上。若未来另有经 Owner 明确授权的 membership 事件，集合变化必须归因于该独立事件，而不能被定义为 Subject 切换或 activation 的隐式副作用。

本契约只定义逻辑职责和可观察语义，不规定线路、路由、字段命名、数据库表或部署拓扑。

## 2. 权威边界

1. **ProjC 是技术 DomainObject 身份、定义、正式修订及技术关系的唯一权威。**
2. Goal-chat / AI-PM 拥有 Subject 与 DomainObject 之间的 activation 关系、Goal-chat membership 纳入策略及对象集合读取编排；membership 策略须经 Owner 明确决定，不得复制或重新定义 ProjC 对象事实。
3. KB 文档可以引用 ProjC 对象，但 KB 不是 DomainObject 注册表。
4. PC 拥有 Product 语义；PC 对象不是本 Explorer 技术 DomainObject 节点集合的并列成员来源。PC 与 ProjC 的跨域关系仍按各自所有权解析。
5. 前端只消费 AI-PM/服务提供的只读结果，不直接读取 Git、数据库、ProjC 工作树或 cognition-fs。

## 3. 集合成员资格与 Goal-chat 视图

本契约要求同一 Goal-chat 内的 Explorer 在**仅切换当前 Subject、且没有独立 membership 事件发生**时保持其**已确定成员集合**稳定。当前来源证据和已接受的产品设计尚未决定该集合由什么规则纳入成员，因此本版本**不指定成员来源，也不把任何候选策略写成默认规则**。任何候选纳入策略若会使 Subject 切换本身改变集合，均与当前已接受的产品不变量冲突，不能在不修订产品设计和本节不变量的情况下被选用。

必须区分三个概念：

1. **ProjC 对象事实**：对象身份、定义、正式修订、对象类型及其权威可见性由 ProjC 拥有。
2. **Goal-chat Explorer membership**：某个技术 DomainObject 是否被纳入特定 Goal-chat 的 Explorer 集合。这是消费侧集合纳入策略，不能仅从 ProjC 对象存在这一事实推导。
3. **Subject activation**：AI-PM/Goal-chat 拥有的 Subject 与对象之间的独立关系。除非 Owner 另行明确批准成员策略，否则 activation 本身既不自动创建成员资格，也不作为统一集合的完整来源。

因此，当前唯一确定的不变量是：**Subject 切换和 Subject activation 状态变化本身不得创建、移除或改变已解析的 Goal-chat membership；membership 的建立、变化和完整性必须来自一个明确、经 Owner 接受的成员来源规则。若独立 membership 事件与 Subject 切换同时发生，集合变化必须由该事件单独解释，不得归因于切换动作。**

### 3.1 Project scope 是授权边界，不是成员规则

- Project-scoped Goal-chat：使用服务端已授权的 Project scope 作为可查询边界；scope 内的所有对象是否自动成为成员，仍待 Owner 决定。
- Product-scoped Goal-chat：只能使用 AI-PM 现有权威上下文解析出的 Project scope 集合；不能由前端根据 Product–Project 链接自行扩展。Product–Project 关联本身不是 ACL，读取仍须先通过服务端 Tenant/Team/主体授权。
- 若 Goal-chat 上下文不能确定有效 Project scope，必须明确返回 scope 不完整/不可用；不得退化为全 ProjC 仓库扫描或使用 Subject active refs 猜测范围。
- 多 Project 并集的 scope 解析规则必须与 AI-PM 已批准的授权/上下文契约保持一致；scope 仅限制可访问范围，不决定该范围内哪些对象成为 Explorer 成员。

### 3.2 ProjC 对象事实与成员纳入策略分离

ProjC 是技术 DomainObject 身份、定义、正式修订及其权威可见性的唯一来源。ProjC 可以在经授权 Project scope 内提供对象发现/清单能力，但该清单**不因此自动等同于 Goal-chat Explorer membership**。

Goal-chat membership 必须由独立、明确的纳入规则决定。可供 Owner 比较的策略例子包括（仅列为候选，不表示推荐或已批准）：

- 显式 Goal-chat membership：用户或受控工作流将对象加入/移出特定 Goal-chat；
- Project inventory 默认纳入：授权 Project 内满足规则的 ProjC 对象默认全部纳入；
- Subject/CUT 驱动纳入：**与当前已接受的 Subject 切换/activation 不改变对象集合不变量冲突，不属于本版本可直接选择的策略。** 若 Owner 未来希望允许 CUT 相关事件改变 membership，必须把它定义为独立、显式授权的 membership 事件（不得由 Subject 激活/取消激活自动触发），并同步修订本契约及 Explorer 产品设计；
- 其他由 Owner 明确选择的纳入策略。

无论最终选择何种策略，后续契约必须明确：成员创建/加入来源、移除与归档、Project scope 增删/变更时的重算或保留规则、跨 Project 同一对象去重与来源归属、无 Subject activation 对象的可见性、成员集合完整性，以及 canonical ref 的稳定性。不得用「曾经激活过」作为隐式成员资格规则。

在 Owner 决定并完成契约修订前，本候选不声称全量 Project inventory、显式加入或其他来源已被选定，也不授权实现成员存储或生产 API。


### 3.3 Explorer canonical identity 与 DEV-TASK-119 通用引用命名空间的边界

本 Explorer 的技术 DomainObject identity 遵循上位 View Model 契约：

- `authority` 固定为 `PROJC`；canonical ref 文本形式为全小写 `projc/<object_type>/<object_id>`。
- `object_type` 与 `object_id` 是 ProjC 提供的稳定、不透明身份分量；消费者不得自行改写、大小写折叠 object ID 或从标题/路径推导 ID。
- canonical ref 的 authority 前缀是身份命名空间，不等于服务当前是否已连接或可解析。ProjC 暂不可用时，仍保留 `projc/...` identity，并按 availability / integrity 如实呈现，不回退到其他 authority。
- DEV-TASK-119 Domain Context 的 `authority` 注册表是更宽泛的通用引用/解析命名空间；其中 `delivery/...` 可供 Goal-chat Domain Context 的其他用途读取，但不因此成为本 Explorer 的技术 DomainObject 成员。不得把 `delivery/...` 静默转换为 `projc/...`，也不得把它与 ProjC ref 合并。
- `tenant`、Goal-chat、Subject 与 Project scope 是授权/读取上下文，不拼入 canonical ref；任何跨 Tenant 合并一律禁止。服务端必须在授权上下文内解析 ref。
- 多 Project 去重仅可在 ProjC 提供方证明两个来源指向同一稳定 ProjC identity 时执行。相同 object ID 字符串本身不足以证明跨 Project 同一对象；若 ProjC identity scope / uniqueness 尚未定义或无法证明，必须保留为不同或 unresolved 来源，不得合并。

该规则解决消费者侧的 authority 枚举冲突，但不虚构 ProjC 全局 ID 唯一性、服务可用性或跨 Project 去重能力；后者仍是 M-02/M-08 的提供方阻塞项。

## 4. Subject activation 叠加

- activation 是 AI-PM/Goal-chat 所有的关系，不是 ProjC DomainObject 的生命周期或属性。
- 当前 Subject 的 activation 快照是独立状态叠加，不决定成员资格，也不创建、移除或过滤对象成员集合。
- 按当前已接受的产品设计，Subject activation / deactivation 不得作为 membership 触发条件。若 Owner 未来决定改变这一产品不变量，必须先显式修订本契约 §1/§3/§8 及 Explorer 产品设计，再另行授权后续实现；不能仅通过从 §3.2 候选清单中选择一项来隐式改变既有决定。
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
2. 每个对象必须保留 `PROJC` canonical identity（`projc/<object_type>/<object_id>`）、所属 Project 和 ProjC 提供的精确来源修订/定位；无法提供时明确标注缺失，不合成版本。`delivery/...` 等 DEV-TASK-119 通用引用不属于本 Explorer membership。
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
| 同一 Goal-chat 仅切换 Subject（无独立 membership 事件） | 对象 canonical ref 集合不变；activation 变化不改变 membership |
| 两个 Subject 对同一对象状态不同 | 节点只出现一次，各 Subject activation 独立 |
| 对象未被任何 Subject 激活 | 是否保留由 Owner 接受的 membership 策略决定；不得仅因 ProjC 对象存在而推断纳入 |
| 当前 Subject activation 通道失败 | 集合仍可独立呈现；activation 显示 Unknown/Unavailable |
| 成员来源读取 partial | 已知成员可显示，但不得将缺失对象判为不属于集合；显示集合不完整 |
| 成员来源读取 unavailable | 不以 active refs、KB/PC、全量 ProjC inventory 或 fixture 回填；显示集合级不可用 |
| Product-scoped Goal-chat | scope 由服务端授权上下文解析；Product–Project 链接不单独授予访问权 |
| 同一对象被多个 Subject 激活 | 若该对象已是成员，canonical ref 只出现一次；各 Subject activation 独立 |
| 关系任一端点不属于当前 Goal-chat 已解析 membership 集合（即使该端点对调用主体可见、可解析，且该关系已由 ProjC 返回） | Explorer 隐藏整条关系；不创建悬空边/占位端点。**逻辑不泄露不变量**：消费侧 membership 过滤必须发生在任何外部可观察的选择、聚合、排序、分页、缓存/投影或呈现结果可能揭示被隐藏关系之前；被隐藏关系及其非成员端点不得经由关系详情、由关系派生的节点详情、计数、筛选、搜索结果，分页总数、页边界、游标/续接行为、空页模式、排序/排名效应，关系元数据、摘要、分面、徽标、标签或其他聚合/派生输出，以及缓存键、缓存复用或过期缓存投影（以其可能使被隐藏关系变得可观察为限）而可被观察。该过滤是 Goal-chat/Explorer 消费侧呈现规则，不是 ProjC 授权规则：不要求 ProjC 接收 Goal-chat membership，不改变 ProjC 关系权威，membership 不作为 ACL。P1-02 的提供方端点授权/可见性门槛独立适用：任一端点不可见、无权访问、缺失、已退役、解析失败或可见性无法确认时，ProjC 不返回该关系；即使 ProjC 返回了关系，仍须通过上述消费方门槛。两类条件必须同时满足。本行只陈述该逻辑不变量，不规定 HTTP/API/DTO/schema、数据库、游标、缓存实现或时序协议 |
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
| M-07 | Goal-chat Explorer membership 的权威来源/纳入策略及成员生命周期（加入、移除、归档、scope 变化、无 Subject activation 对象） | AI-PM + Owner；ProjC 提供对象事实 | 比较显式 membership、Project inventory 默认纳入、Subject/CUT 驱动等候选；由 Owner 明确选择并修订本契约后才可冻结 |
| M-08 | ProjC object identity 的唯一性作用域，以及跨 Project 同一 canonical object 的去重、归属及 membership 聚合规则 | ProjC（身份唯一性证明）+ AI-PM（消费侧聚合） | 明确 object ID 是全局唯一还是 Project-scoped；只有提供方证明同一稳定 ProjC identity 时才跨 Project 去重；不得仅因 object ID 字符串相同而合并，不得丢失来源 Project 或扩大授权范围 |
| M-09 | Goal-chat membership 与 ProjC 关系端点的组合呈现规则（特别是“对调用主体可见但不属于当前 Goal-chat membership”的端点），以及是否允许任何非默认的关系表示例外（例如仅显示成员侧摘要或徽标） | AI-PM + Owner；ProjC 提供关系端点事实 | **待 Owner 决定。** 候选默认（保守规则，见 §8）：任一端点不属于当前 membership 时，Explorer 隐藏整条关系，且不以详情、计数、筛选、搜索、分页/元数据或占位方式呈现。Owner 必须在契约接受前明确确认该默认，或选择替代策略；任何例外必须先完成安全/隐私影响审查，证明不泄露非成员端点或关系存在性，并获 Owner 明确接受后方可启用——不得由消费方、实现或契约修订自行启用。该组合规则与最终 membership 来源（M-07）均保持待决。P1-02 的端点授权/可见性谓词独立适用，不能替代 membership 判断；membership 过滤不是 ProjC ACL |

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

本契约目前只确定 membership 与 ProjC 对象事实、Subject activation 的职责分离；成员纳入策略仍待 Owner 决策，M-01…M-09 尚未关闭。本文不是独立评审结论，不代表 Owner 接受，不是 API 冻结或实现授权。

## 12. 版本记录

- 2026-12-23 V0.1：首次形成统一集合成员逻辑候选；明确 ProjC 对象权威、Goal-chat scope 与 Subject activation 分离、完整性/Unknown 语义、只读边界及实现前置问题。
- 2026-12-23 V0.1 修订：依据 DEV-REVIEW-080 作者侧审查，撤销「授权 Project scope 内全量 ProjC 对象自动成为成员」的默认规则；将 membership 纳入策略、生命周期和跨 Project 去重列为 Owner 待决，不改变 ProjC 对象事实权威。

- 2026-12-23 V0.1 修订：针对 DEV-REVIEW-079 F-02，明确 Explorer 的 canonical identity 仅使用 `PROJC` / `projc/...`；将 DEV-TASK-119 的通用 `delivery/...` 引用命名空间与 Explorer 技术 DomainObject membership 分离；跨 Project identity 唯一性仍待 ProjC 提供方证明（M-08），未假设全局 ID 唯一。
- 2026-12-23 V0.1 修订（DEV-REVIEW-080 IR-01/IR-02，作者侧有界整改，NOT INDEPENDENT）：明确 Subject 切换/activation 本身不改变 membership；将 Subject/CUT 驱动纳入标记为与当前产品不变量冲突，未来如变更须同步修订产品设计；明确任一关系端点不属于 Goal-chat membership 时 Explorer 隐藏整条关系，并新增 M-09 要求 Owner 接受前确认 membership × relation 组合规则。
- 2026-12-23 V0.1 修订（DEV-TASK-125；DEV-REVIEW-080 IR-02 消费侧关系过滤防旁路补充；执行会话交付，待定向复核）：明确 ProjC 提供方可见性门槛与 Goal-chat 消费方 membership 门槛是两个独立且须同时满足的门槛；将消费侧整条关系隐藏的不泄露要求显式扩展到分页总数/页边界/游标/空页、排序/排名、关系元数据/摘要/分面/徽标/标签及缓存键/缓存复用/过期缓存投影，并声明 membership 过滤是消费侧呈现规则而非 ProjC 授权规则；M-09 补记例外前置条件（安全/隐私影响审查 + Owner 明确接受）并保持待决。本次仅改动 §8 关系行、M-09 与本版本记录；未改动 IR-01 文字，未改动 P1-02。
