# RoomKit 文件系统 V1 — Codex 实施任务书

- 状态：Owner 已授权的实施任务计划
- 日期：2026-12-16
- 目标仓库：Idevance/congition
- 架构权威依据：[KB / PC / ProjC 独立重构架构基线 V1](../KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- KB 权威依据：[KB V1 服务设计基线](../KB-V1-设计-基线.md)

## 目的

本计划将 Owner 已确认的 RoomKit 文件系统 V1 设计拆分为按顺序执行、可独立验证的 Codex 任务书。必须按顺序执行。不得跳过任务，也不得将多个任务书合并为一次未经评审的实现。

当前实现仓库仍处于初始骨架阶段。因此，Task 00 是强制性的仓库与上游依赖审计。后续任务必须根据真实仓库和真实的 RoomKit Tools API 进行调整；不得假设服务 Worker 或领域代码已经存在。

## 执行顺序

| 顺序 | 任务书 | 范围 |
|---|---|---|
| 00 | [仓库与上游审计](./ROOMKIT-FS-V1-TASK-00-AUDIT.md) | 检查仓库、Rust 基线、RoomKit crate/API/许可证；不修改生产代码 |
| 01 | [依赖与 Workspace 基础](./ROOMKIT-FS-V1-TASK-01-WORKSPACE.md) | 经批准的依赖及有界 Workspace/根目录模型 |
| 02 | [读取与搜索操作](./ROOMKIT-FS-V1-TASK-02-READ-SEARCH.md) | read/list/glob/grep、UTF-8、大小校验和分页 |
| 03 | [Revision 安全的变更操作](./ROOMKIT-FS-V1-TASK-03-MUTATIONS.md) | write/edit/diff、expected_revision 和 atomic temp+rename |
| 04 | [移动/删除与变更审计](./ROOMKIT-FS-V1-TASK-04-MOVE-DELETE-AUDIT.md) | 受限的 move/delete 及只追加审计接口 |
| 05 | [综合安全验证](./ROOMKIT-FS-V1-TASK-05-VERIFY.md) | 对抗性测试、并发测试和最终审计 |

## 使用方法

每次只向 Codex 提供一本任务书，并粘贴该任务书中的执行提示。Codex 必须在完成该任务书后停止并返回报告。当前结果完成评审之前，不得向它提供下一本任务书。

## 每项任务的全局指令

1. 首先阅读仓库 `AGENTS.md)，然后阅读当前中央架构基线和 KB V1 基线。中央文档具有最高约束力。
2. 仅在 Idevance/congition 中工作。不得在实现任务中修改 dev-ai-om。
3. 不得移植 Idevance/ai-pm 中的旧代码。旧仓库仅作为历史证据。
4. 不得将 PostgreSQL、数据库模式、迁移、服务 API、部署拓扑、服务/领域模型、新队列或全局 Coordinator 引入此文件系统组件。
5. 仅复用 RoomKit Rust 文件系统组件/库。不得采用 RoomKit Agent 框架。
6. 编码前必须核实真实的上游软件包、发布版本、许可证、源码和精确 API。固定到一个经过审查的具体版本/commit。如果软件包不可用、无人维护、不兼容或缺少必需的安全属性，应停止并报告阻塞项，不得悄悄替换为其他库。
7. 文件系统组件不得拥有 Git、CUT 生命周期、Task 生命周期、审批、发布、领域授权或跨服务认知决策的职责。
8. Worker/服务适配器负责授权并选择 Workspace 根目录。LLM 不得选择任意根目录，也不得访问其他服务/Project。
9. 保持实现精简。没有治理基线中的具体要求时，不得增加抽象、依赖或功能。
10. 不得弱化测试或安全检查。只有实际运行并检查输出后，才能声称测试通过。
11. 不得进行无关重构。编辑前检查 git status 并保留用户更改。
12. 未经明确授权不得合并或推送。如果仓库策略/工具允许，应使用名称明确的功能分支；否则报告当前分支并避免破坏性 Git 操作。

## 必须提供的完成报告

每本任务书都必须报告：

- 结果：DONE、BLOCKED 或 PARTIAL；
- 精确的变更文件；
- 适用时记录精确的 RoomKit 版本/commit 和 API 决策；
- 已执行的命令及其实际结果；
- 新增测试和已运行测试；
- 已验证和尚未验证的安全属性；
- 已知限制及延期工作；
- 如创建了本地 commit，提供其 SHA；
- 下一本可以安全执行的任务书。

仅仅因为代码可以编译，并不意味着任务已经 DONE。必须满足其验收标准并通过相应测试。
