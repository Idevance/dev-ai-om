# WS-0 组件边界与证据矩阵

- Date: 2026-12-12
- Parent: [DEV-PLAN-007](DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Unified confirmation record: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Response aid: [WS-0 统一 Owner 确认材料](DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)
- Evidence register: [WS-0 跨仓库证据报告](../reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Status: **技术边界映射已建立；待统一 Owner 确认最终契约**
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
- DEV-REVIEW-023：独立评审结论 CHANGES_REQUIRED；V1.3.1 已纳入有界修订提案。
- R-1：Git 内容保护维度缺口，必须在协议冻结前修订。
- R-2：Windows/Linux mutation exclusion 与 handle/descriptor non-escape 尚无能力证据，阻塞 WS-3/WS-4 破坏性实现。
- OR-03：必须落实独立的 SEM release-completion evidence；现有 `sem_released_at` 不可作为完成证明。
- 其余 R-3…R-16 与场景 56–67：按 V1.3.1 追踪。
- **无五方人事指派待办。** 待办是完成证据映射并提交唯一 Owner 统一确认。

历史说明：旧版矩阵中的“五个 contract-owner 任命/签署”流程已由 Owner 的一人公司治理决定取代；保留五个技术边界，不保留五个审批岗位。
