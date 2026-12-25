# DEV-REVIEW-154-WPB — DEV-TASK-154 WP-B（SEM 执行路径接受面）独立评审报告

- 判定：**PASS WITH CONDITIONS（有条件通过）**——WP-B 实体（接受面校验、票生命周期、迁移设计、红线、schema 同步、wire additive 零破坏）全部核证通过；两项**合并前硬条件**（C-1 SDK workspace 编译修复、C-2 rebase + 迁移重编号）与一项**登记勘误**（C-3）须在合并动作前闭合
- 评审对象：`Idevance/sem` 分支 `feat/execution-bootstrap-accept` @ **`52b70b5`**（6 提交，14 文件 +1483/−9，merge-base = 基线 `7431a84`）
- 基线：sem `origin/main @ 7431a84`（分支派生点）；评审时点 sem `origin/main` 已前进至 `c0f775a`（DEV-TASK-145，含已部署迁移 0015_computer_deleted_audit_action——见 C-2）
- 评审代理：独立全新会话（WP-B 实现方与控制会话之外）；实现仓全程只读（门禁在独立 worktree `smark-sem-wt154` 亲跑）
- 日期：2026-12-25

## 0. 判定与条件总览

**实体面全部通过；门禁面有一处实质性缺口。** 主工作区四门（Windows 279/0、Linux 容器 282/0、fmt、clippy）亲跑与声明逐位一致；SDK 门「16/0」经复现确认其真实范围仅为 `idevance-sem-protocol` 单包——`sdks/rust` workspace 整体在评审对象 HEAD（及其后全部 5 个提交）**编译失败**（E0063，测试代码，双平台复现），即「SDK 16/0」作为 SDK workspace 级门禁声明**不成立**。另发现分支基于过期基线，其新增迁移号与主线已部署迁移 0015 **冲突**，合并前必须重编号。

| 编号 | 类型 | 内容 | 阻断性 |
|---|---|---|---|
| C-1 | 缺陷+门禁 | `sdks/rust/crates/idevance-sem-sdk/tests/client_wiremock.rs:71` 结构体字面量缺 `bootstrap`/`credential` 两字段 → SDK workspace `cargo test --workspace` 与 `cargo clippy --all-targets -- -D warnings` 编译失败（E0063，Windows 与 Linux 容器双复现）。修复为两行字面量补齐（`bootstrap: None, credential: None`，无 wire 语义影响——`skip_serializing_if` 下 None 成员不序列化，legacy wire 逐字节不变已由 protocol 测试证明）。**合并前实现方须补修复提交，并按 workspace 全量范围补跑 SDK 门禁（test + clippy）至绿** | 合并前硬条件 |
| C-2 | 集成 | 分支基于 `7431a84`，落后主线一个提交：sem `origin/main @ c0f775a` 已含 `migrations/0015_computer_deleted_audit_action.sql`（DEV-TASK-145，且已部署上线——dev-ai-om `a21b4a3c` 登记原文「0015 上线」）。分支新增 `0015_execution_bootstrap_ticket.sql` 与之**同号不同文件**，合并即 sqlx 迁移号碰撞（部署库 `_sqlx_migrations` 已占用 version 0015）。**合并前须 rebase 至主线并重编号为 0016**；两文件零表交集（145 0015 改 `identity_audit_event`，分支 0015 改 `execution`/`runner_setup_ticket`/`runner_install_audit`），顺序应用无交互；分支内零代码引用「0015」号（grep 核验），重编号为纯文件改名。rebase 冲突面：145 变更（Cargo.lock/Cargo.toml/cli.rs）与分支 14 文件零交集，预期干净 | 合并前硬条件 |
| C-3 | 勘误 | 「SDK 16/0」声明须按真实范围勘误登记：该数字仅在 `cargo test -p idevance-sem-protocol`（protocol 单包，不编译 `idevance-sem-sdk`）下成立（评审双平台复现 16/0）；`sdks/rust` workspace 级门禁自 `7fc84f0` 起任一提交上均为红。「fmt/clippy 双 clean」同因 C-1 仅在主工作区范围成立（`sdks/rust` workspace clippy 编译红）；主工作区范围的双 clean 属实（容器亲跑 exit 0） | 登记勘误 |

维持登记的观察项（不阻断）：§10 O-1…O-6。

## 1. 评审材料与版本记录（实际加载）

| 材料 | 版本/对象 | 加载方式 |
|---|---|---|
| PLATFORM-001 0.3（Approved） | dev-ai-om fetch 后 `git show origin/main:protocol/IVP-SEM-PLATFORM-001.md`，blob **`67c5081c`**（两次 fetch 后复核一致；评审期间 origin/main 由 `c236efaf` 前进至 `a21b4a3c`，blob 未变） | 全文读入 |
| DEV-决策-027（T-1…T-11 裁决） | dev-ai-om `docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md`（内容在 `a21b4a3c`↔`c236efaf` 零 diff） | 全文读入 |
| DEV-TASK-154 任务档 §2 WP-B | `docs/开发/任务/DEV-TASK-154-派发桥实现三工包.md`（同上零 diff） | 全文读入 |
| 135 票模式先例 | sem `7431a84`（基线）：`install_api.rs` redeem 面 + `migrations/0012/0013` 票表/审计 DDL | 代码亲读 |
| 评审代码 | sem `52b70b5` 全量 diff（`git diff 7431a84 52b70b5`，14 文件逐一过）+ 关键文件整读（execution_api.rs、data_api.rs claim_once、install_api.rs 铸造/redeem、credential_vault.rs、state.rs、runner_data.rs、迁移 0015、schema/OpenAPI、全部新增测试） | worktree 只读 |

审计轨迹衔接：本评审以 DEV-REVIEW-151（设计独立评审 PASS WITH CONDITIONS + 修订轮 1 定向复核 PASS）与 DEV-决策-027（Owner「按推荐」全批）为上游依据；DEV-TASK-154 任务档 Status = Authorized · Activated（WP-B 先行授权成立）。既往实现审计最相邻者 = DEV-REVIEW-145（其 §6 flaky 判定与 §5.1 环境工件先例在本报告 §8 直接复用比对）。

## 2. 要点 1：additive 零破坏（硬门）——**通过**

1. **wire 层**：`ExecutionRequest` 新增 `bootstrap`/`credential` 均为 `#[serde(default, skip_serializing_if = "Option::is_none")]` 的 `Option` 成员——缺省时序列化零键出现，legacy 形态逐字节复现。测试锚：`execution_without_bootstrap_keeps_legacy_shape`（反序列化→再序列化与原 JSON 全等 + 两键缺失断言）。
2. **SEM 受理面**：`validate_bootstrap_pair` 首分支 `(None, None) → Ok(None)`，不触 vault、不改校验路径；INSERT 新六列以 `Option` 绑定，legacy 全 NULL。测试锚：`no_bootstrap_submission_stays_byte_compatible`（无 vault 装配下 legacy 提交 Accepted + 新列 NULL 断言）+ `bootstrap_without_vault_is_fail_closed_503`（同一服务端 legacy 不受 vault 缺席影响）。
3. **claim/redeem/上报**：`DeliveryOffer` 两新成员同 `skip_serializing_if`；测试锚 `legacy_delivery_claims_without_ticket_surface`（legacy 派发载荷零新增键 + 零票行）。redeem 端点与 `redeem_setup_ticket` 服务函数零改动（diff 仅新增铸造函数），一次性/TTL/兑换即吊销语义为基线原样。
4. **allocator 零改动**：`claim_once` 候选查询逐行对照基线——WHERE 全部准入谓词逐字保留，`ORDER BY d.created_at LIMIT 1` 原样；唯一形式差异 = 内层子查询别名 `e`→`ex`（避免与新增外层 `JOIN execution e` 撞名，语义恒等）；JOIN 1:1（`execution.execution_id` PRIMARY KEY，`migrations/0001` 亲读），无基数变化。新增六列经 JOIN 取出但不进入准入谓词。
5. **无新增必填**：两成员均 optional；deny_unknown_fields 于 `ExecutionBootstrap`/`ExecutionCredential`/`ExecutionMcpRegistration` 每层保持（schema `additionalProperties: false` 同步，§7）。
6. **结构面修改的最小性**：仅测试构造点字面量需补字段——`runner_data_channel_live_socket.rs` 已补（`bootstrap: None, credential: None`）；`sdks/rust` 的 `client_wiremock.rs` **漏补**（→ C-1）。

## 3. 要点 2：校验矩阵——**通过（13 例 typed 400 + SDK 层各 400）**

受理面 `validate_bootstrap_pair` 逐条款核验（全部测试断言到 detail 子串，`bootstrap_rejection_matrix_is_typed_400`）：

| 条款 | 实现 | 测试 |
|---|---|---|
| `bootstrap_reference` UUID 解析 | `Uuid::parse_str` 失败 400 | "not-a-uuid"/空串两例 |
| D27-2 同值（=execution_id） | 解析后相等比较，不等 400 | 异 UUID 一例 |
| D27-3 词表单值 | 常量 `BOOTSTRAP_INSTRUCTION_PROFILE_V1`（"opencode-cli-bootstrap-v1"）不等 400，fail-closed | v2/空串两例 |
| `launch_metadata` 非空 | `!is_empty()` → 400 | 注入 task_id 一例 |
| 成对在场 | `(Some,None)`/`(None,Some)` 各 400 | 两例 |
| credential 值域 1..8192B | 空/8193 各 400 | 两例 |
| key_id 1..128 | trim 后校验 | 空一例 |
| MCP 注册 | server_name 1..128 / header_name `[A-Za-z0-9-]{1,64}` / url 无 query/fragment 的 http(s)（复用 `is_plain_http_url`，与 135 同强度） | 三例 |
| 未知键 | wire 各层 deny_unknown_fields（SDK roundtrip 3 例）+ 受理面同一 serde 引擎 parse 400 | SDK 层承载 |

矩阵后正例仍受理（fail-closed 未误伤）。幂等交互：`payload_value` 含两新成员 → 同键同载荷 replay = Duplicate（新 message_id 重放测试）、同键不同凭据 = 409 IDEMPOTENCY_CONFLICT（测试各一）。校验先于 inbox 检查执行（含 replay 重校验；vault 中途摘除时 replay 503 而非 Duplicate——fail-closed 方向，可接受）。

### 3.1 launch_metadata 张力裁决确认（跨工包张力点，明示）

**严格读法的契约依据成立**：PLATFORM-001 0.3 §3.1 `launch_metadata` 行为规范原文为 "v1: must be the empty object `{}`. New fields enter only via protocol revision with per-field definitions"——0.3 已由 Owner 批准（blob `67c5081c`），该句是批准文本的规范语义，非实现侧自选解释。SEM 受理面 400 强制非空拒绝与该文本逐字一致。

**明示结论：WP-A 必须发 `{}`。** DEV-TASK-154 任务档 WP-A §2.1 的 `launch_metadata` = {task_id, project_id, product_id?} 最小集**在 0.3 下不可发送**（SEM 将 400）；WP-A 启用时 `launch_metadata` 恒为字面 `{}`，任何字段进入须走协议增量修订（届时 SEM allowlist 与受理校验同步扩展）。本张力应在 WP-A 派发与实现中显式登记，避免 WP-A 按任务档字面实现后被 SEM 拒收。SDK 类型层（`BTreeMap<String,String>`）与 json-schema（`additionalProperties: {type: string}`）按 wire 类型建模、由 SEM 受理面承载 v1 策略——三层一致，策略锚点在 SEM 400（O-3 记录类型层不禁空的非对称性）。

## 4. 要点 3：票生命周期——**通过**

- **事务内铸造**：`mint_execution_setup_ticket_tx` 接收 claim 事务句柄，票行 INSERT 与绑定状态迁移同事务；铸造失败（含 vault 缺席预检与行内一致性防御检查）→ `tx.rollback()` 整拍回滚 → `ClaimOutcome::TicketMintFailed` → 503 `EXECUTION_TICKET_MINT_FAILED`（runner 退避重试，投递保持 queued）。**无票 bootstrap 派发不可能**：结构上（铸造失败即无响应载荷）+ 测试 `bootstrap_claim_without_vault_fail_closed_503_and_delivery_stays_queued`（503 + state=queued + 全库零票行断言）。
- **一次性 redeem 零改动**：redeem 复用基线 `redeem_setup_ticket`（`FOR UPDATE` + `redeemed_at IS NULL` 更新 + 兑换即吊销同事务 + 同码无 oracle）。测试：首兑 200 回带凭据与 MCP 注册 echo → 二兑 404 `TICKET_UNKNOWN`。
- **(runner, execution) 绑定**：票行 `runner_id` + `execution_id` + `harness_profile`=execution 的 profile、`command_id NULL`（DB CHECK 互斥）；投递定向隔离（错 runner poll 零投递、正确 runner 恰一票，`wrong_runner_cannot_claim_or_receive_bootstrap_ticket`）；重复 claim 不重发（投递已非 queued → 零第二派发 + 票计数=1）。绑定强制点 = 签发时与投递通道；redeem 端点按 135 平价为票据知识证明、不再核 session runner ↔ 票 runner（O-2 如实记录，非本分支引入）。
- **TTL 900s**：`SETUP_TICKET_TTL_SECS = 15*60`（install_api.rs:1781，135 同常量），claim 传参铸 expires_at；过期→同码 404 无 oracle（基线语义）。
- **vault 加密**：受理面 `vault.encrypt`（AES-256-GCM，随机 96bit nonce，AAD `sem-install-credential-v1`，与 135 同域）一次性经手明文；落库 `credential_blob` 密文 + `key_id` + `fingerprint`（sha256 前 16 hex）。claim 复制密文**全程不经手明文**；明文第二次出现 = redeem 响应（基线唯一解密点）。vault 缺席：受理 503 `BOOTSTRAP_VAULT_UNAVAILABLE`（retryable）+ claim 预检/防御双 503。
- **装配同一性**：受理面 `SemState.vault` 与 claim/redeem 面 `RunnerChannelState.install.vault` 为两个独立实例，但均由同一 `SEM_INSTALL_CREDENTIAL_KEY` 经 `CredentialVault::from_env` 装配（main.rs:115-130 + InstallChannelConfig::from_env 亲读）——密钥材料一致，加解密互操作成立；实例重复为轻微冗余（O-1）。

## 5. 要点 4：迁移 0015——**设计通过；编号冲突 → C-2**

- 六新列全部可空 + `ck_execution_bootstrap_shape` 同在同缺 CHECK（NULL = legacy 逐字节不变）；`credential_fingerprint` ≤16 CHECK 与 135 存储侧同构。
- `runner_setup_ticket.execution_id UUID` 可空 + `ck_setup_ticket_binding_shape ((command_id IS NULL) = (execution_id IS NOT NULL))`：恰一在场，互斥且成对——135 安装路径票（command_id 绑定）存量行全部满足（command_id 非 NULL → execution_id 必须 NULL），迁移零数据回填、纯 additive。部分索引 `idx_setup_ticket_execution WHERE execution_id IS NOT NULL`。
- `runner_install_audit.command_id DROP NOT NULL`：回滚安全核验——0012 建列 NOT NULL、0013 扩容 action 闭集（`ticket.minted`/`ticket.redeemed` 已在闭集，0015 复用不扩容）；放宽仅对**新执行路径票**（铸产行 command_id 显式 NULL）与 redeem 审计子选择（安装票子选择仍返回 command_id，行为不变）。对照先例：0007/0008/0010 为约束替换先例、0013 为闭集扩容先例、145 0015 同为「DROP + ADD CONSTRAINT」放宽先例——本迁移形态与仓库惯例一致。DROP NOT NULL 为可逆操作（回滚 = 还原 NOT NULL，前提无 NULL 行——执行路径票存续期内若回滚须先清理，迁移自身无 down 段，与 0007–0014 全链惯例一致，不构成新风险）。
- **编号冲突**：见 §0 C-2（与主线已部署 0015 同号，合并前重编号 0016）。

## 6. 要点 5：红线——**全部通过**

- **§3A-2 接口不变量（guidance verify 账面不作凭据锚）**：claim/poll 路径（data_api.rs）与受理面（execution_api.rs）grep `guidance` **零命中**——执行链凭据有效性只经票兑换→harness 自身认证，guidance 面零交互，结构性成立。
- **TB-013（凭据/票明文零落库零日志零审计）**：
  - 落库：execution 行与票行仅密文（测试 `bootstrap_submission_persists_vault_sealed…` blob 无明文断言 + 票行 blob 无明文断言）；
  - 日志：新增代码路径全部 `tracing::error!` 仅 error 对象/静态串（encrypt failed / vault unavailable / mint failed / missing registration 四处亲读），零值输出；
  - 审计：`ticket.minted` detail 仅 scope/ticket_id/票指纹/execution 绑定/凭据 key_id+fingerprint；`ticket.redeemed` 基线原样仅票指纹。测试逐条断言 detail 不含票值与凭据明文（mint+redeemed 两行恰在）；
  - 响应面：400 detail 全静态条款串，不回显值。
- **D-04 通道签名回归（D27-9 候选①）**：受理面验签中间件与响应签名器零改动（state.rs 仅增 vault 字段，D-04 密钥装配路径原样）；全部新增测试经 SDK 签名客户端行走 D-04 全签链；基线负例（`bad_signature_is_rejected_unverified` 等，279 内）全绿。注：SDK 侧 wiremock 客户端回归因 C-1 在 HEAD 不可编译——其恢复随 C-1 闭合（该测试断言的是 SDK 客户端 D-04 行为，基线绿，修复字面量后语义不变）。
- **supervision_mode 仅落库零消费**：分支 diff 中 supervision_mode 仅出现在测试夹具字面量（值不变）与 schema 既有 enum 上下文行；分配/准入谓词零引用（§2 第 4 点已证），heartbeat admission 零触碰。D27-1 严格声明性语义成立。
- **§3A-1/§3A-3**（派发命令内容分离 + 不得从派发内容推断业务语义）：claim 载荷新增成员 = instruction_profile + setup_ticket（D27-10 派发载荷附带通道）+ 引用 v1=execution_id 不另设成员——均在裁决范围内；SEM 侧无任何从 bootstrap/prompt 推断任务身份的路径。
- **`credential` 成员与 §3A-1/§3.2 文面张力（如实披露）**：0.3 §3A-1 派发命令封闭枚举与 §3.2「dispatch command MUST NOT contain cpk_ values」的文面未给 Platform→SEM 提交载荷内的凭据供给成员留位；该成员由 DEV-决策-027 §2 授权的 DEV-TASK-154 任务档（WP-A §2.2「凭据进 execution 提交载荷」/WP-B §2.2「由派发载荷 credential 字段带入」）+ §11.1「票的 wire 成员未由 0.3 定义——随 DEV-TASK-154 以 additive 修订进入」承载。实现与授权任务档逐字一致；**中心记录 additive 修订必须随之落地并显式收编该成员**（含对 §3A-1/§3.2 的 sanctioned 例外表述：设备租约凭据、SEM vault 密封、派发命令本身仍零凭据、runner 仅经票触达）——归控制会话合并登记动作（O-4）。在中心修订落地前，不得启用 WP-A 凭据供给。

## 7. 要点 6：schema/OpenAPI 同步——**通过（provider 侧）；中心记录未动 = 预设动作待办**

- json-schema：`bootstrap`/`credential` oneOf-null 可选 + `additionalProperties: false` 保持；`ExecutionBootstrap`（required 三件、reference uuid format、profile enum 单值、launch_metadata string-map）/`ExecutionCredential`（kind enum cpk_api_key、value ≤8192、key_id ≤128）/`ExecutionMcpRegistration`（header_name pattern 与 DB CHECK 同式）——与 wire/受理校验逐字段一致。
- OpenAPI 草稿：ExecutionRequest 增两属性 `$ref` 至 json-schema defs（沿既有 envelope 引用模式），无语义分叉。
- fixtures 校验亲跑绿：`python -I scripts/validate_sem_payload_fixtures.py` → 19 runner / 3 platform / 7 SEM events + negatives 全过（与提交声明逐位一致；正例 fixtures 未增 bootstrap 形态例——覆盖由 Rust roundtrip 承载，O-6）。
- **中心记录（dev-ai-om PLATFORM-001）未动 = 与提交声明一致，且为 §11.1 预设序列**（「随 DEV-TASK-154 以 additive 修订进入」）。待办清单归控制会话：`credential`/DeliveryOffer 新成员收编 + §3A-1/§3.2 例外表述（§6 末条）+ 票 TTL/租约续期 TBD 维持登记。

## 8. 要点 7：门禁亲跑——主工作区四门全绿齐平声明；SDK 门范围缺口（C-1/C-3）

| 门禁 | 评审亲跑 | 实现方声明 | 判定 |
|---|---|---|---|
| Windows workspace 全量（rustc 1.100.1，PG = sem-test-pg-wt154 容器 postgres:16 @127.0.0.1:15433，DATABASE_URL 装配后） | **279 通过 / 0 失败**（27 个测试二进制，cargo exit 0；日志 `/d/review154-win-test.log`） | 279/0 | 一致 |
| Linux 容器全量（`10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4`，uid 1000，`--network semtest` → `sem-test-pg-wt154:5432`，CARGO_HOME/TARGET 沿实现方外置缓存 `/d/projects/sem-wt154-container-{cargo,target}`，挂载点 `/work`） | **282 通过 / 0 失败**（cargo exit 0；日志 `/d/review154-container-test2.log`） | 282/0 | 一致 |
| 容器 `cargo fmt --all -- --check` | exit 0 零输出 | clean | 一致 |
| 容器 `cargo clippy --all-targets -- -D warnings` | exit 0（日志 `/d/review154-fmtclippy.log`） | clean | 一致 |
| SDK `cargo test -p idevance-sem-protocol`（Windows + Linux 容器双跑） | **16/0** 双平台 | 「SDK 16/0」 | 数字复现；**范围 = protocol 单包**，不含 `idevance-sem-sdk` |
| **SDK `cargo test --workspace`（真实 SDK 门范围）** | **编译红 E0063**（`client_wiremock.rs:71` 缺 `bootstrap`/`credential`）双平台 | （未按此范围声明） | **红 → C-1** |
| **SDK `cargo clippy --all-targets -- -D warnings`** | **编译红（同因）**双平台 | 「双 clean」（主工作区范围下成立） | 主工作区一致；**SDK workspace 红 → C-1/C-3** |
| fixtures 校验器 `validate_sem_payload_fixtures.py` | 19/3/7 + negatives 绿 | 同 | 一致 |

环境工件核验（两项，均非分支缺陷）：

1. **runtime_role_boundary 基线同败声明——属实**。容器初装超级用户为 `sem`，测试 `runtime_role_real_login_ledger_readonly_and_no_escalation` 断言 `SET ROLE postgres` 恒 42501，该断言要求集群存在名为 `postgres` 的角色（缺角色时 PostgreSQL 返回 42704「role "postgres" does not exist」，断言失败）。评审**删除该角色后亲跑复现**，失败消息与实现方声明逐字一致（`role "postgres" does not exist` @ runtime_role_boundary.rs:1324）；测试文件对基线 `7431a84` **diff = 0 行**（逐字节一致），同环境基线必同败——环境工件定性成立，非本分支引入。角色已按原属性（NOLOGIN/NOSUPERUSER）复建，单测恢复绿。实现方门禁跑法即在此装配上达成 279/0 与 282/0。
2. **评审首跑容器 277/5 环境工件（本评审自曝）**：首跑以 `/worktree` 挂载复用实现方 `/target` 缓存，缓存测试二进制编译期内嵌 `CARGO_MANIFEST_DIR=/work`（实现方挂载点），5 个 `runner_identity_crypto_vectors` 用例读 fixture 失败（panic 路径 `/work/tests/...` 亲读于日志）。改挂 `/work` 重跑 282/0——与实现方数字一致；该 5 失败与代码无关。

## 9. 要点 8：残差披露评估——**两项如实，可接受（附条件）**

1. **payload_hash 覆盖含凭据完整载荷**：属实——`canonical_payload_hash(to_value(payload))` 覆盖含 `credential.value` 明文的规范化 JSON，32 字节 SHA-256 落 `inbox.payload_hash`（原始载荷不落库，INSERT 列清单亲读）。无盐 SHA-256 抗猜测性**成立但以凭据熵为条件**：inbox 只读攻击者反推凭据须对「规范化载荷全文」做原像/字典攻击，凭据值由 ai-pm 设备 REST 签发（WP-A 域）——**该残差的可接受性以 WP-A 凭据高熵 minting 为前置**，须在 WP-A 评审中作为验收项核验（SEM 侧无法自证）。登记为 WP-A 前置条件。
2. **poll 丢失恢复 = release + 重派新 execution、不重发票**：属实且结构闭合——claim 事务原子提交绑定+票；票值仅存在于该次 claim 响应；响应丢失后投递已非 queued、同 execution 重复 claim 零重发（测试锚）；孤儿票 TTL 900s 自然过期（无人可兑——bearer 知识证明）；恢复路径 = AI-PM 快照发现已绑定未 receipts → 显式 release（fencing）→ 新 execution 提交 → 新 claim 新票。残差语义与 D27-10「签发时机 = claim 绑定时」精确一致，可接受。
3. 追加如实披露（§6 末条）：`credential` 成员在中心记录收编前处于「已实现、待协议化」状态——发布次序纪律（SEM 接受面先行、WP-A 后启用）下风险受控，但 WP-A 启用前中心 additive 修订必须落地。

## 10. 发现清单（全量）

**条件（见 §0 表）**：C-1（SDK workspace 编译红，合并前修复+补门）、C-2（迁移 0015 号冲突，合并前 rebase+重编号 0016）、C-3（SDK 门范围声明勘误）。

**观察项（不阻断，登记即可）**：

- **O-1**：凭据 vault 双实例装配（`SemState.vault` 与 `InstallChannelConfig.vault` 同 env 键各自实例化）——功能等价，后续可合并单 Arc 传递；不构成密钥域分离问题（同一密钥同一 AAD 同一 blob 族）。
- **O-2**：redeem 端点不核 session runner ↔ 票 runner（票据知识证明 + data-channel 会话 gate）——135 平价、本分支零改动沿用；若需收紧须 INSTALL-001 增量另线。
- **O-3**：json-schema/Rust 类型层对 `launch_metadata` 仅 string-map 强类型，v1 `{}` 策略由 SEM 受理 400 承载（schema 注释已注明）——三层分工一致；如需类型层封死可在协议修订时加 `maxProperties: 0`。
- **O-4**：中心记录 additive 修订待办（收编 `credential`/DeliveryOffer 成员 + §3A-1/§3.2 例外表述），与合并/登记同批，先于 WP-A 凭据供给启用。
- **O-5**：执行路径 503 `EXECUTION_TICKET_MINT_FAILED` 会让长轮询立即返回（不静默续等）——runner 侧退避语义由 WP-C 消费；单槽+queued 保持下无队头阻塞面（评审认可实现方同构论证，135 poll offer-withheld 先例）。
- **O-6**：`payload-fixtures-v1.json` 未增 bootstrap 正例形态（roundtrip Rust 测试承载覆盖）；建议随中心记录修订补 fixtures（非必须）。
- **WP-A 前置**：凭据高熵 minting 核验（§9.1）；`launch_metadata` 恒 `{}`（§3.1 结论）。

## 11. 验收建议

1. 控制会话将本报告 C-1/C-2 退回实现方闭合：C-1 = 两行字面量修复提交 + `sdks/rust` workspace 级 test/clippy 补门至绿；C-2 = rebase 至 sem `origin/main`（当前 `c0f775a`）+ `0015_execution_bootstrap_ticket.sql` 改名 `0016_…`（内容无需改动）。两项均为机械修复，不触发实质重评审；修复后由控制会话核验修复提交 diff 仅含声明范围即可放行 Owner 验收。
2. C-3 勘误随合并登记写入任务档/交付记录：「SDK 16/0 = protocol 单包范围；SDK workspace 门禁修复后按 workspace 范围另记数字」。
3. 合并登记同批落地 O-4 中心记录 additive 修订（含 launch_metadata=∅ 对 WP-A 的明示与 credential 成员收编）。
4. Owner 验收门不因 O-1/O-2/O-5/O-6 阻断。

## 12. 整改轮定向确认（2026-12-25 追加；C-1/C-2/C-3 闭环核证）

整改提交链：6 原提交改写 rebase 至 sem `origin/main @ c0f775a`（新 SHA `f11bcc2`/`bd56be1`/`511a28e`/`9e588b5`/`17a2b12`/`784915a`）+ 三整改提交 `0c85092`（C-1）/`8cdbfd0`（C-2 重编号 0015→0016）/`7f1e5c0`（约束放宽，评审后新增语义变更，本节专项确认）。

### 12.1 全树 delta 核证（无未声明变更）

`git diff 52b70b5 7f1e5c0`（13 文件 +2029/−25）分解：(a) 145 rebase 内容（cli.rs/computer_admin.rs/runner_install.rs/identity_ports.rs/两测试文件/Cargo 与 0015_computer_deleted_audit_action.sql——DEV-REVIEW-145 已评审范围，其中 install_api.rs 的 19 行经逐行比对 = 145 T-3 自检收窄，非整改混入）；(b) 整改面仅两文件：client_wiremock.rs +2（恰为 `bootstrap: None, credential: None` 字面量，无语义）与迁移改名+放宽（下节）。**六个原语义提交内容与初版评审对象一致（除迁移改名/注释）。**

### 12.2 `7f1e5c0` 约束放宽——可接受，确认

- **定性属实**：`runner_setup_ticket.command_id` 自 0013 起即 nullable 且无形状约束——裸票行（双 NULL）是既有许可形态；145 FK 图谱测试的夹具 INSERT（列清单亲读，无 command_id/execution_id）合法使用该形态。初版 XOR CHECK（`(command_id IS NULL) = (execution_id IS NOT NULL)`）对该既有许可空间构成 retroactive 收紧，23514 失败为真回归。**初版评审缺口如实登记**：当时核验了存量行全部满足 XOR，但未核验「schema 既有许可空间被收窄」这一面——放宽整改定性正确。
- **放宽形态核验**：`CHECK (NOT (command_id IS NOT NULL AND execution_id IS NOT NULL))`——双绑禁令（命令票/执行票互斥）为语义承重面，完整保留；裸票行恢复 0013 以来原状（非本分支引入的许可）；部分索引与 redeem 审计子选择不受影响；迁移注释如实记载成因与纪律归属。
- **应用层纪律**：两个铸造函数保证逐路径绑定——执行路径 `mint_execution_setup_ticket_tx` 恒写 `execution_id`、`command_id NULL`（测试断言 row.command_id IS NULL）；安装路径铸造恒写 `command_id`（135 测试锚定）——本整改轮零触碰（树形 diff 已证）。
- **原位修改安全**：0016 从未部署（分支未合并；sqlx::test 临时库逐测重建），部署库仅有主线 0001–0015。
- **结论：①放宽可接受**——互斥不变量保留 + 应用层纪律有测试锚 + 未部署前提成立 + 文档如实；比初版 XOR 更正确（不 retroactively 收窄既有许可空间）。

### 12.3 ②补充建议（均非阻断，不阻塞合并）

1. **建议（登记即可）**：补一条 schema 级负例测试——INSERT 双非空（command_id + execution_id 同置）→ 断言 23514，把互斥不变量钉死在测试面，防未来约束编辑回归（当前测试仅锚定单侧绑定形态，无双绑直接断言）。
2. 不需 DB 侧补强：裸票行仍受 `runner_id`/`computer_id` NOT NULL 约束（0013 既有），无孤儿面；部分索引 `WHERE execution_id IS NOT NULL` 语义不变。
3. WP-A 派发无需因本放宽变更（领取面行为零改动）。

### 12.4 整改头 `7f1e5c0` 门禁亲跑（全部评审自跑）

| 门禁 | 结果 | C-1/C-2/C-3 对应 |
|---|---|---|
| Windows workspace 全量 | **286 通过 / 0 失败**（exit 0；含 `full_fk_graph_deleted_child_first_and_ledgers_retained … ok`——23514 触发测试经放宽后转绿；日志 `/d/review154-win-test-r2.log`） | C-2（rebase 组合树） |
| Linux 容器全量（同 §8 配方，挂载 `/work`） | **289 通过 / 0 失败**（exit 0；含同测试 ok；日志 `/d/review154-container-test-r2.log`） | C-2 |
| Windows fmt/clippy | 双 exit 0 | — |
| Linux 容器 fmt/clippy | 双 exit 0 | — |
| **SDK workspace 全量（Windows）** | **41 通过 / 0 失败**（16 protocol + 25 sdk client）+ `clippy --all-targets -D warnings` exit 0 + fmt exit 0 | **C-1 闭环** |
| **SDK workspace 全量（Linux 容器）** | **41 通过 / 0 失败** + clippy exit 0 | C-1 双平台闭环 |
| fixtures 校验器 | （本轮未复跑；本轮 delta 不触 fixtures/协议面——树形 diff 已证） | — |

**C-3 勘误落定**：「SDK 16/0」之真实 SDK workspace 数字 = **41/0**（双平台）；按本节数字登记。

**结论：C-1/C-2/C-3 全部闭环，7f1e5c0 确认放行——可合并（rebase 后 ff）。**

## 13. 评审过程与环境记录

- 实现仓全程只读：代码检视经 `git show`/worktree 只读；门禁在既有只读 worktree `smark-sem-wt154`（HEAD `52b70b5`，全程零改动——`git status` 复核 clean）+ 实现方外置容器缓存目录复用；测试库容器 `sem-test-pg-wt154` 沿用实现方保留实例（评审中唯一变更 = runtime_role 角色删除/复建实验，已复原并验证；评审后容器保留可用）。
- 评审证据日志（仓外临时路径）：Windows 全量 `/d/review154-win-test.log`；容器全量两轮 `/d/review154-container-test.log`（277/5 挂载工件轮）与 `/d/review154-container-test2.log`（282/0）；fmt/clippy `/d/review154-fmtclippy.log`；实现方遗留 Windows 门禁日志 `/d/review154-win-test.log`（其 279 passed 与本评审逐位一致，交叉印证）。
- 共享检出并发披露：评审期间 dev-ai-om origin/main 由 `c236efaf` 前进至 `a21b4a3c`（控制会话活跃推入；PLATFORM-001 blob `67c5081c` 两时点复核不变）；sem origin/main `c0f775a` 于评审期间未再前进（推送前再 fetch 复核）。
- 本评审加载的既往审计轨迹：DEV-REVIEW-145（实现独立评审，其 §5.1/§6 环境工件与 flaky 先例为本报告 §8 定性提供直接比对基面）；DEV-REVIEW-151 + DEV-决策-027（设计/裁决上游）。
