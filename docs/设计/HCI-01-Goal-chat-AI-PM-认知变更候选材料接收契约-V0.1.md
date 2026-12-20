# HCI-01 Goal-chat → AI-PM 认知变更候选材料接收契约 V0.1

- 状态：**PROPOSED — DOMAIN / INTEGRATION CONTRACT**
- 日期：2026-12-20
- 适用方：Goal-chat、AI-PM
- 上游依据：
  - [HCI-01 Goal-chat 独立领域模型 V0.1](./HCI-01-Goal-chat-独立领域模型-V0.1.md)
  - [HCI-01 Goal-chat 消息追加与 Subject 可见性契约 V0.1](./HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md)
  - [HCI-01 Goal-chat 独立交互执行模型 V0.1](./HCI-01-Goal-chat-独立交互执行模型-V0.1.md)
  - [HCI-01 Goal-chat 外部系统集成边界契约 V0.1](./HCI-01-Goal-chat-外部系统集成边界契约-V0.1.md)
  - [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)
  - [Idevance AI-PM 产品与系统架构基线 V1](../架构/Idevance-AI-PM-产品-与-系统-架构-基线-V1.md)

## 1. 目的

定义 Goal-chat 在完成讨论后，如何将用户选定的讨论成果交接给 AI-PM，使 AI-PM 能基于这些材料创建正式 CUT 草案，并由 AI-PM 继续管理 CUT Review、用户逐条确认、冻结和分发。

本契约只定义双方的领域责任、交接语义、可靠性要求和结果边界。它不定义 HTTP 路由、JSON 字段类型、认证协议、数据库表、消息队列或部署拓扑。

## 2. 核心原则

1. **交接对象是认知变更候选材料，不是 CUT。** Goal-chat 不创建、拥有或预分配 CUT ID。
2. **AI-PM 是正式 CUT 的创建者和权威所有者。** AI-PM 接收材料后，决定如何形成一个或多个正式 CUT 草案，并拥有其身份、生命周期和权威用户确认记录。
3. **Cognition 定义 CUT DTO。** DTO 结构和语义由 Cognition 规范定义；AI-PM 按该规范创建 CUT 对象。Goal-chat 不定义第二套 CUT DTO。
4. **用户决策分为两个不同层次。** 用户先在 Goal-chat 选择希望进入正式整理的讨论成果；之后用户在 AI-PM CUT workflow 中逐条 Review / 确认正式 CUT。前者不能替代后者。
5. **交接受理不等于 CUT 创建或确认。** AI-PM 对候选材料的持久化受理，只证明材料已可靠交接；不表示 CUT 草案已经创建、用户已经确认或已开始分发。
6. **不复制 CUT Protocol V1。** CUT 创建后的确认、冻结、服务 UUID、提交 ACK、三方分发、消费回调和结果跟踪，继续由 AI-PM 与 KB / PC / ProjC 按 CUT Protocol V1 负责。

## 2.1 1.0 Alpha 范围（优先约束）

本契约首先服务于 1.0 Alpha。实现和后续设计以能跑通最小闭环为准，不提前建设通用工作流平台。

Alpha 只要求：

1. 用户完成 Goal-chat，并选择需要交接的讨论成果。
2. Goal-chat 将这些成果整理成一份简单的候选材料交接包，附必要来源。
3. Goal-chat 将交接包提交给 AI-PM；AI-PM 接收并返回受理结果。
4. AI-PM 根据材料创建 CUT 草案；用户在 AI-PM 的 CUT workflow 中逐条 Review / 确认。
5. AI-PM 按现有 CUT Protocol 继续处理。

Alpha 不要求：

- 自动化、复杂或可配置的 CUT 拆分 / 合并算法；
- 候选材料与 CUT 的一对一映射；
- 多轮候选材料版本管理、撤回和复杂修订链；
- Goal-chat 自己维护 CUT 工作流或 CUT 状态；
- 独立的规则引擎、评分系统、编排引擎或通用审批框架；
- 在没有实际集成需要前，先定义完整 HTTP / RPC schema。

**默认策略：先保持候选材料简单、完整且可追溯。AI-PM / LLM 按业务意义形成 CUT；不确定时优先少拆，由用户在正式 CUT Review 中判断。** Alpha 中可以先采用简单的人工/LLM 辅助判断，不设计专门的自动拆分算法。

除非实现最小闭环确实需要，否则本契约中的扩展性要求均不构成 Alpha 的必做项。

## 3. 双方责任

| 参与方 | 负责 | 不负责 |
|---|---|---|
| Goal-chat | 完成讨论；整理用户选定成果；形成候选材料；提供准确来源关系；可靠交接；保留交接凭据及 AI-PM 返回的外部 CUT 引用 | 创建 CUT；分配 CUT ID；维护 CUT 状态；代替 AI-PM 记录 CUT 确认；冻结 CUT；向 KB / PC / ProjC 分发；跟踪消费结果 |
| AI-PM | 验证并持久化接收材料；创建正式 CUT 草案；管理 CUT 身份、内容、来源、Review / 确认、冻结、分发和结果跟踪；向用户呈现权威 workflow | 把 Goal-chat 的材料接收 ACK 当作用户 CUT 确认；把 Goal-chat 的局部 Subject 状态当作 CUT 状态 |
| Cognition 规范 | 定义 CUT DTO 的结构与语义 | 拥有 AI-PM CUT 工作项生命周期 |
| 用户 | 在 Goal-chat 选择最终讨论成果；在 AI-PM workflow 中逐条确认正式 CUT | 将一次成果选择视为对未来所有 CUT 的预先确认 |

## 4. 交接前置条件

Goal-chat 只有在以下条件满足时，才可以提交正式候选材料：

1. Goal-chat 已由用户标记为 `Completed`。
2. Goal-chat 已整理讨论成果，并由用户明确选择哪些成果进入正式整理。
3. 用户选择的成果能够追溯到其 Goal-chat、Subject 和相关讨论记录。
4. 未选择的 Subject、派生路径、讨论内容和探索结论不进入候选材料，除非它们被明确作为理解所选成果所必需的来源证据。
5. Goal-chat 已完成必要的来源与完整性检查；无法确认的事实、假设和不确定性不得伪装成已确认事实。

`Goal Confirmed`、Subject 状态变化、团队回复中的建议或普通对话认可，都不能单独满足交接条件。Cancelled 的 Goal-chat 不提交候选材料。

## 5. 候选材料的概念结构

一次交接可以包含一项或多项认知变更候选材料。候选材料是供 AI-PM 理解和创建 CUT 草案的输入，不要求一项候选材料与一条 CUT 一一对应。

### 5.1 交接包（Candidate Handoff）

交接包在概念上包含：

- **Handoff Identity**：用于识别一次逻辑交接和支持幂等恢复的稳定身份。它不是 CUT ID，也不能用于调用 CUT 消费接口。
- **Source Goal-chat**：来源 Goal-chat 的稳定身份及其 Completed 事实。
- **Selected Outcomes**：用户选择进入正式整理的成果集合。
- **Candidate Materials**：每项拟议认知变更的内容、理由、背景、必要约束及明确的不确定性。
- **Provenance**：每项材料的来源 Subject、派生路径和相关 Message / 最终成果定位。
- **Selection Evidence**：能够说明这些成果由用户在 Goal-chat 完成阶段选定的证据引用。它只证明成果选择，不证明用户已经确认任何 CUT。
- **Owner Context**：Goal-chat 的 OwnerScope / OwnerId 引用及必要的产品或项目上下文引用。不得把 OwnerScope 当作 Work Scope 或 Authorization。
- **Contract Version**：交接契约版本及必要的内容版本标识。

以上是概念字段，不是已冻结的 wire schema。精确字段名、编码、必填性和长度限制留待传输绑定设计。

### 5.2 单项候选材料

单项候选材料应足以让 AI-PM / LLM 判断是否形成独立 CUT 草案。内容可包括：

- 拟议认知变更的清晰陈述；
- 为什么需要该变更及其业务背景；
- 支持该变更的证据、讨论结论或来源引用；
- 与现有认知的潜在冲突（如已知）；
- 事实、推断、假设、建议和未知的区分；
- 必要的关联对象引用，例如 Requirement；关联是可选的，不推定 Goal-chat Goal 就是正式 Requirement；
- 仍需用户澄清或 LLM 审阅的事项。

不要为满足统一模板而强制填入讨论中不存在的信息。缺少的内容应明确标记未知或留空，不得编造。

### 5.3 来源与派生 Subject

- 来源应引用 Goal-chat 原始身份、Subject 身份、Message 身份及可追溯的派生路径；不得复制整段 MainConversation 作为第二份消息记录。
- 派生 Subject 的可见性遵守 Goal-chat 服务端既有 lineage / ForkMessageId 契约。交接材料只能引用当前 Subject 实际可见的来源。
- AI-PM 不应假设某个 Subject 的全部祖先消息或兄弟 Subject 内容都自动属于本次选定成果。
- 跨 Subject 引用只作为显式来源材料；引用不代表用户已采纳该来源中的所有观点。
- Goal-chat 负责保证引用在其授权边界内可解析；AI-PM 不应通过交接材料获得额外的 Goal-chat 读取权限。

## 6. AI-PM 接收与 CUT 草案创建

1. AI-PM 验证调用方身份、交接权限、Handoff Identity、Goal-chat Completed 前置条件、材料结构和来源引用。
2. AI-PM 对一次逻辑交接执行幂等处理；重复交接不得创建重复的逻辑接收记录或重复 CUT 草案。
3. AI-PM 持久化候选材料，并返回交接受理凭据。只有完成持久化后才能报告已受理。
4. AI-PM 基于候选材料及自身 CUT workflow，判断应创建零条、一条或多条 CUT 草案。候选材料与 CUT 不是一对一映射。
5. AI-PM 为每个正式 CUT 分配自己的 CUT 身份，保留从 CUT 回溯至候选材料和 Goal-chat 来源的 provenance。
6. AI-PM / LLM 对 CUT 草案执行 CUT Protocol V1 规定的审阅；用户逐条确认每条正式 CUT。
7. 用户确认后，AI-PM 冻结 CUT payload 并计算内容 digest，再按 CUT Protocol V1 向 KB、PC、ProjC 分别分发。

AI-PM 可以在创建草案前要求补充信息，或判断某项候选材料无需形成 CUT。不能为了证明交接成功而强制创建 CUT。

## 7. 接收回执与结果语义

必须区分以下事实：

| 事实 | 含义 | 不代表 |
|---|---|---|
| Handoff Received / Accepted | AI-PM 已验证并持久化候选材料 | CUT 已创建、已确认或已分发 |
| CUT Draft Created | AI-PM 已创建正式 CUT 草案并分配 CUT ID | 用户已确认 |
| CUT Confirmed | 用户已通过 AI-PM workflow 确认该 CUT，AI-PM 已记录权威确认 | KB / PC / ProjC 已接受 |
| CUT Dispatched | AI-PM 已按 CUT Protocol V1 启动各服务独立提交 | 三方均已处理完成 |
| Service Terminal Result | 某个认知服务已报告 accepted / discarded / failed | 其他服务具有相同结果 |

AI-PM 的交接受理凭据和 CUT ID 是不同身份。Goal-chat 可以保存受理凭据和 AI-PM 返回的 CUT ID 引用以便追溯，但不得保存可变 CUT 状态副本。

AI-PM 返回的 CUT 引用可以包含零个或多个 CUT ID。该返回结果不是 Goal-chat 领域对象，也不改变 Goal-chat 生命周期。

## 8. 幂等、失败与恢复

### 8.1 稳定交接身份

- 同一份逻辑候选材料交接在重试时必须使用相同 Handoff Identity 和相同内容。
- 同一 Handoff Identity + 相同内容：AI-PM 返回原有受理凭据及当前可提供的关联结果，不创建重复接收记录或重复 CUT。
- 同一 Handoff Identity + 不同内容：AI-PM 拒绝为幂等冲突；不得覆盖原材料。
- 若用户在交接前改变了所选成果或候选内容，应形成新的逻辑交接身份；不得用旧身份提交修改后的内容。
- Handoff Identity 不是 CUT ID，也不是 CUT Protocol V1 中由 KB / PC / ProjC 各自生成的 request UUID。

### 8.2 交接结果不确定

- 网络超时或响应丢失不等于 AI-PM 未接收。
- Goal-chat 必须使用原 Handoff Identity 和完全相同内容重试，或通过后续查询/恢复机制核实既有受理凭据；不得生成新身份盲目重复提交。
- AI-PM 必须能够从持久化接收记录恢复已受理交接及其 CUT 草案关联。
- AI-PM 只有在候选材料持久化完成后才返回受理成功。
- 若 AI-PM 无法确认是否持久化，不得伪造成功回执；调用方保持结果未知并按相同身份恢复。

### 8.3 内容修改

已受理交接不可原地覆盖。若需要修正材料，应由 Goal-chat 在重新确认成果选择后提交新的 Handoff Identity，并明确关联其前序交接（如有）。这不会修改或重新打开任何已经创建的 CUT；正式 CUT 的不可变生命周期继续遵守 CUT Protocol V1。

## 9. Goal-chat 的状态与数据边界

- Goal-chat 只需要知道交接是否已被 AI-PM 可靠受理，以及可用于来源追溯的外部引用。
- Goal-chat 不维护 CUT Draft / Confirmed / Submitted / Accepted / Discarded / Failed 状态机。
- Goal-chat 不需要镜像 AI-PM 的 CUT 审阅历史、冻结 digest、服务 request UUID、分发状态或消费回调。
- AI-PM CUT workflow 可以嵌入或由 Goal-chat UI 呈现，但界面呈现不能改变 AI-PM 的权威所有权。
- Goal-chat Completed 不等待 KB / PC / ProjC 消费完成；Goal-chat 生命周期与后续 CUT 生命周期独立。
- 用户可以离开或结束 Goal-chat 后继续在 AI-PM workflow 中 Review CUT；不得要求 Goal-chat 保持运行才能完成 CUT 流程。

## 10. 安全与授权边界

1. AI-PM 必须独立验证 Goal-chat 调用方身份及其提交候选材料的权限。
2. Goal-chat 的 OwnerScope、Work Scope 和 Authorization 是不同概念；交接不授予 AI-PM 或模型超出调用方权限的资源访问权。
3. 来源引用不自动授予 AI-PM 读取原始消息、附件、其他 Subject 或外部 Repository 的权限。
4. 对无法解析、已撤销或调用方无权提供的来源，AI-PM 应拒绝或要求通过明确授权的方式补充；不得静默扩大访问。
5. LLM 整理的内容属于候选材料；模型生成、AI-PM 接收或 CUT 草案创建均不构成用户确认。
6. CUT 确认及后续分发权限严格遵守 CUT Protocol V1 和各 Cognition 服务的权威规则。

## 11. 明确不在本契约范围内

- CUT DTO 的最终字段和序列化格式；
- AI-PM CUT 内部状态机及 UI 组件细节；
- HTTP / RPC endpoint、认证 token、签名和授权 claim；
- Handoff Identity 的具体格式、存储表、索引及保留期限；
- 交接请求和响应的具体 JSON schema；
- 传输重试退避、超时、限流和监控参数；
- AI-PM 内部模型调用、LLM prompt、Agent Runtime 和工具编排；
- KB / PC / ProjC 的 request UUID、ACK、回调和 Git 消费实现；
- Goal-chat 以外的 AI-PM CUT 来源（Conversation、Task、工程发现等）。

上述事项应在后续 wire-level API / transport binding 设计中确定，不得从本契约猜测实现。

## 12. 设计结论与后续工作

本契约建立了唯一正确的交接语义：

**Goal-chat → AI-PM：认知变更候选材料。AI-PM：创建并拥有正式 CUT。Cognition：定义 CUT DTO。KB / PC / ProjC：独立消费并作出领域决定。**

下一步先验证 AI-PM 是否已有可复用的候选材料 / CUT 创建入口。只有为了跑通 1.0 Alpha 最小闭环而确有必要时，才补充最小 wire schema 和接收细节；其余复杂机制延后。不得先设计一套独立于 AI-PM CUT workflow 的 Goal-chat 专属 CUT 管理系统。

本文为 PROPOSED 领域 / 集成契约。它不代表 API 已存在、不代表 AI-PM Intake 已实现，也不授权任何实现仓库代码修改、测试、PR、合并或部署。
