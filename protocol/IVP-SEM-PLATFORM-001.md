# IVP-SEM-PLATFORM-001 — AI-PM ↔ SEM Execution Message Protocol

- Status: **Approved**（已批准 0.3.3，2026-12-26 additive 修订：**§3.3.1 `infrastructure_state` 生命周期词表与触发节点表**（sem `c3500e5`/迁移 0018 实证，DEV-REVIEW-162 C-1 控制会话整合）——断点 E 修复的规范载体；0.3.2 additive：§3.1.1 `mcp_registration` **Authorization 值形态规则**（Bearer scheme 强制）——控制会话按断链复走实测断点 F 定案整合（Runner 修复轮随 [DEV-TASK-154](../docs/开发/任务/DEV-TASK-154-派发桥实现三工包.md) 收尾）；0.3.1 additive：`credential` wire 成员收编——WP-B 实现并经 [DEV-REVIEW-154-WPB](../result/DEV-TASK-154/DEV-REVIEW-154-WPB-独立评审-2026-12-25.md) PASS WITH CONDITIONS（修复轮闭环，评审定向确认放行）+ sem main `7f1e5c0` 合并部署实证；0.3 基线批准口径不变：2026-12-25 Owner「按推荐」批准 T-1…T-11 裁决包 [DEV-决策-027](../docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md) + [DEV-REVIEW-151](../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md) PASS WITH CONDITIONS + 修订轮 1 定向复核 PASS；**批准 ≠ 实现授权：实现归 [DEV-TASK-154](../docs/开发/任务/DEV-TASK-154-派发桥实现三工包.md)，另经其门禁（实现 → 独立评审 → Owner 验收 → 手动合并）**）
- Contract version: 0.3.3（Approved 2026-12-26；0.2 → 0.3 → 0.3.1 → 0.3.2 → 0.3.3 变更明细见 §11 变更历史）
- Provider: SEM (Idevance/sem)
- Consumer: AI-PM (Idevance/ai-pm)
- Transport: signed HTTP request/response; internal HTTP or HTTPS deployment profile as documented by SEM
- OpenAPI: https://github.com/Idevance/sem/blob/main/docs/protocol/openapi/platform-sem-v1-draft.yaml
- Full behavioral draft: https://github.com/Idevance/sem/blob/main/docs/protocol/PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md
- Lifecycle/fencing companion: https://github.com/Idevance/sem/blob/main/docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md
- 整合依据：[定稿提案草案 2026-12-25](IVP-SEM-PLATFORM-001-定稿提案草案-2026-12-25.md)（blob `98312206`，修订轮 1 @ `119ebb88`）+ [SEM 平台派发桥设计候选 V0.2](../docs/设计/SEM平台派发桥-设计候选-V0.1.md)（blob `0343e012`）；R-1…R-8 规范语义以提案草案为准，已裁决 TBD（T-1…T-10）按 DEV-决策-027 D27-1…D27-12 改写为确定性条款

## 1. Purpose and authority

This boundary transports execution requests and infrastructure facts between AI-PM and SEM.

| Concern | Authority |
|---|---|
| Project, Task, Requirement, business Run/attempt, authorization, approval, business completion, acceptance, business retry | AI-PM |
| Execution transport, Runner binding, infrastructure delivery, release coordination and infrastructure observations | SEM |
| Local Harness process start/stop, OS process identity and exact process exit observation | Runner Supervisor |
| Agent business context and progress/result submission | AI-PM MCP |

SEM MUST treat the execution prompt/body as opaque. SEM MUST NOT infer Task identity, approval, business status, completion or retry eligibility from prompt contents, filenames, Git branches or correlation IDs. SEM acceptance or Runner receipt is not business completion.

The old Platform–SEM–Runner Protocol V1 is explicitly SUPERSEDED and MUST NOT be implemented as normative behavior:
https://github.com/Idevance/sem/blob/main/docs/protocol/PLATFORM-SEM-RUNNER-PROTOCOL-V1.md

## 1A. Dispatch trigger model（0.3 新增，规范）

1. The **only** authorized trigger for an AI-PM→SEM execution request is the AI-PM worker dispatch loop submitting `POST /internal/sem/v1/executions`. All business origins (human operations, Goal-chat flows, upstream services) become dispatch-eligible exclusively through the AI-PM Task/Run model and its authorization states. SEM MUST NOT accept, and MUST NOT be offered, execution requests that bypass this model.
2. Human approval is an AI-PM business authorization state (a Task gate), never a second dispatch transport. SEM cannot and must not distinguish "approved" from "unapproved" dispatches; that distinction has no wire representation.
3. Dispatch cadence, batching and internal retries are AI-PM implementation freedom. The contract only fixes that one logical execution request keeps one stable idempotency identity across retries (`request_id` + canonical payload), per §3.
4. AI-PM producer obligations (normative):
   - `request_id` MUST be minted once per logical execution request, durably persisted before first submission, and reused verbatim on every retry. Minting a new key after an ambiguous outcome is a contract violation.
   - Dispatch attempts against the same `execution_id` with a different canonical payload MUST NOT be issued (SEM responds 409 `IDEMPOTENCY_CONFLICT`).

已裁决口径（D27-12）：派发尝试上限随 1.0 alpha 观察；Goal-chat 授权任务初期**不自动进入派发候选**，须人工显式 `ready`。

事实锚（已实现有证据）：唯一调用方 = ai-pm worker `run_dispatch::dispatch_round`（ai-pm `84aaefca`，全仓 grep 无第二 `submit_execution` 调用方）；幂等键持久化复用 = `delivery.task_run.sem_request_id`（blob `3d320513`）。

## 2. Identifiers

| Identifier | Issuer/owner | Meaning |
|---|---|---|
| message_id | Sender | Unique message identity / deduplication |
| request_id | AI-PM | Idempotency identity for one execution request |
| execution_id | AI-PM | Opaque identity for one requested execution attempt; not a Task ID |
| binding_epoch | SEM | Fencing token for the current Runner binding |
| delivery_id | SEM | One durable SEM-to-Runner delivery operation |
| runner_id | SEM | Registered infrastructure endpoint identity |
| correlation_id | AI-PM | Trace correlation only; never authorization |
| process_identity | Runner | Exact local OS process identity, including boot/start identity |

Business Task, AI-PM Run/attempt and SEM infrastructure Execution are three separate lifecycles with separate owners, identifiers and terminal semantics.

## 3. AI-PM to SEM request

- Endpoint: POST /internal/sem/v1/executions.
- Operation: durably submit an opaque execution request.
- Authenticated Idempotency-Key is the request identity (request_id); it is not message_id.
- SEM must durably commit Inbox acceptance before returning success.
- Same key + same canonical payload is an idempotent replay; same key + different payload is a conflict.
- Timeout/lost response is an unknown outcome. AI-PM reconciles or retries with the same key; it must not mint a new request blindly.

Exact DTO fields, requiredness, size limits, signature coverage and response envelope are defined by the linked OpenAPI and behavioral draft. Do not invent undocumented fields.

### 3.1 Request payload — `bootstrap` object（additive, optional；0.3 批准）

`ExecutionRequest` gains one **optional** member:

| Field | Wire type | Required | Constraints / semantics |
|---|---|---:|---|
| `bootstrap` | object | no (may be absent) | Task-bootstrap reference for the launched Harness. Absent = legacy dispatch (compatibility window only). Sub-object uses `deny_unknown_fields` at every level. |

`bootstrap` sub-object（closed set; extensions require a protocol revision）:

| Field | Wire type | Required | Constraints / semantics |
|---|---|---:|---|
| `bootstrap_reference` | UUID string | yes | **Opaque reference**. v1: equal to `execution_id`（AI-PM-minted; SEM/Runner treat it as opaque）——已裁决 D27-2（DEV-决策-027）；换制（随机 token + 映射表）须 additive 增量。Resolution to the exact `(project, task, run, attempt)` tuple happens only inside AI-PM at MCP time, under the caller's own authenticated identity and visibility predicates. It is a selector, never an authorization (Execution Boundary rule 7). |
| `instruction_profile` | string (1..128) | yes | Identifier of the Runner-side fixed bootstrap-instruction template (closed vocabulary; v1 = 单值 `"opencode-cli-bootstrap-v1"`——已裁决 D27-3：模板权威单源落 Runner 仓库). The template body is NOT carried on this protocol; it is owned by the Runner repository's adapter surface. |
| `launch_metadata` | object | yes | Allowlisted, non-secret, non-business launch fields. v1: must be the empty object `{}`. New fields enter only via protocol revision with per-field definitions. |

### 3.1.1 `credential` wire member（0.3.1 additive；normative, 自 0.3.1 生效）

`credential` 是 `ExecutionRequest` payload 内与 `bootstrap` **同层的可选兄弟成员**（非 bootstrap 子对象）。**成对在场纪律**：`bootstrap` 与 `credential` 必须同时在场或同时缺席（任一单边 → 400；SEM 接受面与存储 CHECK 同构执法）。凭据语义：harness 设备凭据（kind=cpk_api_key），由 AI-PM 经其设备签发服务路径签发（服务主体形态 v1 = 设备凭据路径，D27-10）——SEM 以 vault 密文落库、claim 绑定时封装为一次性 setup_ticket（135 模式复用）经派发载荷附带。**TB-013**：`value` 明文仅传输瞬间经手；落库恒密文；日志/审计只允许指纹（hash 前缀）。**双 URL 约定**（§3A）：`mcp_registration.url` 是 harness 配置将写入的真实 MCP 面，与 redeem 基址（SEM 权威 `platform_base_url`）**不得假设同基**。

| Field | Wire type | Required | Constraints / semantics |
|---|---|---:|---|
| `kind` | string | yes（与 bootstrap 成对） | 凭据类型封闭词表；v1 = 单值 `"cpk_api_key"`。 |
| `value` | string (≤8 KiB) | yes | harness 设备凭据明文，仅传输瞬间经手；SEM 受理面 vault 加密落库（AES-256-GCM，`SEM_INSTALL_CREDENTIAL_KEY` 同源）；明文永不落库/日志/审计（TB-013）。 |
| `key_id` | string (1..128) | yes | 签发方 key 标识（审计/对账指纹维度）。 |
| `mcp_registration` | object | yes | harness 配置将收到的 MCP 注册四字段：`server_name`(1..128) / `url`(http/https URI，双 URL 约定下的真实 MCP 面) / `header_name` / `transport`(v1 = `"http"`)。**值形态规则（0.3.2 normative）**：`header_name = "Authorization"`（大小写不敏感）时，harness 配置写入的 header 值**必须**为 `Bearer <credential>`（RFC 9110 auth-scheme + 单空格 + 凭据，凭据即 `credential.value` 解封装后的明文）；其他 header 名不受本规则约束（裸值）。依据 = 2026-12-26 控制会话实测：裸值 → iam 网关 `401 IAM_AUTH_1005 missing bearer token`；`Bearer cpk_…` 形态 → initialize + tools/list 全通（ai-pm `0c4157df` 27 工具）。Runner 写出侧（MergeMcpEntry）按本规则执行。 |

### 3.2 `prompt` semantic narrowing（normative, 自 0.3 生效）

- `prompt` remains wire-compatible（shape unchanged）and is reclassified as a **legacy compatibility field**. New dispatches MUST NOT place business Task content (title body, description, instructions, acceptance criteria, context or results) in `prompt.content_type/body`, or in any `bootstrap` member. 迁移口径（已裁决 D27-4）：`prompt` 保持必填 string；新派发填**固定非业务占位文本**；title-only 形态与业务内容形态（`"# {title}\n\n{description}"`）废弃。
- SEM continues to treat `prompt` as opaque and performs no content inspection; the enforcement anchors are the AI-PM producer discipline (§1A item 4) plus the conformance assertions in §9. This narrowing is a semantic change ratified by this revision; it is not a retroactive reinterpretation.
- The dispatch command MUST NOT contain `cpk_` values or any credential redeemable for platform credentials. Harness business credentials travel exclusively through the separately governed credential chain (interface 已裁决 D27-10——setup_ticket 附带通道，见 §3A item 2; 双 URL 约定已裁决 D27-10：redeem 基址与 MCP 面**不得假设同基**——`platform_base_url`（SEM 权威/redeem 基址）与 `mcp_url`（写入 harness 配置的真实 MCP 面）两参数独立；线路落点 = INSTALL-001 §5.7 占位符词表扩展，归 DEV-TASK-153 线).
- `harness_profile`（已裁决 D27-5）：选型语义归 ai-pm——映射配置**落 ai-pm 单源**（配置面：表/env 由实现定，映射可查可改；1.0 alpha 全量映射 `opencode`，缺省=opencode；存量硬编码 `"codex"` 根除）。本协议不定义其取值词表（Runner 本地映射语义归 DATA-001 不动）。
- `supervision_mode`（已裁决 D27-1）：v1 wire 词表 = 单值 `unattended`，严格声明性语义（仅落库；分配与 delivery 准入不消费；heartbeat admission 布尔语义不变）。多模式扩展须增量提案。

**兼容与发布次序（规范）**：`bootstrap` 为 additive 可选——**SEM 接受面先行**支持（否则 ai-pm 先发将被旧 SEM 以 `deny_unknown_fields` 拒绝，400）；ai-pm 生产方随后启用。回滚 = ai-pm 停填 `bootstrap`（新旧 SEM 均接受无 `bootstrap` 提交）。

事实锚：wire 类型现状 `ExecutionRequest{execution_id, prompt, harness_profile, runner_requirements}`（sem `sdks/rust/crates/idevance-sem-protocol` 0.1.0 `deny_unknown_fields`）；现状 ai-pm prompt = `"# {title}\n\n{description}"` 业务内容、`harness_profile` 硬编码 `"codex"`（blob `3d320513`）——两者均为本修订迁移对象（存量 legacy 形态，非已裁决例外）。

缺口如实：现行链接 OpenAPI 草稿尚未包含 `bootstrap`/`last_observation` 成员；schema 更新随 DEV-TASK-154 实现落地（SEM 接受面先行）。

### 3.3 Snapshot projection — `last_observation`（additive, optional；已裁决 D27-6 采纳）

`ExecutionSnapshotEnvelope` gains one optional member `last_observation`: `{observation_type: "started"|"exited"|"uncertain", observed_at: int(unix seconds), exit?: <exact exit tagged union as observed>}` — the most recent Runner observation only, no history, verbatim; `uncertain` MUST NOT be translated into exit or success. Absent = no observation recorded (never fabricated). Additive: readers must tolerate absence.（已裁决 D27-6：按候选字段表原样透传推进；SEM provider 字段表细节随增量定稿。allocator `dead` 状态**暂不可见**于平台快照——已裁决 D27-7，随 1.0 alpha 观察再裁。）

依据：ai-pm 读回面现状仅见 `accepted/release_requested` 两态（+binding/runner），无法区分运行中/退出/不确定（blob `3d320513` sync_round）；观察事实权威在 DATA-001 §5.6 不动——本成员只是快照摘要投影，不新增事实源。

### 3.3.1 `infrastructure_state` lifecycle vocabulary（0.3.3 additive；normative, 自 sem `c3500e5` 生效）

SEM 自 0.3.3 起将 `execution.infrastructure_state` 随交付/执行生命周期**同事务推进**（迁移 `0018_execution_lifecycle_state.sql`，词表 CHECK 扩列 + 单调秩守卫 `sem_execution_state_rank`，零既有行改写；存量 `accepted` 行由下一次生命周期事件自然激活）：

| 写点（触发节点） | 写出状态 | 秩 |
|---|---|---|
| 分配/绑定（claim 绑定事务） | `bound` | 2 |
| 回执受理（receipt accepted） | `starting` | 3 |
| observation `started` | `running` | 4 |
| observation `exited` | `exited` | 4 |
| release 受理（与 delivery 终态化 + release_log 同 commit） | `released` / `released_unbound` | 5 |
| uncertain observation | **不推进**（fail-safe） | — |

**ai-pm 消费语义（零改动，DEV-REVIEW-162 词表对照全收敛）**：`bound/starting→MarkClaimed`、`running→MarkRunning`、`released/released_unbound→MarkFailed(sem_released_externally)`、`exited→NoOp`（**有意**：完成事实归 `pm_submit_result` own，SEM 侧退出事实不产生 ai-pm 失败判定）、`accepted/release_requested→NoOp`。归一规则 `trim+lowercase+去 '_'` 下无孤儿态。兼容性：additive 超集（旧二进制仍可写 `accepted/release_requested` 不违新约束）；旧 SEM 二进制读新状态行会 parse 失败（回滚 runbook 须记：回退前确认无新状态行）；ai-pm 读回面为自有 String 结构不受影响。依据 = DEV-TASK-162（sem main `c3500e5`，[DEV-REVIEW-162](../result/DEV-TASK-162/DEV-REVIEW-162-独立评审-2026-12-26.md) PASS WITH CONDITIONS C-1 本节即整合）+ DEV-REVIEW-154 断点 E 定案。

## 3A. Content-separation invariants（normative；0.3 新增）

1. The dispatch command carries only: identifiers, the bootstrap reference object, `harness_profile`, and `runner_requirements`. Task bodies, business prompts, business context, acceptance criteria, business instructions and result payloads MUST NOT traverse this protocol in any field.
2. No credential value (`cpk_` or otherwise) and no long-lived credential-granting material may traverse this protocol. Harness credential acquisition uses a separately governed chain——已裁决 D27-10（DEV-决策-027，执行链生产激活前置）：**复用 135 setup_ticket 模式**——签发时机 = 执行 claim 绑定时；绑定维度 = `(runner, execution)`；发放通道 = 派发载荷附带（票非业务内容非 cpk_ 本体，不触本红线）；凭据来源 = ai-pm 设备 REST 签发经服务主体，服务主体形态 v1 = **设备凭据路径**（已证 REST 面，不新造服务身份）；租约 TTL = 执行时长上界配置。票的 wire 成员未由 0.3 定义——随 DEV-TASK-154 以 additive 修订进入（SEM 接受面先行）；租约续期/时长语义 **TBD** 随增量定稿。M2 凭据链验证线已于 2026-12-25 结论回填（配套设计候选 V0.2 §9）。接口不变量（修订轮 1，DEV-REVIEW-151 条件 B）：guidance verify 账面记录**不得**作为执行路径 harness 凭据有效性的证据——harness 自身经 MCP 的独立认证是唯一有效性证明。前置事实状态（已裁决为满足）：G-3 闭账 ✓（干净复铸 `11d71ff6` succeeded，2026-12-25）。
3. SEM and Runner MUST NOT infer Task identity, approval, business status, completion or retry eligibility from any dispatch content. Existing §1 obligations are unchanged and now explicitly cover the `bootstrap` object.
4. Runner SEM identity MUST NOT be reused as the Harness business identity; the Harness authenticates to AI-PM MCP under its own credential (Execution Boundary rule 7; IDENTITY-001 §1).

## 4. SEM to AI-PM callback

- Current draft endpoint: POST /internal/cognivance/v1/sem-events. Confirm deployed path before activation.
- Callback carries SEM-owned infrastructure events.
- Authenticated event_id, not an unverified body value, is the callback identity and error-correlation source.
- AI-PM accepts at-least-once delivery through a durable Inbox transaction and ACKs only after commit.
- Exact duplicate event_id + identical canonical envelope is ACKed as duplicate without rewriting projections/timestamps.
- Same event_id with different envelope is a conflict/integrity failure.
- Inbox, projection and cursor update must be atomic; stale sequence/epoch must not regress state.

Draft event families include binding-established, delivery receipt, process-started, exact process-exit, resource telemetry, release-applied and infrastructure-uncertain/unbound-release. Their appearance in a draft is not evidence of implementation.

- **Implementation status (2026-12-25，0.3 批准时点如实化)**：回调入口**两侧均未实现**——AI-PM 现树无 `/internal/cognivance/v1/sem-events` 端点，SEM 无 callback publisher；本节事件族保持 draft 词表。
- **V1 回流方向（已裁决 D27-11）**：v1 以**读回面为主**——回调激活前，执行事实流向 AI-PM 仅有 pull 模型：`GET /internal/sem/v1/executions/{id}` 条件快照；AI-PM 轮询；SEM 无通知义务。失败/超时发现 = AI-PM 轮询策略 + 快照状态；取消 = AI-PM 显式 `POST .../release`（fencing 见 §3/§6）。
- 回调激活保持**开放项（T-11）**：激活须 bilateral 语义对齐 + 双端独立实现授权 + Owner 批准（另立任务）；不因本修订或 DEV-决策-027 而激活。

## 5. Authentication and integrity

The SEM draft specifies RFC 9421 HTTP Message Signatures, RFC 9530 Content-Digest, Ed25519 and replay controls. Exact covered components, key IDs, timestamp/expiry windows, nonce handling and signed-error behavior are defined by SEM D-04 source documents and the OpenAPI draft.

- No shared database or distributed transaction.
- SEM has no direct access to AI-PM PostgreSQL.
- Correlation IDs are not credentials.
- Transport scheme does not change message schema.
- Certificate validation must never be disabled.
- SEM AGENTS.md defers actual HTTPS/TLS termination work until SEM 2.0; a declared HTTPS mode is not implemented transport security.

平台基线关系（已裁决 D27-9，候选①）：平台级服务间基线 TB-002（Bootstrap Token → Service JWT、aud 精确校验、grant 控制面）在**线路外**治理凭据发放层语义；本通道已实现的 D-04 HTTP Message Signature profile（RFC 9421 Ed25519 + RFC 9530 Content-Digest）**维持**为本通道具体签名 profile（上文 D-04 表述不变）。候选②（通道迁移 TB-002）不采纳。候选③（叠加：D-04 继续作通道完整性签名 profile，TB-002 Service JWT 作为请求级调用人身份断言叠加其上）保留给触发条件「通道出现多生产者需通道内身份区分」——1.0 alpha 单生产者（仅 ai-pm worker），现在既不需要也不采纳。

事实锚：ai-pm worker `with_internal_http_keys` 成对密钥装配（blob `fc679dd8`）；SDK TLS-不可关/无自动重试/验证前不暴露响应体（blob `43aadf2f`）。

## 6. Error, retry and delivery semantics

- Retry only outcomes explicitly classified retryable.
- Mutating retries reuse the same idempotency key.
- 2xx means only the documented API acceptance/commit point has been reached.
- It does not prove a Runner process started, stopped or exited.
- Heartbeat loss, WSS disconnect, resource telemetry, delivery receipt and cleanup intent are not process-exit evidence.
- Unknown process state retains uncertainty/quarantine; it cannot be converted into process exit or successful release.

安装通道兼容（规范）：执行派发 MUST NOT 以安装命令状态为门禁；安装投递 MUST NOT 以执行状态为门禁——两槽独立（INSTALL-001 §8；draining 仅门禁执行派发）。uncertain 执行隔离（DATA-001）冻结对该 Runner 的新派发，且绝不转译为业务结果。

单槽义务保持且仅为 DATA-001 语义（每 Computer 至多一条非终态 delivery；claim = 绑定）。本协议不新增单槽维度。

release grace（已裁决 D27-8）：~30s release grace 保持实现常量，0.3 不作协议常量化。

Exact status/code mappings are in the OpenAPI draft.

## 7. Versioning

Source contract is version 0.3（Approved 2026-12-25；**批准 ≠ 实现授权**——Active 须经 DEV-TASK-154 实现与验证）。0.2 → 0.3 含 Owner 已裁决的 `prompt` 语义收窄——即本条「reviewed otherwise」通道。Changes to field meaning, authority, ordering, requiredness, lifecycle or fencing are breaking unless reviewed otherwise. Breaking changes require a new major protocol version or separately approved migration.

## 8. Implementation status and gaps（2026-12-25 证据重写，0.3）

| 面 | 状态（三态） | 证据 |
|---|---|---|
| POST /internal/sem/v1/executions（Inbox 幂等受理） | 已实现有证据（非生产声明、独立安全评审未完——0.2 原文口径保留） | sem `7431a84` `execution_api.rs` blob `5c1aeb3d`；ai-pm SDK 支持级客户端 blob `43aadf2f` |
| GET 快照 + ETag / release fencing | 已实现有证据（同上保留） | 同上 |
| ai-pm 派发/同步/释放循环接线 | 已实现有证据（载荷为 legacy 形态；0.3 迁移义务已批准，实现归 DEV-TASK-154） | blob `3d320513` / `fc679dd8` |
| D-1 分配（outbox→delivery，单槽 C3，claim 绑定） | 已实现有证据 | blob `fbbaa52a` |
| Runner 领取→receipt→observation→release 交接 | 已实现有证据 | DATA-001 Approved v1.1.0 + 双端 live PASS |
| Runner delivery→harness 自动启动 | **未实现（有意停用）**；0.3 前置裁决已完成（D27-1 / D27-5 / D27-10；G-3 闭账 ✓ `11d71ff6`） | window-runner `9e264b6` coordinator blob `8cdf296b`（类注释明示 deliberate）+ SEM-INTEGRATION §8.4/§9 blob `d9d49cbd` |
| SEM→AI-PM 回调 | 两侧均未实现（§4 如实化；v1 读回为主 D27-11；激活另立任务 T-11 开放） | ai-pm 全树 grep 零命中；sem 无 publisher |
| `bootstrap` 载荷 / 快照 `last_observation` | 已批准（0.3 本记录）；未实现（发布次序 SEM 接受面先行；实现归 DEV-TASK-154） | 本记录 §3.1/§3.3；OpenAPI 草稿未含，schema 随实现更新 |
| 执行路径凭据票（setup_ticket 附带） | 机制已裁决（D27-10）；wire 成员未定义（随实现增量） | DEV-决策-027 D27-10 |
| 旧 V1 SUPERSEDED | 不变（原文保留） | §1 |

0.2 原文「生产实现未声明完成、独立安全评审未完」两项至 0.3 批准时点仍为真、保持不变。0.2 事项「bilateral callback semantics…must be reconciled before Approved/Active」由开放项 T-11 承载（§4）——0.3 批准不激活回调。

## 9. Conformance

Test signature verification, exact body digest, expired/replayed signatures, same-payload idempotent replay, conflicting replay, Inbox commit-before-ACK, callback duplicates, cursor CAS, stale binding epochs, uncertainty reservation retention, release/process-exit race, and proof that business completion is never inferred from infrastructure delivery.

随 DEV-TASK-154 实现交付的一致性测试增量（本修订已批准；实现已经 DEV-TASK-154 单独授权，符合性证据随其交付评审落地）：

1. Producer red-line conformance: dispatched payloads contain no business Task content in `prompt` or `bootstrap` (fixture-level assertions against §3.2 vocabulary), no credential values (scan same discipline as INSTALL-001 TB-013 three-surface scan).
2. `bootstrap` compatibility matrix: old-SEM rejection of unknown field (400) with ai-pm same-key retry semantics; SEM-first rollout ordering test; rollback path (no-`bootstrap` submission accepted by both).
3. Idempotency: same-key same-payload replay = 202 Duplicate; same-key different-payload = 409; ambiguous-outcome retry reuses persisted key (producer-side test).
4. Snapshot projection（已裁决 D27-6）: `last_observation` verbatim pass-through, `uncertain` never mapped to exit/success; absent-field tolerance.
5. Trigger-model clause: negative test proving no bypass path exists on SEM (single ingress endpoint unchanged).

## 10. Change ownership

SEM owns its API/event schema and infrastructure semantics. AI-PM owns callback authorization, Inbox transaction, business Run projection and business decisions. Both sides review bilateral wire changes.

## 11. Change history（变更历史；0.3 新增节——0.2 记录仅 §1–§10、无变更历史节；原「拟追加于 §15」系 DATA-001 格式惯性误植，已按 DEV-REVIEW-151 条件 D 勘正为新增本节）

| 版本 | 日期 | 变更 | 兼容性 | 审批/证据 |
|---|---|---|---|---|
| 0.3 | 2026-12-25 | 派发桥定稿整合：R-1…R-9 全量应用（依据[定稿提案草案](IVP-SEM-PLATFORM-001-定稿提案草案-2026-12-25.md) blob `98312206`，修订轮 1 @ `119ebb88`），已裁决 TBD 按 [DEV-决策-027](../docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md) D27-1…D27-12 改写为确定性条款——新增 §1A 触发模型（R-2）+ §3 `bootstrap` 载荷/`prompt` 语义收窄/`harness_profile`/`supervision_mode`（R-1；D27-2/3/4/5/1）+ §3.3 快照 `last_observation`（R-5；D27-6/7）+ §3A 内容分离红线（R-3；含 D27-10 执行路径凭据机制与双 URL 约定）+ §4 回调面如实化与 v1 读回为主（R-4；D27-11）+ §5 D-04 维持与 TB-002 关系候选①（R-6；D27-9）+ §6 安装通道兼容与 grace 不常量化（R-7；D27-8）+ §8 实现状态证据重写（R-7）+ §9 一致性测试增量（R-8）+ 本节（R-9） | additive（`bootstrap`/`last_observation` 可选成员）+ 经批准的 `prompt` 语义收窄（§7 reviewed-otherwise 通道）；发布次序 SEM 接受面先行；回滚 = ai-pm 停填 `bootstrap`；**批准 ≠ 实现授权（实现归 DEV-TASK-154，另经其门禁）** | Owner 2026-12-25「按推荐」批准 T-1…T-11 裁决包（DEV-决策-027 D27-1…D27-12）；依据链：[DEV-REVIEW-151](../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md) PASS WITH CONDITIONS（报告 blob `d135066e` @ `b3cb1646`）→ 修订轮 1（提案 blob `98312206` @ `119ebb88`；配套[设计候选 V0.2](../docs/设计/SEM平台派发桥-设计候选-V0.1.md) blob `0343e012`）→ 定向复核 PASS（提交 `8b7e8983`）→ Owner 裁决 |
| 0.3.1 | 2026-12-26 | additive 修订：**§3.1.1 `credential` wire 成员收编**（与 `bootstrap` 同层可选兄弟、成对在场纪律、封闭词表 `cpk_api_key`、value ≤8KiB vault 密文落库、mcp_registration 四字段 + 双 URL 约定条款化）+ claim 时 setup_ticket 派发语义成文（§3A-2 已裁机制的实现条款化）+ §11.1 该开放项移出（0.3.1 已收编标注）。依据 = DEV-TASK-154 WP-B 实现（sem main `7f1e5c0` 已合并部署、迁移 0016 上线）+ [DEV-REVIEW-154-WPB](../result/DEV-TASK-154/DEV-REVIEW-154-WPB-独立评审-2026-12-25.md) PASS WITH CONDITIONS（修复轮 C-1/C-2/C-3 闭环 + 评审者定向确认放行 + 约束放宽确认 `ff11cca5`） | additive（`credential` 可选兄弟成员，缺席 = 0.3 legacy 逐字节同形）；发布次序 SEM 接受面已先行（`7f1e5c0` 部署 10.1.1.20）；回滚 = ai-pm 停填 `credential`（成对纪律下 bootstrap 同停，回 0.3 形态）；**批准 ≠ 实现授权口径不变** | 控制会话按 WP-B 实现+评审收口整合（Owner 主线「go」授权下）；协议修订为控制会话整合权先例（0.3 整合同款） |
| 0.3.2 | 2026-12-26 | additive 修订：**§3.1.1 `mcp_registration` Authorization 值形态规则**——`header_name = "Authorization"` 时 harness 配置写入的 header 值必须为 `Bearer <credential>`（RFC 9110 scheme + 单空格；其他 header 名裸值不受约束）。依据 = 首链演练断点 F 定案（控制会话 2026-12-26 实测：裸 cpk_ 值 → iam `401 IAM_AUTH_1005`；Bearer 形态 → ai-pm `0c4157df` /mcp initialize + tools/list 27 工具全通；harness started 9.5min → exited(1) 与裸值形态一致）；Runner 写出侧（MergeMcpEntry）修复轮随 DEV-TASK-154 收尾 | additive（值形态规则，不改 wire 字段集）；Runner 修复合并部署前现场 harness 配置沿用旧形态（断链复走前统一重置）；回滚 = Runner 停用 Bearer 前缀（回 0.3.1 形态） | 控制会话按断链复走实测断案整合（Owner 主线授权下；协议修订为控制会话整合权先例同款）；Runner 修复经 DEV-TASK-154 门禁另验收 |
| 0.3.3 | 2026-12-26 | additive 修订：**§3.3.1 `infrastructure_state` 生命周期词表与触发节点表**（accepted/bound/starting/running/exited/released/released_unbound + release_requested 遗留只读；五写点同事务；单调秩守卫；exited NoOp = 完成事实归 submit_result）。依据 = DEV-TASK-162（sem `c3500e5`，迁移 0018 + 294 测试）+ [DEV-REVIEW-162](../result/DEV-TASK-162/DEV-REVIEW-162-独立评审-2026-12-26.md) PASS WITH CONDITIONS（C-1 本节整合闭环）+ 断点 E 三度实证（DEV-REVIEW-154 断链复走） | additive（词表超集；ai-pm 消费面零改动映射全收敛；旧 SEM 二进制读新态行 parse 失败——回滚 runbook 记录）；发布次序 sem 合并部署先行（0018 随 sqlx migrate） | 控制会话按 DEV-REVIEW-162 C-1 于合并节点整合（Owner 主线授权链；0.3.1/0.3.2 整合权先例同款） |
| 0.2 | 先行版本 | 本记录 §1–§10 原文 | — | Proposed / bilateral review required（0.2 期状态如实保留；未批准） |

### 11.1 0.3.1 后仍开放项（未获批准/未实现，如实登记；0.3.1 已收编项移出）

- **T-11 回调面激活**：bilateral 语义对齐 + 双端实现授权 + Owner 批准，另立任务（§4；v1 读回面为主已裁决 D27-11，激活本身未裁）。
- **执行路径凭据租约续期语义**：cpk_ 租约 TTL = 执行时长上界配置已裁决（D27-10），**续期/时长语义 TBD** 随增量定稿；服务主体 v1 形态 = 设备凭据路径已裁决（D27-10），实现已随 DEV-TASK-154 WP-A 交付（设备行累积无回收为 v1 登记缺口）。~~凭据票 wire 成员未由 0.3 定义~~ → **已由 0.3.1 §3.1.1 收编**（`credential` 成员 + claim 时 setup_ticket 派发，WP-B 实现实证）。
- **`supervision_mode` 多模式扩展**：仅当多模式需求出现，走增量提案（D27-1）。
- **allocator `dead` 快照可见性**：随 1.0 alpha 观察再裁（D27-7）。
- **派发尝试上限 / Goal-chat 授权门**：ai-pm 内部政策——上限随 1.0 alpha 观察；Goal-chat 授权后人工显式 `ready` 为初期口径（D27-12）。
- **双 URL 约定线路落点**：INSTALL-001 §5.7 占位符词表扩展，须 INSTALL-001 增量提案，归 DEV-TASK-153 线（D27-10）。
- **OpenAPI/行为草稿同步**：`bootstrap`/`last_observation` schema 随 DEV-TASK-154 实现更新（SEM 接受面先行）。
