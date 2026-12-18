# KB Memory 新鲜度与上下文组装设计 V1

- 状态：**提议中的设计——Owner 已确认语义方向；尚未授权实施**
- 日期：2026-12-09
- 范围：KB 工作上下文 Memory 的新鲜度、失效、刷新及跨领域上下文组装
- 相关文档：
  - [KB 认知基线](../cognition/kb.md)
  - [KB Markdown + Git 存储拓扑与 Front Matter 设计 V1](./KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1.md)
  - [Idevance AI 知识与访问基线 V1.1](./IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
  - [PC 认知基线](../cognition/product-cognition.md)
  - [ProjC 认知基线](../cognition/project-cognition.md)
  - [Outbox 契约与交付就绪度审计](../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md)
  - [KB Memory 新鲜度来源契约审计 — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md)
  - [DEV-TASK-027 领域对象 / Outbox 审计](../dev/tasks/DEV-TASK-027-domain-object-audit.md)
  - [DEV-TASK-035](../dev/tasks/DEV-TASK-035-knowledge-base-authority-and-team-sharing-design.md)

## 1. 目的

定义 AI-PM 如何使用精简的 KB Memory 恢复当前工作状况、判断该 Memory 是否仍可信，并从权威领域组装新鲜上下文，同时不复制这些领域的权威性。

本设计以 Owner 已确认的含义为起点：

> Memory 主要是与当前开发状况一致的浅层、短周期工作记忆。它帮助 AI 恢复或协调正在进行的工作，而无需重新阅读大型语料。

Memory 不是第二套 Task 看板，不是 ProjC/PC 的替代品，也不是通用长期知识容器。

这仅是一份设计产物。它不会激活 DEV-TASK-035，不授权代码/schema 变更，也不声称完整的上下文组装流水线已经存在。

## 2. 约束性不变量

1. **来源领域继续保持权威。** Task/WorkPackage/Delivery 拥有执行状态；ProjC 拥有 Project 技术认知；PC 拥有 Product Cognition；Requirements/Design/ADR 拥有各自决策和基线；KB Documents 拥有持久知识文档。
2. **Memory 是摘要，不是副本。** 每项重要主张都应链接到权威来源，并标明来源版本或观察令牌。
3. **新鲜度与发布是两个独立维度。** 即使来源发生变化，Memory Revision 仍可能是当前已发布修订，但其内容相对于来源已经过时。
4. **不得将过时 Memory 静默呈现为当前信息。** 有用时可以标记为 stale/unknown 展示，但当前来源数据优先。
5. **每次正式 Memory 内容变更都创建新的不可变 Revision。** 候选版本不会替换当前已发布修订。
6. **正式发布必须经过人工确认。** AI 可以检测过时、组装上下文并准备候选，但不能确认或发布。
7. **只有成功发布才会使之前的当前修订变为 superseded。** 被拒绝、放弃或失败的候选不会改变当前已发布修订。
8. **发现和读取内容之前必须先授权。** Memory 引用、Project 关联和 Front Matter 都不是权限授予。
9. **上下文包不会自动成为 Memory。** 大多数逐轮上下文组装应是临时的，无需创建持久 KB 资产。
10. **此处不选择统一 TTL。** 优先采用事件驱动的变更检测；基于时间的新鲜度是后备方案和策略输入。

## 3. 两种不同的输出：Context Package 与 KB Memory

不得混淆为一次 AI 操作组装的上下文与已发布的 Memory 资产。

| 输出 | 生命周期 | 权威性 | 人工门禁 |
|---|---|---|---|
| **Context Package** | 一次对话轮次、任务派发或有界会话；可短暂缓存 | 从已授权实时来源和 KB 证据派生的临时组装结果 | 不需要发布门禁，因为它不是规范知识资产 |
| **KB Memory** | 可在相关工作会话之间复用的短周期快照 | 规范 Markdown + Git Memory Revision，受人工治理发布约束 | 候选成为当前已发布 Memory 之前必须经过确认 |

Context Package 可以按需重建。只有当精简快照能够显著减少重复上下文重建时，才值得保留 Memory。

不要将每段聊天记录、每个工具结果或每次 Task 状态变更都持久化为新的 Memory。

## 4. 权威来源映射

| 所需信息 | 权威来源 | Memory 可以包含的内容 |
|---|---|---|
| 活跃工作、Task 状态、阻塞项、分配、交付/Run 进度 | AI-PM Task / WorkPackage / Delivery / Run 领域 | 精简摘要，以及稳定对象 ID、观察到的来源版本/时间 |
| Repository 结构、技术栈、模块、技术事实 | ProjC | 相关摘要，以及精确 ProjC 对象/修订引用 |
| Product 能力、行为、业务规则和 Product 决策 | PC | 相关摘要，以及精确 Product/对象/版本引用 |
| Requirement 范围和验收依据 | Requirement 领域 | 简短提示，以及精确 Requirement 和固定的已批准修订 |
| 已批准设计和架构理由 | Design / ADR 领域 | 简短理由指针，以及精确已批准修订 |
| 可复用指南、规范、历史证据 | KB Document / Document Revision | 精确 KB 资产和修订/证据引用 |
| 原始文件和外部证据 | Source / Artifact 所属领域 | 稳定 Source/Artifact ID、校验和/版本及定位器 |

Memory 不得根据 Project 的 Product 关联推断 Product 身份。涉及多个 Products 时，上下文组装必须携带明确的 Product 身份；如果请求范围有歧义，应询问或明确说明所选范围，而不是静默合并无关 Product 事实。

即使 Project 技术事实对 AI 有用，它们仍归 ProjC。Product 含义仍归 PC。KB Document 是持久文档/证据层。Memory 是叠加在这些权威来源之上的精简工作上下文层。

## 5. 证据引用契约

每项 Memory 主张都应由一个或多个类型化证据引用支撑。精确线协议 schema 尚未确定，但每个引用应携带以下适用字段：

- `domain`：`task`、`delivery`、`work_package`、`projc`、`pc`、`requirement`、`design`、`adr`、`kb_document`、`source` 或其他已注册的所属领域。
- `object_id`：所属领域中的稳定身份。
- `revision_id` / `version_id`：来源领域提供不可变修订时使用精确修订。
- `observed_version`：对于不使用不可变内容修订的可变运维记录，记录来源聚合修订、ETag、事件序列或其他单调变更令牌。
- `observed_at`：读取并摘要来源的时间。
- `locator`：章节、标题、字段、证据 ID 或其他有界定位器。
- `authority_state`：适用时标明当前已发布、历史已发布、已被取代、已撤回、Draft 候选、实时运维状态或未知。
- `claim_ids`：依赖该证据的 Memory 陈述。
- `content_hash`：可选；当精确证据片段具有稳定内容字节时记录其 Hash。

不得只使用 URL、文件名、Project ID 或可变的“latest”指针作为证据。引用必须通过所属领域解析，并在读取时执行权限检查。

## 6. 新鲜度模型

### 6.1 两种独立状态

分别跟踪以下状态：

**Memory 修订生命周期**
- Candidate
- Current Published
- Superseded
- Withdrawn（通过明确且受治理的操作）

**Memory 新鲜度评估**
- **Fresh：** 所有必需证据引用均已成功检查，且仍与 Memory 中的主张相符。
- **Stale：** 至少一个重要来源已变更、被取代/撤回，或不再支持对应主张。
- **Unknown：** 无法确定新鲜度（例如来源不可用、版本令牌不受支持或证据覆盖不完整）。
- **Expired：** 明确的新鲜度策略或有效期边界已到期。过期不等于删除，也不会自行取代某个修订。

因此，一个修订可以同时处于 Current Published + Stale，或 Current Published + Unknown。“Current”回答哪个 Memory 修订已正式发布；“Fresh”回答其主张是否仍与来源一致。

### 6.2 新鲜度判定

只有满足以下全部条件，Memory 才是 Fresh：

1. 每项重要主张都有充分证据覆盖。
2. 每个证据引用都在调用方已授权范围内解析成功。
3. 当前来源修订/版本令牌与记录的证据一致，或领域专属验证器确认该主张仍有效。
4. 没有已知撤回、取代、删除、撤销或重要范围变更使该主张失效。
5. 适用于该来源类别的任何基于时间的新鲜度策略尚未到期。

如果某个来源无法检查，不得假定它没有变化。将依赖该来源的主张/Memory 标记为 Unknown；如果已知发生变化，则标记为 Stale。

### 6.3 直接读取正确性、事件辅助检测与时间后备

直接读取和来源自有版本令牌是正确性路径。只有在精确的生产者、Payload、消费者和重放语义经过核实时，事件才能更早检测过时或减少重复轮询。当前来源契约及缺口记录在 [KB Memory 新鲜度来源契约审计 — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md)。

在覆盖范围得到证明时，将来源变更事件作为优化：
- Task/Delivery 状态变更可以使执行进度摘要失效。
- ProjC 发布可以使 Repository/技术摘要失效。
- PC 发布可以使 Product 行为/能力摘要失效。
- Requirement/Design/ADR 修订获批或被取代，可以使已记录的依据/理由失效。
- KB Document/Memory 发布、撤回或取代，可以使关联证据失效。

事件消费者应使用反向证据索引，从来源身份/修订定位依赖它的 Memory 身份/主张。它将受影响 Memory 的新鲜度标记为 Stale 或安排重新验证；它**不会**编辑 Markdown 正文、创建已发布修订或取代 Memory。

不得假定事件投递完整或恰好一次。消费者必须具备幂等性。事件覆盖缺失、禁用或尚未实现时，按需比较来源版本仍是强制要求；定期对账是次级漂移检测后备方案。不能仅因为某种事件类型已注册，就声称失效覆盖完整。

基于时间的新鲜度是没有可靠变更事件或单调版本令牌的来源的后备方案。新鲜度策略可因来源类别和 Memory 用途而异；V1 不选择全局 TTL 或数值阈值。

### 6.4 当前事件覆盖限定（静态审计基线）

不得将当前 AI-PM Outbox 视为完整的新鲜度失效总线。2026-12-08 来源审计发现 36 种运行时事件类型（21 种有 Handler 支持，15 种有意未处理/禁用）和 16 种 KB/PC/ProjC 线协议契约。2026-12-09 后续源代码检查刷新了选定路径，并发现 KB Document 已发布修订索引消费者已接入当前默认分支。这些审计是带日期的源代码快照；Handler 注册和索引接入并不能证明 Memory 依赖失效覆盖完整。

| 来源领域/事件族 | 审计证据 | 对本设计的新鲜度影响 |
|---|---|---|
| Task / Delivery / Run | TaskReady、DeliverySubmitted 和 RunCompleted 生产者路径存在，但这不能证明每一种 Task 状态/字段变更都被完整覆盖 | 不要仅依赖事件获取当前执行摘要。组装时重新读取实时 Task/Delivery 状态并比较来源版本令牌；仅在精确变更路径得到证明时才将事件作为优化 |
| ProjC | Proposal/Publication 事件路径和 Handler 存在；审计中仍有事件 Payload/契约缺口 | 在 Payload 契约和生产者/消费者覆盖经过验证前，将事件视为提示。声明依赖的 Memory 为 Fresh 前，直接核验当前 ProjC 修订 |
| PC | Product Version Publication 事件具有真实生产者/消费者；其他已注册事件族包含 Stub 或没有一方生产者 | 使用精确的当前 PC Version 读取进行新鲜度检查。不得将已注册 Handler 或 Proposal 事件解释为 Product 变更已发布的证明 |
| KB Memory | `kb.memory.approved` 具有人工审批生产者和通知/状态消费者 | 它可以提示 Memory 生命周期变化，但不是通用来源变更失效机制 |
| KB Document | 2026-12-09 源代码检查包含 `kb_service/indexer.rs` 和已发布修订索引消费者。它从所属 Document 文件族选择最新已发布修订，并防止过期/乱序发布事件 | Document 索引当前有消费者路径，但这不会使每个依赖该 Document 的 Memory 自动失效。Memory 新鲜度必须重新验证精确 Document Revision 引用 |
| Requirement | 已注册 8 种 Requirement 事件类型，但均未处理/禁用 | 使用直接读取已批准修订并比较固定依据；没有事件驱动失效保证 |
| Design / ADR / Baseline | 已注册 5 种事件类型，但均未处理/禁用 | 使用直接修订/状态读取和对账；没有事件驱动失效保证 |

同一审计还记录了线协议 Payload 声明不匹配（包括缺少 `task_ref` 和未声明的生产者字段），以及有源代码证据的 Outbox 版本强制检查缺口：Dispatch 按事件类型路由，但不检查持久化的 `schema_version` 是否与支持的事件版本一致。这些缺陷进一步禁止将 Outbox 视为普遍可靠的新鲜度判定依据。

证据：[Outbox 契约与交付就绪度审计](../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md)、[KB Memory 新鲜度来源契约审计 — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md) 和 [DEV-TASK-027](../dev/tasks/DEV-TASK-027-domain-object-audit.md)。这是静态源代码审计证据，不代表运行时集成测试已通过。

**V1 设计结论：** 按需重新验证来源是正确性路径。只有在生产者、Payload、消费者和重放语义经过独立核验的来源路径上，事件才能更早标记依赖过时或减少工作。定期对账仍然必要。不得在这份仅限设计的文档中引入新的事件生产者或修复 Outbox 契约。

## 7. 刷新与发布生命周期

1. **检测：** 来源事件、按需检查或新鲜度策略识别出 Stale/Unknown Memory 或主张。
2. **重新读取：** 授权后，通过来源所属领域获取权威来源。不要将事件 Payload 当作完整来源快照。
3. **比较：** 确定哪些主张仍有效、已变化、已删除或尚未解决。保留精确来源修订/令牌。
4. **准备：** 仅当有实质价值的上下文快照发生变化时，才生成新的候选 Memory Revision。无变化刷新不得创建修订。
5. **审查：** 向人类审查者展示变化的主张、删除的主张、证据变化和未解决事项。
6. **确认并发布：** 获授权的人类通过正式 KB 治理门禁确认。AI/Agent/Service 不能确认或发布。
7. **取代：** 只有成功发布后，新修订才成为 Current Published，之前的当前修订才成为 Superseded。
8. **对账：** 以幂等方式更新派生的新鲜度投影和证据依赖索引。

如果刷新失败，之前的 Memory 修订仍可按历史方式访问，但必须保持准确的新鲜度评估（Stale/Unknown）。上下文组装器应优先使用新鲜的实时来源，不得静默回退到过时摘要并将其当作当前信息。

刷新也可能得出“不需要新 Memory”的结论：Context Package 可以直接使用当前来源记录。只有在 Memory 能提供持久的短期上下文价值时，才应持久化。

## 8. 上下文组装流水线

针对 Task、对话轮次或 Project 范围 AI 操作的目标流程：

1. **确定意图与范围。** 确定操作、绑定 Project、相关 WorkPackage/Task、明确的 Product 上下文（如有）以及请求的时间模式（当前或历史）。
2. **先认证和授权。** 解析人类调用方的 Team/Tenant 可见性。对于 Agent/Runner，强制执行显式 Project 绑定和已授予能力；绝不能通过服务身份继承人类的 Team-wide 可见性。
3. **加载 Memory 候选。** 使用 Front Matter/DB 投影查找少量相关 Memory 身份和当前已发布修订。除非明确采用获授权的 Draft 检查模式，否则排除 Draft。
4. **检查新鲜度。** 根据当前来源状态、事件派生的过时标记和适用新鲜度策略，验证 Memory 证据令牌。DB 投影只是候选定位器，不能证明规范 Markdown 修订或来源仍是最新。
5. **获取权威来源。** 通过所属领域读取相关实时 Task/Delivery 记录、精确 ProjC/PC 修订、固定的 Requirement/ADR 修订及有界 KB 证据。应用各领域自己的权威性和时间规则。
6. **按所有权解决冲突。** 当前权威来源优先于 Memory 摘要。Product 语义来自 PC；Project 技术事实来自 ProjC；执行状态来自 Task/Delivery；持久文档来自 KB。不要将冲突事实合并成虚构的折中结论。
7. **排序并限制范围。** 优先选择直接相关、当前、已授权且有证据支撑的条目。遵守上下文预算，只包含当前操作所需的信息。
8. **组装 Context Package。** 对每项重要主张保留来源领域、对象 ID、精确修订/版本令牌、权威状态、观察时间和引用定位器。
9. **审计并返回。** 记录检索决策和新鲜度结果，但不要将来源正文复制到新的权威存储中。如果来源不可用或新鲜度为 Unknown，应在上下文元数据/输出中披露限制。

### 8.1 建议的上下文包分区

- **当前工作：** Task/WorkPackage 目标、状态、阻塞项、下一步行动和精确来源令牌。
- **Project 技术上下文：** 相关 ProjC 对象/修订、Repositories/Modules 和观察到的 Commit 证据。
- **Product 上下文：** 仅包含明确相关的 PC 对象/版本。
- **执行依据：** 固定的 Requirement/Design/ADR 修订。
- **知识证据：** 选定的 KB Document/Memory 修订和有界锚点。
- **未解决 / 过时 / 未知：** 不能安全地视为当前信息的事实。

这些是组装标签，不是新的持久化领域分类体系。

### 8.2 历史模式

对于“当时为什么作出这个决策？”或“发布 X 时 Project 是什么状态？”之类的问题，不要强行使用当前状态来源回答历史问题。应固定相关历史 Task/Delivery 快照、PC/ProjC 修订、Requirement/ADR 修订和 KB 修订，使其对应请求的时间点。将每项标记为历史状态，并保留精确版本。

当前模式是持续开发工作的默认模式。历史模式必须由用户明确提出或由问题清楚暗示。

## 9. 授权与隐私边界

- 普通人类 Team-wide 访问遵循所属 Team 基线；Tenant 和 Team 隔离仍是强制要求。
- Agent/Runner 访问必须明确绑定 Project 并受能力限制。它不会继承人类的完整 Team 可见性。
- Product 上下文必须单独寻址；Project–Product 关联不是授权，也不能证明所有关联 Products 都相关。
- 解析每个来源时都要检查权限，包括 Memory 中嵌入的 KB 引用。Memory 不能绕过权限，将调用方无权读取的来源内容“洗白”后提供。
- 不得通过过时标记、依赖索引或错误消息泄露未授权来源是否存在、其元数据或变更详情。
- 如果访问权被撤销，应将该来源视为对该调用方不可用；不得在允许的生命周期之外，从之前获授权的 Context Package 暴露缓存正文。

## 10. 失败与降级行为

| 条件 | 必需行为 |
|---|---|
| Memory 为 Fresh 且来源可用 | 将其作为精简导航辅助，然后获取任务所需的权威细节 |
| Memory 为 Stale | 不得将过时主张作为当前信息呈现；应从权威来源刷新或明确标记摘要过时 |
| Memory 新鲜度为 Unknown | 优先直接读取来源；将未解决主张标记为 Unknown |
| 一个来源不可用 | 继续使用其他已授权来源；披露缺失证据，不得自行推断 |
| Event Consumer 延迟/失败 | 按需来源版本检查和对账必须检测漂移；投影延迟不能重新定义规范状态 |
| DB 投影/索引过时 | 从 Markdown + Git 和已分类来源事件重建/对账；不得将过时投影视为当前权威 |
| 无法获取 Git 规范 Memory 修订 | 在目标架构下，不得将 DB 正文冒充规范内容；应报告不可用/降级状态 |
| 授权检查失败 | 对该来源 fail closed；不泄露内容或其存在性 |
| 候选刷新被拒绝或失败 | 保持之前已发布修订不变；准确保留其新鲜度评估 |

## 11. 运维可观测性

未来实现应能够测量：
- 被评估为 Fresh/Stale/Unknown/Expired 的 Current Published Memories 数量和比例。
- 按来源类别统计的最近一次成功新鲜度检查时间。
- 来源事件延迟以及失效处理失败/重试次数。
- 每个 Memory 和每个来源对象的过时依赖数量。
- 刷新候选率、无变化刷新率、人类批准/拒绝率和发布耗时。
- 上下文组装延迟、Token/字节预算、缓存命中率和来源获取失败。
- 引用覆盖率：具有可解析证据引用的重要 Memory 主张比例。

这些是可观测性要求，不意味着必须将所有指标存储在 Markdown Front Matter 中。

## 12. 开放决策

| ID | 问题 | 尚未关闭的原因 |
|---|---|---|
| MEM-FRESH-01 | 哪些来源领域提供可靠的单调版本令牌，哪些提供可用变更事件？ | 2026-12-09 来源契约审计记录了初步领域发现；剩余 Design/ADR 及完整写入路径覆盖仍需后续工作 |
| MEM-FRESH-02 | 应采用哪些来源类别新鲜度策略或 TTL 后备方案？ | 需要真实 Task 节奏、上下文复用模式和过时上下文风险证据 |
| MEM-FRESH-03 | 依赖失效应在 KB、共享 Context Service 还是检索编排层实现？ | 必须与当前服务边界和事件所有权保持一致 |
| MEM-FRESH-04 | 哪些临时 Agent/Session 上下文应放入运行时缓存，而不是已发布 KB Memory？ | 需要结合上下文 UX/运行时需求及保留/隐私分析 |
| MEM-FRESH-05 | 哪种精确证据引用 schema 能统一支持可变 Task 状态和不可变 PC/ProjC/KB 修订？ | 本文定义了候选字段；来源令牌语义和 Resolver 缺口记录于 2026-12-09 来源契约审计；共享线协议契约仍未确定 |
| MEM-FRESH-06 | 除 current-state-context 外，哪些 Memory 类型有充分依据？ | 没有明确用例证明前，不要扩大 Memory 分类 |
| MEM-FRESH-07 | 组装后的 Context Package 应采用何种缓存生命周期和撤权语义？ | 必须与授权和数据新鲜度保证共同设计 |

## 13. 后续实施验收场景

1. Memory 发布后 Task 状态发生变化：依赖该状态的 Memory 变为 Stale；Task 仍是权威来源；不会自动发布 Memory。
2. 发布 ProjC 修订：只有依赖受影响 ProjC 对象的 Memories 被标记为 Stale；无关 Team Memories 不受影响。
3. PC Version 发生变化：概述了该 Product Feature 的 Project Memory 必须根据精确 Product PC Version 重新验证；不得从 Project 关联推断 Product 范围。
4. Requirement 被修订：WorkPackage/Task 执行依据继续固定到之前已批准的修订，直到明确重新设定基线；Memory 不得静默改变该固定版本。
5. 新 Memory 候选被拒绝：旧已发布修订仍是当前修订，即使它已过时。
6. 新 Memory 候选发布：它成为当前版本，且只有在此时之前的当前修订才变为 Superseded。
7. 来源被撤回或访问权被撤销：依赖主张变为 stale/unavailable；缓存文本不得绕过当前授权。
8. 事件重复或延迟投递：幂等失效加按需/定期对账，最终得到相同的新鲜度结果。
9. 跨 Product Project 请求的 Product 范围存在歧义：组装器不得静默合并 Product 事实。
10. Harness 被分配到一个 Project：上下文组装不能利用 Team-wide 人类可见性读取无关 Project/PC/KB 数据。

## 14. 明确未作出的决策

本设计不：
- 设置统一 Memory TTL 或自动过期时长。
- 批准自动发布或 AI 自行确认。
- 使 Task、Delivery、PC、ProjC、Requirement 或 ADR 状态从属于 KB Memory。
- 要求每次上下文组装都创建持久 Memory。
- 决定最终数据库表、事件 schema、API 路由、缓存技术或服务归属。
- 授权源代码/schema 变更、迁移、回填、部署或数据移动。
- 激活 DEV-TASK-035 或更改任何 Task/Authorization 状态。
