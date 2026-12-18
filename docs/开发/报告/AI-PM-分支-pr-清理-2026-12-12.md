# AI-PM GitHub 仓库清理报告（分支与 PR 治理）

- 日期：2026-12-12
- 仓库：`Idevance/ai-pm`（默认分支 `master`）
- 执行方式：仅远端分支删除与本地清理；**无 force push、无历史重写、未删任何 PR**
- 备份：`C:\projects\ai-pm-slim-20261212\backups\ai-pm-before-slim.git`（镜像克隆，`git fsck --full` PASS，HEAD `d0182563`，122 refs，29,858 对象，pack 66.46 MiB）

## 1. 数量对比

| 指标 | 清理前 | 清理后 |
|---|---:|---:|
| 远端分支（含 master） | 50 | 35 |
| 远端 tag | 0 | 0 |
| 开放 PR | 16 | 16 |
| 已合并 PR | 29 | 29 |
| 已关闭 PR | 11 | 11 |
| master HEAD | `d01825638e0f21520191ca31239a2a37263ba281` | 未变 |

## 2. 删除的 15 个分支及原因

全部满足"内容已合并/吸收 + 不再被引用"，删除前逐一做了内容级验证：

| 分支 | 关联 PR | 内容验证方式 |
|---|---|---|
| architecture/adr-ide-001-repo-boundaries | #51 MERGED | squash 合并；分支 tip 与 mergeCommit diff=0 |
| ci/tiered-testing | #58 MERGED | master 祖先 |
| result/archive-legacy-dev-governance | #46 MERGED | master 祖先 |
| result/conversation-work-intelligence-workspace-lifecycle | #41 MERGED | squash；tip 与 mergeCommit diff=0 |
| result/开发-ai-om-authority-pointers | #45 MERGED | master 祖先 |
| result/external-agent-orchestration-boundary | #28 MERGED | patch-id 吸收（cherry 无未匹配补丁） |
| result/knowledge-processing-boundary-v1 | #30 MERGED | 分支改动文件在 master 终态 diff=0 |
| result/markdown-content-contract-v1 | #31 MERGED | 分支改动文件在 master 终态 diff=0 |
| result/remove-stale-art01-errata-links | #47 MERGED | patch-id 吸收 |
| feat/dev-task-024-025-sdk-consolidation | #53 MERGED | squash；tip 与 mergeCommit diff=0 |
| feat/sem-artifact-integration-preview | #18 MERGED | master 祖先 |
| fix/dev-task-016-sem-submit-claim-fence | #42 MERGED | master 祖先 |
| fix/dev-task-055-rustfmt | （无 PR，DEV-TASK-055 暂存分支） | tip `28dd6c97` 与 PR #55 分支头完全一致；rustfmt fast-forward 已实际生效（refs/pull/55/head=28dd6c97）。经用户确认删除 |
| fix/team-collab-security-boundary-closure | #57 MERGED | squash 进 #55 分支（`19610092`）；分支 tip 与 squash 提交 diff=0 |
| integrate/pr-38-sem-submit-claim-race-2026-12-07 | #43 MERGED | master 祖先 |

删除操作：单条 `git push --delete`（15 个显式 ref），执行前 diff 校验远端自查快照以来无任何变化。删除后 `git ls-remote --heads` 复核 = 35。

本地清理：`C:\projects\ai-pm` fetch --prune（15 个 remote-tracking 引用）；删除本地分支 `feat/dev-task-024-025-sdk-consolidation`(b71209a0)、`fix/team-collab-security-boundary-closure`(55bc7478)、`ci/tiered-testing`(42ffefd0)；移除干净 worktree `C:\projects\ai-pm-ci-tiering`；本地 `feat/team-wide-collaboration-greenfield` fast-forward 至远端头 `28dd6c97`。

## 3. 关闭的 PR 清单及替代关系

无。16 个开放 PR 全部存在未合并独有提交（ahead≥1），无"已合并未关闭"遗留状态，未做任何关闭。

## 4. 保留 PR 清单及阻塞原因（16 个开放 PR）

| PR | 标题摘要 | 状态 | 保留原因/阻塞 |
|---|---|---|---|
| #21 | AI Project Development Organization roadmap | Draft | 未合并文档（2 提交）；与 #22 均改 plan.md，注意合并顺序 |
| #22 | PDO current-state audit | Draft | 未合并文档（7 提交） |
| #23 | PDO-01/02/03 架构文档 | Draft | 未合并文档（21 提交） |
| #24 | PDO-03B Product-scoped Planner read scope | Draft | 未合并功能（17 提交）；**是 #25 的 base branch，禁止删除** |
| #25 | PDO-03C Conversation secret gate | Draft | 未合并功能（37 提交），stacked on #24 |
| #26 | Runner 测试面清理 | Draft | 未合并功能（2 提交）；与 #55 均改 pa08 workflow |
| #27 | AUTH-01 提案主体归因 | Draft | 未合并功能（1 提交）；与 #48 均改 documents.rs |
| #29 | External agent orchestration consolidation | Draft | 未合并文档（23 提交）；吸收了 #35 的 interaction-context-contract 主题 |
| #32 | PC Markdown 模板就绪度审计 | Draft | 未合并审计（1 提交）；DEV-TASK-053 相关，勿合并（登记在案） |
| #33 | PC Markdown templates v1（16 提交，模板文件资产+格式标准） | Draft | 未合并有效实现；**与 #34 迁移号 0063 冲突**，技术路线竞争，Owner 裁决 |
| #34 | PC 模板最小实现（2 提交，字典接入+结构校验） | Draft | 未合并有效实现（今日更新）；与 PR #32 审计结论方向吻合；**与 #33 迁移号 0063 冲突** |
| #36 | Product Function domain object (DM-01) | Draft | 未合并架构文档（5 提交） |
| #48 | MCP trusted-human + tool permissions | Draft | 未合并安全修复（39 提交）；存在独立复审结论 CHANGES REQUIRED（review/pr48 分支保留） |
| #52 | Approve ADR-IDE-001 | 非 Draft | 架构决策批准记录，待 Owner 合并授权 |
| #55 | TEAM-COLLAB Greenfield | 非 Draft | 未合并大功能（65 提交）；DEV-TASK-038/046/047/049/055 均挂靠，In Review/In Progress |
| #59 | ADR-IDE-002 前端仓抽取决策 | 非 Draft | 架构决策记录（ahead 1 / behind 0 可干净合并）；DEV-TASK-053 相关，勿合并（登记在案） |

## 5. 保留分支清单（35 个 = master + 34）

**开发分支（16，开放 PR head/base）**：result/adr-ide-002-frontend-repository、result/ai-project-development-organization-plan、result/approve-adr-ide-001-sdk-workspace-tasks、result/审计-pdo-current-state、result/external-agent-orchestration-consolidation、result/pc-template-readiness-audit-v1、result/pdo-01-planner-task-agent-boundary、result/product-function-domain-object-2026-12-06、feat/auth-01-proposal-creator-identity、feat/pc-markdown-templates-v1、feat/pc-md-templates-v1、feat/pdo-03b-product-planner-read-scope（#25 base）、feat/pdo-03c-conversation-secret-gate、feat/runner-test-cleanup-v1、feat/team-wide-collaboration-greenfield、fix/mcp-trusted-human-and-tool-permissions

**未合并有效工作（5）**：fix/idevance-sdk-dependencies（PR #49 已关闭但内容未合并，crates.io 发布待 Owner 恢复/授权）、fix/idevance-artifact-sdk-dependency（PR #50 同批次）、deps/ai-pm-54-registry-contracts（DEV-TASK-029 Blocked，DEV-TASK-029 文档引用 @c77c4cad）、result/harness-task-dispatch-contract（DEV-TASK-008/017 In Review 引用）、feat/frontend-repo-confirm-dialog（12-03 前端功能，未被 ai-frontend 抽取仓确认吸收）

**未合并审查/设计/发现证据（13）**：review/pr48-mcp-trusted-human-independent-review（PR #48 开放，CHANGES REQUIRED 结论在此）、review/dev-task-017-f02-independent-review（DEV-TASK-017 引用，MERGE-FIX 报告确认"仍在预期分支"）、review/dev-task-018-pr42-final-merge-review（PR #42 终审 APPROVED_WITH_FOLLOW_UP，仅存在于此）、result/开发-task-011-review（PR #40 复审记录）、result/ev-task-009-dispatch（EV-TASK-009 派发+Phase A 设计记录，race fix 前身）、discovery/dev-task-015-harness-loop-readiness（**DEV-TASK-015 在任务登记册无记录，此分支为唯一执行痕迹**，DEV-TASK-039 未决事项相关）、design/dev-task-019-sem-reservation-liveness（3 份 SEM 设计文档）、discovery/dev-task-020-sem-idempotency（SEM 幂等发现报告）、planning/dev-task-019-020-sem-followups、result/work-item-domain-design-proposal（15 提交架构提案）、test/sem-submit-claim-race-2026-12-07（DEV-TASK-007 In Progress 引用）、result/ai-pm-self-managed-development-2026-12-06（**含 PR #39 未合并独立复审记录 74 行**）、master

## 6. master HEAD 与 CI 状态

- HEAD：`d01825638e0f21520191ca31239a2a37263ba281`（PR #58 合并提交，清理前后未变）
- CI：PA-08 Registry Portability = **SUCCESS**（2026-12-12）；Frontend CI = **FAILURE**（2026-12-12，存量问题，与本次清理无关；随后 Owner 已手动禁用该 workflow，见 §9）

## 7. 未解决事项与建议

1. **PR #33 vs #34 迁移号 0063 冲突**：二者都建 `0063_pc_*.sql`，不能原样先后合并；需 Owner 裁决技术路线（#34 与 #32 审计"最小范围补齐"结论方向一致且更新）。
2. **DEV-TASK-055 文档仍引用已删除的 fix/dev-task-055-rustfmt**：fast-forward 已生效（PR #55 头=28dd6c97），建议在 dev-ai-om 更新该任务文档/状态板的分支引用（本清理执行时未获 dev-ai-om 写授权，未改动；同日随后完成刷新，见 §9）。
3. **DEV-TASK-015/009 任务记录缺失**：discovery/dev-task-015 分支是唯一执行痕迹，保留待 DEV-TASK-039 未决事项裁决。
4. **PR #48 复审结论 CHANGES REQUIRED 未处理**：结论在 review/pr48-... 分支，处理后方可推进。
5. **未合并历史文档分支（13 个）**：建议后续由 Owner 决定是否以归档 PR 形式并入 master（参照 PR #46 先例），进一步降低长期分支数量；本次未执行（超出授权范围）。
6. **PR #21/#22 均改 plan.md、#27/#48 均改 documents.rs、#26/#55 均改 pa08 workflow**：合并时注意顺序与冲突。
7. master CI 的 Frontend CI failure 为存量问题，Owner 已按 DEV-TASK-055 计划禁用该 workflow（§9）。
8. GitHub 页面仓库体积可能因不可达对象/PR refs 短期不下降；本次未做历史重写，属于预期。备份镜像保留于 `C:\projects\ai-pm-slim-20261212\backups\`，确认无误前请勿删除。

## 8. 证据文件索引

证据文件（ls-remote 快照、preflight/postdelete/final 校验、备份 show-ref、56 PR 全量元数据 JSON、分支判定脚本 branch-audit.sh）保留在本地工作区 `C:\projects\ai-pm-slim-20261212\notes\`（非仓库路径，未入库）；关键结论已摘录于本报告 §1/§2。

## 9. 归档后更新（2026-12-12 同日）

本报告归档至 dev-ai-om `result/开发/报告/` 时，以下后续事实已核验：

- rustfmt 校正已 fast-forward 至 PR #55（新 HEAD `28dd6c97`），本地克隆同步至同头。
- 新头 CI：**CI Tiered 与 PA-07 Blast Radius Regression 均 SUCCESS**（2026-12-12T05:30，@`28dd6c97`）。
- Frontend CI workflow 状态 = `disabled_manually`（Owner 已禁用）。
- dev-ai-om `result/开发/任务/DEV-TASK-055-...` 与 `result/开发/任务/状态-BOARD.md` 中对已删除暂存分支 `fix/dev-task-055-rustfmt` 的引用已同日刷新（2026-12-12 提交）。
