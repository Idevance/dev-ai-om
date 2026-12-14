# DEV-TASK-061 — WS-5 Content Inventory and Git Preservation Capability

- Task ID: `DEV-TASK-061`
- Goal: `DEV-GOAL-001`
- Type: DESIGN + IMPLEMENTATION + VALIDATION + REVIEW
- Status: **In Progress · Bounded specification only (Owner 2026-12-13)**
- Authorization: **Bounded specification authorized（Owner 指示，2026-12-13）**——R-1 调查结论已接受；当前授权仅限 Git 保留能力规格、S1–S7 覆盖矩阵、能力声明模板、fail-closed 结果映射、验收场景映射，以及与 WS-1/WS-2 的逻辑接口对齐。仅可在 dev-ai-om 编写文档并对实现仓库做只读取证；不授权实现、API/Schema、迁移、测试执行、平台探针或文件系统变更。
- Last Updated: `2026-12-14`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: [R-1 调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)；[Git 保留能力规格 V0.5](../plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.5.md)（当前 Proposed 修订版；DEV-REVIEW-029 整改版）；[Git 保留能力规格 V0.4 历史版本](../plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.4.md)（历史版本，exact blob `82cff0e241c2ad1ac27c97c9781926ea17921abb`）；[DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（WS-2/WS-5 独立对抗性审查，CHANGES_REQUIRED）；V0.1–V0.3 为历史版本
- Result Directory: `result/DEV-TASK-061/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: AI-PM Runner Git adapter `ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`, `apps/ai-pm-runner/src/workspace.rs@c978a05a`; V1.3.1 Owner-approved exact text blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`; DEV-DECISION-PACKAGE-006/-007

## 1. Objective

Provide complete, evidence-backed content preservation classification for Run Worktrees and Runner execution directories so cleanup cannot destroy unaccepted or protected work.

## 2. Scope

- Define resource-kind-specific manifest and completeness proof.
- Cover tracked/staged, untracked/ignored, nested repositories, submodules, LFS, local unpushed commits, remote divergence, base/branch lineage, external artifacts and business holds.
- Define immutable worktree_id ownership and bind Git identity to AI-PM resource identity/generation without conflating path or branch names with identity.
- Define conservative preservation capability levels, evidence freshness, manifest digest, mutation detection and final revalidation.
- Provide cross-platform fixtures for links, nested repositories, inaccessible entries and changing trees.

## 3. Non-goals

- Do not classify unknown/unsupported content as safe to delete.
- No repository cache/mirror cleanup in V1.
- No implementation before WS-0 and DEV-TASK-013 lifecycle decisions are reconciled and separately authorized.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md` (Owner-approved exact text blob above; path corrected from V1.3 per DEV-REVIEW-029 CD-F5); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- Current targeted source evidence: the inspected AI-PM Runner repository-preparation path performs clone/fetch --all --prune/checkout --detach at a base commit; it does not inventory stash/reflog-only objects, in-progress Git operations, Worktree administration metadata or linked-worktree common Git directory/object-database/ref topology. Clean `git status` is insufficient. See [DEV-TASK-056 evidence report §§8 and 9](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md).
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. Owner-confirmed Git/content preservation contract and capability matrix, including stash/reflog-only objects/in-progress Git operations and linked-worktree Git topology.
2. Manifest schema/implementation and cross-platform fixtures.
3. Evidence for content classes and conservative downgrade/refusal behavior.

## 6. Acceptance criteria

- [ ] Every content class in V1 scope has an authoritative inventory source and preservation disposition.
- [ ] Immutable worktree_id and Git lineage are evidenced; paths/branches are not substituted for identity.
- [ ] Unknown, inaccessible, changing or unsupported content makes the whole resource Held/NotEligible.
- [ ] Manifest freshness and mutation revalidation are deterministic.
- [ ] Independent review confirms no content-loss gap in the supported capability set.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056; DEV-TASK-013; WS-1 resource identity contract; WS-3/4 platform enforcement boundaries; separate Owner authorization.
- Risks / blockers: R-1 Git internal-state/topology coverage, unified Owner confirmation, platform-specific capability limits and data-preservation evidence; see stop conditions below.

## 8. Authorization boundary

- Authorized actions（2026-12-13 Owner 指示后的当前边界）: **仅限文档规格工作 + 只读取证**——(a) 编写 Git 保留能力规格、S1–S7 覆盖矩阵、能力声明模板、fail-closed 结果映射、验收场景映射；(b) 对实现仓库相关路径做只读取证并记录精确 commit/blob。不得修改实现仓库代码、API、Schema 或迁移；不得执行测试、平台探针、主机操作或任何会变更文件系统的操作。
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing. R-2 Windows/Linux 平台探针不被授权（Owner 2026-12-13）。
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created; Owner decision DEV-DECISION-PACKAGE-007 §8.2 authorizing the bounded Git preservation specification documentation only.
- Stop conditions: Any content class cannot be inventoried/preserved reliably; worktree identity lacks authoritative owner; unsupported content is treated as safe.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |
| 2026-12-13 | Idevance Owner | Bounded preparation authorized: **仅 R-1 证据调查 + 任务契约准备**（不开始实现；不做变更文件系统的测试/探针；R-2 探针明确不授权） | DEV-TASK-056 状态日志（commit `b2097dd`）；DEV-REVIEW-027 §4 第 12 项、§11 |
| 2026-12-13 | Independent review session | 有界准备交付（ai-pm `master@3414acda` 重核：较 `515e2d1c` 仅 ADR 文档提交，`workspace.rs` blob `c978a05a91da` 未变）：[R-1 Git 保留证据调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)——V1.3.1 §S 七维度覆盖矩阵（全部零覆盖：stash/reflog/fsck/worktree/dangling/rebase/merge/cherry/bisect/submodule/lfs/alternates 共 12 词 0 命中，对照词 fetch=12/clone=87/checkout=2 非零）；adapter 仅服务准备路径（`runner_loop.rs` L616）；不可访问/未知/变化中内容的 fail-closed 映射（当前清理路径不存在，fail-closed 为纯契约义务）；**可派发 Task Contract 草案**（按 Harness Task Dispatch Contract §2 节结构，待 Owner 批准）。状态保持 In-bounded-preparation，不标 Completed | 本 Task 记录；reports 索引已登记 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

- 2026-12-12: DEV-REVIEW-023 R-1 adds mandatory coverage for stash entries/reflogs, reflog-only/dangling objects, in-progress Git operations, Worktree administration metadata and linked-worktree common Git directory/object-database/ref topology. Any undeclared Git internal state is Unknown and retained; clean `git status` is insufficient.
- 2026-12-12: Refreshed AI-PM Runner Git adapter at `master@515e2d1c`; the inspected path is clone/fetch --all --prune/checkout --detach and has no R-1 preservation inventory. Task remains Proposed / Not Authorized.

- 2026-12-13: DEV-REVIEW-027（验收标准 1 证据核查）一手复现 R-1 缺口：`apps/ai-pm-runner/src/workspace.rs@c978a05a` 仅 clone/fetch --all --prune/checkout --detach，stash/reflog/fsck/refs/worktree topology 等保留维度全部 0 命中（对照词非零）。Owner 同日收尾指示：本 Task 授权边界改为 **Proposed · Bounded preparation authorized（仅 R-1 证据调查 + 任务契约准备）**，不开始实现，不做变更文件系统的测试/探针；R-2 Windows/Linux 平台探针明确不授权。依据：DEV-REVIEW-027 §4 第 12 项与 Owner 2026-12-13 收尾指示。
- 2026-12-13: 有界准备交付完成并推送：[R-1 Git 保留证据调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)。关键结论：V1.3.1 §S 七维度（内容分类/嵌套仓库与 submodule/LFS/未推送提交/stash/reflog-only 对象/进行中操作/linked-worktree 拓扑）在当前 adapter **零覆盖**；adapter 仅在准备路径被调用（clone/fetch --all --prune/detach），全 app 12 个保留维度词 0 命中；仓库内不存在清理路径，故"不可访问/未知/变化中内容 fail-closed"目前是纯契约义务，其失败形态映射表已列入报告 §5 作为未来实现的验收基础；Task Contract 草案按派发契约 §2 节结构成稿（报告 §6），待 Owner 批准。Task 状态不变（Proposed · Bounded preparation authorized）；规格产出与实现均需 Owner 单独决定。

- 2026-12-13: Owner 接受 R-1 调查结论作为当前 inspected-baseline 证据，并授权下一阶段规格文档工作：Git 保留能力规格、S1–S7 覆盖矩阵、能力声明模板、fail-closed 映射、验收场景映射。明确要求 linked-worktree per-worktree admin metadata、common Git directory、shared object database、refs/reflogs、alternates 与物理删除边界关系分别识别。R-2 探针仍未授权。处置记录见 DEV-DECISION-PACKAGE-007 §8.2。
- 2026-12-13: [Git 保留能力规格 V0.1](../plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.1.md) 已形成 Proposed 草案，现由 V0.2 作为当前修订候选；V0.1 历史文本保留。

- 2026-12-14: 协调方对抗性预审完成并形成 Git 保留能力规格 V0.2（Proposed）：①按 V1.3.1 §S 原始 S.1–S.7 恢复严格逐项映射，submodule/LFS 保持在原始 S.2，local commits/remote divergence 保持 S.3；②将 common Git dir/shared object database/refs/reflogs/alternates 作为 S.7 拓扑与删除边界的交叉证明；③明确 V1.3.1 §J.2–J.3 mutation-exclusion/freeze 与 §A.2 最终 manifest revalidation 是快照有效性的必要前提；④明确容器与嵌套 Worktree 独立资格；⑤N-4 跨主机 Worktree identity 继续标记 `OWNER_DECISION_REQUIRED`，不作默认选择；⑥核查基线统一为 `ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`。本轮为协调方预审而非独立审查；V0.2 待独立复核及 Owner 对精确 blob 的接受。无代码/API/Schema/迁移、测试、平台探针或文件系统操作。

- 2026-12-14: 协调方对 V0.2 进行对抗性复核，提出 WS5-R1～R2；形成 V0.3 Proposed：统一 Covered / DeclaredUnsupported / Unknown 状态与 AC-1/AC-2 验收语义，并追踪 DEV-REVIEW-023 R-16 的 Windows/Linux 平台边界。V0.2 原文保留为历史版本。V0.3 尚待独立复核与 Owner 对精确 blob 确认；R-2 平台探针仍未授权。
- 2026-12-14: 协调方对抗性预审发现 WS5-R3～R5：R-16 平台子项需逐项状态；Windows `\\?\` namespace、NTFS/ReFS 与 hard-link/link-count 差异、Linux openat2 flags/fallback 需明确追踪；preservation evidence 需绑定 `owner_generation`。Owner 指示 `go` 后，形成 Git Preservation V0.4：增加 WIN-R16-01…09 / LNX-R16-01…08 子项矩阵、独立 Covered/DeclaredUnsupported/Unknown 状态及 AC-9…AC-11，并把 `owner_generation` 纳入证据身份绑定。V0.3 原文保留；V0.4 Proposed，待独立精确 blob 复核及 Owner 单独确认。R-2 平台探针、实现、API/Schema、迁移、测试和物理清理均未授权。（本条原误置于 §11 Completion/closure，2026-12-14 按 DEV-REVIEW-029 CD-F5 移回 §10 Status log）
- 2026-12-14: [DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（独立对抗性审查，exact blob `c148b9757d3a30117ca2bd7a04d3dca9c6a6c0e9`）对 WS-5 V0.4（exact blob `82cff0e241c2ad1ac27c97c9781926ea17921abb`）判 **CHANGES_REQUIRED**（P0 0 / P1 2 / P2 5 / P3 2；跨文档 CD-F2 P2）：两个 P1 = WS5-F1（容器根可对 S1–S7 逐项标 `NotApplicable`，漏盘未登记嵌套仓库与非 Git 用户文件）与 WS5-F2（per-worktree `logs/HEAD` 随 admin metadata 销毁致 detached HEAD 提交被 `gc` 静默丢失、common dir 边界内共享、S3 权威已推送判定、S2 external artifact references、S6 `am`/`locked`/`*.lock`、共享 `refs/stash` 归属）。按 Owner 2026-12-14 整改指示形成 **Git Preservation V0.5**（Proposed，当前唯一审查目标）：①封堵容器根 `NotApplicable` 绕过（S1 与未登记嵌套仓检测必须 Covered；三项正向联合证据；未登记嵌套仓/未分类文件 ⇒ 整容器 Held）（WS5-F1）；②补全 S1–S7（S2 external artifact references/`.git/modules/`、S3 权威已推送判定+tags/notes/replace/custom refs、S4 共享 stash 归属、S5 per-worktree `logs/HEAD`/detached HEAD、S6 `am`/sequencer/locked/`*.lock`、S7 common dir 边界内外部引用强制 Held+导出证明+tombstones）（WS5-F2）；③R-16 矩阵扩充（WIN-R16-10/11、LNX-R16-09/10、ReFS ADS、FUSE/overlayfs/9p/virtiofs/CIFS 排除）并封堵 `NotApplicable` 绕过与布尔闭环（WS5-F3）；④`owner_generation` 变更契约收紧（旧证据不可变、新 Runner 重验 §J.2、签发新不可变记录）（WS5-F4）；⑤§7 验收场景编号勘正（#61 原文、#27 重映射、#65 单列、补 #60/完整 #59 + 四个新场景）（WS5-F5）；⑥§5 模板与 §14 字段同步（WS5-F6）；⑦物理重叠基于卷/对象身份+挂载/Git 拓扑判定，fail-closed（WS5-F7）；⑧`NotApplicable` 术语统一为受限正向适用性判定、历史版本标记（WS5-F8/F9）；⑨更正 N-4 争议标的为 AI-PM `resource_id`/`resource_generation` 选择，仍 `OWNER_DECISION_REQUIRED`（CD-F2）。V0.4 原文保留（blob `82cff0e2…`）。未修改代码/API/Schema/迁移，未执行测试、平台探针或主机操作；未协议冻结；V0.5 待独立复核与 Owner 对精确 blob 单独确认。

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.
