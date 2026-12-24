# result/DEV-TASK-136 — PC V1 服务实现（Idevance/congition）

- Task: [DEV-TASK-136](../../docs/开发/任务/DEV-TASK-136-PC-V1-服务实现-congition.md)
- 状态：**实现已交付，待独立评审 + Owner 验收**（未标记 Completed）
- 交付日期：2026-12-24
- 执行者：DEV-TASK-136 实现代理（单会话）

## 1. 源 SHA 与基线

| 项 | 值 |
|---|---|
| 实现仓基线 | congition main `42772cc`（cognition-fs + pc-catalog，无服务本体） |
| 功能分支 | `feat/pc-service-task-136`：`737ff8c`（主体）+ `a70b00f`（C-15 修正） |
| 合并提交 | main **`2d95448`**（手动 squash；`gh` 令牌无权建 PR，走任务约定的 squash + SSH push 先例） |
| 后续小修 | main `f4c0027`（仅 `Cargo.toml` 注释：修正失效的文档指向并披露传递依赖） |
| 合并后 main 与分支 | 内容零差异（`git diff feat/pc-service-task-136 2d95448` 为空） |
| 协议基线 | IVP-AI-PM-PC-CUT-001 Approved 0.1.1，blob `d3c1ea4161c2`（未改动） |
| 设计基线 | PC V1 设计候选 blob `fbc9efd16425`（未改动） |
| platform 锚仓库 | `D:\idevance\pc-platform` 只读，未写入 |
| 规模 | 31 文件，+9341 / −1；新增 crate `crates/pc-service` |

## 2. 验证证据

| 平台 | 范围 | 结果 | 门禁 |
|---|---|---|---|
| Windows（rustc 1.100.1） | `cargo test --workspace` | **380 passed / 0 failed** | `cargo fmt --all --check` 通过；`cargo clippy --workspace --all-targets -- -D warnings` 零告警 |
| Windows（rustc 1.99.1） | `cargo check -p pc-service` | 通过 | — |
| Linux 容器 `10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4`，uid 1000 | `cargo test -p pc-service` | **92 passed / 0 failed** | clippy `-D warnings` 零告警 |
| GitHub Actions（ubuntu，工具链 **1.94.0** = MSRV） | `cargo test --workspace` + fmt + clippy | **success**（1m50s） | [run 51534420824](https://github.com/Idevance/congition/actions/runs/51534420824)（对应 `2d95448`） |

pc-service 包内 92 条构成：单元 58 + CUT 契约 `cut_contract` 24 + JCS golden 3 + 真实 git 边界 `worker_git` 7。

未能执行的门禁：`cargo deny`——congition 仓库没有 `deny.toml`，当前不存在可运行的依赖策略。

## 3. C-1…C-25 覆盖表

| C | 测试（`crates/pc-service/tests/`） | 结果 |
|---|---|---|
| C-1 预留→提交→ACK | `cut_contract::c1_reserve_submit_normal_path` | ✅ |
| C-2 预留幂等重放 | `c2_reservation_key_replay` | ✅ |
| C-3 预留过期 | `c3_expired_reservation_then_new_key` | ✅ |
| C-4 摘要不一致 | `c4_payload_digest_mismatch` | ✅ |
| C-5 / C-6 / C-7 提交幂等 / 冲突 / ACK 丢失恢复 | `c5_c6_c7_submit_idempotency` | ✅ |
| C-8 终态后重交 | `c8_terminal_replay` | ✅ |
| C-9 / C-10 回调正路径 / 重发 | `c9_c10_callback_accepted_and_idempotent_redelivery` | ✅ |
| C-11 / C-12 回调冲突 / 未知 UUID → 停止重发 | `c11_c12_diagnostic_rejections_stop_redelivery` | ✅ |
| C-13 回调重启恢复 | `c13_restart_recovery_replays_pending_delivery` | ✅ |
| C-14 长期 pending 不自动终态 | `c14_long_pending_never_auto_fails` | ✅ |
| C-15 Git 临时故障不终态 | `c15_transient_failure_stays_submitted` + `c15b_transient_git_failure_stays_submitted_then_accepts`（真实 git） | ✅ |
| C-16 / C-17 Task 幂等 / 冲突 | `c16_c17_task_request_idempotency_and_conflict` | ✅ |
| C-18 / C-19 鉴权 / 授权负路径 | `c18_c19_auth_negative_paths` | ✅ |
| C-20 限额 | `c20_rate_limits` | ✅ |
| C-21 信封未知字段 | `c21_unknown_envelope_field` | ✅ |
| C-22 JCS golden vectors | `jcs_golden.rs`（3 条；Node v22 参考实现生成，11 正例 + 5 负例，含 1 MiB 边界） | ✅ |
| C-23 版本不匹配 | `c23_version_unsupported` | ✅ |
| C-24 负载上限 | `c24_payload_too_large` + `c24_wire_body_cap_1_25mib` | ✅ |
| C-25 提交租户不一致 | `c25_submit_tenant_mismatch` | ✅ |

契约清单之外的补充测试：`wire_server_routes_and_correlation`、`callback_changed_paths_truncation`、`backoff_schedule_bounds`、`field_form_validation`；`worker_git` 7 条覆盖真实 git 的提交幂等探测、暂存区越权路径拒绝、首次推送与 accept 全路径。

## 4. 偏差与待裁项（未静默偏离；DV-1/DV-2 已在 `lib.rs` 模块文档披露，其余以本归档为准）

| # | 项 | 现状 | 需要谁决定 |
|---|---|---|---|
| DV-1 | **AMP-1 未冻结**（CUT payload 内容模型） | 域内处理放在 `CutDomainHandler` 接缝后面；默认实现 `PendingDomainHandler` 让请求保持 `submitted`，不产生 accepted/discarded | Owner：AMP-1 落地后接入真实域处理 |
| DV-2 | **P-9 运行存储** | 实现为文件型 JSON 存储（原子写；定位为可重建的非权威数据），未引入数据库 | Owner 追认或改判 |
| DV-3 | **错误码数量** | 实现与契约 §7 一致，共 **16 码**；任务文本写「14 码」 | 控制会话：修正任务文本口径 |
| DV-4 | **依赖口径** | 无新增直接依赖，tokio 版本不变；但启用其 `net` feature 使 `Cargo.lock` 新增 3 个传递 crate（`mio`、`socket2`、`wasi`） | Owner：若要求传递图零增长，需改用阻塞 `std::net` 重写传输层（另立小任务） |
| DV-5 | **AI-PM 对端侧** | 以 HTTP 测试替身验证（回调 200/409/404、Task 请求指纹幂等），按停止条件交付可测单侧；AI-PM 侧真实消费端未联调 | 随 ai-pm 线任务 |
| DV-6 | **JWT 验签** | 手写 HS256 验签 + `TokenVerifier` 接缝（RFC 4231 向量验证通过）；未接平台公共 JWT 库 | 随 TB-002 平台侧接入 |
| DV-7 | **对象文件名大小写** | 对象 id 为 ULID（大写），落盘文件名统一转小写以符合锚仓库「小写磁盘纪律」；现有 platform 锚仓库无 ULID 命名对象可对照 | 评审确认该约定，或裁定保留大写 |
| DV-8 | **登记文本不一致** | 任务文件 Related 行把 P-1…P-13 归到 DEV-决策-018，而 §2.1/§4 与实际文件均为 DEV-决策-017；本次回填时已按证据修正 | 控制会话知悉 |
| DV-9 | **协议 §11 观测最低集未实现**（DEV-REVIEW-139 F-8，修复轮登记） | 仅 `/metrics` 存根（`server.rs` 路由文档已声明该边界：各操作计数、提交幂等重放/冲突计数、回调投递尝试/ACK/诊断拒绝计数、未 ACK 回调存续、`submitted` 存续分布均未实现）；指标通道与阈值属部署决策（§14 Q-6） | 随部署/运维任务实现观测面并一并定案 Q-6 |
| DV-10 | **§14.2 关系成员缺端点 revision 引用**（DEV-REVIEW-139 F-4a，修复轮登记） | manifest 成员（`MemberRef`）仅携带 `endpoint_ids`，无设计冻结文本要求的端点 revision 引用；V1 提案/发布面无调用方，线路行为无偏离 | 提案/发布面启用前补全端点 revision 引用（或经 Owner/协议侧确认冻结语义）；`tests/preimage_golden.rs` 向量届时须同变更集再生成 |
| DV-11 | **§14.2 preimage 成员为键控对象而非数组**（DEV-REVIEW-139 F-4b，修复轮登记） | `members_json` 以 object_id 键控对象编码成员，设计文本为「成员数组」——改变 preimage 字节形态；V1 无调用方；preimage 域跨语言 golden vectors 已补（`tests/golden/preimage_vectors.json`，Node v24.16.0 参考生成，`tests/preimage_golden.rs` 固定断言，钉定的是当前键控形态） | 提案/发布面启用前改回数组表示并同步再生成 golden vectors + 更新本登记 |

## 5. 未做事项

- 独立评审（全新代理）与 Owner 验收——任务退出条件，尚未进行。
- 真实远端 `git push` 只在本地裸仓库上验证过，未对 GitHub 远端执行（任务禁止写入 platform 锚仓库内容）。
- `cargo deny` 因仓库无策略文件未运行。

## 6. 独立评审材料索引

| 文件 | 用途 | 创建日期 | 来源 | 验证状态 |
|---|---|---|---|---|
| [DEV-REVIEW-139-实现独立评审-2026-12-24.md](DEV-REVIEW-139-实现独立评审-2026-12-24.md) | 独立实现评审报告（结论 **ACCEPT WITH CHANGES**：MAJOR F-1/F-2 + MINOR F-3…F-8；§4 七项偏差逐项表态；Owner 待裁项 5 项；未达 Owner 验收质量——MAJOR 闭环并定向复核后提请） | 2026-12-24 | 独立评审代理（全新会话，非实现者）；评审目标 congition `2d95448`+`f4c0027`（基线 `42772cc`）；输入 blob 清单见报告 §1 | 评审人本地复跑 Windows `cargo test --workspace` 380/0（rustc 1.100.1）；CI 只读核验 run `51534420824`/`51535518880` success |
| [DEV-REVIEW-139-定向复核-2026-12-24.md](DEV-REVIEW-139-定向复核-2026-12-24.md) | 定向复核报告（原评审者同会话；**总判定：定向复核通过**——F-1…F-8 全部 CLOSED，无未闭合项；390/0 + fmt/clippy 独立复现；CUT 语义零改动；五项裁决留痕 `2f94d8c5` 核验；**达 Owner 验收质量**；移交：`25671d4` 合并 main + 看板回填） | 2026-12-24 | DEV-REVIEW-139 原评审者（同会话定向复核，非独立全量评审）；复核目标 congition `feat/pc-service-task-136-fixes` tip `25671d4`（父 `f4c0027`）+ 归档 blob `a4ef00fc` @ `d2908021` | 复核人本地复跑 Windows `cargo test --workspace` 390/0（rustc 1.100.1）+ fmt/clippy 门禁；逐项代码与测试断言实读核证（见报告 §2/§3） |

## 7. 修订记录（2026-12-24 修复轮，DEV-REVIEW-139 F-1…F-6/F-8 闭环登记）

- **F-3 勘误（§3 C-15 行标注失准）：** §3 表 C-15 行中「`c15b_transient_git_failure_stays_submitted_then_accepts`（真实 git）」标注不准确——c15b 使用 `FlakyGit`（模拟 GitOps）注入 2 次 git 故障，**非真实 git**；「临时故障保持 `submitted`」场景以模拟 GitOps 验证。真实 git 证据由 `crates/pc-service/tests/worker_git.rs` **7 条**承担（提交幂等探测、暂存越权拒绝、空提交拒绝、work-tree diff、首推/幂等重推、全 accept 管线经真实 git）。本记录按修订记录形式更正，不改动 §3 历史原表结构（勘误依据：DEV-REVIEW-139 §3/§7 F-3）。
- **修复轮落地：** congition 分支 `feat/pc-service-task-136-fixes`（自 `f4c0027` 续提交）**`25671d4`**（已推送 origin）。处置对照：F-1 `d15_4.rs` 172.16/12 位运算修复 + 七例边界测试（172.15/16/20/31/32/128/190）；F-2 `parse_object_text` 改 ASCII 大小写归一比较 + 大写 ULID id/小写文件名读回回归测试 + 矛盾测试修正；F-4 偏差登记为本归档 §4 **DV-10/DV-11** + preimage 域跨语言 golden vectors（Node v24.16.0 参考生成、固定向量断言，钉定当前键控形态）；F-5 taskreq 按 CUT §8.4 补退避记账（持久化 `attempts`/`next_attempt_unix_ms`）与 §8.3 阈值告警；F-6 回调分类按协议 §7 修正（429 透传 `Retry-After`；无码体 404/409 归不可重试诊断停止并原样记录）+ 四条分类测试；F-8 观测边界登记为本归档 §4 **DV-9** + `server.rs` 代码文档声明。F-7（任务文本 14→16 码）已由控制会话执行（dev-ai-om `28348f73`），不在修复轮范围。
- **修复轮证据：** Windows（rustc 1.100.1）`cargo test --workspace` = **390 passed / 0 failed**（cognition-fs 248 + pc-catalog 40 + pc-service **102**：单元 66 = 58+8、`cut_contract` 24、`jcs_golden` 3、`preimage_golden` 2（新增套件）、`worker_git` 7）；`cargo fmt --all --check` 通过；`cargo clippy --workspace --all-targets -- -D warnings` 零告警。cognition-fs/pc-catalog 零改动；CUT 0.1.1 线路语义零改动（仅表示层，V1 流水线无调用方）。
- **来源：** 修复轮执行代理（DEV-TASK-136 修复轮会话）；评审依据 blob `dd2de477`（DEV-REVIEW-139）；CUT 契约 blob `d3c1ea41`；golden vectors 生成脚本要点已录于 `tests/preimage_golden.rs` 模块文档。
