# DEV-TASK-053 — AI-PM 前端仓库迁移执行报告

- 日期：2026-12-12
- 执行者：ZCode（Agent 执行端，Windows 本地 Git 客户端）
- 任务契约：[docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md](../../docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md)
- 状态：执行完成，待独立验收（本报告为候选证据，不等于验收）

## 1. 源仓库 HEAD

- 仓库：`Idevance/ai-pm`（`git@github.com:Idevance/ai-pm.git`）
- 分支：`master`
- 迁移基线（实际 HEAD，与预期基线一致，未发生变化）：
  **`d01825638e0f21520191ca31239a2a37263ba281`**
  （2026-12-12T03:39:38Z，"Merge pull request #58 from Idevance/ci/tiered-testing"）
- 克隆方式：独立临时目录全新 clone（`C:\projects\tmp-dev-task-053\ai-pm-source`，65.8 MiB 单 pack，2366 提交/全分支）
- 迁移前检查全部通过：
  - 目标仓库 `Idevance/ai-pm-frontend` 迁移前为**空仓库**（`git ls-remote` 返回 0 个 ref；GitHub 元数据：private，default branch `main`，created 2026-12-12T05:05:12Z）
  - `.env.*` 完整历史扫描：`ai-frontend/.env.{development,production,staging,test}` 全历史共 **6 个不同 blob**，逐一人工检查——全部只有端口/路径/路由模式/mock 开关等非敏感配置，**无任何凭据、密钥**；`ai-frontend/.npmrc` 全历史共 2 个 blob（新旧 registry 地址），**只有 registry URL，无 token**；无 pem/key/p12/secret 类文件名（命中项均为设计 token CSS 与应用代码）
  - `git-filter-repo` 可用：pip 安装，版本 `a40bce548d2c`

## 2. 目标仓库 HEAD

- 仓库：`Idevance/ai-pm-frontend`（`git@github.com:Idevance/ai-pm-frontend.git`）
- 分支：`main`
- 推送前本地 HEAD：**`66425e7a0539f6bc637e80b3459ab78af861d821`**
  （9 个迁移提交的最顶端，见 §3/§4；推送后远端 main 应与本 HEAD 逐字节一致，推送后核验见 §9）
- 仓库保持 **private**；未做任何仓库设置、分支保护或 CI 配置变更

## 3. Git 历史迁移方式与验证

### 3.1 方式

```
git clone git@github.com:Idevance/ai-pm.git            # 全新克隆
git filter-repo \
  --path ai-frontend/ \
  --path scripts/sync-vditor-assets.js \
  --path scripts/check-prism-tokens.js \
  --path scripts/check-i18n-namespace.js \
  --path scripts/check-i18n-hardcode.js \
  --path scripts/i18n-hardcode-baseline.json \
  --path .github/workflows/frontend-ci.yml \
  --refs master
```

（filter-repo 版本 `a40bce548d2c`；提取范围按任务派发指定的 7 个路径——比 `--subdirectory-filter ai-frontend` 多保留了前端专属门禁脚本与 frontend-ci 工作流，方向与任务契约 §2.2/§2.3 一致）

### 3.2 提交数量与映射

- 源 `master` 全历史：1999 提交；涉及提取路径的 full-history：**314** 提交
- 过滤后保留：**296** 提交（18 个路径相关 merge 因过滤后为空被剪除——全部是纯后端文档合并；其余 ~1685 个纯后端提交按预期剪除）
- commit mapping（filter-repo 旧→新完整映射，2000 行）：`evidence/commit-map.txt`
- 迁移前源侧预期提交清单（279 个非 merge 路径提交）：`evidence/pre-filter-commits.txt`

### 3.3 一一对应验证（脚本 `evidence/verify-final.py`，输出 `evidence/verify-final-output.txt`）

对 296 个迁移提交逐项核验：

- **1:1 映射**：每个新提交唯一对应一个源提交，无多对一、无凭空提交；296/296 全部有源对应，0 个额外提交
- **元数据 100% 保留**：author name/email/date、committer name/email/date 逐字段一致（296×6 字段全等）
- **提交说明**：293 个逐字节一致；**3 个**仅差提交信息内嵌的旧短 SHA → 新短 SHA（`8ccdaacc→a166dea1`、`edd1a07d→6985126a`、`9f8a058→34ba798`）——这是 filter-repo 的内建行为（信息内引用重写，使交叉引用在迁移后仍指向同一逻辑提交），逐条核验为纯 SHA 替换
- **父子结构**：292/296 与 filter-repo 规范语义（pruned 父引用按 first-parent 链折叠 + `--prune-degenerate=auto` 语义）完全一致；**4 个**提交的 pruned 父引用折叠到了同一血统上另一个更近的存活祖先（`b17018be`/`350a3c91`/`a8af4ddc`/`469fb7f8`）——逐个核验"实际父=该提交祖先"，关系保持；这是任何路径提取重写（filter-repo/filter-branch/BFG）共有的拓扑折叠，已在验证脚本中登记为已知项并断言恰好为这 4 个
- **内容一致性**：filtered tip 与源 bundle tip 的 `git diff`（限定 7 个提取路径）为空——提取路径内容逐字节一致，差异仅为预期删除的后端文件（4638 行全为删除）
- **迁移提交系列**：296 之上叠加 9 个迁移提交（§4），线性链、SHA/subject 逐项与文档一致、根父 = 重写后 tip `046aed72`

## 4. 迁移提交清单（9 个，本报告 §2 HEAD 的构成）

| # | SHA | 内容 |
|---|-----|------|
| 1 | `d4cb8712` | 纯移动：`ai-frontend/**` → 仓库根（1231 文件 100% rename）；`ai-frontend/scripts/shot-s01.mjs` → `scripts/`；workflow → `.github/workflows-paused/` |
| 2 | `3a24f66b` | 路径修复：package.json 6 处 `../scripts/*`→`scripts/*`；删除后端专属 `check:viz`；4 个门禁脚本去除硬编码 `ai-frontend/` 路径段 |
| 3 | `e5759f08` | 6 个 playwright 配置输出从后端仓库 `../test-case/evidence/<suite>/` 改为仓库内忽略目录 `e2e-artifacts/<suite>/`（+`.gitignore`） |
| 4 | `b23d87fb` | E2E 后端仓库路径统一经 `AI_PM_BACKEND_REPO` 配置（默认同级 `../ai-pm`）：team/p0/flow/pa07 的测试密钥路径、cargo 调用 cwd、策略文件路径、二进制回退定位；后端测试密钥仍在后端仓库 |
| 5 | `3ef29022` | 独立生产 Dockerfile（node:24-alpine + corepack pnpm 11 构建；nginx:alpine 运行时复用现有 `docker/nginx.conf`）+ `.dockerignore` |
| 6 | `ce324780` | workflow 适配（保持停用）：分支 master→main、去除失效路径过滤、去 working-directory、`.nvmrc` 路径；原注释标注为历史记录 |
| 7 | `73ce2b21` | README/AGENTS.md 独立仓库出处说明、Docker 用法、`AI_PM_BACKEND_REPO` E2E 约定、失效路径修复 |
| 8 | `8174b01c` | 4 个门禁脚本 CJS→ESM（迁移后根 package.json `type:module` 使 require/__dirname 失效；`import.meta.dirname` + import 改写；`createRequire` 保留 workspace `yaml` 加载） |
| 9 | `66425e7a` | `packages/contracts/README.md` 真源改指后端仓库（契约权威不复制第二份） |

## 5. 迁移文件清单（目标仓库根）

- 应用：`index.html`、`src/`、`locales/`、`public/`、`types/`、`build/`（vite 构建链）
- workspace：`pnpm-workspace.yaml`、`pnpm-lock.yaml`、`packages/contracts`（生成产物+README 真源指引）、`packages/http`
- 配置：`package.json`（名 `ai-pm-frontend`，仅删 `check:viz`、脚本路径修复，依赖版本未动）、`tsconfig.json`、`vite.config.ts`、`vitest.config.ts`、`eslint.config.js`、`.prettierrc.js`、`.editorconfig`、`.nvmrc`（v24.16.0）、`.npmrc`（仅内部 Verdaccio registry URL，无凭据）
- 环境：`.env.development/.production/.staging/.test`（无凭据，全历史已扫）
- 测试：`e2e/`（p0/p1/flow/team/chain/pa07/s02/viz 全套 + 6 个 playwright 配置）
- 脚本：`scripts/`（`sync-vditor-assets.js`、`check-prism-tokens.js`、`check-i18n-namespace.js`、`check-i18n-hardcode.js`、`i18n-hardcode-baseline.json`、`shot-s01.mjs`）
- 部署：`docker/nginx.conf`（原样复用）、`Dockerfile`（新增）、`.dockerignore`（新增）
- 文档：`AGENTS.md`、`README.md`（出处+路径修复）
- CI：`.github/workflows-paused/frontend-ci.yml`（不在活动 workflow 目录，GitHub 不会执行）

未迁移（留在后端仓库，符合任务边界）：`scripts/check-viz.sh`、`contracts/error-codes.yaml` + codegen、`apps/pm-api/tests/keys`、`test-case/evidence/**` 运行脚本、全部 Rust/迁移/后端 CI。

## 6. 本地测试结果（目标仓库，HEAD `66425e7a`，Node v26.13.1 / pnpm 12.21.0）

| 项 | 结果 | 备注 |
|---|---|---|
| `pnpm install --frozen-lockfile` | **PASS**（exit 0，7.4s） | pnpm v12.21.0；内部 Verdaccio `10.1.1.12:14873` 可达；lockfile 未被改动 |
| `pnpm typecheck` | **PASS**（exit 0） | build:packages（contracts+http）+ vue-tsc 无错误 |
| `pnpm lint` | **PASS**（exit 0） | eslint `--max-warnings 0` + prettier 全部通过 |
| `pnpm test:unit` | **PASS**（exit 0，**1439/1439**，234 文件，47s） | vitest；迁移前后用例数一致口径 |
| `pnpm build` | **PASS**（exit 0，`✓ built in 2.48s`） | 生产构建；release-guard（禁 mock）通过 |
| `pnpm sync:vditor` | **PASS**（exit 0） | ESM 修复后 |
| `pnpm check:i18n` | **PASS**（exit 0） | namespace 54/6521 对齐 + 硬编码 0 新增（存量豁免 95） |
| `pnpm check:prism-tokens`（全量模式） | exit 1 —— **迁移前即存在** | 8 个 `--radius-card`/`--font-size-section` 未定义引用；用未重构的 pre-restructure 工作树 + 原版脚本对源内容重跑：**逐字节相同输出、相同 exit 1**（CI 用 `--changed-from` 增量模式故为绿）；非迁移回归，未修（不属本任务范围） |

环境说明：本地 Node v26.13.1 满足 engines `>=22.22.1`，但与 `.nvmrc`（v24.16.0）不同版；pnpm 12.21 满足 `>=11`。以上均为本地验证，**不是 CI 证据**（Frontend CI 保持停用）。

### Docker 镜像（新增 Dockerfile 的验证）

**未验证**：本机 Docker Desktop 29.9.3 已启动并接受构建；`docker build` 在拉取
`node:24-alpine` 基础镜像时于 docker.io 处长时间停滞（约 316 秒仅完成 2.1/57.7 MB，
与内网对 docker.io 的限制一致），已中止构建。Dockerfile 语法与流程未经镜像构建实测，
标记为未验证、不伪报；后续在网络可达 docker.io（或配置镜像加速）的环境复跑即可实测。

## 7. Playwright / E2E 清单与后端依赖

| 套件（配置） | 用例 | 需要后端环境？ |
|---|---|---|
| s02-ui（`playwright.config.ts` 默认） | `s02-ui.spec.ts`；`s02-ui-live.spec.ts` | mock 模式 :8848 可本地跑；live 变体需真实网关（`S02_GATEWAY/S02_USERNAME/S02_PASSWORD`） |
| p0（`playwright.p0.config.ts`） | `p0-01`…`p0-07`（7） | **是**——`TEAM_QA_PM_API_BIN`/`P0_WORKER_BIN`/QA PG 容器/`AI_PM_SECRET_KEY`/mock LLM :18497 |
| p1（`playwright.p1.config.ts`） | `p1-01`…`p1-07`（7） | **是**——复用 team-qa 真实栈 :18490 |
| flow（`playwright.flow.config.ts`） | `flow.spec.ts` | **是**——`FLOW_E2E_*` 栈 :18495 + 真实 git 远端（`AI_PM_E2E_REPO_GITLAB/GITHUB`、SSH key；GitLab `192.168.2.16` 内网） |
| team（`playwright.team.config.ts`） | `team-onboarding.spec.ts` | **是**——`TEAM_QA_*` 栈 :18490 |
| chain（`playwright.chain.config.ts`） | `chain/chain-01`、`chain-02` | **是**——全链路栈 + worker |
| pa07（`e2e/pa07.config.ts`） | `pa07/smoke`、`pa07/probe` | **是**——flow 栈 :18495 + vite :8860 零 mock |
| viz（无独立配置） | `viz-p1-fps-benchmark`、`viz-p1-live-graph` | **是**——`VIZ_GATEWAY/VIZ_USERNAME/VIZ_PASSWORD/VIZ_PROJECT_ID` 真实网关 |

**本次未执行任何 E2E**：除 s02-ui mock 模式外的全部套件需要后端二进制（`pm-api`/`ai-pm-worker` 需 cargo 构建）、QA PG 容器与内网 GitLab——标记为**未验证**，不伪报。E2E 的后端路径现已统一经 `AI_PM_BACKEND_REPO` 配置（默认 `../ai-pm`），后端测试密钥与入口脚本留在后端仓库。

## 8. 尚未解决的事项 / 依赖

1. **E2E 未验证**（见 §7）——需要后端栈与内网资源，属独立验收后事项。
2. **prism-token 全量模式 8 个存量违规**——迁移前即存在于源内容，本次不修；如需修复应另立任务。
3. **ADR-IDE-001 D2 冲突**：旧 ADR 仍 Proposed 且建议"前端留在后端仓库"；本迁移为 Owner 指令的仓库变更。ADR-IDE-002（记录分仓决策）已在 [ai-pm PR #59](https://github.com/Idevance/ai-pm/pull/59)（head `2a367635`，OPEN，本次未合并、未触碰）；旧 ADR 的正式修订仍待独立评审合并。
4. **workflow 再启用**是独立 Owner 决策：`.github/workflows-paused/frontend-ci.yml` 已按独立仓库路径适配（分支 main、根目录执行、自托管 runner 标签保留），移回 `.github/workflows/` 即可启用；其中 `$env:PRISM_BASE_SHA` 语法为 Windows runner（pwsh 默认 shell）原样保留，未验证。
5. 后端仓库的 `ai-frontend/` 与配套文件**原样保留**（本任务不清理源）；源清理需 Owner 在迁移验收后单独授权。
6. ProjC/仓库登记：`ai-pm-frontend` 尚无 ProjC repository 对象；本报告与 dev-ai-om 登记更新后，ProjC 对象创建应走 PC/ProjC 正式确认流程（另行处理）。

## 9. 源仓库完整性确认

- 迁移全程未对 `Idevance/ai-pm` 做任何写操作（无 push、无 PR、无 issue）。
- 推送后核验：`git ls-remote` 源 `refs/heads/master` 仍为 `d01825638e0f21520191ca31239a2a37263ba281`；[PR #59](https://github.com/Idevance/ai-pm/pull/59) head 仍为 `2a367635517674813ef0e7016343dc6804690dcc`（未合并）。
- 本地另存完整备份 bundle：`C:\projects\tmp-dev-task-053\ai-pm-master-backup.bundle`（源 master 全历史，65,311,955 字节）。

## 10. 证据文件索引

- `commit-map.txt` — filter-repo 旧→新完整提交映射（2000 行）
- `pre-filter-commits.txt` — 源侧涉及提取路径的预期提交清单（279）
- `verify-final.py` / `verify-final-output.txt` — 一一对应验证脚本与输出（296+9 提交核验，ALL CHECKS PASSED）
- `verify-history.py` / `verify-history-output.txt` — 中间版验证器（保留作过程记录）
- `final-head.txt` — 推送前 HEAD 记录
- `migration-report.md` — 本报告
