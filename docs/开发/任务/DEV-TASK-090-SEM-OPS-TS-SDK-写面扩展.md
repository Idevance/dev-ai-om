# DEV-TASK-090 — `@cognivance-sem/ops-client` 写面扩展（T3）

- Task ID: `DEV-TASK-090`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: IMPLEMENTATION + VALIDATION（TS SDK）
- Status: **提议中（Proposed）——待 Owner 激活**；激活前置：DEV-TASK-088 定稿（可与 DEV-TASK-089 并行）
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

- [ ] A1 — 方法集与 OpenAPI 端点一一对应（schema-diff 断言），字段类型由 Schema 生成或逐字段对照。
- [ ] A2 — 每个 problem type 有类型化错误断言；SDK 无任何自动重试/缓存/令牌存储路径。
- [ ] A3 — 构建干净（ESM + d.ts + tree-shakeable exports）；既有读面测试全绿。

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
