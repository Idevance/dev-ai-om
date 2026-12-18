# DEV-REVIEW-027 — DEV-TASK-056 第一条验收标准：跨仓库统一契约证据核查

- Date: 2026-12-13
- Review type: 验收证据核查（acceptance evidence audit）——对 DEV-TASK-056 验收标准 1（"Every invariant maps to one technical authority, enforcement point, evidence producer and observable proof; unresolved conflicts remain explicit"）做逐项证据核对；同时核查 C-1…C-5 在 V0.3 中的落实
- Reviewer qualification: **出具 DEV-REVIEW-024/026 的同一独立审查会话；不是任何实现仓库或契约候选的撰写会话；仅提供咨询证据，无批准权。** 本核查不是 Owner 验收，不改变 DEV-TASK-056 的状态，也不构成任何实现/协议冻结/平台签署授权。
- Audit baseline: dev-ai-om main `f13e2afc038d51e5663ce4473c998bf3d31d28f6`（= 核查开始时 origin/main；本地含本会话的链接修复提交）。治理与认知文档的精确 blob 见 §13 索引。
- Implementation evidence baseline（四个仓库默认分支，`git ls-remote` 核查时与 2026-12-12 中期对账记录一致，未移动）:
  - `Idevance/ai-pm master@515e2d1c30dd61e7642d45058529b6fb6e503d34`
  - `Idevance/sem main@73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`
  - `Idevance/window-runner main@1203a07472177485f56e3d086225e2fc8f06b460`
  - `Idevance/linux-runner main@59380b34a1fdeb2d187099718250fb8d8927a37e`
- Method: 契约侧按当前 blob 重读（决策包 006/007、OR 来源包、V0.3、V0.2、V1.3.1、DEV-REVIEW-023/024/025/026、证据基线、分配矩阵、中期源码对账报告）；实现侧在四个精确 commit 上以 `git grep`（带对照组词）、逐文件读取（含迁移 SQL 与测试源码）做只读取证；中期对账报告记录的 28 个文件 blob 全部在对应 commit 上复现（28/28）；CI 仅查询既有 workflow run 结果，未执行任何测试、探针或主机操作。
- Verdict: **PASS_WITH_FOLLOW_UP（建议结论，咨询性质）。** 验收标准 1 的字面要求——每项不变量都映射到唯一权威、执行点、证据生产者和可观察证明，且未解决冲突保持显式——在已确认契约（V0.2 及条件按 V0.3 落实，blob `e16dd376`）与 Owner 批准的 V1.3.1 中成立；本核查新登记 2×P3（EA-1、EA-2），均不推翻任何权威映射、不隐藏任何冲突。实现证据按条款逐项记录为无/部分/未证明，与 §10 门槛一致。是否据此完成 Owner 验收由 Owner 决定。
- **N-2 撤回声明（Owner 指示显式记录，2026-12-13）**：本核查在 §7 EA-1 中**撤回 [DEV-REVIEW-026](DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md) §5 N-2**。经一手源码核对（迁移 0055 blob `7cebbd0e` L15/L61-64/L63-64 与 `workspace_reclamation.rs` blob `f430ed9e` L128-152），`delivery.workspace_reclamation` 自建表起即带 `claim_token` 与租约，V0.3 §9 OR-09 的原文"claim fields (incl. `claim_token`)"与源码一致、本就正确；N-2 建议的"把 §9 改成与 §2 一致"方向错误，会将正确的文字改错。正确的下一次有界修订对象是 V0.3 §2 的 `claim_token` 行（见 EA-1）。V0.3 精确 blob `e16dd376`、DEV-REVIEW-026 与已确认决策包均不修改。
- Not performed: 未修改任何实现仓库；未执行测试、平台探针、主机操作或文件系统变更；未修改 V0.3/V0.2/V1.3.1 的任何 blob；未修改 DEV-TASK-056 的状态或验收标准勾选。

## 1. 核查范围与基线版本

- 已确认契约基线：**V0.2 及其条件 C-1…C-5，按 V0.3 落实**——V0.3 精确 blob `e16dd37631edfba260c337c097b78c73672a7025`（commit `7277c32`），Owner ACCEPT（DEV-REVIEW-026 §7；DEV-DECISION-PACKAGE-007 §7）。
- 设计基线：V1.3.1（Owner 批准 blob `f9b794ee…`；当前文件 blob `f96b8b4f…`，规范性段落与批准文本一致——DEV-REVIEW-024 以 `git diff` 独立核对；本核查再次抽查 §A.1/§J/§K.4/§L.1/§O.3/§S–§AA 原文）。
- 决策基线：DEV-DECISION-PACKAGE-006（D13-1…6、D14-1…7）与 007（OR-01…OR-09；§6 V0.2 确认；§7 V0.3 确认）。
- 本核查不重开任何已确认决定；V0.3 文件保持不动。

## 2. 证据核对方法与可信度声明

1. **文档 blob**：所有被引文档先取 `git rev-parse HEAD:<path>` 记录 blob 再引用（§13）。
2. **实现 blob 复现**：中期源码对账报告（blob `c8cf544ca380`）§2/§8/§8.5 记录的 28 个（仓库，文件，blob）三元组逐一在四个 pinned commit 的 `git ls-tree` 上复现，全部一致（28/28）。即：**该报告的源码证据与当前默认分支仍精确对应，无漂移**。
3. **零命中扫描均带对照词**：每次全树 `git grep -F` 扫描都先用已知存在的词验证方法有效（ai-pm 对照组 `sem_released_at` 14 行、`workspace_reclamation` 93 行；SEM 运行时对照组 `release_requested` 4 行、`binding_epoch` 14 行；window-runner 对照组 `handle` 163 行；linux-runner 对照组 `descriptor` 106 行）。下文所有 "0 命中" 均在对照组非零的前提下成立。
4. **证据局限**：这是按精确文件/标识符的定向核查，不是全仓审计；未检查的模块保持 UNKNOWN；`git grep` 不能证明"不存在等价语义的其他写法"，凡结论为"未观察到"处以 inspected-path 为限。没有任何测试由本核查执行；CI 结果是既有运行记录的只读查询。

## 3. OR-01…OR-09 逐项证据矩阵

实现列取值：`无`（inspected source 0 证据）、`部分`、`遗留结构`（存在但属 legacy 语义）、`未证明`（平台实证缺失）。契约列引用已确认文本。

| OR | Authority（权威） | Enforcement（执行点） | Evidence Producer | Observable Proof | 契约落点 | 实现状态与证据 |
|---|---|---|---|---|---|---|
| OR-01 资源身份/代际 | AI-PM（签发 resource_id/generation）；Git 能力（worktree_id/lineage）；Runner 只证明本地物化 | AI-PM 注册/代际事务；Runner 供给证明被 AI-PM 接受后才成为初始证据快照 | Runner（供给证明）+ Git 能力（worktree 身份） | 唯一 `(resource_id, resource_generation)` + 供给证明绑定根/父/文件系统身份；过期代际授权被拒 | V0.3 §2/§3/§11(9)；V1.3.1 §3；OR 来源包 §3 OR-01 | **无。** ai-pm 全树 0 命中 `resource_generation`/`resource.registered`/`provisioning_attested`/`generation_advanced`；遗留台账用 row id + kind/run/repository/path（`workspace_reclamation.rs` L16-30，blob `f430ed9e`；迁移 0055 blob `7cebbd0e`） |
| OR-02 四类 epoch 独立 | 各值签发方唯一：owner_generation/cleanup_fencing_token=AI-PM，binding_epoch=SEM，journal_sequence=Runner | 禁止跨域比较（V0.3 §4.1 表）；消费时 fencing 当前性检查（§7 步骤 4；V1.3.1 §A.1 L333/§W） | 消费事务（AI-PM）；Runner claim/receipt 校验 | 过期 claimant 被拒的并发测试；SEM binding 变更不触碰清理 fencing | V0.3 §2/§4.1/§7(4)；V1.3.1 §W | **无。** ai-pm 0 命中 `owner_generation`/`cleanup_fencing_token`/`journal_sequence`；`binding_epoch` 仅存在于 SEM 释放请求 fencing（`sem_execution.rs` L54/L81；`sem_dispatch.rs` L596-612）；遗留 `claim_token`（0054/0055 两张表）不是 OR-02 fencing——但见 EA-1 的记录修正 |
| OR-03 SEM 释放完成证据 | SEM（终端释放事实）+ AI-PM（持久化证据投影） | OR-03 证据投影在 AI-PM 侧落地并先于 ACK 提交；资格门 2（V1.3.1 §4.1 gate 2）只认该投影 | SEM（authenticated 事件）；Runner（bound 时附进程证据） | bound：exact release_id+binding_epoch 事件 + 进程空证明；unbound：`unbound_release_applied`+dispatch_fence_id；202/ACK/NotFound 均不算 | V0.3 §9 OR-03；V1.3.1 §4.1(2)（L63，"MUST NOT satisfy this gate"）；响应材料 §3 | **无。** AI-PM：`run_executor.rs` L80-89 `Ok(_)\|NotFound` 即写 `sem_released_at=now()`（blob `850b28ec`）；`sem_execution.rs` port 只有 submit/get/request_release（L124-145）；outbox 注册的 20 个事件类型无任何 SEM 释放/清理事件（`outbox.rs` L88-389，blob `e00ef3ca`）。SEM：release 端点写 `release_log`+`release_requested`+202（`execution_api.rs` L363-420，blob `07022357`）；`unbound_release_applied`/`release_status` 只在协议 crate 类型与 fixtures（`sdks/rust/.../lib.rs` L277/L281），运行时 0 使用；无 callback/outbox 发送路径。协议草案自标 "Architecture review only; not normative"（L4）；D-05 自标 "DRAFT / CHALLENGE — NOT RATIFIED"（L3）。另见 EA-2：bound 路径在 SEM V1 运行时无载体 |
| OR-04 平台正向进程空证明 | Runner（本地 OS 事实唯一生产者）；SEM 只认证/转发；AI-PM 只消费 | OR-04 证据 schema 与 fail-closed 规则（未实现时无门可过） | Runner Supervisor（Windows Job Object / Linux cgroup） | 正向 zero-active 观察（查询失败≠空）；绑定 boot/Supervisor/containment 身份 | V0.3 §9 OR-04；V1.3.1 §X；OR 来源包 §3 OR-04 | **部分（进程遏制），未接入清理。** Windows：Job Object 成员查询 fail-closed（`WindowsProcessContainment.cs` L178-255，blob `ce255e24`），14 个真实 Job Object 测试；但 KILL_ON_JOB_CLOSE 是唯一设置的 flag（L150），全源码 0 处 breakaway 证据。Linux：`verify_empty` 双观测 `populated`+`cgroup.procs` 一致才判空（`cgroup.rs` L266-277，blob `0799795b`）+ reconcile 反向验证/隔离区（L396-459）；真实内核验收存在但为 WSL2 容器、**无 systemd**（LNX-07 报告 L20-24/L104/L107，blob `46e4b87c`）。两侧均未证明 writer 排斥/句柄非逃逸；与清理授权链无任何连接 |
| OR-05 清理消息族 | AI-PM 唯一在线签发/消费权威；SEM opaque relay；消息名见 V0.3 §3.4/§5.1 | SEM relay 信任规则（§5.2）；直连回退须同语义 | 各消息生产者（envelope+digest） | §11 十个确认点对应的共用 envelope、producer stream、Inbox 规则 | V0.3 §5/§6；V1.3.1 §V | **无。** ai-pm/sem 运行时 0 命中全部清理消息名（candidate_reported/claim_acquired/authorization_consumed/hold_or_revoke 等）；SEM 源码 0 命中 `callback`/`outbox`/`cleanup`（对照组非零） |
| OR-06 ID 签发方与唯一性 | 每类 ID 唯一签发方（V0.3 §4.4 表） | 预留唯一性=AI-PM 同事务（§L.1）；本地 claim=Runner | AI-PM 台账 + Runner journal | 同代际第二预留被拒的并发证明；重放复用 ID、换体即冲突 | V0.3 §4.2/§4.4；V1.3.1 §L.1/§L.3/§O.2/§O.3 | **无（V1 ID 族）。** `reservation_id`/`cleanup_attempt_id`/`cleanup_claim_id` 0 命中。ai-pm 存在的 `authorization_id`（8 文件 19 行）属任务续期/deadline 授权域（`pm_runs.rs` L163-201、`acp06_07.rs`），与清理授权无关——已逐文件甄别 |
| OR-07 事件排序/Inbox/ACK/缺口 | 每个生产者自己的单调序列；AI-PM Inbox 先提交后 ACK | Inbox 唯一约束 + 提交顺序；缺口缓冲/重放/对账 | 事件生产者 + AI-PM Inbox | 重复/乱序/缺口/冲突测试；先提交后 ACK 的可复现演示 | V0.3 §6；V1.3.1 §V 末段（L883-885） | **部分（通用 outbox），非 OR-07。** ai-pm outbox：事务内写、at-least-once、`idempotency_key` 去重（`outbox.rs` L3-10/L49-52），但 `OutboxEvent` 无 producer_sequence/producer_stream_id 字段（L17-25）；worker 无 Handler 直进死信（`outbox_worker.rs` L6-7/L113）。SEM inbox 以 `request_id` 为主键的请求受理台账（`0001_sem_inbox.sql` L5-11），非事件序列。Runner 侧：Windows journal 事件无序列号（`Ports.cs` L313-319）；Linux `ContainmentStore` 是状态快照 |
| OR-08 V1 范围排除 caches/mirrors | AI-PM（候选选择/授权）+ Runner（验证层） | 三层封闭两值白名单（candidate/authorization/Runner validation） | AI-PM 候选记录 + Runner 拒绝记录 | 恶意/陈旧候选记录仍被排除的测试 | V0.3 §9 OR-08；D14-7；V1.3.1 §3 | **遗留结构，白名单未落地。** `workspace_reclamation.rs` `stage_candidates` 仍同时 staging `run_worktree` 与 `repository_mirror`（L48-110；镜像路径 `'git-mirror/' \|\| pr.id`）；生产侧只有 worker 循环调用 staging（`ai-pm-worker/main.rs` L287-296，blob `f51b6aa0`）。缓解事实：物理删除执行已随本地执行路径移除（模块头 L1-6），当前不存在可被镜像候选触达的破坏性执行器 |
| OR-09 遗留台账处置 | 新模型未建；旧台账保持 metadata-only | OR-09 负面规则（row ID≠resource_id 等）+ 未来迁移单独授权 | 旧台账自身 | 旧 ID/claim token 不出现在任何授权路径 | V0.3 §2/§9 OR-09；OR 来源包 §3 OR-09 | **遗留结构，符合 metadata-only。** `run_cleanup.rs` 头注确认本机执行半边下线、仅存记账/查询（L1-18，blob `b3b7815b`）；claim/mark/revalidate 函数无生产调用方（仅测试）；worker 只调 staging。新 V1 资源/预留/证据/Inbox 模型 0 命中（`cleanup_resource`/`cleanup_reservation`/`cleanup_evidence`/`cleanup_event_inbox` 均 0）。EA-1 修正了 FU-4 链条引入的一处事实错误，见 §7 |

## 4. 17 条重点不变量的映射与实现状态

映射列 = 已确认契约中的落点；实现列 = pinned commits 上的证据状态。全部 17 条的映射都存在且指向唯一权威；实现列为无/部分者与 §10 门槛一致，属显式登记的缺口而非隐藏冲突。

| # | 不变量 | 契约映射 | 实现 |
|---|---|---|---|
| 1 | resource identity 与 generation 不混淆 | V0.3 §2 表/§3.1；V1.3.1 §3 | 无（OR-01 行） |
| 2 | 四类 epoch 各自独立 | V0.3 §4.1；V1.3.1 §W | 无（OR-02 行） |
| 3 | `sem_released_at` ≠ release completion | V1.3.1 §4.1 gate 2 L63；V0.3 §9 | **违例仍在生产代码**：`run_executor.rs` L80-89 + `sem_dispatch.rs` L510-516/L638-647（对账报告结论经一手复现属实） |
| 4 | 进程空须平台正向证据 | V1.3.1 §X；OR-04 | 部分（Windows/Linux 进程遏制均 fail-closed；未接清理链） |
| 5 | AI-PM 是签发/撤销/消费权威 | V1.3.1 §1(2)/§2/§A.1；V0.3 §5.1/§7 | 无 |
| 6 | SEM 是中继非权威 | V1.3.1 §1(4)/§2；V0.3 §5.1 SEM 段 | 当前 SEM 运行时无任何清理代码路径——"不铸发权威"现为空真；中继角色本身未实现 |
| 7 | Runner 是本地事实权威 | V1.3.1 §1(3)/§2/§J | 部分：进程遏制成立；文件系统事实侧无实现 |
| 8 | ID 签发方/唯一性/幂等明确 | V0.3 §4.4；OR-06 | 无（V1 ID 族） |
| 9 | 事件排序/Inbox/ACK/缺口 | V0.3 §6；OR-07 | 部分（业务 outbox ≠ OR-07 契约） |
| 10 | V1 排除 caches/mirrors | V0.3 §9 OR-08；D14-7 | 白名单未落地（legacy staging 仍含镜像）；无破坏性执行器可触达 |
| 11 | 旧台账≠新权威 | OR-09；V0.3 §2/§9 | 符合（EA-1 修正记录精度） |
| 12 | Git 保留证据≠`git status` | V1.3.1 §S；V0.3 §1.1 | 无：`apps/ai-pm-runner/src/workspace.rs` 只有 clone/fetch --all/checkout --detach（L72-78，blob `c978a05a`）；stash/reflog/fsck/refs/worktree topology 全部 0 命中 |
| 13 | 父子物理重叠互斥 | V0.3 §4.3；V1.3.1 §T L839 | 无 |
| 14 | 容器清理须子资源独立资格 | V1.3.1 §T L841-843（D13-4 的可测落地） | 无 |
| 15 | Reconciliation 不做破坏操作 | V0.3 §8；V1.3.1 §U L847 | 无（Linux `reconcile` 是进程槽位对账，只删验证为空的 cgroup 目录，不属 V1 资源对账） |
| 16 | 消费验 fencing 当前性 | V1.3.1 §A.1 L333/§W；V0.3 §7(4) | 无 |
| 17 | 平台能力/路径别名/非逃逸不得以设计假设代替实证 | V1.3.1 §X/§Y(8)(9)(10)/§J.5/§K.4 | **两侧均未证明**（详见 §6）。Windows 直接证据：全源码 0 处 `SetAccessControl`/`DirectorySecurity`/`FileSystemAccessRule`/`ReparsePoint`/`FileIdInfo`；宿主是 WPF 桌面程序（`WindowRunner.Desktop.csproj` L3-5 `WinExe`+`UseWPF`），无 `ServiceBase`/身份处理代码——§J.2(2) 要求的"Runner 服务身份边界"与当前宿主模型不符，印证 DEV-REVIEW-023 R-2 的预判。Linux 直接证据：`unlinkat`/`openat2`/`renameat2`/manifest/seccomp/Landlock 全部 0 命中；exec-gate 的描述符卫生只覆盖自身 helper FD（`execution.rs` L171-208） |

## 5. C-1…C-5 落实情况

| 条件 | 落实 | 核查结论 |
|---|---|---|
| C-1 | V0.3 §7 步骤 4 第 2 项中文原文逐字（DEV-REVIEW-026 计数：V0.2 0 处 → V0.3 2 处） | 已落实（文本）。注意其英文"对应表述"与中文的优先级未写明（DEV-REVIEW-026 N-3，仍开放） |
| C-2 | §1.1(2)/§1.2(3)/§5.1/§11(1) 四处披露 `cleanup.hold_or_revoke` | 已落实 |
| C-3 | §3.3 判别标准标注为 OR-01 下已确认 | 已落实。**N-4 仍是 OWNER_DECISION_REQUIRED**（见 §8） |
| C-4 | FU-3…FU-6 更正并入 | 已落实，但 **FU-4 的更正本身引入了一处事实错误**（EA-1，见 §7） |
| C-5 | V0.3 完成 + DEV-REVIEW-026 复核 PASS | 前置条件已满足；该条件不是实施授权 |

## 6. 五层级实现状态总览（设计 / 接口 / 代码 / 测试 / 平台实证）

| 组件 | 设计 | 接口 | 代码 | 测试 | 平台实证 |
|---|---|---|---|---|---|
| AI-PM 清理链 | 已确认（V0.3+V1.3.1+OR 决策） | 无（SemExecutionPort 仅 submit/get/request_release；无任何清理授权接口） | 无（27/30 个 V1 标识符全树 0 命中） | 遗留台账测试 8 个属 legacy 语义，不覆盖 V1 | 不适用 |
| SEM | 协议草案 0.2（自标非规范性）；D-05 未批准 | submit/get/release(202) 存在；callback/事件投递无 | release_log + release_requested 已实现；事件族仅协议 crate 类型+fixtures，运行时 0 使用；无 outbox/callback 发送路径 | 5 个 API 测试（幂等/304/fencing/404/签名），无终端完成证据测试 | 不适用；该 commit CI 1 失败 1 成功（另 Publish 失败、SDKs 成功） |
| Windows Runner | V1.3.1 | 无清理接口 | Job Object 部分（KILL_ON_JOB_CLOSE 唯一 flag；查询 fail-closed；无 breakaway 证据）；discard=词法路径守卫+递归删除+吞异常（`FileSystemWorkspacePreparer.cs` L70-102）；journal=进程事实 JSONL、无序列号 | 14 个真实 Job Object containment 测试（注入失败/不完整列表全部 fail-closed） | 进程遏制部分成立；写排斥/句柄非逃逸/路径别名全部无代码无实证；宿主=WPF 桌面应用（无服务身份）；该 commit **无任何 CI run** |
| Linux Runner | V1.3.1 | 无清理接口 | cgroup 双观测 verify_empty + reconcile 反向验证/隔离区（人工解除）；exec-gate helper FD 卫生；PID/starttime 身份 | 23 个 exec-gate + 42 个 orchestration（模型边界，自带"内核盲区"声明）+ `#[ignore]` 真实内核验收 | 真实内核 cgroup 验收存在，但 WSL2 容器、**无 systemd**、非裸机（LNX-07 §2/§9）；文件系统清理/openat2/描述符非逃逸零实现；该 commit CI 1 条成功（Linux process core） |

## 7. 新发现（均 P3，登记为非阻塞跟进）

### EA-1 — P3：`claim_token` 记录归属：两张遗留台账都带 claim token + 租约（修正 FU-4/C-4 链条与 DEV-REVIEW-026 N-2）

- **事实**（一手核对）：`delivery.workspace_reclamation` 自建表起就有 `claim_token uuid`（迁移 0055 L15，blob `7cebbd0e`；列注释 L63-64 "Fencing token for the current filesystem reclamation Worker claim"；租约语义 L61-62），且 `claim_batch_for` 以 `gen_random_uuid()` + 300 秒租约抢占（`workspace_reclamation.rs` L128-152）。`delivery.task_run_cleanup.claim_token`（迁移 0054，blob `513b809d`）是另一张同构台账。
- **错误传播链**：中期对账报告 §8.5 准确记录了 task_run_cleanup 的事实，但由此推断 workspace_reclamation "只带 claim 字段"；DEV-REVIEW-025 FU-4 据此要求改写 V0.2 §2 行；V0.3 §2 落实后写为"claim/lease token 记录是 `delivery.task_run_cleanup.claim_token`（0054）；`workspace_reclamation` 只带 claim 字段"——后半句与 0055 矛盾。**DEV-REVIEW-026 N-2（本会话出具）方向也错**：V0.3 §9 OR-09 的原文"claim 字段（含 `claim_token`）"本来就与源码一致，N-2 建议的"改成与 §2 一致"反而会把正确的 §9 改错。N-2 由本条取代并撤回。
- **影响**：负面不变量不受影响——两处文本都正确地声明该 token 不是 `cleanup_fencing_token`、不携带清理授权（V0.3 §2 末行 + §9）；OR-09 的 metadata-only 处置与源码一致。这是已确认 blob 内的一处记录精度缺陷。
- **处置建议**：下一次有界修订把 §2 `claim_token` 行改为"两张遗留台账各带自己的 claim token + 租约：`delivery.task_run_cleanup.claim_token`（0054）与 `delivery.workspace_reclamation.claim_token`（0055）；都不是 OR-02 fencing"。§9 无需改动。已确认 blob 本身不动。

### EA-2 — P3：SEM V1 运行时从不分配 `binding_epoch`/`runner_id`；bound 释放完成证据在当前运行时无载体

- **事实**（一手核对）：`identity_ports.rs` L301-305（blob `02368f8f`）自述："V1 的 `execution.runner_id` / `binding_epoch` 尚未写入（派发通道延期 SEM 2.0）……执行↔runner 绑定，在 V1 中不存在"；`runner_api.rs` L718（blob `b3d0ecbc`）恒 `binding_epoch: None`；迁移 0001 L24 "NULL = 未绑定（本批恒 NULL）"。因此当前 release 端点的 fencing 只可能走 unbound-fenced 分支（`execution_api.rs` L365-371）；bound+epoch-match 分支（L373-385）不可达。
- **影响**：OR-03 的 bound 完成谓词（release_id+binding_epoch+进程证据）与 OR-04 的绑定域证据关联，在 SEM 派发/绑定通道落地前没有运行时基础；WS-2 的前置条件应显式包含该通道。OR-03 作为门槛不 therefore 弱化——它本来就没实现；这条只是把"实现它的先后依赖"写明。旧报告有碎片记录（2026-12-08 生态报告"persistent WSS deferred to SEM 2.0"；中期 §8.5 "无 callback 发送路径"），但 WS-0 门槛清单未把这一依赖显式化。
- **处置建议**：登记进 WS-2 任务契约的前置条件；下一次有界修订可在 §10 OR-03 行补一句依赖说明。

### 证据局限备注（不构成 finding）

- ai-pm pinned commit 只有 PA-08 一条 CI run（非全量测试）；window-runner pinned commit 无任何 CI run——两侧的"该提交测试通过"主张均不成立也不被需要（本核查未声称任何测试通过）。
- sem pinned commit 同时存在一次 CI 失败与一次成功（失败原因未在本核查中复现，中期 §8.4 归因为临时密钥文件竞争）；不影响本核查任何结论。

## 8. N-4 与 N-7 的处理情况

### N-4（跨主机重建身份歧义）— **OWNER_DECISION_REQUIRED（维持）**

残余情形未变：同一 attempt 内同一逻辑 Worktree 身份重建到另一主机时，V0.3 §3.3 的跨主机规则（L126，MUST，全新 `resource_id`）与已确认判别标准（L125，同 attempt 再物化=同资源新代际）给出不同身份。本核查未发现第三处契约文本改变这一格局；V1.3.1 D13-5 原文（"a reconstructed Worktree is a new local resource generation"）两种读法均可容纳。**本核查不改写、不裁决**；标记维持 `OWNER_DECISION_REQUIRED`，WS-1 任务契约起草时必须显式呈现两种读法并由 Owner 定夺（我的建议仍是按更严的跨主机规则读，但这只是审查者意见）。

### N-7（"§Y.9" 引用标签勘误）— 已完成全仓扫描

283 个 tracked Markdown 全扫（区分 `Y.9` 正则）：**21 处 / 7 个文件仍带该标签**。构成：V0.3（6 处）与 V0.2（3 处）为已确认 blob，**不动**；DEV-REVIEW-024（1 处，标签源头）与 DEV-REVIEW-025（4 处，含 Owner 条件 C-4 引文）为被引用的精确 blob，**不动**；DEV-REVIEW-026（4 处）是勘误记录本身；DEV-TASK-056 状态日志（2 处：L113 引述旧标签、L114 已含更正）；响应材料 §10（1 处，Owner 处置记录引文）。结论：该标签全部存在于"不可改或属历史记录"的位置，正确读法（V1.3.1 §Y 第 8 项 = R-15，第 9 项 = R-16）已在 DEV-REVIEW-026 §6 登记；下一次有界修订修订契约文本时统一改为"§Y 第 8 项（R-15）"，审查记录与决策记录保持原样。

## 9. 缺口汇总及其影响

| 缺口 | 影响 | 已登记于 |
|---|---|---|
| V1 契约实现率≈0（AI-PM/SEM/Runner 四侧） | 验收标准 1 是映射完整性标准，不因实现缺失而失败；但任何"可实施"表述都不成立 | V0.3 §10；中期 §9；本核查 §3/§4 |
| `sem_released_at` 语义违例仍在生产代码 | 在 OR-03 投影落地前，资格门 2 若被实现即弱门——WS-1 的硬前置 | V0.3 §10 OR-03 行；本核查一手复现 |
| SEM 无 callback/事件投递路径；bound 路径无运行时载体（EA-2） | WS-2 前置条件清单需补 SEM 派发/绑定通道 | 本核查新登记 |
| Windows 宿主模型（WPF 桌面、无服务身份）与 §J.2(2) 边界要求不符 | R-2 的具体化：WS-3 前须做平台能力规格 + 宿主架构决策（服务身份/每资源 DACL） | DEV-REVIEW-023 R-2；本核查补充直接代码证据 |
| Linux 平台实证为 WSL2 容器、无 systemd | 真实内核 cgroup 证据成立但不等价于 systemd 委托/裸机签署；R-2 Linux 侧仍开放 | LNX-07 报告自述；V0.3 §10 R-2 行 |
| V0.3 §2 `claim_token` 行事实错误（EA-1） | 已确认 blob 内的记录精度缺陷；负面不变量不受影响 | 本核查新登记 |
| `workspace_reclamation` staging 仍含 `repository_mirror` | 白名单未在候选层落地；缓解：无破坏性执行器可触达 | 中期 §8.1(2)；OR-08 行 |
| N-4 跨主机身份歧义 | WS-1 契约起草的必答题 | DEV-REVIEW-026 N-4；本核查 §8 维持 |

## 10. 尚未满足的验收条件与建议结论

**验收标准 1 的字面核验结果：**

1. "每项不变量映射到唯一权威、执行点、证据生产者、可观察证明"——**成立**。17 条重点不变量 + OR-01…OR-09 全部在 V0.3 §2–§9 与 V1.3.1 §2/§S–§AA 中有唯一归属映射（§3/§4 矩阵），无双重权威、无权威空缺。
2. "未解决冲突保持显式"——**成立**。V0.3 §10 十项门槛逐字保留；DEV-REVIEW-025/026 的 FU/N 项全部登记在案；本核查新增 EA-1/EA-2 后，冲突与未知仍全部显式，无被映射文字掩盖的冲突。

**尚未满足/不属于标准 1 范围的事项（防止误读）：**

- 标准 1 是契约映射标准，**不是实现验收**：OR-03 投影、R-1 Git 能力、R-2 平台实证、协议序列化、独立安全评审仍未解决，全部留在 §10；DEV-TASK-057…063 仍 Proposed / Not Authorized。
- EA-1 是已确认 blob 内的记录精度缺陷，待下一次有界修订；在修订前引用 §2 `claim_token` 行时应按本核查 §7 的事实读。
- N-4 需要 Owner 决策，未决。

**建议结论：PASS_WITH_FOLLOW_UP（咨询性质）。** 验收标准 1 具备提交 Owner 验收的条件：映射完整、冲突显式、证据链可追溯到精确 blob/commit/行号。建议 Owner 验收时一并登记 EA-1、EA-2 为非阻塞跟进（并入下一次有界修订与 WS-2 前置条件），并确认 N-4 的 OWNER_DECISION_REQUIRED 状态随验收转入 WS-1 起草输入。本核查不等于验收完成；Task 状态保持 In Review，勾选标准 1 是 Owner 的动作。

## 11. 后续需要 Owner 决策的事项

1. **DEV-TASK-056 验收标准 1**：按本核查结论决定是否勾选（本核查不代勾）。
2. **N-4 跨主机身份语义**：跨主机规则（新 resource_id）vs 判别标准（同代际）的残余情形裁决；随 WS-1 契约起草必须落定。
3. **EA-1 处理方式**：并入下一次有界修订（建议），或以其他方式登记。
4. **WS-1 / WS-2 / WS-5 实施授权**与 **R-2 非破坏性平台探针授权**：各自独立决定。若授权 WS-2，建议把 EA-2 的 SEM 派发/绑定通道列为显式前置。
5. **OR 来源包 OR-06 行字面回改与否**（DEV-REVIEW-026 N-6 遗留，仍开放）。

## 12. 交付问题回答（按派发要求第八节）

1. **实际检查的仓库/分支/commit**：dev-ai-om main @ `f13e2af`（含治理、认知、决策、计划、报告、审查共 25 份文档的精确 blob）；ai-pm `master@515e2d1c`；sem `main@73e64369`；window-runner `main@1203a074`；linux-runner `main@59380b34`（均为默认分支，`git ls-remote` 与中期对账一致）。sem/linux-runner 的 pinned commit 通过独立裸仓库只读获取，未触碰本地工作克隆。
2. **已有完整证据链的 OR 条款**：**契约映射层面全部九条**（权威/执行点/生产者/证明四元组 + 验收场景可追溯）。**实现证据层面没有任何一条完整**；最接近的是 OR-09（遗留结构 + 无生产删除路径的一手证实）与 OR-04（两侧进程遏制原语 + fail-closed 测试 + 真实内核验收，但未接清理链且 Linux 非 systemd 环境）。
3. **只有设计定义、无代码/平台证据的条款**：OR-01、OR-02、OR-05、OR-06、OR-07（全部 0 命中）；OR-03（运行时只有 request 处置，完成投影不存在）。
4. **权威/执行点/证据生产者缺失**：契约层面无缺失。实现层面全部执行点缺失（无预留事务、无原子消费、无 Inbox、无 Runner 清理执行器）；证据生产者侧只有 OR-04 的进程遏制部分成立。
5. **N-4 是否仍需 Owner 决策**：是（§8）。
6. **标准 1 是否具备提交 Owner 验收的条件**：具备（§10），结论 PASS_WITH_FOLLOW_UP。
7. **建议的下一步任务及前置**：(a) DEV-TASK-056 Owner 验收（前置：本核查 + Owner 对 EA-1/EA-2/N-4 的登记确认）；(b) PR #55 门槛重估（与 WS-0 无依赖，可并行）；(c) WS-1 契约起草（前置：验收 + N-4 裁决 + EA-1 修订安排）；(d) WS-2（前置：验收 + OR-03 投影设计 + EA-2 的 SEM 通道依赖显式化）；(e) R-2 探针授权（独立；Windows 侧须先回答宿主身份模型问题）；(f) SEM 协议闭合/M2（受 (d) 牵引）。

## 13. 证据来源索引

**dev-ai-om @ `f13e2af`（blob 前 12 位）**：AGENTS.md `457020dcc278`；cognition/README `86fbde684e81`；loading-policy `c8b611cc7172`；kb `04999a1201cf`；project-cognition `89091ff1a8b0`；product-cognition `d8adf2e383a1`；feature-development-workflow `00c3b5c0584f`；EXECUTION-BOUNDARY `fdd0420cabf6`；DEV-TASK-056 `5c0b08c104cb`；DEV-DECISION-PACKAGE-007 `541b5274dc0e`；DEV-DECISION-PACKAGE-006 `438c6f0a5753`；DEV-REVIEW-026 `b15e082b2db6`；V0.3 `e16dd37631ed`；V0.2 `b35570940689`；V1.3.1 `f96b8b4fb41f`；证据基线 `5352734af71a`；分配矩阵 `82b20a66bc28`；OR 来源包 `3534266af701`；中期对账报告 `c8cf544ca380`；WS-0 证据登记报告 `3f5e04f50857`；DEV-REVIEW-023 `288fc2f04e60`；DEV-REVIEW-024 `42bd0356927a`；DEV-REVIEW-025 `c89a6c831f8c`；tasks/README `229888f3a603`；STATUS-BOARD `c2c1a7375a88`；响应材料（本核查时点）`c8aba9c1d93f`。

**ai-pm @ `515e2d1c`**：`sem_execution.rs` `fd2da676d62d`（L7-12 权威边界注、L49-60 快照、L76-96 释放类型、L124-145 port）；`run_executor.rs` `850b28ec055d`（L80-89）；`run_dispatch/sem_dispatch.rs` `3d3205134f55`（L299-319 状态分类、L510-516、L561-647 补偿轮）；`migrations/0060_sem_dispatch.sql` `f9aa9d58da14`（L15-27）；`workspace_reclamation.rs` `f430ed9e2969`；`migrations/0055_workspace_reclamation_ledger.sql` `7cebbd0ec7c1`；`migrations/0054_…claim_fencing.sql` `513b809d7624`；`run_cleanup.rs` `b3b7815bbb79`；`outbox.rs` `e00ef3caebfc`；`outbox_worker.rs` `7578ec703144`；`apps/ai-pm-runner/src/workspace.rs` `c978a05a91da`；`apps/ai-pm-worker/src/main.rs` `f51b6aa0f433`（L198-206、L287-296）；`tests/workspace_reclamation.rs` `5bf58e33fc1a`；`Ports.cs` 引用见下。

**sem @ `73e64369`**：`crates/sem-infrastructure/src/execution_api.rs` `070223570869`（L62 签名、L299-420 释放处理）；`migrations/0001_sem_inbox.sql` `c753cedafbb0`；`crates/sem-application/src/identity_ports.rs` `02368f8fe2d6`（L294-306）；`crates/sem-infrastructure/src/identity/runner_api.rs` `b3d0ecbc7212`（L718）；`tests/execution_api.rs` `0c6c01ec6eb7`；`docs/protocol/PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md` `f7b96d5dd4ac`（L3-4 状态）；`docs/architecture/server-execution-management/d05-…addendum.md` `2fcbce882d4f`（L3-8 状态）；`sdks/rust/crates/idevance-sem-protocol/src/lib.rs`（L33-34、L277、L281）。

**window-runner @ `1203a074`**：`WindowsProcessContainment.cs` `ce255e243bba`；`FileSystemWorkspacePreparer.cs` `93d77ed10013`；`FileExecutionJournal.cs` `2dd8d9bb366c`；`FileExecutionStateStore.cs` `b8cf326f4dd7`；`src-csharp/WindowRunner.Core/Ports.cs` `2acb220563e6`（L309-328）；`WindowRunner.Desktop.csproj`（L3-5）；`WindowsJobObjectMembershipTests.cs` `2904d3c52809`；`ContainmentHandleP1RegressionTests.cs` `759d430889f5`。

**linux-runner @ `59380b34`**：`src/cgroup.rs` `0799795beeb4`；`src/execution.rs` `b6c4185a9059`；`src/supervisor.rs` `de48b4ccd71e`；`tests/exec_gate_behavior.rs` `7fcff7e8e285`；`tests/execution_orchestration.rs` `359e40cf7829`；`docs/architecture/LNX-07-REAL-CGROUP-ACCEPTANCE-REPORT.md` `46e4b87c5e32`。

**CI（GitHub API 只读查询，2026-12-13）**：ai-pm 1 run（PA-08 success）；sem 4 runs（CI failure/success、Publish failure、SDKs success）；window-runner 0 runs；linux-runner 1 run（Linux process core success）。

**核查方法限制**：定向核查而非全仓审计；`git grep` 零命中以"inspected path 内无该字面量"为限；未执行任何测试/探针/主机操作；CI 数据是既有运行记录，不是本核查产生的新证据。

## 14. Non-authorization

本核查是只读证据整理与咨询结论。不授权实现、迁移、测试、平台探针、主机操作、物理清理、协议冻结、合并、发布或部署；不修改 V0.3 已确认 blob、Owner 决策、DEV-TASK-056 状态或其验收标准勾选；DEV-TASK-057…063 保持 Proposed / Not Authorized。
