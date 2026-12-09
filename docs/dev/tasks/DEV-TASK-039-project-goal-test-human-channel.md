# DEV-TASK-039 — Project Goal 测试人工决策通道适配

**状态：DRAFT / 待设计**  
**优先级：P1（CI 阻断；尚未判定为生产缺陷）**  
**创建日期：2026-12-09**  
**关联：Idevance/ai-pm PR #55；DEV-TASK-038-SECURITY-04 / SECURITY-05**

## 1. 背景与发现

PR #55 当前 HEAD `d8f5c474f506e845737ef4f3dc9a1fc2da26fc4b` 的 Linux full tests 分片日志显示，Project Goal 相关集成测试在新的人类决策通道门启用后失败。

已从 shard 3/4 与 shard 4/4 日志确认的失败包括：

- `project_goal_archive::archive_racing_with_confirm_never_publishes_after_archive`：测试期望归档保护冲突，但先收到 `Forbidden("confirmation requires an interactive human session")`。
- `project_goal_archive::archived_project_rejects_confirming_a_pending_goal_proposal`：断言预期归档冲突，实际因测试调用者通道被拒。
- `project_goal::goal_modification_requires_proposal_and_human_confirmation`：测试确认调用因 `auth_mode="api_key"` 被拒。
- `project_goal::goal_proposal_with_stale_base_is_rejected`：其前置确认步骤同样因 `auth_mode="api_key"` 被拒。

当前两个测试文件中的 `test_caller` 均构造 HumanActor，但将 `auth_mode` 设为 `api_key`。新安全边界要求受保护确认来自 interactive human session，因此测试 fixture 与新契约不一致是一个可能原因；必须先完成设计和验证，不能直接把失败归类为实现缺陷，也不能通过放宽生产门禁使旧测试变绿。

## 2. 目标

明确并修复 Project Goal 集成测试对可信人工决策通道的建模，使测试真实表达系统的认证契约，同时保留对归档优先级、并发竞争、过期 base 拒绝和审计不变性的验证。

## 3. 当前范围

初步涉及：

- `apps/pm-api/tests/project_goal.rs`
- `apps/pm-api/tests/project_goal_archive.rs`
- 如设计审查发现必要，再扩展到共享测试 fixture 或相关测试支持模块。

本任务不授权修改生产授权逻辑，不授权弱化 REST/MCP 人工决策通道，不扩大到其他业务域。

## 4. 设计阶段必须回答

1. 测试中代表真实人工交互会话的标准 fixture 应如何构造？是否应将 `auth_mode` 从 `api_key` 改为 `interactive`，或使用统一 helper，避免各测试自行拼装身份？
2. 是否存在测试通过直接调用 application/MCP service 而绕过 HTTP 认证层的情况？应如何明确区分“服务层 Human 主体”与“可信交互通道”？
3. 归档后确认测试应断言归档冲突优先于通道错误，还是应先构造有效 interactive caller，再验证归档保护？需与实际 API 顺序及既定 404/403/业务冲突语义保持一致。
4. 是否需要增加负向测试，证明同一 Human principal 在 api_key/client_credential 通道仍不能执行确认？
5. 如何保证测试只修正 fixture/测试契约，不改生产行为、不改变审计主体、不引入测试专用生产旁路？

## 5. 验收标准

- [ ] 形成并审阅设计说明，明确测试 caller / auth_mode 语义。
- [ ] Project Goal 与归档相关测试在可信 interactive human caller 下通过。
- [ ] 仍验证归档后不能确认待处理提案，且不会产生新 revision / 错误审计副作用。
- [ ] 仍验证确认后 stale base 被拒绝。
- [ ] 有明确负向覆盖证明机器通道不能确认受保护提案（可复用既有 SECURITY-04/05 测试，但需说明覆盖关系）。
- [ ] 不放宽、不绕过生产人工决策通道。
- [ ] 相关定向测试、workspace 检查及 PR CI 通过。
- [ ] 独立审查确认修改范围与设计一致。

## 6. 执行约束

本任务目前仅建立问题记录，**不授权 Fix**。先提交设计方案，待 Owner 确认后再拆分 Fix/Test/Review 子任务。不得将本任务与 DEV-TASK-038 的整体验收混为一谈。

## 7. 证据

- PR：https://github.com/Idevance/ai-pm/pull/55
- HEAD：`d8f5c474f506e845737ef4f3dc9a1fc2da26fc4b`
- 相关日志中的错误：`confirmation requires an interactive human session`
- 代码位置：`apps/pm-api/tests/project_goal.rs`、`apps/pm-api/tests/project_goal_archive.rs` 的 `test_caller` fixture。
