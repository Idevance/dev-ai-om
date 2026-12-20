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

因此本轮判定为：**复用现有会话与执行基础设施的方向通过；直接复用现有 Conversation 实体作为完整 Goal-chat 领域实体不通过。** 需要先设计一个薄的 Goal-chat 领域映射/聚合层，再决定是否扩展或关联现有 Conversation。此处是设计缺口，不是要求建立第二套聊天系统。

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
| Goal-chat | ai.conversation | 部分复用 | 消息容器能力可复用；Project 强绑定、单 Principal 访问和生命周期不匹配 |
| MainConversation | ai.conversation + conversation_message | 部分复用 | 一对一底层线程是候选，但 Goal-chat 领域归属必须独立于 Project Conversation scope |
| Goal | Project Goal / Requirement / Task 等 | 不可直接映射 | 这些是不同权威、不同生命周期对象；Goal-chat Goal 五字段与 Pending / Confirmed 是新领域语义 |
| Subject | conversation_context_item | 不可映射 | Context Item 是业务对象引用，不是讨论主题或上下文分支 |
| Subject 派生 | 无现成等价实体 | 缺失 | ParentSubjectId / ForkMessageId、共享历史和分支隔离语义均未在 Conversation schema 中体现 |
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

### 6.2 引入薄的 Goal-chat 领域归属与上下文层

推荐概念结构（不是最终 schema/API）：

- GoalChat：一次讨论空间的领域身份、Product / Project 归属、生命周期和来源关系；
- MainConversation：复用 AI-PM Conversation 作为消息载体的候选关联；
- Goal：Goal-chat 内的目标候选和用户确认状态；
- Subject：Goal-chat 内的讨论主题和上下文边界；
- SubjectMessageLink（概念关系）：每条原始 Message 唯一归属实际产生它的 Subject；
- Subject lineage：ParentSubjectId / ForkMessageId 表达派生路径；
- CurrentSubject：每个 MainConversation 当前讨论焦点的明确状态。

此结构仅用于说明职责边界。不能据此直接创建数据库表；还需先解决 Product 级归属、Conversation 访问控制、消息历史可见性、派生消息查询和并发写入语义。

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

1. **归属与访问模型**：Goal-chat Product / Project 归属、一个 MainConversation 与一个或多个底层 Conversation 的关系、团队成员访问和单用户历史隔离。
2. **Subject / Message 语义**：消息唯一归属、派生点、共享前缀可见性、Current Subject 和服务端上下文构造。
3. **生命周期映射**：Goal-chat Completed / Cancelled 与底层 Conversation active / archived 的关系，明确取消与完成不能混淆。
4. **Goal / Subject 领域模型**：五字段 Goal、三字段 Subject、确认与派生关系的最小数据契约。
5. **上下文复用**：Context Anchor / Context Item / Public Outputs 如何被安全组合，不扩展它们的现有语义。
6. **CUT 接入边界**：等 AI-PM CUT wire contract 和 Cognition 服务契约准备好后，定义 Goal-chat 成果如何进入现有 AI-PM CUT 生命周期。

优先解决第 1、2 项，因为它们决定现有 Conversation 是否可以作为 MainConversation 的底层载体。其余设计不要先行固化成 schema 或 API。

## 8. 最终判定

**CONDITIONAL PASS — REUSE THE EXISTING CONVERSATION INFRASTRUCTURE, BUT DO NOT TREAT THE CURRENT CONVERSATION ROW AS THE COMPLETE GOAL-CHAT DOMAIN OBJECT.**

可以复用消息、上下文锚点、Context Item、Envelope、交互记录和执行基础设施；必须补齐 Product 级归属、Subject / Message 归属、Goal-chat 生命周期和团队访问语义。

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
