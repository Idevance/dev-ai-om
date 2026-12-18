# RoomKit 文件系统 V1 — 任务 01：依赖与 Workspace 基础

- 状态：仅在 Task 00 已完成（DONE）并通过评审后执行
- 依赖：Task 00

## 目标

添加最精简的共享 Rust 文件系统组件集成，并建立由服务选择且范围受限的 Workspace 根目录。暂不实现完整工具接口。

## 必需实现

1. 遵循 Task 00 中发现的真实 Rust workspace/package 结构。如果不存在 Rust workspace，则仅提出并实现完成本任务所需的最小、可维护 workspace 布局和共享文件系统 crate。
2. 添加固定版本且经过审查的 RoomKit Tools 依赖。不得使用未固定的 Git 分支或浮动版本。
3. 在 RoomKit 外部创建一个小型、由 Idevance 所有的适配器。在可行情况下，将上游类型封装在适配器之后。
4. Workspace 是文件操作上下文和授权边界，不是 Git Worktree。
5. Workspace 根目录必须由可信的服务/Worker 上下文提供。任何公共构造函数或可由 LLM 调用的操作都不得接受来自不可信输入的任意根路径。
6. 支持 KB、PC 和每个 ProjC Project 使用不同根目录。ProjC Project Workspace 是单个 ProjC 仓库/工作树内的固定目录；不得为每个 Project 创建独立 Git Worktree 或分支。
7. 确保同一个 Workspace 内的变更串行执行，同时允许安全的并发读取。使用已验证的上游行为或最小的适配器级锁；不得引入全局锁。
8. 强制仅接受相对路径输入。拒绝绝对路径、父目录遍历以及逃逸规范根目录的路径。
9. 不跟随或创建符号链接。在支持的平台上使用抗竞态/禁止跟随链接的原语。不得声称实现了完整 OS 沙箱；容器/OS 权限仍是外层边界。
10. 为无效路径、Workspace 外部路径、不支持的对象类型、权限失败和 I/O 失败提供类型化错误。

## 非目标

- 不添加服务 API、数据库/模式/迁移、CUT 队列、Git commit/push 实现或 LLM 编排。
- 不添加 Worker/领域模型。
- 不允许用户选择 Workspace 根目录。
- 不支持二进制/媒体文件。

## 验收标准

- 依赖版本已固定，并记录许可证/来源。
- 不引入 RoomKit Agent 框架。
- 只有可信代码可以选择 Workspace 根目录。
- 路径遍历和符号链接逃逸测试通过。
- 独立 Workspace 根目录可以并发操作；同一 Workspace 的变更会串行执行。
- 不创建 Git Worktree。
- 保持现有构建/lint 约定；如果没有，则只添加最小 Rust 工具链配置并说明原因。

## 执行提示

~~~text
仅执行 RoomKit 文件系统 V1 Task 01 — Dependency and Workspace Foundation（依赖与 Workspace 基础）。

首先阅读 AGENTS.md、两个中央基线以及经过评审的 Task 00 审计报告。仅实现 Task 01 规定的最小共享 Rust 适配器和 Workspace/根目录基础。使用 Task 00 中核实的精确 RoomKit 版本/API；不得猜测 API，也不得引入更广泛的 Agent 框架。

Workspace 根目录必须来自可信服务上下文，绝不能来自 LLM 提供的路径。强制使用相对路径，拒绝路径遍历和符号链接逃逸，并在允许并发读取的同时，按 Workspace 串行执行变更。ProjC 保持单一 Git 工作树，并使用每个 Project 独立的目录 Workspace。

本任务不得实现读取/搜索/变更工具、CUT 处理、Git 操作、服务 API、数据库模式或 Worker。添加有针对性的测试，并返回要求的完成报告。完成 Task 01 后停止。
~~~