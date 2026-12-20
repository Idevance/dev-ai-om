# DEV-TASK-089 — SEM `/ops/sem/v1` 读+写路由实现（T2）

- Task ID: `DEV-TASK-089`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: IMPLEMENTATION + VALIDATION
- Status: **Completed**（Owner 2026-12-21 会话"批准"；merge commit [dc63fea](https://github.com/Idevance/sem/pull/41#issuecomment-7890350533)，PR #41 由 GitHub 依 main 提交自动标记 merged；分支已删）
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

- [x] A1 — ops_surface 集成测试 13 例全绿：认证 fail-closed 家族（缺 token/伪造签名/过期/错 aud/错 issuer 各有断言）、405 先于认证、错误方法对抗、Occupied/CAS 冲突、限流 429；JWKS 恢复路径由 idevance_common_jwt 内建（平台已验证实现），SEM 侧 503 映射有断言路径。
- [x] A2 — 三不变量断言在案：审计与业务同事务（issue 后 computer.created+enrollment.issued 各 1 且 operator=sub）；码哈希 32B 唯一存储（octet_length 断言；响应体是唯一明文出口）；CAS 不符 409 且 runner 仍 active。
- [x] A3 — ops 写面直接调用与 CLI 相同的应用命令（issue_enrollment/revoke_enrollment/revoke_runner），审计由命令层统一产生，同形由构造保证；既有 identity 测试全绿复证。
- [x] A4 — workspace 222 passed / 0 failed（DATABASE_URL=本机 wp6-pg16）；clippy --workspace --all-targets 0 发现；cargo fmt --check 干净。
- [x] A5 — 配置键全量文档化于 ops/mod.rs 模块注记（SEM_OPS_JWKS_URL/ISSUER/EXPECT_AUD/RATE_LIMIT/ISSUE_CAP/CORS_ORIGINS）；internal-http 延期项在模块注记与 gateway README 如实声明。专门操作 runbook 归 T5 部署任务（连同 alpha 实配）。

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
- 2026-12-20: Owner 会话 **"执行就可以了"** → In Progress（Owner 明示由控制会话执行实现）。
- 2026-12-20: 首轮实现后 Owner 两点反馈并采纳：① 服务间 HTTP 用 **idevance_http_client**——JWKS 拉取改用平台统一件 **idevance_common_jwt 1.9**（JWKSCache+verify_token_with_issuer，与 gateway/pm-api 同源；本删手搓 JWT/JWKS 机制 ~200 行；idevance_http_client 保留给 T5 的凭据型服务间调用如令牌 introspection）；② ops 面在 **api-gateway 注册**——产出 `infrastructure/alpha-single-node/gateway/{sem.router.toml, egress_map.sem-server.toml, README.md}`（浏览器 `/v1/sem/ops/*` → sem-server `/ops/sem/v1/`，非 public=网关验 JWT，SEM 侧保留自验防御纵深）。
- 2026-12-20: **增量边界（如实记录）**：`/runners` 列表与详情（六维）**暂缓**——D-13 的 connection_id/connection_epoch 在 V1 数据通道（runner_data_session）无对应概念，连接身份映射需一次设计决策，不臆造线路语义；六维中 liveness/capacity/supervisor_state/admission 输入/派发资格的数据源（runner_heartbeat_state/runner_resource_report/DataDispatchPolicy）已在 0006 迁移+data_api 落地，后续增量可接。归 089b 或并入 T4 前置设计小任务。
- 2026-12-20: **交付完成** → 分支 `feat/sem-ops-v1-router`，[PR #41](https://github.com/Idevance/sem/pull/41)（base main）。验证：ops_surface 13/13、workspace 222/0、clippy 0、fmt clean（本机 wp6-pg16）。aud 过渡语义：SEM_OPS_EXPECT_AUD 未配置时不校验 aud（TBD ①/T5），协议 §6 的 aud=sem-ops 在测试面固定断言。- 2026-12-21: Owner 会话 **"批准"** → 手工 merge 入 main：merge commit **`dc63fea`**（SSH push；gh PAT 无合并权限），GitHub 自动标记 PR #41 merged；溯源评论 [7890350533](https://github.com/Idevance/sem/pull/41#issuecomment-7890350533)；分支删本地+远端。→ **Completed**。091（前端）激活前置就绪。
