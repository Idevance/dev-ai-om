# Reports

保存项目现状、阶段进度、风险和管理质量报告。每份报告必须注明观察时间、仓库分支/提交基线、信息来源和覆盖限制；明确区分已验证事实、推断、建议和未知项。旧报告作为历史快照保留，不静默覆盖。


## Reports

- [DEV-TASK-028 — Project Cognition Bootstrap Read Model and Intake Recovery](../tasks/DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) — Active by Owner confirmation (2026-12-08); phased execution and separate migration approval gate.
- [DEV-TASK-028 — Current Source Re-audit and Implementation Plan](DEV-TASK-028-current-source-reaudit-and-implementation-plan-2026-12-08.md) — exact AI-PM master baseline 3354921c; Command Center additive-block plan; pre-acceptance intake failure analysis and existing audit-log reuse proposal; no source/migration/test changes.

- [DEV-TASK-027 — REVIEW-01 Independent Design Review](DEV-TASK-027-REVIEW-01-independent-design-review-2026-12-08.md) — reviewed Design-01 / Validation-01 against AI-PM master; identified and incorporated S01 seven-state, InitItem semantics, commit-adoption and intake retry corrections; no unresolved P0/P1 design contradiction.

- [DEV-TASK-027 — Project Cognition / Knowledge Bootstrap Design-01 and Validation-01](../../designs/PROJECT-COGNITION-KNOWLEDGE-BOOTSTRAP-DESIGN-01.md) — target bootstrap contract and E2E acceptance matrix drafts; D-01–D-06 confirmed, overall design approval remains open.

- [DEV-TASK-027 — 现存 Project 的 PC / ProjC / KB 只读盘点（2026-12-08）](DEV-TASK-027-existing-project-inventory-2026-12-08.md) — 运行库（uiux-r1-0 栈 aipm，migration 59）只读盘点：唯一 Project R10AUD 为 PC skeleton_only / 无仓库 / ProjC no_repository / KB no_source / Legacy none；无孤儿、跨租户或重复数据异常；仅建议不执行。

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

- [DEV-TASK-007 — SEM submit / Run claim 竞态复核（2026-12-07）](DEV-TASK-007-sem-submit-claim-race-2026-12-07.md) — master 源码级竞态机制确认；确定性复现仍待授权。
