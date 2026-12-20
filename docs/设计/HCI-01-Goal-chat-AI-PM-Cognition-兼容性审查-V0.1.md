# HCI-01 Goal-chat × AI-PM / Cognition 工程架构兼容性审查 V0.1

- 日期：2026-12-20
- 状态：**READ-ONLY ARCHITECTURE REVIEW — CONDITIONAL PASS WITH BLOCKING MAPPING GAPS**
- 审查范围：Goal-chat 概念基线与 AI-PM 当前默认分支、Cognition 独立重构基线及 CUT 协议的兼容性
- AI-PM 代码基线：`Idevance/ai-pm` `master`，审查时观测 commit `82529535f1356e0e9e5e7954f738a1336a89ca5c`
- Cognition 规范基线：`Idevance/dev-ai-om` 当前 `main` 上的 IV-COG-REWRITE-001 与 CUT Protocol Baseline V1
- Cognition 实现仓库：`Idevance/congition`；其 README 声明设计基线已建立、实现尚未开始
- 本审查不修改 AI-PM / Cognition 实现仓库，不创建 PR，不启动实现或测试

## 1. 结论

Goal-chat 的产品概念可以复用 AI-PM 已有的 Conversation 消息承载、Context Anchor、Context Item、Response Envelope、交互写回及 Execution Group / Execution Graph 等相关基础设施；没有必要另建一套 LLM 消息引擎或响应卡协议。

但当前工程模型**不能直接承载 Goal-chat 的完整产品语义**。发现四个关键映射缺口：

1. **归属范围不匹配（阻断）**：当前 `ai.conversation` 强制绑定单一 `project_id`，而 Goal-chat 默认归属 Product，且可跨多个 Project 协作。当前模型没有直接表达 Product 级 Goal-chat 的归属字段或关系。
2. **Subject / 消息归属缺失（阻断）**：当前 `ai.conversation_message` 没有原生 `subject_id`、派生路径或 ForkMessage 语义。仅靠 UI 当前 Subject 或消息 metadata 不能替代权威消息归属与分支可见性规则。
3. **生命周期不匹配（阻断）**：当前 Conversation 只有 `active / archived`；Goal-chat 要求 `Active / Completed / Cancelled`。不能把 archived 直接解释为 Completed 或 Cancelled，也不能将 Goal 状态映射成 Conversation 状态。
4. **Goal / Subject 领域对象尚未建立映射（阻断）**：现有 Context Item 是业务对象引用清单，支持 Requirement / Design / ADR / Knowledge / Document / Task；不是 Goal、Subject 或 Goal-chat 的领域模型。

因此本轮判定为：**采用“先评估复用，合用则复用，不合用才独立创建”的架构原则。** 当前证据说明 Conversation 的消息存储能力有复用价值，但现有 Conversation 实体尚不能原样承载 Goal-chat 的完整语义。必须分别评估 Goal-chat 与 Subject 的存储适配性；不得预先规定二者必须共用一个 Conversation，也不得预先规定必须新建两套对话存储。若现有 Conversation 经最小、向后兼容的扩展即可满足要求，应优先复用；若必须扭曲其 Project 会话语义、破坏权限边界，或无法正确表达 Subject 派生历史，则应为不适配的那一层独立创建领域存储，并尽可能复用现有消息协议、模型调用、上下文构建和交互能力。

## 2. 已核实的 AI-PM 现有能力

### 2.1 Conversation 与 Message

代码来源：
- `migrations/0001_baseline.sql`，`ai.conversation` 与 `ai.conversation_message` 表定义；
- `crates/pm-application/src/ai_conversations.rs`；
- `crates/pm-api/src/routes.rs` 中 Conversation 路由挂载。

已核实的当前结构：

| 当前能力 | 工程事实 | 对 Goal-chat 的影响 |
|---|---|---|
| Conversation 身份 | UUID 主键 | 可作为底层讨论线程身份候选 |
| Tenant 归属 | `tenant_id NOT NULL` | 可保留租户隔离 |
| Project 归属 | `project_id NOT NULL` | 无法直接表达默认 Product 级归属或一个讨论空间跨多个 Project |
| Principal 归属 | `principal_id NOT NULL` | 当前查询/读写按单一创建主体过滤；团队共享和授权访问需要明确适配 |
| Conversation 状态 | CHECK 仅 `active / archived` | 不等价于 Goal-chat 生命周期 |
| Message | `conversation_id`、role、content、content_type、metadata、created_at | 有原始消息承载；没有显式 Subject 归属字段 |
| Message Role | user / assistant / system | 足以承载统一团队界面的消息角色，不代表固定 8 个专业角色已有独立运行时 Agent |

`create_conversation` 需要 tenant_id、project_id、principal_id；`list_conversations` 与 `fetch_conversation` 按 tenant、project、principal 过滤。现有模型是 Project 工作区中的用户会话，不是 Product 级 Goal-chat 聚合。

### 2.2 Context Anchor

代码来源：
- `migrations/0003_conversation_context_anchor.sql`
- `crates/pm-application/src/ai_conversations.rs` 中 `ContextAnchor` 校验与建会话逻辑。

已核实：
- Context Anchor 在创建 Conversation 时定格；
- 锚点为 Project / Repository 线程作用域定位；
- 允许字段白名单为 project_id、project_name、repository_name、default_branch、repository_role；
- project_id 必须与 Conversation 的 project_id 一致；
- 锚点不是消息级 Subject，也不是 Goal-chat 生命周期容器。

结论：Context Anchor 可以继续作为底层 Project / Repository 工作范围定位，但不能承担 Goal-chat 的 Product 归属、Subject 树或当前 Subject 状态。

### 2.3 Context Item

代码来源：
- `migrations/0019_conversation_context_item.sql`
- `crates/pm-application/src/ai_context_items.rs`

当前对象类型白名单：
- requirement
- design
- adr
- knowledge
- document
- task

Context Item 只保存对象定位与版本引用，不保存正文；具有 attachment（attached / detached）、lifecycle（active / inactive / pending / unavailable）及 read_only 属性；服务端在注入时重新读取对象并复核版本/内容哈希。

结论：
- Context Item 适合继续表达“当前讨论可引用哪些业务对象”；
- 它不等于 Subject；
- 它不等于 Subject 派生关系；
- 它不等于消息历史可见性；
- 不应通过把 Goal / Subject 塞进现有对象类型白名单来绕过领域建模。

### 2.4 Response Envelope 与交互写回

代码来源：
- `crates/pm-application/src/ai_interaction_envelope.rs`
- `migrations/0005_conversation_interaction.sql`
- `crates/pm-application/src/ai_interactions.rs`

当前 Response Envelope 有八类：
`informational`、`recommendation`、`proposal`、`question`、`decision`、`artifact`、`action-request`、`execution-result`。

当前状态词表有十一项，终态五项：accepted、rejected、deferred、resolved、failed。交互写回由 `ai.conversation_interaction` 作为权威记录；同一消息一条交互生命周期，拒绝需 reason，decision 需 option_id。

结论：
- Goal-chat 的团队回复、建议、提问、决策讨论和执行结果可优先映射到既有 Envelope 类型；
- Goal-chat 的 Active / Completed / Cancelled 不是 Envelope 状态；
- Goal / Subject Pending / Confirmed 或 Active / Inactive 也不是 Envelope 状态；
- 不应为了 Goal-chat 生命周期扩展 Response Envelope 白名单；
- Goal / Subject 的用户确认若需要持久化，应使用其领域对象自己的确认语义，而不是把消息卡片 accepted 当作 Goal Confirmed。

### 2.5 Execution Context

当前 AI-PM 已有面向 Task / Run 的 RunContract 与 Run Context，包含 Goal 快照、Project/Repository 范围、Task、Deliverable、验收标准和知识引用等执行信息。另有 Execution / Run 派发、租约和执行状态管理。

结论：
- Goal-chat 内部需要调用模型、工具或执行分析时，可评估复用现有执行组织与执行上下文能力；
- Goal-chat 讨论本身不是 Task，也不应为了每轮 LLM 推理都创建用户可见 Task；
- RunContract 是执行契约，不是 Goal-chat / MainConversation 的持久化领域模型；
- 本次未验证把 Goal-chat 对话直接接入现有 RunContract 的端到端路径，不能宣称已存在该映射。

## 3. Goal-chat 与现有实体的逐项映射判定

| Goal-chat 概念 | 现有 AI-PM 候选 | 判定 | 说明 |
|---|---|---|---|
| Goal-chat | ai.conversation | 候选复用，需适配性评估 | 消息容器能力可复用；Project 强绑定、单 Principal 访问和生命周期不匹配，评估可否通过兼容扩展解决 |
| MainConversation | ai.conversation + conversation_message | 候选复用，非预先决定 | 评估一对一复用是否满足 Product / Project 归属、权限、生命周期和消息历史要求；不满足时再采用独立存储 |
| Goal | Project Goal / Requirement / Task 等 | 不可直接映射 | 这些是不同权威、不同生命周期对象；Goal-chat Goal 五字段与 Pending / Confirmed 是新领域语义 |
| Subject | ai.conversation / 独立 Subject 存储 | 尚待评估 | Context Item 不是 Subject；需评估 Conversation 是否能以共享消息引用/分支可见性承载 Subject，若不能则独立创建 Subject/消息关系存储 |
| Subject 派生 | Conversation message / 独立 lineage 关系 | 缺失，需评估 | 当前 schema 未体现 ParentSubjectId / ForkMessageId；若无法以兼容方式表达共享前缀与派生后隔离，则独立实现分支关系，不复制原始消息 |
| Current Subject | 无明确持久化字段 | 缺失 | 目前不能证明服务端每轮执行会基于当前 Subject 构造隔离上下文 |
| Goal-chat Completed / Cancelled | conversation.status archived | 不可映射 | archived 没有表达完成与取消的语义差异 |
| 跨 Subject 引用 | Context Item / Public Outputs | 部分复用 | 可复用对象引用和版本锚点原则；Subject 间认知引用不是现有 Context Item 的同义词 |
| 团队八角色 | Message role / Envelope identity | 部分复用 | 可表达发言者身份/来源；没有证据表明现有消息角色已实现八角色职责契约和 Team Lead 协调模型 |
| CUT 草稿与确认 | Envelope proposal / decision + interaction | 仅可复用呈现部分 | CUT 是独立不可变工作项；Proposal 卡片和 interaction 记录不等于 CUT 生命周期 |
| CUT 分发 | 当前 AI-PM Task / Run Dispatch | 不可直接映射 | Task/Run 是执行工作流；CUT Protocol 定义另一种 AI-PM 拥有的认知更新工作项，具体 wire contract 仍 TBD |

## 4. Cognition 与 CUT 的兼容性

### 4.1 Cognition 新架构

`Idevance/congition/README.md` 声明：
- KB、PC、ProjC 是三个独立认知权威；
- PC 引用 ProjC 技术对象，不重新定义对象；
- KB 可以记录或引用其他领域内容，但不替代其权威；
- `Idevance/congition` 是独立重写仓库；
- 设计基线已建立，服务代码、数据库 schema、迁移、API 和部署拓扑尚未建立。

因此，Goal-chat 不应依赖 AI-PM 旧 KB/PC/ProjC 物理表、旧服务 API 或旧 schema 作为未来 Cognition 实现契约。

### 4.2 CUT Protocol Baseline V1

规范来源：`Idevance/dev-ai-om/protocol/CUT-PROTOCOL-BASELINE-V1.md`。

已核实的协议基线：
- CUT 是 AI-PM 拥有的不可变、一次性 Cognition Update Task；
- LLM 帮助形成 CUT 内容，但不能代替用户确认；
- 用户逐条确认 CUT；确认后 AI-PM 冻结内容并计算 digest；
- 每个已确认 CUT 都分发给 KB、PC、ProjC，三方独立判断；
- AI-PM 拥有 CUT 身份/内容生命周期、用户确认记录和分发跟踪；
- KB / PC / ProjC 各自拥有消费决定和领域事实；
- 请求 UUID 由每个服务分别生成；持久 ACK、幂等提交、回调和独立终态有行为定义；
- 具体 HTTP 路由、认证、JSON 字段、payload 限制和部署拓扑仍 TBD；
- 协议状态是 Proposed — Owner-confirmed design baseline; wire-level details remain TBD。

### 4.3 当前实现状态的边界

本轮在 AI-PM 当前默认分支进行 CUT 关键词、cut_id、cognition_update 等代码/文件搜索，没有找到可确认的 CUT V1 完整实现入口；AI-PM 现有代码中可见的旧 Cognition 物理域已在迁移 0067 退役。Cognition README 也明确表示新服务实现尚未开始。

因此必须区分：
- **CUT V1 是已建立的跨领域行为设计基线**；
- **CUT V1 不是已验证完成的端到端实现**；
- Goal-chat 可以按 CUT V1 生成符合其未来 DTO 的内容草稿，但具体与 AI-PM CUT 工作项 API 的接入尚不能宣称已存在；
- Goal-chat 不得自行创建第二套 CUT 生命周期、分发器或服务回调状态机。

## 5. 兼容性缺口与风险登记

| ID | 缺口 | 严重度 | 证据 / 原因 | 设计阶段必须解决的问题 |
|---|---|---|---|---|
| GC-INT-01 | Product 级 Goal-chat 与 Project 强绑定 Conversation 不兼容 | P0 / Blocking | `ai.conversation.project_id NOT NULL`；Context Anchor 也必须匹配 Project | Goal-chat 是否独立拥有 Product / Project 归属，再关联一个或多个底层 Conversation；不得伪造一个主 Project |
| GC-INT-02 | Message 缺少 Subject 归属 | P0 / Blocking | `ai.conversation_message` 无 subject_id / fork lineage | 如何权威记录消息产生时所属 Subject，并支持共享前缀与派生后隔离 |
| GC-INT-03 | Subject / Goal / Goal-chat 领域对象映射缺失 | P0 / Blocking | Context Item 类型白名单不含这些领域对象，且语义不同 | 定义最小 Goal-chat 领域聚合与标识，不把 Context Item 改造成 Subject |
| GC-INT-04 | 生命周期状态不兼容 | P0 / Blocking | Conversation 仅 active / archived | 分离 Goal-chat lifecycle、Conversation storage/lifecycle、Goal status、Subject status |
| GC-INT-05 | 单 Principal 访问模型与团队共享讨论模型之间的关系未定义 | P1 | Conversation 查询和消息访问按 principal_id 过滤 | 定义团队/授权参与访问；保持租户隔离和 fail-closed 权限，不默认开放共享 |
| GC-INT-06 | Product Goal 与 Project Goal 语义混淆风险 | P1 | 现有 Project Goal 是 Project 正式目标，不等于 Goal-chat 中用户逐步形成的 Goal | 保持讨论候选 Goal 与正式 Project Goal / Product Cognition 区分，明确用户选择后的转化关系 |
| GC-INT-07 | 跨 Project 讨论范围和上下文注入规则 | P1 | Conversation 锚点与 Context Item 都按单 Project 校验 | 区分 Goal-chat 归属与执行/引用涉及的 Project 集合；按授权按需引入上下文 |
| GC-INT-08 | CUT V1 传输与实现尚未完成 | P1 | Protocol wire-level TBD；Cognition 实现未开始；AI-PM 未发现可确认完整 CUT 实现 | 后续在 AI-PM / Cognition 各自边界内完成 CUT DTO、API、认证、幂等、回调和恢复设计 |

P0 表示进入 Goal-chat 详细工程设计前必须解决的模型缺口，不代表当前系统发生运行故障或安全漏洞。

## 6. 推荐兼容方向

### 6.1 不新建第二套聊天引擎

复用现有：
- Conversation Message 的消息内容、角色、时间和 metadata 承载能力；
- Conversation 消息分页、读写和历史访问机制（在解决归属与授权模型后）；
- Context Anchor 的 Project / Repository 工作范围定位能力；
- Context Item 的业务对象引用、版本锚定与服务端复核机制；
- Response Envelope 八类响应契约与 fail-closed 校验；
- conversation_interaction 的卡片交互持久化能力；
- 现有模型调用、工具调用与 Execution Group / Execution Graph 执行组织能力。

### 6.2 分层评估 Conversation 复用，不预设存储方案

采用以下决策规则：

1. **Goal-chat / MainConversation 层**：先评估现有 AI-PM Conversation 是否能通过最小、向后兼容的调整，支持 Product 或 Project 归属、跨 Project 工作范围引用、团队授权访问，以及与 Goal-chat 分离的生命周期。若能满足，复用现有 Conversation 作为消息存储；若不能，才为 Goal-chat 创建独立的 Conversation 存储/适配层。
2. **Subject 层**：单独评估现有 Conversation 是否能支持 Subject 的消息组织和上下文语义。Subject 是主题及上下文边界，不天然等于独立 Conversation。若现有 Conversation 可以在不复制消息的前提下，正确表达消息归属、ForkMessageId、共享历史和派生后隔离，则复用；若做不到，才建立独立的 Subject / lineage / message-reference 存储模型。
3. **消息只保存一份**：无论复用还是独立创建领域存储，原始消息内容应只有一个权威存储位置。Subject 派生通过引用和可见性规则实现，不复制父分支消息正文。
4. **能力复用优先**：即使 Goal-chat 或 Subject 需要独立存储，也应优先复用 AI-PM 已有消息协议、模型调用、Response Envelope、交互持久化、Context Item、上下文构建和执行组织能力；不因存储不适配而复制整套聊天引擎。

候选领域概念仍包括：GoalChat、MainConversation、Goal、Subject、Subject lineage、CurrentSubject。它们是待映射的概念，不是已经决定要创建的数据库表或服务。最终选择应由适配性评估证据决定，而不是先选存储再强行调整领域概念。

### 6.3 状态分层

不得把多个状态机压进 Conversation.status 或 Envelope.status：

| 层 | 状态 |
|---|---|
| Goal-chat | Active / Completed / Cancelled |
| Goal | Pending / Confirmed |
| Subject | Active / Inactive |
| Current Subject | 当前焦点引用，不是状态 |
| AI-PM Conversation | 当前 active / archived 现状，映射方案待定 |
| Response Envelope | 现有 11 项交互表现状态 |
| CUT | 按 CUT Protocol V1 的 AI-PM 工作项与每服务消费状态 |

### 6.4 Goal-chat 与正式 Cognition 变更

- Goal-chat 讨论期间，不直接写 KB / PC / ProjC；
- Goal-chat Completed 后，用户选择最终成果；
- LLM 生成符合 CUT DTO 的草稿；
- 用户逐条确认；
- 后续由 AI-PM 的 CUT 权威流程分发给 KB / PC / ProjC；
- 不把 Goal-chat 的 Completed、Goal Confirmed 或 Envelope accepted 误当成 CUT Confirmed。

## 7. 建议的下一步设计顺序

本轮只形成兼容性结论，不启动实现。后续建议按以下顺序进行设计：

1. **Goal-chat Conversation 适配性**：逐项评估 Product / Project 归属、跨 Project 工作范围、团队授权访问、生命周期分离；比较兼容扩展现有 Conversation 与独立存储的成本及兼容性。
2. **Subject Conversation 适配性**：独立评估 Subject 是否适合使用现有 Conversation；验证消息唯一存储、ForkMessageId、共享前缀可见性、派生后隔离、Current Subject 和服务端上下文构造。无法满足时再设计独立 Subject / message-reference 存储。
3. **生命周期映射**：Goal-chat Completed / Cancelled 与底层 Conversation active / archived 的关系，明确取消与完成不能混淆。
4. **Goal / Subject 领域模型**：五字段 Goal、三字段 Subject、确认与派生关系的最小数据契约。
5. **上下文复用**：Context Anchor / Context Item / Public Outputs 如何被安全组合，不扩展它们的现有语义。
6. **CUT 接入边界**：等 AI-PM CUT wire contract 和 Cognition 服务契约准备好后，定义 Goal-chat 成果如何进入现有 AI-PM CUT 生命周期。

优先解决第 1、2 项，因为它们决定 Goal-chat 与 Subject 是否适合复用现有 Conversation。两者必须分别评估，不能把“Goal-chat 复用”自动推导为“Subject 也必须复用”，也不能反向推导。其余设计不要先行固化成 schema 或 API。

## 8. 最终判定

**CONDITIONAL PASS — EVALUATE CONVERSATION REUSE SEPARATELY FOR GOAL-CHAT AND SUBJECT; REUSE WHEN FIT, CREATE SEPARATE STORAGE ONLY WHEN THE EXISTING MODEL CANNOT FIT WITHOUT SEMANTIC DISTORTION.**

可以优先复用消息、上下文锚点、Context Item、Envelope、交互记录和执行基础设施。Goal-chat 与 Subject 的 Conversation 适配性必须分别验证；当前 Conversation 不能原样承载全部领域语义，但这不等于必须独立创建。只有在 Product / Project 归属、权限、生命周期或 Subject 派生历史无法通过合理兼容扩展解决时，才为相应层独立创建存储。

CUT / Cognition 方向与 Goal-chat 设计兼容，但 CUT 传输绑定和 Cognition 新服务实现尚未就绪。Goal-chat 设计必须依赖其规范行为基线，而不能声称复用一条已经完整落地的端到端链路。

## 9. 授权与审查边界

本审查依据用户已授权助手继续推进设计审查和归档文档的范围形成。它是 AI 的架构兼容性审查，不冒充 Owner 最终批准。

本轮只读取 GitHub 源码、迁移、架构文档和协议文件，并在中央设计仓库归档本审查报告。未修改 `Idevance/ai-pm`、`Idevance/congition` 或其他实现仓库；未创建 PR；未运行构建或测试；未执行数据库、API、CI、部署或 CUT 操作。

## 10. 证据索引

### AI-PM（审查基线 `82529535f1356e0e9e5e7954f738a1336a89ca5c`）

- [Conversation / Message schema — migrations/0001_baseline.sql](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/migrations/0001_baseline.sql)
- [Context Anchor — migrations/0003_conversation_context_anchor.sql](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/migrations/0003_conversation_context_anchor.sql)
- [Conversation interaction — migrations/0005_conversation_interaction.sql](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/migrations/0005_conversation_interaction.sql)
- [Context Item — migrations/0019_conversation_context_item.sql](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/migrations/0019_conversation_context_item.sql)
- [Conversation application service](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/crates/pm-application/src/ai_conversations.rs)
- [Context Item application service](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e7954f738a1336a89ca5c/crates/pm-application/src/ai_context_items.rs)
- [Response Envelope contract](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/crates/pm-application/src/ai_interaction_envelope.rs)
- [Chat context builder](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e7954f738a1336a89ca5c/crates/pm-ai/src/chat_context.rs)

### 中央规范

- [CUT Protocol Baseline V1](https://github.com/Idevance/dev-ai-om/blob/main/protocol/CUT-PROTOCOL-BASELINE-V1.md)
- [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](https://github.com/Idevance/dev-ai-om/blob/main/docs/认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- [Cognition implementation repository README](https://github.com/Idevance/congition/blob/main/README.md)

## 修订记录

- 2026-12-20：读取 AI-PM master 代码基线、Conversation 相关迁移与服务、Context Item、Envelope、Chat Context、CUT Protocol V1、Cognition 独立重构架构基线及 Cognition README；形成只读兼容性审查结论。未触碰实现仓库。
- 2026-12-20：根据 Owner 对 Conversation 复用策略的进一步明确，修订结论为“Goal-chat 与 Subject 分别评估；合用则复用，不合用才独立创建”；不再预设两者必须采用同一存储结构。


## 11. Goal-chat 与 Subject 的 Conversation 适配性评估（2026-12-20 补充）

本节是对第 1、5、6、7 节的证据化细化。审查仍为只读；没有修改 AI-PM 实现。AI-PM 代码按 `master` 当前默认分支核验，并通过 `fetch_commit(master)` 确认其 HEAD 为 `82529535f1356e0e9e5e7954f738a1336a89ca5c`。以下将代码事实（Observed）与架构推论（Inference）及推荐（Recommendation）分开。

### 11.1 Goal-chat / MainConversation 适配性

#### 11.1.1 现有模型事实（Observed）

1. **Conversation 是强 Project 作用域。**
   - `ai.conversation` 的 `tenant_id`、`project_id`、`principal_id` 均为 NOT NULL；状态 CHECK 仅允许 `active / archived`。
   - `create_conversation` 必须接收 tenant、project、principal；创建后按这三个归属字段读取。
   - `list_conversations`、内部 `fetch_conversation`、`append_message`、`list_messages` 均以 tenant + project + principal + conversation 作为访问边界。
   - REST 路由固定为 `/v1/pm/projects/{project_id}/conversations`；创建、列表、追加、消息读取均先执行 `require_project_visible`。
   - 现有 API 没有 Project-less Conversation 或跨 Project Conversation 的表达方式。

2. **Conversation 是 Principal 私有，而非天然团队共享。**
   - 查询与写入均检查 `principal_id`，跨属主按 404 隐藏。
   - 这与单一用户通过统一界面和 LLM 软件团队讨论并不冲突；但不能据此推导出其他人类成员可访问同一 Goal-chat。
   - 目前没有在 Conversation 这一层看到可用于 Goal-chat 的显式 participant / grant / share 关系。

3. **Context Anchor 同样是 Project 语义。**
   - `ContextAnchor` 的白名单仅有 `project_id`、`project_name`、`repository_name`、`default_branch`、`repository_role`。
   - 锚点中的 project_id 必须与 Conversation.project_id 一致；仓库名和分支还会校验属于该 Project。
   - 注释明确将其定义为线程级 Project / Repository 定位快照，而不是独立的讨论归属或领域对象。

4. **模型上下文构建依赖单一 Project。**
   - `conversation_reply` 的待回复记录携带 tenant_id、project_id、principal_id 和 context_anchor。
   - `build_chat_context` 通过 tenant_id + project_id 读取项目画像、项目记录，并按锚点读取仓库事实。
   - 因此，当前模型回复管线不只是 API URL 带有 project_id；它的模型选择、上下文注入和调用记录也把 Project 当作基础作用域。

5. **Product 业务主体当前不存在。**
   - AI-PM 的 Phase 4 现状审计报告记载：没有 Product 业务实体表、服务、仓储、路由或 UI；`product_profile` / `product_vision` 等只是每个 Project 下的 PC 认知对象单例，不是跨 Project 的 Product 身份。
   - 同一审计还指出当前资产权限主要以 Project 成员可见性和 Project 级治理角色为基础；没有已落地的 Team / Product 级资产授权面。
   - 因而，不能把现有 Project 的 product_profile 当成 Goal-chat 的 Product 归属 ID，也不能假设 Product 权限已经存在。

6. **生命周期确实独立。**
   - 当前 Conversation 的 active / archived 只有存储会话语义；数据库没有 Completed 与 Cancelled 的区别。
   - Goal-chat 的 Active / Completed / Cancelled 不能无损映射到该状态列。即使底层 Conversation 在 Goal-chat 终止后归档，Goal-chat 仍需保留自己的终止原因和生命周期状态。

#### 11.1.2 适配性判断（Inference）

| 候选方式 | 适配性 | 主要问题 |
|---|---|---|
| 原样复用现有 Project Conversation | 不适配 Goal-chat 的默认归属 | 默认 Product 归属、跨 Project 工作范围和 Project-less 讨论均无法表达；不能伪造一个主 Project |
| 通过兼容扩展复用 Conversation / Message 存储 | **有条件适配，优先候选** | 需要把讨论归属与工作范围分开；支持 Product / Project 作用域；保留现有 Project API 和权限语义；生命周期独立 |
| 为 Goal-chat 另建一套 Conversation 与 Message 存储 | 可行但不优先 | 会复制消息分页、追加、上下文构建、模型回复、Envelope 和交互持久化等能力；不解决 Product 主体与权限模型本身 |

关键区分：
- **Goal-chat 归属**回答“这次讨论属于哪个 Product，或在明确情况下属于哪个 Project”；
- **工作范围 / Context**回答“讨论过程中涉及哪些 Project、Repository 和业务对象”；
- 归属不应由当前正在查看的 Repository 或本轮修改代码的 Project 推导；
- Product 归属不应被压缩成一个任意 Project 的 project_id；
- 当前 Goal-chat 是单用户与 LLM 软件团队的讨论模型，现有 principal ownership 可以作为 V1 的用户访问边界候选；如果未来要求多人类协作访问，再单独定义授权关系，不应为了尚未确认的需求提前引入通用共享 ACL。

#### 11.1.3 推荐（Recommendation）

**推荐复用现有 Conversation / Message 核心存储和聊天引擎，但不原样复用现有 Project-only Conversation 契约。**

目标方向如下（仅为架构建议，不是已批准 schema）：

1. Goal-chat 领域对象拥有自己的生命周期与归属语义；其 MainConversation 仍作为唯一原始消息流。
2. 现有 Conversation 的作用域模型需要能够表达 Product-scoped 与 Project-scoped 讨论，同时保留现有 Project Conversation 的向后兼容路径。具体可采用作用域抽象或专用关联结构，尚不决定字段、表或迁移。
3. Product 级 Goal-chat 的 Product 身份必须依赖正式 Product 主体或明确的稳定 Product 引用；在 Product 主体尚未落地前，不应把 Project 级 product_profile 冒充 Product。
4. Goal-chat 归属与涉及的 Project 集合分开管理。跨 Project 的上下文注入仍逐个遵守各 Project 的可见性与授权，不因 Goal-chat 归属 Product 而绕过 Project 权限。
5. Goal-chat lifecycle 与 Conversation active / archived 分离。底层归档可以是终止后的存储操作，但不能承担 Completed / Cancelled 的业务语义。
6. V1 若仍是一位用户与 LLM 团队对话，保留 principal 级访问边界即可；若增加其他人类参与者，再定义显式授权机制。
7. 不因 Goal-chat 领域对象独立，就另建一套 Message、模型调用或 Envelope 引擎。

**结论：Goal-chat 层不是“原样复用”，而是“扩展归属语义后复用 Conversation / Message 核心”。** 目前不建议为 Goal-chat 单独复制消息存储与聊天引擎。Product 主体缺失是该方向的前置领域依赖，必须与 Product 建模协调。

### 11.2 Subject / Message 历史适配性

#### 11.2.1 现有消息模型事实（Observed）

1. **消息具有独立身份，但没有 Subject 或 Fork 语义。**
   - `ai.conversation_message` 有 UUID `id`、`conversation_id`、role、content、content_type、JSONB metadata、created_at。
   - schema 没有 `subject_id`、`parent_message_id`、`fork_message_id`、message sequence 或 lineage 字段。
   - 未发现现有 Conversation fork / branch / thread relation 实体。

2. **metadata 是可扩展观测载体，不是现成的消息归属契约。**
   - metadata 默认 `{}`，当前用于记录模型名、延迟、token 用量、上下文注入记账等。
   - 交互写回会更新 metadata 中的 `envelope` 子树。
   - 本轮没有发现对 message metadata 的统一 Subject schema 校验或数据库 CHECK。
   - 因此 metadata 可以作为辅助观测信息，但不能仅凭写入 `metadata.subject_id` 就认为 Subject 归属、历史可见性和权限已得到权威保证。

3. **消息读取是整个 Conversation 的线性读取。**
   - `list_messages` 以 conversation_id 读取消息，使用 created_at 与 id 的双键排序和 keyset 游标；没有 Subject 过滤参数。
   - `conversation_reply.load_history` 读取整个 Conversation 最近的 user / assistant 消息，按时间升序送入模型；不会按当前 Subject、ParentSubjectId 或 ForkMessageId 过滤。
   - 当前上下文构建也以 Conversation 的 project_id 和 context_anchor 为入口，不接收 Current Subject 或 lineage 参数。

4. **消息写入有部分可复用的串行化机制。**
   - `append_message` 在事务中对 Conversation 行执行 `FOR UPDATE`，然后插入消息并刷新会话时间；同一应用写入路径因此按 Conversation 行串行化。
   - AI 回复也通过 `append_message` 写回；DK-A 用户消息路径有自己的事务与 Conversation 行锁。
   - 这为一个 MainConversation 内的顺序写入提供了可复用基础。
   - 但当前没有独立的单调递增 message sequence。分页使用 `(created_at, id)` 是稳定、可重复的排序游标；id 是随机 UUID，不能单独代表真实因果先后。若两条消息拥有相同 created_at，UUID 次序只是确定性决胜键，不保证等于实际追加顺序。Fork 边界不能未经验证就把这个排序等同于严格的消息因果顺序。

5. **原始消息只有一个现存存储位置。**
   - 当前 Message 行归属一个 conversation_id，内容直接存储在该行。
   - 没有发现共享消息前缀或 message-reference 存储能力。
   - Subject 派生要求复用原消息，而不是复制消息正文；这需要新增可见性/引用关系，而不是复制 Conversation 历史。

#### 11.2.2 三种候选方式比较（Inference）

| 候选方式 | 适配性 | 主要问题 |
|---|---|---|
| 一个 MainConversation 内按 Subject 过滤消息 | **最符合当前产品模型，推荐** | 需要权威记录消息产生时的 Subject、Subject 父子派生关系、ForkMessageId 可见性规则；读取 API、AI worker、上下文构建必须统一执行过滤 |
| 一个 Subject 一个 Conversation，共享消息前缀 | 当前结构不适配 | conversation_message 以单一 conversation_id 为归属；共享前缀需要跨 Conversation 消息引用或改变消息主归属。否则只能复制消息，违反“原始消息只保存一份” |
| 完全独立的 Subject / Message 存储 | 技术上可行，但过度 | 会重新实现消息身份、追加、分页、模型回复、交互和消息唯一性；没有证据表明现有消息表无法通过 lineage 扩展支持 Subject |

#### 11.2.3 ForkMessageId 的精确语义与风险

已确认的领域语义是：
- Subject 以 ParentSubjectId 表示派生关系；
- ForkMessageId 指定从 Parent 的哪条 MainConversation 消息开始继承；
- 派生前共享必要历史，派生后各自独立；
- 原始消息只存一份；子 Subject 不复制 Parent 消息正文。

要使该语义在工程上成立，至少必须满足：

1. ForkMessageId 必须指向同一个 MainConversation 中、且属于 Parent Subject 当前可见历史的消息；不能只校验消息存在。
2. 子 Subject 可见 Parent 在 ForkMessageId 及之前的有效历史，但不可见 Parent 在该 ForkMessageId 之后的消息。
3. Parent 的祖先 Subject 历史需要递归按各层 ForkMessageId 截断；不能把 Parent 的全部消息无条件继承给后代。
4. 派生后的消息必须明确归属于其产生时的 Subject；切换 Current Subject 后，旧 Subject 的后续消息不得进入新 Subject 历史。
5. 嵌套派生（A → B → C）必须沿 lineage 逐层应用 fork 边界，得到唯一、可解释的可见消息集合。
6. Fork 边界需要稳定的因果顺序依据。现有 `(created_at, id)` 可用于确定性分页，但随机 UUID 不能保证同时间戳消息的真实追加先后。工程设计需要增加可靠顺序依据，或采用不依赖模糊时间比较的明确消息引用关系；本审查不指定具体字段或表。
7. 消息追加、创建派生 Subject、切换 Current Subject 与 AI worker 取待回复消息之间必须有一致的并发规则，避免用户消息写入后切换 Subject 导致回复加载错误 Subject 的上下文。

#### 11.2.4 推荐（Recommendation）

**推荐一个 Goal-chat 对应一个 MainConversation；所有 Subject 共享同一份原始消息存储，通过 Subject lineage 和消息归属/可见性规则实现分支。**

具体方向（不是最终 schema）：

- 继续复用 `ai.conversation_message` 的原始消息内容、消息 ID、role、content 和 metadata，不按 Subject 复制消息正文。
- 为消息建立权威的“产生时所属 Subject”信息；可采用消息归属列或独立关联结构，具体方案待 schema 设计。
- Subject 自身保存 ParentSubjectId 与 ForkMessageId 语义；派生历史由服务端按 lineage 解析。
- `list_messages`、消息分页、MainConversation 的 AI history loader、待回复扫描、回复生成和上下文构建必须共用同一条 Subject 可见性规则。只在前端过滤消息不合格。
- 用户消息写入时固定当前 Subject 身份；AI worker 必须以该条待回复消息的 Subject 身份构造历史，而不能在执行时简单读取“最新 Current Subject”。
- ForkMessageId 必须锚定可验证的消息顺序；现有 created_at/id 游标不应直接被当成严格因果序号。
- 跨 Subject 引用仍按既有“引用，不复制”原则处理；引用其他 Subject 不改变其消息归属和可见性。

**结论：Subject 不需要独立 Conversation，也不需要第二套 Message 存储；需要在现有 MainConversation 消息存储上增加权威 lineage / visibility 能力。** 当前代码尚不具备这些能力，不能宣称仅添加一个 metadata 字段即可完成适配。

### 11.3 两项评估后的统一架构决策建议

| 层 | 推荐方向 | 当前能否原样复用 | 必须补足 |
|---|---|---|---|
| Goal-chat | 扩展 Conversation 归属作用域后复用消息存储与聊天引擎 | 否 | Product / Project 归属、工作范围与归属分离、Goal-chat 独立生命周期；Product 主体依赖 |
| MainConversation | 作为 Goal-chat 唯一原始消息流 | 有条件 | 采用可表达 Product / Project 归属的 Conversation 作用域 |
| Subject | 同一 MainConversation 内的主题与上下文边界 | 否 | Subject 身份、消息产生时归属、ParentSubjectId / ForkMessageId lineage、服务端可见性 |
| Message | 继续复用现有原始消息存储 | 是（存储载体层面） | Subject attribution、可靠 fork 顺序、按 lineage 读取 |
| Context Anchor / Context Item | 保持现有职责，作为 Project / Repository 定位和业务对象引用 | 部分复用 | 按需注入多个 Project 的上下文，并继续执行各自权限校验 |
| 生命周期 | Goal-chat 自有生命周期；Conversation 存储状态独立 | 否 | 明确 Completed / Cancelled 与底层归档的映射，不把状态塞进 Envelope |

整体推荐不是“完全复用现有 Conversation”，也不是“新建第二套聊天系统”，而是：

**复用 AI-PM 现有消息与聊天执行基础设施；将 Goal-chat 的归属/生命周期和 Subject 的派生/可见性作为明确的领域扩展。** 只有在后续详细 schema 设计证明现有消息核心无法在不破坏其 Project Conversation 契约的前提下承载这些扩展时，才考虑为不适配的那一层独立存储；即便如此，也不复制聊天引擎和原始消息正文。

### 11.4 对原审查结论的修订

本次评估没有推翻“先评估复用，合用则复用，不合用才独立创建”的原则，而是将其具体化：

- Goal-chat：现有 Project-only Conversation 原样不适配；推荐扩展归属作用域后复用 Conversation / Message 核心。
- Subject：现有消息存储可复用，但必须新增 lineage 和服务端消息可见性；不推荐一个 Subject 一个 Conversation。
- 两层分别评估，不要求使用同一种领域结构；但它们可以共享同一条 MainConversation 和同一份原始消息存储。
- Product 主体当前不存在仍是 Goal-chat 默认 Product 归属的前置依赖；本轮没有设计 Product schema、Goal-chat schema、Subject schema、API 或 migration。
- 团队协作在当前模型中指用户与固定 LLM 软件团队的统一对话；现有 principal ownership 可作为 V1 访问边界候选。多人类共享访问未被确认为 V1 需求，暂不设计通用 ACL。
- 当前 Message 顺序的稳定分页语义不等于严格因果序号；ForkMessageId 的可验证顺序是详细设计必须解决的技术问题。

### 11.5 后续设计顺序

两项适配性评估已完成。后续建议依次进行：

1. Product 归属依赖与 Goal-chat 聚合边界：确认 Goal-chat 与 Product 主体、Project 归属、跨 Project 工作范围的最小关系。
2. Conversation scope 扩展方案：在不破坏现有 Project Conversation API / 权限的前提下，比较作用域抽象与专用关联结构；不先决定迁移细节。
3. Subject lineage 与消息可见性契约：明确嵌套 Fork 的可见集合、消息归属、顺序保证、并发写入和 worker 上下文一致性。
4. 生命周期映射：Goal-chat Completed / Cancelled 与底层 Conversation active / archived 的关系。
5. 再进入 schema、API、迁移和实施拆分；实施仍需单独授权。

### 11.6 本轮证据索引

**AI-PM 基线：** `master` @ `82529535f1356e0e9e5e7954f738a1336a89ca5c`

- [Conversation / Message schema](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/migrations/0001_baseline.sql)
- [Context Anchor schema](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e5e7954f738a1336a89ca5c/migrations/0003_conversation_context_anchor.sql)
- [Context Item schema](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e7954f738a1336a89ca5c/migrations/0019_conversation_context_item.sql)
- [Conversation application service](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e7954f738a1336a89ca5c/crates/pm-application/src/ai_conversations.rs)
- [Conversation REST API and Project visibility guard](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e7954f738a1336a89ca5c/apps/pm-api/src/ai_conversations.rs)
- [Conversation reply worker and history builder](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e9e7954f738a1336a89ca5c/crates/pm-ai/src/conversation_reply.rs)
- [Chat context builder](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e7954f738a1336a89ca5c/crates/pm-ai/src/chat_context.rs)
- [Product / Project ownership current-state audit](https://github.com/Idevance/ai-pm/blob/82529535f1356e0e7954f738a1336a89ca5c/docs/architecture/phase4/P4-00-%E7%8E%B0%E7%8A%B6%E5%AE%A1%E8%AE%A1%E6%8A%A5%E5%91%8A-v1.0.md)

## 修订记录补充

- 2026-12-20：分别完成 Goal-chat / MainConversation 与 Subject / Message 的只读适配性评估。确认 Project-only Conversation 原样不适配 Product 级 Goal-chat；推荐扩展作用域后复用现有消息核心。确认现有消息无 Subject / Fork 能力；推荐同一 MainConversation 内按 Subject lineage 实现服务端消息可见性，不复制消息正文、不为每个 Subject 新建 Conversation。补充消息顺序与 ForkMessageId 因果边界风险。未修改实现仓库，未运行测试，未创建 PR。


## 12. Product 归属依赖与 Goal-chat 聚合边界（2026-12-20 补充）

本节只定义 HCI-01 Goal-chat 对 Product / Project 的依赖契约和领域边界，不替代 AI-PM Phase 4 的 Product Domain Model，也不提前裁决 Product–Project 基数、Product 权限或 Product schema。

### 12.1 外部基线与事实边界

本轮补充核对了 AI-PM：

- `docs/architecture/phase4/P4-00-现状审计报告-v1.0.md`，master 文件 SHA `9413471e6b6a0e73e2b5d5981bb640f8a6cc74f8`；
- `docs/architecture/phase4/Phase4-Product资产归属演进规划基线-V1.0.md`，master 文件 SHA `469e8d469869f205417be5e61446a1375a1cf79c`。

两份文件的状态与证据必须区分：

1. P4-00 审计报告是 Draft — 待人工确认的现状审计文件。它记录当前代码没有 Product 业务实体、Product 服务、仓储、路由或 UI；当前 `product_profile` / `product_vision` 是每个 Project 下各自独立的 PC 认知对象，不是 Product 身份。
2. Phase 4 规划基线也是 Draft — 待确认。它提出 Product 是独立业务主体、Product 属于 Team、Project 是建设/交付/演进载体，并将 Product Domain Model、Product–Project Relationship、权限和迁移列为待裁决工作。
3. P4-00 将 `core.tenant` 描述为 Team 的实际载体，但这不等于 Product 已存在，也不等于 Team→Product 权限已落地。
4. Phase 4 尚未确认 Product 身份键、生命周期、Product–Project 基数、Product 级权限模型及 Product Cognition 的最终归属实现。HCI-01 不应把这些 Draft 规划写成已批准的 AI-PM 工程事实。

因此，本节把 Product 视为 HCI-01 所依赖的外部领域主体；其正式身份和权限契约由 Product Domain Model 所属设计负责。

### 12.2 Goal-chat 归属契约

**推荐：每个 Goal-chat 在业务上有且只有一个主要归属主体（Owner Scope），取值为 Product 或 Project。**

- 默认归属 Product。
- 只有当主要目标明确属于某一个具体 Project，且该 Project 是目标本身的主要归属对象时，才归属该 Project。
- 归属由 Goal-chat 的主要目标决定，不由代码修改范围、当前打开的 Repository、涉及的 Project 数量或执行任务数量决定。
- 不确定是否属于某一个唯一 Project 时，归属 Product；不得为了满足现有 Project-only Conversation API 而任意指定一个 Project。
- 一个 Goal-chat 不同时拥有 Product 和 Project 两个并列 Owner。若它归属 Product，相关 Project 是工作范围/关联对象，不是第二个 Owner。
- 用户后续明确改变主要目标时，可以由用户决定调整归属；不能因某个 Project 在讨论中变得活跃就自动转移 Owner Scope。

Owner Scope 是领域归属，不等同于消息容器、工作范围或访问授权。

### 12.3 归属、工作范围与访问权限分离

| 维度 | 回答的问题 | 推荐语义 |
|---|---|---|
| Owner Scope | Goal-chat 属于哪个业务主体？ | 一个 Product，或在明确例外下一个 Project |
| Work Scope | 讨论涉及哪些实施和技术范围？ | 零个、一个或多个 Project / Repository / 业务对象；按讨论逐步发现和引用 |
| Authorization | 当前用户是否有权访问讨论及其引用内容？ | 对 Goal-chat 本身和每个被引用 Project 分别执行授权；归属关系不能授予额外权限 |

具体规则：

1. Product-scoped Goal-chat 可以跨多个 Project 协作；Project 数量不改变 Product 归属。
2. Project-scoped Goal-chat 的主要目标属于该 Project；如后续发现它实际是 Product 层面的目标，应由用户决定是否调整归属，而不是系统按关联数量自动改写。
3. Product–Project 关联只帮助发现相关工作范围，不自动使所有关联 Project 的私有内容可读。
4. 每次引入 Project / Repository 上下文，仍需执行该 Project 既有的可见性与授权检查。Product 归属不能绕过 `require_project_visible` 或其他 Project 权限边界。
5. Goal-chat 的创建者/当前 principal 身份可作为当前单用户交互的主体身份；但它不能替代未来 Product 级授权模型，也不能自动赋予其他人类成员访问权。
6. V1 不引入通用共享 ACL 或 Team 成员角色系统。若产品需求变成多人类共同参与同一 Goal-chat，应单独设计授权扩展。

### 12.4 Product 归属与 Product–Project 关系的依赖

Goal-chat 只需要知道：
- 一个稳定、权威的 Product 身份（当 Owner Scope = Product）；
- 或一个稳定、权威的 Project 身份（当 Owner Scope = Project）；
- 以及讨论过程中按需引用的 Project / Repository 工作范围。

Goal-chat 不需要自行定义：
- Product 身份键及 Product 生命周期；
- Product 是否属于 tenant / Team 的具体存储方式；
- 一个 Product 是否关联多个 Project、一个 Project 是否服务多个 Product；
- 主 Project / 次 Project 关系；
- Product 角色、Team→Product 权限或关联审批；
- Product Cognition 上移、PC 单例迁移及 Product 资产关联规则。

这些属于 Phase 4 P4-01 / P4-02 / P4-03 / P4-04 / P4-06 的职责。HCI-01 只依赖稳定身份和可验证授权接口，不依赖具体 schema。

**重要依赖门：** 在 Product Domain Model 和 Product 可见性/授权规则正式确定之前，Product-scoped Goal-chat 的持久化与跨 Project 上下文访问不能视为已具备实现条件。不得用 Project 的 `product_profile`、tenant_id、产品名称文本或任意 Project ID 伪造 Product 身份。也不得因 Product 尚未实现而把默认 Product 归属的 Goal-chat 静默降级成 Project-scoped。

这不阻止 HCI-01 继续完成领域设计；它是进入 Product-scoped Goal-chat 工程实现前的外部依赖门。

### 12.5 Goal-chat 聚合边界

**推荐将 Goal-chat 定义为讨论领域的聚合根；MainConversation 是它唯一的主要消息流，而不是 Goal-chat 的替代身份。**

概念边界如下：

- **GoalChat**：拥有 Owner Scope、生命周期（Active / Completed / Cancelled）、来源 Goal-chat 关系，以及主要讨论方向。
- **MainConversation**：承载用户与固定 LLM 软件团队的实际交互；一个 Goal-chat 对应一个主要 MainConversation。消息只保存一份。
- **Goal**：Goal-chat 内可选的目标候选/已确认目标；一个 Goal-chat 可有零个或多个 Goal。Goal 不拥有 MainConversation。
- **Subject**：Goal-chat 内的讨论主题和上下文边界；一个 Goal-chat 可有多个 Subject。Subject 通过 ParentSubjectId / ForkMessageId 表达派生，不是独立 Goal-chat，也不是独立 Conversation。
- **Current Subject**：MainConversation 当前交互所使用的上下文焦点；是运行时/交互焦点，不是另一个聚合根。
- **Work Scope References**：Goal-chat 讨论中涉及的 Project、Repository 和业务对象引用；它们不是 Goal-chat Owner，也不因此被复制或取得修改权。
- **CUT**：Goal-chat 完成后由 LLM 形成的外部认知变更草稿；不属于 Goal-chat 内部的 CUT 生命周期。用户确认后进入现有 AI-PM / Cognition 权威流程。

Goal-chat 完成或取消后，领域历史保留；继续探索应创建新的 Goal-chat，并通过来源关系及用户选择的历史继承保持连续性，不重新打开原聚合。

### 12.6 Product-scoped 与 Project-scoped 的边界示例

以下是解释性 Example，不是额外业务规则：

| 场景 | Owner Scope | Work Scope |
|---|---|---|
| 讨论某产品的定位、核心用户、能力边界，未来可能由多个 Project 实施 | Product | 当前可能没有 Project，也可能逐步涉及多个 Project |
| 讨论某产品跨 Project 的技术演进方案 | Product | Project A、Project B 等；各自权限独立检查 |
| 只针对 Project A 的构建系统、代码结构或实施故障开展讨论 | Project A | 通常是 Project A 及其 Repository |
| 用户尚未确定主要目标属于哪个唯一 Project | Product | 讨论过程中发现并引用相关 Project |

不能仅凭“当前只涉及一个 Project”推断它一定应归属该 Project；关键是主要目标本身属于 Product 还是 Project。

### 12.7 决策状态与待解决依赖

| 项目 | 本节处理 |
|---|---|
| Goal-chat 默认归属 Product；明确的单 Project 目标可归属 Project | **HCI-01 领域规则，按既有设计确认** |
| Owner Scope 与 Work Scope 分离 | **HCI-01 领域规则，推荐纳入协调基线** |
| 一个 Goal-chat 一个主要 MainConversation | **HCI-01 已确认概念** |
| Product 身份、生命周期和 Product–Project 基数 | **外部依赖：Phase 4 待裁决** |
| Product 级访问授权 | **外部依赖：Phase 4 待裁决** |
| 跨 Project 上下文逐 Project 授权 | **兼容性要求；具体接口待设计** |
| Product-scoped Goal-chat 工程实现 | **Blocked on Product identity + authorization contract** |
| Product / Project Owner Scope 的最终 schema、API、迁移 | **未设计，不作预判** |

### 12.8 本节结论

**HCI-01 可以并应当独立定义 Goal-chat 的归属规则和聚合边界，但不能越权定义 Product 本身。**

推荐的稳定边界是：

1. Goal-chat 归属一个 Product，或在明确例外下归属一个 Project；
2. Owner Scope 与跨 Project Work Scope 分离；
3. 授权始终在实际访问的主体和 Project 上逐项验证；
4. Goal-chat 是讨论聚合根，MainConversation 是唯一主要消息流；Goal 和 Subject 是其内部领域对象；
5. Product 身份及 Product 级权限依赖 Phase 4 正式领域模型；在依赖就绪前不伪造 Product 身份、不降级为 Project 归属；
6. 本节不决定数据库 schema、API、migration 或实现拆分。

## 修订记录补充

- 2026-12-20：核对 AI-PM P4-00 现状审计和 Phase 4 Product 资产归属演进规划。明确 Product 业务主体当前不存在、Product–Project 关系与权限仍属 Phase 4 待裁决；补充 Goal-chat Owner Scope / Work Scope / Authorization 分离规则及 Goal-chat 聚合边界。未修改实现仓库，未运行测试，未创建 PR。


## 13. Goal-chat 专用领域容器方向（2026-12-20 补充）

### 13.1 方向判断

结合前述适配性证据，以及产品负责人提出的“倾向于重新创建”，本审查将后续架构方向调整为：

**为 Goal-chat 建立独立的领域容器与 MainConversation 身份，不让现有 Project-bound `ai.conversation` 同时承担两种不同的产品语义。**

这里的“重新创建”有明确范围：

- 重新建立 Goal-chat 自己的领域聚合、归属关系、生命周期和 MainConversation 身份；
- 不把 Goal-chat 伪装成某个 Project 下的普通 AI Conversation；
- 不改变现有 Project Conversation 的既有语义、权限边界和 API 契约；
- 不重新开发一套 LLM 聊天引擎，不复制 Response Envelope、模型调用、工具调用和通用交互机制；
- Subject 仍然是 MainConversation 内的主题与上下文边界，不为每个 Subject 创建独立 Conversation；
- 原始消息在一个 Goal-chat 的 MainConversation 中只保存一份，Subject 派生通过 lineage 和可见性规则实现，不复制消息正文。

该方向是本轮架构推荐方向，尚不等于数据库 schema、API 或实现方案已获最终批准。

### 13.2 为什么不继续扩展现有 ai.conversation 作为 Goal-chat 主实体

现有 `ai.conversation` 的核心契约是 Project 工作区中的会话：Project ID 必填，查询和访问围绕 tenant、project、principal 展开，Context Anchor 也受 Project 约束。

Goal-chat 则具有不同的领域语义：

1. 默认 Owner Scope 是 Product；只有主要目标明确属于单一 Project 时才归属该 Project。
2. 一个 Goal-chat 可以跨多个 Project 工作，Owner Scope 不随 Work Scope 改变。
3. Goal-chat 有独立的 Active / Completed / Cancelled 生命周期。
4. Goal-chat 聚合内部拥有 Goal、Subject、Subject lineage 和 Current Subject。
5. Goal-chat 完成后可产生 CUT 草稿，但 CUT 生命周期归 AI-PM 既有权威流程管理。

若继续把现有 `ai.conversation` 作为 Goal-chat 的主身份，就必须把 Project Conversation 改造成同时支持 Project 会话和 Product 讨论空间的双重实体。这样会把 Goal-chat 的归属、生命周期与领域对象塞入原本不同的 Project 会话契约，并增加现有 API、授权和查询路径的兼容负担。

独立领域容器可以让两种产品语义保持清晰，同时通过共享基础能力避免重复建设。

### 13.3 推荐的逻辑分层

| 层 | Goal-chat 方向 | 与现有 AI-PM 的关系 |
|---|---|---|
| GoalChat Aggregate | 独立领域聚合根；拥有 Owner Scope、生命周期、来源关系及主要讨论方向 | 新领域模型 |
| MainConversation | Goal-chat 唯一主要消息流，有独立身份；不再以 Project Conversation 身份代表 Goal-chat | 新领域身份 / 容器 |
| Goal / Subject | Goal-chat 内部领域对象；Subject 通过 ParentSubjectId / ForkMessageId 派生 | 新领域模型 |
| Message Contract | 统一消息身份、角色、内容、顺序和元数据语义 | 优先复用通用消息契约 |
| Message Persistence | 由后续适配性和事务/授权证据决定是否复用底层存储能力，或采用专用持久化适配器 | 复用能力，不预设复用现有表 |
| Conversation Runtime | 模型调用、工具调用、历史组装、流式回复等通用运行能力 | 优先复用并通过适配层接入 |
| Response / Interaction | Envelope、交互状态和卡片交互能力 | 优先复用现有协议与通用服务 |
| Project Context | Context Anchor / Context Item 所承担的 Project、Repository 与业务对象定位能力 | 按需复用；每个 Project 独立授权 |

### 13.4 必须避免的两个极端

**极端 A：把现有 ai.conversation 直接改造成 Goal-chat。**

不推荐。它会模糊 Project Conversation 与 Product-scoped Goal-chat 的身份边界，并可能迫使现有 Project API、Project 可见性校验和生命周期承担不属于它们的语义。

**极端 B：从头复制完整聊天系统。**

同样不推荐。Goal-chat 不需要另一套模型调用、消息协议、Envelope、工具执行、交互卡片和通用聊天运行时。复制这些能力会造成双重实现、协议漂移和长期维护成本。

推荐中间路径：**独立领域容器 + 共享聊天运行能力 + 明确的存储适配边界。**

### 13.5 Message 存储复用的重新评估边界

独立 MainConversation 身份不自动意味着必须新建一套消息引擎或消息数据库表；但也不能仅因为现有 `ai.conversation_message` 已存在，就断言它可以直接承载 Goal-chat 消息。

当前消息表通过 `conversation_id` 关联 `ai.conversation`。若保留此外键和 Project Conversation 的访问假设，Goal-chat 专用 MainConversation 就无法仅凭一个新领域容器安全地复用该表。

因此后续必须比较两种持久化路径：

1. **通用消息持久化适配**：将消息核心从 Project Conversation 身份与授权查询中解耦，使 Project Conversation 和 Goal-chat MainConversation 可以使用同一套消息持久化能力，同时分别保留各自领域身份、归属和授权。
2. **Goal-chat 专用消息持久化**：若前一路径会破坏现有外键、事务、权限或兼容性，则为 Goal-chat MainConversation 建立独立消息持久化实现；但必须继续复用相同的 Message Contract 和 Conversation Runtime，不复制完整聊天引擎。

选择依据至少包括：消息唯一性、事务一致性、可靠追加顺序、分页、幂等、并发写入、Subject 可见性过滤、worker 取历史的一致性、授权隔离、现有 Project Conversation 向后兼容。

**本节不提前指定表名、schema、外键、API、迁移策略或服务拆分。** 这些必须在后续详细设计中基于现有代码和事务路径验证。

### 13.6 现有 Project Conversation 的保护原则

- 现有 Project Conversation 保持 Project-scoped 产品语义，不因 Goal-chat 引入而被静默改造成 Product-scoped。
- 现有 Project Conversation API 的路由、Project 可见性校验和 principal 访问边界不得被绕过。
- Goal-chat 的 Owner Scope 不自动授予任何 Project 的读取或写入权限。
- Goal-chat 引用 Project / Repository 上下文时，仍对每个实际访问对象执行原有授权检查。
- Goal-chat 与 Project Conversation 可以共享通用底层能力，但不因此共享领域身份或生命周期。
- 不要求把历史 Project Conversation 迁移成 Goal-chat，也不要求把 Goal-chat 映射成历史 Project Conversation。

### 13.7 下一阶段必须完成的设计工作

1. 定义 GoalChat 与 MainConversation 的领域身份、所有权和生命周期边界。
2. 设计独立 MainConversation 如何接入现有 Conversation Runtime，明确调用入口和适配层职责。
3. 对比通用消息持久化适配与 Goal-chat 专用消息持久化两条路径，验证事务、授权、顺序、并发和历史读取。
4. 将 Subject lineage / ForkMessageId / 消息可见性规则纳入统一历史读取契约，确保 API 与 AI worker 使用同一规则。
5. 定义 Project Context 如何从 Goal-chat Work Scope 按需装配，并逐 Project 执行权限检查。
6. 定义 Goal-chat lifecycle 与底层 MainConversation 存储生命周期之间的映射；不得复用 `active / archived` 作为 Goal-chat 的权威状态。
7. 完成逻辑设计审查后，再决定 schema、API、迁移和实施任务；这些工作均不在本轮授权范围内。

### 13.8 本轮结论

本轮推荐方向从“优先扩展现有 Conversation 归属作用域”调整为：

**Goal-chat 建立独立领域容器和 MainConversation 身份；现有 AI-PM 聊天能力按模块复用；消息存储是否复用现有底层实现，留待事务、权限和兼容性评估后决定。**

这既尊重 Goal-chat 与 Project Conversation 的不同领域语义，也避免重复开发聊天运行时。下一步应先完成独立 MainConversation 与现有 Conversation Runtime 的适配架构，而不是直接进入数据库迁移或代码实现。

## 修订记录补充

- 2026-12-20：根据产品负责人倾向重新创建 Goal-chat 容器的意见，补充专用领域容器方向。推荐独立 GoalChat 聚合和 MainConversation 身份，保留 Project Conversation 原语义；复用通用聊天运行能力；消息持久化复用与否待事务、授权、顺序及兼容性评估。未修改实现仓库，未运行测试，未创建 PR。
