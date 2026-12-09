# TEAM-COLLAB-GREENFIELD-002 安全边界整改实施报告（2026-12-09）

- Status: **已实施、已本地全量验证；未合并（follow-up PR #57 待独立评审与 Owner 合并授权）**
- Task: [DEV-TASK-030 — TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure](../tasks/DEV-TASK-030-team-collab-security-boundary-closure.md)
- Trigger: [Idevance/ai-pm#56](https://github.com/Idevance/ai-pm/issues/56)（独立评审确认的 F1/F2/F3 + V1/V2）
- Follow-up PR: [Idevance/ai-pm#57](https://github.com/Idevance/ai-pm/pull/57)（`fix/team-collab-security-boundary-closure` → `feat/team-wide-collaboration-greenfield`，HEAD `55bc74783afd0b83216860ce86623d8f46313900`，未合并）
- Implementation authority: `Idevance/ai-pm`，基线 = PR #55 head `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`；未改写 #55 的 29 个提交
- 前一阶段报告: [TEAM-COLLAB Greenfield 实施报告（2026-12-09）](TEAM-COLLAB-GREENFIELD-IMPLEMENTATION-REPORT-2026-12-09.md)
- 认知上下文: `docs/cognition/README.md` + `loading-policy.md`（KB/ProjC/PC 三域索引）；权限模型基线 = [AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md) + [Project Team Ownership Model V1](../designs/PROJECT-TEAM-OWNERSHIP-MODEL-V1.md) + [Team-wide Collaboration Decision](../decisions/IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08.md)

## 1. 结论速览

| 缺陷 | 修复 | 状态 |
|---|---|---|
| F1 (P0) 跨租户审计 SSE 泄露 | `stream_handler` 强制认证主体（缺失 401 fail-closed）+ 发送前服务端逐事件按授权集过滤（复用 `project_visible` TEAM-COLLAB 谓词）；未知项目/查询失败静默丢弃（无错误帧、无标识符泄露） | 已实施 + 双租户/同租户双 Team/机器通道隔离测试 |
| F2 (P1) Task update 仅租户级授权 | `PATCH /v1/pm/tasks/{id}` 改走 Task→Project（服务端解析 `require_task_project`）→ owning Team 可见性，按通道分流；请求体无 Project/Team 字段，无法伪造归属 | 已实施 + 5 项授权矩阵测试 |
| F3 (P1) docproc 读边界租户级退化 | 列表按授权集裁剪（缺省 project 不再 Tenant-wide；无项目文档仅上传者可读）；子对象沿父链（Artifact→Job→Version→Document→Project）授权；compare 的 right artifact（原先完全未校验）纳入 | 已实施 + 10 项边界测试 |
| V1 fixture 函数 | migration 0066：`REVOKE EXECUTE ON FUNCTION core.fixture_team_id(uuid) FROM PUBLIC` + 显式 `SECURITY INVOKER`；应用层调用点（bootstrap 合成路径回退）移除 | 已实施 + ACL 元数据/行为测试 |
| V2 bootstrap 路径 | 合成 owner 路径对不存在 Team 的 fixture-team 惰性回退移除——bootstrap 不再是 Tenant 引导 API；生产路由回归测试（建项不产生 fixture-team/合成 owner） | 已实施 |

授权模型未改变：仍为「owning Team 有效人类成员 Team-wide 协作 + 机器通道显式授权行 + Tenant 绝对隔离」，未引入对象 ACL/文档授权/关系授权。

## 2. 修复文件与关键实现（commit SHA）

| Commit | 文件 | 关键实现 |
|---|---|---|
| `78887408b7d09ad962405af5b8212054efedae12` (F1) | `apps/pm-api/src/audit_stream.rs`（+测试） | `stream_handler` 接收 `Option<Extension<AuthedPrincipal>>`（缺失→401）；逐事件 `event_visible_to`（`support::project_visible`，按 `auth_mode` 分流）在序列化前过滤；keepalive（15s）与 `?access_token=` 重连语义不变 |
| `bd333988945288d835df6cfaa4b0208733441617` (F2) | `apps/pm-api/src/pm_writes.rs`（+测试） | `update_task_handler` 以 `require_task_project`（Task→Project→owning Team 可见性）替代 `task_in_tenant`；删除租户级辅助函数 |
| `312f751536c70096ffe68cb1c41e7ded0340567b` (F3) | `apps/pm-api/src/docproc.rs`、`crates/pm-application/src/docproc_service.rs`（+新测试文件） | 新增 `document_visible`/`job_document_visible`/`artifact_document_visible`（父链 JOIN + 授权谓词）；接入 list_documents / list_versions / create_job / job / report / artifact / cancel / retry / compare（双产物）/ export；`list_documents` 签名改 `DocumentViewer{tenant_id, principal_id, scope}`，缺省过滤=授权集 |
| `d163525c7b462b64b17fd9162c002d69b9c1cc4d` (V1/V2) | `crates/pm-application/src/bootstrap.rs`、`migrations/0066_fixture_team_lockdown.sql`（+新测试文件+两处夹具适配） | 移除合成路径 fixture-team 回退（`bootstrap.rs`）；0066 收紧 SQL 函数执行面；`ai_context_injection.rs`/`docproc_pipeline.rs` 夹具改为显式建 owning Team |
| `55bc74783afd0b83216860ce86623d8f46313900` (runbook) | `docs/runbooks/runbook-migration-window.md` | §五：0063 NOT NULL 前置条件 + 显式授权重置规则（交付物 5） |

F3 的「无项目文档仅上传者可读」是缺省 project 场景的 fail-closed 收口（上传者本就拥有自己刚上传的内容，无跨主体放权）——提请独立评审确认该口径。

## 3. 测试证据

### 3.1 针对性测试（独立容器 `aipm-teamwide-test-pg:16437`，`#[sqlx::test]` 每用例独立临时库）

| 测试文件 | 命令 | 结果 |
|---|---|---|
| `apps/pm-api/tests/audit_stream.rs`（F1） | `cargo test -p pm-api --test audit_stream` | **7 passed, 0 failed** |
| `apps/pm-api/tests/pm_writes.rs`（F2） | `cargo test -p pm-api --test pm_writes` | **17 passed, 0 failed** |
| `apps/pm-api/tests/docproc_boundary.rs`（F3，新增） | `cargo test -p pm-api --test docproc_boundary` | **10 passed, 0 failed** |
| `apps/pm-api/tests/team_project_ownership.rs`（V2 路由回归） | `cargo test -p pm-api --test team_project_ownership` | **10 passed, 0 failed** |
| `crates/pm-application/tests/bootstrap_fixture_lockdown.rs`（V1/V2，新增） | `cargo test -p pm-application --test bootstrap_fixture_lockdown` | **2 passed, 0 failed** |

新增覆盖矩阵：F1 双租户拒绝 / 同租户跨 Team 拒绝 / 同 Team 送达 / 机器凭据无授权拒绝 / 有效显式授权放行 / 未知项目丢弃且不断流；F2 同 Team 允许 / 同租户跨 Team 拒绝 / 跨租户拒绝 / 机器凭据无授权拒绝 / 有效显式授权放行；F3 缺省 project 列表按授权集 / 显式他 Team project 404 / 机器通道列表仅显式授权 / 版本-Job-Report-Artifact 子对象 ID 猜测 404 / 无项目文档仅上传者 / compare 外部产物拒绝 / cancel-retry 父链授权；V1 PUBLIC 无 EXECUTE + SECURITY INVOKER 元数据断言 + 属主正向对照；V2 bootstrap 无 Team fail-closed 不铸 fixture / 生产建项路由零 fixture 副作用。

### 3.2 全量后端回归

命令：`DATABASE_URL=postgres://…@127.0.0.1:16437/postgres bash scripts/cargo-test.sh`（nextest，独立临时库；迁移链预播种 template1）。

**最终结果：2039 tests run: 2027 passed, 12 failed, 1 skipped**（夹具修复后第二次全量）。

12 个失败全部为**基线预存或环境失败**（分账方法：改动 stash 后在基线 `f4c566b5` 干净树 + 干净 template1 实跑对照）：

| 失败 | 基线 f4c566b5 表现 | 归因 |
|---|---|---|
| `pm-ai::plan_decomposition`（4） | 基线同样失败：`Forbidden("this action requires an active human member of the project's owning team")` —— 合成 owner 夹具无 owning-Team 成员行，与 #55 `ensure_governance_authorized` 不匹配 | **预存**（PR #55 夹具债） |
| `pm-ai::discovery_writeback`（4） | 基线同样失败（5 passed, 4 failed） | **预存**（同上） |
| `pm-api::e2e_flow`（3） | 基线同样失败：`GitLab ls-remote failed … ssh: connect to host 192.168.2.16 port 22: Connection timed out` | **环境**（真实远端不可达；用例设计即要求真实远端） |
| `pm-infrastructure::kb_pc_repo_flows::confirmation_loop_publishes_versions_across_commits`（1） | 基线同样失败（kb_pc_repo_flows.rs:1053 panic） | **预存** |

佐证：PR #55 自身的 CI「Linux full tests」四个分片同样 FAILURE（见 PR #55 checks），与本机预存失败一致。

第一次全量曾出现 16 个失败，其中 4 个（`ai_context_injection` 2、`docproc_pipeline` 2）为 V2 回退移除的**真回归**（基线通过）——夹具已修复，第二次全量不复现。

### 3.3 CI 结果

ai-pm 的三个 GitHub Actions 工作流（frontend-ci / pa07-blast-radius / pa08-registry-portability）仅挂 `pull_request: branches: [master]`。本 follow-up PR #57 目标分支为 `feat/team-wide-collaboration-greenfield`，**CI 不触发**（与 #55 特性分支后续 PR 同形；#55 本身目标 master 故有 CI 记录）。全量后端回归以上述本地 nextest 结果为证据记录；未修改任何 workflow 触发配置（超出本任务范围）。

## 4. 数据库与环境红线遵守情况

- 未连接生产数据库；未对任何共享/既有开发库执行 DDL/DML；无自动重置/清空（`aipm-teamwide-test-pg` 为本机专用一次性测试容器，仅用例级临时库）。
- **迁移 0063 NOT NULL 前置条件**已写入 `docs/runbooks/runbook-migration-window.md` §五：已有 Project 数据的开发/测试数据库需先取得**明确授权**才能重建/重置；禁止自动重置、破坏性 DDL/DML、隐藏回填、数据清理；空库全绿不能证明升级路径。
- 0066 仅在独立临时测试库上由 sqlx::test 自动应用；未触碰任何既有开发库。
- 无部署、无发布、无 PR 合并；PR #55 历史未改写（本分支自 `f4c566b5` 顺序前进 5 个提交）。

## 5. 遗留问题与后续建议

1. **PR #55 夹具债（预存，非本任务范围）**：`plan_decomposition`（4）/ `discovery_writeback`（4）/ `kb_pc_repo_flows::confirmation_loop_publishes_versions_across_commits`（1）在基线即失败——合成 owner 夹具无 owning-Team 成员行，与 #55 引入的 Team 治理闸不匹配（也导致 #55 CI full-tests 分片 FAILURE）。建议 Integrator 立单独夹具修复任务（给合成 owner 补 team_member 行或改用 owned bootstrap），Owner 授权后实施。
2. **e2e_flow 环境依赖**（3）：需要真实 GitLab 远端（192.168.2.16）可达；本环境超时。网络可达的环境（含 CI）自然恢复。
3. **观察项（未改行为，提请评审/Owner 裁定）**：
   - `decide_handler`（审批裁决，`/api/v1/supervision/approvals/{id}/decision`）入口仍为租户级校验——不在 DEV-TASK-030 F2 范围（F2 仅 Task update），同租户跨 Team 的审批裁决面建议另行评估；
   - 建项 API（`POST /v1/pm/projects`）无交互式会话闸（api_key 凭人类 principal 成员资格可通过）——与「机器通道显式授权」口径的关系建议 Owner 裁定是否收紧。
4. **0066 的部署语义**：本仓库 pm-api 启动即自迁移（`main.rs` 运行 `sqlx::migrate!`），运行时角色=迁移角色=函数属主，`REVOKE FROM PUBLIC` 对该形态不构成运行时拒绝；真正的运行时隔离来自应用层调用点移除（V2）。迁移角色与运行时角色分离的部署才获得 DB 层硬拒绝。已写入 0066 头注与本报告。

## 6. 验收对照（DEV-TASK-030 §7）

- ✅ 无 SSE 订阅者收到授权范围外事件（服务端边界证明：F1 四组隔离测试 + fail-closed 401）
- ✅ 非同 Team 成员不能更新任务（F2 矩阵：跨 Team/跨租户/机器通道）
- ✅ docproc 无任何列表/详情/版本/Job/Report/Artifact/下载路径越权（含缺省过滤与子对象 ID 猜测；下载入口=artifact presign 先授权后解析存储）
- ✅ fixture 函数运行时主体不可达（应用层调用点移除 + 0066 + 回归测试）；bootstrap 合成/隐式路径不被生产路由触达（路由回归测试）
- ✅ 无无关迁移/重置/部署/合并；0063 前置条件已写入 runbook
- ✅ 针对性测试全绿；全量回归分账清晰（12 失败=基线预存/环境，0 回归）
- ⏳ 独立 exact-head review：待启动（任务书 §9 角色；实现者≠评审者）
- ⏳ Owner 合并授权：未请求、未执行
