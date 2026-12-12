# ai-pm 分级 CI 测试体系（L0 Quick / L1 Impact / L2 Full / L3 Release）

- 状态：**PR #58 已通过技术独立验收（ACCEPT WITH CONDITIONS），Owner 已接受 self-hosted runner 偶发 GitHub 网络失败为非阻塞环境风险；PR 已转为 Ready for review，尚未合并（2026-12-12）。Owner 已确认 master 未启用 Branch protection rule，因此当前无 required checks 需要迁移。**
- 设计与实施：执行会话 2026-12-11
- 审计基线：Idevance/ai-pm `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- 依据：[ai-pm CI 现状审计（第一阶段）](../reports/ai-pm-ci-tiered-testing-audit.md)；DEV-TASK 派发文本（分级测试与变更影响分析）
- 最终原则：**减少重复测试，不减少测试保障；缩短开发反馈时间，不牺牲系统可靠性**

## 1. 目标结构

| 层级 | 名称 | 触发 | 内容 | 载体 |
|---|---|---|---|---|
| L0 | Quick CI | 每次 PR | triage 变更影响分析 + docs-only 检测（<1 分钟） | ci.yml `triage` job |
| L1 | Impact CI | PR 且 tier=1 | 受影响 crate 闭包的 fmt/check/clippy + **闭包全量测试** + Windows 闭包编译；前端按独立 workflow 的路径过滤执行 | ci.yml `rust-quick` / `rust-tests-affected` / `windows-affected`；`frontend-ci.yml` |
| L2 | Full CI | PR 且 tier=2；命中 PA-08 push(master) paths 的提交；手动 dispatch | 原 PA-08 全套：workspace check/clippy、archive + 4 shard 全量测试、全量 doctests、Windows、promtool、迁移唯一性 | PA-08（作业原样，经 workflow_call 调用） |
| L3 | Release CI | 发布前（Owner 触发） | 全量 + 迁移 dry-run + 真远端 e2e_flow + 外部契约兼容 | **未实施**（见 §7） |

任务定义的 L0"快速单元测试"在 Rust 侧不可行（pm-ai 等连 lib 单测都依赖 PostgreSQL，见审计 §7），故 Rust 的"快速"层 = 闭包全量测试（L1）；L0 实现为纯 triage 分流。前端单测全 mock 无后端依赖，前端保持全量单测（234 文件），不做子集筛选。

## 2. 变更影响识别规则（scripts/ci/impact_analysis.py）

单一决策点：ci.yml `triage` job 对 PR base..head（自动 merge-base）执行分析，输出 tier + 受影响闭包 + 路由标志，并写入 job summary（判定依据全透明）。

| 规则（按序） | 结果 |
|---|---|
| `Cargo.toml`/`Cargo.lock`/`rust-toolchain*`/`docker-compose*`/根 `Dockerfile` | tier 2 |
| `.github/**`、`.cargo/**`、`migrations/**`、`services/`、`skills/`、`test-case/`、`tools/`、`infrastructure/` | tier 2（workflow 自身变更必须全量自证；迁移因 sqlx 迁移列表编译期固化） |
| `scripts/ci/**`（CI 工具自身） | tier 2 |
| `crates/**`、`apps/**` | crate 归属 + 反向依赖闭包（含 dev-deps 契约边）→ tier 1 |
| 闭包 ≥6 crate | 升 tier 2（分片全量比单 job 闭包测试更快更全，如 pm-domain → 8 crate、kb-pc-contracts → 7 crate） |
| 权限/审计/认证敏感源文件（audit/auth/permission/security/iam/credential） | 升 tier 2 |
| `policies/ai-pm-ai-lead-v2.yaml` | tier 1 无闭包（唯一白名单；由 PA-07 自身 pull_request paths 定向触发） |
| 其他 `policies/**`（含新增/删除） | tier 2（不在 PA-07 白名单内，避免空闭包且无实际验证） |
| `ai-frontend/**`、前端 gate 脚本（check-prism/i18n/viz） | 独立 `frontend-ci.yml` 按 PR/push 路径过滤执行完整前端门禁，不依赖 Rust tier 判定 |
| `scripts/`（本地测试工具）、`docs/` | 无 CI 范围影响（tier 0 贡献） |
| 根级 docs/资产（README.md、plan.md 等） | tier 0 |
| **无法识别的路径 / crate 增删 / 分析失败** | **tier 2（fail-safe 只放宽不收窄）** |

前端与后端测试零单测耦合（审计 §6），故前端不由后端变更自动触发——与现状一致，无覆盖变化。

## 3. L1 作业定义（与既有门禁的关系）

- `rust-quick`：`rustfmt_changed.py`（按 edition 分组，语义同 PA-08 内联实现）→ `cargo check -p 闭包 --locked` → `cargo clippy -p 闭包 --all-targets --locked`。
- `rust-tests-affected`：`cargo nextest archive -p 闭包 --locked`（`CARGO_PROFILE_TEST_DEBUG=0`，与 PA-08 archive 同参）→ postgres:16 service + 与 PA-08 shard 完全相同的 ALTER SYSTEM 调优 → `cargo nextest run --test-threads 2 --no-fail-fast` → 闭包 doctests。**不使用 fast profile、无过滤器、无测试跳过**——闭包内每个 crate 的全部单元/集成测试原样执行（含 q10、契约、迁移、l2_security 等）。
- `windows-affected`：`cargo check -p 闭包 --locked`；闭包含 pm-infrastructure 时执行 Windows mirror-lock 单测。全量 Windows 门禁仍在 tier 2/master push。
- `frontend`：与 frontend-ci.yml 逐步一致（install/prism/i18n/typecheck/unit/lint/build，同一 `[self-hosted, internal-registry]`，fork PR 防护保留）。

## 4. 完整覆盖保障（防漏测论证）

1. **单一套件定义**：tier 2 直接 `uses:` PA-08（workflow_call），作业命令零复制零漂移。PA-08 的 push(master) 按 paths 过滤：与 Tier 2 可枚举高风险路径集合逐项一致；命中这些路径的合并提交会再次执行完整 PA-08，docs-only 等不在验证范围内的变更不触发。workflow_dispatch 保留。
2. **闭包完整性**：反向依赖闭包包含普通与 dev-dep 边，依赖方的集成/契约测试二进制全部进入执行集（S1 实测：改 pm-mcp → pm-api 测试执行）。
3. **fail-safe**：未知路径、crate 增删、分析异常一律 tier 2；triage job 失败则整个 CI 失败（不会静默放行）。
4. **高风险扩展**：迁移/权限/审计/公共接口/workflow/依赖图变更强制 tier 2（任务特殊规则 1–7 全覆盖）。
5. **验证矩阵**：`scripts/ci/impact_verification.py` 22 案例（含 rename/move、删除/移出 workspace、PA-07 白名单及未覆盖 policy、陈旧锁失败）本地实测 **22/22 PASS**；另对真实 workflow 路由与 3,792 个跟踪文件执行静态覆盖扫描，路由/覆盖问题为 0。脚本自身变更触发 tier 2 全量自证。
6. 不删任何测试、不忽略 q10/e2e、不降断言、fast profile 仍仅限本地内环、无 continue-on-error、无伪造成功状态（job 跳过仅发生在"完整套件正在运行"或"docs-only 无需验证"两种情形，triage summary 逐条说明）。

## 5. 性能对比（实测）

优化前（基线，run 48588938695，warm cache）：

| 指标 | 值 |
|---|---|
| 任意 Rust PR 墙钟 | 8m16s（PA-08）+ PA-07 ≈2m（并行） |
| 每PR计费分钟（估算） | ≈34 分钟 |
| 执行测试数 | 2,095 / 236 binaries（恒定，与变更无关） |
| 历史基线 | 22m17s（archive+shard 改造前，`pa08-ci-performance-baseline.md`） |

优化后（PR #58 为 tier-2 自证 PR，走完整 PA-08；run 48725661195 @ `47f4e592`，2026-12-11）：

| 场景 | 实测（run 48725661195） |
|---|---|
| triage（L0） | job 23s（含 checkout fetch-depth:0 + cargo metadata ×2）；路由 tier=2 正确 |
| tier 2 PR 墙钟 | **10m30s**（创建→最后 shard 完成；完整套件 9m49s：doctests 1m29s / windows 2m18s / check+clippy 2m24s / archive 3m32s / shards 4m08s–6m12s） |
| tier 1 作业 | 本 PR 正确 skipping（tier=2）；**真实耗时尚未实测**——需一个真实低风险 PR（预期 triage <1m + 闭包 check/clippy ≈3–5m + 闭包测试 ≈3–6m + Windows ≈2–4m 并行；首跑含新 rust-cache 预热偏慢） |
| docs-only PR | 预期 <1m（仅 triage）；尚未实测 |

与基线对比解读：tier-2 PR 墙钟 10m30s vs 基线 8m16s——增量来自 triage 串行开销（约 40–60s）与 shard 波动（本次 shard1 6m12s vs 基线 4m16–4m49s，hosted runner 负载波动）；tier 2 高风险路径**本就不省时间（不省保障）**。收益预期在 tier-1 常规 PR：计费分钟约 -60%（≈34→≈12–16），且闭包构建不受全 workspace 冷缓存最劣化影响。首次反馈时间需以真实 tier-1 PR 实测回填（设计档后续修订）。

## 6. 已实施 / 未实施

已实施（PR #58，Ready for review；当前复核 head `42ffefd012fc67a7fa54baff14f73765bacba59a`）：
- ci.yml（triage + tier1 affected-closure 作业 + tier2 workflow_call）；PA-08 master push paths 与 Tier 2 可枚举路径对齐；frontend-ci 独立按路径触发；impact_analysis.py（`--no-renames`、PA-07 动态白名单、Cargo metadata `--locked`）；rustfmt_changed.py；impact_verification.py（22/22 + 路由/覆盖扫描）；sccache hosted-runner 修正（`CARGO_BUILD_RUSTC_WRAPPER: ""`）；前端 lint/format 修复及内部 npm registry 地址更新。
- CI 自证：run `48770395258`（CI Tiered）与 `48770395254`（Frontend CI）均 **SUCCESS**，对应 head `42ffefd0`；triage 判 tier=2，PA-08 完整套件成功，Tier 1 affected-closure 作业按预期跳过，Frontend CI 成功。

未实施（按优先级）：
1. **L3 Release CI**：完整系统回归 workflow（含迁移 dry-run、真远端 e2e_flow、外部契约兼容检查）——需 Owner 定义发布流程接线与内网 runner/SSH key 供给。
2. **required checks**：Owner 于 2026-12-12 确认 `master` 未启用 Branch protection rule，因此当前没有 required checks 需要从旧 PA-08 / Frontend CI 名称迁移。GitHub API 对经典 Branch Protection 的读取仍返回 403；此处记录为 Owner 确认，而非 API 独立读取证据。若未来启用保护规则，需按届时实际 check 名配置。
3. **frontend self-hosted runner 网络稳定性**：Frontend CI 必须使用 `[self-hosted, internal-registry]` runner，不能迁移到 GitHub-hosted runner。PR #58 验证中首次 checkout 曾因 runner 到 GitHub 的网络连接失败，rerun 后成功；Owner 已接受该偶发环境风险为非阻塞，后续单独跟踪 runner 网络稳定性。
4. tier 1 真实耗时采样（首个低风险 PR 落地后回填 §5）。
5. 前端 `vitest related` 受影响子集筛选（需 runner 恢复后测基线；当前保持全量）。
6. PA-07 并发组补齐与 fmt 双实现（PA-08 内联 vs scripts/ci/rustfmt_changed.py）统一——待 Owner 批准后小步清理。

## 7. 已知风险

- **check 名变更**：PR 上完整套件显示为 `CI Tiered / Full CI (tier 2) / …`。Owner 已确认 master 当前未启用 Branch protection rule，因此不存在旧 required check 名导致合并后永久 pending 的现存风险；若未来启用保护规则，需配置当前实际 check 名。
- **闭包正确性依赖 cargo metadata**：rename/optional 依赖经 `dependencies[].name` 归一，已含 dev 边；若未来出现 build-dep-only 的隐式耦合（proc-macro 等），cargo metadata 仍可见（build-dep 同样在 dependencies 列表），风险低但存在；验证矩阵 S1/S6/S10 锁定典型形状。
- **nextest archive `-p` 子集**：与 `--workspace` 同一 archive 机制，风险主要在首次真实运行（PR #58 已验证 workspace 路径；`-p` 子集路径待首个 tier-1 PR 实测）。
- **triage 与 PA-08 判定不一致的残留面**：PA-08 PR 直接触发已移除，PR 全量只由 triage 驱动；triage 脚本缺陷=分级缺陷，故脚本自身变更强制 tier 2（规则表第 3 行）。
- **master push 的 fail-safe 残余**：新增的未知顶层路径无法由 GitHub `paths` 过滤器用 catch-all/否定规则可靠覆盖。当前已登记 8 个已知残余前缀；兜底为 PR 侧 fail-safe Tier 2、`workflow_dispatch` 手动全量及发布前 Release 回归。新增未知前缀会使验证脚本失败，要求显式决策；不宣称 master push 对任意未知路径全覆盖。
- **frontend runner 网络**：独立 `frontend-ci.yml` 的 frontend job 固定运行在 `[self-hosted, internal-registry]` runner。已观察到偶发 GitHub checkout 网络失败并可通过 rerun 恢复；这是已接受的环境稳定性风险，不是 Rust 分级 CI 的代码缺陷，也不构成 PR #58 阻塞项。

## 8. 后续改进建议

1. PR #58 已完成 Owner 验收并转为 Ready for review；合并仍需 Owner 单独授权。观察 2–4 个真实 PR 的 tier-1 实测耗时后回填本档。
2. L3 Release workflow 立项（建议 `workflow_dispatch` + tag 触发，产物 = 全量绿 + 迁移 dry-run 报告 + e2e_flow 真远端证据）。
3. 修复或替换 frontend self-hosted runner（hosted 无法访问内部 Verdaccio，替换需镜像代理方案，需 Owner 决策）。
4. 长期：doctests 并入 archive job（省一个 postgres job）；PA-07 并发组；闭包-分片混合（tier1 宽闭包用 2 shard）——均待基线数据支持后再动。
