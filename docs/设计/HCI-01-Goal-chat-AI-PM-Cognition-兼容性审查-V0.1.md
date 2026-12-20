# HCI-01 Goal-chat × AI-PM / Cognition 工程架构兼容性审查 V0.1

- 日期：2026-12-20
- 状态：**HISTORICAL READ-ONLY ARCHITECTURE REVIEW — CONDITIONAL PASS; STORAGE-REUSE RECOMMENDATION SUPERSEDED BY OWNER DECISION**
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


## 13. Goal-chat 独立建模与不采用既有 Conversation 实现（2026-12-20 确认）

### 13.1 架构决策

根据产品负责人明确确认：

**Goal-chat 独立建模、独立设计，不采用 AI-PM 之前的 Conversation 实现作为基础。**

这是对前述“独立领域容器 + 共享聊天运行能力”建议的进一步收敛和修订。此前关于复用 AI-PM Chat Runtime、Message Persistence、Response Envelope、Context Anchor、Context Item 或交互持久化实现的建议，不再作为 Goal-chat 的架构前提。

本决策意味着：

- Goal-chat 拥有自己的领域模型、聚合边界、身份、生命周期和持久化模型；
- MainConversation 是 Goal-chat 内部独立定义的主要消息流，不映射为既有 `ai.conversation`；
- Goal、Subject、Subject lineage、Current Subject 按 HCI-01 已确认语义独立建模；
- 消息、消息顺序、消息归属、历史可见性和上下文构建由 Goal-chat 自己定义契约；
- 不直接采用既有 `ai.conversation` / `ai.conversation_message` schema、服务、API 或查询/授权假设；
- 不直接采用既有 Conversation Runtime、历史加载器、Response Envelope、Context Anchor、Context Item 或 conversation_interaction 实现；
- 不为了兼容旧模型而改变 Goal-chat 的领域语义；
- 与 AI-PM、Cognition 的集成通过清晰、稳定、显式的边界契约完成，不要求 Goal-chat 内部模型与旧实现保持同构。

### 13.2 “独立建模”与“复用”的边界

本决策中的“不采用之前的实现”，指不把 AI-PM 既有 Conversation 产品模型及其实现作为 Goal-chat 的实现基础。它不等于禁止使用通用基础设施或成熟的外部技术。

| 能力 | 决策 |
|---|---|
| GoalChat / MainConversation 领域身份与聚合 | 独立定义 |
| Goal / Subject / Subject lineage | 独立定义 |
| Message Contract 与消息归属 | 独立定义 |
| 消息顺序、追加、分页、幂等和并发语义 | 独立定义 |
| Subject 历史可见性与上下文构建 | 独立定义 |
| Goal-chat 生命周期与状态机 | 独立定义 |
| AI-PM 旧 Conversation / Message schema、API、服务 | 不采用 |
| AI-PM 旧 Chat Runtime / history loader | 不采用 |
| AI-PM 旧 Envelope / interaction / Context Anchor / Context Item 实现 | 不直接采用；按 Goal-chat 需要重新定义自己的契约 |
| 通用模型供应商 API、通用数据库、消息传输库等基础技术 | 可独立评估，不视为采用旧业务实现 |
| Cognition CUT | 按既有权威边界，通过独立集成契约对接；不在 Goal-chat 内复制 CUT 生命周期 |

任何通用技术或库的采用，都必须由 Goal-chat 自身需求和架构质量决定，不能以“旧系统已经这样做”为理由直接继承。

### 13.3 独立领域结构

Goal-chat 的逻辑领域结构以 HCI-01 已确认概念为基础：

| 概念 | 职责 |
|---|---|
| GoalChat | 聚合根；管理 Owner Scope、生命周期、来源关系和主要讨论方向 |
| MainConversation | 一个 Goal-chat 唯一的主要消息流 |
| Message | MainConversation 中的原始讨论消息；具有稳定身份和可靠顺序 |
| Goal | Goal-chat 内部的目标对象；五字段与 Pending / Confirmed 状态按既有定义 |
| Subject | 讨论主题与上下文边界；具有 Title、Description、Active / Inactive |
| Subject Lineage | 通过 ParentSubjectId / ForkMessageId 表达派生历史及可见性 |
| Current Subject | 当前交互使用的上下文焦点，不是独立聚合根 |
| Work Scope References | 讨论中引用的 Project、Repository 和业务对象；逐项执行授权 |
| Completion Outputs | Goal-chat 完成时由用户选择的最终成果，供生成 CUT 草稿 |
| CUT Integration | 将用户确认的 CUT 草稿交给 AI-PM / Cognition 权威流程，不接管其生命周期 |

以上是领域概念和职责，不代表本节已经决定数据库表、字段类型、服务拆分或 API 形式。

### 13.4 独立消息与 Subject 上下文契约

既有消息实现不作为约束。Goal-chat 自行定义消息契约时，至少必须保证：

1. 每条原始消息只保存一份，并具有稳定且唯一的身份。
2. 每条消息在写入时固定其所属 MainConversation 和产生时的 Subject。
3. 消息具有可靠、可验证的追加顺序；不能仅依赖时间戳或随机 UUID 推断因果顺序。
4. Subject 派生通过 ParentSubjectId / ForkMessageId 建立共享历史边界，不复制父 Subject 的消息正文。
5. 子 Subject 只能继承派生点及之前的有效祖先历史，不能读取父 Subject 派生点之后的消息。
6. 嵌套派生沿 lineage 逐层应用 Fork 边界，产生确定、可解释的可见消息集合。
7. 用户消息写入、Subject 切换、Subject 派生和模型回复任务之间具有一致的并发语义。
8. 模型回复必须绑定触发该回复的用户消息及其 Subject 上下文，不能在执行时读取已变化的 Current Subject 并混入其他上下文。
9. 所有消息读取入口、历史组装和模型上下文构建必须执行同一套服务端可见性规则；不能只靠前端过滤。
10. 跨 Subject 引用遵循既有“引用，不复制”原则，并明确来源；引用本身不改变消息归属和可见性。

### 13.5 独立上下文与权限边界

Goal-chat 自己定义上下文构建契约，至少区分：

- 当前 Subject 的有效讨论历史；
- 当前 Goal-chat 内用户确认的 Goal 和相关领域信息；
- 按需引用的其他 Subject 内容；
- 外部 Project / Repository / 业务对象上下文；
- 模型运行所需的系统指令、固定团队角色契约和工具能力。

上下文不得因为数据可访问就自动全部注入。当前 Subject 是主要上下文边界；其他 Subject 和外部项目内容按需获取，并标注来源。

Goal-chat 的 Owner Scope、Work Scope 和 Authorization 继续分离。Product-scoped Goal-chat 不因此获得任何 Project 的隐式访问权；每次访问外部 Project / Repository 都必须调用其权威授权机制。Goal-chat 自己的领域访问控制也必须 fail-closed。

### 13.6 与 AI-PM / Cognition 的集成边界

独立建模不意味着与现有系统隔绝：

- Goal-chat 完成后，用户选择最终成果；
- Goal-chat 负责根据最终成果形成符合 Cognition 所定义 CUT DTO 的草稿内容；
- 用户逐条 Review 和确认；
- CUT 的身份、生命周期、冻结、分发和处理结果仍由 AI-PM / Cognition 权威流程负责；
- Goal-chat 通过明确的集成契约提交用户确认的 CUT，不在内部复制一套 CUT 生命周期；
- Project、Repository 和其他外部对象通过稳定身份及授权接口引用，不复制其权威数据；
- 既有 AI-PM Conversation 与 Goal-chat 可以并存，但不共享领域身份，不要求相互转换。

集成契约的具体协议、认证、幂等、错误处理和恢复机制，留待对应系统边界设计，不在本节假定其已实现。

### 13.7 对此前建议的明确废止

本次确认后，以下此前建议不再作为有效架构方向：

1. 通过扩展 `ai.conversation` 使其承载 Product-scoped Goal-chat；
2. Goal-chat 独立领域容器，但复用既有 AI-PM Chat Runtime；
3. 直接复用 `ai.conversation_message` 作为 Goal-chat 消息持久化；
4. 直接复用既有历史加载器、Response Envelope、Context Anchor、Context Item 或交互持久化实现；
5. 以旧 Conversation 的数据结构、状态、权限和 API 作为 Goal-chat 的设计起点。

仍然有效的原则：

- 不复制原始消息；
- 一个 Goal-chat 对应一个主要 MainConversation；
- Subject 不是独立 Conversation；
- Subject 派生通过引用和 lineage 实现；
- Goal-chat 与 CUT 生命周期分离；
- 复用稳定的外部业务身份和权威授权边界；
- 实施前必须完成独立领域设计与审查。

### 13.8 后续设计顺序

1. 完成 GoalChat / MainConversation / Message 的独立领域模型。
2. 完成 Subject lineage、ForkMessageId、消息顺序和上下文可见性契约。
3. 完成 Goal-chat 生命周期、Goal / Subject 状态及完成/取消行为。
4. 完成 Owner Scope、Work Scope、Authorization 和外部上下文引用模型。
5. 定义独立的模型交互、工具调用、团队角色协作和回复执行契约。
6. 定义与 AI-PM / Cognition 的 CUT 集成边界。
7. 完成整体架构审查后，再开展 schema、API、迁移和实施拆分。

本阶段继续只进行设计与文档工作。任何实现仓库的代码修改、测试、PR、合并或部署仍需单独授权。

### 13.9 本轮结论

**确认采用 Goal-chat 独立建模路线，不采用 AI-PM 之前的 Conversation 实现作为基础。**

Goal-chat 自己定义领域模型、消息模型、Subject 上下文、生命周期和交互执行契约；与 AI-PM / Cognition 通过明确的外部集成边界协作。通用基础设施可另行评估，但不得继承旧业务实现的模型和约束。

## 修订记录补充

- 2026-12-20：产品负责人明确确认 Goal-chat 独立建模，不采用 AI-PM 之前的 Conversation 实现。修订此前“独立容器 + 复用旧 Chat Runtime”的建议，明确 Goal-chat 独立定义领域、消息、上下文和交互执行契约；保留与 AI-PM / Cognition 的显式集成边界。未修改实现仓库，未运行测试，未创建 PR。
## 14. GoalChat / MainConversation / Message 独立领域模型 V0.1（2026-12-20）

### 14.1 设计目标与范围

本节在第 13 节“Goal-chat 独立建模，不采用既有 AI-PM Conversation 实现”的决策下，定义三个核心概念的领域职责和不变量：

- GoalChat：讨论领域聚合根；
- MainConversation：GoalChat 唯一的主要消息流；
- Message：消息流中的原始讨论记录。

本节只定义领域模型，不定义数据库 schema、表结构、字段类型、REST API、事件总线、模型供应商协议或部署拓扑。后续工程设计必须遵守本节领域不变量，但可以在不改变语义的前提下选择技术实现。

### 14.2 三个概念的职责边界

| 概念 | 核心问题 | 负责内容 | 不负责内容 |
|---|---|---|---|
| GoalChat | 这次讨论空间是什么、属于谁、是否仍在进行？ | 身份、Owner Scope、生命周期、来源关系、主要讨论方向、内部领域对象的整体一致性 | 逐条消息内容、模型运行细节、CUT 生命周期 |
| MainConversation | 这次讨论的主要交流流是什么？ | 唯一消息流身份、消息顺序、消息追加边界、消息流连续性 | Product / Project 业务归属的权威定义、Goal-chat 生命周期决策、Subject 独立生命周期 |
| Message | 某个时刻实际发生了什么交流？ | 稳定身份、产生顺序、发言主体、内容、产生时的 Subject 归属及必要来源关系 | 修改 GoalChat 状态、改变 Current Subject、确认 Goal、创建 CUT |

三者不能互相替代：

- GoalChat 不是一条 Message，也不是 MainConversation 的别名；
- MainConversation 不是 GoalChat 的聚合根替代品；
- Message 不拥有 GoalChat，也不自行决定消息可见性；
- Subject 是 GoalChat 内的主题/上下文边界，不是第四种 Conversation；
- Current Subject 是当前交互焦点，不是消息流或聚合根。

### 14.3 GoalChat：讨论领域聚合根

GoalChat 是用户与固定 LLM 软件团队围绕一个主要 Idea / 工作目标开展讨论的独立空间。

**身份与归属：**

- 每个 GoalChat 有独立且稳定的 GoalChatId。
- 每个 GoalChat 只有一个 Owner Scope：Product 或 Project。
- 默认 Owner Scope 为 Product；只有主要目标明确属于一个具体 Project 时才归属该 Project。
- Owner Scope 与 Work Scope、Authorization 分离；关联多个 Project 不改变 Owner Scope，也不自动授予访问权限。
- GoalChat 可有可选的来源 GoalChat 关系，用于从已完成或已取消的讨论开启新讨论；来源关系不意味着共享完整上下文，也不重新打开来源对象。

**生命周期：**

- 状态只有 Active、Completed、Cancelled。
- 只有用户明确操作才能将 Active 转为 Completed 或 Cancelled；LLM 只能建议。
- Completed 与 Cancelled 都是终态；不重新打开。
- 继续探索必须创建新的 GoalChat，并通过来源关系及用户选择的内容继承保持连续性。
- Completed 后用户选择最终成果，LLM 可据此生成 CUT 草稿；Completed 本身不自动创建、确认或分发 CUT。
- Cancelled 不整理正式最终成果、不生成 CUT；保留讨论历史供查阅。

**内部领域对象：**

- 一个 GoalChat 拥有一个 MainConversation。
- 一个 GoalChat 可以拥有零个或多个 Goal。
- 一个 GoalChat 可以拥有多个 Subject；一个时刻只有一个 Current Subject。
- Goal、Subject 和 Subject lineage 都属于 GoalChat 的讨论领域，不另行创建独立聊天容器。
- Work Scope References 记录讨论涉及的外部 Project、Repository 或业务对象身份，不复制其权威数据。

### 14.4 MainConversation：唯一主要消息流

MainConversation 是 GoalChat 内唯一主要、连续的交流消息流。

**身份与数量约束：**

1. 每个 GoalChat 恰好对应一个 MainConversation。
2. 每个 MainConversation 只属于一个 GoalChat，不跨 GoalChat 共享。
3. MainConversation 有独立稳定的身份 MainConversationId；不能使用 GoalChatId 或任意外部 Conversation ID 替代其身份。
4. MainConversation 创建与 GoalChat 建立必须保持一致：不能出现已创建但没有主要消息流的 Active GoalChat，也不能出现脱离 GoalChat 的孤立 MainConversation。
5. GoalChat 的来源关系不意味着新旧 GoalChat 共用同一个 MainConversation。

**职责：**

- 为 GoalChat 中所有 Subject 提供同一条原始消息流。
- 维护消息的稳定追加顺序和消息身份。
- 为消息追加、回复关联、Subject 归属和历史读取提供一致的领域边界。
- 不自行决定 GoalChat 完成/取消；GoalChat 终态后不得继续追加普通讨论消息。
- 不把 Subject 切换解释为新建 MainConversation；切换只改变后续交互的 Current Subject 焦点。

**生命周期：**

MainConversation 不另设一套与 GoalChat 并行的 Active / Completed / Cancelled 状态机。它的可追加性由所属 GoalChat 的生命周期约束：

- GoalChat Active：允许在授权及交互规则下追加消息；
- GoalChat Completed / Cancelled：普通讨论消息流只读；
- 如完成后需要补充、修正或继续探索，应创建新的 GoalChat，而不是恢复旧 MainConversation 写入。

MainConversation 的物理存储维护状态（例如可用性、迁移或归档）属于技术运维状态，不得改变 GoalChat 的业务生命周期语义。

### 14.5 Message：不可混淆的原始讨论记录

Message 是 MainConversation 中一次实际交流的权威记录。每条 Message 至少在领域语义上具备：

- 稳定且唯一的 MessageId；
- 所属 MainConversation；
- 在该消息流中的可靠追加顺序；
- 发言主体/来源；
- 消息内容及内容表达类型；
- 产生时间；
- 产生时所属的 Subject；
- 如属于回复，能够关联其所回应的消息或交互。

以上是逻辑信息要求，不要求一一对应数据库列，也不代表现在决定具体字段名称或序列化格式。

**发言主体：**

- 能区分用户发言与软件团队发言。
- 团队发言可保留 Team Lead 或专业角色的责任归属信息。
- 固定八个团队角色是职责契约，不要求每个角色的内部推理都成为用户可见 Message。
- 工具调用、模型内部步骤和执行日志不自动等同于用户可见讨论消息；是否形成可见结果由交互契约决定。
- 系统生成的必要说明或生命周期记录，应能与用户/团队自然语言发言区分。

**内容与历史：**

- Message 记录实际表达，不是对当前认知状态的覆盖写入。
- 用户后来纠正、补充或改变观点时，不能静默改写原始历史，使原表达消失。
- 团队观点发生修正时，也应保留可理解的前后关系及修正原因。
- 内容编辑、撤回、删除和隐私擦除策略尚未在本节决定；任何策略都必须保护必要的审计与来源语义，并明确区分“修改展示内容”和“改写历史事实”。

### 14.6 消息顺序与并发不变量

消息顺序是 Subject 派生、历史重建和模型上下文正确性的基础，不能仅依赖 created_at 时间戳或随机 ID 排序。

领域契约必须保证：

1. 同一 MainConversation 内每条成功追加的 Message 都有唯一、稳定、可比较的顺序位置。
2. 顺序反映系统接受消息追加的确定顺序；并发请求不能产生无法解释的先后关系。
3. 消息追加成功后，其身份和顺序位置保持稳定。
4. 失败或被拒绝的追加不能留下会被当作有效历史的半成品消息。
5. 回复任务必须绑定触发它的用户消息、该消息产生时的 Subject，以及构造上下文时使用的历史边界。
6. Current Subject 在回复执行期间发生变化，不能改变已接收消息及其回复任务的 Subject 归属。
7. Subject 派生必须引用一个已存在、属于同一 MainConversation、且在 Parent Subject 有效可见历史中的 Fork Message。
8. Fork Message 的顺序边界必须明确，不能依赖模糊时间戳比较。
9. 所有历史读取和模型上下文构建都必须遵循统一的消息顺序与 Subject 可见性规则。

本节不指定采用数据库序列、逻辑时钟、流偏移量或其他技术实现；这些属于后续技术设计选项。

### 14.7 Message 与 Subject 的关系

每条 Message 在产生时固定归属于一个 Subject。该归属是消息历史事实，不随 Current Subject 后续切换而变化。

- MainConversation 是所有 Subject 的共同消息流。
- Subject 通过 ParentSubjectId / ForkMessageId 表达派生路径。
- 派生 Subject 通过 lineage 读取派生点及之前的有效祖先历史。
- 派生点之后的父 Subject 消息不自动进入子 Subject。
- 子 Subject 后续消息归属于子 Subject，不反向进入父 Subject。
- 嵌套派生按每层 Fork 边界递归计算可见历史。
- 同一原始 Message 可以因派生关系被多个 Subject 的有效历史引用，但其原始内容只保存一份。
- 跨 Subject 引用不改变 Message 的原始 Subject 归属，也不自动使来源内容成为目标 Subject 的有效上下文。

Current Subject 的切换只影响之后新交互的默认 Subject 选择；不追溯修改已写入 Message 的归属。

### 14.8 创建与关键操作的一致性

**创建 GoalChat：**

- 建立 GoalChat 身份、Owner Scope 和 Active 生命周期。
- 同时建立其唯一 MainConversation 身份。
- 使 GoalChat 与 MainConversation 的归属关系完整且可验证。
- 初始 Subject 的创建时机与初始 Current Subject 的确定方式，需要在 Subject 模型设计中继续明确；不得因此允许消息在没有 Subject 归属时写入。

**追加消息：**

- 验证 GoalChat 仍为 Active。
- 验证用户/系统主体对 GoalChat 有权交互。
- 确定并固定本条消息的 Subject。
- 分配可靠消息顺序并持久化 Message。
- 后续回复任务绑定该 Message 和 Subject 上下文。

**切换 Current Subject：**

- 只更新当前交互焦点。
- 不改变 GoalChat、MainConversation 或既有 Message 身份。
- 不修改其他 Subject 的状态和消息归属。

**完成或取消 GoalChat：**

- 由用户触发明确的终态转换。
- 终态转换与后续消息追加必须有一致性边界，防止完成/取消成功后仍接受普通讨论消息。
- 完成后转入最终成果选择与 CUT 草稿流程；取消后不启动该流程。

### 14.9 推荐的领域关系图

```text
GoalChat (Aggregate Root)
│
├── OwnerScope (Product | Project)
├── Lifecycle (Active | Completed | Cancelled)
├── SourceGoalChat? 
│
├── MainConversation (exactly one)
│   └── Message Stream (ordered, append-oriented)
│       ├── Message 1  [Subject A]
│       ├── Message 2  [Subject A]
│       ├── Message 3  [Subject B]
│       └── Message 4  [Subject A]
│
├── Goals (zero or more)
│
├── Subjects (one or more during discussion)
│   ├── ParentSubjectId?
│   ├── ForkMessageId?
│   └── CurrentSubject reference
│
└── Work Scope References
```

图中的 Message 序列只用于说明一个 MainConversation 内的统一消息流；Subject A/B 的可见历史仍需根据 lineage 与 Fork 边界计算，不能把图中所有消息都视为每个 Subject 均可见。

### 14.10 本节明确不决定的事项

以下事项留待后续独立设计，不从本节推断：

- GoalChat、MainConversation、Message 的数据库 schema、表数量和存储技术；
- GoalChat 与 MainConversation 是否在同一服务或同一部署单元；
- Message 内容采用纯文本、富文本、分块内容或多模态结构；
- 模型请求、流式输出、重试、取消、工具调用和后台执行协议；
- 团队角色的可见发言呈现方式与内部执行记录格式；
- Message 的编辑、撤回、删除和隐私擦除政策；
- 初始 Subject 的精确创建时机；
- 跨 Subject Public Outputs / Private Cognition 的完整契约；
- 与外部 Product、Project、Repository、Cognition 的 API 和授权协议。

### 14.11 本节结论

**GoalChat 是讨论聚合根；MainConversation 是 GoalChat 唯一的主要消息流；Message 是具有稳定身份、可靠顺序和产生时 Subject 归属的原始讨论记录。**

三者均由 Goal-chat 独立定义，不继承 AI-PM 旧 Conversation 实现。Subject 作为 GoalChat 内部的讨论主题，通过 lineage 共享同一 MainConversation 的原始消息历史；不创建 per-Subject Conversation，不复制消息正文。

本节形成领域模型 V0.1，后续应继续设计 Subject / lineage / Fork 可见性契约，再进入 schema、API 和实现拆分。

## 修订记录补充

- 2026-12-20：定义 GoalChat、MainConversation、Message 的独立领域职责、不变量、消息顺序、Subject 归属及生命周期约束。未定义 schema/API/部署方案；未修改实现仓库，未运行测试，未创建 PR。

## 15. CUT 对象所有权与交接语义专项修订（2026-12-20）

本节对本文早期章节中“Goal-chat 生成 CUT 草稿”“用户在 Goal-chat 确认 CUT”或“Goal-chat 提交已确认 CUT”等容易混淆对象所有权的表述作统一澄清；如与早期表述不一致，以本节及《外部系统集成边界契约 V0.1》第 5 节为准。

1. **Goal-chat 不是 CUT 创建者或所有者。** Goal-chat Completed 后，用户选择最终讨论成果；Goal-chat / LLM 将其整理为认知变更候选材料及来源关系。候选材料可以包含拟议 CUT DTO 内容，但不是正式 CUT 对象，不具有 CUT ID 或 CUT 生命周期。
2. **Cognition 定义 DTO，AI-PM 创建 CUT 对象。** Cognition 规范定义 CUT DTO 的结构和语义；AI-PM 接收候选材料后创建正式 CUT 草案，并拥有 CUT 身份、生命周期、用户确认权威记录、内容冻结与 digest 及分发调度。
3. **用户逐条确认属于 AI-PM workflow。** Goal-chat 可以呈现或承载 Review / 确认界面，但权威确认动作和记录必须由 AI-PM 执行和保存。Goal-chat 不得将自身的用户交互记录当作 AI-PM 已确认凭据。
4. **分发归 AI-PM。** AI-PM 向 KB、PC、ProjC 分别发起独立消费；三方各自判断。Goal-chat 不创建 CUT、不冻结内容、不分发，也不跟踪消费状态。
5. **可靠交接的对象是候选材料。** Goal-chat → AI-PM 的幂等、重试、受理回执和恢复机制保护的是认知变更候选材料的交接；只有 AI-PM 接受材料并创建 CUT 后，才存在正式 CUT 对象身份。

因此，本文早期出现的“Goal-chat 生成 CUT 草稿”应理解为“Goal-chat / LLM 整理拟议 CUT 内容材料”，不能解释为 Goal-chat 创建正式 CUT 草案对象；“用户确认 CUT”应理解为用户通过 AI-PM CUT workflow 确认正式 CUT，而不是 Goal-chat 自行记录权威确认。

该修订不改变 CUT Protocol Baseline V1 的行为基线，也不声称 AI-PM CUT Intake 或 Cognition 消费端到端实现已经完成。接口 schema、认证、幂等、受理和恢复契约仍须后续设计。


## 13. Owner decision — independent Goal-chat modeling supersedes prior Conversation-reuse recommendation

**Decision date: 2026-12-20.**

The Owner subsequently clarified the architecture direction: **Goal-chat is to be independently modeled and must not adopt the previous AI-PM Conversation implementation as its foundation.** This decision supersedes the reuse recommendations in §§1, 6.1–6.2, 7, 8, 11.1.3, 11.3–11.5 and the related recommendations in the earlier change history.

The current normative direction is:

1. Goal-chat owns its own domain model, aggregate boundary, identity, lifecycle and persistence/interaction contracts.
2. MainConversation is a Goal-chat domain concept and the single logical message stream. It is not an instruction to reuse the legacy `ai.conversation` entity or its Project/Principal-bound business semantics.
3. Message, Subject lineage, Current Subject, Goal-chat lifecycle, Execution and Context Manifest must follow the Goal-chat contracts. The legacy Conversation schema, history loader, access assumptions, active/archived lifecycle and response workflow are not the source of truth.
4. Do not create a migration or compatibility mapping that makes the old Conversation implementation the hidden authority for Goal-chat.
5. General-purpose technical capabilities (for example, model-provider connectivity, generic message transport primitives or low-level libraries) may be evaluated independently when implementation design is authorized. Such evaluation must not import legacy Conversation business semantics or be treated as a pre-approved reuse decision.
6. The legacy implementation facts recorded in this report remain historical evidence of the old system's limitations. They do not establish a requirement to extend or reuse that implementation.

This decision does not mean that Goal-chat must build a second copy of every generic infrastructure capability. It means the new domain and runtime design must stand on its own; any low-level capability reuse is a separate, evidence-based engineering decision and is outside this design task's implementation scope.

For Goal-chat 1.0 Alpha, the controlling consolidated document is 《HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1》. Where this historical review's earlier recommendation conflicts with that baseline, the baseline and the Owner decision prevail.

No implementation, schema, API, migration, test, PR, merge, release or deployment is authorized by this addendum.
