# DEV-TASK-090 — `@cognivance-sem/ops-client` 写面扩展（T3）

- Task ID: `DEV-TASK-090`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: IMPLEMENTATION + VALIDATION（TS SDK）
- Status: **Completed**（Owner 2026-12-21 会话"批准"；merge commit [cdfc520](https://github.com/Idevance/sem/pull/42#issuecomment-7890382626)；分支已删）
- Last Updated: `2026-12-20`
- Owner: Idevance Owner / Project Control Session
- Related design: D-14（SDK 设计，D-15 伴随指针已挂）、D-15 §2/§6；协议 `IVP-SEM-OPS-001`
- Source baseline: `Idevance/sem` `origin/main` `8f2b6cd`（`sdks/typescript/ops-client/` 已有脚手架）

## 1. Objective

为 ops-client SDK 增补写面方法与类型，使前端（T4）可以 transport-only 地调用 8 个端点；类型与错误模型严格镜像 088 定稿的 OpenAPI/Schema。

## 2. Scope

- 新增方法：`issueEnrollment`、`revokeEnrollmentCode`、`revokeRunner`、`listComputers`、`getComputerAudit`；既有读方法签名核对。
- 类型：请求/响应/审计事件类型；问题类型化的 `SemOpsError` 子类覆盖全部 problem type（401/403/404/409/422/429+Retry-After/500/503）。
- 硬规则（D-14，不变）：零运行时依赖、平台 `fetch`、不获取/存储/刷新/解释令牌（`TokenProvider` 注入）、不自动重试、不缓存、不坍缩状态维度、不引入任何业务概念类型。
- 测试：Node ≥18 单测；以 088 的 OpenAPI/Schema 做镜像校验（类型↔schema 一致性断言）；429/5xx 类型化上抛断言。

## 3. Non-goals

- 不发布到任何 registry（发布按 sem AGENTS 规则 1 另行授权）；不做前端页面（T4）；不改 D-14 硬规则。

## 4. Acceptance criteria

- [x] A1 — 五方法与 OpenAPI draft.2 端点一一对应（路径/方法/查询/体），类型逐字段对照 sem-ops-v1.schema.yaml（ComputerSummary/AuditEvent/IssueEnrollmentResult/RevocationResult/RunnerRevocationResult）。
- [x] A2 — 401/403/404/409/422/429(+Retry-After)/5xx 全类型化断言；5xx 单次调用断言（不重试）；无缓存/令牌存储路径（构造签名保持 TokenProvider 注入）。
- [x] A3 — tsc --noEmit + dist 构建干净（ESM+d.ts）；vitest 24/24（含既有 16 例读面全绿 + 新增 8 例写面）。

## 5. Dependencies and risks

- 依赖：DEV-TASK-088 定稿。
- Risks：与 T2 并行时的行为差异——以 088 Schema 为唯一契约源，冲突回 088 处理，不得 SDK 侧私自加字段。

## 6. Inputs / 上下文包

- `Idevance/sem` @ 088 定稿后主线：`sdks/typescript/ops-client/`（现有实现与测试）、088 产出的 OpenAPI/JSON Schema、D-14 全文。
- 仓库门禁：sem AGENTS.md（凭据不落仓库等）。

## 7. Authorization boundary

- 仅 `sdks/typescript/ops-client/` 内文件与相关文档；分支建议 `feat/ops-client-write-surface`；合并须 Owner 批准；不发布 registry。

## 8. Evidence requirements

- 源 SHA、构建/测试输出、schema 一致性断言清单、exports 截图（文本）。

## 9. Status log

- 2026-12-20: Created as **Proposed**（T3；可与 T2 并行，契约源=088 定稿）。
- 2026-12-20: Owner **"执行就可以了"** → In Progress；分支 `feat/ops-client-write-surface`。
- 2026-12-20: **交付完成** → [PR #42](https://github.com/Idevance/sem/pull/42)。五方法+两类型化错误（409/422）；协议 §5.4 一次性码纪律入 JSDoc；客户端预检（ttl 60–3600/必填规则/UUID 形状）零网络 IO（测试断言）。验证：vitest 24/24、tsc --noEmit + dist 构建干净。不发布 registry（AGENTS 规则 1）。- 2026-12-21: 首轮 CI `ops contract artifacts` 红——主线 OpenAPI（088 引入）`RunnerRevocationResult.replay` description 在 flow 映射内含未引逗号截断标量（redocly struct 规则）；随车修复（ff227a7）后 CI 7/7 pass（runs 50650601694 / 50650594091 / 50650601682）。**教训：schema 编辑后必须重跑 redocly 口径校验，PyYAML 解析通过不等于 redocly 通过。**
- 2026-12-21: Owner 会话 **"批准"** → 手工 merge 入 main：merge commit **`cdfc520`**（SSH push），PR #42 merged；溯源评论 [7890382626](https://github.com/Idevance/sem/pull/42#issuecomment-7890382626)；分支删本地+远端。→ **Completed**。
