# WS-0 组件边界与证据矩阵

- Date: 2026-12-12
- Parent: [DEV-PLAN-007](DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Unified confirmation record: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Response aid: [WS-0 统一 Owner 确认材料](DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)
- Exact logical contract (Owner-confirmed text): [WS-0 V0.3](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`，blob `e16dd37631edfba260c337c097b78c73672a7025`）— **Owner-confirmed unified baseline (2026-12-13, following DEV-REVIEW-026 PASS; V0.2 with conditions C-1…C-5 as implemented)**；前序 [WS-0 V0.2](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md)（[V0.1](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md) 的有界修订，per DEV-REVIEW-024 / Owner ACCEPT WITH CHANGES；2026-12-13 Owner 确认，附条件 C-1…C-5）
- Evidence register: [WS-0 跨仓库证据报告](../reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Status: **V1.3.1 文本及 OR-01…OR-09 决策已获 Owner 批准；V0.2 统一逻辑契约已于 2026-12-13 获唯一 Owner 确认，附条件 C-1…C-5；落实 C-4/C-5 的文字修订 V0.3（精确 blob `e16dd376`）已于 2026-12-13 获唯一 Owner 确认（DEV-REVIEW-026 PASS 之后），已确认基线为 V0.2 及其条件按 V0.3 落实；未协议冻结；DEV-TASK-056 In Review 待 Owner 验收**
- Governance: **Idevance 为一人公司；唯一人类 Owner 拥有最终确认权。无需五名组件负责人、五份签署或独立人员任命。**
- Authorization: 文档和只读证据整理。无外部通知、代码实现、API/DB 变更、测试执行、主机操作、物理清理、协议冻结、合并、发布或部署授权。

## 1. 目的与治理模型

本矩阵用于明确五个技术组件边界分别需要提供什么证据，不用于建立五个独立的人类审批岗位。

- **唯一最终决策者：** Idevance Owner，负责对统一跨仓库契约作一次整体确认。
- **协调助手：** 收集各仓库精确版本、代码/测试/平台证据，识别语义冲突，形成统一建议；不代替 Owner 决策。
- **可选独立 LLM 审查：** 提供对抗性技术意见和发现；属于咨询证据，不具有批准权。
- **组件证据边界：** 五个边界各自说明事实、能力、限制和未实现项；它们不是五个独立签字人。

仓库权限、提交作者或 LLM 的结论均不能自动证明某项能力已实现。任何能力声明必须有对应源码、测试或平台证据。

## 2. 组件边界与证据责任

| 技术边界 | 仓库 / 组件 | 必须覆盖的契约与证据 | 当前关键关注点 |
|---|---|---|---|
| AI-PM | [Idevance/ai-pm](https://github.com/Idevance/ai-pm) | canonical resource ID/generation、业务资格、reservation、authorization、atomic consume、durable Inbox、审计 | 旧 ledger 仅 metadata inventory；不可将旧 row ID 当资源身份 |
| SEM | [Idevance/sem](https://github.com/Idevance/sem) | bound/unbound release 状态、release-completion 事件、binding fence、opaque relay、sequence、durable delivery/ACK | `sem_released_at` 是 request disposition，不是 release completion |
| Windows Runner | [Idevance/window-runner](https://github.com/Idevance/window-runner) | Job Object 正向空证明、资源 materialization identity、DACL/mutation exclusion、handle non-escape、NTFS/ReFS 能力和 journal | R-2 能力尚未证明；阻塞 WS-3 破坏性执行 |
| Linux Runner | [Idevance/linux-runner](https://github.com/Idevance/linux-runner) | cgroup v2 正向空证明、资源 materialization identity、descriptor non-escape、mount/filesystem 能力和 journal | R-2 能力尚未证明；阻塞 WS-4 破坏性执行 |
| Repository/Git | AI-PM Repository/Git integration + Runner local adapter | immutable `worktree_id`、Git topology/lineage、stash/reflog/in-progress state、content inventory/preservation | R-1 新增 stash、reflog-only objects、Git 操作状态和共享对象库拓扑 |

### 2.1 Repository/Git 职责分界

- AI-PM Repository/Git integration：Git lineage、Worktree 语义身份和内容保护能力声明。
- Runner：本地 materialization identity、OS 文件系统对象身份、进程 containment、文件系统变更/删除事实。
- AI-PM 业务生命周期：canonical resource identity/generation、retention eligibility、reservation 和 cleanup authorization。

实际 Git adapter 所在位置若发生变化，证据责任跟随真实权威组件，不由仓库名称决定。

## 3. 证据记录格式

每个技术边界只需提供下列证据字段；不需要创建个人 Assignment：

- 仓库、组件和精确 branch/commit/blob；
- 对应 OR 决策、V1.3.1 条款及 DEV-REVIEW-023 finding ID；
- 当前源码行为及定位；
- 已执行测试、精确结果和测试覆盖范围；
- 已证明的平台能力及 OS/kernel/filesystem 适用范围；
- 未实现、未测试、不支持或未知的能力；
- 对统一契约的建议：接受、建议修改或存在冲突。

**设计同意、源码实现、平台可行性和真实测试是四种不同证据，不得互相替代。**

## 4. 统一确认流程

1. 协调助手收敛五个组件的证据，维护同一份矩阵。
2. 对冲突或缺失证据明确标记，不推断、不补造。
3. 可选独立 LLM 对精确版本进行对抗性审查；其结果作为咨询材料。
4. 将统一契约、差异、未解决风险和建议提交给唯一 Owner。
5. Owner 对该精确版本记录一次整体 ACCEPT / ACCEPT WITH CHANGES / REJECT。
6. Windows/Linux 平台能力签署、独立安全评审、协议冻结和实现授权继续作为不同门槛。

## 5. 当前状态

- OR-01…OR-09：Owner 已批准，技术语义不因本矩阵而改变。
- DEV-REVIEW-023：独立评审结论 CHANGES_REQUIRED；Owner 已批准精确 V1.3.1 文本 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`，当前决策记录 blob 为 `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`。
- R-1：设计文本已修订并获批准；当前 Git adapter 尚未证明 stash/reflog/in-progress-operation/linked-worktree topology 的完整盘点能力。
- R-2：Windows/Linux mutation exclusion 与 handle/descriptor non-escape 尚无能力证据；Job Object/cgroup 只证明进程 containment，阻塞 WS-3/WS-4 破坏性实现。
- OR-03：独立 SEM release-completion evidence 尚未实现；当前 SEM 仍返回 202 + `release_requested`，AI-PM `sem_released_at` 仍记录 request disposition。
- 其余 R-3…R-16 与场景 56–67：按 V1.3.1 追踪。
- **无五方人事指派待办。** 五个组件边界只承担技术证据责任。V0.1 收敛 OR-01/02/05/06/07 的逻辑契约细节；V0.2 有界修订已获唯一 Owner 确认（2026-12-13，附条件 C-1…C-5，见 [DEV-DECISION-PACKAGE-007 §6](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)）；FU-1…FU-5 文字修正与复审须在 WS-1/WS-2 任何实现授权之前完成（C-5）——该文字修订已落为 [V0.3](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`），经 DEV-REVIEW-026 复核 PASS 后于 2026-12-13 获 Owner 确认（[DEV-DECISION-PACKAGE-007 §7](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)）。C-5 的前置条件已满足；实现授权仍是单独门槛。

历史说明：旧版矩阵中的“五个 contract-owner 任命/签署”流程已由 Owner 的一人公司治理决定取代；保留五个技术边界，不保留五个审批岗位。


## 6. 2026-12-12 当前默认分支源码快照

| 技术边界 | 默认分支 HEAD | 已检查的关键 blob | 结论 |
|---|---|---|---|
| AI-PM | `Idevance/ai-pm master@515e2d1c30dd61e7642d45058529b6fb6e503d34` | `workspace_reclamation.rs@f430ed9e`; `run_cleanup.rs@b3b7815b`; `sem_execution.rs@fd2da676`; `run_executor.rs@850b28ec`; `sem_dispatch.rs@3d320513`; `workspace.rs@c978a05a` | 本次检查文件未见 canonical resource ID/generation 与 V1 cleanup authorization contract；旧 workspace ledger 仍 staging repository_mirror；独立 process-cleanup ledger 仅保留记账/查询，claim_token 不等于 OR-02 resource fencing；SEM 字段按 request acceptance/NotFound 记账；Git adapter 无 R-1 完整 inventory。 |
| SEM | `Idevance/sem main@73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | `execution_api.rs@07022357`; `execution_api` tests `0c6c01ec`; protocol draft `f7b96d5d`; D-05 draft `2fcbce88` | 运行时代码仅实现 202 + `release_requested`；`release_status` / `unbound_release_applied` 存在于非规范草案和草案 schema，当前 API/测试未证明 callback 生产、持久化、交付和 AI-PM 消费。 |
| Windows Runner | `Idevance/window-runner main@1203a07472177485f56e3d086225e2fc8f06b460` | `WindowsProcessContainment.cs@ce255e24`; `FileSystemWorkspacePreparer.cs@93d77ed1` | Job Object 可查询进程成员；现有 discard helper 是 lexical path guard + recursive delete，不证明 per-resource writer exclusion 或 handle non-escape。 |
| Linux Runner | `Idevance/linux-runner main@59380b34a1fdeb2d187099718250fb8d8927a37e` | `cgroup.rs@0799795b`; `execution.rs@b6c4185a` | cgroup v2 可证明进程为空；exec-gate descriptor hygiene 仅限自身 helper FD，不证明 Workspace writable descriptor non-escape；未发现 openat2 cleanup path。 |
| Repository/Git | 由 AI-PM Runner adapter 提供，随 AI-PM 上述 HEAD | `apps/ai-pm-runner/src/workspace.rs@c978a05a` | 当前路径是 clone/fetch --all --prune/checkout --detach；未发现 stash/reflog/in-progress Git state/topology preservation attestation。 |

精确行级定位、完整 blob SHA、SEM 草案与运行时代码差异、测试证据边界、非破坏性平台能力计划及 OR-01…OR-09 实现证据映射见 [DEV-TASK-056 当前源码刷新报告 §§8–9](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md)。统一逻辑契约已确认文本为 [V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`，blob `e16dd37631edfba260c337c097b78c73672a7025`，落实 Owner 条件 C-4/C-5 的有界文字修订；DEV-REVIEW-026 PASS 后于 2026-12-13 获 Owner 确认，读作 V0.2 及其条件按 V0.3 落实）；其修订基础 [V0.2](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md)（commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`，blob `b355709406893c0fbb660725bf14de9729b74c3f`，DEV-REVIEW-024 / ACCEPT WITH CHANGES 的有界修订，2026-12-13 获 Owner 确认、附条件 C-1…C-5）与 [V0.1](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md) blob `abb8e00d81f37f1bb9d2e69efb447532514f082e` 均保持不动。

**证据限制：** 本轮只读检查了表中精确文件，不等同于对四个代码仓库的全量审计；没有执行测试、平台探针、主机操作或文件系统变更。没有被检查的模块仍标记为 UNKNOWN。
