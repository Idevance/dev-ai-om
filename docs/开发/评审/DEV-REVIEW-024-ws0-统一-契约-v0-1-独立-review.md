# DEV-REVIEW-024 — WS-0 统一跨仓库逻辑契约候选 V0.1 独立审查

- Date: 2026-12-13
- Review type: Independent logical-contract consistency and completeness review（咨询性质）
- Reviewer qualification: **独立 LLM 技术审查会话，与撰写 V0.1 的控制会话不是同一会话；仅提供咨询证据，无批准权。** 不是 Owner 批准，也不是协调助手自审。
- Target: `docs/dev/plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md`
- Exact reviewed blob: `abb8e00d81f37f1bb9d2e69efb447532514f082e`，首次出现于 dev-ai-om main `94059099d9b7e2f5d4703da4772d7872d8254551`，在审查基线 main `7c152b543a96e75aca1d58c085cf4e9673632cf8` 上 blob 相同（`git rev-parse` 核对）。
- Inputs consulted（均为 main `7c152b543a96` 上的版本）:
  - Cognition/governance: `AGENTS.md`、`docs/cognition/README.md`、`docs/cognition/loading-policy.md`、`kb.md`、`product-cognition.md`（PC）、`project-cognition.md`（ProjC）、`EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md`、`docs/governance/feature-development-workflow.md`
  - 上位设计文本: `RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md` 当前文件 blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`。已用 `git diff` 核对：与 Owner 批准的精确 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` 只差两行 Status、结尾一行和追加的 Owner disposition，规范性段落逐字节一致。通读范围：基础 §§1–8、V1.1 的 A–I 段、L 段、O 段（O.1–O.5）、V1.3.1 的 S–Z 与 AA 段。
  - 决策基线: DEV-DECISION-PACKAGE-006 blob `438c6f0a5753054a3fe97d01255a298225003c4b`；DEV-DECISION-PACKAGE-007 blob `f4e428aab7c4ad04cda111889d13c4601ae766bb`；WS-0 Owner Resolution Package blob `78292c1a9269`（只核对汇总表与 OR-06/OR-07 相关行）
  - 证据与材料: WS-0 组件证据矩阵、统一 Owner 确认材料、DEV-TASK-056 中期源码对账报告 §§8–9、DEV-PLAN-007 与 DEV-PLAN-007-R2
  - 前序审查: DEV-REVIEW-023 原文未重读，依据的是 V1.3.1 S–Z 段已并入的文本
- Verdict: **CHANGES_REQUIRED（有界修订）；方向接受。** P0 无；P1：UC-1；P2：UC-2…UC-8；P3：UC-9…UC-12。
- Owner disposition（2026-12-13，Owner 在审查会话中明确选择）: **ACCEPT WITH CHANGES**，针对精确 blob `abb8e00d81f3…`。V0.1 不被确认为统一 WS-0 契约基线；须经一次有界修订（V0.2），并由 Owner 对修订后的精确 blob 再作确认。修订由撰写 V0.1 的控制会话落实。
- Not performed: 未检查任何实现仓库源码，未执行测试、平台探针、主机操作、文件系统变更。本审查不构成 Owner 批准。

## 1. Executive summary

V0.1 的方向和结构成立：它把 OR-01/02/05/06/07 收敛为一份可读的逻辑契约，权限划分与 DEV-DECISION-PACKAGE-007 一致，R-3、R-4、R-7 的落地与 V1.3.1 的 §T、§W 吻合，§10 对未解决门槛的列举诚实。

问题在于 V0.1 没有声明它与 V1.3.1 规范性段落（A/L/O/S–Z）之间的优先级关系，而它的若干步骤清单读起来是封闭清单。结果是：最关键的原子消费校验清单漏掉了已批准文本中的两项（UC-1，P1），另有七处在同一份文本里比上位文本更松或未定义（UC-2…UC-8），以及四处精度问题（UC-9…UC-12）。这些都不是对权限划分的违反，因此不建议 REJECT；但 UC-1 必须在 Owner 确认之前修正，否则 WS-1 会照一份弱化的校验清单实现线性化点。

## 2. 已核对无误的部分

| V0.1 位置 | 对照 | 结论 |
|---|---|---|
| §2 权限与不可互换身份表 | PACKAGE-007 §3、OR-01/02/05/06 | 一致 |
| §3.1 资源元组与封闭的资源种类 | OR-01、OR-08 | 一致 |
| §4.1 四个类型化纪元的签发者与单调范围 | OR-02 | 一致 |
| §4.3 重叠物理范围互斥、子 Worktree 独立资格 | V1.3.1 §T、场景 60/61 | 一致，含"无法证伪即视为重叠"的保守规则 |
| §4.5 尝试与恢复 | OR-06、V1.3.1 A.3、O.2 | 一致 |
| §5.3、§6.2 幂等、冲突、Inbox 先提交后 ACK | OR-07 | 一致 |
| §7 结尾段的在线签发权威与不可用即停止 | V1.3.1 A.4、D14-2 | 一致 |
| §9 对 OR-03/04/08/09 的交叉引用 | PACKAGE-007 | 一致 |
| §10 门槛表 | V1.3.1 AA | 门槛未被合并 |

## 3. Findings

### UC-1 — P1：§7.5 的原子消费校验清单不是 V1.3.1 A.1 的超集

- **位置**: V0.1 §7.5（255–263 行）；§11.5 请 Owner 接受该清单为"原子消费元组"。
- **上位要求**: V1.3.1 A.1（327–336 行）的六项校验中，V0.1 缺两项：
  1. "no other cleanup authorization is consumed or active for the same resource generation"（并与 F.3 规则 3"每个资源代际只能消费一个授权"对应）；
  2. "policy version and required business approvals remain valid"。
- **问题**: V0.1 把校验写成封闭清单。其"no hold, revocation, competing claim or overlapping-scope reservation"一项不等价于上述任一项。若 WS-1 照此实现，线性化点上不再复核策略版本与所需人工批准，也失去对"同代际其他授权"的显式检查。这违反 V0.1 §1"不得削弱任何 V1.3.1 安全门槛"的自设规则。
- **Required change**: 补回两项；增加优先级条款——V1.3.1 的 A、L、O 各段与 S–Z 段继续有效，V0.2 的任何清单均为其超集。
- **是否阻塞**: 阻塞 Owner 对统一契约的确认；不阻塞 V0.1 作为修订基础。

### UC-2 — P2：R-15 的供给联锁缺失

- **位置**: V0.1 §4.3（135–143 行）只约束清理预留与声明；§3.2（75–82 行）的注册/供给步骤无联锁；§10 未列。
- **上位要求**: V1.3.1 §Y.9（914 行）与场景 63（927 行）：资源代际持有未终结的清理预留/声明或处于冻结窗口时，重叠物理范围内的新供给、写入准入、再物化与子资源创建一律拒绝。
- **问题**: V0.1 引入的正是注册/供给消息族。缺少该联锁时，容器持有未终结预留期间仍可在其物理范围内供给新的子 Worktree。
- **Required change**: 在 §3.2 与 §4.3 写入联锁规则，并引用场景 63。

### UC-3 — P2：`reservation_id` 的唯一性口径与 V1.3.1 O.2 冲突；L.1 的事务原子性未保留

- **位置**: V0.1 §4.2（129 行）、§4.4 的 `reservation_id` 行（152 行）写作"每个资源元组一条持久序列化记录"；§7.1–7.2（251–252 行）把预留创建与授权签发写成两步。
- **上位要求**: V1.3.1 O.2（703 行）："A terminal reservation is never reopened. A replacement reservation is a new reservation record with a new reservation ID"；O.3（730–734 行）的不变量是"每个资源代际至多一个**未终结**预留"；L.1（575–583 行）要求预留创建与授权签发在同一权威事务内完成，check-then-insert 不足。
- **问题**: 该冲突继承自已批准的 OR-06 来源行（"One reservation for one resource_id + resource_generation; durable across retries"），正是 V0.1 应当收敛的那类冲突，却被原样带入。
- **Required change**: 改写为：每个资源元组至多一个未终结预留；每个预留都是带新 `reservation_id` 的新不可变记录；终结预留永不重开；预留创建与授权签发在同一权威事务内完成。并在修订说明中记录对 OR-06 措辞的澄清。

### UC-4 — P2：消息名与对账结果名改动了已批准文本中的名字，且未披露、未定优先级

- **位置**: V0.1 §3.4（105–112 行）、§5.1（173–188 行）、§8（284 行）。
- **上位文本**: V1.3.1 §V（867–869 行）使用 `resource.provisioning_attested` 与 `resource.generation_advanced`；§U.4（855 行）与场景 62（926 行）使用 `CleanedProofEstablished`。
- **问题**: V0.1 改为 `cleanup.provisioning_attested`、`cleanup.resource_generation_registered`，新增 `cleanup.resource_registered`，对账结果写作 `CleanedProof`。§11.1 请 Owner 确认该消息族，但未说明改名；V1.3.1 的优先级条款声明其 S–Z 段为规范性文本。`cleanup.` 前缀还与 V0.1 自己"这些消息不授权清理"的说法相抵。
- **Required change**: 优先保留已批准的名字（偏差最小）。若确需改名，须显式披露，并写明确认后哪份文本对消息名具有优先效力、V1.3.1 何时做有界对齐；身份/供给类消息使用 `resource.` 前缀。

### UC-5 — P2：§8 的对账结果判据比 §U 松，并引入未定义的角色

- **位置**: V0.1 §8（284 行）、§5.1（188 行 "Authoritative reconciliation coordinator"）。
- **上位要求**: V1.3.1 §U.4（855–857 行）：`CleanedProofEstablished` 只在"existing journal **and current read-only evidence**"共同证明已完成、且包含目标缺席与父身份时成立；§U 另有六步程序与升级规则（849–859 行）。
- **问题**: V0.1 把结果判据写成"既有持久回执证明……已完成"，将当前只读证据从判据中移除；"Authoritative reconciliation coordinator"全文无定义；六步程序未被引用。R-5 在 DEV-REVIEW-023 中正因程序未定义而列为 P2，V0.1 声称收口 R-5，精度却低于 §U。
- **Required change**: 结果名与判据对齐 §U.4；引用六步程序；明确协调者（建议：AI-PM 协调并持久化结果，Runner 执行本地只读重扫并提供证据）。

### UC-6 — P2：§7.8 丢失了第一次破坏性操作前的最后一次本地复核

- **位置**: V0.1 §7.8（266 行）。
- **上位要求**: V1.3.1 A.2.6（345 行）与基础 §6 第 12–14 步（178–180 行）：Runner 在删除前用句柄/描述符相对操作再做一次本地身份、进程、内容复核。
- **问题**: 该复核是 Prepared 到第一次 unlink 之间的竞态防线，V0.1 的步骤序列中不存在。
- **Required change**: 在 §7.8 恢复该步骤及其相对操作要求。

### UC-7 — P2：经 SEM 中继时的生产者身份认证未定义

- **位置**: V0.1 §5.1（190 行）、§5.2（208 行）、§6.2 第 1 步（232 行）。
- **问题**: §5.2 规定传输认证证明生产者身份、调用方自报的 `producer_id` 不算认证；§6.2 要求 AI-PM 认证生产者并校验密钥版本。但 SEM 是常规中继，AI-PM 的传输对端是 SEM 而不是 Runner。AI-PM 是信任经 SEM 认证的原生产者声明，还是要求端到端的生产者认证，是一个 AI-PM↔SEM 的信任决定；V0.1 既未规定，也未列入 §10。PACKAGE-007 的 OR-03/OR-04 只说明 SEM "authenticates/routes and preserves the evidence"。
- **Required change**: 写出逻辑信任规则（不选算法），或作为 WS-2 的显式未决门槛列入 §10。

### UC-8 — P2：生产者重启后的序列缺口与重放语义不完整，阻塞影响面未写明

- **位置**: V0.1 §4.4 的 `producer_stream_id` 行（161 行）、§6.1（226 行）、§6.3（243–247 行）。
- **问题**: §6.1 规定 Runner 重启产生新流、旧流永不重置；§6.3 又规定遇到缺口即"从最后连续位置请求重放"。缺口若落在重启前的旧流，谁来应答、重放事件是否沿用原流 ID 与序号、旧流如何关闭，均无规定。此外流按 Runner 实例划分，一条丢失的咨询性事件（如 `cleanup.progress`）会阻塞其他资源后续的状态推进，直至重放或对账。
- **Required change**: 定义旧流的重放来源与标识规则、流的关闭方式；写明缺口的阻塞范围；考虑按 journal/attempt 划分流，或规定咨询性事件不产生阻塞性缺口。

### UC-9 — P3：R-14 未出现

V1.3.1 §Y.7 与场景 67 要求：签发时的资格快照只是快照，其局限必须在审计/运维文档中可见，所需新鲜度无法证明时拒绝消费。V0.1 §7 与 §10 均未提及。

### UC-10 — P3："同资源新代际"与"新资源"的区分标准未写明

V0.1 §3.3 第三条（100 行）把跨主机重建定为新的 `resource_id`；第一条（98 行）把根/对象身份替换定为新代际；D13-5 原文为 "new local resource generation"。建议补一句判别标准。审查者的理解是：新的 Run attempt/Worktree 身份对应新资源，同一 attempt 内的再物化对应新代际；请作者确认或纠正。OR-01 是第一个待确认条目。

### UC-11 — P3：未注册资源没有规定

对旧路径供给、从未注册的资源，应写明：没有已接受的供给证明即永远不具备清理资格，需人工处置（与 OR-09"缺失身份证据即 Held/NotEligible"一致）。

### UC-12 — P3：不可互换表与序列定义可更完整

§2 表可补充 SEM `dispatch_fence_id`（§9 已出现）与遗留的 `claim_token`；V1.3.1 §V（883 行）提到的"AI-PM 的 producer/inbox 序列"在 V0.1 §6 没有定义。

## 4. 根因

UC-1、UC-3、UC-5、UC-6 属同一类问题：V0.2 以概括方式重述 V1.3.1 的规范性段落，却没有声明"概括未覆盖之处以上位文本为准"，且步骤清单呈封闭形态。一条优先级条款加"清单必须为超集"的约束即可消除这一类。

## 5. V0.2 通过复核的条件

1. UC-1…UC-8 逐项落实，并在修订说明中给出"发现 → 章节"对照表。
2. 含优先级条款；任何清单均为 V1.3.1 对应段落的超集。
3. 权限划分、V1 范围与 §10 的未解决门槛未被削弱或合并。
4. V0.1（blob `abb8e00d…`）保持不动，V0.2 作为新文件；各处指针在同一提交内一次性更新，状态日志引用 commit SHA 而非在多份文件中嵌入"当前 blob"。
5. 任何被拒绝的发现须写明理由，由 Owner 裁决。

## 6. 过程观察（不阻塞）

- 自 V0.1 创建以来，最近 12 个提交中有 8 个只在互相同步 blob 指针。建议状态日志只记 commit SHA。
- `docs/dev/reviews/README.md` 的索引止于 DEV-REVIEW-014，DEV-REVIEW-015…023 未入索引。

## 7. Non-authorization

本审查及其中记录的 Owner disposition 仅涉及逻辑契约。不授权协议冻结、代码实现、数据库迁移、测试、主机操作、物理清理、合并、发布或部署。DEV-TASK-057…063 仍为 Proposed / Not Authorized。
