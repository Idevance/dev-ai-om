# DEV-TASK-089 — SEM `/ops/sem/v1` 读+写路由实现（T2）

- Task ID: `DEV-TASK-089`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: IMPLEMENTATION + VALIDATION
- Status: **提议中（Proposed）——待 Owner 激活**；激活前置：DEV-TASK-088 定稿 + `IVP-SEM-OPS-001` 已批准
- Last Updated: `2026-12-20`
- Owner: Idevance Owner / Project Control Session
- Related design: D-15 §2–§8（定稿版）、D-13 §5–§8；协议 `IVP-SEM-OPS-001`
- Source baseline: `Idevance/sem` `origin/main` `8f2b6cd`（实现分支基于 088 定稿后主线重立）

## 1. Objective

在 sem-server 实现 `/ops/sem/v1` 浏览器运维面：5 读 + 3 写端点、操作员 JWT/JWKS 验证（fail-closed）、限流、RFC 9457 错误、写操作同事务审计——全部复用 CLI 同一应用服务层。

## 2. Scope

- 新增 ops 路由模块（读路由 GET-only、写路由 POST-only，认证前 405 方法守卫），与 `/internal/runner/v1` 完全隔离（不共用 ingress 令牌门）。
- 操作员认证模块：JWKS 拉取与缓存（`SEM_OPS_JWKS_URL`/`SEM_OPS_ISSUER` 配置）、`kid` 轮换、算法白名单（`alg=none` 拒）、`exp`±30s 可配偏斜、`aud="sem-ops"` 精确匹配、scope 逐操作检查、`sub` 非空；JWKS 源不可用 → 503 `sem-ops-auth-source-unavailable`，永不 fail-open。JWT 库选型由 executor 决定并记录理由。
- 写路径：`POST /enrollments`（新 computer / 既有 computer 追加码，active-runner 409）、`POST /enrollments/{id}/revocation`（未消费撤销/已撤销幂等 200/已消费 409）、`POST /computers/{id}/runners/revocation`（CAS，§9 事务语义）——全部调用与 CLI 相同的 application command，审计事件与业务变更同事务（追加失败回滚），`operator = sub`。
- 读路径：`GET /computers`、`GET /computers/{id}/audit`（keyset 游标，limit 默认 100/最大 500）；`GET /health|/runners|/runners/{id}` 按 D-13。
- 限流：每主体令牌桶 + 签发端点更严的每主体签发上限（可配，默认 10/小时）→ 429 + `Retry-After`。
- CORS：显式 origin 白名单配置（无通配）；无 cookie、无重定向。
- 无新迁移（零新表）；不建 TLS。

## 3. Non-goals

- 不动 `/internal/runner/v1` 任何既有路由语义与测试；不改 CLI；不做令牌签发（T5/infra）；无 Idempotency-Key；无 WebSocket/SSE；不部署。

## 4. Acceptance criteria

- [ ] A1 — D-15 §8 十条验收逐条 fixture 证明（含伪造令牌/错误方法/跨源对抗路径、JWKS 恢复路径）。
- [ ] A2 — 审计回滚、一次性码单次出现（响应体唯一；日志扫描无明文码）、CAS 零状态变化三不变量有断言。
- [ ] A3 — CLI 与 ops 写面同命令审计同形（operator 除外）——parity 测试。
- [ ] A4 — 既有全量测试绿（含 runner 身份双边/一致性测试）；workspace clippy + rustfmt 按仓库门禁干净。
- [ ] A5 — 配置样例（`.env` 键位）与 README/操作文档更新；如实标注 internal-http 延期项。

## 5. Dependencies and risks

- 依赖：DEV-TASK-088 定稿 + 协议已批准（激活门禁）。
- Risks：JWT/JWKS 依赖引入（选型记录）；测试用自签测试密钥双亲——`SEM_OPS_*` 未接真 issuer 前不得部署 alpha（T5 才接）；明文 HTTP 残留风险照 D-15 §7 记录。

## 6. Inputs / 上下文包

- 同 DEV-TASK-088 §6 全部 + 088 定稿产物（OpenAPI/Schema/冲突枚举表）。
- 仓库门禁：`Idevance/sem` AGENTS.md（规则 1 凭据、规则 2 TLS 延期、规则 3 边界、协议登记规则）。

## 7. Authorization boundary

- 分支建议 `feat/sem-ops-v1-router`；PR 合并须 Owner 明确批准；禁止修改 runner 身份/数据通道既有行为、迁移、CLI 行为；禁止 `git add -A`。

## 8. Evidence requirements

- 精确源 SHA、测试清单与逐条结果、clippy/fmt 输出、新依赖清单与理由、配置样例；审计三不变量的 fixture 名称。

## 9. Status log

- 2026-12-20: Created as **Proposed**（T2；激活门禁=088 定稿+协议批准）。
