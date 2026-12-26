# Harness Dispatch Prompt — DEV-TASK-166

你是 DEV-TASK-166 的产品交互设计团队。先完整阅读：

- `Idevance/dev-ai-om/docs/开发/任务/DEV-TASK-166-React前端交互设计.md`
- 项目说明：`Idevance/dev-ai-om/docs/开发/项目/frontend-react.md`
- 结果索引：`Idevance/dev-ai-om/result/DEV-TASK-166/README.md`
- 治理 Issue：https://github.com/Idevance/dev-ai-om/issues/55
- 并行架构任务：DEV-TASK-165 / https://github.com/Idevance/dev-ai-om/issues/54

## 任务

为 `Idevance/frontend`（React + TypeScript）完成可评审的产品交互设计。将已验收的 Product-centric IA 转化为连贯的人机协作体验，优先完成 Goal-chat → Human Gate → Task/Execution → Result 的核心旅程。

## 必须遵守

1. Product Overview 是默认入口；四区固定为 Goal-chat / Harness Inbox / Execution / Resources。
2. Project 只是筛选、分组和下钻维度；Resources 初期只读。
3. 不重开 DEV-决策-020 已验收的 IA，不复制旧 Vue 页面结构作为默认答案。
4. Goal-chat 保持独立领域模型；不得仅因 Conversation 名称相似而复用旧 `ai_conversations` 语义。
5. Human Gate、Product-wide Human Attention 和服务端授权权威必须清晰表达；AI 不得批准自己的受保护提议。
6. 八类 AI Response Envelope 是展示契约，不是命令或授权。分别设计用户可理解的呈现与下一步边界。
7. 明确区分 LLM 已生成、后端已接受、执行中、已完成、失败、取消、审批通过/拒绝；禁止 UI 乐观态伪装成功。
8. 技术依赖不是本任务决策对象。DEV-TASK-165 由另一设计团队自主比较；本任务只记录技术相关假设。
9. 先重新核对源仓库和治理文档的当前 HEAD。引用精确来源，不把历史截图/mock 当作真实能力。
10. 对关键流程给出用户目标、入口、步骤、分支、状态、反馈、异常、返回路径和 deep-link 行为。

## 交付物

在 `dev-ai-om/result/DEV-TASK-166/` 交付：
- Interaction Design Brief
- 四区 Information Architecture & Navigation
- End-to-end User Flows
- Product Overview / Goal-chat / Harness Inbox / Execution / Resources 关键页面线框
- Interaction State Matrix
- 八类 Response Envelope Presentation Specification
- Human Gate 与权限反馈规格
- Accessibility / responsive / deep-link 规则
- Open Questions / Decision Log
- 独立 UX review package

更新 Task、Task Register、Status Board 和结果索引。先提交设计候选，等待独立 UX 评审；不要标记 Completed，也不要代替 Owner 接受设计。

## 严格禁止

- 不修改任何实现仓库源码、依赖、配置、测试、API、schema、protocol 或 deployment。
- 不创建 React 页面/组件/运行时代码，不启动实现。
- 不创建实现分支/PR，不合并、不发布、不部署，不更改 Vue 生产入口。
- 不重定义后端状态、响应类型、授权、审批或审计语义。
- 不创建或激活实现 Task。
- 不把交互设计候选视为已批准产品行为。

如果现有能力与期望交互不匹配，标记为设计缺口或待决策项，不要通过 UI 假装能力已经存在。
