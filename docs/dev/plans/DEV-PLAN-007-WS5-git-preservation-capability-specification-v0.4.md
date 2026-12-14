# DEV-PLAN-007 — WS-5 Git 保留能力规格 V0.4

- Date: 2026-12-14
- Supersedes: V0.3（历史原文与 blob 保留）
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)（WS-5 / [DEV-TASK-061](../tasks/DEV-TASK-061-ws5-content-inventory-git-preservation.md)）
- Status: **Proposed · V0.4 有界修订候选 · 协调方预审已完成（非独立审查）· 待独立复核与 Owner 精确 blob 确认 · 非实现授权 · 未协议冻结**
- Authorization: Owner 2026-12-13 在审查 WS-5 有界准备交付后，授权继续进行 Git 保留能力规格、能力声明模板和验收场景映射的文档工作；只读取证可用于核对现有源码。不得修改实现仓库代码/API/Schema，不得执行会改变真实文件系统的测试/探针。
- Governing baseline: DEV-TASK-014 V1.3.1 Owner-approved exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`（当前副本 blob `f96b8b4f…`）§S / §4.1 gate 6；WS-0 unified logical contract V0.2 with conditions C-1…C-5 as implemented by V0.3 exact blob `e16dd37631edfba260c337c097b78c73672a7025`; DEV-REVIEW-023 R-1.
- Evidence baseline: `Idevance/ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`; `apps/ai-pm-runner/src/workspace.rs@c978a05a91da`. 该基线（与 R-1 调查报告核对的 `ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9` 一致；`workspace.rs@c978a05a91da` blob 未变）的 R-1 只读取证见 [DEV-TASK-061 调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)。
- Companion source investigation: [WS-5 R-1 Git 保留证据调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)（报告仅证明已检查路径的现状，不代表规格已实现）。

## 1. 目的与适用范围

定义 Run Worktrees 与 Runner execution directories 在清理资格评估前必须具备的 Git 内容保留证据，使每个资源的 Git 内容、内部状态、Worktree 拓扑和删除边界均可审计。能力声明必须明确区分：
- **Covered**：有权威盘点来源、可验证证据和对应验收场景；
- **DeclaredUnsupported**：明确列出不支持的维度及其影响，结果必须 retain；
- **Unknown**：未检查、证据缺失、拓扑无法解析或声明过期，结果必须 retain。

本规格不扩大 V1 清理范围。Repository caches、mirrors 及共享缓存仍明确排除。

## 2. 不可放宽的不变量

1. **Unknown ⇒ Held / NotEligible / Retain**。任何无法访问、无法解析、正在变化或未声明覆盖的内容不得推断为安全。
2. **clean `git status` 不构成完整性证明**。它不能证明 stash、reflog-only/dangling objects、进行中操作或共享 Git 拓扑没有需要保留的内容。
3. **身份与位置分离**。canonical `resource_id` / `resource_generation` 由 AI-PM 管理；Git `worktree_id`、branch 与 commit lineage 由 Git/Repository capability 证明；路径仅为 locator。
4. **删除边界优先于仓库逻辑边界**。必须识别 Worktree admin dir、common Git dir、object database、refs/reflogs、alternates 及其实际物理位置，并与目标删除边界比较。
5. **共享对象不可因单个 Worktree 清理而被误删**。若 common dir/object database/ref store 位于资源删除边界之外，当前资源的清理不得删除或改写它们；若边界关系不确定，retain。
6. **快照必须稳定**。盘点期间 Git 状态、refs、索引、Worktree topology 或相关文件发生变化，快照无效，必须重新盘点；无法建立稳定快照则 retain。
7. **能力声明不能靠命令存在推断**。声明某维度 Covered 必须给出实现路径、证据字段、失败语义和可观察验收；只调用某个 Git 命令不等于完整覆盖。
8. 本规格只定义逻辑能力和验收，不选定 manifest wire serialization、digest algorithm、数据库表或 API。

## 3. V1.3.1 §S 七维度覆盖矩阵

下表严格按 V1.3.1 §S 原始七项编号映射。能力实现可以增加子维度，但不得重新编号后丢失来源对应关系。

| V1.3.1 §S 原项 | 本规格映射 | 最低盘点内容 | 必须关联的证据 / 不完整时处置 |
|---|---|---|---|
| S.1 | S1 工作树内容 | tracked、staged、unstaged、untracked、ignored；每个 descendant entry/object identity、文件类型、链接/特殊文件、不可访问项 | 完整内容清单与分类；遗漏、权限错误、扫描中变化或未知类型 ⇒ retain |
| S.2 | S2 嵌套仓库 / submodule / LFS | nested repositories；submodule gitlink commit、独立工作树与 Git directory；LFS pointer 与对应对象/外部存储引用 | 逐个记录仓库身份、gitlink/commit、对象与外部依赖；不能证明子仓库或 LFS 对象保留 ⇒ retain |
| S.3 | S3 本地提交与远端差异 | local commits not proven exported/pushed、remote divergence、base commit、HEAD/branch lineage | 精确 commit/ref/upstream 快照；无法解析远端或证明提交已导出 ⇒ retain |
| S.4 | S4 Stash | stash entries、`refs/stash` 与 stash reflog | 每个 entry/reflog 引用及其对象可解析并进入保留判定；任一不可访问/无法解释 ⇒ retain |
| S.5 | S5 Reflog-only / dangling | reflog-only commits/objects、ordinary refs 不可达的 dangling/unreachable objects | 证明扫描覆盖实际 object database 与所有相关 reflog namespace；未覆盖 ⇒ Unknown / retain |
| S.6 | S6 进行中的 Git 操作 | merge、rebase、cherry-pick、revert、bisect 等进行中状态、锁/临时元数据与冲突索引 | 明确操作状态与关联 admin metadata；检测到进行中操作或状态不明 ⇒ retain / NeedsHuman |
| S.7 | S7 Linked-worktree 管理与真实拓扑 | linked-worktree admin metadata、per-worktree refs/reflogs、common Git directory、object database、refs/reflog 实际位置、alternates 及其与物理删除边界的关系 | 逐项证明拓扑与物理位置；共享对象、引用或 admin metadata 的边界不清 ⇒ retain |

**跨维度强制展开项：** common Git directory、shared object database、refs/reflogs、alternates 的位置/所有权/物理删除边界必须在 §4 单独记录；它们是 S.7 的必需拓扑证明，不是把原始 S.2 或 S.3 内容移出覆盖范围的理由。submodule/LFS 必须留在原始 S.2 映射，不得只作为“扩展内容”附注。

## 4. Git 拓扑与物理删除边界

### 4.1 必须区分的身份与位置

对每个目标 Worktree，能力声明和盘点结果至少区分：
- Worktree root（工作树根目录）；
- per-worktree Git directory / admin metadata；
- common Git directory；
- object database 实际位置（含 alternates）；
- refs、reflogs、stash reflog 与 per-worktree refs 的实际位置；
- submodule Git directories 与 LFS 对象位置；
- 以上每一项是否位于目标资源的物理删除边界内、边界外或关系未知。

### 4.2 linked-worktree 约束

不得假设 linked Worktree 的所有 Git 数据都位于 Worktree root，也不得假设所有状态都只存在 common Git directory。必须分别识别 per-worktree admin metadata 与 common/shared data。拓扑关系必须由当前仓库的 Git 元数据解析并交叉校验，不得仅凭路径命名推断。

- 单个 Worktree 清理不能删除 common Git directory 或其他 Worktree 的 admin metadata。
- 若多个资源的删除边界物理重叠，遵守 V0.3 §4.3 的 overlap reservation/claim 互斥规则。
- 若某个嵌套 Worktree 未独立完成资格评估，父目录不能通过一个聚合 manifest 绕过子 Worktree 的独立授权。
- shared object database、alternate object store 或 refs/reflogs 的归属/边界无法确定时，整个相关资源 Held。

### 4.3 删除范围证明

manifest 必须把“被盘点对象”与“将被删除的物理范围”分开表示。只有能够证明删除边界内所有内容均被分类、边界外共享数据不会被删除/修改、且不存在未登记的嵌套/链接路径时，才可进入后续清理资格评估。此处不规定具体序列化格式或 digest 算法（DEV-REVIEW-023 R-9 冻结门）。

### 4.4 跨主机 Worktree identity 未决项（N-4）

DEV-REVIEW-026 N-4 尚未获得 Owner 裁决：同一逻辑 Worktree 在跨主机重建/恢复时，究竟延续原 `worktree_id` 并推进 `resource_generation`，还是分配新的 `worktree_id`，目前不得由本规格推断。

因此：
- 规格必须分别记录 canonical AI-PM `resource_id/resource_generation`、Git/Repository authority 的 `worktree_id`、host/Runner incarnation、Git common-dir/object-store identity 与物理 root identity。
- 仅凭 branch、commit、路径、common Git directory 或内容相同，不足以证明跨主机仍是同一 `worktree_id`。
- continuity 无法证明时，标记 `OWNER_DECISION_REQUIRED` + Held/NotEligible；不得把旧 authorization、manifest 或 cleanup receipt 转移到新 host/root。
- 本规格不提出默认选择。N-4 必须由 Owner 单独裁决后，才能把跨主机重建场景纳入确定性验收。

### 4.5 容器与嵌套 Worktree 的 Git/删除边界

`runner_execution_directory` 是物理容器，不是一个可替代所有子资源资格的 Git 仓库身份。必须分别识别容器自身的 Git 状态（若存在）、每个嵌套 `run_worktree` 的独立 Git topology，以及每个对象/目录实际落入哪个物理删除边界。子 Worktree 未独立通过 preservation、hold、identity 和 authorization gates 时，不得因父容器分类而删除；按 V1.3.1 §T 与 V0.3 §4.3，任何无法隔离保留子项的整容器删除均拒绝。

### 4.6 快照有效性与 mutation exclusion（规范性前置）

本规格中的“稳定快照”不是扫描期间连续两次结果相同，也不是仅靠 Git 状态/refs hash 证明。任何 manifest 只有在以下约束同时成立时才可作为后续资格证据：

1. 资源在 provisioning 时已处于 V1.3.1 §J.2 的 Runner-managed per-resource security boundary；历史访问边界无法证明的资源不得追溯认定 eligible。
2. 最终 manifest validation 前关闭 write-admission gate，确认 execution lease 与 exact containment 已关闭，并撤销 execution identity 的写权限；其他用户、会话、服务或共享可写 parent 不得拥有写入能力。
3. Runner 必须证明无受控执行之外的 writer 能持有/取得 writable handle；不得用 best-effort host-wide handle enumeration 替代 provisioning boundary 证明。
4. 在 exclusive resource-generation claim 下重新生成完整 descendant manifest，并与 authorization-bound manifest 比较；任何内容、Git refs/index/topology、文件身份、parent identity、hard-link accounting 或外部引用变化均使快照失效。
5. 从最终 manifest validation 到最后一次删除和验证，资源保持冻结；所有操作基于已验证 root/parent handle 或 descriptor，相对执行、不跟随链接，并逐项重验对象与 parent identity。
6. 删除后验证目标 absence 与 parent identity unchanged，持久化 receipt/tombstone 后才能释放 claim。

若平台无法维持该 mutation-exclusion/freeze 边界，结果必须 Held/NotEligible；不得退化为 scan-then-recursive-delete。上述要求是 V1.3.1 §J.1–J.3 与 §A.2 的既定前提，不因本规格而重新定义，也不代表当前平台已经实现。


## 5. 能力声明模板（逻辑模板，非 wire schema）

每个 Runner/Repository Git adapter 版本必须声明：

| 字段 | 含义 |
|---|---|
| capability_id / version | 稳定能力标识与版本 |
| runner_platform / git_version | 平台与 Git 版本范围 |
| resource_kind | `run_worktree` / `runner_execution_directory` |
| dimensions | `run_worktree` 的 S1–S7 每项：Covered / DeclaredUnsupported / Unknown；`runner_execution_directory` 容器根自身可逐项声明 Covered / DeclaredUnsupported / Unknown / NotApplicable（NotApplicable 必须有正向证据证明容器根不是 Git repository，且其所有嵌套 Worktree 已独立登记并执行完整 S1–S7） |
| evidence_method | 权威来源、扫描方法、可观察证据类型 |
| topology_model | standalone / linked / nested / shared object store / alternates 等识别能力 |
| deletion_boundary_model | 可证明的物理删除边界及边界外共享对象保护能力 |
| failure_mapping | 不可访问、命令失败、对象损坏、权限拒绝、拓扑冲突、扫描中变化等如何降级 |
| freshness / mutation_detection | 快照时间、版本/状态令牌及变化检测策略 |
| limitations | 明确不支持项及适用平台/版本 |
| source_provenance | 实现仓库、commit、文件/blob、测试证据 |

能力声明不能只给一个总的 “Git supported” 布尔值。每个维度必须独立声明，且声明的支持范围必须与平台/Git 版本相绑定。`NotApplicable` 不是 `DeclaredUnsupported` 的同义词：只有容器自身经正向检查确认没有 Git repository 时，容器根维度才可标记 NotApplicable；无法访问、无法确定或子 Worktree 未完整登记均为 Unknown/Held。容器内每个嵌套 Worktree 仍必须独立满足 S1–S7，不能继承容器根的 NotApplicable。

## 6. Fail-closed 结果映射

| 失败形态 | 最低结果 | 后续处理 |
|---|---|---|
| Git 命令失败、超时、权限拒绝 | Held / Retain | 记录错误和无法检查的维度；不得使用部分结果 |
| 文件/对象不可访问或损坏 | Held / Retain | 进入 NeedsHuman 或只读 reconciliation |
| stash/reflog/dangling 内容未覆盖 | Held / Retain | 声明 Unsupported 或补足能力；不得以 clean status 替代 |
| merge/rebase/cherry-pick/revert/bisect 进行中 | Held / Retain | 人工解决后重新完整盘点 |
| linked-worktree/common-dir/alternates 拓扑不清 | Held / Retain | 只读核查拓扑；不得删除任何共享对象 |
| 盘点过程中 refs、index、worktree 或文件树变化 | SnapshotInvalid / Held | 丢弃快照并重试；重复变化则 NeedsHuman |
| 声明版本不匹配或证据过期 | Held / Retain | 使用兼容且经验证的能力重新盘点 |
| 外部共享对象或缓存归属不明 | Held / Retain | 保持在 V1 清理范围之外 |

任何错误恢复、重试或 reconciliation 均不得自动触发删除。reconciliation 只能只读检查并产生新的资格证据。

## 7. 验收场景映射

| 来源场景 | 规格验收重点 | 预期结果 |
|---|---|---|
| DEV-REVIEW-023 #56 | stash entry / stash reflog 存在，即使工作树 clean | 内容被识别并保留；未覆盖则 Held |
| #57 | reflog-only / dangling commit 或 object 不在当前 refs 下 | 识别或声明 Unsupported 并 Held |
| #58 | merge/rebase/cherry-pick/revert/bisect 进行中 | Held / NeedsHuman |
| #59 | linked Worktree、per-worktree admin metadata、common dir 和 shared object store 拓扑 | 证明删除边界；共享数据不得被目标清理删除 |
| #61 | 盘点期间 Git 状态或对象关系变化 | 快照失效，不可用于授权 |
| #64–66 | Windows/Linux 路径、权限、链接与文件系统差异相关的保留输入 | 本规格只定义逻辑失败结果；平台探针和变更测试仍需独立授权 |

本阶段只定义场景和可观察结果，不执行任何平台探针、真实工作区 Git 操作或文件系统变更测试。

## 8. 与 WS-1 / WS-2 的接口约束

- 输入必须绑定 canonical resource tuple（`resource_id`, `resource_generation`）、`owner_generation`、Runner/Computer assignment incarnation 与精确 Git `worktree_id`；path/branch 不是身份。所有 preservation evidence、manifest、能力声明适用性与后续资格消费必须保留该 assignment generation 关联；owner_generation 变化后不得静默复用旧 assignment 下的证据，必须按权威状态重新验证或重新盘点。
- 输出是资源级 preservation evidence / manifest completeness result，供 AI-PM 资格门消费；Git adapter 不决定清理授权。
- `Unknown`、`DeclaredUnsupported`、snapshot invalid、topology overlap 或 stale evidence 均不能被转换成 Eligible。
- WS-2 的 SEM release-completion evidence 是另一独立资格门；Git 内容证明不能替代释放完成证明，反之亦然。
- 父容器/子 Worktree 遵守 V0.3 §4.3 的独立资格与 overlap fencing；manifest 不能绕过独立资源授权。

## 9. 本规格明确不决定的事项

- manifest 的 wire serialization、canonical encoding、digest/hash 算法（R-9 protocol-freeze gate）；
- AI-PM 数据库表、索引、API/endpoint、迁移及事务实现；
- 具体 Git 命令组合、底层库选择和平台特定实现细节；
- Windows/Linux mutation exclusion、handle/descriptor non-escape 等 R-2 平台能力；
- repository caches/mirrors 的清理策略；
- 物理清理、保留期限或自动删除策略。

上述事项必须在各自设计/平台能力门完成后另行审查和授权。

## 10. 后续验收与授权门

- AC-1：V1.3.1 §S 七维度逐项有明确状态声明（Covered / DeclaredUnsupported / Unknown），无静默缺口；仅 Covered 且满足其余门槛的维度可支持清理资格。
- AC-2：Unknown/unsupported/inaccessible/changing 状态均映射为 Held/Retain。
- AC-3：每个验收场景有明确输入、可观察证据和预期结果。
- AC-4：linked-worktree/common-dir/object database/refs/reflogs/alternates 与删除边界关系可审计。
- AC-5：所有实现事实引用精确 commit/blob；规格性结论与实现事实分离。
- AC-6：独立复核 PASS。
- AC-7：Owner 对精确规格 blob 作出 ACCEPT / ACCEPT WITH CHANGES。
- AC-8：实现、API/Schema、迁移、测试、平台探针和物理清理各自仍须单独授权；本规格不产生任何此类授权。

## 11. 证据局限

本规格 V0.2 基于 DEV-TASK-061 R-1 定向调查、V1.3.1/V0.3 已确认契约及 2026-12-14 协调方对抗性预审编写。AI-PM 当前 Git adapter 的零覆盖结论仅适用于报告列明的仓库、分支、commit、文件和扫描范围；规格不把未检查路径推断为不存在。本文为 Proposed 设计，不代表任何能力已实现或通过测试。


## 12. V0.2 预审处置与未决门

- 原 V0.1 的 S1–S7 编号与 V1.3.1 §S 原始七项不严格对应；V0.2 已恢复逐项映射，尤其将 nested repositories/submodules/LFS 固定映射至原始 S.2，将 local commits/remote divergence 固定映射至 S.3。
- shared object database、common Git directory、refs/reflogs、alternates 作为 S.7 拓扑及删除边界的交叉证明保留，不再与 submodule/LFS 混为一个原始维度。
- 快照稳定性必须满足 V1.3.1 §J.2–J.3 mutation exclusion/freeze 和 §A.2 最终 manifest revalidation；仅在扫描期间观察无变化不构成安全证明。
- N-4 跨主机 Worktree identity 仍为 `OWNER_DECISION_REQUIRED`；本规格不作默认选择。
- DEV-TASK-061 的核查基线统一为 `ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`，`workspace.rs@c978a05a91da`；不得再把 `515e2d1c` 写作本次报告实际核查 HEAD。
- 本轮为协调方预审，不是 DEV-REVIEW 独立审查。独立审查者必须审查 V0.2 精确 blob，并检查七维度原文映射、mutation-exclusion、容器/子资源边界与 N-4 未决状态。
- 本规格不选择具体 Git 命令/库、manifest encoding/digest、API/Schema、平台探针或物理清理实现；Owner 对精确 V0.2 blob 的确认仍待完成。


## 13. V0.3 — 状态验收一致性与 R-16 平台追踪（Proposed）

本节响应协调方对抗性预审 WS5-R1～R2。V0.2 历史原文保留；本节仅补齐能力状态验收一致性和 R-16 的追踪边界，不选择 Git 命令、库、平台实现或探针。

### 13.1 能力状态与验收判定统一

每个适用维度必须且只能声明以下一种状态：

- `Covered`：有权威盘点来源、可验证证据、失败语义和对应验收场景；只有该状态可能作为资格证据，但仍须通过 mutation-exclusion、manifest 完整性、identity、hold 和其他独立资格门。
- `DeclaredUnsupported`：明确声明该维度不受当前 adapter/platform/version 支持，并记录受影响范围；结果必须 Held / NotEligible / Retain。
- `Unknown`：未检查、证据缺失、证据过期、拓扑无法解析、扫描不完整或状态无法确定；结果必须 Held / NotEligible / Retain。

`DeclaredUnsupported` 与 `Unknown` 不得被归并为 Covered，也不得通过其他维度的 Covered 状态抵消。任一必需维度不是 Covered，整个资源不得进入自动清理资格。该规则适用于 run_worktree 的 S1–S7，也适用于 runner_execution_directory 容器根的各项适用维度；NotApplicable 仍仅按 §5 的正向证明条件使用，不是第四种能力状态。

### 13.2 AC-1～AC-2 的可验证验收定义

- **AC-1（修订）**：每个资源类型的每个必需维度均存在且仅存在一个状态声明；run_worktree 必须覆盖 S1–S7；runner_execution_directory 容器根逐项声明 Covered / DeclaredUnsupported / Unknown / 经正向证据证明的 NotApplicable。缺项、重复、未知枚举值均判失败。DeclaredUnsupported/Unknown 不得通过资格门。
- **AC-2（细化）**：Unknown、DeclaredUnsupported、inaccessible、changing、stale、unsupported object type、topology overlap 未解决等状态均映射 Held / NotEligible / Retain；不得以部分覆盖、其他维度的覆盖或人工审批绕过技术安全未知。
- **AC-3～AC-8**：保持 V0.2 原义，不因本节而放宽。

### 13.3 DEV-REVIEW-023 R-16 平台边界追踪

R-16 的平台特殊情况必须在后续平台能力规格与测试矩阵中逐项追踪；本 Git preservation 逻辑规格不把它们声明为已覆盖，也不选择具体实现：

**Windows：**
- 8.3 short-name/path alias；
- NTFS alternate data streams（ADS）；
- trailing dots/spaces 与 Win32/NT namespace 差异；
- reserved device names；
- case-folding / case-insensitive alias；
- reparse points、junction 与其他路径重解析对象的交互。

**Linux：**
- `openat2` 的可用性、所需 resolution constraints 与最低内核能力；
- 目标文件系统是否属于已验证范围；NFS/network filesystem 不得默认纳入；
- mount/bind-mount 边界及 descriptor-relative 操作能力。

上述项目均属于平台能力证据门。未有精确平台/内核/文件系统范围和可重复验收证据前，对相关安全属性必须声明 Unknown 或 DeclaredUnsupported，并保持 Held / NotEligible / Retain。后续平台规格可以增加子项，但必须保留与 DEV-REVIEW-023 R-16 的可追踪映射。

### 13.4 V0.3 未决与禁止推断

- 本节不授权 Windows/Linux 平台探针、文件系统变更测试或主机操作；R-2 仍未授权。
- 不指定 Git 命令/库、manifest serialization/digest、API/Schema、数据库迁移或物理清理。
- 不改变 N-4 的 OWNER_DECISION_REQUIRED 状态。
- V0.3 为 Proposed，须对精确 blob 独立复核并由 Owner 单独 ACCEPT / ACCEPT WITH CHANGES。


## 14. V0.4 — R-16 子项状态矩阵与 Owner-generation 证据绑定（Proposed）

本节响应协调方对抗性预审 WS5-R3～R5。V0.3 历史原文保留；本节补齐 R-16 平台子项的逐项可审计状态，以及 preservation evidence 与 owner assignment generation 的关联，不授权平台探针或实现。

### 14.1 R-16 平台子能力清单

R-16 不得只以一个笼统的“Windows supported”或“Linux supported”结论记录。每个受支持的 OS / kernel / filesystem / mount 范围，必须对适用的子项逐项声明能力状态，并提供证据引用与验收场景。

**Windows 子项：**

| 子项 ID | 必须追踪的能力/边界 | 最低证据要求 |
|---|---|---|
| WIN-R16-01 | 8.3 short-name alias 与长短路径身份等价/冲突处理 | 精确 OS/build、卷文件系统、规范化/身份验证行为及拒绝场景 |
| WIN-R16-02 | NTFS alternate data streams（ADS） | ADS 盘点/保留或明确拒绝的证据；不能只盘点默认 data stream |
| WIN-R16-03 | trailing dots/spaces 与 Win32 / NT namespace 差异 | 路径解析边界、别名冲突与身份拒绝场景 |
| WIN-R16-04 | reserved device names | 名称解析、拒绝与不会越出目标边界的证据 |
| WIN-R16-05 | case-folding / case-insensitive alias collisions | 大小写别名、目录项冲突及稳定身份验证证据 |
| WIN-R16-06 | reparse points、junctions 与其他 reparse tag | 不跟随/拒绝策略、对象身份与物理边界证明 |
| WIN-R16-07 | `\\?\` extended-length / NT path namespace normalization | namespace 识别、规范化一致性、别名绕过拒绝证据 |
| WIN-R16-08 | NTFS 与 ReFS capability distinction | 精确 filesystem profile；不得将 NTFS 的 hard-link/link-count 假设套用于 ReFS |
| WIN-R16-09 | hard-link / link-count assumptions | 按文件系统声明支持范围、计数稳定性及外部链接风险；未证明则 Unknown/DeclaredUnsupported |

**Linux 子项：**

| 子项 ID | 必须追踪的能力/边界 | 最低证据要求 |
|---|---|---|
| LNX-R16-01 | `openat2` availability 与 kernel floor | 精确最低/实际 kernel 版本、系统调用可用性及不支持时拒绝行为 |
| LNX-R16-02 | `RESOLVE_NO_XDEV` | 规格声明是否强制使用、边界含义与验收证据 |
| LNX-R16-03 | `RESOLVE_NO_SYMLINKS` | 规格声明是否强制使用、符号链接拒绝与验收证据 |
| LNX-R16-04 | `RESOLVE_NO_MAGICLINKS` | 规格声明是否强制使用、magic-link 拒绝与验收证据 |
| LNX-R16-05 | openat2 unavailable / required flag unavailable fallback | 不得静默退化；必须明确 fail-closed / DeclaredUnsupported 行为 |
| LNX-R16-06 | filesystem scope 与 NFS/network/distributed filesystem exclusion | 精确 filesystem 类型/版本/挂载参数范围；NFS/network FS 默认不纳入 |
| LNX-R16-07 | mount / bind-mount boundary | mount namespace、跨挂载点行为、边界变化与拒绝证据 |
| LNX-R16-08 | descriptor-relative no-follow inventory / mutation boundary | descriptor 生命周期、相对操作与不跟随链接的可验证证据 |

上述 Linux flags 是否适用及其组合必须由后续平台能力规格根据 V1.3.1 §Y 选择并论证；本表不自行宣告任何平台已经实现这些 flags。若某项对声明的目标范围必需而无法证明，状态必须为 Unknown 或 DeclaredUnsupported，结果 Held / NotEligible / Retain。

### 14.2 每个 R-16 子项的独立状态与证据模型

每个适用的 `WIN-R16-*` / `LNX-R16-*` 子项必须且只能声明一个状态：

- `Covered`：该精确平台范围内具备可验证能力证据、失败语义和可重复验收场景；
- `DeclaredUnsupported`：明确不支持，并记录被排除的 OS/kernel/filesystem/mount 范围；结果 Held / NotEligible / Retain；
- `Unknown`：未评估、证据缺失/过期、平台身份不明或测试/证据范围不匹配；结果 Held / NotEligible / Retain；
- `NotApplicable`：仅在有正向证据证明该子项对所声明资源/平台确实不适用时允许；不得用于规避必需的 R-16 项。

每项状态记录至少包括：子项 ID、状态、OS/build 或 kernel、filesystem/type/version、mount/storage profile（适用时）、实现/能力声明来源、证据 commit/blob 或 artifact 引用、验收场景 ID、证据时间/版本范围、限制与失败映射。缺少任何必需字段时按 Unknown 处理。

能力声明必须同时保留 S1–S7 主维度状态与 R-16 子项状态。S1–S7 的 Covered 不得推导 R-16 子项 Covered；某平台的总体 Covered 也不得抵消任一必需子项的 Unknown/DeclaredUnsupported。对一个资源声明自动清理资格前，必须证明该资源实际 OS、filesystem 和 mount profile 落在所有必需子项的 Covered 范围内。

### 14.3 Owner-generation 与 preservation evidence 身份绑定

1. 每份 preservation manifest、Git topology snapshot、capability applicability result、revalidation result 与最终 preservation evidence，必须绑定 exact `resource_id` + `resource_generation` + `owner_generation`，并保留对应 Runner/Computer incarnation 与 Git `worktree_id`（适用时）。
2. `owner_generation` 表示 AI-PM ownership / Runner / Computer assignment epoch；它与 `resource_generation`、cleanup fencing token、SEM binding epoch、Runner journal sequence 是不同身份域，不得互相替代。
3. owner assignment generation 变化后，旧 assignment 下的证据不得被静默视为当前 assignment 的新鲜证据。必须由权威方验证该资源及其 materialization continuity，并重新确认能力适用性/证据新鲜度；无法证明则 Unknown / Held / NotEligible / Retain。
4. 证据存储可引用历史快照，但消费资格门必须检查其绑定的 owner_generation 与当前权威 assignment 一致；不一致即拒绝自动清理资格。
5. 本条不决定跨主机 Worktree identity N-4；N-4 仍为 OWNER_DECISION_REQUIRED。不得以 owner_generation 连续性推断 Git `worktree_id` 连续性，反之亦然。

### 14.4 验收标准补充

- **AC-9 — R-16 子项完整性：** 对声明支持的每个 Windows/Linux 平台范围，所有适用 R-16 子项均有且仅有一个状态；任何必需子项为 Unknown/DeclaredUnsupported，或证据不匹配实际 OS/kernel/filesystem/mount profile，整体结果 Held / NotEligible / Retain。
- **AC-10 — Owner-generation 绑定：** preservation evidence/manifest 与当前权威 `resource_id`、`resource_generation`、`owner_generation` 和适用的 Runner/Computer incarnation 一致；任何 generation 缺失、冲突或陈旧均拒绝资格。
- **AC-11 — 不得推导：** S1–S7 主维度 Covered 不自动使 R-16 子项 Covered；OS 级支持声明不覆盖不同 filesystem/mount profile；owner_generation 不替代 worktree_id 或 resource_generation。
- AC-1～AC-8 保持原义；新增 AC 不授权实现、测试执行或平台探针。

### 14.5 V0.4 未决与禁止推断

- 本节只定义平台能力规格必须追踪的子项与证据粒度，不声称 Windows/Linux 当前具备任何一项能力。
- R-2 平台探针、主机操作、filesystem mutation tests 仍未授权。
- V1.3.1 §Y 的平台安全要求保持不变；本节不降低或替换 mutation-exclusion、handle/descriptor non-escape、manifest freeze 或 deletion-boundary gate。
- N-4 跨主机 Worktree identity 仍为 OWNER_DECISION_REQUIRED。
- V0.4 为 Proposed，须对精确 blob 独立复核并由 Owner 单独 ACCEPT / ACCEPT WITH CHANGES。
