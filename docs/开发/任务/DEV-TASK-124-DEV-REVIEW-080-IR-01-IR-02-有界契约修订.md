# DEV-TASK-124 — DEV-REVIEW-080 IR-01 / IR-02 有界契约修订

- Task ID: `DEV-TASK-124`
- Goal: `DEV-GOAL-001`
- Type: **DESIGN + DOCUMENTATION**
- Status: **STOPPED — 2026-12-23 执行会话 pickup 后在 §2 基线核验处停止（见 §12）；superseded by [DEV-TASK-125](./DEV-TASK-125-DEV-REVIEW-080-IR-02-消费侧关系过滤防旁路补充.md)。原派发：Owner 2026-12-23 批准派发至执行会话 `sess_4e9d6944-ec06-4060-b4a0-7c98ec054d53`（Idevance 工程，2026-12-23 建立）**
- Authorization: **Owner-authorized, bounded documentation remediation only**（2026-12-23 本对话明确授权）。不得将本任务解释为 Owner 接受契约、冻结 API/协议或授权实现。
- Dispatch record: 2026-12-23 控制会话按 Owner「好」派发至上述执行会话；上下文包 = 本契约文件（含 §2 钉定基线）+ 仓库 AGENTS.md 纪律（mainline-only / 显式路径 add / 禁 gh push）+ Required return 要求。
- Owner: Idevance Owner / Project Control Session
- Domain owner: AI-PM / Goal-chat（membership 与 Explorer 组合语义）；ProjC（仅拥有技术对象/关系事实及其提供方可见性规则）
- Target repository: `Idevance/dev-ai-om`
- Target branch: `main`（遵循仓库仅主线工作流；不创建 branch / PR）
- Readiness baseline: `main@2ad33a6d36833af164da4fa6c7f7fecb7ab6cf8f`
- Parent / related tasks: [DEV-TASK-123](./DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md), [DEV-TASK-122](./DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md)
- Review: [DEV-REVIEW-080 独立评审报告](../评审/DEV-REVIEW-080-INDEPENDENT-REVIEW-REPORT-2026-12-23.md) — **INDEPENDENT / CHANGES REQUIRED**

## 1. Objective

针对 DEV-REVIEW-080 的 IR-01、IR-02 两项开放 P2，完成一次范围严格受限的逻辑文档修订，使 P1-01 内部稳定性语义、Subject/CUT 候选策略，以及 P1-01 与 P1-02 的关系端点展示组合规则一致、闭合、可供 Owner 决策。

本任务由 Harness 执行。当前任务只完成执行准备和明确授权；执行者必须先核验本任务的精确基线与授权，随后才可实施下述中央文档修改。

## 2. Exact inputs and pinned baselines

执行者必须在开始前重新读取并核对以下精确对象。若任一目标契约 blob 不匹配，停止并报告，不得在漂移版本上继续：

| 工件 | 路径 / 基线 | 精确 Blob / SHA | 状态与用途 |
|---|---|---|---|
| P1-01 | `docs/设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md` | `31c3cb73978a5518adbafc36865b9288584ddc51` | DRAFT；本任务唯一主要修订目标 |
| P1-02 | `docs/认知/ProjC-技术关系逻辑与读取契约-V0.1.md` | `aad3865cf686e16ce208663f872fccb8dbf9b1e5` | DRAFT；只读核对，不预期修改 |
| Explorer 设计 | `docs/设计/HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md` | `e8829534eafcd2ca619ccae3419d949bc54b91bb` | ACCEPTED WITH CONDITIONS；Subject 切换不改变节点集合 |
| 独立评审报告 | `docs/开发/评审/DEV-REVIEW-080-INDEPENDENT-REVIEW-REPORT-2026-12-23.md` | `e6803d48909ffab7ffe32c96033fff6f5736490f` | IR-01 / IR-02 的权威发现与修复要求 |
| 评审请求 | `docs/开发/评审/DEV-REVIEW-080-P1-01-P1-02-逻辑契约独立评审请求-2026-12-23.md` | `2993e95f46e3d45ef592aba8e7a282f7505a6440` | 原始精确目标与评审范围 |
| DEV-TASK-123 | `docs/开发/任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md` | `ae474b0ba29bba86aef1996efd146095d39a6006` | 需要同步的父任务记录 |
| DEV-TASK-122 | `docs/开发/任务/DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md` | `c4550aca5fb963364244d0bac7a88e63c3e87906` | 需要同步的消费方依赖记录 |
| DEV-REVIEW-080 作者侧报告 | `docs/开发/评审/DEV-REVIEW-080-作者参与审查报告-2026-12-23.md` | `5d488486ffad20f6393ce604ae48ceefec123caa` | 历史整改轨迹；不得替代独立评审 |
| Repository instructions | `AGENTS.md` | `876380794fb3bfd39e4c1213ec907e767ae569a4` | 强制执行规则 |

认知上下文索引及约束（已由任务协调方读取；执行者仍须按当前仓库指令确认相关内容是否漂移）：

- 三领域索引：[认知 README](../../认知/README.md) — blob `e977cedf73c439d87b6bf68082a5d841efd61c08`。
- KB 索引/基线：[KB](../../认知/KB.md) — `bd1975e8b2710609c95bdec213b4ba7956f527e0`；[KB V1 设计基线](../../认知/KB-V1-设计-基线.md) — `41e75aa39d05f3a35bc3e1d97713aacf8d479727`。KB 不拥有本任务涉及的 Explorer membership 或技术关系事实；仅用于确认权威边界。
- PC 设计上下文：[PC V1 服务设计候选](../../认知/PC-V1-服务-设计-候选-2026-12-17.md) — `1c76fe4fb22b1e6034f52e687d5c94aa1cf38a23`。它是 DRAFT，不作为批准的产品事实；本任务不修改 PC 语义。
- ProjC 基线：[独立重构架构基线](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) — `f44c50c93293623b176205a1cb29bfe6253b12e5`；[ProjC 数据模型与治理基线](../../认知/PROJC-数据-模型-与-治理-基线-V1.md) — `1a58e5bf2bdf75b5549b431b80f02c54817da1b8`。
- Cognition loading policy: `docs/认知/加载-策略.md` — `88588cb98f522435733f9f1df2ad81bf4c2ffcbd`。

## 3. Findings to resolve

### 3.1 IR-01 — Subject/CUT 候选与集合稳定性不变量冲突

独立报告指出，P1-01 §1 / §3 / §8 row 1 对 Subject 切换保持集合稳定作了无条件表述，但 §3.2 候选 3 仍可能把 Subject activation 作为 membership 触发器；若按字面选择，材料内部自相矛盾。

**修订要求：**

1. 以已接受 Explorer 设计 §1、§2.1、§4.3 的不变量为准：**切换当前 Subject 本身不得改变 Goal-chat Explorer membership 集合**；切换只改变当前 Subject activation 呈现和布局权重。
2. 明确区分：
   - Subject activation：独立的视图/关系状态，不自动创建、移除或改变 membership；
   - Goal-chat membership 变化：必须由未来 Owner 接受的独立 membership 来源/规则触发，且不能依赖“当前正在查看哪个 Subject”这一瞬时视图选择。
3. 收敛 §3.2 候选 3：不得继续把普通 Subject activation/deactivation 写成可直接触发 membership 的候选。若保留 CUT 驱动的候选，只能描述为待 Owner 决定的、Goal-chat 范围明确的 membership 变更来源；不得从 Subject activation、当前 Subject 切换或单个 Subject active refs 推导纳入/移除。
4. 在 §4 对应段落说明：若未来有人提出必须随当前 Subject 改变节点集合的策略，该策略与当前已接受 Explorer 设计冲突，必须先正式重开并重新接受 Explorer 设计；不得仅通过选择 M-07 候选绕过。
5. 同步 §1、§3 首段/不变量、§3.2 候选、§4 和 §8 row 1。避免仅在一处增加限定而其他位置仍保留无条件冲突。
6. 不得替 Owner 选择 M-07 的最终成员来源；显式 membership、Project inventory 默认纳入、Goal-chat-scoped CUT 触发等策略仍保持候选/待决，除非上位已接受材料已明确排除。

### 3.2 IR-02 — 集合外但可见端点的关系展示组合行为未定义

P1-01 §8 row 9 将“集合外/不可读对象”一并交由 P1-02 端点可见性规则处理，但 P1-02 §5 只定义 ProjC 侧授权/解析可见性，不知道 Goal-chat membership。必须补齐消费者侧组合语义，不得把 membership 概念塞入 ProjC 提供方的端点授权谓词。

**修订要求：**

1. 清楚区分两个独立门槛：
   - ProjC 提供方门槛：按 P1-02，对所有端点执行 ProjC 自身的授权、解析和可见性判断；任一端点不可见/无权/缺失/退役/解析失败/可见性未知时，整条关系不返回。
   - Goal-chat Explorer 消费方门槛：即使 ProjC 返回关系，只有当关系的**所有端点均属于当前 Goal-chat 已解析 membership 集合**时，Explorer 才可展示该关系。
2. 对“端点对读取主体可见、但不属于当前 Goal-chat membership”的情况，定义保守默认：**Explorer 隐藏整条关系**。不得绘制悬空边、创建占位节点、仅保留成员端点徽标，或在关系详情、计数、筛选、搜索、分页/元数据中泄露被隐藏关系。
3. 该 membership 过滤是 Goal-chat/Explorer 消费侧呈现规则，不是 ProjC 授权规则；不得要求 ProjC 接收 Goal-chat membership、不得改变 ProjC 关系权威、不得将 membership 当作 ACL。
4. P1-01 §8 row 9 必须分别列明“集合外但 ProjC 可见”与“ProjC 不可见/无法解析”等状态，并给出完整组合结果；不得继续笼统引用“按 P1-02 处理”。
5. 将“是否允许任何非默认的关系表示例外（例如只显示成员侧摘要）”登记为 Owner 明确决策项，并标明默认仍为整条关系隐藏；任何例外必须先完成安全/隐私影响审查、明确不泄露非成员端点或关系存在性，并获 Owner 明确接受。不得由本任务自行启用例外。
6. 同步 M-07 的描述或新增一个有明确责任人的待决项，确保 membership 来源决定同时覆盖关系端点 membership 的组合行为；不得把该缺口留在任务/契约责任之外。

## 4. Scope

### In scope

- 修订 P1-01 指定章节，解决 IR-01 / IR-02。
- 必要时仅为一致性同步更新 DEV-TASK-123、DEV-TASK-122 与 DEV-REVIEW-080 评审请求中的状态、精确 blob 引用和后续复核说明。
- 更新 P1-01 版本记录，列出 DEV-REVIEW-080 IR-01 / IR-02 及本次修订摘要。
- 将 DEV-REVIEW-080 后续复核请求限定为 IR-01 / IR-02 定向复核；原评审者若执行复核，必须标记 **NOT INDEPENDENT**（已阅读并评审过旧版本，且当前复核属于同一评审轨迹）。本任务执行者不得代替该评审者出具复核结论。
- 更新 Issue [#47](https://github.com/Idevance/dev-ai-om/issues/47) 的评论，记录修订后的精确 P1-01 blob、IR-01 / IR-02 的处置和定向复核请求；不得删除或改写原始独立评审结论。

### Explicit non-goals

- 不修改 P1-02，除非修订时发现一个必须由 ProjC 所有者处理的独立错误；若出现此情况，停止并报告，不在本任务内扩展。
- 不修改 Explorer 已接受设计来迁就契约候选；若发现无法在当前设计不变量内闭合的问题，停止并向 Owner 提出明确决策请求。
- 不替 Owner 决定 M-07 membership 来源、生命周期、Project inventory 默认纳入、显式 membership 或 CUT 策略。
- 不创建/修改 HTTP API、DTO、JSON Schema、数据库、迁移、服务代码、前端、测试、CI、CUT 或协议线路定义。
- 不操作 `Idevance/congition`、`Idevance/ai-pm`、`Idevance/ai-pm-frontend` 的源代码或数据。
- 不创建 branch / PR，不合并 PR，不发布或部署。
- 不执行独立评审，不声称本任务交付已经 PASS 或获得 Owner 接受。

## 5. Allowed write set

仅允许写入以下路径：

1. `docs/设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md`
2. `docs/开发/任务/DEV-TASK-124-DEV-REVIEW-080-IR-01-IR-02-有界契约修订.md`（仅追加执行状态/结果链接，不得改写授权和原始范围）
3. `docs/开发/任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md`
4. `docs/开发/任务/DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md`
5. `docs/开发/评审/DEV-REVIEW-080-P1-01-P1-02-逻辑契约独立评审请求-2026-12-23.md`
6. `result/DEV-TASK-124/README.md`
7. `result/DEV-TASK-124/DEV-TASK-124-执行报告.md`

GitHub Issue #47 仅允许追加评论，不允许覆盖/删除原始 Issue 正文或评论。

所有写入必须遵守根 `AGENTS.md` §1.2 仅主线工作流：每次写入前重新核对 main HEAD 和目标文件当前 blob；同一文件串行更新；每次提交后重新读取并核验实际内容，再继续下一项。若主线出现并发更新，先 fetch/reconcile，不得覆盖他人提交。

## 6. Execution plan

1. 读取根 `AGENTS.md`、认知索引/加载策略、三领域相关基线、精确评审报告、Explorer 已接受设计、P1-01/P1-02 和 DEV-TASK-122/123；记录实际读取的精确 SHA。
2. 验证当前 `main` HEAD 及 §2 所列所有目标 blob。P1-01 或 P1-02 漂移时停止，向协调者提交新基线差异；不得自动改目标。
3. 对照 IR-01 / IR-02 与已接受 Explorer 设计，先形成最小修订方案；不得把 Owner 待决策略写成既定事实。
4. 修订 P1-01，并逐条核对 §3.1 / §3.2 / §4 / §8 / M-07 逻辑一致性。
5. 对照 P1-02 §5，核验 ProjC provider visibility 与 Goal-chat consumer membership filtering 是两个独立顺序门槛；P1-02 保持不变。
6. 更新 DEV-TASK-122 / 123 的引用、状态和依赖说明；更新 DEV-REVIEW-080 请求，pin 新 P1-01 blob 并请求原评审者对 IR-01 / IR-02 做定向复核，标记 NOT INDEPENDENT。
7. 追加 Issue #47 评论，包含旧结论保留、新 blob、变更摘要和定向复核状态。
8. 在 `result/DEV-TASK-124/` 创建 README 与执行报告，记录精确 SHA、diff、逐项验收证据、任何未执行检查及残余问题。
9. 对所有改动执行 Markdown/链接检查；核对最终 diff 仅含允许路径；逐项映射验收标准。
10. 更新本任务执行日志与结果链接；任务状态只能报告为 Delivered / Pending Targeted Review，不得自行标记 Completed/Accepted。

## 7. Acceptance criteria

| ID | Criterion | Verification / evidence |
|---|---|---|
| A1 | P1-01 §1、§3、§3.2、§4、§8 row 1 对 Subject 切换与 membership 稳定性的语义一致 | 逐段对照 Explorer 已接受设计；无无条件冲突 |
| A2 | Subject activation 本身不自动创建/移除 membership；Goal-chat/CUT membership 来源仍由 Owner 决定 | P1-01 文字检查；M-07 仍开放 |
| A3 | 任何随当前 Subject 切换改变节点集合的策略被明确标记为与当前已接受设计冲突，须先重开设计并获 Owner 重新接受 | P1-01 §3.2 / §4 明确说明 |
| A4 | P1-01 与 P1-02 组合规则闭合：关系所有端点既须通过 ProjC provider visibility，又须属于当前 Goal-chat membership | 逐项状态矩阵/验收行检查 |
| A5 | 集合外但 ProjC 可见的端点不会产生悬空边或旁路；整条关系默认隐藏，所有 UI 查询/计数路径一致 | P1-01 §8 row 9 及安全呈现说明 |
| A6 | ProjC 授权谓词不包含 Goal-chat membership，P1-02 未被错误修改 | P1-02 最终 blob 与基线一致 |
| A7 | M-07（或新增有责任人的待决项）明确覆盖关系端点 membership 组合规则和任何例外决策；不擅自关闭成员来源决策 | 待决项表检查 |
| A8 | DEV-TASK-122 / 123 / DEV-REVIEW-080 请求的精确引用、状态和后续复核说明一致 | 逐文件核验 |
| A9 | Issue #47 追加修订说明；原独立评审报告及原始 Issue 正文未被覆盖 | Issue comment 链接/内容核验 |
| A10 | 变更严格位于 Allowed write set；没有 API/schema/code/CUT/实现仓库改动 | Git diff / commit changed-path 检查 |
| A11 | 结果 README 与执行报告包含精确 blob/commit、diff、验收矩阵和残余风险 | 结果目录文件检查 |
| A12 | 最终状态如实标记 Delivered / Pending Targeted Review；没有宣称 Owner 接受、独立复核 PASS 或实现授权 | 任务日志与报告检查 |

## 8. Authorization and stop conditions

**Explicitly authorized:** 在本任务允许写入范围内，对 `Idevance/dev-ai-om` 的中央逻辑文档进行 IR-01 / IR-02 有界修订、状态同步、评审请求更新、Issue #47 追加评论及结果归档。授权来源为 Owner 2026-12-23 明确指示“授权；推荐到在 dev-ai-om 确认任务能够执行为止，任务会由 harness 执行”。

**Not authorized:** 任何 API/DTO/schema/DB/服务/前端/测试/协议/CUT 实现；任何实现仓库写入；任何 PR/branch/merge/release/deployment；任何未列入 Allowed write set 的文件写入；替 Owner 选择 membership 来源；自我独立评审或最终接受。

**Stop and report if:**

- P1-01 / P1-02 精确基线漂移，或发现新的作者侧/第三方修改影响 IR-01 / IR-02；
- 当前已接受 Explorer 设计无法与要求的关系端点组合语义同时成立；
- 需要决定 M-07 的最终 membership 来源、授权策略或新的产品行为才能完成修订；
- 发现必须修改 P1-02、跨服务协议或 ProjC 权威事实才能闭合；
- 需要写入允许列表之外的文件或执行任何更高权限操作；
- GitHub main 并发更新导致无法安全串行提交。

## 9. Risk and recovery

- 影响面：仅中央文档与评审跟踪记录；无运行时、用户数据或服务行为影响。
- 主要风险：文档把消费侧 membership 过滤误写成 ProjC 授权规则；或误把待决 membership 来源写成 Owner 已决定。
- 缓解：严格分离 provider visibility 与 consumer membership；保留 M-07；P1-02 不变；逐条检查已接受 Explorer 设计。
- 可逆性：文档提交可通过后续明确修订恢复；不得 force-push 或重写历史。
- 无生产数据、密钥、凭据或不可逆操作。

## 10. Required return

Harness 必须返回：

- Task ID、执行会话/工具、开始/结束时间；
- 起始 main HEAD、最终 main HEAD；
- 每个变更文件的 before/after blob SHA；
- 所有提交 SHA 和 changed-path 清单；
- IR-01 / IR-02 逐项处置说明；
- A1–A12 验收矩阵及精确证据；
- Issue #47 评论链接；
- 新的 P1-01 blob SHA；
- 明确的未解决项和 targeted review 状态；
- 任何偏差、停止条件或未执行验证。

## 11. Readiness confirmation

- [x] Owner 明确授权范围仅为中央文档 IR-01 / IR-02 修订。
- [x] P1-01 / P1-02 / Explorer 设计 / 独立评审报告均已钉定精确 blob。
- [x] IR-01 / IR-02 有可执行的有界修复要求；无需 Harness 自行选择 M-07。
- [x] 目标仓库仅主线写入规则已明确；没有 branch / PR 步骤。
- [x] Allowed write set、验收标准、证据要求和停止条件完整。
- [x] 不需要 API、Schema、服务代码或跨仓库实现权限。
- **Readiness decision: READY FOR HARNESS EXECUTION**（2026-12-23，项目控制会话依据当前 dev-ai-om 文档、精确基线及 Owner 授权核验）。
- **Execution state: STOPPED（2026-12-23）。** 本任务由 Harness 执行；创建会话只创建并核验任务契约。执行会话 pickup 后在 §2 基线核验处停止，未执行 IR-01 / IR-02 修订；详见 §12。

## 12. Status log

- 2026-12-23: Owner authorized bounded remediation and specified Harness execution. Task created on `dev-ai-om/main` after verifying the current baseline. Readiness confirmed; awaiting Harness pickup. No contract or implementation files changed by task preparation.
- 2026-12-23 **Started**：执行会话 `sess_4e9d6944-ec06-4060-b4a0-7c98ec054d53`（ZCode harness）按控制会话派发 pickup（派发登记提交 `631cb793`）。逐字加载根 `AGENTS.md`、本契约与 §2 所列基线；起始 `origin/main@631cb793`，核对期间主线前进至 `b8ef64c7`（其间提交均未触及 P1-01 / P1-02）。
- 2026-12-23 **STOPPED — §2 基线核验未通过，未做任何契约修订。** P1-01 实测 blob `c8fbd4132c62d5e93a8d4f649398676a4634574f` ≠ 钉定 `31c3cb73978a5518adbafc36865b9288584ddc51`：作者侧提交 `7e360d062f3221a5278a1681e0774a669b32970a`（11:44:59，晚于本任务创建提交 `a1a8fbc8` 8 分钟）已在 P1-01 完成 IR-01 / IR-02 作者侧有界整改并新增 M-09。其余钉定漂移：评审请求 `2993e95f`→`6ac9fcaf`、DEV-TASK-123 `ae474b0b`→`5fec529b`、AGENTS.md `87638079`→`4b0eefd8`（新增 §1.5）、认知 README / 加载策略 / PC 设计候选（索引登记与 TB-016 补记）；P1-02 `aad3865c`、Explorer 设计 `e8829534`、独立评审报告 `e6803d48`、DEV-TASK-122 `c4550aca`、作者报告 `5d488486` 未变。触发 §2（“不得在漂移版本上继续”）与 §8 首条停止条件。
- 2026-12-23 **处置（控制会话即派发方同日明确裁定）**：本任务记为 STOPPED，并由 [DEV-TASK-125](./DEV-TASK-125-DEV-REVIEW-080-IR-02-消费侧关系过滤防旁路补充.md) 取代——125 以 P1-01 `c8fbd413` 为目标补齐 IR-02 消费侧关系过滤防旁路语义（分页/游标/排序/元数据/聚合/缓存投影不泄露；membership 过滤是消费侧呈现规则而非 ProjC 授权规则；M-09 例外前置条件）。本任务 A1–A12 **未达成，亦不宣称达成**；§4 的 DEV-TASK-122/123 同步与 Issue #47 追加由 125 交付承接（122/123 同步系经同一裁定的授权范围扩展）。结果材料见 `result/DEV-TASK-125/`。本记录不改变本任务的授权与原始范围，不构成 Owner 接受、独立复核结论或实现授权。
