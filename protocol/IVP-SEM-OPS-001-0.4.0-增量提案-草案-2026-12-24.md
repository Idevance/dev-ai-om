# IVP-SEM-OPS-001 — 0.4.0 增量提案（草案）：安装发起 / 撤回 / 读面

- 状态：**Proposed（草案，未批准）**——本文件是 [IVP-SEM-OPS-001](IVP-SEM-OPS-001.md)（Approved 0.3.0）的 **0.4.0 增量提案草案**，不修改已批准协议文本的任何语义；**未获 Owner 批准前不得实现本提案的任何端点**（DEV-TASK-135 授权边界明文约束）。
- 起草日期：`2026-12-24`
- 起草任务：[DEV-TASK-135](../docs/开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（§2.2 交付物 5）
- 上位设计：[无人值守 MCP 初始安装设计候选 V0.1](../docs/认知/无人值守MCP初始安装-设计候选-2026-12-24.md) §10（D7）——已批准，端点线路定稿归 SEM provider（O-5）
- 命令通道协议：[IVP-SEM-RUNNER-INSTALL-001](IVP-SEM-RUNNER-INSTALL-001.md)（Approved 0.2.0）——五端点与三 kind 状态机已在该协议定义，本提案只新增 **ops 发起/撤回/读面**（含 0.2.0 盘点/引导读面扩展，§4A）
- errata 模式：TB-010（2026-12-21）——平台标准令牌 + roles→scope 映射，照 0.3.0 §6 已定案模式

## 1. 增量范围（0.3.0 → 0.4.0）

| 类别 | 增量 | 状态 |
|---|---|---|
| 写端点 | `POST /installations`（发起安装命令） | Proposed |
| 写端点 | `POST /installations/{command_id}/retraction`（撤回 queued/offered 命令） | Proposed |
| 读端点 | `GET /runners/{runner_id}/installations`（安装命令列表，含 stale 提示位） | Proposed |
| 读端点 | `GET /installations/{command_id}`（单命令详情：状态机 + progress 事实 + result） | Proposed |
| scope | `sem-ops-install`（roles→scope 映射，`SEM_OPS_INSTALL_ROLES` 默认 `admin`） | Proposed |
| 写端点 | `POST /runners/{runner_id}/discovery-requests`（发起盘点命令 `harness_discovery`） | Proposed |
| 读端点 | `GET /runners/{runner_id}/discovery`（盘点区块：最近报告七工具矩阵 + 命令历史） | Proposed |
| 读端点 | `GET /runners/{runner_id}/installations?kind=harness_guidance`（引导消息历史——命令历史按 kind 过滤读取） | Proposed |
| 兼容性 | `/ops/sem/v1` 内纯增量（新增端点 + 新 scope）；既有 8 端点与六维状态零改动 | 不破坏 0.2.0 冻结 |

## 2. `POST /installations`（发起安装）

请求（≤ 4 KiB，与 0.3.0 §4 写负载上限一致）：

| 字段 | 类型 | 必填 | 约束/语义 |
|---|---|---:|---|
| `runner_id` | UUID | 是 | 目标 Runner；必须存在且活跃（404 `NotFound`） |
| `artifact` | object | 是 | `{artifact_id, version, download_url, sha256, size_bytes, signature?}`——约束 = INSTALL-001 §5.1（sha256 64 位小写十六进制、download_url 禁凭据类 query；本实现按保守口径拒任何 query/fragment） |
| `target` | object | 是 | `{harness_profile, install_dir, config_path}`——SEM 只存权威命令，根目录护栏由 Runner 端执行前校验（双侧校验的客户端侧） |
| `mcp_registration` | object | 是 | `{server_name, url, header_name, transport}`——不含凭据值 |
| `credential` | object | 是 | `{kind, value?, key_id?}`——`kind=cpk_api_key` 时 `value` 必填（≤8 KiB）；`kind=none` 时 `value` 必须缺省/空。**`value` 仅在本请求出现一次，响应绝不回显** |
| `validate` | object | 是 | `{version_command_args, expect_exit_code}`——白名单约束 = INSTALL-001 §5.1（≤8 项、每项 ≤64 字符 `[A-Za-z0-9-_.]`、expect_exit_code ≥ 0） |
| `retries_command_id` | UUID | 否 | 重试链溯源（引用被重试命令） |

响应 201：`{command_id, created_at}`——**不含凭据值、不含指纹**（指纹随读面/审计呈现）。

语义（与 INSTALL-001 状态机/单槽对齐）：

- 白名单/形状违例 → 422 `InvalidBody`（SEM 铸造时同检——违例在铸造即拒绝，与 §5.1 一致）；
- 单槽占用（同 Runner 已有非终态命令）→ **409 `Conflict`**（O-8 实现级定案：拒绝、不排队；建议响应体 detail 携带现存 command_id 供运维对账）；
- 铸造成功 → 同事务追加 `runner_install_audit` 行（`command.minted`，`operator = sub` 逐字；凭据只记脱敏视图 `{kind, key_id, fingerprint, value_length}`）；
- 非幂等（有意，与 0.3.0 §5.1 签发同形态）：每次调用即新命令；重复提交由运维撤回处理。

## 3. `POST /installations/{command_id}/retraction`（撤回）

请求 `{ "reason": string? }`。语义 = INSTALL-001 §3/§5.5：`queued`/`offered` 可撤 → `retracted` 终态；`receipt_accepted`/终态 → 409 非幂等；未知 id → 404。同事务追加 `command.retracted` 审计行（operator=sub）。

## 4. 读面（runner 详情挂载）

- `GET /runners/{runner_id}/installations`：该 Runner 的安装命令列表（`command_id`、`command_kind`、`artifact_id`/`version`、`state`、`failed_phase`/`reason_code`、`created_at`/`offered_at`/`terminal_at`、`retries_command_id`、发起 `operator`、`stale: boolean`）。**stale 呈现规则**：`state` 永远原样（stale 不是状态）；`stale = (stale_hint_since IS NOT NULL)`，即「超 6h 窗（env `SEM_INSTALL_RESULT_TIMEOUT`）未终态」的非终态命令标记 `stale: true` 供运维介入——不阻断、不自动终态化（INSTALL-001 §5.5）。
- `GET /installations/{command_id}`：单命令详情 + progress 事实时间线 + result。**凭据呈现纪律（TB-013）**：只呈现 `credential` 脱敏视图 `{kind, key_id, fingerprint, value_length}`——值与指纹以外的任何形式的值材料永不出现。
- 失败重试入口（前端交互）：`failed` 命令上「重新发起」= 预填原命令参数（凭据值除外——运维重新提供或选择 `kind=none`）调用 §2 端点并携带 `retries_command_id`；不在读面提供任何免审计直通路径。

## 5. 权限（TB-010 errata 模式）

- 操作员令牌：平台标准令牌（`aud` 默认 `coder-micro-services`，`SEM_OPS_EXPECT_AUD` 可覆盖）；有效 scope = roles→scope 映射 ∪ 令牌显式 `sem-ops-*` scope 声明（0.3.0 §6 已定案模式照抄）。
- 新 scope `sem-ops-install`：`SEM_OPS_INSTALL_ROLES`（env，默认 `admin`）；发起与撤回共用。
- 读面沿用 `sem-ops-read`（`SEM_OPS_READ_ROLES` 默认 `*`）。
- 审计 `operator = sub` 逐字；审计追加失败回滚写操作（0.3.0 §3 纪律沿用）。

## 4A. 0.2.0 读面与发起入口扩展（盘点区块 / 命令历史 / 引导消息）

本提案随 INSTALL-001 0.2.0 批准（三 command_kind 共存 + discovery 端点 + 模板库 + setup_ticket）扩展 ops 读面——
**仅读面与命令发起，不新增任何 Runner/SEM 协议面**；所有端点同样 **Proposed，Owner 批准前不得实现**。

### 4A.1 盘点区块（`GET /runners/{runner_id}/discovery`）

- 返回：`{ latest_report: DiscoveryReportSummary | null, reports: [DiscoveryReportListItem] }`——
  `latest_report` 取该 Runner 最近一条 `runner_discovery_report` 的七工具矩阵（`tool_id` / `detected` /
  `method` / `version` / `mcp_registered`（**null/true/false 三态原样透传，读面不得推断或补全**）/
  `predicate_detail` / `guidance_channel` / `sampled_at` / `trigger`），`reports` 为历史摘要列表（分页口径同 §4）。
- **受限登记必须原样呈现**：`trae` 的 `mcp_registered=null` + `predicate_detail=global_path_unverified`、
  `workbuddy` 的 `trust_state_not_visible`、linux 的 `workbuddy detected=n/a`——ops 面禁止把 null 渲染为
  「未注册」或「已注册」（DEV-TASK-138 §5.2；本提案建议前端文案：「受限未验证」）。
- 只读本地探测事实（基础设施事实），零凭据、零业务内容（TB-013；仓库内扫描断言同 INSTALL-001 §5.9）。

### 4A.2 盘点发起入口（`POST /runners/{runner_id}/discovery-requests`）

- 请求 `{ harness_profile?: string }`（缺省 `*` = 全量七工具）；语义 = 铸造一条 `harness_discovery` 命令入单槽
  （`queued`，Runner 下次 poll 领取）；响应 201 `{command_id, created_at}`。
- 单槽与 0.1.0 安装命令共享（跨 kind 单槽，INSTALL-001 §5.7）：占用 → 409 `Conflict`（O-8 拒绝不排队）；
  审计 `command.minted`（`command_kind=harness_discovery`，operator=sub）。
- 盘点命令**不可 failed**（检测 `unknown` 也落 `succeeded`）；首报把命令落终态（§5.8 映射由 SEM 完成）。

### 4A.3 命令历史（`GET /runners/{runner_id}/installations` 扩展）

- 查询参数 `command_kind`（可选过滤：`harness_install` / `harness_guidance` / `harness_discovery`）；
  返回项新增：`command_kind`、`harness_profile`、`template_id`/`template_version`（guidance）、
  `discovery_id`（首报关联）。**guidance 行不含 `setup_ticket` 值——读面只呈现 `ticket_fingerprint`**
  （SHA-256 前 16 hex，TB-013；`runner_setup_ticket` 明文本就不落库明文）。
- 单命令详情（§4）对三种 kind 同样适用：`progress` 相位词表随 kind（install 五相位 / guidance 四相位
  `probe→dispatch→guide→verify` / discovery 无相位事实）；`failed` 的 `reason_code × phase × kind`
  注册表闭集校验与 INSTALL-001 §5.4 一致（11 码）。

### 4A.4 引导消息（`harness_guidance`）的 ops 发起（显式标注：本轮不提供）

- `harness_guidance` 由 **SEM 模板库**生成命令（模板单源/版本化/占位符封闭替换），发起入口需选定
  `template_id` + `harness_profile` + 凭据（`setup_ticket` 的兑换目标 `cpk_` 凭据，仅本请求出现一次）。
- 其读面形态（模板库列表 `GET /guidance-templates`）与写面形态（`POST /runners/{runner_id}/guidance-requests`）
  留 **TBD-OPS-0.4.0-4**（见 §7）——本轮批准前不实现、不阻塞 0.1.0/0.2.0 安装与盘点读面。

### 4A.5 凭据与票据纪律（重申）

- `runner_setup_ticket` / `runner_install_command.ticket_blob` 的明文在任何读面、审计、日志、错误 detail 中
  **永不出现**（TB-013）；ops 面只可见指纹。`credential` 读面同 §4 脱敏视图。

## 6. 错误契约（叠加 0.3.0 §7）

| 状况 | 状态 | problem type |
|---|---|---|
| 令牌/签名/受众 | 401/403 | `Unauthorized` / `Forbidden` |
| Runner 未知/命令未知（认证后） | 404 | `NotFound` |
| 单槽占用（O-8：拒绝）/ 撤回目标不可撤 | 409 | `Conflict` |
| 白名单/形状/凭据纪律违例（如 kind=none 带 value、detail 超限） | 422 | `InvalidBody` |
| 凭据加密密钥未配置（`SEM_INSTALL_CREDENTIAL_KEY` 缺失） | 503 | `sem-ops-install-source-unavailable`（fail-closed，永不降级放行） |

## 7. Open questions（随批准流转）

| ID | 问题 | 责任方 | 阻塞实现? |
|---|---|---|---|
| TBD-OPS-0.4.0-1 | 读面列表分页参数（默认 limit 100 / max 500 是否复用） | SEM provider | 否 |
| TBD-OPS-0.4.0-2 | `installations` 列表是否默认过滤终态（建议：默认全量 + `state` 过滤参数） | SEM provider | 否 |
| TBD-OPS-0.4.0-3 | 发起对话框凭据来源别名显示（O-3 轮换流程定稿后对齐） | 平台 IAM / Owner | 否（不阻塞端点实现） |
| TBD-OPS-0.4.0-4 | `harness_guidance` 的 ops 发起面形态（模板库只读列表 + 引导请求端点）与读面；随 0.2.0 模板库/SEM 签发流程定稿再批准 | SEM provider / Owner | 否（本轮仅盘点区块与命令历史） |
| TBD-OPS-0.4.0-5 | 盘点区块「受限未验证」文案与 `mcp_registered=null` 三态的前端呈现约定（禁止渲染为未注册/已注册） | ai-pm-frontend / Owner | 否（前端另线） |

## 8. 批准与实施门槛（重申）

- 本提案为 **Proposed 草案**：Owner 批准后方可实现 ops 端点（DEV-TASK-135 §9 明文禁止在批准前实现）；批准后随 OPS-001 版本演进至 0.4.0（变更历史 + catalog 登记），OpenAPI/JSON Schema 同步扩展（provider-owned）。
- ops 前端交互随 ai-pm-frontend 另线；本提案不含前端交付。
- 生产启用仍受 INSTALL-001 §13 迁移顺序 ⑥ 单独授权约束。
