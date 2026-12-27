# DEV-决策-031 — React 前端线暂停与 ai-pm-frontend 回归唯一主线开发前端

- 状态：**CONFIRMED BY PROJECT OWNER（2026-12-27）**
- 日期：2026-12-27
- 决策人：Owner（本记录由控制/治理会话如实登记；如 Owner 意图与本记录任何一条不符，Owner 可随时修正）
- 决策依据（如实区分）：Owner 于 2026-12-27 会话明示——经多次测试，采用 React 的 frontend 并未发现比 Vue 3 `ai-pm-frontend` 好多少，因此「frontend 项目暂停，重新以 ai-pm-frontend 为主流开发」。该依据为 **Owner 会话判断**；未存在或未归档独立的对比基准评审报告，不得声称存在量化基准证据。
- 授权来源：Owner 2026-12-27 明示指示；本决策文件与受影响文档的状态登记即为该指示的落地。

## 1. 裁决

| 编号 | 裁决 |
|---|---|
| D31-1 | **暂停令生效**：`Idevance/frontend`（React + TypeScript）项目线**暂停（Paused）**。该线全部已授权/在途任务（[DEV-TASK-165](../任务/DEV-TASK-165-React前端架构与迁移设计.md)、[166](../任务/DEV-TASK-166-React前端交互设计.md)、[167](../任务/DEV-TASK-167-React前端第一阶段实现.md)、[169](../任务/DEV-TASK-169-React前端架构独立评审整改.md)、[170](../../../result/DEV-TASK-170/README.md)、[175](../任务/DEV-TASK-175-React前端统一Button公共组件实施.md)、[178](../任务/DEV-TASK-178-React前端第二批公共UI组件实施.md)）**Authorization → Suspended**（Owner 暂停令，2026-12-27）；**Status → Paused（按 Blocked 登记，本决策为阻断原因）**。暂停期间不得继续任何推进、评审、验收或接受新派发；**恢复须 Owner 单独明确决定**。 |
| D31-2 | **主线回归**：[Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend)（Vue 3）**恢复为唯一主线开发前端**（开发与运行的现行应用）。该仓所有在途工作（HCI-01 Goal-chat 前端线、通知面、团队自助面、全局过滤等）不受本决策影响，继续按各自任务契约推进。本决策终止「React 为唯一后续前端方向 / Vue 已放弃」的现行表述（根 README 等处以本决策为准，后续提交修正）。 |
| D31-3 | **暂停 ≠ 否决 ≠ 清理**：本决策**不关闭任何 PR、不删除任何分支/代码/文档、不合并、不部署、不修改 `Idevance/frontend` 仓库**，也不撤销已交付评审/归档的证据地位。已交付资产（架构候选与独立评审发现、交互设计候选、App Shell/认证/公共组件实现、共享组件路线）继续作为**已记录证据**保留。frontend 仓后续处置（PR 关闭/删除/归档/重启方案）属 Owner 单独决策，本决策不预设。 |
| D31-4 | **恢复前提**：如未来恢复 React 线，不得自动复活任何候选或继续旧分支——恢复后须先以恢复时点的最新基线（ai-pm-frontend 演进、ai-pm 后端、协议注册表、已验收 IA）重新评估范围与有效性，再按设计优先/协议优先流程重启。 |
| D31-5 | **不受影响面**：本决策不改变后端契约、协议注册表、已验收产品 IA（DEV-决策-020）、HCI-01 各设计任务（168/171/172/174）、以及任何非 React 线任务的授权与状态。React 线暂停不是对 ai-pm 后端或协议体系的任何裁决。 |
| D31-6 | **治理登记缺口（如实记录）**：DEV-TASK-170（React 认证实现）在 `docs/开发/任务/` 下无独立契约文档，仅有 [result/DEV-TASK-170/](../../../result/DEV-TASK-170/README.md) 归档与关联任务引用；该缺口在暂停登记时如实记录，不因暂停而补造契约。 |

## 2. 暂停时点冻结（2026-12-27）

用于后续任何恢复/处置决策的证据基线：

| 对象 | 冻结事实 |
|---|---|
| 本仓库主线 | `Idevance/dev-ai-om` `origin/main` = `e3b6db7b849fe92a141362b451c1282a9f9451f3` |
| frontend 仓 main | `Idevance/frontend` `main` = `2c371ad94a7f8a89be726ef42d6ea7c765fc587d`（SSH ls-remote，2026-12-27） |
| PR #7 — App Shell（DEV-TASK-167，feat/dev-task-167-app-shell-release-candidate） | **MERGED**（任务文档登记的「Draft PR #7 open, not merged」已被实际合并状态取代，如实修正） |
| PR #8 — IAM 认证与会话安全（DEV-TASK-170，feat/dev-task-170-auth） | **MERGED** |
| PR #9 — 统一 Button/IconButton（DEV-TASK-175，feat/dev-task-175-button-system） | **MERGED** |
| PR #11 — shadcn/ui + Base UI + Tailwind v4（DEV-TASK-178，feat/dev-task-178-shadcn-base-ui） | **OPEN**（Phase A–G 已交付，非 Draft；按 D31-3 保持原样，不合并不关闭） |
| PR #1–#6、#10 | CLOSED（迭代替代/方案取代，未合并） |
| React 线治理 issues | #54（165）、#55（166）、#56（167）、#58（169）、#67（175）、#68（178）——保持原样，不在本决策内关闭 |
| 各任务未完成门 | 165/169（独立复核与 Owner 验收）、166（独立 UX 评审）、167（独立评审与 Owner 验收）、175（Project Control Session 代码验收）、178（PR #11 验收）——全部**随暂停令冻结** |

## 3. 执行与登记

- 本决策落地为一组主线文档提交：本决策文件、项目文档（[frontend-react.md](../项目/frontend-react.md)）、六份任务文档状态、任务登记册/状态看板、根 README 修正与两份 V0.2 设计候选注记。
- 上述提交均为**登记/导航性质**；除状态登记外不产生新的实现授权或仓库动作。

## 4. 边界

- 本决策仅治理 dev-ai-om 文档状态与任务授权面；不触碰任何实现仓库。
- 暂停期间对 React 线的任何新动作（推进、合并、关闭 PR、删分支、恢复执行）均须 Owner 单独明确授权。

## 5. 修订记录

- 2026-12-27：首次记录（D31-1…D31-6 + 暂停时点冻结；Owner 决策依据为会话明示，无独立基准报告）。
