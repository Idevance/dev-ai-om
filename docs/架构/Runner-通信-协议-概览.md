# Runner 通信协议概览

- 状态：**说明性文档（2026-12-21）**；契约权威在仓库根的 `protocol/`，本文不定义、不修改任何契约
- 范围：Runner（Windows / Linux）参与的跨程序通信——作为 SEM 协议的**消费方**，以及它与 Harness、MCP 的边界
- 相关文档：[SEM 通信协议概览](SEM-通信-协议-概览.md)（SEM 服务端视角）、[执行边界：SEM、Runner、Harness 与 MCP](../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（负责人已确认）
- 核对基线：dev-ai-om `fb6115c4`；window-runner main `d1b1628`；linux-runner main `e2f6703`

本文回答：Runner 要跟谁通信、按什么顺序、两边的实现各自走到哪一步、实现时必须遵守哪些客户端义务。需要精确字段与错误码时，以 `protocol/` 规范正文为准。

## 1. Runner 参与与不参与的协议

| 协议 | Runner 的角色 | 状态 | 规范正文 |
|---|---|---|---|
| **IVP-SEM-RUNNER-IDENTITY-001** | **消费方**：一次性注册、挑战-应答认证、密钥轮换 | Approved v1.0.0 | [正文](../../protocol/IVP-SEM-RUNNER-IDENTITY-001.md) |
| **IVP-SEM-RUNNER-DATA-001** | **消费方**：数据会话、心跳、资源上报、投递领取、回执、进程观测、release 停机 | Approved v1.0.0 | [正文](../../protocol/IVP-SEM-RUNNER-DATA-001.md) |
| **IVP-SEM-PLATFORM-001** | **不参与**——那是 AI-PM ↔ SEM 之间的通道（Proposed / Draft 0.2） | Proposed | [正文](../../protocol/IVP-SEM-PLATFORM-001.md) |
| **IVP-SEM-OPS-001** | **不参与**——运维台是人的操作面 | 已批准 v0.2.0 | [正文](../../protocol/IVP-SEM-OPS-001.md) |
| Harness 引导协议 | **尚未立项**：Runner 收到投递后自动启动 Harness 的线路契约（`taskId` 字段）必须先写入协议才能实施（TB-007） | 未立项 | 见[技术决策基线登记册](../治理/技术-决策-基线-登记册.md) |
| idevance-mcp | **Runner 只旁观**：启动 Harness 后由 Harness 自己经 MCP 取任务、交结果；Runner 不经手业务内容 | MCP 边界见[执行边界](../认知/执行-边界-SEM-运行器-执行框架-MCP.md) | [IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md) |

## 2. Runner 视角的生命周期

```text
 未注册
   │ ① 管理员签发一次性注册码（带外交付）
   ▼
 enroll（本地生成 Ed25519 密钥，公钥登记）────────▶ enrolled, key_version=1
   │ ② challenge → PoP verify
   ▼
 authenticated（300s 身份断言）
   │ ③ PoP(purpose=data_session)
   ▼
 data session（600s，绑定 key_version）
   │ ④ 常驻循环
   ├── 心跳 15s（supervisor 状态 / 准入门 / 槽位 / boot_id）
   ├── 资源上报 60s（CPU / 内存 / 磁盘 / 自身负载，Field 形状）
   ├── 长轮询 ──▶ 投递：本地持久落盘 → 回执 → （授权后）启动 Harness
   │              release：停止绑定进程 → 观测
   └── 观测上报 started / exited / uncertain（observation_id 幂等）
   │ ⑤ 密钥轮换（任意时刻）
   ▼
 key_version+1 ──▶ 旧密钥撤销；绑定旧版本的数据会话立即失效，需重新开会话
```

对 Runner 的硬性时序要求（细节见规范正文）：

- **先落盘，后回执**：投递必须先写入本地持久收件箱，再向 SEM 发回执——回执证明"已持久接受"，不是"已启动"。
- **观测带幂等 id**：重启后用同一个 `observation_id` 重发未确认观测；同 id 不同载荷会被 SEM 以 409 拒绝。
- **不确定就上报**：无法正面确认进程退出时必须报 `uncertain`（并接受随之而来的派发冻结），绝不把心跳中断、会话过期、超时当成进程退出证据。
- **验签先于信任**：挑战信封、身份断言、数据会话都带 SEM 服务密钥签名；Runner 必须先按带外钉定的公钥验签、再重建规范字节比对，然后才使用内容。
- **fail-closed**：`SESSION_REVOKED` 时停止一切数据操作等待运营处理；`SESSION_EXPIRED/UNKNOWN` 重开会话；未知错误码按协议级失败终止。

## 3. 两平台实现对照（2026-12-21）

两条实现共享同一套协议语义、状态机与加密测试向量（`runner-identity-crypto-v1.json` 在两仓库间 sha256 逐字节一致），仅平台层不同：

| 维度 | Windows（`Idevance/window-runner`） | Linux（`Idevance/linux-runner`） |
|---|---|---|
| 形态 | 单进程桌面常驻 Agent（.NET 10 + WPF，托盘驻留，登录自启） | systemd 守护进程（`smark-runner-daemon`，tokio 单线程） |
| 协议实现 | C#：`SemRunnerIdentityClient` / `SemRunnerDataClient` / `SemResidentLoop` | Rust：`src/sem_identity/` + `src/sem_data/`（复用同一套 transcript/JCS/加密模块） |
| 身份持久化 | DPAPI CurrentUser + 熵 + 重解析点检查（temp→原子替换） | 0700 目录 / 0600 文件，fsync 文件 + 目录后 rename |
| 进程遏制 | Job Object 两阶段启动（挂起→持久化证据→恢复） | cgroup / systemd scope（释放前验证为空） |
| 循环节拍 | 心跳 15 s / 资源 60 s / 长轮询（可配） | 心跳 15 s / 资源 60 s / 轮询 15 s |
| 投递收单 | DPAPI 收件箱（`.tmp` 残留即拒读）→ 回执 → 标记 | JSONL 日志（torn line 丢弃）→ 回执 → 收据日志 |
| 观测日志 | `SemFactJournal`（JSONL，同 id 重发） | `sem-data-observations.jsonl`（同 id 重发） |
| release 停机 | 匹配绑定→`StopActiveExecutionAsync`→观测 | `LoopHooks` 端口→本地 supervisor 停止→观测 |
| 启动 Harness | 操作员手动（"启动收到的投递"按钮；自动启动等 bootstrap 协议） | 未实现（同门禁，投递只收单不启动） |
| 测试 | 268 项确定性测试全绿 | CI 全绿（fmt/clippy/全量含共享向量） |
| 部署与注册 | 已部署并注册生产实例，心跳实况 | 代码就绪，守护进程尚未部署到目标主机 |

实现仓库的本地说明（构建/测试/运行）以各自仓库为准；协议语义以本页所列 `protocol/` 正文为准，两侧不得各自重新定义。

## 4. 客户端义务红线（实现与评审清单）

1. 私钥只存平台保护存储（DPAPI / root 属主文件），永不进日志、argv、环境变量或工作区文件。
2. 注册码只经 stdin / 密码框进入，不进 argv、日志、工单、截图。
3. SEM 服务公钥带外钉定；换 authority / key_id / 公钥即 fail-closed，不做首次信任。
4. 响应按 `deny_unknown_fields` 解析；未知错误码按非重试协议失败处理。
5. 心跳里 `accepting_work=false`、`draining=true` 必须如实反映本地准入门，不粉饰。
6. 缺失的资源指标保持"键不存在"，不得伪造为 0。
7. `uncertain` 上报后接受派发冻结，等待运营处理；Runner 不自行解冻。
8. Runner 凭据（SEM 身份密钥、数据会话）不得复用为 AI-PM `cpk_` 或 Harness 凭据；`cpk_` 密钥只允许出现在 Harness 的 MCP 配置中。
9. 不实现规范之外的"善意补齐"——例如自动重注册、自动接受新服务密钥、自动解冻隔离。

## 5. 当前状态与已知缺口（截至 2026-12-21）

| 项 | 状态 |
|---|---|
| 两侧协议客户端 | 已实现并合并 main；Windows 268 项测试、Linux CI 全绿 |
| 双边一致性 | 两平台核心场景 live 对打通过（负场景由确定性测试覆盖） |
| Windows 运行现实 | 已部署、已注册生产实例（key v2）、心跳 15 s 实况、登录自启已启用 |
| Linux 运行现实 | 守护进程未部署到目标主机（开放实施项） |
| 自动启动 Harness | 双侧均未实现——bootstrap 协议未立项（TB-007）；Windows 侧提供操作员手动启动 |
| AI-PM → SEM 派发桥 | 无证据表明已接通；投递目前不会由 AI-PM 自动产生 |
| live 对打抓到的实证 bug | `/data/sessions` 路由双前缀（已修复）——fake-handler 测试不可替代双边 live 验证的直接例证 |

证据：[DEV-TASK-113 任务契约](../开发/任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md)、[结果归档](../../result/DEV-TASK-113/README.md)、[双边 live 一致性证据](../../result/DEV-TASK-113/LIVE-CONFORMANCE-2026-12-21.md)。

## 6. 去哪里找什么

| 需要 | 去处 |
|---|---|
| 精确字段、模式、错误码、超时重试语义 | `protocol/` 两条 Runner 协议正文（见 §1） |
| 状态机全图（身份 / 会话 / 投递 / 执行） | [SEM-RUNNER-STATE-MACHINES](../../protocol/SEM-RUNNER-STATE-MACHINES.md) |
| 跨平台一致性场景矩阵（I-1…I-14 / D-1…D-18） | [SEM-RUNNER-CONFORMANCE-TESTS](../../protocol/SEM-RUNNER-CONFORMANCE-TESTS.md) |
| Runner 能做与不能做的边界 | [执行边界](../认知/执行-边界-SEM-运行器-执行框架-MCP.md) |
| SEM 服务端视角的协议全景 | [SEM 通信协议概览](SEM-通信-协议-概览.md) |
| 实现仓库的构建与运行说明 | `Idevance/window-runner`、`Idevance/linux-runner` 各自 README 与 AGENTS.md |
