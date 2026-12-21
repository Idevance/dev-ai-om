# DEV-TASK-100 — LMMS Service Identity 集成核验与 Candidate Intake 修正审计

- 日期：2026-12-21
- 结论：**PASS WITH CONDITIONS — design correction supported by source evidence**
- AI-PM 精确 master HEAD：`82529535f1356e0e9e5e7954f738a1336a89ca5c`

## 1. 核验基线

### Infra source evidence

| 文件 | Blob SHA |
|---|---|
| `docs-site/platform-user-guide/05-service-authentication.md` | `0e31d1db78233242ea719c2ea8dfb09555bea17d` |
| `docs-site/platform-user-guide/11-ai-pm-integration.md` | `dd1c1b46aa76f6298741bc0000af9f2883499d01` |
| `services/token-service/src/routes/service_jwt.rs` | `4471b2c01c5d39441ff33b248c961cd8eea4af08` |
| `libs/common-jwt/src/lib.rs` | `d1d42a4d278458e3ba86bff86c9c97c8a87d6100` |
| `libs/common-jwt/src/service_jwt.rs` | `230a24e8c12dd63e3ef006e40fee3dfee5a51420` |
| `libs/common-http/src/lib.rs` | `86a2d7a1b1fb9515a86124f8f7cb59464c12dea9` |
| `libs/common-http/src/resilient.rs` | `863491eaffcd1c12730cb925d1efc8c128847e1b` |
| `sdk/rust/idevance-http-client/src/lib.rs` | `3adf6164c9ae54c43dc812c85f1cc53ff24febd5` |
| `sdk/rust/idevance-http-client/src/client.rs` | `94374f9c87f82acb0f1092353348673d8a054f83` |
| `sdk/rust/idevance-http-client/src/fetcher.rs` | `1d89646560349005ffa85a149bd979cbe5b061b2` |

### AI-PM source evidence

| 文件 | Blob SHA |
|---|---|
| `apps/pm-api/src/auth.rs` | `ddb8348655d720be34d44ab36175d26c77123e10` |
| `apps/pm-api/src/files.rs` | `7f5615918f26abc9b6118e5b0bf5b6c71ff6b1d4` |
| `apps/pm-api/src/main.rs` | `f5177f84ae7d831549f083800be89000f2db5268` |
| `crates/pm-infrastructure/src/bootstrap_token.rs` | `a4fe3812096570e08b190356f7380af5da8671c3` |
| `Cargo.toml` | `2b65db8e2478305a3199be0f97760e7122753d6f` |

## 2. 已证实事实

1. LMMS token-service 使用每个服务 owner 自己的 bootstrap token 签发短期 service-JWT。签发流程验证 token active / unexpired，再执行精确 owner→audience grant 检查；无 grant 或 disabled grant fail-closed。当前 TTL 为 3600 秒，claims 包含 `iss=token-service`、canonical owner `sub`、目标 `aud`、`tid`、`iat`、`exp`、`roles=[service]`、`purpose=service`。
2. Bootstrap owner/token provisioning 与 Audience Grant provisioning 是不同控制面操作。新服务 owner 可通过部署期 JSON seed 建立；新增 owner→audience grant 必须通过受控管理面配置并留下审计记录。Infra 文档列出的当前矩阵含 ai-pm 的若干出站 grant，但未列出 Goal-chat→AI-PM。
3. 内部 Rust 调用路径使用 `idevance_common_jwt::ServiceJwtCache` 获取、缓存、刷新 service-JWT；`idevance_common_http::ResilientClient` 提供内部 HTTP 韧性调用。ServiceJwtCache 管理短期 JWT cache，不负责 bootstrap secret 创建/轮换。
4. `idevance_http_client` 源码使用 `client_credentials` grant type、client_id/client_secret 和独立 token cache；它不能被描述为内部 bootstrap-token→service-JWT 路径的等价实现。
5. AI-PM 已复用 LMMS 出站 service-JWT：`pm-api` 从 `SERVICE_BOOTSTRAP_FILE` 读取 owner token，默认 owner 为 `pm-api`，但可由 `SERVICE_BOOTSTRAP_OWNER` 覆盖；Infra 集成指南的部署示例使用 owner `ai-pm`。本次只读证据证明 AI-PM 具备按配置 owner 读取 bootstrap token 并通过 `digua_common_jwt::ServiceJwtCache` 获取 `aud=file-service` token 的能力，不能推断当前部署实际配置值。
6. AI-PM inbound 已有 JWKS 验签基础：`require_bearer` 调用共享 `verify_token` 并解析 `tid/sub/roles/aud/purpose` 等 claims。但 `resolve_principal` 对 `roles` 含 `service` 的身份明确返回 `IAM_PERM_3003`，拒绝通用 business endpoints。未发现 Candidate Handoff 专用 inbound route/middleware 或 Goal-chat caller/audience allowlist。因此，已有共享验签基础不等于当前已接受 Goal-chat service-JWT。
7. AI-PM 源码默认 bootstrap owner 是 `pm-api`，但支持 `SERVICE_BOOTSTRAP_OWNER` 覆盖；Infra 集成指南部署示例使用 owner `ai-pm`，因此实际部署 owner 不能仅凭默认值推断。无论 AI-PM 实际 owner 采用哪个配置，Goal-chat 都需要独立 service owner，不能复用 AI-PM bootstrap credential；还需管理员配置精确 `goal-chat → ai-pm` audience grant，实际部署是否已配置未被本次只读审计证明。
8. D-01 Owner semantic decision 无需撤销：复用 LMMS service identity 的方向已被有条件接受。旧条件中的 issuer/registration/rotation/credential delivery 应改写为既有 Infra 机制的接入与部署核验，而非 Goal-chat 自建第二套身份系统。

## 3. 修正后的最小接入路径

- Goal-chat 作为独立 service owner 注册到 LMMS 既有 bootstrap 机制，并由部署侧安全持有 owner-specific bootstrap credential。
- 平台管理员为精确 caller owner 配置 `goal-chat → ai-pm` audience grant；无 grant 时维持 fail-closed。
- Goal-chat 使用既有 LMMS service-JWT 获取能力取得 `aud=ai-pm` 的短期 token；具体 crate/API 选择留给物理契约阶段，不在本次冻结。
- AI-PM 在专用 Candidate Handoff boundary 验证 issuer、签名、精确 audience、service purpose、caller owner、tenant 和 token validity；不得全局放宽通用 business REST。
- 通过 workload authentication 后，AI-PM 仍须执行 DEV-TASK-099 已接受的 one-time delegated grant：human delegator、精确 OwnerScope、Goal-chat instance、handoff_id、package fingerprint、submit operation、当前资格、撤销/失效和 durable idempotent acceptance。
- LMMS service-JWT 只证明 workload caller，不证明 human consent，也不替代 AI-PM delegation grant。

## 4. 对 DEV-TASK-096 / 099 的影响

- DEV-TASK-096 的复用 LMMS service-JWT 方向正确；其遗漏是没有把 Infra owner/bootstrap provisioning、audience-grant provisioning 与 AI-PM inbound narrow acceptance boundary 分层讲清。
- DEV-TASK-099 的 D-01 Owner decision 保持原样，不回写或撤销历史决策。剩余条件收敛为 Goal-chat owner provisioning、精确 owner→ai-pm audience grant、AI-PM narrow inbound verifier/route、专属 bootstrap secret 的安全交付与撤销流程核验。
- D-02/D-03/D-04/D-06/C-01/SEL-01 均不变。Product scope 仍 fail-closed；grant TTL、receipt retention 和撤销线性化仍 TBD；Candidate Handoff receipt 不等于 CUT。

## 5. 剩余门禁

- 实际部署中 Goal-chat owner 是否已注册：未检查部署数据，不能推断。
- 实际管理面中 `goal-chat → ai-pm` grant 是否 active：未检查部署数据，不能推断。
- Goal-chat bootstrap secret 的部署交付、权限保护、轮换和撤销 runbook：平台已有通用机制文档，但 Goal-chat 专属操作尚未建立/核验。
- AI-PM narrow inbound boundary 的具体 route、middleware、issuer/audience/sub/purpose 校验与错误语义：尚未设计/实现。
- Product stable identity / authorization operation：仍是 C-01 gate。
- Grant TTL、receipt/idempotency retention、撤销/受理并发线性化和 wire/physical contract：仍 TBD。

## 6. 结论与限制

**PASS WITH CONDITIONS — design correction supported by source evidence.**

本轮是只读源码核验与设计文档修正，不代表基础设施配置已完成，不代表 AI-PM inbound acceptance 已实现，不代表 Candidate Intake 已启用或 implementation-ready。

未访问凭据；未执行 runtime probe / 测试；未修改代码、测试、schema、token、grant、service config 或部署；未创建 PR、合并、发布或部署。审查为同一设计控制会话内协调审查，不是独立 reviewer review。
