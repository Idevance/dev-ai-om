# DEV-TASK-100 — HCI-01 LMMS Service Identity 集成核验与 Candidate Intake 修正

- **Task ID:** DEV-TASK-100
- **类型:** DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION
- **Status:** Completed · AI-approved with conditions
- **Authorization:** Authorized（bounded read-only source audit, design correction and documentation only）
- **Last Updated:** 2026-12-21
- **Execution Links:** `Idevance/infra/main`、`Idevance/ai-pm/master@82529535f1356e0e9e5e7954f738a1336a89ca5c`、`Idevance/dev-ai-om/main`；无实现分支/PR

## 1. 目标

核验 LMMS 既有 service identity / service-to-service authorization / Rust client 能力，并与 AI-PM Candidate Intake 接收端源码对照；修正 DEV-TASK-096、DEV-TASK-099 和 Candidate Intake Protocol 中对身份接入路径的过时假设。

## 2. 授权来源与范围

Owner 已明确授权对照 Infra / idevance-http-client 真实契约审计，并修正 DEV-TASK-096、099 留下的身份接入假设。本 Task 将该授权收敛为只读源码核验与设计/文档修正。

允许：读取公开仓库文档、源码、配置模板和协议记录；对照身份签发、Audience Grant、共享客户端、AI-PM inbound verifier / middleware；修订设计语义说明、协议门禁和治理记录。

禁止：读取或请求真实凭据、secret、私钥或部署环境；runtime probe、真实 token mint、真实 API 调用或部署状态探测；修改代码、测试、数据库/schema/migration、token claims、API、运行配置、bootstrap seed 或 audience grant；创建实现 Task、PR、合并、发布或部署。

## 3. 关键结论

1. LMMS 已有 service identity：owner-specific bootstrap token → token-service → 精确 owner→audience grant 检查 → 短期 service-JWT。当前 token TTL 3600 秒，grant 缺失/禁用时 fail-closed。
2. 内部调用使用 `idevance_common_jwt::ServiceJwtCache` 与 `idevance_common_http::ResilientClient`；`idevance_http_client` 的 client_credentials SDK 是不同路径。
3. AI-PM 已有共享 JWKS 验签基础并使用 ServiceJwtCache 做出站 file-service 调用；但通用 inbound principal resolver 对 service token 返回 `IAM_PERM_3003`。当前未证明有 Candidate Handoff 专用接收边界。
4. Infra 现有授权矩阵未列出 Goal-chat→AI-PM；实际部署是否已注册 Goal-chat owner / grant 未核验。
5. D-01 Owner semantic decision 保持有效；其条件收敛为复用既有 Infra 机制所需的 owner provisioning、精确 audience grant、AI-PM narrow inbound boundary 与部署凭据交付/撤销核验。

## 4. 验收条件

- [x] Infra service-JWT 签发、bootstrap owner 与 audience grant 机制已核验。
- [x] 内部 common-jwt/common-http 与 idevance-http-client client_credentials 机制已区分。
- [x] AI-PM outbound service-JWT 使用与 inbound service-token rejection 语义已核验。
- [x] 未将 Goal-chat→AI-PM grant 或 AI-PM Candidate Handoff inbound acceptance 写成已存在。
- [x] DEV-TASK-099 Owner decisions 保持原样；只澄清 D-01 技术接入条件。
- [x] 设计补遗和 Candidate Intake Protocol Draft 0.2.3 已更新。
- [x] Task Register、状态看板和证据归档已更新。
- [x] 未访问凭据、未做 runtime probe/测试、未修改代码/schema/API/config/grant、未创建 PR/merge/release/deployment。

## 5. 结果与审查

- 证据报告：[LMMS Service Identity 集成核验与 Candidate Intake 修正审计](../../../result/DEV-TASK-100/LMMS-Service-Identity集成核验与Candidate-Intake修正审计-2026-12-21.md)。
- 设计补遗：[Infra 集成核验补遗 V0.2](../../设计/HCI-01-Goal-chat-Service-Identity与Delegated-Authorization-Infra集成核验补遗-V0.2.md)。
- 协议：[Candidate Intake Protocol Draft 0.2.3](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md)。
- 审查结论：PASS WITH CONDITIONS；同一设计控制会话内协调审查，不是独立 reviewer review。

## 6. 状态日志

| 日期 | 状态变化 | 原因 | Actor |
|---|---|---|---|
| 2026-12-21 | Proposed → In Progress → Completed | Owner 已授权只读核验与设计文档修正；证据、补遗、协议和治理索引完成并回读核验。 | Team Lead under Owner authorization |

## 7. 完成结论

**Completed · AI-approved with conditions.** 本 Task 仅完成源码证据核验与设计/协议文字修正。Candidate Intake 仍 **NOT ACTIVATED / NOT IMPLEMENTATION-READY**。不授权实现、测试执行、配置变更、凭据操作、PR、合并、发布或部署。
