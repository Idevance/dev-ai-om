# DEV-TASK-091 — ai-pm-frontend SEM 运维台页面（T4）

- Task ID: `DEV-TASK-091`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: IMPLEMENTATION + VALIDATION（前端）
- Status: **Completed**（Owner 2026-12-21 会话"go"；merge commit `51edd86`，手工 merge 入 main + SSH push——PAT 无 PR-create，无 PR 单；分支已删）
- Last Updated: `2026-12-21`
- Owner: Idevance Owner / Project Control Session
- Related design: D-13/D-14/D-15；协议 `IVP-SEM-OPS-001` §5.4（一次性码展示纪律）
- Source baseline: `Idevance/ai-pm-frontend` `origin/main` `9b0235d`（口令 trim 修复合并后）

## 1. Objective

在 ai-pm-frontend 内新增 SEM 运维台：Runner/Computer 状态可见化 + 注册码签发/撤销操作页，操作员令牌经 Platform IAM 链路注入（签发机制由 T5 定案，本任务以 `TokenProvider` 注入形态开发，测试用注入桩）。

## 2. Scope

- 页面：运维台入口（路由/菜单按前端既有导航结构）；
  - Runner 列表/详情：六维状态（transport/liveness/admission/capacity/dispatch_eligibility/supervisor_state）各自呈现，`display_summary` 用 SEM 预计算值，**不得自行坍缩或推导布尔**；stale/unknown 不显示为零。
  - Computer 清单：state、当前 runner、key_version、last_authenticated_at、未消费码数。
  - 审计时间线：游标分页（`after`/`limit`）。
  - 注册向导：签发（新 computer / 既有 computer 追加码）→ **一次性码单次展示**（显示一次 + `expires_at` + "经受信通道交付、禁止日志/工单/聊天"警示 + 已保存确认），不落 localStorage/日志/路由参数；撤码（errata 2026-12-21：原文"幂等 200 展示"与协议 v0.2.0 §5.2/D-15 §4.2 冲突，按定稿执行——已撤销 → 409 如实展示）；CAS 撤 Runner（`expected_runner_id` 必填 + 二次确认）。
  - 错误处理：401/403/409/429（`Retry-After` 提示）/503 分类提示。
- 令牌：SDK `TokenProvider` 注入；页面不触碰令牌内容。

## 3. Non-goals

- 不改业务页面与登录流程本体；不实现令牌签发（T5）；不做网关代理切换（V1 直连 SEM + CORS 白名单）；不碰其他 compose 部署。

## 4. Acceptance criteria

- [ ] A1 — 六维独立呈现、`display_summary` 仅消费预计算值；无业务 Task/Run 字段混入（代码评审+类型层证明）。
- [ ] A2 — 一次性码：单次渲染、无持久化（localStorage/sessionStorage/日志/URL 检查清单），刷新即不可再取（协议无二次读取端点）。
- [ ] A3 — 撤 Runner 无 `expected_runner_id` 不可提交；409/403/429 均有用户可见反馈。
- [ ] A4 — 仓库门禁绿（lint/test/build；prettier 校验在隔离 LF 克隆验证——仓库已知 autocrlf 假阳性）。
- [ ] A5 — 本地/测试 SEM fixture 环境端到端走通签码→展示→撤码（可用 089 的测试双亲密钥）。

## 5. Dependencies and risks

- 依赖：089/090 交付 + 协议批准。
- Risks：T5 未定案前登录态→sem-ops 令牌链路缺失——本任务只保证注入桩形态可验收，端到端联调归 T5；`ai-frontend` 历史参考已失效，不作为依据。

## 6. Inputs / 上下文包

- `Idevance/ai-pm-frontend` @ `9b0235d`：导航/路由/页面结构、既有 lint/test 门禁配置。
- `Idevance/sem` @ 088/090 后主线：`@cognivance-sem/ops-client` 包、OpenAPI/Schema、D-13/D-14/D-15。
- dev-ai-om：`protocol/IVP-SEM-OPS-001.md`（§5.4 展示纪律）、DEV-计划-012。
- 环境备注：pnpm 需 `--registry=Verdaccio`（config-dep bootstrap）；prettier 在主树 autocrlf 下假阳性，须隔离 LF 克隆验证。

## 7. Authorization boundary

- 分支建议 `feat/sem-ops-console`；仅新增运维台相关页面/路由/组件与 SDK 接线；合并须 Owner 批准；禁止 `git add -A`（CI fmt 只查 PR 变更文件，仍须核对 base..HEAD diff）。

## 8. Evidence requirements

- 源 SHA、CI run 链接、门禁输出、A2 持久化检查清单结果、页面交互文本走查（签码→警示→确认→撤码）。

## 9. Status log

- 2026-12-20: Created as **Proposed**（T4；激活前置 089/090 + 协议批准）。
- 2026-12-21: Owner 会话 **"激活 DEV-TASK-091"** → In Progress。激活前置核验：DEV-TASK-089 **Completed**（sem main `dc63fea`，PR #41）、DEV-TASK-090 **Completed**（sem main `cdfc520`，PR #42）、`IVP-SEM-OPS-001` **已批准**（Owner 2026-12-20 会话确认；开放 TBD ①② 归 T5/DEV-TASK-092，本任务按 §2 以 `TokenProvider` 注入形态开发，不受阻）。基线复核：`ai-pm-frontend` origin/main `9b0235d` 与 §6 一致；D-13/D-14/D-15 现位于 sem 仓 `docs/architecture/`（读面/SDK/写面三稿，088 定稿版随 089/090 合并主线）。执行方=控制会话派发开发子智能体；建议分支 `feat/sem-ops-console`；合并须 Owner 批准。
- 2026-12-21: **交付完成** → 分支 `feat/sem-ops-console`（`460a149` vendor ops-client 为 workspace 包 / `73f0151` 运维台接线+视图+测试 / `088aebf` 导航+助手禁用+i18n），base=`9b0235d`，diff 38 文件 +5292/−3（控制会话独立核验一致，无 docs/hci 混入），已推 origin，**未合并未建 PR**。门禁：eslint --max-warnings 0 / 隔离 LF 克隆 prettier / vitest 1619 用例（新增 66）/ vue-tsc / build / prism-tokens / i18n 全绿。SDK 接入=vendor 源码 `packages/sem-ops-client`（上游未发 registry，README 含强制同步规程）。A1–A5 自评全过；**A5 以协议语义 Node fixture + 真实浏览器走查完成，非 Rust sem-server+Postgres 真后端**（fixture 未入仓）。**待 Owner 裁决的冲突**：本契约 §2「撤码（errata 2026-12-21：原文"幂等 200 展示"与协议 v0.2.0 §5.2/D-15 §4.2 冲突，按定稿执行——已撤销 → 409 如实展示）」与已批准协议 v0.2.0 §5.2/D-15 §4.2（已撤销 → **409 非幂等**，CodeRevoked）矛盾——实现按协议定稿执行（409 如实展示），协议 §8 尚残留旧表述「幂等」待修订；另 SEM CORS 需暴露 `Retry-After` 响应头（归 089 侧/部署配置）。TokenProvider=`VITE_SEM_OPS_TEST_TOKEN` 注入桩（dev/test env only），T5 定案后仅替换 `src/api/semops/token.ts`。- 2026-12-21: Owner 会话 **"go"** → 手工 merge 入 main：merge commit **`51edd86`**（SSH push；无 PR 单——PAT 无 ai-pm-frontend PR-create 权限），分支删本地+远端。收尾同批：协议 §8 幂等残留 errata（对齐 §5.2）、本契约 §2 errata、SEM CORS expose Retry-After 修复另立 smark-sem PR。→ **Completed**。
