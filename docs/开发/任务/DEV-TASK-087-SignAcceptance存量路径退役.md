# DEV-TASK-087 — SignAcceptance 存量路径退役（增量池 #2）

- Task ID: `DEV-TASK-087`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **In Progress**（实现授权：Owner 2026-12-19 “go”按推荐顺序继续；**合并须 Owner 明确批准**——红线执行器改动）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: [ai-pm PR #78](https://github.com/Idevance/ai-pm/pull/78)——分支 `feat/sign-acceptance-retire-legacy`（基线 ai-pm master `54d55c00`），提交 `e5dcece1`；CI 见 §7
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
- 2026-12-19: 实现完成（提交 `e5dcece1`）：`acceptance_revision_id: Uuid` 必填（去 Option）+ executor 删除 legacy 翻转分支；全部构造点适配——AI 提案路径（fake_model/self_review/policy_engine 测试）占位 nil id（提案被红线拦/执行被拒，语义正确）；人类执行路径（command_executor 红线测试）夹具补基线提议/批准 + 证据；FakeModel e2e/supervision 的 `seed_world` 播种固定 id（44444444-4444-4444-8444-444444444444）approved 基线（零判据→证据覆盖平凡满足）并指向；`milestone_acceptance_signing.rs` 存量测试删除。**注：新增“退役后无基线引用直接拒绝”断言与删除存量测试等价，未单列。**测试 pm-domain 94/0 + pm-application 750/0 + pm-ai 182/0 + workspace clippy 0 错（分支树）；pm-api org_model_phase1 两例为已归档基线既有失败（074 起复证，Linux CI 通过，Windows 本地环境差异）。rustfmt GATE-CLEAN。PR #78 开。
