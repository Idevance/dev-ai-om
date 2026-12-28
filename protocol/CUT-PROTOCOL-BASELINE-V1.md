# CUT Protocol Baseline V1

- Protocol ID: `IVP-AI-PM-COGNITION-CUT-001`
- Status: **Proposed — Owner-confirmed design baseline; wire-level details remain TBD; AMP-1 CUT payload content model frozen V1.0（2026-12-28，DEV-决策-034 D34-4，见 §16）**
- Contract version: `1.0` (design baseline; not implementation-ready)
- Effective date: 2026-12-16
- Provider / authority owners: AI-PM (CUT creation and dispatch); KB, Product Cognition (PC), Project Cognition (ProjC) (independent consumption and domain decisions)
- Consumers: AI-PM, KB, PC, ProjC
- Canonical documentation authority: `Idevance/dev-ai-om`
- Related registry: [Idevance Protocol Registry](README.md)
- Related domain baselines: [Cognition system index](../docs/cognition/README.md), [KB](../docs/cognition/kb.md), [PC](../docs/cognition/product-cognition.md), [ProjC](../docs/cognition/project-cognition.md)

## 1. Purpose

CUT (Cognition Update Task) is the immutable, one-time work item AI-PM uses to submit a user-confirmed cognition-update candidate to the three independent cognition authorities: KB, PC and ProjC.

CUT is a request for each domain to make its own decision. It is not a fourth cognition system, a command to publish, or an authority over domain facts.

This document records the Owner-confirmed behavioral baseline. It deliberately does not invent HTTP routes, authentication schemes, exact JSON field types, payload limits or deployment topology that have not yet been decided. Those remain TBD and must be specified before implementation.

## 2. Authority and responsibility

| Participant | Owns | Must not do |
|---|---|---|
| AI-PM | CUT identity/content lifecycle, user confirmation record, dispatch tracking, service request correlation, Task creation authority and Task lifecycle | Decide which cognition service should consume a CUT; decide its knowledge value; edit KB/PC/ProjC facts |
| LLM | Help formulate and review CUTs, analyze user edits and explain implications | Confirm a CUT on behalf of the user; approve or publish domain facts |
| User | Confirm each CUT; make the final decision on its content | — |
| KB | Decide whether and how a CUT contributes to KB knowledge; maintain KB's own authoritative facts | Modify PC or ProjC facts |
| PC | Decide whether and how a CUT contributes to Product Cognition; maintain PC's own authoritative facts | Modify KB or ProjC facts |
| ProjC | Decide whether and how a CUT contributes to Project Cognition; maintain ProjC's own authoritative facts | Modify KB or PC facts |

KB, PC and ProjC are three independent authorities. Each owns its own domain decisions, Markdown/Git facts, processing lifecycle and persistence. A shared transport or a shared CUT does not merge these authorities.

## 3. CUT creation and immutable lifecycle

### 3.1 Sources

AI-PM may create draft CUTs from (but is not limited to):
- user/LLM conversations;
- Task execution, completion or acceptance;
- human intervention;
- engineering discoveries;
- important technical or environmental changes.

A CUT may have no Requirement association. Requirement and CUT are independently confirmed; confirming a Requirement does not confirm its associated CUT.

A Conversation may produce multiple CUTs and may continue across multiple user sessions. A conversation turn can produce no confirmed result; drafts and discussion context remain available for later continuation.

### 3.2 Review and confirmation

1. During discussion, candidate CUTs remain drafts.
2. When the user indicates that a topic/Requirement discussion is ready to close, the LLM and user review the related CUTs.
3. Every CUT is confirmed individually by the user.
4. User edits to a draft CUT must be reviewed by the LLM; edits do not bypass review.
5. The LLM explains evidence, accuracy, Requirement impact and conflicts with known facts. The user retains the final confirmation decision.
6. After confirmation, AI-PM freezes the CUT payload and computes its content digest.

A CUT is not dispatchable before user confirmation.

### 3.3 One-time work item

A confirmed CUT is immutable. It is not revised, reopened or version-evolved after consumption. Each cognition service treats its own consumption as a one-time work item.

If a later correction, new understanding or follow-up is needed, create a new CUT. Do not mutate or reopen the previous CUT.

The CUT may have optional many-to-many associations with Requirements. These associations express relevance only; they do not establish parent/child ownership or require an association type. A CUT may also be related to other CUTs using the separately defined relation vocabulary (`related_to`, `depends_on`, `supersedes`, `derived_from`); these relations do not make a consumed CUT mutable.

## 4. Dispatch policy

Every user-confirmed CUT is dispatched independently to **all three** services: KB, PC and ProjC.

AI-PM and the LLM do not pre-classify, filter or choose target services. Each service decides for itself:
- whether the candidate belongs to its domain;
- whether it has value for that domain;
- whether to absorb it or discard it;
- what domain-owned facts, if any, must change;
- whether a separate follow-up Task should be created.

`discarded` is a normal successful decision, not a dispatch failure.

There is no global deduplication, global cognition conflict resolver, cross-service acceptance vote, global commit or global rollback.

## 5. Per-service request identity and reservation

Each service generates its own request UUID. AI-PM does not generate or reuse one UUID across services.

For one CUT, the three service requests therefore have independent identities, for example:

| Service | Service-generated request UUID |
|---|---|
| KB | `K-001` (illustrative only) |
| PC | `P-001` (illustrative only) |
| ProjC | `C-001` (illustrative only) |

The reservation flow is:
1. AI-PM asks each service to reserve a request identity.
2. The service generates and returns its UUID.
3. AI-PM submits the immutable CUT payload with that UUID.

A reservation is initially `reserved`. Each service configures its own reservation expiry. Only an unused reservation may be cleaned up. Once a request has been durably accepted for submission, its identity and request record must not be deleted by reservation cleanup.

If a reservation expires before submission, AI-PM must obtain a new UUID from that service. A service must reject submission against an expired reservation.

Exact reservation API, expiry duration, UUID wire format and cleanup schedule are TBD.

## 6. Submission, durable acknowledgement and idempotency

### 6.1 Submission acknowledgement

AI-PM submits the service UUID and the complete frozen CUT payload.

The service must:
1. validate that the UUID is a valid, unexpired reservation;
2. validate the request and its payload digest;
3. persist the request identity and payload durably;
4. only then return a submission acknowledgement (ACK).

The ACK means **the service has durably taken responsibility for this request**. It does not mean the service has decided to accept the CUT, that processing is complete, or that Markdown/Git has changed.

The service must not ACK before durable persistence.

### 6.2 Idempotency

The service request UUID identifies one logical consumption request for that service.

- Same UUID + same immutable payload/digest: return the existing request acknowledgement/state; do not create a second logical request or duplicate processing.
- Same UUID + different payload/digest: reject as an idempotency conflict; never overwrite the original request.
- AI-PM submission timeout or lost ACK: retry the exact same payload using the same UUID.
- A duplicate submission after completion returns the existing terminal result/state; it does not reopen or reprocess the work item.

AI-PM computes a SHA-256 digest for the frozen CUT payload and submits the same bytes/content to all three services. The canonical byte serialization used before hashing and the wire representation are TBD and must be fixed in the transport binding before implementation. A service must verify the digest against the received payload.

## 7. AI-PM tracking state

AI-PM tracks each service request independently. These are per-service dispatch/consumption states, not a global CUT state.

| State | Meaning | Terminal |
|---|---|---|
| `reserved` | Service UUID allocated; payload not yet durably submitted | No |
| `submitted` | Service durably persisted the request and returned ACK | No |
| `accepted` | Service completed absorption and returned its durable Git evidence | Yes |
| `discarded` | Service completed its decision and chose not to absorb the CUT | Yes |
| `failed` | Service determined it cannot complete the request | Yes |

AI-PM does not need a `processing` state. A request may remain `submitted` for a long time. Processing progress, internal retries and recovery belong to the service.

Do not introduce `partially_accepted`, `needs_clarification` or a global CUT result such as `partially_accepted`. The three independent service outcomes may differ.

AI-PM must not mark a request `failed` merely because processing is slow or a network/transport timeout occurred. A lost submission ACK is recovered by resubmitting the same UUID and payload. A lost callback is recovered by the service's callback retry mechanism.

## 8. Domain decision and final outcomes

Each service independently chooses one final outcome:

### 8.1 `accepted`

`accepted` means the service decided to absorb the CUT and completed the resulting authoritative cognition update.

Required evidence:
- the relevant domain-owned Markdown update is complete;
- the update is committed to that domain's authoritative Git history;
- the service records the Git commit SHA and enough location/context to identify the update;
- the service durably records the final result before sending the callback.

A local file write, an uncommitted working-tree change or an unverified commit is not sufficient.

CUT confirmation is the user's authorization for the cognition service to evaluate and independently process the requested knowledge update; KB must not add a second, general-purpose human confirmation step before accepting a CUT-derived KB update. KB may autonomously curate and commit accepted knowledge to its Markdown/Git authority. PC and ProjC continue to enforce their own domain-specific protected human-decision requirements where the operation is a formal product/project decision or publication; CUT confirmation does not grant AI/service principals authority to impersonate a human or bypass those protected actions.

**Authority-alignment prerequisite:** this protocol assumes the owning domain's authoritative cognition facts are maintained through its Markdown/Git authority. Existing domain documents or implementation baselines that describe a different current storage arrangement must be reconciled as an explicit migration/status gap before implementation; this protocol does not silently claim that such a migration is already complete.

### 8.2 `discarded`

`discarded` means the service completed its own evaluation and decided that the CUT should not be absorbed into that domain. No Git commit is required.

This is a normal terminal result and does not prevent the service from independently creating a follow-up AI-PM Task if it found a separate issue worth discussing.

### 8.3 `failed`

`failed` is a terminal result used only after the service determines it cannot continue and complete this request.

Temporary Git/network/dependency errors, process restarts and recoverable execution failures are not immediately `failed`. The service owns internal retry and recovery. If the service eventually cannot complete the request and needs external intervention, it may persist and report `failed`.

A terminal failed work item is not reopened. A later attempt requiring new work must be represented by a new Task and, where a new cognition candidate is needed, a new CUT.

A business disagreement or a need for further discussion is not itself `failed`; the service can choose `discarded` and/or create a separate Task.

## 9. Completion callback and delivery recovery

After the service durably records a terminal result, it calls AI-PM with:
- the original service request UUID;
- the terminal outcome (`accepted`, `discarded` or `failed`);
- outcome-specific evidence (for `accepted`, the Git commit SHA and update locator; for other outcomes, a concise reason/result as defined by the wire schema).

Callback delivery rules:
1. Persist the terminal result before attempting callback delivery.
2. If callback delivery fails or its acknowledgement is lost, resend the same UUID and identical terminal result.
3. AI-PM handles duplicate callbacks idempotently.
4. AI-PM acknowledges successful receipt.
5. The service stops retrying only after it receives the callback acknowledgement.
6. The service must recover pending callback deliveries after restart.

A callback for an unknown UUID, or one whose terminal result conflicts with an already recorded result, must be rejected and surfaced for diagnosis. A duplicate callback with the same UUID and same result is harmless.

Exact callback route, authentication, acknowledgement envelope, retry/backoff schedule and retention period are TBD.

## 10. Independent service transactions

The three services operate independently.

For example, one CUT may result in:
- KB = `discarded`;
- PC = `accepted`;
- ProjC = `submitted`.

This is valid. The PC commit is not rolled back because KB discarded or ProjC is still processing. One service's failure does not change another service's result.

There is no distributed transaction, cross-service commit barrier, shared approval or coordinated rollback. AI-PM may display the three results together for user visibility, but that display is not a new global business state.

## 11. Cognition service initiated AI-PM Tasks

During CUT consumption, a service may discover a separate issue that merits investigation, clarification or follow-up work. It may request AI-PM to create a Task.

This Task creation is independent of the CUT outcome. A service may:
- accept the CUT and create a Task;
- discard the CUT and create a Task;
- fail the CUT request and separately create a Task if appropriate.

Creating a Task does not mean the service rejected the CUT, and a business question is not represented by adding more CUT terminal states.

### 11.1 Idempotent Task creation request

Each service generates a stable `source_request_id` for one logical Task-creation request. The request includes:
- source service identity (`KB`, `PC` or `ProjC`);
- `source_request_id`;
- optional source CUT ID;
- Task title and description;
- any supported evidence/context references.

AI-PM deduplicates using the pair `source + source_request_id`:
- first request creates one Task and returns its Task ID;
- repeated request with the same key and same content returns the original Task ID;
- same key with different content is rejected and never overwrites the original request;
- timeout/lost response is recovered by resubmitting the same key and same content.

Exact Task API, field schema, content fingerprint, authorization and retention are TBD.

### 11.2 Service-owned `todo.md`

Each cognition service maintains its own Markdown work-tracking file, for example:
- KB: `todo.md` in its own authoritative repository/location;
- PC: `todo.md` in its own authoritative repository/location;
- ProjC: `todo.md` in its own authoritative repository/location.

The file records at least:
- AI-PM Task ID;
- source CUT ID, if any;
- reason/context;
- completion status and outcome.

The owning service maintains the file. It is a local work-tracking list, **not** the Task authority. AI-PM remains authoritative for Task identity and lifecycle/status.

If a service receives a Task ID but crashes before recording it in `todo.md`, it recovers by repeating the idempotent Task-creation request to obtain the same Task ID and then repairs the file. If `todo.md` is lost, the service rebuilds it from its durable source request records and AI-PM Task IDs/status. Loss of the file must never cause duplicate Task creation.

Exact path, front matter, entry format and reconciliation schedule are service-local decisions; they must not be imposed as a shared cross-domain storage schema.

## 12. Failure and recovery summary

| Failure | Required recovery |
|---|---|
| Reservation response lost | Retry reservation only if the reservation operation itself has a defined idempotency/recovery contract; exact behavior TBD |
| Reservation expires before submission | Obtain a new service UUID |
| Submission ACK lost | Resubmit same UUID and identical payload |
| Same UUID submitted with changed payload | Reject; preserve original request |
| Service process restarts during processing | Recover its durable request and continue internal processing |
| Temporary Git/dependency failure | Service retries/recover internally; do not report `failed` prematurely |
| Terminal result persisted, callback lost | Service resends identical callback with same UUID |
| Duplicate callback | AI-PM idempotently acknowledges same result |
| Task created, response lost | Repeat same `source + source_request_id`; AI-PM returns same Task ID |
| Task ID received, `todo.md` not updated | Repeat idempotent request if needed, then repair `todo.md` |
| `todo.md` lost | Rebuild from durable service records and AI-PM Task state |

## 13. Explicit non-goals

V1 does not introduce:
- a fourth cognition authority or central knowledge repository;
- AI-PM global value classification, deduplication or conflict resolution;
- LLM-selected target services;
- cross-service transactions, commit barriers or rollbacks;
- a global TODO/task mirror;
- a cognition-service Agent conversation runtime or general-purpose Agent orchestration framework;
- CUT mutation, post-consumption revision, reopening or version evolution;
- `partially_accepted`, `needs_clarification` or a global partial-consumption state;
- AI-PM management of internal cognition-service processing progress.

## 14. Open items before implementation

The behavioral decisions above are Owner-confirmed. The following protocol bindings remain intentionally TBD; the protocol must remain Proposed until they are resolved:

1. Transport and endpoint definitions for reservation, submission, callback and Task creation.
2. Service authentication, caller identity and authorization scopes.
3. Exact request/response/callback schemas, required fields, nullability and error envelope.
4. Canonical CUT payload serialization and SHA-256 digest input.
5. UUID wire format, reservation expiry and reservation recovery semantics.
6. Submission and callback acknowledgement schemas.
7. Callback retry/backoff policy, delivery retention and operational alerting.
8. Payload size limits, rate/concurrency limits and timeout budgets for network operations (not for domain processing duration).
9. Service-local durable request/outbox/inbox implementation and retention policy.
10. Exact service-local `todo.md` layout and repair procedure.
11. Conformance scenarios and provider/consumer contract tests.
12. Reconciliation of each domain's current implementation/storage baseline with the Markdown/Git authority requirement, including any migration needed before `accepted` can be reported.

No implementation may guess these details from this baseline.

## 15. AMP-1 — CUT payload 内容模型 V1（冻结，2026-12-28，DEV-决策-034 D34-4）

> **状态：FROZEN V1.0（Owner 2026-12-28 依据 DEV-决策-034 D34-4 按设计候选 V0.2 §4 候选文本 + AMP-MINOR 1–4 补齐冻结）。** 本节只定义跨边界 CUT payload 的内容模型；线路字段、端点、鉴权、幂等与回调以三份边界协议（PC 0.1.1 / ProjC 0.1.0 / KB 0.1.1）为准，本节不改其既有语义。KB / PC / ProjC 收到 CUT 后的域内处理彼此独立（CUT 基线 §2、DEV-决策-034 D34-1）。

### 15.1 编码、摘要与上限

1. `payload` 为 JSON 对象；规范化字节序列 = RFC 8785 JCS；`payload_digest` = `sha256:` + SHA-256(JCS 字节) 的 64 位小写十六进制（与 PC 0.1.1 §5.6 同一 profile，三服务共用同一摘要）。
2. 上限：JCS 字节 ≤ 1 MiB；`title` ≤ 200 字符；`summary` ≤ 1000 字符；`statement`/`rationale` 为 Markdown 文本。
3. 标识符与时间戳一律为字符串（UUID 为小写连字符形式；时间为 RFC 3339 UTC，毫秒精度）；数值仅用于 `line_start`/`line_end`。
4. 未列入本节的顶层字段在 V1 中为保留扩展位，消费者不得依赖其语义；对未定义字段的拒绝/忽略策略由各服务按自身边界协议与 schema 校验执行，但不得把未知合法扩展字段当作领域决策依据。
5. `payload` 在 AI-PM 确认冻结时确定并不再变更；`frozen_at` 由 AI-PM 在 confirm 冻结时写入，与 `frozen_payload` 一致。

### 15.2 字段集（必填/可选）

| 字段 | 必填 | 类型 / 取值 | 说明 |
|---|---|---|---|
| `cut_id` | 必填 | UUID 字符串 | 与 `cognition.cut.id` 同一值；跨边界 CUT 身份 |
| `tenant_id` | 必填 | 不透明字符串 | 线路信封的 `tenant_id` 为**传输权威**；payload 内 `tenant_id` 仅作内容留痕，AI-PM 提交前与冻结前校验二者相等，不等则不提交/不冻结 |
| `title` | 必填 | 字符串（≤ 200 字符） | CUT 标题 |
| `summary` | 必填 | 字符串（≤ 1000 字符） | 摘要 |
| `statement` | 必填 | Markdown 字符串（非空） | 待吸收/评估的认知陈述正文 |
| `rationale` | 可选 | Markdown 字符串 | 为什么值得更新 |
| `source` | 必填 | 对象 `{kind, ref}` | `kind ∈ {source_analysis, conversation, task, human, discovery, engineering}`；`ref` 为来源引用对象（如 `{task_id, execution_id}`、`{conversation_id}` 等，随 kind 语义由产生方与消费方约定） |
| `evidence` | 必填 | 数组（可为空数组） | 证据条目；字段见 §15.3。无证据的主张必须标注为「推断/待确认」，不得冒充证据 |
| `relations` | 可选 | 对象 `{requirements?, tasks?, cuts?}` | `requirements`：requirement id 字符串数组；`tasks`：task id 字符串数组；`cuts`：`[{relation, cut_id}]`，`relation ∈ {related_to, depends_on, supersedes, derived_from}`，禁止 `cut_id` 等于自身 `cut_id` |
| `created_at` | 必填 | RFC 3339 字符串 | 草案创建时间 |
| `frozen_at` | 必填（冻结 payload） | RFC 3339 字符串 | AI-PM 确认冻结时间 |

**不进入跨边界 payload 的字段（AMP-MINOR 1）**：`created_by` / `confirmed_by` / 确认记录归 AI-PM 本地（`cognition.cut`），不跨服务暴露；CUT 确认不迁移人类权限，不得借 payload 冒充人类决策主体。

### 15.3 `evidence[]` 条目

1. `kind` 必填，枚举：`repo_file` / `repo_commit` / `requirement` / `task` / `conversation` / `doc`（与 `cognition.cut_evidence.kind` CHECK 一致）。
2. `repo_file` 必填：`repo`（repo 标识）、`commit`（完整 OID，`sha1:`/`sha256:` 前缀）、`path`、`line_start`、`line_end`（1-based 闭区间，`line_start ≤ line_end`）；`quote_sha256` 可选，格式 `sha256:<64 位小写十六进制>`。
3. `repo_commit` 必填：`repo`、`commit`；可带 `path`/行范围。
4. `requirement` / `task` / `conversation` / `doc`：必填 `kind` 与对应引用标识（`ref` 或 kind 对应 id 字段）；不得虚构引用。
5. **命名映射（AMP-MINOR 4）**：payload `evidence.repo` / `evidence.commit` 分别对应库表 `repo_id` / `commit_sha`；`frozen_at` 由 AI-PM 写入；`quote_sha256` 规范化口径如下。
6. **`quote_sha256` 规范化（消除 CRLF 假 mismatch）**：以 `git show <commit>:<path>` 的 **blob 原始字节**为准，按 `\n`（0x0A）切行，**行尾换行符不计入行文本**（`\r` 保留在 blob 原始字节中，不做 CRLF→LF 归一，不 trim 首尾空白）；`quote_sha256` = 将 `line_start..=line_end` 各行按 `\n` 连接（**不含末尾换行**）所得字节的 SHA-256 十六进制小写。规范化口径随 golden vectors 固化（`DEV-TASK-181` WP-C）。

### 15.4 `source.kind` 与基线来源映射（AMP-MINOR 3）

| `source.kind` | 基线 §3.1 来源对应 |
|---|---|
| `source_analysis` | 「Task 执行完成验收」来源的认知分析子类型 |
| `discovery` | 「engineering discoveries」（工程发现） |
| `conversation` | 「对话」 |
| `task` | 「Task」 |
| `human` | 「人工」 |
| `engineering` | 「重要技术环境变化」 |

本映射在 AMP-1 显式声明；扩展或重命名须走 CUT 基线修订，不得当作基线已冻结枚举之外的私有取值。

### 15.5 与三服务边界的关系

- KB / PC / ProjC 对 payload 的域内处理彼此独立（KB 知识吸收与文档、PC 产品认知与锚点、ProjC 项目认知与 `project_id`）；三服务的 `accepted` 证据字段分别以 KB-CUT 0.1.1 / PC-CUT 0.1.1 / ProjC-CUT 0.1.0 为准。
- 三服务在实现域内处理时**必须**按本节校验 payload schema 与证据五态（`unverified`/`verified`/`mismatch`/`unverifiable`/`error`；`mismatch` 阻断、`unverified` 不得直接确认或引用为已核验事实，具体确认门规则以 AI-PM 设计基线为准）。
- KB 权威仓库 / ProjC 权威仓库建立前不得报告 `accepted`（各自协议守卫）。

## 16. Change history

- 2026-12-16 — V1 design baseline created from Owner-confirmed CUT lifecycle, three-domain independent consumption, UUID/ACK/callback idempotency, terminal outcomes, Git evidence and service-initiated Task/`todo.md` decisions.
- 2026-12-28 — **AMP-1 CUT payload 内容模型 V1.0 冻结**（DEV-决策-034 D34-2/D34-4）：新增 §15（编码/摘要/上限、字段集、`evidence[]`、`source.kind` 映射、与三服务边界关系）；依据设计候选 V0.2 §4 候选文本 + AMP-MINOR 1–4 补齐；不改三份边界协议既有线路语义；D34-1 确认三服务共用同一套 CUT 通信机制、差异仅在域内处理。Actor：Owner / 控制会话。
