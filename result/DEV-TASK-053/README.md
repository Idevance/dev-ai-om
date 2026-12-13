# DEV-TASK-053 — Result Archive: AI-PM 前端仓库迁移

Task: [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](../../docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md)

- 归档日期：2026-12-12（第一轮迁移执行 + 第二轮 F-1～F-4 整改 + 第三轮 F-4 修复版验证器重跑 + 第三轮复审 F-4 补强执行）；2026-12-13 追加 r5 复验（Owner「F-4 第三轮验证」指令，PR #32 分支，证据性复验、不改验收状态）
- 执行者：ZCode（Owner 授权的迁移执行，任务派发于 2026-12-12；第二轮整改、第三轮 F-4 重跑、第三轮复审补强、2026-12-13 r5 复验为同一 Task 的整改/验证执行）
- 状态：**DEV-TASK-053 已 ACCEPTED / COMPLETED（2026-12-12）**；F-4 r4 独立复审 PASS 建议；ADR-IDE-002 PR #59 已 squash merge（`af83ff6fb291edd4c8924f75810e68bd79d57b8c`）；最终验收依据 Owner 明确委托 ChatGPT 决定
- 源仓库：[Idevance/ai-pm](https://github.com/Idevance/ai-pm) 迁移基线 `d01825638e0f21520191ca31239a2a37263ba281`；当前 `master` @ `af83ff6fb291edd4c8924f75810e68bd79d57b8c`（仅包含 ADR-IDE-002 合并；迁移期间前端源目录未改动）
- 目标仓库：[Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) `main` @ 迁移 tip `66425e7a0539f6bc637e80b3459ab78af861d821` + 3 个整改提交（`944bb44f` pnpm 固定、`5869c1e8` 基础镜像 build-arg、`ea493973` Dockerfile install 层修复）；历史迁移验证始终针对迁移 tip（见 verify-final-output-second-pass.txt RUN2 的区分演示）

## 工件索引

| 工件 | 用途 | 创建日期 | 来源/出处 | 验证状态 |
|---|---|---|---|---|
| [migration-report.md](migration-report.md) | 迁移执行完整报告（源/目标 HEAD、方式、文件清单、测试结果、E2E 依赖、未决事项、源完整性确认） | 2026-12-12 | 本地执行环境 `C:\projects\tmp-dev-task-053` | 事实记录，待独立复核 |
| [evidence/commit-map.txt](evidence/commit-map.txt) | git filter-repo 旧→新完整提交映射（2000 行，含 header） | 2026-12-12 | `ai-pm-source/.git/filter-repo/commit-map`（filter-repo `a40bce548d2c` 原始产物） | 原始产物 |
| [evidence/pre-filter-commits.txt](evidence/pre-filter-commits.txt) | 源侧涉及 7 个提取路径的预期提交清单（279 个非 merge） | 2026-12-12 | 源 master @ `d0182563` 上 `git log --format` 生成 | 原始产物 |
| [evidence/verify-final.py](evidence/verify-final.py) | **第三轮复审补强版（r4）可移植历史验证器**（在 r3 修复版基础上按第三轮复审补强指令修改，验证模型不变：`is_ancestor()` 移至模块级，exit 0→True / 1→False，**非 0/1 退出码一律 raise RuntimeError（消息保留退出码与 git stderr）**，绝不 `fail()`/计为 False；新增 destination/source **ancestry 调用统计**（实际执行次数 + True/False 数，verdict 前打印）；新增**退出码契约 0=全过 / 1=普通断言失败 / 2=FATAL git 操作错误**；断言范围仍为：296 非零映射/唯一目标/元数据/subject 哈希重写/父图模型/4 个 lineage-collapse 完整精确集合逐项祖先断言/9 迁移提交链 + 根父 `046aed72`/源基线与迁移 tip 硬断言并单独报告整改 HEAD。sha256 `592bf9ee…`、git blob `27462574…`） | 2026-12-12（r3 版 blob `0913147a`、第二轮缺陷版 blob `0ca954b` 均见 git 历史） | 基于复审分支 r3 版（blob `0913147a`）按 Owner 第三轮补强指令修改 | r4 已执行（RUN1/2 exit 0、RUN3 负向 exit 1、致命错误演示 exit 2，见 r4 输出） |
| [evidence/run1-verify-final-r3.txt](evidence/run1-verify-final-r3.txt) | **第三轮 RUN1 完整输出**：全新网络 clone（源 `d0182563` × 目标 `66425e7a`）、修复版验证器 → **exit 0，ALL CHECKS PASSED**（1999 源提交 / 296 1:1 / 9 迁移提交 / 根父 `046aed7217ca` / 4 个 collapse 逐项祖先断言 True） | 2026-12-12 | fresh clone `C:\projects\tmp-dev-task-053-r3\`（无旧工作副本/bundle/本地历史缓存） | **F-4 第三轮验证证据（待复审）** |
| [evidence/run2-verify-final-r3.txt](evidence/run2-verify-final-r3.txt) | **第三轮 RUN2 完整输出**：目标工作副本 HEAD=整改 tip `ea493973`（`--no-local` 独立副本），`--destination-ref` 仍为迁移 tip `66425e7a` → **exit 0**，正确打印 remediation HEAD 与迁移 tip 区分 | 2026-12-12 | 同上 | **F-4 第三轮验证证据（待复审）** |
| [evidence/run3-verify-final-r3.txt](evidence/run3-verify-final-r3.txt) | **第三轮 RUN3 负向控制完整输出**：`--destination-ref` 故意传整改 tip `ea493973` → **exit 1**（结构化 ERRORS：tip mismatch、12≠9 迁移提交等），非 git 运行错误 | 2026-12-12 | 同上 | **F-4 第三轮负向控制（待复审）** |
| [evidence/f4-git-error-fatal-demo-r3.txt](evidence/f4-git-error-fatal-demo-r3.txt) | **专项检查：Git 运行错误必须致命**。PART1 谓词级（合成仓）：祖先→0 / 非祖先→1 / 第二轮缺陷三参数形态→**128**（"fatal: --is-ancestor takes exactly two commits"）；PART2 验证器级：未修改修复版遇 git 运行错误（bogus ref→128）以 RuntimeError 致命中止，不落入结构化 ERRORS、不被当成祖先关系不成立 | 2026-12-12 | 合成仓 + 真实验证器演示 | 第三轮专项检查证据 |
| [evidence/verification-environment-r3.txt](evidence/verification-environment-r3.txt) | **第三轮验证环境**：验证器出处（分支 `864adeb` / blob `0913147a` / sha256）、commit-map blob `b3a4e065`、三个全新工作副本出处与锚定 SHA、RUN1/2/3 命令与退出码、必须检查项清单、专项检查说明、工具链（Python 3.15.2 / git 2.56.1.windows.1）、边界遵守 | 2026-12-12 | 本地执行环境 | 环境记录 |
| [adr-ide-002-content-review-2026-12-12.md](adr-ide-002-content-review-2026-12-12.md) | ADR-IDE-002 与 ADR-IDE-001 D2 的范围、权责边界及迁移门槛内容审查 | 2026-12-12 | PR #59 exact head `2a367635` + ADR-IDE-001 master | **内容审查 PASS 建议；PR #59 后续已 squash merge，见本归档最终验收记录** |
| [evidence/test-is-ancestor-r4.py](evidence/test-is-ancestor-r4.py) / [evidence/test-is-ancestor-r4-output.txt](evidence/test-is-ancestor-r4-output.txt) | **`is_ancestor()` 独立测试（第三轮复审补强要求 2，直接覆盖 r3 演示缺失的异常退出路径）**：导入真实归档验证器模块（非副本/非 stub），对合成两提交仓 A←B 实测 git 退出码：祖先 exit 0→True / 非祖先 exit 1→False / 无效 commit exit 128→RuntimeError（消息保留 `exit code 128` 与 git stderr 原文；失败调用未 `fail()`、未计入统计 False）；另验证统计簿记（executed=True+False，2 次执行 1 True/1 False） | 2026-12-12 | 本地执行环境（`python -I`） | **10/10 PASS，exit 0** |
| [evidence/run1-verify-final-r4.txt](evidence/run1-verify-final-r4.txt) | **r4 RUN1 完整输出**：全新网络 clone（源 `d0182563` × 目标 `66425e7a`）、补强版验证器 → **exit 0，ALL CHECKS PASSED**（1999 源提交 / 296 1:1 / 9 迁移提交 / 根父 `046aed7217ca` / 4 collapse 逐项祖先 True）；**ancestry 调用统计：destination 26 次（True 12 / False 14）、source 4 次（True 3 / False 1）** | 2026-12-12 | fresh clone `C:\projects\tmp-dev-task-053-r4\`（无旧工作副本/bundle/本地历史缓存；首次源 clone 网络瞬断，重试成功） | **F-4 补强验证证据（第三轮独立复审 PASS 建议，见 `review-submission-r4.md`）** |
| [evidence/run2-verify-final-r4.txt](evidence/run2-verify-final-r4.txt) | **r4 RUN2 完整输出**：目标工作副本 HEAD=整改 tip `ea493973`（`--no-local` 独立副本），`--destination-ref` 仍为迁移 tip `66425e7a` → **exit 0**，正确打印 remediation HEAD 区分行；统计同 RUN1 | 2026-12-12 | 同上 | **F-4 补强验证证据（第三轮独立复审 PASS 建议，见 `review-submission-r4.md`）** |
| [evidence/run3-verify-final-r4.txt](evidence/run3-verify-final-r4.txt) | **r4 RUN3 负向控制完整输出**：`--destination-ref` 故意传整改 tip `ea493973` → **exit 1**（结构化 ERRORS 4 条：tip mismatch、308≠305、log tip、12≠9 迁移链），**非 exit 2** —— 证明断言失败与 git 操作错误两类失败保持可区分 | 2026-12-12 | 同上 | **F-4 补强负向控制（第三轮独立复审 PASS 建议，见 `review-submission-r4.md`）** |
| [evidence/f4-git-error-fatal-demo-r4.txt](evidence/f4-git-error-fatal-demo-r4.txt) | **r4 专项检查：git 操作错误必须致命且不可转为普通祖先断言失败**。PART1 谓词级（test-is-ancestor-r4.py，10/10）；PART2 验证器级**变异 commit-map 演示**：普通断言错误已累积（295≠296、10≠9）后 `is_ancestor()` 在 b17018be 父图遍历中收到 git 128（`ca1dbaa7→01234567`）→ 立即 **FATAL + exit 2**，无 ERRORS 列表、无 verdict、无 False 祖先判定；PART3 bogus `--destination-ref` → `resolve()` 路径 **FATAL + exit 2**（r3 时代同错误为未捕获 traceback + exit 1，新退出码契约将两类失败区分开） | 2026-12-12 | 真实验证器 + 变异 commit-map（sha256 `f0b7062f…`，仅用于演示） | r4 专项检查证据 |
| [evidence/verification-environment-r4.txt](evidence/verification-environment-r4.txt) | **r4 验证环境**：r3 基版出处（blob `0913147a`）与 r4 补强点（is_ancestor 硬失败/调用统计/退出码契约 0/1/2）、r4 验证器 sha256 `592bf9ee…` + git blob `27462574…`、独立测试 sha256、commit-map blob `b3a4e065` 与变异副本 sha256、三个全新工作副本出处与锚定 SHA、RUN1/2/3 命令与退出码及统计数字、专项检查结论、工具链（Python 3.15.2 / git 2.56.1.windows.1）、边界遵守 | 2026-12-12 | 本地执行环境 | 环境记录 |
| [evidence/run1-verify-final-r5.txt](evidence/run1-verify-final-r5.txt) | **r5 RUN1 完整输出**：全新网络 clone（源 `d0182563` × 目标 `66425e7a`）、r4 补强版验证器（blob `27462574`）→ **exit 0，ALL CHECKS PASSED**；目标 clone HEAD=`26a0d913`（验收后 main）打印 remediation-HEAD 区分行，历史验证锚定迁移 tip；统计 destination 26 次（True 12 / False 14）、source 4 次（True 3 / False 1），与 r4 完全一致 | 2026-12-13 | fresh clone `C:\projects\tmp-dev-task-053-r5\`（无旧工作副本/bundle/本地缓存） | **F-4 r5 复验正向证据（追加；不改变 2026-12-12 验收）** |
| [evidence/run2-verify-final-r5.txt](evidence/run2-verify-final-r5.txt) | **r5 RUN2 完整输出**：独立 fresh clone，实际 fetch HEAD=`26a0d913` 被单独记录，`--destination-ref` 仍为迁移 tip `66425e7a` → **exit 0**，当前 HEAD 与历史迁移 tip 正确区分 | 2026-12-13 | 同上 | **F-4 r5 复验正向证据（追加）** |
| [evidence/run3-verify-final-r5.txt](evidence/run3-verify-final-r5.txt) | **r5 RUN3 负向控制完整输出**：`--destination-ref` 故意传当前整改 HEAD `26a0d913` → **exit 1**（9 条结构化 ERRORS，首条明确 tip mismatch；**非 exit 2**）——预期失败，不构成验证器故障 | 2026-12-13 | 同上 | **F-4 r5 复验负向控制（追加）** |
| [evidence/verification-environment-r5.txt](evidence/verification-environment-r5.txt) | **r5 验证环境**：r4 验证器出处（blob `27462574` / LF sha256 `592bf9ee…` / CRLF 工作副本 sha256 `2fdd2f63…`）、commit-map blob `b3a4e065`、PR #32 对齐 merge `24fecf6`、4 个独立网络 clone 出处与锚定 SHA、RUN1/2/3 命令与时间戳与退出码及统计、证据状态区分（旧输出历史化 / r3/r4 保留 / r5 追加）、工具链（Python 3.15.2 / git 2.56.1.windows.1）、边界遵守 | 2026-12-13 | 本地执行环境 | 环境记录 |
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

## 第三轮复审 F-4 补强执行（2026-12-12，Owner 补强指令，补强后重新提交第三轮独立复审）

- **复审发现（两项）**：① r3 修复版 `is_ancestor()` 对非 0/1 的 git 退出码经 `fail()` 记录后返回 False，而非立即抛出 RuntimeError——操作错误会被降格为普通验证错误并以 exit 1 结束；② 既有 git 致命错误演示只测试了 `resolve()`，未直接测试 `is_ancestor()` 的异常退出路径。
- **补强内容（验证模型不变：296 映射 / 4 collapse / 9 迁移提交 / 1999 源提交逐项核对未动）**：
  1. `is_ancestor()` 移至模块级；exit 0→True、exit 1→False，**其余退出码一律 `raise RuntimeError`（消息保留 `exit code N` + git stderr 原文）**，绝不 `fail()`、绝不计为 False（要求 1、4）。
  2. 新增独立测试 [test-is-ancestor-r4.py](evidence/test-is-ancestor-r4.py)：导入真实归档验证器模块，合成两提交仓实测 **0→True / 1→False / 128→RuntimeError** 三条路径 + 统计簿记 + "失败调用不产生普通断言记录" → **10/10 PASS**（要求 2）。
  3. 新增 **ancestry 调用统计**：destination/source 各自输出实际执行次数与 True/False 数，verdict 前打印（要求 3）。
  4. 新增**退出码契约**：0=ALL CHECKS PASSED / 1=普通断言失败（结构化 ERRORS）/ 2=FATAL git 操作错误（无 verdict）。消除 r3 隐患：未捕获 RuntimeError 曾以 exit 1 结束——与普通断言失败退出码相同。
- **全新输入重跑（r3 同标准：全新网络 clone、无旧工作副本/bundle/本地缓存；首次源 clone SSH 瞬断 `early EOF`，重试成功）**：
  - **RUN1 → exit 0，ALL CHECKS PASSED**（`d0182563` × `66425e7a`；4 collapse 逐项 fold ancestry True）；**统计：destination 26 次（True 12 / False 14）、source 4 次（True 3 / False 1）**。
  - **RUN2 → exit 0**（工作副本 HEAD=`ea493973`，验证目标仍为迁移 tip `66425e7a`，区分行正确打印）。
  - **RUN3 → exit 1**（负向控制，4 条结构化 ERRORS，**非 exit 2**——两类失败可区分）。
  - **专项检查（[f4-git-error-fatal-demo-r4.txt](evidence/f4-git-error-fatal-demo-r4.txt)）**：变异 commit-map 使 `is_ancestor()` 在真实图遍历中收到 git 128 → 即使普通断言错误已累积（295≠296、10≠9），仍立即 **FATAL + exit 2**、无 ERRORS、无 verdict、无 False 祖先判定；bogus ref 演示 `resolve()` 路径同样 FATAL + exit 2。
- **验证器与测试出处**：r4 验证器 sha256 `592bf9ee…`（git blob `27462574…`），基于 r3 版 blob `0913147a` 修改；测试脚本 sha256 `9e8678a7…`（blob `e0422943…`）；完整环境记录见 [verification-environment-r4.txt](evidence/verification-environment-r4.txt)。
- **边界遵守**：未改 ai-pm / ai-pm-frontend（只读 clone）；未启用/触发 CI；未合并 PR #59；未合并 PR #32 且其分支未改动；未覆盖任何旧输出（r1–r3 证据原样保留）；DEV-TASK-053 保持 **In Review**；第三轮独立复审已完成并建议 F-4 PASS（见 `review-submission-r4.md`），Task 最终验收仍待 Owner。

## F-4 r5 复验执行（2026-12-13，Owner「F-4 第三轮验证」指令，PR #32 分支对齐后执行）

- **背景与边界**：本轮为 Owner 2026-12-13 派单的证据性复验（evidence-only）：DEV-TASK-053 的 2026-12-12 **ACCEPTED / COMPLETED** 状态不变，F-1～F-4 结论不变；r5 只在治理仓 PR #32 分支追加证据并更新本索引，不改任务状态、不合任何 PR、不动 ai-pm / ai-pm-frontend、不启用 Frontend CI。
- **验证器**：r4 补强版（git blob `27462574…`、LF sha256 `592bf9ee…`，与已归档 r4 版逐字节一致；F-4 修复——两参数 `merge-base --is-ancestor`、非 0/1 退出码 RuntimeError、退出码契约 0/1/2、ancestry 调用统计——完整保留）。分支旧的 r3 版 blob `0913147a` 仅存于 git 历史，本轮未执行。PR #32 分支先与 main `d3a0777` 对齐（merge `24fecf6`：任务文件/README 取 main 权威版，验证器取 main r4 版，分支 §5 第二轮复审记录保留于 [independent-review.md](independent-review.md)）。
- **全新输入**：4 个独立网络 clone（`git@github.com:Idevance/...`，21:55:38–22:28:52）：源仓 `ai-pm-source-fresh`（master @ `44bd2be6`，含基线 `d0182563`）；目标仓 3 个独立 clone `ai-pm-frontend-fresh-run1/2/3`（HEAD 均为当日 main @ `26a0d913`，均含迁移 tip `66425e7a`）。无旧工作副本/bundle/本地历史缓存/filter-repo 状态。
- **RUN1 → exit 0，ALL CHECKS PASSED**（`d0182563` × `66425e7a`）：验证器打印目标 clone HEAD=`26a0d913` 的 remediation-HEAD 区分行，历史验证锚定迁移 tip；1999 源提交 / 296 1:1 / 9 迁移提交 / 根父 `046aed72`；4 个 lineage-collapse 逐项 fold ancestry True；统计 destination 26 次（True 12 / False 14）、source 4 次（True 3 / False 1）——与 r4 完全一致。见 [run1-verify-final-r5.txt](evidence/run1-verify-final-r5.txt)。
- **RUN2 → exit 0，ALL CHECKS PASSED**（独立 fresh clone；`--destination-ref` 仍为 `66425e7a`）：实际 fetch HEAD=`26a0d913`（验收后 main 现状）被单独记录，验证器正确区分当前 HEAD 与历史迁移 tip，历史验证始终以迁移 tip 为对象。见 [run2-verify-final-r5.txt](evidence/run2-verify-final-r5.txt)。
- **RUN3 → exit 1（负向控制，预期失败）**：`--destination-ref` 故意传当前整改 HEAD `26a0d913`；9 条结构化 ERRORS，首条即明确基线不匹配（`destination migration tip mismatch: 26a0d913… != 66425e7a…`），另含未登记提交 328≠305、log tip、迁移链不匹配；退出码 1（普通断言失败）而非 2（git 操作错误）——该预期失败不构成验证器故障。见 [run3-verify-final-r5.txt](evidence/run3-verify-final-r5.txt)。
- **证据状态区分**：第一轮 `verify-final-output.txt` 与第二轮 `verify-final-output-second-pass.txt`（缺陷验证器产物）仅为历史证据、不作为 F-4 通过证明（见工件索引既有标注）；r3/r4 输出为已验收的第三轮依据，原样保留；本轮 `run1/run2/run3-verify-final-r5.txt` 为 r4 修复版验证器在新 clone（目标 main 已前移至 `26a0d913`）上的再实证，属追加证据，不改变 2026-12-12 验收结论。环境与命令全文见 [verification-environment-r5.txt](evidence/verification-environment-r5.txt)。

## 关键结论（详见 migration-report.md）

1. 历史迁移：`git filter-repo --path`×7 提取；296/296 提交 1:1 映射、author/committer 元数据逐字段 100% 一致、3 个提交信息内嵌 SHA 由 filter-repo 规范重写（特性）、4 个 pruned 父引用折叠已逐一核验并登记；提取路径 tip 内容与源逐字节一致。
2. 本地验证全绿：`pnpm install --frozen-lockfile` / `typecheck` / `lint` / `test:unit`（1439/1439）/ `build` 全部 exit 0；门禁 `sync:vditor`、`check:i18n` 通过；`check:prism-tokens` 全量模式的 8 个违规经 pre-restructure 工作树对照证实为**源上即存在的存量问题**（CI 增量模式为绿），非迁移回归。
3. 未验证项：E2E（需后端二进制/QA PG 容器/内网 GitLab，清单与依赖见报告 §7）；Docker 镜像构建（网络受限的 docker.io 拉取，结果后补于报告 §6）；均为诚实标记，未伪报。
4. 边界遵守：源 `ai-frontend/` 与配套文件未删改；Frontend CI 未启用/触发（workflow 停放于 `.github/workflows-paused/`）；未合并 PR #59；`.npmrc`/`.env.*` 无凭据（全历史扫描）；未使用 GitHub-hosted runner。


## 最终验收与关闭（2026-12-12）

- Owner 明确授权 ChatGPT 决定最终验收。
- ADR-IDE-002 PR #59 已合并：`af83ff6fb291edd4c8924f75810e68bd79d57b8c`；PR closed / merged。
- F-4 r4 独立复审 PASS 建议，RUN1/RUN2=0、RUN3=1、Git fatal=2、独立测试 10/10；F-1/F-2 通过；F-3 的 14 skipped 按真实结果记录，不虚报通过。
- **DEV-TASK-053：ACCEPTED / COMPLETED。**
- 源前端清理、Frontend CI、发布、部署及生产配置变更仍是独立授权事项，均未执行。


## Post-acceptance source cleanup — 2026-12-12

The source cleanup was authorized separately after DEV-TASK-053 migration acceptance and completed through [Idevance/ai-pm PR #60](https://github.com/Idevance/ai-pm/pull/60), merged as `515e2d1c30dd61e7642d45058529b6fb6e503d34`. The migrated `ai-frontend/` tree, frontend-only helper scripts/configuration and obsolete backend-repository frontend workflow were removed (1,236 files / 214,557 lines). The backend source tree remains intact. This does not enable the independent frontend CI or authorize release/publication/deployment. See the [post-migration boundary report](../../docs/dev/reports/ai-pm-frontend-separation-followup-2026-12-12.md).
