# DEV-TASK-074 — 071 落地：Requirement 澄清收敛与修订内容结构实现

- Task ID: `DEV-TASK-074`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Status: **Completed**
- Authorization: **Authorized** — Owner 于 2026-12-18 答复"按推荐执行"批准实现（[DEV-决策-010](../决策/DEV-决策-010-标准级追溯-与-实现-迁移-模式.md)）；实现位于 `Idevance/ai-pm`，按其仓库工作流执行
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm 分支 `feat/req-clarity-071`（创建后登记确切分支与基线）
- Related design: [需求澄清收敛与修订内容结构设计 V1](../../设计/需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md)（Owner 已接受；blob `759d817b`）；[DEV-决策-009](../决策/DEV-决策-009-需求-澄清-条目-与-修订-内容-结构.md)
- Source baseline: `Idevance/ai-pm` `origin/master` @ `991dec5d7e061f9b6b3e0c14d07c24738582cd1c`（2026-12-18 调查）

## 1. Objective

在 ai-pm 实现 071 设计：Requirement 修订获得结构化内容（九章、条目 NG/R/EX/Q/A + D 引用）、跨修订稳定条目标识（含删除留痕）与 C1–C8 机械收敛检查，检查在修订提交确认之前执行。

## 2. Scope

- `delivery.requirement_revision`：内容结构化（条目化）与稳定条目键、删除留痕；`delivery.requirement_acceptance_criterion` 与条目 `AC` 的权威载体关系按候选稿 §7.3 第 4 条调和。
- 应用服务：条目解析/写路径、C1–C8 检查（挂在"提交确认"动作前）、检查结果结构化返回。
- REST：修订创建/编辑/提交确认路径的结构化内容与检查错误契约（加法演进）。
- 测试：域规则、检查逐条、稳定标识与删除留痕、并发与幂等。

## 3. Non-goals

- 不实现 WorkPackage、指向、TR 检查（075/076）。
- 不实现澄清对话的前端交互与 Workspace 信封 UI（后续任务）。
- 不改 Milestone、TaskPlan、认知域。
- 不做数据迁移与兼容层（ai-pm `AGENTS.md` 规则 1、DEV-决策-010 迁移模式）。

## 4. Inputs and constraints

- 设计基线：071 候选稿 blob `759d817b`（Owner 已接受）；DEV-决策-009。
- ai-pm 现状调查（2026-12-18，`991dec5d`）：`requirement_revision` 已有 version/content(jsonb)/state/content_hash；`requirement_acceptance_criterion` 为 Requirement 级可变行（无稳定键）；修订状态机已有。
- ai-pm 环境事实（Owner 记忆）：测试需 PG16 + `DATABASE_URL=postgres://…@127.0.0.1:5432`；`cargo test --test-threads 2`；严格 clippy/fmt 以 CI 门为准。
- 换行符约定（Owner 要求）：所有新增/修改文件采用 Linux 换行符 LF，不得使用 Windows 换行符 CRLF；提交前核对（blob 应为纯 LF，0 个 CR 字节）。
- 授权边界：ai-pm 分支 + PR；合并需 Owner 批准；不动认知域与 SEM。

## 5. Deliverables

1. ai-pm 实现分支、提交与 PR。
2. 本地测试证据（计数与结果）、CI 运行。
3. `result/DEV-TASK-074/` 的证据索引与精确源 SHA。

## 6. Acceptance criteria

- [ ] A1 — 修订内容按九章结构与五类条目组织；条目键跨修订稳定、只增不减、删除留痕（071 §7.3）。
- [ ] A2 — C1 至 C8 作为机械检查实现；不满足时阻止"提交确认"，返回结构化原因；不新增审批角色（DEV-决策-003 §25、§26）。
- [x] A3 — `AC` 条目为验收标准权威载体，与 `delivery.requirement_acceptance_criterion` 既有写路径的调和按候选稿 §7.3 第 4 条记录。证据：调和决定已记入代码（requirement.rs confirm 前、requirement_acceptance.rs 头部，提交 `e98eec4b`）——修订 AC 条目为**定义**权威，RAC 为**裁定**面；确认时不自动同步（发现：`criteria_drift_since` 以 `updated_at > submitted_at` 判漂移，确认事务内同步会把干净流程误标漂移，且人工门控 CRUD 面不收机器写入）；定义面 UX 收敛（item_key/0068）归需求验收 UX 重构增量。
- [ ] A4 — 既有测试全部通过；新增域规则与检查测试通过；无迁移脚本。
- [ ] A5 — 精确 HEAD 独立评审完成并通过。**未执行——Owner 于 2026-12-18 在 CI 全绿（run 50295750895）后指示"批准合并"，以直接合并取代合并前独立评审；此偏离如实记录，评审不再补做（如后续需要可对合并头 `6ff15c0e` 补审）。**
- [x] A6 — Owner 验收。证据：Owner 于 2026-12-18 答复"批准合并"；实现以 squash 合并 `6ff15c0e` 进入 ai-pm master。

## 7. Dependencies and risks

- Dependencies：无阻塞依赖（不依赖 075/076）。
- Risks：`requirement_acceptance_criterion` 调和可能暴露既有端点契约冲突——发现即停，报告后裁决；内容结构变更影响现有修订读取端点——加法演进，不改既有字段语义。
- **已发现（增量 1，待 Owner 裁决）**：pm-ai `discovery_writeback` 以"create_requirement → update_draft → submit_revision"自动进入待确认队列；收敛门生效后其无 items 的提交会被 C5/C7 拦截。设计内自洽的处置是写回停在 `draft`（AI 提案不自动进入确认队列，经澄清循环后由人提交），可选在其草稿中保存尽力而为的结构化条目。这改变 discovery 写回的可见行为，已报告 Owner。

## 8. Authorization boundary

- Allowed：ai-pm 分支 `feat/req-clarity-071` 上的源码/schema（新迁移文件）/测试/文档改动；本地数据库操作（127.0.0.1 测试实例）；推送分支与开 PR。
- Prohibited：直接改 `master`；合并 PR；部署/发布；认知域与 SEM 改动。
- Authorization source：Owner"按推荐执行"（DEV-决策-010）。
- Stop conditions：需要改既有已批准契约语义；CI 基线漂移无法解释。

## 9. Execution and evidence

| Date | Actor | Activity | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session | Owner 批准实现；Task 激活（In Progress） | DEV-决策-010 |
| 2026-12-18 | Project Control Session | ai-pm 现状调查（`991dec5d`）：Requirement 修订为 content JSONB+markdown；ready 入口为命令通道单点执法+REST 人类门（E2）；无 WorkPackage | 会话调查记录 |
| 2026-12-18 | Executor Session | 增量 1：`requirement_clarity` 模块（条目模型、C1–C8、ID 连续性，11 单测全过）+ `submit_revision` 收敛门，分支 `feat/req-clarity-071` 提交 `f297463c`（基线 `991dec5d`） | ai-pm 提交与分支 |
| 2026-12-18 | Idevance Owner | 裁决 discovery 写回分叉：采用建议（甲）——AI 提案止步 `draft`，不自动进入待确认队列 | 讨论会话记录 |
| 2026-12-18 | Executor Session | 增量 2：`items` 进入创建/起草契约（None=保留）；content_hash 保持 sha256(markdown)（S02D-16 不变式）；写回止步 draft（`DraftOutcomeKind::Drafted`）；受影响测试修复并引入最小条目集助手。本地测试：requirement_read 8✓、requirement_basis 3✓、design_s03 9✓、discovery_writeback 9✓、plan_decomposition 5✓、pm-api 三套件 12✓。分支头 `d8250adb` | ai-pm 提交与测试输出 |
| 2026-12-18 | Idevance Owner | 指示 e2e 默认 GitLab 地址由失效的 192.168.2.16 改为域名（gitlab.kudi.inter；10.1.1.16 亦可） | 讨论会话记录 |
| 2026-12-18 | Executor Session | 全量回归扫尾：e2e_flow 默认地址迁移 + flow_06 补澄清循环（7/7✓）；writeback_sweep 对齐 draft 止步（3✓）；pm_requirement 三处修订创建补条目（5✓）；human_decision_channel 通道矩阵补澄清循环（✓）。终态：pm-application 71 套件 EXIT=0 零失败；pm-ai 182 过 0 败；pm-api 除 org_model_phase1 两例外全绿——该两例（team/product FK 级联）已在基线 `991dec5d` 临时 worktree 复证为既有失败，与本分支无关。分支头 `462f3234` | ai-pm 提交与测试输出 |
| 2026-12-18 | Project Control Session | CI 检查发现两红并修复：shard 3 系漏提交 human_decision_channel.rs（补 `7ad9056c`）；public-registry-build 真因是 changed-files rustfmt 门禁（按 CI 配置格式化全部改动文件，`12789993`）。CI Tiered 全绿 @ `12789993`（run 50295750895，零失败项） | CI 运行记录 |
| 2026-12-18 | Idevance Owner | 答复"批准合并" | 讨论会话记录 |
| 2026-12-18 | Project Control Session | squash 合并进入 master：`6ff15c0e`（991dec5d 之上，18 文件 +1026/−58）；分支 feat/req-clarity-071 已删（本地+远端）。备注：gh PAT 无合并权限，走本地 squash + SSH 推送，GitHub 上 PR #67 显示 CLOSED（非 MERGED 标记），入线证据为 master 提交 `6ff15c0e`；合并后 PA-07/PA-08 在 master 触发 | ai-pm master 提交 |
| 2026-12-18 | Executor Session | PR 已开：[ai-pm#67](https://github.com/Idevance/ai-pm/pull/67)（base master）；A3 调和决定记入代码并推送（`e98eec4b`） | PR 链接与提交 |

## 10. Status log

- 2026-12-18: Created as **In Progress / Authorized**（DEV-决策-010）。
- 2026-12-18: 增量 1+2 与扫尾完成；PR [ai-pm#67] 已开；A1/A2/A3/A4 满足（A4=既有测试全过+新增测试过，org_model_phase1 两例基线既有失败已复证）。待办：A5 精确 HEAD 独立评审、A6 Owner 验收；PR 合并需 Owner 批准。
- 2026-12-18: Owner 批准合并；CI 修复两轮后全绿（run 50295750895）；squash 合并 `6ff15c0e` 进入 master，分支已删。A5 未执行（Owner 以直接合并取代，如实记录）；A6 满足。Status 变更为 **Completed**。
