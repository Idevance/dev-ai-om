# KB 服务与 KB-CUT 消费设计候选 V0.1（DEV-TASK-180 WP-D 设计 · 草案）

- 状态：**Draft（设计候选）**——依据 DEV-决策-034 D34-3，本轮仅授权先做 KB 服务与 KB CUT 消费设计；实现、KB 权威仓库建立、`/kb` 端点上线均未授权
- 任务：DEV-TASK-180 WP-D（Issue #73）
- 日期：`2026-12-28`
- 配套协议：`protocol/IVP-AI-PM-KB-CUT-001.md`（Approved 0.1.1，Active 待实现）；`protocol/CUT-PROTOCOL-BASELINE-V1.md`（§15 AMP-1 V1.0）；`docs/设计/CUT-客户端SDK-设计说明-V0.2.md`（设计基线已接受）
- 范围：KB 服务 V1 形态、KB 域内 CUT 消费处理、KB 侧入站/出站、与 AI-PM 的边界与验收；不修改已批准 KB-CUT/PC-CUT/ProjC-CUT 协议正文

## 1. 目标与非目标

### 1.1 目标

1. 为 KB（Knowledge Base）建立独立服务 `kb-service`：以 Markdown in Git 为唯一权威内容存储，PostgreSQL 仅存处理状态/幂等/审计元数据；
2. 消费 AI-PM 分发的 CUT（`POST /v1/cut/reservations`、`POST /v1/cut/submissions`），按 KB-CUT 0.1.1 与 AMP-1 V1.0 做域内处理；
3. 向 AI-PM 发送终态回调（`/v1/cut/callbacks/kb`）与 Task 请求（`/v1/cut/task-requests/kb`），复用 `cut-sdk`；
4. 保持 KB/PC/ProjC 三服务共用同一套 CUT 通信机制、差异仅在域内处理（D34-1）。

### 1.2 非目标

- 不实现 PC/ProjC 域内处理；不共享三服务数据库或 Writer；
- 不在提交关口增加通用人工确认门（KB-CUT §2/§8：人工确认属 CUT 生命周期权威 AI-PM 的职责；KB 域内如需修订审批仅作为 KB 自身文档工作流，不改变 CUT 提交语义）；
- 不在 KB 权威仓库建立前报告 `accepted`；不创建远端仓库（Owner GitHub 动作）。

## 2. KB 服务形态

| 维度 | 设计 |
|---|---|
| crate | 新增 `crates/kb-service`（workspace 成员；edition 2024、rust-version 1.94、unsafe deny；不新增 workspace 依赖图之外的外部 crate） |
| 权威存储 | 独立 KB Git 仓库（一个 KW 服务实例对应一个权威仓库；路径 `knowledge/...` 下 Markdown 文档；目录布局与 front matter 在实现任务定稿，需遵循既有 `pc-catalog`/`projc-service` front matter 解析先例） |
| 元数据存储 | PostgreSQL 或 SQLite 独立库（仅 kb-service 所有）：reservation、request、dispatch/终态、回调 outbox、task_request、幂等键、审计；不读 AI-PM 数据库 |
| Writer | 单 Writer 串行队列（与 PC/ProjC 相同口径）：所有 KB 仓库提交经单 Writer，生成 commit SHA、changed_paths，写后校验并持久化 outbox |
| HTTP 面 | `POST /v1/cut/reservations`、`POST /v1/cut/submissions`、对外只读文档查询（V1 最小面）；鉴权使用 Service JWT（按租户/受众） |
| 客户端 | 复用 `cut-sdk`：`reserve`/`submit` 消费方为 AI-PM；`send_callback`/`send_task_request` 由 kb-service 使用，回调持久化重投由 kb-service outbox 负责，`callback_backoff` 使用 SDK 纯函数 |
| 部署 | 独立进程；TLS 终止/地址/受众均为部署配置，不硬编码 |

## 3. KB-CUT 消费流程

### 3.1 预留与提交

1. `POST /v1/cut/reservations`：校验 Service JWT、租户；同 `(tenant_id, reservation_key)` 幂等返回同一 `request_uuid`；异租户同 key → 409 `RESERVATION_KEY_CONFLICT`；返回 `{request_uuid, service:"kb", expires_at}`。
2. `POST /v1/cut/submissions`：校验 `contract_version="1.0"`、`reservation` 存在/未过期/归属、`payload_digest` 与 JCS 规范化字节一致（`cut-sdk::digest`）；持久化原始 payload 后返回 202 `submitted`。同样 `request_uuid` 同 payload 重交幂等；异 payload → 409 `IDEMPOTENCY_CONFLICT`。
3. 预留过期 → 410 `RESERVATION_EXPIRED`，需重新预留（由 AI-PM 发起新 key/UUID）。

### 3.2 域内处理（差异仅在域内）

1. **payload 校验**：按 AMP-1 V1.0 §15 校验 schema（必填 `cut_id/tenant_id/title/summary/statement/source/evidence/created_at/frozen_at`；限制 title≤200、summary≤1000、JCS≤1 MiB、UUID/时间格式、relations 禁自关联、tenant_id 双来源一致）；`tenant_id` 不一致直接 `discarded`（reason 记录），不作安全相关写入。
2. **证据核验五态**：对每条 `evidence` 按 AMP-1 §15.3 校验；`repo_file` 以 `git show <commit>:<path>` blob 原始字节按 `\n` 切行（`\r` 保留、不 trim）计算 `quote_sha256`；`mismatch` → 阻断、不得 `accepted`；`unverifiable`/`error` 可重试并如实记录原因；`unverified` 不得作为已核验事实引用或推进到 accepted。
3. **KB 域决策**：由 `KbCutDomainHandler`（seam）决定：
   - `Accepted`：CUT 可作为 KB 知识纳入；由 Writer 将内容落盘为 Markdown 文档或更新既有文档（含来源元数据、CUT id、digest、证据引用），产出新 commit；
   - `Discarded`：重复/无关/证据不足/租户不一致等，写 reason，不写仓库；
   - `Failed`：确定性业务失败，写 reason；
   - 长期 `submitted` 合法，不因超时自动转 `failed`。
4. **落盘规则**：仅单 Writer 写权威仓库；正文不静默覆盖（若目标文档已存在且内容冲突，按 KB 域提议/合并策略处理，V1 可生成新版本文件或标记冲突并由回调证据反映）；写后 `git show` 复核 commit 与 changed_paths。
5. **终态回调**：`accepted` 证据固定为 `{git_commit_sha, changed_paths, paths_truncated}`（KB 无 anchor/project）；非 accepted 只带 `reason`。outbox 按 `callback_backoff` 重投直至 2xx ACK；400 `VALIDATION_FAILED` 属确定性拒绝，停止重发并告警；409 `CALLBACK_CONFLICT`、404 `CALLBACK_UNKNOWN_REQUEST` 停止重发并告警。
6. **Task 请求**：确需 AI-PM 侧策划/执行的后续工作，经 `/v1/cut/task-requests/kb` 发起；`related_refs[].ref_kind ∈ {cut, kb_document}`，无 `product_id/project_id` 范围字段；`source_request_id` 首次发送前持久化，重放同 id 同指纹。

### 3.3 KB 权威仓库未建立时的守卫

- KB 权威仓库建立/初始化由 Owner 执行；在此之前 kb-service 不得报告 `accepted`（不得伪造 `git_commit_sha`）；
- 联调期允许以内存/临时 Git 仓库做契约测试，但不得将测试仓库或 SHA 宣称为权威接受证据；测试报告须明确标注“契约替身/非权威”。

## 4. 安全与边界

- 租户隔离：每张元数据表 `tenant_id NOT NULL`；仓库路径/文档命名不得跨租户；
- 凭据：KB 仓库 Git 凭据仅 kb-service 持有，临时化使用；AI-PM 与 PC/ProjC 不共享；
- 只读/写入边界：kb-service 不写 AI-PM/PC/ProjC 权威存储；三份权威互不合并（CUT 基线 §2）；
- 幂等与重放：所有入站写操作按协议幂等；未知路径/未知 request 不得崩溃。

## 5. 测试与验收（实现阶段）

1. 契约：KB-CUT 0.1.1 C-1…C-33（使用 `cut-sdk::conformance`/内存 Transport 驱动，覆盖预留、提交、幂等、版本、错误码、回调、Task 请求、租户隔离）；
2. AMP-1 校验：必填/上限/relations 禁自关联/tenant 双来源拒绝；证据五态与 quote 规范化 golden vectors（LF/CRLF/越界/缺文件/commit 缺/超时）；
3. 域处理：accepted 落盘 commit + changed_paths 证据；discarded/failed 不写仓库；长期 submitted 不快照为 failed；幂等重交不重复提交；
4. 回调 outbox：退避序列、ACK 停止、400/409/404 确定性处理；
5. 权限：无 token/错受众 401、跨租户 403/不可见；未建立 KB 权威仓库时不产生 accepted；
6. 不修改三份已批准边界协议正文。

## 6. 未决问题（待实现前评审/授权）

| ID | 问题 | 建议 |
|---|---|---|
| KBQ-1 | 权威仓库目录/front matter 规范 | 复用 pc-catalog 先例并在实现任务定稿 |
| KBQ-2 | 文档冲突/版本策略（新文件 vs 提议修订） | V1 优先不覆盖：冲突生成新版本或 discarded，待评审 |
| KBQ-3 | 元数据存储选型（PostgreSQL vs SQLite） | 跟随部署实际；接口独立于选型 |
| KBQ-4 | KB 权威仓库建立与初始化 | Owner GitHub 动作；未建立前不得 accepted |

## 7. 变更历史

| 版本 | 日期 | 变更 | 状态 |
|---|---|---|---|
| V0.1 | 2026-12-28 | 初始设计候选：KB 服务形态、KB-CUT 消费流程、AMP-1/证据五态、outbox/Task 请求、未建仓库守卫、测试与未决问题 | Draft；仅设计，未授权实现 |