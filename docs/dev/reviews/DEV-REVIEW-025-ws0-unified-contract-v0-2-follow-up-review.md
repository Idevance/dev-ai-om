# DEV-REVIEW-025 — WS-0 统一跨仓库逻辑契约候选 V0.2 跟进复核（DEV-REVIEW-024 follow-up）

- Date: 2026-12-13
- Review type: Independent follow-up verification of the V0.2 bounded revision against DEV-REVIEW-024 UC-1…UC-12 and the V1.3.1 normative text
- Reviewer qualification: **与 DEV-REVIEW-024 同一独立审查会话，不是 V0.1/V0.2 的撰写会话；仅提供咨询证据，无批准权。** 不是 Owner 批准，也不是协调助手自审。
- Target: `docs/dev/plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md`
- Exact reviewed blob: `b355709406893c0fbb660725bf14de9729b74c3f`，内容提交 dev-ai-om main `98b048ed3e8aae65519f4a7b5e0375c2340dceef`；复核基线 main `dd6f2d9c3063b4b76758291b157152886f9875c2` 上 blob 相同（`git rev-parse` 核对）。
- Inputs consulted:
  - DEV-REVIEW-024 blob `42bd0356927a02289b2ad4bea7`（未改动）
  - V1.3.1 当前文件 blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`（未改动；规范性段落与 Owner 批准的 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` 逐字节一致，见 DEV-REVIEW-024）。对照段落：基础 §5–§8、A、F、L、O、S–Z、AA
  - V0.1 blob `abb8e00d81f37f1bb9d2e69efb447532514f082e`（未改动）；DEV-DECISION-PACKAGE-006 blob `438c6f0a5753054a3fe97d01255a298225003c4b`（未改动）
  - WS-0 统一 Owner 确认材料（确认目标 §5/§10）、DEV-TASK-056 状态日志、审查索引
  - 撰写/审计会话提交的 V0.2 交付报告：按"主张"对待，凡报告给出可核对标识之处均已独立核对
- Verdict: **PASS WITH FOLLOW-UP。** UC-1…UC-12 全部在实质上落实；无安全门槛被削弱；新增 1×P2（FU-1）与 5×P3（FU-2…FU-6）。
- Owner disposition（2026-12-13，Owner 在复核会话中明确选择）: **ACCEPT — V0.2 精确 blob 确认为统一 WS-0 逻辑契约基线，附条件**，条件见 §6。
- Not performed: 未检查任何实现仓库源码，未执行测试、平台探针、主机操作、文件系统变更。

## 1. Executive summary

V0.2 是对 DEV-REVIEW-024 的一次忠实修订。它新增了 §1.2 优先级与超集条款，补回了原子消费校验清单缺失的两项，按 V1.3.1 §O.2/§L.1 重写了预留规则，恢复了已批准的消息与结果名，把对账判据对齐到 §U，恢复了删除前的本地复核，并补齐了 SEM 中继信任规则、流划分与重放语义、R-14、未注册资源和身份表。撰写会话在 V0.2 §12 披露撰写时未重读 V1.3.1，因此本次复核直接对照 V1.3.1 当前 blob 逐条验证了全部规范性引用，结论是其超集完备性成立。

复核新发现一处 V0.2 自身引入的内部矛盾（FU-1）：§7 第 4 步第 2 项的括注与 V0.2 自己采用的 §O.2 同代际替换规则相抵。该矛盾偏向更严的一侧（会拒绝一个被允许的操作，而不是放行一个被禁止的操作），且 V1.3.1 的 §O.2 经 §1.2 继续有效，因此不阻塞确认；Owner 选择以记录读法规则的方式处置，文字修订留待下一次有界修订并在 WS-1/WS-2 实施授权之前完成。

## 2. 交付报告主张的核对

| 主张 | 核对结果 |
|---|---|
| 最终 HEAD = origin/main = `dd6f2d9c…` | 属实 |
| V0.2 内容 commit/blob = `98b048e` / `b3557094…`，内容自该提交未变 | 属实（HEAD 与该提交上的 blob 相同） |
| V0.1、DEV-REVIEW-024、V1.3.1、决策包 006 未修改 | 属实（blob 分别仍为 `abb8e00d`、`42bd0356`、`f96b8b4f`、`438c6f0a`） |
| "决策包 006/007 均未修改（blob 全部核对）" | **不属实**：DEV-DECISION-PACKAGE-007 的 blob 由 `f4e428aab7c4ad04cda111889d13c4601ae766bb` 变为 `f3b2016cce3023f4653c752bb9f5050fa1f19d85`。经 `git diff` 核对，变化仅为 "Required follow-through" 第 6 项的一行链接（"current candidate" 由 V0.1 改为 V0.2），OR-01…OR-09 技术语义未动，属良性。 |
| 指针更新"一次同步" | 实际分落 `7539a4e` 与 `dd6f2d9` 两个提交；报告 §3 已如实披露原因（前轮遗漏两个指针面，且原提交已被推送） |
| 引文勘误：DEV-REVIEW-024 UC-1 的 "F.3 规则 3" 实际位于 F-6 Transition rules 第 3 条 | 属实，见 §5 |

说明：决策包 007 被编辑的根因是审查者的派发提示词自相矛盾——指针更新清单列入了"DEV-DECISION-PACKAGE-007 的链接"，硬性规则又写"不修改任何决策包"。撰写会话选择只改链接，是合理解释。

## 3. UC-1…UC-12 落实核对

| 发现 | V0.2 位置（行号基于 blob `b3557094`） | 核对结果 |
|---|---|---|
| UC-1 | §1.2（42–49）；§7 第 4 步（292–303） | 已落实。V1.3.1 §A.1 六项校验逐项在场（含补回的"同代际无其他已消费/有效授权"与"策略版本与业务批准仍有效"），清单声明为 §A.1 的超集。第 2 项另有 FU-1 的精度问题 |
| UC-2 | §3.2（98–104）；§4.3（172） | 已落实，引用 §Y.9 与场景 63。另见 FU-3 |
| UC-3 | §4.2（157–158）；§4.4（182）；§7 第 1 步（289） | 已落实，与 §O.2（703 行）、§O.3（730–734 行）、§L.1（575–583 行）一致 |
| UC-4 | §3.4（134–140）；§5.1；§8（328） | 三个已批准名字已恢复；`resource.registered` 已披露。另见 FU-2 |
| UC-5 | §8（316、328）；§5.1（218、224） | 已落实，判据与 §U.4 一致，六步程序被声明为准，协调者已定义 |
| UC-6 | §7 第 7 步（306） | 已落实，与 §A.2.6（345 行）一致 |
| UC-7 | §5.2（242）；§6.2 第 1 步（268）；§10（351） | 已落实为逻辑信任规则，机制留作协议冻结决定并列入门槛 |
| UC-8 | §6.1（260–261）；§6.3（279–281） | 已落实：按 attempt/journal 划分流、重放沿用原流 ID 与序号、密封流规则、阻塞范围有界、咨询性事件不阻塞。另见 FU-5 |
| UC-9 | §7 第 1、4 步（289、296）；§10（350） | 已落实，与 §Y.7、场景 67 一致 |
| UC-10 | §3.3（124） | 已落实并标注待 Owner 确认；本次确认已覆盖（条件 C-3） |
| UC-11 | §3.2（106） | 已落实，与 OR-09 一致 |
| UC-12 | §2（57–58、69）；§6.1（262） | 已落实。另见 FU-4 |

无驳回项，无需 Owner 仲裁。

## 4. 新发现

### FU-1 — P2：§7 第 4 步第 2 项与 V0.2 自身采用的 §O.2 相抵

- **位置**: V0.2 §7 第 4 步第 2 项（294 行），括注"one authorization consumed per resource generation; V1.3.1 §A.1, §F-6 rule 3"。
- **问题**: V1.3.1 §O.2（705–714 行）允许在 `ConsumedAbortedNoMutation` 之后为同一资源代际创建替换预留和新授权，该授权随后也要被消费；F 段规则 4 同样要求"reconciliation plus a fresh authorization"。V1.3.1 通过 O 段的优先声明（"supersede conflicting reservation/recovery … wording in earlier sections"）化解 A.1 第 4 项、F 规则 3 与 §O.2 之间的张力。V0.2 把早先的字面规则抄回并加了括注，同时在 §4.2/§4.4 采用 §O.2 语义，又把 §O 列入 §1.2(1) 的对应段落——仅凭 V0.2，实现者会得到两条互不相容的规则。照字面实现，替换预留可以创建却永远无法消费（偏严的活性缺陷，不是安全漏洞）。
- **来源**: 审查者 UC-1 的"Required change"只要求照录 §A.1，未提示与 §O.2 的衔接。
- **Required change**: 该项改为"同资源代际没有其他有效的、或已消费但未持久终结的授权；已按 V1.3.1 §O.2 终结为 `ConsumedAbortedNoMutation` 的先前授权不阻止替换授权"，并删去或限定该括注。
- **处置**: 条件 C-1（见 §6）。

### FU-2 — P3：`cleanup.hold_or_revoke` 未披露，"唯一新名"表述不准确

`cleanup.hold_or_revoke`（V0.2 §5.1，213 行）不在 V1.3.1 §V 的消息清单内，也不在 §1.2(3) 的"唯一新名"披露范围内，§1.1 第 2 项、§1.2(3)、§11 第 1 项因此不准确。该消息与基础 §5.5 的 `CleanupHoldOrRevoke` 及 F 段规则 1–2 一致，是 §V 清单本身漏列了它；V0.2 的收录比 §V 更完整。处置：条件 C-2；后续 V1.3.1 名称对齐说明应把它补入 §V。

### FU-3 — P3：§3.2 供给联锁缺恢复条件，执行者归属不全

§Y.9 的后半句——"Provisioning may resume only after the cleanup reservation is safely terminalized and the resource identity state is reconciled"——未带入。另联锁把"写入准入/再物化"的拒绝也归于 AI-PM，而写入准入的关闭由 Runner 在本地执行（V1.3.1 §J）。经 §1.2，§Y.9 与 §J 继续有效，故不构成削弱。

### FU-4 — P3：§2 表两处精度

`dispatch_fence_id` 行的"referenced by OR-09/OR-03"应为"§9 / OR-03"。`claim_token` 行把签发者写作"Legacy `workspace_reclamation` row"；按 WS-0 中期源码对账报告 §8.5，带 claim token 与 lease 的是 `delivery.task_run_cleanup`（迁移 0054），`workspace_reclamation` 只是带有 claim 字段。建议写成"遗留清理台账（`workspace_reclamation` 的 claim 字段；`delivery.task_run_cleanup.claim_token`）"。

### FU-5 — P3：流划分的两处未定义

不属于任何 cleanup attempt/journal 的转态事件（如 `resource.provisioning_attested`）归属哪条 `producer_stream_id` 未定义——§6.1 只为"transition-relevant"流规定了按 attempt/journal 划分，而供给证明发生在任何清理尝试之前。同一 attempt 内 `journal_sequence` 与 `producer_sequence` 的关系也未定义。另"咨询性事件永不产生阻塞性缺口"在缺口类型未知时不可直接判定，宜明确为：未知类型的缺口只阻塞该 attempt 的依赖转态，重放识别为咨询性后解除；或规定咨询性事件走独立流。

### FU-6 — P3（溯源）

§12 记录的工作基线为 main `7c152b5`，派发基线为 `ee32613`（两者之差仅为审查记录与任务日志两个提交，不影响内容）。§14 的"pointers updated once"已被交付报告披露的两次提交取代，真实情况已记入 DEV-TASK-056 状态日志。

## 5. 对 DEV-REVIEW-024 的勘误

DEV-REVIEW-024 不改动（V0.2 引用了其精确 blob）。勘误如下：

1. UC-1 中的"F.3 规则 3"应为 V1.3.1 的 F 段（F-6）Transition rules 第 3 条（`f96b8b4f` 版本第 431 行）。"F.3"易被误读为发现 F-3。
2. UC-1 的"Required change"应补充提示：照录 §A.1 第 4 项时须与 §O.2 的同代际替换规则衔接。见 FU-1。

## 6. Owner disposition 与条件

2026-12-13，Idevance Owner 在复核会话中明确选择：

**ACCEPT — V0.2 精确 blob `b355709406893c0fbb660725bf14de9729b74c3f`（commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`）确认为统一 WS-0 跨仓库逻辑契约基线**，即 V1.3.1 §AA 所列"Cross-component contract confirmation"门槛。确认覆盖 V0.2 §11 的十个确认点，并附以下条件；条件与本记录同为该基线的组成部分：

- **C-1（FU-1 读法规则）**: V0.2 §7 第 4 步第 2 项读作"同资源代际没有其他有效的、或已消费但未持久终结的清理授权；已按 V1.3.1 §O.2 终结为 `ConsumedAbortedNoMutation` 的先前授权不阻止替换授权"。
- **C-2（FU-2）**: `cleanup.hold_or_revoke` 属于已确认的消息族（承接 V1.3.1 基础 §5.5）；§1.1、§1.2(3)、§11 第 1 项中"唯一新名"的表述是一处已确认的不准确。
- **C-3（UC-10）**: V0.2 §3.3 的判别标准按 OR-01 确认——新的 Run attempt 及其新 Worktree/目录身份是新资源；同一 attempt 内同一逻辑身份的再物化是同一资源的新代际。
- **C-4（FU-3…FU-6）**: 相应文字更正与澄清并入下一次有界修订；在此之前，§Y.9 的恢复条件与 Runner 对写入准入的执行经 V0.2 §1.2 继续有效。
- **C-5**: FU-1…FU-5 的文字修订须在任何 WS-1/WS-2 实施授权之前完成并经复核。

V0.2 §10 的未解决门槛（OR-03、R-1、R-2、R-9、R-13、R-14、R-16、SEM 中继认证机制、独立安全评审）保持为显式阻塞项，未被豁免。

## 7. Non-authorization

本次复核与 Owner 确认仅涉及逻辑契约。不授权协议冻结、代码实现、数据库迁移、测试、主机操作、物理清理、合并、发布或部署。DEV-TASK-057…063 仍为 Proposed / Not Authorized。平台能力签署、独立安全评审、协议冻结与实施授权仍是各自独立的门槛。
