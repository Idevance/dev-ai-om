# IVP-AI-PM-CANDIDATE-INTAKE-001 — Goal-chat → AI-PM 认知变更候选材料交接协议

- 状态：**Draft 0.2.9 — Phase-1 Candidate Intake 与 Phase-2 Handoff Receipt → CUT 草案入口在 `Idevance/ai-pm` 已实现；实现级绑定见 §23、§24；not activated, not Owner-accepted**
- 版本：`0.2.9`
- 创建/更新日期：`2026-12-31`
- Owner 决策：DEV-TASK-099 的语义决策经 DEV-TASK-101 部署边界决策修订；本版进程内物理契约见 §20（DEV-TASK-102），实现前源码核验见 §21（DEV-TASK-103）。
- 提供方负责人：AI-PM（`Idevance/ai-pm`）
- 消费方负责人：Goal-chat（AI-PM System 内部独立领域模块）
- 协议类型：API
- 传输方式/绑定：同进程内部应用接口；不定义公共 HTTP/RPC/MCP/消息总线端点
- 参与模块：AI-PM Core / Candidate Intake；Goal-chat domain module（同一 AI-PM 部署边界）
- 规范机器可读模式：TBD；本版本只定义最小交互语义，不可直接生成客户端
- 相关决策/需求/任务：HCI-01 Goal-chat 1.0 Alpha；DEV-TASK-093…101；`IVP-AI-PM-COGNITION-CUT-001`

## 1. 目的与边界

定义 Goal-chat 将用户选定的认知变更候选材料可靠交接给 AI-PM 的最小模块交接边界。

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
- Product-scoped identity and owning-Team authorization are evidenced in AI-PM `pm-application::product::product_profile`; current Alpha uses the same TrustedHuman + active human owning-Team membership rule as Project scope. Product Member Owner is not the authorization source. See §21 / DEV-TASK-103.
- Historical note: independent Goal-chat workload identity, service-JWT and opaque grant language in this earlier section is superseded for Alpha by DEV-TASK-101 and §20. Goal-chat is an in-process AI-PM domain module; explicit human consent and AI-PM-side authorization remain required.

## 3. 交互生命周期

本协议只有一个业务操作：**Submit Candidate Handoff**。

1. Goal-chat 必须先处于用户确认的 `Completed` 状态，且用户已明确选择本次要交接的讨论成果。
2. Goal-chat 为一次逻辑交接生成并持久化稳定的 `handoff_id`，再提交完整候选材料包。
3. AI-PM 验证调用方身份/授权、来源与选择证据、材料结构和幂等身份。
4. AI-PM 验证 workload identity、一次性 grant、delegating human 当前资格、精确 OwnerScope、handoff identity 和内容指纹。
5. AI-PM 将候选包、grant 消费和受理记录可靠持久化；只有可恢复的 durable acceptance 完成后才返回 receipt。
6. AI-PM 可在受理后创建零条、一条或多条正式 CUT 草案；receipt 不表示 CUT 已创建。Goal-chat 只记录 receipt 和可选 CUT identity references，不镜像 CUT 状态，也不等待 KB / PC / ProjC 消费完成。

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

受理成功响应只能在 AI-PM 已持久化候选包、grant 消费记录和受理记录后返回。Receipt 不承诺 CUT 草案已创建；HTTP 状态码/响应封装 TBD。

### 5.3 标识符与时间戳

- `handoff_id`：由 Goal-chat 为一次逻辑交接生成的稳定不透明标识；首次发送前必须持久化。具体 UUID/ULID/opaque-string 格式 TBD。
- `receipt_id`：由 AI-PM 分配，标识持久化受理记录。
- `cut_refs`：AI-PM 分配的 CUT 身份引用；不得由 Goal-chat 生成。
- 时间戳格式、时区、精度和保留期限 TBD。

### 5.4 最小交互示例（逻辑示意，不是可执行请求）

```text
Goal-chat -> AI-PM: SubmitCandidateHandoff(handoff_id=H, immutable_candidate_package)
AI-PM -> Goal-chat: HandoffAccepted(handoff_id=H, receipt_id=R)
```

该逻辑示例只表示 durable Candidate Handoff acceptance，不表示 CUT 已创建、确认、冻结或分发。CUT identity references 如需后续呈现，应作为独立的 AI-PM 后续关联信息，不改变 receipt 语义。

## 6. 身份、权威性与权限

- 部署边界：根据 DEV-TASK-101 Owner-confirmed decision，Goal-chat 1.0 Alpha 是 AI-PM System 内部独立领域模块，不是独立微服务；通过受控内部应用接口调用 AI-PM Candidate Intake。
- 内部调用身份：不要求独立 Goal-chat workload principal、bootstrap credential、service-JWT 或 `goal-chat → ai-pm` audience grant。内部接口不得成为匿名入口或允许任意模块绕过领域授权。
- 人类授权主体：delegating human 必须由可信的人类认证上下文证明；不得由 Goal-chat 请求字段自报，不得把 human credential 当作长期模块凭据。
- AI-PM 是 Candidate Intake、Handoff Receipt、CUT 与 Task 的权威。AI-PM 必须验证用户对精确 OwnerScope 的当前资格；Product 授权能力未证明时 Product-scoped handoff fail closed。
- 每次 handoff 的用户授权必须明确绑定 Goal-chat instance、精确 OwnerScope、handoff_id、候选包内容指纹和唯一 submit operation。实现可采用适合进程内调用的授权上下文/凭据；是否保留持久化 opaque one-time grant 由物理契约选择，不得省略授权、绑定、防重放和审计。
- 作用范围：仅限用户明确选定并授权提交的 Goal-chat 成果。
- 读取/修改副作用：AI-PM 新增受理记录及来源引用；不直接修改 Goal-chat 原始消息/Subject，不直接写 KB/PC/ProjC 正式事实。
- 对象所有权：AI-PM 拥有 Handoff Receipt 和 CUT；Goal-chat 拥有 Candidate Handoff 来源事实。
- 委派语义：用户选择成果 ≠ CUT 确认；AI-PM/LLM 创建 CUT 草案 ≠ 用户确认。
- 审计要求：记录人类授权主体、内部调用模块、授权范围、handoff_id、receipt_id、结果、时间和来源定位；不得记录凭据秘密。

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
- 幂等身份：`handoff_id`，并绑定 authenticated workload、tenant 和精确 OwnerScope；内容指纹必须与首次提交一致。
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
- 当前设计版本：Draft 0.2.2；Owner 已接受语义基线（附条件）；无可互操作实现或启用声明。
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

当前无协议实现或消费者可用性声明。Draft 0.2.2 是 Owner 已接受但附带条件的语义基线，不是已启用的 provider/consumer contract。实现顺序、开关、环境配置和回滚方案均 TBD。

进入实现前至少需要：
- Owner 对语义协议及残余决策的明确接受；
- workload issuer/client/audience/rotation 与 AI-PM 专用接收边界经证据验证；
- Product/Project delegator eligibility 和 Product OwnerScope 可验证授权契约经 Owner 裁决并证明可用；
- grant TTL、撤销/失效权威、持久化原子性、receipt/idempotency retention 与恢复窗口明确；
- selection-evidence trust boundary 已获 Owner 接受（DEV-TASK-099）；如要求独立语义证明，须另立并接受更强证明设计；
- 传输方式、精确 schema、错误码、超时/重试、审计字段和 provider-owned machine-readable schema 完成独立设计；
- Goal-chat consumer 与 AI-PM provider contract tests 的设计/实施 Task 获得单独授权；
- 明确实现 Task 和独立授权。

## 14. Owner decisions 与物理契约前置问题

Owner 于 2026-12-21 明确授权按 DEV-TASK-098 推荐方案作出并登记以下决策（DEV-TASK-099）。这些决策接受语义方向，不证明所需技术能力已实现或证据已满足。

| ID | 决策/问题 | 负责人 | 阻塞性 | 当前建议/证据状态 |
|---|---|---|---:|---|
| D-01 | Goal-chat 是否作为独立 workload 服务接入 LMMS service identity？ | Owner | 已由 DEV-TASK-101 新决策取代 | **Alpha 不适用**：Owner 后续确认 Goal-chat 为 AI-PM 内部独立领域模块，不是独立微服务；不建立 Goal-chat service owner/bootstrap credential/service-JWT/audience grant。DEV-TASK-099 原 D-01 作为历史决策保留，不再作为 Alpha 部署前提。用户委托与 OwnerScope 授权仍须保留。 |
| D-02 | Delegation grant 的资源侧签发权威 | AI-PM / Owner | 已裁决 | **Owner 接受** AI-PM 作为 resource-side grant authority；human authorization 直接向 AI-PM 发起，runtime 不接触 human credential |
| D-03 | Product/Project delegator eligibility predicate | Owner + Product/Project domain owners | 已裁决；验证仍阻塞 | **Owner 接受** Product/Project 统一采用精确 OwnerScope owning Team 的 active human member；AI-PM 仍须独立授权操作；资格不可验证时 fail closed |
| D-04 | 一次性 grant 的精确 TTL、撤销及恢复保留策略 | Owner + AI-PM | 是 | **Owner 接受语义**：一 grant/一 handoff_id + fingerprint + submit operation；有限期、可撤销、durable acceptance 后消费；精确 TTL、receipt/idempotency retention 仍 TBD |
| D-06 | grant invalidation/suspension triggers 及权威信号来源 | Owner + Identity/Domain owners | 是 | **Owner 接受** grant revoke/expiry、delegator 资格丧失、OwnerScope/tenant disablement、workload disablement/revocation、安全暂停均阻止新 acceptance；信号权威来源与并发线性化 TBD |
| C-01 | Product OwnerScope 稳定身份与可验证授权接口是否可用 | Product Domain + AI-PM | 是（Product scope） | **Owner 接受 fail-closed**：稳定 Product identity 与 resource-side authorization 未证明前不得接受 Product-scoped handoff |
| SEL-01 | 是否接受 Goal-chat workload 构造 selection package 的信任边界 | Owner | Alpha 决策已裁决 | **Owner 接受 Alpha trust boundary**：UI 展示完整候选包并明确选择，AI-PM 核验 handoff_id + fingerprint；fingerprint 只证明完整性，不证明 UI/source semantic correspondence；更强证明另立设计 |
| PHY-01 | 传输、端点、schema、错误封装、canonical serialization、存储事务与测试物理绑定 | AI-PM + Goal-chat | 是（实现前） | 需另立物理契约设计；本版本不冻结 |


## 15. 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.2.7 | 2026-12-21 | DEV-TASK-104 defines one receipt aggregate containing immutable accepted package snapshot; tenant-scoped unique handoff key; immutable replay/conflict semantics; atomic scope-specific audit | 未启用；不冻结物理 schema / migration / fingerprint algorithm | DEV-TASK-104; AI-approved with conditions |
| 0.1.0 | 2026-12-20 | Initial draft based on HCI-01 Candidate Intake V0.1 and read-only AI-PM source discovery at `82529535f1356e0e9e5e7954f738a1336a89ca5c`; no transport/schema freeze | 未启用；不代表可实现 | DEV-TASK-094; Owner approval pending |
| 0.2.2 | 2026-12-21 | DEV-TASK-099 records Owner decisions for D-01/D-02/D-03/D-04/D-06/C-01/SEL-01; semantics accepted with explicit evidence and physical-contract conditions | 语义已接受；未启用、未 implementation-ready | Owner delegated decision authorization; DEV-TASK-099 |


## 16. 语义基线 V0.2.2（DEV-TASK-097/098/099 收敛）

本节为本协议当前有效的语义基线；§§1–15 已按 DEV-TASK-098 清理，并由 DEV-TASK-099 登记 Owner 决策。它只定义行为语义，不冻结物理传输或线路格式。

### 16.1 权威参与方与对象所有权

1. **Goal-chat** 是独立领域和运行时边界。它拥有 Goal-chat、Subject、Message、用户选择记录、候选成果来源事实、Candidate Handoff package 及其 provenance。
2. **Goal-chat workload** 是独立服务主体（workload principal），必须通过受信任的服务身份通道认证；不得伪装成 delegating human，也不得把 human JWT/credential 传递给 runtime。
3. **Delegating human** 是发起本次成果交接授权的人类主体。其身份由 AI-PM 信任的现有人类认证通道证明。
4. **AI-PM** 是 Candidate Handoff 的资源侧授权权威和接收方；拥有 delegation grant 的签发/状态、Handoff Receipt、受理记录、正式 CUT 身份与生命周期、用户确认记录、冻结和分发权威。
5. **KB、PC、ProjC** 不参与 Candidate Handoff 授权或受理；它们只按 CUT Protocol V1 独立消费经用户逐条确认并由 AI-PM 冻结/分发的正式 CUT。
6. Candidate Handoff、Handoff Receipt、delegation grant 和 CUT 是不同对象；它们的 ID、状态和权威不得混用。

### 16.2 Goal-chat 交接资格与选择授权

1. Goal-chat 只有在用户明确将其状态置为 `Completed` 后，才可进入最终成果选择/交接阶段。LLM 可建议完成，不得代替用户完成。
2. `Cancelled` 是终态，不得交接；取消保留历史，但不整理最终交接包。
3. Completed 不自动意味着交接。用户可以选择零项成果；零项选择不创建 Handoff。
4. 每次交接必须由用户在 Goal-chat UI 中明确选择本次要提交的成果。LLM 可整理、解释、提出选择建议，但不得将未选择成果静默加入候选包。
5. 用户选择只授权将本次选定成果作为 Candidate Handoff 提交给 AI-PM；不授权 AI-PM 将其解释为正式 CUT，也不确认任何 CUT。
6. 用户在首次提交前修改选择或候选包，形成新的逻辑 handoff，必须使用新的 `handoff_id` 和新的 delegation grant。已授权/已提交包不得被 runtime 原位替换。
7. Goal-chat 的 Subject/Message lineage 用于来源追溯；引用本身不授予 AI-PM 读取私有消息、附件、其他 Subject 或外部 Repository 的权限。

### 16.3 Workload identity 与一次性 delegated authorization

1. Goal-chat runtime 必须作为独立 workload principal 认证。AI-PM 仅在专用 Candidate Handoff boundary 接受该 workload；不得因此全局放宽通用 business REST 的 service JWT 接受规则。
2. 复用 LMMS 既有 service identity 路径：Goal-chat 使用独立 service owner 的 bootstrap credential，通过 token-service 申请 `aud=ai-pm` 的短期 service-JWT；签发依赖精确 owner→audience grant。该基础设施路径已由 DEV-TASK-100 源码核验，但 Goal-chat owner/grant 的实际部署状态与 AI-PM narrow inbound acceptance boundary 尚未证明/实现，故不得声称通道已就绪。
3. AI-PM 是资源侧 delegation grant authority。人类授权操作必须由 human-authenticated session 直接向 AI-PM 发起；human credential 不得交给 Goal-chat runtime。
4. 一个 grant **只授权一个 handoff**，且至少绑定：
   - tenant；
   - delegating human；
   - authenticated Goal-chat workload identity；
   - Goal-chat instance；
   - 精确 OwnerScope kind 与 identity（Product 或 Project，二者不可互换）；
   - 一个稳定 `handoff_id`；
   - 本次完整候选包的内容指纹；
   - 唯一允许的 Candidate Handoff submit operation。
5. Grant reference 是 opaque reference，不是 bearer credential；只有与已认证的匹配 Goal-chat workload identity 结合时才有效。
6. AI-PM 在签发 grant 时验证 delegating human 对精确 OwnerScope 的当前资格；提交时再次验证 workload、tenant、Goal-chat、OwnerScope、operation、handoff_id、内容指纹及 human 当前资格。
7. **Owner 已接受** Product 与 Project 均以精确 OwnerScope owning Team 的 active human member 作为 delegator eligibility predicate。Product Member/Owner 责任角色不自动等于授权资格；Project Member 行不应被误作 TrustedHuman 的唯一资格来源。该决策不代表 Candidate Handoff operation authorization 已实现或已验证。
8. Product grant 不扩展到 linked Projects；Project grant 不扩展到 Product。跨 scope 交接必须另行授权。无法解析身份、tenant、owning Team、成员资格或生命周期时 fail closed。
9. Grant 状态语义为 `Active`、`Consumed`、`Revoked`、`Expired`。有效期必须有限且可撤销；精确时长与运行保留策略 TBD。成功持久化受理后原子消费。撤销/过期/资格丧失/OwnerScope 或 tenant 停用/workload 停用/安全暂停等条件触发拒绝；最终失效条件清单仍需 Owner 裁决。
10. 对同一 `handoff_id`、同一指纹的幂等重试，AI-PM 返回原 receipt，不因 grant 已 Consumed 而拒绝恢复；不同内容不得复用 grant。

### 16.4 Selection evidence 与信任边界

1. Goal-chat UI 必须向用户展示本次选定成果及将被交接的候选包内容；human-authenticated session 直接向 AI-PM 申请 grant，并绑定一个 `handoff_id` 与候选包内容指纹。
2. AI-PM 将该指纹绑定到一次性 grant；提交时重新计算/核对指纹，确保 runtime 不能在授权后替换包内容。
3. AI-PM 不读取 Goal-chat 私有消息库来重新解释用户选择，也不独立证明 UI 展示内容与源消息之间的语义对应关系。AI-PM 信任已认证的 Goal-chat workload 按其权威选择记录构造候选包及 provenance。
4. 因此，内容指纹证明包的完整性/一致性，不证明 UI/授权展示本身正确，也不证明选择与源消息的语义对应关系。若 UI/授权展示被攻陷，仍可能诱导用户授权错误内容。
5. 若 Owner 要求 AI-PM 独立证明选择与原始消息的对应关系，必须另立签名选择凭据或受控证明设计；当前协议不假定该机制存在。

### 16.5 OwnerScope 语义

- 一个 handoff grant 只绑定一个 OwnerScope。
- Product 与 Project 是互斥且精确的授权范围；关联关系、父子关系或链接关系不构成授权传播。
- 请求正文中的 OwnerScope、Product/Project ID、Goal-chat ID、selected outcome 或 provenance 仅为待验证上下文，不构成授权证据。
- Product identity/authorization 资格和可验证接口尚未证明可用时，Product-scoped handoff 必须 fail closed；不得降级为无 scope 或借用 Project 授权。
- 任何无法明确归属单一 OwnerScope 的包不得由服务端猜测归属；应拒绝或要求用户在 Goal-chat 侧明确选择精确 scope 后重新授权。

### 16.6 Handoff package、指纹与持久化受理

1. Goal-chat 在首次发送前持久化稳定 `handoff_id` 和不可变候选包。重试必须复用同一身份和完全相同内容。
2. 候选包至少保留 selected outcomes、candidate materials、provenance、selection evidence reference、精确 OwnerScope context 和内容指纹语义。具体字段、类型、规范序列化与摘要算法不在本版本冻结。
3. AI-PM 验证 workload identity、grant、tenant、delegator、OwnerScope、Goal-chat instance、handoff_id、submit operation、内容指纹、选择/完成条件以及来源引用的允许性。
4. AI-PM 只有在候选包、授权消费记录和受理记录成功持久化后才返回 durable receipt。授权消费与受理持久化必须具有原子语义：不能出现 grant 已消费但无可恢复 receipt 的状态。
5. AI-PM 无法确定是否完成持久化时，不得返回成功；Goal-chat 将结果视为 `outcome_unknown`，并以相同 handoff_id/内容重试。
6. Handoff Receipt 至少在语义上标识 handoff、AI-PM receipt identity、durable acceptance time 和内容指纹。物理字段及是否携带 CUT refs 未冻结。

### 16.7 幂等、重放与内容变更

- `handoff_id` 是一次逻辑交接的稳定身份；去重还必须受 authenticated workload、tenant 和精确 OwnerScope 约束，不能跨主体/租户/范围误合并。
- 同 handoff_id + 同内容指纹：返回原 receipt；不得重复逻辑受理，也不得重复创建 CUT 草案。
- 同 handoff_id + 不同内容指纹：拒绝 idempotency conflict；原始包和 receipt 不得覆盖。
- 已受理包的修正/补充是新的逻辑 handoff，使用新 handoff_id、新指纹、新 grant；可以保留前序 handoff 关系，但不得修改旧包。
- 重试恢复必须在 grant 已 Consumed 后仍可识别同一 authenticated workload + 同一 handoff + 同一内容，并返回原 receipt；该恢复例外不允许更改内容或扩大 scope。
- 去重记录保留期限至少覆盖已承诺的恢复窗口；具体期限、查询端点和重试预算 TBD。

### 16.8 Receipt、CUT 草案与 CUT 确认严格分离

1. Receipt 表示 AI-PM 已可靠持久化接受 Candidate Handoff。它不表示 CUT 已创建。
2. AI-PM 后续可从一个 handoff 创建零个、一条或多条 CUT 草案；候选材料与 CUT 不要求一对一。CUT 的拆分/合并由 AI-PM/LLM 按业务意义形成，不确定时优先少拆。
3. CUT 草案由 AI-PM 拥有。LLM 可以协助形成/审查；Goal-chat 不拥有 CUT ID、CUT 状态、冻结或分发权。
4. 每个正式 CUT 必须由用户逐条明确确认。用户选择 Candidate Handoff、完成 Goal-chat、发放 delegation grant 或收到 receipt，均不能替代 CUT confirmation。
5. 用户确认后，AI-PM 冻结 CUT 内容并计算其 digest；只有冻结后的 CUT 按 CUT Protocol V1 分发给 KB、PC、ProjC。
6. CUT 后续修正使用新 CUT；不修改已确认/消费 CUT。KB、PC、ProjC 独立作出领域决定。
7. Goal-chat 可显示 AI-PM 提供的 CUT 引用，但不得将可变 CUT 状态作为自身权威副本；也不等待 cognition services 消费结束。

### 16.9 审计

AI-PM 至少记录双主体审计事实：authenticated workload caller 与 delegating human；并关联 tenant、exact OwnerScope、Goal-chat instance、handoff_id、content fingerprint、grant identity/status transition、receipt identity、操作结果与时间。不得记录凭据秘密。审计必须能区分授权拒绝、受理、幂等重放、内容冲突、撤销/过期和未知结果恢复。

### 16.10 仍然未冻结的物理绑定

以下内容明确保持 TBD，后续必须基于实现证据和 Owner 裁决确定：传输/端点/协议；既有 LMMS service identity 的具体接入参数与部署绑定（owner provisioning、audience grant、凭据交付/撤销、AI-PM narrow inbound route）；token claims 与 grant reference 编码；JSON/DTO/字段类型/长度/nullability；canonical serialization 和指纹算法；错误码/响应封装；精确 grant TTL、receipt/idempotency retention、timeout/retry/backoff；存储事务和原子消费实现；审计 schema；contract tests 物理结构。不得从本节语义示例臆造这些绑定。

### 16.11 Owner decisions 与实现前置条件（DEV-TASK-099）

- D-01：Owner 有条件接受复用 LMMS 既有 service identity；owner bootstrap、service-JWT 签发和精确 audience grant 机制已由 DEV-TASK-100 源码核验。Goal-chat 独立 owner provisioning、`goal-chat → ai-pm` grant、专属凭据交付/撤销与 AI-PM Candidate Handoff narrow inbound boundary 仍须核验/落实；不得全局放宽通用 business REST。
- D-02：Owner 接受 AI-PM 作为资源侧 grant authority。
- D-03：Owner 接受 Product/Project 统一采用精确 OwnerScope owning Team active human member；AI-PM 对操作仍须独立授权。
- D-04：Owner 接受一 handoff_id + fingerprint + submit operation 对应一个有限期、可撤销 grant，durable acceptance 后消费；精确 TTL/receipt retention 仍 TBD。
- D-05：Goal-chat UI 展示候选包；human-authenticated session 直接向 AI-PM 申请 grant；human credential 不交给 runtime。
- D-06：Owner 接受 grant revoke/expiry、资格丧失、OwnerScope/tenant disablement、workload disablement/revocation、安全暂停阻止新受理；权威信号源和并发线性化仍 TBD。
- C-01：Owner 接受 Product-scoped handoff 在 Product identity 与授权能力未证明前 fail closed。
- SEL-01：Owner 接受 Alpha selection trust boundary；fingerprint 仅证明包完整性，不证明 UI/source semantic correspondence。
- Owner 决策不代表上述能力已经实现，也不解除物理契约和实现前置条件。

### 16.12 V0.2.2 语义验收场景

1. Active、Cancelled 或未完成的 Goal-chat 不可交接；仅用户确认 Completed 后才可进入成果选择。
2. Completed 但用户未选择任何成果时，不产生 handoff。
3. 未选择成果不得静默加入候选包。
4. 授权操作由 human-authenticated session 直接发起；runtime 不持有/转交 human credential。
5. 未认证/错误 Goal-chat workload、错误 tenant、错误 Goal-chat instance 或错误 operation 被拒绝。
6. grant 对 handoff_id、内容指纹或精确 OwnerScope 任一不匹配时拒绝。
7. Product/Project scope 不互相扩展；授权资格/身份无法验证时 fail closed。
8. grant 被撤销、过期、资格丧失或 OwnerScope/workload 停用时拒绝新受理。
9. 授权后替换候选包内容导致指纹冲突；原包和 grant 不被覆盖。
10. 同 handoff_id/同内容重试返回原 receipt，即使 grant 已 Consumed。
11. 同 handoff_id/不同内容拒绝且不覆盖。
12. receipt 只表示 durable handoff acceptance；不表示 CUT 已创建/确认/冻结/分发。
13. 一个 handoff 可产生零/一/多个 CUT drafts；每个 CUT 逐条用户确认。
14. Goal-chat 不持有 CUT authority，不镜像 cognition service consumption state。
15. selection evidence trust boundary 明确呈现：fingerprint 不证明 UI 与源消息的语义对应关系。
16. AI-PM durable acceptance 前失败不得返回成功；未知结果通过相同身份/内容重试恢复。

### 16.13 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.2.0 | 2026-12-21 | DEV-TASK-097 consolidated semantic baseline: workload identity, one-time handoff-bound grant, OwnerScope isolation, selection trust boundary, durable receipt/idempotency, strict CUT authority separation | 仅语义收敛；未启用 | AI design review delegated authority; Owner acceptance pending |
| 0.2.1 | 2026-12-21 | DEV-TASK-098 removes stale Draft 0.1.0 TBD/conflicting wording; aligns receipt, identity, Owner decisions, version and implementation gates with §16 | 语义文字清理；无 wire compatibility claim；未启用 | AI design review delegated authority; Owner acceptance pending |
| 0.2.2 | 2026-12-21 | DEV-TASK-099 records Owner decisions for D-01/D-02/D-03/D-04/D-06/C-01/SEL-01; retains explicit technical and physical-contract gates | 语义已接受（附条件）；未启用、未 implementation-ready | Owner delegated decision authorization |


## 17. Owner 决策落实与剩余门禁（DEV-TASK-099）

1. D-01 有条件接受复用 LMMS 既有 service identity。基础设施已具备 owner bootstrap → token-service service-JWT → 精确 owner→audience grant 路径；Goal-chat 独立 owner provisioning、`goal-chat → ai-pm` grant、专属凭据交付/撤销和 AI-PM Candidate Handoff narrow inbound boundary 仍须核验/落实。不得全局放宽通用 business REST。
2. D-02 接受 AI-PM 作为资源侧 delegation grant authority；human authorization 直接向 AI-PM 发起，Goal-chat runtime 不接触 human credential。
3. D-03 接受 Product/Project 统一使用精确 OwnerScope owning Team active human member 作为 delegator eligibility predicate；AI-PM 对具体操作仍须独立授权。
4. D-04 接受一 grant 绑定一个 handoff_id、package fingerprint 和 submit operation，有限期、可撤销、durable acceptance 后消费；精确 TTL、receipt/idempotency retention 和恢复窗口仍待证据与物理设计。
5. D-06 接受 grant revoke/expiry、delegator eligibility loss、OwnerScope/tenant disablement、workload disablement/revocation、安全暂停作为拒绝新 acceptance 的触发条件；各信号权威来源和并发线性化仍待设计。
6. C-01 接受 Product-scoped handoff 在稳定 Product identity 和可验证 resource-side authorization 未证明前 fail closed。
7. SEL-01 接受 Alpha selection trust boundary；fingerprint 只证明授权包与提交包完整性，不证明 UI 展示与源消息的语义对应关系。Goal-chat UI 应展示完整候选包并明确用户选择，保留 provenance 与双主体审计。
8. 上述 Owner 决策不等于能力已实现、不等于物理契约冻结，也不构成实现授权。物理契约设计仍须明确 transport/schema/canonicalization/digest/error/retry/transaction/audit 细节，并记录未解决的 TTL、撤销线性化和技术证据。

决策证据：result/DEV-TASK-099/Candidate-Intake-Owner决策记录与物理契约就绪性评估-2026-12-21.md。


## 18. LMMS Service Identity 集成核验历史证据（DEV-TASK-100）

本节记录 DEV-TASK-100 对 Infra / AI-PM 源码的核验结果，作为未来可能拆分服务时的技术证据。**本节的独立 Goal-chat workload 接入方案已被 DEV-TASK-101 Owner-confirmed in-process architecture decision supersede，不适用于 Goal-chat 1.0 Alpha。**

### 18.1 历史核验结论

1. LMMS token-service 已实现 service owner bootstrap token → service-JWT 签发流程，并对精确 owner→audience grant 做 fail-closed 检查。
2. 内部 Rust 调用使用 `idevance_common_jwt::ServiceJwtCache` 和 `idevance_common_http::ResilientClient`；`idevance_http_client` 的 client_credentials SDK 是不同机制。
3. AI-PM 有共享 JWKS 验签基础，但通用 inbound principal resolver 对 service token 返回 `IAM_PERM_3003`；DEV-TASK-100 未证明 Candidate Handoff 专用 inbound boundary 已存在。
4. 若未来将 Goal-chat 拆为独立服务，可再评估独立 owner、audience grant 和 AI-PM narrow inbound boundary；不得把历史候选方案当作 Alpha 现行要求。

### 18.2 Alpha 当前身份边界

- Goal-chat 与 AI-PM Core 在同一 AI-PM 系统/部署边界内，Goal-chat 作为独立领域模块通过受控内部应用接口调用 Candidate Intake。
- 不建立 Goal-chat 独立 service owner、bootstrap credential、service-JWT 或 `goal-chat → ai-pm` audience grant。
- 内部调用不得绕过 AI-PM 的领域权威和授权检查。
- 用户授权主体必须来自可信的人类认证上下文；AI-PM 验证精确 OwnerScope 资格。
- 用户明确授权仍绑定 Goal-chat instance、handoff_id、候选包内容指纹及 submit operation，并保留防重放、幂等和审计。
- Service-to-service workload authentication 被移除，不代表用户授权被移除。

### 18.3 Owner decision precedence

DEV-TASK-101 是后续 Owner-confirmed 部署边界决策，优先于 DEV-TASK-096/099/100 中基于独立 workload 假设的 Alpha 接入建议。历史记录不删除、不改写；本协议当前语义以 DEV-TASK-101 为准。


| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.2.3 | 2026-12-21 | DEV-TASK-100 clarified reuse of existing LMMS owner/bootstrap/service-JWT/audience-grant path; distinguished internal common-jwt/common-http from idevance-http-client client_credentials; documented AI-PM inbound service-token rejection and remaining narrow-boundary gate | 语义澄清；未冻结 wire/physical schema；未启用、未 implementation-ready | AI design review under Owner-authorized documentation scope; DEV-TASK-100 |


## 19. Goal-chat Alpha 部署边界决策（DEV-TASK-101）

Owner 于 2026-12-21 明确确认：Goal-chat 1.0 Alpha 是 AI-PM System 内部独立领域模块，不是独立微服务。

- Goal-chat 与 AI-PM Core 同属 AI-PM 系统/部署边界，通过明确的内部应用接口协作。
- Goal-chat 保持自身领域模型、生命周期、Subject、Goal、Workspace 和讨论整理职责。
- AI-PM 保持 Candidate Intake、Handoff Receipt、CUT 和正式 Task 权威。
- 不为 Goal-chat 创建独立 service owner、bootstrap credential、service-JWT 或 audience grant。
- 用户明确选择与授权、可信 human identity、精确 OwnerScope 资格、handoff/content binding、防重放、幂等和审计仍然必须。
- 原 one-time opaque delegation grant 是独立服务模型下的具体实现建议；Alpha 物理契约应选择最简单的等价进程内机制，并说明是否仍有必要持久化 grant。不得因进程内调用省略用户授权或安全属性。
- 未来若出现独立部署的真实需求，可重新评估 DEV-TASK-100 所记录的 LMMS service identity 接入方式。

详见 `docs/设计/HCI-01-Goal-chat内部模块部署边界决策补遗-V0.1.md` 和 DEV-TASK-101。该决定不授权实现。


## 20. Alpha 进程内 Candidate Intake 物理契约候选（DEV-TASK-102）

**本节是 0.2.5 当前有效的 Alpha 交互与安全语义。** 若本协议早期 §§2–8、§16–17 中的 workload identity、service-JWT、opaque grant、HTTP/RPC transport 或独立 runtime 文字与本节冲突，均视为 DEV-TASK-096/099 独立服务假设下的历史候选，不适用于 Alpha。DEV-TASK-101 Owner-confirmed 部署边界与本节优先。历史章节保留以供追溯，不得据此实施旧方案。

### 20.1 最小模块接口

Goal-chat 与 AI-PM Core 同属一个 AI-PM 系统/部署边界。Goal-chat 通过受控内部 application interface 调用 Candidate Intake：

```text
CandidateIntake.submit(
    trusted_human_context,
    SubmitCandidateHandoff
) -> HandoffReceipt
```

这只是逻辑接口，不是已冻结 Rust signature、公共 API 或 HTTP endpoint。

- Goal-chat 管理讨论成果、用户选择和来源事实，并构造候选包。
- AI-PM Candidate Intake 负责可信身份验证、OwnerScope 授权、consent 绑定、fingerprint、receipt、持久化、幂等和审计。
- AI-PM Core 拥有 Handoff Receipt、CUT draft、逐条用户确认、冻结、分发和正式 Task 权威。
- Goal-chat 不直接写 AI-PM 持久化记录，不创建 CUT/Task，不直接 dispatch KB/PC/ProjC。

### 20.2 Trusted human context 与 consent

1. Trusted human context 必须由 AI-PM authentication/application adapter 从当前已认证请求上下文提供；不能由 Goal-chat UI、LLM 或命令 payload 自报 actor、tenant、auth channel 或 role。
2. AI-PM 复用现有可信身份来源与 Default Deny 规则：只允许 interactive human decision context（明确受限的 dev/test `off` 语义依现有规则）；查证 principal 是有效 human。机器凭据即使映射到 human principal，也不能获得交互人类决策权。
3. `AuthedPrincipal` / `HumanActor` 的现有字段可作为来源证据，但普通模块可见的公开字段不应被误认为不可伪造凭证。实现必须通过受控 composition root / adapter 注入可信上下文，不能提供任意模块伪造 actor 的通用构造路径。
4. 用户必须在 Goal-chat 明确选择成果并触发本次 Submit 动作。consent 是该交互请求中的明确行为证据，由 AI-PM 绑定到 actor、Goal-chat instance、tenant、exact OwnerScope、handoff_id、package fingerprint 和固定 submit operation；不接受独立 `authorized=true` 布尔值。
5. 不创建独立 Goal-chat workload principal、bootstrap credential、service-JWT、audience grant 或持久化 opaque delegation grant。进程内授权由 trusted request context + 明确 consent + AI-PM 端独立校验与审计实现。若未来实现证据证明请求内绑定无法成立，须另行设计，不得私自恢复旧 grant 方案。

### 20.3 OwnerScope authorization

- Project scope：AI-PM 在当前 tenant 下验证目标 Project 可见、未删除，并验证 delegating human 对该 Project owning Team 的有效 human membership；如 Owner-only 操作策略适用，按 owning-Team Owner 规则执行。Project Member Owner 责任行不能单独授予 owning-Team authority。
- Product scope：AI-PM 已有稳定 `core.product.id`、`team_id`、`tenant_id` 和 owning-Team active human membership 查询（`product::product_profile`）。必须先通过 trusted human decision gate，再按 exact Product identity 校验其 owning-Team membership；不得以 `product_member.role='owner'` 替代 Team membership，也不得从关联 Project 推导 Product 权限。Product receipt audit 使用 `governance.tenant_audit_log`，不使用 Project audit helper。见 §21。
- OwnerScope kind 与 identity 必须精确匹配；Project 与 Product 不互换；跨 tenant、身份或资格无法验证时拒绝。

### 20.4 Submit command 与 fingerprint

逻辑 command 至少绑定：

- tenant（以 trusted context 为权威）；
- Goal-chat instance identity；
- stable `handoff_id`（Goal-chat 为一次交接动作生成；未知结果重试必须复用）；
- exact OwnerScope；
- 固定 `SubmitCandidateHandoff` operation；
- 用户明确选择的 candidate materials 与 provenance；
- consent action evidence。

AI-PM 是 package fingerprint 的权威计算方。AI-PM 对接收内容确定性规范化后计算 fingerprint；具体算法/序列化库属于实现级绑定，不在本版假定。fingerprint 覆盖所有影响交接语义的内容与绑定。它只证明提交包与重试包一致，不证明 UI 展示完整、来源真实或 LLM 摘要忠实；SEL-01 的 Alpha selection trust boundary 继续适用。

### 20.5 Durable Handoff Receipt 与原子受理

AI-PM 持久化事实必须足以恢复完整候选包，而不只是摘要 receipt。最小逻辑记录包含：

- AI-PM receipt identity；
- tenant、handoff_id、Goal-chat instance、delegating human；
- exact OwnerScope 与 operation；
- 可恢复的 candidate package + provenance；
- server-computed fingerprint；
- accepted timestamp；
- consent/authorization audit evidence。

首次受理由一个数据库事务完成：授权校验、规范化/fingerprint、唯一性仲裁、candidate package 与 receipt 写入、audit 写入。**只有事务 commit 成功后才返回 accepted receipt。** 失败整体回滚。若 audit store 与 receipt store 分离，仍须保持同一事务原子性。

Alpha acceptance 不触发外部 cognition dispatch，因此当前不需要额外 Outbox、事件总线或通用工作流。后续 CUT drafting 是 AI-PM 独立后续流程。

### 20.6 Idempotency 与 replay

建议唯一业务键为 `(tenant_id, handoff_id)`；receipt_id 由 AI-PM 分配。

| 情形 | 规范行为 |
|---|---|
| 首次有效提交 | 原子写入 package + receipt + audit，commit 后返回新 receipt |
| 同 tenant / handoff_id / fingerprint / actor / scope / operation | 返回既有 receipt，不产生第二份 acceptance |
| 同 handoff_id、不同 fingerprint | Conflict；不覆盖原 package 或 consent |
| actor、tenant、scope 或 operation 不匹配 | 拒绝，不泄露既有 receipt 细节 |
| 相同请求并发提交 | 数据库唯一约束作为最终仲裁；仅一个 durable receipt，另一请求核验后返回相同结果 |
| commit 结果未知或响应丢失 | Goal-chat 用原 handoff_id 和原包重试；AI-PM 根据持久化事实返回既有 receipt 或完成首次受理 |
| 新 handoff_id | 新交接动作，必须重新明确 consent |

已 durable accepted 的 receipt 是历史事实，不因后续 membership 变化删除。首次受理时资格必须有效；幂等重放只能返回与原 actor/tenant/scope/operation 完全匹配的既有结果，不能借重试改变主体或目标。

### 20.7 Audit 与结果语义

审计至少记录 actor/tenant、Goal-chat instance、handoff_id、exact OwnerScope、operation、用户选择/provenance、server fingerprint、accept/replay outcome 与 receipt identity。审计不得信任 Goal-chat 自报的 actor 或授权结论。

Receipt 只表示 AI-PM 已 durable accept candidate package；不表示 CUT draft 已创建、CUT 已获用户确认、冻结、分发或 Task 已创建。

### 20.8 错误与恢复

未认证、非 human、非 interactive、inactive principal、OwnerScope 不匹配、资格无法验证或跨 tenant 均 fail closed。Project 与 Product 均要求 owning-Team active human membership；Product 规则见 §20.3 / §21。相同 handoff_id 不同内容或绑定冲突时拒绝且不覆盖。事务失败不得返回成功；结果未知通过相同 handoff_id/内容重试恢复。

精确错误码、response envelope、列类型/索引、retention、canonical serialization、fingerprint algorithm、retry backoff 和 isolation level 留待 implementation design 基于当时源码确定，不在此猜测。

### 20.9 设计状态与授权

本节是 DEV-TASK-102 的设计候选，已在同一设计控制会话内完成一致性审查，结论 **AI-approved with conditions / PASS WITH CONDITIONS**；不是独立 reviewer review，也不是 wire/schema freeze 或 implementation-ready。条件包括 selection UI/source semantic trust boundary、实现级 schema/fingerprint/retention/error/transaction 绑定仍需源码依据；Project/Product 审计管线不同，均须在实现中证明与 receipt/package 的事务原子性。它不授权代码、API/DTO、数据库/schema/migration、测试、PR、merge、release 或 deployment。实现必须另有明确授权。

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.2.5 | 2026-12-21 | DEV-TASK-102: replaces Alpha service-workload/opaque-grant assumptions with a minimal in-process application interface; defines trusted human context, explicit consent, OwnerScope checks, durable atomic receipt, fingerprint, idempotency and audit | 语义/物理边界候选；不冻结 wire/schema；未启用、未 implementation-ready | Owner-authorized design/documentation work; DEV-TASK-101 and DEV-TASK-102 |
| 0.2.6 | 2026-12-21 | DEV-TASK-103 source audit: verifies existing human decision gate, Project and Product owning-Team active-human authorization, pm-application module patterns, transaction/idempotency and distinct Project/Product audit pipelines; removes unsupported Product-authorization blocker | Source-audited application contract; no wire/schema freeze; not activated or implementation-ready | DEV-TASK-103; read-only AI-PM master source evidence in `result/DEV-TASK-103/` |


## 21. 实现前置条件源码核验（DEV-TASK-103）

本节记录 2026-12-21 对 AI-PM `master` 的只读源码核验。它补充并在 Product 授权能力问题上更新 DEV-TASK-102 的条件；不改变 Goal-chat 内部模块部署边界，不授权实现。

### 21.1 可信人类调用上下文

- `AuthedPrincipal` 和 `HumanActor` 均不是独立的“交互人类授权凭证”：二者不包含 principal kind；个人 CPK 也能产生相同主体类型，但其 `auth_mode=client_credential`。
- 复用 `apps/pm-api/src/support.rs::require_human_decision_context`：只允许 `interactive` / `off`，并查 `core.principal.kind='human'`；inactive principal 由既有 `require_active` gate 拦截；off 只允许显式 dev/test 环境。
- 认证适配层通过该 gate 后，才可显式构造/传递受控 actor/context。普通请求 DTO、UI 或 LLM 不得自报 principal、tenant、auth_mode、kind 或授权结果。
- Candidate Intake application service 仍需独立校验精确 OwnerScope；human gate 不替代资源授权。

### 21.2 Project / Product OwnerScope

两类资源均已有权威 identity 与 owning-Team active human membership 规则：

| Scope | 权威身份与关系 | 资格检查 |
|---|---|---|
| Project | `core.project.id`, `team_id`, `tenant_id`, status | 同租户、未删除；`core.team_member` + `core.principal.kind='human'` + `is_active` |
| Product | `core.product.id`, `team_id`, `tenant_id`, status | exact Product；`CallerScope::TrustedHuman`；owning-Team active human membership |

Product 读取的源码样板是 `pm-application::product::product_profile`。Project Member / Product Member Owner 角色是责任记录，不是 owning-Team authorization source。机器/委托通道 `ExplicitGrant` 不得获得 Team-wide Project/Product 可见性。

因此，DEV-TASK-102 原先“Product identity / authorization 未证明”的条件已由 DEV-TASK-103 源码证据解除。Product scope 不再因为缺少独立 Product Member ACL 而 fail closed；它仍须经过统一 human gate 和 exact owning-Team membership check。

### 21.3 Application module 与 audit

- 推荐实现位置：`pm-application::candidate_intake`，沿用现有领域模块组织；不新增 crate，不引入通用 repository abstraction。
- Project receipt audit 走 `governance.audit_log` / `pm_write::append_audit`。
- Product receipt audit 走 `governance.tenant_audit_log` / Product module audit helper。
- 不得为 Product 伪造 Project anchor，也不得把 Project audit helper 用于 Product。
- Candidate package + receipt + scope-appropriate audit 必须在同一数据库事务中提交。现有 `interaction::report_interaction` 可参考其 transaction/idempotency/replay-audit pattern。
- 未发现既有 Candidate Intake package/receipt 实现；持久化和幂等仍是新能力。Acceptance 本身不需要 Outbox。

### 21.4 推荐最小调用形态（逻辑示意）

```text
authenticated AI-PM request
  → require_human_decision_context
  → controlled Goal-chat / AI-PM composition adapter
  → pm-application::candidate_intake
      → exact Project/Product + active human owning-Team membership check
      → canonical package fingerprint
      → package + receipt + scope-appropriate audit in one transaction
      → idempotent receipt result
```

这是职责顺序示意，不是冻结 Rust API 或 schema。Goal-chat 继续是 AI-PM 内部领域模块；无 public endpoint、service-JWT、grant store、new crate 或 generic workflow。

### 21.5 尚存实现门槛

1. trusted actor/context 的构造路径必须由受控认证适配层掌握，不能依赖可由任意模块或 payload 伪造的公开字段。
2. Project / Product 两条 audit pipeline 均须证明与 package/receipt 的事务原子性。
3. receipt schema、唯一索引、fingerprint canonicalization、retention、错误 envelope、并发/事务测试仍需实现级设计。
4. SEL-01 trust boundary 不变：fingerprint 不证明 UI selection 与来源语义忠实。
5. 本节不是实现授权；代码、测试、API/DTO、schema/migration、PR/merge/release/deployment 仍需单独授权。

源码文件 blob SHA 与详细发现见 `result/DEV-TASK-103/Candidate-Intake实现前置条件源码核验-2026-12-21.md`。


## 22. 最小持久化模型（DEV-TASK-104，Draft 0.2.7）

### 22.1 单一受理聚合

Alpha 采用一个由 AI-PM 拥有的 **Candidate Handoff Receipt aggregate**。该聚合同时包含受理回执元数据和本次被接受的不可变候选材料包快照。候选包与回执不能独立受理、独立演进或独立删除，因此 Alpha 不建立两个独立管理的 CandidatePackage / HandoffReceipt 聚合。

物理实现优先使用一个持久化记录承载完整 payload；若 payload 大小或数据库约束要求拆分存储，拆分部分仍属于同一聚合、同一事务，不得形成独立生命周期。此处不冻结表名、列类型或 JSON 结构。

### 22.2 最小语义字段

- `receipt_id`: AI-PM 分配的稳定回执身份。
- `tenant_id`: 租户隔离及幂等键命名空间。
- `handoff_id`: Goal-chat 生成并在重试中复用的逻辑交接身份。
- `source_goal_chat_id`: 来源 Goal-chat 实例。
- `owner_scope_kind` / `owner_scope_id`: 精确且互斥的 Project 或 Product 范围。
- `actor_principal_id`: 经认证适配器和 human decision gate 得出的 delegating human。
- `submit_operation`: 本次受理操作身份。
- `contract_version`: 候选包解释版本。
- `content_fingerprint`: 规范化候选包的内容指纹。
- `package_payload`: 被接受的不可变候选包快照，含选择成果、候选材料、provenance 与 selection evidence reference。
- `accepted_at`: AI-PM 持久化受理时间。

这些是语义字段，不是冻结 DTO 或物理 schema。Receipt 成功提交即表示受理；不额外维护与 CUT 生命周期无关的重复状态。

### 22.3 唯一性与幂等

数据库必须以 **(`tenant_id`, `handoff_id`)** 建立唯一性约束，作为并发竞争的最终保护。幂等比较同时绑定 source Goal-chat、actor、精确 OwnerScope、submit operation、contract version 和 content fingerprint。

- 完全相同的绑定与指纹：返回原 receipt，不新建、不更新时间、不重复受理。
- 同一租户同一 handoff_id 但任何绑定或指纹不同：返回 conflict；禁止覆盖或重新绑定。
- 并发首次提交必须依赖数据库唯一约束裁决；失败方读取胜者记录并执行相同绑定比较，不能仅靠应用层先查后写。
- commit 结果对调用方未知时，使用相同请求重试以解析原 receipt；不得猜测成功。
- 其他租户可有相同 handoff_id，但不得跨租户读取或复用 receipt。

### 22.4 原子受理与审计

一个事务必须包含受理记录/候选包快照和相应 scope 的审计记录，并在同一业务一致性边界内验证 tenant、精确 OwnerScope 与 TrustedHuman owning-Team eligibility。只有 commit 成功后才返回 receipt；任一写入或审计失败均整体回滚。

- Project：使用现有 `governance.audit_log` / `pm_write::append_audit` 路径。
- Product：使用现有 `governance.tenant_audit_log` / Product module audit helper。
- 两条审计路径不可混用；不得为 Product 构造虚假的 Project anchor。
- 审计记录引用 receipt/handoff、actor、tenant、scope 和 fingerprint 等必要信息，不复制整个候选包。

### 22.5 保留与未冻结事项

Receipt 至少应保留至支持的幂等恢复窗口结束，并满足适用审计保留要求。精确保留期限、payload 归档/删除、最大包大小、规范序列化、摘要算法、数据库隔离/锁策略和错误封装仍需实现级证据与决策。

Fingerprint 只证明包完整性与重试一致性，不证明 UI 展示与源消息语义对应（SEL-01）。Receipt 已存在时，重试读取仍不得绕过当前读取授权或泄露包内容。

本节不授权代码、DTO、schema、migration、测试或运行时实现。DEV-TASK-104 完成仅代表设计候选形成；实现需独立授权。


## 23. 阶段 1 实现级绑定记录（2026-12-31，Goal-chat → AI-PM 受理链路）

本节记录 `Idevance/ai-pm` 中已实现的 Phase-1 服务端受理链路（Candidate Intake
持久化受理、Receipt、幂等、审计与可信人授权校验）。**协议仍是 Draft；未激活；
未经 Owner 验收；本节不宣称协议 enabled，不宣称 CUT/Task 能力。** 实现依据为
Owner 侧会话内直接下达的实现任务指令（未分配任务编号，本节不伪造 DEV-TASK ID）。

### 23.1 持久化聚合（对应 §20.5 / §22）

- Migration：`ai-pm/migrations/0091_candidate_intake_receipt.sql`（与本次实现
  一同提交于 `Idevance/ai-pm` `master` `3cf5fa1cd93075dd54cb1d077641b5fbfb0bbabe`）。
- 表：`candidate_intake.handoff_receipt`（新 schema `candidate_intake`，表示
  AI-PM Candidate Intake 权威；与 Goal-chat 领域 schema `goal_chat` 分离）。
- 字段（§22.2 语义 → 物理列）：`id`(uuid PK, AI-PM 分配 receipt_id)、
  `tenant_id`(uuid FK core.tenant)、`handoff_id`(uuid)、
  `source_goal_chat_id`(uuid, 复合 FK → goal_chat.goal_chat)、
  `owner_project_id`/`owner_product_id`(XOR CHECK + 复合 FK → core.project /
  core.product 同租户锚)、`actor_principal_id`(uuid FK core.principal)、
  `submit_operation`(text, CHECK 固定 `'submit_candidate_handoff'`)、
  `contract_version`(text)、`content_fingerprint`(bytea, CHECK 32B)、
  `package_payload`(jsonb, CHECK object)、`accepted_at`(timestamptz DEFAULT now())。
- 唯一性仲裁（§22.3）：`UNIQUE (tenant_id, handoff_id)` +
  `UNIQUE (tenant_id, id)`（供 goal_chat.handoff 复合 FK 引用）。不同租户可复用
  同一 `handoff_id`；租户复合 FK + 应用层 tenant 过滤实现隔离。
- Retention（§22.5）：Alpha 不设自动删除/归档；精确保留期限仍待 Owner 裁决。

### 23.2 Fingerprint 实现（对应 §20.4）

- 服务端权威指纹 `content_fingerprint` = SHA-256(RFC 8785 JCS canonical
  envelope)，库 `serde_json_canonicalizer`（与现有 goal_chat fingerprint 惯例
  一致）。envelope 覆盖全部语义绑定：contract 标识
  `ai-pm-candidate-intake-submit-v1`、`submit_operation`、`tenant_id`、
  `handoff_id`、`source_goal_chat_id`、`owner_scope_kind/id`、
  `actor_principal_id`、`contract_version`、完整 `package_payload`。
- 与 sender 指纹的映射：`goal_chat.handoff.fingerprint`（sender）=
  SHA-256(JCS(package_snapshot))，仅证明 sender 快照完整性；受理前服务端复算
  比对，不一致 → Conflict（快照防篡改校验）。`content_fingerprint`（server）
  是幂等比较与受理凭据的权威指纹。SEL-01 边界不变。
- payload 上限（实现级绑定）：序列化字节 ≤ 4 MiB（`MAX_PACKAGE_BYTES`），超限
  Validation 拒绝，不受理。

### 23.3 快照映射与校验（goal-chat-handoff-v1 → 逻辑包字段）

- `contract` ≙ `contract_version`（必须 `goal-chat-handoff-v1`）；
- `goal_chat_id` ≙ `source_goal_chat_id`（与行绑定一致）；
- `owner_scope_kind` ≙ OwnerScope kind（与行 XOR 绑定一致）；
- `selected_outputs` / `selected_goals` ≙ selected outcomes + candidate
  materials + provenance（含 source_message_ids 与 discussion 引用；AI-PM 原样
  保留，不重解释 Goal-chat 语义）；
- selection evidence ≙ sender handoff 记录本身（不可变快照 + actor 绑定）。

### 23.4 授权与受理事务（对应 §20.2/§20.3/§21）

- 可信上下文：`pm_application::candidate_intake::TrustedHumanContext`，仅由
  pm-api 适配层从 `AuthedPrincipal` 构造（与 `AuditActor` 同一信任模型）；
  handler 先行 `require_human_decision_context`（interactive/off + 查库
  `kind='human'`）。
- 服务内独立 fail-closed 顺序：① 交互通道（auth_mode）→ ② 精确 OwnerScope
  （Project：同租户未删除 + owning-Team active human membership；Product：
  exact identity + `status='normal'` + owning-Team active human membership，
  不依赖 `product_member` 角色）→ ③ actor 绑定（handoff.actor == ctx，非成员
  已在 ② 以 404 拦截，不泄露存在性）→ ④ principal human/active 查库复验 →
  ⑤ 幂等仲裁/插入（同事务）。
- 受理 + scope 审计在同一数据库事务原子提交；commit 成功才返回 receipt
  （§20.5）。授权并发/TOCTOU fencing 沿用 Owner 已确认的排除决策
  （0076 记载 S0 V0.3 §8）：授权校验在受理事务内快照读完成，不加显式行锁；
  replay 重新执行当前授权（AUTH-08）。
- 审计路径（§22.4）：Project → `governance.audit_log`
  （`pm_write::append_audit_with_after`）；Product → `governance.tenant_audit_log`
  （`product::audit` helper 提升为 `pub(crate)` 复用；target 指 receipt，
  product/scope 细节在 after_data）。action：`goal_chat_candidate_intake_accepted`
  / `goal_chat_candidate_intake_replayed`；不复制候选包。

### 23.5 Goal-chat 提交接线与恢复（对应 §20.6 / HCI G-6 §6.5）

- REST `POST /v1/pm/goal-chats/{id}/handoffs/{hid}/mark-submitted` 升级为
  Candidate Intake 触发（受控 in-process adapter；无独立服务/public endpoint/
  service-JWT/grant store）。
- 两阶段：阶段 A = intake 事务（receipt + audit 原子）；阶段 B =
  `goal_chat::lifecycle::record_handoff_receipt` 单独事务把 handoff 落
  `accepted` + `receipt_id`。阶段 B 未完成（中间态）由同 `handoff_id` 重试经
  幂等 replay 恢复，唯一约束保证至多一份 receipt。阶段 A 失败 → 整体回滚，
  handoff 保持可重试态，不返回虚假成功。
- `goal_chat.handoff` 状态机（migration 0091）：新增 `receipt_id` 列，状态约束
  由 0076 的 `prepared/submitted` 替换为 `prepared`（无 receipt）与 `accepted`
  （`submitted_at` 与 `receipt_id` 均非空）两态；不保留旧 `submitted` 兼容态。
  本仓库无存量业务数据，按 `ai-pm/AGENTS.md` 第 1 条直接采用新契约。
- 幂等比较（§22.3）：actor、content_fingerprint、source_goal_chat_id、
  owner_scope kind/id、contract_version 全部一致才返回原 receipt；任一不同 →
  Conflict。并发首次提交依赖唯一约束，败者读取胜者并做同样绑定比较。
- Goal-chat API 响应兼容：`{handoff, receipt}`（新增 `receipt` 对象与
  `handoff.receipt_id` 字段；前端 mock 驱动的既有测试不受影响，i18n 新增
  `goalchat.handoffState.accepted` 词条）。

### 23.6 实现证据（已执行）

- 仓库/基线：`Idevance/ai-pm` `master` @ `3cf5fa1cd93075dd54cb1d077641b5fbfb0bbabe`
  （本次 9 个文件提交 `3cf5fa1cd`；前序会话遗留的 5 个测试文件未触碰、未提交）。
- `cargo check --workspace`：通过。`cargo clippy -p pm-application -p pm-api`：
  candidate_intake 相关告警清零。
- `cargo test -p pm-application --test candidate_intake`：13/13 通过
  （首次受理/重放/绑定冲突/并发唯一约束仲裁/跨租户隔离/非 interactive/非
  human/inactive/成员撤销 fail-closed/Project Member Owner 责任行不授权/
  Product owning-Team 规则与 tenant 审计/快照防篡改零写入/两阶段中间态恢复/
  actor 不匹配不泄露）。测试库：本地 dev Postgres
  （`aipm-dev-postgres`），`sqlx::test(migrations = "../../migrations")`，
  migration 0091 已随测试实际应用。
- `cargo test -p pm-api --test pm_goal_chat_s45`：5/5 通过（端到端：创建 →
  complete → handoff → mark-submitted → accepted + receipt 幂等重放）。
- Goal-chat 相关回归：`pm-application` 6 个 goal_chat 测试文件 64/64 通过；
  `pm-api` `pm_goal_chat`/`pm_goal_chat_domain_context`/
  `pm_goal_chat_member_team_ops`/`pm_goal_chat_s3` 共 14/14 通过。

### 23.7 尚余事项

1. Receipt/幂等恢复窗口的精确保留期限、payload 归档策略：仍待 Owner 裁决
  （§22.5）。
2. 机器可读 schema（provider-owned JSON Schema）与 CUT/Task/Cognition 后续
  阶段：不在 Phase-1（§20.7）。

## 24. 阶段 2 实现级绑定记录（2026-12-31，Handoff Receipt → CUT 草案与确认入口）

本节记录 `Idevance/ai-pm` 中已实现的 Phase-2 最小闭环：已受理的 handoff receipt
可读取并生成 0..n 条既有 `cognition.cut` draft，用户在现有 CUT 流程中逐条确认。
**协议仍是 Draft；未激活；未经 Owner 验收；不宣称 Task/WorkPackage/Run 创建，
不自动确认、冻结或分发 CUT。** 实现依据为 Owner 侧会话内直接下达的实现任务指令
（未分配任务编号，本节不伪造 DEV-TASK ID）。

### 24.1 存储与来源绑定

- Migration：`ai-pm/migrations/0092_candidate_intake_cut_draft_batch.sql`
  （与本次实现一同提交于 `Idevance/ai-pm` `master`
  `a39ab848c6eadb15fd93da8187ab1ca29a6bfbac`）。
- 聚合表：`candidate_intake.cut_draft_batch`，以
  `UNIQUE (tenant_id, receipt_id)` 实现同一 receipt 的生成批次幂等与并发仲裁；
  `candidate_intake.cut_draft_link` 关联批次与既有 `cognition.cut`（按
  `ordinal` 排序）。
- 生成结果写入既有 `cognition.cut`，状态固定为 `draft`；不放宽
  `cognition.cut` 既有确认/冻结守卫，不新增第二套 CUT 系统。
- 实现级来源枚举：`source_kind = 'candidate_intake_handoff'`；
  `source_ref` 含 `receipt_id`、`handoff_id`、`goal_chat_id`、
  `owner_scope_kind`、`owner_scope_id`、`batch_id`、`ordinal`、
  `contract_version`、`content_fingerprint`。该枚举与字段是本实现绑定，
  `IVP-AI-PM-COGNITION-CUT-001`（Proposed）尚未冻结对应 wire/schema，
  不宣称已获 CUT 协议 Owner 接受。

### 24.2 服务端 API 与行为（实现级）

- `GET /v1/pm/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/cut-drafts`
  读取已受理 receipt 的草案生成状态与 CUT 列表。
- `POST /v1/pm/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/cut-drafts`
  触发从该 receipt 的不可变 `package_payload` 生成 CUT 草案。
- 响应形状（实现级，尚未冻结）：
  `{receipt, generation: {state: "not_generated" | "generated", generated_at}, items: [CutRecord]}`。
- 授权：沿用阶段 1 的 Goal-chat 可见性校验与 Candidate Intake 精确 OwnerScope
  规则；Project/Product 均要求 owning-Team active human membership；不可见、
  跨租户或非成员返回 404，非 human 或非交互通道返回 403。
- 错误语义：已受理但绑定不一致 → `409 candidate_intake_receipt_binding_mismatch`；
  未受理（`prepared` 或中间态）→ `409 candidate_intake_receipt_not_accepted`；
  模型未配置 → 503；上游生成失败 → 502。模型/生成失败不写库、不回滚已
  `accepted` 的 receipt，可重试。
- 受理与生成解耦：`mark-submitted` / Candidate Intake 的既有受理事务不变；
  生成批次由独立请求触发。0 条草案是合法结果（批次 `generated`，`items: []`）；
  重复/并发 POST 由唯一约束仲裁并返回既有结果，不重复调用模型、不产生重复 CUT；
  重复请求不再重复落审计。
- 确认路径：生成只产生 `draft`，绝不自动确认/冻结/分发；用户逐条确认仍走既有
  `POST /v1/pm/cuts/{cut_id}/confirm` 的冻结与三服务分发流程。
- 审计：仅首次成功生成批次写一条
  `goal_chat_candidate_intake_cut_drafts_generated`；Project →
  `governance.audit_log`，Product → `governance.tenant_audit_log`。

### 24.3 前端入口（实现级）

- Goal-chat V0.4 生命周期面板在 `accepted` handoff 记录增加「查看 / 生成 CUT
  草案」入口，展示生成中、失败重试、0 条空状态与草案卡片，并提供逐条确认/放弃；
  Product scope 提供前往产品资源页 CUT 列表的链接。
- 产品资源页 `ResourceCutComposer` 将 `source_kind = candidate_intake_handoff`
  且属于当前 Product 的 CUT 纳入现有列表/确认 UI，不新建独立 CUT 管理页。
- 文案明确：已受理 ≠ CUT 已创建 ≠ CUT 已确认 ≠ 已分派；草案须由用户逐条确认。

### 24.4 实现证据（已执行）

- 后端基线：`Idevance/ai-pm` `master` @
  `a39ab848c6eadb15fd93da8187ab1ca29a6bfbac`；migration 0092。
- 实测：`pm-application --test handoff_cut_draft` 9/9；`pm-api --test
  candidate_intake_cut_drafts` 5/5；`candidate_intake` 13/13；`pm-api --test
  cut_api --test pm_goal_chat_s45` 4+5；`pm-api --lib cut_generation` 3/3。
- 前端基线：`Idevance/ai-pm-frontend` `main` @ `7fcfec9`（含并发 shadcn Button
  提交 `d75f98a`）；相关 vitest 85/85（GoalChatV04LifecyclePanel 7、
  ResourceCutComposer 4、GoalChatV04WorkbenchView 74）；typecheck/eslint/
  package boundaries/i18n 检查通过。

### 24.5 尚余事项

1. HTTP 协议 `IVP-AI-PM-HTTP-001` 目前未登记 `/v1/pm/cuts*` 路线；
   阶段 2 新路由暂按本协议实现级绑定记录，HTTP 路由表统一登记待补。
2. `IVP-AI-PM-COGNITION-CUT-001` 仍是 Proposed；`source_kind` 枚举与
   `source_ref` 字段待 CUT 协议正式冻结时统一收敛。
3. Task/WorkPackage/Run 创建与执行分派不在本次范围，尚未实现。

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.2.8 | 2026-12-31 | Phase-1 server-side intake implemented and recorded: `candidate_intake.handoff_receipt` aggregate (0091), server-authoritative JCS+SHA-256 fingerprint with sender-snapshot verification, Goal-chat mark-submitted wiring with two-phase accepted-state recovery, Project/Product owning-Team authorization with scope-specific atomic audit; idempotency/conflict/concurrency per §22.3 | 语义不变；物理绑定落定为实现证据；`goal_chat.handoff` 直接采用 prepared/accepted 两态，不做旧 submitted 兼容；未激活、未 Owner 验收 | Implementation session under direct Owner instruction (no task ID assigned); evidence: §23.6 test run on `ai-pm` commit `3cf5fa1cd` |
| 0.2.9 | 2026-12-31 | Phase-2 minimal loop implemented and recorded: accepted receipt → 0..n `cognition.cut` drafts via `/v1/pm/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/cut-drafts` (0092 batch/link), `source_kind = candidate_intake_handoff`, idempotent generation decoupled from intake, frontend Goal-chat entry and product resource CUT list integration; confirm/freeze/dispatch reuse existing CUT flow | 语义不变；阶段 2 路由/响应/来源枚举记录为未冻结实现级绑定；不改动阶段 1 receipt 语义；未自动确认/分发；未创建 Task/WorkPackage/Run；未激活、未 Owner 验收 | Implementation session under direct Owner instruction (no task ID assigned); evidence: §24.4 test run on `ai-pm` commit `a39ab848c` and `ai-pm-frontend` commit `7fcfec9` |
