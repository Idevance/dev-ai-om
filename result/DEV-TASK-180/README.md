# DEV-TASK-180 — Result Archive（CUT 客户端 SDK 与 KB / ProjC CUT 消费实现，Idevance/congition）

- Status: **In Progress（WP-A 设计前置；WP-B/C/D/E 未授权）**
- Owner: Idevance Project Owner
- Created: 2026-12-28
- 任务文件：[docs/开发/任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md](../../docs/开发/任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)
- Governance Issue：[#73](https://github.com/Idevance/dev-ai-om/issues/73)

## 材料索引

| 材料 | 用途 | 日期 | 来源 / 位置 | 状态 / 验证 |
|---|---|---|---|---|
| [IVP-AI-PM-KB-CUT-001](../../protocol/IVP-AI-PM-KB-CUT-001.md) | KB 边界 CUT 线路契约草案（现 Draft 0.1.1，修订轮 1） | 2026-12-28 | `dev-ai-om` main；0.1.0 评审 blob `6da5a317`（`8321a948`）；0.1.1 修订提交 `2e1c2a12` | Draft；已按 DEV-REVIEW-149 修订，**DEV-REVIEW-150 定向复核建议 APPROVE（首轮发现全部 CLOSED）**；仍为 Draft，待 Owner 批准（未批准）；非实现授权 |
| [CUT 客户端 SDK 设计说明 V0.2](../../docs/设计/CUT-客户端SDK-设计说明-V0.2.md) | WP-A 设计候选（SDK 形态、依赖纪律、三服务差异、错误映射、测试范围；修订轮 1） | 2026-12-28 | `dev-ai-om` main；V0.1 评审 blob `5b90a1d5`（`8321a948`，旧文件已重命名为 V0.2）；V0.2 见修订提交 `2e1c2a12` | Draft 设计候选；已按 DEV-REVIEW-149（APPROVE WITH CHANGES）修订，**DEV-REVIEW-150 定向复核建议 APPROVE（五项修订闭环）**；待 Owner 批准；非实现授权 |
| [DEV-REVIEW-149 评审请求](../../docs/开发/评审/DEV-REVIEW-149-CUT-SDK与KB-CUT及ai-pm-CUT设计候选-独立评审-请求-2026-12-28.md) | 独立评审请求（与 DEV-TASK-181 同批三份产出一次评审） | 2026-12-28 | `dev-ai-om` main `docs/开发/评审/` | 请求已登记；评审报告已产出（见下行） |
| [DEV-REVIEW-149 独立评审报告](DEV-REVIEW-149-独立评审报告-2026-12-28.md) | WP-A 三份产出独立评审：KB-CUT 与 SDK 为 APPROVE WITH CHANGES，ai-pm 候选为 CHANGES REQUIRED；0 BLOCKER、KB 1 MAJOR、ai-pm 4 MAJOR | 2026-12-28 | `result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`（评审钉 `8321a948`；归档提交 `bccfa8d6`） | 评审建议；非 Owner 批准、非实现授权；**WP-A 修订轮 1 已按处方产出（KB-CUT 0.1.1 / SDK V0.2）** |
| [DEV-REVIEW-150 定向复核请求](../../docs/开发/评审/DEV-REVIEW-150-WP-A修订轮1定向复核请求-2026-12-28.md) | WP-A 修订轮 1 定向复核请求（与 DEV-TASK-181 同批；目标 blob `e6f51cf8` / `100ee243` / `d7f8b56f` @ `2e1c2a12`） | 2026-12-28 | `dev-ai-om` main `docs/开发/评审/` | 请求已登记；独立评审方已执行（见下行） |
| [DEV-REVIEW-150 独立评审复核报告](DEV-REVIEW-150-独立评审复核报告-2026-12-28.md) | WP-A 修订轮 1 定向复核：KB-CUT 0.1.1 与 SDK V0.2 判定 **APPROVE**；ai-pm 候选 V0.2 判定 **CHANGES REQUIRED**（AI-MAJOR-3 复核版本未严格等于草案版本；`unable` 拼写；0082 归因）；三目标 blob 核验一致 | 2026-12-28 | 评审钉 `2e1c2a12`（目标 blob `e6f51cf8` / `100ee243` / `d7f8b56f`）；报告 blob `2b138602`；归档/修订提交 `03b6cef8` | 评审建议（非 Owner 批准、非实现授权）；ai-pm 定向修订见 `81e553cf` + `03b6cef8`（blob `8611b7ef`），待短轮复核 |

## 只读核查基线（2026-12-28 复核）

- `Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`（4 crate，无 CUT SDK、无 `kb-service`）
- `Idevance/ai-pm` `origin/master@a47db0d5`（无 CUT 代码；migrations 至 `0083`）
- `Idevance/dev-ai-om` `main@8321a948`（WP-A 自检修订）

## 说明

- 本目录当前只归档 WP-A 设计前置材料；WP-B/C/D/E 实现、测试/CI 证据与独立评审报告待授权后补充。
- 不构成 Owner 验收或实现授权。