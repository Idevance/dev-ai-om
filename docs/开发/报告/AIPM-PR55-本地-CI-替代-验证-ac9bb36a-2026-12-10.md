# AIPM-PR55 — Idevance/ai-pm PR #55 本地测试替代验证报告（2026-12-10）

- **Status**: Completed（本地验证记录；待专家评审与 Owner 验收。本文件的存在不构成对 PR #55 的批准或合并授权）
- **观察时间**: 2026-12-10 20:30–21:40 (+08:00)，两轮（定向复现 + 全量扩展）
- **验证对象**: `Idevance/ai-pm` PR #55，分支 `feat/team-wide-collaboration-greenfield`
- **基线**: 目标 HEAD `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`（= dde41297 之后 12 个 DEV-TASK-050 提交；快进校验一致）；PR base = `1e85c77d75cf145838f1068f3c1850fe07261f3d`（master 停在 fork 点未动）
- **信息来源**: 本地实际执行的测试/静态检查输出（日志本地留档，见 §7）；GitHub Actions 实况经 `gh` 查询（run [48538129887](https://github.com/Idevance/ai-pm/actions/runs/48538129887) / [48538129891](https://github.com/Idevance/ai-pm/actions/runs/48538129891)，head = ac9bb36a）
- **覆盖限制**: 本轮范围为 PA-07/PA-08 对应的 Rust 测试与静态检查（用户指定）；frontend 非本轮范围（同会话早前已做替代验证，见 §6 附注）。执行环境为 Windows 主机 + Docker Linux 容器，非 GitHub 托管 runner，差异见 §6。
- **执行者**: ZCode agent（用户授权会话）；报告提交至 dev-ai-om `main`（mainline-only 纪律）

**声明：本报告全部结论来自本地验证，不构成、也不得被解读为 GitHub Actions CI 通过。** CI 上 `frontend` 作业至今 QUEUED（从未执行完成），`Linux full tests (shard 1/4)` 为 FAILURE，两者均未被"补通过"。

---

## 1. 测试机器与操作系统

| 项目 | 值 |
|---|---|
| 主机 | Windows 11 x64（build 10.0.26300），32 逻辑核 |
| 主机工具链 | rustc 1.100.0 (0ef1bc386 2026-11-09) / cargo 1.100.0 (3acc79c0c 2026-11-05) / cargo-nextest 0.9.152 / sccache 0.19.0 / git 2.56.1.windows.1 |
| Linux 复现环境 | WSL 不可用（本机仅有 `docker-desktop` 工具发行版，无通用发行版与 bash），改用 **Docker Desktop 29.9.3 (linux/amd64)** 容器 `rust:1-bookworm`（容器内 rustc/cargo 同为 1.100.0，与 CI `stable` 对齐） |
| 数据库 | 主机链：既有测试容器 `aipm-teamwide-test-pg`（PostgreSQL 16.16，127.0.0.1:16437）；Linux 链：临时 `postgres:16` service 容器（同 docker 网络 `pr55-net`，按 CI 步骤调优 fsync/full_page_writes/synchronous_commit=off、max_locks_per_transaction=1024） |

## 2. 实际 HEAD 与只读约束

- `git fetch origin` 后本地原在 `dde41297`（落后 12 提交），`git merge --ff-only` 快进至目标；`git rev-parse HEAD` = `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`，与目标完全一致。
- 验证全程只读：结束后 `git status --porcelain` 为空（源码零改动）；未提交、未推送、未合并 PR。

## 3. CI workflow 识别

| Workflow | 关键作业与命令 |
|---|---|
| `pa07-blast-radius.yml` (PA-07) | unit：`cargo test --locked -p pm-domain item_count` + `cargo test --locked -p pm-ai --lib self_review`（无 DB）；integration：`cargo test --locked -p pm-ai --test orchestrator batch_create_tasks`（postgres:16 service；`RUSTC_WRAPPER=env` 绕过仓库 `.cargo/config.toml` 的 sccache 包装） |
| `pa08-registry-portability.yml` (PA-08) | windows-mirror-lock（镜像锁测试 + `cargo check -p ai-pm-runner/ai-pm-worker --locked`）；public-registry-build（`cargo metadata --locked`、Digua 4 crate crates.io 解析、`cargo check --workspace --locked`、`cargo clippy --workspace --all-targets --locked`、migration 版本唯一性、promtool 规则校验、变更文件按 edition 分组 `rustfmt --check`）；linux-test-archive + **4 分片 nextest 全量**（`--partition hash:N/4 --test-threads 2 --no-fail-fast`）；doctests（`cargo test --workspace --doc --locked`） |
| `frontend-ci.yml` | 非本轮指定范围，见 §6 附注 |

## 4. 执行命令与结果总表

### 4.1 重点集成测试（用户要求 4）

| # | 环境 | 命令 | 结果 |
|---|---|---|---|
| W-1 | Windows | `cargo nextest run -p pm-api --test team_authority_matrix --locked` | **FAIL**：8 passed / 1 failed |
| W-2 | Windows | `cargo test --locked -p pm-api --test team_authority_matrix project_roster_product_feed_and_activity_obey_caller_scope -- --exact`（隔离重跑） | **FAIL**（确定性） |
| L-3 | Linux 容器 | 同 W-1 + W-2 | **FAIL**：同样 8+1、隔离同败 → **Windows/Linux/CI 三方一致，实锤代码缺陷** |

### 4.2 PA-07 两作业

| # | 环境 | 命令 | 结果 |
|---|---|---|---|
| L-1 | Linux 容器 | `cargo test --locked -p pm-domain item_count` | **PASS** 2/2 |
| L-2 | Linux 容器 | `cargo test --locked -p pm-ai --lib self_review` | **PASS** 10/10 |
| L-3 | Linux 容器 | `cargo test --locked -p pm-ai --test orchestrator batch_create_tasks` | **PASS** 2/2 |
| W | Windows（同会话早前） | 同上三命令 | **PASS** 2/2、10/10、2/2 |

### 4.3 相关 crate 完整集成测试 + workspace 全量 + 静态检查（用户要求 5）

| # | 环境 | 命令 | 结果 |
|---|---|---|---|
| W-3 | Windows | `cargo nextest run --workspace --locked --no-fail-fast`（DATABASE_URL→本地 PG） | **2085 run：2081 passed / 4 failed / 1 skipped**（rc=100；总数 2086 与 CI 四分片合计一致） |
| L-4 | Linux 容器 | `cargo test --locked -p pm-application`（26 个测试二进制） | **423 中 422 passed / 1 failed**（失败项 = §5 ④） |
| W-4 | Windows | `cargo test --workspace --doc --locked` | **PASS**（1 doctest，0 失败） |
| W-5 | Windows | `cargo clippy --workspace --all-targets --locked` | **PASS**（rc=0；0 error / 158 warning，CI 同样容忍 warning） |
| W-6 | Windows | `cargo check --workspace --locked` | **PASS** |
| W-7 | Windows | rustfmt 变更文件检查（CI Python 脚本语义复刻：`git diff --name-only --diff-filter=ACMR 1e85c77d...HEAD -- '*.rs'` → **291 个文件** → 按包 edition 分组）→ `rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false <291 files>` | **PASS** |
| W-8 | Windows | `cargo metadata --locked --format-version 1 --no-deps`；Digua 4 crate（digua_common_jwt/consul/file_sdk/http_client）Cargo.lock→crates.io 解析 | **PASS** |
| W-9 | Windows | migration 版本唯一性检查 | **PASS** |
| W-10 | Windows | windows-mirror-lock 作业复刻（镜像锁测试 + 两个 `cargo check`） | rc=0；但第一步 **0 matched**（见 §5 ⑤） |
| W-11 | Windows | `docker run --rm prom/prometheus:v3.5.0 check rules infrastructure/monitoring/pa08-alerts.yml` | **PASS**（SUCCESS: 6 rules） |
| L-5 | Linux 容器 | 受控复跑④：容器内配置 `git config --global user.email/user.name` 后 `cargo test --locked -p pm-application --test external_commit_loop force_push_rebuilds_anchor_instead_of_guessing_range -- --exact` | **PASS 1/1**（环境补齐验证，未跳过测试） |

## 5. 失败日志与原因分析（全部保留日志，未跳过任何失败测试）

### ① 代码缺陷 ×1：`pm-api::team_authority_matrix::project_roster_product_feed_and_activity_obey_caller_scope`

```
panicked at apps/pm-api/tests/team_authority_matrix.rs:919:6:
called `Result::unwrap()` on an `Err` value: Database(PgDatabaseError { code: "23514",
message: "new row for relation \"product\" violates check constraint \"ck_product_status\"",
detail: Some("Failing row contains (..., 'DEV-TASK-050 Product', ..., active, 'DEV050-…')"),
constraint: Some("ck_product_status"), schema: Some("core"), table: Some("product") })
```

**归因：代码缺陷（测试 fixture）——已验证事实**。PR 新增 fixture `seed_read_product`（team_authority_matrix.rs:911）插入 `core.product` 用 `status='active'`；迁移 `0044_run_start_gates.sql:14-17` 已把约束重建为 `CHECK (status IN ('normal','suspended','resuming','archived'))` 且 `SET DEFAULT 'normal'`（0040 的 active/abandoned 词表已废弃）。三方（Windows 主机 / Linux 容器 / CI shard 1/4）同败，确定性复现。该 fixture 仅被此 1 个测试调用，其余 8 个 matrix 测试与其它文件的 product fixture（不写 status）不受影响。
**修复建议（待 Owner 授权实施）**：fixture 去掉 status 列（走默认值 `'normal'`）或改写 `'normal'`，一行改动；修复只动 `apps/pm-api/tests`，重推后 PA-07 不会触发，仅 PA-08 分片重跑。

### ② 环境问题 ×3：`pm-api::e2e_flow`（flow_01_precondition_real_remotes_reachable、flow_01_verify_real_remotes、flow_04_cold_start_import_from_real_repo）

```
GitLab ls-remote failed for git@192.168.2.16:tooling/ai-pm.git: git network error:
ssh: connect to host 192.168.2.16 port 22: Connection timed out
（flow_01_verify / flow_04 同为 status:"unreachable" 断言失败）
```

**归因：环境问题——已验证事实**。测试按设计使用真实内网 GitLab SSH 远端（可用 `AI_PM_E2E_REPO_GITLAB` / `AI_PM_E2E_SSH_KEY` / `AI_PM_E2E_ALLOWED_HOSTS` 覆盖）。CI 上 `flow_01_precondition_real_remotes_reachable` **0.010 秒通过**的机制是自跳过守卫：runner 无 `~/.ssh/id_rsa` 时测试直接 `return`（e2e_flow.rs:1259 `ssh_private_key().is_none()` 分支）。本机 Administrator 存在 SSH 密钥 → 守卫放行 → 真连 192.168.2.16:22 → 超时。非代码缺陷、非依赖问题；与 CI 绿灯不矛盾。

### ③ 环境问题 ×1：`pm-application::external_commit_loop::force_push_rebuilds_anchor_instead_of_guessing_range`

```
fatal: unable to auto-detect email address (got 'root@39102bbbf70b.(none)')
git ["-c", "commit.gpgsign=false", "commit", "-q", "--amend", "-m", "init (rewritten)"] failed
panicked at crates/pm-application/tests/external_commit_loop.rs:390:9
```

**归因：环境问题（受控复跑证实）**。测试构建本地 git fixture 仓库并提交；fresh 容器无 git 身份 → commit 失败。Windows 主机（有全局 git 身份）与 CI runner（镜像自带身份）均通过。容器补齐 git 身份后单跑 **PASS 1/1**（L-5）。

### ④ 依赖问题：无

`--locked` 全量解析成功；Digua 4 crate 全部命中 crates.io；migration 版本无重复；无版本冲突。

### ⑤ 附加发现（存量 CI 漂移，非 PR #55 引入）——推断+建议，需 Owner 裁决

`windows-mirror-lock` 作业第一步守卫测试 `active_mirror_lock_cannot_be_stolen_even_when_lockfile_mtime_is_stale` **在当前代码库已不存在**（`df831e7f` 引入 → `1c0a16a8` 建 CI 作业 → `9018b816` SEM/Artifact 集成时删除测试但作业保留），该步 **0 匹配空过**——CI 与本地行为一致均 rc=0，属"假绿"作业。
**建议**：向 owner 报 issue（恢复测试或修正作业定义）。

## 6. 与 GitHub Actions 未完成/失败项的差异

| CI 检查（ac9bb36a 实况） | CI 结论 | 本地验证 | 一致性说明 |
|---|---|---|---|
| PA-07 unit / integration | SUCCESS | PASS（Win+Linux 双环境） | 一致 |
| Linux full tests shard 1/4 | **FAILURE** | 复现同 1 个失败（①） | 一致（CI 548 run 547 过 = 本地同） |
| Linux full tests shard 2/3/4 | SUCCESS | 对应测试集本地全过 | 一致（②③在 CI 分别因自跳过/自带 git 身份而通过） |
| windows-mirror-lock / public-registry-build / archive / doctests | SUCCESS | 本地复刻 PASS | 一致（⑤空匹配假绿两边一致） |
| **frontend** | **QUEUED（从未完成）** | 本轮范围外 | 附注：同会话早前的本地替代验证——`check:prism-tokens` **FAIL 1 条存量违规**（ProjectCreateView.vue:495 断点 1700px；master@1e85c77d 已存在且有 DEF-ALPHA-01 2026-11-24 设计依据；脚本按整文件扫描，PR 7bdd8d85 触碰该文件即报，CI 真跑亦会报；需 Owner 裁决白名单/豁免），i18n ✅ / typecheck ✅ / unit 1440/1440 ✅ / lint ✅ / build ✅。另发现 `frontend-ci.yml` prism 步用 PowerShell 语法 `$env:PRISM_BASE_SHA`，Linux runner 下会损坏该步 |

**本地与 CI 环境差异清单**：① 主机链为 Windows（CI 为 ubuntu-latest），核心失败已在 Linux 容器交叉验证；② 本地不分片（单次全量 `--no-fail-fast`；CI 为 hash 分片 + `--test-threads 2` + 预构建 archive）；③ 容器链无 sccache（按 CI 方式 `RUSTC_WRAPPER=env` 绕过，未绕过会秒败——已实测）；④ 容器缺 git 身份导致③（按 CI runner 环境补齐后复跑通过）；⑤ 本机有 SSH 密钥导致②（CI runner 无）；⑥ nextest 本地 0.9.152 vs CI install-action 版本；⑦ PostgreSQL 16.16（主机）/ postgres:16（容器）≈ CI 同镜像，调优参数按 CI 步骤复刻。

## 7. 日志留档（本地，未提交入库）

目录：`C:\projects\review-tmp\pr55-ac9bb36a-logs\`
`win-chain.sh` + `fmt_changed.log` / `metadata_lock.log` / `migration_versions.log` / `mirror_lock_windows.log` / `nextest_workspace_full.log`（全量 2085 测试完整输出）/ `doctests_workspace.log` / `clippy_workspace.log` / `check_workspace.log` / `promtool_alerts.log`；`linux-chain.sh` + `linux-inner.sh` + `linux_pa07_unit.log` / `linux_pa07_integration.log` / `linux_team_authority_matrix.log` / `linux_pm_application_full.log`；`linux-confirm.sh` + `linux_confirm_env.log`（git 身份受控复跑）。
按仓库规则未把大体积原始日志提交入库；如需长期归档，由文档维护者按 `result/` 授权流程处置。

## 8. 结论

**已验证事实**：
1. PR #55 在 `ac9bb36a` 存在 1 个确定性、平台无关的测试代码缺陷（①），是 CI shard 1/4 失败的唯一代码原因。
2. 其余 4 个本地失败均为环境性问题（②③），在 CI 环境中不构成失败。
3. PA-07 两作业三方（CI / Windows / Linux）全绿；rustfmt、Clippy、lockfile 可移植性、migration、promtool、doctests、windows-mirror-lock（注意⑤假绿）本地全部通过。
4. 依赖问题：无。
5. 全程只读：源码零改动，未提交/推送/合并 ai-pm；HEAD 保持 `ac9bb36a`。

**推断（标注为推断）**：⑤ windows-mirror-lock 假绿为存量漂移；§6 frontend 附注中 prism 违规"CI 真跑也会报"基于脚本整文件扫描语义与 base sha 未变的核验。

**建议**：① 修复 `seed_read_product` status（一行，需 Owner 授权后由实施侧执行）；② prism 白名单/豁免由 Owner 裁决（可另开 issue）；③ windows-mirror-lock 假绿作业报 issue；④ 在 CI 全绿前（frontend 长期排队），本报告可作为合并评审的本地替代验证证据，但不替代 Owner 最终验收。

**未知项**：frontend self-hosted runner 何时恢复在线不可知；`linux-test-archive` 分片组合在本地未复刻（不影响结论，因本地为不分片全量）。
