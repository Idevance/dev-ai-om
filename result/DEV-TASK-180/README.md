# DEV-TASK-180 — Result Archive（CUT 客户端 SDK 与 KB / ProjC CUT 消费实现，Idevance/congition）

- Status: **In Progress（WP-A 设计前置；WP-B/C/D/E 未授权）**
- Owner: Idevance Project Owner
- Created: 2026-12-28
- 任务文件：[docs/开发/任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md](../../docs/开发/任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)
- Governance Issue：[#73](https://github.com/Idevance/dev-ai-om/issues/73)

## 材料索引

| 材料 | 用途 | 日期 | 来源 / 位置 | 状态 / 验证 |
|---|---|---|---|---|
| [IVP-AI-PM-KB-CUT-001](../../protocol/IVP-AI-PM-KB-CUT-001.md) | KB 边界 CUT 线路契约草案（Draft 0.1.0） | 2026-12-28 | `dev-ai-om` main（blob `6da5a317`；初稿 `bb1c4b88`；自检修订提交 `8321a948`） | Draft；待独立评审 + Owner 批准；非实现授权 |
| [CUT 客户端 SDK 设计说明 V0.1](../../docs/设计/CUT-客户端SDK-设计说明-V0.1.md) | WP-A 设计候选（SDK 形态、依赖纪律、三服务差异、错误映射、测试范围） | 2026-12-28 | `dev-ai-om` main（blob `5b90a1d5`；初稿 `bb1c4b88`；自检修订提交 `8321a948`） | Draft 设计候选；待独立评审 + Owner 批准 |
| [DEV-REVIEW-149 评审请求](../../docs/开发/评审/DEV-REVIEW-149-CUT-SDK与KB-CUT及ai-pm-CUT设计候选-独立评审-请求-2026-12-28.md) | 独立评审请求（与 DEV-TASK-181 同批三份产出一次评审） | 2026-12-28 | `dev-ai-om` main `docs/开发/评审/` | 请求已登记；评审报告尚未产出 |
| [DEV-REVIEW-149 独立评审报告](DEV-REVIEW-149-独立评审报告-2026-12-28.md) | WP-A 三份产出独立评审：KB-CUT 与 SDK 为 APPROVE WITH CHANGES，ai-pm 候选为 CHANGES REQUIRED；0 BLOCKER、KB 1 MAJOR、ai-pm 4 MAJOR | 2026-12-28 | `result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`（评审钉 `8321a948`；写入 main worktree `wt-174-r2`，未提交） | 评审建议；非 Owner 批准、非实现授权 |

## 只读核查基线（2026-12-28 复核）

- `Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`（4 crate，无 CUT SDK、无 `kb-service`）
- `Idevance/ai-pm` `origin/master@a47db0d5`（无 CUT 代码；migrations 至 `0083`）
- `Idevance/dev-ai-om` `main@8321a948`（WP-A 自检修订）

## 说明

- 本目录当前只归档 WP-A 设计前置材料；WP-B/C/D/E 实现、测试/CI 证据与独立评审报告待授权后补充。
- 不构成 Owner 验收或实现授权。