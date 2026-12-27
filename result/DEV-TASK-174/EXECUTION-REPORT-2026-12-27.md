# DEV-TASK-174 执行报告（返回项目控制会话）

- 日期：2026-12-27
- 按 DISPATCH-PROMPT §10 结构逐项报告。

## 1. Task 身份与执行者

- Task：DEV-TASK-174 — HCI-01 V0.4 实现就绪设计（物理模型、API 与 UI 契约收敛）
- 执行环境：ZCode 执行会话（Owner 于 2026-12-27 按 dev-ai-om 规范派发）；底层模型 GLM（glm-5.3-flash，会话内自述模型标识）；执行方式 = 主会话直执 + 3 个只读审计子代理（ai-pm 数据层 / ai-pm HTTP+执行面 / frontend PR#7）。
- 会话标识：主会话执行记录见本目录提交链（85961aa4 起）；无外部 Agent Assignment 记录。

## 2. 实读基线与漂移

全部钉定基线零漂移（逐项核验表见 [SOURCE-AUDIT-BASELINES-2026-12-27.md](SOURCE-AUDIT-BASELINES-2026-12-27.md) §1）。要点：

- V0.4 accepted blob `c7a42492…` / live blob `331f7522…`（`git hash-object` 提取物逐字节一致）/ ODR blob `cce8a78c…` 三者精确复验。
- ai-pm `origin/master` = `05cbe10f`（0 漂移）；PR #87 MERGED + run `52017888341` completed/success（本次 gh 实核）。
- frontend `origin/main` = `1943af3d`（0 漂移）；PR #7 OPEN/Draft @ `68ee9f13`，两 CI run success（本次实核）。
- dev-ai-om main 自 bb81434a 推进至 `27e8b142`（本任务契约与归档创建提交在链上）；执行自 `27e8b142` 起，推送前再 fetch 确认。
- **审计新证（与契约表述的差异澄清）**：PR #82 head `8c22f543` 经本地历史核验为 master@05cbe10f 的祖先（经合并 `4dd73646` 进入；内容=测试补测 + CI 配置，零产品代码）——GitHub OPEN 状态为陈旧登记，不构成实现基线差异（详见审计报告 §6）。

## 3. KB / PC / ProjC 认知来源（实读清单）

| 领域 | 实读来源 | 版本 | 相关发现 / N-A 说明 |
|---|---|---|---|
| 认知入口 | `docs/认知/README.md`、`docs/认知/加载-策略.md` | main `27e8b142`（工作树） | 三领域索引与术语纪律（PC=产品认知）；加载策略全文执行 |
| KB | `docs/认知/` 索引（README 文档索引节，KB 相关 12+ 条目） | 同上 | **HCI-01/GUI 领域无直接适用 KB 条目——N/A 理由**：KB 索引全部为认知服务（Document/CUT/RoomKit FS）领域，检索「Goal-chat/Discussion/UI/HTTP」零命中（索引级检索）；Goal-chat 相关约束全部在 docs/设计/ 权威文档族（已逐份加载） |
| PC | 认知 README PC 节 + PC 决策链（DEV-决策-015/017/018 引用条目）+ [PC-共享能力目录-设计-输入-候选 V0.1] 索引条目 | 同上 | PC 服务本体未实现（congition 仅 cognition-fs）；对 Goal-chat UI/HTTP 设计的直接适用来源 = HCI-01 设计族 + DEV-决策族（均实读）；PC/ProjC 读取路径属后续任务，非本任务范围 |
| ProjC | 认知 README ProjC 节 + ai-pm 实仓库审计（本报告 §5）+ TB 登记册 | 同上 + ai-pm `05cbe10f` | ai-pm 仓库技术事实以源码审计为准（服务层裸 SQL、迁移链、CI 工作流、测试命令） |

披露：KB 领域无适用条目为**索引级检索结论**（未逐篇全文检索 KB 正文——KB 服务本体未实现，docs/认知/KB 系列均为服务设计文档，与 HCI-01 无关）；PC/ProjC 无独立服务，以文档+源码为权威载体，均已加载。无领域加载失败。

## 4. 共享能力目录核对（TB-016，pc-platform `main@5c623372` 实读 objects/）

| 条目 | 状态 | 本任务处置 |
|---|---|---|
| cap-90d6c534 跨程序通信协议优先（mandatory/available） | 实读 | **命中并遵守**：IVP-AI-PM-HTTP-001 §9 增量提案按 TB-006 产出为 Proposal；未改中央协议 |
| cap-9f21a3d5 idevance_http_client（mandatory/available，适用时） | 实读 | 本任务为设计任务，无出站 HTTP 实现；**对后续实现 Task 的约束已写入**：175 若新增出站 HTTP（LLM provider 面）必须走共享传输（既有实现已符合） |
| cap-2e84b7c1 idevance_file_sdk（mandatory/available，适用时） | 实读 | Goal-chat Output 为 DB 行 + ai-pm 已切共享 SDK；V0.4 模型不新增文件传输面——N/A（无新文件路径） |
| cap-b5a3f2c7 服务间认证（mandatory/available，适用时） | 实读 | Goal-chat 为 ai-pm 进程内 REST 面，无新服务间调用——N/A（tb_ref 语义以 TB-002 为准） |
| cap-a9c0e713 PostgreSQL（optional/available） | 实读 | **命中（现状沿用）**：物理模型候选基于现行 PostgreSQL 迁移链（可选不升级为强制，符合 D18-5） |
| cap-6d5f41aa vditor（optional/available） | 实读 | UI V2.0 候选未指定渲染组件（属 165/176 技术选型）；本任务不裁决——如实标注 |

复用/新建结论：本设计**零新建同类能力**；全部复用既有通道（协议增量提案、既有迁移链、既有授权链）。

## 5. 源码审计发现（路径/符号/提交）

完整内容见 [SOURCE-AUDIT-BASELINES-2026-12-27.md](SOURCE-AUDIT-BASELINES-2026-12-27.md)（§2–§8）。关键定位：

- Goal-chat 面：`crates/pm-application/src/goal_chat/{mod,execution,orchestration,member,workspace,cognition,refresh,domain_object,activation,discovery,lifecycle,ops,fingerprint}.rs` + `apps/pm-api/src/pm_goal_chat.rs`（27 路由，router 挂 `routes.rs:399`）+ `apps/ai-pm-worker/src/main.rs:388–448`。
- 迁移：0076（10 表全量 DDL）/0077/0078/0083；旧语义符号坐落：`goal_chat.main_conversation`（0076:72–85）、`uq_subject_single_root`、`subject.fork_message_id`（0076:96）、`goal_chat.current_subject_id`（0076:18 + deferred FK）、递归可见性 CTE `message_visible_in_subject`（mod.rs:640–676）；`fork_anchor` 全库 0 命中。
- 授权：`OwnerScope`（mod.rs:80 XOR）→ `load_goal_chat` → `ensure_scope_access`（mod.rs:236–316）+ `is_active_human`（mod.rs:220–233）；fail-closed 404；TOCTOU 锁豁免（开发交付要求 §3.10）。
- 执行：claim/lease（300s/60s）/四元组 fencing/`Superseded`/attempt≤5/deadline 900s/成员预算 12·11·2·4·2/`finalize_completed` 单事务唯一回复；member_team TOCTOU 收敛（ClaimedExecution 携带 collaboration_mode）。
- 测试 ≈88（分布见审计报告 §8）；CI=ci.yml tiered + PA-08 + PA-07。

## 6. 交付物与提交

| 交付物 | 提交（rebase 后最终 SHA，origin/main=`b91e34e6`） |
|---|---|
| V04-CONFLICT-MATRIX.md | `e2ffe9a1`（+U-6 增补 `18c2e2e8` 内） |
| UI-INTERACTION-SPEC-V2.0-CANDIDATE.md | `2d8bd4bb`（引用生命周期修正 `18c2e2e8` 内） |
| V04-REVISION-CANDIDATES.md | `96420349` |
| BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md | `18c2e2e8` |
| TRACEABILITY-MATRIX-OQ-I-AC.md | `4e1214cc` |
| HTTP-API-CONTRACT-CANDIDATE.md | `b167fa12`（退役清单/信封钉定/审计边界 `eed98b5d` 内） |
| IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md | `e980f9f6` |
| FOLLOWUP-TASK-DECOMPOSITION.md | `eed98b5d`（PR#82 处置精化） |
| SOURCE-AUDIT-BASELINES-2026-12-27.md | `f93c390c` |
| README.md + 本报告 | `b91e34e6` |

工作分支：`main`（dev-ai-om 仅主线工作流；独立 worktree 执行，逐小步提交，推送前 fetch 复核）。执行期间他会话推进主线 +2（`ff02f13b`/`907b124a`，DEV-TASK-170 线），rebase 零冲突后推送；本文所引 SHA 均为 rebase 后最终值。

## 7. 追溯完备性与未决事项

- OQ 11/11、I 28/28、AC 32/32 全覆盖（[TRACEABILITY-MATRIX-OQ-I-AC.md](TRACEABILITY-MATRIX-OQ-I-AC.md)）；N/A 仅 AC-26（纯治理断言）与 build/release/runtime 类（设计任务边界），均附理由。
- 未决 Owner/控制会话事项：冲突矩阵 §3 U-1…U-6（当前 Discussion 持久化、同 Discussion 串行沿用、REST 身份口径先例、abolished 只读入口形态、alpha 数据处置知情点、引用移除语义）+ 任务拆分文档 5 个 Owner 决策点（PR#82 关闭、alpha 数据方案、拆片粒度、PR#7 验收时点、175/176 排期）。
- 无隐藏假设：全部超出 V0.4/ODR 字面的技术选择均标注为「候选 + Owner 知情点/决策点」（如：不持久化当前 Discussion、 abolish 拒绝码语义、引用不可移除、成员协作零回归边界）。

## 8. 测试/CI 证据；未运行命令及原因

- 实核（gh 只读）：ai-pm run `52017888341` success@05cbe10f；frontend runs `52026732751`/`52026726757` success@68ee9f13；PR #65/#82/#87/#81/#83 状态查询。
- 未运行任何实现仓库测试/构建/迁移：**本任务为 DESIGN/AUDIT 任务，契约 §9 明令无实现仓库写操作、无迁移执行**；测试命令与 fixtures 已如实登记（审计报告 §8）供 175/176 直接使用。
- 本地测试环境事实（记忆登记，开工时需探针确认）：ai-pm 本地多套 dev 库（aipm-dev-postgres@16433 等）——未验证当前在位状态（非本任务义务）。

## 9. 越界确认

- 未修改任何实现仓库（ai-pm / frontend / ai-pm-frontend / congition / deploy / docs / mcp / sem / runner 仓库零写入；子代理同为只读 git 查询）。
- 未创建实现分支/PR、未合并、未部署、未触任何数据库。
- 未修改 V0.4/ODR/V0.1–V0.3 历史候选、中央 `protocol/`、`docs/设计/`、任务定义、治理登记册、状态板。
- 写入严格限于 `result/DEV-TASK-174/**`（11 个文件）+ 主线小步提交；未使用 `git add -A`，全部显式路径暂存。
- 原仓库主工作区（另一会话的 DEV-TASK-170 在途分支与未跟踪文件）零扰动（独立 worktree `.worktrees/m174` 执行，结束后由控制会话决定是否清理）。

## 10. 风险、局限与建议下一关口

- **局限**：① 冲突矩阵 §1.3 类文档为结构级核对（标题+抽样节），未逐字通读；② ai-pm 非 goal-chat 路由面为机械提取；③ ai-pm 迁移台账疑滞后（0076–0083 未登记，提请控制会话注意）；④ alpha 环境实际数据未检（边界禁令）。
- **风险**：① 迁移重建为 175 最大风险项（已给确定性映射+静止守卫+单事务+TEST 先行建议）；② PR #7/165 未闭环为 176 排期关键路径；③ 物理模型中「直接子级复合 FK」为非常规技巧（已给出完整 DDL 与论证，175 实现时需验证 PG 版本行为——标准 PostgreSQL 特性，无版本风险预期）。
- **建议下一关口**：控制会话按任务契约 §12 直接评审本目录候选 → Owner 设计验收（含 U-1…U-6 与 5 个任务拆分决策点裁决）→ 通过后登记/激活后续实现 Task（修订轮 1 后建议号为 176/177）并同步 IVP §9 至中央协议（随实现合并）。
- 本执行不自行宣布验收；不要求独立评审；Task 状态未改动（仍 Ready→In Progress 由控制会话登记）。

## 11. 修订轮 1 附记（2026-12-27 同日；R1–R8 修订）

项目控制会话对原交付提出 R1–R8 评审意见；本轮在同日完成修订并推送，**逐项处理结果与证据见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)**（该报告为修订轮主报告，本节仅登记执行事实）：

- 基线：本轮自 `origin/main=50a449d0` 起（原轮结束后主线前进 5 提交——DEV-TASK-175 登记与 DEV-TASK-170 R1.1 记录；`result/DEV-TASK-174/**` 零漂移）；**DEV-TASK-175 已被 Button 组件任务占用**，实现线建议号相应改为 176/177。执行于独立 worktree（不触碰主工作区另一会话的 DEV-TASK-170 在途分支）。
- 新证据：ai-pm `inactive` 写入点全量代码审计（本地 HEAD `a226774d` + `origin/master@05cbe10f` 复核：subject.status 无任何 inactive 写入点）→ 迁移改为 fail-closed 守卫 + Owner 分诊（物理模型 §4.1/§4.5.3）；docs/** 699 文件七类旧概念全文审计（冲突矩阵 §5 附录，含对原 §1.2/§1.3 判定的处置修正）。
- 交付物变更：物理模型（重大：PM-13/PM-14/PM-10-B 新增、§4 重写）、HTTP 契约、UI 规范、修订候选、冲突矩阵、追溯矩阵、任务拆分、IVP 增量、README、本报告（§11）；新增修订轮报告 1 份。
- 边界遵守：写入严格限于 `result/DEV-TASK-174/**`；未改 V0.4/ODR/历史候选/中央协议/任务登记册/状态板；未进任何实现仓库；未执行迁移；未自行宣布验收——本轮交付状态为 **`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。

## 12. 修订轮 2 附记（2026-12-27；B1/B2/B3 阻塞修复）

项目控制会话对修订轮 1 的复审结论为 **NEEDS REVISION**（仅三个阻塞：B1 Root Subject 迁移顺序、B2 旧 inactive 分诊不可执行、B3 统一时间线缺少数据库级跨类型唯一序号）。本轮仅修复这三个阻塞并同步全部关联文档，**不改 HCI-01 V0.4 已接受语义、不改 ODR、不重新打开修订轮 1 已通过项（R1/R3/R4/R7/R8、U-1…U-6 分类原则）、不创建/激活任何 Task**。逐项修复、关键 SQL、测试设计与边界核验见 **[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)**（主报告）：

- **基线与工作区**：实际基线 `origin/main=2bdf78726055d0568fd07983f67e54baabd70cd4`（已确认修订轮 1 最终提交 `faf20d4388a34e9b60237fcf3d7b7098b852e667` 是其祖先；`result/DEV-TASK-174/` 13 文件零漂移）。主工作区 `C:\projects\idevance\dev-ai-om` 彼时被另一会话占用（`docs/dev-task-170-auth-session-remediation`，工作区干净），本轮在独立 worktree（分支 `main`）完成并推送，未扰动主工作区。
- **B1**：新增 [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)，Migration 拆为 `0084_goal_chat_inactive_triage_prep.sql`（阶段 A 准备，additive，独立提交）与 `0085_goal_chat_v04_discussion_model.sql`（阶段 C 正式 V0.4，即任务书所称 Migration 0084；因阶段 A 必须先于正式迁移回滚保留且 sqlx 版本号纯数字而顺延）；0085 单事务 S0–S12 重排为「先建列/改名→回填→约束/FK/索引→触发器」，明确 `parent_subject_id → derived_from_subject_id` 改名、`legacy_root_subject_id` 建列/回填/FK 顺序（S1 建列 → S3 FK → S3 root 归档 → 子行写 legacy_root → S8 删 root），每步含前置、结果与事务尾断言 A1–A9；失败整体回滚，恢复=修正后重跑或 pg_restore。
- **B2**：阶段 A 建 `subject_legacy_triage_batch` / `subject_legacy_triage`（append-only 触发器）/ `subject_legacy_triage_effective` / `subject_legacy_triage_pending` / `record_subject_legacy_triage` 受控函数，**不改旧表旧 CHECK、不改旧应用读取行为**；阶段 B 由 Owner 逐行确认 `abolished` 或 `legacy_inactive` 并记录 decided_by/at/rationale/批次；阶段 C 0085 G-2 只拒绝未分诊（或快照过期）inactive；`abolished_at = decided_at`（不伪造 now()/updated_at），`legacy_inactive` 独立只读保留态（SD archived）、不伪装 abolished；阶段 D 后核验 SQL。修正修订轮 1 `chk_subject_legacy_inactive_shape` 逻辑错误；补 `subject.client_request_id` 列；修正 PM-13 FK 列数。
- **B3**：新增物理模型 **PM-15 `goal_chat.discussion_timeline_entry`** 统一登记表（`UNIQUE (tenant_id, discussion_kind, discussion_id, sequence)` 跨类型唯一；message/reference 通过延迟复合 FK + 互指 UNIQUE + CHECK 1:1 恰好一个；`next_sequence` 在 Discussion 行锁下 `UPDATE ... RETURNING` 取号、回滚不留空洞；`trg_timeline_entry_sequence_guard` 守卫）；`context_reference.target_sequence` 统一改名 `sequence`；迁移历史按 `(旧 sequence, id)` 每目标 Discussion 重编号 1..n。HTTP 契约 §3.1 新增游标编码/解码（base64url JSON `{v,d,s,k}`）、kind 绑定、`invalid_cursor`/`invalid_limit`、`has_more`；UI V2.0 §5/§13 新增分页/过滤/刷新/并发新增/重复游标语义、`legacy_inactive` 只读与 AC-UI-221/222；V0.4 修订候选、冲突矩阵、追溯矩阵（§6 更新 + §7 BT-MIG-01…11 / BT-TL-01…11 / CT-TL-01 / FT-TL-01 / FT-LI-01）、任务拆分 176/177、IVP 增量提案、README 全部同步。
- **测试分级**：本轮**未连接数据库、未执行迁移、未运行任何 SQL/DB 测试**；BT-MIG / BT-TL / CT-TL / FT 全部为「已定义但尚未执行」——BT 类需实现任务阶段在真实 PostgreSQL 上执行，FT 类需 React 实现任务阶段执行；本轮仅做静态 SQL 顺序核对。不得表述为测试已通过。
- 边界遵守：写入严格限于 `result/DEV-TASK-174/**`（含新增 2 文件）；未改任何实现仓库、中央协议、HCI-01 V0.4、ODR、Task Register、Status Board；未创建/激活 Task；未执行迁移或连接数据库；未合并/部署/发布；未自行宣布 PASS/ACCEPT/COMPLETED。本轮交付状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。

## 13. 修订轮 3 附记（2026-12-27；B2/B3 阻塞修复）

项目控制会话对修订轮 2 的第二轮复审结论为 **NEEDS REVISION**（仅两个阻塞：B2 inactive 分诊的 Owner 授权可信性与分诊快照完整性；B3 统一 Timeline 严格追加、不可变性及 keyset pagination 稳定性；B1 已通过静态审查不得重新打开）。本轮仅修复这两个阻塞并同步关联文档，**不改 HCI-01 V0.4 已接受语义、不改 ODR、不重新打开已通过项（B1/R1/R3/R4/R7/R8、U-1…U-6 分类原则），不创建/激活任何 Task**。逐项设计、权限矩阵、快照矩阵、事务流程、测试定义与执行分级见 **[REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)**（主报告）：

- **基线与工作区**：实际基线 `origin/main=1e7dbef6adb8f6fba552983e711c8888f9920d63`（修订轮 2 交付即主线 HEAD，`result/DEV-TASK-174/` 15 文件零漂移）。主工作区 `D:\projects\dev-ai-om` 被另一会话占用（`docs/dev-task-170-auth-session-r4-v41` 且有未提交文件），本轮在独立 worktree `D:\projects\dev-ai-om-wt174-r3`（分支 `docs/dev-task-174-revision-round-3`）完成，未覆盖/回退其他任务提交。
- **只读源码审计（B2 依据）**：实读 `ai-pm` 的 `apps/pm-api/src/auth.rs`（RS256 JWT/JWKS → `core.principal_identity` → `core.principal` → `AuthedPrincipal`）、`crates/pm-application/src/goal_chat/mod.rs`（`is_active_human` / `ensure_scope_access` OwnerScope）、`migrations/0001_baseline.sql`（`core.principal.kind/is_active`、既有 `governance.approval_request.decided_by` FK 先例）、`migrations/0066_fixture_team_lockdown.sql`（`REVOKE EXECUTE FROM PUBLIC` 先例 + pm-api 以迁移角色运行的部署事实）、`apps/pm-api/src/main.rs`（启动时 `sqlx::migrate!` 与运行时共用 `DATABASE_URL`）、`migrations/0076/0077/0078`（旧 `subject` 全列）。据此确认：现有可信身份体系存在，但**分诊能力角色、外部 ODR 验证服务、角色分离均不存在**，已明确列为实现前置依赖，未虚构接口。
- **B2**：0084 阶段 A 新增 `subject_triage_owner_decision` / `_revocation` / `_delegate` / `subject_triage_batch` / `_batch_closure` / `subject_legacy_triage`（全 append-only）+ 13 项规范化快照与 SHA-256 摘要函数 + 角色权限收敛 + 受控 SECURITY DEFINER 函数；`authorized_by`/`decided_by`/`verified_by` FK `core.principal(id)`，`authorization_ref` FK 持久化 ODR 验证结论；`record_subject_legacy_triage` 去除 `p_decided_by` 参数；0085 S0 锁 `goal_chat`+全部 inactive `subject` 行至 COMMIT 并做完整快照/授权 G-2，S3-7 事务内二次验证，S12 A7/A10 断言，§4 D-5/D-7 后核验。
- **B3**：0085 S9 新增 `append_discussion_timeline_entry`（运行期唯一合法取号入口，仅分配 `next_sequence+1`）+ 严格相等/不可变/单调守卫触发器 + 应用角色直写权限收敛；消息追加、显式引用、Worker 最终回复全链路改走同一函数；已登记条目与子行身份锚禁止修改/物理删除；排序键仅 `sequence ASC`，游标 `{v,g,d,s,k}` 绑定 GoalChat/Discussion/生效 kind；HTTP/UI/IVP/追溯矩阵/任务拆分同步。
- **测试分级**：本轮**未连接任何 PostgreSQL、未执行任何迁移或 SQL 测试**；BT-AUTH-01…08、BT-SNAP-01…08、BT-MIG-01…11、BT-TL-01…21、CT-TL-01、FT-TL-01、FT-LI-01 全部为「已定义但尚未执行」，需实现任务阶段在真实 PostgreSQL + 并发连接下执行。
- **边界遵守**：写入严格限于 `result/DEV-TASK-174/**`；未改任何实现仓库、中央协议、HCI-01 V0.4、ODR、Task Register、Status Board；未创建/激活 Task；未执行迁移或连接数据库；未合并/部署/发布；未自行宣布 PASS/ACCEPT/COMPLETED。本轮交付状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。

## 14. 修订轮 4 附记（2026-12-27；B2-1 / B2-2 / B3-1 阻塞修复）

项目控制会话对修订轮 3 的复审结论为 **NEEDS REVISION**（仅三个阻塞：B2-1 分诊与 Owner Decision 撤销/批次关闭并发竞争；B2-2 Subject 归属首次读取与加锁之间 TOCTOU；B3-1 Timeline Entry 严格追加依赖可伪造 GUC）。本轮仅修复这三个阻塞并同步关联文档，**不重新打开 B1/R1/R3/R4/R7/R8、HCI-01 V0.4 已接受语义、Timeline 跨类型唯一性、keyset pagination `{v,g,d,s,k}` 契约、U-5/U-6 Owner 决策状态，不创建/激活任何 Task**。逐项说明、锁序与权限矩阵、测试定义与执行分级见 **[REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)**（主报告）：

- **基线与工作区**：实际工作基线 `origin/main=118e9f628c90a2a0b44314ee514e2ec1a1149dfb`（修订轮 3 最终提交，已 fetch 并确认属于最新 `origin/main` 历史；`result/DEV-TASK-174/**` 零漂移）。因主工作区 `C:\projects\idevance\dev-ai-om` 被另一会话占用在 `docs/dev-task-170-auth-session-remediation`，本轮在独立 worktree `C:\projects\idevance\wt-174-r2`（分支 `main`）工作，未覆盖其他任务提交或工作区。
- **B2-1**：`record_subject_legacy_triage` 对批次/决策行取 `FOR SHARE` 并在取得锁后以新语句快照重检 closure/revocation；`revoke_owner_decision` 对决策行 `FOR UPDATE`、`close_triage_batch` 对批次行 `FOR UPDATE`、`open_triage_batch` 对决策行 `FOR SHARE` 并重检撤销；先取锁方决定事务先后；已提交分诊行永久保留，撤销后由 0085 G-2/S3-7/S12 A10 拒绝；治理锁序 `batch → decision → goal_chat → subject → discussion` 兼容 PM-14、无环。
- **B2-2**：初次读取仅确定候选 GoalChat；锁定 GoalChat+Subject 后比较 `id`/`tenant_id`/`goal_chat_id` 三元组并复核 Subject tenant = 批次 tenant、决策 tenant/purpose/target_migration、`status='inactive'`；不一致 fail-closed 要求 ROLLBACK 后新事务重试；快照由锁定行计算（父级/标题变化不依赖 `updated_at`）；失败路径零台账行。
- **B3-1**：移除 `goal_chat.timeline_allocated` GUC 凭据；新增专用函数执行角色 `aipm_timeline_fn`（NOLOGIN/NOINHERIT/非特权），`append_discussion_timeline_entry` 改为其持有（SECURITY DEFINER + 锁定 search_path）；严格追加与 `next_sequence` 守卫改用 `current_user='aipm_timeline_fn'` 能力校验，INSERT 初值仅 0 / UPDATE 仅函数 +1；应用角色直写权限 REVOKE 且非该角色成员（不可 SET ROLE）；0084 §1.0 与 0085 S12 A11/D-7 校验角色与权限；明确区分 aipm_app / aipm_timeline_fn / aipm_migrator / DBA·超级用户信任边界，不声称防御超级用户。
- **测试分级**：本轮**未连接任何 PostgreSQL、未执行任何迁移或 SQL 测试**；BT-TXN-01…05、BT-TOCTOU-01…06、BT-CAP-01…06 及既有 BT-AUTH/BT-SNAP/BT-MIG/BT-TL/CT-TL/FT 全部为「已定义但尚未执行」，需实现任务阶段在真实 PostgreSQL + 独立连接下执行；属主/DBA 构造的负向断言显式标注管理员信任边界。
- **边界遵守**：写入严格限于 `result/DEV-TASK-174/**`（新增 1 文件 `REVISION-ROUND-4-REPORT.md`）；未改任何实现仓库、中央协议、HCI-01 V0.4、ODR、Task Register、Status Board；未创建/激活 Task；未执行迁移或连接数据库；未合并/部署/发布；未自行宣布 PASS/ACCEPT/COMPLETED。本轮交付状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。

## 15. 修订轮 5 附记（2026-12-27；B2-1 / B3-1 阻塞修复）

项目控制会话对修订轮 4 的复审结论为 **NEEDS REVISION**（仅两个阻塞：B2-1 分诊/撤销/批次关闭并发控制依赖 READ COMMITTED 但未强制或验证事务隔离级别；B3-1 专用函数执行角色 `aipm_timeline_fn` 缺少明确的 schema USAGE 与部署断言）。本轮仅修复这两个阻塞并同步关联文档，**不重新打开 B1 Root Subject 迁移顺序、B2-2 Subject 归属二次验证、R1/R3/R4/R7/R8、HCI-01 V0.4 已接受语义、Timeline 跨类型唯一性、严格追加总体架构、`{v,g,d,s,k}` 游标契约、U-5/U-6 Owner 决策状态，不创建/激活任何 Task**。逐项说明、隔离入口覆盖清单、schema 权限矩阵、权限断言及 catalog 检查说明、测试定义与执行分级见 **[REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md)**（主报告）：

- **基线与工作区**：任务书指定修订轮 4 最终提交 `6f66c44951bd74df86a8104adc8fd35b819a4610`（属于最新 `origin/main` 历史）；实际工作基线为最新 `origin/main=b998e2530e1c59ddce36520f8ce1445736c512ab`（较轮 4 前进 2 个 DEV-TASK-178 提交，`result/DEV-TASK-174/**` 零漂移）。在独立 worktree `C:\projects\idevance\wt-174-r2`（分支 `main`）工作，未覆盖其他任务提交或工作区。
- **B2-1**：0084 §1.11.0 新增 `goal_chat.assert_triage_transaction_isolation(entry)`；`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage` 首句调用，实际 `current_setting('transaction_isolation') <> 'read committed'` 时在任何业务写入前抛 `triage_transaction_isolation_unsupported` 并整体回滚；仅支持 READ COMMITTED，REPEATABLE READ/SERIALIZABLE 拒绝；不依赖文档约定、不在函数内切换隔离级别、不假定 SECURITY DEFINER 改变隔离级别；既有 PM-14 锁序、锁后重检与 append-only 审计不变。
- **B3-1**：0085 S9-5 显式 `GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn`、`GRANT USAGE ON SCHEMA core TO aipm_timeline_fn`（不扩大 PUBLIC、不授予 app/分诊成员资格、不可 SET ROLE）；S12 A11 与 §4 D-7 扩展为基于真实 `pg_catalog`/ACL 的权限断言（NOLOGIN 角色属性、schema USAGE、成员资格、app 无 entry INSERT/UPDATE/DELETE/TRUNCATE 与 `next_sequence` 更新、app 可 EXECUTE append、函数 owner/SECURITY DEFINER/固定 search_path/无废弃 GUC 依赖、fn 最小对象权限在位且无多余权限）；保留跨类型唯一索引、取号/插入/回滚语义、Entry 不可变性与禁止物理删除；DBA/超级用户为受信边界不防御。
- **测试分级**：本轮**未连接任何 PostgreSQL、未执行任何迁移或 SQL 测试**；新增 `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh` / `.sql` 可执行测试脚本（当前未执行，标注环境前置与管理员信任边界），覆盖 BT-ISO-01…08 与 BT-CAP-07…12；全部为「已定义、尚未执行」，需后续 Backend 实现任务在隔离测试 PostgreSQL 上执行。
- **边界遵守**：写入严格限于 `result/DEV-TASK-174/**`（新增 `REVISION-ROUND-5-REPORT.md`、`TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh`、`TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql`）；未改任何实现仓库、中央协议、HCI-01 V0.4、ODR、Task Register、Status Board；未创建/激活 DEV-TASK-176/177；未执行迁移或连接数据库；未合并/部署/发布；未自行宣布 PASS/ACCEPT/COMPLETED。本轮交付状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。

---

**修订轮 6 附记（2026-12-27；仅追加，不改写上文历史结论）**：本报告形成于 DEV-决策-031/032 之前，其中「U-5/U-6 未决/待 Owner 决策」「清空重建仍为候选」以及 React 前端方向 / Idevance/frontend / PR #7 / DEV-TASK-165/167 / OD-01…OD-04 相关表述，均已被 main 上的 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留 + 迁移前盘点/可恢复备份及恢复验证证据；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 Idevance/ai-pm-frontend 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) supersede。本报告保留为历史记录；当前状态与交付结论以修订轮 6 报告及候选文档为准；本轮未执行任何数据库/SQL/迁移/前端测试。
