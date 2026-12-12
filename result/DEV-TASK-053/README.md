# DEV-TASK-053 — Result Archive: AI-PM 前端仓库迁移

Task: [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](../../docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md)

- 归档日期：2026-12-12（第一轮迁移执行 + 第二轮 F-1～F-4 整改 + 第三轮 F-4 修复版验证器重跑）
- 执行者：ZCode（Owner 授权的迁移执行，任务派发于 2026-12-12；第二轮整改、第三轮 F-4 重跑为同一 Task 的整改/验证执行）
- 状态：执行完成（含第三轮 F-4 修复版重跑），**待第三轮独立复审**（以下均为候选证据，不构成验收）
- 源仓库：[Idevance/ai-pm](https://github.com/Idevance/ai-pm) `master` @ `d01825638e0f21520191ca31239a2a37263ba281`（迁移全程未改动）
- 目标仓库：[Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) `main` @ 迁移 tip `66425e7a0539f6bc637e80b3459ab78af861d821` + 3 个整改提交（`944bb44f` pnpm 固定、`5869c1e8` 基础镜像 build-arg、`ea493973` Dockerfile install 层修复）；历史迁移验证始终针对迁移 tip（见 verify-final-output-second-pass.txt RUN2 的区分演示）

## 工件索引

| 工件 | 用途 | 创建日期 | 来源/出处 | 验证状态 |
|---|---|---|---|---|
| [migration-report.md](migration-report.md) | 迁移执行完整报告（源/目标 HEAD、方式、文件清单、测试结果、E2E 依赖、未决事项、源完整性确认） | 2026-12-12 | 本地执行环境 `C:\projects\tmp-dev-task-053` | 事实记录，待独立复核 |
| [evidence/commit-map.txt](evidence/commit-map.txt) | git filter-repo 旧→新完整提交映射（2000 行，含 header） | 2026-12-12 | `ai-pm-source/.git/filter-repo/commit-map`（filter-repo `a40bce548d2c` 原始产物） | 原始产物 |
| [evidence/pre-filter-commits.txt](evidence/pre-filter-commits.txt) | 源侧涉及 7 个提取路径的预期提交清单（279 个非 merge） | 2026-12-12 | 源 master @ `d0182563` 上 `git log --format` 生成 | 原始产物 |
| [evidence/verify-final.py](evidence/verify-final.py) | **第三轮修复版可移植历史验证器**（取自复审分支 `fix/dev-task-053-f4-ancestor-check` / PR #32，分支头 `864adeb`、blob `0913147a`：`is_ancestor()` 只传两个 commit 给 `git merge-base --is-ancestor`，exit 0→true / 1→false，其余退出码一律 `fail()` 记为验证错误；其余 git 调用 check=True 异常中止；断言范围与第二轮相同：296 非零映射/唯一目标/元数据/subject 哈希重写/父图模型/4 个 lineage-collapse 完整精确集合逐项祖先断言/9 迁移提交链 + 根父 `046aed72`/源基线与迁移 tip 硬断言并单独报告整改 HEAD） | 2026-12-12（第二轮缺陷版 blob `0ca954b` 见 git 历史） | 复审分支（经 Owner 第三轮指令授权取用） | 第三轮已执行（RUN1/2 exit 0、RUN3 负向 exit 1，见 r3 输出） |
| [evidence/run1-verify-final-r3.txt](evidence/run1-verify-final-r3.txt) | **第三轮 RUN1 完整输出**：全新网络 clone（源 `d0182563` × 目标 `66425e7a`）、修复版验证器 → **exit 0，ALL CHECKS PASSED**（1999 源提交 / 296 1:1 / 9 迁移提交 / 根父 `046aed7217ca` / 4 个 collapse 逐项祖先断言 True） | 2026-12-12 | fresh clone `C:\projects\tmp-dev-task-053-r3\`（无旧工作副本/bundle/本地历史缓存） | **F-4 第三轮验证证据（待复审）** |
| [evidence/run2-verify-final-r3.txt](evidence/run2-verify-final-r3.txt) | **第三轮 RUN2 完整输出**：目标工作副本 HEAD=整改 tip `ea493973`（`--no-local` 独立副本），`--destination-ref` 仍为迁移 tip `66425e7a` → **exit 0**，正确打印 remediation HEAD 与迁移 tip 区分 | 2026-12-12 | 同上 | **F-4 第三轮验证证据（待复审）** |
| [evidence/run3-verify-final-r3.txt](evidence/run3-verify-final-r3.txt) | **第三轮 RUN3 负向控制完整输出**：`--destination-ref` 故意传整改 tip `ea493973` → **exit 1**（结构化 ERRORS：tip mismatch、12≠9 迁移提交等），非 git 运行错误 | 2026-12-12 | 同上 | **F-4 第三轮负向控制（待复审）** |
| [evidence/f4-git-error-fatal-demo-r3.txt](evidence/f4-git-error-fatal-demo-r3.txt) | **专项检查：Git 运行错误必须致命**。PART1 谓词级（合成仓）：祖先→0 / 非祖先→1 / 第二轮缺陷三参数形态→**128**（"fatal: --is-ancestor takes exactly two commits"）；PART2 验证器级：未修改修复版遇 git 运行错误（bogus ref→128）以 RuntimeError 致命中止，不落入结构化 ERRORS、不被当成祖先关系不成立 | 2026-12-12 | 合成仓 + 真实验证器演示 | 第三轮专项检查证据 |
| [evidence/verification-environment-r3.txt](evidence/verification-environment-r3.txt) | **第三轮验证环境**：验证器出处（分支 `864adeb` / blob `0913147a` / sha256）、commit-map blob `b3a4e065`、三个全新工作副本出处与锚定 SHA、RUN1/2/3 命令与退出码、必须检查项清单、专项检查说明、工具链（Python 3.15.2 / git 2.56.1.windows.1）、边界遵守 | 2026-12-12 | 本地执行环境 | 环境记录 |
| [evidence/verify-final-output-second-pass.txt](evidence/verify-final-output-second-pass.txt) | 第二轮验证器完整输出：RUN1 全新 clone（源 `d0182563` × 目标 `66425e7a`）**ALL CHECKS PASSED**；RUN2 目标仓 HEAD=整改 tip `ea493973` 时仍锚定迁移 tip 验证（区分演示）；RUN3 负向控制（传整改 HEAD 作 destination-ref）按预期失败 exit 1。**注意：其验证器存在 `orig_ancestor()` 三参数缺陷，本文件仅为历史证据，不再作为 F-4 通过证明（以第三轮 r3 输出为准）** | 2026-12-12 | 全新 clone `C:\projects\tmp-dev-task-053-r2\`（无本地 refs/bundle/filter-repo 依赖） | 历史证据（已被复审推翻，保留不覆盖） |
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
- **F-4 ~~PASS~~（已被第二轮复审推翻，以第三轮修复版重跑为准，见下节）**：验证器重写为全参数可移植（无机器路径），断言 296 非零映射/唯一目标/元数据逐字段/subject 仅哈希重写/父图模型 + 4 个 lineage-collapse 完整精确集合（逐项断言折叠父的祖先关系成立）+ 9 迁移提交链与根父 `046aed72`（并显式断言 `d0182563→046aed72` tip 重写关系）；全新 clone 三组运行：RUN1 **exit 0**、RUN2（整改 HEAD 区分演示）**exit 0**、RUN3（负向控制）**exit 1**。**但复审发现 `orig_ancestor()` 向 `git merge-base --is-ancestor` 传入三个 commit 参数（git 只接受两个），操作错误被静默当作 False —— 本节 RUN 输出降级为历史证据。**
- 边界遵守：未启用/触发 Frontend CI；未动源仓库；未合并 PR #59；未发布/部署；Task 保持 In Review。

## 第三轮 F-4 修复版验证执行（2026-12-12，Owner 第三轮执行指令，待第三轮独立复审）

- **验证器出处**：复审分支 `fix/dev-task-053-f4-ancestor-check`（PR #32）分支头 `864adeb`、blob `0913147a`（sha256 `327d81fa…`）；修复点 = `is_ancestor()` 只传两个 commit、exit 0→true / 1→false、其余退出码 `fail()` 记为验证错误；其余 git 调用 check=True 异常中止。
- **全新输入**：本轮重新网络 clone 源仓 @ `d0182563…` 与目标仓 @ `66425e7a…`（RUN1）；第二目标工作副本以 `git clone --no-local` 取自当日全新 clone、detached @ 整改 HEAD `ea493973…`（RUN2/RUN3）；无旧工作副本、bundle、本地历史缓存；commit-map 经 `git show main:…` 独立导出（blob `b3a4e065`）。
- **RUN1 → exit 0，ALL CHECKS PASSED**：源 1999 提交；296 非零映射双向 1:1；9 个线性迁移提交（SHA 前缀 + subject 精确）；链根父 `046aed7217ca` = commit-map 对源基线的重写行；lineage-collapse 发现集 = 4 个登记案例的完整精确集合，逐案例断言（登记父存在 / 恰一个替代父 / 恰一个被丢弃重写 / 丢弃重写是登记父的目的仓祖先——4 例 fold explanation 全 True）；author/committer 六元组逐字段一致；subject 一致或纯 SHA 重写；其余 292 提交父图模型精确。
- **RUN2 → exit 0**：目标工作副本 HEAD=`ea493973`（整改 tip），`--destination-ref` 仍为迁移 tip `66425e7a`；验证器正确打印 remediation HEAD 区分行，历史验证始终锚定迁移 tip。
- **RUN3 → exit 1（负向控制）**：`--destination-ref` 故意传整改 tip `ea493973`；以结构化 ERRORS 列表失败（tip mismatch、12≠9 迁移提交、未登记提交），属普通断言失败而非 git 运行错误。
- **专项检查（Git 运行错误必须致命）**：谓词级演示 祖先→0 / 非祖先→1 / 三参数缺陷形态→128；验证器级演示 未修改修复版遇 bogus ref（git 128）以 RuntimeError 致命中止，绝不落入结构化 ERRORS、绝不被当作"祖先关系不成立"。见 [f4-git-error-fatal-demo-r3.txt](evidence/f4-git-error-fatal-demo-r3.txt)。
- **边界遵守**：未改 ai-pm / ai-pm-frontend（只读 clone）；未启用/触发 CI；未合并 PR #59；未合并 PR #32（验证器经指令明确授权自分支取用）；未覆盖任何旧输出；DEV-TASK-053 保持 **In Review**，F-4 不在本轮标 PASS —— 须待第三轮独立复审确认 r3 输出后方可判定。

## 关键结论（详见 migration-report.md）

1. 历史迁移：`git filter-repo --path`×7 提取；296/296 提交 1:1 映射、author/committer 元数据逐字段 100% 一致、3 个提交信息内嵌 SHA 由 filter-repo 规范重写（特性）、4 个 pruned 父引用折叠已逐一核验并登记；提取路径 tip 内容与源逐字节一致。
2. 本地验证全绿：`pnpm install --frozen-lockfile` / `typecheck` / `lint` / `test:unit`（1439/1439）/ `build` 全部 exit 0；门禁 `sync:vditor`、`check:i18n` 通过；`check:prism-tokens` 全量模式的 8 个违规经 pre-restructure 工作树对照证实为**源上即存在的存量问题**（CI 增量模式为绿），非迁移回归。
3. 未验证项：E2E（需后端二进制/QA PG 容器/内网 GitLab，清单与依赖见报告 §7）；Docker 镜像构建（网络受限的 docker.io 拉取，结果后补于报告 §6）；均为诚实标记，未伪报。
4. 边界遵守：源 `ai-frontend/` 与配套文件未删改；Frontend CI 未启用/触发（workflow 停放于 `.github/workflows-paused/`）；未合并 PR #59；`.npmrc`/`.env.*` 无凭据（全历史扫描）；未使用 GitHub-hosted runner。
