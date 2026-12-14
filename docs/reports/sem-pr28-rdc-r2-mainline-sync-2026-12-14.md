# SEM-RDC-R2-INTEGRATION-01 交付报告 — sem PR #28 主线同步

- **状态:** Delivered(证据记录;合并与验收未主张,待 Owner/独立复审)
- **日期:** 2026-12-14
- **执行会话:** dev-ai-om 治理会话(Owner 指令 "commit & push" 后落盘归档)
- **目标仓库:** `Idevance/sem`;目标 PR #28;分支 `fix/rdc-r1-hardening`
- **本报告落点:** dev-ai-om `docs/reports/`(无登记 DEV-TASK 契约,按 PR#34 评估报告先例归档;如 Owner 要求移入 `result/SEM-RDC-R2-INTEGRATION-01/` 可后续迁移)
- **原始执行日志:** 本地验证日志 `review-tmp/sem-pr28-sync/`(非版本化,可复现)

## 1. HEAD 对照

| 项 | SHA |
|---|---|
| 原 HEAD(任务给定) | `1e29520cfddf7f35e003f65fbcd84de1bacd62c1` |
| **新 HEAD(已推送)** | **`2ce63eb4abcb6802bfe09078651dd6d38b768134`** |
| main SHA | `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`(= 新 HEAD 父提交,`merge-base --is-ancestor` 已验证) |
| 备份引用 | `refs/backup/pr28-pre-sync-1e29520` = `1e29520c`(sem 仓库本地) |

PR #28 终态:OPEN / **Draft(保持)** / base=main / MERGEABLE / mergeState CLEAN。

## 2. rebase 冲突及解决记录

17 个提交逐条重放,唯一内容冲突 1 处:

- **文件:** `crates/sem-infrastructure/tests/execution_api.rs`(提交 12/17,dc3d94b R2 hardening)
- **冲突本质:** import 块——main 侧 = 改名后 `idevance_sem_protocol`(10 项导入);PR 侧 = 旧名 `cognivance_sem_protocol`(14 项,多 `BoundReleaseRequest`/`ExpectedBindingBound`/`StopPolicy`/`StopPolicyMode`/`base64`)
- **解决(逐项审查,非整侧接受):** 核实文件主体实际使用全部多出符号(L531/638/641-643/716/723,R2 新增测试所需)→ 取 PR 侧完整列表 + main 侧 crate 名。main 的 10 项列表是 PR 侧列表的子集,零符号丢失。

**冲突后追加集成提交 `2ce63eb`**(唯一非重放提交):auto-merge 只对 PR 未触碰的行采纳了 main 的 `cognivance→idevance` SDK 改名(b906886);PR 新增行残留旧名 3 文件 18 处(`src/identity/data_api.rs` ×3、`tests/runner_data_channel_live_socket.rs` ×13、`tests/execution_api.rs` ×2),不改则无法编译。纯标识符改名(与 main b906886 同规则)+ rustfmt import 规范化,零语义变化。无不可解决冲突,未触发停止条件。

## 3. 变更文件清单

**本轮集成相对原分支(`1e29520c`→`2ce63eb`)**:43 文件,全部归因闭合——main 侧 3 提交(SDK 改名 R100/R09x、Cargo.toml/lock、protocol 0.1.0 发布准备、边界文档、publish workflow)+ 上述 3 个改名适配文件。除改名外零意外差异:5 个双侧触碰源文件(`execution_api.rs`、`runner_api.rs`、`crypto.rs`、`state.rs`、`runner_identity.rs`)与备份相比**非改名差异为 0**。

**PR #28 对 main 净足迹**:41 文件,+8028/−21(tests ×8、docs/reviews ×5、identity ×5、迁移 0006/0007/0008、sem-protocol ×3、crypto 向量夹具、OpenAPI/JSON Schema 等)。

**保留性正向核验**:迁移 0006/0007/0008、`runner_data.rs`、OpenAPI 三草案、`runner-data-session-crypto-v1.json` 夹具与备份逐字节一致;R2 全修复面(claim 谓词+claim 内会话重验、execution binding 填充、release fence、单事务签发、Resource Field 校验+keep-last、0008 CHECKs、revoke-session CLI `cli.rs:383`)与 R3 修复(重放提交 `ff103d9` 逐文件统计与原 `1e29520` 全同:191+/40-、318+、337+)全部在位。

## 4. 完整 CI 结果

**本地**(语义等价于 CI 三 job,日志在 `review-tmp/sem-pr28-sync/`):

| 项 | 结果 |
|---|---|
| `cargo fmt --all -- --check` | PASS |
| `cargo clippy --workspace --all-targets -- -D warnings` | PASS 零告警 |
| `cargo test --workspace`(PG `sem-test-postgres:16434/sem_ci`,fail-fast 同 CI) | **188 passed / 0 failed** |
| ├─ RDC PG 集成 `runner_data_channel.rs` | 21 passed |
| ├─ RDC 双真实 Socket `runner_data_channel_live_socket.rs` | 1 passed |
| ├─ `execution_api.rs`(submit 幂等/ETag/304/release fencing) | 8 passed |
| └─ runner_identity×5 / runtime_role / audit / 向量 / CLI | 46+16+5+6+11+11 passed |
| 协议契约校验(redocly×2 + contracts/crypto/payload/docs/runner-authority/ops-schema/JCS) | **9/9 PASS** |
| SDK workspace(fmt/clippy/`test -p idevance-sem-protocol --locked` 9 例/`test --workspace` 34 例) | 全 PASS |

**GitHub CI @ `2ce63eb`(三路全绿)**:
- CI(pull_request)run 49209424773 — rust pass 2m21s
- CI(push)run 49209419406 — rust pass 2m12s
- SEM Protocol Contract Validation run 49209424707 — pass 26s

过程说明:首轮 workspace 测试 8 例失败,根因是容器无 `sem_ci` 库(CI 由 service `POSTGRES_DB=sem_ci` 预建)——`CREATE DATABASE sem_ci TEMPLATE template0` 后复跑即全绿,与代码无关。

## 5. 与历史验收报告的 SHA 对照

| 历史报告记录 | 旧 SHA | 新链对应 |
|---|---|---|
| R1 安全审查基线(`SEM_SECURITY_REVIEW.md`,`feat/runner-data-channel-v1`) | `22a363a` | → `ec95d9a`(消息相同) |
| R2 联合复审 SEM 修复 HEAD(`SMARK-MCP-PHASE2-CROSS-REPO-R2.md`,CI SUCCESS 记录) | `dc3d94b` | → `8de735e`(含上述冲突解决) |
| Phase F 最终验收文档所在提交 | `4612bd4` | → `1aa178d` |
| R3 审查通过时 PR head | `1e29520` | → `ff103d9` |

17 个提交旧→新 SHA 逐一映射、提交消息 100% 相同;+1 集成提交 `2ce63eb` 为本轮新增(改名适配)。**声明:上述本地/GitHub CI 结果属于新 HEAD `2ce63eb` 本身,未冒充历史报告。**

## 6. 尚未完成的 R3 安全审查项目

- **R3 复审结论未随 rebase 转移**:2026-12-08 独立复审 PASS 钉在旧 head `1e29520`(base `b1ee501`)。新 head 内容已证等价(17 提交逐条重放 + 纯改名适配),但等价性认可或复审确认须由 Owner/独立复审方作出,本执行不自我宣布。
- Phase F 验收 §5 七项如实清单未变(见 `docs/reviews/SMARK-MCP-PHASE2-FINAL-ACCEPTANCE.md`,sem 仓库):
  1. Runner 数据通道客户端 + daemon 接线(SMARK-RUNNER-SEM-INTEGRATION-AND-COMPLETION-01,owner 已暂停);
  2. §14.2/§14.3 owner 未决项(45s/120s/120s 默认值、revoke-session CLI 旗标形);
  3. §14.4 reconciliation 契约(V1 明确非目标,未实现);
  4. §14.5 契约校验器向数据通道错误码扩展(SEM 债务);
  5. redeem 响应无 SEM 签名断言(LNX-R2-07 协议改进请求,须 owner 批准);
  6. Linux 真机旧钥拒绝直接演示(由 Windows 真实证据 + Linux 单测锚定);
  7. R3 独立复审入口清单在各 SECURITY_REVIEW 文档 §6/§7。

## 安全约束遵守声明

未合并 PR;未动 #23/#24;未修改任何 R3 审查结论文档;未以历史报告冒充新 HEAD 验收;无猜测性删除(冲突逐项语义审查、改名逐处核实)。
