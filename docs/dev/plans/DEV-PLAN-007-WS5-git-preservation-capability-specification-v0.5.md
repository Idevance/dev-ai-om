# DEV-PLAN-007 — WS-5 Git 保留能力规格 V0.5

- Date: 2026-12-14
- Supersedes: V0.4（历史原文与 blob 保留：[v0.4 文件](./DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.4.md)，exact blob `82cff0e241c2ad1ac27c97c9781926ea17921abb`）
- Revision: DEV-REVIEW-029 独立审查整改版。本文以 V0.4 为完整基础：V0.1–V0.4 历史原文与 blob 保留、不覆盖历史；对独立审查点位的条款做**带"（V0.5 修订）"标注的有界原文修改**，并新增 §15 汇总整改对照与唯一有效的未决门清单。V0.4 原文以其历史 blob 为准
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)（WS-5 / [DEV-TASK-061](../tasks/DEV-TASK-061-ws5-content-inventory-git-preservation.md)）
- Status: **Proposed · V0.5 有界修订候选（当前唯一审查目标）· DEV-REVIEW-029 独立审查整改已落稿 · 待独立复核与 Owner 精确 blob 确认 · 非实现授权 · 未协议冻结**
- Authorization: Owner 2026-12-13 在审查 WS-5 有界准备交付后，授权继续进行 Git 保留能力规格、能力声明模板和验收场景映射的文档工作；只读取证可用于核对现有源码。不得修改实现仓库代码/API/Schema，不得执行会改变真实文件系统的测试/探针。**V0.5 按 [DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（exact blob `c148b9757d3a30117ca2bd7a04d3dca9c6a6c0e9`；WS-5 判定 CHANGES_REQUIRED：P1 2 / P2 5 / P3 2）整改 WS5-F1～F9 与 CD-F2**：封堵容器根 `NotApplicable` 绕过、补全 S1–S7 linked-worktree/Git 数据保留盲区、扩展 R-16 平台矩阵并封堵其 `NotApplicable` 绕过、收紧 `owner_generation` 证据契约、勘正验收场景编号、同步 §5 模板与 §14 字段、非词法物理重叠判定，并更正 N-4 争议标的
- Governing baseline: DEV-TASK-014 V1.3.1 Owner-approved exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`（当前副本 blob `f96b8b4f…`）§S / §4.1 gate 6；WS-0 unified logical contract V0.2 with conditions C-1…C-5 as implemented by V0.3 exact blob `e16dd37631edfba260c337c097b78c73672a7025`; DEV-REVIEW-023 R-1.
- Evidence baseline: `Idevance/ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`; `apps/ai-pm-runner/src/workspace.rs@c978a05a91da`. 该基线（与 R-1 调查报告核对的 `ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9` 一致；`workspace.rs@c978a05a91da` blob 未变）的 R-1 只读取证见 [DEV-TASK-061 调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)。
- Companion source investigation: [WS-5 R-1 Git 保留证据调查报告](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md)（报告仅证明已检查路径的现状，不代表规格已实现）。
- Review input: [DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（exact blob `c148b9757d3a30117ca2bd7a04d3dca9c6a6c0e9`）

## 1. 目的与适用范围

定义 Run Worktrees 与 Runner execution directories 在清理资格评估前必须具备的 Git 内容保留证据，使每个资源的 Git 内容、内部状态、Worktree 拓扑和删除边界均可审计。能力声明必须明确区分：

- **Covered**：有权威盘点来源、可验证证据和对应验收场景；
- **DeclaredUnsupported**：明确列出不支持的维度及其影响，结果必须 retain；
- **Unknown**：未检查、证据缺失、拓扑无法解析或声明过期，结果必须 retain。

**术语统一（V0.5 修订，WS5-F8）**：以上三者是**三值能力状态**（capability status）。`NotApplicable` 不是第四种能力状态，而是一种**受限的正向适用性判定**（applicability determination）：仅对明文允许的维度/子项，在满足全部正向不可触发证明条件时才可声明，用于把该维度排除出适用集合；它不产生任何覆盖证据，也不得用于规避必需的盘点或安全属性（§4.5、§5、§13.1、§14.2 使用完全一致的口径）。

本规格不扩大 V1 清理范围。Repository caches、mirrors 及共享缓存仍明确排除（OR-08 / D14-7）。

## 2. 不可放宽的不变量

1. **Unknown ⇒ Held / NotEligible / Retain**。任何无法访问、无法解析、正在变化或未声明覆盖的内容不得推断为安全。
2. **clean `git status` 不构成完整性证明**。它不能证明 stash、reflog-only/dangling objects、进行中操作或共享 Git 拓扑没有需要保留的内容；不得以普通 `git status` clean 作为任何维度的充分条件。
3. **身份与位置分离**。canonical `resource_id` / `resource_generation` 由 AI-PM 管理；Git `worktree_id`、branch 与 commit lineage 由 Git/Repository capability 证明；路径仅为 locator。
4. **删除边界优先于仓库逻辑边界**。必须识别 Worktree admin dir、common Git dir、object database、refs/reflogs、alternates 及其实际物理位置，并与目标删除边界比较。
5. **共享对象不可因单个 Worktree 清理而被误删**。若 common dir/object database/ref store 位于资源删除边界之外，当前资源的清理不得删除或改写它们；若边界关系不确定，retain。
6. **快照必须稳定**。盘点期间 Git 状态、refs、索引、Worktree topology 或相关文件发生变化，快照无效，必须重新盘点；无法建立稳定快照则 retain。
7. **能力声明不能靠命令存在推断**。声明某维度 Covered 必须给出实现路径、证据字段、失败语义和可观察验收；只调用某个 Git 命令不等于完整覆盖。
8. 本规格只定义逻辑能力和验收，不选定 manifest wire serialization、digest algorithm、数据库表或 API。
9. **（V0.5 新增，WS5-F1）容器根盘点不可豁免**。`runner_execution_directory` 容器根不因其自身不是 Git repository 而免除 S1 全树内容盘点与 S2 的未登记嵌套仓库检测；容器根的 `NotApplicable` 不得传播为任何子资源的 `NotApplicable`；未登记嵌套仓库、未分类用户文件或无法完整盘点 ⇒ 整个容器 Held / Retain（§4.5、§15.2）。

## 3. V1.3.1 §S 七维度覆盖矩阵

下表严格按 V1.3.1 §S 原始七项编号映射。能力实现可以增加子维度，但不得重新编号后丢失来源对应关系。

| V1.3.1 §S 原项 | 本规格映射 | 最低盘点内容 | 必须关联的证据 / 不完整时处置 |
|---|---|---|---|
| S.1 | S1 工作树内容 | tracked、staged、unstaged、untracked、ignored；每个 descendant entry/object identity、文件类型、链接/特殊文件、不可访问项 | 完整内容清单与分类；遗漏、权限错误、扫描中变化或未知类型 ⇒ retain |
| S.2 | S2 嵌套仓库 / submodule / LFS / 外部引用（V0.5 修订，WS5-F2） | nested repositories；**recursive submodules 及其存放在 common dir `.git/modules/<name>` 的物理归属与共享边界**；submodule gitlink commit、独立工作树与 Git directory；LFS pointer 与对应对象/外部存储引用；**external artifact references 及其他 delivery 引用（V1.3.1 §S.2 原文项，V0.4 遗漏）**；**未登记嵌套仓库检测（全树扫描发现任何未登记 `.git`/Worktree/submodule）** | 逐个记录仓库身份、gitlink/commit、对象与外部依赖；不能证明子仓库或 LFS 对象保留 ⇒ retain；发现未登记嵌套仓库或未分类内容 ⇒ 整容器 Held（§4.5） |
| S.3 | S3 本地提交与远端差异（V0.5 修订，WS5-F2） | local commits not proven exported/pushed、remote divergence、base commit、HEAD/branch lineage；**unpushed local tags（`refs/tags/*`）、`refs/notes/*`、`refs/replace/*` 与 custom refs**。**`proven exported/pushed` 权威判定标准：不得仅凭可能过期的本地 remote-tracking refs（`refs/remotes/*`）推断已推送；须对照权威远端或已验证导出/Delivery 持久化记录证明；无法验证 ⇒ Unknown ⇒ retain** | 精确 commit/ref/upstream 快照；无法解析远端或证明提交/refs 已导出 ⇒ retain |
| S.4 | S4 Stash（V0.5 修订，WS5-F2） | stash entries、`refs/stash` 与 stash reflog；**linked worktree 共享 common dir 的 `refs/stash`/stash reflog 归属与保护：归属不可区分时保守 Held；单个 worktree 的清理动作不得修改/删除共享 `refs/stash`；禁止把无法归属的 stash 静默视为已保存** | 每个 entry/reflog 引用及其对象可解析并进入保留判定；任一不可访问/无法解释/归属不明 ⇒ retain |
| S.5 | S5 Reflog-only / dangling（V0.5 修订，WS5-F2） | reflog-only commits/objects、ordinary refs 不可达的 dangling/unreachable objects；**每个 linked worktree 的 per-worktree `logs/HEAD` 与 per-worktree reflogs；detached HEAD 提交的保留判定——删除 per-worktree admin metadata 前，必须先证明该 worktree 的 per-worktree `HEAD`、`refs/worktree/*`、`logs/HEAD` 与相关 reflogs 中不存在未导出/未保留提交；无法证明 ⇒ Held / Retain**（detached HEAD 提交在 `reset --hard` 后唯一引用常为 per-worktree `logs/HEAD`，删除 admin metadata 会在后续 `git gc` 中静默销毁） | 证明扫描覆盖实际 object database 与所有相关 reflog namespace（含 per-worktree namespace）；未覆盖 ⇒ Unknown / retain |
| S.6 | S6 进行中的 Git 操作（V0.5 修订，WS5-F2） | merge、rebase、cherry-pick、revert、bisect 等进行中状态；**`git am`（`rebase-apply`）与 sequencer（多提交 cherry-pick/revert）状态；worktree locked 状态（`.git/worktrees/<id>/locked` 显式保留锁）；任何 `*.lock` 文件（`index.lock`、`HEAD.lock` 等并发写入/崩溃残留锁）**；锁/临时元数据与冲突索引 | 明确操作状态与关联 admin metadata；检测到进行中操作、locked 状态、锁残留或状态不明 ⇒ retain / NeedsHuman |
| S.7 | S7 Linked-worktree 管理与真实拓扑（V0.5 修订，WS5-F2） | linked-worktree admin metadata、per-worktree refs/reflogs、common Git directory、shared object database、refs/reflog 实际位置、alternates 及其与物理删除边界的关系；**common dir 位于删除边界内且存在任何外部 linked worktree 或 alternates 引用 ⇒ 强制 Held；删除边界内的 Git 对象/refs/reflogs/stash 必须先有明确的保留/导出证明，并记录必需的 admin-metadata tombstones（V1.3.1 §Z #59 后半句）；禁止仅凭 Git 路径或分支名判断拓扑安全** | 逐项证明拓扑与物理位置；共享对象、引用或 admin metadata 的边界不清 ⇒ retain |

**跨维度强制展开项：** common Git directory、shared object database、refs/reflogs、alternates 的位置/所有权/物理删除边界必须在 §4 单独记录；它们是 S.7 的必需拓扑证明，不是把原始 S.2 或 S.3 内容移出覆盖范围的理由。submodule/LFS 必须留在原始 S.2 映射，不得只作为"扩展内容"附注。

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
- **（V0.5 修订，WS5-F2）删除/移除 per-worktree admin metadata 前，必须先证明该 worktree 的 per-worktree `HEAD`、`refs/worktree/*`、`logs/HEAD` 与 per-worktree reflogs 无未导出提交（S5 判定）；无法证明 ⇒ Held / Retain。**
- **（V0.5 修订，WS5-F2）linked worktree 共享 common dir 的 `refs/stash`：归属不可区分 ⇒ 保守 Held；单个 worktree 清理不得修改/删除共享 `refs/stash`；不得静默视为已保存。**
- **（V0.5 修订，WS5-F2）若目标资源是 main worktree（common Git dir 位于其物理删除边界内）且存在任何外部 linked worktree 或 alternates 引用它 ⇒ 强制 Held，拒绝清理；无外部引用时，边界内全部 Git 对象/refs/reflogs/stash 必须先证明导出或人工处置，并记录必需的 admin-metadata tombstones（V1.3.1 §Z #59）。**
- 若多个资源的删除边界物理重叠，遵守 V0.3 §4.3 的 overlap reservation/claim 互斥规则。**（V0.5 修订，WS5-F5/F7）物理上呈祖先/后代（含非词法指向，§4.3）关系的两个资源，不得同时持有 non-terminal cleanup reservation 或 local claim；冲突请求拒绝或排队；timeout 或 lease expiry 不解除互斥（V1.3.1 §T）。**
- 若某个嵌套 Worktree 未独立完成资格评估，父目录不能通过一个聚合 manifest 绕过子 Worktree 的独立授权。
- shared object database、alternate object store 或 refs/reflogs 的归属/边界无法确定时，整个相关资源 Held。

### 4.3 删除范围证明

manifest 必须把"被盘点对象"与"将被删除的物理范围"分开表示。只有能够证明删除边界内所有内容均被分类、边界外共享数据不会被删除/修改、且不存在未登记的嵌套/链接路径时，才可进入后续清理资格评估。此处不规定具体序列化格式或 digest 算法（DEV-REVIEW-023 R-9 冻结门）。

**物理重叠与物理身份判定（V0.5 修订，WS5-F7）**：物理删除边界与资源间物理重叠的判定必须基于**已验证的卷/设备 + 文件系统对象身份**（Windows：Volume + File ID；Linux：`st_dev` + `st_ino`）、**挂载拓扑**（bind mount、Windows junction / volume mount point、symlink）以及**解析后的 Git 实际物理目标**（`.git` 文件的 `gitdir:` 指向、common dir、`.git/modules/<name>`、`objects/info/alternates`）——不得仅凭路径字符串前缀/词法比较判定（V1.3.1 §T：not inferred solely from path strings）。**fail-closed：物理身份或挂载拓扑无法确认时，按物理重叠处理，强制互斥 / Held；不得在身份未证实时并发签发清理预留。**

### 4.4 跨主机资源身份未决项（N-4）（V0.5 修订，CD-F2——更正争议标的）

> **V0.5 修订（CD-F2）**：V0.4 本节把 DEV-REVIEW-026 N-4 的争议标的误写为 Git `worktree_id` 的选择。N-4 的真实议题是 **AI-PM `resource_id` / `resource_generation` 的选择**（OR-01 身份域），与 Git `worktree_id` 无关；本节按 DEV-REVIEW-026 §5 N-4、DEV-REVIEW-027 §8 与 V0.3 §3.3 原文更正，术语逐字对齐。

DEV-REVIEW-026 N-4 尚未获得 Owner 裁决：同一 attempt 内把同一逻辑 Worktree 身份重建到另一主机时，AI-PM 究竟按 V0.3 §3.3 L126（跨主机规则）分配**全新 `resource_id`**（并初始化 `resource_generation`），还是按 V0.3 §3.3 L125（C-3 判别标准）沿用**原 `resource_id` 并推进 `resource_generation`**，仍为 `OWNER_DECISION_REQUIRED`；本规格不作默认选择，不得自行选择跨主机重建时的 resource identity 策略。

因此：
- 规格必须分别记录 canonical AI-PM `resource_id/resource_generation`、Git/Repository authority 的 `worktree_id`、host/Runner incarnation、Git common-dir/object-store identity 与物理 root identity；`resource_id` 与 `worktree_id` 属不同权威域，不得混用（OR-01）。
- 仅凭内容、commit、路径、branch、common Git directory 相同，不足以证明跨主机仍是同一 `worktree_id`；不得仅凭内容、路径、分支推断跨主机 worktree identity continuity。
- continuity 无法证明时，标记 `OWNER_DECISION_REQUIRED` + Held/NotEligible；不得把旧 authorization、manifest 或 cleanup receipt 转移到新 host/root。
- N-4 必须由 Owner 单独裁决后，才能把跨主机重建场景纳入确定性验收。

### 4.5 容器与嵌套 Worktree 的 Git/删除边界（V0.5 修订，WS5-F1）

`runner_execution_directory` 是物理容器，不是一个可替代所有子资源资格的 Git 仓库身份。必须分别识别容器自身的 Git 状态（若存在）、每个嵌套 `run_worktree` 的独立 Git topology，以及每个对象/目录实际落入哪个物理删除边界。子 Worktree 未独立通过 preservation、hold、identity 和 authorization gates 时，不得因父容器分类而删除；按 V1.3.1 §T 与 V0.3 §4.3，任何无法隔离保留子项的整容器删除均拒绝。

**容器根盘点强制规则（V0.5 新增，WS5-F1）**：

1. 容器根**不能**因为自身不是 Git repository，就跳过 S1 工作树内容盘点；S1 必须对容器全树（每个 descendant）执行完整内容清单与分类。
2. 容器根**不能**跳过 S2 的嵌套仓库与未登记 repository 检测；必须递归识别已登记 Worktree、未登记 Git repository、submodule、LFS 及其他用户文件/外部引用。
3. 因此对 `runner_execution_directory`：**S1 与 S2 的"未登记嵌套仓库检测"部分永不可标记 `NotApplicable`，必须达到 `Covered`**；容器根的 `NotApplicable` **不得传播**为任何子资源的 `NotApplicable`。
4. 仅纯 Git-repo 自身状态维度（S3/S4/S5/S6/S7，以及 S2 中依赖容器根自身作为 Git repo 的 `.gitmodules`/LFS 声明部分）允许在**三项正向联合证据**同时成立时标记 `NotApplicable`：(a) 容器根自身经正向检查确认无 `.git` 目录/文件；(b) 完整容器 descendant 清单（S1）证明不存在任何未登记的嵌套 Git 仓库/Worktree；(c) 每个已登记嵌套 Worktree 均独立完成 S1–S7 与资格评估。
5. **未登记嵌套仓库、未分类用户文件或无法完整盘点 ⇒ 整个容器 Held / Retain**；每个嵌套 Worktree 仍需独立 eligibility 与 preservation proof；**dirty（或 held）child 阻止整个 container 的清理**（V1.3.1 §Z #61 / D13-4）。

反例与验收条件（规范）：容器根自身无 `.git`（正向检查通过），但容器内存在未向 AI-PM 登记的 `git init` 目录或普通用户文件（如 `notes.txt`）⇒ 即使已登记子 Worktree 均 clean，**容器清理必须拒绝（`Held / NotEligible`）**；验收断言容器根 S1 与未登记嵌套仓检测不可标 `NotApplicable`（详见 §15.2）。

### 4.6 快照有效性与 mutation exclusion（规范性前置）

本规格中的"稳定快照"不是扫描期间连续两次结果相同，也不是仅靠 Git 状态/refs hash 证明。任何 manifest 只有在以下约束同时成立时才可作为后续资格证据：

1. 资源在 provisioning 时已处于 V1.3.1 §J.2 的 Runner-managed per-resource security boundary；历史访问边界无法证明的资源不得追溯认定 eligible。
2. 最终 manifest validation 前关闭 write-admission gate，确认 execution lease 与 exact containment 已关闭，并撤销 execution identity 的写权限；其他用户、会话、服务或共享可写 parent 不得拥有写入能力。
3. Runner 必须证明无受控执行之外的 writer 能持有/取得 writable handle；不得用 best-effort host-wide handle enumeration 替代 provisioning boundary 证明。
4. 在 exclusive resource-generation claim 下重新生成完整 descendant manifest，并与 authorization-bound manifest 比较；任何内容、Git refs/index/topology、文件身份、parent identity、hard-link accounting 或外部引用变化均使快照失效。
5. 从最终 manifest validation 到最后一次删除和验证，资源保持冻结；所有操作基于已验证 root/parent handle 或 descriptor，相对执行、不跟随链接，并逐项重验对象与 parent identity。
6. 删除后验证目标 absence 与 parent identity unchanged，持久化 receipt/tombstone 后才能释放 claim。

若平台无法维持该 mutation-exclusion/freeze 边界，结果必须 Held/NotEligible；不得退化为 scan-then-recursive-delete。上述要求是 V1.3.1 §J.1–J.3 与 §A.2 的既定前提，不因本规格而重新定义，也不代表当前平台已经实现。**本前置与 WS-2 的释放完成证据是相互独立的资格门：WS-2 Phase A 的 unbound F5 仅满足 V1.3.1 §4.1 gate 2；本条 (2) 的 exact containment 关闭前置不因 F5 被豁免（DEV-REVIEW-029 CD-F1）——已实际启动的执行必须经 bound F4 携带 exact containment 绑定证明，纯零启动 F5 不得用于豁免任何宿主本地 containment/写排斥检查。**

## 5. 能力声明模板（逻辑模板，非 wire schema）

每个 Runner/Repository Git adapter 版本必须声明。**V0.5 修订（WS5-F6）：模板字段集合是 §13 与 §14.2–14.3 全部必填字段的超集，逐项可核**：

| 字段 | 含义 |
|---|---|
| capability_id / version | 稳定能力标识与版本 |
| runner_platform / git_version | 平台与 Git 版本范围 |
| os_build / kernel_version | **精确 OS build / kernel 版本（V0.5 新增，承 §14.2）** |
| filesystem_type / version | **文件系统类型与版本（V0.5 新增，承 §14.2；NTFS/ReFS/ext4/btrfs/…）** |
| mount_storage_profile | **mount/storage profile（V0.5 新增，承 §14.2；含网络卷/非本地卷声明）** |
| resource_kind | `run_worktree` / `runner_execution_directory` |
| dimensions | `run_worktree` 的 S1–S7 每项：Covered / DeclaredUnsupported / Unknown；`runner_execution_directory` 容器根：**S1 与 S2 的未登记嵌套仓库检测必须为 Covered（永不可 NotApplicable，§4.5）；其余纯 Git-repo 自身维度（S3/S4/S5/S6/S7 及 S2 依赖容器根自身为 Git repo 的部分）可为三值状态，或经 §4.5 三项正向联合证据声明 NotApplicable（V0.5 修订，WS5-F1）** |
| r16_subcapabilities | **逐项 `WIN-R16-*` / `LNX-R16-*` 状态与证据引用表（V0.5 新增，承 §14.2；与 S1–S7 并列、不可互相推导）** |
| assignment_binding | **适用性评估绑定的 `resource_id`、`resource_generation`、`owner_generation` 与 Runner/Computer incarnation（最小元组 `(runner_id, computer_id, boot_id, supervisor_instance_id)`，认证时另外绑定 `runner_key_version`）（V0.5 新增，承 §14.3；CD-F4 统一元组）** |
| evidence_method | 权威来源、扫描方法、可观察证据类型 |
| topology_model | standalone / linked / nested / shared object store / alternates 等识别能力 |
| deletion_boundary_model | 可证明的物理删除边界及边界外共享对象保护能力；**含基于卷/对象身份与挂载/Git 指向的非词法重叠判定能力（§4.3，V0.5）** |
| failure_mapping | 不可访问、命令失败、对象损坏、权限拒绝、拓扑冲突、扫描中变化等如何降级 |
| freshness / mutation_detection | 快照时间、版本/状态令牌及变化检测策略 |
| limitations | 明确不支持项及适用平台/版本 |
| source_provenance | 实现仓库、commit、文件/blob、测试证据 |

能力声明不能只给一个总的 "Git supported" 布尔值。每个维度必须独立声明，且声明的支持范围必须与平台/Git 版本相绑定。`NotApplicable` 不是 `DeclaredUnsupported` 的同义词，也不是第四种能力状态：它只是受限正向适用性判定——只有 §4.5 明文允许的容器根维度在三项正向联合证据下才可标记；无法访问、无法确定、S1/未登记嵌套仓检测、或子 Worktree 未完整登记均不得标 `NotApplicable`（按三值状态处理）。容器内每个嵌套 Worktree 仍必须独立满足 S1–S7，不能继承容器根的 NotApplicable。（V0.5 修订，WS5-F8：与 §13.1/§14.2 术语完全一致）

## 6. Fail-closed 结果映射

| 失败形态 | 最低结果 | 后续处理 |
|---|---|---|
| Git 命令失败、超时、权限拒绝 | Held / Retain | 记录错误和无法检查的维度；不得使用部分结果 |
| 文件/对象不可访问或损坏 | Held / Retain | 进入 NeedsHuman 或只读 reconciliation |
| stash/reflog/dangling 内容未覆盖 | Held / Retain | 声明 Unsupported 或补足能力；不得以 clean status 替代 |
| merge/rebase/cherry-pick/revert/bisect/**`git am`/sequencer/locked/`*.lock`**（V0.5 扩充）进行中或残留 | Held / Retain / NeedsHuman | 人工解决后重新完整盘点 |
| **未登记嵌套仓库、未分类用户文件或容器盘点不完整（V0.5 新增，WS5-F1）** | **Held / Retain（整个容器）** | 补登记/补盘点；容器级分类不得绕过 |
| linked-worktree/common-dir/alternates 拓扑不清；**common dir 位于删除边界内且存在外部引用（V0.5 新增）** | Held / Retain | 只读核查拓扑；不得删除任何共享对象 |
| 盘点过程中 refs、index、worktree 或文件树变化 | SnapshotInvalid / Held | 丢弃快照并重试；重复变化则 NeedsHuman |
| 声明版本不匹配或证据过期；**owner_generation 不一致或旧证据被复用（V0.5 新增，WS5-F4）** | Held / Retain | 使用兼容且经验证的能力重新盘点；新 assignment Runner 重验后签发新证据 |
| 外部共享对象或缓存归属不明 | Held / Retain | 保持在 V1 清理范围之外 |
| **物理身份/挂载拓扑无法确认（V0.5 新增，WS5-F7）** | Held / Retain（按重叠处理） | 强制互斥；身份证实前不并发签发预留 |

任何错误恢复、重试或 reconciliation 均不得自动触发删除。reconciliation 只能只读检查并产生新的资格证据。

## 7. 验收场景映射（V0.5 勘正，WS5-F5）

> **V0.5 修订（WS5-F5）**：V0.4 将"盘点期间 Git 状态或对象关系变化"错引为 `#61`、把平台路径差异行错括 `#65`。逐条对照 DEV-REVIEW-023 §11 与 V1.3.1 §Z 原文勘正如下；每条编号与原文逐字核对。

| 来源场景 | 规格验收重点 | 预期结果 |
|---|---|---|
| V1.3.1 §Z #56 | stash entry / stash reflog 存在，即使工作树 clean | 内容被识别并保留；未覆盖则 Held |
| V1.3.1 §Z #57 | reflog-only / dangling commit 或 object 不在当前 refs 下 | 识别或声明 Unsupported 并 Held |
| V1.3.1 §Z #58 | merge/rebase/cherry-pick/revert/bisect 进行中 | Held / NeedsHuman |
| V1.3.1 §Z #59（完整，含后半句） | linked Worktree、per-worktree admin metadata、common dir 和 shared object store 拓扑；**边界外共享数据在删除后存活并记录 admin-metadata tombstones；边界内 Git 对象/refs 必须先 export/push 并证明保留后方可清理** | 证明删除边界；共享数据不得被目标清理删除；边界内对象缺导出证明 ⇒ 拒绝 |
| V1.3.1 §Z #60（V0.4 遗漏，补齐） | 容器与物理嵌套子 Worktree 的并发 cleanup reservation/claim | 第二个请求被拒绝或排队；无重叠 active claim（祖先/后代互斥，§4.2） |
| V1.3.1 §Z #61（原文；V0.4 误引为"盘点期间变化"） | dirty 或 held 的子 Worktree 位于 execution-directory 容器内 | **整容器清理拒绝；容器分类不得绕过子 Worktree 的 Git/retention gates** |
| V1.3.1 §G #27（"盘点期间树变化"的正确映射；V0.4 误写为 #61） | 盘点遇到不可访问 descendant、挂载边界、链接、硬链接别名或树变化 | 拒绝越界；快照失效不可用于授权 |
| V1.3.1 §Z #64 | Windows 8.3 短名、trailing dot/space、ADS 或路径规范化替换 | 身份校验拒绝 |
| V1.3.1 §Z #66 | NFS/network filesystem 未经证明的 inode/link-count 语义 | 能力排除并直接拒绝 |
| V1.3.1 §Z #65（R-13；V0.4 错误归入平台路径行，单列更正） | AI-PM DB 恢复到 pre-consume 状态而 Runner tombstone/journal 证明已消费 | replay 返回原 receipt；授权不复用、无二次删除（属授权/台账层场景，非 Git adapter 维度；列出以保持映射完整） |
| WS5-F1 新增（本规格） | 容器根不是 Git repo，但存在未登记 `git init` 目录或未分类用户文件 | 整容器清理拒绝（Held / NotEligible）；容器根 S1/未登记嵌套仓检测不可标 NotApplicable |
| WS5-F2 新增（本规格） | linked worktree detached HEAD 提交后 `reset --hard`，提交仅存于 per-worktree `logs/HEAD` | 识别未保留提交并 Held；删除 admin metadata 前必须证明保留 |
| AC-9 新增（本规格，承 §14.4） | R-16 子项非法 `NotApplicable` 声明（如弃用 openat2 即标 LNX-R16-02…04 NotApplicable；ReFS 卷标 ADS NotApplicable；仅凭 8.3 生成禁用标 WIN-R16-01 NotApplicable） | 判验证失败并 Held / NotEligible |
| AC-10 新增（本规格，承 §14.4） | `owner_generation` 变更后复用旧 assignment 证据 | 消费门拒绝；须由新 assignment Runner 本地重验并签发绑定新 `owner_generation` 的新不可变证据 |

本阶段只定义场景和可观察结果，不执行任何平台探针、真实工作区 Git 操作或文件系统变更测试。

## 8. 与 WS-1 / WS-2 的接口约束

- 输入必须绑定 canonical resource tuple（`resource_id`, `resource_generation`）、`owner_generation`、Runner/Computer assignment incarnation 与精确 Git `worktree_id`；path/branch 不是身份。**Runner/Computer incarnation 最小语义元组统一为 `(runner_id, computer_id, boot_id, supervisor_instance_id)`，认证时另外绑定 `runner_key_version`（V0.5 修订，CD-F4）。** 所有 preservation evidence、manifest、能力声明适用性与后续资格消费必须保留该 assignment generation 关联；owner_generation 变化后不得静默复用旧 assignment 下的证据，必须按权威状态重新验证或重新盘点（收紧规则见 §14.3、§15.5）。
- 输出是资源级 preservation evidence / manifest completeness result，供 AI-PM 资格门消费；**Git adapter 只产出 preservation evidence，不决定清理授权——preservation evidence ≠ cleanup authorization**。
- `Unknown`、`DeclaredUnsupported`、snapshot invalid、topology overlap 或 stale evidence 均不能被转换成 Eligible。
- WS-2 的 SEM release-completion evidence 是另一独立资格门；Git 内容证明不能替代释放完成证明，反之亦然。**（V0.5 修订，CD-F1/CD-F3）消费绑定不变量：AI-PM 资格门必须通过权威 `task_run`/`attempt` ↔ `execution_id` ↔ `(resource_id, resource_generation)` 绑定关系，验证与目标资源代际关联的全部 SEM executions 均具备精确有效且无未解决冲突的释放完成投影；同一资源经历多次 execution 时必须验证该资源代际对应的全部 SEM executions，旧 attempt 的释放证明不满足新 attempt；release projection 不得跨 `resource_generation` 复用。WS-2 Phase A 仅满足 V1.3.1 §4.1 gate 2；宿主资源级 gate 3（进程/遏制空）与 §J.2/§J.3 本地安全证据仍独立。**
- 父容器/子 Worktree 遵守 V0.3 §4.3 的独立资格与 overlap fencing；manifest 不能绕过独立资源授权。

## 9. 本规格明确不决定的事项

- manifest 的 wire serialization、canonical encoding、digest/hash 算法（R-9 protocol-freeze gate）；
- AI-PM 数据库表、索引、API/endpoint、迁移及事务实现；
- 具体 Git 命令组合、底层库选择和平台特定实现细节；
- Windows/Linux mutation exclusion、handle/descriptor non-escape 等 R-2 平台能力；**R-2 平台探针仍未授权**；
- repository caches/mirrors 的清理策略（仍排除在 V1 物理清理范围之外）；
- 物理清理、保留期限或自动删除策略。

上述事项必须在各自设计/平台能力门完成后另行审查和授权。

## 10. 后续验收与授权门

> **V0.5 标注（WS5-F9）**：AC-1 的现行定义以 §13.2 修订为准；AC-9/AC-10 的现行定义以 §14.4 修订为准；唯一有效汇总见 §15.10。

- AC-1：V1.3.1 §S 七维度逐项有明确状态声明（Covered / DeclaredUnsupported / Unknown），无静默缺口；仅 Covered 且满足其余门槛的维度可支持清理资格。
- AC-2：Unknown/unsupported/inaccessible/changing 状态均映射为 Held/Retain。
- AC-3：每个验收场景有明确输入、可观察证据和预期结果。
- AC-4：linked-worktree/common-dir/object database/refs/reflogs/alternates 与删除边界关系可审计。
- AC-5：所有实现事实引用精确 commit/blob；规格性结论与实现事实分离。
- AC-6：独立复核 PASS。
- AC-7：Owner 对精确规格 blob 作出 ACCEPT / ACCEPT WITH CHANGES。
- AC-8：实现、API/Schema、迁移、测试、平台探针和物理清理各自仍须单独授权；本规格不产生任何此类授权。

## 11. 证据局限

> **V0.5 标注（WS5-F9）**：V0.4 本节首句自称"本规格 V0.2"，属过期措辞，更正如下；历史 blob 不变。

本规格基于 DEV-TASK-061 R-1 定向调查、V1.3.1/V0.3 已确认契约、2026-12-14 协调方对抗性预审及 **2026-12-14 DEV-REVIEW-029 独立审查整改（V0.5）** 编写。AI-PM 当前 Git adapter 的零覆盖结论仅适用于报告列明的仓库、分支、commit、文件和扫描范围；规格不把未检查路径推断为不存在。本文为 Proposed 设计，不代表任何能力已实现或通过测试；**本规格亦不宣称任何 Windows/Linux 平台能力已实际验证（§14/§15 均为必须追踪的规格要求，非实证结论）**。

## 12. V0.2 预审处置与未决门（历史修订记录）

> **V0.5 标注（WS5-F9）**：本节保留为历史修订记录；其中"独立审查者必须审查 V0.2 精确 blob""Owner 确认 V0.2"等表述仅适用于当期历史版本，当前唯一审查/确认对象是本文 V0.5（§15.10）。

- 原 V0.1 的 S1–S7 编号与 V1.3.1 §S 原始七项不严格对应；V0.2 已恢复逐项映射，尤其将 nested repositories/submodules/LFS 固定映射至原始 S.2，将 local commits/remote divergence 固定映射至 S.3。
- shared object database、common Git directory、refs/reflogs、alternates 作为 S.7 拓扑及删除边界的交叉证明保留，不再与 submodule/LFS 混为一个原始维度。
- 快照稳定性必须满足 V1.3.1 §J.2–J.3 mutation exclusion/freeze 和 §A.2 最终 manifest revalidation；仅在扫描期间观察无变化不构成安全证明。
- N-4 跨主机 Worktree identity 仍为 `OWNER_DECISION_REQUIRED`；本规格不作默认选择。
- DEV-TASK-061 的核查基线统一为 `ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`，`workspace.rs@c978a05a91da`；不得再把 `515e2d1c` 写作本次报告实际核查 HEAD。
- 本轮为协调方预审，不是 DEV-REVIEW 独立审查。独立审查者必须审查 V0.2 精确 blob（历史记录），并检查七维度原文映射、mutation-exclusion、容器/子资源边界与 N-4 未决状态。
- 本规格不选择具体 Git 命令/库、manifest encoding/digest、API/Schema、平台探针或物理清理实现；Owner 对精确 V0.2 blob 的确认仍待完成（历史记录）。

## 13. V0.3 — 状态验收一致性与 R-16 平台追踪（Proposed；部分条款由 §4.5/§14 的 V0.5 修订取代）

本节响应协调方对抗性预审 WS5-R1～R2。V0.2 历史原文保留；本节仅补齐能力状态验收一致性和 R-16 的追踪边界，不选择 Git 命令、库、平台实现或探针。

### 13.1 能力状态与验收判定统一

每个适用维度必须且只能声明以下一种**能力状态**：

- `Covered`：有权威盘点来源、可验证证据、失败语义和对应验收场景；只有该状态可能作为资格证据，但仍须通过 mutation-exclusion、manifest 完整性、identity、hold 和其他独立资格门。
- `DeclaredUnsupported`：明确声明该维度不受当前 adapter/platform/version 支持，并记录受影响范围；结果必须 Held / NotEligible / Retain。
- `Unknown`：未检查、证据缺失、证据过期、拓扑无法解析、扫描不完整或状态无法确定；结果必须 Held / NotEligible / Retain。

`DeclaredUnsupported` 与 `Unknown` 不得被归并为 Covered，也不得通过其他维度的 Covered 状态抵消。任一必需维度不是 Covered，整个资源不得进入自动清理资格。该规则适用于 run_worktree 的 S1–S7，也适用于 runner_execution_directory 容器根的各项适用维度。**`NotApplicable` 不是第四种能力状态（V0.5 修订，WS5-F8——与 §1/§5/§14.2 统一口径）：它是受限正向适用性判定，仅按 §4.5 的正向证明条件使用；对容器根，S1 与 S2 的未登记嵌套仓库检测永不可标 `NotApplicable`。**

### 13.2 AC-1～AC-2 的可验证验收定义

- **AC-1（修订；V0.5 再修订，WS5-F1）**：每个资源类型的每个必需维度均存在且仅存在一个状态声明；run_worktree 必须覆盖 S1–S7；runner_execution_directory 容器根：**S1 与 S2 的未登记嵌套仓库检测必须为 Covered**，其余适用维度逐项声明 Covered / DeclaredUnsupported / Unknown / 经 §4.5 三项正向联合证据证明的 NotApplicable。缺项、重复、未知枚举值、**越权（无正向证据或超出 §4.5 允许集合的）NotApplicable** 均判失败。DeclaredUnsupported/Unknown 不得通过资格门。
- **AC-2（细化）**：Unknown、DeclaredUnsupported、inaccessible、changing、stale、unsupported object type、topology overlap 未解决、**未登记嵌套仓库/未分类内容**等状态均映射 Held / NotEligible / Retain；不得以部分覆盖、其他维度的覆盖或人工审批绕过技术安全未知。
- **AC-3～AC-8**：保持 V0.2 原义，不因本节而放宽。

### 13.3 DEV-REVIEW-023 R-16 平台边界追踪

R-16 的平台特殊情况必须在后续平台能力规格与测试矩阵中逐项追踪；本 Git preservation 逻辑规格不把它们声明为已覆盖，也不选择具体实现：

**Windows：**
- 8.3 short-name/path alias；
- NTFS alternate data streams（ADS）；**（V0.5 修订，WS5-F3：ReFS 3.x+ 同样支持 named streams/ADS，追踪范围必须覆盖两者）**
- trailing dots/spaces 与 Win32/NT namespace 差异；
- reserved device names；
- case-folding / case-insensitive alias；
- reparse points、junction 与其他路径重解析对象的交互。

**Linux：**
- `openat2` 的可用性、所需 resolution constraints 与最低内核能力；**含 `RESOLVE_BENEATH` / `RESOLVE_IN_ROOT` 等 `..` 逃逸防护（V0.5 修订，详见 §14.1 LNX-R16-09）**；
- 目标文件系统是否属于已验证范围；NFS/network filesystem 不得默认纳入；**FUSE、overlayfs、9p/drvfs（WSL2）、virtiofs、CIFS 同样默认排除（V0.5 修订，详见 §14.1 LNX-R16-06）**；
- mount/bind-mount 边界及 descriptor-relative 操作能力。

上述项目均属于平台能力证据门。未有精确平台/内核/文件系统范围和可重复验收证据前，对相关安全属性必须声明 Unknown 或 DeclaredUnsupported，并保持 Held / NotEligible / Retain。后续平台规格可以增加子项，但必须保留与 DEV-REVIEW-023 R-16 的可追踪映射。

### 13.4 V0.3 未决与禁止推断（历史修订记录）

> **V0.5 标注（WS5-F9）**：本节保留为历史修订记录；其中"V0.3 为 Proposed，待独立复核与 Owner 确认"的当期对象是 V0.3，当前唯一对象是 V0.5（§15.10）。

- 本节不授权 Windows/Linux 平台探针、文件系统变更测试或主机操作；R-2 仍未授权。
- 不指定 Git 命令/库、manifest serialization/digest、API/Schema、数据库迁移或物理清理。
- 不改变 N-4 的 OWNER_DECISION_REQUIRED 状态。
- V0.3 为 Proposed，须对精确 blob 独立复核并由 Owner 单独 ACCEPT / ACCEPT WITH CHANGES（历史记录）。

## 14. V0.4 — R-16 子项状态矩阵与 Owner-generation 证据绑定（Proposed；V0.5 修订扩充矩阵并收紧 §14.3）

本节响应协调方对抗性预审 WS5-R3～R5。V0.3 历史原文保留；本节补齐 R-16 平台子项的逐项可审计状态，以及 preservation evidence 与 owner assignment generation 的关联，不授权平台探针或实现。**V0.5 修订（WS5-F3/F4）**：扩充平台子项矩阵、封堵 `NotApplicable` 绕过、收紧 `owner_generation` 变更契约。

### 14.1 R-16 平台子能力清单（V0.5 扩充，WS5-F3）

R-16 不得只以一个笼统的"Windows supported"或"Linux supported"结论记录。每个受支持的 OS / kernel / filesystem / mount 范围，必须对适用的子项逐项声明能力状态，并提供证据引用与验收场景。

**Windows 子项：**

| 子项 ID | 必须追踪的能力/边界 | 最低证据要求 |
|---|---|---|
| WIN-R16-01 | 8.3 short-name alias 与长短路径身份等价/冲突处理；**卷级禁用 8.3 短名生成（`NtfsDisable8dot3NameCreation=1`）不消除历史上已存在的短名，不得仅凭该配置将本项标 NotApplicable（V0.5 修订）** | 精确 OS/build、卷文件系统、规范化/身份验证行为及拒绝场景；含历史短名残存评估 |
| WIN-R16-02 | **NTFS 与 ReFS 的 named streams / alternate data streams（ADS）（V0.5 修订：原名"NTFS alternate data streams"未覆盖 ReFS 3.x+ 同样支持的 named streams，ReFS 卷不得因名称含"NTFS"而标 NotApplicable）** | ADS 盘点/保留或明确拒绝的证据；不能只盘点默认 data stream；覆盖 NTFS 与 ReFS 两种卷 |
| WIN-R16-03 | trailing dots/spaces 与 Win32 / NT namespace 差异 | 路径解析边界、别名冲突与身份拒绝场景 |
| WIN-R16-04 | reserved device names | 名称解析、拒绝与不会越出目标边界的证据 |
| WIN-R16-05 | case-folding / case-insensitive alias collisions；**目录级 `FileCaseSensitiveInfo` 可致同一卷混存大小写敏感/不敏感目录（V0.5 修订补充）** | 大小写别名、目录项冲突及稳定身份验证证据；含目录级混存评估 |
| WIN-R16-06 | reparse points、junctions 与其他 reparse tag | 不跟随/拒绝策略、对象身份与物理边界证明 |
| WIN-R16-07 | `\\?\` extended-length / NT path namespace normalization | namespace 识别、规范化一致性、别名绕过拒绝证据 |
| WIN-R16-08 | NTFS 与 ReFS capability distinction | 精确 filesystem profile；不得将 NTFS 的 hard-link/link-count 假设套用于 ReFS |
| WIN-R16-09 | hard-link / link-count assumptions | 按文件系统声明支持范围、计数稳定性及外部链接风险；未证明则 Unknown/DeclaredUnsupported |
| **WIN-R16-10（V0.5 新增）** | **UNC/SMB/映射网络盘/非本地卷排除** | 网络卷与非本地卷的识别与排除证据；映射盘符伪装本地路径的拒绝场景 |
| **WIN-R16-11（V0.5 新增）** | **handle-relative no-follow 与 volume-boundary traversal rejection（承 V1.3.1 §J.4 Windows 要求）** | 相对句柄操作不跟随链接、拒绝越卷穿越的可验证证据 |

**Linux 子项：**

| 子项 ID | 必须追踪的能力/边界 | 最低证据要求 |
|---|---|---|
| LNX-R16-01 | `openat2` availability 与 kernel floor | 精确最低/实际 kernel 版本、系统调用可用性及不支持时拒绝行为 |
| LNX-R16-02 | `RESOLVE_NO_XDEV` | 规格声明是否强制使用、边界含义与验收证据 |
| LNX-R16-03 | `RESOLVE_NO_SYMLINKS` | 规格声明是否强制使用、符号链接拒绝与验收证据 |
| LNX-R16-04 | `RESOLVE_NO_MAGICLINKS` | 规格声明是否强制使用、magic-link 拒绝与验收证据 |
| **LNX-R16-09（V0.5 新增）** | **`RESOLVE_BENEATH` / `RESOLVE_IN_ROOT`（或等价防 `..` 逃逸证明）** | 若选用 openat2，须声明是否强制使用及验收证据；不选用 openat2 时，`..` 逃逸防护安全属性不可标 NotApplicable，必须由替代原语在同子项或等价强制子项证明 Covered，否则 DeclaredUnsupported/Unknown ⇒ Held |
| LNX-R16-05 | openat2 unavailable / required flag unavailable fallback | 不得静默退化；必须明确 fail-closed / DeclaredUnsupported 行为 |
| LNX-R16-06 | filesystem scope 与排除清单：**NFS/network/distributed filesystem 之外，显式加入 FUSE、overlayfs、9p/drvfs（WSL2）、virtiofs、CIFS 默认排除（V0.5 修订）** | 精确 filesystem 类型/版本/挂载参数范围；排除清单内 FS 默认不纳入 |
| **LNX-R16-10（V0.5 新增）** | **filesystem-specific inode（`st_dev`/`st_ino`）与 hard-link（`st_nlink`）稳定性；含 btrfs subvolume `st_dev` 边界差异（与 WIN-R16-09 对称）** | 按文件系统声明 inode/link-count 稳定性证据与 subvolume 边界评估；未证明则 Unknown/DeclaredUnsupported |
| LNX-R16-07 | mount / bind-mount boundary | mount namespace、跨挂载点行为、边界变化与拒绝证据 |
| LNX-R16-08 | descriptor-relative no-follow inventory / mutation boundary | descriptor 生命周期、相对操作与不跟随链接的可验证证据 |

上述 Linux flags 是否适用及其组合必须由后续平台能力规格根据 V1.3.1 §Y 选择并论证；本表不自行宣告任何平台已经实现这些 flags。若某项对声明的目标范围必需而无法证明，状态必须为 Unknown 或 DeclaredUnsupported，结果 Held / NotEligible / Retain。

### 14.2 每个 R-16 子项的独立状态与证据模型（V0.5 修订，WS5-F3/F8）

每个适用的 `WIN-R16-*` / `LNX-R16-*` 子项必须且只能声明一个结果：

- `Covered`：该精确平台范围内具备可验证能力证据、失败语义和可重复验收场景；
- `DeclaredUnsupported`：明确不支持，并记录被排除的 OS/kernel/filesystem/mount 范围；结果 Held / NotEligible / Retain；
- `Unknown`：未评估、证据缺失/过期、平台身份不明或测试/证据范围不匹配；结果 Held / NotEligible / Retain；
- `NotApplicable`：**不是第四种能力状态，而是受限正向适用性判定（V0.5 修订，WS5-F8——与 §1/§5/§13.1 口径一致）**：仅在有正向证据证明该子项对所声明资源/平台确实不适用时允许；不得用于规避必需的 R-16 项。

**`NotApplicable` 封堵规则（V0.5 新增，WS5-F3）**：

1. **强制基础子项**（安全边界的基础属性）永不可标 `NotApplicable`，必须逐项正向证明 `Covered` 或如实地 `DeclaredUnsupported`/`Unknown`：跨挂载边界（NO_XDEV/LNX-R16-02、LNX-R16-07）、符号链接拒绝（LNX-R16-03、LNX-R16-08）、magic-link 拒绝（LNX-R16-04）、`..` 逃逸防护（LNX-R16-09）、named streams/ADS 盘点（WIN-R16-02）、路径别名/规范化（WIN-R16-01/03/07）、网络/非本地卷排除（WIN-R16-10）、物理身份稳定性（WIN-R16-09、LNX-R16-10）。
2. **不允许通过"不选择 openat2"把其强制安全属性标为 NotApplicable**：若 Linux 规格不选用 `openat2`，`NO_XDEV`/`NO_SYMLINKS`/`NO_MAGICLINKS`/`BENEATH` 对应的安全属性不可标 `NotApplicable`，必须由替代原语在同子项或等价强制子项下证明 `Covered`，否则 `DeclaredUnsupported`/`Unknown ⇒ Held`。
3. 不允许仅凭卷配置（如 `NtfsDisable8dot3NameCreation=1`）或子项名称字面（如"NTFS"）对 ReFS 卷等实际适用场景标 `NotApplicable`。

**布尔判定闭环（V0.5 修订，统一 §14.2 与 AC-9）**：对一个资源声明自动清理资格前，必须证明该资源实际 OS、filesystem 和 mount profile 落在**所有适用子项**的判定范围内——每个适用子项必须为 `Covered`，或为不削弱安全边界的子项级正向不可触发 `NotApplicable`；任何 `Unknown`、`DeclaredUnsupported`、无正向证据或越界使用的 `NotApplicable` 均判 `Held / NotEligible / Retain`。

每项状态记录至少包括：子项 ID、状态、OS/build 或 kernel、filesystem/type/version、mount/storage profile（适用时）、实现/能力声明来源、证据 commit/blob 或 artifact 引用、验收场景 ID、证据时间/版本范围、限制与失败映射。缺少任何必需字段时按 Unknown 处理。

能力声明必须同时保留 S1–S7 主维度状态与 R-16 子项状态。S1–S7 的 Covered 不得推导 R-16 子项 Covered；某平台的总体 Covered 也不得抵消任一必需子项的 Unknown/DeclaredUnsupported。

### 14.3 Owner-generation 与 preservation evidence 身份绑定（V0.5 修订收紧，WS5-F4）

1. 每份 preservation manifest、Git topology snapshot、capability applicability result、revalidation result 与最终 preservation evidence，必须绑定 exact `resource_id` + `resource_generation` + `owner_generation`，并保留对应 Runner/Computer incarnation（最小元组 `(runner_id, computer_id, boot_id, supervisor_instance_id)`，认证时另外绑定 `runner_key_version`；CD-F4）与 Git `worktree_id`（适用时）。
2. `owner_generation` 表示 AI-PM ownership / Runner / Computer assignment epoch；它与 `resource_generation`、cleanup fencing token、SEM binding epoch、Runner journal sequence、Git `worktree_id` 是不同身份域，**各自独立签发与验证，不得互相替代、混用或推断**。
3. **（V0.5 修订收紧，WS5-F4）owner assignment generation 变化后**：
   - 旧 `owner_generation` 下的 assignment evidence / preservation evidence / manifest **一律不可变，永不原地改绑**（不得在旧记录上改写 `owner_generation`、manifest 或 capability evidence 来"续期"）；
   - 必须由**新权威 assignment 对应的 Runner incarnation 在本地重新验证**：(a) V1.3.1 §J.2 的访问与 mutation-exclusion 边界（DACL/UID 独占性与无外部写入连续性）、(b) materialization continuity 与本地物化、(c) 平台/filesystem/mount profile 的能力适用性与 evidence freshness；
   - 并产出**绑定新 `owner_generation` 与新 Runner/Computer incarnation 的全新不可变证据记录**；
   - 无法证明连续性或重验失败 ⇒ Unknown / Held / NotEligible / **Retain**。
4. 证据存储可引用历史快照，但消费资格门必须检查其绑定的 owner_generation 与当前权威 assignment 一致；不一致即拒绝自动清理资格，**不得消费任何绑定旧 `owner_generation` 的证据**。
5. 本条不决定跨主机资源身份 N-4；N-4 仍为 OWNER_DECISION_REQUIRED。不得以 owner_generation 连续性推断 Git `worktree_id` 连续性或 `resource_id` 连续性，反之亦然。

### 14.4 验收标准补充（V0.5 修订，WS5-F3/F4）

- **AC-9 — R-16 子项完整性（修订）**：对声明支持的每个 Windows/Linux 平台范围，所有适用 R-16 子项均有且仅有一个结果；每个适用子项必须为 `Covered`，或为不削弱安全边界的子项级正向不可触发 `NotApplicable`；任何必需子项为 Unknown/DeclaredUnsupported、证据不匹配实际 OS/kernel/filesystem/mount profile，或 `NotApplicable` 无正向证据/越界使用（含"不选 openat2 即标 LNX-R16-02…05 NotApplicable"、ReFS 卷标 ADS NotApplicable、仅凭 8.3 生成禁用标 WIN-R16-01 NotApplicable）⇒ 整体验证失败并 **Held / NotEligible / Retain**。
- **AC-10 — Owner-generation 绑定（修订）**：preservation evidence/manifest 与当前权威 `resource_id`、`resource_generation`、`owner_generation` 和适用的 Runner/Computer incarnation 一致；任何 generation 缺失、冲突或陈旧均拒绝资格；**旧 `owner_generation` 证据不可原地改绑；`owner_generation` 变更后，未经新 assignment Runner 本地重验（§14.3(3)）不得产生绑定新 `owner_generation` 的证据；消费门拒绝任何绑定旧 generation 的证据。**
- **AC-11 — 不得推导**：S1–S7 主维度 Covered 不自动使 R-16 子项 Covered；OS 级支持声明不覆盖不同 filesystem/mount profile；owner_generation 不替代 worktree_id 或 resource_generation。
- AC-1～AC-8 保持原义（AC-1 现行定义见 §13.2）；新增 AC 不授权实现、测试执行或平台探针。

### 14.5 V0.4 未决与禁止推断（历史修订记录；现行版见 §15.10）

- 本节只定义平台能力规格必须追踪的子项与证据粒度，不声称 Windows/Linux 当前具备任何一项能力。
- R-2 平台探针、主机操作、filesystem mutation tests 仍未授权。
- V1.3.1 §Y 的平台安全要求保持不变；本节不降低或替换 mutation-exclusion、handle/descriptor non-escape、manifest freeze 或 deletion-boundary gate。
- N-4 跨主机资源身份仍为 OWNER_DECISION_REQUIRED。
- V0.4 为 Proposed，须对精确 blob 独立复核并由 Owner 单独 ACCEPT / ACCEPT WITH CHANGES（历史记录；当前对象为 V0.5）。

## 15. V0.5 — DEV-REVIEW-029 独立审查整改（Proposed）

本节响应 [DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（exact blob `c148b975…`）对 V0.4 的 CHANGES_REQUIRED 判定（WS5-F1～F9 与跨文档 CD-F2；联动 WS-2 侧 CD-F1/CD-F3/CD-F4）。正文各处修改均带"（V0.5 修订）"标注；本节汇总整改对照、可验证验收条件与唯一有效的未决门清单。本节不选定 Git 命令/库、manifest encoding/digest、API/Schema、平台探针或物理清理实现。

### 15.0 整改对照表

| Finding | 等级 | 整改落点 |
|---|---|---|
| WS5-F1 | P1 | §2 不变量 9、§4.5（容器根强制规则+反例）、§5 dimensions 行、§6 新增行、§13.1/§13.2 AC-1、§15.2 |
| WS5-F2 | P1 | §3 S2–S7 行（V0.5 修订）、§4.2（admin metadata/stash/common-dir 规则）、§7 #59 完整/#60/#61 勘正、§15.3 |
| WS5-F3 | P2 | §13.3、§14.1（WIN-R16-10/11、LNX-R16-09/10 新增及 01/02/05/06 修订）、§14.2（封堵+布尔闭环）、§14.4 AC-9 |
| WS5-F4 | P2 | §14.3（收紧）、§14.4 AC-10、§8、§15.5 |
| WS5-F5 | P2 | §7（场景映射勘正表）、§4.2 祖先/后代互斥、§15.6 |
| WS5-F6 | P2 | §5 模板（os_build/filesystem/mount_profile/r16_subcapabilities/assignment_binding 新增）、§15.7 |
| WS5-F7 | P2 | §4.3（物理身份与挂载拓扑判定 + fail-closed）、§4.2、§6 新增行 |
| WS5-F8 | P3 | §1 术语统一、§13.1、§14.2（NotApplicable=适用性判定，非第四状态） |
| WS5-F9 | P3 | §10/§11/§12/§13.4/§14.5 历史标记；§15.10 唯一有效汇总 |
| CD-F2 | P2 | §4.4（N-4 争议标的更正：AI-PM `resource_id`/`resource_generation`，非 Git `worktree_id`） |
| CD-F1/F3/F4（WS-5 侧联动） | P1/P2/P3 | §4.6 尾注、§8（消费绑定不变量、incarnation 元组、preservation ≠ authorization） |

### 15.2 容器根盘点不可豁免（WS5-F1，P1）

V0.4 允许 `runner_execution_directory` 容器根逐项声明 `NotApplicable`（条件是"容器根不是 Git repository 且已登记嵌套 Worktree 已独立 S1–S7"），但未禁止把 S1 与未登记嵌套仓库检测标为 `NotApplicable`，导致未登记嵌套仓库与非 Git 用户文件被漏盘整删。V0.5 以 §4.5 强制规则与 §2 不变量 9 取代该路径：

1. 容器根 S1 与 S2 未登记嵌套仓检测必须 `Covered`，永不可 `NotApplicable`。
2. 其余纯 Git-repo 自身维度仅在三项正向联合证据下可 `NotApplicable`（§4.5(4)）。
3. 未登记嵌套仓库、未分类用户文件或盘点不完整 ⇒ 整容器 Held / Retain；dirty/held child 阻止整容器清理。
4. 容器根 `NotApplicable` 不向子资源传播；每个嵌套 Worktree 独立 eligibility 与 preservation proof。

可验证验收条件：容器根非 Git repo + 容器内未登记 `git init` 目录或普通用户文件 + 已登记子 Worktree 均 clean ⇒ 断言容器清理拒绝（Held / NotEligible），容器根 S1/未登记嵌套仓检测状态非 NotApplicable。

### 15.3 S1–S7 linked-worktree / Git 数据保留补全（WS5-F2，P1）

V0.5 对 S1–S7 的补全汇总（细则见 §3 表与 §4.2）：

- **S2**：external artifact references（V1.3.1 §S.2 原文项）、recursive submodules、`.git/modules/` 共享边界。
- **S3**：`proven exported/pushed` 权威判定标准（不信过期 remote-tracking refs）；unpushed local tags、`refs/notes/*`、`refs/replace/*`、custom refs。
- **S4**：共享 `refs/stash` 归属与保护；禁止静默视为已保存。
- **S5**：per-worktree `logs/HEAD` 与 detached HEAD 提交；删除 admin metadata 前必须证明 reflog-only/dangling commits 已保留。
- **S6**：`git am`、sequencer、worktree locked、`*.lock`。
- **S7**：common dir 边界内外部引用强制 Held；边界内对象导出证明 + admin-metadata tombstones；禁止凭 Git 路径/分支名判拓扑安全。

可验证验收条件（对齐 DEV-REVIEW-029 场景 A/B/C）：(A) detached HEAD 提交仅存 per-worktree `logs/HEAD` ⇒ 识别并 Held；(B) main worktree（common dir 边界内）有外部 linked worktree ⇒ 强制拒绝；无外部依赖但边界内有未导出对象 ⇒ 拒绝直至证明导出；(C) 本地 unpushed tag、`worktrees/<id>/locked`、`index.lock` 或无法权威核验的 remote-tracking ref ⇒ 均 Held / NotEligible。

### 15.4 R-16 平台矩阵扩展与 NotApplicable 封堵（WS5-F3，P2）

- Windows 新增 WIN-R16-10（UNC/SMB/非本地卷排除）、WIN-R16-11（handle-relative no-follow + volume-boundary 拒绝）；WIN-R16-02 覆盖 NTFS 与 ReFS named streams/ADS；WIN-R16-01 补历史短名残存；WIN-R16-05 补目录级大小写混存。
- Linux 新增 LNX-R16-09（`RESOLVE_BENEATH`/`RESOLVE_IN_ROOT`）、LNX-R16-10（inode/`st_nlink` 稳定性与 btrfs subvolume 边界）；LNX-R16-06 显式排除 FUSE/overlayfs/9p/drvfs/virtiofs/CIFS。
- 封堵规则与布尔闭环见 §14.2；不选 openat2 不得把其强制安全属性标 NotApplicable。
- 本矩阵是规格追踪要求，**不宣称任何平台能力已实际验证**。

可验证验收条件：不选 `openat2` 而把 `LNX-R16-02…04` 标 `NotApplicable`、或 ReFS 卷把 ADS 标 `NotApplicable`、或仅凭 `NtfsDisable8dot3NameCreation=1` 把 `WIN-R16-01` 标 `NotApplicable` ⇒ 均判验证失败并映射 `Held / NotEligible`。

### 15.5 owner_generation 证据契约收紧（WS5-F4，P2）

细则见 §14.3(3)：旧 assignment evidence 不可变、禁止原地改绑；`owner_generation` 变化后由新 assignment 的 Runner 重新验证 materialization continuity、§J.2 访问与 mutation-exclusion 边界、能力适用性与 evidence freshness；新证据绑定新 `owner_generation` 与新 Runner/Computer incarnation；无法证明 ⇒ Held / Retain。

可验证验收条件：`owner_generation` 从 `g` 增至 `g+1` 后，消费资格门拒绝任何绑定 `owner_generation = g` 的证据，且禁止不经新 assignment Runner 本地重验而产生 `owner_generation = g+1` 证据。

### 15.6 验收场景映射勘正（WS5-F5，P2）

细则见 §7 勘正表：`#61` 恢复原文（dirty/held child 阻塞整容器）；"盘点期间树变化"改映射 V1.3.1 §G #27；`#64`/`#66` 单列，`#65`（R-13）移出平台组并按原文单列；补齐 `#60`、完整 `#59`（含导出证明与 tombstones）及 WS5-F1/F2/AC-9/AC-10 四个新增场景。§7 中每一条编号与 DEV-REVIEW-023 §11 / V1.3.1 §Z/§G 原文逐字一致。

### 15.7 能力声明模板同步（WS5-F6，P2）

§5 模板新增 `os_build / kernel_version`、`filesystem_type / version`、`mount_storage_profile`、`r16_subcapabilities`、`assignment_binding` 五组必填字段；模板字段集合是 §13 与 §14.2–14.3 全部必填字段的超集，逐项可核。

### 15.8 物理重叠非词法判定（WS5-F7，P2）

细则见 §4.3：物理重叠判定基于卷/设备 + 文件系统对象身份（Volume+FileID / `st_dev`+`st_ino`）、挂载拓扑与解析后的 Git `gitdir`/common-dir/alternates/submodule-dir 实际物理目标；不得仅凭路径字符串前缀判定；物理身份或挂载拓扑无法确认 ⇒ fail-closed 按重叠处理（互斥/Held）。祖先/后代资源不得并发持有 non-terminal reservation/claim（§4.2）。

可验证验收条件：构造路径词法无前缀关系但存在 bind-mount / junction / `gitdir:` / `alternates` 指向另一资源的场景 ⇒ 判定为物理重叠并拒绝并发预留/删除。

### 15.9 术语与历史标记清理（WS5-F8/F9，P3）

- `NotApplicable` 全文统一为"受限正向适用性判定，非第四种能力状态"（§1/§5/§13.1/§14.2 口径一致）。
- §10/§11/§12/§13.4/§14.5 中涉及旧版本（V0.2/V0.3/V0.4）"待审/待确认"的文字均标注为历史修订记录；当前唯一审查/确认对象是 V0.5。

### 15.10 跨文档一致性与当前未决门（唯一有效汇总）

1. 身份域独立：`resource_id`、`resource_generation`、`owner_generation`、`cleanup_fencing_token`、`binding_epoch`、`journal_sequence`、`worktree_id` 各自独立，不得混用（§2.3、§8、§14.3(2)）。
2. WS-2 release projection 消费绑定（`task_run`/`attempt`/`execution_id`/resource generation 精确绑定、多 execution 全覆盖、不跨代际复用）见 §8；WS-2 Phase A 仅满足 gate 2，宿主资源级 gate 3 独立（§4.6、§8）。
3. preservation evidence ≠ cleanup authorization（§8）。
4. **N-4 保持未决**：争议标的为 AI-PM `resource_id`/`resource_generation` 的跨主机选择（§4.4）；本规格不提出默认选择，不得仅凭内容、路径、分支推断跨主机 worktree identity continuity。
5. **D-05** 保持 `DRAFT / CHALLENGE — NOT RATIFIED`（Phase B / WS-2 范围，不属本规格）。
6. **R-2** 平台探针仍未授权；本轮未执行任何测试、平台探针或主机操作。
7. **caches/mirrors 仍排除在 V1 物理清理范围之外**（§1、§9）。
8. 当前唯一审查/确认对象是本文 V0.5 精确 blob；V0.1–V0.4 为历史版本（各自 blob 保留）。本文为 Proposed，非实现授权、非协议冻结；Owner 须对 V0.5 精确 blob 单独 ACCEPT / ACCEPT WITH CHANGES。
