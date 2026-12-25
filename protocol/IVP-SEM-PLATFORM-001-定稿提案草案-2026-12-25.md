# IVP-SEM-PLATFORM-001 定稿提案草案（2026-12-25）— 派发桥载荷/触发/回流/身份条款化

- 状态：**已整合并批准（2026-12-25 如实化）——本提案 R-1…R-9 已经控制会话整合入 [IVP-SEM-PLATFORM-001](IVP-SEM-PLATFORM-001.md) 0.3（Approved 2026-12-25，整合后记录 blob `67c5081c`；Owner「按推荐」批准 T-1…T-11 裁决包 [DEV-决策-027](../docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md) + [DEV-REVIEW-151](../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md) PASS + 定向复核 PASS）。本文件转为整合依据候选文本（历史留档），不再独立流转；其规范效力以 0.3 记录为准。批准 ≠ 实现授权（实现归 DEV-TASK-154）**
- 修订：`2026-12-25 修订轮 1` —— 依据 DEV-REVIEW-151 §7 条件 A–G + M2 主线执行轮登记（dev-ai-om `15e83ff5`）+ G-3 修复轮交付登记（dev-ai-om `5c22f06d`；修复提交 window-runner `feat/g3-verify-predicate` @ `d0d3c9e`）：§10 T-10 范围扩充（双 URL 约定/G-3 前置/服务主体子问题/租约续期）、§10+§6 T-9 增候选③叠加、§0+§9 R-9 勘误（原记录无 §15）；C1–C6 对应主干条款（R-1…R-8）零改动（评审口径：定向复核即可）
- 提案目标：原记录 Draft 0.2 → **Draft 0.3**（评审 + 双边确认 + Owner 批准后方可 Approved；§7 既有 breaking 规则不动）
- 作者：M3 设计代理（控制会话派发，2026-12-25）
- 设计依据：[SEM 平台派发桥设计候选 V0.1](../docs/设计/SEM平台派发桥-设计候选-V0.1.md)（同日；含现状核验与全部 TBD 论证）
- 修订权限说明：原记录属 Proposed 状态、bilateral 契约（SEM provider + AI-PM consumer 双边）；本提案仅供评审，**整合入原记录的权力在评审后的控制会话/双方 Owner**。
- 证据基线：ai-pm origin/master `84aaefca`（树 `66a8f581`）/ sem origin/main `7431a84`（树 `fce04eac`）/ window-runner origin/main `9e264b6`（树 `86df4023`）；精确文件 blob 清单见设计候选 §1.1。

## 0. 修订摘要（原 § 编号 → 提案变更）

| # | 原记录位置 | 变更 | 性质 |
|---|---|---|---|
| R-1 | §3（AI-PM to SEM request） | 新增可选 `bootstrap` 对象 + `prompt` 语义收窄 + ai-pm 幂等键生命周期义务 | additive + 语义收窄（经批准生效） |
| R-2 | §1（Purpose and authority）之后 | 新增 §1A「派发触发模型」条款（唯一通道条款化） | 新增条款（对现状的事实条款化） |
| R-3 | 新增 | §3A「内容分离红线」（载荷禁区清单） | 新增规范条款 |
| R-4 | §4（SEM to AI-PM callback） | 状态如实化：回调面两侧均未实现；v1 回流以读回面为主 | 澄清（非语义变更） |
| R-5 | §3 快照面 | 可选 `last_observation` 摘要对象（T-6 待裁） | 候选 additive（待裁随批） |
| R-6 | §5（Authentication） | 登记 TB-002 与 D-04 关系待裁（T-9），不改 D-04 表述 | 登记 |
| R-7 | §6/§8 | 与 INSTALL-001 的单槽/门禁兼容条款；实现状态证据更新 | 澄清 + 证据更新 |
| R-8 | §9（Conformance） | 一致性测试增量（载荷红线断言、幂等重放、bootstrap 兼容矩阵） | 增量 |
| R-9 | 变更历史（**新增节**——原记录无 §15/变更历史节，仅 §1–§10；V0.2 按评审条件 D 勘误原「拟追加于原记录 §15」引用错位，系 DATA-001 §15 格式惯性误植） | 整合时新增「变更历史」节并落「0.3.0（提案）」行（由控制会话整合时落） | 记录 |

---

## 1. R-2 — §1A 派发触发模型（新增，规范）

> 提案文本（拟插入原 §1 与 §2 之间）：

**§1A Dispatch trigger model**

1. The **only** authorized trigger for an AI-PM→SEM execution request is the AI-PM worker dispatch loop submitting `POST /internal/sem/v1/executions`. All business origins (human operations, Goal-chat flows, upstream services) become dispatch-eligible exclusively through the AI-PM Task/Run model and its authorization states. SEM MUST NOT accept, and MUST NOT be offered, execution requests that bypass this model.
2. Human approval is an AI-PM business authorization state (a Task gate), never a second dispatch transport. SEM cannot and must not distinguish "approved" from "unapproved" dispatches; that distinction has no wire representation.
3. Dispatch cadence, batching and internal retries are AI-PM implementation freedom. The contract only fixes that one logical execution request keeps one stable idempotency identity across retries (`request_id` + canonical payload), per §3.
4. AI-PM producer obligations (normative):
   - `request_id` MUST be minted once per logical execution request, durably persisted before first submission, and reused verbatim on every retry. Minting a new key after an ambiguous outcome is a contract violation.
   - Dispatch attempts against the same `execution_id` with a different canonical payload MUST NOT be issued (SEM responds 409 `IDEMPOTENCY_CONFLICT`).

事实锚（已实现有证据）：唯一调用方 = ai-pm worker `run_dispatch::dispatch_round`（ai-pm `84aaefca`，全仓 grep 无第二 `submit_execution` 调用方）；幂等键持久化复用 = `delivery.task_run.sem_request_id`（blob `3d320513`）。

## 2. R-1 — §3 载荷修订（bootstrap 对象 + prompt 收窄）

> 提案文本（拟替换/增补原 §3 相关段）：

**§3.1 Request payload — bootstrap object (additive, optional)**

`ExecutionRequest` gains one **optional** member:

| Field | Wire type | Required | Constraints / semantics |
|---|---|---:|---|
| `bootstrap` | object | no (may be absent) | Task-bootstrap reference for the launched Harness. Absent = legacy dispatch (compatibility window only). Sub-object uses `deny_unknown_fields` at every level. |

`bootstrap` sub-object (closed set; extensions require a protocol revision):

| Field | Wire type | Required | Constraints / semantics |
|---|---|---:|---|
| `bootstrap_reference` | UUID string | yes | **Opaque reference**. v1 profile: equal to `execution_id` (AI-PM-minted; SEM/Runner treat it as opaque). Resolution to the exact `(project, task, run, attempt)` tuple happens only inside AI-PM at MCP time, under the caller's own authenticated identity and visibility predicates. It is a selector, never an authorization (Execution Boundary rule 7). |
| `instruction_profile` | string (1..128) | yes | Identifier of the Runner-side fixed bootstrap-instruction template (closed vocabulary; initial value `"opencode-cli-bootstrap-v1"`). The template body is NOT carried on this protocol; it is owned by the Runner repository's adapter surface. |
| `launch_metadata` | object | yes | Allowlisted, non-secret, non-business launch fields. v1: must be the empty object `{}`. New fields enter only via protocol revision with per-field definitions. |

**§3.2 `prompt` semantic narrowing (normative, effective on activation of this revision)**

- `prompt` remains wire-compatible (shape unchanged) and is reclassified as a **legacy compatibility field**. New dispatches MUST NOT place business Task content (title body, description, instructions, acceptance criteria, context or results) in `prompt.content_type/body`, or in any `bootstrap` member.
- SEM continues to treat `prompt` as opaque and performs no content inspection; the enforcement anchors are the AI-PM producer discipline (§1A item 4) plus the conformance assertions in §9. This narrowing is a semantic change ratified by this revision; it is not a retroactive reinterpretation.
- The dispatch command MUST NOT contain `cpk_` values or any credential redeemable for platform credentials. Harness business credentials travel exclusively through the separately governed credential chain (interface: TBD-CRED → §10 T-10; dual-URL convention per the companion design candidate V0.2 §8.2 — redeem base and MCP face MUST NOT be assumed co-located).

**兼容与发布次序（规范）**：`bootstrap` 为 additive 可选——**SEM 接受面先行**支持（否则 ai-pm 先发将被旧 SEM 以 `deny_unknown_fields` 拒绝，400）；ai-pm 生产方随后启用。回滚 = ai-pm 停填 `bootstrap`（新旧 SEM 均接受无 `bootstrap` 提交）。

事实锚：wire 类型现状 `ExecutionRequest{execution_id, prompt, harness_profile, runner_requirements}`（sem `sdks/rust/crates/idevance-sem-protocol` 0.1.0 `deny_unknown_fields`）；现状 ai-pm prompt = `"# {title}\n\n{description}"` 业务内容、`harness_profile` 硬编码 `"codex"`（blob `3d320513`）——两者均为本提案修正对象（存量 legacy 形态，见设计候选 §3.2，非已裁决例外）。

**待裁随批项**：T-2（bootstrap_reference v1 = execution_id 同值 vs 随机 token）、T-4（prompt 迁移口径：空串/固定占位文本）。`harness_profile` 选型语义归 ai-pm（T-5：1.0 alpha 首目标 `opencode`），本协议不定义其取值词表（Runner 本地映射语义归 DATA-001 不动）。

## 3. R-3 — §3A 内容分离红线（新增，规范）

> 提案文本（拟新增）：

**§3A Content-separation invariants (normative)**

1. The dispatch command carries only: identifiers, the bootstrap reference object, `harness_profile`, and `runner_requirements`. Task bodies, business prompts, business context, acceptance criteria, business instructions and result payloads MUST NOT traverse this protocol in any field.
2. No credential value (`cpk_` or otherwise) and no long-lived credential-granting material may traverse this protocol. Harness credential acquisition uses a separate governed chain; its interface is registered as TBD-CRED below (Owner ruling T-10; the M2 verification line concluded 2026-12-25 with conclusions backfilled into the companion design candidate V0.2 §9 — the execution-path credential interface itself remains un-ratified). Invariant (revision round 1, DEV-REVIEW-151 condition B): guidance-verify ledger records MUST NOT be used as evidence of harness credential validity for the execution path; the Harness's own independent authentication via MCP is the only validity proof.
3. SEM and Runner MUST NOT infer Task identity, approval, business status, completion or retry eligibility from any dispatch content. Existing §1 obligations are unchanged and now explicitly cover the `bootstrap` object.
4. Runner SEM identity MUST NOT be reused as the Harness business identity; the Harness authenticates to AI-PM MCP under its own credential (Execution Boundary rule 7; IDENTITY-001 §1).

## 4. R-4 — §4 回调面状态如实化（澄清）

> 提案文本（拟增补于原 §4 末）：

- **Implementation status (2026-12-25)**: the callback ingress is implemented on **neither** side — AI-PM has no `/internal/cognivance/v1/sem-events` endpoint in its current tree, and SEM ships no callback publisher; the event families in this section remain draft vocabulary. Activation requires bilateral semantic reconciliation, separate implementation authorization on both sides, and Owner approval (open item T-11).
- **V1 read-back surface**: until the callback is activated, execution-fact flow to AI-PM is the pull model only — `GET /internal/sem/v1/executions/{id}` conditional snapshot. AI-PM polls; SEM holds no obligation to notify. Failure/timeout discovery is AI-PM's polling policy plus snapshot state; cancellation is AI-PM's explicit `POST .../release` (fencing per existing §3/§6).

## 5. R-5 — §3 快照 `last_observation`（候选 additive，待裁 T-6）

> 提案文本（拟增补；**仅当 T-6 裁定采纳时生效**）：

`ExecutionSnapshotEnvelope` gains one optional member `last_observation`: `{observation_type: "started"|"exited"|"uncertain", observed_at: int(unix seconds), exit?: <exact exit tagged union as observed>}` — the most recent Runner observation only, no history, verbatim; `uncertain` MUST NOT be translated into exit or success. Absent = no observation recorded (never fabricated). Additive: readers must tolerate absence.

依据：ai-pm 读回面现状仅见 `accepted/release_requested` 两态（+binding/runner），无法区分运行中/退出/不确定（blob `3d320513` sync_round）；观察事实权威在 DATA-001 §5.6 不动——本成员只是快照摘要投影，不新增事实源。

## 6. R-6 — §5 身份链 TB-002 关系登记（不改 D-04 表述）

> 提案文本（拟增补于原 §5 末）：

- Platform-baseline relation (open, T-9): the platform-wide service-to-service baseline TB-002 (Bootstrap Token → Service JWT, precise-audience validation, grant control plane) and this channel's implemented D-04 HTTP Message Signature profile (RFC 9421 Ed25519 + RFC 9530 Content-Digest) have **no ratified relation** yet. Candidate ①: keep D-04 as this channel's concrete signature profile with TB-002 governing credential issuance outside the wire. Candidate ②: migrate the channel to TB-002. Candidate ③ (added in the 2026-12-25 revision round per DEV-REVIEW-151 §6): **layering** — D-04 remains the channel-integrity signature profile while a TB-002 Service JWT is carried as a request-level caller-identity assertion on top; trigger condition = the channel gains multiple producers needing in-channel identity distinction (1.0 alpha has a single producer, the ai-pm worker, so ③ is not needed now). Until the Owner rules, §5 remains unchanged and no candidate is implemented.

事实锚：ai-pm worker `with_internal_http_keys` 成对密钥装配（blob `fc679dd8`）；SDK TLS-不可关/无自动重试/验证前不暴露响应体（blob `43aadf2f`）。

## 7. R-7 — §6/§8 兼容与实现状态

> 提案文本（拟增补于原 §6 末 / 重写原 §8）：

**§6 兼容增补**：
- Install-channel compatibility (normative): execution dispatch MUST NOT be gated on install-command state, and install delivery MUST NOT be gated on execution state; the two slots are independent (INSTALL-001 §8; draining gates execution dispatch only). The uncertain-execution quarantine (DATA-001) freezes new dispatch to that Runner and is never translated into a business outcome.
- Single-slot obligations are and remain DATA-001 semantics (C3 one non-terminal delivery per Computer; claim = binding). This protocol adds no new slot dimension.

**§8 实现状态与缺口（2026-12-25 证据重写，替换原文）**：

| 面 | 状态（三态） | 证据 |
|---|---|---|
| POST /internal/sem/v1/executions（Inbox 幂等受理） | 已实现有证据（非生产声明、独立安全评审未完——原文保留） | sem `7431a84` `execution_api.rs` blob `5c1aeb3d`；ai-pm SDK 支持级客户端 blob `43aadf2f` |
| GET 快照 + ETag / release fencing | 已实现有证据（同上保留） | 同上 |
| ai-pm 派发/同步/释放循环接线 | 已实现有证据（载荷 legacy 形态待 R-1/R-2 迁移） | blob `3d320513`/`fc679dd8` |
| D-1 分配（outbox→delivery，C3，claim 绑定） | 已实现有证据 | blob `fbbaa52a` |
| Runner 领取→receipt→observation→release 交接 | 已实现有证据 | DATA-001 Approved v1.1.0 + 双端 live PASS |
| Runner delivery→harness 自动启动 | **未实现（有意停用，待 T-1/T-5/T-10 与本提案批准）** | window-runner `9e264b6` coordinator blob `8cdf296b`（类注释明示 deliberate）+ SEM-INTEGRATION §8.4/§9 blob `d9d49cbd` |
| SEM→AI-PM 回调 | 两侧均未实现（§4 如实化） | ai-pm 全树 grep 零命中；sem 无 publisher |
| `bootstrap` 载荷 | 仅提案（本文档） | — |
| 旧 V1 SUPERSEDED | 不变（原文保留） | — |

原文「bilateral callback semantics…must be reconciled before Approved/Active」事项由 T-11 承载，保持开放。

## 8. R-8 — §9 一致性测试增量

> 提案文本（拟增补于原 §9）：

Required additions once this revision is ratified and implementation is separately authorized:
1. Producer red-line conformance: dispatched payloads contain no business Task content in `prompt` or `bootstrap` (fixture-level assertions against §3.2 vocabulary), no credential values (scan same discipline as INSTALL-001 TB-013 three-surface scan).
2. `bootstrap` compatibility matrix: old-SEM rejection of unknown field (400) with ai-pm same-key retry semantics; SEM-first rollout ordering test; rollback path (no-`bootstrap` submission accepted by both).
3. Idempotency: same-key same-payload replay = 202 Duplicate; same-key different-payload = 409; ambiguous-outcome retry reuses persisted key (producer-side test).
4. Snapshot projection (if T-6 adopted): `last_observation` verbatim pass-through, `uncertain` never mapped to exit/success; absent-field tolerance.
5. Trigger-model clause: negative test proving no bypass path exists on SEM (single ingress endpoint unchanged).

## 9. R-9 — 变更历史拟行（供控制会话整合）

> 拟**新增「变更历史」节**（V0.2 勘误，评审条件 D：原记录仅 §1–§10、无 §15 变更历史节——原「拟追加于原记录 §15」为 DATA-001 格式惯性误植）：

| 版本 | 日期 | 变更 | 兼容性 | 审批/证据 |
|---|---|---|---|---|
| 0.3.0（提案） | 2026-12-25 | 派发桥定稿提案草案（本文档）：§1A 触发模型 + §3 bootstrap 载荷与 prompt 语义收窄 + §3A 内容分离红线 + §4 回调面如实化 + §5 TB-002 关系登记 + §6/§8/§9 兼容与测试增量 | Draft 0.3 候选；additive + 经批准的语义收窄；不构成实施授权 | 依据[设计候选 V0.1](../docs/设计/SEM平台派发桥-设计候选-V0.1.md)；待双边评审 + Owner 批准 |

## 10. TBD / Owner 裁决点登记（本提案不裁决，逐条挂帐）

| ID | 事项 | 裁决方 | 对本提案的影响 |
|---|---|---|---|
| T-1 | supervision_mode 分配/准入语义（Runner 自动启动门的一部分） | Owner + SEM provider | 不随本提案生效；批准后可随增量定义 |
| T-2 | bootstrap_reference v1 取值制 | Owner | §2 随批选定 |
| T-3 | 执行引导指令模板权威单源落点与 instruction_profile 词表 | Owner + Runner owner | §2 词表扩展通道 |
| T-4 | prompt legacy 迁移口径 | Owner | §2 生效细则 |
| T-5 | harness_profile 选型配置面（1.0 alpha = opencode） | Owner | 派发切换前置；不属本协议词表 |
| T-6 | 快照 last_observation（§5） | SEM provider + Owner | §5 整条随裁生效/移除 |
| T-7 | allocator dead 状态是否入平台快照 | SEM provider | 后续增量 |
| T-8 | release grace 30s 常量化 | SEM provider | 后续增量 |
| T-9 | TB-002 ↔ D-04 关系（候选① profile 保留 / 候选② 迁移 / 候选③ 叠加——D-04 通道完整性 + TB-002 Service JWT 请求级身份断言，触发条件 = 多生产者需通道内身份区分；修订轮 1 按评审 §6 增补，现在不必裁决） | Owner | §6 三候选裁定后落定 §5 文本 |
| T-10 | 执行路径 harness 凭据获取机制（setup_ticket 复用：时机/绑定维度/通道）。**修订轮 1 范围扩充（DEV-REVIEW-151 条件 A/B/C，M2 结论 `15e83ff5` 回填）**：①双 URL 参数约定（`platform_base_url` = SEM 权威/redeem 基址 与 `mcp_url` = harness 配置的真实 MCP 面**两参数独立**——原「redeem 面与 MCP 面同基」表述已被 M2 实测否证：网关对 internal 路由 401，redeem 只能 SEM 直连 `:18080`；桥侧只锁「不得假设同基」，完整线路落点 = INSTALL-001 §5.7 占位符词表扩展，须 INSTALL-001 增量提案，归 135/145 线）；②接口不变量「guidance verify 账面不作凭据有效性证据锚——harness 经 /mcp 独立认证是唯一有效性证明」，且 **G-3 闭账（MAJOR，谓词前缀误判假成功/账面背离；修复 window `feat/g3-verify-predicate` `d0d3c9e` 已交付）为 T-10 裁决的前置事实状态**；③新子问题：自动化路径服务主体凭据形态（无设备服务身份 vs 设备凭据路径；剩余人工依赖 = 一条真实人类 JWT）；④cpk_ 租约 TTL vs 执行时长续期语义 | Owner + 平台 | §3.2 红线的配套接口；M2 结论已回填，接口形状随本裁决后增量定稿 |
| T-11 | 回调面激活（bilateral 对齐 + 双端实现授权） | Owner + 双方 | §4 维持 Draft 直到裁定 |

## 11. 边界与不变式（本提案明确不动的东西）

- DATA-001（Approved v1.1.0）的 delivery/observation/binding_epoch/release 全部语义——只引用，零修改。
- IDENTITY-001（Approved v1.0.0）enrollment/PoP/会话——零修改。
- INSTALL-001（Approved v0.2.1）安装命令通道/引导/盘点/票兑换——零修改；桥仅消费其「执行与安装互不相干」的既定关系。
- IVP-AI-PM-MCP-001（Draft V0.1）/mcp 工具与调用人语义——零修改（M2 线）。
- 执行边界三完成事实与「taskId 是选择器不是授权」——全文引用为规范前提。
- SEM 对 prompt 的 opaque 义务与「SEM 受理/Runner 回执≠业务完成」——原文不动。
