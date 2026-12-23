# DEV-TASK-125 — HCI-01 Goal-chat Domain Context R3 安全修复（PR #83）

- Task ID: `DEV-TASK-125`
- Goal: `DEV-GOAL-001`
- Type: **BACKEND SECURITY REMEDIATION + TEST（ai-pm）**
- Status: **CANCELLED BY OWNER（2026-12-23）**（原授权模型已被 Owner 撤销；PR #84 已关闭且未合并。原第二轮独立复审 PASS 仅说明旧任务实现满足旧要求，不再构成当前产品要求的验收依据。）
- Authorization: Owner 通过 [Idevance/dev-ai-om#48](https://github.com/Idevance/dev-ai-om/issues/48) 派发的有界修复任务（两个 P1 + 直接必要测试与证据；不合并、不 release、不扩展功能）
- Dispatched identifier: 本任务在 Issue #48 中以 `DEV-TASK-124` 派发；**标识符冲突**：登记时核验发现主线 `a1a8fbc8` 已将 `DEV-TASK-124` 用于无关任务 [DEV-TASK-124 — DEV-REVIEW-080 IR-01/IR-02 有界契约修订](./DEV-TASK-124-DEV-REVIEW-080-IR-01-IR-02-有界契约修订.md)。按 Issue #48 §ID collision note 的预授权规则，本修复改登记为下一个未用标识 **DEV-TASK-125**，并在此显式记录冲突与父子关系：本任务是 HCI-01 Goal-chat Domain Context（DEV-TASK-119 / PR #83）R3 评审（[R3 评论](https://github.com/Idevance/ai-pm/pull/83#issuecomment-7977360524)）的 P1-01/P1-02 有界修复，与 DEV-REVIEW-080 IR 修订无关联。
- Implementation repo: `Idevance/ai-pm`
- Parent PR: [ai-pm#83](https://github.com/Idevance/ai-pm/pull/83)（`feat/goal-chat-domain-context` @ `2a9ea04336b320e1384ebc6ac2ea410faf246a04`，base `feat/goal-chat-alpha-s1-foundation`，未改动）
- Remediation PR: [ai-pm#84](https://github.com/Idevance/ai-pm/pull/84)（base = `feat/goal-chat-domain-context`，head = `fix/goal-chat-domain-context-r3-security` @ `7aa72993ac798d7c192071ba1686f50d5dce4267`（含 R1 追加提交），Draft）
- Governance repository: `Idevance/dev-ai-om`
- Last Updated: 2026-12-23

## 1. Objective

修复 PR #83 独立评审（R3，模拟评审基线 `2a9ea04`）确认的两个 P1 安全问题，不扩展产品功能：

1. **P1-01**：Product membership 不得隐式授予 Project 读取权限——`core.product_project_link` 是关系约束而非 ACL；读取关联 Project 的 delivery 对象前必须独立执行调用者的服务端 Project 授权，覆盖 list / detail / refresh comparison / worker 全部路径；授权失败不得泄露对象字段、内容或版本。
2. **P1-02**：阻断不可信历史 `cognition_digest` 污染 LLM 上下文——无可靠 provenance 的 legacy digest 必须 fail-closed 隔离，不得进入 LLM payload；保留 failure-preserves-original 语义；提供以当前授权 scope 重建的恢复路径。

## 2. 上下文基线（认知加载披露）

- [R3 技术要求](https://github.com/Idevance/ai-pm/pull/83#issuecomment-7977360524)与[派发关联](https://github.com/Idevance/ai-pm/pull/83#issuecomment-7977384730)全文；[Issue #48](https://github.com/Idevance/dev-ai-om/issues/48) 全文（含 ID collision note）。
- 实现基线：ai-pm PR #83 head `2a9ea04336b320e1384ebc6ac2ea410faf246a04`（= R3 评审基线，无漂移）；其上游栈 PR [#81](https://github.com/Idevance/ai-pm/pull/81)（`feat/goal-chat-alpha-s1-foundation` @ `37fbe0f`）依赖关系未改动。
- 代码事实：`crates/pm-application/src/goal_chat/{domain_object,refresh,cognition}.rs` @ `2a9ea04`；权威 Project 授权口径 = `pm-application::authz::require_project_member`（`CallerScope` 按 `auth_mode` 分流）。
- `docs/认知/README.md`（PC/ProjC 术语与「Product–Project 关联不得充当 ACL」基线）、`docs/治理/技术-决策-基线-登记册.md`（无本任务冲突强制项）已加载。

## 3. 交付（实施结论摘要）

单提交 `af8145f5`（5 文件，+1137/−46），详细证据见 [ai-pm#84 PR 描述](https://github.com/Idevance/ai-pm/pull/84)：

### P1-01

- `DomainObjectScope::Product` 改为携带 `ProductScopeCaller`（principal + `CallerScope`，由服务端 `auth_mode` 分流），构造缺失即 fail-closed。
- `DeliveryResolver` Product 分支两步 fail-closed：① link 定位对象所属 Project；② `authz::require_project_member` 独立授权。任一失败 = not-found 等价（与不存在不可区分，零字段/零版本）。
- 路径覆盖：list（`list_domain_objects`）、detail（`get_domain_object`）、refresh comparison（`build_compared_objects`）、worker（`run_cognition_refresh` 以刷新单 `created_by` 身份，TrustedHuman 口径与受控发现 `run_authorized_discovery` 一致；`created_by` 缺失 → 终态 failed `refresh_creator_missing`）。
- 反例测试（Product member=true、link=true、Project authorization=false）：`product_membership_without_project_authorization_fails_closed`（list+detail）、`product_scope_refresh_comparison_requires_project_authorization`（worker + 全量 LLM payload 结构化断言）；正向（独立授权对象照常解析）同内置。

### P1-02

- 调查结论：`cognition_digest` 信封无 per-object provenance/scope/授权来源记录，历史越权读取时期（R1 前）写入的内容不可辨识，无法证明安全 → 全部无标记 digest 视为不可信。
- 修复：`build_envelope` 服务端注入 `context_policy = caller_scope_authorized_v1`（LLM 同名声明不复制，不可伪造）；刷新执行时 `is_digest_trusted` 判据——不可信 digest 不得作为 `current_digest` 进入 LLM payload（payload 置 null + `current_digest_status.quarantined` 显式标注，并指示模型仅依据权威读取结果重建）。
- 策略：不静默清数据——原 digest 原样保留；重建 = 刷新成功后以当前授权 scope 数据重写（或下一次 chat_finalize 全量重写）；刷新失败 → 原认知保留不变（验收 11/14 语义不变）；可信 digest 正常比较/保留行为不变。
- 回归测试：`legacy_contaminated_digest_never_reaches_llm_payload`（PROJECT_B_SECRET_TITLE/DETAIL/VERSION_MARKER 三类标记经真实持久化 + refresh 调用链，捕获型 stub 全量 LLM payload 断言零泄露）、`trusted_current_scope_digest_still_reaches_llm_payload`（正向行为不变）、`failed_refresh_preserves_legacy_digest_unchanged`（失败保留）。

### 验证（本地，Windows）

- `cargo test -p pm-application --test goal_chat_cognition_refresh --test goal_chat_domain_context`：24 + 12 全部通过（含全部新增测试；DATABASE_URL=本机 PostgreSQL 16）。
- `cargo test -p pm-application` 全量：除 `team_device_credential_migration::s1_team_with_devices_cannot_be_deleted` 外全部通过——该失败在基线 `2a9ea04` 同样复现（既有环境性失败，device-credential 域 FK 断言，与本任务改动无关联）。
- `cargo fmt --all --check`：仅基线继承的 lib.rs 模块排序既有差异；本任务文件零新增差异。
- `cargo clippy -p pm-application --all-targets`：0 error；本任务文件零新增 warning。

### CI

- 修复 PR base 为 Goal-chat 栈分支（`feat/goal-chat-domain-context`），不在 ci.yml `pull_request` 触发过滤器内 → 以 `workflow_dispatch` 在修复分支 HEAD `af8145f5` 触发：[run 51240837574](https://github.com/Idevance/ai-pm/actions/runs/51240837574)。**结果：conclusion=success（tier 2 全量门禁全绿，2026-12-23）**——triage 判 tier 2，Linux 全量测试 4 分片、Windows mirror lock、public-registry-build、workspace doctests、test-archive 全部通过。
- 父 PR #83 自身对评审基线 `2a9ea04` 的全量 CI：[run 51005849516](https://github.com/Idevance/ai-pm/actions/runs/51005849516)（tier 2 全绿，供参照）。

## 4. 自检与披露

- 未改动父 PR #83 的 base；未改动 PR #81 依赖或合并顺序。
- 未修改范围外文件；未扩展 Cognition Explorer；未创建并行修复分支/PR；未合并任何 PR；未 release/deploy。
- 已披露残余项：
  1. `cognition_digest` 的 REST 读取面（`get_subject_cognition` / workspace 视图）对 GoalChat scope 授权调用者可见 legacy digest 原文——P1-02 范围为 LLM payload（R3 文本明确），REST 面隔离属 Owner 决策项（涉及已发布读取契约语义变更），本任务未擅自扩展；修复 HEAD 后新写入的 digest 均携带信任标记，legacy 内容随重建收敛。
  2. Product-scope digest 内容的跨 principal 汇聚语义（多个 product member 各自授权 scope 的读取结果进入同一共享 Subject digest）——超出本任务范围，建议 Owner 后续决策。
  3. 权威契约文档 V0.1（DRAFT）未定义 Product-scope 解析授权语义；R3 评论即治理指令，中心文档修订待 Owner 门禁。
- CI 通过不构成安全验收；PR #83 处置维持 CHANGES REQUIRED，等待独立复审针对 [ai-pm#84](https://github.com/Idevance/ai-pm/pull/84) HEAD `af8145f509c1a9f108477f83b8868afae3420709` 确认两个 P1 关闭且未引入新安全问题。

## 5. R1 复审阻断项修复（DEV-TASK-125-R1，2026-12-23）

PR #84 复审（R1）确认阻断问题：`resolve_requirement()` / `resolve_work_package()` 的 Product scope 处理为三条独立隐式事务语句（locate→authorize→read，各自快照），对象归属在语句间变化时授权检查与最终读取不一致（TOCTOU / check-use 竞态），最终读取可能跨越授权边界。修复已按有界任务要求在 PR #84 原分支追加单提交 `7aa72993`（3 文件，+636/−124），未改 base、未新建 PR、未扩大 P1-02 范围：

- **R1 修复**：`DeliveryResolver::resolve_product_scoped`（`crates/pm-application/src/goal_chat/domain_object.rs`，两 resolver 共用）——单事务 ① 对象行 `FOR SHARE` 锁定归属（锁持有至事务结束，锁窗口内 `project_id` 不可变）；② 同事务以 `authz::require_project_member_on`（`authz.rs` 新增 executor 泛型委托变体，与 `require_project_member` 同一谓词实现）对已锁定 Project 独立授权；③ 最终读取单语句绑定 tenant + object + 已授权 Project 并原子复断 link。改属先提交 → 定位按最新行版本求值、授权针对新归属 Project（未授权 fail-closed）；不存在/未授权/link 失效统一 not-found 等价，无 fallback。并发语义证明见该函数文档。
- **R2 测试**：5 个新增（`crates/pm-application/tests/goal_chat_domain_context.rs`）——4 个 pg_stat_activity 屏障确定性交错测试（requirement/work_package × 提交改属 fail-closed 零泄露 / 回滚授权针对 A 正常解析）+ 1 个预提交改属测试（已归属未授权 Project B → 两 resolver 均 fail-closed）。
- **R3 回归**：P1-01/P1-02 既有安全断言全部保持（domain_context 17/17、cognition_refresh 24/24、pm-api domain context 5/5）；全量（skip q10）47 二进制全绿，唯一失败为基线既有环境性失败（同 §3 披露）；本任务文件 clippy/fmt 零新增。
- **CI**：[run 51255957698](https://github.com/Idevance/ai-pm/actions/runs/51255957698)（workflow_dispatch @ `7aa72993`）conclusion=success，tier 2 九作业全绿。
- **证据**：完整验证矩阵与范围自检见 [ai-pm#84 交付评论](https://github.com/Idevance/ai-pm/pull/84#issuecomment-7980708948)；全部绑定 HEAD `7aa72993ac798d7c192071ba1686f50d5dce4267`。
- 状态：`IMPLEMENTATION DELIVERED / PENDING SECOND INDEPENDENT REVIEW`；本状态不含合并授权。

## 6. 第二轮独立复审登记（NOT INDEPENDENT，2026-12-23）

第二轮复审任务（针对 HEAD `7aa72993ac798d7c192071ba1686f50d5dce4267`）派发至的审查执行者**即为 R1 修复的实现会话**——直接参与了修复的定位、设计、代码编写与提交，不满足复审任务 §2「未参与 R1 修复设计或代码编写」的独立性硬性前提。按任务 §2/§7 规则：

- **Verdict：`NOT INDEPENDENT`；未签发任何形式的 PASS。** 本轮不得计入第二轮独立复审。
- [PR #84 独立性冲突声明](https://github.com/Idevance/ai-pm/pull/84#issuecomment-7981459398)（2026-12-23）；基线核验（HEAD/base/1 提交/3 文件/CI run 51255957698 绑定 `7aa72993`）与技术自查记录见该声明及实现者交付评论（§5 证据行），仅供真正独立复审人参考，不构成审查结论。
- **第二轮独立复审状态：COMPLETED —— PASS（2026-12-23，见 §7）。** 复审已派发至未参与 PR #84 实现、R1 定位与修复的独立审查会话并完成；本轮（NOT INDEPENDENT）仅作独立性冲突记录保留。
- 任务状态维持 §5 行的 `IMPLEMENTATION DELIVERED / PENDING SECOND INDEPENDENT REVIEW`；本登记不含合并授权。

## 7. 第二轮独立复审登记（PASS，2026-12-23）

复审按 §2 独立性要求派发至未参与 PR #84 实现（af8145f5）、R1 问题定位与 R1 修复（7aa72993）的独立审查会话执行，针对 HEAD `7aa72993ac798d7c192071ba1686f50d5dce4267` 完成。完整报告：[PR #84 第二轮复审报告](https://github.com/Idevance/ai-pm/pull/84#issuecomment-7982578843)。

- **Verdict：`PASS`**（无未关闭 P1/P2；三条 P3 观察项不阻断）。**本 PASS 不含合并授权**：PR #84 维持 Draft，合并须 Owner 单独决定；PR #83 处置维持 CHANGES REQUIRED。
- 独立性：全新会话，与 §6 NOT INDEPENDENT 轮的实现会话非同一会话；作者侧材料仅作范围/基线参考，事实声称逐项独立核验。
- 漂移核验：GitHub REST 实测 PR head/base 与审查基线零漂移；R1 恰 1 提交 3 文件（+636/−124）。
- §4.A/§4.B/§4.C：`resolve_product_scoped` 单事务 + 对象行 `FOR SHARE`（READ COMMITTED 行版本行为核验，全仓无隔离级别覆盖）+ `require_project_member_on` 同谓词委托（diff 字节级核验，仅 pool→executor）+ 最终读取绑定已授权 Project 并原子复断 link；无 fallback/重试绕授权；list/detail/refresh comparison/worker/REST 五面经同一 choke point 继承修复（REST 处理器调用同一服务入口实测确认）。
- §4.D：五个并发测试真实性确认——pg_stat_activity 屏障（active+Lock+`pg_blocking_pids` 锚定阻塞者）+ 被阻塞语句 SQL 文本二次取证（表名+FOR SHARE）+ 500×20ms 有界超时 panic 不降级 + 改属 `rows_affected==1` 前提断言 + 专用池 application_name 身份隔离。
- §4.E：P1-01/P1-02 回归保持——R1 diff 对既有测试零删除零弱化（仅 1 行 import 重排）；P1-02 实现文件（cognition.rs/refresh.rs）不在 R1 diff 内，行为不变。
- 证据核验：CI [run 51255957698](https://github.com/Idevance/ai-pm/actions/runs/51255957698) 绑定 `7aa72993`、workflow_dispatch、success，9 绿（triage + Linux 全量 4 分片 + doctests + test-archive + windows-mirror-lock + public-registry-build）+ 3 个 affected-closure 设计内 skip；套件计数独立清点 domain_context 17 / cognition_refresh 24 / pm-api 5，与交付声称一致；本地独立复跑（Windows，wp6-pg16@5432，--test-threads 2）17/17、24/24、5/5 全绿。
- 环境性失败受控实验（独立新增证据）：`team_device_credential_migration::s1_team_with_devices_cannot_be_deleted` 于同一 HEAD 下 wp6-pg16@5432 **PASS**、aipm-dev-postgres@16433 **FAIL**（行 252，`fk_device_owner_team_tenant` FK 未阻断 team 删除——实例 schema 状态差异）、base `2a9ea043` @ 16433 **同位 FAIL**、CI Linux 同 HEAD **PASS**——失败完全归因 DB 实例环境，base 即存在，与本 PR 无关联（交付声称升级为独立证实）。
- 观察项（P3，不阻断）：OBS-1 `resolve_product_scoped` 的 `ExecutorMissing` 分支不可达（防御性匹配，无害）；OBS-2 ②授权与③最终读取两语句间的 membership 撤销窗口与全仓入口门禁同一既有请求期语义（非本修复引入，归属竞态已由行锁关闭）；OBS-3 提交路径屏障测试证明 fail-closed 结果，授权目标语义由代码构造 + PG 标准行版本行为 + 回滚路径绑定保证。
- 状态：`SECOND INDEPENDENT REVIEW PASS / AWAITING OWNER DISPOSITION`；本登记不含合并授权。


## 8. Owner 取消决定（2026-12-23）— 本节覆盖旧授权模型

Owner 明确撤销本任务的授权前提，并取消 DEV-TASK-125。此前 §1–§7 所记录的 P1-01/P1-02 要求、实施结果及独立复审结论作为历史记录保留，不再代表当前有效产品授权策略。

**当前有效规则**（已写入 [Idevance/ai-pm 根目录 AGENTS.md](https://github.com/Idevance/ai-pm/blob/master/AGENTS.md)，commit `277ff0b1922eb575d683e40dbe50e9477ebc1f26`）：

> 用户是某 Product 的成员，即可访问该 Product 关联的全部 Project；Product membership + Product–Project association 即构成该 Product 上下文中的充分授权，不需要额外 Project membership/ACL 检查。

边界：
- 授权仅覆盖与该 Product 正式关联的 Project，不扩展到该 Product 之外的 Project。
- 服务端仍须验证调用者的 Product membership，并保持 tenant isolation。
- Product-scoped Goal-chat、domain-object resolution、delivery reads、refresh comparison、worker 等路径不得再要求独立 Project membership/ACL。
- Project-scoped、非 Product 上下文的访问继续遵循其自身有效契约。
- 该规则有意取代旧的“Product membership 不是 Project ACL”假设。

**处置结果：**
- DEV-TASK-125：CANCELLED BY OWNER。
- [ai-pm PR #84](https://github.com/Idevance/ai-pm/pull/84)：已关闭，未合并；不应复活或合并。
- PR #83 / PR #81：本决定不自动改变其状态或合并授权。
- P1-02 legacy cognition digest 隔离曾与旧任务捆绑；不通过已取消 PR #84 合并。若未来仍需要处理，必须在新任务中按当前 Product 级授权模型重新评估。
