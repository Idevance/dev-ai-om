# IVP-SEM-RUNNER-INSTALL-001 — SEM ↔ Runner 安装命令通道（Harness 运行时初始安装与注册）

- 状态：**已批准（Approved）**（v0.1.0 Owner 2026-12-24 批准：OC-1…OC-5 确认、F-1 修复方向确认；v0.2.0 Owner 2026-12-24 批准合并 DEV-TASK-138 增量提案（blob `54e9dcb6`）：OC-138-1…5 确认——固定引导提示词边界合法化、隔离保证、LLM 自装为主+字段化 fallback+headless 授权、setup_ticket cpk_ 自拉取+三处偏差逐处批准、盘点自动上报+引导 ops 确认后发；**v0.2.1 Owner 2026-12-24 批准合并** DEV-TASK-135 修复轮增量提案（blob `199af1fe`，依据 DEV-REVIEW-142 F-1② + 定向复核 + 残余复核提案核对无不符）：reason_code 注册表新增 `download_failed` @ download、仅 `harness_install`，additive。已批准≠生产启用授权：实现须独立授权任务，生产启用另授权（§13 ⑥））
- 版本：`0.2.1`
- 创建/更新日期：`2026-12-24`（0.1.0 批准 / 0.2.0 合并 / 0.2.1 合并）
- 提供方负责人：Idevance/sem（sem-server）
- 消费方负责人：Idevance/smark-window-runner、Idevance/smark-linux-runner
- 协议类型：API（命令/回报通道；Runner 发起 pull，与 data 通道同形态）
- 传输方式/绑定：HTTP POST + JSON；复用 [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md) 的网关、authority 与会话门
- 参与程序：sem-server、window-runner agent、linux-runner agent
- 规范机器可读模式：TBD-S1（定稿前随实现任务在 sem 仓库落 OpenAPI/JSON Schema，参照 DATA-001 先例）
- 身份前置：[IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md)（Runner 已 enrollment 链）
- 设计依据：[无人值守 MCP 初始安装设计候选 V0.1](../docs/认知/无人值守MCP初始安装-设计候选-2026-12-24.md)（DEV-TASK-133）
- 关系协议：[IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)（Approved 1.1.0——**本协议不改其任何冻结语义**）；[IVP-SEM-OPS-001](IVP-SEM-OPS-001.md)（ops 发起面增量归其 0.4.0 提案）；[IVP-RUNNER-DIST-001](IVP-RUNNER-DIST-001.md)（制品托管面）

## 1. 目的与边界

- 解决的问题：运维人员经 web ops 台发起，SEM 把**初始安装命令**（Harness 运行时下载/静默安装/MCP 注册信息写入/启动验证）受控下发给已 enrollment 的 Runner，Runner 在无人值守机器上执行并回报状态。
- 范围内：安装命令的投递/回执/进度/结果四端点、安装命令状态机、单槽与幂等规则、凭据字段 redaction 纪律、错误契约。**0.2.0 起**：`command_kind` 增 `harness_guidance`（固定引导提示词——harness 经其 LLM 自装 idevance MCP）/`harness_discovery`（Harness 盘点命令）+ discovery 上报端点（§5.7–§5.9）；guidance/discovery 与 `harness_install` 共用封套、状态机、单槽、redaction 纪律与全部不变量。
- 范围外（显式排除）：
  - Runner 自身二进制更新（DEV-TASK-132 另线；本协议 `command_kind` 预留 `runner_update` 值仅为共享通道的演进建议，**0.1.0 只定义 `harness_install`**）；
  - enrollment/身份/重注册（不变）；
  - AI-PM 业务 Task 语义（不变——安装状态是基础设施事实，永不映射业务事实）；
  - 制品托管本体（归 IVP-RUNNER-DIST-001；本协议只引用 `download_url` + 校验值）;
  - ops 台发起端点的线路定稿（归 IVP-SEM-OPS-001 增量提案）。
- 领域对象负责人：安装命令语义与状态机 = SEM；本地安装事务执行事实 = Runner；制品版本/命名语义 = 各 Harness 制品提供方仓库（现状 = 发布操作者手工收纳）；凭据值权威 = 平台（生成/存储），落点 = Harness MCP 配置（TB-013）。
- **内容分离（规范）**：安装命令不得携带业务 Task 内容；Runner 不得把安装通道当作通用命令执行面（无 shell 语义，字段化白名单——见 §5.1 字段封闭清单）。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 所有权 |
|---|---|---|---|
| SEM server | 提供方（命令铸造/投递/状态机/审计） | Idevance/sem | 安装命令行、状态机、单槽约束、审计 |
| Windows Runner | 消费方（本地安装事务执行者） | Idevance/smark-window-runner | 本地下载/安装/配置写入/验证事实、本地 journal |
| Linux Runner | 消费方 | Idevance/smark-linux-runner | 同上 |
| ops 操作员（经 IVP-SEM-OPS-001 面） | 发起授权人 | ai-pm-frontend 运维台 | 发起/重试/撤回的人工决定（operator=sub 入审计） |

信任规则：

1. 会话身份沿用 identity 协议：安装端点仅接受**活跃 Runner 的有效 data-channel 会话头**（同 `(computer_id, runner_id, key_version)` 绑定、同 fail-closed 门与中间件校验顺序）。本协议不引入新凭据体系；不重铸会话。
2. Runner 验证 SEM：与 DATA-001 §2 同规则（会话签发回执的 `sem_service` 签名校验信任锚不变）。
3. `command_id` 的持有不授予任何权限：每个端点校验命令归属会话 Runner；不匹配 → 404 `COMMAND_UNKNOWN`（无存在性 oracle）。
4. 传输门与 identity/data 通道相同（mode/authority/trusted-ingress token）；同样的「永不宣称传输安全已解决」声明。TLS trusted ingress 前的明文通道残留风险与 DATA-001 同级，由 Owner 既有独立门把守（设计候选 O-9）。
5. Runner 的 SEM 身份不得复用为 Harness 业务身份；凭据使用方是 Harness（经其 MCP 配置），Runner 仅在写配置步骤瞬时经手（设计候选 OC-4，Owner 确认前不得实施）。

## 3. 交互生命周期

- 发起者：命令铸造 = ops 操作员经 SEM 写面（OPS-001 增量，本协议不定义其线路）；命令消费 = Runner。SEM 从不主动推送（V1 无 server push）。
- 主循环：Runner 在 data 常驻循环中**并行**轮询 `/install/poll`（与 executions/poll 互补，二者独立；安装投递不受执行派发 eligibility 门禁约束，但受本协议单槽约束）→ 收到命令 offer：先本地 durable journal 落命令（**凭据脱敏视图**，见 §5.6.1）→ `/install/receipts` 回执 → 执行安装事务（§5.3 相位）→ 逐相位 `/install/progress` → 终态 `/install/results`。
- 同步/异步：每次 HTTP 同步；安装本身异步，经状态机 + progress 跟踪。
- 接受点：poll 交出命令 = SEM 侧持久迁移 `queued→offered`（同事务写审计）；receipt = `offered→receipt_accepted`；progress = append-only 事实；result = 终态落定。均非业务完成事实。
- 操作身份：`command_id`（SEM 铸造，per 命令）、`progress_id`（Runner 铸造，per 进度事实）、`result_id`（Runner 铸造，per 终态事实）。
- 撤回：仅运维经 SEM 发起（`queued/offered` 状态可撤，`retracted` 终态）；Runner 端无取消语义（V1；已 receipt_accepted 的命令不可撤回，只能等终态或按 §8 stale 处理）。

## 4. 传输方式与端点

- Base：与 identity/data 通道相同的 canonical authority 与门（`SEM_RUNNER_CHANNEL_MODE` 等）。
- 全部端点：`POST`，前缀 `/internal/runner/v1/install`，JSON body，受保护端点带 data-channel 会话头（`x-sem-runner-session`）。

| 方法 | 路径 | 鉴权 | 用途 | 状态 |
|---|---|---|---|---|
| POST | `/install/poll` | 会话头 | 长轮询拉取安装命令 offer（`wait_ms` ≤ 30000，同 DATA-001 口径） | Approved（2026-12-24 Owner 批准） |
| POST | `/install/receipts` | 会话头 | 命令的 durable 回执 | Proposed |
| POST | `/install/progress` | 会话头 | append-only 相位进度事实 | Proposed |
| POST | `/install/results` | 会话头 | 终态结果（succeeded/failed） | Proposed |
| POST | `/install/discovery` | 会话头 | Harness 盘点/MCP 注册状态上报（自主上报 + `harness_discovery` 命令回报双用途；0.2.0，§5.9） | Approved（2026-12-24 Owner 批准 v0.2.0） |

- 负载限制：命令 payload ≤ 256 KiB（凭据字段 ≤ 8 KiB）；progress/result JSON 小型。
- 长轮询：同 DATA-001 口径（服务器内部 300ms 重查单槽与状态，到期返回空）。

## 5. 线路契约

### 5.0 封套

沿用 identity 通道封套：`{message_type, schema_version, request_id, payload}`，`deny_unknown_fields`，`schema_version` 精确为 `1`。**unknown-fields 约束（规范）**：`deny_unknown_fields` 不仅作用于封套顶层，同样作用于 payload 内全部子对象（`artifact`/`target`/`mcp_registration`/`credential`/`validate`）——任何一层出现未知字段均拒绝（400 `COMMAND_INVALID`）。message_type 词表（本协议自有，**不**加入 DATA-001 冻结词表）：`runner.install.poll`、`runner.install.receipt`、`runner.install.progress`、`runner.install.result`、`runner.install.discovery`（0.2.0）。

### 5.1 安装命令 offer（poll 响应 `commands[]`，至多一条）

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---:|---:|---|
| `command_id` | UUID string | 是 | 否 | 稳定命令身份；幂等与去重键 |
| `command_kind` | enum | 是 | 否 | 0.1.0 仅 `harness_install`（`runner_update` 为 132 线预留，**本文档不定义其语义**） |
| `artifact` | object | 是 | 否 | `{artifact_id: string, version: string, download_url: string(uri, https/http), sha256: string(64 位小写十六进制), size_bytes: int>0, signature: string?}`；sha256 强制比对；signature 本版保留不校验（设计候选 O-2）。**download_url 约束（规范）**：不得携带凭据类 query 参数；如未来引入带签名/令牌的带参 URL，其落日志/journal 形态须随协议修订显式定义，不得默认全量落盘 |
| `target` | object | 是 | 否 | `{harness_profile: string(Runner 本地 profile 映射键，同 DATA-001 语义), install_dir: string(目标机绝对路径), config_path: string(Harness MCP 配置文件路径)}`。**根目录护栏（规范）**：install_dir 与 config_path 必须位于 Runner 端按 `harness_profile` 配置的**声明根目录**之下（Runner 端执行前校验；违例 → `failed(phase=download/verify, reason_code=path_outside_root)`，且不得做任何落盘写）。该护栏是 §2 信任边界内「SEM = 命令权威」前提下对指定路径写面的最小收口 |
| `mcp_registration` | object | 是 | 否 | `{server_name: string(1..128 字符), url: string(uri, https/http), header_name: string(1..64 字符, 仅字母数字与 `-`，HTTP header 名安全子集), transport: enum`http`/`sse`}`——**不含凭据值**；凭据在独立字段 |
| `credential` | object | 是 | 否 | `{kind: enum`cpk_api_key`/`none`, value: string(≤8KiB), key_id: string, fingerprint: string(sha256 前 16 位)}`；`kind=none` 时 value 为空串且不得含任何机密。**redaction 规范**：value 永不进入日志/审计/ops 读面/错误消息/progress/result 回显/journal（journal 只落 §5.6.1 的凭据脱敏视图；同 DATA-001 §11 prompt.body 纪律；只记 key_id + fingerprint + 长度） |
| `validate` | object | 是 | 否 | 字段化验证步骤白名单：`{version_command_args: array<string>(≤8 项, 每项 ≤64 字符, 仅字母数字-_.), expect_exit_code: int}`——无 shell 语义：参数数组逐项传递、不经 shell 拼接、不得含路径分隔符/重定向/管道字符（服务端与客户端双侧校验，违例 400）。**可执行文件绑定（规范）**：`version_command_args` 传给**安装产物内**由 `artifact_id` + `harness_profile` 经 Runner 本地映射确定的主可执行文件，argv 直传；不经 shell、不经解释器、不经 PATH 查找——绑定目标只能是本次安装的产物，两端实现不得各自另定解释面 |
| `created_at` | string(RFC 3339 UTC) | 是 | 否 | 命令创建时间 |
| `retries_command_id` | UUID string | 否 | 是 | 重试链溯源（新命令引用被重试命令） |

字段封闭性（规范）：上表即命令的全部字段。**不存在** `command_line`/`script`/`args_generic` 等开放执行字段；任何未来扩展必须走本协议修订并重申白名单不变量（设计候选 R-133-3 / OC-3）。

### 5.2 回执（`/install/receipts`）

请求：`{command_id: UUID}`。语义：Runner 已把命令**durable 落入本地 journal**。结果 200：`{command_id, receipt: "accepted"|"duplicate"}`。**stale 澄清（规范）**：`stale` 是**非终态提示位**（命令实际状态仍为 `offered`/`receipt_accepted`，见 §5.5），**不阻断** receipt/progress/result——stale 命令的回执/进度/结果照常受理，stale 仅在 ops 读面独立呈现供运维介入。仅终态（`retracted`/`succeeded`/`failed`）或非 `offered` 的 `queued` 命令 → 409 `COMMAND_ALREADY_TERMINAL`；他 Runner 的命令 → 404 `COMMAND_UNKNOWN`。

### 5.3 进度（`/install/progress`）

请求：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `progress_id` | UUID | 是 | Runner 铸造；幂等键（payload hash 比对，冲突 409） |
| `command_id` | UUID | 是 | 归属校验同 §2.3 |
| `phase` | enum | 是 | `download` \| `verify` \| `install` \| `configure` \| `validate` |
| `status` | enum | 是 | `started` \| `done` \| `skipped` |
| `detail` | string | 否 | ≤256 字符；**不得包含**凭据值/配置文件内容/下载响应体（redaction 纪律） |

结果 201/200 duplicate。相位次序规范：`download → verify → install → configure → validate` 单调推进；`skipped` 仅允许于幂等跳过（目标版本已装且校验通过——设计候选 §9.1）。乱序 progress 不改状态机，仅入事实账。

### 5.4 结果（`/install/results`）

请求：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `result_id` | UUID | 是 | Runner 铸造；幂等键 |
| `command_id` | UUID | 是 | |
| `outcome` | enum | 是 | `succeeded` \| `failed` |
| `phase` | enum | 是（failed 必填）/ 否（succeeded 可省） | 失败定位（半安装清理语义的设计锚，见设计候选 §9.3） |
| `reason_code` | enum | 是（failed） | 见下方 reason_code 注册表 |
| `installed_version` | string | 否 | succeeded 时回填实际版本 |
| `detail` | string | 否 | ≤256 字符；同 §5.3 redaction 纪律 |

结果 201/200 duplicate；终态重放 → 409 `COMMAND_ALREADY_TERMINAL`。

**reason_code 注册表（闭集；新增值随协议修订演进）**：

| reason_code | phase | 含义 |
|---|---|---|
| `hash_mismatch` | verify | sha256 或 size_bytes 比对不符 |
| `path_outside_root` | download / verify | install_dir 或 config_path 越出 Runner 声明根目录（§5.1 根目录护栏），未做任何落盘写 |
| `download_failed` | download | 下载相位失败（网络不可达/超时、`download_url` 守卫拒绝、下载事务失败——如临时文件写入/重命名失败）；**未触碰 install_dir / config_path**（无半安装状态）；仅 `harness_install` kind（0.2.1） |
| `credential_unavailable` | configure | 重启后凭据不可得且 configure 未完成（§5.6.4 重启后凭据不可得语义） |
| `install_failed` | install | 安装事务执行失败（解压/落盘等） |
| `configure_failed` | configure | 配置写入失败（备份回滚已执行，设计候选 §9.3） |
| `validate_failed` | validate | 版本/配置存在性验证失败 |
| `harness_not_detected` | probe | guidance（0.2.0） | 目标工具未被盘点检出（含三级探测全否定） |
| `no_guidance_channel` | probe | guidance（0.2.0） | 工具无已证实注入通道（支持矩阵 ❌/unverified） |
| `template_hash_mismatch` | dispatch | guidance（0.2.0） | template_body sha256 校验不符，未做任何注入 |
| `guidance_not_completed` | verify | guidance（0.2.0） | 注入后复检谓词为假（LLM 未完成/拒绝/写错；LLM 自报不作数）——verify 相位失败归类默认值 |
| `ticket_redeem_failed` | verify | guidance（0.2.0） | **可选诊断归类**：复检谓词为假（终态判定唯一依据）且 Runner 启用「引导会话输出有限采集」（§5.7，仅固定特征匹配、原文不落盘、redaction 同凭据纪律）且命中票据兑换失败特征时使用；**不参与状态机终态判定**（终态恒 failed），未启用采集时一律 `guidance_not_completed` |

**0.2.0 guidance phase 词表细分**：`harness_guidance` 命令的 phase 词表 = `probe`（预检：工具已装+通道支持）→ `dispatch`（模板校验+headless 注入启动）→ `guide`（harness LLM 执行引导中；Runner 监督进程事实）→ `verify`（复检判定谓词）；`harness_install` 既有五 phase 词表一字不动。状态机（§5.5）对全部 kind 完全复用。**`harness_discovery` 命令不可 failed**：无任何 reason_code 通道——探测失效以 `detected=unknown` 如实上报仍落 `succeeded`（终态映射与重放幂等见 §5.8）。新增 reason_code 值走 §10 演进规则并须 SEM + 双 Runner 三端同发。

**0.2.1 增量（`download_failed` 配对与拒绝语义，规范）**：download 相位合法配对 = `(download, download_failed)` 与 `(download, path_outside_root)`；`(download, hash_mismatch)` 非法——`hash_mismatch` 仍为 verify 专属（「下载成功但校验不符」唯一入口），`download_failed` 配任何非 download 相位亦非法。非法配对 → results 端点 **400 `COMMAND_INVALID`** 且命令**不落** `failed`；合法配对 → 201/200 duplicate、命令落终态 `failed(phase=download, reason_code=download_failed)`、终态重放 409（既有语义）。失败清理：download 相位失败不触碰 `install_dir`/`config_path`（设计候选 §9.3 清理表不新增行），临时下载文件清理由 Runner 本地事务负责；`detail` 纪律不变（≤256 字符、redaction 同 §5.3，不得含凭据 query）。**发布次序（规范）**：SEM 接受面先行，Runner 发送面同窗口跟进——旧 SEM 对未注册码 400（§7 4xx 确定性不可重试），Runner 先行将重现终态不可送达；SEM 先行为纯增量接受面。回滚：SEM 应用层回退即可，DB CHECK 扩容不收缩（既有终态行向前兼容）。

### 5.5 安装命令状态机（owner：SEM；PostgreSQL 持久）

| 当前 | 事件 | 下一状态 | 备注 |
|---|---|---|---|
| （无） | ops 发起（OPS-001 面） | `queued` | 单槽检查：同 Runner 已有非终态命令 → 拒绝（409，OPS 面语义归 OPS-001 增量） |
| `queued` | install/poll 投递 | `offered` | at-least-once（未 receipt 前可重投） |
| `queued`/`offered` | 运维撤回 | `retracted`（终态） | 未被消费即撤 |
| `offered` | receipt | `receipt_accepted` | 幂等 replay = duplicate |
| `receipt_accepted` | progress* | （不变，append 事实） | |
| `receipt_accepted` | result succeeded/failed | `succeeded`/`failed`（终态） | 不可重开 |
| 任意非终态 | 结果/回执超时窗（默认 6h，env 可调） | `stale` 提示位（**非终态**） | 不自动改状态；ops 读面呈现 stale 供运维介入；**stale 不阻断 receipt/progress/result（见 §5.2）**；运维显式重发新命令或撤回 |

### 5.6 Runner 端本地事务与恢复（规范）

1. offer 到达：先 durable journal 落 **「payload 凭据脱敏视图」**——`credential.value` 与其他机密字段以 redacted 占位呈现（`{kind, key_id, fingerprint, value_length}`），**非明文**；其余 payload 字段（含 download_url，受 §5.1 禁凭据 query 约束）原样落盘——再发 receipt。journal 落盘形态与 §5.6.6、§11 日志纪律完全一致，不存在「journal 落全部 payload」与「journal 不得含凭据值」的规范互斥。
2. 安装事务按 §5.3 相位执行；每相位 started/done 写 progress + journal。
3. Runner 重启：journal 有非终态命令 → 续做（从最后 done 相位续）或按相位幂等性重做。**措辞澄清（规范）**：已 receipt 的命令**不经 poll 重投**（poll 只投递 `queued→offered`；`receipt_accepted` 状态的命令不会产生第二条投递）——重启续做完全由本地 journal 驱动。
4. **重启后凭据不可得（规范）**：凭据仅在 receipt 接受后于 Runner 瞬时内存存续（§6 边界；写入 Harness 配置后清零）。若 Runner 重启或凭据存续失败且凭据不可恢复：仅可续做**免凭据相位**（download / verify / install）；若 **configure 相位尚未完成**，命令落终态 `failed(phase=configure, reason_code=credential_unavailable)`（reason_code 注册表见 §5.4），由运维发起新安装命令重试——原命令已终态、单槽释放，**允许新安装单槽重入**，`retries_command_id` 链溯源。**不得由实现私定凭据持久化**：OS 级保护存续（如 Windows DPAPI 当前用户域持久化至命令终态）作为 OC-4 备选方案，仅可经 Owner 批准后随协议修订引入（设计候选 §4.2 R-133-4/OC-4）。
5. 失败清理按设计候选 §9.3 表执行（相位化清理 + configure 相位先备份后写）。
6. journal/日志/诊断不得含 `credential.value`（违反即 TB-013 破界）；journal 记 `key_id + fingerprint` 足矣——journal 的命令落盘统一采用 §5.6.1 的凭据脱敏视图。

### 5.7 guidance 命令（`command_kind=harness_guidance`，0.2.0）

复用 §5.0 封套与 poll 投递机制；单槽约束跨 kind 共用（同 Runner 同时至多一条非终态命令，无论 kind）。**全部新增 kind 同等适用既有不变量**：字段封闭、无 shell 语义、`deny_unknown_fields` 全层级、凭据/journal/审计 redaction 纪律、单槽、at-least-once/幂等锚。

`harness_guidance` payload 字段封闭清单（**全部字段；无自由文本/命令字段**）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---:|---:|---|
| `command_id` | UUID string | 是 | 否 | 同 §5.1 |
| `command_kind` | enum | 是 | 否 | 值 = `harness_guidance` |
| `target` | object | 是 | 否 | `{harness_profile: string}`（语义同 §5.1 target 的 profile 键；**guidance 命令不含 install_dir/config_path**——落盘位置由 harness 自行决定，Runner 不指定） |
| `guidance` | object | 是 | 否 | `{template_id: string(1..128), template_version: string(1..32), template_sha256: string(64 位小写十六进制), template_body: string(≤32 KiB), platform_base_url: string(uri, https/http, 禁凭据类 query 参数——同 §5.1 artifact.download_url 约束), server_name: string(1..128), setup_ticket: string(≤512 字符, 凭据级 redaction 对象适用)}`。**template_sha256 强制比对**：Runner 注入前校验 template_body 的 sha256，不符 → `failed(phase=dispatch, reason_code=template_hash_mismatch)` 且不做任何注入。**占位符词表封闭**：template_body 允许的占位符仅 `{{platform_base_url}}`/`{{setup_ticket}}`/`{{server_name}}`（SEM 铸造时完成替换并自检——命令内 body 为替换后全文；占位符词表扩展须协议修订） |
| `created_at` | string(RFC 3339 UTC) | 是 | 否 | 同 §5.1 |
| `retries_command_id` | UUID string | 否 | 是 | 同 §5.1 |

- **无 `credential` 字段（规范）**：guidance 命令不含 §5.1 的 `credential` 对象——凭据（`cpk_`）不经本命令、不经 Runner、不经提示词通道流通；harness 经 setup_ticket 自拉取（DEV-TASK-138 设计候选（已批准）§7.2）。`kind=none` 形态对 `harness_install` 继续有效，两 kind 互不混用。**引导路径 cpk_ 的 TB-013 偏差（Owner 2026-12-24 经 OC-138-4 批准）**：cpk_ 值在引导路径将出现于三处非 MCP 配置位置——①平台引导安装端点响应体（同构 OC-5 批准的 payload 线路传输）；②harness LLM 上下文/内存；③harness 本地会话历史/工具调用记录残余——逐处缓解与可控性边界由设计候选 §7.2 承载；本协议不放宽持久化禁令（Runner 侧持久化介质一律不得落 `cpk_` 值）。
- **redaction 纪律（规范）**：`setup_ticket` 值与凭据同级——永不进入日志/审计/ops 读面/progress/result/detail/journal 明文（journal 只落 `{ticket_id?, fingerprint(sha256 前 16 位), length}` 脱敏视图；SEM 下发审计同理）。`template_body` 允许落 journal（零业务内容、零凭据，经 sha256 校验后）。
- **template_body 权威单源（规范）**：模板库唯一持有者 = SEM 侧；Runner 不持有模板、不构造/修改/拼接 template_body。
- **SEM 铸造审计链（规范）**：SEM 铸造 guidance 命令的审计记录须含 `{template_id, template_version, 模板原文 sha256, 占位符替换后产物 sha256, 占位符替换自检结果}`（与 Runner 侧 `{template_id, template_sha256, 命令 id, ticket 指纹}` 合成完整审计链）。
- **引导会话输出有限采集（规范，默认关闭）**：Runner 可选启用——仅固定特征匹配（用于 ticket 失败诊断）、原文不落 journal/日志/审计、redaction 同凭据纪律、不做其他解释、**不参与状态机终态判定**（终态唯一依据 = verify 相位复检谓词）；未启用时 `ticket_redeem_failed` 不出现，一律 `guidance_not_completed`。
- **通道支持**：headless 注入通道已证实 = opencode（`opencode run` 非交互）/ codex（`codex exec`）；其余工具无已证实通道 → probe 相位 `no_guidance_channel` 拒绝（支持矩阵与登记见 DEV-TASK-138 设计候选 §6.2/§8.3，实机行为随实现期复核）。

### 5.8 盘点命令（`command_kind=harness_discovery`，0.2.0）

ops 手动触发盘点用。payload 字段封闭清单：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `command_id` / `command_kind` | — | 是 | kind = `harness_discovery` |
| `target` | object | 是 | `{harness_profile: string}`；或 `harness_profile = "*"` 表示全量盘点 |
| `created_at` / `retries_command_id` | — | 同 §5.7 | |

执行语义：**receipt 语义**复用 §5.2（共用 receipts 端点；duplicate 幂等回 200）。**终态映射**：`trigger=command` 且 `command_id` 归属校验通过（同 §6）的**首个** discovery 上报 → 命令落 `succeeded` 终态（复用 §5.5，无新增状态）；**重放幂等**：同 `discovery_id` 重放 → `200 duplicate` 终态不变，异 payload → `409 DISCOVERY_CONFLICT`；命令终态后的新上报按自主上报事实追加（append-only），不回改命令状态。**失败语义**：`harness_discovery` 不可 failed（无 reason_code 通道）——探测失效以 `detected=unknown` 如实上报仍落 `succeeded`；ops 呈现须区分「探测失效」与「未检出」。无凭据字段。

### 5.9 discovery 端点（`POST /install/discovery`，0.2.0）

- 鉴权：data-channel 会话头（同全端点）；Runner 发起，SEM 从不推送。双用途：①自主上报（enroll 后首检/进程启动首检，无需命令）；②`harness_discovery` 命令的结果回报。超时与客户端退避口径沿用 §8。
- 请求：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `discovery_id` | UUID | 是 | Runner 铸造；幂等键（payload hash 比对，冲突 409） |
| `trigger` | enum | 是 | `enroll_first_check` \| `startup_first_check` \| `command` \| `manual_retry` |
| `command_id` | UUID | 否 | trigger=command 时必填，归属校验同 §6 |
| `sampled_at` | string(RFC 3339 UTC) | 是 | |
| `tools[]` | array | 是 | 每元素：`{tool_id: string(闭集词表见下), os: enum(windows\|linux), detected: enum(yes\|no\|n/a\|unknown), method: array<enum(exec\|install_trace\|config_present)>, version: string?, config_paths: array<string>?, mcp_registered: true\|false\|null, predicate_detail: string?(≤256 字符), guidance_channel: enum(cli_headless\|none\|unverified\|conditional)}` |
| `detail` | string | 否 | ≤256 字符；redaction 纪律同 §5.3 |

- `tool_id` 闭集词表（0.2.0）：`opencode-cli` / `opencode-desktop` / `z-code` / `deepseek-harness` / `codex` / `trae` / `workbuddy`（扩展随协议修订）。
- 语义：append-only 事实；`mcp_registered=null` 合法（检测受限如实上报，不得推断为 false）；**本端点数据零凭据、零业务内容**。响应：`201`/`200 duplicate`/错误码同 §7 家族。

## 6. 身份、权威性与权限

- 调用方身份：会话绑定 `(computer_id, runner_id, key_version)`，逐端点从会话行重derive，不信 payload 自报字段（同 DATA-001 §6）。
- 认证/授权：identity PoP + 会话活性 + key 版本现役，fail-closed；无新增授权维度。**人工授权面**在 ops 发起端点（roles→scope `sem-ops-install`，默认 admin；归 OPS-001 增量定义）。
- 修改性操作：命令状态迁移、progress/result 事实追加。全部是基础设施事实；**永不**映射 AI-PM 业务事实。
- 凭据边界：`credential.value` 仅存在于——SEM 密文存储（静态加密方案开放项 O-3）、命令 offer payload、Runner 写配置的瞬时内存、Harness MCP 配置文件。除此之外任何介质（日志/审计/ops 读面/认知/journal/错误消息）不得出现——**journal 落盘为 §5.6.1 的凭据脱敏视图，视为不含凭据**。凭据不可持久化的次生语义（重启后凭据不可得 → `credential_unavailable` 终态）见 §5.6.4。

## 7. 错误与拒绝行为

封套沿用 identity 通道 `ProtocolErrorEnvelope`。本通道新增码：

| HTTP | 码 | 端点 | 含义 | 可重试 | 调用方动作 |
|---|---|---|---|---:|---|
| 400 | `COMMAND_INVALID` | 全部 | 封套/字段/白名单违例（含 validate 参数含越界字符） | 否 | 修复；SEM 端同检（铸造时拒绝） |
| 400 | `VERSION_UNSUPPORTED` | 全部 | message_type/schema_version 错 | 否 | 修复 |
| 401 | `SESSION_UNKNOWN` | 受保护 | 会话头缺失/无效 | 否 | 重开会话 |
| 403 | `SESSION_REVOKED` | 受保护 | 撤销/key 过代/停用 | 否 | 排查；恢复后重开会话 |
| 404 | `COMMAND_UNKNOWN` | receipts/progress/results | 命令不存在或归属他 Runner | 否 | 丢弃本地条目；勿盲重试 |
| 409 | `COMMAND_ALREADY_TERMINAL` | receipts/progress/results | 命令已终态（retracted/succeeded/failed）或 receipt 于非 offered。**progress 于终态命令上 → 409 同码并丢弃该 progress**（乱序 progress 不改状态机的延伸） | 否 | 对账；不再调用 |
| 409 | `PROGRESS_CONFLICT` | progress | 同 progress_id 异 payload | 否 | 排查本地事实重复 |
| 409 | `DISCOVERY_CONFLICT` | discovery | 同 discovery_id 异 payload（0.2.0） | 否 | 排查本地事实重复 |
| 410 | `SESSION_EXPIRED` | 受保护 | 会话过期 | 否 | 重开会话 |
| 503 | `RUNNER_CHANNEL_DISABLED` 等 | 全部 | 门关闭 | 是（稍后） | 退避；不降级安全 |
| 500 | `INTERNAL_STORAGE_FAILED` | 全部 | 存储失败，结果未知 | receipts/progress/results 幂等安全重发；poll 安全 | 同 DATA-001 口径 |

未知码 = 非重试协议故障。200 duplicate 非 error。

## 8. 超时、重试、幂等与投递保证

- 客户端超时：poll 同 DATA-001（connect ≤5s，overall ≥ wait_ms+10s）；receipt/progress/results ≤5s。
- 客户端退避曲线（规范）：同 DATA-001 §8 先例——失败后指数退避 **1 s → 30 s**（带 jitter）；poll 每次响应后立即发起下一轮；receipt/progress/results 在命令非终态期间以退避持续重试（本地 durable journal 必须）。
- 重试分类：5xx/网络故障可重试；4xx 确定性不可重试。
- 幂等矩阵：poll = 状态机 claim 无副作用；receipt = 迁移守卫（duplicate 200）；progress/result = id + payload hash（409 冲突）。
- 投递保证：命令 offer **at-least-once**（直至 receipt）；receipt/progress/result **效果上一次**（幂等锚重放）——不做 exactly-once 宣称。
- 结果超时窗：6h（env `SEM_INSTALL_RESULT_TIMEOUT`，实现任务定默认值回填）后呈现 stale 提示位；SEM 不自动终态化（uncertain 不自动转事实的纪律延续）。
- 单槽：同 Runner 至多一条非终态命令（SEM 铸造时与 poll 投递时双侧校验）；细则（第二命令拒绝 vs 排队）= 设计候选 O-8，实现期定案回填。`failed`/`succeeded`/`retracted` 终态释放单槽，允许新安装命令单槽重入（§5.6.4 重试即依赖此语义）。
- 与执行派发互斥：V1 不强制互斥（安装与执行可并存）；Runner 实现应避免在活跃执行期间执行 install 相位（建议在 poll 消费时机上避让，属实现自由度）——**此为建议非门禁**，若未来定案互斥须修订本协议。
- **draining/accepting_work 关系（一句话定案）**：`draining` 与 `accepting_work` 仅约束**执行派发**面，**不影响安装命令投递**——draining Runner 仍正常收安装 offer（机器准备面与执行面独立，此为有意设计）；若未来定案安装亦受 draining 约束，须修订本协议。

## 9. 顺序与生命周期

- 命令按 `created_at`（oldest first）投递；无序列号；陈旧状态冲突由状态谓词围栏（无 epoch——安装命令与 Runner 绑定后不迁移 Runner，无重绑定语义，与 DATA-001 binding_epoch 不同源，**不得**混用两协议的身份令牌）。
- 终态 `retracted`/`succeeded`/`failed` 不可重开；重试 = 新命令（`retries_command_id` 溯源链）。

## 10. 版本与兼容性

- 版本位置：封套 `schema_version`（=1）+ 本协议自有 message_type 词表。
- 向后兼容：新增可选响应字段、新错误码、新可选 payload 成员（接收侧仍 `deny_unknown_fields`，增量字段须对端先行发版）。
- 破坏性：字段删除/改名、枚举收窄、语义变化 → 新主版本 + 迁移记录。
- 枚举演进：闭集；`command_kind` 加 `runner_update` = minor 且须三端同时发版，否则 major。
- 回滚：本通道相对 identity/data 为纯增量端点家族；回滚 = SEM 端关闭安装端点路由（fail-closed）。

## 11. 可观测性与操作

- 关联：`command_id` 贯穿 offer→receipt→progress→result；ops 读面呈现同一 id。
- 必记日志字段：按 `command_id` + `runner_id`；**`credential.value` 与 `mcp_registration` 组合内容永不入日志**——只记 `credential.kind`/`key_id`/`fingerprint`/长度；`detail` 字段按 §5.3/§5.4 纪律落盘。`download_url` 可落日志/journal，但受 §5.1 禁凭据类 query 约束——如未来引入带签名/令牌的带参 URL，其日志形态须随协议修订显式定义，不得默认全量落盘。
- 指标（提供方）：poll 结果计数（claimed/idle/invalid/error）、receipt 延迟、相位耗时分布、failed 按 (phase, reason_code) 计数、stale 提示计数。
- 审计：命令铸造（operator=sub）、状态迁移、撤回、凭据下发事件（key_id + 指纹）入 SEM 安装审计账；Runner 本地 journal 为执行侧事实账。
- 支持追踪链：command_id → 命令行 → progress 事实 → result → 审计行，单链可重建一次安装的完整历史。
- **0.2.0 ops 读面增量落点（声明，线路定稿归 IVP-SEM-OPS-001 自身增量提案）**：Runner 详情页新增「Harness 盘点与 MCP 注册状态」区块（最近一次 discovery 事实逐工具呈现，含 `mcp_registered=null` 的「检测受限」与 `detected=unknown` 的「探测失效」显式区分——不得把探测失效呈现为「未检出」）+ guidance/discovery 命令历史与发起入口（`sem-ops-install` scope 复用或新增 scope，归 OPS-001 定稿）。

## 12. 一致性测试与示例

- TBD-C1（实现任务门）：提供方契约测试（sem-server：状态机迁移/单槽/404 oracle/凭据脱敏断言）+ 双平台消费方契约测试（offer→receipt→progress→result 全链 + journal 恢复 + 白名单拒绝用例）。
- 必需场景：正常安装全链；hash_mismatch；configure 失败备份回滚；Runner 重启续做；重复 offer；重复 result；跨 Runner 命令 404；validate 白名单违例（两端）；凭据 redaction 断言（日志/审计/错误消息三处扫描）。
- **0.2.0 增量**：guidance 全链（offer→receipt→probe not_detected 拒绝→dispatch hash 不符拒绝→guide 注入事件 journal 脱敏断言→verify 谓词真/假双用例；`ticket_redeem_failed` 仅在有限采集启用且特征命中时出现、未启用时归 `guidance_not_completed` 的分支用例）；discovery（自主上报+命令触发双路径、幂等重放、`mcp_registered=null` 透传、tool_id 闭集拒绝、命令终态映射与重放幂等用例——首报落 succeeded/重放 duplicate 不改终态/异 payload 409/探测失效仍落 succeeded）；`setup_ticket` 日志/审计/journal/ops 面零明文扫描 + 有限采集原文零落盘扫描断言；单槽跨 kind 互斥占位用例。
- **0.2.1 增量**：download 相位失败全链——`(download, download_failed)` 终态 result 受理落库（sem 契约测试 `download_failed_reason_is_registered_for_install_results`：受理落库 + 误配对 400 双断言）；误配对 `(download, hash_mismatch)` 400 拒绝且命令不落 failed（三端一致拒绝）；双端 download 失败终态 e2e 送达（linux `download_failed_terminal_result_is_deliverable_end_to_end` / window `Download_failure_yields_download_failed_and_the_terminal_result_is_sendable`）；`download_failed` 仅 `harness_install` 的 kind 配对断言（三端）。
- 完整请求/响应示例与 fixture：TBD-S1 随 OpenAPI 交付（参照 `fixtures/runner-data-samples.json` 先例建 `runner-install-samples.json`）。

## 13. 发布与迁移

| 能力 | 现状 | 目标 | 状态 |
|---|---|---|---|
| 安装端点家族 | 无 | 本协议四端点 | Approved spec（2026-12-24 Owner 批准）；未实现（Proposed） |
| 安装命令状态机/单槽/审计 | 无 | SEM 实现 | Proposed |
| Runner 安装事务执行器 | 无 | 字段化白名单执行器 + journal | Proposed |
| ops 发起面 | 无 | OPS-001 0.4.0 增量提案 | Proposed（归 OPS-001） |
| 制品收纳 | DIST-001 download/（runner 两项） | 新增 harness 制品类目 | Proposed（DIST-001 增量） |
| Harness 盘点/检测上报 | 无 | discovery 端点 + tools[] 事实（0.2.0） | Approved spec（2026-12-24 Owner 批准）；未实现（Proposed） |
| 固定引导提示词通道 | 无 | `harness_guidance` 命令（opencode/codex 通道已证实） | Approved spec（2026-12-24 Owner 批准）；未实现（Proposed） |

迁移顺序（本记录不授权任何实现/部署）：① 设计候选独立评审 + Owner 批准（含 OC-1…OC-5）——✅ 2026-12-24 完成（DEV-REVIEW-133 评审 + 定向复核通过；Owner 批准含 OC-1…OC-5 与 F-1 修复方向）→ ② O-3/O-4 凭据面定案 → ③ 实现授权任务立项（SEM + 双 Runner）→ ④ TBD-S1/TBD-C1 交付 → ⑤ OPS-001 0.4.0 定稿 → ⑥ 生产启用单独授权。

## 14. 开放问题与决策

| ID | 问题 | Owner | 阻塞? | 备注 |
|---|---|---|---:|---|
| OD-1 | 执行边界修订（R-133-1…4）与 OC-1…OC-5 | 项目 Owner | ~~是~~ ✅ 已解除（2026-12-24 Owner 批准确认） | 设计候选 §4.2/§12；执行边界文档附记随批准落地 |
| OD-2 | 凭据权威/SEM 静态加密/轮换（O-3）+ TB-013 瞬时持有澄清（O-4） | Owner + 平台 | 是（实现级） | 设计候选 §7/§12 |
| OD-3 | 制品签名取舍（O-2） | Owner + 安全评审 | 否 | 字段已预留 |
| OD-4 | validate 步骤白名单边界修订通道 | SEM provider | 否 | 修订须走本协议变更记录 |
| OD-5 | 与执行派发互斥定案（§8 建议→门禁？） | SEM provider + Owner | 否 | V1 建议态 |
| OD-6 | `runner_update` 命令种类定义 | DEV-TASK-132 设计者 | 否 | 本协议不预设 |
| OD-7 | 执行边界修订 R-138-1…3 与 OC-138-1…5（固定引导提示词合法化/隔离保证/LLM 自装为主+headless 授权/setup_ticket cpk_ 自拉取+三处偏差批准/触发权限） | 项目 Owner | ~~是~~ ✅ 已解除（2026-12-24 Owner 批准 v0.2.0 含 OC-138-1…5） | DEV-TASK-138 设计候选（blob `1b5c282d`）§4.2/§12；执行边界附记随批准落地 |

## 15. 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 审批/证据 |
|---|---|---|---|---|
| 0.1.0 | 2026-12-24 | 初稿：DEV-TASK-133 设计候选配套协议草案；四端点 + 状态机 + 凭据 redaction 纪律 + 白名单不变量 | Draft，不构成实施授权 | DEV-TASK-133；待独立评审 + Owner 批准 |
| 0.1.0（修订轮 1） | 2026-12-24 | 修复轮：按 DEV-REVIEW-133 独立评审结果（blob `8ef71bd5`）F-1…F-8、F-11 修订——§5.6.1 journal 改凭据脱敏视图 + §5.6.4 重启后凭据不可得语义（`credential_unavailable` 终态 + 新安装单槽重入；OS 保护存续仅作 OC-4 备选呈报 Owner）；§5.1 download_url 禁凭据 query / target 根目录护栏（`path_outside_root`）/ mcp_registration 格式约束 / validate 可执行文件绑定；§5.0 子对象 deny_unknown_fields；§5.2/§5.5 stale 非阻断澄清；§5.4 reason_code 注册表；§7 progress 终态 409；§8 退避曲线 + draining 关系；§11 download_url 日志纪律；OC-1…OC-4 → OC-1…OC-5。版本维持 0.1.0，维持 Draft | Draft，不构成实施授权 | 依据：DEV-REVIEW-133（blob `8ef71bd5`）；仍待 Owner 批准（Draft→Approved 须 Owner 批准） |
| 0.1.0（批准） | 2026-12-24 | **Owner 批准：Draft → Approved**。OC-1…OC-5 确认（OC-5 = offer payload 线路传输 + SEM 密文存储的 TB-013 偏差批准）；F-1 修复方向确认（journal 凭据脱敏视图 + `credential_unavailable` 终态 + 单槽重入重试）；OC-4 备选（DPAPI 存续）**未采纳**、维持凭据瞬时持有语义。已批准≠实现授权：实现须独立授权任务（§13 迁移顺序 ③ 起） | Approved，不构成实施授权 | Owner 2026-12-24「go」批准；依据 DEV-REVIEW-133 定向复核通过（blob `706495bb`）；记录：控制会话 |
| 0.2.0（批准合并） | 2026-12-24 | **Owner 批准合并** DEV-TASK-138 增量提案（r1 blob `54e9dcb6`，经 DEV-REVIEW-138 评审 CHANGES REQUIRED + 修复轮 + 定向复核通过 blob `dc98c078`）：`command_kind` 增 `harness_guidance`（固定引导提示词，§5.7）/`harness_discovery`（盘点命令，§5.8）+ discovery 端点（§5.9）+ guidance 四 phase 词表 + reason_code ×5 + 错误码 `DISCOVERY_CONFLICT` + OPS-001 读面落点声明 + TBD-C1 扩展；**OC-138-1…5 确认**（固定引导提示词边界合法化/四项隔离保证/LLM 自装为主+字段化 fallback+headless 授权 opencode·codex/setup_ticket cpk_ 自拉取+引导路径三处 TB-013 偏差逐处批准/盘点自动上报+引导 ops 确认后发）；`harness_install` 既有语义零改动；minor 演进须三端同发。已批准≠实现授权 | Approved，不构成实施授权 | Owner 2026-12-24「批准 138（按推荐）」；依据 DEV-REVIEW-138 定向复核通过（blob `dc98c078`）；记录：控制会话 |
| 0.2.1（批准合并） | 2026-12-24 | **Owner 批准合并** DEV-TASK-135 修复轮增量提案（r0 blob `199af1fe`；依据 DEV-REVIEW-142 F-1②（MAJOR，协议闭集 download 相位无失败码）+ 定向复核 F-1 四子项 CLOSED + 残余复核对提案 H.2–H.5「无不符」核对）：§5.4 注册表新增 `download_failed` @ download（仅 `harness_install`）+ §5.4 末 0.2.1 配对闭集/提供方拒绝行为/清理语义/发布次序/回滚成文 + §12 一致性测试增量。additive（既有码语义零改动；封套/状态机/单槽/凭据纪律零改动）；实现 = 三端 provisional 注册（sem `981c56a` / window `feat/install-channel` / linux `aa4bfb5`）随批准转正式。已批准≠生产启用授权（§13 ⑥） | Approved，不构成生产启用授权 | Owner 2026-12-24「批准」；依据 DEV-REVIEW-142 残余复核（blob `9f8561bc`）+ [0.2.1 增量提案](IVP-SEM-RUNNER-INSTALL-001-0.2.1-增量提案-草案-2026-12-24.md)；记录：控制会话 |
