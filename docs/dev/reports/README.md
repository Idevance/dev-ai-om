# Reports

保存项目现状、阶段进度、风险和管理质量报告。每份报告必须注明观察时间、仓库分支/提交基线、信息来源和覆盖限制；明确区分已验证事实、推断、建议和未知项。旧报告作为历史快照保留，不静默覆盖。


## Reports

- [AI-PM Current State Baseline（2026-12-06）](current-state.md) — DEV-GOAL-001 初始仓库与管理状态基线；历史快照，覆盖范围和未验证项见正文。

- [DEV-GOAL-001 — AI-PM Open PR Triage（2026-12-07）](DEV-GOAL-001-open-pr-triage-2026-12-07.md) — 当前 ai-pm/master 基线上的 12 个 Open Draft PR、分支分叉、CI 观察、依赖关系和建议审查顺序；不是源码审查或合并授权。

- [MERGE-FIX-DEV-TASK-016 — PR #42 合并冲突处理报告（2026-12-07）](MERGE-FIX-DEV-TASK-016-pr42-conflict-resolution-2026-12-07.md) — master(PR#43) 复现测试与 PR#42 修复语义同文件冲突的裁决记录；唯一冲突文件 sem_dispatch.rs 取已审查侧，F-02 四谓词/受理绑定/retry 语义与 6/6+33/33 测试核验。

- [DEV-TASK-016 — SEM Submit / Run Claim 竞态修复报告](DEV-TASK-016-sem-submit-claim-race-fix-2026-12-07.md) — 生产 Claim fencing、受理绑定与确定性 PostgreSQL 回归测试。

- [DEV-GOAL-001 当前状态与差距调查（初步报告，2026-12-06）](DEV-GOAL-001-current-state-discovery-2026-12-06.md) — GitHub PR/CI、架构与跨仓集成的首轮证据；明确保留未验证项。

- [五个关联项目集成现状与依赖图（2026-12-07）](linked-projects-integration-landscape-2026-12-07.md) — SEM、Runner、Artifact、LMMS、MCP 的仓库状态、依赖和初步阻断点。

- [DEV-TASK-002 — SEM 集成现状与协议审查（2026-12-07）](DEV-TASK-002-sem-integration-discovery-2026-12-07.md) — SEM Identity/Data Channel、PR #28 R2、R3 独立复审和 AI-PM 交接风险。
- [DEV-TASK-003 — Windows / Linux Runner 集成现状（2026-12-07）](DEV-TASK-003-runner-integration-discovery-2026-12-07.md) — 双端默认分支、身份分支、Supervisor、cgroup 和 Data Channel 缺口。

- [DEV-TASK-007 — SEM submit / Run claim 竞态复核（2026-12-07）](DEV-TASK-007-sem-submit-claim-race-2026-12-07.md) — master 源码级竞态机制确认；确定性复现仍待授权。
