# DEV-TASK-094 — AI-PM Candidate Intake 现状调查与最小绑定设计

- 日期：2026-12-20
- Task：DEV-TASK-094
- 结论：**现有 AI-PM 能力不能直接复用为 Goal-chat Candidate Intake；需要独立的最小交接边界。**
- 设计处置：已登记 `IVP-AI-PM-CANDIDATE-INTAKE-001` Draft 0.1.0；**不是已批准/已启用协议，不代表实现可用**。
- 执行范围：只读源代码/文档调查、分析、协议草案和治理文档更新；未修改任何实现仓库源代码或测试。

## 1. 执行摘要

已在 AI-PM 当前 main 精确提交 `82529535f1356e0e9e5e7954f738a1336a89ca5c` 上检查现有 Conversation/Discovery 交接路径、API 路由、CUT 相关代码搜索结果和中央协议目录。

主要结论：

1. AI-PM 现有 `/conversations` + `handoff/undo` 路径是旧 AI-PM Conversation → DiscoverySession 的需求澄清升级机制。它不接收 Goal-chat 的用户选定成果包，不持久化 Candidate Handoff，不返回 Candidate Intake receipt，也不创建正式 CUT。**不能复用为新 Goal-chat 的领域模型或接口。**
2. 当前检索未发现独立的 AI-PM Candidate Intake / CUT creation endpoint 或 application service。对 `cognition_update`、`cut_id`、`create_cut` 的代码检索无命中；这属于有边界的源码检索证据，不把搜索无命中扩大成对所有运行环境的绝对断言。
3. 现有 repository-intake / KB analysis / cognition-signal / PC proposal 链路是另一种工作流。中央 2026-12-16 架构迁移评审明确说明：该路径不是 CUT，不能用作用户确认 CUT 的路由契约；CUT 必须由 AI-PM 分发至 KB、PC、ProjC，三方独立决定。
4. 因此不应将旧 Conversation handoff 或 repository-intake 包装成 Candidate Intake。最小正确方向是建立单独的 Goal-chat → AI-PM Candidate Handoff 边界；AI-PM 负责持久化受理与正式 CUT 创建，Cognition 仍定义 CUT DTO，CUT Protocol V1 仍负责后续消费。
5. 由于 Product 身份/授权和 Goal-chat runtime 服务身份尚未钉定，本草案不猜 HTTP 路由、token、JSON schema 或部署方式。协议已登记 Draft，保持不可实施状态。

## 2. 精确基线与证据

### 2.1 AI-PM 源代码基线

- Repository：`Idevance/ai-pm`
- Branch：`main`
- HEAD：`82529535f1356e0e9e5e7954f738a1336a89ca5c`
- Commit：2026-12-20 00:35:14Z，merge PR #80（`chore: switch file SDK to idevance`）

| 文件 | Blob SHA | 核验内容 |
|---|---|---|
| `AGENTS.md` | `3c69312882184bf7771854a6887b98eba5ac288b` | §8 要求认知更新统一通过 CUT；AI-PM 不做领域分流；§ Cross-repository protocol registry 要求跨程序通信登记稳定 Protocol ID、不可臆造 auth/retry/schema |
| `apps/pm-api/src/ai_conversations.rs` | `9c0817dd579f2f81860b623c2b355b05b1dc1c99` | 路由只有 conversations、messages、handoff/undo、message interaction；消息体为 content/content_type/mode/discovery_session_id |
| `crates/pm-application/src/conversation_router.rs` | `5270bb4417c5354e34901ebee7de8a9df2769dc4` | `send_message` 只在 chat 与 interview/DiscoverySession 之间判定落点；升级路径创建/续接 DiscoverySession、写交接摘要和 UI 边界消息、建立 conversation 链接 |
| `apps/pm-api/src/routes.rs` | `99cbf06cde11b4eb772091bd502597ce42ac6e84` | 当前 API router 合并旧 Conversation 与 Discovery 等路由；未发现 Candidate Intake route |
| `docs/product/ai-pm-dk-a-acceptance-record-v1.md` | `d441f1c6e2a005d98e6c501e60a7258dd9610b00` | DK-A 验收确认既有 handoff 的目标是 Conversation → DiscoverySession，且不实现 CUT |

### 2.2 关键源码事实

- `ai_conversations.rs:114-129` 注册：
  - `POST/GET /v1/pm/projects/{project_id}/conversations`
  - `POST/GET /v1/pm/projects/{project_id}/conversations/{conversation_id}/messages`
  - `POST /v1/pm/projects/{project_id}/conversations/{conversation_id}/handoff/undo`
  - `POST .../messages/{message_id}/interaction`
- `ai_conversations.rs:134-188` 的创建/发送 handler 以已认证主体和 Project 可见性为前置；消息发送进入 `send_message`。
- `conversation_router.rs:402-540` 的 `send_message` 判定 `Plan::Chat` / `Plan::Continue` / `Plan::Upgrade`，写入 chat message 或 discovery message。
- `conversation_router.rs:682-782` 的升级过程创建或续接 DiscoverySession、写一条摘要、写 system 边界消息并设置 `ai.conversation.discovery_session_id`。这些是旧 Conversation/Discovery 对象，不是 Candidate Handoff / CUT。
- `AGENTS.md` 规定 AI-PM 的正式认知更新必须走 CUT；每条 CUT 用户逐条确认；已确认 CUT 默认同时分发 KB、PC、ProjC，AI-PM 不预分类。

### 2.3 旧 repository-intake 不可替代 CUT

中央文档 `docs/治理/评审/AI-PM-KB-PC-PROJC-架构-迁移-评审-2026-12-16.md`（blob `7817b5b6c7cf3e77605f423f7beec4ad4777d6bb`）§4.8 明确：
- 旧路径是 repository-ingestion：KB 发 cognition signal、Platform 路由、PC 评估 candidate；
- 该路径不是 CUT，不能作为 user-confirmed CUT 的路由契约；
- repository-intake / KB analysis / cognition-signal 可以作为独立工作流存在，但不能替代 CUT 的三服务 fan-out；
- CUT 保持 Proposed，wire-level bindings TBD。

因此，旧 repository intake、PC proposal 和新 Goal-chat Candidate Handoff 必须保持概念分离。

## 3. 与 HCI-01 / CUT 基线的映射

| HCI-01 Candidate Intake 要求 | 当前 AI-PM 证据 | 结论 |
|---|---|---|
| Goal-chat Completed + 用户选定成果 | 旧 Conversation API 无 Goal-chat lifecycle / selection evidence | 缺失 |
| Handoff Identity 与相同内容幂等 | 旧 Conversation handoff 没有 Candidate Handoff identity | 缺失 |
| Candidate Materials + Provenance | 旧 handoff 只生成需求澄清摘要并链接 DiscoverySession | 不匹配 |
| AI-PM durable receipt | 旧 handoff 响应是 Conversation/Discovery 落点，不是 Candidate Intake receipt | 缺失 |
| 受理与 CUT creation/confirmation 分离 | 旧路径不包含 CUT；新协议语义尚未实现 | 未实现 |
| AI-PM 创建正式 CUT 并返回零到多个 CUT refs | 当前源码检索未发现可核验的 CUT creation entry | 未证明存在 |
| 超时后相同 identity/content 恢复 | 旧 handoff undo/continuation 不是 Handoff idempotency contract | 缺失 |
| 调用方身份和授权 | 旧 Conversation 走 AuthedPrincipal + project visibility；不能证明适用于 Goal-chat service identity/Product OwnerScope | 未决，不可复用推断 |

## 4. 最小设计处置

已新增并登记：

- `protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md`
- Protocol ID：`IVP-AI-PM-CANDIDATE-INTAKE-001`
- Version：`0.1.0`
- Status：**Draft — semantic candidate; transport / identity / schema TBD**
- Provider：AI-PM
- Consumer：Goal-chat runtime（仓库/部署尚未确定）

最小交互只定义一个操作：`Submit Candidate Handoff`。

语义约束：
1. Goal-chat 在首次提交前生成并持久化稳定 `handoff_id`。
2. 请求包含既有 Candidate Intake Contract 定义的选定成果、候选材料、来源、选择证据和 owner context；不另建第二套 CUT DTO。
3. AI-PM 验证身份/授权与来源，持久化后才返回 `receipt_id`。
4. 相同 `handoff_id` + 相同内容重试返回原 receipt；相同 ID + 不同内容拒绝，不覆盖。
5. AI-PM 可创建零条、一条或多条 CUT 草案；CUT ID 只由 AI-PM 分配。
6. Receipt 不代表 CUT 已创建、已确认、已冻结或已分发；Goal-chat 不镜像 CUT 状态。
7. 超时/丢失回执时，调用方以相同 ID 和完全相同内容重试；不确定结果不得伪造成功。

不新增查询端点作为 Alpha 前置要求；先用相同身份/内容重试恢复。只有未来 UX/运维证据证明必要时才增设查询操作。

## 5. 未决条件（阻塞实现）

- **OQ-01 / C-01：** Goal-chat runtime 的服务身份、凭据签发/轮换和用户委托语义未确定。
- **OQ-02 / C-01：** Product OwnerScope 的稳定身份和可验证授权接口未证明可用；Product-scoped 路径必须 fail closed。
- **OQ-03：** 传输方式及进程/部署边界未确定。
- **OQ-04：** 具体 JSON Schema / OpenAPI、错误码、规范序列化、payload size、超时和 retry/backoff 未确定。
- **OQ-05：** receipt 与幂等记录的保留期限、恢复窗口未确定。
- **OQ-06：** CUT 草案创建同步/异步策略未确定；不得改变“受理 ≠ CUT 确认”。
- **OQ-07：** 是否需要单独查询回执端点未确定；Alpha 暂以幂等重试为最小方案。

以上未知项均不妨碍建立 Draft 语义记录，但阻止协议批准、实现和端到端可用性声明。

## 6. 一致性审查

检查结果：**PASS WITH CONDITIONS（同一设计控制会话内审查；非独立评审）**。

- Candidate Intake Contract V0.1 与新 Protocol Draft 的职责一致：前者是领域交接语义，后者是跨程序协议候选。
- CUT Protocol V1 的 AI-PM CUT authority、用户逐条确认、三服务独立消费边界未改变。
- 旧 Conversation / Discovery handoff 未被误认成新 Candidate Intake。
- repository-intake / cognition-signal / PC proposal 未被误认成 CUT。
- 未添加 Goal-chat CUT state、CUT ID、CUT DTO 或消费状态镜像。
- 未把 Draft 协议标记为 Approved / Active。
- 未执行代码、测试、数据库、部署或 PR 操作。

本次不是独立 reviewer review；不冒充独立 provenance。

## 7. 后续建议

1. 保留本协议为 Draft 0.1.0，不做 wire freeze。
2. 下一步优先收敛 OQ-01/OQ-02：Goal-chat runtime 身份与 Product/Project OwnerScope 授权；这是实现前置条件。
3. 身份/授权确定后，再选择传输方式并冻结 provider-owned schema；不要现在猜 endpoint 或 token。
4. 之后另建实现 Task，分别授权 AI-PM provider 与 Goal-chat consumer 的实现/契约测试；当前 DEV-TASK-094 不授权任何实现。

## 8. 变更证据

- AI-PM baseline：`82529535f1356e0e9e5e7954f738a1336a89ca5c`
- AI-PM `ai_conversations.rs` blob：`9c0817dd579f2f81860b623c2b355b05b1dc1c99`
- AI-PM `conversation_router.rs` blob：`5270bb4417c5354e34901ebee7de8a9df2769dc4`
- AI-PM `routes.rs` blob：`99cbf06cde11b4eb772091bd502597ce42ac6e84`
- HCI Candidate Intake Contract blob：`fad3e335565af9cfd2a8c8c6a2d8787ba75f3656`
- CUT Protocol V1 blob：`8ad09c7ef54455652bf5aab6e584f4e1d362e4e4`
- Protocol Draft commit：`79cc63bf8cc279cde99020c38d2541132bec5bc7`
- Protocol README index commit：`a87a033a124c6c638e353749900ae04830ee7f94`
- Protocol catalog commit：`36aecfe5e9514c00fb5e65107e19e8388ab642e2`
