# SEM 通信协议概览

- 状态：**说明性文档（2026-12-21）**；契约权威在仓库根的 `protocol/`，本文不定义、不修改任何契约
- 范围：SEM 参与的跨程序通信——AI-PM ↔ SEM、SEM ↔ Runner、运维台 ↔ SEM
- 相关基线：[执行边界：SEM、Runner、Harness 与 MCP](../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（负责人已确认）
- 核对基线：dev-ai-om `fb6115c4`；sem main `0f807ea`；window-runner main `d1b1628`；linux-runner main `e2f6703`

本文回答三个问题：SEM 相关的协议有哪几条、它们之间是什么关系；一次任务执行从头到尾经过哪些通信；每条协议现在是什么状态。需要精确的线路字段、模式、错误码时，一律以 `protocol/` 下的规范正文为准。

## 1. 协议清单与关系

```text
                  IVP-SEM-PLATFORM-001（Proposed / Draft 0.2）
  AI-PM  ◀──────────────────────────────────────────────────▶  SEM
                                                              │
              ┌───────────────────────────────────────────────┴──────────────┐
              │ IVP-SEM-RUNNER-IDENTITY-001（Approved v1.0.0）                 │
              │ IVP-SEM-RUNNER-DATA-001（Approved v1.0.0）                     │
              ▼                                                              ▼
      Windows Runner                                                    Linux Runner
```

| 协议 ID | 两端 | 解决什么问题 | 状态 | 规范正文 |
|---|---|---|---|---|
| **IVP-SEM-PLATFORM-001** | AI-PM ↔ SEM | AI-PM 向 SEM 提交执行消息、SEM 回报执行状态的契约 | **Proposed / Draft 0.2**（双边评审待完成，不构成实施授权） | [正文](../../protocol/IVP-SEM-PLATFORM-001.md) |
| **IVP-SEM-RUNNER-IDENTITY-001** | SEM ↔ Runner | Runner 一次性注册、挑战-应答持有证明、密钥轮换 | **Approved v1.0.0**（2026-12-21） | [正文](../../protocol/IVP-SEM-RUNNER-IDENTITY-001.md) |
| **IVP-SEM-RUNNER-DATA-001** | SEM ↔ Runner | 数据会话、心跳、资源上报、投递领取、回执、进程观测、release | **Approved v1.0.0**（2026-12-21） | [正文](../../protocol/IVP-SEM-RUNNER-DATA-001.md) |
| **IVP-SEM-OPS-001** | 运维台 ↔ SEM | 运维台对 SEM 的读/写操作面（运维人员视角） | 已批准 v0.2.0 | [正文](../../protocol/IVP-SEM-OPS-001.md) |

两条 Runner 通道是**同一信任根上的上下游关系**：身份通道先建立“这台机器是谁”并签发密钥；数据通道每次开会话时都要用身份通道的密钥做一次持有证明，此后会话绑定 `(computer_id, runner_id, key_version)`。密钥轮换后，绑定旧密钥版本的数据会话立即失效。

配套的辅助文档（均在 `protocol/`）：[状态机](../../protocol/SEM-RUNNER-STATE-MACHINES.md)、[错误码总表](../../protocol/SEM-RUNNER-ERROR-CODES.md)、[一致性测试规范（32 场景）](../../protocol/SEM-RUNNER-CONFORMANCE-TESTS.md)、[传输决策记录](../../protocol/SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md)。

## 2. 一次任务执行的完整通信链

```text
 ① 管理员签发一次性注册码 ─────────────▶ Computer 建立（admin CLI，带外交付）
 ② Runner 注册 redeem ────────────────▶ 身份通道：Ed25519 公钥登记，key_version=1
 ③ Runner 认证 challenge → verify ────▶ 身份通道：持有证明，换取 300s 身份断言
 ④ Runner 申请数据会话 ───────────────▶ 数据通道：PoP(purpose=data_session)，600s 会话
 ⑤ Runner 心跳 15s / 资源 60s ────────▶ 数据通道：SEM 据此判定派发资格
 ⑥ AI-PM 提交执行 ───────────────────▶ 平台通道（IVP-SEM-PLATFORM-001）
 ⑦ SEM 创建投递（D-1）─────────────▶ 队列 queued，选定 Computer
 ⑧ Runner 长轮询领取 ────────────────▶ delivered（首次绑定胜出，binding_epoch 固定）
 ⑨ Runner 本地持久落盘后回执 ────────▶ receipt_accepted（至少一次 → 幂等）
 ⑩ Runner 启动 Harness（taskId 引导）
 ⑪ Harness 经 idevance-mcp 取任务、交结果 ─▶ 业务内容不经过 SEM
 ⑫ Runner 上报观测 started/exited/uncertain ▶ 进程事实的唯一来源
 ⑬ 平台撤销 → release offer → Runner 停机并观测
```

要点：

- **①~⑤ 是基础设施身份与存活**，与任何具体任务无关，Runner 常驻后持续进行。
- **⑥~⑨ 是投递**：SEM 在单事务内完成“领取 + 绑定”，投递在被回执前以至少一次语义重发；回执证明的是“本地已持久接受”，不是“进程已启动”。
- **⑩~⑪ 是执行**：Runner 只传 `taskId` 与最少量的引导元数据，业务提示词与上下文由 Harness 自己通过 MCP 获取。
- **⑫~⑬ 是事实回报与管控**：SEM 只认 Runner 主动上报的进程观测；心跳中断、会话过期、连接断开都**不会**被推断为进程已退出。

## 3. 关键设计不变量

| 不变量 | 含义 | 违反后果 |
|---|---|---|
| **单一执行权** | 一个 Task 在任一时刻只有一个执行权威；SEM 不产生第二套 Task/Run 业务状态 | 双写状态、验收归属不清 |
| **C3 单槽** | 一台 Computer 同时最多一个活动或不确定的执行（V1） | 多任务并行修正案尚未由 provider 批准（见 DATA-001 §15） |
| **内容分离** | Runner 永不接收、解析或持久化业务 Task 内容；`prompt` 对 Runner 是不透明引导材料 | Runner 成为任务内容通道，违反执行边界 |
| **Fencing** | `binding_epoch` 随每条观测回传；过期纪元的消息一律 412 拒绝 | 旧执行的迟到消息篡改新执行状态 |
| **不确定即隔离** | 无法正面确认进程退出时上报 `uncertain`，冻结该 Runner 的新派发，等待运营处理 | 把“失联”误判为“已结束” |
| **观测是进程事实的唯一来源** | 心跳、资源、连接状态都不构成进程退出证据 | 同上 |
| **信任锚带外钉定** | Runner 钉定 SEM 服务公钥，所有 SEM 签名（挑战、断言、会话）先验签再信任；不采用首次信任 | 中间人冒充 SEM |
| **Fail-closed 门** | 通道默认 `disabled`；`internal-http` 是受控明文，`https` 需可信入口令牌 | 明文通道被误当成传输安全 |

## 4. 当前状态（截至 2026-12-21）

| 层面 | 状态 | 依据 |
|---|---|---|
| Runner 身份通道契约 | Approved v1.0.0，线路冻结于 `schema_version 1` | ID-1/ID-2 关门，[DEV-TASK-113](../开发/任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md) |
| Runner 数据通道契约 | Approved v1.0.0，线路冻结于 `schema_version 1` | DD-2/DD-3/DD-5 关门 |
| AI-PM ↔ SEM 平台通道 | **Proposed / Draft 0.2**，未冻结 | 双边评审待完成 |
| SEM 服务端 | 已部署；身份/数据端点与 D-1 投递创建均为 Existing/Verified | sem main `0f807ea` |
| Windows Runner 客户端 | 已合并、已部署、已对生产实例注册并持续心跳 | window-runner main `d1b1628` |
| Linux Runner 客户端 | 已合并、CI 全绿；守护进程尚未部署到目标主机 | linux-runner main `e2f6703` |
| 双边一致性 | 两平台核心场景 live 对打通过；负场景由确定性测试覆盖 | [一致性证据](../../result/DEV-TASK-113/LIVE-CONFORMANCE-2026-12-21.md) |
| Harness 自动启动 | **未启用**。`taskId` 引导的线路字段必须先写入协议才能实施（技术决策基线 TB-007）；相应 bootstrap 协议尚未在 `protocol/` 立项 | AGENTS.md §2、[技术决策基线登记册](../治理/技术-决策-基线-登记册.md) |
| AI-PM → SEM 派发桥 | 无证据表明已接通；投递目前不会由 AI-PM 自动产生 | — |
| TLS / 可信入口 | 负责人已延期至 SEM 2.0 之后；生产注册仍由独立门把守 | ID-3 |

当前运行现实：运维台 `/runners` 页可看到已注册 Runner 的实时六维状态（连接、存活、准入、容量、派发资格、进程注册状态），数据来源于数据通道的心跳与资源上报。未运行常驻循环的 Runner 会如实显示为离线/过期，不会被推断为其他状态。

## 5. 已知缺口与后续

- **AI-PM ↔ SEM 平台通道尚未批准**：这是“全自动派发→执行”闭环的第一道门。
- **Harness 引导协议未立项**：Runner 收到投递后自动启动 Harness 的线路契约需要先起草并登记到 `protocol/`（按[协议编写标准](../../protocol/PROTOCOL-AUTHORING-STANDARD.md)）；在此之前 Windows 面板只提供操作员手动启动。
- **多执行并行**：DATA-001 §15 的修正案为 Draft，provider 侧设计（资源上报 schema、预留生命周期、并发语义）尚未开始。
- **Linux 守护进程部署**、**ai-pm → SEM 派发桥接通**：实施项，非契约缺口。
- 协议注册表 `protocol/README.md` 中对 Windows/Linux 实施任务的描述仍是 2026-12-15 的状态，待随注册表下一轮更新刷新。

## 6. 去哪里找什么

| 需要 | 去处 |
|---|---|
| 某条协议的精确字段、模式、错误码、超时重试语义 | `protocol/` 对应规范正文（见 §1 表） |
| 新增或修改跨程序通信前的流程 | [AGENTS.md §1.3](../../AGENTS.md)、[协议编写标准](../../protocol/PROTOCOL-AUTHORING-STANDARD.md) |
| Runner 能做什么、不能做什么 | [执行边界](../认知/执行-边界-SEM-运行器-执行框架-MCP.md) |
| Runner 视角的协议清单、生命周期与两平台实现对照 | [Runner 通信协议概览](Runner-通信-协议-概览.md) |
| 协议是怎么对齐、实现、验证到今天这个状态的 | [DEV-TASK-113 任务契约](../开发/任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md)、[结果归档](../../result/DEV-TASK-113/README.md) |
| SEM 仓库自身的实现状态 | [SEM 项目登记](../开发/项目/sem.md) |
