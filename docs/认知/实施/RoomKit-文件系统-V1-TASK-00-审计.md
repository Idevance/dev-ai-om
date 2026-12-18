# RoomKit 文件系统 V1 — 任务 00：仓库与上游审计

- 状态：可供 Codex 执行
- 代码变更：不修改生产代码
- 依赖：无

## 目标

在编写代码前建立真实的实现基线。Idevance/congition 仓库目前可能仍只是初始骨架。必须查明实际存在的内容，不得假设已经有 Rust 工作区、服务 Worker 或文件系统适配器。

## 必须检查的事项

1. 阅读 `AGENTS.md`、仓库 `README.md` 以及具有约束力的中央设计基线：
   - https://github.com/Idevance/dev-ai-om/blob/main/docs/cognition/KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md
   - https://github.com/Idevance/dev-ai-om/blob/main/docs/cognition/KB-V1-DESIGN-BASELINE.md
2. 检查完整仓库树、分支、当前 Git 状态和近期提交。保留所有既有用户更改。
3. 确认是否存在 Rust 工作区/清单、crate 布局、工具链锁定、lint 配置、测试约定和 CI。本审计任务不得创建这些内容。
4. 检查真实的上游 `roomkit-live/roomkit-tools` 仓库：
   - 源代码及 crate/package 布局；
   - 已发布 crate 的名称和版本（如已发布）；
   - 许可证及维护/发布状态；
   - 精确的文件系统 API 和支持的操作；
   - Workspace 生命周期及变更串行化行为；
   - revision/hash 语义和过期写入防护；
   - 路径遍历和符号链接行为；
   - 写入原子性及临时文件处理；
   - 硬链接和特殊文件行为；
   - 有界的 list/glob/grep/read 支持。
5. 区分上游原生保证与必须由 Idevance 适配器实现的保证。不得仅凭类型名称或 README 描述推断安全保证。
6. 识别设计冲突或无法实现的要求，包括硬链接检测、路径竞态、原子替换语义和 revision token 的平台限制。
7. 给出具体的 crate/module/file 布局建议，以及后续任务的精确命令。方案应尽可能精简，并与实际仓库兼容。

## 非目标

- 不修改 Rust 代码、Cargo 清单、依赖、服务 API、数据库模式、迁移、Worker 或部署配置。
- 不创建替代性的文件系统库。
- 如果 RoomKit 无法满足基线要求，未经 Owner 审查不得选择其他库。

## 验收标准

- 记录仓库状态和当前分支。
- 从源码或权威软件包元数据核实 RoomKit 的实际版本/commit、许可证和 API。
- 提供需求到上游能力的映射表，区分原生支持、需要适配器实现和不支持的属性。
- 明确列出安全缺口；不得把没有依据的保证描述为已实现。
- 给出 Tasks 01–05 的最小实现顺序。
- 不修改任何生产文件。

## 执行提示

~~~text
你正在实现 Idevance Cognition。仅执行 RoomKit Filesystem V1 Task 00 — Repository and Upstream Audit（仓库与上游审计）。

首先阅读 AGENTS.md，然后阅读任务书中链接的中央架构基线和 KB V1 基线。检查真实仓库和真实的 RoomKit Tools 上游源码/软件包。不得假设仓库已经有 Rust 代码，也不得在未经核实前假设 RoomKit 具备任何能力。

这是一个仅限审计的任务。不得修改生产文件、创建清单、添加依赖或开始实现。核实精确的 crate/版本/commit、许可证、API、Workspace 语义、revision 行为、路径安全、符号链接/硬链接/特殊文件行为、原子写入以及有界读取/搜索能力。区分上游保证与适配器职责。

返回完整的需求到能力映射表、阻塞项、最小文件/模块计划、精确命令和证据，并明确建议 Task 01 可以 GO 还是应 BLOCKED。如果 RoomKit 无法安全满足强制要求，应停止并说明原因；不得悄悄替换为其他库。

完成 Task 00 后立即停止。不得执行后续任务书。
~~~