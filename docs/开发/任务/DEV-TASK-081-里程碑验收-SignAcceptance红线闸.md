# DEV-TASK-081 — 里程碑验收 REST/UX 与 SignAcceptance 红线闸接线

- Task ID: `DEV-TASK-081`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Completed**（三分增量全部合并；Owner 2026-12-19 答复“批准”收官 master `ccd0fba8`）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: 增量 1 已合并——ai-pm master squash `882e28c7`（[PR #73](https://github.com/Idevance/ai-pm/pull/73)，Closed 非 Merged；溯源评论 [7861627789](https://github.com/Idevance/ai-pm/pull/73#issuecomment-7861627789)）；增量 2 已合并——master squash `8f1201f6`（[PR #74](https://github.com/Idevance/ai-pm/pull/74)，Closed 非 Merged；溯源评论 [7863691886](https://github.com/Idevance/ai-pm/pull/74#issuecomment-7863691886)）；分支提交 `7c531edd`（实现）+ `ce47b894`（fmt）+ `967c7661`（pm-domain 测试构造点修复），CI Tiered run 50462593660 + PA-07 50462593595 全绿 @ `967c7661`；增量 3 后续 PR 登记
- Related design: [DEV-计划-005 v0.5](../../开发/计划/DEV-计划-005-工作包-应用-服务-契约-v0.5.md) §6.3（受保护操作单事务契约）、§6.4（Owner 确认规则，DEV-决策-003 §27）；[DEV-计划-006 v0.2](../../开发/计划/DEV-计划-006-工作包-证据-结果-物理-模型-v0.2.md) §8（验收证据类型化信封、可引用 WP 评估）；表基线 0071（里程碑验收四表 + 聚合指针）
- Source baseline: `Idevance/ai-pm` `origin/master` `85b77149`（080 合并后）

## 1. Objective

按 DEV-计划-005 §6.3/§6.4 与 DEV-计划-006 §8 落地里程碑验收：基线提议/批准、正式验收（SignAcceptance 扩展为单事务写入不可变验收记录 + 证据快照 + 指针）、reopen/reaccept。表已建（0071），现有 `sign_acceptance` 命令只翻状态。

## 2. Scope（分增量）

- **增量 1：验收基线提议与批准**——`work_package_milestone_acceptance.rs`：提议基线修订（判据 + content_hash，draft）→ 人类批准（baseline_status draft→approved + `current_acceptance_revision_id` 指针同事务 + 审计）；REST 路由（§26 项目可见性 + 人类门）。
- **增量 2：正式验收**——SignAcceptance 扩展（§6.3 单事务：approval 幂等键 → 不可变 `milestone_acceptance` 记录 + 证据快照（类型化信封，可引用已通过 WP 评估的评估 ID + 快照哈希）+ milestone status='accepted' + 指针 + 审计同一事务）；执行器事务借用改造（§6.3 第 3 条）。
- **增量 3：reopen/reaccept + REST 全量 + e2e**——reopen 强制理由、reaccept 新验收号；全部路由 + 端到端测试。

## 3. Non-goals

- 不做 UI 前端；不引入第二审批角色（§6.4：一次人类确认足够）；不改 Task `acceptance_criterion_verdict`（留在交付评审域，DEV-计划-006 §8）；Milestone 上游指向（072 U-2）不在范围。

## 4. Acceptance criteria

- [ ] A1 — 基线提议/批准：draft→approved 人类门；指针与批准同事务；不可变。
- [ ] A2 — 正式验收单事务（§6.3 第 3 条）：approval 决定 + 不可变验收记录 + 证据 + 聚合状态/修订 + 审计同事务；approval_id 幂等重放返回原结果；payload 不符拒绝。
- [ ] A3 — 验收前置：当前基线必须 approved；必需判据证据齐备（§8 类型化信封）。
- [ ] A4 — reopen（强制理由）不抹除历史验收；reaccept 新验收号。
- [ ] A5 — 既有测试全过（基线既有失败列明）；rustfmt CI 门禁口径。
- [ ] A6 — Owner 批准合并。

## 5. Dependencies and risks

- Dependencies：0071 表族；命令通道红线架构（executor.rs `sign_acceptance`）。
- Risks：执行器事务借用改造触碰红线闸——增量 2 单独提交并全量回归；`decide_approval` 通用路径不得被旁路复用（DEV-计划-003 §135 警示）。

## 6. Authorization boundary

- 分支 `feat/milestone-acceptance-081`；实现授权 = Owner 按推荐顺序继续；**合并须 Owner 明确批准**。

## 7. Status log

- 2026-12-19: Created as **In Progress**。080 合并后按推荐顺序第 2 项。现状调查：`sign_acceptance` 命令已存在（executor.rs，行锁+revision guard+状态翻转+审计，无补偿）；0071 四表 + 聚合指针无服务；DEV-计划-005 §6.3/§6.4 为命令契约权威。
- 2026-12-19: 增量 1 完成并经 Owner 知情批准合并（Owner 在“增量 1/3、增量 2/3 未实现”的明确说明下答复“合并”）：基线提议（人类门、修订号自增、判据冻结、content_hash 锚定、空/重/越界拒绝）+ 批准（哈希乐观核验 Conflict、指针同事务、幂等）+ 列表 + REST 三路由；现有 sign_acceptance 命令未改动。pm-application 747/0（新集成：提议/哈希不符/批准+指针/幂等/迁移/空判据）；rustfmt GATE-CLEAN；跨 crate 编译过。部分交付如实记录：A1 ✓；A2–A4（单事务验收、reopen/reaccept）待增量 2/3。
- 2026-12-19: **增量 2 完成并经过程偏差与纠正（如实记录）**：实现 = 迁移 0074（证据补 criterion_key 判据映射列、验收记录补 command_payload_hash 幂等绑定列）+ `ProjectCommand::SignAcceptance` 载荷扩展（serde 默认兼容：acceptance_revision_id / evidence 类型化信封含判据键 / decision_reason）+ `sign_acceptance` 单事务重写（幂等查询**先于** revision 校验，载荷一致返回原结果、不符拒绝；基线必须 approved 且为当前指针；必需判据证据全覆盖；验收记录 RETURNING id + 证据 + 状态翻转 + 审计同事务；`None` 存量路径保持仅翻转，既有流程行为不变）。跨 crate 构造点（pm-ai fake_model/self_review、policy_engine/command_executor 测试）补默认字段——存量路径 None，行为不变。测试：新文件 `milestone_acceptance_signing.rs` 2 例（全流程+幂等+载荷不符+证据缺口+新基线再验收；存量路径不变）；pm-application 749/0；pm-ai 182/0；pm-api 231 过/2 败基线。**过程偏差**：本地停在 master 上提交并误推送 `ce47b894` 到 origin/master（绕过 CI 与合并批准）——立即 force-push 恢复 master 至 `85b77149`，提交移入分支 `feat/milestone-acceptance-081-inc2` 走 PR #74 + CI。教训：分支删除后必须显式切回非 master 工作分支再提交。A2/A3 候选满足，待 CI + Owner 批准合并后勾选。
- 2026-12-19: Owner 答复 **“批准”** → CI 双 run 首轮全绿（Tiered run `50462593660` + PA-07 `50462593595` @ `967c7661`，零红轮）→ 本地 squash 合并入 master **`8f1201f6`**（squash 树与 CI 绿 head 逐字节一致后推送）；分支删本地+远端；PR #74 关闭（Closed 非 Merged）+ 溯源评论。验收勾选：A2 ✓（单事务验收：幂等重放先于 revision 校验、载荷哈希绑定、验收记录+证据+状态翻转+审计同事务——集成测试全覆盖）；A3 ✓（基线 approved+当前指针、必需判据证据全覆盖，0074 判据映射列承载）。→ 仅剩 A4/A6 相关的增量 3（reopen/reaccept + REST 全量 + e2e）。
- 2026-12-19: **增量 3 完成，Owner 答复“批准”收官**：`reopen_milestone`（理由强制；仅 accepted 可重开；revision 乐观核验；状态回 planned revision+1；审计 after 含 reopen 理由 + 此前验收标识（id/行为人/时间）+ 当前基线指针；历史验收不抹除、指针保留）+ `list_acceptances` 读模型（记录联基线修订号 + 证据行判据键信封）+ REST 三路由（reopen / acceptances 列表）。**实现设计决策：重开后同基线再签收被拒并引导到新基线**——0071 `uq_ma_milestone_revision` 幂等语义 + 载荷哈希绑定（重开后 expected_revision 已变）共同决定；reaccept 需先批准新基线修订（每条验收配对独立基线修订 = §6.4 “每条验收新验收号”实现形态）；reopen 不清指针（approved 基线仍是重开后的当前基线）。测试 `milestone_acceptance_reopen.rs`：生命周期全流程（签收→reopen 缺理由拒→revision 冲突拒→重开+审计断言→历史保留→同基线再签收被拒→reaccept 新验收号→循环 reopen 合法且历史不抹除）。pm-application 750/0（分支树）。**过程偏差同类第二次（如实记录）**：增量 3 提交再次落在本地 master（合并后未切新分支）——救回分支 `feat/milestone-acceptance-081-inc3` 并对齐本地 master；教训升级为合并后固定仪式（合并完成即切下一增量分支，新工作禁止发生在 master 工作树），已入记忆。**CI Tiered run `50465289756` 首轮全绿零红轮 @ `21c2ae18`** → 本地 squash 合并入 master **`ccd0fba8`**（树核验一致）→ 分支删 → PR #75 关闭（Closed 非 Merged）+ 溯源评论。验收勾选：A4 ✓（reopen 强制理由、审计标识此前验收、历史不抹除；reaccept 新验收号——同基线重签按 0071 唯一约束+载荷哈希绑定引导到新基线，属设计内形态）；A6 ✓（Owner 明确批准合并）。→ **Completed**。
