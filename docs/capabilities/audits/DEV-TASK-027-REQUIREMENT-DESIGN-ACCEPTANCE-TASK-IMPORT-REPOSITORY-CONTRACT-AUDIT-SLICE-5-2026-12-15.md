# DEV-TASK-027 — Requirements / Design / Acceptance / Task / Import / Repository 契约对照（Slice 5）

- 日期：2026-12-15
- 状态：**PARTIAL — 已完成指定 API 家族的路由与代表性请求/响应对照；非全量 DTO 验收**
- 授权：沿用 DEV-TASK-027 现有授权；实施仓库只读，仅允许在 `dev-ai-om` 写审计文档与进度登记。

## 1. 固定基线

| 仓库 | 固定 commit |
|---|---|
| `Idevance/ai-pm` | `44bd2be64838032f409708d817d80c7959c0ded3` |
| `Idevance/ai-pm-frontend` | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` |

没有追随任一实施仓库的远端新提交。

## 2. 方法与边界

静态检查前端 API 类型/调用、后端 Axum 路由/handler 和请求结构；对照 method/path、请求字段、响应包装与状态码。没有运行 build、typecheck、tests、CI、HTTP、服务、数据库或 runtime。没有遍历所有页面调用点，也没有检查全部应用层/SQL 投影字段。PASS 仅表示列出的源码面一致。

## 3. Requirement

前端 `requirements.ts` 的新生命周期路由与后端 `pm_requirements.rs` 对应：项目列表 `{items}`、创建 `{requirement}`、详情 `{requirement,revisions,confirmations}`、草稿创建/更新 `{revision}`、submit/reject `{revision}`、confirm `{requirement,criteria_drift}`；路径和主要包装 **MATCH**。

确认请求包含 `expected_content_hash`，以及可选 `expected_current_revision_id` / `expected_row_revision`；但本 slice 未展开 `CreateRequirementRequest`、`DraftRevisionRequest`、`ConfirmRevisionRequest` 的完整字段定义和所有 serde 默认行为，字段级结论为 **PARTIAL**。前端另有旧 `pm.ts` 的 `createRevision` / `approveRevision` 仍指向旧路由，属于 Slice 3 已记录的遗留导出；是否有运行时调用仍 **NOT VERIFIED**。

## 4. Design / ADR

- 设计列表/详情、创建、修订创建/更新/提交、需求关联列表/新增/删除、finding 列表/新增/关闭、审批请求/裁决、ADR 与 implementation-baseline 代表性路由均在前后端找到对应定义。
- 前端主要响应包装与 handler 输出一致：`{items}`、`{revision}`、`{finding}`、`{approval}`，以及 detail 裸对象。
- **CONFIRMED DRIFT — unlink design requirement response**：前端 `unlinkDesignRequirement` 将 DELETE 声明为 `http.delete<{ removed: boolean }>`；后端 `unlink_requirement` 明确返回 HTTP **204 No Content**。路径和 method 一致，响应体契约不一致。调用方若尝试读取 `removed`，类型承诺没有服务端 wire 依据。
- ADR/Design 的复杂 revision、approval、baseline 投影仍有字段未逐项核对；不能据代表性字段相符宣称完整 DTO parity。

## 5. Acceptance

前端 `GET /v1/pm/acceptance-overview?project_id=` 与后端同一路由一致；前端 `AcceptanceOverview` 顶层结构为 `project_id/counts/tasks/total`。三个 task 级读面 `review-findings`、`criterion-verdicts`、`review-approvals` 后端返回 `{task_id,project_id,items,total}`。

本 slice 未获取并逐字段比较 `pm_application::AcceptanceOverview`、其 task/count 子结构以及 delivery manifest view 的所有字段；Acceptance 字段矩阵 **PARTIAL**。前端 `/tasks/{id}/delivery` 的后端路由归属需在后续核对 delivery router，不在本报告标记为缺失。

## 6. Task

- 前端 `tasks.ts` 的 `GET /tasks/{id}/revisions` 对应后端 `{items,stale_active_runs}`。
- 前端 `POST /projects/{id}/tasks/mark-ready` 对应后端 `{result: outcome}`。
- Task detail、schedule PATCH、manual completion transition、项目 dependency graph 与 execution readiness 在固定后端路由中可见；但本 slice 未逐项对照其前端主入口及字段，因此仅作 surface inventory。
- 前端 `listTaskDependencies(taskId)` 使用 `GET /tasks/{id}/dependencies`，需结合独立 `task_dependencies` router 与前端页面调用核对；本 slice 不据局部 `pm_tasks.rs` 路由表推断缺失。
- Task 创建/更新由 `pm.ts` 导出；写入 handler 有 human decision gate。此处只核对请求/响应代表面，不评估运行时授权。

## 7. Import

Start/list/detail/cancel/terminate/apply/proposals 路径与固定后端 `pm_imports::router` 对应。Start 的 `repository_ids`、`idempotency_key` 与后端 `StartBody` 一致；后端额外强制 `repository_ids` 非空，前端注释也表达非空约束。Cancel 不传 body 合法，后端接受 optional body。

**ERROR ENVELOPE DRIFT**：Import handler 的领域错误返回 `{error: "..."}`（某些情况附 `detail`），而通用 `@digua/http` / 业务端点文档主要按 `{message}` 描述。Slice 3 已确认 HTTP 层保留原始 `HttpError.data`，因此不能声称原始信息被完全丢失；但标准 message 翻译/展示路径不能假定覆盖 Import 的 error-only 响应。该项是错误呈现契约差异，不是路由不匹配。

## 8. Repository

列表/创建/更新/删除、SSH key 列表/创建/导入/绑定/重命名/吊销代表性路径均可在前后端找到对应。Repository delete 的前端期望 `{id}`，后端实际返回 HTTP 200 `{id}`，**MATCH**。后端 Repository 错误通常为 `{message}`，少数带 `error`、`report_id` 等附加字段；前端客户端保留 raw data，但标准文案仍主要由 message 驱动。

Repository 的所有 request DTO 字段（尤其 revision CAS、SSH key 创建参数、verify/analyze 输入）未全部逐项比较，整体 **PARTIAL**。

## 9. 汇总矩阵

| API 家族 | 路由 / 主要请求 | 响应 / 字段 | 结论 |
|---|---|---|---|
| Requirement 新生命周期 | MATCH | 主要包装 MATCH；请求 DTO 全字段未展开 | PARTIAL |
| Requirement 旧导出 | 指向旧路由 | 与当前生命周期不一致 | DRIFT（Slice 3 已记录） |
| Design / ADR | 代表性路由 MATCH | 发现 unlink 204 vs body 声明 | PARTIAL + 1 项确认 DRIFT |
| Acceptance | 代表性路由 MATCH | 聚合子结构未逐字段展开 | PARTIAL |
| Task | 代表性路由可定位 | 多个前端/后端 DTO 未全量配对 | PARTIAL |
| Import | 路由与请求主要字段 MATCH | error-only vs message envelope | PARTIAL / error-envelope DRIFT |
| Repository | 代表性路由 MATCH | delete response MATCH；错误扩展字段 | PARTIAL |

## 10. 证据定位（固定 blob SHA + 行号）

### Frontend（commit `26a0d913`）
- `src/api/requirements.ts` — `9758010b9a21c8bfe6dae179f7ed905ef37b5a52`：DTO 与请求 L42–196；新生命周期调用 L198–289；旧接口另见 `src/api/pm.ts`。
- `src/api/designs.ts` — `cb37212b86af656bc02482543646e701d9526c54`：Design/ADR DTO L22–209；读/写调用 L310–633；unlink 声明约 L503。
- `src/api/acceptance.ts` — `0cd43ce7efac58edb489de51810670eed9787521`：Overview / delivery DTO 与调用 L11–102。
- `src/api/tasks.ts` — `362406f37a3d39c5ebc945e3c0ed5bc1315ec1cf`：依赖、仓库绑定、mark-ready、revision DTO/调用 L18–132。
- `src/api/imports.ts` — `f48fc58802ccd82d0cc9443d41ca0aee56157fb8`：Import DTO/调用 L1–82。
- `src/api/repositories.ts` — `b472a7e8af06d547bbcc7ab4b71771bb3976a32d`：Repository / SSH key 调用 L16–119。
- `src/api/pm.ts` — `a73ca57210b5a0e1c3703a4bc1ae9a63135e6d27`：旧 Requirement 写导出 L88–111；Task create/update L113–151。
- `src/api/base/client.ts` — `a77af68055bad44da105d1cb497530f7bde181dd`：`@digua/http` 错误翻译配置 L24–47。

### AI-PM（commit `44bd2be6`）
- `apps/pm-api/src/pm_requirements.rs` — `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6`：Requirement handlers L51–235；router L510–584。
- `apps/pm-api/src/pm_designs.rs` — `b2200812ab57db6639b8ada1d3ae724640cebbaa`：Design handlers L80–347；router L689–789；unlink 204 L214–231。
- `apps/pm-api/src/pm_acceptance.rs` — `04054bb63874f4c05c69df2085b45e7fd30d6fc2`：Acceptance router/handlers L28–115。
- `apps/pm-api/src/pm_tasks.rs` — `0659da26d229a13a4b9d6b592a52a59d5cce5e01`：Task routes/handlers L21–186。
- `apps/pm-api/src/pm_writes.rs` — `d4621c011e431d8cd61702d9430e9937ae58cc6f`：Task create/update/mark-ready L182–255。
- `apps/pm-api/src/pm_imports.rs` — `b65edf9898ea897659b03914e75cb7770214eaa3`：router/error mapping L26–128；Start/Cancel body 与 handler L167–255。
- `apps/pm-api/src/pm_repositories.rs` — `90ca2e0c85dfd145bd5dfd18f7079d471499bdb1`：router/error mapping L33–190；delete response L258–290。
- `apps/pm-api/src/issue_risk.rs` — `82d6c45c98d45c173c635feda862521c71a0180e`：Issue/Risk/Blocker 路由、请求结构与人工门 L46–140；本 slice 未找到前端同族完整映射。

## 11. 结论与后续边界

本 slice 新确认一项明确的 Design unlink 响应契约漂移（前端 body 型 vs 后端 204）；Import 错误体采用 error-only 领域 envelope，与通用 message-only 客户端路径不同。Repository delete 的响应则核对一致。Requirement 新生命周期与旧 `pm.ts` 导出并存，后者是否仍被调用未验证。

本 slice 不构成完整 REST/SDK acceptance。下一步应针对前述已确认 drift 做只读调用点影响检查，并补齐 Issue/Risk 前端映射、Acceptance/Task 应用层聚合 DTO、Requirement/Design/Repository 写请求的 serde required/null/default 矩阵。DEV-TASK-027 保持 **In Progress / Authorized**；无实施修复授权。
