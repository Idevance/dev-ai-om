# IVP-SEM-RUNNER-INSTALL-001 0.2.0 增量提案草案（Harness 盘点/检测与安装引导）

- 状态：**Draft（修订提案草案，待独立评审 + Owner 批准）**——**本文件不改动 [IVP-SEM-RUNNER-INSTALL-001](IVP-SEM-RUNNER-INSTALL-001.md) 已批准 0.1.0 的任何语义**；0.1.0 文本保持 Approved 状态原样不动，本提案独立成文，批准后方可合并演进至 0.2.0
- 版本：`0.2.0（提案）`（基于 Approved `0.1.0`）
- 创建日期：`2026-12-24`
- 设计依据：[Runner Harness 盘点检测与安装引导设计候选](../docs/认知/Runner-Harness盘点检测与安装引导-设计候选-2026-12-24.md)（DEV-TASK-138）
- 提供方负责人：Idevance/sem（sem-server）
- 消费方负责人：Idevance/smark-window-runner、Idevance/smark-linux-runner
- 关系协议：本协议自身 0.1.0（Approved，不动）；[IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)（零触碰）；[IVP-SEM-OPS-001](IVP-SEM-OPS-001.md)（读面增量落点声明，见 §G.6，线路定稿归其自身增量提案）

## G.0 增量总览与演进合规

按 INSTALL-001 §10 版本与兼容性规则的逐项合规判定：

| 增量 | 类型 | §10 判定 |
|---|---|---|
| `command_kind` 新增 `harness_guidance`、`harness_discovery` | 枚举加值 | minor——**须 SEM + 双 Runner 三端同时发版，否则 major**（0.1.0 已有的 `runner_update` 预留不受影响，仍归 DEV-TASK-132 线） |
| `phase` 词表按 kind 细分（guidance 命令使用 `probe\|dispatch\|guide\|verify`） | 枚举加值 + 语义细分 | minor（同上三端同发约束）；`harness_install` 既有五 phase 词表**一字不动** |
| 新端点 `POST /internal/runner/v1/install/discovery`（Runner 发起） | 端点家族纯增量 | additive（同 0.1.0 自身相对 identity/data 通道的形态） |
| reason_code 注册表新增 5 值 | 闭集枚举加值 | minor（随协议修订演进，0.1.0 §5.4 已声明该通道） |
| 错误码新增 | 闭集加值 | additive |
| `harness_install` 既有字段/状态机/凭据纪律 | **零改动** | — |

**不变量重申（规范，随本提案继承并强化）**：字段封闭、无 shell 语义、`deny_unknown_fields` 全层级、凭据/journal/审计 redaction 纪律、单槽、at-least-once/幂等锚——对全部新增 kind 同等适用。

## G.1 引导命令 offer（`command_kind=harness_guidance`）

复用 0.1.0 §5.0 封套与 poll 投递机制；`commands[]` 至多一条（单槽约束不变，guidance 与 install 共用同一单槽——同 Runner 同时至多一条非终态命令，无论 kind）。

`harness_guidance` 命令 payload 字段封闭清单（**全部字段；无自由文本/命令字段**）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---:|---:|---|
| `command_id` | UUID string | 是 | 否 | 同 0.1.0 |
| `command_kind` | enum | 是 | 否 | 值 = `harness_guidance` |
| `target` | object | 是 | 否 | `{harness_profile: string}`（语义同 0.1.0 target 的 profile 键；**guidance 命令不含 install_dir/config_path**——落盘位置由 harness 自行决定，Runner 不指定） |
| `guidance` | object | 是 | 否 | `{template_id: string(1..128), template_version: string(1..32), template_sha256: string(64 位小写十六进制), template_body: string(≤32 KiB), platform_base_url: string(uri, https/http, **禁凭据类 query 参数**——同 0.1.0 §5.1 artifact.download_url 约束), server_name: string(1..128), setup_ticket: string(≤512 字符, 凭据级 redaction 对象适用)}`。**template_sha256 强制比对**：Runner 落盘/注入前校验 template_body 的 sha256，不符 → `failed(phase=dispatch, reason_code=template_hash_mismatch)` 且不做任何注入。**占位符词表封闭**：template_body 中允许的占位符仅 `{{platform_base_url}}` / `{{setup_ticket}}` / `{{server_name}}`（SEM 铸造时完成替换并自检——命令内 body 为替换后全文；占位符词表扩展须协议修订） |
| `created_at` | string(RFC 3339 UTC) | 是 | 否 | 同 0.1.0 |
| `retries_command_id` | UUID string | 否 | 是 | 同 0.1.0 |

- **无 `credential` 字段（规范）**：guidance 命令**不含** 0.1.0 §5.1 的 `credential` 对象——凭据（`cpk_`）不经本命令、不经 Runner、不经提示词通道流通；harness 经 setup_ticket 自拉取（设计候选 §7.2）。`kind=none` 的 0.1.0 形态对 `harness_install` 继续有效，两 kind 互不混用。
- **红action 纪律（规范）**：`setup_ticket` 值与凭据同级——永不进入日志/审计/ops 读面/progress/result/detail/journal 明文（journal 只落 `{ticket_id?, fingerprint(sha256 前 16 位), length}` 脱敏视图；SEM 下发审计同理）。`template_body` 允许落 journal（零业务内容、零凭据，经 sha256 校验后）。
- **template_body 权威单源（规范）**：模板库唯一持有者 = SEM 侧；Runner 不持有模板、不构造/修改/拼接 template_body（设计候选 R-138-2 机制①）。

## G.2 盘点命令（`command_kind=harness_discovery`）

ops 手动触发盘点用。payload 字段封闭清单：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `command_id` / `command_kind` | — | 是 | kind = `harness_discovery` |
| `target` | object | 是 | `{harness_profile: string}`；或 `harness_profile = "*"` 表示全量盘点 |
| `created_at` / `retries_command_id` | — | 同 G.1 | |

执行语义：Runner 执行设计候选 §4 三级探测 + §5 谓词判定，经 `discovery` 端点上报（G.3）；命令随上报落终态。**无凭据字段**。

## G.3 新端点：`POST /internal/runner/v1/install/discovery`

- 鉴权：data-channel 会话头（同 0.1.0 全端点）；Runner 发起，SEM 从不推送。
- 双用途：①自主上报（enroll 后首检/进程启动首检，无需命令）；②作为 `harness_discovery` 命令的结果回报。
- 请求：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `discovery_id` | UUID | 是 | Runner 铸造；幂等键（payload hash 比对，冲突 409） |
| `trigger` | enum | 是 | `enroll_first_check` \| `startup_first_check` \| `command` \| `manual_retry` |
| `command_id` | UUID | 否 | trigger=command 时必填，归属校验同 0.1.0 §2.3 |
| `sampled_at` | string(RFC 3339 UTC) | 是 | |
| `tools[]` | array | 是 | 每元素：`{tool_id: string(闭集词表见下), os: enum(windows\|linux), detected: enum(yes\|no\|n/a\|unknown), method: array<enum(exec\|install_trace\|config_present)>, version: string?, config_paths: array<string>?, mcp_registered: true\|false\|null, predicate_detail: string?(≤256 字符), guidance_channel: enum(cli_headless\|none\|unverified\|conditional)}` |
| `detail` | string | 否 | ≤256 字符；redaction 纪律同 0.1.0 §5.3 |

- `tool_id` 闭集词表（0.2.0）：`opencode-cli` / `opencode-desktop` / `z-code` / `deepseek-harness` / `codex` / `trae` / `workbuddy`（扩展随协议修订）。
- 语义：append-only 事实（同 observation 纪律）；`mcp_registered=null` 合法（检测受限如实上报，不得推断为 false——设计候选 §11-3）；SEM 存储后经 ops 读面呈现（G.6）。**本端点数据零凭据、零业务内容**。
- 响应：`201`（新建）/ `200 duplicate`（幂等重放）/ 错误码同 0.1.0 §7 家族（新增码见 G.5）。

## G.4 guidance 命令 phase 词表与状态机

- phase 枚举（仅 `harness_guidance`）：`probe`（预检：工具已装 + 通道支持）→ `dispatch`（模板校验 + headless 注入启动）→ `guide`（harness LLM 执行引导中；Runner 监督进程事实）→ `verify`（复检判定谓词）。
- 状态机完全复用 0.1.0 §5.5（queued→offered→receipt_accepted→(progress*)→succeeded/failed；retracted/stale 语义不变）。
- reason_code 注册表新增（G.5）；`installed_version` 字段对 guidance 命令不适用（succeeded 时可省，同 0.1.0 语义）。

## G.5 reason_code 注册表新增值

| reason_code | phase | kind | 含义 |
|---|---|---|---|
| `harness_not_detected` | probe | guidance | 目标工具未被盘点检出（含三级探测全否定） |
| `no_guidance_channel` | probe | guidance | 工具无已证实注入通道（支持矩阵 ❌/unverified） |
| `template_hash_mismatch` | dispatch | guidance | template_body sha256 校验不符，未做任何注入 |
| `guidance_not_completed` | verify | guidance | 注入后复检谓词为假（LLM 未完成/拒绝/写错；LLM 自报不作数） |
| `ticket_redeem_failed` | verify | guidance | 复检谓词为假且 harness 侧反馈/迹象指向票据兑换失败（诊断性归类，Runner 侧判定以谓词为准） |

## G.6 错误码新增与 OPS-001 落点声明

- 错误码新增：`409 DISCOVERY_CONFLICT`（同 discovery_id 异 payload）。
- **IVP-SEM-OPS-001 读面增量落点（声明，线路定稿归 OPS-001 自身增量提案）**：Runner 详情页新增「Harness 盘点与 MCP 注册状态」区块（最近一次 discovery 事实逐工具呈现，含 `mcp_registered=null` 的「检测受限」显式区分）+ guidance/discovery 命令历史与发起入口（`sem-ops-install` scope 复用或新增 scope，归 OPS-001 定稿）。
- 与执行派发关系：guidance/discovery 命令与 DATA-001 执行派发互斥关系沿用 0.1.0 §8 的建议态原则（不强制互斥；实现避让属实现自由度）。

## G.7 一致性测试增量（TBD-C1 扩展）

- guidance 全链：offer→receipt→probe（not_detected 拒绝用例）→dispatch（hash 不符拒绝用例）→guide（注入事件 journal 脱敏断言）→verify（谓词真/假双用例）；
- discovery：自主上报 + 命令触发双路径、幂等重放、`mcp_registered=null` 透传、tool_id 闭集拒绝用例；
- 凭据 redaction 断言扩展：`setup_ticket` 在日志/审计/journal/ops 面零明文扫描（同 0.1.0 credential 三处扫描纪律）；
- 单槽跨 kind：install 与 guidance 命令互斥占位用例。

## G.8 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 审批/证据 |
|---|---|---|---|---|
| 0.2.0（提案草案） | 2026-12-24 | 初稿：DEV-TASK-138 设计候选配套——新增 `harness_guidance`/`harness_discovery` kind、guidance 四 phase 词表、discovery 端点、reason_code ×5、错误码 ×1、OPS-001 落点声明；0.1.0 已批准语义零改动 | Draft，不构成实施授权；minor 演进须三端同时发版 | DEV-TASK-138；待独立评审 + Owner 批准（含 OC-138-1…5） |
