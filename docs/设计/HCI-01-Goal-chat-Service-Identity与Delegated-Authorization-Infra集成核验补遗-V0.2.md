# HCI-01 Goal-chat Service Identity 与 Delegated Authorization — Infra 集成核验补遗 V0.2

- 日期：2026-12-21
- 关联：DEV-TASK-096、DEV-TASK-099、DEV-TASK-100
- 状态：**DESIGN CORRECTION — AI-APPROVED WITH CONDITIONS / NOT IMPLEMENTATION-READY**
- 原设计：`HCI-01-Goal-chat-Service-Identity与Delegated-Authorization设计-V0.1.md`

## 1. 修订目的

本补遗根据 Infra 与 AI-PM 当前源码，澄清 V0.1 对 LMMS service identity 的复用路径。DEV-TASK-099 已登记的 Owner semantic decisions 不被撤销或重开；本补遗只更新技术接入证据和剩余门禁的表述。

## 2. 已核验的 Infra 能力

1. LMMS token-service 通过服务 owner 的 bootstrap token 签发短期 service-JWT。签发前检查 bootstrap token active / unexpired，并检查精确 owner→audience grant；缺少或禁用 grant 时 fail-closed。
2. 当前签发 token TTL 为 3600 秒；claims 包含 `iss=token-service`、canonical owner `sub`、目标 `aud`、`tid`、`iat`、`exp`、`roles=[service]` 和 `purpose=service`。
3. Bootstrap Token 与 Audience Grant 是不同控制面对象。服务 owner 可通过部署期 JSON seed 建立；新增 owner→audience grant 需经受控管理面配置和审计。
4. Rust 内部服务调用使用 `idevance_common_http::ResilientClient`；`idevance_common_jwt::ServiceJwtCache` 获取、缓存和刷新 service-JWT。它不负责 bootstrap secret 的创建或轮换。
5. `idevance_http_client` 是 client_credentials 体系的共享 HTTP SDK，不能等同于内部 bootstrap-token→service-JWT 路径。

## 3. AI-PM 接收端核验

AI-PM master `82529535f1356e0e9e5e7954f738a1336a89ca5c` 已有 LMMS JWKS 验签基础，并在出站 file-service 调用中复用 ServiceJwtCache。其通用 inbound bearer middleware 会解析 service identity，但后续 `resolve_principal` 明确拒绝 service token（`IAM_PERM_3003`）。因此：
- 可复用现有 JWKS/signature verification 基础；
- 不能宣称 AI-PM 当前已接受 Goal-chat service-JWT；
- 必须新增/设计专用 Candidate Handoff narrow boundary，验证精确 issuer、audience、caller owner、purpose、tenant 和 token validity；
- 不得全局放宽通用 business REST。

## 4. 修正后的接入路径

```text
Goal-chat service owner
  └─ platform bootstrap provisioning
       └─ owner-specific bootstrap credential
            └─ token-service checks owner → ai-pm audience grant
                 └─ short-lived service-JWT (aud=ai-pm)
                      └─ AI-PM dedicated Candidate Handoff boundary
                           └─ AI-PM one-time delegated grant checks
                                └─ durable Candidate Handoff receipt
```

- Goal-chat 必须是独立 service owner，不得复用 AI-PM 当前部署所配置的 owner 或 bootstrap credential。AI-PM 源码默认 owner 为 `pm-api`，但支持 `SERVICE_BOOTSTRAP_OWNER` 覆盖；Infra 集成指南部署示例使用 `ai-pm`，实际部署 owner 未在本次只读审计中核验。
- 平台管理员必须为精确 Goal-chat owner 配置 `goal-chat → ai-pm` audience grant；本次未检查部署数据，不能声称该 grant 已配置。
- Goal-chat 使用既有 LMMS service-JWT 能力；物理阶段再确定调用端具体 crate/API，不自建第二套 issuer/token 系统。
- Service-JWT 只证明 workload caller；它不代表 human consent，也不替代 AI-PM 的 one-time delegated grant。

## 5. 对 Owner 决策与原设计的影响

- D-01 原决定“有条件接受 LMMS service JWT 作为 Goal-chat workload identity”保持有效。
- 过去列出的 issuer、rotation、credential delivery 不是要求 Goal-chat 自建新身份机制；它们收敛为既有 Infra 机制的接入/部署核验。
- 新增明确前置条件：Goal-chat owner provisioning、精确 owner→ai-pm audience grant、AI-PM narrow inbound acceptance boundary、专属 bootstrap secret 的安全交付与撤销流程。
- DEV-TASK-099 的 D-02/D-03/D-04/D-06/C-01/SEL-01 均不变。Product fail-closed、grant TTL、receipt retention、revocation linearization 和 physical contract 仍未解决。

## 6. 仍未证明的事项

- 实际部署中 Goal-chat owner 是否已注册；
- 实际管理面中 `goal-chat → ai-pm` grant 是否 active；
- Goal-chat secret 的具体部署交付/轮换/撤销 runbook；
- AI-PM 专用 inbound route / middleware / authorization implementation；
- Product identity/authorization operation；
- Grant TTL、幂等恢复窗口、撤销与受理并发线性化、wire schema 和 storage transaction。

## 7. 结论

Infra 既有 service identity 足以作为 Goal-chat workload identity 的推荐接入基础；不需要另造 issuer。当前尚缺具体 owner/grant provisioning 证据和 AI-PM 专用接收边界，因此本补遗不宣称 Candidate Intake 已启用或 implementation-ready。

**PASS WITH CONDITIONS。** 本补遗不授权实现、测试执行、配置变更、凭据操作、PR、合并、发布或部署。

## DEV-TASK-101 部署边界后续决策（2026-12-21）

Owner 后续确认 Goal-chat 1.0 Alpha 是 AI-PM 内部独立领域模块，不是独立微服务。因此本补遗记录的 Goal-chat owner provisioning、`goal-chat → ai-pm` audience grant 和 AI-PM service-token narrow inbound boundary **不再是 Alpha 的启用门禁**。它们保留为未来可能拆分服务时的基础设施参考。

用户明确授权、trusted human identity、精确 OwnerScope 资格、handoff/content binding、防重放、幂等和审计仍然必须；物理契约应为进程内调用选择最简单且安全等价的机制。规范性当前决策见 [DEV-TASK-101 补遗](HCI-01-Goal-chat内部模块部署边界决策补遗-V0.1.md) 和 [Candidate Intake Protocol Draft 0.2.4](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md)。
