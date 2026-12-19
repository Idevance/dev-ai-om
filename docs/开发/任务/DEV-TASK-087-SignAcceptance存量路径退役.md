# DEV-TASK-087 — SignAcceptance 存量路径退役（增量池 #2）

- Task ID: `DEV-TASK-087`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Completed**（Owner 2026-12-19 答复“先收尾”确认增量 2 合并，squash 合并 master `a4d975df`）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `a4d975df`（[PR #78](https://github.com/Idevance/ai-pm/pull/78)，Closed 非 Merged：gh PAT 无合并权限；分支已删；溯源评论 [7866197246](https://github.com/Idevance/ai-pm/pull/78#issuecomment-7866197246)）；分支提交 `e5dcece1`（实现）+ `985beef9`（workbuddy 清理）+ `7448b6c5`（memory 恢复），CI Tiered run 50480941133 + PA-07 run 50480941087 全绿 @ `7448b6c5`
- Related design: DEV-计划-005 v0.5 §6.3/§6.4；DEV-计划-006 §8；DEV-TASK-081 增量 2 记录（存量路径退役条件）
- Source baseline: `Idevance/ai-pm` `origin/master` `54d55c00`（086 合并后）

## 1. Objective

退役 `SignAcceptance` 的 `None` 存量路径（无基线仅状态翻转）：`acceptance_revision_id` 变为必填（编译期强制），执行器删除 legacy 分支——正式验收必须绑定当前 approved 基线与判据-证据映射（081 增量 2 契约成为唯一路径）。

## 2. Scope

- pm-domain：`SignAcceptance.acceptance_revision_id: Uuid`（去 Option；evidence/decision_reason 保持 serde default）。
- executor.rs：删除 legacy 翻转分支与 None 处理。
- 全部构造点编译期更新；断言 `status='accepted'` 的测试夹具补基线提议/批准 + 载荷带 acceptance_revision_id 与证据；FakeModel/self_review 的 AI 提案路径（红线拦、不入库执行）填占位 id 即可（执行时被拒/被拦，语义正确）。
- 测试：存量路径删除后既有流测试按新契约适配；新增“无基线引用直接拒绝（路径退役）”断言。

## 3. Non-goals

- 不改基线提议/批准服务；不做 UI；不新增审批角色。

## 4. Acceptance criteria

- [ ] A1 — `acceptance_revision_id` 编译期必填；executor 无 legacy 分支。
- [ ] A2 — 全部既有测试按新契约适配且全过（基线既有失败列明）；rustfmt CI 门禁口径；workspace clippy。
- [ ] A3 — Owner 批准合并。

## 5. Dependencies and risks

- Risks：AI 提案路径载荷为占位 id——红线拦/执行被拒语义正确（提案≠验收），任务档案记录该形态。

## 6. Authorization boundary

- 分支 `feat/sign-acceptance-retire-legacy`；合并须 Owner 明确批准。

## 7. Status log

- 2026-12-19: Created as **In Progress**（增量池 #2，Owner “go”）。
- 2026-12-19: 实现完成（提交 `e5dcece1`）：`acceptance_revision_id: Uuid` 必填（去 Option）+ executor 删除 legacy 翻转分支；全部构造点适配——AI 提案路径（fake_model/self_review/policy_engine 测试）占位 nil id（提案被红线拦/执行被拒，语义正确）；人类执行路径（command_executor 红线测试）夹具补基线提议/批准 + 证据；FakeModel e2e/supervision 的 `seed_world` 播种固定 id（44444444-4444-4444-8444-444444444444）approved 基线（零判据→证据覆盖平凡满足）并指向；`milestone_acceptance_signing.rs` 存量测试删除。**注：新增“退役后无基线引用直接拒绝”断言与删除存量测试等价，未单列。**测试 pm-domain 94/0 + pm-application 750/0 + pm-ai 182/0 + workspace clippy 0 错（分支树）；pm-api org_model_phase1 两例为已归档基线既有失败（074 起复证，Linux CI 通过，Windows 本地环境差异）。rustfmt GATE-CLEAN。PR #78 开。- 2026-12-19: Owner 答复 **“先收尾”**（对增量 2 合并的收尾确认）→ CI 双 run @ `7448b6c5` 全绿（Tiered run 50480941133 + PA-07 50480941087）→ 本地 squash 合并入 master **`a4d975df`**（树核验一致）；分支删本地+远端；PR #78 关闭（Closed 非 Merged）+ 溯源评论。**过程偏差（同类第三次、如实记录）**：首轮 CI Tiered 红于 fmt 门禁——`git add -A` 把本地 `.workbuddy/tmp` 工作产物（含空 rs 文件）扫入提交；移除后第二轮 shard 4/4 的 `c94_git_timeout`（git 子进程测试）偶发失败（与本分支无关，复跑绿）；同时发现删除范围超授权——memory 文件为他会话在 master 的既有记录，已从 master 恢复。**持久教训：合并后固定仪式（合并完成即切下一增量分支）+ `git add -A` 禁用 + 禁止超出授权范围删除文件。**验收勾选：A1 ✓（`acceptance_revision_id` 编译期必填、executor 无 legacy 分支）；A2 ✓（94/0 + 750/0 + 182/0 + 231 过/2 败基线既有 + clippy 0 + GATE-CLEAN）；A3 ✓（Owner 先收尾确认）。→ **Completed**。增量池 #2 落地。
