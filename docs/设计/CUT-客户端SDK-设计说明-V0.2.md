# CUT 客户端 SDK 设计说明 V0.2（DEV-TASK-180 WP-A 设计候选 · 修订轮 1）

- 状态：**设计基线已接受（DESIGN BASELINE ACCEPTED，2026-12-28 Owner 接受；[DEV-决策-033](../../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) D33-2）**——经独立评审 DEV-REVIEW-149（APPROVE WITH CHANGES）修订轮 1 + DEV-REVIEW-150 定向复核 APPROVE（评审钉 blob `100ee243`；接受记录仅更新本状态头与变更历史，设计正文未变）；**不构成实现授权（WP-B 未授权）**
- 任务：DEV-TASK-180 WP-A（Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)）
- 日期：`2026-12-28`
- 目标仓库：`Idevance/congition`
- 配套协议记录：`protocol/IVP-AI-PM-KB-CUT-001.md`（**Approved 0.1.1**，2026-12-28 Owner 批准，本任务 WP-A 产出）；`protocol/IVP-AI-PM-PC-CUT-001.md`（Approved 0.1.1）；`protocol/IVP-AI-PM-PROJC-CUT-001.md`（Approved 0.1.0）；[CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（`IVP-AI-PM-COGNITION-CUT-001`，Proposed）
- 实读基线：`Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`；`Idevance/ai-pm` `origin/master@a47db0d5`（与 `05cbe10f` 间仅 PR #88 两个 `team_llm_catalog` 文件变化）；`Idevance/dev-ai-om` `main@e48f5358`（初稿起草时）；修订依据：`result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`

> 本文只覆盖 WP-A 的第 1 项（CUT 客户端 SDK 形态设计）。KB CUT 线路契约草案单独成文（`protocol/IVP-AI-PM-KB-CUT-001.md`）。本文不修改 PC 0.1.1 / ProjC 0.1.0 / CUT 基线语义。

## 1. 目的与范围

### 1.1 目标

为三服务（KB / PC / ProjC）的 CUT 线路提供**一份可被外部消费方（ai-pm）与 congition 内部共同使用**的客户端 SDK 形态：统一抽象「预留 → 提交 → 终态回调 → Task 请求」四条线路的请求构造、规范化/摘要、错误模型、幂等与重试封装，**不承载 CUT 生命周期权威**（权威仍在 AI-PM）。

### 1.2 范围内

- SDK crate 的位置、命名候选、依赖策略、公共 API 形态、模块划分；
- 传输抽象（`Transport` trait）与凭证抽象（`TokenProvider` trait）的边界；
- 三服务边界差异（service 字面量、路由后缀、回调证据字段、`ref_kind` 枚举）在 SDK 中的表达；
- 错误码 → SDK 行为（重试/不重试/诊断）映射；
- 幂等调用约束（reservation_key / request_uuid 持久化在调用方；ACK 未决期禁止新预留）；
- golden vectors 与一致性测试范围。

### 1.3 范围外

- KB 服务本体设计（kb-service 的设计与实现属 WP-D，先由 KB 服务设计任务/授权决定；本任务只交线路契约草案）；
- PC / ProjC 的域内处理（`CutDomainHandler` 接线属 WP-E；ProjC CUT 消费实现属 WP-C）；
- CUT payload 内容模型（跨边界议题 AMP-1，由 DEV-TASK-181 WP-A 设计候选随附，未冻结前 SDK 将 payload 视为不透明 JSON 对象）；
- AI-PM 侧分发编排、持久化与状态机（DEV-TASK-181）；
- 运行存储、部署拓扑、TLS 终止。

## 2. 现状与约束（2026-12-27/28 实读）

| 事实 | 位置 / 证据 |
|---|---|
| congition workspace 仅 4 个 crate：`cognition-fs` / `pc-catalog` / `pc-service` / `projc-service`；无 SDK/client crate，无 `kb-service` | `Cargo.toml` members（`congition@f8b748b`） |
| 工作区依赖纪律：**不引入 workspace 图之外的新外部 crate**；各 crate 自持手写 JSON/JCS/ULID/UUID 等（pc-service 手写 HTTP/1.1、json、jcs；projc-service 同款自持 jcs.rs/json.rs） | `crates/pc-service/Cargo.toml` 注释与依赖表；`crates/projc-service/Cargo.toml` 注释（"O-12 defers any domain-neutral extraction to a separate task"） |
| 工作区口径：edition 2024、`rust-version = 1.94`、`unsafe_code = "deny"` | `Cargo.toml` `[workspace.package]` / `[workspace.lints.rust]` |
| PC CUT 消费线已实现：`crates/pc-service/src/cut/{envelope,service,worker,outbox,taskreq,ratelimit}.rs`，HTTP 路由 `POST /v1/cut/reservations`、`POST /v1/cut/submissions` | `crates/pc-service/src/server.rs`；`src/lib.rs` 概述 §3 |
| PC 域决策为 seam（`CutDomainHandler`），V1 默认请求停留 `submitted` | `crates/pc-service/src/lib.rs` 边界声明；`src/cut/service.rs` |
| ProjC **无 CUT 消费**（`crates/projc-service/src/lib.rs` §4 仍保留「批准前不得写 CUT 消费代码」硬门注释——`IVP-AI-PM-PROJC-CUT-001` 批准于 2026-12-25，消费实现属 WP-C，注释更新随 WP-C 处理） | `crates/projc-service/src/lib.rs` §4 |
| ai-pm 侧：有 `reqwest 0.12`（native-tls）、`serde_json_canonicalizer 0.4.1`；已有通过 git 依赖钉 rev 消费外部协议 crate 的判例（`idevance-sem-protocol = { git = "https://github.com/Idevance/sem", rev = "7f1e5c0d89426f1b503b2c2506ebd2e1c22da69c" }`，`ai-pm/Cargo.toml:115`；注：同文件 `:95` 的 `2708cf7b` 是历史注释、不是当前钉定——DEV-REVIEW-149 SDK-MINOR-4 修正） | `ai-pm@a47db0d5` `Cargo.toml:112-115` |
| ai-pm 侧无任何 CUT 代码 / 无 cognition SDK client | DEV-TASK-181 登记核查（2026-12-27） |

由此得到的硬约束：

1. **线路语义只能来自协议记录**：SDK 只能实现 PC 0.1.1、ProjC 0.1.0 与 KB 草案（批准后）已经定义的字段/路由/错误码；不得发明共享回调端点、不得引入协议外状态。
2. **依赖纪律是最大设计约束**：SDK 如果直接依赖 `reqwest` / `serde_json` 等外部 crate，将破坏 congition 工作区纪律；如果完全不依赖，则需自持解析器/规范化器/摘要器（与既有 crate 的重复）。
3. **SDK 要被 ai-pm 消费**：ai-pm 是 Rust workspace（tokio + reqwest），其消费外部 crate 的既有方式是 git 依赖 + 固定 `rev`。SDK 的异步形态须能被 tokio 驱动。

## 3. 设计原则

1. **SDK 无状态、无权威**：不持久化 `reservation_key` / `request_uuid` / `source_request_id`；不判定 CUT 生命周期；不做「该发给哪个服务」的选择（目标服务由调用方（AI-PM）按 CUT 基线 §4 全量分发决定，SDK 只负责对一个 `ServiceKind` 发一次请求）。
2. **传输与凭证可插拔**：网络 I/O、Service JWT 获取由调用方注入（`Transport` / `TokenProvider`）；SDK 核心（类型、校验、JCS、摘要、错误映射、退避计算）零 I/O。
3. **幂等由调用方持有的身份 + SDK 安全重试**：同一 `reservation_key` / 同 UUID 同 payload 的重复提交是协议允许的幂等操作，SDK 可对其自动重试；任何非幂等语义不自动重试。
4. **错误不丢语义**：协议 §7 的 16 个错误码逐一映射到类型化 `CutError`，保留 `retryable` / `may_have_effect` 两个协议属性；未知错误码按不可重试处理并原样带回。
5. **版本门控显式**：`CONTRACT_VERSION = "1.0"`；收到 400 `VERSION_UNSUPPORTED` 不重试。
6. **与既有 crate 同构**：`cut-sdk` 保持零新外部依赖（延续工作区纪律），自持受限 JSON/JCS/SHA-256（与 `pc-service`/`projc-service` 各自自持的既有做法一致；跨 crate 共享提取按 O-12 属另一任务，不在本 SDK V1 内扩张）。

## 4. 关键设计决策

### D-1 crate 名称与位置

- 候选：`crates/cut-sdk`（package `cut-sdk`），新 workspace member。
- 理由：与 `cognition-fs` / `pc-catalog` / `pc-service` / `projc-service` 的 kebab 命名一致；不带 `congition-` 前缀，便于被 ai-pm 作为外部依赖引用；`cut-sdk` 表示「CUT 线路协议 SDK」，不含领域语义。
- 备选：`congition-cut-sdk`（更显式归属，package 名较长）。**推荐 `cut-sdk`**；最终命名交评审/Owner 确认（§10 Q-1）。

### D-2 依赖策略与模块切分（核心决策）

- 选项 A（全依赖）：`serde` + `serde_json` + `reqwest`。与 congition 工作区「零新外部 crate」纪律冲突；且 reqwest/TLS 对 congition 服务侧并不需要（服务侧已经有自己的 http.rs）。
- 选项 B（混合，**推荐**）：
  - `cut-sdk` = **协议核心**：类型、wire 校验、JCS 规范化 + SHA-256 摘要、错误模型、退避计算、`Transport`/`TokenProvider` trait；**依赖规则（DEV-REVIEW-149 SDK-MINOR-1 精确化）**：不引入 `Cargo.lock`/工作区版本钉之外的**新依赖节点**；直接声明已在工作区依赖图内且有版本钉的 crate（`sha2`/`getrandom`，以及 feature 仅在既有 `tokio` 上开启 `net` 等、不新增版本节点）沿用 `pc-service` 的既有先例（`pc-service/Cargo.toml` 注释「no new external crates beyond the workspace graph」+ `sha2`/`getrandom`/`tokio` feature 声明），在 WP-B 变更说明中列明；`Cargo.lock` 不新增外部 crate、既有版本不变；
  - **不内置 HTTP/TLS 实现**（可选 feature-gated 的、基于既有 `tokio` `net` 的最小明文 HTTP/1.1 transport，供内网无 TLS 联调，非唯一形态；TLS 终止属部署/调用方职责）——**Q-3 收敛结论**：不新增锁节点故可保留为联调可选项，不内置 TLS；
  - 调用方注入 `Transport`：ai-pm 用 reqwest 实现；congition 服务侧复用既有手写 HTTP 客户端（pc-service `http.rs`）或后续统一。
- 选项 C（零依赖 + 内置手写 HTTP）：与 `pc-service` 现状最像，但 SDK 若内置完整 HTTP 客户端（连接池/超时/TLS 占位），对 ai-pm 侧是重复造轮子。不推荐作为唯一形态。
- **推荐 B**。理由：既守工作区纪律，又让 ai-pm 用自己成熟的 HTTP 栈；SDK 的契约面（字段、JCS、错误、重试规则）成为唯一共享真相。

### D-3 规范化与摘要

- SDK 提供 `canonicalize(payload_json_bytes) -> Result<Vec<u8>, DigestError>` 与 `payload_digest(payload_json_bytes) -> Result<String, DigestError>`（`sha256:<64 位小写 hex>`）。
- 算法：RFC 8785 JCS，无域分离前缀（PC 0.1.1 §5.6 决策，三边界共用）；解析级拒绝：重复对象键、非有限数、未配对 surrogate、不可规范化输入、规范化字节 > 1 MiB。
- `payload` 的类型：**不透明 JSON 字节**（`&[u8]`）；不引入 payload 内容模型的 Rust 类型（AMP-1 未冻结；冻结后 SDK 也不应绑定内容模型——内容模型归 ai-pm）。
- 摘要由调用方（AI-PM）在用户确认冻结时算一次并对三服务提交同一值（协议 §5.6）；SDK 只提供函数，不缓存、不代算「最终摘要」。

### D-4 服务抽象

```rust
pub enum ServiceKind { Kb, Pc, Projc }

impl ServiceKind {
    pub const fn id(self) -> &'static str;              // "kb" | "pc" | "projc"
    pub const fn callback_path(self) -> &'static str;   // "/v1/cut/callbacks/kb" | ".../pc" | ".../projc"
    pub const fn task_request_path(self) -> &'static str; // "/v1/cut/task-requests/kb" | ...
}
pub const RESERVATIONS_PATH: &str = "/v1/cut/reservations";   // 三服务共用（各自 base url）
pub const SUBMISSIONS_PATH: &str  = "/v1/cut/submissions";    // 三服务共用
pub const CONTRACT_VERSION: &str  = "1.0";
```

- **基址是部署配置**：`ServiceEndpoints { kb: Url, pc: Url, projc: Url, ai_pm: Url }`，由调用方传入（D15-4：不得硬编码环境地址）。
- **受众字面量**（`<KB 服务受众>` 等）也是部署配置：`TokenProvider` 按 `audience` 取值，SDK 不内置字面量（协议 §14 Q-1 TBD）。
- KB 边界若最终评审改为统一端点，只需改变 `callback_path`/`task_request_path`（服务枚举不变）。

### D-5 认证抽象

```rust
pub trait TokenProvider {
    fn service_jwt(&self, audience: &str)
        -> impl core::future::Future<Output = Result<String, TokenError>> + Send;
}
```

- SDK 不实现 token 铸造/续期（TB-002/TB-004：token-service + Bootstrap；实现方接入平台 common-jwt）。
- 401 `AUTHENTICATION_FAILED`：**不自动循环重试**；SDK 返回 `CutError::AuthenticationFailed`，调用方按 SJA-03 一次性恢复（重新取 token）后由调用方决定是否重发（SDK 可提供 `with_reauth_retry: bool` 可选开关，默认关闭）。

### D-6 幂等与自动重试封装

- **身份由调用方生成并持久化后传入**：`reservation_key`（每 `(CUT, ServiceKind)` 唯一，UUIDv4）、`request_uuid`（服务返回）、`source_request_id`（服务自生成、首次发送前持久化）。SDK 可提供 `uuid_v4()` 辅助函数（`getrandom` 已在工作区图内），但**绝不代持久化**。
- 自动重试仅限协议定义的幂等操作：
  - `reserve(kind, ReserveRequest{reservation_key, tenant_id})`：同 key 重放安全 → 网络错误/超时/5xx（`SERVICE_UNAVAILABLE`、`INTERNAL_ERROR`）/`RATE_LIMITED` 可自动重试；
  - `submit(kind, SubmitRequest{request_uuid, tenant_id, payload_digest, payload})`：同 UUID 同 payload 重交安全 → 同上可自动重试；
  - **非幂等语义不自动重试**：见 §7 错误映射表。
- **ACK 未决期约束（PC 0.1.1 §8.2 / F-7）**：`submit` 重试耗尽仍未知成败时，SDK 返回 `CutError::Uncertain`（`may_have_effect = true`），并**要求调用方保持同一 `request_uuid` + 同 payload 继续重交**；SDK 文档与类型注释明示：此时不得为同一 CUT 发起新预留（调用方责任，SDK 不持状态故不强制）。
- **未决恢复键按操作区分（DEV-REVIEW-149 SDK-MINOR-2）**：`reserve` 未决（响应/ACK 丢失、调用方尚未持有 `request_uuid`）→ **同一 `reservation_key` 重放**（KB §8.1/PC §8.1），拿到同一 `request_uuid` 或 `RESERVATION_KEY_CONFLICT`（异租户同 key）；`submit` 未决 → 同一 `request_uuid` + 同 payload 重交。SDK 的 `Uncertain` 附带 `operation: Reserve | Submit` 供调用方选择正确恢复键。
- `RetryPolicy`（调用方配置，SDK 给默认值起草）：初始 500 ms、×2、封顶 30 s、±20% 抖动；默认最大尝试次数：`reserve` 3 次、`submit` 3 次；`RATE_LIMITED` 优先按 `Retry-After`；整体请求超时按协议 §8.5（连接 5 s；预留 15 s；提交 60 s；回调 30 s；Task 30 s）。
- **回调重投**（服务→AI-PM）：退避参数已在协议 §8.3 冻结（60 s ±20% ×2 封顶 30 min、无上限、仅 ACK 停）；SDK 提供 `callback_backoff(attempt) -> Duration` 纯函数与单次 `send_callback`，持久化 outbox 仍由服务自己拥有（pc-service `cut/outbox.rs` 已实现；SDK 不重复实现 outbox）。

### D-7 错误模型

```rust
pub struct CutError {
    pub kind: CutErrorKind,        // 见 §7 表（含 Unknown）
    pub status: Option<u16>,       // HTTP 状态（传输层错误为 None）
    pub message: String,           // 服务端 error.message 原文（截断保护）
    pub retryable: bool,           // 协议 error.retryable；未知码按 false
    pub may_have_effect: bool,     // 见 §7
    pub correlation_id: Option<String>,
}
pub enum CutErrorKind {
    AuthenticationFailed, AuthorizationDenied, ValidationFailed, PayloadTooLarge,
    PayloadDigestMismatch, ReservationNotFound, ReservationExpired, ReservationKeyConflict,
    IdempotencyConflict, TaskRequestConflict, VersionUnsupported, RateLimited,
    CallbackConflict, CallbackUnknownRequest, InternalError, ServiceUnavailable,
    Transport(TransportKind),      // Connect / Timeout / Io
    MalformedResponse,             // 响应不可解析/缺必填字段
    Unknown { code: String },
}
```

- 响应未知字段必须容忍；响应缺少必填字段 → `MalformedResponse`（不重试，诊断）。
- 错误响应解析：`{"error":{"code","message","retryable"}}`。

### D-8 版本与兼容

- `CONTRACT_VERSION = "1.0"` 随每个请求体发送；收到 `VERSION_UNSUPPORTED` 原样返回（不重试、不协商）。
- SDK 版本（SemVer）独立于 `contract_version`；SDK 0.x 仅支持 `contract_version = "1.0"`。

### D-9 可观测性

- `X-Correlation-Id`：SDK 缺省生成 UUIDv4 并随请求发送；响应回显写入 `CutError.correlation_id` / 成功结果结构；调用方也可显式传入（`RequestContext { correlation_id: Option<String> }`）。
- SDK 不内建日志框架输出；通过 `Transport` 或调用方回传 hook 让调用方记录（避免引入 log crate）。

### D-10 分发形态（ai-pm 如何消费）

- 判例：ai-pm 通过 `git = "https://github.com/Idevance/congition"` + 固定 `rev` 的依赖消费（对齐 `idevance-sem-protocol` 的既有做法）。
- 备选：`path` 依赖（同机 monorepo 开发）/ 发布到内部 registry（当前不存在）。
- **推荐**：git 依赖 + 固定 `rev`；版本更新与协议冻结同步（每次协议版本变化在 dev-ai-om 记录并更新 `rev`）。
- MSRV：SDK 跟随工作区 `rust-version = 1.94`；ai-pm 当前工具链版本需在 WP-B 前核验（§10 Q-5）。

## 5. 公共 API 草案（Rust 观感示意；最终签名以实现评审为准）

```rust
pub mod cut_sdk {
    pub mod service;    // ServiceKind, 路由常量, CONTRACT_VERSION
    pub mod wire;       // 请求/响应结构 + serde-free 编解码（与 JSON AST）
    pub mod digest;     // canonicalize / payload_digest
    pub mod error;      // CutError / CutErrorKind
    pub mod transport;  // Transport / HttpRequest / HttpResponse / TransportError
    pub mod token;      // TokenProvider / TokenError
    pub mod client;     // CutClient（reserve / submit / send_callback / send_task_request）
    pub mod retry;      // RetryPolicy / callback_backoff
    pub mod conformance;// 共享一致性场景（见 §8）
}
```

`CutClient` 面（AI-PM 侧主要用前两方法；服务侧用后两方法）：

```rust
pub struct CutClient<T: Transport, K: TokenProvider> { /* transport, tokens, endpoints, retry_policy */ }

impl<T: Transport, K: TokenProvider> CutClient<T, K> {
    pub fn new(endpoints: ServiceEndpoints, transport: T, tokens: K, retry: RetryPolicy) -> Self;

    // AI-PM → 服务
    pub async fn reserve(&self, kind: ServiceKind, tenant_id: &str,
                         reservation_key: &str) -> Result<Reservation, CutError>;
    pub async fn submit(&self, kind: ServiceKind, request_uuid: &str, tenant_id: &str,
                        payload_digest: &str, payload_json: &[u8]) -> Result<SubmitAck, CutError>;

    // 服务 → AI-PM
    pub async fn send_callback(&self, cb: &CallbackPayload) -> Result<CallbackAck, CutError>;
    pub async fn send_task_request(&self, tr: &TaskRequestPayload) -> Result<TaskRequestAck, CutError>;
}
```

关键数据形态（字段以协议为准，此处只示语义）：

```rust
pub struct Reservation { pub request_uuid: String, pub service: String, pub expires_at: String }
pub enum SubmitState { Submitted, Accepted, Discarded, Failed }
pub struct SubmitAck {
    pub request_uuid: String,
    pub state: SubmitState,
    pub payload_digest: String,
    pub received_at: String,
    pub terminal: Option<TerminalSummary>,
}
pub enum Outcome { Accepted, Discarded, Failed }
pub enum CallbackEvidence {               // 按 ServiceKind 变化的证据体
    Kb     { git_commit_sha: String, changed_paths: Vec<String>, paths_truncated: bool },
    Pc     { git_commit_sha: String, anchor_kind: String, anchor_id: String,
             changed_paths: Vec<String>, paths_truncated: bool },
    Projc  { git_commit_sha: String, project_id: String,
             changed_paths: Vec<String>, paths_truncated: bool },
}
// outcome 与证据/原因在类型级互斥（DEV-REVIEW-149 SDK-MINOR-3）：
pub enum CallbackOutcome {
    Accepted { evidence: CallbackEvidence },   // 缺 evidence 不可构造/序列化
    Discarded { reason: String },
    Failed { reason: String },
}
pub struct CallbackPayload { pub service: ServiceKind, pub request_uuid: String,
                             pub outcome: CallbackOutcome, pub decided_at: String }
pub struct TaskRequestPayload { pub service: ServiceKind, pub source_request_id: String, pub tenant_id: String,
                                pub source_cut_id: Option<String>, pub purpose: String, pub title: String,
                                pub description: String, pub related_refs: Vec<Ref> }
```

- `CallbackEvidence` 的变体把 §6 的差异做成类型级约束（错带 `anchor_kind` 在序列化层就不可能发生）；`CallbackOutcome` 把「`accepted` 必带且只带证据、`discarded`/`failed` 必带 `reason` 且不得带证据」固化到类型与构造函数，WP-B 不得退化为可自由组合的平铺结构。
- `related_refs[].ref_kind` 按服务校验（KB: `cut`/`kb_document`；PC: `cut`/`proposal`/`pc_object`；ProjC: `cut`/`proposal`/`projc_object`/`projc_relationship`）。

## 6. 三服务边界差异矩阵（SDK 需表达的全部差异）

| 维度 | KB（草案 0.1.1） | PC（Approved 0.1.1） | ProjC（Approved 0.1.0） |
|---|---|---|---|
| `service` 字面量 | `kb` | `pc` | `projc` |
| 回调路由 | `/v1/cut/callbacks/kb` | `/v1/cut/callbacks/pc` | `/v1/cut/callbacks/projc` |
| Task 请求路由 | `/v1/cut/task-requests/kb` | `/v1/cut/task-requests/pc` | `/v1/cut/task-requests/projc` |
| `accepted` 证据字段 | `git_commit_sha`、`changed_paths`、`paths_truncated` | 同左 + `anchor_kind`、`anchor_id` | 同左 + `project_id` |
| Task `ref_kind` 枚举 | `cut`、`kb_document` | `cut`、`proposal`、`pc_object` | `cut`、`proposal`、`projc_object`、`projc_relationship` |
| Task 可选范围字段 | 无 | `product_id`（可选） | `project_id`（可选） |
| 协议状态 | Draft 0.1.1（本任务 WP-A，已按 DEV-REVIEW-149 修订） | Approved 0.1.1（Active 待 §13 ②–④） | Approved 0.1.0（Active 待实现） |
| 预留/提交路由 | `/v1/cut/reservations`、`/v1/cut/submissions`（三服务同形） | 同左 | 同左 |

## 7. 错误码 → SDK 行为映射（错误码集与 PC 0.1.1 §7 一致，共 16 个规范码）

| 错误码 | HTTP | `retryable` | `may_have_effect` | SDK 自动重试？ | 调用方动作 |
|---|---|---:|---:|---|---|
| `AUTHENTICATION_FAILED` | 401 | 换凭据后可 | 否 | 否（可选 `reauth_retry` 一次性） | 重取 Service JWT |
| `AUTHORIZATION_DENIED` | 403 | 否 | 否 | 否 | 修正配置 |
| `VALIDATION_FAILED` | 400 | 修正后可 | 否 | 否 | 修正请求（含未知字段/类型错）；回调收到 400 属确定性拒绝 → 停止自动重发并告警（KB 0.1.1 §8.3） |
| `PAYLOAD_TOO_LARGE` | 413 | 否 | 否 | 否 | 缩减内容 |
| `PAYLOAD_DIGEST_MISMATCH` | 400 | 否 | 否 | 否 | 停止重交；回报 AI-PM |
| `RESERVATION_NOT_FOUND` | 404 | 否 | 否 | 否 | 重新预留（新 key） |
| `RESERVATION_EXPIRED` | 410 | 否 | 否 | 否 | 重新预留（新 key / 新 UUID） |
| `RESERVATION_KEY_CONFLICT` | 409 | 否 | 否 | 否 | 停止复用该 key |
| `IDEMPOTENCY_CONFLICT` | 409 | 否 | 原请求已生效 | 否 | 绝不覆盖；内部处置 |
| `TASK_REQUEST_CONFLICT` | 409 | 否 | 原请求已生效 | 否 | 绝不覆盖；内部处置 |
| `VERSION_UNSUPPORTED` | 400 | 否 | 否 | 否 | 升级 `contract_version` |
| `RATE_LIMITED` | 429 | 是 | 否 | 是（按 `Retry-After`） | 退避 |
| `CALLBACK_CONFLICT` | 409 | 否 | 已有记录 | 否（停止重发 → 告警） | 诊断 |
| `CALLBACK_UNKNOWN_REQUEST` | 404 | 否 | 否 | 否（停止重发 → 告警） | 诊断 |
| `INTERNAL_ERROR` | 500 | 谨慎 | 未定义 | 仅幂等操作（reserve/submit 重交） | 幂等重试，否则上报 |
| `SERVICE_UNAVAILABLE` | 503 | 是 | 否 | 是（退避） | 退避重试 |
| 传输错误（connect/timeout/Io） | — | 是 | 未知 | 仅幂等操作重试；耗尽返回 `Uncertain` | `reserve`：同 `reservation_key` 重放；`submit`：同 `request_uuid` + 同 payload 重交 |
| 未知错误码 / `MalformedResponse` | 任意 | 按不可重试处理 | 未知 | 否 | 原样记录、上报 |

## 8. 一致性与测试范围（WP-B 验收基线）

1. **JCS + 摘要 golden vectors**：与 PC 0.1.1 §5.6 同一向量集（空对象、键排序、Unicode（BMP 外与控制字符）、数值边界（-0、大指数）、重复键拒绝、非有限数拒绝、1 MiB 边界、digest 比对正反例），跨语言逐字节一致；`cut-sdk` 测试内携带 vectors，`pc-service` 与 SDK 共用同一组期望值。
2. **协议一致性场景**：`cut-sdk::conformance` 提供可复用的场景清单（对应 PC 0.1.1 §12 C-1…C-25、ProjC C-1…C-27、KB 0.1.1 C-1…C-33），通过 `Transport` 测试替身（内存 mock）驱动 `CutClient` 断言请求形状/重试次数/错误映射。
3. **多服务差异测试**：同一 `CutClient` 对 `ServiceKind::{Kb,Pc,Projc}` 分别断言：路由、`service` 字面量、`CallbackEvidence`/`CallbackOutcome` 序列化变体与互斥（非 accepted 带证据、accepted 缺证据均不可构造）、`ref_kind` 校验。
4. **未决恢复键测试**：`reserve` 超时耗尽 → `Uncertain{operation:Reserve}` 且同 `reservation_key` 重放；`submit` 超时耗尽 → `Uncertain{operation:Submit}` 且同 `request_uuid`+同 payload 重交；ACK 未决不发起新预留（文档约束测试）。
5. **重试行为测试**（可注入时钟/无真实等待）：`RATE_LIMITED` 遵守 `Retry-After`；`SERVICE_UNAVAILABLE` 退避序列；非幂等错误不重试；幂等耗尽后返回 `Uncertain`。
6. **契约面消费测试（可选）**：与 `pc-service` 现有 CUT 服务端测试对接（若不在同一测试进程，则由 WP-B 提供 conformance harness 说明）。

## 9. 与任务 WP-B 验收的映射

| 本文决策 | WP-B 验收点 |
|---|---|
| D-2 模块切分 / 零新外部依赖 | workspace `Cargo.lock` 不新增外部 crate；`cargo test --workspace` + `cargo fmt --check` + `clippy` 过 |
| D-3 规范化与摘要 | golden vectors 全绿；1 MiB 边界拒绝 |
| D-4/D-5 服务抽象与鉴权 | 三服务路由/字面量/受众参数断言；`TokenProvider` seam |
| D-6 幂等/重试 | 重试策略与 `Uncertain` 语义测试 |
| D-7 错误模型 | 16 码 + 未知码 + 传输错映射测试 |
| D-10 分发 | ai-pm 侧以固定 `rev` 依赖可编译（联调在 DEV-TASK-181 WP-B） |

## 10. 未决问题（交独立评审 / Owner）

| ID | 问题 | 建议 / 推荐 | 阻塞 |
|---|---|---|---:|
| Q-1 | crate 命名 `cut-sdk` vs `congition-cut-sdk` | 推荐 `cut-sdk` | 否 |
| Q-2 | 依赖纪律：SDK 是否允许 `serde`/`serde_json` 例外（可减少手写解析器重复） | **评审后收敛（DEV-REVIEW-149）**：维持「不引入 `Cargo.lock`/工作区版本钉之外的新依赖节点」（D-2 精确化表述）；不引入 `serde`/`serde_json` 新节点；解析器复用既有自持模式；跨 crate JSON/JCS 提取仍归 O-12（Q-9） | 已收敛（WP-B 变更说明列明图内已有依赖） |
| Q-3 | 是否内置最小 HTTP/1.1 transport（基于 tokio `net`，无 TLS） | **评审后收敛**：不内置为唯一形态；feature-gated 明文 tokio `net` transport 不新增锁节点（`pc-service` 已有先例），可保留为联调可选项；不内置 TLS | 已收敛 |
| Q-4 | ai-pm 消费 SDK 的方式（git 依赖固定 `rev` / path / registry） | 推荐 git 依赖固定 `rev`（`idevance-sem-protocol` 判例；当前 rev `7f1e5c0d…`）；WP-B 合入后把 rev 钉到含 SDK 的 congition 合并 SHA，并在 ai-pm `Cargo.toml` 注释同步正确 SHA | WP-B 前 |
| Q-5 | MSRV 兼容：`cut-sdk` 跟随 1.94 是否满足 ai-pm 工具链 | **评审后基本关闭**：ai-pm 无 `rust-toolchain(.toml)`/`rust-version` 钉（实测），CI 用 `dtolnay/rust-toolchain@stable`；edition 2024 需 Rust ≥1.85，无已知阻塞；WP-B 记录当时 stable 版本即可 | 已收敛（WP-B 记录版本） |
| Q-6 | `reserve`/`submit` 自动重试默认参数（±抖动、上限） | 建议 500 ms 起、×2、封顶 30 s、3 次；**注意**：3 次是 SDK 内部预算，不豁免协议「同 UUID 重交直至 ACK」的调用方责任；未决恢复键按操作区分（D-6） | 否 |
| Q-7 | KB 边界线路最终形态（按分侧 `/kb` 路由假设；若 KB-CUT 协议批准时改为统一端点） | 随 KB-CUT 0.1.1 Owner 批准（维持分侧 `/kb`，与 PC/ProjC 一致）；若未来统一再改路径常量 | KB-CUT 批准时 |
| Q-8 | 是否在 `cut-sdk` 内建 outbox 辅助（服务侧回调重投） | 推荐不建（pc-service 已有 outbox；SDK 只给退避纯函数） | 否 |
| Q-9 | 跨 crate 重复手写 JSON/JCS 是否提取共享 crate | O-12 已明示属另一任务；本 SDK 不扩张 | 否 |

## 11. 变更历史

| 版本 | 日期 | 变更 | 状态 |
|---|---|---|---|
| V0.1 | 2026-12-28 | 初始设计候选（DEV-TASK-180 WP-A）：SDK 形态、依赖策略（选项 B）、服务/传输/凭证抽象、错误映射、幂等重试、测试范围、未决问题 | Draft；经独立评审 DEV-REVIEW-149（APPROVE WITH CHANGES，0 MAJOR / 5 MINOR；原文件 `CUT-客户端SDK-设计说明-V0.1.md` 已被本版取代） |
| V0.2 | 2026-12-28 | 按 DEV-REVIEW-149 修订轮 1：① SDK-MINOR-1——D-2 依赖规则改为「不引入 `Cargo.lock`/版本钉之外的新依赖节点；图内已有版本钉 crate（sha2/getrandom/tokio feature）沿用先例」，Q-2/Q-3 收敛；② SDK-MINOR-2——D-6/§7 明确未决恢复键按操作区分（reserve 同 `reservation_key`、submit 同 `request_uuid`+同 payload），`Uncertain` 附 `operation`；③ SDK-MINOR-3——`CallbackOutcome` 枚举在类型级固化 outcome 与证据/原因互斥；④ SDK-MINOR-4——sem 依赖 rev 更正为 `7f1e5c0d…`（`ai-pm/Cargo.toml:115`），删去误引的历史注释 SHA；⑤ SDK-MINOR-5——Q-5 关闭（ai-pm CI stable、无工具链钉）；⑥ 更新 KB-CUT 配套版本 0.1.1 与 C 清单引用 C-1…C-33；⑦ §8 增未决恢复键与 CallbackOutcome 互斥测试 | Draft；修订轮 1 完成，经 DEV-REVIEW-150 定向复核 APPROVE（2026-12-28，首轮 5 项 MINOR 全部 CLOSED） |
| — | 2026-12-28 | **Owner 接受为设计基线：DESIGN BASELINE ACCEPTED**（DEV-REVIEW-149 修订轮 1 + DEV-REVIEW-150 定向复核 APPROVE；本行仅记录状态转正，设计正文未变） | 设计基线已接受（DEV-决策-033 D33-2）；**不构成实现授权**（WP-B 未授权） |