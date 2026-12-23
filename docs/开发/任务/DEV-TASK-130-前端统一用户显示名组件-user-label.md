# DEV-TASK-130 — 前端统一用户显示名组件 user-label（ai-pm-frontend）

- Task ID: `DEV-TASK-130`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION`
- Status: **Completed**（2026-12-23 Owner「请执行」授权合并落地；组件已入 main 并部署 alpha）
- Authorization: **Authorized** — Owner 于 2026-12-23 对「user-label 立项 + 派发」提议答复「ok，你给出提示词就可以」；同日对 D18-4 澄清答复「/iam/users/simple 改为无需验证权限，可以通过id获取用户 nickname」；同日对交付报告 §5 答复「请执行」（合并 + 部署 + 目录翻转）。依据共享能力目录条目（pc-catalog seed `cap-e0729d5b`，已转 available）、[DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md) D18-4、P-1 边界裁决（[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)）
- Last Updated: `2026-12-23`
- Owner: Idevance 项目 Owner
- Execution Links: ai-pm-frontend main `9211a6102bfdadd44d1cf59968b9f396b11d02eb`（组件+试点+接线；feat/user-label-display-name @ `9211a61` ff 合并）；infra main `2f5057a6304d24be6f190429f03da6c644a07299`（IAM users/simple 放开，feat/iam-users-simple-open-read ff 合并）；congition main `42772cc471252e6cc014d64a4e5d57e3f518a044`（cap-e0729d5b 转 available）；核实记录 = ai-pm-frontend `docs/reports/DEV-TASK-130-display-name-route-verification-2026-12-23.md`（R2，含证据链与更正）
- Result Directory: `result/DEV-TASK-130/` — 交付归档时创建
- Related: [TB-016](../../治理/技术-决策-基线-登记册.md)、[PC 共享能力目录设计输入候选 V0.1](../../认知/PC-共享能力目录-设计-输入-候选-V0.1-2026-12-23.md) §7 user-label 行、[DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) D15-4
- Source baseline: `Idevance/ai-pm-frontend` origin/main（开工时实读并钉住 `2d096786`；增量 1 初版核实有 E6 漏报，R2 已更正——`GET /v1/pm/principals` 当时已存在）

## 1. Objective

在 ai-pm-frontend 实现**统一用户显示名组件 `user-label`**（输入 `:user-id`，组件内部经统一 API 获取并渲染显示名），以试点迁移替换散落的显示名获取，消除"66 处各自拼接"的现状（共享能力目录 designated 条目 `cap-e0729d5b` 的落地任务）。组件落地后，前端显示用户名必须统一走该组件（TB-016 语义的组件化承载）。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

- [DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md) D18-4（designated 语义）与 D18-1（字段/schema 冻结，本任务只用其条目语义）；[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) P-1（显示名"是什么"归 PC 语义层、实现归 ProjC——本任务即 ProjC/前端侧实现）
- 共享能力目录 designated 条目 `cap-e0729d5b`（目标约定 + 现状核实记录）
- [TB-016](../../治理/技术-决策-基线-登记册.md)（复用纪律）、[DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) D15-4（禁环境绝对 URL——组件内 API 地址用既有请求基建/配置，不硬编码）
- ai-pm-frontend 仓库门禁与工具链约束（eslint 为格式门、隔离 LF prettier、TS 6.0.3 strict:false 的类型收窄坑、Playwright 点击用 evaluate——见会话经验，执行时以仓库现行 CI 为准）

### 2.2 Implementation（增量制）

1. **增量 1 — API 路由核实**：核实"按 user-id 取显示名"的既有可用路由（IAM OpenAPI `display_name` 字段所在端点 + 网关转发现状 + 前端现行调用方式）。产出核实记录（端点/鉴权/响应形状/证据）。**路由确认缺失时**：组件骨架、props 契约与纯前端部分可先行，API 接线部分按 [DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md) D18-4 提澄清并阻断，不得自行造后端。
2. **增量 2 — 组件实现**：`user-label` 组件（输入 `user-id`；内部统一获取显示名并缓存于组件层级；loading/error/未知用户降级态；i18n 文案；不硬编码 URL）。附组件单测（vitest）与必要的故事/预览。
3. **增量 3 — 试点迁移**：选取 ≥3 处高流量散落获取点替换为组件（全量 66 处迁移**另立后续任务**，不在本任务）。
4. 全程遵守仓库门禁：eslint / vitest / vue-tsc / build / 隔离 LF prettier。

### 2.3 Documentation

- 核实记录 + 组件用法说明（组件 docblock/README 段）；交付报告（DONE/BLOCKED/PARTIAL + 文件清单 + 门禁输出）。

## 3. Non-goals

- 全量迁移 66 处（后续任务）；后端/网关/IAM 的任何代码或 OpenAPI 修改（路由缺失走澄清）；SEM 运维台等其他前端仓库；PC 服务或目录实现；i18n 全面整治。

## 4. Inputs and constraints

- **TB-016 合规声明**：本任务即 designated 条目 `cap-e0729d5b` 的落地任务本身，无既有可用条目可替代，新建理由成立。
- 约束：分支从开工时最新 origin/main 开出（main 被多会话活跃推进，开工前 fetch）；不使用 git add -A；PR 创建受 PAT 限制——**交付物 = 分支**，合并方式由 Owner 决定（先例：DEV-TASK-083/105）。

## 5. Deliverables

1. 分支 `feat/user-label-display-name`（组件 + 单测 + 试点迁移 + 核实记录）；
2. 门禁全绿输出（eslint/vitest/vue-tsc/build/prettier）；
3. 交付报告（含增量 1 核实结论与证据）。

## 6. Verification baseline

- Source baseline：开工时 origin/main HEAD（钉入交付报告）。
- Coverage：组件正常/加载/错误/未知用户路径 Applicable；试点替换回归 Applicable；门禁 Applicable；后端路由核实 Applicable（记录证据）；并发 N/A；性能（缓存策略）NOTE 级。

## 7. Acceptance criteria

- [ ] `user-label` 组件落地（props `user-id`；统一获取；降级态），单测覆盖正常/加载/错误/未知用户。
- [ ] 增量 1 核实记录：端点/鉴权/响应形状/证据，或按 D18-4 的澄清请求。
- [ ] ≥3 处试点迁移完成且回归绿。
- [ ] 五项仓库门禁全绿（分支 HEAD 上）。
- [ ] 交付报告含精确 base/HEAD SHA 与文件清单。
- [ ] 目录条目 `cap-e0729d5b` 的转 available 更新线索写入交付报告（目录入库随 DEV-TASK-129/更新惯例执行）。

## 8. Dependencies and risks

- Dependencies：DEV-TASK-127（目录条目与校验器，已完成）；无其他前置。
- Risks / blockers：显示名路由可能不存在（增量 1 首查；缺失则 D18-4 澄清，组件先行部分不受阻）；66 处散落获取的试点选择可能引发局部回归（试点少而高流量，逐处验证）。

## 9. Authorization boundary

- Authorized actions：ai-pm-frontend 新分支上的组件/测试/试点迁移实现；push 分支；dev-ai-om 任务文件与 result 归档更新。
- Prohibited actions：直接 push ai-pm-frontend main；后端/网关/IAM 任何修改；全量迁移；目录内容写入（属 DEV-TASK-129）；创建 PR（PAT 受限，交付物为分支）。
- Authorization source：Owner 2026-12-23「ok，你给出提示词就可以」+ D18-4 + designated 条目。
- Stop conditions：路由缺失且 Owner 澄清未决导致增量 2 API 接线无法继续；origin/main 出现与组件强冲突的大改。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-23 | 控制会话 | 任务立项（Ready）；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-23 | 执行会话 | 增量 1 核实（R1）+ 增量 2 组件 + 增量 3 试点；分支 `feat/user-label-display-name` 交付（`8194465`）；API 接线按 D18-4 阻断提澄清 | ai-pm-frontend 分支；核实记录 R1 |
| 2026-12-23 | Owner | D18-4 澄清裁决：「/iam/users/simple 改为无需验证权限，可以通过id获取用户 nickname」 | 会话记录 |
| 2026-12-23 | 执行会话 | R2：E6 更正（`GET /v1/pm/principals` 已存在）；ID 空间钉定（principal_id≠IAM user_id）；IAM 放开交 infra 分支；resolver 接 pm 目录；五门禁绿 | infra 分支 `2f5057a6`；ai-pm-frontend 分支 `9211a61`；核实记录 R2 |
| 2026-12-23 | Owner | 对 R2 报告 §5 答复「请执行」（合并/部署/目录翻转授权） | 会话记录 |
| 2026-12-23 | 执行会话 | 合并：ai-pm-frontend main `9211a61`（ff）；infra main `2f5057a6`（ff）；congition `42772cc`（cap-e0729d5b → available，pc-catalog 40/40） | 各仓库 main 提交 |
| 2026-12-23 | 执行会话 | 部署：镜像 `idevance/iam-service:git-2f5057a`（120MB）+ `aipm/ai-pm-frontend:git-9211a61`（122MB，git archive 干净树构建，revision label 同步）经 save/load 上 10.1.1.20，`.image.env`/`.env` COMMIT 同步，`deploy-dc.sh up -d` 重建；复验 = 双容器 healthy、前端首页 200、`/gw/v1/iam/users/simple` 无令牌 401（路由存在+鉴权保留）、`/api/v1/pm/health` 200；已认证普通成员 200 行为由 rbac 测试断言（2/2）覆盖 | 宿主机 compose `/opt/idevance-alpha/idevance/compose`；deploy 仓库部署记录附页 |

## 11. Status log

- 2026-12-23: Created as **Ready / Authorized**（Owner 对立项+派发提议答复确认）。Actor：控制会话。
- 2026-12-23: R1 交付（分支 + 澄清请求）→ 同日 Owner 裁决 → R2 落地（接线 + IAM 放开）→ Owner「请执行」→ **Completed**（三仓库合并 + alpha 部署 + 目录条目转 available）。Actor：执行会话。

## 12. Completion / closure

验收标准全满足、Owner 验收合并方式后标记 Completed；result 归档含精确 SHA。
