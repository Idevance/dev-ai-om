# DEV-TASK-053 — Result Archive: AI-PM 前端仓库迁移

Task: [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](../../docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md)

- 归档日期：2026-12-12（第一轮迁移执行 + 第二轮 F-1～F-4 整改）
- 执行者：ZCode（Owner 授权的迁移执行，任务派发于 2026-12-12；第二轮整改为同一 Task 的复审整改执行）
- 状态：执行完成（含第二轮整改），**待第二轮独立复审**（以下均为候选证据，不构成验收）
- 源仓库：[Idevance/ai-pm](https://github.com/Idevance/ai-pm) `master` @ `d01825638e0f21520191ca31239a2a37263ba281`（迁移全程未改动）
- 目标仓库：[Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) `main` @ 迁移 tip `66425e7a0539f6bc637e80b3459ab78af861d821` + 3 个整改提交（`944bb44f` pnpm 固定、`5869c1e8` 基础镜像 build-arg、`ea493973` Dockerfile install 层修复）；历史迁移验证始终针对迁移 tip（见 verify-final-output-second-pass.txt RUN2 的区分演示）

## 工件索引

| 工件 | 用途 | 创建日期 | 来源/出处 | 验证状态 |
|---|---|---|---|---|
| [migration-report.md](migration-report.md) | 迁移执行完整报告（源/目标 HEAD、方式、文件清单、测试结果、E2E 依赖、未决事项、源完整性确认） | 2026-12-12 | 本地执行环境 `C:\projects\tmp-dev-task-053` | 事实记录，待独立复核 |
| [evidence/commit-map.txt](evidence/commit-map.txt) | git filter-repo 旧→新完整提交映射（2000 行，含 header） | 2026-12-12 | `ai-pm-source/.git/filter-repo/commit-map`（filter-repo `a40bce548d2c` 原始产物） | 原始产物 |
| [evidence/pre-filter-commits.txt](evidence/pre-filter-commits.txt) | 源侧涉及 7 个提取路径的预期提交清单（279 个非 merge） | 2026-12-12 | 源 master @ `d0182563` 上 `git log --format` 生成 | 原始产物 |
| [evidence/verify-final.py](evidence/verify-final.py) | **第二轮重写的可移植历史验证器**（CLI 传参无机器路径；296 非零映射/唯一目标/元数据/subject 哈希重写/父图模型；4 个 lineage-collapse 作为完整精确集合逐项断言折叠父祖先关系；9 迁移提交链 + 根父 `046aed72`；源基线 `d0182563` 与目标迁移 tip `66425e7a` 硬断言并单独报告整改 HEAD；失败非零退出） | 2026-12-12（第二轮整改替换原机器专属版本，原版本见 git 历史） | 本地编写 | F-4 整改后已执行（RUN1/2 exit 0、RUN3 负向 exit 1） |
| [evidence/verify-final-output-second-pass.txt](evidence/verify-final-output-second-pass.txt) | 重写验证器完整输出：RUN1 全新 clone（源 `d0182563` × 目标 `66425e7a`）**ALL CHECKS PASSED**；RUN2 目标仓 HEAD=整改 tip `ea493973` 时仍锚定迁移 tip 验证（区分演示）；RUN3 负向控制（传整改 HEAD 作 destination-ref）按预期失败 exit 1 | 2026-12-12 | 全新 clone `C:\projects\tmp-dev-task-053-r2\`（无本地 refs/bundle/filter-repo 依赖） | F-4 终版验证证据 |
| [evidence/verify-final-output-smoke-old-refs.txt](evidence/verify-final-output-smoke-old-refs.txt) | 重写验证器在旧工作副本（src-master/main）上的冒烟输出（过程记录） | 2026-12-12 | 旧工作副本 | 过程记录 |
| [evidence/verification-environment.txt](evidence/verification-environment.txt) | 第二轮验证环境：主机、Python/Git、fresh clone 出处与 SHA、三组官方运行、F-1 Docker 构建环境（buildx cross-builder + 1ms.run、node:24-alpine=v24.24.0、容器内 pnpm 11.29.1、镜像 891426499af1）、F-2/F-3 工具链与浏览器 | 2026-12-12 | 本地执行环境 | 环境记录 |
| [evidence/f2-validation-run.log](evidence/f2-validation-run.log) / [f2-validation-summary.txt](evidence/f2-validation-summary.txt) | F-2 声明工具链五项复验完整输出与摘要（Node v24.16.0 + pnpm 11.29.1：install --frozen-lockfile / typecheck / lint / test:unit 1439/1439 / build 全 exit 0；先 @`944bb44f`、终版重跑 @`ea493973`） | 2026-12-12 | 目标仓本地执行 | F-2 验证证据 |
| [evidence/f3-e2e-playwright.log](evidence/f3-e2e-playwright.log) | F-3 默认 mock E2E（playwright.config.ts + e2e/s02-ui.spec.ts，系统 MS Edge channel，:8848 dev server 复用）完整输出：**14/14 skipped, exit 0** —— spec 自带退役护栏（源仓库时代 2026-11-08 S02 接真批退役，非环境阻塞）；后端依赖套件未执行（任务边界） | 2026-12-12 | 目标仓本地执行 | F-3 验证证据（含诚实结论） |
| [evidence/f1-docker-build-attempt1-dockerhub.log](evidence/f1-docker-build-attempt1-dockerhub.log) | F-1 第一次尝试：指令原文 `docker build --pull`（dockerd 走 docker.io 镜像源爬速 ~19KB/s，人工停止，未标 PASS） | 2026-12-12 | 本地 Docker 29.9.3 | 环境受限记录 |
| [evidence/f1-docker-build-final.log](evidence/f1-docker-build-final.log) | F-1 终版构建：`docker buildx build --builder cross-builder --pull --build-arg NODE_IMAGE=docker.1ms.run/library/node:24-alpine --build-arg NGINX_IMAGE=docker.1ms.run/library/nginx:alpine -t ai-pm-frontend:dev-task-053 --load .` → **exit 0**；容器内 corepack 按 packageManager 选 pnpm 11.29.1、Verdaccio 装依赖、vite v8.3.5 构建成功 | 2026-12-12 | 同上 | F-1 终版验证证据 |
| [evidence/verify-final-output.txt](evidence/verify-final-output.txt) | **第一轮**验证器输出（**ALL CHECKS PASSED**；脚本当时硬编码本机路径、collapse 断言不完备 —— F-4 整改对象；输出本身保留作历史证据） | 2026-12-12 | 第一轮执行 | 第一轮证据（保留） |
| [evidence/verify-history.py](evidence/verify-history.py) / [verify-history-output.txt](evidence/verify-history-output.txt) | 中间版验证器及其输出（保留过程记录；注意其输出曾含分支重命名后的假阳性，终版以 verify-final 为准） | 2026-12-12 | 本地编写 | 过程记录 |
| [evidence/final-head.txt](evidence/final-head.txt) | 推送前目标仓库 HEAD 记录 | 2026-12-12 | 本地 `git log` | 原始产物 |

## 独立复审

- [independent-review.md](independent-review.md)：2026-12-12 独立复审结论 **CHANGES_REQUIRED**。迁移仓库边界、源仓库保留、暂停 CI 和抽样历史元数据检查通过；Docker/pnpm 固定、声明运行时复验、mock E2E smoke、历史验证器可复现性仍需补证。任务保持 In Review，不关闭。

## 第二轮整改结论（2026-12-12，执行方自报，待复审）

- **F-1 PASS（带环境说明）**：`package.json` 声明 `packageManager: pnpm@11.29.1`；Dockerfile 经 corepack 按声明选择 pnpm 并显式 `COREPACK_NPM_REGISTRY` 指向内部 Verdaccio；暂停 workflow 改为 action-setup@v4 读同一声明（文件保持停放）。实测构建 **exit 0**（镜像 `ai-pm-frontend:dev-task-053` = `891426499af1`，122MB；容器内 pnpm 11.29.1 / Node v24.24.0 / Vite v8.3.5）。指令原文 `docker build --pull` 在本机不可行（dockerd 对 docker.io 镜像源爬速 + 对内网 Harbor 的 HTTPS-EOF 无回退缺陷，见 attempt1 日志与 verification-environment.txt），改用等价 buildx cross-builder 路径并如实记录。顺带发现并修复迁移引入的 Dockerfile 缺陷（install 层缺包源码致 prepare TS5058，commit `ea493973`）。
- **F-2 PASS**：Node v24.16.0（.nvmrc）+ pnpm 11.29.1（packageManager）下 `install --frozen-lockfile` / `typecheck` / `lint` / `test:unit`（**1439/1439**）/ `build` 全部 exit 0；先在 `944bb44f` 记录、又在最终整改 HEAD `ea493973` 重跑确认。
- **F-3 PASS（含诚实结论）**：默认配置 + 系统 Edge channel 实际执行 `e2e/s02-ui.spec.ts`：**14/14 skipped、exit 0** —— 该 mock 套件在源仓库时代已整体自退役（spec 内 `test.skip(true)` 护栏，2026-11-08 S02 接真批），不是环境阻塞；依赖后端的集成 E2E 按任务边界未执行。
- **F-4 PASS**：验证器重写为全参数可移植（无机器路径），断言 296 非零映射/唯一目标/元数据逐字段/subject 仅哈希重写/父图模型 + 4 个 lineage-collapse 完整精确集合（逐项断言折叠父的祖先关系成立）+ 9 迁移提交链与根父 `046aed72`（并显式断言 `d0182563→046aed72` tip 重写关系）；全新 clone 三组运行：RUN1 **exit 0**、RUN2（整改 HEAD 区分演示）**exit 0**、RUN3（负向控制）**exit 1**。
- 边界遵守：未启用/触发 Frontend CI；未动源仓库；未合并 PR #59；未发布/部署；Task 保持 In Review。

## 关键结论（详见 migration-report.md）

1. 历史迁移：`git filter-repo --path`×7 提取；296/296 提交 1:1 映射、author/committer 元数据逐字段 100% 一致、3 个提交信息内嵌 SHA 由 filter-repo 规范重写（特性）、4 个 pruned 父引用折叠已逐一核验并登记；提取路径 tip 内容与源逐字节一致。
2. 本地验证全绿：`pnpm install --frozen-lockfile` / `typecheck` / `lint` / `test:unit`（1439/1439）/ `build` 全部 exit 0；门禁 `sync:vditor`、`check:i18n` 通过；`check:prism-tokens` 全量模式的 8 个违规经 pre-restructure 工作树对照证实为**源上即存在的存量问题**（CI 增量模式为绿），非迁移回归。
3. 未验证项：E2E（需后端二进制/QA PG 容器/内网 GitLab，清单与依赖见报告 §7）；Docker 镜像构建（网络受限的 docker.io 拉取，结果后补于报告 §6）；均为诚实标记，未伪报。
4. 边界遵守：源 `ai-frontend/` 与配套文件未删改；Frontend CI 未启用/触发（workflow 停放于 `.github/workflows-paused/`）；未合并 PR #59；`.npmrc`/`.env.*` 无凭据（全历史扫描）；未使用 GitHub-hosted runner。
