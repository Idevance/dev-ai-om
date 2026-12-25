# DEV-REVIEW-154-BP-B — 自开发演练断点 B 修复独立评审（sem 释放清占）

- **判定：PASS（附 1 项登记条件 + 3 项观察，无代码缺陷）**
- 评审日期：2026-12-26（文件名沿用派发单命名 2026-12-25）
- 评审代理：独立评审代理（全新会话，非作者会话；实现仓只读，门禁在独立 worktree 亲跑）
- 评审对象：`Idevance/sem` 分支 `fix/release-delivery-unblock` @ **`1b2aaedb377e11fc9cb5fd76741ffa71c5003c41`**（`1b2aaed`）
  - 父提交 = `origin/main` @ `7f1e5c0d89426f1b503b2c2506ebd2e1c22da69c`（`7f1e5c0`，即 WP-B 整改头，已合并主线）
  - 单提交，7 文件 **+684/−11**（numstat 逐文件加总核对一致）
  - 检出：worktree `D:/projects/smark-sem-wt-rdu`（`git status` clean；HEAD 与父 SHA 亲验）
  - **未 push**；合并为主线控制会话动作，本评审不合并
- 契约/文档权威（实际读取的精确版本）：
  - 本仓 `main` @ `741370f4`（评审前 fetch）；`protocol/IVP-SEM-RUNNER-DATA-001.md`（**Status: Approved** v1.0.0 + 1.1.0 additive 2026-12-23）
  - sem 仓 `docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md` @ `1b2aaed`（§8.2 / §8.5 / §11 / §12 / §13）
  - 既往审计轨迹：`result/DEV-TASK-154/README.md` 三工包评审索引行全文；WP-B 评审 §123（release = 恢复路径：release → 重派新 execution）与本修复构成同环闭合
  - 演练实况输入：派发单（execution `c93b93ca` 每 60s `NO_ELIGIBLE_COMPUTER`，cap 100 次/24h 死信；滞留 delivery `0faf3136`）

---

## 1. 语义正确性（候选 a 逐条核证）

### 1.1 「平台受理 release = 投递终结」与既有终态规则的一致性 —— 成立

- `request_release`（`crates/sem-infrastructure/src/execution_api.rs` @ `1b2aaed`）bound-release 受理路径对 delivered/receipt_accepted 的 UPDATE 从「仅打标」改为**同一条语句** `SET state = 'retracted', release_requested_at = now() WHERE execution_id = $1 AND release_requested_at IS NULL AND state IN ('delivered','receipt_accepted')`。`retracted` 是既有限定状态（`migrations/0006` state CHECK `queued|delivered|receipt_accepted|retracted|failed`，无新状态、无 CHECK 变更）。
- 与 DATA-001 §8.5（C3「一台 Computer 至多一个非终结投递」）一致：打标不终态使滞留行占死 `uq_delivery_active_per_computer`（`WHERE state IN ('queued','delivered','receipt_accepted')`）与 allocator 排除谓词，正是演练缺陷机理；终态化后行自动退出两个集合，**恢复该条款本意而无需改任何 allocator/索引文本**。
- 与 sem 草案 §12 实现注记既有文档一致：「Post-retraction uncertainty is an explicit platform abandonment and does not freeze dispatch (observations are rejected on terminal deliveries…)」——released 行按同一 platform-abandonment 规则退出反亲和冻结集合，非本修复新造语义。
- sem 草案 §8.2 已由本提交同步（1 行替换，明确「platform release = delivery termination + 恰一次交接不变 + `release_requested_at IS NOT NULL` 区分锚」）；§11 错误模型既有 `DELIVERY_ALREADY_TERMINAL`（409「delivery no longer accepts receipts/observations of that class」）天然覆盖释放后拒收，无文案缺口。

### 1.2 候选 ② 谓词拓宽双向核验（最易翻车点，逐行读）—— 双向均闭合

`crates/sem-infrastructure/src/identity/data_api.rs` 两处谓词（handover SELECT 与 re-verify UPDATE）由 `state IN ('delivered','receipt_accepted')` 拓宽为 `state IN ('delivered','receipt_accepted','retracted')`，且 `release_requested_at IS NOT NULL AND release_delivered_at IS NULL` 两条件原样保留（恰一次不变）。

- **正向（漏交接）**：修复后 released 行 = `retracted` + 打标 + 未交接 → SELECT 命中 → execution 行 FOR UPDATE → UPDATE 重验同谓词置 `release_delivered_at` → 交接恰一次。E2E 测试 `bound_release_terminalizes_delivery_and_unblocks_allocation` 以真 poll 两次验证第二次 `releases[]` 为空。交接载荷 `ReleaseOffer{execution_id, binding_epoch, release_id}` 与状态无关，retracted 行与旧行为产出逐字段相同（wire 不变）。
- **反向（误交接 pre-claim retracted）**：全仓枚举 `state='retracted'` 写点仅三处——① `request_release` queued 路径（不打标，WHERE 含 `release_requested_at IS NULL`）；② 同函数 delivered/receipt_accepted 路径（打标与终态同语句，不可分离）；③ `allocator.rs:460` 重派路径（`WHERE delivery_id=$1 AND state='queued'`，不打标）。故 **pre-claim retracted 行永远 `release_requested_at IS NULL`**，不满足交接谓词必含条件。再核重复释放门：handler 顶部 `execution.release_id` 非空即 echo 原 disposition 早退（同一 execution FOR UPDATE 行锁串行），第二次释放不可能给任何行补打标。**不存在使 pre-claim retracted 行获得打标的路径。**
- queued-claim 快照 SELECT 的 `state='queued' AND release_requested_at IS NULL` 与 re-verify UPDATE 同构，不受拓宽影响（拓宽只发生在 handover 块）。

### 1.3 释放后 receipts/observations 拒收边界 —— 成立，晚到真观察按设计 409

- receipts：`state_str != "delivered"` → 409 `DELIVERY_ALREADY_TERMINAL`（`data_api.rs:1401-1406`）；released 行已 retracted → 拒收。
- observations：`delivery_state == "retracted" || "failed"` → 409 `DELIVERY_ALREADY_TERMINAL`（`data_api.rs:1495-1500`）。
- **边界（如实登记）**：进程真已启动、其 `exited` observation 晚于平台 release 到达时，将由受理改为 409。这是候选 a「平台释放即交付终结」的直接后果，与既有 post-retraction 拒收规则同构、错误码为已批准协议既有码；演练实况中 bootstrap 失败进程诚实不产 observation，实际不可达该边界。Runner 消费端对此码的容错为既有契约（草案 §11），非本次新增负担。

## 2. 反亲和零弱化 —— 逐字节成立，占用守卫反向有效

- `crates/sem-infrastructure/src/allocator.rs` **整文件 md5 两版本相等**（`7f1e5c0` 与 `1b2aaed` 均 `89af46edeb0eb8e3ed0f61e55665315e`）：占用排除谓词三处（`allocator.rs:226` 部分唯一索引 ON CONFLICT 守卫、`:282` select_candidate NOT EXISTS、`:354` reconcile has_delivery）与尾随 uncertain 冻结谓词两处（`:285`、`:402`）**逐字节未动**。
- `data_api.rs` 两处 uncertain 谓词（快照 `:1089`、re-verify `:1148`）所在 1080–1160 区间 md5 两版本相等（`f7647ea7253fcc1ed1a703ae489378b7`）；`git diff -U0` 证实 hunk 仅落 1190–1215（handover 块注释+SELECT+UPDATE）。**「三处尾随 uncertain 谓词」全部零改动成立。**
- 占用守卫测试 `occupied_slot_without_release_still_excludes_computer` 反向核验：receipt_accepted 无打标（真占用）→ 断言 E2 `allocate_one` 失败 + outbox `retry_wait`/`NO_ELIGIBLE_COMPUTER` + E2 投递数 = 0。若排除谓词被过度放宽（占用计算机被误判 eligible），三条断言必红——守卫真实有效。同构守卫 `released_delivery_with_unresolved_uncertain_does_not_freeze_allocation` 则锁住 platform-abandonment 侧（released + 未解决 uncertain → 可派发），两测试合起来精确框住放宽边界，无过度放宽面。

## 3. 迁移 0017 —— 幂等 / 覆盖 / 次序 / 回滚 全过

- **幂等性**：单条 UPDATE `SET state='retracted' WHERE release_requested_at IS NOT NULL AND state IN ('delivered','receipt_accepted')`，迁移后行不再命中谓词；**容器内 scratch DB 实证双跑**（首跑迁移 1 行、二跑 `UPDATE 0`，行保持 retracted），scratch DB 已删、容器复原。sqlx 版本台账下重跑整链亦安全。
- **覆盖完整性**：缺陷形态全枚举 = 打标 + 活跃态。修复前打标仅发生在 delivered/receipt_accepted（打标 UPDATE 谓词即此二态），receipt 路径只有 delivered→receipt_accepted 单向、无 failed 转移，故不存在「打标 + queued/failed」形态；谓词二态即全覆盖。
- **次序**：`0001..0017` 文件序应用；0017 纯 DML，不依赖 0016/0015 的对象，先于服务启动由 `sqlx::migrate!`（`schema.rs:147`）应用——现网滞留行 `0faf3136` 首启即解锁，与声明一致。0017 为新文件，无既有迁移 checksum 漂移。
- **回滚安全**：additive 状态迁移（活跃→终态），不删行、不缩列、`release_log`/打标时间全保留。**回滚注意项（观察 O-3）**：若二进制回退到修复前版本而 0017 已应用，未交接（`release_delivered_at IS NULL`）的 released 行将因旧交接谓词不含 retracted 而永不交接——但槽位已释放、无占死风险，仅损失一次 release 通知；低危，登记即可。

## 4. 锁序 / 事务 —— 无新死锁面

`request_release` 事务序未变：execution（入口 `FOR UPDATE`）→ allocation outbox（先取消防复活）→ delivery 两连 UPDATE → release_log INSERT → execution 终更 → commit。修复仅在同一交付行锁足迹上多写一列（state），锁获取集合与修复前完全相同（同谓词同行）。claim/handover 侧维持 R3-01 三步（快照读无锁 → execution 行锁 → delivery 重验 UPDATE），双方便先争 execution 行锁，delivery 锁从不先行——死锁环无法闭合，与 WP-B 评审既证结论一致，无新增面。

## 5. 测试质量 —— 5 新用例逐个读毕 + 单独跑绿 + 既有零弱化

| 新用例 | 形态 | 与演练实况等价性 | 单独跑 |
|---|---|---|---|
| `released_delivery_no_longer_excludes_computer`（execution_allocation） | receipt_accepted → release 受理（终态+打标+outbox cancelled+release_log）→ E2 同机立即 queued | c93b93ca 机理等价（allocator 层） | 1/0 |
| `released_delivery_with_unresolved_uncertain_does_not_freeze_allocation` | 尾随 uncertain + release → E2 可派发 | platform-abandonment 解冻侧界 | 1/0 |
| `occupied_slot_without_release_still_excludes_computer` | 真占用 → NO_ELIGIBLE_COMPUTER + 0 投递 | 排除本意守卫（反向红验证成立） | 1/0 |
| `migration_0017_backfill_unlocks_released_delivery_slot` | 只迁移到 0016 复现滞留形态 → 缺陷如实重现（NO_ELIGIBLE_COMPUTER）→ 单跑 0017 → 解锁 E2 分配 | 现网 0faf3136 等价 + 受控时点迁移 | 1/0 |
| `bound_release_terminalizes_delivery_and_unblocks_allocation`（execution_api） | 真 enroll/会话/心跳/资源 → 真提交 → 真 poll claim → 真 receipt → **真 release 端点** → 真 poll 恰一次交接（二次空）→ allocator 同机恢复 | 全链端到端，演练等价最强 | 1/0 |

- 既有测试修改仅 2 处且均为被动必改：`release_blocks_on_claim_execution_lock_not_delivery` 断言 `delivered`→`retracted`（新串行化结果，严格度不减，恰一次交接断言全保留）；`runner_data_channel.rs` 锁屏障测试语句镜像改为与 `request_release:707-709` **逐字节相同**（diff 亲验 `MIRROR_BYTE_IDENTICAL`）。测试文件全部删除行仅 4 行：1 行 import 合并（`use sqlx::PgPool` 并入 `use sqlx::{Executor, PgPool}`）+ 1 行注释 + 1 行上述断言 + 1 行镜像 SQL。**无任何断言被移除或放松。**

## 6. 边界核验 —— 全过

- 7 文件面吻合：`execution_api.rs`(+13/−4)、`identity/data_api.rs`(+6/−2)、`tests/execution_allocation.rs`(+379/−1)、`tests/execution_api.rs`(+259/−2)、`tests/runner_data_channel.rs`(+1/−1)、`docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md`(+1/−1)、`migrations/0017_...sql`(+25/−0)。
- **wire 契约零变化**：`sem-protocol` crate 零改动；`releases[]` 载荷三字段不变；无新状态值（retracted 既有）；无 schema/CHECK 变更（0017 纯 DML）；release 端点仍 202 + 原 envelope 形状。
- **dev-ai-om 零触碰**：提交仅涉 sem 仓 7 文件。本评审对 dev-ai-om 的写入仅限本报告与 README 索引行（授权范围内）。
- **TB-013 无涉**：cpk_/credential 链路零改动（claim 票签发/凭据密文路径不在 diff 内）。

## 7. 门禁亲跑（Windows，worktree `smark-sem-wt-rdu`，容器 `sem-test-pg-wt154` @ 127.0.0.1:15433）

| 门禁 | 结果 |
|---|---|
| `cargo fmt --all -- --check` | clean（无输出） |
| `cargo clippy --workspace --all-targets -- -D warnings` | PASS（0 警告） |
| `DATABASE_URL=...15433/sem cargo test --workspace` | **291 passed / 0 failed，exit 0**（完整日志逐 suite 汇总） |
| ─ `execution_allocation` | **20/0**（与声明一致） |
| ─ `execution_api` | **22/0**（与声明一致） |
| ─ `runner_data_channel` | **28/0**（与声明一致） |
| ─ 其余 suite | infrastructure 单测 19、ops_surface 18、install_channel 27、identity 六套 51、runtime_role 16、computer_admin 4、live_socket 1、protocol 41（含 vectors 6）、application 12、domain 6、server 26（含 CLI 11） |
| 5 新用例逐名单独跑 | 5 × `1 passed; 0 failed` |
| scripts 校验器 | contracts/docs/ops_schema/payload_fixtures/runner_authority 5 py + jcs_vectors mjs 全绿；crypto_vectors 以普通 python 跑绿（`python -I` 触发本机 user-site `_cffi_backend` 断链，系评审机环境怪癖非仓库缺陷，如实记录） |
| 容器卫生 | `template1` 无残留关系、无遗留测试库——既往披露的 template1 污染「已修复」**实证确认** |
| 0017 幂等容器实证 | 双跑：首跑迁移 1 行、二跑 `UPDATE 0` |

- **门禁数字披露**：声明「全仓 230/0」，实测 **291/0**——方向有利（全绿超集），三点名 suite 计数逐一对上；230 无法按任何自然分组复现（集成 tests 合计 175、+单测 19+41+12+6+26=279 等），判定为实现方计数口径偏差，非测试缺失，登记观察 O-1。
- **Linux 容器门禁未重跑**：按派发单口径如实记录——既往轮已披露容器出网 TLS 问题；本轮 Windows 门禁完整亲跑 + template1/幂等容器实证补充，Linux 口径以实现方日志为准，本评审不背书未亲跑项。

## 8. 登记条件与观察

**条件 C-1（合并登记同批，控制会话动作）：权威登记册 DATA-001 additive 同步。**
本仓权威 `protocol/IVP-SEM-RUNNER-DATA-001.md`（Approved v1.0.0+1.1.0）交付状态机表仍记载旧行为：「`delivered`/`receipt_accepted` | release request | `release_requested_at` set; release offered once on next poll」。修复后该行实际行为 = 「终态 `retracted` + 打标；release 仍恰一次交接；释放后 receipts/observations 409」。wire 不变但该行为对 Runner 可观察（拒收时机），属登记册须收编的语义增量。sem 仓本地草案 §8.2 已同步，但按仓库权威性规则本地副本不构成新决策——须以 additive 修订（如 1.2.0）更新权威登记册行 + 状态机附注，与 PLATFORM-001 0.3.1 先例（`4d3c2c08`/`75ccea6e`）同批办理，先于或随合并登记完成。

**观察项：**
- O-1：门禁总数声明 230 vs 实测 291（口径偏差，全绿超集，§7 已析）。
- O-2：释放后真晚到 observation/receipt 409 为候选 a 设计后果（§1.3）；建议随 C-1 在登记册变更注记中显式写出，供 Runner 消费端对账认知。
- O-3：二进制回退 × 已应用 0017 的组合下，未交接 release 通知不再补投（§3 回滚注意项，低危）。
- O-4：sem 草案 §12 末行既有笔误「dispatch..」双句号（非本提交引入，顺带登记）。

## 9. 结论

候选 a 六项声明逐条核证成立：① 同语句终态+打标 ✓；② 交接谓词拓宽双向闭合、恰一次不变 ✓；③ 释放后拒收走既有 DELIVERY_ALREADY_TERMINAL ✓；④ 反亲和三处谓词逐字节零改动 + 守卫测试双向有效 ✓；⑤ sem 草案 §8.2 同步 ✓（权威登记册同步为 C-1）；⑥ 0017 幂等/全覆盖/次序/回滚 ✓ 且容器实证。锁序无新死锁面；5 新用例全名单独跑绿；既有测试零弱化；wire/dev-ai-om/TB-013 边界全净。门禁亲跑 fmt/clippy 全绿、全仓 **291/0**（点名三 suite 20/22/28 逐一对上）。

**判定 PASS：代码可合并；C-1（权威登记册 DATA-001 additive 同步）须由控制会话在合并登记同批完成。**
