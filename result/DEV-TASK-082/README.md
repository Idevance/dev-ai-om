# result/DEV-TASK-082 — 1.0 alpha 单机部署方案与首次部署

- 任务：[DEV-TASK-082](../../docs/开发/任务/DEV-TASK-082-1.0-alpha-单机部署方案与首次部署.md)（In Progress，增量 1）
- 目录维护：项目控制会话（协调会话管理；执行者未经明确授权不得写入）
- 当前状态：**增量 1 候选稿已起草，Draft，未经独立评审，未经 Owner 确认**；不构成部署授权；在 10.1.1.20 上的任何操作需 Owner 单独明确授权

## 材料清单

| 材料 | 用途 | 创建日期 | 来源 | 验证状态 |
|---|---|---|---|---|
| [1.0-alpha-单机部署方案-草案-V1.md](1.0-alpha-单机部署方案-草案-V1.md) | 增量 1 主交付物：拓扑与最小服务集合、端口、镜像清单、环境变量/密钥清单、构建与启动、回滚、增量 2 预检清单、A1–A8 验收映射 | 2026-12-19 | 项目控制会话委派的起草智能体；基线 ai-pm master `ccd0fba8`、ai-pm-frontend main `4712ff2`、infra main `f7343c54` | **Draft**；协调会话抽查通过（JWKS 默认值 `main.rs:57-58`、`start.sh:238-239` 失效点、sem/artifact-service 为 public 仓库三点核实）；待独立评审 DEV-REVIEW-076 |
| [deploy-alpha/docker-compose.alpha.yml](deploy-alpha/docker-compose.alpha.yml) | ai-pm 四服务最小编排草案（拟落 ai-pm `infrastructure/alpha-single-node/`） | 2026-12-19 | 同上 | **Draft**；每文件顶部带草案标注；未经评审不得用于部署 |
| [deploy-alpha/lmms-overlay.yml](deploy-alpha/lmms-overlay.yml) | LMMS 最小差异片（不复制 infra 服务定义，仅覆盖 ports/env/volumes） | 2026-12-19 | 同上 | **Draft** |
| [deploy-alpha/.env.example](deploy-alpha/.env.example) | ai-pm 侧环境样例；只含 `__SET_BY_OPS__` 占位符（22 处） | 2026-12-19 | 同上 | **Draft**；协调会话扫描无真实凭据 |
| [deploy-alpha/gateway/pm.router.toml](deploy-alpha/gateway/pm.router.toml) | 网关 pm 路由草案（与 ai-pm 快照源文件逐字节一致，仅加草案头，据起草会话自查） | 2026-12-19 | 同上 | **Draft** |
| [deploy-alpha/gateway/egress_map.pm-api.toml](deploy-alpha/gateway/egress_map.pm-api.toml) | pm-api egress 静态映射草案 | 2026-12-19 | 同上 | **Draft** |
| [deploy-alpha/README.md](deploy-alpha/README.md) | 资产落仓路径建议（`infrastructure/alpha-single-node/`）、装配与启动说明 | 2026-12-19 | 同上 | **Draft** |

## 边界与提醒

- 这些材料是 ai-pm 仓库 `infrastructure/` 交付物的**草案**：进入 ai-pm 需 Owner 指定的执行者经 PR 提交；本目录的副本不是权威实现位置。
- 起草会话对 `D:\projects\ai-pm` 无写入权限，代码取证经只读快照完成；ai-pm-frontend 经 `git show` 固定读取。
- 密钥规则：任何文件只允许占位符；`alpha.env` 不入库、不进证据文件。
- 方案中的待 Owner 决定项（LMMS 镜像来源、rabbitmq 附带与否、端口终值、首管理员、alpha.env 保管人等）汇总在主文档 §14；评审后随 DEV-REVIEW-076 结论一并提交 Owner。
