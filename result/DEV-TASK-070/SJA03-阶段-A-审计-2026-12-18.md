# SJA-03 Phase A — HTTP 401 一次性 Service JWT 恢复调用面审计

- 日期：2026-12-18
- 审计模式：只读源码检查
- 源码基线：`Idevance/infra/main@879a267c781fff4a4c4678f64ff36c8047c5b8f1`
- 中央记录基线：`Idevance/dev-ai-om/main@470805b9ec3fa28a8470d685e3de8f0a8355b9ec`
- 结论：**可提出受限的 401-only 一次恢复设计；不得实现通用 401 重试。**

## 1. 审计目标

确定 SJA-03 的恢复原语、认证失败与授权拒绝边界、现有 service-JWT 调用点、POST 重放安全前提，以及与 SJA-01 singleflight / SJA-02 renewal 的交互。

## 2. 固定基线与文件证据

| 文件 | Blob SHA | 审计要点 |
|---|---|---|
| `libs/common-jwt/src/service_jwt.rs` | `7acb20a29d0df74b6c00fe27cd251fa06629215d` | `get()` 命中缓存会直接返回；`refresh()` 无条件 Mint；`mint()` 走 per-key singleflight；后台 loop 也走同一 Mint；缓存参数存于 params |
| `libs/authz/src/verify_aud.rs` | `b29c97652e67b23d31fafb92ea30246d1dc4e328` | 缺 Bearer / JWT 验证失败（签名、aud、expiry）统一 401，且 middleware 在 handler 前 |
| `services/iam-service/src/routes/mod.rs` | `918030273d43e515a457fb3c837c1b849e51432c` | internal-users / membership / migration-state 路由挂载 IAM audience 验证中间件 |
| `services/iam-service/src/routes/internal_users.rs` | `5a94ea9564849cc773dcc688fe4c62aa778dc0a9` | tenant-scope 不匹配返回 403；缺资源 404；DB 错误 500 |
| `services/token-service/src/main.rs` | `6674a5bc707e1c42a7c40e806da375015216a2bd` | user-jwt 与 internal-bootstrap 路由先挂载 JWT 验证 middleware，再挂载 caller allowlist middleware |
| `services/token-service/src/routes/service_jwt.rs` | `bff6e8605f139128469ac768c1f202fc1801e958` | /tokens/service-jwt 是 bootstrap token endpoint，不是本 Task 的 service-JWT downstream recovery |
| `services/token-service/src/routes/user_jwt.rs` | `55409934e603211cc13390b4b714f904c0d9a768` | handler 签发失败返回 500，不自行返回 401 |
| `services/notification-service/src/iam_client.rs` | `c7f71b02c3c32fc820182b58242d308eb52cf581` | 两条 GET 取 service JWT 并调用 IAM：membership bootstrap、legacy by-role/by-dept fallback |
| `services/iam-service/src/service/token_forward.rs` | `45bc21415d4deda5b3c405864f00454a05d48a52` | POST /tokens/user-jwt，使用 aud=token-service 的 service JWT |
| `services/iam-service/src/service/bootstrap/token_steps.rs` | `1747ec033af0e0c8b8b784a2f795e6ab39484631` | GET readiness、POST ensure-grants；后者明确幂等，owner+audience 稳定键 |

另外检查了 `libs/common-http/src/resilient.rs` 与 `retry.rs`：ResilientClient 对 502/503/429 和传输错误按现有幂等策略处理，不将 401 纳入自动重试。

## 3. 关键发现

### F-01 — 直接 refresh 不足以避免迟到 401 的重复 Mint

`refresh(target)` 无条件 Mint。若请求携带 T1，另一个请求或后台续签已将缓存更新为 T2，旧请求稍后收到 T1 的 401，再直接调用 refresh 会不必要地 Mint T3。普通 `get()` 也不够：如果缓存仍是 T1 且未进入 refresh-skew，它会再次返回已被拒绝的 T1。

**建议**：增加条件恢复原语，原子比较缓存是否仍等于被拒绝 token；仅相等时移除该 key 的 token 与 expiry，再调用现有 `get()`。若缓存已是 T2，保留并返回 T2。保留 `params`，使 SJA-02 loop 不受影响。

### F-02 — 已核实的 401 / 403 边界清晰，但 401 本身是通用认证拒绝

`verify_aud_principal_middleware` 在 handler 前执行。缺 token、签名失败、audience 不符、过期均返回 401 / `unauthorized`。IAM tenant scope、Token Service caller allowlist 拒绝是 403。

因此本 Task 可仅按 exact HTTP 401 触发，不解析 body；403 永不刷新。但错误 audience 等配置问题即使 Mint 新 token也不会修复，故重放严格限一次。

### F-03 — 五条直接识别的请求路径及方法分类

1. notification-service → IAM membership bootstrap：GET。
2. notification-service → IAM legacy by-role/by-dept fallback：GET。
3. iam-service → Token Service internal bootstrap readiness：GET。
4. iam-service → Token Service ensure-grants：POST，handler 是明确幂等 ensure；且 401 由前置 middleware 产生。
5. iam-service → Token Service user-jwt issuance：POST；JWT middleware 在 handler 前，caller allowlist 拒绝 403，handler 签发失败 500。仅在 handler-count 测试证明首次 401 不进入 handler时才允许重放。

POST 重放不是基于 HTTP 方法推断安全，而是基于端点认证中间件先于 handler 的源码顺序；ensure-grants 另有幂等保证。任何中间件顺序或端点语义改变都应撤销对应 POST 恢复资格。

### F-04 — SJA-01 singleflight 可复用，不能新建第二套协调器

所有 cache Mint 通过现有 `mint()`。推荐条件失效后调用 `get()`，继续复用现有 per-key singleflight。条件比较与 token/expiry 移除在 cache 写锁内完成；不得持锁跨网络 await。

并发时，迟到 401 若发现缓存已换新，不会清掉新 token；同时到达的 401 失效旧 token 后共享同一次 Mint。不同 key 继续独立。

### F-05 — ResilientClient 不应被改成通用 401 重试层

ResilientClient 不拥有 ServiceJwtCache、audience、请求体重建与端点认证语义。将通用 401 重试放入它会让其他使用者/其他 bearer token 也被重放，超出 SJA-03；通用 HTTP client integration 留在 SJA-06。

## 4. 范围完整性与限制

- 本报告基于固定 main HEAD 的直接源码文件审计，确认以上五条 infra 请求路径。
- GitHub code-search 在本次连接下未返回可用的全仓代码结果，因此本报告**不宣称全仓调用点已穷尽**。
- Phase C 实施前必须在实施分支 exact base 执行 repository-wide 检索（至少 `ServiceJwtCache`、`.get(`、`.get_for_tenant(`、Authorization Bearer construction），逐项归类新增调用点；不在这五条已审计路径内的 consumer 不得自动套用恢复。
- AI-PM / Kellnr 外部消费者、per-tenant cache keys、JWKSCache、bootstrap-token Mint / rotation 均不在 SJA-03 当前范围。
- 中央 `IVP-LMMS-IAM-001` 与 `IVP-LMMS-TOKEN-001` 仍标记为 existing OpenAPI / central behavior review pending。本设计不改变 wire contract；不把源码观察冒充中央协议批准。

## 5. 建议设计与测试要求

推荐候选完整记录于 infra [SJA-03 design spec](https://github.com/Idevance/infra/blob/fb8004af89116a79dbb08d366837b92448b1b012/docs/superpowers/specs/2026-12-18-service-jwt-401-one-time-recovery-design.md) / [Draft PR #77](https://github.com/Idevance/infra/pull/77)。

最低验收包括：条件失效匹配/不匹配；迟到 401；同 key 并发 401 只 Mint 一次；不同 key 独立；后台续签参数保留；401 成功恢复；403 不 Mint/不重放；Mint 失败不重放；第二次 401 终止；POST handler 首次 401 不执行；ensure-grants 副作用一次；请求体/headers 保真；无凭据日志。

所有测试必须使用 mock server / mock router，不连接真实服务；并发测试使用确定性 gate，不依赖任意 sleep 猜测。

## 6. 审计结论

**PASS — 可进入设计评审；不构成实现批准。**

条件：
1. Owner 决定设计 OD-1…OD-8。
2. 设计 review 通过。
3. Phase C 获得单独明确授权。
4. 实施阶段重做全仓调用点检索，并以 exact-head tests 证明 401/403、POST middleware-before-handler、单次重放与迟到 401 竞争行为。
