# HCI-01 Goal-chat 外部系统集成边界契约 V0.1

- 日期：2026-12-20
- 状态：**PROPOSED — INTEGRATION BOUNDARY CONTRACT**
- 依赖：《HCI-01 Goal-chat 独立领域模型 V0.1》、《消息追加与 Subject 可见性契约 V0.1》、《独立交互执行模型 V0.1》、《执行持久化与上下文清单技术契约 V0.1》、《AI-PM / Cognition 兼容性审查 V0.1》第 12、13 节及《CUT Protocol Baseline V1》
- 范围：定义 Goal-chat 与 Product / Project、模型与工具、AI-PM / Cognition 的责任边界及最小交互契约。
- 非目标：定义外部系统内部领域模型、数据库 schema、REST 路由、认证协议、工具注册中心或供应商 SDK。
- 核心决策：Goal-chat 独立建模和实现；外部系统通过稳定身份、授权和集成契约协作，不复用旧 AI-PM Conversation 业务实现。

> 本文是边界契约，不代表外部依赖已经实现，也不构成任何实现仓库的修改授权。

## 1. 设计原则

1. **领域独立**：Goal-chat 自己拥有 GoalChat、MainConversation、Message、Goal、Subject、Execution 和 Context Manifest 的语义及生命周期。
2. **权威不重复**：Product、Project、Repository、正式 Goal、CUT 及 KB / PC / ProjC 认知事实仍由各自权威系统管理；Goal-chat 保存稳定引用，不复制权威对象。
3. **归属、工作范围、授权分离**：讨论属于哪个业务主体、讨论涉及哪些资源、当前主体是否有权访问，是三个不同问题。
4. **模型不拥有权限**：LLM 的判断、工具参数或 Context Manifest 都不能授予资源访问权或外部操作权。
5. **显式交接**：跨系统交接必须有明确输入、身份、来源、授权、幂等和结果语义；不得依赖隐式数据库共享或旧 Conversation 内部结构。
6. **不复制生命周期**：外部权威对象的生命周期由其所有者负责；Goal-chat 不创建平行状态机。
7. **Fail closed**：身份不存在、授权无法验证、接口不可用或结果不确定时，拒绝访问/写入或保持待处理，不得猜测、降级或伪造成功。

## 2. Goal-chat 与 Product / Project

### 2.1 Owner Scope

每个 Goal-chat 只有一个主要归属主体：

- 默认 Owner Scope 为 Product。
- 只有主要目标明确属于一个具体 Project 时，才使用 Project。
- 归属由主要目标决定，不由当前打开的 Repository、代码修改范围或关联 Project 数量决定。
- 不确定唯一 Project 归属时，使用 Product；不得为了适配 Project-only 接口而任意选择一个 Project。
- 一个 Goal-chat 不同时拥有 Product 和 Project 两个并列 Owner。

Goal-chat 自己定义 OwnerScope / OwnerId 的领域语义，但不定义 Product 或 Project 的身份生成规则、生命周期和权威存储。

### 2.2 Work Scope

Work Scope 表示讨论中涉及的外部资源，可以逐步发现和变化，包括一个或多个 Project、Repository、分支或其他由外部权威系统管理的业务对象。

Work Scope 不改变 Owner Scope。Product-scoped Goal-chat 可以涉及多个 Project；Project-scoped Goal-chat 也可以引用其他资源，但必须遵守各自授权规则。

Work Scope 是引用集合，不是授权凭证，也不意味着 Goal-chat 自动拥有这些资源的修改权。

### 2.3 Authorization

授权至少分为两个独立判断：

1. **Goal-chat 访问授权**：当前用户是否有权创建、读取、继续或终止该 Goal-chat。
2. **外部资源访问授权**：当前用户/执行主体是否有权读取或操作被引用的 Product、Project、Repository 或业务对象。

每次读取外部资源、构建模型上下文或执行写操作时，必须由该资源的权威授权机制重新验证。不能因为 Goal-chat 已经关联某个 Project，就将其全部内容视为永久可读。

具体要求：

- Product 身份由正式 Product Domain 提供；不得使用产品名称文本、Project 的 product_profile、tenant_id 或任意 ProjectId 伪造 Product 身份。
- Project 身份由 Project 权威系统提供；不能只凭客户端传入的 ID 认定资源有效或可访问。
- Product 归属不授予任何关联 Project 的隐式访问权。
- 授权不可用或结果不确定时，不注入相关上下文、不执行相关工具调用。
- 已经进入 Context Manifest 的历史材料仍须遵守适用的保留、访问和隐私策略；Manifest 本身不构成新的授权。

### 2.4 V1 人类参与者边界

V1 继续采用单一用户与固定 LLM 软件团队的交互模型：

- Goal-chat Owner / 创建者对应当前用户身份。
- 固定 LLM 团队是系统内部职责协作模型，不是额外的人类成员。
- 不引入通用多人共享 ACL、邀请、团队角色或共同编辑模型。
- 不因一个 Goal-chat 属于 Product，就自动向 Product 或 Team 的其他成员开放。
- 若未来需要多人类共同参与，应单独设计参与者身份、授权、消息作者和并发编辑契约。

这避免提前建立尚无明确需求的通用共享权限系统。

### 2.5 Product 依赖门

截至兼容性审查记录的基线，AI-PM 的 Product 业务主体、Product 身份和 Product 级授权仍属于 Phase 4 外部依赖，不能把规划文档当成已实现事实。

因此：

- HCI-01 可以继续使用 Product-scoped Goal-chat 作为领域规则。
- Product-scoped Goal-chat 只有在正式 Product 身份与可验证授权接口可用后，才具备工程创建和外部资源访问条件。
- 依赖未就绪时，不得伪造 ProductId，也不得静默降级为 Project-scoped。
- Project-scoped Goal-chat 仍须通过 Project 权威身份与授权校验。

Product Domain Model、Product–Project 关系及 Product 权限由其所属设计负责；Goal-chat 不越权定义这些内容。

## 3. Goal-chat 与模型供应商

### 3.1 责任边界

| 参与方 | 负责 | 不负责 |
|---|---|---|
| Goal-chat | Execution 生命周期、团队协作、上下文选择、Context Manifest、最终回复写入 | 定义模型供应商的内部模型或推理行为 |
| Model Provider | 接收请求并提供模型推理结果 | 决定 Goal-chat 状态、用户授权、正式知识或业务事实 |
| Team Lead / LLM | 理解用户输入、提出分析计划、组织专业角色、提出工具调用建议 | 自行授予工具权限、确认用户决定、绕过服务端授权 |
| 服务端执行边界 | 校验调用参数、资源权限、能力范围、确认要求和执行结果 | 把模型输出直接视为可信操作 |

模型供应商是推理能力提供方，不是 Goal-chat 的领域权威，也不是用户授权主体。

### 3.2 模型调用输入

每次实际模型调用必须遵守《执行持久化与上下文清单技术契约》：

- 调用属于一个明确的 Execution 和 Model Execution。
- 调用开始前持久化独立、不可变的 Context Manifest。
- 实际发送的输入必须与 Manifest 描述一致。
- Manifest 记录消息、指令、角色契约、工具结果和其他上下文材料的实际来源与顺序。
- Subject 可见性、外部资源授权和隐私策略在上下文构建时分别校验。
- 模型输出是待评估的推理结果，不自动成为用户决定、正式 Goal、Subject 变更或 Cognition 事实。

模型供应商切换、模型路由和供应商 SDK 属于后续技术选型，不改变上述领域契约。

### 3.3 模型失败与不确定性

- Provider 超时、断连或响应格式错误不得被伪装为成功回复。
- 重试必须沿用原 Execution 的源消息和上下文边界，并创建新的 Model Execution 与 Context Manifest。
- 如果无法判断供应商请求是否已被处理，必须按调用幂等能力和结果核验规则恢复，不得盲目假设请求未发生。
- Provider 返回的工具调用意图必须经过服务端验证，不能直接执行。

## 4. Goal-chat 与工具执行

### 4.1 工具调用的权威路径

工具调用遵循以下责任顺序：

1. LLM / Team Lead 根据当前讨论提出 Tool Invocation 意图及参数。
2. Goal-chat 服务端识别工具身份和所请求的能力。
3. 服务端验证参数结构、当前 Execution、用户身份、资源范围和工具授权。
4. 根据工具的操作性质，判断是否需要用户明确确认。
5. 只有校验通过且必要确认已取得，才实际执行。
6. 将调用状态、结果引用和副作用核验信息写入对应 Tool Invocation。
7. 将经过校验的结果作为执行材料提供给后续模型调用；必要时由 Team Lead 在最终回复中向用户解释。

LLM 生成的工具名称或参数不是授权凭证。模型不能通过提示词、Manifest、角色身份或工具结果自行扩大权限。

### 4.2 工具授权维度

每次调用至少区分：

- **能力授权**：当前执行主体是否允许使用该类工具。
- **资源授权**：当前用户/执行主体是否有权访问目标 Project、Repository、业务对象或外部账户。
- **操作授权**：当前操作是否允许读取、创建、修改、删除或触发外部副作用。
- **用户确认**：该操作是否需要用户针对本次具体动作明确确认。

四者不能相互替代。工具可见不代表工具可执行；资源可读不代表资源可修改；用户授权讨论不等于授权系统执行所有外部操作。

### 4.3 用户确认原则

V0.1 不建立复杂、通用的风险评分系统，但必须遵守以下原则：

- 纯读取且已在授权范围内的操作，可按既定能力策略执行，不必机械地每次弹出确认。
- 会产生外部副作用、改变用户数据或业务状态的操作，必须按明确的操作授权策略判断是否需要用户确认。
- 对不可逆、高影响或超出当前明确意图的操作，必须先向用户说明具体动作及影响，并取得明确确认。
- 用户确认必须绑定具体操作及必要参数；不能把对某个动作的确认扩展解释为对后续任意动作的授权。
- 模型或 Agent 不得确认自己提出的操作。
- 无法确认授权状态时，拒绝执行，而不是先执行后补确认。

具体工具分类、确认 UI、授权凭证和撤销/补偿机制留待工具能力与安全设计。

### 4.4 幂等、结果核验与失败

- 每个可能重试的 Tool Invocation 必须有稳定的逻辑身份或等效幂等保障。
- 外部调用前先持久化必要的调用意图/准备状态；执行后记录结果或明确的不确定状态。
- 超时不等于外部操作失败；必须按目标系统的查询、幂等或核验能力判断实际结果。
- 不得对可能已成功的非幂等操作盲目重发。
- 对不可逆副作用，不得声称 Goal-chat 取消、Execution 取消或模型重试能够撤销它。
- 失败、部分成功或无法核验必须如实呈现给 Team Lead 和用户。

工具原始请求、内部分析和原始结果默认属于执行材料，不自动成为 MainConversation Message 或正式 Cognition。

## 5. Goal-chat 与 AI-PM / Cognition / CUT

### 5.1 权威责任分工

| 参与方 | 权威职责 |
|---|---|
| Goal-chat | 讨论与探索；整理最终成果；在 Completed 后根据用户选择形成认知变更候选材料及来源关系；将候选材料可靠交接给 AI-PM |
| Cognition 规范 | 定义 CUT DTO 的结构和语义 |
| AI-PM | 接收候选材料；创建并拥有正式 CUT 对象；管理 CUT 生命周期、用户逐条 Review / 确认的权威记录、内容冻结与 digest、分发调度及跨服务请求关联 |
| KB | 独立判断 CUT 是否及如何进入 KB 权威知识 |
| PC | 独立判断 CUT 是否及如何进入 Product Cognition |
| ProjC | 独立判断 CUT 是否及如何进入 Project Cognition |
| 用户 | 选择 Goal-chat 最终成果；通过 AI-PM CUT workflow 逐条 Review / 确认正式 CUT；保有最终内容决定权 |

CUT 是 AI-PM 创建和调度的不可变、一次性 Cognition Update 工作项，不是第四个认知系统，也不是要求 KB / PC / ProjC 必须接受的命令。Cognition 规范定义其 DTO，不因此拥有 CUT 对象的生命周期；AI-PM 拥有对象身份和调度生命周期。

### 5.2 Goal-chat 成果与候选材料

正式交接必须满足：

1. Goal-chat 已由用户标记为 Completed。
2. Goal-chat 已整理讨论成果，且由用户选择哪些成果进入正式整理。
3. 未被用户选择的 Subject、派生路径和探索内容继续保留为讨论历史，不自动进入交接材料。
4. Goal-chat / LLM 根据选定成果整理认知变更候选材料，并附带 Goal-chat、Subject、派生路径和相关讨论成果的来源关系。
5. 候选材料可以包含符合 Cognition 所定义 CUT DTO 的拟议内容，但在 AI-PM 创建正式 CUT 对象前，它不是 CUT，也不具有 CUT ID 或 CUT 状态。

Goal Confirmed、Subject Inactive、团队回复中的 Recommendation / Decision，或普通对话中的认可，都不能替代用户对最终成果的选择。Goal-chat Completed 是提交候选材料的必要前提，但不意味着必须产生 CUT，也不意味着任何认知变更自动执行。

### 5.3 AI-PM CUT 创建、Review 与确认

1. Goal-chat 将用户选定的认知变更候选材料及来源关系提交到 AI-PM 的候选材料接收入口。
2. AI-PM 验证请求身份、来源关系及交接完整性，并基于候选材料创建具有正式身份的 CUT 草案。
3. AI-PM 按 Cognition 定义的 CUT DTO 管理 CUT 内容；AI-PM 是 CUT 对象及其生命周期的权威所有者。
4. 用户通过 AI-PM CUT workflow 逐条 Review / 确认正式 CUT。界面可以由 Goal-chat 呈现或承载，但权威确认动作和记录必须由 AI-PM 执行和保存。
5. 用户编辑正式 CUT 草案后，必须重新经过 AI-PM workflow 规定的必要审阅与确认；不得绕过确认门槛。
6. 用户确认后，AI-PM 冻结 CUT 内容并计算 digest。

Goal-chat 不能预先声称用户已经确认某个 CUT，也不能以自己的确认状态替代 AI-PM 的权威确认记录。

### 5.4 AI-PM 分发与 Cognition 消费

1. AI-PM 对每个已确认并冻结的 CUT 分别向 KB、PC、ProjC 发起独立消费请求。
2. 三个服务各自决定接受、丢弃或最终失败；任何一方都不能替其他服务作决定。
3. AI-PM 负责跟踪并展示各服务的独立结果。

Goal-chat 不直接向 KB、PC、ProjC 分发 CUT，也不绕过 AI-PM 的 CUT 身份和分发权威。

### 5.5 候选材料粒度与来源

- 一个 Goal-chat 可以交接零份、一份或多份认知变更候选材料。
- 一个 Subject 可以支持多个候选变更；多个 Subject 的成果也可以共同支持一个候选变更。
- AI-PM 根据候选材料创建 CUT；CUT 粒度以具有完整业务意义、可独立 Review 的认知变更为准，不按消息数或 Subject 数机械拆分。
- 每个候选变更及其正式 CUT 应保留可追溯来源，包括 Goal-chat、相关 Subject、派生路径和讨论成果。
- 来源关系是审计与理解依据，不代表所有相关讨论内容都被用户采纳。
- CUT 可与 Requirement 或其他对象建立协议允许的关联，但不得把 Goal-chat Goal 自动等同于正式 Product Goal、Project Goal 或 Requirement。

### 5.6 交接结果与生命周期隔离

- Goal-chat 可以保留候选材料交接凭据，以及 AI-PM 返回的外部 CUT 身份引用，以支持来源追溯；这些引用不构成 CUT 对象副本。
- Goal-chat 不创建或拥有 CUT，不维护 CUT 的 Draft / Confirmed / Submitted / Accepted / Discarded / Failed 状态副本。
- Goal-chat 不冻结 CUT 内容，不负责 CUT 分发，也不追踪 KB / PC / ProjC 的消费状态、Git commit 或回调。
- AI-PM 可以汇总展示三方结果，但不存在一个统一的全局接受/拒绝投票或回滚状态。
- 三个 Cognition 服务的结果可能不同；某一服务接受不要求其他服务接受。
- CUT 一经用户确认并由 AI-PM 冻结，不得原地修改或重新打开；后续修正通过新的 AI-PM CUT 对象表达。

### 5.7 候选材料接收契约与未就绪依赖

本节的 Goal-chat → AI-PM 交接语义由《[HCI-01 Goal-chat → AI-PM 认知变更候选材料接收契约 V0.1](./HCI-01-Goal-chat-AI-PM-认知变更候选材料接收契约-V0.1.md)》进一步细化。该契约明确交接对象是候选材料而不是 CUT，并区分 AI-PM 材料受理、正式 CUT 草案创建、用户逐条确认及后续分发。

该契约仍为 PROPOSED 领域 / 集成契约；以下 wire-level 事项仍未确定：

## 6. 与正式 Goal、Project 和知识权威的边界

Goal-chat 内的 Goal 是讨论中逐步识别的目标对象，状态为 Pending / Confirmed。它不是正式 Product Goal、Project Goal 或 Task。

- Goal-chat Goal 的确认只确认讨论空间内的目标表达。
- Goal-chat Goal 不自动创建或更新正式 Product / Project Goal。
- 若用户决定将某个 Goal 转化为正式业务目标，应通过该权威领域自己的创建/确认流程。
- Goal-chat 的讨论和最终 Team Message 不自动写入 KB、PC 或 ProjC。
- 正式认知变更只能通过用户选择成果、逐条确认 CUT，并进入既有 AI-PM / Cognition 流程。
- KB、PC、ProjC 分别维护自己的权威事实；Goal-chat 不建立第二份 Fact Registry 或知识库。

## 7. 失败处理与边界不可用

| 情况 | Goal-chat 必须采取的行为 |
|---|---|
| Product 身份不可解析 | 拒绝创建 Product-scoped Goal-chat；不伪造 ID、不降级到 Project |
| Project 授权不可用 | 不读取该 Project 上下文，不执行相关工具操作 |
| 模型 Provider 不可用 | 按 Execution 失败/恢复契约处理；不伪造回复 |
| 工具授权失败 | 拒绝调用并记录明确原因 |
| 工具结果不确定 | 先核验或保留不确定状态；不盲目重试 |
| AI-PM 候选材料接收入口不可用 | 由 Goal-chat 外部集成适配层保留用户选定的不可变候选材料交接请求及投递状态，并在入口恢复后按同一 Handoff Identity 重试；不自行创建 CUT 或分发给 Cognition 服务 |
| 候选材料交接响应丢失 | 集成适配层使用稳定 Handoff Identity 和完全相同的候选材料重试；不得覆盖已受理材料或自行创建 CUT |
| 单个 Cognition 服务失败 | 由 AI-PM / 对应服务按 CUT Protocol V1 处理；Goal-chat 不复制其重试状态机 |

这里的“待提交/投递状态”仅属于 Goal-chat 与 AI-PM 之间的集成可靠性交付机制（例如适配层的持久化投递记录），不是 GoalChat、CUT 或 Cognition 的业务生命周期状态。它不得改变已 Completed 的 GoalChat 状态，不得在 Goal-chat 内创建 CUT 身份、冻结内容、跟踪 KB / PC / ProjC 消费结果，也不得绕过 AI-PM 的候选材料接收入口。交接材料应绑定用户选定的成果及其稳定内容摘要；重试必须保持内容不变，并以 AI-PM 的候选材料受理凭据作为交接成功证据。材料受理不代表 CUT 草案已经创建或用户已经确认 CUT。

所有跨系统失败都必须区分：未提交、已提交但未确认、已受理、结果未知和明确失败。不得把网络超时直接解释为业务操作未发生。

## 8. 最小集成契约清单

后续接口设计至少需要明确以下契约，不在本阶段规定其 wire schema：

| 集成边界 | 必须提供的契约 |
|---|---|
| Product Identity | 稳定 ProductId、身份解析、生命周期/可用状态及授权判定 |
| Project Identity / Authorization | 稳定 ProjectId、资源可见性、操作授权及拒绝语义 |
| Repository / External Resource | 稳定资源身份、归属关系、读取/写入授权与版本定位 |
| Model Provider | 请求身份、模型标识、输入/输出边界、超时与重试语义 |
| Tool Capability | 工具身份、参数契约、能力范围、授权策略、确认要求、幂等与结果核验 |
| AI-PM CUT Intake | 用户确认凭据、CUT DTO 版本、来源关系、幂等键、受理回执和错误语义 |
| Cognition Consumers | 按 CUT Protocol V1 提供各自独立的 reservation、submission、ACK、终态结果与 callback 契约 |

每项接口都必须定义调用方身份、被调用方权威、允许的操作、失败语义和恢复方式。不得仅通过共享数据库或读取对方内部表实现集成。

## 9. 明确不在本阶段设计的内容

1. Product Domain Model、Product–Project 基数及 Product 级权限 schema。
2. Goal-chat / Product / Project 的数据库表、外键、索引和迁移。
3. 外部系统 REST / RPC 路由、认证 token、签名和 wire DTO。
4. 模型供应商选择、路由算法、Prompt 模板和 SDK。
5. 工具注册中心、工具分类目录、沙箱和通用风险评分系统。
6. 完整多人协作 ACL、团队邀请和共享编辑。
7. CUT 的新生命周期、第二套分发器或 Goal-chat 结果回调镜像。
8. 各 Cognition 服务的内部实现、Git 工作流和领域决策规则。

这些内容由相应权威领域或后续专门技术设计负责。

## 10. 设计结论

Goal-chat 的外部系统集成采用以下最小边界：

- Goal-chat 独立拥有讨论、消息、Subject 上下文、Execution 和 Context Manifest。
- Owner Scope 说明讨论归属；Work Scope 说明涉及哪些资源；Authorization 决定能否访问或操作资源。
- Product / Project / Repository 的身份和权限由各自权威系统提供；Product 依赖未就绪时 fail closed。
- 模型供应商只提供推理；LLM 可以提出工具调用，但服务端独立验证能力、资源权限、操作权限和必要的人类确认。
- Goal-chat 完成后，Goal-chat 将用户选定成果整理为认知变更候选材料及来源关系，并交接给 AI-PM；候选材料不是 CUT 对象。
- AI-PM 基于候选材料创建并拥有正式 CUT，负责用户逐条 Review / 确认的权威记录、冻结、分发和跟踪；KB、PC、ProjC 各自独立决定。
- 用户确认界面可以由 Goal-chat 呈现，但权威确认动作和记录属于 AI-PM CUT workflow。
- Goal-chat 不复制正式 Goal、知识事实或 CUT 生命周期，也不追踪外部消费结果。
- 所有外部集成都通过明确身份、授权、幂等、受理与恢复契约完成。

本契约完成了 HCI-01 Goal-chat 的主要外部责任边界定义。它没有确定具体接口 schema 或技术实现，也没有批准实现工作。后续应对本契约与领域模型、执行契约及 CUT Protocol 进行一次交叉一致性审查，再决定是否进入具体接口规格设计。

本文仍为 PROPOSED；文档审查通过不等于实现授权。
