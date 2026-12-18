# AIPM-PR55 — DEV-TASK-050 fixture 缺陷修复与本地验证报告（61196442，2026-12-10）

- **Status**: Completed（本地修复验证记录；待 GitHub CI 与 DEV-TASK-043 独立评审。本报告不构成对 PR #55 的批准或合并授权）
- **修复对象**: `Idevance/ai-pm` PR #55 分支 `feat/team-wide-collaboration-greenfield`
- **修复 commit**: `611964426b494ec9d560cc19372320f8df14d3ab`（父提交 = `ac9bb36a221b2859f5aee4c21a4b3cb72c32ba8e`，即上轮验证报告所验证的 HEAD）
- **前置输入**: [AIPM-PR55 本地 CI 替代验证报告 @ac9bb36a](AIPM-PR55-local-ci-substitute-verification-ac9bb36a-2026-12-10.md)（§5①：fixture `status='active'` 违反 0044 `ck_product_status`）
- **执行环境**: Windows 11 x64 主机（rustc/cargo 1.100.0、nextest 0.9.152、PostgreSQL 16.16 `aipm-teamwide-test-pg` @127.0.0.1:16437）+ Docker Desktop 容器 `rust:1-bookworm`（rustc/cargo 1.100.0，临时 `postgres:16` service 按 CI 步骤调优，独立网络）
- **日志留档（本地，不入库）**: `C:\projects\review-tmp\pr55-fixture-fix-logs\`（win_fmt/win_pmapi_full_nofailfast/win_clippy_workspace/linuxfix_* /chain*.log）

---

## 1. 缺陷真实原因（两处，均在 `apps/pm-api/tests/team_authority_matrix.rs`）

1. **fixture 词表过期（上轮报告已定位）**：`seed_read_product`（:911）插入 `core.product` 用 `status='active'`；迁移 `0044_run_start_gates.sql:14-17` 已把 `ck_product_status` 重建为 `CHECK (status IN ('normal','suspended','resuming','archived'))`。INSERT 触发 23514，`.unwrap()` panic —— 测试在播种阶段即死，CI Linux full tests shard 1/4 由此 FAILURE。
2. **断言口径缺陷（被缺陷 1 掩蔽，修复 1 后才暴露）**：`project_roster_product_feed_and_activity_obey_caller_scope` 内 :1256 的零副作用断言统计租户内**所有** principal 的 `work_item_read_state` 行并断言为 0。但同一测试 :1174 的 owning-Team Member **已授权**读取（200 OK）走 `activity_detail_handler` 的"打开即标已读"语义（feeds.rs:373，PA-05-09）必然写入 member 自己的行；且同测试 :1291 又正向断言 owner 打开后 read_rows==1。**该测试自诞生起即不可能通过**（此前每次都死于缺陷 1，从未运行到此处）。这是断言统计口径错误，不是授权代码缺陷：四个 machine 通道的 404/mark-all-read `updated:0` 断言全部通过，machine token 按 `(provider, tenant_id, subject)` 解析到与 owner 相同的 principal，被拒路径零写入。

## 2. 修复内容（最小改动，+8/-3，仅此一文件）

1. fixture：`status='active'` → `status='normal'`（与同 PR 通过 CI 的 `run_claim_lifecycle.rs:254` 显式 status fixture 同惯例；也可走 0044 默认值，保留显式列以便意图明确）。
2. 断言口径：`SELECT count(*)` 增补 `AND principal_id = $3`（绑定 `w.owner_pid`），并在注释中说明 machine 通道与 owner 同 principal、断言时点在 owner 自己的已授权读取之前。**被拒 principal 的零副作用不变量保持原强度**：若 machine 通道守卫回归漏行，该 principal 的 read_state 行会出现、断言即红；member 的已授权副作用不再被误伤。授权语义（TrustedHuman 团队读 / ExplicitGrant 拒绝 / 跨租户 404 / machine fail-closed）零改动。

## 3. 本地验证命令与结果

| # | 环境 | 命令 | 结果 |
|---|---|---|---|
| V-1 | Windows | `cargo nextest run -p pm-api --test team_authority_matrix --locked` | **PASS 9/9**（修复前基线：8 passed/1 failed） |
| V-2 | Linux 容器 | 同 V-1（`cargo test --locked`，含隔离复跑 `project_roster_product_feed_and_activity_obey_caller_scope -- --exact`） | **PASS 9/9 + 隔离复跑 1/1**（容器内 git diff 确认 +8/-3 为唯一差异） |
| V-3 | Windows | `cargo nextest run -p pm-api --locked --no-fail-fast` | 589 run：**586 passed / 3 failed**（3 败全部 = 上轮报告§5②已知 e2e_flow 环境失败：内网 GitLab 192.168.2.16:22 不可达；CI 上因 runner 无 SSH key 自跳过，非代码缺陷） |
| V-4 | Windows | `rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false apps/pm-api/tests/team_authority_matrix.rs` | **PASS**（复刻 PA-08 changed-file rustfmt 检查语义） |
| V-5 | Linux 容器 | 同 V-4 | **SKIPPED**：`rust:1-bookworm` 镜像未含 rustfmt 组件（`rustup component add rustfmt` 未执行）；V-4 同版本 rustfmt 已覆盖 |
| V-6 | Windows | `cargo clippy --workspace --all-targets --locked` | **PASS rc=0**；改动文件 0 警告（存量 warning 与 ac9bb36a 基线一致，CI 同样容忍） |
| V-7 | Windows | workspace 全量测试 | 未复跑：上轮报告已在 ac9bb36a 完成 workspace 全量（2081/2085，唯一代码缺陷即本次修复对象），本次 diff 仅限该测试文件，pm-api crate 全量（V-3）已绿 —— 以基线 + 增量覆盖，标注为推断性充分而非 CI 等效复跑 |

**失败日志**：修复前两处失败日志保留于 `review-tmp/pr55-ac9bb36a-logs/`（上轮）与本目录 chain.log（首轮复现 :1264 断言失败，Win+Linux 同点同值）。

## 4. 与 GitHub CI 的关系（结果补记，2026-12-10 同日）

- 推送 `61196442` 后 GitHub 已对**新 HEAD** 触发全部 workflow，并已出结论（经 `gh run view` 核实 headSha = `611964426b494ec9d560cc19372320f8df14d3ab`）：
  - **PA-07 run `48560397745`：SUCCESS**（unit + integration）。
  - **PA-08 run `48560397750`：SUCCESS**（全部 8 作业，含此前 FAILURE 的 `Linux full tests (shard 1/4)` —— 本次修复目标检查 —— 以及 shards 2/3/4、archive、doctests、public-registry-build、windows-mirror-lock）。
  - Frontend CI run `48560397807`：仍 **QUEUED**（自托管 runner 长期离线，从未执行；Owner 已定性非阻塞，未被"补通过"）。
- §3 的本地验证记录与 §4 的 CI 结论是两类独立证据；PR 状态检查面板与 PA-08 run 实况为准。**本报告仍不构成对 PR #55 的批准或合并授权。**

## 5. 结论

1. PR #55 在 `ac9bb36a` 的 CI shard 1/4 FAILURE 根因（fixture 词表）已修复；本地双环境证实还潜藏第二个同文件断言口径缺陷并一并修复 —— 仅 `apps/pm-api/tests/team_authority_matrix.rs` 一个文件，+8/-3。
2. DEV-TASK-050 已确认的授权语义未改动；测试对 TrustedHuman / ExplicitGrant / 跨租户 / Product Member 非授权边界的覆盖全部保留，且此前从未真正执行的 caller-scope 断言矩阵首次可实际运行。
3. 后续：等待 CI 对新 HEAD 的结果 → DEV-TASK-043 独立评审需基于新 HEAD 重新基线 → 合并仍需 Owner 显式授权。
