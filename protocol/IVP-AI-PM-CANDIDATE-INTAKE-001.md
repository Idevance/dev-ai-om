# IVP-AI-PM-CANDIDATE-INTAKE-001 — Goal-chat → AI-PM 认知变更候选材料交接协议

- 状态：**草稿（Draft）— 语义候选；传输与身份绑定 TBD**
- 版本：`0.1.0`
- 创建/更新日期：`2026-12-20`
- 提供方负责人：AI-PM（`Idevance/ai-pm`）
- 消费方负责人：Goal-chat（实现仓库/进程尚未确定）
- 协议类型：API
- 传输方式/绑定：TBD；本草案不指定 HTTP 路由、RPC、MCP 工具或消息总线
- 参与程序：AI-PM；Goal-chat runtime（独立建模，部署/仓库待定）
- 规范机器可读模式：TBD；本版本只定义最小交互语义，不可直接生成客户端
- 相关决策/需求/任务：HCI-01 Goal-chat 1.0 Alpha；DEV-TASK-094；`IVP-AI-PM-COGNITION-CUT-001`

## 1. 目的与边界

定义 Goal-chat 将用户选定的认知变更候选材料可靠交接给 AI-PM 的最小跨程序边界。

本协议只覆盖 **Goal-chat → AI-PM Candidate Handoff**。它不定义正式 CUT 的 DTO、生命周期、用户确认、冻结、分发或 KB / PC / ProjC 消费协议；这些继续由 `IVP-AI-PM-COGNITION-CUT-001` 负责。

- 解决的问题：让 AI-PM 可靠接收 Goal-chat 的用户选定成果，并能恢复重复/不确定交接。
- 范围内：一次逻辑交接的身份、候选材料、来源、持久化受理回执、幂等和失败恢复语义。
- 范围外：Goal-chat 对话/Subject 运行时、正式 CUT 管理、Cognition 消费、Task 创建、通用工作流。
- 领域对象负责人：Goal-chat 拥有 Goal-chat / Subject / Message / Candidate Handoff 的来源事实；AI-PM 拥有受理记录及正式 CUT 对象。
- 权威事实来源：Goal-chat 对话与用户选择记录；AI-PM 的持久化 Handoff Receipt；CUT 的权威记录在 AI-PM。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| AI-PM | 提供方 / 接收方 / CUT 权威 | `Idevance/ai-pm` | 当前 AI-PM 服务 | 受理记录、正式 CUT 身份与生命周期 |
| Goal-chat | 消费方 / 调用方 | TBD | 独立 Goal-chat runtime | Goal-chat 内容、用户成果选择、Handoff Identity 与来源引用 |

信任边界：
- AI-PM 必须认证调用方并独立授权本次交接；请求正文中的 OwnerScope、Goal-chat ID 或 Project/Product ID 不能自证权限。
- Goal-chat 的用户成果选择只授权提交这些候选材料，不等于用户确认任何正式 CUT。
- 来源引用是追溯信息，不自动授予 AI-PM 读取 Goal-chat 原始消息、附件、其他 Subject 或外部 Repository 的权限。
- Product-scoped 身份和授权接口尚未证明可用。该路径在身份/授权契约未就绪前必须 fail closed。
- Goal-chat runtime 的服务身份、用户委托凭据及其绑定方式均为 TBD；不得把现有用户 JWT 或 Harness credential 直接推定为合适凭据。

## 3. 交互生命周期

本协议只有一个业务操作：**Submit Candidate Handoff**。

1. Goal-chat 必须先处于用户确认的 `Completed` 状态，且用户已明确选择本次要交接的讨论成果。
2. Goal-chat 为一次逻辑交接生成并持久化稳定的 `handoff_id`，再提交完整候选材料包。
3. AI-PM 验证调用方身份/授权、来源与选择证据、材料结构和幂等身份。
4. AI-PM 将候选材料及来源引用持久化；只有持久化成功后才返回受理回执。
5. AI-PM 可随后创建零条、一条或多条正式 CUT 草案。候选材料与 CUT 不要求一对一。
6. Goal-chat 只记录 AI-PM 的受理回执及可选 CUT 外部引用；不镜像 CUT 状态，不等待 KB / PC / ProjC 消费完成。

受理回执表示“AI-PM 已可靠持久化交接”，不表示 CUT 已创建、已确认、已冻结或已分发。

## 4. 传输方式与端点

- 服务发现/基础地址：TBD。
- 方法/路由/主题/队列/工具：TBD。
- 内容类型/序列化/编码：TBD。
- 连接和分帧：TBD。
- 负载限制：TBD。
- 环境特定配置：TBD。
- TLS/服务身份要求：TBD。

**本草案不授权通过现有 `/conversations` 路由承载 Candidate Handoff。** 该路由属于旧 AI-PM Conversation / Discovery 工作流，不是 Goal-chat 的 Candidate Intake。

## 5. 线路契约

### 5.1 请求/命令模式（语义候选，非冻结 JSON Schema）

| 字段 | 语义 | 必填性 | 约束 |
|---|---|---|---|
| `contract_version` | Candidate Intake 协议版本 | 必填 | 精确线路编码 TBD |
| `handoff_id` | 一次逻辑交接的稳定身份 | 必填 | 由 Goal-chat 生成并在首次提交前持久化；重试复用；不等于 CUT ID |
| `source_goal_chat_id` | 来源 Goal-chat 身份 | 必填 | 必须能由 AI-PM 在授权范围内验证 |
| `selected_outcomes` | 用户在 Completed 阶段选定的成果 | 必填 | 不得包含未选成果，除非作为明确来源证据 |
| `candidate_materials` | 认知变更候选材料 | 必填 | 可为一项或多项；事实/推断/假设/未知须保持区分 |
| `provenance` | Goal-chat、Subject、派生路径、Message/成果定位 | 必填 | 仅引用本次选择可见且可解析的来源 |
| `selection_evidence` | 用户明确选择成果的证据引用 | 必填 | 证明成果选择，不证明 CUT 确认 |
| `owner_context` | OwnerScope 及必要 Product/Project 上下文引用 | 按适用范围 | 不得将上下文引用解释为授权 |
| `content_revision` | 本次交接内容版本/指纹 | 内部或线路字段 TBD | 同一 handoff_id 的重试内容必须完全相同 |

以上语义对应 HCI-01 Candidate Intake Contract V0.1 的概念结构。字段编码、具体类型、长度、nullability、规范序列化和摘要算法均未冻结。

### 5.2 响应/确认模式（语义候选，非冻结 JSON Schema）

| 字段 | 语义 | 必填性 | 约束 |
|---|---|---|---|
| `handoff_id` | 对应请求的逻辑交接身份 | 必填 | 必须与请求一致 |
| `receipt_id` | AI-PM 持久化受理凭据身份 | 必填 | AI-PM 分配；不等于 CUT ID |
| `accepted_at` | AI-PM 持久化受理时间 | 必填 | 时区/精度 TBD |
| `cut_refs` | AI-PM 已建立的零个或多个正式 CUT 外部引用 | 可选 | 不包含可变 CUT 状态副本；不代表用户确认 |

受理成功响应只能在 AI-PM 已持久化请求和来源材料后返回。HTTP 状态码/响应封装 TBD。

### 5.3 标识符与时间戳

- `handoff_id`：由 Goal-chat 为一次逻辑交接生成的稳定不透明标识；首次发送前必须持久化。具体 UUID/ULID/opaque-string 格式 TBD。
- `receipt_id`：由 AI-PM 分配，标识持久化受理记录。
- `cut_refs`：AI-PM 分配的 CUT 身份引用；不得由 Goal-chat 生成。
- 时间戳格式、时区、精度和保留期限 TBD。

### 5.4 最小交互示例（逻辑示意，不是可执行请求）

```text
Goal-chat -> AI-PM: SubmitCandidateHandoff(handoff_id=H, immutable_candidate_package)
AI-PM -> Goal-chat: HandoffAccepted(handoff_id=H, receipt_id=R, cut_refs=[])
```

若 AI-PM 已为该 handoff 建立 CUT 草案，`cut_refs` 可以包含零个或多个引用；该引用不表示 CUT 已确认。

## 6. 身份、权威性与权限

- 调用方身份：TBD；必须代表受授权的 Goal-chat runtime，不能由请求字段自报。
- 服务身份：AI-PM 当前服务身份；具体验证方式 TBD。
- 身份认证：TBD。
- 授权：AI-PM 对 Goal-chat runtime、OwnerScope 和 Product/Project 范围独立授权；Product identity/authorization 未就绪时 fail closed。
- 作用范围：仅限调用方有权提交的 Goal-chat 及其已选择成果。
- 读取/修改副作用：AI-PM 新增受理记录及来源引用；不直接修改 Goal-chat 原始消息/Subject，不直接写 KB/PC/ProjC 正式事实。
- 对象所有权：AI-PM 拥有 Handoff Receipt 和 CUT；Goal-chat 拥有 Candidate Handoff 来源事实。
- 委派语义：用户选择成果 ≠ CUT 确认；AI-PM/LLM 创建 CUT 草案 ≠ 用户确认。
- 审计要求：记录调用方主体、授权范围、handoff_id、receipt_id、结果、时间和来源定位；不得记录凭据秘密。

## 7. 错误与拒绝行为

| 错误类别 | 含义 | 可重试 | 可能已生效？ | 调用方操作 |
|---|---|---:|---:|---|
| Authentication / Authorization denied | 调用方或 OwnerScope 未获授权 | 否（除非凭据/授权修复） | 否 | 停止并处理授权 |
| Invalid / incomplete handoff | 完成状态、选择证据、材料或来源校验失败 | 否（修正后新逻辑交接） | 否 | 保留诊断，不伪造受理 |
| Idempotency conflict | 相同 handoff_id 对应不同内容 | 否 | 原请求可能已受理 | 不覆盖原记录；核实并以新身份提交修订材料 |
| Transient / response lost | 请求结果未知或响应丢失 | 是 | 是 | 使用相同 handoff_id 和完全相同内容重试 |
| Internal failure before durable persistence | AI-PM 未能完成可靠持久化 | 是 | 否（若服务能证明未持久化） | 相同身份/内容重试 |

精确错误码、HTTP 状态和错误封装 TBD。AI-PM 无法确定是否持久化时，不得返回成功；Goal-chat 必须把结果视为未知。

## 8. 截止时间、重试与幂等性

- 连接/读取/整体超时：TBD。
- 服务端截止时间：TBD。
- 可重试故障：网络中断、超时、暂时不可用且结果未知。
- 退避和抖动：TBD。
- 最大尝试次数/重试窗口：TBD。
- 幂等键：`handoff_id`，作用域为经认证的 Goal-chat 调用方/OwnerScope；精确 scope TBD。
- 去重范围和保留期限：TBD；必须至少覆盖可支持的恢复窗口。
- 相同 `handoff_id` + 相同内容：返回原受理凭据和当前可提供的关联结果，不产生重复逻辑受理或重复 CUT。
- 相同 `handoff_id` + 不同内容：拒绝；不得覆盖原始材料。
- 用户在交接前修改成果选择/材料：生成新的逻辑 handoff_id；可记录前序交接关系。
- 不要求单独的查询操作作为 Alpha 前置条件；用相同身份/内容重试必须能够恢复原受理凭据。是否提供查询接口留待实现需要证明。

## 9. 顺序与状态机

协议不建立复杂工作流。调用方仅需区分：
- `not_submitted`：尚未发送；
- `outcome_unknown`：已发送但未获得可验证受理回执；
- `accepted`：已获得 AI-PM 的持久化受理回执。

AI-PM 内部受理记录至少必须区分“未持久化”与“已持久化受理”。正式 CUT 状态不属于本协议。

| 当前状态 | 输入/事件 | 下一状态 | 负责人 | 重复/过期行为 |
|---|---|---|---|---|
| not_submitted | 提交 | outcome_unknown | Goal-chat | 先持久化 handoff_id 和内容 |
| outcome_unknown | 成功受理回执 | accepted | Goal-chat | 保存 receipt_id |
| outcome_unknown | 超时/连接失败 | outcome_unknown | Goal-chat | 使用相同 handoff_id 和相同内容重试 |
| accepted | 相同身份/内容重试 | accepted | AI-PM | 返回原受理凭据；不得重复受理 |
| accepted | 相同身份/不同内容 | accepted + conflict response | AI-PM | 原记录不可覆盖 |

## 10. 版本与兼容性

- 版本位置：协议版本字段及 provider-owned schema（具体位置 TBD）。
- 支持的版本：当前只有 Draft 0.1.0，无可互操作实现。
- 向后兼容的变更：待机器可读 schema 建立后定义。
- 破坏性变更：需新主版本或明确迁移策略。
- 弃用窗口、消费者迁移和回滚兼容性：TBD。

## 11. 可观测性与运维

- 关联/追踪传播：至少关联 `handoff_id` 与 AI-PM `receipt_id`；具体 trace header TBD。
- 必需日志字段：caller identity、authorization scope、handoff_id、receipt_id、outcome、timestamp；禁止记录 token/secret。
- 指标：受理成功/拒绝/幂等重放/冲突/结果未知恢复；具体名称 TBD。
- 审计事件：候选材料受理、拒绝、幂等重放和来源解析失败。
- 仪表板/告警/运行手册：TBD。

## 12. 一致性与测试

实现前必须建立 provider/consumer contract tests。至少覆盖：
1. Completed 且成果经用户选择的正常交接。
2. 非 Completed / Cancelled Goal-chat 被拒绝。
3. 未选择成果不被静默带入。
4. 来源引用越权、不可解析或不在当前可见 lineage 中时拒绝或要求补充授权。
5. 无效调用方身份/授权被拒绝，Product-scope 未就绪时 fail closed。
6. ACK 只在 durable persistence 后返回。
7. ACK 丢失后相同 handoff_id/内容重试返回原 receipt。
8. 相同 handoff_id/不同内容产生幂等冲突且不覆盖。
9. 一个交接关联零条、一条或多条 CUT 草案均可表示。
10. 受理回执不等于 CUT 确认/冻结/分发。
11. Goal-chat 不接收或镜像 KB / PC / ProjC 消费状态。
12. 失败前后不会产生重复逻辑受理或重复 CUT。

本草案未授权执行测试；以上为未来一致性验收场景。

## 13. 发布与迁移

当前无协议实现或消费者可用性声明。实现顺序、开关、环境配置和回滚方案均 TBD。

在进入实现前至少需要：
- Owner 对本协议设计的单独接受；
- Product/Project 身份和授权契约就绪并经验证；
- 传输方式、精确 schema、错误码、超时/重试、去重保留期及审计字段收敛；
- AI-PM provider-owned machine-readable schema；
- Goal-chat consumer contract tests 与 AI-PM provider contract tests；
- 明确实现 Task 和独立授权。

## 14. 未决问题与决策

| ID | 问题 | 负责人 | 是否阻塞 | 解决方案/证据 |
|---|---|---|---:|---|
| OQ-01 | Goal-chat runtime 的服务身份、凭据签发/轮换和用户委托语义是什么？ | AI-PM / Identity owner | 是 | Product/Project authorization design and exact source evidence |
| OQ-02 | Product OwnerScope 的稳定身份及可验证授权接口是什么？ | Product Domain / AI-PM | 是（Product scope） | C-01 closure; fail closed until ready |
| OQ-03 | 传输采用 HTTP、MCP 还是同一部署内的受控调用？ | AI-PM + Goal-chat | 是 | Pin deployment/process boundary and provider interface |
| OQ-04 | 具体线路字段类型、长度、编码、canonical serialization 与错误封装是什么？ | AI-PM | 是 | Freeze provider schema after OQ-01…03 |
| OQ-05 | Handoff Receipt / idempotency record 的保留期和恢复窗口是什么？ | AI-PM | 是 | Define retention against operational recovery needs |
| OQ-06 | CUT draft creation is synchronous or asynchronous after handoff persistence? | AI-PM | 否（receipt semantics unchanged） | Keep ACK separate; decide based on existing CUT workflow |
| OQ-07 | 是否需要独立查询回执端点？ | AI-PM + Goal-chat | 否（Alpha 可先以同身份重试恢复） | Re-evaluate only if retry response cannot satisfy UX/recovery |
| OQ-08 | 未来 Goal-chat 是否需要提交多个 Handoff 包之间的显式 lineage？ | Goal-chat + AI-PM | 否 | Alpha may omit unless a concrete correction workflow needs it |

## 15. 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.1.0 | 2026-12-20 | Initial draft based on HCI-01 Candidate Intake V0.1 and read-only AI-PM source discovery at `82529535f1356e0e9e5e7954f738a1336a89ca5c`; no transport/schema freeze | 未启用；不代表可实现 | DEV-TASK-094; Owner approval pending |
