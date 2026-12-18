# DEV-TASK-030 独立安全评审报告（Independent Exact-Head Security Review，2026-12-09）

- Status: **评审完成 — PASS（无未解决 P0/P1 发现）；合并仍需 Owner 明确授权**
- Task: [DEV-TASK-030 — TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure](../dev/tasks/DEV-TASK-030-team-collab-security-boundary-closure.md)
- Review PR: [`Idevance/ai-pm#57`](https://github.com/Idevance/ai-pm/pull/57)（`fix/team-collab-security-boundary-closure` → `feat/team-wide-collaboration-greenfield`，OPEN / 未合并）
- 被评审实现报告: [TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure Report](TEAM-COLLAB-GREENFIELD-002-SECURITY-BOUNDARY-CLOSURE-REPORT-2026-12-09.md)（其结论与声明均按未证实材料对待，逐项对照源码/测试/迁移/路由验证）
- 评审者: 独立执行会话（与实现会话非同一 Agent，满足 Task §9 实现者≠评审者）
- 认知上下文: `docs/cognition/README.md` + `docs/cognition/loading-policy.md` 已加载；权限模型基线 = AI Knowledge and Access Baseline V1.1 + Project Team Ownership Model V1 + Team-wide Collaboration Decision（IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08）；任务范围权威 = Task §2–§4、§7

## 1. Preflight（Task 交接单前置核验）

| 项 | 要求 | 实测 | 结果 |
|---|---|---|---|
| PR HEAD | `55bc74783afd0b83216860ce86623d8f46313900` | `gh pr view 57` `headRefOid` 与本地 `git rev-parse HEAD`（C:\projects\ai-pm，工作树干净）一致 | ✅ |
| PR base | `f4c566b58ae984db8127e08d4e3b7b60a6552f1a` 前缀 `f4c566b5` | `gh pr view 57` `baseRefOid` = `f4c566b58ae984db8127e08d4e3b7b60a6552f1a` | ✅ |
| 分支 | head `fix/team-collab-security-boundary-closure` → base `feat/team-wide-collaboration-greenfield` | 一致；`MERGEABLE`；无既有 review | ✅ |
| 提交数 | 5 commits，全部在授权范围内 | `78887408`(F1) → `bd333988`(F2) → `312f7515`(F3) → `d163525c`(V1/V2) → `55bc7478`(runbook)；diff 仅触及 14 个文件（src/测试/一迁移/一 runbook），无越权文件 | ✅ |
| PR #55 历史 | 不得改写 | 分支自 `f4c566b5` 顺序前进，`f4c566b5..55bc7478` 之外无变更 | ✅ |

## 2. 方法

1. 以 Task §2–§3 的 finding 定义为权威范围（非实现报告的转述）。
2. 逐 commit 审查真实 diff；对每条修复验证其依赖的底层谓词/鉴权链路：`support::project_visible`、`pm_application::authz::CallerScope`/`project_visibility_predicate`、`require_task_project`、auth 中间件分层（`require_bearer` → `resolve_principal`，routes.rs:628–638）与 SSE query-token 通道（auth.rs:550–674，仅限 `/v1/pm/events/stream`）。
3. 路由清点：docproc 全部 11 条路由、pm_tasks 全部 6 条路由、bootstrap 全部生产调用方、`fixture_team_id` 全工作区调用方（含 `#[cfg(test)]` 归属核验）、MCP 工具表（无 docproc/artifact 读工具）。
4. 独立复跑全部针对性测试（精确 HEAD、专用容器 `aipm-teamwide-test-pg:16437`，运行前清理陈旧进程与遗留 `_sqlx_test_*` 库）。

## 3. F1 — 跨租户审计 SSE 泄露（P0）：**已关闭**

- `stream_handler` 接收 `Option<Extension<AuthedPrincipal>>`，主体缺失 fail-closed 401（`IAM_AUTH_1005`）；SSE 路由位于受保护路由表内，query token 仅对该路径放行且走同一 bearer 校验管线（伪造 token 由 `forged_query_token_is_unauthorized` 覆盖）。
- 逐事件发送前过滤：`event_visible_to` → `support::project_visible`（与普通项目读同一谓词，符合 Task「与普通审计读对齐」要求）；交互人类 = owning Team 有效人类成员；机器通道 = 显式 `core.project_member`；租户配对绑定服务端主体（`p.tenant_id = $2`）。
- 不可见/查询失败/事件解析失败一律静默丢弃，无错误帧（帧不携带标识符）；keepalive 与 `?access_token=` 重连语义不变。
- 审计事件 `project_id` 在 DB 层 `NOT NULL`（0001 baseline:2505），UUID parse 过滤不会误丢合法事件；触发器 payload 与之匹配（`NEW.project_id::text`）。
- 测试 7/7：缺 token 401、伪造 query token 401、同 Team 送达（含 query-token 通道）、双租户隔离、同租户跨 Team 隔离、机器通道无授权拒收 + 补授权行后放行（逐事件判定、无订阅期缓存）、触发器→payload→parse 全链路。

## 4. F2 — Task update 仅租户级授权（P1）：**已关闭**

- `update_task_handler` 以 `require_task_project`（Task→Project 服务端解析 + `require_project_visible`）替代已删除的 `task_in_tenant`；不可见/不存在/跨租户统一 404 不泄露存在性。
- `UpdateTaskRequest` 无 Project/Team 字段，归属不可伪造；V1 无 Project→Team 转移 API（0063 头注明文），pre-check 与写事务间 owning Team 不可变；服务层 `update_task` 事务内 `FOR UPDATE` 行锁兜底并发。
- 同类旁路排查：`pm_tasks.rs` 的 detail / revisions / schedule / transitions 四条任务路由**均已**走 `require_task_project` 或 `require_project_visible`（非本 PR 引入，HEAD 处实证）；MCP 工具表无 task-update 工具（`PM_MCP_TASK_UPDATE` 未分配）。
- 测试矩阵 5/5（same-Team 允许 / 同租户跨 Team 404 / 跨租户 404 / 机器凭据无授权 404 / 机器凭据显式授权行放行），加既有用例共 17/17。

## 5. F3 — docproc 读边界租户级退化（P1）：**已关闭**

路由清点（HEAD 实测 11 条，全部有闸）：

| 路由 | 闸 |
|---|---|
| `GET /documents`（列表） | 显式 project → `check_project`；缺省 → `DocumentViewer` 授权集谓词（不再 Tenant-wide） |
| `POST /documents`（上传） | `check_project`（带 project 时）；无 project 文档仅上传者可读 |
| `GET /documents/{id}/versions` | `document_visible`（父链 Document→Project） |
| `POST /documents/{id}/process` | `document_visible` |
| `GET /jobs/{id}`、`GET /jobs/{id}/report` | `job_document_visible`（Job→Version→Document→Project） |
| `POST /jobs/{id}/cancel`、`POST /jobs/{id}/retry` | 同上（写操作同闸） |
| `GET /artifacts/{id}`（详情/下载 presign） | `artifact_document_visible`（Artifact→Job→Version→Document→Project），先授权后解析存储（越权 404 不依赖 file-service 可用性，测试实证 404 → 授权后诚实 503） |
| `POST /compare` | 左产物（`job_for_artifact`）+ **右产物**（原缺陷：完全未校验）双闸 |
| `POST /export` | `job_for_artifact` 父链闸 |

- 归属一律服务端父链 JOIN 解析，不信调用方输入/文件名；子对象 ID 猜测（versions/jobs/report/artifact）测试均 404。
- 缺省 project 列表：`document_viewer_predicate` =（项目文档 ∈ 授权集）∨（无项目文档 ∧ `d.created_by = principal`）。服务层签名改 `DocumentViewer{tenant_id, principal_id, scope}`，SQL 绑定形状正确（`$3` 恒在语句中）。
- **实现方提请确认的口径（无项目文档仅上传者可读）评审确认合理**：TEAM-COLLAB 可见性一律经 Project→owning Team 派生；`project_id IS NULL` 无 Team 锚，仅上传者可读是唯一 fail-closed 解，且无跨主体放权。
- 边界测试 10/10（缺省列表授权集 / 显式他 Team project 404 / 机器通道仅显式授权 / 版本 ID 猜测 / 无项目文档仅上传者正反两向 / Job+Report 父链 / 建任务入口 / Artifact 详情父链+诚实 503 / compare 外部 right 产物 / cancel-retry 父链）。
- 相邻读取方（`ai_context_items`、`kb_service/document`、`docproc_worker`、`repo_platform_ops`）不在 F3 REST 端点范围，各自入口为项目闸或租户内系统路径；未因本 PR 引入新泄露面。

## 6. V1/V2 — fixture/bootstrap 收口：**已关闭**

- **生产调用面清零（全工作区实证）**：`core.fixture_team_id` 的非测试调用点仅剩 `#[cfg(test)]` 模块（conversation_reply.rs:507→527、analysis_model.rs:244→280、discovery_context.rs:1135→1460、snapshot_model.rs:622→874，逐文件核验 `#[cfg(test)]` 行号先于调用行号）；bootstrap.rs 的 Synthetic 惰性回退已删除，所有路径 `TeamNotFound` fail-closed。
- **Synthetic 路径可达性**：生产路由仅 `pm_lists.rs`（POST /v1/pm/projects）调用 **owned** 变体（`bootstrap_project_owned` / `bootstrap_project_for_customer_owned`）；Synthetic 变体仅被测试与 `examples/retrieval_eval.rs`（eval 工具，不入服务二进制）引用；`identity_synthesis` 引用位于 `#[cfg(test)]`。
- **migration 0066**：`REVOKE EXECUTE ... FROM PUBLIC` + 显式 `SECURITY INVOKER`；实现报告 §5.4 披露的「同角色部署形态下 REVOKE 不构成运行时拒绝」属实，此时隔离由「应用层零调用点」承担（本评审实证），角色分离部署则获得 DB 层硬拒绝。口径成立。
- 测试 2/2 + 路由回归 10/10：Synthetic 建项对不存在 Team fail-closed 且零 fixture Team/合成 owner 残留；`has_function_privilege('public',…,'EXECUTE')=false`、`prosecdef=false`、属主正向对照；生产建项路由（FIXTURE_TEAM 锚）零 fixture 副作用。

## 7. 迁移与环境安全（Task §4）

- `55bc7478` 在 `docs/runbooks/runbook-migration-window.md` 增补 §五：0063 `ADD COLUMN team_id uuid NOT NULL` 无回填（与迁移实物 0063:26 一致）、存量库需 Owner 明确授权重建/重置、禁止自动重置/破坏性 DDL/DML/隐藏回填、空库全绿不证明升级路径。交付物 5 达成。
- 分支内唯一迁移为 0066（仅收紧权限，无数据变更）；无任何数据库 reset/共享库 DDL/DML/部署/合并行为痕迹。

## 8. 独立测试复跑证据（精确 HEAD 55bc7478）

命令：`DATABASE_URL=postgres://…@127.0.0.1:16437/postgres cargo test -p pm-api --test audit_stream --test pm_writes --test docproc_boundary --test team_project_ownership` 与 `cargo test -p pm-application --test bootstrap_fixture_lockdown`（专用容器，先清进程与 `_sqlx_test_*` 遗留库）。

| 套件 | 结果 |
|---|---|
| `audit_stream`（F1） | **7 passed, 0 failed** |
| `pm_writes`（F2） | **17 passed, 0 failed** |
| `docproc_boundary`（F3，新增） | **10 passed, 0 failed** |
| `team_project_ownership`（V2 路由回归） | **10 passed, 0 failed** |
| `bootstrap_fixture_lockdown`（V1/V2，新增） | **2 passed, 0 failed** |

合计 46/46，与实现报告 §3.1 逐项一致。CI 不触发（workflows 仅挂 `pull_request: branches: [master]`，本 PR 目标为特性分支）与实现报告 §3.3 一致；全量回归以实现报告记录的本地 nextest 结果（2027/2039，12 失败均为基线预存或环境，分账方法：基线干净树对照）为证据，本评审未重跑全量（失败分账已在基线对照中建立，且与本 PR 改动文件无交集）。

## 9. 观察项（非阻塞，不构成本 PR 的 P0/P1）

1. **`docproc.document.project_id` 无 DB 级外键**（0016 头注「同一 tenant，应用层校验」）：`document_visible` 的租户配对依赖外层 `d.tenant_id = $2` + 应用层写入校验；谓词内未显式绑定 `p_vis.tenant_id`。当前唯一写路径（上传）经 `project_visible` 校验，不可利用；建议后续迁移补 `(tenant_id, project_id) → core.project(tenant_id, id)` 复合外键，使边界不依赖应用层纪律。
2. **`require_visible!`/`check_project` 的 500 响应携带 `err.to_string()`**（sqlx 错误文本）：沿用既有 `check_project` 模式，非本 PR 新增形态；建议统一收敛为静态错误码（信息卫生，非越权）。
3. **SSE 每事件×每订阅者一次可见性查询**（无缓存为安全特性：授权行变更即时生效）：当前规模可接受，量大时需设计不牺牲新鲜度的优化。
4. **`decide_handler`（审批裁决）仍为租户级校验**：不在 F2 定义范围（F2 仅 Task update），同租户跨 Team 裁决面建议另立任务评估（与实现报告 §5.3 一致）。
5. **建项 API 无交互会话闸**（api_key 凭人类 principal 成员资格可通过）：属「机器通道显式授权」口径的 Owner 裁定事项（与实现报告 §5.3 一致），非本 PR 引入。

## 10. 验收对照（Task §7）

| 验收标准 | 结论 |
|---|---|
| SSE 无范围外事件（服务端边界证明） | ✅ §3 |
| 非 owning Team 成员不能更新任务，各通道同一策略 | ✅ §4 |
| docproc 全部列表/详情/子对象/下载路径无越权（含缺省过滤与 ID 猜测） | ✅ §5 |
| fixture 函数运行时主体不可达；bootstrap 合成路径不被生产路由触达 | ✅ §6 |
| 无无关迁移/重置/部署/合并；0063 前置条件入 runbook | ✅ §1、§7 |
| 针对性测试全绿；回归证据完整 | ✅ §8 |
| 精确头独立评审无未解决 P0/P1 | ✅ 本报告 |

## 11. 结论

**PASS — F1/F2/F3 与 V1/V2 在精确 HEAD `55bc74783afd0b83216860ce86623d8f46313900` 上关闭，未发现新的越权、泄露、数据归属违规或回归；无未解决 P0/P1。**

建议进入 Owner 合并授权环节。合并、部署、共享数据库操作依旧不在任何 Agent 授权内，须 Owner 明确指令。
