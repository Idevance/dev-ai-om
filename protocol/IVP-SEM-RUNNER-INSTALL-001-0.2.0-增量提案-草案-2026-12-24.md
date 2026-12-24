# IVP-SEM-RUNNER-INSTALL-001 0.2.0 增量提案草案（Harness 盘点/检测与安装引导）

- 状态：**已批准并合并（Owner 2026-12-24「批准 138（按推荐）」）**——本提案内容已合并入 [IVP-SEM-RUNNER-INSTALL-001](IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.2.0**（§15 变更历史「0.2.0（批准合并）」行）；本文件保留为批准依据的历史记录（r1 内容即合并内容）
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
| 新端点 `POST /internal/runner/v1/install/discovery`（Runner 发起；封套 `message_type = runner.install.discovery`——0.1.0 §5.0 MT 词表扩展声明，r1 补，评审 F-6） | 端点家族纯增量 | additive（同 0.1.0 自身相对 identity/data 通道的形态） |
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

- **无 `credential` 字段（规范）**：guidance 命令**不含** 0.1.0 §5.1 的 `credential` 对象——凭据（`cpk_`）不经本命令、不经 Runner、不经提示词通道流通；harness 经 setup_ticket 自拉取（设计候选 §7.2）。`kind=none` 的 0.1.0 形态对 `harness_install` 继续有效，两 kind 互不混用。**引导路径 cpk_ 的 TB-013 偏差逐处枚举（r1 增补，评审 F-1）**：cpk_ 值在引导路径将出现于三处非 MCP 配置位置——①平台引导安装端点响应体（同构于 0.1.0 OC-5 批准的 payload 线路传输）；②harness LLM 上下文/内存（新增性质位置，可控性弱于 OC-4 的 Runner 瞬时内存）；③harness 本地会话历史/工具调用记录残余——逐处枚举、缓解与可控性边界由设计候选 §7.2 承载并作为 OC-138-4 显式批准材料；本协议不放宽持久化禁令（Runner 侧持久化介质一律不得落 `cpk_` 值）。
- **redaction 纪律（规范）**：`setup_ticket` 值与凭据同级——永不进入日志/审计/ops 读面/progress/result/detail/journal 明文（journal 只落 `{ticket_id?, fingerprint(sha256 前 16 位), length}` 脱敏视图；SEM 下发审计同理）。`template_body` 允许落 journal（零业务内容、零凭据，经 sha256 校验后）。
- **template_body 权威单源（规范）**：模板库唯一持有者 = SEM 侧；Runner 不持有模板、不构造/修改/拼接 template_body（设计候选 R-138-2 机制①）。
- **SEM 铸造审计链（规范，r1 增补，评审 F-7）**：SEM 铸造 guidance 命令时的审计记录须含 `{template_id, template_version, 模板原文 sha256, 占位符替换后产物 sha256, 占位符替换自检结果}`——使审计可重建「铸造产物 = 模板库版本经封闭占位符替换的正确产物」（Runner 侧审计记 `{template_id, template_sha256, 命令 id, ticket 指纹}` 不变，二者合成完整审计链）。

## G.2 盘点命令（`command_kind=harness_discovery`）

ops 手动触发盘点用。payload 字段封闭清单：

| 字段 | 线路类型 | 必填 | 约束 |
|---|---|---:|---|
| `command_id` / `command_kind` | — | 是 | kind = `harness_discovery` |
| `target` | object | 是 | `{harness_profile: string}`；或 `harness_profile = "*"` 表示全量盘点 |
| `created_at` / `retries_command_id` | — | 同 G.1 | |

执行语义（r1 补全，评审 F-3）：
- **receipt 语义**：复用 0.1.0 §5.2（Runner 接受命令后回执 `receipts` 端点；duplicate 幂等回 200）——`harness_discovery` 与其他 kind 共用同一 receipt 端点与语义。
- **终态映射**：`trigger=command` 且 `command_id` 归属校验通过（同 0.1.0 §2.3）的**首个** discovery 上报 → 对应命令落 `succeeded` 终态（复用 0.1.0 §5.5 状态机，无新增状态）。**重放幂等**：同 `discovery_id` 重放上报 → `200 duplicate`，命令终态不变；同 `discovery_id` 异 payload → `409 DISCOVERY_CONFLICT`；命令已终态后的新上报按自主上报事实追加（append-only），不回改命令状态。
- **失败语义（显式声明）**：`harness_discovery` 命令**不可 failed**（discovery kind 无任何 reason_code 通道，见 G.5）——探测手段本身失效以 `detected=unknown` 如实上报、命令仍落 `succeeded`；探测能力受限以 `mcp_registered=null` + `predicate_detail` 如实上报。ops 呈现须区分「探测失效（detected=unknown）」与有效结果（G.6），不得把探测失效呈现为「未检出」。
**无凭据字段**。

## G.3 新端点：`POST /internal/runner/v1/install/discovery`

- 鉴权：data-channel 会话头（同 0.1.0 全端点）；Runner 发起，SEM 从不推送。
- **封套 `message_type`（r1 补，评审 F-6）**：`runner.install.discovery`（0.1.0 §5.0 MT 词表扩展声明；`schema_version = 1` 不变）；端点超时与客户端退避口径沿用 0.1.0 §8（建议态原则同源，不另立数值）。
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
| `guidance_not_completed` | verify | guidance | 注入后复检谓词为假（LLM 未完成/拒绝/写错；LLM 自报不作数）。**verify 相位失败归类的默认值** |
| `ticket_redeem_failed` | verify | guidance | **可选诊断归类（r1 重写，评审 F-2）**：复检谓词为假（终态判定唯一依据）**且** Runner 启用「引导会话输出有限采集」（设计候选 §6.2 条款：仅固定特征匹配用于 ticket 失败诊断、原文不落 journal/日志/审计、redaction 同凭据纪律、不做其他解释）且命中票据兑换失败特征时使用；**不参与状态机终态判定**（终态 outcome 恒为 failed），仅改变 reason_code 诊断面；未启用采集时一律 `guidance_not_completed` |

- **discovery kind 无 reason_code（r1 声明，评审 F-3）**：`harness_discovery` 命令不可 failed——探测失效以 `detected=unknown` 如实上报仍落 `succeeded`（终态映射与重放幂等见 G.2）；本表 5 值全部仅适用 `harness_guidance`。新增值走 §10 演进规则并须 SEM + 双 Runner 三端同发。

## G.6 错误码新增与 OPS-001 落点声明

- 错误码新增：`409 DISCOVERY_CONFLICT`（同 discovery_id 异 payload）。
- **IVP-SEM-OPS-001 读面增量落点（声明，线路定稿归 OPS-001 自身增量提案）**：Runner 详情页新增「Harness 盘点与 MCP 注册状态」区块（最近一次 discovery 事实逐工具呈现，含 `mcp_registered=null` 的「检测受限」显式区分 + **`detected=unknown` 的「探测失效」显式区分——不得把探测失效呈现为「未检出」，r1 补，评审 F-3**）+ guidance/discovery 命令历史与发起入口（`sem-ops-install` scope 复用或新增 scope，归 OPS-001 定稿）。
- 与执行派发关系：guidance/discovery 命令与 DATA-001 执行派发互斥关系沿用 0.1.0 §8 的建议态原则（不强制互斥；实现避让属实现自由度）。

## G.7 一致性测试增量（TBD-C1 扩展）

- guidance 全链：offer→receipt→probe（not_detected 拒绝用例）→dispatch（hash 不符拒绝用例）→guide（注入事件 journal 脱敏断言）→verify（谓词真/假双用例；**ticket_redeem_failed 仅在有限采集启用且特征命中时出现、未启用时归类 guidance_not_completed 的分支用例——r1 补，评审 F-2**）；
- discovery：自主上报 + 命令触发双路径、幂等重放、`mcp_registered=null` 透传、tool_id 闭集拒绝用例、**命令终态映射与重放幂等用例（trigger=command 首报落 succeeded / 重放 duplicate 不改终态 / 异 payload 409 DISCOVERY_CONFLICT / 探测失效 detected=unknown 仍落 succeeded——r1 补，评审 F-3）**；
- 凭据 redaction 断言扩展：`setup_ticket` 在日志/审计/journal/ops 面零明文扫描（同 0.1.0 credential 三处扫描纪律）+ **有限采集原文零落盘扫描断言（r1 补，评审 F-2）**；
- 单槽跨 kind：install 与 guidance 命令互斥占位用例。

## G.8 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 审批/证据 |
|---|---|---|---|---|
| 0.2.0（提案草案） | 2026-12-24 | 初稿：DEV-TASK-138 设计候选配套——新增 `harness_guidance`/`harness_discovery` kind、guidance 四 phase 词表、discovery 端点、reason_code ×5、错误码 ×1、OPS-001 落点声明；0.1.0 已批准语义零改动 | Draft，不构成实施授权；minor 演进须三端同时发版 | DEV-TASK-138；待独立评审 + Owner 批准（含 OC-138-1…5） |
| 0.2.0-r1（修复轮，维持 Draft） | 2026-12-24 | **DEV-REVIEW-138（blob `6e64be44`，CHANGES REQUIRED）修复轮**：F-1——G.1 增补引导路径 cpk_ 非 MCP 配置位置三处偏差枚举援引（OC-138-4 呈报材料指向设计候选 §7.2）；F-2——G.5 `ticket_redeem_failed` 重写为可选诊断归类（默认 `guidance_not_completed`、不参与终态判定），G.7 补有限采集分支与 redaction 扫描用例；F-3——G.2 补 receipt 复用声明、终态映射与重放幂等、失败语义（discovery 不可 failed，探测失效 detected=unknown 仍落 succeeded），G.5 增补 discovery 无 reason_code 声明，G.6 补 ops 探测失效呈现区分，G.7 补终态映射用例；F-6——G.0/G.3 补封套 `message_type = runner.install.discovery` 词表扩展声明与 0.1.0 §8 超时/退避口径援引；F-7——G.1 增补 SEM 铸造审计链规范；另修正 G.1「红action」笔误。0.1.0 已批准语义零改动不变；状态维持 Draft 待 Owner 批准（含 OC-138-1…5） | Draft，不构成实施授权；minor 演进须三端同时发版 | DEV-TASK-138 修复轮；依据 DEV-REVIEW-138（blob `6e64be44`）；待定向复核 + Owner 批准（含 OC-138-1…5） |
