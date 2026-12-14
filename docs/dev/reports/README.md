# Reports

保存项目现状、阶段进度、风险和管理质量报告。每份报告必须注明观察时间、仓库分支/提交基线、信息来源和覆盖限制；明确区分已验证事实、推断、建议和未知项。旧报告作为历史快照保留，不静默覆盖。


## Reports

- [ai-pm-frontend TEAM-COLLAB 移植只读准备报告（2026-12-13）](ai-pm-frontend-team-collab-port-preparation-2026-12-13.md) — 后端依赖检查：ai-pm PR #55 **OPEN 未合并**（HEAD `3b773457`）；字段级契约映射、17 文件 TEAM-COLLAB 差异清单、风险与测试映射；现拆为 A 全量迁移差异核对（不依赖 PR #55 合并）和 B TEAM-COLLAB 契约适配（依赖实际 merge SHA），并明确权限语义与联合验收门槛；非实现授权。

- [ai-frontend → ai-pm-frontend 全量迁移盘点（2026-12-13）](ai-frontend-to-ai-pm-frontend-full-tree-inventory-2026-12-13.md) — 精确 Git Tree/Blob 比较：源树 1,230 文件、1,190 blob 相同、40 个同路径差异、源路径缺失 0、目标独有 40；含全部差异路径清单与不覆盖/保留规则。

- [DEV-TASK-058 — SEM V1 运行时能力核查报告（WS-2 有界准备，2026-12-13）](DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md) — sem `main@73e64369` 只读取证：已实现能力（提交/快照/双分支释放受理/release_log/请求 Inbox/签名）与未实现能力（8 态 release_status、unbound_release_applied、事件投递/排序/ACK、process_exited）逐项区分；`dispatch_fence_id` 运行时 0 命中；EA-2（SEM V1 不分配 `binding_epoch`/`runner_id`）使 bound 分支不可达；含 bound/unbound 谓词与消息生命周期对照表。历史提交：[WS-2 OR-03 设计 V0.1](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.1.md)；Owner 五项处置记录于历史 V0.2；2026-12-14 协调方预审后形成当前 [V0.3](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.3.md)（Proposed），澄清 dispatch-fence 线性化/迟到派发排除与 SEM execution / producer Inbox 双层序列；仍待独立复核与 Owner 精确 blob 确认。

- [DEV-TASK-061 — WS-5 R-1 Git 保留证据调查报告（有界准备，2026-12-13）](DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md) — ai-pm `master@3414acda`（较 `515e2d1c` 仅 ADR 文档提交）只读取证：Git adapter 仅服务准备路径（fetch+detach），V1.3.1 §S 七维度保留盘点 12 项词扫描全部 0 命中（对照词非零）；含覆盖矩阵、逐项差距、不可访问/未知/变化中内容的 fail-closed 映射与 Task Contract 草案；Owner 已接受调查结论并授权规格阶段，见 [Git 保留能力规格 V0.2](../plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.2.md)（Proposed；按 V1.3.1 §S 原始七项映射，补齐 J.2–J.3 mutation-exclusion/freeze、容器/子 Worktree 边界，并保留 N-4 未决；待独立复核与 Owner 精确 blob 确认；V0.1 保留历史）。

- [Idevance/ai-pm 分支与 PR 治理清理报告（2026-12-12）](ai-pm-branch-pr-cleanup-2026-12-12.md) — 远端分支 50→35（删除 15 个内容级验证吸收的合并/暂存分支，含 `fix/dev-task-055-rustfmt`）；16 个开放 PR 全保留及阻塞原因；19 个非 PR 分支保留清单（未合并审查/设计证据勿误删）；#33/#34 迁移号 0063 冲突待 Owner 裁决；无 force push/历史重写，完整镜像备份 fsck PASS。§9 记录归档后同日核验：PR #55 rustfmt fast-forward 已生效（`28dd6c97`）、CI Tiered + PA-07 全绿、Frontend CI `disabled_manually`。

- [ai-pm CI 现状审计（分级测试任务 · 第一阶段，2026-12-11）](ai-pm-ci-tiered-testing-audit.md) — master @ `1e85c77d` 上的 workflow 触发/命令/耗时实测、crate 依赖闭包、前后端测试耦合、共享状态与 q10/e2e 约束、必须保留完整回归的类别；发现 frontend-ci 近 50 次 0 成功（runner 离线）与 doctest 单测性价比问题。分级设计见 [ai-pm-ci-tiered-testing.md](../architecture/ai-pm-ci-tiered-testing.md)，实施于 ai-pm PR #58 Draft。

- [DEV-TASK-046/047/049 — Team Authority Remediation Execution Report (2026-12-10)](DEV-TASK-046-047-049-team-authority-remediation-2026-12-10.md) — 执行会话交付报告快照：046 频道修复（`e8cf431b`）/ 047 回归矩阵（`2b2af6dd`）/ 049 Owner 权限修复（`dde41297`），交付时 PR #55 head 为 `dde41297`（其后已被 050 修复提交推进，报告按日期快照保留）。048 未激活；独立评审与 Owner 验收为独立门。

- [AIPM-PR55 — DEV-TASK-050 fixture 缺陷修复与本地验证报告（61196442，2026-12-10）](AIPM-PR55-fixture-status-fix-verification-61196442-2026-12-10.md) — 修复 ac9bb36a 上 CI shard 1/4 失败根因（`seed_read_product` `status='active'` 违反 0044 `ck_product_status`），并在播种解锁后暴露并修复同文件第二处缺陷（零副作用断言跨全 principal 计数，与同测试已授权读及 PA-05-09 打开即标已读语义矛盾）。仅 `team_authority_matrix.rs` +8/-3；本地 Windows + Linux 容器矩阵 9/9、pm-api 586/589（3 已知环境败）、rustfmt/clippy 全绿；同日 GitHub CI 对新 HEAD：PA-07/PA-08 全 SUCCESS（含此前失败的 shard 1/4），Frontend 仍 QUEUED 非阻塞。报告不构成合并授权。

- [AIPM-PR55 — Idevance/ai-pm PR #55 本地测试替代验证报告（2026-12-10）](AIPM-PR55-local-ci-substitute-verification-ac9bb36a-2026-12-10.md) — ac9bb36a 双环境（Windows 主机 + Docker Linux 容器）本地 CI 替代验证：workspace 全量 2081/2085 + pm-application 422/423 + PA-07 三方全绿；1 个确定性代码缺陷（team_authority_matrix fixture `status='active'` 违反 0044 `ck_product_status`）+ 4 个环境失败（e2e_flow×3 ssh-key 自跳过不对称、force_push git 身份，均受控证实）；另记录 windows-mirror-lock 空匹配假绿与 frontend prism 存量违规。本地结果不代表 GitHub CI 通过。

- [DEV-TASK-027 TaskRun / Delivery / Issue-Risk Authorization Audit (2026-12-09)](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-ISSUERISK-AUTHORIZATION-AUDIT-2026-12-09.md) — TaskRun/RunRepository/Commit ownership constraints, delivery read guards and Issue/Risk/Blocker ID-transition Project-membership authorization gap.

- [DEV-TASK-027 Issue / Risk / Blocker / Task Revision / Goal Schema Audit (2026-12-09)](../../capabilities/audits/DEV-TASK-027-ISSUE-RISK-BLOCKER-TASK-REVISION-GOAL-SCHEMA-AUDIT-2026-12-09.md) — bounded migration/Rust trace for delivery issue-risk-blocker, Task Revision ownership/immutability, Work Item relation tenant integrity and Project Goal authority.

- [Idevance Domain Object Inventory and Cross-Repository Sharing Analysis (2026-12-08)](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-INVENTORY-2026-12-08.md) — first-pass inventory across AI-PM, SEM and Artifact, with a companion sharing recommendation and explicit evidence limits.
- [DEV-TASK-027 Requirement Owner and Milestone Consumer Audit (2026-12-09)](../../capabilities/audits/DEV-TASK-027-REQUIREMENT-MILESTONE-CONSUMER-AUDIT-2026-12-09.md) — pinned-baseline ownership distinction and Milestone REST/command/MCP/frontend consumer trace.
- [DEV-TASK-027 Task Producer and Transport Contract Matrix (2026-12-09)](../../capabilities/audits/DEV-TASK-027-TASK-PRODUCER-AND-TRANSPORT-CONTRACT-MATRIX-2026-12-09.md) — all Task writers/producers and bounded REST/MCP/internal DTO/SDK contract comparison.
- [DEV-TASK-027 Outbox Producer Payload vs Wire Contract Matrix (2026-12-09)](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-PAYLOAD-MATRIX-2026-12-09.md) — all 16 producer payloads compared with wire declarations and consumer-required fields; records the additional `pc.decision.submitted` mismatch.
- [DEV-TASK-027 Outbox Producer / Wire Contract Refresh (2026-12-14)](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-WIRE-CONTRACT-REFRESH-2026-12-14.md) — revalidates all 16 wire events at AI-PM `44bd2be6`, including payload mismatches, handler registration, schema validation and version gates.
- [DEV-TASK-027 Work Item Status Projection Audit (2026-12-14)](../../capabilities/audits/DEV-TASK-027-WORK-ITEM-STATUS-PROJECTION-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace: Requirement/ADR transition projections missing; Task/Issue/Risk/Blocker wired; tests inspected but not executed.
- [DEV-TASK-027 RepoImport / Analysis Lifecycle Audit (2026-12-14)](../../capabilities/audits/DEV-TASK-027-REPOIMPORT-ANALYSIS-LIFECYCLE-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace: cancellation/approval/archive races, initialization-operation release gaps, Analysis Report hard-gate error handling and lifecycle gaps; tests inspected but not executed.
- [DEV-TASK-027 Document Processing Lifecycle / Worker / KB Handoff Audit (2026-12-14)](../../capabilities/audits/DEV-TASK-027-DOCUMENT-PROCESSING-LIFECYCLE-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source-level trace: DocProc Job/outbox split commits, in-flight cancellation/event inconsistency, stale lease fencing gap, and KB draft provenance/checksum gate; §46 independent review pending; no tests executed.
- [DEV-TASK-027 TEAM-COLLAB Migration 0063–0066 Delta Revalidation (2026-12-14)](../../capabilities/audits/DEV-TASK-027-TEAM-COLLAB-MIGRATION-DELTA-REVALIDATION-2026-12-14.md) — AI-PM `44bd2be6` migration-to-Rust/test-source reconciliation for owning-Team constraints, approver-grant removal, fixture anchors and fixture-function lockdown; no tests or live DB queried.
- [DEV-TASK-027 TaskPlan Current-Baseline Revalidation (2026-12-14)](../../capabilities/audits/DEV-TASK-027-TASKPLAN-CURRENT-BASELINE-REVALIDATION-2026-12-14.md) — AI-PM `44bd2be6` source revalidation of frozen-baseline bypass, partial dependency materialization, split approval transaction and 12-table PK/FK migration gap; independently reviewed in [DEV-REVIEW-015 §44 result](../reviews/DEV-REVIEW-015-dev-task-027-taskplan-current-baseline-independent-review-result-2026-12-14.md): four findings PASS; test-coverage check PARTIAL (FLOW-09 exercises full-key subset, not the missing-prerequisite counterexample). Census: 0 PK / 0 FK / 10 UNIQUE constraints + 2 partial unique indexes / 31 CHECK / 4 triggers. Runtime and live-catalog verification remain NOT VERIFIED.
- [DEV-TASK-027 TaskPlan Materialization / Work Item Projection Audit (2026-12-14)](../../capabilities/audits/DEV-TASK-027-TASKPLAN-WORK-ITEM-MATERIALIZATION-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace: Plan materialization directly inserts Tasks and snapshots them, but omits the ordinary Task creation path's per-Task `task.create` audit, `core.work_item` registration and `created` Activity Timeline entry; independently reviewed in [DEV-REVIEW-015 §45 result](../reviews/DEV-REVIEW-015-dev-task-027-taskplan-work-item-materialization-independent-review-result-2026-12-14.md): TP-WI-01 confirmed with bounded impact calibration (registry row self-heals by design at the first `apply_task_transition`; `created` activity and per-Task `task.create` audit permanently missing with no backfill path); no tests executed.
- [DEV-TASK-027 Task Assignment / Executor Authorization Audit (2026-12-14)](../../capabilities/audits/DEV-TASK-027-TASK-ASSIGNMENT-EXECUTOR-AUTHORIZATION-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace: REST create/update accept assignee IDs without target eligibility checks; TaskReady bypasses the qualified Role resolver for preassigned principals; Run claimability checks only `kind='dev_agent'`. Candidate TA-01 awaits independent §47 review; full Runner/SEM identity binding and runtime consequences remain NOT VERIFIED.
- [DEV-TASK-027 Core Delivery Schema Integrity and Guard Trace (2026-12-09)](../../capabilities/audits/DEV-TASK-027-CORE-DELIVERY-SCHEMA-INTEGRITY-2026-12-09.md) — PK/FK/CHECK/trigger and application-guard trace for the core Requirement/Milestone/Task/Work Item tables.
- [DEV-TASK-027 KB / PC / ProjC Schema Integrity and Authority Trace (2026-12-09)](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-AUTHORITY-TRACE-2026-12-09.md) — current KB/PC/ProjC constraints, triggers, write paths, content authority and ownership-scope gaps; corrects stale ProjC zero-PK/FK findings.
- [DEV-TASK-027 Active Migration Inventory (2026-12-09)](../../capabilities/audits/DEV-TASK-027-ACTIVE-MIGRATION-INVENTORY-2026-12-09.md) — fetch-verified 62 active migration files at the pinned baseline: squash baseline 0001 + incremental 0002–0062; identifies the migration-ledger §0.2 gap.
- [DEV-TASK-027 Design / ADR / TaskPlan Schema Integrity and Authority Audit (2026-12-09)](../../capabilities/audits/DEV-TASK-027-DESIGN-PLAN-SCHEMA-AUTHORITY-AUDIT-2026-12-09.md) — 12 Design/Plan tables lack DB PK/FK; records application guards, TaskPlan baseline-gate bypass candidate and split-transaction risk.
- [DEV-TASK-027 Team / Product / Project Ownership and Authorization Boundary Audit (2026-12-09)](../../capabilities/audits/DEV-TASK-027-TEAM-PRODUCT-PROJECT-AUTHORIZATION-AUDIT-2026-12-09.md) — confirms accepted DR-PA-04 mismatch: legacy Project human roles and project_member visibility remain active; OPEN-6 is unresolved.
- [DEV-TASK-027 Repository Import / Discovery Domain Integrity and Lifecycle Audit (2026-12-09)](../../capabilities/audits/DEV-TASK-027-REPO-IMPORT-DISCOVERY-LIFECYCLE-AUDIT-2026-12-09.md) — verifies proposal-only import boundary, partial repo failure and F3; records in-flight cancellation race candidate.

- [M0 Capability Evidence Matrix — 2026-12-08](M0-capability-evidence-matrix-2026-12-08.md) — initial claim-to-source/test/CI matrix across AI-PM domains and seven implementation repositories; records remaining traceability and runtime unknowns.

- [DEV-TASK-006 — MCP Tool / REST API Parity Matrix (2026-12-08)](DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md) — all 26 AI-PM MCP tools mapped against current REST routes; records partial/no API counterparts, cpk_ permission coverage questions, human-only exclusions and Runner command transport target gaps.

- [M0 Closeout Assessment — 2026-12-08](M0-closeout-assessment-2026-12-08.md) — evidence-based M0 exit assessment, discovery/integration boundary analysis for DEV-TASK-001–006, Owner-approved discovery/integration completion distinction, remaining evidence gaps and M0 decision gates.

- [M0 Baseline Refresh — 2026-12-08](M0-baseline-refresh-2026-12-08.md) — current seven-repository source anchors, open PR inventory, exact-head CI/review observations, M0 exit gaps and gated next steps.

- [Ecosystem Evidence Inventory and Baseline Refresh (2026-12-08)](ecosystem-evidence-inventory-2026-12-08.md) — pre-dev-ai-om chronology, PA-07/Artifact/SEM code-disposition history, legacy Runner and embedded MCP migration boundaries, SEM R3 review status, Artifact public-release gates, LMMS 1.9.0 publication qualification and exact-head CI refresh.

- [AI-PM Current State Baseline（2026-12-06）](current-state.md) — DEV-GOAL-001 初始仓库与管理状态基线；历史快照，覆盖范围和未验证项见正文。

- [MERGE-FIX-DEV-TASK-016 — PR #42 合并冲突处理报告（2026-12-07）](MERGE-FIX-DEV-TASK-016-pr42-conflict-resolution-2026-12-07.md) — master(PR#43) 复现测试与 PR#42 修复语义同文件冲突的裁决记录；唯一冲突文件 sem_dispatch.rs 取已审查侧，F-02 四谓词/受理绑定/retry 语义与 6/6+33/33 测试核验。

- [DEV-TASK-016 — SEM Submit / Run Claim 竞态修复报告](DEV-TASK-016-sem-submit-claim-race-fix-2026-12-07.md) — 生产 Claim fencing、受理绑定与确定性 PostgreSQL 回归测试。

- [DEV-GOAL-001 当前状态与差距调查（初步报告，2026-12-06）](DEV-GOAL-001-current-state-discovery-2026-12-06.md) — GitHub PR/CI、架构与跨仓集成的首轮证据；明确保留未验证项。

- [五个关联项目集成现状与依赖图（2026-12-07）](linked-projects-integration-landscape-2026-12-07.md) — SEM、Runner、Artifact、LMMS、MCP 的仓库状态、依赖和初步阻断点。

- [DEV-TASK-002 — SEM 集成现状与协议审查（2026-12-07）](DEV-TASK-002-sem-integration-discovery-2026-12-07.md) — SEM Identity/Data Channel、PR #28 R2、R3 独立复审和 AI-PM 交接风险。
- [DEV-TASK-003 — Windows / Linux Runner 集成现状（2026-12-07）](DEV-TASK-003-runner-integration-discovery-2026-12-07.md) — 双端默认分支、身份分支、Supervisor、cgroup 和 Data Channel 缺口。

- [DEV-TASK-007 — SEM submit / Run claim 竞态复核（2026-12-07）](DEV-TASK-007-sem-submit-claim-race-2026-12-07.md) — 历史机制复核，后由 DEV-TASK-016 修复并合并。\n- [DEV-TASK-027 — SEM Reservation Cancellation and Run Event Coverage Audit（2026-12-09）](../../capabilities/audits/DEV-TASK-027-SEM-RESERVATION-CANCELLATION-AND-EVENT-COVERAGE-AUDIT-2026-12-09.md) — 确认旧 claim 竞态已修复；记录 reserved-but-unconfirmed SEM Run 无法取消/补偿及 SEM 状态事件缺失。
