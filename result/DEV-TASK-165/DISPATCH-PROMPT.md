# Harness Dispatch Prompt — DEV-TASK-165

你是 DEV-TASK-165 的架构设计执行团队。请先完整阅读任务契约：

- `Idevance/dev-ai-om/docs/开发/任务/DEV-TASK-165-React前端架构与迁移设计.md`
- `Idevance/dev-ai-om/docs/设计/React前端原生交互模型与体验方向-V0.2.md`
- `Idevance/dev-ai-om/docs/设计/React前端核心页面线框与交互说明-V0.2.md`
- `Idevance/dev-ai-om/result/DEV-TASK-166/INTERACTION-STATE-MATRIX-V0.1.md`
- 结果索引：`Idevance/dev-ai-om/result/DEV-TASK-165/README.md`
- 治理 Issue: https://github.com/Idevance/dev-ai-om/issues/54

## 任务

为 `Idevance/frontend`（React + TypeScript）设计 Idevance AI-PM 新前端架构，并给出从现有 `Idevance/ai-pm-frontend`（Vue 3）的渐进迁移方案。

## 工作方式

1. 先核对所有源仓库当前 main/master HEAD；任务中钉定的 SHA 是初始基线，不是跳过复核的理由。若有变化，列出差异并判断是否影响设计基线。
2. 只读审计 `Idevance/frontend`、`Idevance/ai-pm-frontend`、`Idevance/ai-pm`、`Idevance/congition`、`Idevance/pc-platform` 和 `Idevance/dev-ai-om` 的相关文档/源码。
3. 必须读取 Product-centric IA V0.2、DEV-决策-020/023/024、DEV-TASK-139/141/142、HCI-01 Goal-chat 设计、旧前端 ADR-FE-001/FSR、AI Response Envelope 实现、AGENTS.md、TB-015/TB-016 和协议目录。
4. React + TypeScript 是 Owner 已定方向；Router、state、query、AI SDK、UI primitives、forms、testing 等具体依赖由你们比较后自主推荐。不要照抄我方技术偏好，不要堆叠重叠库。
5. 对 AI Interaction Runtime 给出明确消息/事件/状态模型，覆盖 streaming、Tool Calling、Task/Execution 更新、取消/重连、错误、结构化 Envelope、Human Gate、迟到/乱序事件与未知版本。
6. 旧 FSR 是旧 Vue 仓库范围的已接受架构输入。请评估框架无关原则与 Vue/Pinia 特定实现，不能把旧 ADR 当作新 React 仓库自动批准的架构。
7. 复用共享能力目录。特别核查 user-label（Vue 实现、PM principal_id）、Vditor（optional）和跨程序协议优先（mandatory）；不得绕过 TB-016。
8. 保留现有已验收四区 IA，不重新设计 Goal-chat / Harness Inbox / Execution / Resources 的产品职责。区分已实现、已批准但未实现、未批准和未知能力。
9. 将 DEV-TASK-166 的 V0.2 交互模型、V0.2 页面线框和状态矩阵作为当前用户体验约束输入；重点核对 App Shell 与 Goal-chat 内部 Conversation + Subject Workspace 双区域的架构承载方式。不得因为“不设全局常驻 Chat 侧栏”而删除 Goal-chat 内部 HCI-01 Workspace。
10. 所有 API / auth / permission / response contracts 以 AI-PM 后端和中心协议为权威；Response Envelope 是展示协议，不是权限授予或通用命令执行协议。AI 不得批准自己的受保护提议。
11. 给出新旧应用并行、部署入口切换、回滚、逐垂直切片迁移和旧 Vue 最终退役条件。

## 交付

在 `dev-ai-om` 的 DEV-TASK-165 结果目录提交：
- React Frontend Architecture Design V0.1
- React Ecosystem Selection Matrix
- AI Interaction Runtime Design
- Old-to-New Architecture Mapping
- Incremental Migration Plan
- 后续实现 Task 分解建议（只建议，不创建/激活）
- 完整来源证据、开放问题、风险和待 Owner 决策清单

更新 DEV-TASK-165、Task Register、Status Board、结果索引。先提交设计候选并请求独立架构评审；不要标记 Completed，也不要代替 Owner 接受设计。

## 严格禁止

- 不修改 `Idevance/frontend` 或旧 Vue/后端/认知仓库源码、依赖、配置、API、schema、protocol、数据库。
- 不创建 React app shell/页面/组件，不启动 P1 实现。
- 不建实现分支/PR，不合并、不发布、不部署，不更改现行 Vue 生产入口。
- 不把 mock/Standalone 状态伪装为服务端成功。
- 不创建或激活实现 Task；每个实现切片须在本设计接受后另行授权。
- 不对真实 LLM/外部工具发起可能产生费用或副作用的调用。

若任务基线与当前事实冲突、TB-016 无法闭环、或设计需要改变 API/wire/授权/生产路由，记录证据并暂停受影响部分，提交 Owner 决策，不得自行扩大范围。
