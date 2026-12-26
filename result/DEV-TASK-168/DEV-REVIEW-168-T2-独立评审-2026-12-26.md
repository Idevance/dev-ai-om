# DEV-TASK-168 T2 实现包（Goal-chat member_team 应用层）独立评审报告

- 评审日期：2026-12-26
- 评审人：独立评审（未参与本实现包任何编写；与实现会话无共享状态）
- 评审对象：`D:/projects/ai-pm-168`（Idevance/ai-pm 工作副本），分支 `feat/dev-task-168-t0-t1`
  - 基线：`a226774d`；T0 `26878dbc`；T1 `f4b990cc`；**T2 评审对象 = `9d3bf109`**（HEAD）
  - 评审全程工作副本 `git status --porcelain` 干净，HEAD = `9d3bf109f31f0f07ede2709236e15b966b9d6766`；只读 + 实跑测试，未 commit/push/checkout/reset/stash
- 规格来源（只读；实际查阅版本）：
  1. `dev-ai-om` 设计 `docs/设计/HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md`（修订轮 3；本次实读 §4 D1–D10、§5、§6、§7、§8、§9.1、§10、§11、§14、§14.1、§15、§16、附录 A、附录 B）
  2. `result/DEV-TASK-168/DISPATCH-T0-T1-PROMPT.md`（T0+T1 派发规格；T2 背景）
  3. `result/DEV-TASK-168/DEV-REVIEW-168-T0T1-独立评审-2026-12-26.md`（T0/T1 评审；R-01 NOTE 已按要求带入 T2 评估）
- 评审方式：静态逐条对照 + 三段提示词逐字节脚本比对 + 对抗性探针（§2.12 全部 6 项走查）+ 全量测试实跑（§4）

---

## §1 评审结论

**结论：NEEDS REVISION（缺陷面窄、修复方向明确；无 BLOCKER）**

| 严重级 | 数量 |
|---|---|
| BLOCKER | 0 |
| MAJOR | 1 |
| MINOR | 3 |
| NOTE | 6 |

T2 主体（fencing 全覆盖、V1–V6、三段编排结构、附录 A 提示词逐字、D7 隔离、预算预检、synthesis 参与注入、状态机、审计同事务、single_lead 零行为变化）与零决策规格逐条相符；48/48 测试实跑全绿。唯一 MAJOR 是 **plan/member 段 Manifest 未按「每次实际成功调用一行」落账**（修正重试被合并为一行，且 plan 原文不入 manifest），直接抵触设计 §14.1 测试矩阵 1 的明文要求（「manifest `phase=plan` 两行」）并弱化 §7.2 预算账本口径；修复面小（约 2 处调用点 + 1 处测试断言），修复后可达 PASS。

实现者声明的三项偏差均已核实**如实且不劣于描述**（见 §2.13）。

---

## §2 检查单逐项结果

行号以工作树 `9d3bf109` 为准；规格行号以修订轮 3 设计文档为准。

### 2.1 范围纪律 —— 通过
- `git diff --stat f4b990cc..9d3bf109` 恰为 6 个文件：`crates/pm-application/src/goal_chat/member.rs`(A, 700 行)、`orchestration.rs`(M)、`execution.rs`(M)、`mod.rs`(M)、`tests/goal_chat_member_team.rs`(A, 789 行)、`tests/goal_chat_execution.rs`(M)。与许可清单逐一相符，无多无少。
- 无 Cargo.toml/依赖变更；`member.rs` 的 use 仅 `super::execution`/serde/serde_json/sqlx/std/uuid（member.rs:13-18），零新 crate。无前端仓、无 `apps/`（worker）触碰。
- `mod.rs` 仅新增 `pub(crate) mod member;`（mod.rs:27）。提交边界干净（单 commit，父=f4b990cc）。

### 2.2 Fencing（D5 / §10.1）—— 通过
member_assignment 的**全部 8 类写语句**逐一核对：
| 写入 | 位置 | 父 fencing 谓词（running+generation+token+lease>now+deadline） |
|---|---|---|
| plan INSERT | member.rs:288-316 | ✓ 内嵌 EXISTS（:293-298，五条件齐）；零行 → StaleClaim（:313-315） |
| resume 触碰 | member.rs:326-340 | ✓ 单语句 fenced UPDATE（:327-331） |
| resume 步 1（running→pending） | member.rs:345-356 | 同事务、触碰先行（锁纪律见下） |
| resume 步 2（pending→failed） | member.rs:358-373 | 同事务、触碰先行 |
| pending→running（start） | member.rs:383-405 | ✓ EXISTS（:388-394）+ `attempt_count < 2`（:387） |
| running 重试 bump | member.rs:418-440 | ✓ EXISTS（:423-429）+ status='running' + `attempt_count < 2` |
| running→completed | member.rs:458-485 | ✓ EXISTS（:465-471） |
| →failed（fail_assignment_tx） | member.rs:500-524 | ✓ EXISTS（:506-512），status IN ('pending','running') |
| 传递 skip（skip_pending_dependents_tx） | member.rs:538-568 | ✓ EXISTS（:551-557）——skip 变体未漏谓词 |
| 预算批量 skip（skip_all_pending_tx） | member.rs:576-599 | ✓ EXISTS（:583-589） |

- resume 步 1/2 依赖同事务先行的 fenced 触碰（member.rs:326-340 先 UPDATE execution 行→持行锁→再写 assignment）：符合检查单允许的「touched execution row first」锁纪律；设计 §7.3 明文「恢复事务在持 Execution 行锁的新 claim 事务内执行」。锁序延伸（GoalChat→Execution→member_assignment，§8.4）在所有路径成立：plan INSERT/fail/skip 均为单语句 fenced 写（不取 Execution 行锁，仅 EXISTS 读——不构成锁序环，唯一有效 fence token 保证单一写者），resume 事务触碰先行。✓
- terminalize 的 assignment 置 cancelled（execution.rs:620-631）无 worker-fencing 谓词——§10.2 明文规定生命周期路径按 GoalChat 行锁批量终态化（调用方已持 GoalChat 行锁），非 D5 约束对象。✓
- 全部写谓词含 `deadline_at IS NULL OR deadline_at > now()`（§10.1 扩展）✓；`append_context_manifest` 谓词不含 deadline（execution.rs:317-321）——§10.1 仅要求「assignment 写 + synthesis finalize」前置，manifest 不在其列（见 R-05 的不对称性注记）。

### 2.3 DAG 校验（V1–V6 / §6.3）—— 通过（V4 一处宽松偏差 → R-04）
`validate_plan`（member.rs:191-262）逐条：
- V1：`need_members=true` 且空数组 → Err（:195-197）；`>4` → Err（:204-209）；`need_members=false` 且非空 → Err（:198-200）。有效区间恰为 1..=4。✓
- V2：目录查找失败 → Err「不在成员目录或已禁用」（:214-218）；`!enabled` → Err（:219-221）。✓（探针 a：禁用键走与解析失败相同的修正重试通道，orchestration.rs:998-1017）
- V3：重复 member_key → Err（:222-227）。✓
- V4：seq 由数组顺序 1 基派生（:212）；`dep <= 0 || dep >= seq_no` → Err（:232-239）——**对抗探针**：`[0]`/`[-1]` 拒（`<=0`）；seq 1 配 `[1]` 拒（`1>=1`）；回向引用即无环 ✓。**但重复元素 `[2,2]` 不拒、静默 sort+dedup 落库（:240-242）**——§6.3 V4「不重复」的失败处置=修正重试，实现为归一化放行 → R-04（MINOR）。
- V5：instruction trim 非空且 `chars().count() <= 2000`（Unicode 字符口径，:228-231，与 DB CHECK `length(btrim(...))` 同口径）；context 白名单 + `history+upstream` 需 depends_on 非空（:243-253）；plan JSON `context` 键落 `context_spec` 列（R-16）✓（PlanAssignmentIn.context_spec，member.rs:89/258）。
- V6：INSERT fenced（§2.2）+ `(tenant,goal_chat,execution,seq_no)` 唯一冲突幂等回读——实现为事务内 EXISTS 预检（:273-285），已存在 → `Ok(false)` 零插入、审计跳过（orchestration.rs:1029 `if inserted`）；并发面由「每 claim 唯一有效 token」结构性排除。resume 测试（tests/goal_chat_member_team.rs:736-789）实证重放不重复审计/不重复插入。✓

### 2.4 三段编排 vs §6.2/附录 A —— 大体通过（两处偏差 → R-01/R-09）
- **提示词逐字节比对**：以脚本提取附录 A.1/A.2/A.3 ```text 围栏全文与三个 Rust 常量（orchestration.rs:647-667、670-687、690-696）比对 → **A.1 IDENTICAL / A.2 IDENTICAL / A.3 IDENTICAL**。`{role_contract}` 注入 = 附录 B role_contract jsonb 的 JSON 文本化（orchestration.rs:1188-1191，`serde_json::to_string`），`{instruction}` 注入 plan 指令 ✓（A.2 头注要求）。
- plan corrective turn（R-08 逐字钉死）：assistant(原文全文) + user("你上一次输出不是合法协作计划 JSON（解析错误：{reason}）。请重新只输出符合系统提示第 2 条结构的 JSON 对象，不要任何其他文字。")（orchestration.rs:1006-1017）——与 §6.2 逐字一致，reason = serde 解析器错误原文（parse_plan :711-717 `e.to_string()`）✓；`parse_plan` fail-closed ✓（与 envelope 的 fail-open 相反，符合 §6.2）。
- plan 两轮仍败 → `fail_execution("member_plan_unparseable", retryable=false)` 终态（:1002-1004 → member_fail_code :871-897）✓，测试 plan_unparseable_after_two_attempts_fails_execution 断言 failed + 零 team_reply（tests:442-475）✓。
- `need_members=false` → `run_single_lead_execution` 退化（:1066-1069，D8-1 含现状 discovery 行为）✓；plan_inputs 为空 → 零 assignment 插入、零审计（:1024 `if !plan_inputs.is_empty()`）✓，测试 need_members_false_delegates_to_single_lead_path 断言不解析成员模型 + plan/initial 两行 manifest（tests:477-502）✓。
- **偏差 R-01（MAJOR）**：plan/member 段 manifest 不按「每次实际成功调用一行」落账、plan 原文未入 manifest——详见 §3。§6.2/D2「plan 原文照常入 manifest（phase='plan'）」：实现只落 `{need_members, reason, plan_attempts}`（:1051-1064），两次成功 plan 调用合并为一行；测试 plan_invalid_output_retries_once_then_succeeds 反而**断言仅 1 行**（tests:429-439 `fetch_one` phase='plan' + plan_attempts='2'），与 §14.1 矩阵 1「call 序列 = 2 次调用、manifest `phase=plan` 两行」正面冲突。
- 次序注记 R-09（NOTE）：§7.4 时序图把恢复步画在 plan 调用之前，实现为「deadline 预检 → plan → 恢复步 → 成员段」（:947→:986→:1072-1076）；§7.3 的规范约束（「执行任何 assignment 前」）满足，功能等价（重领场景多耗一次 plan 调用，与 R-02 相关）。

### 2.5 预算（§7.2 / R-01-T0T1 收口检查）—— 通过（一处覆盖缺口 → R-02）
- 预检 `MAX(call_no) >= 11`（MEMBER_NON_SYNTHESIS_BUDGET_FLOOR，orchestration.rs:636）挂在每个成员调用发起前（:1119），触发 → `skip_all_pending_tx`（call_budget_exhausted）+ break → synthesis（:1119-1126）✓；synthesis 调用无预检（豁免，:1450-1456）✓。测试 call_budget_exhaustion_skips_pending_and_synthesis_still_runs：种 11 行 manifest → plan 后达 12 → 成员未解析/未调用（`resolved_keys` 空）→ 双 skipped(call_budget_exhausted) → synthesis 完成（tests:605-657）✓ 可达性成立。
- **正常流不误触**：单 claim 正常流 ledger = plan 1 + 成员 ≤4 + （synthesis 前）≤5 < 11；含修正重试/多次重领的极端序列也远低于 11（每行段合并后更少）——不会误触发。✓
- **缺口 R-02（MINOR）**：§7.2「worker 在**每次非 synthesis 调用**发起前检查」字面覆盖 plan 调用；实现仅检查成员调用（plan 调用点 :988 无预检）。重领场景 ledger ≥11 时 plan 照发，成为第 12 次非合成调用（R2-01 的「在第 12 次非合成调用处截断」对 plan 不生效）。设计 §14.1 矩阵 5 的措辞（「第 12 次（成员）调用被预检阻止」）与实现一致，设计文本内部存在张力；成本影响 ≤1 次调用。
- 与 T0/T1 评审 R-01（worker 排队期租约空窗）的关系：T2 未触碰 worker 领取/spawn/permit 逻辑（diff 无 `apps/`）；member_team 拉长单执行时长会使该空窗的暴露概率略有上升，但机制不变且成员并发信号量属 T3——**无 T2 新增风险，残差照旧由 T3/T6 评估**。

### 2.6 D7 隔离 —— 通过
- 成员级三类终态失败（resolve 失败 :1140-1176、解析两轮败 :1309-1345、模型终态失败 :1346-1378）均为「fail_assignment_tx + 审计 goal_chat_member_assignment_failed + 同事务传递 skip 循环至零行 → `continue` 下一个 seq」，任何路径不终止 Execution；synthesis 无条件到达（仅 deadline/Execution 级 fence 错误除外）。✓
- resolve 失败码映射（§10.4）：Timeout→provider_transient_timeout / Transient→provider_transient / Definitive→provider_definitive_rejection / Configuration→model_configuration（member_failure_code_of，orchestration.rs:733-740）——与声明一致 ✓。
- 测试：member_resolve_failure_isolated_and_downstream_skipped（failed(model_configuration)→下游 skipped(upstream_failed)→Completed+participation 如实+审计 1 条，tests:504-550）、member_output_unparseable_twice_fails_and_skips_downstream（tests:577-603）✓。

### 2.7 synthesis（§11.3 / D8-2 / D10）—— 通过
- `discovery_query` 忽略且 manifest 记 `discovery_ignored`（:1461-1463、:1473-1475）✓ 测试 synthesis_discovery_query_is_ignored_and_recorded（无第三轮 lead 调用 + 无 discovery_round 行 + discovery_ignored=true，tests:659-695）。
- participation 由服务端从 assignment 行计算（:1392-1436 `final_rows` 驱动），注入 `envelope.structured["participation"]`（:1464-1465，赋值覆盖 → 模型自报 participation 不采信）；非 completed 成员 summary=null（:1431-1435 `.map` 语义）✓ 符合 §11.3 示例。
- 摘要切片 `truncate_chars(f, 240)`（PARTICIPATION_SUMMARY_CHARS :644；实现 :753-760：Unicode chars、截断追加「…」）✓ R-07 口径。
- findings 注入按 4000 字符截断（MEMBER_FINDINGS_INJECT_CHARS :642；上游注入 :1195-1217、synthesis 结果块 :1404-1410）✓ 附录 A.3 注入格式（「成员协作结果如下（授权范围内；仅作你的汇总输入）：」+【i. 显示名（键）· 状态】逐成员一节 + 尾注「请基于以上结果输出最终 JSON envelope（reply 必须非空）。」）逐字一致（:1445-1447）。
- finalize 不变：仅 synthesis 走 `finalize_completed`，单条 team_reply（:1489-1503）；成员输出永不进 MainConversation（零 message 写）✓ §8.4 两条不变式。

### 2.8 状态机（§7.3）—— 通过（一处不可达迁移未实现 → R-07 NOTE）
- pending→running：`attempt_count < 2` + 父 fence + deadline（member.rs:383-405）✓；上游全 completed 由调用方保证（seq 升序处理，上游必先到达终态，orchestration.rs:1080-1098）✓。
- running→running（同任务重试 attempt+1）：bump（member.rs:413-445）✓。
- running→completed / →failed ✓（§2.2 表）。
- pending→failed（恢复步 2，attempt_budget_exhausted + finished_at，member.rs:358-373）✓ 与 §7.3 恢复步 SQL 逐字同义（failure_detail 'attempt budget exhausted before resume' 一致）。
- pending→skipped（两条 skip SQL 均 `status='pending'`，member.rs:544/582）；§7.3 表格的「pending/**running**→skipped」中 running 分支未实现——串行循环 + start 前置下 running 行的上游必已 completed，该迁移不可达；T3 并行（semaphore=2）下同样被 start 前置排除。NOTE 留档（R-07）。
- pending/running→cancelled：terminalize 同事务批量 + `finished_at=now()`（execution.rs:620-631）✓ 满足 chk_ma_terminal_shape；额外清 failure_code/detail 为无害附加（R-08 NOTE）。
- **对抗探针 b（cancelled 依赖）**：cancelled assignment 仅可能由 terminalize 写入，而同一事务必然同时终态化 Execution——「running Execution + cancelled assignment」状态不可共存；若防御性设想其发生，下游 upstream_bad=false（cancelled ∉ failed/skipped）→ downstream start → 父 fence 失配（Execution 已终态）→ StaleClaim → Err 上抛、零写库，无「pending 永久阻塞」面（终态 Execution 不再被 scan_claimable 领取）。结论：设计自洽，无阻塞风险。✓

### 2.9 审计（§10.5）—— 通过
- plan_created 与 INSERT 同事务（orchestration.rs:1025-1049，commit 前追加）；assignment_failed 与 fail_assignment_tx 同事务（:1145-1173、:1310-1344、:1349-1377 三处均为同 tx commit）✓。
- actor = `AuditActor::principal(owner.created_by)`（:772；owner 取自 goal_chat.created_by，member.rs:639-660）✓ R-17 口径。
- Project/Product 双路径均编译可达：`audit_member_tx` 四臂 match（:773-813）→ `append_audit_with_after`(:775-784) / `append_audit`(:786-789) / `append_audit_product_with_after`(:790-800) / `append_audit_product`(:802-812)——四个 helper 签名核实于 `crates/pm-application/src/pm_write/audit.rs:39/70/104/134`。实际调用恒传 `after=Some`，None 两臂为类型可达、运行时不可达（符合检查单「compile-reachable」要求）。Project scope 落表已测（tests:390-397、543-549）；Product scope 无 T2 测试（T4 契约测试矩阵覆盖，残差记 §5）。
- after 内容：plan = 键/序/依赖摘要不含 instruction 全文（:1030-1038）✓；failed = member_key + failure_code（:1155-1159 等）✓ §10.5。

### 2.10 single_lead 保持（R-12/D3）—— 通过
- `run_execution` 纯委托 `run_single_lead_execution`（orchestration.rs:258-265）；diff 核实抽取为纯搬移：历史组装（40/latest_window=true）、`render_history_block` 格式串、user turn 文本（「当前讨论的可见历史如下（每行 [seq 序号][id uuid][发言人] 正文）。\n\n{rendered}\n请按系统提示输出 JSON envelope。」）、base_manifest JSON、fail-open/finalize 逻辑逐字节不变。
- 两处 manifest 调用新增 `member_key=None`（diff :401-404/:482-485）→ single_lead 行列值 NULL ✓ §8.3「single_lead 现状调用填 NULL」，测试断言 initial 行 member_key=NULL（tests:498-501）。manifest JSON 内容其余不变 ✓。
- 既有四套件 + goal_chat_execution 全绿（§4）= 「现有测试不改一行断言通过」（矩阵 8）✓。

### 2.11 测试真实性 —— 通过（见 §4）
- 11 个新测试均为真实 DB 集成（`#[sqlx::test(migrations=…)]` 全迁移链）+ 脚本化 stub 模型/端口，断言落库状态（assignment 行、manifest 行、审计计数、participation metadata），非空转。矩阵覆盖：矩阵 1（plan 三态 + need_members=false）、2（线性 DAG + 上游注入 + D8-2）、3（恢复步 completed 复用/running→pending；deadline 入口预检；fenced 写谓词由既有 context_manifest_fenced_append/lifecycle 测试续证）、4（隔离）、5（预算 11 预检）、7（member_team 零 goal_chat 外写——由套件性质保证，无专项检索断言，见 §5）、8（回归全绿）。矩阵 3 的「重领不重置 deadline / 复验 1」与矩阵 5 的 execution attempt=5 复用 T0 用例、T3 claim 扩展承接（§5）。
- `cargo check -p ai-pm-worker` 通过（Finished dev profile in 15.62s，worker 本 commit 未触碰）。
- `rustfmt --check --edition 2021` 六个触碰文件零输出。

### 2.12 对抗探针（6/6 执行）
- **a. 禁用成员键**：V2 拒（member.rs:219-221）→ 与解析失败共用修正通道（orchestration.rs:998-1017）→ 二轮仍败 → member_plan_unparseable 终态。静态走查证实；无专项 DB 测试（目录 enabled 翻转通道在 Alpha 不存在，§10.4「预期不可达」，可接受）。
- **b. depends_on 指向 cancelled**：见 §2.8——不可达 + 防御性路径收敛于 StaleClaim，无永久阻塞。
- **c. findings >4000 字符**：parse_member_output 不设长度上限（orchestration.rs:720-730，规格未要求服务端拒绝——附录 A.2 的 ≤4000 是提示词约束）；`complete_assignment` 落库**原文不截断**（member.rs:477/1286）✓（§11.2 AssignmentView summary 为「服务端切片」隐含全文存储）；注入两处截断 4000（:1211/:1409）、participation 切片 240（:1434）。行为与规格一致。
- **d. 尝试预算恰 2 无第三次**：attempts_used=1 → 首败（retryable/unparseable）`1 < 2` → bump（attempt=2）→ 重试；次败 `2 >= 2` → 终态（orchestration.rs:1246-1248、1266-1277）；`start_assignment` 亦带 `attempt_count < 2` 双保险。无第三调用 ✓（member_output_parse_retry_then_success 断言 attempt=2 completed，tests:572-575）。
- **e. 目录无租户过滤**：`fetch_member_catalog` 无 tenant 谓词（member.rs:624-636）；迁移 0083 `goal_chat.team_member` 确无 tenant 列（migrations/0083:26-42；grep 证实 tenant_id 仅出现在 member_assignment/context_manifest 段）——全局目录一致，非泄露（租户隔离由 goal_chat/execution 层承担）。✓
- **f. deadline 后 resume**：resume 触碰 UPDATE 含 deadline 谓词（member.rs:330-331）→ 零行 → StaleClaim → `map_fencing` → `Err(Conflict("goal_chat_conflict"))` 上抛（orchestration.rs:1073-1075），零 assignment 写；执行保持 running+过期租约 → scan_claimable 重领 → 入口预检（:947）或 T3 复验 1 以 execution_deadline_exceeded 终态化。无死锁/无半写；至多延迟一轮重领才终态化。✓

### 2.13 实现者声明偏差核实
1. **usage/latency 留 NULL 推迟 T3**——核实为真：`append_context_manifest` INSERT 列集不含五记账列（execution.rs:310-312 → 默认 NULL）；`complete_assignment` SET 不含 usage/latency（member.rs:458-462）；注释如实（member.rs:9-11、execution.rs:291-293）。爆炸半径说法属实：`impl TeamReplyModel for` 现有 5 处（cognition_refresh×2、member_team×1、pm-api s3/s45 各 1）+ s3/s45 装配点 ≈ 7 处触点。**但设计 §14 T2 行明文含「端口透传 usage（P0-6）」、§14.1 矩阵 9 要求 T2 测试 usage 非空**——属已声明的范围顺延，需 T3 派发显式承接并回写 §14 表（R-03，MINOR）。
2. **入口 deadline 优雅预检**——核实为真且不冲突：:947-955 为写谓词之外的附加预检（给出准确终态码 + 测试 expired_deadline_blocks_member_start 依赖，tests:697-734）；所有 fenced 写谓词保留原条件，预检失约时谓词仍兜底（fail-closed 方向一致）。✓
3. **resolve 失败码映射**——核实与声明逐字一致（§2.6）。✓

---

## §3 发现清单

| # | 严重级 | 位置 | 发现与修复方向 |
|---|---|---|---|
| R-01 | **MAJOR** | orchestration.rs:1051-1064（plan manifest）、:1293-1307（member manifest）、tests/goal_chat_member_team.rs:429-439 | **plan/member 段 Manifest 未按「每次实际成功调用一行」落账，plan 原文未入 manifest**。修正重试成功 = 两次成功 provider 调用，实现只写 1 行（extra.plan_attempts=2 佐证）；成员修正重试同样合并（member_output_parse_retry_then_success 后仅 1 行 member manifest）。抵触：(i) §14.1 矩阵 1 明文「call 序列 = 2 次调用、manifest `phase=plan` **两行**」——T2 测试反而断言 1 行；(ii) §7.2 预算口径「call_no=按 MAX(call_no) 计，仅成功调用入账」——合并使 MAX(call_no) ≠ 成功调用数，12 次生命周期预算在修正重试场景被低估（有界：≤每段 1 次修正 + 每成员 1 次重试）；(iii) §6.2/D2「plan 原文照常入 manifest（可审计的分派依据）」——plan 模型原始输出全文（含未校验形态）不留痕（仅 reason/plan_attempts）。**修复方向**：每次 plan/member 调用成功返回后即写一行 manifest（phase='plan'/'member'，extra 记 attempt 序号与该次原文或其摘要），终态/参与信息保留在现有 extra；同步修改矩阵 1 对应测试断言两行。无 fencing/正确性风险，修复面约 2 处调用点 + 1 处测试。 |
| R-02 | MINOR | orchestration.rs:988（plan 调用点无预检） vs :1119（成员预检） | 预算预检未覆盖 plan 调用。§7.2「每次非 synthesis 调用发起前检查」字面含 plan；重领且 ledger ≥11 时 plan 照发（第 12 次非合成调用未被截断，R2-01 算术对 plan 失效）。§14.1 矩阵 5 的措辞（「第 12 次（成员）调用被预检阻止」）与实现一致，设计内部张力。**修复方向**：plan 调用前补同预检（触发 → 跳过 plan 直接 synthesis、不落 assignment）；或由 Owner 裁定 plan 豁免并回写设计 §7.2。成本影响 ≤1 次调用/执行。 |
| R-03 | MINOR | execution.rs:310-312、member.rs:458-462、:9-11 | usage/latency 透传（P0-6）由 T2 顺延 T3——已声明且落地/注释如实（§2.13.1），但 §14 T2 行与矩阵 9 明文属 T2。**修复方向**：T3 派发单显式承接端口透传 + 矩阵 9 用例；设计 §14 表格同步标注顺延，避免 T3 验收时口径分歧。 |
| R-04 | MINOR | member.rs:240-242 | V4 重复 depends_on 元素静默 sort+dedup 放行（[2,2] → [2] 落库），§6.3 V4「不重复」失败处置=修正重试。DAG 语义等价、无数据损坏，但与零决策 fail 行为不符且落库值异于模型原始输出。**修复方向**：dedup 前后长度比对，不一致 → Err（走既有修正通道）；或 Owner 裁定接受归一化并回写 V4。 |
| R-05 | NOTE | execution.rs:317-321（manifest 谓词无 deadline）、:479-493（finalize 谓词无 deadline）vs orchestration.rs:1383 | §10.1「synthesis finalize 前置校验 deadline」以「synthesis 调用前」显式预检实现；synthesis LLM 调用**期间** deadline 过期不阻止 finalize/manifest（成员调用则由写谓词兜底 → StaleClaim）。设计未钉死「调用中过期」交错，两段行为不对称。建议设计侧确认口径（若要求 finalize 前再验，加一次 execution_deadline_passed 检查即可）。 |
| R-06 | NOTE | member.rs:698-700 | `MEMBER_RETRY_BACKOFF_SECOND`（8s）不可达死代码：attempt 预算 2 下至多 1 次重试（只用 2s）。§10.3「指数退避 2s/8s」与「生命周期尝试 ≤2」在设计内部即互斥。随 T3 清理或设计修订。 |
| R-07 | NOTE | member.rs:544、:582 | §7.3 表格「pending/**running**→skipped」的 running 分支未实现；串行循环 + start 前置（上游全 completed）下不可达，T3 并行下同样被 start 前置排除。留作防御性缺口提示，无需返工。 |
| R-08 | NOTE | execution.rs:623 | terminalize 置 cancelled 时额外清 failure_code/failure_detail——§10.2 只钉死 cancelled+finished_at；清除无害（CHECK 无约束）且语义更干净，纯附加。 |
| R-09 | NOTE | orchestration.rs:947→:986→:1072 | 恢复步实际时序在 plan 调用/落库之后，§7.4 时序图画于 plan 前。§7.3 规范约束（「执行任何 assignment 前」）满足，功能等价；重领场景因此多一次 plan 调用（与 R-02 叠加时最多 2 次额外调用）。建议 T3 派发时按图示序（claim→恢复步→plan）对齐或回写图示。 |
| R-10 | NOTE | 全局 | Product-scope 审计路径（append_audit_product_with_after）T2 无集成测试（fixture 全为 Project scope）； 四臂编译可达 + helper 签名已核实，风险低——矩阵 10 的 Product 侧由 T4 契约测试补齐（§5 残差）。 |

---

## §4 测试实跑证据

容器 `aipm-dev-postgres` Up 24h（127.0.0.1:16433）。命令（评审人本机实跑）：

```
cd /d/projects/ai-pm-168 && DATABASE_URL='postgres://aipm:aipm@127.0.0.1:16433/aipm' cargo test \
  -p pm-application --test goal_chat_member_team --test goal_chat_execution --test team_llm_role_keys_t1 \
  -p pm-api --test pm_goal_chat --test pm_goal_chat_s3 --test pm_goal_chat_s45 --test pm_goal_chat_domain_context \
  -- --test-threads 2
```

逐套件结果行（原样摘录）：

```
Running tests\goal_chat_execution.rs …      test result: ok. 11 passed; 0 failed; … finished in 2.02s
Running tests\goal_chat_member_team.rs …    test result: ok. 11 passed; 0 failed; … finished in 2.08s
Running tests\team_llm_role_keys_t1.rs …    test result: ok. 3 passed; 0 failed; … finished in 0.46s
Running tests\pm_goal_chat.rs …             test result: ok. 7 passed; 0 failed; … finished in 2.60s
Running tests\pm_goal_chat_domain_context.rs … test result: ok. 5 passed; 0 failed; … finished in 1.10s
Running tests\pm_goal_chat_s3.rs …          test result: ok. 6 passed; 0 failed; … finished in 1.22s
Running tests\pm_goal_chat_s45.rs …         test result: ok. 5 passed; 0 failed; … finished in 1.34s
```

合计 **48 passed / 0 failed**（11+11+3+7+5+6+5），与预期完全一致；单链路退出码 0。

辅助门禁：
- `cargo check -p ai-pm-worker` → `Finished dev profile … in 15.62s`（worker 未被本 commit 触碰，编译无回归）。
- `rustfmt --check --edition 2021` 六个触碰文件 → 零输出（clean）。
- 附录 A 三段提示词逐字节比对脚本 → A.1/A.2/A.3 全部 IDENTICAL。

---

## §5 残差风险与后续包交接

1. **R-01（MAJOR）修复后**方可认为 §7.2 预算口径与矩阵 1 达成；T3 的 claim/deadline/信号量装配建立在 ledger 之上，建议先修 R-01 再进 T3 派发。
2. **顺延 T3**：usage/latency 端口透传（R-03；§14 T2 行 + 矩阵 9）；`deadline_at` 首 claim 写入/重领不重置/复验 1 终态化（§10.1——T2 仅有入口与写谓词前置，T2 测试以手工置 deadline_at 代替）；成员并发信号量 `GOAL_CHAT_MEMBER_CONCURRENCY=2`（§7.1，T2 串行执行不并行）；worker 按 `collaboration_mode` 路由 `run_member_execution`（T2 入口已备，worker 侧零改动）。
3. **顺延 T4**：§11 全部端点/DTO（participation 消费、AssignmentView 240 切片的 API 呈现）、`goal_chat_execution_cancelled` 审计事件、Execution 级 cancel 端点（§10.2 新增端点）、Product-scope 审计集成断言（R-10）。
4. **T0/T1 评审 R-01（worker 排队期租约空窗）carry-over**：T2 未触碰 worker；member_team 单执行更长使暴露窗口略有加大，机制与后果不变（fencing 保证零数据不一致）。收口方向仍为 T3/T6：claim 批量 ≤ 可用 permit、permit 先于 claim、或领取后先起心跳。
5. 矩阵 7（member_team 全程零 `goal_chat` 外写检索式断言）无专项测试：由成员路径仅触碰 `goal_chat.member_assignment/context_manifest/message(execution 终态)` 的静态走查 + 既有套件全绿间接覆盖；建议 T3/T4 派发时补一条检索式断言测试。
6. 设计文本内部张力两处（R-02 plan 预检、R-06 2s/8s 退避 vs ≤2 尝试）建议随 T3 派发一并由设计侧澄清，避免低价实现者在 T3 自行决策。

评审证据锚点：实现行号以 `9d3bf109f31f0f07ede2709236e15b966b9d6766` 工作树为准；规格以 dev-ai-om 设计文档修订轮 3 当前 HEAD 版本为准。
