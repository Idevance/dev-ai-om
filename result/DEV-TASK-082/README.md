# result/DEV-TASK-082 — 1.0 alpha 单机部署方案与首次部署

- 任务：[DEV-TASK-082](../../docs/开发/任务/DEV-TASK-082-1.0-alpha-单机部署方案与首次部署.md)（In Progress，增量 4 归档收尾中）
- 目录维护：项目控制会话（协调会话管理；执行者未经明确授权不得写入）
- 当前状态：**增量 3 完成首次部署（2026-12-20，A1–A6 达成，A4 浏览器侧/A8 待 Owner）；增量 4 归档进行中。2026-12-20 运行事件已闭环并归档（[preflight/15](preflight/15-运行事件-登录故障修复与前端重部署-2026-12-20.md)）：登录故障根因修复（网关 perm_epoch 毒键 + iam-outbox-publisher RabbitMQ 凭据错位，积压清零）+ 前端口令 trim 修复重部署（ai-pm-frontend main `9b0235d`，PR #11）；Owner 裁决「不切换 full-dev，修复 alpha 为主」。逐日明细以任务文件 §11 Status log 为权威。**

## 材料清单

| 材料 | 用途 | 创建日期 | 来源 | 验证状态 |
|---|---|---|---|---|
| [1.0-alpha-单机部署方案-草案-V1.md](1.0-alpha-单机部署方案-草案-V1.md) | 增量 1 主交付物：拓扑与最小服务集合、端口、镜像清单、环境变量/密钥清单、构建与启动、回滚、增量 2 预检清单、A1–A8 验收映射 | 2026-12-19 | 项目控制会话委派的起草智能体；基线 ai-pm master `ccd0fba8`、ai-pm-frontend main `4712ff2`、infra main `f7343c54` | 第一轮 blob `aee56414` → 修订 `2fe893e6` → **评审闭环最终 PASS @ `5b55f649`**（DEV-REVIEW-076：一轮 PWC → 定向复核（两 P2 CLOSED + 残留）→ 单点确认全部 CLOSED） |
| [DEV-REVIEW-076-独立-评审-结果-2026-12-19.md](DEV-REVIEW-076-独立-评审-结果-2026-12-19.md) | 第一轮独立评审原样报告：结论 PASS WITH CONDITIONS；含 A1–H2 逐条回答、B/D1/C2/F2 出处核对表、未核实披露 | 2026-12-19 | 全新上下文只读评审代理（DEV-REVIEW-076-IND），目标 blob `aee56414`；评审请求 `docs/开发/评审/DEV-REVIEW-076-…-2026-12-19.md` | 评审者自报只读、未推送、未运行构建；事实底座独立复核成立 |
| [DEV-REVIEW-076-定向-复核-结果-2026-12-19.md](DEV-REVIEW-076-定向-复核-结果-2026-12-19.md) | 同评审者对修订后 blob `2fe893e6` 的定向复核：F-01/F-02 CLOSED；F-03/F-05 残留（单行量）+ NEW-1（`!override` 误用提示，P3） | 2026-12-19 | 同一评审代理（DEV-REVIEW-076-IND） | 残留已处置（blob `5b55f649`） |
| [DEV-REVIEW-076-单点-确认-结果-2026-12-19.md](DEV-REVIEW-076-单点-确认-结果-2026-12-19.md) | 同评审者对残留处置的单点确认：**全部 CLOSED，评审闭环** | 2026-12-19 | 同一评审代理（DEV-REVIEW-076-IND） | 协调会话对照处置提交核过一致性 |
| [deploy-alpha/docker-compose.alpha.yml](deploy-alpha/docker-compose.alpha.yml) | ai-pm 四服务最小编排草案（拟落 ai-pm `infrastructure/alpha-single-node/`） | 2026-12-19 | 同上 | **Draft**（随方案评审闭环；进 ai-pm 仓库需 Owner 指定执行方，合并须 Owner 批准） |
| [deploy-alpha/lmms-overlay.yml](deploy-alpha/lmms-overlay.yml) | LMMS 最小差异片（不复制 infra 服务定义，仅覆盖 ports/env/volumes） | 2026-12-19 | 同上 | **Draft** |
| [deploy-alpha/.env.example](deploy-alpha/.env.example) | ai-pm 侧环境样例；只含 `__SET_BY_OPS__` 占位符（22 处） | 2026-12-19 | 同上 | **Draft**；协调会话扫描无真实凭据 |
| [preflight/15-运行事件-登录故障修复与前端重部署-2026-12-20.md](preflight/15-运行事件-登录故障修复与前端重部署-2026-12-20.md) | 2026-12-20 运行事件事实汇编：间歇性登录故障根因链（perm_epoch 毒键 ← 未标记 outbox 事件 ← publisher 凭据错位）与三步修复、前端口令 trim 修复（PR #11 `9b0235d`）经 alpha 管道重部署与带空格密码浏览器验证、full-dev 不切换裁决、回滚要点 | 2026-12-20 | 项目控制会话（Owner「先做无法登录，请检查10.1.1.20」→「不切换。修复 alpha 为主」→ 归档指示）；来源提交 ai-pm-frontend `036d809`/merge `9b0235d`、节点镜像 `b01ee4a691a8` | 浏览器登录复测通过；毒键监视 6/6 全净；outbox NULL 行清零 |
| [deploy-alpha/gateway/pm.router.toml](deploy-alpha/gateway/pm.router.toml) | 网关 pm 路由草案（与 ai-pm 快照源文件逐字节一致，仅加草案头，据起草会话自查） | 2026-12-19 | 同上 | **Draft** |
| [deploy-alpha/gateway/egress_map.pm-api.toml](deploy-alpha/gateway/egress_map.pm-api.toml) | pm-api egress 静态映射草案 | 2026-12-19 | 同上 | **Draft** |
| [deploy-alpha/README.md](deploy-alpha/README.md) | 资产落仓路径建议（`infrastructure/alpha-single-node/`）、装配与启动说明 | 2026-12-19 | 同上 | **Draft**；R-1/R-2 残留已在闭环处置中修正 |

## 边界与提醒

- 这些材料是 ai-pm 仓库 `infrastructure/` 交付物的**草案**：进入 ai-pm 需 Owner 指定的执行者经 PR 提交；本目录的副本不是权威实现位置。
- 起草会话对 `D:\projects\ai-pm` 无写入权限，代码取证经只读快照完成；ai-pm-frontend 经 `git show` 固定读取。
- 密钥规则：任何文件只允许占位符；`alpha.env` 不入库、不进证据文件。
- 方案中的待 Owner 决定项（LMMS 镜像来源、rabbitmq 附带与否、端口终值、首管理员、SWAGGER 关闭、alpha.env 保管人等）汇总在主文档 §14.3；评审闭环后随 DEV-REVIEW-076 结论一并提交 Owner。评审者提示最关键的四项：#1 LMMS 镜像来源（直接关系 A-3/A-4 硬规则）、#2 rabbitmq+iam-outbox-publisher 是否附带、#3 端口终值（依赖增量 2 预检）、#4 首管理员人选。
