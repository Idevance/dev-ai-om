# ai-pm CI 现状审计（分级测试任务 · 第一阶段）

- 状态：**Draft — 已交付执行会话，独立评审与 Owner 确认为独立门**
- 观察时间：2026-12-11
- 审计基线：Idevance/ai-pm `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`（含 `1e85c77d~1` 历史与 2026-12-10 CI 运行日志）
- 信息来源：workflow 源文件逐行核对（非按名称推断）、GitHub Actions API/日志（run `48588938695`、`48560397750`、jobs `149305736785` 等）、`cargo metadata`、三路源码审计（workspace 依赖图 / 前端 / 数据库与共享状态）、`docs/reference/ai-pm-test-performance-v1.md` 与 `docs/reference/pa08-ci-performance-baseline.md`
- 关联交付：设计文档 [ai-pm-ci-tiered-testing.md](../architecture/ai-pm-ci-tiered-testing.md)；实施分支 `ci/tiered-testing`（PR #58 Draft）
- 覆盖限制：分支保护配置不可读（API 403）；计费分钟为按 GitHub 费率倍数估算；frontend runner 在线状态由运行记录推断

## 1. Workflow 触发条件（实测源文件，非名称推断）

| Workflow | 触发 | 路径过滤 |
|---|---|---|
| `frontend-ci.yml` | PR+push(master)+dispatch | `ai-frontend/**` + 自身 |
| `pa07-blast-radius.yml` | PR+push(master)+dispatch | `Cargo.toml`/`Cargo.lock`/`crates/pm-domain/**`/`crates/pm-ai/**`/`policies/ai-pm-ai-lead-v2.yaml` + 自身 |
| `pa08-registry-portability.yml` | PR+push(master)+dispatch | `Cargo.toml`/`Cargo.lock`/`.cargo/config.toml`/`crates/**`/`apps/**` + 自身 |
| `sem-inbox-contract-tests.yml` | 仅存在于 PR #55 分支（master 无此文件） | — |

关键事实：**任何 `crates/**` 或 `apps/**` 变更都会触发 PA-08 全 workspace 验证**；无任何 crate 级影响分析。

## 2. 每个 Job 的实际执行命令

PA-08（6 jobs）：
- `windows-mirror-lock`（windows-latest）：`cargo test -p pm-infrastructure --lib active_mirror_lock_cannot_be_stolen_even_when_lockfile_mtime_is_stale --locked`；`cargo check -p ai-pm-runner --locked`；`cargo check -p ai-pm-worker --locked`
- `public-registry-build`（ubuntu）：`cargo metadata --locked`；Digua crates.io 源校验；`cargo check --workspace --locked`；`cargo clippy --workspace --all-targets --locked`；迁移版本唯一性检查；promtool 校验 `infrastructure/monitoring/pa08-alerts.yml`；变更 .rs 按 edition 分组 `rustfmt --check`
- `linux-test-archive`（ubuntu）：`cargo nextest archive --workspace --locked`（`CARGO_PROFILE_TEST_DEBUG=0`）→ artifact
- `linux-test-shards` ×4（ubuntu）：postgres:16 service + `ALTER SYSTEM` 调优（fsync off、max_locks=1024 等）→ `cargo nextest run --partition hash:N/4 --test-threads 2 --no-fail-fast`
- `linux-doctests`（ubuntu）：`cargo test --workspace --doc --locked`

PA-07（2 jobs）：`cargo test --locked -p pm-domain item_count`；`cargo test --locked -p pm-ai --lib self_review`；`cargo test --locked -p pm-ai --test orchestrator batch_create_tasks`（postgres service）。

Frontend（1 job，self-hosted `[self-hosted, internal-registry]`）：`pnpm install --frozen-lockfile` → prism tokens + i18n 检查 → `pnpm typecheck` → `pnpm test:unit`（vitest）→ `pnpm lint` → `pnpm build`。

## 3. Job 耗时与并行关系（实测 2026-12-10 两次运行）

run `48588938695`（PR55 @ 精确 head，全部并行启动）：

| Job | 耗时 |
|---|---|
| windows-mirror-lock | 1m57s |
| public-registry-build | 2m17s |
| Linux workspace doctests | 1m47s |
| linux-test-archive | 3m24s |
| shards 1–4（archive 后串行启动） | 4m16s–4m49s |
| **PA-08 端到端墙钟** | **8m16s** |

run `48560397750` 形状一致（墙钟约 8.5m）。PA-07 同 PR：unit 1m51s、integration 2m08s（并行）。

计费估算/PR（hosted 费率，Windows×2 倍）：约 **34 计费分钟**（PA-08 ≈30 + PA-07 ≈4）。

历史基线：`docs/reference/pa08-ci-performance-baseline.md` 记录 archive+shard 改造前 hosted CI 为 **22m17s**。即现有优化已把全量从 22m17s 降至 8m16s（warm cache），剩余优化空间在"触发范围"维度。

并发与取消：三个 workflow 均按 PR 号 cancel-in-progress；PA-07 无 concurrency 组（2026-12-10 十次连续 push 各自产生 PA-07 运行，产生重复计费）。

## 4. 每次提交重复执行的测试

- 任意 `crates/**` 单文件变更（含注释级改动）→ 全 workspace：`cargo check --workspace`、`clippy --workspace`（236 个测试二进制全部重编入 archive）、2,095 个测试分 4 shard 全跑、全量 doctests、Windows 编译。
- 实测日志：shard 1/4 `Starting 548 tests across 236 binaries (1547 skipped)` → 全量合计 **2,095 tests / 236 binaries**（全部因一次局部变更执行）。
- doctests 全 workspace 仅 **1 个真实 doctest**（10 个 crate 有 doc 目标），却独占一个含 postgres service 的 job。
- PA-07 的三个测试均包含于 4 shard 全量之内，属重复执行（其价值在 policies 阈值语义的定向快速回归）。

## 5. Rust crate 依赖关系（cargo metadata 实测，12 个 workspace 成员）

```
pm-domain(叶)              kb-pc-contracts(叶)        idevance-sem-sdk(叶)      idevance-artifact-client(叶)
pm-application  → [kb-pc-contracts, pm-domain]
pm-infrastructure → [kb-pc-contracts, pm-domain, pm-application]（依赖倒置，有文档）
pm-ai → [kb-pc-contracts, pm-application, pm-domain, pm-infrastructure]
pm-mcp → [pm-application]
pm-worker → ai-pm-worker → [pm-ai, pm-application, pm-infrastructure]
pm-api → [kb-pc-contracts, pm-application, pm-ai, pm-domain, pm-infrastructure, pm-mcp]
ai-pm-runner → []（刻意零 server 依赖）
```

dev-dependency 契约耦合（影响测试构建）：pm-application dev-deps pm-ai/pm-infrastructure；pm-infrastructure dev-deps pm-ai；pm-mcp dev-deps pm-domain；pm-api dev-deps pm-domain。

反推闭包示例（`impact_analysis.py` 实测）：改 pm-mcp → {pm-mcp, pm-api}；改 kb-pc-contracts → 7 crate；改 pm-domain → 8 crate。

## 6. 前端与后端测试的依赖关系

- **单测层零耦合**：`pnpm test:unit`（vitest，234 个测试文件）全部经 `vi.mock` 打桩 adapter 层，不需要后端、数据库或 Rust 构建产物。
- 耦合点仅有两处，均非测试依赖：(1) `ai-frontend/packages/contracts` 内**手工同步的生成物快照**（error-codes/permissions/OpenAPI client，DO NOT EDIT，源在上游 lmms 仓）；(2) 私有 Verdaccio（192.168.2.12:14873）的 6 个 `*-services@1.10.1` tarball。
- Playwright e2e（24 spec）需要真实 pm-api+gateway+DB，**不在当前 PR CI 内**（配置存在但无 CI job）。
- 结论：前端测试选择与后端变更**无自动联动**；分级设计中前端按自身路径触发、步骤不减。

## 7. 共享数据库 / 全局状态依赖

- **1,367 处 `#[sqlx::test]`** 全部带 `migrations = "../../migrations"`：每测试独立临时 DB + 迁移回放；无测试依赖预播种模板（template1 播种纯为提速：per-case 迁移 380–410ms → 5ms，见性能基线文档）。
- `setup-test-db.sh` 的 `max_locks_per_transaction ≥256` 是**正确性前提**（0001 基线单事务数百表，默认 64 在 20 并发下耗尽锁表 → 偶发失败）；CI shard job 已内嵌同等调优。
- `#[sqlx::test]` 迁移列表**编译期固化**（`docs/reference/parallel-development-discipline.md`）：新增 .sql 不触发重编译 → 迁移变更必须走全量验证。
- e2e_flow（pm-api）需真远端 SSH（内网 GitLab 192.168.2.16 / GitHub），无 key 时自跳过计 pass；CI 内实际执行的是自包含流程测试（flow_00/06/14/15 等无远端部分）。
- 进程级状态：~18 处 `set_var` + `runner_package.rs` 的 `ENV_LOCK` 互斥；nextest 每测试独立进程下安全，`cargo test` 串行下安全，分片 `--test-threads 2` 内同二进制串行 → 维持 nextest 是前提。
- q10 = Q-10/GAP-32 分类时点一致性契约，18 个真 PG 测试（pm-application）；性能基线文档明确 CI **不得**用 fast profile 或跳过 q10/e2e。

## 8. 必须保留完整回归的变更类别

| 类别 | 理由 |
|---|---|
| 数据库迁移 `migrations/**` | 全库 schema 基线；sqlx 迁移列表编译期固化；62 个迁移单链 |
| 权限/认证/审计/IAM 源码 | 跨 crate 安全契约（pm-api 73 套件、l2_security、audit_stream、mcp_permission 等） |
| 公共接口（kb-pc-contracts、SDK crate） | 闭包 ≥6 crate，全部依赖方契约测试 |
| Cargo.lock / workspace Cargo.toml / .cargo / 工具链 | 依赖图与构建语义全局生效 |
| CI workflow 自身 / scripts/ci | 门禁语义变更必须全量自证 |
| Windows 平台检查 | 平台约束（保留，PA-08 windows job 不动） |
| 发布前 | 全量 + 迁移 dry-run + 真远端 e2e（tier 3，待 Owner 立项） |

## 9. 审计中发现的 CI 现实问题（非本任务引入，需 Owner 决策/修复）

1. **frontend-ci 已死亡**：近 50 次运行 **0 次成功**（11 cancelled + 长期 QUEUED）。PR #55 的 `frontend` check 至今 QUEUED。根因指向 `[self-hosted, internal-registry]` runner 离线。前端验证当前实际由本地人工执行（PR55 本地验证报告 1440/1440）。
2. 分支保护/required checks 状态不可读（API 403）——分级后 check 名归属从 `PA-08 Registry Portability` 变为 `CI Tiered`，若存在 required checks 需 Owner 同步。
3. doctests job 性价比极低（1 个 doctest / 一个 postgres job / 2 分钟）——保留（不删测试），归入 tier 2。
4. PA-07 无 concurrency 组，连续 push 产生重复计费。

## 10. 已验证事实 / 推断 / 未验证项

- 已验证：以上命令、耗时、测试计数、依赖边、路径规则均来自源文件与 API/日志直接证据。
- 推断：frontend runner 离线的根因（依据：job 长期 queued 且无 conclusion；runner API 需 admin 权限未核实）。
- 未验证：分支保护 required checks（不可读）；发布流程现状（仓库无 release workflow，推定发布为人工流程）；tier 1 作业在 hosted runner 的真实耗时（首跑冷缓存待 PR #58 之后的真实 PR 验证）。
