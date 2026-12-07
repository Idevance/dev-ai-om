# Reviews

保存独立审查和阶段验收记录。审查记录应包含审查范围、基线提交、检查方法、发现项（含严重级别和证据）、结论、残余风险及后续行动。实现者自检不能替代明确要求的独立审查。Review 通过也不自动等于人类最终验收或发布批准。

## Migration and integration reviews

- [PR-40 Harness Task Dispatch integration review — 2026-12-07](PR-40-HARNESS-DISPATCH-INTEGRATION-REVIEW-2026-12-07.md) — 对 ai-pm PR #40 的文档内容、Task ID 冲突、迁移适配和剩余审查门进行记录。
- [PR #37 独立复审报告（2026-12-07）](PR-37-SELF-MANAGED-DEVELOPMENT-INDEPENDENT-REVIEW-2026-12-07.md) — 对 AI-PM 自管理开发文档 PR #37 的历史审查记录；PASS_WITH_FOLLOW_UP，保留 7 项 P3 跟进及当时未验证项。

## Security and execution-boundary reviews

- [AI-PM 源码安全与执行权边界第一阶段复核 — 2026-12-07](AI-PM-SECURITY-EXECUTION-BOUNDARY-REVIEW-2026-12-07.md) — 基于当前 ai-pm master 的静态源码复核；确认 MCP 正式确认入口与 Client Credential 身份边界冲突、MCP 写工具权限映射缺口；同时记录 Run lease/generation fencing 和 Policy Composition 默认拒绝的正向证据。CHANGES REQUIRED；未执行动态测试，未修改产品源码。
