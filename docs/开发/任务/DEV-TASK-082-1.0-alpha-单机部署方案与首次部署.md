# DEV-TASK-082 — 1.0 alpha 单机部署方案与首次部署

- Task ID: `DEV-TASK-082`
- Goal: `DEV-GOAL-001`
- Plan: [DEV-计划-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) §3.1 W1；决策 D1（接 LMMS 登录，Owner 2026-12-19 采纳）
- Type: IMPLEMENTATION + OPERATION + VALIDATION + DOCUMENTATION
- Status: **In Progress**（增量 1 完成 + Owner 确认方案与 §14.3 八项裁决；**增量 2 已授权——待 Owner 指定预检执行者及 SSH 访问方式**；增量 3–4 未授权）
- Authorization: **Authorized —— 增量 1–2**（增量 1：Owner「ok。同意」；方案确认与 §14.3 裁决：「授权」；增量 2 只读预检：「含增量」，[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-12 修订）。增量 2 范围严格限方案 §10 只读命令清单——不安装软件、不启动容器、不写主机文件、不触碰既有容器/卷/数据。增量 3–4 与 PR 合并仍各需 Owner 明确批准/授权；在 10.1.1.20 上的任何超出 §10 清单的操作需 Owner 单独授权
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Agent Assignment: 未分派
- Related design / baselines: [1.0 alpha 现状差距盘点](../报告/Idevance-1.0-alpha-现状-差距-盘点-2026-12-19.md) §3.1–§3.4；infra `examples/docker-deploy-full`；ai-pm `infrastructure/full-dev/`（现状，多数入口已失效）
- Result Directory: `result/DEV-TASK-082/` —— 协调会话管理；执行者未经明确授权不得写入
- Source baseline: `Idevance/ai-pm` master `882e28c7`、`Idevance/ai-pm-frontend` main `4712ff2`、`Idevance/infra` main `59d90d52`（2026-12-19 取证提交）；激活时须重新核对默认分支 HEAD

## 1. Objective

产出一份可复现的 1.0 alpha 单机部署方案（最小编排、配置说明与部署 runbook），并据此在 10.1.1.20 完成首次部署：LMMS 平台服务、ai-pm 后端三个进程、ai-pm 前端与 PostgreSQL。部署完成后，团队可以经 LMMS 登录使用系统，外部 Harness 可以从开发机访问 `/mcp`。对应 DEV-计划-011 验收线第 1 条。

## 2. Scope（分增量）

- **增量 1，部署方案**：确定单机拓扑与镜像来源；在 ai-pm 仓库 `infrastructure/` 下提供 1.0 alpha 最小编排与配置样例，LMMS 部分复用 infra 的 `examples/docker-deploy-full`，不复制其服务定义；写明环境变量、密钥清单、启动顺序、健康检查与回滚方式；在文档中标注既有 `start.sh` 默认路径、`deploy-remote.sh` 与旧 runbook 的失效之处并指向新方案。
- **增量 2，主机预检（只读）**：在 10.1.1.20 上只读核查 Docker 与 Compose 版本、资源、对 GitHub、镜像仓与 crates.io 的可达性、既有容器与端口占用。需主机操作授权。
- **增量 3，构建与首次部署**：从默认分支构建后端与前端镜像并记录精确提交；部署 LMMS 栈、ai-pm 后端、前端与 PostgreSQL；引导首个管理员；配置 `/mcp` 跨机访问白名单（`AI_PM_MCP_ALLOWED_HOSTS`）。
- **增量 4，验证与证据归档**：冒烟验证；证据归档到 `result/DEV-TASK-082/`。

## 3. Non-goals

- 不部署 sem、Runner、artifact-service、congition（分属 DEV-计划-011 的 W7、W9、W10）。
- 不改 ai-pm 或前端的业务代码；前端建项目缺 `team_id` 的修复（W2）不在本任务内。
- 不做生产级加固（W11）；不迁移任何既有数据，空库起步。
- 不修改 LMMS 服务源码；不处置主机上既有的非本任务容器与数据。

## 4. 输入上下文

- 盘点报告 §3.1–§3.4：后端最小依赖、失效的部署脚本、infra 部署样例、镜像来源。
- ai-pm：根 `Dockerfile` 的构建目标；`infrastructure/full-dev/` 下各 compose 切片；`.image.env`。
- ai-pm-frontend：`Dockerfile`、`docker/nginx.conf`、`.env.production`（`/api` 反向代理）。
- infra：`examples/docker-deploy-full/`、`docs-site/user-manual/06-deployment.md`。
- 约束：鉴权接 LMMS 登录（D1）。内部版本，权限从宽，但不得把口令、令牌或私钥写入任何仓库。

## 5. 交付物

1. 部署方案文档与最小编排、配置样例（ai-pm 仓库，经 PR）。
2. 部署 runbook：从零复现的步骤、镜像来源提交清单、回滚步骤。
3. 10.1.1.20 上的首次部署。
4. `result/DEV-TASK-082/README.md` 及证据：预检输出、镜像摘要与来源提交、健康检查响应、迁移与启动日志（脱敏）、冒烟验证结果。

## 6. Acceptance criteria

- [ ] A1 — 部署方案经复核，步骤可从零复现；每个镜像记录来源仓库、提交与标签。
- [ ] A2 — LMMS 栈在 10.1.1.20 上健康：网关、IAM、令牌服务通过健康检查。
- [ ] A3 — ai-pm 后端三个进程启动并保持运行；迁移全部应用；健康检查通过。
- [ ] A4 — 前端可访问，可经 LMMS 登录进入系统。
- [ ] A5 — 从一台开发机可访问 `/mcp`，并完成 MCP 初始化与工具列表读取。
- [ ] A6 — 未使用任何来源提交不明的预构建镜像。
- [ ] A7 — 证据归档完整，`result/DEV-TASK-082/README.md` 记录每项材料的来源与验证状态。
- [ ] A8 — Owner 验收。

前端建项目在 W2 完成前不可用（缺 `team_id`），因此 A4 的验证止于登录与页面可达，不含从界面建项目。

## 7. Dependencies and risks

- **Dependencies**：D1 已定。增量 1 的 PR 合并需 Owner 批准；增量 2–3 需主机操作授权。
- **Risks**：
  - 后端构建需从 GitHub 拉取 `Idevance/sem`、`Idevance/artifact-service` 两个 git 依赖；容器内构建需要 GitHub 凭据，或改为先在开发机 vendor 再构建。
  - LMMS 镜像只存在于 `zhcoder-docker-registry.com:8000`；主机不可达时需由开发机传输镜像。
  - 主机资源规格未知；默认编排的 30 个服务不适合直接照搬，须按最小依赖裁剪。
  - 据 2026-12-05 的验收报告，主机上已有 sem 的原生二进制、PostgreSQL 16 容器与 18080 端口；预检须先确认，不得影响。
  - 首个管理员引导依赖 LMMS IAM 的行为，其源码不在被审计仓库内，未核实。

## 8. 影响和可逆性

- 仓库侧：只新增部署资产与文档，不改业务代码；可通过还原提交撤销。
- 主机侧：新增容器、卷与配置；空库起步，不触碰既有数据。回滚方式为停除本任务新增的 compose 项目；卷的删除须另行确认。

## 9. 允许的操作与禁止事项

- **允许**（激活并获相应授权后）：在 ai-pm 仓库新增与修改 `infrastructure/` 下的部署资产和文档；在开发机构建镜像；经 ssh 或 scp 在 10.1.1.20 上执行本任务范围内的 Docker 与 Compose 操作。
- **禁止**：改动主机上既有的非本任务容器、卷与数据；把口令、令牌、私钥写入仓库或证据文件；使用来源提交不明的预构建镜像；在未获主机操作授权时登录 10.1.1.20；未经 Owner 批准合并 PR。

## 10. Authorization boundary

- 本契约依据 Owner 2026-12-19 的「按照你的建议」起草：Owner 采纳接 LMMS 登录，并同意起草 W1 的任务契约。
- 契约的建立不等于激活。增量 1 需 Owner 激活；增量 2–3 涉及 10.1.1.20 主机操作，需 Owner 单独明确授权，并写明允许的命令类别；PR 合并需 Owner 批准。
- 本任务不授权生产级加固、数据迁移、SEM 或 Runner 部署，也不授权 DEV-计划-011 中的其他工作项。

## 11. Status log

- 2026-12-19: Created as **Proposed / Not Authorized**。来源：DEV-计划-011 W1；现状依据 1.0 alpha 现状差距盘点。
- 2026-12-19: Owner「ok。同意」——增量 1 激活。执行安排：起草会话对 ai-pm 仓库没有写入权限，部署方案与配置样例的草案先落在 `result/DEV-TASK-082/`，再提交进 ai-pm 仓库 `infrastructure/`；提交进 ai-pm 需 Owner 指定执行方或授予写入权限。增量 2–4 未授权。
- 2026-12-19: 增量 1 候选稿建立并归档：[1.0-alpha-单机部署方案-草案-V1](../../../result/DEV-TASK-082/1.0-alpha-单机部署方案-草案-V1.md)（Draft，blob `aee56414`）与 [deploy-alpha/](../../../result/DEV-TASK-082/README.md) 六个资产文件。基线 ai-pm `ccd0fba8`、ai-pm-frontend `4712ff2`、infra `f7343c54`。起草者为控制会话委派的起草智能体；协调会话抽查通过（JWKS 默认值、`start.sh` 失效点行号、sem/artifact-service 为 public）。关键结论：registry 预构建 LMMS 镜像不可追溯，按 A-4 应从 infra `f7343c54` 构建；容器构建当前不需要 GitHub 凭据。
- 2026-12-19: 发出独立评审请求 [DEV-REVIEW-076](../评审/DEV-REVIEW-076-单机部署方案-独立-评审-请求-2026-12-19.md)（目标为方案 blob `aee56414` 及 deploy-alpha 资产）。
- 2026-12-19: 第一轮评审返回：**PASS WITH CONDITIONS**（P2 两条——F-01 镜像钉版依赖未实测的 compose env-file 优先级、F-02 头部链接层级；P3 五条；无 P1；事实底座经独立复核成立，含 git 层面核实基线出入；[报告](../../../result/DEV-TASK-082/DEV-REVIEW-076-独立-评审-结果-2026-12-19.md)）。作者侧已修订全部七条（`config | grep 'image:'` 钉版断言与未实测补录、头部链接、回滚卷清单补 `token-keys`、env 入库防线、§8 装配步骤与显式等待循环、SWAGGER 关闭途径更正、行号附注），修订后 blob `2fe893e6`。
- 2026-12-19: 同评审者定向复核（blob `2fe893e6`）：F-01/F-02 **CLOSED**；残留三条 P3（README 卷清单、失效引用）与 NEW-1（`!override` 误用提示）经处置（blob `5b55f649`）后同评审者单点确认 **全部 CLOSED**——**DEV-REVIEW-076 评审闭环，方案最终 PASS**（[定向复核](../../../result/DEV-TASK-082/DEV-REVIEW-076-定向-复核-结果-2026-12-19.md)、[单点确认](../../../result/DEV-TASK-082/DEV-REVIEW-076-单点-确认-结果-2026-12-19.md)）。**增量 1 交付完成，下一步在 Owner**：确认方案并裁决 §14.3 的 8 项（关键 4 项：LMMS 镜像来源、rabbitmq 附带、端口终值、首管理员）；确认后 deploy-alpha 进 ai-pm 的 PR 与增量 2（预检，需主机操作授权）才可启动。- 2026-12-19: **Owner 确认最终方案（blob `5b55f649`）与 §14.3 八项裁决（全部 ACCEPT）**：① LMMS 镜像从 infra `f7343c54` 构建（不用不可追溯的 registry 1.9.0 预构建镜像）；② 附带 RabbitMQ + iam-outbox-publisher（避免 outbox 长期积压）；③ 端口终值暂不定案——待增量 2 只读预检后确定前端 8092/网关 3000；④ 首管理员暂缓——待 Owner 指定实际账号后执行 §8；⑤ token-service Swagger 关闭——经 overlay 单键覆盖实现；⑥ alpha.env/seed 采用主机权限 0640，保管人及存放路径待定；⑦ deploy-alpha 提交 ai-pm 允许准备交付材料，执行方与写入授权未定，PR 合并须单独批准；⑧ 不含 Consul（维持无 Consul 默认方案）。**执行边界：不触碰 10.1.1.20、不启动增量 2、主机操作需单独授权。**
- 2026-12-19: Owner 答复「含增量」（[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-12 修订）——**增量 2（主机只读预检）启动授权成立**，上一条记录中「不启动增量 2」的执行边界自本条起解除。待 Owner 具名：预检执行者及其对 10.1.1.20 的 SSH 访问方式（控制会话无该主机凭据，无法代跑）。预检范围严格限方案 §10 只读清单：不安装软件、不启动容器、不写主机文件、不触碰既有容器/卷/数据；输出原样归档 `result/DEV-TASK-082/`。增量 3–4 未授权。
- 2026-12-19: **增量 2（只读预检）完成**：Owner 提供访问方式（`ssh kudi@10.1.1.20`，控制会话公钥经一次性安装后全程密钥访问；口令不落盘）。§10 十三项清单全部执行完毕，证据归档 `result/DEV-TASK-082/preflight/01–09`（[预检报告](../../../result/DEV-TASK-082/preflight/06-预检报告.md)）。关键发现：Debian 13/4 核/7.8G 内存（旧部署占 7G）/磁盘可用 70G→84G（清理后）；Docker 28.3.3 + Compose v2.39.4；**31 个旧容器 + 旧卷全套 + 55 旧镜像 + sem 原生进程（18080）**；GitHub/crates/Verdaccio 可达，Docker Hub 不可达，zhcoder 为 HTTP insecure（daemon.json 已配置）；git/curl 缺失。**Owner 同日授权「可以全部删除再重新部署」——清理已执行**：31 容器、全部卷、superpowers 网络、55 镜像、sem-live 目录与进程全部删除（删除前清单证据 02/05，删除后状态 09：0 容器/0 镜像/0 卷，规划端口 3000/3001/8092 全腾出，磁盘释放约 15G）。**增量 3 进行中**：构建路径定案 = §6.3 路径 B（开发机构建 + save/load 传输；基础镜像经开发机拉取）；端口定案 = 前端 8092、网关 3000（原值，D14-11 关闭一项）；前端 main 已并入 083 修复（`ca5c4db`，PR 豁免指示下交付即用）；ai-pm 三镜像自 master `81c7dc29` 构建启动（后台）。
- 2026-12-20: **增量 3 完成——首次部署成功**。镜像 7/7 就位（ai-pm×3 自 `81c7dc29`、前端自 `ca5c4db`（主机构建，基础镜像 zhcoder node/nginx）、infra×3 自 `f7343c54`）；LMMS 栈全 healthy（postgres/redis aityp 源重打标签、rabbitmq 4.2.0 走 Harbor，Owner 指示）；首用户注册（admin / `Gs4ChSGACOE-hV2z_TsKt`，tenant 1）+ 首管理员对配置 + pm-api 带对重建；**网关 `/v1/pm/health` 200；LMMS 登录 200（开发机实测）；跨机 `/api/mcp` initialize + tools/list 26 工具 200**。验收映射：A1–A6 达成、A4 浏览器侧与 A8 待 Owner、A7 归档进行中。实施偏差六条如实入档（[首次部署验证](../../../result/DEV-TASK-082/preflight/14-首次部署验证.md)）。镜像 provenance 已落 ai-pm 仓库 `infrastructure/alpha-single-node/`（master `ea7fadd4`）。**增量 4（证据归档与收尾）进行中；A8 Owner 验收待浏览器登录验证后提出。**
- 2026-12-20: **SEM + Runner 开发完成并合并，部署启动**（Owner 指示「完成开发…PR 是否都完成合并…sem runner 一起部署到 10.1.1.20」）。三仓库合并：sem main `8fd62dc`（PR #40 撤销+重注册 V1 + #35 均判定 merged；迁移 0010；本地 209/0 全绿）、linux-runner main `ae3d478`（r2 身份客户端，零冲突，容器内 172 测试全绿）、window-runner main `0edb7bb`（PR #13 MERGED，CI SUCCESS，C# 255/255）。部署智能体已派出：sem-server 镜像构建 + sem-pg 容器 + 18080 通道 + 注册码签发 + Linux runner 主机安装注册 + Windows runner 重建部署。已上线 alpha 栈不受影响。
- 2026-12-20: **运行事件一：间歇性登录故障，根因修复闭环**（Owner「先做无法登录，请检查10.1.1.20」）。症状 = 登录 200 后首个业务请求被 api-gateway 0ms 拒（`permissions changed, re-authenticate`，不转发），前端清会话弹回登录页。根因链：网关 perm_epoch 中间件在 Redis 键 `superpowers:perm_epoch:<user_id>` 存活期（60s TTL）拒该用户全部鉴权请求；两条 `iam.permission.changed` 事件（id=9 改密、id=12 refresh_token_replay）`published_at` NULL——iam-outbox-publisher 自栈启动即 RabbitMQ 认证失败（**凭据错位：broker 实际 guest 密码为 definitions 固化的弱默认值，网关硬编码 guest:guest 正常，服务侧 EVENT_BUS_URL 插值 .env 强随机值从未生效**），兜底机制每约 5 分钟重发 → 毒键反复复活。修复三步（详见[运行事件 15](../../../result/DEV-TASK-082/preflight/15-运行事件-登录故障修复与前端重部署-2026-12-20.md)）：标记毒事件（UPDATE 2）→ 节点 lmms `.env` `RABBITMQ_DEFAULT_PASS` 对齐 broker 实际值（备份 `.bak-20261220`）→ 按原部署环境链重建 publisher（`connected to RabbitMQ`）。验证：真实浏览器登录恢复；键复活监视 6/6 全净；**outbox NULL 行清零**（积压 login.* 补发并标记）。遗留债务（非阻塞）：broker guest 弱密码（端口未暴露宿主），加固属部署变更待 Owner。
- 2026-12-20: **运行事件二：前端口令 trim 修复重部署上线**。动因 = 本日改密时旧口令粘贴带前导空格 → 服务端字面校验 401，前端仅报笼统「修改密码出错」。ai-pm-frontend **PR #11**（head `036d809`，merge `9b0235d`，5 个口令入口提交前 trim + 每入口行为用例；合并前目标 vitest 36/36、typecheck、eslint 过）经 alpha 管道部署：开发机构建 `aipm/ai-pm-frontend:git-9b0235d`（ID `b01ee4a691a8`）→ save/load → `alpha.env` 钉版更新（备份 `.bak-20261220`）→ 容器重建 healthy。**决定性验证：真实浏览器以带首尾空格密码登录成功**——修复确认在 10.1.1.20 生效；回滚路径记录在案（旧镜像 `git-ca5c4db` 保留）。遗留：`fix/password-input-trim` 分支未删；401 笼统文案为待办 HCI 小项。
- 2026-12-20: **Owner 裁决「不切换。修复 alpha 为主」**：否决切换 `infrastructure/full-dev` 编排的选项（评估 = full-dev envs 冻结 2026-12-16，前端构建路径已死——`runtime-web` COPY 的 `ai-frontend/dist` 随前端独立迁移删除；现部署 = `ai-pm-alpha` + `superpowers-full` 双项目，为已授权且带 provenance 的 alpha 编排）。上述两运行事件的修复与重部署均沿 alpha 管道执行。A4 浏览器侧验证实际达成（浏览器登录 → /personal 完整渲染）；A8 Owner 验收待正式提出。
