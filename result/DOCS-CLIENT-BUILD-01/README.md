# DOCS-CLIENT-BUILD-01 执行结果索引

## 材料清单

| 材料 | 用途 | 创建日期 | 来源 | 验证状态 |
|------|------|----------|------|----------|
| 本 README（含执行报告） | 任务执行报告与证据索引 | 2026-12-21 | Idevance/docs feat/containerize-docs-site | 已执行，待 Owner 验收 |

## 来源与产物溯源

- 任务契约：DOCS-CLIENT-BUILD-01（Owner 派发，2026-12-21）
- 目标仓库：`Idevance/docs`，分支 `feat/containerize-docs-site`
- 执行前远端 HEAD：`8ffc902b3e0f4857b0a50a2fae3ae08c27fd096e`（与任务契约一致，已核验）
- 执行后远端 HEAD（本任务产物）：`301df19fba0364b1671756bc2f415b2dd73a7434`
- PR：https://github.com/Idevance/docs/pull/1（更新现有 PR，未新建）
- CI 证据：[run 50752509548](https://github.com/Idevance/docs/actions/runs/50752509548)，conclusion=success，headSha=301df19f

---

# 执行报告（任务 §7 全项）

## 1. 客户端环境

- Node.js：v24.16.0
- npm：11.13.0
- npm `replace-registry-host`：`npmjs`（默认值，registry 主机替换机制成立的前提）

## 2. Registry 连通性验证

- `npm ping --registry http://10.1.1.12:14873/` → PONG 34ms
- `GET http://10.1.1.12:14873/vitepress`（未带认证）→ HTTP 200，匿名可读
- 客户端用户级 `.npmrc` 已含 `//10.1.1.12:14873/:_authToken`（既有安全认证配置；未复制进仓库/Dockerfile/镜像层）

## 3. 关键方案决策：锁文件 registry 可移植性（Owner 请重点关注）

任务约束存在一处需要显式调和的张力：

- §3 要求使用内部 Registry（`http://10.1.1.12:14873/`）；
- §9 要求 GitHub Actions 构建通过——而 PR CI 运行在 GitHub 托管 runner（`ubuntu-latest`，历史 run 21–31s 级别）上，**物理上不可达私有地址 10.1.1.12**。

采用方案：锁文件 resolved URL 锚定 npmjs 默认源（可移植锚点），安装时由 npm `replace-registry-host=npmjs` 默认机制按各环境配置替换主机：

| 环境 | 配置 | 实际拉取源 | 验证方式 |
|------|------|-----------|----------|
| 客户端 npm ci | `--registry http://10.1.1.12:14873/` | **内部 Registry** | `--loglevel=http` 日志逐条证实 `GET 200 http://10.1.1.12:14873/<pkg>/-/<pkg>-<ver>.tgz` |
| GitHub Actions npm ci | 无（npm 默认） | registry.npmjs.org | 本机以 `--registry https://registry.npmjs.org/` 模拟复现 + 远端 run 50752509548 success |
| Docker 构建阶段 | `RUN npm ci --registry=http://10.1.1.12:14873/`（仅地址、无凭据） | **内部 Registry** | 同主机替换机制 + 匿名可读实证；镜像构建本身按 §8 未执行 |

效果：客户端与 Docker 构建阶段确证走内部 Registry（满足 §3/§5），GH Actions 保持公共默认源可构建（满足 §9）。未擅自改用公共 Registry 替代内部 Registry——公共源仅用于 CI 这一内部 Registry 结构性不可达的环境（与改动前 CI 行为一致，非本次变更引入）。

## 4. 锁文件生成结果（§4.3–4.4）

- 命令：`npm install --package-lock-only --ignore-scripts --no-audit --no-fund --registry=https://registry.npmjs.org/`
- 产物：`package-lock.json`（91,129 字节，lockfileVersion 3，174 个 packages 条目，173 项含 resolved）
- 完整性：vitepress 1.6.4 及全部传递依赖（含 vite、vue 3.5.48 等）均已解析，0 个未解析项

## 5. npm ci 执行结果（§4.5）

- 内部 Registry 源：成功，全部 tarball 实际拉取自 `10.1.1.12:14873`（http 日志证据）
- npmjs 源模拟（GH Actions 等价环境，先 `rm -rf node_modules`）：成功，`added 126 packages`
- 附带信息（超出本任务范围，仅供 Owner 决策）：npm audit 报告 3 个漏洞（2 moderate，1 critical）

## 6. docs:build 执行结果（§4.6）

- 内部 Registry 依赖安装后：`vitepress build docs` 成功，1.80s
- npmjs 模拟安装后复跑：成功，1.69s

## 7. 构建产物检查（§4.7）

- `docs/.vitepress/dist/index.html` 存在，合法 HTML（`lang="zh-CN"`，title `Idevance`，generator VitePress v1.6.4）
- 产物树含 `404.html`、`assets/`、`concepts/`、`guide/`、`system/`、`hashmap.json` 等

## 8. 修改文件清单（§6 提交范围）

| 文件 | 变更 |
|------|------|
| `package-lock.json` | 新增（依赖锁定） |
| `.github/workflows/docs-build.yml` | `npm install` → `npm ci`（仅此一行） |
| `Dockerfile` | `COPY package.json ./` → `COPY package.json package-lock.json ./`（npm ci 必需锁文件）；`RUN npm install` → `RUN npm ci --registry=http://10.1.1.12:14873/`（仅地址、无凭据，附注释说明 TB-012 约束语境） |

- 差异核查：`git status` + `git diff` 确认无文档内容、业务代码或其他无关配置变更
- Commit：`301df19fba0364b1671756bc2f415b2dd73a7434`，提交信息 `build: lock docs dependencies for reproducible builds`
- 推送：SSH（`8ffc902..301df19`），原分支原 PR，未创建新 PR

## 9. GitHub Actions CI 结果（§7 末项）

- Run：[50752509548](https://github.com/Idevance/docs/actions/runs/50752509548)，`Documentation build` / pull_request
- 结论：**success**，headSha = `301df19f`
- PR #1 statusCheckRollup：`build` = SUCCESS
- 非阻塞告警（预存在，未处理，供参考）：actions/checkout@v4、actions/setup-node@v4 目标 Node 20 已被强制以 Node 24 运行的 deprecation 注解

## 10. 观察项与边界（如实披露）

1. **`.gitignore` 锚定缺口（预存在，未修）**：根 `.gitignore` 的 `.vitepress/dist` 模式含斜杠被锚定到仓库根，实际产物 `docs/.vitepress/dist/` 不被忽略、显示为 untracked。本次未提交 `.gitignore` 修改（§6 允许清单未含该文件），产物未入库。
2. **Docker 镜像构建/推送未执行**（§8 禁止项）：Dockerfile 变更仅经文本核查 + 本机 npm ci 行为实证（主机替换 + 匿名可读），真实 docker build 留待后续授权任务。
3. **边界遵守**：未改 deploy 仓库、未部署服务器、未合并 PR；锁文件生成、两次 npm ci、两次 docs:build 均实际执行，无任何未执行项标记为 PASS。
4. **未提交用户 `.npmrc`/任何 token**；Dockerfile 内仅含不含凭据的 Registry 地址（§5 允许形式）。

## 11. 完成状态

任务 §9 完成条件已满足：PR #1 具备可复现的 npm 依赖安装方式，客户端构建与 GitHub Actions 构建均通过。等待 Owner 验收（不合并）。
