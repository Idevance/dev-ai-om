# DEV-TASK-053 — Result Archive: AI-PM 前端仓库迁移

Task: [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](../../docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md)

- 归档日期：2026-12-12
- 执行者：ZCode（Owner 授权的迁移执行，任务派发于 2026-12-12）
- 状态：执行完成，**待独立验收**（以下均为候选证据，不构成验收）
- 源仓库：[Idevance/ai-pm](https://github.com/Idevance/ai-pm) `master` @ `d01825638e0f21520191ca31239a2a37263ba281`（迁移全程未改动）
- 目标仓库：[Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) `main` @ `66425e7a0539f6bc637e80b3459ab78af861d821`（推送后远端与本地逐字节一致；305 提交 = 296 历史迁移 + 9 迁移整理提交）

## 工件索引

| 工件 | 用途 | 创建日期 | 来源/出处 | 验证状态 |
|---|---|---|---|---|
| [migration-report.md](migration-report.md) | 迁移执行完整报告（源/目标 HEAD、方式、文件清单、测试结果、E2E 依赖、未决事项、源完整性确认） | 2026-12-12 | 本地执行环境 `C:\projects\tmp-dev-task-053` | 事实记录，待独立复核 |
| [evidence/commit-map.txt](evidence/commit-map.txt) | git filter-repo 旧→新完整提交映射（2000 行，含 header） | 2026-12-12 | `ai-pm-source/.git/filter-repo/commit-map`（filter-repo `a40bce548d2c` 原始产物） | 原始产物 |
| [evidence/pre-filter-commits.txt](evidence/pre-filter-commits.txt) | 源侧涉及 7 个提取路径的预期提交清单（279 个非 merge） | 2026-12-12 | 源 master @ `d0182563` 上 `git log --format` 生成 | 原始产物 |
| [evidence/verify-final.py](evidence/verify-final.py) | 历史一一对应验证脚本（296 历史提交 1:1/元数据/父子结构 + 9 迁移提交链核验） | 2026-12-12 | 本地编写，针对 `src-master`（bundle 还原的源全历史）与 `main` 运行 | 已执行 |
| [evidence/verify-final-output.txt](evidence/verify-final-output.txt) | 上脚本输出：**ALL CHECKS PASSED**（296 提取提交 1:1；9 迁移提交与文档一致；4 个已登记的 pruned 父引用拓扑折叠） | 2026-12-12 | 同上 | 终版验证证据 |
| [evidence/verify-history.py](evidence/verify-history.py) / [verify-history-output.txt](evidence/verify-history-output.txt) | 中间版验证器及其输出（保留过程记录；注意其输出曾含分支重命名后的假阳性，终版以 verify-final 为准） | 2026-12-12 | 本地编写 | 过程记录 |
| [evidence/final-head.txt](evidence/final-head.txt) | 推送前目标仓库 HEAD 记录 | 2026-12-12 | 本地 `git log` | 原始产物 |

## 独立复审

- [independent-review.md](independent-review.md)：2026-12-12 独立复审结论 **CHANGES_REQUIRED**。迁移仓库边界、源仓库保留、暂停 CI 和抽样历史元数据检查通过；Docker/pnpm 固定、声明运行时复验、mock E2E smoke、历史验证器可复现性仍需补证。任务保持 In Review，不关闭。

## 关键结论（详见 migration-report.md）

1. 历史迁移：`git filter-repo --path`×7 提取；296/296 提交 1:1 映射、author/committer 元数据逐字段 100% 一致、3 个提交信息内嵌 SHA 由 filter-repo 规范重写（特性）、4 个 pruned 父引用折叠已逐一核验并登记；提取路径 tip 内容与源逐字节一致。
2. 本地验证全绿：`pnpm install --frozen-lockfile` / `typecheck` / `lint` / `test:unit`（1439/1439）/ `build` 全部 exit 0；门禁 `sync:vditor`、`check:i18n` 通过；`check:prism-tokens` 全量模式的 8 个违规经 pre-restructure 工作树对照证实为**源上即存在的存量问题**（CI 增量模式为绿），非迁移回归。
3. 未验证项：E2E（需后端二进制/QA PG 容器/内网 GitLab，清单与依赖见报告 §7）；Docker 镜像构建（网络受限的 docker.io 拉取，结果后补于报告 §6）；均为诚实标记，未伪报。
4. 边界遵守：源 `ai-frontend/` 与配套文件未删改；Frontend CI 未启用/触发（workflow 停放于 `.github/workflows-paused/`）；未合并 PR #59；`.npmrc`/`.env.*` 无凭据（全历史扫描）；未使用 GitHub-hosted runner。
