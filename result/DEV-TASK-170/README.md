# DEV-TASK-170 — 结果索引（React Authentication 实施）

任务：在 `Idevance/frontend` 基于 App Shell 实现真实用户认证与会话管理。

## 状态

`IMPLEMENTATION_DELIVERED — PENDING CODE ACCEPTANCE`（2026-12-27）

- 实施分支：`Idevance/frontend` `feat/dev-task-170-auth` @ `e13b43c`（基于 App Shell 候选分支 `feat/dev-task-167-app-shell-release-candidate` @ `68ee9f13`）。
- 本仓库主线上**尚无**本任务的设计文档基线：整套设计候选（V0.1–V0.6、实施计划 V1.4、契约证据矩阵、安全登记册）位于分支 `docs/dev-task-170-auth-session-r4-v41` 及该会话工作区，截至本登记时点**未合并到 main**（其候选冻结/评审状态见该分支文档自身标注）。
- Owner 已于 2026-12-27 直接授权停止设计评审轮次、按现有后端能力直接实施；本登记即该授权下的交付记录。

## 材料

| 材料 | 用途 | 日期 | 来源 / 验证 |
|---|---|---|---|
| [IMPLEMENTATION-DELIVERY-2026-12-27.md](IMPLEMENTATION-DELIVERY-2026-12-27.md) | 实施交付报告（分支/HEAD、契约核对、测试结果、安全限制、行为差异） | 2026-12-27 | `Idevance/frontend` e13b43c；四门本地验证 |

## 验证状态

- 代码与测试：`biome lint` 0 错 0 警；`tsc -b` 干净；`vitest` 151/151（15 文件）；`vite build` 成功（执行环境 Node 24.16.0，CI Node 22 由 frontend 仓库 workflow 覆盖）。
- 契约依据：`Idevance/infra` `services/iam-service` 源码 @ `e60c2012a80011b8d422ab96e1eebd3b7d9a27d1`（routes/auth.rs、routes/users.rs、dto/auth.rs、service/auth_svc.rs、libs/common-error、libs/jwt-ctx）+ api-gateway 路由表 `examples/docker-deploy/config/api-gateway/routes/{auth,iam}.router.toml`。
- 待办：PR 创建（gh PAT 无 frontend 仓库 PR 权限，需 Owner 手动创建）；Owner 代码验收；CI 观察。

## 相关链接

- 实施分支（永久）：`https://github.com/Idevance/frontend/tree/e13b43c`（提交 `e13b43c`）
- App Shell 基线 PR：`https://github.com/Idevance/frontend/pull/7`（open，本实施叠加其上）
- 设计候选分支（移动引用，未合并）：`docs/dev-task-170-auth-session-r4-v41`
