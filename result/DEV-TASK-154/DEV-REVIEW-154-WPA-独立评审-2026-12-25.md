# DEV-REVIEW-154 — WP-A（ai-pm worker 派发侧）独立评审

- 日期：2026-12-25（评审执行 2026-12-25/26；报告落本文件名按派发命名）
- 评审对象：`Idevance/ai-pm` 分支 `feat/dispatch-bootstrap-fill` @ **`a5c70a3b`**（rebase 后 tip；4 提交），基线 **origin/master `be7f88f0`**（C-2 基线债清理 + 156 后合并前态）；worktree `D:\projects\ai-pm-wt154`；未 push（合并为控制会话动作）
- 评审代理：独立评审代理（全新会话；实现仓只读——门禁在独立 worktree/容器副本亲跑，未改受审树）
- 契约权威（亲读记录）：
  - PLATFORM-001 **0.3**，dev-ai-om `origin/main:protocol/IVP-SEM-PLATFORM-001.md` blob **`67c5081c`**（§3.1 bootstrap 载荷 / §3.2 prompt 语义收窄 / §1A 触发模型与幂等纪律 / §3A 内容分离红线）
  - [DEV-决策-027](../../docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md)（D27-1…D27-12，`origin/main` 亲读）
  - 任务档 [DEV-TASK-154](../../docs/开发/任务/DEV-TASK-154-派发桥实现三工包.md) §2 WP-A + §3 Non-goals（`origin/main` 亲读，含 2026-12-25 WP-A rebase 交付登记）
  - **WP-B wire（权威接受面）**：sem `origin/main` **`7f1e5c0`**（fetch 后亲验 `git rev-parse`）；WP-B 评审报告 blob **`2d7112c3`**（§9 观察 1「payload_hash 覆盖含凭据完整载荷」为 F-1 判定的关键既有事实）
  - 跨工包裁决（控制会话）：`launch_metadata` 发 `{}` 字面；bootstrap/credential 顶层兄弟成对（任一单边 400）
- 本仓库基线：dev-ai-om `origin/main` **`b2799ad5`**（fetch 后亲验；README 索引 blob `7d4e9f0d`）

## 0. 判定

**PASS WITH CONDITIONS（C-1 合并前必修；O-1…O-6 登记）**

- 全部六项实现方声明逐条核证成立（SDK 重钉 / port DTO+adapter / worker 迁移+凭据链 / clippy 归零 / 门禁 / 设备形态登记诚实性）；七个评审要点中 TB-007、D27 落点、SDK、rebase、边界、TB-013 全过。
- **C-1（阻断，合并前修复）**：歧义结局重试路径构造「同 request_id + 不同 canonical payload」提交，与 PLATFORM-001 0.3 §1A-4 / §3 的幂等纪律冲突，且在 SEM 侧确定性产生 409 `IDEMPOTENCY_CONFLICT` 毒丸——Run 永久卡死 + 每轮凭据轮换空转。详见 §3-F-1。修复面有界（ai-pm 侧 409 reconcile），修复后按 C-1 复核项定向确认即可。
- 凭据明文零泄露（TB-013）与凭据高熵 minting（WP-B 评审 §10 前置验收项）均核验通过。

## 1. 评审范围与方法

- 4 提交全 diff 亲读：`65e57f74`（SDK 重钉 4 文件）→ `10feb215`（port DTO+adapter 3 文件）→ `69358d5c`（worker 迁移+凭据链 5 文件）→ `a5c70a3b`（rebase 后 clippy 2 文件）；合计 12 文件 +1111/−81。
- 关键新文件整读：`crates/pm-application/src/run_dispatch/sem_credential.rs`（450 行）。
- 依赖锚点亲读：`device_credential.rs`（issue/revoke/TEAM_DEFAULT_PERMISSIONS/审计形态）、`actor.rs`（AuditActor::dispatch）、`run_context.rs`（generate_lease_token 熵源）、迁移 `0001_baseline.sql`（device 表/uq_device_tenant_active_name）+ `0075_team_device_credential.sql`（owner 互斥 CHECK/复合 FK）、`devenv/mod.rs`（M2 REST 团队登记对照）。
- SEM 接受面亲读（sem 仓 `7f1e5c0`）：`crates/sem-infrastructure/src/execution_api.rs` 幂等指纹与冲突分支；`sdks/rust/crates/idevance-sem-protocol/src/lib.rs` wire DTO。
- 门禁亲跑（§6）；grep 全链（TB-007/TB-013/codex 根除）。

## 2. 逐项核证（实现方声明 → 证据）

### 2.1 `65e57f74` SDK 重钉 — **成立**

- `[patch.crates-io] idevance-sem-protocol` rev `2708cf7b…` → `7f1e5c0d89426f1b503b2c2506ebd2e1c22da69c`（Cargo.toml/Cargo.lock 同步）。rev 在 sem `origin/main` 存在且为 tip（本机 smark-sem fetch 后 `git rev-parse` 亲验）。
- 该 rev 协议 crate 含 `ExecutionRequest { bootstrap: Option<ExecutionBootstrap>, credential: Option<ExecutionCredential> }` 与 `BOOTSTRAP_INSTRUCTION_PROFILE_V1 = "opencode-cli-bootstrap-v1"`（`git show 7f1e5c0:sdks/rust/crates/idevance-sem-protocol/src/lib.rs` 亲读）。
- vendored SDK 同步精确性：ai-pm `crates/idevance-sem-sdk` 全部 8 文件（src 7 + tests/client_wiremock.rs）与 sem `7f1e5c0:sdks/rust/crates/idevance-sem-sdk` 对应文件 **md5 逐字节一致（含 CR）**——声明「仅两文件内容差异同步」核对后实为终态全同，强于声明。
- 无需 crates.io 发版的定性成立（协议 crate 一直走 git rev 锁定，crates.io 未发行）。观察 O-5：Cargo.lock `getrandom 0.4.3→0.3.4` 为重解析副作用（tempfile 传递依赖），行为无涉。

### 2.2 `10feb215` port DTO + adapter 成对防御 — **成立**

- port DTO 精确镜像 0.3 §3.1 wire 形状：`SemExecutionBootstrap{bootstrap_reference, instruction_profile, launch_metadata: BTreeMap}`（空 BTreeMap = 线形态 `{}`）、`SemExecutionCredential{kind, value, key_id, mcp_registration{server_name, url, header_name, transport}}`——与 WP-B wire 四字段逐字段吻合；`kind=cpk_api_key`、`transport∈{http,sse}` closed vocabulary。
- adapter（`sem_sdk_adapter.rs`）：单边 bootstrap / 单边 credential → `SemPortError::Config`（未触网先拒，对应 SEM 受理 400 的客户端前置）；kind/transport 越值 → Config 拒绝；`launch_metadata` 原样透传。
- TB-013：`SemExecutionCredential` 手工 Debug 按 `***` 脱敏 value；测试断言 Debug 形态零明文。
- `INSTRUCTION_PROFILE_V1`（pm-application 本地常量）与协议 crate 常量等值由 `integration_sdk_smoke::instruction_profile_constant_matches_protocol` 钉住（pm-application 不依赖协议 crate 的既定缝保持）。
- 既有 supervision_mode 用例随迁（字面量 `codex`→`opencode`，0.3 §3.2 迁移口径一致）。

### 2.3 `69358d5c` worker 迁移 + 成对填充 + 凭据供给链 — **成立（C-1 见 §3）**

**legacy 迁移（D27-4/D27-5）**

- `PROMPT_PLACEHOLDER_BODY` = `"Task context is delivered via the idevance MCP. Use your bootstrap reference to retrieve task context and instructions."`——固定非业务占位文本，零插值；`prompt_content_type` 不变。
- **title/description 列裁剪完备性**：候选查询保持 `SELECT r.id, r.project_id, r.task_id, r.tenant_id`（task 表仅 JOIN 作门禁复核，不取内容）；Task 投影由五元收窄三元 `SELECT status, retry_exhausted, task_type`；`format!("# {title}")` 业务拼装整体废弃。grep 全链：`run_dispatch` 目录 + worker main + port/adapter 中 `title|description` 唯一命中为迁移注释本身；`prompt_body` 生产方仅 sem_dispatch（占位常量）与 DTO 定义/测试；全仓 `format!("#` 残留均在 pm-ai（chat/discovery/knowledge）与 SEM 派发无关。
- `HARNESS_PROFILE: &str = "codex"` 常量根除（grep 零命中）；harness_profile 经 `SEM_DISPATCH_HARNESS_PROFILE` 映射配置：缺省/空 = `opencode`（D27-5：1.0 alpha 全量映射）、词表 `opencode|codex|trae`（保留词表可配置不启用）、词表外 fail-closed 拒绝（含大小写敏感负例）。配置可查可改（env 面符合 D27-5「表/env 由实现定」授权）。
- `launch_metadata` = 空映射（0.3 §3.1 字面 + 控制会话跨工包裁决；任务档 §2.1 的 `{task_id,…}` 最小集按裁决不发——与 WP-B 评审待办「任务档最小集在 0.3 下不可发送」一致）。
- `bootstrap_reference = run_id.to_string()`，且 `execution_id: run_id`——同值（D27-2）逐字核验。`instruction_profile = INSTRUCTION_PROFILE_V1`（D27-3）。`supervision_mode = "unattended"`（D27-1）不变。

**成对填充与 fail-closed**

- bootstrap 与 credential 恒成对 `Some(...)` 构造；凭据签发失败 → `tracing::warn!`（零明文）+ `return Ok(false)` 整步跳过，绝不发无凭据/单边派发；`request_id` 已持久化（⑤），下一轮同键重试。测试 `dispatch_round_skips_when_credential_issuance_fails`：SEM 零调用、Run 保持 queued、无受理审计、配置修复后下一轮成功（fail-closed 非毒丸）。
- worker 启动：`SemDispatchPayloadConfig::from_env()` 任一必填缺失/非法 → `payload_config=None` → 派发步禁用（业务取消/收尾子步不受影响），与 `SEM_*` env 缺失先例同款。配置解析单测：回环/缺省/缺字段/坏 UUID fail-closed 全覆盖。

**凭据供给链（sem_credential.rs，D27-10）**

- **签发时机 = dispatch 提交时（预签发）**：与任务档 WP-B §2.2「服务主体经 ai-pm 设备 REST 预签发后随 execution 提交——WP-A 供给」一致；SEM 侧 setup_ticket 在 claim 绑定时签发（WP-B 侧），票内凭据即本次预签发产物。D27-10 的「签发时机 = claim 绑定时」针对票（SEM 侧），两者不矛盾。
- **路径定性（应用内部直调 vs 鉴权绕过）——定性成立**：worker 与 pm-api 同用 `pm-application` 服务层；直调 `crate::device_credential::issue_device_credential`（M2 已证 REST 面 `POST /v1/pm/devices` + `/credential` 之下的同一业务函数，REST handler 与本路径共用）。pm-api JWT 门是人工访问控制面；服务主体 = `AuditActor::dispatch()` → `DISPATCH_SERVICE_PRINCIPAL` = `Uuid::from_u128(1)`（lease.rs，迁移 `0015` 幂等种子的 `ai-pm-dispatch` 服务主体，actor.rs/transition.rs 既有先例）。审计落 `governance.tenant_audit_log` `device.credential.issued`（actor = 该服务主体 UUID；after_data 含 `owner_team_id` + `key_hash_prefix`）。
- **明文纪律（TB-013）**：明文仅 `issue_device_credential` 返回值 → `IssuedExecutionCredential.plaintext`（手工 Debug `***`）→ wire `credential.value`，链上无第二落点；DB 只存 sha256 hex（测试同源核对 64 hex）；审计仅 `key_hash_prefix`（12 字符）；adapter/SDK client 无任何 tracing；测试断言请求 Debug 形态零明文。
- **高熵 minting（WP-B 评审 §10 前置验收项）——满足**：`generate_plaintext` = `cpk_` + `generate_lease_token()`（`getrandom::fill` 32 字节 → 64 hex，256bit CSPRNG）；测试断言形态 `cpk_` + 68 长度。WP-B 评审登记的「无盐 SHA-256 抗猜测性以凭据熵为条件」残差由此闭合。
- **设备形态（v1）——每执行一个团队归属设备**：`name = sem-exec-{execution_id}`、`owner_kind='team'`、`owner_principal_id=NULL`、`owner_team_id=SEM_DISPATCH_HARNESS_TEAM_ID`、`is_runner=false`、`status='active'`——精确满足 0075 `device_owner_exclusive` 互斥 CHECK + `(tenant_id, owner_team_id) → core.team` 复合 FK（归属团队不在目标租户 → FK 拒绝 → fail-closed，确定性测试覆盖）。权限显式写 `TEAM_DEFAULT_PERMISSIONS`（PM_MCP_READ + PM_MCP_AGENT_REPORT + PM_MCP_DOCUMENT_WRITE，不含 COMMAND）——075/OD-05 纪律（列默认与本集合相反的陷阱在 device_credential.rs 文档化，登记路径显式写入）。与 devenv REST 团队登记（DEV-TASK-084 路径）同表同形态逐列对照一致。登记不写审计与 REST 登记一致（凭据签发自身落租户审计）。
- **重试复用与轮换**：`find_active_harness_device` 按 `uq_device_tenant_active_name`（迁移 `0001_baseline.sql:6434` 唯一部分索引亲验）复用同执行专属设备；复用路径先 `revoke_device_credential`（幂等撤销，即时失效）再 `issue_device_credential`（0075 轮换两步制）。并发互不吊销成立：设备名按 execution_id 区分，不同执行并发派发操作各自专属设备行。
- **行累积无回收 v1 缺口登记——诚实**：代码零回收路径，commit message/控制会话登记如实声明（每派发执行累积一行，重试复用不新增）。本评审确认该缺口与「每执行新设备」形态是同一决策的两面，v1 可接受，回收机制应随 v1 缺口清单跟踪。
- 受理审计 `sem_dispatch_submitted` 增 `harness_device_id`（非敏感追踪锚）。

### 2.4 `a5c70a3b` rebase 后 clippy 归零 — **成立**

- `#[allow(clippy::type_complexity)]`（C-2 期对五元 Task 投影的 allow）随 D27-4 列裁剪退役——三元投影不再触发，且 clippy `-D warnings` 实证通过（§6）；新增 `#[allow(clippy::too_many_arguments)]` 带理由注释（pm_write::lock_revision_row 同款先例，C-2 口径一致）；smoke 测试四处 `.err().expect` → `expect_err`（同文件 C-2 先例延续）。零行为变更（纯 lint 抑制与断言风格）。

### 2.5 门禁声明 — **成立（§6 亲跑数字）**

- fmt CI 同参 10 文件 clean ✓；clippy 变更四包 `-D warnings` PASS ✓；Windows workspace 全测 ✓（1 例未触碰文件的满载时序 flake，按声明同款降并发重跑闭）；goal_chat 70/70 ✓（池饱和闭声明与我的独立运行一致）；Linux 容器 228 套件 1999/0 实现方日志交叉核对 ✓ + 本评审 7 套件 80/80 抽验（含 openssh/git 环境面）✓。

### 2.6 凭据设备形态决策 — **成立（控制会话已确认）**

- 单活跃凭据约束（`ActiveCredentialExists`）+ `fk` 租户归属两事实与「每执行一设备」推导成立；行累积缺口诚实登记（§2.3）。

## 3. 发现

### F-1（**C-1，合并前必修**）歧义结局重试 = 同键不同载荷 → SEM 409 毒丸

**契约**：PLATFORM-001 0.3 §1A-4（规范）：「Dispatch attempts against the same `execution_id` with a different canonical payload MUST NOT be issued (SEM responds 409 `IDEMPOTENCY_CONFLICT`)」；§3：「Timeout/lost response is an unknown outcome. AI-PM reconciles or retries with the same key」。

**SEM 侧事实（`7f1e5c0`，权威接受面，亲读）**：`submit_execution` 对**整个 `ExecutionRequest` 序列化**（含 `credential.value` 明文成员）计算 `canonical_payload_hash` 落 `inbox.payload_hash`；同键重放时哈希不等 → `SemApiError::idempotency_conflict()`（409）。WP-B 评审报告（blob `2d7112c3`）§9 观察 1 已明确记载此事实并有「同键不同凭据 = 409」显式测试。

**ai-pm 侧现状（`a5c70a3b`）**：

1. `sem_dispatch.rs` ⑤：重试复用已持久化 `request_id`（正确）；
2. `sem_credential.rs::issue_execution_credential`：重试轮**必先撤销旧凭据再签发新明文**（明文 hash-only 存储、不可复现 → value 必然不同）；测试 `dispatch_round_reuses_request_id_after_submit_failure` 明确断言「retry must rotate the credential value」；
3. 提交失败路径（含 `SemPortError::IdempotencyConflict`）仅 warn + `Ok(false)`，**无 409 reconcile**；`sync_round` 候选仅 `executor_kind='sem'` 行——卡死 Run（`executor_kind IS NULL`）零恢复路径。

**后果链（歧义结局场景）**：第 1 轮提交被 SEM 持久受理（Inbox commit-before-ACK）但响应丢失 / ai-pm 崩溃于受理落账前 → 第 2 轮起同键 + 新凭据（canonical payload 变化）→ SEM 恒 409 → Run 永久卡 queued + 每轮撤销/签发凭据空转。违反 §1A-4（生产方发出了同键不同载荷尝试），且测试矩阵未覆盖该交互（mock 仅 DB 层，未仿真 SEM 幂等哈希）。

**修复方向（WP-A 范围内有界）**：捕获 `SemPortError::IdempotencyConflict` → 以 `execution_id` 调 `port.get_execution`（port 已有读面）→ 快照在场即按 ⑦ 同款记录受理（`executor_kind='sem'` + `sem_dispatch_submitted` 审计），交 sync_round 驱动（即 §3「AI-PM reconciles」）；仅在 GET 404（SEM 从未受理）时才轮换并重提。配套补「同键 + 轮换值 → 409 → reconcile 成功」测试。

**C-1 复核项**：修复提交后由评审者定向确认——(a) 409 路径不再轮换空转；(b) reconcile 落账幂等；(c) 新增测试覆盖歧义结局全链。

### 观察（非阻断）

- **O-1**：PLATFORM-001 中心记录 additive 修订未落（WP-B 评审 O-4）：0.3 §3.1 尚无 `credential` 成员、§3A-1/§3.2 无 sanctioned 例外表述（§11.1 登记「随 DEV-TASK-154 以 additive 修订进入」）。WP-B 评审口径「中心修订落地前不得启用凭据供给」继续有效——控制会话合并/部署前须完成中心收编（实现与授权任务档逐字一致，非代码缺陷）。
- **O-2**：harness 设备 `platform` 列硬编码 `"opencode"`（列无 CHECK、自由文本；语义上 platform 列在 REST 面承载 OS 类取值）。无功能影响，建议后续随设备形态演进换列或改值。
- **O-3**：凭据签发失败/签发成功两路径均不写 device 登记审计（与 REST 登记一致，凭据签发自身落审计）——现状可接受，审计面收口时一并评估。
- **O-4**：设备行累积无回收（实现方已登记的 v1 缺口）——确认如实；建议登记处补一行量级估算（每派发执行 1 行）。
- **O-5**：Cargo.lock `getrandom 0.4.3→0.3.4` 副作用（`cargo update -p` 传递重解析），行为无涉，如实记。
- **O-6**：Windows 满载下 `ai-pm-runner` 存在与本工包无关的时序敏感 flake（未触碰文件；实现方 run2 与本评审运行各中 1 次，降并发重跑均闭）——建议作为仓级已知 flake 登记（goal_chat 同族口径）。

## 4. D27 落点汇总

| 裁决 | 落点 | 状态 |
|---|---|---|
| D27-1 | `supervision_mode = "unattended"` 单值不变 | ✓ |
| D27-2 | `bootstrap_reference` = execution_id 同值 | ✓（同值构造 + 测试） |
| D27-3 | `instruction_profile` 单值 `opencode-cli-bootstrap-v1`，常量锚定协议 crate | ✓（等值钉住测试） |
| D27-4 | prompt 固定非业务占位文本；title/description 列裁剪；弃用形态根除 | ✓（grep 全链 + 精确断言） |
| D27-5 | 映射配置落 ai-pm 单源（env 面、可查可改）；缺省 opencode；codex/trae 保留词表；硬编码根除 | ✓ |
| D27-10 | 预签发时机（dispatch 时）、服务主体 authority（ai-pm-dispatch 先例）、团队归属设备、轮换两步制、明文纪律 | ✓（F-1 为其重试语义缺口） |
| D27-12 | Goal-chat 不自动派发（未触碰派发候选语义） | ✓ |

## 5. TB-007 / TB-013 红线

- **TB-007**：派发载荷零业务内容——占位文本固定非业务；业务内容零进任何命令字段（§2.3 grep 全链）；bootstrap 三字段/credential 结构均为非业务线形态；`submit_execution` 调用方唯一（run_dispatch::dispatch_round → adapter，grep 亲验）。红线保持。
- **TB-013**：凭据明文零落盘零日志——DB hash-only（测试同源核对）、Debug 双类型脱敏（测试断言）、审计 hash 前缀、链路无 tracing、wire 明文为设计内唯一落点（SEM AES-256-GCM vault 封存，WP-B 已核）。红线保持。

## 6. 门禁亲跑（评审代理独立复跑）

| 门禁 | 命令/环境 | 结果 |
|---|---|---|
| fmt（CI 同参） | `python3 scripts/ci/rustfmt_changed.py --base be7f88f0 --head a5c70a3b`（`skip_children=true,reorder_modules=false`） | 变更 10 文件 clean（exit 0） |
| clippy（变更四包） | `bash scripts/clippy.sh pm-application pm-infrastructure idevance-sem-sdk ai-pm-worker`（`--profile clippy --all-targets -- -D warnings`） | **PASS（零告警）**，38.41s |
| Windows workspace 全测 | `bash scripts/cargo-test.sh`（DATABASE_URL → sem-test-pg-wt154:15433；nextest `--workspace --no-fail-fast` + doctest） | nextest **1997 tests run: 1996 passed, 1 failed（`ai-pm-runner runner_loop::tests::failed_lease_reacquisition…`，未触碰文件的满载时序 flake）**；该 flake 单跑 3/3 PASS + `-p ai-pm-runner -j 4` 套件重跑 **53/53**（实现方声明同款重跑闭口径）；goal_chat 全部 **70/70 PASS**（池饱和闭声明与独立运行一致）；doctest 全绿（1 passed + 0 系列） |
| Linux 容器抽验 | rust:1 容器（semtest 网络 + sem-test-pg-wt154），openssh-client + git identity 预装（根因修复复现） | `sem_dispatch` 8/8、`integration_sdk_smoke` 10/10、pm-api `repositories` 11/11（ssh-keygen 环境面）、pm-application `delivery` 24/24、`external_commit_loop` 12/12、`repo_facts` 9/9、pm-mcp `contract` 6/6——**合计 7 套件 80/80**（首抽 repositories 1 例 FAIL 经定位为评审容器副本 `.git` gitfile 指向宿主绝对路径的 git 发现工件，与受审代码无关：同用例 Windows PASS + 实现方 Linux PASS，容器副本修复后 11/11） |
| 实现方 Linux 全量日志交叉核对 | `ai-pm-wt154-container-target/linux-full-suite-rebase.log` | **228 `test result: ok`、合计 1999 passed、0 FAILED、`LINUX_SUITE_EXIT=0`**——与声明逐位吻合（含 WP-A 两套件在该运行内） |
| 实现方 Windows 日志核对 | `full-suite-rebase-final.log` / `full-suite-run2.log` | 227 套件 1978 passed + 1 FAILED（goal_chat_cognition_refresh）/ 1983 passed + 1 FAILED（ai-pm-runner --lib）——两次满载各 1 个不同负载 flake，与「goal_chat 池饱和 4 线程重跑闭」声明相容；本评审独立运行下 goal_chat 全绿、runner flake 重跑闭 |

评审过程披露：容器首抽数次 `cargo` 失败（patch location / repositories 1 例）均属评审环境搭建工件——(a) Git Bash 对 `docker exec -e` 的 MSYS 路径转换污染 CARGO_HOME；(b) 容器副本 `.git` gitfile 跨界不可解析。两者修正后全部复现绿，受审代码零涉。

## 7. 边界与既有测试

- diff 文件面 12 文件全在 ai-pm（Cargo.toml/lock、worker main.rs、vendored SDK、pm-application、pm-infrastructure）；**零协议仓/SEM 仓/前端改动**；D-04 签名与信封层零触碰（adapter 仅增 DTO 组装）。
- 既有测试零弱化：mock 捕获面泛化（(id,id) → 全请求）；prompt 断言由「非空」升级为占位文本精确匹配 + 业务内容零出现；既有 6 项用例随迁并增强（重试复用测试增凭据轮换/设备唯一断言）。
- Non-goals 零越界：回调面/租约续期/服务主体新形态/多执行并行准入/Goal-chat 自动派发均未触碰。

## 8. 结论

WP-A 实现与契约权威（PLATFORM-001 0.3 + D27 + 任务档 + WP-B wire）逐字对齐，TB-007/TB-013 红线保持，凭据供给链安全定性成立、高熵前置闭合，门禁独立复跑全绿。**唯一阻断项 C-1（歧义结局重试的 409 毒丸）为有界修复**——修复方向已给明（409 → GET reconcile → 受理落账），修复后定向复核即可合并。

- 源 SHA：**`a5c70a3b52ab3494f1a5329aabbb72f837d041b7`**；基线：**`be7f88f0`**（origin/master）
- 评审证据留档：门禁日志 `D:\projects\ai-pm-wt154-target\review-wpa-windows-test.log`（评审独立运行）；实现方运行日志位于其容器 target 目录（外部工作区，未提交）

---

## 9. C-1 修复定向复核（2026-12-26 续轮，同评审会话）

- 复核对象：`feat/dispatch-bootstrap-fill` @ **`f18b179e5c7b6303e7534d6a14cfd4b3e8453457`**（rebase 到 origin/master **`3bf5ffe1`**——156 team application 合入后；worktree `ai-pm-wt154`，未 push）。修复提交 `f18b179e`（2 文件 +287/−6：`sem_dispatch.rs` + `tests/sem_dispatch.rs`）。本节范围 = 评审报告 C-1 复核项 a/b/c + 修复正确性；**§0–§8 其余结论不变**。
- 范围外：rebase 携带的 156 内容零审查责任（自有评审线）。**rebase 保真核验**：`git range-diff be7f88f0..a5c70a3b 3bf5ffe1..77d0db3d` — 4 个 WP-A 提交全部 `=`（补丁逐字相同、仅基座变化），156 内容仅存在于新基座。

### 9.1 判定

**PASS —— C-1 闭环，可合并（O-7/O-8 新登记，非阻断）**

### 9.2 复核项逐条

- **a（reconcile 恢复 Run；§1A-4 违规消除）——成立**。`⑥.5` 捕获 `SemPortError::IdempotencyConflict` → `port.get_execution(run_id, None)`（port/SDK 既有读面，**零新增 client 方法**——修复仅触 2 文件，SDK 零改动）：
  - 快照在场（`Modified`）→ 构造受理（`accepted_at` = 快照 `observed_at`，`reconciled=true`）流经 **⑦ 原样落账**：条件 UPDATE `SET executor_kind='sem' WHERE id AND project_id AND sem_request_id=$3 AND executor_kind IS NULL`（updated==1 才写）→ `sem_dispatch_submitted` 审计（after_data 增 `reconciled` 布尔，additive）+ `sem_submitted` run 事件，同事务提交 → `sync_round`（候选 = `executor_kind='sem' AND status IN queued/claimed/running`）接续驱动。测试 `dispatch_round_reconciles_409_to_accepted_execution`：submitted=1、`read_calls=[run_id]`、**本轮仅一次提交（409 后不再轮换重提）**、下一轮零候选零调用；审计 `reconciled=true` + `accepted_at` = 快照时刻。
  - §1A-4 对照：409 + 快照在场路径**不再发出任何重试提交**（同键不同载荷的再 issuance 消除）；409 + 404 路径的重提见 c。其余提交失败（传输等）维持既有同键重试语义，注释明示「若此前已被受理，将在 409 reconcile 路径闭环」——歧义结局经一次 409 对账收口，不再无限循环。
- **b（落账幂等）——成立**。⑦ 条件 UPDATE 的 `sem_request_id` 匹配 + `executor_kind IS NULL` 双条件保持；`if updated == 1` 包裹审计与事件（竞态 0 行 → 零双写、返回 false）；派发候选与 ② 锁内复核均排除 `executor_kind='sem'` 行 → 已落账 Run 不会再进入 prepare_and_submit。测试直接断言第二轮 `again=0` 且 `port.calls().len()` 不变。
- **c（404 → 轮换重提语义正确）——成立**。GET 以 `execution_id`（= run_id）对账：404 = SEM 无 execution 行；SEM 受理面 inbox 与 execution 同事务插入（legacy 行亦 JOIN execution）→ 404 蕴含无 inbox 行 → **无已存 canonical payload**，重提是该 execution 的首次有效提交，INSERT 不可能冲突；且轮换后的新凭据本次随载荷到达 SEM → harness 认证有效。测试 `dispatch_round_rotates_and_resubmits_after_409_reconcile_404`：首轮跳过零落账（executor_kind NULL、queued），次轮同键 + value 必变重提成功（`reconciled=false` 正常落账）。
- **4 新测试逐个读毕**：409-found / 409-404 / 409-GET 传输失败 / 直接 404（无 409 前提，断言**不触发读回** `read_calls().is_empty()`）四分支齐备；mock 增 `reads` 脚本面 + `read_calls` 记录，**未预置而调用 `get_execution` 即 panic**（`read script exhausted`）——8 项既有用例均未预置读脚本，延续「派发步不得读执行」不变式（panic 文案变化，语义不变式保持）；既有 8 项随迁零弱化（重试复用测试原断言全保留）。
- 模块文档补 reconcile 纪律段（锚定 §1A-4/§3「AI-PM reconciles or retries with the same key」）✓；`NotModified` 防御分支（无条件读经 adapter 不可达；出现即视为在场、`accepted_at` 如实留空）✓。

### 9.3 新登记观察（非阻断）

- **O-7（reconcile 恢复路径的 SEM 侧凭据滞后）**：轮换先于提交（载荷需明文）不可移序；409 到达时本轮已撤销 SEM 持有的旧凭据 C1（`revoke` 在复用路径无条件先行），而 reconcile 后新凭据 C2 **无线路操作可送达 SEM**（执行行凭据为首次提交的 C1 密文）。恢复的执行被 claim 后，runner 兑换得 C1 → ai-pm `device_credential::resolve` 约束 A ④（`credential_revoked_at` 非空即拒，亲读）→ 401 → harness 无法自取任务上下文 → 该次执行失败。后果界定：**诚实失败 + 既有业务重试恢复**（失败 run 终态化；claim 侧 `attempt_no+1` + `supersedes_run_id` 新建 Run——亲读 claim.rs/port.rs——新 Run = 新 execution_id = 新设备新凭据），无卡死态；触发面 = 歧义结局窗口（SEM 已受理但响应丢失）。与 C-1 的「永久毒丸」对比为有界代价，不阻断合并。**建议后续改进（登记不实施）**：重试轮在轮换前先做 reconcile 探测（GET 在场 → 直接落账且**不触碰凭据** → C1 保持有效、恢复的执行反而可正常工作；404 → 才轮换重提）。
- **O-8（accepted_at 溯源口径）**：reconcile 路径审计 `accepted_at` 复用快照 `observed_at`（SEM 快照观察时刻），非 SEM 受理原始时刻；`reconciled=true` 标记已如实区分来源；`NotModified` 防御分支留空。可接受。

### 9.4 门禁亲跑（评审独立复跑，@ `f18b179e`）

| 门禁 | 结果 |
|---|---|
| fmt（CI 同参 `3bf5ffe1..f18b179e`） | 变更 10 文件 clean（exit 0） |
| clippy 变更四包 `-D warnings` | **PASS**（52.21s） |
| Windows workspace 全测（nextest + doctest，DATABASE_URL → sem-test-pg-wt154） | **2015 tests run: 2015 passed, 0 failed, 1 skipped——一次全绿**（无 goal_chat/runner flake、无 53200）；4 新 reconcile 用例逐一 PASS；doctest 9 段全绿；脚本 exit 0 |
| Linux 容器抽验（rust:1 + openssh/git identity 预装） | `sem_dispatch` **12/12**（4 新用例在内）、`integration_sdk_smoke` 10/10、pm-api `repositories` 11/11（ssh-keygen 环境面）、pm-application `delivery` 24/24（git 环境面）——**4 套件 57/57** |
| 实现方 Linux 全量日志交叉核对（`linux-full-suite-c1.log`） | **229 套件 / 2017 nextest passed（+1 doctest）/ 0 FAILED / `LINUX_SUITE_EXIT=0`**——「一次全绿」实质成立；声明数字「2019/0」与本人清点差 1–2（计数口径），非实质 |
| 实现方 Windows 53200 工件核验（`full-suite-c1.log`） | 15 targets / 85 failures——**344 处 panic 全部为 sqlx 迁移装配 `53200 out of shared memory`（hint=提高 max_locks_per_transaction），非 53200 panic 计 0** → 「有效 0 真失败」声明成立。定性：Postgres 锁表共享内存容量（`max_locks_per_transaction × max_connections` 启动期固定）在并行迁移风暴下耗尽，失败点在迁移应用（测试逻辑之前）、带 PG 原生 hint、且本评审独立全测（温模板库）一次全绿未复现——**环境工件成立，非代码缺陷**；`rerun-app` 196 / `rerun-api` 107 / `rerun-infra` 0 FAILED（重建后定向全绿）佐证 |

### 9.5 结论

C-1 复核项 a/b/c 全部成立，修复正确性核验通过（4 分支测试 + mock 不变式 + 零新增读面），rebase 保真 `=`，门禁独立复跑全绿。**C-1 闭环：`feat/dispatch-bootstrap-fill` @ `f18b179e` 可合并（控制会话 ff 动作）；O-7（凭据滞后 + reconcile-先行改进建议）随 v1 缺口清单跟踪。**
