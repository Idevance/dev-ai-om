# Cognition Explorer V1 — 读取聚合与身份传播候选 V0.1

- 文档 ID：COGNITION-EXPLORER-AGGREGATION-001
- 日期：2026-12-23
- 状态：**DRAFT — DEV-TASK-122 分析/决策候选；待独立评审与 Owner 决定**
- 关联任务：[DEV-TASK-122](../开发/任务/DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md)
- 消费方逻辑基线：[Cognition Explorer V1 D1 V0.2](../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)，Owner 已接受
- 访问决策：[IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)
- 状态：不冻结 API/DTO/Schema/Protocol，不授权实现

> 本文基于 2026-12-23 当前默认分支源码分析聚合位置。它提出候选决策，不把 legacy Cognition API/页面当作新 Explorer 的实现基础，也不把 pc-catalog 误认为 PC 服务。

## 1. 结论摘要

**推荐候选：由 AI-PM 后端承担只读读取组合（read composition / BFF），由 KB、PC、ProjC 各自服务提供权威读取能力；前端只调用 AI-PM 面向 Explorer 的只读入口。**

推荐分层：
- pm-api：认证后的 Explorer 只读入口和薄 HTTP 适配；
- pm-application：Overview/Explorer 读取组合用例、来源保留和 partial availability 规则；
- pm-infrastructure：未来按已批准 Protocol 实现 KB/PC/ProjC 提供方客户端；
- KB / PC / ProjC：各自拥有内容、读取语义、scope 授权、精确修订和领域状态。

AI-PM 组合层只编排读取，不成为第四认知权威，不建立共享 DomainObject schema、全局生命周期或全局 revision。任何服务都不能代替另一个服务补数据或绕过其拒绝。

## 2. 2026-12-23 源码现状核验

| 仓库 | 当前默认分支 / HEAD | 核验结果 | 对 Explorer 的含义 |
|---|---|---|---|
| Idevance/congition | main @ 4cfb019dc68e16a24d22d857da4e26b599bd5d46 | 相对旧基线 3cb4b9b8 前进 3 commits；新增 pc-catalog 内容模型库，仍只有 cognition-fs + pc-catalog，没有 KB/PC/ProjC 服务 API | 没有可供 Explorer 调用的 provider read API |
| Idevance/ai-pm | master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26 | 相对旧基线 82529535 前进 1 commit；变更仅 AGENTS.md，记录 IV-ACCESS-001 Product membership + Product–Project association 访问规则 | 有新的授权规范，但不能据此声称现有代码已实现 |
| Idevance/ai-pm-frontend | main @ 2d0967860f4d5982a134b0fac0f8cae438e243ff | 相对旧基线 d3ae5f0a 前进 24 commits；主要为 Runner/SEM 页面、导航、主题和 AI interaction 变更；旧 Cognition 页面/API 仍存在 | 当前页面不是四视图 Explorer，也不是只读页面 |

### 2.1 congition

- 当前 main 4cfb019d 相对 3cb4b9b8 的 3 个提交新增 DEV-TASK-127 的 pc-catalog 内容模型库和相关 Cargo/fixture/test 文件。
- crates/pc-catalog/src/lib.rs 明确说明它不是 PC service，不处理 CUT，不提供服务/API；其职责是共享能力目录内容模型、验证和读取适配。
- cognition-fs 是服务内部文件操作适配器，不是 Explorer API。
- README / AGENTS 明确：当前初始 skeleton 尚未建立服务代码、数据库 schema、migration、API 或部署拓扑。
- 因此 pc-catalog 不解除 DEV-TASK-121 的 provider API blocker，也不能作为 PC Explorer API。

### 2.2 ai-pm

- 当前 master 277ff0b1 相对 82529535 的唯一提交修改 AGENTS.md，记录 IV-ACCESS-001：有效 Product Member + 目标 Project 与 Product 有效关联，是 Product 上下文中访问该关联 Project 资源的充分条件；不得额外要求 Project membership。
- 现有 apps/pm-api/src/pm_cognition.rs 是历史 S01-04 AI-PM Project Cognition 管线，包含旧 cognition overview、人工启动 run、逐项 decision 和 active knowledge 路由。
- 其中存在 POST run / POST decision 等写操作，并依赖旧 Project visibility gate；它不是 KB/PC/ProjC 各自拥有的读取服务，也不是新 Explorer 的只读组合契约。
- pm-application 与 pm-infrastructure 中的 cognition repository/adapter 是上述旧 AI-PM Cognition 数据路径，不证明新 provider API 已存在。
- 当前 apps/pm-api/src/support.rs::project_visible 仍通过旧 CallerScope predicate 执行项目可见性检查。IV-ACCESS-001 已进入中央规范/AGENTS，但对应代码一致性修复仍需独立任务授权；不能在新组合层复制旧 Project-membership-only 假设。

### 2.3 ai-pm-frontend

- 当前 src/api/cognition.ts 对接旧 S01-04 pm_cognition.rs，包含 start run 和 decision 写接口。
- 当前 src/views/project/cognition/CognitionPage.vue 包含人工启动、编辑、确认、拒绝等交互；它不是 Cognition Explorer V1 的只读页面。
- src/router/navigation.ts 仍将该旧页面注册为 Project Cognition 入口。该页面不能通过简单改名或隐藏写按钮变成四视图 Explorer。
- 本轮 24 commits 未建立 KB/PC/ProjC provider client 或 Explorer 四视图的服务接入。

## 3. 聚合位置候选比较

| 方案 | 优点 | 主要风险/成本 | 结论 |
|---|---|---|---|
| A. AI-PM backend read composition / BFF | UI 单一受控入口；认证上下文在服务端传播；统一 partial availability、来源 provenance、超时/错误处理；provider 仍独立授权 | 需要设计跨服务 Protocol、可信身份传播和各 provider adapter；AI-PM 增加只读组合用例 | **推荐候选，待 Owner 决定** |
| B. Frontend 直接 fan-out 到 KB/PC/ProjC | AI-PM 后端少一层组合代码；各 provider 可直接返回 | 浏览器需处理三套认证/CORS/错误/缓存；授权上下文易不一致；来源过滤和 partial 语义散落 UI；增加 provider 网络拓扑暴露面 | 不建议作为 V1 默认方案 |
| C. congition 新建统一聚合服务 | 可能靠近三个 provider | 容易引入第四认知权威、共享生命周期或跨域数据模型；与三服务独立权威原则冲突 | **拒绝作为默认方案** |

### 3.1 推荐候选的职责分层

1. pm-api 只负责身份认证、请求边界、响应传输和错误映射，不承载领域数据解释。
2. pm-application 定义只读 Explorer composition use case 与 provider ports；它只能组合已授权 provider 结果。
3. pm-infrastructure 为每个 provider 实现独立 adapter；每个 adapter 只消费其服务已批准的读取协议。
4. KB/PC/ProjC 自己执行授权、返回 canonical identity、领域内容、精确来源修订和提供方状态。
5. 前端只消费 Explorer 视图模型；不得直接访问 Git、Workspace、cognition-fs 或 provider 数据库。

该分层是候选位置，不意味着当前已存在这些 provider ports/adapters，也不授权创建它们。

## 4. 身份传播与授权

### 4.1 基本流程

1. 用户通过现有 AI-PM 认证入口建立会话。
2. AI-PM 后端从已验证会话取得可信 principal / tenant / auth mode；不得信任前端提交的 actor ID、Team membership 或 Project/Product membership 声明。
3. AI-PM 组合层按视图与目标资源确定需要访问的 provider scope。
4. 通过未来批准的服务间 Protocol 向对应 provider 传递可验证、受众受限、范围最小的调用身份上下文。
5. 每个 provider 独立验证调用者、Tenant、Product 或 Project scope，并执行本服务授权。
6. provider 返回自己的结果/拒绝；AI-PM 保留来源域和精确修订，不重新解释授权结果，不通过其他 provider 回填。

精确 token/exchange、claims、audience、签发者、过期、撤销、审计和服务身份模式均 TBD，必须由服务安全/身份设计与 Protocol 冻结；本文不发明线路字段。

### 4.2 领域 scope

- **KB**：按 KB 自己的访问策略验证。不能假设 Product membership 或 Project association 自动授予 KB Document 访问。
- **PC**：按 Product scope 验证；PC 是 Product 事实权威。
- **ProjC**：按 Project/Repository scope 验证。遵循 IV-ACCESS-001：在 Product-scoped 上下文中，有效 Product membership + 目标 Project 与该 Product 的有效关联足以访问关联 Project 资源；不得额外强制 Project membership。未关联到该 Product 的 Project 不因此可见。
- **跨域引用**：引用是身份/修订指针，不是 ACL；目标 provider 仍需独立授权。
- **机器身份**：不得自动继承人类 Team-wide 可见性；任何 Team-level machine credential 放宽仍需独立 Owner 决策，保持 DEV-TASK-120 P3-04 的 defer 状态。

### 4.3 当前实现差距

IV-ACCESS-001 已在中央决策与 ai-pm AGENTS 中记录。DEV-TASK-126 已于 2026-12-23 经 Owner 单独激活，实施范围是 HCI-01 Goal-chat Product-scoped 授权一致性，现有 PR 栈为 #81 / #83；当前 GitHub 状态：PR #81 OPEN、head 37fbe0f0f4af53e95cd8559c92e7c91979fea28e、base 82529535f1356e0e9e5e7954f738a1336a89ca5c；PR #83 OPEN、head 2a9ea04336b320e1384ebc6ac2ea410faf246a04、base 37fbe0f0f4af53e95cd8559c92e7c91979fea28e；两者均未合并。当前 ai-pm master @ 277ff0b 的 support.rs::project_visible 仍使用既有 CallerScope predicate，因此不能声称新规则已在主线运行时实现。DEV-TASK-126 的激活不等于 Cognition Explorer BFF 或 provider API 的实施授权；Explorer 不得复制旧 Project-member-only gate，必须等待共享授权契约实现并经测试。

## 5. 四视图读取组合与失败语义

| 视图 | 必需 provider | 组合原则 |
|---|---|---|
| Overview | KB + PC + ProjC | 三域分别读取；每域单独显示 complete / partial / unavailable / unknown；最近更新必须带来源域、对象身份和精确修订 |
| PC Explorer | PC；按需 ProjC | PC 对象由 PC 解析；ProjC 技术端点由 ProjC 解析；不得由 PC 副本补齐 |
| ProjC Explorer | ProjC；按需 PC | ProjC 对象/关系由 ProjC 提供；PC 端点由 PC 解析；provider endpoint visibility 与消费方 membership 是独立门槛 |
| KB Explorer | KB | Document discovery/search/read/provenance 由 KB 提供；搜索摘要不是知识证据 |

统一组合要求：
- 一个 provider 失败不应将其他 provider 成功结果丢弃；但整体必须明确标记 partial，不得宣称 complete。
- 一个 provider 的拒绝不得通过另一个 provider 的摘要、缓存、关系或已知引用绕过。
- 空集合只在该 provider 对该 scope 完整读取成功时才表示没有结果。
- 不承诺跨 provider 原子快照或全局 revision。
- 聚合刷新时间与 provider 内容提交时间必须分开标注。
- provider 的错误/拒绝外部语义遵循其独立安全契约；不得把敏感内部失败分类变成可枚举的 UI 差异。
- 只允许对幂等读取做受控重试；不得在超时后自动用无来源缓存冒充当前权威数据。

## 6. 缓存与来源保留

- V1 默认不引入跨用户共享的 Explorer 内容缓存。
- 若未来需要缓存，缓存键至少需要隔离 Tenant、已验证调用主体/授权 scope、provider、canonical object identity 与 provider revision；授权撤销/成员关系变化必须能使缓存失效或触发重新授权。
- 不允许用缓存扩大对象可见性，也不允许缓存中保留因端点不可见而应隐藏的关系。
- 每个结果片段必须保留 source_domain、canonical identity、exact source revision/commit（若提供）、provider status 和必要的内容定位。
- revision unavailable 必须显式表达，不得用 AI-PM 聚合 revision、缓存版本或时间戳补造。

## 7. Protocol 与实施前置

任何跨独立服务的服务间调用必须遵循 dev-ai-om /protocol/：
- 每个 provider 的读取协议由 provider 作为语义所有者提出；
- AI-PM 是 consumer，不得自行定义 provider DTO/错误/分页/授权语义；
- Protocol 草案必须覆盖认证传播、scope、错误/拒绝、超时、重试、幂等读取、分页/完整性、revision/provenance、版本兼容和一致性测试；
- 草案/Proposed 协议不等于可调用协议或实施授权。

实施前置：
1. KB 读取契约独立评审并获 Owner 接受。
2. PC V1 服务设计完成 DEV-TASK-067 的真正独立复审及 Owner 决策；当前候选仍为 DRAFT。
3. ProjC V1 完整服务设计任务由 Owner 决定是否建立/激活；对象/关系类型注册表与存储决策不能由 Explorer 代答。
4. ProjC relationship R-01…R-11 中阻塞读取语义的事项完成提供方设计/Owner 决策。
5. PC / ProjC / KB 分别形成服务级身份、scope、拒绝、精确 revision 与 partial/failure 契约。
6. IV-ACCESS-001 相关运行时代码一致性经独立任务实施与验证；不能只引用文档政策。
7. 当前 ai-pm、frontend、congition 的 source baseline 在实施派发前再次核验。
8. Owner 单独批准具名实施范围；本候选不授权实现。

## 8. Owner 待决项

| ID | 决策 | 建议 | 状态 |
|---|---|---|---|
| AG-01 | Explorer 聚合放置 | AI-PM backend read composition / BFF | **待 Owner 决定** |
| AG-02 | provider 身份传播机制 | 由中央 Protocol + 服务安全设计共同决定；不使用前端可伪造身份字段 | **TBD** |
| AG-03 | BFF 是否允许任何缓存 | V1 默认不做跨用户共享缓存；有性能证据后再设计 | **建议，待确认** |
| AG-04 | Overview 聚合失败策略 | 保留成功域结果并标记 partial；不得用其他域填补 | 与 D1 V0.2 一致，待纳入服务契约 |
| AG-05 | Product→Project 访问 | 遵循 IV-ACCESS-001；不增加 Project membership 关口 | **已由 Owner 决定，运行时落实待验证** |
| AG-06 | 是否在 congition 新建共享聚合服务 | 不建议；不得引入第四权威 | **推荐拒绝** |

## 9. 验收矩阵

| # | 检查项 | 通过条件 |
|---|---|---|
| A1 | 独立权威 | 组合层不拥有 KB/PC/ProjC 内容或生命周期 |
| A2 | 聚合位置 | Owner 明确决定组合层位置及职责 |
| A3 | 身份传播 | 可信、最小范围、可验证；不接受 caller-supplied actor/scope |
| A4 | Provider 授权 | 每个 provider 独立执行自己的授权 |
| A5 | IV-ACCESS-001 | Product membership + association 语义不被旧 Project-only gate 覆盖 |
| A6 | Partial availability | 单域失败不会伪装为全局成功或抹掉其他域成功结果 |
| A7 | Provenance | 每个结果保留来源域、对象身份和精确 revision |
| A8 | 防泄露 | 关系、计数、分页、缓存不能泄露不可见端点/对象 |
| A9 | 缓存 | 不跨授权 scope 复用受保护结果 |
| A10 | Protocol | provider-owned 协议批准前不实施跨服务调用 |

## 10. 来源基线

- Cognition Explorer D1 V0.2 @ blob 3ed4e5713b4060f16e76492e1b73c813d90eddd1；Owner acceptance record @ blob e43bd044feba7272a75f963424089730a3199de7。
- Idevance/congition main @ 4cfb019dc68e16a24d22d857da4e26b599bd5d46；README @ bacf054f1ebd611d4caf968aab8274a18d832843；AGENTS @ 2d492658140b3d64d82ecd5b9a5bc1136ba2d027；pc-catalog lib.rs @ a31989134f456b294a13bca7e4d959927579dde0。
- Idevance/ai-pm master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26；pm_cognition.rs @ 5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d；support.rs @ e37d4d83c0b9f748cf3c786456dca9daddf931e0；pm-application cognition port @ fc48f19d5ce9e1566b766292f56e0090fbe54f73；pm-infrastructure cognition adapter @ 4c25f312ad21d3e0d5ddccc9effc360b8f9d164e。
- Idevance/ai-pm-frontend main @ 2d0967860f4d5982a134b0fac0f8cae438e243ff；cognition client @ 7be5aae6dd492184e3cf2287966845d15c26f768；legacy CognitionPage @ 940fefeeb23873b200ce689d8f000dad42c073e0；navigation @ 563076b39489553bb0ec5db42fe6b5d854e1427e。
- DEV-TASK-067 current PC design candidate @ blob 785f1cb1bdcca8fe7056d51d700db77c32bfc325 remains DRAFT; DEV-REVIEW-067 is CHANGES REQUIRED / NOT INDEPENDENT.
- No code, test, schema, migration, protocol, deployment or canonical cognition content was changed by this analysis.
